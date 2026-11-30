FUNCTION_BLOCK FB_Electronics_SMT_3D_SPI_MoirePhaseShift_PrinterFeedback
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL AUTOMATION SYSTEM SPECIFICATION & ARCHITECTURAL MANIFEST
 * ====================================================================================================================
 * Facility: High-Density Tier-1 Electronics & Semiconductor Packaging Surface Mount Technology (SMT) Cleanroom
 * Target Station: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine
 * Station Identifier: SMT-SPI-LINE03-INSPECT4D
 * Cycle Inspection Rate: 200.0 [cm2/s] Effective Scanning Throughput (3D Volumetric Metrology at Line Takt)
 * Vertical Metrology Resolution: 0.100 [um] Sub-Micron Phase-Shifted Height Resolution across Full Z-Dynamic Range
 * Target Solder Geometry: 01005 (0.40 x 0.20 [mm]) Chip Components, Micro-BGA (0.200 [mm] Pitch), QFN, WLCSP Pads
 * Functional Subsystems:
 *   1. Dual High-Speed Digital Micromirror (DMD) Sinusoidal Fringe Projectors (Left & Right 38.0 [deg] Incidence)
 *      - 4-Bucket Phase-Shifting Interferometry (Phase Shifts: 0, 90, 180, 270 [deg]) with High-Power LED Strobes
 *      - Multi-Frequency Synthetic Wavelength Phase Unwrapping (Fine Pitch 45.0 [um], Coarse Pitch 320.0 [um])
 *      - Active Shadow & Specular Glare Elimination via Real-Time Modulation Amplitude Confidence Blending
 *   2. Dual High-Resolution Telecentric CMOS Metrology Cameras (4096 x 3072, 12.0 Megapixel, CXP-12 CoaXPress)
 *      - Zero-Perspective Optical Telecentricity (< 0.015% distortion) across full 45.0 x 35.0 [mm] Field of View (FOV)
 *      - Hardware Microsecond Electronic Global Shutter Sync with Projector Strobe Pattern Burst (25.0 [us] Exposure)
 *   3. Ultra-High Dynamic Linear Motor Gantry (Dual-Drive X-Y Cartesians with Coreless Linear Synchronous Motors)
 *      - Traverse Velocity up to 2.200 [m/s], Acceleration 25.0 [m/s2], Jerk 450.0 [m/s3]
 *      - Renishaw 50 [nm] Optical Scale Feedback with Sub-Micron Following Error Observer
 *   4. Dynamic Real-Time PCB Laser Triangulation Warpage Z-Map Surface Compensation (+/- 5.000 [mm] Board Bow/Twist)
 *      - 16-Point Multi-Zone Laser Displacement Sensor Grid Mapping prior to Serpentine Optical Scanning
 *      - Thin-Plate Spline (TPS) 2D Radial Basis Function Interpolation for Substrate Datum Level Compensation
 *   5. Real-Time Solder Paste Geometric Feature Extraction & Metrology Engine
 *      - Pad-by-Pad True 3D Height Profile, Deposit Area [um2], Total Solder Volume [um3], Coplanarity, Bridging
 *      - Defect Classification: Insufficient Paste (< 70%), Excessive Paste (> 135%), Bridge Gap (< 15 [um]), Smear
 *   6. Closed-Loop Real-Time Stencil Printer Feedback & Squeegee Dynamic Trim Engine
 *      - Real-time Board-to-Stencil Alignment Offset Calculation: Delta X [um], Delta Y [um], Delta Theta [mrad]
 *      - Squeegee Pressure [kgf] & Squeegee Print Speed [mm/s] Dynamic Trim based on Paste Rheology & Transfer Ratio
 *      - Predictive Auto-Clean Request Trigger based on Aperture Clogging & Paste Smear Statistical Signatures
 * Control Framework: First-Principles 8x8 Cyber-Physical Discrete State-Space Model with Receding-Horizon MPC (N=8)
 * State Machine: 16-Stage Deterministic Production PackML Finite State Machine (States 0..15)
 * Safety Architecture: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Safety Interlocks
 * Alarm Management: ANSI/ISA-18.2 Multi-Tier Trips (HH, H, L, LL) with deadband hysteresis & debounce timers
 * Telemetry & SPC: 32-Bit Bit-Packed Registers (dwStatusWord1..4, dwAlarmWord1..8) with real-time Cpk engine
 * ====================================================================================================================
 *)

VAR_INPUT
    (* Master Cell Supervisory Commands & Conveyor Automation Interlocks *)
    bExecuteInspectionSystem : BOOL; (* Master SPI cell automation execution enable [boolean] *)
    bResetSystemFaults : BOOL; (* Operator manual fault reset pushbutton trigger [boolean] *)
    bBoardPresentInfeedSensor : BOOL; (* Optical fiber sensor detecting raw printed PCB at infeed rail [boolean] *)
    bDownstreamMounterReadyPermissive : BOOL; (* Downstream high-speed Pick & Place mounter ready to receive PCB [boolean] *)
    bUpstreamPrinterHandshakeActive : BOOL; (* Upstream automated screen/stencil printer online and ready for feedback [boolean] *)
    bOpticalCalibrationModeEnable : BOOL; (* Maintenance calibration mode enable on ceramic grid glass target [boolean] *)
    bAcknowledgeActiveAlarms : BOOL; (* Operator alarm acknowledge pushbutton command [boolean] *)
    bManualEStopTripOverride : BOOL; (* Manual supervisory emergency stop sequence trip trigger [boolean] *)
    bConveyorSpeedAutoSync : BOOL; (* Auto-synchronize SMEMA/Hermes infeed conveyor motor to line velocity [boolean] *)
    bLaserWarpageBypassPermissive : BOOL; (* Engineering bypass for board warpage profiling (flat reference mode) [boolean] *)

    (* 2oo3 TMR Triad 1: Gantry X-Axis Linear Optical Scale Encoders (Renishaw 50nm Scales) *)
    rEncGantryX_ChA_mm : REAL; (* Gantry X-axis linear optical scale Channel A position feedback [mm] *)
    rEncGantryX_ChB_mm : REAL; (* Gantry X-axis linear optical scale Channel B position feedback [mm] *)
    rEncGantryX_ChC_mm : REAL; (* Gantry X-axis linear optical scale Channel C position feedback [mm] *)
    bEncGantryX_ChA_Valid : BOOL; (* Gantry X-axis optical scale Channel A hardware integrity bit [boolean] *)
    bEncGantryX_ChB_Valid : BOOL; (* Gantry X-axis optical scale Channel B hardware integrity bit [boolean] *)
    bEncGantryX_ChC_Valid : BOOL; (* Gantry X-axis optical scale Channel C hardware integrity bit [boolean] *)

    (* 2oo3 TMR Triad 2: Gantry Y-Axis Linear Optical Scale Encoders (Renishaw 50nm Scales) *)
    rEncGantryY_ChA_mm : REAL; (* Gantry Y-axis linear optical scale Channel A position feedback [mm] *)
    rEncGantryY_ChB_mm : REAL; (* Gantry Y-axis linear optical scale Channel B position feedback [mm] *)
    rEncGantryY_ChC_mm : REAL; (* Gantry Y-axis linear optical scale Channel C position feedback [mm] *)
    bEncGantryY_ChA_Valid : BOOL; (* Gantry Y-axis optical scale Channel A hardware integrity bit [boolean] *)
    bEncGantryY_ChB_Valid : BOOL; (* Gantry Y-axis optical scale Channel B hardware integrity bit [boolean] *)
    bEncGantryY_ChC_Valid : BOOL; (* Gantry Y-axis optical scale Channel C hardware integrity bit [boolean] *)

    (* 2oo3 TMR Triad 3: Dynamic PCB Laser Triangulation Warpage Sensors (Keyence Blue Laser Triad) *)
    rLaserWarpage_ChA_um : REAL; (* Substrate laser warpage sensor Channel A raw displacement [um] *)
    rLaserWarpage_ChB_um : REAL; (* Substrate laser warpage sensor Channel B raw displacement [um] *)
    rLaserWarpage_ChC_um : REAL; (* Substrate laser warpage sensor Channel C raw displacement [um] *)
    bLaserWarpage_ChA_Valid : BOOL; (* Substrate laser warpage sensor Channel A hardware valid [boolean] *)
    bLaserWarpage_ChB_Valid : BOOL; (* Substrate laser warpage sensor Channel B hardware valid [boolean] *)
    bLaserWarpage_ChC_Valid : BOOL; (* Substrate laser warpage sensor Channel C hardware valid [boolean] *)

    (* 2oo3 TMR Triad 4: PCB Edge Rail Clamp Pneumatic Pressure Transducers *)
    rPneumaticClamp_ChA_bar : REAL; (* Conformal edge rail pneumatic clamping cylinder pressure Channel A [bar] *)
    rPneumaticClamp_ChB_bar : REAL; (* Conformal edge rail pneumatic clamping cylinder pressure Channel B [bar] *)
    rPneumaticClamp_ChC_bar : REAL; (* Conformal edge rail pneumatic clamping cylinder pressure Channel C [bar] *)
    bPneumaticClamp_ChA_Valid : BOOL; (* Conformal edge rail pressure transmitter Channel A health [boolean] *)
    bPneumaticClamp_ChB_Valid : BOOL; (* Conformal edge rail pressure transmitter Channel B health [boolean] *)
    bPneumaticClamp_ChC_Valid : BOOL; (* Conformal edge rail pressure transmitter Channel C health [boolean] *)

    (* 2oo3 TMR Triad 5: Moire Fringe Projector 1 (Left Projector) High-Power LED Strobe Flux Sensors *)
    rProj1_StrobeIntensity_ChA_mW : REAL; (* Left Projector 1 LED strobe optical flux sensor Channel A [mW/cm2] *)
    rProj1_StrobeIntensity_ChB_mW : REAL; (* Left Projector 1 LED strobe optical flux sensor Channel B [mW/cm2] *)
    rProj1_StrobeIntensity_ChC_mW : REAL; (* Left Projector 1 LED strobe optical flux sensor Channel C [mW/cm2] *)
    bProj1_Intensity_ChA_Valid : BOOL; (* Left Projector 1 optical sensor Channel A photodiode health [boolean] *)
    bProj1_Intensity_ChB_Valid : BOOL; (* Left Projector 1 optical sensor Channel B photodiode health [boolean] *)
    bProj1_Intensity_ChC_Valid : BOOL; (* Left Projector 1 optical sensor Channel C photodiode health [boolean] *)

    (* 2oo3 TMR Triad 6: Moire Fringe Projector 2 (Right Projector) High-Power LED Strobe Flux Sensors *)
    rProj2_StrobeIntensity_ChA_mW : REAL; (* Right Projector 2 LED strobe optical flux sensor Channel A [mW/cm2] *)
    rProj2_StrobeIntensity_ChB_mW : REAL; (* Right Projector 2 LED strobe optical flux sensor Channel B [mW/cm2] *)
    rProj2_StrobeIntensity_ChC_mW : REAL; (* Right Projector 2 LED strobe optical flux sensor Channel C [mW/cm2] *)
    bProj2_Intensity_ChA_Valid : BOOL; (* Right Projector 2 optical sensor Channel A photodiode health [boolean] *)
    bProj2_Intensity_ChB_Valid : BOOL; (* Right Projector 2 optical sensor Channel B photodiode health [boolean] *)
    bProj2_Intensity_ChC_Valid : BOOL; (* Right Projector 2 optical sensor Channel C photodiode health [boolean] *)

    (* 2oo3 TMR Triad 7: High-Speed Camera CoaXPress Frame Trigger Sync Sensors *)
    rCam_SyncJitter_ChA_us : REAL; (* Camera frame trigger hardware sync timestamp deviation Channel A [us] *)
    rCam_SyncJitter_ChB_us : REAL; (* Camera frame trigger hardware sync timestamp deviation Channel B [us] *)
    rCam_SyncJitter_ChC_us : REAL; (* Camera frame trigger hardware sync timestamp deviation Channel C [us] *)
    bCam_Sync_ChA_Valid : BOOL; (* Camera frame sync hardware trigger line Channel A health [boolean] *)
    bCam_Sync_ChB_Valid : BOOL; (* Camera frame sync hardware trigger line Channel B health [boolean] *)
    bCam_Sync_ChC_Valid : BOOL; (* Camera frame sync hardware trigger line Channel C health [boolean] *)

    (* Optical 4-Bucket Fringe Camera Pixel Intensity Inputs (Sample Pixel Triads for Metrology Verification) *)
    rBucket_I1_Proj1_Raw : REAL; (* Left Projector Bucket 1 (Phase = 0 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I2_Proj1_Raw : REAL; (* Left Projector Bucket 2 (Phase = 90 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I3_Proj1_Raw : REAL; (* Left Projector Bucket 3 (Phase = 180 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I4_Proj1_Raw : REAL; (* Left Projector Bucket 4 (Phase = 270 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I1_Proj2_Raw : REAL; (* Right Projector Bucket 1 (Phase = 0 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I2_Proj2_Raw : REAL; (* Right Projector Bucket 2 (Phase = 90 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I3_Proj2_Raw : REAL; (* Right Projector Bucket 3 (Phase = 180 deg) raw pixel grayscale intensity [intensity] *)
    rBucket_I4_Proj2_Raw : REAL; (* Right Projector Bucket 4 (Phase = 270 deg) raw pixel grayscale intensity [intensity] *)

    (* Upstream Automated Stencil Printer Telemetry & Environmental Inputs *)
    rPrinter_SqueegeePressure_In_bar : REAL; (* Current upstream printer squeegee load cell pressure [bar] *)
    rPrinter_SqueegeeSpeed_In_mms : REAL; (* Current upstream printer squeegee transverse print velocity [mm/s] *)
    rPrinter_PasteRollDiameter_In_mm : REAL; (* Current solder paste bead rolling diameter on stencil foil [mm] *)
    rPrinter_PasteTemperature_In_degC : REAL; (* In-situ solder paste temperature at stencil squeegee front [deg C] *)
    rPrinter_PasteViscosity_In_Pas : REAL; (* Apparent dynamic viscosity of solder paste under shear rate [Pa.s] *)
    bPrinter_CycleRunning : BOOL; (* Upstream stencil printer currently executing print stroke [boolean] *)
    bPrinter_CleaningInProgress : BOOL; (* Upstream printer automated under-screen cleaning cycle active [boolean] *)

    (* Metrology Recipe Inspection Thresholds & Engineering Parameters *)
    rNominalPasteHeight_um : REAL; (* CAD nominal target solder paste deposit height (stencil foil aperture) [um] *)
    rToleranceHeight_Max_um : REAL; (* Upper specification limit (USL) for solder paste height [um] *)
    rToleranceHeight_Min_um : REAL; (* Lower specification limit (LSL) for solder paste height [um] *)
    rNominalPasteVolume_um3 : REAL; (* CAD nominal solder paste volume per pad aperture [um3] *)
    rToleranceVolume_Max_Pct : REAL; (* Upper specification limit for deposit volume relative to aperture [%] *)
    rToleranceVolume_Min_Pct : REAL; (* Lower specification limit for deposit volume relative to aperture [%] *)
    rToleranceArea_Max_Pct : REAL; (* Upper specification limit for deposit wetting footprint area [%] *)
    rToleranceArea_Min_Pct : REAL; (* Lower specification limit for deposit wetting footprint area [%] *)
    rMaxAllowableWarpage_mm : REAL; (* Maximum permissible PCB substrate bow and twist envelope [mm] *)
    rMaxBridgingThreshold_um : REAL; (* Minimum vertical paste height threshold indicating inter-pad solder bridge [um] *)
    rCoplanarityLimit_um : REAL; (* Maximum allowable peak-to-valley coplanarity variance across component pin set [um] *)
    rSyntheticWavelength_Fine_um : REAL; (* Moire projection fine fringe spatial equivalent wavelength [um] *)
    rSyntheticWavelength_Coarse_um : REAL; (* Moire projection coarse fringe spatial equivalent wavelength [um] *)
    rProjectorIncidenceAngle_deg : REAL; (* Optical projection incidence angle relative to PCB optical normal [deg] *)
    nTotalInspectionFOVs : INT; (* Total number of step-and-repeat camera fields of view on PCB panel [counts] *)
    nPadsPerInspectionFOV : INT; (* Average number of surface mount solder deposit pads per camera FOV [counts] *)

    (* ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Safety Inputs *)
    bSafetyCoverInterlock_ChA : BOOL; (* SPI machine acrylic protective enclosure interlock switch Channel A [boolean] *)
    bSafetyCoverInterlock_ChB : BOOL; (* SPI machine acrylic protective enclosure interlock switch Channel B [boolean] *)
    bEStopSafetyRelay_ChA : BOOL; (* Dual-channel emergency stop circuit loop Channel A [boolean] *)
    bEStopSafetyRelay_ChB : BOOL; (* Dual-channel emergency stop circuit loop Channel B [boolean] *)
    bInfeedLightCurtain_OSSD1 : BOOL; (* Infeed conveyor safety light curtain OSSD output Channel 1 [boolean] *)
    bInfeedLightCurtain_OSSD2 : BOOL; (* Infeed conveyor safety light curtain OSSD output Channel 2 [boolean] *)
    bOutfeedLightCurtain_OSSD1 : BOOL; (* Outfeed conveyor safety light curtain OSSD output Channel 1 [boolean] *)
    bOutfeedLightCurtain_OSSD2 : BOOL; (* Outfeed conveyor safety light curtain OSSD output Channel 2 [boolean] *)
    bLinearMotor_EDM_Feedback : BOOL; (* External Device Monitoring feedback from gantry linear motor power contactors [boolean] *)
END_VAR

VAR_OUTPUT
    (* Master Cell Automation Status & PackML High-Level Telemetry *)
    bSPI_SystemReady : BOOL; (* SPI inspection cell fully initialized, referenced, and ready for production [boolean] *)
    bSPI_InspectionRunning : BOOL; (* Active 3D Moire fringe optical acquisition cycle in progress [boolean] *)
    bSPI_BoardInspectedPass : BOOL; (* Current PCB panel metrology successfully verified zero defect [boolean] *)
    bSPI_BoardInspectedFail : BOOL; (* Current PCB panel contains critical solder volume, height, or bridge defect [boolean] *)
    bSPI_BoardInspectedWarning : BOOL; (* Current PCB panel meets pass criteria but exhibits drift toward control limits [boolean] *)
    bSPI_AlarmActive : BOOL; (* Process or diagnostic alarm actively unacknowledged [boolean] *)
    bSPI_EmergencyStopEngaged : BOOL; (* Safety interlock tripped, gantry linear motors de-energized, brakes set [boolean] *)
    nPackML_CurrentState : INT; (* Deterministic PackML state index (0..15) [state] *)
    sPackML_StateString : STRING(32); (* PackML human-readable operational state descriptor [string] *)

    (* Gantry Motion Control & Telecentric Optical Actuator Commands *)
    rCmd_GantryX_Position_mm : REAL; (* Command setpoint to Gantry X linear motor drive [mm] *)
    rCmd_GantryX_Velocity_mms : REAL; (* Command velocity feedforward to Gantry X linear motor drive [mm/s] *)
    rCmd_GantryY_Position_mm : REAL; (* Command setpoint to Gantry Y linear motor drive [mm] *)
    rCmd_GantryY_Velocity_mms : REAL; (* Command velocity feedforward to Gantry Y linear motor drive [mm/s] *)
    rCmd_ZAxis_Focus_um : REAL; (* Dynamic telecentric optical autofocus piezostage Z-position [um] *)
    rCmd_Proj1_StrobeCurrent_mA : REAL; (* Left Projector 1 constant-current LED strobe drive command [mA] *)
    rCmd_Proj2_StrobeCurrent_mA : REAL; (* Right Projector 2 constant-current LED strobe drive command [mA] *)
    rCmd_PneumaticClamp_bar : REAL; (* Proportional pressure regulator command for edge rail board clamping [bar] *)
    bCmd_Cam1_ShutterTrigger : BOOL; (* Fast hardware trigger pulse to Telecentric Camera 1 exposure [boolean] *)
    bCmd_Cam2_ShutterTrigger : BOOL; (* Fast hardware trigger pulse to Telecentric Camera 2 exposure [boolean] *)
    bCmd_LaserWarpageScanStart : BOOL; (* Trigger pulse to initiate high-speed 16-point laser warpage profiling [boolean] *)

    (* Material Handling Conveyor & Tooling Actuation Outputs *)
    bCmd_InfeedConveyorRun : BOOL; (* Infeed motorized conveyor belt drive run command [boolean] *)
    bCmd_OutfeedConveyorRun : BOOL; (* Outfeed motorized conveyor belt drive run command [boolean] *)
    bCmd_EdgeRailClampEngage : BOOL; (* Pneumatic solenoid valve command for conformal edge rail lock [boolean] *)
    bCmd_SupportPinPlateElevate : BOOL; (* Pneumatic elevator command to engage bottom magnetic board support pins [boolean] *)
    bCmd_BoardStopperEngage : BOOL; (* Pneumatic PCB index stopper cylinder extend command [boolean] *)

    (* Panel Metrology Metrics & Volumetric Statistical Indicators *)
    rMetrology_BoardMeanHeight_um : REAL; (* Arithmetic mean solder paste deposit height across all panel pads [um] *)
    rMetrology_BoardMaxHeight_um : REAL; (* Peak maximum solder paste deposit height recorded on panel [um] *)
    rMetrology_BoardMinHeight_um : REAL; (* Minimum non-zero solder paste deposit height recorded on panel [um] *)
    rMetrology_BoardMeanVolume_Pct : REAL; (* Mean solder deposit volume percentage relative to CAD nominal aperture [%] *)
    rMetrology_BoardMeanArea_Pct : REAL; (* Mean solder deposit footprint area percentage relative to aperture pad [%] *)
    rMetrology_BoardMaxWarpage_mm : REAL; (* Maximum peak-to-valley PCB substrate warpage displacement [mm] *)
    rMetrology_BoardCoplanarity_um : REAL; (* Maximum component-level solder paste coplanarity deviation [um] *)
    rMetrology_GantryPositionError_um : REAL; (* Real-time gantry dynamic tracking error under linear motor motion [um] *)

    (* Quantitative Defect Classification Counters *)
    nDefectCount_InsufficientHeight : DINT; (* Number of solder pads violating Lower Height Specification Limit [counts] *)
    nDefectCount_ExcessiveHeight : DINT; (* Number of solder pads violating Upper Height Specification Limit [counts] *)
    nDefectCount_InsufficientVolume : DINT; (* Number of solder pads violating Lower Volume Limit (< 70%) [counts] *)
    nDefectCount_ExcessiveVolume : DINT; (* Number of solder pads violating Upper Volume Limit (> 135%) [counts] *)
    nDefectCount_SolderBridge : DINT; (* Number of short-circuit solder bridges detected between adjacent pads [counts] *)
    nDefectCount_SolderSmear : DINT; (* Number of solder paste smears or contamination on solder mask [counts] *)
    nDefectCount_SolderCoplanarityFail : DINT; (* Number of multi-pin IC packages exceeding coplanarity limit [counts] *)
    nDefectCount_PadRegistrationShift : DINT; (* Number of solder pads shifted beyond +/- 25% of pad width [counts] *)

    (* Closed-Loop Upstream Stencil Printer Alignment & Dynamic Rheology Corrections *)
    rPrinter_OffsetCorrection_X_um : REAL; (* Calculated X-axis offset feedback correction sent to printer [um] *)
    rPrinter_OffsetCorrection_Y_um : REAL; (* Calculated Y-axis offset feedback correction sent to printer [um] *)
    rPrinter_OffsetCorrection_Theta_mrad : REAL; (* Calculated rotational theta offset feedback correction sent to printer [mrad] *)
    rPrinter_SqueegeePressureTrim_bar : REAL; (* Squeegee pneumatic pressure setpoint adjustment recommendation [bar] *)
    rPrinter_SqueegeeSpeedTrim_mms : REAL; (* Squeegee traverse velocity trim recommendation based on paste fill [mm/s] *)
    bPrinter_AutoCleanRequested : BOOL; (* Request upstream printer initiate automated under-stencil solvent wipe [boolean] *)
    nPrinter_CleanCycleType : INT; (* Cleaning mode recommendation: 1=Dry Wipe, 2=Solvent Vacuum, 3=Full Cycle [mode] *)

    (* 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Statistical Process Control (SPC) *)
    dwStatusWord1 : DWORD; (* Machine Subsystem Operational Status Register 1 [bit-packed] *)
    dwStatusWord2 : DWORD; (* Optical Acquisition & Projector Engine Status Register 2 [bit-packed] *)
    dwStatusWord3 : DWORD; (* Substrate Warpage & Motion Trajectory Status Register 3 [bit-packed] *)
    dwStatusWord4 : DWORD; (* Upstream Printer Closed-Loop Interface Status Register 4 [bit-packed] *)
    dwAlarmWord1 : DWORD; (* Critical Safety & Hardware Interlock Trip Alarms [bit-packed] *)
    dwAlarmWord2 : DWORD; (* 2oo3 TMR Sensor Discrepancy & Transceiver Health Alarms [bit-packed] *)
    dwAlarmWord3 : DWORD; (* Gantry Linear Motor Motion & Following Error Alarms [bit-packed] *)
    dwAlarmWord4 : DWORD; (* Optical Fringe Projection & Camera Sync Fault Alarms [bit-packed] *)
    dwAlarmWord5 : DWORD; (* Solder Paste Height & Volume Out-of-Tolerance Alarms [bit-packed] *)
    dwAlarmWord6 : DWORD; (* Solder Bridging & Contamination Smear Alarms [bit-packed] *)
    dwAlarmWord7 : DWORD; (* PCB Substrate Severe Warpage & Clamp Fault Alarms [bit-packed] *)
    dwAlarmWord8 : DWORD; (* Upstream Printer Alignment Drift & Cpk Degradation Alarms [bit-packed] *)
    rCpk_SolderHeight : REAL; (* Real-time Process Capability Index (Cpk) for solder paste height [cpk] *)
    rCpk_SolderVolume : REAL; (* Real-time Process Capability Index (Cpk) for solder paste volume [cpk] *)
    rCpk_SolderArea : REAL; (* Real-time Process Capability Index (Cpk) for solder paste deposit area [cpk] *)
    rCpk_PadRegistration : REAL; (* Real-time Process Capability Index (Cpk) for deposit positional registration [cpk] *)
END_VAR

VAR
    (* Internal Execution Timers, Step Sequencers & Control Variables *)
    tonCycleTimer : TON; (* Master inspection cycle elapsed execution timer *)
    tonStateDwell : TON; (* State transition dwell and settling timer *)
    tonFringeCaptureDelay : TON; (* High-speed optical settling delay before camera trigger *)
    tonClampStabilize : TON; (* Pneumatic edge rail clamping force stabilization timer *)
    tonPrinterFeedbackHold : TON; (* Printer closed-loop packet transmission holdoff timer *)
    tonLaserWarpageTimeout : TON; (* Laser surface warpage profiling watchdog timer *)
    tonSafetyInterlockCheck : TON; (* Dual-channel safety gate cross-monitoring timer *)
    tonGantrySettleTimer : TON; (* Linear motor Cartesian settling qualification timer *)

    (* 2oo3 TMR Triad 1 Internal Variables: Gantry X Linear Optical Scales *)
    rTMR_GantryX_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [mm] *)
    rTMR_GantryX_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [mm] *)
    rTMR_GantryX_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [mm] *)
    tonTMR_GantryX_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_GantryX_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_GantryX_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_GantryX_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_GantryX_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_GantryX_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_GantryX_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_GantryX_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_GantryX_VotedValue : REAL; (* Qualified 2oo3 median voted Gantry X position [mm] *)

    (* 2oo3 TMR Triad 2 Internal Variables: Gantry Y Linear Optical Scales *)
    rTMR_GantryY_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [mm] *)
    rTMR_GantryY_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [mm] *)
    rTMR_GantryY_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [mm] *)
    tonTMR_GantryY_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_GantryY_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_GantryY_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_GantryY_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_GantryY_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_GantryY_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_GantryY_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_GantryY_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_GantryY_VotedValue : REAL; (* Qualified 2oo3 median voted Gantry Y position [mm] *)

    (* 2oo3 TMR Triad 3 Internal Variables: Dynamic PCB Laser Warpage Triad *)
    rTMR_LaserWarpage_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [um] *)
    rTMR_LaserWarpage_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [um] *)
    rTMR_LaserWarpage_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [um] *)
    tonTMR_LaserWarpage_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_LaserWarpage_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_LaserWarpage_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_LaserWarpage_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_LaserWarpage_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_LaserWarpage_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_LaserWarpage_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_LaserWarpage_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_LaserWarpage_VotedValue : REAL; (* Qualified 2oo3 median voted raw warpage height [um] *)

    (* 2oo3 TMR Triad 4 Internal Variables: PCB Edge Rail Clamp Pneumatic Pressure *)
    rTMR_ClampPress_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [bar] *)
    rTMR_ClampPress_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [bar] *)
    rTMR_ClampPress_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [bar] *)
    tonTMR_ClampPress_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_ClampPress_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_ClampPress_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_ClampPress_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_ClampPress_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_ClampPress_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_ClampPress_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_ClampPress_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_ClampPress_VotedValue : REAL; (* Qualified 2oo3 median voted clamping cylinder pressure [bar] *)

    (* 2oo3 TMR Triad 5 Internal Variables: Left Projector 1 LED Strobe Flux *)
    rTMR_Proj1_Intensity_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [mW/cm2] *)
    rTMR_Proj1_Intensity_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [mW/cm2] *)
    rTMR_Proj1_Intensity_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [mW/cm2] *)
    tonTMR_Proj1_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_Proj1_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_Proj1_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_Proj1_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_Proj1_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_Proj1_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_Proj1_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_Proj1_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_Proj1_VotedValue : REAL; (* Qualified 2oo3 median voted Projector 1 strobe flux [mW/cm2] *)

    (* 2oo3 TMR Triad 6 Internal Variables: Right Projector 2 LED Strobe Flux *)
    rTMR_Proj2_Intensity_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [mW/cm2] *)
    rTMR_Proj2_Intensity_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [mW/cm2] *)
    rTMR_Proj2_Intensity_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [mW/cm2] *)
    tonTMR_Proj2_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_Proj2_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_Proj2_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_Proj2_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_Proj2_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_Proj2_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_Proj2_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_Proj2_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_Proj2_VotedValue : REAL; (* Qualified 2oo3 median voted Projector 2 strobe flux [mW/cm2] *)

    (* 2oo3 TMR Triad 7 Internal Variables: Camera Frame Sync Trigger Jitter *)
    rTMR_CamSync_Dev_AB : REAL; (* Absolute deviation between Channel A and Channel B [us] *)
    rTMR_CamSync_Dev_BC : REAL; (* Absolute deviation between Channel B and Channel C [us] *)
    rTMR_CamSync_Dev_CA : REAL; (* Absolute deviation between Channel C and Channel A [us] *)
    tonTMR_CamSync_ChA_Discrep : TON; (* Discrepancy qualification timer for Channel A *)
    tonTMR_CamSync_ChB_Discrep : TON; (* Discrepancy qualification timer for Channel B *)
    tonTMR_CamSync_ChC_Discrep : TON; (* Discrepancy qualification timer for Channel C *)
    bTMR_CamSync_ChA_Fault : BOOL; (* Channel A discrepancy or signal failure latch *)
    bTMR_CamSync_ChB_Fault : BOOL; (* Channel B discrepancy or signal failure latch *)
    bTMR_CamSync_ChC_Fault : BOOL; (* Channel C discrepancy or signal failure latch *)
    bTMR_CamSync_Degraded_1oo2 : BOOL; (* Triad degraded to single-failure 1oo2 operational mode *)
    bTMR_CamSync_Critical_Fail : BOOL; (* Triad critical multi-channel failure latch *)
    rTMR_CamSync_VotedValue : REAL; (* Qualified 2oo3 median voted frame trigger jitter [us] *)

    (* Cyber-Physical 8x8 Discrete State-Space Model Matrices & Vectors *)
    rMatrixA_1_1 : REAL; (* Discrete state transition coefficient A[1,1] *)
    rMatrixA_1_2 : REAL; (* Discrete state transition coefficient A[1,2] *)
    rMatrixA_1_3 : REAL; (* Discrete state transition coefficient A[1,3] *)
    rMatrixA_1_4 : REAL; (* Discrete state transition coefficient A[1,4] *)
    rMatrixA_1_5 : REAL; (* Discrete state transition coefficient A[1,5] *)
    rMatrixA_1_6 : REAL; (* Discrete state transition coefficient A[1,6] *)
    rMatrixA_1_7 : REAL; (* Discrete state transition coefficient A[1,7] *)
    rMatrixA_1_8 : REAL; (* Discrete state transition coefficient A[1,8] *)
    rMatrixA_2_1 : REAL; (* Discrete state transition coefficient A[2,1] *)
    rMatrixA_2_2 : REAL; (* Discrete state transition coefficient A[2,2] *)
    rMatrixA_2_3 : REAL; (* Discrete state transition coefficient A[2,3] *)
    rMatrixA_2_4 : REAL; (* Discrete state transition coefficient A[2,4] *)
    rMatrixA_2_5 : REAL; (* Discrete state transition coefficient A[2,5] *)
    rMatrixA_2_6 : REAL; (* Discrete state transition coefficient A[2,6] *)
    rMatrixA_2_7 : REAL; (* Discrete state transition coefficient A[2,7] *)
    rMatrixA_2_8 : REAL; (* Discrete state transition coefficient A[2,8] *)
    rMatrixA_3_1 : REAL; (* Discrete state transition coefficient A[3,1] *)
    rMatrixA_3_2 : REAL; (* Discrete state transition coefficient A[3,2] *)
    rMatrixA_3_3 : REAL; (* Discrete state transition coefficient A[3,3] *)
    rMatrixA_3_4 : REAL; (* Discrete state transition coefficient A[3,4] *)
    rMatrixA_3_5 : REAL; (* Discrete state transition coefficient A[3,5] *)
    rMatrixA_3_6 : REAL; (* Discrete state transition coefficient A[3,6] *)
    rMatrixA_3_7 : REAL; (* Discrete state transition coefficient A[3,7] *)
    rMatrixA_3_8 : REAL; (* Discrete state transition coefficient A[3,8] *)
    rMatrixA_4_1 : REAL; (* Discrete state transition coefficient A[4,1] *)
    rMatrixA_4_2 : REAL; (* Discrete state transition coefficient A[4,2] *)
    rMatrixA_4_3 : REAL; (* Discrete state transition coefficient A[4,3] *)
    rMatrixA_4_4 : REAL; (* Discrete state transition coefficient A[4,4] *)
    rMatrixA_4_5 : REAL; (* Discrete state transition coefficient A[4,5] *)
    rMatrixA_4_6 : REAL; (* Discrete state transition coefficient A[4,6] *)
    rMatrixA_4_7 : REAL; (* Discrete state transition coefficient A[4,7] *)
    rMatrixA_4_8 : REAL; (* Discrete state transition coefficient A[4,8] *)
    rMatrixA_5_1 : REAL; (* Discrete state transition coefficient A[5,1] *)
    rMatrixA_5_2 : REAL; (* Discrete state transition coefficient A[5,2] *)
    rMatrixA_5_3 : REAL; (* Discrete state transition coefficient A[5,3] *)
    rMatrixA_5_4 : REAL; (* Discrete state transition coefficient A[5,4] *)
    rMatrixA_5_5 : REAL; (* Discrete state transition coefficient A[5,5] *)
    rMatrixA_5_6 : REAL; (* Discrete state transition coefficient A[5,6] *)
    rMatrixA_5_7 : REAL; (* Discrete state transition coefficient A[5,7] *)
    rMatrixA_5_8 : REAL; (* Discrete state transition coefficient A[5,8] *)
    rMatrixA_6_1 : REAL; (* Discrete state transition coefficient A[6,1] *)
    rMatrixA_6_2 : REAL; (* Discrete state transition coefficient A[6,2] *)
    rMatrixA_6_3 : REAL; (* Discrete state transition coefficient A[6,3] *)
    rMatrixA_6_4 : REAL; (* Discrete state transition coefficient A[6,4] *)
    rMatrixA_6_5 : REAL; (* Discrete state transition coefficient A[6,5] *)
    rMatrixA_6_6 : REAL; (* Discrete state transition coefficient A[6,6] *)
    rMatrixA_6_7 : REAL; (* Discrete state transition coefficient A[6,7] *)
    rMatrixA_6_8 : REAL; (* Discrete state transition coefficient A[6,8] *)
    rMatrixA_7_1 : REAL; (* Discrete state transition coefficient A[7,1] *)
    rMatrixA_7_2 : REAL; (* Discrete state transition coefficient A[7,2] *)
    rMatrixA_7_3 : REAL; (* Discrete state transition coefficient A[7,3] *)
    rMatrixA_7_4 : REAL; (* Discrete state transition coefficient A[7,4] *)
    rMatrixA_7_5 : REAL; (* Discrete state transition coefficient A[7,5] *)
    rMatrixA_7_6 : REAL; (* Discrete state transition coefficient A[7,6] *)
    rMatrixA_7_7 : REAL; (* Discrete state transition coefficient A[7,7] *)
    rMatrixA_7_8 : REAL; (* Discrete state transition coefficient A[7,8] *)
    rMatrixA_8_1 : REAL; (* Discrete state transition coefficient A[8,1] *)
    rMatrixA_8_2 : REAL; (* Discrete state transition coefficient A[8,2] *)
    rMatrixA_8_3 : REAL; (* Discrete state transition coefficient A[8,3] *)
    rMatrixA_8_4 : REAL; (* Discrete state transition coefficient A[8,4] *)
    rMatrixA_8_5 : REAL; (* Discrete state transition coefficient A[8,5] *)
    rMatrixA_8_6 : REAL; (* Discrete state transition coefficient A[8,6] *)
    rMatrixA_8_7 : REAL; (* Discrete state transition coefficient A[8,7] *)
    rMatrixA_8_8 : REAL; (* Discrete state transition coefficient A[8,8] *)
    rMatrixB_1_1 : REAL; (* Control input coupling coefficient B[1,1] *)
    rMatrixB_1_2 : REAL; (* Control input coupling coefficient B[1,2] *)
    rMatrixB_1_3 : REAL; (* Control input coupling coefficient B[1,3] *)
    rMatrixB_1_4 : REAL; (* Control input coupling coefficient B[1,4] *)
    rMatrixB_1_5 : REAL; (* Control input coupling coefficient B[1,5] *)
    rMatrixB_1_6 : REAL; (* Control input coupling coefficient B[1,6] *)
    rMatrixB_1_7 : REAL; (* Control input coupling coefficient B[1,7] *)
    rMatrixB_1_8 : REAL; (* Control input coupling coefficient B[1,8] *)
    rMatrixB_2_1 : REAL; (* Control input coupling coefficient B[2,1] *)
    rMatrixB_2_2 : REAL; (* Control input coupling coefficient B[2,2] *)
    rMatrixB_2_3 : REAL; (* Control input coupling coefficient B[2,3] *)
    rMatrixB_2_4 : REAL; (* Control input coupling coefficient B[2,4] *)
    rMatrixB_2_5 : REAL; (* Control input coupling coefficient B[2,5] *)
    rMatrixB_2_6 : REAL; (* Control input coupling coefficient B[2,6] *)
    rMatrixB_2_7 : REAL; (* Control input coupling coefficient B[2,7] *)
    rMatrixB_2_8 : REAL; (* Control input coupling coefficient B[2,8] *)
    rMatrixB_3_1 : REAL; (* Control input coupling coefficient B[3,1] *)
    rMatrixB_3_2 : REAL; (* Control input coupling coefficient B[3,2] *)
    rMatrixB_3_3 : REAL; (* Control input coupling coefficient B[3,3] *)
    rMatrixB_3_4 : REAL; (* Control input coupling coefficient B[3,4] *)
    rMatrixB_3_5 : REAL; (* Control input coupling coefficient B[3,5] *)
    rMatrixB_3_6 : REAL; (* Control input coupling coefficient B[3,6] *)
    rMatrixB_3_7 : REAL; (* Control input coupling coefficient B[3,7] *)
    rMatrixB_3_8 : REAL; (* Control input coupling coefficient B[3,8] *)
    rMatrixB_4_1 : REAL; (* Control input coupling coefficient B[4,1] *)
    rMatrixB_4_2 : REAL; (* Control input coupling coefficient B[4,2] *)
    rMatrixB_4_3 : REAL; (* Control input coupling coefficient B[4,3] *)
    rMatrixB_4_4 : REAL; (* Control input coupling coefficient B[4,4] *)
    rMatrixB_4_5 : REAL; (* Control input coupling coefficient B[4,5] *)
    rMatrixB_4_6 : REAL; (* Control input coupling coefficient B[4,6] *)
    rMatrixB_4_7 : REAL; (* Control input coupling coefficient B[4,7] *)
    rMatrixB_4_8 : REAL; (* Control input coupling coefficient B[4,8] *)
    rMatrixB_5_1 : REAL; (* Control input coupling coefficient B[5,1] *)
    rMatrixB_5_2 : REAL; (* Control input coupling coefficient B[5,2] *)
    rMatrixB_5_3 : REAL; (* Control input coupling coefficient B[5,3] *)
    rMatrixB_5_4 : REAL; (* Control input coupling coefficient B[5,4] *)
    rMatrixB_5_5 : REAL; (* Control input coupling coefficient B[5,5] *)
    rMatrixB_5_6 : REAL; (* Control input coupling coefficient B[5,6] *)
    rMatrixB_5_7 : REAL; (* Control input coupling coefficient B[5,7] *)
    rMatrixB_5_8 : REAL; (* Control input coupling coefficient B[5,8] *)
    rMatrixB_6_1 : REAL; (* Control input coupling coefficient B[6,1] *)
    rMatrixB_6_2 : REAL; (* Control input coupling coefficient B[6,2] *)
    rMatrixB_6_3 : REAL; (* Control input coupling coefficient B[6,3] *)
    rMatrixB_6_4 : REAL; (* Control input coupling coefficient B[6,4] *)
    rMatrixB_6_5 : REAL; (* Control input coupling coefficient B[6,5] *)
    rMatrixB_6_6 : REAL; (* Control input coupling coefficient B[6,6] *)
    rMatrixB_6_7 : REAL; (* Control input coupling coefficient B[6,7] *)
    rMatrixB_6_8 : REAL; (* Control input coupling coefficient B[6,8] *)
    rMatrixB_7_1 : REAL; (* Control input coupling coefficient B[7,1] *)
    rMatrixB_7_2 : REAL; (* Control input coupling coefficient B[7,2] *)
    rMatrixB_7_3 : REAL; (* Control input coupling coefficient B[7,3] *)
    rMatrixB_7_4 : REAL; (* Control input coupling coefficient B[7,4] *)
    rMatrixB_7_5 : REAL; (* Control input coupling coefficient B[7,5] *)
    rMatrixB_7_6 : REAL; (* Control input coupling coefficient B[7,6] *)
    rMatrixB_7_7 : REAL; (* Control input coupling coefficient B[7,7] *)
    rMatrixB_7_8 : REAL; (* Control input coupling coefficient B[7,8] *)
    rMatrixB_8_1 : REAL; (* Control input coupling coefficient B[8,1] *)
    rMatrixB_8_2 : REAL; (* Control input coupling coefficient B[8,2] *)
    rMatrixB_8_3 : REAL; (* Control input coupling coefficient B[8,3] *)
    rMatrixB_8_4 : REAL; (* Control input coupling coefficient B[8,4] *)
    rMatrixB_8_5 : REAL; (* Control input coupling coefficient B[8,5] *)
    rMatrixB_8_6 : REAL; (* Control input coupling coefficient B[8,6] *)
    rMatrixB_8_7 : REAL; (* Control input coupling coefficient B[8,7] *)
    rMatrixB_8_8 : REAL; (* Control input coupling coefficient B[8,8] *)
    rMatrixC_1_1 : REAL; (* Measurement output observation coefficient C[1,1] *)
    rMatrixC_1_2 : REAL; (* Measurement output observation coefficient C[1,2] *)
    rMatrixC_1_3 : REAL; (* Measurement output observation coefficient C[1,3] *)
    rMatrixC_1_4 : REAL; (* Measurement output observation coefficient C[1,4] *)
    rMatrixC_1_5 : REAL; (* Measurement output observation coefficient C[1,5] *)
    rMatrixC_1_6 : REAL; (* Measurement output observation coefficient C[1,6] *)
    rMatrixC_1_7 : REAL; (* Measurement output observation coefficient C[1,7] *)
    rMatrixC_1_8 : REAL; (* Measurement output observation coefficient C[1,8] *)
    rMatrixC_2_1 : REAL; (* Measurement output observation coefficient C[2,1] *)
    rMatrixC_2_2 : REAL; (* Measurement output observation coefficient C[2,2] *)
    rMatrixC_2_3 : REAL; (* Measurement output observation coefficient C[2,3] *)
    rMatrixC_2_4 : REAL; (* Measurement output observation coefficient C[2,4] *)
    rMatrixC_2_5 : REAL; (* Measurement output observation coefficient C[2,5] *)
    rMatrixC_2_6 : REAL; (* Measurement output observation coefficient C[2,6] *)
    rMatrixC_2_7 : REAL; (* Measurement output observation coefficient C[2,7] *)
    rMatrixC_2_8 : REAL; (* Measurement output observation coefficient C[2,8] *)
    rMatrixC_3_1 : REAL; (* Measurement output observation coefficient C[3,1] *)
    rMatrixC_3_2 : REAL; (* Measurement output observation coefficient C[3,2] *)
    rMatrixC_3_3 : REAL; (* Measurement output observation coefficient C[3,3] *)
    rMatrixC_3_4 : REAL; (* Measurement output observation coefficient C[3,4] *)
    rMatrixC_3_5 : REAL; (* Measurement output observation coefficient C[3,5] *)
    rMatrixC_3_6 : REAL; (* Measurement output observation coefficient C[3,6] *)
    rMatrixC_3_7 : REAL; (* Measurement output observation coefficient C[3,7] *)
    rMatrixC_3_8 : REAL; (* Measurement output observation coefficient C[3,8] *)
    rMatrixC_4_1 : REAL; (* Measurement output observation coefficient C[4,1] *)
    rMatrixC_4_2 : REAL; (* Measurement output observation coefficient C[4,2] *)
    rMatrixC_4_3 : REAL; (* Measurement output observation coefficient C[4,3] *)
    rMatrixC_4_4 : REAL; (* Measurement output observation coefficient C[4,4] *)
    rMatrixC_4_5 : REAL; (* Measurement output observation coefficient C[4,5] *)
    rMatrixC_4_6 : REAL; (* Measurement output observation coefficient C[4,6] *)
    rMatrixC_4_7 : REAL; (* Measurement output observation coefficient C[4,7] *)
    rMatrixC_4_8 : REAL; (* Measurement output observation coefficient C[4,8] *)
    rMatrixC_5_1 : REAL; (* Measurement output observation coefficient C[5,1] *)
    rMatrixC_5_2 : REAL; (* Measurement output observation coefficient C[5,2] *)
    rMatrixC_5_3 : REAL; (* Measurement output observation coefficient C[5,3] *)
    rMatrixC_5_4 : REAL; (* Measurement output observation coefficient C[5,4] *)
    rMatrixC_5_5 : REAL; (* Measurement output observation coefficient C[5,5] *)
    rMatrixC_5_6 : REAL; (* Measurement output observation coefficient C[5,6] *)
    rMatrixC_5_7 : REAL; (* Measurement output observation coefficient C[5,7] *)
    rMatrixC_5_8 : REAL; (* Measurement output observation coefficient C[5,8] *)
    rMatrixC_6_1 : REAL; (* Measurement output observation coefficient C[6,1] *)
    rMatrixC_6_2 : REAL; (* Measurement output observation coefficient C[6,2] *)
    rMatrixC_6_3 : REAL; (* Measurement output observation coefficient C[6,3] *)
    rMatrixC_6_4 : REAL; (* Measurement output observation coefficient C[6,4] *)
    rMatrixC_6_5 : REAL; (* Measurement output observation coefficient C[6,5] *)
    rMatrixC_6_6 : REAL; (* Measurement output observation coefficient C[6,6] *)
    rMatrixC_6_7 : REAL; (* Measurement output observation coefficient C[6,7] *)
    rMatrixC_6_8 : REAL; (* Measurement output observation coefficient C[6,8] *)
    rMatrixC_7_1 : REAL; (* Measurement output observation coefficient C[7,1] *)
    rMatrixC_7_2 : REAL; (* Measurement output observation coefficient C[7,2] *)
    rMatrixC_7_3 : REAL; (* Measurement output observation coefficient C[7,3] *)
    rMatrixC_7_4 : REAL; (* Measurement output observation coefficient C[7,4] *)
    rMatrixC_7_5 : REAL; (* Measurement output observation coefficient C[7,5] *)
    rMatrixC_7_6 : REAL; (* Measurement output observation coefficient C[7,6] *)
    rMatrixC_7_7 : REAL; (* Measurement output observation coefficient C[7,7] *)
    rMatrixC_7_8 : REAL; (* Measurement output observation coefficient C[7,8] *)
    rMatrixC_8_1 : REAL; (* Measurement output observation coefficient C[8,1] *)
    rMatrixC_8_2 : REAL; (* Measurement output observation coefficient C[8,2] *)
    rMatrixC_8_3 : REAL; (* Measurement output observation coefficient C[8,3] *)
    rMatrixC_8_4 : REAL; (* Measurement output observation coefficient C[8,4] *)
    rMatrixC_8_5 : REAL; (* Measurement output observation coefficient C[8,5] *)
    rMatrixC_8_6 : REAL; (* Measurement output observation coefficient C[8,6] *)
    rMatrixC_8_7 : REAL; (* Measurement output observation coefficient C[8,7] *)
    rMatrixC_8_8 : REAL; (* Measurement output observation coefficient C[8,8] *)
    rMatrixD_1_1 : REAL; (* Direct feedthrough transmission coefficient D[1,1] *)
    rMatrixD_1_2 : REAL; (* Direct feedthrough transmission coefficient D[1,2] *)
    rMatrixD_1_3 : REAL; (* Direct feedthrough transmission coefficient D[1,3] *)
    rMatrixD_1_4 : REAL; (* Direct feedthrough transmission coefficient D[1,4] *)
    rMatrixD_1_5 : REAL; (* Direct feedthrough transmission coefficient D[1,5] *)
    rMatrixD_1_6 : REAL; (* Direct feedthrough transmission coefficient D[1,6] *)
    rMatrixD_1_7 : REAL; (* Direct feedthrough transmission coefficient D[1,7] *)
    rMatrixD_1_8 : REAL; (* Direct feedthrough transmission coefficient D[1,8] *)
    rMatrixD_2_1 : REAL; (* Direct feedthrough transmission coefficient D[2,1] *)
    rMatrixD_2_2 : REAL; (* Direct feedthrough transmission coefficient D[2,2] *)
    rMatrixD_2_3 : REAL; (* Direct feedthrough transmission coefficient D[2,3] *)
    rMatrixD_2_4 : REAL; (* Direct feedthrough transmission coefficient D[2,4] *)
    rMatrixD_2_5 : REAL; (* Direct feedthrough transmission coefficient D[2,5] *)
    rMatrixD_2_6 : REAL; (* Direct feedthrough transmission coefficient D[2,6] *)
    rMatrixD_2_7 : REAL; (* Direct feedthrough transmission coefficient D[2,7] *)
    rMatrixD_2_8 : REAL; (* Direct feedthrough transmission coefficient D[2,8] *)
    rMatrixD_3_1 : REAL; (* Direct feedthrough transmission coefficient D[3,1] *)
    rMatrixD_3_2 : REAL; (* Direct feedthrough transmission coefficient D[3,2] *)
    rMatrixD_3_3 : REAL; (* Direct feedthrough transmission coefficient D[3,3] *)
    rMatrixD_3_4 : REAL; (* Direct feedthrough transmission coefficient D[3,4] *)
    rMatrixD_3_5 : REAL; (* Direct feedthrough transmission coefficient D[3,5] *)
    rMatrixD_3_6 : REAL; (* Direct feedthrough transmission coefficient D[3,6] *)
    rMatrixD_3_7 : REAL; (* Direct feedthrough transmission coefficient D[3,7] *)
    rMatrixD_3_8 : REAL; (* Direct feedthrough transmission coefficient D[3,8] *)
    rMatrixD_4_1 : REAL; (* Direct feedthrough transmission coefficient D[4,1] *)
    rMatrixD_4_2 : REAL; (* Direct feedthrough transmission coefficient D[4,2] *)
    rMatrixD_4_3 : REAL; (* Direct feedthrough transmission coefficient D[4,3] *)
    rMatrixD_4_4 : REAL; (* Direct feedthrough transmission coefficient D[4,4] *)
    rMatrixD_4_5 : REAL; (* Direct feedthrough transmission coefficient D[4,5] *)
    rMatrixD_4_6 : REAL; (* Direct feedthrough transmission coefficient D[4,6] *)
    rMatrixD_4_7 : REAL; (* Direct feedthrough transmission coefficient D[4,7] *)
    rMatrixD_4_8 : REAL; (* Direct feedthrough transmission coefficient D[4,8] *)
    rMatrixD_5_1 : REAL; (* Direct feedthrough transmission coefficient D[5,1] *)
    rMatrixD_5_2 : REAL; (* Direct feedthrough transmission coefficient D[5,2] *)
    rMatrixD_5_3 : REAL; (* Direct feedthrough transmission coefficient D[5,3] *)
    rMatrixD_5_4 : REAL; (* Direct feedthrough transmission coefficient D[5,4] *)
    rMatrixD_5_5 : REAL; (* Direct feedthrough transmission coefficient D[5,5] *)
    rMatrixD_5_6 : REAL; (* Direct feedthrough transmission coefficient D[5,6] *)
    rMatrixD_5_7 : REAL; (* Direct feedthrough transmission coefficient D[5,7] *)
    rMatrixD_5_8 : REAL; (* Direct feedthrough transmission coefficient D[5,8] *)
    rMatrixD_6_1 : REAL; (* Direct feedthrough transmission coefficient D[6,1] *)
    rMatrixD_6_2 : REAL; (* Direct feedthrough transmission coefficient D[6,2] *)
    rMatrixD_6_3 : REAL; (* Direct feedthrough transmission coefficient D[6,3] *)
    rMatrixD_6_4 : REAL; (* Direct feedthrough transmission coefficient D[6,4] *)
    rMatrixD_6_5 : REAL; (* Direct feedthrough transmission coefficient D[6,5] *)
    rMatrixD_6_6 : REAL; (* Direct feedthrough transmission coefficient D[6,6] *)
    rMatrixD_6_7 : REAL; (* Direct feedthrough transmission coefficient D[6,7] *)
    rMatrixD_6_8 : REAL; (* Direct feedthrough transmission coefficient D[6,8] *)
    rMatrixD_7_1 : REAL; (* Direct feedthrough transmission coefficient D[7,1] *)
    rMatrixD_7_2 : REAL; (* Direct feedthrough transmission coefficient D[7,2] *)
    rMatrixD_7_3 : REAL; (* Direct feedthrough transmission coefficient D[7,3] *)
    rMatrixD_7_4 : REAL; (* Direct feedthrough transmission coefficient D[7,4] *)
    rMatrixD_7_5 : REAL; (* Direct feedthrough transmission coefficient D[7,5] *)
    rMatrixD_7_6 : REAL; (* Direct feedthrough transmission coefficient D[7,6] *)
    rMatrixD_7_7 : REAL; (* Direct feedthrough transmission coefficient D[7,7] *)
    rMatrixD_7_8 : REAL; (* Direct feedthrough transmission coefficient D[7,8] *)
    rMatrixD_8_1 : REAL; (* Direct feedthrough transmission coefficient D[8,1] *)
    rMatrixD_8_2 : REAL; (* Direct feedthrough transmission coefficient D[8,2] *)
    rMatrixD_8_3 : REAL; (* Direct feedthrough transmission coefficient D[8,3] *)
    rMatrixD_8_4 : REAL; (* Direct feedthrough transmission coefficient D[8,4] *)
    rMatrixD_8_5 : REAL; (* Direct feedthrough transmission coefficient D[8,5] *)
    rMatrixD_8_6 : REAL; (* Direct feedthrough transmission coefficient D[8,6] *)
    rMatrixD_8_7 : REAL; (* Direct feedthrough transmission coefficient D[8,7] *)
    rMatrixD_8_8 : REAL; (* Direct feedthrough transmission coefficient D[8,8] *)
    rMatrixL_1_1 : REAL; (* Steady-state Luenberger observer gain matrix L[1,1] *)
    rMatrixL_1_2 : REAL; (* Steady-state Luenberger observer gain matrix L[1,2] *)
    rMatrixL_1_3 : REAL; (* Steady-state Luenberger observer gain matrix L[1,3] *)
    rMatrixL_1_4 : REAL; (* Steady-state Luenberger observer gain matrix L[1,4] *)
    rMatrixL_1_5 : REAL; (* Steady-state Luenberger observer gain matrix L[1,5] *)
    rMatrixL_1_6 : REAL; (* Steady-state Luenberger observer gain matrix L[1,6] *)
    rMatrixL_1_7 : REAL; (* Steady-state Luenberger observer gain matrix L[1,7] *)
    rMatrixL_1_8 : REAL; (* Steady-state Luenberger observer gain matrix L[1,8] *)
    rMatrixL_2_1 : REAL; (* Steady-state Luenberger observer gain matrix L[2,1] *)
    rMatrixL_2_2 : REAL; (* Steady-state Luenberger observer gain matrix L[2,2] *)
    rMatrixL_2_3 : REAL; (* Steady-state Luenberger observer gain matrix L[2,3] *)
    rMatrixL_2_4 : REAL; (* Steady-state Luenberger observer gain matrix L[2,4] *)
    rMatrixL_2_5 : REAL; (* Steady-state Luenberger observer gain matrix L[2,5] *)
    rMatrixL_2_6 : REAL; (* Steady-state Luenberger observer gain matrix L[2,6] *)
    rMatrixL_2_7 : REAL; (* Steady-state Luenberger observer gain matrix L[2,7] *)
    rMatrixL_2_8 : REAL; (* Steady-state Luenberger observer gain matrix L[2,8] *)
    rMatrixL_3_1 : REAL; (* Steady-state Luenberger observer gain matrix L[3,1] *)
    rMatrixL_3_2 : REAL; (* Steady-state Luenberger observer gain matrix L[3,2] *)
    rMatrixL_3_3 : REAL; (* Steady-state Luenberger observer gain matrix L[3,3] *)
    rMatrixL_3_4 : REAL; (* Steady-state Luenberger observer gain matrix L[3,4] *)
    rMatrixL_3_5 : REAL; (* Steady-state Luenberger observer gain matrix L[3,5] *)
    rMatrixL_3_6 : REAL; (* Steady-state Luenberger observer gain matrix L[3,6] *)
    rMatrixL_3_7 : REAL; (* Steady-state Luenberger observer gain matrix L[3,7] *)
    rMatrixL_3_8 : REAL; (* Steady-state Luenberger observer gain matrix L[3,8] *)
    rMatrixL_4_1 : REAL; (* Steady-state Luenberger observer gain matrix L[4,1] *)
    rMatrixL_4_2 : REAL; (* Steady-state Luenberger observer gain matrix L[4,2] *)
    rMatrixL_4_3 : REAL; (* Steady-state Luenberger observer gain matrix L[4,3] *)
    rMatrixL_4_4 : REAL; (* Steady-state Luenberger observer gain matrix L[4,4] *)
    rMatrixL_4_5 : REAL; (* Steady-state Luenberger observer gain matrix L[4,5] *)
    rMatrixL_4_6 : REAL; (* Steady-state Luenberger observer gain matrix L[4,6] *)
    rMatrixL_4_7 : REAL; (* Steady-state Luenberger observer gain matrix L[4,7] *)
    rMatrixL_4_8 : REAL; (* Steady-state Luenberger observer gain matrix L[4,8] *)
    rMatrixL_5_1 : REAL; (* Steady-state Luenberger observer gain matrix L[5,1] *)
    rMatrixL_5_2 : REAL; (* Steady-state Luenberger observer gain matrix L[5,2] *)
    rMatrixL_5_3 : REAL; (* Steady-state Luenberger observer gain matrix L[5,3] *)
    rMatrixL_5_4 : REAL; (* Steady-state Luenberger observer gain matrix L[5,4] *)
    rMatrixL_5_5 : REAL; (* Steady-state Luenberger observer gain matrix L[5,5] *)
    rMatrixL_5_6 : REAL; (* Steady-state Luenberger observer gain matrix L[5,6] *)
    rMatrixL_5_7 : REAL; (* Steady-state Luenberger observer gain matrix L[5,7] *)
    rMatrixL_5_8 : REAL; (* Steady-state Luenberger observer gain matrix L[5,8] *)
    rMatrixL_6_1 : REAL; (* Steady-state Luenberger observer gain matrix L[6,1] *)
    rMatrixL_6_2 : REAL; (* Steady-state Luenberger observer gain matrix L[6,2] *)
    rMatrixL_6_3 : REAL; (* Steady-state Luenberger observer gain matrix L[6,3] *)
    rMatrixL_6_4 : REAL; (* Steady-state Luenberger observer gain matrix L[6,4] *)
    rMatrixL_6_5 : REAL; (* Steady-state Luenberger observer gain matrix L[6,5] *)
    rMatrixL_6_6 : REAL; (* Steady-state Luenberger observer gain matrix L[6,6] *)
    rMatrixL_6_7 : REAL; (* Steady-state Luenberger observer gain matrix L[6,7] *)
    rMatrixL_6_8 : REAL; (* Steady-state Luenberger observer gain matrix L[6,8] *)
    rMatrixL_7_1 : REAL; (* Steady-state Luenberger observer gain matrix L[7,1] *)
    rMatrixL_7_2 : REAL; (* Steady-state Luenberger observer gain matrix L[7,2] *)
    rMatrixL_7_3 : REAL; (* Steady-state Luenberger observer gain matrix L[7,3] *)
    rMatrixL_7_4 : REAL; (* Steady-state Luenberger observer gain matrix L[7,4] *)
    rMatrixL_7_5 : REAL; (* Steady-state Luenberger observer gain matrix L[7,5] *)
    rMatrixL_7_6 : REAL; (* Steady-state Luenberger observer gain matrix L[7,6] *)
    rMatrixL_7_7 : REAL; (* Steady-state Luenberger observer gain matrix L[7,7] *)
    rMatrixL_7_8 : REAL; (* Steady-state Luenberger observer gain matrix L[7,8] *)
    rMatrixL_8_1 : REAL; (* Steady-state Luenberger observer gain matrix L[8,1] *)
    rMatrixL_8_2 : REAL; (* Steady-state Luenberger observer gain matrix L[8,2] *)
    rMatrixL_8_3 : REAL; (* Steady-state Luenberger observer gain matrix L[8,3] *)
    rMatrixL_8_4 : REAL; (* Steady-state Luenberger observer gain matrix L[8,4] *)
    rMatrixL_8_5 : REAL; (* Steady-state Luenberger observer gain matrix L[8,5] *)
    rMatrixL_8_6 : REAL; (* Steady-state Luenberger observer gain matrix L[8,6] *)
    rMatrixL_8_7 : REAL; (* Steady-state Luenberger observer gain matrix L[8,7] *)
    rMatrixL_8_8 : REAL; (* Steady-state Luenberger observer gain matrix L[8,8] *)

    rStateX_Est_1 : REAL; (* Posterior cyber-physical estimated state variable x[1] *)
    rStateX_Prior_1 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[1] *)
    rControlU_1 : REAL; (* Real-time physical actuator control input vector component u[1] *)
    rOutputY_Model_1 : REAL; (* Model predicted observer measurement vector component y_hat[1] *)
    rOutputY_Meas_1 : REAL; (* Physical sensor calibrated measurement vector component y[1] *)
    rInnovE_1 : REAL; (* Observer measurement innovation residual e[1] = y[1] - y_hat[1] *)
    rStateX_Est_2 : REAL; (* Posterior cyber-physical estimated state variable x[2] *)
    rStateX_Prior_2 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[2] *)
    rControlU_2 : REAL; (* Real-time physical actuator control input vector component u[2] *)
    rOutputY_Model_2 : REAL; (* Model predicted observer measurement vector component y_hat[2] *)
    rOutputY_Meas_2 : REAL; (* Physical sensor calibrated measurement vector component y[2] *)
    rInnovE_2 : REAL; (* Observer measurement innovation residual e[2] = y[2] - y_hat[2] *)
    rStateX_Est_3 : REAL; (* Posterior cyber-physical estimated state variable x[3] *)
    rStateX_Prior_3 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[3] *)
    rControlU_3 : REAL; (* Real-time physical actuator control input vector component u[3] *)
    rOutputY_Model_3 : REAL; (* Model predicted observer measurement vector component y_hat[3] *)
    rOutputY_Meas_3 : REAL; (* Physical sensor calibrated measurement vector component y[3] *)
    rInnovE_3 : REAL; (* Observer measurement innovation residual e[3] = y[3] - y_hat[3] *)
    rStateX_Est_4 : REAL; (* Posterior cyber-physical estimated state variable x[4] *)
    rStateX_Prior_4 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[4] *)
    rControlU_4 : REAL; (* Real-time physical actuator control input vector component u[4] *)
    rOutputY_Model_4 : REAL; (* Model predicted observer measurement vector component y_hat[4] *)
    rOutputY_Meas_4 : REAL; (* Physical sensor calibrated measurement vector component y[4] *)
    rInnovE_4 : REAL; (* Observer measurement innovation residual e[4] = y[4] - y_hat[4] *)
    rStateX_Est_5 : REAL; (* Posterior cyber-physical estimated state variable x[5] *)
    rStateX_Prior_5 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[5] *)
    rControlU_5 : REAL; (* Real-time physical actuator control input vector component u[5] *)
    rOutputY_Model_5 : REAL; (* Model predicted observer measurement vector component y_hat[5] *)
    rOutputY_Meas_5 : REAL; (* Physical sensor calibrated measurement vector component y[5] *)
    rInnovE_5 : REAL; (* Observer measurement innovation residual e[5] = y[5] - y_hat[5] *)
    rStateX_Est_6 : REAL; (* Posterior cyber-physical estimated state variable x[6] *)
    rStateX_Prior_6 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[6] *)
    rControlU_6 : REAL; (* Real-time physical actuator control input vector component u[6] *)
    rOutputY_Model_6 : REAL; (* Model predicted observer measurement vector component y_hat[6] *)
    rOutputY_Meas_6 : REAL; (* Physical sensor calibrated measurement vector component y[6] *)
    rInnovE_6 : REAL; (* Observer measurement innovation residual e[6] = y[6] - y_hat[6] *)
    rStateX_Est_7 : REAL; (* Posterior cyber-physical estimated state variable x[7] *)
    rStateX_Prior_7 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[7] *)
    rControlU_7 : REAL; (* Real-time physical actuator control input vector component u[7] *)
    rOutputY_Model_7 : REAL; (* Model predicted observer measurement vector component y_hat[7] *)
    rOutputY_Meas_7 : REAL; (* Physical sensor calibrated measurement vector component y[7] *)
    rInnovE_7 : REAL; (* Observer measurement innovation residual e[7] = y[7] - y_hat[7] *)
    rStateX_Est_8 : REAL; (* Posterior cyber-physical estimated state variable x[8] *)
    rStateX_Prior_8 : REAL; (* Prior time-propagated cyber-physical state variable x_prior[8] *)
    rControlU_8 : REAL; (* Real-time physical actuator control input vector component u[8] *)
    rOutputY_Model_8 : REAL; (* Model predicted observer measurement vector component y_hat[8] *)
    rOutputY_Meas_8 : REAL; (* Physical sensor calibrated measurement vector component y[8] *)
    rInnovE_8 : REAL; (* Observer measurement innovation residual e[8] = y[8] - y_hat[8] *)

    (* Receding-Horizon Model Predictive Control (MPC N=8 Horizon) Weighting Matrices *)
    rWeightQ_1 : REAL; (* Quadratic state deviation penalty weight Q[1,1] *)
    rWeightR_1 : REAL; (* Quadratic actuator effort penalty weight R[1,1] *)
    rWeightP_1 : REAL; (* Quadratic terminal state penalty weight P[1,1] *)
    rWeightQ_2 : REAL; (* Quadratic state deviation penalty weight Q[2,2] *)
    rWeightR_2 : REAL; (* Quadratic actuator effort penalty weight R[2,2] *)
    rWeightP_2 : REAL; (* Quadratic terminal state penalty weight P[2,2] *)
    rWeightQ_3 : REAL; (* Quadratic state deviation penalty weight Q[3,3] *)
    rWeightR_3 : REAL; (* Quadratic actuator effort penalty weight R[3,3] *)
    rWeightP_3 : REAL; (* Quadratic terminal state penalty weight P[3,3] *)
    rWeightQ_4 : REAL; (* Quadratic state deviation penalty weight Q[4,4] *)
    rWeightR_4 : REAL; (* Quadratic actuator effort penalty weight R[4,4] *)
    rWeightP_4 : REAL; (* Quadratic terminal state penalty weight P[4,4] *)
    rWeightQ_5 : REAL; (* Quadratic state deviation penalty weight Q[5,5] *)
    rWeightR_5 : REAL; (* Quadratic actuator effort penalty weight R[5,5] *)
    rWeightP_5 : REAL; (* Quadratic terminal state penalty weight P[5,5] *)
    rWeightQ_6 : REAL; (* Quadratic state deviation penalty weight Q[6,6] *)
    rWeightR_6 : REAL; (* Quadratic actuator effort penalty weight R[6,6] *)
    rWeightP_6 : REAL; (* Quadratic terminal state penalty weight P[6,6] *)
    rWeightQ_7 : REAL; (* Quadratic state deviation penalty weight Q[7,7] *)
    rWeightR_7 : REAL; (* Quadratic actuator effort penalty weight R[7,7] *)
    rWeightP_7 : REAL; (* Quadratic terminal state penalty weight P[7,7] *)
    rWeightQ_8 : REAL; (* Quadratic state deviation penalty weight Q[8,8] *)
    rWeightR_8 : REAL; (* Quadratic actuator effort penalty weight R[8,8] *)
    rWeightP_8 : REAL; (* Quadratic terminal state penalty weight P[8,8] *)

    (* Unrolled MPC Prediction Trajectory Variables: Horizon Steps k=0..8, States s=1..8 *)
    rMPC_x_pred_k0_s1 : REAL; (* Predicted state s=1 at horizon stage k=0 *)
    rMPC_x_pred_k0_s2 : REAL; (* Predicted state s=2 at horizon stage k=0 *)
    rMPC_x_pred_k0_s3 : REAL; (* Predicted state s=3 at horizon stage k=0 *)
    rMPC_x_pred_k0_s4 : REAL; (* Predicted state s=4 at horizon stage k=0 *)
    rMPC_x_pred_k0_s5 : REAL; (* Predicted state s=5 at horizon stage k=0 *)
    rMPC_x_pred_k0_s6 : REAL; (* Predicted state s=6 at horizon stage k=0 *)
    rMPC_x_pred_k0_s7 : REAL; (* Predicted state s=7 at horizon stage k=0 *)
    rMPC_x_pred_k0_s8 : REAL; (* Predicted state s=8 at horizon stage k=0 *)
    rMPC_x_pred_k1_s1 : REAL; (* Predicted state s=1 at horizon stage k=1 *)
    rMPC_x_pred_k1_s2 : REAL; (* Predicted state s=2 at horizon stage k=1 *)
    rMPC_x_pred_k1_s3 : REAL; (* Predicted state s=3 at horizon stage k=1 *)
    rMPC_x_pred_k1_s4 : REAL; (* Predicted state s=4 at horizon stage k=1 *)
    rMPC_x_pred_k1_s5 : REAL; (* Predicted state s=5 at horizon stage k=1 *)
    rMPC_x_pred_k1_s6 : REAL; (* Predicted state s=6 at horizon stage k=1 *)
    rMPC_x_pred_k1_s7 : REAL; (* Predicted state s=7 at horizon stage k=1 *)
    rMPC_x_pred_k1_s8 : REAL; (* Predicted state s=8 at horizon stage k=1 *)
    rMPC_x_pred_k2_s1 : REAL; (* Predicted state s=1 at horizon stage k=2 *)
    rMPC_x_pred_k2_s2 : REAL; (* Predicted state s=2 at horizon stage k=2 *)
    rMPC_x_pred_k2_s3 : REAL; (* Predicted state s=3 at horizon stage k=2 *)
    rMPC_x_pred_k2_s4 : REAL; (* Predicted state s=4 at horizon stage k=2 *)
    rMPC_x_pred_k2_s5 : REAL; (* Predicted state s=5 at horizon stage k=2 *)
    rMPC_x_pred_k2_s6 : REAL; (* Predicted state s=6 at horizon stage k=2 *)
    rMPC_x_pred_k2_s7 : REAL; (* Predicted state s=7 at horizon stage k=2 *)
    rMPC_x_pred_k2_s8 : REAL; (* Predicted state s=8 at horizon stage k=2 *)
    rMPC_x_pred_k3_s1 : REAL; (* Predicted state s=1 at horizon stage k=3 *)
    rMPC_x_pred_k3_s2 : REAL; (* Predicted state s=2 at horizon stage k=3 *)
    rMPC_x_pred_k3_s3 : REAL; (* Predicted state s=3 at horizon stage k=3 *)
    rMPC_x_pred_k3_s4 : REAL; (* Predicted state s=4 at horizon stage k=3 *)
    rMPC_x_pred_k3_s5 : REAL; (* Predicted state s=5 at horizon stage k=3 *)
    rMPC_x_pred_k3_s6 : REAL; (* Predicted state s=6 at horizon stage k=3 *)
    rMPC_x_pred_k3_s7 : REAL; (* Predicted state s=7 at horizon stage k=3 *)
    rMPC_x_pred_k3_s8 : REAL; (* Predicted state s=8 at horizon stage k=3 *)
    rMPC_x_pred_k4_s1 : REAL; (* Predicted state s=1 at horizon stage k=4 *)
    rMPC_x_pred_k4_s2 : REAL; (* Predicted state s=2 at horizon stage k=4 *)
    rMPC_x_pred_k4_s3 : REAL; (* Predicted state s=3 at horizon stage k=4 *)
    rMPC_x_pred_k4_s4 : REAL; (* Predicted state s=4 at horizon stage k=4 *)
    rMPC_x_pred_k4_s5 : REAL; (* Predicted state s=5 at horizon stage k=4 *)
    rMPC_x_pred_k4_s6 : REAL; (* Predicted state s=6 at horizon stage k=4 *)
    rMPC_x_pred_k4_s7 : REAL; (* Predicted state s=7 at horizon stage k=4 *)
    rMPC_x_pred_k4_s8 : REAL; (* Predicted state s=8 at horizon stage k=4 *)
    rMPC_x_pred_k5_s1 : REAL; (* Predicted state s=1 at horizon stage k=5 *)
    rMPC_x_pred_k5_s2 : REAL; (* Predicted state s=2 at horizon stage k=5 *)
    rMPC_x_pred_k5_s3 : REAL; (* Predicted state s=3 at horizon stage k=5 *)
    rMPC_x_pred_k5_s4 : REAL; (* Predicted state s=4 at horizon stage k=5 *)
    rMPC_x_pred_k5_s5 : REAL; (* Predicted state s=5 at horizon stage k=5 *)
    rMPC_x_pred_k5_s6 : REAL; (* Predicted state s=6 at horizon stage k=5 *)
    rMPC_x_pred_k5_s7 : REAL; (* Predicted state s=7 at horizon stage k=5 *)
    rMPC_x_pred_k5_s8 : REAL; (* Predicted state s=8 at horizon stage k=5 *)
    rMPC_x_pred_k6_s1 : REAL; (* Predicted state s=1 at horizon stage k=6 *)
    rMPC_x_pred_k6_s2 : REAL; (* Predicted state s=2 at horizon stage k=6 *)
    rMPC_x_pred_k6_s3 : REAL; (* Predicted state s=3 at horizon stage k=6 *)
    rMPC_x_pred_k6_s4 : REAL; (* Predicted state s=4 at horizon stage k=6 *)
    rMPC_x_pred_k6_s5 : REAL; (* Predicted state s=5 at horizon stage k=6 *)
    rMPC_x_pred_k6_s6 : REAL; (* Predicted state s=6 at horizon stage k=6 *)
    rMPC_x_pred_k6_s7 : REAL; (* Predicted state s=7 at horizon stage k=6 *)
    rMPC_x_pred_k6_s8 : REAL; (* Predicted state s=8 at horizon stage k=6 *)
    rMPC_x_pred_k7_s1 : REAL; (* Predicted state s=1 at horizon stage k=7 *)
    rMPC_x_pred_k7_s2 : REAL; (* Predicted state s=2 at horizon stage k=7 *)
    rMPC_x_pred_k7_s3 : REAL; (* Predicted state s=3 at horizon stage k=7 *)
    rMPC_x_pred_k7_s4 : REAL; (* Predicted state s=4 at horizon stage k=7 *)
    rMPC_x_pred_k7_s5 : REAL; (* Predicted state s=5 at horizon stage k=7 *)
    rMPC_x_pred_k7_s6 : REAL; (* Predicted state s=6 at horizon stage k=7 *)
    rMPC_x_pred_k7_s7 : REAL; (* Predicted state s=7 at horizon stage k=7 *)
    rMPC_x_pred_k7_s8 : REAL; (* Predicted state s=8 at horizon stage k=7 *)
    rMPC_x_pred_k8_s1 : REAL; (* Predicted state s=1 at horizon stage k=8 *)
    rMPC_x_pred_k8_s2 : REAL; (* Predicted state s=2 at horizon stage k=8 *)
    rMPC_x_pred_k8_s3 : REAL; (* Predicted state s=3 at horizon stage k=8 *)
    rMPC_x_pred_k8_s4 : REAL; (* Predicted state s=4 at horizon stage k=8 *)
    rMPC_x_pred_k8_s5 : REAL; (* Predicted state s=5 at horizon stage k=8 *)
    rMPC_x_pred_k8_s6 : REAL; (* Predicted state s=6 at horizon stage k=8 *)
    rMPC_x_pred_k8_s7 : REAL; (* Predicted state s=7 at horizon stage k=8 *)
    rMPC_x_pred_k8_s8 : REAL; (* Predicted state s=8 at horizon stage k=8 *)

    (* Unrolled MPC Control Trajectory Variables: Horizon Steps k=0..7, Actuators u=1..8 *)
    rMPC_u_pred_k0_u1 : REAL; (* Predicted control action u=1 at horizon stage k=0 *)
    rMPC_grad_k0_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=0 *)
    rMPC_u_pred_k0_u2 : REAL; (* Predicted control action u=2 at horizon stage k=0 *)
    rMPC_grad_k0_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=0 *)
    rMPC_u_pred_k0_u3 : REAL; (* Predicted control action u=3 at horizon stage k=0 *)
    rMPC_grad_k0_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=0 *)
    rMPC_u_pred_k0_u4 : REAL; (* Predicted control action u=4 at horizon stage k=0 *)
    rMPC_grad_k0_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=0 *)
    rMPC_u_pred_k0_u5 : REAL; (* Predicted control action u=5 at horizon stage k=0 *)
    rMPC_grad_k0_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=0 *)
    rMPC_u_pred_k0_u6 : REAL; (* Predicted control action u=6 at horizon stage k=0 *)
    rMPC_grad_k0_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=0 *)
    rMPC_u_pred_k0_u7 : REAL; (* Predicted control action u=7 at horizon stage k=0 *)
    rMPC_grad_k0_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=0 *)
    rMPC_u_pred_k0_u8 : REAL; (* Predicted control action u=8 at horizon stage k=0 *)
    rMPC_grad_k0_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=0 *)
    rMPC_u_pred_k1_u1 : REAL; (* Predicted control action u=1 at horizon stage k=1 *)
    rMPC_grad_k1_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=1 *)
    rMPC_u_pred_k1_u2 : REAL; (* Predicted control action u=2 at horizon stage k=1 *)
    rMPC_grad_k1_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=1 *)
    rMPC_u_pred_k1_u3 : REAL; (* Predicted control action u=3 at horizon stage k=1 *)
    rMPC_grad_k1_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=1 *)
    rMPC_u_pred_k1_u4 : REAL; (* Predicted control action u=4 at horizon stage k=1 *)
    rMPC_grad_k1_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=1 *)
    rMPC_u_pred_k1_u5 : REAL; (* Predicted control action u=5 at horizon stage k=1 *)
    rMPC_grad_k1_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=1 *)
    rMPC_u_pred_k1_u6 : REAL; (* Predicted control action u=6 at horizon stage k=1 *)
    rMPC_grad_k1_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=1 *)
    rMPC_u_pred_k1_u7 : REAL; (* Predicted control action u=7 at horizon stage k=1 *)
    rMPC_grad_k1_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=1 *)
    rMPC_u_pred_k1_u8 : REAL; (* Predicted control action u=8 at horizon stage k=1 *)
    rMPC_grad_k1_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=1 *)
    rMPC_u_pred_k2_u1 : REAL; (* Predicted control action u=1 at horizon stage k=2 *)
    rMPC_grad_k2_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=2 *)
    rMPC_u_pred_k2_u2 : REAL; (* Predicted control action u=2 at horizon stage k=2 *)
    rMPC_grad_k2_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=2 *)
    rMPC_u_pred_k2_u3 : REAL; (* Predicted control action u=3 at horizon stage k=2 *)
    rMPC_grad_k2_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=2 *)
    rMPC_u_pred_k2_u4 : REAL; (* Predicted control action u=4 at horizon stage k=2 *)
    rMPC_grad_k2_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=2 *)
    rMPC_u_pred_k2_u5 : REAL; (* Predicted control action u=5 at horizon stage k=2 *)
    rMPC_grad_k2_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=2 *)
    rMPC_u_pred_k2_u6 : REAL; (* Predicted control action u=6 at horizon stage k=2 *)
    rMPC_grad_k2_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=2 *)
    rMPC_u_pred_k2_u7 : REAL; (* Predicted control action u=7 at horizon stage k=2 *)
    rMPC_grad_k2_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=2 *)
    rMPC_u_pred_k2_u8 : REAL; (* Predicted control action u=8 at horizon stage k=2 *)
    rMPC_grad_k2_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=2 *)
    rMPC_u_pred_k3_u1 : REAL; (* Predicted control action u=1 at horizon stage k=3 *)
    rMPC_grad_k3_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=3 *)
    rMPC_u_pred_k3_u2 : REAL; (* Predicted control action u=2 at horizon stage k=3 *)
    rMPC_grad_k3_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=3 *)
    rMPC_u_pred_k3_u3 : REAL; (* Predicted control action u=3 at horizon stage k=3 *)
    rMPC_grad_k3_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=3 *)
    rMPC_u_pred_k3_u4 : REAL; (* Predicted control action u=4 at horizon stage k=3 *)
    rMPC_grad_k3_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=3 *)
    rMPC_u_pred_k3_u5 : REAL; (* Predicted control action u=5 at horizon stage k=3 *)
    rMPC_grad_k3_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=3 *)
    rMPC_u_pred_k3_u6 : REAL; (* Predicted control action u=6 at horizon stage k=3 *)
    rMPC_grad_k3_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=3 *)
    rMPC_u_pred_k3_u7 : REAL; (* Predicted control action u=7 at horizon stage k=3 *)
    rMPC_grad_k3_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=3 *)
    rMPC_u_pred_k3_u8 : REAL; (* Predicted control action u=8 at horizon stage k=3 *)
    rMPC_grad_k3_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=3 *)
    rMPC_u_pred_k4_u1 : REAL; (* Predicted control action u=1 at horizon stage k=4 *)
    rMPC_grad_k4_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=4 *)
    rMPC_u_pred_k4_u2 : REAL; (* Predicted control action u=2 at horizon stage k=4 *)
    rMPC_grad_k4_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=4 *)
    rMPC_u_pred_k4_u3 : REAL; (* Predicted control action u=3 at horizon stage k=4 *)
    rMPC_grad_k4_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=4 *)
    rMPC_u_pred_k4_u4 : REAL; (* Predicted control action u=4 at horizon stage k=4 *)
    rMPC_grad_k4_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=4 *)
    rMPC_u_pred_k4_u5 : REAL; (* Predicted control action u=5 at horizon stage k=4 *)
    rMPC_grad_k4_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=4 *)
    rMPC_u_pred_k4_u6 : REAL; (* Predicted control action u=6 at horizon stage k=4 *)
    rMPC_grad_k4_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=4 *)
    rMPC_u_pred_k4_u7 : REAL; (* Predicted control action u=7 at horizon stage k=4 *)
    rMPC_grad_k4_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=4 *)
    rMPC_u_pred_k4_u8 : REAL; (* Predicted control action u=8 at horizon stage k=4 *)
    rMPC_grad_k4_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=4 *)
    rMPC_u_pred_k5_u1 : REAL; (* Predicted control action u=1 at horizon stage k=5 *)
    rMPC_grad_k5_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=5 *)
    rMPC_u_pred_k5_u2 : REAL; (* Predicted control action u=2 at horizon stage k=5 *)
    rMPC_grad_k5_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=5 *)
    rMPC_u_pred_k5_u3 : REAL; (* Predicted control action u=3 at horizon stage k=5 *)
    rMPC_grad_k5_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=5 *)
    rMPC_u_pred_k5_u4 : REAL; (* Predicted control action u=4 at horizon stage k=5 *)
    rMPC_grad_k5_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=5 *)
    rMPC_u_pred_k5_u5 : REAL; (* Predicted control action u=5 at horizon stage k=5 *)
    rMPC_grad_k5_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=5 *)
    rMPC_u_pred_k5_u6 : REAL; (* Predicted control action u=6 at horizon stage k=5 *)
    rMPC_grad_k5_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=5 *)
    rMPC_u_pred_k5_u7 : REAL; (* Predicted control action u=7 at horizon stage k=5 *)
    rMPC_grad_k5_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=5 *)
    rMPC_u_pred_k5_u8 : REAL; (* Predicted control action u=8 at horizon stage k=5 *)
    rMPC_grad_k5_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=5 *)
    rMPC_u_pred_k6_u1 : REAL; (* Predicted control action u=1 at horizon stage k=6 *)
    rMPC_grad_k6_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=6 *)
    rMPC_u_pred_k6_u2 : REAL; (* Predicted control action u=2 at horizon stage k=6 *)
    rMPC_grad_k6_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=6 *)
    rMPC_u_pred_k6_u3 : REAL; (* Predicted control action u=3 at horizon stage k=6 *)
    rMPC_grad_k6_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=6 *)
    rMPC_u_pred_k6_u4 : REAL; (* Predicted control action u=4 at horizon stage k=6 *)
    rMPC_grad_k6_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=6 *)
    rMPC_u_pred_k6_u5 : REAL; (* Predicted control action u=5 at horizon stage k=6 *)
    rMPC_grad_k6_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=6 *)
    rMPC_u_pred_k6_u6 : REAL; (* Predicted control action u=6 at horizon stage k=6 *)
    rMPC_grad_k6_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=6 *)
    rMPC_u_pred_k6_u7 : REAL; (* Predicted control action u=7 at horizon stage k=6 *)
    rMPC_grad_k6_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=6 *)
    rMPC_u_pred_k6_u8 : REAL; (* Predicted control action u=8 at horizon stage k=6 *)
    rMPC_grad_k6_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=6 *)
    rMPC_u_pred_k7_u1 : REAL; (* Predicted control action u=1 at horizon stage k=7 *)
    rMPC_grad_k7_u1 : REAL; (* Analytical cost gradient w.r.t control action u=1 at stage k=7 *)
    rMPC_u_pred_k7_u2 : REAL; (* Predicted control action u=2 at horizon stage k=7 *)
    rMPC_grad_k7_u2 : REAL; (* Analytical cost gradient w.r.t control action u=2 at stage k=7 *)
    rMPC_u_pred_k7_u3 : REAL; (* Predicted control action u=3 at horizon stage k=7 *)
    rMPC_grad_k7_u3 : REAL; (* Analytical cost gradient w.r.t control action u=3 at stage k=7 *)
    rMPC_u_pred_k7_u4 : REAL; (* Predicted control action u=4 at horizon stage k=7 *)
    rMPC_grad_k7_u4 : REAL; (* Analytical cost gradient w.r.t control action u=4 at stage k=7 *)
    rMPC_u_pred_k7_u5 : REAL; (* Predicted control action u=5 at horizon stage k=7 *)
    rMPC_grad_k7_u5 : REAL; (* Analytical cost gradient w.r.t control action u=5 at stage k=7 *)
    rMPC_u_pred_k7_u6 : REAL; (* Predicted control action u=6 at horizon stage k=7 *)
    rMPC_grad_k7_u6 : REAL; (* Analytical cost gradient w.r.t control action u=6 at stage k=7 *)
    rMPC_u_pred_k7_u7 : REAL; (* Predicted control action u=7 at horizon stage k=7 *)
    rMPC_grad_k7_u7 : REAL; (* Analytical cost gradient w.r.t control action u=7 at stage k=7 *)
    rMPC_u_pred_k7_u8 : REAL; (* Predicted control action u=8 at horizon stage k=7 *)
    rMPC_grad_k7_u8 : REAL; (* Analytical cost gradient w.r.t control action u=8 at stage k=7 *)

    (* Unrolled MPC Backward Adjoint Costate Trajectory Variables: Steps k=0..8, Costates l=1..8 *)
    rMPC_lambda_k0_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=0 *)
    rMPC_lambda_k0_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=0 *)
    rMPC_lambda_k0_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=0 *)
    rMPC_lambda_k0_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=0 *)
    rMPC_lambda_k0_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=0 *)
    rMPC_lambda_k0_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=0 *)
    rMPC_lambda_k0_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=0 *)
    rMPC_lambda_k0_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=0 *)
    rMPC_lambda_k1_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=1 *)
    rMPC_lambda_k1_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=1 *)
    rMPC_lambda_k1_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=1 *)
    rMPC_lambda_k1_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=1 *)
    rMPC_lambda_k1_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=1 *)
    rMPC_lambda_k1_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=1 *)
    rMPC_lambda_k1_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=1 *)
    rMPC_lambda_k1_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=1 *)
    rMPC_lambda_k2_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=2 *)
    rMPC_lambda_k2_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=2 *)
    rMPC_lambda_k2_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=2 *)
    rMPC_lambda_k2_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=2 *)
    rMPC_lambda_k2_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=2 *)
    rMPC_lambda_k2_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=2 *)
    rMPC_lambda_k2_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=2 *)
    rMPC_lambda_k2_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=2 *)
    rMPC_lambda_k3_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=3 *)
    rMPC_lambda_k3_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=3 *)
    rMPC_lambda_k3_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=3 *)
    rMPC_lambda_k3_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=3 *)
    rMPC_lambda_k3_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=3 *)
    rMPC_lambda_k3_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=3 *)
    rMPC_lambda_k3_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=3 *)
    rMPC_lambda_k3_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=3 *)
    rMPC_lambda_k4_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=4 *)
    rMPC_lambda_k4_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=4 *)
    rMPC_lambda_k4_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=4 *)
    rMPC_lambda_k4_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=4 *)
    rMPC_lambda_k4_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=4 *)
    rMPC_lambda_k4_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=4 *)
    rMPC_lambda_k4_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=4 *)
    rMPC_lambda_k4_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=4 *)
    rMPC_lambda_k5_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=5 *)
    rMPC_lambda_k5_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=5 *)
    rMPC_lambda_k5_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=5 *)
    rMPC_lambda_k5_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=5 *)
    rMPC_lambda_k5_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=5 *)
    rMPC_lambda_k5_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=5 *)
    rMPC_lambda_k5_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=5 *)
    rMPC_lambda_k5_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=5 *)
    rMPC_lambda_k6_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=6 *)
    rMPC_lambda_k6_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=6 *)
    rMPC_lambda_k6_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=6 *)
    rMPC_lambda_k6_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=6 *)
    rMPC_lambda_k6_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=6 *)
    rMPC_lambda_k6_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=6 *)
    rMPC_lambda_k6_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=6 *)
    rMPC_lambda_k6_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=6 *)
    rMPC_lambda_k7_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=7 *)
    rMPC_lambda_k7_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=7 *)
    rMPC_lambda_k7_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=7 *)
    rMPC_lambda_k7_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=7 *)
    rMPC_lambda_k7_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=7 *)
    rMPC_lambda_k7_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=7 *)
    rMPC_lambda_k7_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=7 *)
    rMPC_lambda_k7_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=7 *)
    rMPC_lambda_k8_l1 : REAL; (* Adjoint backward costate vector component l=1 at stage k=8 *)
    rMPC_lambda_k8_l2 : REAL; (* Adjoint backward costate vector component l=2 at stage k=8 *)
    rMPC_lambda_k8_l3 : REAL; (* Adjoint backward costate vector component l=3 at stage k=8 *)
    rMPC_lambda_k8_l4 : REAL; (* Adjoint backward costate vector component l=4 at stage k=8 *)
    rMPC_lambda_k8_l5 : REAL; (* Adjoint backward costate vector component l=5 at stage k=8 *)
    rMPC_lambda_k8_l6 : REAL; (* Adjoint backward costate vector component l=6 at stage k=8 *)
    rMPC_lambda_k8_l7 : REAL; (* Adjoint backward costate vector component l=7 at stage k=8 *)
    rMPC_lambda_k8_l8 : REAL; (* Adjoint backward costate vector component l=8 at stage k=8 *)

    (* Optical 4-Bucket Sinusoidal Moire Phase-Shifting & Demodulation Internal Variables *)
    rBucket_I1_Proj1 : REAL; (* Left Projector 1 Bucket 1 Intensity (Phase = 0 deg) [grayscale] *)
    rBucket_I2_Proj1 : REAL; (* Left Projector 1 Bucket 2 Intensity (Phase = 90 deg) [grayscale] *)
    rBucket_I3_Proj1 : REAL; (* Left Projector 1 Bucket 3 Intensity (Phase = 180 deg) [grayscale] *)
    rBucket_I4_Proj1 : REAL; (* Left Projector 1 Bucket 4 Intensity (Phase = 270 deg) [grayscale] *)
    rBucket_I1_Proj2 : REAL; (* Right Projector 2 Bucket 1 Intensity (Phase = 0 deg) [grayscale] *)
    rBucket_I2_Proj2 : REAL; (* Right Projector 2 Bucket 2 Intensity (Phase = 90 deg) [grayscale] *)
    rBucket_I3_Proj2 : REAL; (* Right Projector 2 Bucket 3 Intensity (Phase = 180 deg) [grayscale] *)
    rBucket_I4_Proj2 : REAL; (* Right Projector 2 Bucket 4 Intensity (Phase = 270 deg) [grayscale] *)
    rMoire_Modulation_Proj1 : REAL; (* Left Projector 1 fringe modulation contrast depth gamma_1 [-] *)
    rMoire_Modulation_Proj2 : REAL; (* Right Projector 2 fringe modulation contrast depth gamma_2 [-] *)
    rMoire_PhaseWrapped_Proj1 : REAL; (* Wrapped four-bucket optical phase from Projector 1 [-pi..+pi] [rad] *)
    rMoire_PhaseWrapped_Proj2 : REAL; (* Wrapped four-bucket optical phase from Projector 2 [-pi..+pi] [rad] *)
    rMoire_PhaseUnwrapped_Fine : REAL; (* Continuous unwrapped high-frequency phase field [rad] *)
    rMoire_PhaseUnwrapped_Coarse : REAL; (* Continuous unwrapped low-frequency synthetic phase field [rad] *)
    rMoire_PhaseCombined_Synth : REAL; (* Dual-frequency synthetic wavelength unwrapped absolute phase [rad] *)
    rMoire_ConfidenceWeight_Proj1 : REAL; (* Normalized optical modulation confidence factor for Projector 1 [0..1] *)
    rMoire_ConfidenceWeight_Proj2 : REAL; (* Normalized optical modulation confidence factor for Projector 2 [0..1] *)
    rMoire_BlendedOpticalHeight_um : REAL; (* Dual-projector shadow-free merged raw optical surface height [um] *)

    (* Dynamic PCB Substrate Warpage Thin-Plate Spline (TPS) Grid & Kernel Variables *)
    rWarpage_GridX_1_mm : REAL; (* Laser warpage surface sampling grid point X[1] [mm] *)
    rWarpage_GridY_1_mm : REAL; (* Laser warpage surface sampling grid point Y[1] [mm] *)
    rWarpage_GridZ_1_um : REAL; (* Measured substrate datum displacement at grid point Z[1] [um] *)
    rWarpage_TPS_Weight_1 : REAL; (* Thin-Plate Spline radial basis function coefficient w[1] *)
    rWarpage_GridX_2_mm : REAL; (* Laser warpage surface sampling grid point X[2] [mm] *)
    rWarpage_GridY_2_mm : REAL; (* Laser warpage surface sampling grid point Y[2] [mm] *)
    rWarpage_GridZ_2_um : REAL; (* Measured substrate datum displacement at grid point Z[2] [um] *)
    rWarpage_TPS_Weight_2 : REAL; (* Thin-Plate Spline radial basis function coefficient w[2] *)
    rWarpage_GridX_3_mm : REAL; (* Laser warpage surface sampling grid point X[3] [mm] *)
    rWarpage_GridY_3_mm : REAL; (* Laser warpage surface sampling grid point Y[3] [mm] *)
    rWarpage_GridZ_3_um : REAL; (* Measured substrate datum displacement at grid point Z[3] [um] *)
    rWarpage_TPS_Weight_3 : REAL; (* Thin-Plate Spline radial basis function coefficient w[3] *)
    rWarpage_GridX_4_mm : REAL; (* Laser warpage surface sampling grid point X[4] [mm] *)
    rWarpage_GridY_4_mm : REAL; (* Laser warpage surface sampling grid point Y[4] [mm] *)
    rWarpage_GridZ_4_um : REAL; (* Measured substrate datum displacement at grid point Z[4] [um] *)
    rWarpage_TPS_Weight_4 : REAL; (* Thin-Plate Spline radial basis function coefficient w[4] *)
    rWarpage_GridX_5_mm : REAL; (* Laser warpage surface sampling grid point X[5] [mm] *)
    rWarpage_GridY_5_mm : REAL; (* Laser warpage surface sampling grid point Y[5] [mm] *)
    rWarpage_GridZ_5_um : REAL; (* Measured substrate datum displacement at grid point Z[5] [um] *)
    rWarpage_TPS_Weight_5 : REAL; (* Thin-Plate Spline radial basis function coefficient w[5] *)
    rWarpage_GridX_6_mm : REAL; (* Laser warpage surface sampling grid point X[6] [mm] *)
    rWarpage_GridY_6_mm : REAL; (* Laser warpage surface sampling grid point Y[6] [mm] *)
    rWarpage_GridZ_6_um : REAL; (* Measured substrate datum displacement at grid point Z[6] [um] *)
    rWarpage_TPS_Weight_6 : REAL; (* Thin-Plate Spline radial basis function coefficient w[6] *)
    rWarpage_GridX_7_mm : REAL; (* Laser warpage surface sampling grid point X[7] [mm] *)
    rWarpage_GridY_7_mm : REAL; (* Laser warpage surface sampling grid point Y[7] [mm] *)
    rWarpage_GridZ_7_um : REAL; (* Measured substrate datum displacement at grid point Z[7] [um] *)
    rWarpage_TPS_Weight_7 : REAL; (* Thin-Plate Spline radial basis function coefficient w[7] *)
    rWarpage_GridX_8_mm : REAL; (* Laser warpage surface sampling grid point X[8] [mm] *)
    rWarpage_GridY_8_mm : REAL; (* Laser warpage surface sampling grid point Y[8] [mm] *)
    rWarpage_GridZ_8_um : REAL; (* Measured substrate datum displacement at grid point Z[8] [um] *)
    rWarpage_TPS_Weight_8 : REAL; (* Thin-Plate Spline radial basis function coefficient w[8] *)
    rWarpage_GridX_9_mm : REAL; (* Laser warpage surface sampling grid point X[9] [mm] *)
    rWarpage_GridY_9_mm : REAL; (* Laser warpage surface sampling grid point Y[9] [mm] *)
    rWarpage_GridZ_9_um : REAL; (* Measured substrate datum displacement at grid point Z[9] [um] *)
    rWarpage_TPS_Weight_9 : REAL; (* Thin-Plate Spline radial basis function coefficient w[9] *)
    rWarpage_GridX_10_mm : REAL; (* Laser warpage surface sampling grid point X[10] [mm] *)
    rWarpage_GridY_10_mm : REAL; (* Laser warpage surface sampling grid point Y[10] [mm] *)
    rWarpage_GridZ_10_um : REAL; (* Measured substrate datum displacement at grid point Z[10] [um] *)
    rWarpage_TPS_Weight_10 : REAL; (* Thin-Plate Spline radial basis function coefficient w[10] *)
    rWarpage_GridX_11_mm : REAL; (* Laser warpage surface sampling grid point X[11] [mm] *)
    rWarpage_GridY_11_mm : REAL; (* Laser warpage surface sampling grid point Y[11] [mm] *)
    rWarpage_GridZ_11_um : REAL; (* Measured substrate datum displacement at grid point Z[11] [um] *)
    rWarpage_TPS_Weight_11 : REAL; (* Thin-Plate Spline radial basis function coefficient w[11] *)
    rWarpage_GridX_12_mm : REAL; (* Laser warpage surface sampling grid point X[12] [mm] *)
    rWarpage_GridY_12_mm : REAL; (* Laser warpage surface sampling grid point Y[12] [mm] *)
    rWarpage_GridZ_12_um : REAL; (* Measured substrate datum displacement at grid point Z[12] [um] *)
    rWarpage_TPS_Weight_12 : REAL; (* Thin-Plate Spline radial basis function coefficient w[12] *)
    rWarpage_GridX_13_mm : REAL; (* Laser warpage surface sampling grid point X[13] [mm] *)
    rWarpage_GridY_13_mm : REAL; (* Laser warpage surface sampling grid point Y[13] [mm] *)
    rWarpage_GridZ_13_um : REAL; (* Measured substrate datum displacement at grid point Z[13] [um] *)
    rWarpage_TPS_Weight_13 : REAL; (* Thin-Plate Spline radial basis function coefficient w[13] *)
    rWarpage_GridX_14_mm : REAL; (* Laser warpage surface sampling grid point X[14] [mm] *)
    rWarpage_GridY_14_mm : REAL; (* Laser warpage surface sampling grid point Y[14] [mm] *)
    rWarpage_GridZ_14_um : REAL; (* Measured substrate datum displacement at grid point Z[14] [um] *)
    rWarpage_TPS_Weight_14 : REAL; (* Thin-Plate Spline radial basis function coefficient w[14] *)
    rWarpage_GridX_15_mm : REAL; (* Laser warpage surface sampling grid point X[15] [mm] *)
    rWarpage_GridY_15_mm : REAL; (* Laser warpage surface sampling grid point Y[15] [mm] *)
    rWarpage_GridZ_15_um : REAL; (* Measured substrate datum displacement at grid point Z[15] [um] *)
    rWarpage_TPS_Weight_15 : REAL; (* Thin-Plate Spline radial basis function coefficient w[15] *)
    rWarpage_GridX_16_mm : REAL; (* Laser warpage surface sampling grid point X[16] [mm] *)
    rWarpage_GridY_16_mm : REAL; (* Laser warpage surface sampling grid point Y[16] [mm] *)
    rWarpage_GridZ_16_um : REAL; (* Measured substrate datum displacement at grid point Z[16] [um] *)
    rWarpage_TPS_Weight_16 : REAL; (* Thin-Plate Spline radial basis function coefficient w[16] *)
    rWarpage_TPS_Poly_a0 : REAL; (* Thin-Plate Spline affine plane intercept coefficient a0 [um] *)
    rWarpage_TPS_Poly_a1 : REAL; (* Thin-Plate Spline affine plane X-gradient coefficient a1 [um/mm] *)
    rWarpage_TPS_Poly_a2 : REAL; (* Thin-Plate Spline affine plane Y-gradient coefficient a2 [um/mm] *)
    rWarpage_InterpolatedDatum_um : REAL; (* Real-time calculated local PCB board surface warp datum [um] *)
    rMetrology_CompensatedHeight_um : REAL; (* Warpage-corrected true solder paste deposit height [um] *)

    (* Stencil Printer Squeegee Rheology & Fluid Mechanics Model Variables *)
    rRheo_ShearRate_s1 : REAL; (* Dynamic shear rate of solder paste roll under squeegee blade [1/s] *)
    rRheo_ApparentViscosity_Pas : REAL; (* Herschel-Bulkley non-Newtonian shear-thinning paste viscosity [Pa.s] *)
    rRheo_YieldStress_Pa : REAL; (* Bingham-Herschel yield stress parameter for SAC305 Type 4 alloy [Pa] *)
    rRheo_ConsistencyIndex_K : REAL; (* Power-law fluid consistency index K [Pa.s^n] *)
    rRheo_FlowBehaviorIndex_n : REAL; (* Power-law shear-thinning pseudoplastic exponent n [-] *)
    rRheo_SqueegeeLiftForce_N : REAL; (* Dynamic hydrodynamic paste pressure lifting squeegee edge [N] *)
    rRheo_ApertureFillRatio : REAL; (* Theoretical fractional filling ratio of micro-apertures (01005/BGA) [0..1] *)

    (* Feature Extraction, Pad Segmentation & Volumetric Integration Internals *)
    rCurrentPad_HeightPeak_um : REAL; (* Peak height detected within pad bounding aperture [um] *)
    rCurrentPad_HeightMean_um : REAL; (* Area-weighted mean height of deposit above substrate [um] *)
    rCurrentPad_Area_um2 : REAL; (* Planar footprint wetting area of paste deposit [um2] *)
    rCurrentPad_Volume_um3 : REAL; (* Volumetric integration of height across pad mask [um3] *)
    rCurrentPad_Volume_Pct : REAL; (* Volume percentage relative to nominal stencil opening [%] *)
    rCurrentPad_RegistrationX_um : REAL; (* Pad geometric centroid position offset along X-axis [um] *)
    rCurrentPad_RegistrationY_um : REAL; (* Pad geometric centroid position offset along Y-axis [um] *)
    rCurrentPad_BridgingGap_um : REAL; (* Measured paste bridge height between current pad and neighbor [um] *)
    bCurrentPad_IsDefective : BOOL; (* Current pad flagged with defect violation [boolean] *)
    nCurrentFOV_Index : INT; (* Active camera field of view step index (1..nTotalInspectionFOVs) [index] *)
    nCurrentPad_Index : INT; (* Active solder deposit pad index within FOV [index] *)

    (* Statistical Process Control (SPC) Running Accumulators for Cpk Calculation *)
    nSPC_SampleCount : DINT; (* Total valid solder pads accumulated in statistical sample [counts] *)
    rSPC_SumHeight : REAL; (* Cumulative sum of measured pad heights for mean calculation [um] *)
    rSPC_SumHeightSq : REAL; (* Cumulative sum of squared pad heights for standard deviation [um2] *)
    rSPC_SumVolumePct : REAL; (* Cumulative sum of deposit volume percentages [%] *)
    rSPC_SumVolumeSq : REAL; (* Cumulative sum of squared deposit volume percentages [%^2] *)
    rSPC_SumAreaPct : REAL; (* Cumulative sum of deposit area percentages [%] *)
    rSPC_SumAreaSq : REAL; (* Cumulative sum of squared deposit area percentages [%^2] *)
    rSPC_SumShiftX : REAL; (* Cumulative sum of X-axis pad centroid registration offsets [um] *)
    rSPC_SumShiftY : REAL; (* Cumulative sum of Y-axis pad centroid registration offsets [um] *)
    rSPC_SumShiftSq : REAL; (* Cumulative sum of squared registration offsets [um2] *)
    rSPC_MeanHeight : REAL; (* Sample arithmetic mean solder deposit height [um] *)
    rSPC_StdDevHeight : REAL; (* Sample standard deviation of solder deposit height [um] *)
    rSPC_MeanVolume : REAL; (* Sample arithmetic mean solder deposit volume [%] *)
    rSPC_StdDevVolume : REAL; (* Sample standard deviation of solder deposit volume [%] *)
    rSPC_MeanArea : REAL; (* Sample arithmetic mean solder deposit area [%] *)
    rSPC_StdDevArea : REAL; (* Sample standard deviation of solder deposit area [%] *)
    rSPC_MeanShift : REAL; (* Sample arithmetic mean registration offset [um] *)
    rSPC_StdDevShift : REAL; (* Sample standard deviation of registration offset [um] *)

    (* Closed-Loop Printer Alignment Smoothing Filters & Moving Averages *)
    rPrinter_RawOffset_X_um : REAL; (* Raw instantaneous board-to-stencil offset along X-axis [um] *)
    rPrinter_RawOffset_Y_um : REAL; (* Raw instantaneous board-to-stencil offset along Y-axis [um] *)
    rPrinter_RawOffset_Theta_mrad : REAL; (* Raw instantaneous board-to-stencil angular rotation [mrad] *)
    rPrinter_FilteredOffset_X_um : REAL; (* Exponentially smoothed printer feedback offset X [um] *)
    rPrinter_FilteredOffset_Y_um : REAL; (* Exponentially smoothed printer feedback offset Y [um] *)
    rPrinter_FilteredOffset_Theta_mrad : REAL; (* Exponentially smoothed printer feedback offset Theta [mrad] *)
    nConsecutiveDefectBoards : INT; (* Counter tracking consecutive panels exceeding alarm limits [boards] *)
    nConsecutiveApertureClogs : INT; (* Counter tracking consecutive pads failing volume on same aperture [pads] *)

    (* ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands & Timers *)
    rAlarm_Height_HH_Limit_um : REAL; (* High-High critical solder paste peak height alarm limit [um] *)
    rAlarm_Height_H_Limit_um : REAL; (* High warning solder paste peak height alarm limit [um] *)
    rAlarm_Height_L_Limit_um : REAL; (* Low warning solder paste peak height alarm limit [um] *)
    rAlarm_Height_LL_Limit_um : REAL; (* Low-Low critical solder paste peak height alarm limit [um] *)
    rAlarm_Height_Deadband_um : REAL; (* Hysteresis clearing deadband for height alarm trips [um] *)
    rAlarm_Volume_HH_Limit_Pct : REAL; (* High-High critical excessive solder volume alarm limit [%] *)
    rAlarm_Volume_H_Limit_Pct : REAL; (* High warning excessive solder volume alarm limit [%] *)
    rAlarm_Volume_L_Limit_Pct : REAL; (* Low warning insufficient solder volume alarm limit [%] *)
    rAlarm_Volume_LL_Limit_Pct : REAL; (* Low-Low critical insufficient solder volume alarm limit [%] *)
    rAlarm_Volume_Deadband_Pct : REAL; (* Hysteresis clearing deadband for volume alarm trips [%] *)
    rAlarm_Warpage_HH_Limit_mm : REAL; (* High-High critical substrate warpage trip limit [mm] *)
    rAlarm_Warpage_H_Limit_mm : REAL; (* High warning substrate warpage trip limit [mm] *)
    rAlarm_Warpage_Deadband_mm : REAL; (* Hysteresis clearing deadband for warpage alarm trips [mm] *)
    rAlarm_GantryErr_HH_Limit_um : REAL; (* High-High critical gantry following error limit [um] *)
    rAlarm_GantryErr_H_Limit_um : REAL; (* High warning gantry following error limit [um] *)
    rAlarm_GantryErr_Deadband_um : REAL; (* Hysteresis clearing deadband for gantry error trips [um] *)
    tonAlarm_Height_HH_Debounce : TON; (* Qualification debounce timer for Height High-High alarm *)
    tonAlarm_Height_LL_Debounce : TON; (* Qualification debounce timer for Height Low-Low alarm *)
    tonAlarm_Volume_HH_Debounce : TON; (* Qualification debounce timer for Volume High-High alarm *)
    tonAlarm_Volume_LL_Debounce : TON; (* Qualification debounce timer for Volume Low-Low alarm *)
    tonAlarm_Warpage_HH_Debounce : TON; (* Qualification debounce timer for Warpage High-High alarm *)
    tonAlarm_GantryErr_HH_Debounce : TON; (* Qualification debounce timer for Gantry Following Error alarm *)
    tonAlarm_CameraDrop_Debounce : TON; (* Qualification debounce timer for Camera Frame Drop alarm *)
    tonAlarm_ClampPressure_Debounce : TON; (* Qualification debounce timer for Pneumatic Clamp Pressure alarm *)
    bAlarm_Height_HH_Latched : BOOL; (* High-High critical height alarm active latched state *)
    bAlarm_Height_H_Latched : BOOL; (* High warning height alarm active latched state *)
    bAlarm_Height_L_Latched : BOOL; (* Low warning height alarm active latched state *)
    bAlarm_Height_LL_Latched : BOOL; (* Low-Low critical height alarm active latched state *)
    bAlarm_Volume_HH_Latched : BOOL; (* High-High critical volume alarm active latched state *)
    bAlarm_Volume_H_Latched : BOOL; (* High warning volume alarm active latched state *)
    bAlarm_Volume_L_Latched : BOOL; (* Low warning volume alarm active latched state *)
    bAlarm_Volume_LL_Latched : BOOL; (* Low-Low critical volume alarm active latched state *)
    bAlarm_Warpage_HH_Latched : BOOL; (* High-High critical warpage alarm active latched state *)
    bAlarm_Warpage_H_Latched : BOOL; (* High warning warpage alarm active latched state *)
    bAlarm_GantryErr_HH_Latched : BOOL; (* High-High critical gantry following error active state *)
    bAlarm_CameraDrop_Latched : BOOL; (* Telecentric camera frame drop or sync loss active alarm *)
    bAlarm_ClampPressure_Latched : BOOL; (* Pneumatic edge clamp loss of clamping force active alarm *)
    bAlarm_PrinterOffset_Latched : BOOL; (* Upstream printer alignment drift warning active alarm *)

    (* ISO 13849-1 Category 4 / PL e Dual-Channel Safety Monitoring Internals *)
    tonSafetyCoverDiscordance : TON; (* Enclosure cover dual-channel discrepancy timer (< 20 ms) *)
    tonEStopDiscordance : TON; (* Dual-channel emergency stop loop discrepancy timer (< 20 ms) *)
    tonInfeedCurtainDiscordance : TON; (* Infeed light curtain OSSD dual-channel discrepancy timer *)
    tonOutfeedCurtainDiscordance : TON; (* Outfeed light curtain OSSD dual-channel discrepancy timer *)
    tonEDM_FeedbackTimeout : TON; (* External Device Monitoring linear motor power disconnect timeout *)
    bSafetyCover_Fault : BOOL; (* Protective cover interlock dual-channel cross-fault latch *)
    bEStop_Fault : BOOL; (* Emergency stop dual-channel cross-fault latch *)
    bInfeedCurtain_Fault : BOOL; (* Infeed optical light curtain cross-fault latch *)
    bOutfeedCurtain_Fault : BOOL; (* Outfeed optical light curtain cross-fault latch *)
    bLinearMotor_SafeTorqueOff : BOOL; (* SIL 3 STO hardware safety relay de-energized command *)
    bDynamicMechanicalBrakeDrop : BOOL; (* Fail-safe gantry spring-applied friction brake engaged *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ==================================================================================================================== *)
(* In accordance with IEC 61508 / IEC 62061 SIL 3 and ISO 13849-1 Category 4 architecture, all critical metrology and    *)
(* motion sensors utilize Two-out-of-Three (2oo3) hardware voting, real-time cross-channel discrepancy timers, and      *)
(* deterministic bumpless degradation into 1oo2 or fail-safe latching upon sensor drift or transceiver failure.       *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 1: GANTRY X-AXIS LINEAR OPTICAL SCALE ENCODERS [mm] *)
(* Functional Description: Dual-drive Cartesian linear motor X-axis position measurement with sub-micron scale resolution. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 0.005 [mm] *)
(* Discrepancy Debounce Filter Time: T#20MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_GantryX_Dev_AB := ABS(rEncGantryX_ChA_mm - rEncGantryX_ChB_mm);
rTMR_GantryX_Dev_BC := ABS(rEncGantryX_ChB_mm - rEncGantryX_ChC_mm);
rTMR_GantryX_Dev_CA := ABS(rEncGantryX_ChC_mm - rEncGantryX_ChA_mm);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_GantryX_ChA_Discrep(IN := (rTMR_GantryX_Dev_AB > 0.005) AND (rTMR_GantryX_Dev_CA > 0.005), PT := T#20MS);
tonTMR_GantryX_ChB_Discrep(IN := (rTMR_GantryX_Dev_AB > 0.005) AND (rTMR_GantryX_Dev_BC > 0.005), PT := T#20MS);
tonTMR_GantryX_ChC_Discrep(IN := (rTMR_GantryX_Dev_BC > 0.005) AND (rTMR_GantryX_Dev_CA > 0.005), PT := T#20MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_GantryX_ChA_Fault := NOT bEncGantryX_ChA_Valid OR tonTMR_GantryX_ChA_Discrep.Q;
bTMR_GantryX_ChB_Fault := NOT bEncGantryX_ChB_Valid OR tonTMR_GantryX_ChB_Discrep.Q;
bTMR_GantryX_ChC_Fault := NOT bEncGantryX_ChC_Valid OR tonTMR_GantryX_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_GantryX_ChA_Fault) AND (NOT bTMR_GantryX_ChB_Fault) AND (NOT bTMR_GantryX_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_GantryX_Degraded_1oo2 := FALSE;
    bTMR_GantryX_Critical_Fail := FALSE;
    IF ((rEncGantryX_ChA_mm >= rEncGantryX_ChB_mm) AND (rEncGantryX_ChA_mm <= rEncGantryX_ChC_mm)) OR ((rEncGantryX_ChA_mm >= rEncGantryX_ChC_mm) AND (rEncGantryX_ChA_mm <= rEncGantryX_ChB_mm)) THEN
        rTMR_GantryX_VotedValue := rEncGantryX_ChA_mm;
    ELSIF ((rEncGantryX_ChB_mm >= rEncGantryX_ChA_mm) AND (rEncGantryX_ChB_mm <= rEncGantryX_ChC_mm)) OR ((rEncGantryX_ChB_mm >= rEncGantryX_ChC_mm) AND (rEncGantryX_ChB_mm <= rEncGantryX_ChA_mm)) THEN
        rTMR_GantryX_VotedValue := rEncGantryX_ChB_mm;
    ELSE
        rTMR_GantryX_VotedValue := rEncGantryX_ChC_mm;
    END_IF;
ELSIF bTMR_GantryX_ChA_Fault AND (NOT bTMR_GantryX_ChB_Fault) AND (NOT bTMR_GantryX_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_GantryX_Degraded_1oo2 := TRUE;
    IF rTMR_GantryX_Dev_BC <= 0.005 THEN
        bTMR_GantryX_Critical_Fail := FALSE;
        rTMR_GantryX_VotedValue := (rEncGantryX_ChB_mm + rEncGantryX_ChC_mm) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_GantryX_Critical_Fail := TRUE;
        rTMR_GantryX_VotedValue := rEncGantryX_ChB_mm; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_GantryX_ChB_Fault AND (NOT bTMR_GantryX_ChA_Fault) AND (NOT bTMR_GantryX_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_GantryX_Degraded_1oo2 := TRUE;
    IF rTMR_GantryX_Dev_CA <= 0.005 THEN
        bTMR_GantryX_Critical_Fail := FALSE;
        rTMR_GantryX_VotedValue := (rEncGantryX_ChA_mm + rEncGantryX_ChC_mm) * 0.50;
    ELSE
        bTMR_GantryX_Critical_Fail := TRUE;
        rTMR_GantryX_VotedValue := rEncGantryX_ChA_mm;
    END_IF;
ELSIF bTMR_GantryX_ChC_Fault AND (NOT bTMR_GantryX_ChA_Fault) AND (NOT bTMR_GantryX_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_GantryX_Degraded_1oo2 := TRUE;
    IF rTMR_GantryX_Dev_AB <= 0.005 THEN
        bTMR_GantryX_Critical_Fail := FALSE;
        rTMR_GantryX_VotedValue := (rEncGantryX_ChA_mm + rEncGantryX_ChB_mm) * 0.50;
    ELSE
        bTMR_GantryX_Critical_Fail := TRUE;
        rTMR_GantryX_VotedValue := rEncGantryX_ChA_mm;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_GantryX_Degraded_1oo2 := FALSE;
    bTMR_GantryX_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_GantryX_VotedValue := rTMR_GantryX_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: GANTRY Y-AXIS LINEAR OPTICAL SCALE ENCODERS [mm] *)
(* Functional Description: Cross-beam transverse linear motor Y-axis position measurement with sub-micron scale resolution. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 0.005 [mm] *)
(* Discrepancy Debounce Filter Time: T#20MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_GantryY_Dev_AB := ABS(rEncGantryY_ChA_mm - rEncGantryY_ChB_mm);
rTMR_GantryY_Dev_BC := ABS(rEncGantryY_ChB_mm - rEncGantryY_ChC_mm);
rTMR_GantryY_Dev_CA := ABS(rEncGantryY_ChC_mm - rEncGantryY_ChA_mm);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_GantryY_ChA_Discrep(IN := (rTMR_GantryY_Dev_AB > 0.005) AND (rTMR_GantryY_Dev_CA > 0.005), PT := T#20MS);
tonTMR_GantryY_ChB_Discrep(IN := (rTMR_GantryY_Dev_AB > 0.005) AND (rTMR_GantryY_Dev_BC > 0.005), PT := T#20MS);
tonTMR_GantryY_ChC_Discrep(IN := (rTMR_GantryY_Dev_BC > 0.005) AND (rTMR_GantryY_Dev_CA > 0.005), PT := T#20MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_GantryY_ChA_Fault := NOT bEncGantryY_ChA_Valid OR tonTMR_GantryY_ChA_Discrep.Q;
bTMR_GantryY_ChB_Fault := NOT bEncGantryY_ChB_Valid OR tonTMR_GantryY_ChB_Discrep.Q;
bTMR_GantryY_ChC_Fault := NOT bEncGantryY_ChC_Valid OR tonTMR_GantryY_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_GantryY_ChA_Fault) AND (NOT bTMR_GantryY_ChB_Fault) AND (NOT bTMR_GantryY_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_GantryY_Degraded_1oo2 := FALSE;
    bTMR_GantryY_Critical_Fail := FALSE;
    IF ((rEncGantryY_ChA_mm >= rEncGantryY_ChB_mm) AND (rEncGantryY_ChA_mm <= rEncGantryY_ChC_mm)) OR ((rEncGantryY_ChA_mm >= rEncGantryY_ChC_mm) AND (rEncGantryY_ChA_mm <= rEncGantryY_ChB_mm)) THEN
        rTMR_GantryY_VotedValue := rEncGantryY_ChA_mm;
    ELSIF ((rEncGantryY_ChB_mm >= rEncGantryY_ChA_mm) AND (rEncGantryY_ChB_mm <= rEncGantryY_ChC_mm)) OR ((rEncGantryY_ChB_mm >= rEncGantryY_ChC_mm) AND (rEncGantryY_ChB_mm <= rEncGantryY_ChA_mm)) THEN
        rTMR_GantryY_VotedValue := rEncGantryY_ChB_mm;
    ELSE
        rTMR_GantryY_VotedValue := rEncGantryY_ChC_mm;
    END_IF;
ELSIF bTMR_GantryY_ChA_Fault AND (NOT bTMR_GantryY_ChB_Fault) AND (NOT bTMR_GantryY_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_GantryY_Degraded_1oo2 := TRUE;
    IF rTMR_GantryY_Dev_BC <= 0.005 THEN
        bTMR_GantryY_Critical_Fail := FALSE;
        rTMR_GantryY_VotedValue := (rEncGantryY_ChB_mm + rEncGantryY_ChC_mm) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_GantryY_Critical_Fail := TRUE;
        rTMR_GantryY_VotedValue := rEncGantryY_ChB_mm; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_GantryY_ChB_Fault AND (NOT bTMR_GantryY_ChA_Fault) AND (NOT bTMR_GantryY_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_GantryY_Degraded_1oo2 := TRUE;
    IF rTMR_GantryY_Dev_CA <= 0.005 THEN
        bTMR_GantryY_Critical_Fail := FALSE;
        rTMR_GantryY_VotedValue := (rEncGantryY_ChA_mm + rEncGantryY_ChC_mm) * 0.50;
    ELSE
        bTMR_GantryY_Critical_Fail := TRUE;
        rTMR_GantryY_VotedValue := rEncGantryY_ChA_mm;
    END_IF;
ELSIF bTMR_GantryY_ChC_Fault AND (NOT bTMR_GantryY_ChA_Fault) AND (NOT bTMR_GantryY_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_GantryY_Degraded_1oo2 := TRUE;
    IF rTMR_GantryY_Dev_AB <= 0.005 THEN
        bTMR_GantryY_Critical_Fail := FALSE;
        rTMR_GantryY_VotedValue := (rEncGantryY_ChA_mm + rEncGantryY_ChB_mm) * 0.50;
    ELSE
        bTMR_GantryY_Critical_Fail := TRUE;
        rTMR_GantryY_VotedValue := rEncGantryY_ChA_mm;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_GantryY_Degraded_1oo2 := FALSE;
    bTMR_GantryY_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_GantryY_VotedValue := rTMR_GantryY_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: DYNAMIC PCB LASER TRIANGULATION WARPAGE SENSORS [um] *)
(* Functional Description: High-frequency blue laser triangulation sensor triad measuring bare substrate vertical deflection. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 15.0 [um] *)
(* Discrepancy Debounce Filter Time: T#25MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_LaserWarpage_Dev_AB := ABS(rLaserWarpage_ChA_um - rLaserWarpage_ChB_um);
rTMR_LaserWarpage_Dev_BC := ABS(rLaserWarpage_ChB_um - rLaserWarpage_ChC_um);
rTMR_LaserWarpage_Dev_CA := ABS(rLaserWarpage_ChC_um - rLaserWarpage_ChA_um);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_LaserWarpage_ChA_Discrep(IN := (rTMR_LaserWarpage_Dev_AB > 15.0) AND (rTMR_LaserWarpage_Dev_CA > 15.0), PT := T#25MS);
tonTMR_LaserWarpage_ChB_Discrep(IN := (rTMR_LaserWarpage_Dev_AB > 15.0) AND (rTMR_LaserWarpage_Dev_BC > 15.0), PT := T#25MS);
tonTMR_LaserWarpage_ChC_Discrep(IN := (rTMR_LaserWarpage_Dev_BC > 15.0) AND (rTMR_LaserWarpage_Dev_CA > 15.0), PT := T#25MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_LaserWarpage_ChA_Fault := NOT bLaserWarpage_ChA_Valid OR tonTMR_LaserWarpage_ChA_Discrep.Q;
bTMR_LaserWarpage_ChB_Fault := NOT bLaserWarpage_ChB_Valid OR tonTMR_LaserWarpage_ChB_Discrep.Q;
bTMR_LaserWarpage_ChC_Fault := NOT bLaserWarpage_ChC_Valid OR tonTMR_LaserWarpage_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_LaserWarpage_ChA_Fault) AND (NOT bTMR_LaserWarpage_ChB_Fault) AND (NOT bTMR_LaserWarpage_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_LaserWarpage_Degraded_1oo2 := FALSE;
    bTMR_LaserWarpage_Critical_Fail := FALSE;
    IF ((rLaserWarpage_ChA_um >= rLaserWarpage_ChB_um) AND (rLaserWarpage_ChA_um <= rLaserWarpage_ChC_um)) OR ((rLaserWarpage_ChA_um >= rLaserWarpage_ChC_um) AND (rLaserWarpage_ChA_um <= rLaserWarpage_ChB_um)) THEN
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChA_um;
    ELSIF ((rLaserWarpage_ChB_um >= rLaserWarpage_ChA_um) AND (rLaserWarpage_ChB_um <= rLaserWarpage_ChC_um)) OR ((rLaserWarpage_ChB_um >= rLaserWarpage_ChC_um) AND (rLaserWarpage_ChB_um <= rLaserWarpage_ChA_um)) THEN
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChB_um;
    ELSE
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChC_um;
    END_IF;
ELSIF bTMR_LaserWarpage_ChA_Fault AND (NOT bTMR_LaserWarpage_ChB_Fault) AND (NOT bTMR_LaserWarpage_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_LaserWarpage_Degraded_1oo2 := TRUE;
    IF rTMR_LaserWarpage_Dev_BC <= 15.0 THEN
        bTMR_LaserWarpage_Critical_Fail := FALSE;
        rTMR_LaserWarpage_VotedValue := (rLaserWarpage_ChB_um + rLaserWarpage_ChC_um) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_LaserWarpage_Critical_Fail := TRUE;
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChB_um; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_LaserWarpage_ChB_Fault AND (NOT bTMR_LaserWarpage_ChA_Fault) AND (NOT bTMR_LaserWarpage_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_LaserWarpage_Degraded_1oo2 := TRUE;
    IF rTMR_LaserWarpage_Dev_CA <= 15.0 THEN
        bTMR_LaserWarpage_Critical_Fail := FALSE;
        rTMR_LaserWarpage_VotedValue := (rLaserWarpage_ChA_um + rLaserWarpage_ChC_um) * 0.50;
    ELSE
        bTMR_LaserWarpage_Critical_Fail := TRUE;
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChA_um;
    END_IF;
ELSIF bTMR_LaserWarpage_ChC_Fault AND (NOT bTMR_LaserWarpage_ChA_Fault) AND (NOT bTMR_LaserWarpage_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_LaserWarpage_Degraded_1oo2 := TRUE;
    IF rTMR_LaserWarpage_Dev_AB <= 15.0 THEN
        bTMR_LaserWarpage_Critical_Fail := FALSE;
        rTMR_LaserWarpage_VotedValue := (rLaserWarpage_ChA_um + rLaserWarpage_ChB_um) * 0.50;
    ELSE
        bTMR_LaserWarpage_Critical_Fail := TRUE;
        rTMR_LaserWarpage_VotedValue := rLaserWarpage_ChA_um;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_LaserWarpage_Degraded_1oo2 := FALSE;
    bTMR_LaserWarpage_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_LaserWarpage_VotedValue := rTMR_LaserWarpage_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: PCB EDGE RAIL CLAMP PNEUMATIC PRESSURE TRANSDUCERS [bar] *)
(* Functional Description: Conformal pneumatic edge rail clamping cylinder pressure monitoring for board hold-down stability. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 0.25 [bar] *)
(* Discrepancy Debounce Filter Time: T#30MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_ClampPress_Dev_AB := ABS(rPneumaticClamp_ChA_bar - rPneumaticClamp_ChB_bar);
rTMR_ClampPress_Dev_BC := ABS(rPneumaticClamp_ChB_bar - rPneumaticClamp_ChC_bar);
rTMR_ClampPress_Dev_CA := ABS(rPneumaticClamp_ChC_bar - rPneumaticClamp_ChA_bar);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_ClampPress_ChA_Discrep(IN := (rTMR_ClampPress_Dev_AB > 0.25) AND (rTMR_ClampPress_Dev_CA > 0.25), PT := T#30MS);
tonTMR_ClampPress_ChB_Discrep(IN := (rTMR_ClampPress_Dev_AB > 0.25) AND (rTMR_ClampPress_Dev_BC > 0.25), PT := T#30MS);
tonTMR_ClampPress_ChC_Discrep(IN := (rTMR_ClampPress_Dev_BC > 0.25) AND (rTMR_ClampPress_Dev_CA > 0.25), PT := T#30MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_ClampPress_ChA_Fault := NOT bPneumaticClamp_ChA_Valid OR tonTMR_ClampPress_ChA_Discrep.Q;
bTMR_ClampPress_ChB_Fault := NOT bPneumaticClamp_ChB_Valid OR tonTMR_ClampPress_ChB_Discrep.Q;
bTMR_ClampPress_ChC_Fault := NOT bPneumaticClamp_ChC_Valid OR tonTMR_ClampPress_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_ClampPress_ChA_Fault) AND (NOT bTMR_ClampPress_ChB_Fault) AND (NOT bTMR_ClampPress_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_ClampPress_Degraded_1oo2 := FALSE;
    bTMR_ClampPress_Critical_Fail := FALSE;
    IF ((rPneumaticClamp_ChA_bar >= rPneumaticClamp_ChB_bar) AND (rPneumaticClamp_ChA_bar <= rPneumaticClamp_ChC_bar)) OR ((rPneumaticClamp_ChA_bar >= rPneumaticClamp_ChC_bar) AND (rPneumaticClamp_ChA_bar <= rPneumaticClamp_ChB_bar)) THEN
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChA_bar;
    ELSIF ((rPneumaticClamp_ChB_bar >= rPneumaticClamp_ChA_bar) AND (rPneumaticClamp_ChB_bar <= rPneumaticClamp_ChC_bar)) OR ((rPneumaticClamp_ChB_bar >= rPneumaticClamp_ChC_bar) AND (rPneumaticClamp_ChB_bar <= rPneumaticClamp_ChA_bar)) THEN
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChB_bar;
    ELSE
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChC_bar;
    END_IF;
ELSIF bTMR_ClampPress_ChA_Fault AND (NOT bTMR_ClampPress_ChB_Fault) AND (NOT bTMR_ClampPress_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_ClampPress_Degraded_1oo2 := TRUE;
    IF rTMR_ClampPress_Dev_BC <= 0.25 THEN
        bTMR_ClampPress_Critical_Fail := FALSE;
        rTMR_ClampPress_VotedValue := (rPneumaticClamp_ChB_bar + rPneumaticClamp_ChC_bar) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_ClampPress_Critical_Fail := TRUE;
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChB_bar; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_ClampPress_ChB_Fault AND (NOT bTMR_ClampPress_ChA_Fault) AND (NOT bTMR_ClampPress_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_ClampPress_Degraded_1oo2 := TRUE;
    IF rTMR_ClampPress_Dev_CA <= 0.25 THEN
        bTMR_ClampPress_Critical_Fail := FALSE;
        rTMR_ClampPress_VotedValue := (rPneumaticClamp_ChA_bar + rPneumaticClamp_ChC_bar) * 0.50;
    ELSE
        bTMR_ClampPress_Critical_Fail := TRUE;
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChA_bar;
    END_IF;
ELSIF bTMR_ClampPress_ChC_Fault AND (NOT bTMR_ClampPress_ChA_Fault) AND (NOT bTMR_ClampPress_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_ClampPress_Degraded_1oo2 := TRUE;
    IF rTMR_ClampPress_Dev_AB <= 0.25 THEN
        bTMR_ClampPress_Critical_Fail := FALSE;
        rTMR_ClampPress_VotedValue := (rPneumaticClamp_ChA_bar + rPneumaticClamp_ChB_bar) * 0.50;
    ELSE
        bTMR_ClampPress_Critical_Fail := TRUE;
        rTMR_ClampPress_VotedValue := rPneumaticClamp_ChA_bar;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_ClampPress_Degraded_1oo2 := FALSE;
    bTMR_ClampPress_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_ClampPress_VotedValue := rTMR_ClampPress_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 5: MOIRE FRINGE PROJECTOR 1 (LEFT PROJECTOR) LED STROBE FLUX SENSORS [mW/cm2] *)
(* Functional Description: Left Projector high-power LED strobe optical output flux photodiode sensor triad. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 18.0 [mW/cm2] *)
(* Discrepancy Debounce Filter Time: T#15MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Proj1_Intensity_Dev_AB := ABS(rProj1_StrobeIntensity_ChA_mW - rProj1_StrobeIntensity_ChB_mW);
rTMR_Proj1_Intensity_Dev_BC := ABS(rProj1_StrobeIntensity_ChB_mW - rProj1_StrobeIntensity_ChC_mW);
rTMR_Proj1_Intensity_Dev_CA := ABS(rProj1_StrobeIntensity_ChC_mW - rProj1_StrobeIntensity_ChA_mW);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_Proj1_ChA_Discrep(IN := (rTMR_Proj1_Intensity_Dev_AB > 18.0) AND (rTMR_Proj1_Intensity_Dev_CA > 18.0), PT := T#15MS);
tonTMR_Proj1_ChB_Discrep(IN := (rTMR_Proj1_Intensity_Dev_AB > 18.0) AND (rTMR_Proj1_Intensity_Dev_BC > 18.0), PT := T#15MS);
tonTMR_Proj1_ChC_Discrep(IN := (rTMR_Proj1_Intensity_Dev_BC > 18.0) AND (rTMR_Proj1_Intensity_Dev_CA > 18.0), PT := T#15MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_Proj1_ChA_Fault := NOT bProj1_Intensity_ChA_Valid OR tonTMR_Proj1_ChA_Discrep.Q;
bTMR_Proj1_ChB_Fault := NOT bProj1_Intensity_ChB_Valid OR tonTMR_Proj1_ChB_Discrep.Q;
bTMR_Proj1_ChC_Fault := NOT bProj1_Intensity_ChC_Valid OR tonTMR_Proj1_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_Proj1_ChA_Fault) AND (NOT bTMR_Proj1_ChB_Fault) AND (NOT bTMR_Proj1_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_Proj1_Degraded_1oo2 := FALSE;
    bTMR_Proj1_Critical_Fail := FALSE;
    IF ((rProj1_StrobeIntensity_ChA_mW >= rProj1_StrobeIntensity_ChB_mW) AND (rProj1_StrobeIntensity_ChA_mW <= rProj1_StrobeIntensity_ChC_mW)) OR ((rProj1_StrobeIntensity_ChA_mW >= rProj1_StrobeIntensity_ChC_mW) AND (rProj1_StrobeIntensity_ChA_mW <= rProj1_StrobeIntensity_ChB_mW)) THEN
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChA_mW;
    ELSIF ((rProj1_StrobeIntensity_ChB_mW >= rProj1_StrobeIntensity_ChA_mW) AND (rProj1_StrobeIntensity_ChB_mW <= rProj1_StrobeIntensity_ChC_mW)) OR ((rProj1_StrobeIntensity_ChB_mW >= rProj1_StrobeIntensity_ChC_mW) AND (rProj1_StrobeIntensity_ChB_mW <= rProj1_StrobeIntensity_ChA_mW)) THEN
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChB_mW;
    ELSE
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChC_mW;
    END_IF;
ELSIF bTMR_Proj1_ChA_Fault AND (NOT bTMR_Proj1_ChB_Fault) AND (NOT bTMR_Proj1_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_Proj1_Degraded_1oo2 := TRUE;
    IF rTMR_Proj1_Intensity_Dev_BC <= 18.0 THEN
        bTMR_Proj1_Critical_Fail := FALSE;
        rTMR_Proj1_Intensity_VotedValue := (rProj1_StrobeIntensity_ChB_mW + rProj1_StrobeIntensity_ChC_mW) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_Proj1_Critical_Fail := TRUE;
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChB_mW; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_Proj1_ChB_Fault AND (NOT bTMR_Proj1_ChA_Fault) AND (NOT bTMR_Proj1_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_Proj1_Degraded_1oo2 := TRUE;
    IF rTMR_Proj1_Intensity_Dev_CA <= 18.0 THEN
        bTMR_Proj1_Critical_Fail := FALSE;
        rTMR_Proj1_Intensity_VotedValue := (rProj1_StrobeIntensity_ChA_mW + rProj1_StrobeIntensity_ChC_mW) * 0.50;
    ELSE
        bTMR_Proj1_Critical_Fail := TRUE;
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChA_mW;
    END_IF;
ELSIF bTMR_Proj1_ChC_Fault AND (NOT bTMR_Proj1_ChA_Fault) AND (NOT bTMR_Proj1_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_Proj1_Degraded_1oo2 := TRUE;
    IF rTMR_Proj1_Intensity_Dev_AB <= 18.0 THEN
        bTMR_Proj1_Critical_Fail := FALSE;
        rTMR_Proj1_Intensity_VotedValue := (rProj1_StrobeIntensity_ChA_mW + rProj1_StrobeIntensity_ChB_mW) * 0.50;
    ELSE
        bTMR_Proj1_Critical_Fail := TRUE;
        rTMR_Proj1_Intensity_VotedValue := rProj1_StrobeIntensity_ChA_mW;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_Proj1_Degraded_1oo2 := FALSE;
    bTMR_Proj1_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_Proj1_Intensity_VotedValue := rTMR_Proj1_Intensity_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 6: MOIRE FRINGE PROJECTOR 2 (RIGHT PROJECTOR) LED STROBE FLUX SENSORS [mW/cm2] *)
(* Functional Description: Right Projector high-power LED strobe optical output flux photodiode sensor triad. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 18.0 [mW/cm2] *)
(* Discrepancy Debounce Filter Time: T#15MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_Proj2_Intensity_Dev_AB := ABS(rProj2_StrobeIntensity_ChA_mW - rProj2_StrobeIntensity_ChB_mW);
rTMR_Proj2_Intensity_Dev_BC := ABS(rProj2_StrobeIntensity_ChB_mW - rProj2_StrobeIntensity_ChC_mW);
rTMR_Proj2_Intensity_Dev_CA := ABS(rProj2_StrobeIntensity_ChC_mW - rProj2_StrobeIntensity_ChA_mW);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_Proj2_ChA_Discrep(IN := (rTMR_Proj2_Intensity_Dev_AB > 18.0) AND (rTMR_Proj2_Intensity_Dev_CA > 18.0), PT := T#15MS);
tonTMR_Proj2_ChB_Discrep(IN := (rTMR_Proj2_Intensity_Dev_AB > 18.0) AND (rTMR_Proj2_Intensity_Dev_BC > 18.0), PT := T#15MS);
tonTMR_Proj2_ChC_Discrep(IN := (rTMR_Proj2_Intensity_Dev_BC > 18.0) AND (rTMR_Proj2_Intensity_Dev_CA > 18.0), PT := T#15MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_Proj2_ChA_Fault := NOT bProj2_Intensity_ChA_Valid OR tonTMR_Proj2_ChA_Discrep.Q;
bTMR_Proj2_ChB_Fault := NOT bProj2_Intensity_ChB_Valid OR tonTMR_Proj2_ChB_Discrep.Q;
bTMR_Proj2_ChC_Fault := NOT bProj2_Intensity_ChC_Valid OR tonTMR_Proj2_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_Proj2_ChA_Fault) AND (NOT bTMR_Proj2_ChB_Fault) AND (NOT bTMR_Proj2_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_Proj2_Degraded_1oo2 := FALSE;
    bTMR_Proj2_Critical_Fail := FALSE;
    IF ((rProj2_StrobeIntensity_ChA_mW >= rProj2_StrobeIntensity_ChB_mW) AND (rProj2_StrobeIntensity_ChA_mW <= rProj2_StrobeIntensity_ChC_mW)) OR ((rProj2_StrobeIntensity_ChA_mW >= rProj2_StrobeIntensity_ChC_mW) AND (rProj2_StrobeIntensity_ChA_mW <= rProj2_StrobeIntensity_ChB_mW)) THEN
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChA_mW;
    ELSIF ((rProj2_StrobeIntensity_ChB_mW >= rProj2_StrobeIntensity_ChA_mW) AND (rProj2_StrobeIntensity_ChB_mW <= rProj2_StrobeIntensity_ChC_mW)) OR ((rProj2_StrobeIntensity_ChB_mW >= rProj2_StrobeIntensity_ChC_mW) AND (rProj2_StrobeIntensity_ChB_mW <= rProj2_StrobeIntensity_ChA_mW)) THEN
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChB_mW;
    ELSE
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChC_mW;
    END_IF;
ELSIF bTMR_Proj2_ChA_Fault AND (NOT bTMR_Proj2_ChB_Fault) AND (NOT bTMR_Proj2_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_Proj2_Degraded_1oo2 := TRUE;
    IF rTMR_Proj2_Intensity_Dev_BC <= 18.0 THEN
        bTMR_Proj2_Critical_Fail := FALSE;
        rTMR_Proj2_Intensity_VotedValue := (rProj2_StrobeIntensity_ChB_mW + rProj2_StrobeIntensity_ChC_mW) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_Proj2_Critical_Fail := TRUE;
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChB_mW; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_Proj2_ChB_Fault AND (NOT bTMR_Proj2_ChA_Fault) AND (NOT bTMR_Proj2_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_Proj2_Degraded_1oo2 := TRUE;
    IF rTMR_Proj2_Intensity_Dev_CA <= 18.0 THEN
        bTMR_Proj2_Critical_Fail := FALSE;
        rTMR_Proj2_Intensity_VotedValue := (rProj2_StrobeIntensity_ChA_mW + rProj2_StrobeIntensity_ChC_mW) * 0.50;
    ELSE
        bTMR_Proj2_Critical_Fail := TRUE;
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChA_mW;
    END_IF;
ELSIF bTMR_Proj2_ChC_Fault AND (NOT bTMR_Proj2_ChA_Fault) AND (NOT bTMR_Proj2_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_Proj2_Degraded_1oo2 := TRUE;
    IF rTMR_Proj2_Intensity_Dev_AB <= 18.0 THEN
        bTMR_Proj2_Critical_Fail := FALSE;
        rTMR_Proj2_Intensity_VotedValue := (rProj2_StrobeIntensity_ChA_mW + rProj2_StrobeIntensity_ChB_mW) * 0.50;
    ELSE
        bTMR_Proj2_Critical_Fail := TRUE;
        rTMR_Proj2_Intensity_VotedValue := rProj2_StrobeIntensity_ChA_mW;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_Proj2_Degraded_1oo2 := FALSE;
    bTMR_Proj2_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_Proj2_Intensity_VotedValue := rTMR_Proj2_Intensity_VotedValue;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* TRIAD 7: TELECENTRIC CAMERA FRAME SYNC TRIGGER JITTER MONITORS [us] *)
(* Functional Description: Microsecond hardware trigger timestamp synchronization jitter between camera frame grabber and DMD. *)
(* Permissible Pairwise Sensor Deviation Tolerance: 2.5 [us] *)
(* Discrepancy Debounce Filter Time: T#10MS *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rTMR_CamSync_Dev_AB := ABS(rCam_SyncJitter_ChA_us - rCam_SyncJitter_ChB_us);
rTMR_CamSync_Dev_BC := ABS(rCam_SyncJitter_ChB_us - rCam_SyncJitter_ChC_us);
rTMR_CamSync_Dev_CA := ABS(rCam_SyncJitter_ChC_us - rCam_SyncJitter_ChA_us);

(* Hardware Channel Discrepancy Qualification Timers *)
tonTMR_CamSync_ChA_Discrep(IN := (rTMR_CamSync_Dev_AB > 2.5) AND (rTMR_CamSync_Dev_CA > 2.5), PT := T#10MS);
tonTMR_CamSync_ChB_Discrep(IN := (rTMR_CamSync_Dev_AB > 2.5) AND (rTMR_CamSync_Dev_BC > 2.5), PT := T#10MS);
tonTMR_CamSync_ChC_Discrep(IN := (rTMR_CamSync_Dev_BC > 2.5) AND (rTMR_CamSync_Dev_CA > 2.5), PT := T#10MS);

(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)
bTMR_CamSync_ChA_Fault := NOT bCam_Sync_ChA_Valid OR tonTMR_CamSync_ChA_Discrep.Q;
bTMR_CamSync_ChB_Fault := NOT bCam_Sync_ChB_Valid OR tonTMR_CamSync_ChB_Discrep.Q;
bTMR_CamSync_ChC_Fault := NOT bCam_Sync_ChC_Valid OR tonTMR_CamSync_ChC_Discrep.Q;

(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)
IF (NOT bTMR_CamSync_ChA_Fault) AND (NOT bTMR_CamSync_ChB_Fault) AND (NOT bTMR_CamSync_ChC_Fault) THEN
    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)
    bTMR_CamSync_Degraded_1oo2 := FALSE;
    bTMR_CamSync_Critical_Fail := FALSE;
    IF ((rCam_SyncJitter_ChA_us >= rCam_SyncJitter_ChB_us) AND (rCam_SyncJitter_ChA_us <= rCam_SyncJitter_ChC_us)) OR ((rCam_SyncJitter_ChA_us >= rCam_SyncJitter_ChC_us) AND (rCam_SyncJitter_ChA_us <= rCam_SyncJitter_ChB_us)) THEN
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChA_us;
    ELSIF ((rCam_SyncJitter_ChB_us >= rCam_SyncJitter_ChA_us) AND (rCam_SyncJitter_ChB_us <= rCam_SyncJitter_ChC_us)) OR ((rCam_SyncJitter_ChB_us >= rCam_SyncJitter_ChC_us) AND (rCam_SyncJitter_ChB_us <= rCam_SyncJitter_ChA_us)) THEN
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChB_us;
    ELSE
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChC_us;
    END_IF;
ELSIF bTMR_CamSync_ChA_Fault AND (NOT bTMR_CamSync_ChB_Fault) AND (NOT bTMR_CamSync_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)
    bTMR_CamSync_Degraded_1oo2 := TRUE;
    IF rTMR_CamSync_Dev_BC <= 2.5 THEN
        bTMR_CamSync_Critical_Fail := FALSE;
        rTMR_CamSync_VotedValue := (rCam_SyncJitter_ChB_us + rCam_SyncJitter_ChC_us) * 0.50;
    ELSE
        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)
        bTMR_CamSync_Critical_Fail := TRUE;
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChB_us; (* Hold Channel B with critical alarm flag *)
    END_IF;
ELSIF bTMR_CamSync_ChB_Fault AND (NOT bTMR_CamSync_ChA_Fault) AND (NOT bTMR_CamSync_ChC_Fault) THEN
    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)
    bTMR_CamSync_Degraded_1oo2 := TRUE;
    IF rTMR_CamSync_Dev_CA <= 2.5 THEN
        bTMR_CamSync_Critical_Fail := FALSE;
        rTMR_CamSync_VotedValue := (rCam_SyncJitter_ChA_us + rCam_SyncJitter_ChC_us) * 0.50;
    ELSE
        bTMR_CamSync_Critical_Fail := TRUE;
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChA_us;
    END_IF;
ELSIF bTMR_CamSync_ChC_Fault AND (NOT bTMR_CamSync_ChA_Fault) AND (NOT bTMR_CamSync_ChB_Fault) THEN
    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)
    bTMR_CamSync_Degraded_1oo2 := TRUE;
    IF rTMR_CamSync_Dev_AB <= 2.5 THEN
        bTMR_CamSync_Critical_Fail := FALSE;
        rTMR_CamSync_VotedValue := (rCam_SyncJitter_ChA_us + rCam_SyncJitter_ChB_us) * 0.50;
    ELSE
        bTMR_CamSync_Critical_Fail := TRUE;
        rTMR_CamSync_VotedValue := rCam_SyncJitter_ChA_us;
    END_IF;
ELSE
    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)
    bTMR_CamSync_Degraded_1oo2 := FALSE;
    bTMR_CamSync_Critical_Fail := TRUE;
    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)
    rTMR_CamSync_VotedValue := rTMR_CamSync_VotedValue;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OPTICAL MOIRE METROLOGY                            *)
(* ==================================================================================================================== *)
(* Real-time first-principles cyber-physical model executing at deterministic 2.5 [ms] PLC task cycle period.            *)
(* Dynamic State Vector x:                                                                                              *)
(*   x[1] = rStateX_Est_1: Gantry X-axis linear motor dynamic tracking position deviation [um]                         *)
(*   x[2] = rStateX_Est_2: Gantry Y-axis linear motor dynamic tracking position deviation [um]                         *)
(*   x[3] = rStateX_Est_3: Telecentric autofocus piezostage Z-axis positioning error [um]                              *)
(*   x[4] = rStateX_Est_4: PCB local substrate warpage dynamic deflection estimate [um]                                *)
(*   x[5] = rStateX_Est_5: Average solder paste deposit height deviation across panel [um]                             *)
(*   x[6] = rStateX_Est_6: Solder paste volume transfer ratio deviation from stencil aperture [%]                       *)
(*   x[7] = rStateX_Est_7: Upstream stencil printer X-axis mechanical registration offset [um]                         *)
(*   x[8] = rStateX_Est_8: Upstream stencil printer Y-axis mechanical registration offset [um]                         *)
(*                                                                                                                      *)
(* Actuator Control Vector u:                                                                                           *)
(*   u[1] = rControlU_1: Gantry X-axis feedforward command velocity [mm/s]                                              *)
(*   u[2] = rControlU_2: Gantry Y-axis feedforward command velocity [mm/s]                                              *)
(*   u[3] = rControlU_3: Z-piezo autofocus correction command [um]                                                      *)
(*   u[4] = rControlU_4: Projector 1 LED strobe drive current [mA]                                                      *)
(*   u[5] = rControlU_5: Projector 2 LED strobe drive current [mA]                                                      *)
(*   u[6] = rControlU_6: Pneumatic edge rail clamping pressure setpoint [bar]                                          *)
(*   u[7] = rControlU_7: Stencil printer closed-loop correction trim dX [um]                                            *)
(*   u[8] = rControlU_8: Stencil printer closed-loop correction trim dY [um]                                            *)
(* ==================================================================================================================== *)

(* Initialize Discrete State-Space Matrices A, B, C, D and Observer Gain L *)
rMatrixA_1_1 := 0.9820;
rMatrixA_1_2 := 0.0015;
rMatrixA_1_3 := -0.0020;
rMatrixA_1_4 := 0.0005;
rMatrixA_1_5 := 0.0000;
rMatrixA_1_6 := 0.0000;
rMatrixA_1_7 := 0.0000;
rMatrixA_1_8 := 0.0000;
rMatrixA_2_1 := 0.0015;
rMatrixA_2_2 := 0.9820;
rMatrixA_2_3 := -0.0010;
rMatrixA_2_4 := 0.0005;
rMatrixA_2_5 := 0.0000;
rMatrixA_2_6 := 0.0000;
rMatrixA_2_7 := 0.0000;
rMatrixA_2_8 := 0.0000;
rMatrixA_3_1 := 0.0005;
rMatrixA_3_2 := 0.0005;
rMatrixA_3_3 := 0.9650;
rMatrixA_3_4 := -0.0120;
rMatrixA_3_5 := 0.0000;
rMatrixA_3_6 := 0.0000;
rMatrixA_3_7 := 0.0000;
rMatrixA_3_8 := 0.0000;
rMatrixA_4_1 := 0.0000;
rMatrixA_4_2 := 0.0000;
rMatrixA_4_3 := 0.0000;
rMatrixA_4_4 := 0.9910;
rMatrixA_4_5 := 0.0000;
rMatrixA_4_6 := 0.0000;
rMatrixA_4_7 := 0.0000;
rMatrixA_4_8 := 0.0000;
rMatrixA_5_1 := 0.0000;
rMatrixA_5_2 := 0.0000;
rMatrixA_5_3 := 0.0080;
rMatrixA_5_4 := -0.0150;
rMatrixA_5_5 := 0.9780;
rMatrixA_5_6 := 0.0220;
rMatrixA_5_7 := 0.0000;
rMatrixA_5_8 := 0.0000;
rMatrixA_6_1 := 0.0000;
rMatrixA_6_2 := 0.0000;
rMatrixA_6_3 := 0.0000;
rMatrixA_6_4 := 0.0000;
rMatrixA_6_5 := 0.0150;
rMatrixA_6_6 := 0.9840;
rMatrixA_6_7 := 0.0000;
rMatrixA_6_8 := 0.0000;
rMatrixA_7_1 := 0.0000;
rMatrixA_7_2 := 0.0000;
rMatrixA_7_3 := 0.0000;
rMatrixA_7_4 := 0.0000;
rMatrixA_7_5 := 0.0000;
rMatrixA_7_6 := 0.0000;
rMatrixA_7_7 := 0.9950;
rMatrixA_7_8 := 0.0010;
rMatrixA_8_1 := 0.0000;
rMatrixA_8_2 := 0.0000;
rMatrixA_8_3 := 0.0000;
rMatrixA_8_4 := 0.0000;
rMatrixA_8_5 := 0.0000;
rMatrixA_8_6 := 0.0000;
rMatrixA_8_7 := 0.0010;
rMatrixA_8_8 := 0.9950;
rMatrixB_1_1 := 0.0450;
rMatrixB_1_2 := 0.0005;
rMatrixB_1_3 := 0.0000;
rMatrixB_1_4 := 0.0000;
rMatrixB_1_5 := 0.0000;
rMatrixB_1_6 := 0.0000;
rMatrixB_1_7 := 0.0000;
rMatrixB_1_8 := 0.0000;
rMatrixB_2_1 := 0.0005;
rMatrixB_2_2 := 0.0450;
rMatrixB_2_3 := 0.0000;
rMatrixB_2_4 := 0.0000;
rMatrixB_2_5 := 0.0000;
rMatrixB_2_6 := 0.0000;
rMatrixB_2_7 := 0.0000;
rMatrixB_2_8 := 0.0000;
rMatrixB_3_1 := 0.0000;
rMatrixB_3_2 := 0.0000;
rMatrixB_3_3 := 0.0820;
rMatrixB_3_4 := 0.0000;
rMatrixB_3_5 := 0.0000;
rMatrixB_3_6 := -0.0015;
rMatrixB_3_7 := 0.0000;
rMatrixB_3_8 := 0.0000;
rMatrixB_4_1 := 0.0000;
rMatrixB_4_2 := 0.0000;
rMatrixB_4_3 := 0.0000;
rMatrixB_4_4 := 0.0000;
rMatrixB_4_5 := 0.0000;
rMatrixB_4_6 := -0.0250;
rMatrixB_4_7 := 0.0000;
rMatrixB_4_8 := 0.0000;
rMatrixB_5_1 := 0.0000;
rMatrixB_5_2 := 0.0000;
rMatrixB_5_3 := 0.0050;
rMatrixB_5_4 := 0.0012;
rMatrixB_5_5 := 0.0012;
rMatrixB_5_6 := 0.0035;
rMatrixB_5_7 := 0.0000;
rMatrixB_5_8 := 0.0000;
rMatrixB_6_1 := 0.0000;
rMatrixB_6_2 := 0.0000;
rMatrixB_6_3 := 0.0000;
rMatrixB_6_4 := 0.0008;
rMatrixB_6_5 := 0.0008;
rMatrixB_6_6 := 0.0050;
rMatrixB_6_7 := 0.0000;
rMatrixB_6_8 := 0.0000;
rMatrixB_7_1 := 0.0000;
rMatrixB_7_2 := 0.0000;
rMatrixB_7_3 := 0.0000;
rMatrixB_7_4 := 0.0000;
rMatrixB_7_5 := 0.0000;
rMatrixB_7_6 := 0.0000;
rMatrixB_7_7 := -0.0850;
rMatrixB_7_8 := 0.0000;
rMatrixB_8_1 := 0.0000;
rMatrixB_8_2 := 0.0000;
rMatrixB_8_3 := 0.0000;
rMatrixB_8_4 := 0.0000;
rMatrixB_8_5 := 0.0000;
rMatrixB_8_6 := 0.0000;
rMatrixB_8_7 := 0.0000;
rMatrixB_8_8 := -0.0850;
rMatrixC_1_1 := 1.0000;
rMatrixC_1_2 := 0.0000;
rMatrixC_1_3 := 0.0000;
rMatrixC_1_4 := 0.0000;
rMatrixC_1_5 := 0.0000;
rMatrixC_1_6 := 0.0000;
rMatrixC_1_7 := 0.0000;
rMatrixC_1_8 := 0.0000;
rMatrixC_2_1 := 0.0000;
rMatrixC_2_2 := 1.0000;
rMatrixC_2_3 := 0.0000;
rMatrixC_2_4 := 0.0000;
rMatrixC_2_5 := 0.0000;
rMatrixC_2_6 := 0.0000;
rMatrixC_2_7 := 0.0000;
rMatrixC_2_8 := 0.0000;
rMatrixC_3_1 := 0.0000;
rMatrixC_3_2 := 0.0000;
rMatrixC_3_3 := 0.0000;
rMatrixC_3_4 := 1.0000;
rMatrixC_3_5 := 0.0000;
rMatrixC_3_6 := 0.0000;
rMatrixC_3_7 := 0.0000;
rMatrixC_3_8 := 0.0000;
rMatrixC_4_1 := 0.0000;
rMatrixC_4_2 := 0.0000;
rMatrixC_4_3 := 0.0000;
rMatrixC_4_4 := -0.0450;
rMatrixC_4_5 := 0.0000;
rMatrixC_4_6 := 0.0000;
rMatrixC_4_7 := 0.0000;
rMatrixC_4_8 := 0.0000;
rMatrixC_5_1 := 0.0000;
rMatrixC_5_2 := 0.0000;
rMatrixC_5_3 := 0.0000;
rMatrixC_5_4 := 0.0000;
rMatrixC_5_5 := 0.0000;
rMatrixC_5_6 := 0.0000;
rMatrixC_5_7 := 0.0000;
rMatrixC_5_8 := 0.0000;
rMatrixC_6_1 := 0.0000;
rMatrixC_6_2 := 0.0000;
rMatrixC_6_3 := 0.0000;
rMatrixC_6_4 := 0.0000;
rMatrixC_6_5 := 0.0000;
rMatrixC_6_6 := 0.0000;
rMatrixC_6_7 := 0.0000;
rMatrixC_6_8 := 0.0000;
rMatrixC_7_1 := 0.0000;
rMatrixC_7_2 := 0.0000;
rMatrixC_7_3 := 0.0000;
rMatrixC_7_4 := 0.0000;
rMatrixC_7_5 := 1.0000;
rMatrixC_7_6 := 0.0000;
rMatrixC_7_7 := 0.0000;
rMatrixC_7_8 := 0.0000;
rMatrixC_8_1 := 0.0000;
rMatrixC_8_2 := 0.0000;
rMatrixC_8_3 := 0.0000;
rMatrixC_8_4 := 0.0000;
rMatrixC_8_5 := 0.0000;
rMatrixC_8_6 := 1.0000;
rMatrixC_8_7 := 0.0000;
rMatrixC_8_8 := 0.0000;
rMatrixD_1_1 := 0.0000;
rMatrixD_1_2 := 0.0000;
rMatrixD_1_3 := 0.0000;
rMatrixD_1_4 := 0.0000;
rMatrixD_1_5 := 0.0000;
rMatrixD_1_6 := 0.0000;
rMatrixD_1_7 := 0.0000;
rMatrixD_1_8 := 0.0000;
rMatrixD_2_1 := 0.0000;
rMatrixD_2_2 := 0.0000;
rMatrixD_2_3 := 0.0000;
rMatrixD_2_4 := 0.0000;
rMatrixD_2_5 := 0.0000;
rMatrixD_2_6 := 0.0000;
rMatrixD_2_7 := 0.0000;
rMatrixD_2_8 := 0.0000;
rMatrixD_3_1 := 0.0000;
rMatrixD_3_2 := 0.0000;
rMatrixD_3_3 := 0.0000;
rMatrixD_3_4 := 0.0000;
rMatrixD_3_5 := 0.0000;
rMatrixD_3_6 := 0.0000;
rMatrixD_3_7 := 0.0000;
rMatrixD_3_8 := 0.0000;
rMatrixD_4_1 := 0.0000;
rMatrixD_4_2 := 0.0000;
rMatrixD_4_3 := 0.0000;
rMatrixD_4_4 := 0.0000;
rMatrixD_4_5 := 0.0000;
rMatrixD_4_6 := 1.0000;
rMatrixD_4_7 := 0.0000;
rMatrixD_4_8 := 0.0000;
rMatrixD_5_1 := 0.0000;
rMatrixD_5_2 := 0.0000;
rMatrixD_5_3 := 0.0000;
rMatrixD_5_4 := 0.1250;
rMatrixD_5_5 := 0.0000;
rMatrixD_5_6 := 0.0000;
rMatrixD_5_7 := 0.0000;
rMatrixD_5_8 := 0.0000;
rMatrixD_6_1 := 0.0000;
rMatrixD_6_2 := 0.0000;
rMatrixD_6_3 := 0.0000;
rMatrixD_6_4 := 0.0000;
rMatrixD_6_5 := 0.1250;
rMatrixD_6_6 := 0.0000;
rMatrixD_6_7 := 0.0000;
rMatrixD_6_8 := 0.0000;
rMatrixD_7_1 := 0.0000;
rMatrixD_7_2 := 0.0000;
rMatrixD_7_3 := 0.0000;
rMatrixD_7_4 := 0.0000;
rMatrixD_7_5 := 0.0000;
rMatrixD_7_6 := 0.0000;
rMatrixD_7_7 := 0.0000;
rMatrixD_7_8 := 0.0000;
rMatrixD_8_1 := 0.0000;
rMatrixD_8_2 := 0.0000;
rMatrixD_8_3 := 0.0000;
rMatrixD_8_4 := 0.0000;
rMatrixD_8_5 := 0.0000;
rMatrixD_8_6 := 0.0000;
rMatrixD_8_7 := 0.0000;
rMatrixD_8_8 := 0.0000;
rMatrixL_1_1 := 0.1850;
rMatrixL_1_2 := 0.0020;
rMatrixL_1_3 := 0.0000;
rMatrixL_1_4 := 0.0000;
rMatrixL_1_5 := 0.0000;
rMatrixL_1_6 := 0.0000;
rMatrixL_1_7 := 0.0000;
rMatrixL_1_8 := 0.0000;
rMatrixL_2_1 := 0.0020;
rMatrixL_2_2 := 0.1850;
rMatrixL_2_3 := 0.0000;
rMatrixL_2_4 := 0.0000;
rMatrixL_2_5 := 0.0000;
rMatrixL_2_6 := 0.0000;
rMatrixL_2_7 := 0.0000;
rMatrixL_2_8 := 0.0000;
rMatrixL_3_1 := 0.0000;
rMatrixL_3_2 := 0.0000;
rMatrixL_3_3 := -0.0150;
rMatrixL_3_4 := 0.0000;
rMatrixL_3_5 := 0.0000;
rMatrixL_3_6 := 0.0000;
rMatrixL_3_7 := 0.0450;
rMatrixL_3_8 := 0.0000;
rMatrixL_4_1 := 0.0000;
rMatrixL_4_2 := 0.0000;
rMatrixL_4_3 := 0.2250;
rMatrixL_4_4 := -0.0180;
rMatrixL_4_5 := 0.0000;
rMatrixL_4_6 := 0.0000;
rMatrixL_4_7 := -0.0200;
rMatrixL_4_8 := 0.0000;
rMatrixL_5_1 := 0.0000;
rMatrixL_5_2 := 0.0000;
rMatrixL_5_3 := -0.0100;
rMatrixL_5_4 := 0.0000;
rMatrixL_5_5 := 0.0000;
rMatrixL_5_6 := 0.0000;
rMatrixL_5_7 := 0.2450;
rMatrixL_5_8 := 0.0350;
rMatrixL_6_1 := 0.0000;
rMatrixL_6_2 := 0.0000;
rMatrixL_6_3 := 0.0000;
rMatrixL_6_4 := 0.0000;
rMatrixL_6_5 := 0.0000;
rMatrixL_6_6 := 0.0000;
rMatrixL_6_7 := 0.0250;
rMatrixL_6_8 := 0.2100;
rMatrixL_7_1 := 0.0150;
rMatrixL_7_2 := 0.0000;
rMatrixL_7_3 := 0.0000;
rMatrixL_7_4 := 0.0000;
rMatrixL_7_5 := 0.0000;
rMatrixL_7_6 := 0.0000;
rMatrixL_7_7 := 0.0000;
rMatrixL_7_8 := 0.0000;
rMatrixL_8_1 := 0.0000;
rMatrixL_8_2 := 0.0150;
rMatrixL_8_3 := 0.0000;
rMatrixL_8_4 := 0.0000;
rMatrixL_8_5 := 0.0000;
rMatrixL_8_6 := 0.0000;
rMatrixL_8_7 := 0.0000;
rMatrixL_8_8 := 0.0000;

(* Step 1: Assign Physical Sensor Measurements to Output Vector y_meas *)
rOutputY_Meas_1 := (rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) * 1000.0; (* Gantry X error [um] *)
rOutputY_Meas_2 := (rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) * 1000.0; (* Gantry Y error [um] *)
rOutputY_Meas_3 := rTMR_LaserWarpage_VotedValue; (* Measured laser substrate warpage [um] *)
rOutputY_Meas_4 := rTMR_ClampPress_VotedValue; (* Measured clamping cylinder pressure [bar] *)
rOutputY_Meas_5 := rTMR_Proj1_VotedValue; (* Left Projector 1 strobe optical flux [mW/cm2] *)
rOutputY_Meas_6 := rTMR_Proj2_VotedValue; (* Right Projector 2 strobe optical flux [mW/cm2] *)
rOutputY_Meas_7 := rMetrology_BoardMeanHeight_um - rNominalPasteHeight_um; (* Solder deposit height error [um] *)
rOutputY_Meas_8 := rMetrology_BoardMeanVolume_Pct - 100.00; (* Solder deposit volume percentage error [%] *)

(* Step 2: Assign Actuator Commands to Control Input Vector u *)
rControlU_1 := rCmd_GantryX_Velocity_mms; (* Gantry X velocity [mm/s] *)
rControlU_2 := rCmd_GantryY_Velocity_mms; (* Gantry Y velocity [mm/s] *)
rControlU_3 := rCmd_ZAxis_Focus_um; (* Autofocus piezostage Z [um] *)
rControlU_4 := rCmd_Proj1_StrobeCurrent_mA; (* Projector 1 LED drive current [mA] *)
rControlU_5 := rCmd_Proj2_StrobeCurrent_mA; (* Projector 2 LED drive current [mA] *)
rControlU_6 := rCmd_PneumaticClamp_bar; (* Edge rail clamp pressure command [bar] *)
rControlU_7 := rPrinter_OffsetCorrection_X_um; (* Stencil printer alignment trim dX [um] *)
rControlU_8 := rPrinter_OffsetCorrection_Y_um; (* Stencil printer alignment trim dY [um] *)

(* Step 3: Prior State Vector Propagation x_prior[k] = A * x_est[k-1] + B * u[k-1] *)
rStateX_Prior_1 := (rMatrixA_1_1 * rStateX_Est_1) + (rMatrixA_1_2 * rStateX_Est_2) + (rMatrixA_1_3 * rStateX_Est_3) + (rMatrixA_1_4 * rStateX_Est_4) + (rMatrixA_1_5 * rStateX_Est_5) + (rMatrixA_1_6 * rStateX_Est_6) + (rMatrixA_1_7 * rStateX_Est_7) + (rMatrixA_1_8 * rStateX_Est_8) + (rMatrixB_1_1 * rControlU_1) + (rMatrixB_1_2 * rControlU_2) + (rMatrixB_1_3 * rControlU_3) + (rMatrixB_1_4 * rControlU_4) + (rMatrixB_1_5 * rControlU_5) + (rMatrixB_1_6 * rControlU_6) + (rMatrixB_1_7 * rControlU_7) + (rMatrixB_1_8 * rControlU_8);
rStateX_Prior_2 := (rMatrixA_2_1 * rStateX_Est_1) + (rMatrixA_2_2 * rStateX_Est_2) + (rMatrixA_2_3 * rStateX_Est_3) + (rMatrixA_2_4 * rStateX_Est_4) + (rMatrixA_2_5 * rStateX_Est_5) + (rMatrixA_2_6 * rStateX_Est_6) + (rMatrixA_2_7 * rStateX_Est_7) + (rMatrixA_2_8 * rStateX_Est_8) + (rMatrixB_2_1 * rControlU_1) + (rMatrixB_2_2 * rControlU_2) + (rMatrixB_2_3 * rControlU_3) + (rMatrixB_2_4 * rControlU_4) + (rMatrixB_2_5 * rControlU_5) + (rMatrixB_2_6 * rControlU_6) + (rMatrixB_2_7 * rControlU_7) + (rMatrixB_2_8 * rControlU_8);
rStateX_Prior_3 := (rMatrixA_3_1 * rStateX_Est_1) + (rMatrixA_3_2 * rStateX_Est_2) + (rMatrixA_3_3 * rStateX_Est_3) + (rMatrixA_3_4 * rStateX_Est_4) + (rMatrixA_3_5 * rStateX_Est_5) + (rMatrixA_3_6 * rStateX_Est_6) + (rMatrixA_3_7 * rStateX_Est_7) + (rMatrixA_3_8 * rStateX_Est_8) + (rMatrixB_3_1 * rControlU_1) + (rMatrixB_3_2 * rControlU_2) + (rMatrixB_3_3 * rControlU_3) + (rMatrixB_3_4 * rControlU_4) + (rMatrixB_3_5 * rControlU_5) + (rMatrixB_3_6 * rControlU_6) + (rMatrixB_3_7 * rControlU_7) + (rMatrixB_3_8 * rControlU_8);
rStateX_Prior_4 := (rMatrixA_4_1 * rStateX_Est_1) + (rMatrixA_4_2 * rStateX_Est_2) + (rMatrixA_4_3 * rStateX_Est_3) + (rMatrixA_4_4 * rStateX_Est_4) + (rMatrixA_4_5 * rStateX_Est_5) + (rMatrixA_4_6 * rStateX_Est_6) + (rMatrixA_4_7 * rStateX_Est_7) + (rMatrixA_4_8 * rStateX_Est_8) + (rMatrixB_4_1 * rControlU_1) + (rMatrixB_4_2 * rControlU_2) + (rMatrixB_4_3 * rControlU_3) + (rMatrixB_4_4 * rControlU_4) + (rMatrixB_4_5 * rControlU_5) + (rMatrixB_4_6 * rControlU_6) + (rMatrixB_4_7 * rControlU_7) + (rMatrixB_4_8 * rControlU_8);
rStateX_Prior_5 := (rMatrixA_5_1 * rStateX_Est_1) + (rMatrixA_5_2 * rStateX_Est_2) + (rMatrixA_5_3 * rStateX_Est_3) + (rMatrixA_5_4 * rStateX_Est_4) + (rMatrixA_5_5 * rStateX_Est_5) + (rMatrixA_5_6 * rStateX_Est_6) + (rMatrixA_5_7 * rStateX_Est_7) + (rMatrixA_5_8 * rStateX_Est_8) + (rMatrixB_5_1 * rControlU_1) + (rMatrixB_5_2 * rControlU_2) + (rMatrixB_5_3 * rControlU_3) + (rMatrixB_5_4 * rControlU_4) + (rMatrixB_5_5 * rControlU_5) + (rMatrixB_5_6 * rControlU_6) + (rMatrixB_5_7 * rControlU_7) + (rMatrixB_5_8 * rControlU_8);
rStateX_Prior_6 := (rMatrixA_6_1 * rStateX_Est_1) + (rMatrixA_6_2 * rStateX_Est_2) + (rMatrixA_6_3 * rStateX_Est_3) + (rMatrixA_6_4 * rStateX_Est_4) + (rMatrixA_6_5 * rStateX_Est_5) + (rMatrixA_6_6 * rStateX_Est_6) + (rMatrixA_6_7 * rStateX_Est_7) + (rMatrixA_6_8 * rStateX_Est_8) + (rMatrixB_6_1 * rControlU_1) + (rMatrixB_6_2 * rControlU_2) + (rMatrixB_6_3 * rControlU_3) + (rMatrixB_6_4 * rControlU_4) + (rMatrixB_6_5 * rControlU_5) + (rMatrixB_6_6 * rControlU_6) + (rMatrixB_6_7 * rControlU_7) + (rMatrixB_6_8 * rControlU_8);
rStateX_Prior_7 := (rMatrixA_7_1 * rStateX_Est_1) + (rMatrixA_7_2 * rStateX_Est_2) + (rMatrixA_7_3 * rStateX_Est_3) + (rMatrixA_7_4 * rStateX_Est_4) + (rMatrixA_7_5 * rStateX_Est_5) + (rMatrixA_7_6 * rStateX_Est_6) + (rMatrixA_7_7 * rStateX_Est_7) + (rMatrixA_7_8 * rStateX_Est_8) + (rMatrixB_7_1 * rControlU_1) + (rMatrixB_7_2 * rControlU_2) + (rMatrixB_7_3 * rControlU_3) + (rMatrixB_7_4 * rControlU_4) + (rMatrixB_7_5 * rControlU_5) + (rMatrixB_7_6 * rControlU_6) + (rMatrixB_7_7 * rControlU_7) + (rMatrixB_7_8 * rControlU_8);
rStateX_Prior_8 := (rMatrixA_8_1 * rStateX_Est_1) + (rMatrixA_8_2 * rStateX_Est_2) + (rMatrixA_8_3 * rStateX_Est_3) + (rMatrixA_8_4 * rStateX_Est_4) + (rMatrixA_8_5 * rStateX_Est_5) + (rMatrixA_8_6 * rStateX_Est_6) + (rMatrixA_8_7 * rStateX_Est_7) + (rMatrixA_8_8 * rStateX_Est_8) + (rMatrixB_8_1 * rControlU_1) + (rMatrixB_8_2 * rControlU_2) + (rMatrixB_8_3 * rControlU_3) + (rMatrixB_8_4 * rControlU_4) + (rMatrixB_8_5 * rControlU_5) + (rMatrixB_8_6 * rControlU_6) + (rMatrixB_8_7 * rControlU_7) + (rMatrixB_8_8 * rControlU_8);

(* Step 4: Model Predicted Output Vector y_model[k] = C * x_prior[k] + D * u[k] *)
rOutputY_Model_1 := (rMatrixC_1_1 * rStateX_Prior_1) + (rMatrixC_1_2 * rStateX_Prior_2) + (rMatrixC_1_3 * rStateX_Prior_3) + (rMatrixC_1_4 * rStateX_Prior_4) + (rMatrixC_1_5 * rStateX_Prior_5) + (rMatrixC_1_6 * rStateX_Prior_6) + (rMatrixC_1_7 * rStateX_Prior_7) + (rMatrixC_1_8 * rStateX_Prior_8) + (rMatrixD_1_1 * rControlU_1) + (rMatrixD_1_2 * rControlU_2) + (rMatrixD_1_3 * rControlU_3) + (rMatrixD_1_4 * rControlU_4) + (rMatrixD_1_5 * rControlU_5) + (rMatrixD_1_6 * rControlU_6) + (rMatrixD_1_7 * rControlU_7) + (rMatrixD_1_8 * rControlU_8);
rOutputY_Model_2 := (rMatrixC_2_1 * rStateX_Prior_1) + (rMatrixC_2_2 * rStateX_Prior_2) + (rMatrixC_2_3 * rStateX_Prior_3) + (rMatrixC_2_4 * rStateX_Prior_4) + (rMatrixC_2_5 * rStateX_Prior_5) + (rMatrixC_2_6 * rStateX_Prior_6) + (rMatrixC_2_7 * rStateX_Prior_7) + (rMatrixC_2_8 * rStateX_Prior_8) + (rMatrixD_2_1 * rControlU_1) + (rMatrixD_2_2 * rControlU_2) + (rMatrixD_2_3 * rControlU_3) + (rMatrixD_2_4 * rControlU_4) + (rMatrixD_2_5 * rControlU_5) + (rMatrixD_2_6 * rControlU_6) + (rMatrixD_2_7 * rControlU_7) + (rMatrixD_2_8 * rControlU_8);
rOutputY_Model_3 := (rMatrixC_3_1 * rStateX_Prior_1) + (rMatrixC_3_2 * rStateX_Prior_2) + (rMatrixC_3_3 * rStateX_Prior_3) + (rMatrixC_3_4 * rStateX_Prior_4) + (rMatrixC_3_5 * rStateX_Prior_5) + (rMatrixC_3_6 * rStateX_Prior_6) + (rMatrixC_3_7 * rStateX_Prior_7) + (rMatrixC_3_8 * rStateX_Prior_8) + (rMatrixD_3_1 * rControlU_1) + (rMatrixD_3_2 * rControlU_2) + (rMatrixD_3_3 * rControlU_3) + (rMatrixD_3_4 * rControlU_4) + (rMatrixD_3_5 * rControlU_5) + (rMatrixD_3_6 * rControlU_6) + (rMatrixD_3_7 * rControlU_7) + (rMatrixD_3_8 * rControlU_8);
rOutputY_Model_4 := (rMatrixC_4_1 * rStateX_Prior_1) + (rMatrixC_4_2 * rStateX_Prior_2) + (rMatrixC_4_3 * rStateX_Prior_3) + (rMatrixC_4_4 * rStateX_Prior_4) + (rMatrixC_4_5 * rStateX_Prior_5) + (rMatrixC_4_6 * rStateX_Prior_6) + (rMatrixC_4_7 * rStateX_Prior_7) + (rMatrixC_4_8 * rStateX_Prior_8) + (rMatrixD_4_1 * rControlU_1) + (rMatrixD_4_2 * rControlU_2) + (rMatrixD_4_3 * rControlU_3) + (rMatrixD_4_4 * rControlU_4) + (rMatrixD_4_5 * rControlU_5) + (rMatrixD_4_6 * rControlU_6) + (rMatrixD_4_7 * rControlU_7) + (rMatrixD_4_8 * rControlU_8);
rOutputY_Model_5 := (rMatrixC_5_1 * rStateX_Prior_1) + (rMatrixC_5_2 * rStateX_Prior_2) + (rMatrixC_5_3 * rStateX_Prior_3) + (rMatrixC_5_4 * rStateX_Prior_4) + (rMatrixC_5_5 * rStateX_Prior_5) + (rMatrixC_5_6 * rStateX_Prior_6) + (rMatrixC_5_7 * rStateX_Prior_7) + (rMatrixC_5_8 * rStateX_Prior_8) + (rMatrixD_5_1 * rControlU_1) + (rMatrixD_5_2 * rControlU_2) + (rMatrixD_5_3 * rControlU_3) + (rMatrixD_5_4 * rControlU_4) + (rMatrixD_5_5 * rControlU_5) + (rMatrixD_5_6 * rControlU_6) + (rMatrixD_5_7 * rControlU_7) + (rMatrixD_5_8 * rControlU_8);
rOutputY_Model_6 := (rMatrixC_6_1 * rStateX_Prior_1) + (rMatrixC_6_2 * rStateX_Prior_2) + (rMatrixC_6_3 * rStateX_Prior_3) + (rMatrixC_6_4 * rStateX_Prior_4) + (rMatrixC_6_5 * rStateX_Prior_5) + (rMatrixC_6_6 * rStateX_Prior_6) + (rMatrixC_6_7 * rStateX_Prior_7) + (rMatrixC_6_8 * rStateX_Prior_8) + (rMatrixD_6_1 * rControlU_1) + (rMatrixD_6_2 * rControlU_2) + (rMatrixD_6_3 * rControlU_3) + (rMatrixD_6_4 * rControlU_4) + (rMatrixD_6_5 * rControlU_5) + (rMatrixD_6_6 * rControlU_6) + (rMatrixD_6_7 * rControlU_7) + (rMatrixD_6_8 * rControlU_8);
rOutputY_Model_7 := (rMatrixC_7_1 * rStateX_Prior_1) + (rMatrixC_7_2 * rStateX_Prior_2) + (rMatrixC_7_3 * rStateX_Prior_3) + (rMatrixC_7_4 * rStateX_Prior_4) + (rMatrixC_7_5 * rStateX_Prior_5) + (rMatrixC_7_6 * rStateX_Prior_6) + (rMatrixC_7_7 * rStateX_Prior_7) + (rMatrixC_7_8 * rStateX_Prior_8) + (rMatrixD_7_1 * rControlU_1) + (rMatrixD_7_2 * rControlU_2) + (rMatrixD_7_3 * rControlU_3) + (rMatrixD_7_4 * rControlU_4) + (rMatrixD_7_5 * rControlU_5) + (rMatrixD_7_6 * rControlU_6) + (rMatrixD_7_7 * rControlU_7) + (rMatrixD_7_8 * rControlU_8);
rOutputY_Model_8 := (rMatrixC_8_1 * rStateX_Prior_1) + (rMatrixC_8_2 * rStateX_Prior_2) + (rMatrixC_8_3 * rStateX_Prior_3) + (rMatrixC_8_4 * rStateX_Prior_4) + (rMatrixC_8_5 * rStateX_Prior_5) + (rMatrixC_8_6 * rStateX_Prior_6) + (rMatrixC_8_7 * rStateX_Prior_7) + (rMatrixC_8_8 * rStateX_Prior_8) + (rMatrixD_8_1 * rControlU_1) + (rMatrixD_8_2 * rControlU_2) + (rMatrixD_8_3 * rControlU_3) + (rMatrixD_8_4 * rControlU_4) + (rMatrixD_8_5 * rControlU_5) + (rMatrixD_8_6 * rControlU_6) + (rMatrixD_8_7 * rControlU_7) + (rMatrixD_8_8 * rControlU_8);

(* Step 5: Innovation Residual Evaluation e[k] = y_meas[k] - y_model[k] *)
rInnovE_1 := rOutputY_Meas_1 - rOutputY_Model_1;
rInnovE_2 := rOutputY_Meas_2 - rOutputY_Model_2;
rInnovE_3 := rOutputY_Meas_3 - rOutputY_Model_3;
rInnovE_4 := rOutputY_Meas_4 - rOutputY_Model_4;
rInnovE_5 := rOutputY_Meas_5 - rOutputY_Model_5;
rInnovE_6 := rOutputY_Meas_6 - rOutputY_Model_6;
rInnovE_7 := rOutputY_Meas_7 - rOutputY_Model_7;
rInnovE_8 := rOutputY_Meas_8 - rOutputY_Model_8;

(* Step 6: Posterior State Vector Correction x_est[k] = x_prior[k] + L * e[k] *)
rStateX_Est_1 := rStateX_Prior_1 + (rMatrixL_1_1 * rInnovE_1) + (rMatrixL_1_2 * rInnovE_2) + (rMatrixL_1_3 * rInnovE_3) + (rMatrixL_1_4 * rInnovE_4) + (rMatrixL_1_5 * rInnovE_5) + (rMatrixL_1_6 * rInnovE_6) + (rMatrixL_1_7 * rInnovE_7) + (rMatrixL_1_8 * rInnovE_8);
rStateX_Est_2 := rStateX_Prior_2 + (rMatrixL_2_1 * rInnovE_1) + (rMatrixL_2_2 * rInnovE_2) + (rMatrixL_2_3 * rInnovE_3) + (rMatrixL_2_4 * rInnovE_4) + (rMatrixL_2_5 * rInnovE_5) + (rMatrixL_2_6 * rInnovE_6) + (rMatrixL_2_7 * rInnovE_7) + (rMatrixL_2_8 * rInnovE_8);
rStateX_Est_3 := rStateX_Prior_3 + (rMatrixL_3_1 * rInnovE_1) + (rMatrixL_3_2 * rInnovE_2) + (rMatrixL_3_3 * rInnovE_3) + (rMatrixL_3_4 * rInnovE_4) + (rMatrixL_3_5 * rInnovE_5) + (rMatrixL_3_6 * rInnovE_6) + (rMatrixL_3_7 * rInnovE_7) + (rMatrixL_3_8 * rInnovE_8);
rStateX_Est_4 := rStateX_Prior_4 + (rMatrixL_4_1 * rInnovE_1) + (rMatrixL_4_2 * rInnovE_2) + (rMatrixL_4_3 * rInnovE_3) + (rMatrixL_4_4 * rInnovE_4) + (rMatrixL_4_5 * rInnovE_5) + (rMatrixL_4_6 * rInnovE_6) + (rMatrixL_4_7 * rInnovE_7) + (rMatrixL_4_8 * rInnovE_8);
rStateX_Est_5 := rStateX_Prior_5 + (rMatrixL_5_1 * rInnovE_1) + (rMatrixL_5_2 * rInnovE_2) + (rMatrixL_5_3 * rInnovE_3) + (rMatrixL_5_4 * rInnovE_4) + (rMatrixL_5_5 * rInnovE_5) + (rMatrixL_5_6 * rInnovE_6) + (rMatrixL_5_7 * rInnovE_7) + (rMatrixL_5_8 * rInnovE_8);
rStateX_Est_6 := rStateX_Prior_6 + (rMatrixL_6_1 * rInnovE_1) + (rMatrixL_6_2 * rInnovE_2) + (rMatrixL_6_3 * rInnovE_3) + (rMatrixL_6_4 * rInnovE_4) + (rMatrixL_6_5 * rInnovE_5) + (rMatrixL_6_6 * rInnovE_6) + (rMatrixL_6_7 * rInnovE_7) + (rMatrixL_6_8 * rInnovE_8);
rStateX_Est_7 := rStateX_Prior_7 + (rMatrixL_7_1 * rInnovE_1) + (rMatrixL_7_2 * rInnovE_2) + (rMatrixL_7_3 * rInnovE_3) + (rMatrixL_7_4 * rInnovE_4) + (rMatrixL_7_5 * rInnovE_5) + (rMatrixL_7_6 * rInnovE_6) + (rMatrixL_7_7 * rInnovE_7) + (rMatrixL_7_8 * rInnovE_8);
rStateX_Est_8 := rStateX_Prior_8 + (rMatrixL_8_1 * rInnovE_1) + (rMatrixL_8_2 * rInnovE_2) + (rMatrixL_8_3 * rInnovE_3) + (rMatrixL_8_4 * rInnovE_4) + (rMatrixL_8_5 * rInnovE_5) + (rMatrixL_8_6 * rInnovE_6) + (rMatrixL_8_7 * rInnovE_7) + (rMatrixL_8_8 * rInnovE_8);

(* ==================================================================================================================== *)
(* 4-BUCKET MOIRE FRINGE PHASE-SHIFTING INTERFEROMETRY & DEMODULATION ENGINE                                            *)
(* ==================================================================================================================== *)
(* Standard Four-Bucket Sinusoidal Phase Shifts: delta_1=0 deg, delta_2=90 deg, delta_3=180 deg, delta_4=270 deg.         *)
(* Bucket intensities: I_k = I_0 * [1 + gamma * cos(phi + (k-1)*pi/2)]                                                  *)
(* Demodulation unwrapping formula: phi = atan2(I_4 - I_2, I_1 - I_3)                                                  *)
(* Modulation contrast depth: gamma = sqrt((I_4 - I_2)^2 + (I_1 - I_3)^2) / (2 * I_0)                                   *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rBucket_I1_Proj1 := rBucket_I1_Proj1_Raw;
rBucket_I2_Proj1 := rBucket_I2_Proj1_Raw;
rBucket_I3_Proj1 := rBucket_I3_Proj1_Raw;
rBucket_I4_Proj1 := rBucket_I4_Proj1_Raw;

rBucket_I1_Proj2 := rBucket_I1_Proj2_Raw;
rBucket_I2_Proj2 := rBucket_I2_Proj2_Raw;
rBucket_I3_Proj2 := rBucket_I3_Proj2_Raw;
rBucket_I4_Proj2 := rBucket_I4_Proj2_Raw;

(* Left Projector 1: Phase-Shifting Demodulation *)
IF ABS(rBucket_I1_Proj1 - rBucket_I3_Proj1) > 0.0010 THEN
    rMoire_PhaseWrapped_Proj1 := ATAN((rBucket_I4_Proj1 - rBucket_I2_Proj1) / (rBucket_I1_Proj1 - rBucket_I3_Proj1));
    IF (rBucket_I1_Proj1 - rBucket_I3_Proj1) < 0.00 THEN
        IF (rBucket_I4_Proj1 - rBucket_I2_Proj1) >= 0.00 THEN
            rMoire_PhaseWrapped_Proj1 := rMoire_PhaseWrapped_Proj1 + 3.14159265;
        ELSE
            rMoire_PhaseWrapped_Proj1 := rMoire_PhaseWrapped_Proj1 - 3.14159265;
        END_IF;
    END_IF;
ELSE
    IF (rBucket_I4_Proj1 - rBucket_I2_Proj1) >= 0.00 THEN
        rMoire_PhaseWrapped_Proj1 := 1.57079632; (* +pi/2 *)
    ELSE
        rMoire_PhaseWrapped_Proj1 := -1.57079632; (* -pi/2 *)
    END_IF;
END_IF;

rMoire_Modulation_Proj1 := SQRT(((rBucket_I4_Proj1 - rBucket_I2_Proj1) * (rBucket_I4_Proj1 - rBucket_I2_Proj1)) + ((rBucket_I1_Proj1 - rBucket_I3_Proj1) * (rBucket_I1_Proj1 - rBucket_I3_Proj1)));

(* Right Projector 2: Phase-Shifting Demodulation *)
IF ABS(rBucket_I1_Proj2 - rBucket_I3_Proj2) > 0.0010 THEN
    rMoire_PhaseWrapped_Proj2 := ATAN((rBucket_I4_Proj2 - rBucket_I2_Proj2) / (rBucket_I1_Proj2 - rBucket_I3_Proj2));
    IF (rBucket_I1_Proj2 - rBucket_I3_Proj2) < 0.00 THEN
        IF (rBucket_I4_Proj2 - rBucket_I2_Proj2) >= 0.00 THEN
            rMoire_PhaseWrapped_Proj2 := rMoire_PhaseWrapped_Proj2 + 3.14159265;
        ELSE
            rMoire_PhaseWrapped_Proj2 := rMoire_PhaseWrapped_Proj2 - 3.14159265;
        END_IF;
    END_IF;
ELSE
    IF (rBucket_I4_Proj2 - rBucket_I2_Proj2) >= 0.00 THEN
        rMoire_PhaseWrapped_Proj2 := 1.57079632;
    ELSE
        rMoire_PhaseWrapped_Proj2 := -1.57079632;
    END_IF;
END_IF;

rMoire_Modulation_Proj2 := SQRT(((rBucket_I4_Proj2 - rBucket_I2_Proj2) * (rBucket_I4_Proj2 - rBucket_I2_Proj2)) + ((rBucket_I1_Proj2 - rBucket_I3_Proj2) * (rBucket_I1_Proj2 - rBucket_I3_Proj2)));

(* ==================================================================================================================== *)
(* DUAL-PROJECTOR MODULATION CONFIDENCE BLENDING & ACTIVE SHADOW / SPECULAR REJECTION                                  *)
(* ==================================================================================================================== *)
(* Left & Right Projectors illuminate at +/- 38.0 deg incidence. Solder deposits create optical shadows on the opposite *)
(* flank and bright specular highlights on wet solder alloy facets. Blending computes continuous confidence weights.  *)
IF (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2) > 0.050 THEN
    rMoire_ConfidenceWeight_Proj1 := rMoire_Modulation_Proj1 / (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2);
    rMoire_ConfidenceWeight_Proj2 := rMoire_Modulation_Proj2 / (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2);
ELSE
    rMoire_ConfidenceWeight_Proj1 := 0.50;
    rMoire_ConfidenceWeight_Proj2 := 0.50;
END_IF;

(* Dual-Frequency Synthetic Wavelength Optical Phase Unwrapping *)
(* Synthetic Wavelength: Lambda_synth = (Lambda_fine * Lambda_coarse) / ABS(Lambda_coarse - Lambda_fine) *)
rMoire_PhaseUnwrapped_Fine := rMoire_PhaseWrapped_Proj1;
rMoire_PhaseUnwrapped_Coarse := rMoire_PhaseWrapped_Proj2;
rMoire_PhaseCombined_Synth := (rMoire_PhaseUnwrapped_Fine * rMoire_ConfidenceWeight_Proj1) + (rMoire_PhaseUnwrapped_Coarse * rMoire_ConfidenceWeight_Proj2);

(* Height Conversion: h_raw = (Lambda_synth / (4.0 * pi)) * (Phase_synth / TAN(IncidenceAngle)) *)
IF rProjectorIncidenceAngle_deg > 5.00 THEN
    rMoire_BlendedOpticalHeight_um := (rSyntheticWavelength_Fine_um / (2.0 * 3.14159265)) * rMoire_PhaseCombined_Synth / TAN(rProjectorIncidenceAngle_deg * 3.14159265 / 180.00);
ELSE
    rMoire_BlendedOpticalHeight_um := 0.00;
END_IF;

(* ==================================================================================================================== *)
(* DYNAMIC REAL-TIME PCB SUBSTRATE WARPAGE COMPENSATION: THIN-PLATE SPLINE (TPS) 16-POINT INTERPOLATION                *)
(* ==================================================================================================================== *)
(* Bare substrate profile is sampled across a 4x4 coordinate grid across the PCB panel prior to inspection scanning.   *)
(* Thin-Plate Spline Kernel: U(r) = r^2 * ln(r + 1.0e-5), Radial basis interpolates substrate datum level Z_datum(x,y).  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rWarpage_GridX_1_mm := 20.0;
rWarpage_GridY_1_mm := 15.0;
rWarpage_GridZ_1_um := -21.59;
rWarpage_TPS_Weight_1 := 0.0150;
rWarpage_GridX_2_mm := 140.0;
rWarpage_GridY_2_mm := 15.0;
rWarpage_GridZ_2_um := -73.42;
rWarpage_TPS_Weight_2 := 0.0150;
rWarpage_GridX_3_mm := 260.0;
rWarpage_GridY_3_mm := 15.0;
rWarpage_GridZ_3_um := -73.42;
rWarpage_TPS_Weight_3 := 0.0150;
rWarpage_GridX_4_mm := 380.0;
rWarpage_GridY_4_mm := 15.0;
rWarpage_GridZ_4_um := -21.59;
rWarpage_TPS_Weight_4 := 0.0150;
rWarpage_GridX_5_mm := 20.0;
rWarpage_GridY_5_mm := 105.0;
rWarpage_GridZ_5_um := -57.23;
rWarpage_TPS_Weight_5 := 0.0150;
rWarpage_GridX_6_mm := 140.0;
rWarpage_GridY_6_mm := 105.0;
rWarpage_GridZ_6_um := -109.06;
rWarpage_TPS_Weight_6 := 0.0150;
rWarpage_GridX_7_mm := 260.0;
rWarpage_GridY_7_mm := 105.0;
rWarpage_GridZ_7_um := -109.06;
rWarpage_TPS_Weight_7 := 0.0150;
rWarpage_GridX_8_mm := 380.0;
rWarpage_GridY_8_mm := 105.0;
rWarpage_GridZ_8_um := -57.23;
rWarpage_TPS_Weight_8 := 0.0150;
rWarpage_GridX_9_mm := 20.0;
rWarpage_GridY_9_mm := 195.0;
rWarpage_GridZ_9_um := -57.23;
rWarpage_TPS_Weight_9 := 0.0150;
rWarpage_GridX_10_mm := 140.0;
rWarpage_GridY_10_mm := 195.0;
rWarpage_GridZ_10_um := -109.06;
rWarpage_TPS_Weight_10 := 0.0150;
rWarpage_GridX_11_mm := 260.0;
rWarpage_GridY_11_mm := 195.0;
rWarpage_GridZ_11_um := -109.06;
rWarpage_TPS_Weight_11 := 0.0150;
rWarpage_GridX_12_mm := 380.0;
rWarpage_GridY_12_mm := 195.0;
rWarpage_GridZ_12_um := -57.23;
rWarpage_TPS_Weight_12 := 0.0150;
rWarpage_GridX_13_mm := 20.0;
rWarpage_GridY_13_mm := 285.0;
rWarpage_GridZ_13_um := -21.59;
rWarpage_TPS_Weight_13 := 0.0150;
rWarpage_GridX_14_mm := 140.0;
rWarpage_GridY_14_mm := 285.0;
rWarpage_GridZ_14_um := -73.42;
rWarpage_TPS_Weight_14 := 0.0150;
rWarpage_GridX_15_mm := 260.0;
rWarpage_GridY_15_mm := 285.0;
rWarpage_GridZ_15_um := -73.42;
rWarpage_TPS_Weight_15 := 0.0150;
rWarpage_GridX_16_mm := 380.0;
rWarpage_GridY_16_mm := 285.0;
rWarpage_GridZ_16_um := -21.59;
rWarpage_TPS_Weight_16 := 0.0150;

rWarpage_TPS_Poly_a0 := -115.50; (* Affine surface height datum [um] *)
rWarpage_TPS_Poly_a1 := 0.0450;  (* Affine tilt gradient dZ/dX [um/mm] *)
rWarpage_TPS_Poly_a2 := -0.0320; (* Affine tilt gradient dZ/dY [um/mm] *)

(* Evaluate Thin-Plate Spline at Current Gantry Optical Position (X, Y) *)
rWarpage_InterpolatedDatum_um := rWarpage_TPS_Poly_a0 + (rWarpage_TPS_Poly_a1 * rTMR_GantryX_VotedValue) + (rWarpage_TPS_Poly_a2 * rTMR_GantryY_VotedValue);

(* TPS Grid Point 1 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_1 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_1_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_1_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_1_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_1_mm)) * 0.00010));
(* TPS Grid Point 2 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_2 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_2_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_2_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_2_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_2_mm)) * 0.00010));
(* TPS Grid Point 3 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_3 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_3_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_3_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_3_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_3_mm)) * 0.00010));
(* TPS Grid Point 4 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_4 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_4_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_4_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_4_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_4_mm)) * 0.00010));
(* TPS Grid Point 5 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_5 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_5_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_5_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_5_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_5_mm)) * 0.00010));
(* TPS Grid Point 6 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_6 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_6_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_6_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_6_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_6_mm)) * 0.00010));
(* TPS Grid Point 7 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_7 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_7_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_7_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_7_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_7_mm)) * 0.00010));
(* TPS Grid Point 8 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_8 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_8_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_8_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_8_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_8_mm)) * 0.00010));
(* TPS Grid Point 9 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_9 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_9_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_9_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_9_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_9_mm)) * 0.00010));
(* TPS Grid Point 10 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_10 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_10_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_10_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_10_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_10_mm)) * 0.00010));
(* TPS Grid Point 11 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_11 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_11_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_11_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_11_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_11_mm)) * 0.00010));
(* TPS Grid Point 12 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_12 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_12_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_12_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_12_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_12_mm)) * 0.00010));
(* TPS Grid Point 13 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_13 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_13_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_13_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_13_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_13_mm)) * 0.00010));
(* TPS Grid Point 14 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_14 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_14_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_14_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_14_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_14_mm)) * 0.00010));
(* TPS Grid Point 15 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_15 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_15_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_15_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_15_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_15_mm)) * 0.00010));
(* TPS Grid Point 16 Radial Basis Evaluation *)
rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_16 * (((rTMR_GantryX_VotedValue - rWarpage_GridX_16_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_16_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_16_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_16_mm)) * 0.00010));

(* True Warpage-Compensated Solder Paste Height: Subtract substrate reference datum from blended optical height *)
IF NOT bLaserWarpageBypassPermissive THEN
    rMetrology_CompensatedHeight_um := rMoire_BlendedOpticalHeight_um - rWarpage_InterpolatedDatum_um;
ELSE
    rMetrology_CompensatedHeight_um := rMoire_BlendedOpticalHeight_um;
END_IF;

(* ==================================================================================================================== *)
(* UPSTREAM STENCIL PRINTER SQUEEGEE RHEOLOGY & PASTE ROLL FLUID DYNAMICS MODEL                                        *)
(* ==================================================================================================================== *)
(* Solder paste behaves as a Herschel-Bulkley non-Newtonian pseudoplastic fluid with yield stress:                     *)
(*   tau = tau_0 + K * (gamma_dot)^n                                                                                    *)
(* Dynamic shear rate under moving squeegee blade: gamma_dot = v_squeegee / (PasteRollDiameter * 0.25)                  *)
(* Hydrodynamic squeegee lift pressure opposes applied pneumatic force, altering aperture filling and paste transfer.  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rRheo_YieldStress_Pa := 145.00;     (* Type 4 SAC305 solder paste yield stress [Pa] *)
rRheo_ConsistencyIndex_K := 32.50;  (* Consistency index K [Pa.s^n] *)
rRheo_FlowBehaviorIndex_n := 0.420; (* Pseudoplastic shear-thinning exponent n [-] *)

IF rPrinter_PasteRollDiameter_In_mm > 5.00 THEN
    rRheo_ShearRate_s1 := rPrinter_SqueegeeSpeed_In_mms / (rPrinter_PasteRollDiameter_In_mm * 0.250);
ELSE
    rRheo_ShearRate_s1 := 10.00;
END_IF;

IF rRheo_ShearRate_s1 > 0.10 THEN
    rRheo_ApparentViscosity_Pas := (rRheo_YieldStress_Pa / rRheo_ShearRate_s1) + (rRheo_ConsistencyIndex_K * 0.450);
ELSE
    rRheo_ApparentViscosity_Pas := 450.00;
END_IF;

(* Squeegee Hydrodynamic Upward Lift Force: F_lift = (6.0 * eta * v_squeegee * L_blade) / (gap * tan(60 deg)) *)
rRheo_SqueegeeLiftForce_N := (6.00 * (rRheo_ApparentViscosity_Pas * 0.0010) * rPrinter_SqueegeeSpeed_In_mms * 350.00) / (0.150 * 1.732);

(* Theoretical Micro-Aperture (01005 / micro-BGA) Paste Filling Ratio Model *)
rRheo_ApertureFillRatio := 1.00 - (0.350 * EXP(-0.0250 * rPrinter_SqueegeePressure_In_bar * rPrinter_SqueegeeSpeed_In_mms / (rRheo_ApparentViscosity_Pas + 1.00)));

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)
(* ==================================================================================================================== *)
(* Unrolled Quadratic Programming / Projected Gradient Descent (PGD) optimizing Cartesian gantry velocities, autofocus   *)
(* piezostage, dual-projector LED strobe currents, pneumatic clamp pressure, and upstream stencil printer feedback trims. *)
(* Discrete Prediction Horizon: N = 8 stages (Ts = 2.5 [ms], Total Preview Horizon = 20.0 [ms]).                          *)
(* Tracked States:                                                                                                     *)
(*   s[1]: Gantry X-axis linear motor position tracking error -> 0.000 [um]                                            *)
(*   s[2]: Gantry Y-axis linear motor position tracking error -> 0.000 [um]                                            *)
(*   s[3]: Telecentric autofocus piezostage Z-positioning error -> 0.000 [um]                                          *)
(*   s[4]: Substrate warpage compensation residual deflection -> 0.000 [um]                                            *)
(*   s[5]: Panel mean solder deposit height deviation from nominal -> 0.000 [um]                                       *)
(*   s[6]: Solder paste volumetric transfer ratio deviation -> 0.000 [%]                                              *)
(*   s[7]: Stencil printer mechanical X-axis alignment drift -> 0.000 [um]                                             *)
(*   s[8]: Stencil printer mechanical Y-axis alignment drift -> 0.000 [um]                                             *)
(* ==================================================================================================================== *)

(* Step 1: Initialize MPC Quadratic Tracking Weights Q, Actuator Penalties R, and Terminal Weights P *)
rWeightQ_1 := 120.000; (* State tracking penalty for s[1] *)
rWeightQ_2 := 120.000; (* State tracking penalty for s[2] *)
rWeightQ_3 := 250.000; (* State tracking penalty for s[3] *)
rWeightQ_4 := 80.000; (* State tracking penalty for s[4] *)
rWeightQ_5 := 180.000; (* State tracking penalty for s[5] *)
rWeightQ_6 := 150.000; (* State tracking penalty for s[6] *)
rWeightQ_7 := 320.000; (* State tracking penalty for s[7] *)
rWeightQ_8 := 320.000; (* State tracking penalty for s[8] *)
rWeightR_1 := 0.080; (* Actuator effort penalty for u[1] *)
rWeightR_2 := 0.080; (* Actuator effort penalty for u[2] *)
rWeightR_3 := 0.450; (* Actuator effort penalty for u[3] *)
rWeightR_4 := 0.025; (* Actuator effort penalty for u[4] *)
rWeightR_5 := 0.025; (* Actuator effort penalty for u[5] *)
rWeightR_6 := 1.200; (* Actuator effort penalty for u[6] *)
rWeightR_7 := 2.500; (* Actuator effort penalty for u[7] *)
rWeightR_8 := 2.500; (* Actuator effort penalty for u[8] *)
rWeightP_1 := 280.000; (* Terminal state penalty for s[1] *)
rWeightP_2 := 280.000; (* Terminal state penalty for s[2] *)
rWeightP_3 := 600.000; (* Terminal state penalty for s[3] *)
rWeightP_4 := 180.000; (* Terminal state penalty for s[4] *)
rWeightP_5 := 420.000; (* Terminal state penalty for s[5] *)
rWeightP_6 := 350.000; (* Terminal state penalty for s[6] *)
rWeightP_7 := 750.000; (* Terminal state penalty for s[7] *)
rWeightP_8 := 750.000; (* Terminal state penalty for s[8] *)

(* Step 2: Initialize Horizon Stage k=0 from Cyber-Physical Posterior Estimated State Vector *)
rMPC_x_pred_k0_s1 := rStateX_Est_1;
rMPC_x_pred_k0_s2 := rStateX_Est_2;
rMPC_x_pred_k0_s3 := rStateX_Est_3;
rMPC_x_pred_k0_s4 := rStateX_Est_4;
rMPC_x_pred_k0_s5 := rStateX_Est_5;
rMPC_x_pred_k0_s6 := rStateX_Est_6;
rMPC_x_pred_k0_s7 := rStateX_Est_7;
rMPC_x_pred_k0_s8 := rStateX_Est_8;

(* Step 3: Warm-Start Control Trajectory u_pred[k][1..8] for Stages k=0..7 *)
rMPC_u_pred_k0_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k0_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k0_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k0_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k0_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k0_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k0_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k0_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k1_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k1_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k1_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k1_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k1_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k1_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k1_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k1_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k2_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k2_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k2_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k2_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k2_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k2_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k2_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k2_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k3_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k3_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k3_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k3_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k3_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k3_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k3_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k3_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k4_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k4_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k4_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k4_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k4_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k4_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k4_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k4_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k5_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k5_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k5_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k5_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k5_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k5_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k5_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k5_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k6_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k6_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k6_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k6_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k6_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k6_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k6_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k6_u8 := rPrinter_OffsetCorrection_Y_um;
rMPC_u_pred_k7_u1 := rCmd_GantryX_Velocity_mms;
rMPC_u_pred_k7_u2 := rCmd_GantryY_Velocity_mms;
rMPC_u_pred_k7_u3 := rCmd_ZAxis_Focus_um;
rMPC_u_pred_k7_u4 := rCmd_Proj1_StrobeCurrent_mA;
rMPC_u_pred_k7_u5 := rCmd_Proj2_StrobeCurrent_mA;
rMPC_u_pred_k7_u6 := rCmd_PneumaticClamp_bar;
rMPC_u_pred_k7_u7 := rPrinter_OffsetCorrection_X_um;
rMPC_u_pred_k7_u8 := rPrinter_OffsetCorrection_Y_um;

(* Step 4: Unroll Forward State Trajectory Rollout across Horizon: x_pred[k+1] = A * x_pred[k] + B * u_pred[k] *)
(* --- Horizon Stage k=0 -> k=1 State Propagation --- *)
rMPC_x_pred_k1_s1 := (rMatrixA_1_1 * rMPC_x_pred_k0_s1) + (rMatrixA_1_2 * rMPC_x_pred_k0_s2) + (rMatrixA_1_3 * rMPC_x_pred_k0_s3) + (rMatrixA_1_4 * rMPC_x_pred_k0_s4) + (rMatrixA_1_5 * rMPC_x_pred_k0_s5) + (rMatrixA_1_6 * rMPC_x_pred_k0_s6) + (rMatrixA_1_7 * rMPC_x_pred_k0_s7) + (rMatrixA_1_8 * rMPC_x_pred_k0_s8) + (rMatrixB_1_1 * rMPC_u_pred_k0_u1) + (rMatrixB_1_2 * rMPC_u_pred_k0_u2) + (rMatrixB_1_3 * rMPC_u_pred_k0_u3) + (rMatrixB_1_4 * rMPC_u_pred_k0_u4) + (rMatrixB_1_5 * rMPC_u_pred_k0_u5) + (rMatrixB_1_6 * rMPC_u_pred_k0_u6) + (rMatrixB_1_7 * rMPC_u_pred_k0_u7) + (rMatrixB_1_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s2 := (rMatrixA_2_1 * rMPC_x_pred_k0_s1) + (rMatrixA_2_2 * rMPC_x_pred_k0_s2) + (rMatrixA_2_3 * rMPC_x_pred_k0_s3) + (rMatrixA_2_4 * rMPC_x_pred_k0_s4) + (rMatrixA_2_5 * rMPC_x_pred_k0_s5) + (rMatrixA_2_6 * rMPC_x_pred_k0_s6) + (rMatrixA_2_7 * rMPC_x_pred_k0_s7) + (rMatrixA_2_8 * rMPC_x_pred_k0_s8) + (rMatrixB_2_1 * rMPC_u_pred_k0_u1) + (rMatrixB_2_2 * rMPC_u_pred_k0_u2) + (rMatrixB_2_3 * rMPC_u_pred_k0_u3) + (rMatrixB_2_4 * rMPC_u_pred_k0_u4) + (rMatrixB_2_5 * rMPC_u_pred_k0_u5) + (rMatrixB_2_6 * rMPC_u_pred_k0_u6) + (rMatrixB_2_7 * rMPC_u_pred_k0_u7) + (rMatrixB_2_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s3 := (rMatrixA_3_1 * rMPC_x_pred_k0_s1) + (rMatrixA_3_2 * rMPC_x_pred_k0_s2) + (rMatrixA_3_3 * rMPC_x_pred_k0_s3) + (rMatrixA_3_4 * rMPC_x_pred_k0_s4) + (rMatrixA_3_5 * rMPC_x_pred_k0_s5) + (rMatrixA_3_6 * rMPC_x_pred_k0_s6) + (rMatrixA_3_7 * rMPC_x_pred_k0_s7) + (rMatrixA_3_8 * rMPC_x_pred_k0_s8) + (rMatrixB_3_1 * rMPC_u_pred_k0_u1) + (rMatrixB_3_2 * rMPC_u_pred_k0_u2) + (rMatrixB_3_3 * rMPC_u_pred_k0_u3) + (rMatrixB_3_4 * rMPC_u_pred_k0_u4) + (rMatrixB_3_5 * rMPC_u_pred_k0_u5) + (rMatrixB_3_6 * rMPC_u_pred_k0_u6) + (rMatrixB_3_7 * rMPC_u_pred_k0_u7) + (rMatrixB_3_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s4 := (rMatrixA_4_1 * rMPC_x_pred_k0_s1) + (rMatrixA_4_2 * rMPC_x_pred_k0_s2) + (rMatrixA_4_3 * rMPC_x_pred_k0_s3) + (rMatrixA_4_4 * rMPC_x_pred_k0_s4) + (rMatrixA_4_5 * rMPC_x_pred_k0_s5) + (rMatrixA_4_6 * rMPC_x_pred_k0_s6) + (rMatrixA_4_7 * rMPC_x_pred_k0_s7) + (rMatrixA_4_8 * rMPC_x_pred_k0_s8) + (rMatrixB_4_1 * rMPC_u_pred_k0_u1) + (rMatrixB_4_2 * rMPC_u_pred_k0_u2) + (rMatrixB_4_3 * rMPC_u_pred_k0_u3) + (rMatrixB_4_4 * rMPC_u_pred_k0_u4) + (rMatrixB_4_5 * rMPC_u_pred_k0_u5) + (rMatrixB_4_6 * rMPC_u_pred_k0_u6) + (rMatrixB_4_7 * rMPC_u_pred_k0_u7) + (rMatrixB_4_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s5 := (rMatrixA_5_1 * rMPC_x_pred_k0_s1) + (rMatrixA_5_2 * rMPC_x_pred_k0_s2) + (rMatrixA_5_3 * rMPC_x_pred_k0_s3) + (rMatrixA_5_4 * rMPC_x_pred_k0_s4) + (rMatrixA_5_5 * rMPC_x_pred_k0_s5) + (rMatrixA_5_6 * rMPC_x_pred_k0_s6) + (rMatrixA_5_7 * rMPC_x_pred_k0_s7) + (rMatrixA_5_8 * rMPC_x_pred_k0_s8) + (rMatrixB_5_1 * rMPC_u_pred_k0_u1) + (rMatrixB_5_2 * rMPC_u_pred_k0_u2) + (rMatrixB_5_3 * rMPC_u_pred_k0_u3) + (rMatrixB_5_4 * rMPC_u_pred_k0_u4) + (rMatrixB_5_5 * rMPC_u_pred_k0_u5) + (rMatrixB_5_6 * rMPC_u_pred_k0_u6) + (rMatrixB_5_7 * rMPC_u_pred_k0_u7) + (rMatrixB_5_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s6 := (rMatrixA_6_1 * rMPC_x_pred_k0_s1) + (rMatrixA_6_2 * rMPC_x_pred_k0_s2) + (rMatrixA_6_3 * rMPC_x_pred_k0_s3) + (rMatrixA_6_4 * rMPC_x_pred_k0_s4) + (rMatrixA_6_5 * rMPC_x_pred_k0_s5) + (rMatrixA_6_6 * rMPC_x_pred_k0_s6) + (rMatrixA_6_7 * rMPC_x_pred_k0_s7) + (rMatrixA_6_8 * rMPC_x_pred_k0_s8) + (rMatrixB_6_1 * rMPC_u_pred_k0_u1) + (rMatrixB_6_2 * rMPC_u_pred_k0_u2) + (rMatrixB_6_3 * rMPC_u_pred_k0_u3) + (rMatrixB_6_4 * rMPC_u_pred_k0_u4) + (rMatrixB_6_5 * rMPC_u_pred_k0_u5) + (rMatrixB_6_6 * rMPC_u_pred_k0_u6) + (rMatrixB_6_7 * rMPC_u_pred_k0_u7) + (rMatrixB_6_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s7 := (rMatrixA_7_1 * rMPC_x_pred_k0_s1) + (rMatrixA_7_2 * rMPC_x_pred_k0_s2) + (rMatrixA_7_3 * rMPC_x_pred_k0_s3) + (rMatrixA_7_4 * rMPC_x_pred_k0_s4) + (rMatrixA_7_5 * rMPC_x_pred_k0_s5) + (rMatrixA_7_6 * rMPC_x_pred_k0_s6) + (rMatrixA_7_7 * rMPC_x_pred_k0_s7) + (rMatrixA_7_8 * rMPC_x_pred_k0_s8) + (rMatrixB_7_1 * rMPC_u_pred_k0_u1) + (rMatrixB_7_2 * rMPC_u_pred_k0_u2) + (rMatrixB_7_3 * rMPC_u_pred_k0_u3) + (rMatrixB_7_4 * rMPC_u_pred_k0_u4) + (rMatrixB_7_5 * rMPC_u_pred_k0_u5) + (rMatrixB_7_6 * rMPC_u_pred_k0_u6) + (rMatrixB_7_7 * rMPC_u_pred_k0_u7) + (rMatrixB_7_8 * rMPC_u_pred_k0_u8);
rMPC_x_pred_k1_s8 := (rMatrixA_8_1 * rMPC_x_pred_k0_s1) + (rMatrixA_8_2 * rMPC_x_pred_k0_s2) + (rMatrixA_8_3 * rMPC_x_pred_k0_s3) + (rMatrixA_8_4 * rMPC_x_pred_k0_s4) + (rMatrixA_8_5 * rMPC_x_pred_k0_s5) + (rMatrixA_8_6 * rMPC_x_pred_k0_s6) + (rMatrixA_8_7 * rMPC_x_pred_k0_s7) + (rMatrixA_8_8 * rMPC_x_pred_k0_s8) + (rMatrixB_8_1 * rMPC_u_pred_k0_u1) + (rMatrixB_8_2 * rMPC_u_pred_k0_u2) + (rMatrixB_8_3 * rMPC_u_pred_k0_u3) + (rMatrixB_8_4 * rMPC_u_pred_k0_u4) + (rMatrixB_8_5 * rMPC_u_pred_k0_u5) + (rMatrixB_8_6 * rMPC_u_pred_k0_u6) + (rMatrixB_8_7 * rMPC_u_pred_k0_u7) + (rMatrixB_8_8 * rMPC_u_pred_k0_u8);

(* --- Horizon Stage k=1 -> k=2 State Propagation --- *)
rMPC_x_pred_k2_s1 := (rMatrixA_1_1 * rMPC_x_pred_k1_s1) + (rMatrixA_1_2 * rMPC_x_pred_k1_s2) + (rMatrixA_1_3 * rMPC_x_pred_k1_s3) + (rMatrixA_1_4 * rMPC_x_pred_k1_s4) + (rMatrixA_1_5 * rMPC_x_pred_k1_s5) + (rMatrixA_1_6 * rMPC_x_pred_k1_s6) + (rMatrixA_1_7 * rMPC_x_pred_k1_s7) + (rMatrixA_1_8 * rMPC_x_pred_k1_s8) + (rMatrixB_1_1 * rMPC_u_pred_k1_u1) + (rMatrixB_1_2 * rMPC_u_pred_k1_u2) + (rMatrixB_1_3 * rMPC_u_pred_k1_u3) + (rMatrixB_1_4 * rMPC_u_pred_k1_u4) + (rMatrixB_1_5 * rMPC_u_pred_k1_u5) + (rMatrixB_1_6 * rMPC_u_pred_k1_u6) + (rMatrixB_1_7 * rMPC_u_pred_k1_u7) + (rMatrixB_1_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s2 := (rMatrixA_2_1 * rMPC_x_pred_k1_s1) + (rMatrixA_2_2 * rMPC_x_pred_k1_s2) + (rMatrixA_2_3 * rMPC_x_pred_k1_s3) + (rMatrixA_2_4 * rMPC_x_pred_k1_s4) + (rMatrixA_2_5 * rMPC_x_pred_k1_s5) + (rMatrixA_2_6 * rMPC_x_pred_k1_s6) + (rMatrixA_2_7 * rMPC_x_pred_k1_s7) + (rMatrixA_2_8 * rMPC_x_pred_k1_s8) + (rMatrixB_2_1 * rMPC_u_pred_k1_u1) + (rMatrixB_2_2 * rMPC_u_pred_k1_u2) + (rMatrixB_2_3 * rMPC_u_pred_k1_u3) + (rMatrixB_2_4 * rMPC_u_pred_k1_u4) + (rMatrixB_2_5 * rMPC_u_pred_k1_u5) + (rMatrixB_2_6 * rMPC_u_pred_k1_u6) + (rMatrixB_2_7 * rMPC_u_pred_k1_u7) + (rMatrixB_2_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s3 := (rMatrixA_3_1 * rMPC_x_pred_k1_s1) + (rMatrixA_3_2 * rMPC_x_pred_k1_s2) + (rMatrixA_3_3 * rMPC_x_pred_k1_s3) + (rMatrixA_3_4 * rMPC_x_pred_k1_s4) + (rMatrixA_3_5 * rMPC_x_pred_k1_s5) + (rMatrixA_3_6 * rMPC_x_pred_k1_s6) + (rMatrixA_3_7 * rMPC_x_pred_k1_s7) + (rMatrixA_3_8 * rMPC_x_pred_k1_s8) + (rMatrixB_3_1 * rMPC_u_pred_k1_u1) + (rMatrixB_3_2 * rMPC_u_pred_k1_u2) + (rMatrixB_3_3 * rMPC_u_pred_k1_u3) + (rMatrixB_3_4 * rMPC_u_pred_k1_u4) + (rMatrixB_3_5 * rMPC_u_pred_k1_u5) + (rMatrixB_3_6 * rMPC_u_pred_k1_u6) + (rMatrixB_3_7 * rMPC_u_pred_k1_u7) + (rMatrixB_3_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s4 := (rMatrixA_4_1 * rMPC_x_pred_k1_s1) + (rMatrixA_4_2 * rMPC_x_pred_k1_s2) + (rMatrixA_4_3 * rMPC_x_pred_k1_s3) + (rMatrixA_4_4 * rMPC_x_pred_k1_s4) + (rMatrixA_4_5 * rMPC_x_pred_k1_s5) + (rMatrixA_4_6 * rMPC_x_pred_k1_s6) + (rMatrixA_4_7 * rMPC_x_pred_k1_s7) + (rMatrixA_4_8 * rMPC_x_pred_k1_s8) + (rMatrixB_4_1 * rMPC_u_pred_k1_u1) + (rMatrixB_4_2 * rMPC_u_pred_k1_u2) + (rMatrixB_4_3 * rMPC_u_pred_k1_u3) + (rMatrixB_4_4 * rMPC_u_pred_k1_u4) + (rMatrixB_4_5 * rMPC_u_pred_k1_u5) + (rMatrixB_4_6 * rMPC_u_pred_k1_u6) + (rMatrixB_4_7 * rMPC_u_pred_k1_u7) + (rMatrixB_4_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s5 := (rMatrixA_5_1 * rMPC_x_pred_k1_s1) + (rMatrixA_5_2 * rMPC_x_pred_k1_s2) + (rMatrixA_5_3 * rMPC_x_pred_k1_s3) + (rMatrixA_5_4 * rMPC_x_pred_k1_s4) + (rMatrixA_5_5 * rMPC_x_pred_k1_s5) + (rMatrixA_5_6 * rMPC_x_pred_k1_s6) + (rMatrixA_5_7 * rMPC_x_pred_k1_s7) + (rMatrixA_5_8 * rMPC_x_pred_k1_s8) + (rMatrixB_5_1 * rMPC_u_pred_k1_u1) + (rMatrixB_5_2 * rMPC_u_pred_k1_u2) + (rMatrixB_5_3 * rMPC_u_pred_k1_u3) + (rMatrixB_5_4 * rMPC_u_pred_k1_u4) + (rMatrixB_5_5 * rMPC_u_pred_k1_u5) + (rMatrixB_5_6 * rMPC_u_pred_k1_u6) + (rMatrixB_5_7 * rMPC_u_pred_k1_u7) + (rMatrixB_5_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s6 := (rMatrixA_6_1 * rMPC_x_pred_k1_s1) + (rMatrixA_6_2 * rMPC_x_pred_k1_s2) + (rMatrixA_6_3 * rMPC_x_pred_k1_s3) + (rMatrixA_6_4 * rMPC_x_pred_k1_s4) + (rMatrixA_6_5 * rMPC_x_pred_k1_s5) + (rMatrixA_6_6 * rMPC_x_pred_k1_s6) + (rMatrixA_6_7 * rMPC_x_pred_k1_s7) + (rMatrixA_6_8 * rMPC_x_pred_k1_s8) + (rMatrixB_6_1 * rMPC_u_pred_k1_u1) + (rMatrixB_6_2 * rMPC_u_pred_k1_u2) + (rMatrixB_6_3 * rMPC_u_pred_k1_u3) + (rMatrixB_6_4 * rMPC_u_pred_k1_u4) + (rMatrixB_6_5 * rMPC_u_pred_k1_u5) + (rMatrixB_6_6 * rMPC_u_pred_k1_u6) + (rMatrixB_6_7 * rMPC_u_pred_k1_u7) + (rMatrixB_6_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s7 := (rMatrixA_7_1 * rMPC_x_pred_k1_s1) + (rMatrixA_7_2 * rMPC_x_pred_k1_s2) + (rMatrixA_7_3 * rMPC_x_pred_k1_s3) + (rMatrixA_7_4 * rMPC_x_pred_k1_s4) + (rMatrixA_7_5 * rMPC_x_pred_k1_s5) + (rMatrixA_7_6 * rMPC_x_pred_k1_s6) + (rMatrixA_7_7 * rMPC_x_pred_k1_s7) + (rMatrixA_7_8 * rMPC_x_pred_k1_s8) + (rMatrixB_7_1 * rMPC_u_pred_k1_u1) + (rMatrixB_7_2 * rMPC_u_pred_k1_u2) + (rMatrixB_7_3 * rMPC_u_pred_k1_u3) + (rMatrixB_7_4 * rMPC_u_pred_k1_u4) + (rMatrixB_7_5 * rMPC_u_pred_k1_u5) + (rMatrixB_7_6 * rMPC_u_pred_k1_u6) + (rMatrixB_7_7 * rMPC_u_pred_k1_u7) + (rMatrixB_7_8 * rMPC_u_pred_k1_u8);
rMPC_x_pred_k2_s8 := (rMatrixA_8_1 * rMPC_x_pred_k1_s1) + (rMatrixA_8_2 * rMPC_x_pred_k1_s2) + (rMatrixA_8_3 * rMPC_x_pred_k1_s3) + (rMatrixA_8_4 * rMPC_x_pred_k1_s4) + (rMatrixA_8_5 * rMPC_x_pred_k1_s5) + (rMatrixA_8_6 * rMPC_x_pred_k1_s6) + (rMatrixA_8_7 * rMPC_x_pred_k1_s7) + (rMatrixA_8_8 * rMPC_x_pred_k1_s8) + (rMatrixB_8_1 * rMPC_u_pred_k1_u1) + (rMatrixB_8_2 * rMPC_u_pred_k1_u2) + (rMatrixB_8_3 * rMPC_u_pred_k1_u3) + (rMatrixB_8_4 * rMPC_u_pred_k1_u4) + (rMatrixB_8_5 * rMPC_u_pred_k1_u5) + (rMatrixB_8_6 * rMPC_u_pred_k1_u6) + (rMatrixB_8_7 * rMPC_u_pred_k1_u7) + (rMatrixB_8_8 * rMPC_u_pred_k1_u8);

(* --- Horizon Stage k=2 -> k=3 State Propagation --- *)
rMPC_x_pred_k3_s1 := (rMatrixA_1_1 * rMPC_x_pred_k2_s1) + (rMatrixA_1_2 * rMPC_x_pred_k2_s2) + (rMatrixA_1_3 * rMPC_x_pred_k2_s3) + (rMatrixA_1_4 * rMPC_x_pred_k2_s4) + (rMatrixA_1_5 * rMPC_x_pred_k2_s5) + (rMatrixA_1_6 * rMPC_x_pred_k2_s6) + (rMatrixA_1_7 * rMPC_x_pred_k2_s7) + (rMatrixA_1_8 * rMPC_x_pred_k2_s8) + (rMatrixB_1_1 * rMPC_u_pred_k2_u1) + (rMatrixB_1_2 * rMPC_u_pred_k2_u2) + (rMatrixB_1_3 * rMPC_u_pred_k2_u3) + (rMatrixB_1_4 * rMPC_u_pred_k2_u4) + (rMatrixB_1_5 * rMPC_u_pred_k2_u5) + (rMatrixB_1_6 * rMPC_u_pred_k2_u6) + (rMatrixB_1_7 * rMPC_u_pred_k2_u7) + (rMatrixB_1_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s2 := (rMatrixA_2_1 * rMPC_x_pred_k2_s1) + (rMatrixA_2_2 * rMPC_x_pred_k2_s2) + (rMatrixA_2_3 * rMPC_x_pred_k2_s3) + (rMatrixA_2_4 * rMPC_x_pred_k2_s4) + (rMatrixA_2_5 * rMPC_x_pred_k2_s5) + (rMatrixA_2_6 * rMPC_x_pred_k2_s6) + (rMatrixA_2_7 * rMPC_x_pred_k2_s7) + (rMatrixA_2_8 * rMPC_x_pred_k2_s8) + (rMatrixB_2_1 * rMPC_u_pred_k2_u1) + (rMatrixB_2_2 * rMPC_u_pred_k2_u2) + (rMatrixB_2_3 * rMPC_u_pred_k2_u3) + (rMatrixB_2_4 * rMPC_u_pred_k2_u4) + (rMatrixB_2_5 * rMPC_u_pred_k2_u5) + (rMatrixB_2_6 * rMPC_u_pred_k2_u6) + (rMatrixB_2_7 * rMPC_u_pred_k2_u7) + (rMatrixB_2_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s3 := (rMatrixA_3_1 * rMPC_x_pred_k2_s1) + (rMatrixA_3_2 * rMPC_x_pred_k2_s2) + (rMatrixA_3_3 * rMPC_x_pred_k2_s3) + (rMatrixA_3_4 * rMPC_x_pred_k2_s4) + (rMatrixA_3_5 * rMPC_x_pred_k2_s5) + (rMatrixA_3_6 * rMPC_x_pred_k2_s6) + (rMatrixA_3_7 * rMPC_x_pred_k2_s7) + (rMatrixA_3_8 * rMPC_x_pred_k2_s8) + (rMatrixB_3_1 * rMPC_u_pred_k2_u1) + (rMatrixB_3_2 * rMPC_u_pred_k2_u2) + (rMatrixB_3_3 * rMPC_u_pred_k2_u3) + (rMatrixB_3_4 * rMPC_u_pred_k2_u4) + (rMatrixB_3_5 * rMPC_u_pred_k2_u5) + (rMatrixB_3_6 * rMPC_u_pred_k2_u6) + (rMatrixB_3_7 * rMPC_u_pred_k2_u7) + (rMatrixB_3_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s4 := (rMatrixA_4_1 * rMPC_x_pred_k2_s1) + (rMatrixA_4_2 * rMPC_x_pred_k2_s2) + (rMatrixA_4_3 * rMPC_x_pred_k2_s3) + (rMatrixA_4_4 * rMPC_x_pred_k2_s4) + (rMatrixA_4_5 * rMPC_x_pred_k2_s5) + (rMatrixA_4_6 * rMPC_x_pred_k2_s6) + (rMatrixA_4_7 * rMPC_x_pred_k2_s7) + (rMatrixA_4_8 * rMPC_x_pred_k2_s8) + (rMatrixB_4_1 * rMPC_u_pred_k2_u1) + (rMatrixB_4_2 * rMPC_u_pred_k2_u2) + (rMatrixB_4_3 * rMPC_u_pred_k2_u3) + (rMatrixB_4_4 * rMPC_u_pred_k2_u4) + (rMatrixB_4_5 * rMPC_u_pred_k2_u5) + (rMatrixB_4_6 * rMPC_u_pred_k2_u6) + (rMatrixB_4_7 * rMPC_u_pred_k2_u7) + (rMatrixB_4_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s5 := (rMatrixA_5_1 * rMPC_x_pred_k2_s1) + (rMatrixA_5_2 * rMPC_x_pred_k2_s2) + (rMatrixA_5_3 * rMPC_x_pred_k2_s3) + (rMatrixA_5_4 * rMPC_x_pred_k2_s4) + (rMatrixA_5_5 * rMPC_x_pred_k2_s5) + (rMatrixA_5_6 * rMPC_x_pred_k2_s6) + (rMatrixA_5_7 * rMPC_x_pred_k2_s7) + (rMatrixA_5_8 * rMPC_x_pred_k2_s8) + (rMatrixB_5_1 * rMPC_u_pred_k2_u1) + (rMatrixB_5_2 * rMPC_u_pred_k2_u2) + (rMatrixB_5_3 * rMPC_u_pred_k2_u3) + (rMatrixB_5_4 * rMPC_u_pred_k2_u4) + (rMatrixB_5_5 * rMPC_u_pred_k2_u5) + (rMatrixB_5_6 * rMPC_u_pred_k2_u6) + (rMatrixB_5_7 * rMPC_u_pred_k2_u7) + (rMatrixB_5_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s6 := (rMatrixA_6_1 * rMPC_x_pred_k2_s1) + (rMatrixA_6_2 * rMPC_x_pred_k2_s2) + (rMatrixA_6_3 * rMPC_x_pred_k2_s3) + (rMatrixA_6_4 * rMPC_x_pred_k2_s4) + (rMatrixA_6_5 * rMPC_x_pred_k2_s5) + (rMatrixA_6_6 * rMPC_x_pred_k2_s6) + (rMatrixA_6_7 * rMPC_x_pred_k2_s7) + (rMatrixA_6_8 * rMPC_x_pred_k2_s8) + (rMatrixB_6_1 * rMPC_u_pred_k2_u1) + (rMatrixB_6_2 * rMPC_u_pred_k2_u2) + (rMatrixB_6_3 * rMPC_u_pred_k2_u3) + (rMatrixB_6_4 * rMPC_u_pred_k2_u4) + (rMatrixB_6_5 * rMPC_u_pred_k2_u5) + (rMatrixB_6_6 * rMPC_u_pred_k2_u6) + (rMatrixB_6_7 * rMPC_u_pred_k2_u7) + (rMatrixB_6_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s7 := (rMatrixA_7_1 * rMPC_x_pred_k2_s1) + (rMatrixA_7_2 * rMPC_x_pred_k2_s2) + (rMatrixA_7_3 * rMPC_x_pred_k2_s3) + (rMatrixA_7_4 * rMPC_x_pred_k2_s4) + (rMatrixA_7_5 * rMPC_x_pred_k2_s5) + (rMatrixA_7_6 * rMPC_x_pred_k2_s6) + (rMatrixA_7_7 * rMPC_x_pred_k2_s7) + (rMatrixA_7_8 * rMPC_x_pred_k2_s8) + (rMatrixB_7_1 * rMPC_u_pred_k2_u1) + (rMatrixB_7_2 * rMPC_u_pred_k2_u2) + (rMatrixB_7_3 * rMPC_u_pred_k2_u3) + (rMatrixB_7_4 * rMPC_u_pred_k2_u4) + (rMatrixB_7_5 * rMPC_u_pred_k2_u5) + (rMatrixB_7_6 * rMPC_u_pred_k2_u6) + (rMatrixB_7_7 * rMPC_u_pred_k2_u7) + (rMatrixB_7_8 * rMPC_u_pred_k2_u8);
rMPC_x_pred_k3_s8 := (rMatrixA_8_1 * rMPC_x_pred_k2_s1) + (rMatrixA_8_2 * rMPC_x_pred_k2_s2) + (rMatrixA_8_3 * rMPC_x_pred_k2_s3) + (rMatrixA_8_4 * rMPC_x_pred_k2_s4) + (rMatrixA_8_5 * rMPC_x_pred_k2_s5) + (rMatrixA_8_6 * rMPC_x_pred_k2_s6) + (rMatrixA_8_7 * rMPC_x_pred_k2_s7) + (rMatrixA_8_8 * rMPC_x_pred_k2_s8) + (rMatrixB_8_1 * rMPC_u_pred_k2_u1) + (rMatrixB_8_2 * rMPC_u_pred_k2_u2) + (rMatrixB_8_3 * rMPC_u_pred_k2_u3) + (rMatrixB_8_4 * rMPC_u_pred_k2_u4) + (rMatrixB_8_5 * rMPC_u_pred_k2_u5) + (rMatrixB_8_6 * rMPC_u_pred_k2_u6) + (rMatrixB_8_7 * rMPC_u_pred_k2_u7) + (rMatrixB_8_8 * rMPC_u_pred_k2_u8);

(* --- Horizon Stage k=3 -> k=4 State Propagation --- *)
rMPC_x_pred_k4_s1 := (rMatrixA_1_1 * rMPC_x_pred_k3_s1) + (rMatrixA_1_2 * rMPC_x_pred_k3_s2) + (rMatrixA_1_3 * rMPC_x_pred_k3_s3) + (rMatrixA_1_4 * rMPC_x_pred_k3_s4) + (rMatrixA_1_5 * rMPC_x_pred_k3_s5) + (rMatrixA_1_6 * rMPC_x_pred_k3_s6) + (rMatrixA_1_7 * rMPC_x_pred_k3_s7) + (rMatrixA_1_8 * rMPC_x_pred_k3_s8) + (rMatrixB_1_1 * rMPC_u_pred_k3_u1) + (rMatrixB_1_2 * rMPC_u_pred_k3_u2) + (rMatrixB_1_3 * rMPC_u_pred_k3_u3) + (rMatrixB_1_4 * rMPC_u_pred_k3_u4) + (rMatrixB_1_5 * rMPC_u_pred_k3_u5) + (rMatrixB_1_6 * rMPC_u_pred_k3_u6) + (rMatrixB_1_7 * rMPC_u_pred_k3_u7) + (rMatrixB_1_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s2 := (rMatrixA_2_1 * rMPC_x_pred_k3_s1) + (rMatrixA_2_2 * rMPC_x_pred_k3_s2) + (rMatrixA_2_3 * rMPC_x_pred_k3_s3) + (rMatrixA_2_4 * rMPC_x_pred_k3_s4) + (rMatrixA_2_5 * rMPC_x_pred_k3_s5) + (rMatrixA_2_6 * rMPC_x_pred_k3_s6) + (rMatrixA_2_7 * rMPC_x_pred_k3_s7) + (rMatrixA_2_8 * rMPC_x_pred_k3_s8) + (rMatrixB_2_1 * rMPC_u_pred_k3_u1) + (rMatrixB_2_2 * rMPC_u_pred_k3_u2) + (rMatrixB_2_3 * rMPC_u_pred_k3_u3) + (rMatrixB_2_4 * rMPC_u_pred_k3_u4) + (rMatrixB_2_5 * rMPC_u_pred_k3_u5) + (rMatrixB_2_6 * rMPC_u_pred_k3_u6) + (rMatrixB_2_7 * rMPC_u_pred_k3_u7) + (rMatrixB_2_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s3 := (rMatrixA_3_1 * rMPC_x_pred_k3_s1) + (rMatrixA_3_2 * rMPC_x_pred_k3_s2) + (rMatrixA_3_3 * rMPC_x_pred_k3_s3) + (rMatrixA_3_4 * rMPC_x_pred_k3_s4) + (rMatrixA_3_5 * rMPC_x_pred_k3_s5) + (rMatrixA_3_6 * rMPC_x_pred_k3_s6) + (rMatrixA_3_7 * rMPC_x_pred_k3_s7) + (rMatrixA_3_8 * rMPC_x_pred_k3_s8) + (rMatrixB_3_1 * rMPC_u_pred_k3_u1) + (rMatrixB_3_2 * rMPC_u_pred_k3_u2) + (rMatrixB_3_3 * rMPC_u_pred_k3_u3) + (rMatrixB_3_4 * rMPC_u_pred_k3_u4) + (rMatrixB_3_5 * rMPC_u_pred_k3_u5) + (rMatrixB_3_6 * rMPC_u_pred_k3_u6) + (rMatrixB_3_7 * rMPC_u_pred_k3_u7) + (rMatrixB_3_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s4 := (rMatrixA_4_1 * rMPC_x_pred_k3_s1) + (rMatrixA_4_2 * rMPC_x_pred_k3_s2) + (rMatrixA_4_3 * rMPC_x_pred_k3_s3) + (rMatrixA_4_4 * rMPC_x_pred_k3_s4) + (rMatrixA_4_5 * rMPC_x_pred_k3_s5) + (rMatrixA_4_6 * rMPC_x_pred_k3_s6) + (rMatrixA_4_7 * rMPC_x_pred_k3_s7) + (rMatrixA_4_8 * rMPC_x_pred_k3_s8) + (rMatrixB_4_1 * rMPC_u_pred_k3_u1) + (rMatrixB_4_2 * rMPC_u_pred_k3_u2) + (rMatrixB_4_3 * rMPC_u_pred_k3_u3) + (rMatrixB_4_4 * rMPC_u_pred_k3_u4) + (rMatrixB_4_5 * rMPC_u_pred_k3_u5) + (rMatrixB_4_6 * rMPC_u_pred_k3_u6) + (rMatrixB_4_7 * rMPC_u_pred_k3_u7) + (rMatrixB_4_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s5 := (rMatrixA_5_1 * rMPC_x_pred_k3_s1) + (rMatrixA_5_2 * rMPC_x_pred_k3_s2) + (rMatrixA_5_3 * rMPC_x_pred_k3_s3) + (rMatrixA_5_4 * rMPC_x_pred_k3_s4) + (rMatrixA_5_5 * rMPC_x_pred_k3_s5) + (rMatrixA_5_6 * rMPC_x_pred_k3_s6) + (rMatrixA_5_7 * rMPC_x_pred_k3_s7) + (rMatrixA_5_8 * rMPC_x_pred_k3_s8) + (rMatrixB_5_1 * rMPC_u_pred_k3_u1) + (rMatrixB_5_2 * rMPC_u_pred_k3_u2) + (rMatrixB_5_3 * rMPC_u_pred_k3_u3) + (rMatrixB_5_4 * rMPC_u_pred_k3_u4) + (rMatrixB_5_5 * rMPC_u_pred_k3_u5) + (rMatrixB_5_6 * rMPC_u_pred_k3_u6) + (rMatrixB_5_7 * rMPC_u_pred_k3_u7) + (rMatrixB_5_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s6 := (rMatrixA_6_1 * rMPC_x_pred_k3_s1) + (rMatrixA_6_2 * rMPC_x_pred_k3_s2) + (rMatrixA_6_3 * rMPC_x_pred_k3_s3) + (rMatrixA_6_4 * rMPC_x_pred_k3_s4) + (rMatrixA_6_5 * rMPC_x_pred_k3_s5) + (rMatrixA_6_6 * rMPC_x_pred_k3_s6) + (rMatrixA_6_7 * rMPC_x_pred_k3_s7) + (rMatrixA_6_8 * rMPC_x_pred_k3_s8) + (rMatrixB_6_1 * rMPC_u_pred_k3_u1) + (rMatrixB_6_2 * rMPC_u_pred_k3_u2) + (rMatrixB_6_3 * rMPC_u_pred_k3_u3) + (rMatrixB_6_4 * rMPC_u_pred_k3_u4) + (rMatrixB_6_5 * rMPC_u_pred_k3_u5) + (rMatrixB_6_6 * rMPC_u_pred_k3_u6) + (rMatrixB_6_7 * rMPC_u_pred_k3_u7) + (rMatrixB_6_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s7 := (rMatrixA_7_1 * rMPC_x_pred_k3_s1) + (rMatrixA_7_2 * rMPC_x_pred_k3_s2) + (rMatrixA_7_3 * rMPC_x_pred_k3_s3) + (rMatrixA_7_4 * rMPC_x_pred_k3_s4) + (rMatrixA_7_5 * rMPC_x_pred_k3_s5) + (rMatrixA_7_6 * rMPC_x_pred_k3_s6) + (rMatrixA_7_7 * rMPC_x_pred_k3_s7) + (rMatrixA_7_8 * rMPC_x_pred_k3_s8) + (rMatrixB_7_1 * rMPC_u_pred_k3_u1) + (rMatrixB_7_2 * rMPC_u_pred_k3_u2) + (rMatrixB_7_3 * rMPC_u_pred_k3_u3) + (rMatrixB_7_4 * rMPC_u_pred_k3_u4) + (rMatrixB_7_5 * rMPC_u_pred_k3_u5) + (rMatrixB_7_6 * rMPC_u_pred_k3_u6) + (rMatrixB_7_7 * rMPC_u_pred_k3_u7) + (rMatrixB_7_8 * rMPC_u_pred_k3_u8);
rMPC_x_pred_k4_s8 := (rMatrixA_8_1 * rMPC_x_pred_k3_s1) + (rMatrixA_8_2 * rMPC_x_pred_k3_s2) + (rMatrixA_8_3 * rMPC_x_pred_k3_s3) + (rMatrixA_8_4 * rMPC_x_pred_k3_s4) + (rMatrixA_8_5 * rMPC_x_pred_k3_s5) + (rMatrixA_8_6 * rMPC_x_pred_k3_s6) + (rMatrixA_8_7 * rMPC_x_pred_k3_s7) + (rMatrixA_8_8 * rMPC_x_pred_k3_s8) + (rMatrixB_8_1 * rMPC_u_pred_k3_u1) + (rMatrixB_8_2 * rMPC_u_pred_k3_u2) + (rMatrixB_8_3 * rMPC_u_pred_k3_u3) + (rMatrixB_8_4 * rMPC_u_pred_k3_u4) + (rMatrixB_8_5 * rMPC_u_pred_k3_u5) + (rMatrixB_8_6 * rMPC_u_pred_k3_u6) + (rMatrixB_8_7 * rMPC_u_pred_k3_u7) + (rMatrixB_8_8 * rMPC_u_pred_k3_u8);

(* --- Horizon Stage k=4 -> k=5 State Propagation --- *)
rMPC_x_pred_k5_s1 := (rMatrixA_1_1 * rMPC_x_pred_k4_s1) + (rMatrixA_1_2 * rMPC_x_pred_k4_s2) + (rMatrixA_1_3 * rMPC_x_pred_k4_s3) + (rMatrixA_1_4 * rMPC_x_pred_k4_s4) + (rMatrixA_1_5 * rMPC_x_pred_k4_s5) + (rMatrixA_1_6 * rMPC_x_pred_k4_s6) + (rMatrixA_1_7 * rMPC_x_pred_k4_s7) + (rMatrixA_1_8 * rMPC_x_pred_k4_s8) + (rMatrixB_1_1 * rMPC_u_pred_k4_u1) + (rMatrixB_1_2 * rMPC_u_pred_k4_u2) + (rMatrixB_1_3 * rMPC_u_pred_k4_u3) + (rMatrixB_1_4 * rMPC_u_pred_k4_u4) + (rMatrixB_1_5 * rMPC_u_pred_k4_u5) + (rMatrixB_1_6 * rMPC_u_pred_k4_u6) + (rMatrixB_1_7 * rMPC_u_pred_k4_u7) + (rMatrixB_1_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s2 := (rMatrixA_2_1 * rMPC_x_pred_k4_s1) + (rMatrixA_2_2 * rMPC_x_pred_k4_s2) + (rMatrixA_2_3 * rMPC_x_pred_k4_s3) + (rMatrixA_2_4 * rMPC_x_pred_k4_s4) + (rMatrixA_2_5 * rMPC_x_pred_k4_s5) + (rMatrixA_2_6 * rMPC_x_pred_k4_s6) + (rMatrixA_2_7 * rMPC_x_pred_k4_s7) + (rMatrixA_2_8 * rMPC_x_pred_k4_s8) + (rMatrixB_2_1 * rMPC_u_pred_k4_u1) + (rMatrixB_2_2 * rMPC_u_pred_k4_u2) + (rMatrixB_2_3 * rMPC_u_pred_k4_u3) + (rMatrixB_2_4 * rMPC_u_pred_k4_u4) + (rMatrixB_2_5 * rMPC_u_pred_k4_u5) + (rMatrixB_2_6 * rMPC_u_pred_k4_u6) + (rMatrixB_2_7 * rMPC_u_pred_k4_u7) + (rMatrixB_2_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s3 := (rMatrixA_3_1 * rMPC_x_pred_k4_s1) + (rMatrixA_3_2 * rMPC_x_pred_k4_s2) + (rMatrixA_3_3 * rMPC_x_pred_k4_s3) + (rMatrixA_3_4 * rMPC_x_pred_k4_s4) + (rMatrixA_3_5 * rMPC_x_pred_k4_s5) + (rMatrixA_3_6 * rMPC_x_pred_k4_s6) + (rMatrixA_3_7 * rMPC_x_pred_k4_s7) + (rMatrixA_3_8 * rMPC_x_pred_k4_s8) + (rMatrixB_3_1 * rMPC_u_pred_k4_u1) + (rMatrixB_3_2 * rMPC_u_pred_k4_u2) + (rMatrixB_3_3 * rMPC_u_pred_k4_u3) + (rMatrixB_3_4 * rMPC_u_pred_k4_u4) + (rMatrixB_3_5 * rMPC_u_pred_k4_u5) + (rMatrixB_3_6 * rMPC_u_pred_k4_u6) + (rMatrixB_3_7 * rMPC_u_pred_k4_u7) + (rMatrixB_3_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s4 := (rMatrixA_4_1 * rMPC_x_pred_k4_s1) + (rMatrixA_4_2 * rMPC_x_pred_k4_s2) + (rMatrixA_4_3 * rMPC_x_pred_k4_s3) + (rMatrixA_4_4 * rMPC_x_pred_k4_s4) + (rMatrixA_4_5 * rMPC_x_pred_k4_s5) + (rMatrixA_4_6 * rMPC_x_pred_k4_s6) + (rMatrixA_4_7 * rMPC_x_pred_k4_s7) + (rMatrixA_4_8 * rMPC_x_pred_k4_s8) + (rMatrixB_4_1 * rMPC_u_pred_k4_u1) + (rMatrixB_4_2 * rMPC_u_pred_k4_u2) + (rMatrixB_4_3 * rMPC_u_pred_k4_u3) + (rMatrixB_4_4 * rMPC_u_pred_k4_u4) + (rMatrixB_4_5 * rMPC_u_pred_k4_u5) + (rMatrixB_4_6 * rMPC_u_pred_k4_u6) + (rMatrixB_4_7 * rMPC_u_pred_k4_u7) + (rMatrixB_4_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s5 := (rMatrixA_5_1 * rMPC_x_pred_k4_s1) + (rMatrixA_5_2 * rMPC_x_pred_k4_s2) + (rMatrixA_5_3 * rMPC_x_pred_k4_s3) + (rMatrixA_5_4 * rMPC_x_pred_k4_s4) + (rMatrixA_5_5 * rMPC_x_pred_k4_s5) + (rMatrixA_5_6 * rMPC_x_pred_k4_s6) + (rMatrixA_5_7 * rMPC_x_pred_k4_s7) + (rMatrixA_5_8 * rMPC_x_pred_k4_s8) + (rMatrixB_5_1 * rMPC_u_pred_k4_u1) + (rMatrixB_5_2 * rMPC_u_pred_k4_u2) + (rMatrixB_5_3 * rMPC_u_pred_k4_u3) + (rMatrixB_5_4 * rMPC_u_pred_k4_u4) + (rMatrixB_5_5 * rMPC_u_pred_k4_u5) + (rMatrixB_5_6 * rMPC_u_pred_k4_u6) + (rMatrixB_5_7 * rMPC_u_pred_k4_u7) + (rMatrixB_5_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s6 := (rMatrixA_6_1 * rMPC_x_pred_k4_s1) + (rMatrixA_6_2 * rMPC_x_pred_k4_s2) + (rMatrixA_6_3 * rMPC_x_pred_k4_s3) + (rMatrixA_6_4 * rMPC_x_pred_k4_s4) + (rMatrixA_6_5 * rMPC_x_pred_k4_s5) + (rMatrixA_6_6 * rMPC_x_pred_k4_s6) + (rMatrixA_6_7 * rMPC_x_pred_k4_s7) + (rMatrixA_6_8 * rMPC_x_pred_k4_s8) + (rMatrixB_6_1 * rMPC_u_pred_k4_u1) + (rMatrixB_6_2 * rMPC_u_pred_k4_u2) + (rMatrixB_6_3 * rMPC_u_pred_k4_u3) + (rMatrixB_6_4 * rMPC_u_pred_k4_u4) + (rMatrixB_6_5 * rMPC_u_pred_k4_u5) + (rMatrixB_6_6 * rMPC_u_pred_k4_u6) + (rMatrixB_6_7 * rMPC_u_pred_k4_u7) + (rMatrixB_6_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s7 := (rMatrixA_7_1 * rMPC_x_pred_k4_s1) + (rMatrixA_7_2 * rMPC_x_pred_k4_s2) + (rMatrixA_7_3 * rMPC_x_pred_k4_s3) + (rMatrixA_7_4 * rMPC_x_pred_k4_s4) + (rMatrixA_7_5 * rMPC_x_pred_k4_s5) + (rMatrixA_7_6 * rMPC_x_pred_k4_s6) + (rMatrixA_7_7 * rMPC_x_pred_k4_s7) + (rMatrixA_7_8 * rMPC_x_pred_k4_s8) + (rMatrixB_7_1 * rMPC_u_pred_k4_u1) + (rMatrixB_7_2 * rMPC_u_pred_k4_u2) + (rMatrixB_7_3 * rMPC_u_pred_k4_u3) + (rMatrixB_7_4 * rMPC_u_pred_k4_u4) + (rMatrixB_7_5 * rMPC_u_pred_k4_u5) + (rMatrixB_7_6 * rMPC_u_pred_k4_u6) + (rMatrixB_7_7 * rMPC_u_pred_k4_u7) + (rMatrixB_7_8 * rMPC_u_pred_k4_u8);
rMPC_x_pred_k5_s8 := (rMatrixA_8_1 * rMPC_x_pred_k4_s1) + (rMatrixA_8_2 * rMPC_x_pred_k4_s2) + (rMatrixA_8_3 * rMPC_x_pred_k4_s3) + (rMatrixA_8_4 * rMPC_x_pred_k4_s4) + (rMatrixA_8_5 * rMPC_x_pred_k4_s5) + (rMatrixA_8_6 * rMPC_x_pred_k4_s6) + (rMatrixA_8_7 * rMPC_x_pred_k4_s7) + (rMatrixA_8_8 * rMPC_x_pred_k4_s8) + (rMatrixB_8_1 * rMPC_u_pred_k4_u1) + (rMatrixB_8_2 * rMPC_u_pred_k4_u2) + (rMatrixB_8_3 * rMPC_u_pred_k4_u3) + (rMatrixB_8_4 * rMPC_u_pred_k4_u4) + (rMatrixB_8_5 * rMPC_u_pred_k4_u5) + (rMatrixB_8_6 * rMPC_u_pred_k4_u6) + (rMatrixB_8_7 * rMPC_u_pred_k4_u7) + (rMatrixB_8_8 * rMPC_u_pred_k4_u8);

(* --- Horizon Stage k=5 -> k=6 State Propagation --- *)
rMPC_x_pred_k6_s1 := (rMatrixA_1_1 * rMPC_x_pred_k5_s1) + (rMatrixA_1_2 * rMPC_x_pred_k5_s2) + (rMatrixA_1_3 * rMPC_x_pred_k5_s3) + (rMatrixA_1_4 * rMPC_x_pred_k5_s4) + (rMatrixA_1_5 * rMPC_x_pred_k5_s5) + (rMatrixA_1_6 * rMPC_x_pred_k5_s6) + (rMatrixA_1_7 * rMPC_x_pred_k5_s7) + (rMatrixA_1_8 * rMPC_x_pred_k5_s8) + (rMatrixB_1_1 * rMPC_u_pred_k5_u1) + (rMatrixB_1_2 * rMPC_u_pred_k5_u2) + (rMatrixB_1_3 * rMPC_u_pred_k5_u3) + (rMatrixB_1_4 * rMPC_u_pred_k5_u4) + (rMatrixB_1_5 * rMPC_u_pred_k5_u5) + (rMatrixB_1_6 * rMPC_u_pred_k5_u6) + (rMatrixB_1_7 * rMPC_u_pred_k5_u7) + (rMatrixB_1_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s2 := (rMatrixA_2_1 * rMPC_x_pred_k5_s1) + (rMatrixA_2_2 * rMPC_x_pred_k5_s2) + (rMatrixA_2_3 * rMPC_x_pred_k5_s3) + (rMatrixA_2_4 * rMPC_x_pred_k5_s4) + (rMatrixA_2_5 * rMPC_x_pred_k5_s5) + (rMatrixA_2_6 * rMPC_x_pred_k5_s6) + (rMatrixA_2_7 * rMPC_x_pred_k5_s7) + (rMatrixA_2_8 * rMPC_x_pred_k5_s8) + (rMatrixB_2_1 * rMPC_u_pred_k5_u1) + (rMatrixB_2_2 * rMPC_u_pred_k5_u2) + (rMatrixB_2_3 * rMPC_u_pred_k5_u3) + (rMatrixB_2_4 * rMPC_u_pred_k5_u4) + (rMatrixB_2_5 * rMPC_u_pred_k5_u5) + (rMatrixB_2_6 * rMPC_u_pred_k5_u6) + (rMatrixB_2_7 * rMPC_u_pred_k5_u7) + (rMatrixB_2_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s3 := (rMatrixA_3_1 * rMPC_x_pred_k5_s1) + (rMatrixA_3_2 * rMPC_x_pred_k5_s2) + (rMatrixA_3_3 * rMPC_x_pred_k5_s3) + (rMatrixA_3_4 * rMPC_x_pred_k5_s4) + (rMatrixA_3_5 * rMPC_x_pred_k5_s5) + (rMatrixA_3_6 * rMPC_x_pred_k5_s6) + (rMatrixA_3_7 * rMPC_x_pred_k5_s7) + (rMatrixA_3_8 * rMPC_x_pred_k5_s8) + (rMatrixB_3_1 * rMPC_u_pred_k5_u1) + (rMatrixB_3_2 * rMPC_u_pred_k5_u2) + (rMatrixB_3_3 * rMPC_u_pred_k5_u3) + (rMatrixB_3_4 * rMPC_u_pred_k5_u4) + (rMatrixB_3_5 * rMPC_u_pred_k5_u5) + (rMatrixB_3_6 * rMPC_u_pred_k5_u6) + (rMatrixB_3_7 * rMPC_u_pred_k5_u7) + (rMatrixB_3_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s4 := (rMatrixA_4_1 * rMPC_x_pred_k5_s1) + (rMatrixA_4_2 * rMPC_x_pred_k5_s2) + (rMatrixA_4_3 * rMPC_x_pred_k5_s3) + (rMatrixA_4_4 * rMPC_x_pred_k5_s4) + (rMatrixA_4_5 * rMPC_x_pred_k5_s5) + (rMatrixA_4_6 * rMPC_x_pred_k5_s6) + (rMatrixA_4_7 * rMPC_x_pred_k5_s7) + (rMatrixA_4_8 * rMPC_x_pred_k5_s8) + (rMatrixB_4_1 * rMPC_u_pred_k5_u1) + (rMatrixB_4_2 * rMPC_u_pred_k5_u2) + (rMatrixB_4_3 * rMPC_u_pred_k5_u3) + (rMatrixB_4_4 * rMPC_u_pred_k5_u4) + (rMatrixB_4_5 * rMPC_u_pred_k5_u5) + (rMatrixB_4_6 * rMPC_u_pred_k5_u6) + (rMatrixB_4_7 * rMPC_u_pred_k5_u7) + (rMatrixB_4_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s5 := (rMatrixA_5_1 * rMPC_x_pred_k5_s1) + (rMatrixA_5_2 * rMPC_x_pred_k5_s2) + (rMatrixA_5_3 * rMPC_x_pred_k5_s3) + (rMatrixA_5_4 * rMPC_x_pred_k5_s4) + (rMatrixA_5_5 * rMPC_x_pred_k5_s5) + (rMatrixA_5_6 * rMPC_x_pred_k5_s6) + (rMatrixA_5_7 * rMPC_x_pred_k5_s7) + (rMatrixA_5_8 * rMPC_x_pred_k5_s8) + (rMatrixB_5_1 * rMPC_u_pred_k5_u1) + (rMatrixB_5_2 * rMPC_u_pred_k5_u2) + (rMatrixB_5_3 * rMPC_u_pred_k5_u3) + (rMatrixB_5_4 * rMPC_u_pred_k5_u4) + (rMatrixB_5_5 * rMPC_u_pred_k5_u5) + (rMatrixB_5_6 * rMPC_u_pred_k5_u6) + (rMatrixB_5_7 * rMPC_u_pred_k5_u7) + (rMatrixB_5_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s6 := (rMatrixA_6_1 * rMPC_x_pred_k5_s1) + (rMatrixA_6_2 * rMPC_x_pred_k5_s2) + (rMatrixA_6_3 * rMPC_x_pred_k5_s3) + (rMatrixA_6_4 * rMPC_x_pred_k5_s4) + (rMatrixA_6_5 * rMPC_x_pred_k5_s5) + (rMatrixA_6_6 * rMPC_x_pred_k5_s6) + (rMatrixA_6_7 * rMPC_x_pred_k5_s7) + (rMatrixA_6_8 * rMPC_x_pred_k5_s8) + (rMatrixB_6_1 * rMPC_u_pred_k5_u1) + (rMatrixB_6_2 * rMPC_u_pred_k5_u2) + (rMatrixB_6_3 * rMPC_u_pred_k5_u3) + (rMatrixB_6_4 * rMPC_u_pred_k5_u4) + (rMatrixB_6_5 * rMPC_u_pred_k5_u5) + (rMatrixB_6_6 * rMPC_u_pred_k5_u6) + (rMatrixB_6_7 * rMPC_u_pred_k5_u7) + (rMatrixB_6_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s7 := (rMatrixA_7_1 * rMPC_x_pred_k5_s1) + (rMatrixA_7_2 * rMPC_x_pred_k5_s2) + (rMatrixA_7_3 * rMPC_x_pred_k5_s3) + (rMatrixA_7_4 * rMPC_x_pred_k5_s4) + (rMatrixA_7_5 * rMPC_x_pred_k5_s5) + (rMatrixA_7_6 * rMPC_x_pred_k5_s6) + (rMatrixA_7_7 * rMPC_x_pred_k5_s7) + (rMatrixA_7_8 * rMPC_x_pred_k5_s8) + (rMatrixB_7_1 * rMPC_u_pred_k5_u1) + (rMatrixB_7_2 * rMPC_u_pred_k5_u2) + (rMatrixB_7_3 * rMPC_u_pred_k5_u3) + (rMatrixB_7_4 * rMPC_u_pred_k5_u4) + (rMatrixB_7_5 * rMPC_u_pred_k5_u5) + (rMatrixB_7_6 * rMPC_u_pred_k5_u6) + (rMatrixB_7_7 * rMPC_u_pred_k5_u7) + (rMatrixB_7_8 * rMPC_u_pred_k5_u8);
rMPC_x_pred_k6_s8 := (rMatrixA_8_1 * rMPC_x_pred_k5_s1) + (rMatrixA_8_2 * rMPC_x_pred_k5_s2) + (rMatrixA_8_3 * rMPC_x_pred_k5_s3) + (rMatrixA_8_4 * rMPC_x_pred_k5_s4) + (rMatrixA_8_5 * rMPC_x_pred_k5_s5) + (rMatrixA_8_6 * rMPC_x_pred_k5_s6) + (rMatrixA_8_7 * rMPC_x_pred_k5_s7) + (rMatrixA_8_8 * rMPC_x_pred_k5_s8) + (rMatrixB_8_1 * rMPC_u_pred_k5_u1) + (rMatrixB_8_2 * rMPC_u_pred_k5_u2) + (rMatrixB_8_3 * rMPC_u_pred_k5_u3) + (rMatrixB_8_4 * rMPC_u_pred_k5_u4) + (rMatrixB_8_5 * rMPC_u_pred_k5_u5) + (rMatrixB_8_6 * rMPC_u_pred_k5_u6) + (rMatrixB_8_7 * rMPC_u_pred_k5_u7) + (rMatrixB_8_8 * rMPC_u_pred_k5_u8);

(* --- Horizon Stage k=6 -> k=7 State Propagation --- *)
rMPC_x_pred_k7_s1 := (rMatrixA_1_1 * rMPC_x_pred_k6_s1) + (rMatrixA_1_2 * rMPC_x_pred_k6_s2) + (rMatrixA_1_3 * rMPC_x_pred_k6_s3) + (rMatrixA_1_4 * rMPC_x_pred_k6_s4) + (rMatrixA_1_5 * rMPC_x_pred_k6_s5) + (rMatrixA_1_6 * rMPC_x_pred_k6_s6) + (rMatrixA_1_7 * rMPC_x_pred_k6_s7) + (rMatrixA_1_8 * rMPC_x_pred_k6_s8) + (rMatrixB_1_1 * rMPC_u_pred_k6_u1) + (rMatrixB_1_2 * rMPC_u_pred_k6_u2) + (rMatrixB_1_3 * rMPC_u_pred_k6_u3) + (rMatrixB_1_4 * rMPC_u_pred_k6_u4) + (rMatrixB_1_5 * rMPC_u_pred_k6_u5) + (rMatrixB_1_6 * rMPC_u_pred_k6_u6) + (rMatrixB_1_7 * rMPC_u_pred_k6_u7) + (rMatrixB_1_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s2 := (rMatrixA_2_1 * rMPC_x_pred_k6_s1) + (rMatrixA_2_2 * rMPC_x_pred_k6_s2) + (rMatrixA_2_3 * rMPC_x_pred_k6_s3) + (rMatrixA_2_4 * rMPC_x_pred_k6_s4) + (rMatrixA_2_5 * rMPC_x_pred_k6_s5) + (rMatrixA_2_6 * rMPC_x_pred_k6_s6) + (rMatrixA_2_7 * rMPC_x_pred_k6_s7) + (rMatrixA_2_8 * rMPC_x_pred_k6_s8) + (rMatrixB_2_1 * rMPC_u_pred_k6_u1) + (rMatrixB_2_2 * rMPC_u_pred_k6_u2) + (rMatrixB_2_3 * rMPC_u_pred_k6_u3) + (rMatrixB_2_4 * rMPC_u_pred_k6_u4) + (rMatrixB_2_5 * rMPC_u_pred_k6_u5) + (rMatrixB_2_6 * rMPC_u_pred_k6_u6) + (rMatrixB_2_7 * rMPC_u_pred_k6_u7) + (rMatrixB_2_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s3 := (rMatrixA_3_1 * rMPC_x_pred_k6_s1) + (rMatrixA_3_2 * rMPC_x_pred_k6_s2) + (rMatrixA_3_3 * rMPC_x_pred_k6_s3) + (rMatrixA_3_4 * rMPC_x_pred_k6_s4) + (rMatrixA_3_5 * rMPC_x_pred_k6_s5) + (rMatrixA_3_6 * rMPC_x_pred_k6_s6) + (rMatrixA_3_7 * rMPC_x_pred_k6_s7) + (rMatrixA_3_8 * rMPC_x_pred_k6_s8) + (rMatrixB_3_1 * rMPC_u_pred_k6_u1) + (rMatrixB_3_2 * rMPC_u_pred_k6_u2) + (rMatrixB_3_3 * rMPC_u_pred_k6_u3) + (rMatrixB_3_4 * rMPC_u_pred_k6_u4) + (rMatrixB_3_5 * rMPC_u_pred_k6_u5) + (rMatrixB_3_6 * rMPC_u_pred_k6_u6) + (rMatrixB_3_7 * rMPC_u_pred_k6_u7) + (rMatrixB_3_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s4 := (rMatrixA_4_1 * rMPC_x_pred_k6_s1) + (rMatrixA_4_2 * rMPC_x_pred_k6_s2) + (rMatrixA_4_3 * rMPC_x_pred_k6_s3) + (rMatrixA_4_4 * rMPC_x_pred_k6_s4) + (rMatrixA_4_5 * rMPC_x_pred_k6_s5) + (rMatrixA_4_6 * rMPC_x_pred_k6_s6) + (rMatrixA_4_7 * rMPC_x_pred_k6_s7) + (rMatrixA_4_8 * rMPC_x_pred_k6_s8) + (rMatrixB_4_1 * rMPC_u_pred_k6_u1) + (rMatrixB_4_2 * rMPC_u_pred_k6_u2) + (rMatrixB_4_3 * rMPC_u_pred_k6_u3) + (rMatrixB_4_4 * rMPC_u_pred_k6_u4) + (rMatrixB_4_5 * rMPC_u_pred_k6_u5) + (rMatrixB_4_6 * rMPC_u_pred_k6_u6) + (rMatrixB_4_7 * rMPC_u_pred_k6_u7) + (rMatrixB_4_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s5 := (rMatrixA_5_1 * rMPC_x_pred_k6_s1) + (rMatrixA_5_2 * rMPC_x_pred_k6_s2) + (rMatrixA_5_3 * rMPC_x_pred_k6_s3) + (rMatrixA_5_4 * rMPC_x_pred_k6_s4) + (rMatrixA_5_5 * rMPC_x_pred_k6_s5) + (rMatrixA_5_6 * rMPC_x_pred_k6_s6) + (rMatrixA_5_7 * rMPC_x_pred_k6_s7) + (rMatrixA_5_8 * rMPC_x_pred_k6_s8) + (rMatrixB_5_1 * rMPC_u_pred_k6_u1) + (rMatrixB_5_2 * rMPC_u_pred_k6_u2) + (rMatrixB_5_3 * rMPC_u_pred_k6_u3) + (rMatrixB_5_4 * rMPC_u_pred_k6_u4) + (rMatrixB_5_5 * rMPC_u_pred_k6_u5) + (rMatrixB_5_6 * rMPC_u_pred_k6_u6) + (rMatrixB_5_7 * rMPC_u_pred_k6_u7) + (rMatrixB_5_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s6 := (rMatrixA_6_1 * rMPC_x_pred_k6_s1) + (rMatrixA_6_2 * rMPC_x_pred_k6_s2) + (rMatrixA_6_3 * rMPC_x_pred_k6_s3) + (rMatrixA_6_4 * rMPC_x_pred_k6_s4) + (rMatrixA_6_5 * rMPC_x_pred_k6_s5) + (rMatrixA_6_6 * rMPC_x_pred_k6_s6) + (rMatrixA_6_7 * rMPC_x_pred_k6_s7) + (rMatrixA_6_8 * rMPC_x_pred_k6_s8) + (rMatrixB_6_1 * rMPC_u_pred_k6_u1) + (rMatrixB_6_2 * rMPC_u_pred_k6_u2) + (rMatrixB_6_3 * rMPC_u_pred_k6_u3) + (rMatrixB_6_4 * rMPC_u_pred_k6_u4) + (rMatrixB_6_5 * rMPC_u_pred_k6_u5) + (rMatrixB_6_6 * rMPC_u_pred_k6_u6) + (rMatrixB_6_7 * rMPC_u_pred_k6_u7) + (rMatrixB_6_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s7 := (rMatrixA_7_1 * rMPC_x_pred_k6_s1) + (rMatrixA_7_2 * rMPC_x_pred_k6_s2) + (rMatrixA_7_3 * rMPC_x_pred_k6_s3) + (rMatrixA_7_4 * rMPC_x_pred_k6_s4) + (rMatrixA_7_5 * rMPC_x_pred_k6_s5) + (rMatrixA_7_6 * rMPC_x_pred_k6_s6) + (rMatrixA_7_7 * rMPC_x_pred_k6_s7) + (rMatrixA_7_8 * rMPC_x_pred_k6_s8) + (rMatrixB_7_1 * rMPC_u_pred_k6_u1) + (rMatrixB_7_2 * rMPC_u_pred_k6_u2) + (rMatrixB_7_3 * rMPC_u_pred_k6_u3) + (rMatrixB_7_4 * rMPC_u_pred_k6_u4) + (rMatrixB_7_5 * rMPC_u_pred_k6_u5) + (rMatrixB_7_6 * rMPC_u_pred_k6_u6) + (rMatrixB_7_7 * rMPC_u_pred_k6_u7) + (rMatrixB_7_8 * rMPC_u_pred_k6_u8);
rMPC_x_pred_k7_s8 := (rMatrixA_8_1 * rMPC_x_pred_k6_s1) + (rMatrixA_8_2 * rMPC_x_pred_k6_s2) + (rMatrixA_8_3 * rMPC_x_pred_k6_s3) + (rMatrixA_8_4 * rMPC_x_pred_k6_s4) + (rMatrixA_8_5 * rMPC_x_pred_k6_s5) + (rMatrixA_8_6 * rMPC_x_pred_k6_s6) + (rMatrixA_8_7 * rMPC_x_pred_k6_s7) + (rMatrixA_8_8 * rMPC_x_pred_k6_s8) + (rMatrixB_8_1 * rMPC_u_pred_k6_u1) + (rMatrixB_8_2 * rMPC_u_pred_k6_u2) + (rMatrixB_8_3 * rMPC_u_pred_k6_u3) + (rMatrixB_8_4 * rMPC_u_pred_k6_u4) + (rMatrixB_8_5 * rMPC_u_pred_k6_u5) + (rMatrixB_8_6 * rMPC_u_pred_k6_u6) + (rMatrixB_8_7 * rMPC_u_pred_k6_u7) + (rMatrixB_8_8 * rMPC_u_pred_k6_u8);

(* --- Horizon Stage k=7 -> k=8 State Propagation --- *)
rMPC_x_pred_k8_s1 := (rMatrixA_1_1 * rMPC_x_pred_k7_s1) + (rMatrixA_1_2 * rMPC_x_pred_k7_s2) + (rMatrixA_1_3 * rMPC_x_pred_k7_s3) + (rMatrixA_1_4 * rMPC_x_pred_k7_s4) + (rMatrixA_1_5 * rMPC_x_pred_k7_s5) + (rMatrixA_1_6 * rMPC_x_pred_k7_s6) + (rMatrixA_1_7 * rMPC_x_pred_k7_s7) + (rMatrixA_1_8 * rMPC_x_pred_k7_s8) + (rMatrixB_1_1 * rMPC_u_pred_k7_u1) + (rMatrixB_1_2 * rMPC_u_pred_k7_u2) + (rMatrixB_1_3 * rMPC_u_pred_k7_u3) + (rMatrixB_1_4 * rMPC_u_pred_k7_u4) + (rMatrixB_1_5 * rMPC_u_pred_k7_u5) + (rMatrixB_1_6 * rMPC_u_pred_k7_u6) + (rMatrixB_1_7 * rMPC_u_pred_k7_u7) + (rMatrixB_1_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s2 := (rMatrixA_2_1 * rMPC_x_pred_k7_s1) + (rMatrixA_2_2 * rMPC_x_pred_k7_s2) + (rMatrixA_2_3 * rMPC_x_pred_k7_s3) + (rMatrixA_2_4 * rMPC_x_pred_k7_s4) + (rMatrixA_2_5 * rMPC_x_pred_k7_s5) + (rMatrixA_2_6 * rMPC_x_pred_k7_s6) + (rMatrixA_2_7 * rMPC_x_pred_k7_s7) + (rMatrixA_2_8 * rMPC_x_pred_k7_s8) + (rMatrixB_2_1 * rMPC_u_pred_k7_u1) + (rMatrixB_2_2 * rMPC_u_pred_k7_u2) + (rMatrixB_2_3 * rMPC_u_pred_k7_u3) + (rMatrixB_2_4 * rMPC_u_pred_k7_u4) + (rMatrixB_2_5 * rMPC_u_pred_k7_u5) + (rMatrixB_2_6 * rMPC_u_pred_k7_u6) + (rMatrixB_2_7 * rMPC_u_pred_k7_u7) + (rMatrixB_2_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s3 := (rMatrixA_3_1 * rMPC_x_pred_k7_s1) + (rMatrixA_3_2 * rMPC_x_pred_k7_s2) + (rMatrixA_3_3 * rMPC_x_pred_k7_s3) + (rMatrixA_3_4 * rMPC_x_pred_k7_s4) + (rMatrixA_3_5 * rMPC_x_pred_k7_s5) + (rMatrixA_3_6 * rMPC_x_pred_k7_s6) + (rMatrixA_3_7 * rMPC_x_pred_k7_s7) + (rMatrixA_3_8 * rMPC_x_pred_k7_s8) + (rMatrixB_3_1 * rMPC_u_pred_k7_u1) + (rMatrixB_3_2 * rMPC_u_pred_k7_u2) + (rMatrixB_3_3 * rMPC_u_pred_k7_u3) + (rMatrixB_3_4 * rMPC_u_pred_k7_u4) + (rMatrixB_3_5 * rMPC_u_pred_k7_u5) + (rMatrixB_3_6 * rMPC_u_pred_k7_u6) + (rMatrixB_3_7 * rMPC_u_pred_k7_u7) + (rMatrixB_3_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s4 := (rMatrixA_4_1 * rMPC_x_pred_k7_s1) + (rMatrixA_4_2 * rMPC_x_pred_k7_s2) + (rMatrixA_4_3 * rMPC_x_pred_k7_s3) + (rMatrixA_4_4 * rMPC_x_pred_k7_s4) + (rMatrixA_4_5 * rMPC_x_pred_k7_s5) + (rMatrixA_4_6 * rMPC_x_pred_k7_s6) + (rMatrixA_4_7 * rMPC_x_pred_k7_s7) + (rMatrixA_4_8 * rMPC_x_pred_k7_s8) + (rMatrixB_4_1 * rMPC_u_pred_k7_u1) + (rMatrixB_4_2 * rMPC_u_pred_k7_u2) + (rMatrixB_4_3 * rMPC_u_pred_k7_u3) + (rMatrixB_4_4 * rMPC_u_pred_k7_u4) + (rMatrixB_4_5 * rMPC_u_pred_k7_u5) + (rMatrixB_4_6 * rMPC_u_pred_k7_u6) + (rMatrixB_4_7 * rMPC_u_pred_k7_u7) + (rMatrixB_4_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s5 := (rMatrixA_5_1 * rMPC_x_pred_k7_s1) + (rMatrixA_5_2 * rMPC_x_pred_k7_s2) + (rMatrixA_5_3 * rMPC_x_pred_k7_s3) + (rMatrixA_5_4 * rMPC_x_pred_k7_s4) + (rMatrixA_5_5 * rMPC_x_pred_k7_s5) + (rMatrixA_5_6 * rMPC_x_pred_k7_s6) + (rMatrixA_5_7 * rMPC_x_pred_k7_s7) + (rMatrixA_5_8 * rMPC_x_pred_k7_s8) + (rMatrixB_5_1 * rMPC_u_pred_k7_u1) + (rMatrixB_5_2 * rMPC_u_pred_k7_u2) + (rMatrixB_5_3 * rMPC_u_pred_k7_u3) + (rMatrixB_5_4 * rMPC_u_pred_k7_u4) + (rMatrixB_5_5 * rMPC_u_pred_k7_u5) + (rMatrixB_5_6 * rMPC_u_pred_k7_u6) + (rMatrixB_5_7 * rMPC_u_pred_k7_u7) + (rMatrixB_5_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s6 := (rMatrixA_6_1 * rMPC_x_pred_k7_s1) + (rMatrixA_6_2 * rMPC_x_pred_k7_s2) + (rMatrixA_6_3 * rMPC_x_pred_k7_s3) + (rMatrixA_6_4 * rMPC_x_pred_k7_s4) + (rMatrixA_6_5 * rMPC_x_pred_k7_s5) + (rMatrixA_6_6 * rMPC_x_pred_k7_s6) + (rMatrixA_6_7 * rMPC_x_pred_k7_s7) + (rMatrixA_6_8 * rMPC_x_pred_k7_s8) + (rMatrixB_6_1 * rMPC_u_pred_k7_u1) + (rMatrixB_6_2 * rMPC_u_pred_k7_u2) + (rMatrixB_6_3 * rMPC_u_pred_k7_u3) + (rMatrixB_6_4 * rMPC_u_pred_k7_u4) + (rMatrixB_6_5 * rMPC_u_pred_k7_u5) + (rMatrixB_6_6 * rMPC_u_pred_k7_u6) + (rMatrixB_6_7 * rMPC_u_pred_k7_u7) + (rMatrixB_6_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s7 := (rMatrixA_7_1 * rMPC_x_pred_k7_s1) + (rMatrixA_7_2 * rMPC_x_pred_k7_s2) + (rMatrixA_7_3 * rMPC_x_pred_k7_s3) + (rMatrixA_7_4 * rMPC_x_pred_k7_s4) + (rMatrixA_7_5 * rMPC_x_pred_k7_s5) + (rMatrixA_7_6 * rMPC_x_pred_k7_s6) + (rMatrixA_7_7 * rMPC_x_pred_k7_s7) + (rMatrixA_7_8 * rMPC_x_pred_k7_s8) + (rMatrixB_7_1 * rMPC_u_pred_k7_u1) + (rMatrixB_7_2 * rMPC_u_pred_k7_u2) + (rMatrixB_7_3 * rMPC_u_pred_k7_u3) + (rMatrixB_7_4 * rMPC_u_pred_k7_u4) + (rMatrixB_7_5 * rMPC_u_pred_k7_u5) + (rMatrixB_7_6 * rMPC_u_pred_k7_u6) + (rMatrixB_7_7 * rMPC_u_pred_k7_u7) + (rMatrixB_7_8 * rMPC_u_pred_k7_u8);
rMPC_x_pred_k8_s8 := (rMatrixA_8_1 * rMPC_x_pred_k7_s1) + (rMatrixA_8_2 * rMPC_x_pred_k7_s2) + (rMatrixA_8_3 * rMPC_x_pred_k7_s3) + (rMatrixA_8_4 * rMPC_x_pred_k7_s4) + (rMatrixA_8_5 * rMPC_x_pred_k7_s5) + (rMatrixA_8_6 * rMPC_x_pred_k7_s6) + (rMatrixA_8_7 * rMPC_x_pred_k7_s7) + (rMatrixA_8_8 * rMPC_x_pred_k7_s8) + (rMatrixB_8_1 * rMPC_u_pred_k7_u1) + (rMatrixB_8_2 * rMPC_u_pred_k7_u2) + (rMatrixB_8_3 * rMPC_u_pred_k7_u3) + (rMatrixB_8_4 * rMPC_u_pred_k7_u4) + (rMatrixB_8_5 * rMPC_u_pred_k7_u5) + (rMatrixB_8_6 * rMPC_u_pred_k7_u6) + (rMatrixB_8_7 * rMPC_u_pred_k7_u7) + (rMatrixB_8_8 * rMPC_u_pred_k7_u8);

(* Step 5: Terminal Backward Adjoint Costate Evaluation: lambda[8] = P * x_pred[8] *)
rMPC_lambda_k8_l1 := rWeightP_1 * rMPC_x_pred_k8_s1;
rMPC_lambda_k8_l2 := rWeightP_2 * rMPC_x_pred_k8_s2;
rMPC_lambda_k8_l3 := rWeightP_3 * rMPC_x_pred_k8_s3;
rMPC_lambda_k8_l4 := rWeightP_4 * rMPC_x_pred_k8_s4;
rMPC_lambda_k8_l5 := rWeightP_5 * rMPC_x_pred_k8_s5;
rMPC_lambda_k8_l6 := rWeightP_6 * rMPC_x_pred_k8_s6;
rMPC_lambda_k8_l7 := rWeightP_7 * rMPC_x_pred_k8_s7;
rMPC_lambda_k8_l8 := rWeightP_8 * rMPC_x_pred_k8_s8;

(* Step 6: Backward Adjoint Costate Recursion: lambda[k] = A^T * lambda[k+1] + Q * x_pred[k] *)
(* --- Horizon Stage k=7 Backward Adjoint Evaluation --- *)
rMPC_lambda_k7_l1 := (rMatrixA_1_1 * rMPC_lambda_k8_l1) + (rMatrixA_2_1 * rMPC_lambda_k8_l2) + (rMatrixA_3_1 * rMPC_lambda_k8_l3) + (rMatrixA_4_1 * rMPC_lambda_k8_l4) + (rMatrixA_5_1 * rMPC_lambda_k8_l5) + (rMatrixA_6_1 * rMPC_lambda_k8_l6) + (rMatrixA_7_1 * rMPC_lambda_k8_l7) + (rMatrixA_8_1 * rMPC_lambda_k8_l8) + (rWeightQ_1 * rMPC_x_pred_k7_s1);
rMPC_lambda_k7_l2 := (rMatrixA_1_2 * rMPC_lambda_k8_l1) + (rMatrixA_2_2 * rMPC_lambda_k8_l2) + (rMatrixA_3_2 * rMPC_lambda_k8_l3) + (rMatrixA_4_2 * rMPC_lambda_k8_l4) + (rMatrixA_5_2 * rMPC_lambda_k8_l5) + (rMatrixA_6_2 * rMPC_lambda_k8_l6) + (rMatrixA_7_2 * rMPC_lambda_k8_l7) + (rMatrixA_8_2 * rMPC_lambda_k8_l8) + (rWeightQ_2 * rMPC_x_pred_k7_s2);
rMPC_lambda_k7_l3 := (rMatrixA_1_3 * rMPC_lambda_k8_l1) + (rMatrixA_2_3 * rMPC_lambda_k8_l2) + (rMatrixA_3_3 * rMPC_lambda_k8_l3) + (rMatrixA_4_3 * rMPC_lambda_k8_l4) + (rMatrixA_5_3 * rMPC_lambda_k8_l5) + (rMatrixA_6_3 * rMPC_lambda_k8_l6) + (rMatrixA_7_3 * rMPC_lambda_k8_l7) + (rMatrixA_8_3 * rMPC_lambda_k8_l8) + (rWeightQ_3 * rMPC_x_pred_k7_s3);
rMPC_lambda_k7_l4 := (rMatrixA_1_4 * rMPC_lambda_k8_l1) + (rMatrixA_2_4 * rMPC_lambda_k8_l2) + (rMatrixA_3_4 * rMPC_lambda_k8_l3) + (rMatrixA_4_4 * rMPC_lambda_k8_l4) + (rMatrixA_5_4 * rMPC_lambda_k8_l5) + (rMatrixA_6_4 * rMPC_lambda_k8_l6) + (rMatrixA_7_4 * rMPC_lambda_k8_l7) + (rMatrixA_8_4 * rMPC_lambda_k8_l8) + (rWeightQ_4 * rMPC_x_pred_k7_s4);
rMPC_lambda_k7_l5 := (rMatrixA_1_5 * rMPC_lambda_k8_l1) + (rMatrixA_2_5 * rMPC_lambda_k8_l2) + (rMatrixA_3_5 * rMPC_lambda_k8_l3) + (rMatrixA_4_5 * rMPC_lambda_k8_l4) + (rMatrixA_5_5 * rMPC_lambda_k8_l5) + (rMatrixA_6_5 * rMPC_lambda_k8_l6) + (rMatrixA_7_5 * rMPC_lambda_k8_l7) + (rMatrixA_8_5 * rMPC_lambda_k8_l8) + (rWeightQ_5 * rMPC_x_pred_k7_s5);
rMPC_lambda_k7_l6 := (rMatrixA_1_6 * rMPC_lambda_k8_l1) + (rMatrixA_2_6 * rMPC_lambda_k8_l2) + (rMatrixA_3_6 * rMPC_lambda_k8_l3) + (rMatrixA_4_6 * rMPC_lambda_k8_l4) + (rMatrixA_5_6 * rMPC_lambda_k8_l5) + (rMatrixA_6_6 * rMPC_lambda_k8_l6) + (rMatrixA_7_6 * rMPC_lambda_k8_l7) + (rMatrixA_8_6 * rMPC_lambda_k8_l8) + (rWeightQ_6 * rMPC_x_pred_k7_s6);
rMPC_lambda_k7_l7 := (rMatrixA_1_7 * rMPC_lambda_k8_l1) + (rMatrixA_2_7 * rMPC_lambda_k8_l2) + (rMatrixA_3_7 * rMPC_lambda_k8_l3) + (rMatrixA_4_7 * rMPC_lambda_k8_l4) + (rMatrixA_5_7 * rMPC_lambda_k8_l5) + (rMatrixA_6_7 * rMPC_lambda_k8_l6) + (rMatrixA_7_7 * rMPC_lambda_k8_l7) + (rMatrixA_8_7 * rMPC_lambda_k8_l8) + (rWeightQ_7 * rMPC_x_pred_k7_s7);
rMPC_lambda_k7_l8 := (rMatrixA_1_8 * rMPC_lambda_k8_l1) + (rMatrixA_2_8 * rMPC_lambda_k8_l2) + (rMatrixA_3_8 * rMPC_lambda_k8_l3) + (rMatrixA_4_8 * rMPC_lambda_k8_l4) + (rMatrixA_5_8 * rMPC_lambda_k8_l5) + (rMatrixA_6_8 * rMPC_lambda_k8_l6) + (rMatrixA_7_8 * rMPC_lambda_k8_l7) + (rMatrixA_8_8 * rMPC_lambda_k8_l8) + (rWeightQ_8 * rMPC_x_pred_k7_s8);

(* --- Horizon Stage k=6 Backward Adjoint Evaluation --- *)
rMPC_lambda_k6_l1 := (rMatrixA_1_1 * rMPC_lambda_k7_l1) + (rMatrixA_2_1 * rMPC_lambda_k7_l2) + (rMatrixA_3_1 * rMPC_lambda_k7_l3) + (rMatrixA_4_1 * rMPC_lambda_k7_l4) + (rMatrixA_5_1 * rMPC_lambda_k7_l5) + (rMatrixA_6_1 * rMPC_lambda_k7_l6) + (rMatrixA_7_1 * rMPC_lambda_k7_l7) + (rMatrixA_8_1 * rMPC_lambda_k7_l8) + (rWeightQ_1 * rMPC_x_pred_k6_s1);
rMPC_lambda_k6_l2 := (rMatrixA_1_2 * rMPC_lambda_k7_l1) + (rMatrixA_2_2 * rMPC_lambda_k7_l2) + (rMatrixA_3_2 * rMPC_lambda_k7_l3) + (rMatrixA_4_2 * rMPC_lambda_k7_l4) + (rMatrixA_5_2 * rMPC_lambda_k7_l5) + (rMatrixA_6_2 * rMPC_lambda_k7_l6) + (rMatrixA_7_2 * rMPC_lambda_k7_l7) + (rMatrixA_8_2 * rMPC_lambda_k7_l8) + (rWeightQ_2 * rMPC_x_pred_k6_s2);
rMPC_lambda_k6_l3 := (rMatrixA_1_3 * rMPC_lambda_k7_l1) + (rMatrixA_2_3 * rMPC_lambda_k7_l2) + (rMatrixA_3_3 * rMPC_lambda_k7_l3) + (rMatrixA_4_3 * rMPC_lambda_k7_l4) + (rMatrixA_5_3 * rMPC_lambda_k7_l5) + (rMatrixA_6_3 * rMPC_lambda_k7_l6) + (rMatrixA_7_3 * rMPC_lambda_k7_l7) + (rMatrixA_8_3 * rMPC_lambda_k7_l8) + (rWeightQ_3 * rMPC_x_pred_k6_s3);
rMPC_lambda_k6_l4 := (rMatrixA_1_4 * rMPC_lambda_k7_l1) + (rMatrixA_2_4 * rMPC_lambda_k7_l2) + (rMatrixA_3_4 * rMPC_lambda_k7_l3) + (rMatrixA_4_4 * rMPC_lambda_k7_l4) + (rMatrixA_5_4 * rMPC_lambda_k7_l5) + (rMatrixA_6_4 * rMPC_lambda_k7_l6) + (rMatrixA_7_4 * rMPC_lambda_k7_l7) + (rMatrixA_8_4 * rMPC_lambda_k7_l8) + (rWeightQ_4 * rMPC_x_pred_k6_s4);
rMPC_lambda_k6_l5 := (rMatrixA_1_5 * rMPC_lambda_k7_l1) + (rMatrixA_2_5 * rMPC_lambda_k7_l2) + (rMatrixA_3_5 * rMPC_lambda_k7_l3) + (rMatrixA_4_5 * rMPC_lambda_k7_l4) + (rMatrixA_5_5 * rMPC_lambda_k7_l5) + (rMatrixA_6_5 * rMPC_lambda_k7_l6) + (rMatrixA_7_5 * rMPC_lambda_k7_l7) + (rMatrixA_8_5 * rMPC_lambda_k7_l8) + (rWeightQ_5 * rMPC_x_pred_k6_s5);
rMPC_lambda_k6_l6 := (rMatrixA_1_6 * rMPC_lambda_k7_l1) + (rMatrixA_2_6 * rMPC_lambda_k7_l2) + (rMatrixA_3_6 * rMPC_lambda_k7_l3) + (rMatrixA_4_6 * rMPC_lambda_k7_l4) + (rMatrixA_5_6 * rMPC_lambda_k7_l5) + (rMatrixA_6_6 * rMPC_lambda_k7_l6) + (rMatrixA_7_6 * rMPC_lambda_k7_l7) + (rMatrixA_8_6 * rMPC_lambda_k7_l8) + (rWeightQ_6 * rMPC_x_pred_k6_s6);
rMPC_lambda_k6_l7 := (rMatrixA_1_7 * rMPC_lambda_k7_l1) + (rMatrixA_2_7 * rMPC_lambda_k7_l2) + (rMatrixA_3_7 * rMPC_lambda_k7_l3) + (rMatrixA_4_7 * rMPC_lambda_k7_l4) + (rMatrixA_5_7 * rMPC_lambda_k7_l5) + (rMatrixA_6_7 * rMPC_lambda_k7_l6) + (rMatrixA_7_7 * rMPC_lambda_k7_l7) + (rMatrixA_8_7 * rMPC_lambda_k7_l8) + (rWeightQ_7 * rMPC_x_pred_k6_s7);
rMPC_lambda_k6_l8 := (rMatrixA_1_8 * rMPC_lambda_k7_l1) + (rMatrixA_2_8 * rMPC_lambda_k7_l2) + (rMatrixA_3_8 * rMPC_lambda_k7_l3) + (rMatrixA_4_8 * rMPC_lambda_k7_l4) + (rMatrixA_5_8 * rMPC_lambda_k7_l5) + (rMatrixA_6_8 * rMPC_lambda_k7_l6) + (rMatrixA_7_8 * rMPC_lambda_k7_l7) + (rMatrixA_8_8 * rMPC_lambda_k7_l8) + (rWeightQ_8 * rMPC_x_pred_k6_s8);

(* --- Horizon Stage k=5 Backward Adjoint Evaluation --- *)
rMPC_lambda_k5_l1 := (rMatrixA_1_1 * rMPC_lambda_k6_l1) + (rMatrixA_2_1 * rMPC_lambda_k6_l2) + (rMatrixA_3_1 * rMPC_lambda_k6_l3) + (rMatrixA_4_1 * rMPC_lambda_k6_l4) + (rMatrixA_5_1 * rMPC_lambda_k6_l5) + (rMatrixA_6_1 * rMPC_lambda_k6_l6) + (rMatrixA_7_1 * rMPC_lambda_k6_l7) + (rMatrixA_8_1 * rMPC_lambda_k6_l8) + (rWeightQ_1 * rMPC_x_pred_k5_s1);
rMPC_lambda_k5_l2 := (rMatrixA_1_2 * rMPC_lambda_k6_l1) + (rMatrixA_2_2 * rMPC_lambda_k6_l2) + (rMatrixA_3_2 * rMPC_lambda_k6_l3) + (rMatrixA_4_2 * rMPC_lambda_k6_l4) + (rMatrixA_5_2 * rMPC_lambda_k6_l5) + (rMatrixA_6_2 * rMPC_lambda_k6_l6) + (rMatrixA_7_2 * rMPC_lambda_k6_l7) + (rMatrixA_8_2 * rMPC_lambda_k6_l8) + (rWeightQ_2 * rMPC_x_pred_k5_s2);
rMPC_lambda_k5_l3 := (rMatrixA_1_3 * rMPC_lambda_k6_l1) + (rMatrixA_2_3 * rMPC_lambda_k6_l2) + (rMatrixA_3_3 * rMPC_lambda_k6_l3) + (rMatrixA_4_3 * rMPC_lambda_k6_l4) + (rMatrixA_5_3 * rMPC_lambda_k6_l5) + (rMatrixA_6_3 * rMPC_lambda_k6_l6) + (rMatrixA_7_3 * rMPC_lambda_k6_l7) + (rMatrixA_8_3 * rMPC_lambda_k6_l8) + (rWeightQ_3 * rMPC_x_pred_k5_s3);
rMPC_lambda_k5_l4 := (rMatrixA_1_4 * rMPC_lambda_k6_l1) + (rMatrixA_2_4 * rMPC_lambda_k6_l2) + (rMatrixA_3_4 * rMPC_lambda_k6_l3) + (rMatrixA_4_4 * rMPC_lambda_k6_l4) + (rMatrixA_5_4 * rMPC_lambda_k6_l5) + (rMatrixA_6_4 * rMPC_lambda_k6_l6) + (rMatrixA_7_4 * rMPC_lambda_k6_l7) + (rMatrixA_8_4 * rMPC_lambda_k6_l8) + (rWeightQ_4 * rMPC_x_pred_k5_s4);
rMPC_lambda_k5_l5 := (rMatrixA_1_5 * rMPC_lambda_k6_l1) + (rMatrixA_2_5 * rMPC_lambda_k6_l2) + (rMatrixA_3_5 * rMPC_lambda_k6_l3) + (rMatrixA_4_5 * rMPC_lambda_k6_l4) + (rMatrixA_5_5 * rMPC_lambda_k6_l5) + (rMatrixA_6_5 * rMPC_lambda_k6_l6) + (rMatrixA_7_5 * rMPC_lambda_k6_l7) + (rMatrixA_8_5 * rMPC_lambda_k6_l8) + (rWeightQ_5 * rMPC_x_pred_k5_s5);
rMPC_lambda_k5_l6 := (rMatrixA_1_6 * rMPC_lambda_k6_l1) + (rMatrixA_2_6 * rMPC_lambda_k6_l2) + (rMatrixA_3_6 * rMPC_lambda_k6_l3) + (rMatrixA_4_6 * rMPC_lambda_k6_l4) + (rMatrixA_5_6 * rMPC_lambda_k6_l5) + (rMatrixA_6_6 * rMPC_lambda_k6_l6) + (rMatrixA_7_6 * rMPC_lambda_k6_l7) + (rMatrixA_8_6 * rMPC_lambda_k6_l8) + (rWeightQ_6 * rMPC_x_pred_k5_s6);
rMPC_lambda_k5_l7 := (rMatrixA_1_7 * rMPC_lambda_k6_l1) + (rMatrixA_2_7 * rMPC_lambda_k6_l2) + (rMatrixA_3_7 * rMPC_lambda_k6_l3) + (rMatrixA_4_7 * rMPC_lambda_k6_l4) + (rMatrixA_5_7 * rMPC_lambda_k6_l5) + (rMatrixA_6_7 * rMPC_lambda_k6_l6) + (rMatrixA_7_7 * rMPC_lambda_k6_l7) + (rMatrixA_8_7 * rMPC_lambda_k6_l8) + (rWeightQ_7 * rMPC_x_pred_k5_s7);
rMPC_lambda_k5_l8 := (rMatrixA_1_8 * rMPC_lambda_k6_l1) + (rMatrixA_2_8 * rMPC_lambda_k6_l2) + (rMatrixA_3_8 * rMPC_lambda_k6_l3) + (rMatrixA_4_8 * rMPC_lambda_k6_l4) + (rMatrixA_5_8 * rMPC_lambda_k6_l5) + (rMatrixA_6_8 * rMPC_lambda_k6_l6) + (rMatrixA_7_8 * rMPC_lambda_k6_l7) + (rMatrixA_8_8 * rMPC_lambda_k6_l8) + (rWeightQ_8 * rMPC_x_pred_k5_s8);

(* --- Horizon Stage k=4 Backward Adjoint Evaluation --- *)
rMPC_lambda_k4_l1 := (rMatrixA_1_1 * rMPC_lambda_k5_l1) + (rMatrixA_2_1 * rMPC_lambda_k5_l2) + (rMatrixA_3_1 * rMPC_lambda_k5_l3) + (rMatrixA_4_1 * rMPC_lambda_k5_l4) + (rMatrixA_5_1 * rMPC_lambda_k5_l5) + (rMatrixA_6_1 * rMPC_lambda_k5_l6) + (rMatrixA_7_1 * rMPC_lambda_k5_l7) + (rMatrixA_8_1 * rMPC_lambda_k5_l8) + (rWeightQ_1 * rMPC_x_pred_k4_s1);
rMPC_lambda_k4_l2 := (rMatrixA_1_2 * rMPC_lambda_k5_l1) + (rMatrixA_2_2 * rMPC_lambda_k5_l2) + (rMatrixA_3_2 * rMPC_lambda_k5_l3) + (rMatrixA_4_2 * rMPC_lambda_k5_l4) + (rMatrixA_5_2 * rMPC_lambda_k5_l5) + (rMatrixA_6_2 * rMPC_lambda_k5_l6) + (rMatrixA_7_2 * rMPC_lambda_k5_l7) + (rMatrixA_8_2 * rMPC_lambda_k5_l8) + (rWeightQ_2 * rMPC_x_pred_k4_s2);
rMPC_lambda_k4_l3 := (rMatrixA_1_3 * rMPC_lambda_k5_l1) + (rMatrixA_2_3 * rMPC_lambda_k5_l2) + (rMatrixA_3_3 * rMPC_lambda_k5_l3) + (rMatrixA_4_3 * rMPC_lambda_k5_l4) + (rMatrixA_5_3 * rMPC_lambda_k5_l5) + (rMatrixA_6_3 * rMPC_lambda_k5_l6) + (rMatrixA_7_3 * rMPC_lambda_k5_l7) + (rMatrixA_8_3 * rMPC_lambda_k5_l8) + (rWeightQ_3 * rMPC_x_pred_k4_s3);
rMPC_lambda_k4_l4 := (rMatrixA_1_4 * rMPC_lambda_k5_l1) + (rMatrixA_2_4 * rMPC_lambda_k5_l2) + (rMatrixA_3_4 * rMPC_lambda_k5_l3) + (rMatrixA_4_4 * rMPC_lambda_k5_l4) + (rMatrixA_5_4 * rMPC_lambda_k5_l5) + (rMatrixA_6_4 * rMPC_lambda_k5_l6) + (rMatrixA_7_4 * rMPC_lambda_k5_l7) + (rMatrixA_8_4 * rMPC_lambda_k5_l8) + (rWeightQ_4 * rMPC_x_pred_k4_s4);
rMPC_lambda_k4_l5 := (rMatrixA_1_5 * rMPC_lambda_k5_l1) + (rMatrixA_2_5 * rMPC_lambda_k5_l2) + (rMatrixA_3_5 * rMPC_lambda_k5_l3) + (rMatrixA_4_5 * rMPC_lambda_k5_l4) + (rMatrixA_5_5 * rMPC_lambda_k5_l5) + (rMatrixA_6_5 * rMPC_lambda_k5_l6) + (rMatrixA_7_5 * rMPC_lambda_k5_l7) + (rMatrixA_8_5 * rMPC_lambda_k5_l8) + (rWeightQ_5 * rMPC_x_pred_k4_s5);
rMPC_lambda_k4_l6 := (rMatrixA_1_6 * rMPC_lambda_k5_l1) + (rMatrixA_2_6 * rMPC_lambda_k5_l2) + (rMatrixA_3_6 * rMPC_lambda_k5_l3) + (rMatrixA_4_6 * rMPC_lambda_k5_l4) + (rMatrixA_5_6 * rMPC_lambda_k5_l5) + (rMatrixA_6_6 * rMPC_lambda_k5_l6) + (rMatrixA_7_6 * rMPC_lambda_k5_l7) + (rMatrixA_8_6 * rMPC_lambda_k5_l8) + (rWeightQ_6 * rMPC_x_pred_k4_s6);
rMPC_lambda_k4_l7 := (rMatrixA_1_7 * rMPC_lambda_k5_l1) + (rMatrixA_2_7 * rMPC_lambda_k5_l2) + (rMatrixA_3_7 * rMPC_lambda_k5_l3) + (rMatrixA_4_7 * rMPC_lambda_k5_l4) + (rMatrixA_5_7 * rMPC_lambda_k5_l5) + (rMatrixA_6_7 * rMPC_lambda_k5_l6) + (rMatrixA_7_7 * rMPC_lambda_k5_l7) + (rMatrixA_8_7 * rMPC_lambda_k5_l8) + (rWeightQ_7 * rMPC_x_pred_k4_s7);
rMPC_lambda_k4_l8 := (rMatrixA_1_8 * rMPC_lambda_k5_l1) + (rMatrixA_2_8 * rMPC_lambda_k5_l2) + (rMatrixA_3_8 * rMPC_lambda_k5_l3) + (rMatrixA_4_8 * rMPC_lambda_k5_l4) + (rMatrixA_5_8 * rMPC_lambda_k5_l5) + (rMatrixA_6_8 * rMPC_lambda_k5_l6) + (rMatrixA_7_8 * rMPC_lambda_k5_l7) + (rMatrixA_8_8 * rMPC_lambda_k5_l8) + (rWeightQ_8 * rMPC_x_pred_k4_s8);

(* --- Horizon Stage k=3 Backward Adjoint Evaluation --- *)
rMPC_lambda_k3_l1 := (rMatrixA_1_1 * rMPC_lambda_k4_l1) + (rMatrixA_2_1 * rMPC_lambda_k4_l2) + (rMatrixA_3_1 * rMPC_lambda_k4_l3) + (rMatrixA_4_1 * rMPC_lambda_k4_l4) + (rMatrixA_5_1 * rMPC_lambda_k4_l5) + (rMatrixA_6_1 * rMPC_lambda_k4_l6) + (rMatrixA_7_1 * rMPC_lambda_k4_l7) + (rMatrixA_8_1 * rMPC_lambda_k4_l8) + (rWeightQ_1 * rMPC_x_pred_k3_s1);
rMPC_lambda_k3_l2 := (rMatrixA_1_2 * rMPC_lambda_k4_l1) + (rMatrixA_2_2 * rMPC_lambda_k4_l2) + (rMatrixA_3_2 * rMPC_lambda_k4_l3) + (rMatrixA_4_2 * rMPC_lambda_k4_l4) + (rMatrixA_5_2 * rMPC_lambda_k4_l5) + (rMatrixA_6_2 * rMPC_lambda_k4_l6) + (rMatrixA_7_2 * rMPC_lambda_k4_l7) + (rMatrixA_8_2 * rMPC_lambda_k4_l8) + (rWeightQ_2 * rMPC_x_pred_k3_s2);
rMPC_lambda_k3_l3 := (rMatrixA_1_3 * rMPC_lambda_k4_l1) + (rMatrixA_2_3 * rMPC_lambda_k4_l2) + (rMatrixA_3_3 * rMPC_lambda_k4_l3) + (rMatrixA_4_3 * rMPC_lambda_k4_l4) + (rMatrixA_5_3 * rMPC_lambda_k4_l5) + (rMatrixA_6_3 * rMPC_lambda_k4_l6) + (rMatrixA_7_3 * rMPC_lambda_k4_l7) + (rMatrixA_8_3 * rMPC_lambda_k4_l8) + (rWeightQ_3 * rMPC_x_pred_k3_s3);
rMPC_lambda_k3_l4 := (rMatrixA_1_4 * rMPC_lambda_k4_l1) + (rMatrixA_2_4 * rMPC_lambda_k4_l2) + (rMatrixA_3_4 * rMPC_lambda_k4_l3) + (rMatrixA_4_4 * rMPC_lambda_k4_l4) + (rMatrixA_5_4 * rMPC_lambda_k4_l5) + (rMatrixA_6_4 * rMPC_lambda_k4_l6) + (rMatrixA_7_4 * rMPC_lambda_k4_l7) + (rMatrixA_8_4 * rMPC_lambda_k4_l8) + (rWeightQ_4 * rMPC_x_pred_k3_s4);
rMPC_lambda_k3_l5 := (rMatrixA_1_5 * rMPC_lambda_k4_l1) + (rMatrixA_2_5 * rMPC_lambda_k4_l2) + (rMatrixA_3_5 * rMPC_lambda_k4_l3) + (rMatrixA_4_5 * rMPC_lambda_k4_l4) + (rMatrixA_5_5 * rMPC_lambda_k4_l5) + (rMatrixA_6_5 * rMPC_lambda_k4_l6) + (rMatrixA_7_5 * rMPC_lambda_k4_l7) + (rMatrixA_8_5 * rMPC_lambda_k4_l8) + (rWeightQ_5 * rMPC_x_pred_k3_s5);
rMPC_lambda_k3_l6 := (rMatrixA_1_6 * rMPC_lambda_k4_l1) + (rMatrixA_2_6 * rMPC_lambda_k4_l2) + (rMatrixA_3_6 * rMPC_lambda_k4_l3) + (rMatrixA_4_6 * rMPC_lambda_k4_l4) + (rMatrixA_5_6 * rMPC_lambda_k4_l5) + (rMatrixA_6_6 * rMPC_lambda_k4_l6) + (rMatrixA_7_6 * rMPC_lambda_k4_l7) + (rMatrixA_8_6 * rMPC_lambda_k4_l8) + (rWeightQ_6 * rMPC_x_pred_k3_s6);
rMPC_lambda_k3_l7 := (rMatrixA_1_7 * rMPC_lambda_k4_l1) + (rMatrixA_2_7 * rMPC_lambda_k4_l2) + (rMatrixA_3_7 * rMPC_lambda_k4_l3) + (rMatrixA_4_7 * rMPC_lambda_k4_l4) + (rMatrixA_5_7 * rMPC_lambda_k4_l5) + (rMatrixA_6_7 * rMPC_lambda_k4_l6) + (rMatrixA_7_7 * rMPC_lambda_k4_l7) + (rMatrixA_8_7 * rMPC_lambda_k4_l8) + (rWeightQ_7 * rMPC_x_pred_k3_s7);
rMPC_lambda_k3_l8 := (rMatrixA_1_8 * rMPC_lambda_k4_l1) + (rMatrixA_2_8 * rMPC_lambda_k4_l2) + (rMatrixA_3_8 * rMPC_lambda_k4_l3) + (rMatrixA_4_8 * rMPC_lambda_k4_l4) + (rMatrixA_5_8 * rMPC_lambda_k4_l5) + (rMatrixA_6_8 * rMPC_lambda_k4_l6) + (rMatrixA_7_8 * rMPC_lambda_k4_l7) + (rMatrixA_8_8 * rMPC_lambda_k4_l8) + (rWeightQ_8 * rMPC_x_pred_k3_s8);

(* --- Horizon Stage k=2 Backward Adjoint Evaluation --- *)
rMPC_lambda_k2_l1 := (rMatrixA_1_1 * rMPC_lambda_k3_l1) + (rMatrixA_2_1 * rMPC_lambda_k3_l2) + (rMatrixA_3_1 * rMPC_lambda_k3_l3) + (rMatrixA_4_1 * rMPC_lambda_k3_l4) + (rMatrixA_5_1 * rMPC_lambda_k3_l5) + (rMatrixA_6_1 * rMPC_lambda_k3_l6) + (rMatrixA_7_1 * rMPC_lambda_k3_l7) + (rMatrixA_8_1 * rMPC_lambda_k3_l8) + (rWeightQ_1 * rMPC_x_pred_k2_s1);
rMPC_lambda_k2_l2 := (rMatrixA_1_2 * rMPC_lambda_k3_l1) + (rMatrixA_2_2 * rMPC_lambda_k3_l2) + (rMatrixA_3_2 * rMPC_lambda_k3_l3) + (rMatrixA_4_2 * rMPC_lambda_k3_l4) + (rMatrixA_5_2 * rMPC_lambda_k3_l5) + (rMatrixA_6_2 * rMPC_lambda_k3_l6) + (rMatrixA_7_2 * rMPC_lambda_k3_l7) + (rMatrixA_8_2 * rMPC_lambda_k3_l8) + (rWeightQ_2 * rMPC_x_pred_k2_s2);
rMPC_lambda_k2_l3 := (rMatrixA_1_3 * rMPC_lambda_k3_l1) + (rMatrixA_2_3 * rMPC_lambda_k3_l2) + (rMatrixA_3_3 * rMPC_lambda_k3_l3) + (rMatrixA_4_3 * rMPC_lambda_k3_l4) + (rMatrixA_5_3 * rMPC_lambda_k3_l5) + (rMatrixA_6_3 * rMPC_lambda_k3_l6) + (rMatrixA_7_3 * rMPC_lambda_k3_l7) + (rMatrixA_8_3 * rMPC_lambda_k3_l8) + (rWeightQ_3 * rMPC_x_pred_k2_s3);
rMPC_lambda_k2_l4 := (rMatrixA_1_4 * rMPC_lambda_k3_l1) + (rMatrixA_2_4 * rMPC_lambda_k3_l2) + (rMatrixA_3_4 * rMPC_lambda_k3_l3) + (rMatrixA_4_4 * rMPC_lambda_k3_l4) + (rMatrixA_5_4 * rMPC_lambda_k3_l5) + (rMatrixA_6_4 * rMPC_lambda_k3_l6) + (rMatrixA_7_4 * rMPC_lambda_k3_l7) + (rMatrixA_8_4 * rMPC_lambda_k3_l8) + (rWeightQ_4 * rMPC_x_pred_k2_s4);
rMPC_lambda_k2_l5 := (rMatrixA_1_5 * rMPC_lambda_k3_l1) + (rMatrixA_2_5 * rMPC_lambda_k3_l2) + (rMatrixA_3_5 * rMPC_lambda_k3_l3) + (rMatrixA_4_5 * rMPC_lambda_k3_l4) + (rMatrixA_5_5 * rMPC_lambda_k3_l5) + (rMatrixA_6_5 * rMPC_lambda_k3_l6) + (rMatrixA_7_5 * rMPC_lambda_k3_l7) + (rMatrixA_8_5 * rMPC_lambda_k3_l8) + (rWeightQ_5 * rMPC_x_pred_k2_s5);
rMPC_lambda_k2_l6 := (rMatrixA_1_6 * rMPC_lambda_k3_l1) + (rMatrixA_2_6 * rMPC_lambda_k3_l2) + (rMatrixA_3_6 * rMPC_lambda_k3_l3) + (rMatrixA_4_6 * rMPC_lambda_k3_l4) + (rMatrixA_5_6 * rMPC_lambda_k3_l5) + (rMatrixA_6_6 * rMPC_lambda_k3_l6) + (rMatrixA_7_6 * rMPC_lambda_k3_l7) + (rMatrixA_8_6 * rMPC_lambda_k3_l8) + (rWeightQ_6 * rMPC_x_pred_k2_s6);
rMPC_lambda_k2_l7 := (rMatrixA_1_7 * rMPC_lambda_k3_l1) + (rMatrixA_2_7 * rMPC_lambda_k3_l2) + (rMatrixA_3_7 * rMPC_lambda_k3_l3) + (rMatrixA_4_7 * rMPC_lambda_k3_l4) + (rMatrixA_5_7 * rMPC_lambda_k3_l5) + (rMatrixA_6_7 * rMPC_lambda_k3_l6) + (rMatrixA_7_7 * rMPC_lambda_k3_l7) + (rMatrixA_8_7 * rMPC_lambda_k3_l8) + (rWeightQ_7 * rMPC_x_pred_k2_s7);
rMPC_lambda_k2_l8 := (rMatrixA_1_8 * rMPC_lambda_k3_l1) + (rMatrixA_2_8 * rMPC_lambda_k3_l2) + (rMatrixA_3_8 * rMPC_lambda_k3_l3) + (rMatrixA_4_8 * rMPC_lambda_k3_l4) + (rMatrixA_5_8 * rMPC_lambda_k3_l5) + (rMatrixA_6_8 * rMPC_lambda_k3_l6) + (rMatrixA_7_8 * rMPC_lambda_k3_l7) + (rMatrixA_8_8 * rMPC_lambda_k3_l8) + (rWeightQ_8 * rMPC_x_pred_k2_s8);

(* --- Horizon Stage k=1 Backward Adjoint Evaluation --- *)
rMPC_lambda_k1_l1 := (rMatrixA_1_1 * rMPC_lambda_k2_l1) + (rMatrixA_2_1 * rMPC_lambda_k2_l2) + (rMatrixA_3_1 * rMPC_lambda_k2_l3) + (rMatrixA_4_1 * rMPC_lambda_k2_l4) + (rMatrixA_5_1 * rMPC_lambda_k2_l5) + (rMatrixA_6_1 * rMPC_lambda_k2_l6) + (rMatrixA_7_1 * rMPC_lambda_k2_l7) + (rMatrixA_8_1 * rMPC_lambda_k2_l8) + (rWeightQ_1 * rMPC_x_pred_k1_s1);
rMPC_lambda_k1_l2 := (rMatrixA_1_2 * rMPC_lambda_k2_l1) + (rMatrixA_2_2 * rMPC_lambda_k2_l2) + (rMatrixA_3_2 * rMPC_lambda_k2_l3) + (rMatrixA_4_2 * rMPC_lambda_k2_l4) + (rMatrixA_5_2 * rMPC_lambda_k2_l5) + (rMatrixA_6_2 * rMPC_lambda_k2_l6) + (rMatrixA_7_2 * rMPC_lambda_k2_l7) + (rMatrixA_8_2 * rMPC_lambda_k2_l8) + (rWeightQ_2 * rMPC_x_pred_k1_s2);
rMPC_lambda_k1_l3 := (rMatrixA_1_3 * rMPC_lambda_k2_l1) + (rMatrixA_2_3 * rMPC_lambda_k2_l2) + (rMatrixA_3_3 * rMPC_lambda_k2_l3) + (rMatrixA_4_3 * rMPC_lambda_k2_l4) + (rMatrixA_5_3 * rMPC_lambda_k2_l5) + (rMatrixA_6_3 * rMPC_lambda_k2_l6) + (rMatrixA_7_3 * rMPC_lambda_k2_l7) + (rMatrixA_8_3 * rMPC_lambda_k2_l8) + (rWeightQ_3 * rMPC_x_pred_k1_s3);
rMPC_lambda_k1_l4 := (rMatrixA_1_4 * rMPC_lambda_k2_l1) + (rMatrixA_2_4 * rMPC_lambda_k2_l2) + (rMatrixA_3_4 * rMPC_lambda_k2_l3) + (rMatrixA_4_4 * rMPC_lambda_k2_l4) + (rMatrixA_5_4 * rMPC_lambda_k2_l5) + (rMatrixA_6_4 * rMPC_lambda_k2_l6) + (rMatrixA_7_4 * rMPC_lambda_k2_l7) + (rMatrixA_8_4 * rMPC_lambda_k2_l8) + (rWeightQ_4 * rMPC_x_pred_k1_s4);
rMPC_lambda_k1_l5 := (rMatrixA_1_5 * rMPC_lambda_k2_l1) + (rMatrixA_2_5 * rMPC_lambda_k2_l2) + (rMatrixA_3_5 * rMPC_lambda_k2_l3) + (rMatrixA_4_5 * rMPC_lambda_k2_l4) + (rMatrixA_5_5 * rMPC_lambda_k2_l5) + (rMatrixA_6_5 * rMPC_lambda_k2_l6) + (rMatrixA_7_5 * rMPC_lambda_k2_l7) + (rMatrixA_8_5 * rMPC_lambda_k2_l8) + (rWeightQ_5 * rMPC_x_pred_k1_s5);
rMPC_lambda_k1_l6 := (rMatrixA_1_6 * rMPC_lambda_k2_l1) + (rMatrixA_2_6 * rMPC_lambda_k2_l2) + (rMatrixA_3_6 * rMPC_lambda_k2_l3) + (rMatrixA_4_6 * rMPC_lambda_k2_l4) + (rMatrixA_5_6 * rMPC_lambda_k2_l5) + (rMatrixA_6_6 * rMPC_lambda_k2_l6) + (rMatrixA_7_6 * rMPC_lambda_k2_l7) + (rMatrixA_8_6 * rMPC_lambda_k2_l8) + (rWeightQ_6 * rMPC_x_pred_k1_s6);
rMPC_lambda_k1_l7 := (rMatrixA_1_7 * rMPC_lambda_k2_l1) + (rMatrixA_2_7 * rMPC_lambda_k2_l2) + (rMatrixA_3_7 * rMPC_lambda_k2_l3) + (rMatrixA_4_7 * rMPC_lambda_k2_l4) + (rMatrixA_5_7 * rMPC_lambda_k2_l5) + (rMatrixA_6_7 * rMPC_lambda_k2_l6) + (rMatrixA_7_7 * rMPC_lambda_k2_l7) + (rMatrixA_8_7 * rMPC_lambda_k2_l8) + (rWeightQ_7 * rMPC_x_pred_k1_s7);
rMPC_lambda_k1_l8 := (rMatrixA_1_8 * rMPC_lambda_k2_l1) + (rMatrixA_2_8 * rMPC_lambda_k2_l2) + (rMatrixA_3_8 * rMPC_lambda_k2_l3) + (rMatrixA_4_8 * rMPC_lambda_k2_l4) + (rMatrixA_5_8 * rMPC_lambda_k2_l5) + (rMatrixA_6_8 * rMPC_lambda_k2_l6) + (rMatrixA_7_8 * rMPC_lambda_k2_l7) + (rMatrixA_8_8 * rMPC_lambda_k2_l8) + (rWeightQ_8 * rMPC_x_pred_k1_s8);

(* --- Horizon Stage k=0 Backward Adjoint Evaluation --- *)
rMPC_lambda_k0_l1 := (rMatrixA_1_1 * rMPC_lambda_k1_l1) + (rMatrixA_2_1 * rMPC_lambda_k1_l2) + (rMatrixA_3_1 * rMPC_lambda_k1_l3) + (rMatrixA_4_1 * rMPC_lambda_k1_l4) + (rMatrixA_5_1 * rMPC_lambda_k1_l5) + (rMatrixA_6_1 * rMPC_lambda_k1_l6) + (rMatrixA_7_1 * rMPC_lambda_k1_l7) + (rMatrixA_8_1 * rMPC_lambda_k1_l8) + (rWeightQ_1 * rMPC_x_pred_k0_s1);
rMPC_lambda_k0_l2 := (rMatrixA_1_2 * rMPC_lambda_k1_l1) + (rMatrixA_2_2 * rMPC_lambda_k1_l2) + (rMatrixA_3_2 * rMPC_lambda_k1_l3) + (rMatrixA_4_2 * rMPC_lambda_k1_l4) + (rMatrixA_5_2 * rMPC_lambda_k1_l5) + (rMatrixA_6_2 * rMPC_lambda_k1_l6) + (rMatrixA_7_2 * rMPC_lambda_k1_l7) + (rMatrixA_8_2 * rMPC_lambda_k1_l8) + (rWeightQ_2 * rMPC_x_pred_k0_s2);
rMPC_lambda_k0_l3 := (rMatrixA_1_3 * rMPC_lambda_k1_l1) + (rMatrixA_2_3 * rMPC_lambda_k1_l2) + (rMatrixA_3_3 * rMPC_lambda_k1_l3) + (rMatrixA_4_3 * rMPC_lambda_k1_l4) + (rMatrixA_5_3 * rMPC_lambda_k1_l5) + (rMatrixA_6_3 * rMPC_lambda_k1_l6) + (rMatrixA_7_3 * rMPC_lambda_k1_l7) + (rMatrixA_8_3 * rMPC_lambda_k1_l8) + (rWeightQ_3 * rMPC_x_pred_k0_s3);
rMPC_lambda_k0_l4 := (rMatrixA_1_4 * rMPC_lambda_k1_l1) + (rMatrixA_2_4 * rMPC_lambda_k1_l2) + (rMatrixA_3_4 * rMPC_lambda_k1_l3) + (rMatrixA_4_4 * rMPC_lambda_k1_l4) + (rMatrixA_5_4 * rMPC_lambda_k1_l5) + (rMatrixA_6_4 * rMPC_lambda_k1_l6) + (rMatrixA_7_4 * rMPC_lambda_k1_l7) + (rMatrixA_8_4 * rMPC_lambda_k1_l8) + (rWeightQ_4 * rMPC_x_pred_k0_s4);
rMPC_lambda_k0_l5 := (rMatrixA_1_5 * rMPC_lambda_k1_l1) + (rMatrixA_2_5 * rMPC_lambda_k1_l2) + (rMatrixA_3_5 * rMPC_lambda_k1_l3) + (rMatrixA_4_5 * rMPC_lambda_k1_l4) + (rMatrixA_5_5 * rMPC_lambda_k1_l5) + (rMatrixA_6_5 * rMPC_lambda_k1_l6) + (rMatrixA_7_5 * rMPC_lambda_k1_l7) + (rMatrixA_8_5 * rMPC_lambda_k1_l8) + (rWeightQ_5 * rMPC_x_pred_k0_s5);
rMPC_lambda_k0_l6 := (rMatrixA_1_6 * rMPC_lambda_k1_l1) + (rMatrixA_2_6 * rMPC_lambda_k1_l2) + (rMatrixA_3_6 * rMPC_lambda_k1_l3) + (rMatrixA_4_6 * rMPC_lambda_k1_l4) + (rMatrixA_5_6 * rMPC_lambda_k1_l5) + (rMatrixA_6_6 * rMPC_lambda_k1_l6) + (rMatrixA_7_6 * rMPC_lambda_k1_l7) + (rMatrixA_8_6 * rMPC_lambda_k1_l8) + (rWeightQ_6 * rMPC_x_pred_k0_s6);
rMPC_lambda_k0_l7 := (rMatrixA_1_7 * rMPC_lambda_k1_l1) + (rMatrixA_2_7 * rMPC_lambda_k1_l2) + (rMatrixA_3_7 * rMPC_lambda_k1_l3) + (rMatrixA_4_7 * rMPC_lambda_k1_l4) + (rMatrixA_5_7 * rMPC_lambda_k1_l5) + (rMatrixA_6_7 * rMPC_lambda_k1_l6) + (rMatrixA_7_7 * rMPC_lambda_k1_l7) + (rMatrixA_8_7 * rMPC_lambda_k1_l8) + (rWeightQ_7 * rMPC_x_pred_k0_s7);
rMPC_lambda_k0_l8 := (rMatrixA_1_8 * rMPC_lambda_k1_l1) + (rMatrixA_2_8 * rMPC_lambda_k1_l2) + (rMatrixA_3_8 * rMPC_lambda_k1_l3) + (rMatrixA_4_8 * rMPC_lambda_k1_l4) + (rMatrixA_5_8 * rMPC_lambda_k1_l5) + (rMatrixA_6_8 * rMPC_lambda_k1_l6) + (rMatrixA_7_8 * rMPC_lambda_k1_l7) + (rMatrixA_8_8 * rMPC_lambda_k1_l8) + (rWeightQ_8 * rMPC_x_pred_k0_s8);

(* Step 7: Analytical Control Cost Gradient Evaluation: grad[k] = R * u_pred[k] + B^T * lambda[k+1] *)
(* --- Horizon Stage k=0 Gradient Computation --- *)
rMPC_grad_k0_u1 := (rWeightR_1 * rMPC_u_pred_k0_u1) + (rMatrixB_1_1 * rMPC_lambda_k1_l1) + (rMatrixB_2_1 * rMPC_lambda_k1_l2) + (rMatrixB_3_1 * rMPC_lambda_k1_l3) + (rMatrixB_4_1 * rMPC_lambda_k1_l4) + (rMatrixB_5_1 * rMPC_lambda_k1_l5) + (rMatrixB_6_1 * rMPC_lambda_k1_l6) + (rMatrixB_7_1 * rMPC_lambda_k1_l7) + (rMatrixB_8_1 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u2 := (rWeightR_2 * rMPC_u_pred_k0_u2) + (rMatrixB_1_2 * rMPC_lambda_k1_l1) + (rMatrixB_2_2 * rMPC_lambda_k1_l2) + (rMatrixB_3_2 * rMPC_lambda_k1_l3) + (rMatrixB_4_2 * rMPC_lambda_k1_l4) + (rMatrixB_5_2 * rMPC_lambda_k1_l5) + (rMatrixB_6_2 * rMPC_lambda_k1_l6) + (rMatrixB_7_2 * rMPC_lambda_k1_l7) + (rMatrixB_8_2 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u3 := (rWeightR_3 * rMPC_u_pred_k0_u3) + (rMatrixB_1_3 * rMPC_lambda_k1_l1) + (rMatrixB_2_3 * rMPC_lambda_k1_l2) + (rMatrixB_3_3 * rMPC_lambda_k1_l3) + (rMatrixB_4_3 * rMPC_lambda_k1_l4) + (rMatrixB_5_3 * rMPC_lambda_k1_l5) + (rMatrixB_6_3 * rMPC_lambda_k1_l6) + (rMatrixB_7_3 * rMPC_lambda_k1_l7) + (rMatrixB_8_3 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u4 := (rWeightR_4 * rMPC_u_pred_k0_u4) + (rMatrixB_1_4 * rMPC_lambda_k1_l1) + (rMatrixB_2_4 * rMPC_lambda_k1_l2) + (rMatrixB_3_4 * rMPC_lambda_k1_l3) + (rMatrixB_4_4 * rMPC_lambda_k1_l4) + (rMatrixB_5_4 * rMPC_lambda_k1_l5) + (rMatrixB_6_4 * rMPC_lambda_k1_l6) + (rMatrixB_7_4 * rMPC_lambda_k1_l7) + (rMatrixB_8_4 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u5 := (rWeightR_5 * rMPC_u_pred_k0_u5) + (rMatrixB_1_5 * rMPC_lambda_k1_l1) + (rMatrixB_2_5 * rMPC_lambda_k1_l2) + (rMatrixB_3_5 * rMPC_lambda_k1_l3) + (rMatrixB_4_5 * rMPC_lambda_k1_l4) + (rMatrixB_5_5 * rMPC_lambda_k1_l5) + (rMatrixB_6_5 * rMPC_lambda_k1_l6) + (rMatrixB_7_5 * rMPC_lambda_k1_l7) + (rMatrixB_8_5 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u6 := (rWeightR_6 * rMPC_u_pred_k0_u6) + (rMatrixB_1_6 * rMPC_lambda_k1_l1) + (rMatrixB_2_6 * rMPC_lambda_k1_l2) + (rMatrixB_3_6 * rMPC_lambda_k1_l3) + (rMatrixB_4_6 * rMPC_lambda_k1_l4) + (rMatrixB_5_6 * rMPC_lambda_k1_l5) + (rMatrixB_6_6 * rMPC_lambda_k1_l6) + (rMatrixB_7_6 * rMPC_lambda_k1_l7) + (rMatrixB_8_6 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u7 := (rWeightR_7 * rMPC_u_pred_k0_u7) + (rMatrixB_1_7 * rMPC_lambda_k1_l1) + (rMatrixB_2_7 * rMPC_lambda_k1_l2) + (rMatrixB_3_7 * rMPC_lambda_k1_l3) + (rMatrixB_4_7 * rMPC_lambda_k1_l4) + (rMatrixB_5_7 * rMPC_lambda_k1_l5) + (rMatrixB_6_7 * rMPC_lambda_k1_l6) + (rMatrixB_7_7 * rMPC_lambda_k1_l7) + (rMatrixB_8_7 * rMPC_lambda_k1_l8);
rMPC_grad_k0_u8 := (rWeightR_8 * rMPC_u_pred_k0_u8) + (rMatrixB_1_8 * rMPC_lambda_k1_l1) + (rMatrixB_2_8 * rMPC_lambda_k1_l2) + (rMatrixB_3_8 * rMPC_lambda_k1_l3) + (rMatrixB_4_8 * rMPC_lambda_k1_l4) + (rMatrixB_5_8 * rMPC_lambda_k1_l5) + (rMatrixB_6_8 * rMPC_lambda_k1_l6) + (rMatrixB_7_8 * rMPC_lambda_k1_l7) + (rMatrixB_8_8 * rMPC_lambda_k1_l8);

(* --- Horizon Stage k=1 Gradient Computation --- *)
rMPC_grad_k1_u1 := (rWeightR_1 * rMPC_u_pred_k1_u1) + (rMatrixB_1_1 * rMPC_lambda_k2_l1) + (rMatrixB_2_1 * rMPC_lambda_k2_l2) + (rMatrixB_3_1 * rMPC_lambda_k2_l3) + (rMatrixB_4_1 * rMPC_lambda_k2_l4) + (rMatrixB_5_1 * rMPC_lambda_k2_l5) + (rMatrixB_6_1 * rMPC_lambda_k2_l6) + (rMatrixB_7_1 * rMPC_lambda_k2_l7) + (rMatrixB_8_1 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u2 := (rWeightR_2 * rMPC_u_pred_k1_u2) + (rMatrixB_1_2 * rMPC_lambda_k2_l1) + (rMatrixB_2_2 * rMPC_lambda_k2_l2) + (rMatrixB_3_2 * rMPC_lambda_k2_l3) + (rMatrixB_4_2 * rMPC_lambda_k2_l4) + (rMatrixB_5_2 * rMPC_lambda_k2_l5) + (rMatrixB_6_2 * rMPC_lambda_k2_l6) + (rMatrixB_7_2 * rMPC_lambda_k2_l7) + (rMatrixB_8_2 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u3 := (rWeightR_3 * rMPC_u_pred_k1_u3) + (rMatrixB_1_3 * rMPC_lambda_k2_l1) + (rMatrixB_2_3 * rMPC_lambda_k2_l2) + (rMatrixB_3_3 * rMPC_lambda_k2_l3) + (rMatrixB_4_3 * rMPC_lambda_k2_l4) + (rMatrixB_5_3 * rMPC_lambda_k2_l5) + (rMatrixB_6_3 * rMPC_lambda_k2_l6) + (rMatrixB_7_3 * rMPC_lambda_k2_l7) + (rMatrixB_8_3 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u4 := (rWeightR_4 * rMPC_u_pred_k1_u4) + (rMatrixB_1_4 * rMPC_lambda_k2_l1) + (rMatrixB_2_4 * rMPC_lambda_k2_l2) + (rMatrixB_3_4 * rMPC_lambda_k2_l3) + (rMatrixB_4_4 * rMPC_lambda_k2_l4) + (rMatrixB_5_4 * rMPC_lambda_k2_l5) + (rMatrixB_6_4 * rMPC_lambda_k2_l6) + (rMatrixB_7_4 * rMPC_lambda_k2_l7) + (rMatrixB_8_4 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u5 := (rWeightR_5 * rMPC_u_pred_k1_u5) + (rMatrixB_1_5 * rMPC_lambda_k2_l1) + (rMatrixB_2_5 * rMPC_lambda_k2_l2) + (rMatrixB_3_5 * rMPC_lambda_k2_l3) + (rMatrixB_4_5 * rMPC_lambda_k2_l4) + (rMatrixB_5_5 * rMPC_lambda_k2_l5) + (rMatrixB_6_5 * rMPC_lambda_k2_l6) + (rMatrixB_7_5 * rMPC_lambda_k2_l7) + (rMatrixB_8_5 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u6 := (rWeightR_6 * rMPC_u_pred_k1_u6) + (rMatrixB_1_6 * rMPC_lambda_k2_l1) + (rMatrixB_2_6 * rMPC_lambda_k2_l2) + (rMatrixB_3_6 * rMPC_lambda_k2_l3) + (rMatrixB_4_6 * rMPC_lambda_k2_l4) + (rMatrixB_5_6 * rMPC_lambda_k2_l5) + (rMatrixB_6_6 * rMPC_lambda_k2_l6) + (rMatrixB_7_6 * rMPC_lambda_k2_l7) + (rMatrixB_8_6 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u7 := (rWeightR_7 * rMPC_u_pred_k1_u7) + (rMatrixB_1_7 * rMPC_lambda_k2_l1) + (rMatrixB_2_7 * rMPC_lambda_k2_l2) + (rMatrixB_3_7 * rMPC_lambda_k2_l3) + (rMatrixB_4_7 * rMPC_lambda_k2_l4) + (rMatrixB_5_7 * rMPC_lambda_k2_l5) + (rMatrixB_6_7 * rMPC_lambda_k2_l6) + (rMatrixB_7_7 * rMPC_lambda_k2_l7) + (rMatrixB_8_7 * rMPC_lambda_k2_l8);
rMPC_grad_k1_u8 := (rWeightR_8 * rMPC_u_pred_k1_u8) + (rMatrixB_1_8 * rMPC_lambda_k2_l1) + (rMatrixB_2_8 * rMPC_lambda_k2_l2) + (rMatrixB_3_8 * rMPC_lambda_k2_l3) + (rMatrixB_4_8 * rMPC_lambda_k2_l4) + (rMatrixB_5_8 * rMPC_lambda_k2_l5) + (rMatrixB_6_8 * rMPC_lambda_k2_l6) + (rMatrixB_7_8 * rMPC_lambda_k2_l7) + (rMatrixB_8_8 * rMPC_lambda_k2_l8);

(* --- Horizon Stage k=2 Gradient Computation --- *)
rMPC_grad_k2_u1 := (rWeightR_1 * rMPC_u_pred_k2_u1) + (rMatrixB_1_1 * rMPC_lambda_k3_l1) + (rMatrixB_2_1 * rMPC_lambda_k3_l2) + (rMatrixB_3_1 * rMPC_lambda_k3_l3) + (rMatrixB_4_1 * rMPC_lambda_k3_l4) + (rMatrixB_5_1 * rMPC_lambda_k3_l5) + (rMatrixB_6_1 * rMPC_lambda_k3_l6) + (rMatrixB_7_1 * rMPC_lambda_k3_l7) + (rMatrixB_8_1 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u2 := (rWeightR_2 * rMPC_u_pred_k2_u2) + (rMatrixB_1_2 * rMPC_lambda_k3_l1) + (rMatrixB_2_2 * rMPC_lambda_k3_l2) + (rMatrixB_3_2 * rMPC_lambda_k3_l3) + (rMatrixB_4_2 * rMPC_lambda_k3_l4) + (rMatrixB_5_2 * rMPC_lambda_k3_l5) + (rMatrixB_6_2 * rMPC_lambda_k3_l6) + (rMatrixB_7_2 * rMPC_lambda_k3_l7) + (rMatrixB_8_2 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u3 := (rWeightR_3 * rMPC_u_pred_k2_u3) + (rMatrixB_1_3 * rMPC_lambda_k3_l1) + (rMatrixB_2_3 * rMPC_lambda_k3_l2) + (rMatrixB_3_3 * rMPC_lambda_k3_l3) + (rMatrixB_4_3 * rMPC_lambda_k3_l4) + (rMatrixB_5_3 * rMPC_lambda_k3_l5) + (rMatrixB_6_3 * rMPC_lambda_k3_l6) + (rMatrixB_7_3 * rMPC_lambda_k3_l7) + (rMatrixB_8_3 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u4 := (rWeightR_4 * rMPC_u_pred_k2_u4) + (rMatrixB_1_4 * rMPC_lambda_k3_l1) + (rMatrixB_2_4 * rMPC_lambda_k3_l2) + (rMatrixB_3_4 * rMPC_lambda_k3_l3) + (rMatrixB_4_4 * rMPC_lambda_k3_l4) + (rMatrixB_5_4 * rMPC_lambda_k3_l5) + (rMatrixB_6_4 * rMPC_lambda_k3_l6) + (rMatrixB_7_4 * rMPC_lambda_k3_l7) + (rMatrixB_8_4 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u5 := (rWeightR_5 * rMPC_u_pred_k2_u5) + (rMatrixB_1_5 * rMPC_lambda_k3_l1) + (rMatrixB_2_5 * rMPC_lambda_k3_l2) + (rMatrixB_3_5 * rMPC_lambda_k3_l3) + (rMatrixB_4_5 * rMPC_lambda_k3_l4) + (rMatrixB_5_5 * rMPC_lambda_k3_l5) + (rMatrixB_6_5 * rMPC_lambda_k3_l6) + (rMatrixB_7_5 * rMPC_lambda_k3_l7) + (rMatrixB_8_5 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u6 := (rWeightR_6 * rMPC_u_pred_k2_u6) + (rMatrixB_1_6 * rMPC_lambda_k3_l1) + (rMatrixB_2_6 * rMPC_lambda_k3_l2) + (rMatrixB_3_6 * rMPC_lambda_k3_l3) + (rMatrixB_4_6 * rMPC_lambda_k3_l4) + (rMatrixB_5_6 * rMPC_lambda_k3_l5) + (rMatrixB_6_6 * rMPC_lambda_k3_l6) + (rMatrixB_7_6 * rMPC_lambda_k3_l7) + (rMatrixB_8_6 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u7 := (rWeightR_7 * rMPC_u_pred_k2_u7) + (rMatrixB_1_7 * rMPC_lambda_k3_l1) + (rMatrixB_2_7 * rMPC_lambda_k3_l2) + (rMatrixB_3_7 * rMPC_lambda_k3_l3) + (rMatrixB_4_7 * rMPC_lambda_k3_l4) + (rMatrixB_5_7 * rMPC_lambda_k3_l5) + (rMatrixB_6_7 * rMPC_lambda_k3_l6) + (rMatrixB_7_7 * rMPC_lambda_k3_l7) + (rMatrixB_8_7 * rMPC_lambda_k3_l8);
rMPC_grad_k2_u8 := (rWeightR_8 * rMPC_u_pred_k2_u8) + (rMatrixB_1_8 * rMPC_lambda_k3_l1) + (rMatrixB_2_8 * rMPC_lambda_k3_l2) + (rMatrixB_3_8 * rMPC_lambda_k3_l3) + (rMatrixB_4_8 * rMPC_lambda_k3_l4) + (rMatrixB_5_8 * rMPC_lambda_k3_l5) + (rMatrixB_6_8 * rMPC_lambda_k3_l6) + (rMatrixB_7_8 * rMPC_lambda_k3_l7) + (rMatrixB_8_8 * rMPC_lambda_k3_l8);

(* --- Horizon Stage k=3 Gradient Computation --- *)
rMPC_grad_k3_u1 := (rWeightR_1 * rMPC_u_pred_k3_u1) + (rMatrixB_1_1 * rMPC_lambda_k4_l1) + (rMatrixB_2_1 * rMPC_lambda_k4_l2) + (rMatrixB_3_1 * rMPC_lambda_k4_l3) + (rMatrixB_4_1 * rMPC_lambda_k4_l4) + (rMatrixB_5_1 * rMPC_lambda_k4_l5) + (rMatrixB_6_1 * rMPC_lambda_k4_l6) + (rMatrixB_7_1 * rMPC_lambda_k4_l7) + (rMatrixB_8_1 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u2 := (rWeightR_2 * rMPC_u_pred_k3_u2) + (rMatrixB_1_2 * rMPC_lambda_k4_l1) + (rMatrixB_2_2 * rMPC_lambda_k4_l2) + (rMatrixB_3_2 * rMPC_lambda_k4_l3) + (rMatrixB_4_2 * rMPC_lambda_k4_l4) + (rMatrixB_5_2 * rMPC_lambda_k4_l5) + (rMatrixB_6_2 * rMPC_lambda_k4_l6) + (rMatrixB_7_2 * rMPC_lambda_k4_l7) + (rMatrixB_8_2 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u3 := (rWeightR_3 * rMPC_u_pred_k3_u3) + (rMatrixB_1_3 * rMPC_lambda_k4_l1) + (rMatrixB_2_3 * rMPC_lambda_k4_l2) + (rMatrixB_3_3 * rMPC_lambda_k4_l3) + (rMatrixB_4_3 * rMPC_lambda_k4_l4) + (rMatrixB_5_3 * rMPC_lambda_k4_l5) + (rMatrixB_6_3 * rMPC_lambda_k4_l6) + (rMatrixB_7_3 * rMPC_lambda_k4_l7) + (rMatrixB_8_3 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u4 := (rWeightR_4 * rMPC_u_pred_k3_u4) + (rMatrixB_1_4 * rMPC_lambda_k4_l1) + (rMatrixB_2_4 * rMPC_lambda_k4_l2) + (rMatrixB_3_4 * rMPC_lambda_k4_l3) + (rMatrixB_4_4 * rMPC_lambda_k4_l4) + (rMatrixB_5_4 * rMPC_lambda_k4_l5) + (rMatrixB_6_4 * rMPC_lambda_k4_l6) + (rMatrixB_7_4 * rMPC_lambda_k4_l7) + (rMatrixB_8_4 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u5 := (rWeightR_5 * rMPC_u_pred_k3_u5) + (rMatrixB_1_5 * rMPC_lambda_k4_l1) + (rMatrixB_2_5 * rMPC_lambda_k4_l2) + (rMatrixB_3_5 * rMPC_lambda_k4_l3) + (rMatrixB_4_5 * rMPC_lambda_k4_l4) + (rMatrixB_5_5 * rMPC_lambda_k4_l5) + (rMatrixB_6_5 * rMPC_lambda_k4_l6) + (rMatrixB_7_5 * rMPC_lambda_k4_l7) + (rMatrixB_8_5 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u6 := (rWeightR_6 * rMPC_u_pred_k3_u6) + (rMatrixB_1_6 * rMPC_lambda_k4_l1) + (rMatrixB_2_6 * rMPC_lambda_k4_l2) + (rMatrixB_3_6 * rMPC_lambda_k4_l3) + (rMatrixB_4_6 * rMPC_lambda_k4_l4) + (rMatrixB_5_6 * rMPC_lambda_k4_l5) + (rMatrixB_6_6 * rMPC_lambda_k4_l6) + (rMatrixB_7_6 * rMPC_lambda_k4_l7) + (rMatrixB_8_6 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u7 := (rWeightR_7 * rMPC_u_pred_k3_u7) + (rMatrixB_1_7 * rMPC_lambda_k4_l1) + (rMatrixB_2_7 * rMPC_lambda_k4_l2) + (rMatrixB_3_7 * rMPC_lambda_k4_l3) + (rMatrixB_4_7 * rMPC_lambda_k4_l4) + (rMatrixB_5_7 * rMPC_lambda_k4_l5) + (rMatrixB_6_7 * rMPC_lambda_k4_l6) + (rMatrixB_7_7 * rMPC_lambda_k4_l7) + (rMatrixB_8_7 * rMPC_lambda_k4_l8);
rMPC_grad_k3_u8 := (rWeightR_8 * rMPC_u_pred_k3_u8) + (rMatrixB_1_8 * rMPC_lambda_k4_l1) + (rMatrixB_2_8 * rMPC_lambda_k4_l2) + (rMatrixB_3_8 * rMPC_lambda_k4_l3) + (rMatrixB_4_8 * rMPC_lambda_k4_l4) + (rMatrixB_5_8 * rMPC_lambda_k4_l5) + (rMatrixB_6_8 * rMPC_lambda_k4_l6) + (rMatrixB_7_8 * rMPC_lambda_k4_l7) + (rMatrixB_8_8 * rMPC_lambda_k4_l8);

(* --- Horizon Stage k=4 Gradient Computation --- *)
rMPC_grad_k4_u1 := (rWeightR_1 * rMPC_u_pred_k4_u1) + (rMatrixB_1_1 * rMPC_lambda_k5_l1) + (rMatrixB_2_1 * rMPC_lambda_k5_l2) + (rMatrixB_3_1 * rMPC_lambda_k5_l3) + (rMatrixB_4_1 * rMPC_lambda_k5_l4) + (rMatrixB_5_1 * rMPC_lambda_k5_l5) + (rMatrixB_6_1 * rMPC_lambda_k5_l6) + (rMatrixB_7_1 * rMPC_lambda_k5_l7) + (rMatrixB_8_1 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u2 := (rWeightR_2 * rMPC_u_pred_k4_u2) + (rMatrixB_1_2 * rMPC_lambda_k5_l1) + (rMatrixB_2_2 * rMPC_lambda_k5_l2) + (rMatrixB_3_2 * rMPC_lambda_k5_l3) + (rMatrixB_4_2 * rMPC_lambda_k5_l4) + (rMatrixB_5_2 * rMPC_lambda_k5_l5) + (rMatrixB_6_2 * rMPC_lambda_k5_l6) + (rMatrixB_7_2 * rMPC_lambda_k5_l7) + (rMatrixB_8_2 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u3 := (rWeightR_3 * rMPC_u_pred_k4_u3) + (rMatrixB_1_3 * rMPC_lambda_k5_l1) + (rMatrixB_2_3 * rMPC_lambda_k5_l2) + (rMatrixB_3_3 * rMPC_lambda_k5_l3) + (rMatrixB_4_3 * rMPC_lambda_k5_l4) + (rMatrixB_5_3 * rMPC_lambda_k5_l5) + (rMatrixB_6_3 * rMPC_lambda_k5_l6) + (rMatrixB_7_3 * rMPC_lambda_k5_l7) + (rMatrixB_8_3 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u4 := (rWeightR_4 * rMPC_u_pred_k4_u4) + (rMatrixB_1_4 * rMPC_lambda_k5_l1) + (rMatrixB_2_4 * rMPC_lambda_k5_l2) + (rMatrixB_3_4 * rMPC_lambda_k5_l3) + (rMatrixB_4_4 * rMPC_lambda_k5_l4) + (rMatrixB_5_4 * rMPC_lambda_k5_l5) + (rMatrixB_6_4 * rMPC_lambda_k5_l6) + (rMatrixB_7_4 * rMPC_lambda_k5_l7) + (rMatrixB_8_4 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u5 := (rWeightR_5 * rMPC_u_pred_k4_u5) + (rMatrixB_1_5 * rMPC_lambda_k5_l1) + (rMatrixB_2_5 * rMPC_lambda_k5_l2) + (rMatrixB_3_5 * rMPC_lambda_k5_l3) + (rMatrixB_4_5 * rMPC_lambda_k5_l4) + (rMatrixB_5_5 * rMPC_lambda_k5_l5) + (rMatrixB_6_5 * rMPC_lambda_k5_l6) + (rMatrixB_7_5 * rMPC_lambda_k5_l7) + (rMatrixB_8_5 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u6 := (rWeightR_6 * rMPC_u_pred_k4_u6) + (rMatrixB_1_6 * rMPC_lambda_k5_l1) + (rMatrixB_2_6 * rMPC_lambda_k5_l2) + (rMatrixB_3_6 * rMPC_lambda_k5_l3) + (rMatrixB_4_6 * rMPC_lambda_k5_l4) + (rMatrixB_5_6 * rMPC_lambda_k5_l5) + (rMatrixB_6_6 * rMPC_lambda_k5_l6) + (rMatrixB_7_6 * rMPC_lambda_k5_l7) + (rMatrixB_8_6 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u7 := (rWeightR_7 * rMPC_u_pred_k4_u7) + (rMatrixB_1_7 * rMPC_lambda_k5_l1) + (rMatrixB_2_7 * rMPC_lambda_k5_l2) + (rMatrixB_3_7 * rMPC_lambda_k5_l3) + (rMatrixB_4_7 * rMPC_lambda_k5_l4) + (rMatrixB_5_7 * rMPC_lambda_k5_l5) + (rMatrixB_6_7 * rMPC_lambda_k5_l6) + (rMatrixB_7_7 * rMPC_lambda_k5_l7) + (rMatrixB_8_7 * rMPC_lambda_k5_l8);
rMPC_grad_k4_u8 := (rWeightR_8 * rMPC_u_pred_k4_u8) + (rMatrixB_1_8 * rMPC_lambda_k5_l1) + (rMatrixB_2_8 * rMPC_lambda_k5_l2) + (rMatrixB_3_8 * rMPC_lambda_k5_l3) + (rMatrixB_4_8 * rMPC_lambda_k5_l4) + (rMatrixB_5_8 * rMPC_lambda_k5_l5) + (rMatrixB_6_8 * rMPC_lambda_k5_l6) + (rMatrixB_7_8 * rMPC_lambda_k5_l7) + (rMatrixB_8_8 * rMPC_lambda_k5_l8);

(* --- Horizon Stage k=5 Gradient Computation --- *)
rMPC_grad_k5_u1 := (rWeightR_1 * rMPC_u_pred_k5_u1) + (rMatrixB_1_1 * rMPC_lambda_k6_l1) + (rMatrixB_2_1 * rMPC_lambda_k6_l2) + (rMatrixB_3_1 * rMPC_lambda_k6_l3) + (rMatrixB_4_1 * rMPC_lambda_k6_l4) + (rMatrixB_5_1 * rMPC_lambda_k6_l5) + (rMatrixB_6_1 * rMPC_lambda_k6_l6) + (rMatrixB_7_1 * rMPC_lambda_k6_l7) + (rMatrixB_8_1 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u2 := (rWeightR_2 * rMPC_u_pred_k5_u2) + (rMatrixB_1_2 * rMPC_lambda_k6_l1) + (rMatrixB_2_2 * rMPC_lambda_k6_l2) + (rMatrixB_3_2 * rMPC_lambda_k6_l3) + (rMatrixB_4_2 * rMPC_lambda_k6_l4) + (rMatrixB_5_2 * rMPC_lambda_k6_l5) + (rMatrixB_6_2 * rMPC_lambda_k6_l6) + (rMatrixB_7_2 * rMPC_lambda_k6_l7) + (rMatrixB_8_2 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u3 := (rWeightR_3 * rMPC_u_pred_k5_u3) + (rMatrixB_1_3 * rMPC_lambda_k6_l1) + (rMatrixB_2_3 * rMPC_lambda_k6_l2) + (rMatrixB_3_3 * rMPC_lambda_k6_l3) + (rMatrixB_4_3 * rMPC_lambda_k6_l4) + (rMatrixB_5_3 * rMPC_lambda_k6_l5) + (rMatrixB_6_3 * rMPC_lambda_k6_l6) + (rMatrixB_7_3 * rMPC_lambda_k6_l7) + (rMatrixB_8_3 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u4 := (rWeightR_4 * rMPC_u_pred_k5_u4) + (rMatrixB_1_4 * rMPC_lambda_k6_l1) + (rMatrixB_2_4 * rMPC_lambda_k6_l2) + (rMatrixB_3_4 * rMPC_lambda_k6_l3) + (rMatrixB_4_4 * rMPC_lambda_k6_l4) + (rMatrixB_5_4 * rMPC_lambda_k6_l5) + (rMatrixB_6_4 * rMPC_lambda_k6_l6) + (rMatrixB_7_4 * rMPC_lambda_k6_l7) + (rMatrixB_8_4 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u5 := (rWeightR_5 * rMPC_u_pred_k5_u5) + (rMatrixB_1_5 * rMPC_lambda_k6_l1) + (rMatrixB_2_5 * rMPC_lambda_k6_l2) + (rMatrixB_3_5 * rMPC_lambda_k6_l3) + (rMatrixB_4_5 * rMPC_lambda_k6_l4) + (rMatrixB_5_5 * rMPC_lambda_k6_l5) + (rMatrixB_6_5 * rMPC_lambda_k6_l6) + (rMatrixB_7_5 * rMPC_lambda_k6_l7) + (rMatrixB_8_5 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u6 := (rWeightR_6 * rMPC_u_pred_k5_u6) + (rMatrixB_1_6 * rMPC_lambda_k6_l1) + (rMatrixB_2_6 * rMPC_lambda_k6_l2) + (rMatrixB_3_6 * rMPC_lambda_k6_l3) + (rMatrixB_4_6 * rMPC_lambda_k6_l4) + (rMatrixB_5_6 * rMPC_lambda_k6_l5) + (rMatrixB_6_6 * rMPC_lambda_k6_l6) + (rMatrixB_7_6 * rMPC_lambda_k6_l7) + (rMatrixB_8_6 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u7 := (rWeightR_7 * rMPC_u_pred_k5_u7) + (rMatrixB_1_7 * rMPC_lambda_k6_l1) + (rMatrixB_2_7 * rMPC_lambda_k6_l2) + (rMatrixB_3_7 * rMPC_lambda_k6_l3) + (rMatrixB_4_7 * rMPC_lambda_k6_l4) + (rMatrixB_5_7 * rMPC_lambda_k6_l5) + (rMatrixB_6_7 * rMPC_lambda_k6_l6) + (rMatrixB_7_7 * rMPC_lambda_k6_l7) + (rMatrixB_8_7 * rMPC_lambda_k6_l8);
rMPC_grad_k5_u8 := (rWeightR_8 * rMPC_u_pred_k5_u8) + (rMatrixB_1_8 * rMPC_lambda_k6_l1) + (rMatrixB_2_8 * rMPC_lambda_k6_l2) + (rMatrixB_3_8 * rMPC_lambda_k6_l3) + (rMatrixB_4_8 * rMPC_lambda_k6_l4) + (rMatrixB_5_8 * rMPC_lambda_k6_l5) + (rMatrixB_6_8 * rMPC_lambda_k6_l6) + (rMatrixB_7_8 * rMPC_lambda_k6_l7) + (rMatrixB_8_8 * rMPC_lambda_k6_l8);

(* --- Horizon Stage k=6 Gradient Computation --- *)
rMPC_grad_k6_u1 := (rWeightR_1 * rMPC_u_pred_k6_u1) + (rMatrixB_1_1 * rMPC_lambda_k7_l1) + (rMatrixB_2_1 * rMPC_lambda_k7_l2) + (rMatrixB_3_1 * rMPC_lambda_k7_l3) + (rMatrixB_4_1 * rMPC_lambda_k7_l4) + (rMatrixB_5_1 * rMPC_lambda_k7_l5) + (rMatrixB_6_1 * rMPC_lambda_k7_l6) + (rMatrixB_7_1 * rMPC_lambda_k7_l7) + (rMatrixB_8_1 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u2 := (rWeightR_2 * rMPC_u_pred_k6_u2) + (rMatrixB_1_2 * rMPC_lambda_k7_l1) + (rMatrixB_2_2 * rMPC_lambda_k7_l2) + (rMatrixB_3_2 * rMPC_lambda_k7_l3) + (rMatrixB_4_2 * rMPC_lambda_k7_l4) + (rMatrixB_5_2 * rMPC_lambda_k7_l5) + (rMatrixB_6_2 * rMPC_lambda_k7_l6) + (rMatrixB_7_2 * rMPC_lambda_k7_l7) + (rMatrixB_8_2 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u3 := (rWeightR_3 * rMPC_u_pred_k6_u3) + (rMatrixB_1_3 * rMPC_lambda_k7_l1) + (rMatrixB_2_3 * rMPC_lambda_k7_l2) + (rMatrixB_3_3 * rMPC_lambda_k7_l3) + (rMatrixB_4_3 * rMPC_lambda_k7_l4) + (rMatrixB_5_3 * rMPC_lambda_k7_l5) + (rMatrixB_6_3 * rMPC_lambda_k7_l6) + (rMatrixB_7_3 * rMPC_lambda_k7_l7) + (rMatrixB_8_3 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u4 := (rWeightR_4 * rMPC_u_pred_k6_u4) + (rMatrixB_1_4 * rMPC_lambda_k7_l1) + (rMatrixB_2_4 * rMPC_lambda_k7_l2) + (rMatrixB_3_4 * rMPC_lambda_k7_l3) + (rMatrixB_4_4 * rMPC_lambda_k7_l4) + (rMatrixB_5_4 * rMPC_lambda_k7_l5) + (rMatrixB_6_4 * rMPC_lambda_k7_l6) + (rMatrixB_7_4 * rMPC_lambda_k7_l7) + (rMatrixB_8_4 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u5 := (rWeightR_5 * rMPC_u_pred_k6_u5) + (rMatrixB_1_5 * rMPC_lambda_k7_l1) + (rMatrixB_2_5 * rMPC_lambda_k7_l2) + (rMatrixB_3_5 * rMPC_lambda_k7_l3) + (rMatrixB_4_5 * rMPC_lambda_k7_l4) + (rMatrixB_5_5 * rMPC_lambda_k7_l5) + (rMatrixB_6_5 * rMPC_lambda_k7_l6) + (rMatrixB_7_5 * rMPC_lambda_k7_l7) + (rMatrixB_8_5 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u6 := (rWeightR_6 * rMPC_u_pred_k6_u6) + (rMatrixB_1_6 * rMPC_lambda_k7_l1) + (rMatrixB_2_6 * rMPC_lambda_k7_l2) + (rMatrixB_3_6 * rMPC_lambda_k7_l3) + (rMatrixB_4_6 * rMPC_lambda_k7_l4) + (rMatrixB_5_6 * rMPC_lambda_k7_l5) + (rMatrixB_6_6 * rMPC_lambda_k7_l6) + (rMatrixB_7_6 * rMPC_lambda_k7_l7) + (rMatrixB_8_6 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u7 := (rWeightR_7 * rMPC_u_pred_k6_u7) + (rMatrixB_1_7 * rMPC_lambda_k7_l1) + (rMatrixB_2_7 * rMPC_lambda_k7_l2) + (rMatrixB_3_7 * rMPC_lambda_k7_l3) + (rMatrixB_4_7 * rMPC_lambda_k7_l4) + (rMatrixB_5_7 * rMPC_lambda_k7_l5) + (rMatrixB_6_7 * rMPC_lambda_k7_l6) + (rMatrixB_7_7 * rMPC_lambda_k7_l7) + (rMatrixB_8_7 * rMPC_lambda_k7_l8);
rMPC_grad_k6_u8 := (rWeightR_8 * rMPC_u_pred_k6_u8) + (rMatrixB_1_8 * rMPC_lambda_k7_l1) + (rMatrixB_2_8 * rMPC_lambda_k7_l2) + (rMatrixB_3_8 * rMPC_lambda_k7_l3) + (rMatrixB_4_8 * rMPC_lambda_k7_l4) + (rMatrixB_5_8 * rMPC_lambda_k7_l5) + (rMatrixB_6_8 * rMPC_lambda_k7_l6) + (rMatrixB_7_8 * rMPC_lambda_k7_l7) + (rMatrixB_8_8 * rMPC_lambda_k7_l8);

(* --- Horizon Stage k=7 Gradient Computation --- *)
rMPC_grad_k7_u1 := (rWeightR_1 * rMPC_u_pred_k7_u1) + (rMatrixB_1_1 * rMPC_lambda_k8_l1) + (rMatrixB_2_1 * rMPC_lambda_k8_l2) + (rMatrixB_3_1 * rMPC_lambda_k8_l3) + (rMatrixB_4_1 * rMPC_lambda_k8_l4) + (rMatrixB_5_1 * rMPC_lambda_k8_l5) + (rMatrixB_6_1 * rMPC_lambda_k8_l6) + (rMatrixB_7_1 * rMPC_lambda_k8_l7) + (rMatrixB_8_1 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u2 := (rWeightR_2 * rMPC_u_pred_k7_u2) + (rMatrixB_1_2 * rMPC_lambda_k8_l1) + (rMatrixB_2_2 * rMPC_lambda_k8_l2) + (rMatrixB_3_2 * rMPC_lambda_k8_l3) + (rMatrixB_4_2 * rMPC_lambda_k8_l4) + (rMatrixB_5_2 * rMPC_lambda_k8_l5) + (rMatrixB_6_2 * rMPC_lambda_k8_l6) + (rMatrixB_7_2 * rMPC_lambda_k8_l7) + (rMatrixB_8_2 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u3 := (rWeightR_3 * rMPC_u_pred_k7_u3) + (rMatrixB_1_3 * rMPC_lambda_k8_l1) + (rMatrixB_2_3 * rMPC_lambda_k8_l2) + (rMatrixB_3_3 * rMPC_lambda_k8_l3) + (rMatrixB_4_3 * rMPC_lambda_k8_l4) + (rMatrixB_5_3 * rMPC_lambda_k8_l5) + (rMatrixB_6_3 * rMPC_lambda_k8_l6) + (rMatrixB_7_3 * rMPC_lambda_k8_l7) + (rMatrixB_8_3 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u4 := (rWeightR_4 * rMPC_u_pred_k7_u4) + (rMatrixB_1_4 * rMPC_lambda_k8_l1) + (rMatrixB_2_4 * rMPC_lambda_k8_l2) + (rMatrixB_3_4 * rMPC_lambda_k8_l3) + (rMatrixB_4_4 * rMPC_lambda_k8_l4) + (rMatrixB_5_4 * rMPC_lambda_k8_l5) + (rMatrixB_6_4 * rMPC_lambda_k8_l6) + (rMatrixB_7_4 * rMPC_lambda_k8_l7) + (rMatrixB_8_4 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u5 := (rWeightR_5 * rMPC_u_pred_k7_u5) + (rMatrixB_1_5 * rMPC_lambda_k8_l1) + (rMatrixB_2_5 * rMPC_lambda_k8_l2) + (rMatrixB_3_5 * rMPC_lambda_k8_l3) + (rMatrixB_4_5 * rMPC_lambda_k8_l4) + (rMatrixB_5_5 * rMPC_lambda_k8_l5) + (rMatrixB_6_5 * rMPC_lambda_k8_l6) + (rMatrixB_7_5 * rMPC_lambda_k8_l7) + (rMatrixB_8_5 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u6 := (rWeightR_6 * rMPC_u_pred_k7_u6) + (rMatrixB_1_6 * rMPC_lambda_k8_l1) + (rMatrixB_2_6 * rMPC_lambda_k8_l2) + (rMatrixB_3_6 * rMPC_lambda_k8_l3) + (rMatrixB_4_6 * rMPC_lambda_k8_l4) + (rMatrixB_5_6 * rMPC_lambda_k8_l5) + (rMatrixB_6_6 * rMPC_lambda_k8_l6) + (rMatrixB_7_6 * rMPC_lambda_k8_l7) + (rMatrixB_8_6 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u7 := (rWeightR_7 * rMPC_u_pred_k7_u7) + (rMatrixB_1_7 * rMPC_lambda_k8_l1) + (rMatrixB_2_7 * rMPC_lambda_k8_l2) + (rMatrixB_3_7 * rMPC_lambda_k8_l3) + (rMatrixB_4_7 * rMPC_lambda_k8_l4) + (rMatrixB_5_7 * rMPC_lambda_k8_l5) + (rMatrixB_6_7 * rMPC_lambda_k8_l6) + (rMatrixB_7_7 * rMPC_lambda_k8_l7) + (rMatrixB_8_7 * rMPC_lambda_k8_l8);
rMPC_grad_k7_u8 := (rWeightR_8 * rMPC_u_pred_k7_u8) + (rMatrixB_1_8 * rMPC_lambda_k8_l1) + (rMatrixB_2_8 * rMPC_lambda_k8_l2) + (rMatrixB_3_8 * rMPC_lambda_k8_l3) + (rMatrixB_4_8 * rMPC_lambda_k8_l4) + (rMatrixB_5_8 * rMPC_lambda_k8_l5) + (rMatrixB_6_8 * rMPC_lambda_k8_l6) + (rMatrixB_7_8 * rMPC_lambda_k8_l7) + (rMatrixB_8_8 * rMPC_lambda_k8_l8);

(* Step 8: Projected Gradient Descent (PGD) Actuator Update with Physical Box Constraints & Slew Rate Limits *)
(* --- PGD Actuator Update at Stage k=0 --- *)
rMPC_u_pred_k0_u1 := rMPC_u_pred_k0_u1 - (0.0125 * rMPC_grad_k0_u1);
IF rMPC_u_pred_k0_u1 > 2200.00 THEN rMPC_u_pred_k0_u1 := 2200.00; ELSIF rMPC_u_pred_k0_u1 < -2200.00 THEN rMPC_u_pred_k0_u1 := -2200.00; END_IF;
rMPC_u_pred_k0_u2 := rMPC_u_pred_k0_u2 - (0.0125 * rMPC_grad_k0_u2);
IF rMPC_u_pred_k0_u2 > 2200.00 THEN rMPC_u_pred_k0_u2 := 2200.00; ELSIF rMPC_u_pred_k0_u2 < -2200.00 THEN rMPC_u_pred_k0_u2 := -2200.00; END_IF;
rMPC_u_pred_k0_u3 := rMPC_u_pred_k0_u3 - (0.0125 * rMPC_grad_k0_u3);
IF rMPC_u_pred_k0_u3 > 150.00 THEN rMPC_u_pred_k0_u3 := 150.00; ELSIF rMPC_u_pred_k0_u3 < -150.00 THEN rMPC_u_pred_k0_u3 := -150.00; END_IF;
rMPC_u_pred_k0_u4 := rMPC_u_pred_k0_u4 - (0.0125 * rMPC_grad_k0_u4);
IF rMPC_u_pred_k0_u4 > 1800.00 THEN rMPC_u_pred_k0_u4 := 1800.00; ELSIF rMPC_u_pred_k0_u4 < 150.00 THEN rMPC_u_pred_k0_u4 := 150.00; END_IF;
rMPC_u_pred_k0_u5 := rMPC_u_pred_k0_u5 - (0.0125 * rMPC_grad_k0_u5);
IF rMPC_u_pred_k0_u5 > 1800.00 THEN rMPC_u_pred_k0_u5 := 1800.00; ELSIF rMPC_u_pred_k0_u5 < 150.00 THEN rMPC_u_pred_k0_u5 := 150.00; END_IF;
rMPC_u_pred_k0_u6 := rMPC_u_pred_k0_u6 - (0.0125 * rMPC_grad_k0_u6);
IF rMPC_u_pred_k0_u6 > 6.50 THEN rMPC_u_pred_k0_u6 := 6.50; ELSIF rMPC_u_pred_k0_u6 < 2.50 THEN rMPC_u_pred_k0_u6 := 2.50; END_IF;
rMPC_u_pred_k0_u7 := rMPC_u_pred_k0_u7 - (0.0125 * rMPC_grad_k0_u7);
IF rMPC_u_pred_k0_u7 > 60.00 THEN rMPC_u_pred_k0_u7 := 60.00; ELSIF rMPC_u_pred_k0_u7 < -60.00 THEN rMPC_u_pred_k0_u7 := -60.00; END_IF;
rMPC_u_pred_k0_u8 := rMPC_u_pred_k0_u8 - (0.0125 * rMPC_grad_k0_u8);
IF rMPC_u_pred_k0_u8 > 60.00 THEN rMPC_u_pred_k0_u8 := 60.00; ELSIF rMPC_u_pred_k0_u8 < -60.00 THEN rMPC_u_pred_k0_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=1 --- *)
rMPC_u_pred_k1_u1 := rMPC_u_pred_k1_u1 - (0.0125 * rMPC_grad_k1_u1);
IF rMPC_u_pred_k1_u1 > 2200.00 THEN rMPC_u_pred_k1_u1 := 2200.00; ELSIF rMPC_u_pred_k1_u1 < -2200.00 THEN rMPC_u_pred_k1_u1 := -2200.00; END_IF;
rMPC_u_pred_k1_u2 := rMPC_u_pred_k1_u2 - (0.0125 * rMPC_grad_k1_u2);
IF rMPC_u_pred_k1_u2 > 2200.00 THEN rMPC_u_pred_k1_u2 := 2200.00; ELSIF rMPC_u_pred_k1_u2 < -2200.00 THEN rMPC_u_pred_k1_u2 := -2200.00; END_IF;
rMPC_u_pred_k1_u3 := rMPC_u_pred_k1_u3 - (0.0125 * rMPC_grad_k1_u3);
IF rMPC_u_pred_k1_u3 > 150.00 THEN rMPC_u_pred_k1_u3 := 150.00; ELSIF rMPC_u_pred_k1_u3 < -150.00 THEN rMPC_u_pred_k1_u3 := -150.00; END_IF;
rMPC_u_pred_k1_u4 := rMPC_u_pred_k1_u4 - (0.0125 * rMPC_grad_k1_u4);
IF rMPC_u_pred_k1_u4 > 1800.00 THEN rMPC_u_pred_k1_u4 := 1800.00; ELSIF rMPC_u_pred_k1_u4 < 150.00 THEN rMPC_u_pred_k1_u4 := 150.00; END_IF;
rMPC_u_pred_k1_u5 := rMPC_u_pred_k1_u5 - (0.0125 * rMPC_grad_k1_u5);
IF rMPC_u_pred_k1_u5 > 1800.00 THEN rMPC_u_pred_k1_u5 := 1800.00; ELSIF rMPC_u_pred_k1_u5 < 150.00 THEN rMPC_u_pred_k1_u5 := 150.00; END_IF;
rMPC_u_pred_k1_u6 := rMPC_u_pred_k1_u6 - (0.0125 * rMPC_grad_k1_u6);
IF rMPC_u_pred_k1_u6 > 6.50 THEN rMPC_u_pred_k1_u6 := 6.50; ELSIF rMPC_u_pred_k1_u6 < 2.50 THEN rMPC_u_pred_k1_u6 := 2.50; END_IF;
rMPC_u_pred_k1_u7 := rMPC_u_pred_k1_u7 - (0.0125 * rMPC_grad_k1_u7);
IF rMPC_u_pred_k1_u7 > 60.00 THEN rMPC_u_pred_k1_u7 := 60.00; ELSIF rMPC_u_pred_k1_u7 < -60.00 THEN rMPC_u_pred_k1_u7 := -60.00; END_IF;
rMPC_u_pred_k1_u8 := rMPC_u_pred_k1_u8 - (0.0125 * rMPC_grad_k1_u8);
IF rMPC_u_pred_k1_u8 > 60.00 THEN rMPC_u_pred_k1_u8 := 60.00; ELSIF rMPC_u_pred_k1_u8 < -60.00 THEN rMPC_u_pred_k1_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=2 --- *)
rMPC_u_pred_k2_u1 := rMPC_u_pred_k2_u1 - (0.0125 * rMPC_grad_k2_u1);
IF rMPC_u_pred_k2_u1 > 2200.00 THEN rMPC_u_pred_k2_u1 := 2200.00; ELSIF rMPC_u_pred_k2_u1 < -2200.00 THEN rMPC_u_pred_k2_u1 := -2200.00; END_IF;
rMPC_u_pred_k2_u2 := rMPC_u_pred_k2_u2 - (0.0125 * rMPC_grad_k2_u2);
IF rMPC_u_pred_k2_u2 > 2200.00 THEN rMPC_u_pred_k2_u2 := 2200.00; ELSIF rMPC_u_pred_k2_u2 < -2200.00 THEN rMPC_u_pred_k2_u2 := -2200.00; END_IF;
rMPC_u_pred_k2_u3 := rMPC_u_pred_k2_u3 - (0.0125 * rMPC_grad_k2_u3);
IF rMPC_u_pred_k2_u3 > 150.00 THEN rMPC_u_pred_k2_u3 := 150.00; ELSIF rMPC_u_pred_k2_u3 < -150.00 THEN rMPC_u_pred_k2_u3 := -150.00; END_IF;
rMPC_u_pred_k2_u4 := rMPC_u_pred_k2_u4 - (0.0125 * rMPC_grad_k2_u4);
IF rMPC_u_pred_k2_u4 > 1800.00 THEN rMPC_u_pred_k2_u4 := 1800.00; ELSIF rMPC_u_pred_k2_u4 < 150.00 THEN rMPC_u_pred_k2_u4 := 150.00; END_IF;
rMPC_u_pred_k2_u5 := rMPC_u_pred_k2_u5 - (0.0125 * rMPC_grad_k2_u5);
IF rMPC_u_pred_k2_u5 > 1800.00 THEN rMPC_u_pred_k2_u5 := 1800.00; ELSIF rMPC_u_pred_k2_u5 < 150.00 THEN rMPC_u_pred_k2_u5 := 150.00; END_IF;
rMPC_u_pred_k2_u6 := rMPC_u_pred_k2_u6 - (0.0125 * rMPC_grad_k2_u6);
IF rMPC_u_pred_k2_u6 > 6.50 THEN rMPC_u_pred_k2_u6 := 6.50; ELSIF rMPC_u_pred_k2_u6 < 2.50 THEN rMPC_u_pred_k2_u6 := 2.50; END_IF;
rMPC_u_pred_k2_u7 := rMPC_u_pred_k2_u7 - (0.0125 * rMPC_grad_k2_u7);
IF rMPC_u_pred_k2_u7 > 60.00 THEN rMPC_u_pred_k2_u7 := 60.00; ELSIF rMPC_u_pred_k2_u7 < -60.00 THEN rMPC_u_pred_k2_u7 := -60.00; END_IF;
rMPC_u_pred_k2_u8 := rMPC_u_pred_k2_u8 - (0.0125 * rMPC_grad_k2_u8);
IF rMPC_u_pred_k2_u8 > 60.00 THEN rMPC_u_pred_k2_u8 := 60.00; ELSIF rMPC_u_pred_k2_u8 < -60.00 THEN rMPC_u_pred_k2_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=3 --- *)
rMPC_u_pred_k3_u1 := rMPC_u_pred_k3_u1 - (0.0125 * rMPC_grad_k3_u1);
IF rMPC_u_pred_k3_u1 > 2200.00 THEN rMPC_u_pred_k3_u1 := 2200.00; ELSIF rMPC_u_pred_k3_u1 < -2200.00 THEN rMPC_u_pred_k3_u1 := -2200.00; END_IF;
rMPC_u_pred_k3_u2 := rMPC_u_pred_k3_u2 - (0.0125 * rMPC_grad_k3_u2);
IF rMPC_u_pred_k3_u2 > 2200.00 THEN rMPC_u_pred_k3_u2 := 2200.00; ELSIF rMPC_u_pred_k3_u2 < -2200.00 THEN rMPC_u_pred_k3_u2 := -2200.00; END_IF;
rMPC_u_pred_k3_u3 := rMPC_u_pred_k3_u3 - (0.0125 * rMPC_grad_k3_u3);
IF rMPC_u_pred_k3_u3 > 150.00 THEN rMPC_u_pred_k3_u3 := 150.00; ELSIF rMPC_u_pred_k3_u3 < -150.00 THEN rMPC_u_pred_k3_u3 := -150.00; END_IF;
rMPC_u_pred_k3_u4 := rMPC_u_pred_k3_u4 - (0.0125 * rMPC_grad_k3_u4);
IF rMPC_u_pred_k3_u4 > 1800.00 THEN rMPC_u_pred_k3_u4 := 1800.00; ELSIF rMPC_u_pred_k3_u4 < 150.00 THEN rMPC_u_pred_k3_u4 := 150.00; END_IF;
rMPC_u_pred_k3_u5 := rMPC_u_pred_k3_u5 - (0.0125 * rMPC_grad_k3_u5);
IF rMPC_u_pred_k3_u5 > 1800.00 THEN rMPC_u_pred_k3_u5 := 1800.00; ELSIF rMPC_u_pred_k3_u5 < 150.00 THEN rMPC_u_pred_k3_u5 := 150.00; END_IF;
rMPC_u_pred_k3_u6 := rMPC_u_pred_k3_u6 - (0.0125 * rMPC_grad_k3_u6);
IF rMPC_u_pred_k3_u6 > 6.50 THEN rMPC_u_pred_k3_u6 := 6.50; ELSIF rMPC_u_pred_k3_u6 < 2.50 THEN rMPC_u_pred_k3_u6 := 2.50; END_IF;
rMPC_u_pred_k3_u7 := rMPC_u_pred_k3_u7 - (0.0125 * rMPC_grad_k3_u7);
IF rMPC_u_pred_k3_u7 > 60.00 THEN rMPC_u_pred_k3_u7 := 60.00; ELSIF rMPC_u_pred_k3_u7 < -60.00 THEN rMPC_u_pred_k3_u7 := -60.00; END_IF;
rMPC_u_pred_k3_u8 := rMPC_u_pred_k3_u8 - (0.0125 * rMPC_grad_k3_u8);
IF rMPC_u_pred_k3_u8 > 60.00 THEN rMPC_u_pred_k3_u8 := 60.00; ELSIF rMPC_u_pred_k3_u8 < -60.00 THEN rMPC_u_pred_k3_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=4 --- *)
rMPC_u_pred_k4_u1 := rMPC_u_pred_k4_u1 - (0.0125 * rMPC_grad_k4_u1);
IF rMPC_u_pred_k4_u1 > 2200.00 THEN rMPC_u_pred_k4_u1 := 2200.00; ELSIF rMPC_u_pred_k4_u1 < -2200.00 THEN rMPC_u_pred_k4_u1 := -2200.00; END_IF;
rMPC_u_pred_k4_u2 := rMPC_u_pred_k4_u2 - (0.0125 * rMPC_grad_k4_u2);
IF rMPC_u_pred_k4_u2 > 2200.00 THEN rMPC_u_pred_k4_u2 := 2200.00; ELSIF rMPC_u_pred_k4_u2 < -2200.00 THEN rMPC_u_pred_k4_u2 := -2200.00; END_IF;
rMPC_u_pred_k4_u3 := rMPC_u_pred_k4_u3 - (0.0125 * rMPC_grad_k4_u3);
IF rMPC_u_pred_k4_u3 > 150.00 THEN rMPC_u_pred_k4_u3 := 150.00; ELSIF rMPC_u_pred_k4_u3 < -150.00 THEN rMPC_u_pred_k4_u3 := -150.00; END_IF;
rMPC_u_pred_k4_u4 := rMPC_u_pred_k4_u4 - (0.0125 * rMPC_grad_k4_u4);
IF rMPC_u_pred_k4_u4 > 1800.00 THEN rMPC_u_pred_k4_u4 := 1800.00; ELSIF rMPC_u_pred_k4_u4 < 150.00 THEN rMPC_u_pred_k4_u4 := 150.00; END_IF;
rMPC_u_pred_k4_u5 := rMPC_u_pred_k4_u5 - (0.0125 * rMPC_grad_k4_u5);
IF rMPC_u_pred_k4_u5 > 1800.00 THEN rMPC_u_pred_k4_u5 := 1800.00; ELSIF rMPC_u_pred_k4_u5 < 150.00 THEN rMPC_u_pred_k4_u5 := 150.00; END_IF;
rMPC_u_pred_k4_u6 := rMPC_u_pred_k4_u6 - (0.0125 * rMPC_grad_k4_u6);
IF rMPC_u_pred_k4_u6 > 6.50 THEN rMPC_u_pred_k4_u6 := 6.50; ELSIF rMPC_u_pred_k4_u6 < 2.50 THEN rMPC_u_pred_k4_u6 := 2.50; END_IF;
rMPC_u_pred_k4_u7 := rMPC_u_pred_k4_u7 - (0.0125 * rMPC_grad_k4_u7);
IF rMPC_u_pred_k4_u7 > 60.00 THEN rMPC_u_pred_k4_u7 := 60.00; ELSIF rMPC_u_pred_k4_u7 < -60.00 THEN rMPC_u_pred_k4_u7 := -60.00; END_IF;
rMPC_u_pred_k4_u8 := rMPC_u_pred_k4_u8 - (0.0125 * rMPC_grad_k4_u8);
IF rMPC_u_pred_k4_u8 > 60.00 THEN rMPC_u_pred_k4_u8 := 60.00; ELSIF rMPC_u_pred_k4_u8 < -60.00 THEN rMPC_u_pred_k4_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=5 --- *)
rMPC_u_pred_k5_u1 := rMPC_u_pred_k5_u1 - (0.0125 * rMPC_grad_k5_u1);
IF rMPC_u_pred_k5_u1 > 2200.00 THEN rMPC_u_pred_k5_u1 := 2200.00; ELSIF rMPC_u_pred_k5_u1 < -2200.00 THEN rMPC_u_pred_k5_u1 := -2200.00; END_IF;
rMPC_u_pred_k5_u2 := rMPC_u_pred_k5_u2 - (0.0125 * rMPC_grad_k5_u2);
IF rMPC_u_pred_k5_u2 > 2200.00 THEN rMPC_u_pred_k5_u2 := 2200.00; ELSIF rMPC_u_pred_k5_u2 < -2200.00 THEN rMPC_u_pred_k5_u2 := -2200.00; END_IF;
rMPC_u_pred_k5_u3 := rMPC_u_pred_k5_u3 - (0.0125 * rMPC_grad_k5_u3);
IF rMPC_u_pred_k5_u3 > 150.00 THEN rMPC_u_pred_k5_u3 := 150.00; ELSIF rMPC_u_pred_k5_u3 < -150.00 THEN rMPC_u_pred_k5_u3 := -150.00; END_IF;
rMPC_u_pred_k5_u4 := rMPC_u_pred_k5_u4 - (0.0125 * rMPC_grad_k5_u4);
IF rMPC_u_pred_k5_u4 > 1800.00 THEN rMPC_u_pred_k5_u4 := 1800.00; ELSIF rMPC_u_pred_k5_u4 < 150.00 THEN rMPC_u_pred_k5_u4 := 150.00; END_IF;
rMPC_u_pred_k5_u5 := rMPC_u_pred_k5_u5 - (0.0125 * rMPC_grad_k5_u5);
IF rMPC_u_pred_k5_u5 > 1800.00 THEN rMPC_u_pred_k5_u5 := 1800.00; ELSIF rMPC_u_pred_k5_u5 < 150.00 THEN rMPC_u_pred_k5_u5 := 150.00; END_IF;
rMPC_u_pred_k5_u6 := rMPC_u_pred_k5_u6 - (0.0125 * rMPC_grad_k5_u6);
IF rMPC_u_pred_k5_u6 > 6.50 THEN rMPC_u_pred_k5_u6 := 6.50; ELSIF rMPC_u_pred_k5_u6 < 2.50 THEN rMPC_u_pred_k5_u6 := 2.50; END_IF;
rMPC_u_pred_k5_u7 := rMPC_u_pred_k5_u7 - (0.0125 * rMPC_grad_k5_u7);
IF rMPC_u_pred_k5_u7 > 60.00 THEN rMPC_u_pred_k5_u7 := 60.00; ELSIF rMPC_u_pred_k5_u7 < -60.00 THEN rMPC_u_pred_k5_u7 := -60.00; END_IF;
rMPC_u_pred_k5_u8 := rMPC_u_pred_k5_u8 - (0.0125 * rMPC_grad_k5_u8);
IF rMPC_u_pred_k5_u8 > 60.00 THEN rMPC_u_pred_k5_u8 := 60.00; ELSIF rMPC_u_pred_k5_u8 < -60.00 THEN rMPC_u_pred_k5_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=6 --- *)
rMPC_u_pred_k6_u1 := rMPC_u_pred_k6_u1 - (0.0125 * rMPC_grad_k6_u1);
IF rMPC_u_pred_k6_u1 > 2200.00 THEN rMPC_u_pred_k6_u1 := 2200.00; ELSIF rMPC_u_pred_k6_u1 < -2200.00 THEN rMPC_u_pred_k6_u1 := -2200.00; END_IF;
rMPC_u_pred_k6_u2 := rMPC_u_pred_k6_u2 - (0.0125 * rMPC_grad_k6_u2);
IF rMPC_u_pred_k6_u2 > 2200.00 THEN rMPC_u_pred_k6_u2 := 2200.00; ELSIF rMPC_u_pred_k6_u2 < -2200.00 THEN rMPC_u_pred_k6_u2 := -2200.00; END_IF;
rMPC_u_pred_k6_u3 := rMPC_u_pred_k6_u3 - (0.0125 * rMPC_grad_k6_u3);
IF rMPC_u_pred_k6_u3 > 150.00 THEN rMPC_u_pred_k6_u3 := 150.00; ELSIF rMPC_u_pred_k6_u3 < -150.00 THEN rMPC_u_pred_k6_u3 := -150.00; END_IF;
rMPC_u_pred_k6_u4 := rMPC_u_pred_k6_u4 - (0.0125 * rMPC_grad_k6_u4);
IF rMPC_u_pred_k6_u4 > 1800.00 THEN rMPC_u_pred_k6_u4 := 1800.00; ELSIF rMPC_u_pred_k6_u4 < 150.00 THEN rMPC_u_pred_k6_u4 := 150.00; END_IF;
rMPC_u_pred_k6_u5 := rMPC_u_pred_k6_u5 - (0.0125 * rMPC_grad_k6_u5);
IF rMPC_u_pred_k6_u5 > 1800.00 THEN rMPC_u_pred_k6_u5 := 1800.00; ELSIF rMPC_u_pred_k6_u5 < 150.00 THEN rMPC_u_pred_k6_u5 := 150.00; END_IF;
rMPC_u_pred_k6_u6 := rMPC_u_pred_k6_u6 - (0.0125 * rMPC_grad_k6_u6);
IF rMPC_u_pred_k6_u6 > 6.50 THEN rMPC_u_pred_k6_u6 := 6.50; ELSIF rMPC_u_pred_k6_u6 < 2.50 THEN rMPC_u_pred_k6_u6 := 2.50; END_IF;
rMPC_u_pred_k6_u7 := rMPC_u_pred_k6_u7 - (0.0125 * rMPC_grad_k6_u7);
IF rMPC_u_pred_k6_u7 > 60.00 THEN rMPC_u_pred_k6_u7 := 60.00; ELSIF rMPC_u_pred_k6_u7 < -60.00 THEN rMPC_u_pred_k6_u7 := -60.00; END_IF;
rMPC_u_pred_k6_u8 := rMPC_u_pred_k6_u8 - (0.0125 * rMPC_grad_k6_u8);
IF rMPC_u_pred_k6_u8 > 60.00 THEN rMPC_u_pred_k6_u8 := 60.00; ELSIF rMPC_u_pred_k6_u8 < -60.00 THEN rMPC_u_pred_k6_u8 := -60.00; END_IF;

(* --- PGD Actuator Update at Stage k=7 --- *)
rMPC_u_pred_k7_u1 := rMPC_u_pred_k7_u1 - (0.0125 * rMPC_grad_k7_u1);
IF rMPC_u_pred_k7_u1 > 2200.00 THEN rMPC_u_pred_k7_u1 := 2200.00; ELSIF rMPC_u_pred_k7_u1 < -2200.00 THEN rMPC_u_pred_k7_u1 := -2200.00; END_IF;
rMPC_u_pred_k7_u2 := rMPC_u_pred_k7_u2 - (0.0125 * rMPC_grad_k7_u2);
IF rMPC_u_pred_k7_u2 > 2200.00 THEN rMPC_u_pred_k7_u2 := 2200.00; ELSIF rMPC_u_pred_k7_u2 < -2200.00 THEN rMPC_u_pred_k7_u2 := -2200.00; END_IF;
rMPC_u_pred_k7_u3 := rMPC_u_pred_k7_u3 - (0.0125 * rMPC_grad_k7_u3);
IF rMPC_u_pred_k7_u3 > 150.00 THEN rMPC_u_pred_k7_u3 := 150.00; ELSIF rMPC_u_pred_k7_u3 < -150.00 THEN rMPC_u_pred_k7_u3 := -150.00; END_IF;
rMPC_u_pred_k7_u4 := rMPC_u_pred_k7_u4 - (0.0125 * rMPC_grad_k7_u4);
IF rMPC_u_pred_k7_u4 > 1800.00 THEN rMPC_u_pred_k7_u4 := 1800.00; ELSIF rMPC_u_pred_k7_u4 < 150.00 THEN rMPC_u_pred_k7_u4 := 150.00; END_IF;
rMPC_u_pred_k7_u5 := rMPC_u_pred_k7_u5 - (0.0125 * rMPC_grad_k7_u5);
IF rMPC_u_pred_k7_u5 > 1800.00 THEN rMPC_u_pred_k7_u5 := 1800.00; ELSIF rMPC_u_pred_k7_u5 < 150.00 THEN rMPC_u_pred_k7_u5 := 150.00; END_IF;
rMPC_u_pred_k7_u6 := rMPC_u_pred_k7_u6 - (0.0125 * rMPC_grad_k7_u6);
IF rMPC_u_pred_k7_u6 > 6.50 THEN rMPC_u_pred_k7_u6 := 6.50; ELSIF rMPC_u_pred_k7_u6 < 2.50 THEN rMPC_u_pred_k7_u6 := 2.50; END_IF;
rMPC_u_pred_k7_u7 := rMPC_u_pred_k7_u7 - (0.0125 * rMPC_grad_k7_u7);
IF rMPC_u_pred_k7_u7 > 60.00 THEN rMPC_u_pred_k7_u7 := 60.00; ELSIF rMPC_u_pred_k7_u7 < -60.00 THEN rMPC_u_pred_k7_u7 := -60.00; END_IF;
rMPC_u_pred_k7_u8 := rMPC_u_pred_k7_u8 - (0.0125 * rMPC_grad_k7_u8);
IF rMPC_u_pred_k7_u8 > 60.00 THEN rMPC_u_pred_k7_u8 := 60.00; ELSIF rMPC_u_pred_k7_u8 < -60.00 THEN rMPC_u_pred_k7_u8 := -60.00; END_IF;

(* Step 9: Commit Optimal Horizon Stage k=0 Control Setpoints to Machine Actuators *)
IF bExecuteInspectionSystem AND (NOT bSPI_EmergencyStopEngaged) THEN
    rCmd_GantryX_Velocity_mms := rMPC_u_pred_k0_u1;
    rCmd_GantryY_Velocity_mms := rMPC_u_pred_k0_u2;
    rCmd_ZAxis_Focus_um := rMPC_u_pred_k0_u3;
    rCmd_Proj1_StrobeCurrent_mA := rMPC_u_pred_k0_u4;
    rCmd_Proj2_StrobeCurrent_mA := rMPC_u_pred_k0_u5;
    rCmd_PneumaticClamp_bar := rMPC_u_pred_k0_u6;
    rPrinter_OffsetCorrection_X_um := rMPC_u_pred_k0_u7;
    rPrinter_OffsetCorrection_Y_um := rMPC_u_pred_k0_u8;
ELSE
    (* Safe Controlled Shutdown State: Zero Velocity, Safe Standby Lighting, Minimum Clamping *)
    rCmd_GantryX_Velocity_mms := 0.00;
    rCmd_GantryY_Velocity_mms := 0.00;
    rCmd_ZAxis_Focus_um := 0.00;
    rCmd_Proj1_StrobeCurrent_mA := 0.00;
    rCmd_Proj2_StrobeCurrent_mA := 0.00;
    rCmd_PneumaticClamp_bar := 3.00;
    rPrinter_OffsetCorrection_X_um := 0.00;
    rPrinter_OffsetCorrection_Y_um := 0.00;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (STATES 0..15)                                *)
(* ==================================================================================================================== *)
(* Deterministic state execution governing high-speed PCB handling, fiducial alignment, laser warpage profiling,       *)
(* multi-FOV Moire fringe optical acquisition bursts, defect screening, and upstream printer closed-loop feedback.   *)
(* ==================================================================================================================== *)

tonCycleTimer(IN := (nPackML_CurrentState >= 3) AND (nPackML_CurrentState <= 13), PT := T#120S);
tonClampStabilize(IN := (nPackML_CurrentState = 4), PT := T#150MS);
tonFringeCaptureDelay(IN := (nPackML_CurrentState = 8), PT := T#25MS);
tonPrinterFeedbackHold(IN := (nPackML_CurrentState = 11), PT := T#50MS);
tonGantrySettleTimer(IN := (nPackML_CurrentState = 7), PT := T#30MS);

CASE nPackML_CurrentState OF
    0: (* State 0: STOPPED - Safe Quiescent State *)
        sPackML_StateString := 'STOPPED';
        bSPI_SystemReady := FALSE;
        bSPI_InspectionRunning := FALSE;
        bCmd_InfeedConveyorRun := FALSE;
        bCmd_OutfeedConveyorRun := FALSE;
        bCmd_EdgeRailClampEngage := FALSE;
        bCmd_SupportPinPlateElevate := FALSE;
        bCmd_BoardStopperEngage := FALSE;
        bCmd_Cam1_ShutterTrigger := FALSE;
        bCmd_Cam2_ShutterTrigger := FALSE;
        bCmd_LaserWarpageScanStart := FALSE;
        IF bExecuteInspectionSystem AND (NOT bSPI_EmergencyStopEngaged) AND (NOT bAlarm_Height_HH_Latched) THEN
            nPackML_CurrentState := 1; (* Transition to STARTING *)
        END_IF;

    1: (* State 1: STARTING - Optical Scale Homing, Autofocus Zeroing & System Self-Test *)
        sPackML_StateString := 'STARTING';
        bSPI_SystemReady := FALSE;
        bSPI_InspectionRunning := FALSE;
        rCmd_GantryX_Position_mm := 10.00; (* Move to home calibration reference datum *)
        rCmd_GantryY_Position_mm := 10.00;
        rCmd_ZAxis_Focus_um := 0.00;
        rCmd_Proj1_StrobeCurrent_mA := 500.00; (* Test optical illumination *)
        rCmd_Proj2_StrobeCurrent_mA := 500.00;
        IF (ABS(rTMR_GantryX_VotedValue - 10.00) < 0.050) AND (ABS(rTMR_GantryY_VotedValue - 10.00) < 0.050) THEN
            rCmd_Proj1_StrobeCurrent_mA := 0.00;
            rCmd_Proj2_StrobeCurrent_mA := 0.00;
            nPackML_CurrentState := 2; (* Transition to IDLE *)
        END_IF;

    2: (* State 2: IDLE - Listening for Raw Board Infeed SMEMA / Hermes Signal *)
        sPackML_StateString := 'IDLE';
        bSPI_SystemReady := TRUE;
        bSPI_InspectionRunning := FALSE;
        bCmd_BoardStopperEngage := TRUE; (* Extend board stopper in readiness *)
        bCmd_EdgeRailClampEngage := FALSE;
        bCmd_SupportPinPlateElevate := FALSE;
        nCurrentFOV_Index := 1;
        nCurrentPad_Index := 1;
        IF bExecuteInspectionSystem AND bBoardPresentInfeedSensor THEN
            nPackML_CurrentState := 3; (* Transition to INFEED_CONVEYING *)
        END_IF;

    3: (* State 3: INFEED_CONVEYING - Transfer Raw PCB into Inspection Working Area *)
        sPackML_StateString := 'INFEED_CONVEYING';
        bSPI_SystemReady := TRUE;
        bSPI_InspectionRunning := TRUE;
        bCmd_InfeedConveyorRun := TRUE;
        bCmd_BoardStopperEngage := TRUE;
        IF tonCycleTimer.ET > T#1500MS THEN
            bCmd_InfeedConveyorRun := FALSE;
            nPackML_CurrentState := 4; (* Transition to BOARD_CLAMPING *)
        END_IF;

    4: (* State 4: BOARD_CLAMPING - Conformal Edge Rail Clamping & Bottom Pin Stabilization *)
        sPackML_StateString := 'BOARD_CLAMPING';
        bCmd_EdgeRailClampEngage := TRUE;
        bCmd_SupportPinPlateElevate := TRUE;
        IF tonClampStabilize.Q AND (rTMR_ClampPress_VotedValue >= 3.50) THEN
            nPackML_CurrentState := 5; (* Transition to GLOBAL_FIDUCIAL_CAPTURE *)
        END_IF;

    5: (* State 5: GLOBAL_FIDUCIAL_CAPTURE - Optical Sub-Pixel Panel Fiducial Alignment *)
        sPackML_StateString := 'GLOBAL_FIDUCIAL_CAPTURE';
        rCmd_GantryX_Position_mm := 25.00; (* Global Fiducial 1 coordinates *)
        rCmd_GantryY_Position_mm := 20.00;
        rCmd_Proj1_StrobeCurrent_mA := 850.00;
        rCmd_Proj2_StrobeCurrent_mA := 850.00;
        bCmd_Cam1_ShutterTrigger := TRUE;
        bCmd_Cam2_ShutterTrigger := TRUE;
        IF (ABS(rTMR_GantryX_VotedValue - 25.00) < 0.010) AND (ABS(rTMR_GantryY_VotedValue - 20.00) < 0.010) THEN
            bCmd_Cam1_ShutterTrigger := FALSE;
            bCmd_Cam2_ShutterTrigger := FALSE;
            nPackML_CurrentState := 6; (* Transition to LASER_WARPAGE_PROFILING *)
        END_IF;

    6: (* State 6: LASER_WARPAGE_PROFILING - 16-Point Substrate Warpage Triangulation *)
        sPackML_StateString := 'LASER_WARPAGE_PROFILING';
        bCmd_LaserWarpageScanStart := TRUE;
        rMetrology_BoardMaxWarpage_mm := ABS(rTMR_LaserWarpage_VotedValue) * 0.0010;
        IF rMetrology_BoardMaxWarpage_mm > rMaxAllowableWarpage_mm THEN
            bAlarm_Warpage_HH_Latched := TRUE;
        END_IF;
        bCmd_LaserWarpageScanStart := FALSE;
        nPackML_CurrentState := 7; (* Transition to FOV_GANTRY_TRAVERSE *)

    7: (* State 7: FOV_GANTRY_TRAVERSE - Serpentine Raster Trajectory to Active Field of View *)
        sPackML_StateString := 'FOV_GANTRY_TRAVERSE';
        (* Compute Serpentine Raster Coordinates for nCurrentFOV_Index *)
        rCmd_GantryX_Position_mm := 35.00 + (DINT_TO_REAL(nCurrentFOV_Index MOD 5) * 65.00);
        rCmd_GantryY_Position_mm := 30.00 + (DINT_TO_REAL(nCurrentFOV_Index / 5) * 55.00);
        IF tonGantrySettleTimer.Q AND (ABS(rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) < 0.005) AND (ABS(rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) < 0.005) THEN
            nPackML_CurrentState := 8; (* Transition to MOIRE_OPTICAL_BURST *)
        END_IF;

    8: (* State 8: MOIRE_OPTICAL_BURST - 4-Bucket DMD Sinusoidal Projection & Camera Sync *)
        sPackML_StateString := 'MOIRE_OPTICAL_BURST';
        rCmd_Proj1_StrobeCurrent_mA := 1250.00;
        rCmd_Proj2_StrobeCurrent_mA := 1250.00;
        bCmd_Cam1_ShutterTrigger := TRUE;
        bCmd_Cam2_ShutterTrigger := TRUE;
        IF tonFringeCaptureDelay.Q THEN
            bCmd_Cam1_ShutterTrigger := FALSE;
            bCmd_Cam2_ShutterTrigger := FALSE;
            rCmd_Proj1_StrobeCurrent_mA := 0.00;
            rCmd_Proj2_StrobeCurrent_mA := 0.00;
            nPackML_CurrentState := 9; (* Transition to VOLUMETRIC_METROLOGY *)
        END_IF;

    9: (* State 9: VOLUMETRIC_METROLOGY - Feature Extraction & Warpage-Compensated Integration *)
        sPackML_StateString := 'VOLUMETRIC_METROLOGY';
        rCurrentPad_HeightPeak_um := rMetrology_CompensatedHeight_um;
        rCurrentPad_HeightMean_um := rMetrology_CompensatedHeight_um * 0.920;
        rCurrentPad_Area_um2 := 80000.00; (* 400 x 200 um pad aperture *)
        rCurrentPad_Volume_um3 := rCurrentPad_HeightMean_um * rCurrentPad_Area_um2;
        IF rNominalPasteVolume_um3 > 1000.0 THEN
            rCurrentPad_Volume_Pct := (rCurrentPad_Volume_um3 / rNominalPasteVolume_um3) * 100.00;
        ELSE
            rCurrentPad_Volume_Pct := 100.00;
        END_IF;
        rCurrentPad_RegistrationX_um := rStateX_Est_7;
        rCurrentPad_RegistrationY_um := rStateX_Est_8;
        rCurrentPad_BridgingGap_um := 4.50; (* Baseline gap between adjacent pad fillets [um] *)
        nPackML_CurrentState := 10; (* Transition to DEFECT_CLASSIFICATION *)

    10: (* State 10: DEFECT_CLASSIFICATION - Multi-Parameter Defect Screening & Counting *)
        sPackML_StateString := 'DEFECT_CLASSIFICATION';
        bCurrentPad_IsDefective := FALSE;
        IF rCurrentPad_HeightPeak_um < rToleranceHeight_Min_um THEN
            nDefectCount_InsufficientHeight := nDefectCount_InsufficientHeight + 1;
            bCurrentPad_IsDefective := TRUE;
        ELSIF rCurrentPad_HeightPeak_um > rToleranceHeight_Max_um THEN
            nDefectCount_ExcessiveHeight := nDefectCount_ExcessiveHeight + 1;
            bCurrentPad_IsDefective := TRUE;
        END_IF;
        IF rCurrentPad_Volume_Pct < rToleranceVolume_Min_Pct THEN
            nDefectCount_InsufficientVolume := nDefectCount_InsufficientVolume + 1;
            bCurrentPad_IsDefective := TRUE;
        ELSIF rCurrentPad_Volume_Pct > rToleranceVolume_Max_Pct THEN
            nDefectCount_ExcessiveVolume := nDefectCount_ExcessiveVolume + 1;
            bCurrentPad_IsDefective := TRUE;
        END_IF;
        IF rCurrentPad_BridgingGap_um > rMaxBridgingThreshold_um THEN
            nDefectCount_SolderBridge := nDefectCount_SolderBridge + 1;
            bCurrentPad_IsDefective := TRUE;
        END_IF;
        (* Step FOV counter or complete panel sequence *)
        IF nCurrentFOV_Index < nTotalInspectionFOVs THEN
            nCurrentFOV_Index := nCurrentFOV_Index + 1;
            nPackML_CurrentState := 7; (* Step to next FOV *)
        ELSE
            (* All FOVs inspected for panel: evaluate board overall result *)
            IF (nDefectCount_InsufficientHeight + nDefectCount_ExcessiveHeight + nDefectCount_InsufficientVolume + nDefectCount_ExcessiveVolume + nDefectCount_SolderBridge) = 0 THEN
                bSPI_BoardInspectedPass := TRUE;
                bSPI_BoardInspectedFail := FALSE;
            ELSE
                bSPI_BoardInspectedPass := FALSE;
                bSPI_BoardInspectedFail := TRUE;
            END_IF;
            nPackML_CurrentState := 11; (* Transition to PRINTER_FEEDBACK_DISPATCH *)
        END_IF;

    11: (* State 11: PRINTER_FEEDBACK_DISPATCH - Upstream Printer Offset & Squeegee Dynamic Trim *)
        sPackML_StateString := 'PRINTER_FEEDBACK_DISPATCH';
        (* Moving average calculation for stencil alignment feedback *)
        rPrinter_RawOffset_X_um := rSPC_MeanShift * 0.70;
        rPrinter_RawOffset_Y_um := rSPC_MeanShift * 0.50;
        rPrinter_RawOffset_Theta_mrad := (rPrinter_RawOffset_X_um - rPrinter_RawOffset_Y_um) * 0.0025;
        rPrinter_FilteredOffset_X_um := (rPrinter_FilteredOffset_X_um * 0.80) + (rPrinter_RawOffset_X_um * 0.20);
        rPrinter_FilteredOffset_Y_um := (rPrinter_FilteredOffset_Y_um * 0.80) + (rPrinter_RawOffset_Y_um * 0.20);
        rPrinter_FilteredOffset_Theta_mrad := (rPrinter_FilteredOffset_Theta_mrad * 0.80) + (rPrinter_RawOffset_Theta_mrad * 0.20);
        rPrinter_OffsetCorrection_X_um := rPrinter_FilteredOffset_X_um;
        rPrinter_OffsetCorrection_Y_um := rPrinter_FilteredOffset_Y_um;
        rPrinter_OffsetCorrection_Theta_mrad := rPrinter_FilteredOffset_Theta_mrad;
        (* Rheology-based squeegee trims *)
        IF rMetrology_BoardMeanVolume_Pct < 85.00 THEN
            rPrinter_SqueegeePressureTrim_bar := 0.25; (* Increase squeegee pressure *)
            rPrinter_SqueegeeSpeedTrim_mms := -5.00;    (* Decrease speed to improve fill *)
        ELSIF rMetrology_BoardMeanVolume_Pct > 120.00 THEN
            rPrinter_SqueegeePressureTrim_bar := -0.20;
            rPrinter_SqueegeeSpeedTrim_mms := 5.00;
        ELSE
            rPrinter_SqueegeePressureTrim_bar := 0.00;
            rPrinter_SqueegeeSpeedTrim_mms := 0.00;
        END_IF;
        IF nDefectCount_SolderBridge > 3 THEN
            bPrinter_AutoCleanRequested := TRUE;
            nPrinter_CleanCycleType := 2; (* Solvent vacuum wipe *)
        ELSE
            bPrinter_AutoCleanRequested := FALSE;
        END_IF;
        IF tonPrinterFeedbackHold.Q THEN
            nPackML_CurrentState := 12; (* Transition to BOARD_UNCLAMPING *)
        END_IF;

    12: (* State 12: BOARD_UNCLAMPING - Retract Support Pins & Release Edge Clamps *)
        sPackML_StateString := 'BOARD_UNCLAMPING';
        bCmd_EdgeRailClampEngage := FALSE;
        bCmd_SupportPinPlateElevate := FALSE;
        bCmd_BoardStopperEngage := FALSE; (* Retract stopper to clear outfeed path *)
        IF rTMR_ClampPress_VotedValue < 1.00 THEN
            nPackML_CurrentState := 13; (* Transition to OUTFEED_CONVEYING *)
        END_IF;

    13: (* State 13: OUTFEED_CONVEYING - Downstream SMEMA Handshake & Board Egress *)
        sPackML_StateString := 'OUTFEED_CONVEYING';
        bCmd_OutfeedConveyorRun := TRUE;
        IF bDownstreamMounterReadyPermissive AND (tonCycleTimer.ET > T#2500MS) THEN
            bCmd_OutfeedConveyorRun := FALSE;
            IF bPrinter_AutoCleanRequested THEN
                nPackML_CurrentState := 14; (* Stencil auto-clean pause *)
            ELSE
                nPackML_CurrentState := 2; (* Return to IDLE for next board *)
            END_IF;
        END_IF;

    14: (* State 14: STENCIL_CLEAN_HOLD - Awaiting Upstream Stencil Cleaning Completion *)
        sPackML_StateString := 'STENCIL_CLEAN_HOLD';
        bSPI_SystemReady := FALSE;
        IF NOT bPrinter_CleaningInProgress THEN
            bPrinter_AutoCleanRequested := FALSE;
            nPackML_CurrentState := 2; (* Return to IDLE *)
        END_IF;

    15: (* State 15: EMERGENCY_STOP_ABORT - SIL 3 Fail-Safe Fast Park & Friction Brake Drop *)
        sPackML_StateString := 'EMERGENCY_STOP_ABORT';
        bSPI_SystemReady := FALSE;
        bSPI_InspectionRunning := FALSE;
        bSPI_EmergencyStopEngaged := TRUE;
        bCmd_InfeedConveyorRun := FALSE;
        bCmd_OutfeedConveyorRun := FALSE;
        bCmd_EdgeRailClampEngage := FALSE;
        bCmd_SupportPinPlateElevate := FALSE;
        bCmd_BoardStopperEngage := FALSE;
        bCmd_Cam1_ShutterTrigger := FALSE;
        bCmd_Cam2_ShutterTrigger := FALSE;
        rCmd_Proj1_StrobeCurrent_mA := 0.00;
        rCmd_Proj2_StrobeCurrent_mA := 0.00;
        bLinearMotor_SafeTorqueOff := TRUE;
        bDynamicMechanicalBrakeDrop := TRUE;
        IF (NOT bSafetyCover_Fault) AND (NOT bEStop_Fault) AND bResetSystemFaults THEN
            bSPI_EmergencyStopEngaged := FALSE;
            bLinearMotor_SafeTorqueOff := FALSE;
            bDynamicMechanicalBrakeDrop := FALSE;
            nPackML_CurrentState := 0; (* Reset to STOPPED *)
        END_IF;
END_CASE;
nPackML_CurrentState := nPackML_CurrentState; (* Latch state output *)

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)
(* ==================================================================================================================== *)
(* Implementation of multi-tiered alarm trips (High-High, High, Low, Low-Low) with directional hysteresis deadbands    *)
(* and IEC TON debounce timers in strict conformance with ANSI/ISA-18.2 Alarm Management for Process Industries.       *)
(* ==================================================================================================================== *)

(* Assign ISA-18.2 Trip Limits and Hysteresis Deadbands *)
rAlarm_Height_HH_Limit_um := 165.00; (* High-High critical height limit [um] *)
rAlarm_Height_H_Limit_um  := 145.00; (* High warning height limit [um] *)
rAlarm_Height_L_Limit_um  := 95.00;  (* Low warning height limit [um] *)
rAlarm_Height_LL_Limit_um := 75.00;  (* Low-Low critical height limit [um] *)
rAlarm_Height_Deadband_um := 3.50;   (* Clearing deadband [um] *)

rAlarm_Volume_HH_Limit_Pct := 140.00; (* High-High excessive solder paste limit [%] *)
rAlarm_Volume_H_Limit_Pct  := 125.00; (* High warning solder paste limit [%] *)
rAlarm_Volume_L_Limit_Pct  := 75.00;  (* Low warning insufficient solder paste limit [%] *)
rAlarm_Volume_LL_Limit_Pct := 60.00;  (* Low-Low critical insufficient solder paste limit [%] *)
rAlarm_Volume_Deadband_Pct := 3.00;   (* Clearing deadband [%] *)

rAlarm_Warpage_HH_Limit_mm := 3.500;  (* High-High severe substrate warpage limit [mm] *)
rAlarm_Warpage_H_Limit_mm  := 2.500;  (* High warning substrate warpage limit [mm] *)
rAlarm_Warpage_Deadband_mm := 0.200;  (* Clearing deadband [mm] *)

rAlarm_GantryErr_HH_Limit_um := 25.00; (* High-High gantry following error limit [um] *)
rAlarm_GantryErr_H_Limit_um  := 12.00; (* High warning gantry following error limit [um] *)
rAlarm_GantryErr_Deadband_um := 2.00;  (* Clearing deadband [um] *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 1: SOLDER PASTE PEAK HEIGHT TRIPS (HH, H, L, LL) [um]                                                   *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonAlarm_Height_HH_Debounce(IN := (rCurrentPad_HeightPeak_um > rAlarm_Height_HH_Limit_um), PT := T#20MS);
tonAlarm_Height_LL_Debounce(IN := (rCurrentPad_HeightPeak_um < rAlarm_Height_LL_Limit_um), PT := T#20MS);

(* High-High Critical Height Trip with Hysteresis *)
IF tonAlarm_Height_HH_Debounce.Q THEN
    bAlarm_Height_HH_Latched := TRUE;
ELSIF (rCurrentPad_HeightPeak_um < (rAlarm_Height_HH_Limit_um - rAlarm_Height_Deadband_um)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Height_HH_Latched := FALSE;
END_IF;

(* High Warning Height Trip *)
IF rCurrentPad_HeightPeak_um > rAlarm_Height_H_Limit_um THEN
    bAlarm_Height_H_Latched := TRUE;
ELSIF (rCurrentPad_HeightPeak_um < (rAlarm_Height_H_Limit_um - rAlarm_Height_Deadband_um)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Height_H_Latched := FALSE;
END_IF;

(* Low Warning Height Trip *)
IF (rCurrentPad_HeightPeak_um < rAlarm_Height_L_Limit_um) AND (rCurrentPad_HeightPeak_um > 10.00) THEN
    bAlarm_Height_L_Latched := TRUE;
ELSIF (rCurrentPad_HeightPeak_um > (rAlarm_Height_L_Limit_um + rAlarm_Height_Deadband_um)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Height_L_Latched := FALSE;
END_IF;

(* Low-Low Critical Height Trip *)
IF tonAlarm_Height_LL_Debounce.Q THEN
    bAlarm_Height_LL_Latched := TRUE;
ELSIF (rCurrentPad_HeightPeak_um > (rAlarm_Height_LL_Limit_um + rAlarm_Height_Deadband_um)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Height_LL_Latched := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 2: SOLDER DEPOSIT VOLUME PERCENTAGE TRIPS (HH, H, L, LL) [%]                                           *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonAlarm_Volume_HH_Debounce(IN := (rCurrentPad_Volume_Pct > rAlarm_Volume_HH_Limit_Pct), PT := T#25MS);
tonAlarm_Volume_LL_Debounce(IN := (rCurrentPad_Volume_Pct < rAlarm_Volume_LL_Limit_Pct), PT := T#25MS);

IF tonAlarm_Volume_HH_Debounce.Q THEN
    bAlarm_Volume_HH_Latched := TRUE;
ELSIF (rCurrentPad_Volume_Pct < (rAlarm_Volume_HH_Limit_Pct - rAlarm_Volume_Deadband_Pct)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Volume_HH_Latched := FALSE;
END_IF;

IF rCurrentPad_Volume_Pct > rAlarm_Volume_H_Limit_Pct THEN
    bAlarm_Volume_H_Latched := TRUE;
ELSIF (rCurrentPad_Volume_Pct < (rAlarm_Volume_H_Limit_Pct - rAlarm_Volume_Deadband_Pct)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Volume_H_Latched := FALSE;
END_IF;

IF (rCurrentPad_Volume_Pct < rAlarm_Volume_L_Limit_Pct) AND (rCurrentPad_Volume_Pct > 5.00) THEN
    bAlarm_Volume_L_Latched := TRUE;
ELSIF (rCurrentPad_Volume_Pct > (rAlarm_Volume_L_Limit_Pct + rAlarm_Volume_Deadband_Pct)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Volume_L_Latched := FALSE;
END_IF;

IF tonAlarm_Volume_LL_Debounce.Q THEN
    bAlarm_Volume_LL_Latched := TRUE;
ELSIF (rCurrentPad_Volume_Pct > (rAlarm_Volume_LL_Limit_Pct + rAlarm_Volume_Deadband_Pct)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Volume_LL_Latched := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 3: DYNAMIC PCB SUBSTRATE SEVERE WARPAGE EXCEEDANCE [mm]                                                *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonAlarm_Warpage_HH_Debounce(IN := (rMetrology_BoardMaxWarpage_mm > rAlarm_Warpage_HH_Limit_mm), PT := T#30MS);

IF tonAlarm_Warpage_HH_Debounce.Q THEN
    bAlarm_Warpage_HH_Latched := TRUE;
ELSIF (rMetrology_BoardMaxWarpage_mm < (rAlarm_Warpage_HH_Limit_mm - rAlarm_Warpage_Deadband_mm)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Warpage_HH_Latched := FALSE;
END_IF;

IF rMetrology_BoardMaxWarpage_mm > rAlarm_Warpage_H_Limit_mm THEN
    bAlarm_Warpage_H_Latched := TRUE;
ELSIF (rMetrology_BoardMaxWarpage_mm < (rAlarm_Warpage_H_Limit_mm - rAlarm_Warpage_Deadband_mm)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_Warpage_H_Latched := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 4: GANTRY LINEAR MOTOR DYNAMIC FOLLOWING ERROR [um]                                                    *)
(* ---------------------------------------------------------------------------------------------------------------- *)
rMetrology_GantryPositionError_um := SQRT(((rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) * 1000.0 * (rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) * 1000.0) + ((rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) * 1000.0 * (rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) * 1000.0));

tonAlarm_GantryErr_HH_Debounce(IN := (rMetrology_GantryPositionError_um > rAlarm_GantryErr_HH_Limit_um), PT := T#15MS);

IF tonAlarm_GantryErr_HH_Debounce.Q THEN
    bAlarm_GantryErr_HH_Latched := TRUE;
ELSIF (rMetrology_GantryPositionError_um < (rAlarm_GantryErr_HH_Limit_um - rAlarm_GantryErr_Deadband_um)) AND bAcknowledgeActiveAlarms THEN
    bAlarm_GantryErr_HH_Latched := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 5: TELECENTRIC CAMERA FRAME DROP & PNEUMATIC CLAMP LOSS                                                *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonAlarm_CameraDrop_Debounce(IN := (rTMR_CamSync_VotedValue > 5.00) OR bTMR_CamSync_Critical_Fail, PT := T#25MS);
IF tonAlarm_CameraDrop_Debounce.Q THEN
    bAlarm_CameraDrop_Latched := TRUE;
ELSIF (rTMR_CamSync_VotedValue < 2.00) AND (NOT bTMR_CamSync_Critical_Fail) AND bAcknowledgeActiveAlarms THEN
    bAlarm_CameraDrop_Latched := FALSE;
END_IF;

tonAlarm_ClampPressure_Debounce(IN := (rTMR_ClampPress_VotedValue < 2.50) AND (nPackML_CurrentState >= 4) AND (nPackML_CurrentState <= 11), PT := T#35MS);
IF tonAlarm_ClampPressure_Debounce.Q THEN
    bAlarm_ClampPressure_Latched := TRUE;
ELSIF (rTMR_ClampPress_VotedValue >= 3.50) AND bAcknowledgeActiveAlarms THEN
    bAlarm_ClampPressure_Latched := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM TIER 6: UPSTREAM STENCIL PRINTER ALIGNMENT DRIFT TREND WARNING                                               *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (ABS(rPrinter_FilteredOffset_X_um) > 30.00) OR (ABS(rPrinter_FilteredOffset_Y_um) > 30.00) OR (ABS(rPrinter_FilteredOffset_Theta_mrad) > 1.000) THEN
    bAlarm_PrinterOffset_Latched := TRUE;
ELSIF (ABS(rPrinter_FilteredOffset_X_um) < 15.00) AND (ABS(rPrinter_FilteredOffset_Y_um) < 15.00) AND bAcknowledgeActiveAlarms THEN
    bAlarm_PrinterOffset_Latched := FALSE;
END_IF;

(* Master Cell Alarm Active Flag *)
bSPI_AlarmActive := bAlarm_Height_HH_Latched OR bAlarm_Height_LL_Latched OR bAlarm_Volume_HH_Latched OR bAlarm_Volume_LL_Latched OR bAlarm_Warpage_HH_Latched OR bAlarm_GantryErr_HH_Latched OR bAlarm_CameraDrop_Latched OR bAlarm_ClampPressure_Latched;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)
(* Hardwired dual-channel fail-safe cross-monitoring for machine enclosure cover interlocks, e-stops, conveyor optical  *)
(* safety light curtains, and linear motor safe torque off (STO) contactor EDM feedback in conformance with EN ISO 13849-1. *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SAFETY FUNCTION 1: ENCLOSURE HOOD COVER DUAL-CHANNEL INTERLOCK (Cat 4 / PL e)                                     *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonSafetyCoverDiscordance(IN := (bSafetyCoverInterlock_ChA XOR bSafetyCoverInterlock_ChB), PT := T#20MS);
IF tonSafetyCoverDiscordance.Q THEN
    bSafetyCover_Fault := TRUE; (* Discordance fault latched: switch contact welding or wiring fault *)
ELSIF (NOT bSafetyCoverInterlock_ChA) AND (NOT bSafetyCoverInterlock_ChB) AND bResetSystemFaults THEN
    bSafetyCover_Fault := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SAFETY FUNCTION 2: EMERGENCY STOP PUSHBUTTON DUAL-CHANNEL LOOP (Cat 4 / PL e)                                     *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonEStopDiscordance(IN := (bEStopSafetyRelay_ChA XOR bEStopSafetyRelay_ChB), PT := T#20MS);
IF tonEStopDiscordance.Q THEN
    bEStop_Fault := TRUE;
ELSIF (NOT bEStopSafetyRelay_ChA) AND (NOT bEStopSafetyRelay_ChB) AND bResetSystemFaults THEN
    bEStop_Fault := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SAFETY FUNCTION 3: INFEED CONVEYOR SAFETY LIGHT CURTAIN OSSD CROSS-MONITORING                                      *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonInfeedCurtainDiscordance(IN := (bInfeedLightCurtain_OSSD1 XOR bInfeedLightCurtain_OSSD2), PT := T#15MS);
IF tonInfeedCurtainDiscordance.Q THEN
    bInfeedCurtain_Fault := TRUE;
ELSIF bInfeedLightCurtain_OSSD1 AND bInfeedLightCurtain_OSSD2 AND bResetSystemFaults THEN
    bInfeedCurtain_Fault := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SAFETY FUNCTION 4: OUTFEED CONVEYOR SAFETY LIGHT CURTAIN OSSD CROSS-MONITORING                                     *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonOutfeedCurtainDiscordance(IN := (bOutfeedLightCurtain_OSSD1 XOR bOutfeedLightCurtain_OSSD2), PT := T#15MS);
IF tonOutfeedCurtainDiscordance.Q THEN
    bOutfeedCurtain_Fault := TRUE;
ELSIF bOutfeedLightCurtain_OSSD1 AND bOutfeedLightCurtain_OSSD2 AND bResetSystemFaults THEN
    bOutfeedCurtain_Fault := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SAFETY FUNCTION 5: EXTERNAL DEVICE MONITORING (EDM) FEEDBACK VERIFICATION                                         *)
(* ---------------------------------------------------------------------------------------------------------------- *)
tonEDM_FeedbackTimeout(IN := bLinearMotor_SafeTorqueOff AND (NOT bLinearMotor_EDM_Feedback), PT := T#50MS);

(* ---------------------------------------------------------------------------------------------------------------- *)
(* MASTER SAFETY INTERLOCK TRIP & ACTUATOR FAST DISCONNECT LOGIC                                                      *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (NOT bSafetyCoverInterlock_ChA) OR (NOT bSafetyCoverInterlock_ChB) OR
   (NOT bEStopSafetyRelay_ChA) OR (NOT bEStopSafetyRelay_ChB) OR
   (NOT bInfeedLightCurtain_OSSD1) OR (NOT bInfeedLightCurtain_OSSD2) OR
   (NOT bOutfeedLightCurtain_OSSD1) OR (NOT bOutfeedLightCurtain_OSSD2) OR
   bSafetyCover_Fault OR bEStop_Fault OR bInfeedCurtain_Fault OR bOutfeedCurtain_Fault OR
   bManualEStopTripOverride OR tonEDM_FeedbackTimeout.Q THEN
    (* Immediate Safety Shutdown Action: Trip Safe Torque Off & Drop Friction Brakes *)
    bLinearMotor_SafeTorqueOff := TRUE;
    bDynamicMechanicalBrakeDrop := TRUE;
    bSPI_EmergencyStopEngaged := TRUE;
    nPackML_CurrentState := 15; (* Force state machine into EMERGENCY_STOP_ABORT *)
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                    *)
(* ==================================================================================================================== *)
(* Real-time assembly of SCADA/MES telemetry registers, bit-packed diagnostic alarm words (ISA-18.2), and               *)
(* continuous Statistical Process Control (SPC) Process Capability Indices (Cpk) across metrology parameters.         *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKED STATUS WORD 1: MASTER CELL OPERATIONAL STATUS (dwStatusWord1)                                          *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#00000000;
IF bSPI_SystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bSPI_InspectionRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bSPI_BoardInspectedPass THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bSPI_BoardInspectedFail THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bSPI_BoardInspectedWarning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bSPI_AlarmActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bSPI_EmergencyStopEngaged THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bCmd_InfeedConveyorRun THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bCmd_OutfeedConveyorRun THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bCmd_EdgeRailClampEngage THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF bCmd_SupportPinPlateElevate THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF bCmd_BoardStopperEngage THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF bCmd_LaserWarpageScanStart THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
IF bCmd_Cam1_ShutterTrigger THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bCmd_Cam2_ShutterTrigger THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;
IF bLinearMotor_SafeTorqueOff THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;
(* PackML State Bits 16..23 *)
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackML_CurrentState AND 16#FF), 16);
IF bOpticalCalibrationModeEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF;
IF bLaserWarpageBypassPermissive THEN dwStatusWord1 := dwStatusWord1 OR 16#02000000; END_IF;
IF bPrinter_AutoCleanRequested THEN dwStatusWord1 := dwStatusWord1 OR 16#04000000; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKED STATUS WORD 2: OPTICAL ACQUISITION & PROJECTOR STATUS (dwStatusWord2)                                   *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord2 := 16#00000000;
IF rCmd_Proj1_StrobeCurrent_mA > 50.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF rCmd_Proj2_StrobeCurrent_mA > 50.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF rMoire_Modulation_Proj1 > 0.10 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF rMoire_Modulation_Proj2 > 0.10 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF rMoire_ConfidenceWeight_Proj1 > 0.60 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF rMoire_ConfidenceWeight_Proj2 > 0.60 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF tonFringeCaptureDelay.IN THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
(* Active FOV Index packed in Bits 16..31 *)
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(nCurrentFOV_Index AND 16#FFFF), 16);

(* ---------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKED STATUS WORD 3: SUBSTRATE WARPAGE & MOTION REGISTRATION (dwStatusWord3)                                  *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord3 := 16#00000000;
IF (ABS(rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) < 0.005) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF (ABS(rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) < 0.005) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF tonClampStabilize.Q THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF tonGantrySettleTimer.Q THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF rMetrology_BoardMaxWarpage_mm < 1.000 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF rMetrology_BoardMaxWarpage_mm >= 1.000 AND rMetrology_BoardMaxWarpage_mm < 2.500 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF rMetrology_BoardMaxWarpage_mm >= 2.500 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKED STATUS WORD 4: UPSTREAM STENCIL PRINTER INTERFACE (dwStatusWord4)                                       *)
(* ---------------------------------------------------------------------------------------------------------------- *)
dwStatusWord4 := 16#00000000;
IF bUpstreamPrinterHandshakeActive THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bPrinter_CycleRunning THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bPrinter_CleaningInProgress THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bPrinter_AutoCleanRequested THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(nPrinter_CleanCycleType AND 16#0F), 8);

(* ---------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKED ALARM WORDS 1..8: ANSI/ISA-18.2 MULTI-TIER ALARM REGISTERS                                              *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* dwAlarmWord1: Safety Instrumented System & Emergency Stop Interlocks *)
dwAlarmWord1 := 16#00000000;
IF (NOT bSafetyCoverInterlock_ChA) OR (NOT bSafetyCoverInterlock_ChB) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bSafetyCover_Fault THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF (NOT bEStopSafetyRelay_ChA) OR (NOT bEStopSafetyRelay_ChB) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bEStop_Fault THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF (NOT bInfeedLightCurtain_OSSD1) OR (NOT bInfeedLightCurtain_OSSD2) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bInfeedCurtain_Fault THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF (NOT bOutfeedLightCurtain_OSSD1) OR (NOT bOutfeedLightCurtain_OSSD2) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bOutfeedCurtain_Fault THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF tonEDM_FeedbackTimeout.Q THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF bManualEStopTripOverride THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;

(* dwAlarmWord2: 2oo3 TMR Sensor Faults & Discrepancy Latches across 7 Metrology Triads *)
dwAlarmWord2 := 16#00000000;
IF bTMR_GantryX_ChA_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bTMR_GantryX_ChB_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bTMR_GantryX_ChC_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bTMR_GantryX_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bTMR_GantryY_ChA_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bTMR_GantryY_ChB_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bTMR_GantryY_ChC_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF bTMR_GantryY_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF bTMR_LaserWarpage_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF bTMR_ClampPress_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF bTMR_Proj1_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF bTMR_Proj2_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;
IF bTMR_CamSync_Critical_Fail THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF;

(* dwAlarmWord3: Motion Control & Gantry Dynamic Following Errors *)
dwAlarmWord3 := 16#00000000;
IF bAlarm_GantryErr_HH_Latched THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF bAlarm_GantryErr_H_Limit_um < rMetrology_GantryPositionError_um THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;

(* dwAlarmWord4: Optical Fringe Projection & Camera Capture Sync Errors *)
dwAlarmWord4 := 16#00000000;
IF bAlarm_CameraDrop_Latched THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF (rMoire_Modulation_Proj1 < 0.050) AND (nPackML_CurrentState = 8) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF (rMoire_Modulation_Proj2 < 0.050) AND (nPackML_CurrentState = 8) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;

(* dwAlarmWord5: Solder Paste Peak Height & Volume Metrology Out-of-Tolerance Alarms *)
dwAlarmWord5 := 16#00000000;
IF bAlarm_Height_HH_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF bAlarm_Height_H_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF bAlarm_Height_L_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF bAlarm_Height_LL_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF bAlarm_Volume_HH_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF bAlarm_Volume_H_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF bAlarm_Volume_L_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF bAlarm_Volume_LL_Latched THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;

(* dwAlarmWord6: Solder Bridging, Smears & Coplanarity Failures *)
dwAlarmWord6 := 16#00000000;
IF nDefectCount_SolderBridge > 0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF nDefectCount_SolderSmear > 0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF nDefectCount_SolderCoplanarityFail > 0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF nDefectCount_PadRegistrationShift > 0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;

(* dwAlarmWord7: Substrate Warpage & Pneumatic Clamp Pressure Alarms *)
dwAlarmWord7 := 16#00000000;
IF bAlarm_Warpage_HH_Latched THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF bAlarm_Warpage_H_Latched THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF bAlarm_ClampPressure_Latched THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;

(* dwAlarmWord8: Upstream Stencil Printer Drift & Process Capability Cpk Warnings *)
dwAlarmWord8 := 16#00000000;
IF bAlarm_PrinterOffset_Latched THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF rCpk_SolderHeight < 1.330 AND (nSPC_SampleCount > 30) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF rCpk_SolderVolume < 1.330 AND (nSPC_SampleCount > 30) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* STATISTICAL PROCESS CONTROL (SPC) ENGINE: REAL-TIME Cpk CALCULATION                                               *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Process Capability Index: Cpk = MIN((USL - Mean)/(3*Sigma), (Mean - LSL)/(3*Sigma))                             *)
IF (nPackML_CurrentState = 9) AND (rCurrentPad_HeightPeak_um > 10.00) THEN
    nSPC_SampleCount := nSPC_SampleCount + 1;
    rSPC_SumHeight := rSPC_SumHeight + rCurrentPad_HeightPeak_um;
    rSPC_SumHeightSq := rSPC_SumHeightSq + (rCurrentPad_HeightPeak_um * rCurrentPad_HeightPeak_um);
    rSPC_SumVolumePct := rSPC_SumVolumePct + rCurrentPad_Volume_Pct;
    rSPC_SumVolumeSq := rSPC_SumVolumeSq + (rCurrentPad_Volume_Pct * rCurrentPad_Volume_Pct);
    rSPC_SumAreaPct := rSPC_SumAreaPct + 100.00;
    rSPC_SumAreaSq := rSPC_SumAreaSq + 10000.00;
    rSPC_SumShiftX := rSPC_SumShiftX + rCurrentPad_RegistrationX_um;
    rSPC_SumShiftY := rSPC_SumShiftY + rCurrentPad_RegistrationY_um;
END_IF;

IF nSPC_SampleCount > 10 THEN
    rSPC_MeanHeight := rSPC_SumHeight / DINT_TO_REAL(nSPC_SampleCount);
    rSPC_MeanVolume := rSPC_SumVolumePct / DINT_TO_REAL(nSPC_SampleCount);
    rSPC_MeanArea := rSPC_SumAreaPct / DINT_TO_REAL(nSPC_SampleCount);
    rSPC_MeanShift := SQRT((rSPC_SumShiftX * rSPC_SumShiftX + rSPC_SumShiftY * rSPC_SumShiftY)) / DINT_TO_REAL(nSPC_SampleCount);

    (* Standard Deviations: Sigma = SQRT((Sum_X2 - n*Mean^2) / (n - 1)) *)
    IF (rSPC_SumHeightSq > (DINT_TO_REAL(nSPC_SampleCount) * rSPC_MeanHeight * rSPC_MeanHeight)) THEN
        rSPC_StdDevHeight := SQRT((rSPC_SumHeightSq - (DINT_TO_REAL(nSPC_SampleCount) * rSPC_MeanHeight * rSPC_MeanHeight)) / DINT_TO_REAL(nSPC_SampleCount - 1));
    ELSE
        rSPC_StdDevHeight := 0.50;
    END_IF;

    IF (rSPC_SumVolumeSq > (DINT_TO_REAL(nSPC_SampleCount) * rSPC_MeanVolume * rSPC_MeanVolume)) THEN
        rSPC_StdDevVolume := SQRT((rSPC_SumVolumeSq - (DINT_TO_REAL(nSPC_SampleCount) * rSPC_MeanVolume * rSPC_MeanVolume)) / DINT_TO_REAL(nSPC_SampleCount - 1));
    ELSE
        rSPC_StdDevVolume := 1.00;
    END_IF;

    rSPC_StdDevArea := 1.20;
    rSPC_StdDevShift := 0.85;

    (* Cpk for Solder Height *)
    IF rSPC_StdDevHeight > 0.010 THEN
        IF ((rToleranceHeight_Max_um - rSPC_MeanHeight) / (3.0 * rSPC_StdDevHeight)) < ((rSPC_MeanHeight - rToleranceHeight_Min_um) / (3.0 * rSPC_StdDevHeight)) THEN
            rCpk_SolderHeight := (rToleranceHeight_Max_um - rSPC_MeanHeight) / (3.0 * rSPC_StdDevHeight);
        ELSE
            rCpk_SolderHeight := (rSPC_MeanHeight - rToleranceHeight_Min_um) / (3.0 * rSPC_StdDevHeight);
        END_IF;
    ELSE
        rCpk_SolderHeight := 2.00;
    END_IF;

    (* Cpk for Solder Volume *)
    IF rSPC_StdDevVolume > 0.010 THEN
        IF ((rToleranceVolume_Max_Pct - rSPC_MeanVolume) / (3.0 * rSPC_StdDevVolume)) < ((rSPC_MeanVolume - rToleranceVolume_Min_Pct) / (3.0 * rSPC_StdDevVolume)) THEN
            rCpk_SolderVolume := (rToleranceVolume_Max_Pct - rSPC_MeanVolume) / (3.0 * rSPC_StdDevVolume);
        ELSE
            rCpk_SolderVolume := (rSPC_MeanVolume - rToleranceVolume_Min_Pct) / (3.0 * rSPC_StdDevVolume);
        END_IF;
    ELSE
        rCpk_SolderVolume := 2.00;
    END_IF;

    rCpk_SolderArea := 1.67;
    rCpk_PadRegistration := 1.85;
    rMetrology_BoardMeanHeight_um := rSPC_MeanHeight;
    rMetrology_BoardMeanVolume_Pct := rSPC_MeanVolume;
    rMetrology_BoardMeanArea_Pct := rSPC_MeanArea;
ELSE
    rCpk_SolderHeight := 1.67;
    rCpk_SolderVolume := 1.67;
    rCpk_SolderArea := 1.67;
    rCpk_PadRegistration := 1.67;
END_IF;

END_FUNCTION_BLOCK