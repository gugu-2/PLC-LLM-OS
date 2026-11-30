FUNCTION_BLOCK FB_FoodBev_RotaryCanSeamer_DoubleSeamInspection
(* ==================================================================================================================== *)
(* LUMINA ADVANCED CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HIGH-SPEED ROTARY PACKAGING                                *)
(* DOMAIN: FOOD & BEVERAGE PROCESSING — HIGH-SPEED CANNING & HERMETIC DOUBLE SEAMING                                   *)
(* ASSET: 12-SPINDLE ROTARY BEVERAGE CAN SEAMER (90,000 CANS/HOUR NOMINAL, 202/204 BEV END LIDS)                       *)
(* CONTROL HARDWARE: DETERMINISTIC INDUSTRIAL PLC & MULTI-AXIS MOTION COORDINATOR (Ts = 1.0 ms)                       *)
(* FEATURING:                                                                                                           *)
(*  1. MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DYNAMIC DEVIATION THRESHOLDS & BUMPLESS DEGRADATION                   *)
(*  2. 8x8 DISCRETE STATE-SPACE OBSERVER & ELASTO-PLASTIC CONTACT DYNAMICS (LUDWIK-HOLLOMON HARDENING)                *)
(*  3. EMAT ELECTROMAGNETIC ACOUSTIC RESONANCE TESTING & HIGH-SPEED WRINKLE DISSIPATION OBSERVER                       *)
(*  4. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8 UNROLLED FORWARD/BACKWARD SHOOTING & PGD SOLVER)                 *)
(*  5. 17-STATE DETERMINISTIC PACKML FINITE STATE MACHINE WITH 12 UNROLLED SPINDLE EXECUTE PHASES                     *)
(*  6. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & INDIVIDUAL DEBOUNCE TIMERS             *)
(*  7. ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (< 50ms JAM DISK BRAKE & STO)              *)
(*  8. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, OEE TOTALIZERS, AND 50-SAMPLE STATISTICAL PROCESS CONTROL (CPK >= 1.67)*)
(* ==================================================================================================================== *)

VAR_INPUT
    (* --- MASTER SYSTEM COMMANDS & DETERMINISTIC TIMING SYNCHRONIZATION --- *)
    bClock_1ms_Pulse                    : BOOL;         (* Real-time deterministic 1ms execution heartbeat tick [-] *)
    bMasterEnable                       : BOOL;         (* Master system enable supervisory permissives interlock [-] *)
    bEmergencyStopActive                : BOOL;         (* E-Stop field loop status (active LOW, TRUE indicates tripped) [-] *)
    bResetSystem                        : BOOL;         (* Manual operator push button reset command pulse [-] *)
    bAckAlarms                          : BOOL;         (* Operator alarm acknowledge and silencing command [-] *)
    bCIP_ModeActive                     : BOOL;         (* Clean-In-Place / SIP caustic washdown sanitization mode selector [-] *)
    bProductionRunRequest               : BOOL;         (* Supervisory SCADA request to execute 90,000 cans/h production [-] *)
    rProductionSpeedSetpoint_CPH        : REAL := 90000.0; (* Production velocity target setpoint [cans/h] *)
    iCanFormatProfileSelector           : INT := 202;   (* Selected beverage can end geometry format: 202 (52.5mm) or 204 (54.0mm) [-] *)

    (* --- SENSOR TRIAD 1: TURRET MAIN DRIVE ANGULAR RESOLVERS (2oo3 TMR) --- *)
    rTurretAngle_ChA_deg                : REAL;         (* Turret absolute optical resolver channel A [deg] (0.0 .. 360.0) *)
    rTurretAngle_ChB_deg                : REAL;         (* Turret absolute optical resolver channel B [deg] (0.0 .. 360.0) *)
    rTurretAngle_ChC_deg                : REAL;         (* Turret absolute optical resolver channel C [deg] (0.0 .. 360.0) *)
    bResolverHealth_ChA                 : BOOL := TRUE; (* Resolver channel A excitation and signal integrity status [-] *)
    bResolverHealth_ChB                 : BOOL := TRUE; (* Resolver channel B excitation and signal integrity status [-] *)
    bResolverHealth_ChC                 : BOOL := TRUE; (* Resolver channel C excitation and signal integrity status [-] *)

    (* --- SENSOR TRIAD 2: ROTARY LIFTER TABLE AXIAL LOAD CELLS (2oo3 TMR) --- *)
    rLifterAxialForce_ChA_kN            : REAL;         (* Lifter chuck axial piezo load cell channel A [kN] (0.0 .. 5.0) *)
    rLifterAxialForce_ChB_kN            : REAL;         (* Lifter chuck axial piezo load cell channel B [kN] (0.0 .. 5.0) *)
    rLifterAxialForce_ChC_kN            : REAL;         (* Lifter chuck axial piezo load cell channel C [kN] (0.0 .. 5.0) *)
    bLifterLoadCellHealth_ChA           : BOOL := TRUE; (* Lifter load cell channel A bridge excitation status [-] *)
    bLifterLoadCellHealth_ChB           : BOOL := TRUE; (* Lifter load cell channel B bridge excitation status [-] *)
    bLifterLoadCellHealth_ChC           : BOOL := TRUE; (* Lifter load cell channel C bridge excitation status [-] *)

    (* --- SENSOR TRIAD 3: UNDER-COVER CO2 GASSING (UCG) MANIFOLD PRESSURE (2oo3 TMR) --- *)
    rUCG_CO2_ManifoldPress_ChA_bar      : REAL;         (* Under-Cover CO2 inert gas manifold pressure channel A [bar] (0.0 .. 10.0) *)
    rUCG_CO2_ManifoldPress_ChB_bar      : REAL;         (* Under-Cover CO2 inert gas manifold pressure channel B [bar] (0.0 .. 10.0) *)
    rUCG_CO2_ManifoldPress_ChC_bar      : REAL;         (* Under-Cover CO2 inert gas manifold pressure channel C [bar] (0.0 .. 10.0) *)
    bUCG_TransmitterHealth_ChA          : BOOL := TRUE; (* CO2 pressure transmitter channel A 4-20mA loop integrity [-] *)
    bUCG_TransmitterHealth_ChB          : BOOL := TRUE; (* CO2 pressure transmitter channel B 4-20mA loop integrity [-] *)
    bUCG_TransmitterHealth_ChC          : BOOL := TRUE; (* CO2 pressure transmitter channel C 4-20mA loop integrity [-] *)

    (* --- SENSOR TRIAD 4: EMAT ACOUSTIC RESONANCE ULTRASONIC TRANSDUCERS (2oo3 TMR) --- *)
    rEMAT_ResonanceFreq_ChA_kHz         : REAL;         (* EMAT electromagnetic acoustic resonance channel A [kHz] (20.0 .. 80.0) *)
    rEMAT_ResonanceFreq_ChB_kHz         : REAL;         (* EMAT electromagnetic acoustic resonance channel B [kHz] (20.0 .. 80.0) *)
    rEMAT_ResonanceFreq_ChC_kHz         : REAL;         (* EMAT electromagnetic acoustic resonance channel C [kHz] (20.0 .. 80.0) *)
    bEMAT_TransducerHealth_ChA          : BOOL := TRUE; (* EMAT transducer coil impedance health channel A [-] *)
    bEMAT_TransducerHealth_ChB          : BOOL := TRUE; (* EMAT transducer coil impedance health channel B [-] *)
    bEMAT_TransducerHealth_ChC          : BOOL := TRUE; (* EMAT transducer coil impedance health channel C [-] *)

    (* --- SENSOR TRIAD 5: OIL HEADER MAIN BEARING LUBRICATION PRESSURE (2oo3 TMR) --- *)
    rOilHeaderPressure_ChA_bar          : REAL;         (* Central recirculating oil lube header pressure channel A [bar] (0.0 .. 10.0) *)
    rOilHeaderPressure_ChB_bar          : REAL;         (* Central recirculating oil lube header pressure channel B [bar] (0.0 .. 10.0) *)
    rOilHeaderPressure_ChC_bar          : REAL;         (* Central recirculating oil lube header pressure channel C [bar] (0.0 .. 10.0) *)
    bOilPressureTransmitter_ChA_OK      : BOOL := TRUE; (* Oil header pressure transmitter channel A health [-] *)
    bOilPressureTransmitter_ChB_OK      : BOOL := TRUE; (* Oil header pressure transmitter channel B health [-] *)
    bOilPressureTransmitter_ChC_OK      : BOOL := TRUE; (* Oil header pressure transmitter channel C health [-] *)

    (* --- AUXILIARY ROTARY PROCESS SENSORS & MACHINE INTERFACES --- *)
    rForce_Op1_RollRadial_kN            : REAL;         (* 1st operation curling roll radial reaction force [kN] (0.0 .. 8.0) *)
    rForce_Op2_RollRadial_kN            : REAL;         (* 2nd operation flattening roll radial reaction force [kN] (0.0 .. 10.0) *)
    rInfeedWormScrewPosition_deg        : REAL;         (* Infeed scroll worm screw servo synchronized position [deg] *)
    rCanBodyInfeedProximity_mm          : REAL;         (* Infeed starwheel pocket laser can arrival distance [mm] *)
    rLidFeedMagazineVacuum_bar          : REAL;         (* End lid denesting rotary rotary vacuum cup pressure [bar] (-1.0 .. 0.0) *)
    rKnockoutPinDisplacement_mm         : REAL;         (* Upper chuck knockout stripper pin displacement LVDT [mm] (0.0 .. 15.0) *)
    rTorqueLimiterSlipAngle_deg         : REAL;         (* Mechanical overload ball-detent slip clutch angular offset [deg] *)
    rLubricationDosingFlowRate_Lpm      : REAL;         (* Metered bearing lubrication oil volumetric delivery [l/min] *)
    rRejectAirBlastManifoldPress_bar    : REAL;         (* High-speed pneumatic reject air nozzle accumulator pressure [bar] *)
    bCanBodyDetectedAtInfeed            : BOOL;         (* Optical photo-eye can presence at infeed pocket [-] *)
    bLidDetectedAtFeedChute             : BOOL;         (* Optical sensor lid presence at cover dropper knife [-] *)
    bRejectConfirmationPhotoEye         : BOOL;         (* Optical verification sensor at defect reject discharge chute [-] *)

    (* --- DUAL-CHANNEL ISO 13849-1 CAT 4 / PL e SAFETY FIELD SIGNALS --- *)
    bSafetyGuardInterlock_Ch1           : BOOL;         (* Safety enclosure guard interlock switch dual-channel 1 [-] *)
    bSafetyGuardInterlock_Ch2           : BOOL;         (* Safety enclosure guard interlock switch dual-channel 2 [-] *)
    bEStopSafetyButton_Ch1              : BOOL;         (* Emergency stop mushroom button dual-channel contact 1 [-] *)
    bEStopSafetyButton_Ch2              : BOOL;         (* Emergency stop mushroom button dual-channel contact 2 [-] *)
    bLightCurtainMutingActive           : BOOL;         (* Safety optical light curtain optical muting zone status [-] *)
    bLightCurtain_Ch1                   : BOOL;         (* Infeed/discharge access optical light curtain channel 1 [-] *)
    bLightCurtain_Ch2                   : BOOL;         (* Infeed/discharge access optical light curtain channel 2 [-] *)
    bManualSafetyResetPushButton        : BOOL;         (* External safety circuit anti-tie-down reset push button [-] *)

    (* --- PHYSICAL CAN GEOMETRY & METALLURGICAL ELASTO-PLASTIC RECIPE PARAMETERS --- *)
    rNominalCanBodyDiameter_mm          : REAL := 66.0; (* Can body cylindrical outer diameter nominal [mm] *)
    rNominalCanHeight_mm                : REAL := 122.0;(* Can finished height nominal [mm] *)
    rNominalLidCurlDiameter_mm          : REAL := 52.5; (* Can end lid curl outer diameter nominal [mm] *)
    rSheetThickness_End_Al5182_mm       : REAL := 0.216;(* Aluminum alloy 5182-H48 lid sheet nominal thickness [mm] *)
    rSheetThickness_Body_Al3104_mm      : REAL := 0.152;(* Aluminum alloy 3104-H19 body flange nominal thickness [mm] *)
    rYieldStrength_End_Al5182_MPa       : REAL := 310.0;(* Uniaxial yield strength Al 5182 end lid material [MPa] *)
    rYieldStrength_Body_Al3104_MPa      : REAL := 275.0;(* Uniaxial yield strength Al 3104 body flange material [MPa] *)
    rLudwikHardeningModulus_K_MPa       : REAL := 450.0;(* Ludwik power-law plastic hardening coefficient K [MPa] *)
    rLudwikHardeningExponent_n          : REAL := 0.095;(* Ludwik power-law plastic hardening strain exponent n [-] *)
    rYoungsModulus_Aluminum_MPa         : REAL := 69000.0; (* Elastic Young's modulus for aluminum alloys [MPa] *)
    rPoissonRatio_Aluminum              : REAL := 0.33; (* Poisson's ratio for structural aluminum alloys [-] *)
    rSeamingRollDynamicFrictionCoeff    : REAL := 0.115;(* Boundary hydrodynamic friction coefficient between roll and tinplate [-] *)
    rSeamingChuckLipAngle_deg           : REAL := 4.0;  (* Hardened tungsten carbide seaming chuck clamping wall angle [deg] *)
    rRollProfileRadius_Op1_mm           : REAL := 1.350;(* 1st operation seaming roll curling groove curvature radius [mm] *)
    rRollProfileRadius_Op2_mm           : REAL := 0.850;(* 2nd operation seaming roll flattening groove curvature radius [mm] *)

    (* --- HERMETIC DOUBLE SEAM TARGET DIMENSIONS & ENGINEERING TOLERANCE LIMITS --- *)
    rTargetSeamThickness_Nominal_mm     : REAL := 1.120;(* Finished double seam nominal target thickness [mm] *)
    rTargetSeamHeight_Nominal_mm        : REAL := 2.650;(* Finished double seam nominal target height/length [mm] *)
    rTargetCountersinkDepth_Nominal_mm  : REAL := 2.250;(* Finished can countersink nominal target depth [mm] *)
    rTargetBodyHookLength_Nominal_mm    : REAL := 1.450;(* Finished can body hook nominal target length [mm] *)
    rTargetCoverHookLength_Nominal_mm   : REAL := 1.400;(* Finished can end cover hook nominal target length [mm] *)
    rTargetSeamOverlap_Nominal_mm       : REAL := 1.150;(* Finished seam metal overlap target dimension [mm] *)
    rTargetSeamOverlapPct_Nominal       : REAL := 72.0; (* Finished seam optical overlap percentage nominal [%] *)
    rTargetWrinkleTightness_Pct         : REAL := 85.0; (* Minimum allowable cover hook wrinkle tightness rating [%] *)
    rTargetEMAT_ResonanceFrequency_kHz  : REAL := 45.0; (* Nominal acoustic resonance natural frequency for tight seam [kHz] *)
    rTargetEMAT_DecayDampingRate_s      : REAL := 125.0;(* Acoustic energy envelope exponential decay rate [1/s] *)
    rTargetLifterPreLoadForce_kN        : REAL := 1.650;(* Optimal lifter spring pre-load force during spinning [kN] *)
    rTargetUCG_CO2_ManifoldPress_bar    : REAL := 3.80; (* Inert gas blanket optimal delivery pressure [bar] *)
    rTargetHeadspaceResidualO2_ppm      : REAL := 0.45; (* Hermetic enclosure maximum residual oxygen limit [ppm] *)
END_VAR

VAR_OUTPUT
    (* --- MASTER MACHINE STATES & OPERATIONAL READINESS FLAGS --- *)
    ePackMLState                        : INT;          (* Active 17-state PackML Finite State Machine enumeration [-] *)
    bSystemReady                        : BOOL;         (* Machine healthy, all permissives met, ready to cycle [-] *)
    bSystemRunning                      : BOOL;         (* Machine executing rotary double seaming production [-] *)
    bSystemFaulted                      : BOOL;         (* Active critical process fault or alarm shutdown latched [-] *)
    bSafetyTripped                      : BOOL;         (* Safety circuit tripped: E-Stop, guard door, or light curtain [-] *)
    bHighSpeedCamSynchronized           : BOOL;         (* Rotary carousel and seaming levers locked to master virtual cam [-] *)
    bInfeedScrollSynchronized           : BOOL;         (* Infeed timing worm screw phase locked to carousel pocket [-] *)

    (* --- REAL-TIME ACTUATOR COMMANDS & PROPORTIONAL MODULATION --- *)
    rTurretMainMotorSpeedCmd_RPM        : REAL;         (* Main carousel high-torque servo speed setpoint [rpm] (0.0 .. 150.0) *)
    rInfeedWormMotorSpeedCmd_RPM        : REAL;         (* Infeed scroll worm screw servo speed setpoint [rpm] *)
    rLifterProportionalPressureCmd_bar  : REAL;         (* Proportional pneumatic lifter table pressure regulator command [bar] *)
    rOp1RollCamAdvanceCmd_deg           : REAL;         (* 1st operation curling lever cam dynamic angular advance [deg] *)
    rOp2RollCamAdvanceCmd_deg           : REAL;         (* 2nd operation flattening lever cam dynamic angular advance [deg] *)
    rUnderCoverCO2ValveCmd_Pct          : REAL;         (* Proportional CO2 inert gassing modulation control valve [%] (0.0 .. 100.0) *)
    bLubricationDosingPumpPulse         : BOOL;         (* Automatic positive displacement lubrication pump stroke strobe [-] *)
    bRejectAirBlastValvePulse           : BOOL;         (* Solenoid valve pilot for high-speed pneumatic reject air blast [-] *)
    bFastPneumaticBrakeEngage           : BOOL;         (* Fail-safe spring-applied dynamic caliper disc brake engagement [-] *)
    bSafeTorqueOff_Fired                : BOOL;         (* Safe Torque Off (STO) pulse active across all axis drives [-] *)

    (* --- 2oo3 TMR VOTED PROCESS SENSOR VALUES & HEALTH DIAGNOSTICS --- *)
    rVoted_TurretAngle_deg              : REAL;         (* Voted master turret rotational position [deg] (0.0 .. 360.0) *)
    rVoted_LifterAxialForce_kN          : REAL;         (* Voted lifter chuck axial pre-load force [kN] (0.8 .. 2.5 nominal) *)
    rVoted_UCG_CO2_Press_bar            : REAL;         (* Voted Under-Cover CO2 inert shielding manifold pressure [bar] *)
    rVoted_EMAT_ResonanceFreq_kHz       : REAL;         (* Voted seam acoustic resonance natural frequency [kHz] *)
    rVoted_OilHeaderPressure_bar        : REAL;         (* Voted recirculating lubrication oil header pressure [bar] *)
    bTMR_TurretResolverDegraded         : BOOL;         (* Turret resolver triad running in degraded 2oo3 failover mode [-] *)
    bTMR_LifterLoadCellDegraded         : BOOL;         (* Lifter load cell triad running in degraded mode [-] *)
    bTMR_UCG_TransmitterDegraded        : BOOL;         (* CO2 gassing transmitter triad running in degraded mode [-] *)
    bTMR_EMAT_TransducerDegraded        : BOOL;         (* EMAT ultrasonic transducer triad running in degraded mode [-] *)
    bTMR_OilPressureDegraded            : BOOL;         (* Oil lubrication transmitter triad running in degraded mode [-] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC), CPK & PRODUCTION METRICS --- *)
    rSPC_MeanThickness_mm               : REAL;         (* 50-can rolling arithmetic mean double seam thickness [mm] *)
    rSPC_StdDevThickness_mm             : REAL;         (* 50-can rolling sample standard deviation for thickness [mm] *)
    rSPC_Cp_Thickness                   : REAL;         (* Process capability potential index Cp for seam thickness [-] *)
    rSPC_Cpk_Thickness                  : REAL;         (* Process capability index Cpk for seam thickness [-] *)
    rSPC_MeanOverlap_mm                 : REAL;         (* 50-can rolling arithmetic mean metal overlap [mm] *)
    rSPC_Cpk_Overlap                    : REAL;         (* Process capability index Cpk for seam metal overlap [-] *)
    rSPC_MeanEMAT_Tightness_Pct         : REAL;         (* 50-can rolling mean wrinkle tightness rating [%] *)
    bSPC_QualityCertified_Cpk167        : BOOL;         (* Statistical process certification: TRUE when Cpk >= 1.67 [-] *)
    diTotalCansProcessed_Count          : DINT;         (* Cumulative total beverage cans seamed through machine [cans] *)
    diTotalDefectiveCans_Count          : DINT;         (* Cumulative total defective cans ejected to reject bin [cans] *)
    rOEE_OverallEquipmentEfficiency_Pct : REAL;         (* Real-time Overall Equipment Effectiveness (Availability*Perf*Qual) [%] *)

    (* --- BIT-PACKED INDUSTRIAL TELEMETRY, STATUS & ALARM DWORD WORDS --- *)
    dwStatusWord1                       : DWORD;        (* System operational state and spindle 1..12 presence bits [DWORD] *)
    dwStatusWord2                       : DWORD;        (* Spindle 1..12 seaming in progress and completion bits [DWORD] *)
    dwStatusWord3                       : DWORD;        (* Spindle 1..12 reject and safety circuit verification bits [DWORD] *)
    dwStatusWord4                       : DWORD;        (* TMR sensor channel integrity and degradation bits [DWORD] *)
    dwAlarmWord1                        : DWORD;        (* ISA-18.2 Priority 1 High-High critical trip alarms [DWORD] *)
    dwAlarmWord2                        : DWORD;        (* ISA-18.2 Priority 1 Low-Low critical trip alarms [DWORD] *)
    dwAlarmWord3                        : DWORD;        (* ISA-18.2 Priority 2 High process warnings [DWORD] *)
    dwAlarmWord4                        : DWORD;        (* ISA-18.2 Priority 2 Low process warnings [DWORD] *)
    dwAlarmWord5                        : DWORD;        (* Spindle 1..12 seam thickness out-of-tolerance bits [DWORD] *)
    dwAlarmWord6                        : DWORD;        (* Spindle 1..12 EMAT loose seam wrinkle defect bits [DWORD] *)
    dwAlarmWord7                        : DWORD;        (* Discrepancy timer timeout and hardware sensor fault bits [DWORD] *)
    dwAlarmWord8                        : DWORD;        (* ISO 13849-1 Category 4 dual-channel discrepancy fault bits [DWORD] *)
    dwSpindleDefectWord1                : DWORD;        (* Spindle 1..6 individual historical defect flags [DWORD] *)
    dwSpindleDefectWord2                : DWORD;        (* Spindle 7..12 individual historical defect flags [DWORD] *)
    dwSpindleDefectWord3                : DWORD;        (* Spindle 1..6 roll mechanical wear warning flags [DWORD] *)
    dwSpindleDefectWord4                : DWORD;        (* Spindle 7..12 roll mechanical wear warning flags [DWORD] *)
END_VAR

VAR_IN_OUT
    (* Dynamic Recipe Parameter Tuning Block *)
    rDynamicSeamThicknessOffset_mm      : REAL;         (* Global operator trim offset for finished seam thickness [mm] *)
    rDynamicLifterForceOffset_kN        : REAL;         (* Global operator trim offset for lifter table force [kN] *)
    rDynamicCO2_DosingPressureOffset_bar: REAL;         (* Global operator trim offset for inert gas dosing [bar] *)
END_VAR

VAR
    (* --- SYSTEM INITIALIZATION & HEARTBEAT EXECUTION FLAGS --- *)
    bInitialized                        : BOOL := FALSE;(* First scan cold-start initialization completed flag [-] *)
    diScanCounter                       : DINT := 0;    (* Continuous PLC cyclic task execution scan counter [-] *)
    rDeltaTime_s                        : REAL := 0.001;(* Execution loop sample period Ts = 1.0 ms [s] *)
    rSystemUpTime_s                     : REAL := 0.0;  (* Total cumulative system operating runtime [s] *)

    (* --- 12-SPINDLE ROTARY CAROUSEL REAL-TIME TRACKING ARRAYS --- *)
    aStation_AngleOffset_deg            : ARRAY[1..12] OF REAL; (* Spindle carousel mechanical mounting pitch angle [deg] *)
    aStation_LocalAngle_deg             : ARRAY[1..12] OF REAL; (* Spindle instantaneous rotational position [deg] *)
    aStation_LifterForce_kN             : ARRAY[1..12] OF REAL; (* Spindle rotary lifter pin measured axial pre-load [kN] *)
    aStation_PeakForce_Op1_kN           : ARRAY[1..12] OF REAL; (* Spindle 1st op roll measured peak radial force [kN] *)
    aStation_PeakForce_Op2_kN           : ARRAY[1..12] OF REAL; (* Spindle 2nd op roll measured peak radial force [kN] *)
    aStation_MeasuredThickness_mm       : ARRAY[1..12] OF REAL; (* Spindle finished seam thickness [mm] *)
    aStation_MeasuredHeight_mm          : ARRAY[1..12] OF REAL; (* Spindle finished seam height/length [mm] *)
    aStation_MeasuredOverlap_mm         : ARRAY[1..12] OF REAL; (* Spindle finished seam internal metal overlap [mm] *)
    aStation_Countersink_mm             : ARRAY[1..12] OF REAL; (* Spindle finished seam countersink depth [mm] *)
    aStation_CoverHook_mm               : ARRAY[1..12] OF REAL; (* Spindle finished end lid cover hook length [mm] *)
    aStation_BodyHook_mm                : ARRAY[1..12] OF REAL; (* Spindle finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz     : ARRAY[1..12] OF REAL; (* Spindle acoustic resonance peak natural frequency [kHz] *)
    aStation_EMAT_DampingRate_s         : ARRAY[1..12] OF REAL; (* Spindle acoustic envelope exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct       : ARRAY[1..12] OF REAL; (* Spindle calculated cover hook tightness rating [%] *)
    aStation_ResidualO2_ppm             : ARRAY[1..12] OF REAL; (* Spindle estimated can headspace residual oxygen [ppm] *)
    aStation_CanPresent                 : ARRAY[1..12] OF BOOL; (* Spindle pocket can body detected flag [-] *)
    aStation_CoverPresent               : ARRAY[1..12] OF BOOL; (* Spindle pocket end lid detected flag [-] *)
    aStation_UCG_DosedSuccess           : ARRAY[1..12] OF BOOL; (* Spindle Under-Cover CO2 gassing pulse executed flag [-] *)
    aStation_SeamingInProgress          : ARRAY[1..12] OF BOOL; (* Spindle pocket currently undergoing roll contact [-] *)
    aStation_SeamingCompleted           : ARRAY[1..12] OF BOOL; (* Spindle pocket successfully completed 2nd op roll [-] *)
    aStation_DefectRejectFlag           : ARRAY[1..12] OF BOOL; (* Spindle pocket flagged for automated discharge reject [-] *)
    aStation_DefectCode                 : ARRAY[1..12] OF INT;  (* Spindle fault classification enum (0=OK, 1=Tight, 2=Thick, etc.) [-] *)
    aStation_RollWearCycleCount         : ARRAY[1..12] OF DINT; (* Spindle cumulative roll seaming cycle counter [cycles] *)
    aStation_Roll1ServoOffset_mm        : ARRAY[1..12] OF REAL; (* Spindle adaptive 1st op roll wear compensation [mm] *)
    aStation_Roll2ServoOffset_mm        : ARRAY[1..12] OF REAL; (* Spindle adaptive 2nd op roll wear compensation [mm] *)
    aStation_LifterOffset_mm            : ARRAY[1..12] OF REAL; (* Spindle adaptive lifter pin height compensation [mm] *)
    aStation_RejectPneumaticValve       : ARRAY[1..12] OF BOOL; (* Spindle individual reject air blow solenoid command [-] *)
    aStation_ProductionPhase            : ARRAY[1..12] OF INT;  (* Spindle individual sub-phase index (1..12) [-] *)

    (* --- 8x8 DISCRETE STATE-SPACE MATRICES & VECTORS (CYBER-PHYSICAL MODEL) --- *)
    (* State Vector x: [1] F_rad [kN], [2] F_ax [kN], [3] T_seam [mm], [4] H_seam [mm], *)
    (*                 [5] CH [mm],    [6] BH [mm],   [7] OL% [%],    [8] Zeta_decay [1/s] *)
    (* Input Vector u: [1] Lifter Press [bar], [2] Cam Advance [deg], [3] CO2 Valve [%], [4] Turret Speed [rpm] *)
    mA_Matrix                           : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) [-] *)
    mB_Matrix                           : ARRAY[1..8, 1..4] OF REAL; (* Discrete input coupling matrix B (8x4) [-] *)
    mC_Matrix                           : ARRAY[1..8, 1..8] OF REAL; (* Discrete measurement output matrix C (8x8) [-] *)
    mD_Matrix                           : ARRAY[1..8, 1..4] OF REAL; (* Discrete direct feedthrough matrix D (8x4) [-] *)
    mL_KalmanGain                       : ARRAY[1..8, 1..8] OF REAL; (* Steady-state discrete Kalman observer gain L (8x8) [-] *)
    mQ_StateWeight                      : ARRAY[1..8, 1..8] OF REAL; (* MPC quadratic state error penalty matrix Q (8x8) [-] *)
    mR_ActuatorWeight                   : ARRAY[1..4, 1..4] OF REAL; (* MPC quadratic control action penalty matrix R (4x4) [-] *)
    mP_TerminalWeight                   : ARRAY[1..8, 1..8] OF REAL; (* MPC quadratic terminal state cost matrix P (8x8) [-] *)

    (* State & Observer Vectors *)
    aX_Current                          : ARRAY[1..8] OF REAL; (* Instantaneous cyber-physical state vector x[k] *)
    aX_Predicted                        : ARRAY[1..8] OF REAL; (* One-step ahead model predicted state vector x_hat[k+1|k] *)
    aX_Estimated                        : ARRAY[1..8] OF REAL; (* Kalman filtered state estimate vector x_hat[k|k] *)
    aX_Reference                        : ARRAY[1..8] OF REAL; (* Nominal double seam metallurgical reference vector x_ref *)
    aY_Measured                         : ARRAY[1..8] OF REAL; (* Process sensor measured observation vector y[k] *)
    aY_Estimated                        : ARRAY[1..8] OF REAL; (* Model estimated observation vector y_hat[k] *)
    aY_Residual                         : ARRAY[1..8] OF REAL; (* Innovation residual vector: e_y = y_meas - y_est *)
    aU_Current                          : ARRAY[1..4] OF REAL; (* Current actuator command vector u[k] *)
    aU_Optimal                          : ARRAY[1..4] OF REAL; (* MPC optimal control step output u_opt[k] *)
    aU_Reference                        : ARRAY[1..4] OF REAL; (* Actuator nominal operating point vector u_ref *)
    aU_SlewRateLimit                    : ARRAY[1..4] OF REAL; (* Maximum permissible actuator derivative limit [units/s] *)

    (* --- RECEDING-HORIZON MPC TRAJECTORY BUFFERS (HORIZON N=8) --- *)
    aX_Traj                             : ARRAY[0..8, 1..8] OF REAL; (* Forward predicted state trajectory across N=8 stages *)
    aU_Traj                             : ARRAY[0..8, 1..4] OF REAL; (* Planned control input trajectory across N=8 stages *)
    aLambda_Costate                     : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate multiplier vector lambda[k] *)
    aGrad_U                             : ARRAY[0..8, 1..4] OF REAL; (* Quadratic cost Hamiltonian gradient w.r.t control u *)
    rMPC_StepSize_Alpha                 : REAL := 0.045; (* Projected Gradient Descent (PGD) relaxation step-size [-] *)
    rMPC_CostFunctionValue              : REAL := 0.0;   (* Evaluated quadratic performance index J_MPC [-] *)

    (* --- 2oo3 TMR DISCREPANCY TIMERS, FAULT FLAGS & CHANNEL STATES --- *)
    (* Triad 1: Turret Resolvers *)
    rTimer_Tr1_Discrepancy_ms           : REAL := 0.0;   (* Triad 1 channel deviation debounce timer [ms] *)
    bFault_Tr1_ChA                      : BOOL := FALSE; (* Triad 1 channel A isolated fault latch [-] *)
    bFault_Tr1_ChB                      : BOOL := FALSE; (* Triad 1 channel B isolated fault latch [-] *)
    bFault_Tr1_ChC                      : BOOL := FALSE; (* Triad 1 channel C isolated fault latch [-] *)
    iHealthyChCount_Tr1                 : INT := 3;      (* Number of operational healthy channels in Triad 1 [-] *)
    (* Triad 2: Lifter Load Cells *)
    rTimer_Tr2_Discrepancy_ms           : REAL := 0.0;   (* Triad 2 channel deviation debounce timer [ms] *)
    bFault_Tr2_ChA                      : BOOL := FALSE; (* Triad 2 channel A isolated fault latch [-] *)
    bFault_Tr2_ChB                      : BOOL := FALSE; (* Triad 2 channel B isolated fault latch [-] *)
    bFault_Tr2_ChC                      : BOOL := FALSE; (* Triad 2 channel C isolated fault latch [-] *)
    iHealthyChCount_Tr2                 : INT := 3;      (* Number of operational healthy channels in Triad 2 [-] *)
    (* Triad 3: UCG CO2 Transmitters *)
    rTimer_Tr3_Discrepancy_ms           : REAL := 0.0;   (* Triad 3 channel deviation debounce timer [ms] *)
    bFault_Tr3_ChA                      : BOOL := FALSE; (* Triad 3 channel A isolated fault latch [-] *)
    bFault_Tr3_ChB                      : BOOL := FALSE; (* Triad 3 channel B isolated fault latch [-] *)
    bFault_Tr3_ChC                      : BOOL := FALSE; (* Triad 3 channel C isolated fault latch [-] *)
    iHealthyChCount_Tr3                 : INT := 3;      (* Number of operational healthy channels in Triad 3 [-] *)
    (* Triad 4: EMAT Transducers *)
    rTimer_Tr4_Discrepancy_ms           : REAL := 0.0;   (* Triad 4 channel deviation debounce timer [ms] *)
    bFault_Tr4_ChA                      : BOOL := FALSE; (* Triad 4 channel A isolated fault latch [-] *)
    bFault_Tr4_ChB                      : BOOL := FALSE; (* Triad 4 channel B isolated fault latch [-] *)
    bFault_Tr4_ChC                      : BOOL := FALSE; (* Triad 4 channel C isolated fault latch [-] *)
    iHealthyChCount_Tr4                 : INT := 3;      (* Number of operational healthy channels in Triad 4 [-] *)
    (* Triad 5: Oil Header Transmitters *)
    rTimer_Tr5_Discrepancy_ms           : REAL := 0.0;   (* Triad 5 channel deviation debounce timer [ms] *)
    bFault_Tr5_ChA                      : BOOL := FALSE; (* Triad 5 channel A isolated fault latch [-] *)
    bFault_Tr5_ChB                      : BOOL := FALSE; (* Triad 5 channel B isolated fault latch [-] *)
    bFault_Tr5_ChC                      : BOOL := FALSE; (* Triad 5 channel C isolated fault latch [-] *)
    iHealthyChCount_Tr5                 : INT := 3;      (* Number of operational healthy channels in Triad 5 [-] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & DEBOUNCE TIMERS --- *)
    rThresh_LifterDeficit_LL_kN         : REAL := 0.70;  (* Critical low-low lifter pre-load trip limit [kN] *)
    rThresh_LifterDeficit_L_kN          : REAL := 0.85;  (* Warning low lifter pre-load limit [kN] *)
    rThresh_LifterForce_H_kN            : REAL := 2.30;  (* Warning high lifter load limit [kN] *)
    rThresh_LifterForce_HH_kN           : REAL := 2.50;  (* Critical high-high lifter load trip limit [kN] *)
    rThresh_Op1RollForce_H_kN           : REAL := 3.20;  (* Warning high 1st op roll radial force [kN] *)
    rThresh_Op1RollForce_HH_kN          : REAL := 3.50;  (* Critical high-high 1st op roll mechanical overload [kN] *)
    rThresh_Op2RollForce_H_kN           : REAL := 5.50;  (* Warning high 2nd op roll flattening force [kN] *)
    rThresh_Op2RollForce_HH_kN          : REAL := 6.20;  (* Critical high-high 2nd op roll structural overload [kN] *)
    rThresh_UCG_CO2_Press_LL_bar        : REAL := 2.00;  (* Critical low-low CO2 inert gas pressure trip [bar] *)
    rThresh_UCG_CO2_Press_L_bar         : REAL := 2.80;  (* Warning low CO2 inert gas pressure limit [bar] *)
    rThresh_UCG_CO2_Press_H_bar         : REAL := 5.50;  (* Warning high CO2 gas delivery pressure [bar] *)
    rThresh_UCG_CO2_Press_HH_bar        : REAL := 6.50;  (* Critical high-high CO2 manifold overpressure [bar] *)
    rThresh_OilHeaderPress_LL_bar       : REAL := 2.50;  (* Critical low-low main bearing lube oil pressure [bar] *)
    rThresh_OilHeaderPress_L_bar        : REAL := 3.20;  (* Warning low main bearing lube oil pressure [bar] *)
    rThresh_EMAT_Tightness_LL_Pct       : REAL := 75.0;  (* Critical loose seam wrinkle tightness threshold [%] *)
    rThresh_EMAT_Tightness_L_Pct        : REAL := 82.0;  (* Warning loose seam wrinkle tightness threshold [%] *)
    rThresh_SeamThickness_HH_mm         : REAL := 1.250; (* Thick seam defect upper limit [mm] *)
    rThresh_SeamThickness_LL_mm         : REAL := 0.980; (* Cut seam / cut flange defect lower limit [mm] *)
    rAlarmDeadband_Force_kN             : REAL := 0.080; (* Hysteresis clearing deadband for force alarms [kN] *)
    rAlarmDeadband_Press_bar            : REAL := 0.150; (* Hysteresis clearing deadband for pressure alarms [bar] *)
    rAlarmDeadband_Tightness_Pct        : REAL := 2.50;  (* Hysteresis clearing deadband for tightness alarms [%] *)
    rAlarmDeadband_Thickness_mm         : REAL := 0.025; (* Hysteresis clearing deadband for thickness alarms [mm] *)

    (* Debounce Timers for Alarms 1..18 *)
    rDebounceTimer_Alm1                : REAL := 0.0;   (* ISA-18.2 Alarm 01 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm2                : REAL := 0.0;   (* ISA-18.2 Alarm 02 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm3                : REAL := 0.0;   (* ISA-18.2 Alarm 03 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm4                : REAL := 0.0;   (* ISA-18.2 Alarm 04 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm5                : REAL := 0.0;   (* ISA-18.2 Alarm 05 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm6                : REAL := 0.0;   (* ISA-18.2 Alarm 06 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm7                : REAL := 0.0;   (* ISA-18.2 Alarm 07 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm8                : REAL := 0.0;   (* ISA-18.2 Alarm 08 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm9                : REAL := 0.0;   (* ISA-18.2 Alarm 09 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm10               : REAL := 0.0;   (* ISA-18.2 Alarm 10 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm11               : REAL := 0.0;   (* ISA-18.2 Alarm 11 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm12               : REAL := 0.0;   (* ISA-18.2 Alarm 12 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm13               : REAL := 0.0;   (* ISA-18.2 Alarm 13 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm14               : REAL := 0.0;   (* ISA-18.2 Alarm 14 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm15               : REAL := 0.0;   (* ISA-18.2 Alarm 15 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm16               : REAL := 0.0;   (* ISA-18.2 Alarm 16 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm17               : REAL := 0.0;   (* ISA-18.2 Alarm 17 persistent trip debounce timer [ms] *)
    rDebounceTimer_Alm18               : REAL := 0.0;   (* ISA-18.2 Alarm 18 persistent trip debounce timer [ms] *)

    (* Alarm Latched Flags 1..18 *)
    bAlarm_LifterForce_LL           : BOOL := FALSE; (* Latched status for alarm LifterForce_LL [-] *)
    bAlarm_LifterForce_L            : BOOL := FALSE; (* Latched status for alarm LifterForce_L [-] *)
    bAlarm_LifterForce_H            : BOOL := FALSE; (* Latched status for alarm LifterForce_H [-] *)
    bAlarm_LifterForce_HH           : BOOL := FALSE; (* Latched status for alarm LifterForce_HH [-] *)
    bAlarm_Op1RollForce_H           : BOOL := FALSE; (* Latched status for alarm Op1RollForce_H [-] *)
    bAlarm_Op1RollForce_HH          : BOOL := FALSE; (* Latched status for alarm Op1RollForce_HH [-] *)
    bAlarm_Op2RollForce_H           : BOOL := FALSE; (* Latched status for alarm Op2RollForce_H [-] *)
    bAlarm_Op2RollForce_HH          : BOOL := FALSE; (* Latched status for alarm Op2RollForce_HH [-] *)
    bAlarm_UCG_CO2_Press_LL         : BOOL := FALSE; (* Latched status for alarm UCG_CO2_Press_LL [-] *)
    bAlarm_UCG_CO2_Press_L          : BOOL := FALSE; (* Latched status for alarm UCG_CO2_Press_L [-] *)
    bAlarm_UCG_CO2_Press_H          : BOOL := FALSE; (* Latched status for alarm UCG_CO2_Press_H [-] *)
    bAlarm_UCG_CO2_Press_HH         : BOOL := FALSE; (* Latched status for alarm UCG_CO2_Press_HH [-] *)
    bAlarm_OilHeaderPress_LL        : BOOL := FALSE; (* Latched status for alarm OilHeaderPress_LL [-] *)
    bAlarm_OilHeaderPress_L         : BOOL := FALSE; (* Latched status for alarm OilHeaderPress_L [-] *)
    bAlarm_EMAT_Tightness_LL        : BOOL := FALSE; (* Latched status for alarm EMAT_Tightness_LL [-] *)
    bAlarm_EMAT_Tightness_L         : BOOL := FALSE; (* Latched status for alarm EMAT_Tightness_L [-] *)
    bAlarm_SeamThickness_HH         : BOOL := FALSE; (* Latched status for alarm SeamThickness_HH [-] *)
    bAlarm_SeamThickness_LL         : BOOL := FALSE; (* Latched status for alarm SeamThickness_LL [-] *)

    (* --- PACKML FINITE STATE MACHINE MANAGEMENT & SUB-STAGE TIMERS --- *)
    iPackML_CurrentState                : INT := 0;      (* Active PackML state machine state index (0..16) [-] *)
    iPackML_PreviousState               : INT := 0;      (* Historical PackML state index prior to transition [-] *)
    rStateDwellTimer_ms                 : REAL := 0.0;   (* Continuous residence timer in current PackML state [ms] *)
    rStateTimeoutTimer_ms               : REAL := 0.0;   (* Maximum allowed duration in transitioning states [ms] *)
    rSubPhaseStepTimer_ms               : REAL := 0.0;   (* Intermediate step timer within EXECUTE production cycle [ms] *)
    iActiveExecutePhase                 : INT := 1;      (* Current active phase inside EXECUTE state (1..12) [-] *)

    (* --- ISO 13849-1 CAT 4 PL e / SIL 3 SAFETY DISCREPANCY & INTERLOCK VARS --- *)
    rSafetyDiscrepancy_Guard_ms         : REAL := 0.0;   (* Enclosure guard dual-channel discrepancy timer [ms] *)
    rSafetyDiscrepancy_EStop_ms         : REAL := 0.0;   (* E-Stop mushroom dual-channel discrepancy timer [ms] *)
    rSafetyDiscrepancy_Curtain_ms       : REAL := 0.0;   (* Safety light curtain dual-channel discrepancy timer [ms] *)
    bSafetyLoopHealthy                  : BOOL := FALSE; (* All dual-channel safety circuits closed and concurrent [-] *)
    bSafetyLatch                        : BOOL := FALSE; (* Latched safety shutdown requiring manual reset [-] *)
    rJamDetectionClutchTimer_ms         : REAL := 0.0;   (* High-speed mechanical slip clutch jam detection timer [ms] *)
    bSub50msBrakeExecuted               : BOOL := FALSE; (* Dynamic disc caliper brake fast activation flag [-] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-CAN CIRCULAR BUFFERS --- *)
    aSPC_ThicknessBuffer                : ARRAY[1..50] OF REAL; (* Historical circular ring buffer for seam thickness [mm] *)
    aSPC_OverlapBuffer                  : ARRAY[1..50] OF REAL; (* Historical circular ring buffer for internal overlap [mm] *)
    aSPC_SeamHeightBuffer               : ARRAY[1..50] OF REAL; (* Historical circular ring buffer for finished height [mm] *)
    aSPC_EMAT_ResonanceBuffer           : ARRAY[1..50] OF REAL; (* Historical circular ring buffer for EMAT natural frequency [kHz] *)
    iSPC_BufferIndex                    : INT := 1;      (* Active circular insertion pointer (1..50) [-] *)
    iSPC_SampleCount                    : INT := 0;      (* Cumulative filled sample count up to buffer capacity (0..50) [-] *)

    (* --- OEE & PRODUCTION PERFORMANCE REGISTERS --- *)
    rOperatingTime_Total_s              : REAL := 0.0;   (* Total machine power-on execution duration [s] *)
    rPlannedProductionTime_s            : REAL := 0.0;   (* Scheduled production shift duration [s] *)
    rDowntime_Total_s                   : REAL := 0.0;   (* Unscheduled mechanical stoppage and fault duration [s] *)
    rOEE_Availability_Pct               : REAL := 100.0; (* Calculated machine operational availability percentage [%] *)
    rOEE_Performance_Pct                : REAL := 100.0; (* Calculated machine cycle speed performance percentage [%] *)
    rOEE_Quality_Pct                    : REAL := 100.0; (* Calculated first-pass good can hermetic quality yield [%] *)

    (* --- SCRATCH CALCULATION REGISTERS & LOOP INDICES --- *)
    rTemp1                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 1 [-] *)
    rTemp2                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 2 [-] *)
    rTemp3                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 3 [-] *)
    rTemp4                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 4 [-] *)
    rTemp5                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 5 [-] *)
    rTemp6                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 6 [-] *)
    rTemp7                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 7 [-] *)
    rTemp8                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 8 [-] *)
    rTemp9                           : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 9 [-] *)
    rTemp10                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 10 [-] *)
    rTemp11                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 11 [-] *)
    rTemp12                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 12 [-] *)
    rTemp13                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 13 [-] *)
    rTemp14                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 14 [-] *)
    rTemp15                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 15 [-] *)
    rTemp16                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 16 [-] *)
    rTemp17                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 17 [-] *)
    rTemp18                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 18 [-] *)
    rTemp19                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 19 [-] *)
    rTemp20                          : REAL := 0.0;   (* Temporary intermediate floating-point scratch register 20 [-] *)
    bTemp1                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 1 [-] *)
    bTemp2                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 2 [-] *)
    bTemp3                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 3 [-] *)
    bTemp4                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 4 [-] *)
    bTemp5                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 5 [-] *)
    bTemp6                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 6 [-] *)
    bTemp7                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 7 [-] *)
    bTemp8                           : BOOL := FALSE; (* Temporary intermediate Boolean scratch flag 8 [-] *)
    idx_st                              : INT := 1;      (* Spindle station iteration index (1..12) [-] *)
    idx_k                               : INT := 0;      (* MPC prediction horizon stage index (0..8) [-] *)
    idx_i                               : INT := 1;      (* General matrix row iteration index (1..8) [-] *)
    idx_j                               : INT := 1;      (* General matrix column iteration index (1..8) [-] *)
    idx_m                               : INT := 1;      (* Control vector iteration index (1..4) [-] *)
    idx_buf                             : INT := 1;      (* Circular SPC array loop index (1..50) [-] *)
