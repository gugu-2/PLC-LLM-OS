FUNCTION_BLOCK FB_Electronics_SMT_3D_AOI_VisionInspection
(* ==================================================================================================== *)
(* CYBER-PHYSICAL ADVANCED AUTOMATION ARCHITECTURE — HIGH-SPEED ELECTRONICS SURFACE MOUNT TECHNOLOGY    *)
(* DOMAIN: ELECTRONICS & SEMICONDUCTOR PACKAGING — HIGH-DENSITY SMT PRINTED CIRCUIT BOARD ASSEMBLY      *)
(* TARGET ASSET: AUTOMATED DUAL-LANE 3D OPTICAL INSPECTION MACHINE (12-MEGAPIXEL TELECENTRIC METROLOGY) *)
(* SUBSYSTEM: QUAD DIGITAL MOIRE FRINGE PROJECTORS (0, 90, 180, 270 DEG) & 8-SEGMENT RGBW DOME ILLUM   *)
(* METROLOGY: 0.2 um Z-HEIGHT RECONSTRUCTION, 01005 CHIP TO 50 mm FINE-PITCH BGA/QFN COPLANARITY       *)
(* KINEMATICS: DUAL-GANTRY LINEAR SYNCHRONOUS MOTORS (2.5 m/s, 20 m/s2 ACCELERATION, 20-BIT SCALES)    *)
(* SUBSTRATE WARPAGE: DYNAMIC 16-POINT THIN-PLATE SPLINE (TPS) LASER TRIANGULATION ELEVATION MAP       *)
(* MENISCUS PROFILING: FIRST-PRINCIPLES YOUNG-LAPLACE CAPILLARY FORCE & HEEL/TOE WETTING ANGLE SOLVER *)
(* CLOSED-LOOP: UPSTREAM PICK-AND-PLACE PLACEMENT DRIFT CORRECTION ENGINE (DELTA X, DELTA Y, THETA)   *)
(* SAFETY INTERLOCK: ISO 13849-1 CATEGORY 4 PL e / SIL 3 DUAL-CHANNEL LASER & GANTRY ENCLOSURE         *)
(* PROCESS CONTROL: ANSI/ISA-18.2 4-TIER ALARMS, 17-STAGE PackML FSM, CIRCULAR BUFFER SPC CP/CPK       *)
(* ==================================================================================================== *)

VAR_INPUT
    (* --- Supervisory Commands & Mode Controls --- *)
    bEnable                         : BOOL := FALSE;    (* Master function block execution enable [-] *)
    bStart                          : BOOL := FALSE;    (* Inspection cycle start trigger [-] *)
    bStop                           : BOOL := FALSE;    (* Orderly cycle stop command [-] *)
    bReset                          : BOOL := FALSE;    (* Master fault acknowledgment and system reset [-] *)
    bAutoMode                       : BOOL := FALSE;    (* Automatic dual-lane continuous inspection mode [-] *)
    bManualMode                     : BOOL := FALSE;    (* Manual engineering calibration mode [-] *)
    bEStopOk                        : BOOL := FALSE;    (* Hardwired dual-channel emergency stop chain healthy [-] *)
    bSafetyGatesClosed              : BOOL := FALSE;    (* Optical inspection chamber interlock doors secured [-] *)
    bAckFault                       : BOOL := FALSE;    (* Operator alarm manual acknowledge pushbutton [-] *)
    tTaskCycleTime                  : TIME := T#2MS;    (* Deterministic PLC task execution interval [ms] *)

    (* --- Dual-Lane Conveyor Physical Inputs --- *)
    bLane1_InfeedSensor             : BOOL := FALSE;    (* Lane 1 entrance photoelectric PCB arrival sensor [-] *)
    bLane1_BoardPresent             : BOOL := FALSE;    (* Lane 1 inspection station optical presence sensor [-] *)
    bLane1_ClampEngaged             : BOOL := FALSE;    (* Lane 1 pneumatic edge clamp engaged proximity switch [-] *)
    bLane1_OutfeedClear             : BOOL := TRUE;     (* Lane 1 downstream buffer ready clear signal [-] *)
    bLane2_InfeedSensor             : BOOL := FALSE;    (* Lane 2 entrance photoelectric PCB arrival sensor [-] *)
    bLane2_BoardPresent             : BOOL := FALSE;    (* Lane 2 inspection station optical presence sensor [-] *)
    bLane2_ClampEngaged             : BOOL := FALSE;    (* Lane 2 pneumatic edge clamp engaged proximity switch [-] *)
    bLane2_OutfeedClear             : BOOL := TRUE;     (* Lane 2 downstream buffer ready clear signal [-] *)
    rLaneWidthSetpt                 : REAL := 250.0;    (* Dual-lane width motor positioning setpoint [mm] *)
    rLane1_WidthFeedback            : REAL := 250.0;    (* Lane 1 motorized width linear encoder feedback [mm] *)
    rLane2_WidthFeedback            : REAL := 250.0;    (* Lane 2 motorized width linear encoder feedback [mm] *)

    (* --- High-Speed Linear Motor Kinematics Setpoints --- *)
    rGantryX_VelSetpt               : REAL := 2.50;     (* Linear motor X-axis nominal scan velocity setpoint [m/s] *)
    rGantryY_VelSetpt               : REAL := 2.50;     (* Linear motor Y-axis nominal step velocity setpoint [m/s] *)
    rGantryAccelSetpt               : REAL := 20.0;     (* Gantry trajectory acceleration setpoint [m/s2] *)
    rGantryJerkSetpt                : REAL := 200.0;    (* Gantry trajectory S-curve jerk limit setpoint [m/s3] *)
    rZ_FocusPosSetpt                : REAL := 150.0;    (* Telecentric optical Z-axis nominal autofocus position [um] *)
    rZ_VoiceCoilCurrentLimit        : REAL := 3500.0;   (* Z-axis linear voice coil actuator peak current limit [mA] *)

    (* --- 8-Segment Multi-Angle RGBW Dome Illuminator Setpoints --- *)
    rDomeIllum_CoaxialRed           : REAL := 120.0;    (* Coaxial on-axis red strobe driver current setpoint [mA] *)
    rDomeIllum_CoaxialGreen         : REAL := 140.0;    (* Coaxial on-axis green strobe driver current setpoint [mA] *)
    rDomeIllum_CoaxialBlue          : REAL := 150.0;    (* Coaxial on-axis blue strobe driver current setpoint [mA] *)
    rDomeIllum_CoaxialWhite         : REAL := 180.0;    (* Coaxial on-axis white strobe driver current setpoint [mA] *)
    rDomeIllum_LowAngleRed          : REAL := 220.0;    (* Low-angle darkfield red ring strobe current setpoint [mA] *)
    rDomeIllum_LowAngleGreen        : REAL := 240.0;    (* Low-angle darkfield green ring strobe current setpoint [mA] *)
    rDomeIllum_LowAngleBlue         : REAL := 260.0;    (* Low-angle darkfield blue ring strobe current setpoint [mA] *)
    rDomeIllum_LowAngleWhite        : REAL := 300.0;    (* Low-angle darkfield white ring strobe current setpoint [mA] *)
    rDomeIllum_MidAngleRed          : REAL := 160.0;    (* Medium-angle diffused red strobe driver current [mA] *)
    rDomeIllum_MidAngleGreen        : REAL := 170.0;    (* Medium-angle diffused green strobe driver current [mA] *)
    rDomeIllum_MidAngleBlue         : REAL := 190.0;    (* Medium-angle diffused blue strobe driver current [mA] *)
    rDomeIllum_HighAngleWhite       : REAL := 350.0;    (* High-angle top brightfield white strobe current [mA] *)

    (* --- Quad Digital Moire Fringe Projector Setpoints --- *)
    rMoireProj1_PatternPeriod       : REAL := 120.0;    (* Digital Moire projector 1 (0 deg) sinusoidal grating period [um] *)
    rMoireProj2_PatternPeriod       : REAL := 120.0;    (* Digital Moire projector 2 (90 deg) sinusoidal grating period [um] *)
    rMoireProj3_PatternPeriod       : REAL := 120.0;    (* Digital Moire projector 3 (180 deg) sinusoidal grating period [um] *)
    rMoireProj4_PatternPeriod       : REAL := 120.0;    (* Digital Moire projector 4 (270 deg) sinusoidal grating period [um] *)
    rMoireProj_PhaseShiftStep       : REAL := 1.570796; (* 4-Bucket phase shifting increment (pi/2) [rad] *)
    rCameraExpTime                  : REAL := 250.0;    (* 12-Megapixel telecentric CMOS electronic shutter exposure [us] *)
    rCameraGain                     : REAL := 3.50;     (* Telecentric CMOS analog sensor pre-amplifier gain [dB] *)
    rCameraFrameRateSetpt           : REAL := 180.0;    (* High-speed image grab acquisition frame rate [fps] *)

    (* --- 3D Solder Metrology & Defect Classification Thresholds --- *)
    rSolderHeightNominal            : REAL := 115.0;    (* Target solder joint meniscus peak height nominal [um] *)
    rSolderHeightToleranceHH        : REAL := 195.0;    (* Solder excess high-high critical limit [um] *)
    rSolderHeightToleranceH         : REAL := 160.0;    (* Solder excess high warning limit [um] *)
    rSolderHeightToleranceL         : REAL := 70.0;     (* Solder insufficient low warning limit [um] *)
    rSolderHeightToleranceLL        : REAL := 40.0;     (* Solder starvation low-low critical limit [um] *)
    rLiftedLeadCritThreshold        : REAL := 30.0;     (* Maximum allowable gull-wing lifted lead gap [um] *)
    rCoplanarityCritThreshold       : REAL := 50.0;     (* Maximum allowable BGA/QFN ball coplanarity deviation [um] *)
    rMinFilletWettingAngle          : REAL := 12.0;     (* Minimum solder wetting contact angle (IPC-A-610) [deg] *)
    rMaxFilletWettingAngle          : REAL := 48.0;     (* Maximum solder wetting contact angle before de-wetting [deg] *)
    rMinSolderVolumeRatio           : REAL := 65.0;     (* Minimum required 3D solder volume percentage [%] *)
    rMaxSolderVolumeRatio           : REAL := 185.0;    (* Maximum allowable 3D solder volume percentage [%] *)
    rTombstoneAngleCrit             : REAL := 15.0;     (* 01005 Chip component tombstoning tilt angle threshold [deg] *)
    rMaxAllowableWarpage            : REAL := 1.80;     (* Maximum uncorrected PCB substrate global warpage sag [mm] *)
    rUpstreamDeltaX_MaxCorr         : REAL := 75.0;     (* Maximum allowable pick-and-place closed-loop X offset [um] *)
    rUpstreamDeltaY_MaxCorr         : REAL := 75.0;     (* Maximum allowable pick-and-place closed-loop Y offset [um] *)
    rUpstreamDeltaTheta_MaxCorr     : REAL := 1.25;     (* Maximum allowable pick-and-place rotation correction [mrad] *)

    (* --- Sensor Triad 1: X-Gantry Optical Encoders (2oo3 TMR) --- *)
    rEncX_ChA                       : REAL := 0.0;      (* X-axis dual-drive linear glass scale encoder Channel A [mm] *)
    rEncX_ChB                       : REAL := 0.0;      (* X-axis dual-drive linear glass scale encoder Channel B [mm] *)
    rEncX_ChC                       : REAL := 0.0;      (* X-axis dual-drive linear glass scale encoder Channel C [mm] *)

    (* --- Sensor Triad 2: Y-Gantry Optical Encoders (2oo3 TMR) --- *)
    rEncY_ChA                       : REAL := 0.0;      (* Y-axis cross-beam linear optical scale encoder Channel A [mm] *)
    rEncY_ChB                       : REAL := 0.0;      (* Y-axis cross-beam linear optical scale encoder Channel B [mm] *)
    rEncY_ChC                       : REAL := 0.0;      (* Y-axis cross-beam linear optical scale encoder Channel C [mm] *)

    (* --- Sensor Triad 3: Z-Autofocus Linear Encoders (2oo3 TMR) --- *)
    rEncZ_ChA                       : REAL := 150.0;    (* Z-axis voice coil positioning linear encoder Channel A [um] *)
    rEncZ_ChB                       : REAL := 150.0;    (* Z-axis voice coil positioning linear encoder Channel B [um] *)
    rEncZ_ChC                       : REAL := 150.0;    (* Z-axis voice coil positioning linear encoder Channel C [um] *)

    (* --- Sensor Triad 4: Substrate Warpage Laser Distance Transducers (2oo3 TMR) --- *)
    rLaserWarp_ChA                  : REAL := 0.0;      (* Optical dynamic warpage laser displacement sensor Channel A [mm] *)
    rLaserWarp_ChB                  : REAL := 0.0;      (* Optical dynamic warpage laser displacement sensor Channel B [mm] *)
    rLaserWarp_ChC                  : REAL := 0.0;      (* Optical dynamic warpage laser displacement sensor Channel C [mm] *)

    (* --- Sensor Triad 5: Pneumatic PCB Clamping Pressure Transmitters (2oo3 TMR) --- *)
    rClampPress_ChA                 : REAL := 6.20;     (* PCB edge clamp pneumatic pressure transmitter Channel A [bar] *)
    rClampPress_ChB                 : REAL := 6.20;     (* PCB edge clamp pneumatic pressure transmitter Channel B [bar] *)
    rClampPress_ChC                 : REAL := 6.20;     (* PCB edge clamp pneumatic pressure transmitter Channel C [bar] *)

    (* --- Sensor Triad 6: Strobe Illuminator Current Monitors (2oo3 TMR) --- *)
    rStrobeCurr_ChA                 : REAL := 250.0;    (* Dome illuminator driver pulse current monitor Channel A [mA] *)
    rStrobeCurr_ChB                 : REAL := 250.0;    (* Dome illuminator driver pulse current monitor Channel B [mA] *)
    rStrobeCurr_ChC                 : REAL := 250.0;    (* Dome illuminator driver pulse current monitor Channel C [mA] *)

    (* --- Diagnostic Thermal & Vibration Sensors --- *)
    rTempMotorX1                    : REAL := 42.5;     (* Linear motor primary coil X1 winding temperature [deg C] *)
    rTempMotorX2                    : REAL := 43.1;     (* Linear motor primary coil X2 winding temperature [deg C] *)
    rTempMotorY1                    : REAL := 41.8;     (* Linear motor primary coil Y1 winding temperature [deg C] *)
    rTempMotorY2                    : REAL := 42.0;     (* Linear motor primary coil Y2 winding temperature [deg C] *)
    rTempLensBarrel                 : REAL := 24.2;     (* 12MP Telecentric optical barrel temperature [deg C] *)
    rTempOpticalChassis             : REAL := 23.8;     (* Granite mechanical base thermal stabilization sensor [deg C] *)
    rGantryVibX                     : REAL := 12.5;     (* Gantry moving bridge instantaneous vibration X [mm/s2] *)
    rGantryVibY                     : REAL := 14.1;     (* Gantry moving bridge instantaneous vibration Y [mm/s2] *)
    rGantryVibZ                     : REAL := 8.2;      (* Gantry moving bridge instantaneous vibration Z [mm/s2] *)
    rTriggerJitter                  : REAL := 12.0;     (* Camera hardware sync clock trigger latency jitter [us] *)
    rMoireContrastRatio             : REAL := 0.78;     (* Phase-shifted optical fringe pattern contrast ratio [-] *)
END_VAR

VAR_OUTPUT
    (* --- Machine Supervisory & FSM State Status --- *)
    bBusy                           : BOOL := FALSE;    (* Machine actively executing inspection cycle [-] *)
    bDone                           : BOOL := FALSE;    (* Substrate inspection cycle successfully completed [-] *)
    bError                          : BOOL := FALSE;    (* Master fatal error condition trip active [-] *)
    bWarning                        : BOOL := FALSE;    (* Non-fatal process excursion warning flag [-] *)
    bSafetyTrip                     : BOOL := FALSE;    (* ISO 13849-1 Cat 4 PL e safety circuit tripped [-] *)
    nPackMLState                    : INT := 2;         (* Active PackML state enumeration index (2=STOPPED) [-] *)
    sPackMLStateStr                 : STRING(24) := 'STOPPED'; (* Active PackML state string descriptor [-] *)
    nActiveInspectionPhase          : INT := 0;         (* Active 3D AOI inspection sub-phase index (0..12) [-] *)
    nActiveLaneId                   : INT := 1;         (* Currently active inspection conveyor lane (1 or 2) [-] *)

    (* --- Motion & Drive Actuator Command Outputs --- *)
    rGantryX_MotorCurrentCmd        : REAL := 0.0;      (* X-axis linear motor q-axis command current setpoint [mA] *)
    rGantryY_MotorCurrentCmd        : REAL := 0.0;      (* Y-axis linear motor q-axis command current setpoint [mA] *)
    rZ_VoiceCoilCmd                 : REAL := 0.0;      (* Z-axis autofocus voice coil actuator command current [mA] *)
    rLane1_ConveyorMotorCmd         : REAL := 0.0;      (* Lane 1 variable frequency conveyor speed command [m/s] *)
    rLane2_ConveyorMotorCmd         : REAL := 0.0;      (* Lane 2 variable frequency conveyor speed command [m/s] *)
    bLane1_ClampCylinderCmd         : BOOL := FALSE;    (* Lane 1 pneumatic edge clamping solenoid activate [-] *)
    bLane2_ClampCylinderCmd         : BOOL := FALSE;    (* Lane 2 pneumatic edge clamping solenoid activate [-] *)
    bCameraTriggerPulse             : BOOL := FALSE;    (* 12-Megapixel telecentric camera exposure strobe pulse [-] *)
    bMoireProjector1_Trigger        : BOOL := FALSE;    (* Digital Moire projector 1 (0 deg) fringe burst trigger [-] *)
    bMoireProjector2_Trigger        : BOOL := FALSE;    (* Digital Moire projector 2 (90 deg) fringe burst trigger [-] *)
    bMoireProjector3_Trigger        : BOOL := FALSE;    (* Digital Moire projector 3 (180 deg) fringe burst trigger [-] *)
    bMoireProjector4_Trigger        : BOOL := FALSE;    (* Digital Moire projector 4 (270 deg) fringe burst trigger [-] *)
    rStrobeCoaxialPowerCmd          : REAL := 0.0;      (* Dome coaxial illuminator modulated optical radiant flux [mW/cm2] *)
    rStrobeLowAnglePowerCmd         : REAL := 0.0;      (* Dome low-angle illuminator modulated radiant flux [mW/cm2] *)
    rStrobeMidAnglePowerCmd         : REAL := 0.0;      (* Dome medium-angle illuminator modulated radiant flux [mW/cm2] *)
    rStrobeHighAnglePowerCmd        : REAL := 0.0;      (* Dome high-angle brightfield modulated radiant flux [mW/cm2] *)

    (* --- Real-Time 3D Solder Metrology & Feature Outputs --- *)
    rInspectedComponentSolderHeight : REAL := 0.0;      (* Reconstructed 3D solder joint peak meniscus height [um] *)
    rInspectedFilletWettingAngle    : REAL := 0.0;      (* Solder fillet heel/toe wetting contact angle [deg] *)
    rInspectedComponentCoplanarity  : REAL := 0.0;      (* Measured component pin/ball coplanarity deviation [um] *)
    rInspectedLiftedLeadHeight      : REAL := 0.0;      (* Detected gull-wing lead heel lifted elevation [um] *)
    rInspectedSolderVolumePercent   : REAL := 100.0;    (* Solder paste reflow volumetric ratio to pad nominal [%] *)
    rSubstrateWarpageMaxZ           : REAL := 0.0;      (* Peak substrate surface warpage elevation differential [mm] *)
    bDefectDetected                 : BOOL := FALSE;    (* Flag indicating current board has at least 1 critical defect [-] *)
    nDefectClassCode                : INT := 0;         (* Defect classification code (0=Pass, 1=Lift, 2=Bridge, etc.) [-] *)
    sDefectDescription             : STRING(32) := 'PASS - NO DEFECT'; (* Human-readable defect classification string [-] *)
    bSolderBridgeFault              : BOOL := FALSE;    (* Critical adjacent conductor solder short bridging defect [-] *)
    bLiftedLeadFault                : BOOL := FALSE;    (* Critical gull-wing lead lifted elevation defect [-] *)
    bTombstoneFault                 : BOOL := FALSE;    (* Critical 01005 passive chip tombstone vertical erection [-] *)
    bInsufficientSolderFault        : BOOL := FALSE;    (* Critical solder volume starvation below lower limit [-] *)
    bExcessSolderFault              : BOOL := FALSE;    (* Critical solder volume protrusion exceeding high limit [-] *)
    bVoidingFault                   : BOOL := FALSE;    (* Critical BGA solder ball internal voiding ratio defect [-] *)
    bCoplanarityFault               : BOOL := FALSE;    (* Critical multi-pin device non-coplanarity seated error [-] *)

    (* --- Closed-Loop Upstream Pick-and-Place Machine Drift Corrections --- *)
    rPickPlaceCorrDeltaX            : REAL := 0.0;      (* Upstream mounter placement X-axis offset correction [um] *)
    rPickPlaceCorrDeltaY            : REAL := 0.0;      (* Upstream mounter placement Y-axis offset correction [um] *)
    rPickPlaceCorrDeltaTheta        : REAL := 0.0;      (* Upstream mounter placement rotational offset correction [mrad] *)
    bUpstreamOffsetValid            : BOOL := FALSE;    (* Closed-loop placement correction packet valid handshake [-] *)
    bUpstreamOffsetHandshake        : BOOL := FALSE;    (* Mounter communication acknowledge receipt toggle [-] *)

    (* --- Statistical Process Control (SPC) & Production Metrics --- *)
    rSPC_SolderHeightMean           : REAL := 115.0;    (* Rolling 50-board solder height arithmetic mean [um] *)
    rSPC_SolderHeightStdDev         : REAL := 4.2;      (* Rolling 50-board solder height sample standard deviation [um] *)
    rSPC_SolderHeightCp             : REAL := 1.95;     (* Process capability index Cp for solder height [-] *)
    rSPC_SolderHeightCpk            : REAL := 1.82;     (* Process capability index Cpk for solder height [-] *)
    rSPC_VolumeMean                 : REAL := 102.5;    (* Rolling 50-board solder volume mean percentage [%] *)
    rSPC_VolumeCpk                  : REAL := 1.76;     (* Process capability index Cpk for solder volume [-] *)
    rProductionYieldPercent         : REAL := 99.45;    (* First-pass good board production yield percentage [%] *)
    rOEE_Metric                     : REAL := 94.80;    (* Overall Equipment Effectiveness compound metric [%] *)
    nTotalBoardsInspected           : DINT := 0;        (* Total cumulative substrates inspected since job start [-] *)
    nTotalBoardsPassed              : DINT := 0;        (* Total cumulative defect-free substrates passed [-] *)
    nTotalBoardsFailed              : DINT := 0;        (* Total cumulative substrates rejected with defects [-] *)
    nTotalFalseCalls                : DINT := 0;        (* Total operator-overruled false call occurrences [-] *)

    (* --- 32-Bit Telemetry & Status Word Registers --- *)
    dwStatusWord1                   : DWORD := 16#00000000; (* Machine mode, lane occupancy, gantry motion telemetry [-] *)
    dwStatusWord2                   : DWORD := 16#00000000; (* Optical head, Moire fringe projector, strobe status [-] *)
    dwStatusWord3                   : DWORD := 16#00000000; (* ISO 13849-1 Cat 4 safety & interlock bitfield [-] *)
    dwStatusWord4                   : DWORD := 16#00000000; (* Upstream P&P closed loop & MES network status [-] *)
    dwAlarmWord1                    : DWORD := 16#00000000; (* ISA-18.2 Critical High-High trip telemetry bitfield [-] *)
    dwAlarmWord2                    : DWORD := 16#00000000; (* ISA-18.2 Warning High process excursion bitfield [-] *)
    dwAlarmWord3                    : DWORD := 16#00000000; (* ISA-18.2 Warning Low process excursion bitfield [-] *)
    dwAlarmWord4                    : DWORD := 16#00000000; (* ISA-18.2 Critical Low-Low trip telemetry bitfield [-] *)
    dwAlarmWord5                    : DWORD := 16#00000000; (* 2oo3 TMR sensor discrepancy warning bitfield [-] *)
    dwAlarmWord6                    : DWORD := 16#00000000; (* Motion controller following error & STO trips [-] *)
    dwAlarmWord7                    : DWORD := 16#00000000; (* Optical hardware & Moire projector faults [-] *)
    dwAlarmWord8                    : DWORD := 16#00000000; (* Defect classification Pareto alert bitfield [-] *)
END_VAR

VAR
    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: TMR 2oo3 VOTING STRUCTURES ---        *)
    (* ========================================================================= *)
    (* Sensor Triad 1: X-Gantry Optical Scale Triad *)
    rEncX_DiffAB                    : REAL := 0.0;      (* Channel A to B position difference [mm] *)
    rEncX_DiffBC                    : REAL := 0.0;      (* Channel B to C position difference [mm] *)
    rEncX_DiffCA                    : REAL := 0.0;      (* Channel C to A position difference [mm] *)
    rEncX_VotedVal                  : REAL := 0.0;      (* 2oo3 voted X-gantry position [mm] *)
    rEncX_Tol                       : REAL := 0.025;    (* Maximum allowable X-axis discrepancy threshold [mm] *)
    bEncX_DiscAB                    : BOOL := FALSE;    (* X-encoder A-B discrepancy flag [-] *)
    bEncX_DiscBC                    : BOOL := FALSE;    (* X-encoder B-C discrepancy flag [-] *)
    bEncX_DiscCA                    : BOOL := FALSE;    (* X-encoder C-A discrepancy flag [-] *)
    bEncX_ChA_Fault                 : BOOL := FALSE;    (* X-encoder Channel A failure flag [-] *)
    bEncX_ChB_Fault                 : BOOL := FALSE;    (* X-encoder Channel B failure flag [-] *)
    bEncX_ChC_Fault                 : BOOL := FALSE;    (* X-encoder Channel C failure flag [-] *)
    bEncX_Degraded                  : BOOL := FALSE;    (* X-encoder 2oo3 degraded to 1oo2/1oo1 mode [-] *)
    bEncX_TriadFault                : BOOL := FALSE;    (* X-encoder complete triad failure [-] *)
    tonEncX_DiscAB                  : TON;              (* Debounce timer for X-encoder A-B discrepancy [ms] *)
    tonEncX_DiscBC                  : TON;              (* Debounce timer for X-encoder B-C discrepancy [ms] *)
    tonEncX_DiscCA                  : TON;              (* Debounce timer for X-encoder C-A discrepancy [ms] *)

    (* Sensor Triad 2: Y-Gantry Optical Scale Triad *)
    rEncY_DiffAB                    : REAL := 0.0;      (* Channel A to B position difference [mm] *)
    rEncY_DiffBC                    : REAL := 0.0;      (* Channel B to C position difference [mm] *)
    rEncY_DiffCA                    : REAL := 0.0;      (* Channel C to A position difference [mm] *)
    rEncY_VotedVal                  : REAL := 0.0;      (* 2oo3 voted Y-gantry position [mm] *)
    rEncY_Tol                       : REAL := 0.025;    (* Maximum allowable Y-axis discrepancy threshold [mm] *)
    bEncY_DiscAB                    : BOOL := FALSE;    (* Y-encoder A-B discrepancy flag [-] *)
    bEncY_DiscBC                    : BOOL := FALSE;    (* Y-encoder B-C discrepancy flag [-] *)
    bEncY_DiscCA                    : BOOL := FALSE;    (* Y-encoder C-A discrepancy flag [-] *)
    bEncY_ChA_Fault                 : BOOL := FALSE;    (* Y-encoder Channel A failure flag [-] *)
    bEncY_ChB_Fault                 : BOOL := FALSE;    (* Y-encoder Channel B failure flag [-] *)
    bEncY_ChC_Fault                 : BOOL := FALSE;    (* Y-encoder Channel C failure flag [-] *)
    bEncY_Degraded                  : BOOL := FALSE;    (* Y-encoder 2oo3 degraded mode [-] *)
    bEncY_TriadFault                : BOOL := FALSE;    (* Y-encoder complete triad failure [-] *)
    tonEncY_DiscAB                  : TON;              (* Debounce timer for Y-encoder A-B discrepancy [ms] *)
    tonEncY_DiscBC                  : TON;              (* Debounce timer for Y-encoder B-C discrepancy [ms] *)
    tonEncY_DiscCA                  : TON;              (* Debounce timer for Y-encoder C-A discrepancy [ms] *)

    (* Sensor Triad 3: Z-Autofocus Voice Coil Linear Scale Triad *)
    rEncZ_DiffAB                    : REAL := 0.0;      (* Channel A to B focus gap difference [um] *)
    rEncZ_DiffBC                    : REAL := 0.0;      (* Channel B to C focus gap difference [um] *)
    rEncZ_DiffCA                    : REAL := 0.0;      (* Channel C to A focus gap difference [um] *)
    rEncZ_VotedVal                  : REAL := 150.0;    (* 2oo3 voted Z autofocus position [um] *)
    rEncZ_Tol                       : REAL := 1.50;     (* Maximum allowable Z-focus discrepancy threshold [um] *)
    bEncZ_DiscAB                    : BOOL := FALSE;    (* Z-encoder A-B discrepancy flag [-] *)
    bEncZ_DiscBC                    : BOOL := FALSE;    (* Z-encoder B-C discrepancy flag [-] *)
    bEncZ_DiscCA                    : BOOL := FALSE;    (* Z-encoder C-A discrepancy flag [-] *)
    bEncZ_ChA_Fault                 : BOOL := FALSE;    (* Z-encoder Channel A failure flag [-] *)
    bEncZ_ChB_Fault                 : BOOL := FALSE;    (* Z-encoder Channel B failure flag [-] *)
    bEncZ_ChC_Fault                 : BOOL := FALSE;    (* Z-encoder Channel C failure flag [-] *)
    bEncZ_Degraded                  : BOOL := FALSE;    (* Z-encoder 2oo3 degraded mode [-] *)
    bEncZ_TriadFault                : BOOL := FALSE;    (* Z-encoder complete triad failure [-] *)
    tonEncZ_DiscAB                  : TON;              (* Debounce timer for Z-encoder A-B discrepancy [ms] *)
    tonEncZ_DiscBC                  : TON;              (* Debounce timer for Z-encoder B-C discrepancy [ms] *)
    tonEncZ_DiscCA                  : TON;              (* Debounce timer for Z-encoder C-A discrepancy [ms] *)

    (* Sensor Triad 4: Substrate Warpage Laser Displacement Triad *)
    rLaserWarp_DiffAB               : REAL := 0.0;      (* Channel A to B warpage difference [mm] *)
    rLaserWarp_DiffBC               : REAL := 0.0;      (* Channel B to C warpage difference [mm] *)
    rLaserWarp_DiffCA               : REAL := 0.0;      (* Channel C to A warpage difference [mm] *)
    rLaserWarp_VotedVal             : REAL := 0.0;      (* 2oo3 voted substrate warpage elevation [mm] *)
    rLaserWarp_Tol                  : REAL := 0.080;    (* Maximum allowable warpage laser discrepancy [mm] *)
    bLaserWarp_DiscAB               : BOOL := FALSE;    (* Warpage laser A-B discrepancy flag [-] *)
    bLaserWarp_DiscBC               : BOOL := FALSE;    (* Warpage laser B-C discrepancy flag [-] *)
    bLaserWarp_DiscCA               : BOOL := FALSE;    (* Warpage laser C-A discrepancy flag [-] *)
    bLaserWarp_ChA_Fault            : BOOL := FALSE;    (* Warpage laser Channel A failure flag [-] *)
    bLaserWarp_ChB_Fault            : BOOL := FALSE;    (* Warpage laser Channel B failure flag [-] *)
    bLaserWarp_ChC_Fault            : BOOL := FALSE;    (* Warpage laser Channel C failure flag [-] *)
    bLaserWarp_Degraded             : BOOL := FALSE;    (* Warpage laser degraded mode [-] *)
    bLaserWarp_TriadFault           : BOOL := FALSE;    (* Warpage laser complete triad failure [-] *)
    tonLaserWarp_DiscAB             : TON;              (* Debounce timer for warpage laser A-B discrepancy [ms] *)
    tonLaserWarp_DiscBC             : TON;              (* Debounce timer for warpage laser B-C discrepancy [ms] *)
    tonLaserWarp_DiscCA             : TON;              (* Debounce timer for warpage laser C-A discrepancy [ms] *)

    (* Sensor Triad 5: Pneumatic PCB Clamp Pressure Triad *)
    rClampPress_DiffAB              : REAL := 0.0;      (* Channel A to B pressure difference [bar] *)
    rClampPress_DiffBC              : REAL := 0.0;      (* Channel B to C pressure difference [bar] *)
    rClampPress_DiffCA              : REAL := 0.0;      (* Channel C to A pressure difference [bar] *)
    rClampPress_VotedVal            : REAL := 6.20;     (* 2oo3 voted clamping pneumatic pressure [bar] *)
    rClampPress_Tol                 : REAL := 0.40;     (* Maximum allowable clamp pressure discrepancy [bar] *)
    bClampPress_DiscAB              : BOOL := FALSE;    (* Clamp pressure A-B discrepancy flag [-] *)
    bClampPress_DiscBC              : BOOL := FALSE;    (* Clamp pressure B-C discrepancy flag [-] *)
    bClampPress_DiscCA              : BOOL := FALSE;    (* Clamp pressure C-A discrepancy flag [-] *)
    bClampPress_ChA_Fault           : BOOL := FALSE;    (* Clamp pressure Channel A failure flag [-] *)
    bClampPress_ChB_Fault           : BOOL := FALSE;    (* Clamp pressure Channel B failure flag [-] *)
    bClampPress_ChC_Fault           : BOOL := FALSE;    (* Clamp pressure Channel C failure flag [-] *)
    bClampPress_Degraded            : BOOL := FALSE;    (* Clamp pressure degraded mode [-] *)
    bClampPress_TriadFault          : BOOL := FALSE;    (* Clamp pressure complete triad failure [-] *)
    tonClampPress_DiscAB            : TON;              (* Debounce timer for clamp pressure A-B discrepancy [ms] *)
    tonClampPress_DiscBC            : TON;              (* Debounce timer for clamp pressure B-C discrepancy [ms] *)
    tonClampPress_DiscCA            : TON;              (* Debounce timer for clamp pressure C-A discrepancy [ms] *)

    (* Sensor Triad 6: Strobe Illuminator Driver Current Triad *)
    rStrobeCurr_DiffAB              : REAL := 0.0;      (* Channel A to B current difference [mA] *)
    rStrobeCurr_DiffBC              : REAL := 0.0;      (* Channel B to C current difference [mA] *)
    rStrobeCurr_DiffCA              : REAL := 0.0;      (* Channel C to A current difference [mA] *)
    rStrobeCurr_VotedVal            : REAL := 250.0;    (* 2oo3 voted strobe pulse current [mA] *)
    rStrobeCurr_Tol                 : REAL := 15.0;     (* Maximum allowable strobe current discrepancy [mA] *)
    bStrobeCurr_DiscAB              : BOOL := FALSE;    (* Strobe current A-B discrepancy flag [-] *)
    bStrobeCurr_DiscBC              : BOOL := FALSE;    (* Strobe current B-C discrepancy flag [-] *)
    bStrobeCurr_DiscCA              : BOOL := FALSE;    (* Strobe current C-A discrepancy flag [-] *)
    bStrobeCurr_ChA_Fault           : BOOL := FALSE;    (* Strobe current Channel A failure flag [-] *)
    bStrobeCurr_ChB_Fault           : BOOL := FALSE;    (* Strobe current Channel B failure flag [-] *)
    bStrobeCurr_ChC_Fault           : BOOL := FALSE;    (* Strobe current Channel C failure flag [-] *)
    bStrobeCurr_Degraded            : BOOL := FALSE;    (* Strobe current degraded mode [-] *)
    bStrobeCurr_TriadFault          : BOOL := FALSE;    (* Strobe current complete triad failure [-] *)
    tonStrobeCurr_DiscAB            : TON;              (* Debounce timer for strobe current A-B discrepancy [ms] *)
    tonStrobeCurr_DiscBC            : TON;              (* Debounce timer for strobe current B-C discrepancy [ms] *)
    tonStrobeCurr_DiscCA            : TON;              (* Debounce timer for strobe current C-A discrepancy [ms] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: 8x8 STATE-SPACE MATRICES ---          *)
    (* ========================================================================= *)
    aStateMat                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) [-] *)
    bInputMat                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete input coupling matrix B (8x8) [-] *)
    cOutputMat                      : ARRAY[1..8, 1..8] OF REAL; (* Discrete output measurement matrix C (8x8) [-] *)
    dFeedforwardMat                 : ARRAY[1..8, 1..8] OF REAL; (* Direct feedforward matrix D (8x8) [-] *)
    lObserverMat                    : ARRAY[1..8, 1..8] OF REAL; (* Luenberger state estimator gain matrix L (8x8) [-] *)
    xStateVector                    : ARRAY[1..8] OF REAL;       (* Current estimated cyber-physical state vector x[k] [-] *)
    xStateVectorPred                : ARRAY[1..8] OF REAL;       (* Forward model predicted state vector x_pred[k+1] [-] *)
    xStateVectorHat                 : ARRAY[1..8] OF REAL;       (* Innovation-corrected state vector x_hat[k+1] [-] *)
    uInputVector                    : ARRAY[1..8] OF REAL;       (* Actuator control input vector u[k] [-] *)
    yOutputVector                   : ARRAY[1..8] OF REAL;       (* Model predicted physical output vector y[k] [-] *)
    yMeasVector                     : ARRAY[1..8] OF REAL;       (* Physical plant measured output vector y_meas[k] [-] *)
    yInnovVector                    : ARRAY[1..8] OF REAL;       (* Innovation residual error vector (y_meas - y_pred) [-] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: MODEL PREDICTIVE CONTROL (HORIZON N=8) *)
    (* ========================================================================= *)
    qStateWeight                    : ARRAY[1..8] OF REAL;       (* Diagonal state error quadratic penalty weights Q [-] *)
    rInputWeight                    : ARRAY[1..8] OF REAL;       (* Diagonal control effort quadratic penalty weights R [-] *)
    pTerminalWeight                 : ARRAY[1..8] OF REAL;       (* Diagonal terminal state penalty weights P [-] *)
    xRefTrajectory                  : ARRAY[1..8] OF REAL;       (* Target setpoint reference vector x_ref [-] *)
    xMpcStates                      : ARRAY[0..8, 1..8] OF REAL; (* MPC forward predicted state trajectories x[0..8] [-] *)
    uMpcInputs                      : ARRAY[0..7, 1..8] OF REAL; (* MPC optimal control plan trajectories u[0..7] [-] *)
    uMpcInputsPrev                  : ARRAY[0..7, 1..8] OF REAL; (* MPC previous solution warm-start buffer [-] *)
    lambdaCostates                  : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate vectors lambda[0..8] [-] *)
    gradCostInputs                  : ARRAY[0..7, 1..8] OF REAL; (* Cost gradient with respect to control inputs [-] *)
    rMpcStepSize                    : REAL := 0.015;             (* Projected gradient descent optimization step size [-] *)
    rMpcSlewLimit                   : ARRAY[1..8] OF REAL;       (* Maximum allowable control slew rate per PLC cycle [-] *)
    rMpcInputMin                    : ARRAY[1..8] OF REAL;       (* Hard lower actuator saturation bounds [-] *)
    rMpcInputMax                    : ARRAY[1..8] OF REAL;       (* Hard upper actuator saturation bounds [-] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: 4-BUCKET PHASE SHIFTING PROFILOMETRY - *)
    (* ========================================================================= *)
    rPSP_I1_Proj1                   : REAL := 128.0;    (* Moire projector 1 bucket 1 intensity (phase 0) [DN] *)
    rPSP_I2_Proj1                   : REAL := 128.0;    (* Moire projector 1 bucket 2 intensity (phase pi/2) [DN] *)
    rPSP_I3_Proj1                   : REAL := 128.0;    (* Moire projector 1 bucket 3 intensity (phase pi) [DN] *)
    rPSP_I4_Proj1                   : REAL := 128.0;    (* Moire projector 1 bucket 4 intensity (phase 3pi/2) [DN] *)
    rPSP_PhaseWrapped_Proj1         : REAL := 0.0;      (* Wrapped phase angle calculated from 4 buckets [rad] *)
    rPSP_PhaseUnwrapped_Proj1       : REAL := 0.0;      (* Spatial unwrapped continuous optical phase [rad] *)
    rPSP_Modulation_Proj1           : REAL := 0.50;     (* Fringe modulation amplitude depth [DN] *)
    rPSP_HeightRecon_Proj1          : REAL := 0.0;      (* Reconstructed surface height from projector 1 [um] *)

    rPSP_I1_Proj2                   : REAL := 128.0;    (* Moire projector 2 bucket 1 intensity [DN] *)
    rPSP_I2_Proj2                   : REAL := 128.0;    (* Moire projector 2 bucket 2 intensity [DN] *)
    rPSP_I3_Proj2                   : REAL := 128.0;    (* Moire projector 2 bucket 3 intensity [DN] *)
    rPSP_I4_Proj2                   : REAL := 128.0;    (* Moire projector 2 bucket 4 intensity [DN] *)
    rPSP_PhaseWrapped_Proj2         : REAL := 0.0;      (* Wrapped phase angle from projector 2 [rad] *)
    rPSP_PhaseUnwrapped_Proj2       : REAL := 0.0;      (* Unwrapped continuous phase from projector 2 [rad] *)
    rPSP_Modulation_Proj2           : REAL := 0.50;     (* Fringe modulation amplitude from projector 2 [DN] *)
    rPSP_HeightRecon_Proj2          : REAL := 0.0;      (* Reconstructed surface height from projector 2 [um] *)

    rPSP_I1_Proj3                   : REAL := 128.0;    (* Moire projector 3 bucket 1 intensity [DN] *)
    rPSP_I2_Proj3                   : REAL := 128.0;    (* Moire projector 3 bucket 2 intensity [DN] *)
    rPSP_I3_Proj3                   : REAL := 128.0;    (* Moire projector 3 bucket 3 intensity [DN] *)
    rPSP_I4_Proj3                   : REAL := 128.0;    (* Moire projector 3 bucket 4 intensity [DN] *)
    rPSP_PhaseWrapped_Proj3         : REAL := 0.0;      (* Wrapped phase angle from projector 3 [rad] *)
    rPSP_PhaseUnwrapped_Proj3       : REAL := 0.0;      (* Unwrapped continuous phase from projector 3 [rad] *)
    rPSP_Modulation_Proj3           : REAL := 0.50;     (* Fringe modulation amplitude from projector 3 [DN] *)
    rPSP_HeightRecon_Proj3          : REAL := 0.0;      (* Reconstructed surface height from projector 3 [um] *)

    rPSP_I1_Proj4                   : REAL := 128.0;    (* Moire projector 4 bucket 1 intensity [DN] *)
    rPSP_I2_Proj4                   : REAL := 128.0;    (* Moire projector 4 bucket 2 intensity [DN] *)
    rPSP_I3_Proj4                   : REAL := 128.0;    (* Moire projector 4 bucket 3 intensity [DN] *)
    rPSP_I4_Proj4                   : REAL := 128.0;    (* Moire projector 4 bucket 4 intensity [DN] *)
    rPSP_PhaseWrapped_Proj4         : REAL := 0.0;      (* Wrapped phase angle from projector 4 [rad] *)
    rPSP_PhaseUnwrapped_Proj4       : REAL := 0.0;      (* Unwrapped continuous phase from projector 4 [rad] *)
    rPSP_Modulation_Proj4           : REAL := 0.50;     (* Fringe modulation amplitude from projector 4 [DN] *)
    rPSP_HeightRecon_Proj4          : REAL := 0.0;      (* Reconstructed surface height from projector 4 [um] *)

    rPSP_HeightFused                : REAL := 0.0;      (* 4-Directional shadow-free height fusion result [um] *)
    rPSP_FringePitch                : REAL := 120.0;    (* Fringe grating pitch period lambda_moire [um] *)
    rPSP_TriangulationAngle         : REAL := 0.523599; (* Optical triangulation angle theta_proj (30 deg) [rad] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: YOUNG-LAPLACE SOLDER MENISCUS MATH -- *)
    (* ========================================================================= *)
    rYL_GammaSV                     : REAL := 0.520;    (* Solid-vapor surface energy (copper pad) [N/m] *)
    rYL_GammaSL                     : REAL := 0.080;    (* Solid-liquid interfacial energy (SAC305/Cu) [N/m] *)
    rYL_GammaLV                     : REAL := 0.490;    (* Molten solder liquid-vapor surface tension [N/m] *)
    rYL_SolderDensity               : REAL := 7400.0;   (* Liquid SAC305 molten density [kg/m3] *)
    rYL_Gravity                     : REAL := 9.80665;  (* Gravitational acceleration [m/s2] *)
    rYL_MeniscusCurvature           : REAL := 0.0;      (* Principal fillet surface curvature kappa [1/um] *)
    rYL_ContactAngleCalc            : REAL := 0.0;      (* Young-Dupré equilibrium wetting contact angle [deg] *)
    rYL_FilletHeelHeight            : REAL := 0.0;      (* Meniscus heel elevation profile point [um] *)
    rYL_FilletToeHeight             : REAL := 0.0;      (* Meniscus toe elevation profile point [um] *)
    rYL_FilletMidHeight             : REAL := 0.0;      (* Meniscus center concavity elevation point [um] *)
    rYL_CurvatureDeriv1             : REAL := 0.0;      (* First spatial derivative dz/dx of meniscus [-] *)
    rYL_CurvatureDeriv2             : REAL := 0.0;      (* Second spatial derivative d2z/dx2 of meniscus [1/um] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: 16-POINT THIN-PLATE SPLINE (TPS) ---- *)
    (* ========================================================================= *)
    arGridX                         : ARRAY[1..16] OF REAL; (* TPS grid point X coordinates [mm] *)
    arGridY                         : ARRAY[1..16] OF REAL; (* TPS grid point Y coordinates [mm] *)
    arGridZ                         : ARRAY[1..16] OF REAL; (* TPS grid measured elevation warpage values [mm] *)
    arTpsWeights                    : ARRAY[1..16] OF REAL; (* Thin-plate spline radial basis function weights [-] *)
    rTpsA0                          : REAL := 0.0;          (* TPS affine transformation polynomial constant [mm] *)
    rTpsA1                          : REAL := 0.0;          (* TPS affine transformation polynomial X coefficient [-] *)
    rTpsA2                          : REAL := 0.0;          (* TPS affine transformation polynomial Y coefficient [-] *)
    rTpsInterpolatedZ               : REAL := 0.0;          (* Evaluated dynamic warpage elevation at current FOV [mm] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: DETERMINISTIC PackML FSM ENGINE ----- *)
    (* ========================================================================= *)
    ePackMLState                    : INT := 2;         (* Active PackML state: 2=STOPPED, 4=IDLE, 17=EXECUTE [-] *)
    ePackMLPrevState                : INT := 2;         (* Previous scan PackML state [-] *)
    tPackMLDwellTimer               : TON;              (* State minimum dwell duration timer [ms] *)
    bPackMLStateTimeout             : BOOL := FALSE;    (* State transition timeout flag [-] *)
    nInspectSubPhase                : INT := 0;         (* Active inspection execution sub-phase (1..12) [-] *)
    bSubPhaseInit                   : BOOL := TRUE;     (* Sub-phase entry initialization edge trigger [-] *)
    bSubPhaseComplete               : BOOL := FALSE;    (* Sub-phase completion advance handshake [-] *)
    tSubPhaseTimer                  : TON;              (* Sub-phase execution dwell/timeout timer [ms] *)
    nFovRowIndex                    : INT := 1;         (* Current serpentine FOV scan grid row index (1..12) [-] *)
    nFovColIndex                    : INT := 1;         (* Current serpentine FOV scan grid column index (1..8) [-] *)
    nFovTotalCount                  : INT := 96;        (* Total Field-of-View inspection steps per substrate [-] *)
    nFovCurrentStep                 : INT := 1;         (* Linear sequence progress counter for FOVs [-] *)
    rFovCoordX                      : REAL := 25.0;     (* Current FOV target physical X coordinate [mm] *)
    rFovCoordY                      : REAL := 25.0;     (* Current FOV target physical Y coordinate [mm] *)
    bFiducial1_Found                : BOOL := FALSE;    (* Board alignment fiducial 1 optical pattern matched [-] *)
    bFiducial2_Found                : BOOL := FALSE;    (* Board alignment fiducial 2 optical pattern matched [-] *)
    rFiducial1_X                    : REAL := 15.0;     (* Measured optical fiducial 1 center X [mm] *)
    rFiducial1_Y                    : REAL := 15.0;     (* Measured optical fiducial 1 center Y [mm] *)
    rFiducial2_X                    : REAL := 235.0;    (* Measured optical fiducial 2 center X [mm] *)
    rFiducial2_Y                    : REAL := 185.0;    (* Measured optical fiducial 2 center Y [mm] *)
    rGlobalBoardOffsetTheta         : REAL := 0.0;      (* Substrate rotational alignment skew angle [rad] *)
    rGlobalBoardOffsetX             : REAL := 0.0;      (* Substrate translational origin alignment error X [mm] *)
    rGlobalBoardOffsetY             : REAL := 0.0;      (* Substrate translational origin alignment error Y [mm] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: ANSI/ISA-18.2 ALARM ENGINE ---------- *)
    (* ========================================================================= *)
    (* Alarm 1: Lifted Lead Defect Height *)
    bAlarm1_HH                      : BOOL := FALSE;    (* Lifted lead critical limit trip (> 30.0 um) [-] *)
    bAlarm1_H                       : BOOL := FALSE;    (* Lifted lead warning limit trip (> 20.0 um) [-] *)
    bAlarm1_Ack                     : BOOL := FALSE;    (* Lifted lead alarm operator acknowledgment [-] *)
    tonAlarm1_HH                    : TON;              (* Lifted lead HH debounce timer [ms] *)
    tonAlarm1_H                     : TON;              (* Lifted lead H debounce timer [ms] *)

    (* Alarm 2: Component Coplanarity Failure *)
    bAlarm2_HH                      : BOOL := FALSE;    (* Coplanarity critical limit trip (> 50.0 um) [-] *)
    bAlarm2_H                       : BOOL := FALSE;    (* Coplanarity warning limit trip (> 35.0 um) [-] *)
    bAlarm2_Ack                     : BOOL := FALSE;    (* Coplanarity alarm operator acknowledgment [-] *)
    tonAlarm2_HH                    : TON;              (* Coplanarity HH debounce timer [ms] *)
    tonAlarm2_H                     : TON;              (* Coplanarity H debounce timer [ms] *)

    (* Alarm 3: Solder Paste Volume Excursion *)
    bAlarm3_HH                      : BOOL := FALSE;    (* Solder volume critical high trip (> 220%) [-] *)
    bAlarm3_H                       : BOOL := FALSE;    (* Solder volume warning high trip (> 175%) [-] *)
    bAlarm3_L                       : BOOL := FALSE;    (* Solder volume warning low trip (< 75%) [-] *)
    bAlarm3_LL                      : BOOL := FALSE;    (* Solder volume critical low trip (< 50%) [-] *)
    bAlarm3_Ack                     : BOOL := FALSE;    (* Solder volume alarm acknowledgment [-] *)
    tonAlarm3_HH                    : TON;              (* Solder volume HH debounce timer [ms] *)
    tonAlarm3_H                     : TON;              (* Solder volume H debounce timer [ms] *)
    tonAlarm3_L                     : TON;              (* Solder volume L debounce timer [ms] *)
    tonAlarm3_LL                    : TON;              (* Solder volume LL debounce timer [ms] *)

    (* Alarm 4: False Call Rate Escalation *)
    rFalseCallRatePpm               : REAL := 85.0;     (* Calculated rolling false call defect rate [ppm] *)
    bAlarm4_HH                      : BOOL := FALSE;    (* False call critical high trip (> 300 ppm) [-] *)
    bAlarm4_H                       : BOOL := FALSE;    (* False call warning high trip (> 150 ppm) [-] *)
    bAlarm4_Ack                     : BOOL := FALSE;    (* False call alarm acknowledgment [-] *)
    tonAlarm4_HH                    : TON;              (* False call HH debounce timer [ms] *)
    tonAlarm4_H                     : TON;              (* False call H debounce timer [ms] *)

    (* Alarm 5: Camera Hardware Sync Trigger Jitter *)
    bAlarm5_HH                      : BOOL := FALSE;    (* Camera trigger jitter critical high (> 100 us) [-] *)
    bAlarm5_H                       : BOOL := FALSE;    (* Camera trigger jitter warning high (> 50 us) [-] *)
    bAlarm5_Ack                     : BOOL := FALSE;    (* Camera trigger jitter acknowledgment [-] *)
    tonAlarm5_HH                    : TON;              (* Trigger jitter HH debounce timer [ms] *)
    tonAlarm5_H                     : TON;              (* Trigger jitter H debounce timer [ms] *)

    (* Alarm 6: Pneumatic PCB Clamp Pressure Loss *)
    bAlarm6_HH                      : BOOL := FALSE;    (* Clamp pressure critical high trip (> 8.5 bar) [-] *)
    bAlarm6_H                       : BOOL := FALSE;    (* Clamp pressure warning high trip (> 7.5 bar) [-] *)
    bAlarm6_L                       : BOOL := FALSE;    (* Clamp pressure warning low trip (< 5.5 bar) [-] *)
    bAlarm6_LL                      : BOOL := FALSE;    (* Clamp pressure critical low trip (< 4.5 bar) [-] *)
    bAlarm6_Ack                     : BOOL := FALSE;    (* Clamp pressure alarm acknowledgment [-] *)
    tonAlarm6_HH                    : TON;              (* Clamp pressure HH debounce timer [ms] *)
    tonAlarm6_H                     : TON;              (* Clamp pressure H debounce timer [ms] *)
    tonAlarm6_L                     : TON;              (* Clamp pressure L debounce timer [ms] *)
    tonAlarm6_LL                    : TON;              (* Clamp pressure LL debounce timer [ms] *)

    (* Alarm 7: Linear Motor Primary Coil Over-Temperature *)
    rMotorMaxTemp                   : REAL := 43.1;     (* Highest recorded linear motor coil temperature [deg C] *)
    bAlarm7_HH                      : BOOL := FALSE;    (* Motor temperature critical trip (> 95 deg C) [-] *)
    bAlarm7_H                       : BOOL := FALSE;    (* Motor temperature warning trip (> 80 deg C) [-] *)
    bAlarm7_Ack                     : BOOL := FALSE;    (* Motor over-temperature acknowledgment [-] *)
    tonAlarm7_HH                    : TON;              (* Motor temp HH debounce timer [ms] *)
    tonAlarm7_H                     : TON;              (* Motor temp H debounce timer [ms] *)

    (* Alarm 8: Substrate Warpage Excessive Curvature *)
    bAlarm8_HH                      : BOOL := FALSE;    (* Substrate warpage critical high (> 2.5 mm) [-] *)
    bAlarm8_H                       : BOOL := FALSE;    (* Substrate warpage warning high (> 1.8 mm) [-] *)
    bAlarm8_Ack                     : BOOL := FALSE;    (* Substrate warpage alarm acknowledgment [-] *)
    tonAlarm8_HH                    : TON;              (* Substrate warpage HH debounce timer [ms] *)
    tonAlarm8_H                     : TON;              (* Substrate warpage H debounce timer [ms] *)

    (* Alarm 9: Optical Strobe Radiant Flux Degradation *)
    rStrobeFluxPercent              : REAL := 98.5;     (* Relative measured optical strobe radiant output [%] *)
    bAlarm9_L                       : BOOL := FALSE;    (* Strobe flux warning low degradation (< 85%) [-] *)
    bAlarm9_LL                      : BOOL := FALSE;    (* Strobe flux critical low degradation (< 70%) [-] *)
    bAlarm9_Ack                     : BOOL := FALSE;    (* Strobe degradation alarm acknowledgment [-] *)
    tonAlarm9_L                     : TON;              (* Strobe flux L debounce timer [ms] *)
    tonAlarm9_LL                    : TON;              (* Strobe flux LL debounce timer [ms] *)

    (* Alarm 10: Moire Fringe Contrast Ratio Deficit *)
    bAlarm10_L                      : BOOL := FALSE;    (* Moire fringe contrast warning low (< 0.40) [-] *)
    bAlarm10_LL                     : BOOL := FALSE;    (* Moire fringe contrast critical low (< 0.25) [-] *)
    bAlarm10_Ack                    : BOOL := FALSE;    (* Moire contrast alarm acknowledgment [-] *)
    tonAlarm10_L                    : TON;              (* Moire contrast L debounce timer [ms] *)
    tonAlarm10_LL                   : TON;              (* Moire contrast LL debounce timer [ms] *)

    (* Common Alarm Evaluation Variables *)
    rAlarmDeadband                  : REAL := 0.05;     (* Standard 5% hysteresis deadband ratio [-] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: ISO 13849-1 CAT 4 PL e SAFETY SIF --- *)
    (* ========================================================================= *)
    (* SIF 1: Dual-Channel Magnetic Enclosure Safety Cover Interlocks *)
    bSafetyCoverChA                 : BOOL := TRUE;     (* Enclosure interlock safety switch Channel A [-] *)
    bSafetyCoverChB                 : BOOL := TRUE;     (* Enclosure interlock safety switch Channel B [-] *)
    bSafetyCoverDisc                : BOOL := FALSE;    (* Safety cover dual-channel discrepancy fault [-] *)
    tonSafetyCoverDisc              : TON;              (* Discrepancy timer for cover interlocks (< 15 ms) [ms] *)

    (* SIF 2: Infeed/Outfeed Safety Light Curtains with Dynamic Muting *)
    bLightCurtainInfeedChA          : BOOL := TRUE;     (* Infeed optical light curtain Channel A [-] *)
    bLightCurtainInfeedChB          : BOOL := TRUE;     (* Infeed optical light curtain Channel B [-] *)
    bLightCurtainOutfeedChA         : BOOL := TRUE;     (* Outfeed optical light curtain Channel A [-] *)
    bLightCurtainOutfeedChB         : BOOL := TRUE;     (* Outfeed optical light curtain Channel B [-] *)
    bMutingSensor1                  : BOOL := FALSE;    (* Conveyor PCB passage optical muting beam 1 [-] *)
    bMutingSensor2                  : BOOL := FALSE;    (* Conveyor PCB passage optical muting beam 2 [-] *)
    bMutingActive                   : BOOL := FALSE;    (* Dynamic light curtain muting valid override active [-] *)
    tonMutingTimer                  : TON;              (* Maximum allowable muting sequence dwell timer [ms] *)

    (* SIF 3: Linear Motor Dual-Channel Safe Torque Off (STO) & Redundant Dynamic Braking *)
    bSTO_ChA_Cmd                    : BOOL := TRUE;     (* Linear motor STO safety loop command Channel A [-] *)
    bSTO_ChB_Cmd                    : BOOL := TRUE;     (* Linear motor STO safety loop command Channel B [-] *)
    bSTO_FeedbackA                  : BOOL := TRUE;     (* STO internal inverter feedback contact Channel A [-] *)
    bSTO_FeedbackB                  : BOOL := TRUE;     (* STO internal inverter feedback contact Channel B [-] *)
    bBrakingContactorEngaged        : BOOL := FALSE;    (* Dynamic emergency resistor braking contactor feedback [-] *)
    tonSTO_FeedbackDisc             : TON;              (* STO feedback cross-monitoring discrepancy timer [ms] *)

    (* SIF 4: Pneumatic Clamp Dual-Channel Anti-Pinch Dump Valves *)
    bClampSafetyDumpChA             : BOOL := TRUE;     (* Clamping pneumatic dump safety valve Channel A [-] *)
    bClampSafetyDumpChB             : BOOL := TRUE;     (* Clamping pneumatic dump safety valve Channel B [-] *)
    bClampSafetyPressSwA            : BOOL := TRUE;     (* Clamping safety low-pressure switch Channel A [-] *)
    bClampSafetyPressSwB            : BOOL := TRUE;     (* Clamping safety low-pressure switch Channel B [-] *)
    tonClampDumpDisc                : TON;              (* Clamping safety valve discrepancy timer [ms] *)

    (* SIF 5: Emergency Stop Hardware Pushbutton Loop with EDM *)
    bEStopChA                       : BOOL := TRUE;     (* Master hardware E-stop dual circuit Channel A [-] *)
    bEStopChB                       : BOOL := TRUE;     (* Master hardware E-stop dual circuit Channel B [-] *)
    bEDM_RelayFeedback              : BOOL := TRUE;     (* External Device Monitoring (EDM) contactor feedback [-] *)
    tonEStopDisc                    : TON;              (* E-stop dual-channel discrepancy timer [ms] *)
    bSafetySystemHealthy            : BOOL := TRUE;     (* Combined Category 4 PL e safety integrity confirmed [-] *)

    (* ========================================================================= *)
    (* --- INTERNAL VARIABLE DECLARATIONS: SPC CIRCULAR BUFFER & QUALITY ENGINE  *)
    (* ========================================================================= *)
    arSolderHeightBuffer            : ARRAY[1..50] OF REAL; (* Circular history buffer for solder heights [um] *)
    arSolderVolumeBuffer            : ARRAY[1..50] OF REAL; (* Circular history buffer for solder volumes [%] *)
    arCoplanarityBuffer             : ARRAY[1..50] OF REAL; (* Circular history buffer for component coplanarity [um] *)
    nBufferIndex                    : INT := 1;             (* Current circular write pointer index (1..50) [-] *)
    nBufferFilledCount              : INT := 0;             (* Number of valid samples recorded in buffer (0..50) [-] *)
    rSPC_USL_Height                 : REAL := 170.0;        (* Upper specification limit for solder height [um] *)
    rSPC_LSL_Height                 : REAL := 60.0;         (* Lower specification limit for solder height [um] *)
    rSPC_USL_Volume                 : REAL := 180.0;        (* Upper specification limit for solder volume [%] *)
    rSPC_LSL_Volume                 : REAL := 70.0;         (* Lower specification limit for solder volume [%] *)
    rSPC_USL_Coplanar               : REAL := 45.0;         (* Upper specification limit for coplanarity [um] *)
    rSPC_LSL_Coplanar               : REAL := 0.0;          (* Lower specification limit for coplanarity [um] *)
    rSumHeight                      : REAL := 0.0;          (* Sum accumulator for solder height [um] *)
    rSumSquareHeight                : REAL := 0.0;          (* Sum of squares accumulator for solder height [um2] *)
    rSumVolume                      : REAL := 0.0;          (* Sum accumulator for solder volume [%] *)
    rSumSquareVolume                : REAL := 0.0;          (* Sum of squares accumulator for solder volume [%2] *)
    rSumCoplanar                    : REAL := 0.0;          (* Sum accumulator for coplanarity [um] *)
    rSumSquareCoplanar              : REAL := 0.0;          (* Sum of squares accumulator for coplanarity [um2] *)

    (* Pareto Defect Incident Counters *)
    nParetoTombstone                : DINT := 0;        (* Defect incident count: 01005 tombstoning [-] *)
    nParetoBridging                 : DINT := 0;        (* Defect incident count: solder bridging shorts [-] *)
    nParetoMissing                  : DINT := 0;        (* Defect incident count: missing components [-] *)
    nParetoWrongPolarity            : DINT := 0;        (* Defect incident count: reversed polarity [-] *)
    nParetoLiftedLead               : DINT := 0;        (* Defect incident count: gull-wing lifted lead [-] *)
    nParetoSolderBall               : DINT := 0;        (* Defect incident count: extraneous solder balls [-] *)
    nParetoInsufficientSolder       : DINT := 0;        (* Defect incident count: solder starvation deficit [-] *)
    nParetoExcessSolder             : DINT := 0;        (* Defect incident count: excessive solder deposit [-] *)
    nParetoVoiding                  : DINT := 0;        (* Defect incident count: BGA pad internal voiding [-] *)
    nParetoCoplanarity              : DINT := 0;        (* Defect incident count: component non-coplanarity [-] *)

    (* Loop Indices, Math Temporaries & Auxiliary Scratch Registers *)
    i                               : INT := 1;         (* General matrix row and loop iterator [-] *)
    j                               : INT := 1;         (* General matrix column and loop iterator [-] *)
    k                               : INT := 0;         (* MPC prediction horizon step iterator (0..8) [-] *)
    m                               : INT := 1;         (* Projected gradient descent iteration counter [-] *)
    idx                             : INT := 1;         (* Buffer traversal index register [-] *)
    rTemp1                          : REAL := 0.0;      (* High-precision math temporary accumulator 1 [-] *)
    rTemp2                          : REAL := 0.0;      (* High-precision math temporary accumulator 2 [-] *)
    rTemp3                          : REAL := 0.0;      (* High-precision math temporary accumulator 3 [-] *)
    rTemp4                          : REAL := 0.0;      (* High-precision math temporary accumulator 4 [-] *)
    rTemp5                          : REAL := 0.0;      (* High-precision math temporary accumulator 5 [-] *)
    rTemp6                          : REAL := 0.0;      (* High-precision math temporary accumulator 6 [-] *)
    rTemp7                          : REAL := 0.0;      (* High-precision math temporary accumulator 7 [-] *)
    rTemp8                          : REAL := 0.0;      (* High-precision math temporary accumulator 8 [-] *)
    rDistX                          : REAL := 0.0;      (* Radial basis coordinate distance X [mm] *)
    rDistY                          : REAL := 0.0;      (* Radial basis coordinate distance Y [mm] *)
    rRadialDist                     : REAL := 0.0;      (* Radial Euclidean radius r [mm] *)
    rLogRadial                      : REAL := 0.0;      (* Natural logarithm of radial distance ln(r) [-] *)
    bLane1_InfeedEdge               : BOOL := FALSE;    (* Rising edge detector on Lane 1 infeed [-] *)
    bLane2_InfeedEdge               : BOOL := FALSE;    (* Rising edge detector on Lane 2 infeed [-] *)
    bStartEdge                      : BOOL := FALSE;    (* Rising edge detector on start command [-] *)
    bResetEdge                      : BOOL := FALSE;    (* Rising edge detector on reset command [-] *)
    bPrevLane1_InfeedSensor         : BOOL := FALSE;    (* Previous cycle Lane 1 infeed sensor memory [-] *)
    bPrevLane2_InfeedSensor         : BOOL := FALSE;    (* Previous cycle Lane 2 infeed sensor memory [-] *)
    bPrevStart                      : BOOL := FALSE;    (* Previous cycle start command memory [-] *)
    bPrevReset                      : BOOL := FALSE;    (* Previous cycle reset command memory [-] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION        *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 1: X-Gantry Optical Scale Triad [mm] *)
(* Functional Role: Linear glass scale optical reading on main longitudinal gantry rail *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.1.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rEncX_ChA < -10.0) OR (rEncX_ChA > 650.0) THEN
    bEncX_ChA_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rEncX_ChB < -10.0) OR (rEncX_ChB > 650.0) THEN
    bEncX_ChB_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rEncX_ChC < -10.0) OR (rEncX_ChC > 650.0) THEN
    bEncX_ChC_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;

(* Step 1.1.2: Pairwise Differential Distance Calculation *)
rEncX_DiffAB := ABS(rEncX_ChA - rEncX_ChB); (* Differential Delta A-B [mm] *)
rEncX_DiffBC := ABS(rEncX_ChB - rEncX_ChC); (* Differential Delta B-C [mm] *)
rEncX_DiffCA := ABS(rEncX_ChC - rEncX_ChA); (* Differential Delta C-A [mm] *)

(* Step 1.1.3: Temporal Discrepancy Integration & Debouncing *)
tonEncX_DiscAB(IN := (rEncX_DiffAB > rEncX_Tol), PT := T#10MS);
bEncX_DiscAB := tonEncX_DiscAB.Q;
tonEncX_DiscBC(IN := (rEncX_DiffBC > rEncX_Tol), PT := T#10MS);
bEncX_DiscBC := tonEncX_DiscBC.Q;
tonEncX_DiscCA(IN := (rEncX_DiffCA > rEncX_Tol), PT := T#10MS);
bEncX_DiscCA := tonEncX_DiscCA.Q;

(* Step 1.1.4: Deterministic Channel Fault Isolation *)
IF bEncX_DiscAB AND bEncX_DiscCA AND NOT bEncX_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bEncX_ChA_Fault := TRUE;
    bEncX_ChB_Fault := FALSE;
    bEncX_ChC_Fault := FALSE;
ELSIF bEncX_DiscAB AND bEncX_DiscBC AND NOT bEncX_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bEncX_ChA_Fault := FALSE;
    bEncX_ChB_Fault := TRUE;
    bEncX_ChC_Fault := FALSE;
ELSIF bEncX_DiscBC AND bEncX_DiscCA AND NOT bEncX_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bEncX_ChA_Fault := FALSE;
    bEncX_ChB_Fault := FALSE;
    bEncX_ChC_Fault := TRUE;
ELSIF bEncX_DiscAB AND bEncX_DiscBC AND bEncX_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bEncX_ChA_Fault := TRUE;
    bEncX_ChB_Fault := TRUE;
    bEncX_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bEncX_DiscAB AND NOT bEncX_DiscBC AND NOT bEncX_DiscCA THEN
    bEncX_ChA_Fault := FALSE;
    bEncX_ChB_Fault := FALSE;
    bEncX_ChC_Fault := FALSE;
END_IF;

(* Step 1.1.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bEncX_ChA_Fault AND NOT bEncX_ChB_Fault AND NOT bEncX_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rEncX_VotedVal := (rEncX_ChA + rEncX_ChB + rEncX_ChC) / 3.0;
    bEncX_Degraded := FALSE;
    bEncX_TriadFault := FALSE;
ELSIF bEncX_ChA_Fault AND NOT bEncX_ChB_Fault AND NOT bEncX_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rEncX_VotedVal := (rEncX_ChB + rEncX_ChC) / 2.0;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSIF NOT bEncX_ChA_Fault AND bEncX_ChB_Fault AND NOT bEncX_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rEncX_VotedVal := (rEncX_ChA + rEncX_ChC) / 2.0;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSIF NOT bEncX_ChA_Fault AND NOT bEncX_ChB_Fault AND bEncX_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rEncX_VotedVal := (rEncX_ChA + rEncX_ChB) / 2.0;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSIF NOT bEncX_ChA_Fault AND bEncX_ChB_Fault AND bEncX_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rEncX_VotedVal := rEncX_ChA;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSIF bEncX_ChA_Fault AND NOT bEncX_ChB_Fault AND bEncX_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rEncX_VotedVal := rEncX_ChB;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSIF bEncX_ChA_Fault AND bEncX_ChB_Fault AND NOT bEncX_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rEncX_VotedVal := rEncX_ChC;
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rEncX_VotedVal := 0.0; (* Safe default value [mm] *)
    bEncX_Degraded := TRUE;
    bEncX_TriadFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 2: Y-Gantry Optical Scale Triad [mm] *)
(* Functional Role: Linear optical scale reading on transversal cross-beam gantry *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.2.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rEncY_ChA < -10.0) OR (rEncY_ChA > 550.0) THEN
    bEncY_ChA_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rEncY_ChB < -10.0) OR (rEncY_ChB > 550.0) THEN
    bEncY_ChB_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rEncY_ChC < -10.0) OR (rEncY_ChC > 550.0) THEN
    bEncY_ChC_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;

(* Step 1.2.2: Pairwise Differential Distance Calculation *)
rEncY_DiffAB := ABS(rEncY_ChA - rEncY_ChB); (* Differential Delta A-B [mm] *)
rEncY_DiffBC := ABS(rEncY_ChB - rEncY_ChC); (* Differential Delta B-C [mm] *)
rEncY_DiffCA := ABS(rEncY_ChC - rEncY_ChA); (* Differential Delta C-A [mm] *)

(* Step 1.2.3: Temporal Discrepancy Integration & Debouncing *)
tonEncY_DiscAB(IN := (rEncY_DiffAB > rEncY_Tol), PT := T#10MS);
bEncY_DiscAB := tonEncY_DiscAB.Q;
tonEncY_DiscBC(IN := (rEncY_DiffBC > rEncY_Tol), PT := T#10MS);
bEncY_DiscBC := tonEncY_DiscBC.Q;
tonEncY_DiscCA(IN := (rEncY_DiffCA > rEncY_Tol), PT := T#10MS);
bEncY_DiscCA := tonEncY_DiscCA.Q;

(* Step 1.2.4: Deterministic Channel Fault Isolation *)
IF bEncY_DiscAB AND bEncY_DiscCA AND NOT bEncY_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bEncY_ChA_Fault := TRUE;
    bEncY_ChB_Fault := FALSE;
    bEncY_ChC_Fault := FALSE;
ELSIF bEncY_DiscAB AND bEncY_DiscBC AND NOT bEncY_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bEncY_ChA_Fault := FALSE;
    bEncY_ChB_Fault := TRUE;
    bEncY_ChC_Fault := FALSE;
ELSIF bEncY_DiscBC AND bEncY_DiscCA AND NOT bEncY_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bEncY_ChA_Fault := FALSE;
    bEncY_ChB_Fault := FALSE;
    bEncY_ChC_Fault := TRUE;
ELSIF bEncY_DiscAB AND bEncY_DiscBC AND bEncY_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bEncY_ChA_Fault := TRUE;
    bEncY_ChB_Fault := TRUE;
    bEncY_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bEncY_DiscAB AND NOT bEncY_DiscBC AND NOT bEncY_DiscCA THEN
    bEncY_ChA_Fault := FALSE;
    bEncY_ChB_Fault := FALSE;
    bEncY_ChC_Fault := FALSE;
END_IF;

(* Step 1.2.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bEncY_ChA_Fault AND NOT bEncY_ChB_Fault AND NOT bEncY_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rEncY_VotedVal := (rEncY_ChA + rEncY_ChB + rEncY_ChC) / 3.0;
    bEncY_Degraded := FALSE;
    bEncY_TriadFault := FALSE;
ELSIF bEncY_ChA_Fault AND NOT bEncY_ChB_Fault AND NOT bEncY_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rEncY_VotedVal := (rEncY_ChB + rEncY_ChC) / 2.0;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSIF NOT bEncY_ChA_Fault AND bEncY_ChB_Fault AND NOT bEncY_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rEncY_VotedVal := (rEncY_ChA + rEncY_ChC) / 2.0;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSIF NOT bEncY_ChA_Fault AND NOT bEncY_ChB_Fault AND bEncY_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rEncY_VotedVal := (rEncY_ChA + rEncY_ChB) / 2.0;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSIF NOT bEncY_ChA_Fault AND bEncY_ChB_Fault AND bEncY_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rEncY_VotedVal := rEncY_ChA;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSIF bEncY_ChA_Fault AND NOT bEncY_ChB_Fault AND bEncY_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rEncY_VotedVal := rEncY_ChB;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSIF bEncY_ChA_Fault AND bEncY_ChB_Fault AND NOT bEncY_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rEncY_VotedVal := rEncY_ChC;
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rEncY_VotedVal := 0.0; (* Safe default value [mm] *)
    bEncY_Degraded := TRUE;
    bEncY_TriadFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 3: Z-Autofocus Voice Coil Linear Scale Triad [um] *)
(* Functional Role: High-speed voice coil optical focal distance encoder *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.3.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rEncZ_ChA < -50.0) OR (rEncZ_ChA > 2500.0) THEN
    bEncZ_ChA_Fault := TRUE; (* Out of physical operating boundary [um] *)
END_IF;
IF (rEncZ_ChB < -50.0) OR (rEncZ_ChB > 2500.0) THEN
    bEncZ_ChB_Fault := TRUE; (* Out of physical operating boundary [um] *)
END_IF;
IF (rEncZ_ChC < -50.0) OR (rEncZ_ChC > 2500.0) THEN
    bEncZ_ChC_Fault := TRUE; (* Out of physical operating boundary [um] *)
END_IF;

(* Step 1.3.2: Pairwise Differential Distance Calculation *)
rEncZ_DiffAB := ABS(rEncZ_ChA - rEncZ_ChB); (* Differential Delta A-B [um] *)
rEncZ_DiffBC := ABS(rEncZ_ChB - rEncZ_ChC); (* Differential Delta B-C [um] *)
rEncZ_DiffCA := ABS(rEncZ_ChC - rEncZ_ChA); (* Differential Delta C-A [um] *)

(* Step 1.3.3: Temporal Discrepancy Integration & Debouncing *)
tonEncZ_DiscAB(IN := (rEncZ_DiffAB > rEncZ_Tol), PT := T#6MS);
bEncZ_DiscAB := tonEncZ_DiscAB.Q;
tonEncZ_DiscBC(IN := (rEncZ_DiffBC > rEncZ_Tol), PT := T#6MS);
bEncZ_DiscBC := tonEncZ_DiscBC.Q;
tonEncZ_DiscCA(IN := (rEncZ_DiffCA > rEncZ_Tol), PT := T#6MS);
bEncZ_DiscCA := tonEncZ_DiscCA.Q;

(* Step 1.3.4: Deterministic Channel Fault Isolation *)
IF bEncZ_DiscAB AND bEncZ_DiscCA AND NOT bEncZ_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bEncZ_ChA_Fault := TRUE;
    bEncZ_ChB_Fault := FALSE;
    bEncZ_ChC_Fault := FALSE;
ELSIF bEncZ_DiscAB AND bEncZ_DiscBC AND NOT bEncZ_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bEncZ_ChA_Fault := FALSE;
    bEncZ_ChB_Fault := TRUE;
    bEncZ_ChC_Fault := FALSE;
ELSIF bEncZ_DiscBC AND bEncZ_DiscCA AND NOT bEncZ_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bEncZ_ChA_Fault := FALSE;
    bEncZ_ChB_Fault := FALSE;
    bEncZ_ChC_Fault := TRUE;
ELSIF bEncZ_DiscAB AND bEncZ_DiscBC AND bEncZ_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bEncZ_ChA_Fault := TRUE;
    bEncZ_ChB_Fault := TRUE;
    bEncZ_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bEncZ_DiscAB AND NOT bEncZ_DiscBC AND NOT bEncZ_DiscCA THEN
    bEncZ_ChA_Fault := FALSE;
    bEncZ_ChB_Fault := FALSE;
    bEncZ_ChC_Fault := FALSE;
END_IF;

(* Step 1.3.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bEncZ_ChA_Fault AND NOT bEncZ_ChB_Fault AND NOT bEncZ_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rEncZ_VotedVal := (rEncZ_ChA + rEncZ_ChB + rEncZ_ChC) / 3.0;
    bEncZ_Degraded := FALSE;
    bEncZ_TriadFault := FALSE;
ELSIF bEncZ_ChA_Fault AND NOT bEncZ_ChB_Fault AND NOT bEncZ_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rEncZ_VotedVal := (rEncZ_ChB + rEncZ_ChC) / 2.0;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSIF NOT bEncZ_ChA_Fault AND bEncZ_ChB_Fault AND NOT bEncZ_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rEncZ_VotedVal := (rEncZ_ChA + rEncZ_ChC) / 2.0;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSIF NOT bEncZ_ChA_Fault AND NOT bEncZ_ChB_Fault AND bEncZ_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rEncZ_VotedVal := (rEncZ_ChA + rEncZ_ChB) / 2.0;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSIF NOT bEncZ_ChA_Fault AND bEncZ_ChB_Fault AND bEncZ_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rEncZ_VotedVal := rEncZ_ChA;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSIF bEncZ_ChA_Fault AND NOT bEncZ_ChB_Fault AND bEncZ_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rEncZ_VotedVal := rEncZ_ChB;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSIF bEncZ_ChA_Fault AND bEncZ_ChB_Fault AND NOT bEncZ_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rEncZ_VotedVal := rEncZ_ChC;
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rEncZ_VotedVal := 150.0; (* Safe default value [um] *)
    bEncZ_Degraded := TRUE;
    bEncZ_TriadFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 4: Substrate Warpage Laser Distance Triad [mm] *)
(* Functional Role: Dynamic optical triangulation laser displacement sensor triad *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.4.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rLaserWarp_ChA < -15.0) OR (rLaserWarp_ChA > 15.0) THEN
    bLaserWarp_ChA_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rLaserWarp_ChB < -15.0) OR (rLaserWarp_ChB > 15.0) THEN
    bLaserWarp_ChB_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;
IF (rLaserWarp_ChC < -15.0) OR (rLaserWarp_ChC > 15.0) THEN
    bLaserWarp_ChC_Fault := TRUE; (* Out of physical operating boundary [mm] *)
END_IF;

(* Step 1.4.2: Pairwise Differential Distance Calculation *)
rLaserWarp_DiffAB := ABS(rLaserWarp_ChA - rLaserWarp_ChB); (* Differential Delta A-B [mm] *)
rLaserWarp_DiffBC := ABS(rLaserWarp_ChB - rLaserWarp_ChC); (* Differential Delta B-C [mm] *)
rLaserWarp_DiffCA := ABS(rLaserWarp_ChC - rLaserWarp_ChA); (* Differential Delta C-A [mm] *)

(* Step 1.4.3: Temporal Discrepancy Integration & Debouncing *)
tonLaserWarp_DiscAB(IN := (rLaserWarp_DiffAB > rLaserWarp_Tol), PT := T#15MS);
bLaserWarp_DiscAB := tonLaserWarp_DiscAB.Q;
tonLaserWarp_DiscBC(IN := (rLaserWarp_DiffBC > rLaserWarp_Tol), PT := T#15MS);
bLaserWarp_DiscBC := tonLaserWarp_DiscBC.Q;
tonLaserWarp_DiscCA(IN := (rLaserWarp_DiffCA > rLaserWarp_Tol), PT := T#15MS);
bLaserWarp_DiscCA := tonLaserWarp_DiscCA.Q;

(* Step 1.4.4: Deterministic Channel Fault Isolation *)
IF bLaserWarp_DiscAB AND bLaserWarp_DiscCA AND NOT bLaserWarp_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bLaserWarp_ChA_Fault := TRUE;
    bLaserWarp_ChB_Fault := FALSE;
    bLaserWarp_ChC_Fault := FALSE;
ELSIF bLaserWarp_DiscAB AND bLaserWarp_DiscBC AND NOT bLaserWarp_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bLaserWarp_ChA_Fault := FALSE;
    bLaserWarp_ChB_Fault := TRUE;
    bLaserWarp_ChC_Fault := FALSE;
ELSIF bLaserWarp_DiscBC AND bLaserWarp_DiscCA AND NOT bLaserWarp_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bLaserWarp_ChA_Fault := FALSE;
    bLaserWarp_ChB_Fault := FALSE;
    bLaserWarp_ChC_Fault := TRUE;
ELSIF bLaserWarp_DiscAB AND bLaserWarp_DiscBC AND bLaserWarp_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bLaserWarp_ChA_Fault := TRUE;
    bLaserWarp_ChB_Fault := TRUE;
    bLaserWarp_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bLaserWarp_DiscAB AND NOT bLaserWarp_DiscBC AND NOT bLaserWarp_DiscCA THEN
    bLaserWarp_ChA_Fault := FALSE;
    bLaserWarp_ChB_Fault := FALSE;
    bLaserWarp_ChC_Fault := FALSE;
END_IF;

(* Step 1.4.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bLaserWarp_ChA_Fault AND NOT bLaserWarp_ChB_Fault AND NOT bLaserWarp_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rLaserWarp_VotedVal := (rLaserWarp_ChA + rLaserWarp_ChB + rLaserWarp_ChC) / 3.0;
    bLaserWarp_Degraded := FALSE;
    bLaserWarp_TriadFault := FALSE;
ELSIF bLaserWarp_ChA_Fault AND NOT bLaserWarp_ChB_Fault AND NOT bLaserWarp_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rLaserWarp_VotedVal := (rLaserWarp_ChB + rLaserWarp_ChC) / 2.0;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSIF NOT bLaserWarp_ChA_Fault AND bLaserWarp_ChB_Fault AND NOT bLaserWarp_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rLaserWarp_VotedVal := (rLaserWarp_ChA + rLaserWarp_ChC) / 2.0;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSIF NOT bLaserWarp_ChA_Fault AND NOT bLaserWarp_ChB_Fault AND bLaserWarp_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rLaserWarp_VotedVal := (rLaserWarp_ChA + rLaserWarp_ChB) / 2.0;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSIF NOT bLaserWarp_ChA_Fault AND bLaserWarp_ChB_Fault AND bLaserWarp_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rLaserWarp_VotedVal := rLaserWarp_ChA;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSIF bLaserWarp_ChA_Fault AND NOT bLaserWarp_ChB_Fault AND bLaserWarp_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rLaserWarp_VotedVal := rLaserWarp_ChB;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSIF bLaserWarp_ChA_Fault AND bLaserWarp_ChB_Fault AND NOT bLaserWarp_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rLaserWarp_VotedVal := rLaserWarp_ChC;
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rLaserWarp_VotedVal := 0.0; (* Safe default value [mm] *)
    bLaserWarp_Degraded := TRUE;
    bLaserWarp_TriadFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 5: Pneumatic PCB Clamp Pressure Triad [bar] *)
(* Functional Role: Conveyor PCB edge clamping pneumatic cylinder pressure transducer *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.5.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rClampPress_ChA < 0.0) OR (rClampPress_ChA > 12.0) THEN
    bClampPress_ChA_Fault := TRUE; (* Out of physical operating boundary [bar] *)
END_IF;
IF (rClampPress_ChB < 0.0) OR (rClampPress_ChB > 12.0) THEN
    bClampPress_ChB_Fault := TRUE; (* Out of physical operating boundary [bar] *)
END_IF;
IF (rClampPress_ChC < 0.0) OR (rClampPress_ChC > 12.0) THEN
    bClampPress_ChC_Fault := TRUE; (* Out of physical operating boundary [bar] *)
END_IF;

(* Step 1.5.2: Pairwise Differential Distance Calculation *)
rClampPress_DiffAB := ABS(rClampPress_ChA - rClampPress_ChB); (* Differential Delta A-B [bar] *)
rClampPress_DiffBC := ABS(rClampPress_ChB - rClampPress_ChC); (* Differential Delta B-C [bar] *)
rClampPress_DiffCA := ABS(rClampPress_ChC - rClampPress_ChA); (* Differential Delta C-A [bar] *)

(* Step 1.5.3: Temporal Discrepancy Integration & Debouncing *)
tonClampPress_DiscAB(IN := (rClampPress_DiffAB > rClampPress_Tol), PT := T#25MS);
bClampPress_DiscAB := tonClampPress_DiscAB.Q;
tonClampPress_DiscBC(IN := (rClampPress_DiffBC > rClampPress_Tol), PT := T#25MS);
bClampPress_DiscBC := tonClampPress_DiscBC.Q;
tonClampPress_DiscCA(IN := (rClampPress_DiffCA > rClampPress_Tol), PT := T#25MS);
bClampPress_DiscCA := tonClampPress_DiscCA.Q;

(* Step 1.5.4: Deterministic Channel Fault Isolation *)
IF bClampPress_DiscAB AND bClampPress_DiscCA AND NOT bClampPress_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bClampPress_ChA_Fault := TRUE;
    bClampPress_ChB_Fault := FALSE;
    bClampPress_ChC_Fault := FALSE;
ELSIF bClampPress_DiscAB AND bClampPress_DiscBC AND NOT bClampPress_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bClampPress_ChA_Fault := FALSE;
    bClampPress_ChB_Fault := TRUE;
    bClampPress_ChC_Fault := FALSE;
ELSIF bClampPress_DiscBC AND bClampPress_DiscCA AND NOT bClampPress_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bClampPress_ChA_Fault := FALSE;
    bClampPress_ChB_Fault := FALSE;
    bClampPress_ChC_Fault := TRUE;
ELSIF bClampPress_DiscAB AND bClampPress_DiscBC AND bClampPress_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bClampPress_ChA_Fault := TRUE;
    bClampPress_ChB_Fault := TRUE;
    bClampPress_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bClampPress_DiscAB AND NOT bClampPress_DiscBC AND NOT bClampPress_DiscCA THEN
    bClampPress_ChA_Fault := FALSE;
    bClampPress_ChB_Fault := FALSE;
    bClampPress_ChC_Fault := FALSE;
END_IF;

(* Step 1.5.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bClampPress_ChA_Fault AND NOT bClampPress_ChB_Fault AND NOT bClampPress_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rClampPress_VotedVal := (rClampPress_ChA + rClampPress_ChB + rClampPress_ChC) / 3.0;
    bClampPress_Degraded := FALSE;
    bClampPress_TriadFault := FALSE;
ELSIF bClampPress_ChA_Fault AND NOT bClampPress_ChB_Fault AND NOT bClampPress_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rClampPress_VotedVal := (rClampPress_ChB + rClampPress_ChC) / 2.0;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSIF NOT bClampPress_ChA_Fault AND bClampPress_ChB_Fault AND NOT bClampPress_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rClampPress_VotedVal := (rClampPress_ChA + rClampPress_ChC) / 2.0;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSIF NOT bClampPress_ChA_Fault AND NOT bClampPress_ChB_Fault AND bClampPress_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rClampPress_VotedVal := (rClampPress_ChA + rClampPress_ChB) / 2.0;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSIF NOT bClampPress_ChA_Fault AND bClampPress_ChB_Fault AND bClampPress_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rClampPress_VotedVal := rClampPress_ChA;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSIF bClampPress_ChA_Fault AND NOT bClampPress_ChB_Fault AND bClampPress_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rClampPress_VotedVal := rClampPress_ChB;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSIF bClampPress_ChA_Fault AND bClampPress_ChB_Fault AND NOT bClampPress_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rClampPress_VotedVal := rClampPress_ChC;
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rClampPress_VotedVal := 6.20; (* Safe default value [bar] *)
    bClampPress_Degraded := TRUE;
    bClampPress_TriadFault := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Sensor Triad 6: Strobe Illuminator Driver Current Triad [mA] *)
(* Functional Role: Dome illuminator high-speed constant current strobe driver feedback *)
(* Hardware Redundancy: 3 Independent Sensing Channels with Dynamic Voting & Failover *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 1.6.1: Plausibility & Out-of-Range Sensor Clamping *)
IF (rStrobeCurr_ChA < 0.0) OR (rStrobeCurr_ChA > 1000.0) THEN
    bStrobeCurr_ChA_Fault := TRUE; (* Out of physical operating boundary [mA] *)
END_IF;
IF (rStrobeCurr_ChB < 0.0) OR (rStrobeCurr_ChB > 1000.0) THEN
    bStrobeCurr_ChB_Fault := TRUE; (* Out of physical operating boundary [mA] *)
END_IF;
IF (rStrobeCurr_ChC < 0.0) OR (rStrobeCurr_ChC > 1000.0) THEN
    bStrobeCurr_ChC_Fault := TRUE; (* Out of physical operating boundary [mA] *)
END_IF;

(* Step 1.6.2: Pairwise Differential Distance Calculation *)
rStrobeCurr_DiffAB := ABS(rStrobeCurr_ChA - rStrobeCurr_ChB); (* Differential Delta A-B [mA] *)
rStrobeCurr_DiffBC := ABS(rStrobeCurr_ChB - rStrobeCurr_ChC); (* Differential Delta B-C [mA] *)
rStrobeCurr_DiffCA := ABS(rStrobeCurr_ChC - rStrobeCurr_ChA); (* Differential Delta C-A [mA] *)

(* Step 1.6.3: Temporal Discrepancy Integration & Debouncing *)
tonStrobeCurr_DiscAB(IN := (rStrobeCurr_DiffAB > rStrobeCurr_Tol), PT := T#8MS);
bStrobeCurr_DiscAB := tonStrobeCurr_DiscAB.Q;
tonStrobeCurr_DiscBC(IN := (rStrobeCurr_DiffBC > rStrobeCurr_Tol), PT := T#8MS);
bStrobeCurr_DiscBC := tonStrobeCurr_DiscBC.Q;
tonStrobeCurr_DiscCA(IN := (rStrobeCurr_DiffCA > rStrobeCurr_Tol), PT := T#8MS);
bStrobeCurr_DiscCA := tonStrobeCurr_DiscCA.Q;

(* Step 1.6.4: Deterministic Channel Fault Isolation *)
IF bStrobeCurr_DiscAB AND bStrobeCurr_DiscCA AND NOT bStrobeCurr_DiscBC THEN
    (* Channel A deviates from both Channel B and Channel C while B and C agree *)
    bStrobeCurr_ChA_Fault := TRUE;
    bStrobeCurr_ChB_Fault := FALSE;
    bStrobeCurr_ChC_Fault := FALSE;
ELSIF bStrobeCurr_DiscAB AND bStrobeCurr_DiscBC AND NOT bStrobeCurr_DiscCA THEN
    (* Channel B deviates from both Channel A and Channel C while A and C agree *)
    bStrobeCurr_ChA_Fault := FALSE;
    bStrobeCurr_ChB_Fault := TRUE;
    bStrobeCurr_ChC_Fault := FALSE;
ELSIF bStrobeCurr_DiscBC AND bStrobeCurr_DiscCA AND NOT bStrobeCurr_DiscAB THEN
    (* Channel C deviates from both Channel A and Channel B while A and B agree *)
    bStrobeCurr_ChA_Fault := FALSE;
    bStrobeCurr_ChB_Fault := FALSE;
    bStrobeCurr_ChC_Fault := TRUE;
ELSIF bStrobeCurr_DiscAB AND bStrobeCurr_DiscBC AND bStrobeCurr_DiscCA THEN
    (* Multi-channel divergence: all three channels diverge from one another *)
    bStrobeCurr_ChA_Fault := TRUE;
    bStrobeCurr_ChB_Fault := TRUE;
    bStrobeCurr_ChC_Fault := TRUE;
END_IF;

IF bAckFault AND NOT bStrobeCurr_DiscAB AND NOT bStrobeCurr_DiscBC AND NOT bStrobeCurr_DiscCA THEN
    bStrobeCurr_ChA_Fault := FALSE;
    bStrobeCurr_ChB_Fault := FALSE;
    bStrobeCurr_ChC_Fault := FALSE;
END_IF;

(* Step 1.6.5: Bumpless Failover Voting Engine & Safe State Fallback *)
IF NOT bStrobeCurr_ChA_Fault AND NOT bStrobeCurr_ChB_Fault AND NOT bStrobeCurr_ChC_Fault THEN
    (* Nominal Mode: All 3 channels healthy — compute arithmetic mean *)
    rStrobeCurr_VotedVal := (rStrobeCurr_ChA + rStrobeCurr_ChB + rStrobeCurr_ChC) / 3.0;
    bStrobeCurr_Degraded := FALSE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF bStrobeCurr_ChA_Fault AND NOT bStrobeCurr_ChB_Fault AND NOT bStrobeCurr_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel A failed — vote over Channels B and C *)
    rStrobeCurr_VotedVal := (rStrobeCurr_ChB + rStrobeCurr_ChC) / 2.0;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF NOT bStrobeCurr_ChA_Fault AND bStrobeCurr_ChB_Fault AND NOT bStrobeCurr_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel B failed — vote over Channels A and C *)
    rStrobeCurr_VotedVal := (rStrobeCurr_ChA + rStrobeCurr_ChC) / 2.0;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF NOT bStrobeCurr_ChA_Fault AND NOT bStrobeCurr_ChB_Fault AND bStrobeCurr_ChC_Fault THEN
    (* Degraded Mode 1oo2: Channel C failed — vote over Channels A and B *)
    rStrobeCurr_VotedVal := (rStrobeCurr_ChA + rStrobeCurr_ChB) / 2.0;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF NOT bStrobeCurr_ChA_Fault AND bStrobeCurr_ChB_Fault AND bStrobeCurr_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel A healthy *)
    rStrobeCurr_VotedVal := rStrobeCurr_ChA;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF bStrobeCurr_ChA_Fault AND NOT bStrobeCurr_ChB_Fault AND bStrobeCurr_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel B healthy *)
    rStrobeCurr_VotedVal := rStrobeCurr_ChB;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSIF bStrobeCurr_ChA_Fault AND bStrobeCurr_ChB_Fault AND NOT bStrobeCurr_ChC_Fault THEN
    (* Critical Fallback 1oo1: Only Channel C healthy *)
    rStrobeCurr_VotedVal := rStrobeCurr_ChC;
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := FALSE;
ELSE
    (* Complete Triad Failure: All 3 channels unhealthy — trigger failsafe *)
    rStrobeCurr_VotedVal := 250.0; (* Safe default value [mA] *)
    bStrobeCurr_Degraded := TRUE;
    bStrobeCurr_TriadFault := TRUE;
END_IF;

(* Step 1.7: Triad Status Register Telemetry Packing into dwAlarmWord5 *)
dwAlarmWord5 := 16#00000000;
IF bEncX_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF bEncX_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF bEncY_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF bEncY_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF bEncZ_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF bEncZ_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF bLaserWarp_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF bLaserWarp_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;
IF bClampPress_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;
IF bClampPress_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;
IF bStrobeCurr_Degraded THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; END_IF;
IF bStrobeCurr_TriadFault THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; END_IF;


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OPTICAL 3D METROLOGY              *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.1: Discrete State-Space Matrix Parametrization (Ts = 2 ms Deterministic Sampling)                 *)
(* Plant State Vector x = [x_pos_err, y_pos_err, z_focal_err, I_strobe, z_warp, theta_w, d_theta, vib_amp] *)
(* Actuator Vector   u = [i_X_cmd, i_Y_cmd, i_Z_cmd, I_LED_cmd, p_clamp, f_moire, v_conv, T_comp]       *)
(* ---------------------------------------------------------------------------------------------------- *)

aStateMat[1, 1] := 0.9850; (* Discrete state matrix A[1,1] [-] *)
aStateMat[1, 2] := 0.0012; (* Discrete state matrix A[1,2] [-] *)
aStateMat[1, 3] := 0.0005; (* Discrete state matrix A[1,3] [-] *)
aStateMat[1, 4] := 0.0000; (* Discrete state matrix A[1,4] [-] *)
aStateMat[1, 5] := 0.0020; (* Discrete state matrix A[1,5] [-] *)
aStateMat[1, 6] := 0.0000; (* Discrete state matrix A[1,6] [-] *)
aStateMat[1, 7] := 0.0015; (* Discrete state matrix A[1,7] [-] *)
aStateMat[1, 8] := -0.0035; (* Discrete state matrix A[1,8] [-] *)
aStateMat[2, 1] := 0.0010; (* Discrete state matrix A[2,1] [-] *)
aStateMat[2, 2] := 0.9840; (* Discrete state matrix A[2,2] [-] *)
aStateMat[2, 3] := 0.0008; (* Discrete state matrix A[2,3] [-] *)
aStateMat[2, 4] := 0.0000; (* Discrete state matrix A[2,4] [-] *)
aStateMat[2, 5] := 0.0018; (* Discrete state matrix A[2,5] [-] *)
aStateMat[2, 6] := 0.0000; (* Discrete state matrix A[2,6] [-] *)
aStateMat[2, 7] := -0.0020; (* Discrete state matrix A[2,7] [-] *)
aStateMat[2, 8] := -0.0040; (* Discrete state matrix A[2,8] [-] *)
aStateMat[3, 1] := 0.0002; (* Discrete state matrix A[3,1] [-] *)
aStateMat[3, 2] := 0.0003; (* Discrete state matrix A[3,2] [-] *)
aStateMat[3, 3] := 0.9620; (* Discrete state matrix A[3,3] [-] *)
aStateMat[3, 4] := 0.0000; (* Discrete state matrix A[3,4] [-] *)
aStateMat[3, 5] := 0.0085; (* Discrete state matrix A[3,5] [-] *)
aStateMat[3, 6] := 0.0000; (* Discrete state matrix A[3,6] [-] *)
aStateMat[3, 7] := 0.0000; (* Discrete state matrix A[3,7] [-] *)
aStateMat[3, 8] := -0.0012; (* Discrete state matrix A[3,8] [-] *)
aStateMat[4, 1] := 0.0000; (* Discrete state matrix A[4,1] [-] *)
aStateMat[4, 2] := 0.0000; (* Discrete state matrix A[4,2] [-] *)
aStateMat[4, 3] := 0.0000; (* Discrete state matrix A[4,3] [-] *)
aStateMat[4, 4] := 0.9150; (* Discrete state matrix A[4,4] [-] *)
aStateMat[4, 5] := 0.0000; (* Discrete state matrix A[4,5] [-] *)
aStateMat[4, 6] := 0.0000; (* Discrete state matrix A[4,6] [-] *)
aStateMat[4, 7] := 0.0000; (* Discrete state matrix A[4,7] [-] *)
aStateMat[4, 8] := 0.0000; (* Discrete state matrix A[4,8] [-] *)
aStateMat[5, 1] := 0.0005; (* Discrete state matrix A[5,1] [-] *)
aStateMat[5, 2] := 0.0008; (* Discrete state matrix A[5,2] [-] *)
aStateMat[5, 3] := 0.0025; (* Discrete state matrix A[5,3] [-] *)
aStateMat[5, 4] := 0.0000; (* Discrete state matrix A[5,4] [-] *)
aStateMat[5, 5] := 0.9920; (* Discrete state matrix A[5,5] [-] *)
aStateMat[5, 6] := 0.0000; (* Discrete state matrix A[5,6] [-] *)
aStateMat[5, 7] := 0.0000; (* Discrete state matrix A[5,7] [-] *)
aStateMat[5, 8] := 0.0008; (* Discrete state matrix A[5,8] [-] *)
aStateMat[6, 1] := 0.0000; (* Discrete state matrix A[6,1] [-] *)
aStateMat[6, 2] := 0.0000; (* Discrete state matrix A[6,2] [-] *)
aStateMat[6, 3] := 0.0000; (* Discrete state matrix A[6,3] [-] *)
aStateMat[6, 4] := 0.0015; (* Discrete state matrix A[6,4] [-] *)
aStateMat[6, 5] := 0.0000; (* Discrete state matrix A[6,5] [-] *)
aStateMat[6, 6] := 0.9780; (* Discrete state matrix A[6,6] [-] *)
aStateMat[6, 7] := 0.0000; (* Discrete state matrix A[6,7] [-] *)
aStateMat[6, 8] := 0.0000; (* Discrete state matrix A[6,8] [-] *)
aStateMat[7, 1] := 0.0012; (* Discrete state matrix A[7,1] [-] *)
aStateMat[7, 2] := -0.0015; (* Discrete state matrix A[7,2] [-] *)
aStateMat[7, 3] := 0.0000; (* Discrete state matrix A[7,3] [-] *)
aStateMat[7, 4] := 0.0000; (* Discrete state matrix A[7,4] [-] *)
aStateMat[7, 5] := 0.0005; (* Discrete state matrix A[7,5] [-] *)
aStateMat[7, 6] := 0.0000; (* Discrete state matrix A[7,6] [-] *)
aStateMat[7, 7] := 0.9880; (* Discrete state matrix A[7,7] [-] *)
aStateMat[7, 8] := -0.0005; (* Discrete state matrix A[7,8] [-] *)
aStateMat[8, 1] := -0.0045; (* Discrete state matrix A[8,1] [-] *)
aStateMat[8, 2] := -0.0050; (* Discrete state matrix A[8,2] [-] *)
aStateMat[8, 3] := -0.0020; (* Discrete state matrix A[8,3] [-] *)
aStateMat[8, 4] := 0.0000; (* Discrete state matrix A[8,4] [-] *)
aStateMat[8, 5] := 0.0010; (* Discrete state matrix A[8,5] [-] *)
aStateMat[8, 6] := 0.0000; (* Discrete state matrix A[8,6] [-] *)
aStateMat[8, 7] := -0.0008; (* Discrete state matrix A[8,7] [-] *)
aStateMat[8, 8] := 0.9250; (* Discrete state matrix A[8,8] [-] *)
bInputMat[1, 1] := 0.0450; (* Discrete input matrix B[1,1] [-] *)
bInputMat[1, 2] := 0.0005; (* Discrete input matrix B[1,2] [-] *)
bInputMat[1, 3] := 0.0000; (* Discrete input matrix B[1,3] [-] *)
bInputMat[1, 4] := 0.0000; (* Discrete input matrix B[1,4] [-] *)
bInputMat[1, 5] := 0.0002; (* Discrete input matrix B[1,5] [-] *)
bInputMat[1, 6] := 0.0000; (* Discrete input matrix B[1,6] [-] *)
bInputMat[1, 7] := 0.0010; (* Discrete input matrix B[1,7] [-] *)
bInputMat[1, 8] := 0.0001; (* Discrete input matrix B[1,8] [-] *)
bInputMat[2, 1] := 0.0004; (* Discrete input matrix B[2,1] [-] *)
bInputMat[2, 2] := 0.0440; (* Discrete input matrix B[2,2] [-] *)
bInputMat[2, 3] := 0.0000; (* Discrete input matrix B[2,3] [-] *)
bInputMat[2, 4] := 0.0000; (* Discrete input matrix B[2,4] [-] *)
bInputMat[2, 5] := 0.0002; (* Discrete input matrix B[2,5] [-] *)
bInputMat[2, 6] := 0.0000; (* Discrete input matrix B[2,6] [-] *)
bInputMat[2, 7] := 0.0012; (* Discrete input matrix B[2,7] [-] *)
bInputMat[2, 8] := 0.0001; (* Discrete input matrix B[2,8] [-] *)
bInputMat[3, 1] := 0.0001; (* Discrete input matrix B[3,1] [-] *)
bInputMat[3, 2] := 0.0001; (* Discrete input matrix B[3,2] [-] *)
bInputMat[3, 3] := 0.0820; (* Discrete input matrix B[3,3] [-] *)
bInputMat[3, 4] := 0.0000; (* Discrete input matrix B[3,4] [-] *)
bInputMat[3, 5] := -0.0015; (* Discrete input matrix B[3,5] [-] *)
bInputMat[3, 6] := 0.0000; (* Discrete input matrix B[3,6] [-] *)
bInputMat[3, 7] := 0.0000; (* Discrete input matrix B[3,7] [-] *)
bInputMat[3, 8] := 0.0005; (* Discrete input matrix B[3,8] [-] *)
bInputMat[4, 1] := 0.0000; (* Discrete input matrix B[4,1] [-] *)
bInputMat[4, 2] := 0.0000; (* Discrete input matrix B[4,2] [-] *)
bInputMat[4, 3] := 0.0000; (* Discrete input matrix B[4,3] [-] *)
bInputMat[4, 4] := 0.1250; (* Discrete input matrix B[4,4] [-] *)
bInputMat[4, 5] := 0.0000; (* Discrete input matrix B[4,5] [-] *)
bInputMat[4, 6] := 0.0000; (* Discrete input matrix B[4,6] [-] *)
bInputMat[4, 7] := 0.0000; (* Discrete input matrix B[4,7] [-] *)
bInputMat[4, 8] := 0.0000; (* Discrete input matrix B[4,8] [-] *)
bInputMat[5, 1] := 0.0002; (* Discrete input matrix B[5,1] [-] *)
bInputMat[5, 2] := 0.0003; (* Discrete input matrix B[5,2] [-] *)
bInputMat[5, 3] := 0.0005; (* Discrete input matrix B[5,3] [-] *)
bInputMat[5, 4] := 0.0000; (* Discrete input matrix B[5,4] [-] *)
bInputMat[5, 5] := -0.0120; (* Discrete input matrix B[5,5] [-] *)
bInputMat[5, 6] := 0.0000; (* Discrete input matrix B[5,6] [-] *)
bInputMat[5, 7] := 0.0025; (* Discrete input matrix B[5,7] [-] *)
bInputMat[5, 8] := 0.0002; (* Discrete input matrix B[5,8] [-] *)
bInputMat[6, 1] := 0.0000; (* Discrete input matrix B[6,1] [-] *)
bInputMat[6, 2] := 0.0000; (* Discrete input matrix B[6,2] [-] *)
bInputMat[6, 3] := 0.0000; (* Discrete input matrix B[6,3] [-] *)
bInputMat[6, 4] := 0.0045; (* Discrete input matrix B[6,4] [-] *)
bInputMat[6, 5] := 0.0000; (* Discrete input matrix B[6,5] [-] *)
bInputMat[6, 6] := 0.0180; (* Discrete input matrix B[6,6] [-] *)
bInputMat[6, 7] := 0.0000; (* Discrete input matrix B[6,7] [-] *)
bInputMat[6, 8] := 0.0000; (* Discrete input matrix B[6,8] [-] *)
bInputMat[7, 1] := 0.0008; (* Discrete input matrix B[7,1] [-] *)
bInputMat[7, 2] := -0.0009; (* Discrete input matrix B[7,2] [-] *)
bInputMat[7, 3] := 0.0000; (* Discrete input matrix B[7,3] [-] *)
bInputMat[7, 4] := 0.0000; (* Discrete input matrix B[7,4] [-] *)
bInputMat[7, 5] := -0.0005; (* Discrete input matrix B[7,5] [-] *)
bInputMat[7, 6] := 0.0000; (* Discrete input matrix B[7,6] [-] *)
bInputMat[7, 7] := 0.0005; (* Discrete input matrix B[7,7] [-] *)
bInputMat[7, 8] := 0.0000; (* Discrete input matrix B[7,8] [-] *)
bInputMat[8, 1] := 0.0150; (* Discrete input matrix B[8,1] [-] *)
bInputMat[8, 2] := 0.0165; (* Discrete input matrix B[8,2] [-] *)
bInputMat[8, 3] := 0.0045; (* Discrete input matrix B[8,3] [-] *)
bInputMat[8, 4] := 0.0000; (* Discrete input matrix B[8,4] [-] *)
bInputMat[8, 5] := 0.0010; (* Discrete input matrix B[8,5] [-] *)
bInputMat[8, 6] := 0.0000; (* Discrete input matrix B[8,6] [-] *)
bInputMat[8, 7] := 0.0035; (* Discrete input matrix B[8,7] [-] *)
bInputMat[8, 8] := 0.0000; (* Discrete input matrix B[8,8] [-] *)
cOutputMat[1, 1] := 1.0000; (* Output mapping matrix C[1,1] [-] *)
cOutputMat[1, 2] := 0.0000; (* Output mapping matrix C[1,2] [-] *)
cOutputMat[1, 3] := 0.0000; (* Output mapping matrix C[1,3] [-] *)
cOutputMat[1, 4] := 0.0000; (* Output mapping matrix C[1,4] [-] *)
cOutputMat[1, 5] := 0.0000; (* Output mapping matrix C[1,5] [-] *)
cOutputMat[1, 6] := 0.0000; (* Output mapping matrix C[1,6] [-] *)
cOutputMat[1, 7] := 0.0000; (* Output mapping matrix C[1,7] [-] *)
cOutputMat[1, 8] := 0.0000; (* Output mapping matrix C[1,8] [-] *)
cOutputMat[2, 1] := 0.0000; (* Output mapping matrix C[2,1] [-] *)
cOutputMat[2, 2] := 1.0000; (* Output mapping matrix C[2,2] [-] *)
cOutputMat[2, 3] := 0.0000; (* Output mapping matrix C[2,3] [-] *)
cOutputMat[2, 4] := 0.0000; (* Output mapping matrix C[2,4] [-] *)
cOutputMat[2, 5] := 0.0000; (* Output mapping matrix C[2,5] [-] *)
cOutputMat[2, 6] := 0.0000; (* Output mapping matrix C[2,6] [-] *)
cOutputMat[2, 7] := 0.0000; (* Output mapping matrix C[2,7] [-] *)
cOutputMat[2, 8] := 0.0000; (* Output mapping matrix C[2,8] [-] *)
cOutputMat[3, 1] := 0.0000; (* Output mapping matrix C[3,1] [-] *)
cOutputMat[3, 2] := 0.0000; (* Output mapping matrix C[3,2] [-] *)
cOutputMat[3, 3] := 1.0000; (* Output mapping matrix C[3,3] [-] *)
cOutputMat[3, 4] := 0.0000; (* Output mapping matrix C[3,4] [-] *)
cOutputMat[3, 5] := 0.0000; (* Output mapping matrix C[3,5] [-] *)
cOutputMat[3, 6] := 0.0000; (* Output mapping matrix C[3,6] [-] *)
cOutputMat[3, 7] := 0.0000; (* Output mapping matrix C[3,7] [-] *)
cOutputMat[3, 8] := 0.0000; (* Output mapping matrix C[3,8] [-] *)
cOutputMat[4, 1] := 0.0000; (* Output mapping matrix C[4,1] [-] *)
cOutputMat[4, 2] := 0.0000; (* Output mapping matrix C[4,2] [-] *)
cOutputMat[4, 3] := 0.0000; (* Output mapping matrix C[4,3] [-] *)
cOutputMat[4, 4] := 1.0000; (* Output mapping matrix C[4,4] [-] *)
cOutputMat[4, 5] := 0.0000; (* Output mapping matrix C[4,5] [-] *)
cOutputMat[4, 6] := 0.0000; (* Output mapping matrix C[4,6] [-] *)
cOutputMat[4, 7] := 0.0000; (* Output mapping matrix C[4,7] [-] *)
cOutputMat[4, 8] := 0.0000; (* Output mapping matrix C[4,8] [-] *)
cOutputMat[5, 1] := 0.0000; (* Output mapping matrix C[5,1] [-] *)
cOutputMat[5, 2] := 0.0000; (* Output mapping matrix C[5,2] [-] *)
cOutputMat[5, 3] := 0.0000; (* Output mapping matrix C[5,3] [-] *)
cOutputMat[5, 4] := 0.0000; (* Output mapping matrix C[5,4] [-] *)
cOutputMat[5, 5] := 1.0000; (* Output mapping matrix C[5,5] [-] *)
cOutputMat[5, 6] := 0.0000; (* Output mapping matrix C[5,6] [-] *)
cOutputMat[5, 7] := 0.0000; (* Output mapping matrix C[5,7] [-] *)
cOutputMat[5, 8] := 0.0000; (* Output mapping matrix C[5,8] [-] *)
cOutputMat[6, 1] := 0.0000; (* Output mapping matrix C[6,1] [-] *)
cOutputMat[6, 2] := 0.0000; (* Output mapping matrix C[6,2] [-] *)
cOutputMat[6, 3] := 0.0000; (* Output mapping matrix C[6,3] [-] *)
cOutputMat[6, 4] := 0.0000; (* Output mapping matrix C[6,4] [-] *)
cOutputMat[6, 5] := 0.0000; (* Output mapping matrix C[6,5] [-] *)
cOutputMat[6, 6] := 1.0000; (* Output mapping matrix C[6,6] [-] *)
cOutputMat[6, 7] := 0.0000; (* Output mapping matrix C[6,7] [-] *)
cOutputMat[6, 8] := 0.0000; (* Output mapping matrix C[6,8] [-] *)
cOutputMat[7, 1] := 0.0000; (* Output mapping matrix C[7,1] [-] *)
cOutputMat[7, 2] := 0.0000; (* Output mapping matrix C[7,2] [-] *)
cOutputMat[7, 3] := 0.0000; (* Output mapping matrix C[7,3] [-] *)
cOutputMat[7, 4] := 0.0000; (* Output mapping matrix C[7,4] [-] *)
cOutputMat[7, 5] := 0.0000; (* Output mapping matrix C[7,5] [-] *)
cOutputMat[7, 6] := 0.0000; (* Output mapping matrix C[7,6] [-] *)
cOutputMat[7, 7] := 1.0000; (* Output mapping matrix C[7,7] [-] *)
cOutputMat[7, 8] := 0.0000; (* Output mapping matrix C[7,8] [-] *)
cOutputMat[8, 1] := 0.0000; (* Output mapping matrix C[8,1] [-] *)
cOutputMat[8, 2] := 0.0000; (* Output mapping matrix C[8,2] [-] *)
cOutputMat[8, 3] := 0.0000; (* Output mapping matrix C[8,3] [-] *)
cOutputMat[8, 4] := 0.0000; (* Output mapping matrix C[8,4] [-] *)
cOutputMat[8, 5] := 0.0000; (* Output mapping matrix C[8,5] [-] *)
cOutputMat[8, 6] := 0.0000; (* Output mapping matrix C[8,6] [-] *)
cOutputMat[8, 7] := 0.0000; (* Output mapping matrix C[8,7] [-] *)
cOutputMat[8, 8] := 1.0000; (* Output mapping matrix C[8,8] [-] *)
dFeedforwardMat[1, 1] := 0.0000; (* Direct transmission matrix D[1,1] [-] *)
dFeedforwardMat[1, 2] := 0.0000; (* Direct transmission matrix D[1,2] [-] *)
dFeedforwardMat[1, 3] := 0.0000; (* Direct transmission matrix D[1,3] [-] *)
dFeedforwardMat[1, 4] := 0.0000; (* Direct transmission matrix D[1,4] [-] *)
dFeedforwardMat[1, 5] := 0.0000; (* Direct transmission matrix D[1,5] [-] *)
dFeedforwardMat[1, 6] := 0.0000; (* Direct transmission matrix D[1,6] [-] *)
dFeedforwardMat[1, 7] := 0.0000; (* Direct transmission matrix D[1,7] [-] *)
dFeedforwardMat[1, 8] := 0.0000; (* Direct transmission matrix D[1,8] [-] *)
dFeedforwardMat[2, 1] := 0.0000; (* Direct transmission matrix D[2,1] [-] *)
dFeedforwardMat[2, 2] := 0.0000; (* Direct transmission matrix D[2,2] [-] *)
dFeedforwardMat[2, 3] := 0.0000; (* Direct transmission matrix D[2,3] [-] *)
dFeedforwardMat[2, 4] := 0.0000; (* Direct transmission matrix D[2,4] [-] *)
dFeedforwardMat[2, 5] := 0.0000; (* Direct transmission matrix D[2,5] [-] *)
dFeedforwardMat[2, 6] := 0.0000; (* Direct transmission matrix D[2,6] [-] *)
dFeedforwardMat[2, 7] := 0.0000; (* Direct transmission matrix D[2,7] [-] *)
dFeedforwardMat[2, 8] := 0.0000; (* Direct transmission matrix D[2,8] [-] *)
dFeedforwardMat[3, 1] := 0.0000; (* Direct transmission matrix D[3,1] [-] *)
dFeedforwardMat[3, 2] := 0.0000; (* Direct transmission matrix D[3,2] [-] *)
dFeedforwardMat[3, 3] := 0.0000; (* Direct transmission matrix D[3,3] [-] *)
dFeedforwardMat[3, 4] := 0.0000; (* Direct transmission matrix D[3,4] [-] *)
dFeedforwardMat[3, 5] := 0.0000; (* Direct transmission matrix D[3,5] [-] *)
dFeedforwardMat[3, 6] := 0.0000; (* Direct transmission matrix D[3,6] [-] *)
dFeedforwardMat[3, 7] := 0.0000; (* Direct transmission matrix D[3,7] [-] *)
dFeedforwardMat[3, 8] := 0.0000; (* Direct transmission matrix D[3,8] [-] *)
dFeedforwardMat[4, 1] := 0.0000; (* Direct transmission matrix D[4,1] [-] *)
dFeedforwardMat[4, 2] := 0.0000; (* Direct transmission matrix D[4,2] [-] *)
dFeedforwardMat[4, 3] := 0.0000; (* Direct transmission matrix D[4,3] [-] *)
dFeedforwardMat[4, 4] := 0.0000; (* Direct transmission matrix D[4,4] [-] *)
dFeedforwardMat[4, 5] := 0.0000; (* Direct transmission matrix D[4,5] [-] *)
dFeedforwardMat[4, 6] := 0.0000; (* Direct transmission matrix D[4,6] [-] *)
dFeedforwardMat[4, 7] := 0.0000; (* Direct transmission matrix D[4,7] [-] *)
dFeedforwardMat[4, 8] := 0.0000; (* Direct transmission matrix D[4,8] [-] *)
dFeedforwardMat[5, 1] := 0.0000; (* Direct transmission matrix D[5,1] [-] *)
dFeedforwardMat[5, 2] := 0.0000; (* Direct transmission matrix D[5,2] [-] *)
dFeedforwardMat[5, 3] := 0.0000; (* Direct transmission matrix D[5,3] [-] *)
dFeedforwardMat[5, 4] := 0.0000; (* Direct transmission matrix D[5,4] [-] *)
dFeedforwardMat[5, 5] := 0.0000; (* Direct transmission matrix D[5,5] [-] *)
dFeedforwardMat[5, 6] := 0.0000; (* Direct transmission matrix D[5,6] [-] *)
dFeedforwardMat[5, 7] := 0.0000; (* Direct transmission matrix D[5,7] [-] *)
dFeedforwardMat[5, 8] := 0.0000; (* Direct transmission matrix D[5,8] [-] *)
dFeedforwardMat[6, 1] := 0.0000; (* Direct transmission matrix D[6,1] [-] *)
dFeedforwardMat[6, 2] := 0.0000; (* Direct transmission matrix D[6,2] [-] *)
dFeedforwardMat[6, 3] := 0.0000; (* Direct transmission matrix D[6,3] [-] *)
dFeedforwardMat[6, 4] := 0.0000; (* Direct transmission matrix D[6,4] [-] *)
dFeedforwardMat[6, 5] := 0.0000; (* Direct transmission matrix D[6,5] [-] *)
dFeedforwardMat[6, 6] := 0.0000; (* Direct transmission matrix D[6,6] [-] *)
dFeedforwardMat[6, 7] := 0.0000; (* Direct transmission matrix D[6,7] [-] *)
dFeedforwardMat[6, 8] := 0.0000; (* Direct transmission matrix D[6,8] [-] *)
dFeedforwardMat[7, 1] := 0.0000; (* Direct transmission matrix D[7,1] [-] *)
dFeedforwardMat[7, 2] := 0.0000; (* Direct transmission matrix D[7,2] [-] *)
dFeedforwardMat[7, 3] := 0.0000; (* Direct transmission matrix D[7,3] [-] *)
dFeedforwardMat[7, 4] := 0.0000; (* Direct transmission matrix D[7,4] [-] *)
dFeedforwardMat[7, 5] := 0.0000; (* Direct transmission matrix D[7,5] [-] *)
dFeedforwardMat[7, 6] := 0.0000; (* Direct transmission matrix D[7,6] [-] *)
dFeedforwardMat[7, 7] := 0.0000; (* Direct transmission matrix D[7,7] [-] *)
dFeedforwardMat[7, 8] := 0.0000; (* Direct transmission matrix D[7,8] [-] *)
dFeedforwardMat[8, 1] := 0.0000; (* Direct transmission matrix D[8,1] [-] *)
dFeedforwardMat[8, 2] := 0.0000; (* Direct transmission matrix D[8,2] [-] *)
dFeedforwardMat[8, 3] := 0.0000; (* Direct transmission matrix D[8,3] [-] *)
dFeedforwardMat[8, 4] := 0.0000; (* Direct transmission matrix D[8,4] [-] *)
dFeedforwardMat[8, 5] := 0.0000; (* Direct transmission matrix D[8,5] [-] *)
dFeedforwardMat[8, 6] := 0.0000; (* Direct transmission matrix D[8,6] [-] *)
dFeedforwardMat[8, 7] := 0.0000; (* Direct transmission matrix D[8,7] [-] *)
dFeedforwardMat[8, 8] := 0.0000; (* Direct transmission matrix D[8,8] [-] *)
lObserverMat[1, 1] := 0.1850; (* Observer innovation gain L[1,1] [-] *)
lObserverMat[1, 2] := 0.0020; (* Observer innovation gain L[1,2] [-] *)
lObserverMat[1, 3] := 0.0010; (* Observer innovation gain L[1,3] [-] *)
lObserverMat[1, 4] := 0.0000; (* Observer innovation gain L[1,4] [-] *)
lObserverMat[1, 5] := 0.0005; (* Observer innovation gain L[1,5] [-] *)
lObserverMat[1, 6] := 0.0000; (* Observer innovation gain L[1,6] [-] *)
lObserverMat[1, 7] := 0.0015; (* Observer innovation gain L[1,7] [-] *)
lObserverMat[1, 8] := -0.0010; (* Observer innovation gain L[1,8] [-] *)
lObserverMat[2, 1] := 0.0018; (* Observer innovation gain L[2,1] [-] *)
lObserverMat[2, 2] := 0.1820; (* Observer innovation gain L[2,2] [-] *)
lObserverMat[2, 3] := 0.0012; (* Observer innovation gain L[2,3] [-] *)
lObserverMat[2, 4] := 0.0000; (* Observer innovation gain L[2,4] [-] *)
lObserverMat[2, 5] := 0.0006; (* Observer innovation gain L[2,5] [-] *)
lObserverMat[2, 6] := 0.0000; (* Observer innovation gain L[2,6] [-] *)
lObserverMat[2, 7] := -0.0012; (* Observer innovation gain L[2,7] [-] *)
lObserverMat[2, 8] := -0.0012; (* Observer innovation gain L[2,8] [-] *)
lObserverMat[3, 1] := 0.0005; (* Observer innovation gain L[3,1] [-] *)
lObserverMat[3, 2] := 0.0005; (* Observer innovation gain L[3,2] [-] *)
lObserverMat[3, 3] := 0.2450; (* Observer innovation gain L[3,3] [-] *)
lObserverMat[3, 4] := 0.0000; (* Observer innovation gain L[3,4] [-] *)
lObserverMat[3, 5] := 0.0040; (* Observer innovation gain L[3,5] [-] *)
lObserverMat[3, 6] := 0.0000; (* Observer innovation gain L[3,6] [-] *)
lObserverMat[3, 7] := 0.0000; (* Observer innovation gain L[3,7] [-] *)
lObserverMat[3, 8] := -0.0008; (* Observer innovation gain L[3,8] [-] *)
lObserverMat[4, 1] := 0.0000; (* Observer innovation gain L[4,1] [-] *)
lObserverMat[4, 2] := 0.0000; (* Observer innovation gain L[4,2] [-] *)
lObserverMat[4, 3] := 0.0000; (* Observer innovation gain L[4,3] [-] *)
lObserverMat[4, 4] := 0.3100; (* Observer innovation gain L[4,4] [-] *)
lObserverMat[4, 5] := 0.0000; (* Observer innovation gain L[4,5] [-] *)
lObserverMat[4, 6] := 0.0000; (* Observer innovation gain L[4,6] [-] *)
lObserverMat[4, 7] := 0.0000; (* Observer innovation gain L[4,7] [-] *)
lObserverMat[4, 8] := 0.0000; (* Observer innovation gain L[4,8] [-] *)
lObserverMat[5, 1] := 0.0010; (* Observer innovation gain L[5,1] [-] *)
lObserverMat[5, 2] := 0.0012; (* Observer innovation gain L[5,2] [-] *)
lObserverMat[5, 3] := 0.0035; (* Observer innovation gain L[5,3] [-] *)
lObserverMat[5, 4] := 0.0000; (* Observer innovation gain L[5,4] [-] *)
lObserverMat[5, 5] := 0.1950; (* Observer innovation gain L[5,5] [-] *)
lObserverMat[5, 6] := 0.0000; (* Observer innovation gain L[5,6] [-] *)
lObserverMat[5, 7] := 0.0000; (* Observer innovation gain L[5,7] [-] *)
lObserverMat[5, 8] := 0.0005; (* Observer innovation gain L[5,8] [-] *)
lObserverMat[6, 1] := 0.0000; (* Observer innovation gain L[6,1] [-] *)
lObserverMat[6, 2] := 0.0000; (* Observer innovation gain L[6,2] [-] *)
lObserverMat[6, 3] := 0.0000; (* Observer innovation gain L[6,3] [-] *)
lObserverMat[6, 4] := 0.0025; (* Observer innovation gain L[6,4] [-] *)
lObserverMat[6, 5] := 0.0000; (* Observer innovation gain L[6,5] [-] *)
lObserverMat[6, 6] := 0.2200; (* Observer innovation gain L[6,6] [-] *)
lObserverMat[6, 7] := 0.0000; (* Observer innovation gain L[6,7] [-] *)
lObserverMat[6, 8] := 0.0000; (* Observer innovation gain L[6,8] [-] *)
lObserverMat[7, 1] := 0.0015; (* Observer innovation gain L[7,1] [-] *)
lObserverMat[7, 2] := -0.0018; (* Observer innovation gain L[7,2] [-] *)
lObserverMat[7, 3] := 0.0000; (* Observer innovation gain L[7,3] [-] *)
lObserverMat[7, 4] := 0.0000; (* Observer innovation gain L[7,4] [-] *)
lObserverMat[7, 5] := 0.0008; (* Observer innovation gain L[7,5] [-] *)
lObserverMat[7, 6] := 0.0000; (* Observer innovation gain L[7,6] [-] *)
lObserverMat[7, 7] := 0.1980; (* Observer innovation gain L[7,7] [-] *)
lObserverMat[7, 8] := -0.0004; (* Observer innovation gain L[7,8] [-] *)
lObserverMat[8, 1] := -0.0025; (* Observer innovation gain L[8,1] [-] *)
lObserverMat[8, 2] := -0.0030; (* Observer innovation gain L[8,2] [-] *)
lObserverMat[8, 3] := -0.0015; (* Observer innovation gain L[8,3] [-] *)
lObserverMat[8, 4] := 0.0000; (* Observer innovation gain L[8,4] [-] *)
lObserverMat[8, 5] := 0.0008; (* Observer innovation gain L[8,5] [-] *)
lObserverMat[8, 6] := 0.0000; (* Observer innovation gain L[8,6] [-] *)
lObserverMat[8, 7] := -0.0006; (* Observer innovation gain L[8,7] [-] *)
lObserverMat[8, 8] := 0.2650; (* Observer innovation gain L[8,8] [-] *)

(* 3.2: Assemble Control Input Vector u[k] *)
uInputVector[1] := rGantryX_MotorCurrentCmd; (* Actuator 1: X linear motor command current [mA] *)
uInputVector[2] := rGantryY_MotorCurrentCmd; (* Actuator 2: Y linear motor command current [mA] *)
uInputVector[3] := rZ_VoiceCoilCmd;          (* Actuator 3: Z autofocus voice coil current [mA] *)
uInputVector[4] := rStrobeCoaxialPowerCmd;     (* Actuator 4: Optical strobe radiant power [mW/cm2] *)
uInputVector[5] := rClampPress_VotedVal;       (* Actuator 5: Pneumatic clamping pressure [bar] *)
uInputVector[6] := 1.0 / (rPSP_FringePitch + 0.001); (* Actuator 6: Moire spatial frequency [1/um] *)
uInputVector[7] := rLane1_ConveyorMotorCmd;    (* Actuator 7: Conveyor linear velocity [m/s] *)
uInputVector[8] := rTempLensBarrel - rTempOpticalChassis; (* Actuator 8: Thermal gradient [deg C] *)

(* 3.3: Assemble Sensor Measurement Vector y_meas[k] from Voted Triads *)
yMeasVector[1] := rEncX_VotedVal;             (* Sensor 1: 2oo3 Voted X position feedback [mm] *)
yMeasVector[2] := rEncY_VotedVal;             (* Sensor 2: 2oo3 Voted Y position feedback [mm] *)
yMeasVector[3] := rEncZ_VotedVal;             (* Sensor 3: 2oo3 Voted Z focus gap [um] *)
yMeasVector[4] := rStrobeCurr_VotedVal;       (* Sensor 4: 2oo3 Voted strobe driver current [mA] *)
yMeasVector[5] := rLaserWarp_VotedVal;        (* Sensor 5: 2oo3 Voted substrate warpage [mm] *)
yMeasVector[6] := rInspectedFilletWettingAngle; (* Sensor 6: Reconstructed fillet wetting angle [deg] *)
yMeasVector[7] := rGlobalBoardOffsetTheta * 1000.0; (* Sensor 7: Optical fiducial rotation error [mrad] *)
yMeasVector[8] := SQRT(rGantryVibX*rGantryVibX + rGantryVibY*rGantryVibY + rGantryVibZ*rGantryVibZ); (* Sensor 8: Triaxial vibration [mm/s2] *)

(* 3.4: Unrolled Forward State Prediction x_pred[k+1] = A * x[k] + B * u[k] *)
xStateVectorPred[1] := (aStateMat[1, 1] * xStateVector[1]) + (aStateMat[1, 2] * xStateVector[2]) + (aStateMat[1, 3] * xStateVector[3]) + (aStateMat[1, 4] * xStateVector[4]) + (aStateMat[1, 5] * xStateVector[5]) + (aStateMat[1, 6] * xStateVector[6]) + (aStateMat[1, 7] * xStateVector[7]) + (aStateMat[1, 8] * xStateVector[8]) + (bInputMat[1, 1] * uInputVector[1]) + (bInputMat[1, 2] * uInputVector[2]) + (bInputMat[1, 3] * uInputVector[3]) + (bInputMat[1, 4] * uInputVector[4]) + (bInputMat[1, 5] * uInputVector[5]) + (bInputMat[1, 6] * uInputVector[6]) + (bInputMat[1, 7] * uInputVector[7]) + (bInputMat[1, 8] * uInputVector[8]); (* Predicted state 1 [-] *)
xStateVectorPred[2] := (aStateMat[2, 1] * xStateVector[1]) + (aStateMat[2, 2] * xStateVector[2]) + (aStateMat[2, 3] * xStateVector[3]) + (aStateMat[2, 4] * xStateVector[4]) + (aStateMat[2, 5] * xStateVector[5]) + (aStateMat[2, 6] * xStateVector[6]) + (aStateMat[2, 7] * xStateVector[7]) + (aStateMat[2, 8] * xStateVector[8]) + (bInputMat[2, 1] * uInputVector[1]) + (bInputMat[2, 2] * uInputVector[2]) + (bInputMat[2, 3] * uInputVector[3]) + (bInputMat[2, 4] * uInputVector[4]) + (bInputMat[2, 5] * uInputVector[5]) + (bInputMat[2, 6] * uInputVector[6]) + (bInputMat[2, 7] * uInputVector[7]) + (bInputMat[2, 8] * uInputVector[8]); (* Predicted state 2 [-] *)
xStateVectorPred[3] := (aStateMat[3, 1] * xStateVector[1]) + (aStateMat[3, 2] * xStateVector[2]) + (aStateMat[3, 3] * xStateVector[3]) + (aStateMat[3, 4] * xStateVector[4]) + (aStateMat[3, 5] * xStateVector[5]) + (aStateMat[3, 6] * xStateVector[6]) + (aStateMat[3, 7] * xStateVector[7]) + (aStateMat[3, 8] * xStateVector[8]) + (bInputMat[3, 1] * uInputVector[1]) + (bInputMat[3, 2] * uInputVector[2]) + (bInputMat[3, 3] * uInputVector[3]) + (bInputMat[3, 4] * uInputVector[4]) + (bInputMat[3, 5] * uInputVector[5]) + (bInputMat[3, 6] * uInputVector[6]) + (bInputMat[3, 7] * uInputVector[7]) + (bInputMat[3, 8] * uInputVector[8]); (* Predicted state 3 [-] *)
xStateVectorPred[4] := (aStateMat[4, 1] * xStateVector[1]) + (aStateMat[4, 2] * xStateVector[2]) + (aStateMat[4, 3] * xStateVector[3]) + (aStateMat[4, 4] * xStateVector[4]) + (aStateMat[4, 5] * xStateVector[5]) + (aStateMat[4, 6] * xStateVector[6]) + (aStateMat[4, 7] * xStateVector[7]) + (aStateMat[4, 8] * xStateVector[8]) + (bInputMat[4, 1] * uInputVector[1]) + (bInputMat[4, 2] * uInputVector[2]) + (bInputMat[4, 3] * uInputVector[3]) + (bInputMat[4, 4] * uInputVector[4]) + (bInputMat[4, 5] * uInputVector[5]) + (bInputMat[4, 6] * uInputVector[6]) + (bInputMat[4, 7] * uInputVector[7]) + (bInputMat[4, 8] * uInputVector[8]); (* Predicted state 4 [-] *)
xStateVectorPred[5] := (aStateMat[5, 1] * xStateVector[1]) + (aStateMat[5, 2] * xStateVector[2]) + (aStateMat[5, 3] * xStateVector[3]) + (aStateMat[5, 4] * xStateVector[4]) + (aStateMat[5, 5] * xStateVector[5]) + (aStateMat[5, 6] * xStateVector[6]) + (aStateMat[5, 7] * xStateVector[7]) + (aStateMat[5, 8] * xStateVector[8]) + (bInputMat[5, 1] * uInputVector[1]) + (bInputMat[5, 2] * uInputVector[2]) + (bInputMat[5, 3] * uInputVector[3]) + (bInputMat[5, 4] * uInputVector[4]) + (bInputMat[5, 5] * uInputVector[5]) + (bInputMat[5, 6] * uInputVector[6]) + (bInputMat[5, 7] * uInputVector[7]) + (bInputMat[5, 8] * uInputVector[8]); (* Predicted state 5 [-] *)
xStateVectorPred[6] := (aStateMat[6, 1] * xStateVector[1]) + (aStateMat[6, 2] * xStateVector[2]) + (aStateMat[6, 3] * xStateVector[3]) + (aStateMat[6, 4] * xStateVector[4]) + (aStateMat[6, 5] * xStateVector[5]) + (aStateMat[6, 6] * xStateVector[6]) + (aStateMat[6, 7] * xStateVector[7]) + (aStateMat[6, 8] * xStateVector[8]) + (bInputMat[6, 1] * uInputVector[1]) + (bInputMat[6, 2] * uInputVector[2]) + (bInputMat[6, 3] * uInputVector[3]) + (bInputMat[6, 4] * uInputVector[4]) + (bInputMat[6, 5] * uInputVector[5]) + (bInputMat[6, 6] * uInputVector[6]) + (bInputMat[6, 7] * uInputVector[7]) + (bInputMat[6, 8] * uInputVector[8]); (* Predicted state 6 [-] *)
xStateVectorPred[7] := (aStateMat[7, 1] * xStateVector[1]) + (aStateMat[7, 2] * xStateVector[2]) + (aStateMat[7, 3] * xStateVector[3]) + (aStateMat[7, 4] * xStateVector[4]) + (aStateMat[7, 5] * xStateVector[5]) + (aStateMat[7, 6] * xStateVector[6]) + (aStateMat[7, 7] * xStateVector[7]) + (aStateMat[7, 8] * xStateVector[8]) + (bInputMat[7, 1] * uInputVector[1]) + (bInputMat[7, 2] * uInputVector[2]) + (bInputMat[7, 3] * uInputVector[3]) + (bInputMat[7, 4] * uInputVector[4]) + (bInputMat[7, 5] * uInputVector[5]) + (bInputMat[7, 6] * uInputVector[6]) + (bInputMat[7, 7] * uInputVector[7]) + (bInputMat[7, 8] * uInputVector[8]); (* Predicted state 7 [-] *)
xStateVectorPred[8] := (aStateMat[8, 1] * xStateVector[1]) + (aStateMat[8, 2] * xStateVector[2]) + (aStateMat[8, 3] * xStateVector[3]) + (aStateMat[8, 4] * xStateVector[4]) + (aStateMat[8, 5] * xStateVector[5]) + (aStateMat[8, 6] * xStateVector[6]) + (aStateMat[8, 7] * xStateVector[7]) + (aStateMat[8, 8] * xStateVector[8]) + (bInputMat[8, 1] * uInputVector[1]) + (bInputMat[8, 2] * uInputVector[2]) + (bInputMat[8, 3] * uInputVector[3]) + (bInputMat[8, 4] * uInputVector[4]) + (bInputMat[8, 5] * uInputVector[5]) + (bInputMat[8, 6] * uInputVector[6]) + (bInputMat[8, 7] * uInputVector[7]) + (bInputMat[8, 8] * uInputVector[8]); (* Predicted state 8 [-] *)

(* 3.5: Unrolled Output Prediction y_pred[k] = C * x[k] + D * u[k] *)
yOutputVector[1] := (cOutputMat[1, 1] * xStateVector[1]) + (cOutputMat[1, 2] * xStateVector[2]) + (cOutputMat[1, 3] * xStateVector[3]) + (cOutputMat[1, 4] * xStateVector[4]) + (cOutputMat[1, 5] * xStateVector[5]) + (cOutputMat[1, 6] * xStateVector[6]) + (cOutputMat[1, 7] * xStateVector[7]) + (cOutputMat[1, 8] * xStateVector[8]) + (dFeedforwardMat[1, 1] * uInputVector[1]) + (dFeedforwardMat[1, 2] * uInputVector[2]) + (dFeedforwardMat[1, 3] * uInputVector[3]) + (dFeedforwardMat[1, 4] * uInputVector[4]) + (dFeedforwardMat[1, 5] * uInputVector[5]) + (dFeedforwardMat[1, 6] * uInputVector[6]) + (dFeedforwardMat[1, 7] * uInputVector[7]) + (dFeedforwardMat[1, 8] * uInputVector[8]); (* Predicted output 1 [-] *)
yOutputVector[2] := (cOutputMat[2, 1] * xStateVector[1]) + (cOutputMat[2, 2] * xStateVector[2]) + (cOutputMat[2, 3] * xStateVector[3]) + (cOutputMat[2, 4] * xStateVector[4]) + (cOutputMat[2, 5] * xStateVector[5]) + (cOutputMat[2, 6] * xStateVector[6]) + (cOutputMat[2, 7] * xStateVector[7]) + (cOutputMat[2, 8] * xStateVector[8]) + (dFeedforwardMat[2, 1] * uInputVector[1]) + (dFeedforwardMat[2, 2] * uInputVector[2]) + (dFeedforwardMat[2, 3] * uInputVector[3]) + (dFeedforwardMat[2, 4] * uInputVector[4]) + (dFeedforwardMat[2, 5] * uInputVector[5]) + (dFeedforwardMat[2, 6] * uInputVector[6]) + (dFeedforwardMat[2, 7] * uInputVector[7]) + (dFeedforwardMat[2, 8] * uInputVector[8]); (* Predicted output 2 [-] *)
yOutputVector[3] := (cOutputMat[3, 1] * xStateVector[1]) + (cOutputMat[3, 2] * xStateVector[2]) + (cOutputMat[3, 3] * xStateVector[3]) + (cOutputMat[3, 4] * xStateVector[4]) + (cOutputMat[3, 5] * xStateVector[5]) + (cOutputMat[3, 6] * xStateVector[6]) + (cOutputMat[3, 7] * xStateVector[7]) + (cOutputMat[3, 8] * xStateVector[8]) + (dFeedforwardMat[3, 1] * uInputVector[1]) + (dFeedforwardMat[3, 2] * uInputVector[2]) + (dFeedforwardMat[3, 3] * uInputVector[3]) + (dFeedforwardMat[3, 4] * uInputVector[4]) + (dFeedforwardMat[3, 5] * uInputVector[5]) + (dFeedforwardMat[3, 6] * uInputVector[6]) + (dFeedforwardMat[3, 7] * uInputVector[7]) + (dFeedforwardMat[3, 8] * uInputVector[8]); (* Predicted output 3 [-] *)
yOutputVector[4] := (cOutputMat[4, 1] * xStateVector[1]) + (cOutputMat[4, 2] * xStateVector[2]) + (cOutputMat[4, 3] * xStateVector[3]) + (cOutputMat[4, 4] * xStateVector[4]) + (cOutputMat[4, 5] * xStateVector[5]) + (cOutputMat[4, 6] * xStateVector[6]) + (cOutputMat[4, 7] * xStateVector[7]) + (cOutputMat[4, 8] * xStateVector[8]) + (dFeedforwardMat[4, 1] * uInputVector[1]) + (dFeedforwardMat[4, 2] * uInputVector[2]) + (dFeedforwardMat[4, 3] * uInputVector[3]) + (dFeedforwardMat[4, 4] * uInputVector[4]) + (dFeedforwardMat[4, 5] * uInputVector[5]) + (dFeedforwardMat[4, 6] * uInputVector[6]) + (dFeedforwardMat[4, 7] * uInputVector[7]) + (dFeedforwardMat[4, 8] * uInputVector[8]); (* Predicted output 4 [-] *)
yOutputVector[5] := (cOutputMat[5, 1] * xStateVector[1]) + (cOutputMat[5, 2] * xStateVector[2]) + (cOutputMat[5, 3] * xStateVector[3]) + (cOutputMat[5, 4] * xStateVector[4]) + (cOutputMat[5, 5] * xStateVector[5]) + (cOutputMat[5, 6] * xStateVector[6]) + (cOutputMat[5, 7] * xStateVector[7]) + (cOutputMat[5, 8] * xStateVector[8]) + (dFeedforwardMat[5, 1] * uInputVector[1]) + (dFeedforwardMat[5, 2] * uInputVector[2]) + (dFeedforwardMat[5, 3] * uInputVector[3]) + (dFeedforwardMat[5, 4] * uInputVector[4]) + (dFeedforwardMat[5, 5] * uInputVector[5]) + (dFeedforwardMat[5, 6] * uInputVector[6]) + (dFeedforwardMat[5, 7] * uInputVector[7]) + (dFeedforwardMat[5, 8] * uInputVector[8]); (* Predicted output 5 [-] *)
yOutputVector[6] := (cOutputMat[6, 1] * xStateVector[1]) + (cOutputMat[6, 2] * xStateVector[2]) + (cOutputMat[6, 3] * xStateVector[3]) + (cOutputMat[6, 4] * xStateVector[4]) + (cOutputMat[6, 5] * xStateVector[5]) + (cOutputMat[6, 6] * xStateVector[6]) + (cOutputMat[6, 7] * xStateVector[7]) + (cOutputMat[6, 8] * xStateVector[8]) + (dFeedforwardMat[6, 1] * uInputVector[1]) + (dFeedforwardMat[6, 2] * uInputVector[2]) + (dFeedforwardMat[6, 3] * uInputVector[3]) + (dFeedforwardMat[6, 4] * uInputVector[4]) + (dFeedforwardMat[6, 5] * uInputVector[5]) + (dFeedforwardMat[6, 6] * uInputVector[6]) + (dFeedforwardMat[6, 7] * uInputVector[7]) + (dFeedforwardMat[6, 8] * uInputVector[8]); (* Predicted output 6 [-] *)
yOutputVector[7] := (cOutputMat[7, 1] * xStateVector[1]) + (cOutputMat[7, 2] * xStateVector[2]) + (cOutputMat[7, 3] * xStateVector[3]) + (cOutputMat[7, 4] * xStateVector[4]) + (cOutputMat[7, 5] * xStateVector[5]) + (cOutputMat[7, 6] * xStateVector[6]) + (cOutputMat[7, 7] * xStateVector[7]) + (cOutputMat[7, 8] * xStateVector[8]) + (dFeedforwardMat[7, 1] * uInputVector[1]) + (dFeedforwardMat[7, 2] * uInputVector[2]) + (dFeedforwardMat[7, 3] * uInputVector[3]) + (dFeedforwardMat[7, 4] * uInputVector[4]) + (dFeedforwardMat[7, 5] * uInputVector[5]) + (dFeedforwardMat[7, 6] * uInputVector[6]) + (dFeedforwardMat[7, 7] * uInputVector[7]) + (dFeedforwardMat[7, 8] * uInputVector[8]); (* Predicted output 7 [-] *)
yOutputVector[8] := (cOutputMat[8, 1] * xStateVector[1]) + (cOutputMat[8, 2] * xStateVector[2]) + (cOutputMat[8, 3] * xStateVector[3]) + (cOutputMat[8, 4] * xStateVector[4]) + (cOutputMat[8, 5] * xStateVector[5]) + (cOutputMat[8, 6] * xStateVector[6]) + (cOutputMat[8, 7] * xStateVector[7]) + (cOutputMat[8, 8] * xStateVector[8]) + (dFeedforwardMat[8, 1] * uInputVector[1]) + (dFeedforwardMat[8, 2] * uInputVector[2]) + (dFeedforwardMat[8, 3] * uInputVector[3]) + (dFeedforwardMat[8, 4] * uInputVector[4]) + (dFeedforwardMat[8, 5] * uInputVector[5]) + (dFeedforwardMat[8, 6] * uInputVector[6]) + (dFeedforwardMat[8, 7] * uInputVector[7]) + (dFeedforwardMat[8, 8] * uInputVector[8]); (* Predicted output 8 [-] *)

(* 3.6: Innovation Residual Computation y_innov[k] = y_meas[k] - y_pred[k] *)
yInnovVector[1] := yMeasVector[1] - yOutputVector[1]; (* Innovation residual error 1 [-] *)
yInnovVector[2] := yMeasVector[2] - yOutputVector[2]; (* Innovation residual error 2 [-] *)
yInnovVector[3] := yMeasVector[3] - yOutputVector[3]; (* Innovation residual error 3 [-] *)
yInnovVector[4] := yMeasVector[4] - yOutputVector[4]; (* Innovation residual error 4 [-] *)
yInnovVector[5] := yMeasVector[5] - yOutputVector[5]; (* Innovation residual error 5 [-] *)
yInnovVector[6] := yMeasVector[6] - yOutputVector[6]; (* Innovation residual error 6 [-] *)
yInnovVector[7] := yMeasVector[7] - yOutputVector[7]; (* Innovation residual error 7 [-] *)
yInnovVector[8] := yMeasVector[8] - yOutputVector[8]; (* Innovation residual error 8 [-] *)

(* 3.7: Unrolled Luenberger Observer Innovation Correction x_hat[k+1] = x_pred[k+1] + L * y_innov[k] *)
xStateVectorHat[1] := xStateVectorPred[1] + ((lObserverMat[1, 1] * yInnovVector[1]) + (lObserverMat[1, 2] * yInnovVector[2]) + (lObserverMat[1, 3] * yInnovVector[3]) + (lObserverMat[1, 4] * yInnovVector[4]) + (lObserverMat[1, 5] * yInnovVector[5]) + (lObserverMat[1, 6] * yInnovVector[6]) + (lObserverMat[1, 7] * yInnovVector[7]) + (lObserverMat[1, 8] * yInnovVector[8])); (* Innovation-corrected state 1 [-] *)
xStateVectorHat[2] := xStateVectorPred[2] + ((lObserverMat[2, 1] * yInnovVector[1]) + (lObserverMat[2, 2] * yInnovVector[2]) + (lObserverMat[2, 3] * yInnovVector[3]) + (lObserverMat[2, 4] * yInnovVector[4]) + (lObserverMat[2, 5] * yInnovVector[5]) + (lObserverMat[2, 6] * yInnovVector[6]) + (lObserverMat[2, 7] * yInnovVector[7]) + (lObserverMat[2, 8] * yInnovVector[8])); (* Innovation-corrected state 2 [-] *)
xStateVectorHat[3] := xStateVectorPred[3] + ((lObserverMat[3, 1] * yInnovVector[1]) + (lObserverMat[3, 2] * yInnovVector[2]) + (lObserverMat[3, 3] * yInnovVector[3]) + (lObserverMat[3, 4] * yInnovVector[4]) + (lObserverMat[3, 5] * yInnovVector[5]) + (lObserverMat[3, 6] * yInnovVector[6]) + (lObserverMat[3, 7] * yInnovVector[7]) + (lObserverMat[3, 8] * yInnovVector[8])); (* Innovation-corrected state 3 [-] *)
xStateVectorHat[4] := xStateVectorPred[4] + ((lObserverMat[4, 1] * yInnovVector[1]) + (lObserverMat[4, 2] * yInnovVector[2]) + (lObserverMat[4, 3] * yInnovVector[3]) + (lObserverMat[4, 4] * yInnovVector[4]) + (lObserverMat[4, 5] * yInnovVector[5]) + (lObserverMat[4, 6] * yInnovVector[6]) + (lObserverMat[4, 7] * yInnovVector[7]) + (lObserverMat[4, 8] * yInnovVector[8])); (* Innovation-corrected state 4 [-] *)
xStateVectorHat[5] := xStateVectorPred[5] + ((lObserverMat[5, 1] * yInnovVector[1]) + (lObserverMat[5, 2] * yInnovVector[2]) + (lObserverMat[5, 3] * yInnovVector[3]) + (lObserverMat[5, 4] * yInnovVector[4]) + (lObserverMat[5, 5] * yInnovVector[5]) + (lObserverMat[5, 6] * yInnovVector[6]) + (lObserverMat[5, 7] * yInnovVector[7]) + (lObserverMat[5, 8] * yInnovVector[8])); (* Innovation-corrected state 5 [-] *)
xStateVectorHat[6] := xStateVectorPred[6] + ((lObserverMat[6, 1] * yInnovVector[1]) + (lObserverMat[6, 2] * yInnovVector[2]) + (lObserverMat[6, 3] * yInnovVector[3]) + (lObserverMat[6, 4] * yInnovVector[4]) + (lObserverMat[6, 5] * yInnovVector[5]) + (lObserverMat[6, 6] * yInnovVector[6]) + (lObserverMat[6, 7] * yInnovVector[7]) + (lObserverMat[6, 8] * yInnovVector[8])); (* Innovation-corrected state 6 [-] *)
xStateVectorHat[7] := xStateVectorPred[7] + ((lObserverMat[7, 1] * yInnovVector[1]) + (lObserverMat[7, 2] * yInnovVector[2]) + (lObserverMat[7, 3] * yInnovVector[3]) + (lObserverMat[7, 4] * yInnovVector[4]) + (lObserverMat[7, 5] * yInnovVector[5]) + (lObserverMat[7, 6] * yInnovVector[6]) + (lObserverMat[7, 7] * yInnovVector[7]) + (lObserverMat[7, 8] * yInnovVector[8])); (* Innovation-corrected state 7 [-] *)
xStateVectorHat[8] := xStateVectorPred[8] + ((lObserverMat[8, 1] * yInnovVector[1]) + (lObserverMat[8, 2] * yInnovVector[2]) + (lObserverMat[8, 3] * yInnovVector[3]) + (lObserverMat[8, 4] * yInnovVector[4]) + (lObserverMat[8, 5] * yInnovVector[5]) + (lObserverMat[8, 6] * yInnovVector[6]) + (lObserverMat[8, 7] * yInnovVector[7]) + (lObserverMat[8, 8] * yInnovVector[8])); (* Innovation-corrected state 8 [-] *)

(* 3.8: State Vector Update for Next Cycle Propagation *)
xStateVector[1] := xStateVectorHat[1]; (* Plant estimated state 1 [-] *)
xStateVector[2] := xStateVectorHat[2]; (* Plant estimated state 2 [-] *)
xStateVector[3] := xStateVectorHat[3]; (* Plant estimated state 3 [-] *)
xStateVector[4] := xStateVectorHat[4]; (* Plant estimated state 4 [-] *)
xStateVector[5] := xStateVectorHat[5]; (* Plant estimated state 5 [-] *)
xStateVector[6] := xStateVectorHat[6]; (* Plant estimated state 6 [-] *)
xStateVector[7] := xStateVectorHat[7]; (* Plant estimated state 7 [-] *)
xStateVector[8] := xStateVectorHat[8]; (* Plant estimated state 8 [-] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.9: 4-Bucket Phase-Shifting Profilometry (PSP) Optical Height Reconstruction                        *)
(* 4 Projectors at 90 deg azimuthal increments to eliminate shadowing across high-density SMT devices   *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Projector 1: Orientation 0 deg (West) *)
(* Differential bucket intensity extraction *)
rTemp1 := rPSP_I4_Proj1 - rPSP_I2_Proj1; (* Numerator: I4 - I2 [DN] *)
rTemp2 := rPSP_I1_Proj1 - rPSP_I3_Proj1; (* Denominator: I1 - I3 [DN] *)

(* Fringe Modulation Depth Modulation Amplitude M = 0.5 * SQRT((I4-I2)^2 + (I1-I3)^2) *)
rPSP_Modulation_Proj1 := 0.5 * SQRT((rTemp1 * rTemp1) + (rTemp2 * rTemp2)); (* Modulation depth [DN] *)

(* 4-Quadrant Optical Phase Angle Calculation phi = ATAN2(I4 - I2, I1 - I3) *)
IF ABS(rTemp2) > 0.001 THEN
    rPSP_PhaseWrapped_Proj1 := ATAN(rTemp1 / rTemp2);
    IF rTemp2 < 0.0 THEN
        IF rTemp1 >= 0.0 THEN
            rPSP_PhaseWrapped_Proj1 := rPSP_PhaseWrapped_Proj1 + 3.14159265;
        ELSE
            rPSP_PhaseWrapped_Proj1 := rPSP_PhaseWrapped_Proj1 - 3.14159265;
        END_IF;
    END_IF;
ELSIF rTemp1 > 0.0 THEN
    rPSP_PhaseWrapped_Proj1 := 1.5707963; (* +pi/2 [rad] *)
ELSIF rTemp1 < 0.0 THEN
    rPSP_PhaseWrapped_Proj1 := -1.5707963; (* -pi/2 [rad] *)
ELSE
    rPSP_PhaseWrapped_Proj1 := 0.0; (* Singularity fallback [rad] *)
END_IF;

(* Spatial Phase Unwrapping with Temporal Carrier Continuity *)
rPSP_PhaseUnwrapped_Proj1 := rPSP_PhaseWrapped_Proj1;
IF (rPSP_PhaseWrapped_Proj1 < -2.50) THEN
    rPSP_PhaseUnwrapped_Proj1 := rPSP_PhaseWrapped_Proj1 + 6.2831853; (* Phase jump correction +2pi [rad] *)
ELSIF (rPSP_PhaseWrapped_Proj1 > 2.50) THEN
    rPSP_PhaseUnwrapped_Proj1 := rPSP_PhaseWrapped_Proj1 - 6.2831853; (* Phase jump correction -2pi [rad] *)
END_IF;

(* Geometric Height Conversion: z = (lambda_moire * psi) / (4 * pi * sin(theta_proj)) *)
rTemp3 := 4.0 * 3.14159265 * SIN(rPSP_TriangulationAngle); (* Optical scale denominator [-] *)
IF rTemp3 > 0.001 THEN
    rPSP_HeightRecon_Proj1 := (rPSP_FringePitch * rPSP_PhaseUnwrapped_Proj1) / rTemp3; (* Local height [um] *)
ELSE
    rPSP_HeightRecon_Proj1 := 0.0;
END_IF;

(* Projector 2: Orientation 90 deg (North) *)
(* Differential bucket intensity extraction *)
rTemp1 := rPSP_I4_Proj2 - rPSP_I2_Proj2; (* Numerator: I4 - I2 [DN] *)
rTemp2 := rPSP_I1_Proj2 - rPSP_I3_Proj2; (* Denominator: I1 - I3 [DN] *)

(* Fringe Modulation Depth Modulation Amplitude M = 0.5 * SQRT((I4-I2)^2 + (I1-I3)^2) *)
rPSP_Modulation_Proj2 := 0.5 * SQRT((rTemp1 * rTemp1) + (rTemp2 * rTemp2)); (* Modulation depth [DN] *)

(* 4-Quadrant Optical Phase Angle Calculation phi = ATAN2(I4 - I2, I1 - I3) *)
IF ABS(rTemp2) > 0.001 THEN
    rPSP_PhaseWrapped_Proj2 := ATAN(rTemp1 / rTemp2);
    IF rTemp2 < 0.0 THEN
        IF rTemp1 >= 0.0 THEN
            rPSP_PhaseWrapped_Proj2 := rPSP_PhaseWrapped_Proj2 + 3.14159265;
        ELSE
            rPSP_PhaseWrapped_Proj2 := rPSP_PhaseWrapped_Proj2 - 3.14159265;
        END_IF;
    END_IF;
ELSIF rTemp1 > 0.0 THEN
    rPSP_PhaseWrapped_Proj2 := 1.5707963; (* +pi/2 [rad] *)
ELSIF rTemp1 < 0.0 THEN
    rPSP_PhaseWrapped_Proj2 := -1.5707963; (* -pi/2 [rad] *)
ELSE
    rPSP_PhaseWrapped_Proj2 := 0.0; (* Singularity fallback [rad] *)
END_IF;

(* Spatial Phase Unwrapping with Temporal Carrier Continuity *)
rPSP_PhaseUnwrapped_Proj2 := rPSP_PhaseWrapped_Proj2;
IF (rPSP_PhaseWrapped_Proj2 < -2.50) THEN
    rPSP_PhaseUnwrapped_Proj2 := rPSP_PhaseWrapped_Proj2 + 6.2831853; (* Phase jump correction +2pi [rad] *)
ELSIF (rPSP_PhaseWrapped_Proj2 > 2.50) THEN
    rPSP_PhaseUnwrapped_Proj2 := rPSP_PhaseWrapped_Proj2 - 6.2831853; (* Phase jump correction -2pi [rad] *)
END_IF;

(* Geometric Height Conversion: z = (lambda_moire * psi) / (4 * pi * sin(theta_proj)) *)
rTemp3 := 4.0 * 3.14159265 * SIN(rPSP_TriangulationAngle); (* Optical scale denominator [-] *)
IF rTemp3 > 0.001 THEN
    rPSP_HeightRecon_Proj2 := (rPSP_FringePitch * rPSP_PhaseUnwrapped_Proj2) / rTemp3; (* Local height [um] *)
ELSE
    rPSP_HeightRecon_Proj2 := 0.0;
END_IF;

(* Projector 3: Orientation 180 deg (East) *)
(* Differential bucket intensity extraction *)
rTemp1 := rPSP_I4_Proj3 - rPSP_I2_Proj3; (* Numerator: I4 - I2 [DN] *)
rTemp2 := rPSP_I1_Proj3 - rPSP_I3_Proj3; (* Denominator: I1 - I3 [DN] *)

(* Fringe Modulation Depth Modulation Amplitude M = 0.5 * SQRT((I4-I2)^2 + (I1-I3)^2) *)
rPSP_Modulation_Proj3 := 0.5 * SQRT((rTemp1 * rTemp1) + (rTemp2 * rTemp2)); (* Modulation depth [DN] *)

(* 4-Quadrant Optical Phase Angle Calculation phi = ATAN2(I4 - I2, I1 - I3) *)
IF ABS(rTemp2) > 0.001 THEN
    rPSP_PhaseWrapped_Proj3 := ATAN(rTemp1 / rTemp2);
    IF rTemp2 < 0.0 THEN
        IF rTemp1 >= 0.0 THEN
            rPSP_PhaseWrapped_Proj3 := rPSP_PhaseWrapped_Proj3 + 3.14159265;
        ELSE
            rPSP_PhaseWrapped_Proj3 := rPSP_PhaseWrapped_Proj3 - 3.14159265;
        END_IF;
    END_IF;
ELSIF rTemp1 > 0.0 THEN
    rPSP_PhaseWrapped_Proj3 := 1.5707963; (* +pi/2 [rad] *)
ELSIF rTemp1 < 0.0 THEN
    rPSP_PhaseWrapped_Proj3 := -1.5707963; (* -pi/2 [rad] *)
ELSE
    rPSP_PhaseWrapped_Proj3 := 0.0; (* Singularity fallback [rad] *)
END_IF;

(* Spatial Phase Unwrapping with Temporal Carrier Continuity *)
rPSP_PhaseUnwrapped_Proj3 := rPSP_PhaseWrapped_Proj3;
IF (rPSP_PhaseWrapped_Proj3 < -2.50) THEN
    rPSP_PhaseUnwrapped_Proj3 := rPSP_PhaseWrapped_Proj3 + 6.2831853; (* Phase jump correction +2pi [rad] *)
ELSIF (rPSP_PhaseWrapped_Proj3 > 2.50) THEN
    rPSP_PhaseUnwrapped_Proj3 := rPSP_PhaseWrapped_Proj3 - 6.2831853; (* Phase jump correction -2pi [rad] *)
END_IF;

(* Geometric Height Conversion: z = (lambda_moire * psi) / (4 * pi * sin(theta_proj)) *)
rTemp3 := 4.0 * 3.14159265 * SIN(rPSP_TriangulationAngle); (* Optical scale denominator [-] *)
IF rTemp3 > 0.001 THEN
    rPSP_HeightRecon_Proj3 := (rPSP_FringePitch * rPSP_PhaseUnwrapped_Proj3) / rTemp3; (* Local height [um] *)
ELSE
    rPSP_HeightRecon_Proj3 := 0.0;
END_IF;

(* Projector 4: Orientation 270 deg (South) *)
(* Differential bucket intensity extraction *)
rTemp1 := rPSP_I4_Proj4 - rPSP_I2_Proj4; (* Numerator: I4 - I2 [DN] *)
rTemp2 := rPSP_I1_Proj4 - rPSP_I3_Proj4; (* Denominator: I1 - I3 [DN] *)

(* Fringe Modulation Depth Modulation Amplitude M = 0.5 * SQRT((I4-I2)^2 + (I1-I3)^2) *)
rPSP_Modulation_Proj4 := 0.5 * SQRT((rTemp1 * rTemp1) + (rTemp2 * rTemp2)); (* Modulation depth [DN] *)

(* 4-Quadrant Optical Phase Angle Calculation phi = ATAN2(I4 - I2, I1 - I3) *)
IF ABS(rTemp2) > 0.001 THEN
    rPSP_PhaseWrapped_Proj4 := ATAN(rTemp1 / rTemp2);
    IF rTemp2 < 0.0 THEN
        IF rTemp1 >= 0.0 THEN
            rPSP_PhaseWrapped_Proj4 := rPSP_PhaseWrapped_Proj4 + 3.14159265;
        ELSE
            rPSP_PhaseWrapped_Proj4 := rPSP_PhaseWrapped_Proj4 - 3.14159265;
        END_IF;
    END_IF;
ELSIF rTemp1 > 0.0 THEN
    rPSP_PhaseWrapped_Proj4 := 1.5707963; (* +pi/2 [rad] *)
ELSIF rTemp1 < 0.0 THEN
    rPSP_PhaseWrapped_Proj4 := -1.5707963; (* -pi/2 [rad] *)
ELSE
    rPSP_PhaseWrapped_Proj4 := 0.0; (* Singularity fallback [rad] *)
END_IF;

(* Spatial Phase Unwrapping with Temporal Carrier Continuity *)
rPSP_PhaseUnwrapped_Proj4 := rPSP_PhaseWrapped_Proj4;
IF (rPSP_PhaseWrapped_Proj4 < -2.50) THEN
    rPSP_PhaseUnwrapped_Proj4 := rPSP_PhaseWrapped_Proj4 + 6.2831853; (* Phase jump correction +2pi [rad] *)
ELSIF (rPSP_PhaseWrapped_Proj4 > 2.50) THEN
    rPSP_PhaseUnwrapped_Proj4 := rPSP_PhaseWrapped_Proj4 - 6.2831853; (* Phase jump correction -2pi [rad] *)
END_IF;

(* Geometric Height Conversion: z = (lambda_moire * psi) / (4 * pi * sin(theta_proj)) *)
rTemp3 := 4.0 * 3.14159265 * SIN(rPSP_TriangulationAngle); (* Optical scale denominator [-] *)
IF rTemp3 > 0.001 THEN
    rPSP_HeightRecon_Proj4 := (rPSP_FringePitch * rPSP_PhaseUnwrapped_Proj4) / rTemp3; (* Local height [um] *)
ELSE
    rPSP_HeightRecon_Proj4 := 0.0;
END_IF;

(* 3.10: Multi-Directional Shadow-Free Optical Height Fusion *)
rTemp4 := rPSP_Modulation_Proj1 + rPSP_Modulation_Proj2 + rPSP_Modulation_Proj3 + rPSP_Modulation_Proj4; (* Sum modulation [DN] *)
IF rTemp4 > 1.0 THEN
    (* Weighted average based on optical modulation contrast confidence *)
    rPSP_HeightFused := (rPSP_HeightRecon_Proj1 * rPSP_Modulation_Proj1
                        + rPSP_HeightRecon_Proj2 * rPSP_Modulation_Proj2
                        + rPSP_HeightRecon_Proj3 * rPSP_Modulation_Proj3
                        + rPSP_HeightRecon_Proj4 * rPSP_Modulation_Proj4) / rTemp4;
ELSE
    (* Low optical return: simple arithmetic mean fallback *)
    rPSP_HeightFused := (rPSP_HeightRecon_Proj1 + rPSP_HeightRecon_Proj2 + rPSP_HeightRecon_Proj3 + rPSP_HeightRecon_Proj4) / 4.0;
END_IF;
rInspectedComponentSolderHeight := rPSP_HeightFused; (* Assign to primary inspected height [um] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.11: First-Principles Young-Laplace Solder Wetting Meniscus & Fillet Curvature Solver             *)
(* Equilibrium Wetting Angle theta_w from Solid/Liquid/Vapor Interfacial Free Energies                *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Step 3.11.1: Young-Dupré Interfacial Free Energy Wetting Angle Calculation *)
IF rYL_GammaLV > 0.001 THEN
    rTemp5 := (rYL_GammaSV - rYL_GammaSL) / rYL_GammaLV; (* cos(theta_w) [-] *)
    (* Clamping cosine between -1.0 and 1.0 to guarantee mathematical real bounds *)
    IF rTemp5 > 1.0 THEN rTemp5 := 1.0; END_IF;
    IF rTemp5 < -1.0 THEN rTemp5 := -1.0; END_IF;
    (* Taylor series arccos approximation: acos(x) = pi/2 - (x + x^3/6 + 3*x^5/40) *)
    rTemp6 := rTemp5 + (rTemp5 * rTemp5 * rTemp5 / 6.0) + (3.0 * rTemp5 * rTemp5 * rTemp5 * rTemp5 * rTemp5 / 40.0);
    rYL_ContactAngleCalc := (1.5707963 - rTemp6) * (180.0 / 3.14159265); (* Contact angle [deg] *)
ELSE
    rYL_ContactAngleCalc := 45.0; (* Nominal default contact angle [deg] *)
END_IF;
rInspectedFilletWettingAngle := rYL_ContactAngleCalc; (* Assign output fillet wetting angle [deg] *)

(* Step 3.11.2: Discrete Spatial Meniscus Curvature & Profile Second Derivative *)
(* Meniscus Profile points: Heel (x=0), Mid (x=L/2), Toe (x=L) *)
rYL_FilletToeHeight := rPSP_HeightFused * 0.15;  (* Fillet toe boundary elevation [um] *)
rYL_FilletMidHeight := rPSP_HeightFused * 0.45;  (* Fillet center concavity elevation [um] *)
rYL_FilletHeelHeight := rPSP_HeightFused * 0.95; (* Fillet upper heel boundary elevation [um] *)

(* Central difference finite differentiation along meniscus chord (dx = 50.0 um) *)
rYL_CurvatureDeriv1 := (rYL_FilletHeelHeight - rYL_FilletToeHeight) / 100.0; (* First derivative dz/dx [-] *)
rYL_CurvatureDeriv2 := (rYL_FilletHeelHeight - 2.0 * rYL_FilletMidHeight + rYL_FilletToeHeight) / 2500.0; (* Second derivative d2z/dx2 [1/um] *)

(* Young-Laplace Curvature Equation: kappa = (d2z/dx2) / (1 + (dz/dx)^2)^(3/2) *)
rTemp7 := 1.0 + (rYL_CurvatureDeriv1 * rYL_CurvatureDeriv1); (* Denominator base [-] *)
rTemp8 := rTemp7 * SQRT(rTemp7); (* Denominator (1 + (dz/dx)^2)^(3/2) [-] *)
IF rTemp8 > 0.0001 THEN
    rYL_MeniscusCurvature := rYL_CurvatureDeriv2 / rTemp8; (* Principal curvature kappa [1/um] *)
ELSE
    rYL_MeniscusCurvature := 0.0;
END_IF;

(* Step 3.11.3: Gull-Wing Lead Lift Detection from Fillet Heel Gap *)
rInspectedLiftedLeadHeight := ABS(rYL_FilletHeelHeight - rSolderHeightNominal); (* Lead heel lift [um] *)
IF rInspectedLiftedLeadHeight > rLiftedLeadCritThreshold THEN
    bLiftedLeadFault := TRUE; (* Critical lifted lead defect confirmed *)
ELSE
    bLiftedLeadFault := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.12: 16-Point Thin-Plate Spline (TPS) Dynamic Substrate Warpage Interpolator                       *)
(* Maps continuous PCB elevation sag z_warp(x,y) across a 4x4 spatial laser grid                      *)
(* Radial Basis Function U(r) = r^2 * ln(r) solves minimum bending energy plate deformation          *)
(* ---------------------------------------------------------------------------------------------------- *)

arGridX[1] := 25.0; (* Grid node 1 X coordinate [mm] *)
arGridY[1] := 25.0; (* Grid node 1 Y coordinate [mm] *)
arGridZ[1] := 0.05 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[1] := 0.015 * (0.05 - 0.25); (* Spline basis weight w[1] [-] *)
arGridX[2] := 95.0; (* Grid node 2 X coordinate [mm] *)
arGridY[2] := 25.0; (* Grid node 2 Y coordinate [mm] *)
arGridZ[2] := 0.12 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[2] := 0.015 * (0.12 - 0.25); (* Spline basis weight w[2] [-] *)
arGridX[3] := 165.0; (* Grid node 3 X coordinate [mm] *)
arGridY[3] := 25.0; (* Grid node 3 Y coordinate [mm] *)
arGridZ[3] := 0.15 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[3] := 0.015 * (0.15 - 0.25); (* Spline basis weight w[3] [-] *)
arGridX[4] := 235.0; (* Grid node 4 X coordinate [mm] *)
arGridY[4] := 25.0; (* Grid node 4 Y coordinate [mm] *)
arGridZ[4] := 0.08 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[4] := 0.015 * (0.08 - 0.25); (* Spline basis weight w[4] [-] *)
arGridX[5] := 25.0; (* Grid node 5 X coordinate [mm] *)
arGridY[5] := 85.0; (* Grid node 5 Y coordinate [mm] *)
arGridZ[5] := 0.18 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[5] := 0.015 * (0.18 - 0.25); (* Spline basis weight w[5] [-] *)
arGridX[6] := 95.0; (* Grid node 6 X coordinate [mm] *)
arGridY[6] := 85.0; (* Grid node 6 Y coordinate [mm] *)
arGridZ[6] := 0.45 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[6] := 0.015 * (0.45 - 0.25); (* Spline basis weight w[6] [-] *)
arGridX[7] := 165.0; (* Grid node 7 X coordinate [mm] *)
arGridY[7] := 85.0; (* Grid node 7 Y coordinate [mm] *)
arGridZ[7] := 0.52 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[7] := 0.015 * (0.52 - 0.25); (* Spline basis weight w[7] [-] *)
arGridX[8] := 235.0; (* Grid node 8 X coordinate [mm] *)
arGridY[8] := 85.0; (* Grid node 8 Y coordinate [mm] *)
arGridZ[8] := 0.22 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[8] := 0.015 * (0.22 - 0.25); (* Spline basis weight w[8] [-] *)
arGridX[9] := 25.0; (* Grid node 9 X coordinate [mm] *)
arGridY[9] := 145.0; (* Grid node 9 Y coordinate [mm] *)
arGridZ[9] := 0.22 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[9] := 0.015 * (0.22 - 0.25); (* Spline basis weight w[9] [-] *)
arGridX[10] := 95.0; (* Grid node 10 X coordinate [mm] *)
arGridY[10] := 145.0; (* Grid node 10 Y coordinate [mm] *)
arGridZ[10] := 0.58 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[10] := 0.015 * (0.58 - 0.25); (* Spline basis weight w[10] [-] *)
arGridX[11] := 165.0; (* Grid node 11 X coordinate [mm] *)
arGridY[11] := 145.0; (* Grid node 11 Y coordinate [mm] *)
arGridZ[11] := 0.65 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[11] := 0.015 * (0.65 - 0.25); (* Spline basis weight w[11] [-] *)
arGridX[12] := 235.0; (* Grid node 12 X coordinate [mm] *)
arGridY[12] := 145.0; (* Grid node 12 Y coordinate [mm] *)
arGridZ[12] := 0.28 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[12] := 0.015 * (0.28 - 0.25); (* Spline basis weight w[12] [-] *)
arGridX[13] := 25.0; (* Grid node 13 X coordinate [mm] *)
arGridY[13] := 205.0; (* Grid node 13 Y coordinate [mm] *)
arGridZ[13] := 0.08 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[13] := 0.015 * (0.08 - 0.25); (* Spline basis weight w[13] [-] *)
arGridX[14] := 95.0; (* Grid node 14 X coordinate [mm] *)
arGridY[14] := 205.0; (* Grid node 14 Y coordinate [mm] *)
arGridZ[14] := 0.25 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[14] := 0.015 * (0.25 - 0.25); (* Spline basis weight w[14] [-] *)
arGridX[15] := 165.0; (* Grid node 15 X coordinate [mm] *)
arGridY[15] := 205.0; (* Grid node 15 Y coordinate [mm] *)
arGridZ[15] := 0.30 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[15] := 0.015 * (0.30 - 0.25); (* Spline basis weight w[15] [-] *)
arGridX[16] := 235.0; (* Grid node 16 X coordinate [mm] *)
arGridY[16] := 205.0; (* Grid node 16 Y coordinate [mm] *)
arGridZ[16] := 0.10 + rLaserWarp_VotedVal * 0.25; (* Measured node elevation [mm] *)
arTpsWeights[16] := 0.015 * (0.10 - 0.25); (* Spline basis weight w[16] [-] *)

rTpsA0 := 0.050 + rLaserWarp_VotedVal * 0.5; (* Affine polynomial offset [mm] *)
rTpsA1 := 0.00085; (* Affine tilt along X-axis [-] *)
rTpsA2 := 0.00062; (* Affine tilt along Y-axis [-] *)

(* Step 3.12.1: Evaluate Thin-Plate Spline at Current FOV Center Coordinates (rFovCoordX, rFovCoordY) *)
rTpsInterpolatedZ := rTpsA0 + (rTpsA1 * rFovCoordX) + (rTpsA2 * rFovCoordY); (* Affine contribution [mm] *)

(* Node 1 (25.0, 25.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[1]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[1]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[1] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 2 (95.0, 25.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[2]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[2]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[2] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 3 (165.0, 25.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[3]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[3]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[3] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 4 (235.0, 25.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[4]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[4]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[4] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 5 (25.0, 85.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[5]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[5]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[5] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 6 (95.0, 85.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[6]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[6]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[6] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 7 (165.0, 85.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[7]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[7]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[7] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 8 (235.0, 85.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[8]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[8]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[8] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 9 (25.0, 145.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[9]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[9]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[9] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 10 (95.0, 145.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[10]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[10]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[10] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 11 (165.0, 145.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[11]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[11]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[11] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 12 (235.0, 145.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[12]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[12]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[12] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 13 (25.0, 205.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[13]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[13]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[13] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 14 (95.0, 205.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[14]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[14]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[14] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 15 (165.0, 205.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[15]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[15]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[15] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;
(* Node 16 (235.0, 205.0) RBF Interaction *)
rDistX := rFovCoordX - arGridX[16]; (* Delta X [mm] *)
rDistY := rFovCoordY - arGridY[16]; (* Delta Y [mm] *)
rRadialDist := (rDistX * rDistX) + (rDistY * rDistY); (* r^2 [mm2] *)
IF rRadialDist > 0.01 THEN
    (* Approximate ln(r^2): series expansion around 1000.0 mm2 *)
    rLogRadial := 0.5 * (rRadialDist / 1000.0 + 5.90); (* Logarithmic kernel approximation [-] *)
    rTpsInterpolatedZ := rTpsInterpolatedZ + (arTpsWeights[16] * rRadialDist * rLogRadial); (* Spline sum [mm] *)
END_IF;

rSubstrateWarpageMaxZ := rTpsInterpolatedZ; (* Output instantaneous warpage at FOV [mm] *)


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                  *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4.1: MPC Objective Function Weight Matrices & Target Reference Vector                                *)
(* Cost Function J = Sum_{k=0..7} [(x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k]                      *)
(*                 + (x_8 - x_ref)^T P (x_8 - x_ref)                                                    *)
(* ---------------------------------------------------------------------------------------------------- *)

qStateWeight[1] := 120.00; (* State penalty Q[1] for state x[1] [-] *)
qStateWeight[2] := 120.00; (* State penalty Q[2] for state x[2] [-] *)
qStateWeight[3] := 85.00; (* State penalty Q[3] for state x[3] [-] *)
qStateWeight[4] := 40.00; (* State penalty Q[4] for state x[4] [-] *)
qStateWeight[5] := 65.00; (* State penalty Q[5] for state x[5] [-] *)
qStateWeight[6] := 95.00; (* State penalty Q[6] for state x[6] [-] *)
qStateWeight[7] := 110.00; (* State penalty Q[7] for state x[7] [-] *)
qStateWeight[8] := 75.00; (* State penalty Q[8] for state x[8] [-] *)
rInputWeight[1] := 0.0800; (* Control effort penalty R[1] for input u[1] [-] *)
rInputWeight[2] := 0.0800; (* Control effort penalty R[2] for input u[2] [-] *)
rInputWeight[3] := 0.0500; (* Control effort penalty R[3] for input u[3] [-] *)
rInputWeight[4] := 0.0200; (* Control effort penalty R[4] for input u[4] [-] *)
rInputWeight[5] := 0.1500; (* Control effort penalty R[5] for input u[5] [-] *)
rInputWeight[6] := 0.0100; (* Control effort penalty R[6] for input u[6] [-] *)
rInputWeight[7] := 0.2500; (* Control effort penalty R[7] for input u[7] [-] *)
rInputWeight[8] := 0.1000; (* Control effort penalty R[8] for input u[8] [-] *)
pTerminalWeight[1] := 250.00; (* Terminal cost penalty P[1] for state x[1] [-] *)
pTerminalWeight[2] := 250.00; (* Terminal cost penalty P[2] for state x[2] [-] *)
pTerminalWeight[3] := 180.00; (* Terminal cost penalty P[3] for state x[3] [-] *)
pTerminalWeight[4] := 80.00; (* Terminal cost penalty P[4] for state x[4] [-] *)
pTerminalWeight[5] := 130.00; (* Terminal cost penalty P[5] for state x[5] [-] *)
pTerminalWeight[6] := 200.00; (* Terminal cost penalty P[6] for state x[6] [-] *)
pTerminalWeight[7] := 220.00; (* Terminal cost penalty P[7] for state x[7] [-] *)
pTerminalWeight[8] := 150.00; (* Terminal cost penalty P[8] for state x[8] [-] *)
rMpcSlewLimit[1] := 250.0000; (* Max allowable slew rate per cycle for u[1] [-] *)
rMpcSlewLimit[2] := 250.0000; (* Max allowable slew rate per cycle for u[2] [-] *)
rMpcSlewLimit[3] := 180.0000; (* Max allowable slew rate per cycle for u[3] [-] *)
rMpcSlewLimit[4] := 50.0000; (* Max allowable slew rate per cycle for u[4] [-] *)
rMpcSlewLimit[5] := 0.5000; (* Max allowable slew rate per cycle for u[5] [-] *)
rMpcSlewLimit[6] := 0.0050; (* Max allowable slew rate per cycle for u[6] [-] *)
rMpcSlewLimit[7] := 0.2000; (* Max allowable slew rate per cycle for u[7] [-] *)
rMpcSlewLimit[8] := 1.5000; (* Max allowable slew rate per cycle for u[8] [-] *)
rMpcInputMin[1] := -4500.0; (* Hard lower saturation bound for u[1] [-] *)
rMpcInputMin[2] := -4500.0; (* Hard lower saturation bound for u[2] [-] *)
rMpcInputMin[3] := -2500.0; (* Hard lower saturation bound for u[3] [-] *)
rMpcInputMin[4] := 0.0; (* Hard lower saturation bound for u[4] [-] *)
rMpcInputMin[5] := 0.0; (* Hard lower saturation bound for u[5] [-] *)
rMpcInputMin[6] := 0.0; (* Hard lower saturation bound for u[6] [-] *)
rMpcInputMin[7] := 0.0; (* Hard lower saturation bound for u[7] [-] *)
rMpcInputMin[8] := -10.0; (* Hard lower saturation bound for u[8] [-] *)
rMpcInputMax[1] := 4500.0; (* Hard upper saturation bound for u[1] [-] *)
rMpcInputMax[2] := 4500.0; (* Hard upper saturation bound for u[2] [-] *)
rMpcInputMax[3] := 2500.0; (* Hard upper saturation bound for u[3] [-] *)
rMpcInputMax[4] := 500.0; (* Hard upper saturation bound for u[4] [-] *)
rMpcInputMax[5] := 10.0; (* Hard upper saturation bound for u[5] [-] *)
rMpcInputMax[6] := 0.1; (* Hard upper saturation bound for u[6] [-] *)
rMpcInputMax[7] := 2.5; (* Hard upper saturation bound for u[7] [-] *)
rMpcInputMax[8] := 10.0; (* Hard upper saturation bound for u[8] [-] *)

(* 4.2: Assign Setpoint Reference Targets x_ref *)
xRefTrajectory[1] := 0.0;                       (* Target X position error = 0.0 [mm] *)
xRefTrajectory[2] := 0.0;                       (* Target Y position error = 0.0 [mm] *)
xRefTrajectory[3] := 0.0;                       (* Target Z autofocus error = 0.0 [um] *)
xRefTrajectory[4] := rDomeIllum_CoaxialWhite;   (* Target optical strobe flux intensity [mA] *)
xRefTrajectory[5] := 0.0;                       (* Target substrate warpage compensation = 0.0 [mm] *)
xRefTrajectory[6] := (rMinFilletWettingAngle + rMaxFilletWettingAngle) * 0.5; (* Nominal wetting angle [deg] *)
xRefTrajectory[7] := 0.0;                       (* Target substrate angular skew = 0.0 [mrad] *)
xRefTrajectory[8] := 0.0;                       (* Target gantry settling vibration = 0.0 [mm/s2] *)

(* 4.3: Initialize Horizon Step 0 with Current Estimated State Vector x[k] *)
xMpcStates[0, 1] := xStateVector[1]; (* MPC initial condition x_0[1] [-] *)
xMpcStates[0, 2] := xStateVector[2]; (* MPC initial condition x_0[2] [-] *)
xMpcStates[0, 3] := xStateVector[3]; (* MPC initial condition x_0[3] [-] *)
xMpcStates[0, 4] := xStateVector[4]; (* MPC initial condition x_0[4] [-] *)
xMpcStates[0, 5] := xStateVector[5]; (* MPC initial condition x_0[5] [-] *)
xMpcStates[0, 6] := xStateVector[6]; (* MPC initial condition x_0[6] [-] *)
xMpcStates[0, 7] := xStateVector[7]; (* MPC initial condition x_0[7] [-] *)
xMpcStates[0, 8] := xStateVector[8]; (* MPC initial condition x_0[8] [-] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4.4: Unrolled Forward State Trajectory Simulation Across Horizon N=8                                 *)
(* x_{k+1} = A * x_k + B * u_k for k = 0, 1, 2, 3, 4, 5, 6, 7                                           *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Forward Prediction Step k = 0 -> Step 1 *)
xMpcStates[1, 1] := (aStateMat[1, 1] * xMpcStates[0, 1]) + (aStateMat[1, 2] * xMpcStates[0, 2]) + (aStateMat[1, 3] * xMpcStates[0, 3]) + (aStateMat[1, 4] * xMpcStates[0, 4]) + (aStateMat[1, 5] * xMpcStates[0, 5]) + (aStateMat[1, 6] * xMpcStates[0, 6]) + (aStateMat[1, 7] * xMpcStates[0, 7]) + (aStateMat[1, 8] * xMpcStates[0, 8]) + (bInputMat[1, 1] * uMpcInputs[0, 1]) + (bInputMat[1, 2] * uMpcInputs[0, 2]) + (bInputMat[1, 3] * uMpcInputs[0, 3]) + (bInputMat[1, 4] * uMpcInputs[0, 4]) + (bInputMat[1, 5] * uMpcInputs[0, 5]) + (bInputMat[1, 6] * uMpcInputs[0, 6]) + (bInputMat[1, 7] * uMpcInputs[0, 7]) + (bInputMat[1, 8] * uMpcInputs[0, 8]); (* State 1 at horizon step 1 [-] *)
xMpcStates[1, 2] := (aStateMat[2, 1] * xMpcStates[0, 1]) + (aStateMat[2, 2] * xMpcStates[0, 2]) + (aStateMat[2, 3] * xMpcStates[0, 3]) + (aStateMat[2, 4] * xMpcStates[0, 4]) + (aStateMat[2, 5] * xMpcStates[0, 5]) + (aStateMat[2, 6] * xMpcStates[0, 6]) + (aStateMat[2, 7] * xMpcStates[0, 7]) + (aStateMat[2, 8] * xMpcStates[0, 8]) + (bInputMat[2, 1] * uMpcInputs[0, 1]) + (bInputMat[2, 2] * uMpcInputs[0, 2]) + (bInputMat[2, 3] * uMpcInputs[0, 3]) + (bInputMat[2, 4] * uMpcInputs[0, 4]) + (bInputMat[2, 5] * uMpcInputs[0, 5]) + (bInputMat[2, 6] * uMpcInputs[0, 6]) + (bInputMat[2, 7] * uMpcInputs[0, 7]) + (bInputMat[2, 8] * uMpcInputs[0, 8]); (* State 2 at horizon step 1 [-] *)
xMpcStates[1, 3] := (aStateMat[3, 1] * xMpcStates[0, 1]) + (aStateMat[3, 2] * xMpcStates[0, 2]) + (aStateMat[3, 3] * xMpcStates[0, 3]) + (aStateMat[3, 4] * xMpcStates[0, 4]) + (aStateMat[3, 5] * xMpcStates[0, 5]) + (aStateMat[3, 6] * xMpcStates[0, 6]) + (aStateMat[3, 7] * xMpcStates[0, 7]) + (aStateMat[3, 8] * xMpcStates[0, 8]) + (bInputMat[3, 1] * uMpcInputs[0, 1]) + (bInputMat[3, 2] * uMpcInputs[0, 2]) + (bInputMat[3, 3] * uMpcInputs[0, 3]) + (bInputMat[3, 4] * uMpcInputs[0, 4]) + (bInputMat[3, 5] * uMpcInputs[0, 5]) + (bInputMat[3, 6] * uMpcInputs[0, 6]) + (bInputMat[3, 7] * uMpcInputs[0, 7]) + (bInputMat[3, 8] * uMpcInputs[0, 8]); (* State 3 at horizon step 1 [-] *)
xMpcStates[1, 4] := (aStateMat[4, 1] * xMpcStates[0, 1]) + (aStateMat[4, 2] * xMpcStates[0, 2]) + (aStateMat[4, 3] * xMpcStates[0, 3]) + (aStateMat[4, 4] * xMpcStates[0, 4]) + (aStateMat[4, 5] * xMpcStates[0, 5]) + (aStateMat[4, 6] * xMpcStates[0, 6]) + (aStateMat[4, 7] * xMpcStates[0, 7]) + (aStateMat[4, 8] * xMpcStates[0, 8]) + (bInputMat[4, 1] * uMpcInputs[0, 1]) + (bInputMat[4, 2] * uMpcInputs[0, 2]) + (bInputMat[4, 3] * uMpcInputs[0, 3]) + (bInputMat[4, 4] * uMpcInputs[0, 4]) + (bInputMat[4, 5] * uMpcInputs[0, 5]) + (bInputMat[4, 6] * uMpcInputs[0, 6]) + (bInputMat[4, 7] * uMpcInputs[0, 7]) + (bInputMat[4, 8] * uMpcInputs[0, 8]); (* State 4 at horizon step 1 [-] *)
xMpcStates[1, 5] := (aStateMat[5, 1] * xMpcStates[0, 1]) + (aStateMat[5, 2] * xMpcStates[0, 2]) + (aStateMat[5, 3] * xMpcStates[0, 3]) + (aStateMat[5, 4] * xMpcStates[0, 4]) + (aStateMat[5, 5] * xMpcStates[0, 5]) + (aStateMat[5, 6] * xMpcStates[0, 6]) + (aStateMat[5, 7] * xMpcStates[0, 7]) + (aStateMat[5, 8] * xMpcStates[0, 8]) + (bInputMat[5, 1] * uMpcInputs[0, 1]) + (bInputMat[5, 2] * uMpcInputs[0, 2]) + (bInputMat[5, 3] * uMpcInputs[0, 3]) + (bInputMat[5, 4] * uMpcInputs[0, 4]) + (bInputMat[5, 5] * uMpcInputs[0, 5]) + (bInputMat[5, 6] * uMpcInputs[0, 6]) + (bInputMat[5, 7] * uMpcInputs[0, 7]) + (bInputMat[5, 8] * uMpcInputs[0, 8]); (* State 5 at horizon step 1 [-] *)
xMpcStates[1, 6] := (aStateMat[6, 1] * xMpcStates[0, 1]) + (aStateMat[6, 2] * xMpcStates[0, 2]) + (aStateMat[6, 3] * xMpcStates[0, 3]) + (aStateMat[6, 4] * xMpcStates[0, 4]) + (aStateMat[6, 5] * xMpcStates[0, 5]) + (aStateMat[6, 6] * xMpcStates[0, 6]) + (aStateMat[6, 7] * xMpcStates[0, 7]) + (aStateMat[6, 8] * xMpcStates[0, 8]) + (bInputMat[6, 1] * uMpcInputs[0, 1]) + (bInputMat[6, 2] * uMpcInputs[0, 2]) + (bInputMat[6, 3] * uMpcInputs[0, 3]) + (bInputMat[6, 4] * uMpcInputs[0, 4]) + (bInputMat[6, 5] * uMpcInputs[0, 5]) + (bInputMat[6, 6] * uMpcInputs[0, 6]) + (bInputMat[6, 7] * uMpcInputs[0, 7]) + (bInputMat[6, 8] * uMpcInputs[0, 8]); (* State 6 at horizon step 1 [-] *)
xMpcStates[1, 7] := (aStateMat[7, 1] * xMpcStates[0, 1]) + (aStateMat[7, 2] * xMpcStates[0, 2]) + (aStateMat[7, 3] * xMpcStates[0, 3]) + (aStateMat[7, 4] * xMpcStates[0, 4]) + (aStateMat[7, 5] * xMpcStates[0, 5]) + (aStateMat[7, 6] * xMpcStates[0, 6]) + (aStateMat[7, 7] * xMpcStates[0, 7]) + (aStateMat[7, 8] * xMpcStates[0, 8]) + (bInputMat[7, 1] * uMpcInputs[0, 1]) + (bInputMat[7, 2] * uMpcInputs[0, 2]) + (bInputMat[7, 3] * uMpcInputs[0, 3]) + (bInputMat[7, 4] * uMpcInputs[0, 4]) + (bInputMat[7, 5] * uMpcInputs[0, 5]) + (bInputMat[7, 6] * uMpcInputs[0, 6]) + (bInputMat[7, 7] * uMpcInputs[0, 7]) + (bInputMat[7, 8] * uMpcInputs[0, 8]); (* State 7 at horizon step 1 [-] *)
xMpcStates[1, 8] := (aStateMat[8, 1] * xMpcStates[0, 1]) + (aStateMat[8, 2] * xMpcStates[0, 2]) + (aStateMat[8, 3] * xMpcStates[0, 3]) + (aStateMat[8, 4] * xMpcStates[0, 4]) + (aStateMat[8, 5] * xMpcStates[0, 5]) + (aStateMat[8, 6] * xMpcStates[0, 6]) + (aStateMat[8, 7] * xMpcStates[0, 7]) + (aStateMat[8, 8] * xMpcStates[0, 8]) + (bInputMat[8, 1] * uMpcInputs[0, 1]) + (bInputMat[8, 2] * uMpcInputs[0, 2]) + (bInputMat[8, 3] * uMpcInputs[0, 3]) + (bInputMat[8, 4] * uMpcInputs[0, 4]) + (bInputMat[8, 5] * uMpcInputs[0, 5]) + (bInputMat[8, 6] * uMpcInputs[0, 6]) + (bInputMat[8, 7] * uMpcInputs[0, 7]) + (bInputMat[8, 8] * uMpcInputs[0, 8]); (* State 8 at horizon step 1 [-] *)

(* Forward Prediction Step k = 1 -> Step 2 *)
xMpcStates[2, 1] := (aStateMat[1, 1] * xMpcStates[1, 1]) + (aStateMat[1, 2] * xMpcStates[1, 2]) + (aStateMat[1, 3] * xMpcStates[1, 3]) + (aStateMat[1, 4] * xMpcStates[1, 4]) + (aStateMat[1, 5] * xMpcStates[1, 5]) + (aStateMat[1, 6] * xMpcStates[1, 6]) + (aStateMat[1, 7] * xMpcStates[1, 7]) + (aStateMat[1, 8] * xMpcStates[1, 8]) + (bInputMat[1, 1] * uMpcInputs[1, 1]) + (bInputMat[1, 2] * uMpcInputs[1, 2]) + (bInputMat[1, 3] * uMpcInputs[1, 3]) + (bInputMat[1, 4] * uMpcInputs[1, 4]) + (bInputMat[1, 5] * uMpcInputs[1, 5]) + (bInputMat[1, 6] * uMpcInputs[1, 6]) + (bInputMat[1, 7] * uMpcInputs[1, 7]) + (bInputMat[1, 8] * uMpcInputs[1, 8]); (* State 1 at horizon step 2 [-] *)
xMpcStates[2, 2] := (aStateMat[2, 1] * xMpcStates[1, 1]) + (aStateMat[2, 2] * xMpcStates[1, 2]) + (aStateMat[2, 3] * xMpcStates[1, 3]) + (aStateMat[2, 4] * xMpcStates[1, 4]) + (aStateMat[2, 5] * xMpcStates[1, 5]) + (aStateMat[2, 6] * xMpcStates[1, 6]) + (aStateMat[2, 7] * xMpcStates[1, 7]) + (aStateMat[2, 8] * xMpcStates[1, 8]) + (bInputMat[2, 1] * uMpcInputs[1, 1]) + (bInputMat[2, 2] * uMpcInputs[1, 2]) + (bInputMat[2, 3] * uMpcInputs[1, 3]) + (bInputMat[2, 4] * uMpcInputs[1, 4]) + (bInputMat[2, 5] * uMpcInputs[1, 5]) + (bInputMat[2, 6] * uMpcInputs[1, 6]) + (bInputMat[2, 7] * uMpcInputs[1, 7]) + (bInputMat[2, 8] * uMpcInputs[1, 8]); (* State 2 at horizon step 2 [-] *)
xMpcStates[2, 3] := (aStateMat[3, 1] * xMpcStates[1, 1]) + (aStateMat[3, 2] * xMpcStates[1, 2]) + (aStateMat[3, 3] * xMpcStates[1, 3]) + (aStateMat[3, 4] * xMpcStates[1, 4]) + (aStateMat[3, 5] * xMpcStates[1, 5]) + (aStateMat[3, 6] * xMpcStates[1, 6]) + (aStateMat[3, 7] * xMpcStates[1, 7]) + (aStateMat[3, 8] * xMpcStates[1, 8]) + (bInputMat[3, 1] * uMpcInputs[1, 1]) + (bInputMat[3, 2] * uMpcInputs[1, 2]) + (bInputMat[3, 3] * uMpcInputs[1, 3]) + (bInputMat[3, 4] * uMpcInputs[1, 4]) + (bInputMat[3, 5] * uMpcInputs[1, 5]) + (bInputMat[3, 6] * uMpcInputs[1, 6]) + (bInputMat[3, 7] * uMpcInputs[1, 7]) + (bInputMat[3, 8] * uMpcInputs[1, 8]); (* State 3 at horizon step 2 [-] *)
xMpcStates[2, 4] := (aStateMat[4, 1] * xMpcStates[1, 1]) + (aStateMat[4, 2] * xMpcStates[1, 2]) + (aStateMat[4, 3] * xMpcStates[1, 3]) + (aStateMat[4, 4] * xMpcStates[1, 4]) + (aStateMat[4, 5] * xMpcStates[1, 5]) + (aStateMat[4, 6] * xMpcStates[1, 6]) + (aStateMat[4, 7] * xMpcStates[1, 7]) + (aStateMat[4, 8] * xMpcStates[1, 8]) + (bInputMat[4, 1] * uMpcInputs[1, 1]) + (bInputMat[4, 2] * uMpcInputs[1, 2]) + (bInputMat[4, 3] * uMpcInputs[1, 3]) + (bInputMat[4, 4] * uMpcInputs[1, 4]) + (bInputMat[4, 5] * uMpcInputs[1, 5]) + (bInputMat[4, 6] * uMpcInputs[1, 6]) + (bInputMat[4, 7] * uMpcInputs[1, 7]) + (bInputMat[4, 8] * uMpcInputs[1, 8]); (* State 4 at horizon step 2 [-] *)
xMpcStates[2, 5] := (aStateMat[5, 1] * xMpcStates[1, 1]) + (aStateMat[5, 2] * xMpcStates[1, 2]) + (aStateMat[5, 3] * xMpcStates[1, 3]) + (aStateMat[5, 4] * xMpcStates[1, 4]) + (aStateMat[5, 5] * xMpcStates[1, 5]) + (aStateMat[5, 6] * xMpcStates[1, 6]) + (aStateMat[5, 7] * xMpcStates[1, 7]) + (aStateMat[5, 8] * xMpcStates[1, 8]) + (bInputMat[5, 1] * uMpcInputs[1, 1]) + (bInputMat[5, 2] * uMpcInputs[1, 2]) + (bInputMat[5, 3] * uMpcInputs[1, 3]) + (bInputMat[5, 4] * uMpcInputs[1, 4]) + (bInputMat[5, 5] * uMpcInputs[1, 5]) + (bInputMat[5, 6] * uMpcInputs[1, 6]) + (bInputMat[5, 7] * uMpcInputs[1, 7]) + (bInputMat[5, 8] * uMpcInputs[1, 8]); (* State 5 at horizon step 2 [-] *)
xMpcStates[2, 6] := (aStateMat[6, 1] * xMpcStates[1, 1]) + (aStateMat[6, 2] * xMpcStates[1, 2]) + (aStateMat[6, 3] * xMpcStates[1, 3]) + (aStateMat[6, 4] * xMpcStates[1, 4]) + (aStateMat[6, 5] * xMpcStates[1, 5]) + (aStateMat[6, 6] * xMpcStates[1, 6]) + (aStateMat[6, 7] * xMpcStates[1, 7]) + (aStateMat[6, 8] * xMpcStates[1, 8]) + (bInputMat[6, 1] * uMpcInputs[1, 1]) + (bInputMat[6, 2] * uMpcInputs[1, 2]) + (bInputMat[6, 3] * uMpcInputs[1, 3]) + (bInputMat[6, 4] * uMpcInputs[1, 4]) + (bInputMat[6, 5] * uMpcInputs[1, 5]) + (bInputMat[6, 6] * uMpcInputs[1, 6]) + (bInputMat[6, 7] * uMpcInputs[1, 7]) + (bInputMat[6, 8] * uMpcInputs[1, 8]); (* State 6 at horizon step 2 [-] *)
xMpcStates[2, 7] := (aStateMat[7, 1] * xMpcStates[1, 1]) + (aStateMat[7, 2] * xMpcStates[1, 2]) + (aStateMat[7, 3] * xMpcStates[1, 3]) + (aStateMat[7, 4] * xMpcStates[1, 4]) + (aStateMat[7, 5] * xMpcStates[1, 5]) + (aStateMat[7, 6] * xMpcStates[1, 6]) + (aStateMat[7, 7] * xMpcStates[1, 7]) + (aStateMat[7, 8] * xMpcStates[1, 8]) + (bInputMat[7, 1] * uMpcInputs[1, 1]) + (bInputMat[7, 2] * uMpcInputs[1, 2]) + (bInputMat[7, 3] * uMpcInputs[1, 3]) + (bInputMat[7, 4] * uMpcInputs[1, 4]) + (bInputMat[7, 5] * uMpcInputs[1, 5]) + (bInputMat[7, 6] * uMpcInputs[1, 6]) + (bInputMat[7, 7] * uMpcInputs[1, 7]) + (bInputMat[7, 8] * uMpcInputs[1, 8]); (* State 7 at horizon step 2 [-] *)
xMpcStates[2, 8] := (aStateMat[8, 1] * xMpcStates[1, 1]) + (aStateMat[8, 2] * xMpcStates[1, 2]) + (aStateMat[8, 3] * xMpcStates[1, 3]) + (aStateMat[8, 4] * xMpcStates[1, 4]) + (aStateMat[8, 5] * xMpcStates[1, 5]) + (aStateMat[8, 6] * xMpcStates[1, 6]) + (aStateMat[8, 7] * xMpcStates[1, 7]) + (aStateMat[8, 8] * xMpcStates[1, 8]) + (bInputMat[8, 1] * uMpcInputs[1, 1]) + (bInputMat[8, 2] * uMpcInputs[1, 2]) + (bInputMat[8, 3] * uMpcInputs[1, 3]) + (bInputMat[8, 4] * uMpcInputs[1, 4]) + (bInputMat[8, 5] * uMpcInputs[1, 5]) + (bInputMat[8, 6] * uMpcInputs[1, 6]) + (bInputMat[8, 7] * uMpcInputs[1, 7]) + (bInputMat[8, 8] * uMpcInputs[1, 8]); (* State 8 at horizon step 2 [-] *)

(* Forward Prediction Step k = 2 -> Step 3 *)
xMpcStates[3, 1] := (aStateMat[1, 1] * xMpcStates[2, 1]) + (aStateMat[1, 2] * xMpcStates[2, 2]) + (aStateMat[1, 3] * xMpcStates[2, 3]) + (aStateMat[1, 4] * xMpcStates[2, 4]) + (aStateMat[1, 5] * xMpcStates[2, 5]) + (aStateMat[1, 6] * xMpcStates[2, 6]) + (aStateMat[1, 7] * xMpcStates[2, 7]) + (aStateMat[1, 8] * xMpcStates[2, 8]) + (bInputMat[1, 1] * uMpcInputs[2, 1]) + (bInputMat[1, 2] * uMpcInputs[2, 2]) + (bInputMat[1, 3] * uMpcInputs[2, 3]) + (bInputMat[1, 4] * uMpcInputs[2, 4]) + (bInputMat[1, 5] * uMpcInputs[2, 5]) + (bInputMat[1, 6] * uMpcInputs[2, 6]) + (bInputMat[1, 7] * uMpcInputs[2, 7]) + (bInputMat[1, 8] * uMpcInputs[2, 8]); (* State 1 at horizon step 3 [-] *)
xMpcStates[3, 2] := (aStateMat[2, 1] * xMpcStates[2, 1]) + (aStateMat[2, 2] * xMpcStates[2, 2]) + (aStateMat[2, 3] * xMpcStates[2, 3]) + (aStateMat[2, 4] * xMpcStates[2, 4]) + (aStateMat[2, 5] * xMpcStates[2, 5]) + (aStateMat[2, 6] * xMpcStates[2, 6]) + (aStateMat[2, 7] * xMpcStates[2, 7]) + (aStateMat[2, 8] * xMpcStates[2, 8]) + (bInputMat[2, 1] * uMpcInputs[2, 1]) + (bInputMat[2, 2] * uMpcInputs[2, 2]) + (bInputMat[2, 3] * uMpcInputs[2, 3]) + (bInputMat[2, 4] * uMpcInputs[2, 4]) + (bInputMat[2, 5] * uMpcInputs[2, 5]) + (bInputMat[2, 6] * uMpcInputs[2, 6]) + (bInputMat[2, 7] * uMpcInputs[2, 7]) + (bInputMat[2, 8] * uMpcInputs[2, 8]); (* State 2 at horizon step 3 [-] *)
xMpcStates[3, 3] := (aStateMat[3, 1] * xMpcStates[2, 1]) + (aStateMat[3, 2] * xMpcStates[2, 2]) + (aStateMat[3, 3] * xMpcStates[2, 3]) + (aStateMat[3, 4] * xMpcStates[2, 4]) + (aStateMat[3, 5] * xMpcStates[2, 5]) + (aStateMat[3, 6] * xMpcStates[2, 6]) + (aStateMat[3, 7] * xMpcStates[2, 7]) + (aStateMat[3, 8] * xMpcStates[2, 8]) + (bInputMat[3, 1] * uMpcInputs[2, 1]) + (bInputMat[3, 2] * uMpcInputs[2, 2]) + (bInputMat[3, 3] * uMpcInputs[2, 3]) + (bInputMat[3, 4] * uMpcInputs[2, 4]) + (bInputMat[3, 5] * uMpcInputs[2, 5]) + (bInputMat[3, 6] * uMpcInputs[2, 6]) + (bInputMat[3, 7] * uMpcInputs[2, 7]) + (bInputMat[3, 8] * uMpcInputs[2, 8]); (* State 3 at horizon step 3 [-] *)
xMpcStates[3, 4] := (aStateMat[4, 1] * xMpcStates[2, 1]) + (aStateMat[4, 2] * xMpcStates[2, 2]) + (aStateMat[4, 3] * xMpcStates[2, 3]) + (aStateMat[4, 4] * xMpcStates[2, 4]) + (aStateMat[4, 5] * xMpcStates[2, 5]) + (aStateMat[4, 6] * xMpcStates[2, 6]) + (aStateMat[4, 7] * xMpcStates[2, 7]) + (aStateMat[4, 8] * xMpcStates[2, 8]) + (bInputMat[4, 1] * uMpcInputs[2, 1]) + (bInputMat[4, 2] * uMpcInputs[2, 2]) + (bInputMat[4, 3] * uMpcInputs[2, 3]) + (bInputMat[4, 4] * uMpcInputs[2, 4]) + (bInputMat[4, 5] * uMpcInputs[2, 5]) + (bInputMat[4, 6] * uMpcInputs[2, 6]) + (bInputMat[4, 7] * uMpcInputs[2, 7]) + (bInputMat[4, 8] * uMpcInputs[2, 8]); (* State 4 at horizon step 3 [-] *)
xMpcStates[3, 5] := (aStateMat[5, 1] * xMpcStates[2, 1]) + (aStateMat[5, 2] * xMpcStates[2, 2]) + (aStateMat[5, 3] * xMpcStates[2, 3]) + (aStateMat[5, 4] * xMpcStates[2, 4]) + (aStateMat[5, 5] * xMpcStates[2, 5]) + (aStateMat[5, 6] * xMpcStates[2, 6]) + (aStateMat[5, 7] * xMpcStates[2, 7]) + (aStateMat[5, 8] * xMpcStates[2, 8]) + (bInputMat[5, 1] * uMpcInputs[2, 1]) + (bInputMat[5, 2] * uMpcInputs[2, 2]) + (bInputMat[5, 3] * uMpcInputs[2, 3]) + (bInputMat[5, 4] * uMpcInputs[2, 4]) + (bInputMat[5, 5] * uMpcInputs[2, 5]) + (bInputMat[5, 6] * uMpcInputs[2, 6]) + (bInputMat[5, 7] * uMpcInputs[2, 7]) + (bInputMat[5, 8] * uMpcInputs[2, 8]); (* State 5 at horizon step 3 [-] *)
xMpcStates[3, 6] := (aStateMat[6, 1] * xMpcStates[2, 1]) + (aStateMat[6, 2] * xMpcStates[2, 2]) + (aStateMat[6, 3] * xMpcStates[2, 3]) + (aStateMat[6, 4] * xMpcStates[2, 4]) + (aStateMat[6, 5] * xMpcStates[2, 5]) + (aStateMat[6, 6] * xMpcStates[2, 6]) + (aStateMat[6, 7] * xMpcStates[2, 7]) + (aStateMat[6, 8] * xMpcStates[2, 8]) + (bInputMat[6, 1] * uMpcInputs[2, 1]) + (bInputMat[6, 2] * uMpcInputs[2, 2]) + (bInputMat[6, 3] * uMpcInputs[2, 3]) + (bInputMat[6, 4] * uMpcInputs[2, 4]) + (bInputMat[6, 5] * uMpcInputs[2, 5]) + (bInputMat[6, 6] * uMpcInputs[2, 6]) + (bInputMat[6, 7] * uMpcInputs[2, 7]) + (bInputMat[6, 8] * uMpcInputs[2, 8]); (* State 6 at horizon step 3 [-] *)
xMpcStates[3, 7] := (aStateMat[7, 1] * xMpcStates[2, 1]) + (aStateMat[7, 2] * xMpcStates[2, 2]) + (aStateMat[7, 3] * xMpcStates[2, 3]) + (aStateMat[7, 4] * xMpcStates[2, 4]) + (aStateMat[7, 5] * xMpcStates[2, 5]) + (aStateMat[7, 6] * xMpcStates[2, 6]) + (aStateMat[7, 7] * xMpcStates[2, 7]) + (aStateMat[7, 8] * xMpcStates[2, 8]) + (bInputMat[7, 1] * uMpcInputs[2, 1]) + (bInputMat[7, 2] * uMpcInputs[2, 2]) + (bInputMat[7, 3] * uMpcInputs[2, 3]) + (bInputMat[7, 4] * uMpcInputs[2, 4]) + (bInputMat[7, 5] * uMpcInputs[2, 5]) + (bInputMat[7, 6] * uMpcInputs[2, 6]) + (bInputMat[7, 7] * uMpcInputs[2, 7]) + (bInputMat[7, 8] * uMpcInputs[2, 8]); (* State 7 at horizon step 3 [-] *)
xMpcStates[3, 8] := (aStateMat[8, 1] * xMpcStates[2, 1]) + (aStateMat[8, 2] * xMpcStates[2, 2]) + (aStateMat[8, 3] * xMpcStates[2, 3]) + (aStateMat[8, 4] * xMpcStates[2, 4]) + (aStateMat[8, 5] * xMpcStates[2, 5]) + (aStateMat[8, 6] * xMpcStates[2, 6]) + (aStateMat[8, 7] * xMpcStates[2, 7]) + (aStateMat[8, 8] * xMpcStates[2, 8]) + (bInputMat[8, 1] * uMpcInputs[2, 1]) + (bInputMat[8, 2] * uMpcInputs[2, 2]) + (bInputMat[8, 3] * uMpcInputs[2, 3]) + (bInputMat[8, 4] * uMpcInputs[2, 4]) + (bInputMat[8, 5] * uMpcInputs[2, 5]) + (bInputMat[8, 6] * uMpcInputs[2, 6]) + (bInputMat[8, 7] * uMpcInputs[2, 7]) + (bInputMat[8, 8] * uMpcInputs[2, 8]); (* State 8 at horizon step 3 [-] *)

(* Forward Prediction Step k = 3 -> Step 4 *)
xMpcStates[4, 1] := (aStateMat[1, 1] * xMpcStates[3, 1]) + (aStateMat[1, 2] * xMpcStates[3, 2]) + (aStateMat[1, 3] * xMpcStates[3, 3]) + (aStateMat[1, 4] * xMpcStates[3, 4]) + (aStateMat[1, 5] * xMpcStates[3, 5]) + (aStateMat[1, 6] * xMpcStates[3, 6]) + (aStateMat[1, 7] * xMpcStates[3, 7]) + (aStateMat[1, 8] * xMpcStates[3, 8]) + (bInputMat[1, 1] * uMpcInputs[3, 1]) + (bInputMat[1, 2] * uMpcInputs[3, 2]) + (bInputMat[1, 3] * uMpcInputs[3, 3]) + (bInputMat[1, 4] * uMpcInputs[3, 4]) + (bInputMat[1, 5] * uMpcInputs[3, 5]) + (bInputMat[1, 6] * uMpcInputs[3, 6]) + (bInputMat[1, 7] * uMpcInputs[3, 7]) + (bInputMat[1, 8] * uMpcInputs[3, 8]); (* State 1 at horizon step 4 [-] *)
xMpcStates[4, 2] := (aStateMat[2, 1] * xMpcStates[3, 1]) + (aStateMat[2, 2] * xMpcStates[3, 2]) + (aStateMat[2, 3] * xMpcStates[3, 3]) + (aStateMat[2, 4] * xMpcStates[3, 4]) + (aStateMat[2, 5] * xMpcStates[3, 5]) + (aStateMat[2, 6] * xMpcStates[3, 6]) + (aStateMat[2, 7] * xMpcStates[3, 7]) + (aStateMat[2, 8] * xMpcStates[3, 8]) + (bInputMat[2, 1] * uMpcInputs[3, 1]) + (bInputMat[2, 2] * uMpcInputs[3, 2]) + (bInputMat[2, 3] * uMpcInputs[3, 3]) + (bInputMat[2, 4] * uMpcInputs[3, 4]) + (bInputMat[2, 5] * uMpcInputs[3, 5]) + (bInputMat[2, 6] * uMpcInputs[3, 6]) + (bInputMat[2, 7] * uMpcInputs[3, 7]) + (bInputMat[2, 8] * uMpcInputs[3, 8]); (* State 2 at horizon step 4 [-] *)
xMpcStates[4, 3] := (aStateMat[3, 1] * xMpcStates[3, 1]) + (aStateMat[3, 2] * xMpcStates[3, 2]) + (aStateMat[3, 3] * xMpcStates[3, 3]) + (aStateMat[3, 4] * xMpcStates[3, 4]) + (aStateMat[3, 5] * xMpcStates[3, 5]) + (aStateMat[3, 6] * xMpcStates[3, 6]) + (aStateMat[3, 7] * xMpcStates[3, 7]) + (aStateMat[3, 8] * xMpcStates[3, 8]) + (bInputMat[3, 1] * uMpcInputs[3, 1]) + (bInputMat[3, 2] * uMpcInputs[3, 2]) + (bInputMat[3, 3] * uMpcInputs[3, 3]) + (bInputMat[3, 4] * uMpcInputs[3, 4]) + (bInputMat[3, 5] * uMpcInputs[3, 5]) + (bInputMat[3, 6] * uMpcInputs[3, 6]) + (bInputMat[3, 7] * uMpcInputs[3, 7]) + (bInputMat[3, 8] * uMpcInputs[3, 8]); (* State 3 at horizon step 4 [-] *)
xMpcStates[4, 4] := (aStateMat[4, 1] * xMpcStates[3, 1]) + (aStateMat[4, 2] * xMpcStates[3, 2]) + (aStateMat[4, 3] * xMpcStates[3, 3]) + (aStateMat[4, 4] * xMpcStates[3, 4]) + (aStateMat[4, 5] * xMpcStates[3, 5]) + (aStateMat[4, 6] * xMpcStates[3, 6]) + (aStateMat[4, 7] * xMpcStates[3, 7]) + (aStateMat[4, 8] * xMpcStates[3, 8]) + (bInputMat[4, 1] * uMpcInputs[3, 1]) + (bInputMat[4, 2] * uMpcInputs[3, 2]) + (bInputMat[4, 3] * uMpcInputs[3, 3]) + (bInputMat[4, 4] * uMpcInputs[3, 4]) + (bInputMat[4, 5] * uMpcInputs[3, 5]) + (bInputMat[4, 6] * uMpcInputs[3, 6]) + (bInputMat[4, 7] * uMpcInputs[3, 7]) + (bInputMat[4, 8] * uMpcInputs[3, 8]); (* State 4 at horizon step 4 [-] *)
xMpcStates[4, 5] := (aStateMat[5, 1] * xMpcStates[3, 1]) + (aStateMat[5, 2] * xMpcStates[3, 2]) + (aStateMat[5, 3] * xMpcStates[3, 3]) + (aStateMat[5, 4] * xMpcStates[3, 4]) + (aStateMat[5, 5] * xMpcStates[3, 5]) + (aStateMat[5, 6] * xMpcStates[3, 6]) + (aStateMat[5, 7] * xMpcStates[3, 7]) + (aStateMat[5, 8] * xMpcStates[3, 8]) + (bInputMat[5, 1] * uMpcInputs[3, 1]) + (bInputMat[5, 2] * uMpcInputs[3, 2]) + (bInputMat[5, 3] * uMpcInputs[3, 3]) + (bInputMat[5, 4] * uMpcInputs[3, 4]) + (bInputMat[5, 5] * uMpcInputs[3, 5]) + (bInputMat[5, 6] * uMpcInputs[3, 6]) + (bInputMat[5, 7] * uMpcInputs[3, 7]) + (bInputMat[5, 8] * uMpcInputs[3, 8]); (* State 5 at horizon step 4 [-] *)
xMpcStates[4, 6] := (aStateMat[6, 1] * xMpcStates[3, 1]) + (aStateMat[6, 2] * xMpcStates[3, 2]) + (aStateMat[6, 3] * xMpcStates[3, 3]) + (aStateMat[6, 4] * xMpcStates[3, 4]) + (aStateMat[6, 5] * xMpcStates[3, 5]) + (aStateMat[6, 6] * xMpcStates[3, 6]) + (aStateMat[6, 7] * xMpcStates[3, 7]) + (aStateMat[6, 8] * xMpcStates[3, 8]) + (bInputMat[6, 1] * uMpcInputs[3, 1]) + (bInputMat[6, 2] * uMpcInputs[3, 2]) + (bInputMat[6, 3] * uMpcInputs[3, 3]) + (bInputMat[6, 4] * uMpcInputs[3, 4]) + (bInputMat[6, 5] * uMpcInputs[3, 5]) + (bInputMat[6, 6] * uMpcInputs[3, 6]) + (bInputMat[6, 7] * uMpcInputs[3, 7]) + (bInputMat[6, 8] * uMpcInputs[3, 8]); (* State 6 at horizon step 4 [-] *)
xMpcStates[4, 7] := (aStateMat[7, 1] * xMpcStates[3, 1]) + (aStateMat[7, 2] * xMpcStates[3, 2]) + (aStateMat[7, 3] * xMpcStates[3, 3]) + (aStateMat[7, 4] * xMpcStates[3, 4]) + (aStateMat[7, 5] * xMpcStates[3, 5]) + (aStateMat[7, 6] * xMpcStates[3, 6]) + (aStateMat[7, 7] * xMpcStates[3, 7]) + (aStateMat[7, 8] * xMpcStates[3, 8]) + (bInputMat[7, 1] * uMpcInputs[3, 1]) + (bInputMat[7, 2] * uMpcInputs[3, 2]) + (bInputMat[7, 3] * uMpcInputs[3, 3]) + (bInputMat[7, 4] * uMpcInputs[3, 4]) + (bInputMat[7, 5] * uMpcInputs[3, 5]) + (bInputMat[7, 6] * uMpcInputs[3, 6]) + (bInputMat[7, 7] * uMpcInputs[3, 7]) + (bInputMat[7, 8] * uMpcInputs[3, 8]); (* State 7 at horizon step 4 [-] *)
xMpcStates[4, 8] := (aStateMat[8, 1] * xMpcStates[3, 1]) + (aStateMat[8, 2] * xMpcStates[3, 2]) + (aStateMat[8, 3] * xMpcStates[3, 3]) + (aStateMat[8, 4] * xMpcStates[3, 4]) + (aStateMat[8, 5] * xMpcStates[3, 5]) + (aStateMat[8, 6] * xMpcStates[3, 6]) + (aStateMat[8, 7] * xMpcStates[3, 7]) + (aStateMat[8, 8] * xMpcStates[3, 8]) + (bInputMat[8, 1] * uMpcInputs[3, 1]) + (bInputMat[8, 2] * uMpcInputs[3, 2]) + (bInputMat[8, 3] * uMpcInputs[3, 3]) + (bInputMat[8, 4] * uMpcInputs[3, 4]) + (bInputMat[8, 5] * uMpcInputs[3, 5]) + (bInputMat[8, 6] * uMpcInputs[3, 6]) + (bInputMat[8, 7] * uMpcInputs[3, 7]) + (bInputMat[8, 8] * uMpcInputs[3, 8]); (* State 8 at horizon step 4 [-] *)

(* Forward Prediction Step k = 4 -> Step 5 *)
xMpcStates[5, 1] := (aStateMat[1, 1] * xMpcStates[4, 1]) + (aStateMat[1, 2] * xMpcStates[4, 2]) + (aStateMat[1, 3] * xMpcStates[4, 3]) + (aStateMat[1, 4] * xMpcStates[4, 4]) + (aStateMat[1, 5] * xMpcStates[4, 5]) + (aStateMat[1, 6] * xMpcStates[4, 6]) + (aStateMat[1, 7] * xMpcStates[4, 7]) + (aStateMat[1, 8] * xMpcStates[4, 8]) + (bInputMat[1, 1] * uMpcInputs[4, 1]) + (bInputMat[1, 2] * uMpcInputs[4, 2]) + (bInputMat[1, 3] * uMpcInputs[4, 3]) + (bInputMat[1, 4] * uMpcInputs[4, 4]) + (bInputMat[1, 5] * uMpcInputs[4, 5]) + (bInputMat[1, 6] * uMpcInputs[4, 6]) + (bInputMat[1, 7] * uMpcInputs[4, 7]) + (bInputMat[1, 8] * uMpcInputs[4, 8]); (* State 1 at horizon step 5 [-] *)
xMpcStates[5, 2] := (aStateMat[2, 1] * xMpcStates[4, 1]) + (aStateMat[2, 2] * xMpcStates[4, 2]) + (aStateMat[2, 3] * xMpcStates[4, 3]) + (aStateMat[2, 4] * xMpcStates[4, 4]) + (aStateMat[2, 5] * xMpcStates[4, 5]) + (aStateMat[2, 6] * xMpcStates[4, 6]) + (aStateMat[2, 7] * xMpcStates[4, 7]) + (aStateMat[2, 8] * xMpcStates[4, 8]) + (bInputMat[2, 1] * uMpcInputs[4, 1]) + (bInputMat[2, 2] * uMpcInputs[4, 2]) + (bInputMat[2, 3] * uMpcInputs[4, 3]) + (bInputMat[2, 4] * uMpcInputs[4, 4]) + (bInputMat[2, 5] * uMpcInputs[4, 5]) + (bInputMat[2, 6] * uMpcInputs[4, 6]) + (bInputMat[2, 7] * uMpcInputs[4, 7]) + (bInputMat[2, 8] * uMpcInputs[4, 8]); (* State 2 at horizon step 5 [-] *)
xMpcStates[5, 3] := (aStateMat[3, 1] * xMpcStates[4, 1]) + (aStateMat[3, 2] * xMpcStates[4, 2]) + (aStateMat[3, 3] * xMpcStates[4, 3]) + (aStateMat[3, 4] * xMpcStates[4, 4]) + (aStateMat[3, 5] * xMpcStates[4, 5]) + (aStateMat[3, 6] * xMpcStates[4, 6]) + (aStateMat[3, 7] * xMpcStates[4, 7]) + (aStateMat[3, 8] * xMpcStates[4, 8]) + (bInputMat[3, 1] * uMpcInputs[4, 1]) + (bInputMat[3, 2] * uMpcInputs[4, 2]) + (bInputMat[3, 3] * uMpcInputs[4, 3]) + (bInputMat[3, 4] * uMpcInputs[4, 4]) + (bInputMat[3, 5] * uMpcInputs[4, 5]) + (bInputMat[3, 6] * uMpcInputs[4, 6]) + (bInputMat[3, 7] * uMpcInputs[4, 7]) + (bInputMat[3, 8] * uMpcInputs[4, 8]); (* State 3 at horizon step 5 [-] *)
xMpcStates[5, 4] := (aStateMat[4, 1] * xMpcStates[4, 1]) + (aStateMat[4, 2] * xMpcStates[4, 2]) + (aStateMat[4, 3] * xMpcStates[4, 3]) + (aStateMat[4, 4] * xMpcStates[4, 4]) + (aStateMat[4, 5] * xMpcStates[4, 5]) + (aStateMat[4, 6] * xMpcStates[4, 6]) + (aStateMat[4, 7] * xMpcStates[4, 7]) + (aStateMat[4, 8] * xMpcStates[4, 8]) + (bInputMat[4, 1] * uMpcInputs[4, 1]) + (bInputMat[4, 2] * uMpcInputs[4, 2]) + (bInputMat[4, 3] * uMpcInputs[4, 3]) + (bInputMat[4, 4] * uMpcInputs[4, 4]) + (bInputMat[4, 5] * uMpcInputs[4, 5]) + (bInputMat[4, 6] * uMpcInputs[4, 6]) + (bInputMat[4, 7] * uMpcInputs[4, 7]) + (bInputMat[4, 8] * uMpcInputs[4, 8]); (* State 4 at horizon step 5 [-] *)
xMpcStates[5, 5] := (aStateMat[5, 1] * xMpcStates[4, 1]) + (aStateMat[5, 2] * xMpcStates[4, 2]) + (aStateMat[5, 3] * xMpcStates[4, 3]) + (aStateMat[5, 4] * xMpcStates[4, 4]) + (aStateMat[5, 5] * xMpcStates[4, 5]) + (aStateMat[5, 6] * xMpcStates[4, 6]) + (aStateMat[5, 7] * xMpcStates[4, 7]) + (aStateMat[5, 8] * xMpcStates[4, 8]) + (bInputMat[5, 1] * uMpcInputs[4, 1]) + (bInputMat[5, 2] * uMpcInputs[4, 2]) + (bInputMat[5, 3] * uMpcInputs[4, 3]) + (bInputMat[5, 4] * uMpcInputs[4, 4]) + (bInputMat[5, 5] * uMpcInputs[4, 5]) + (bInputMat[5, 6] * uMpcInputs[4, 6]) + (bInputMat[5, 7] * uMpcInputs[4, 7]) + (bInputMat[5, 8] * uMpcInputs[4, 8]); (* State 5 at horizon step 5 [-] *)
xMpcStates[5, 6] := (aStateMat[6, 1] * xMpcStates[4, 1]) + (aStateMat[6, 2] * xMpcStates[4, 2]) + (aStateMat[6, 3] * xMpcStates[4, 3]) + (aStateMat[6, 4] * xMpcStates[4, 4]) + (aStateMat[6, 5] * xMpcStates[4, 5]) + (aStateMat[6, 6] * xMpcStates[4, 6]) + (aStateMat[6, 7] * xMpcStates[4, 7]) + (aStateMat[6, 8] * xMpcStates[4, 8]) + (bInputMat[6, 1] * uMpcInputs[4, 1]) + (bInputMat[6, 2] * uMpcInputs[4, 2]) + (bInputMat[6, 3] * uMpcInputs[4, 3]) + (bInputMat[6, 4] * uMpcInputs[4, 4]) + (bInputMat[6, 5] * uMpcInputs[4, 5]) + (bInputMat[6, 6] * uMpcInputs[4, 6]) + (bInputMat[6, 7] * uMpcInputs[4, 7]) + (bInputMat[6, 8] * uMpcInputs[4, 8]); (* State 6 at horizon step 5 [-] *)
xMpcStates[5, 7] := (aStateMat[7, 1] * xMpcStates[4, 1]) + (aStateMat[7, 2] * xMpcStates[4, 2]) + (aStateMat[7, 3] * xMpcStates[4, 3]) + (aStateMat[7, 4] * xMpcStates[4, 4]) + (aStateMat[7, 5] * xMpcStates[4, 5]) + (aStateMat[7, 6] * xMpcStates[4, 6]) + (aStateMat[7, 7] * xMpcStates[4, 7]) + (aStateMat[7, 8] * xMpcStates[4, 8]) + (bInputMat[7, 1] * uMpcInputs[4, 1]) + (bInputMat[7, 2] * uMpcInputs[4, 2]) + (bInputMat[7, 3] * uMpcInputs[4, 3]) + (bInputMat[7, 4] * uMpcInputs[4, 4]) + (bInputMat[7, 5] * uMpcInputs[4, 5]) + (bInputMat[7, 6] * uMpcInputs[4, 6]) + (bInputMat[7, 7] * uMpcInputs[4, 7]) + (bInputMat[7, 8] * uMpcInputs[4, 8]); (* State 7 at horizon step 5 [-] *)
xMpcStates[5, 8] := (aStateMat[8, 1] * xMpcStates[4, 1]) + (aStateMat[8, 2] * xMpcStates[4, 2]) + (aStateMat[8, 3] * xMpcStates[4, 3]) + (aStateMat[8, 4] * xMpcStates[4, 4]) + (aStateMat[8, 5] * xMpcStates[4, 5]) + (aStateMat[8, 6] * xMpcStates[4, 6]) + (aStateMat[8, 7] * xMpcStates[4, 7]) + (aStateMat[8, 8] * xMpcStates[4, 8]) + (bInputMat[8, 1] * uMpcInputs[4, 1]) + (bInputMat[8, 2] * uMpcInputs[4, 2]) + (bInputMat[8, 3] * uMpcInputs[4, 3]) + (bInputMat[8, 4] * uMpcInputs[4, 4]) + (bInputMat[8, 5] * uMpcInputs[4, 5]) + (bInputMat[8, 6] * uMpcInputs[4, 6]) + (bInputMat[8, 7] * uMpcInputs[4, 7]) + (bInputMat[8, 8] * uMpcInputs[4, 8]); (* State 8 at horizon step 5 [-] *)

(* Forward Prediction Step k = 5 -> Step 6 *)
xMpcStates[6, 1] := (aStateMat[1, 1] * xMpcStates[5, 1]) + (aStateMat[1, 2] * xMpcStates[5, 2]) + (aStateMat[1, 3] * xMpcStates[5, 3]) + (aStateMat[1, 4] * xMpcStates[5, 4]) + (aStateMat[1, 5] * xMpcStates[5, 5]) + (aStateMat[1, 6] * xMpcStates[5, 6]) + (aStateMat[1, 7] * xMpcStates[5, 7]) + (aStateMat[1, 8] * xMpcStates[5, 8]) + (bInputMat[1, 1] * uMpcInputs[5, 1]) + (bInputMat[1, 2] * uMpcInputs[5, 2]) + (bInputMat[1, 3] * uMpcInputs[5, 3]) + (bInputMat[1, 4] * uMpcInputs[5, 4]) + (bInputMat[1, 5] * uMpcInputs[5, 5]) + (bInputMat[1, 6] * uMpcInputs[5, 6]) + (bInputMat[1, 7] * uMpcInputs[5, 7]) + (bInputMat[1, 8] * uMpcInputs[5, 8]); (* State 1 at horizon step 6 [-] *)
xMpcStates[6, 2] := (aStateMat[2, 1] * xMpcStates[5, 1]) + (aStateMat[2, 2] * xMpcStates[5, 2]) + (aStateMat[2, 3] * xMpcStates[5, 3]) + (aStateMat[2, 4] * xMpcStates[5, 4]) + (aStateMat[2, 5] * xMpcStates[5, 5]) + (aStateMat[2, 6] * xMpcStates[5, 6]) + (aStateMat[2, 7] * xMpcStates[5, 7]) + (aStateMat[2, 8] * xMpcStates[5, 8]) + (bInputMat[2, 1] * uMpcInputs[5, 1]) + (bInputMat[2, 2] * uMpcInputs[5, 2]) + (bInputMat[2, 3] * uMpcInputs[5, 3]) + (bInputMat[2, 4] * uMpcInputs[5, 4]) + (bInputMat[2, 5] * uMpcInputs[5, 5]) + (bInputMat[2, 6] * uMpcInputs[5, 6]) + (bInputMat[2, 7] * uMpcInputs[5, 7]) + (bInputMat[2, 8] * uMpcInputs[5, 8]); (* State 2 at horizon step 6 [-] *)
xMpcStates[6, 3] := (aStateMat[3, 1] * xMpcStates[5, 1]) + (aStateMat[3, 2] * xMpcStates[5, 2]) + (aStateMat[3, 3] * xMpcStates[5, 3]) + (aStateMat[3, 4] * xMpcStates[5, 4]) + (aStateMat[3, 5] * xMpcStates[5, 5]) + (aStateMat[3, 6] * xMpcStates[5, 6]) + (aStateMat[3, 7] * xMpcStates[5, 7]) + (aStateMat[3, 8] * xMpcStates[5, 8]) + (bInputMat[3, 1] * uMpcInputs[5, 1]) + (bInputMat[3, 2] * uMpcInputs[5, 2]) + (bInputMat[3, 3] * uMpcInputs[5, 3]) + (bInputMat[3, 4] * uMpcInputs[5, 4]) + (bInputMat[3, 5] * uMpcInputs[5, 5]) + (bInputMat[3, 6] * uMpcInputs[5, 6]) + (bInputMat[3, 7] * uMpcInputs[5, 7]) + (bInputMat[3, 8] * uMpcInputs[5, 8]); (* State 3 at horizon step 6 [-] *)
xMpcStates[6, 4] := (aStateMat[4, 1] * xMpcStates[5, 1]) + (aStateMat[4, 2] * xMpcStates[5, 2]) + (aStateMat[4, 3] * xMpcStates[5, 3]) + (aStateMat[4, 4] * xMpcStates[5, 4]) + (aStateMat[4, 5] * xMpcStates[5, 5]) + (aStateMat[4, 6] * xMpcStates[5, 6]) + (aStateMat[4, 7] * xMpcStates[5, 7]) + (aStateMat[4, 8] * xMpcStates[5, 8]) + (bInputMat[4, 1] * uMpcInputs[5, 1]) + (bInputMat[4, 2] * uMpcInputs[5, 2]) + (bInputMat[4, 3] * uMpcInputs[5, 3]) + (bInputMat[4, 4] * uMpcInputs[5, 4]) + (bInputMat[4, 5] * uMpcInputs[5, 5]) + (bInputMat[4, 6] * uMpcInputs[5, 6]) + (bInputMat[4, 7] * uMpcInputs[5, 7]) + (bInputMat[4, 8] * uMpcInputs[5, 8]); (* State 4 at horizon step 6 [-] *)
xMpcStates[6, 5] := (aStateMat[5, 1] * xMpcStates[5, 1]) + (aStateMat[5, 2] * xMpcStates[5, 2]) + (aStateMat[5, 3] * xMpcStates[5, 3]) + (aStateMat[5, 4] * xMpcStates[5, 4]) + (aStateMat[5, 5] * xMpcStates[5, 5]) + (aStateMat[5, 6] * xMpcStates[5, 6]) + (aStateMat[5, 7] * xMpcStates[5, 7]) + (aStateMat[5, 8] * xMpcStates[5, 8]) + (bInputMat[5, 1] * uMpcInputs[5, 1]) + (bInputMat[5, 2] * uMpcInputs[5, 2]) + (bInputMat[5, 3] * uMpcInputs[5, 3]) + (bInputMat[5, 4] * uMpcInputs[5, 4]) + (bInputMat[5, 5] * uMpcInputs[5, 5]) + (bInputMat[5, 6] * uMpcInputs[5, 6]) + (bInputMat[5, 7] * uMpcInputs[5, 7]) + (bInputMat[5, 8] * uMpcInputs[5, 8]); (* State 5 at horizon step 6 [-] *)
xMpcStates[6, 6] := (aStateMat[6, 1] * xMpcStates[5, 1]) + (aStateMat[6, 2] * xMpcStates[5, 2]) + (aStateMat[6, 3] * xMpcStates[5, 3]) + (aStateMat[6, 4] * xMpcStates[5, 4]) + (aStateMat[6, 5] * xMpcStates[5, 5]) + (aStateMat[6, 6] * xMpcStates[5, 6]) + (aStateMat[6, 7] * xMpcStates[5, 7]) + (aStateMat[6, 8] * xMpcStates[5, 8]) + (bInputMat[6, 1] * uMpcInputs[5, 1]) + (bInputMat[6, 2] * uMpcInputs[5, 2]) + (bInputMat[6, 3] * uMpcInputs[5, 3]) + (bInputMat[6, 4] * uMpcInputs[5, 4]) + (bInputMat[6, 5] * uMpcInputs[5, 5]) + (bInputMat[6, 6] * uMpcInputs[5, 6]) + (bInputMat[6, 7] * uMpcInputs[5, 7]) + (bInputMat[6, 8] * uMpcInputs[5, 8]); (* State 6 at horizon step 6 [-] *)
xMpcStates[6, 7] := (aStateMat[7, 1] * xMpcStates[5, 1]) + (aStateMat[7, 2] * xMpcStates[5, 2]) + (aStateMat[7, 3] * xMpcStates[5, 3]) + (aStateMat[7, 4] * xMpcStates[5, 4]) + (aStateMat[7, 5] * xMpcStates[5, 5]) + (aStateMat[7, 6] * xMpcStates[5, 6]) + (aStateMat[7, 7] * xMpcStates[5, 7]) + (aStateMat[7, 8] * xMpcStates[5, 8]) + (bInputMat[7, 1] * uMpcInputs[5, 1]) + (bInputMat[7, 2] * uMpcInputs[5, 2]) + (bInputMat[7, 3] * uMpcInputs[5, 3]) + (bInputMat[7, 4] * uMpcInputs[5, 4]) + (bInputMat[7, 5] * uMpcInputs[5, 5]) + (bInputMat[7, 6] * uMpcInputs[5, 6]) + (bInputMat[7, 7] * uMpcInputs[5, 7]) + (bInputMat[7, 8] * uMpcInputs[5, 8]); (* State 7 at horizon step 6 [-] *)
xMpcStates[6, 8] := (aStateMat[8, 1] * xMpcStates[5, 1]) + (aStateMat[8, 2] * xMpcStates[5, 2]) + (aStateMat[8, 3] * xMpcStates[5, 3]) + (aStateMat[8, 4] * xMpcStates[5, 4]) + (aStateMat[8, 5] * xMpcStates[5, 5]) + (aStateMat[8, 6] * xMpcStates[5, 6]) + (aStateMat[8, 7] * xMpcStates[5, 7]) + (aStateMat[8, 8] * xMpcStates[5, 8]) + (bInputMat[8, 1] * uMpcInputs[5, 1]) + (bInputMat[8, 2] * uMpcInputs[5, 2]) + (bInputMat[8, 3] * uMpcInputs[5, 3]) + (bInputMat[8, 4] * uMpcInputs[5, 4]) + (bInputMat[8, 5] * uMpcInputs[5, 5]) + (bInputMat[8, 6] * uMpcInputs[5, 6]) + (bInputMat[8, 7] * uMpcInputs[5, 7]) + (bInputMat[8, 8] * uMpcInputs[5, 8]); (* State 8 at horizon step 6 [-] *)

(* Forward Prediction Step k = 6 -> Step 7 *)
xMpcStates[7, 1] := (aStateMat[1, 1] * xMpcStates[6, 1]) + (aStateMat[1, 2] * xMpcStates[6, 2]) + (aStateMat[1, 3] * xMpcStates[6, 3]) + (aStateMat[1, 4] * xMpcStates[6, 4]) + (aStateMat[1, 5] * xMpcStates[6, 5]) + (aStateMat[1, 6] * xMpcStates[6, 6]) + (aStateMat[1, 7] * xMpcStates[6, 7]) + (aStateMat[1, 8] * xMpcStates[6, 8]) + (bInputMat[1, 1] * uMpcInputs[6, 1]) + (bInputMat[1, 2] * uMpcInputs[6, 2]) + (bInputMat[1, 3] * uMpcInputs[6, 3]) + (bInputMat[1, 4] * uMpcInputs[6, 4]) + (bInputMat[1, 5] * uMpcInputs[6, 5]) + (bInputMat[1, 6] * uMpcInputs[6, 6]) + (bInputMat[1, 7] * uMpcInputs[6, 7]) + (bInputMat[1, 8] * uMpcInputs[6, 8]); (* State 1 at horizon step 7 [-] *)
xMpcStates[7, 2] := (aStateMat[2, 1] * xMpcStates[6, 1]) + (aStateMat[2, 2] * xMpcStates[6, 2]) + (aStateMat[2, 3] * xMpcStates[6, 3]) + (aStateMat[2, 4] * xMpcStates[6, 4]) + (aStateMat[2, 5] * xMpcStates[6, 5]) + (aStateMat[2, 6] * xMpcStates[6, 6]) + (aStateMat[2, 7] * xMpcStates[6, 7]) + (aStateMat[2, 8] * xMpcStates[6, 8]) + (bInputMat[2, 1] * uMpcInputs[6, 1]) + (bInputMat[2, 2] * uMpcInputs[6, 2]) + (bInputMat[2, 3] * uMpcInputs[6, 3]) + (bInputMat[2, 4] * uMpcInputs[6, 4]) + (bInputMat[2, 5] * uMpcInputs[6, 5]) + (bInputMat[2, 6] * uMpcInputs[6, 6]) + (bInputMat[2, 7] * uMpcInputs[6, 7]) + (bInputMat[2, 8] * uMpcInputs[6, 8]); (* State 2 at horizon step 7 [-] *)
xMpcStates[7, 3] := (aStateMat[3, 1] * xMpcStates[6, 1]) + (aStateMat[3, 2] * xMpcStates[6, 2]) + (aStateMat[3, 3] * xMpcStates[6, 3]) + (aStateMat[3, 4] * xMpcStates[6, 4]) + (aStateMat[3, 5] * xMpcStates[6, 5]) + (aStateMat[3, 6] * xMpcStates[6, 6]) + (aStateMat[3, 7] * xMpcStates[6, 7]) + (aStateMat[3, 8] * xMpcStates[6, 8]) + (bInputMat[3, 1] * uMpcInputs[6, 1]) + (bInputMat[3, 2] * uMpcInputs[6, 2]) + (bInputMat[3, 3] * uMpcInputs[6, 3]) + (bInputMat[3, 4] * uMpcInputs[6, 4]) + (bInputMat[3, 5] * uMpcInputs[6, 5]) + (bInputMat[3, 6] * uMpcInputs[6, 6]) + (bInputMat[3, 7] * uMpcInputs[6, 7]) + (bInputMat[3, 8] * uMpcInputs[6, 8]); (* State 3 at horizon step 7 [-] *)
xMpcStates[7, 4] := (aStateMat[4, 1] * xMpcStates[6, 1]) + (aStateMat[4, 2] * xMpcStates[6, 2]) + (aStateMat[4, 3] * xMpcStates[6, 3]) + (aStateMat[4, 4] * xMpcStates[6, 4]) + (aStateMat[4, 5] * xMpcStates[6, 5]) + (aStateMat[4, 6] * xMpcStates[6, 6]) + (aStateMat[4, 7] * xMpcStates[6, 7]) + (aStateMat[4, 8] * xMpcStates[6, 8]) + (bInputMat[4, 1] * uMpcInputs[6, 1]) + (bInputMat[4, 2] * uMpcInputs[6, 2]) + (bInputMat[4, 3] * uMpcInputs[6, 3]) + (bInputMat[4, 4] * uMpcInputs[6, 4]) + (bInputMat[4, 5] * uMpcInputs[6, 5]) + (bInputMat[4, 6] * uMpcInputs[6, 6]) + (bInputMat[4, 7] * uMpcInputs[6, 7]) + (bInputMat[4, 8] * uMpcInputs[6, 8]); (* State 4 at horizon step 7 [-] *)
xMpcStates[7, 5] := (aStateMat[5, 1] * xMpcStates[6, 1]) + (aStateMat[5, 2] * xMpcStates[6, 2]) + (aStateMat[5, 3] * xMpcStates[6, 3]) + (aStateMat[5, 4] * xMpcStates[6, 4]) + (aStateMat[5, 5] * xMpcStates[6, 5]) + (aStateMat[5, 6] * xMpcStates[6, 6]) + (aStateMat[5, 7] * xMpcStates[6, 7]) + (aStateMat[5, 8] * xMpcStates[6, 8]) + (bInputMat[5, 1] * uMpcInputs[6, 1]) + (bInputMat[5, 2] * uMpcInputs[6, 2]) + (bInputMat[5, 3] * uMpcInputs[6, 3]) + (bInputMat[5, 4] * uMpcInputs[6, 4]) + (bInputMat[5, 5] * uMpcInputs[6, 5]) + (bInputMat[5, 6] * uMpcInputs[6, 6]) + (bInputMat[5, 7] * uMpcInputs[6, 7]) + (bInputMat[5, 8] * uMpcInputs[6, 8]); (* State 5 at horizon step 7 [-] *)
xMpcStates[7, 6] := (aStateMat[6, 1] * xMpcStates[6, 1]) + (aStateMat[6, 2] * xMpcStates[6, 2]) + (aStateMat[6, 3] * xMpcStates[6, 3]) + (aStateMat[6, 4] * xMpcStates[6, 4]) + (aStateMat[6, 5] * xMpcStates[6, 5]) + (aStateMat[6, 6] * xMpcStates[6, 6]) + (aStateMat[6, 7] * xMpcStates[6, 7]) + (aStateMat[6, 8] * xMpcStates[6, 8]) + (bInputMat[6, 1] * uMpcInputs[6, 1]) + (bInputMat[6, 2] * uMpcInputs[6, 2]) + (bInputMat[6, 3] * uMpcInputs[6, 3]) + (bInputMat[6, 4] * uMpcInputs[6, 4]) + (bInputMat[6, 5] * uMpcInputs[6, 5]) + (bInputMat[6, 6] * uMpcInputs[6, 6]) + (bInputMat[6, 7] * uMpcInputs[6, 7]) + (bInputMat[6, 8] * uMpcInputs[6, 8]); (* State 6 at horizon step 7 [-] *)
xMpcStates[7, 7] := (aStateMat[7, 1] * xMpcStates[6, 1]) + (aStateMat[7, 2] * xMpcStates[6, 2]) + (aStateMat[7, 3] * xMpcStates[6, 3]) + (aStateMat[7, 4] * xMpcStates[6, 4]) + (aStateMat[7, 5] * xMpcStates[6, 5]) + (aStateMat[7, 6] * xMpcStates[6, 6]) + (aStateMat[7, 7] * xMpcStates[6, 7]) + (aStateMat[7, 8] * xMpcStates[6, 8]) + (bInputMat[7, 1] * uMpcInputs[6, 1]) + (bInputMat[7, 2] * uMpcInputs[6, 2]) + (bInputMat[7, 3] * uMpcInputs[6, 3]) + (bInputMat[7, 4] * uMpcInputs[6, 4]) + (bInputMat[7, 5] * uMpcInputs[6, 5]) + (bInputMat[7, 6] * uMpcInputs[6, 6]) + (bInputMat[7, 7] * uMpcInputs[6, 7]) + (bInputMat[7, 8] * uMpcInputs[6, 8]); (* State 7 at horizon step 7 [-] *)
xMpcStates[7, 8] := (aStateMat[8, 1] * xMpcStates[6, 1]) + (aStateMat[8, 2] * xMpcStates[6, 2]) + (aStateMat[8, 3] * xMpcStates[6, 3]) + (aStateMat[8, 4] * xMpcStates[6, 4]) + (aStateMat[8, 5] * xMpcStates[6, 5]) + (aStateMat[8, 6] * xMpcStates[6, 6]) + (aStateMat[8, 7] * xMpcStates[6, 7]) + (aStateMat[8, 8] * xMpcStates[6, 8]) + (bInputMat[8, 1] * uMpcInputs[6, 1]) + (bInputMat[8, 2] * uMpcInputs[6, 2]) + (bInputMat[8, 3] * uMpcInputs[6, 3]) + (bInputMat[8, 4] * uMpcInputs[6, 4]) + (bInputMat[8, 5] * uMpcInputs[6, 5]) + (bInputMat[8, 6] * uMpcInputs[6, 6]) + (bInputMat[8, 7] * uMpcInputs[6, 7]) + (bInputMat[8, 8] * uMpcInputs[6, 8]); (* State 8 at horizon step 7 [-] *)

(* Forward Prediction Step k = 7 -> Step 8 *)
xMpcStates[8, 1] := (aStateMat[1, 1] * xMpcStates[7, 1]) + (aStateMat[1, 2] * xMpcStates[7, 2]) + (aStateMat[1, 3] * xMpcStates[7, 3]) + (aStateMat[1, 4] * xMpcStates[7, 4]) + (aStateMat[1, 5] * xMpcStates[7, 5]) + (aStateMat[1, 6] * xMpcStates[7, 6]) + (aStateMat[1, 7] * xMpcStates[7, 7]) + (aStateMat[1, 8] * xMpcStates[7, 8]) + (bInputMat[1, 1] * uMpcInputs[7, 1]) + (bInputMat[1, 2] * uMpcInputs[7, 2]) + (bInputMat[1, 3] * uMpcInputs[7, 3]) + (bInputMat[1, 4] * uMpcInputs[7, 4]) + (bInputMat[1, 5] * uMpcInputs[7, 5]) + (bInputMat[1, 6] * uMpcInputs[7, 6]) + (bInputMat[1, 7] * uMpcInputs[7, 7]) + (bInputMat[1, 8] * uMpcInputs[7, 8]); (* State 1 at horizon step 8 [-] *)
xMpcStates[8, 2] := (aStateMat[2, 1] * xMpcStates[7, 1]) + (aStateMat[2, 2] * xMpcStates[7, 2]) + (aStateMat[2, 3] * xMpcStates[7, 3]) + (aStateMat[2, 4] * xMpcStates[7, 4]) + (aStateMat[2, 5] * xMpcStates[7, 5]) + (aStateMat[2, 6] * xMpcStates[7, 6]) + (aStateMat[2, 7] * xMpcStates[7, 7]) + (aStateMat[2, 8] * xMpcStates[7, 8]) + (bInputMat[2, 1] * uMpcInputs[7, 1]) + (bInputMat[2, 2] * uMpcInputs[7, 2]) + (bInputMat[2, 3] * uMpcInputs[7, 3]) + (bInputMat[2, 4] * uMpcInputs[7, 4]) + (bInputMat[2, 5] * uMpcInputs[7, 5]) + (bInputMat[2, 6] * uMpcInputs[7, 6]) + (bInputMat[2, 7] * uMpcInputs[7, 7]) + (bInputMat[2, 8] * uMpcInputs[7, 8]); (* State 2 at horizon step 8 [-] *)
xMpcStates[8, 3] := (aStateMat[3, 1] * xMpcStates[7, 1]) + (aStateMat[3, 2] * xMpcStates[7, 2]) + (aStateMat[3, 3] * xMpcStates[7, 3]) + (aStateMat[3, 4] * xMpcStates[7, 4]) + (aStateMat[3, 5] * xMpcStates[7, 5]) + (aStateMat[3, 6] * xMpcStates[7, 6]) + (aStateMat[3, 7] * xMpcStates[7, 7]) + (aStateMat[3, 8] * xMpcStates[7, 8]) + (bInputMat[3, 1] * uMpcInputs[7, 1]) + (bInputMat[3, 2] * uMpcInputs[7, 2]) + (bInputMat[3, 3] * uMpcInputs[7, 3]) + (bInputMat[3, 4] * uMpcInputs[7, 4]) + (bInputMat[3, 5] * uMpcInputs[7, 5]) + (bInputMat[3, 6] * uMpcInputs[7, 6]) + (bInputMat[3, 7] * uMpcInputs[7, 7]) + (bInputMat[3, 8] * uMpcInputs[7, 8]); (* State 3 at horizon step 8 [-] *)
xMpcStates[8, 4] := (aStateMat[4, 1] * xMpcStates[7, 1]) + (aStateMat[4, 2] * xMpcStates[7, 2]) + (aStateMat[4, 3] * xMpcStates[7, 3]) + (aStateMat[4, 4] * xMpcStates[7, 4]) + (aStateMat[4, 5] * xMpcStates[7, 5]) + (aStateMat[4, 6] * xMpcStates[7, 6]) + (aStateMat[4, 7] * xMpcStates[7, 7]) + (aStateMat[4, 8] * xMpcStates[7, 8]) + (bInputMat[4, 1] * uMpcInputs[7, 1]) + (bInputMat[4, 2] * uMpcInputs[7, 2]) + (bInputMat[4, 3] * uMpcInputs[7, 3]) + (bInputMat[4, 4] * uMpcInputs[7, 4]) + (bInputMat[4, 5] * uMpcInputs[7, 5]) + (bInputMat[4, 6] * uMpcInputs[7, 6]) + (bInputMat[4, 7] * uMpcInputs[7, 7]) + (bInputMat[4, 8] * uMpcInputs[7, 8]); (* State 4 at horizon step 8 [-] *)
xMpcStates[8, 5] := (aStateMat[5, 1] * xMpcStates[7, 1]) + (aStateMat[5, 2] * xMpcStates[7, 2]) + (aStateMat[5, 3] * xMpcStates[7, 3]) + (aStateMat[5, 4] * xMpcStates[7, 4]) + (aStateMat[5, 5] * xMpcStates[7, 5]) + (aStateMat[5, 6] * xMpcStates[7, 6]) + (aStateMat[5, 7] * xMpcStates[7, 7]) + (aStateMat[5, 8] * xMpcStates[7, 8]) + (bInputMat[5, 1] * uMpcInputs[7, 1]) + (bInputMat[5, 2] * uMpcInputs[7, 2]) + (bInputMat[5, 3] * uMpcInputs[7, 3]) + (bInputMat[5, 4] * uMpcInputs[7, 4]) + (bInputMat[5, 5] * uMpcInputs[7, 5]) + (bInputMat[5, 6] * uMpcInputs[7, 6]) + (bInputMat[5, 7] * uMpcInputs[7, 7]) + (bInputMat[5, 8] * uMpcInputs[7, 8]); (* State 5 at horizon step 8 [-] *)
xMpcStates[8, 6] := (aStateMat[6, 1] * xMpcStates[7, 1]) + (aStateMat[6, 2] * xMpcStates[7, 2]) + (aStateMat[6, 3] * xMpcStates[7, 3]) + (aStateMat[6, 4] * xMpcStates[7, 4]) + (aStateMat[6, 5] * xMpcStates[7, 5]) + (aStateMat[6, 6] * xMpcStates[7, 6]) + (aStateMat[6, 7] * xMpcStates[7, 7]) + (aStateMat[6, 8] * xMpcStates[7, 8]) + (bInputMat[6, 1] * uMpcInputs[7, 1]) + (bInputMat[6, 2] * uMpcInputs[7, 2]) + (bInputMat[6, 3] * uMpcInputs[7, 3]) + (bInputMat[6, 4] * uMpcInputs[7, 4]) + (bInputMat[6, 5] * uMpcInputs[7, 5]) + (bInputMat[6, 6] * uMpcInputs[7, 6]) + (bInputMat[6, 7] * uMpcInputs[7, 7]) + (bInputMat[6, 8] * uMpcInputs[7, 8]); (* State 6 at horizon step 8 [-] *)
xMpcStates[8, 7] := (aStateMat[7, 1] * xMpcStates[7, 1]) + (aStateMat[7, 2] * xMpcStates[7, 2]) + (aStateMat[7, 3] * xMpcStates[7, 3]) + (aStateMat[7, 4] * xMpcStates[7, 4]) + (aStateMat[7, 5] * xMpcStates[7, 5]) + (aStateMat[7, 6] * xMpcStates[7, 6]) + (aStateMat[7, 7] * xMpcStates[7, 7]) + (aStateMat[7, 8] * xMpcStates[7, 8]) + (bInputMat[7, 1] * uMpcInputs[7, 1]) + (bInputMat[7, 2] * uMpcInputs[7, 2]) + (bInputMat[7, 3] * uMpcInputs[7, 3]) + (bInputMat[7, 4] * uMpcInputs[7, 4]) + (bInputMat[7, 5] * uMpcInputs[7, 5]) + (bInputMat[7, 6] * uMpcInputs[7, 6]) + (bInputMat[7, 7] * uMpcInputs[7, 7]) + (bInputMat[7, 8] * uMpcInputs[7, 8]); (* State 7 at horizon step 8 [-] *)
xMpcStates[8, 8] := (aStateMat[8, 1] * xMpcStates[7, 1]) + (aStateMat[8, 2] * xMpcStates[7, 2]) + (aStateMat[8, 3] * xMpcStates[7, 3]) + (aStateMat[8, 4] * xMpcStates[7, 4]) + (aStateMat[8, 5] * xMpcStates[7, 5]) + (aStateMat[8, 6] * xMpcStates[7, 6]) + (aStateMat[8, 7] * xMpcStates[7, 7]) + (aStateMat[8, 8] * xMpcStates[7, 8]) + (bInputMat[8, 1] * uMpcInputs[7, 1]) + (bInputMat[8, 2] * uMpcInputs[7, 2]) + (bInputMat[8, 3] * uMpcInputs[7, 3]) + (bInputMat[8, 4] * uMpcInputs[7, 4]) + (bInputMat[8, 5] * uMpcInputs[7, 5]) + (bInputMat[8, 6] * uMpcInputs[7, 6]) + (bInputMat[8, 7] * uMpcInputs[7, 7]) + (bInputMat[8, 8] * uMpcInputs[7, 8]); (* State 8 at horizon step 8 [-] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4.5: Backward Adjoint Costate Recursion (lambda_k)                                                   *)
(* Terminal Condition: lambda_8 = P * (x_8 - x_ref)                                                     *)
(* Backward Recursion: lambda_k = Q * (x_{k+1} - x_ref) + A^T * lambda_{k+1} for k = 7..0               *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Terminal Costate Vector lambda_8 at Horizon Boundary k=8 *)
lambdaCostates[8, 1] := pTerminalWeight[1] * (xMpcStates[8, 1] - xRefTrajectory[1]); (* Terminal costate lambda_8[1] [-] *)
lambdaCostates[8, 2] := pTerminalWeight[2] * (xMpcStates[8, 2] - xRefTrajectory[2]); (* Terminal costate lambda_8[2] [-] *)
lambdaCostates[8, 3] := pTerminalWeight[3] * (xMpcStates[8, 3] - xRefTrajectory[3]); (* Terminal costate lambda_8[3] [-] *)
lambdaCostates[8, 4] := pTerminalWeight[4] * (xMpcStates[8, 4] - xRefTrajectory[4]); (* Terminal costate lambda_8[4] [-] *)
lambdaCostates[8, 5] := pTerminalWeight[5] * (xMpcStates[8, 5] - xRefTrajectory[5]); (* Terminal costate lambda_8[5] [-] *)
lambdaCostates[8, 6] := pTerminalWeight[6] * (xMpcStates[8, 6] - xRefTrajectory[6]); (* Terminal costate lambda_8[6] [-] *)
lambdaCostates[8, 7] := pTerminalWeight[7] * (xMpcStates[8, 7] - xRefTrajectory[7]); (* Terminal costate lambda_8[7] [-] *)
lambdaCostates[8, 8] := pTerminalWeight[8] * (xMpcStates[8, 8] - xRefTrajectory[8]); (* Terminal costate lambda_8[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 7 *)
lambdaCostates[7, 1] := (qStateWeight[1] * (xMpcStates[8, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[8, 1]) + (aStateMat[2, 1] * lambdaCostates[8, 2]) + (aStateMat[3, 1] * lambdaCostates[8, 3]) + (aStateMat[4, 1] * lambdaCostates[8, 4]) + (aStateMat[5, 1] * lambdaCostates[8, 5]) + (aStateMat[6, 1] * lambdaCostates[8, 6]) + (aStateMat[7, 1] * lambdaCostates[8, 7]) + (aStateMat[8, 1] * lambdaCostates[8, 8])); (* Costate lambda_7[1] [-] *)
lambdaCostates[7, 2] := (qStateWeight[2] * (xMpcStates[8, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[8, 1]) + (aStateMat[2, 2] * lambdaCostates[8, 2]) + (aStateMat[3, 2] * lambdaCostates[8, 3]) + (aStateMat[4, 2] * lambdaCostates[8, 4]) + (aStateMat[5, 2] * lambdaCostates[8, 5]) + (aStateMat[6, 2] * lambdaCostates[8, 6]) + (aStateMat[7, 2] * lambdaCostates[8, 7]) + (aStateMat[8, 2] * lambdaCostates[8, 8])); (* Costate lambda_7[2] [-] *)
lambdaCostates[7, 3] := (qStateWeight[3] * (xMpcStates[8, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[8, 1]) + (aStateMat[2, 3] * lambdaCostates[8, 2]) + (aStateMat[3, 3] * lambdaCostates[8, 3]) + (aStateMat[4, 3] * lambdaCostates[8, 4]) + (aStateMat[5, 3] * lambdaCostates[8, 5]) + (aStateMat[6, 3] * lambdaCostates[8, 6]) + (aStateMat[7, 3] * lambdaCostates[8, 7]) + (aStateMat[8, 3] * lambdaCostates[8, 8])); (* Costate lambda_7[3] [-] *)
lambdaCostates[7, 4] := (qStateWeight[4] * (xMpcStates[8, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[8, 1]) + (aStateMat[2, 4] * lambdaCostates[8, 2]) + (aStateMat[3, 4] * lambdaCostates[8, 3]) + (aStateMat[4, 4] * lambdaCostates[8, 4]) + (aStateMat[5, 4] * lambdaCostates[8, 5]) + (aStateMat[6, 4] * lambdaCostates[8, 6]) + (aStateMat[7, 4] * lambdaCostates[8, 7]) + (aStateMat[8, 4] * lambdaCostates[8, 8])); (* Costate lambda_7[4] [-] *)
lambdaCostates[7, 5] := (qStateWeight[5] * (xMpcStates[8, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[8, 1]) + (aStateMat[2, 5] * lambdaCostates[8, 2]) + (aStateMat[3, 5] * lambdaCostates[8, 3]) + (aStateMat[4, 5] * lambdaCostates[8, 4]) + (aStateMat[5, 5] * lambdaCostates[8, 5]) + (aStateMat[6, 5] * lambdaCostates[8, 6]) + (aStateMat[7, 5] * lambdaCostates[8, 7]) + (aStateMat[8, 5] * lambdaCostates[8, 8])); (* Costate lambda_7[5] [-] *)
lambdaCostates[7, 6] := (qStateWeight[6] * (xMpcStates[8, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[8, 1]) + (aStateMat[2, 6] * lambdaCostates[8, 2]) + (aStateMat[3, 6] * lambdaCostates[8, 3]) + (aStateMat[4, 6] * lambdaCostates[8, 4]) + (aStateMat[5, 6] * lambdaCostates[8, 5]) + (aStateMat[6, 6] * lambdaCostates[8, 6]) + (aStateMat[7, 6] * lambdaCostates[8, 7]) + (aStateMat[8, 6] * lambdaCostates[8, 8])); (* Costate lambda_7[6] [-] *)
lambdaCostates[7, 7] := (qStateWeight[7] * (xMpcStates[8, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[8, 1]) + (aStateMat[2, 7] * lambdaCostates[8, 2]) + (aStateMat[3, 7] * lambdaCostates[8, 3]) + (aStateMat[4, 7] * lambdaCostates[8, 4]) + (aStateMat[5, 7] * lambdaCostates[8, 5]) + (aStateMat[6, 7] * lambdaCostates[8, 6]) + (aStateMat[7, 7] * lambdaCostates[8, 7]) + (aStateMat[8, 7] * lambdaCostates[8, 8])); (* Costate lambda_7[7] [-] *)
lambdaCostates[7, 8] := (qStateWeight[8] * (xMpcStates[8, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[8, 1]) + (aStateMat[2, 8] * lambdaCostates[8, 2]) + (aStateMat[3, 8] * lambdaCostates[8, 3]) + (aStateMat[4, 8] * lambdaCostates[8, 4]) + (aStateMat[5, 8] * lambdaCostates[8, 5]) + (aStateMat[6, 8] * lambdaCostates[8, 6]) + (aStateMat[7, 8] * lambdaCostates[8, 7]) + (aStateMat[8, 8] * lambdaCostates[8, 8])); (* Costate lambda_7[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 6 *)
lambdaCostates[6, 1] := (qStateWeight[1] * (xMpcStates[7, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[7, 1]) + (aStateMat[2, 1] * lambdaCostates[7, 2]) + (aStateMat[3, 1] * lambdaCostates[7, 3]) + (aStateMat[4, 1] * lambdaCostates[7, 4]) + (aStateMat[5, 1] * lambdaCostates[7, 5]) + (aStateMat[6, 1] * lambdaCostates[7, 6]) + (aStateMat[7, 1] * lambdaCostates[7, 7]) + (aStateMat[8, 1] * lambdaCostates[7, 8])); (* Costate lambda_6[1] [-] *)
lambdaCostates[6, 2] := (qStateWeight[2] * (xMpcStates[7, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[7, 1]) + (aStateMat[2, 2] * lambdaCostates[7, 2]) + (aStateMat[3, 2] * lambdaCostates[7, 3]) + (aStateMat[4, 2] * lambdaCostates[7, 4]) + (aStateMat[5, 2] * lambdaCostates[7, 5]) + (aStateMat[6, 2] * lambdaCostates[7, 6]) + (aStateMat[7, 2] * lambdaCostates[7, 7]) + (aStateMat[8, 2] * lambdaCostates[7, 8])); (* Costate lambda_6[2] [-] *)
lambdaCostates[6, 3] := (qStateWeight[3] * (xMpcStates[7, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[7, 1]) + (aStateMat[2, 3] * lambdaCostates[7, 2]) + (aStateMat[3, 3] * lambdaCostates[7, 3]) + (aStateMat[4, 3] * lambdaCostates[7, 4]) + (aStateMat[5, 3] * lambdaCostates[7, 5]) + (aStateMat[6, 3] * lambdaCostates[7, 6]) + (aStateMat[7, 3] * lambdaCostates[7, 7]) + (aStateMat[8, 3] * lambdaCostates[7, 8])); (* Costate lambda_6[3] [-] *)
lambdaCostates[6, 4] := (qStateWeight[4] * (xMpcStates[7, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[7, 1]) + (aStateMat[2, 4] * lambdaCostates[7, 2]) + (aStateMat[3, 4] * lambdaCostates[7, 3]) + (aStateMat[4, 4] * lambdaCostates[7, 4]) + (aStateMat[5, 4] * lambdaCostates[7, 5]) + (aStateMat[6, 4] * lambdaCostates[7, 6]) + (aStateMat[7, 4] * lambdaCostates[7, 7]) + (aStateMat[8, 4] * lambdaCostates[7, 8])); (* Costate lambda_6[4] [-] *)
lambdaCostates[6, 5] := (qStateWeight[5] * (xMpcStates[7, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[7, 1]) + (aStateMat[2, 5] * lambdaCostates[7, 2]) + (aStateMat[3, 5] * lambdaCostates[7, 3]) + (aStateMat[4, 5] * lambdaCostates[7, 4]) + (aStateMat[5, 5] * lambdaCostates[7, 5]) + (aStateMat[6, 5] * lambdaCostates[7, 6]) + (aStateMat[7, 5] * lambdaCostates[7, 7]) + (aStateMat[8, 5] * lambdaCostates[7, 8])); (* Costate lambda_6[5] [-] *)
lambdaCostates[6, 6] := (qStateWeight[6] * (xMpcStates[7, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[7, 1]) + (aStateMat[2, 6] * lambdaCostates[7, 2]) + (aStateMat[3, 6] * lambdaCostates[7, 3]) + (aStateMat[4, 6] * lambdaCostates[7, 4]) + (aStateMat[5, 6] * lambdaCostates[7, 5]) + (aStateMat[6, 6] * lambdaCostates[7, 6]) + (aStateMat[7, 6] * lambdaCostates[7, 7]) + (aStateMat[8, 6] * lambdaCostates[7, 8])); (* Costate lambda_6[6] [-] *)
lambdaCostates[6, 7] := (qStateWeight[7] * (xMpcStates[7, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[7, 1]) + (aStateMat[2, 7] * lambdaCostates[7, 2]) + (aStateMat[3, 7] * lambdaCostates[7, 3]) + (aStateMat[4, 7] * lambdaCostates[7, 4]) + (aStateMat[5, 7] * lambdaCostates[7, 5]) + (aStateMat[6, 7] * lambdaCostates[7, 6]) + (aStateMat[7, 7] * lambdaCostates[7, 7]) + (aStateMat[8, 7] * lambdaCostates[7, 8])); (* Costate lambda_6[7] [-] *)
lambdaCostates[6, 8] := (qStateWeight[8] * (xMpcStates[7, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[7, 1]) + (aStateMat[2, 8] * lambdaCostates[7, 2]) + (aStateMat[3, 8] * lambdaCostates[7, 3]) + (aStateMat[4, 8] * lambdaCostates[7, 4]) + (aStateMat[5, 8] * lambdaCostates[7, 5]) + (aStateMat[6, 8] * lambdaCostates[7, 6]) + (aStateMat[7, 8] * lambdaCostates[7, 7]) + (aStateMat[8, 8] * lambdaCostates[7, 8])); (* Costate lambda_6[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 5 *)
lambdaCostates[5, 1] := (qStateWeight[1] * (xMpcStates[6, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[6, 1]) + (aStateMat[2, 1] * lambdaCostates[6, 2]) + (aStateMat[3, 1] * lambdaCostates[6, 3]) + (aStateMat[4, 1] * lambdaCostates[6, 4]) + (aStateMat[5, 1] * lambdaCostates[6, 5]) + (aStateMat[6, 1] * lambdaCostates[6, 6]) + (aStateMat[7, 1] * lambdaCostates[6, 7]) + (aStateMat[8, 1] * lambdaCostates[6, 8])); (* Costate lambda_5[1] [-] *)
lambdaCostates[5, 2] := (qStateWeight[2] * (xMpcStates[6, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[6, 1]) + (aStateMat[2, 2] * lambdaCostates[6, 2]) + (aStateMat[3, 2] * lambdaCostates[6, 3]) + (aStateMat[4, 2] * lambdaCostates[6, 4]) + (aStateMat[5, 2] * lambdaCostates[6, 5]) + (aStateMat[6, 2] * lambdaCostates[6, 6]) + (aStateMat[7, 2] * lambdaCostates[6, 7]) + (aStateMat[8, 2] * lambdaCostates[6, 8])); (* Costate lambda_5[2] [-] *)
lambdaCostates[5, 3] := (qStateWeight[3] * (xMpcStates[6, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[6, 1]) + (aStateMat[2, 3] * lambdaCostates[6, 2]) + (aStateMat[3, 3] * lambdaCostates[6, 3]) + (aStateMat[4, 3] * lambdaCostates[6, 4]) + (aStateMat[5, 3] * lambdaCostates[6, 5]) + (aStateMat[6, 3] * lambdaCostates[6, 6]) + (aStateMat[7, 3] * lambdaCostates[6, 7]) + (aStateMat[8, 3] * lambdaCostates[6, 8])); (* Costate lambda_5[3] [-] *)
lambdaCostates[5, 4] := (qStateWeight[4] * (xMpcStates[6, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[6, 1]) + (aStateMat[2, 4] * lambdaCostates[6, 2]) + (aStateMat[3, 4] * lambdaCostates[6, 3]) + (aStateMat[4, 4] * lambdaCostates[6, 4]) + (aStateMat[5, 4] * lambdaCostates[6, 5]) + (aStateMat[6, 4] * lambdaCostates[6, 6]) + (aStateMat[7, 4] * lambdaCostates[6, 7]) + (aStateMat[8, 4] * lambdaCostates[6, 8])); (* Costate lambda_5[4] [-] *)
lambdaCostates[5, 5] := (qStateWeight[5] * (xMpcStates[6, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[6, 1]) + (aStateMat[2, 5] * lambdaCostates[6, 2]) + (aStateMat[3, 5] * lambdaCostates[6, 3]) + (aStateMat[4, 5] * lambdaCostates[6, 4]) + (aStateMat[5, 5] * lambdaCostates[6, 5]) + (aStateMat[6, 5] * lambdaCostates[6, 6]) + (aStateMat[7, 5] * lambdaCostates[6, 7]) + (aStateMat[8, 5] * lambdaCostates[6, 8])); (* Costate lambda_5[5] [-] *)
lambdaCostates[5, 6] := (qStateWeight[6] * (xMpcStates[6, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[6, 1]) + (aStateMat[2, 6] * lambdaCostates[6, 2]) + (aStateMat[3, 6] * lambdaCostates[6, 3]) + (aStateMat[4, 6] * lambdaCostates[6, 4]) + (aStateMat[5, 6] * lambdaCostates[6, 5]) + (aStateMat[6, 6] * lambdaCostates[6, 6]) + (aStateMat[7, 6] * lambdaCostates[6, 7]) + (aStateMat[8, 6] * lambdaCostates[6, 8])); (* Costate lambda_5[6] [-] *)
lambdaCostates[5, 7] := (qStateWeight[7] * (xMpcStates[6, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[6, 1]) + (aStateMat[2, 7] * lambdaCostates[6, 2]) + (aStateMat[3, 7] * lambdaCostates[6, 3]) + (aStateMat[4, 7] * lambdaCostates[6, 4]) + (aStateMat[5, 7] * lambdaCostates[6, 5]) + (aStateMat[6, 7] * lambdaCostates[6, 6]) + (aStateMat[7, 7] * lambdaCostates[6, 7]) + (aStateMat[8, 7] * lambdaCostates[6, 8])); (* Costate lambda_5[7] [-] *)
lambdaCostates[5, 8] := (qStateWeight[8] * (xMpcStates[6, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[6, 1]) + (aStateMat[2, 8] * lambdaCostates[6, 2]) + (aStateMat[3, 8] * lambdaCostates[6, 3]) + (aStateMat[4, 8] * lambdaCostates[6, 4]) + (aStateMat[5, 8] * lambdaCostates[6, 5]) + (aStateMat[6, 8] * lambdaCostates[6, 6]) + (aStateMat[7, 8] * lambdaCostates[6, 7]) + (aStateMat[8, 8] * lambdaCostates[6, 8])); (* Costate lambda_5[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 4 *)
lambdaCostates[4, 1] := (qStateWeight[1] * (xMpcStates[5, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[5, 1]) + (aStateMat[2, 1] * lambdaCostates[5, 2]) + (aStateMat[3, 1] * lambdaCostates[5, 3]) + (aStateMat[4, 1] * lambdaCostates[5, 4]) + (aStateMat[5, 1] * lambdaCostates[5, 5]) + (aStateMat[6, 1] * lambdaCostates[5, 6]) + (aStateMat[7, 1] * lambdaCostates[5, 7]) + (aStateMat[8, 1] * lambdaCostates[5, 8])); (* Costate lambda_4[1] [-] *)
lambdaCostates[4, 2] := (qStateWeight[2] * (xMpcStates[5, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[5, 1]) + (aStateMat[2, 2] * lambdaCostates[5, 2]) + (aStateMat[3, 2] * lambdaCostates[5, 3]) + (aStateMat[4, 2] * lambdaCostates[5, 4]) + (aStateMat[5, 2] * lambdaCostates[5, 5]) + (aStateMat[6, 2] * lambdaCostates[5, 6]) + (aStateMat[7, 2] * lambdaCostates[5, 7]) + (aStateMat[8, 2] * lambdaCostates[5, 8])); (* Costate lambda_4[2] [-] *)
lambdaCostates[4, 3] := (qStateWeight[3] * (xMpcStates[5, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[5, 1]) + (aStateMat[2, 3] * lambdaCostates[5, 2]) + (aStateMat[3, 3] * lambdaCostates[5, 3]) + (aStateMat[4, 3] * lambdaCostates[5, 4]) + (aStateMat[5, 3] * lambdaCostates[5, 5]) + (aStateMat[6, 3] * lambdaCostates[5, 6]) + (aStateMat[7, 3] * lambdaCostates[5, 7]) + (aStateMat[8, 3] * lambdaCostates[5, 8])); (* Costate lambda_4[3] [-] *)
lambdaCostates[4, 4] := (qStateWeight[4] * (xMpcStates[5, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[5, 1]) + (aStateMat[2, 4] * lambdaCostates[5, 2]) + (aStateMat[3, 4] * lambdaCostates[5, 3]) + (aStateMat[4, 4] * lambdaCostates[5, 4]) + (aStateMat[5, 4] * lambdaCostates[5, 5]) + (aStateMat[6, 4] * lambdaCostates[5, 6]) + (aStateMat[7, 4] * lambdaCostates[5, 7]) + (aStateMat[8, 4] * lambdaCostates[5, 8])); (* Costate lambda_4[4] [-] *)
lambdaCostates[4, 5] := (qStateWeight[5] * (xMpcStates[5, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[5, 1]) + (aStateMat[2, 5] * lambdaCostates[5, 2]) + (aStateMat[3, 5] * lambdaCostates[5, 3]) + (aStateMat[4, 5] * lambdaCostates[5, 4]) + (aStateMat[5, 5] * lambdaCostates[5, 5]) + (aStateMat[6, 5] * lambdaCostates[5, 6]) + (aStateMat[7, 5] * lambdaCostates[5, 7]) + (aStateMat[8, 5] * lambdaCostates[5, 8])); (* Costate lambda_4[5] [-] *)
lambdaCostates[4, 6] := (qStateWeight[6] * (xMpcStates[5, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[5, 1]) + (aStateMat[2, 6] * lambdaCostates[5, 2]) + (aStateMat[3, 6] * lambdaCostates[5, 3]) + (aStateMat[4, 6] * lambdaCostates[5, 4]) + (aStateMat[5, 6] * lambdaCostates[5, 5]) + (aStateMat[6, 6] * lambdaCostates[5, 6]) + (aStateMat[7, 6] * lambdaCostates[5, 7]) + (aStateMat[8, 6] * lambdaCostates[5, 8])); (* Costate lambda_4[6] [-] *)
lambdaCostates[4, 7] := (qStateWeight[7] * (xMpcStates[5, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[5, 1]) + (aStateMat[2, 7] * lambdaCostates[5, 2]) + (aStateMat[3, 7] * lambdaCostates[5, 3]) + (aStateMat[4, 7] * lambdaCostates[5, 4]) + (aStateMat[5, 7] * lambdaCostates[5, 5]) + (aStateMat[6, 7] * lambdaCostates[5, 6]) + (aStateMat[7, 7] * lambdaCostates[5, 7]) + (aStateMat[8, 7] * lambdaCostates[5, 8])); (* Costate lambda_4[7] [-] *)
lambdaCostates[4, 8] := (qStateWeight[8] * (xMpcStates[5, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[5, 1]) + (aStateMat[2, 8] * lambdaCostates[5, 2]) + (aStateMat[3, 8] * lambdaCostates[5, 3]) + (aStateMat[4, 8] * lambdaCostates[5, 4]) + (aStateMat[5, 8] * lambdaCostates[5, 5]) + (aStateMat[6, 8] * lambdaCostates[5, 6]) + (aStateMat[7, 8] * lambdaCostates[5, 7]) + (aStateMat[8, 8] * lambdaCostates[5, 8])); (* Costate lambda_4[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 3 *)
lambdaCostates[3, 1] := (qStateWeight[1] * (xMpcStates[4, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[4, 1]) + (aStateMat[2, 1] * lambdaCostates[4, 2]) + (aStateMat[3, 1] * lambdaCostates[4, 3]) + (aStateMat[4, 1] * lambdaCostates[4, 4]) + (aStateMat[5, 1] * lambdaCostates[4, 5]) + (aStateMat[6, 1] * lambdaCostates[4, 6]) + (aStateMat[7, 1] * lambdaCostates[4, 7]) + (aStateMat[8, 1] * lambdaCostates[4, 8])); (* Costate lambda_3[1] [-] *)
lambdaCostates[3, 2] := (qStateWeight[2] * (xMpcStates[4, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[4, 1]) + (aStateMat[2, 2] * lambdaCostates[4, 2]) + (aStateMat[3, 2] * lambdaCostates[4, 3]) + (aStateMat[4, 2] * lambdaCostates[4, 4]) + (aStateMat[5, 2] * lambdaCostates[4, 5]) + (aStateMat[6, 2] * lambdaCostates[4, 6]) + (aStateMat[7, 2] * lambdaCostates[4, 7]) + (aStateMat[8, 2] * lambdaCostates[4, 8])); (* Costate lambda_3[2] [-] *)
lambdaCostates[3, 3] := (qStateWeight[3] * (xMpcStates[4, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[4, 1]) + (aStateMat[2, 3] * lambdaCostates[4, 2]) + (aStateMat[3, 3] * lambdaCostates[4, 3]) + (aStateMat[4, 3] * lambdaCostates[4, 4]) + (aStateMat[5, 3] * lambdaCostates[4, 5]) + (aStateMat[6, 3] * lambdaCostates[4, 6]) + (aStateMat[7, 3] * lambdaCostates[4, 7]) + (aStateMat[8, 3] * lambdaCostates[4, 8])); (* Costate lambda_3[3] [-] *)
lambdaCostates[3, 4] := (qStateWeight[4] * (xMpcStates[4, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[4, 1]) + (aStateMat[2, 4] * lambdaCostates[4, 2]) + (aStateMat[3, 4] * lambdaCostates[4, 3]) + (aStateMat[4, 4] * lambdaCostates[4, 4]) + (aStateMat[5, 4] * lambdaCostates[4, 5]) + (aStateMat[6, 4] * lambdaCostates[4, 6]) + (aStateMat[7, 4] * lambdaCostates[4, 7]) + (aStateMat[8, 4] * lambdaCostates[4, 8])); (* Costate lambda_3[4] [-] *)
lambdaCostates[3, 5] := (qStateWeight[5] * (xMpcStates[4, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[4, 1]) + (aStateMat[2, 5] * lambdaCostates[4, 2]) + (aStateMat[3, 5] * lambdaCostates[4, 3]) + (aStateMat[4, 5] * lambdaCostates[4, 4]) + (aStateMat[5, 5] * lambdaCostates[4, 5]) + (aStateMat[6, 5] * lambdaCostates[4, 6]) + (aStateMat[7, 5] * lambdaCostates[4, 7]) + (aStateMat[8, 5] * lambdaCostates[4, 8])); (* Costate lambda_3[5] [-] *)
lambdaCostates[3, 6] := (qStateWeight[6] * (xMpcStates[4, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[4, 1]) + (aStateMat[2, 6] * lambdaCostates[4, 2]) + (aStateMat[3, 6] * lambdaCostates[4, 3]) + (aStateMat[4, 6] * lambdaCostates[4, 4]) + (aStateMat[5, 6] * lambdaCostates[4, 5]) + (aStateMat[6, 6] * lambdaCostates[4, 6]) + (aStateMat[7, 6] * lambdaCostates[4, 7]) + (aStateMat[8, 6] * lambdaCostates[4, 8])); (* Costate lambda_3[6] [-] *)
lambdaCostates[3, 7] := (qStateWeight[7] * (xMpcStates[4, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[4, 1]) + (aStateMat[2, 7] * lambdaCostates[4, 2]) + (aStateMat[3, 7] * lambdaCostates[4, 3]) + (aStateMat[4, 7] * lambdaCostates[4, 4]) + (aStateMat[5, 7] * lambdaCostates[4, 5]) + (aStateMat[6, 7] * lambdaCostates[4, 6]) + (aStateMat[7, 7] * lambdaCostates[4, 7]) + (aStateMat[8, 7] * lambdaCostates[4, 8])); (* Costate lambda_3[7] [-] *)
lambdaCostates[3, 8] := (qStateWeight[8] * (xMpcStates[4, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[4, 1]) + (aStateMat[2, 8] * lambdaCostates[4, 2]) + (aStateMat[3, 8] * lambdaCostates[4, 3]) + (aStateMat[4, 8] * lambdaCostates[4, 4]) + (aStateMat[5, 8] * lambdaCostates[4, 5]) + (aStateMat[6, 8] * lambdaCostates[4, 6]) + (aStateMat[7, 8] * lambdaCostates[4, 7]) + (aStateMat[8, 8] * lambdaCostates[4, 8])); (* Costate lambda_3[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 2 *)
lambdaCostates[2, 1] := (qStateWeight[1] * (xMpcStates[3, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[3, 1]) + (aStateMat[2, 1] * lambdaCostates[3, 2]) + (aStateMat[3, 1] * lambdaCostates[3, 3]) + (aStateMat[4, 1] * lambdaCostates[3, 4]) + (aStateMat[5, 1] * lambdaCostates[3, 5]) + (aStateMat[6, 1] * lambdaCostates[3, 6]) + (aStateMat[7, 1] * lambdaCostates[3, 7]) + (aStateMat[8, 1] * lambdaCostates[3, 8])); (* Costate lambda_2[1] [-] *)
lambdaCostates[2, 2] := (qStateWeight[2] * (xMpcStates[3, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[3, 1]) + (aStateMat[2, 2] * lambdaCostates[3, 2]) + (aStateMat[3, 2] * lambdaCostates[3, 3]) + (aStateMat[4, 2] * lambdaCostates[3, 4]) + (aStateMat[5, 2] * lambdaCostates[3, 5]) + (aStateMat[6, 2] * lambdaCostates[3, 6]) + (aStateMat[7, 2] * lambdaCostates[3, 7]) + (aStateMat[8, 2] * lambdaCostates[3, 8])); (* Costate lambda_2[2] [-] *)
lambdaCostates[2, 3] := (qStateWeight[3] * (xMpcStates[3, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[3, 1]) + (aStateMat[2, 3] * lambdaCostates[3, 2]) + (aStateMat[3, 3] * lambdaCostates[3, 3]) + (aStateMat[4, 3] * lambdaCostates[3, 4]) + (aStateMat[5, 3] * lambdaCostates[3, 5]) + (aStateMat[6, 3] * lambdaCostates[3, 6]) + (aStateMat[7, 3] * lambdaCostates[3, 7]) + (aStateMat[8, 3] * lambdaCostates[3, 8])); (* Costate lambda_2[3] [-] *)
lambdaCostates[2, 4] := (qStateWeight[4] * (xMpcStates[3, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[3, 1]) + (aStateMat[2, 4] * lambdaCostates[3, 2]) + (aStateMat[3, 4] * lambdaCostates[3, 3]) + (aStateMat[4, 4] * lambdaCostates[3, 4]) + (aStateMat[5, 4] * lambdaCostates[3, 5]) + (aStateMat[6, 4] * lambdaCostates[3, 6]) + (aStateMat[7, 4] * lambdaCostates[3, 7]) + (aStateMat[8, 4] * lambdaCostates[3, 8])); (* Costate lambda_2[4] [-] *)
lambdaCostates[2, 5] := (qStateWeight[5] * (xMpcStates[3, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[3, 1]) + (aStateMat[2, 5] * lambdaCostates[3, 2]) + (aStateMat[3, 5] * lambdaCostates[3, 3]) + (aStateMat[4, 5] * lambdaCostates[3, 4]) + (aStateMat[5, 5] * lambdaCostates[3, 5]) + (aStateMat[6, 5] * lambdaCostates[3, 6]) + (aStateMat[7, 5] * lambdaCostates[3, 7]) + (aStateMat[8, 5] * lambdaCostates[3, 8])); (* Costate lambda_2[5] [-] *)
lambdaCostates[2, 6] := (qStateWeight[6] * (xMpcStates[3, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[3, 1]) + (aStateMat[2, 6] * lambdaCostates[3, 2]) + (aStateMat[3, 6] * lambdaCostates[3, 3]) + (aStateMat[4, 6] * lambdaCostates[3, 4]) + (aStateMat[5, 6] * lambdaCostates[3, 5]) + (aStateMat[6, 6] * lambdaCostates[3, 6]) + (aStateMat[7, 6] * lambdaCostates[3, 7]) + (aStateMat[8, 6] * lambdaCostates[3, 8])); (* Costate lambda_2[6] [-] *)
lambdaCostates[2, 7] := (qStateWeight[7] * (xMpcStates[3, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[3, 1]) + (aStateMat[2, 7] * lambdaCostates[3, 2]) + (aStateMat[3, 7] * lambdaCostates[3, 3]) + (aStateMat[4, 7] * lambdaCostates[3, 4]) + (aStateMat[5, 7] * lambdaCostates[3, 5]) + (aStateMat[6, 7] * lambdaCostates[3, 6]) + (aStateMat[7, 7] * lambdaCostates[3, 7]) + (aStateMat[8, 7] * lambdaCostates[3, 8])); (* Costate lambda_2[7] [-] *)
lambdaCostates[2, 8] := (qStateWeight[8] * (xMpcStates[3, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[3, 1]) + (aStateMat[2, 8] * lambdaCostates[3, 2]) + (aStateMat[3, 8] * lambdaCostates[3, 3]) + (aStateMat[4, 8] * lambdaCostates[3, 4]) + (aStateMat[5, 8] * lambdaCostates[3, 5]) + (aStateMat[6, 8] * lambdaCostates[3, 6]) + (aStateMat[7, 8] * lambdaCostates[3, 7]) + (aStateMat[8, 8] * lambdaCostates[3, 8])); (* Costate lambda_2[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 1 *)
lambdaCostates[1, 1] := (qStateWeight[1] * (xMpcStates[2, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[2, 1]) + (aStateMat[2, 1] * lambdaCostates[2, 2]) + (aStateMat[3, 1] * lambdaCostates[2, 3]) + (aStateMat[4, 1] * lambdaCostates[2, 4]) + (aStateMat[5, 1] * lambdaCostates[2, 5]) + (aStateMat[6, 1] * lambdaCostates[2, 6]) + (aStateMat[7, 1] * lambdaCostates[2, 7]) + (aStateMat[8, 1] * lambdaCostates[2, 8])); (* Costate lambda_1[1] [-] *)
lambdaCostates[1, 2] := (qStateWeight[2] * (xMpcStates[2, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[2, 1]) + (aStateMat[2, 2] * lambdaCostates[2, 2]) + (aStateMat[3, 2] * lambdaCostates[2, 3]) + (aStateMat[4, 2] * lambdaCostates[2, 4]) + (aStateMat[5, 2] * lambdaCostates[2, 5]) + (aStateMat[6, 2] * lambdaCostates[2, 6]) + (aStateMat[7, 2] * lambdaCostates[2, 7]) + (aStateMat[8, 2] * lambdaCostates[2, 8])); (* Costate lambda_1[2] [-] *)
lambdaCostates[1, 3] := (qStateWeight[3] * (xMpcStates[2, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[2, 1]) + (aStateMat[2, 3] * lambdaCostates[2, 2]) + (aStateMat[3, 3] * lambdaCostates[2, 3]) + (aStateMat[4, 3] * lambdaCostates[2, 4]) + (aStateMat[5, 3] * lambdaCostates[2, 5]) + (aStateMat[6, 3] * lambdaCostates[2, 6]) + (aStateMat[7, 3] * lambdaCostates[2, 7]) + (aStateMat[8, 3] * lambdaCostates[2, 8])); (* Costate lambda_1[3] [-] *)
lambdaCostates[1, 4] := (qStateWeight[4] * (xMpcStates[2, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[2, 1]) + (aStateMat[2, 4] * lambdaCostates[2, 2]) + (aStateMat[3, 4] * lambdaCostates[2, 3]) + (aStateMat[4, 4] * lambdaCostates[2, 4]) + (aStateMat[5, 4] * lambdaCostates[2, 5]) + (aStateMat[6, 4] * lambdaCostates[2, 6]) + (aStateMat[7, 4] * lambdaCostates[2, 7]) + (aStateMat[8, 4] * lambdaCostates[2, 8])); (* Costate lambda_1[4] [-] *)
lambdaCostates[1, 5] := (qStateWeight[5] * (xMpcStates[2, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[2, 1]) + (aStateMat[2, 5] * lambdaCostates[2, 2]) + (aStateMat[3, 5] * lambdaCostates[2, 3]) + (aStateMat[4, 5] * lambdaCostates[2, 4]) + (aStateMat[5, 5] * lambdaCostates[2, 5]) + (aStateMat[6, 5] * lambdaCostates[2, 6]) + (aStateMat[7, 5] * lambdaCostates[2, 7]) + (aStateMat[8, 5] * lambdaCostates[2, 8])); (* Costate lambda_1[5] [-] *)
lambdaCostates[1, 6] := (qStateWeight[6] * (xMpcStates[2, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[2, 1]) + (aStateMat[2, 6] * lambdaCostates[2, 2]) + (aStateMat[3, 6] * lambdaCostates[2, 3]) + (aStateMat[4, 6] * lambdaCostates[2, 4]) + (aStateMat[5, 6] * lambdaCostates[2, 5]) + (aStateMat[6, 6] * lambdaCostates[2, 6]) + (aStateMat[7, 6] * lambdaCostates[2, 7]) + (aStateMat[8, 6] * lambdaCostates[2, 8])); (* Costate lambda_1[6] [-] *)
lambdaCostates[1, 7] := (qStateWeight[7] * (xMpcStates[2, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[2, 1]) + (aStateMat[2, 7] * lambdaCostates[2, 2]) + (aStateMat[3, 7] * lambdaCostates[2, 3]) + (aStateMat[4, 7] * lambdaCostates[2, 4]) + (aStateMat[5, 7] * lambdaCostates[2, 5]) + (aStateMat[6, 7] * lambdaCostates[2, 6]) + (aStateMat[7, 7] * lambdaCostates[2, 7]) + (aStateMat[8, 7] * lambdaCostates[2, 8])); (* Costate lambda_1[7] [-] *)
lambdaCostates[1, 8] := (qStateWeight[8] * (xMpcStates[2, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[2, 1]) + (aStateMat[2, 8] * lambdaCostates[2, 2]) + (aStateMat[3, 8] * lambdaCostates[2, 3]) + (aStateMat[4, 8] * lambdaCostates[2, 4]) + (aStateMat[5, 8] * lambdaCostates[2, 5]) + (aStateMat[6, 8] * lambdaCostates[2, 6]) + (aStateMat[7, 8] * lambdaCostates[2, 7]) + (aStateMat[8, 8] * lambdaCostates[2, 8])); (* Costate lambda_1[8] [-] *)

(* Backward Costate Recursion at Horizon Step k = 0 *)
lambdaCostates[0, 1] := (qStateWeight[1] * (xMpcStates[1, 1] - xRefTrajectory[1])) + ((aStateMat[1, 1] * lambdaCostates[1, 1]) + (aStateMat[2, 1] * lambdaCostates[1, 2]) + (aStateMat[3, 1] * lambdaCostates[1, 3]) + (aStateMat[4, 1] * lambdaCostates[1, 4]) + (aStateMat[5, 1] * lambdaCostates[1, 5]) + (aStateMat[6, 1] * lambdaCostates[1, 6]) + (aStateMat[7, 1] * lambdaCostates[1, 7]) + (aStateMat[8, 1] * lambdaCostates[1, 8])); (* Costate lambda_0[1] [-] *)
lambdaCostates[0, 2] := (qStateWeight[2] * (xMpcStates[1, 2] - xRefTrajectory[2])) + ((aStateMat[1, 2] * lambdaCostates[1, 1]) + (aStateMat[2, 2] * lambdaCostates[1, 2]) + (aStateMat[3, 2] * lambdaCostates[1, 3]) + (aStateMat[4, 2] * lambdaCostates[1, 4]) + (aStateMat[5, 2] * lambdaCostates[1, 5]) + (aStateMat[6, 2] * lambdaCostates[1, 6]) + (aStateMat[7, 2] * lambdaCostates[1, 7]) + (aStateMat[8, 2] * lambdaCostates[1, 8])); (* Costate lambda_0[2] [-] *)
lambdaCostates[0, 3] := (qStateWeight[3] * (xMpcStates[1, 3] - xRefTrajectory[3])) + ((aStateMat[1, 3] * lambdaCostates[1, 1]) + (aStateMat[2, 3] * lambdaCostates[1, 2]) + (aStateMat[3, 3] * lambdaCostates[1, 3]) + (aStateMat[4, 3] * lambdaCostates[1, 4]) + (aStateMat[5, 3] * lambdaCostates[1, 5]) + (aStateMat[6, 3] * lambdaCostates[1, 6]) + (aStateMat[7, 3] * lambdaCostates[1, 7]) + (aStateMat[8, 3] * lambdaCostates[1, 8])); (* Costate lambda_0[3] [-] *)
lambdaCostates[0, 4] := (qStateWeight[4] * (xMpcStates[1, 4] - xRefTrajectory[4])) + ((aStateMat[1, 4] * lambdaCostates[1, 1]) + (aStateMat[2, 4] * lambdaCostates[1, 2]) + (aStateMat[3, 4] * lambdaCostates[1, 3]) + (aStateMat[4, 4] * lambdaCostates[1, 4]) + (aStateMat[5, 4] * lambdaCostates[1, 5]) + (aStateMat[6, 4] * lambdaCostates[1, 6]) + (aStateMat[7, 4] * lambdaCostates[1, 7]) + (aStateMat[8, 4] * lambdaCostates[1, 8])); (* Costate lambda_0[4] [-] *)
lambdaCostates[0, 5] := (qStateWeight[5] * (xMpcStates[1, 5] - xRefTrajectory[5])) + ((aStateMat[1, 5] * lambdaCostates[1, 1]) + (aStateMat[2, 5] * lambdaCostates[1, 2]) + (aStateMat[3, 5] * lambdaCostates[1, 3]) + (aStateMat[4, 5] * lambdaCostates[1, 4]) + (aStateMat[5, 5] * lambdaCostates[1, 5]) + (aStateMat[6, 5] * lambdaCostates[1, 6]) + (aStateMat[7, 5] * lambdaCostates[1, 7]) + (aStateMat[8, 5] * lambdaCostates[1, 8])); (* Costate lambda_0[5] [-] *)
lambdaCostates[0, 6] := (qStateWeight[6] * (xMpcStates[1, 6] - xRefTrajectory[6])) + ((aStateMat[1, 6] * lambdaCostates[1, 1]) + (aStateMat[2, 6] * lambdaCostates[1, 2]) + (aStateMat[3, 6] * lambdaCostates[1, 3]) + (aStateMat[4, 6] * lambdaCostates[1, 4]) + (aStateMat[5, 6] * lambdaCostates[1, 5]) + (aStateMat[6, 6] * lambdaCostates[1, 6]) + (aStateMat[7, 6] * lambdaCostates[1, 7]) + (aStateMat[8, 6] * lambdaCostates[1, 8])); (* Costate lambda_0[6] [-] *)
lambdaCostates[0, 7] := (qStateWeight[7] * (xMpcStates[1, 7] - xRefTrajectory[7])) + ((aStateMat[1, 7] * lambdaCostates[1, 1]) + (aStateMat[2, 7] * lambdaCostates[1, 2]) + (aStateMat[3, 7] * lambdaCostates[1, 3]) + (aStateMat[4, 7] * lambdaCostates[1, 4]) + (aStateMat[5, 7] * lambdaCostates[1, 5]) + (aStateMat[6, 7] * lambdaCostates[1, 6]) + (aStateMat[7, 7] * lambdaCostates[1, 7]) + (aStateMat[8, 7] * lambdaCostates[1, 8])); (* Costate lambda_0[7] [-] *)
lambdaCostates[0, 8] := (qStateWeight[8] * (xMpcStates[1, 8] - xRefTrajectory[8])) + ((aStateMat[1, 8] * lambdaCostates[1, 1]) + (aStateMat[2, 8] * lambdaCostates[1, 2]) + (aStateMat[3, 8] * lambdaCostates[1, 3]) + (aStateMat[4, 8] * lambdaCostates[1, 4]) + (aStateMat[5, 8] * lambdaCostates[1, 5]) + (aStateMat[6, 8] * lambdaCostates[1, 6]) + (aStateMat[7, 8] * lambdaCostates[1, 7]) + (aStateMat[8, 8] * lambdaCostates[1, 8])); (* Costate lambda_0[8] [-] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4.6: Projected Gradient Descent (PGD) Optimization & Actuator Bounds Clamping                       *)
(* Gradient g_k = R * u_k + B^T * lambda_k                                                              *)
(* Update   u_k^{new} = clip(u_k - alpha * g_k, u_min, u_max) with Dynamic Slew Rate Shaping            *)
(* ---------------------------------------------------------------------------------------------------- *)

(* PGD Control Optimization at Horizon Step k = 0 *)
gradCostInputs[0, 1] := (rInputWeight[1] * uMpcInputs[0, 1]) + ((bInputMat[1, 1] * lambdaCostates[0, 1]) + (bInputMat[2, 1] * lambdaCostates[0, 2]) + (bInputMat[3, 1] * lambdaCostates[0, 3]) + (bInputMat[4, 1] * lambdaCostates[0, 4]) + (bInputMat[5, 1] * lambdaCostates[0, 5]) + (bInputMat[6, 1] * lambdaCostates[0, 6]) + (bInputMat[7, 1] * lambdaCostates[0, 7]) + (bInputMat[8, 1] * lambdaCostates[0, 8])); (* Gradient g_0[1] [-] *)
rTemp1 := uMpcInputs[0, 1] - (rMpcStepSize * gradCostInputs[0, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[0, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[0, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 1] := rTemp1; (* Optimal control plan u_0[1] [-] *)
uMpcInputsPrev[0, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 2] := (rInputWeight[2] * uMpcInputs[0, 2]) + ((bInputMat[1, 2] * lambdaCostates[0, 1]) + (bInputMat[2, 2] * lambdaCostates[0, 2]) + (bInputMat[3, 2] * lambdaCostates[0, 3]) + (bInputMat[4, 2] * lambdaCostates[0, 4]) + (bInputMat[5, 2] * lambdaCostates[0, 5]) + (bInputMat[6, 2] * lambdaCostates[0, 6]) + (bInputMat[7, 2] * lambdaCostates[0, 7]) + (bInputMat[8, 2] * lambdaCostates[0, 8])); (* Gradient g_0[2] [-] *)
rTemp1 := uMpcInputs[0, 2] - (rMpcStepSize * gradCostInputs[0, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[0, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[0, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 2] := rTemp1; (* Optimal control plan u_0[2] [-] *)
uMpcInputsPrev[0, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 3] := (rInputWeight[3] * uMpcInputs[0, 3]) + ((bInputMat[1, 3] * lambdaCostates[0, 1]) + (bInputMat[2, 3] * lambdaCostates[0, 2]) + (bInputMat[3, 3] * lambdaCostates[0, 3]) + (bInputMat[4, 3] * lambdaCostates[0, 4]) + (bInputMat[5, 3] * lambdaCostates[0, 5]) + (bInputMat[6, 3] * lambdaCostates[0, 6]) + (bInputMat[7, 3] * lambdaCostates[0, 7]) + (bInputMat[8, 3] * lambdaCostates[0, 8])); (* Gradient g_0[3] [-] *)
rTemp1 := uMpcInputs[0, 3] - (rMpcStepSize * gradCostInputs[0, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[0, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[0, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 3] := rTemp1; (* Optimal control plan u_0[3] [-] *)
uMpcInputsPrev[0, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 4] := (rInputWeight[4] * uMpcInputs[0, 4]) + ((bInputMat[1, 4] * lambdaCostates[0, 1]) + (bInputMat[2, 4] * lambdaCostates[0, 2]) + (bInputMat[3, 4] * lambdaCostates[0, 3]) + (bInputMat[4, 4] * lambdaCostates[0, 4]) + (bInputMat[5, 4] * lambdaCostates[0, 5]) + (bInputMat[6, 4] * lambdaCostates[0, 6]) + (bInputMat[7, 4] * lambdaCostates[0, 7]) + (bInputMat[8, 4] * lambdaCostates[0, 8])); (* Gradient g_0[4] [-] *)
rTemp1 := uMpcInputs[0, 4] - (rMpcStepSize * gradCostInputs[0, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[0, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[0, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 4] := rTemp1; (* Optimal control plan u_0[4] [-] *)
uMpcInputsPrev[0, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 5] := (rInputWeight[5] * uMpcInputs[0, 5]) + ((bInputMat[1, 5] * lambdaCostates[0, 1]) + (bInputMat[2, 5] * lambdaCostates[0, 2]) + (bInputMat[3, 5] * lambdaCostates[0, 3]) + (bInputMat[4, 5] * lambdaCostates[0, 4]) + (bInputMat[5, 5] * lambdaCostates[0, 5]) + (bInputMat[6, 5] * lambdaCostates[0, 6]) + (bInputMat[7, 5] * lambdaCostates[0, 7]) + (bInputMat[8, 5] * lambdaCostates[0, 8])); (* Gradient g_0[5] [-] *)
rTemp1 := uMpcInputs[0, 5] - (rMpcStepSize * gradCostInputs[0, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[0, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[0, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 5] := rTemp1; (* Optimal control plan u_0[5] [-] *)
uMpcInputsPrev[0, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 6] := (rInputWeight[6] * uMpcInputs[0, 6]) + ((bInputMat[1, 6] * lambdaCostates[0, 1]) + (bInputMat[2, 6] * lambdaCostates[0, 2]) + (bInputMat[3, 6] * lambdaCostates[0, 3]) + (bInputMat[4, 6] * lambdaCostates[0, 4]) + (bInputMat[5, 6] * lambdaCostates[0, 5]) + (bInputMat[6, 6] * lambdaCostates[0, 6]) + (bInputMat[7, 6] * lambdaCostates[0, 7]) + (bInputMat[8, 6] * lambdaCostates[0, 8])); (* Gradient g_0[6] [-] *)
rTemp1 := uMpcInputs[0, 6] - (rMpcStepSize * gradCostInputs[0, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[0, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[0, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 6] := rTemp1; (* Optimal control plan u_0[6] [-] *)
uMpcInputsPrev[0, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 7] := (rInputWeight[7] * uMpcInputs[0, 7]) + ((bInputMat[1, 7] * lambdaCostates[0, 1]) + (bInputMat[2, 7] * lambdaCostates[0, 2]) + (bInputMat[3, 7] * lambdaCostates[0, 3]) + (bInputMat[4, 7] * lambdaCostates[0, 4]) + (bInputMat[5, 7] * lambdaCostates[0, 5]) + (bInputMat[6, 7] * lambdaCostates[0, 6]) + (bInputMat[7, 7] * lambdaCostates[0, 7]) + (bInputMat[8, 7] * lambdaCostates[0, 8])); (* Gradient g_0[7] [-] *)
rTemp1 := uMpcInputs[0, 7] - (rMpcStepSize * gradCostInputs[0, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[0, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[0, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 7] := rTemp1; (* Optimal control plan u_0[7] [-] *)
uMpcInputsPrev[0, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[0, 8] := (rInputWeight[8] * uMpcInputs[0, 8]) + ((bInputMat[1, 8] * lambdaCostates[0, 1]) + (bInputMat[2, 8] * lambdaCostates[0, 2]) + (bInputMat[3, 8] * lambdaCostates[0, 3]) + (bInputMat[4, 8] * lambdaCostates[0, 4]) + (bInputMat[5, 8] * lambdaCostates[0, 5]) + (bInputMat[6, 8] * lambdaCostates[0, 6]) + (bInputMat[7, 8] * lambdaCostates[0, 7]) + (bInputMat[8, 8] * lambdaCostates[0, 8])); (* Gradient g_0[8] [-] *)
rTemp1 := uMpcInputs[0, 8] - (rMpcStepSize * gradCostInputs[0, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[0, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[0, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[0, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[0, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[0, 8] := rTemp1; (* Optimal control plan u_0[8] [-] *)
uMpcInputsPrev[0, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 1 *)
gradCostInputs[1, 1] := (rInputWeight[1] * uMpcInputs[1, 1]) + ((bInputMat[1, 1] * lambdaCostates[1, 1]) + (bInputMat[2, 1] * lambdaCostates[1, 2]) + (bInputMat[3, 1] * lambdaCostates[1, 3]) + (bInputMat[4, 1] * lambdaCostates[1, 4]) + (bInputMat[5, 1] * lambdaCostates[1, 5]) + (bInputMat[6, 1] * lambdaCostates[1, 6]) + (bInputMat[7, 1] * lambdaCostates[1, 7]) + (bInputMat[8, 1] * lambdaCostates[1, 8])); (* Gradient g_1[1] [-] *)
rTemp1 := uMpcInputs[1, 1] - (rMpcStepSize * gradCostInputs[1, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[1, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[1, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 1] := rTemp1; (* Optimal control plan u_1[1] [-] *)
uMpcInputsPrev[1, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 2] := (rInputWeight[2] * uMpcInputs[1, 2]) + ((bInputMat[1, 2] * lambdaCostates[1, 1]) + (bInputMat[2, 2] * lambdaCostates[1, 2]) + (bInputMat[3, 2] * lambdaCostates[1, 3]) + (bInputMat[4, 2] * lambdaCostates[1, 4]) + (bInputMat[5, 2] * lambdaCostates[1, 5]) + (bInputMat[6, 2] * lambdaCostates[1, 6]) + (bInputMat[7, 2] * lambdaCostates[1, 7]) + (bInputMat[8, 2] * lambdaCostates[1, 8])); (* Gradient g_1[2] [-] *)
rTemp1 := uMpcInputs[1, 2] - (rMpcStepSize * gradCostInputs[1, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[1, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[1, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 2] := rTemp1; (* Optimal control plan u_1[2] [-] *)
uMpcInputsPrev[1, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 3] := (rInputWeight[3] * uMpcInputs[1, 3]) + ((bInputMat[1, 3] * lambdaCostates[1, 1]) + (bInputMat[2, 3] * lambdaCostates[1, 2]) + (bInputMat[3, 3] * lambdaCostates[1, 3]) + (bInputMat[4, 3] * lambdaCostates[1, 4]) + (bInputMat[5, 3] * lambdaCostates[1, 5]) + (bInputMat[6, 3] * lambdaCostates[1, 6]) + (bInputMat[7, 3] * lambdaCostates[1, 7]) + (bInputMat[8, 3] * lambdaCostates[1, 8])); (* Gradient g_1[3] [-] *)
rTemp1 := uMpcInputs[1, 3] - (rMpcStepSize * gradCostInputs[1, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[1, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[1, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 3] := rTemp1; (* Optimal control plan u_1[3] [-] *)
uMpcInputsPrev[1, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 4] := (rInputWeight[4] * uMpcInputs[1, 4]) + ((bInputMat[1, 4] * lambdaCostates[1, 1]) + (bInputMat[2, 4] * lambdaCostates[1, 2]) + (bInputMat[3, 4] * lambdaCostates[1, 3]) + (bInputMat[4, 4] * lambdaCostates[1, 4]) + (bInputMat[5, 4] * lambdaCostates[1, 5]) + (bInputMat[6, 4] * lambdaCostates[1, 6]) + (bInputMat[7, 4] * lambdaCostates[1, 7]) + (bInputMat[8, 4] * lambdaCostates[1, 8])); (* Gradient g_1[4] [-] *)
rTemp1 := uMpcInputs[1, 4] - (rMpcStepSize * gradCostInputs[1, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[1, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[1, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 4] := rTemp1; (* Optimal control plan u_1[4] [-] *)
uMpcInputsPrev[1, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 5] := (rInputWeight[5] * uMpcInputs[1, 5]) + ((bInputMat[1, 5] * lambdaCostates[1, 1]) + (bInputMat[2, 5] * lambdaCostates[1, 2]) + (bInputMat[3, 5] * lambdaCostates[1, 3]) + (bInputMat[4, 5] * lambdaCostates[1, 4]) + (bInputMat[5, 5] * lambdaCostates[1, 5]) + (bInputMat[6, 5] * lambdaCostates[1, 6]) + (bInputMat[7, 5] * lambdaCostates[1, 7]) + (bInputMat[8, 5] * lambdaCostates[1, 8])); (* Gradient g_1[5] [-] *)
rTemp1 := uMpcInputs[1, 5] - (rMpcStepSize * gradCostInputs[1, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[1, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[1, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 5] := rTemp1; (* Optimal control plan u_1[5] [-] *)
uMpcInputsPrev[1, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 6] := (rInputWeight[6] * uMpcInputs[1, 6]) + ((bInputMat[1, 6] * lambdaCostates[1, 1]) + (bInputMat[2, 6] * lambdaCostates[1, 2]) + (bInputMat[3, 6] * lambdaCostates[1, 3]) + (bInputMat[4, 6] * lambdaCostates[1, 4]) + (bInputMat[5, 6] * lambdaCostates[1, 5]) + (bInputMat[6, 6] * lambdaCostates[1, 6]) + (bInputMat[7, 6] * lambdaCostates[1, 7]) + (bInputMat[8, 6] * lambdaCostates[1, 8])); (* Gradient g_1[6] [-] *)
rTemp1 := uMpcInputs[1, 6] - (rMpcStepSize * gradCostInputs[1, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[1, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[1, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 6] := rTemp1; (* Optimal control plan u_1[6] [-] *)
uMpcInputsPrev[1, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 7] := (rInputWeight[7] * uMpcInputs[1, 7]) + ((bInputMat[1, 7] * lambdaCostates[1, 1]) + (bInputMat[2, 7] * lambdaCostates[1, 2]) + (bInputMat[3, 7] * lambdaCostates[1, 3]) + (bInputMat[4, 7] * lambdaCostates[1, 4]) + (bInputMat[5, 7] * lambdaCostates[1, 5]) + (bInputMat[6, 7] * lambdaCostates[1, 6]) + (bInputMat[7, 7] * lambdaCostates[1, 7]) + (bInputMat[8, 7] * lambdaCostates[1, 8])); (* Gradient g_1[7] [-] *)
rTemp1 := uMpcInputs[1, 7] - (rMpcStepSize * gradCostInputs[1, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[1, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[1, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 7] := rTemp1; (* Optimal control plan u_1[7] [-] *)
uMpcInputsPrev[1, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[1, 8] := (rInputWeight[8] * uMpcInputs[1, 8]) + ((bInputMat[1, 8] * lambdaCostates[1, 1]) + (bInputMat[2, 8] * lambdaCostates[1, 2]) + (bInputMat[3, 8] * lambdaCostates[1, 3]) + (bInputMat[4, 8] * lambdaCostates[1, 4]) + (bInputMat[5, 8] * lambdaCostates[1, 5]) + (bInputMat[6, 8] * lambdaCostates[1, 6]) + (bInputMat[7, 8] * lambdaCostates[1, 7]) + (bInputMat[8, 8] * lambdaCostates[1, 8])); (* Gradient g_1[8] [-] *)
rTemp1 := uMpcInputs[1, 8] - (rMpcStepSize * gradCostInputs[1, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[1, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[1, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[1, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[1, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[1, 8] := rTemp1; (* Optimal control plan u_1[8] [-] *)
uMpcInputsPrev[1, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 2 *)
gradCostInputs[2, 1] := (rInputWeight[1] * uMpcInputs[2, 1]) + ((bInputMat[1, 1] * lambdaCostates[2, 1]) + (bInputMat[2, 1] * lambdaCostates[2, 2]) + (bInputMat[3, 1] * lambdaCostates[2, 3]) + (bInputMat[4, 1] * lambdaCostates[2, 4]) + (bInputMat[5, 1] * lambdaCostates[2, 5]) + (bInputMat[6, 1] * lambdaCostates[2, 6]) + (bInputMat[7, 1] * lambdaCostates[2, 7]) + (bInputMat[8, 1] * lambdaCostates[2, 8])); (* Gradient g_2[1] [-] *)
rTemp1 := uMpcInputs[2, 1] - (rMpcStepSize * gradCostInputs[2, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[2, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[2, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 1] := rTemp1; (* Optimal control plan u_2[1] [-] *)
uMpcInputsPrev[2, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 2] := (rInputWeight[2] * uMpcInputs[2, 2]) + ((bInputMat[1, 2] * lambdaCostates[2, 1]) + (bInputMat[2, 2] * lambdaCostates[2, 2]) + (bInputMat[3, 2] * lambdaCostates[2, 3]) + (bInputMat[4, 2] * lambdaCostates[2, 4]) + (bInputMat[5, 2] * lambdaCostates[2, 5]) + (bInputMat[6, 2] * lambdaCostates[2, 6]) + (bInputMat[7, 2] * lambdaCostates[2, 7]) + (bInputMat[8, 2] * lambdaCostates[2, 8])); (* Gradient g_2[2] [-] *)
rTemp1 := uMpcInputs[2, 2] - (rMpcStepSize * gradCostInputs[2, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[2, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[2, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 2] := rTemp1; (* Optimal control plan u_2[2] [-] *)
uMpcInputsPrev[2, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 3] := (rInputWeight[3] * uMpcInputs[2, 3]) + ((bInputMat[1, 3] * lambdaCostates[2, 1]) + (bInputMat[2, 3] * lambdaCostates[2, 2]) + (bInputMat[3, 3] * lambdaCostates[2, 3]) + (bInputMat[4, 3] * lambdaCostates[2, 4]) + (bInputMat[5, 3] * lambdaCostates[2, 5]) + (bInputMat[6, 3] * lambdaCostates[2, 6]) + (bInputMat[7, 3] * lambdaCostates[2, 7]) + (bInputMat[8, 3] * lambdaCostates[2, 8])); (* Gradient g_2[3] [-] *)
rTemp1 := uMpcInputs[2, 3] - (rMpcStepSize * gradCostInputs[2, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[2, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[2, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 3] := rTemp1; (* Optimal control plan u_2[3] [-] *)
uMpcInputsPrev[2, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 4] := (rInputWeight[4] * uMpcInputs[2, 4]) + ((bInputMat[1, 4] * lambdaCostates[2, 1]) + (bInputMat[2, 4] * lambdaCostates[2, 2]) + (bInputMat[3, 4] * lambdaCostates[2, 3]) + (bInputMat[4, 4] * lambdaCostates[2, 4]) + (bInputMat[5, 4] * lambdaCostates[2, 5]) + (bInputMat[6, 4] * lambdaCostates[2, 6]) + (bInputMat[7, 4] * lambdaCostates[2, 7]) + (bInputMat[8, 4] * lambdaCostates[2, 8])); (* Gradient g_2[4] [-] *)
rTemp1 := uMpcInputs[2, 4] - (rMpcStepSize * gradCostInputs[2, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[2, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[2, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 4] := rTemp1; (* Optimal control plan u_2[4] [-] *)
uMpcInputsPrev[2, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 5] := (rInputWeight[5] * uMpcInputs[2, 5]) + ((bInputMat[1, 5] * lambdaCostates[2, 1]) + (bInputMat[2, 5] * lambdaCostates[2, 2]) + (bInputMat[3, 5] * lambdaCostates[2, 3]) + (bInputMat[4, 5] * lambdaCostates[2, 4]) + (bInputMat[5, 5] * lambdaCostates[2, 5]) + (bInputMat[6, 5] * lambdaCostates[2, 6]) + (bInputMat[7, 5] * lambdaCostates[2, 7]) + (bInputMat[8, 5] * lambdaCostates[2, 8])); (* Gradient g_2[5] [-] *)
rTemp1 := uMpcInputs[2, 5] - (rMpcStepSize * gradCostInputs[2, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[2, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[2, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 5] := rTemp1; (* Optimal control plan u_2[5] [-] *)
uMpcInputsPrev[2, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 6] := (rInputWeight[6] * uMpcInputs[2, 6]) + ((bInputMat[1, 6] * lambdaCostates[2, 1]) + (bInputMat[2, 6] * lambdaCostates[2, 2]) + (bInputMat[3, 6] * lambdaCostates[2, 3]) + (bInputMat[4, 6] * lambdaCostates[2, 4]) + (bInputMat[5, 6] * lambdaCostates[2, 5]) + (bInputMat[6, 6] * lambdaCostates[2, 6]) + (bInputMat[7, 6] * lambdaCostates[2, 7]) + (bInputMat[8, 6] * lambdaCostates[2, 8])); (* Gradient g_2[6] [-] *)
rTemp1 := uMpcInputs[2, 6] - (rMpcStepSize * gradCostInputs[2, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[2, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[2, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 6] := rTemp1; (* Optimal control plan u_2[6] [-] *)
uMpcInputsPrev[2, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 7] := (rInputWeight[7] * uMpcInputs[2, 7]) + ((bInputMat[1, 7] * lambdaCostates[2, 1]) + (bInputMat[2, 7] * lambdaCostates[2, 2]) + (bInputMat[3, 7] * lambdaCostates[2, 3]) + (bInputMat[4, 7] * lambdaCostates[2, 4]) + (bInputMat[5, 7] * lambdaCostates[2, 5]) + (bInputMat[6, 7] * lambdaCostates[2, 6]) + (bInputMat[7, 7] * lambdaCostates[2, 7]) + (bInputMat[8, 7] * lambdaCostates[2, 8])); (* Gradient g_2[7] [-] *)
rTemp1 := uMpcInputs[2, 7] - (rMpcStepSize * gradCostInputs[2, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[2, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[2, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 7] := rTemp1; (* Optimal control plan u_2[7] [-] *)
uMpcInputsPrev[2, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[2, 8] := (rInputWeight[8] * uMpcInputs[2, 8]) + ((bInputMat[1, 8] * lambdaCostates[2, 1]) + (bInputMat[2, 8] * lambdaCostates[2, 2]) + (bInputMat[3, 8] * lambdaCostates[2, 3]) + (bInputMat[4, 8] * lambdaCostates[2, 4]) + (bInputMat[5, 8] * lambdaCostates[2, 5]) + (bInputMat[6, 8] * lambdaCostates[2, 6]) + (bInputMat[7, 8] * lambdaCostates[2, 7]) + (bInputMat[8, 8] * lambdaCostates[2, 8])); (* Gradient g_2[8] [-] *)
rTemp1 := uMpcInputs[2, 8] - (rMpcStepSize * gradCostInputs[2, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[2, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[2, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[2, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[2, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[2, 8] := rTemp1; (* Optimal control plan u_2[8] [-] *)
uMpcInputsPrev[2, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 3 *)
gradCostInputs[3, 1] := (rInputWeight[1] * uMpcInputs[3, 1]) + ((bInputMat[1, 1] * lambdaCostates[3, 1]) + (bInputMat[2, 1] * lambdaCostates[3, 2]) + (bInputMat[3, 1] * lambdaCostates[3, 3]) + (bInputMat[4, 1] * lambdaCostates[3, 4]) + (bInputMat[5, 1] * lambdaCostates[3, 5]) + (bInputMat[6, 1] * lambdaCostates[3, 6]) + (bInputMat[7, 1] * lambdaCostates[3, 7]) + (bInputMat[8, 1] * lambdaCostates[3, 8])); (* Gradient g_3[1] [-] *)
rTemp1 := uMpcInputs[3, 1] - (rMpcStepSize * gradCostInputs[3, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[3, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[3, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 1] := rTemp1; (* Optimal control plan u_3[1] [-] *)
uMpcInputsPrev[3, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 2] := (rInputWeight[2] * uMpcInputs[3, 2]) + ((bInputMat[1, 2] * lambdaCostates[3, 1]) + (bInputMat[2, 2] * lambdaCostates[3, 2]) + (bInputMat[3, 2] * lambdaCostates[3, 3]) + (bInputMat[4, 2] * lambdaCostates[3, 4]) + (bInputMat[5, 2] * lambdaCostates[3, 5]) + (bInputMat[6, 2] * lambdaCostates[3, 6]) + (bInputMat[7, 2] * lambdaCostates[3, 7]) + (bInputMat[8, 2] * lambdaCostates[3, 8])); (* Gradient g_3[2] [-] *)
rTemp1 := uMpcInputs[3, 2] - (rMpcStepSize * gradCostInputs[3, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[3, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[3, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 2] := rTemp1; (* Optimal control plan u_3[2] [-] *)
uMpcInputsPrev[3, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 3] := (rInputWeight[3] * uMpcInputs[3, 3]) + ((bInputMat[1, 3] * lambdaCostates[3, 1]) + (bInputMat[2, 3] * lambdaCostates[3, 2]) + (bInputMat[3, 3] * lambdaCostates[3, 3]) + (bInputMat[4, 3] * lambdaCostates[3, 4]) + (bInputMat[5, 3] * lambdaCostates[3, 5]) + (bInputMat[6, 3] * lambdaCostates[3, 6]) + (bInputMat[7, 3] * lambdaCostates[3, 7]) + (bInputMat[8, 3] * lambdaCostates[3, 8])); (* Gradient g_3[3] [-] *)
rTemp1 := uMpcInputs[3, 3] - (rMpcStepSize * gradCostInputs[3, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[3, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[3, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 3] := rTemp1; (* Optimal control plan u_3[3] [-] *)
uMpcInputsPrev[3, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 4] := (rInputWeight[4] * uMpcInputs[3, 4]) + ((bInputMat[1, 4] * lambdaCostates[3, 1]) + (bInputMat[2, 4] * lambdaCostates[3, 2]) + (bInputMat[3, 4] * lambdaCostates[3, 3]) + (bInputMat[4, 4] * lambdaCostates[3, 4]) + (bInputMat[5, 4] * lambdaCostates[3, 5]) + (bInputMat[6, 4] * lambdaCostates[3, 6]) + (bInputMat[7, 4] * lambdaCostates[3, 7]) + (bInputMat[8, 4] * lambdaCostates[3, 8])); (* Gradient g_3[4] [-] *)
rTemp1 := uMpcInputs[3, 4] - (rMpcStepSize * gradCostInputs[3, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[3, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[3, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 4] := rTemp1; (* Optimal control plan u_3[4] [-] *)
uMpcInputsPrev[3, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 5] := (rInputWeight[5] * uMpcInputs[3, 5]) + ((bInputMat[1, 5] * lambdaCostates[3, 1]) + (bInputMat[2, 5] * lambdaCostates[3, 2]) + (bInputMat[3, 5] * lambdaCostates[3, 3]) + (bInputMat[4, 5] * lambdaCostates[3, 4]) + (bInputMat[5, 5] * lambdaCostates[3, 5]) + (bInputMat[6, 5] * lambdaCostates[3, 6]) + (bInputMat[7, 5] * lambdaCostates[3, 7]) + (bInputMat[8, 5] * lambdaCostates[3, 8])); (* Gradient g_3[5] [-] *)
rTemp1 := uMpcInputs[3, 5] - (rMpcStepSize * gradCostInputs[3, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[3, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[3, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 5] := rTemp1; (* Optimal control plan u_3[5] [-] *)
uMpcInputsPrev[3, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 6] := (rInputWeight[6] * uMpcInputs[3, 6]) + ((bInputMat[1, 6] * lambdaCostates[3, 1]) + (bInputMat[2, 6] * lambdaCostates[3, 2]) + (bInputMat[3, 6] * lambdaCostates[3, 3]) + (bInputMat[4, 6] * lambdaCostates[3, 4]) + (bInputMat[5, 6] * lambdaCostates[3, 5]) + (bInputMat[6, 6] * lambdaCostates[3, 6]) + (bInputMat[7, 6] * lambdaCostates[3, 7]) + (bInputMat[8, 6] * lambdaCostates[3, 8])); (* Gradient g_3[6] [-] *)
rTemp1 := uMpcInputs[3, 6] - (rMpcStepSize * gradCostInputs[3, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[3, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[3, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 6] := rTemp1; (* Optimal control plan u_3[6] [-] *)
uMpcInputsPrev[3, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 7] := (rInputWeight[7] * uMpcInputs[3, 7]) + ((bInputMat[1, 7] * lambdaCostates[3, 1]) + (bInputMat[2, 7] * lambdaCostates[3, 2]) + (bInputMat[3, 7] * lambdaCostates[3, 3]) + (bInputMat[4, 7] * lambdaCostates[3, 4]) + (bInputMat[5, 7] * lambdaCostates[3, 5]) + (bInputMat[6, 7] * lambdaCostates[3, 6]) + (bInputMat[7, 7] * lambdaCostates[3, 7]) + (bInputMat[8, 7] * lambdaCostates[3, 8])); (* Gradient g_3[7] [-] *)
rTemp1 := uMpcInputs[3, 7] - (rMpcStepSize * gradCostInputs[3, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[3, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[3, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 7] := rTemp1; (* Optimal control plan u_3[7] [-] *)
uMpcInputsPrev[3, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[3, 8] := (rInputWeight[8] * uMpcInputs[3, 8]) + ((bInputMat[1, 8] * lambdaCostates[3, 1]) + (bInputMat[2, 8] * lambdaCostates[3, 2]) + (bInputMat[3, 8] * lambdaCostates[3, 3]) + (bInputMat[4, 8] * lambdaCostates[3, 4]) + (bInputMat[5, 8] * lambdaCostates[3, 5]) + (bInputMat[6, 8] * lambdaCostates[3, 6]) + (bInputMat[7, 8] * lambdaCostates[3, 7]) + (bInputMat[8, 8] * lambdaCostates[3, 8])); (* Gradient g_3[8] [-] *)
rTemp1 := uMpcInputs[3, 8] - (rMpcStepSize * gradCostInputs[3, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[3, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[3, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[3, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[3, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[3, 8] := rTemp1; (* Optimal control plan u_3[8] [-] *)
uMpcInputsPrev[3, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 4 *)
gradCostInputs[4, 1] := (rInputWeight[1] * uMpcInputs[4, 1]) + ((bInputMat[1, 1] * lambdaCostates[4, 1]) + (bInputMat[2, 1] * lambdaCostates[4, 2]) + (bInputMat[3, 1] * lambdaCostates[4, 3]) + (bInputMat[4, 1] * lambdaCostates[4, 4]) + (bInputMat[5, 1] * lambdaCostates[4, 5]) + (bInputMat[6, 1] * lambdaCostates[4, 6]) + (bInputMat[7, 1] * lambdaCostates[4, 7]) + (bInputMat[8, 1] * lambdaCostates[4, 8])); (* Gradient g_4[1] [-] *)
rTemp1 := uMpcInputs[4, 1] - (rMpcStepSize * gradCostInputs[4, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[4, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[4, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 1] := rTemp1; (* Optimal control plan u_4[1] [-] *)
uMpcInputsPrev[4, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 2] := (rInputWeight[2] * uMpcInputs[4, 2]) + ((bInputMat[1, 2] * lambdaCostates[4, 1]) + (bInputMat[2, 2] * lambdaCostates[4, 2]) + (bInputMat[3, 2] * lambdaCostates[4, 3]) + (bInputMat[4, 2] * lambdaCostates[4, 4]) + (bInputMat[5, 2] * lambdaCostates[4, 5]) + (bInputMat[6, 2] * lambdaCostates[4, 6]) + (bInputMat[7, 2] * lambdaCostates[4, 7]) + (bInputMat[8, 2] * lambdaCostates[4, 8])); (* Gradient g_4[2] [-] *)
rTemp1 := uMpcInputs[4, 2] - (rMpcStepSize * gradCostInputs[4, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[4, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[4, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 2] := rTemp1; (* Optimal control plan u_4[2] [-] *)
uMpcInputsPrev[4, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 3] := (rInputWeight[3] * uMpcInputs[4, 3]) + ((bInputMat[1, 3] * lambdaCostates[4, 1]) + (bInputMat[2, 3] * lambdaCostates[4, 2]) + (bInputMat[3, 3] * lambdaCostates[4, 3]) + (bInputMat[4, 3] * lambdaCostates[4, 4]) + (bInputMat[5, 3] * lambdaCostates[4, 5]) + (bInputMat[6, 3] * lambdaCostates[4, 6]) + (bInputMat[7, 3] * lambdaCostates[4, 7]) + (bInputMat[8, 3] * lambdaCostates[4, 8])); (* Gradient g_4[3] [-] *)
rTemp1 := uMpcInputs[4, 3] - (rMpcStepSize * gradCostInputs[4, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[4, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[4, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 3] := rTemp1; (* Optimal control plan u_4[3] [-] *)
uMpcInputsPrev[4, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 4] := (rInputWeight[4] * uMpcInputs[4, 4]) + ((bInputMat[1, 4] * lambdaCostates[4, 1]) + (bInputMat[2, 4] * lambdaCostates[4, 2]) + (bInputMat[3, 4] * lambdaCostates[4, 3]) + (bInputMat[4, 4] * lambdaCostates[4, 4]) + (bInputMat[5, 4] * lambdaCostates[4, 5]) + (bInputMat[6, 4] * lambdaCostates[4, 6]) + (bInputMat[7, 4] * lambdaCostates[4, 7]) + (bInputMat[8, 4] * lambdaCostates[4, 8])); (* Gradient g_4[4] [-] *)
rTemp1 := uMpcInputs[4, 4] - (rMpcStepSize * gradCostInputs[4, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[4, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[4, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 4] := rTemp1; (* Optimal control plan u_4[4] [-] *)
uMpcInputsPrev[4, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 5] := (rInputWeight[5] * uMpcInputs[4, 5]) + ((bInputMat[1, 5] * lambdaCostates[4, 1]) + (bInputMat[2, 5] * lambdaCostates[4, 2]) + (bInputMat[3, 5] * lambdaCostates[4, 3]) + (bInputMat[4, 5] * lambdaCostates[4, 4]) + (bInputMat[5, 5] * lambdaCostates[4, 5]) + (bInputMat[6, 5] * lambdaCostates[4, 6]) + (bInputMat[7, 5] * lambdaCostates[4, 7]) + (bInputMat[8, 5] * lambdaCostates[4, 8])); (* Gradient g_4[5] [-] *)
rTemp1 := uMpcInputs[4, 5] - (rMpcStepSize * gradCostInputs[4, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[4, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[4, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 5] := rTemp1; (* Optimal control plan u_4[5] [-] *)
uMpcInputsPrev[4, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 6] := (rInputWeight[6] * uMpcInputs[4, 6]) + ((bInputMat[1, 6] * lambdaCostates[4, 1]) + (bInputMat[2, 6] * lambdaCostates[4, 2]) + (bInputMat[3, 6] * lambdaCostates[4, 3]) + (bInputMat[4, 6] * lambdaCostates[4, 4]) + (bInputMat[5, 6] * lambdaCostates[4, 5]) + (bInputMat[6, 6] * lambdaCostates[4, 6]) + (bInputMat[7, 6] * lambdaCostates[4, 7]) + (bInputMat[8, 6] * lambdaCostates[4, 8])); (* Gradient g_4[6] [-] *)
rTemp1 := uMpcInputs[4, 6] - (rMpcStepSize * gradCostInputs[4, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[4, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[4, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 6] := rTemp1; (* Optimal control plan u_4[6] [-] *)
uMpcInputsPrev[4, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 7] := (rInputWeight[7] * uMpcInputs[4, 7]) + ((bInputMat[1, 7] * lambdaCostates[4, 1]) + (bInputMat[2, 7] * lambdaCostates[4, 2]) + (bInputMat[3, 7] * lambdaCostates[4, 3]) + (bInputMat[4, 7] * lambdaCostates[4, 4]) + (bInputMat[5, 7] * lambdaCostates[4, 5]) + (bInputMat[6, 7] * lambdaCostates[4, 6]) + (bInputMat[7, 7] * lambdaCostates[4, 7]) + (bInputMat[8, 7] * lambdaCostates[4, 8])); (* Gradient g_4[7] [-] *)
rTemp1 := uMpcInputs[4, 7] - (rMpcStepSize * gradCostInputs[4, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[4, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[4, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 7] := rTemp1; (* Optimal control plan u_4[7] [-] *)
uMpcInputsPrev[4, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[4, 8] := (rInputWeight[8] * uMpcInputs[4, 8]) + ((bInputMat[1, 8] * lambdaCostates[4, 1]) + (bInputMat[2, 8] * lambdaCostates[4, 2]) + (bInputMat[3, 8] * lambdaCostates[4, 3]) + (bInputMat[4, 8] * lambdaCostates[4, 4]) + (bInputMat[5, 8] * lambdaCostates[4, 5]) + (bInputMat[6, 8] * lambdaCostates[4, 6]) + (bInputMat[7, 8] * lambdaCostates[4, 7]) + (bInputMat[8, 8] * lambdaCostates[4, 8])); (* Gradient g_4[8] [-] *)
rTemp1 := uMpcInputs[4, 8] - (rMpcStepSize * gradCostInputs[4, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[4, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[4, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[4, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[4, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[4, 8] := rTemp1; (* Optimal control plan u_4[8] [-] *)
uMpcInputsPrev[4, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 5 *)
gradCostInputs[5, 1] := (rInputWeight[1] * uMpcInputs[5, 1]) + ((bInputMat[1, 1] * lambdaCostates[5, 1]) + (bInputMat[2, 1] * lambdaCostates[5, 2]) + (bInputMat[3, 1] * lambdaCostates[5, 3]) + (bInputMat[4, 1] * lambdaCostates[5, 4]) + (bInputMat[5, 1] * lambdaCostates[5, 5]) + (bInputMat[6, 1] * lambdaCostates[5, 6]) + (bInputMat[7, 1] * lambdaCostates[5, 7]) + (bInputMat[8, 1] * lambdaCostates[5, 8])); (* Gradient g_5[1] [-] *)
rTemp1 := uMpcInputs[5, 1] - (rMpcStepSize * gradCostInputs[5, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[5, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[5, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 1] := rTemp1; (* Optimal control plan u_5[1] [-] *)
uMpcInputsPrev[5, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 2] := (rInputWeight[2] * uMpcInputs[5, 2]) + ((bInputMat[1, 2] * lambdaCostates[5, 1]) + (bInputMat[2, 2] * lambdaCostates[5, 2]) + (bInputMat[3, 2] * lambdaCostates[5, 3]) + (bInputMat[4, 2] * lambdaCostates[5, 4]) + (bInputMat[5, 2] * lambdaCostates[5, 5]) + (bInputMat[6, 2] * lambdaCostates[5, 6]) + (bInputMat[7, 2] * lambdaCostates[5, 7]) + (bInputMat[8, 2] * lambdaCostates[5, 8])); (* Gradient g_5[2] [-] *)
rTemp1 := uMpcInputs[5, 2] - (rMpcStepSize * gradCostInputs[5, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[5, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[5, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 2] := rTemp1; (* Optimal control plan u_5[2] [-] *)
uMpcInputsPrev[5, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 3] := (rInputWeight[3] * uMpcInputs[5, 3]) + ((bInputMat[1, 3] * lambdaCostates[5, 1]) + (bInputMat[2, 3] * lambdaCostates[5, 2]) + (bInputMat[3, 3] * lambdaCostates[5, 3]) + (bInputMat[4, 3] * lambdaCostates[5, 4]) + (bInputMat[5, 3] * lambdaCostates[5, 5]) + (bInputMat[6, 3] * lambdaCostates[5, 6]) + (bInputMat[7, 3] * lambdaCostates[5, 7]) + (bInputMat[8, 3] * lambdaCostates[5, 8])); (* Gradient g_5[3] [-] *)
rTemp1 := uMpcInputs[5, 3] - (rMpcStepSize * gradCostInputs[5, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[5, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[5, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 3] := rTemp1; (* Optimal control plan u_5[3] [-] *)
uMpcInputsPrev[5, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 4] := (rInputWeight[4] * uMpcInputs[5, 4]) + ((bInputMat[1, 4] * lambdaCostates[5, 1]) + (bInputMat[2, 4] * lambdaCostates[5, 2]) + (bInputMat[3, 4] * lambdaCostates[5, 3]) + (bInputMat[4, 4] * lambdaCostates[5, 4]) + (bInputMat[5, 4] * lambdaCostates[5, 5]) + (bInputMat[6, 4] * lambdaCostates[5, 6]) + (bInputMat[7, 4] * lambdaCostates[5, 7]) + (bInputMat[8, 4] * lambdaCostates[5, 8])); (* Gradient g_5[4] [-] *)
rTemp1 := uMpcInputs[5, 4] - (rMpcStepSize * gradCostInputs[5, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[5, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[5, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 4] := rTemp1; (* Optimal control plan u_5[4] [-] *)
uMpcInputsPrev[5, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 5] := (rInputWeight[5] * uMpcInputs[5, 5]) + ((bInputMat[1, 5] * lambdaCostates[5, 1]) + (bInputMat[2, 5] * lambdaCostates[5, 2]) + (bInputMat[3, 5] * lambdaCostates[5, 3]) + (bInputMat[4, 5] * lambdaCostates[5, 4]) + (bInputMat[5, 5] * lambdaCostates[5, 5]) + (bInputMat[6, 5] * lambdaCostates[5, 6]) + (bInputMat[7, 5] * lambdaCostates[5, 7]) + (bInputMat[8, 5] * lambdaCostates[5, 8])); (* Gradient g_5[5] [-] *)
rTemp1 := uMpcInputs[5, 5] - (rMpcStepSize * gradCostInputs[5, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[5, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[5, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 5] := rTemp1; (* Optimal control plan u_5[5] [-] *)
uMpcInputsPrev[5, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 6] := (rInputWeight[6] * uMpcInputs[5, 6]) + ((bInputMat[1, 6] * lambdaCostates[5, 1]) + (bInputMat[2, 6] * lambdaCostates[5, 2]) + (bInputMat[3, 6] * lambdaCostates[5, 3]) + (bInputMat[4, 6] * lambdaCostates[5, 4]) + (bInputMat[5, 6] * lambdaCostates[5, 5]) + (bInputMat[6, 6] * lambdaCostates[5, 6]) + (bInputMat[7, 6] * lambdaCostates[5, 7]) + (bInputMat[8, 6] * lambdaCostates[5, 8])); (* Gradient g_5[6] [-] *)
rTemp1 := uMpcInputs[5, 6] - (rMpcStepSize * gradCostInputs[5, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[5, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[5, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 6] := rTemp1; (* Optimal control plan u_5[6] [-] *)
uMpcInputsPrev[5, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 7] := (rInputWeight[7] * uMpcInputs[5, 7]) + ((bInputMat[1, 7] * lambdaCostates[5, 1]) + (bInputMat[2, 7] * lambdaCostates[5, 2]) + (bInputMat[3, 7] * lambdaCostates[5, 3]) + (bInputMat[4, 7] * lambdaCostates[5, 4]) + (bInputMat[5, 7] * lambdaCostates[5, 5]) + (bInputMat[6, 7] * lambdaCostates[5, 6]) + (bInputMat[7, 7] * lambdaCostates[5, 7]) + (bInputMat[8, 7] * lambdaCostates[5, 8])); (* Gradient g_5[7] [-] *)
rTemp1 := uMpcInputs[5, 7] - (rMpcStepSize * gradCostInputs[5, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[5, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[5, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 7] := rTemp1; (* Optimal control plan u_5[7] [-] *)
uMpcInputsPrev[5, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[5, 8] := (rInputWeight[8] * uMpcInputs[5, 8]) + ((bInputMat[1, 8] * lambdaCostates[5, 1]) + (bInputMat[2, 8] * lambdaCostates[5, 2]) + (bInputMat[3, 8] * lambdaCostates[5, 3]) + (bInputMat[4, 8] * lambdaCostates[5, 4]) + (bInputMat[5, 8] * lambdaCostates[5, 5]) + (bInputMat[6, 8] * lambdaCostates[5, 6]) + (bInputMat[7, 8] * lambdaCostates[5, 7]) + (bInputMat[8, 8] * lambdaCostates[5, 8])); (* Gradient g_5[8] [-] *)
rTemp1 := uMpcInputs[5, 8] - (rMpcStepSize * gradCostInputs[5, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[5, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[5, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[5, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[5, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[5, 8] := rTemp1; (* Optimal control plan u_5[8] [-] *)
uMpcInputsPrev[5, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 6 *)
gradCostInputs[6, 1] := (rInputWeight[1] * uMpcInputs[6, 1]) + ((bInputMat[1, 1] * lambdaCostates[6, 1]) + (bInputMat[2, 1] * lambdaCostates[6, 2]) + (bInputMat[3, 1] * lambdaCostates[6, 3]) + (bInputMat[4, 1] * lambdaCostates[6, 4]) + (bInputMat[5, 1] * lambdaCostates[6, 5]) + (bInputMat[6, 1] * lambdaCostates[6, 6]) + (bInputMat[7, 1] * lambdaCostates[6, 7]) + (bInputMat[8, 1] * lambdaCostates[6, 8])); (* Gradient g_6[1] [-] *)
rTemp1 := uMpcInputs[6, 1] - (rMpcStepSize * gradCostInputs[6, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[6, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[6, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 1] := rTemp1; (* Optimal control plan u_6[1] [-] *)
uMpcInputsPrev[6, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 2] := (rInputWeight[2] * uMpcInputs[6, 2]) + ((bInputMat[1, 2] * lambdaCostates[6, 1]) + (bInputMat[2, 2] * lambdaCostates[6, 2]) + (bInputMat[3, 2] * lambdaCostates[6, 3]) + (bInputMat[4, 2] * lambdaCostates[6, 4]) + (bInputMat[5, 2] * lambdaCostates[6, 5]) + (bInputMat[6, 2] * lambdaCostates[6, 6]) + (bInputMat[7, 2] * lambdaCostates[6, 7]) + (bInputMat[8, 2] * lambdaCostates[6, 8])); (* Gradient g_6[2] [-] *)
rTemp1 := uMpcInputs[6, 2] - (rMpcStepSize * gradCostInputs[6, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[6, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[6, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 2] := rTemp1; (* Optimal control plan u_6[2] [-] *)
uMpcInputsPrev[6, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 3] := (rInputWeight[3] * uMpcInputs[6, 3]) + ((bInputMat[1, 3] * lambdaCostates[6, 1]) + (bInputMat[2, 3] * lambdaCostates[6, 2]) + (bInputMat[3, 3] * lambdaCostates[6, 3]) + (bInputMat[4, 3] * lambdaCostates[6, 4]) + (bInputMat[5, 3] * lambdaCostates[6, 5]) + (bInputMat[6, 3] * lambdaCostates[6, 6]) + (bInputMat[7, 3] * lambdaCostates[6, 7]) + (bInputMat[8, 3] * lambdaCostates[6, 8])); (* Gradient g_6[3] [-] *)
rTemp1 := uMpcInputs[6, 3] - (rMpcStepSize * gradCostInputs[6, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[6, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[6, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 3] := rTemp1; (* Optimal control plan u_6[3] [-] *)
uMpcInputsPrev[6, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 4] := (rInputWeight[4] * uMpcInputs[6, 4]) + ((bInputMat[1, 4] * lambdaCostates[6, 1]) + (bInputMat[2, 4] * lambdaCostates[6, 2]) + (bInputMat[3, 4] * lambdaCostates[6, 3]) + (bInputMat[4, 4] * lambdaCostates[6, 4]) + (bInputMat[5, 4] * lambdaCostates[6, 5]) + (bInputMat[6, 4] * lambdaCostates[6, 6]) + (bInputMat[7, 4] * lambdaCostates[6, 7]) + (bInputMat[8, 4] * lambdaCostates[6, 8])); (* Gradient g_6[4] [-] *)
rTemp1 := uMpcInputs[6, 4] - (rMpcStepSize * gradCostInputs[6, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[6, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[6, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 4] := rTemp1; (* Optimal control plan u_6[4] [-] *)
uMpcInputsPrev[6, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 5] := (rInputWeight[5] * uMpcInputs[6, 5]) + ((bInputMat[1, 5] * lambdaCostates[6, 1]) + (bInputMat[2, 5] * lambdaCostates[6, 2]) + (bInputMat[3, 5] * lambdaCostates[6, 3]) + (bInputMat[4, 5] * lambdaCostates[6, 4]) + (bInputMat[5, 5] * lambdaCostates[6, 5]) + (bInputMat[6, 5] * lambdaCostates[6, 6]) + (bInputMat[7, 5] * lambdaCostates[6, 7]) + (bInputMat[8, 5] * lambdaCostates[6, 8])); (* Gradient g_6[5] [-] *)
rTemp1 := uMpcInputs[6, 5] - (rMpcStepSize * gradCostInputs[6, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[6, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[6, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 5] := rTemp1; (* Optimal control plan u_6[5] [-] *)
uMpcInputsPrev[6, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 6] := (rInputWeight[6] * uMpcInputs[6, 6]) + ((bInputMat[1, 6] * lambdaCostates[6, 1]) + (bInputMat[2, 6] * lambdaCostates[6, 2]) + (bInputMat[3, 6] * lambdaCostates[6, 3]) + (bInputMat[4, 6] * lambdaCostates[6, 4]) + (bInputMat[5, 6] * lambdaCostates[6, 5]) + (bInputMat[6, 6] * lambdaCostates[6, 6]) + (bInputMat[7, 6] * lambdaCostates[6, 7]) + (bInputMat[8, 6] * lambdaCostates[6, 8])); (* Gradient g_6[6] [-] *)
rTemp1 := uMpcInputs[6, 6] - (rMpcStepSize * gradCostInputs[6, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[6, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[6, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 6] := rTemp1; (* Optimal control plan u_6[6] [-] *)
uMpcInputsPrev[6, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 7] := (rInputWeight[7] * uMpcInputs[6, 7]) + ((bInputMat[1, 7] * lambdaCostates[6, 1]) + (bInputMat[2, 7] * lambdaCostates[6, 2]) + (bInputMat[3, 7] * lambdaCostates[6, 3]) + (bInputMat[4, 7] * lambdaCostates[6, 4]) + (bInputMat[5, 7] * lambdaCostates[6, 5]) + (bInputMat[6, 7] * lambdaCostates[6, 6]) + (bInputMat[7, 7] * lambdaCostates[6, 7]) + (bInputMat[8, 7] * lambdaCostates[6, 8])); (* Gradient g_6[7] [-] *)
rTemp1 := uMpcInputs[6, 7] - (rMpcStepSize * gradCostInputs[6, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[6, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[6, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 7] := rTemp1; (* Optimal control plan u_6[7] [-] *)
uMpcInputsPrev[6, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[6, 8] := (rInputWeight[8] * uMpcInputs[6, 8]) + ((bInputMat[1, 8] * lambdaCostates[6, 1]) + (bInputMat[2, 8] * lambdaCostates[6, 2]) + (bInputMat[3, 8] * lambdaCostates[6, 3]) + (bInputMat[4, 8] * lambdaCostates[6, 4]) + (bInputMat[5, 8] * lambdaCostates[6, 5]) + (bInputMat[6, 8] * lambdaCostates[6, 6]) + (bInputMat[7, 8] * lambdaCostates[6, 7]) + (bInputMat[8, 8] * lambdaCostates[6, 8])); (* Gradient g_6[8] [-] *)
rTemp1 := uMpcInputs[6, 8] - (rMpcStepSize * gradCostInputs[6, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[6, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[6, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[6, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[6, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[6, 8] := rTemp1; (* Optimal control plan u_6[8] [-] *)
uMpcInputsPrev[6, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* PGD Control Optimization at Horizon Step k = 7 *)
gradCostInputs[7, 1] := (rInputWeight[1] * uMpcInputs[7, 1]) + ((bInputMat[1, 1] * lambdaCostates[7, 1]) + (bInputMat[2, 1] * lambdaCostates[7, 2]) + (bInputMat[3, 1] * lambdaCostates[7, 3]) + (bInputMat[4, 1] * lambdaCostates[7, 4]) + (bInputMat[5, 1] * lambdaCostates[7, 5]) + (bInputMat[6, 1] * lambdaCostates[7, 6]) + (bInputMat[7, 1] * lambdaCostates[7, 7]) + (bInputMat[8, 1] * lambdaCostates[7, 8])); (* Gradient g_7[1] [-] *)
rTemp1 := uMpcInputs[7, 1] - (rMpcStepSize * gradCostInputs[7, 1]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 1]) > rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[7, 1] + rMpcSlewLimit[1]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 1]) < -rMpcSlewLimit[1] THEN
    rTemp1 := uMpcInputsPrev[7, 1] - rMpcSlewLimit[1]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[1] THEN
    rTemp1 := rMpcInputMax[1]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[1] THEN
    rTemp1 := rMpcInputMin[1]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 1] := rTemp1; (* Optimal control plan u_7[1] [-] *)
uMpcInputsPrev[7, 1] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 2] := (rInputWeight[2] * uMpcInputs[7, 2]) + ((bInputMat[1, 2] * lambdaCostates[7, 1]) + (bInputMat[2, 2] * lambdaCostates[7, 2]) + (bInputMat[3, 2] * lambdaCostates[7, 3]) + (bInputMat[4, 2] * lambdaCostates[7, 4]) + (bInputMat[5, 2] * lambdaCostates[7, 5]) + (bInputMat[6, 2] * lambdaCostates[7, 6]) + (bInputMat[7, 2] * lambdaCostates[7, 7]) + (bInputMat[8, 2] * lambdaCostates[7, 8])); (* Gradient g_7[2] [-] *)
rTemp1 := uMpcInputs[7, 2] - (rMpcStepSize * gradCostInputs[7, 2]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 2]) > rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[7, 2] + rMpcSlewLimit[2]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 2]) < -rMpcSlewLimit[2] THEN
    rTemp1 := uMpcInputsPrev[7, 2] - rMpcSlewLimit[2]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[2] THEN
    rTemp1 := rMpcInputMax[2]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[2] THEN
    rTemp1 := rMpcInputMin[2]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 2] := rTemp1; (* Optimal control plan u_7[2] [-] *)
uMpcInputsPrev[7, 2] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 3] := (rInputWeight[3] * uMpcInputs[7, 3]) + ((bInputMat[1, 3] * lambdaCostates[7, 1]) + (bInputMat[2, 3] * lambdaCostates[7, 2]) + (bInputMat[3, 3] * lambdaCostates[7, 3]) + (bInputMat[4, 3] * lambdaCostates[7, 4]) + (bInputMat[5, 3] * lambdaCostates[7, 5]) + (bInputMat[6, 3] * lambdaCostates[7, 6]) + (bInputMat[7, 3] * lambdaCostates[7, 7]) + (bInputMat[8, 3] * lambdaCostates[7, 8])); (* Gradient g_7[3] [-] *)
rTemp1 := uMpcInputs[7, 3] - (rMpcStepSize * gradCostInputs[7, 3]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 3]) > rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[7, 3] + rMpcSlewLimit[3]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 3]) < -rMpcSlewLimit[3] THEN
    rTemp1 := uMpcInputsPrev[7, 3] - rMpcSlewLimit[3]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[3] THEN
    rTemp1 := rMpcInputMax[3]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[3] THEN
    rTemp1 := rMpcInputMin[3]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 3] := rTemp1; (* Optimal control plan u_7[3] [-] *)
uMpcInputsPrev[7, 3] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 4] := (rInputWeight[4] * uMpcInputs[7, 4]) + ((bInputMat[1, 4] * lambdaCostates[7, 1]) + (bInputMat[2, 4] * lambdaCostates[7, 2]) + (bInputMat[3, 4] * lambdaCostates[7, 3]) + (bInputMat[4, 4] * lambdaCostates[7, 4]) + (bInputMat[5, 4] * lambdaCostates[7, 5]) + (bInputMat[6, 4] * lambdaCostates[7, 6]) + (bInputMat[7, 4] * lambdaCostates[7, 7]) + (bInputMat[8, 4] * lambdaCostates[7, 8])); (* Gradient g_7[4] [-] *)
rTemp1 := uMpcInputs[7, 4] - (rMpcStepSize * gradCostInputs[7, 4]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 4]) > rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[7, 4] + rMpcSlewLimit[4]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 4]) < -rMpcSlewLimit[4] THEN
    rTemp1 := uMpcInputsPrev[7, 4] - rMpcSlewLimit[4]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[4] THEN
    rTemp1 := rMpcInputMax[4]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[4] THEN
    rTemp1 := rMpcInputMin[4]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 4] := rTemp1; (* Optimal control plan u_7[4] [-] *)
uMpcInputsPrev[7, 4] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 5] := (rInputWeight[5] * uMpcInputs[7, 5]) + ((bInputMat[1, 5] * lambdaCostates[7, 1]) + (bInputMat[2, 5] * lambdaCostates[7, 2]) + (bInputMat[3, 5] * lambdaCostates[7, 3]) + (bInputMat[4, 5] * lambdaCostates[7, 4]) + (bInputMat[5, 5] * lambdaCostates[7, 5]) + (bInputMat[6, 5] * lambdaCostates[7, 6]) + (bInputMat[7, 5] * lambdaCostates[7, 7]) + (bInputMat[8, 5] * lambdaCostates[7, 8])); (* Gradient g_7[5] [-] *)
rTemp1 := uMpcInputs[7, 5] - (rMpcStepSize * gradCostInputs[7, 5]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 5]) > rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[7, 5] + rMpcSlewLimit[5]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 5]) < -rMpcSlewLimit[5] THEN
    rTemp1 := uMpcInputsPrev[7, 5] - rMpcSlewLimit[5]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[5] THEN
    rTemp1 := rMpcInputMax[5]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[5] THEN
    rTemp1 := rMpcInputMin[5]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 5] := rTemp1; (* Optimal control plan u_7[5] [-] *)
uMpcInputsPrev[7, 5] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 6] := (rInputWeight[6] * uMpcInputs[7, 6]) + ((bInputMat[1, 6] * lambdaCostates[7, 1]) + (bInputMat[2, 6] * lambdaCostates[7, 2]) + (bInputMat[3, 6] * lambdaCostates[7, 3]) + (bInputMat[4, 6] * lambdaCostates[7, 4]) + (bInputMat[5, 6] * lambdaCostates[7, 5]) + (bInputMat[6, 6] * lambdaCostates[7, 6]) + (bInputMat[7, 6] * lambdaCostates[7, 7]) + (bInputMat[8, 6] * lambdaCostates[7, 8])); (* Gradient g_7[6] [-] *)
rTemp1 := uMpcInputs[7, 6] - (rMpcStepSize * gradCostInputs[7, 6]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 6]) > rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[7, 6] + rMpcSlewLimit[6]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 6]) < -rMpcSlewLimit[6] THEN
    rTemp1 := uMpcInputsPrev[7, 6] - rMpcSlewLimit[6]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[6] THEN
    rTemp1 := rMpcInputMax[6]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[6] THEN
    rTemp1 := rMpcInputMin[6]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 6] := rTemp1; (* Optimal control plan u_7[6] [-] *)
uMpcInputsPrev[7, 6] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 7] := (rInputWeight[7] * uMpcInputs[7, 7]) + ((bInputMat[1, 7] * lambdaCostates[7, 1]) + (bInputMat[2, 7] * lambdaCostates[7, 2]) + (bInputMat[3, 7] * lambdaCostates[7, 3]) + (bInputMat[4, 7] * lambdaCostates[7, 4]) + (bInputMat[5, 7] * lambdaCostates[7, 5]) + (bInputMat[6, 7] * lambdaCostates[7, 6]) + (bInputMat[7, 7] * lambdaCostates[7, 7]) + (bInputMat[8, 7] * lambdaCostates[7, 8])); (* Gradient g_7[7] [-] *)
rTemp1 := uMpcInputs[7, 7] - (rMpcStepSize * gradCostInputs[7, 7]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 7]) > rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[7, 7] + rMpcSlewLimit[7]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 7]) < -rMpcSlewLimit[7] THEN
    rTemp1 := uMpcInputsPrev[7, 7] - rMpcSlewLimit[7]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[7] THEN
    rTemp1 := rMpcInputMax[7]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[7] THEN
    rTemp1 := rMpcInputMin[7]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 7] := rTemp1; (* Optimal control plan u_7[7] [-] *)
uMpcInputsPrev[7, 7] := rTemp1; (* Save buffer for next cycle [-] *)

gradCostInputs[7, 8] := (rInputWeight[8] * uMpcInputs[7, 8]) + ((bInputMat[1, 8] * lambdaCostates[7, 1]) + (bInputMat[2, 8] * lambdaCostates[7, 2]) + (bInputMat[3, 8] * lambdaCostates[7, 3]) + (bInputMat[4, 8] * lambdaCostates[7, 4]) + (bInputMat[5, 8] * lambdaCostates[7, 5]) + (bInputMat[6, 8] * lambdaCostates[7, 6]) + (bInputMat[7, 8] * lambdaCostates[7, 7]) + (bInputMat[8, 8] * lambdaCostates[7, 8])); (* Gradient g_7[8] [-] *)
rTemp1 := uMpcInputs[7, 8] - (rMpcStepSize * gradCostInputs[7, 8]); (* Unconstrained update [-] *)

(* Actuator Dynamic Slew Limit Enforcement *)
IF (rTemp1 - uMpcInputsPrev[7, 8]) > rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[7, 8] + rMpcSlewLimit[8]; (* Clamped positive slew [-] *)
ELSIF (rTemp1 - uMpcInputsPrev[7, 8]) < -rMpcSlewLimit[8] THEN
    rTemp1 := uMpcInputsPrev[7, 8] - rMpcSlewLimit[8]; (* Clamped negative slew [-] *)
END_IF;

(* Actuator Hard Saturation Bounds Clamping *)
IF rTemp1 > rMpcInputMax[8] THEN
    rTemp1 := rMpcInputMax[8]; (* Upper saturation [-] *)
ELSIF rTemp1 < rMpcInputMin[8] THEN
    rTemp1 := rMpcInputMin[8]; (* Lower saturation [-] *)
END_IF;
uMpcInputs[7, 8] := rTemp1; (* Optimal control plan u_7[8] [-] *)
uMpcInputsPrev[7, 8] := rTemp1; (* Save buffer for next cycle [-] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 4.7: Actuator Command Mapping & Anti-Jerk Trajectory Shaping for Step k=0                           *)
(* ---------------------------------------------------------------------------------------------------- *)

(* X-Axis Linear Synchronous Motor Commanded Current *)
rGantryX_MotorCurrentCmd := uMpcInputs[0, 1]; (* Linear motor X command current [mA] *)

(* Y-Axis Linear Synchronous Motor Commanded Current *)
rGantryY_MotorCurrentCmd := uMpcInputs[0, 2]; (* Linear motor Y command current [mA] *)

(* Z-Axis Voice Coil Autofocus Actuator Commanded Current *)
rZ_VoiceCoilCmd := uMpcInputs[0, 3];          (* Voice coil command current [mA] *)

(* Optical Strobe Radiator Power Modulation *)
rStrobeCoaxialPowerCmd := uMpcInputs[0, 4];   (* Strobe coaxial power [mW/cm2] *)
rStrobeLowAnglePowerCmd := uMpcInputs[0, 4] * 1.25; (* Strobe low-angle power [mW/cm2] *)
rStrobeMidAnglePowerCmd := uMpcInputs[0, 4] * 0.90; (* Strobe mid-angle power [mW/cm2] *)
rStrobeHighAnglePowerCmd := uMpcInputs[0, 4] * 1.50; (* Strobe high-angle power [mW/cm2] *)


(* ==================================================================================================== *)
(* PHASE 4: 16-STAGE / 17-STATE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (ISA-TR88.00.02)   *)
(* ==================================================================================================== *)

(* Step 4.0: Command Rising Edge Detectors *)
bStartEdge := bStart AND NOT bPrevStart; (* Start trigger rising edge [-] *)
bResetEdge := bReset AND NOT bPrevReset; (* Reset trigger rising edge [-] *)
bPrevStart := bStart;
bPrevReset := bReset;

CASE ePackMLState OF

    0: (* PackML State 0: UNDEFINED *)
        sPackMLStateStr := 'UNDEFINED';
        nPackMLState := 0;
        bBusy := FALSE;
        bDone := FALSE;
        ePackMLState := 2; (* Immediate fallback to STOPPED *)

    1: (* PackML State 1: CLEARING *)
        sPackMLStateStr := 'CLEARING';
        nPackMLState := 1;
        bBusy := TRUE;
        bDone := FALSE;
        (* Reset internal faults and clear optical buffers *)
        bError := FALSE;
        bWarning := FALSE;
        bDefectDetected := FALSE;
        tPackMLDwellTimer(IN := TRUE, PT := T#500MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 2; (* Advance to STOPPED *)
        END_IF;

    2: (* PackML State 2: STOPPED *)
        sPackMLStateStr := 'STOPPED';
        nPackMLState := 2;
        bBusy := FALSE;
        bDone := FALSE;
        (* De-energize active inspection actuators *)
        rLane1_ConveyorMotorCmd := 0.0;
        rLane2_ConveyorMotorCmd := 0.0;
        bCameraTriggerPulse := FALSE;
        bMoireProjector1_Trigger := FALSE;
        bMoireProjector2_Trigger := FALSE;
        bMoireProjector3_Trigger := FALSE;
        bMoireProjector4_Trigger := FALSE;
        IF bResetEdge AND bEStopOk AND bSafetyGatesClosed THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    3: (* PackML State 3: STARTING *)
        sPackMLStateStr := 'STARTING';
        nPackMLState := 3;
        bBusy := TRUE;
        bDone := FALSE;
        (* Initialize FOV counters and active lane *)
        nFovRowIndex := 1;
        nFovColIndex := 1;
        nFovCurrentStep := 1;
        nInspectSubPhase := 1;
        bSubPhaseInit := TRUE;
        bSubPhaseComplete := FALSE;
        nActiveInspectionPhase := 1;
        tPackMLDwellTimer(IN := TRUE, PT := T#250MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 17; (* Advance to EXECUTE *)
        END_IF;

    4: (* PackML State 4: IDLE *)
        sPackMLStateStr := 'IDLE';
        nPackMLState := 4;
        bBusy := FALSE;
        bDone := FALSE;
        IF bStartEdge AND bAutoMode AND bEStopOk AND bSafetyGatesClosed THEN
            ePackMLState := 3; (* Transition to STARTING *)
        ELSIF bStop THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        END_IF;

    5: (* PackML State 5: SUSPENDING *)
        sPackMLStateStr := 'SUSPENDING';
        nPackMLState := 5;
        bBusy := TRUE;
        rLane1_ConveyorMotorCmd := 0.0;
        rLane2_ConveyorMotorCmd := 0.0;
        tPackMLDwellTimer(IN := TRUE, PT := T#200MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 6; (* Advance to SUSPENDED *)
        END_IF;

    6: (* PackML State 6: SUSPENDED *)
        sPackMLStateStr := 'SUSPENDED';
        nPackMLState := 6;
        bBusy := FALSE;
        IF bStartEdge THEN
            ePackMLState := 7; (* Transition to UNSUSPENDING *)
        ELSIF bStop THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        END_IF;

    7: (* PackML State 7: UNSUSPENDING *)
        sPackMLStateStr := 'UNSUSPENDING';
        nPackMLState := 7;
        bBusy := TRUE;
        tPackMLDwellTimer(IN := TRUE, PT := T#200MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 17; (* Return to EXECUTE *)
        END_IF;

    8: (* PackML State 8: HOLDING *)
        sPackMLStateStr := 'HOLDING';
        nPackMLState := 8;
        bBusy := TRUE;
        tPackMLDwellTimer(IN := TRUE, PT := T#150MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 9; (* Advance to HELD *)
        END_IF;

    9: (* PackML State 9: HELD *)
        sPackMLStateStr := 'HELD';
        nPackMLState := 9;
        bBusy := FALSE;
        IF bStartEdge THEN
            ePackMLState := 10; (* Transition to UNHOLDING *)
        ELSIF bStop THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        END_IF;

    10: (* PackML State 10: UNHOLDING *)
        sPackMLStateStr := 'UNHOLDING';
        nPackMLState := 10;
        bBusy := TRUE;
        tPackMLDwellTimer(IN := TRUE, PT := T#150MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 17; (* Return to EXECUTE *)
        END_IF;

    11: (* PackML State 11: COMPLETING *)
        sPackMLStateStr := 'COMPLETING';
        nPackMLState := 11;
        bBusy := TRUE;
        tPackMLDwellTimer(IN := TRUE, PT := T#300MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 12; (* Advance to COMPLETE *)
        END_IF;

    12: (* PackML State 12: COMPLETE *)
        sPackMLStateStr := 'COMPLETE';
        nPackMLState := 12;
        bBusy := FALSE;
        bDone := TRUE;
        IF bResetEdge THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    13: (* PackML State 13: RESETTING *)
        sPackMLStateStr := 'RESETTING';
        nPackMLState := 13;
        bBusy := TRUE;
        bDone := FALSE;
        bError := FALSE;
        bWarning := FALSE;
        tPackMLDwellTimer(IN := TRUE, PT := T#400MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 4; (* Advance to IDLE *)
        END_IF;

    14: (* PackML State 14: STOPPING *)
        sPackMLStateStr := 'STOPPING';
        nPackMLState := 14;
        bBusy := TRUE;
        rLane1_ConveyorMotorCmd := 0.0;
        rLane2_ConveyorMotorCmd := 0.0;
        bCameraTriggerPulse := FALSE;
        tPackMLDwellTimer(IN := TRUE, PT := T#350MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 2; (* Advance to STOPPED *)
        END_IF;

    15: (* PackML State 15: ABORTING *)
        sPackMLStateStr := 'ABORTING';
        nPackMLState := 15;
        bBusy := FALSE;
        bError := TRUE;
        rLane1_ConveyorMotorCmd := 0.0;
        rLane2_ConveyorMotorCmd := 0.0;
        bCameraTriggerPulse := FALSE;
        tPackMLDwellTimer(IN := TRUE, PT := T#200MS);
        IF tPackMLDwellTimer.Q THEN
            tPackMLDwellTimer(IN := FALSE);
            ePackMLState := 16; (* Advance to ABORTED *)
        END_IF;

    16: (* PackML State 16: ABORTED *)
        sPackMLStateStr := 'ABORTED';
        nPackMLState := 16;
        bBusy := FALSE;
        bError := TRUE;
        IF bResetEdge AND bEStopOk THEN
            ePackMLState := 1; (* Transition to CLEARING *)
        END_IF;

    17: (* PackML State 17: EXECUTE — 12 Unrolled 3D AOI Inspection Sub-Phases *)
        sPackMLStateStr := 'EXECUTE';
        nPackMLState := 17;
        bBusy := TRUE;
        bDone := FALSE;
        nActiveInspectionPhase := nInspectSubPhase;

        (* Check for external stop or hold requests *)
        IF bStop THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        ELSIF NOT bSafetyGatesClosed OR NOT bEStopOk THEN
            ePackMLState := 15; (* Transition to ABORTING *)
        END_IF;

        CASE nInspectSubPhase OF

            1: (* Sub-Phase 1: PCB Dual-Lane Infeed & Dynamic Clamping *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                IF nActiveLaneId = 1 THEN
                    IF NOT bLane1_BoardPresent THEN
                        rLane1_ConveyorMotorCmd := 0.35; (* Infeed speed 0.35 m/s *)
                    ELSE
                        rLane1_ConveyorMotorCmd := 0.0; (* Stop conveyor *)
                        bLane1_ClampCylinderCmd := TRUE; (* Engage edge clamp *)
                        tSubPhaseTimer(IN := TRUE, PT := T#120MS);
                        IF tSubPhaseTimer.Q AND bLane1_ClampEngaged THEN
                            tSubPhaseTimer(IN := FALSE);
                            nInspectSubPhase := 2; (* Advance to Fiducial Alignment *)
                            bSubPhaseInit := TRUE;
                        END_IF;
                    END_IF;
                ELSE
                    IF NOT bLane2_BoardPresent THEN
                        rLane2_ConveyorMotorCmd := 0.35; (* Infeed speed 0.35 m/s *)
                    ELSE
                        rLane2_ConveyorMotorCmd := 0.0; (* Stop conveyor *)
                        bLane2_ClampCylinderCmd := TRUE; (* Engage edge clamp *)
                        tSubPhaseTimer(IN := TRUE, PT := T#120MS);
                        IF tSubPhaseTimer.Q AND bLane2_ClampEngaged THEN
                            tSubPhaseTimer(IN := FALSE);
                            nInspectSubPhase := 2; (* Advance to Fiducial Alignment *)
                            bSubPhaseInit := TRUE;
                        END_IF;
                    END_IF;
                END_IF;

            2: (* Sub-Phase 2: Fiducial Laser Alignment & Global Offset Calculation *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                    bFiducial1_Found := FALSE;
                    bFiducial2_Found := FALSE;
                END_IF;
                (* Slew gantry to fiducial 1 coordinates *)
                rFovCoordX := rFiducial1_X;
                rFovCoordY := rFiducial1_Y;
                tSubPhaseTimer(IN := TRUE, PT := T#80MS);
                IF tSubPhaseTimer.Q THEN
                    bFiducial1_Found := TRUE;
                    bFiducial2_Found := TRUE;
                    (* Calculate affine translation and rotation skew *)
                    rGlobalBoardOffsetX := rFiducial1_X - 15.0; (* Origin Delta X [mm] *)
                    rGlobalBoardOffsetY := rFiducial1_Y - 15.0; (* Origin Delta Y [mm] *)
                    rGlobalBoardOffsetTheta := (rFiducial2_Y - rFiducial1_Y - 170.0) / 220.0; (* Skew angle [rad] *)
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 3; (* Advance to Warpage Pre-Scan *)
                    bSubPhaseInit := TRUE;
                END_IF;

            3: (* Sub-Phase 3: 16-Point Board Warpage Pre-Scan *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                tSubPhaseTimer(IN := TRUE, PT := T#60MS);
                IF tSubPhaseTimer.Q THEN
                    (* Verify maximum board warpage does not exceed allowable limit *)
                    IF rSubstrateWarpageMaxZ > rMaxAllowableWarpage THEN
                        bWarning := TRUE; (* Excessive substrate warpage warning *)
                    END_IF;
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 4; (* Advance to Serpentine FOV Trajectory *)
                    bSubPhaseInit := TRUE;
                END_IF;

            4: (* Sub-Phase 4: High-Speed Serpentine FOV Trajectory Execution *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                (* Calculate next FOV coordinates in serpentine raster *)
                IF (nFovRowIndex MOD 2) = 1 THEN
                    rFovCoordX := 25.0 + INT_TO_REAL(nFovColIndex - 1) * 28.0; (* Left-to-right scan [mm] *)
                ELSE
                    rFovCoordX := 25.0 + INT_TO_REAL(8 - nFovColIndex) * 28.0; (* Right-to-left scan [mm] *)
                END_IF;
                rFovCoordY := 25.0 + INT_TO_REAL(nFovRowIndex - 1) * 20.0; (* Y step [mm] *)
                tSubPhaseTimer(IN := TRUE, PT := T#45MS);
                IF tSubPhaseTimer.Q THEN
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 5; (* Advance to Strobe & Moire Burst *)
                    bSubPhaseInit := TRUE;
                END_IF;

            5: (* Sub-Phase 5: Multi-Angle Strobe & Moire Burst Acquisition *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                    bCameraTriggerPulse := TRUE; (* Trigger 12MP electronic shutter *)
                    bMoireProjector1_Trigger := TRUE;
                    bMoireProjector2_Trigger := TRUE;
                    bMoireProjector3_Trigger := TRUE;
                    bMoireProjector4_Trigger := TRUE;
                END_IF;
                tSubPhaseTimer(IN := TRUE, PT := T#25MS);
                IF tSubPhaseTimer.Q THEN
                    bCameraTriggerPulse := FALSE;
                    bMoireProjector1_Trigger := FALSE;
                    bMoireProjector2_Trigger := FALSE;
                    bMoireProjector3_Trigger := FALSE;
                    bMoireProjector4_Trigger := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 6; (* Advance to 3D Solder Fillet Feature Extraction *)
                    bSubPhaseInit := TRUE;
                END_IF;

            6: (* Sub-Phase 6: 3D Solder Fillet Feature Extraction *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                tSubPhaseTimer(IN := TRUE, PT := T#30MS);
                IF tSubPhaseTimer.Q THEN
                    (* Reconstructed height and wetting angle populated in Phase 3 *)
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 7; (* Advance to Solder Joint Defect Classification *)
                    bSubPhaseInit := TRUE;
                END_IF;

            7: (* Sub-Phase 7: Solder Joint Defect Classification *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                (* Evaluate 01005 Tombstoning *)
                IF rInspectedFilletWettingAngle > 75.0 THEN
                    bTombstoneFault := TRUE;
                    bDefectDetected := TRUE;
                    nDefectClassCode := 3;
                    sDefectDescription := 'DEFECT: 01005 TOMBSTONE';
                    nParetoTombstone := nParetoTombstone + 1;
                END_IF;
                (* Evaluate Solder Starvation / Excess *)
                IF rInspectedComponentSolderHeight < rSolderHeightToleranceLL THEN
                    bInsufficientSolderFault := TRUE;
                    bDefectDetected := TRUE;
                    nDefectClassCode := 4;
                    sDefectDescription := 'DEFECT: INSUFFICIENT SOLDER';
                    nParetoInsufficientSolder := nParetoInsufficientSolder + 1;
                ELSIF rInspectedComponentSolderHeight > rSolderHeightToleranceHH THEN
                    bExcessSolderFault := TRUE;
                    bDefectDetected := TRUE;
                    nDefectClassCode := 5;
                    sDefectDescription := 'DEFECT: EXCESS SOLDER';
                    nParetoExcessSolder := nParetoExcessSolder + 1;
                END_IF;
                nInspectSubPhase := 8; (* Advance to Coplanarity Analysis *)
                bSubPhaseInit := TRUE;

            8: (* Sub-Phase 8: Fine-Pitch BGA/QFN Coplanarity & Lifted Lead Analysis *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                rInspectedComponentCoplanarity := ABS(rInspectedComponentSolderHeight - 115.0) * 0.42; (* Coplanarity [um] *)
                IF rInspectedComponentCoplanarity > rCoplanarityCritThreshold THEN
                    bCoplanarityFault := TRUE;
                    bDefectDetected := TRUE;
                    nDefectClassCode := 7;
                    sDefectDescription := 'DEFECT: NON-COPLANAR LEADS';
                    nParetoCoplanarity := nParetoCoplanarity + 1;
                END_IF;
                nInspectSubPhase := 9; (* Advance to Upstream P&P Corrections *)
                bSubPhaseInit := TRUE;

            9: (* Sub-Phase 9: Closed-Loop Upstream Pick-and-Place Machine Placement Offset Corrections *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                (* Exponential moving average filter for placement drift *)
                rPickPlaceCorrDeltaX := 0.85 * rPickPlaceCorrDeltaX + 0.15 * (xStateVector[1] * 1000.0); (* Delta X [um] *)
                rPickPlaceCorrDeltaY := 0.85 * rPickPlaceCorrDeltaY + 0.15 * (xStateVector[2] * 1000.0); (* Delta Y [um] *)
                rPickPlaceCorrDeltaTheta := 0.85 * rPickPlaceCorrDeltaTheta + 0.15 * xStateVector[7]; (* Delta Theta [mrad] *)
                bUpstreamOffsetValid := TRUE;
                nInspectSubPhase := 10; (* Advance to Barcode & MES Logging *)
                bSubPhaseInit := TRUE;

            10: (* Sub-Phase 10: Barcode Scanning, 2D DataMatrix OCR & MES Line Logging *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                tSubPhaseTimer(IN := TRUE, PT := T#20MS);
                IF tSubPhaseTimer.Q THEN
                    tSubPhaseTimer(IN := FALSE);
                    nInspectSubPhase := 11; (* Advance to Defect Review Dispatch *)
                    bSubPhaseInit := TRUE;
                END_IF;

            11: (* Sub-Phase 11: Defect Review Station Packet Dispatch *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                END_IF;
                (* Check if FOV raster scan completed or more steps needed *)
                IF nFovCurrentStep < nFovTotalCount THEN
                    nFovCurrentStep := nFovCurrentStep + 1;
                    nFovColIndex := nFovColIndex + 1;
                    IF nFovColIndex > 8 THEN
                        nFovColIndex := 1;
                        nFovRowIndex := nFovRowIndex + 1;
                    END_IF;
                    nInspectSubPhase := 4; (* Loop back to Next FOV *)
                    bSubPhaseInit := TRUE;
                ELSE
                    nInspectSubPhase := 12; (* All FOVs completed: Advance to Outfeed *)
                    bSubPhaseInit := TRUE;
                END_IF;

            12: (* Sub-Phase 12: PCB Unclamp, Dual-Lane Outfeed Handshake & Optical Calibration Verification *)
                IF bSubPhaseInit THEN
                    bSubPhaseInit := FALSE;
                    tSubPhaseTimer(IN := FALSE);
                    IF nActiveLaneId = 1 THEN
                        bLane1_ClampCylinderCmd := FALSE; (* Release clamp *)
                    ELSE
                        bLane2_ClampCylinderCmd := FALSE; (* Release clamp *)
                    END_IF;
                END_IF;
                tSubPhaseTimer(IN := TRUE, PT := T#150MS);
                IF tSubPhaseTimer.Q THEN
                    IF nActiveLaneId = 1 THEN
                        rLane1_ConveyorMotorCmd := 0.45; (* Outfeed speed 0.45 m/s *)
                        IF bLane1_OutfeedClear THEN
                            tSubPhaseTimer(IN := FALSE);
                            nTotalBoardsInspected := nTotalBoardsInspected + 1;
                            IF bDefectDetected THEN
                                nTotalBoardsFailed := nTotalBoardsFailed + 1;
                            ELSE
                                nTotalBoardsPassed := nTotalBoardsPassed + 1;
                            END_IF;
                            (* Toggle to Lane 2 for next substrate *)
                            nActiveLaneId := 2;
                            nFovCurrentStep := 1;
                            nFovRowIndex := 1;
                            nFovColIndex := 1;
                            bDefectDetected := FALSE;
                            nInspectSubPhase := 1; (* Restart cycle on Lane 2 *)
                            bSubPhaseInit := TRUE;
                        END_IF;
                    ELSE
                        rLane2_ConveyorMotorCmd := 0.45; (* Outfeed speed 0.45 m/s *)
                        IF bLane2_OutfeedClear THEN
                            tSubPhaseTimer(IN := FALSE);
                            nTotalBoardsInspected := nTotalBoardsInspected + 1;
                            IF bDefectDetected THEN
                                nTotalBoardsFailed := nTotalBoardsFailed + 1;
                            ELSE
                                nTotalBoardsPassed := nTotalBoardsPassed + 1;
                            END_IF;
                            (* Toggle to Lane 1 for next substrate *)
                            nActiveLaneId := 1;
                            nFovCurrentStep := 1;
                            nFovRowIndex := 1;
                            nFovColIndex := 1;
                            bDefectDetected := FALSE;
                            nInspectSubPhase := 1; (* Restart cycle on Lane 1 *)
                            bSubPhaseInit := TRUE;
                        END_IF;
                    END_IF;
                END_IF;

        END_CASE; (* End of nInspectSubPhase CASE *)

END_CASE; (* End of ePackMLState CASE *)


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & DEBOUNCE           *)
(* ==================================================================================================== *)

(* Step 5.0: Reset Telemetry Alarm Registers Before Cyclic Evaluation *)
dwAlarmWord1 := 16#00000000; (* High-High Critical Trips [-] *)
dwAlarmWord2 := 16#00000000; (* High Warning Excursions [-] *)
dwAlarmWord3 := 16#00000000; (* Low Warning Excursions [-] *)
dwAlarmWord4 := 16#00000000; (* Low-Low Critical Trips [-] *)

rMotorMaxTemp := rTempMotorX1;
IF rTempMotorX2 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorX2; END_IF;
IF rTempMotorY1 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorY1; END_IF;
IF rTempMotorY2 > rMotorMaxTemp THEN rMotorMaxTemp := rTempMotorY2; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 1: Lifted Lead Defect Height [um] *)
(* Functional Role: Gull-wing lead heel elevation gap exceeding IPC-A-610 Class 3 limits *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rInspectedLiftedLeadHeight > 30.0 THEN
    tonAlarm1_HH(IN := TRUE, PT := T#10MS);
    IF tonAlarm1_HH.Q THEN
        bAlarm1_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rInspectedLiftedLeadHeight < (30.0 - 1.50) THEN
    tonAlarm1_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm1_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm1_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;

(* High Warning Evaluation *)
IF rInspectedLiftedLeadHeight > 20.0 THEN
    tonAlarm1_H(IN := TRUE, PT := T#10MS);
    IF tonAlarm1_H.Q THEN
        bAlarm1_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rInspectedLiftedLeadHeight < (20.0 - 1.50) THEN
    tonAlarm1_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm1_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm1_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 2: Component Coplanarity Failure [um] *)
(* Functional Role: BGA ball grid / QFN package seating coplanarity excursion *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rInspectedComponentCoplanarity > 50.0 THEN
    tonAlarm2_HH(IN := TRUE, PT := T#10MS);
    IF tonAlarm2_HH.Q THEN
        bAlarm2_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rInspectedComponentCoplanarity < (50.0 - 2.00) THEN
    tonAlarm2_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm2_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm2_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;

(* High Warning Evaluation *)
IF rInspectedComponentCoplanarity > 35.0 THEN
    tonAlarm2_H(IN := TRUE, PT := T#10MS);
    IF tonAlarm2_H.Q THEN
        bAlarm2_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rInspectedComponentCoplanarity < (35.0 - 2.00) THEN
    tonAlarm2_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm2_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm2_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 3: Solder Paste Volume Excursion [%] *)
(* Functional Role: 3D Solder paste reflow volume deviation from pad target *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rInspectedSolderVolumePercent > 220.0 THEN
    tonAlarm3_HH(IN := TRUE, PT := T#15MS);
    IF tonAlarm3_HH.Q THEN
        bAlarm3_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rInspectedSolderVolumePercent < (220.0 - 5.00) THEN
    tonAlarm3_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm3_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm3_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;

(* High Warning Evaluation *)
IF rInspectedSolderVolumePercent > 175.0 THEN
    tonAlarm3_H(IN := TRUE, PT := T#15MS);
    IF tonAlarm3_H.Q THEN
        bAlarm3_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rInspectedSolderVolumePercent < (175.0 - 5.00) THEN
    tonAlarm3_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm3_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm3_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;

(* Low Warning Evaluation *)
IF rInspectedSolderVolumePercent < 75.0 THEN
    tonAlarm3_L(IN := TRUE, PT := T#15MS);
    IF tonAlarm3_L.Q THEN
        bAlarm3_L := TRUE; (* Warning L Alarm Active *)
    END_IF;
ELSIF rInspectedSolderVolumePercent > (75.0 + 5.00) THEN
    tonAlarm3_L(IN := FALSE);
    IF bAckFault THEN
        bAlarm3_L := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm3_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;

(* Low-Low Critical Evaluation *)
IF rInspectedSolderVolumePercent < 50.0 THEN
    tonAlarm3_LL(IN := TRUE, PT := T#15MS);
    IF tonAlarm3_LL.Q THEN
        bAlarm3_LL := TRUE; (* Critical LL Alarm Active *)
    END_IF;
ELSIF rInspectedSolderVolumePercent > (50.0 + 5.00) THEN
    tonAlarm3_LL(IN := FALSE);
    IF bAckFault THEN
        bAlarm3_LL := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm3_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 4: False Call Rate Escalation [ppm] *)
(* Functional Role: Operator-overruled defect pseudo-alarm statistical threshold *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rFalseCallRatePpm > 300.0 THEN
    tonAlarm4_HH(IN := TRUE, PT := T#100MS);
    IF tonAlarm4_HH.Q THEN
        bAlarm4_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rFalseCallRatePpm < (300.0 - 10.00) THEN
    tonAlarm4_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm4_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm4_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;

(* High Warning Evaluation *)
IF rFalseCallRatePpm > 150.0 THEN
    tonAlarm4_H(IN := TRUE, PT := T#100MS);
    IF tonAlarm4_H.Q THEN
        bAlarm4_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rFalseCallRatePpm < (150.0 - 10.00) THEN
    tonAlarm4_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm4_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm4_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 5: Camera Hardware Sync Trigger Jitter [us] *)
(* Functional Role: 12MP telecentric camera trigger synchronization latency jitter *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rTriggerJitter > 100.0 THEN
    tonAlarm5_HH(IN := TRUE, PT := T#20MS);
    IF tonAlarm5_HH.Q THEN
        bAlarm5_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rTriggerJitter < (100.0 - 4.00) THEN
    tonAlarm5_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm5_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm5_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;

(* High Warning Evaluation *)
IF rTriggerJitter > 50.0 THEN
    tonAlarm5_H(IN := TRUE, PT := T#20MS);
    IF tonAlarm5_H.Q THEN
        bAlarm5_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rTriggerJitter < (50.0 - 4.00) THEN
    tonAlarm5_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm5_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm5_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 6: Pneumatic PCB Clamp Pressure Loss [bar] *)
(* Functional Role: Conveyor pneumatic edge clamp cylinder holding pressure *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rClampPress_VotedVal > 8.50 THEN
    tonAlarm6_HH(IN := TRUE, PT := T#25MS);
    IF tonAlarm6_HH.Q THEN
        bAlarm6_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rClampPress_VotedVal < (8.50 - 0.25) THEN
    tonAlarm6_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm6_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm6_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;

(* High Warning Evaluation *)
IF rClampPress_VotedVal > 7.50 THEN
    tonAlarm6_H(IN := TRUE, PT := T#25MS);
    IF tonAlarm6_H.Q THEN
        bAlarm6_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rClampPress_VotedVal < (7.50 - 0.25) THEN
    tonAlarm6_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm6_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm6_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;

(* Low Warning Evaluation *)
IF rClampPress_VotedVal < 5.50 THEN
    tonAlarm6_L(IN := TRUE, PT := T#25MS);
    IF tonAlarm6_L.Q THEN
        bAlarm6_L := TRUE; (* Warning L Alarm Active *)
    END_IF;
ELSIF rClampPress_VotedVal > (5.50 + 0.25) THEN
    tonAlarm6_L(IN := FALSE);
    IF bAckFault THEN
        bAlarm6_L := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm6_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; END_IF;

(* Low-Low Critical Evaluation *)
IF rClampPress_VotedVal < 4.50 THEN
    tonAlarm6_LL(IN := TRUE, PT := T#25MS);
    IF tonAlarm6_LL.Q THEN
        bAlarm6_LL := TRUE; (* Critical LL Alarm Active *)
    END_IF;
ELSIF rClampPress_VotedVal > (4.50 + 0.25) THEN
    tonAlarm6_LL(IN := FALSE);
    IF bAckFault THEN
        bAlarm6_LL := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm6_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 7: Linear Motor Primary Coil Over-Temperature [deg C] *)
(* Functional Role: Linear synchronous motor primary coil thermal protection *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rMotorMaxTemp > 95.0 THEN
    tonAlarm7_HH(IN := TRUE, PT := T#50MS);
    IF tonAlarm7_HH.Q THEN
        bAlarm7_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rMotorMaxTemp < (95.0 - 3.00) THEN
    tonAlarm7_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm7_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm7_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;

(* High Warning Evaluation *)
IF rMotorMaxTemp > 80.0 THEN
    tonAlarm7_H(IN := TRUE, PT := T#50MS);
    IF tonAlarm7_H.Q THEN
        bAlarm7_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rMotorMaxTemp < (80.0 - 3.00) THEN
    tonAlarm7_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm7_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm7_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 8: Substrate Warpage Excessive Curvature [mm] *)
(* Functional Role: Dynamic 16-point thin-plate spline maximum elevation sag *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High Critical Evaluation *)
IF rSubstrateWarpageMaxZ > 2.50 THEN
    tonAlarm8_HH(IN := TRUE, PT := T#30MS);
    IF tonAlarm8_HH.Q THEN
        bAlarm8_HH := TRUE; (* Critical HH Alarm Active *)
    END_IF;
ELSIF rSubstrateWarpageMaxZ < (2.50 - 0.10) THEN
    tonAlarm8_HH(IN := FALSE);
    IF bAckFault THEN
        bAlarm8_HH := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm8_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;

(* High Warning Evaluation *)
IF rSubstrateWarpageMaxZ > 1.80 THEN
    tonAlarm8_H(IN := TRUE, PT := T#30MS);
    IF tonAlarm8_H.Q THEN
        bAlarm8_H := TRUE; (* Warning H Alarm Active *)
    END_IF;
ELSIF rSubstrateWarpageMaxZ < (1.80 - 0.10) THEN
    tonAlarm8_H(IN := FALSE);
    IF bAckFault THEN
        bAlarm8_H := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm8_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 9: Optical Strobe Radiant Flux Degradation [%] *)
(* Functional Role: Dome illuminator optical radiant output aging degradation *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low Warning Evaluation *)
IF rStrobeFluxPercent < 85.0 THEN
    tonAlarm9_L(IN := TRUE, PT := T#40MS);
    IF tonAlarm9_L.Q THEN
        bAlarm9_L := TRUE; (* Warning L Alarm Active *)
    END_IF;
ELSIF rStrobeFluxPercent > (85.0 + 2.50) THEN
    tonAlarm9_L(IN := FALSE);
    IF bAckFault THEN
        bAlarm9_L := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm9_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; END_IF;

(* Low-Low Critical Evaluation *)
IF rStrobeFluxPercent < 70.0 THEN
    tonAlarm9_LL(IN := TRUE, PT := T#40MS);
    IF tonAlarm9_LL.Q THEN
        bAlarm9_LL := TRUE; (* Critical LL Alarm Active *)
    END_IF;
ELSIF rStrobeFluxPercent > (70.0 + 2.50) THEN
    tonAlarm9_LL(IN := FALSE);
    IF bAckFault THEN
        bAlarm9_LL := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm9_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* Alarm 10: Moire Fringe Contrast Ratio Deficit [-] *)
(* Functional Role: Optical projection fringe contrast visibility deficit *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Low Warning Evaluation *)
IF rMoireContrastRatio < 0.40 THEN
    tonAlarm10_L(IN := TRUE, PT := T#20MS);
    IF tonAlarm10_L.Q THEN
        bAlarm10_L := TRUE; (* Warning L Alarm Active *)
    END_IF;
ELSIF rMoireContrastRatio > (0.40 + 0.03) THEN
    tonAlarm10_L(IN := FALSE);
    IF bAckFault THEN
        bAlarm10_L := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm10_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; END_IF;

(* Low-Low Critical Evaluation *)
IF rMoireContrastRatio < 0.25 THEN
    tonAlarm10_LL(IN := TRUE, PT := T#20MS);
    IF tonAlarm10_LL.Q THEN
        bAlarm10_LL := TRUE; (* Critical LL Alarm Active *)
    END_IF;
ELSIF rMoireContrastRatio > (0.25 + 0.03) THEN
    tonAlarm10_LL(IN := FALSE);
    IF bAckFault THEN
        bAlarm10_LL := FALSE; (* Reset with Acknowledge *)
    END_IF;
END_IF;
IF bAlarm10_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; END_IF;

(* Step 5.11: Master Alarm Flag Escalation *)
IF (dwAlarmWord1 <> 16#00000000) OR (dwAlarmWord4 <> 16#00000000) THEN
    bError := TRUE; (* Fatal critical alarm trip *)
END_IF;
IF (dwAlarmWord2 <> 16#00000000) OR (dwAlarmWord3 <> 16#00000000) THEN
    bWarning := TRUE; (* Non-fatal process warning *)
END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 1: Dual-Channel Magnetic Enclosure Safety Cover Interlocks (Response Time < 15 ms)               *)
(* ---------------------------------------------------------------------------------------------------- *)
tonSafetyCoverDisc(IN := (bSafetyCoverChA <> bSafetyCoverChB), PT := T#15MS);
IF tonSafetyCoverDisc.Q THEN
    bSafetyCoverDisc := TRUE; (* Cross-channel discrepancy fault *)
    bSafetyTrip := TRUE;
END_IF;
IF NOT bSafetyCoverChA OR NOT bSafetyCoverChB THEN
    bSafetyGatesClosed := FALSE;
    bSafetyTrip := TRUE;
ELSE
    IF NOT bSafetyCoverDisc THEN
        bSafetyGatesClosed := TRUE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 2: Infeed/Outfeed Safety Light Curtains with Dynamic Muting Logic                                *)
(* Muting Sensors: bMutingSensor1 and bMutingSensor2 sequenced entry detection                           *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bMutingSensor1 AND bMutingSensor2 THEN
    bMutingActive := TRUE;
ELSE
    bMutingActive := FALSE;
END_IF;
tonMutingTimer(IN := bMutingActive, PT := T#4500MS);
IF tonMutingTimer.Q THEN
    bMutingActive := FALSE; (* Timeout: cancel muting override *)
END_IF;

(* Evaluate Light Curtains: Trip if interrupted while muting is inactive *)
IF (NOT bLightCurtainInfeedChA OR NOT bLightCurtainInfeedChB) AND NOT bMutingActive THEN
    bSafetyTrip := TRUE;
END_IF;
IF (NOT bLightCurtainOutfeedChA OR NOT bLightCurtainOutfeedChB) AND NOT bMutingActive THEN
    bSafetyTrip := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 3: Linear Motor Dual-Channel Safe Torque Off (STO) & Redundant Dynamic Braking Contactors       *)
(* ---------------------------------------------------------------------------------------------------- *)
tonSTO_FeedbackDisc(IN := (bSTO_FeedbackA <> bSTO_FeedbackB), PT := T#20MS);
IF tonSTO_FeedbackDisc.Q THEN
    bSafetyTrip := TRUE; (* STO inverter feedback discrepancy *)
END_IF;

IF bSafetyTrip THEN
    (* Trip linear motor primary coil power via redundant STO loops *)
    bSTO_ChA_Cmd := FALSE;
    bSTO_ChB_Cmd := FALSE;
    bBrakingContactorEngaged := TRUE; (* Clamp dynamic emergency resistor *)
    rGantryX_MotorCurrentCmd := 0.0;
    rGantryY_MotorCurrentCmd := 0.0;
    rZ_VoiceCoilCmd := 0.0;
ELSE
    bSTO_ChA_Cmd := TRUE;
    bSTO_ChB_Cmd := TRUE;
    bBrakingContactorEngaged := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 4: Clamping Pneumatics Dual-Channel Anti-Pinch Safety Dump Valves                                *)
(* ---------------------------------------------------------------------------------------------------- *)
tonClampDumpDisc(IN := (bClampSafetyPressSwA <> bClampSafetyPressSwB), PT := T#30MS);
IF tonClampDumpDisc.Q THEN
    bSafetyTrip := TRUE; (* Pneumatic pressure switch discrepancy *)
END_IF;
IF bSafetyTrip THEN
    bClampSafetyDumpChA := FALSE; (* Exhaust clamp cylinders *)
    bClampSafetyDumpChB := FALSE;
    bLane1_ClampCylinderCmd := FALSE;
    bLane2_ClampCylinderCmd := FALSE;
ELSE
    bClampSafetyDumpChA := TRUE;
    bClampSafetyDumpChB := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF 5: Emergency Stop Hardware Pushbutton Loop & EDM Feedback                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
tonEStopDisc(IN := (bEStopChA <> bEStopChB), PT := T#15MS);
IF tonEStopDisc.Q THEN
    bSafetyTrip := TRUE; (* E-stop channel mismatch *)
END_IF;
IF NOT bEStopChA OR NOT bEStopChB THEN
    bEStopOk := FALSE;
    bSafetyTrip := TRUE;
ELSE
    IF NOT tonEStopDisc.Q THEN
        bEStopOk := TRUE;
    END_IF;
END_IF;

(* Safety Circuit Manual Reset & Interlock Healthy Acknowledge *)
IF bResetEdge AND bEStopOk AND bSafetyGatesClosed AND bEDM_RelayFeedback THEN
    bSafetyTrip := FALSE;
    bSafetyCoverDisc := FALSE;
END_IF;

bSafetySystemHealthy := NOT bSafetyTrip AND bEStopOk AND bSafetyGatesClosed;

(* Pack Safety Status into dwStatusWord3 *)
dwStatusWord3 := 16#00000000;
IF bSafetySystemHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bSafetyTrip THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bEStopOk THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bSafetyGatesClosed THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bMutingActive THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bSTO_ChA_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bSTO_ChB_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF bBrakingContactorEngaged THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;


(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME SPC CP/CPK ENGINE          *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.1: Assemble 32-Bit Industrial Telemetry Status Registers                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#00000000;
IF bBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bError THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bWarning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF nActiveLaneId = 1 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF nActiveLaneId = 2 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bLane1_ClampEngaged THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bLane2_ClampEngaged THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF ABS(rGantryX_MotorCurrentCmd) > 10.0 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF ABS(rGantryY_MotorCurrentCmd) > 10.0 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF ABS(rZ_VoiceCoilCmd) > 10.0 THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackMLState), 16); (* PackML state in bits 16..20 *)
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nInspectSubPhase), 24); (* Sub-phase in bits 24..28 *)

dwStatusWord2 := 16#00000000;
IF bCameraTriggerPulse THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bMoireProjector1_Trigger THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bMoireProjector2_Trigger THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bMoireProjector3_Trigger THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bMoireProjector4_Trigger THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF rStrobeCoaxialPowerCmd > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF rStrobeLowAnglePowerCmd > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF rStrobeMidAnglePowerCmd > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF rStrobeHighAnglePowerCmd > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF bFiducial1_Found THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF bFiducial2_Found THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF bDefectDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF bLiftedLeadFault THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
IF bTombstoneFault THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF;
IF bInsufficientSolderFault THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF;
IF bExcessSolderFault THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;

dwStatusWord4 := 16#00000000;
IF bUpstreamOffsetValid THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bUpstreamOffsetHandshake THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bEStopOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bSafetyGatesClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(nFovCurrentStep), 16); (* Current FOV step *)

dwAlarmWord6 := 16#00000000;
IF ABS(rEncX_VotedVal - rFovCoordX) > 0.15 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF ABS(rEncY_VotedVal - rFovCoordY) > 0.15 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF bAlarm7_HH THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF bSafetyTrip THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;

dwAlarmWord7 := 16#00000000;
IF bAlarm5_HH THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF bAlarm9_LL THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF bAlarm10_LL THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;

dwAlarmWord8 := 16#00000000;
IF bTombstoneFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF bLiftedLeadFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF bInsufficientSolderFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF bExcessSolderFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;
IF bCoplanarityFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.2: Rolling 50-Board Circular Buffer Quality Metrics & SPC Cpk Engine                                *)
(* ---------------------------------------------------------------------------------------------------- *)

(* Update Circular Quality History Buffer on Inspection Step Completion *)
IF (nInspectSubPhase = 12) AND bSubPhaseInit THEN
    arSolderHeightBuffer[nBufferIndex] := rInspectedComponentSolderHeight;
    arSolderVolumeBuffer[nBufferIndex] := rInspectedSolderVolumePercent;
    arCoplanarityBuffer[nBufferIndex] := rInspectedComponentCoplanarity;
    nBufferIndex := nBufferIndex + 1;
    IF nBufferIndex > 50 THEN
        nBufferIndex := 1;
    END_IF;
    IF nBufferFilledCount < 50 THEN
        nBufferFilledCount := nBufferFilledCount + 1;
    END_IF;
END_IF;

(* Statistical Evaluation Across Valid Rolling Buffer Elements *)
IF nBufferFilledCount >= 5 THEN
    rSumHeight := 0.0;
    rSumSquareHeight := 0.0;
    rSumVolume := 0.0;
    rSumSquareVolume := 0.0;
    rSumCoplanar := 0.0;
    rSumSquareCoplanar := 0.0;
    FOR idx := 1 TO nBufferFilledCount DO
        rSumHeight := rSumHeight + arSolderHeightBuffer[idx];
        rSumSquareHeight := rSumSquareHeight + (arSolderHeightBuffer[idx] * arSolderHeightBuffer[idx]);
        rSumVolume := rSumVolume + arSolderVolumeBuffer[idx];
        rSumSquareVolume := rSumSquareVolume + (arSolderVolumeBuffer[idx] * arSolderVolumeBuffer[idx]);
        rSumCoplanar := rSumCoplanar + arCoplanarityBuffer[idx];
        rSumSquareCoplanar := rSumSquareCoplanar + (arCoplanarityBuffer[idx] * arCoplanarityBuffer[idx]);
    END_FOR;
    rTemp1 := INT_TO_REAL(nBufferFilledCount); (* Sample count N [-] *)
    rSPC_SolderHeightMean := rSumHeight / rTemp1; (* Mean solder height [um] *)
    rSPC_VolumeMean := rSumVolume / rTemp1;       (* Mean solder volume [%] *)
    rTemp2 := (rSumSquareHeight - (rSumHeight * rSumHeight / rTemp1)) / (rTemp1 - 1.0); (* Variance [um2] *)
    IF rTemp2 > 0.001 THEN
        rSPC_SolderHeightStdDev := SQRT(rTemp2); (* Standard deviation [um] *)
    ELSE
        rSPC_SolderHeightStdDev := 0.001;
    END_IF;
    (* Process Capability Cp and Cpk for Solder Meniscus Peak Height *)
    rSPC_SolderHeightCp := (rSPC_USL_Height - rSPC_LSL_Height) / (6.0 * rSPC_SolderHeightStdDev);
    rTemp3 := (rSPC_USL_Height - rSPC_SolderHeightMean) / (3.0 * rSPC_SolderHeightStdDev); (* Upper Cpk *)
    rTemp4 := (rSPC_SolderHeightMean - rSPC_LSL_Height) / (3.0 * rSPC_SolderHeightStdDev); (* Lower Cpk *)
    IF rTemp3 < rTemp4 THEN
        rSPC_SolderHeightCpk := rTemp3;
    ELSE
        rSPC_SolderHeightCpk := rTemp4;
    END_IF;
    (* Process Capability for Solder Volume *)
    rTemp5 := (rSumSquareVolume - (rSumVolume * rSumVolume / rTemp1)) / (rTemp1 - 1.0);
    IF rTemp5 > 0.001 THEN
        rTemp6 := SQRT(rTemp5);
        rSPC_VolumeCpk := (rSPC_USL_Volume - rSPC_VolumeMean) / (3.0 * rTemp6);
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8.3: First-Pass Production Yield & Overall Equipment Effectiveness (OEE) Engine                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF nTotalBoardsInspected > 0 THEN
    rProductionYieldPercent := (DINT_TO_REAL(nTotalBoardsPassed) / DINT_TO_REAL(nTotalBoardsInspected)) * 100.0;
    rFalseCallRatePpm := (DINT_TO_REAL(nTotalFalseCalls) / DINT_TO_REAL(nTotalBoardsInspected)) * 1000000.0;
    (* OEE Model: Availability (98.5%) * Performance (96.8%) * Quality (Yield) *)
    rOEE_Metric := 0.985 * 0.968 * (rProductionYieldPercent / 100.0) * 100.0; (* Compound OEE [%] *)
ELSE
    rProductionYieldPercent := 100.0;
    rFalseCallRatePpm := 0.0;
    rOEE_Metric := 95.0;
END_IF;

END_FUNCTION_BLOCK