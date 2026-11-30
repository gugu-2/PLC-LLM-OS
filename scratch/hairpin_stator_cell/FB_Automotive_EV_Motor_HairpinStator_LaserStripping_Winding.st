FUNCTION_BLOCK FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding
(* ============================================================================ *)
(* FUNCTION BLOCK : FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding  *)
(* DOMAIN         : Automotive & Commercial Vehicles (EV Traction Motor Stator) *)
(* TARGET ASSET   : High-Speed Automotive EV Traction Motor Hairpin Stator      *)
(*                  Automated Assembly Cell (Multi-Axis Fiber Laser Wire Enamel *)
(*                  Stripping of Flat Copper Conductors, Precision CNC Hairpin  *)
(*                  3D Bending & Insertion into 48/72-Slot Laminated Core,      *)
(*                  Dual-Directional Crown Twist Ring Hydraulic/Servo Expansion,*)
(*                  3D Vision Laser Profilometry End-Winding Quality Inspection,*)
(*                  CNC High-Energy Fiber Laser Busbar Welding with             *)
(*                  Galvanometer Beam Shaping, and Cat 4 PL e Safety Interlocks)*)
(* STANDARDS      : IEC 61131-3 Ed.3, ISA-TR88 PackML, ANSI/ISA-18.2,           *)
(*                  ISO 13849-1 Cat 4 PL e, IEC 61508 SIL 3, ANSI Z136.1 Laser  *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Master Cycle, Command & Supervisory Interface --- *)
    xCmdStart                   : BOOL;     (* PackML Start production cycle command [-] *)
    xCmdStop                    : BOOL;     (* PackML Controlled Stop command [-] *)
    xCmdHold                    : BOOL;     (* PackML Hold production cycle command [-] *)
    xCmdUnhold                  : BOOL;     (* PackML Unhold / Resume command [-] *)
    xCmdSuspend                 : BOOL;     (* PackML Suspend (upstream/downstream starvation) [-] *)
    xCmdUnsuspend               : BOOL;     (* PackML Unsuspend command [-] *)
    xCmdReset                   : BOOL;     (* PackML Reset from Complete/Stopped [-] *)
    xCmdAbort                   : BOOL;     (* PackML Emergency Abort command [-] *)
    xCmdClear                   : BOOL;     (* PackML Clear faulted Aborted state [-] *)
    xCmdManualMode              : BOOL;     (* Manual / Maintenance Jog override enable [-] *)
    xCmdAlarmAckAll             : BOOL;     (* ISA-18.2 Operator Global Alarm Acknowledge [-] *)
    xCmdSafetyReset             : BOOL;     (* ISO 13849-1 Cat 4 PL e Dual-Channel Safety Reset rising edge [-] *)
    rScanTime_s                 : REAL := 0.002; (* Deterministic PLC cyclic task period [s] *)
    diStatorPartSerialID        : DINT;     (* Incoming 800V EV Stator core RFID serial number [-] *)
    iRecipeID                   : INT := 1; (* Stator hairpin recipe index (1=48Slot_8Layer, 2=72Slot_6Layer) [-] *)
    xStatorCorePresent          : BOOL;     (* Part-in-nest inductive + optical presence interlock [-] *)
    xSlotLinerVerified          : BOOL;     (* Nomex/PEEK 48-slot insulation paper liner optical check [-] *)

    (* --- Manual Override Setpoints (Bumpless MPC Tracking) --- *)
    rManFeedTorque_Nm           : REAL;     (* Manual wire feeder servo torque setpoint [Nm] *)
    rManMandrelOverbend_deg     : REAL;     (* Manual 3D crowning mandrel overbend setpoint [deg] *)
    rManCO2LaserPower_W         : REAL;     (* Manual CO2 ablation laser power command [W] *)
    rManFiberLaserPower_W       : REAL;     (* Manual pulsed fiber laser clean power command [W] *)
    rManPressVel_mms            : REAL;     (* Manual 80 kN insertion press ram velocity [mm/s] *)
    rManAssistGasValve_pct      : REAL;     (* Manual N2/CDA cross-jet proportional valve [%] *)

    (* --- Process Targets & Configurable Recipe Setpoints --- *)
    rTargetWireTension_N        : REAL := 145.0; (* Target copper wire straightening tension [N] *)
    rTargetCrownAngle_deg       : REAL := 32.50; (* Target 3D hairpin crown bend angle [deg] *)
    rTargetCrownHeight_mm       : REAL := 18.40; (* Target axial hairpin crown height [mm] *)
    rTargetStripLength_mm       : REAL := 14.50; (* Target laser-stripped pin tip copper length [mm] *)
    rTargetAblationDepth_um     : REAL := 88.0;  (* Target enamel ablation + micro-polish depth [um] *)
    rTargetAblationTemp_degC    : REAL := 315.0; (* Target copper-enamel ablation zone temperature [deg C] *)
    rTargetExtractFlow_m3h      : REAL := 850.0; (* Target laser fume extraction airflow [m3/h] *)
    rTargetPressTargetPos_mm    : REAL := 142.0; (* Target dual-stage insertion full stroke position [mm] *)
    rTargetInsertForceMax_kN    : REAL := 72.0;  (* Nominal full-seating axial insertion force [kN] *)
    rTargetCoplanarityTol_um    : REAL := 35.0;  (* Maximum allowable pin-tip Z coplanarity error [um] *)
    rTargetTwistAngle_deg       : REAL := 28.40; (* Target dual-directional crown twist angle [deg] *)
    rTargetWeldPower_W          : REAL := 3200.0;(* Target CNC fiber laser busbar welding power [W] *)

    (* --- 2oo3 TMR Triad 1: 80 kN Dual-Stage Axial Insertion Press Load Cells [kN] --- *)
    rPressForce_ChA_kN          : REAL;     (* Insertion press strain-gauge load cell Ch A [kN] *)
    rPressForce_ChB_kN          : REAL;     (* Insertion press strain-gauge load cell Ch B [kN] *)
    rPressForce_ChC_kN          : REAL;     (* Insertion press strain-gauge load cell Ch C [kN] *)
    xPressForce_ChA_Fault       : BOOL;     (* Load cell Ch A hardware wire-break / bridge fault [-] *)
    xPressForce_ChB_Fault       : BOOL;     (* Load cell Ch B hardware wire-break / bridge fault [-] *)
    xPressForce_ChC_Fault       : BOOL;     (* Load cell Ch C hardware wire-break / bridge fault [-] *)

    (* --- 2oo3 TMR Triad 2: Dual-Head Laser Power & Photodiode Emission Monitors [W] --- *)
    rLaserPower_ChA_W           : REAL;     (* Thermal thermopile power meter Ch A [W] *)
    rLaserPower_ChB_W           : REAL;     (* InGaAs/HgCdTe fast photodiode power Ch B [W] *)
    rLaserPower_ChC_W           : REAL;     (* Beam-splitter pyroelectric sensor Ch C [W] *)
    xLaserPower_ChA_Fault       : BOOL;     (* Laser sensor Ch A hardware fault [-] *)
    xLaserPower_ChB_Fault       : BOOL;     (* Laser sensor Ch B hardware fault [-] *)
    xLaserPower_ChC_Fault       : BOOL;     (* Laser sensor Ch C hardware fault [-] *)

    (* --- 2oo3 TMR Triad 3: Blue-Laser Triangulation Pin-Tip Z-Height Profilers [um] --- *)
    rPinTipZ_ChA_um             : REAL;     (* 405nm triangulation profiler Ch A pin-tip Z offset [um] *)
    rPinTipZ_ChB_um             : REAL;     (* 405nm triangulation profiler Ch B pin-tip Z offset [um] *)
    rPinTipZ_ChC_um             : REAL;     (* Confocal chromatic optical sensor Ch C Z offset [um] *)
    xPinTipZ_ChA_Fault          : BOOL;     (* Profiler Ch A optical dropout / fault [-] *)
    xPinTipZ_ChB_Fault          : BOOL;     (* Profiler Ch B optical dropout / fault [-] *)
    xPinTipZ_ChC_Fault          : BOOL;     (* Confocal sensor Ch C fault [-] *)

    (* --- 2oo3 TMR Triad 4: Cross-Jet N2/CDA Assist Gas Supply Pressure [bar] --- *)
    rAssistPress_ChA_bar        : REAL;     (* Cross-jet nozzle supply pressure transmitter Ch A [bar] *)
    rAssistPress_ChB_bar        : REAL;     (* Cross-jet nozzle supply pressure transmitter Ch B [bar] *)
    rAssistPress_ChC_bar        : REAL;     (* Cross-jet nozzle supply pressure transmitter Ch C [bar] *)
    xAssistPress_ChA_Fault      : BOOL;     (* Pressure transmitter Ch A 4-20mA NAMUR fault [-] *)
    xAssistPress_ChB_Fault      : BOOL;     (* Pressure transmitter Ch B 4-20mA NAMUR fault [-] *)
    xAssistPress_ChC_Fault      : BOOL;     (* Pressure transmitter Ch C 4-20mA NAMUR fault [-] *)

    (* --- 2oo3 TMR Triad 5: 3D Crowning Bending Mandrel Rotary Position [deg] --- *)
    rMandrelPos_ChA_deg         : REAL;     (* Bending mandrel EnDat 2.2 absolute encoder Ch A [deg] *)
    rMandrelPos_ChB_deg         : REAL;     (* Bending mandrel secondary resolver Ch B [deg] *)
    rMandrelPos_ChC_deg         : REAL;     (* Bending mandrel magnetic ring scale Ch C [deg] *)
    xMandrelPos_ChA_Fault       : BOOL;     (* Encoder Ch A CRC/communication fault [-] *)
    xMandrelPos_ChB_Fault       : BOOL;     (* Resolver Ch B excitation fault [-] *)
    xMandrelPos_ChC_Fault       : BOOL;     (* Ring scale Ch C signal amplitude fault [-] *)

    (* --- 2oo3 TMR Triad 6: Laser Head & Galvo Cooling Loop Temperature [deg C] --- *)
    rLaserTemp_ChA_degC         : REAL;     (* CO2/Fiber laser optical head RTD Pt100 Ch A [deg C] *)
    rLaserTemp_ChB_degC         : REAL;     (* Galvo scan mirror block RTD Pt100 Ch B [deg C] *)
    rLaserTemp_ChC_degC         : REAL;     (* Pyrometer optics return coolant RTD Ch C [deg C] *)
    xLaserTemp_ChA_Fault        : BOOL;     (* RTD Ch A open/short circuit fault [-] *)
    xLaserTemp_ChB_Fault        : BOOL;     (* RTD Ch B open/short circuit fault [-] *)
    xLaserTemp_ChC_Fault        : BOOL;     (* RTD Ch C open/short circuit fault [-] *)

    (* --- Direct Process Sensors & Sub-Module Feedback --- *)
    rWireTensionMeas_N          : REAL;     (* Straightener dancer load-cell tension [N] *)
    rWireFeedPos_mm             : REAL;     (* Linear hairpin feed encoder position [mm] *)
    rWireTemp_degC              : REAL;     (* Incoming enameled copper wire IR temperature [deg C] *)
    rCrownHeightMeas_mm         : REAL;     (* Laser profile crown height measurement [mm] *)
    rFiberLaserPowerMeas_W      : REAL;     (* Pulsed fiber laser actual average power [W] *)
    rAblationCycleTimeMeas_ms   : REAL;     (* Measured dual-head ablation cycle time per pin [ms] *)
    rPlasmaEmission_V           : REAL;     (* Optical plasma spectrometer Cu-line intensity [V] *)
    rCuResidueIndex_pct         : REAL;     (* UV fluorescence residual enamel index [%] *)
    rStripLengthMeas_mm         : REAL;     (* Vision measured stripped copper leg length [mm] *)
    rPinGapMeas_um              : REAL;     (* Weld seam tangential pin-to-pin air gap [um] *)
    rFumeDiffPress_Pa           : REAL;     (* HEPA/Carbon fume extractor differential pressure [Pa] *)
    rExtractFlowMeas_m3h        : REAL;     (* Venturi mass airflow rate in laser hood [m3/h] *)
    rCoolantFlow_lmin           : REAL;     (* Deionized chiller coolant flow to laser heads [l/min] *)
    rPressRamPosMeas_mm         : REAL;     (* 80 kN insertion press linear glass-scale position [mm] *)
    rPressRamVelMeas_mms        : REAL;     (* 80 kN insertion press ram actual velocity [mm/s] *)
    rBasketIndexErr_um          : REAL;     (* 48-slot rotary stator basket angular runout error [um] *)
    rEnclosureHumidity_pct      : REAL;     (* Laser optics dry-air purge relative humidity [%] *)
    rGalvoMirrorTemp_degC       : REAL;     (* High-speed 2D galvo actuator housing temperature [deg C] *)
    rServoDCBus_V               : REAL;     (* Common regenerative servo DC bus voltage [V] *)
    rActualCycleTime_s          : REAL;     (* Total stator production cycle tact time [s] *)
    rLaserScanVel_mms           : REAL;     (* Galvo scan mirror beam spot velocity [mm/s] *)
    rFiberPulseFreq_kHz         : REAL;     (* Pulsed fiber laser Q-switch repetition frequency [kHz] *)
    rTwistRingInnerAngle_deg    : REAL;     (* Dual-directional crown twist ring inner servo CW angle [deg] *)
    rTwistRingOuterAngle_deg    : REAL;     (* Dual-directional crown twist ring outer servo CCW angle [deg] *)
    rTwistHydraulicPress_bar    : REAL;     (* Crown twist ring hydraulic expansion collet clamp pressure [bar] *)
    rLaserWeldPowerMeas_W       : REAL;     (* CNC high-energy fiber laser busbar welding power monitor [W] *)
    rLaserWeldWobbleAmp_mm      : REAL;     (* Galvanometer beam shaping wobble amplitude [mm] *)
    rLaserWeldWobbleFreq_Hz     : REAL;     (* Galvanometer beam shaping wobble frequency [Hz] *)
    rWeldSeamDepth_um           : REAL;     (* 3D vision profilometry post-weld joint penetration depth [um] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Hardware Inputs --- *)
    xEStop_ChA                  : BOOL;     (* Emergency Stop dual-channel safety loop Ch A (NC) [-] *)
    xEStop_ChB                  : BOOL;     (* Emergency Stop dual-channel safety loop Ch B (NC) [-] *)
    xLaserDoor_ChA              : BOOL;     (* Class 4 laser enclosure guard door RFID switch Ch A [-] *)
    xLaserDoor_ChB              : BOOL;     (* Class 4 laser enclosure guard door RFID switch Ch B [-] *)
    xLaserShutterClosed_ChA     : BOOL;     (* Dual-beam mechanical shutter closed feedback Ch A [-] *)
    xLaserShutterClosed_ChB     : BOOL;     (* Dual-beam mechanical shutter closed feedback Ch B [-] *)
    xPressLightCurtain_ChA      : BOOL;     (* 80 kN press Type 4 AOPD light curtain OSSD Ch A [-] *)
    xPressLightCurtain_ChB      : BOOL;     (* 80 kN press Type 4 AOPD light curtain OSSD Ch B [-] *)
    xTwoHandControl_ChA         : BOOL;     (* Two-hand press operator console Ch A [-] *)
    xTwoHandControl_ChB         : BOOL;     (* Two-hand press operator console Ch B [-] *)
    xEDM_MainContactor          : BOOL;     (* External Device Monitoring (EDM) main safety contactor [-] *)
    xEDM_LaserInterlockRelay    : BOOL;     (* EDM laser safety interlock relay mirror contact [-] *)
    xDriveSTO_ActiveFeedback    : BOOL;     (* Servo drive Safe Torque Off (STO) confirmed active [-] *)
    xBasketLockPinEngaged       : BOOL;     (* Mechanical rotary basket lock pin engaged sensor [-] *)
    xZeroSpeedSafeMon           : BOOL;     (* Safe Operating Stop / Zero-Speed monitor SOS active [-] *)
END_VAR

VAR_OUTPUT
    (* --- PackML & Cell Operational State Outputs --- *)
    iPackMLState                : INT;      (* Current ISA-TR88 PackML state ID (0..17) [-] *)
    iExecSubStep                : INT;      (* Current Execute sub-sequence step (0..170) [-] *)
    xReadyForLoad               : BOOL;     (* Cell idle and ready for upstream gantry stator load [-] *)
    xCycleInProgress            : BOOL;     (* Active hairpin forming/stripping/insertion cycle [-] *)
    xStatorCompleteOK           : BOOL;     (* Stator passed all 48-slot/8-layer CTQ checks [-] *)
    xStatorRejectNOK            : BOOL;     (* Stator rejected due to ablation/insertion fault [-] *)
    iCurrentSlotIdx             : INT;      (* Active stator slot index under process (1..48) [-] *)
    iCurrentLayerIdx            : INT;      (* Active radial hairpin layer index (1..8) [-] *)

    (* --- Manipulated Actuator Commands (MPC + Slew-Limited) --- *)
    rCmdFeedTorque_Nm           : REAL;     (* Wire feeder servo torque setpoint [Nm] *)
    rCmdMandrelOverbend_deg     : REAL;     (* 3D crowning mandrel overbend angle command [deg] *)
    rCmdCO2LaserPower_W         : REAL;     (* CO2 laser ablation power command [W] *)
    rCmdFiberLaserPower_W       : REAL;     (* Fiber laser micro-polish power command [W] *)
    rCmdPressVel_mms            : REAL;     (* 80 kN insertion press velocity command [mm/s] *)
    rCmdAssistGasValve_pct      : REAL;     (* Cross-jet N2/CDA proportional valve opening [%] *)
    xCmdLaserShutterOpen        : BOOL;     (* Command to energize dual laser beam shutters [-] *)
    xCmdCO2FireEnable           : BOOL;     (* High-speed gate command for CO2 laser firing [-] *)
    xCmdFiberFireEnable         : BOOL;     (* High-speed gate command for Fiber laser firing [-] *)
    xCmdBasketColletClamp       : BOOL;     (* 48-slot basket collet pneumatic clamp valve [-] *)
    xCmdBasketIndexStep         : BOOL;     (* Rotary indexing drive trigger pulse [-] *)
    xCmdPressStage2HighForce    : BOOL;     (* Dual-stage press hydraulic/servo high-force engage [-] *)
    xCmdFumeExtractorRun        : BOOL;     (* Fume extractor VFD run command [-] *)
    rCmdTwistInnerAngle_deg     : REAL;     (* Command inner crown twist ring servo CW angle [deg] *)
    rCmdTwistOuterAngle_deg     : REAL;     (* Command outer crown twist ring servo CCW angle [deg] *)
    xCmdTwistHydraulicExpand    : BOOL;     (* Command crown twist hydraulic radial expansion collet [-] *)
    rCmdLaserWeldPower_W        : REAL;     (* CNC fiber laser busbar welding power command [W] *)
    xCmdLaserWeldFireEnable     : BOOL;     (* High-energy fiber laser busbar welding trigger [-] *)
    xCmdGalvoWobbleEnable       : BOOL;     (* Galvanometer beam shaping wobble oscillation enable [-] *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Actuator Outputs --- *)
    xSafeOut_MainPowerEnable    : BOOL;     (* Dual-channel safe enable to servo DC bus contactor [-] *)
    xSafeOut_LaserEnable        : BOOL;     (* Dual-channel Class 4 laser safety interlock output [-] *)
    xSafeOut_PressEnable        : BOOL;     (* Dual-channel 80 kN press safe motion enable [-] *)
    xSafetyFaultLatched         : BOOL;     (* Safety fault requires manual PL e reset [-] *)

    (* --- TMR Voted Process Values & Observer Diagnostics --- *)
    rVotedPressForce_kN         : REAL;     (* 2oo3 voted axial insertion press force [kN] *)
    rVotedLaserPower_W          : REAL;     (* 2oo3 voted CO2 laser optical power [W] *)
    rVotedPinTipZ_um            : REAL;     (* 2oo3 voted pin-tip Z coplanarity offset [um] *)
    rVotedAssistPress_bar       : REAL;     (* 2oo3 voted cross-jet assist gas pressure [bar] *)
    rVotedMandrelPos_deg        : REAL;     (* 2oo3 voted crowning mandrel angle [deg] *)
    rVotedLaserTemp_degC        : REAL;     (* 2oo3 voted laser head cooling temperature [deg C] *)
    rMPC_CostValue              : REAL;     (* Receding-horizon MPC quadratic cost J [-] *)
    rObserverResidualNorm       : REAL;     (* State-space innovation L2 residual norm [-] *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry & SPC KPIs --- *)
    dwStatusWord_1              : DWORD;    (* 32-bit cell PackML, actuator & cycle status register [-] *)
    dwStatusWord_2              : DWORD;    (* 32-bit TMR voting & observer health register [-] *)
    dwAlarmWord_1               : DWORD;    (* 32-bit ISA-18.2 Priority 1/2 process alarm register [-] *)
    dwAlarmWord_2               : DWORD;    (* 32-bit extended subsystem & tooling alarm register [-] *)
    dwSafetyDiagWord            : DWORD;    (* 32-bit ISO 13849-1 Cat 4 PL e diagnostic register [-] *)
    rSPC_Cpk_AblationTime       : REAL;     (* Rolling 50-stator Cpk: laser ablation time (<50 ms) [-] *)
    rSPC_Cpk_StripLength        : REAL;     (* Rolling 50-stator Cpk: stripped length [mm] [-] *)
    rSPC_Cpk_CrownHeight        : REAL;     (* Rolling 50-stator Cpk: 3D crown height [mm] [-] *)
    rSPC_Cpk_Coplanarity        : REAL;     (* Rolling 50-stator Cpk: pin Z coplanarity [um] [-] *)
    rSPC_Cpk_InsertForce        : REAL;     (* Rolling 50-stator Cpk: 80 kN peak insertion force [-] *)
    rSPC_Cpk_PinGap             : REAL;     (* Rolling 50-stator Cpk: weld-seam pin gap [um] [-] *)
    rOEE_Overall_pct            : REAL;     (* Computed cell OEE (Availability x Perf x Quality) [%] *)
    diTotalStatorsProduced      : DINT;     (* Cumulative stator cores completed [-] *)
END_VAR

VAR
    (* --- Initialization Flag & Timing --- *)
    xInitDone                   : BOOL := FALSE; (* First-scan matrix & parameter init flag [-] *)
    rTs                         : REAL := 0.002; (* Clamped task cycle delta time [s] *)
    iLoopI                      : INT;      (* General loop index I [-] *)
    iLoopJ                      : INT;      (* General loop index J [-] *)
    iLoopK                      : INT;      (* General loop index K [-] *)
    iSlotIdx                    : INT;      (* Stator slot loop index (1..48) [-] *)
    iLayerIdx                   : INT;      (* Hairpin radial layer index (1..8) [-] *)
    rTmpSum                     : REAL;     (* Scalar accumulation scratchpad [-] *)
    rTmpDiff                    : REAL;     (* Scalar difference scratchpad [-] *)

    (* --- 2oo3 TMR Voting Structures for 6 Sensor Triads --- *)
    (* Triad 1: Press Force [kN] *)
    rT1_DiffAB_kN               : REAL;     (* Pairwise |ChA - ChB| discrepancy [kN] *)
    rT1_DiffBC_kN               : REAL;     (* Pairwise |ChB - ChC| discrepancy [kN] *)
    rT1_DiffCA_kN               : REAL;     (* Pairwise |ChC - ChA| discrepancy [kN] *)
    rT1_DiscTimerA_s            : REAL;     (* Ch A discrepancy debounce timer [s] *)
    rT1_DiscTimerB_s            : REAL;     (* Ch B discrepancy debounce timer [s] *)
    rT1_DiscTimerC_s            : REAL;     (* Ch C discrepancy debounce timer [s] *)
    xT1_ChA_Valid               : BOOL;     (* Ch A valid after OOR + discrepancy check [-] *)
    xT1_ChB_Valid               : BOOL;     (* Ch B valid after OOR + discrepancy check [-] *)
    xT1_ChC_Valid               : BOOL;     (* Ch C valid after OOR + discrepancy check [-] *)
    iT1_VoteMode                : INT;      (* 3=2oo3, 2=2oo2, 1=1oo1, 0=TotalLoss [-] *)
    rT1_PrevVoted_kN            : REAL;     (* Previous scan voted value for bumpless slew [kN] *)
    rT1_RawTarget_kN            : REAL;     (* Unfiltered voted target before bumpless clamp [kN] *)

    (* Triad 2: Laser Power [W] *)
    rT2_DiffAB_W                : REAL;     (* Pairwise |ChA - ChB| discrepancy [W] *)
    rT2_DiffBC_W                : REAL;     (* Pairwise |ChB - ChC| discrepancy [W] *)
    rT2_DiffCA_W                : REAL;     (* Pairwise |ChC - ChA| discrepancy [W] *)
    rT2_DiscTimerA_s            : REAL;     (* Ch A discrepancy timer [s] *)
    rT2_DiscTimerB_s            : REAL;     (* Ch B discrepancy timer [s] *)
    rT2_DiscTimerC_s            : REAL;     (* Ch C discrepancy timer [s] *)
    xT2_ChA_Valid               : BOOL;     (* Ch A valid flag [-] *)
    xT2_ChB_Valid               : BOOL;     (* Ch B valid flag [-] *)
    xT2_ChC_Valid               : BOOL;     (* Ch C valid flag [-] *)
    iT2_VoteMode                : INT;      (* Voting degradation mode (0..3) [-] *)
    rT2_PrevVoted_W             : REAL;     (* Previous voted laser power [W] *)
    rT2_RawTarget_W             : REAL;     (* Raw voted laser power [W] *)

    (* Triad 3: Pin Tip Z Height [um] *)
    rT3_DiffAB_um               : REAL;     (* Pairwise |ChA - ChB| discrepancy [um] *)
    rT3_DiffBC_um               : REAL;     (* Pairwise |ChB - ChC| discrepancy [um] *)
    rT3_DiffCA_um               : REAL;     (* Pairwise |ChC - ChA| discrepancy [um] *)
    rT3_DiscTimerA_s            : REAL;     (* Ch A discrepancy timer [s] *)
    rT3_DiscTimerB_s            : REAL;     (* Ch B discrepancy timer [s] *)
    rT3_DiscTimerC_s            : REAL;     (* Ch C discrepancy timer [s] *)
    xT3_ChA_Valid               : BOOL;     (* Ch A valid flag [-] *)
    xT3_ChB_Valid               : BOOL;     (* Ch B valid flag [-] *)
    xT3_ChC_Valid               : BOOL;     (* Ch C valid flag [-] *)
    iT3_VoteMode                : INT;      (* Voting degradation mode (0..3) [-] *)
    rT3_PrevVoted_um            : REAL;     (* Previous voted Z height [um] *)
    rT3_RawTarget_um            : REAL;     (* Raw voted Z height [um] *)

    (* Triad 4: Assist Gas Pressure [bar] *)
    rT4_DiffAB_bar              : REAL;     (* Pairwise |ChA - ChB| discrepancy [bar] *)
    rT4_DiffBC_bar              : REAL;     (* Pairwise |ChB - ChC| discrepancy [bar] *)
    rT4_DiffCA_bar              : REAL;     (* Pairwise |ChC - ChA| discrepancy [bar] *)
    rT4_DiscTimerA_s            : REAL;     (* Ch A discrepancy timer [s] *)
    rT4_DiscTimerB_s            : REAL;     (* Ch B discrepancy timer [s] *)
    rT4_DiscTimerC_s            : REAL;     (* Ch C discrepancy timer [s] *)
    xT4_ChA_Valid               : BOOL;     (* Ch A valid flag [-] *)
    xT4_ChB_Valid               : BOOL;     (* Ch B valid flag [-] *)
    xT4_ChC_Valid               : BOOL;     (* Ch C valid flag [-] *)
    iT4_VoteMode                : INT;      (* Voting degradation mode (0..3) [-] *)
    rT4_PrevVoted_bar           : REAL;     (* Previous voted assist pressure [bar] *)
    rT4_RawTarget_bar           : REAL;     (* Raw voted assist pressure [bar] *)

    (* Triad 5: Crowning Mandrel Angle [deg] *)
    rT5_DiffAB_deg              : REAL;     (* Pairwise |ChA - ChB| discrepancy [deg] *)
    rT5_DiffBC_deg              : REAL;     (* Pairwise |ChB - ChC| discrepancy [deg] *)
    rT5_DiffCA_deg              : REAL;     (* Pairwise |ChC - ChA| discrepancy [deg] *)
    rT5_DiscTimerA_s            : REAL;     (* Ch A discrepancy timer [s] *)
    rT5_DiscTimerB_s            : REAL;     (* Ch B discrepancy timer [s] *)
    rT5_DiscTimerC_s            : REAL;     (* Ch C discrepancy timer [s] *)
    xT5_ChA_Valid               : BOOL;     (* Ch A valid flag [-] *)
    xT5_ChB_Valid               : BOOL;     (* Ch B valid flag [-] *)
    xT5_ChC_Valid               : BOOL;     (* Ch C valid flag [-] *)
    iT5_VoteMode                : INT;      (* Voting degradation mode (0..3) [-] *)
    rT5_PrevVoted_deg           : REAL;     (* Previous voted mandrel angle [deg] *)
    rT5_RawTarget_deg           : REAL;     (* Raw voted mandrel angle [deg] *)

    (* Triad 6: Laser Head Cooling Temperature [deg C] *)
    rT6_DiffAB_degC             : REAL;     (* Pairwise |ChA - ChB| discrepancy [deg C] *)
    rT6_DiffBC_degC             : REAL;     (* Pairwise |ChB - ChC| discrepancy [deg C] *)
    rT6_DiffCA_degC             : REAL;     (* Pairwise |ChC - ChA| discrepancy [deg C] *)
    rT6_DiscTimerA_s            : REAL;     (* Ch A discrepancy timer [s] *)
    rT6_DiscTimerB_s            : REAL;     (* Ch B discrepancy timer [s] *)
    rT6_DiscTimerC_s            : REAL;     (* Ch C discrepancy timer [s] *)
    xT6_ChA_Valid               : BOOL;     (* Ch A valid flag [-] *)
    xT6_ChB_Valid               : BOOL;     (* Ch B valid flag [-] *)
    xT6_ChC_Valid               : BOOL;     (* Ch C valid flag [-] *)
    iT6_VoteMode                : INT;      (* Voting degradation mode (0..3) [-] *)
    rT6_PrevVoted_degC          : REAL;     (* Previous voted laser temp [deg C] *)
    rT6_RawTarget_degC          : REAL;     (* Raw voted laser temp [deg C] *)

    (* --- 8x8 Discrete Cyber-Physical State-Space Matrices (A, B, C, D, L) --- *)
    aMatA                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [-] *)
    aMatB                       : ARRAY[1..8, 1..6] OF REAL; (* Discrete control input matrix B [-] *)
    aMatC                       : ARRAY[1..8, 1..8] OF REAL; (* Output measurement matrix C [-] *)
    aMatD                       : ARRAY[1..8, 1..6] OF REAL; (* Direct feedthrough matrix D [-] *)
    aMatL                       : ARRAY[1..8, 1..8] OF REAL; (* Luenberger/Kalman observer gain matrix L [-] *)
    aStateX                     : ARRAY[1..8] OF REAL;       (* Current estimated state vector x[k] [-] *)
    aStateX_Next                : ARRAY[1..8] OF REAL;       (* Propagated state vector x[k+1] [-] *)
    aMeasY                      : ARRAY[1..8] OF REAL;       (* Physical sensor output vector y_meas[k] [-] *)
    aPredY                      : ARRAY[1..8] OF REAL;       (* Observer predicted output y_hat[k] [-] *)
    aInnovErr                   : ARRAY[1..8] OF REAL;       (* Observer innovation (y_meas - y_hat) [-] *)
    aControlU                   : ARRAY[1..6] OF REAL;       (* Applied control input vector u[k] [-] *)
    aControlU_Prev              : ARRAY[1..6] OF REAL;       (* Previous cycle control input u[k-1] [-] *)
    rSpringbackComp_deg         : REAL;     (* Temperature-compensated copper springback [deg] *)
    rCO2Fluence_Jcm2            : REAL;     (* Computed CO2 laser fluence [J/cm2] *)
    rFiberFluence_Jcm2          : REAL;     (* Computed pulsed fiber laser fluence [J/cm2] *)
    rSlotLinerStiffness_kNmm    : REAL;     (* Axial insertion contact stiffness dF/dz [kN/mm] *)
    rPrevPressPos_mm            : REAL;     (* Previous scan press position for dF/dz [mm] *)
    rPrevPressForce_kN          : REAL;     (* Previous scan press force for dF/dz [kN] *)
    xObserverDiverged           : BOOL;     (* Residual norm exceeded safety envelope [-] *)

    (* --- Receding-Horizon MPC (N=8) Weights, Horizon Trajectories & PGD --- *)
    aMPC_Q                      : ARRAY[1..8] OF REAL;       (* Stage state error penalty diagonal Q [-] *)
    aMPC_P                      : ARRAY[1..8] OF REAL;       (* Terminal state error penalty diagonal P [-] *)
    aMPC_R                      : ARRAY[1..6] OF REAL;       (* Control effort penalty diagonal R [-] *)
    aMPC_Rdu                    : ARRAY[1..6] OF REAL;       (* Control slew-rate penalty diagonal R_du [-] *)
    aMPC_Xref                   : ARRAY[1..8] OF REAL;       (* Dynamic reference target state vector x_ref [-] *)
    aMPC_Uref                   : ARRAY[1..6] OF REAL;       (* Dynamic feedforward control vector u_ref [-] *)
    aMPC_Umin                   : ARRAY[1..6] OF REAL;       (* Lower actuator hard limits [-] *)
    aMPC_Umax                   : ARRAY[1..6] OF REAL;       (* Upper actuator hard limits [-] *)
    aMPC_dUmax                  : ARRAY[1..6] OF REAL;       (* Maximum control slew per scan [unit/scan] *)
    aMPC_PredX                  : ARRAY[0..8, 1..8] OF REAL; (* Unrolled predicted state trajectory x[k] [-] *)
    aMPC_PlanU                  : ARRAY[0..7, 1..6] OF REAL; (* Unrolled planned control sequence u[k] [-] *)
    aMPC_GradU                  : ARRAY[0..7, 1..6] OF REAL; (* Unrolled objective gradient dJ/du[k] [-] *)
    aMPC_Lambda                 : ARRAY[0..8, 1..8] OF REAL; (* Unrolled co-state adjoint vector lambda[k] [-] *)
    rMPC_StepAlpha              : REAL := 0.0085; (* PGD gradient descent learning step [-] *)
    rMPC_StageCost              : REAL;     (* Accumulated running stage cost [-] *)
    rMPC_TerminalCost           : REAL;     (* Terminal horizon cost [-] *)
    rMPC_PenaltyBarrier         : REAL;     (* Soft constraint barrier cost [-] *)

    (* --- 17-State PackML FSM & 20-Step Execute Sub-Sequencer --- *)
    iStatePrev                  : INT := 0; (* Previous PackML state for entry detection [-] *)
    rStateDwellTimer_s          : REAL := 0.0; (* Dwell timer inside active PackML state [s] *)
    rExecStepTimer_s            : REAL := 0.0; (* Watchdog timer inside Execute sub-step [s] *)
    xCmdStartPrev               : BOOL := FALSE; (* Edge memory for Start command [-] *)
    xCmdStopPrev                : BOOL := FALSE; (* Edge memory for Stop command [-] *)
    xCmdResetPrev               : BOOL := FALSE; (* Edge memory for Reset command [-] *)
    xCmdClearPrev               : BOOL := FALSE; (* Edge memory for Clear command [-] *)
    xSubStepFault               : BOOL := FALSE; (* Execute sub-sequencer timeout/process fault [-] *)
    rStatorCycleTimer_s         : REAL := 0.0; (* Current stator elapsed cycle time [s] *)
    rTotalRunTime_s             : REAL := 0.0; (* Cumulative operating run time for OEE [s] *)
    rTotalDowntime_s            : REAL := 0.0; (* Cumulative unplanned downtime for OEE [s] *)
    diGoodStatorsCount          : DINT := 0;   (* Count of CTQ-passed stators [-] *)
    diScrapStatorsCount         : DINT := 0;   (* Count of rejected stators [-] *)

    (* --- ANSI/ISA-18.2 Multi-Tier Alarm Arrays (24 Channels) --- *)
    aAlm_PV                     : ARRAY[1..24] OF REAL; (* Current process variable values [-] *)
    aAlm_HH_Lim                 : ARRAY[1..24] OF REAL; (* High-High Critical trip limits [-] *)
    aAlm_H_Lim                  : ARRAY[1..24] OF REAL; (* High Warning trip limits [-] *)
    aAlm_L_Lim                  : ARRAY[1..24] OF REAL; (* Low Warning trip limits [-] *)
    aAlm_LL_Lim                 : ARRAY[1..24] OF REAL; (* Low-Low Critical trip limits [-] *)
    aAlm_Hyst                   : ARRAY[1..24] OF REAL; (* Deadband hysteresis width [-] *)
    aAlm_DebounceOn_s           : ARRAY[1..24] OF REAL; (* Alarm pickup debounce limit [s] *)
    aAlm_TimerHH_s              : ARRAY[1..24] OF REAL; (* HH active debounce accumulator [s] *)
    aAlm_TimerH_s               : ARRAY[1..24] OF REAL; (* H active debounce accumulator [s] *)
    aAlm_TimerL_s               : ARRAY[1..24] OF REAL; (* L active debounce accumulator [s] *)
    aAlm_TimerLL_s              : ARRAY[1..24] OF REAL; (* LL active debounce accumulator [s] *)
    aAlm_ActiveHH               : ARRAY[1..24] OF BOOL; (* HH alarm active state [-] *)
    aAlm_ActiveH                : ARRAY[1..24] OF BOOL; (* H alarm active state [-] *)
    aAlm_ActiveL                : ARRAY[1..24] OF BOOL; (* L alarm active state [-] *)
    aAlm_ActiveLL               : ARRAY[1..24] OF BOOL; (* LL alarm active state [-] *)
    aAlm_Latched                : ARRAY[1..24] OF BOOL; (* Unacknowledged latched alarm bit [-] *)
    aAlm_Suppressed             : ARRAY[1..24] OF BOOL; (* State-based alarm shelving mask [-] *)
    iFirstOutAlarmID            : INT := 0; (* First-out root cause alarm channel (1..24) [-] *)
    iActiveCriticalAlarms       : INT := 0; (* Count of active Priority-1 HH/LL alarms [-] *)
    iActiveHighAlarms           : INT := 0; (* Count of active Priority-2 H/L alarms [-] *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Interlock Timers & States --- *)
    rSIF1_EStopDiscTimer_s      : REAL := 0.0; (* E-Stop ChA/ChB discrepancy timer [s] *)
    rSIF2_LaserDoorDiscTimer_s  : REAL := 0.0; (* Laser door ChA/ChB discrepancy timer [s] *)
    rSIF2_ShutterDiscTimer_s    : REAL := 0.0; (* Laser shutter feedback discrepancy timer [s] *)
    rSIF3_AOPDDiscTimer_s       : REAL := 0.0; (* Press light curtain OSSD discrepancy timer [s] *)
    rSIF3_TwoHandTimer_s        : REAL := 0.0; (* Two-hand synchronous 0.5s window timer [s] *)
    rSIF_EDMProofTimer_s        : REAL := 0.0; (* Main contactor & laser EDM feedback timer [s] *)
    xSIF1_EStopOK               : BOOL := FALSE; (* SIF-01 E-Stop dual-channel healthy [-] *)
    xSIF2_LaserZoneOK           : BOOL := FALSE; (* SIF-02 Laser enclosure & shutter healthy [-] *)
    xSIF3_PressZoneOK           : BOOL := FALSE; (* SIF-03 Press AOPD & STO healthy [-] *)
    xSIF4_FumeSafeOK            : BOOL := FALSE; (* SIF-04 Fume extraction safe pressure OK [-] *)
    xSIF5_BasketLockOK          : BOOL := FALSE; (* SIF-05 Rotary lock pin & SOS healthy [-] *)
    xCmdSafetyResetPrev         : BOOL := FALSE; (* Rising-edge detection memory for PL e reset [-] *)
    xSafetyResetEdge            : BOOL := FALSE; (* Single-scan rising edge for safety reset [-] *)

    (* --- 48-Slot x 8-Layer Stator Pin Quality Matrix & Rolling 50-Stator SPC --- *)
    aPinMap_StripLen_mm         : ARRAY[1..48, 1..8] OF REAL; (* Per-pin strip length [mm] *)
    aPinMap_PinGap_um           : ARRAY[1..48, 1..8] OF REAL; (* Per-pin weld seam gap [um] *)
    aPinMap_Coplanarity_um      : ARRAY[1..48, 1..8] OF REAL; (* Per-pin axial tip Z offset [um] *)
    aPinMap_PassOK              : ARRAY[1..48, 1..8] OF BOOL; (* Per-pin CTQ pass boolean [-] *)
    aSPC_AblationTime           : ARRAY[1..50] OF REAL; (* Rolling 50-stator ablation cycle [ms] *)
    aSPC_StripLength            : ARRAY[1..50] OF REAL; (* Rolling 50-stator strip length [mm] *)
    aSPC_CrownHeight            : ARRAY[1..50] OF REAL; (* Rolling 50-stator crown height [mm] *)
    aSPC_Coplanarity            : ARRAY[1..50] OF REAL; (* Rolling 50-stator coplanarity [um] *)
    aSPC_InsertForce            : ARRAY[1..50] OF REAL; (* Rolling 50-stator insertion force [kN] *)
    aSPC_PinGap                 : ARRAY[1..50] OF REAL; (* Rolling 50-stator pin gap [um] *)
    iSPC_HeadIdx                : INT := 1; (* Circular buffer head pointer (1..50) [-] *)
    iSPC_SampleCount            : INT := 0; (* Populated sample count (0..50) [-] *)
    xSPC_CommitPulse            : BOOL := FALSE; (* Single-scan trigger to commit stator SPC [-] *)
    rSPC_Mean                   : REAL;     (* Scratchpad mean X-bar [-] *)
    rSPC_StdDev                 : REAL;     (* Scratchpad standard deviation s [-] *)
    rSPC_CpUpper                : REAL;     (* Upper capability index Cpu [-] *)
    rSPC_CpLower                : REAL;     (* Lower capability index Cpl [-] *)
END_VAR

(* ============================================================================ *)
(* INITIALIZATION & FIRST-SCAN CYBER-PHYSICAL MATRIX POPULATION                 *)
(* ============================================================================ *)
IF rScanTime_s < 0.0005 THEN
    rTs := 0.0005;
ELSIF rScanTime_s > 0.050 THEN
    rTs := 0.050;
ELSE
    rTs := rScanTime_s;
END_IF;

IF NOT xInitDone THEN
    (* Initialize PackML to Stopped (2) *)
    iPackMLState := 2;
    iStatePrev := 0;
    iExecSubStep := 0;
    iCurrentSlotIdx := 1;
    iCurrentLayerIdx := 1;

    (* Populate 8x8 Discrete State Transition Matrix A (Ts = 2 ms ZOH equivalent) *)
    aMatA[1, 1] := 0.9420;
    aMatA[1, 2] := 0.0000;
    aMatA[1, 3] := -0.0040;
    aMatA[1, 4] := 0.0000;
    aMatA[1, 5] := 0.0000;
    aMatA[1, 6] := 0.0000;
    aMatA[1, 7] := 0.0000;
    aMatA[1, 8] := 0.0000;
    aMatA[2, 1] := 0.0120;
    aMatA[2, 2] := 0.9150;
    aMatA[2, 3] := 0.0060;
    aMatA[2, 4] := 0.0000;
    aMatA[2, 5] := 0.0000;
    aMatA[2, 6] := 0.0000;
    aMatA[2, 7] := 0.0000;
    aMatA[2, 8] := 0.0020;
    aMatA[3, 1] := 0.0000;
    aMatA[3, 2] := 0.0000;
    aMatA[3, 3] := 0.8850;
    aMatA[3, 4] := -0.0150;
    aMatA[3, 5] := -0.0220;
    aMatA[3, 6] := 0.0000;
    aMatA[3, 7] := 0.0000;
    aMatA[3, 8] := 0.0000;
    aMatA[4, 1] := 0.0000;
    aMatA[4, 2] := 0.0000;
    aMatA[4, 3] := 0.0680;
    aMatA[4, 4] := 0.9600;
    aMatA[4, 5] := -0.0050;
    aMatA[4, 6] := 0.0000;
    aMatA[4, 7] := 0.0000;
    aMatA[4, 8] := 0.0000;
    aMatA[5, 1] := 0.0000;
    aMatA[5, 2] := 0.0000;
    aMatA[5, 3] := 0.0080;
    aMatA[5, 4] := 0.0000;
    aMatA[5, 5] := 0.9200;
    aMatA[5, 6] := 0.0000;
    aMatA[5, 7] := 0.0000;
    aMatA[5, 8] := 0.0000;
    aMatA[6, 1] := 0.0000;
    aMatA[6, 2] := 0.0000;
    aMatA[6, 3] := 0.0000;
    aMatA[6, 4] := 0.0000;
    aMatA[6, 5] := 0.0000;
    aMatA[6, 6] := 0.9950;
    aMatA[6, 7] := -0.0030;
    aMatA[6, 8] := 0.0000;
    aMatA[7, 1] := 0.0000;
    aMatA[7, 2] := 0.0000;
    aMatA[7, 3] := 0.0000;
    aMatA[7, 4] := 0.0000;
    aMatA[7, 5] := 0.0000;
    aMatA[7, 6] := 0.1150;
    aMatA[7, 7] := 0.9350;
    aMatA[7, 8] := 0.0180;
    aMatA[8, 1] := 0.0050;
    aMatA[8, 2] := 0.0420;
    aMatA[8, 3] := 0.0000;
    aMatA[8, 4] := 0.0110;
    aMatA[8, 5] := 0.0000;
    aMatA[8, 6] := 0.0000;
    aMatA[8, 7] := 0.0250;
    aMatA[8, 8] := 0.9100;

    (* Populate 8x6 Discrete Control Input Matrix B *)
    aMatB[1, 1] := 0.4200;
    aMatB[1, 2] := 0.0000;
    aMatB[1, 3] := 0.0000;
    aMatB[1, 4] := 0.0000;
    aMatB[1, 5] := 0.0000;
    aMatB[1, 6] := 0.0000;
    aMatB[2, 1] := -0.0180;
    aMatB[2, 2] := 0.3850;
    aMatB[2, 3] := 0.0000;
    aMatB[2, 4] := 0.0000;
    aMatB[2, 5] := 0.0000;
    aMatB[2, 6] := 0.0000;
    aMatB[3, 1] := 0.0000;
    aMatB[3, 2] := 0.0000;
    aMatB[3, 3] := 0.1450;
    aMatB[3, 4] := 0.0820;
    aMatB[3, 5] := 0.0000;
    aMatB[3, 6] := -0.0950;
    aMatB[4, 1] := 0.0000;
    aMatB[4, 2] := 0.0000;
    aMatB[4, 3] := 0.0420;
    aMatB[4, 4] := 0.0550;
    aMatB[4, 5] := 0.0000;
    aMatB[4, 6] := -0.0080;
    aMatB[5, 1] := 0.0000;
    aMatB[5, 2] := 0.0000;
    aMatB[5, 3] := 0.0000;
    aMatB[5, 4] := 0.0000;
    aMatB[5, 5] := 0.0000;
    aMatB[5, 6] := 0.6500;
    aMatB[6, 1] := 0.0000;
    aMatB[6, 2] := 0.0000;
    aMatB[6, 3] := 0.0000;
    aMatB[6, 4] := 0.0000;
    aMatB[6, 5] := 0.0020;
    aMatB[6, 6] := 0.0000;
    aMatB[7, 1] := 0.0000;
    aMatB[7, 2] := 0.0000;
    aMatB[7, 3] := 0.0000;
    aMatB[7, 4] := 0.0000;
    aMatB[7, 5] := 0.1850;
    aMatB[7, 6] := 0.0000;
    aMatB[8, 1] := 0.0000;
    aMatB[8, 2] := -0.0250;
    aMatB[8, 3] := 0.0000;
    aMatB[8, 4] := 0.0000;
    aMatB[8, 5] := -0.0120;
    aMatB[8, 6] := 0.0000;

    (* Populate 8x8 Measurement Output Matrix C (Full-State Direct & Coupled Observability) *)
    aMatC[1, 1] := 1.0000;
    aMatC[1, 2] := 0.0000;
    aMatC[1, 3] := 0.0000;
    aMatC[1, 4] := 0.0000;
    aMatC[1, 5] := 0.0000;
    aMatC[1, 6] := 0.0000;
    aMatC[1, 7] := 0.0000;
    aMatC[1, 8] := 0.0000;
    aMatC[2, 1] := 0.0000;
    aMatC[2, 2] := 1.0000;
    aMatC[2, 3] := 0.0000;
    aMatC[2, 4] := 0.0000;
    aMatC[2, 5] := 0.0000;
    aMatC[2, 6] := 0.0000;
    aMatC[2, 7] := 0.0000;
    aMatC[2, 8] := 0.0000;
    aMatC[3, 1] := 0.0000;
    aMatC[3, 2] := 0.0000;
    aMatC[3, 3] := 1.0000;
    aMatC[3, 4] := 0.0000;
    aMatC[3, 5] := 0.0000;
    aMatC[3, 6] := 0.0000;
    aMatC[3, 7] := 0.0000;
    aMatC[3, 8] := 0.0000;
    aMatC[4, 1] := 0.0000;
    aMatC[4, 2] := 0.0000;
    aMatC[4, 3] := 0.0000;
    aMatC[4, 4] := 1.0000;
    aMatC[4, 5] := 0.0000;
    aMatC[4, 6] := 0.0000;
    aMatC[4, 7] := 0.0000;
    aMatC[4, 8] := 0.0000;
    aMatC[5, 1] := 0.0000;
    aMatC[5, 2] := 0.0000;
    aMatC[5, 3] := 0.0000;
    aMatC[5, 4] := 0.0000;
    aMatC[5, 5] := 1.0000;
    aMatC[5, 6] := 0.0000;
    aMatC[5, 7] := 0.0000;
    aMatC[5, 8] := 0.0000;
    aMatC[6, 1] := 0.0000;
    aMatC[6, 2] := 0.0000;
    aMatC[6, 3] := 0.0000;
    aMatC[6, 4] := 0.0000;
    aMatC[6, 5] := 0.0000;
    aMatC[6, 6] := 1.0000;
    aMatC[6, 7] := 0.0000;
    aMatC[6, 8] := 0.0000;
    aMatC[7, 1] := 0.0000;
    aMatC[7, 2] := 0.0000;
    aMatC[7, 3] := 0.0000;
    aMatC[7, 4] := 0.0000;
    aMatC[7, 5] := 0.0000;
    aMatC[7, 6] := 0.0000;
    aMatC[7, 7] := 1.0000;
    aMatC[7, 8] := 0.0000;
    aMatC[8, 1] := 0.0000;
    aMatC[8, 2] := 0.0150;
    aMatC[8, 3] := 0.0000;
    aMatC[8, 4] := 0.0000;
    aMatC[8, 5] := 0.0000;
    aMatC[8, 6] := 0.0000;
    aMatC[8, 7] := 0.0000;
    aMatC[8, 8] := 1.0000;

    (* Populate 8x6 Direct Feedthrough Matrix D *)
    aMatD[1, 1] := 0.0000;
    aMatD[1, 2] := 0.0000;
    aMatD[1, 3] := 0.0000;
    aMatD[1, 4] := 0.0000;
    aMatD[1, 5] := 0.0000;
    aMatD[1, 6] := 0.0000;
    aMatD[2, 1] := 0.0000;
    aMatD[2, 2] := 0.0000;
    aMatD[2, 3] := 0.0000;
    aMatD[2, 4] := 0.0000;
    aMatD[2, 5] := 0.0000;
    aMatD[2, 6] := 0.0000;
    aMatD[3, 1] := 0.0000;
    aMatD[3, 2] := 0.0000;
    aMatD[3, 3] := 0.0250;
    aMatD[3, 4] := 0.0000;
    aMatD[3, 5] := 0.0000;
    aMatD[3, 6] := 0.0000;
    aMatD[4, 1] := 0.0000;
    aMatD[4, 2] := 0.0000;
    aMatD[4, 3] := 0.0000;
    aMatD[4, 4] := 0.0000;
    aMatD[4, 5] := 0.0000;
    aMatD[4, 6] := 0.0000;
    aMatD[5, 1] := 0.0000;
    aMatD[5, 2] := 0.0000;
    aMatD[5, 3] := 0.0000;
    aMatD[5, 4] := 0.0000;
    aMatD[5, 5] := 0.0000;
    aMatD[5, 6] := 0.0000;
    aMatD[6, 1] := 0.0000;
    aMatD[6, 2] := 0.0000;
    aMatD[6, 3] := 0.0000;
    aMatD[6, 4] := 0.0000;
    aMatD[6, 5] := 0.0000;
    aMatD[6, 6] := 0.0000;
    aMatD[7, 1] := 0.0000;
    aMatD[7, 2] := 0.0000;
    aMatD[7, 3] := 0.0000;
    aMatD[7, 4] := 0.0000;
    aMatD[7, 5] := 0.0150;
    aMatD[7, 6] := 0.0000;
    aMatD[8, 1] := 0.0000;
    aMatD[8, 2] := 0.0000;
    aMatD[8, 3] := 0.0000;
    aMatD[8, 4] := 0.0000;
    aMatD[8, 5] := 0.0000;
    aMatD[8, 6] := 0.0000;

    (* Populate 8x8 Steady-State Kalman/Luenberger Observer Gain Matrix L *)
    aMatL[1, 1] := 0.2850;
    aMatL[1, 2] := 0.0120;
    aMatL[1, 3] := 0.0000;
    aMatL[1, 4] := 0.0000;
    aMatL[1, 5] := 0.0000;
    aMatL[1, 6] := 0.0000;
    aMatL[1, 7] := 0.0000;
    aMatL[1, 8] := 0.0000;
    aMatL[2, 1] := 0.0120;
    aMatL[2, 2] := 0.2850;
    aMatL[2, 3] := 0.0120;
    aMatL[2, 4] := 0.0000;
    aMatL[2, 5] := 0.0000;
    aMatL[2, 6] := 0.0000;
    aMatL[2, 7] := 0.0000;
    aMatL[2, 8] := 0.0000;
    aMatL[3, 1] := 0.0000;
    aMatL[3, 2] := 0.0120;
    aMatL[3, 3] := 0.2850;
    aMatL[3, 4] := 0.0120;
    aMatL[3, 5] := 0.0000;
    aMatL[3, 6] := 0.0000;
    aMatL[3, 7] := 0.0000;
    aMatL[3, 8] := 0.0000;
    aMatL[4, 1] := 0.0000;
    aMatL[4, 2] := 0.0000;
    aMatL[4, 3] := 0.0120;
    aMatL[4, 4] := 0.2850;
    aMatL[4, 5] := 0.0120;
    aMatL[4, 6] := 0.0000;
    aMatL[4, 7] := 0.0000;
    aMatL[4, 8] := 0.0000;
    aMatL[5, 1] := 0.0000;
    aMatL[5, 2] := 0.0000;
    aMatL[5, 3] := 0.0000;
    aMatL[5, 4] := 0.0120;
    aMatL[5, 5] := 0.2850;
    aMatL[5, 6] := 0.0120;
    aMatL[5, 7] := 0.0000;
    aMatL[5, 8] := 0.0000;
    aMatL[6, 1] := 0.0000;
    aMatL[6, 2] := 0.0000;
    aMatL[6, 3] := 0.0000;
    aMatL[6, 4] := 0.0000;
    aMatL[6, 5] := 0.0120;
    aMatL[6, 6] := 0.2850;
    aMatL[6, 7] := 0.0120;
    aMatL[6, 8] := 0.0000;
    aMatL[7, 1] := 0.0000;
    aMatL[7, 2] := 0.0000;
    aMatL[7, 3] := 0.0000;
    aMatL[7, 4] := 0.0000;
    aMatL[7, 5] := 0.0000;
    aMatL[7, 6] := 0.0120;
    aMatL[7, 7] := 0.2850;
    aMatL[7, 8] := 0.0120;
    aMatL[8, 1] := 0.0000;
    aMatL[8, 2] := 0.0000;
    aMatL[8, 3] := 0.0000;
    aMatL[8, 4] := 0.0000;
    aMatL[8, 5] := 0.0000;
    aMatL[8, 6] := 0.0000;
    aMatL[8, 7] := 0.0120;
    aMatL[8, 8] := 0.2850;

    aMPC_Q[1] := 1.500; aMPC_P[1] := 3.000;
    aStateX[1] := 0.0; aStateX_Next[1] := 0.0; aMeasY[1] := 0.0; aPredY[1] := 0.0;
    aMPC_Q[2] := 4.200; aMPC_P[2] := 8.400;
    aStateX[2] := 0.0; aStateX_Next[2] := 0.0; aMeasY[2] := 0.0; aPredY[2] := 0.0;
    aMPC_Q[3] := 0.850; aMPC_P[3] := 1.700;
    aStateX[3] := 0.0; aStateX_Next[3] := 0.0; aMeasY[3] := 0.0; aPredY[3] := 0.0;
    aMPC_Q[4] := 6.500; aMPC_P[4] := 13.000;
    aStateX[4] := 0.0; aStateX_Next[4] := 0.0; aMeasY[4] := 0.0; aPredY[4] := 0.0;
    aMPC_Q[5] := 0.450; aMPC_P[5] := 0.900;
    aStateX[5] := 0.0; aStateX_Next[5] := 0.0; aMeasY[5] := 0.0; aPredY[5] := 0.0;
    aMPC_Q[6] := 2.200; aMPC_P[6] := 4.400;
    aStateX[6] := 0.0; aStateX_Next[6] := 0.0; aMeasY[6] := 0.0; aPredY[6] := 0.0;
    aMPC_Q[7] := 3.100; aMPC_P[7] := 6.200;
    aStateX[7] := 0.0; aStateX_Next[7] := 0.0; aMeasY[7] := 0.0; aPredY[7] := 0.0;
    aMPC_Q[8] := 8.000; aMPC_P[8] := 16.000;
    aStateX[8] := 0.0; aStateX_Next[8] := 0.0; aMeasY[8] := 0.0; aPredY[8] := 0.0;
    aMPC_R[1] := 0.150; aMPC_Rdu[1] := 0.600;
    aMPC_Umin[1] := 0.000; aMPC_Umax[1] := 45.000; aMPC_dUmax[1] := 2.500;
    aControlU[1] := 0.0; aControlU_Prev[1] := 0.0;
    aMPC_R[2] := 0.250; aMPC_Rdu[2] := 0.900;
    aMPC_Umin[2] := 28.000; aMPC_Umax[2] := 42.000; aMPC_dUmax[2] := 0.800;
    aControlU[2] := 0.0; aControlU_Prev[2] := 0.0;
    aMPC_R[3] := 0.080; aMPC_Rdu[3] := 0.350;
    aMPC_Umin[3] := 0.000; aMPC_Umax[3] := 400.000; aMPC_dUmax[3] := 25.000;
    aControlU[3] := 0.0; aControlU_Prev[3] := 0.0;
    aMPC_R[4] := 0.120; aMPC_Rdu[4] := 0.450;
    aMPC_Umin[4] := 0.000; aMPC_Umax[4] := 250.000; aMPC_dUmax[4] := 20.000;
    aControlU[4] := 0.0; aControlU_Prev[4] := 0.0;
    aMPC_R[5] := 0.200; aMPC_Rdu[5] := 0.850;
    aMPC_Umin[5] := -150.000; aMPC_Umax[5] := 220.000; aMPC_dUmax[5] := 15.000;
    aControlU[5] := 0.0; aControlU_Prev[5] := 0.0;
    aMPC_R[6] := 0.050; aMPC_Rdu[6] := 0.200;
    aMPC_Umin[6] := 10.000; aMPC_Umax[6] := 100.000; aMPC_dUmax[6] := 5.000;
    aControlU[6] := 0.0; aControlU_Prev[6] := 0.0;

    (* Initialize 24 ISA-18.2 Alarm Thresholds with Physical Units *)
    (* Ch 01: Wire Tension [N] *)
    aAlm_HH_Lim[1] := 220.00; aAlm_H_Lim[1] := 185.00; aAlm_L_Lim[1] := 105.00; aAlm_LL_Lim[1] := 70.00;
    aAlm_Hyst[1] := 5.00; aAlm_DebounceOn_s[1] := 0.10;
    aAlm_TimerHH_s[1] := 0.0; aAlm_TimerH_s[1] := 0.0; aAlm_TimerL_s[1] := 0.0; aAlm_TimerLL_s[1] := 0.0;
    aAlm_ActiveHH[1] := FALSE; aAlm_ActiveH[1] := FALSE; aAlm_ActiveL[1] := FALSE; aAlm_ActiveLL[1] := FALSE;
    aAlm_Latched[1] := FALSE; aAlm_Suppressed[1] := FALSE;
    (* Ch 02: Mandrel Angle [deg] *)
    aAlm_HH_Lim[2] := 40.00; aAlm_H_Lim[2] := 36.50; aAlm_L_Lim[2] := 28.50; aAlm_LL_Lim[2] := 25.00;
    aAlm_Hyst[2] := 0.40; aAlm_DebounceOn_s[2] := 0.08;
    aAlm_TimerHH_s[2] := 0.0; aAlm_TimerH_s[2] := 0.0; aAlm_TimerL_s[2] := 0.0; aAlm_TimerLL_s[2] := 0.0;
    aAlm_ActiveHH[2] := FALSE; aAlm_ActiveH[2] := FALSE; aAlm_ActiveL[2] := FALSE; aAlm_ActiveLL[2] := FALSE;
    aAlm_Latched[2] := FALSE; aAlm_Suppressed[2] := FALSE;
    (* Ch 03: 3D Crown Height [mm] *)
    aAlm_HH_Lim[3] := 20.50; aAlm_H_Lim[3] := 19.40; aAlm_L_Lim[3] := 17.40; aAlm_LL_Lim[3] := 16.30;
    aAlm_Hyst[3] := 0.20; aAlm_DebounceOn_s[3] := 0.10;
    aAlm_TimerHH_s[3] := 0.0; aAlm_TimerH_s[3] := 0.0; aAlm_TimerL_s[3] := 0.0; aAlm_TimerLL_s[3] := 0.0;
    aAlm_ActiveHH[3] := FALSE; aAlm_ActiveH[3] := FALSE; aAlm_ActiveL[3] := FALSE; aAlm_ActiveLL[3] := FALSE;
    aAlm_Latched[3] := FALSE; aAlm_Suppressed[3] := FALSE;
    (* Ch 04: CO2 Laser Power [W] *)
    aAlm_HH_Lim[4] := 420.00; aAlm_H_Lim[4] := 385.00; aAlm_L_Lim[4] := 50.00; aAlm_LL_Lim[4] := 10.00;
    aAlm_Hyst[4] := 5.00; aAlm_DebounceOn_s[4] := 0.05;
    aAlm_TimerHH_s[4] := 0.0; aAlm_TimerH_s[4] := 0.0; aAlm_TimerL_s[4] := 0.0; aAlm_TimerLL_s[4] := 0.0;
    aAlm_ActiveHH[4] := FALSE; aAlm_ActiveH[4] := FALSE; aAlm_ActiveL[4] := FALSE; aAlm_ActiveLL[4] := FALSE;
    aAlm_Latched[4] := FALSE; aAlm_Suppressed[4] := FALSE;
    (* Ch 05: Fiber Laser Power [W] *)
    aAlm_HH_Lim[5] := 260.00; aAlm_H_Lim[5] := 235.00; aAlm_L_Lim[5] := 20.00; aAlm_LL_Lim[5] := 5.00;
    aAlm_Hyst[5] := 3.00; aAlm_DebounceOn_s[5] := 0.05;
    aAlm_TimerHH_s[5] := 0.0; aAlm_TimerH_s[5] := 0.0; aAlm_TimerL_s[5] := 0.0; aAlm_TimerLL_s[5] := 0.0;
    aAlm_ActiveHH[5] := FALSE; aAlm_ActiveH[5] := FALSE; aAlm_ActiveL[5] := FALSE; aAlm_ActiveLL[5] := FALSE;
    aAlm_Latched[5] := FALSE; aAlm_Suppressed[5] := FALSE;
    (* Ch 06: Pin Ablation Time [ms] *)
    aAlm_HH_Lim[6] := 49.50; aAlm_H_Lim[6] := 46.00; aAlm_L_Lim[6] := 15.00; aAlm_LL_Lim[6] := 5.00;
    aAlm_Hyst[6] := 1.00; aAlm_DebounceOn_s[6] := 0.04;
    aAlm_TimerHH_s[6] := 0.0; aAlm_TimerH_s[6] := 0.0; aAlm_TimerL_s[6] := 0.0; aAlm_TimerLL_s[6] := 0.0;
    aAlm_ActiveHH[6] := FALSE; aAlm_ActiveH[6] := FALSE; aAlm_ActiveL[6] := FALSE; aAlm_ActiveLL[6] := FALSE;
    aAlm_Latched[6] := FALSE; aAlm_Suppressed[6] := FALSE;
    (* Ch 07: Ablation Zone Temp [deg C] *)
    aAlm_HH_Lim[7] := 410.00; aAlm_H_Lim[7] := 365.00; aAlm_L_Lim[7] := 180.00; aAlm_LL_Lim[7] := 100.00;
    aAlm_Hyst[7] := 8.00; aAlm_DebounceOn_s[7] := 0.15;
    aAlm_TimerHH_s[7] := 0.0; aAlm_TimerH_s[7] := 0.0; aAlm_TimerL_s[7] := 0.0; aAlm_TimerLL_s[7] := 0.0;
    aAlm_ActiveHH[7] := FALSE; aAlm_ActiveH[7] := FALSE; aAlm_ActiveL[7] := FALSE; aAlm_ActiveLL[7] := FALSE;
    aAlm_Latched[7] := FALSE; aAlm_Suppressed[7] := FALSE;
    (* Ch 08: HEPA Fume Diff Press [Pa] *)
    aAlm_HH_Lim[8] := 2800.00; aAlm_H_Lim[8] := 2200.00; aAlm_L_Lim[8] := 600.00; aAlm_LL_Lim[8] := 350.00;
    aAlm_Hyst[8] := 50.00; aAlm_DebounceOn_s[8] := 0.50;
    aAlm_TimerHH_s[8] := 0.0; aAlm_TimerH_s[8] := 0.0; aAlm_TimerL_s[8] := 0.0; aAlm_TimerLL_s[8] := 0.0;
    aAlm_ActiveHH[8] := FALSE; aAlm_ActiveH[8] := FALSE; aAlm_ActiveL[8] := FALSE; aAlm_ActiveLL[8] := FALSE;
    aAlm_Latched[8] := FALSE; aAlm_Suppressed[8] := FALSE;
    (* Ch 09: Cross-Jet Assist Press [bar] *)
    aAlm_HH_Lim[9] := 8.50; aAlm_H_Lim[9] := 7.50; aAlm_L_Lim[9] := 4.20; aAlm_LL_Lim[9] := 3.00;
    aAlm_Hyst[9] := 0.20; aAlm_DebounceOn_s[9] := 0.20;
    aAlm_TimerHH_s[9] := 0.0; aAlm_TimerH_s[9] := 0.0; aAlm_TimerL_s[9] := 0.0; aAlm_TimerLL_s[9] := 0.0;
    aAlm_ActiveHH[9] := FALSE; aAlm_ActiveH[9] := FALSE; aAlm_ActiveL[9] := FALSE; aAlm_ActiveLL[9] := FALSE;
    aAlm_Latched[9] := FALSE; aAlm_Suppressed[9] := FALSE;
    (* Ch 10: Laser Head Coolant Temp [deg C] *)
    aAlm_HH_Lim[10] := 38.00; aAlm_H_Lim[10] := 33.00; aAlm_L_Lim[10] := 16.00; aAlm_LL_Lim[10] := 12.00;
    aAlm_Hyst[10] := 1.00; aAlm_DebounceOn_s[10] := 0.50;
    aAlm_TimerHH_s[10] := 0.0; aAlm_TimerH_s[10] := 0.0; aAlm_TimerL_s[10] := 0.0; aAlm_TimerLL_s[10] := 0.0;
    aAlm_ActiveHH[10] := FALSE; aAlm_ActiveH[10] := FALSE; aAlm_ActiveL[10] := FALSE; aAlm_ActiveLL[10] := FALSE;
    aAlm_Latched[10] := FALSE; aAlm_Suppressed[10] := FALSE;
    (* Ch 11: Coolant Flow Rate [l/min] *)
    aAlm_HH_Lim[11] := 24.00; aAlm_H_Lim[11] := 20.00; aAlm_L_Lim[11] := 7.50; aAlm_LL_Lim[11] := 5.00;
    aAlm_Hyst[11] := 0.50; aAlm_DebounceOn_s[11] := 0.25;
    aAlm_TimerHH_s[11] := 0.0; aAlm_TimerH_s[11] := 0.0; aAlm_TimerL_s[11] := 0.0; aAlm_TimerLL_s[11] := 0.0;
    aAlm_ActiveHH[11] := FALSE; aAlm_ActiveH[11] := FALSE; aAlm_ActiveL[11] := FALSE; aAlm_ActiveLL[11] := FALSE;
    aAlm_Latched[11] := FALSE; aAlm_Suppressed[11] := FALSE;
    (* Ch 12: Stripped Pin Length [mm] *)
    aAlm_HH_Lim[12] := 15.50; aAlm_H_Lim[12] := 15.00; aAlm_L_Lim[12] := 14.00; aAlm_LL_Lim[12] := 13.50;
    aAlm_Hyst[12] := 0.10; aAlm_DebounceOn_s[12] := 0.05;
    aAlm_TimerHH_s[12] := 0.0; aAlm_TimerH_s[12] := 0.0; aAlm_TimerL_s[12] := 0.0; aAlm_TimerLL_s[12] := 0.0;
    aAlm_ActiveHH[12] := FALSE; aAlm_ActiveH[12] := FALSE; aAlm_ActiveL[12] := FALSE; aAlm_ActiveLL[12] := FALSE;
    aAlm_Latched[12] := FALSE; aAlm_Suppressed[12] := FALSE;
    (* Ch 13: Cu Residue Index [%] *)
    aAlm_HH_Lim[13] := 5.00; aAlm_H_Lim[13] := 2.50; aAlm_L_Lim[13] := 0.00; aAlm_LL_Lim[13] := -0.10;
    aAlm_Hyst[13] := 0.20; aAlm_DebounceOn_s[13] := 0.05;
    aAlm_TimerHH_s[13] := 0.0; aAlm_TimerH_s[13] := 0.0; aAlm_TimerL_s[13] := 0.0; aAlm_TimerLL_s[13] := 0.0;
    aAlm_ActiveHH[13] := FALSE; aAlm_ActiveH[13] := FALSE; aAlm_ActiveL[13] := FALSE; aAlm_ActiveLL[13] := FALSE;
    aAlm_Latched[13] := FALSE; aAlm_Suppressed[13] := FALSE;
    (* Ch 14: Weld Seam Pin Gap [um] *)
    aAlm_HH_Lim[14] := 85.00; aAlm_H_Lim[14] := 55.00; aAlm_L_Lim[14] := -55.00; aAlm_LL_Lim[14] := -85.00;
    aAlm_Hyst[14] := 5.00; aAlm_DebounceOn_s[14] := 0.05;
    aAlm_TimerHH_s[14] := 0.0; aAlm_TimerH_s[14] := 0.0; aAlm_TimerL_s[14] := 0.0; aAlm_TimerLL_s[14] := 0.0;
    aAlm_ActiveHH[14] := FALSE; aAlm_ActiveH[14] := FALSE; aAlm_ActiveL[14] := FALSE; aAlm_ActiveLL[14] := FALSE;
    aAlm_Latched[14] := FALSE; aAlm_Suppressed[14] := FALSE;
    (* Ch 15: Pin Tip Coplanarity Z [um] *)
    aAlm_HH_Lim[15] := 50.00; aAlm_H_Lim[15] := 35.00; aAlm_L_Lim[15] := -35.00; aAlm_LL_Lim[15] := -50.00;
    aAlm_Hyst[15] := 3.00; aAlm_DebounceOn_s[15] := 0.05;
    aAlm_TimerHH_s[15] := 0.0; aAlm_TimerH_s[15] := 0.0; aAlm_TimerL_s[15] := 0.0; aAlm_TimerLL_s[15] := 0.0;
    aAlm_ActiveHH[15] := FALSE; aAlm_ActiveH[15] := FALSE; aAlm_ActiveL[15] := FALSE; aAlm_ActiveLL[15] := FALSE;
    aAlm_Latched[15] := FALSE; aAlm_Suppressed[15] := FALSE;
    (* Ch 16: Stage-1 Approach Force [kN] *)
    aAlm_HH_Lim[16] := 32.00; aAlm_H_Lim[16] := 27.00; aAlm_L_Lim[16] := 1.00; aAlm_LL_Lim[16] := -2.00;
    aAlm_Hyst[16] := 0.50; aAlm_DebounceOn_s[16] := 0.05;
    aAlm_TimerHH_s[16] := 0.0; aAlm_TimerH_s[16] := 0.0; aAlm_TimerL_s[16] := 0.0; aAlm_TimerLL_s[16] := 0.0;
    aAlm_ActiveHH[16] := FALSE; aAlm_ActiveH[16] := FALSE; aAlm_ActiveL[16] := FALSE; aAlm_ActiveLL[16] := FALSE;
    aAlm_Latched[16] := FALSE; aAlm_Suppressed[16] := FALSE;
    (* Ch 17: Stage-2 Insertion Peak Force [kN] *)
    aAlm_HH_Lim[17] := 80.00; aAlm_H_Lim[17] := 76.00; aAlm_L_Lim[17] := 15.00; aAlm_LL_Lim[17] := 5.00;
    aAlm_Hyst[17] := 1.00; aAlm_DebounceOn_s[17] := 0.04;
    aAlm_TimerHH_s[17] := 0.0; aAlm_TimerH_s[17] := 0.0; aAlm_TimerL_s[17] := 0.0; aAlm_TimerLL_s[17] := 0.0;
    aAlm_ActiveHH[17] := FALSE; aAlm_ActiveH[17] := FALSE; aAlm_ActiveL[17] := FALSE; aAlm_ActiveLL[17] := FALSE;
    aAlm_Latched[17] := FALSE; aAlm_Suppressed[17] := FALSE;
    (* Ch 18: Slot Liner Stiffness dF/dz [kN/mm] *)
    aAlm_HH_Lim[18] := 18.00; aAlm_H_Lim[18] := 12.50; aAlm_L_Lim[18] := 0.20; aAlm_LL_Lim[18] := -1.00;
    aAlm_Hyst[18] := 0.30; aAlm_DebounceOn_s[18] := 0.04;
    aAlm_TimerHH_s[18] := 0.0; aAlm_TimerH_s[18] := 0.0; aAlm_TimerL_s[18] := 0.0; aAlm_TimerLL_s[18] := 0.0;
    aAlm_ActiveHH[18] := FALSE; aAlm_ActiveH[18] := FALSE; aAlm_ActiveL[18] := FALSE; aAlm_ActiveLL[18] := FALSE;
    aAlm_Latched[18] := FALSE; aAlm_Suppressed[18] := FALSE;
    (* Ch 19: Press Ram Position [mm] *)
    aAlm_HH_Lim[19] := 152.00; aAlm_H_Lim[19] := 148.00; aAlm_L_Lim[19] := -2.00; aAlm_LL_Lim[19] := -5.00;
    aAlm_Hyst[19] := 0.50; aAlm_DebounceOn_s[19] := 0.08;
    aAlm_TimerHH_s[19] := 0.0; aAlm_TimerH_s[19] := 0.0; aAlm_TimerL_s[19] := 0.0; aAlm_TimerLL_s[19] := 0.0;
    aAlm_ActiveHH[19] := FALSE; aAlm_ActiveH[19] := FALSE; aAlm_ActiveL[19] := FALSE; aAlm_ActiveLL[19] := FALSE;
    aAlm_Latched[19] := FALSE; aAlm_Suppressed[19] := FALSE;
    (* Ch 20: Basket Index Runout [um] *)
    aAlm_HH_Lim[20] := 45.00; aAlm_H_Lim[20] := 25.00; aAlm_L_Lim[20] := -25.00; aAlm_LL_Lim[20] := -45.00;
    aAlm_Hyst[20] := 2.00; aAlm_DebounceOn_s[20] := 0.08;
    aAlm_TimerHH_s[20] := 0.0; aAlm_TimerH_s[20] := 0.0; aAlm_TimerL_s[20] := 0.0; aAlm_TimerLL_s[20] := 0.0;
    aAlm_ActiveHH[20] := FALSE; aAlm_ActiveH[20] := FALSE; aAlm_ActiveL[20] := FALSE; aAlm_ActiveLL[20] := FALSE;
    aAlm_Latched[20] := FALSE; aAlm_Suppressed[20] := FALSE;
    (* Ch 21: Optics Purge Humidity [%] *)
    aAlm_HH_Lim[21] := 65.00; aAlm_H_Lim[21] := 50.00; aAlm_L_Lim[21] := 15.00; aAlm_LL_Lim[21] := 5.00;
    aAlm_Hyst[21] := 2.00; aAlm_DebounceOn_s[21] := 1.00;
    aAlm_TimerHH_s[21] := 0.0; aAlm_TimerH_s[21] := 0.0; aAlm_TimerL_s[21] := 0.0; aAlm_TimerLL_s[21] := 0.0;
    aAlm_ActiveHH[21] := FALSE; aAlm_ActiveH[21] := FALSE; aAlm_ActiveL[21] := FALSE; aAlm_ActiveLL[21] := FALSE;
    aAlm_Latched[21] := FALSE; aAlm_Suppressed[21] := FALSE;
    (* Ch 22: Galvo Mirror Block Temp [deg C] *)
    aAlm_HH_Lim[22] := 52.00; aAlm_H_Lim[22] := 44.00; aAlm_L_Lim[22] := 18.00; aAlm_LL_Lim[22] := 12.00;
    aAlm_Hyst[22] := 1.00; aAlm_DebounceOn_s[22] := 0.50;
    aAlm_TimerHH_s[22] := 0.0; aAlm_TimerH_s[22] := 0.0; aAlm_TimerL_s[22] := 0.0; aAlm_TimerLL_s[22] := 0.0;
    aAlm_ActiveHH[22] := FALSE; aAlm_ActiveH[22] := FALSE; aAlm_ActiveL[22] := FALSE; aAlm_ActiveLL[22] := FALSE;
    aAlm_Latched[22] := FALSE; aAlm_Suppressed[22] := FALSE;
    (* Ch 23: Servo DC Bus Voltage [V] *)
    aAlm_HH_Lim[23] := 660.00; aAlm_H_Lim[23] := 625.00; aAlm_L_Lim[23] := 520.00; aAlm_LL_Lim[23] := 480.00;
    aAlm_Hyst[23] := 10.00; aAlm_DebounceOn_s[23] := 0.15;
    aAlm_TimerHH_s[23] := 0.0; aAlm_TimerH_s[23] := 0.0; aAlm_TimerL_s[23] := 0.0; aAlm_TimerLL_s[23] := 0.0;
    aAlm_ActiveHH[23] := FALSE; aAlm_ActiveH[23] := FALSE; aAlm_ActiveL[23] := FALSE; aAlm_ActiveLL[23] := FALSE;
    aAlm_Latched[23] := FALSE; aAlm_Suppressed[23] := FALSE;
    (* Ch 24: Stator Cycle Tact Time [s] *)
    aAlm_HH_Lim[24] := 58.00; aAlm_H_Lim[24] := 50.00; aAlm_L_Lim[24] := 12.00; aAlm_LL_Lim[24] := 5.00;
    aAlm_Hyst[24] := 1.00; aAlm_DebounceOn_s[24] := 0.25;
    aAlm_TimerHH_s[24] := 0.0; aAlm_TimerH_s[24] := 0.0; aAlm_TimerL_s[24] := 0.0; aAlm_TimerLL_s[24] := 0.0;
    aAlm_ActiveHH[24] := FALSE; aAlm_ActiveH[24] := FALSE; aAlm_ActiveL[24] := FALSE; aAlm_ActiveLL[24] := FALSE;
    aAlm_Latched[24] := FALSE; aAlm_Suppressed[24] := FALSE;

    FOR iLoopI := 1 TO 50 DO
        aSPC_AblationTime[iLoopI] := 38.0; aSPC_StripLength[iLoopI] := 14.50;
        aSPC_CrownHeight[iLoopI] := 18.40; aSPC_Coplanarity[iLoopI] := 12.0;
        aSPC_InsertForce[iLoopI] := 68.5; aSPC_PinGap[iLoopI] := 18.0;
    END_FOR;
    FOR iSlotIdx := 1 TO 48 DO
        FOR iLayerIdx := 1 TO 8 DO
            aPinMap_StripLen_mm[iSlotIdx, iLayerIdx] := 14.50;
            aPinMap_PinGap_um[iSlotIdx, iLayerIdx] := 0.0;
            aPinMap_Coplanarity_um[iSlotIdx, iLayerIdx] := 0.0;
            aPinMap_PassOK[iSlotIdx, iLayerIdx] := TRUE;
        END_FOR;
    END_FOR;
    xInitDone := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          & BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS              *)
(* ============================================================================ *)

(* --- TMR TRIAD 1: 80 kN Insertion Press Axial Load Cell Triad [kN] --- *)
(* Step 1.1: Compute absolute pairwise channel discrepancies [kN] *)
rT1_DiffAB_kN := ABS(rPressForce_ChA_kN - rPressForce_ChB_kN);
rT1_DiffBC_kN := ABS(rPressForce_ChB_kN - rPressForce_ChC_kN);
rT1_DiffCA_kN := ABS(rPressForce_ChC_kN - rPressForce_ChA_kN);

(* Step 1.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xPressForce_ChA_Fault OR (rPressForce_ChA_kN < -5.00) OR (rPressForce_ChA_kN > 95.00) THEN
    rT1_DiscTimerA_s := 0.040;
    xT1_ChA_Valid := FALSE;
ELSIF (rT1_DiffAB_kN > 2.500) AND (rT1_DiffCA_kN > 2.500) AND (rT1_DiffBC_kN <= 2.500) THEN
    rT1_DiscTimerA_s := rT1_DiscTimerA_s + rTs;
    IF rT1_DiscTimerA_s >= 0.040 THEN
        rT1_DiscTimerA_s := 0.040;
        xT1_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT1_DiscTimerA_s > 0.0 THEN
        rT1_DiscTimerA_s := rT1_DiscTimerA_s - (2.0 * rTs);
        IF rT1_DiscTimerA_s < 0.0 THEN rT1_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT1_DiscTimerA_s <= 0.001 THEN
        xT1_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 1.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xPressForce_ChB_Fault OR (rPressForce_ChB_kN < -5.00) OR (rPressForce_ChB_kN > 95.00) THEN
    rT1_DiscTimerB_s := 0.040;
    xT1_ChB_Valid := FALSE;
ELSIF (rT1_DiffAB_kN > 2.500) AND (rT1_DiffBC_kN > 2.500) AND (rT1_DiffCA_kN <= 2.500) THEN
    rT1_DiscTimerB_s := rT1_DiscTimerB_s + rTs;
    IF rT1_DiscTimerB_s >= 0.040 THEN
        rT1_DiscTimerB_s := 0.040;
        xT1_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT1_DiscTimerB_s > 0.0 THEN
        rT1_DiscTimerB_s := rT1_DiscTimerB_s - (2.0 * rTs);
        IF rT1_DiscTimerB_s < 0.0 THEN rT1_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT1_DiscTimerB_s <= 0.001 THEN
        xT1_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 1.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xPressForce_ChC_Fault OR (rPressForce_ChC_kN < -5.00) OR (rPressForce_ChC_kN > 95.00) THEN
    rT1_DiscTimerC_s := 0.040;
    xT1_ChC_Valid := FALSE;
ELSIF (rT1_DiffBC_kN > 2.500) AND (rT1_DiffCA_kN > 2.500) AND (rT1_DiffAB_kN <= 2.500) THEN
    rT1_DiscTimerC_s := rT1_DiscTimerC_s + rTs;
    IF rT1_DiscTimerC_s >= 0.040 THEN
        rT1_DiscTimerC_s := 0.040;
        xT1_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT1_DiscTimerC_s > 0.0 THEN
        rT1_DiscTimerC_s := rT1_DiscTimerC_s - (2.0 * rTs);
        IF rT1_DiscTimerC_s < 0.0 THEN rT1_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT1_DiscTimerC_s <= 0.001 THEN
        xT1_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT1_ChA_Valid AND xT1_ChB_Valid AND xT1_ChC_Valid THEN
    iT1_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rPressForce_ChA_kN >= rPressForce_ChB_kN) AND (rPressForce_ChA_kN <= rPressForce_ChC_kN)) OR ((rPressForce_ChA_kN <= rPressForce_ChB_kN) AND (rPressForce_ChA_kN >= rPressForce_ChC_kN)) THEN
        rT1_RawTarget_kN := rPressForce_ChA_kN;
    ELSIF ((rPressForce_ChB_kN >= rPressForce_ChA_kN) AND (rPressForce_ChB_kN <= rPressForce_ChC_kN)) OR ((rPressForce_ChB_kN <= rPressForce_ChA_kN) AND (rPressForce_ChB_kN >= rPressForce_ChC_kN)) THEN
        rT1_RawTarget_kN := rPressForce_ChB_kN;
    ELSE
        rT1_RawTarget_kN := rPressForce_ChC_kN;
    END_IF;
ELSIF xT1_ChA_Valid AND xT1_ChB_Valid THEN
    iT1_VoteMode := 2;
    rT1_RawTarget_kN := 0.5 * (rPressForce_ChA_kN + rPressForce_ChB_kN);
ELSIF xT1_ChB_Valid AND xT1_ChC_Valid THEN
    iT1_VoteMode := 2;
    rT1_RawTarget_kN := 0.5 * (rPressForce_ChB_kN + rPressForce_ChC_kN);
ELSIF xT1_ChC_Valid AND xT1_ChA_Valid THEN
    iT1_VoteMode := 2;
    rT1_RawTarget_kN := 0.5 * (rPressForce_ChC_kN + rPressForce_ChA_kN);
ELSIF xT1_ChA_Valid THEN
    iT1_VoteMode := 1;
    rT1_RawTarget_kN := rPressForce_ChA_kN;
ELSIF xT1_ChB_Valid THEN
    iT1_VoteMode := 1;
    rT1_RawTarget_kN := rPressForce_ChB_kN;
ELSIF xT1_ChC_Valid THEN
    iT1_VoteMode := 1;
    rT1_RawTarget_kN := rPressForce_ChC_kN;
ELSE
    iT1_VoteMode := 0;
    rT1_RawTarget_kN := 85.00;
END_IF;

(* Step 1.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT1_RawTarget_kN - rT1_PrevVoted_kN;
IF rTmpDiff > 12.000 THEN
    rVotedPressForce_kN := rT1_PrevVoted_kN + 12.000;
ELSIF rTmpDiff < -12.000 THEN
    rVotedPressForce_kN := rT1_PrevVoted_kN - 12.000;
ELSE
    rVotedPressForce_kN := rT1_RawTarget_kN;
END_IF;
rT1_PrevVoted_kN := rVotedPressForce_kN;

(* --- TMR TRIAD 2: Dual-Head CO2/Fiber Laser Optical Power Monitor Triad [W] --- *)
(* Step 2.1: Compute absolute pairwise channel discrepancies [W] *)
rT2_DiffAB_W := ABS(rLaserPower_ChA_W - rLaserPower_ChB_W);
rT2_DiffBC_W := ABS(rLaserPower_ChB_W - rLaserPower_ChC_W);
rT2_DiffCA_W := ABS(rLaserPower_ChC_W - rLaserPower_ChA_W);

(* Step 2.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xLaserPower_ChA_Fault OR (rLaserPower_ChA_W < -2.00) OR (rLaserPower_ChA_W > 460.00) THEN
    rT2_DiscTimerA_s := 0.025;
    xT2_ChA_Valid := FALSE;
ELSIF (rT2_DiffAB_W > 12.000) AND (rT2_DiffCA_W > 12.000) AND (rT2_DiffBC_W <= 12.000) THEN
    rT2_DiscTimerA_s := rT2_DiscTimerA_s + rTs;
    IF rT2_DiscTimerA_s >= 0.025 THEN
        rT2_DiscTimerA_s := 0.025;
        xT2_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT2_DiscTimerA_s > 0.0 THEN
        rT2_DiscTimerA_s := rT2_DiscTimerA_s - (2.0 * rTs);
        IF rT2_DiscTimerA_s < 0.0 THEN rT2_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT2_DiscTimerA_s <= 0.001 THEN
        xT2_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 2.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xLaserPower_ChB_Fault OR (rLaserPower_ChB_W < -2.00) OR (rLaserPower_ChB_W > 460.00) THEN
    rT2_DiscTimerB_s := 0.025;
    xT2_ChB_Valid := FALSE;
ELSIF (rT2_DiffAB_W > 12.000) AND (rT2_DiffBC_W > 12.000) AND (rT2_DiffCA_W <= 12.000) THEN
    rT2_DiscTimerB_s := rT2_DiscTimerB_s + rTs;
    IF rT2_DiscTimerB_s >= 0.025 THEN
        rT2_DiscTimerB_s := 0.025;
        xT2_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT2_DiscTimerB_s > 0.0 THEN
        rT2_DiscTimerB_s := rT2_DiscTimerB_s - (2.0 * rTs);
        IF rT2_DiscTimerB_s < 0.0 THEN rT2_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT2_DiscTimerB_s <= 0.001 THEN
        xT2_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 2.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xLaserPower_ChC_Fault OR (rLaserPower_ChC_W < -2.00) OR (rLaserPower_ChC_W > 460.00) THEN
    rT2_DiscTimerC_s := 0.025;
    xT2_ChC_Valid := FALSE;
ELSIF (rT2_DiffBC_W > 12.000) AND (rT2_DiffCA_W > 12.000) AND (rT2_DiffAB_W <= 12.000) THEN
    rT2_DiscTimerC_s := rT2_DiscTimerC_s + rTs;
    IF rT2_DiscTimerC_s >= 0.025 THEN
        rT2_DiscTimerC_s := 0.025;
        xT2_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT2_DiscTimerC_s > 0.0 THEN
        rT2_DiscTimerC_s := rT2_DiscTimerC_s - (2.0 * rTs);
        IF rT2_DiscTimerC_s < 0.0 THEN rT2_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT2_DiscTimerC_s <= 0.001 THEN
        xT2_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 2.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT2_ChA_Valid AND xT2_ChB_Valid AND xT2_ChC_Valid THEN
    iT2_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rLaserPower_ChA_W >= rLaserPower_ChB_W) AND (rLaserPower_ChA_W <= rLaserPower_ChC_W)) OR ((rLaserPower_ChA_W <= rLaserPower_ChB_W) AND (rLaserPower_ChA_W >= rLaserPower_ChC_W)) THEN
        rT2_RawTarget_W := rLaserPower_ChA_W;
    ELSIF ((rLaserPower_ChB_W >= rLaserPower_ChA_W) AND (rLaserPower_ChB_W <= rLaserPower_ChC_W)) OR ((rLaserPower_ChB_W <= rLaserPower_ChA_W) AND (rLaserPower_ChB_W >= rLaserPower_ChC_W)) THEN
        rT2_RawTarget_W := rLaserPower_ChB_W;
    ELSE
        rT2_RawTarget_W := rLaserPower_ChC_W;
    END_IF;
ELSIF xT2_ChA_Valid AND xT2_ChB_Valid THEN
    iT2_VoteMode := 2;
    rT2_RawTarget_W := 0.5 * (rLaserPower_ChA_W + rLaserPower_ChB_W);
ELSIF xT2_ChB_Valid AND xT2_ChC_Valid THEN
    iT2_VoteMode := 2;
    rT2_RawTarget_W := 0.5 * (rLaserPower_ChB_W + rLaserPower_ChC_W);
ELSIF xT2_ChC_Valid AND xT2_ChA_Valid THEN
    iT2_VoteMode := 2;
    rT2_RawTarget_W := 0.5 * (rLaserPower_ChC_W + rLaserPower_ChA_W);
ELSIF xT2_ChA_Valid THEN
    iT2_VoteMode := 1;
    rT2_RawTarget_W := rLaserPower_ChA_W;
ELSIF xT2_ChB_Valid THEN
    iT2_VoteMode := 1;
    rT2_RawTarget_W := rLaserPower_ChB_W;
ELSIF xT2_ChC_Valid THEN
    iT2_VoteMode := 1;
    rT2_RawTarget_W := rLaserPower_ChC_W;
ELSE
    iT2_VoteMode := 0;
    rT2_RawTarget_W := 0.00;
END_IF;

(* Step 2.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT2_RawTarget_W - rT2_PrevVoted_W;
IF rTmpDiff > 45.000 THEN
    rVotedLaserPower_W := rT2_PrevVoted_W + 45.000;
ELSIF rTmpDiff < -45.000 THEN
    rVotedLaserPower_W := rT2_PrevVoted_W - 45.000;
ELSE
    rVotedLaserPower_W := rT2_RawTarget_W;
END_IF;
rT2_PrevVoted_W := rVotedLaserPower_W;

(* --- TMR TRIAD 3: Blue-Laser 405nm Triangulation Pin-Tip Z-Height Triad [um] --- *)
(* Step 3.1: Compute absolute pairwise channel discrepancies [um] *)
rT3_DiffAB_um := ABS(rPinTipZ_ChA_um - rPinTipZ_ChB_um);
rT3_DiffBC_um := ABS(rPinTipZ_ChB_um - rPinTipZ_ChC_um);
rT3_DiffCA_um := ABS(rPinTipZ_ChC_um - rPinTipZ_ChA_um);

(* Step 3.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xPinTipZ_ChA_Fault OR (rPinTipZ_ChA_um < -250.00) OR (rPinTipZ_ChA_um > 250.00) THEN
    rT3_DiscTimerA_s := 0.030;
    xT3_ChA_Valid := FALSE;
ELSIF (rT3_DiffAB_um > 8.000) AND (rT3_DiffCA_um > 8.000) AND (rT3_DiffBC_um <= 8.000) THEN
    rT3_DiscTimerA_s := rT3_DiscTimerA_s + rTs;
    IF rT3_DiscTimerA_s >= 0.030 THEN
        rT3_DiscTimerA_s := 0.030;
        xT3_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT3_DiscTimerA_s > 0.0 THEN
        rT3_DiscTimerA_s := rT3_DiscTimerA_s - (2.0 * rTs);
        IF rT3_DiscTimerA_s < 0.0 THEN rT3_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT3_DiscTimerA_s <= 0.001 THEN
        xT3_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 3.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xPinTipZ_ChB_Fault OR (rPinTipZ_ChB_um < -250.00) OR (rPinTipZ_ChB_um > 250.00) THEN
    rT3_DiscTimerB_s := 0.030;
    xT3_ChB_Valid := FALSE;
ELSIF (rT3_DiffAB_um > 8.000) AND (rT3_DiffBC_um > 8.000) AND (rT3_DiffCA_um <= 8.000) THEN
    rT3_DiscTimerB_s := rT3_DiscTimerB_s + rTs;
    IF rT3_DiscTimerB_s >= 0.030 THEN
        rT3_DiscTimerB_s := 0.030;
        xT3_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT3_DiscTimerB_s > 0.0 THEN
        rT3_DiscTimerB_s := rT3_DiscTimerB_s - (2.0 * rTs);
        IF rT3_DiscTimerB_s < 0.0 THEN rT3_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT3_DiscTimerB_s <= 0.001 THEN
        xT3_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 3.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xPinTipZ_ChC_Fault OR (rPinTipZ_ChC_um < -250.00) OR (rPinTipZ_ChC_um > 250.00) THEN
    rT3_DiscTimerC_s := 0.030;
    xT3_ChC_Valid := FALSE;
ELSIF (rT3_DiffBC_um > 8.000) AND (rT3_DiffCA_um > 8.000) AND (rT3_DiffAB_um <= 8.000) THEN
    rT3_DiscTimerC_s := rT3_DiscTimerC_s + rTs;
    IF rT3_DiscTimerC_s >= 0.030 THEN
        rT3_DiscTimerC_s := 0.030;
        xT3_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT3_DiscTimerC_s > 0.0 THEN
        rT3_DiscTimerC_s := rT3_DiscTimerC_s - (2.0 * rTs);
        IF rT3_DiscTimerC_s < 0.0 THEN rT3_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT3_DiscTimerC_s <= 0.001 THEN
        xT3_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 3.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT3_ChA_Valid AND xT3_ChB_Valid AND xT3_ChC_Valid THEN
    iT3_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rPinTipZ_ChA_um >= rPinTipZ_ChB_um) AND (rPinTipZ_ChA_um <= rPinTipZ_ChC_um)) OR ((rPinTipZ_ChA_um <= rPinTipZ_ChB_um) AND (rPinTipZ_ChA_um >= rPinTipZ_ChC_um)) THEN
        rT3_RawTarget_um := rPinTipZ_ChA_um;
    ELSIF ((rPinTipZ_ChB_um >= rPinTipZ_ChA_um) AND (rPinTipZ_ChB_um <= rPinTipZ_ChC_um)) OR ((rPinTipZ_ChB_um <= rPinTipZ_ChA_um) AND (rPinTipZ_ChB_um >= rPinTipZ_ChC_um)) THEN
        rT3_RawTarget_um := rPinTipZ_ChB_um;
    ELSE
        rT3_RawTarget_um := rPinTipZ_ChC_um;
    END_IF;
ELSIF xT3_ChA_Valid AND xT3_ChB_Valid THEN
    iT3_VoteMode := 2;
    rT3_RawTarget_um := 0.5 * (rPinTipZ_ChA_um + rPinTipZ_ChB_um);
ELSIF xT3_ChB_Valid AND xT3_ChC_Valid THEN
    iT3_VoteMode := 2;
    rT3_RawTarget_um := 0.5 * (rPinTipZ_ChB_um + rPinTipZ_ChC_um);
ELSIF xT3_ChC_Valid AND xT3_ChA_Valid THEN
    iT3_VoteMode := 2;
    rT3_RawTarget_um := 0.5 * (rPinTipZ_ChC_um + rPinTipZ_ChA_um);
ELSIF xT3_ChA_Valid THEN
    iT3_VoteMode := 1;
    rT3_RawTarget_um := rPinTipZ_ChA_um;
ELSIF xT3_ChB_Valid THEN
    iT3_VoteMode := 1;
    rT3_RawTarget_um := rPinTipZ_ChB_um;
ELSIF xT3_ChC_Valid THEN
    iT3_VoteMode := 1;
    rT3_RawTarget_um := rPinTipZ_ChC_um;
ELSE
    iT3_VoteMode := 0;
    rT3_RawTarget_um := 0.00;
END_IF;

(* Step 3.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT3_RawTarget_um - rT3_PrevVoted_um;
IF rTmpDiff > 25.000 THEN
    rVotedPinTipZ_um := rT3_PrevVoted_um + 25.000;
ELSIF rTmpDiff < -25.000 THEN
    rVotedPinTipZ_um := rT3_PrevVoted_um - 25.000;
ELSE
    rVotedPinTipZ_um := rT3_RawTarget_um;
END_IF;
rT3_PrevVoted_um := rVotedPinTipZ_um;

(* --- TMR TRIAD 4: Cross-Jet N2/CDA Assist Gas Supply Pressure Triad [bar] --- *)
(* Step 4.1: Compute absolute pairwise channel discrepancies [bar] *)
rT4_DiffAB_bar := ABS(rAssistPress_ChA_bar - rAssistPress_ChB_bar);
rT4_DiffBC_bar := ABS(rAssistPress_ChB_bar - rAssistPress_ChC_bar);
rT4_DiffCA_bar := ABS(rAssistPress_ChC_bar - rAssistPress_ChA_bar);

(* Step 4.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xAssistPress_ChA_Fault OR (rAssistPress_ChA_bar < -0.20) OR (rAssistPress_ChA_bar > 12.00) THEN
    rT4_DiscTimerA_s := 0.120;
    xT4_ChA_Valid := FALSE;
ELSIF (rT4_DiffAB_bar > 0.350) AND (rT4_DiffCA_bar > 0.350) AND (rT4_DiffBC_bar <= 0.350) THEN
    rT4_DiscTimerA_s := rT4_DiscTimerA_s + rTs;
    IF rT4_DiscTimerA_s >= 0.120 THEN
        rT4_DiscTimerA_s := 0.120;
        xT4_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT4_DiscTimerA_s > 0.0 THEN
        rT4_DiscTimerA_s := rT4_DiscTimerA_s - (2.0 * rTs);
        IF rT4_DiscTimerA_s < 0.0 THEN rT4_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT4_DiscTimerA_s <= 0.001 THEN
        xT4_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 4.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xAssistPress_ChB_Fault OR (rAssistPress_ChB_bar < -0.20) OR (rAssistPress_ChB_bar > 12.00) THEN
    rT4_DiscTimerB_s := 0.120;
    xT4_ChB_Valid := FALSE;
ELSIF (rT4_DiffAB_bar > 0.350) AND (rT4_DiffBC_bar > 0.350) AND (rT4_DiffCA_bar <= 0.350) THEN
    rT4_DiscTimerB_s := rT4_DiscTimerB_s + rTs;
    IF rT4_DiscTimerB_s >= 0.120 THEN
        rT4_DiscTimerB_s := 0.120;
        xT4_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT4_DiscTimerB_s > 0.0 THEN
        rT4_DiscTimerB_s := rT4_DiscTimerB_s - (2.0 * rTs);
        IF rT4_DiscTimerB_s < 0.0 THEN rT4_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT4_DiscTimerB_s <= 0.001 THEN
        xT4_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 4.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xAssistPress_ChC_Fault OR (rAssistPress_ChC_bar < -0.20) OR (rAssistPress_ChC_bar > 12.00) THEN
    rT4_DiscTimerC_s := 0.120;
    xT4_ChC_Valid := FALSE;
ELSIF (rT4_DiffBC_bar > 0.350) AND (rT4_DiffCA_bar > 0.350) AND (rT4_DiffAB_bar <= 0.350) THEN
    rT4_DiscTimerC_s := rT4_DiscTimerC_s + rTs;
    IF rT4_DiscTimerC_s >= 0.120 THEN
        rT4_DiscTimerC_s := 0.120;
        xT4_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT4_DiscTimerC_s > 0.0 THEN
        rT4_DiscTimerC_s := rT4_DiscTimerC_s - (2.0 * rTs);
        IF rT4_DiscTimerC_s < 0.0 THEN rT4_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT4_DiscTimerC_s <= 0.001 THEN
        xT4_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 4.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT4_ChA_Valid AND xT4_ChB_Valid AND xT4_ChC_Valid THEN
    iT4_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rAssistPress_ChA_bar >= rAssistPress_ChB_bar) AND (rAssistPress_ChA_bar <= rAssistPress_ChC_bar)) OR ((rAssistPress_ChA_bar <= rAssistPress_ChB_bar) AND (rAssistPress_ChA_bar >= rAssistPress_ChC_bar)) THEN
        rT4_RawTarget_bar := rAssistPress_ChA_bar;
    ELSIF ((rAssistPress_ChB_bar >= rAssistPress_ChA_bar) AND (rAssistPress_ChB_bar <= rAssistPress_ChC_bar)) OR ((rAssistPress_ChB_bar <= rAssistPress_ChA_bar) AND (rAssistPress_ChB_bar >= rAssistPress_ChC_bar)) THEN
        rT4_RawTarget_bar := rAssistPress_ChB_bar;
    ELSE
        rT4_RawTarget_bar := rAssistPress_ChC_bar;
    END_IF;
ELSIF xT4_ChA_Valid AND xT4_ChB_Valid THEN
    iT4_VoteMode := 2;
    rT4_RawTarget_bar := 0.5 * (rAssistPress_ChA_bar + rAssistPress_ChB_bar);
ELSIF xT4_ChB_Valid AND xT4_ChC_Valid THEN
    iT4_VoteMode := 2;
    rT4_RawTarget_bar := 0.5 * (rAssistPress_ChB_bar + rAssistPress_ChC_bar);
ELSIF xT4_ChC_Valid AND xT4_ChA_Valid THEN
    iT4_VoteMode := 2;
    rT4_RawTarget_bar := 0.5 * (rAssistPress_ChC_bar + rAssistPress_ChA_bar);
ELSIF xT4_ChA_Valid THEN
    iT4_VoteMode := 1;
    rT4_RawTarget_bar := rAssistPress_ChA_bar;
ELSIF xT4_ChB_Valid THEN
    iT4_VoteMode := 1;
    rT4_RawTarget_bar := rAssistPress_ChB_bar;
ELSIF xT4_ChC_Valid THEN
    iT4_VoteMode := 1;
    rT4_RawTarget_bar := rAssistPress_ChC_bar;
ELSE
    iT4_VoteMode := 0;
    rT4_RawTarget_bar := 0.00;
END_IF;

(* Step 4.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT4_RawTarget_bar - rT4_PrevVoted_bar;
IF rTmpDiff > 0.800 THEN
    rVotedAssistPress_bar := rT4_PrevVoted_bar + 0.800;
ELSIF rTmpDiff < -0.800 THEN
    rVotedAssistPress_bar := rT4_PrevVoted_bar - 0.800;
ELSE
    rVotedAssistPress_bar := rT4_RawTarget_bar;
END_IF;
rT4_PrevVoted_bar := rVotedAssistPress_bar;

(* --- TMR TRIAD 5: 3D Crowning Bending Mandrel Rotary Position Triad [deg] --- *)
(* Step 5.1: Compute absolute pairwise channel discrepancies [deg] *)
rT5_DiffAB_deg := ABS(rMandrelPos_ChA_deg - rMandrelPos_ChB_deg);
rT5_DiffBC_deg := ABS(rMandrelPos_ChB_deg - rMandrelPos_ChC_deg);
rT5_DiffCA_deg := ABS(rMandrelPos_ChC_deg - rMandrelPos_ChA_deg);

(* Step 5.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xMandrelPos_ChA_Fault OR (rMandrelPos_ChA_deg < -10.00) OR (rMandrelPos_ChA_deg > 180.00) THEN
    rT5_DiscTimerA_s := 0.040;
    xT5_ChA_Valid := FALSE;
ELSIF (rT5_DiffAB_deg > 0.450) AND (rT5_DiffCA_deg > 0.450) AND (rT5_DiffBC_deg <= 0.450) THEN
    rT5_DiscTimerA_s := rT5_DiscTimerA_s + rTs;
    IF rT5_DiscTimerA_s >= 0.040 THEN
        rT5_DiscTimerA_s := 0.040;
        xT5_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT5_DiscTimerA_s > 0.0 THEN
        rT5_DiscTimerA_s := rT5_DiscTimerA_s - (2.0 * rTs);
        IF rT5_DiscTimerA_s < 0.0 THEN rT5_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT5_DiscTimerA_s <= 0.001 THEN
        xT5_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 5.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xMandrelPos_ChB_Fault OR (rMandrelPos_ChB_deg < -10.00) OR (rMandrelPos_ChB_deg > 180.00) THEN
    rT5_DiscTimerB_s := 0.040;
    xT5_ChB_Valid := FALSE;
ELSIF (rT5_DiffAB_deg > 0.450) AND (rT5_DiffBC_deg > 0.450) AND (rT5_DiffCA_deg <= 0.450) THEN
    rT5_DiscTimerB_s := rT5_DiscTimerB_s + rTs;
    IF rT5_DiscTimerB_s >= 0.040 THEN
        rT5_DiscTimerB_s := 0.040;
        xT5_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT5_DiscTimerB_s > 0.0 THEN
        rT5_DiscTimerB_s := rT5_DiscTimerB_s - (2.0 * rTs);
        IF rT5_DiscTimerB_s < 0.0 THEN rT5_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT5_DiscTimerB_s <= 0.001 THEN
        xT5_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 5.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xMandrelPos_ChC_Fault OR (rMandrelPos_ChC_deg < -10.00) OR (rMandrelPos_ChC_deg > 180.00) THEN
    rT5_DiscTimerC_s := 0.040;
    xT5_ChC_Valid := FALSE;
ELSIF (rT5_DiffBC_deg > 0.450) AND (rT5_DiffCA_deg > 0.450) AND (rT5_DiffAB_deg <= 0.450) THEN
    rT5_DiscTimerC_s := rT5_DiscTimerC_s + rTs;
    IF rT5_DiscTimerC_s >= 0.040 THEN
        rT5_DiscTimerC_s := 0.040;
        xT5_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT5_DiscTimerC_s > 0.0 THEN
        rT5_DiscTimerC_s := rT5_DiscTimerC_s - (2.0 * rTs);
        IF rT5_DiscTimerC_s < 0.0 THEN rT5_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT5_DiscTimerC_s <= 0.001 THEN
        xT5_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 5.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT5_ChA_Valid AND xT5_ChB_Valid AND xT5_ChC_Valid THEN
    iT5_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rMandrelPos_ChA_deg >= rMandrelPos_ChB_deg) AND (rMandrelPos_ChA_deg <= rMandrelPos_ChC_deg)) OR ((rMandrelPos_ChA_deg <= rMandrelPos_ChB_deg) AND (rMandrelPos_ChA_deg >= rMandrelPos_ChC_deg)) THEN
        rT5_RawTarget_deg := rMandrelPos_ChA_deg;
    ELSIF ((rMandrelPos_ChB_deg >= rMandrelPos_ChA_deg) AND (rMandrelPos_ChB_deg <= rMandrelPos_ChC_deg)) OR ((rMandrelPos_ChB_deg <= rMandrelPos_ChA_deg) AND (rMandrelPos_ChB_deg >= rMandrelPos_ChC_deg)) THEN
        rT5_RawTarget_deg := rMandrelPos_ChB_deg;
    ELSE
        rT5_RawTarget_deg := rMandrelPos_ChC_deg;
    END_IF;
ELSIF xT5_ChA_Valid AND xT5_ChB_Valid THEN
    iT5_VoteMode := 2;
    rT5_RawTarget_deg := 0.5 * (rMandrelPos_ChA_deg + rMandrelPos_ChB_deg);
ELSIF xT5_ChB_Valid AND xT5_ChC_Valid THEN
    iT5_VoteMode := 2;
    rT5_RawTarget_deg := 0.5 * (rMandrelPos_ChB_deg + rMandrelPos_ChC_deg);
ELSIF xT5_ChC_Valid AND xT5_ChA_Valid THEN
    iT5_VoteMode := 2;
    rT5_RawTarget_deg := 0.5 * (rMandrelPos_ChC_deg + rMandrelPos_ChA_deg);
ELSIF xT5_ChA_Valid THEN
    iT5_VoteMode := 1;
    rT5_RawTarget_deg := rMandrelPos_ChA_deg;
ELSIF xT5_ChB_Valid THEN
    iT5_VoteMode := 1;
    rT5_RawTarget_deg := rMandrelPos_ChB_deg;
ELSIF xT5_ChC_Valid THEN
    iT5_VoteMode := 1;
    rT5_RawTarget_deg := rMandrelPos_ChC_deg;
ELSE
    iT5_VoteMode := 0;
    rT5_RawTarget_deg := 0.00;
END_IF;

(* Step 5.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT5_RawTarget_deg - rT5_PrevVoted_deg;
IF rTmpDiff > 5.000 THEN
    rVotedMandrelPos_deg := rT5_PrevVoted_deg + 5.000;
ELSIF rTmpDiff < -5.000 THEN
    rVotedMandrelPos_deg := rT5_PrevVoted_deg - 5.000;
ELSE
    rVotedMandrelPos_deg := rT5_RawTarget_deg;
END_IF;
rT5_PrevVoted_deg := rVotedMandrelPos_deg;

(* --- TMR TRIAD 6: Laser Head & Galvo Cooling Loop Temperature Triad [degC] --- *)
(* Step 6.1: Compute absolute pairwise channel discrepancies [degC] *)
rT6_DiffAB_degC := ABS(rLaserTemp_ChA_degC - rLaserTemp_ChB_degC);
rT6_DiffBC_degC := ABS(rLaserTemp_ChB_degC - rLaserTemp_ChC_degC);
rT6_DiffCA_degC := ABS(rLaserTemp_ChC_degC - rLaserTemp_ChA_degC);

(* Step 6.2: Channel A out-of-range & hardware fault + discrepancy isolation *)
IF xLaserTemp_ChA_Fault OR (rLaserTemp_ChA_degC < 0.00) OR (rLaserTemp_ChA_degC > 85.00) THEN
    rT6_DiscTimerA_s := 0.250;
    xT6_ChA_Valid := FALSE;
ELSIF (rT6_DiffAB_degC > 1.800) AND (rT6_DiffCA_degC > 1.800) AND (rT6_DiffBC_degC <= 1.800) THEN
    rT6_DiscTimerA_s := rT6_DiscTimerA_s + rTs;
    IF rT6_DiscTimerA_s >= 0.250 THEN
        rT6_DiscTimerA_s := 0.250;
        xT6_ChA_Valid := FALSE;
    END_IF;
ELSE
    IF rT6_DiscTimerA_s > 0.0 THEN
        rT6_DiscTimerA_s := rT6_DiscTimerA_s - (2.0 * rTs);
        IF rT6_DiscTimerA_s < 0.0 THEN rT6_DiscTimerA_s := 0.0; END_IF;
    END_IF;
    IF rT6_DiscTimerA_s <= 0.001 THEN
        xT6_ChA_Valid := TRUE;
    END_IF;
END_IF;

(* Step 6.3: Channel B out-of-range & hardware fault + discrepancy isolation *)
IF xLaserTemp_ChB_Fault OR (rLaserTemp_ChB_degC < 0.00) OR (rLaserTemp_ChB_degC > 85.00) THEN
    rT6_DiscTimerB_s := 0.250;
    xT6_ChB_Valid := FALSE;
ELSIF (rT6_DiffAB_degC > 1.800) AND (rT6_DiffBC_degC > 1.800) AND (rT6_DiffCA_degC <= 1.800) THEN
    rT6_DiscTimerB_s := rT6_DiscTimerB_s + rTs;
    IF rT6_DiscTimerB_s >= 0.250 THEN
        rT6_DiscTimerB_s := 0.250;
        xT6_ChB_Valid := FALSE;
    END_IF;
ELSE
    IF rT6_DiscTimerB_s > 0.0 THEN
        rT6_DiscTimerB_s := rT6_DiscTimerB_s - (2.0 * rTs);
        IF rT6_DiscTimerB_s < 0.0 THEN rT6_DiscTimerB_s := 0.0; END_IF;
    END_IF;
    IF rT6_DiscTimerB_s <= 0.001 THEN
        xT6_ChB_Valid := TRUE;
    END_IF;
END_IF;

(* Step 6.4: Channel C out-of-range & hardware fault + discrepancy isolation *)
IF xLaserTemp_ChC_Fault OR (rLaserTemp_ChC_degC < 0.00) OR (rLaserTemp_ChC_degC > 85.00) THEN
    rT6_DiscTimerC_s := 0.250;
    xT6_ChC_Valid := FALSE;
ELSIF (rT6_DiffBC_degC > 1.800) AND (rT6_DiffCA_degC > 1.800) AND (rT6_DiffAB_degC <= 1.800) THEN
    rT6_DiscTimerC_s := rT6_DiscTimerC_s + rTs;
    IF rT6_DiscTimerC_s >= 0.250 THEN
        rT6_DiscTimerC_s := 0.250;
        xT6_ChC_Valid := FALSE;
    END_IF;
ELSE
    IF rT6_DiscTimerC_s > 0.0 THEN
        rT6_DiscTimerC_s := rT6_DiscTimerC_s - (2.0 * rTs);
        IF rT6_DiscTimerC_s < 0.0 THEN rT6_DiscTimerC_s := 0.0; END_IF;
    END_IF;
    IF rT6_DiscTimerC_s <= 0.001 THEN
        xT6_ChC_Valid := TRUE;
    END_IF;
END_IF;

(* Step 6.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)
IF xT6_ChA_Valid AND xT6_ChB_Valid AND xT6_ChC_Valid THEN
    iT6_VoteMode := 3;
    (* Exact 3-channel median without sorting array allocation *)
    IF ((rLaserTemp_ChA_degC >= rLaserTemp_ChB_degC) AND (rLaserTemp_ChA_degC <= rLaserTemp_ChC_degC)) OR ((rLaserTemp_ChA_degC <= rLaserTemp_ChB_degC) AND (rLaserTemp_ChA_degC >= rLaserTemp_ChC_degC)) THEN
        rT6_RawTarget_degC := rLaserTemp_ChA_degC;
    ELSIF ((rLaserTemp_ChB_degC >= rLaserTemp_ChA_degC) AND (rLaserTemp_ChB_degC <= rLaserTemp_ChC_degC)) OR ((rLaserTemp_ChB_degC <= rLaserTemp_ChA_degC) AND (rLaserTemp_ChB_degC >= rLaserTemp_ChC_degC)) THEN
        rT6_RawTarget_degC := rLaserTemp_ChB_degC;
    ELSE
        rT6_RawTarget_degC := rLaserTemp_ChC_degC;
    END_IF;
ELSIF xT6_ChA_Valid AND xT6_ChB_Valid THEN
    iT6_VoteMode := 2;
    rT6_RawTarget_degC := 0.5 * (rLaserTemp_ChA_degC + rLaserTemp_ChB_degC);
ELSIF xT6_ChB_Valid AND xT6_ChC_Valid THEN
    iT6_VoteMode := 2;
    rT6_RawTarget_degC := 0.5 * (rLaserTemp_ChB_degC + rLaserTemp_ChC_degC);
ELSIF xT6_ChC_Valid AND xT6_ChA_Valid THEN
    iT6_VoteMode := 2;
    rT6_RawTarget_degC := 0.5 * (rLaserTemp_ChC_degC + rLaserTemp_ChA_degC);
ELSIF xT6_ChA_Valid THEN
    iT6_VoteMode := 1;
    rT6_RawTarget_degC := rLaserTemp_ChA_degC;
ELSIF xT6_ChB_Valid THEN
    iT6_VoteMode := 1;
    rT6_RawTarget_degC := rLaserTemp_ChB_degC;
ELSIF xT6_ChC_Valid THEN
    iT6_VoteMode := 1;
    rT6_RawTarget_degC := rLaserTemp_ChC_degC;
ELSE
    iT6_VoteMode := 0;
    rT6_RawTarget_degC := 45.00;
END_IF;

(* Step 6.6: Bumpless rate-limited transition on mode degradation/recovery *)
rTmpDiff := rT6_RawTarget_degC - rT6_PrevVoted_degC;
IF rTmpDiff > 1.500 THEN
    rVotedLaserTemp_degC := rT6_PrevVoted_degC + 1.500;
ELSIF rTmpDiff < -1.500 THEN
    rVotedLaserTemp_degC := rT6_PrevVoted_degC - 1.500;
ELSE
    rVotedLaserTemp_degC := rT6_RawTarget_degC;
END_IF;
rT6_PrevVoted_degC := rVotedLaserTemp_degC;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION              *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - C*x[k] - D*u[k])        *)
(* ============================================================================ *)

(* --- 2.1 First-Principles EV Stator Copper & Laser Physics Pre-Calculations --- *)
(* Temperature-compensated copper flat-wire elastic springback model [deg] *)
rSpringbackComp_deg := 1.85 + 0.0142 * (rWireTemp_degC - 22.0) + 0.0028 * rWireTensionMeas_N;
IF rSpringbackComp_deg < 0.50 THEN rSpringbackComp_deg := 0.50; END_IF;
IF rSpringbackComp_deg > 6.50 THEN rSpringbackComp_deg := 6.50; END_IF;

(* Dual-Head CO2 (10.6 um) & Pulsed Fiber (1064 nm) Fluence Energy Density [J/cm2] *)
IF rLaserScanVel_mms > 50.0 THEN
    (* Effective CO2 spot dia = 0.28 mm (0.028 cm); scan vel in cm/s = 0.1 * mm/s *)
    rCO2Fluence_Jcm2 := rVotedLaserPower_W / ((0.1 * rLaserScanVel_mms) * 0.028 * 3.14159);
    (* Effective Fiber spot dia = 0.08 mm (0.008 cm) *)
    rFiberFluence_Jcm2 := rFiberLaserPowerMeas_W / ((0.1 * rLaserScanVel_mms) * 0.008 * 3.14159);
ELSE
    rCO2Fluence_Jcm2 := 0.0;
    rFiberFluence_Jcm2 := 0.0;
END_IF;

(* 48-Slot Dual-Stage Axial Insertion Press Contact Stiffness dF/dz [kN/mm] *)
rTmpDiff := rPressRamPosMeas_mm - rPrevPressPos_mm;
IF ABS(rTmpDiff) > 0.015 THEN
    rSlotLinerStiffness_kNmm := (rVotedPressForce_kN - rPrevPressForce_kN) / rTmpDiff;
ELSE
    rSlotLinerStiffness_kNmm := 0.85 * rSlotLinerStiffness_kNmm;
END_IF;
IF rSlotLinerStiffness_kNmm < -20.0 THEN rSlotLinerStiffness_kNmm := -20.0; END_IF;
IF rSlotLinerStiffness_kNmm > 35.0 THEN rSlotLinerStiffness_kNmm := 35.0; END_IF;
rPrevPressPos_mm := rPressRamPosMeas_mm;
rPrevPressForce_kN := rVotedPressForce_kN;

(* --- 2.2 Assemble 8-Element Physical Measurement Vector y_meas[k] --- *)
aMeasY[1] := rWireTensionMeas_N;
aMeasY[2] := rVotedMandrelPos_deg - rSpringbackComp_deg;
aMeasY[3] := 24.0 + (0.68 * rVotedLaserPower_W) + (0.45 * rFiberLaserPowerMeas_W) - (0.04 * rExtractFlowMeas_m3h);
aMeasY[4] := 100.0 * (1.0 - (rCuResidueIndex_pct / 100.0)) * 0.92;
aMeasY[5] := rExtractFlowMeas_m3h;
aMeasY[6] := rPressRamPosMeas_mm;
aMeasY[7] := rVotedPressForce_kN;
aMeasY[8] := rVotedPinTipZ_um;

(* --- 2.3 Explicit Unrolled Measurement Prediction: y_hat[k] = C*x[k] + D*u[k] --- *)
aPredY[1] := ((aMatC[1, 1] * aStateX[1]) + (aMatC[1, 2] * aStateX[2]) + (aMatC[1, 3] * aStateX[3]) + (aMatC[1, 4] * aStateX[4]) + (aMatC[1, 5] * aStateX[5]) + (aMatC[1, 6] * aStateX[6]) + (aMatC[1, 7] * aStateX[7]) + (aMatC[1, 8] * aStateX[8])) + ((aMatD[1, 1] * aControlU[1]) + (aMatD[1, 2] * aControlU[2]) + (aMatD[1, 3] * aControlU[3]) + (aMatD[1, 4] * aControlU[4]) + (aMatD[1, 5] * aControlU[5]) + (aMatD[1, 6] * aControlU[6]));
aPredY[2] := ((aMatC[2, 1] * aStateX[1]) + (aMatC[2, 2] * aStateX[2]) + (aMatC[2, 3] * aStateX[3]) + (aMatC[2, 4] * aStateX[4]) + (aMatC[2, 5] * aStateX[5]) + (aMatC[2, 6] * aStateX[6]) + (aMatC[2, 7] * aStateX[7]) + (aMatC[2, 8] * aStateX[8])) + ((aMatD[2, 1] * aControlU[1]) + (aMatD[2, 2] * aControlU[2]) + (aMatD[2, 3] * aControlU[3]) + (aMatD[2, 4] * aControlU[4]) + (aMatD[2, 5] * aControlU[5]) + (aMatD[2, 6] * aControlU[6]));
aPredY[3] := ((aMatC[3, 1] * aStateX[1]) + (aMatC[3, 2] * aStateX[2]) + (aMatC[3, 3] * aStateX[3]) + (aMatC[3, 4] * aStateX[4]) + (aMatC[3, 5] * aStateX[5]) + (aMatC[3, 6] * aStateX[6]) + (aMatC[3, 7] * aStateX[7]) + (aMatC[3, 8] * aStateX[8])) + ((aMatD[3, 1] * aControlU[1]) + (aMatD[3, 2] * aControlU[2]) + (aMatD[3, 3] * aControlU[3]) + (aMatD[3, 4] * aControlU[4]) + (aMatD[3, 5] * aControlU[5]) + (aMatD[3, 6] * aControlU[6]));
aPredY[4] := ((aMatC[4, 1] * aStateX[1]) + (aMatC[4, 2] * aStateX[2]) + (aMatC[4, 3] * aStateX[3]) + (aMatC[4, 4] * aStateX[4]) + (aMatC[4, 5] * aStateX[5]) + (aMatC[4, 6] * aStateX[6]) + (aMatC[4, 7] * aStateX[7]) + (aMatC[4, 8] * aStateX[8])) + ((aMatD[4, 1] * aControlU[1]) + (aMatD[4, 2] * aControlU[2]) + (aMatD[4, 3] * aControlU[3]) + (aMatD[4, 4] * aControlU[4]) + (aMatD[4, 5] * aControlU[5]) + (aMatD[4, 6] * aControlU[6]));
aPredY[5] := ((aMatC[5, 1] * aStateX[1]) + (aMatC[5, 2] * aStateX[2]) + (aMatC[5, 3] * aStateX[3]) + (aMatC[5, 4] * aStateX[4]) + (aMatC[5, 5] * aStateX[5]) + (aMatC[5, 6] * aStateX[6]) + (aMatC[5, 7] * aStateX[7]) + (aMatC[5, 8] * aStateX[8])) + ((aMatD[5, 1] * aControlU[1]) + (aMatD[5, 2] * aControlU[2]) + (aMatD[5, 3] * aControlU[3]) + (aMatD[5, 4] * aControlU[4]) + (aMatD[5, 5] * aControlU[5]) + (aMatD[5, 6] * aControlU[6]));
aPredY[6] := ((aMatC[6, 1] * aStateX[1]) + (aMatC[6, 2] * aStateX[2]) + (aMatC[6, 3] * aStateX[3]) + (aMatC[6, 4] * aStateX[4]) + (aMatC[6, 5] * aStateX[5]) + (aMatC[6, 6] * aStateX[6]) + (aMatC[6, 7] * aStateX[7]) + (aMatC[6, 8] * aStateX[8])) + ((aMatD[6, 1] * aControlU[1]) + (aMatD[6, 2] * aControlU[2]) + (aMatD[6, 3] * aControlU[3]) + (aMatD[6, 4] * aControlU[4]) + (aMatD[6, 5] * aControlU[5]) + (aMatD[6, 6] * aControlU[6]));
aPredY[7] := ((aMatC[7, 1] * aStateX[1]) + (aMatC[7, 2] * aStateX[2]) + (aMatC[7, 3] * aStateX[3]) + (aMatC[7, 4] * aStateX[4]) + (aMatC[7, 5] * aStateX[5]) + (aMatC[7, 6] * aStateX[6]) + (aMatC[7, 7] * aStateX[7]) + (aMatC[7, 8] * aStateX[8])) + ((aMatD[7, 1] * aControlU[1]) + (aMatD[7, 2] * aControlU[2]) + (aMatD[7, 3] * aControlU[3]) + (aMatD[7, 4] * aControlU[4]) + (aMatD[7, 5] * aControlU[5]) + (aMatD[7, 6] * aControlU[6]));
aPredY[8] := ((aMatC[8, 1] * aStateX[1]) + (aMatC[8, 2] * aStateX[2]) + (aMatC[8, 3] * aStateX[3]) + (aMatC[8, 4] * aStateX[4]) + (aMatC[8, 5] * aStateX[5]) + (aMatC[8, 6] * aStateX[6]) + (aMatC[8, 7] * aStateX[7]) + (aMatC[8, 8] * aStateX[8])) + ((aMatD[8, 1] * aControlU[1]) + (aMatD[8, 2] * aControlU[2]) + (aMatD[8, 3] * aControlU[3]) + (aMatD[8, 4] * aControlU[4]) + (aMatD[8, 5] * aControlU[5]) + (aMatD[8, 6] * aControlU[6]));

(* --- 2.4 Innovation Residual Computation & L2 Norm --- *)
aInnovErr[1] := aMeasY[1] - aPredY[1];
aInnovErr[2] := aMeasY[2] - aPredY[2];
aInnovErr[3] := aMeasY[3] - aPredY[3];
aInnovErr[4] := aMeasY[4] - aPredY[4];
aInnovErr[5] := aMeasY[5] - aPredY[5];
aInnovErr[6] := aMeasY[6] - aPredY[6];
aInnovErr[7] := aMeasY[7] - aPredY[7];
aInnovErr[8] := aMeasY[8] - aPredY[8];
rObserverResidualNorm := SQRT((aInnovErr[1] * aInnovErr[1] * 0.01) + (aInnovErr[2] * aInnovErr[2] * 0.01) + (aInnovErr[3] * aInnovErr[3] * 0.01) + (aInnovErr[4] * aInnovErr[4] * 0.01) + (aInnovErr[5] * aInnovErr[5] * 0.01) + (aInnovErr[6] * aInnovErr[6] * 0.01) + (aInnovErr[7] * aInnovErr[7] * 0.01) + (aInnovErr[8] * aInnovErr[8] * 0.01));
IF rObserverResidualNorm > 45.0 THEN
    xObserverDiverged := TRUE;
ELSE
    xObserverDiverged := FALSE;
END_IF;

(* --- 2.5 Explicit Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] + L*e[k] --- *)
(* Propagate x1: Wire Straightening & Feed Tension [N] *)
aStateX_Next[1] := ((aMatA[1, 1] * aStateX[1]) + (aMatA[1, 2] * aStateX[2]) + (aMatA[1, 3] * aStateX[3]) + (aMatA[1, 4] * aStateX[4]) + (aMatA[1, 5] * aStateX[5]) + (aMatA[1, 6] * aStateX[6]) + (aMatA[1, 7] * aStateX[7]) + (aMatA[1, 8] * aStateX[8])) + ((aMatB[1, 1] * aControlU[1]) + (aMatB[1, 2] * aControlU[2]) + (aMatB[1, 3] * aControlU[3]) + (aMatB[1, 4] * aControlU[4]) + (aMatB[1, 5] * aControlU[5]) + (aMatB[1, 6] * aControlU[6])) + ((aMatL[1, 1] * aInnovErr[1]) + (aMatL[1, 2] * aInnovErr[2]) + (aMatL[1, 3] * aInnovErr[3]) + (aMatL[1, 4] * aInnovErr[4]) + (aMatL[1, 5] * aInnovErr[5]) + (aMatL[1, 6] * aInnovErr[6]) + (aMatL[1, 7] * aInnovErr[7]) + (aMatL[1, 8] * aInnovErr[8]));
(* Propagate x2: Residual 3D Crown Bend Angle [deg] *)
aStateX_Next[2] := ((aMatA[2, 1] * aStateX[1]) + (aMatA[2, 2] * aStateX[2]) + (aMatA[2, 3] * aStateX[3]) + (aMatA[2, 4] * aStateX[4]) + (aMatA[2, 5] * aStateX[5]) + (aMatA[2, 6] * aStateX[6]) + (aMatA[2, 7] * aStateX[7]) + (aMatA[2, 8] * aStateX[8])) + ((aMatB[2, 1] * aControlU[1]) + (aMatB[2, 2] * aControlU[2]) + (aMatB[2, 3] * aControlU[3]) + (aMatB[2, 4] * aControlU[4]) + (aMatB[2, 5] * aControlU[5]) + (aMatB[2, 6] * aControlU[6])) + ((aMatL[2, 1] * aInnovErr[1]) + (aMatL[2, 2] * aInnovErr[2]) + (aMatL[2, 3] * aInnovErr[3]) + (aMatL[2, 4] * aInnovErr[4]) + (aMatL[2, 5] * aInnovErr[5]) + (aMatL[2, 6] * aInnovErr[6]) + (aMatL[2, 7] * aInnovErr[7]) + (aMatL[2, 8] * aInnovErr[8]));
(* Propagate x3: Laser Ablation Interface Thermal State [deg C] *)
aStateX_Next[3] := ((aMatA[3, 1] * aStateX[1]) + (aMatA[3, 2] * aStateX[2]) + (aMatA[3, 3] * aStateX[3]) + (aMatA[3, 4] * aStateX[4]) + (aMatA[3, 5] * aStateX[5]) + (aMatA[3, 6] * aStateX[6]) + (aMatA[3, 7] * aStateX[7]) + (aMatA[3, 8] * aStateX[8])) + ((aMatB[3, 1] * aControlU[1]) + (aMatB[3, 2] * aControlU[2]) + (aMatB[3, 3] * aControlU[3]) + (aMatB[3, 4] * aControlU[4]) + (aMatB[3, 5] * aControlU[5]) + (aMatB[3, 6] * aControlU[6])) + ((aMatL[3, 1] * aInnovErr[1]) + (aMatL[3, 2] * aInnovErr[2]) + (aMatL[3, 3] * aInnovErr[3]) + (aMatL[3, 4] * aInnovErr[4]) + (aMatL[3, 5] * aInnovErr[5]) + (aMatL[3, 6] * aInnovErr[6]) + (aMatL[3, 7] * aInnovErr[7]) + (aMatL[3, 8] * aInnovErr[8]));
(* Propagate x4: Enamel Ablation & Copper Polish Depth [um] *)
aStateX_Next[4] := ((aMatA[4, 1] * aStateX[1]) + (aMatA[4, 2] * aStateX[2]) + (aMatA[4, 3] * aStateX[3]) + (aMatA[4, 4] * aStateX[4]) + (aMatA[4, 5] * aStateX[5]) + (aMatA[4, 6] * aStateX[6]) + (aMatA[4, 7] * aStateX[7]) + (aMatA[4, 8] * aStateX[8])) + ((aMatB[4, 1] * aControlU[1]) + (aMatB[4, 2] * aControlU[2]) + (aMatB[4, 3] * aControlU[3]) + (aMatB[4, 4] * aControlU[4]) + (aMatB[4, 5] * aControlU[5]) + (aMatB[4, 6] * aControlU[6])) + ((aMatL[4, 1] * aInnovErr[1]) + (aMatL[4, 2] * aInnovErr[2]) + (aMatL[4, 3] * aInnovErr[3]) + (aMatL[4, 4] * aInnovErr[4]) + (aMatL[4, 5] * aInnovErr[5]) + (aMatL[4, 6] * aInnovErr[6]) + (aMatL[4, 7] * aInnovErr[7]) + (aMatL[4, 8] * aInnovErr[8]));
(* Propagate x5: Fume & Cross-Jet Extraction Airflow [m3/h] *)
aStateX_Next[5] := ((aMatA[5, 1] * aStateX[1]) + (aMatA[5, 2] * aStateX[2]) + (aMatA[5, 3] * aStateX[3]) + (aMatA[5, 4] * aStateX[4]) + (aMatA[5, 5] * aStateX[5]) + (aMatA[5, 6] * aStateX[6]) + (aMatA[5, 7] * aStateX[7]) + (aMatA[5, 8] * aStateX[8])) + ((aMatB[5, 1] * aControlU[1]) + (aMatB[5, 2] * aControlU[2]) + (aMatB[5, 3] * aControlU[3]) + (aMatB[5, 4] * aControlU[4]) + (aMatB[5, 5] * aControlU[5]) + (aMatB[5, 6] * aControlU[6])) + ((aMatL[5, 1] * aInnovErr[1]) + (aMatL[5, 2] * aInnovErr[2]) + (aMatL[5, 3] * aInnovErr[3]) + (aMatL[5, 4] * aInnovErr[4]) + (aMatL[5, 5] * aInnovErr[5]) + (aMatL[5, 6] * aInnovErr[6]) + (aMatL[5, 7] * aInnovErr[7]) + (aMatL[5, 8] * aInnovErr[8]));
(* Propagate x6: 80 kN Insertion Press Ram Position [mm] *)
aStateX_Next[6] := ((aMatA[6, 1] * aStateX[1]) + (aMatA[6, 2] * aStateX[2]) + (aMatA[6, 3] * aStateX[3]) + (aMatA[6, 4] * aStateX[4]) + (aMatA[6, 5] * aStateX[5]) + (aMatA[6, 6] * aStateX[6]) + (aMatA[6, 7] * aStateX[7]) + (aMatA[6, 8] * aStateX[8])) + ((aMatB[6, 1] * aControlU[1]) + (aMatB[6, 2] * aControlU[2]) + (aMatB[6, 3] * aControlU[3]) + (aMatB[6, 4] * aControlU[4]) + (aMatB[6, 5] * aControlU[5]) + (aMatB[6, 6] * aControlU[6])) + ((aMatL[6, 1] * aInnovErr[1]) + (aMatL[6, 2] * aInnovErr[2]) + (aMatL[6, 3] * aInnovErr[3]) + (aMatL[6, 4] * aInnovErr[4]) + (aMatL[6, 5] * aInnovErr[5]) + (aMatL[6, 6] * aInnovErr[6]) + (aMatL[6, 7] * aInnovErr[7]) + (aMatL[6, 8] * aInnovErr[8]));
(* Propagate x7: Axial Stator Slot Insertion Force [kN] *)
aStateX_Next[7] := ((aMatA[7, 1] * aStateX[1]) + (aMatA[7, 2] * aStateX[2]) + (aMatA[7, 3] * aStateX[3]) + (aMatA[7, 4] * aStateX[4]) + (aMatA[7, 5] * aStateX[5]) + (aMatA[7, 6] * aStateX[6]) + (aMatA[7, 7] * aStateX[7]) + (aMatA[7, 8] * aStateX[8])) + ((aMatB[7, 1] * aControlU[1]) + (aMatB[7, 2] * aControlU[2]) + (aMatB[7, 3] * aControlU[3]) + (aMatB[7, 4] * aControlU[4]) + (aMatB[7, 5] * aControlU[5]) + (aMatB[7, 6] * aControlU[6])) + ((aMatL[7, 1] * aInnovErr[1]) + (aMatL[7, 2] * aInnovErr[2]) + (aMatL[7, 3] * aInnovErr[3]) + (aMatL[7, 4] * aInnovErr[4]) + (aMatL[7, 5] * aInnovErr[5]) + (aMatL[7, 6] * aInnovErr[6]) + (aMatL[7, 7] * aInnovErr[7]) + (aMatL[7, 8] * aInnovErr[8]));
(* Propagate x8: Pin-Tip Coplanarity & Seam Alignment Error [um] *)
aStateX_Next[8] := ((aMatA[8, 1] * aStateX[1]) + (aMatA[8, 2] * aStateX[2]) + (aMatA[8, 3] * aStateX[3]) + (aMatA[8, 4] * aStateX[4]) + (aMatA[8, 5] * aStateX[5]) + (aMatA[8, 6] * aStateX[6]) + (aMatA[8, 7] * aStateX[7]) + (aMatA[8, 8] * aStateX[8])) + ((aMatB[8, 1] * aControlU[1]) + (aMatB[8, 2] * aControlU[2]) + (aMatB[8, 3] * aControlU[3]) + (aMatB[8, 4] * aControlU[4]) + (aMatB[8, 5] * aControlU[5]) + (aMatB[8, 6] * aControlU[6])) + ((aMatL[8, 1] * aInnovErr[1]) + (aMatL[8, 2] * aInnovErr[2]) + (aMatL[8, 3] * aInnovErr[3]) + (aMatL[8, 4] * aInnovErr[4]) + (aMatL[8, 5] * aInnovErr[5]) + (aMatL[8, 6] * aInnovErr[6]) + (aMatL[8, 7] * aInnovErr[7]) + (aMatL[8, 8] * aInnovErr[8]));

(* --- 2.6 Physical State Envelope Clamping & Commit x[k] := x[k+1] --- *)
IF aStateX_Next[1] < 0.00 THEN aStateX_Next[1] := 0.00; ELSIF aStateX_Next[1] > 320.00 THEN aStateX_Next[1] := 320.00; END_IF;
aStateX[1] := aStateX_Next[1];
IF aStateX_Next[2] < -15.00 THEN aStateX_Next[2] := -15.00; ELSIF aStateX_Next[2] > 90.00 THEN aStateX_Next[2] := 90.00; END_IF;
aStateX[2] := aStateX_Next[2];
IF aStateX_Next[3] < 15.00 THEN aStateX_Next[3] := 15.00; ELSIF aStateX_Next[3] > 650.00 THEN aStateX_Next[3] := 650.00; END_IF;
aStateX[3] := aStateX_Next[3];
IF aStateX_Next[4] < 0.00 THEN aStateX_Next[4] := 0.00; ELSIF aStateX_Next[4] > 140.00 THEN aStateX_Next[4] := 140.00; END_IF;
aStateX[4] := aStateX_Next[4];
IF aStateX_Next[5] < 0.00 THEN aStateX_Next[5] := 0.00; ELSIF aStateX_Next[5] > 1800.00 THEN aStateX_Next[5] := 1800.00; END_IF;
aStateX[5] := aStateX_Next[5];
IF aStateX_Next[6] < -10.00 THEN aStateX_Next[6] := -10.00; ELSIF aStateX_Next[6] > 180.00 THEN aStateX_Next[6] := 180.00; END_IF;
aStateX[6] := aStateX_Next[6];
IF aStateX_Next[7] < -5.00 THEN aStateX_Next[7] := -5.00; ELSIF aStateX_Next[7] > 95.00 THEN aStateX_Next[7] := 95.00; END_IF;
aStateX[7] := aStateX_Next[7];
IF aStateX_Next[8] < -250.00 THEN aStateX_Next[8] := -250.00; ELSIF aStateX_Next[8] > 250.00 THEN aStateX_Next[8] := 250.00; END_IF;
aStateX[8] := aStateX_Next[8];

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 HORIZON)                     *)
(*          UNROLLED 2-SWEEP PGD, ADJOINT GRADIENT & ACTUATOR SLEW LIMITS       *)
(* ============================================================================ *)

(* --- 3.1 Dynamic Target Reference Vector x_ref & Feedforward u_ref --- *)
aMPC_Xref[1] := rTargetWireTension_N;
aMPC_Xref[2] := rTargetCrownAngle_deg;
aMPC_Xref[3] := rTargetAblationTemp_degC;
aMPC_Xref[4] := rTargetAblationDepth_um;
aMPC_Xref[5] := rTargetExtractFlow_m3h;
aMPC_Xref[6] := rTargetPressTargetPos_mm;
aMPC_Xref[7] := rTargetInsertForceMax_kN;
aMPC_Xref[8] := 0.0;

IF iPackMLState = 6 THEN
    IF (iExecSubStep >= 20) AND (iExecSubStep <= 40) THEN
        (* Forming & 3D Crowning Phase *)
        aMPC_Uref[1] := 18.5; aMPC_Uref[2] := rTargetCrownAngle_deg + rSpringbackComp_deg;
        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;
        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 35.0;
    ELSIF (iExecSubStep >= 50) AND (iExecSubStep <= 90) THEN
        (* Dual-Head CO2 + Fiber Laser Insulation Ablation Phase < 50 ms/pin *)
        aMPC_Uref[1] := 6.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;
        aMPC_Uref[3] := 320.0; aMPC_Uref[4] := 195.0;
        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 85.0;
    ELSIF (iExecSubStep >= 120) AND (iExecSubStep <= 150) THEN
        (* 48-Slot 80 kN Dual-Stage Axial Insertion Phase *)
        aMPC_Uref[1] := 2.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;
        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;
        IF iExecSubStep = 120 THEN aMPC_Uref[5] := 145.0; ELSE aMPC_Uref[5] := 38.0; END_IF;
        aMPC_Uref[6] := 45.0;
    ELSE
        aMPC_Uref[1] := 4.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;
        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;
        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 30.0;
    END_IF;
ELSE
    aMPC_Uref[1] := 0.0; aMPC_Uref[2] := 30.0; aMPC_Uref[3] := 0.0;
    aMPC_Uref[4] := 0.0; aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 15.0;
END_IF;

(* --- 3.2 Warm-Start Horizon Shift u_plan[k] := u_plan[k+1] --- *)
aMPC_PlanU[0, 1] := aMPC_PlanU[1, 1];
aMPC_PlanU[0, 2] := aMPC_PlanU[1, 2];
aMPC_PlanU[0, 3] := aMPC_PlanU[1, 3];
aMPC_PlanU[0, 4] := aMPC_PlanU[1, 4];
aMPC_PlanU[0, 5] := aMPC_PlanU[1, 5];
aMPC_PlanU[0, 6] := aMPC_PlanU[1, 6];
aMPC_PlanU[1, 1] := aMPC_PlanU[2, 1];
aMPC_PlanU[1, 2] := aMPC_PlanU[2, 2];
aMPC_PlanU[1, 3] := aMPC_PlanU[2, 3];
aMPC_PlanU[1, 4] := aMPC_PlanU[2, 4];
aMPC_PlanU[1, 5] := aMPC_PlanU[2, 5];
aMPC_PlanU[1, 6] := aMPC_PlanU[2, 6];
aMPC_PlanU[2, 1] := aMPC_PlanU[3, 1];
aMPC_PlanU[2, 2] := aMPC_PlanU[3, 2];
aMPC_PlanU[2, 3] := aMPC_PlanU[3, 3];
aMPC_PlanU[2, 4] := aMPC_PlanU[3, 4];
aMPC_PlanU[2, 5] := aMPC_PlanU[3, 5];
aMPC_PlanU[2, 6] := aMPC_PlanU[3, 6];
aMPC_PlanU[3, 1] := aMPC_PlanU[4, 1];
aMPC_PlanU[3, 2] := aMPC_PlanU[4, 2];
aMPC_PlanU[3, 3] := aMPC_PlanU[4, 3];
aMPC_PlanU[3, 4] := aMPC_PlanU[4, 4];
aMPC_PlanU[3, 5] := aMPC_PlanU[4, 5];
aMPC_PlanU[3, 6] := aMPC_PlanU[4, 6];
aMPC_PlanU[4, 1] := aMPC_PlanU[5, 1];
aMPC_PlanU[4, 2] := aMPC_PlanU[5, 2];
aMPC_PlanU[4, 3] := aMPC_PlanU[5, 3];
aMPC_PlanU[4, 4] := aMPC_PlanU[5, 4];
aMPC_PlanU[4, 5] := aMPC_PlanU[5, 5];
aMPC_PlanU[4, 6] := aMPC_PlanU[5, 6];
aMPC_PlanU[5, 1] := aMPC_PlanU[6, 1];
aMPC_PlanU[5, 2] := aMPC_PlanU[6, 2];
aMPC_PlanU[5, 3] := aMPC_PlanU[6, 3];
aMPC_PlanU[5, 4] := aMPC_PlanU[6, 4];
aMPC_PlanU[5, 5] := aMPC_PlanU[6, 5];
aMPC_PlanU[5, 6] := aMPC_PlanU[6, 6];
aMPC_PlanU[6, 1] := aMPC_PlanU[7, 1];
aMPC_PlanU[6, 2] := aMPC_PlanU[7, 2];
aMPC_PlanU[6, 3] := aMPC_PlanU[7, 3];
aMPC_PlanU[6, 4] := aMPC_PlanU[7, 4];
aMPC_PlanU[6, 5] := aMPC_PlanU[7, 5];
aMPC_PlanU[6, 6] := aMPC_PlanU[7, 6];
aMPC_PlanU[7, 1] := aMPC_Uref[1];
aMPC_PlanU[7, 2] := aMPC_Uref[2];
aMPC_PlanU[7, 3] := aMPC_Uref[3];
aMPC_PlanU[7, 4] := aMPC_Uref[4];
aMPC_PlanU[7, 5] := aMPC_Uref[5];
aMPC_PlanU[7, 6] := aMPC_Uref[6];

(* Initialize Prediction Stage k=0 from Observed Cyber-Physical State *)
aMPC_PredX[0, 1] := aStateX[1];
aMPC_PredX[0, 2] := aStateX[2];
aMPC_PredX[0, 3] := aStateX[3];
aMPC_PredX[0, 4] := aStateX[4];
aMPC_PredX[0, 5] := aStateX[5];
aMPC_PredX[0, 6] := aStateX[6];
aMPC_PredX[0, 7] := aStateX[7];
aMPC_PredX[0, 8] := aStateX[8];

(* ======================================================================== *)
(* MPC PGD OPTIMIZATION SWEEP #1 OF 2 (UNROLLED N=8 HORIZON)            *)
(* ======================================================================== *)

(* Sweep 1 Forward Prediction Step k=0 -> k+1=1 *)
aMPC_PredX[1, 1] := ((aMatA[1, 1] * aMPC_PredX[0, 1]) + (aMatA[1, 2] * aMPC_PredX[0, 2]) + (aMatA[1, 3] * aMPC_PredX[0, 3]) + (aMatA[1, 4] * aMPC_PredX[0, 4]) + (aMatA[1, 5] * aMPC_PredX[0, 5]) + (aMatA[1, 6] * aMPC_PredX[0, 6]) + (aMatA[1, 7] * aMPC_PredX[0, 7]) + (aMatA[1, 8] * aMPC_PredX[0, 8])) + ((aMatB[1, 1] * aMPC_PlanU[0, 1]) + (aMatB[1, 2] * aMPC_PlanU[0, 2]) + (aMatB[1, 3] * aMPC_PlanU[0, 3]) + (aMatB[1, 4] * aMPC_PlanU[0, 4]) + (aMatB[1, 5] * aMPC_PlanU[0, 5]) + (aMatB[1, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 2] := ((aMatA[2, 1] * aMPC_PredX[0, 1]) + (aMatA[2, 2] * aMPC_PredX[0, 2]) + (aMatA[2, 3] * aMPC_PredX[0, 3]) + (aMatA[2, 4] * aMPC_PredX[0, 4]) + (aMatA[2, 5] * aMPC_PredX[0, 5]) + (aMatA[2, 6] * aMPC_PredX[0, 6]) + (aMatA[2, 7] * aMPC_PredX[0, 7]) + (aMatA[2, 8] * aMPC_PredX[0, 8])) + ((aMatB[2, 1] * aMPC_PlanU[0, 1]) + (aMatB[2, 2] * aMPC_PlanU[0, 2]) + (aMatB[2, 3] * aMPC_PlanU[0, 3]) + (aMatB[2, 4] * aMPC_PlanU[0, 4]) + (aMatB[2, 5] * aMPC_PlanU[0, 5]) + (aMatB[2, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 3] := ((aMatA[3, 1] * aMPC_PredX[0, 1]) + (aMatA[3, 2] * aMPC_PredX[0, 2]) + (aMatA[3, 3] * aMPC_PredX[0, 3]) + (aMatA[3, 4] * aMPC_PredX[0, 4]) + (aMatA[3, 5] * aMPC_PredX[0, 5]) + (aMatA[3, 6] * aMPC_PredX[0, 6]) + (aMatA[3, 7] * aMPC_PredX[0, 7]) + (aMatA[3, 8] * aMPC_PredX[0, 8])) + ((aMatB[3, 1] * aMPC_PlanU[0, 1]) + (aMatB[3, 2] * aMPC_PlanU[0, 2]) + (aMatB[3, 3] * aMPC_PlanU[0, 3]) + (aMatB[3, 4] * aMPC_PlanU[0, 4]) + (aMatB[3, 5] * aMPC_PlanU[0, 5]) + (aMatB[3, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 4] := ((aMatA[4, 1] * aMPC_PredX[0, 1]) + (aMatA[4, 2] * aMPC_PredX[0, 2]) + (aMatA[4, 3] * aMPC_PredX[0, 3]) + (aMatA[4, 4] * aMPC_PredX[0, 4]) + (aMatA[4, 5] * aMPC_PredX[0, 5]) + (aMatA[4, 6] * aMPC_PredX[0, 6]) + (aMatA[4, 7] * aMPC_PredX[0, 7]) + (aMatA[4, 8] * aMPC_PredX[0, 8])) + ((aMatB[4, 1] * aMPC_PlanU[0, 1]) + (aMatB[4, 2] * aMPC_PlanU[0, 2]) + (aMatB[4, 3] * aMPC_PlanU[0, 3]) + (aMatB[4, 4] * aMPC_PlanU[0, 4]) + (aMatB[4, 5] * aMPC_PlanU[0, 5]) + (aMatB[4, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 5] := ((aMatA[5, 1] * aMPC_PredX[0, 1]) + (aMatA[5, 2] * aMPC_PredX[0, 2]) + (aMatA[5, 3] * aMPC_PredX[0, 3]) + (aMatA[5, 4] * aMPC_PredX[0, 4]) + (aMatA[5, 5] * aMPC_PredX[0, 5]) + (aMatA[5, 6] * aMPC_PredX[0, 6]) + (aMatA[5, 7] * aMPC_PredX[0, 7]) + (aMatA[5, 8] * aMPC_PredX[0, 8])) + ((aMatB[5, 1] * aMPC_PlanU[0, 1]) + (aMatB[5, 2] * aMPC_PlanU[0, 2]) + (aMatB[5, 3] * aMPC_PlanU[0, 3]) + (aMatB[5, 4] * aMPC_PlanU[0, 4]) + (aMatB[5, 5] * aMPC_PlanU[0, 5]) + (aMatB[5, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 6] := ((aMatA[6, 1] * aMPC_PredX[0, 1]) + (aMatA[6, 2] * aMPC_PredX[0, 2]) + (aMatA[6, 3] * aMPC_PredX[0, 3]) + (aMatA[6, 4] * aMPC_PredX[0, 4]) + (aMatA[6, 5] * aMPC_PredX[0, 5]) + (aMatA[6, 6] * aMPC_PredX[0, 6]) + (aMatA[6, 7] * aMPC_PredX[0, 7]) + (aMatA[6, 8] * aMPC_PredX[0, 8])) + ((aMatB[6, 1] * aMPC_PlanU[0, 1]) + (aMatB[6, 2] * aMPC_PlanU[0, 2]) + (aMatB[6, 3] * aMPC_PlanU[0, 3]) + (aMatB[6, 4] * aMPC_PlanU[0, 4]) + (aMatB[6, 5] * aMPC_PlanU[0, 5]) + (aMatB[6, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 7] := ((aMatA[7, 1] * aMPC_PredX[0, 1]) + (aMatA[7, 2] * aMPC_PredX[0, 2]) + (aMatA[7, 3] * aMPC_PredX[0, 3]) + (aMatA[7, 4] * aMPC_PredX[0, 4]) + (aMatA[7, 5] * aMPC_PredX[0, 5]) + (aMatA[7, 6] * aMPC_PredX[0, 6]) + (aMatA[7, 7] * aMPC_PredX[0, 7]) + (aMatA[7, 8] * aMPC_PredX[0, 8])) + ((aMatB[7, 1] * aMPC_PlanU[0, 1]) + (aMatB[7, 2] * aMPC_PlanU[0, 2]) + (aMatB[7, 3] * aMPC_PlanU[0, 3]) + (aMatB[7, 4] * aMPC_PlanU[0, 4]) + (aMatB[7, 5] * aMPC_PlanU[0, 5]) + (aMatB[7, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 8] := ((aMatA[8, 1] * aMPC_PredX[0, 1]) + (aMatA[8, 2] * aMPC_PredX[0, 2]) + (aMatA[8, 3] * aMPC_PredX[0, 3]) + (aMatA[8, 4] * aMPC_PredX[0, 4]) + (aMatA[8, 5] * aMPC_PredX[0, 5]) + (aMatA[8, 6] * aMPC_PredX[0, 6]) + (aMatA[8, 7] * aMPC_PredX[0, 7]) + (aMatA[8, 8] * aMPC_PredX[0, 8])) + ((aMatB[8, 1] * aMPC_PlanU[0, 1]) + (aMatB[8, 2] * aMPC_PlanU[0, 2]) + (aMatB[8, 3] * aMPC_PlanU[0, 3]) + (aMatB[8, 4] * aMPC_PlanU[0, 4]) + (aMatB[8, 5] * aMPC_PlanU[0, 5]) + (aMatB[8, 6] * aMPC_PlanU[0, 6]));

(* Sweep 1 Forward Prediction Step k=1 -> k+1=2 *)
aMPC_PredX[2, 1] := ((aMatA[1, 1] * aMPC_PredX[1, 1]) + (aMatA[1, 2] * aMPC_PredX[1, 2]) + (aMatA[1, 3] * aMPC_PredX[1, 3]) + (aMatA[1, 4] * aMPC_PredX[1, 4]) + (aMatA[1, 5] * aMPC_PredX[1, 5]) + (aMatA[1, 6] * aMPC_PredX[1, 6]) + (aMatA[1, 7] * aMPC_PredX[1, 7]) + (aMatA[1, 8] * aMPC_PredX[1, 8])) + ((aMatB[1, 1] * aMPC_PlanU[1, 1]) + (aMatB[1, 2] * aMPC_PlanU[1, 2]) + (aMatB[1, 3] * aMPC_PlanU[1, 3]) + (aMatB[1, 4] * aMPC_PlanU[1, 4]) + (aMatB[1, 5] * aMPC_PlanU[1, 5]) + (aMatB[1, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 2] := ((aMatA[2, 1] * aMPC_PredX[1, 1]) + (aMatA[2, 2] * aMPC_PredX[1, 2]) + (aMatA[2, 3] * aMPC_PredX[1, 3]) + (aMatA[2, 4] * aMPC_PredX[1, 4]) + (aMatA[2, 5] * aMPC_PredX[1, 5]) + (aMatA[2, 6] * aMPC_PredX[1, 6]) + (aMatA[2, 7] * aMPC_PredX[1, 7]) + (aMatA[2, 8] * aMPC_PredX[1, 8])) + ((aMatB[2, 1] * aMPC_PlanU[1, 1]) + (aMatB[2, 2] * aMPC_PlanU[1, 2]) + (aMatB[2, 3] * aMPC_PlanU[1, 3]) + (aMatB[2, 4] * aMPC_PlanU[1, 4]) + (aMatB[2, 5] * aMPC_PlanU[1, 5]) + (aMatB[2, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 3] := ((aMatA[3, 1] * aMPC_PredX[1, 1]) + (aMatA[3, 2] * aMPC_PredX[1, 2]) + (aMatA[3, 3] * aMPC_PredX[1, 3]) + (aMatA[3, 4] * aMPC_PredX[1, 4]) + (aMatA[3, 5] * aMPC_PredX[1, 5]) + (aMatA[3, 6] * aMPC_PredX[1, 6]) + (aMatA[3, 7] * aMPC_PredX[1, 7]) + (aMatA[3, 8] * aMPC_PredX[1, 8])) + ((aMatB[3, 1] * aMPC_PlanU[1, 1]) + (aMatB[3, 2] * aMPC_PlanU[1, 2]) + (aMatB[3, 3] * aMPC_PlanU[1, 3]) + (aMatB[3, 4] * aMPC_PlanU[1, 4]) + (aMatB[3, 5] * aMPC_PlanU[1, 5]) + (aMatB[3, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 4] := ((aMatA[4, 1] * aMPC_PredX[1, 1]) + (aMatA[4, 2] * aMPC_PredX[1, 2]) + (aMatA[4, 3] * aMPC_PredX[1, 3]) + (aMatA[4, 4] * aMPC_PredX[1, 4]) + (aMatA[4, 5] * aMPC_PredX[1, 5]) + (aMatA[4, 6] * aMPC_PredX[1, 6]) + (aMatA[4, 7] * aMPC_PredX[1, 7]) + (aMatA[4, 8] * aMPC_PredX[1, 8])) + ((aMatB[4, 1] * aMPC_PlanU[1, 1]) + (aMatB[4, 2] * aMPC_PlanU[1, 2]) + (aMatB[4, 3] * aMPC_PlanU[1, 3]) + (aMatB[4, 4] * aMPC_PlanU[1, 4]) + (aMatB[4, 5] * aMPC_PlanU[1, 5]) + (aMatB[4, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 5] := ((aMatA[5, 1] * aMPC_PredX[1, 1]) + (aMatA[5, 2] * aMPC_PredX[1, 2]) + (aMatA[5, 3] * aMPC_PredX[1, 3]) + (aMatA[5, 4] * aMPC_PredX[1, 4]) + (aMatA[5, 5] * aMPC_PredX[1, 5]) + (aMatA[5, 6] * aMPC_PredX[1, 6]) + (aMatA[5, 7] * aMPC_PredX[1, 7]) + (aMatA[5, 8] * aMPC_PredX[1, 8])) + ((aMatB[5, 1] * aMPC_PlanU[1, 1]) + (aMatB[5, 2] * aMPC_PlanU[1, 2]) + (aMatB[5, 3] * aMPC_PlanU[1, 3]) + (aMatB[5, 4] * aMPC_PlanU[1, 4]) + (aMatB[5, 5] * aMPC_PlanU[1, 5]) + (aMatB[5, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 6] := ((aMatA[6, 1] * aMPC_PredX[1, 1]) + (aMatA[6, 2] * aMPC_PredX[1, 2]) + (aMatA[6, 3] * aMPC_PredX[1, 3]) + (aMatA[6, 4] * aMPC_PredX[1, 4]) + (aMatA[6, 5] * aMPC_PredX[1, 5]) + (aMatA[6, 6] * aMPC_PredX[1, 6]) + (aMatA[6, 7] * aMPC_PredX[1, 7]) + (aMatA[6, 8] * aMPC_PredX[1, 8])) + ((aMatB[6, 1] * aMPC_PlanU[1, 1]) + (aMatB[6, 2] * aMPC_PlanU[1, 2]) + (aMatB[6, 3] * aMPC_PlanU[1, 3]) + (aMatB[6, 4] * aMPC_PlanU[1, 4]) + (aMatB[6, 5] * aMPC_PlanU[1, 5]) + (aMatB[6, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 7] := ((aMatA[7, 1] * aMPC_PredX[1, 1]) + (aMatA[7, 2] * aMPC_PredX[1, 2]) + (aMatA[7, 3] * aMPC_PredX[1, 3]) + (aMatA[7, 4] * aMPC_PredX[1, 4]) + (aMatA[7, 5] * aMPC_PredX[1, 5]) + (aMatA[7, 6] * aMPC_PredX[1, 6]) + (aMatA[7, 7] * aMPC_PredX[1, 7]) + (aMatA[7, 8] * aMPC_PredX[1, 8])) + ((aMatB[7, 1] * aMPC_PlanU[1, 1]) + (aMatB[7, 2] * aMPC_PlanU[1, 2]) + (aMatB[7, 3] * aMPC_PlanU[1, 3]) + (aMatB[7, 4] * aMPC_PlanU[1, 4]) + (aMatB[7, 5] * aMPC_PlanU[1, 5]) + (aMatB[7, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 8] := ((aMatA[8, 1] * aMPC_PredX[1, 1]) + (aMatA[8, 2] * aMPC_PredX[1, 2]) + (aMatA[8, 3] * aMPC_PredX[1, 3]) + (aMatA[8, 4] * aMPC_PredX[1, 4]) + (aMatA[8, 5] * aMPC_PredX[1, 5]) + (aMatA[8, 6] * aMPC_PredX[1, 6]) + (aMatA[8, 7] * aMPC_PredX[1, 7]) + (aMatA[8, 8] * aMPC_PredX[1, 8])) + ((aMatB[8, 1] * aMPC_PlanU[1, 1]) + (aMatB[8, 2] * aMPC_PlanU[1, 2]) + (aMatB[8, 3] * aMPC_PlanU[1, 3]) + (aMatB[8, 4] * aMPC_PlanU[1, 4]) + (aMatB[8, 5] * aMPC_PlanU[1, 5]) + (aMatB[8, 6] * aMPC_PlanU[1, 6]));

(* Sweep 1 Forward Prediction Step k=2 -> k+1=3 *)
aMPC_PredX[3, 1] := ((aMatA[1, 1] * aMPC_PredX[2, 1]) + (aMatA[1, 2] * aMPC_PredX[2, 2]) + (aMatA[1, 3] * aMPC_PredX[2, 3]) + (aMatA[1, 4] * aMPC_PredX[2, 4]) + (aMatA[1, 5] * aMPC_PredX[2, 5]) + (aMatA[1, 6] * aMPC_PredX[2, 6]) + (aMatA[1, 7] * aMPC_PredX[2, 7]) + (aMatA[1, 8] * aMPC_PredX[2, 8])) + ((aMatB[1, 1] * aMPC_PlanU[2, 1]) + (aMatB[1, 2] * aMPC_PlanU[2, 2]) + (aMatB[1, 3] * aMPC_PlanU[2, 3]) + (aMatB[1, 4] * aMPC_PlanU[2, 4]) + (aMatB[1, 5] * aMPC_PlanU[2, 5]) + (aMatB[1, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 2] := ((aMatA[2, 1] * aMPC_PredX[2, 1]) + (aMatA[2, 2] * aMPC_PredX[2, 2]) + (aMatA[2, 3] * aMPC_PredX[2, 3]) + (aMatA[2, 4] * aMPC_PredX[2, 4]) + (aMatA[2, 5] * aMPC_PredX[2, 5]) + (aMatA[2, 6] * aMPC_PredX[2, 6]) + (aMatA[2, 7] * aMPC_PredX[2, 7]) + (aMatA[2, 8] * aMPC_PredX[2, 8])) + ((aMatB[2, 1] * aMPC_PlanU[2, 1]) + (aMatB[2, 2] * aMPC_PlanU[2, 2]) + (aMatB[2, 3] * aMPC_PlanU[2, 3]) + (aMatB[2, 4] * aMPC_PlanU[2, 4]) + (aMatB[2, 5] * aMPC_PlanU[2, 5]) + (aMatB[2, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 3] := ((aMatA[3, 1] * aMPC_PredX[2, 1]) + (aMatA[3, 2] * aMPC_PredX[2, 2]) + (aMatA[3, 3] * aMPC_PredX[2, 3]) + (aMatA[3, 4] * aMPC_PredX[2, 4]) + (aMatA[3, 5] * aMPC_PredX[2, 5]) + (aMatA[3, 6] * aMPC_PredX[2, 6]) + (aMatA[3, 7] * aMPC_PredX[2, 7]) + (aMatA[3, 8] * aMPC_PredX[2, 8])) + ((aMatB[3, 1] * aMPC_PlanU[2, 1]) + (aMatB[3, 2] * aMPC_PlanU[2, 2]) + (aMatB[3, 3] * aMPC_PlanU[2, 3]) + (aMatB[3, 4] * aMPC_PlanU[2, 4]) + (aMatB[3, 5] * aMPC_PlanU[2, 5]) + (aMatB[3, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 4] := ((aMatA[4, 1] * aMPC_PredX[2, 1]) + (aMatA[4, 2] * aMPC_PredX[2, 2]) + (aMatA[4, 3] * aMPC_PredX[2, 3]) + (aMatA[4, 4] * aMPC_PredX[2, 4]) + (aMatA[4, 5] * aMPC_PredX[2, 5]) + (aMatA[4, 6] * aMPC_PredX[2, 6]) + (aMatA[4, 7] * aMPC_PredX[2, 7]) + (aMatA[4, 8] * aMPC_PredX[2, 8])) + ((aMatB[4, 1] * aMPC_PlanU[2, 1]) + (aMatB[4, 2] * aMPC_PlanU[2, 2]) + (aMatB[4, 3] * aMPC_PlanU[2, 3]) + (aMatB[4, 4] * aMPC_PlanU[2, 4]) + (aMatB[4, 5] * aMPC_PlanU[2, 5]) + (aMatB[4, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 5] := ((aMatA[5, 1] * aMPC_PredX[2, 1]) + (aMatA[5, 2] * aMPC_PredX[2, 2]) + (aMatA[5, 3] * aMPC_PredX[2, 3]) + (aMatA[5, 4] * aMPC_PredX[2, 4]) + (aMatA[5, 5] * aMPC_PredX[2, 5]) + (aMatA[5, 6] * aMPC_PredX[2, 6]) + (aMatA[5, 7] * aMPC_PredX[2, 7]) + (aMatA[5, 8] * aMPC_PredX[2, 8])) + ((aMatB[5, 1] * aMPC_PlanU[2, 1]) + (aMatB[5, 2] * aMPC_PlanU[2, 2]) + (aMatB[5, 3] * aMPC_PlanU[2, 3]) + (aMatB[5, 4] * aMPC_PlanU[2, 4]) + (aMatB[5, 5] * aMPC_PlanU[2, 5]) + (aMatB[5, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 6] := ((aMatA[6, 1] * aMPC_PredX[2, 1]) + (aMatA[6, 2] * aMPC_PredX[2, 2]) + (aMatA[6, 3] * aMPC_PredX[2, 3]) + (aMatA[6, 4] * aMPC_PredX[2, 4]) + (aMatA[6, 5] * aMPC_PredX[2, 5]) + (aMatA[6, 6] * aMPC_PredX[2, 6]) + (aMatA[6, 7] * aMPC_PredX[2, 7]) + (aMatA[6, 8] * aMPC_PredX[2, 8])) + ((aMatB[6, 1] * aMPC_PlanU[2, 1]) + (aMatB[6, 2] * aMPC_PlanU[2, 2]) + (aMatB[6, 3] * aMPC_PlanU[2, 3]) + (aMatB[6, 4] * aMPC_PlanU[2, 4]) + (aMatB[6, 5] * aMPC_PlanU[2, 5]) + (aMatB[6, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 7] := ((aMatA[7, 1] * aMPC_PredX[2, 1]) + (aMatA[7, 2] * aMPC_PredX[2, 2]) + (aMatA[7, 3] * aMPC_PredX[2, 3]) + (aMatA[7, 4] * aMPC_PredX[2, 4]) + (aMatA[7, 5] * aMPC_PredX[2, 5]) + (aMatA[7, 6] * aMPC_PredX[2, 6]) + (aMatA[7, 7] * aMPC_PredX[2, 7]) + (aMatA[7, 8] * aMPC_PredX[2, 8])) + ((aMatB[7, 1] * aMPC_PlanU[2, 1]) + (aMatB[7, 2] * aMPC_PlanU[2, 2]) + (aMatB[7, 3] * aMPC_PlanU[2, 3]) + (aMatB[7, 4] * aMPC_PlanU[2, 4]) + (aMatB[7, 5] * aMPC_PlanU[2, 5]) + (aMatB[7, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 8] := ((aMatA[8, 1] * aMPC_PredX[2, 1]) + (aMatA[8, 2] * aMPC_PredX[2, 2]) + (aMatA[8, 3] * aMPC_PredX[2, 3]) + (aMatA[8, 4] * aMPC_PredX[2, 4]) + (aMatA[8, 5] * aMPC_PredX[2, 5]) + (aMatA[8, 6] * aMPC_PredX[2, 6]) + (aMatA[8, 7] * aMPC_PredX[2, 7]) + (aMatA[8, 8] * aMPC_PredX[2, 8])) + ((aMatB[8, 1] * aMPC_PlanU[2, 1]) + (aMatB[8, 2] * aMPC_PlanU[2, 2]) + (aMatB[8, 3] * aMPC_PlanU[2, 3]) + (aMatB[8, 4] * aMPC_PlanU[2, 4]) + (aMatB[8, 5] * aMPC_PlanU[2, 5]) + (aMatB[8, 6] * aMPC_PlanU[2, 6]));

(* Sweep 1 Forward Prediction Step k=3 -> k+1=4 *)
aMPC_PredX[4, 1] := ((aMatA[1, 1] * aMPC_PredX[3, 1]) + (aMatA[1, 2] * aMPC_PredX[3, 2]) + (aMatA[1, 3] * aMPC_PredX[3, 3]) + (aMatA[1, 4] * aMPC_PredX[3, 4]) + (aMatA[1, 5] * aMPC_PredX[3, 5]) + (aMatA[1, 6] * aMPC_PredX[3, 6]) + (aMatA[1, 7] * aMPC_PredX[3, 7]) + (aMatA[1, 8] * aMPC_PredX[3, 8])) + ((aMatB[1, 1] * aMPC_PlanU[3, 1]) + (aMatB[1, 2] * aMPC_PlanU[3, 2]) + (aMatB[1, 3] * aMPC_PlanU[3, 3]) + (aMatB[1, 4] * aMPC_PlanU[3, 4]) + (aMatB[1, 5] * aMPC_PlanU[3, 5]) + (aMatB[1, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 2] := ((aMatA[2, 1] * aMPC_PredX[3, 1]) + (aMatA[2, 2] * aMPC_PredX[3, 2]) + (aMatA[2, 3] * aMPC_PredX[3, 3]) + (aMatA[2, 4] * aMPC_PredX[3, 4]) + (aMatA[2, 5] * aMPC_PredX[3, 5]) + (aMatA[2, 6] * aMPC_PredX[3, 6]) + (aMatA[2, 7] * aMPC_PredX[3, 7]) + (aMatA[2, 8] * aMPC_PredX[3, 8])) + ((aMatB[2, 1] * aMPC_PlanU[3, 1]) + (aMatB[2, 2] * aMPC_PlanU[3, 2]) + (aMatB[2, 3] * aMPC_PlanU[3, 3]) + (aMatB[2, 4] * aMPC_PlanU[3, 4]) + (aMatB[2, 5] * aMPC_PlanU[3, 5]) + (aMatB[2, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 3] := ((aMatA[3, 1] * aMPC_PredX[3, 1]) + (aMatA[3, 2] * aMPC_PredX[3, 2]) + (aMatA[3, 3] * aMPC_PredX[3, 3]) + (aMatA[3, 4] * aMPC_PredX[3, 4]) + (aMatA[3, 5] * aMPC_PredX[3, 5]) + (aMatA[3, 6] * aMPC_PredX[3, 6]) + (aMatA[3, 7] * aMPC_PredX[3, 7]) + (aMatA[3, 8] * aMPC_PredX[3, 8])) + ((aMatB[3, 1] * aMPC_PlanU[3, 1]) + (aMatB[3, 2] * aMPC_PlanU[3, 2]) + (aMatB[3, 3] * aMPC_PlanU[3, 3]) + (aMatB[3, 4] * aMPC_PlanU[3, 4]) + (aMatB[3, 5] * aMPC_PlanU[3, 5]) + (aMatB[3, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 4] := ((aMatA[4, 1] * aMPC_PredX[3, 1]) + (aMatA[4, 2] * aMPC_PredX[3, 2]) + (aMatA[4, 3] * aMPC_PredX[3, 3]) + (aMatA[4, 4] * aMPC_PredX[3, 4]) + (aMatA[4, 5] * aMPC_PredX[3, 5]) + (aMatA[4, 6] * aMPC_PredX[3, 6]) + (aMatA[4, 7] * aMPC_PredX[3, 7]) + (aMatA[4, 8] * aMPC_PredX[3, 8])) + ((aMatB[4, 1] * aMPC_PlanU[3, 1]) + (aMatB[4, 2] * aMPC_PlanU[3, 2]) + (aMatB[4, 3] * aMPC_PlanU[3, 3]) + (aMatB[4, 4] * aMPC_PlanU[3, 4]) + (aMatB[4, 5] * aMPC_PlanU[3, 5]) + (aMatB[4, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 5] := ((aMatA[5, 1] * aMPC_PredX[3, 1]) + (aMatA[5, 2] * aMPC_PredX[3, 2]) + (aMatA[5, 3] * aMPC_PredX[3, 3]) + (aMatA[5, 4] * aMPC_PredX[3, 4]) + (aMatA[5, 5] * aMPC_PredX[3, 5]) + (aMatA[5, 6] * aMPC_PredX[3, 6]) + (aMatA[5, 7] * aMPC_PredX[3, 7]) + (aMatA[5, 8] * aMPC_PredX[3, 8])) + ((aMatB[5, 1] * aMPC_PlanU[3, 1]) + (aMatB[5, 2] * aMPC_PlanU[3, 2]) + (aMatB[5, 3] * aMPC_PlanU[3, 3]) + (aMatB[5, 4] * aMPC_PlanU[3, 4]) + (aMatB[5, 5] * aMPC_PlanU[3, 5]) + (aMatB[5, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 6] := ((aMatA[6, 1] * aMPC_PredX[3, 1]) + (aMatA[6, 2] * aMPC_PredX[3, 2]) + (aMatA[6, 3] * aMPC_PredX[3, 3]) + (aMatA[6, 4] * aMPC_PredX[3, 4]) + (aMatA[6, 5] * aMPC_PredX[3, 5]) + (aMatA[6, 6] * aMPC_PredX[3, 6]) + (aMatA[6, 7] * aMPC_PredX[3, 7]) + (aMatA[6, 8] * aMPC_PredX[3, 8])) + ((aMatB[6, 1] * aMPC_PlanU[3, 1]) + (aMatB[6, 2] * aMPC_PlanU[3, 2]) + (aMatB[6, 3] * aMPC_PlanU[3, 3]) + (aMatB[6, 4] * aMPC_PlanU[3, 4]) + (aMatB[6, 5] * aMPC_PlanU[3, 5]) + (aMatB[6, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 7] := ((aMatA[7, 1] * aMPC_PredX[3, 1]) + (aMatA[7, 2] * aMPC_PredX[3, 2]) + (aMatA[7, 3] * aMPC_PredX[3, 3]) + (aMatA[7, 4] * aMPC_PredX[3, 4]) + (aMatA[7, 5] * aMPC_PredX[3, 5]) + (aMatA[7, 6] * aMPC_PredX[3, 6]) + (aMatA[7, 7] * aMPC_PredX[3, 7]) + (aMatA[7, 8] * aMPC_PredX[3, 8])) + ((aMatB[7, 1] * aMPC_PlanU[3, 1]) + (aMatB[7, 2] * aMPC_PlanU[3, 2]) + (aMatB[7, 3] * aMPC_PlanU[3, 3]) + (aMatB[7, 4] * aMPC_PlanU[3, 4]) + (aMatB[7, 5] * aMPC_PlanU[3, 5]) + (aMatB[7, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 8] := ((aMatA[8, 1] * aMPC_PredX[3, 1]) + (aMatA[8, 2] * aMPC_PredX[3, 2]) + (aMatA[8, 3] * aMPC_PredX[3, 3]) + (aMatA[8, 4] * aMPC_PredX[3, 4]) + (aMatA[8, 5] * aMPC_PredX[3, 5]) + (aMatA[8, 6] * aMPC_PredX[3, 6]) + (aMatA[8, 7] * aMPC_PredX[3, 7]) + (aMatA[8, 8] * aMPC_PredX[3, 8])) + ((aMatB[8, 1] * aMPC_PlanU[3, 1]) + (aMatB[8, 2] * aMPC_PlanU[3, 2]) + (aMatB[8, 3] * aMPC_PlanU[3, 3]) + (aMatB[8, 4] * aMPC_PlanU[3, 4]) + (aMatB[8, 5] * aMPC_PlanU[3, 5]) + (aMatB[8, 6] * aMPC_PlanU[3, 6]));

(* Sweep 1 Forward Prediction Step k=4 -> k+1=5 *)
aMPC_PredX[5, 1] := ((aMatA[1, 1] * aMPC_PredX[4, 1]) + (aMatA[1, 2] * aMPC_PredX[4, 2]) + (aMatA[1, 3] * aMPC_PredX[4, 3]) + (aMatA[1, 4] * aMPC_PredX[4, 4]) + (aMatA[1, 5] * aMPC_PredX[4, 5]) + (aMatA[1, 6] * aMPC_PredX[4, 6]) + (aMatA[1, 7] * aMPC_PredX[4, 7]) + (aMatA[1, 8] * aMPC_PredX[4, 8])) + ((aMatB[1, 1] * aMPC_PlanU[4, 1]) + (aMatB[1, 2] * aMPC_PlanU[4, 2]) + (aMatB[1, 3] * aMPC_PlanU[4, 3]) + (aMatB[1, 4] * aMPC_PlanU[4, 4]) + (aMatB[1, 5] * aMPC_PlanU[4, 5]) + (aMatB[1, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 2] := ((aMatA[2, 1] * aMPC_PredX[4, 1]) + (aMatA[2, 2] * aMPC_PredX[4, 2]) + (aMatA[2, 3] * aMPC_PredX[4, 3]) + (aMatA[2, 4] * aMPC_PredX[4, 4]) + (aMatA[2, 5] * aMPC_PredX[4, 5]) + (aMatA[2, 6] * aMPC_PredX[4, 6]) + (aMatA[2, 7] * aMPC_PredX[4, 7]) + (aMatA[2, 8] * aMPC_PredX[4, 8])) + ((aMatB[2, 1] * aMPC_PlanU[4, 1]) + (aMatB[2, 2] * aMPC_PlanU[4, 2]) + (aMatB[2, 3] * aMPC_PlanU[4, 3]) + (aMatB[2, 4] * aMPC_PlanU[4, 4]) + (aMatB[2, 5] * aMPC_PlanU[4, 5]) + (aMatB[2, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 3] := ((aMatA[3, 1] * aMPC_PredX[4, 1]) + (aMatA[3, 2] * aMPC_PredX[4, 2]) + (aMatA[3, 3] * aMPC_PredX[4, 3]) + (aMatA[3, 4] * aMPC_PredX[4, 4]) + (aMatA[3, 5] * aMPC_PredX[4, 5]) + (aMatA[3, 6] * aMPC_PredX[4, 6]) + (aMatA[3, 7] * aMPC_PredX[4, 7]) + (aMatA[3, 8] * aMPC_PredX[4, 8])) + ((aMatB[3, 1] * aMPC_PlanU[4, 1]) + (aMatB[3, 2] * aMPC_PlanU[4, 2]) + (aMatB[3, 3] * aMPC_PlanU[4, 3]) + (aMatB[3, 4] * aMPC_PlanU[4, 4]) + (aMatB[3, 5] * aMPC_PlanU[4, 5]) + (aMatB[3, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 4] := ((aMatA[4, 1] * aMPC_PredX[4, 1]) + (aMatA[4, 2] * aMPC_PredX[4, 2]) + (aMatA[4, 3] * aMPC_PredX[4, 3]) + (aMatA[4, 4] * aMPC_PredX[4, 4]) + (aMatA[4, 5] * aMPC_PredX[4, 5]) + (aMatA[4, 6] * aMPC_PredX[4, 6]) + (aMatA[4, 7] * aMPC_PredX[4, 7]) + (aMatA[4, 8] * aMPC_PredX[4, 8])) + ((aMatB[4, 1] * aMPC_PlanU[4, 1]) + (aMatB[4, 2] * aMPC_PlanU[4, 2]) + (aMatB[4, 3] * aMPC_PlanU[4, 3]) + (aMatB[4, 4] * aMPC_PlanU[4, 4]) + (aMatB[4, 5] * aMPC_PlanU[4, 5]) + (aMatB[4, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 5] := ((aMatA[5, 1] * aMPC_PredX[4, 1]) + (aMatA[5, 2] * aMPC_PredX[4, 2]) + (aMatA[5, 3] * aMPC_PredX[4, 3]) + (aMatA[5, 4] * aMPC_PredX[4, 4]) + (aMatA[5, 5] * aMPC_PredX[4, 5]) + (aMatA[5, 6] * aMPC_PredX[4, 6]) + (aMatA[5, 7] * aMPC_PredX[4, 7]) + (aMatA[5, 8] * aMPC_PredX[4, 8])) + ((aMatB[5, 1] * aMPC_PlanU[4, 1]) + (aMatB[5, 2] * aMPC_PlanU[4, 2]) + (aMatB[5, 3] * aMPC_PlanU[4, 3]) + (aMatB[5, 4] * aMPC_PlanU[4, 4]) + (aMatB[5, 5] * aMPC_PlanU[4, 5]) + (aMatB[5, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 6] := ((aMatA[6, 1] * aMPC_PredX[4, 1]) + (aMatA[6, 2] * aMPC_PredX[4, 2]) + (aMatA[6, 3] * aMPC_PredX[4, 3]) + (aMatA[6, 4] * aMPC_PredX[4, 4]) + (aMatA[6, 5] * aMPC_PredX[4, 5]) + (aMatA[6, 6] * aMPC_PredX[4, 6]) + (aMatA[6, 7] * aMPC_PredX[4, 7]) + (aMatA[6, 8] * aMPC_PredX[4, 8])) + ((aMatB[6, 1] * aMPC_PlanU[4, 1]) + (aMatB[6, 2] * aMPC_PlanU[4, 2]) + (aMatB[6, 3] * aMPC_PlanU[4, 3]) + (aMatB[6, 4] * aMPC_PlanU[4, 4]) + (aMatB[6, 5] * aMPC_PlanU[4, 5]) + (aMatB[6, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 7] := ((aMatA[7, 1] * aMPC_PredX[4, 1]) + (aMatA[7, 2] * aMPC_PredX[4, 2]) + (aMatA[7, 3] * aMPC_PredX[4, 3]) + (aMatA[7, 4] * aMPC_PredX[4, 4]) + (aMatA[7, 5] * aMPC_PredX[4, 5]) + (aMatA[7, 6] * aMPC_PredX[4, 6]) + (aMatA[7, 7] * aMPC_PredX[4, 7]) + (aMatA[7, 8] * aMPC_PredX[4, 8])) + ((aMatB[7, 1] * aMPC_PlanU[4, 1]) + (aMatB[7, 2] * aMPC_PlanU[4, 2]) + (aMatB[7, 3] * aMPC_PlanU[4, 3]) + (aMatB[7, 4] * aMPC_PlanU[4, 4]) + (aMatB[7, 5] * aMPC_PlanU[4, 5]) + (aMatB[7, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 8] := ((aMatA[8, 1] * aMPC_PredX[4, 1]) + (aMatA[8, 2] * aMPC_PredX[4, 2]) + (aMatA[8, 3] * aMPC_PredX[4, 3]) + (aMatA[8, 4] * aMPC_PredX[4, 4]) + (aMatA[8, 5] * aMPC_PredX[4, 5]) + (aMatA[8, 6] * aMPC_PredX[4, 6]) + (aMatA[8, 7] * aMPC_PredX[4, 7]) + (aMatA[8, 8] * aMPC_PredX[4, 8])) + ((aMatB[8, 1] * aMPC_PlanU[4, 1]) + (aMatB[8, 2] * aMPC_PlanU[4, 2]) + (aMatB[8, 3] * aMPC_PlanU[4, 3]) + (aMatB[8, 4] * aMPC_PlanU[4, 4]) + (aMatB[8, 5] * aMPC_PlanU[4, 5]) + (aMatB[8, 6] * aMPC_PlanU[4, 6]));

(* Sweep 1 Forward Prediction Step k=5 -> k+1=6 *)
aMPC_PredX[6, 1] := ((aMatA[1, 1] * aMPC_PredX[5, 1]) + (aMatA[1, 2] * aMPC_PredX[5, 2]) + (aMatA[1, 3] * aMPC_PredX[5, 3]) + (aMatA[1, 4] * aMPC_PredX[5, 4]) + (aMatA[1, 5] * aMPC_PredX[5, 5]) + (aMatA[1, 6] * aMPC_PredX[5, 6]) + (aMatA[1, 7] * aMPC_PredX[5, 7]) + (aMatA[1, 8] * aMPC_PredX[5, 8])) + ((aMatB[1, 1] * aMPC_PlanU[5, 1]) + (aMatB[1, 2] * aMPC_PlanU[5, 2]) + (aMatB[1, 3] * aMPC_PlanU[5, 3]) + (aMatB[1, 4] * aMPC_PlanU[5, 4]) + (aMatB[1, 5] * aMPC_PlanU[5, 5]) + (aMatB[1, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 2] := ((aMatA[2, 1] * aMPC_PredX[5, 1]) + (aMatA[2, 2] * aMPC_PredX[5, 2]) + (aMatA[2, 3] * aMPC_PredX[5, 3]) + (aMatA[2, 4] * aMPC_PredX[5, 4]) + (aMatA[2, 5] * aMPC_PredX[5, 5]) + (aMatA[2, 6] * aMPC_PredX[5, 6]) + (aMatA[2, 7] * aMPC_PredX[5, 7]) + (aMatA[2, 8] * aMPC_PredX[5, 8])) + ((aMatB[2, 1] * aMPC_PlanU[5, 1]) + (aMatB[2, 2] * aMPC_PlanU[5, 2]) + (aMatB[2, 3] * aMPC_PlanU[5, 3]) + (aMatB[2, 4] * aMPC_PlanU[5, 4]) + (aMatB[2, 5] * aMPC_PlanU[5, 5]) + (aMatB[2, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 3] := ((aMatA[3, 1] * aMPC_PredX[5, 1]) + (aMatA[3, 2] * aMPC_PredX[5, 2]) + (aMatA[3, 3] * aMPC_PredX[5, 3]) + (aMatA[3, 4] * aMPC_PredX[5, 4]) + (aMatA[3, 5] * aMPC_PredX[5, 5]) + (aMatA[3, 6] * aMPC_PredX[5, 6]) + (aMatA[3, 7] * aMPC_PredX[5, 7]) + (aMatA[3, 8] * aMPC_PredX[5, 8])) + ((aMatB[3, 1] * aMPC_PlanU[5, 1]) + (aMatB[3, 2] * aMPC_PlanU[5, 2]) + (aMatB[3, 3] * aMPC_PlanU[5, 3]) + (aMatB[3, 4] * aMPC_PlanU[5, 4]) + (aMatB[3, 5] * aMPC_PlanU[5, 5]) + (aMatB[3, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 4] := ((aMatA[4, 1] * aMPC_PredX[5, 1]) + (aMatA[4, 2] * aMPC_PredX[5, 2]) + (aMatA[4, 3] * aMPC_PredX[5, 3]) + (aMatA[4, 4] * aMPC_PredX[5, 4]) + (aMatA[4, 5] * aMPC_PredX[5, 5]) + (aMatA[4, 6] * aMPC_PredX[5, 6]) + (aMatA[4, 7] * aMPC_PredX[5, 7]) + (aMatA[4, 8] * aMPC_PredX[5, 8])) + ((aMatB[4, 1] * aMPC_PlanU[5, 1]) + (aMatB[4, 2] * aMPC_PlanU[5, 2]) + (aMatB[4, 3] * aMPC_PlanU[5, 3]) + (aMatB[4, 4] * aMPC_PlanU[5, 4]) + (aMatB[4, 5] * aMPC_PlanU[5, 5]) + (aMatB[4, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 5] := ((aMatA[5, 1] * aMPC_PredX[5, 1]) + (aMatA[5, 2] * aMPC_PredX[5, 2]) + (aMatA[5, 3] * aMPC_PredX[5, 3]) + (aMatA[5, 4] * aMPC_PredX[5, 4]) + (aMatA[5, 5] * aMPC_PredX[5, 5]) + (aMatA[5, 6] * aMPC_PredX[5, 6]) + (aMatA[5, 7] * aMPC_PredX[5, 7]) + (aMatA[5, 8] * aMPC_PredX[5, 8])) + ((aMatB[5, 1] * aMPC_PlanU[5, 1]) + (aMatB[5, 2] * aMPC_PlanU[5, 2]) + (aMatB[5, 3] * aMPC_PlanU[5, 3]) + (aMatB[5, 4] * aMPC_PlanU[5, 4]) + (aMatB[5, 5] * aMPC_PlanU[5, 5]) + (aMatB[5, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 6] := ((aMatA[6, 1] * aMPC_PredX[5, 1]) + (aMatA[6, 2] * aMPC_PredX[5, 2]) + (aMatA[6, 3] * aMPC_PredX[5, 3]) + (aMatA[6, 4] * aMPC_PredX[5, 4]) + (aMatA[6, 5] * aMPC_PredX[5, 5]) + (aMatA[6, 6] * aMPC_PredX[5, 6]) + (aMatA[6, 7] * aMPC_PredX[5, 7]) + (aMatA[6, 8] * aMPC_PredX[5, 8])) + ((aMatB[6, 1] * aMPC_PlanU[5, 1]) + (aMatB[6, 2] * aMPC_PlanU[5, 2]) + (aMatB[6, 3] * aMPC_PlanU[5, 3]) + (aMatB[6, 4] * aMPC_PlanU[5, 4]) + (aMatB[6, 5] * aMPC_PlanU[5, 5]) + (aMatB[6, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 7] := ((aMatA[7, 1] * aMPC_PredX[5, 1]) + (aMatA[7, 2] * aMPC_PredX[5, 2]) + (aMatA[7, 3] * aMPC_PredX[5, 3]) + (aMatA[7, 4] * aMPC_PredX[5, 4]) + (aMatA[7, 5] * aMPC_PredX[5, 5]) + (aMatA[7, 6] * aMPC_PredX[5, 6]) + (aMatA[7, 7] * aMPC_PredX[5, 7]) + (aMatA[7, 8] * aMPC_PredX[5, 8])) + ((aMatB[7, 1] * aMPC_PlanU[5, 1]) + (aMatB[7, 2] * aMPC_PlanU[5, 2]) + (aMatB[7, 3] * aMPC_PlanU[5, 3]) + (aMatB[7, 4] * aMPC_PlanU[5, 4]) + (aMatB[7, 5] * aMPC_PlanU[5, 5]) + (aMatB[7, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 8] := ((aMatA[8, 1] * aMPC_PredX[5, 1]) + (aMatA[8, 2] * aMPC_PredX[5, 2]) + (aMatA[8, 3] * aMPC_PredX[5, 3]) + (aMatA[8, 4] * aMPC_PredX[5, 4]) + (aMatA[8, 5] * aMPC_PredX[5, 5]) + (aMatA[8, 6] * aMPC_PredX[5, 6]) + (aMatA[8, 7] * aMPC_PredX[5, 7]) + (aMatA[8, 8] * aMPC_PredX[5, 8])) + ((aMatB[8, 1] * aMPC_PlanU[5, 1]) + (aMatB[8, 2] * aMPC_PlanU[5, 2]) + (aMatB[8, 3] * aMPC_PlanU[5, 3]) + (aMatB[8, 4] * aMPC_PlanU[5, 4]) + (aMatB[8, 5] * aMPC_PlanU[5, 5]) + (aMatB[8, 6] * aMPC_PlanU[5, 6]));

(* Sweep 1 Forward Prediction Step k=6 -> k+1=7 *)
aMPC_PredX[7, 1] := ((aMatA[1, 1] * aMPC_PredX[6, 1]) + (aMatA[1, 2] * aMPC_PredX[6, 2]) + (aMatA[1, 3] * aMPC_PredX[6, 3]) + (aMatA[1, 4] * aMPC_PredX[6, 4]) + (aMatA[1, 5] * aMPC_PredX[6, 5]) + (aMatA[1, 6] * aMPC_PredX[6, 6]) + (aMatA[1, 7] * aMPC_PredX[6, 7]) + (aMatA[1, 8] * aMPC_PredX[6, 8])) + ((aMatB[1, 1] * aMPC_PlanU[6, 1]) + (aMatB[1, 2] * aMPC_PlanU[6, 2]) + (aMatB[1, 3] * aMPC_PlanU[6, 3]) + (aMatB[1, 4] * aMPC_PlanU[6, 4]) + (aMatB[1, 5] * aMPC_PlanU[6, 5]) + (aMatB[1, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 2] := ((aMatA[2, 1] * aMPC_PredX[6, 1]) + (aMatA[2, 2] * aMPC_PredX[6, 2]) + (aMatA[2, 3] * aMPC_PredX[6, 3]) + (aMatA[2, 4] * aMPC_PredX[6, 4]) + (aMatA[2, 5] * aMPC_PredX[6, 5]) + (aMatA[2, 6] * aMPC_PredX[6, 6]) + (aMatA[2, 7] * aMPC_PredX[6, 7]) + (aMatA[2, 8] * aMPC_PredX[6, 8])) + ((aMatB[2, 1] * aMPC_PlanU[6, 1]) + (aMatB[2, 2] * aMPC_PlanU[6, 2]) + (aMatB[2, 3] * aMPC_PlanU[6, 3]) + (aMatB[2, 4] * aMPC_PlanU[6, 4]) + (aMatB[2, 5] * aMPC_PlanU[6, 5]) + (aMatB[2, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 3] := ((aMatA[3, 1] * aMPC_PredX[6, 1]) + (aMatA[3, 2] * aMPC_PredX[6, 2]) + (aMatA[3, 3] * aMPC_PredX[6, 3]) + (aMatA[3, 4] * aMPC_PredX[6, 4]) + (aMatA[3, 5] * aMPC_PredX[6, 5]) + (aMatA[3, 6] * aMPC_PredX[6, 6]) + (aMatA[3, 7] * aMPC_PredX[6, 7]) + (aMatA[3, 8] * aMPC_PredX[6, 8])) + ((aMatB[3, 1] * aMPC_PlanU[6, 1]) + (aMatB[3, 2] * aMPC_PlanU[6, 2]) + (aMatB[3, 3] * aMPC_PlanU[6, 3]) + (aMatB[3, 4] * aMPC_PlanU[6, 4]) + (aMatB[3, 5] * aMPC_PlanU[6, 5]) + (aMatB[3, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 4] := ((aMatA[4, 1] * aMPC_PredX[6, 1]) + (aMatA[4, 2] * aMPC_PredX[6, 2]) + (aMatA[4, 3] * aMPC_PredX[6, 3]) + (aMatA[4, 4] * aMPC_PredX[6, 4]) + (aMatA[4, 5] * aMPC_PredX[6, 5]) + (aMatA[4, 6] * aMPC_PredX[6, 6]) + (aMatA[4, 7] * aMPC_PredX[6, 7]) + (aMatA[4, 8] * aMPC_PredX[6, 8])) + ((aMatB[4, 1] * aMPC_PlanU[6, 1]) + (aMatB[4, 2] * aMPC_PlanU[6, 2]) + (aMatB[4, 3] * aMPC_PlanU[6, 3]) + (aMatB[4, 4] * aMPC_PlanU[6, 4]) + (aMatB[4, 5] * aMPC_PlanU[6, 5]) + (aMatB[4, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 5] := ((aMatA[5, 1] * aMPC_PredX[6, 1]) + (aMatA[5, 2] * aMPC_PredX[6, 2]) + (aMatA[5, 3] * aMPC_PredX[6, 3]) + (aMatA[5, 4] * aMPC_PredX[6, 4]) + (aMatA[5, 5] * aMPC_PredX[6, 5]) + (aMatA[5, 6] * aMPC_PredX[6, 6]) + (aMatA[5, 7] * aMPC_PredX[6, 7]) + (aMatA[5, 8] * aMPC_PredX[6, 8])) + ((aMatB[5, 1] * aMPC_PlanU[6, 1]) + (aMatB[5, 2] * aMPC_PlanU[6, 2]) + (aMatB[5, 3] * aMPC_PlanU[6, 3]) + (aMatB[5, 4] * aMPC_PlanU[6, 4]) + (aMatB[5, 5] * aMPC_PlanU[6, 5]) + (aMatB[5, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 6] := ((aMatA[6, 1] * aMPC_PredX[6, 1]) + (aMatA[6, 2] * aMPC_PredX[6, 2]) + (aMatA[6, 3] * aMPC_PredX[6, 3]) + (aMatA[6, 4] * aMPC_PredX[6, 4]) + (aMatA[6, 5] * aMPC_PredX[6, 5]) + (aMatA[6, 6] * aMPC_PredX[6, 6]) + (aMatA[6, 7] * aMPC_PredX[6, 7]) + (aMatA[6, 8] * aMPC_PredX[6, 8])) + ((aMatB[6, 1] * aMPC_PlanU[6, 1]) + (aMatB[6, 2] * aMPC_PlanU[6, 2]) + (aMatB[6, 3] * aMPC_PlanU[6, 3]) + (aMatB[6, 4] * aMPC_PlanU[6, 4]) + (aMatB[6, 5] * aMPC_PlanU[6, 5]) + (aMatB[6, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 7] := ((aMatA[7, 1] * aMPC_PredX[6, 1]) + (aMatA[7, 2] * aMPC_PredX[6, 2]) + (aMatA[7, 3] * aMPC_PredX[6, 3]) + (aMatA[7, 4] * aMPC_PredX[6, 4]) + (aMatA[7, 5] * aMPC_PredX[6, 5]) + (aMatA[7, 6] * aMPC_PredX[6, 6]) + (aMatA[7, 7] * aMPC_PredX[6, 7]) + (aMatA[7, 8] * aMPC_PredX[6, 8])) + ((aMatB[7, 1] * aMPC_PlanU[6, 1]) + (aMatB[7, 2] * aMPC_PlanU[6, 2]) + (aMatB[7, 3] * aMPC_PlanU[6, 3]) + (aMatB[7, 4] * aMPC_PlanU[6, 4]) + (aMatB[7, 5] * aMPC_PlanU[6, 5]) + (aMatB[7, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 8] := ((aMatA[8, 1] * aMPC_PredX[6, 1]) + (aMatA[8, 2] * aMPC_PredX[6, 2]) + (aMatA[8, 3] * aMPC_PredX[6, 3]) + (aMatA[8, 4] * aMPC_PredX[6, 4]) + (aMatA[8, 5] * aMPC_PredX[6, 5]) + (aMatA[8, 6] * aMPC_PredX[6, 6]) + (aMatA[8, 7] * aMPC_PredX[6, 7]) + (aMatA[8, 8] * aMPC_PredX[6, 8])) + ((aMatB[8, 1] * aMPC_PlanU[6, 1]) + (aMatB[8, 2] * aMPC_PlanU[6, 2]) + (aMatB[8, 3] * aMPC_PlanU[6, 3]) + (aMatB[8, 4] * aMPC_PlanU[6, 4]) + (aMatB[8, 5] * aMPC_PlanU[6, 5]) + (aMatB[8, 6] * aMPC_PlanU[6, 6]));

(* Sweep 1 Forward Prediction Step k=7 -> k+1=8 *)
aMPC_PredX[8, 1] := ((aMatA[1, 1] * aMPC_PredX[7, 1]) + (aMatA[1, 2] * aMPC_PredX[7, 2]) + (aMatA[1, 3] * aMPC_PredX[7, 3]) + (aMatA[1, 4] * aMPC_PredX[7, 4]) + (aMatA[1, 5] * aMPC_PredX[7, 5]) + (aMatA[1, 6] * aMPC_PredX[7, 6]) + (aMatA[1, 7] * aMPC_PredX[7, 7]) + (aMatA[1, 8] * aMPC_PredX[7, 8])) + ((aMatB[1, 1] * aMPC_PlanU[7, 1]) + (aMatB[1, 2] * aMPC_PlanU[7, 2]) + (aMatB[1, 3] * aMPC_PlanU[7, 3]) + (aMatB[1, 4] * aMPC_PlanU[7, 4]) + (aMatB[1, 5] * aMPC_PlanU[7, 5]) + (aMatB[1, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 2] := ((aMatA[2, 1] * aMPC_PredX[7, 1]) + (aMatA[2, 2] * aMPC_PredX[7, 2]) + (aMatA[2, 3] * aMPC_PredX[7, 3]) + (aMatA[2, 4] * aMPC_PredX[7, 4]) + (aMatA[2, 5] * aMPC_PredX[7, 5]) + (aMatA[2, 6] * aMPC_PredX[7, 6]) + (aMatA[2, 7] * aMPC_PredX[7, 7]) + (aMatA[2, 8] * aMPC_PredX[7, 8])) + ((aMatB[2, 1] * aMPC_PlanU[7, 1]) + (aMatB[2, 2] * aMPC_PlanU[7, 2]) + (aMatB[2, 3] * aMPC_PlanU[7, 3]) + (aMatB[2, 4] * aMPC_PlanU[7, 4]) + (aMatB[2, 5] * aMPC_PlanU[7, 5]) + (aMatB[2, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 3] := ((aMatA[3, 1] * aMPC_PredX[7, 1]) + (aMatA[3, 2] * aMPC_PredX[7, 2]) + (aMatA[3, 3] * aMPC_PredX[7, 3]) + (aMatA[3, 4] * aMPC_PredX[7, 4]) + (aMatA[3, 5] * aMPC_PredX[7, 5]) + (aMatA[3, 6] * aMPC_PredX[7, 6]) + (aMatA[3, 7] * aMPC_PredX[7, 7]) + (aMatA[3, 8] * aMPC_PredX[7, 8])) + ((aMatB[3, 1] * aMPC_PlanU[7, 1]) + (aMatB[3, 2] * aMPC_PlanU[7, 2]) + (aMatB[3, 3] * aMPC_PlanU[7, 3]) + (aMatB[3, 4] * aMPC_PlanU[7, 4]) + (aMatB[3, 5] * aMPC_PlanU[7, 5]) + (aMatB[3, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 4] := ((aMatA[4, 1] * aMPC_PredX[7, 1]) + (aMatA[4, 2] * aMPC_PredX[7, 2]) + (aMatA[4, 3] * aMPC_PredX[7, 3]) + (aMatA[4, 4] * aMPC_PredX[7, 4]) + (aMatA[4, 5] * aMPC_PredX[7, 5]) + (aMatA[4, 6] * aMPC_PredX[7, 6]) + (aMatA[4, 7] * aMPC_PredX[7, 7]) + (aMatA[4, 8] * aMPC_PredX[7, 8])) + ((aMatB[4, 1] * aMPC_PlanU[7, 1]) + (aMatB[4, 2] * aMPC_PlanU[7, 2]) + (aMatB[4, 3] * aMPC_PlanU[7, 3]) + (aMatB[4, 4] * aMPC_PlanU[7, 4]) + (aMatB[4, 5] * aMPC_PlanU[7, 5]) + (aMatB[4, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 5] := ((aMatA[5, 1] * aMPC_PredX[7, 1]) + (aMatA[5, 2] * aMPC_PredX[7, 2]) + (aMatA[5, 3] * aMPC_PredX[7, 3]) + (aMatA[5, 4] * aMPC_PredX[7, 4]) + (aMatA[5, 5] * aMPC_PredX[7, 5]) + (aMatA[5, 6] * aMPC_PredX[7, 6]) + (aMatA[5, 7] * aMPC_PredX[7, 7]) + (aMatA[5, 8] * aMPC_PredX[7, 8])) + ((aMatB[5, 1] * aMPC_PlanU[7, 1]) + (aMatB[5, 2] * aMPC_PlanU[7, 2]) + (aMatB[5, 3] * aMPC_PlanU[7, 3]) + (aMatB[5, 4] * aMPC_PlanU[7, 4]) + (aMatB[5, 5] * aMPC_PlanU[7, 5]) + (aMatB[5, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 6] := ((aMatA[6, 1] * aMPC_PredX[7, 1]) + (aMatA[6, 2] * aMPC_PredX[7, 2]) + (aMatA[6, 3] * aMPC_PredX[7, 3]) + (aMatA[6, 4] * aMPC_PredX[7, 4]) + (aMatA[6, 5] * aMPC_PredX[7, 5]) + (aMatA[6, 6] * aMPC_PredX[7, 6]) + (aMatA[6, 7] * aMPC_PredX[7, 7]) + (aMatA[6, 8] * aMPC_PredX[7, 8])) + ((aMatB[6, 1] * aMPC_PlanU[7, 1]) + (aMatB[6, 2] * aMPC_PlanU[7, 2]) + (aMatB[6, 3] * aMPC_PlanU[7, 3]) + (aMatB[6, 4] * aMPC_PlanU[7, 4]) + (aMatB[6, 5] * aMPC_PlanU[7, 5]) + (aMatB[6, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 7] := ((aMatA[7, 1] * aMPC_PredX[7, 1]) + (aMatA[7, 2] * aMPC_PredX[7, 2]) + (aMatA[7, 3] * aMPC_PredX[7, 3]) + (aMatA[7, 4] * aMPC_PredX[7, 4]) + (aMatA[7, 5] * aMPC_PredX[7, 5]) + (aMatA[7, 6] * aMPC_PredX[7, 6]) + (aMatA[7, 7] * aMPC_PredX[7, 7]) + (aMatA[7, 8] * aMPC_PredX[7, 8])) + ((aMatB[7, 1] * aMPC_PlanU[7, 1]) + (aMatB[7, 2] * aMPC_PlanU[7, 2]) + (aMatB[7, 3] * aMPC_PlanU[7, 3]) + (aMatB[7, 4] * aMPC_PlanU[7, 4]) + (aMatB[7, 5] * aMPC_PlanU[7, 5]) + (aMatB[7, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 8] := ((aMatA[8, 1] * aMPC_PredX[7, 1]) + (aMatA[8, 2] * aMPC_PredX[7, 2]) + (aMatA[8, 3] * aMPC_PredX[7, 3]) + (aMatA[8, 4] * aMPC_PredX[7, 4]) + (aMatA[8, 5] * aMPC_PredX[7, 5]) + (aMatA[8, 6] * aMPC_PredX[7, 6]) + (aMatA[8, 7] * aMPC_PredX[7, 7]) + (aMatA[8, 8] * aMPC_PredX[7, 8])) + ((aMatB[8, 1] * aMPC_PlanU[7, 1]) + (aMatB[8, 2] * aMPC_PlanU[7, 2]) + (aMatB[8, 3] * aMPC_PlanU[7, 3]) + (aMatB[8, 4] * aMPC_PlanU[7, 4]) + (aMatB[8, 5] * aMPC_PlanU[7, 5]) + (aMatB[8, 6] * aMPC_PlanU[7, 6]));

(* Sweep 1 Quadratic Cost Evaluation J = sum(Q*e^2 + R*u^2 + Rdu*du^2) + P*eN^2 *)
rMPC_StageCost := 0.0;
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[0, 1] - aMPC_Xref[1]) * (aMPC_PredX[0, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[0, 2] - aMPC_Xref[2]) * (aMPC_PredX[0, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[0, 3] - aMPC_Xref[3]) * (aMPC_PredX[0, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[0, 4] - aMPC_Xref[4]) * (aMPC_PredX[0, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[0, 5] - aMPC_Xref[5]) * (aMPC_PredX[0, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[0, 6] - aMPC_Xref[6]) * (aMPC_PredX[0, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[0, 7] - aMPC_Xref[7]) * (aMPC_PredX[0, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[0, 8] - aMPC_Xref[8]) * (aMPC_PredX[0, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[0, 1] - aMPC_Uref[1]) * (aMPC_PlanU[0, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[0, 2] - aMPC_Uref[2]) * (aMPC_PlanU[0, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[0, 3] - aMPC_Uref[3]) * (aMPC_PlanU[0, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[0, 4] - aMPC_Uref[4]) * (aMPC_PlanU[0, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[0, 5] - aMPC_Uref[5]) * (aMPC_PlanU[0, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[0, 6] - aMPC_Uref[6]) * (aMPC_PlanU[0, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[0, 1] - aControlU_Prev[1]) * (aMPC_PlanU[0, 1] - aControlU_Prev[1])) + (aMPC_Rdu[2] * (aMPC_PlanU[0, 2] - aControlU_Prev[2]) * (aMPC_PlanU[0, 2] - aControlU_Prev[2])) + (aMPC_Rdu[3] * (aMPC_PlanU[0, 3] - aControlU_Prev[3]) * (aMPC_PlanU[0, 3] - aControlU_Prev[3])) + (aMPC_Rdu[4] * (aMPC_PlanU[0, 4] - aControlU_Prev[4]) * (aMPC_PlanU[0, 4] - aControlU_Prev[4])) + (aMPC_Rdu[5] * (aMPC_PlanU[0, 5] - aControlU_Prev[5]) * (aMPC_PlanU[0, 5] - aControlU_Prev[5])) + (aMPC_Rdu[6] * (aMPC_PlanU[0, 6] - aControlU_Prev[6]) * (aMPC_PlanU[0, 6] - aControlU_Prev[6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[1, 1] - aMPC_Xref[1]) * (aMPC_PredX[1, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[1, 2] - aMPC_Xref[2]) * (aMPC_PredX[1, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[1, 3] - aMPC_Xref[3]) * (aMPC_PredX[1, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[1, 4] - aMPC_Xref[4]) * (aMPC_PredX[1, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[1, 5] - aMPC_Xref[5]) * (aMPC_PredX[1, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[1, 6] - aMPC_Xref[6]) * (aMPC_PredX[1, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[1, 7] - aMPC_Xref[7]) * (aMPC_PredX[1, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[1, 8] - aMPC_Xref[8]) * (aMPC_PredX[1, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[1, 1] - aMPC_Uref[1]) * (aMPC_PlanU[1, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[1, 2] - aMPC_Uref[2]) * (aMPC_PlanU[1, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[1, 3] - aMPC_Uref[3]) * (aMPC_PlanU[1, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[1, 4] - aMPC_Uref[4]) * (aMPC_PlanU[1, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[1, 5] - aMPC_Uref[5]) * (aMPC_PlanU[1, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[1, 6] - aMPC_Uref[6]) * (aMPC_PlanU[1, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1]) * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2]) * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3]) * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4]) * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5]) * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6]) * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[2, 1] - aMPC_Xref[1]) * (aMPC_PredX[2, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[2, 2] - aMPC_Xref[2]) * (aMPC_PredX[2, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[2, 3] - aMPC_Xref[3]) * (aMPC_PredX[2, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[2, 4] - aMPC_Xref[4]) * (aMPC_PredX[2, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[2, 5] - aMPC_Xref[5]) * (aMPC_PredX[2, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[2, 6] - aMPC_Xref[6]) * (aMPC_PredX[2, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[2, 7] - aMPC_Xref[7]) * (aMPC_PredX[2, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[2, 8] - aMPC_Xref[8]) * (aMPC_PredX[2, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[2, 1] - aMPC_Uref[1]) * (aMPC_PlanU[2, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[2, 2] - aMPC_Uref[2]) * (aMPC_PlanU[2, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[2, 3] - aMPC_Uref[3]) * (aMPC_PlanU[2, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[2, 4] - aMPC_Uref[4]) * (aMPC_PlanU[2, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[2, 5] - aMPC_Uref[5]) * (aMPC_PlanU[2, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[2, 6] - aMPC_Uref[6]) * (aMPC_PlanU[2, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1]) * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2]) * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3]) * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4]) * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5]) * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6]) * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[3, 1] - aMPC_Xref[1]) * (aMPC_PredX[3, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[3, 2] - aMPC_Xref[2]) * (aMPC_PredX[3, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[3, 3] - aMPC_Xref[3]) * (aMPC_PredX[3, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[3, 4] - aMPC_Xref[4]) * (aMPC_PredX[3, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[3, 5] - aMPC_Xref[5]) * (aMPC_PredX[3, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[3, 6] - aMPC_Xref[6]) * (aMPC_PredX[3, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[3, 7] - aMPC_Xref[7]) * (aMPC_PredX[3, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[3, 8] - aMPC_Xref[8]) * (aMPC_PredX[3, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[3, 1] - aMPC_Uref[1]) * (aMPC_PlanU[3, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[3, 2] - aMPC_Uref[2]) * (aMPC_PlanU[3, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[3, 3] - aMPC_Uref[3]) * (aMPC_PlanU[3, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[3, 4] - aMPC_Uref[4]) * (aMPC_PlanU[3, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[3, 5] - aMPC_Uref[5]) * (aMPC_PlanU[3, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[3, 6] - aMPC_Uref[6]) * (aMPC_PlanU[3, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1]) * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2]) * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3]) * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4]) * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5]) * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6]) * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[4, 1] - aMPC_Xref[1]) * (aMPC_PredX[4, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[4, 2] - aMPC_Xref[2]) * (aMPC_PredX[4, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[4, 3] - aMPC_Xref[3]) * (aMPC_PredX[4, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[4, 4] - aMPC_Xref[4]) * (aMPC_PredX[4, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[4, 5] - aMPC_Xref[5]) * (aMPC_PredX[4, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[4, 6] - aMPC_Xref[6]) * (aMPC_PredX[4, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[4, 7] - aMPC_Xref[7]) * (aMPC_PredX[4, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[4, 8] - aMPC_Xref[8]) * (aMPC_PredX[4, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[4, 1] - aMPC_Uref[1]) * (aMPC_PlanU[4, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[4, 2] - aMPC_Uref[2]) * (aMPC_PlanU[4, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[4, 3] - aMPC_Uref[3]) * (aMPC_PlanU[4, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[4, 4] - aMPC_Uref[4]) * (aMPC_PlanU[4, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[4, 5] - aMPC_Uref[5]) * (aMPC_PlanU[4, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[4, 6] - aMPC_Uref[6]) * (aMPC_PlanU[4, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1]) * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2]) * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3]) * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4]) * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5]) * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6]) * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[5, 1] - aMPC_Xref[1]) * (aMPC_PredX[5, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[5, 2] - aMPC_Xref[2]) * (aMPC_PredX[5, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[5, 3] - aMPC_Xref[3]) * (aMPC_PredX[5, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[5, 4] - aMPC_Xref[4]) * (aMPC_PredX[5, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[5, 5] - aMPC_Xref[5]) * (aMPC_PredX[5, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[5, 6] - aMPC_Xref[6]) * (aMPC_PredX[5, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[5, 7] - aMPC_Xref[7]) * (aMPC_PredX[5, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[5, 8] - aMPC_Xref[8]) * (aMPC_PredX[5, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[5, 1] - aMPC_Uref[1]) * (aMPC_PlanU[5, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[5, 2] - aMPC_Uref[2]) * (aMPC_PlanU[5, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[5, 3] - aMPC_Uref[3]) * (aMPC_PlanU[5, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[5, 4] - aMPC_Uref[4]) * (aMPC_PlanU[5, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[5, 5] - aMPC_Uref[5]) * (aMPC_PlanU[5, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[5, 6] - aMPC_Uref[6]) * (aMPC_PlanU[5, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1]) * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2]) * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3]) * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4]) * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5]) * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6]) * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[6, 1] - aMPC_Xref[1]) * (aMPC_PredX[6, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[6, 2] - aMPC_Xref[2]) * (aMPC_PredX[6, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[6, 3] - aMPC_Xref[3]) * (aMPC_PredX[6, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[6, 4] - aMPC_Xref[4]) * (aMPC_PredX[6, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[6, 5] - aMPC_Xref[5]) * (aMPC_PredX[6, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[6, 6] - aMPC_Xref[6]) * (aMPC_PredX[6, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[6, 7] - aMPC_Xref[7]) * (aMPC_PredX[6, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[6, 8] - aMPC_Xref[8]) * (aMPC_PredX[6, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[6, 1] - aMPC_Uref[1]) * (aMPC_PlanU[6, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[6, 2] - aMPC_Uref[2]) * (aMPC_PlanU[6, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[6, 3] - aMPC_Uref[3]) * (aMPC_PlanU[6, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[6, 4] - aMPC_Uref[4]) * (aMPC_PlanU[6, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[6, 5] - aMPC_Uref[5]) * (aMPC_PlanU[6, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[6, 6] - aMPC_Uref[6]) * (aMPC_PlanU[6, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1]) * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2]) * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3]) * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4]) * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5]) * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6]) * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[7, 1] - aMPC_Xref[1]) * (aMPC_PredX[7, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[7, 2] - aMPC_Xref[2]) * (aMPC_PredX[7, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[7, 3] - aMPC_Xref[3]) * (aMPC_PredX[7, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[7, 4] - aMPC_Xref[4]) * (aMPC_PredX[7, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[7, 5] - aMPC_Xref[5]) * (aMPC_PredX[7, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[7, 6] - aMPC_Xref[6]) * (aMPC_PredX[7, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[7, 7] - aMPC_Xref[7]) * (aMPC_PredX[7, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[7, 8] - aMPC_Xref[8]) * (aMPC_PredX[7, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[7, 1] - aMPC_Uref[1]) * (aMPC_PlanU[7, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[7, 2] - aMPC_Uref[2]) * (aMPC_PlanU[7, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[7, 3] - aMPC_Uref[3]) * (aMPC_PlanU[7, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[7, 4] - aMPC_Uref[4]) * (aMPC_PlanU[7, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[7, 5] - aMPC_Uref[5]) * (aMPC_PlanU[7, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[7, 6] - aMPC_Uref[6]) * (aMPC_PlanU[7, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1]) * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2]) * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3]) * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4]) * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5]) * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6]) * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6])));
rMPC_TerminalCost := (aMPC_P[1] * (aMPC_PredX[8, 1] - aMPC_Xref[1]) * (aMPC_PredX[8, 1] - aMPC_Xref[1])) + (aMPC_P[2] * (aMPC_PredX[8, 2] - aMPC_Xref[2]) * (aMPC_PredX[8, 2] - aMPC_Xref[2])) + (aMPC_P[3] * (aMPC_PredX[8, 3] - aMPC_Xref[3]) * (aMPC_PredX[8, 3] - aMPC_Xref[3])) + (aMPC_P[4] * (aMPC_PredX[8, 4] - aMPC_Xref[4]) * (aMPC_PredX[8, 4] - aMPC_Xref[4])) + (aMPC_P[5] * (aMPC_PredX[8, 5] - aMPC_Xref[5]) * (aMPC_PredX[8, 5] - aMPC_Xref[5])) + (aMPC_P[6] * (aMPC_PredX[8, 6] - aMPC_Xref[6]) * (aMPC_PredX[8, 6] - aMPC_Xref[6])) + (aMPC_P[7] * (aMPC_PredX[8, 7] - aMPC_Xref[7]) * (aMPC_PredX[8, 7] - aMPC_Xref[7])) + (aMPC_P[8] * (aMPC_PredX[8, 8] - aMPC_Xref[8]) * (aMPC_PredX[8, 8] - aMPC_Xref[8]));
(* Soft Constraint Barrier Penalties: 80 kN Press Limit & 430 deg C Cu Oxidation Ceiling *)
rMPC_PenaltyBarrier := 0.0;
IF aMPC_PredX[1, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[1, 7] - 78.0) * (aMPC_PredX[1, 7] - 78.0)); END_IF;
IF aMPC_PredX[1, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[1, 3] - 420.0) * (aMPC_PredX[1, 3] - 420.0)); END_IF;
IF aMPC_PredX[2, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[2, 7] - 78.0) * (aMPC_PredX[2, 7] - 78.0)); END_IF;
IF aMPC_PredX[2, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[2, 3] - 420.0) * (aMPC_PredX[2, 3] - 420.0)); END_IF;
IF aMPC_PredX[3, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[3, 7] - 78.0) * (aMPC_PredX[3, 7] - 78.0)); END_IF;
IF aMPC_PredX[3, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[3, 3] - 420.0) * (aMPC_PredX[3, 3] - 420.0)); END_IF;
IF aMPC_PredX[4, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[4, 7] - 78.0) * (aMPC_PredX[4, 7] - 78.0)); END_IF;
IF aMPC_PredX[4, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[4, 3] - 420.0) * (aMPC_PredX[4, 3] - 420.0)); END_IF;
IF aMPC_PredX[5, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[5, 7] - 78.0) * (aMPC_PredX[5, 7] - 78.0)); END_IF;
IF aMPC_PredX[5, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[5, 3] - 420.0) * (aMPC_PredX[5, 3] - 420.0)); END_IF;
IF aMPC_PredX[6, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[6, 7] - 78.0) * (aMPC_PredX[6, 7] - 78.0)); END_IF;
IF aMPC_PredX[6, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[6, 3] - 420.0) * (aMPC_PredX[6, 3] - 420.0)); END_IF;
IF aMPC_PredX[7, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[7, 7] - 78.0) * (aMPC_PredX[7, 7] - 78.0)); END_IF;
IF aMPC_PredX[7, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[7, 3] - 420.0) * (aMPC_PredX[7, 3] - 420.0)); END_IF;
IF aMPC_PredX[8, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[8, 7] - 78.0) * (aMPC_PredX[8, 7] - 78.0)); END_IF;
IF aMPC_PredX[8, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[8, 3] - 420.0) * (aMPC_PredX[8, 3] - 420.0)); END_IF;
rMPC_CostValue := rMPC_StageCost + rMPC_TerminalCost + rMPC_PenaltyBarrier;

(* Sweep 1 Terminal Co-State Adjoint lambda[8] = 2 * P * (x[8] - x_ref) *)
aMPC_Lambda[8, 1] := 2.0 * aMPC_P[1] * (aMPC_PredX[8, 1] - aMPC_Xref[1]);
aMPC_Lambda[8, 2] := 2.0 * aMPC_P[2] * (aMPC_PredX[8, 2] - aMPC_Xref[2]);
aMPC_Lambda[8, 3] := 2.0 * aMPC_P[3] * (aMPC_PredX[8, 3] - aMPC_Xref[3]);
aMPC_Lambda[8, 4] := 2.0 * aMPC_P[4] * (aMPC_PredX[8, 4] - aMPC_Xref[4]);
aMPC_Lambda[8, 5] := 2.0 * aMPC_P[5] * (aMPC_PredX[8, 5] - aMPC_Xref[5]);
aMPC_Lambda[8, 6] := 2.0 * aMPC_P[6] * (aMPC_PredX[8, 6] - aMPC_Xref[6]);
aMPC_Lambda[8, 7] := 2.0 * aMPC_P[7] * (aMPC_PredX[8, 7] - aMPC_Xref[7]);
aMPC_Lambda[8, 8] := 2.0 * aMPC_P[8] * (aMPC_PredX[8, 8] - aMPC_Xref[8]);

(* Sweep 1 Backward Adjoint lambda[7] & Control Gradient dJ/du[7] *)
aMPC_Lambda[7, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[7, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[8, 1]) + (aMatA[2, 1] * aMPC_Lambda[8, 2]) + (aMatA[3, 1] * aMPC_Lambda[8, 3]) + (aMatA[4, 1] * aMPC_Lambda[8, 4]) + (aMatA[5, 1] * aMPC_Lambda[8, 5]) + (aMatA[6, 1] * aMPC_Lambda[8, 6]) + (aMatA[7, 1] * aMPC_Lambda[8, 7]) + (aMatA[8, 1] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[7, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[8, 1]) + (aMatA[2, 2] * aMPC_Lambda[8, 2]) + (aMatA[3, 2] * aMPC_Lambda[8, 3]) + (aMatA[4, 2] * aMPC_Lambda[8, 4]) + (aMatA[5, 2] * aMPC_Lambda[8, 5]) + (aMatA[6, 2] * aMPC_Lambda[8, 6]) + (aMatA[7, 2] * aMPC_Lambda[8, 7]) + (aMatA[8, 2] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[7, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[8, 1]) + (aMatA[2, 3] * aMPC_Lambda[8, 2]) + (aMatA[3, 3] * aMPC_Lambda[8, 3]) + (aMatA[4, 3] * aMPC_Lambda[8, 4]) + (aMatA[5, 3] * aMPC_Lambda[8, 5]) + (aMatA[6, 3] * aMPC_Lambda[8, 6]) + (aMatA[7, 3] * aMPC_Lambda[8, 7]) + (aMatA[8, 3] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[7, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[8, 1]) + (aMatA[2, 4] * aMPC_Lambda[8, 2]) + (aMatA[3, 4] * aMPC_Lambda[8, 3]) + (aMatA[4, 4] * aMPC_Lambda[8, 4]) + (aMatA[5, 4] * aMPC_Lambda[8, 5]) + (aMatA[6, 4] * aMPC_Lambda[8, 6]) + (aMatA[7, 4] * aMPC_Lambda[8, 7]) + (aMatA[8, 4] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[7, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[8, 1]) + (aMatA[2, 5] * aMPC_Lambda[8, 2]) + (aMatA[3, 5] * aMPC_Lambda[8, 3]) + (aMatA[4, 5] * aMPC_Lambda[8, 4]) + (aMatA[5, 5] * aMPC_Lambda[8, 5]) + (aMatA[6, 5] * aMPC_Lambda[8, 6]) + (aMatA[7, 5] * aMPC_Lambda[8, 7]) + (aMatA[8, 5] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[7, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[8, 1]) + (aMatA[2, 6] * aMPC_Lambda[8, 2]) + (aMatA[3, 6] * aMPC_Lambda[8, 3]) + (aMatA[4, 6] * aMPC_Lambda[8, 4]) + (aMatA[5, 6] * aMPC_Lambda[8, 5]) + (aMatA[6, 6] * aMPC_Lambda[8, 6]) + (aMatA[7, 6] * aMPC_Lambda[8, 7]) + (aMatA[8, 6] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[7, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[8, 1]) + (aMatA[2, 7] * aMPC_Lambda[8, 2]) + (aMatA[3, 7] * aMPC_Lambda[8, 3]) + (aMatA[4, 7] * aMPC_Lambda[8, 4]) + (aMatA[5, 7] * aMPC_Lambda[8, 5]) + (aMatA[6, 7] * aMPC_Lambda[8, 6]) + (aMatA[7, 7] * aMPC_Lambda[8, 7]) + (aMatA[8, 7] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[7, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[8, 1]) + (aMatA[2, 8] * aMPC_Lambda[8, 2]) + (aMatA[3, 8] * aMPC_Lambda[8, 3]) + (aMatA[4, 8] * aMPC_Lambda[8, 4]) + (aMatA[5, 8] * aMPC_Lambda[8, 5]) + (aMatA[6, 8] * aMPC_Lambda[8, 6]) + (aMatA[7, 8] * aMPC_Lambda[8, 7]) + (aMatA[8, 8] * aMPC_Lambda[8, 8]));
aMPC_GradU[7, 1] := ((aMatB[1, 1] * aMPC_Lambda[8, 1]) + (aMatB[2, 1] * aMPC_Lambda[8, 2]) + (aMatB[3, 1] * aMPC_Lambda[8, 3]) + (aMatB[4, 1] * aMPC_Lambda[8, 4]) + (aMatB[5, 1] * aMPC_Lambda[8, 5]) + (aMatB[6, 1] * aMPC_Lambda[8, 6]) + (aMatB[7, 1] * aMPC_Lambda[8, 7]) + (aMatB[8, 1] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[7, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1]));
aMPC_PlanU[7, 1] := aMPC_PlanU[7, 1] - (rMPC_StepAlpha * aMPC_GradU[7, 1]);
IF aMPC_PlanU[7, 1] < aMPC_Umin[1] THEN aMPC_PlanU[7, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[7, 1] > aMPC_Umax[1] THEN aMPC_PlanU[7, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[7, 2] := ((aMatB[1, 2] * aMPC_Lambda[8, 1]) + (aMatB[2, 2] * aMPC_Lambda[8, 2]) + (aMatB[3, 2] * aMPC_Lambda[8, 3]) + (aMatB[4, 2] * aMPC_Lambda[8, 4]) + (aMatB[5, 2] * aMPC_Lambda[8, 5]) + (aMatB[6, 2] * aMPC_Lambda[8, 6]) + (aMatB[7, 2] * aMPC_Lambda[8, 7]) + (aMatB[8, 2] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[7, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2]));
aMPC_PlanU[7, 2] := aMPC_PlanU[7, 2] - (rMPC_StepAlpha * aMPC_GradU[7, 2]);
IF aMPC_PlanU[7, 2] < aMPC_Umin[2] THEN aMPC_PlanU[7, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[7, 2] > aMPC_Umax[2] THEN aMPC_PlanU[7, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[7, 3] := ((aMatB[1, 3] * aMPC_Lambda[8, 1]) + (aMatB[2, 3] * aMPC_Lambda[8, 2]) + (aMatB[3, 3] * aMPC_Lambda[8, 3]) + (aMatB[4, 3] * aMPC_Lambda[8, 4]) + (aMatB[5, 3] * aMPC_Lambda[8, 5]) + (aMatB[6, 3] * aMPC_Lambda[8, 6]) + (aMatB[7, 3] * aMPC_Lambda[8, 7]) + (aMatB[8, 3] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[7, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3]));
aMPC_PlanU[7, 3] := aMPC_PlanU[7, 3] - (rMPC_StepAlpha * aMPC_GradU[7, 3]);
IF aMPC_PlanU[7, 3] < aMPC_Umin[3] THEN aMPC_PlanU[7, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[7, 3] > aMPC_Umax[3] THEN aMPC_PlanU[7, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[7, 4] := ((aMatB[1, 4] * aMPC_Lambda[8, 1]) + (aMatB[2, 4] * aMPC_Lambda[8, 2]) + (aMatB[3, 4] * aMPC_Lambda[8, 3]) + (aMatB[4, 4] * aMPC_Lambda[8, 4]) + (aMatB[5, 4] * aMPC_Lambda[8, 5]) + (aMatB[6, 4] * aMPC_Lambda[8, 6]) + (aMatB[7, 4] * aMPC_Lambda[8, 7]) + (aMatB[8, 4] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[7, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4]));
aMPC_PlanU[7, 4] := aMPC_PlanU[7, 4] - (rMPC_StepAlpha * aMPC_GradU[7, 4]);
IF aMPC_PlanU[7, 4] < aMPC_Umin[4] THEN aMPC_PlanU[7, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[7, 4] > aMPC_Umax[4] THEN aMPC_PlanU[7, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[7, 5] := ((aMatB[1, 5] * aMPC_Lambda[8, 1]) + (aMatB[2, 5] * aMPC_Lambda[8, 2]) + (aMatB[3, 5] * aMPC_Lambda[8, 3]) + (aMatB[4, 5] * aMPC_Lambda[8, 4]) + (aMatB[5, 5] * aMPC_Lambda[8, 5]) + (aMatB[6, 5] * aMPC_Lambda[8, 6]) + (aMatB[7, 5] * aMPC_Lambda[8, 7]) + (aMatB[8, 5] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[7, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5]));
aMPC_PlanU[7, 5] := aMPC_PlanU[7, 5] - (rMPC_StepAlpha * aMPC_GradU[7, 5]);
IF aMPC_PlanU[7, 5] < aMPC_Umin[5] THEN aMPC_PlanU[7, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[7, 5] > aMPC_Umax[5] THEN aMPC_PlanU[7, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[7, 6] := ((aMatB[1, 6] * aMPC_Lambda[8, 1]) + (aMatB[2, 6] * aMPC_Lambda[8, 2]) + (aMatB[3, 6] * aMPC_Lambda[8, 3]) + (aMatB[4, 6] * aMPC_Lambda[8, 4]) + (aMatB[5, 6] * aMPC_Lambda[8, 5]) + (aMatB[6, 6] * aMPC_Lambda[8, 6]) + (aMatB[7, 6] * aMPC_Lambda[8, 7]) + (aMatB[8, 6] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[7, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6]));
aMPC_PlanU[7, 6] := aMPC_PlanU[7, 6] - (rMPC_StepAlpha * aMPC_GradU[7, 6]);
IF aMPC_PlanU[7, 6] < aMPC_Umin[6] THEN aMPC_PlanU[7, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[7, 6] > aMPC_Umax[6] THEN aMPC_PlanU[7, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[6] & Control Gradient dJ/du[6] *)
aMPC_Lambda[6, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[6, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[7, 1]) + (aMatA[2, 1] * aMPC_Lambda[7, 2]) + (aMatA[3, 1] * aMPC_Lambda[7, 3]) + (aMatA[4, 1] * aMPC_Lambda[7, 4]) + (aMatA[5, 1] * aMPC_Lambda[7, 5]) + (aMatA[6, 1] * aMPC_Lambda[7, 6]) + (aMatA[7, 1] * aMPC_Lambda[7, 7]) + (aMatA[8, 1] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[6, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[7, 1]) + (aMatA[2, 2] * aMPC_Lambda[7, 2]) + (aMatA[3, 2] * aMPC_Lambda[7, 3]) + (aMatA[4, 2] * aMPC_Lambda[7, 4]) + (aMatA[5, 2] * aMPC_Lambda[7, 5]) + (aMatA[6, 2] * aMPC_Lambda[7, 6]) + (aMatA[7, 2] * aMPC_Lambda[7, 7]) + (aMatA[8, 2] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[6, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[7, 1]) + (aMatA[2, 3] * aMPC_Lambda[7, 2]) + (aMatA[3, 3] * aMPC_Lambda[7, 3]) + (aMatA[4, 3] * aMPC_Lambda[7, 4]) + (aMatA[5, 3] * aMPC_Lambda[7, 5]) + (aMatA[6, 3] * aMPC_Lambda[7, 6]) + (aMatA[7, 3] * aMPC_Lambda[7, 7]) + (aMatA[8, 3] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[6, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[7, 1]) + (aMatA[2, 4] * aMPC_Lambda[7, 2]) + (aMatA[3, 4] * aMPC_Lambda[7, 3]) + (aMatA[4, 4] * aMPC_Lambda[7, 4]) + (aMatA[5, 4] * aMPC_Lambda[7, 5]) + (aMatA[6, 4] * aMPC_Lambda[7, 6]) + (aMatA[7, 4] * aMPC_Lambda[7, 7]) + (aMatA[8, 4] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[6, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[7, 1]) + (aMatA[2, 5] * aMPC_Lambda[7, 2]) + (aMatA[3, 5] * aMPC_Lambda[7, 3]) + (aMatA[4, 5] * aMPC_Lambda[7, 4]) + (aMatA[5, 5] * aMPC_Lambda[7, 5]) + (aMatA[6, 5] * aMPC_Lambda[7, 6]) + (aMatA[7, 5] * aMPC_Lambda[7, 7]) + (aMatA[8, 5] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[6, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[7, 1]) + (aMatA[2, 6] * aMPC_Lambda[7, 2]) + (aMatA[3, 6] * aMPC_Lambda[7, 3]) + (aMatA[4, 6] * aMPC_Lambda[7, 4]) + (aMatA[5, 6] * aMPC_Lambda[7, 5]) + (aMatA[6, 6] * aMPC_Lambda[7, 6]) + (aMatA[7, 6] * aMPC_Lambda[7, 7]) + (aMatA[8, 6] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[6, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[7, 1]) + (aMatA[2, 7] * aMPC_Lambda[7, 2]) + (aMatA[3, 7] * aMPC_Lambda[7, 3]) + (aMatA[4, 7] * aMPC_Lambda[7, 4]) + (aMatA[5, 7] * aMPC_Lambda[7, 5]) + (aMatA[6, 7] * aMPC_Lambda[7, 6]) + (aMatA[7, 7] * aMPC_Lambda[7, 7]) + (aMatA[8, 7] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[6, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[7, 1]) + (aMatA[2, 8] * aMPC_Lambda[7, 2]) + (aMatA[3, 8] * aMPC_Lambda[7, 3]) + (aMatA[4, 8] * aMPC_Lambda[7, 4]) + (aMatA[5, 8] * aMPC_Lambda[7, 5]) + (aMatA[6, 8] * aMPC_Lambda[7, 6]) + (aMatA[7, 8] * aMPC_Lambda[7, 7]) + (aMatA[8, 8] * aMPC_Lambda[7, 8]));
aMPC_GradU[6, 1] := ((aMatB[1, 1] * aMPC_Lambda[7, 1]) + (aMatB[2, 1] * aMPC_Lambda[7, 2]) + (aMatB[3, 1] * aMPC_Lambda[7, 3]) + (aMatB[4, 1] * aMPC_Lambda[7, 4]) + (aMatB[5, 1] * aMPC_Lambda[7, 5]) + (aMatB[6, 1] * aMPC_Lambda[7, 6]) + (aMatB[7, 1] * aMPC_Lambda[7, 7]) + (aMatB[8, 1] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[6, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1]));
aMPC_PlanU[6, 1] := aMPC_PlanU[6, 1] - (rMPC_StepAlpha * aMPC_GradU[6, 1]);
IF aMPC_PlanU[6, 1] < aMPC_Umin[1] THEN aMPC_PlanU[6, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[6, 1] > aMPC_Umax[1] THEN aMPC_PlanU[6, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[6, 2] := ((aMatB[1, 2] * aMPC_Lambda[7, 1]) + (aMatB[2, 2] * aMPC_Lambda[7, 2]) + (aMatB[3, 2] * aMPC_Lambda[7, 3]) + (aMatB[4, 2] * aMPC_Lambda[7, 4]) + (aMatB[5, 2] * aMPC_Lambda[7, 5]) + (aMatB[6, 2] * aMPC_Lambda[7, 6]) + (aMatB[7, 2] * aMPC_Lambda[7, 7]) + (aMatB[8, 2] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[6, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2]));
aMPC_PlanU[6, 2] := aMPC_PlanU[6, 2] - (rMPC_StepAlpha * aMPC_GradU[6, 2]);
IF aMPC_PlanU[6, 2] < aMPC_Umin[2] THEN aMPC_PlanU[6, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[6, 2] > aMPC_Umax[2] THEN aMPC_PlanU[6, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[6, 3] := ((aMatB[1, 3] * aMPC_Lambda[7, 1]) + (aMatB[2, 3] * aMPC_Lambda[7, 2]) + (aMatB[3, 3] * aMPC_Lambda[7, 3]) + (aMatB[4, 3] * aMPC_Lambda[7, 4]) + (aMatB[5, 3] * aMPC_Lambda[7, 5]) + (aMatB[6, 3] * aMPC_Lambda[7, 6]) + (aMatB[7, 3] * aMPC_Lambda[7, 7]) + (aMatB[8, 3] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[6, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3]));
aMPC_PlanU[6, 3] := aMPC_PlanU[6, 3] - (rMPC_StepAlpha * aMPC_GradU[6, 3]);
IF aMPC_PlanU[6, 3] < aMPC_Umin[3] THEN aMPC_PlanU[6, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[6, 3] > aMPC_Umax[3] THEN aMPC_PlanU[6, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[6, 4] := ((aMatB[1, 4] * aMPC_Lambda[7, 1]) + (aMatB[2, 4] * aMPC_Lambda[7, 2]) + (aMatB[3, 4] * aMPC_Lambda[7, 3]) + (aMatB[4, 4] * aMPC_Lambda[7, 4]) + (aMatB[5, 4] * aMPC_Lambda[7, 5]) + (aMatB[6, 4] * aMPC_Lambda[7, 6]) + (aMatB[7, 4] * aMPC_Lambda[7, 7]) + (aMatB[8, 4] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[6, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4]));
aMPC_PlanU[6, 4] := aMPC_PlanU[6, 4] - (rMPC_StepAlpha * aMPC_GradU[6, 4]);
IF aMPC_PlanU[6, 4] < aMPC_Umin[4] THEN aMPC_PlanU[6, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[6, 4] > aMPC_Umax[4] THEN aMPC_PlanU[6, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[6, 5] := ((aMatB[1, 5] * aMPC_Lambda[7, 1]) + (aMatB[2, 5] * aMPC_Lambda[7, 2]) + (aMatB[3, 5] * aMPC_Lambda[7, 3]) + (aMatB[4, 5] * aMPC_Lambda[7, 4]) + (aMatB[5, 5] * aMPC_Lambda[7, 5]) + (aMatB[6, 5] * aMPC_Lambda[7, 6]) + (aMatB[7, 5] * aMPC_Lambda[7, 7]) + (aMatB[8, 5] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[6, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5]));
aMPC_PlanU[6, 5] := aMPC_PlanU[6, 5] - (rMPC_StepAlpha * aMPC_GradU[6, 5]);
IF aMPC_PlanU[6, 5] < aMPC_Umin[5] THEN aMPC_PlanU[6, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[6, 5] > aMPC_Umax[5] THEN aMPC_PlanU[6, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[6, 6] := ((aMatB[1, 6] * aMPC_Lambda[7, 1]) + (aMatB[2, 6] * aMPC_Lambda[7, 2]) + (aMatB[3, 6] * aMPC_Lambda[7, 3]) + (aMatB[4, 6] * aMPC_Lambda[7, 4]) + (aMatB[5, 6] * aMPC_Lambda[7, 5]) + (aMatB[6, 6] * aMPC_Lambda[7, 6]) + (aMatB[7, 6] * aMPC_Lambda[7, 7]) + (aMatB[8, 6] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[6, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6]));
aMPC_PlanU[6, 6] := aMPC_PlanU[6, 6] - (rMPC_StepAlpha * aMPC_GradU[6, 6]);
IF aMPC_PlanU[6, 6] < aMPC_Umin[6] THEN aMPC_PlanU[6, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[6, 6] > aMPC_Umax[6] THEN aMPC_PlanU[6, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[5] & Control Gradient dJ/du[5] *)
aMPC_Lambda[5, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[5, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[6, 1]) + (aMatA[2, 1] * aMPC_Lambda[6, 2]) + (aMatA[3, 1] * aMPC_Lambda[6, 3]) + (aMatA[4, 1] * aMPC_Lambda[6, 4]) + (aMatA[5, 1] * aMPC_Lambda[6, 5]) + (aMatA[6, 1] * aMPC_Lambda[6, 6]) + (aMatA[7, 1] * aMPC_Lambda[6, 7]) + (aMatA[8, 1] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[5, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[6, 1]) + (aMatA[2, 2] * aMPC_Lambda[6, 2]) + (aMatA[3, 2] * aMPC_Lambda[6, 3]) + (aMatA[4, 2] * aMPC_Lambda[6, 4]) + (aMatA[5, 2] * aMPC_Lambda[6, 5]) + (aMatA[6, 2] * aMPC_Lambda[6, 6]) + (aMatA[7, 2] * aMPC_Lambda[6, 7]) + (aMatA[8, 2] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[5, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[6, 1]) + (aMatA[2, 3] * aMPC_Lambda[6, 2]) + (aMatA[3, 3] * aMPC_Lambda[6, 3]) + (aMatA[4, 3] * aMPC_Lambda[6, 4]) + (aMatA[5, 3] * aMPC_Lambda[6, 5]) + (aMatA[6, 3] * aMPC_Lambda[6, 6]) + (aMatA[7, 3] * aMPC_Lambda[6, 7]) + (aMatA[8, 3] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[5, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[6, 1]) + (aMatA[2, 4] * aMPC_Lambda[6, 2]) + (aMatA[3, 4] * aMPC_Lambda[6, 3]) + (aMatA[4, 4] * aMPC_Lambda[6, 4]) + (aMatA[5, 4] * aMPC_Lambda[6, 5]) + (aMatA[6, 4] * aMPC_Lambda[6, 6]) + (aMatA[7, 4] * aMPC_Lambda[6, 7]) + (aMatA[8, 4] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[5, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[6, 1]) + (aMatA[2, 5] * aMPC_Lambda[6, 2]) + (aMatA[3, 5] * aMPC_Lambda[6, 3]) + (aMatA[4, 5] * aMPC_Lambda[6, 4]) + (aMatA[5, 5] * aMPC_Lambda[6, 5]) + (aMatA[6, 5] * aMPC_Lambda[6, 6]) + (aMatA[7, 5] * aMPC_Lambda[6, 7]) + (aMatA[8, 5] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[5, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[6, 1]) + (aMatA[2, 6] * aMPC_Lambda[6, 2]) + (aMatA[3, 6] * aMPC_Lambda[6, 3]) + (aMatA[4, 6] * aMPC_Lambda[6, 4]) + (aMatA[5, 6] * aMPC_Lambda[6, 5]) + (aMatA[6, 6] * aMPC_Lambda[6, 6]) + (aMatA[7, 6] * aMPC_Lambda[6, 7]) + (aMatA[8, 6] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[5, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[6, 1]) + (aMatA[2, 7] * aMPC_Lambda[6, 2]) + (aMatA[3, 7] * aMPC_Lambda[6, 3]) + (aMatA[4, 7] * aMPC_Lambda[6, 4]) + (aMatA[5, 7] * aMPC_Lambda[6, 5]) + (aMatA[6, 7] * aMPC_Lambda[6, 6]) + (aMatA[7, 7] * aMPC_Lambda[6, 7]) + (aMatA[8, 7] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[5, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[6, 1]) + (aMatA[2, 8] * aMPC_Lambda[6, 2]) + (aMatA[3, 8] * aMPC_Lambda[6, 3]) + (aMatA[4, 8] * aMPC_Lambda[6, 4]) + (aMatA[5, 8] * aMPC_Lambda[6, 5]) + (aMatA[6, 8] * aMPC_Lambda[6, 6]) + (aMatA[7, 8] * aMPC_Lambda[6, 7]) + (aMatA[8, 8] * aMPC_Lambda[6, 8]));
aMPC_GradU[5, 1] := ((aMatB[1, 1] * aMPC_Lambda[6, 1]) + (aMatB[2, 1] * aMPC_Lambda[6, 2]) + (aMatB[3, 1] * aMPC_Lambda[6, 3]) + (aMatB[4, 1] * aMPC_Lambda[6, 4]) + (aMatB[5, 1] * aMPC_Lambda[6, 5]) + (aMatB[6, 1] * aMPC_Lambda[6, 6]) + (aMatB[7, 1] * aMPC_Lambda[6, 7]) + (aMatB[8, 1] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[5, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1]));
aMPC_PlanU[5, 1] := aMPC_PlanU[5, 1] - (rMPC_StepAlpha * aMPC_GradU[5, 1]);
IF aMPC_PlanU[5, 1] < aMPC_Umin[1] THEN aMPC_PlanU[5, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[5, 1] > aMPC_Umax[1] THEN aMPC_PlanU[5, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[5, 2] := ((aMatB[1, 2] * aMPC_Lambda[6, 1]) + (aMatB[2, 2] * aMPC_Lambda[6, 2]) + (aMatB[3, 2] * aMPC_Lambda[6, 3]) + (aMatB[4, 2] * aMPC_Lambda[6, 4]) + (aMatB[5, 2] * aMPC_Lambda[6, 5]) + (aMatB[6, 2] * aMPC_Lambda[6, 6]) + (aMatB[7, 2] * aMPC_Lambda[6, 7]) + (aMatB[8, 2] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[5, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2]));
aMPC_PlanU[5, 2] := aMPC_PlanU[5, 2] - (rMPC_StepAlpha * aMPC_GradU[5, 2]);
IF aMPC_PlanU[5, 2] < aMPC_Umin[2] THEN aMPC_PlanU[5, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[5, 2] > aMPC_Umax[2] THEN aMPC_PlanU[5, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[5, 3] := ((aMatB[1, 3] * aMPC_Lambda[6, 1]) + (aMatB[2, 3] * aMPC_Lambda[6, 2]) + (aMatB[3, 3] * aMPC_Lambda[6, 3]) + (aMatB[4, 3] * aMPC_Lambda[6, 4]) + (aMatB[5, 3] * aMPC_Lambda[6, 5]) + (aMatB[6, 3] * aMPC_Lambda[6, 6]) + (aMatB[7, 3] * aMPC_Lambda[6, 7]) + (aMatB[8, 3] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[5, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3]));
aMPC_PlanU[5, 3] := aMPC_PlanU[5, 3] - (rMPC_StepAlpha * aMPC_GradU[5, 3]);
IF aMPC_PlanU[5, 3] < aMPC_Umin[3] THEN aMPC_PlanU[5, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[5, 3] > aMPC_Umax[3] THEN aMPC_PlanU[5, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[5, 4] := ((aMatB[1, 4] * aMPC_Lambda[6, 1]) + (aMatB[2, 4] * aMPC_Lambda[6, 2]) + (aMatB[3, 4] * aMPC_Lambda[6, 3]) + (aMatB[4, 4] * aMPC_Lambda[6, 4]) + (aMatB[5, 4] * aMPC_Lambda[6, 5]) + (aMatB[6, 4] * aMPC_Lambda[6, 6]) + (aMatB[7, 4] * aMPC_Lambda[6, 7]) + (aMatB[8, 4] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[5, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4]));
aMPC_PlanU[5, 4] := aMPC_PlanU[5, 4] - (rMPC_StepAlpha * aMPC_GradU[5, 4]);
IF aMPC_PlanU[5, 4] < aMPC_Umin[4] THEN aMPC_PlanU[5, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[5, 4] > aMPC_Umax[4] THEN aMPC_PlanU[5, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[5, 5] := ((aMatB[1, 5] * aMPC_Lambda[6, 1]) + (aMatB[2, 5] * aMPC_Lambda[6, 2]) + (aMatB[3, 5] * aMPC_Lambda[6, 3]) + (aMatB[4, 5] * aMPC_Lambda[6, 4]) + (aMatB[5, 5] * aMPC_Lambda[6, 5]) + (aMatB[6, 5] * aMPC_Lambda[6, 6]) + (aMatB[7, 5] * aMPC_Lambda[6, 7]) + (aMatB[8, 5] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[5, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5]));
aMPC_PlanU[5, 5] := aMPC_PlanU[5, 5] - (rMPC_StepAlpha * aMPC_GradU[5, 5]);
IF aMPC_PlanU[5, 5] < aMPC_Umin[5] THEN aMPC_PlanU[5, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[5, 5] > aMPC_Umax[5] THEN aMPC_PlanU[5, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[5, 6] := ((aMatB[1, 6] * aMPC_Lambda[6, 1]) + (aMatB[2, 6] * aMPC_Lambda[6, 2]) + (aMatB[3, 6] * aMPC_Lambda[6, 3]) + (aMatB[4, 6] * aMPC_Lambda[6, 4]) + (aMatB[5, 6] * aMPC_Lambda[6, 5]) + (aMatB[6, 6] * aMPC_Lambda[6, 6]) + (aMatB[7, 6] * aMPC_Lambda[6, 7]) + (aMatB[8, 6] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[5, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6]));
aMPC_PlanU[5, 6] := aMPC_PlanU[5, 6] - (rMPC_StepAlpha * aMPC_GradU[5, 6]);
IF aMPC_PlanU[5, 6] < aMPC_Umin[6] THEN aMPC_PlanU[5, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[5, 6] > aMPC_Umax[6] THEN aMPC_PlanU[5, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[4] & Control Gradient dJ/du[4] *)
aMPC_Lambda[4, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[4, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[5, 1]) + (aMatA[2, 1] * aMPC_Lambda[5, 2]) + (aMatA[3, 1] * aMPC_Lambda[5, 3]) + (aMatA[4, 1] * aMPC_Lambda[5, 4]) + (aMatA[5, 1] * aMPC_Lambda[5, 5]) + (aMatA[6, 1] * aMPC_Lambda[5, 6]) + (aMatA[7, 1] * aMPC_Lambda[5, 7]) + (aMatA[8, 1] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[4, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[5, 1]) + (aMatA[2, 2] * aMPC_Lambda[5, 2]) + (aMatA[3, 2] * aMPC_Lambda[5, 3]) + (aMatA[4, 2] * aMPC_Lambda[5, 4]) + (aMatA[5, 2] * aMPC_Lambda[5, 5]) + (aMatA[6, 2] * aMPC_Lambda[5, 6]) + (aMatA[7, 2] * aMPC_Lambda[5, 7]) + (aMatA[8, 2] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[4, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[5, 1]) + (aMatA[2, 3] * aMPC_Lambda[5, 2]) + (aMatA[3, 3] * aMPC_Lambda[5, 3]) + (aMatA[4, 3] * aMPC_Lambda[5, 4]) + (aMatA[5, 3] * aMPC_Lambda[5, 5]) + (aMatA[6, 3] * aMPC_Lambda[5, 6]) + (aMatA[7, 3] * aMPC_Lambda[5, 7]) + (aMatA[8, 3] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[4, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[5, 1]) + (aMatA[2, 4] * aMPC_Lambda[5, 2]) + (aMatA[3, 4] * aMPC_Lambda[5, 3]) + (aMatA[4, 4] * aMPC_Lambda[5, 4]) + (aMatA[5, 4] * aMPC_Lambda[5, 5]) + (aMatA[6, 4] * aMPC_Lambda[5, 6]) + (aMatA[7, 4] * aMPC_Lambda[5, 7]) + (aMatA[8, 4] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[4, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[5, 1]) + (aMatA[2, 5] * aMPC_Lambda[5, 2]) + (aMatA[3, 5] * aMPC_Lambda[5, 3]) + (aMatA[4, 5] * aMPC_Lambda[5, 4]) + (aMatA[5, 5] * aMPC_Lambda[5, 5]) + (aMatA[6, 5] * aMPC_Lambda[5, 6]) + (aMatA[7, 5] * aMPC_Lambda[5, 7]) + (aMatA[8, 5] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[4, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[5, 1]) + (aMatA[2, 6] * aMPC_Lambda[5, 2]) + (aMatA[3, 6] * aMPC_Lambda[5, 3]) + (aMatA[4, 6] * aMPC_Lambda[5, 4]) + (aMatA[5, 6] * aMPC_Lambda[5, 5]) + (aMatA[6, 6] * aMPC_Lambda[5, 6]) + (aMatA[7, 6] * aMPC_Lambda[5, 7]) + (aMatA[8, 6] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[4, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[5, 1]) + (aMatA[2, 7] * aMPC_Lambda[5, 2]) + (aMatA[3, 7] * aMPC_Lambda[5, 3]) + (aMatA[4, 7] * aMPC_Lambda[5, 4]) + (aMatA[5, 7] * aMPC_Lambda[5, 5]) + (aMatA[6, 7] * aMPC_Lambda[5, 6]) + (aMatA[7, 7] * aMPC_Lambda[5, 7]) + (aMatA[8, 7] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[4, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[5, 1]) + (aMatA[2, 8] * aMPC_Lambda[5, 2]) + (aMatA[3, 8] * aMPC_Lambda[5, 3]) + (aMatA[4, 8] * aMPC_Lambda[5, 4]) + (aMatA[5, 8] * aMPC_Lambda[5, 5]) + (aMatA[6, 8] * aMPC_Lambda[5, 6]) + (aMatA[7, 8] * aMPC_Lambda[5, 7]) + (aMatA[8, 8] * aMPC_Lambda[5, 8]));
aMPC_GradU[4, 1] := ((aMatB[1, 1] * aMPC_Lambda[5, 1]) + (aMatB[2, 1] * aMPC_Lambda[5, 2]) + (aMatB[3, 1] * aMPC_Lambda[5, 3]) + (aMatB[4, 1] * aMPC_Lambda[5, 4]) + (aMatB[5, 1] * aMPC_Lambda[5, 5]) + (aMatB[6, 1] * aMPC_Lambda[5, 6]) + (aMatB[7, 1] * aMPC_Lambda[5, 7]) + (aMatB[8, 1] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[4, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1]));
aMPC_PlanU[4, 1] := aMPC_PlanU[4, 1] - (rMPC_StepAlpha * aMPC_GradU[4, 1]);
IF aMPC_PlanU[4, 1] < aMPC_Umin[1] THEN aMPC_PlanU[4, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[4, 1] > aMPC_Umax[1] THEN aMPC_PlanU[4, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[4, 2] := ((aMatB[1, 2] * aMPC_Lambda[5, 1]) + (aMatB[2, 2] * aMPC_Lambda[5, 2]) + (aMatB[3, 2] * aMPC_Lambda[5, 3]) + (aMatB[4, 2] * aMPC_Lambda[5, 4]) + (aMatB[5, 2] * aMPC_Lambda[5, 5]) + (aMatB[6, 2] * aMPC_Lambda[5, 6]) + (aMatB[7, 2] * aMPC_Lambda[5, 7]) + (aMatB[8, 2] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[4, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2]));
aMPC_PlanU[4, 2] := aMPC_PlanU[4, 2] - (rMPC_StepAlpha * aMPC_GradU[4, 2]);
IF aMPC_PlanU[4, 2] < aMPC_Umin[2] THEN aMPC_PlanU[4, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[4, 2] > aMPC_Umax[2] THEN aMPC_PlanU[4, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[4, 3] := ((aMatB[1, 3] * aMPC_Lambda[5, 1]) + (aMatB[2, 3] * aMPC_Lambda[5, 2]) + (aMatB[3, 3] * aMPC_Lambda[5, 3]) + (aMatB[4, 3] * aMPC_Lambda[5, 4]) + (aMatB[5, 3] * aMPC_Lambda[5, 5]) + (aMatB[6, 3] * aMPC_Lambda[5, 6]) + (aMatB[7, 3] * aMPC_Lambda[5, 7]) + (aMatB[8, 3] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[4, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3]));
aMPC_PlanU[4, 3] := aMPC_PlanU[4, 3] - (rMPC_StepAlpha * aMPC_GradU[4, 3]);
IF aMPC_PlanU[4, 3] < aMPC_Umin[3] THEN aMPC_PlanU[4, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[4, 3] > aMPC_Umax[3] THEN aMPC_PlanU[4, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[4, 4] := ((aMatB[1, 4] * aMPC_Lambda[5, 1]) + (aMatB[2, 4] * aMPC_Lambda[5, 2]) + (aMatB[3, 4] * aMPC_Lambda[5, 3]) + (aMatB[4, 4] * aMPC_Lambda[5, 4]) + (aMatB[5, 4] * aMPC_Lambda[5, 5]) + (aMatB[6, 4] * aMPC_Lambda[5, 6]) + (aMatB[7, 4] * aMPC_Lambda[5, 7]) + (aMatB[8, 4] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[4, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4]));
aMPC_PlanU[4, 4] := aMPC_PlanU[4, 4] - (rMPC_StepAlpha * aMPC_GradU[4, 4]);
IF aMPC_PlanU[4, 4] < aMPC_Umin[4] THEN aMPC_PlanU[4, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[4, 4] > aMPC_Umax[4] THEN aMPC_PlanU[4, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[4, 5] := ((aMatB[1, 5] * aMPC_Lambda[5, 1]) + (aMatB[2, 5] * aMPC_Lambda[5, 2]) + (aMatB[3, 5] * aMPC_Lambda[5, 3]) + (aMatB[4, 5] * aMPC_Lambda[5, 4]) + (aMatB[5, 5] * aMPC_Lambda[5, 5]) + (aMatB[6, 5] * aMPC_Lambda[5, 6]) + (aMatB[7, 5] * aMPC_Lambda[5, 7]) + (aMatB[8, 5] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[4, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5]));
aMPC_PlanU[4, 5] := aMPC_PlanU[4, 5] - (rMPC_StepAlpha * aMPC_GradU[4, 5]);
IF aMPC_PlanU[4, 5] < aMPC_Umin[5] THEN aMPC_PlanU[4, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[4, 5] > aMPC_Umax[5] THEN aMPC_PlanU[4, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[4, 6] := ((aMatB[1, 6] * aMPC_Lambda[5, 1]) + (aMatB[2, 6] * aMPC_Lambda[5, 2]) + (aMatB[3, 6] * aMPC_Lambda[5, 3]) + (aMatB[4, 6] * aMPC_Lambda[5, 4]) + (aMatB[5, 6] * aMPC_Lambda[5, 5]) + (aMatB[6, 6] * aMPC_Lambda[5, 6]) + (aMatB[7, 6] * aMPC_Lambda[5, 7]) + (aMatB[8, 6] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[4, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6]));
aMPC_PlanU[4, 6] := aMPC_PlanU[4, 6] - (rMPC_StepAlpha * aMPC_GradU[4, 6]);
IF aMPC_PlanU[4, 6] < aMPC_Umin[6] THEN aMPC_PlanU[4, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[4, 6] > aMPC_Umax[6] THEN aMPC_PlanU[4, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[3] & Control Gradient dJ/du[3] *)
aMPC_Lambda[3, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[3, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[4, 1]) + (aMatA[2, 1] * aMPC_Lambda[4, 2]) + (aMatA[3, 1] * aMPC_Lambda[4, 3]) + (aMatA[4, 1] * aMPC_Lambda[4, 4]) + (aMatA[5, 1] * aMPC_Lambda[4, 5]) + (aMatA[6, 1] * aMPC_Lambda[4, 6]) + (aMatA[7, 1] * aMPC_Lambda[4, 7]) + (aMatA[8, 1] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[3, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[4, 1]) + (aMatA[2, 2] * aMPC_Lambda[4, 2]) + (aMatA[3, 2] * aMPC_Lambda[4, 3]) + (aMatA[4, 2] * aMPC_Lambda[4, 4]) + (aMatA[5, 2] * aMPC_Lambda[4, 5]) + (aMatA[6, 2] * aMPC_Lambda[4, 6]) + (aMatA[7, 2] * aMPC_Lambda[4, 7]) + (aMatA[8, 2] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[3, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[4, 1]) + (aMatA[2, 3] * aMPC_Lambda[4, 2]) + (aMatA[3, 3] * aMPC_Lambda[4, 3]) + (aMatA[4, 3] * aMPC_Lambda[4, 4]) + (aMatA[5, 3] * aMPC_Lambda[4, 5]) + (aMatA[6, 3] * aMPC_Lambda[4, 6]) + (aMatA[7, 3] * aMPC_Lambda[4, 7]) + (aMatA[8, 3] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[3, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[4, 1]) + (aMatA[2, 4] * aMPC_Lambda[4, 2]) + (aMatA[3, 4] * aMPC_Lambda[4, 3]) + (aMatA[4, 4] * aMPC_Lambda[4, 4]) + (aMatA[5, 4] * aMPC_Lambda[4, 5]) + (aMatA[6, 4] * aMPC_Lambda[4, 6]) + (aMatA[7, 4] * aMPC_Lambda[4, 7]) + (aMatA[8, 4] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[3, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[4, 1]) + (aMatA[2, 5] * aMPC_Lambda[4, 2]) + (aMatA[3, 5] * aMPC_Lambda[4, 3]) + (aMatA[4, 5] * aMPC_Lambda[4, 4]) + (aMatA[5, 5] * aMPC_Lambda[4, 5]) + (aMatA[6, 5] * aMPC_Lambda[4, 6]) + (aMatA[7, 5] * aMPC_Lambda[4, 7]) + (aMatA[8, 5] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[3, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[4, 1]) + (aMatA[2, 6] * aMPC_Lambda[4, 2]) + (aMatA[3, 6] * aMPC_Lambda[4, 3]) + (aMatA[4, 6] * aMPC_Lambda[4, 4]) + (aMatA[5, 6] * aMPC_Lambda[4, 5]) + (aMatA[6, 6] * aMPC_Lambda[4, 6]) + (aMatA[7, 6] * aMPC_Lambda[4, 7]) + (aMatA[8, 6] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[3, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[4, 1]) + (aMatA[2, 7] * aMPC_Lambda[4, 2]) + (aMatA[3, 7] * aMPC_Lambda[4, 3]) + (aMatA[4, 7] * aMPC_Lambda[4, 4]) + (aMatA[5, 7] * aMPC_Lambda[4, 5]) + (aMatA[6, 7] * aMPC_Lambda[4, 6]) + (aMatA[7, 7] * aMPC_Lambda[4, 7]) + (aMatA[8, 7] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[3, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[4, 1]) + (aMatA[2, 8] * aMPC_Lambda[4, 2]) + (aMatA[3, 8] * aMPC_Lambda[4, 3]) + (aMatA[4, 8] * aMPC_Lambda[4, 4]) + (aMatA[5, 8] * aMPC_Lambda[4, 5]) + (aMatA[6, 8] * aMPC_Lambda[4, 6]) + (aMatA[7, 8] * aMPC_Lambda[4, 7]) + (aMatA[8, 8] * aMPC_Lambda[4, 8]));
aMPC_GradU[3, 1] := ((aMatB[1, 1] * aMPC_Lambda[4, 1]) + (aMatB[2, 1] * aMPC_Lambda[4, 2]) + (aMatB[3, 1] * aMPC_Lambda[4, 3]) + (aMatB[4, 1] * aMPC_Lambda[4, 4]) + (aMatB[5, 1] * aMPC_Lambda[4, 5]) + (aMatB[6, 1] * aMPC_Lambda[4, 6]) + (aMatB[7, 1] * aMPC_Lambda[4, 7]) + (aMatB[8, 1] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[3, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1]));
aMPC_PlanU[3, 1] := aMPC_PlanU[3, 1] - (rMPC_StepAlpha * aMPC_GradU[3, 1]);
IF aMPC_PlanU[3, 1] < aMPC_Umin[1] THEN aMPC_PlanU[3, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[3, 1] > aMPC_Umax[1] THEN aMPC_PlanU[3, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[3, 2] := ((aMatB[1, 2] * aMPC_Lambda[4, 1]) + (aMatB[2, 2] * aMPC_Lambda[4, 2]) + (aMatB[3, 2] * aMPC_Lambda[4, 3]) + (aMatB[4, 2] * aMPC_Lambda[4, 4]) + (aMatB[5, 2] * aMPC_Lambda[4, 5]) + (aMatB[6, 2] * aMPC_Lambda[4, 6]) + (aMatB[7, 2] * aMPC_Lambda[4, 7]) + (aMatB[8, 2] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[3, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2]));
aMPC_PlanU[3, 2] := aMPC_PlanU[3, 2] - (rMPC_StepAlpha * aMPC_GradU[3, 2]);
IF aMPC_PlanU[3, 2] < aMPC_Umin[2] THEN aMPC_PlanU[3, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[3, 2] > aMPC_Umax[2] THEN aMPC_PlanU[3, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[3, 3] := ((aMatB[1, 3] * aMPC_Lambda[4, 1]) + (aMatB[2, 3] * aMPC_Lambda[4, 2]) + (aMatB[3, 3] * aMPC_Lambda[4, 3]) + (aMatB[4, 3] * aMPC_Lambda[4, 4]) + (aMatB[5, 3] * aMPC_Lambda[4, 5]) + (aMatB[6, 3] * aMPC_Lambda[4, 6]) + (aMatB[7, 3] * aMPC_Lambda[4, 7]) + (aMatB[8, 3] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[3, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3]));
aMPC_PlanU[3, 3] := aMPC_PlanU[3, 3] - (rMPC_StepAlpha * aMPC_GradU[3, 3]);
IF aMPC_PlanU[3, 3] < aMPC_Umin[3] THEN aMPC_PlanU[3, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[3, 3] > aMPC_Umax[3] THEN aMPC_PlanU[3, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[3, 4] := ((aMatB[1, 4] * aMPC_Lambda[4, 1]) + (aMatB[2, 4] * aMPC_Lambda[4, 2]) + (aMatB[3, 4] * aMPC_Lambda[4, 3]) + (aMatB[4, 4] * aMPC_Lambda[4, 4]) + (aMatB[5, 4] * aMPC_Lambda[4, 5]) + (aMatB[6, 4] * aMPC_Lambda[4, 6]) + (aMatB[7, 4] * aMPC_Lambda[4, 7]) + (aMatB[8, 4] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[3, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4]));
aMPC_PlanU[3, 4] := aMPC_PlanU[3, 4] - (rMPC_StepAlpha * aMPC_GradU[3, 4]);
IF aMPC_PlanU[3, 4] < aMPC_Umin[4] THEN aMPC_PlanU[3, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[3, 4] > aMPC_Umax[4] THEN aMPC_PlanU[3, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[3, 5] := ((aMatB[1, 5] * aMPC_Lambda[4, 1]) + (aMatB[2, 5] * aMPC_Lambda[4, 2]) + (aMatB[3, 5] * aMPC_Lambda[4, 3]) + (aMatB[4, 5] * aMPC_Lambda[4, 4]) + (aMatB[5, 5] * aMPC_Lambda[4, 5]) + (aMatB[6, 5] * aMPC_Lambda[4, 6]) + (aMatB[7, 5] * aMPC_Lambda[4, 7]) + (aMatB[8, 5] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[3, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5]));
aMPC_PlanU[3, 5] := aMPC_PlanU[3, 5] - (rMPC_StepAlpha * aMPC_GradU[3, 5]);
IF aMPC_PlanU[3, 5] < aMPC_Umin[5] THEN aMPC_PlanU[3, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[3, 5] > aMPC_Umax[5] THEN aMPC_PlanU[3, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[3, 6] := ((aMatB[1, 6] * aMPC_Lambda[4, 1]) + (aMatB[2, 6] * aMPC_Lambda[4, 2]) + (aMatB[3, 6] * aMPC_Lambda[4, 3]) + (aMatB[4, 6] * aMPC_Lambda[4, 4]) + (aMatB[5, 6] * aMPC_Lambda[4, 5]) + (aMatB[6, 6] * aMPC_Lambda[4, 6]) + (aMatB[7, 6] * aMPC_Lambda[4, 7]) + (aMatB[8, 6] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[3, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6]));
aMPC_PlanU[3, 6] := aMPC_PlanU[3, 6] - (rMPC_StepAlpha * aMPC_GradU[3, 6]);
IF aMPC_PlanU[3, 6] < aMPC_Umin[6] THEN aMPC_PlanU[3, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[3, 6] > aMPC_Umax[6] THEN aMPC_PlanU[3, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[2] & Control Gradient dJ/du[2] *)
aMPC_Lambda[2, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[2, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[3, 1]) + (aMatA[2, 1] * aMPC_Lambda[3, 2]) + (aMatA[3, 1] * aMPC_Lambda[3, 3]) + (aMatA[4, 1] * aMPC_Lambda[3, 4]) + (aMatA[5, 1] * aMPC_Lambda[3, 5]) + (aMatA[6, 1] * aMPC_Lambda[3, 6]) + (aMatA[7, 1] * aMPC_Lambda[3, 7]) + (aMatA[8, 1] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[2, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[3, 1]) + (aMatA[2, 2] * aMPC_Lambda[3, 2]) + (aMatA[3, 2] * aMPC_Lambda[3, 3]) + (aMatA[4, 2] * aMPC_Lambda[3, 4]) + (aMatA[5, 2] * aMPC_Lambda[3, 5]) + (aMatA[6, 2] * aMPC_Lambda[3, 6]) + (aMatA[7, 2] * aMPC_Lambda[3, 7]) + (aMatA[8, 2] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[2, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[3, 1]) + (aMatA[2, 3] * aMPC_Lambda[3, 2]) + (aMatA[3, 3] * aMPC_Lambda[3, 3]) + (aMatA[4, 3] * aMPC_Lambda[3, 4]) + (aMatA[5, 3] * aMPC_Lambda[3, 5]) + (aMatA[6, 3] * aMPC_Lambda[3, 6]) + (aMatA[7, 3] * aMPC_Lambda[3, 7]) + (aMatA[8, 3] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[2, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[3, 1]) + (aMatA[2, 4] * aMPC_Lambda[3, 2]) + (aMatA[3, 4] * aMPC_Lambda[3, 3]) + (aMatA[4, 4] * aMPC_Lambda[3, 4]) + (aMatA[5, 4] * aMPC_Lambda[3, 5]) + (aMatA[6, 4] * aMPC_Lambda[3, 6]) + (aMatA[7, 4] * aMPC_Lambda[3, 7]) + (aMatA[8, 4] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[2, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[3, 1]) + (aMatA[2, 5] * aMPC_Lambda[3, 2]) + (aMatA[3, 5] * aMPC_Lambda[3, 3]) + (aMatA[4, 5] * aMPC_Lambda[3, 4]) + (aMatA[5, 5] * aMPC_Lambda[3, 5]) + (aMatA[6, 5] * aMPC_Lambda[3, 6]) + (aMatA[7, 5] * aMPC_Lambda[3, 7]) + (aMatA[8, 5] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[2, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[3, 1]) + (aMatA[2, 6] * aMPC_Lambda[3, 2]) + (aMatA[3, 6] * aMPC_Lambda[3, 3]) + (aMatA[4, 6] * aMPC_Lambda[3, 4]) + (aMatA[5, 6] * aMPC_Lambda[3, 5]) + (aMatA[6, 6] * aMPC_Lambda[3, 6]) + (aMatA[7, 6] * aMPC_Lambda[3, 7]) + (aMatA[8, 6] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[2, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[3, 1]) + (aMatA[2, 7] * aMPC_Lambda[3, 2]) + (aMatA[3, 7] * aMPC_Lambda[3, 3]) + (aMatA[4, 7] * aMPC_Lambda[3, 4]) + (aMatA[5, 7] * aMPC_Lambda[3, 5]) + (aMatA[6, 7] * aMPC_Lambda[3, 6]) + (aMatA[7, 7] * aMPC_Lambda[3, 7]) + (aMatA[8, 7] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[2, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[3, 1]) + (aMatA[2, 8] * aMPC_Lambda[3, 2]) + (aMatA[3, 8] * aMPC_Lambda[3, 3]) + (aMatA[4, 8] * aMPC_Lambda[3, 4]) + (aMatA[5, 8] * aMPC_Lambda[3, 5]) + (aMatA[6, 8] * aMPC_Lambda[3, 6]) + (aMatA[7, 8] * aMPC_Lambda[3, 7]) + (aMatA[8, 8] * aMPC_Lambda[3, 8]));
aMPC_GradU[2, 1] := ((aMatB[1, 1] * aMPC_Lambda[3, 1]) + (aMatB[2, 1] * aMPC_Lambda[3, 2]) + (aMatB[3, 1] * aMPC_Lambda[3, 3]) + (aMatB[4, 1] * aMPC_Lambda[3, 4]) + (aMatB[5, 1] * aMPC_Lambda[3, 5]) + (aMatB[6, 1] * aMPC_Lambda[3, 6]) + (aMatB[7, 1] * aMPC_Lambda[3, 7]) + (aMatB[8, 1] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[2, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1]));
aMPC_PlanU[2, 1] := aMPC_PlanU[2, 1] - (rMPC_StepAlpha * aMPC_GradU[2, 1]);
IF aMPC_PlanU[2, 1] < aMPC_Umin[1] THEN aMPC_PlanU[2, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[2, 1] > aMPC_Umax[1] THEN aMPC_PlanU[2, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[2, 2] := ((aMatB[1, 2] * aMPC_Lambda[3, 1]) + (aMatB[2, 2] * aMPC_Lambda[3, 2]) + (aMatB[3, 2] * aMPC_Lambda[3, 3]) + (aMatB[4, 2] * aMPC_Lambda[3, 4]) + (aMatB[5, 2] * aMPC_Lambda[3, 5]) + (aMatB[6, 2] * aMPC_Lambda[3, 6]) + (aMatB[7, 2] * aMPC_Lambda[3, 7]) + (aMatB[8, 2] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[2, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2]));
aMPC_PlanU[2, 2] := aMPC_PlanU[2, 2] - (rMPC_StepAlpha * aMPC_GradU[2, 2]);
IF aMPC_PlanU[2, 2] < aMPC_Umin[2] THEN aMPC_PlanU[2, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[2, 2] > aMPC_Umax[2] THEN aMPC_PlanU[2, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[2, 3] := ((aMatB[1, 3] * aMPC_Lambda[3, 1]) + (aMatB[2, 3] * aMPC_Lambda[3, 2]) + (aMatB[3, 3] * aMPC_Lambda[3, 3]) + (aMatB[4, 3] * aMPC_Lambda[3, 4]) + (aMatB[5, 3] * aMPC_Lambda[3, 5]) + (aMatB[6, 3] * aMPC_Lambda[3, 6]) + (aMatB[7, 3] * aMPC_Lambda[3, 7]) + (aMatB[8, 3] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[2, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3]));
aMPC_PlanU[2, 3] := aMPC_PlanU[2, 3] - (rMPC_StepAlpha * aMPC_GradU[2, 3]);
IF aMPC_PlanU[2, 3] < aMPC_Umin[3] THEN aMPC_PlanU[2, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[2, 3] > aMPC_Umax[3] THEN aMPC_PlanU[2, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[2, 4] := ((aMatB[1, 4] * aMPC_Lambda[3, 1]) + (aMatB[2, 4] * aMPC_Lambda[3, 2]) + (aMatB[3, 4] * aMPC_Lambda[3, 3]) + (aMatB[4, 4] * aMPC_Lambda[3, 4]) + (aMatB[5, 4] * aMPC_Lambda[3, 5]) + (aMatB[6, 4] * aMPC_Lambda[3, 6]) + (aMatB[7, 4] * aMPC_Lambda[3, 7]) + (aMatB[8, 4] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[2, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4]));
aMPC_PlanU[2, 4] := aMPC_PlanU[2, 4] - (rMPC_StepAlpha * aMPC_GradU[2, 4]);
IF aMPC_PlanU[2, 4] < aMPC_Umin[4] THEN aMPC_PlanU[2, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[2, 4] > aMPC_Umax[4] THEN aMPC_PlanU[2, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[2, 5] := ((aMatB[1, 5] * aMPC_Lambda[3, 1]) + (aMatB[2, 5] * aMPC_Lambda[3, 2]) + (aMatB[3, 5] * aMPC_Lambda[3, 3]) + (aMatB[4, 5] * aMPC_Lambda[3, 4]) + (aMatB[5, 5] * aMPC_Lambda[3, 5]) + (aMatB[6, 5] * aMPC_Lambda[3, 6]) + (aMatB[7, 5] * aMPC_Lambda[3, 7]) + (aMatB[8, 5] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[2, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5]));
aMPC_PlanU[2, 5] := aMPC_PlanU[2, 5] - (rMPC_StepAlpha * aMPC_GradU[2, 5]);
IF aMPC_PlanU[2, 5] < aMPC_Umin[5] THEN aMPC_PlanU[2, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[2, 5] > aMPC_Umax[5] THEN aMPC_PlanU[2, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[2, 6] := ((aMatB[1, 6] * aMPC_Lambda[3, 1]) + (aMatB[2, 6] * aMPC_Lambda[3, 2]) + (aMatB[3, 6] * aMPC_Lambda[3, 3]) + (aMatB[4, 6] * aMPC_Lambda[3, 4]) + (aMatB[5, 6] * aMPC_Lambda[3, 5]) + (aMatB[6, 6] * aMPC_Lambda[3, 6]) + (aMatB[7, 6] * aMPC_Lambda[3, 7]) + (aMatB[8, 6] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[2, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6]));
aMPC_PlanU[2, 6] := aMPC_PlanU[2, 6] - (rMPC_StepAlpha * aMPC_GradU[2, 6]);
IF aMPC_PlanU[2, 6] < aMPC_Umin[6] THEN aMPC_PlanU[2, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[2, 6] > aMPC_Umax[6] THEN aMPC_PlanU[2, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[1] & Control Gradient dJ/du[1] *)
aMPC_Lambda[1, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[1, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[2, 1]) + (aMatA[2, 1] * aMPC_Lambda[2, 2]) + (aMatA[3, 1] * aMPC_Lambda[2, 3]) + (aMatA[4, 1] * aMPC_Lambda[2, 4]) + (aMatA[5, 1] * aMPC_Lambda[2, 5]) + (aMatA[6, 1] * aMPC_Lambda[2, 6]) + (aMatA[7, 1] * aMPC_Lambda[2, 7]) + (aMatA[8, 1] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[1, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[2, 1]) + (aMatA[2, 2] * aMPC_Lambda[2, 2]) + (aMatA[3, 2] * aMPC_Lambda[2, 3]) + (aMatA[4, 2] * aMPC_Lambda[2, 4]) + (aMatA[5, 2] * aMPC_Lambda[2, 5]) + (aMatA[6, 2] * aMPC_Lambda[2, 6]) + (aMatA[7, 2] * aMPC_Lambda[2, 7]) + (aMatA[8, 2] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[1, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[2, 1]) + (aMatA[2, 3] * aMPC_Lambda[2, 2]) + (aMatA[3, 3] * aMPC_Lambda[2, 3]) + (aMatA[4, 3] * aMPC_Lambda[2, 4]) + (aMatA[5, 3] * aMPC_Lambda[2, 5]) + (aMatA[6, 3] * aMPC_Lambda[2, 6]) + (aMatA[7, 3] * aMPC_Lambda[2, 7]) + (aMatA[8, 3] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[1, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[2, 1]) + (aMatA[2, 4] * aMPC_Lambda[2, 2]) + (aMatA[3, 4] * aMPC_Lambda[2, 3]) + (aMatA[4, 4] * aMPC_Lambda[2, 4]) + (aMatA[5, 4] * aMPC_Lambda[2, 5]) + (aMatA[6, 4] * aMPC_Lambda[2, 6]) + (aMatA[7, 4] * aMPC_Lambda[2, 7]) + (aMatA[8, 4] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[1, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[2, 1]) + (aMatA[2, 5] * aMPC_Lambda[2, 2]) + (aMatA[3, 5] * aMPC_Lambda[2, 3]) + (aMatA[4, 5] * aMPC_Lambda[2, 4]) + (aMatA[5, 5] * aMPC_Lambda[2, 5]) + (aMatA[6, 5] * aMPC_Lambda[2, 6]) + (aMatA[7, 5] * aMPC_Lambda[2, 7]) + (aMatA[8, 5] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[1, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[2, 1]) + (aMatA[2, 6] * aMPC_Lambda[2, 2]) + (aMatA[3, 6] * aMPC_Lambda[2, 3]) + (aMatA[4, 6] * aMPC_Lambda[2, 4]) + (aMatA[5, 6] * aMPC_Lambda[2, 5]) + (aMatA[6, 6] * aMPC_Lambda[2, 6]) + (aMatA[7, 6] * aMPC_Lambda[2, 7]) + (aMatA[8, 6] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[1, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[2, 1]) + (aMatA[2, 7] * aMPC_Lambda[2, 2]) + (aMatA[3, 7] * aMPC_Lambda[2, 3]) + (aMatA[4, 7] * aMPC_Lambda[2, 4]) + (aMatA[5, 7] * aMPC_Lambda[2, 5]) + (aMatA[6, 7] * aMPC_Lambda[2, 6]) + (aMatA[7, 7] * aMPC_Lambda[2, 7]) + (aMatA[8, 7] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[1, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[2, 1]) + (aMatA[2, 8] * aMPC_Lambda[2, 2]) + (aMatA[3, 8] * aMPC_Lambda[2, 3]) + (aMatA[4, 8] * aMPC_Lambda[2, 4]) + (aMatA[5, 8] * aMPC_Lambda[2, 5]) + (aMatA[6, 8] * aMPC_Lambda[2, 6]) + (aMatA[7, 8] * aMPC_Lambda[2, 7]) + (aMatA[8, 8] * aMPC_Lambda[2, 8]));
aMPC_GradU[1, 1] := ((aMatB[1, 1] * aMPC_Lambda[2, 1]) + (aMatB[2, 1] * aMPC_Lambda[2, 2]) + (aMatB[3, 1] * aMPC_Lambda[2, 3]) + (aMatB[4, 1] * aMPC_Lambda[2, 4]) + (aMatB[5, 1] * aMPC_Lambda[2, 5]) + (aMatB[6, 1] * aMPC_Lambda[2, 6]) + (aMatB[7, 1] * aMPC_Lambda[2, 7]) + (aMatB[8, 1] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[1, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1]));
aMPC_PlanU[1, 1] := aMPC_PlanU[1, 1] - (rMPC_StepAlpha * aMPC_GradU[1, 1]);
IF aMPC_PlanU[1, 1] < aMPC_Umin[1] THEN aMPC_PlanU[1, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[1, 1] > aMPC_Umax[1] THEN aMPC_PlanU[1, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[1, 2] := ((aMatB[1, 2] * aMPC_Lambda[2, 1]) + (aMatB[2, 2] * aMPC_Lambda[2, 2]) + (aMatB[3, 2] * aMPC_Lambda[2, 3]) + (aMatB[4, 2] * aMPC_Lambda[2, 4]) + (aMatB[5, 2] * aMPC_Lambda[2, 5]) + (aMatB[6, 2] * aMPC_Lambda[2, 6]) + (aMatB[7, 2] * aMPC_Lambda[2, 7]) + (aMatB[8, 2] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[1, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2]));
aMPC_PlanU[1, 2] := aMPC_PlanU[1, 2] - (rMPC_StepAlpha * aMPC_GradU[1, 2]);
IF aMPC_PlanU[1, 2] < aMPC_Umin[2] THEN aMPC_PlanU[1, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[1, 2] > aMPC_Umax[2] THEN aMPC_PlanU[1, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[1, 3] := ((aMatB[1, 3] * aMPC_Lambda[2, 1]) + (aMatB[2, 3] * aMPC_Lambda[2, 2]) + (aMatB[3, 3] * aMPC_Lambda[2, 3]) + (aMatB[4, 3] * aMPC_Lambda[2, 4]) + (aMatB[5, 3] * aMPC_Lambda[2, 5]) + (aMatB[6, 3] * aMPC_Lambda[2, 6]) + (aMatB[7, 3] * aMPC_Lambda[2, 7]) + (aMatB[8, 3] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[1, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3]));
aMPC_PlanU[1, 3] := aMPC_PlanU[1, 3] - (rMPC_StepAlpha * aMPC_GradU[1, 3]);
IF aMPC_PlanU[1, 3] < aMPC_Umin[3] THEN aMPC_PlanU[1, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[1, 3] > aMPC_Umax[3] THEN aMPC_PlanU[1, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[1, 4] := ((aMatB[1, 4] * aMPC_Lambda[2, 1]) + (aMatB[2, 4] * aMPC_Lambda[2, 2]) + (aMatB[3, 4] * aMPC_Lambda[2, 3]) + (aMatB[4, 4] * aMPC_Lambda[2, 4]) + (aMatB[5, 4] * aMPC_Lambda[2, 5]) + (aMatB[6, 4] * aMPC_Lambda[2, 6]) + (aMatB[7, 4] * aMPC_Lambda[2, 7]) + (aMatB[8, 4] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[1, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4]));
aMPC_PlanU[1, 4] := aMPC_PlanU[1, 4] - (rMPC_StepAlpha * aMPC_GradU[1, 4]);
IF aMPC_PlanU[1, 4] < aMPC_Umin[4] THEN aMPC_PlanU[1, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[1, 4] > aMPC_Umax[4] THEN aMPC_PlanU[1, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[1, 5] := ((aMatB[1, 5] * aMPC_Lambda[2, 1]) + (aMatB[2, 5] * aMPC_Lambda[2, 2]) + (aMatB[3, 5] * aMPC_Lambda[2, 3]) + (aMatB[4, 5] * aMPC_Lambda[2, 4]) + (aMatB[5, 5] * aMPC_Lambda[2, 5]) + (aMatB[6, 5] * aMPC_Lambda[2, 6]) + (aMatB[7, 5] * aMPC_Lambda[2, 7]) + (aMatB[8, 5] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[1, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5]));
aMPC_PlanU[1, 5] := aMPC_PlanU[1, 5] - (rMPC_StepAlpha * aMPC_GradU[1, 5]);
IF aMPC_PlanU[1, 5] < aMPC_Umin[5] THEN aMPC_PlanU[1, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[1, 5] > aMPC_Umax[5] THEN aMPC_PlanU[1, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[1, 6] := ((aMatB[1, 6] * aMPC_Lambda[2, 1]) + (aMatB[2, 6] * aMPC_Lambda[2, 2]) + (aMatB[3, 6] * aMPC_Lambda[2, 3]) + (aMatB[4, 6] * aMPC_Lambda[2, 4]) + (aMatB[5, 6] * aMPC_Lambda[2, 5]) + (aMatB[6, 6] * aMPC_Lambda[2, 6]) + (aMatB[7, 6] * aMPC_Lambda[2, 7]) + (aMatB[8, 6] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[1, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6]));
aMPC_PlanU[1, 6] := aMPC_PlanU[1, 6] - (rMPC_StepAlpha * aMPC_GradU[1, 6]);
IF aMPC_PlanU[1, 6] < aMPC_Umin[6] THEN aMPC_PlanU[1, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[1, 6] > aMPC_Umax[6] THEN aMPC_PlanU[1, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 1 Backward Adjoint lambda[0] & Control Gradient dJ/du[0] *)
aMPC_GradU[0, 1] := ((aMatB[1, 1] * aMPC_Lambda[1, 1]) + (aMatB[2, 1] * aMPC_Lambda[1, 2]) + (aMatB[3, 1] * aMPC_Lambda[1, 3]) + (aMatB[4, 1] * aMPC_Lambda[1, 4]) + (aMatB[5, 1] * aMPC_Lambda[1, 5]) + (aMatB[6, 1] * aMPC_Lambda[1, 6]) + (aMatB[7, 1] * aMPC_Lambda[1, 7]) + (aMatB[8, 1] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[0, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[0, 1] - aControlU_Prev[1]));
aMPC_PlanU[0, 1] := aMPC_PlanU[0, 1] - (rMPC_StepAlpha * aMPC_GradU[0, 1]);
IF aMPC_PlanU[0, 1] < aMPC_Umin[1] THEN aMPC_PlanU[0, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[0, 1] > aMPC_Umax[1] THEN aMPC_PlanU[0, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[0, 2] := ((aMatB[1, 2] * aMPC_Lambda[1, 1]) + (aMatB[2, 2] * aMPC_Lambda[1, 2]) + (aMatB[3, 2] * aMPC_Lambda[1, 3]) + (aMatB[4, 2] * aMPC_Lambda[1, 4]) + (aMatB[5, 2] * aMPC_Lambda[1, 5]) + (aMatB[6, 2] * aMPC_Lambda[1, 6]) + (aMatB[7, 2] * aMPC_Lambda[1, 7]) + (aMatB[8, 2] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[0, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[0, 2] - aControlU_Prev[2]));
aMPC_PlanU[0, 2] := aMPC_PlanU[0, 2] - (rMPC_StepAlpha * aMPC_GradU[0, 2]);
IF aMPC_PlanU[0, 2] < aMPC_Umin[2] THEN aMPC_PlanU[0, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[0, 2] > aMPC_Umax[2] THEN aMPC_PlanU[0, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[0, 3] := ((aMatB[1, 3] * aMPC_Lambda[1, 1]) + (aMatB[2, 3] * aMPC_Lambda[1, 2]) + (aMatB[3, 3] * aMPC_Lambda[1, 3]) + (aMatB[4, 3] * aMPC_Lambda[1, 4]) + (aMatB[5, 3] * aMPC_Lambda[1, 5]) + (aMatB[6, 3] * aMPC_Lambda[1, 6]) + (aMatB[7, 3] * aMPC_Lambda[1, 7]) + (aMatB[8, 3] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[0, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[0, 3] - aControlU_Prev[3]));
aMPC_PlanU[0, 3] := aMPC_PlanU[0, 3] - (rMPC_StepAlpha * aMPC_GradU[0, 3]);
IF aMPC_PlanU[0, 3] < aMPC_Umin[3] THEN aMPC_PlanU[0, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[0, 3] > aMPC_Umax[3] THEN aMPC_PlanU[0, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[0, 4] := ((aMatB[1, 4] * aMPC_Lambda[1, 1]) + (aMatB[2, 4] * aMPC_Lambda[1, 2]) + (aMatB[3, 4] * aMPC_Lambda[1, 3]) + (aMatB[4, 4] * aMPC_Lambda[1, 4]) + (aMatB[5, 4] * aMPC_Lambda[1, 5]) + (aMatB[6, 4] * aMPC_Lambda[1, 6]) + (aMatB[7, 4] * aMPC_Lambda[1, 7]) + (aMatB[8, 4] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[0, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[0, 4] - aControlU_Prev[4]));
aMPC_PlanU[0, 4] := aMPC_PlanU[0, 4] - (rMPC_StepAlpha * aMPC_GradU[0, 4]);
IF aMPC_PlanU[0, 4] < aMPC_Umin[4] THEN aMPC_PlanU[0, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[0, 4] > aMPC_Umax[4] THEN aMPC_PlanU[0, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[0, 5] := ((aMatB[1, 5] * aMPC_Lambda[1, 1]) + (aMatB[2, 5] * aMPC_Lambda[1, 2]) + (aMatB[3, 5] * aMPC_Lambda[1, 3]) + (aMatB[4, 5] * aMPC_Lambda[1, 4]) + (aMatB[5, 5] * aMPC_Lambda[1, 5]) + (aMatB[6, 5] * aMPC_Lambda[1, 6]) + (aMatB[7, 5] * aMPC_Lambda[1, 7]) + (aMatB[8, 5] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[0, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[0, 5] - aControlU_Prev[5]));
aMPC_PlanU[0, 5] := aMPC_PlanU[0, 5] - (rMPC_StepAlpha * aMPC_GradU[0, 5]);
IF aMPC_PlanU[0, 5] < aMPC_Umin[5] THEN aMPC_PlanU[0, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[0, 5] > aMPC_Umax[5] THEN aMPC_PlanU[0, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[0, 6] := ((aMatB[1, 6] * aMPC_Lambda[1, 1]) + (aMatB[2, 6] * aMPC_Lambda[1, 2]) + (aMatB[3, 6] * aMPC_Lambda[1, 3]) + (aMatB[4, 6] * aMPC_Lambda[1, 4]) + (aMatB[5, 6] * aMPC_Lambda[1, 5]) + (aMatB[6, 6] * aMPC_Lambda[1, 6]) + (aMatB[7, 6] * aMPC_Lambda[1, 7]) + (aMatB[8, 6] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[0, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[0, 6] - aControlU_Prev[6]));
aMPC_PlanU[0, 6] := aMPC_PlanU[0, 6] - (rMPC_StepAlpha * aMPC_GradU[0, 6]);
IF aMPC_PlanU[0, 6] < aMPC_Umin[6] THEN aMPC_PlanU[0, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[0, 6] > aMPC_Umax[6] THEN aMPC_PlanU[0, 6] := aMPC_Umax[6]; END_IF;

(* ======================================================================== *)
(* MPC PGD OPTIMIZATION SWEEP #2 OF 2 (UNROLLED N=8 HORIZON)            *)
(* ======================================================================== *)

(* Sweep 2 Forward Prediction Step k=0 -> k+1=1 *)
aMPC_PredX[1, 1] := ((aMatA[1, 1] * aMPC_PredX[0, 1]) + (aMatA[1, 2] * aMPC_PredX[0, 2]) + (aMatA[1, 3] * aMPC_PredX[0, 3]) + (aMatA[1, 4] * aMPC_PredX[0, 4]) + (aMatA[1, 5] * aMPC_PredX[0, 5]) + (aMatA[1, 6] * aMPC_PredX[0, 6]) + (aMatA[1, 7] * aMPC_PredX[0, 7]) + (aMatA[1, 8] * aMPC_PredX[0, 8])) + ((aMatB[1, 1] * aMPC_PlanU[0, 1]) + (aMatB[1, 2] * aMPC_PlanU[0, 2]) + (aMatB[1, 3] * aMPC_PlanU[0, 3]) + (aMatB[1, 4] * aMPC_PlanU[0, 4]) + (aMatB[1, 5] * aMPC_PlanU[0, 5]) + (aMatB[1, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 2] := ((aMatA[2, 1] * aMPC_PredX[0, 1]) + (aMatA[2, 2] * aMPC_PredX[0, 2]) + (aMatA[2, 3] * aMPC_PredX[0, 3]) + (aMatA[2, 4] * aMPC_PredX[0, 4]) + (aMatA[2, 5] * aMPC_PredX[0, 5]) + (aMatA[2, 6] * aMPC_PredX[0, 6]) + (aMatA[2, 7] * aMPC_PredX[0, 7]) + (aMatA[2, 8] * aMPC_PredX[0, 8])) + ((aMatB[2, 1] * aMPC_PlanU[0, 1]) + (aMatB[2, 2] * aMPC_PlanU[0, 2]) + (aMatB[2, 3] * aMPC_PlanU[0, 3]) + (aMatB[2, 4] * aMPC_PlanU[0, 4]) + (aMatB[2, 5] * aMPC_PlanU[0, 5]) + (aMatB[2, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 3] := ((aMatA[3, 1] * aMPC_PredX[0, 1]) + (aMatA[3, 2] * aMPC_PredX[0, 2]) + (aMatA[3, 3] * aMPC_PredX[0, 3]) + (aMatA[3, 4] * aMPC_PredX[0, 4]) + (aMatA[3, 5] * aMPC_PredX[0, 5]) + (aMatA[3, 6] * aMPC_PredX[0, 6]) + (aMatA[3, 7] * aMPC_PredX[0, 7]) + (aMatA[3, 8] * aMPC_PredX[0, 8])) + ((aMatB[3, 1] * aMPC_PlanU[0, 1]) + (aMatB[3, 2] * aMPC_PlanU[0, 2]) + (aMatB[3, 3] * aMPC_PlanU[0, 3]) + (aMatB[3, 4] * aMPC_PlanU[0, 4]) + (aMatB[3, 5] * aMPC_PlanU[0, 5]) + (aMatB[3, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 4] := ((aMatA[4, 1] * aMPC_PredX[0, 1]) + (aMatA[4, 2] * aMPC_PredX[0, 2]) + (aMatA[4, 3] * aMPC_PredX[0, 3]) + (aMatA[4, 4] * aMPC_PredX[0, 4]) + (aMatA[4, 5] * aMPC_PredX[0, 5]) + (aMatA[4, 6] * aMPC_PredX[0, 6]) + (aMatA[4, 7] * aMPC_PredX[0, 7]) + (aMatA[4, 8] * aMPC_PredX[0, 8])) + ((aMatB[4, 1] * aMPC_PlanU[0, 1]) + (aMatB[4, 2] * aMPC_PlanU[0, 2]) + (aMatB[4, 3] * aMPC_PlanU[0, 3]) + (aMatB[4, 4] * aMPC_PlanU[0, 4]) + (aMatB[4, 5] * aMPC_PlanU[0, 5]) + (aMatB[4, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 5] := ((aMatA[5, 1] * aMPC_PredX[0, 1]) + (aMatA[5, 2] * aMPC_PredX[0, 2]) + (aMatA[5, 3] * aMPC_PredX[0, 3]) + (aMatA[5, 4] * aMPC_PredX[0, 4]) + (aMatA[5, 5] * aMPC_PredX[0, 5]) + (aMatA[5, 6] * aMPC_PredX[0, 6]) + (aMatA[5, 7] * aMPC_PredX[0, 7]) + (aMatA[5, 8] * aMPC_PredX[0, 8])) + ((aMatB[5, 1] * aMPC_PlanU[0, 1]) + (aMatB[5, 2] * aMPC_PlanU[0, 2]) + (aMatB[5, 3] * aMPC_PlanU[0, 3]) + (aMatB[5, 4] * aMPC_PlanU[0, 4]) + (aMatB[5, 5] * aMPC_PlanU[0, 5]) + (aMatB[5, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 6] := ((aMatA[6, 1] * aMPC_PredX[0, 1]) + (aMatA[6, 2] * aMPC_PredX[0, 2]) + (aMatA[6, 3] * aMPC_PredX[0, 3]) + (aMatA[6, 4] * aMPC_PredX[0, 4]) + (aMatA[6, 5] * aMPC_PredX[0, 5]) + (aMatA[6, 6] * aMPC_PredX[0, 6]) + (aMatA[6, 7] * aMPC_PredX[0, 7]) + (aMatA[6, 8] * aMPC_PredX[0, 8])) + ((aMatB[6, 1] * aMPC_PlanU[0, 1]) + (aMatB[6, 2] * aMPC_PlanU[0, 2]) + (aMatB[6, 3] * aMPC_PlanU[0, 3]) + (aMatB[6, 4] * aMPC_PlanU[0, 4]) + (aMatB[6, 5] * aMPC_PlanU[0, 5]) + (aMatB[6, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 7] := ((aMatA[7, 1] * aMPC_PredX[0, 1]) + (aMatA[7, 2] * aMPC_PredX[0, 2]) + (aMatA[7, 3] * aMPC_PredX[0, 3]) + (aMatA[7, 4] * aMPC_PredX[0, 4]) + (aMatA[7, 5] * aMPC_PredX[0, 5]) + (aMatA[7, 6] * aMPC_PredX[0, 6]) + (aMatA[7, 7] * aMPC_PredX[0, 7]) + (aMatA[7, 8] * aMPC_PredX[0, 8])) + ((aMatB[7, 1] * aMPC_PlanU[0, 1]) + (aMatB[7, 2] * aMPC_PlanU[0, 2]) + (aMatB[7, 3] * aMPC_PlanU[0, 3]) + (aMatB[7, 4] * aMPC_PlanU[0, 4]) + (aMatB[7, 5] * aMPC_PlanU[0, 5]) + (aMatB[7, 6] * aMPC_PlanU[0, 6]));
aMPC_PredX[1, 8] := ((aMatA[8, 1] * aMPC_PredX[0, 1]) + (aMatA[8, 2] * aMPC_PredX[0, 2]) + (aMatA[8, 3] * aMPC_PredX[0, 3]) + (aMatA[8, 4] * aMPC_PredX[0, 4]) + (aMatA[8, 5] * aMPC_PredX[0, 5]) + (aMatA[8, 6] * aMPC_PredX[0, 6]) + (aMatA[8, 7] * aMPC_PredX[0, 7]) + (aMatA[8, 8] * aMPC_PredX[0, 8])) + ((aMatB[8, 1] * aMPC_PlanU[0, 1]) + (aMatB[8, 2] * aMPC_PlanU[0, 2]) + (aMatB[8, 3] * aMPC_PlanU[0, 3]) + (aMatB[8, 4] * aMPC_PlanU[0, 4]) + (aMatB[8, 5] * aMPC_PlanU[0, 5]) + (aMatB[8, 6] * aMPC_PlanU[0, 6]));

(* Sweep 2 Forward Prediction Step k=1 -> k+1=2 *)
aMPC_PredX[2, 1] := ((aMatA[1, 1] * aMPC_PredX[1, 1]) + (aMatA[1, 2] * aMPC_PredX[1, 2]) + (aMatA[1, 3] * aMPC_PredX[1, 3]) + (aMatA[1, 4] * aMPC_PredX[1, 4]) + (aMatA[1, 5] * aMPC_PredX[1, 5]) + (aMatA[1, 6] * aMPC_PredX[1, 6]) + (aMatA[1, 7] * aMPC_PredX[1, 7]) + (aMatA[1, 8] * aMPC_PredX[1, 8])) + ((aMatB[1, 1] * aMPC_PlanU[1, 1]) + (aMatB[1, 2] * aMPC_PlanU[1, 2]) + (aMatB[1, 3] * aMPC_PlanU[1, 3]) + (aMatB[1, 4] * aMPC_PlanU[1, 4]) + (aMatB[1, 5] * aMPC_PlanU[1, 5]) + (aMatB[1, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 2] := ((aMatA[2, 1] * aMPC_PredX[1, 1]) + (aMatA[2, 2] * aMPC_PredX[1, 2]) + (aMatA[2, 3] * aMPC_PredX[1, 3]) + (aMatA[2, 4] * aMPC_PredX[1, 4]) + (aMatA[2, 5] * aMPC_PredX[1, 5]) + (aMatA[2, 6] * aMPC_PredX[1, 6]) + (aMatA[2, 7] * aMPC_PredX[1, 7]) + (aMatA[2, 8] * aMPC_PredX[1, 8])) + ((aMatB[2, 1] * aMPC_PlanU[1, 1]) + (aMatB[2, 2] * aMPC_PlanU[1, 2]) + (aMatB[2, 3] * aMPC_PlanU[1, 3]) + (aMatB[2, 4] * aMPC_PlanU[1, 4]) + (aMatB[2, 5] * aMPC_PlanU[1, 5]) + (aMatB[2, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 3] := ((aMatA[3, 1] * aMPC_PredX[1, 1]) + (aMatA[3, 2] * aMPC_PredX[1, 2]) + (aMatA[3, 3] * aMPC_PredX[1, 3]) + (aMatA[3, 4] * aMPC_PredX[1, 4]) + (aMatA[3, 5] * aMPC_PredX[1, 5]) + (aMatA[3, 6] * aMPC_PredX[1, 6]) + (aMatA[3, 7] * aMPC_PredX[1, 7]) + (aMatA[3, 8] * aMPC_PredX[1, 8])) + ((aMatB[3, 1] * aMPC_PlanU[1, 1]) + (aMatB[3, 2] * aMPC_PlanU[1, 2]) + (aMatB[3, 3] * aMPC_PlanU[1, 3]) + (aMatB[3, 4] * aMPC_PlanU[1, 4]) + (aMatB[3, 5] * aMPC_PlanU[1, 5]) + (aMatB[3, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 4] := ((aMatA[4, 1] * aMPC_PredX[1, 1]) + (aMatA[4, 2] * aMPC_PredX[1, 2]) + (aMatA[4, 3] * aMPC_PredX[1, 3]) + (aMatA[4, 4] * aMPC_PredX[1, 4]) + (aMatA[4, 5] * aMPC_PredX[1, 5]) + (aMatA[4, 6] * aMPC_PredX[1, 6]) + (aMatA[4, 7] * aMPC_PredX[1, 7]) + (aMatA[4, 8] * aMPC_PredX[1, 8])) + ((aMatB[4, 1] * aMPC_PlanU[1, 1]) + (aMatB[4, 2] * aMPC_PlanU[1, 2]) + (aMatB[4, 3] * aMPC_PlanU[1, 3]) + (aMatB[4, 4] * aMPC_PlanU[1, 4]) + (aMatB[4, 5] * aMPC_PlanU[1, 5]) + (aMatB[4, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 5] := ((aMatA[5, 1] * aMPC_PredX[1, 1]) + (aMatA[5, 2] * aMPC_PredX[1, 2]) + (aMatA[5, 3] * aMPC_PredX[1, 3]) + (aMatA[5, 4] * aMPC_PredX[1, 4]) + (aMatA[5, 5] * aMPC_PredX[1, 5]) + (aMatA[5, 6] * aMPC_PredX[1, 6]) + (aMatA[5, 7] * aMPC_PredX[1, 7]) + (aMatA[5, 8] * aMPC_PredX[1, 8])) + ((aMatB[5, 1] * aMPC_PlanU[1, 1]) + (aMatB[5, 2] * aMPC_PlanU[1, 2]) + (aMatB[5, 3] * aMPC_PlanU[1, 3]) + (aMatB[5, 4] * aMPC_PlanU[1, 4]) + (aMatB[5, 5] * aMPC_PlanU[1, 5]) + (aMatB[5, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 6] := ((aMatA[6, 1] * aMPC_PredX[1, 1]) + (aMatA[6, 2] * aMPC_PredX[1, 2]) + (aMatA[6, 3] * aMPC_PredX[1, 3]) + (aMatA[6, 4] * aMPC_PredX[1, 4]) + (aMatA[6, 5] * aMPC_PredX[1, 5]) + (aMatA[6, 6] * aMPC_PredX[1, 6]) + (aMatA[6, 7] * aMPC_PredX[1, 7]) + (aMatA[6, 8] * aMPC_PredX[1, 8])) + ((aMatB[6, 1] * aMPC_PlanU[1, 1]) + (aMatB[6, 2] * aMPC_PlanU[1, 2]) + (aMatB[6, 3] * aMPC_PlanU[1, 3]) + (aMatB[6, 4] * aMPC_PlanU[1, 4]) + (aMatB[6, 5] * aMPC_PlanU[1, 5]) + (aMatB[6, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 7] := ((aMatA[7, 1] * aMPC_PredX[1, 1]) + (aMatA[7, 2] * aMPC_PredX[1, 2]) + (aMatA[7, 3] * aMPC_PredX[1, 3]) + (aMatA[7, 4] * aMPC_PredX[1, 4]) + (aMatA[7, 5] * aMPC_PredX[1, 5]) + (aMatA[7, 6] * aMPC_PredX[1, 6]) + (aMatA[7, 7] * aMPC_PredX[1, 7]) + (aMatA[7, 8] * aMPC_PredX[1, 8])) + ((aMatB[7, 1] * aMPC_PlanU[1, 1]) + (aMatB[7, 2] * aMPC_PlanU[1, 2]) + (aMatB[7, 3] * aMPC_PlanU[1, 3]) + (aMatB[7, 4] * aMPC_PlanU[1, 4]) + (aMatB[7, 5] * aMPC_PlanU[1, 5]) + (aMatB[7, 6] * aMPC_PlanU[1, 6]));
aMPC_PredX[2, 8] := ((aMatA[8, 1] * aMPC_PredX[1, 1]) + (aMatA[8, 2] * aMPC_PredX[1, 2]) + (aMatA[8, 3] * aMPC_PredX[1, 3]) + (aMatA[8, 4] * aMPC_PredX[1, 4]) + (aMatA[8, 5] * aMPC_PredX[1, 5]) + (aMatA[8, 6] * aMPC_PredX[1, 6]) + (aMatA[8, 7] * aMPC_PredX[1, 7]) + (aMatA[8, 8] * aMPC_PredX[1, 8])) + ((aMatB[8, 1] * aMPC_PlanU[1, 1]) + (aMatB[8, 2] * aMPC_PlanU[1, 2]) + (aMatB[8, 3] * aMPC_PlanU[1, 3]) + (aMatB[8, 4] * aMPC_PlanU[1, 4]) + (aMatB[8, 5] * aMPC_PlanU[1, 5]) + (aMatB[8, 6] * aMPC_PlanU[1, 6]));

(* Sweep 2 Forward Prediction Step k=2 -> k+1=3 *)
aMPC_PredX[3, 1] := ((aMatA[1, 1] * aMPC_PredX[2, 1]) + (aMatA[1, 2] * aMPC_PredX[2, 2]) + (aMatA[1, 3] * aMPC_PredX[2, 3]) + (aMatA[1, 4] * aMPC_PredX[2, 4]) + (aMatA[1, 5] * aMPC_PredX[2, 5]) + (aMatA[1, 6] * aMPC_PredX[2, 6]) + (aMatA[1, 7] * aMPC_PredX[2, 7]) + (aMatA[1, 8] * aMPC_PredX[2, 8])) + ((aMatB[1, 1] * aMPC_PlanU[2, 1]) + (aMatB[1, 2] * aMPC_PlanU[2, 2]) + (aMatB[1, 3] * aMPC_PlanU[2, 3]) + (aMatB[1, 4] * aMPC_PlanU[2, 4]) + (aMatB[1, 5] * aMPC_PlanU[2, 5]) + (aMatB[1, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 2] := ((aMatA[2, 1] * aMPC_PredX[2, 1]) + (aMatA[2, 2] * aMPC_PredX[2, 2]) + (aMatA[2, 3] * aMPC_PredX[2, 3]) + (aMatA[2, 4] * aMPC_PredX[2, 4]) + (aMatA[2, 5] * aMPC_PredX[2, 5]) + (aMatA[2, 6] * aMPC_PredX[2, 6]) + (aMatA[2, 7] * aMPC_PredX[2, 7]) + (aMatA[2, 8] * aMPC_PredX[2, 8])) + ((aMatB[2, 1] * aMPC_PlanU[2, 1]) + (aMatB[2, 2] * aMPC_PlanU[2, 2]) + (aMatB[2, 3] * aMPC_PlanU[2, 3]) + (aMatB[2, 4] * aMPC_PlanU[2, 4]) + (aMatB[2, 5] * aMPC_PlanU[2, 5]) + (aMatB[2, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 3] := ((aMatA[3, 1] * aMPC_PredX[2, 1]) + (aMatA[3, 2] * aMPC_PredX[2, 2]) + (aMatA[3, 3] * aMPC_PredX[2, 3]) + (aMatA[3, 4] * aMPC_PredX[2, 4]) + (aMatA[3, 5] * aMPC_PredX[2, 5]) + (aMatA[3, 6] * aMPC_PredX[2, 6]) + (aMatA[3, 7] * aMPC_PredX[2, 7]) + (aMatA[3, 8] * aMPC_PredX[2, 8])) + ((aMatB[3, 1] * aMPC_PlanU[2, 1]) + (aMatB[3, 2] * aMPC_PlanU[2, 2]) + (aMatB[3, 3] * aMPC_PlanU[2, 3]) + (aMatB[3, 4] * aMPC_PlanU[2, 4]) + (aMatB[3, 5] * aMPC_PlanU[2, 5]) + (aMatB[3, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 4] := ((aMatA[4, 1] * aMPC_PredX[2, 1]) + (aMatA[4, 2] * aMPC_PredX[2, 2]) + (aMatA[4, 3] * aMPC_PredX[2, 3]) + (aMatA[4, 4] * aMPC_PredX[2, 4]) + (aMatA[4, 5] * aMPC_PredX[2, 5]) + (aMatA[4, 6] * aMPC_PredX[2, 6]) + (aMatA[4, 7] * aMPC_PredX[2, 7]) + (aMatA[4, 8] * aMPC_PredX[2, 8])) + ((aMatB[4, 1] * aMPC_PlanU[2, 1]) + (aMatB[4, 2] * aMPC_PlanU[2, 2]) + (aMatB[4, 3] * aMPC_PlanU[2, 3]) + (aMatB[4, 4] * aMPC_PlanU[2, 4]) + (aMatB[4, 5] * aMPC_PlanU[2, 5]) + (aMatB[4, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 5] := ((aMatA[5, 1] * aMPC_PredX[2, 1]) + (aMatA[5, 2] * aMPC_PredX[2, 2]) + (aMatA[5, 3] * aMPC_PredX[2, 3]) + (aMatA[5, 4] * aMPC_PredX[2, 4]) + (aMatA[5, 5] * aMPC_PredX[2, 5]) + (aMatA[5, 6] * aMPC_PredX[2, 6]) + (aMatA[5, 7] * aMPC_PredX[2, 7]) + (aMatA[5, 8] * aMPC_PredX[2, 8])) + ((aMatB[5, 1] * aMPC_PlanU[2, 1]) + (aMatB[5, 2] * aMPC_PlanU[2, 2]) + (aMatB[5, 3] * aMPC_PlanU[2, 3]) + (aMatB[5, 4] * aMPC_PlanU[2, 4]) + (aMatB[5, 5] * aMPC_PlanU[2, 5]) + (aMatB[5, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 6] := ((aMatA[6, 1] * aMPC_PredX[2, 1]) + (aMatA[6, 2] * aMPC_PredX[2, 2]) + (aMatA[6, 3] * aMPC_PredX[2, 3]) + (aMatA[6, 4] * aMPC_PredX[2, 4]) + (aMatA[6, 5] * aMPC_PredX[2, 5]) + (aMatA[6, 6] * aMPC_PredX[2, 6]) + (aMatA[6, 7] * aMPC_PredX[2, 7]) + (aMatA[6, 8] * aMPC_PredX[2, 8])) + ((aMatB[6, 1] * aMPC_PlanU[2, 1]) + (aMatB[6, 2] * aMPC_PlanU[2, 2]) + (aMatB[6, 3] * aMPC_PlanU[2, 3]) + (aMatB[6, 4] * aMPC_PlanU[2, 4]) + (aMatB[6, 5] * aMPC_PlanU[2, 5]) + (aMatB[6, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 7] := ((aMatA[7, 1] * aMPC_PredX[2, 1]) + (aMatA[7, 2] * aMPC_PredX[2, 2]) + (aMatA[7, 3] * aMPC_PredX[2, 3]) + (aMatA[7, 4] * aMPC_PredX[2, 4]) + (aMatA[7, 5] * aMPC_PredX[2, 5]) + (aMatA[7, 6] * aMPC_PredX[2, 6]) + (aMatA[7, 7] * aMPC_PredX[2, 7]) + (aMatA[7, 8] * aMPC_PredX[2, 8])) + ((aMatB[7, 1] * aMPC_PlanU[2, 1]) + (aMatB[7, 2] * aMPC_PlanU[2, 2]) + (aMatB[7, 3] * aMPC_PlanU[2, 3]) + (aMatB[7, 4] * aMPC_PlanU[2, 4]) + (aMatB[7, 5] * aMPC_PlanU[2, 5]) + (aMatB[7, 6] * aMPC_PlanU[2, 6]));
aMPC_PredX[3, 8] := ((aMatA[8, 1] * aMPC_PredX[2, 1]) + (aMatA[8, 2] * aMPC_PredX[2, 2]) + (aMatA[8, 3] * aMPC_PredX[2, 3]) + (aMatA[8, 4] * aMPC_PredX[2, 4]) + (aMatA[8, 5] * aMPC_PredX[2, 5]) + (aMatA[8, 6] * aMPC_PredX[2, 6]) + (aMatA[8, 7] * aMPC_PredX[2, 7]) + (aMatA[8, 8] * aMPC_PredX[2, 8])) + ((aMatB[8, 1] * aMPC_PlanU[2, 1]) + (aMatB[8, 2] * aMPC_PlanU[2, 2]) + (aMatB[8, 3] * aMPC_PlanU[2, 3]) + (aMatB[8, 4] * aMPC_PlanU[2, 4]) + (aMatB[8, 5] * aMPC_PlanU[2, 5]) + (aMatB[8, 6] * aMPC_PlanU[2, 6]));

(* Sweep 2 Forward Prediction Step k=3 -> k+1=4 *)
aMPC_PredX[4, 1] := ((aMatA[1, 1] * aMPC_PredX[3, 1]) + (aMatA[1, 2] * aMPC_PredX[3, 2]) + (aMatA[1, 3] * aMPC_PredX[3, 3]) + (aMatA[1, 4] * aMPC_PredX[3, 4]) + (aMatA[1, 5] * aMPC_PredX[3, 5]) + (aMatA[1, 6] * aMPC_PredX[3, 6]) + (aMatA[1, 7] * aMPC_PredX[3, 7]) + (aMatA[1, 8] * aMPC_PredX[3, 8])) + ((aMatB[1, 1] * aMPC_PlanU[3, 1]) + (aMatB[1, 2] * aMPC_PlanU[3, 2]) + (aMatB[1, 3] * aMPC_PlanU[3, 3]) + (aMatB[1, 4] * aMPC_PlanU[3, 4]) + (aMatB[1, 5] * aMPC_PlanU[3, 5]) + (aMatB[1, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 2] := ((aMatA[2, 1] * aMPC_PredX[3, 1]) + (aMatA[2, 2] * aMPC_PredX[3, 2]) + (aMatA[2, 3] * aMPC_PredX[3, 3]) + (aMatA[2, 4] * aMPC_PredX[3, 4]) + (aMatA[2, 5] * aMPC_PredX[3, 5]) + (aMatA[2, 6] * aMPC_PredX[3, 6]) + (aMatA[2, 7] * aMPC_PredX[3, 7]) + (aMatA[2, 8] * aMPC_PredX[3, 8])) + ((aMatB[2, 1] * aMPC_PlanU[3, 1]) + (aMatB[2, 2] * aMPC_PlanU[3, 2]) + (aMatB[2, 3] * aMPC_PlanU[3, 3]) + (aMatB[2, 4] * aMPC_PlanU[3, 4]) + (aMatB[2, 5] * aMPC_PlanU[3, 5]) + (aMatB[2, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 3] := ((aMatA[3, 1] * aMPC_PredX[3, 1]) + (aMatA[3, 2] * aMPC_PredX[3, 2]) + (aMatA[3, 3] * aMPC_PredX[3, 3]) + (aMatA[3, 4] * aMPC_PredX[3, 4]) + (aMatA[3, 5] * aMPC_PredX[3, 5]) + (aMatA[3, 6] * aMPC_PredX[3, 6]) + (aMatA[3, 7] * aMPC_PredX[3, 7]) + (aMatA[3, 8] * aMPC_PredX[3, 8])) + ((aMatB[3, 1] * aMPC_PlanU[3, 1]) + (aMatB[3, 2] * aMPC_PlanU[3, 2]) + (aMatB[3, 3] * aMPC_PlanU[3, 3]) + (aMatB[3, 4] * aMPC_PlanU[3, 4]) + (aMatB[3, 5] * aMPC_PlanU[3, 5]) + (aMatB[3, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 4] := ((aMatA[4, 1] * aMPC_PredX[3, 1]) + (aMatA[4, 2] * aMPC_PredX[3, 2]) + (aMatA[4, 3] * aMPC_PredX[3, 3]) + (aMatA[4, 4] * aMPC_PredX[3, 4]) + (aMatA[4, 5] * aMPC_PredX[3, 5]) + (aMatA[4, 6] * aMPC_PredX[3, 6]) + (aMatA[4, 7] * aMPC_PredX[3, 7]) + (aMatA[4, 8] * aMPC_PredX[3, 8])) + ((aMatB[4, 1] * aMPC_PlanU[3, 1]) + (aMatB[4, 2] * aMPC_PlanU[3, 2]) + (aMatB[4, 3] * aMPC_PlanU[3, 3]) + (aMatB[4, 4] * aMPC_PlanU[3, 4]) + (aMatB[4, 5] * aMPC_PlanU[3, 5]) + (aMatB[4, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 5] := ((aMatA[5, 1] * aMPC_PredX[3, 1]) + (aMatA[5, 2] * aMPC_PredX[3, 2]) + (aMatA[5, 3] * aMPC_PredX[3, 3]) + (aMatA[5, 4] * aMPC_PredX[3, 4]) + (aMatA[5, 5] * aMPC_PredX[3, 5]) + (aMatA[5, 6] * aMPC_PredX[3, 6]) + (aMatA[5, 7] * aMPC_PredX[3, 7]) + (aMatA[5, 8] * aMPC_PredX[3, 8])) + ((aMatB[5, 1] * aMPC_PlanU[3, 1]) + (aMatB[5, 2] * aMPC_PlanU[3, 2]) + (aMatB[5, 3] * aMPC_PlanU[3, 3]) + (aMatB[5, 4] * aMPC_PlanU[3, 4]) + (aMatB[5, 5] * aMPC_PlanU[3, 5]) + (aMatB[5, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 6] := ((aMatA[6, 1] * aMPC_PredX[3, 1]) + (aMatA[6, 2] * aMPC_PredX[3, 2]) + (aMatA[6, 3] * aMPC_PredX[3, 3]) + (aMatA[6, 4] * aMPC_PredX[3, 4]) + (aMatA[6, 5] * aMPC_PredX[3, 5]) + (aMatA[6, 6] * aMPC_PredX[3, 6]) + (aMatA[6, 7] * aMPC_PredX[3, 7]) + (aMatA[6, 8] * aMPC_PredX[3, 8])) + ((aMatB[6, 1] * aMPC_PlanU[3, 1]) + (aMatB[6, 2] * aMPC_PlanU[3, 2]) + (aMatB[6, 3] * aMPC_PlanU[3, 3]) + (aMatB[6, 4] * aMPC_PlanU[3, 4]) + (aMatB[6, 5] * aMPC_PlanU[3, 5]) + (aMatB[6, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 7] := ((aMatA[7, 1] * aMPC_PredX[3, 1]) + (aMatA[7, 2] * aMPC_PredX[3, 2]) + (aMatA[7, 3] * aMPC_PredX[3, 3]) + (aMatA[7, 4] * aMPC_PredX[3, 4]) + (aMatA[7, 5] * aMPC_PredX[3, 5]) + (aMatA[7, 6] * aMPC_PredX[3, 6]) + (aMatA[7, 7] * aMPC_PredX[3, 7]) + (aMatA[7, 8] * aMPC_PredX[3, 8])) + ((aMatB[7, 1] * aMPC_PlanU[3, 1]) + (aMatB[7, 2] * aMPC_PlanU[3, 2]) + (aMatB[7, 3] * aMPC_PlanU[3, 3]) + (aMatB[7, 4] * aMPC_PlanU[3, 4]) + (aMatB[7, 5] * aMPC_PlanU[3, 5]) + (aMatB[7, 6] * aMPC_PlanU[3, 6]));
aMPC_PredX[4, 8] := ((aMatA[8, 1] * aMPC_PredX[3, 1]) + (aMatA[8, 2] * aMPC_PredX[3, 2]) + (aMatA[8, 3] * aMPC_PredX[3, 3]) + (aMatA[8, 4] * aMPC_PredX[3, 4]) + (aMatA[8, 5] * aMPC_PredX[3, 5]) + (aMatA[8, 6] * aMPC_PredX[3, 6]) + (aMatA[8, 7] * aMPC_PredX[3, 7]) + (aMatA[8, 8] * aMPC_PredX[3, 8])) + ((aMatB[8, 1] * aMPC_PlanU[3, 1]) + (aMatB[8, 2] * aMPC_PlanU[3, 2]) + (aMatB[8, 3] * aMPC_PlanU[3, 3]) + (aMatB[8, 4] * aMPC_PlanU[3, 4]) + (aMatB[8, 5] * aMPC_PlanU[3, 5]) + (aMatB[8, 6] * aMPC_PlanU[3, 6]));

(* Sweep 2 Forward Prediction Step k=4 -> k+1=5 *)
aMPC_PredX[5, 1] := ((aMatA[1, 1] * aMPC_PredX[4, 1]) + (aMatA[1, 2] * aMPC_PredX[4, 2]) + (aMatA[1, 3] * aMPC_PredX[4, 3]) + (aMatA[1, 4] * aMPC_PredX[4, 4]) + (aMatA[1, 5] * aMPC_PredX[4, 5]) + (aMatA[1, 6] * aMPC_PredX[4, 6]) + (aMatA[1, 7] * aMPC_PredX[4, 7]) + (aMatA[1, 8] * aMPC_PredX[4, 8])) + ((aMatB[1, 1] * aMPC_PlanU[4, 1]) + (aMatB[1, 2] * aMPC_PlanU[4, 2]) + (aMatB[1, 3] * aMPC_PlanU[4, 3]) + (aMatB[1, 4] * aMPC_PlanU[4, 4]) + (aMatB[1, 5] * aMPC_PlanU[4, 5]) + (aMatB[1, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 2] := ((aMatA[2, 1] * aMPC_PredX[4, 1]) + (aMatA[2, 2] * aMPC_PredX[4, 2]) + (aMatA[2, 3] * aMPC_PredX[4, 3]) + (aMatA[2, 4] * aMPC_PredX[4, 4]) + (aMatA[2, 5] * aMPC_PredX[4, 5]) + (aMatA[2, 6] * aMPC_PredX[4, 6]) + (aMatA[2, 7] * aMPC_PredX[4, 7]) + (aMatA[2, 8] * aMPC_PredX[4, 8])) + ((aMatB[2, 1] * aMPC_PlanU[4, 1]) + (aMatB[2, 2] * aMPC_PlanU[4, 2]) + (aMatB[2, 3] * aMPC_PlanU[4, 3]) + (aMatB[2, 4] * aMPC_PlanU[4, 4]) + (aMatB[2, 5] * aMPC_PlanU[4, 5]) + (aMatB[2, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 3] := ((aMatA[3, 1] * aMPC_PredX[4, 1]) + (aMatA[3, 2] * aMPC_PredX[4, 2]) + (aMatA[3, 3] * aMPC_PredX[4, 3]) + (aMatA[3, 4] * aMPC_PredX[4, 4]) + (aMatA[3, 5] * aMPC_PredX[4, 5]) + (aMatA[3, 6] * aMPC_PredX[4, 6]) + (aMatA[3, 7] * aMPC_PredX[4, 7]) + (aMatA[3, 8] * aMPC_PredX[4, 8])) + ((aMatB[3, 1] * aMPC_PlanU[4, 1]) + (aMatB[3, 2] * aMPC_PlanU[4, 2]) + (aMatB[3, 3] * aMPC_PlanU[4, 3]) + (aMatB[3, 4] * aMPC_PlanU[4, 4]) + (aMatB[3, 5] * aMPC_PlanU[4, 5]) + (aMatB[3, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 4] := ((aMatA[4, 1] * aMPC_PredX[4, 1]) + (aMatA[4, 2] * aMPC_PredX[4, 2]) + (aMatA[4, 3] * aMPC_PredX[4, 3]) + (aMatA[4, 4] * aMPC_PredX[4, 4]) + (aMatA[4, 5] * aMPC_PredX[4, 5]) + (aMatA[4, 6] * aMPC_PredX[4, 6]) + (aMatA[4, 7] * aMPC_PredX[4, 7]) + (aMatA[4, 8] * aMPC_PredX[4, 8])) + ((aMatB[4, 1] * aMPC_PlanU[4, 1]) + (aMatB[4, 2] * aMPC_PlanU[4, 2]) + (aMatB[4, 3] * aMPC_PlanU[4, 3]) + (aMatB[4, 4] * aMPC_PlanU[4, 4]) + (aMatB[4, 5] * aMPC_PlanU[4, 5]) + (aMatB[4, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 5] := ((aMatA[5, 1] * aMPC_PredX[4, 1]) + (aMatA[5, 2] * aMPC_PredX[4, 2]) + (aMatA[5, 3] * aMPC_PredX[4, 3]) + (aMatA[5, 4] * aMPC_PredX[4, 4]) + (aMatA[5, 5] * aMPC_PredX[4, 5]) + (aMatA[5, 6] * aMPC_PredX[4, 6]) + (aMatA[5, 7] * aMPC_PredX[4, 7]) + (aMatA[5, 8] * aMPC_PredX[4, 8])) + ((aMatB[5, 1] * aMPC_PlanU[4, 1]) + (aMatB[5, 2] * aMPC_PlanU[4, 2]) + (aMatB[5, 3] * aMPC_PlanU[4, 3]) + (aMatB[5, 4] * aMPC_PlanU[4, 4]) + (aMatB[5, 5] * aMPC_PlanU[4, 5]) + (aMatB[5, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 6] := ((aMatA[6, 1] * aMPC_PredX[4, 1]) + (aMatA[6, 2] * aMPC_PredX[4, 2]) + (aMatA[6, 3] * aMPC_PredX[4, 3]) + (aMatA[6, 4] * aMPC_PredX[4, 4]) + (aMatA[6, 5] * aMPC_PredX[4, 5]) + (aMatA[6, 6] * aMPC_PredX[4, 6]) + (aMatA[6, 7] * aMPC_PredX[4, 7]) + (aMatA[6, 8] * aMPC_PredX[4, 8])) + ((aMatB[6, 1] * aMPC_PlanU[4, 1]) + (aMatB[6, 2] * aMPC_PlanU[4, 2]) + (aMatB[6, 3] * aMPC_PlanU[4, 3]) + (aMatB[6, 4] * aMPC_PlanU[4, 4]) + (aMatB[6, 5] * aMPC_PlanU[4, 5]) + (aMatB[6, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 7] := ((aMatA[7, 1] * aMPC_PredX[4, 1]) + (aMatA[7, 2] * aMPC_PredX[4, 2]) + (aMatA[7, 3] * aMPC_PredX[4, 3]) + (aMatA[7, 4] * aMPC_PredX[4, 4]) + (aMatA[7, 5] * aMPC_PredX[4, 5]) + (aMatA[7, 6] * aMPC_PredX[4, 6]) + (aMatA[7, 7] * aMPC_PredX[4, 7]) + (aMatA[7, 8] * aMPC_PredX[4, 8])) + ((aMatB[7, 1] * aMPC_PlanU[4, 1]) + (aMatB[7, 2] * aMPC_PlanU[4, 2]) + (aMatB[7, 3] * aMPC_PlanU[4, 3]) + (aMatB[7, 4] * aMPC_PlanU[4, 4]) + (aMatB[7, 5] * aMPC_PlanU[4, 5]) + (aMatB[7, 6] * aMPC_PlanU[4, 6]));
aMPC_PredX[5, 8] := ((aMatA[8, 1] * aMPC_PredX[4, 1]) + (aMatA[8, 2] * aMPC_PredX[4, 2]) + (aMatA[8, 3] * aMPC_PredX[4, 3]) + (aMatA[8, 4] * aMPC_PredX[4, 4]) + (aMatA[8, 5] * aMPC_PredX[4, 5]) + (aMatA[8, 6] * aMPC_PredX[4, 6]) + (aMatA[8, 7] * aMPC_PredX[4, 7]) + (aMatA[8, 8] * aMPC_PredX[4, 8])) + ((aMatB[8, 1] * aMPC_PlanU[4, 1]) + (aMatB[8, 2] * aMPC_PlanU[4, 2]) + (aMatB[8, 3] * aMPC_PlanU[4, 3]) + (aMatB[8, 4] * aMPC_PlanU[4, 4]) + (aMatB[8, 5] * aMPC_PlanU[4, 5]) + (aMatB[8, 6] * aMPC_PlanU[4, 6]));

(* Sweep 2 Forward Prediction Step k=5 -> k+1=6 *)
aMPC_PredX[6, 1] := ((aMatA[1, 1] * aMPC_PredX[5, 1]) + (aMatA[1, 2] * aMPC_PredX[5, 2]) + (aMatA[1, 3] * aMPC_PredX[5, 3]) + (aMatA[1, 4] * aMPC_PredX[5, 4]) + (aMatA[1, 5] * aMPC_PredX[5, 5]) + (aMatA[1, 6] * aMPC_PredX[5, 6]) + (aMatA[1, 7] * aMPC_PredX[5, 7]) + (aMatA[1, 8] * aMPC_PredX[5, 8])) + ((aMatB[1, 1] * aMPC_PlanU[5, 1]) + (aMatB[1, 2] * aMPC_PlanU[5, 2]) + (aMatB[1, 3] * aMPC_PlanU[5, 3]) + (aMatB[1, 4] * aMPC_PlanU[5, 4]) + (aMatB[1, 5] * aMPC_PlanU[5, 5]) + (aMatB[1, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 2] := ((aMatA[2, 1] * aMPC_PredX[5, 1]) + (aMatA[2, 2] * aMPC_PredX[5, 2]) + (aMatA[2, 3] * aMPC_PredX[5, 3]) + (aMatA[2, 4] * aMPC_PredX[5, 4]) + (aMatA[2, 5] * aMPC_PredX[5, 5]) + (aMatA[2, 6] * aMPC_PredX[5, 6]) + (aMatA[2, 7] * aMPC_PredX[5, 7]) + (aMatA[2, 8] * aMPC_PredX[5, 8])) + ((aMatB[2, 1] * aMPC_PlanU[5, 1]) + (aMatB[2, 2] * aMPC_PlanU[5, 2]) + (aMatB[2, 3] * aMPC_PlanU[5, 3]) + (aMatB[2, 4] * aMPC_PlanU[5, 4]) + (aMatB[2, 5] * aMPC_PlanU[5, 5]) + (aMatB[2, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 3] := ((aMatA[3, 1] * aMPC_PredX[5, 1]) + (aMatA[3, 2] * aMPC_PredX[5, 2]) + (aMatA[3, 3] * aMPC_PredX[5, 3]) + (aMatA[3, 4] * aMPC_PredX[5, 4]) + (aMatA[3, 5] * aMPC_PredX[5, 5]) + (aMatA[3, 6] * aMPC_PredX[5, 6]) + (aMatA[3, 7] * aMPC_PredX[5, 7]) + (aMatA[3, 8] * aMPC_PredX[5, 8])) + ((aMatB[3, 1] * aMPC_PlanU[5, 1]) + (aMatB[3, 2] * aMPC_PlanU[5, 2]) + (aMatB[3, 3] * aMPC_PlanU[5, 3]) + (aMatB[3, 4] * aMPC_PlanU[5, 4]) + (aMatB[3, 5] * aMPC_PlanU[5, 5]) + (aMatB[3, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 4] := ((aMatA[4, 1] * aMPC_PredX[5, 1]) + (aMatA[4, 2] * aMPC_PredX[5, 2]) + (aMatA[4, 3] * aMPC_PredX[5, 3]) + (aMatA[4, 4] * aMPC_PredX[5, 4]) + (aMatA[4, 5] * aMPC_PredX[5, 5]) + (aMatA[4, 6] * aMPC_PredX[5, 6]) + (aMatA[4, 7] * aMPC_PredX[5, 7]) + (aMatA[4, 8] * aMPC_PredX[5, 8])) + ((aMatB[4, 1] * aMPC_PlanU[5, 1]) + (aMatB[4, 2] * aMPC_PlanU[5, 2]) + (aMatB[4, 3] * aMPC_PlanU[5, 3]) + (aMatB[4, 4] * aMPC_PlanU[5, 4]) + (aMatB[4, 5] * aMPC_PlanU[5, 5]) + (aMatB[4, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 5] := ((aMatA[5, 1] * aMPC_PredX[5, 1]) + (aMatA[5, 2] * aMPC_PredX[5, 2]) + (aMatA[5, 3] * aMPC_PredX[5, 3]) + (aMatA[5, 4] * aMPC_PredX[5, 4]) + (aMatA[5, 5] * aMPC_PredX[5, 5]) + (aMatA[5, 6] * aMPC_PredX[5, 6]) + (aMatA[5, 7] * aMPC_PredX[5, 7]) + (aMatA[5, 8] * aMPC_PredX[5, 8])) + ((aMatB[5, 1] * aMPC_PlanU[5, 1]) + (aMatB[5, 2] * aMPC_PlanU[5, 2]) + (aMatB[5, 3] * aMPC_PlanU[5, 3]) + (aMatB[5, 4] * aMPC_PlanU[5, 4]) + (aMatB[5, 5] * aMPC_PlanU[5, 5]) + (aMatB[5, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 6] := ((aMatA[6, 1] * aMPC_PredX[5, 1]) + (aMatA[6, 2] * aMPC_PredX[5, 2]) + (aMatA[6, 3] * aMPC_PredX[5, 3]) + (aMatA[6, 4] * aMPC_PredX[5, 4]) + (aMatA[6, 5] * aMPC_PredX[5, 5]) + (aMatA[6, 6] * aMPC_PredX[5, 6]) + (aMatA[6, 7] * aMPC_PredX[5, 7]) + (aMatA[6, 8] * aMPC_PredX[5, 8])) + ((aMatB[6, 1] * aMPC_PlanU[5, 1]) + (aMatB[6, 2] * aMPC_PlanU[5, 2]) + (aMatB[6, 3] * aMPC_PlanU[5, 3]) + (aMatB[6, 4] * aMPC_PlanU[5, 4]) + (aMatB[6, 5] * aMPC_PlanU[5, 5]) + (aMatB[6, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 7] := ((aMatA[7, 1] * aMPC_PredX[5, 1]) + (aMatA[7, 2] * aMPC_PredX[5, 2]) + (aMatA[7, 3] * aMPC_PredX[5, 3]) + (aMatA[7, 4] * aMPC_PredX[5, 4]) + (aMatA[7, 5] * aMPC_PredX[5, 5]) + (aMatA[7, 6] * aMPC_PredX[5, 6]) + (aMatA[7, 7] * aMPC_PredX[5, 7]) + (aMatA[7, 8] * aMPC_PredX[5, 8])) + ((aMatB[7, 1] * aMPC_PlanU[5, 1]) + (aMatB[7, 2] * aMPC_PlanU[5, 2]) + (aMatB[7, 3] * aMPC_PlanU[5, 3]) + (aMatB[7, 4] * aMPC_PlanU[5, 4]) + (aMatB[7, 5] * aMPC_PlanU[5, 5]) + (aMatB[7, 6] * aMPC_PlanU[5, 6]));
aMPC_PredX[6, 8] := ((aMatA[8, 1] * aMPC_PredX[5, 1]) + (aMatA[8, 2] * aMPC_PredX[5, 2]) + (aMatA[8, 3] * aMPC_PredX[5, 3]) + (aMatA[8, 4] * aMPC_PredX[5, 4]) + (aMatA[8, 5] * aMPC_PredX[5, 5]) + (aMatA[8, 6] * aMPC_PredX[5, 6]) + (aMatA[8, 7] * aMPC_PredX[5, 7]) + (aMatA[8, 8] * aMPC_PredX[5, 8])) + ((aMatB[8, 1] * aMPC_PlanU[5, 1]) + (aMatB[8, 2] * aMPC_PlanU[5, 2]) + (aMatB[8, 3] * aMPC_PlanU[5, 3]) + (aMatB[8, 4] * aMPC_PlanU[5, 4]) + (aMatB[8, 5] * aMPC_PlanU[5, 5]) + (aMatB[8, 6] * aMPC_PlanU[5, 6]));

(* Sweep 2 Forward Prediction Step k=6 -> k+1=7 *)
aMPC_PredX[7, 1] := ((aMatA[1, 1] * aMPC_PredX[6, 1]) + (aMatA[1, 2] * aMPC_PredX[6, 2]) + (aMatA[1, 3] * aMPC_PredX[6, 3]) + (aMatA[1, 4] * aMPC_PredX[6, 4]) + (aMatA[1, 5] * aMPC_PredX[6, 5]) + (aMatA[1, 6] * aMPC_PredX[6, 6]) + (aMatA[1, 7] * aMPC_PredX[6, 7]) + (aMatA[1, 8] * aMPC_PredX[6, 8])) + ((aMatB[1, 1] * aMPC_PlanU[6, 1]) + (aMatB[1, 2] * aMPC_PlanU[6, 2]) + (aMatB[1, 3] * aMPC_PlanU[6, 3]) + (aMatB[1, 4] * aMPC_PlanU[6, 4]) + (aMatB[1, 5] * aMPC_PlanU[6, 5]) + (aMatB[1, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 2] := ((aMatA[2, 1] * aMPC_PredX[6, 1]) + (aMatA[2, 2] * aMPC_PredX[6, 2]) + (aMatA[2, 3] * aMPC_PredX[6, 3]) + (aMatA[2, 4] * aMPC_PredX[6, 4]) + (aMatA[2, 5] * aMPC_PredX[6, 5]) + (aMatA[2, 6] * aMPC_PredX[6, 6]) + (aMatA[2, 7] * aMPC_PredX[6, 7]) + (aMatA[2, 8] * aMPC_PredX[6, 8])) + ((aMatB[2, 1] * aMPC_PlanU[6, 1]) + (aMatB[2, 2] * aMPC_PlanU[6, 2]) + (aMatB[2, 3] * aMPC_PlanU[6, 3]) + (aMatB[2, 4] * aMPC_PlanU[6, 4]) + (aMatB[2, 5] * aMPC_PlanU[6, 5]) + (aMatB[2, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 3] := ((aMatA[3, 1] * aMPC_PredX[6, 1]) + (aMatA[3, 2] * aMPC_PredX[6, 2]) + (aMatA[3, 3] * aMPC_PredX[6, 3]) + (aMatA[3, 4] * aMPC_PredX[6, 4]) + (aMatA[3, 5] * aMPC_PredX[6, 5]) + (aMatA[3, 6] * aMPC_PredX[6, 6]) + (aMatA[3, 7] * aMPC_PredX[6, 7]) + (aMatA[3, 8] * aMPC_PredX[6, 8])) + ((aMatB[3, 1] * aMPC_PlanU[6, 1]) + (aMatB[3, 2] * aMPC_PlanU[6, 2]) + (aMatB[3, 3] * aMPC_PlanU[6, 3]) + (aMatB[3, 4] * aMPC_PlanU[6, 4]) + (aMatB[3, 5] * aMPC_PlanU[6, 5]) + (aMatB[3, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 4] := ((aMatA[4, 1] * aMPC_PredX[6, 1]) + (aMatA[4, 2] * aMPC_PredX[6, 2]) + (aMatA[4, 3] * aMPC_PredX[6, 3]) + (aMatA[4, 4] * aMPC_PredX[6, 4]) + (aMatA[4, 5] * aMPC_PredX[6, 5]) + (aMatA[4, 6] * aMPC_PredX[6, 6]) + (aMatA[4, 7] * aMPC_PredX[6, 7]) + (aMatA[4, 8] * aMPC_PredX[6, 8])) + ((aMatB[4, 1] * aMPC_PlanU[6, 1]) + (aMatB[4, 2] * aMPC_PlanU[6, 2]) + (aMatB[4, 3] * aMPC_PlanU[6, 3]) + (aMatB[4, 4] * aMPC_PlanU[6, 4]) + (aMatB[4, 5] * aMPC_PlanU[6, 5]) + (aMatB[4, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 5] := ((aMatA[5, 1] * aMPC_PredX[6, 1]) + (aMatA[5, 2] * aMPC_PredX[6, 2]) + (aMatA[5, 3] * aMPC_PredX[6, 3]) + (aMatA[5, 4] * aMPC_PredX[6, 4]) + (aMatA[5, 5] * aMPC_PredX[6, 5]) + (aMatA[5, 6] * aMPC_PredX[6, 6]) + (aMatA[5, 7] * aMPC_PredX[6, 7]) + (aMatA[5, 8] * aMPC_PredX[6, 8])) + ((aMatB[5, 1] * aMPC_PlanU[6, 1]) + (aMatB[5, 2] * aMPC_PlanU[6, 2]) + (aMatB[5, 3] * aMPC_PlanU[6, 3]) + (aMatB[5, 4] * aMPC_PlanU[6, 4]) + (aMatB[5, 5] * aMPC_PlanU[6, 5]) + (aMatB[5, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 6] := ((aMatA[6, 1] * aMPC_PredX[6, 1]) + (aMatA[6, 2] * aMPC_PredX[6, 2]) + (aMatA[6, 3] * aMPC_PredX[6, 3]) + (aMatA[6, 4] * aMPC_PredX[6, 4]) + (aMatA[6, 5] * aMPC_PredX[6, 5]) + (aMatA[6, 6] * aMPC_PredX[6, 6]) + (aMatA[6, 7] * aMPC_PredX[6, 7]) + (aMatA[6, 8] * aMPC_PredX[6, 8])) + ((aMatB[6, 1] * aMPC_PlanU[6, 1]) + (aMatB[6, 2] * aMPC_PlanU[6, 2]) + (aMatB[6, 3] * aMPC_PlanU[6, 3]) + (aMatB[6, 4] * aMPC_PlanU[6, 4]) + (aMatB[6, 5] * aMPC_PlanU[6, 5]) + (aMatB[6, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 7] := ((aMatA[7, 1] * aMPC_PredX[6, 1]) + (aMatA[7, 2] * aMPC_PredX[6, 2]) + (aMatA[7, 3] * aMPC_PredX[6, 3]) + (aMatA[7, 4] * aMPC_PredX[6, 4]) + (aMatA[7, 5] * aMPC_PredX[6, 5]) + (aMatA[7, 6] * aMPC_PredX[6, 6]) + (aMatA[7, 7] * aMPC_PredX[6, 7]) + (aMatA[7, 8] * aMPC_PredX[6, 8])) + ((aMatB[7, 1] * aMPC_PlanU[6, 1]) + (aMatB[7, 2] * aMPC_PlanU[6, 2]) + (aMatB[7, 3] * aMPC_PlanU[6, 3]) + (aMatB[7, 4] * aMPC_PlanU[6, 4]) + (aMatB[7, 5] * aMPC_PlanU[6, 5]) + (aMatB[7, 6] * aMPC_PlanU[6, 6]));
aMPC_PredX[7, 8] := ((aMatA[8, 1] * aMPC_PredX[6, 1]) + (aMatA[8, 2] * aMPC_PredX[6, 2]) + (aMatA[8, 3] * aMPC_PredX[6, 3]) + (aMatA[8, 4] * aMPC_PredX[6, 4]) + (aMatA[8, 5] * aMPC_PredX[6, 5]) + (aMatA[8, 6] * aMPC_PredX[6, 6]) + (aMatA[8, 7] * aMPC_PredX[6, 7]) + (aMatA[8, 8] * aMPC_PredX[6, 8])) + ((aMatB[8, 1] * aMPC_PlanU[6, 1]) + (aMatB[8, 2] * aMPC_PlanU[6, 2]) + (aMatB[8, 3] * aMPC_PlanU[6, 3]) + (aMatB[8, 4] * aMPC_PlanU[6, 4]) + (aMatB[8, 5] * aMPC_PlanU[6, 5]) + (aMatB[8, 6] * aMPC_PlanU[6, 6]));

(* Sweep 2 Forward Prediction Step k=7 -> k+1=8 *)
aMPC_PredX[8, 1] := ((aMatA[1, 1] * aMPC_PredX[7, 1]) + (aMatA[1, 2] * aMPC_PredX[7, 2]) + (aMatA[1, 3] * aMPC_PredX[7, 3]) + (aMatA[1, 4] * aMPC_PredX[7, 4]) + (aMatA[1, 5] * aMPC_PredX[7, 5]) + (aMatA[1, 6] * aMPC_PredX[7, 6]) + (aMatA[1, 7] * aMPC_PredX[7, 7]) + (aMatA[1, 8] * aMPC_PredX[7, 8])) + ((aMatB[1, 1] * aMPC_PlanU[7, 1]) + (aMatB[1, 2] * aMPC_PlanU[7, 2]) + (aMatB[1, 3] * aMPC_PlanU[7, 3]) + (aMatB[1, 4] * aMPC_PlanU[7, 4]) + (aMatB[1, 5] * aMPC_PlanU[7, 5]) + (aMatB[1, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 2] := ((aMatA[2, 1] * aMPC_PredX[7, 1]) + (aMatA[2, 2] * aMPC_PredX[7, 2]) + (aMatA[2, 3] * aMPC_PredX[7, 3]) + (aMatA[2, 4] * aMPC_PredX[7, 4]) + (aMatA[2, 5] * aMPC_PredX[7, 5]) + (aMatA[2, 6] * aMPC_PredX[7, 6]) + (aMatA[2, 7] * aMPC_PredX[7, 7]) + (aMatA[2, 8] * aMPC_PredX[7, 8])) + ((aMatB[2, 1] * aMPC_PlanU[7, 1]) + (aMatB[2, 2] * aMPC_PlanU[7, 2]) + (aMatB[2, 3] * aMPC_PlanU[7, 3]) + (aMatB[2, 4] * aMPC_PlanU[7, 4]) + (aMatB[2, 5] * aMPC_PlanU[7, 5]) + (aMatB[2, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 3] := ((aMatA[3, 1] * aMPC_PredX[7, 1]) + (aMatA[3, 2] * aMPC_PredX[7, 2]) + (aMatA[3, 3] * aMPC_PredX[7, 3]) + (aMatA[3, 4] * aMPC_PredX[7, 4]) + (aMatA[3, 5] * aMPC_PredX[7, 5]) + (aMatA[3, 6] * aMPC_PredX[7, 6]) + (aMatA[3, 7] * aMPC_PredX[7, 7]) + (aMatA[3, 8] * aMPC_PredX[7, 8])) + ((aMatB[3, 1] * aMPC_PlanU[7, 1]) + (aMatB[3, 2] * aMPC_PlanU[7, 2]) + (aMatB[3, 3] * aMPC_PlanU[7, 3]) + (aMatB[3, 4] * aMPC_PlanU[7, 4]) + (aMatB[3, 5] * aMPC_PlanU[7, 5]) + (aMatB[3, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 4] := ((aMatA[4, 1] * aMPC_PredX[7, 1]) + (aMatA[4, 2] * aMPC_PredX[7, 2]) + (aMatA[4, 3] * aMPC_PredX[7, 3]) + (aMatA[4, 4] * aMPC_PredX[7, 4]) + (aMatA[4, 5] * aMPC_PredX[7, 5]) + (aMatA[4, 6] * aMPC_PredX[7, 6]) + (aMatA[4, 7] * aMPC_PredX[7, 7]) + (aMatA[4, 8] * aMPC_PredX[7, 8])) + ((aMatB[4, 1] * aMPC_PlanU[7, 1]) + (aMatB[4, 2] * aMPC_PlanU[7, 2]) + (aMatB[4, 3] * aMPC_PlanU[7, 3]) + (aMatB[4, 4] * aMPC_PlanU[7, 4]) + (aMatB[4, 5] * aMPC_PlanU[7, 5]) + (aMatB[4, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 5] := ((aMatA[5, 1] * aMPC_PredX[7, 1]) + (aMatA[5, 2] * aMPC_PredX[7, 2]) + (aMatA[5, 3] * aMPC_PredX[7, 3]) + (aMatA[5, 4] * aMPC_PredX[7, 4]) + (aMatA[5, 5] * aMPC_PredX[7, 5]) + (aMatA[5, 6] * aMPC_PredX[7, 6]) + (aMatA[5, 7] * aMPC_PredX[7, 7]) + (aMatA[5, 8] * aMPC_PredX[7, 8])) + ((aMatB[5, 1] * aMPC_PlanU[7, 1]) + (aMatB[5, 2] * aMPC_PlanU[7, 2]) + (aMatB[5, 3] * aMPC_PlanU[7, 3]) + (aMatB[5, 4] * aMPC_PlanU[7, 4]) + (aMatB[5, 5] * aMPC_PlanU[7, 5]) + (aMatB[5, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 6] := ((aMatA[6, 1] * aMPC_PredX[7, 1]) + (aMatA[6, 2] * aMPC_PredX[7, 2]) + (aMatA[6, 3] * aMPC_PredX[7, 3]) + (aMatA[6, 4] * aMPC_PredX[7, 4]) + (aMatA[6, 5] * aMPC_PredX[7, 5]) + (aMatA[6, 6] * aMPC_PredX[7, 6]) + (aMatA[6, 7] * aMPC_PredX[7, 7]) + (aMatA[6, 8] * aMPC_PredX[7, 8])) + ((aMatB[6, 1] * aMPC_PlanU[7, 1]) + (aMatB[6, 2] * aMPC_PlanU[7, 2]) + (aMatB[6, 3] * aMPC_PlanU[7, 3]) + (aMatB[6, 4] * aMPC_PlanU[7, 4]) + (aMatB[6, 5] * aMPC_PlanU[7, 5]) + (aMatB[6, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 7] := ((aMatA[7, 1] * aMPC_PredX[7, 1]) + (aMatA[7, 2] * aMPC_PredX[7, 2]) + (aMatA[7, 3] * aMPC_PredX[7, 3]) + (aMatA[7, 4] * aMPC_PredX[7, 4]) + (aMatA[7, 5] * aMPC_PredX[7, 5]) + (aMatA[7, 6] * aMPC_PredX[7, 6]) + (aMatA[7, 7] * aMPC_PredX[7, 7]) + (aMatA[7, 8] * aMPC_PredX[7, 8])) + ((aMatB[7, 1] * aMPC_PlanU[7, 1]) + (aMatB[7, 2] * aMPC_PlanU[7, 2]) + (aMatB[7, 3] * aMPC_PlanU[7, 3]) + (aMatB[7, 4] * aMPC_PlanU[7, 4]) + (aMatB[7, 5] * aMPC_PlanU[7, 5]) + (aMatB[7, 6] * aMPC_PlanU[7, 6]));
aMPC_PredX[8, 8] := ((aMatA[8, 1] * aMPC_PredX[7, 1]) + (aMatA[8, 2] * aMPC_PredX[7, 2]) + (aMatA[8, 3] * aMPC_PredX[7, 3]) + (aMatA[8, 4] * aMPC_PredX[7, 4]) + (aMatA[8, 5] * aMPC_PredX[7, 5]) + (aMatA[8, 6] * aMPC_PredX[7, 6]) + (aMatA[8, 7] * aMPC_PredX[7, 7]) + (aMatA[8, 8] * aMPC_PredX[7, 8])) + ((aMatB[8, 1] * aMPC_PlanU[7, 1]) + (aMatB[8, 2] * aMPC_PlanU[7, 2]) + (aMatB[8, 3] * aMPC_PlanU[7, 3]) + (aMatB[8, 4] * aMPC_PlanU[7, 4]) + (aMatB[8, 5] * aMPC_PlanU[7, 5]) + (aMatB[8, 6] * aMPC_PlanU[7, 6]));

(* Sweep 2 Quadratic Cost Evaluation J = sum(Q*e^2 + R*u^2 + Rdu*du^2) + P*eN^2 *)
rMPC_StageCost := 0.0;
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[0, 1] - aMPC_Xref[1]) * (aMPC_PredX[0, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[0, 2] - aMPC_Xref[2]) * (aMPC_PredX[0, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[0, 3] - aMPC_Xref[3]) * (aMPC_PredX[0, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[0, 4] - aMPC_Xref[4]) * (aMPC_PredX[0, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[0, 5] - aMPC_Xref[5]) * (aMPC_PredX[0, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[0, 6] - aMPC_Xref[6]) * (aMPC_PredX[0, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[0, 7] - aMPC_Xref[7]) * (aMPC_PredX[0, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[0, 8] - aMPC_Xref[8]) * (aMPC_PredX[0, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[0, 1] - aMPC_Uref[1]) * (aMPC_PlanU[0, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[0, 2] - aMPC_Uref[2]) * (aMPC_PlanU[0, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[0, 3] - aMPC_Uref[3]) * (aMPC_PlanU[0, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[0, 4] - aMPC_Uref[4]) * (aMPC_PlanU[0, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[0, 5] - aMPC_Uref[5]) * (aMPC_PlanU[0, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[0, 6] - aMPC_Uref[6]) * (aMPC_PlanU[0, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[0, 1] - aControlU_Prev[1]) * (aMPC_PlanU[0, 1] - aControlU_Prev[1])) + (aMPC_Rdu[2] * (aMPC_PlanU[0, 2] - aControlU_Prev[2]) * (aMPC_PlanU[0, 2] - aControlU_Prev[2])) + (aMPC_Rdu[3] * (aMPC_PlanU[0, 3] - aControlU_Prev[3]) * (aMPC_PlanU[0, 3] - aControlU_Prev[3])) + (aMPC_Rdu[4] * (aMPC_PlanU[0, 4] - aControlU_Prev[4]) * (aMPC_PlanU[0, 4] - aControlU_Prev[4])) + (aMPC_Rdu[5] * (aMPC_PlanU[0, 5] - aControlU_Prev[5]) * (aMPC_PlanU[0, 5] - aControlU_Prev[5])) + (aMPC_Rdu[6] * (aMPC_PlanU[0, 6] - aControlU_Prev[6]) * (aMPC_PlanU[0, 6] - aControlU_Prev[6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[1, 1] - aMPC_Xref[1]) * (aMPC_PredX[1, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[1, 2] - aMPC_Xref[2]) * (aMPC_PredX[1, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[1, 3] - aMPC_Xref[3]) * (aMPC_PredX[1, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[1, 4] - aMPC_Xref[4]) * (aMPC_PredX[1, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[1, 5] - aMPC_Xref[5]) * (aMPC_PredX[1, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[1, 6] - aMPC_Xref[6]) * (aMPC_PredX[1, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[1, 7] - aMPC_Xref[7]) * (aMPC_PredX[1, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[1, 8] - aMPC_Xref[8]) * (aMPC_PredX[1, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[1, 1] - aMPC_Uref[1]) * (aMPC_PlanU[1, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[1, 2] - aMPC_Uref[2]) * (aMPC_PlanU[1, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[1, 3] - aMPC_Uref[3]) * (aMPC_PlanU[1, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[1, 4] - aMPC_Uref[4]) * (aMPC_PlanU[1, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[1, 5] - aMPC_Uref[5]) * (aMPC_PlanU[1, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[1, 6] - aMPC_Uref[6]) * (aMPC_PlanU[1, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1]) * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2]) * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3]) * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4]) * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5]) * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6]) * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[2, 1] - aMPC_Xref[1]) * (aMPC_PredX[2, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[2, 2] - aMPC_Xref[2]) * (aMPC_PredX[2, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[2, 3] - aMPC_Xref[3]) * (aMPC_PredX[2, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[2, 4] - aMPC_Xref[4]) * (aMPC_PredX[2, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[2, 5] - aMPC_Xref[5]) * (aMPC_PredX[2, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[2, 6] - aMPC_Xref[6]) * (aMPC_PredX[2, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[2, 7] - aMPC_Xref[7]) * (aMPC_PredX[2, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[2, 8] - aMPC_Xref[8]) * (aMPC_PredX[2, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[2, 1] - aMPC_Uref[1]) * (aMPC_PlanU[2, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[2, 2] - aMPC_Uref[2]) * (aMPC_PlanU[2, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[2, 3] - aMPC_Uref[3]) * (aMPC_PlanU[2, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[2, 4] - aMPC_Uref[4]) * (aMPC_PlanU[2, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[2, 5] - aMPC_Uref[5]) * (aMPC_PlanU[2, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[2, 6] - aMPC_Uref[6]) * (aMPC_PlanU[2, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1]) * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2]) * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3]) * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4]) * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5]) * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6]) * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[3, 1] - aMPC_Xref[1]) * (aMPC_PredX[3, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[3, 2] - aMPC_Xref[2]) * (aMPC_PredX[3, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[3, 3] - aMPC_Xref[3]) * (aMPC_PredX[3, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[3, 4] - aMPC_Xref[4]) * (aMPC_PredX[3, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[3, 5] - aMPC_Xref[5]) * (aMPC_PredX[3, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[3, 6] - aMPC_Xref[6]) * (aMPC_PredX[3, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[3, 7] - aMPC_Xref[7]) * (aMPC_PredX[3, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[3, 8] - aMPC_Xref[8]) * (aMPC_PredX[3, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[3, 1] - aMPC_Uref[1]) * (aMPC_PlanU[3, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[3, 2] - aMPC_Uref[2]) * (aMPC_PlanU[3, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[3, 3] - aMPC_Uref[3]) * (aMPC_PlanU[3, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[3, 4] - aMPC_Uref[4]) * (aMPC_PlanU[3, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[3, 5] - aMPC_Uref[5]) * (aMPC_PlanU[3, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[3, 6] - aMPC_Uref[6]) * (aMPC_PlanU[3, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1]) * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2]) * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3]) * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4]) * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5]) * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6]) * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[4, 1] - aMPC_Xref[1]) * (aMPC_PredX[4, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[4, 2] - aMPC_Xref[2]) * (aMPC_PredX[4, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[4, 3] - aMPC_Xref[3]) * (aMPC_PredX[4, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[4, 4] - aMPC_Xref[4]) * (aMPC_PredX[4, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[4, 5] - aMPC_Xref[5]) * (aMPC_PredX[4, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[4, 6] - aMPC_Xref[6]) * (aMPC_PredX[4, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[4, 7] - aMPC_Xref[7]) * (aMPC_PredX[4, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[4, 8] - aMPC_Xref[8]) * (aMPC_PredX[4, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[4, 1] - aMPC_Uref[1]) * (aMPC_PlanU[4, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[4, 2] - aMPC_Uref[2]) * (aMPC_PlanU[4, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[4, 3] - aMPC_Uref[3]) * (aMPC_PlanU[4, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[4, 4] - aMPC_Uref[4]) * (aMPC_PlanU[4, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[4, 5] - aMPC_Uref[5]) * (aMPC_PlanU[4, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[4, 6] - aMPC_Uref[6]) * (aMPC_PlanU[4, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1]) * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2]) * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3]) * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4]) * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5]) * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6]) * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[5, 1] - aMPC_Xref[1]) * (aMPC_PredX[5, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[5, 2] - aMPC_Xref[2]) * (aMPC_PredX[5, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[5, 3] - aMPC_Xref[3]) * (aMPC_PredX[5, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[5, 4] - aMPC_Xref[4]) * (aMPC_PredX[5, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[5, 5] - aMPC_Xref[5]) * (aMPC_PredX[5, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[5, 6] - aMPC_Xref[6]) * (aMPC_PredX[5, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[5, 7] - aMPC_Xref[7]) * (aMPC_PredX[5, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[5, 8] - aMPC_Xref[8]) * (aMPC_PredX[5, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[5, 1] - aMPC_Uref[1]) * (aMPC_PlanU[5, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[5, 2] - aMPC_Uref[2]) * (aMPC_PlanU[5, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[5, 3] - aMPC_Uref[3]) * (aMPC_PlanU[5, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[5, 4] - aMPC_Uref[4]) * (aMPC_PlanU[5, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[5, 5] - aMPC_Uref[5]) * (aMPC_PlanU[5, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[5, 6] - aMPC_Uref[6]) * (aMPC_PlanU[5, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1]) * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2]) * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3]) * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4]) * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5]) * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6]) * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[6, 1] - aMPC_Xref[1]) * (aMPC_PredX[6, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[6, 2] - aMPC_Xref[2]) * (aMPC_PredX[6, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[6, 3] - aMPC_Xref[3]) * (aMPC_PredX[6, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[6, 4] - aMPC_Xref[4]) * (aMPC_PredX[6, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[6, 5] - aMPC_Xref[5]) * (aMPC_PredX[6, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[6, 6] - aMPC_Xref[6]) * (aMPC_PredX[6, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[6, 7] - aMPC_Xref[7]) * (aMPC_PredX[6, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[6, 8] - aMPC_Xref[8]) * (aMPC_PredX[6, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[6, 1] - aMPC_Uref[1]) * (aMPC_PlanU[6, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[6, 2] - aMPC_Uref[2]) * (aMPC_PlanU[6, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[6, 3] - aMPC_Uref[3]) * (aMPC_PlanU[6, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[6, 4] - aMPC_Uref[4]) * (aMPC_PlanU[6, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[6, 5] - aMPC_Uref[5]) * (aMPC_PlanU[6, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[6, 6] - aMPC_Uref[6]) * (aMPC_PlanU[6, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1]) * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2]) * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3]) * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4]) * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5]) * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6]) * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6])));
rMPC_StageCost := rMPC_StageCost + ((aMPC_Q[1] * (aMPC_PredX[7, 1] - aMPC_Xref[1]) * (aMPC_PredX[7, 1] - aMPC_Xref[1])) + (aMPC_Q[2] * (aMPC_PredX[7, 2] - aMPC_Xref[2]) * (aMPC_PredX[7, 2] - aMPC_Xref[2])) + (aMPC_Q[3] * (aMPC_PredX[7, 3] - aMPC_Xref[3]) * (aMPC_PredX[7, 3] - aMPC_Xref[3])) + (aMPC_Q[4] * (aMPC_PredX[7, 4] - aMPC_Xref[4]) * (aMPC_PredX[7, 4] - aMPC_Xref[4])) + (aMPC_Q[5] * (aMPC_PredX[7, 5] - aMPC_Xref[5]) * (aMPC_PredX[7, 5] - aMPC_Xref[5])) + (aMPC_Q[6] * (aMPC_PredX[7, 6] - aMPC_Xref[6]) * (aMPC_PredX[7, 6] - aMPC_Xref[6])) + (aMPC_Q[7] * (aMPC_PredX[7, 7] - aMPC_Xref[7]) * (aMPC_PredX[7, 7] - aMPC_Xref[7])) + (aMPC_Q[8] * (aMPC_PredX[7, 8] - aMPC_Xref[8]) * (aMPC_PredX[7, 8] - aMPC_Xref[8]))) + ((aMPC_R[1] * (aMPC_PlanU[7, 1] - aMPC_Uref[1]) * (aMPC_PlanU[7, 1] - aMPC_Uref[1])) + (aMPC_R[2] * (aMPC_PlanU[7, 2] - aMPC_Uref[2]) * (aMPC_PlanU[7, 2] - aMPC_Uref[2])) + (aMPC_R[3] * (aMPC_PlanU[7, 3] - aMPC_Uref[3]) * (aMPC_PlanU[7, 3] - aMPC_Uref[3])) + (aMPC_R[4] * (aMPC_PlanU[7, 4] - aMPC_Uref[4]) * (aMPC_PlanU[7, 4] - aMPC_Uref[4])) + (aMPC_R[5] * (aMPC_PlanU[7, 5] - aMPC_Uref[5]) * (aMPC_PlanU[7, 5] - aMPC_Uref[5])) + (aMPC_R[6] * (aMPC_PlanU[7, 6] - aMPC_Uref[6]) * (aMPC_PlanU[7, 6] - aMPC_Uref[6]))) + ((aMPC_Rdu[1] * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1]) * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1])) + (aMPC_Rdu[2] * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2]) * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2])) + (aMPC_Rdu[3] * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3]) * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3])) + (aMPC_Rdu[4] * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4]) * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4])) + (aMPC_Rdu[5] * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5]) * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5])) + (aMPC_Rdu[6] * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6]) * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6])));
rMPC_TerminalCost := (aMPC_P[1] * (aMPC_PredX[8, 1] - aMPC_Xref[1]) * (aMPC_PredX[8, 1] - aMPC_Xref[1])) + (aMPC_P[2] * (aMPC_PredX[8, 2] - aMPC_Xref[2]) * (aMPC_PredX[8, 2] - aMPC_Xref[2])) + (aMPC_P[3] * (aMPC_PredX[8, 3] - aMPC_Xref[3]) * (aMPC_PredX[8, 3] - aMPC_Xref[3])) + (aMPC_P[4] * (aMPC_PredX[8, 4] - aMPC_Xref[4]) * (aMPC_PredX[8, 4] - aMPC_Xref[4])) + (aMPC_P[5] * (aMPC_PredX[8, 5] - aMPC_Xref[5]) * (aMPC_PredX[8, 5] - aMPC_Xref[5])) + (aMPC_P[6] * (aMPC_PredX[8, 6] - aMPC_Xref[6]) * (aMPC_PredX[8, 6] - aMPC_Xref[6])) + (aMPC_P[7] * (aMPC_PredX[8, 7] - aMPC_Xref[7]) * (aMPC_PredX[8, 7] - aMPC_Xref[7])) + (aMPC_P[8] * (aMPC_PredX[8, 8] - aMPC_Xref[8]) * (aMPC_PredX[8, 8] - aMPC_Xref[8]));
(* Soft Constraint Barrier Penalties: 80 kN Press Limit & 430 deg C Cu Oxidation Ceiling *)
rMPC_PenaltyBarrier := 0.0;
IF aMPC_PredX[1, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[1, 7] - 78.0) * (aMPC_PredX[1, 7] - 78.0)); END_IF;
IF aMPC_PredX[1, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[1, 3] - 420.0) * (aMPC_PredX[1, 3] - 420.0)); END_IF;
IF aMPC_PredX[2, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[2, 7] - 78.0) * (aMPC_PredX[2, 7] - 78.0)); END_IF;
IF aMPC_PredX[2, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[2, 3] - 420.0) * (aMPC_PredX[2, 3] - 420.0)); END_IF;
IF aMPC_PredX[3, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[3, 7] - 78.0) * (aMPC_PredX[3, 7] - 78.0)); END_IF;
IF aMPC_PredX[3, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[3, 3] - 420.0) * (aMPC_PredX[3, 3] - 420.0)); END_IF;
IF aMPC_PredX[4, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[4, 7] - 78.0) * (aMPC_PredX[4, 7] - 78.0)); END_IF;
IF aMPC_PredX[4, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[4, 3] - 420.0) * (aMPC_PredX[4, 3] - 420.0)); END_IF;
IF aMPC_PredX[5, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[5, 7] - 78.0) * (aMPC_PredX[5, 7] - 78.0)); END_IF;
IF aMPC_PredX[5, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[5, 3] - 420.0) * (aMPC_PredX[5, 3] - 420.0)); END_IF;
IF aMPC_PredX[6, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[6, 7] - 78.0) * (aMPC_PredX[6, 7] - 78.0)); END_IF;
IF aMPC_PredX[6, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[6, 3] - 420.0) * (aMPC_PredX[6, 3] - 420.0)); END_IF;
IF aMPC_PredX[7, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[7, 7] - 78.0) * (aMPC_PredX[7, 7] - 78.0)); END_IF;
IF aMPC_PredX[7, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[7, 3] - 420.0) * (aMPC_PredX[7, 3] - 420.0)); END_IF;
IF aMPC_PredX[8, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[8, 7] - 78.0) * (aMPC_PredX[8, 7] - 78.0)); END_IF;
IF aMPC_PredX[8, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[8, 3] - 420.0) * (aMPC_PredX[8, 3] - 420.0)); END_IF;
rMPC_CostValue := rMPC_StageCost + rMPC_TerminalCost + rMPC_PenaltyBarrier;

(* Sweep 2 Terminal Co-State Adjoint lambda[8] = 2 * P * (x[8] - x_ref) *)
aMPC_Lambda[8, 1] := 2.0 * aMPC_P[1] * (aMPC_PredX[8, 1] - aMPC_Xref[1]);
aMPC_Lambda[8, 2] := 2.0 * aMPC_P[2] * (aMPC_PredX[8, 2] - aMPC_Xref[2]);
aMPC_Lambda[8, 3] := 2.0 * aMPC_P[3] * (aMPC_PredX[8, 3] - aMPC_Xref[3]);
aMPC_Lambda[8, 4] := 2.0 * aMPC_P[4] * (aMPC_PredX[8, 4] - aMPC_Xref[4]);
aMPC_Lambda[8, 5] := 2.0 * aMPC_P[5] * (aMPC_PredX[8, 5] - aMPC_Xref[5]);
aMPC_Lambda[8, 6] := 2.0 * aMPC_P[6] * (aMPC_PredX[8, 6] - aMPC_Xref[6]);
aMPC_Lambda[8, 7] := 2.0 * aMPC_P[7] * (aMPC_PredX[8, 7] - aMPC_Xref[7]);
aMPC_Lambda[8, 8] := 2.0 * aMPC_P[8] * (aMPC_PredX[8, 8] - aMPC_Xref[8]);

(* Sweep 2 Backward Adjoint lambda[7] & Control Gradient dJ/du[7] *)
aMPC_Lambda[7, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[7, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[8, 1]) + (aMatA[2, 1] * aMPC_Lambda[8, 2]) + (aMatA[3, 1] * aMPC_Lambda[8, 3]) + (aMatA[4, 1] * aMPC_Lambda[8, 4]) + (aMatA[5, 1] * aMPC_Lambda[8, 5]) + (aMatA[6, 1] * aMPC_Lambda[8, 6]) + (aMatA[7, 1] * aMPC_Lambda[8, 7]) + (aMatA[8, 1] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[7, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[8, 1]) + (aMatA[2, 2] * aMPC_Lambda[8, 2]) + (aMatA[3, 2] * aMPC_Lambda[8, 3]) + (aMatA[4, 2] * aMPC_Lambda[8, 4]) + (aMatA[5, 2] * aMPC_Lambda[8, 5]) + (aMatA[6, 2] * aMPC_Lambda[8, 6]) + (aMatA[7, 2] * aMPC_Lambda[8, 7]) + (aMatA[8, 2] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[7, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[8, 1]) + (aMatA[2, 3] * aMPC_Lambda[8, 2]) + (aMatA[3, 3] * aMPC_Lambda[8, 3]) + (aMatA[4, 3] * aMPC_Lambda[8, 4]) + (aMatA[5, 3] * aMPC_Lambda[8, 5]) + (aMatA[6, 3] * aMPC_Lambda[8, 6]) + (aMatA[7, 3] * aMPC_Lambda[8, 7]) + (aMatA[8, 3] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[7, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[8, 1]) + (aMatA[2, 4] * aMPC_Lambda[8, 2]) + (aMatA[3, 4] * aMPC_Lambda[8, 3]) + (aMatA[4, 4] * aMPC_Lambda[8, 4]) + (aMatA[5, 4] * aMPC_Lambda[8, 5]) + (aMatA[6, 4] * aMPC_Lambda[8, 6]) + (aMatA[7, 4] * aMPC_Lambda[8, 7]) + (aMatA[8, 4] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[7, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[8, 1]) + (aMatA[2, 5] * aMPC_Lambda[8, 2]) + (aMatA[3, 5] * aMPC_Lambda[8, 3]) + (aMatA[4, 5] * aMPC_Lambda[8, 4]) + (aMatA[5, 5] * aMPC_Lambda[8, 5]) + (aMatA[6, 5] * aMPC_Lambda[8, 6]) + (aMatA[7, 5] * aMPC_Lambda[8, 7]) + (aMatA[8, 5] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[7, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[8, 1]) + (aMatA[2, 6] * aMPC_Lambda[8, 2]) + (aMatA[3, 6] * aMPC_Lambda[8, 3]) + (aMatA[4, 6] * aMPC_Lambda[8, 4]) + (aMatA[5, 6] * aMPC_Lambda[8, 5]) + (aMatA[6, 6] * aMPC_Lambda[8, 6]) + (aMatA[7, 6] * aMPC_Lambda[8, 7]) + (aMatA[8, 6] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[7, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[8, 1]) + (aMatA[2, 7] * aMPC_Lambda[8, 2]) + (aMatA[3, 7] * aMPC_Lambda[8, 3]) + (aMatA[4, 7] * aMPC_Lambda[8, 4]) + (aMatA[5, 7] * aMPC_Lambda[8, 5]) + (aMatA[6, 7] * aMPC_Lambda[8, 6]) + (aMatA[7, 7] * aMPC_Lambda[8, 7]) + (aMatA[8, 7] * aMPC_Lambda[8, 8]));
aMPC_Lambda[7, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[7, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[8, 1]) + (aMatA[2, 8] * aMPC_Lambda[8, 2]) + (aMatA[3, 8] * aMPC_Lambda[8, 3]) + (aMatA[4, 8] * aMPC_Lambda[8, 4]) + (aMatA[5, 8] * aMPC_Lambda[8, 5]) + (aMatA[6, 8] * aMPC_Lambda[8, 6]) + (aMatA[7, 8] * aMPC_Lambda[8, 7]) + (aMatA[8, 8] * aMPC_Lambda[8, 8]));
aMPC_GradU[7, 1] := ((aMatB[1, 1] * aMPC_Lambda[8, 1]) + (aMatB[2, 1] * aMPC_Lambda[8, 2]) + (aMatB[3, 1] * aMPC_Lambda[8, 3]) + (aMatB[4, 1] * aMPC_Lambda[8, 4]) + (aMatB[5, 1] * aMPC_Lambda[8, 5]) + (aMatB[6, 1] * aMPC_Lambda[8, 6]) + (aMatB[7, 1] * aMPC_Lambda[8, 7]) + (aMatB[8, 1] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[7, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[7, 1] - aMPC_PlanU[6, 1]));
aMPC_PlanU[7, 1] := aMPC_PlanU[7, 1] - (rMPC_StepAlpha * aMPC_GradU[7, 1]);
IF aMPC_PlanU[7, 1] < aMPC_Umin[1] THEN aMPC_PlanU[7, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[7, 1] > aMPC_Umax[1] THEN aMPC_PlanU[7, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[7, 2] := ((aMatB[1, 2] * aMPC_Lambda[8, 1]) + (aMatB[2, 2] * aMPC_Lambda[8, 2]) + (aMatB[3, 2] * aMPC_Lambda[8, 3]) + (aMatB[4, 2] * aMPC_Lambda[8, 4]) + (aMatB[5, 2] * aMPC_Lambda[8, 5]) + (aMatB[6, 2] * aMPC_Lambda[8, 6]) + (aMatB[7, 2] * aMPC_Lambda[8, 7]) + (aMatB[8, 2] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[7, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[7, 2] - aMPC_PlanU[6, 2]));
aMPC_PlanU[7, 2] := aMPC_PlanU[7, 2] - (rMPC_StepAlpha * aMPC_GradU[7, 2]);
IF aMPC_PlanU[7, 2] < aMPC_Umin[2] THEN aMPC_PlanU[7, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[7, 2] > aMPC_Umax[2] THEN aMPC_PlanU[7, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[7, 3] := ((aMatB[1, 3] * aMPC_Lambda[8, 1]) + (aMatB[2, 3] * aMPC_Lambda[8, 2]) + (aMatB[3, 3] * aMPC_Lambda[8, 3]) + (aMatB[4, 3] * aMPC_Lambda[8, 4]) + (aMatB[5, 3] * aMPC_Lambda[8, 5]) + (aMatB[6, 3] * aMPC_Lambda[8, 6]) + (aMatB[7, 3] * aMPC_Lambda[8, 7]) + (aMatB[8, 3] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[7, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[7, 3] - aMPC_PlanU[6, 3]));
aMPC_PlanU[7, 3] := aMPC_PlanU[7, 3] - (rMPC_StepAlpha * aMPC_GradU[7, 3]);
IF aMPC_PlanU[7, 3] < aMPC_Umin[3] THEN aMPC_PlanU[7, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[7, 3] > aMPC_Umax[3] THEN aMPC_PlanU[7, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[7, 4] := ((aMatB[1, 4] * aMPC_Lambda[8, 1]) + (aMatB[2, 4] * aMPC_Lambda[8, 2]) + (aMatB[3, 4] * aMPC_Lambda[8, 3]) + (aMatB[4, 4] * aMPC_Lambda[8, 4]) + (aMatB[5, 4] * aMPC_Lambda[8, 5]) + (aMatB[6, 4] * aMPC_Lambda[8, 6]) + (aMatB[7, 4] * aMPC_Lambda[8, 7]) + (aMatB[8, 4] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[7, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[7, 4] - aMPC_PlanU[6, 4]));
aMPC_PlanU[7, 4] := aMPC_PlanU[7, 4] - (rMPC_StepAlpha * aMPC_GradU[7, 4]);
IF aMPC_PlanU[7, 4] < aMPC_Umin[4] THEN aMPC_PlanU[7, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[7, 4] > aMPC_Umax[4] THEN aMPC_PlanU[7, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[7, 5] := ((aMatB[1, 5] * aMPC_Lambda[8, 1]) + (aMatB[2, 5] * aMPC_Lambda[8, 2]) + (aMatB[3, 5] * aMPC_Lambda[8, 3]) + (aMatB[4, 5] * aMPC_Lambda[8, 4]) + (aMatB[5, 5] * aMPC_Lambda[8, 5]) + (aMatB[6, 5] * aMPC_Lambda[8, 6]) + (aMatB[7, 5] * aMPC_Lambda[8, 7]) + (aMatB[8, 5] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[7, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[7, 5] - aMPC_PlanU[6, 5]));
aMPC_PlanU[7, 5] := aMPC_PlanU[7, 5] - (rMPC_StepAlpha * aMPC_GradU[7, 5]);
IF aMPC_PlanU[7, 5] < aMPC_Umin[5] THEN aMPC_PlanU[7, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[7, 5] > aMPC_Umax[5] THEN aMPC_PlanU[7, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[7, 6] := ((aMatB[1, 6] * aMPC_Lambda[8, 1]) + (aMatB[2, 6] * aMPC_Lambda[8, 2]) + (aMatB[3, 6] * aMPC_Lambda[8, 3]) + (aMatB[4, 6] * aMPC_Lambda[8, 4]) + (aMatB[5, 6] * aMPC_Lambda[8, 5]) + (aMatB[6, 6] * aMPC_Lambda[8, 6]) + (aMatB[7, 6] * aMPC_Lambda[8, 7]) + (aMatB[8, 6] * aMPC_Lambda[8, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[7, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[7, 6] - aMPC_PlanU[6, 6]));
aMPC_PlanU[7, 6] := aMPC_PlanU[7, 6] - (rMPC_StepAlpha * aMPC_GradU[7, 6]);
IF aMPC_PlanU[7, 6] < aMPC_Umin[6] THEN aMPC_PlanU[7, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[7, 6] > aMPC_Umax[6] THEN aMPC_PlanU[7, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[6] & Control Gradient dJ/du[6] *)
aMPC_Lambda[6, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[6, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[7, 1]) + (aMatA[2, 1] * aMPC_Lambda[7, 2]) + (aMatA[3, 1] * aMPC_Lambda[7, 3]) + (aMatA[4, 1] * aMPC_Lambda[7, 4]) + (aMatA[5, 1] * aMPC_Lambda[7, 5]) + (aMatA[6, 1] * aMPC_Lambda[7, 6]) + (aMatA[7, 1] * aMPC_Lambda[7, 7]) + (aMatA[8, 1] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[6, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[7, 1]) + (aMatA[2, 2] * aMPC_Lambda[7, 2]) + (aMatA[3, 2] * aMPC_Lambda[7, 3]) + (aMatA[4, 2] * aMPC_Lambda[7, 4]) + (aMatA[5, 2] * aMPC_Lambda[7, 5]) + (aMatA[6, 2] * aMPC_Lambda[7, 6]) + (aMatA[7, 2] * aMPC_Lambda[7, 7]) + (aMatA[8, 2] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[6, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[7, 1]) + (aMatA[2, 3] * aMPC_Lambda[7, 2]) + (aMatA[3, 3] * aMPC_Lambda[7, 3]) + (aMatA[4, 3] * aMPC_Lambda[7, 4]) + (aMatA[5, 3] * aMPC_Lambda[7, 5]) + (aMatA[6, 3] * aMPC_Lambda[7, 6]) + (aMatA[7, 3] * aMPC_Lambda[7, 7]) + (aMatA[8, 3] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[6, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[7, 1]) + (aMatA[2, 4] * aMPC_Lambda[7, 2]) + (aMatA[3, 4] * aMPC_Lambda[7, 3]) + (aMatA[4, 4] * aMPC_Lambda[7, 4]) + (aMatA[5, 4] * aMPC_Lambda[7, 5]) + (aMatA[6, 4] * aMPC_Lambda[7, 6]) + (aMatA[7, 4] * aMPC_Lambda[7, 7]) + (aMatA[8, 4] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[6, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[7, 1]) + (aMatA[2, 5] * aMPC_Lambda[7, 2]) + (aMatA[3, 5] * aMPC_Lambda[7, 3]) + (aMatA[4, 5] * aMPC_Lambda[7, 4]) + (aMatA[5, 5] * aMPC_Lambda[7, 5]) + (aMatA[6, 5] * aMPC_Lambda[7, 6]) + (aMatA[7, 5] * aMPC_Lambda[7, 7]) + (aMatA[8, 5] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[6, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[7, 1]) + (aMatA[2, 6] * aMPC_Lambda[7, 2]) + (aMatA[3, 6] * aMPC_Lambda[7, 3]) + (aMatA[4, 6] * aMPC_Lambda[7, 4]) + (aMatA[5, 6] * aMPC_Lambda[7, 5]) + (aMatA[6, 6] * aMPC_Lambda[7, 6]) + (aMatA[7, 6] * aMPC_Lambda[7, 7]) + (aMatA[8, 6] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[6, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[7, 1]) + (aMatA[2, 7] * aMPC_Lambda[7, 2]) + (aMatA[3, 7] * aMPC_Lambda[7, 3]) + (aMatA[4, 7] * aMPC_Lambda[7, 4]) + (aMatA[5, 7] * aMPC_Lambda[7, 5]) + (aMatA[6, 7] * aMPC_Lambda[7, 6]) + (aMatA[7, 7] * aMPC_Lambda[7, 7]) + (aMatA[8, 7] * aMPC_Lambda[7, 8]));
aMPC_Lambda[6, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[6, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[7, 1]) + (aMatA[2, 8] * aMPC_Lambda[7, 2]) + (aMatA[3, 8] * aMPC_Lambda[7, 3]) + (aMatA[4, 8] * aMPC_Lambda[7, 4]) + (aMatA[5, 8] * aMPC_Lambda[7, 5]) + (aMatA[6, 8] * aMPC_Lambda[7, 6]) + (aMatA[7, 8] * aMPC_Lambda[7, 7]) + (aMatA[8, 8] * aMPC_Lambda[7, 8]));
aMPC_GradU[6, 1] := ((aMatB[1, 1] * aMPC_Lambda[7, 1]) + (aMatB[2, 1] * aMPC_Lambda[7, 2]) + (aMatB[3, 1] * aMPC_Lambda[7, 3]) + (aMatB[4, 1] * aMPC_Lambda[7, 4]) + (aMatB[5, 1] * aMPC_Lambda[7, 5]) + (aMatB[6, 1] * aMPC_Lambda[7, 6]) + (aMatB[7, 1] * aMPC_Lambda[7, 7]) + (aMatB[8, 1] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[6, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[6, 1] - aMPC_PlanU[5, 1]));
aMPC_PlanU[6, 1] := aMPC_PlanU[6, 1] - (rMPC_StepAlpha * aMPC_GradU[6, 1]);
IF aMPC_PlanU[6, 1] < aMPC_Umin[1] THEN aMPC_PlanU[6, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[6, 1] > aMPC_Umax[1] THEN aMPC_PlanU[6, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[6, 2] := ((aMatB[1, 2] * aMPC_Lambda[7, 1]) + (aMatB[2, 2] * aMPC_Lambda[7, 2]) + (aMatB[3, 2] * aMPC_Lambda[7, 3]) + (aMatB[4, 2] * aMPC_Lambda[7, 4]) + (aMatB[5, 2] * aMPC_Lambda[7, 5]) + (aMatB[6, 2] * aMPC_Lambda[7, 6]) + (aMatB[7, 2] * aMPC_Lambda[7, 7]) + (aMatB[8, 2] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[6, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[6, 2] - aMPC_PlanU[5, 2]));
aMPC_PlanU[6, 2] := aMPC_PlanU[6, 2] - (rMPC_StepAlpha * aMPC_GradU[6, 2]);
IF aMPC_PlanU[6, 2] < aMPC_Umin[2] THEN aMPC_PlanU[6, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[6, 2] > aMPC_Umax[2] THEN aMPC_PlanU[6, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[6, 3] := ((aMatB[1, 3] * aMPC_Lambda[7, 1]) + (aMatB[2, 3] * aMPC_Lambda[7, 2]) + (aMatB[3, 3] * aMPC_Lambda[7, 3]) + (aMatB[4, 3] * aMPC_Lambda[7, 4]) + (aMatB[5, 3] * aMPC_Lambda[7, 5]) + (aMatB[6, 3] * aMPC_Lambda[7, 6]) + (aMatB[7, 3] * aMPC_Lambda[7, 7]) + (aMatB[8, 3] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[6, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[6, 3] - aMPC_PlanU[5, 3]));
aMPC_PlanU[6, 3] := aMPC_PlanU[6, 3] - (rMPC_StepAlpha * aMPC_GradU[6, 3]);
IF aMPC_PlanU[6, 3] < aMPC_Umin[3] THEN aMPC_PlanU[6, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[6, 3] > aMPC_Umax[3] THEN aMPC_PlanU[6, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[6, 4] := ((aMatB[1, 4] * aMPC_Lambda[7, 1]) + (aMatB[2, 4] * aMPC_Lambda[7, 2]) + (aMatB[3, 4] * aMPC_Lambda[7, 3]) + (aMatB[4, 4] * aMPC_Lambda[7, 4]) + (aMatB[5, 4] * aMPC_Lambda[7, 5]) + (aMatB[6, 4] * aMPC_Lambda[7, 6]) + (aMatB[7, 4] * aMPC_Lambda[7, 7]) + (aMatB[8, 4] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[6, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[6, 4] - aMPC_PlanU[5, 4]));
aMPC_PlanU[6, 4] := aMPC_PlanU[6, 4] - (rMPC_StepAlpha * aMPC_GradU[6, 4]);
IF aMPC_PlanU[6, 4] < aMPC_Umin[4] THEN aMPC_PlanU[6, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[6, 4] > aMPC_Umax[4] THEN aMPC_PlanU[6, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[6, 5] := ((aMatB[1, 5] * aMPC_Lambda[7, 1]) + (aMatB[2, 5] * aMPC_Lambda[7, 2]) + (aMatB[3, 5] * aMPC_Lambda[7, 3]) + (aMatB[4, 5] * aMPC_Lambda[7, 4]) + (aMatB[5, 5] * aMPC_Lambda[7, 5]) + (aMatB[6, 5] * aMPC_Lambda[7, 6]) + (aMatB[7, 5] * aMPC_Lambda[7, 7]) + (aMatB[8, 5] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[6, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[6, 5] - aMPC_PlanU[5, 5]));
aMPC_PlanU[6, 5] := aMPC_PlanU[6, 5] - (rMPC_StepAlpha * aMPC_GradU[6, 5]);
IF aMPC_PlanU[6, 5] < aMPC_Umin[5] THEN aMPC_PlanU[6, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[6, 5] > aMPC_Umax[5] THEN aMPC_PlanU[6, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[6, 6] := ((aMatB[1, 6] * aMPC_Lambda[7, 1]) + (aMatB[2, 6] * aMPC_Lambda[7, 2]) + (aMatB[3, 6] * aMPC_Lambda[7, 3]) + (aMatB[4, 6] * aMPC_Lambda[7, 4]) + (aMatB[5, 6] * aMPC_Lambda[7, 5]) + (aMatB[6, 6] * aMPC_Lambda[7, 6]) + (aMatB[7, 6] * aMPC_Lambda[7, 7]) + (aMatB[8, 6] * aMPC_Lambda[7, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[6, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[6, 6] - aMPC_PlanU[5, 6]));
aMPC_PlanU[6, 6] := aMPC_PlanU[6, 6] - (rMPC_StepAlpha * aMPC_GradU[6, 6]);
IF aMPC_PlanU[6, 6] < aMPC_Umin[6] THEN aMPC_PlanU[6, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[6, 6] > aMPC_Umax[6] THEN aMPC_PlanU[6, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[5] & Control Gradient dJ/du[5] *)
aMPC_Lambda[5, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[5, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[6, 1]) + (aMatA[2, 1] * aMPC_Lambda[6, 2]) + (aMatA[3, 1] * aMPC_Lambda[6, 3]) + (aMatA[4, 1] * aMPC_Lambda[6, 4]) + (aMatA[5, 1] * aMPC_Lambda[6, 5]) + (aMatA[6, 1] * aMPC_Lambda[6, 6]) + (aMatA[7, 1] * aMPC_Lambda[6, 7]) + (aMatA[8, 1] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[5, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[6, 1]) + (aMatA[2, 2] * aMPC_Lambda[6, 2]) + (aMatA[3, 2] * aMPC_Lambda[6, 3]) + (aMatA[4, 2] * aMPC_Lambda[6, 4]) + (aMatA[5, 2] * aMPC_Lambda[6, 5]) + (aMatA[6, 2] * aMPC_Lambda[6, 6]) + (aMatA[7, 2] * aMPC_Lambda[6, 7]) + (aMatA[8, 2] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[5, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[6, 1]) + (aMatA[2, 3] * aMPC_Lambda[6, 2]) + (aMatA[3, 3] * aMPC_Lambda[6, 3]) + (aMatA[4, 3] * aMPC_Lambda[6, 4]) + (aMatA[5, 3] * aMPC_Lambda[6, 5]) + (aMatA[6, 3] * aMPC_Lambda[6, 6]) + (aMatA[7, 3] * aMPC_Lambda[6, 7]) + (aMatA[8, 3] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[5, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[6, 1]) + (aMatA[2, 4] * aMPC_Lambda[6, 2]) + (aMatA[3, 4] * aMPC_Lambda[6, 3]) + (aMatA[4, 4] * aMPC_Lambda[6, 4]) + (aMatA[5, 4] * aMPC_Lambda[6, 5]) + (aMatA[6, 4] * aMPC_Lambda[6, 6]) + (aMatA[7, 4] * aMPC_Lambda[6, 7]) + (aMatA[8, 4] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[5, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[6, 1]) + (aMatA[2, 5] * aMPC_Lambda[6, 2]) + (aMatA[3, 5] * aMPC_Lambda[6, 3]) + (aMatA[4, 5] * aMPC_Lambda[6, 4]) + (aMatA[5, 5] * aMPC_Lambda[6, 5]) + (aMatA[6, 5] * aMPC_Lambda[6, 6]) + (aMatA[7, 5] * aMPC_Lambda[6, 7]) + (aMatA[8, 5] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[5, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[6, 1]) + (aMatA[2, 6] * aMPC_Lambda[6, 2]) + (aMatA[3, 6] * aMPC_Lambda[6, 3]) + (aMatA[4, 6] * aMPC_Lambda[6, 4]) + (aMatA[5, 6] * aMPC_Lambda[6, 5]) + (aMatA[6, 6] * aMPC_Lambda[6, 6]) + (aMatA[7, 6] * aMPC_Lambda[6, 7]) + (aMatA[8, 6] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[5, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[6, 1]) + (aMatA[2, 7] * aMPC_Lambda[6, 2]) + (aMatA[3, 7] * aMPC_Lambda[6, 3]) + (aMatA[4, 7] * aMPC_Lambda[6, 4]) + (aMatA[5, 7] * aMPC_Lambda[6, 5]) + (aMatA[6, 7] * aMPC_Lambda[6, 6]) + (aMatA[7, 7] * aMPC_Lambda[6, 7]) + (aMatA[8, 7] * aMPC_Lambda[6, 8]));
aMPC_Lambda[5, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[5, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[6, 1]) + (aMatA[2, 8] * aMPC_Lambda[6, 2]) + (aMatA[3, 8] * aMPC_Lambda[6, 3]) + (aMatA[4, 8] * aMPC_Lambda[6, 4]) + (aMatA[5, 8] * aMPC_Lambda[6, 5]) + (aMatA[6, 8] * aMPC_Lambda[6, 6]) + (aMatA[7, 8] * aMPC_Lambda[6, 7]) + (aMatA[8, 8] * aMPC_Lambda[6, 8]));
aMPC_GradU[5, 1] := ((aMatB[1, 1] * aMPC_Lambda[6, 1]) + (aMatB[2, 1] * aMPC_Lambda[6, 2]) + (aMatB[3, 1] * aMPC_Lambda[6, 3]) + (aMatB[4, 1] * aMPC_Lambda[6, 4]) + (aMatB[5, 1] * aMPC_Lambda[6, 5]) + (aMatB[6, 1] * aMPC_Lambda[6, 6]) + (aMatB[7, 1] * aMPC_Lambda[6, 7]) + (aMatB[8, 1] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[5, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[5, 1] - aMPC_PlanU[4, 1]));
aMPC_PlanU[5, 1] := aMPC_PlanU[5, 1] - (rMPC_StepAlpha * aMPC_GradU[5, 1]);
IF aMPC_PlanU[5, 1] < aMPC_Umin[1] THEN aMPC_PlanU[5, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[5, 1] > aMPC_Umax[1] THEN aMPC_PlanU[5, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[5, 2] := ((aMatB[1, 2] * aMPC_Lambda[6, 1]) + (aMatB[2, 2] * aMPC_Lambda[6, 2]) + (aMatB[3, 2] * aMPC_Lambda[6, 3]) + (aMatB[4, 2] * aMPC_Lambda[6, 4]) + (aMatB[5, 2] * aMPC_Lambda[6, 5]) + (aMatB[6, 2] * aMPC_Lambda[6, 6]) + (aMatB[7, 2] * aMPC_Lambda[6, 7]) + (aMatB[8, 2] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[5, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[5, 2] - aMPC_PlanU[4, 2]));
aMPC_PlanU[5, 2] := aMPC_PlanU[5, 2] - (rMPC_StepAlpha * aMPC_GradU[5, 2]);
IF aMPC_PlanU[5, 2] < aMPC_Umin[2] THEN aMPC_PlanU[5, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[5, 2] > aMPC_Umax[2] THEN aMPC_PlanU[5, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[5, 3] := ((aMatB[1, 3] * aMPC_Lambda[6, 1]) + (aMatB[2, 3] * aMPC_Lambda[6, 2]) + (aMatB[3, 3] * aMPC_Lambda[6, 3]) + (aMatB[4, 3] * aMPC_Lambda[6, 4]) + (aMatB[5, 3] * aMPC_Lambda[6, 5]) + (aMatB[6, 3] * aMPC_Lambda[6, 6]) + (aMatB[7, 3] * aMPC_Lambda[6, 7]) + (aMatB[8, 3] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[5, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[5, 3] - aMPC_PlanU[4, 3]));
aMPC_PlanU[5, 3] := aMPC_PlanU[5, 3] - (rMPC_StepAlpha * aMPC_GradU[5, 3]);
IF aMPC_PlanU[5, 3] < aMPC_Umin[3] THEN aMPC_PlanU[5, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[5, 3] > aMPC_Umax[3] THEN aMPC_PlanU[5, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[5, 4] := ((aMatB[1, 4] * aMPC_Lambda[6, 1]) + (aMatB[2, 4] * aMPC_Lambda[6, 2]) + (aMatB[3, 4] * aMPC_Lambda[6, 3]) + (aMatB[4, 4] * aMPC_Lambda[6, 4]) + (aMatB[5, 4] * aMPC_Lambda[6, 5]) + (aMatB[6, 4] * aMPC_Lambda[6, 6]) + (aMatB[7, 4] * aMPC_Lambda[6, 7]) + (aMatB[8, 4] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[5, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[5, 4] - aMPC_PlanU[4, 4]));
aMPC_PlanU[5, 4] := aMPC_PlanU[5, 4] - (rMPC_StepAlpha * aMPC_GradU[5, 4]);
IF aMPC_PlanU[5, 4] < aMPC_Umin[4] THEN aMPC_PlanU[5, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[5, 4] > aMPC_Umax[4] THEN aMPC_PlanU[5, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[5, 5] := ((aMatB[1, 5] * aMPC_Lambda[6, 1]) + (aMatB[2, 5] * aMPC_Lambda[6, 2]) + (aMatB[3, 5] * aMPC_Lambda[6, 3]) + (aMatB[4, 5] * aMPC_Lambda[6, 4]) + (aMatB[5, 5] * aMPC_Lambda[6, 5]) + (aMatB[6, 5] * aMPC_Lambda[6, 6]) + (aMatB[7, 5] * aMPC_Lambda[6, 7]) + (aMatB[8, 5] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[5, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[5, 5] - aMPC_PlanU[4, 5]));
aMPC_PlanU[5, 5] := aMPC_PlanU[5, 5] - (rMPC_StepAlpha * aMPC_GradU[5, 5]);
IF aMPC_PlanU[5, 5] < aMPC_Umin[5] THEN aMPC_PlanU[5, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[5, 5] > aMPC_Umax[5] THEN aMPC_PlanU[5, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[5, 6] := ((aMatB[1, 6] * aMPC_Lambda[6, 1]) + (aMatB[2, 6] * aMPC_Lambda[6, 2]) + (aMatB[3, 6] * aMPC_Lambda[6, 3]) + (aMatB[4, 6] * aMPC_Lambda[6, 4]) + (aMatB[5, 6] * aMPC_Lambda[6, 5]) + (aMatB[6, 6] * aMPC_Lambda[6, 6]) + (aMatB[7, 6] * aMPC_Lambda[6, 7]) + (aMatB[8, 6] * aMPC_Lambda[6, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[5, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[5, 6] - aMPC_PlanU[4, 6]));
aMPC_PlanU[5, 6] := aMPC_PlanU[5, 6] - (rMPC_StepAlpha * aMPC_GradU[5, 6]);
IF aMPC_PlanU[5, 6] < aMPC_Umin[6] THEN aMPC_PlanU[5, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[5, 6] > aMPC_Umax[6] THEN aMPC_PlanU[5, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[4] & Control Gradient dJ/du[4] *)
aMPC_Lambda[4, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[4, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[5, 1]) + (aMatA[2, 1] * aMPC_Lambda[5, 2]) + (aMatA[3, 1] * aMPC_Lambda[5, 3]) + (aMatA[4, 1] * aMPC_Lambda[5, 4]) + (aMatA[5, 1] * aMPC_Lambda[5, 5]) + (aMatA[6, 1] * aMPC_Lambda[5, 6]) + (aMatA[7, 1] * aMPC_Lambda[5, 7]) + (aMatA[8, 1] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[4, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[5, 1]) + (aMatA[2, 2] * aMPC_Lambda[5, 2]) + (aMatA[3, 2] * aMPC_Lambda[5, 3]) + (aMatA[4, 2] * aMPC_Lambda[5, 4]) + (aMatA[5, 2] * aMPC_Lambda[5, 5]) + (aMatA[6, 2] * aMPC_Lambda[5, 6]) + (aMatA[7, 2] * aMPC_Lambda[5, 7]) + (aMatA[8, 2] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[4, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[5, 1]) + (aMatA[2, 3] * aMPC_Lambda[5, 2]) + (aMatA[3, 3] * aMPC_Lambda[5, 3]) + (aMatA[4, 3] * aMPC_Lambda[5, 4]) + (aMatA[5, 3] * aMPC_Lambda[5, 5]) + (aMatA[6, 3] * aMPC_Lambda[5, 6]) + (aMatA[7, 3] * aMPC_Lambda[5, 7]) + (aMatA[8, 3] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[4, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[5, 1]) + (aMatA[2, 4] * aMPC_Lambda[5, 2]) + (aMatA[3, 4] * aMPC_Lambda[5, 3]) + (aMatA[4, 4] * aMPC_Lambda[5, 4]) + (aMatA[5, 4] * aMPC_Lambda[5, 5]) + (aMatA[6, 4] * aMPC_Lambda[5, 6]) + (aMatA[7, 4] * aMPC_Lambda[5, 7]) + (aMatA[8, 4] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[4, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[5, 1]) + (aMatA[2, 5] * aMPC_Lambda[5, 2]) + (aMatA[3, 5] * aMPC_Lambda[5, 3]) + (aMatA[4, 5] * aMPC_Lambda[5, 4]) + (aMatA[5, 5] * aMPC_Lambda[5, 5]) + (aMatA[6, 5] * aMPC_Lambda[5, 6]) + (aMatA[7, 5] * aMPC_Lambda[5, 7]) + (aMatA[8, 5] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[4, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[5, 1]) + (aMatA[2, 6] * aMPC_Lambda[5, 2]) + (aMatA[3, 6] * aMPC_Lambda[5, 3]) + (aMatA[4, 6] * aMPC_Lambda[5, 4]) + (aMatA[5, 6] * aMPC_Lambda[5, 5]) + (aMatA[6, 6] * aMPC_Lambda[5, 6]) + (aMatA[7, 6] * aMPC_Lambda[5, 7]) + (aMatA[8, 6] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[4, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[5, 1]) + (aMatA[2, 7] * aMPC_Lambda[5, 2]) + (aMatA[3, 7] * aMPC_Lambda[5, 3]) + (aMatA[4, 7] * aMPC_Lambda[5, 4]) + (aMatA[5, 7] * aMPC_Lambda[5, 5]) + (aMatA[6, 7] * aMPC_Lambda[5, 6]) + (aMatA[7, 7] * aMPC_Lambda[5, 7]) + (aMatA[8, 7] * aMPC_Lambda[5, 8]));
aMPC_Lambda[4, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[4, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[5, 1]) + (aMatA[2, 8] * aMPC_Lambda[5, 2]) + (aMatA[3, 8] * aMPC_Lambda[5, 3]) + (aMatA[4, 8] * aMPC_Lambda[5, 4]) + (aMatA[5, 8] * aMPC_Lambda[5, 5]) + (aMatA[6, 8] * aMPC_Lambda[5, 6]) + (aMatA[7, 8] * aMPC_Lambda[5, 7]) + (aMatA[8, 8] * aMPC_Lambda[5, 8]));
aMPC_GradU[4, 1] := ((aMatB[1, 1] * aMPC_Lambda[5, 1]) + (aMatB[2, 1] * aMPC_Lambda[5, 2]) + (aMatB[3, 1] * aMPC_Lambda[5, 3]) + (aMatB[4, 1] * aMPC_Lambda[5, 4]) + (aMatB[5, 1] * aMPC_Lambda[5, 5]) + (aMatB[6, 1] * aMPC_Lambda[5, 6]) + (aMatB[7, 1] * aMPC_Lambda[5, 7]) + (aMatB[8, 1] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[4, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[4, 1] - aMPC_PlanU[3, 1]));
aMPC_PlanU[4, 1] := aMPC_PlanU[4, 1] - (rMPC_StepAlpha * aMPC_GradU[4, 1]);
IF aMPC_PlanU[4, 1] < aMPC_Umin[1] THEN aMPC_PlanU[4, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[4, 1] > aMPC_Umax[1] THEN aMPC_PlanU[4, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[4, 2] := ((aMatB[1, 2] * aMPC_Lambda[5, 1]) + (aMatB[2, 2] * aMPC_Lambda[5, 2]) + (aMatB[3, 2] * aMPC_Lambda[5, 3]) + (aMatB[4, 2] * aMPC_Lambda[5, 4]) + (aMatB[5, 2] * aMPC_Lambda[5, 5]) + (aMatB[6, 2] * aMPC_Lambda[5, 6]) + (aMatB[7, 2] * aMPC_Lambda[5, 7]) + (aMatB[8, 2] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[4, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[4, 2] - aMPC_PlanU[3, 2]));
aMPC_PlanU[4, 2] := aMPC_PlanU[4, 2] - (rMPC_StepAlpha * aMPC_GradU[4, 2]);
IF aMPC_PlanU[4, 2] < aMPC_Umin[2] THEN aMPC_PlanU[4, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[4, 2] > aMPC_Umax[2] THEN aMPC_PlanU[4, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[4, 3] := ((aMatB[1, 3] * aMPC_Lambda[5, 1]) + (aMatB[2, 3] * aMPC_Lambda[5, 2]) + (aMatB[3, 3] * aMPC_Lambda[5, 3]) + (aMatB[4, 3] * aMPC_Lambda[5, 4]) + (aMatB[5, 3] * aMPC_Lambda[5, 5]) + (aMatB[6, 3] * aMPC_Lambda[5, 6]) + (aMatB[7, 3] * aMPC_Lambda[5, 7]) + (aMatB[8, 3] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[4, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[4, 3] - aMPC_PlanU[3, 3]));
aMPC_PlanU[4, 3] := aMPC_PlanU[4, 3] - (rMPC_StepAlpha * aMPC_GradU[4, 3]);
IF aMPC_PlanU[4, 3] < aMPC_Umin[3] THEN aMPC_PlanU[4, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[4, 3] > aMPC_Umax[3] THEN aMPC_PlanU[4, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[4, 4] := ((aMatB[1, 4] * aMPC_Lambda[5, 1]) + (aMatB[2, 4] * aMPC_Lambda[5, 2]) + (aMatB[3, 4] * aMPC_Lambda[5, 3]) + (aMatB[4, 4] * aMPC_Lambda[5, 4]) + (aMatB[5, 4] * aMPC_Lambda[5, 5]) + (aMatB[6, 4] * aMPC_Lambda[5, 6]) + (aMatB[7, 4] * aMPC_Lambda[5, 7]) + (aMatB[8, 4] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[4, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[4, 4] - aMPC_PlanU[3, 4]));
aMPC_PlanU[4, 4] := aMPC_PlanU[4, 4] - (rMPC_StepAlpha * aMPC_GradU[4, 4]);
IF aMPC_PlanU[4, 4] < aMPC_Umin[4] THEN aMPC_PlanU[4, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[4, 4] > aMPC_Umax[4] THEN aMPC_PlanU[4, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[4, 5] := ((aMatB[1, 5] * aMPC_Lambda[5, 1]) + (aMatB[2, 5] * aMPC_Lambda[5, 2]) + (aMatB[3, 5] * aMPC_Lambda[5, 3]) + (aMatB[4, 5] * aMPC_Lambda[5, 4]) + (aMatB[5, 5] * aMPC_Lambda[5, 5]) + (aMatB[6, 5] * aMPC_Lambda[5, 6]) + (aMatB[7, 5] * aMPC_Lambda[5, 7]) + (aMatB[8, 5] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[4, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[4, 5] - aMPC_PlanU[3, 5]));
aMPC_PlanU[4, 5] := aMPC_PlanU[4, 5] - (rMPC_StepAlpha * aMPC_GradU[4, 5]);
IF aMPC_PlanU[4, 5] < aMPC_Umin[5] THEN aMPC_PlanU[4, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[4, 5] > aMPC_Umax[5] THEN aMPC_PlanU[4, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[4, 6] := ((aMatB[1, 6] * aMPC_Lambda[5, 1]) + (aMatB[2, 6] * aMPC_Lambda[5, 2]) + (aMatB[3, 6] * aMPC_Lambda[5, 3]) + (aMatB[4, 6] * aMPC_Lambda[5, 4]) + (aMatB[5, 6] * aMPC_Lambda[5, 5]) + (aMatB[6, 6] * aMPC_Lambda[5, 6]) + (aMatB[7, 6] * aMPC_Lambda[5, 7]) + (aMatB[8, 6] * aMPC_Lambda[5, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[4, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[4, 6] - aMPC_PlanU[3, 6]));
aMPC_PlanU[4, 6] := aMPC_PlanU[4, 6] - (rMPC_StepAlpha * aMPC_GradU[4, 6]);
IF aMPC_PlanU[4, 6] < aMPC_Umin[6] THEN aMPC_PlanU[4, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[4, 6] > aMPC_Umax[6] THEN aMPC_PlanU[4, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[3] & Control Gradient dJ/du[3] *)
aMPC_Lambda[3, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[3, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[4, 1]) + (aMatA[2, 1] * aMPC_Lambda[4, 2]) + (aMatA[3, 1] * aMPC_Lambda[4, 3]) + (aMatA[4, 1] * aMPC_Lambda[4, 4]) + (aMatA[5, 1] * aMPC_Lambda[4, 5]) + (aMatA[6, 1] * aMPC_Lambda[4, 6]) + (aMatA[7, 1] * aMPC_Lambda[4, 7]) + (aMatA[8, 1] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[3, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[4, 1]) + (aMatA[2, 2] * aMPC_Lambda[4, 2]) + (aMatA[3, 2] * aMPC_Lambda[4, 3]) + (aMatA[4, 2] * aMPC_Lambda[4, 4]) + (aMatA[5, 2] * aMPC_Lambda[4, 5]) + (aMatA[6, 2] * aMPC_Lambda[4, 6]) + (aMatA[7, 2] * aMPC_Lambda[4, 7]) + (aMatA[8, 2] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[3, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[4, 1]) + (aMatA[2, 3] * aMPC_Lambda[4, 2]) + (aMatA[3, 3] * aMPC_Lambda[4, 3]) + (aMatA[4, 3] * aMPC_Lambda[4, 4]) + (aMatA[5, 3] * aMPC_Lambda[4, 5]) + (aMatA[6, 3] * aMPC_Lambda[4, 6]) + (aMatA[7, 3] * aMPC_Lambda[4, 7]) + (aMatA[8, 3] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[3, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[4, 1]) + (aMatA[2, 4] * aMPC_Lambda[4, 2]) + (aMatA[3, 4] * aMPC_Lambda[4, 3]) + (aMatA[4, 4] * aMPC_Lambda[4, 4]) + (aMatA[5, 4] * aMPC_Lambda[4, 5]) + (aMatA[6, 4] * aMPC_Lambda[4, 6]) + (aMatA[7, 4] * aMPC_Lambda[4, 7]) + (aMatA[8, 4] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[3, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[4, 1]) + (aMatA[2, 5] * aMPC_Lambda[4, 2]) + (aMatA[3, 5] * aMPC_Lambda[4, 3]) + (aMatA[4, 5] * aMPC_Lambda[4, 4]) + (aMatA[5, 5] * aMPC_Lambda[4, 5]) + (aMatA[6, 5] * aMPC_Lambda[4, 6]) + (aMatA[7, 5] * aMPC_Lambda[4, 7]) + (aMatA[8, 5] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[3, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[4, 1]) + (aMatA[2, 6] * aMPC_Lambda[4, 2]) + (aMatA[3, 6] * aMPC_Lambda[4, 3]) + (aMatA[4, 6] * aMPC_Lambda[4, 4]) + (aMatA[5, 6] * aMPC_Lambda[4, 5]) + (aMatA[6, 6] * aMPC_Lambda[4, 6]) + (aMatA[7, 6] * aMPC_Lambda[4, 7]) + (aMatA[8, 6] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[3, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[4, 1]) + (aMatA[2, 7] * aMPC_Lambda[4, 2]) + (aMatA[3, 7] * aMPC_Lambda[4, 3]) + (aMatA[4, 7] * aMPC_Lambda[4, 4]) + (aMatA[5, 7] * aMPC_Lambda[4, 5]) + (aMatA[6, 7] * aMPC_Lambda[4, 6]) + (aMatA[7, 7] * aMPC_Lambda[4, 7]) + (aMatA[8, 7] * aMPC_Lambda[4, 8]));
aMPC_Lambda[3, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[3, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[4, 1]) + (aMatA[2, 8] * aMPC_Lambda[4, 2]) + (aMatA[3, 8] * aMPC_Lambda[4, 3]) + (aMatA[4, 8] * aMPC_Lambda[4, 4]) + (aMatA[5, 8] * aMPC_Lambda[4, 5]) + (aMatA[6, 8] * aMPC_Lambda[4, 6]) + (aMatA[7, 8] * aMPC_Lambda[4, 7]) + (aMatA[8, 8] * aMPC_Lambda[4, 8]));
aMPC_GradU[3, 1] := ((aMatB[1, 1] * aMPC_Lambda[4, 1]) + (aMatB[2, 1] * aMPC_Lambda[4, 2]) + (aMatB[3, 1] * aMPC_Lambda[4, 3]) + (aMatB[4, 1] * aMPC_Lambda[4, 4]) + (aMatB[5, 1] * aMPC_Lambda[4, 5]) + (aMatB[6, 1] * aMPC_Lambda[4, 6]) + (aMatB[7, 1] * aMPC_Lambda[4, 7]) + (aMatB[8, 1] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[3, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[3, 1] - aMPC_PlanU[2, 1]));
aMPC_PlanU[3, 1] := aMPC_PlanU[3, 1] - (rMPC_StepAlpha * aMPC_GradU[3, 1]);
IF aMPC_PlanU[3, 1] < aMPC_Umin[1] THEN aMPC_PlanU[3, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[3, 1] > aMPC_Umax[1] THEN aMPC_PlanU[3, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[3, 2] := ((aMatB[1, 2] * aMPC_Lambda[4, 1]) + (aMatB[2, 2] * aMPC_Lambda[4, 2]) + (aMatB[3, 2] * aMPC_Lambda[4, 3]) + (aMatB[4, 2] * aMPC_Lambda[4, 4]) + (aMatB[5, 2] * aMPC_Lambda[4, 5]) + (aMatB[6, 2] * aMPC_Lambda[4, 6]) + (aMatB[7, 2] * aMPC_Lambda[4, 7]) + (aMatB[8, 2] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[3, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[3, 2] - aMPC_PlanU[2, 2]));
aMPC_PlanU[3, 2] := aMPC_PlanU[3, 2] - (rMPC_StepAlpha * aMPC_GradU[3, 2]);
IF aMPC_PlanU[3, 2] < aMPC_Umin[2] THEN aMPC_PlanU[3, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[3, 2] > aMPC_Umax[2] THEN aMPC_PlanU[3, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[3, 3] := ((aMatB[1, 3] * aMPC_Lambda[4, 1]) + (aMatB[2, 3] * aMPC_Lambda[4, 2]) + (aMatB[3, 3] * aMPC_Lambda[4, 3]) + (aMatB[4, 3] * aMPC_Lambda[4, 4]) + (aMatB[5, 3] * aMPC_Lambda[4, 5]) + (aMatB[6, 3] * aMPC_Lambda[4, 6]) + (aMatB[7, 3] * aMPC_Lambda[4, 7]) + (aMatB[8, 3] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[3, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[3, 3] - aMPC_PlanU[2, 3]));
aMPC_PlanU[3, 3] := aMPC_PlanU[3, 3] - (rMPC_StepAlpha * aMPC_GradU[3, 3]);
IF aMPC_PlanU[3, 3] < aMPC_Umin[3] THEN aMPC_PlanU[3, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[3, 3] > aMPC_Umax[3] THEN aMPC_PlanU[3, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[3, 4] := ((aMatB[1, 4] * aMPC_Lambda[4, 1]) + (aMatB[2, 4] * aMPC_Lambda[4, 2]) + (aMatB[3, 4] * aMPC_Lambda[4, 3]) + (aMatB[4, 4] * aMPC_Lambda[4, 4]) + (aMatB[5, 4] * aMPC_Lambda[4, 5]) + (aMatB[6, 4] * aMPC_Lambda[4, 6]) + (aMatB[7, 4] * aMPC_Lambda[4, 7]) + (aMatB[8, 4] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[3, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[3, 4] - aMPC_PlanU[2, 4]));
aMPC_PlanU[3, 4] := aMPC_PlanU[3, 4] - (rMPC_StepAlpha * aMPC_GradU[3, 4]);
IF aMPC_PlanU[3, 4] < aMPC_Umin[4] THEN aMPC_PlanU[3, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[3, 4] > aMPC_Umax[4] THEN aMPC_PlanU[3, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[3, 5] := ((aMatB[1, 5] * aMPC_Lambda[4, 1]) + (aMatB[2, 5] * aMPC_Lambda[4, 2]) + (aMatB[3, 5] * aMPC_Lambda[4, 3]) + (aMatB[4, 5] * aMPC_Lambda[4, 4]) + (aMatB[5, 5] * aMPC_Lambda[4, 5]) + (aMatB[6, 5] * aMPC_Lambda[4, 6]) + (aMatB[7, 5] * aMPC_Lambda[4, 7]) + (aMatB[8, 5] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[3, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[3, 5] - aMPC_PlanU[2, 5]));
aMPC_PlanU[3, 5] := aMPC_PlanU[3, 5] - (rMPC_StepAlpha * aMPC_GradU[3, 5]);
IF aMPC_PlanU[3, 5] < aMPC_Umin[5] THEN aMPC_PlanU[3, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[3, 5] > aMPC_Umax[5] THEN aMPC_PlanU[3, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[3, 6] := ((aMatB[1, 6] * aMPC_Lambda[4, 1]) + (aMatB[2, 6] * aMPC_Lambda[4, 2]) + (aMatB[3, 6] * aMPC_Lambda[4, 3]) + (aMatB[4, 6] * aMPC_Lambda[4, 4]) + (aMatB[5, 6] * aMPC_Lambda[4, 5]) + (aMatB[6, 6] * aMPC_Lambda[4, 6]) + (aMatB[7, 6] * aMPC_Lambda[4, 7]) + (aMatB[8, 6] * aMPC_Lambda[4, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[3, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[3, 6] - aMPC_PlanU[2, 6]));
aMPC_PlanU[3, 6] := aMPC_PlanU[3, 6] - (rMPC_StepAlpha * aMPC_GradU[3, 6]);
IF aMPC_PlanU[3, 6] < aMPC_Umin[6] THEN aMPC_PlanU[3, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[3, 6] > aMPC_Umax[6] THEN aMPC_PlanU[3, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[2] & Control Gradient dJ/du[2] *)
aMPC_Lambda[2, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[2, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[3, 1]) + (aMatA[2, 1] * aMPC_Lambda[3, 2]) + (aMatA[3, 1] * aMPC_Lambda[3, 3]) + (aMatA[4, 1] * aMPC_Lambda[3, 4]) + (aMatA[5, 1] * aMPC_Lambda[3, 5]) + (aMatA[6, 1] * aMPC_Lambda[3, 6]) + (aMatA[7, 1] * aMPC_Lambda[3, 7]) + (aMatA[8, 1] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[2, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[3, 1]) + (aMatA[2, 2] * aMPC_Lambda[3, 2]) + (aMatA[3, 2] * aMPC_Lambda[3, 3]) + (aMatA[4, 2] * aMPC_Lambda[3, 4]) + (aMatA[5, 2] * aMPC_Lambda[3, 5]) + (aMatA[6, 2] * aMPC_Lambda[3, 6]) + (aMatA[7, 2] * aMPC_Lambda[3, 7]) + (aMatA[8, 2] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[2, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[3, 1]) + (aMatA[2, 3] * aMPC_Lambda[3, 2]) + (aMatA[3, 3] * aMPC_Lambda[3, 3]) + (aMatA[4, 3] * aMPC_Lambda[3, 4]) + (aMatA[5, 3] * aMPC_Lambda[3, 5]) + (aMatA[6, 3] * aMPC_Lambda[3, 6]) + (aMatA[7, 3] * aMPC_Lambda[3, 7]) + (aMatA[8, 3] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[2, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[3, 1]) + (aMatA[2, 4] * aMPC_Lambda[3, 2]) + (aMatA[3, 4] * aMPC_Lambda[3, 3]) + (aMatA[4, 4] * aMPC_Lambda[3, 4]) + (aMatA[5, 4] * aMPC_Lambda[3, 5]) + (aMatA[6, 4] * aMPC_Lambda[3, 6]) + (aMatA[7, 4] * aMPC_Lambda[3, 7]) + (aMatA[8, 4] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[2, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[3, 1]) + (aMatA[2, 5] * aMPC_Lambda[3, 2]) + (aMatA[3, 5] * aMPC_Lambda[3, 3]) + (aMatA[4, 5] * aMPC_Lambda[3, 4]) + (aMatA[5, 5] * aMPC_Lambda[3, 5]) + (aMatA[6, 5] * aMPC_Lambda[3, 6]) + (aMatA[7, 5] * aMPC_Lambda[3, 7]) + (aMatA[8, 5] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[2, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[3, 1]) + (aMatA[2, 6] * aMPC_Lambda[3, 2]) + (aMatA[3, 6] * aMPC_Lambda[3, 3]) + (aMatA[4, 6] * aMPC_Lambda[3, 4]) + (aMatA[5, 6] * aMPC_Lambda[3, 5]) + (aMatA[6, 6] * aMPC_Lambda[3, 6]) + (aMatA[7, 6] * aMPC_Lambda[3, 7]) + (aMatA[8, 6] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[2, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[3, 1]) + (aMatA[2, 7] * aMPC_Lambda[3, 2]) + (aMatA[3, 7] * aMPC_Lambda[3, 3]) + (aMatA[4, 7] * aMPC_Lambda[3, 4]) + (aMatA[5, 7] * aMPC_Lambda[3, 5]) + (aMatA[6, 7] * aMPC_Lambda[3, 6]) + (aMatA[7, 7] * aMPC_Lambda[3, 7]) + (aMatA[8, 7] * aMPC_Lambda[3, 8]));
aMPC_Lambda[2, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[2, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[3, 1]) + (aMatA[2, 8] * aMPC_Lambda[3, 2]) + (aMatA[3, 8] * aMPC_Lambda[3, 3]) + (aMatA[4, 8] * aMPC_Lambda[3, 4]) + (aMatA[5, 8] * aMPC_Lambda[3, 5]) + (aMatA[6, 8] * aMPC_Lambda[3, 6]) + (aMatA[7, 8] * aMPC_Lambda[3, 7]) + (aMatA[8, 8] * aMPC_Lambda[3, 8]));
aMPC_GradU[2, 1] := ((aMatB[1, 1] * aMPC_Lambda[3, 1]) + (aMatB[2, 1] * aMPC_Lambda[3, 2]) + (aMatB[3, 1] * aMPC_Lambda[3, 3]) + (aMatB[4, 1] * aMPC_Lambda[3, 4]) + (aMatB[5, 1] * aMPC_Lambda[3, 5]) + (aMatB[6, 1] * aMPC_Lambda[3, 6]) + (aMatB[7, 1] * aMPC_Lambda[3, 7]) + (aMatB[8, 1] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[2, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[2, 1] - aMPC_PlanU[1, 1]));
aMPC_PlanU[2, 1] := aMPC_PlanU[2, 1] - (rMPC_StepAlpha * aMPC_GradU[2, 1]);
IF aMPC_PlanU[2, 1] < aMPC_Umin[1] THEN aMPC_PlanU[2, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[2, 1] > aMPC_Umax[1] THEN aMPC_PlanU[2, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[2, 2] := ((aMatB[1, 2] * aMPC_Lambda[3, 1]) + (aMatB[2, 2] * aMPC_Lambda[3, 2]) + (aMatB[3, 2] * aMPC_Lambda[3, 3]) + (aMatB[4, 2] * aMPC_Lambda[3, 4]) + (aMatB[5, 2] * aMPC_Lambda[3, 5]) + (aMatB[6, 2] * aMPC_Lambda[3, 6]) + (aMatB[7, 2] * aMPC_Lambda[3, 7]) + (aMatB[8, 2] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[2, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[2, 2] - aMPC_PlanU[1, 2]));
aMPC_PlanU[2, 2] := aMPC_PlanU[2, 2] - (rMPC_StepAlpha * aMPC_GradU[2, 2]);
IF aMPC_PlanU[2, 2] < aMPC_Umin[2] THEN aMPC_PlanU[2, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[2, 2] > aMPC_Umax[2] THEN aMPC_PlanU[2, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[2, 3] := ((aMatB[1, 3] * aMPC_Lambda[3, 1]) + (aMatB[2, 3] * aMPC_Lambda[3, 2]) + (aMatB[3, 3] * aMPC_Lambda[3, 3]) + (aMatB[4, 3] * aMPC_Lambda[3, 4]) + (aMatB[5, 3] * aMPC_Lambda[3, 5]) + (aMatB[6, 3] * aMPC_Lambda[3, 6]) + (aMatB[7, 3] * aMPC_Lambda[3, 7]) + (aMatB[8, 3] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[2, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[2, 3] - aMPC_PlanU[1, 3]));
aMPC_PlanU[2, 3] := aMPC_PlanU[2, 3] - (rMPC_StepAlpha * aMPC_GradU[2, 3]);
IF aMPC_PlanU[2, 3] < aMPC_Umin[3] THEN aMPC_PlanU[2, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[2, 3] > aMPC_Umax[3] THEN aMPC_PlanU[2, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[2, 4] := ((aMatB[1, 4] * aMPC_Lambda[3, 1]) + (aMatB[2, 4] * aMPC_Lambda[3, 2]) + (aMatB[3, 4] * aMPC_Lambda[3, 3]) + (aMatB[4, 4] * aMPC_Lambda[3, 4]) + (aMatB[5, 4] * aMPC_Lambda[3, 5]) + (aMatB[6, 4] * aMPC_Lambda[3, 6]) + (aMatB[7, 4] * aMPC_Lambda[3, 7]) + (aMatB[8, 4] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[2, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[2, 4] - aMPC_PlanU[1, 4]));
aMPC_PlanU[2, 4] := aMPC_PlanU[2, 4] - (rMPC_StepAlpha * aMPC_GradU[2, 4]);
IF aMPC_PlanU[2, 4] < aMPC_Umin[4] THEN aMPC_PlanU[2, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[2, 4] > aMPC_Umax[4] THEN aMPC_PlanU[2, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[2, 5] := ((aMatB[1, 5] * aMPC_Lambda[3, 1]) + (aMatB[2, 5] * aMPC_Lambda[3, 2]) + (aMatB[3, 5] * aMPC_Lambda[3, 3]) + (aMatB[4, 5] * aMPC_Lambda[3, 4]) + (aMatB[5, 5] * aMPC_Lambda[3, 5]) + (aMatB[6, 5] * aMPC_Lambda[3, 6]) + (aMatB[7, 5] * aMPC_Lambda[3, 7]) + (aMatB[8, 5] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[2, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[2, 5] - aMPC_PlanU[1, 5]));
aMPC_PlanU[2, 5] := aMPC_PlanU[2, 5] - (rMPC_StepAlpha * aMPC_GradU[2, 5]);
IF aMPC_PlanU[2, 5] < aMPC_Umin[5] THEN aMPC_PlanU[2, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[2, 5] > aMPC_Umax[5] THEN aMPC_PlanU[2, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[2, 6] := ((aMatB[1, 6] * aMPC_Lambda[3, 1]) + (aMatB[2, 6] * aMPC_Lambda[3, 2]) + (aMatB[3, 6] * aMPC_Lambda[3, 3]) + (aMatB[4, 6] * aMPC_Lambda[3, 4]) + (aMatB[5, 6] * aMPC_Lambda[3, 5]) + (aMatB[6, 6] * aMPC_Lambda[3, 6]) + (aMatB[7, 6] * aMPC_Lambda[3, 7]) + (aMatB[8, 6] * aMPC_Lambda[3, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[2, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[2, 6] - aMPC_PlanU[1, 6]));
aMPC_PlanU[2, 6] := aMPC_PlanU[2, 6] - (rMPC_StepAlpha * aMPC_GradU[2, 6]);
IF aMPC_PlanU[2, 6] < aMPC_Umin[6] THEN aMPC_PlanU[2, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[2, 6] > aMPC_Umax[6] THEN aMPC_PlanU[2, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[1] & Control Gradient dJ/du[1] *)
aMPC_Lambda[1, 1] := (2.0 * aMPC_Q[1] * (aMPC_PredX[1, 1] - aMPC_Xref[1])) + ((aMatA[1, 1] * aMPC_Lambda[2, 1]) + (aMatA[2, 1] * aMPC_Lambda[2, 2]) + (aMatA[3, 1] * aMPC_Lambda[2, 3]) + (aMatA[4, 1] * aMPC_Lambda[2, 4]) + (aMatA[5, 1] * aMPC_Lambda[2, 5]) + (aMatA[6, 1] * aMPC_Lambda[2, 6]) + (aMatA[7, 1] * aMPC_Lambda[2, 7]) + (aMatA[8, 1] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 2] := (2.0 * aMPC_Q[2] * (aMPC_PredX[1, 2] - aMPC_Xref[2])) + ((aMatA[1, 2] * aMPC_Lambda[2, 1]) + (aMatA[2, 2] * aMPC_Lambda[2, 2]) + (aMatA[3, 2] * aMPC_Lambda[2, 3]) + (aMatA[4, 2] * aMPC_Lambda[2, 4]) + (aMatA[5, 2] * aMPC_Lambda[2, 5]) + (aMatA[6, 2] * aMPC_Lambda[2, 6]) + (aMatA[7, 2] * aMPC_Lambda[2, 7]) + (aMatA[8, 2] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 3] := (2.0 * aMPC_Q[3] * (aMPC_PredX[1, 3] - aMPC_Xref[3])) + ((aMatA[1, 3] * aMPC_Lambda[2, 1]) + (aMatA[2, 3] * aMPC_Lambda[2, 2]) + (aMatA[3, 3] * aMPC_Lambda[2, 3]) + (aMatA[4, 3] * aMPC_Lambda[2, 4]) + (aMatA[5, 3] * aMPC_Lambda[2, 5]) + (aMatA[6, 3] * aMPC_Lambda[2, 6]) + (aMatA[7, 3] * aMPC_Lambda[2, 7]) + (aMatA[8, 3] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 4] := (2.0 * aMPC_Q[4] * (aMPC_PredX[1, 4] - aMPC_Xref[4])) + ((aMatA[1, 4] * aMPC_Lambda[2, 1]) + (aMatA[2, 4] * aMPC_Lambda[2, 2]) + (aMatA[3, 4] * aMPC_Lambda[2, 3]) + (aMatA[4, 4] * aMPC_Lambda[2, 4]) + (aMatA[5, 4] * aMPC_Lambda[2, 5]) + (aMatA[6, 4] * aMPC_Lambda[2, 6]) + (aMatA[7, 4] * aMPC_Lambda[2, 7]) + (aMatA[8, 4] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 5] := (2.0 * aMPC_Q[5] * (aMPC_PredX[1, 5] - aMPC_Xref[5])) + ((aMatA[1, 5] * aMPC_Lambda[2, 1]) + (aMatA[2, 5] * aMPC_Lambda[2, 2]) + (aMatA[3, 5] * aMPC_Lambda[2, 3]) + (aMatA[4, 5] * aMPC_Lambda[2, 4]) + (aMatA[5, 5] * aMPC_Lambda[2, 5]) + (aMatA[6, 5] * aMPC_Lambda[2, 6]) + (aMatA[7, 5] * aMPC_Lambda[2, 7]) + (aMatA[8, 5] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 6] := (2.0 * aMPC_Q[6] * (aMPC_PredX[1, 6] - aMPC_Xref[6])) + ((aMatA[1, 6] * aMPC_Lambda[2, 1]) + (aMatA[2, 6] * aMPC_Lambda[2, 2]) + (aMatA[3, 6] * aMPC_Lambda[2, 3]) + (aMatA[4, 6] * aMPC_Lambda[2, 4]) + (aMatA[5, 6] * aMPC_Lambda[2, 5]) + (aMatA[6, 6] * aMPC_Lambda[2, 6]) + (aMatA[7, 6] * aMPC_Lambda[2, 7]) + (aMatA[8, 6] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 7] := (2.0 * aMPC_Q[7] * (aMPC_PredX[1, 7] - aMPC_Xref[7])) + ((aMatA[1, 7] * aMPC_Lambda[2, 1]) + (aMatA[2, 7] * aMPC_Lambda[2, 2]) + (aMatA[3, 7] * aMPC_Lambda[2, 3]) + (aMatA[4, 7] * aMPC_Lambda[2, 4]) + (aMatA[5, 7] * aMPC_Lambda[2, 5]) + (aMatA[6, 7] * aMPC_Lambda[2, 6]) + (aMatA[7, 7] * aMPC_Lambda[2, 7]) + (aMatA[8, 7] * aMPC_Lambda[2, 8]));
aMPC_Lambda[1, 8] := (2.0 * aMPC_Q[8] * (aMPC_PredX[1, 8] - aMPC_Xref[8])) + ((aMatA[1, 8] * aMPC_Lambda[2, 1]) + (aMatA[2, 8] * aMPC_Lambda[2, 2]) + (aMatA[3, 8] * aMPC_Lambda[2, 3]) + (aMatA[4, 8] * aMPC_Lambda[2, 4]) + (aMatA[5, 8] * aMPC_Lambda[2, 5]) + (aMatA[6, 8] * aMPC_Lambda[2, 6]) + (aMatA[7, 8] * aMPC_Lambda[2, 7]) + (aMatA[8, 8] * aMPC_Lambda[2, 8]));
aMPC_GradU[1, 1] := ((aMatB[1, 1] * aMPC_Lambda[2, 1]) + (aMatB[2, 1] * aMPC_Lambda[2, 2]) + (aMatB[3, 1] * aMPC_Lambda[2, 3]) + (aMatB[4, 1] * aMPC_Lambda[2, 4]) + (aMatB[5, 1] * aMPC_Lambda[2, 5]) + (aMatB[6, 1] * aMPC_Lambda[2, 6]) + (aMatB[7, 1] * aMPC_Lambda[2, 7]) + (aMatB[8, 1] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[1, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[1, 1] - aMPC_PlanU[0, 1]));
aMPC_PlanU[1, 1] := aMPC_PlanU[1, 1] - (rMPC_StepAlpha * aMPC_GradU[1, 1]);
IF aMPC_PlanU[1, 1] < aMPC_Umin[1] THEN aMPC_PlanU[1, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[1, 1] > aMPC_Umax[1] THEN aMPC_PlanU[1, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[1, 2] := ((aMatB[1, 2] * aMPC_Lambda[2, 1]) + (aMatB[2, 2] * aMPC_Lambda[2, 2]) + (aMatB[3, 2] * aMPC_Lambda[2, 3]) + (aMatB[4, 2] * aMPC_Lambda[2, 4]) + (aMatB[5, 2] * aMPC_Lambda[2, 5]) + (aMatB[6, 2] * aMPC_Lambda[2, 6]) + (aMatB[7, 2] * aMPC_Lambda[2, 7]) + (aMatB[8, 2] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[1, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[1, 2] - aMPC_PlanU[0, 2]));
aMPC_PlanU[1, 2] := aMPC_PlanU[1, 2] - (rMPC_StepAlpha * aMPC_GradU[1, 2]);
IF aMPC_PlanU[1, 2] < aMPC_Umin[2] THEN aMPC_PlanU[1, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[1, 2] > aMPC_Umax[2] THEN aMPC_PlanU[1, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[1, 3] := ((aMatB[1, 3] * aMPC_Lambda[2, 1]) + (aMatB[2, 3] * aMPC_Lambda[2, 2]) + (aMatB[3, 3] * aMPC_Lambda[2, 3]) + (aMatB[4, 3] * aMPC_Lambda[2, 4]) + (aMatB[5, 3] * aMPC_Lambda[2, 5]) + (aMatB[6, 3] * aMPC_Lambda[2, 6]) + (aMatB[7, 3] * aMPC_Lambda[2, 7]) + (aMatB[8, 3] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[1, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[1, 3] - aMPC_PlanU[0, 3]));
aMPC_PlanU[1, 3] := aMPC_PlanU[1, 3] - (rMPC_StepAlpha * aMPC_GradU[1, 3]);
IF aMPC_PlanU[1, 3] < aMPC_Umin[3] THEN aMPC_PlanU[1, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[1, 3] > aMPC_Umax[3] THEN aMPC_PlanU[1, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[1, 4] := ((aMatB[1, 4] * aMPC_Lambda[2, 1]) + (aMatB[2, 4] * aMPC_Lambda[2, 2]) + (aMatB[3, 4] * aMPC_Lambda[2, 3]) + (aMatB[4, 4] * aMPC_Lambda[2, 4]) + (aMatB[5, 4] * aMPC_Lambda[2, 5]) + (aMatB[6, 4] * aMPC_Lambda[2, 6]) + (aMatB[7, 4] * aMPC_Lambda[2, 7]) + (aMatB[8, 4] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[1, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[1, 4] - aMPC_PlanU[0, 4]));
aMPC_PlanU[1, 4] := aMPC_PlanU[1, 4] - (rMPC_StepAlpha * aMPC_GradU[1, 4]);
IF aMPC_PlanU[1, 4] < aMPC_Umin[4] THEN aMPC_PlanU[1, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[1, 4] > aMPC_Umax[4] THEN aMPC_PlanU[1, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[1, 5] := ((aMatB[1, 5] * aMPC_Lambda[2, 1]) + (aMatB[2, 5] * aMPC_Lambda[2, 2]) + (aMatB[3, 5] * aMPC_Lambda[2, 3]) + (aMatB[4, 5] * aMPC_Lambda[2, 4]) + (aMatB[5, 5] * aMPC_Lambda[2, 5]) + (aMatB[6, 5] * aMPC_Lambda[2, 6]) + (aMatB[7, 5] * aMPC_Lambda[2, 7]) + (aMatB[8, 5] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[1, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[1, 5] - aMPC_PlanU[0, 5]));
aMPC_PlanU[1, 5] := aMPC_PlanU[1, 5] - (rMPC_StepAlpha * aMPC_GradU[1, 5]);
IF aMPC_PlanU[1, 5] < aMPC_Umin[5] THEN aMPC_PlanU[1, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[1, 5] > aMPC_Umax[5] THEN aMPC_PlanU[1, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[1, 6] := ((aMatB[1, 6] * aMPC_Lambda[2, 1]) + (aMatB[2, 6] * aMPC_Lambda[2, 2]) + (aMatB[3, 6] * aMPC_Lambda[2, 3]) + (aMatB[4, 6] * aMPC_Lambda[2, 4]) + (aMatB[5, 6] * aMPC_Lambda[2, 5]) + (aMatB[6, 6] * aMPC_Lambda[2, 6]) + (aMatB[7, 6] * aMPC_Lambda[2, 7]) + (aMatB[8, 6] * aMPC_Lambda[2, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[1, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[1, 6] - aMPC_PlanU[0, 6]));
aMPC_PlanU[1, 6] := aMPC_PlanU[1, 6] - (rMPC_StepAlpha * aMPC_GradU[1, 6]);
IF aMPC_PlanU[1, 6] < aMPC_Umin[6] THEN aMPC_PlanU[1, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[1, 6] > aMPC_Umax[6] THEN aMPC_PlanU[1, 6] := aMPC_Umax[6]; END_IF;

(* Sweep 2 Backward Adjoint lambda[0] & Control Gradient dJ/du[0] *)
aMPC_GradU[0, 1] := ((aMatB[1, 1] * aMPC_Lambda[1, 1]) + (aMatB[2, 1] * aMPC_Lambda[1, 2]) + (aMatB[3, 1] * aMPC_Lambda[1, 3]) + (aMatB[4, 1] * aMPC_Lambda[1, 4]) + (aMatB[5, 1] * aMPC_Lambda[1, 5]) + (aMatB[6, 1] * aMPC_Lambda[1, 6]) + (aMatB[7, 1] * aMPC_Lambda[1, 7]) + (aMatB[8, 1] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[1] * (aMPC_PlanU[0, 1] - aMPC_Uref[1])) + (2.0 * aMPC_Rdu[1] * (aMPC_PlanU[0, 1] - aControlU_Prev[1]));
aMPC_PlanU[0, 1] := aMPC_PlanU[0, 1] - (rMPC_StepAlpha * aMPC_GradU[0, 1]);
IF aMPC_PlanU[0, 1] < aMPC_Umin[1] THEN aMPC_PlanU[0, 1] := aMPC_Umin[1]; ELSIF aMPC_PlanU[0, 1] > aMPC_Umax[1] THEN aMPC_PlanU[0, 1] := aMPC_Umax[1]; END_IF;
aMPC_GradU[0, 2] := ((aMatB[1, 2] * aMPC_Lambda[1, 1]) + (aMatB[2, 2] * aMPC_Lambda[1, 2]) + (aMatB[3, 2] * aMPC_Lambda[1, 3]) + (aMatB[4, 2] * aMPC_Lambda[1, 4]) + (aMatB[5, 2] * aMPC_Lambda[1, 5]) + (aMatB[6, 2] * aMPC_Lambda[1, 6]) + (aMatB[7, 2] * aMPC_Lambda[1, 7]) + (aMatB[8, 2] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[2] * (aMPC_PlanU[0, 2] - aMPC_Uref[2])) + (2.0 * aMPC_Rdu[2] * (aMPC_PlanU[0, 2] - aControlU_Prev[2]));
aMPC_PlanU[0, 2] := aMPC_PlanU[0, 2] - (rMPC_StepAlpha * aMPC_GradU[0, 2]);
IF aMPC_PlanU[0, 2] < aMPC_Umin[2] THEN aMPC_PlanU[0, 2] := aMPC_Umin[2]; ELSIF aMPC_PlanU[0, 2] > aMPC_Umax[2] THEN aMPC_PlanU[0, 2] := aMPC_Umax[2]; END_IF;
aMPC_GradU[0, 3] := ((aMatB[1, 3] * aMPC_Lambda[1, 1]) + (aMatB[2, 3] * aMPC_Lambda[1, 2]) + (aMatB[3, 3] * aMPC_Lambda[1, 3]) + (aMatB[4, 3] * aMPC_Lambda[1, 4]) + (aMatB[5, 3] * aMPC_Lambda[1, 5]) + (aMatB[6, 3] * aMPC_Lambda[1, 6]) + (aMatB[7, 3] * aMPC_Lambda[1, 7]) + (aMatB[8, 3] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[3] * (aMPC_PlanU[0, 3] - aMPC_Uref[3])) + (2.0 * aMPC_Rdu[3] * (aMPC_PlanU[0, 3] - aControlU_Prev[3]));
aMPC_PlanU[0, 3] := aMPC_PlanU[0, 3] - (rMPC_StepAlpha * aMPC_GradU[0, 3]);
IF aMPC_PlanU[0, 3] < aMPC_Umin[3] THEN aMPC_PlanU[0, 3] := aMPC_Umin[3]; ELSIF aMPC_PlanU[0, 3] > aMPC_Umax[3] THEN aMPC_PlanU[0, 3] := aMPC_Umax[3]; END_IF;
aMPC_GradU[0, 4] := ((aMatB[1, 4] * aMPC_Lambda[1, 1]) + (aMatB[2, 4] * aMPC_Lambda[1, 2]) + (aMatB[3, 4] * aMPC_Lambda[1, 3]) + (aMatB[4, 4] * aMPC_Lambda[1, 4]) + (aMatB[5, 4] * aMPC_Lambda[1, 5]) + (aMatB[6, 4] * aMPC_Lambda[1, 6]) + (aMatB[7, 4] * aMPC_Lambda[1, 7]) + (aMatB[8, 4] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[4] * (aMPC_PlanU[0, 4] - aMPC_Uref[4])) + (2.0 * aMPC_Rdu[4] * (aMPC_PlanU[0, 4] - aControlU_Prev[4]));
aMPC_PlanU[0, 4] := aMPC_PlanU[0, 4] - (rMPC_StepAlpha * aMPC_GradU[0, 4]);
IF aMPC_PlanU[0, 4] < aMPC_Umin[4] THEN aMPC_PlanU[0, 4] := aMPC_Umin[4]; ELSIF aMPC_PlanU[0, 4] > aMPC_Umax[4] THEN aMPC_PlanU[0, 4] := aMPC_Umax[4]; END_IF;
aMPC_GradU[0, 5] := ((aMatB[1, 5] * aMPC_Lambda[1, 1]) + (aMatB[2, 5] * aMPC_Lambda[1, 2]) + (aMatB[3, 5] * aMPC_Lambda[1, 3]) + (aMatB[4, 5] * aMPC_Lambda[1, 4]) + (aMatB[5, 5] * aMPC_Lambda[1, 5]) + (aMatB[6, 5] * aMPC_Lambda[1, 6]) + (aMatB[7, 5] * aMPC_Lambda[1, 7]) + (aMatB[8, 5] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[5] * (aMPC_PlanU[0, 5] - aMPC_Uref[5])) + (2.0 * aMPC_Rdu[5] * (aMPC_PlanU[0, 5] - aControlU_Prev[5]));
aMPC_PlanU[0, 5] := aMPC_PlanU[0, 5] - (rMPC_StepAlpha * aMPC_GradU[0, 5]);
IF aMPC_PlanU[0, 5] < aMPC_Umin[5] THEN aMPC_PlanU[0, 5] := aMPC_Umin[5]; ELSIF aMPC_PlanU[0, 5] > aMPC_Umax[5] THEN aMPC_PlanU[0, 5] := aMPC_Umax[5]; END_IF;
aMPC_GradU[0, 6] := ((aMatB[1, 6] * aMPC_Lambda[1, 1]) + (aMatB[2, 6] * aMPC_Lambda[1, 2]) + (aMatB[3, 6] * aMPC_Lambda[1, 3]) + (aMatB[4, 6] * aMPC_Lambda[1, 4]) + (aMatB[5, 6] * aMPC_Lambda[1, 5]) + (aMatB[6, 6] * aMPC_Lambda[1, 6]) + (aMatB[7, 6] * aMPC_Lambda[1, 7]) + (aMatB[8, 6] * aMPC_Lambda[1, 8])) + (2.0 * aMPC_R[6] * (aMPC_PlanU[0, 6] - aMPC_Uref[6])) + (2.0 * aMPC_Rdu[6] * (aMPC_PlanU[0, 6] - aControlU_Prev[6]));
aMPC_PlanU[0, 6] := aMPC_PlanU[0, 6] - (rMPC_StepAlpha * aMPC_GradU[0, 6]);
IF aMPC_PlanU[0, 6] < aMPC_Umin[6] THEN aMPC_PlanU[0, 6] := aMPC_Umin[6]; ELSIF aMPC_PlanU[0, 6] > aMPC_Umax[6] THEN aMPC_PlanU[0, 6] := aMPC_Umax[6]; END_IF;

(* --- 3.3 Bumpless Manual Tracking & Actuator Slew-Rate Clamping --- *)
IF xCmdManualMode OR (iPackMLState <> 6) THEN
    IF xCmdManualMode AND (iPackMLState = 4 OR iPackMLState = 11) THEN
        aControlU[1] := rManFeedTorque_Nm;
        aControlU[2] := rManMandrelOverbend_deg;
        aControlU[3] := rManCO2LaserPower_W;
        aControlU[4] := rManFiberLaserPower_W;
        aControlU[5] := rManPressVel_mms;
        aControlU[6] := rManAssistGasValve_pct;
    ELSE
        aControlU[1] := 0.0; aControlU[2] := 30.0; aControlU[3] := 0.0;
        aControlU[4] := 0.0; aControlU[5] := 0.0;  aControlU[6] := 15.0;
    END_IF;
    FOR iLoopJ := 1 TO 6 DO
        IF aControlU[iLoopJ] < aMPC_Umin[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umin[iLoopJ]; END_IF;
        IF aControlU[iLoopJ] > aMPC_Umax[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umax[iLoopJ]; END_IF;
        aMPC_PlanU[0, iLoopJ] := aControlU[iLoopJ];
    END_FOR;
ELSE
    (* Active Execute Receding-Horizon First-Move Extraction + Slew Clamping *)
    FOR iLoopJ := 1 TO 6 DO
        rTmpDiff := aMPC_PlanU[0, iLoopJ] - aControlU_Prev[iLoopJ];
        IF rTmpDiff > aMPC_dUmax[iLoopJ] THEN
            aControlU[iLoopJ] := aControlU_Prev[iLoopJ] + aMPC_dUmax[iLoopJ];
        ELSIF rTmpDiff < -aMPC_dUmax[iLoopJ] THEN
            aControlU[iLoopJ] := aControlU_Prev[iLoopJ] - aMPC_dUmax[iLoopJ];
        ELSE
            aControlU[iLoopJ] := aMPC_PlanU[0, iLoopJ];
        END_IF;
        IF aControlU[iLoopJ] < aMPC_Umin[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umin[iLoopJ]; END_IF;
        IF aControlU[iLoopJ] > aMPC_Umax[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umax[iLoopJ]; END_IF;
    END_FOR;
END_IF;

FOR iLoopJ := 1 TO 6 DO
    aControlU_Prev[iLoopJ] := aControlU[iLoopJ];
END_FOR;

(* Map Clamped MPC Vector to Physical Output Channels (Safety Interlocked in Phase 6) *)
rCmdFeedTorque_Nm       := aControlU[1];
rCmdMandrelOverbend_deg := aControlU[2];
rCmdCO2LaserPower_W     := aControlU[3];
rCmdFiberLaserPower_W   := aControlU[4];
rCmdPressVel_mms        := aControlU[5];
rCmdAssistGasValve_pct  := aControlU[6];

(* ============================================================================ *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(*          & 20-STEP EV STATOR HAIRPIN CELL PRODUCTION SUB-SEQUENCER           *)
(* ============================================================================ *)

(* --- 4.1 PackML State Entry Detection & Dwell Timer --- *)
IF iPackMLState <> iStatePrev THEN
    rStateDwellTimer_s := 0.0;
    iStatePrev := iPackMLState;
ELSE
    rStateDwellTimer_s := rStateDwellTimer_s + rTs;
END_IF;

xSPC_CommitPulse := FALSE;

(* --- 4.2 High-Priority Safety & Abort Override Transitions --- *)
IF xCmdAbort OR xSafetyFaultLatched OR (iActiveCriticalAlarms > 0) THEN
    IF (iPackMLState <> 8) AND (iPackMLState <> 9) AND (iPackMLState <> 1) THEN
        iPackMLState := 8; (* Transition -> Aborting *)
        rStateDwellTimer_s := 0.0;
    END_IF;
ELSIF xCmdStop THEN
    IF (iPackMLState = 3) OR (iPackMLState = 4) OR (iPackMLState = 5) OR (iPackMLState = 6) OR
       (iPackMLState = 10) OR (iPackMLState = 11) OR (iPackMLState = 12) OR (iPackMLState = 13) OR
       (iPackMLState = 14) OR (iPackMLState = 16) OR (iPackMLState = 17) THEN
        iPackMLState := 7; (* Transition -> Stopping *)
        rStateDwellTimer_s := 0.0;
    END_IF;
END_IF;

(* --- 4.3 Main 17-State PackML Deterministic CASE State Machine --- *)
CASE iPackMLState OF

    0: (* UNDEFINED *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF rStateDwellTimer_s >= 0.050 THEN
            iPackMLState := 2; (* Auto-recover to Stopped *)
        END_IF;

    1: (* CLEARING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        xSubStepFault := FALSE;
        iExecSubStep := 0;
        IF (NOT xSafetyFaultLatched) AND (iActiveCriticalAlarms = 0) AND (rStateDwellTimer_s >= 0.250) THEN
            iPackMLState := 2; (* Clearing -> Stopped *)
        END_IF;

    2: (* STOPPED *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xStatorCompleteOK := FALSE;
        xStatorRejectNOK := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdFumeExtractorRun := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF xCmdReset AND (NOT xCmdResetPrev) AND (NOT xSafetyFaultLatched) AND (iActiveCriticalAlarms = 0) THEN
            iPackMLState := 15; (* Stopped -> Resetting *)
        END_IF;

    3: (* STARTING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := TRUE;
        xCmdFumeExtractorRun := TRUE;
        xStatorCompleteOK := FALSE;
        xStatorRejectNOK := FALSE;
        IF (rExtractFlowMeas_m3h >= 620.0) AND (rVotedAssistPress_bar >= 4.20) AND
           (rCoolantFlow_lmin >= 8.0) AND (rStateDwellTimer_s >= 0.400) THEN
            iExecSubStep := 10;
            rExecStepTimer_s := 0.0;
            rStatorCycleTimer_s := 0.0;
            iCurrentSlotIdx := 1;
            iCurrentLayerIdx := 1;
            iPackMLState := 6; (* Starting -> Execute *)
        ELSIF rStateDwellTimer_s >= 8.0 THEN
            xSubStepFault := TRUE;
            iPackMLState := 8; (* Startup permissive timeout -> Aborting *)
        END_IF;

    4: (* IDLE *)
        xReadyForLoad := TRUE;
        xCycleInProgress := FALSE;
        xCmdFumeExtractorRun := TRUE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF xCmdStart AND (NOT xCmdStartPrev) AND xStatorCorePresent AND (NOT xCmdManualMode) THEN
            iPackMLState := 3; (* Idle -> Starting *)
        END_IF;

    5: (* SUSPENDED *)
        xReadyForLoad := FALSE;
        xCycleInProgress := TRUE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        IF xCmdUnsuspend OR (NOT xCmdSuspend) THEN
            iPackMLState := 14; (* Suspended -> Unsuspending *)
        END_IF;

    6: (* EXECUTE — 20-STEP EV STATOR HAIRPIN CELL PRODUCTION SUB-SEQUENCER *)
        xReadyForLoad := FALSE;
        xCycleInProgress := TRUE;
        xCmdFumeExtractorRun := TRUE;
        rExecStepTimer_s := rExecStepTimer_s + rTs;
        rStatorCycleTimer_s := rStatorCycleTimer_s + rTs;
        rTotalRunTime_s := rTotalRunTime_s + rTs;

        IF xCmdHold THEN
            iPackMLState := 10; (* Execute -> Holding *)
        ELSIF xCmdSuspend THEN
            iPackMLState := 13; (* Execute -> Suspending *)
        ELSE
            CASE iExecSubStep OF

                10: (* Step 10: Stator Core RFID Verification & 48-Slot Liner Presence *)
                    xCmdBasketColletClamp := FALSE;
                    xCmdLaserShutterOpen := FALSE;
                    IF xStatorCorePresent AND xSlotLinerVerified AND (diStatorPartSerialID > 0) AND (rExecStepTimer_s >= 0.150) THEN
                        iExecSubStep := 20;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 4.0 THEN
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                20: (* Step 20: Copper Wire Coil Tensioning & Straightening Pre-Feed *)
                    IF (ABS(rWireTensionMeas_N - rTargetWireTension_N) <= 15.0) AND (rExecStepTimer_s >= 0.250) THEN
                        iExecSubStep := 30;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 3.5 THEN
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                30: (* Step 30: Multi-Axis 3D CNC Hairpin Forming & Crowning Bend *)
                    IF (ABS(rVotedMandrelPos_deg - (rTargetCrownAngle_deg + rSpringbackComp_deg)) <= 1.25) AND (rExecStepTimer_s >= 0.300) THEN
                        iExecSubStep := 35;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 3.0 THEN
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                35: (* Step 35: Dual-Directional Crown Twist Ring Hydraulic/Servo Expansion *)
                    rCmdTwistInnerAngle_deg := rTargetTwistAngle_deg;
                    rCmdTwistOuterAngle_deg := -rTargetTwistAngle_deg;
                    xCmdTwistHydraulicExpand := TRUE;
                    IF (ABS(rTwistRingInnerAngle_deg - rTargetTwistAngle_deg) <= 0.35) AND
                       (ABS(rTwistRingOuterAngle_deg - (-rTargetTwistAngle_deg)) <= 0.35) AND
                       (rTwistHydraulicPress_bar >= 40.0) AND (rExecStepTimer_s >= 0.220) THEN
                        iExecSubStep := 40;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 3.0 THEN
                        xCmdTwistHydraulicExpand := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                40: (* Step 40: Springback Crown Height Verification & Mandrel Retract *)
                    IF (ABS(rCrownHeightMeas_mm - rTargetCrownHeight_mm) <= 0.45) AND (rExecStepTimer_s >= 0.120) THEN
                        iExecSubStep := 50;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 2.5 THEN
                        xStatorRejectNOK := TRUE;
                        iExecSubStep := 170;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                50: (* Step 50: Class 4 Laser Shutter Open & Cross-Jet Assist Purge *)
                    IF xSIF2_LaserZoneOK AND xSIF4_FumeSafeOK AND (rVotedAssistPress_bar >= 4.50) THEN
                        xCmdLaserShutterOpen := TRUE;
                        IF (NOT xLaserShutterClosed_ChA) AND (NOT xLaserShutterClosed_ChB) AND (rExecStepTimer_s >= 0.080) THEN
                            iExecSubStep := 60;
                            rExecStepTimer_s := 0.0;
                        END_IF;
                    ELSIF rExecStepTimer_s >= 2.0 THEN
                        xCmdLaserShutterOpen := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                60: (* Step 60: Dual-Head CO2 Ablation Pass (< 24 ms/pin bulk enamel vaporization) *)
                    xCmdCO2FireEnable := TRUE;
                    xCmdFiberFireEnable := FALSE;
                    IF (rVotedLaserPower_W >= 240.0) AND (rCO2Fluence_Jcm2 >= 2.2) AND (rExecStepTimer_s >= 0.022) THEN
                        xCmdCO2FireEnable := FALSE;
                        iExecSubStep := 70;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 0.250 THEN
                        xCmdCO2FireEnable := FALSE;
                        xCmdLaserShutterOpen := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                70: (* Step 70: Pulsed Fiber Laser Oxide Micro-Polish (< 18 ms/pin, total < 50 ms/pin) *)
                    xCmdCO2FireEnable := FALSE;
                    xCmdFiberFireEnable := TRUE;
                    IF (rFiberLaserPowerMeas_W >= 140.0) AND (rPlasmaEmission_V >= 1.80) AND (rExecStepTimer_s >= 0.016) THEN
                        xCmdFiberFireEnable := FALSE;
                        iExecSubStep := 80;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 0.250 THEN
                        xCmdFiberFireEnable := FALSE;
                        xCmdLaserShutterOpen := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                80: (* Step 80: Optical Plasma Endpoint & Fume Clearance Check *)
                    xCmdCO2FireEnable := FALSE;
                    xCmdFiberFireEnable := FALSE;
                    IF (rAblationCycleTimeMeas_ms < 50.0) AND (rCuResidueIndex_pct <= 1.80) AND (rExecStepTimer_s >= 0.020) THEN
                        iExecSubStep := 90;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 0.500 THEN
                        xStatorRejectNOK := TRUE;
                        xCmdLaserShutterOpen := FALSE;
                        iExecSubStep := 170;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                90: (* Step 90: Blue-Laser 405nm Triangulation Strip Length & Pin Matrix Recording *)
                    xCmdLaserShutterOpen := FALSE;
                    IF (iCurrentSlotIdx >= 1) AND (iCurrentSlotIdx <= 48) AND (iCurrentLayerIdx >= 1) AND (iCurrentLayerIdx <= 8) THEN
                        aPinMap_StripLen_mm[iCurrentSlotIdx, iCurrentLayerIdx] := rStripLengthMeas_mm;
                        aPinMap_PinGap_um[iCurrentSlotIdx, iCurrentLayerIdx] := rPinGapMeas_um;
                        aPinMap_Coplanarity_um[iCurrentSlotIdx, iCurrentLayerIdx] := rVotedPinTipZ_um;
                        IF (ABS(rStripLengthMeas_mm - rTargetStripLength_mm) <= 0.40) AND (rCuResidueIndex_pct <= 1.80) THEN
                            aPinMap_PassOK[iCurrentSlotIdx, iCurrentLayerIdx] := TRUE;
                        ELSE
                            aPinMap_PassOK[iCurrentSlotIdx, iCurrentLayerIdx] := FALSE;
                        END_IF;
                    END_IF;
                    IF rExecStepTimer_s >= 0.012 THEN
                        iExecSubStep := 100;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                100: (* Step 100: 48-Slot Rotary Basket Indexing & Collet Pin Transfer (384 pins) *)
                    xCmdBasketColletClamp := TRUE;
                    xCmdBasketIndexStep := TRUE;
                    IF (ABS(rBasketIndexErr_um) <= 20.0) AND (rExecStepTimer_s >= 0.045) THEN
                        xCmdBasketIndexStep := FALSE;
                        IF iCurrentLayerIdx < 8 THEN
                            iCurrentLayerIdx := iCurrentLayerIdx + 1;
                            iExecSubStep := 20; (* Loop next radial hairpin layer in slot *)
                            rExecStepTimer_s := 0.0;
                        ELSIF iCurrentSlotIdx < 48 THEN
                            iCurrentLayerIdx := 1;
                            iCurrentSlotIdx := iCurrentSlotIdx + 1;
                            iExecSubStep := 20; (* Loop next stator slot 1..48 *)
                            rExecStepTimer_s := 0.0;
                        ELSE
                            iExecSubStep := 110; (* All 384 pins staged in 48-slot basket *)
                            rExecStepTimer_s := 0.0;
                        END_IF;
                    ELSIF rExecStepTimer_s >= 1.5 THEN
                        xCmdBasketIndexStep := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                110: (* Step 110: Laser Triangulation Weld Seam & Radial Pin-Gap Pre-Check *)
                    xCmdBasketColletClamp := TRUE;
                    IF (ABS(rPinGapMeas_um) <= 50.0) AND xBasketLockPinEngaged AND (rExecStepTimer_s >= 0.200) THEN
                        iExecSubStep := 120;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 2.5 THEN
                        xStatorRejectNOK := TRUE;
                        iExecSubStep := 170;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                120: (* Step 120: Dual-Stage Insertion Press Stage-1 Rapid Approach (0..25 kN) *)
                    xCmdPressStage2HighForce := FALSE;
                    IF xSIF3_PressZoneOK THEN
                        IF (rPressRamPosMeas_mm >= 85.0) AND (rVotedPressForce_kN <= 25.0) THEN
                            iExecSubStep := 130;
                            rExecStepTimer_s := 0.0;
                        ELSIF rVotedPressForce_kN > 28.0 THEN
                            (* Early slot entry collision detected *)
                            xStatorRejectNOK := TRUE;
                            iExecSubStep := 160;
                            rExecStepTimer_s := 0.0;
                        ELSIF rExecStepTimer_s >= 4.0 THEN
                            xSubStepFault := TRUE;
                            iPackMLState := 8;
                        END_IF;
                    ELSE
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                130: (* Step 130: Dual-Stage Insertion Press Stage-2 High-Force Seating (up to 80 kN) *)
                    xCmdPressStage2HighForce := TRUE;
                    IF (rPressRamPosMeas_mm >= (rTargetPressTargetPos_mm - 0.35)) AND
                       (rVotedPressForce_kN <= 78.5) AND (rSlotLinerStiffness_kNmm <= 14.0) THEN
                        iExecSubStep := 140;
                        rExecStepTimer_s := 0.0;
                    ELSIF (rVotedPressForce_kN > 80.0) OR (rSlotLinerStiffness_kNmm > 16.5) THEN
                        (* Slot liner buckling or copper jam protection *)
                        xCmdPressStage2HighForce := FALSE;
                        xStatorRejectNOK := TRUE;
                        iExecSubStep := 160;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 5.0 THEN
                        xCmdPressStage2HighForce := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                140: (* Step 140: Axial Elastic Relaxation Dwell Hold *)
                    xCmdPressStage2HighForce := TRUE;
                    IF rExecStepTimer_s >= 0.350 THEN
                        iExecSubStep := 145;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                145: (* Step 145: CNC High-Energy Fiber Laser Busbar Welding with Galvanometer Beam Shaping *)
                    xCmdPressStage2HighForce := FALSE;
                    IF xSIF2_LaserZoneOK AND (rVotedAssistPress_bar >= 4.50) THEN
                        rCmdLaserWeldPower_W := rTargetWeldPower_W;
                        xCmdGalvoWobbleEnable := TRUE;
                        xCmdLaserWeldFireEnable := TRUE;
                        IF (rLaserWeldPowerMeas_W >= 2800.0) AND (rLaserWeldWobbleAmp_mm >= 0.8) AND (rExecStepTimer_s >= 0.650) THEN
                            xCmdLaserWeldFireEnable := FALSE;
                            xCmdGalvoWobbleEnable := FALSE;
                            iExecSubStep := 150;
                            rExecStepTimer_s := 0.0;
                        ELSIF rExecStepTimer_s >= 2.5 THEN
                            xCmdLaserWeldFireEnable := FALSE;
                            xCmdGalvoWobbleEnable := FALSE;
                            xStatorRejectNOK := TRUE;
                            iExecSubStep := 160;
                            rExecStepTimer_s := 0.0;
                        END_IF;
                    ELSE
                        xCmdLaserWeldFireEnable := FALSE;
                        xCmdGalvoWobbleEnable := FALSE;
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                150: (* Step 150: 3D Vision Laser Profilometry End-Winding Quality Inspection *)
                    xCmdPressStage2HighForce := FALSE;
                    IF (ABS(rVotedPinTipZ_um) <= rTargetCoplanarityTol_um) AND
                       (ABS(rCrownHeightMeas_mm - rTargetCrownHeight_mm) <= 0.45) AND
                       (rWeldSeamDepth_um >= 950.0) THEN
                        xStatorCompleteOK := TRUE;
                    ELSE
                        xStatorRejectNOK := TRUE;
                    END_IF;
                    IF rExecStepTimer_s >= 0.200 THEN
                        iExecSubStep := 160;
                        rExecStepTimer_s := 0.0;
                    END_IF;

                160: (* Step 160: Press Retract to Home & Basket Collet Unclamp *)
                    xCmdPressStage2HighForce := FALSE;
                    xCmdBasketColletClamp := FALSE;
                    xCmdTwistHydraulicExpand := FALSE;
                    IF (rPressRamPosMeas_mm <= 5.0) AND (rExecStepTimer_s >= 0.250) THEN
                        iExecSubStep := 170;
                        rExecStepTimer_s := 0.0;
                    ELSIF rExecStepTimer_s >= 4.0 THEN
                        xSubStepFault := TRUE;
                        iPackMLState := 8;
                    END_IF;

                170: (* Step 170: Cycle SPC Data Commit & Stator Index Out *)
                    xSPC_CommitPulse := TRUE;
                    diTotalStatorsProduced := diTotalStatorsProduced + 1;
                    IF xStatorCompleteOK AND (NOT xStatorRejectNOK) THEN
                        diGoodStatorsCount := diGoodStatorsCount + 1;
                    ELSE
                        diScrapStatorsCount := diScrapStatorsCount + 1;
                    END_IF;
                    iPackMLState := 16; (* Execute -> Completing *)

            ELSE
                iExecSubStep := 10;
                rExecStepTimer_s := 0.0;
            END_CASE;
        END_IF;

    7: (* STOPPING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF (rPressRamPosMeas_mm <= 8.0) AND (rStateDwellTimer_s >= 0.350) THEN
            iPackMLState := 2; (* Stopping -> Stopped *)
        ELSIF rStateDwellTimer_s >= 6.0 THEN
            iPackMLState := 2; (* Timeout recovery to Stopped *)
        END_IF;

    8: (* ABORTING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdFumeExtractorRun := TRUE; (* Keep exhaust active to purge chamber *)
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF rStateDwellTimer_s >= 0.150 THEN
            iPackMLState := 9; (* Aborting -> Aborted *)
        END_IF;

    9: (* ABORTED *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        rTotalDowntime_s := rTotalDowntime_s + rTs;
        IF xCmdClear AND (NOT xCmdClearPrev) AND (NOT xSafetyFaultLatched) AND (iActiveCriticalAlarms = 0) THEN
            iPackMLState := 1; (* Aborted -> Clearing *)
        END_IF;

    10: (* HOLDING *)
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF rStateDwellTimer_s >= 0.100 THEN
            iPackMLState := 11; (* Holding -> Held *)
        END_IF;

    11: (* HELD *)
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        rTotalDowntime_s := rTotalDowntime_s + rTs;
        IF xCmdUnhold THEN
            iPackMLState := 12; (* Held -> Unholding *)
        END_IF;

    12: (* UNHOLDING *)
        IF xSIF2_LaserZoneOK AND xSIF3_PressZoneOK AND (rVotedAssistPress_bar >= 4.20) AND (rStateDwellTimer_s >= 0.150) THEN
            iPackMLState := 6; (* Unholding -> Resume Execute *)
        ELSIF rStateDwellTimer_s >= 5.0 THEN
            iPackMLState := 8;
        END_IF;

    13: (* SUSPENDING *)
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        IF rStateDwellTimer_s >= 0.080 THEN
            iPackMLState := 5; (* Suspending -> Suspended *)
        END_IF;

    14: (* UNSUSPENDING *)
        IF (rExtractFlowMeas_m3h >= 620.0) AND (rStateDwellTimer_s >= 0.100) THEN
            iPackMLState := 6; (* Unsuspending -> Execute *)
        ELSIF rStateDwellTimer_s >= 5.0 THEN
            iPackMLState := 8;
        END_IF;

    15: (* RESETTING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xStatorCompleteOK := FALSE;
        xStatorRejectNOK := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF (rStateDwellTimer_s >= 0.350) AND (NOT xSafetyFaultLatched) AND (iActiveCriticalAlarms = 0) THEN
            iPackMLState := 4; (* Resetting -> Idle *)
        END_IF;

    16: (* COMPLETING *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        xCmdLaserShutterOpen := FALSE;
        xCmdCO2FireEnable := FALSE;
        xCmdFiberFireEnable := FALSE;
        xCmdPressStage2HighForce := FALSE;
        xCmdBasketColletClamp := FALSE;
        xCmdTwistHydraulicExpand := FALSE;
        xCmdLaserWeldFireEnable := FALSE;
        xCmdGalvoWobbleEnable := FALSE;
        IF rStateDwellTimer_s >= 0.150 THEN
            iPackMLState := 17; (* Completing -> Complete *)
        END_IF;

    17: (* COMPLETE *)
        xReadyForLoad := FALSE;
        xCycleInProgress := FALSE;
        IF xCmdReset AND (NOT xCmdResetPrev) THEN
            iPackMLState := 15; (* Complete -> Resetting *)
        END_IF;

ELSE
    iPackMLState := 2; (* Safety catch-all to Stopped *)
END_CASE;

(* Edge Memory Updates *)
xCmdStartPrev := xCmdStart;
xCmdStopPrev  := xCmdStop;
xCmdResetPrev := xCmdReset;
xCmdClearPrev := xCmdClear;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,   *)
(*          DEBOUNCE TIMERS, STATE SUPPRESSION & FIRST-OUT ROOT CAUSE CAPTURE   *)
(* ============================================================================ *)

(* --- 5.1 Map Physical & Voted Process Variables to 24 Alarm Channels --- *)
aAlm_PV[1] := rWireTensionMeas_N; (* Copper wire straightening tension [N] *)
aAlm_PV[2] := rVotedMandrelPos_deg; (* 3D crowning mandrel angle [deg] *)
aAlm_PV[3] := rCrownHeightMeas_mm; (* Hairpin crown height [mm] *)
aAlm_PV[4] := rVotedLaserPower_W; (* CO2 ablation laser optical power [W] *)
aAlm_PV[5] := rFiberLaserPowerMeas_W; (* Pulsed fiber laser optical power [W] *)
aAlm_PV[6] := rAblationCycleTimeMeas_ms; (* Dual-head ablation cycle time per pin [ms] *)
aAlm_PV[7] := aStateX[3]; (* Estimated copper-enamel ablation temp [deg C] *)
aAlm_PV[8] := rFumeDiffPress_Pa; (* HEPA fume extraction differential pressure [Pa] *)
aAlm_PV[9] := rVotedAssistPress_bar; (* Cross-jet N2/CDA assist gas pressure [bar] *)
aAlm_PV[10] := rVotedLaserTemp_degC; (* Laser optical head cooling temp [deg C] *)
aAlm_PV[11] := rCoolantFlow_lmin; (* Chiller coolant flow rate [l/min] *)
aAlm_PV[12] := rStripLengthMeas_mm; (* Triangulation stripped copper length [mm] *)
aAlm_PV[13] := rCuResidueIndex_pct; (* UV fluorescence copper residue index [%] *)
aAlm_PV[14] := rPinGapMeas_um; (* Weld seam tangential pin gap [um] *)
aAlm_PV[15] := rVotedPinTipZ_um; (* Pin-tip Z coplanarity error [um] *)
aAlm_PV[16] := rVotedPressForce_kN; (* Stage-1 approach insertion force [kN] *)
aAlm_PV[17] := rVotedPressForce_kN; (* Stage-2 high-force 80 kN insertion peak [kN] *)
aAlm_PV[18] := rSlotLinerStiffness_kNmm; (* Slot-liner insertion contact stiffness [kN/mm] *)
aAlm_PV[19] := rPressRamPosMeas_mm; (* 80 kN insertion press ram position [mm] *)
aAlm_PV[20] := rBasketIndexErr_um; (* 48-slot rotary basket angular runout [um] *)
aAlm_PV[21] := rEnclosureHumidity_pct; (* Laser optics dry-air relative humidity [%] *)
aAlm_PV[22] := rGalvoMirrorTemp_degC; (* 2D galvo scan actuator block temp [deg C] *)
aAlm_PV[23] := rServoDCBus_V; (* Common servo regenerative DC bus [V] *)
aAlm_PV[24] := rActualCycleTime_s; (* Total stator cycle tact time [s] *)

(* --- 5.2 Dynamic State-Based ISA-18.2 Alarm Shelving / Suppression Masks --- *)
aAlm_Suppressed[1]  := (iPackMLState <> 6) OR (iExecSubStep < 20) OR (iExecSubStep > 40);
aAlm_Suppressed[2]  := (iPackMLState <> 6) OR (iExecSubStep < 20) OR (iExecSubStep > 40);
aAlm_Suppressed[3]  := (iPackMLState <> 6) OR (iExecSubStep <> 40);
aAlm_Suppressed[4]  := (NOT xCmdCO2FireEnable);
aAlm_Suppressed[5]  := (NOT xCmdFiberFireEnable);
aAlm_Suppressed[6]  := (iPackMLState <> 6) OR (iExecSubStep <> 80);
aAlm_Suppressed[7]  := (iPackMLState <> 6) OR (iExecSubStep < 60) OR (iExecSubStep > 80);
aAlm_Suppressed[8]  := (NOT xCmdFumeExtractorRun);
aAlm_Suppressed[9]  := (iPackMLState = 2) OR (iPackMLState = 9);
aAlm_Suppressed[10] := FALSE;
aAlm_Suppressed[11] := (iPackMLState = 2);
aAlm_Suppressed[12] := (iPackMLState <> 6) OR (iExecSubStep <> 90);
aAlm_Suppressed[13] := (iPackMLState <> 6) OR (iExecSubStep < 80) OR (iExecSubStep > 90);
aAlm_Suppressed[14] := (iPackMLState <> 6) OR (iExecSubStep <> 110);
aAlm_Suppressed[15] := (iPackMLState <> 6) OR (iExecSubStep <> 150);
aAlm_Suppressed[16] := (iPackMLState <> 6) OR (iExecSubStep <> 120);
aAlm_Suppressed[17] := (iPackMLState <> 6) OR (iExecSubStep <> 130);
aAlm_Suppressed[18] := (iPackMLState <> 6) OR ((iExecSubStep <> 120) AND (iExecSubStep <> 130));
aAlm_Suppressed[19] := (iPackMLState = 2);
aAlm_Suppressed[20] := (iPackMLState <> 6) OR (iExecSubStep <> 100);
aAlm_Suppressed[21] := FALSE;
aAlm_Suppressed[22] := FALSE;
aAlm_Suppressed[23] := (NOT xSafeOut_MainPowerEnable);
aAlm_Suppressed[24] := (iPackMLState <> 6) OR (iExecSubStep <> 170);

(* --- 5.3 Operator Acknowledge & First-Out Reset --- *)
IF xCmdAlarmAckAll THEN
    FOR iLoopI := 1 TO 24 DO
        IF (NOT aAlm_ActiveHH[iLoopI]) AND (NOT aAlm_ActiveLL[iLoopI]) AND
           (NOT aAlm_ActiveH[iLoopI]) AND (NOT aAlm_ActiveL[iLoopI]) THEN
            aAlm_Latched[iLoopI] := FALSE;
        END_IF;
    END_FOR;
    IF (iActiveCriticalAlarms = 0) AND (iActiveHighAlarms = 0) THEN
        iFirstOutAlarmID := 0;
    END_IF;
END_IF;

iActiveCriticalAlarms := 0;
iActiveHighAlarms := 0;

(* --- 5.4 Explicit 24-Channel Multi-Tier HH/H/L/LL Hysteresis & Debounce Logic --- *)
(* ISA-18.2 Channel 01: Copper wire straightening tension [N] *)
IF NOT aAlm_Suppressed[1] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[1] >= aAlm_HH_Lim[1] THEN
        aAlm_TimerHH_s[1] := aAlm_TimerHH_s[1] + rTs;
        IF aAlm_TimerHH_s[1] >= aAlm_DebounceOn_s[1] THEN
            aAlm_TimerHH_s[1] := aAlm_DebounceOn_s[1];
            aAlm_ActiveHH[1] := TRUE;
            aAlm_Latched[1] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 1; END_IF;
        END_IF;
    ELSIF aAlm_PV[1] < (aAlm_HH_Lim[1] - aAlm_Hyst[1]) THEN
        aAlm_TimerHH_s[1] := 0.0;
        aAlm_ActiveHH[1] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[1] >= aAlm_H_Lim[1] THEN
        aAlm_TimerH_s[1] := aAlm_TimerH_s[1] + rTs;
        IF aAlm_TimerH_s[1] >= aAlm_DebounceOn_s[1] THEN
            aAlm_TimerH_s[1] := aAlm_DebounceOn_s[1];
            aAlm_ActiveH[1] := TRUE;
            aAlm_Latched[1] := TRUE;
        END_IF;
    ELSIF aAlm_PV[1] < (aAlm_H_Lim[1] - aAlm_Hyst[1]) THEN
        aAlm_TimerH_s[1] := 0.0;
        aAlm_ActiveH[1] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[1] <= aAlm_L_Lim[1] THEN
        aAlm_TimerL_s[1] := aAlm_TimerL_s[1] + rTs;
        IF aAlm_TimerL_s[1] >= aAlm_DebounceOn_s[1] THEN
            aAlm_TimerL_s[1] := aAlm_DebounceOn_s[1];
            aAlm_ActiveL[1] := TRUE;
            aAlm_Latched[1] := TRUE;
        END_IF;
    ELSIF aAlm_PV[1] > (aAlm_L_Lim[1] + aAlm_Hyst[1]) THEN
        aAlm_TimerL_s[1] := 0.0;
        aAlm_ActiveL[1] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[1] <= aAlm_LL_Lim[1] THEN
        aAlm_TimerLL_s[1] := aAlm_TimerLL_s[1] + rTs;
        IF aAlm_TimerLL_s[1] >= aAlm_DebounceOn_s[1] THEN
            aAlm_TimerLL_s[1] := aAlm_DebounceOn_s[1];
            aAlm_ActiveLL[1] := TRUE;
            aAlm_Latched[1] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 1; END_IF;
        END_IF;
    ELSIF aAlm_PV[1] > (aAlm_LL_Lim[1] + aAlm_Hyst[1]) THEN
        aAlm_TimerLL_s[1] := 0.0;
        aAlm_ActiveLL[1] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[1] := 0.0; aAlm_TimerH_s[1] := 0.0;
    aAlm_TimerL_s[1] := 0.0;  aAlm_TimerLL_s[1] := 0.0;
    aAlm_ActiveHH[1] := FALSE; aAlm_ActiveH[1] := FALSE;
    aAlm_ActiveL[1] := FALSE;  aAlm_ActiveLL[1] := FALSE;
END_IF;

IF aAlm_ActiveHH[1] OR aAlm_ActiveLL[1] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[1] OR aAlm_ActiveL[1] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 02: 3D crowning mandrel angle [deg] *)
IF NOT aAlm_Suppressed[2] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[2] >= aAlm_HH_Lim[2] THEN
        aAlm_TimerHH_s[2] := aAlm_TimerHH_s[2] + rTs;
        IF aAlm_TimerHH_s[2] >= aAlm_DebounceOn_s[2] THEN
            aAlm_TimerHH_s[2] := aAlm_DebounceOn_s[2];
            aAlm_ActiveHH[2] := TRUE;
            aAlm_Latched[2] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 2; END_IF;
        END_IF;
    ELSIF aAlm_PV[2] < (aAlm_HH_Lim[2] - aAlm_Hyst[2]) THEN
        aAlm_TimerHH_s[2] := 0.0;
        aAlm_ActiveHH[2] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[2] >= aAlm_H_Lim[2] THEN
        aAlm_TimerH_s[2] := aAlm_TimerH_s[2] + rTs;
        IF aAlm_TimerH_s[2] >= aAlm_DebounceOn_s[2] THEN
            aAlm_TimerH_s[2] := aAlm_DebounceOn_s[2];
            aAlm_ActiveH[2] := TRUE;
            aAlm_Latched[2] := TRUE;
        END_IF;
    ELSIF aAlm_PV[2] < (aAlm_H_Lim[2] - aAlm_Hyst[2]) THEN
        aAlm_TimerH_s[2] := 0.0;
        aAlm_ActiveH[2] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[2] <= aAlm_L_Lim[2] THEN
        aAlm_TimerL_s[2] := aAlm_TimerL_s[2] + rTs;
        IF aAlm_TimerL_s[2] >= aAlm_DebounceOn_s[2] THEN
            aAlm_TimerL_s[2] := aAlm_DebounceOn_s[2];
            aAlm_ActiveL[2] := TRUE;
            aAlm_Latched[2] := TRUE;
        END_IF;
    ELSIF aAlm_PV[2] > (aAlm_L_Lim[2] + aAlm_Hyst[2]) THEN
        aAlm_TimerL_s[2] := 0.0;
        aAlm_ActiveL[2] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[2] <= aAlm_LL_Lim[2] THEN
        aAlm_TimerLL_s[2] := aAlm_TimerLL_s[2] + rTs;
        IF aAlm_TimerLL_s[2] >= aAlm_DebounceOn_s[2] THEN
            aAlm_TimerLL_s[2] := aAlm_DebounceOn_s[2];
            aAlm_ActiveLL[2] := TRUE;
            aAlm_Latched[2] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 2; END_IF;
        END_IF;
    ELSIF aAlm_PV[2] > (aAlm_LL_Lim[2] + aAlm_Hyst[2]) THEN
        aAlm_TimerLL_s[2] := 0.0;
        aAlm_ActiveLL[2] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[2] := 0.0; aAlm_TimerH_s[2] := 0.0;
    aAlm_TimerL_s[2] := 0.0;  aAlm_TimerLL_s[2] := 0.0;
    aAlm_ActiveHH[2] := FALSE; aAlm_ActiveH[2] := FALSE;
    aAlm_ActiveL[2] := FALSE;  aAlm_ActiveLL[2] := FALSE;
END_IF;

IF aAlm_ActiveHH[2] OR aAlm_ActiveLL[2] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[2] OR aAlm_ActiveL[2] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 03: Hairpin crown height [mm] *)
IF NOT aAlm_Suppressed[3] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[3] >= aAlm_HH_Lim[3] THEN
        aAlm_TimerHH_s[3] := aAlm_TimerHH_s[3] + rTs;
        IF aAlm_TimerHH_s[3] >= aAlm_DebounceOn_s[3] THEN
            aAlm_TimerHH_s[3] := aAlm_DebounceOn_s[3];
            aAlm_ActiveHH[3] := TRUE;
            aAlm_Latched[3] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 3; END_IF;
        END_IF;
    ELSIF aAlm_PV[3] < (aAlm_HH_Lim[3] - aAlm_Hyst[3]) THEN
        aAlm_TimerHH_s[3] := 0.0;
        aAlm_ActiveHH[3] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[3] >= aAlm_H_Lim[3] THEN
        aAlm_TimerH_s[3] := aAlm_TimerH_s[3] + rTs;
        IF aAlm_TimerH_s[3] >= aAlm_DebounceOn_s[3] THEN
            aAlm_TimerH_s[3] := aAlm_DebounceOn_s[3];
            aAlm_ActiveH[3] := TRUE;
            aAlm_Latched[3] := TRUE;
        END_IF;
    ELSIF aAlm_PV[3] < (aAlm_H_Lim[3] - aAlm_Hyst[3]) THEN
        aAlm_TimerH_s[3] := 0.0;
        aAlm_ActiveH[3] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[3] <= aAlm_L_Lim[3] THEN
        aAlm_TimerL_s[3] := aAlm_TimerL_s[3] + rTs;
        IF aAlm_TimerL_s[3] >= aAlm_DebounceOn_s[3] THEN
            aAlm_TimerL_s[3] := aAlm_DebounceOn_s[3];
            aAlm_ActiveL[3] := TRUE;
            aAlm_Latched[3] := TRUE;
        END_IF;
    ELSIF aAlm_PV[3] > (aAlm_L_Lim[3] + aAlm_Hyst[3]) THEN
        aAlm_TimerL_s[3] := 0.0;
        aAlm_ActiveL[3] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[3] <= aAlm_LL_Lim[3] THEN
        aAlm_TimerLL_s[3] := aAlm_TimerLL_s[3] + rTs;
        IF aAlm_TimerLL_s[3] >= aAlm_DebounceOn_s[3] THEN
            aAlm_TimerLL_s[3] := aAlm_DebounceOn_s[3];
            aAlm_ActiveLL[3] := TRUE;
            aAlm_Latched[3] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 3; END_IF;
        END_IF;
    ELSIF aAlm_PV[3] > (aAlm_LL_Lim[3] + aAlm_Hyst[3]) THEN
        aAlm_TimerLL_s[3] := 0.0;
        aAlm_ActiveLL[3] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[3] := 0.0; aAlm_TimerH_s[3] := 0.0;
    aAlm_TimerL_s[3] := 0.0;  aAlm_TimerLL_s[3] := 0.0;
    aAlm_ActiveHH[3] := FALSE; aAlm_ActiveH[3] := FALSE;
    aAlm_ActiveL[3] := FALSE;  aAlm_ActiveLL[3] := FALSE;
END_IF;

IF aAlm_ActiveHH[3] OR aAlm_ActiveLL[3] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[3] OR aAlm_ActiveL[3] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 04: CO2 ablation laser optical power [W] *)
IF NOT aAlm_Suppressed[4] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[4] >= aAlm_HH_Lim[4] THEN
        aAlm_TimerHH_s[4] := aAlm_TimerHH_s[4] + rTs;
        IF aAlm_TimerHH_s[4] >= aAlm_DebounceOn_s[4] THEN
            aAlm_TimerHH_s[4] := aAlm_DebounceOn_s[4];
            aAlm_ActiveHH[4] := TRUE;
            aAlm_Latched[4] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 4; END_IF;
        END_IF;
    ELSIF aAlm_PV[4] < (aAlm_HH_Lim[4] - aAlm_Hyst[4]) THEN
        aAlm_TimerHH_s[4] := 0.0;
        aAlm_ActiveHH[4] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[4] >= aAlm_H_Lim[4] THEN
        aAlm_TimerH_s[4] := aAlm_TimerH_s[4] + rTs;
        IF aAlm_TimerH_s[4] >= aAlm_DebounceOn_s[4] THEN
            aAlm_TimerH_s[4] := aAlm_DebounceOn_s[4];
            aAlm_ActiveH[4] := TRUE;
            aAlm_Latched[4] := TRUE;
        END_IF;
    ELSIF aAlm_PV[4] < (aAlm_H_Lim[4] - aAlm_Hyst[4]) THEN
        aAlm_TimerH_s[4] := 0.0;
        aAlm_ActiveH[4] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[4] <= aAlm_L_Lim[4] THEN
        aAlm_TimerL_s[4] := aAlm_TimerL_s[4] + rTs;
        IF aAlm_TimerL_s[4] >= aAlm_DebounceOn_s[4] THEN
            aAlm_TimerL_s[4] := aAlm_DebounceOn_s[4];
            aAlm_ActiveL[4] := TRUE;
            aAlm_Latched[4] := TRUE;
        END_IF;
    ELSIF aAlm_PV[4] > (aAlm_L_Lim[4] + aAlm_Hyst[4]) THEN
        aAlm_TimerL_s[4] := 0.0;
        aAlm_ActiveL[4] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[4] <= aAlm_LL_Lim[4] THEN
        aAlm_TimerLL_s[4] := aAlm_TimerLL_s[4] + rTs;
        IF aAlm_TimerLL_s[4] >= aAlm_DebounceOn_s[4] THEN
            aAlm_TimerLL_s[4] := aAlm_DebounceOn_s[4];
            aAlm_ActiveLL[4] := TRUE;
            aAlm_Latched[4] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 4; END_IF;
        END_IF;
    ELSIF aAlm_PV[4] > (aAlm_LL_Lim[4] + aAlm_Hyst[4]) THEN
        aAlm_TimerLL_s[4] := 0.0;
        aAlm_ActiveLL[4] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[4] := 0.0; aAlm_TimerH_s[4] := 0.0;
    aAlm_TimerL_s[4] := 0.0;  aAlm_TimerLL_s[4] := 0.0;
    aAlm_ActiveHH[4] := FALSE; aAlm_ActiveH[4] := FALSE;
    aAlm_ActiveL[4] := FALSE;  aAlm_ActiveLL[4] := FALSE;
END_IF;

IF aAlm_ActiveHH[4] OR aAlm_ActiveLL[4] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[4] OR aAlm_ActiveL[4] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 05: Pulsed fiber laser optical power [W] *)
IF NOT aAlm_Suppressed[5] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[5] >= aAlm_HH_Lim[5] THEN
        aAlm_TimerHH_s[5] := aAlm_TimerHH_s[5] + rTs;
        IF aAlm_TimerHH_s[5] >= aAlm_DebounceOn_s[5] THEN
            aAlm_TimerHH_s[5] := aAlm_DebounceOn_s[5];
            aAlm_ActiveHH[5] := TRUE;
            aAlm_Latched[5] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 5; END_IF;
        END_IF;
    ELSIF aAlm_PV[5] < (aAlm_HH_Lim[5] - aAlm_Hyst[5]) THEN
        aAlm_TimerHH_s[5] := 0.0;
        aAlm_ActiveHH[5] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[5] >= aAlm_H_Lim[5] THEN
        aAlm_TimerH_s[5] := aAlm_TimerH_s[5] + rTs;
        IF aAlm_TimerH_s[5] >= aAlm_DebounceOn_s[5] THEN
            aAlm_TimerH_s[5] := aAlm_DebounceOn_s[5];
            aAlm_ActiveH[5] := TRUE;
            aAlm_Latched[5] := TRUE;
        END_IF;
    ELSIF aAlm_PV[5] < (aAlm_H_Lim[5] - aAlm_Hyst[5]) THEN
        aAlm_TimerH_s[5] := 0.0;
        aAlm_ActiveH[5] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[5] <= aAlm_L_Lim[5] THEN
        aAlm_TimerL_s[5] := aAlm_TimerL_s[5] + rTs;
        IF aAlm_TimerL_s[5] >= aAlm_DebounceOn_s[5] THEN
            aAlm_TimerL_s[5] := aAlm_DebounceOn_s[5];
            aAlm_ActiveL[5] := TRUE;
            aAlm_Latched[5] := TRUE;
        END_IF;
    ELSIF aAlm_PV[5] > (aAlm_L_Lim[5] + aAlm_Hyst[5]) THEN
        aAlm_TimerL_s[5] := 0.0;
        aAlm_ActiveL[5] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[5] <= aAlm_LL_Lim[5] THEN
        aAlm_TimerLL_s[5] := aAlm_TimerLL_s[5] + rTs;
        IF aAlm_TimerLL_s[5] >= aAlm_DebounceOn_s[5] THEN
            aAlm_TimerLL_s[5] := aAlm_DebounceOn_s[5];
            aAlm_ActiveLL[5] := TRUE;
            aAlm_Latched[5] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 5; END_IF;
        END_IF;
    ELSIF aAlm_PV[5] > (aAlm_LL_Lim[5] + aAlm_Hyst[5]) THEN
        aAlm_TimerLL_s[5] := 0.0;
        aAlm_ActiveLL[5] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[5] := 0.0; aAlm_TimerH_s[5] := 0.0;
    aAlm_TimerL_s[5] := 0.0;  aAlm_TimerLL_s[5] := 0.0;
    aAlm_ActiveHH[5] := FALSE; aAlm_ActiveH[5] := FALSE;
    aAlm_ActiveL[5] := FALSE;  aAlm_ActiveLL[5] := FALSE;
END_IF;

IF aAlm_ActiveHH[5] OR aAlm_ActiveLL[5] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[5] OR aAlm_ActiveL[5] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 06: Dual-head ablation cycle time per pin [ms] *)
IF NOT aAlm_Suppressed[6] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[6] >= aAlm_HH_Lim[6] THEN
        aAlm_TimerHH_s[6] := aAlm_TimerHH_s[6] + rTs;
        IF aAlm_TimerHH_s[6] >= aAlm_DebounceOn_s[6] THEN
            aAlm_TimerHH_s[6] := aAlm_DebounceOn_s[6];
            aAlm_ActiveHH[6] := TRUE;
            aAlm_Latched[6] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 6; END_IF;
        END_IF;
    ELSIF aAlm_PV[6] < (aAlm_HH_Lim[6] - aAlm_Hyst[6]) THEN
        aAlm_TimerHH_s[6] := 0.0;
        aAlm_ActiveHH[6] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[6] >= aAlm_H_Lim[6] THEN
        aAlm_TimerH_s[6] := aAlm_TimerH_s[6] + rTs;
        IF aAlm_TimerH_s[6] >= aAlm_DebounceOn_s[6] THEN
            aAlm_TimerH_s[6] := aAlm_DebounceOn_s[6];
            aAlm_ActiveH[6] := TRUE;
            aAlm_Latched[6] := TRUE;
        END_IF;
    ELSIF aAlm_PV[6] < (aAlm_H_Lim[6] - aAlm_Hyst[6]) THEN
        aAlm_TimerH_s[6] := 0.0;
        aAlm_ActiveH[6] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[6] <= aAlm_L_Lim[6] THEN
        aAlm_TimerL_s[6] := aAlm_TimerL_s[6] + rTs;
        IF aAlm_TimerL_s[6] >= aAlm_DebounceOn_s[6] THEN
            aAlm_TimerL_s[6] := aAlm_DebounceOn_s[6];
            aAlm_ActiveL[6] := TRUE;
            aAlm_Latched[6] := TRUE;
        END_IF;
    ELSIF aAlm_PV[6] > (aAlm_L_Lim[6] + aAlm_Hyst[6]) THEN
        aAlm_TimerL_s[6] := 0.0;
        aAlm_ActiveL[6] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[6] <= aAlm_LL_Lim[6] THEN
        aAlm_TimerLL_s[6] := aAlm_TimerLL_s[6] + rTs;
        IF aAlm_TimerLL_s[6] >= aAlm_DebounceOn_s[6] THEN
            aAlm_TimerLL_s[6] := aAlm_DebounceOn_s[6];
            aAlm_ActiveLL[6] := TRUE;
            aAlm_Latched[6] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 6; END_IF;
        END_IF;
    ELSIF aAlm_PV[6] > (aAlm_LL_Lim[6] + aAlm_Hyst[6]) THEN
        aAlm_TimerLL_s[6] := 0.0;
        aAlm_ActiveLL[6] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[6] := 0.0; aAlm_TimerH_s[6] := 0.0;
    aAlm_TimerL_s[6] := 0.0;  aAlm_TimerLL_s[6] := 0.0;
    aAlm_ActiveHH[6] := FALSE; aAlm_ActiveH[6] := FALSE;
    aAlm_ActiveL[6] := FALSE;  aAlm_ActiveLL[6] := FALSE;
END_IF;

IF aAlm_ActiveHH[6] OR aAlm_ActiveLL[6] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[6] OR aAlm_ActiveL[6] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 07: Estimated copper-enamel ablation temp [deg C] *)
IF NOT aAlm_Suppressed[7] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[7] >= aAlm_HH_Lim[7] THEN
        aAlm_TimerHH_s[7] := aAlm_TimerHH_s[7] + rTs;
        IF aAlm_TimerHH_s[7] >= aAlm_DebounceOn_s[7] THEN
            aAlm_TimerHH_s[7] := aAlm_DebounceOn_s[7];
            aAlm_ActiveHH[7] := TRUE;
            aAlm_Latched[7] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 7; END_IF;
        END_IF;
    ELSIF aAlm_PV[7] < (aAlm_HH_Lim[7] - aAlm_Hyst[7]) THEN
        aAlm_TimerHH_s[7] := 0.0;
        aAlm_ActiveHH[7] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[7] >= aAlm_H_Lim[7] THEN
        aAlm_TimerH_s[7] := aAlm_TimerH_s[7] + rTs;
        IF aAlm_TimerH_s[7] >= aAlm_DebounceOn_s[7] THEN
            aAlm_TimerH_s[7] := aAlm_DebounceOn_s[7];
            aAlm_ActiveH[7] := TRUE;
            aAlm_Latched[7] := TRUE;
        END_IF;
    ELSIF aAlm_PV[7] < (aAlm_H_Lim[7] - aAlm_Hyst[7]) THEN
        aAlm_TimerH_s[7] := 0.0;
        aAlm_ActiveH[7] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[7] <= aAlm_L_Lim[7] THEN
        aAlm_TimerL_s[7] := aAlm_TimerL_s[7] + rTs;
        IF aAlm_TimerL_s[7] >= aAlm_DebounceOn_s[7] THEN
            aAlm_TimerL_s[7] := aAlm_DebounceOn_s[7];
            aAlm_ActiveL[7] := TRUE;
            aAlm_Latched[7] := TRUE;
        END_IF;
    ELSIF aAlm_PV[7] > (aAlm_L_Lim[7] + aAlm_Hyst[7]) THEN
        aAlm_TimerL_s[7] := 0.0;
        aAlm_ActiveL[7] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[7] <= aAlm_LL_Lim[7] THEN
        aAlm_TimerLL_s[7] := aAlm_TimerLL_s[7] + rTs;
        IF aAlm_TimerLL_s[7] >= aAlm_DebounceOn_s[7] THEN
            aAlm_TimerLL_s[7] := aAlm_DebounceOn_s[7];
            aAlm_ActiveLL[7] := TRUE;
            aAlm_Latched[7] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 7; END_IF;
        END_IF;
    ELSIF aAlm_PV[7] > (aAlm_LL_Lim[7] + aAlm_Hyst[7]) THEN
        aAlm_TimerLL_s[7] := 0.0;
        aAlm_ActiveLL[7] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[7] := 0.0; aAlm_TimerH_s[7] := 0.0;
    aAlm_TimerL_s[7] := 0.0;  aAlm_TimerLL_s[7] := 0.0;
    aAlm_ActiveHH[7] := FALSE; aAlm_ActiveH[7] := FALSE;
    aAlm_ActiveL[7] := FALSE;  aAlm_ActiveLL[7] := FALSE;
END_IF;

IF aAlm_ActiveHH[7] OR aAlm_ActiveLL[7] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[7] OR aAlm_ActiveL[7] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 08: HEPA fume extraction differential pressure [Pa] *)
IF NOT aAlm_Suppressed[8] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[8] >= aAlm_HH_Lim[8] THEN
        aAlm_TimerHH_s[8] := aAlm_TimerHH_s[8] + rTs;
        IF aAlm_TimerHH_s[8] >= aAlm_DebounceOn_s[8] THEN
            aAlm_TimerHH_s[8] := aAlm_DebounceOn_s[8];
            aAlm_ActiveHH[8] := TRUE;
            aAlm_Latched[8] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 8; END_IF;
        END_IF;
    ELSIF aAlm_PV[8] < (aAlm_HH_Lim[8] - aAlm_Hyst[8]) THEN
        aAlm_TimerHH_s[8] := 0.0;
        aAlm_ActiveHH[8] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[8] >= aAlm_H_Lim[8] THEN
        aAlm_TimerH_s[8] := aAlm_TimerH_s[8] + rTs;
        IF aAlm_TimerH_s[8] >= aAlm_DebounceOn_s[8] THEN
            aAlm_TimerH_s[8] := aAlm_DebounceOn_s[8];
            aAlm_ActiveH[8] := TRUE;
            aAlm_Latched[8] := TRUE;
        END_IF;
    ELSIF aAlm_PV[8] < (aAlm_H_Lim[8] - aAlm_Hyst[8]) THEN
        aAlm_TimerH_s[8] := 0.0;
        aAlm_ActiveH[8] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[8] <= aAlm_L_Lim[8] THEN
        aAlm_TimerL_s[8] := aAlm_TimerL_s[8] + rTs;
        IF aAlm_TimerL_s[8] >= aAlm_DebounceOn_s[8] THEN
            aAlm_TimerL_s[8] := aAlm_DebounceOn_s[8];
            aAlm_ActiveL[8] := TRUE;
            aAlm_Latched[8] := TRUE;
        END_IF;
    ELSIF aAlm_PV[8] > (aAlm_L_Lim[8] + aAlm_Hyst[8]) THEN
        aAlm_TimerL_s[8] := 0.0;
        aAlm_ActiveL[8] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[8] <= aAlm_LL_Lim[8] THEN
        aAlm_TimerLL_s[8] := aAlm_TimerLL_s[8] + rTs;
        IF aAlm_TimerLL_s[8] >= aAlm_DebounceOn_s[8] THEN
            aAlm_TimerLL_s[8] := aAlm_DebounceOn_s[8];
            aAlm_ActiveLL[8] := TRUE;
            aAlm_Latched[8] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 8; END_IF;
        END_IF;
    ELSIF aAlm_PV[8] > (aAlm_LL_Lim[8] + aAlm_Hyst[8]) THEN
        aAlm_TimerLL_s[8] := 0.0;
        aAlm_ActiveLL[8] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[8] := 0.0; aAlm_TimerH_s[8] := 0.0;
    aAlm_TimerL_s[8] := 0.0;  aAlm_TimerLL_s[8] := 0.0;
    aAlm_ActiveHH[8] := FALSE; aAlm_ActiveH[8] := FALSE;
    aAlm_ActiveL[8] := FALSE;  aAlm_ActiveLL[8] := FALSE;
END_IF;

IF aAlm_ActiveHH[8] OR aAlm_ActiveLL[8] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[8] OR aAlm_ActiveL[8] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 09: Cross-jet N2/CDA assist gas pressure [bar] *)
IF NOT aAlm_Suppressed[9] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[9] >= aAlm_HH_Lim[9] THEN
        aAlm_TimerHH_s[9] := aAlm_TimerHH_s[9] + rTs;
        IF aAlm_TimerHH_s[9] >= aAlm_DebounceOn_s[9] THEN
            aAlm_TimerHH_s[9] := aAlm_DebounceOn_s[9];
            aAlm_ActiveHH[9] := TRUE;
            aAlm_Latched[9] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 9; END_IF;
        END_IF;
    ELSIF aAlm_PV[9] < (aAlm_HH_Lim[9] - aAlm_Hyst[9]) THEN
        aAlm_TimerHH_s[9] := 0.0;
        aAlm_ActiveHH[9] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[9] >= aAlm_H_Lim[9] THEN
        aAlm_TimerH_s[9] := aAlm_TimerH_s[9] + rTs;
        IF aAlm_TimerH_s[9] >= aAlm_DebounceOn_s[9] THEN
            aAlm_TimerH_s[9] := aAlm_DebounceOn_s[9];
            aAlm_ActiveH[9] := TRUE;
            aAlm_Latched[9] := TRUE;
        END_IF;
    ELSIF aAlm_PV[9] < (aAlm_H_Lim[9] - aAlm_Hyst[9]) THEN
        aAlm_TimerH_s[9] := 0.0;
        aAlm_ActiveH[9] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[9] <= aAlm_L_Lim[9] THEN
        aAlm_TimerL_s[9] := aAlm_TimerL_s[9] + rTs;
        IF aAlm_TimerL_s[9] >= aAlm_DebounceOn_s[9] THEN
            aAlm_TimerL_s[9] := aAlm_DebounceOn_s[9];
            aAlm_ActiveL[9] := TRUE;
            aAlm_Latched[9] := TRUE;
        END_IF;
    ELSIF aAlm_PV[9] > (aAlm_L_Lim[9] + aAlm_Hyst[9]) THEN
        aAlm_TimerL_s[9] := 0.0;
        aAlm_ActiveL[9] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[9] <= aAlm_LL_Lim[9] THEN
        aAlm_TimerLL_s[9] := aAlm_TimerLL_s[9] + rTs;
        IF aAlm_TimerLL_s[9] >= aAlm_DebounceOn_s[9] THEN
            aAlm_TimerLL_s[9] := aAlm_DebounceOn_s[9];
            aAlm_ActiveLL[9] := TRUE;
            aAlm_Latched[9] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 9; END_IF;
        END_IF;
    ELSIF aAlm_PV[9] > (aAlm_LL_Lim[9] + aAlm_Hyst[9]) THEN
        aAlm_TimerLL_s[9] := 0.0;
        aAlm_ActiveLL[9] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[9] := 0.0; aAlm_TimerH_s[9] := 0.0;
    aAlm_TimerL_s[9] := 0.0;  aAlm_TimerLL_s[9] := 0.0;
    aAlm_ActiveHH[9] := FALSE; aAlm_ActiveH[9] := FALSE;
    aAlm_ActiveL[9] := FALSE;  aAlm_ActiveLL[9] := FALSE;
END_IF;

IF aAlm_ActiveHH[9] OR aAlm_ActiveLL[9] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[9] OR aAlm_ActiveL[9] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 10: Laser optical head cooling temp [deg C] *)
IF NOT aAlm_Suppressed[10] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[10] >= aAlm_HH_Lim[10] THEN
        aAlm_TimerHH_s[10] := aAlm_TimerHH_s[10] + rTs;
        IF aAlm_TimerHH_s[10] >= aAlm_DebounceOn_s[10] THEN
            aAlm_TimerHH_s[10] := aAlm_DebounceOn_s[10];
            aAlm_ActiveHH[10] := TRUE;
            aAlm_Latched[10] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 10; END_IF;
        END_IF;
    ELSIF aAlm_PV[10] < (aAlm_HH_Lim[10] - aAlm_Hyst[10]) THEN
        aAlm_TimerHH_s[10] := 0.0;
        aAlm_ActiveHH[10] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[10] >= aAlm_H_Lim[10] THEN
        aAlm_TimerH_s[10] := aAlm_TimerH_s[10] + rTs;
        IF aAlm_TimerH_s[10] >= aAlm_DebounceOn_s[10] THEN
            aAlm_TimerH_s[10] := aAlm_DebounceOn_s[10];
            aAlm_ActiveH[10] := TRUE;
            aAlm_Latched[10] := TRUE;
        END_IF;
    ELSIF aAlm_PV[10] < (aAlm_H_Lim[10] - aAlm_Hyst[10]) THEN
        aAlm_TimerH_s[10] := 0.0;
        aAlm_ActiveH[10] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[10] <= aAlm_L_Lim[10] THEN
        aAlm_TimerL_s[10] := aAlm_TimerL_s[10] + rTs;
        IF aAlm_TimerL_s[10] >= aAlm_DebounceOn_s[10] THEN
            aAlm_TimerL_s[10] := aAlm_DebounceOn_s[10];
            aAlm_ActiveL[10] := TRUE;
            aAlm_Latched[10] := TRUE;
        END_IF;
    ELSIF aAlm_PV[10] > (aAlm_L_Lim[10] + aAlm_Hyst[10]) THEN
        aAlm_TimerL_s[10] := 0.0;
        aAlm_ActiveL[10] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[10] <= aAlm_LL_Lim[10] THEN
        aAlm_TimerLL_s[10] := aAlm_TimerLL_s[10] + rTs;
        IF aAlm_TimerLL_s[10] >= aAlm_DebounceOn_s[10] THEN
            aAlm_TimerLL_s[10] := aAlm_DebounceOn_s[10];
            aAlm_ActiveLL[10] := TRUE;
            aAlm_Latched[10] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 10; END_IF;
        END_IF;
    ELSIF aAlm_PV[10] > (aAlm_LL_Lim[10] + aAlm_Hyst[10]) THEN
        aAlm_TimerLL_s[10] := 0.0;
        aAlm_ActiveLL[10] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[10] := 0.0; aAlm_TimerH_s[10] := 0.0;
    aAlm_TimerL_s[10] := 0.0;  aAlm_TimerLL_s[10] := 0.0;
    aAlm_ActiveHH[10] := FALSE; aAlm_ActiveH[10] := FALSE;
    aAlm_ActiveL[10] := FALSE;  aAlm_ActiveLL[10] := FALSE;
END_IF;

IF aAlm_ActiveHH[10] OR aAlm_ActiveLL[10] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[10] OR aAlm_ActiveL[10] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 11: Chiller coolant flow rate [l/min] *)
IF NOT aAlm_Suppressed[11] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[11] >= aAlm_HH_Lim[11] THEN
        aAlm_TimerHH_s[11] := aAlm_TimerHH_s[11] + rTs;
        IF aAlm_TimerHH_s[11] >= aAlm_DebounceOn_s[11] THEN
            aAlm_TimerHH_s[11] := aAlm_DebounceOn_s[11];
            aAlm_ActiveHH[11] := TRUE;
            aAlm_Latched[11] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 11; END_IF;
        END_IF;
    ELSIF aAlm_PV[11] < (aAlm_HH_Lim[11] - aAlm_Hyst[11]) THEN
        aAlm_TimerHH_s[11] := 0.0;
        aAlm_ActiveHH[11] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[11] >= aAlm_H_Lim[11] THEN
        aAlm_TimerH_s[11] := aAlm_TimerH_s[11] + rTs;
        IF aAlm_TimerH_s[11] >= aAlm_DebounceOn_s[11] THEN
            aAlm_TimerH_s[11] := aAlm_DebounceOn_s[11];
            aAlm_ActiveH[11] := TRUE;
            aAlm_Latched[11] := TRUE;
        END_IF;
    ELSIF aAlm_PV[11] < (aAlm_H_Lim[11] - aAlm_Hyst[11]) THEN
        aAlm_TimerH_s[11] := 0.0;
        aAlm_ActiveH[11] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[11] <= aAlm_L_Lim[11] THEN
        aAlm_TimerL_s[11] := aAlm_TimerL_s[11] + rTs;
        IF aAlm_TimerL_s[11] >= aAlm_DebounceOn_s[11] THEN
            aAlm_TimerL_s[11] := aAlm_DebounceOn_s[11];
            aAlm_ActiveL[11] := TRUE;
            aAlm_Latched[11] := TRUE;
        END_IF;
    ELSIF aAlm_PV[11] > (aAlm_L_Lim[11] + aAlm_Hyst[11]) THEN
        aAlm_TimerL_s[11] := 0.0;
        aAlm_ActiveL[11] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[11] <= aAlm_LL_Lim[11] THEN
        aAlm_TimerLL_s[11] := aAlm_TimerLL_s[11] + rTs;
        IF aAlm_TimerLL_s[11] >= aAlm_DebounceOn_s[11] THEN
            aAlm_TimerLL_s[11] := aAlm_DebounceOn_s[11];
            aAlm_ActiveLL[11] := TRUE;
            aAlm_Latched[11] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 11; END_IF;
        END_IF;
    ELSIF aAlm_PV[11] > (aAlm_LL_Lim[11] + aAlm_Hyst[11]) THEN
        aAlm_TimerLL_s[11] := 0.0;
        aAlm_ActiveLL[11] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[11] := 0.0; aAlm_TimerH_s[11] := 0.0;
    aAlm_TimerL_s[11] := 0.0;  aAlm_TimerLL_s[11] := 0.0;
    aAlm_ActiveHH[11] := FALSE; aAlm_ActiveH[11] := FALSE;
    aAlm_ActiveL[11] := FALSE;  aAlm_ActiveLL[11] := FALSE;
END_IF;

IF aAlm_ActiveHH[11] OR aAlm_ActiveLL[11] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[11] OR aAlm_ActiveL[11] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 12: Triangulation stripped copper length [mm] *)
IF NOT aAlm_Suppressed[12] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[12] >= aAlm_HH_Lim[12] THEN
        aAlm_TimerHH_s[12] := aAlm_TimerHH_s[12] + rTs;
        IF aAlm_TimerHH_s[12] >= aAlm_DebounceOn_s[12] THEN
            aAlm_TimerHH_s[12] := aAlm_DebounceOn_s[12];
            aAlm_ActiveHH[12] := TRUE;
            aAlm_Latched[12] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 12; END_IF;
        END_IF;
    ELSIF aAlm_PV[12] < (aAlm_HH_Lim[12] - aAlm_Hyst[12]) THEN
        aAlm_TimerHH_s[12] := 0.0;
        aAlm_ActiveHH[12] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[12] >= aAlm_H_Lim[12] THEN
        aAlm_TimerH_s[12] := aAlm_TimerH_s[12] + rTs;
        IF aAlm_TimerH_s[12] >= aAlm_DebounceOn_s[12] THEN
            aAlm_TimerH_s[12] := aAlm_DebounceOn_s[12];
            aAlm_ActiveH[12] := TRUE;
            aAlm_Latched[12] := TRUE;
        END_IF;
    ELSIF aAlm_PV[12] < (aAlm_H_Lim[12] - aAlm_Hyst[12]) THEN
        aAlm_TimerH_s[12] := 0.0;
        aAlm_ActiveH[12] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[12] <= aAlm_L_Lim[12] THEN
        aAlm_TimerL_s[12] := aAlm_TimerL_s[12] + rTs;
        IF aAlm_TimerL_s[12] >= aAlm_DebounceOn_s[12] THEN
            aAlm_TimerL_s[12] := aAlm_DebounceOn_s[12];
            aAlm_ActiveL[12] := TRUE;
            aAlm_Latched[12] := TRUE;
        END_IF;
    ELSIF aAlm_PV[12] > (aAlm_L_Lim[12] + aAlm_Hyst[12]) THEN
        aAlm_TimerL_s[12] := 0.0;
        aAlm_ActiveL[12] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[12] <= aAlm_LL_Lim[12] THEN
        aAlm_TimerLL_s[12] := aAlm_TimerLL_s[12] + rTs;
        IF aAlm_TimerLL_s[12] >= aAlm_DebounceOn_s[12] THEN
            aAlm_TimerLL_s[12] := aAlm_DebounceOn_s[12];
            aAlm_ActiveLL[12] := TRUE;
            aAlm_Latched[12] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 12; END_IF;
        END_IF;
    ELSIF aAlm_PV[12] > (aAlm_LL_Lim[12] + aAlm_Hyst[12]) THEN
        aAlm_TimerLL_s[12] := 0.0;
        aAlm_ActiveLL[12] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[12] := 0.0; aAlm_TimerH_s[12] := 0.0;
    aAlm_TimerL_s[12] := 0.0;  aAlm_TimerLL_s[12] := 0.0;
    aAlm_ActiveHH[12] := FALSE; aAlm_ActiveH[12] := FALSE;
    aAlm_ActiveL[12] := FALSE;  aAlm_ActiveLL[12] := FALSE;
END_IF;

IF aAlm_ActiveHH[12] OR aAlm_ActiveLL[12] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[12] OR aAlm_ActiveL[12] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 13: UV fluorescence copper residue index [%] *)
IF NOT aAlm_Suppressed[13] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[13] >= aAlm_HH_Lim[13] THEN
        aAlm_TimerHH_s[13] := aAlm_TimerHH_s[13] + rTs;
        IF aAlm_TimerHH_s[13] >= aAlm_DebounceOn_s[13] THEN
            aAlm_TimerHH_s[13] := aAlm_DebounceOn_s[13];
            aAlm_ActiveHH[13] := TRUE;
            aAlm_Latched[13] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 13; END_IF;
        END_IF;
    ELSIF aAlm_PV[13] < (aAlm_HH_Lim[13] - aAlm_Hyst[13]) THEN
        aAlm_TimerHH_s[13] := 0.0;
        aAlm_ActiveHH[13] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[13] >= aAlm_H_Lim[13] THEN
        aAlm_TimerH_s[13] := aAlm_TimerH_s[13] + rTs;
        IF aAlm_TimerH_s[13] >= aAlm_DebounceOn_s[13] THEN
            aAlm_TimerH_s[13] := aAlm_DebounceOn_s[13];
            aAlm_ActiveH[13] := TRUE;
            aAlm_Latched[13] := TRUE;
        END_IF;
    ELSIF aAlm_PV[13] < (aAlm_H_Lim[13] - aAlm_Hyst[13]) THEN
        aAlm_TimerH_s[13] := 0.0;
        aAlm_ActiveH[13] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[13] <= aAlm_L_Lim[13] THEN
        aAlm_TimerL_s[13] := aAlm_TimerL_s[13] + rTs;
        IF aAlm_TimerL_s[13] >= aAlm_DebounceOn_s[13] THEN
            aAlm_TimerL_s[13] := aAlm_DebounceOn_s[13];
            aAlm_ActiveL[13] := TRUE;
            aAlm_Latched[13] := TRUE;
        END_IF;
    ELSIF aAlm_PV[13] > (aAlm_L_Lim[13] + aAlm_Hyst[13]) THEN
        aAlm_TimerL_s[13] := 0.0;
        aAlm_ActiveL[13] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[13] <= aAlm_LL_Lim[13] THEN
        aAlm_TimerLL_s[13] := aAlm_TimerLL_s[13] + rTs;
        IF aAlm_TimerLL_s[13] >= aAlm_DebounceOn_s[13] THEN
            aAlm_TimerLL_s[13] := aAlm_DebounceOn_s[13];
            aAlm_ActiveLL[13] := TRUE;
            aAlm_Latched[13] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 13; END_IF;
        END_IF;
    ELSIF aAlm_PV[13] > (aAlm_LL_Lim[13] + aAlm_Hyst[13]) THEN
        aAlm_TimerLL_s[13] := 0.0;
        aAlm_ActiveLL[13] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[13] := 0.0; aAlm_TimerH_s[13] := 0.0;
    aAlm_TimerL_s[13] := 0.0;  aAlm_TimerLL_s[13] := 0.0;
    aAlm_ActiveHH[13] := FALSE; aAlm_ActiveH[13] := FALSE;
    aAlm_ActiveL[13] := FALSE;  aAlm_ActiveLL[13] := FALSE;
END_IF;

IF aAlm_ActiveHH[13] OR aAlm_ActiveLL[13] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[13] OR aAlm_ActiveL[13] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 14: Weld seam tangential pin gap [um] *)
IF NOT aAlm_Suppressed[14] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[14] >= aAlm_HH_Lim[14] THEN
        aAlm_TimerHH_s[14] := aAlm_TimerHH_s[14] + rTs;
        IF aAlm_TimerHH_s[14] >= aAlm_DebounceOn_s[14] THEN
            aAlm_TimerHH_s[14] := aAlm_DebounceOn_s[14];
            aAlm_ActiveHH[14] := TRUE;
            aAlm_Latched[14] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 14; END_IF;
        END_IF;
    ELSIF aAlm_PV[14] < (aAlm_HH_Lim[14] - aAlm_Hyst[14]) THEN
        aAlm_TimerHH_s[14] := 0.0;
        aAlm_ActiveHH[14] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[14] >= aAlm_H_Lim[14] THEN
        aAlm_TimerH_s[14] := aAlm_TimerH_s[14] + rTs;
        IF aAlm_TimerH_s[14] >= aAlm_DebounceOn_s[14] THEN
            aAlm_TimerH_s[14] := aAlm_DebounceOn_s[14];
            aAlm_ActiveH[14] := TRUE;
            aAlm_Latched[14] := TRUE;
        END_IF;
    ELSIF aAlm_PV[14] < (aAlm_H_Lim[14] - aAlm_Hyst[14]) THEN
        aAlm_TimerH_s[14] := 0.0;
        aAlm_ActiveH[14] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[14] <= aAlm_L_Lim[14] THEN
        aAlm_TimerL_s[14] := aAlm_TimerL_s[14] + rTs;
        IF aAlm_TimerL_s[14] >= aAlm_DebounceOn_s[14] THEN
            aAlm_TimerL_s[14] := aAlm_DebounceOn_s[14];
            aAlm_ActiveL[14] := TRUE;
            aAlm_Latched[14] := TRUE;
        END_IF;
    ELSIF aAlm_PV[14] > (aAlm_L_Lim[14] + aAlm_Hyst[14]) THEN
        aAlm_TimerL_s[14] := 0.0;
        aAlm_ActiveL[14] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[14] <= aAlm_LL_Lim[14] THEN
        aAlm_TimerLL_s[14] := aAlm_TimerLL_s[14] + rTs;
        IF aAlm_TimerLL_s[14] >= aAlm_DebounceOn_s[14] THEN
            aAlm_TimerLL_s[14] := aAlm_DebounceOn_s[14];
            aAlm_ActiveLL[14] := TRUE;
            aAlm_Latched[14] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 14; END_IF;
        END_IF;
    ELSIF aAlm_PV[14] > (aAlm_LL_Lim[14] + aAlm_Hyst[14]) THEN
        aAlm_TimerLL_s[14] := 0.0;
        aAlm_ActiveLL[14] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[14] := 0.0; aAlm_TimerH_s[14] := 0.0;
    aAlm_TimerL_s[14] := 0.0;  aAlm_TimerLL_s[14] := 0.0;
    aAlm_ActiveHH[14] := FALSE; aAlm_ActiveH[14] := FALSE;
    aAlm_ActiveL[14] := FALSE;  aAlm_ActiveLL[14] := FALSE;
END_IF;

IF aAlm_ActiveHH[14] OR aAlm_ActiveLL[14] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[14] OR aAlm_ActiveL[14] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 15: Pin-tip Z coplanarity error [um] *)
IF NOT aAlm_Suppressed[15] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[15] >= aAlm_HH_Lim[15] THEN
        aAlm_TimerHH_s[15] := aAlm_TimerHH_s[15] + rTs;
        IF aAlm_TimerHH_s[15] >= aAlm_DebounceOn_s[15] THEN
            aAlm_TimerHH_s[15] := aAlm_DebounceOn_s[15];
            aAlm_ActiveHH[15] := TRUE;
            aAlm_Latched[15] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 15; END_IF;
        END_IF;
    ELSIF aAlm_PV[15] < (aAlm_HH_Lim[15] - aAlm_Hyst[15]) THEN
        aAlm_TimerHH_s[15] := 0.0;
        aAlm_ActiveHH[15] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[15] >= aAlm_H_Lim[15] THEN
        aAlm_TimerH_s[15] := aAlm_TimerH_s[15] + rTs;
        IF aAlm_TimerH_s[15] >= aAlm_DebounceOn_s[15] THEN
            aAlm_TimerH_s[15] := aAlm_DebounceOn_s[15];
            aAlm_ActiveH[15] := TRUE;
            aAlm_Latched[15] := TRUE;
        END_IF;
    ELSIF aAlm_PV[15] < (aAlm_H_Lim[15] - aAlm_Hyst[15]) THEN
        aAlm_TimerH_s[15] := 0.0;
        aAlm_ActiveH[15] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[15] <= aAlm_L_Lim[15] THEN
        aAlm_TimerL_s[15] := aAlm_TimerL_s[15] + rTs;
        IF aAlm_TimerL_s[15] >= aAlm_DebounceOn_s[15] THEN
            aAlm_TimerL_s[15] := aAlm_DebounceOn_s[15];
            aAlm_ActiveL[15] := TRUE;
            aAlm_Latched[15] := TRUE;
        END_IF;
    ELSIF aAlm_PV[15] > (aAlm_L_Lim[15] + aAlm_Hyst[15]) THEN
        aAlm_TimerL_s[15] := 0.0;
        aAlm_ActiveL[15] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[15] <= aAlm_LL_Lim[15] THEN
        aAlm_TimerLL_s[15] := aAlm_TimerLL_s[15] + rTs;
        IF aAlm_TimerLL_s[15] >= aAlm_DebounceOn_s[15] THEN
            aAlm_TimerLL_s[15] := aAlm_DebounceOn_s[15];
            aAlm_ActiveLL[15] := TRUE;
            aAlm_Latched[15] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 15; END_IF;
        END_IF;
    ELSIF aAlm_PV[15] > (aAlm_LL_Lim[15] + aAlm_Hyst[15]) THEN
        aAlm_TimerLL_s[15] := 0.0;
        aAlm_ActiveLL[15] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[15] := 0.0; aAlm_TimerH_s[15] := 0.0;
    aAlm_TimerL_s[15] := 0.0;  aAlm_TimerLL_s[15] := 0.0;
    aAlm_ActiveHH[15] := FALSE; aAlm_ActiveH[15] := FALSE;
    aAlm_ActiveL[15] := FALSE;  aAlm_ActiveLL[15] := FALSE;
END_IF;

IF aAlm_ActiveHH[15] OR aAlm_ActiveLL[15] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[15] OR aAlm_ActiveL[15] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 16: Stage-1 approach insertion force [kN] *)
IF NOT aAlm_Suppressed[16] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[16] >= aAlm_HH_Lim[16] THEN
        aAlm_TimerHH_s[16] := aAlm_TimerHH_s[16] + rTs;
        IF aAlm_TimerHH_s[16] >= aAlm_DebounceOn_s[16] THEN
            aAlm_TimerHH_s[16] := aAlm_DebounceOn_s[16];
            aAlm_ActiveHH[16] := TRUE;
            aAlm_Latched[16] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 16; END_IF;
        END_IF;
    ELSIF aAlm_PV[16] < (aAlm_HH_Lim[16] - aAlm_Hyst[16]) THEN
        aAlm_TimerHH_s[16] := 0.0;
        aAlm_ActiveHH[16] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[16] >= aAlm_H_Lim[16] THEN
        aAlm_TimerH_s[16] := aAlm_TimerH_s[16] + rTs;
        IF aAlm_TimerH_s[16] >= aAlm_DebounceOn_s[16] THEN
            aAlm_TimerH_s[16] := aAlm_DebounceOn_s[16];
            aAlm_ActiveH[16] := TRUE;
            aAlm_Latched[16] := TRUE;
        END_IF;
    ELSIF aAlm_PV[16] < (aAlm_H_Lim[16] - aAlm_Hyst[16]) THEN
        aAlm_TimerH_s[16] := 0.0;
        aAlm_ActiveH[16] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[16] <= aAlm_L_Lim[16] THEN
        aAlm_TimerL_s[16] := aAlm_TimerL_s[16] + rTs;
        IF aAlm_TimerL_s[16] >= aAlm_DebounceOn_s[16] THEN
            aAlm_TimerL_s[16] := aAlm_DebounceOn_s[16];
            aAlm_ActiveL[16] := TRUE;
            aAlm_Latched[16] := TRUE;
        END_IF;
    ELSIF aAlm_PV[16] > (aAlm_L_Lim[16] + aAlm_Hyst[16]) THEN
        aAlm_TimerL_s[16] := 0.0;
        aAlm_ActiveL[16] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[16] <= aAlm_LL_Lim[16] THEN
        aAlm_TimerLL_s[16] := aAlm_TimerLL_s[16] + rTs;
        IF aAlm_TimerLL_s[16] >= aAlm_DebounceOn_s[16] THEN
            aAlm_TimerLL_s[16] := aAlm_DebounceOn_s[16];
            aAlm_ActiveLL[16] := TRUE;
            aAlm_Latched[16] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 16; END_IF;
        END_IF;
    ELSIF aAlm_PV[16] > (aAlm_LL_Lim[16] + aAlm_Hyst[16]) THEN
        aAlm_TimerLL_s[16] := 0.0;
        aAlm_ActiveLL[16] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[16] := 0.0; aAlm_TimerH_s[16] := 0.0;
    aAlm_TimerL_s[16] := 0.0;  aAlm_TimerLL_s[16] := 0.0;
    aAlm_ActiveHH[16] := FALSE; aAlm_ActiveH[16] := FALSE;
    aAlm_ActiveL[16] := FALSE;  aAlm_ActiveLL[16] := FALSE;
END_IF;

IF aAlm_ActiveHH[16] OR aAlm_ActiveLL[16] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[16] OR aAlm_ActiveL[16] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 17: Stage-2 high-force 80 kN insertion peak [kN] *)
IF NOT aAlm_Suppressed[17] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[17] >= aAlm_HH_Lim[17] THEN
        aAlm_TimerHH_s[17] := aAlm_TimerHH_s[17] + rTs;
        IF aAlm_TimerHH_s[17] >= aAlm_DebounceOn_s[17] THEN
            aAlm_TimerHH_s[17] := aAlm_DebounceOn_s[17];
            aAlm_ActiveHH[17] := TRUE;
            aAlm_Latched[17] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 17; END_IF;
        END_IF;
    ELSIF aAlm_PV[17] < (aAlm_HH_Lim[17] - aAlm_Hyst[17]) THEN
        aAlm_TimerHH_s[17] := 0.0;
        aAlm_ActiveHH[17] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[17] >= aAlm_H_Lim[17] THEN
        aAlm_TimerH_s[17] := aAlm_TimerH_s[17] + rTs;
        IF aAlm_TimerH_s[17] >= aAlm_DebounceOn_s[17] THEN
            aAlm_TimerH_s[17] := aAlm_DebounceOn_s[17];
            aAlm_ActiveH[17] := TRUE;
            aAlm_Latched[17] := TRUE;
        END_IF;
    ELSIF aAlm_PV[17] < (aAlm_H_Lim[17] - aAlm_Hyst[17]) THEN
        aAlm_TimerH_s[17] := 0.0;
        aAlm_ActiveH[17] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[17] <= aAlm_L_Lim[17] THEN
        aAlm_TimerL_s[17] := aAlm_TimerL_s[17] + rTs;
        IF aAlm_TimerL_s[17] >= aAlm_DebounceOn_s[17] THEN
            aAlm_TimerL_s[17] := aAlm_DebounceOn_s[17];
            aAlm_ActiveL[17] := TRUE;
            aAlm_Latched[17] := TRUE;
        END_IF;
    ELSIF aAlm_PV[17] > (aAlm_L_Lim[17] + aAlm_Hyst[17]) THEN
        aAlm_TimerL_s[17] := 0.0;
        aAlm_ActiveL[17] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[17] <= aAlm_LL_Lim[17] THEN
        aAlm_TimerLL_s[17] := aAlm_TimerLL_s[17] + rTs;
        IF aAlm_TimerLL_s[17] >= aAlm_DebounceOn_s[17] THEN
            aAlm_TimerLL_s[17] := aAlm_DebounceOn_s[17];
            aAlm_ActiveLL[17] := TRUE;
            aAlm_Latched[17] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 17; END_IF;
        END_IF;
    ELSIF aAlm_PV[17] > (aAlm_LL_Lim[17] + aAlm_Hyst[17]) THEN
        aAlm_TimerLL_s[17] := 0.0;
        aAlm_ActiveLL[17] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[17] := 0.0; aAlm_TimerH_s[17] := 0.0;
    aAlm_TimerL_s[17] := 0.0;  aAlm_TimerLL_s[17] := 0.0;
    aAlm_ActiveHH[17] := FALSE; aAlm_ActiveH[17] := FALSE;
    aAlm_ActiveL[17] := FALSE;  aAlm_ActiveLL[17] := FALSE;
END_IF;

IF aAlm_ActiveHH[17] OR aAlm_ActiveLL[17] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[17] OR aAlm_ActiveL[17] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 18: Slot-liner insertion contact stiffness [kN/mm] *)
IF NOT aAlm_Suppressed[18] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[18] >= aAlm_HH_Lim[18] THEN
        aAlm_TimerHH_s[18] := aAlm_TimerHH_s[18] + rTs;
        IF aAlm_TimerHH_s[18] >= aAlm_DebounceOn_s[18] THEN
            aAlm_TimerHH_s[18] := aAlm_DebounceOn_s[18];
            aAlm_ActiveHH[18] := TRUE;
            aAlm_Latched[18] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 18; END_IF;
        END_IF;
    ELSIF aAlm_PV[18] < (aAlm_HH_Lim[18] - aAlm_Hyst[18]) THEN
        aAlm_TimerHH_s[18] := 0.0;
        aAlm_ActiveHH[18] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[18] >= aAlm_H_Lim[18] THEN
        aAlm_TimerH_s[18] := aAlm_TimerH_s[18] + rTs;
        IF aAlm_TimerH_s[18] >= aAlm_DebounceOn_s[18] THEN
            aAlm_TimerH_s[18] := aAlm_DebounceOn_s[18];
            aAlm_ActiveH[18] := TRUE;
            aAlm_Latched[18] := TRUE;
        END_IF;
    ELSIF aAlm_PV[18] < (aAlm_H_Lim[18] - aAlm_Hyst[18]) THEN
        aAlm_TimerH_s[18] := 0.0;
        aAlm_ActiveH[18] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[18] <= aAlm_L_Lim[18] THEN
        aAlm_TimerL_s[18] := aAlm_TimerL_s[18] + rTs;
        IF aAlm_TimerL_s[18] >= aAlm_DebounceOn_s[18] THEN
            aAlm_TimerL_s[18] := aAlm_DebounceOn_s[18];
            aAlm_ActiveL[18] := TRUE;
            aAlm_Latched[18] := TRUE;
        END_IF;
    ELSIF aAlm_PV[18] > (aAlm_L_Lim[18] + aAlm_Hyst[18]) THEN
        aAlm_TimerL_s[18] := 0.0;
        aAlm_ActiveL[18] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[18] <= aAlm_LL_Lim[18] THEN
        aAlm_TimerLL_s[18] := aAlm_TimerLL_s[18] + rTs;
        IF aAlm_TimerLL_s[18] >= aAlm_DebounceOn_s[18] THEN
            aAlm_TimerLL_s[18] := aAlm_DebounceOn_s[18];
            aAlm_ActiveLL[18] := TRUE;
            aAlm_Latched[18] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 18; END_IF;
        END_IF;
    ELSIF aAlm_PV[18] > (aAlm_LL_Lim[18] + aAlm_Hyst[18]) THEN
        aAlm_TimerLL_s[18] := 0.0;
        aAlm_ActiveLL[18] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[18] := 0.0; aAlm_TimerH_s[18] := 0.0;
    aAlm_TimerL_s[18] := 0.0;  aAlm_TimerLL_s[18] := 0.0;
    aAlm_ActiveHH[18] := FALSE; aAlm_ActiveH[18] := FALSE;
    aAlm_ActiveL[18] := FALSE;  aAlm_ActiveLL[18] := FALSE;
END_IF;

IF aAlm_ActiveHH[18] OR aAlm_ActiveLL[18] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[18] OR aAlm_ActiveL[18] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 19: 80 kN insertion press ram position [mm] *)
IF NOT aAlm_Suppressed[19] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[19] >= aAlm_HH_Lim[19] THEN
        aAlm_TimerHH_s[19] := aAlm_TimerHH_s[19] + rTs;
        IF aAlm_TimerHH_s[19] >= aAlm_DebounceOn_s[19] THEN
            aAlm_TimerHH_s[19] := aAlm_DebounceOn_s[19];
            aAlm_ActiveHH[19] := TRUE;
            aAlm_Latched[19] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 19; END_IF;
        END_IF;
    ELSIF aAlm_PV[19] < (aAlm_HH_Lim[19] - aAlm_Hyst[19]) THEN
        aAlm_TimerHH_s[19] := 0.0;
        aAlm_ActiveHH[19] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[19] >= aAlm_H_Lim[19] THEN
        aAlm_TimerH_s[19] := aAlm_TimerH_s[19] + rTs;
        IF aAlm_TimerH_s[19] >= aAlm_DebounceOn_s[19] THEN
            aAlm_TimerH_s[19] := aAlm_DebounceOn_s[19];
            aAlm_ActiveH[19] := TRUE;
            aAlm_Latched[19] := TRUE;
        END_IF;
    ELSIF aAlm_PV[19] < (aAlm_H_Lim[19] - aAlm_Hyst[19]) THEN
        aAlm_TimerH_s[19] := 0.0;
        aAlm_ActiveH[19] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[19] <= aAlm_L_Lim[19] THEN
        aAlm_TimerL_s[19] := aAlm_TimerL_s[19] + rTs;
        IF aAlm_TimerL_s[19] >= aAlm_DebounceOn_s[19] THEN
            aAlm_TimerL_s[19] := aAlm_DebounceOn_s[19];
            aAlm_ActiveL[19] := TRUE;
            aAlm_Latched[19] := TRUE;
        END_IF;
    ELSIF aAlm_PV[19] > (aAlm_L_Lim[19] + aAlm_Hyst[19]) THEN
        aAlm_TimerL_s[19] := 0.0;
        aAlm_ActiveL[19] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[19] <= aAlm_LL_Lim[19] THEN
        aAlm_TimerLL_s[19] := aAlm_TimerLL_s[19] + rTs;
        IF aAlm_TimerLL_s[19] >= aAlm_DebounceOn_s[19] THEN
            aAlm_TimerLL_s[19] := aAlm_DebounceOn_s[19];
            aAlm_ActiveLL[19] := TRUE;
            aAlm_Latched[19] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 19; END_IF;
        END_IF;
    ELSIF aAlm_PV[19] > (aAlm_LL_Lim[19] + aAlm_Hyst[19]) THEN
        aAlm_TimerLL_s[19] := 0.0;
        aAlm_ActiveLL[19] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[19] := 0.0; aAlm_TimerH_s[19] := 0.0;
    aAlm_TimerL_s[19] := 0.0;  aAlm_TimerLL_s[19] := 0.0;
    aAlm_ActiveHH[19] := FALSE; aAlm_ActiveH[19] := FALSE;
    aAlm_ActiveL[19] := FALSE;  aAlm_ActiveLL[19] := FALSE;
END_IF;

IF aAlm_ActiveHH[19] OR aAlm_ActiveLL[19] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[19] OR aAlm_ActiveL[19] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 20: 48-slot rotary basket angular runout [um] *)
IF NOT aAlm_Suppressed[20] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[20] >= aAlm_HH_Lim[20] THEN
        aAlm_TimerHH_s[20] := aAlm_TimerHH_s[20] + rTs;
        IF aAlm_TimerHH_s[20] >= aAlm_DebounceOn_s[20] THEN
            aAlm_TimerHH_s[20] := aAlm_DebounceOn_s[20];
            aAlm_ActiveHH[20] := TRUE;
            aAlm_Latched[20] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 20; END_IF;
        END_IF;
    ELSIF aAlm_PV[20] < (aAlm_HH_Lim[20] - aAlm_Hyst[20]) THEN
        aAlm_TimerHH_s[20] := 0.0;
        aAlm_ActiveHH[20] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[20] >= aAlm_H_Lim[20] THEN
        aAlm_TimerH_s[20] := aAlm_TimerH_s[20] + rTs;
        IF aAlm_TimerH_s[20] >= aAlm_DebounceOn_s[20] THEN
            aAlm_TimerH_s[20] := aAlm_DebounceOn_s[20];
            aAlm_ActiveH[20] := TRUE;
            aAlm_Latched[20] := TRUE;
        END_IF;
    ELSIF aAlm_PV[20] < (aAlm_H_Lim[20] - aAlm_Hyst[20]) THEN
        aAlm_TimerH_s[20] := 0.0;
        aAlm_ActiveH[20] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[20] <= aAlm_L_Lim[20] THEN
        aAlm_TimerL_s[20] := aAlm_TimerL_s[20] + rTs;
        IF aAlm_TimerL_s[20] >= aAlm_DebounceOn_s[20] THEN
            aAlm_TimerL_s[20] := aAlm_DebounceOn_s[20];
            aAlm_ActiveL[20] := TRUE;
            aAlm_Latched[20] := TRUE;
        END_IF;
    ELSIF aAlm_PV[20] > (aAlm_L_Lim[20] + aAlm_Hyst[20]) THEN
        aAlm_TimerL_s[20] := 0.0;
        aAlm_ActiveL[20] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[20] <= aAlm_LL_Lim[20] THEN
        aAlm_TimerLL_s[20] := aAlm_TimerLL_s[20] + rTs;
        IF aAlm_TimerLL_s[20] >= aAlm_DebounceOn_s[20] THEN
            aAlm_TimerLL_s[20] := aAlm_DebounceOn_s[20];
            aAlm_ActiveLL[20] := TRUE;
            aAlm_Latched[20] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 20; END_IF;
        END_IF;
    ELSIF aAlm_PV[20] > (aAlm_LL_Lim[20] + aAlm_Hyst[20]) THEN
        aAlm_TimerLL_s[20] := 0.0;
        aAlm_ActiveLL[20] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[20] := 0.0; aAlm_TimerH_s[20] := 0.0;
    aAlm_TimerL_s[20] := 0.0;  aAlm_TimerLL_s[20] := 0.0;
    aAlm_ActiveHH[20] := FALSE; aAlm_ActiveH[20] := FALSE;
    aAlm_ActiveL[20] := FALSE;  aAlm_ActiveLL[20] := FALSE;
END_IF;

IF aAlm_ActiveHH[20] OR aAlm_ActiveLL[20] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[20] OR aAlm_ActiveL[20] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 21: Laser optics dry-air relative humidity [%] *)
IF NOT aAlm_Suppressed[21] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[21] >= aAlm_HH_Lim[21] THEN
        aAlm_TimerHH_s[21] := aAlm_TimerHH_s[21] + rTs;
        IF aAlm_TimerHH_s[21] >= aAlm_DebounceOn_s[21] THEN
            aAlm_TimerHH_s[21] := aAlm_DebounceOn_s[21];
            aAlm_ActiveHH[21] := TRUE;
            aAlm_Latched[21] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 21; END_IF;
        END_IF;
    ELSIF aAlm_PV[21] < (aAlm_HH_Lim[21] - aAlm_Hyst[21]) THEN
        aAlm_TimerHH_s[21] := 0.0;
        aAlm_ActiveHH[21] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[21] >= aAlm_H_Lim[21] THEN
        aAlm_TimerH_s[21] := aAlm_TimerH_s[21] + rTs;
        IF aAlm_TimerH_s[21] >= aAlm_DebounceOn_s[21] THEN
            aAlm_TimerH_s[21] := aAlm_DebounceOn_s[21];
            aAlm_ActiveH[21] := TRUE;
            aAlm_Latched[21] := TRUE;
        END_IF;
    ELSIF aAlm_PV[21] < (aAlm_H_Lim[21] - aAlm_Hyst[21]) THEN
        aAlm_TimerH_s[21] := 0.0;
        aAlm_ActiveH[21] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[21] <= aAlm_L_Lim[21] THEN
        aAlm_TimerL_s[21] := aAlm_TimerL_s[21] + rTs;
        IF aAlm_TimerL_s[21] >= aAlm_DebounceOn_s[21] THEN
            aAlm_TimerL_s[21] := aAlm_DebounceOn_s[21];
            aAlm_ActiveL[21] := TRUE;
            aAlm_Latched[21] := TRUE;
        END_IF;
    ELSIF aAlm_PV[21] > (aAlm_L_Lim[21] + aAlm_Hyst[21]) THEN
        aAlm_TimerL_s[21] := 0.0;
        aAlm_ActiveL[21] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[21] <= aAlm_LL_Lim[21] THEN
        aAlm_TimerLL_s[21] := aAlm_TimerLL_s[21] + rTs;
        IF aAlm_TimerLL_s[21] >= aAlm_DebounceOn_s[21] THEN
            aAlm_TimerLL_s[21] := aAlm_DebounceOn_s[21];
            aAlm_ActiveLL[21] := TRUE;
            aAlm_Latched[21] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 21; END_IF;
        END_IF;
    ELSIF aAlm_PV[21] > (aAlm_LL_Lim[21] + aAlm_Hyst[21]) THEN
        aAlm_TimerLL_s[21] := 0.0;
        aAlm_ActiveLL[21] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[21] := 0.0; aAlm_TimerH_s[21] := 0.0;
    aAlm_TimerL_s[21] := 0.0;  aAlm_TimerLL_s[21] := 0.0;
    aAlm_ActiveHH[21] := FALSE; aAlm_ActiveH[21] := FALSE;
    aAlm_ActiveL[21] := FALSE;  aAlm_ActiveLL[21] := FALSE;
END_IF;

IF aAlm_ActiveHH[21] OR aAlm_ActiveLL[21] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[21] OR aAlm_ActiveL[21] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 22: 2D galvo scan actuator block temp [deg C] *)
IF NOT aAlm_Suppressed[22] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[22] >= aAlm_HH_Lim[22] THEN
        aAlm_TimerHH_s[22] := aAlm_TimerHH_s[22] + rTs;
        IF aAlm_TimerHH_s[22] >= aAlm_DebounceOn_s[22] THEN
            aAlm_TimerHH_s[22] := aAlm_DebounceOn_s[22];
            aAlm_ActiveHH[22] := TRUE;
            aAlm_Latched[22] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 22; END_IF;
        END_IF;
    ELSIF aAlm_PV[22] < (aAlm_HH_Lim[22] - aAlm_Hyst[22]) THEN
        aAlm_TimerHH_s[22] := 0.0;
        aAlm_ActiveHH[22] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[22] >= aAlm_H_Lim[22] THEN
        aAlm_TimerH_s[22] := aAlm_TimerH_s[22] + rTs;
        IF aAlm_TimerH_s[22] >= aAlm_DebounceOn_s[22] THEN
            aAlm_TimerH_s[22] := aAlm_DebounceOn_s[22];
            aAlm_ActiveH[22] := TRUE;
            aAlm_Latched[22] := TRUE;
        END_IF;
    ELSIF aAlm_PV[22] < (aAlm_H_Lim[22] - aAlm_Hyst[22]) THEN
        aAlm_TimerH_s[22] := 0.0;
        aAlm_ActiveH[22] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[22] <= aAlm_L_Lim[22] THEN
        aAlm_TimerL_s[22] := aAlm_TimerL_s[22] + rTs;
        IF aAlm_TimerL_s[22] >= aAlm_DebounceOn_s[22] THEN
            aAlm_TimerL_s[22] := aAlm_DebounceOn_s[22];
            aAlm_ActiveL[22] := TRUE;
            aAlm_Latched[22] := TRUE;
        END_IF;
    ELSIF aAlm_PV[22] > (aAlm_L_Lim[22] + aAlm_Hyst[22]) THEN
        aAlm_TimerL_s[22] := 0.0;
        aAlm_ActiveL[22] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[22] <= aAlm_LL_Lim[22] THEN
        aAlm_TimerLL_s[22] := aAlm_TimerLL_s[22] + rTs;
        IF aAlm_TimerLL_s[22] >= aAlm_DebounceOn_s[22] THEN
            aAlm_TimerLL_s[22] := aAlm_DebounceOn_s[22];
            aAlm_ActiveLL[22] := TRUE;
            aAlm_Latched[22] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 22; END_IF;
        END_IF;
    ELSIF aAlm_PV[22] > (aAlm_LL_Lim[22] + aAlm_Hyst[22]) THEN
        aAlm_TimerLL_s[22] := 0.0;
        aAlm_ActiveLL[22] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[22] := 0.0; aAlm_TimerH_s[22] := 0.0;
    aAlm_TimerL_s[22] := 0.0;  aAlm_TimerLL_s[22] := 0.0;
    aAlm_ActiveHH[22] := FALSE; aAlm_ActiveH[22] := FALSE;
    aAlm_ActiveL[22] := FALSE;  aAlm_ActiveLL[22] := FALSE;
END_IF;

IF aAlm_ActiveHH[22] OR aAlm_ActiveLL[22] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[22] OR aAlm_ActiveL[22] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 23: Common servo regenerative DC bus [V] *)
IF NOT aAlm_Suppressed[23] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[23] >= aAlm_HH_Lim[23] THEN
        aAlm_TimerHH_s[23] := aAlm_TimerHH_s[23] + rTs;
        IF aAlm_TimerHH_s[23] >= aAlm_DebounceOn_s[23] THEN
            aAlm_TimerHH_s[23] := aAlm_DebounceOn_s[23];
            aAlm_ActiveHH[23] := TRUE;
            aAlm_Latched[23] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 23; END_IF;
        END_IF;
    ELSIF aAlm_PV[23] < (aAlm_HH_Lim[23] - aAlm_Hyst[23]) THEN
        aAlm_TimerHH_s[23] := 0.0;
        aAlm_ActiveHH[23] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[23] >= aAlm_H_Lim[23] THEN
        aAlm_TimerH_s[23] := aAlm_TimerH_s[23] + rTs;
        IF aAlm_TimerH_s[23] >= aAlm_DebounceOn_s[23] THEN
            aAlm_TimerH_s[23] := aAlm_DebounceOn_s[23];
            aAlm_ActiveH[23] := TRUE;
            aAlm_Latched[23] := TRUE;
        END_IF;
    ELSIF aAlm_PV[23] < (aAlm_H_Lim[23] - aAlm_Hyst[23]) THEN
        aAlm_TimerH_s[23] := 0.0;
        aAlm_ActiveH[23] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[23] <= aAlm_L_Lim[23] THEN
        aAlm_TimerL_s[23] := aAlm_TimerL_s[23] + rTs;
        IF aAlm_TimerL_s[23] >= aAlm_DebounceOn_s[23] THEN
            aAlm_TimerL_s[23] := aAlm_DebounceOn_s[23];
            aAlm_ActiveL[23] := TRUE;
            aAlm_Latched[23] := TRUE;
        END_IF;
    ELSIF aAlm_PV[23] > (aAlm_L_Lim[23] + aAlm_Hyst[23]) THEN
        aAlm_TimerL_s[23] := 0.0;
        aAlm_ActiveL[23] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[23] <= aAlm_LL_Lim[23] THEN
        aAlm_TimerLL_s[23] := aAlm_TimerLL_s[23] + rTs;
        IF aAlm_TimerLL_s[23] >= aAlm_DebounceOn_s[23] THEN
            aAlm_TimerLL_s[23] := aAlm_DebounceOn_s[23];
            aAlm_ActiveLL[23] := TRUE;
            aAlm_Latched[23] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 23; END_IF;
        END_IF;
    ELSIF aAlm_PV[23] > (aAlm_LL_Lim[23] + aAlm_Hyst[23]) THEN
        aAlm_TimerLL_s[23] := 0.0;
        aAlm_ActiveLL[23] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[23] := 0.0; aAlm_TimerH_s[23] := 0.0;
    aAlm_TimerL_s[23] := 0.0;  aAlm_TimerLL_s[23] := 0.0;
    aAlm_ActiveHH[23] := FALSE; aAlm_ActiveH[23] := FALSE;
    aAlm_ActiveL[23] := FALSE;  aAlm_ActiveLL[23] := FALSE;
END_IF;

IF aAlm_ActiveHH[23] OR aAlm_ActiveLL[23] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[23] OR aAlm_ActiveL[23] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ISA-18.2 Channel 24: Total stator cycle tact time [s] *)
IF NOT aAlm_Suppressed[24] THEN
    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[24] >= aAlm_HH_Lim[24] THEN
        aAlm_TimerHH_s[24] := aAlm_TimerHH_s[24] + rTs;
        IF aAlm_TimerHH_s[24] >= aAlm_DebounceOn_s[24] THEN
            aAlm_TimerHH_s[24] := aAlm_DebounceOn_s[24];
            aAlm_ActiveHH[24] := TRUE;
            aAlm_Latched[24] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 24; END_IF;
        END_IF;
    ELSIF aAlm_PV[24] < (aAlm_HH_Lim[24] - aAlm_Hyst[24]) THEN
        aAlm_TimerHH_s[24] := 0.0;
        aAlm_ActiveHH[24] := FALSE;
    END_IF;

    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[24] >= aAlm_H_Lim[24] THEN
        aAlm_TimerH_s[24] := aAlm_TimerH_s[24] + rTs;
        IF aAlm_TimerH_s[24] >= aAlm_DebounceOn_s[24] THEN
            aAlm_TimerH_s[24] := aAlm_DebounceOn_s[24];
            aAlm_ActiveH[24] := TRUE;
            aAlm_Latched[24] := TRUE;
        END_IF;
    ELSIF aAlm_PV[24] < (aAlm_H_Lim[24] - aAlm_Hyst[24]) THEN
        aAlm_TimerH_s[24] := 0.0;
        aAlm_ActiveH[24] := FALSE;
    END_IF;

    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[24] <= aAlm_L_Lim[24] THEN
        aAlm_TimerL_s[24] := aAlm_TimerL_s[24] + rTs;
        IF aAlm_TimerL_s[24] >= aAlm_DebounceOn_s[24] THEN
            aAlm_TimerL_s[24] := aAlm_DebounceOn_s[24];
            aAlm_ActiveL[24] := TRUE;
            aAlm_Latched[24] := TRUE;
        END_IF;
    ELSIF aAlm_PV[24] > (aAlm_L_Lim[24] + aAlm_Hyst[24]) THEN
        aAlm_TimerL_s[24] := 0.0;
        aAlm_ActiveL[24] := FALSE;
    END_IF;

    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)
    IF aAlm_PV[24] <= aAlm_LL_Lim[24] THEN
        aAlm_TimerLL_s[24] := aAlm_TimerLL_s[24] + rTs;
        IF aAlm_TimerLL_s[24] >= aAlm_DebounceOn_s[24] THEN
            aAlm_TimerLL_s[24] := aAlm_DebounceOn_s[24];
            aAlm_ActiveLL[24] := TRUE;
            aAlm_Latched[24] := TRUE;
            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := 24; END_IF;
        END_IF;
    ELSIF aAlm_PV[24] > (aAlm_LL_Lim[24] + aAlm_Hyst[24]) THEN
        aAlm_TimerLL_s[24] := 0.0;
        aAlm_ActiveLL[24] := FALSE;
    END_IF;
ELSE
    aAlm_TimerHH_s[24] := 0.0; aAlm_TimerH_s[24] := 0.0;
    aAlm_TimerL_s[24] := 0.0;  aAlm_TimerLL_s[24] := 0.0;
    aAlm_ActiveHH[24] := FALSE; aAlm_ActiveH[24] := FALSE;
    aAlm_ActiveL[24] := FALSE;  aAlm_ActiveLL[24] := FALSE;
END_IF;

IF aAlm_ActiveHH[24] OR aAlm_ActiveLL[24] THEN
    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;
ELSIF aAlm_ActiveH[24] OR aAlm_ActiveL[24] THEN
    iActiveHighAlarms := iActiveHighAlarms + 1;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e  *)
(*          DUAL-CHANNEL CROSS-MONITORING, EDM PROOFING & HARD SAFE-STATE GATE  *)
(* ============================================================================ *)

xSafetyResetEdge := xCmdSafetyReset AND (NOT xCmdSafetyResetPrev);
xCmdSafetyResetPrev := xCmdSafetyReset;

(* --- SIF-01: Dual-Channel E-Stop Mushroom Loop (20 ms Discrepancy) --- *)
IF xEStop_ChA AND xEStop_ChB THEN
    rSIF1_EStopDiscTimer_s := 0.0;
    xSIF1_EStopOK := TRUE;
ELSIF (xEStop_ChA <> xEStop_ChB) THEN
    rSIF1_EStopDiscTimer_s := rSIF1_EStopDiscTimer_s + rTs;
    IF rSIF1_EStopDiscTimer_s >= 0.020 THEN
        xSIF1_EStopOK := FALSE;
        xSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    xSIF1_EStopOK := FALSE;
    xSafetyFaultLatched := TRUE;
END_IF;

(* --- SIF-02: Class 4 CO2/Fiber Laser Enclosure Door & Beam Shutter Proofing --- *)
IF xLaserDoor_ChA AND xLaserDoor_ChB THEN
    rSIF2_LaserDoorDiscTimer_s := 0.0;
    (* Verify mechanical shutter state matches command within 80 ms *)
    IF (xLaserShutterClosed_ChA = xLaserShutterClosed_ChB) THEN
        IF (xCmdLaserShutterOpen AND (NOT xLaserShutterClosed_ChA)) OR ((NOT xCmdLaserShutterOpen) AND xLaserShutterClosed_ChA) THEN
            rSIF2_ShutterDiscTimer_s := 0.0;
            xSIF2_LaserZoneOK := TRUE;
        ELSE
            rSIF2_ShutterDiscTimer_s := rSIF2_ShutterDiscTimer_s + rTs;
            IF rSIF2_ShutterDiscTimer_s >= 0.080 THEN
                xSIF2_LaserZoneOK := FALSE;
                xSafetyFaultLatched := TRUE;
            END_IF;
        END_IF;
    ELSE
        rSIF2_ShutterDiscTimer_s := rSIF2_ShutterDiscTimer_s + rTs;
        IF rSIF2_ShutterDiscTimer_s >= 0.030 THEN
            xSIF2_LaserZoneOK := FALSE;
            xSafetyFaultLatched := TRUE;
        END_IF;
    END_IF;
ELSIF (xLaserDoor_ChA <> xLaserDoor_ChB) THEN
    rSIF2_LaserDoorDiscTimer_s := rSIF2_LaserDoorDiscTimer_s + rTs;
    IF rSIF2_LaserDoorDiscTimer_s >= 0.025 THEN
        xSIF2_LaserZoneOK := FALSE;
        xSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    xSIF2_LaserZoneOK := FALSE;
END_IF;

(* --- SIF-03: 80 kN Insertion Press Type 4 AOPD Light Curtain & Two-Hand/STO --- *)
IF xPressLightCurtain_ChA AND xPressLightCurtain_ChB THEN
    rSIF3_AOPDDiscTimer_s := 0.0;
    IF xTwoHandControl_ChA AND xTwoHandControl_ChB THEN
        rSIF3_TwoHandTimer_s := 0.0;
        xSIF3_PressZoneOK := TRUE;
    ELSIF (xTwoHandControl_ChA <> xTwoHandControl_ChB) THEN
        rSIF3_TwoHandTimer_s := rSIF3_TwoHandTimer_s + rTs;
        IF rSIF3_TwoHandTimer_s >= 0.500 THEN
            xSIF3_PressZoneOK := FALSE;
        END_IF;
    ELSE
        (* Automatic enclosed production cycle bypasses two-hand when AOPD clear *)
        IF (iPackMLState = 6) AND (NOT xCmdManualMode) THEN
            xSIF3_PressZoneOK := TRUE;
        ELSE
            xSIF3_PressZoneOK := FALSE;
        END_IF;
    END_IF;
ELSIF (xPressLightCurtain_ChA <> xPressLightCurtain_ChB) THEN
    rSIF3_AOPDDiscTimer_s := rSIF3_AOPDDiscTimer_s + rTs;
    IF rSIF3_AOPDDiscTimer_s >= 0.020 THEN
        xSIF3_PressZoneOK := FALSE;
        xSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    xSIF3_PressZoneOK := FALSE;
END_IF;

(* --- SIF-04: Fume Extraction & Explosive Polymer Particulate Safe Interlock --- *)
IF (rFumeDiffPress_Pa >= 420.0) AND (rExtractFlowMeas_m3h >= 580.0) AND (rVotedAssistPress_bar >= 3.50) THEN
    xSIF4_FumeSafeOK := TRUE;
ELSE
    xSIF4_FumeSafeOK := FALSE;
END_IF;

(* --- SIF-05: Rotary Basket Lock Pin & Zero-Speed Safe Standstill (SOS) --- *)
IF xBasketLockPinEngaged OR xZeroSpeedSafeMon OR (iPackMLState = 6) THEN
    xSIF5_BasketLockOK := TRUE;
ELSE
    xSIF5_BasketLockOK := FALSE;
END_IF;

(* --- External Device Monitoring (EDM) Contactor & Relay Feedback Proofing --- *)
IF (xSafeOut_MainPowerEnable AND xEDM_MainContactor) OR (xSafeOut_LaserEnable AND xEDM_LaserInterlockRelay) THEN
    rSIF_EDMProofTimer_s := rSIF_EDMProofTimer_s + rTs;
    IF rSIF_EDMProofTimer_s >= 0.100 THEN
        (* Welded contactor or shorted safety relay mirror contact detected *)
        xSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    rSIF_EDMProofTimer_s := 0.0;
END_IF;

(* --- Manual Cat 4 PL e Safety Latch Reset (Rising Edge Only) --- *)
IF xSafetyResetEdge THEN
    IF xSIF1_EStopOK AND xLaserDoor_ChA AND xLaserDoor_ChB AND xPressLightCurtain_ChA AND xPressLightCurtain_ChB AND
       (NOT xEDM_MainContactor) AND (NOT xEDM_LaserInterlockRelay) THEN
        xSafetyFaultLatched := FALSE;
    END_IF;
END_IF;

(* --- Energize-to-Run Safety Outputs & Hard Safe-State Actuator Clamping --- *)
xSafeOut_MainPowerEnable := xSIF1_EStopOK AND (NOT xSafetyFaultLatched);
xSafeOut_LaserEnable     := xSafeOut_MainPowerEnable AND xSIF2_LaserZoneOK AND xSIF4_FumeSafeOK;
xSafeOut_PressEnable     := xSafeOut_MainPowerEnable AND xSIF3_PressZoneOK AND xSIF5_BasketLockOK;

IF NOT xSafeOut_MainPowerEnable THEN
    rCmdFeedTorque_Nm := 0.0;
    rCmdMandrelOverbend_deg := 0.0;
    xCmdBasketIndexStep := FALSE;
    xCmdTwistHydraulicExpand := FALSE;
END_IF;
IF NOT xSafeOut_LaserEnable THEN
    rCmdCO2LaserPower_W := 0.0;
    rCmdFiberLaserPower_W := 0.0;
    xCmdLaserShutterOpen := FALSE;
    xCmdCO2FireEnable := FALSE;
    xCmdFiberFireEnable := FALSE;
    rCmdLaserWeldPower_W := 0.0;
    xCmdLaserWeldFireEnable := FALSE;
    xCmdGalvoWobbleEnable := FALSE;
END_IF;
IF (NOT xSafeOut_PressEnable) OR xDriveSTO_ActiveFeedback THEN
    rCmdPressVel_mms := 0.0;
    xCmdPressStage2HighForce := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, 48x8 PIN MATRIX AUDIT,      *)
(*          ROLLING 50-STATOR SPC Cpk ENGINE & CELL OEE KPI CALCULATION         *)
(* ============================================================================ *)

(* --- 7.1 Rolling 50-Stator Statistical Process Control (SPC) Buffer Update --- *)
IF xSPC_CommitPulse THEN
    aSPC_AblationTime[iSPC_HeadIdx] := rAblationCycleTimeMeas_ms;
    aSPC_StripLength[iSPC_HeadIdx]  := rStripLengthMeas_mm;
    aSPC_CrownHeight[iSPC_HeadIdx]  := rCrownHeightMeas_mm;
    aSPC_Coplanarity[iSPC_HeadIdx]  := rVotedPinTipZ_um;
    aSPC_InsertForce[iSPC_HeadIdx]  := rVotedPressForce_kN;
    aSPC_PinGap[iSPC_HeadIdx]       := rPinGapMeas_um;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
    iSPC_HeadIdx := iSPC_HeadIdx + 1;
    IF iSPC_HeadIdx > 50 THEN
        iSPC_HeadIdx := 1;
    END_IF;
END_IF;

(* Compute Rolling 50-Stator Cpk for 6 Key CTQ Characteristics *)
(* SPC Cpk Calculation: Dual-head laser ablation time (<50 ms/pin) (USL=49.50, LSL=10.00) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_AblationTime[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_AblationTime[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (49.50 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (10.00)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_AblationTime := rSPC_CpUpper;
ELSE
    rSPC_Cpk_AblationTime := rSPC_CpLower;
END_IF;

(* SPC Cpk Calculation: Stripped copper pin leg length [mm] (USL=15.00, LSL=14.00) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_StripLength[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_StripLength[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (15.00 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (14.00)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_StripLength := rSPC_CpUpper;
ELSE
    rSPC_Cpk_StripLength := rSPC_CpLower;
END_IF;

(* SPC Cpk Calculation: 3D formed hairpin crown height [mm] (USL=19.00, LSL=17.80) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_CrownHeight[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_CrownHeight[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (19.00 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (17.80)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_CrownHeight := rSPC_CpUpper;
ELSE
    rSPC_Cpk_CrownHeight := rSPC_CpLower;
END_IF;

(* SPC Cpk Calculation: Inserted pin-tip Z coplanarity [um] (USL=35.00, LSL=-35.00) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_Coplanarity[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_Coplanarity[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (35.00 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (-35.00)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_Coplanarity := rSPC_CpUpper;
ELSE
    rSPC_Cpk_Coplanarity := rSPC_CpLower;
END_IF;

(* SPC Cpk Calculation: 80 kN dual-stage insertion force [kN] (USL=78.00, LSL=35.00) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_InsertForce[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_InsertForce[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (78.00 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (35.00)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_InsertForce := rSPC_CpUpper;
ELSE
    rSPC_Cpk_InsertForce := rSPC_CpLower;
END_IF;

(* SPC Cpk Calculation: Weld-seam tangential pin gap [um] (USL=55.00, LSL=-55.00) *)
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpSum := rTmpSum + aSPC_PinGap[iLoopI];
END_FOR;
rSPC_Mean := rTmpSum / 50.0;
rTmpSum := 0.0;
FOR iLoopI := 1 TO 50 DO
    rTmpDiff := aSPC_PinGap[iLoopI] - rSPC_Mean;
    rTmpSum := rTmpSum + (rTmpDiff * rTmpDiff);
END_FOR;
rSPC_StdDev := SQRT(rTmpSum / 49.0);
IF rSPC_StdDev < 0.0001 THEN rSPC_StdDev := 0.0001; END_IF;
rSPC_CpUpper := (55.00 - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_CpLower := (rSPC_Mean - (-55.00)) / (3.0 * rSPC_StdDev);
IF rSPC_CpUpper < rSPC_CpLower THEN
    rSPC_Cpk_PinGap := rSPC_CpUpper;
ELSE
    rSPC_Cpk_PinGap := rSPC_CpLower;
END_IF;

(* --- 7.2 Overall Equipment Effectiveness (OEE) Calculation [%] --- *)
IF (rTotalRunTime_s + rTotalDowntime_s) > 1.0 THEN
    rTmpSum := rTotalRunTime_s / (rTotalRunTime_s + rTotalDowntime_s); (* Availability *)
ELSE
    rTmpSum := 1.0;
END_IF;
IF (diGoodStatorsCount + diScrapStatorsCount) > 0 THEN
    rTmpDiff := DINT_TO_REAL(diGoodStatorsCount) / DINT_TO_REAL(diGoodStatorsCount + diScrapStatorsCount); (* Quality *)
ELSE
    rTmpDiff := 1.0;
END_IF;
rOEE_Overall_pct := 100.0 * rTmpSum * rTmpDiff * 0.96; (* 0.96 nominal performance factor *)
IF rOEE_Overall_pct > 100.0 THEN rOEE_Overall_pct := 100.0; END_IF;
IF rOEE_Overall_pct < 0.0 THEN rOEE_Overall_pct := 0.0; END_IF;

(* --- 7.3 32-Bit Bit-Packed Industrial Telemetry Registers --- *)
(* Pack dwStatusWord_1: PackML State, Actuators & Production Status *)
dwStatusWord_1 := 16#00000000;
dwStatusWord_1 := dwStatusWord_1 OR INT_TO_DWORD(iPackMLState AND 16#1F); (* Bits 0..4: PackML State *)
IF xReadyForLoad             THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000020; END_IF; (* Bit 5 *)
IF xCycleInProgress          THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000040; END_IF; (* Bit 6 *)
IF xStatorCompleteOK         THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000080; END_IF; (* Bit 7 *)
IF xStatorRejectNOK          THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000100; END_IF; (* Bit 8 *)
IF xCmdManualMode            THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000200; END_IF; (* Bit 9 *)
IF xCmdLaserShutterOpen      THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000400; END_IF; (* Bit 10 *)
IF xCmdCO2FireEnable         THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00000800; END_IF; (* Bit 11 *)
IF xCmdFiberFireEnable       THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00001000; END_IF; (* Bit 12 *)
IF xCmdBasketColletClamp     THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00002000; END_IF; (* Bit 13 *)
IF xCmdPressStage2HighForce  THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00004000; END_IF; (* Bit 14 *)
IF xCmdFumeExtractorRun      THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00008000; END_IF; (* Bit 15 *)
IF xStatorCorePresent        THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00010000; END_IF; (* Bit 16 *)
IF xSlotLinerVerified        THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00020000; END_IF; (* Bit 17 *)
IF xSubStepFault             THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00040000; END_IF; (* Bit 18 *)
IF xObserverDiverged         THEN dwStatusWord_1 := dwStatusWord_1 OR 16#00080000; END_IF; (* Bit 19 *)
dwStatusWord_1 := dwStatusWord_1 OR SHL(INT_TO_DWORD(iExecSubStep AND 16#FF), 20); (* Bits 20..27: SubStep *)

(* Pack dwStatusWord_2: 6-Triad 2oo3 TMR Sensor Health & Voting Modes *)
dwStatusWord_2 := 16#00000000;
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT1_VoteMode AND 16#03), 0);  (* Bits 0..1: Triad 1 *)
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT2_VoteMode AND 16#03), 2);  (* Bits 2..3: Triad 2 *)
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT3_VoteMode AND 16#03), 4);  (* Bits 4..5: Triad 3 *)
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT4_VoteMode AND 16#03), 6);  (* Bits 6..7: Triad 4 *)
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT5_VoteMode AND 16#03), 8);  (* Bits 8..9: Triad 5 *)
dwStatusWord_2 := dwStatusWord_2 OR SHL(INT_TO_DWORD(iT6_VoteMode AND 16#03), 10); (* Bits 10..11: Triad 6 *)
IF xT1_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00001000; END_IF;
IF xT1_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00002000; END_IF;
IF xT1_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00004000; END_IF;
IF xT2_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00008000; END_IF;
IF xT2_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00010000; END_IF;
IF xT2_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00020000; END_IF;
IF xT3_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00040000; END_IF;
IF xT3_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00080000; END_IF;
IF xT3_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00100000; END_IF;
IF xT4_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00200000; END_IF;
IF xT4_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00400000; END_IF;
IF xT4_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#00800000; END_IF;
IF xT5_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#01000000; END_IF;
IF xT5_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#02000000; END_IF;
IF xT5_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#04000000; END_IF;
IF xT6_ChA_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#08000000; END_IF;
IF xT6_ChB_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#10000000; END_IF;
IF xT6_ChC_Valid THEN dwStatusWord_2 := dwStatusWord_2 OR 16#20000000; END_IF;

(* Pack dwAlarmWord_1 & dwAlarmWord_2: 24 ISA-18.2 Latched & Critical Alarms *)
dwAlarmWord_1 := 16#00000000;
dwAlarmWord_2 := 16#00000000;
IF aAlm_ActiveHH[1] OR aAlm_ActiveLL[1] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000001; END_IF;
IF aAlm_Latched[1] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000001; END_IF;
IF aAlm_ActiveHH[2] OR aAlm_ActiveLL[2] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000002; END_IF;
IF aAlm_Latched[2] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000002; END_IF;
IF aAlm_ActiveHH[3] OR aAlm_ActiveLL[3] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000004; END_IF;
IF aAlm_Latched[3] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000004; END_IF;
IF aAlm_ActiveHH[4] OR aAlm_ActiveLL[4] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000008; END_IF;
IF aAlm_Latched[4] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000008; END_IF;
IF aAlm_ActiveHH[5] OR aAlm_ActiveLL[5] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000010; END_IF;
IF aAlm_Latched[5] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000010; END_IF;
IF aAlm_ActiveHH[6] OR aAlm_ActiveLL[6] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000020; END_IF;
IF aAlm_Latched[6] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000020; END_IF;
IF aAlm_ActiveHH[7] OR aAlm_ActiveLL[7] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000040; END_IF;
IF aAlm_Latched[7] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000040; END_IF;
IF aAlm_ActiveHH[8] OR aAlm_ActiveLL[8] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000080; END_IF;
IF aAlm_Latched[8] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000080; END_IF;
IF aAlm_ActiveHH[9] OR aAlm_ActiveLL[9] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000100; END_IF;
IF aAlm_Latched[9] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000100; END_IF;
IF aAlm_ActiveHH[10] OR aAlm_ActiveLL[10] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000200; END_IF;
IF aAlm_Latched[10] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000200; END_IF;
IF aAlm_ActiveHH[11] OR aAlm_ActiveLL[11] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000400; END_IF;
IF aAlm_Latched[11] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000400; END_IF;
IF aAlm_ActiveHH[12] OR aAlm_ActiveLL[12] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00000800; END_IF;
IF aAlm_Latched[12] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00000800; END_IF;
IF aAlm_ActiveHH[13] OR aAlm_ActiveLL[13] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00001000; END_IF;
IF aAlm_Latched[13] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00001000; END_IF;
IF aAlm_ActiveHH[14] OR aAlm_ActiveLL[14] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00002000; END_IF;
IF aAlm_Latched[14] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00002000; END_IF;
IF aAlm_ActiveHH[15] OR aAlm_ActiveLL[15] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00004000; END_IF;
IF aAlm_Latched[15] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00004000; END_IF;
IF aAlm_ActiveHH[16] OR aAlm_ActiveLL[16] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00008000; END_IF;
IF aAlm_Latched[16] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00008000; END_IF;
IF aAlm_ActiveHH[17] OR aAlm_ActiveLL[17] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00010000; END_IF;
IF aAlm_Latched[17] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00010000; END_IF;
IF aAlm_ActiveHH[18] OR aAlm_ActiveLL[18] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00020000; END_IF;
IF aAlm_Latched[18] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00020000; END_IF;
IF aAlm_ActiveHH[19] OR aAlm_ActiveLL[19] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00040000; END_IF;
IF aAlm_Latched[19] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00040000; END_IF;
IF aAlm_ActiveHH[20] OR aAlm_ActiveLL[20] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00080000; END_IF;
IF aAlm_Latched[20] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00080000; END_IF;
IF aAlm_ActiveHH[21] OR aAlm_ActiveLL[21] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00100000; END_IF;
IF aAlm_Latched[21] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00100000; END_IF;
IF aAlm_ActiveHH[22] OR aAlm_ActiveLL[22] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00200000; END_IF;
IF aAlm_Latched[22] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00200000; END_IF;
IF aAlm_ActiveHH[23] OR aAlm_ActiveLL[23] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00400000; END_IF;
IF aAlm_Latched[23] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00400000; END_IF;
IF aAlm_ActiveHH[24] OR aAlm_ActiveLL[24] THEN dwAlarmWord_1 := dwAlarmWord_1 OR 16#00800000; END_IF;
IF aAlm_Latched[24] THEN dwAlarmWord_2 := dwAlarmWord_2 OR 16#00800000; END_IF;
dwAlarmWord_1 := dwAlarmWord_1 OR SHL(INT_TO_DWORD(iFirstOutAlarmID AND 16#3F), 24); (* Bits 24..29: First-Out ID *)

(* Pack dwSafetyDiagWord: ISO 13849-1 Cat 4 PL e Safety Interlock Register *)
dwSafetyDiagWord := 16#00000000;
IF xSIF1_EStopOK            THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000001; END_IF;
IF xSIF2_LaserZoneOK        THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000002; END_IF;
IF xSIF3_PressZoneOK        THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000004; END_IF;
IF xSIF4_FumeSafeOK         THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000008; END_IF;
IF xSIF5_BasketLockOK       THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000010; END_IF;
IF xSafeOut_MainPowerEnable THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000020; END_IF;
IF xSafeOut_LaserEnable     THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000040; END_IF;
IF xSafeOut_PressEnable     THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000080; END_IF;
IF xSafetyFaultLatched      THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000100; END_IF;
IF xDriveSTO_ActiveFeedback THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000200; END_IF;
IF xEDM_MainContactor       THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000400; END_IF;
IF xEDM_LaserInterlockRelay THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00000800; END_IF;

END_FUNCTION_BLOCK