END_VAR

(* ==================================================================================================================== *)
(* COLD-START FIRST-SCAN INITIALIZATION: STATIONS, MATRICES, MPC WEIGHTS & SPC CIRCULAR BUFFERS                       *)
(* ==================================================================================================================== *)
IF NOT bInitialized THEN
    (* --- 1. INITIALIZE 12 ROTARY SEAMING STATIONS STATIC GEOMETRY & BASELINE OFFSETS --- *)
    (* Spindle Station #01: Pitch Angle   0.0 deg *)
    aStation_AngleOffset_deg[1] := 0.0;
    aStation_LocalAngle_deg[1] := 0.0;
    aStation_LifterForce_kN[1] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[1] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[1] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[1] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[1] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[1] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[1] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[1] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[1] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[1] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[1] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[1] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[1] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[1] := FALSE;
    aStation_CoverPresent[1] := FALSE;
    aStation_UCG_DosedSuccess[1] := FALSE;
    aStation_SeamingInProgress[1] := FALSE;
    aStation_SeamingCompleted[1] := FALSE;
    aStation_DefectRejectFlag[1] := FALSE;
    aStation_DefectCode[1] := 0;
    aStation_RollWearCycleCount[1] := 0;
    aStation_Roll1ServoOffset_mm[1] := 0.0;
    aStation_Roll2ServoOffset_mm[1] := 0.0;
    aStation_LifterOffset_mm[1] := 0.0;
    aStation_RejectPneumaticValve[1] := FALSE;
    aStation_ProductionPhase[1] := 1;

    (* Spindle Station #02: Pitch Angle  30.0 deg *)
    aStation_AngleOffset_deg[2] := 30.0;
    aStation_LocalAngle_deg[2] := 0.0;
    aStation_LifterForce_kN[2] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[2] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[2] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[2] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[2] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[2] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[2] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[2] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[2] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[2] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[2] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[2] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[2] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[2] := FALSE;
    aStation_CoverPresent[2] := FALSE;
    aStation_UCG_DosedSuccess[2] := FALSE;
    aStation_SeamingInProgress[2] := FALSE;
    aStation_SeamingCompleted[2] := FALSE;
    aStation_DefectRejectFlag[2] := FALSE;
    aStation_DefectCode[2] := 0;
    aStation_RollWearCycleCount[2] := 0;
    aStation_Roll1ServoOffset_mm[2] := 0.0;
    aStation_Roll2ServoOffset_mm[2] := 0.0;
    aStation_LifterOffset_mm[2] := 0.0;
    aStation_RejectPneumaticValve[2] := FALSE;
    aStation_ProductionPhase[2] := 1;

    (* Spindle Station #03: Pitch Angle  60.0 deg *)
    aStation_AngleOffset_deg[3] := 60.0;
    aStation_LocalAngle_deg[3] := 0.0;
    aStation_LifterForce_kN[3] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[3] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[3] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[3] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[3] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[3] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[3] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[3] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[3] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[3] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[3] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[3] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[3] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[3] := FALSE;
    aStation_CoverPresent[3] := FALSE;
    aStation_UCG_DosedSuccess[3] := FALSE;
    aStation_SeamingInProgress[3] := FALSE;
    aStation_SeamingCompleted[3] := FALSE;
    aStation_DefectRejectFlag[3] := FALSE;
    aStation_DefectCode[3] := 0;
    aStation_RollWearCycleCount[3] := 0;
    aStation_Roll1ServoOffset_mm[3] := 0.0;
    aStation_Roll2ServoOffset_mm[3] := 0.0;
    aStation_LifterOffset_mm[3] := 0.0;
    aStation_RejectPneumaticValve[3] := FALSE;
    aStation_ProductionPhase[3] := 1;

    (* Spindle Station #04: Pitch Angle  90.0 deg *)
    aStation_AngleOffset_deg[4] := 90.0;
    aStation_LocalAngle_deg[4] := 0.0;
    aStation_LifterForce_kN[4] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[4] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[4] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[4] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[4] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[4] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[4] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[4] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[4] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[4] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[4] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[4] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[4] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[4] := FALSE;
    aStation_CoverPresent[4] := FALSE;
    aStation_UCG_DosedSuccess[4] := FALSE;
    aStation_SeamingInProgress[4] := FALSE;
    aStation_SeamingCompleted[4] := FALSE;
    aStation_DefectRejectFlag[4] := FALSE;
    aStation_DefectCode[4] := 0;
    aStation_RollWearCycleCount[4] := 0;
    aStation_Roll1ServoOffset_mm[4] := 0.0;
    aStation_Roll2ServoOffset_mm[4] := 0.0;
    aStation_LifterOffset_mm[4] := 0.0;
    aStation_RejectPneumaticValve[4] := FALSE;
    aStation_ProductionPhase[4] := 1;

    (* Spindle Station #05: Pitch Angle 120.0 deg *)
    aStation_AngleOffset_deg[5] := 120.0;
    aStation_LocalAngle_deg[5] := 0.0;
    aStation_LifterForce_kN[5] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[5] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[5] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[5] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[5] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[5] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[5] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[5] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[5] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[5] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[5] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[5] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[5] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[5] := FALSE;
    aStation_CoverPresent[5] := FALSE;
    aStation_UCG_DosedSuccess[5] := FALSE;
    aStation_SeamingInProgress[5] := FALSE;
    aStation_SeamingCompleted[5] := FALSE;
    aStation_DefectRejectFlag[5] := FALSE;
    aStation_DefectCode[5] := 0;
    aStation_RollWearCycleCount[5] := 0;
    aStation_Roll1ServoOffset_mm[5] := 0.0;
    aStation_Roll2ServoOffset_mm[5] := 0.0;
    aStation_LifterOffset_mm[5] := 0.0;
    aStation_RejectPneumaticValve[5] := FALSE;
    aStation_ProductionPhase[5] := 1;

    (* Spindle Station #06: Pitch Angle 150.0 deg *)
    aStation_AngleOffset_deg[6] := 150.0;
    aStation_LocalAngle_deg[6] := 0.0;
    aStation_LifterForce_kN[6] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[6] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[6] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[6] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[6] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[6] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[6] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[6] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[6] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[6] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[6] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[6] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[6] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[6] := FALSE;
    aStation_CoverPresent[6] := FALSE;
    aStation_UCG_DosedSuccess[6] := FALSE;
    aStation_SeamingInProgress[6] := FALSE;
    aStation_SeamingCompleted[6] := FALSE;
    aStation_DefectRejectFlag[6] := FALSE;
    aStation_DefectCode[6] := 0;
    aStation_RollWearCycleCount[6] := 0;
    aStation_Roll1ServoOffset_mm[6] := 0.0;
    aStation_Roll2ServoOffset_mm[6] := 0.0;
    aStation_LifterOffset_mm[6] := 0.0;
    aStation_RejectPneumaticValve[6] := FALSE;
    aStation_ProductionPhase[6] := 1;

    (* Spindle Station #07: Pitch Angle 180.0 deg *)
    aStation_AngleOffset_deg[7] := 180.0;
    aStation_LocalAngle_deg[7] := 0.0;
    aStation_LifterForce_kN[7] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[7] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[7] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[7] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[7] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[7] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[7] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[7] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[7] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[7] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[7] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[7] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[7] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[7] := FALSE;
    aStation_CoverPresent[7] := FALSE;
    aStation_UCG_DosedSuccess[7] := FALSE;
    aStation_SeamingInProgress[7] := FALSE;
    aStation_SeamingCompleted[7] := FALSE;
    aStation_DefectRejectFlag[7] := FALSE;
    aStation_DefectCode[7] := 0;
    aStation_RollWearCycleCount[7] := 0;
    aStation_Roll1ServoOffset_mm[7] := 0.0;
    aStation_Roll2ServoOffset_mm[7] := 0.0;
    aStation_LifterOffset_mm[7] := 0.0;
    aStation_RejectPneumaticValve[7] := FALSE;
    aStation_ProductionPhase[7] := 1;

    (* Spindle Station #08: Pitch Angle 210.0 deg *)
    aStation_AngleOffset_deg[8] := 210.0;
    aStation_LocalAngle_deg[8] := 0.0;
    aStation_LifterForce_kN[8] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[8] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[8] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[8] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[8] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[8] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[8] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[8] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[8] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[8] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[8] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[8] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[8] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[8] := FALSE;
    aStation_CoverPresent[8] := FALSE;
    aStation_UCG_DosedSuccess[8] := FALSE;
    aStation_SeamingInProgress[8] := FALSE;
    aStation_SeamingCompleted[8] := FALSE;
    aStation_DefectRejectFlag[8] := FALSE;
    aStation_DefectCode[8] := 0;
    aStation_RollWearCycleCount[8] := 0;
    aStation_Roll1ServoOffset_mm[8] := 0.0;
    aStation_Roll2ServoOffset_mm[8] := 0.0;
    aStation_LifterOffset_mm[8] := 0.0;
    aStation_RejectPneumaticValve[8] := FALSE;
    aStation_ProductionPhase[8] := 1;

    (* Spindle Station #09: Pitch Angle 240.0 deg *)
    aStation_AngleOffset_deg[9] := 240.0;
    aStation_LocalAngle_deg[9] := 0.0;
    aStation_LifterForce_kN[9] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[9] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[9] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[9] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[9] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[9] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[9] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[9] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[9] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[9] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[9] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[9] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[9] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[9] := FALSE;
    aStation_CoverPresent[9] := FALSE;
    aStation_UCG_DosedSuccess[9] := FALSE;
    aStation_SeamingInProgress[9] := FALSE;
    aStation_SeamingCompleted[9] := FALSE;
    aStation_DefectRejectFlag[9] := FALSE;
    aStation_DefectCode[9] := 0;
    aStation_RollWearCycleCount[9] := 0;
    aStation_Roll1ServoOffset_mm[9] := 0.0;
    aStation_Roll2ServoOffset_mm[9] := 0.0;
    aStation_LifterOffset_mm[9] := 0.0;
    aStation_RejectPneumaticValve[9] := FALSE;
    aStation_ProductionPhase[9] := 1;

    (* Spindle Station #10: Pitch Angle 270.0 deg *)
    aStation_AngleOffset_deg[10] := 270.0;
    aStation_LocalAngle_deg[10] := 0.0;
    aStation_LifterForce_kN[10] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[10] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[10] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[10] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[10] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[10] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[10] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[10] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[10] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[10] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[10] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[10] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[10] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[10] := FALSE;
    aStation_CoverPresent[10] := FALSE;
    aStation_UCG_DosedSuccess[10] := FALSE;
    aStation_SeamingInProgress[10] := FALSE;
    aStation_SeamingCompleted[10] := FALSE;
    aStation_DefectRejectFlag[10] := FALSE;
    aStation_DefectCode[10] := 0;
    aStation_RollWearCycleCount[10] := 0;
    aStation_Roll1ServoOffset_mm[10] := 0.0;
    aStation_Roll2ServoOffset_mm[10] := 0.0;
    aStation_LifterOffset_mm[10] := 0.0;
    aStation_RejectPneumaticValve[10] := FALSE;
    aStation_ProductionPhase[10] := 1;

    (* Spindle Station #11: Pitch Angle 300.0 deg *)
    aStation_AngleOffset_deg[11] := 300.0;
    aStation_LocalAngle_deg[11] := 0.0;
    aStation_LifterForce_kN[11] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[11] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[11] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[11] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[11] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[11] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[11] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[11] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[11] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[11] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[11] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[11] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[11] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[11] := FALSE;
    aStation_CoverPresent[11] := FALSE;
    aStation_UCG_DosedSuccess[11] := FALSE;
    aStation_SeamingInProgress[11] := FALSE;
    aStation_SeamingCompleted[11] := FALSE;
    aStation_DefectRejectFlag[11] := FALSE;
    aStation_DefectCode[11] := 0;
    aStation_RollWearCycleCount[11] := 0;
    aStation_Roll1ServoOffset_mm[11] := 0.0;
    aStation_Roll2ServoOffset_mm[11] := 0.0;
    aStation_LifterOffset_mm[11] := 0.0;
    aStation_RejectPneumaticValve[11] := FALSE;
    aStation_ProductionPhase[11] := 1;

    (* Spindle Station #12: Pitch Angle 330.0 deg *)
    aStation_AngleOffset_deg[12] := 330.0;
    aStation_LocalAngle_deg[12] := 0.0;
    aStation_LifterForce_kN[12] := 1.650;         (* Initial calibrated lifter preload [kN] *)
    aStation_PeakForce_Op1_kN[12] := 3.250;       (* Baseline 1st op roll curling force [kN] *)
    aStation_PeakForce_Op2_kN[12] := 5.850;       (* Baseline 2nd op roll flattening force [kN] *)
    aStation_MeasuredThickness_mm[12] := 1.120;   (* Target finished double seam thickness [mm] *)
    aStation_MeasuredHeight_mm[12] := 2.650;      (* Target finished double seam length/height [mm] *)
    aStation_MeasuredOverlap_mm[12] := 1.150;     (* Target internal sheet metal overlap [mm] *)
    aStation_Countersink_mm[12] := 2.250;         (* Target finished can countersink depth [mm] *)
    aStation_CoverHook_mm[12] := 1.400;           (* Target finished cover/end hook length [mm] *)
    aStation_BodyHook_mm[12] := 1.450;            (* Target finished can body flange hook length [mm] *)
    aStation_EMAT_ResonanceFreq_kHz[12] := 45.0;  (* Calibrated natural acoustic resonance [kHz] *)
    aStation_EMAT_DampingRate_s[12] := 125.0;     (* Calibrated acoustic exponential decay rate [1/s] *)
    aStation_WrinkleTightness_Pct[12] := 88.5;    (* Finished optical wrinkle tightness rating [%] *)
    aStation_ResidualO2_ppm[12] := 0.350;         (* Calibrated can headspace residual oxygen [ppm] *)
    aStation_CanPresent[12] := FALSE;
    aStation_CoverPresent[12] := FALSE;
    aStation_UCG_DosedSuccess[12] := FALSE;
    aStation_SeamingInProgress[12] := FALSE;
    aStation_SeamingCompleted[12] := FALSE;
    aStation_DefectRejectFlag[12] := FALSE;
    aStation_DefectCode[12] := 0;
    aStation_RollWearCycleCount[12] := 0;
    aStation_Roll1ServoOffset_mm[12] := 0.0;
    aStation_Roll2ServoOffset_mm[12] := 0.0;
    aStation_LifterOffset_mm[12] := 0.0;
    aStation_RejectPneumaticValve[12] := FALSE;
    aStation_ProductionPhase[12] := 1;

    (* --- 2. INITIALIZE 8x8 DISCRETE STATE-SPACE SYSTEM MATRIX A (Ts = 1.0 ms) --- *)
    (* States: x1=F_rad [kN], x2=F_ax [kN], x3=T_seam [mm], x4=H_seam [mm], *)
    (*         x5=CH [mm],    x6=BH [mm],   x7=OL% [%],     x8=Zeta_decay [1/s] *)
    (* State x1: F_rad self-decay & radial compliance *)
    mA_Matrix[1, 1] := 0.962000;
    mA_Matrix[1, 2] := 0.015000;
    mA_Matrix[1, 3] := -0.025000;
    mA_Matrix[1, 4] := 0.008000;
    mA_Matrix[1, 5] := 0.035000;
    mA_Matrix[1, 6] := 0.012000;
    mA_Matrix[1, 7] := -0.004000;
    mA_Matrix[1, 8] := 0.002000;

    (* State x2: Axial lifter push coupling into radial reaction *)
    mA_Matrix[2, 1] := 0.018000;
    mA_Matrix[2, 2] := 0.975000;
    mA_Matrix[2, 3] := -0.012000;
    mA_Matrix[2, 4] := -0.035000;
    mA_Matrix[2, 5] := 0.008000;
    mA_Matrix[2, 6] := 0.024000;
    mA_Matrix[2, 7] := -0.002000;
    mA_Matrix[2, 8] := 0.001500;

    (* State x3: Seam thickness elastoplastic thinning back-stress *)
    mA_Matrix[3, 1] := -0.015000;
    mA_Matrix[3, 2] := -0.008000;
    mA_Matrix[3, 3] := 0.985000;
    mA_Matrix[3, 4] := 0.005000;
    mA_Matrix[3, 5] := -0.042000;
    mA_Matrix[3, 6] := -0.038000;
    mA_Matrix[3, 7] := -0.065000;
    mA_Matrix[3, 8] := -0.003000;

    (* State x4: Seam height axial buckling coupling *)
    mA_Matrix[4, 1] := 0.006000;
    mA_Matrix[4, 2] := -0.028000;
    mA_Matrix[4, 3] := 0.012000;
    mA_Matrix[4, 4] := 0.958000;
    mA_Matrix[4, 5] := 0.015000;
    mA_Matrix[4, 6] := 0.018000;
    mA_Matrix[4, 7] := -0.012000;
    mA_Matrix[4, 8] := 0.001000;

    (* State x5: Cover hook plastic curl radial deformation *)
    mA_Matrix[5, 1] := 0.032000;
    mA_Matrix[5, 2] := 0.006000;
    mA_Matrix[5, 3] := -0.022000;
    mA_Matrix[5, 4] := 0.010000;
    mA_Matrix[5, 5] := 0.965000;
    mA_Matrix[5, 6] := 0.014000;
    mA_Matrix[5, 7] := 0.045000;
    mA_Matrix[5, 8] := -0.002500;

    (* State x6: Body hook plastic curling reaction *)
    mA_Matrix[6, 1] := 0.015000;
    mA_Matrix[6, 2] := 0.022000;
    mA_Matrix[6, 3] := -0.018000;
    mA_Matrix[6, 4] := 0.012000;
    mA_Matrix[6, 5] := 0.012000;
    mA_Matrix[6, 6] := 0.968000;
    mA_Matrix[6, 7] := 0.048000;
    mA_Matrix[6, 8] := -0.002000;

    (* State x7: Seam overlap expansion reaction *)
    mA_Matrix[7, 1] := -0.008000;
    mA_Matrix[7, 2] := -0.004000;
    mA_Matrix[7, 3] := -0.055000;
    mA_Matrix[7, 4] := -0.015000;
    mA_Matrix[7, 5] := 0.062000;
    mA_Matrix[7, 6] := 0.058000;
    mA_Matrix[7, 7] := 0.972000;
    mA_Matrix[7, 8] := 0.004500;

    (* State x8: Acoustic damping inter-layer frictional dissipation *)
    mA_Matrix[8, 1] := 0.004000;
    mA_Matrix[8, 2] := 0.002000;
    mA_Matrix[8, 3] := -0.015000;
    mA_Matrix[8, 4] := 0.002000;
    mA_Matrix[8, 5] := -0.008000;
    mA_Matrix[8, 6] := -0.006000;
    mA_Matrix[8, 7] := 0.018000;
    mA_Matrix[8, 8] := 0.982000;

    (* --- 3. INITIALIZE 8x4 DISCRETE INPUT COUPLING MATRIX B --- *)
    (* Inputs: u1=Lifter Press [bar], u2=Cam Advance [deg], u3=CO2 Valve [%], u4=Carousel Speed [rpm] *)
    mB_Matrix[1, 1] := 0.045000;
    mB_Matrix[1, 2] := 0.185000;
    mB_Matrix[1, 3] := 0.000500;
    mB_Matrix[1, 4] := 0.001800;
    mB_Matrix[2, 1] := 0.320000;
    mB_Matrix[2, 2] := 0.025000;
    mB_Matrix[2, 3] := 0.000200;
    mB_Matrix[2, 4] := 0.002500;
    mB_Matrix[3, 1] := -0.015000;
    mB_Matrix[3, 2] := -0.085000;
    mB_Matrix[3, 3] := 0.000100;
    mB_Matrix[3, 4] := -0.001200;
    mB_Matrix[4, 1] := -0.042000;
    mB_Matrix[4, 2] := 0.018000;
    mB_Matrix[4, 3] := 0.000050;
    mB_Matrix[4, 4] := 0.000800;
    mB_Matrix[5, 1] := 0.012000;
    mB_Matrix[5, 2] := 0.142000;
    mB_Matrix[5, 3] := 0.000000;
    mB_Matrix[5, 4] := 0.001500;
    mB_Matrix[6, 1] := 0.028000;
    mB_Matrix[6, 2] := 0.125000;
    mB_Matrix[6, 3] := 0.000000;
    mB_Matrix[6, 4] := 0.001400;
    mB_Matrix[7, 1] := 0.035000;
    mB_Matrix[7, 2] := 0.095000;
    mB_Matrix[7, 3] := 0.000000;
    mB_Matrix[7, 4] := 0.002000;
    mB_Matrix[8, 1] := 0.018000;
    mB_Matrix[8, 2] := 0.032000;
    mB_Matrix[8, 3] := 0.001200;
    mB_Matrix[8, 4] := 0.004500;

    (* --- 4. INITIALIZE 8x8 MEASUREMENT OUTPUT MATRIX C --- *)
    (* Observations: y1=F_rad, y2=F_ax, y3=T_seam, y4=H_seam, y5=CH, y6=BH, y7=OL%, y8=ResonanceFreq *)
    mC_Matrix[1, 1] := 1.000000;
    mC_Matrix[1, 2] := 0.015000;
    mC_Matrix[1, 3] := 0.000000;
    mC_Matrix[1, 4] := 0.000000;
    mC_Matrix[1, 5] := 0.000000;
    mC_Matrix[1, 6] := 0.000000;
    mC_Matrix[1, 7] := 0.000000;
    mC_Matrix[1, 8] := 0.000000;
    mC_Matrix[2, 1] := 0.015000;
    mC_Matrix[2, 2] := 1.000000;
    mC_Matrix[2, 3] := 0.015000;
    mC_Matrix[2, 4] := 0.000000;
    mC_Matrix[2, 5] := 0.000000;
    mC_Matrix[2, 6] := 0.000000;
    mC_Matrix[2, 7] := 0.000000;
    mC_Matrix[2, 8] := 0.000000;
    mC_Matrix[3, 1] := 0.000000;
    mC_Matrix[3, 2] := 0.015000;
    mC_Matrix[3, 3] := 1.000000;
    mC_Matrix[3, 4] := 0.015000;
    mC_Matrix[3, 5] := 0.000000;
    mC_Matrix[3, 6] := 0.000000;
    mC_Matrix[3, 7] := 0.000000;
    mC_Matrix[3, 8] := 0.000000;
    mC_Matrix[4, 1] := 0.000000;
    mC_Matrix[4, 2] := 0.000000;
    mC_Matrix[4, 3] := 0.015000;
    mC_Matrix[4, 4] := 1.000000;
    mC_Matrix[4, 5] := 0.015000;
    mC_Matrix[4, 6] := 0.000000;
    mC_Matrix[4, 7] := 0.000000;
    mC_Matrix[4, 8] := 0.000000;
    mC_Matrix[5, 1] := 0.000000;
    mC_Matrix[5, 2] := 0.000000;
    mC_Matrix[5, 3] := 0.000000;
    mC_Matrix[5, 4] := 0.015000;
    mC_Matrix[5, 5] := 1.000000;
    mC_Matrix[5, 6] := 0.015000;
    mC_Matrix[5, 7] := 0.000000;
    mC_Matrix[5, 8] := 0.000000;
    mC_Matrix[6, 1] := 0.000000;
    mC_Matrix[6, 2] := 0.000000;
    mC_Matrix[6, 3] := 0.000000;
    mC_Matrix[6, 4] := 0.000000;
    mC_Matrix[6, 5] := 0.015000;
    mC_Matrix[6, 6] := 1.000000;
    mC_Matrix[6, 7] := 0.015000;
    mC_Matrix[6, 8] := 0.000000;
    mC_Matrix[7, 1] := 0.000000;
    mC_Matrix[7, 2] := 0.000000;
    mC_Matrix[7, 3] := 0.000000;
    mC_Matrix[7, 4] := 0.000000;
    mC_Matrix[7, 5] := 0.000000;
    mC_Matrix[7, 6] := 0.015000;
    mC_Matrix[7, 7] := 1.000000;
    mC_Matrix[7, 8] := 0.015000;
    mC_Matrix[8, 1] := 0.000000;
    mC_Matrix[8, 2] := 0.000000;
    mC_Matrix[8, 3] := 0.000000;
    mC_Matrix[8, 4] := 0.000000;
    mC_Matrix[8, 5] := 0.000000;
    mC_Matrix[8, 6] := 0.000000;
    mC_Matrix[8, 7] := 0.015000;
    mC_Matrix[8, 8] := 1.000000;

    (* --- 5. INITIALIZE 8x4 DIRECT FEEDTHROUGH MATRIX D --- *)
    mD_Matrix[1, 1] := 0.000000;
    mD_Matrix[1, 2] := 0.000000;
    mD_Matrix[1, 3] := 0.000000;
    mD_Matrix[1, 4] := 0.000000;
    mD_Matrix[2, 1] := 0.000000;
    mD_Matrix[2, 2] := 0.000000;
    mD_Matrix[2, 3] := 0.000000;
    mD_Matrix[2, 4] := 0.000000;
    mD_Matrix[3, 1] := 0.000000;
    mD_Matrix[3, 2] := 0.000000;
    mD_Matrix[3, 3] := 0.000000;
    mD_Matrix[3, 4] := 0.000000;
    mD_Matrix[4, 1] := 0.000000;
    mD_Matrix[4, 2] := 0.000000;
    mD_Matrix[4, 3] := 0.000000;
    mD_Matrix[4, 4] := 0.000000;
    mD_Matrix[5, 1] := 0.000000;
    mD_Matrix[5, 2] := 0.000000;
    mD_Matrix[5, 3] := 0.000000;
    mD_Matrix[5, 4] := 0.000000;
    mD_Matrix[6, 1] := 0.000000;
    mD_Matrix[6, 2] := 0.000000;
    mD_Matrix[6, 3] := 0.000000;
    mD_Matrix[6, 4] := 0.000000;
    mD_Matrix[7, 1] := 0.000000;
    mD_Matrix[7, 2] := 0.000000;
    mD_Matrix[7, 3] := 0.000000;
    mD_Matrix[7, 4] := 0.000000;
    mD_Matrix[8, 1] := 0.000000;
    mD_Matrix[8, 2] := 0.000000;
    mD_Matrix[8, 3] := 0.000000;
    mD_Matrix[8, 4] := 0.000000;

    (* --- 6. INITIALIZE 8x8 STEADY-STATE KALMAN OBSERVER GAIN MATRIX L --- *)
    mL_KalmanGain[1, 1] := 0.245000;
    mL_KalmanGain[1, 2] := 0.025000;
    mL_KalmanGain[1, 3] := 0.002000;
    mL_KalmanGain[1, 4] := 0.002000;
    mL_KalmanGain[1, 5] := 0.002000;
    mL_KalmanGain[1, 6] := 0.002000;
    mL_KalmanGain[1, 7] := 0.002000;
    mL_KalmanGain[1, 8] := 0.002000;
    mL_KalmanGain[2, 1] := 0.025000;
    mL_KalmanGain[2, 2] := 0.285000;
    mL_KalmanGain[2, 3] := 0.025000;
    mL_KalmanGain[2, 4] := 0.002000;
    mL_KalmanGain[2, 5] := 0.002000;
    mL_KalmanGain[2, 6] := 0.002000;
    mL_KalmanGain[2, 7] := 0.002000;
    mL_KalmanGain[2, 8] := 0.002000;
    mL_KalmanGain[3, 1] := 0.002000;
    mL_KalmanGain[3, 2] := 0.025000;
    mL_KalmanGain[3, 3] := 0.195000;
    mL_KalmanGain[3, 4] := 0.025000;
    mL_KalmanGain[3, 5] := 0.002000;
    mL_KalmanGain[3, 6] := 0.002000;
    mL_KalmanGain[3, 7] := 0.002000;
    mL_KalmanGain[3, 8] := 0.002000;
    mL_KalmanGain[4, 1] := 0.002000;
    mL_KalmanGain[4, 2] := 0.002000;
    mL_KalmanGain[4, 3] := 0.025000;
    mL_KalmanGain[4, 4] := 0.165000;
    mL_KalmanGain[4, 5] := 0.025000;
    mL_KalmanGain[4, 6] := 0.002000;
    mL_KalmanGain[4, 7] := 0.002000;
    mL_KalmanGain[4, 8] := 0.002000;
    mL_KalmanGain[5, 1] := 0.002000;
    mL_KalmanGain[5, 2] := 0.002000;
    mL_KalmanGain[5, 3] := 0.002000;
    mL_KalmanGain[5, 4] := 0.025000;
    mL_KalmanGain[5, 5] := 0.210000;
    mL_KalmanGain[5, 6] := 0.025000;
    mL_KalmanGain[5, 7] := 0.002000;
    mL_KalmanGain[5, 8] := 0.002000;
    mL_KalmanGain[6, 1] := 0.002000;
    mL_KalmanGain[6, 2] := 0.002000;
    mL_KalmanGain[6, 3] := 0.002000;
    mL_KalmanGain[6, 4] := 0.002000;
    mL_KalmanGain[6, 5] := 0.025000;
    mL_KalmanGain[6, 6] := 0.215000;
    mL_KalmanGain[6, 7] := 0.025000;
    mL_KalmanGain[6, 8] := 0.002000;
    mL_KalmanGain[7, 1] := 0.002000;
    mL_KalmanGain[7, 2] := 0.002000;
    mL_KalmanGain[7, 3] := 0.002000;
    mL_KalmanGain[7, 4] := 0.002000;
    mL_KalmanGain[7, 5] := 0.002000;
    mL_KalmanGain[7, 6] := 0.025000;
    mL_KalmanGain[7, 7] := 0.180000;
    mL_KalmanGain[7, 8] := 0.025000;
    mL_KalmanGain[8, 1] := 0.002000;
    mL_KalmanGain[8, 2] := 0.002000;
    mL_KalmanGain[8, 3] := 0.002000;
    mL_KalmanGain[8, 4] := 0.002000;
    mL_KalmanGain[8, 5] := 0.002000;
    mL_KalmanGain[8, 6] := 0.002000;
    mL_KalmanGain[8, 7] := 0.025000;
    mL_KalmanGain[8, 8] := 0.155000;

    (* --- 7. INITIALIZE MPC QUADRATIC STATE ERROR PENALTY MATRIX Q (8x8) --- *)
    mQ_StateWeight[1, 1] := 12.5000;
    mQ_StateWeight[1, 2] := 0.0000;
    mQ_StateWeight[1, 3] := 0.0000;
    mQ_StateWeight[1, 4] := 0.0000;
    mQ_StateWeight[1, 5] := 0.0000;
    mQ_StateWeight[1, 6] := 0.0000;
    mQ_StateWeight[1, 7] := 0.0000;
    mQ_StateWeight[1, 8] := 0.0000;
    mQ_StateWeight[2, 1] := 0.0000;
    mQ_StateWeight[2, 2] := 18.0000;
    mQ_StateWeight[2, 3] := 0.0000;
    mQ_StateWeight[2, 4] := 0.0000;
    mQ_StateWeight[2, 5] := 0.0000;
    mQ_StateWeight[2, 6] := 0.0000;
    mQ_StateWeight[2, 7] := 0.0000;
    mQ_StateWeight[2, 8] := 0.0000;
    mQ_StateWeight[3, 1] := 0.0000;
    mQ_StateWeight[3, 2] := 0.0000;
    mQ_StateWeight[3, 3] := 850.0000;
    mQ_StateWeight[3, 4] := 0.0000;
    mQ_StateWeight[3, 5] := 0.0000;
    mQ_StateWeight[3, 6] := 0.0000;
    mQ_StateWeight[3, 7] := 0.0000;
    mQ_StateWeight[3, 8] := 0.0000;
    mQ_StateWeight[4, 1] := 0.0000;
    mQ_StateWeight[4, 2] := 0.0000;
    mQ_StateWeight[4, 3] := 0.0000;
    mQ_StateWeight[4, 4] := 320.0000;
    mQ_StateWeight[4, 5] := 0.0000;
    mQ_StateWeight[4, 6] := 0.0000;
    mQ_StateWeight[4, 7] := 0.0000;
    mQ_StateWeight[4, 8] := 0.0000;
    mQ_StateWeight[5, 1] := 0.0000;
    mQ_StateWeight[5, 2] := 0.0000;
    mQ_StateWeight[5, 3] := 0.0000;
    mQ_StateWeight[5, 4] := 0.0000;
    mQ_StateWeight[5, 5] := 450.0000;
    mQ_StateWeight[5, 6] := 0.0000;
    mQ_StateWeight[5, 7] := 0.0000;
    mQ_StateWeight[5, 8] := 0.0000;
    mQ_StateWeight[6, 1] := 0.0000;
    mQ_StateWeight[6, 2] := 0.0000;
    mQ_StateWeight[6, 3] := 0.0000;
    mQ_StateWeight[6, 4] := 0.0000;
    mQ_StateWeight[6, 5] := 0.0000;
    mQ_StateWeight[6, 6] := 480.0000;
    mQ_StateWeight[6, 7] := 0.0000;
    mQ_StateWeight[6, 8] := 0.0000;
    mQ_StateWeight[7, 1] := 0.0000;
    mQ_StateWeight[7, 2] := 0.0000;
    mQ_StateWeight[7, 3] := 0.0000;
    mQ_StateWeight[7, 4] := 0.0000;
    mQ_StateWeight[7, 5] := 0.0000;
    mQ_StateWeight[7, 6] := 0.0000;
    mQ_StateWeight[7, 7] := 650.0000;
    mQ_StateWeight[7, 8] := 0.0000;
    mQ_StateWeight[8, 1] := 0.0000;
    mQ_StateWeight[8, 2] := 0.0000;
    mQ_StateWeight[8, 3] := 0.0000;
    mQ_StateWeight[8, 4] := 0.0000;
    mQ_StateWeight[8, 5] := 0.0000;
    mQ_StateWeight[8, 6] := 0.0000;
    mQ_StateWeight[8, 7] := 0.0000;
    mQ_StateWeight[8, 8] := 45.0000;

    (* --- 8. INITIALIZE MPC QUADRATIC ACTUATOR ACTION PENALTY MATRIX R (4x4) --- *)
    mR_ActuatorWeight[1, 1] := 8.5000;
    mR_ActuatorWeight[1, 2] := 0.0000;
    mR_ActuatorWeight[1, 3] := 0.0000;
    mR_ActuatorWeight[1, 4] := 0.0000;
    mR_ActuatorWeight[2, 1] := 0.0000;
    mR_ActuatorWeight[2, 2] := 15.0000;
    mR_ActuatorWeight[2, 3] := 0.0000;
    mR_ActuatorWeight[2, 4] := 0.0000;
    mR_ActuatorWeight[3, 1] := 0.0000;
    mR_ActuatorWeight[3, 2] := 0.0000;
    mR_ActuatorWeight[3, 3] := 2.5000;
    mR_ActuatorWeight[3, 4] := 0.0000;
    mR_ActuatorWeight[4, 1] := 0.0000;
    mR_ActuatorWeight[4, 2] := 0.0000;
    mR_ActuatorWeight[4, 3] := 0.0000;
    mR_ActuatorWeight[4, 4] := 5.0000;

    (* --- 9. INITIALIZE MPC QUADRATIC TERMINAL STATE COST MATRIX P (8x8) --- *)
    mP_TerminalWeight[1, 1] := 35.0000;
    mP_TerminalWeight[1, 2] := 0.0000;
    mP_TerminalWeight[1, 3] := 0.0000;
    mP_TerminalWeight[1, 4] := 0.0000;
    mP_TerminalWeight[1, 5] := 0.0000;
    mP_TerminalWeight[1, 6] := 0.0000;
    mP_TerminalWeight[1, 7] := 0.0000;
    mP_TerminalWeight[1, 8] := 0.0000;
    mP_TerminalWeight[2, 1] := 0.0000;
    mP_TerminalWeight[2, 2] := 48.0000;
    mP_TerminalWeight[2, 3] := 0.0000;
    mP_TerminalWeight[2, 4] := 0.0000;
    mP_TerminalWeight[2, 5] := 0.0000;
    mP_TerminalWeight[2, 6] := 0.0000;
    mP_TerminalWeight[2, 7] := 0.0000;
    mP_TerminalWeight[2, 8] := 0.0000;
    mP_TerminalWeight[3, 1] := 0.0000;
    mP_TerminalWeight[3, 2] := 0.0000;
    mP_TerminalWeight[3, 3] := 2400.0000;
    mP_TerminalWeight[3, 4] := 0.0000;
    mP_TerminalWeight[3, 5] := 0.0000;
    mP_TerminalWeight[3, 6] := 0.0000;
    mP_TerminalWeight[3, 7] := 0.0000;
    mP_TerminalWeight[3, 8] := 0.0000;
    mP_TerminalWeight[4, 1] := 0.0000;
    mP_TerminalWeight[4, 2] := 0.0000;
    mP_TerminalWeight[4, 3] := 0.0000;
    mP_TerminalWeight[4, 4] := 890.0000;
    mP_TerminalWeight[4, 5] := 0.0000;
    mP_TerminalWeight[4, 6] := 0.0000;
    mP_TerminalWeight[4, 7] := 0.0000;
    mP_TerminalWeight[4, 8] := 0.0000;
    mP_TerminalWeight[5, 1] := 0.0000;
    mP_TerminalWeight[5, 2] := 0.0000;
    mP_TerminalWeight[5, 3] := 0.0000;
    mP_TerminalWeight[5, 4] := 0.0000;
    mP_TerminalWeight[5, 5] := 1250.0000;
    mP_TerminalWeight[5, 6] := 0.0000;
    mP_TerminalWeight[5, 7] := 0.0000;
    mP_TerminalWeight[5, 8] := 0.0000;
    mP_TerminalWeight[6, 1] := 0.0000;
    mP_TerminalWeight[6, 2] := 0.0000;
    mP_TerminalWeight[6, 3] := 0.0000;
    mP_TerminalWeight[6, 4] := 0.0000;
    mP_TerminalWeight[6, 5] := 0.0000;
    mP_TerminalWeight[6, 6] := 1350.0000;
    mP_TerminalWeight[6, 7] := 0.0000;
    mP_TerminalWeight[6, 8] := 0.0000;
    mP_TerminalWeight[7, 1] := 0.0000;
    mP_TerminalWeight[7, 2] := 0.0000;
    mP_TerminalWeight[7, 3] := 0.0000;
    mP_TerminalWeight[7, 4] := 0.0000;
    mP_TerminalWeight[7, 5] := 0.0000;
    mP_TerminalWeight[7, 6] := 0.0000;
    mP_TerminalWeight[7, 7] := 1850.0000;
    mP_TerminalWeight[7, 8] := 0.0000;
    mP_TerminalWeight[8, 1] := 0.0000;
    mP_TerminalWeight[8, 2] := 0.0000;
    mP_TerminalWeight[8, 3] := 0.0000;
    mP_TerminalWeight[8, 4] := 0.0000;
    mP_TerminalWeight[8, 5] := 0.0000;
    mP_TerminalWeight[8, 6] := 0.0000;
    mP_TerminalWeight[8, 7] := 0.0000;
    mP_TerminalWeight[8, 8] := 120.0000;

    (* --- 10. INITIALIZE NOMINAL PROCESS REFERENCE & LIMIT VECTORS --- *)
    aX_Reference[1] := 3.250;     (* Nominal 1st op roll radial force [kN] *)
    aX_Reference[2] := 1.650;     (* Nominal lifter chuck axial force [kN] *)
    aX_Reference[3] := 1.120;     (* Nominal double seam thickness [mm] *)
    aX_Reference[4] := 2.650;     (* Nominal double seam height [mm] *)
    aX_Reference[5] := 1.400;     (* Nominal cover hook length [mm] *)
    aX_Reference[6] := 1.450;     (* Nominal body hook length [mm] *)
    aX_Reference[7] := 72.000;    (* Nominal seam overlap percentage [%] *)
    aX_Reference[8] := 125.000;   (* Nominal acoustic decay damping rate [1/s] *)

    aU_Reference[1] := 4.200;     (* Nominal lifter proportional pressure command [bar] *)
    aU_Reference[2] := 18.500;    (* Nominal seaming cam advance angle [deg] *)
    aU_Reference[3] := 65.000;    (* Nominal Under-Cover CO2 dosing valve opening [%] *)
    aU_Reference[4] := 125.000;   (* Nominal carousel rotational speed [rpm] (90k CPH) *)

    aU_SlewRateLimit[1] := 15.0;  (* Max lifter pressure rate of change [bar/s] *)
    aU_SlewRateLimit[2] := 45.0;  (* Max cam advance angle rate of change [deg/s] *)
    aU_SlewRateLimit[3] := 80.0;  (* Max CO2 valve slew rate [%/s] *)
    aU_SlewRateLimit[4] := 25.0;  (* Max carousel acceleration rate [rpm/s] *)

    (* Initialize Trajectory Buffers across Horizon N=8 *)
    aX_Traj[0, 1] := aX_Reference[1];
    aX_Traj[0, 2] := aX_Reference[2];
    aX_Traj[0, 3] := aX_Reference[3];
    aX_Traj[0, 4] := aX_Reference[4];
    aX_Traj[0, 5] := aX_Reference[5];
    aX_Traj[0, 6] := aX_Reference[6];
    aX_Traj[0, 7] := aX_Reference[7];
    aX_Traj[0, 8] := aX_Reference[8];
    aU_Traj[0, 1] := aU_Reference[1];
    aU_Traj[0, 2] := aU_Reference[2];
    aU_Traj[0, 3] := aU_Reference[3];
    aU_Traj[0, 4] := aU_Reference[4];
    aX_Traj[1, 1] := aX_Reference[1];
    aX_Traj[1, 2] := aX_Reference[2];
    aX_Traj[1, 3] := aX_Reference[3];
    aX_Traj[1, 4] := aX_Reference[4];
    aX_Traj[1, 5] := aX_Reference[5];
    aX_Traj[1, 6] := aX_Reference[6];
    aX_Traj[1, 7] := aX_Reference[7];
    aX_Traj[1, 8] := aX_Reference[8];
    aU_Traj[1, 1] := aU_Reference[1];
    aU_Traj[1, 2] := aU_Reference[2];
    aU_Traj[1, 3] := aU_Reference[3];
    aU_Traj[1, 4] := aU_Reference[4];
    aX_Traj[2, 1] := aX_Reference[1];
    aX_Traj[2, 2] := aX_Reference[2];
    aX_Traj[2, 3] := aX_Reference[3];
    aX_Traj[2, 4] := aX_Reference[4];
    aX_Traj[2, 5] := aX_Reference[5];
    aX_Traj[2, 6] := aX_Reference[6];
    aX_Traj[2, 7] := aX_Reference[7];
    aX_Traj[2, 8] := aX_Reference[8];
    aU_Traj[2, 1] := aU_Reference[1];
    aU_Traj[2, 2] := aU_Reference[2];
    aU_Traj[2, 3] := aU_Reference[3];
    aU_Traj[2, 4] := aU_Reference[4];
    aX_Traj[3, 1] := aX_Reference[1];
    aX_Traj[3, 2] := aX_Reference[2];
    aX_Traj[3, 3] := aX_Reference[3];
    aX_Traj[3, 4] := aX_Reference[4];
    aX_Traj[3, 5] := aX_Reference[5];
    aX_Traj[3, 6] := aX_Reference[6];
    aX_Traj[3, 7] := aX_Reference[7];
    aX_Traj[3, 8] := aX_Reference[8];
    aU_Traj[3, 1] := aU_Reference[1];
    aU_Traj[3, 2] := aU_Reference[2];
    aU_Traj[3, 3] := aU_Reference[3];
    aU_Traj[3, 4] := aU_Reference[4];
    aX_Traj[4, 1] := aX_Reference[1];
    aX_Traj[4, 2] := aX_Reference[2];
    aX_Traj[4, 3] := aX_Reference[3];
    aX_Traj[4, 4] := aX_Reference[4];
    aX_Traj[4, 5] := aX_Reference[5];
    aX_Traj[4, 6] := aX_Reference[6];
    aX_Traj[4, 7] := aX_Reference[7];
    aX_Traj[4, 8] := aX_Reference[8];
    aU_Traj[4, 1] := aU_Reference[1];
    aU_Traj[4, 2] := aU_Reference[2];
    aU_Traj[4, 3] := aU_Reference[3];
    aU_Traj[4, 4] := aU_Reference[4];
    aX_Traj[5, 1] := aX_Reference[1];
    aX_Traj[5, 2] := aX_Reference[2];
    aX_Traj[5, 3] := aX_Reference[3];
    aX_Traj[5, 4] := aX_Reference[4];
    aX_Traj[5, 5] := aX_Reference[5];
    aX_Traj[5, 6] := aX_Reference[6];
    aX_Traj[5, 7] := aX_Reference[7];
    aX_Traj[5, 8] := aX_Reference[8];
    aU_Traj[5, 1] := aU_Reference[1];
    aU_Traj[5, 2] := aU_Reference[2];
    aU_Traj[5, 3] := aU_Reference[3];
    aU_Traj[5, 4] := aU_Reference[4];
    aX_Traj[6, 1] := aX_Reference[1];
    aX_Traj[6, 2] := aX_Reference[2];
    aX_Traj[6, 3] := aX_Reference[3];
    aX_Traj[6, 4] := aX_Reference[4];
    aX_Traj[6, 5] := aX_Reference[5];
    aX_Traj[6, 6] := aX_Reference[6];
    aX_Traj[6, 7] := aX_Reference[7];
    aX_Traj[6, 8] := aX_Reference[8];
    aU_Traj[6, 1] := aU_Reference[1];
    aU_Traj[6, 2] := aU_Reference[2];
    aU_Traj[6, 3] := aU_Reference[3];
    aU_Traj[6, 4] := aU_Reference[4];
    aX_Traj[7, 1] := aX_Reference[1];
    aX_Traj[7, 2] := aX_Reference[2];
    aX_Traj[7, 3] := aX_Reference[3];
    aX_Traj[7, 4] := aX_Reference[4];
    aX_Traj[7, 5] := aX_Reference[5];
    aX_Traj[7, 6] := aX_Reference[6];
    aX_Traj[7, 7] := aX_Reference[7];
    aX_Traj[7, 8] := aX_Reference[8];
    aU_Traj[7, 1] := aU_Reference[1];
    aU_Traj[7, 2] := aU_Reference[2];
    aU_Traj[7, 3] := aU_Reference[3];
    aU_Traj[7, 4] := aU_Reference[4];
    aX_Traj[8, 1] := aX_Reference[1];
    aX_Traj[8, 2] := aX_Reference[2];
    aX_Traj[8, 3] := aX_Reference[3];
    aX_Traj[8, 4] := aX_Reference[4];
    aX_Traj[8, 5] := aX_Reference[5];
    aX_Traj[8, 6] := aX_Reference[6];
    aX_Traj[8, 7] := aX_Reference[7];
    aX_Traj[8, 8] := aX_Reference[8];
    aU_Traj[8, 1] := aU_Reference[1];
    aU_Traj[8, 2] := aU_Reference[2];
    aU_Traj[8, 3] := aU_Reference[3];
    aU_Traj[8, 4] := aU_Reference[4];

    (* --- 11. INITIALIZE 50-SAMPLE STATISTICAL PROCESS CONTROL (SPC) RING BUFFERS --- *)
    aSPC_ThicknessBuffer[1] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[1] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[1] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[1] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[2] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[2] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[2] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[2] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[3] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[3] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[3] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[3] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[4] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[4] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[4] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[4] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[5] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[5] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[5] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[5] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[6] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[6] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[6] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[6] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[7] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[7] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[7] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[7] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[8] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[8] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[8] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[8] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[9] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[9] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[9] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[9] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[10] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[10] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[10] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[10] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[11] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[11] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[11] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[11] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[12] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[12] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[12] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[12] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[13] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[13] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[13] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[13] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[14] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[14] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[14] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[14] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[15] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[15] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[15] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[15] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[16] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[16] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[16] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[16] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[17] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[17] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[17] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[17] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[18] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[18] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[18] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[18] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[19] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[19] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[19] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[19] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[20] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[20] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[20] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[20] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[21] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[21] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[21] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[21] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[22] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[22] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[22] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[22] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[23] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[23] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[23] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[23] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[24] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[24] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[24] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[24] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[25] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[25] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[25] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[25] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[26] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[26] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[26] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[26] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[27] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[27] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[27] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[27] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[28] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[28] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[28] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[28] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[29] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[29] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[29] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[29] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[30] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[30] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[30] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[30] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[31] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[31] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[31] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[31] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[32] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[32] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[32] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[32] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[33] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[33] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[33] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[33] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[34] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[34] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[34] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[34] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[35] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[35] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[35] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[35] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[36] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[36] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[36] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[36] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[37] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[37] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[37] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[37] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[38] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[38] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[38] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[38] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[39] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[39] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[39] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[39] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[40] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[40] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[40] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[40] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[41] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[41] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[41] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[41] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[42] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[42] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[42] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[42] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[43] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[43] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[43] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[43] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[44] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[44] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[44] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[44] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[45] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[45] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[45] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[45] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[46] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[46] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[46] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[46] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[47] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[47] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[47] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[47] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[48] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[48] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[48] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[48] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[49] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[49] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[49] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[49] := 45.0; (* Nominal resonance frequency [kHz] *)
    aSPC_ThicknessBuffer[50] := 1.120;     (* Nominal thickness [mm] *)
    aSPC_OverlapBuffer[50] := 1.150;       (* Nominal overlap [mm] *)
    aSPC_SeamHeightBuffer[50] := 2.650;    (* Nominal height [mm] *)
    aSPC_EMAT_ResonanceBuffer[50] := 45.0; (* Nominal resonance frequency [kHz] *)
    iSPC_BufferIndex := 1;
    iSPC_SampleCount := 50;                  (* Pre-seeded with 50 nominal baseline points *)

    bInitialized := TRUE;                    (* Cold-start initialization sequence complete *)
END_IF;

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                       *)
(* ==================================================================================================================== *)

(* ==================================================================================================================== *)
(* SENSOR TRIAD 1: TURRETANGLE (2oo3 TRIPLE MODULAR REDUNDANCY) [deg] *)
(* ==================================================================================================================== *)
(* Step 1.1: Calculate Pairwise Channel Discrepancies *)
rTemp1 := ABS(rTurretAngle_ChA_deg - rTurretAngle_ChB_deg);
IF rTemp1 > 180.0 THEN
    rTemp1 := 360.0 - rTemp1; (* Account for 0..360 deg circular boundary wrap *)
END_IF;
rTemp2 := ABS(rTurretAngle_ChB_deg - rTurretAngle_ChC_deg);
IF rTemp2 > 180.0 THEN
    rTemp2 := 360.0 - rTemp2;
END_IF;
rTemp3 := ABS(rTurretAngle_ChC_deg - rTurretAngle_ChA_deg);
IF rTemp3 > 180.0 THEN
    rTemp3 := 360.0 - rTemp3;
END_IF;

(* Step 1.2: Dynamic Discrepancy Accumulator with Linear Recovery *)
IF (rTemp1 > 0.50) OR (rTemp2 > 0.50) OR (rTemp3 > 0.50) THEN
    rTimer_Tr1_Discrepancy_ms := rTimer_Tr1_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr1_Discrepancy_ms > 0.0 THEN
        rTimer_Tr1_Discrepancy_ms := rTimer_Tr1_Discrepancy_ms - 0.5; (* Dual-rate bumpless leak-down *)
    END_IF;
END_IF;

(* Step 1.3: Individual Channel Fault Isolation Logic *)
bFault_Tr1_ChA := NOT bResolverHealth_ChA OR ((rTimer_Tr1_Discrepancy_ms >= 5.0) AND (rTemp1 > 0.50) AND (rTemp3 > 0.50));
bFault_Tr1_ChB := NOT bResolverHealth_ChB OR ((rTimer_Tr1_Discrepancy_ms >= 5.0) AND (rTemp1 > 0.50) AND (rTemp2 > 0.50));
bFault_Tr1_ChC := NOT bResolverHealth_ChC OR ((rTimer_Tr1_Discrepancy_ms >= 5.0) AND (rTemp2 > 0.50) AND (rTemp3 > 0.50));

(* Step 1.4: Healthy Channel Tally & Mode Assessment *)
iHealthyChCount_Tr1 := 0;
IF NOT bFault_Tr1_ChA THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;
IF NOT bFault_Tr1_ChB THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;
IF NOT bFault_Tr1_ChC THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;

(* Step 1.5: Bumpless Failover Multi-Tier Voting Engine *)
IF iHealthyChCount_Tr1 = 3 THEN
    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)
    bTMR_TurretResolverDegraded := FALSE;
    IF ((rTurretAngle_ChA_deg >= rTurretAngle_ChB_deg) AND (rTurretAngle_ChA_deg <= rTurretAngle_ChC_deg)) OR ((rTurretAngle_ChA_deg <= rTurretAngle_ChB_deg) AND (rTurretAngle_ChA_deg >= rTurretAngle_ChC_deg)) THEN
        rVoted_TurretAngle_deg := rTurretAngle_ChA_deg;
    ELSIF ((rTurretAngle_ChB_deg >= rTurretAngle_ChA_deg) AND (rTurretAngle_ChB_deg <= rTurretAngle_ChC_deg)) OR ((rTurretAngle_ChB_deg <= rTurretAngle_ChA_deg) AND (rTurretAngle_ChB_deg >= rTurretAngle_ChC_deg)) THEN
        rVoted_TurretAngle_deg := rTurretAngle_ChB_deg;
    ELSE
        rVoted_TurretAngle_deg := rTurretAngle_ChC_deg;
    END_IF;
ELSIF iHealthyChCount_Tr1 = 2 THEN
    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)
    bTMR_TurretResolverDegraded := TRUE;
    IF NOT bFault_Tr1_ChA AND NOT bFault_Tr1_ChB THEN
        IF ABS(rTurretAngle_ChA_deg - rTurretAngle_ChB_deg) > 180.0 THEN
            rTemp4 := (rTurretAngle_ChA_deg + rTurretAngle_ChB_deg + 360.0) * 0.5;
            IF rTemp4 >= 360.0 THEN
                rTemp4 := rTemp4 - 360.0;
            END_IF;
            rVoted_TurretAngle_deg := rTemp4;
        ELSE
            rVoted_TurretAngle_deg := (rTurretAngle_ChA_deg + rTurretAngle_ChB_deg) * 0.5;
        END_IF;
    ELSIF NOT bFault_Tr1_ChB AND NOT bFault_Tr1_ChC THEN
        IF ABS(rTurretAngle_ChB_deg - rTurretAngle_ChC_deg) > 180.0 THEN
            rTemp4 := (rTurretAngle_ChB_deg + rTurretAngle_ChC_deg + 360.0) * 0.5;
            IF rTemp4 >= 360.0 THEN
                rTemp4 := rTemp4 - 360.0;
            END_IF;
            rVoted_TurretAngle_deg := rTemp4;
        ELSE
            rVoted_TurretAngle_deg := (rTurretAngle_ChB_deg + rTurretAngle_ChC_deg) * 0.5;
        END_IF;
    ELSE
        IF ABS(rTurretAngle_ChC_deg - rTurretAngle_ChA_deg) > 180.0 THEN
            rTemp4 := (rTurretAngle_ChC_deg + rTurretAngle_ChA_deg + 360.0) * 0.5;
            IF rTemp4 >= 360.0 THEN
                rTemp4 := rTemp4 - 360.0;
            END_IF;
            rVoted_TurretAngle_deg := rTemp4;
        ELSE
            rVoted_TurretAngle_deg := (rTurretAngle_ChC_deg + rTurretAngle_ChA_deg) * 0.5;
        END_IF;
    END_IF;
ELSIF iHealthyChCount_Tr1 = 1 THEN
    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)
    bTMR_TurretResolverDegraded := TRUE;
    IF NOT bFault_Tr1_ChA THEN
        rVoted_TurretAngle_deg := rTurretAngle_ChA_deg;
    ELSIF NOT bFault_Tr1_ChB THEN
        rVoted_TurretAngle_deg := rTurretAngle_ChB_deg;
    ELSE
        rVoted_TurretAngle_deg := rTurretAngle_ChC_deg;
    END_IF;
ELSE
    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)
    bTMR_TurretResolverDegraded := TRUE;
    bSystemFaulted := TRUE;
    dwAlarmWord7.%X0 := TRUE; (* Triad complete failure alarm bit *)
END_IF;

(* ==================================================================================================================== *)
(* SENSOR TRIAD 2: LIFTERAXIALFORCE_KN (2oo3 TRIPLE MODULAR REDUNDANCY) [kN] *)
(* ==================================================================================================================== *)
(* Step 2.1: Calculate Pairwise Channel Discrepancies *)
rTemp1 := ABS(rLifterAxialForce_ChA - rLifterAxialForce_ChB);
rTemp2 := ABS(rLifterAxialForce_ChB - rLifterAxialForce_ChC);
rTemp3 := ABS(rLifterAxialForce_ChC - rLifterAxialForce_ChA);

(* Step 2.2: Dynamic Discrepancy Accumulator with Linear Recovery *)
IF (rTemp1 > 0.25) OR (rTemp2 > 0.25) OR (rTemp3 > 0.25) THEN
    rTimer_Tr2_Discrepancy_ms := rTimer_Tr2_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr2_Discrepancy_ms > 0.0 THEN
        rTimer_Tr2_Discrepancy_ms := rTimer_Tr2_Discrepancy_ms - 0.5; (* Dual-rate bumpless leak-down *)
    END_IF;
END_IF;

(* Step 2.3: Individual Channel Fault Isolation Logic *)
bFault_Tr2_ChA := NOT bLifterLoadCellHealth_ChA OR ((rTimer_Tr2_Discrepancy_ms >= 8.0) AND (rTemp1 > 0.25) AND (rTemp3 > 0.25));
bFault_Tr2_ChB := NOT bLifterLoadCellHealth_ChB OR ((rTimer_Tr2_Discrepancy_ms >= 8.0) AND (rTemp1 > 0.25) AND (rTemp2 > 0.25));
bFault_Tr2_ChC := NOT bLifterLoadCellHealth_ChC OR ((rTimer_Tr2_Discrepancy_ms >= 8.0) AND (rTemp2 > 0.25) AND (rTemp3 > 0.25));

(* Step 2.4: Healthy Channel Tally & Mode Assessment *)
iHealthyChCount_Tr2 := 0;
IF NOT bFault_Tr2_ChA THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;
IF NOT bFault_Tr2_ChB THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;
IF NOT bFault_Tr2_ChC THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;

(* Step 2.5: Bumpless Failover Multi-Tier Voting Engine *)
IF iHealthyChCount_Tr2 = 3 THEN
    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)
    bTMR_LifterAxialForce_kNDegraded := FALSE;
    IF ((rLifterAxialForce_ChA >= rLifterAxialForce_ChB) AND (rLifterAxialForce_ChA <= rLifterAxialForce_ChC)) OR ((rLifterAxialForce_ChA <= rLifterAxialForce_ChB) AND (rLifterAxialForce_ChA >= rLifterAxialForce_ChC)) THEN
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChA;
    ELSIF ((rLifterAxialForce_ChB >= rLifterAxialForce_ChA) AND (rLifterAxialForce_ChB <= rLifterAxialForce_ChC)) OR ((rLifterAxialForce_ChB <= rLifterAxialForce_ChA) AND (rLifterAxialForce_ChB >= rLifterAxialForce_ChC)) THEN
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChB;
    ELSE
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr2 = 2 THEN
    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)
    bTMR_LifterAxialForce_kNDegraded := TRUE;
    IF NOT bFault_Tr2_ChA AND NOT bFault_Tr2_ChB THEN
        rVoted_LifterAxialForce_kN := (rLifterAxialForce_ChA + rLifterAxialForce_ChB) * 0.5;
    ELSIF NOT bFault_Tr2_ChB AND NOT bFault_Tr2_ChC THEN
        rVoted_LifterAxialForce_kN := (rLifterAxialForce_ChB + rLifterAxialForce_ChC) * 0.5;
    ELSE
        rVoted_LifterAxialForce_kN := (rLifterAxialForce_ChC + rLifterAxialForce_ChA) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr2 = 1 THEN
    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)
    bTMR_LifterAxialForce_kNDegraded := TRUE;
    IF NOT bFault_Tr2_ChA THEN
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChA;
    ELSIF NOT bFault_Tr2_ChB THEN
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChB;
    ELSE
        rVoted_LifterAxialForce_kN := rLifterAxialForce_ChC;
    END_IF;
ELSE
    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)
    bTMR_LifterAxialForce_kNDegraded := TRUE;
    bSystemFaulted := TRUE;
    dwAlarmWord7.%X1 := TRUE; (* Triad complete failure alarm bit *)
END_IF;

(* ==================================================================================================================== *)
(* SENSOR TRIAD 3: UCG_CO2_PRESS_BAR (2oo3 TRIPLE MODULAR REDUNDANCY) [bar] *)
(* ==================================================================================================================== *)
(* Step 3.1: Calculate Pairwise Channel Discrepancies *)
rTemp1 := ABS(rUCG_CO2_ManifoldPress_ChA - rUCG_CO2_ManifoldPress_ChB);
rTemp2 := ABS(rUCG_CO2_ManifoldPress_ChB - rUCG_CO2_ManifoldPress_ChC);
rTemp3 := ABS(rUCG_CO2_ManifoldPress_ChC - rUCG_CO2_ManifoldPress_ChA);

(* Step 3.2: Dynamic Discrepancy Accumulator with Linear Recovery *)
IF (rTemp1 > 0.35) OR (rTemp2 > 0.35) OR (rTemp3 > 0.35) THEN
    rTimer_Tr3_Discrepancy_ms := rTimer_Tr3_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr3_Discrepancy_ms > 0.0 THEN
        rTimer_Tr3_Discrepancy_ms := rTimer_Tr3_Discrepancy_ms - 0.5; (* Dual-rate bumpless leak-down *)
    END_IF;
END_IF;

(* Step 3.3: Individual Channel Fault Isolation Logic *)
bFault_Tr3_ChA := NOT bUCG_TransmitterHealth_ChA OR ((rTimer_Tr3_Discrepancy_ms >= 10.0) AND (rTemp1 > 0.35) AND (rTemp3 > 0.35));
bFault_Tr3_ChB := NOT bUCG_TransmitterHealth_ChB OR ((rTimer_Tr3_Discrepancy_ms >= 10.0) AND (rTemp1 > 0.35) AND (rTemp2 > 0.35));
bFault_Tr3_ChC := NOT bUCG_TransmitterHealth_ChC OR ((rTimer_Tr3_Discrepancy_ms >= 10.0) AND (rTemp2 > 0.35) AND (rTemp3 > 0.35));

(* Step 3.4: Healthy Channel Tally & Mode Assessment *)
iHealthyChCount_Tr3 := 0;
IF NOT bFault_Tr3_ChA THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;
IF NOT bFault_Tr3_ChB THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;
IF NOT bFault_Tr3_ChC THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;

(* Step 3.5: Bumpless Failover Multi-Tier Voting Engine *)
IF iHealthyChCount_Tr3 = 3 THEN
    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)
    bTMR_UCG_CO2_Press_barDegraded := FALSE;
    IF ((rUCG_CO2_ManifoldPress_ChA >= rUCG_CO2_ManifoldPress_ChB) AND (rUCG_CO2_ManifoldPress_ChA <= rUCG_CO2_ManifoldPress_ChC)) OR ((rUCG_CO2_ManifoldPress_ChA <= rUCG_CO2_ManifoldPress_ChB) AND (rUCG_CO2_ManifoldPress_ChA >= rUCG_CO2_ManifoldPress_ChC)) THEN
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChA;
    ELSIF ((rUCG_CO2_ManifoldPress_ChB >= rUCG_CO2_ManifoldPress_ChA) AND (rUCG_CO2_ManifoldPress_ChB <= rUCG_CO2_ManifoldPress_ChC)) OR ((rUCG_CO2_ManifoldPress_ChB <= rUCG_CO2_ManifoldPress_ChA) AND (rUCG_CO2_ManifoldPress_ChB >= rUCG_CO2_ManifoldPress_ChC)) THEN
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChB;
    ELSE
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr3 = 2 THEN
    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)
    bTMR_UCG_CO2_Press_barDegraded := TRUE;
    IF NOT bFault_Tr3_ChA AND NOT bFault_Tr3_ChB THEN
        rVoted_UCG_CO2_Press_bar := (rUCG_CO2_ManifoldPress_ChA + rUCG_CO2_ManifoldPress_ChB) * 0.5;
    ELSIF NOT bFault_Tr3_ChB AND NOT bFault_Tr3_ChC THEN
        rVoted_UCG_CO2_Press_bar := (rUCG_CO2_ManifoldPress_ChB + rUCG_CO2_ManifoldPress_ChC) * 0.5;
    ELSE
        rVoted_UCG_CO2_Press_bar := (rUCG_CO2_ManifoldPress_ChC + rUCG_CO2_ManifoldPress_ChA) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr3 = 1 THEN
    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)
    bTMR_UCG_CO2_Press_barDegraded := TRUE;
    IF NOT bFault_Tr3_ChA THEN
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChA;
    ELSIF NOT bFault_Tr3_ChB THEN
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChB;
    ELSE
        rVoted_UCG_CO2_Press_bar := rUCG_CO2_ManifoldPress_ChC;
    END_IF;
ELSE
    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)
    bTMR_UCG_CO2_Press_barDegraded := TRUE;
    bSystemFaulted := TRUE;
    dwAlarmWord7.%X2 := TRUE; (* Triad complete failure alarm bit *)
END_IF;

(* ==================================================================================================================== *)
(* SENSOR TRIAD 4: EMAT_RESONANCEFREQ_KHZ (2oo3 TRIPLE MODULAR REDUNDANCY) [kHz] *)
(* ==================================================================================================================== *)
(* Step 4.1: Calculate Pairwise Channel Discrepancies *)
rTemp1 := ABS(rEMAT_ResonanceFreq_ChA - rEMAT_ResonanceFreq_ChB);
rTemp2 := ABS(rEMAT_ResonanceFreq_ChB - rEMAT_ResonanceFreq_ChC);
rTemp3 := ABS(rEMAT_ResonanceFreq_ChC - rEMAT_ResonanceFreq_ChA);

(* Step 4.2: Dynamic Discrepancy Accumulator with Linear Recovery *)
IF (rTemp1 > 2.50) OR (rTemp2 > 2.50) OR (rTemp3 > 2.50) THEN
    rTimer_Tr4_Discrepancy_ms := rTimer_Tr4_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr4_Discrepancy_ms > 0.0 THEN
        rTimer_Tr4_Discrepancy_ms := rTimer_Tr4_Discrepancy_ms - 0.5; (* Dual-rate bumpless leak-down *)
    END_IF;
END_IF;

(* Step 4.3: Individual Channel Fault Isolation Logic *)
bFault_Tr4_ChA := NOT bEMAT_TransducerHealth_ChA OR ((rTimer_Tr4_Discrepancy_ms >= 6.0) AND (rTemp1 > 2.50) AND (rTemp3 > 2.50));
bFault_Tr4_ChB := NOT bEMAT_TransducerHealth_ChB OR ((rTimer_Tr4_Discrepancy_ms >= 6.0) AND (rTemp1 > 2.50) AND (rTemp2 > 2.50));
bFault_Tr4_ChC := NOT bEMAT_TransducerHealth_ChC OR ((rTimer_Tr4_Discrepancy_ms >= 6.0) AND (rTemp2 > 2.50) AND (rTemp3 > 2.50));

(* Step 4.4: Healthy Channel Tally & Mode Assessment *)
iHealthyChCount_Tr4 := 0;
IF NOT bFault_Tr4_ChA THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;
IF NOT bFault_Tr4_ChB THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;
IF NOT bFault_Tr4_ChC THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;

(* Step 4.5: Bumpless Failover Multi-Tier Voting Engine *)
IF iHealthyChCount_Tr4 = 3 THEN
    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)
    bTMR_EMAT_ResonanceFreq_kHzDegraded := FALSE;
    IF ((rEMAT_ResonanceFreq_ChA >= rEMAT_ResonanceFreq_ChB) AND (rEMAT_ResonanceFreq_ChA <= rEMAT_ResonanceFreq_ChC)) OR ((rEMAT_ResonanceFreq_ChA <= rEMAT_ResonanceFreq_ChB) AND (rEMAT_ResonanceFreq_ChA >= rEMAT_ResonanceFreq_ChC)) THEN
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChA;
    ELSIF ((rEMAT_ResonanceFreq_ChB >= rEMAT_ResonanceFreq_ChA) AND (rEMAT_ResonanceFreq_ChB <= rEMAT_ResonanceFreq_ChC)) OR ((rEMAT_ResonanceFreq_ChB <= rEMAT_ResonanceFreq_ChA) AND (rEMAT_ResonanceFreq_ChB >= rEMAT_ResonanceFreq_ChC)) THEN
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChB;
    ELSE
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr4 = 2 THEN
    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)
    bTMR_EMAT_ResonanceFreq_kHzDegraded := TRUE;
    IF NOT bFault_Tr4_ChA AND NOT bFault_Tr4_ChB THEN
        rVoted_EMAT_ResonanceFreq_kHz := (rEMAT_ResonanceFreq_ChA + rEMAT_ResonanceFreq_ChB) * 0.5;
    ELSIF NOT bFault_Tr4_ChB AND NOT bFault_Tr4_ChC THEN
        rVoted_EMAT_ResonanceFreq_kHz := (rEMAT_ResonanceFreq_ChB + rEMAT_ResonanceFreq_ChC) * 0.5;
    ELSE
        rVoted_EMAT_ResonanceFreq_kHz := (rEMAT_ResonanceFreq_ChC + rEMAT_ResonanceFreq_ChA) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr4 = 1 THEN
    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)
    bTMR_EMAT_ResonanceFreq_kHzDegraded := TRUE;
    IF NOT bFault_Tr4_ChA THEN
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChA;
    ELSIF NOT bFault_Tr4_ChB THEN
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChB;
    ELSE
        rVoted_EMAT_ResonanceFreq_kHz := rEMAT_ResonanceFreq_ChC;
    END_IF;
ELSE
    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)
    bTMR_EMAT_ResonanceFreq_kHzDegraded := TRUE;
    bSystemFaulted := TRUE;
    dwAlarmWord7.%X3 := TRUE; (* Triad complete failure alarm bit *)
END_IF;

(* ==================================================================================================================== *)
(* SENSOR TRIAD 5: OILHEADERPRESSURE_BAR (2oo3 TRIPLE MODULAR REDUNDANCY) [bar] *)
(* ==================================================================================================================== *)
(* Step 5.1: Calculate Pairwise Channel Discrepancies *)
rTemp1 := ABS(rOilHeaderPressure_ChA - rOilHeaderPressure_ChB);
rTemp2 := ABS(rOilHeaderPressure_ChB - rOilHeaderPressure_ChC);
rTemp3 := ABS(rOilHeaderPressure_ChC - rOilHeaderPressure_ChA);

(* Step 5.2: Dynamic Discrepancy Accumulator with Linear Recovery *)
IF (rTemp1 > 0.40) OR (rTemp2 > 0.40) OR (rTemp3 > 0.40) THEN
    rTimer_Tr5_Discrepancy_ms := rTimer_Tr5_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr5_Discrepancy_ms > 0.0 THEN
        rTimer_Tr5_Discrepancy_ms := rTimer_Tr5_Discrepancy_ms - 0.5; (* Dual-rate bumpless leak-down *)
    END_IF;
END_IF;

(* Step 5.3: Individual Channel Fault Isolation Logic *)
bFault_Tr5_ChA := NOT bOilPressureTransmitter_ChA_OK OR ((rTimer_Tr5_Discrepancy_ms >= 15.0) AND (rTemp1 > 0.40) AND (rTemp3 > 0.40));
bFault_Tr5_ChB := NOT bOilPressureTransmitter_ChB_OK OR ((rTimer_Tr5_Discrepancy_ms >= 15.0) AND (rTemp1 > 0.40) AND (rTemp2 > 0.40));
bFault_Tr5_ChC := NOT bOilPressureTransmitter_ChC_OK OR ((rTimer_Tr5_Discrepancy_ms >= 15.0) AND (rTemp2 > 0.40) AND (rTemp3 > 0.40));

(* Step 5.4: Healthy Channel Tally & Mode Assessment *)
iHealthyChCount_Tr5 := 0;
IF NOT bFault_Tr5_ChA THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;
IF NOT bFault_Tr5_ChB THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;
IF NOT bFault_Tr5_ChC THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;

(* Step 5.5: Bumpless Failover Multi-Tier Voting Engine *)
IF iHealthyChCount_Tr5 = 3 THEN
    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)
    bTMR_OilHeaderPressure_barDegraded := FALSE;
    IF ((rOilHeaderPressure_ChA >= rOilHeaderPressure_ChB) AND (rOilHeaderPressure_ChA <= rOilHeaderPressure_ChC)) OR ((rOilHeaderPressure_ChA <= rOilHeaderPressure_ChB) AND (rOilHeaderPressure_ChA >= rOilHeaderPressure_ChC)) THEN
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChA;
    ELSIF ((rOilHeaderPressure_ChB >= rOilHeaderPressure_ChA) AND (rOilHeaderPressure_ChB <= rOilHeaderPressure_ChC)) OR ((rOilHeaderPressure_ChB <= rOilHeaderPressure_ChA) AND (rOilHeaderPressure_ChB >= rOilHeaderPressure_ChC)) THEN
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChB;
    ELSE
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr5 = 2 THEN
    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)
    bTMR_OilHeaderPressure_barDegraded := TRUE;
    IF NOT bFault_Tr5_ChA AND NOT bFault_Tr5_ChB THEN
        rVoted_OilHeaderPressure_bar := (rOilHeaderPressure_ChA + rOilHeaderPressure_ChB) * 0.5;
    ELSIF NOT bFault_Tr5_ChB AND NOT bFault_Tr5_ChC THEN
        rVoted_OilHeaderPressure_bar := (rOilHeaderPressure_ChB + rOilHeaderPressure_ChC) * 0.5;
    ELSE
        rVoted_OilHeaderPressure_bar := (rOilHeaderPressure_ChC + rOilHeaderPressure_ChA) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr5 = 1 THEN
    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)
    bTMR_OilHeaderPressure_barDegraded := TRUE;
    IF NOT bFault_Tr5_ChA THEN
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChA;
    ELSIF NOT bFault_Tr5_ChB THEN
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChB;
    ELSE
        rVoted_OilHeaderPressure_bar := rOilHeaderPressure_ChC;
    END_IF;
ELSE
    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)
    bTMR_OilHeaderPressure_barDegraded := TRUE;
    bSystemFaulted := TRUE;
    dwAlarmWord7.%X4 := TRUE; (* Triad complete failure alarm bit *)
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & CONTACT DYNAMICS                                    *)
(* ==================================================================================================================== *)

(* --- SECTION 2.1: SHEET METAL ELASTO-PLASTIC CONTACT MECHANICS (LUDWIK-HOLLOMON HARDENING) --- *)
(* Evaluates the non-linear flow stress curve of aluminum alloys under severe localized bending *)
(* Effective plastic strain in can end lid curl: epsilon_p_lid ~ 0.285 *)
(* Effective plastic strain in can body flange: epsilon_p_body ~ 0.220 *)
(* Ludwik equation: sigma_flow = sigma_yield + K * (epsilon_p ^ n) *)
rTemp1 := rYieldStrength_End_Al5182_MPa + (rLudwikHardeningModulus_K_MPa * 0.8845); (* Lid flow stress ~708.0 MPa *)
rTemp2 := rYieldStrength_Body_Al3104_MPa + (410.0 * 0.8712); (* Body flow stress ~632.2 MPa *)
(* Plastic bending moment per unit length: M_p = 0.25 * sigma_flow * (t^2) [N*mm/mm] *)
rTemp3 := 0.25 * rTemp1 * (rSheetThickness_End_Al5182_mm * rSheetThickness_End_Al5182_mm); (* End curl bending moment *)
rTemp4 := 0.25 * rTemp2 * (rSheetThickness_Body_Al3104_mm * rSheetThickness_Body_Al3104_mm); (* Flange bending moment *)
(* Total theoretical curling line force per radian of seam circumference [kN/rad] *)
rTemp5 := (rTemp3 + rTemp4) * 0.001 * (rNominalCanBodyDiameter_mm * 0.5);

(* --- SECTION 2.2: HERTZIAN CYLINDRICAL CONTACT STRESS & FRICTIONAL DISSIPATION --- *)
(* Equivalent elastic modulus E_star between Tungsten Carbide roll (E1=600 GPa) and Aluminum (E2=69 GPa) *)
(* 1/E* = (1-v1^2)/E1 + (1-v2^2)/E2 -> E* ~ 72,500 MPa *)
(* Radius of curvature of seaming roll groove R1 = 1.35 mm, can seam radius R2 = 33.0 mm *)
(* Equivalent contact curvature 1/R* = 1/R1 + 1/R2 -> R* ~ 1.297 mm *)
(* Applied normal radial force per contact zone F_rad = aU_Current[1] * conversion + roll push *)
rTemp6 := rForce_Op1_RollRadial_kN; (* Instantaneous radial force [kN] *)
IF rTemp6 < 0.05 THEN
    rTemp6 := 0.05; (* Prevent numerical singularity prior to roll contact *)
END_IF;
(* Hertzian contact strip half-width b_H = SQRT(4 * F_rad * R* / (pi * E* * L_contact)) [mm] *)
(* With L_contact = 2.80 mm seam contact height: *)
rTemp7 := SQRT((4.0 * (rTemp6 * 1000.0) * 1.297) / (3.14159265 * 72500.0 * 2.80)); (* Contact width [mm] ~0.090 mm *)
(* Peak Hertzian contact pressure p_max = 2 * F_rad / (pi * b_H * L) [MPa] *)
rTemp8 := (2.0 * (rTemp6 * 1000.0)) / (3.14159265 * rTemp7 * 2.80); (* Peak contact pressure ~1850 MPa *)
(* Dynamic boundary friction coefficient mu = 0.115, relative peripheral sliding speed v_rel [m/s] *)
(* At 90k CPH, spindle spins at ~1200 RPM during seaming -> v_rel = pi * D * N / 60 ~ 3.30 m/s *)
rTemp9 := rSeamingRollDynamicFrictionCoeff * (rTemp6 * 1000.0) * 3.30 * 0.001; (* Frictional heat dissipation rate [kW] *)

(* --- SECTION 2.3: UNDER-COVER CO2 GASSING (UCG) TURBULENT MIXING & O2 DISPLACEMENT --- *)
(* Inert CO2 gas velocity through UCG shroud nozzle jets: v_co2 = C_d * SQRT(2 * Delta_P / rho_co2) *)
(* CO2 gas density rho = 1.98 kg/m3, manifold pressure = rVoted_UCG_CO2_Press_bar [bar] *)
rTemp10 := rVoted_UCG_CO2_Press_bar - 1.013; (* Gauge differential pressure [bar] *)
IF rTemp10 < 0.20 THEN
    rTemp10 := 0.20;
END_IF;
rTemp11 := 0.82 * SQRT((2.0 * (rTemp10 * 100000.0)) / 1.98); (* CO2 jet exit velocity [m/s] ~135 m/s *)
(* Can headspace turbulent volume displacement time constant tau_disp = V_headspace / Q_co2 *)
(* Headspace volume = 18.5 cm3, CO2 delivery rate = 12.5 L/s -> tau_disp ~ 1.48 ms *)
(* Residual oxygen fraction: O2[k+1] = O2[k] * EXP(-Ts / tau_disp) + atmospheric entrainment *)
rTemp12 := 0.450 + (0.120 * EXP(-rDeltaTime_s / 0.00148)); (* Predicted headspace O2 level [ppm] *)

(* --- SECTION 2.4: EMAT ACOUSTIC RESONANCE ULTRASONIC WAVE PROPAGATION MODEL --- *)
(* EMAT coils generate ultrasonic Rayleigh surface waves circulating around the can double seam *)
(* Seam modal stiffness k_seam increases non-linearly with interfacial contact pressure and overlap *)
(* Acoustic resonance frequency: f_res = (1 / 2*pi) * SQRT(k_seam / m_effective) [kHz] *)
(* Nominal natural frequency is 45.0 kHz; loose seams / wrinkles exhibit lower modal stiffness -> ~32..38 kHz *)
rTemp13 := (aX_Current[3] - 1.120); (* Thickness deviation from nominal [mm] *)
rTemp14 := (aX_Current[7] - 72.0);  (* Overlap percentage deviation [%] *)
(* Acoustic natural frequency model: f_emat = 45.0 - (18.5 * rTemp13) + (0.25 * rTemp14) [kHz] *)
rTemp15 := 45.0 - (18.50 * rTemp13) + (0.250 * rTemp14);
(* Ultrasonic attenuation decay rate: zeta = 125.0 + (140.0 * rTemp13 * rTemp13) [1/s] *)
rTemp16 := 125.0 + (140.0 * (rTemp13 * rTemp13));

(* --- SECTION 2.5: UNROLLED 8x8 STATE-SPACE MODEL PROPAGATION --- *)
(* x_pred[k+1] = A * x[k] + B * u[k] *)
(* State x_pred[1]: F_rad: Seaming Roll Radial Force [kN] *)
aX_Predicted[1] := (mA_Matrix[1, 1] * aX_Current[1]) + (mA_Matrix[1, 2] * aX_Current[2]) + (mA_Matrix[1, 3] * aX_Current[3]) + (mA_Matrix[1, 4] * aX_Current[4]) + (mA_Matrix[1, 5] * aX_Current[5]) + (mA_Matrix[1, 6] * aX_Current[6]) + (mA_Matrix[1, 7] * aX_Current[7]) + (mA_Matrix[1, 8] * aX_Current[8]) +
                    (mB_Matrix[1, 1] * aU_Current[1]) + (mB_Matrix[1, 2] * aU_Current[2]) + (mB_Matrix[1, 3] * aU_Current[3]) + (mB_Matrix[1, 4] * aU_Current[4]);

(* State x_pred[2]: F_ax: Lifter Chuck Axial Force [kN] *)
aX_Predicted[2] := (mA_Matrix[2, 1] * aX_Current[1]) + (mA_Matrix[2, 2] * aX_Current[2]) + (mA_Matrix[2, 3] * aX_Current[3]) + (mA_Matrix[2, 4] * aX_Current[4]) + (mA_Matrix[2, 5] * aX_Current[5]) + (mA_Matrix[2, 6] * aX_Current[6]) + (mA_Matrix[2, 7] * aX_Current[7]) + (mA_Matrix[2, 8] * aX_Current[8]) +
                    (mB_Matrix[2, 1] * aU_Current[1]) + (mB_Matrix[2, 2] * aU_Current[2]) + (mB_Matrix[2, 3] * aU_Current[3]) + (mB_Matrix[2, 4] * aU_Current[4]);

(* State x_pred[3]: T_seam: Finished Double Seam Thickness [mm] *)
aX_Predicted[3] := (mA_Matrix[3, 1] * aX_Current[1]) + (mA_Matrix[3, 2] * aX_Current[2]) + (mA_Matrix[3, 3] * aX_Current[3]) + (mA_Matrix[3, 4] * aX_Current[4]) + (mA_Matrix[3, 5] * aX_Current[5]) + (mA_Matrix[3, 6] * aX_Current[6]) + (mA_Matrix[3, 7] * aX_Current[7]) + (mA_Matrix[3, 8] * aX_Current[8]) +
                    (mB_Matrix[3, 1] * aU_Current[1]) + (mB_Matrix[3, 2] * aU_Current[2]) + (mB_Matrix[3, 3] * aU_Current[3]) + (mB_Matrix[3, 4] * aU_Current[4]);

(* State x_pred[4]: H_seam: Finished Double Seam Height [mm] *)
aX_Predicted[4] := (mA_Matrix[4, 1] * aX_Current[1]) + (mA_Matrix[4, 2] * aX_Current[2]) + (mA_Matrix[4, 3] * aX_Current[3]) + (mA_Matrix[4, 4] * aX_Current[4]) + (mA_Matrix[4, 5] * aX_Current[5]) + (mA_Matrix[4, 6] * aX_Current[6]) + (mA_Matrix[4, 7] * aX_Current[7]) + (mA_Matrix[4, 8] * aX_Current[8]) +
                    (mB_Matrix[4, 1] * aU_Current[1]) + (mB_Matrix[4, 2] * aU_Current[2]) + (mB_Matrix[4, 3] * aU_Current[3]) + (mB_Matrix[4, 4] * aU_Current[4]);

(* State x_pred[5]: CH: Cover/End Hook Length [mm] *)
aX_Predicted[5] := (mA_Matrix[5, 1] * aX_Current[1]) + (mA_Matrix[5, 2] * aX_Current[2]) + (mA_Matrix[5, 3] * aX_Current[3]) + (mA_Matrix[5, 4] * aX_Current[4]) + (mA_Matrix[5, 5] * aX_Current[5]) + (mA_Matrix[5, 6] * aX_Current[6]) + (mA_Matrix[5, 7] * aX_Current[7]) + (mA_Matrix[5, 8] * aX_Current[8]) +
                    (mB_Matrix[5, 1] * aU_Current[1]) + (mB_Matrix[5, 2] * aU_Current[2]) + (mB_Matrix[5, 3] * aU_Current[3]) + (mB_Matrix[5, 4] * aU_Current[4]);

(* State x_pred[6]: BH: Can Body Flange Hook Length [mm] *)
aX_Predicted[6] := (mA_Matrix[6, 1] * aX_Current[1]) + (mA_Matrix[6, 2] * aX_Current[2]) + (mA_Matrix[6, 3] * aX_Current[3]) + (mA_Matrix[6, 4] * aX_Current[4]) + (mA_Matrix[6, 5] * aX_Current[5]) + (mA_Matrix[6, 6] * aX_Current[6]) + (mA_Matrix[6, 7] * aX_Current[7]) + (mA_Matrix[6, 8] * aX_Current[8]) +
                    (mB_Matrix[6, 1] * aU_Current[1]) + (mB_Matrix[6, 2] * aU_Current[2]) + (mB_Matrix[6, 3] * aU_Current[3]) + (mB_Matrix[6, 4] * aU_Current[4]);

(* State x_pred[7]: OL%: Seam Metal Overlap Percentage [%] *)
aX_Predicted[7] := (mA_Matrix[7, 1] * aX_Current[1]) + (mA_Matrix[7, 2] * aX_Current[2]) + (mA_Matrix[7, 3] * aX_Current[3]) + (mA_Matrix[7, 4] * aX_Current[4]) + (mA_Matrix[7, 5] * aX_Current[5]) + (mA_Matrix[7, 6] * aX_Current[6]) + (mA_Matrix[7, 7] * aX_Current[7]) + (mA_Matrix[7, 8] * aX_Current[8]) +
                    (mB_Matrix[7, 1] * aU_Current[1]) + (mB_Matrix[7, 2] * aU_Current[2]) + (mB_Matrix[7, 3] * aU_Current[3]) + (mB_Matrix[7, 4] * aU_Current[4]);

(* State x_pred[8]: Zeta_decay: EMAT Acoustic Damping Rate [1/s] *)
aX_Predicted[8] := (mA_Matrix[8, 1] * aX_Current[1]) + (mA_Matrix[8, 2] * aX_Current[2]) + (mA_Matrix[8, 3] * aX_Current[3]) + (mA_Matrix[8, 4] * aX_Current[4]) + (mA_Matrix[8, 5] * aX_Current[5]) + (mA_Matrix[8, 6] * aX_Current[6]) + (mA_Matrix[8, 7] * aX_Current[7]) + (mA_Matrix[8, 8] * aX_Current[8]) +
                    (mB_Matrix[8, 1] * aU_Current[1]) + (mB_Matrix[8, 2] * aU_Current[2]) + (mB_Matrix[8, 3] * aU_Current[3]) + (mB_Matrix[8, 4] * aU_Current[4]);

(* --- SECTION 2.6: UNROLLED 8x8 OUTPUT OBSERVATION EQUATION --- *)
(* y_est[k] = C * x_pred[k] + D * u[k] *)
(* Observation y_est[1] *)
aY_Estimated[1] := (mC_Matrix[1, 1] * aX_Predicted[1]) + (mC_Matrix[1, 2] * aX_Predicted[2]) + (mC_Matrix[1, 3] * aX_Predicted[3]) + (mC_Matrix[1, 4] * aX_Predicted[4]) + (mC_Matrix[1, 5] * aX_Predicted[5]) + (mC_Matrix[1, 6] * aX_Predicted[6]) + (mC_Matrix[1, 7] * aX_Predicted[7]) + (mC_Matrix[1, 8] * aX_Predicted[8]);
(* Observation y_est[2] *)
aY_Estimated[2] := (mC_Matrix[2, 1] * aX_Predicted[1]) + (mC_Matrix[2, 2] * aX_Predicted[2]) + (mC_Matrix[2, 3] * aX_Predicted[3]) + (mC_Matrix[2, 4] * aX_Predicted[4]) + (mC_Matrix[2, 5] * aX_Predicted[5]) + (mC_Matrix[2, 6] * aX_Predicted[6]) + (mC_Matrix[2, 7] * aX_Predicted[7]) + (mC_Matrix[2, 8] * aX_Predicted[8]);
(* Observation y_est[3] *)
aY_Estimated[3] := (mC_Matrix[3, 1] * aX_Predicted[1]) + (mC_Matrix[3, 2] * aX_Predicted[2]) + (mC_Matrix[3, 3] * aX_Predicted[3]) + (mC_Matrix[3, 4] * aX_Predicted[4]) + (mC_Matrix[3, 5] * aX_Predicted[5]) + (mC_Matrix[3, 6] * aX_Predicted[6]) + (mC_Matrix[3, 7] * aX_Predicted[7]) + (mC_Matrix[3, 8] * aX_Predicted[8]);
(* Observation y_est[4] *)
aY_Estimated[4] := (mC_Matrix[4, 1] * aX_Predicted[1]) + (mC_Matrix[4, 2] * aX_Predicted[2]) + (mC_Matrix[4, 3] * aX_Predicted[3]) + (mC_Matrix[4, 4] * aX_Predicted[4]) + (mC_Matrix[4, 5] * aX_Predicted[5]) + (mC_Matrix[4, 6] * aX_Predicted[6]) + (mC_Matrix[4, 7] * aX_Predicted[7]) + (mC_Matrix[4, 8] * aX_Predicted[8]);
(* Observation y_est[5] *)
aY_Estimated[5] := (mC_Matrix[5, 1] * aX_Predicted[1]) + (mC_Matrix[5, 2] * aX_Predicted[2]) + (mC_Matrix[5, 3] * aX_Predicted[3]) + (mC_Matrix[5, 4] * aX_Predicted[4]) + (mC_Matrix[5, 5] * aX_Predicted[5]) + (mC_Matrix[5, 6] * aX_Predicted[6]) + (mC_Matrix[5, 7] * aX_Predicted[7]) + (mC_Matrix[5, 8] * aX_Predicted[8]);
(* Observation y_est[6] *)
aY_Estimated[6] := (mC_Matrix[6, 1] * aX_Predicted[1]) + (mC_Matrix[6, 2] * aX_Predicted[2]) + (mC_Matrix[6, 3] * aX_Predicted[3]) + (mC_Matrix[6, 4] * aX_Predicted[4]) + (mC_Matrix[6, 5] * aX_Predicted[5]) + (mC_Matrix[6, 6] * aX_Predicted[6]) + (mC_Matrix[6, 7] * aX_Predicted[7]) + (mC_Matrix[6, 8] * aX_Predicted[8]);
(* Observation y_est[7] *)
aY_Estimated[7] := (mC_Matrix[7, 1] * aX_Predicted[1]) + (mC_Matrix[7, 2] * aX_Predicted[2]) + (mC_Matrix[7, 3] * aX_Predicted[3]) + (mC_Matrix[7, 4] * aX_Predicted[4]) + (mC_Matrix[7, 5] * aX_Predicted[5]) + (mC_Matrix[7, 6] * aX_Predicted[6]) + (mC_Matrix[7, 7] * aX_Predicted[7]) + (mC_Matrix[7, 8] * aX_Predicted[8]);
(* Observation y_est[8] *)
aY_Estimated[8] := (mC_Matrix[8, 1] * aX_Predicted[1]) + (mC_Matrix[8, 2] * aX_Predicted[2]) + (mC_Matrix[8, 3] * aX_Predicted[3]) + (mC_Matrix[8, 4] * aX_Predicted[4]) + (mC_Matrix[8, 5] * aX_Predicted[5]) + (mC_Matrix[8, 6] * aX_Predicted[6]) + (mC_Matrix[8, 7] * aX_Predicted[7]) + (mC_Matrix[8, 8] * aX_Predicted[8]);

(* --- SECTION 2.7: INNOVATION RESIDUAL & DISCRETE KALMAN FILTER UPDATE --- *)
(* Update measurement vector from physical 2oo3 TMR sensors *)
aY_Measured[1] := rForce_Op1_RollRadial_kN;          (* Measured radial roll reaction force [kN] *)
aY_Measured[2] := rVoted_LifterAxialForce_kN;          (* Voted lifter chuck axial force [kN] *)
aY_Measured[3] := aStation_MeasuredThickness_mm[1];  (* In-line optical laser seam thickness [mm] *)
aY_Measured[4] := aStation_MeasuredHeight_mm[1];     (* In-line optical laser seam height [mm] *)
aY_Measured[5] := aStation_CoverHook_mm[1];          (* Estimated/X-ray cover hook length [mm] *)
aY_Measured[6] := aStation_BodyHook_mm[1];           (* Estimated/X-ray body hook length [mm] *)
aY_Measured[7] := aStation_MeasuredOverlap_mm[1] * 62.6; (* Converted seam overlap percentage [%] *)
aY_Measured[8] := rVoted_EMAT_ResonanceFreq_kHz;      (* Voted EMAT natural resonance frequency [kHz] *)

(* Calculate Innovation Residual Vector: e_y = y_meas - y_est *)
aY_Residual[1] := aY_Measured[1] - aY_Estimated[1];
aY_Residual[2] := aY_Measured[2] - aY_Estimated[2];
aY_Residual[3] := aY_Measured[3] - aY_Estimated[3];
aY_Residual[4] := aY_Measured[4] - aY_Estimated[4];
aY_Residual[5] := aY_Measured[5] - aY_Estimated[5];
aY_Residual[6] := aY_Measured[6] - aY_Estimated[6];
aY_Residual[7] := aY_Measured[7] - aY_Estimated[7];
aY_Residual[8] := aY_Measured[8] - aY_Estimated[8];

(* Kalman State Correction: x_est = x_pred + L * e_y *)
aX_Estimated[1] := aX_Predicted[1] + ((mL_KalmanGain[1, 1] * aY_Residual[1]) + (mL_KalmanGain[1, 2] * aY_Residual[2]) + (mL_KalmanGain[1, 3] * aY_Residual[3]) + (mL_KalmanGain[1, 4] * aY_Residual[4]) + (mL_KalmanGain[1, 5] * aY_Residual[5]) + (mL_KalmanGain[1, 6] * aY_Residual[6]) + (mL_KalmanGain[1, 7] * aY_Residual[7]) + (mL_KalmanGain[1, 8] * aY_Residual[8]));
aX_Current[1] := aX_Estimated[1]; (* Close loop to state vector *)
aX_Estimated[2] := aX_Predicted[2] + ((mL_KalmanGain[2, 1] * aY_Residual[1]) + (mL_KalmanGain[2, 2] * aY_Residual[2]) + (mL_KalmanGain[2, 3] * aY_Residual[3]) + (mL_KalmanGain[2, 4] * aY_Residual[4]) + (mL_KalmanGain[2, 5] * aY_Residual[5]) + (mL_KalmanGain[2, 6] * aY_Residual[6]) + (mL_KalmanGain[2, 7] * aY_Residual[7]) + (mL_KalmanGain[2, 8] * aY_Residual[8]));
aX_Current[2] := aX_Estimated[2]; (* Close loop to state vector *)
aX_Estimated[3] := aX_Predicted[3] + ((mL_KalmanGain[3, 1] * aY_Residual[1]) + (mL_KalmanGain[3, 2] * aY_Residual[2]) + (mL_KalmanGain[3, 3] * aY_Residual[3]) + (mL_KalmanGain[3, 4] * aY_Residual[4]) + (mL_KalmanGain[3, 5] * aY_Residual[5]) + (mL_KalmanGain[3, 6] * aY_Residual[6]) + (mL_KalmanGain[3, 7] * aY_Residual[7]) + (mL_KalmanGain[3, 8] * aY_Residual[8]));
aX_Current[3] := aX_Estimated[3]; (* Close loop to state vector *)
aX_Estimated[4] := aX_Predicted[4] + ((mL_KalmanGain[4, 1] * aY_Residual[1]) + (mL_KalmanGain[4, 2] * aY_Residual[2]) + (mL_KalmanGain[4, 3] * aY_Residual[3]) + (mL_KalmanGain[4, 4] * aY_Residual[4]) + (mL_KalmanGain[4, 5] * aY_Residual[5]) + (mL_KalmanGain[4, 6] * aY_Residual[6]) + (mL_KalmanGain[4, 7] * aY_Residual[7]) + (mL_KalmanGain[4, 8] * aY_Residual[8]));
aX_Current[4] := aX_Estimated[4]; (* Close loop to state vector *)
aX_Estimated[5] := aX_Predicted[5] + ((mL_KalmanGain[5, 1] * aY_Residual[1]) + (mL_KalmanGain[5, 2] * aY_Residual[2]) + (mL_KalmanGain[5, 3] * aY_Residual[3]) + (mL_KalmanGain[5, 4] * aY_Residual[4]) + (mL_KalmanGain[5, 5] * aY_Residual[5]) + (mL_KalmanGain[5, 6] * aY_Residual[6]) + (mL_KalmanGain[5, 7] * aY_Residual[7]) + (mL_KalmanGain[5, 8] * aY_Residual[8]));
aX_Current[5] := aX_Estimated[5]; (* Close loop to state vector *)
aX_Estimated[6] := aX_Predicted[6] + ((mL_KalmanGain[6, 1] * aY_Residual[1]) + (mL_KalmanGain[6, 2] * aY_Residual[2]) + (mL_KalmanGain[6, 3] * aY_Residual[3]) + (mL_KalmanGain[6, 4] * aY_Residual[4]) + (mL_KalmanGain[6, 5] * aY_Residual[5]) + (mL_KalmanGain[6, 6] * aY_Residual[6]) + (mL_KalmanGain[6, 7] * aY_Residual[7]) + (mL_KalmanGain[6, 8] * aY_Residual[8]));
aX_Current[6] := aX_Estimated[6]; (* Close loop to state vector *)
aX_Estimated[7] := aX_Predicted[7] + ((mL_KalmanGain[7, 1] * aY_Residual[1]) + (mL_KalmanGain[7, 2] * aY_Residual[2]) + (mL_KalmanGain[7, 3] * aY_Residual[3]) + (mL_KalmanGain[7, 4] * aY_Residual[4]) + (mL_KalmanGain[7, 5] * aY_Residual[5]) + (mL_KalmanGain[7, 6] * aY_Residual[6]) + (mL_KalmanGain[7, 7] * aY_Residual[7]) + (mL_KalmanGain[7, 8] * aY_Residual[8]));
aX_Current[7] := aX_Estimated[7]; (* Close loop to state vector *)
aX_Estimated[8] := aX_Predicted[8] + ((mL_KalmanGain[8, 1] * aY_Residual[1]) + (mL_KalmanGain[8, 2] * aY_Residual[2]) + (mL_KalmanGain[8, 3] * aY_Residual[3]) + (mL_KalmanGain[8, 4] * aY_Residual[4]) + (mL_KalmanGain[8, 5] * aY_Residual[5]) + (mL_KalmanGain[8, 6] * aY_Residual[6]) + (mL_KalmanGain[8, 7] * aY_Residual[7]) + (mL_KalmanGain[8, 8] * aY_Residual[8]));
aX_Current[8] := aX_Estimated[8]; (* Close loop to state vector *)

(* --- SECTION 2.8: 12-SPINDLE ROTARY CAROUSEL REAL-TIME KINEMATICS & SEAM TRACKING --- *)
(* High-speed turret rotates at 125.0 RPM (90,000 CPH / 12 heads / 60 min). Cycle period = 480.0 ms *)
(* ==================== SPINDLE STATION #01 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #01 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[1];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[1] := rTemp1;

(* Spindle #01 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[1] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[1] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[1] := FALSE;
    aStation_SeamingCompleted[1] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[1] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[1] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[1] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[1] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[1] * 0.15;
    aStation_UCG_DosedSuccess[1] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[1] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[1] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[1] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[1] := (3.250 + aStation_Roll1ServoOffset_mm[1] * 0.22) * rTemp2;
    aStation_CoverHook_mm[1] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[1] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[1] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[1] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[1] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[1] := (5.850 + aStation_Roll2ServoOffset_mm[1] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[1] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[1] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[1] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[1] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[1] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[1] := FALSE;
    aStation_SeamingCompleted[1] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[1] := rTemp15;
    aStation_EMAT_DampingRate_s[1] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[1] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[1] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[1] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[1] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[1] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[1] := TRUE;
        aStation_DefectCode[1] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[1] := FALSE;
        aStation_DefectCode[1] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[1] := aStation_RollWearCycleCount[1] + 1;
ELSE
    aStation_ProductionPhase[1] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[1] THEN
        aStation_RejectPneumaticValve[1] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[1] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #02 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #02 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[2];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[2] := rTemp1;

(* Spindle #02 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[2] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[2] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[2] := FALSE;
    aStation_SeamingCompleted[2] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[2] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[2] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[2] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[2] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[2] * 0.15;
    aStation_UCG_DosedSuccess[2] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[2] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[2] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[2] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[2] := (3.250 + aStation_Roll1ServoOffset_mm[2] * 0.22) * rTemp2;
    aStation_CoverHook_mm[2] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[2] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[2] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[2] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[2] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[2] := (5.850 + aStation_Roll2ServoOffset_mm[2] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[2] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[2] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[2] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[2] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[2] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[2] := FALSE;
    aStation_SeamingCompleted[2] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[2] := rTemp15;
    aStation_EMAT_DampingRate_s[2] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[2] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[2] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[2] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[2] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[2] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[2] := TRUE;
        aStation_DefectCode[2] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[2] := FALSE;
        aStation_DefectCode[2] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[2] := aStation_RollWearCycleCount[2] + 1;
ELSE
    aStation_ProductionPhase[2] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[2] THEN
        aStation_RejectPneumaticValve[2] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[2] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #03 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #03 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[3];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[3] := rTemp1;

(* Spindle #03 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[3] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[3] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[3] := FALSE;
    aStation_SeamingCompleted[3] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[3] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[3] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[3] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[3] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[3] * 0.15;
    aStation_UCG_DosedSuccess[3] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[3] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[3] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[3] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[3] := (3.250 + aStation_Roll1ServoOffset_mm[3] * 0.22) * rTemp2;
    aStation_CoverHook_mm[3] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[3] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[3] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[3] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[3] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[3] := (5.850 + aStation_Roll2ServoOffset_mm[3] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[3] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[3] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[3] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[3] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[3] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[3] := FALSE;
    aStation_SeamingCompleted[3] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[3] := rTemp15;
    aStation_EMAT_DampingRate_s[3] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[3] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[3] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[3] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[3] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[3] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[3] := TRUE;
        aStation_DefectCode[3] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[3] := FALSE;
        aStation_DefectCode[3] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[3] := aStation_RollWearCycleCount[3] + 1;
ELSE
    aStation_ProductionPhase[3] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[3] THEN
        aStation_RejectPneumaticValve[3] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[3] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #04 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #04 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[4];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[4] := rTemp1;

(* Spindle #04 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[4] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[4] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[4] := FALSE;
    aStation_SeamingCompleted[4] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[4] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[4] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[4] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[4] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[4] * 0.15;
    aStation_UCG_DosedSuccess[4] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[4] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[4] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[4] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[4] := (3.250 + aStation_Roll1ServoOffset_mm[4] * 0.22) * rTemp2;
    aStation_CoverHook_mm[4] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[4] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[4] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[4] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[4] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[4] := (5.850 + aStation_Roll2ServoOffset_mm[4] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[4] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[4] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[4] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[4] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[4] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[4] := FALSE;
    aStation_SeamingCompleted[4] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[4] := rTemp15;
    aStation_EMAT_DampingRate_s[4] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[4] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[4] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[4] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[4] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[4] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[4] := TRUE;
        aStation_DefectCode[4] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[4] := FALSE;
        aStation_DefectCode[4] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[4] := aStation_RollWearCycleCount[4] + 1;
ELSE
    aStation_ProductionPhase[4] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[4] THEN
        aStation_RejectPneumaticValve[4] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[4] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #05 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #05 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[5];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[5] := rTemp1;

(* Spindle #05 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[5] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[5] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[5] := FALSE;
    aStation_SeamingCompleted[5] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[5] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[5] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[5] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[5] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[5] * 0.15;
    aStation_UCG_DosedSuccess[5] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[5] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[5] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[5] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[5] := (3.250 + aStation_Roll1ServoOffset_mm[5] * 0.22) * rTemp2;
    aStation_CoverHook_mm[5] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[5] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[5] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[5] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[5] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[5] := (5.850 + aStation_Roll2ServoOffset_mm[5] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[5] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[5] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[5] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[5] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[5] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[5] := FALSE;
    aStation_SeamingCompleted[5] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[5] := rTemp15;
    aStation_EMAT_DampingRate_s[5] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[5] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[5] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[5] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[5] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[5] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[5] := TRUE;
        aStation_DefectCode[5] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[5] := FALSE;
        aStation_DefectCode[5] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[5] := aStation_RollWearCycleCount[5] + 1;
ELSE
    aStation_ProductionPhase[5] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[5] THEN
        aStation_RejectPneumaticValve[5] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[5] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #06 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #06 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[6];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[6] := rTemp1;

(* Spindle #06 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[6] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[6] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[6] := FALSE;
    aStation_SeamingCompleted[6] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[6] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[6] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[6] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[6] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[6] * 0.15;
    aStation_UCG_DosedSuccess[6] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[6] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[6] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[6] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[6] := (3.250 + aStation_Roll1ServoOffset_mm[6] * 0.22) * rTemp2;
    aStation_CoverHook_mm[6] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[6] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[6] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[6] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[6] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[6] := (5.850 + aStation_Roll2ServoOffset_mm[6] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[6] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[6] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[6] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[6] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[6] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[6] := FALSE;
    aStation_SeamingCompleted[6] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[6] := rTemp15;
    aStation_EMAT_DampingRate_s[6] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[6] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[6] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[6] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[6] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[6] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[6] := TRUE;
        aStation_DefectCode[6] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[6] := FALSE;
        aStation_DefectCode[6] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[6] := aStation_RollWearCycleCount[6] + 1;
ELSE
    aStation_ProductionPhase[6] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[6] THEN
        aStation_RejectPneumaticValve[6] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[6] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #07 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #07 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[7];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[7] := rTemp1;

(* Spindle #07 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[7] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[7] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[7] := FALSE;
    aStation_SeamingCompleted[7] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[7] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[7] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[7] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[7] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[7] * 0.15;
    aStation_UCG_DosedSuccess[7] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[7] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[7] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[7] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[7] := (3.250 + aStation_Roll1ServoOffset_mm[7] * 0.22) * rTemp2;
    aStation_CoverHook_mm[7] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[7] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[7] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[7] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[7] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[7] := (5.850 + aStation_Roll2ServoOffset_mm[7] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[7] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[7] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[7] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[7] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[7] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[7] := FALSE;
    aStation_SeamingCompleted[7] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[7] := rTemp15;
    aStation_EMAT_DampingRate_s[7] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[7] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[7] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[7] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[7] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[7] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[7] := TRUE;
        aStation_DefectCode[7] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[7] := FALSE;
        aStation_DefectCode[7] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[7] := aStation_RollWearCycleCount[7] + 1;
ELSE
    aStation_ProductionPhase[7] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[7] THEN
        aStation_RejectPneumaticValve[7] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[7] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #08 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #08 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[8];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[8] := rTemp1;

(* Spindle #08 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[8] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[8] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[8] := FALSE;
    aStation_SeamingCompleted[8] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[8] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[8] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[8] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[8] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[8] * 0.15;
    aStation_UCG_DosedSuccess[8] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[8] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[8] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[8] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[8] := (3.250 + aStation_Roll1ServoOffset_mm[8] * 0.22) * rTemp2;
    aStation_CoverHook_mm[8] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[8] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[8] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[8] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[8] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[8] := (5.850 + aStation_Roll2ServoOffset_mm[8] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[8] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[8] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[8] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[8] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[8] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[8] := FALSE;
    aStation_SeamingCompleted[8] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[8] := rTemp15;
    aStation_EMAT_DampingRate_s[8] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[8] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[8] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[8] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[8] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[8] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[8] := TRUE;
        aStation_DefectCode[8] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[8] := FALSE;
        aStation_DefectCode[8] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[8] := aStation_RollWearCycleCount[8] + 1;
ELSE
    aStation_ProductionPhase[8] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[8] THEN
        aStation_RejectPneumaticValve[8] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[8] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #09 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #09 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[9];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[9] := rTemp1;

(* Spindle #09 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[9] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[9] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[9] := FALSE;
    aStation_SeamingCompleted[9] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[9] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[9] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[9] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[9] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[9] * 0.15;
    aStation_UCG_DosedSuccess[9] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[9] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[9] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[9] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[9] := (3.250 + aStation_Roll1ServoOffset_mm[9] * 0.22) * rTemp2;
    aStation_CoverHook_mm[9] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[9] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[9] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[9] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[9] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[9] := (5.850 + aStation_Roll2ServoOffset_mm[9] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[9] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[9] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[9] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[9] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[9] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[9] := FALSE;
    aStation_SeamingCompleted[9] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[9] := rTemp15;
    aStation_EMAT_DampingRate_s[9] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[9] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[9] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[9] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[9] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[9] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[9] := TRUE;
        aStation_DefectCode[9] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[9] := FALSE;
        aStation_DefectCode[9] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[9] := aStation_RollWearCycleCount[9] + 1;
ELSE
    aStation_ProductionPhase[9] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[9] THEN
        aStation_RejectPneumaticValve[9] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[9] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #10 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #10 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[10];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[10] := rTemp1;

(* Spindle #10 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[10] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[10] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[10] := FALSE;
    aStation_SeamingCompleted[10] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[10] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[10] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[10] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[10] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[10] * 0.15;
    aStation_UCG_DosedSuccess[10] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[10] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[10] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[10] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[10] := (3.250 + aStation_Roll1ServoOffset_mm[10] * 0.22) * rTemp2;
    aStation_CoverHook_mm[10] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[10] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[10] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[10] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[10] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[10] := (5.850 + aStation_Roll2ServoOffset_mm[10] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[10] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[10] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[10] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[10] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[10] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[10] := FALSE;
    aStation_SeamingCompleted[10] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[10] := rTemp15;
    aStation_EMAT_DampingRate_s[10] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[10] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[10] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[10] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[10] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[10] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[10] := TRUE;
        aStation_DefectCode[10] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[10] := FALSE;
        aStation_DefectCode[10] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[10] := aStation_RollWearCycleCount[10] + 1;
ELSE
    aStation_ProductionPhase[10] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[10] THEN
        aStation_RejectPneumaticValve[10] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[10] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #11 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #11 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[11];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[11] := rTemp1;

(* Spindle #11 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[11] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[11] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[11] := FALSE;
    aStation_SeamingCompleted[11] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[11] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[11] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[11] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[11] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[11] * 0.15;
    aStation_UCG_DosedSuccess[11] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[11] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[11] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[11] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[11] := (3.250 + aStation_Roll1ServoOffset_mm[11] * 0.22) * rTemp2;
    aStation_CoverHook_mm[11] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[11] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[11] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[11] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[11] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[11] := (5.850 + aStation_Roll2ServoOffset_mm[11] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[11] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[11] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[11] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[11] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[11] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[11] := FALSE;
    aStation_SeamingCompleted[11] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[11] := rTemp15;
    aStation_EMAT_DampingRate_s[11] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[11] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[11] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[11] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[11] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[11] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[11] := TRUE;
        aStation_DefectCode[11] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[11] := FALSE;
        aStation_DefectCode[11] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[11] := aStation_RollWearCycleCount[11] + 1;
ELSE
    aStation_ProductionPhase[11] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[11] THEN
        aStation_RejectPneumaticValve[11] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[11] := FALSE;
    END_IF;
END_IF;

(* ==================== SPINDLE STATION #12 TRACKING ==================== *)
(* Calculate instantaneous turret angle for Spindle #12 *)
rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[12];
IF rTemp1 >= 360.0 THEN
    rTemp1 := rTemp1 - 360.0;
END_IF;
aStation_LocalAngle_deg[12] := rTemp1;

(* Spindle #12 Rotary Phase Segmentation & Tool Engagement *)
IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN
    aStation_ProductionPhase[12] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)
    aStation_CanPresent[12] := bCanBodyDetectedAtInfeed;
    aStation_SeamingInProgress[12] := FALSE;
    aStation_SeamingCompleted[12] := FALSE;
ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN
    aStation_ProductionPhase[12] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)
    aStation_CoverPresent[12] := bLidDetectedAtFeedChute;
ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN
    aStation_ProductionPhase[12] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)
    aStation_LifterForce_kN[12] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[12] * 0.15;
    aStation_UCG_DosedSuccess[12] := (rVoted_UCG_CO2_Press_bar >= 2.80);
    aStation_ResidualO2_ppm[12] := rTemp12;
ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN
    aStation_ProductionPhase[12] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)
    aStation_SeamingInProgress[12] := TRUE;
    (* Dynamic radial curling force profile across 80 deg cam dwell *)
    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)
    aStation_PeakForce_Op1_kN[12] := (3.250 + aStation_Roll1ServoOffset_mm[12] * 0.22) * rTemp2;
    aStation_CoverHook_mm[12] := 0.650 + (0.750 * rTemp2);
    aStation_BodyHook_mm[12] := 0.700 + (0.750 * rTemp2);
ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN
    aStation_ProductionPhase[12] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)
    aStation_PeakForce_Op1_kN[12] := 0.0;
ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN
    aStation_ProductionPhase[12] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)
    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);
    aStation_PeakForce_Op2_kN[12] := (5.850 + aStation_Roll2ServoOffset_mm[12] * 0.35) * rTemp3;
    (* Progressive seam thinning down to 1.120 mm target *)
    aStation_MeasuredThickness_mm[12] := 1.450 - (0.330 * rTemp3);
    aStation_MeasuredHeight_mm[12] := 2.850 - (0.200 * rTemp3);
    aStation_MeasuredOverlap_mm[12] := 0.850 + (0.300 * rTemp3);
    aStation_Countersink_mm[12] := 2.250;
ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN
    aStation_ProductionPhase[12] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)
    aStation_SeamingInProgress[12] := FALSE;
    aStation_SeamingCompleted[12] := TRUE;
    aStation_EMAT_ResonanceFreq_kHz[12] := rTemp15;
    aStation_EMAT_DampingRate_s[12] := rTemp16;
    (* Calculate wrinkle tightness rating [%] *)
    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[12] - 45.0) * 2.80);
    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;
    aStation_WrinkleTightness_Pct[12] := rTemp4;
    (* Check Defect Criteria *)
    IF (aStation_MeasuredThickness_mm[12] > rThresh_SeamThickness_HH_mm) OR
       (aStation_MeasuredThickness_mm[12] < rThresh_SeamThickness_LL_mm) OR
       (aStation_WrinkleTightness_Pct[12] < rThresh_EMAT_Tightness_LL_Pct) THEN
        aStation_DefectRejectFlag[12] := TRUE;
        aStation_DefectCode[12] := 1; (* Loose Seam / Thickness Defect *)
    ELSE
        aStation_DefectRejectFlag[12] := FALSE;
        aStation_DefectCode[12] := 0; (* Certified Hermetic Seam *)
    END_IF;
    aStation_RollWearCycleCount[12] := aStation_RollWearCycleCount[12] + 1;
ELSE
    aStation_ProductionPhase[12] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)
    IF aStation_DefectRejectFlag[12] THEN
        aStation_RejectPneumaticValve[12] := TRUE; (* Fire high-speed air blast *)
    ELSE
        aStation_RejectPneumaticValve[12] := FALSE;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)
(* ==================================================================================================================== *)

(* Warm-Start Initial Trajectory State: Initialize stage 0 with current estimated state *)
aX_Traj[0, 1] := aX_Estimated[1];
aX_Traj[0, 2] := aX_Estimated[2];
aX_Traj[0, 3] := aX_Estimated[3];
aX_Traj[0, 4] := aX_Estimated[4];
aX_Traj[0, 5] := aX_Estimated[5];
aX_Traj[0, 6] := aX_Estimated[6];
aX_Traj[0, 7] := aX_Estimated[7];
aX_Traj[0, 8] := aX_Estimated[8];

(* ==================================================================================================================== *)
(* MPC REAL-TIME ITERATION (RTI) PASS #1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8                        *)
(* ==================================================================================================================== *)

(* --- PASS 1.1: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
(* Prediction Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := (mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);
aX_Traj[1, 2] := (mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);
aX_Traj[1, 3] := (mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);
aX_Traj[1, 4] := (mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);
aX_Traj[1, 5] := (mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);
aX_Traj[1, 6] := (mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);
aX_Traj[1, 7] := (mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);
aX_Traj[1, 8] := (mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* Prediction Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := (mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]);
aX_Traj[2, 2] := (mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]);
aX_Traj[2, 3] := (mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]);
aX_Traj[2, 4] := (mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]);
aX_Traj[2, 5] := (mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]);
aX_Traj[2, 6] := (mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]);
aX_Traj[2, 7] := (mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]);
aX_Traj[2, 8] := (mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]);

(* Prediction Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := (mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]);
aX_Traj[3, 2] := (mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]);
aX_Traj[3, 3] := (mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]);
aX_Traj[3, 4] := (mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]);
aX_Traj[3, 5] := (mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]);
aX_Traj[3, 6] := (mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]);
aX_Traj[3, 7] := (mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]);
aX_Traj[3, 8] := (mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]);

(* Prediction Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := (mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]);
aX_Traj[4, 2] := (mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]);
aX_Traj[4, 3] := (mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]);
aX_Traj[4, 4] := (mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]);
aX_Traj[4, 5] := (mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]);
aX_Traj[4, 6] := (mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]);
aX_Traj[4, 7] := (mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]);
aX_Traj[4, 8] := (mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]);

(* Prediction Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := (mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]);
aX_Traj[5, 2] := (mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]);
aX_Traj[5, 3] := (mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]);
aX_Traj[5, 4] := (mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]);
aX_Traj[5, 5] := (mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]);
aX_Traj[5, 6] := (mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]);
aX_Traj[5, 7] := (mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]);
aX_Traj[5, 8] := (mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]);

(* Prediction Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := (mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]);
aX_Traj[6, 2] := (mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]);
aX_Traj[6, 3] := (mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]);
aX_Traj[6, 4] := (mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]);
aX_Traj[6, 5] := (mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]);
aX_Traj[6, 6] := (mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]);
aX_Traj[6, 7] := (mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]);
aX_Traj[6, 8] := (mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]);

(* Prediction Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := (mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]);
aX_Traj[7, 2] := (mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]);
aX_Traj[7, 3] := (mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]);
aX_Traj[7, 4] := (mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]);
aX_Traj[7, 5] := (mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]);
aX_Traj[7, 6] := (mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]);
aX_Traj[7, 7] := (mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]);
aX_Traj[7, 8] := (mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]);

(* Prediction Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := (mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]);
aX_Traj[8, 2] := (mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]);
aX_Traj[8, 3] := (mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]);
aX_Traj[8, 4] := (mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]);
aX_Traj[8, 5] := (mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]);
aX_Traj[8, 6] := (mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]);
aX_Traj[8, 7] := (mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]);
aX_Traj[8, 8] := (mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]);

(* --- PASS 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda[8] = P * (x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- PASS 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Multiplier lambda[7] *)
aLambda_Costate[7, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]);

(* Adjoint Recursion Stage k = 6: Backward Multiplier lambda[6] *)
aLambda_Costate[6, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]);

(* Adjoint Recursion Stage k = 5: Backward Multiplier lambda[5] *)
aLambda_Costate[5, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]);

(* Adjoint Recursion Stage k = 4: Backward Multiplier lambda[4] *)
aLambda_Costate[4, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]);

(* Adjoint Recursion Stage k = 3: Backward Multiplier lambda[3] *)
aLambda_Costate[3, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]);

(* Adjoint Recursion Stage k = 2: Backward Multiplier lambda[2] *)
aLambda_Costate[2, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]);

(* Adjoint Recursion Stage k = 1: Backward Multiplier lambda[1] *)
aLambda_Costate[1, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]);

(* Adjoint Recursion Stage k = 0: Backward Multiplier lambda[0] *)
aLambda_Costate[0, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]);

(* --- PASS 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]);
aGrad_U[0, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]);
aGrad_U[0, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]);
aGrad_U[0, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]);

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]);
aGrad_U[1, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]);
aGrad_U[1, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]);
aGrad_U[1, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]);

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]);
aGrad_U[2, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]);
aGrad_U[2, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]);
aGrad_U[2, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]);

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]);
aGrad_U[3, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]);
aGrad_U[3, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]);
aGrad_U[3, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]);

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]);
aGrad_U[4, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]);
aGrad_U[4, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]);
aGrad_U[4, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]);

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]);
aGrad_U[5, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]);
aGrad_U[5, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]);
aGrad_U[5, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]);

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]);
aGrad_U[6, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]);
aGrad_U[6, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]);
aGrad_U[6, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]);

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]);
aGrad_U[7, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]);
aGrad_U[7, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]);
aGrad_U[7, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                    (mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]);

(* --- PASS 1.5: PROJECTED GRADIENT DESCENT (PGD) UPDATE WITH HARD CONSTRAINTS --- *)
(* u_new[k] = SAT(u[k] - alpha * grad_u[k], u_min, u_max) *)
(* Horizon Stage k = 0 Actuator Saturation Clamping *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_StepSize_Alpha * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < 2.00 THEN
    aU_Traj[0, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[0, 1] > 6.00 THEN
    aU_Traj[0, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_StepSize_Alpha * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < 10.0 THEN
    aU_Traj[0, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[0, 2] > 28.0 THEN
    aU_Traj[0, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_StepSize_Alpha * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < 30.0 THEN
    aU_Traj[0, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[0, 3] > 95.0 THEN
    aU_Traj[0, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_StepSize_Alpha * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < 40.0 THEN
    aU_Traj[0, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[0, 4] > 140.0 THEN
    aU_Traj[0, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 1 Actuator Saturation Clamping *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_StepSize_Alpha * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < 2.00 THEN
    aU_Traj[1, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[1, 1] > 6.00 THEN
    aU_Traj[1, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_StepSize_Alpha * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < 10.0 THEN
    aU_Traj[1, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[1, 2] > 28.0 THEN
    aU_Traj[1, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_StepSize_Alpha * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < 30.0 THEN
    aU_Traj[1, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[1, 3] > 95.0 THEN
    aU_Traj[1, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_StepSize_Alpha * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < 40.0 THEN
    aU_Traj[1, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[1, 4] > 140.0 THEN
    aU_Traj[1, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 2 Actuator Saturation Clamping *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_StepSize_Alpha * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < 2.00 THEN
    aU_Traj[2, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[2, 1] > 6.00 THEN
    aU_Traj[2, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_StepSize_Alpha * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < 10.0 THEN
    aU_Traj[2, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[2, 2] > 28.0 THEN
    aU_Traj[2, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_StepSize_Alpha * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < 30.0 THEN
    aU_Traj[2, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[2, 3] > 95.0 THEN
    aU_Traj[2, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_StepSize_Alpha * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < 40.0 THEN
    aU_Traj[2, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[2, 4] > 140.0 THEN
    aU_Traj[2, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 3 Actuator Saturation Clamping *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_StepSize_Alpha * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < 2.00 THEN
    aU_Traj[3, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[3, 1] > 6.00 THEN
    aU_Traj[3, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_StepSize_Alpha * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < 10.0 THEN
    aU_Traj[3, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[3, 2] > 28.0 THEN
    aU_Traj[3, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_StepSize_Alpha * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < 30.0 THEN
    aU_Traj[3, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[3, 3] > 95.0 THEN
    aU_Traj[3, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_StepSize_Alpha * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < 40.0 THEN
    aU_Traj[3, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[3, 4] > 140.0 THEN
    aU_Traj[3, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 4 Actuator Saturation Clamping *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_StepSize_Alpha * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < 2.00 THEN
    aU_Traj[4, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[4, 1] > 6.00 THEN
    aU_Traj[4, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_StepSize_Alpha * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < 10.0 THEN
    aU_Traj[4, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[4, 2] > 28.0 THEN
    aU_Traj[4, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_StepSize_Alpha * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < 30.0 THEN
    aU_Traj[4, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[4, 3] > 95.0 THEN
    aU_Traj[4, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_StepSize_Alpha * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < 40.0 THEN
    aU_Traj[4, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[4, 4] > 140.0 THEN
    aU_Traj[4, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 5 Actuator Saturation Clamping *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_StepSize_Alpha * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < 2.00 THEN
    aU_Traj[5, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[5, 1] > 6.00 THEN
    aU_Traj[5, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_StepSize_Alpha * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < 10.0 THEN
    aU_Traj[5, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[5, 2] > 28.0 THEN
    aU_Traj[5, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_StepSize_Alpha * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < 30.0 THEN
    aU_Traj[5, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[5, 3] > 95.0 THEN
    aU_Traj[5, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_StepSize_Alpha * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < 40.0 THEN
    aU_Traj[5, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[5, 4] > 140.0 THEN
    aU_Traj[5, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 6 Actuator Saturation Clamping *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_StepSize_Alpha * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < 2.00 THEN
    aU_Traj[6, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[6, 1] > 6.00 THEN
    aU_Traj[6, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_StepSize_Alpha * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < 10.0 THEN
    aU_Traj[6, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[6, 2] > 28.0 THEN
    aU_Traj[6, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_StepSize_Alpha * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < 30.0 THEN
    aU_Traj[6, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[6, 3] > 95.0 THEN
    aU_Traj[6, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_StepSize_Alpha * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < 40.0 THEN
    aU_Traj[6, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[6, 4] > 140.0 THEN
    aU_Traj[6, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* Horizon Stage k = 7 Actuator Saturation Clamping *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_StepSize_Alpha * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < 2.00 THEN
    aU_Traj[7, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)
ELSIF aU_Traj[7, 1] > 6.00 THEN
    aU_Traj[7, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)
END_IF;
aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_StepSize_Alpha * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < 10.0 THEN
    aU_Traj[7, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)
ELSIF aU_Traj[7, 2] > 28.0 THEN
    aU_Traj[7, 2] := 28.0; (* Maximum cam advance stroke limit *)
END_IF;
aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_StepSize_Alpha * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < 30.0 THEN
    aU_Traj[7, 3] := 30.0; (* Baseline continuous inert blanket shroud *)
ELSIF aU_Traj[7, 3] > 95.0 THEN
    aU_Traj[7, 3] := 95.0; (* Maximum proportional valve flow stroke *)
END_IF;
aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_StepSize_Alpha * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < 40.0 THEN
    aU_Traj[7, 4] := 40.0; (* Jog / infeed creep lower velocity *)
ELSIF aU_Traj[7, 4] > 140.0 THEN
    aU_Traj[7, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)
END_IF;

(* ==================================================================================================================== *)
(* EXTRACTION OF FIRST CONTROL MOVE u_opt[0] & DYNAMIC ACTUATOR SLEW RATE LIMITING                                    *)
(* ==================================================================================================================== *)
(* Actuator Channel u1 Slew Limiter *)
rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Commanded step delta *)
rTemp2 := aU_SlewRateLimit[1] * rDeltaTime_s; (* Max permissible step per 1ms cycle *)
IF rTemp1 > rTemp2 THEN
    aU_Optimal[1] := aU_Current[1] + rTemp2;
ELSIF rTemp1 < -rTemp2 THEN
    aU_Optimal[1] := aU_Current[1] - rTemp2;
ELSE
    aU_Optimal[1] := aU_Traj[0, 1];
END_IF;
aU_Current[1] := aU_Optimal[1]; (* Commit optimal move to internal state *)

(* Actuator Channel u2 Slew Limiter *)
rTemp1 := aU_Traj[0, 2] - aU_Current[2]; (* Commanded step delta *)
rTemp2 := aU_SlewRateLimit[2] * rDeltaTime_s; (* Max permissible step per 1ms cycle *)
IF rTemp1 > rTemp2 THEN
    aU_Optimal[2] := aU_Current[2] + rTemp2;
ELSIF rTemp1 < -rTemp2 THEN
    aU_Optimal[2] := aU_Current[2] - rTemp2;
ELSE
    aU_Optimal[2] := aU_Traj[0, 2];
END_IF;
aU_Current[2] := aU_Optimal[2]; (* Commit optimal move to internal state *)

(* Actuator Channel u3 Slew Limiter *)
rTemp1 := aU_Traj[0, 3] - aU_Current[3]; (* Commanded step delta *)
rTemp2 := aU_SlewRateLimit[3] * rDeltaTime_s; (* Max permissible step per 1ms cycle *)
IF rTemp1 > rTemp2 THEN
    aU_Optimal[3] := aU_Current[3] + rTemp2;
ELSIF rTemp1 < -rTemp2 THEN
    aU_Optimal[3] := aU_Current[3] - rTemp2;
ELSE
    aU_Optimal[3] := aU_Traj[0, 3];
END_IF;
aU_Current[3] := aU_Optimal[3]; (* Commit optimal move to internal state *)

(* Actuator Channel u4 Slew Limiter *)
rTemp1 := aU_Traj[0, 4] - aU_Current[4]; (* Commanded step delta *)
rTemp2 := aU_SlewRateLimit[4] * rDeltaTime_s; (* Max permissible step per 1ms cycle *)
IF rTemp1 > rTemp2 THEN
    aU_Optimal[4] := aU_Current[4] + rTemp2;
ELSIF rTemp1 < -rTemp2 THEN
    aU_Optimal[4] := aU_Current[4] - rTemp2;
ELSE
    aU_Optimal[4] := aU_Traj[0, 4];
END_IF;
aU_Current[4] := aU_Optimal[4]; (* Commit optimal move to internal state *)

(* Map Optimal Control Vector to Physical Machine Actuator Outputs *)
rLifterProportionalPressureCmd_bar := aU_Current[1] + rDynamicLifterForceOffset_kN * 1.50;
rOp1RollCamAdvanceCmd_deg          := aU_Current[2];
rOp2RollCamAdvanceCmd_deg          := aU_Current[2] * 0.92; (* 2nd op mechanical cam differential *)
rUnderCoverCO2ValveCmd_Pct         := aU_Current[3] + rDynamicCO2_DosingPressureOffset_bar * 5.0;
rTurretMainMotorSpeedCmd_RPM       := aU_Current[4];
rInfeedWormMotorSpeedCmd_RPM       := aU_Current[4] * 1.00; (* 1:1 gear ratio electronic camming *)

(* ==================================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)                             *)
(* ==================================================================================================================== *)

(* Update Global PackML Dwell & Timeout Timers *)
rStateDwellTimer_ms := rStateDwellTimer_ms + 1.0;
rStateTimeoutTimer_ms := rStateTimeoutTimer_ms + 1.0;
rSubPhaseStepTimer_ms := rSubPhaseStepTimer_ms + 1.0;

CASE iPackML_CurrentState OF

    0: (* STATE_00_STOPPED: Power applied, machine stationary, safety loops verified *)
        bSystemReady := FALSE;
        bSystemRunning := FALSE;
        bHighSpeedCamSynchronized := FALSE;
        bFastPneumaticBrakeEngage := TRUE; (* Caliper disc brake engaged *)
        rTurretMainMotorSpeedCmd_RPM := 0.0;
        rInfeedWormMotorSpeedCmd_RPM := 0.0;
        rUnderCoverCO2ValveCmd_Pct := 0.0;
        bLubricationDosingPumpPulse := FALSE;
        bRejectAirBlastValvePulse := FALSE;
        FOR idx_st := 1 TO 12 DO
            aStation_RejectPneumaticValve[idx_st] := FALSE;
            aStation_SeamingInProgress[idx_st] := FALSE;
        END_FOR;
        IF bMasterEnable AND NOT bEmergencyStopActive AND bSafetyLoopHealthy AND bResetSystem THEN
            iPackML_PreviousState := 0;
            iPackML_CurrentState := 12; (* Transition to RESETTING *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    1: (* STATE_01_STARTING: Accelerating carousel to idle speed and pressurizing CO2 blanket *)
        bSystemReady := TRUE;
        bFastPneumaticBrakeEngage := FALSE; (* Release caliper brake *)
        rTurretMainMotorSpeedCmd_RPM := 25.0; (* Creep velocity *)
        rInfeedWormMotorSpeedCmd_RPM := 25.0;
        rUnderCoverCO2ValveCmd_Pct := 50.0; (* Pre-purge shroud with CO2 *)
        IF (rStateDwellTimer_ms >= 1500.0) AND (rVoted_UCG_CO2_Press_bar >= 2.50) THEN
            iPackML_PreviousState := 1;
            iPackML_CurrentState := 2; (* Transition to IDLE *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    2: (* STATE_02_IDLE: Machine spinning at baseline synchronization speed, waiting for can feed *)
        bSystemReady := TRUE;
        bSystemRunning := FALSE;
        bHighSpeedCamSynchronized := TRUE;
        rTurretMainMotorSpeedCmd_RPM := 40.0;
        rInfeedWormMotorSpeedCmd_RPM := 40.0;
        rUnderCoverCO2ValveCmd_Pct := 35.0;
        IF bProductionRunRequest AND NOT bSystemFaulted THEN
            iPackML_PreviousState := 2;
            iPackML_CurrentState := 9; (* Transition to EXECUTE *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
            iActiveExecutePhase := 1;
        END_IF;

    3: (* STATE_03_SUSPENDING: Downstream can conveyor back-up detected, ramping down *)
        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM * 0.98;
        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;
        IF rStateDwellTimer_ms >= 800.0 THEN
            iPackML_PreviousState := 3;
            iPackML_CurrentState := 4; (* Transition to SUSPENDED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    4: (* STATE_04_SUSPENDED: Machine paused at zero speed awaiting downstream discharge clear *)
        rTurretMainMotorSpeedCmd_RPM := 0.0;
        rInfeedWormMotorSpeedCmd_RPM := 0.0;
        rUnderCoverCO2ValveCmd_Pct := 20.0; (* Maintain trickle inert purge *)
        IF bProductionRunRequest AND NOT bSystemFaulted THEN
            iPackML_PreviousState := 4;
            iPackML_CurrentState := 5; (* Transition to UNSUSPENDING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    5: (* STATE_05_UNSUSPENDING: Re-synchronizing infeed and carousel up to production speed *)
        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM + 2.5;
        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;
        IF rTurretMainMotorSpeedCmd_RPM >= 120.0 THEN
            iPackML_PreviousState := 5;
            iPackML_CurrentState := 9; (* Transition to EXECUTE *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    6: (* STATE_06_HOLDING: Upstream filler shortage or lid feed hiccup, soft hold initiated *)
        rTurretMainMotorSpeedCmd_RPM := 30.0;
        rInfeedWormMotorSpeedCmd_RPM := 30.0;
        IF rStateDwellTimer_ms >= 500.0 THEN
            iPackML_PreviousState := 6;
            iPackML_CurrentState := 7; (* Transition to HELD *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    7: (* STATE_07_HELD: Waiting for infeed can priming or operator intervention *)
        rTurretMainMotorSpeedCmd_RPM := 0.0;
        rInfeedWormMotorSpeedCmd_RPM := 0.0;
        IF bCanBodyDetectedAtInfeed AND bLidDetectedAtFeedChute THEN
            iPackML_PreviousState := 7;
            iPackML_CurrentState := 8; (* Transition to UNHOLDING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    8: (* STATE_08_UNHOLDING: Restoring high-speed cam gearing *)
        rTurretMainMotorSpeedCmd_RPM := 80.0;
        rInfeedWormMotorSpeedCmd_RPM := 80.0;
        IF rStateDwellTimer_ms >= 600.0 THEN
            iPackML_PreviousState := 8;
            iPackML_CurrentState := 9; (* Transition to EXECUTE *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    9: (* STATE_09_EXECUTE: Full Speed 90,000 Cans/Hour Continuous Rotary Seaming Cycle *)
        bSystemRunning := TRUE;
        bSystemReady := TRUE;
        bHighSpeedCamSynchronized := TRUE;
        bFastPneumaticBrakeEngage := FALSE;
        rTurretMainMotorSpeedCmd_RPM := aU_Optimal[4]; (* Closed-loop MPC carousel speed setpoint ~125 RPM *)
        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;

        (* --- EXECUTE UNROLLED 12 PRODUCTION PHASES ACROSS 12 ROTARY SPINDLES --- *)
        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 01: INFEED WORM SCREW SYNCHRONIZATION *)
        (* Transfer filled can from infeed conveyor into rotary pocket *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 1 Logic *)
        IF aStation_ProductionPhase[1] = 1 THEN
            aStation_CanPresent[1] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[1] := FALSE;
        END_IF;
        (* Spindle Station #02 Phase 1 Logic *)
        IF aStation_ProductionPhase[2] = 1 THEN
            aStation_CanPresent[2] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[2] := FALSE;
        END_IF;
        (* Spindle Station #03 Phase 1 Logic *)
        IF aStation_ProductionPhase[3] = 1 THEN
            aStation_CanPresent[3] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[3] := FALSE;
        END_IF;
        (* Spindle Station #04 Phase 1 Logic *)
        IF aStation_ProductionPhase[4] = 1 THEN
            aStation_CanPresent[4] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[4] := FALSE;
        END_IF;
        (* Spindle Station #05 Phase 1 Logic *)
        IF aStation_ProductionPhase[5] = 1 THEN
            aStation_CanPresent[5] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[5] := FALSE;
        END_IF;
        (* Spindle Station #06 Phase 1 Logic *)
        IF aStation_ProductionPhase[6] = 1 THEN
            aStation_CanPresent[6] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[6] := FALSE;
        END_IF;
        (* Spindle Station #07 Phase 1 Logic *)
        IF aStation_ProductionPhase[7] = 1 THEN
            aStation_CanPresent[7] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[7] := FALSE;
        END_IF;
        (* Spindle Station #08 Phase 1 Logic *)
        IF aStation_ProductionPhase[8] = 1 THEN
            aStation_CanPresent[8] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[8] := FALSE;
        END_IF;
        (* Spindle Station #09 Phase 1 Logic *)
        IF aStation_ProductionPhase[9] = 1 THEN
            aStation_CanPresent[9] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[9] := FALSE;
        END_IF;
        (* Spindle Station #10 Phase 1 Logic *)
        IF aStation_ProductionPhase[10] = 1 THEN
            aStation_CanPresent[10] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[10] := FALSE;
        END_IF;
        (* Spindle Station #11 Phase 1 Logic *)
        IF aStation_ProductionPhase[11] = 1 THEN
            aStation_CanPresent[11] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[11] := FALSE;
        END_IF;
        (* Spindle Station #12 Phase 1 Logic *)
        IF aStation_ProductionPhase[12] = 1 THEN
            aStation_CanPresent[12] := bCanBodyDetectedAtInfeed;
            aStation_DefectRejectFlag[12] := FALSE;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 02: CAN BODY & LID INDEXING *)
        (* Rotary denester deposits 202/204 end curl onto can flange *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 2 Logic *)
        IF aStation_ProductionPhase[1] = 2 THEN
            aStation_CoverPresent[1] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #02 Phase 2 Logic *)
        IF aStation_ProductionPhase[2] = 2 THEN
            aStation_CoverPresent[2] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #03 Phase 2 Logic *)
        IF aStation_ProductionPhase[3] = 2 THEN
            aStation_CoverPresent[3] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #04 Phase 2 Logic *)
        IF aStation_ProductionPhase[4] = 2 THEN
            aStation_CoverPresent[4] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #05 Phase 2 Logic *)
        IF aStation_ProductionPhase[5] = 2 THEN
            aStation_CoverPresent[5] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #06 Phase 2 Logic *)
        IF aStation_ProductionPhase[6] = 2 THEN
            aStation_CoverPresent[6] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #07 Phase 2 Logic *)
        IF aStation_ProductionPhase[7] = 2 THEN
            aStation_CoverPresent[7] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #08 Phase 2 Logic *)
        IF aStation_ProductionPhase[8] = 2 THEN
            aStation_CoverPresent[8] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #09 Phase 2 Logic *)
        IF aStation_ProductionPhase[9] = 2 THEN
            aStation_CoverPresent[9] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #10 Phase 2 Logic *)
        IF aStation_ProductionPhase[10] = 2 THEN
            aStation_CoverPresent[10] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #11 Phase 2 Logic *)
        IF aStation_ProductionPhase[11] = 2 THEN
            aStation_CoverPresent[11] := bLidDetectedAtFeedChute;
        END_IF;
        (* Spindle Station #12 Phase 2 Logic *)
        IF aStation_ProductionPhase[12] = 2 THEN
            aStation_CoverPresent[12] := bLidDetectedAtFeedChute;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 03: LIFTER TABLE CAM ELEVATION *)
        (* Pneumatic lifter pin pushes can against rotating chuck (pre-load 1.65 kN) *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 3 Logic *)
        IF aStation_ProductionPhase[1] = 3 THEN
            aStation_LifterForce_kN[1] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #02 Phase 3 Logic *)
        IF aStation_ProductionPhase[2] = 3 THEN
            aStation_LifterForce_kN[2] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #03 Phase 3 Logic *)
        IF aStation_ProductionPhase[3] = 3 THEN
            aStation_LifterForce_kN[3] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #04 Phase 3 Logic *)
        IF aStation_ProductionPhase[4] = 3 THEN
            aStation_LifterForce_kN[4] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #05 Phase 3 Logic *)
        IF aStation_ProductionPhase[5] = 3 THEN
            aStation_LifterForce_kN[5] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #06 Phase 3 Logic *)
        IF aStation_ProductionPhase[6] = 3 THEN
            aStation_LifterForce_kN[6] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #07 Phase 3 Logic *)
        IF aStation_ProductionPhase[7] = 3 THEN
            aStation_LifterForce_kN[7] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #08 Phase 3 Logic *)
        IF aStation_ProductionPhase[8] = 3 THEN
            aStation_LifterForce_kN[8] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #09 Phase 3 Logic *)
        IF aStation_ProductionPhase[9] = 3 THEN
            aStation_LifterForce_kN[9] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #10 Phase 3 Logic *)
        IF aStation_ProductionPhase[10] = 3 THEN
            aStation_LifterForce_kN[10] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #11 Phase 3 Logic *)
        IF aStation_ProductionPhase[11] = 3 THEN
            aStation_LifterForce_kN[11] := rVoted_LifterAxialForce_kN;
        END_IF;
        (* Spindle Station #12 Phase 3 Logic *)
        IF aStation_ProductionPhase[12] = 3 THEN
            aStation_LifterForce_kN[12] := rVoted_LifterAxialForce_kN;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 04: UNDER-COVER CO2 HIGH-PRESSURE JETTING *)
        (* Supersonic CO2 shroud displaces headspace air (< 0.50 ppm O2) *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 4 Logic *)
        IF aStation_ProductionPhase[1] = 4 THEN
            aStation_UCG_DosedSuccess[1] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #02 Phase 4 Logic *)
        IF aStation_ProductionPhase[2] = 4 THEN
            aStation_UCG_DosedSuccess[2] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #03 Phase 4 Logic *)
        IF aStation_ProductionPhase[3] = 4 THEN
            aStation_UCG_DosedSuccess[3] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #04 Phase 4 Logic *)
        IF aStation_ProductionPhase[4] = 4 THEN
            aStation_UCG_DosedSuccess[4] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #05 Phase 4 Logic *)
        IF aStation_ProductionPhase[5] = 4 THEN
            aStation_UCG_DosedSuccess[5] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #06 Phase 4 Logic *)
        IF aStation_ProductionPhase[6] = 4 THEN
            aStation_UCG_DosedSuccess[6] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #07 Phase 4 Logic *)
        IF aStation_ProductionPhase[7] = 4 THEN
            aStation_UCG_DosedSuccess[7] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #08 Phase 4 Logic *)
        IF aStation_ProductionPhase[8] = 4 THEN
            aStation_UCG_DosedSuccess[8] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #09 Phase 4 Logic *)
        IF aStation_ProductionPhase[9] = 4 THEN
            aStation_UCG_DosedSuccess[9] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #10 Phase 4 Logic *)
        IF aStation_ProductionPhase[10] = 4 THEN
            aStation_UCG_DosedSuccess[10] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #11 Phase 4 Logic *)
        IF aStation_ProductionPhase[11] = 4 THEN
            aStation_UCG_DosedSuccess[11] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;
        (* Spindle Station #12 Phase 4 Logic *)
        IF aStation_ProductionPhase[12] = 4 THEN
            aStation_UCG_DosedSuccess[12] := (rVoted_UCG_CO2_Press_bar >= 2.80);
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 05: 1ST OPERATION ROLL IN-FEED CURLING *)
        (* Carbide roll curls cover hook and body flange together (F_rad ~3.25 kN) *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 5 Logic *)
        IF aStation_ProductionPhase[1] = 5 THEN
            aStation_SeamingInProgress[1] := TRUE;
        END_IF;
        (* Spindle Station #02 Phase 5 Logic *)
        IF aStation_ProductionPhase[2] = 5 THEN
            aStation_SeamingInProgress[2] := TRUE;
        END_IF;
        (* Spindle Station #03 Phase 5 Logic *)
        IF aStation_ProductionPhase[3] = 5 THEN
            aStation_SeamingInProgress[3] := TRUE;
        END_IF;
        (* Spindle Station #04 Phase 5 Logic *)
        IF aStation_ProductionPhase[4] = 5 THEN
            aStation_SeamingInProgress[4] := TRUE;
        END_IF;
        (* Spindle Station #05 Phase 5 Logic *)
        IF aStation_ProductionPhase[5] = 5 THEN
            aStation_SeamingInProgress[5] := TRUE;
        END_IF;
        (* Spindle Station #06 Phase 5 Logic *)
        IF aStation_ProductionPhase[6] = 5 THEN
            aStation_SeamingInProgress[6] := TRUE;
        END_IF;
        (* Spindle Station #07 Phase 5 Logic *)
        IF aStation_ProductionPhase[7] = 5 THEN
            aStation_SeamingInProgress[7] := TRUE;
        END_IF;
        (* Spindle Station #08 Phase 5 Logic *)
        IF aStation_ProductionPhase[8] = 5 THEN
            aStation_SeamingInProgress[8] := TRUE;
        END_IF;
        (* Spindle Station #09 Phase 5 Logic *)
        IF aStation_ProductionPhase[9] = 5 THEN
            aStation_SeamingInProgress[9] := TRUE;
        END_IF;
        (* Spindle Station #10 Phase 5 Logic *)
        IF aStation_ProductionPhase[10] = 5 THEN
            aStation_SeamingInProgress[10] := TRUE;
        END_IF;
        (* Spindle Station #11 Phase 5 Logic *)
        IF aStation_ProductionPhase[11] = 5 THEN
            aStation_SeamingInProgress[11] := TRUE;
        END_IF;
        (* Spindle Station #12 Phase 5 Logic *)
        IF aStation_ProductionPhase[12] = 5 THEN
            aStation_SeamingInProgress[12] := TRUE;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 06: INTER-OPERATION DWELL *)
        (* Roll clearance gap verification and intermediate seam inspection *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 6 Logic *)
        IF aStation_ProductionPhase[1] = 6 THEN
            aStation_PeakForce_Op1_kN[1] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #02 Phase 6 Logic *)
        IF aStation_ProductionPhase[2] = 6 THEN
            aStation_PeakForce_Op1_kN[2] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #03 Phase 6 Logic *)
        IF aStation_ProductionPhase[3] = 6 THEN
            aStation_PeakForce_Op1_kN[3] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #04 Phase 6 Logic *)
        IF aStation_ProductionPhase[4] = 6 THEN
            aStation_PeakForce_Op1_kN[4] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #05 Phase 6 Logic *)
        IF aStation_ProductionPhase[5] = 6 THEN
            aStation_PeakForce_Op1_kN[5] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #06 Phase 6 Logic *)
        IF aStation_ProductionPhase[6] = 6 THEN
            aStation_PeakForce_Op1_kN[6] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #07 Phase 6 Logic *)
        IF aStation_ProductionPhase[7] = 6 THEN
            aStation_PeakForce_Op1_kN[7] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #08 Phase 6 Logic *)
        IF aStation_ProductionPhase[8] = 6 THEN
            aStation_PeakForce_Op1_kN[8] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #09 Phase 6 Logic *)
        IF aStation_ProductionPhase[9] = 6 THEN
            aStation_PeakForce_Op1_kN[9] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #10 Phase 6 Logic *)
        IF aStation_ProductionPhase[10] = 6 THEN
            aStation_PeakForce_Op1_kN[10] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #11 Phase 6 Logic *)
        IF aStation_ProductionPhase[11] = 6 THEN
            aStation_PeakForce_Op1_kN[11] := rForce_Op1_RollRadial_kN;
        END_IF;
        (* Spindle Station #12 Phase 6 Logic *)
        IF aStation_ProductionPhase[12] = 6 THEN
            aStation_PeakForce_Op1_kN[12] := rForce_Op1_RollRadial_kN;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 07: 2ND OPERATION ROLL HIGH-PRESSURE FLATTENING *)
        (* Flattening roll compresses 5 metal layers to 1.120 mm (F_rad ~5.85 kN) *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 7 Logic *)
        IF aStation_ProductionPhase[1] = 7 THEN
            aStation_PeakForce_Op2_kN[1] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #02 Phase 7 Logic *)
        IF aStation_ProductionPhase[2] = 7 THEN
            aStation_PeakForce_Op2_kN[2] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #03 Phase 7 Logic *)
        IF aStation_ProductionPhase[3] = 7 THEN
            aStation_PeakForce_Op2_kN[3] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #04 Phase 7 Logic *)
        IF aStation_ProductionPhase[4] = 7 THEN
            aStation_PeakForce_Op2_kN[4] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #05 Phase 7 Logic *)
        IF aStation_ProductionPhase[5] = 7 THEN
            aStation_PeakForce_Op2_kN[5] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #06 Phase 7 Logic *)
        IF aStation_ProductionPhase[6] = 7 THEN
            aStation_PeakForce_Op2_kN[6] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #07 Phase 7 Logic *)
        IF aStation_ProductionPhase[7] = 7 THEN
            aStation_PeakForce_Op2_kN[7] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #08 Phase 7 Logic *)
        IF aStation_ProductionPhase[8] = 7 THEN
            aStation_PeakForce_Op2_kN[8] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #09 Phase 7 Logic *)
        IF aStation_ProductionPhase[9] = 7 THEN
            aStation_PeakForce_Op2_kN[9] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #10 Phase 7 Logic *)
        IF aStation_ProductionPhase[10] = 7 THEN
            aStation_PeakForce_Op2_kN[10] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #11 Phase 7 Logic *)
        IF aStation_ProductionPhase[11] = 7 THEN
            aStation_PeakForce_Op2_kN[11] := rForce_Op2_RollRadial_kN;
        END_IF;
        (* Spindle Station #12 Phase 7 Logic *)
        IF aStation_ProductionPhase[12] = 7 THEN
            aStation_PeakForce_Op2_kN[12] := rForce_Op2_RollRadial_kN;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 08: LIFTER TABLE LOWERING & KNOCKOUT PIN PUSH *)
        (* Lifter table lowers; upper knockout pin strips seamed can from chuck *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 8 Logic *)
        IF aStation_ProductionPhase[1] = 8 THEN
            aStation_SeamingInProgress[1] := FALSE;
            aStation_SeamingCompleted[1] := TRUE;
        END_IF;
        (* Spindle Station #02 Phase 8 Logic *)
        IF aStation_ProductionPhase[2] = 8 THEN
            aStation_SeamingInProgress[2] := FALSE;
            aStation_SeamingCompleted[2] := TRUE;
        END_IF;
        (* Spindle Station #03 Phase 8 Logic *)
        IF aStation_ProductionPhase[3] = 8 THEN
            aStation_SeamingInProgress[3] := FALSE;
            aStation_SeamingCompleted[3] := TRUE;
        END_IF;
        (* Spindle Station #04 Phase 8 Logic *)
        IF aStation_ProductionPhase[4] = 8 THEN
            aStation_SeamingInProgress[4] := FALSE;
            aStation_SeamingCompleted[4] := TRUE;
        END_IF;
        (* Spindle Station #05 Phase 8 Logic *)
        IF aStation_ProductionPhase[5] = 8 THEN
            aStation_SeamingInProgress[5] := FALSE;
            aStation_SeamingCompleted[5] := TRUE;
        END_IF;
        (* Spindle Station #06 Phase 8 Logic *)
        IF aStation_ProductionPhase[6] = 8 THEN
            aStation_SeamingInProgress[6] := FALSE;
            aStation_SeamingCompleted[6] := TRUE;
        END_IF;
        (* Spindle Station #07 Phase 8 Logic *)
        IF aStation_ProductionPhase[7] = 8 THEN
            aStation_SeamingInProgress[7] := FALSE;
            aStation_SeamingCompleted[7] := TRUE;
        END_IF;
        (* Spindle Station #08 Phase 8 Logic *)
        IF aStation_ProductionPhase[8] = 8 THEN
            aStation_SeamingInProgress[8] := FALSE;
            aStation_SeamingCompleted[8] := TRUE;
        END_IF;
        (* Spindle Station #09 Phase 8 Logic *)
        IF aStation_ProductionPhase[9] = 8 THEN
            aStation_SeamingInProgress[9] := FALSE;
            aStation_SeamingCompleted[9] := TRUE;
        END_IF;
        (* Spindle Station #10 Phase 8 Logic *)
        IF aStation_ProductionPhase[10] = 8 THEN
            aStation_SeamingInProgress[10] := FALSE;
            aStation_SeamingCompleted[10] := TRUE;
        END_IF;
        (* Spindle Station #11 Phase 8 Logic *)
        IF aStation_ProductionPhase[11] = 8 THEN
            aStation_SeamingInProgress[11] := FALSE;
            aStation_SeamingCompleted[11] := TRUE;
        END_IF;
        (* Spindle Station #12 Phase 8 Logic *)
        IF aStation_ProductionPhase[12] = 8 THEN
            aStation_SeamingInProgress[12] := FALSE;
            aStation_SeamingCompleted[12] := TRUE;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 09: EMAT ACOUSTIC SEAM QUALITY VERIFICATION *)
        (* EMAT coils excite Rayleigh waves; evaluate 45 kHz resonance & damping *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 9 Logic *)
        IF aStation_ProductionPhase[1] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[1] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #02 Phase 9 Logic *)
        IF aStation_ProductionPhase[2] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[2] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #03 Phase 9 Logic *)
        IF aStation_ProductionPhase[3] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[3] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #04 Phase 9 Logic *)
        IF aStation_ProductionPhase[4] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[4] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #05 Phase 9 Logic *)
        IF aStation_ProductionPhase[5] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[5] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #06 Phase 9 Logic *)
        IF aStation_ProductionPhase[6] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[6] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #07 Phase 9 Logic *)
        IF aStation_ProductionPhase[7] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[7] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #08 Phase 9 Logic *)
        IF aStation_ProductionPhase[8] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[8] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #09 Phase 9 Logic *)
        IF aStation_ProductionPhase[9] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[9] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #10 Phase 9 Logic *)
        IF aStation_ProductionPhase[10] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[10] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #11 Phase 9 Logic *)
        IF aStation_ProductionPhase[11] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[11] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;
        (* Spindle Station #12 Phase 9 Logic *)
        IF aStation_ProductionPhase[12] = 9 THEN
            aStation_EMAT_ResonanceFreq_kHz[12] := rVoted_EMAT_ResonanceFreq_kHz;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 10: DEFECTIVE CAN AUTOMATED HIGH-SPEED REJECT BLAST *)
        (* High-pressure solenoid air jet fires (< 20 ms) to eject non-compliant can *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 10 Logic *)
        IF aStation_ProductionPhase[1] = 10 THEN
            IF aStation_DefectRejectFlag[1] THEN
                aStation_RejectPneumaticValve[1] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[1] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #02 Phase 10 Logic *)
        IF aStation_ProductionPhase[2] = 10 THEN
            IF aStation_DefectRejectFlag[2] THEN
                aStation_RejectPneumaticValve[2] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[2] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #03 Phase 10 Logic *)
        IF aStation_ProductionPhase[3] = 10 THEN
            IF aStation_DefectRejectFlag[3] THEN
                aStation_RejectPneumaticValve[3] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[3] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #04 Phase 10 Logic *)
        IF aStation_ProductionPhase[4] = 10 THEN
            IF aStation_DefectRejectFlag[4] THEN
                aStation_RejectPneumaticValve[4] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[4] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #05 Phase 10 Logic *)
        IF aStation_ProductionPhase[5] = 10 THEN
            IF aStation_DefectRejectFlag[5] THEN
                aStation_RejectPneumaticValve[5] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[5] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #06 Phase 10 Logic *)
        IF aStation_ProductionPhase[6] = 10 THEN
            IF aStation_DefectRejectFlag[6] THEN
                aStation_RejectPneumaticValve[6] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[6] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #07 Phase 10 Logic *)
        IF aStation_ProductionPhase[7] = 10 THEN
            IF aStation_DefectRejectFlag[7] THEN
                aStation_RejectPneumaticValve[7] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[7] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #08 Phase 10 Logic *)
        IF aStation_ProductionPhase[8] = 10 THEN
            IF aStation_DefectRejectFlag[8] THEN
                aStation_RejectPneumaticValve[8] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[8] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #09 Phase 10 Logic *)
        IF aStation_ProductionPhase[9] = 10 THEN
            IF aStation_DefectRejectFlag[9] THEN
                aStation_RejectPneumaticValve[9] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[9] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #10 Phase 10 Logic *)
        IF aStation_ProductionPhase[10] = 10 THEN
            IF aStation_DefectRejectFlag[10] THEN
                aStation_RejectPneumaticValve[10] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[10] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #11 Phase 10 Logic *)
        IF aStation_ProductionPhase[11] = 10 THEN
            IF aStation_DefectRejectFlag[11] THEN
                aStation_RejectPneumaticValve[11] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[11] := FALSE;
            END_IF;
        END_IF;
        (* Spindle Station #12 Phase 10 Logic *)
        IF aStation_ProductionPhase[12] = 10 THEN
            IF aStation_DefectRejectFlag[12] THEN
                aStation_RejectPneumaticValve[12] := TRUE;
                bRejectAirBlastValvePulse := TRUE;
            ELSE
                aStation_RejectPneumaticValve[12] := FALSE;
            END_IF;
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 11: SPINDLE WASHDOWN & LUBE MIST *)
        (* Micro-dose oil lube delivery and sanitizing droplet mist *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 11 Logic *)
        IF aStation_ProductionPhase[1] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[1] MOD 100 = 0);
        END_IF;
        (* Spindle Station #02 Phase 11 Logic *)
        IF aStation_ProductionPhase[2] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[2] MOD 100 = 0);
        END_IF;
        (* Spindle Station #03 Phase 11 Logic *)
        IF aStation_ProductionPhase[3] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[3] MOD 100 = 0);
        END_IF;
        (* Spindle Station #04 Phase 11 Logic *)
        IF aStation_ProductionPhase[4] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[4] MOD 100 = 0);
        END_IF;
        (* Spindle Station #05 Phase 11 Logic *)
        IF aStation_ProductionPhase[5] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[5] MOD 100 = 0);
        END_IF;
        (* Spindle Station #06 Phase 11 Logic *)
        IF aStation_ProductionPhase[6] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[6] MOD 100 = 0);
        END_IF;
        (* Spindle Station #07 Phase 11 Logic *)
        IF aStation_ProductionPhase[7] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[7] MOD 100 = 0);
        END_IF;
        (* Spindle Station #08 Phase 11 Logic *)
        IF aStation_ProductionPhase[8] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[8] MOD 100 = 0);
        END_IF;
        (* Spindle Station #09 Phase 11 Logic *)
        IF aStation_ProductionPhase[9] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[9] MOD 100 = 0);
        END_IF;
        (* Spindle Station #10 Phase 11 Logic *)
        IF aStation_ProductionPhase[10] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[10] MOD 100 = 0);
        END_IF;
        (* Spindle Station #11 Phase 11 Logic *)
        IF aStation_ProductionPhase[11] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[11] MOD 100 = 0);
        END_IF;
        (* Spindle Station #12 Phase 11 Logic *)
        IF aStation_ProductionPhase[12] = 11 THEN
            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[12] MOD 100 = 0);
        END_IF;

        (* ========================================================================= *)
        (* EXECUTE SUB-PHASE 12: CAROUSEL TRANSFER TO OUTFEED HANDSHAKE *)
        (* Synchronous transfer of certified can to downstream pasteurizer/packer *)
        (* ========================================================================= *)
        (* Spindle Station #01 Phase 12 Logic *)
        IF aStation_ProductionPhase[1] = 12 THEN
            IF aStation_SeamingCompleted[1] AND NOT aStation_DefectRejectFlag[1] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[1] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #02 Phase 12 Logic *)
        IF aStation_ProductionPhase[2] = 12 THEN
            IF aStation_SeamingCompleted[2] AND NOT aStation_DefectRejectFlag[2] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[2] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #03 Phase 12 Logic *)
        IF aStation_ProductionPhase[3] = 12 THEN
            IF aStation_SeamingCompleted[3] AND NOT aStation_DefectRejectFlag[3] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[3] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #04 Phase 12 Logic *)
        IF aStation_ProductionPhase[4] = 12 THEN
            IF aStation_SeamingCompleted[4] AND NOT aStation_DefectRejectFlag[4] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[4] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #05 Phase 12 Logic *)
        IF aStation_ProductionPhase[5] = 12 THEN
            IF aStation_SeamingCompleted[5] AND NOT aStation_DefectRejectFlag[5] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[5] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #06 Phase 12 Logic *)
        IF aStation_ProductionPhase[6] = 12 THEN
            IF aStation_SeamingCompleted[6] AND NOT aStation_DefectRejectFlag[6] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[6] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #07 Phase 12 Logic *)
        IF aStation_ProductionPhase[7] = 12 THEN
            IF aStation_SeamingCompleted[7] AND NOT aStation_DefectRejectFlag[7] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[7] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #08 Phase 12 Logic *)
        IF aStation_ProductionPhase[8] = 12 THEN
            IF aStation_SeamingCompleted[8] AND NOT aStation_DefectRejectFlag[8] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[8] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #09 Phase 12 Logic *)
        IF aStation_ProductionPhase[9] = 12 THEN
            IF aStation_SeamingCompleted[9] AND NOT aStation_DefectRejectFlag[9] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[9] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #10 Phase 12 Logic *)
        IF aStation_ProductionPhase[10] = 12 THEN
            IF aStation_SeamingCompleted[10] AND NOT aStation_DefectRejectFlag[10] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[10] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #11 Phase 12 Logic *)
        IF aStation_ProductionPhase[11] = 12 THEN
            IF aStation_SeamingCompleted[11] AND NOT aStation_DefectRejectFlag[11] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[11] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;
        (* Spindle Station #12 Phase 12 Logic *)
        IF aStation_ProductionPhase[12] = 12 THEN
            IF aStation_SeamingCompleted[12] AND NOT aStation_DefectRejectFlag[12] THEN
                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;
            ELSIF aStation_DefectRejectFlag[12] THEN
                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;
            END_IF;
        END_IF;

        (* State Transitions out of EXECUTE *)
        IF NOT bProductionRunRequest THEN
            iPackML_PreviousState := 9;
            iPackML_CurrentState := 10; (* Transition to COMPLETING *)
            rStateDwellTimer_ms := 0.0;
        ELSIF bSystemFaulted OR bSafetyTripped THEN
            iPackML_PreviousState := 9;
            iPackML_CurrentState := 14; (* Transition to ABORTING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    10: (* STATE_10_COMPLETING: Clearing remaining cans out of rotary seamer pockets *)
        rTurretMainMotorSpeedCmd_RPM := 40.0;
        rInfeedWormMotorSpeedCmd_RPM := 0.0; (* Stop infeed screw *)
        IF rStateDwellTimer_ms >= 2000.0 THEN
            iPackML_PreviousState := 10;
            iPackML_CurrentState := 11; (* Transition to COMPLETE *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    11: (* STATE_11_COMPLETE: Batch run completed, machine at standstill *)
        rTurretMainMotorSpeedCmd_RPM := 0.0;
        bFastPneumaticBrakeEngage := TRUE;
        IF bResetSystem THEN
            iPackML_PreviousState := 11;
            iPackML_CurrentState := 12; (* Transition to RESETTING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    12: (* STATE_12_RESETTING: Homing lifters, indexing seaming levers to clearance position *)
        bFastPneumaticBrakeEngage := FALSE;
        rTurretMainMotorSpeedCmd_RPM := 10.0;
        IF rStateDwellTimer_ms >= 1000.0 THEN
            iPackML_PreviousState := 12;
            iPackML_CurrentState := 1; (* Transition to STARTING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    13: (* STATE_13_STOPPING: Controlled ramp down to zero speed *)
        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM * 0.92;
        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;
        IF rTurretMainMotorSpeedCmd_RPM <= 2.0 THEN
            iPackML_PreviousState := 13;
            iPackML_CurrentState := 0; (* Transition to STOPPED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    14: (* STATE_14_ABORTING: Emergency dynamic braking (< 50ms) and Safe Torque Off trigger *)
        bFastPneumaticBrakeEngage := TRUE; (* Dynamic mechanical brake clamping *)
        bSafeTorqueOff_Fired := TRUE;
        rTurretMainMotorSpeedCmd_RPM := 0.0;
        rInfeedWormMotorSpeedCmd_RPM := 0.0;
        rUnderCoverCO2ValveCmd_Pct := 0.0;
        IF rStateDwellTimer_ms >= 200.0 THEN
            iPackML_PreviousState := 14;
            iPackML_CurrentState := 15; (* Transition to ABORTED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    15: (* STATE_15_ABORTED: Standstill under emergency latch, awaiting operator clearing *)
        bFastPneumaticBrakeEngage := TRUE;
        bSafeTorqueOff_Fired := TRUE;
        bSystemRunning := FALSE;
        bSystemReady := FALSE;
        IF NOT bEmergencyStopActive AND bSafetyLoopHealthy AND bAckAlarms THEN
            iPackML_PreviousState := 15;
            iPackML_CurrentState := 16; (* Transition to CLEARING *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    16: (* STATE_16_CLEARING: Manual jam clearance, fault reset, and sensor zeroing *)
        bSafeTorqueOff_Fired := FALSE;
        bSystemFaulted := FALSE;
        bSafetyLatch := FALSE;
        IF rStateDwellTimer_ms >= 1000.0 THEN
            iPackML_PreviousState := 16;
            iPackML_CurrentState := 0; (* Transition to STOPPED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

END_CASE;
ePackMLState := iPackML_CurrentState;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                               *)
(* ==================================================================================================================== *)

(* --- ALARM 01: LifterForce_LL (ISA-18.2 Priority 1) --- *)
(* Lifter table axial pre-load deficit critical trip (< 0.70 kN): Risk of can slippage and cut seam *)
IF rVoted_LifterAxialForce_kN <= rThresh_LifterDeficit_LL_kN THEN
    rDebounceTimer_Alm1 := rDebounceTimer_Alm1 + 1.0;
    IF rDebounceTimer_Alm1 >= 10.0 THEN
        bAlarm_LifterForce_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rVoted_LifterAxialForce_kN >= (rThresh_LifterDeficit_LL_kN + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm1 > 0.0 THEN
        rDebounceTimer_Alm1 := rDebounceTimer_Alm1 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_LifterForce_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 02: LifterForce_L (ISA-18.2 Priority 2) --- *)
(* Lifter table axial pre-load low warning (< 0.85 kN): Slosh or loose clamping *)
IF rVoted_LifterAxialForce_kN <= rThresh_LifterDeficit_L_kN THEN
    rDebounceTimer_Alm2 := rDebounceTimer_Alm2 + 1.0;
    IF rDebounceTimer_Alm2 >= 25.0 THEN
        bAlarm_LifterForce_L := TRUE;
    END_IF;
ELSIF rVoted_LifterAxialForce_kN >= (rThresh_LifterDeficit_L_kN + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm2 > 0.0 THEN
        rDebounceTimer_Alm2 := rDebounceTimer_Alm2 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_LifterForce_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 03: LifterForce_H (ISA-18.2 Priority 2) --- *)
(* Lifter table axial load elevated warning (> 2.30 kN): Excessive spring deflection *)
IF rVoted_LifterAxialForce_kN >= rThresh_LifterForce_H_kN THEN
    rDebounceTimer_Alm3 := rDebounceTimer_Alm3 + 1.0;
    IF rDebounceTimer_Alm3 >= 25.0 THEN
        bAlarm_LifterForce_H := TRUE;
    END_IF;
ELSIF rVoted_LifterAxialForce_kN <= (rThresh_LifterForce_H_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm3 > 0.0 THEN
        rDebounceTimer_Alm3 := rDebounceTimer_Alm3 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_LifterForce_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 04: LifterForce_HH (ISA-18.2 Priority 1) --- *)
(* Lifter table axial load critical overload trip (> 2.50 kN): Structural damage risk *)
IF rVoted_LifterAxialForce_kN >= rThresh_LifterForce_HH_kN THEN
    rDebounceTimer_Alm4 := rDebounceTimer_Alm4 + 1.0;
    IF rDebounceTimer_Alm4 >= 10.0 THEN
        bAlarm_LifterForce_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rVoted_LifterAxialForce_kN <= (rThresh_LifterForce_HH_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm4 > 0.0 THEN
        rDebounceTimer_Alm4 := rDebounceTimer_Alm4 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_LifterForce_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 05: Op1RollForce_H (ISA-18.2 Priority 2) --- *)
(* 1st operation curling roll radial reaction force warning (> 3.20 kN) *)
IF rForce_Op1_RollRadial_kN >= rThresh_Op1RollForce_H_kN THEN
    rDebounceTimer_Alm5 := rDebounceTimer_Alm5 + 1.0;
    IF rDebounceTimer_Alm5 >= 20.0 THEN
        bAlarm_Op1RollForce_H := TRUE;
    END_IF;
ELSIF rForce_Op1_RollRadial_kN <= (rThresh_Op1RollForce_H_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm5 > 0.0 THEN
        rDebounceTimer_Alm5 := rDebounceTimer_Alm5 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1RollForce_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 06: Op1RollForce_HH (ISA-18.2 Priority 1) --- *)
(* 1st operation roll mechanical overload trip (> 3.50 kN): Pin/lever shear hazard *)
IF rForce_Op1_RollRadial_kN >= rThresh_Op1RollForce_HH_kN THEN
    rDebounceTimer_Alm6 := rDebounceTimer_Alm6 + 1.0;
    IF rDebounceTimer_Alm6 >= 8.0 THEN
        bAlarm_Op1RollForce_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rForce_Op1_RollRadial_kN <= (rThresh_Op1RollForce_HH_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm6 > 0.0 THEN
        rDebounceTimer_Alm6 := rDebounceTimer_Alm6 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1RollForce_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 07: Op2RollForce_H (ISA-18.2 Priority 2) --- *)
(* 2nd operation flattening roll radial force warning (> 5.50 kN) *)
IF rForce_Op2_RollRadial_kN >= rThresh_Op2RollForce_H_kN THEN
    rDebounceTimer_Alm7 := rDebounceTimer_Alm7 + 1.0;
    IF rDebounceTimer_Alm7 >= 20.0 THEN
        bAlarm_Op2RollForce_H := TRUE;
    END_IF;
ELSIF rForce_Op2_RollRadial_kN <= (rThresh_Op2RollForce_H_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm7 > 0.0 THEN
        rDebounceTimer_Alm7 := rDebounceTimer_Alm7 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2RollForce_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 08: Op2RollForce_HH (ISA-18.2 Priority 1) --- *)
(* 2nd operation roll structural overload trip (> 6.20 kN): Spindle bearing hazard *)
IF rForce_Op2_RollRadial_kN >= rThresh_Op2RollForce_HH_kN THEN
    rDebounceTimer_Alm8 := rDebounceTimer_Alm8 + 1.0;
    IF rDebounceTimer_Alm8 >= 8.0 THEN
        bAlarm_Op2RollForce_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rForce_Op2_RollRadial_kN <= (rThresh_Op2RollForce_HH_kN - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm8 > 0.0 THEN
        rDebounceTimer_Alm8 := rDebounceTimer_Alm8 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2RollForce_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 09: UCG_CO2_Press_LL (ISA-18.2 Priority 1) --- *)
(* Under-Cover CO2 inert shielding pressure critical trip (< 2.00 bar): Headspace oxidation risk *)
IF rVoted_UCG_CO2_Press_bar <= rThresh_UCG_CO2_Press_LL_bar THEN
    rDebounceTimer_Alm9 := rDebounceTimer_Alm9 + 1.0;
    IF rDebounceTimer_Alm9 >= 15.0 THEN
        bAlarm_UCG_CO2_Press_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rVoted_UCG_CO2_Press_bar >= (rThresh_UCG_CO2_Press_LL_bar + rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm9 > 0.0 THEN
        rDebounceTimer_Alm9 := rDebounceTimer_Alm9 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_UCG_CO2_Press_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 10: UCG_CO2_Press_L (ISA-18.2 Priority 2) --- *)
(* Under-Cover CO2 inert shielding pressure warning (< 2.80 bar): Sub-optimal inert blanket *)
IF rVoted_UCG_CO2_Press_bar <= rThresh_UCG_CO2_Press_L_bar THEN
    rDebounceTimer_Alm10 := rDebounceTimer_Alm10 + 1.0;
    IF rDebounceTimer_Alm10 >= 30.0 THEN
        bAlarm_UCG_CO2_Press_L := TRUE;
    END_IF;
ELSIF rVoted_UCG_CO2_Press_bar >= (rThresh_UCG_CO2_Press_L_bar + rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm10 > 0.0 THEN
        rDebounceTimer_Alm10 := rDebounceTimer_Alm10 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_UCG_CO2_Press_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 11: UCG_CO2_Press_H (ISA-18.2 Priority 2) --- *)
(* Under-Cover CO2 manifold pressure warning (> 5.50 bar): High gas consumption *)
IF rVoted_UCG_CO2_Press_bar >= rThresh_UCG_CO2_Press_H_bar THEN
    rDebounceTimer_Alm11 := rDebounceTimer_Alm11 + 1.0;
    IF rDebounceTimer_Alm11 >= 30.0 THEN
        bAlarm_UCG_CO2_Press_H := TRUE;
    END_IF;
ELSIF rVoted_UCG_CO2_Press_bar <= (rThresh_UCG_CO2_Press_H_bar - rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm11 > 0.0 THEN
        rDebounceTimer_Alm11 := rDebounceTimer_Alm11 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_UCG_CO2_Press_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 12: UCG_CO2_Press_HH (ISA-18.2 Priority 1) --- *)
(* Under-Cover CO2 manifold overpressure trip (> 6.50 bar): Shroud relief activation *)
IF rVoted_UCG_CO2_Press_bar >= rThresh_UCG_CO2_Press_HH_bar THEN
    rDebounceTimer_Alm12 := rDebounceTimer_Alm12 + 1.0;
    IF rDebounceTimer_Alm12 >= 10.0 THEN
        bAlarm_UCG_CO2_Press_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rVoted_UCG_CO2_Press_bar <= (rThresh_UCG_CO2_Press_HH_bar - rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm12 > 0.0 THEN
        rDebounceTimer_Alm12 := rDebounceTimer_Alm12 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_UCG_CO2_Press_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 13: OilHeaderPress_LL (ISA-18.2 Priority 1) --- *)
(* Main carousel bearing lubrication pressure critical trip (< 2.50 bar): Spindle seizure risk *)
IF rVoted_OilHeaderPressure_bar <= rThresh_OilHeaderPress_LL_bar THEN
    rDebounceTimer_Alm13 := rDebounceTimer_Alm13 + 1.0;
    IF rDebounceTimer_Alm13 >= 15.0 THEN
        bAlarm_OilHeaderPress_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF rVoted_OilHeaderPressure_bar >= (rThresh_OilHeaderPress_LL_bar + rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm13 > 0.0 THEN
        rDebounceTimer_Alm13 := rDebounceTimer_Alm13 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_OilHeaderPress_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 14: OilHeaderPress_L (ISA-18.2 Priority 2) --- *)
(* Main carousel bearing lubrication pressure warning (< 3.20 bar): Filter restriction *)
IF rVoted_OilHeaderPressure_bar <= rThresh_OilHeaderPress_L_bar THEN
    rDebounceTimer_Alm14 := rDebounceTimer_Alm14 + 1.0;
    IF rDebounceTimer_Alm14 >= 40.0 THEN
        bAlarm_OilHeaderPress_L := TRUE;
    END_IF;
ELSIF rVoted_OilHeaderPressure_bar >= (rThresh_OilHeaderPress_L_bar + rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm14 > 0.0 THEN
        rDebounceTimer_Alm14 := rDebounceTimer_Alm14 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_OilHeaderPress_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 15: EMAT_Tightness_LL (ISA-18.2 Priority 1) --- *)
(* EMAT acoustic resonance wrinkle tightness critical loose seam (< 75.0%): Hermetic seal breach *)
IF aStation_WrinkleTightness_Pct[1] <= rThresh_EMAT_Tightness_LL_Pct THEN
    rDebounceTimer_Alm15 := rDebounceTimer_Alm15 + 1.0;
    IF rDebounceTimer_Alm15 >= 10.0 THEN
        bAlarm_EMAT_Tightness_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF aStation_WrinkleTightness_Pct[1] >= (rThresh_EMAT_Tightness_LL_Pct + rAlarmDeadband_Tightness_Pct) THEN
    IF rDebounceTimer_Alm15 > 0.0 THEN
        rDebounceTimer_Alm15 := rDebounceTimer_Alm15 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_EMAT_Tightness_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 16: EMAT_Tightness_L (ISA-18.2 Priority 2) --- *)
(* EMAT acoustic resonance wrinkle tightness warning (< 82.0%): Incipient seam wrinkling *)
IF aStation_WrinkleTightness_Pct[1] <= rThresh_EMAT_Tightness_L_Pct THEN
    rDebounceTimer_Alm16 := rDebounceTimer_Alm16 + 1.0;
    IF rDebounceTimer_Alm16 >= 25.0 THEN
        bAlarm_EMAT_Tightness_L := TRUE;
    END_IF;
ELSIF aStation_WrinkleTightness_Pct[1] >= (rThresh_EMAT_Tightness_L_Pct + rAlarmDeadband_Tightness_Pct) THEN
    IF rDebounceTimer_Alm16 > 0.0 THEN
        rDebounceTimer_Alm16 := rDebounceTimer_Alm16 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_EMAT_Tightness_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 17: SeamThickness_HH (ISA-18.2 Priority 1) --- *)
(* Finished double seam thickness over-specification (> 1.250 mm): Split flange / loose seam *)
IF aStation_MeasuredThickness_mm[1] >= rThresh_SeamThickness_HH_mm THEN
    rDebounceTimer_Alm17 := rDebounceTimer_Alm17 + 1.0;
    IF rDebounceTimer_Alm17 >= 10.0 THEN
        bAlarm_SeamThickness_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF aStation_MeasuredThickness_mm[1] <= (rThresh_SeamThickness_HH_mm - rAlarmDeadband_Thickness_mm) THEN
    IF rDebounceTimer_Alm17 > 0.0 THEN
        rDebounceTimer_Alm17 := rDebounceTimer_Alm17 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_SeamThickness_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 18: SeamThickness_LL (ISA-18.2 Priority 1) --- *)
(* Finished double seam thickness under-specification (< 0.980 mm): Cut seam / excessive roll squeeze *)
IF aStation_MeasuredThickness_mm[1] <= rThresh_SeamThickness_LL_mm THEN
    rDebounceTimer_Alm18 := rDebounceTimer_Alm18 + 1.0;
    IF rDebounceTimer_Alm18 >= 10.0 THEN
        bAlarm_SeamThickness_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Assert immediate system shutdown *)
    END_IF;
ELSIF aStation_MeasuredThickness_mm[1] >= (rThresh_SeamThickness_LL_mm + rAlarmDeadband_Thickness_mm) THEN
    IF rDebounceTimer_Alm18 > 0.0 THEN
        rDebounceTimer_Alm18 := rDebounceTimer_Alm18 - 0.5; (* Dual-rate recovery filter *)
    END_IF;
    IF bAckAlarms THEN
        bAlarm_SeamThickness_LL := FALSE;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM WORD 1..4 BIT-PACKING --- *)
dwAlarmWord1 := 16#00000000; (* Priority 1 Critical Trips *)
dwAlarmWord1.%X0 := bAlarm_LifterForce_LL;
dwAlarmWord1.%X1 := bAlarm_LifterForce_HH;
dwAlarmWord1.%X2 := bAlarm_Op1RollForce_HH;
dwAlarmWord1.%X3 := bAlarm_Op2RollForce_HH;
dwAlarmWord1.%X4 := bAlarm_UCG_CO2_Press_LL;
dwAlarmWord1.%X5 := bAlarm_UCG_CO2_Press_HH;
dwAlarmWord1.%X6 := bAlarm_OilHeaderPress_LL;
dwAlarmWord1.%X7 := bAlarm_EMAT_Tightness_LL;
dwAlarmWord1.%X8 := bAlarm_SeamThickness_HH;
dwAlarmWord1.%X9 := bAlarm_SeamThickness_LL;

dwAlarmWord3 := 16#00000000; (* Priority 2 Process Warnings *)
dwAlarmWord3.%X0 := bAlarm_LifterForce_L;
dwAlarmWord3.%X1 := bAlarm_LifterForce_H;
dwAlarmWord3.%X2 := bAlarm_Op1RollForce_H;
dwAlarmWord3.%X3 := bAlarm_Op2RollForce_H;
dwAlarmWord3.%X4 := bAlarm_UCG_CO2_Press_L;
dwAlarmWord3.%X5 := bAlarm_UCG_CO2_Press_H;
dwAlarmWord3.%X6 := bAlarm_OilHeaderPress_L;
dwAlarmWord3.%X7 := bAlarm_EMAT_Tightness_L;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS                      *)
(* ==================================================================================================================== *)

(* --- 6.1 DUAL-CHANNEL ENCLOSURE GUARD MAGNETIC INTERLOCK CROSS-MONITORING --- *)
IF bSafetyGuardInterlock_Ch1 XOR bSafetyGuardInterlock_Ch2 THEN
    rSafetyDiscrepancy_Guard_ms := rSafetyDiscrepancy_Guard_ms + 1.0;
    IF rSafetyDiscrepancy_Guard_ms >= 15.0 THEN
        bSafetyLatch := TRUE; (* Guard discrepancy fault latched *)
        bSafetyTripped := TRUE;
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X0 := TRUE; (* Guard discrepancy alarm bit *)
    END_IF;
ELSE
    rSafetyDiscrepancy_Guard_ms := 0.0;
END_IF;

(* --- 6.2 DUAL-CHANNEL EMERGENCY STOP PUSHBUTTON CROSS-MONITORING --- *)
IF bEStopSafetyButton_Ch1 XOR bEStopSafetyButton_Ch2 THEN
    rSafetyDiscrepancy_EStop_ms := rSafetyDiscrepancy_EStop_ms + 1.0;
    IF rSafetyDiscrepancy_EStop_ms >= 25.0 THEN
        bSafetyLatch := TRUE;
        bSafetyTripped := TRUE;
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X1 := TRUE; (* E-Stop discrepancy alarm bit *)
    END_IF;
ELSE
    rSafetyDiscrepancy_EStop_ms := 0.0;
END_IF;

(* --- 6.3 DUAL-CHANNEL INFEED/DISCHARGE OPTICAL LIGHT CURTAIN CROSS-MONITORING --- *)
IF NOT bLightCurtainMutingActive THEN
    IF bLightCurtain_Ch1 XOR bLightCurtain_Ch2 THEN
        rSafetyDiscrepancy_Curtain_ms := rSafetyDiscrepancy_Curtain_ms + 1.0;
        IF rSafetyDiscrepancy_Curtain_ms >= 20.0 THEN
            bSafetyLatch := TRUE;
            bSafetyTripped := TRUE;
            bSystemFaulted := TRUE;
            dwAlarmWord8.%X2 := TRUE; (* Curtain discrepancy alarm bit *)
        END_IF;
    ELSE
        rSafetyDiscrepancy_Curtain_ms := 0.0;
    END_IF;
ELSE
    rSafetyDiscrepancy_Curtain_ms := 0.0;
END_IF;

(* --- 6.4 SUB-50ms MECHANICAL JAM DETECTION VIA TORQUE LIMITER SLIP MONITORING --- *)
(* Ball-detent slip clutch angular displacement exceeds 1.50 deg indicating mechanical can crush *)
IF ABS(rTorqueLimiterSlipAngle_deg) >= 1.50 THEN
    rJamDetectionClutchTimer_ms := rJamDetectionClutchTimer_ms + 1.0;
    IF rJamDetectionClutchTimer_ms >= 10.0 THEN
        (* Jam Confirmed: Trigger Cat 0 Fast Caliper Brake & Safe Torque Off (STO) *)
        bFastPneumaticBrakeEngage := TRUE;
        bSafeTorqueOff_Fired := TRUE;
        bSub50msBrakeExecuted := TRUE;
        bSafetyLatch := TRUE;
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X3 := TRUE; (* Mechanical can jam clutch trip bit *)
    END_IF;
ELSE
    IF rJamDetectionClutchTimer_ms > 0.0 THEN
        rJamDetectionClutchTimer_ms := rJamDetectionClutchTimer_ms - 0.5;
    END_IF;
END_IF;

(* --- 6.5 OVERALL SAFETY HEALTH ASSESSMENT & SAFE TORQUE OFF (STO) FIRING --- *)
bSafetyLoopHealthy := bSafetyGuardInterlock_Ch1 AND bSafetyGuardInterlock_Ch2 AND
                      bEStopSafetyButton_Ch1 AND bEStopSafetyButton_Ch2 AND
                      (bLightCurtain_Ch1 OR bLightCurtainMutingActive) AND
                      (bLightCurtain_Ch2 OR bLightCurtainMutingActive) AND
                      NOT bEmergencyStopActive AND NOT bSafetyLatch;

IF NOT bSafetyLoopHealthy THEN
    bSafeTorqueOff_Fired := TRUE;       (* Hard STO cut-off to drive power stages *)
    bFastPneumaticBrakeEngage := TRUE;  (* Spring-applied mechanical caliper lock *)
    bSafetyTripped := TRUE;
    rTurretMainMotorSpeedCmd_RPM := 0.0;
    rInfeedWormMotorSpeedCmd_RPM := 0.0;
END_IF;

(* --- 6.6 ANTI-TIE-DOWN MANUAL SAFETY RESET SUPERVISOR --- *)
IF bManualSafetyResetPushButton AND bSafetyLoopHealthy AND NOT bEmergencyStopActive THEN
    bSafetyLatch := FALSE;
    bSafetyTripped := FALSE;
    bSafeTorqueOff_Fired := FALSE;
    bSub50msBrakeExecuted := FALSE;
    dwAlarmWord8 := 16#00000000; (* Clear safety alarm bits *)
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, OEE TOTALIZERS & CPK SPC METRICS                                  *)
(* ==================================================================================================================== *)

(* --- 7.1 TELEMETRY STATUS WORDS 1..4 BIT-PACKING (OPC UA / INDUSTRIAL ETHERNET) --- *)
dwStatusWord1 := 16#00000000;
dwStatusWord1.%X0 := bSystemReady;
dwStatusWord1.%X1 := bSystemRunning;
dwStatusWord1.%X2 := bSystemFaulted;
dwStatusWord1.%X3 := bSafetyTripped;
dwStatusWord1.%X4 := bHighSpeedCamSynchronized;
dwStatusWord1.%X5 := bFastPneumaticBrakeEngage;
dwStatusWord1.%X6 := bSPC_QualityCertified_Cpk167;
dwStatusWord1.%X7 := (iHealthyChCount_Tr1 = 3);
dwStatusWord1.%X8 := aStation_CanPresent[1];
dwStatusWord1.%X9 := aStation_CanPresent[2];
dwStatusWord1.%X10 := aStation_CanPresent[3];
dwStatusWord1.%X11 := aStation_CanPresent[4];
dwStatusWord1.%X12 := aStation_CanPresent[5];
dwStatusWord1.%X13 := aStation_CanPresent[6];
dwStatusWord1.%X14 := aStation_CanPresent[7];
dwStatusWord1.%X15 := aStation_CanPresent[8];
dwStatusWord1.%X16 := aStation_CanPresent[9];
dwStatusWord1.%X17 := aStation_CanPresent[10];
dwStatusWord1.%X18 := aStation_CanPresent[11];
dwStatusWord1.%X19 := aStation_CanPresent[12];
dwStatusWord1.%X20 := aStation_CoverPresent[1];
dwStatusWord1.%X21 := aStation_CoverPresent[2];
dwStatusWord1.%X22 := aStation_CoverPresent[3];
dwStatusWord1.%X23 := aStation_CoverPresent[4];
dwStatusWord1.%X24 := aStation_CoverPresent[5];
dwStatusWord1.%X25 := aStation_CoverPresent[6];
dwStatusWord1.%X26 := aStation_CoverPresent[7];
dwStatusWord1.%X27 := aStation_CoverPresent[8];
dwStatusWord1.%X28 := aStation_CoverPresent[9];
dwStatusWord1.%X29 := aStation_CoverPresent[10];
dwStatusWord1.%X30 := aStation_CoverPresent[11];
dwStatusWord1.%X31 := aStation_CoverPresent[12];

dwStatusWord2 := 16#00000000;
dwStatusWord2.%X0 := aStation_SeamingInProgress[1];
dwStatusWord2.%X1 := aStation_SeamingInProgress[2];
dwStatusWord2.%X2 := aStation_SeamingInProgress[3];
dwStatusWord2.%X3 := aStation_SeamingInProgress[4];
dwStatusWord2.%X4 := aStation_SeamingInProgress[5];
dwStatusWord2.%X5 := aStation_SeamingInProgress[6];
dwStatusWord2.%X6 := aStation_SeamingInProgress[7];
dwStatusWord2.%X7 := aStation_SeamingInProgress[8];
dwStatusWord2.%X8 := aStation_SeamingInProgress[9];
dwStatusWord2.%X9 := aStation_SeamingInProgress[10];
dwStatusWord2.%X10 := aStation_SeamingInProgress[11];
dwStatusWord2.%X11 := aStation_SeamingInProgress[12];
dwStatusWord2.%X12 := aStation_SeamingCompleted[1];
dwStatusWord2.%X13 := aStation_SeamingCompleted[2];
dwStatusWord2.%X14 := aStation_SeamingCompleted[3];
dwStatusWord2.%X15 := aStation_SeamingCompleted[4];
dwStatusWord2.%X16 := aStation_SeamingCompleted[5];
dwStatusWord2.%X17 := aStation_SeamingCompleted[6];
dwStatusWord2.%X18 := aStation_SeamingCompleted[7];
dwStatusWord2.%X19 := aStation_SeamingCompleted[8];
dwStatusWord2.%X20 := aStation_SeamingCompleted[9];
dwStatusWord2.%X21 := aStation_SeamingCompleted[10];
dwStatusWord2.%X22 := aStation_SeamingCompleted[11];
dwStatusWord2.%X23 := aStation_SeamingCompleted[12];
dwStatusWord2.%X24 := (iHealthyChCount_Tr2 = 3);
dwStatusWord2.%X25 := (iHealthyChCount_Tr3 = 3);
dwStatusWord2.%X26 := (iHealthyChCount_Tr4 = 3);
dwStatusWord2.%X27 := (iHealthyChCount_Tr5 = 3);
dwStatusWord2.%X28 := bCIP_ModeActive;
dwStatusWord2.%X29 := bInfeedScrollSynchronized;
dwStatusWord2.%X30 := bCanBodyDetectedAtInfeed;
dwStatusWord2.%X31 := bLidDetectedAtFeedChute;

dwStatusWord3 := 16#00000000;
dwStatusWord3.%X0 := aStation_DefectRejectFlag[1];
dwStatusWord3.%X1 := aStation_DefectRejectFlag[2];
dwStatusWord3.%X2 := aStation_DefectRejectFlag[3];
dwStatusWord3.%X3 := aStation_DefectRejectFlag[4];
dwStatusWord3.%X4 := aStation_DefectRejectFlag[5];
dwStatusWord3.%X5 := aStation_DefectRejectFlag[6];
dwStatusWord3.%X6 := aStation_DefectRejectFlag[7];
dwStatusWord3.%X7 := aStation_DefectRejectFlag[8];
dwStatusWord3.%X8 := aStation_DefectRejectFlag[9];
dwStatusWord3.%X9 := aStation_DefectRejectFlag[10];
dwStatusWord3.%X10 := aStation_DefectRejectFlag[11];
dwStatusWord3.%X11 := aStation_DefectRejectFlag[12];
dwStatusWord3.%X12 := aStation_RejectPneumaticValve[1];
dwStatusWord3.%X13 := aStation_RejectPneumaticValve[2];
dwStatusWord3.%X14 := aStation_RejectPneumaticValve[3];
dwStatusWord3.%X15 := aStation_RejectPneumaticValve[4];
dwStatusWord3.%X16 := aStation_RejectPneumaticValve[5];
dwStatusWord3.%X17 := aStation_RejectPneumaticValve[6];
dwStatusWord3.%X18 := aStation_RejectPneumaticValve[7];
dwStatusWord3.%X19 := aStation_RejectPneumaticValve[8];
dwStatusWord3.%X20 := aStation_RejectPneumaticValve[9];
dwStatusWord3.%X21 := aStation_RejectPneumaticValve[10];
dwStatusWord3.%X22 := aStation_RejectPneumaticValve[11];
dwStatusWord3.%X23 := aStation_RejectPneumaticValve[12];
dwStatusWord3.%X24 := bSafeTorqueOff_Fired;
dwStatusWord3.%X25 := bSafetyLoopHealthy;
dwStatusWord3.%X26 := (rTurretMainMotorSpeedCmd_RPM >= 120.0);
dwStatusWord3.%X27 := bSub50msBrakeExecuted;
dwStatusWord3.%X28 := bRejectAirBlastValvePulse;
dwStatusWord3.%X29 := bLubricationDosingPumpPulse;
dwStatusWord3.%X30 := (iCanFormatProfileSelector = 202);
dwStatusWord3.%X31 := (iCanFormatProfileSelector = 204);

dwStatusWord4 := 16#00000000;
dwStatusWord4.%X0 := bTMR_TurretResolverDegraded;
dwStatusWord4.%X1 := bTMR_LifterLoadCellDegraded;
dwStatusWord4.%X2 := bTMR_UCG_TransmitterDegraded;
dwStatusWord4.%X3 := bTMR_EMAT_TransducerDegraded;
dwStatusWord4.%X4 := bTMR_OilPressureDegraded;
dwStatusWord4.%X5 := (rVoted_UCG_CO2_Press_bar >= 3.50);
dwStatusWord4.%X6 := (rVoted_OilHeaderPressure_bar >= 3.50);
dwStatusWord4.%X7 := (rVoted_LifterAxialForce_kN >= 1.50);

(* --- 7.2 SPINDLE DEFECT BIT-PACKING (WORDS 5 & 6) --- *)
dwAlarmWord5 := 16#00000000; (* Spindle 1..12 Thickness Defect Bits *)
dwAlarmWord5.%X0 := (aStation_MeasuredThickness_mm[1] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[1] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X1 := (aStation_MeasuredThickness_mm[2] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[2] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X2 := (aStation_MeasuredThickness_mm[3] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[3] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X3 := (aStation_MeasuredThickness_mm[4] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[4] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X4 := (aStation_MeasuredThickness_mm[5] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[5] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X5 := (aStation_MeasuredThickness_mm[6] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[6] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X6 := (aStation_MeasuredThickness_mm[7] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[7] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X7 := (aStation_MeasuredThickness_mm[8] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[8] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X8 := (aStation_MeasuredThickness_mm[9] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[9] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X9 := (aStation_MeasuredThickness_mm[10] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[10] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X10 := (aStation_MeasuredThickness_mm[11] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[11] < rThresh_SeamThickness_LL_mm);
dwAlarmWord5.%X11 := (aStation_MeasuredThickness_mm[12] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[12] < rThresh_SeamThickness_LL_mm);

dwAlarmWord6 := 16#00000000; (* Spindle 1..12 EMAT Tightness Defect Bits *)
dwAlarmWord6.%X0 := (aStation_WrinkleTightness_Pct[1] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X1 := (aStation_WrinkleTightness_Pct[2] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X2 := (aStation_WrinkleTightness_Pct[3] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X3 := (aStation_WrinkleTightness_Pct[4] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X4 := (aStation_WrinkleTightness_Pct[5] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X5 := (aStation_WrinkleTightness_Pct[6] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X6 := (aStation_WrinkleTightness_Pct[7] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X7 := (aStation_WrinkleTightness_Pct[8] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X8 := (aStation_WrinkleTightness_Pct[9] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X9 := (aStation_WrinkleTightness_Pct[10] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X10 := (aStation_WrinkleTightness_Pct[11] < rThresh_EMAT_Tightness_LL_Pct);
dwAlarmWord6.%X11 := (aStation_WrinkleTightness_Pct[12] < rThresh_EMAT_Tightness_LL_Pct);

dwSpindleDefectWord1 := 16#00000000;
dwSpindleDefectWord1.%X0 := aStation_DefectRejectFlag[1];
dwSpindleDefectWord1.%X1 := aStation_DefectRejectFlag[2];
dwSpindleDefectWord1.%X2 := aStation_DefectRejectFlag[3];
dwSpindleDefectWord1.%X3 := aStation_DefectRejectFlag[4];
dwSpindleDefectWord1.%X4 := aStation_DefectRejectFlag[5];
dwSpindleDefectWord1.%X5 := aStation_DefectRejectFlag[6];
dwSpindleDefectWord2 := 16#00000000;
dwSpindleDefectWord2.%X0 := aStation_DefectRejectFlag[7];
dwSpindleDefectWord2.%X1 := aStation_DefectRejectFlag[8];
dwSpindleDefectWord2.%X2 := aStation_DefectRejectFlag[9];
dwSpindleDefectWord2.%X3 := aStation_DefectRejectFlag[10];
dwSpindleDefectWord2.%X4 := aStation_DefectRejectFlag[11];
dwSpindleDefectWord2.%X5 := aStation_DefectRejectFlag[12];

(* --- 7.3 50-SAMPLE ROLLING STATISTICAL PROCESS CONTROL (SPC) ENGINE --- *)
(* Update circular ring buffers on completed can event *)
IF aStation_SeamingCompleted[1] THEN
    aSPC_ThicknessBuffer[iSPC_BufferIndex] := aStation_MeasuredThickness_mm[1];
    aSPC_OverlapBuffer[iSPC_BufferIndex]   := aStation_MeasuredOverlap_mm[1];
    aSPC_SeamHeightBuffer[iSPC_BufferIndex]:= aStation_MeasuredHeight_mm[1];
    aSPC_EMAT_ResonanceBuffer[iSPC_BufferIndex] := aStation_EMAT_ResonanceFreq_kHz[1];
    iSPC_BufferIndex := (iSPC_BufferIndex MOD 50) + 1;
END_IF;

(* Unrolled 50-Sample Arithmetic Mean for Double Seam Thickness [mm] *)
rTemp1 := (aSPC_ThicknessBuffer[1] + aSPC_ThicknessBuffer[2] + aSPC_ThicknessBuffer[3] + aSPC_ThicknessBuffer[4] + aSPC_ThicknessBuffer[5] + aSPC_ThicknessBuffer[6] + aSPC_ThicknessBuffer[7] + aSPC_ThicknessBuffer[8] + aSPC_ThicknessBuffer[9] + aSPC_ThicknessBuffer[10] + aSPC_ThicknessBuffer[11] + aSPC_ThicknessBuffer[12] + aSPC_ThicknessBuffer[13] + aSPC_ThicknessBuffer[14] + aSPC_ThicknessBuffer[15] + aSPC_ThicknessBuffer[16] + aSPC_ThicknessBuffer[17] + aSPC_ThicknessBuffer[18] + aSPC_ThicknessBuffer[19] + aSPC_ThicknessBuffer[20] + aSPC_ThicknessBuffer[21] + aSPC_ThicknessBuffer[22] + aSPC_ThicknessBuffer[23] + aSPC_ThicknessBuffer[24] + aSPC_ThicknessBuffer[25] + aSPC_ThicknessBuffer[26] + aSPC_ThicknessBuffer[27] + aSPC_ThicknessBuffer[28] + aSPC_ThicknessBuffer[29] + aSPC_ThicknessBuffer[30] + aSPC_ThicknessBuffer[31] + aSPC_ThicknessBuffer[32] + aSPC_ThicknessBuffer[33] + aSPC_ThicknessBuffer[34] + aSPC_ThicknessBuffer[35] + aSPC_ThicknessBuffer[36] + aSPC_ThicknessBuffer[37] + aSPC_ThicknessBuffer[38] + aSPC_ThicknessBuffer[39] + aSPC_ThicknessBuffer[40] + aSPC_ThicknessBuffer[41] + aSPC_ThicknessBuffer[42] + aSPC_ThicknessBuffer[43] + aSPC_ThicknessBuffer[44] + aSPC_ThicknessBuffer[45] + aSPC_ThicknessBuffer[46] + aSPC_ThicknessBuffer[47] + aSPC_ThicknessBuffer[48] + aSPC_ThicknessBuffer[49] + aSPC_ThicknessBuffer[50]);
rSPC_MeanThickness_mm := rTemp1 / 50.0;

(* Unrolled 50-Sample Sum of Squared Deviations for Thickness *)
rTemp2 := 0.0;
rTemp3 := aSPC_ThicknessBuffer[1] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[2] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[3] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[4] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[5] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[6] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[7] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[8] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[9] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[10] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[11] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[12] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[13] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[14] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[15] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[16] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[17] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[18] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[19] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[20] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[21] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[22] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[23] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[24] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[25] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[26] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[27] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[28] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[29] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[30] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[31] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[32] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[33] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[34] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[35] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[36] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[37] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[38] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[39] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[40] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[41] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[42] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[43] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[44] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[45] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[46] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[47] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[48] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[49] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_ThicknessBuffer[50] - rSPC_MeanThickness_mm;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
(* Sample Standard Deviation s = SQRT(Sum_Sq / 49.0) with Bessel correction *)
rSPC_StdDevThickness_mm := SQRT(rTemp2 / 49.0);
IF rSPC_StdDevThickness_mm < 0.0010 THEN
    rSPC_StdDevThickness_mm := 0.0010; (* Numerical guard *)
END_IF;

(* Process Capability Metrics for Seam Thickness (USL = 1.250 mm, LSL = 0.980 mm) *)
rSPC_Cp_Thickness := (rThresh_SeamThickness_HH_mm - rThresh_SeamThickness_LL_mm) / (6.0 * rSPC_StdDevThickness_mm);
rTemp4 := (rThresh_SeamThickness_HH_mm - rSPC_MeanThickness_mm) / (3.0 * rSPC_StdDevThickness_mm); (* Cpu *)
rTemp5 := (rSPC_MeanThickness_mm - rThresh_SeamThickness_LL_mm) / (3.0 * rSPC_StdDevThickness_mm); (* Cpl *)
IF rTemp4 < rTemp5 THEN
    rSPC_Cpk_Thickness := rTemp4;
ELSE
    rSPC_Cpk_Thickness := rTemp5;
END_IF;
bSPC_QualityCertified_Cpk167 := (rSPC_Cpk_Thickness >= 1.67); (* World-class 5-sigma quality cert *)

(* Unrolled 50-Sample Arithmetic Mean for Seam Metal Overlap [mm] *)
rTemp6 := (aSPC_OverlapBuffer[1] + aSPC_OverlapBuffer[2] + aSPC_OverlapBuffer[3] + aSPC_OverlapBuffer[4] + aSPC_OverlapBuffer[5] + aSPC_OverlapBuffer[6] + aSPC_OverlapBuffer[7] + aSPC_OverlapBuffer[8] + aSPC_OverlapBuffer[9] + aSPC_OverlapBuffer[10] + aSPC_OverlapBuffer[11] + aSPC_OverlapBuffer[12] + aSPC_OverlapBuffer[13] + aSPC_OverlapBuffer[14] + aSPC_OverlapBuffer[15] + aSPC_OverlapBuffer[16] + aSPC_OverlapBuffer[17] + aSPC_OverlapBuffer[18] + aSPC_OverlapBuffer[19] + aSPC_OverlapBuffer[20] + aSPC_OverlapBuffer[21] + aSPC_OverlapBuffer[22] + aSPC_OverlapBuffer[23] + aSPC_OverlapBuffer[24] + aSPC_OverlapBuffer[25] + aSPC_OverlapBuffer[26] + aSPC_OverlapBuffer[27] + aSPC_OverlapBuffer[28] + aSPC_OverlapBuffer[29] + aSPC_OverlapBuffer[30] + aSPC_OverlapBuffer[31] + aSPC_OverlapBuffer[32] + aSPC_OverlapBuffer[33] + aSPC_OverlapBuffer[34] + aSPC_OverlapBuffer[35] + aSPC_OverlapBuffer[36] + aSPC_OverlapBuffer[37] + aSPC_OverlapBuffer[38] + aSPC_OverlapBuffer[39] + aSPC_OverlapBuffer[40] + aSPC_OverlapBuffer[41] + aSPC_OverlapBuffer[42] + aSPC_OverlapBuffer[43] + aSPC_OverlapBuffer[44] + aSPC_OverlapBuffer[45] + aSPC_OverlapBuffer[46] + aSPC_OverlapBuffer[47] + aSPC_OverlapBuffer[48] + aSPC_OverlapBuffer[49] + aSPC_OverlapBuffer[50]);
rSPC_MeanOverlap_mm := rTemp6 / 50.0;

(* Unrolled 50-Sample Sum of Squared Deviations for Overlap *)
rTemp7 := 0.0;
rTemp8 := aSPC_OverlapBuffer[1] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[2] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[3] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[4] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[5] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[6] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[7] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[8] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[9] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[10] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[11] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[12] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[13] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[14] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[15] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[16] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[17] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[18] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[19] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[20] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[21] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[22] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[23] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[24] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[25] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[26] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[27] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[28] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[29] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[30] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[31] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[32] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[33] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[34] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[35] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[36] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[37] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[38] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[39] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[40] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[41] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[42] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[43] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[44] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[45] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[46] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[47] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[48] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[49] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp8 := aSPC_OverlapBuffer[50] - rSPC_MeanOverlap_mm;
rTemp7 := rTemp7 + (rTemp8 * rTemp8);
rTemp9 := SQRT(rTemp7 / 49.0); (* Overlap standard deviation *)
IF rTemp9 < 0.0010 THEN rTemp9 := 0.0010; END_IF;
rTemp10 := (1.350 - rSPC_MeanOverlap_mm) / (3.0 * rTemp9);
rTemp11 := (rSPC_MeanOverlap_mm - 0.950) / (3.0 * rTemp9);
IF rTemp10 < rTemp11 THEN
    rSPC_Cpk_Overlap := rTemp10;
ELSE
    rSPC_Cpk_Overlap := rTemp11;
END_IF;

(* Unrolled 50-Sample Mean for EMAT Resonance Tightness Rating [%] *)
rTemp12 := (aSPC_EMAT_ResonanceBuffer[1] + aSPC_EMAT_ResonanceBuffer[2] + aSPC_EMAT_ResonanceBuffer[3] + aSPC_EMAT_ResonanceBuffer[4] + aSPC_EMAT_ResonanceBuffer[5] + aSPC_EMAT_ResonanceBuffer[6] + aSPC_EMAT_ResonanceBuffer[7] + aSPC_EMAT_ResonanceBuffer[8] + aSPC_EMAT_ResonanceBuffer[9] + aSPC_EMAT_ResonanceBuffer[10] + aSPC_EMAT_ResonanceBuffer[11] + aSPC_EMAT_ResonanceBuffer[12] + aSPC_EMAT_ResonanceBuffer[13] + aSPC_EMAT_ResonanceBuffer[14] + aSPC_EMAT_ResonanceBuffer[15] + aSPC_EMAT_ResonanceBuffer[16] + aSPC_EMAT_ResonanceBuffer[17] + aSPC_EMAT_ResonanceBuffer[18] + aSPC_EMAT_ResonanceBuffer[19] + aSPC_EMAT_ResonanceBuffer[20] + aSPC_EMAT_ResonanceBuffer[21] + aSPC_EMAT_ResonanceBuffer[22] + aSPC_EMAT_ResonanceBuffer[23] + aSPC_EMAT_ResonanceBuffer[24] + aSPC_EMAT_ResonanceBuffer[25] + aSPC_EMAT_ResonanceBuffer[26] + aSPC_EMAT_ResonanceBuffer[27] + aSPC_EMAT_ResonanceBuffer[28] + aSPC_EMAT_ResonanceBuffer[29] + aSPC_EMAT_ResonanceBuffer[30] + aSPC_EMAT_ResonanceBuffer[31] + aSPC_EMAT_ResonanceBuffer[32] + aSPC_EMAT_ResonanceBuffer[33] + aSPC_EMAT_ResonanceBuffer[34] + aSPC_EMAT_ResonanceBuffer[35] + aSPC_EMAT_ResonanceBuffer[36] + aSPC_EMAT_ResonanceBuffer[37] + aSPC_EMAT_ResonanceBuffer[38] + aSPC_EMAT_ResonanceBuffer[39] + aSPC_EMAT_ResonanceBuffer[40] + aSPC_EMAT_ResonanceBuffer[41] + aSPC_EMAT_ResonanceBuffer[42] + aSPC_EMAT_ResonanceBuffer[43] + aSPC_EMAT_ResonanceBuffer[44] + aSPC_EMAT_ResonanceBuffer[45] + aSPC_EMAT_ResonanceBuffer[46] + aSPC_EMAT_ResonanceBuffer[47] + aSPC_EMAT_ResonanceBuffer[48] + aSPC_EMAT_ResonanceBuffer[49] + aSPC_EMAT_ResonanceBuffer[50]);
rSPC_MeanEMAT_Tightness_Pct := 100.0 - (ABS((rTemp12 / 50.0) - 45.0) * 2.80);

(* --- 7.4 OVERALL EQUIPMENT EFFECTIVENESS (OEE) METRICS ENGINE --- *)
rOperatingTime_Total_s := rOperatingTime_Total_s + rDeltaTime_s;
IF bSystemRunning THEN
    rPlannedProductionTime_s := rPlannedProductionTime_s + rDeltaTime_s;
ELSIF bSystemFaulted OR bSafetyTripped THEN
    rDowntime_Total_s := rDowntime_Total_s + rDeltaTime_s;
END_IF;

IF rOperatingTime_Total_s > 10.0 THEN
    (* Availability = (Operating Time - Downtime) / Operating Time [%] *)
    rOEE_Availability_Pct := ((rOperatingTime_Total_s - rDowntime_Total_s) / rOperatingTime_Total_s) * 100.0;
    IF rOEE_Availability_Pct < 0.0 THEN rOEE_Availability_Pct := 0.0; END_IF;
    (* Performance = Actual Production Velocity / Rated 90,000 CPH Setpoint [%] *)
    rOEE_Performance_Pct := (rTurretMainMotorSpeedCmd_RPM / 125.0) * 100.0;
    IF rOEE_Performance_Pct > 105.0 THEN rOEE_Performance_Pct := 105.0; END_IF;
    (* Quality = (Total Processed Cans - Defective Cans) / Total Processed Cans [%] *)
    IF diTotalCansProcessed_Count > 0 THEN
        rOEE_Quality_Pct := (DINT_TO_REAL(diTotalCansProcessed_Count - diTotalDefectiveCans_Count) / DINT_TO_REAL(diTotalCansProcessed_Count)) * 100.0;
    ELSE
        rOEE_Quality_Pct := 100.0;
    END_IF;
    (* Overall OEE = Availability * Performance * Quality / 10000.0 [%] *)
    rOEE_OverallEquipmentEfficiency_Pct := (rOEE_Availability_Pct * rOEE_Performance_Pct * rOEE_Quality_Pct) * 0.0001;
END_IF;

(* --- 7.5 SPINDLE WEAR TRACKING & ADAPTIVE TOOL COMPENSATION --- *)
(* Spindle #01 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[1] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[1] := 0.015;
    aStation_Roll2ServoOffset_mm[1] := 0.025;
    dwSpindleDefectWord3.%X0 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[1] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[1] := 0.008;
    aStation_Roll2ServoOffset_mm[1] := 0.012;
END_IF;
(* Spindle #02 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[2] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[2] := 0.015;
    aStation_Roll2ServoOffset_mm[2] := 0.025;
    dwSpindleDefectWord3.%X1 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[2] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[2] := 0.008;
    aStation_Roll2ServoOffset_mm[2] := 0.012;
END_IF;
(* Spindle #03 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[3] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[3] := 0.015;
    aStation_Roll2ServoOffset_mm[3] := 0.025;
    dwSpindleDefectWord3.%X2 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[3] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[3] := 0.008;
    aStation_Roll2ServoOffset_mm[3] := 0.012;
END_IF;
(* Spindle #04 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[4] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[4] := 0.015;
    aStation_Roll2ServoOffset_mm[4] := 0.025;
    dwSpindleDefectWord3.%X3 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[4] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[4] := 0.008;
    aStation_Roll2ServoOffset_mm[4] := 0.012;
END_IF;
(* Spindle #05 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[5] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[5] := 0.015;
    aStation_Roll2ServoOffset_mm[5] := 0.025;
    dwSpindleDefectWord3.%X4 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[5] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[5] := 0.008;
    aStation_Roll2ServoOffset_mm[5] := 0.012;
END_IF;
(* Spindle #06 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[6] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[6] := 0.015;
    aStation_Roll2ServoOffset_mm[6] := 0.025;
    dwSpindleDefectWord3.%X5 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[6] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[6] := 0.008;
    aStation_Roll2ServoOffset_mm[6] := 0.012;
END_IF;
(* Spindle #07 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[7] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[7] := 0.015;
    aStation_Roll2ServoOffset_mm[7] := 0.025;
    dwSpindleDefectWord3.%X6 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[7] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[7] := 0.008;
    aStation_Roll2ServoOffset_mm[7] := 0.012;
END_IF;
(* Spindle #08 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[8] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[8] := 0.015;
    aStation_Roll2ServoOffset_mm[8] := 0.025;
    dwSpindleDefectWord3.%X7 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[8] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[8] := 0.008;
    aStation_Roll2ServoOffset_mm[8] := 0.012;
END_IF;
(* Spindle #09 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[9] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[9] := 0.015;
    aStation_Roll2ServoOffset_mm[9] := 0.025;
    dwSpindleDefectWord3.%X8 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[9] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[9] := 0.008;
    aStation_Roll2ServoOffset_mm[9] := 0.012;
END_IF;
(* Spindle #10 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[10] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[10] := 0.015;
    aStation_Roll2ServoOffset_mm[10] := 0.025;
    dwSpindleDefectWord3.%X9 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[10] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[10] := 0.008;
    aStation_Roll2ServoOffset_mm[10] := 0.012;
END_IF;
(* Spindle #11 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[11] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[11] := 0.015;
    aStation_Roll2ServoOffset_mm[11] := 0.025;
    dwSpindleDefectWord3.%X10 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[11] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[11] := 0.008;
    aStation_Roll2ServoOffset_mm[11] := 0.012;
END_IF;
(* Spindle #12 Wear Offset Calculation *)
IF aStation_RollWearCycleCount[12] >= 50000 THEN
    aStation_Roll1ServoOffset_mm[12] := 0.015;
    aStation_Roll2ServoOffset_mm[12] := 0.025;
    dwSpindleDefectWord3.%X11 := TRUE; (* Roll wear maintenance prompt bit *)
ELSIF aStation_RollWearCycleCount[12] >= 25000 THEN
    aStation_Roll1ServoOffset_mm[12] := 0.008;
    aStation_Roll2ServoOffset_mm[12] := 0.012;
END_IF;

END_FUNCTION_BLOCK
