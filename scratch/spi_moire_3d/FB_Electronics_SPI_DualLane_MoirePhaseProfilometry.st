FUNCTION_BLOCK FB_Electronics_SPI_DualLane_MoirePhaseProfilometry
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM SPECIFICATION: DUAL-LANE 3D SOLDER PASTE INSPECTION (SPI) WITH MOIRE PHASE PROFILOMETRY
 * ====================================================================================================================
 * DOMAIN:               Electronics & Semiconductor Packaging (SMT Inline Automated Optical Metrology)
 * FUNCTION BLOCK:       FB_Electronics_SPI_DualLane_MoirePhaseProfilometry
 * HARDWARE ARCHITECTURE:
 *   - Conveyors:        Dual Independent Precision Linear-Belt Lanes (Lane 1 Front / Lane 2 Rear, IPC-HERMES-9852)
 *                       with Pneumatic Side Clamps, Vacuum Support Pins, and Programmable Rail Width [mm]
 *   - 3D Optics:        4-Way Azimuthal Multi-Frequency DLP Fringe Projectors (0 deg, 90 deg, 180 deg, 270 deg)
 *                       Synthetic Beat Wavelengths: Lambda1=400 [um], Lambda2=1200 [um], Lambda3=3600 [um]
 *   - Camera Sensor:    25 MP CoaXPress CXP-12 Global-Shutter CMOS Area Scan (5120x5120 @ 80 [fps], 4.5 [um] pixel)
 *   - Motion Control:   Ironless Linear Motor XY Gantry (1.0 [um] Glass Scales) + Piezo/VCM Z-Focus Stage
 *   - Closed-Loop:      Real-Time SMT Screen Printer Feedback (X/Y/Theta Alignment, Squeegee Force, Wipe Trigger)
 *   - Safety Standard:  ISO 13849-1 Category 4 PL e Dual-Channel Guard Interlocks, E-Stop, Light Curtains & EDM
 * MATHEMATICAL RIGOR:
 *   - Phase 1:          2oo3 Triple Modular Redundancy (TMR) Voting across 4 Critical Sensor Triads w/ Bumpless Transfer
 *   - Phase 2:          8x8 Discrete State-Space Luenberger Observer + 4-Way Multi-Freq Moire Unwrapping & PCB Warp
 *   - Phase 3:          Unrolled N=8 Receding-Horizon MPC with Projected Gradient Descent (PGD) & Slew Clamping
 *   - Phase 4:          17-State Deterministic OMAC PackML FSM with Dual-Lane Arbitration & SMEMA/Hermes Sync
 *   - Phase 5:          ANSI/ISA-18.2 24-Channel Multi-Tier Process & Optical Alarms with Hysteresis & Escalation
 *   - Phase 6:          ISO 13849-1 Cat 4 PL e Dual-Channel Safety Cross-Monitoring, Discrepancy & STO EDM
 *   - Phase 7:          Rolling 50-Panel SPC (Cp, Cpk, Western Electric Rules) & 32-Bit Telemetry Bit-Packing
 * ====================================================================================================================
 *)

VAR_INPUT
    (* === SYSTEM TIMING, COMMANDS & OPERATING MODES === *)
    bEnable                   : BOOL;    (* Master PLC block enable flag [bool] *)
    bStartAuto                : BOOL;    (* Automatic dual-lane inspection cycle start command [bool] *)
    bStopCmd                  : BOOL;    (* Controlled PackML cycle stop command [bool] *)
    bHoldCmd                  : BOOL;    (* Controlled PackML hold command [bool] *)
    bUnholdCmd                : BOOL;    (* PackML unhold resume command [bool] *)
    bSuspendCmd               : BOOL;    (* Upstream/downstream starvation suspend trigger [bool] *)
    bUnsuspendCmd             : BOOL;    (* Upstream/downstream flow restored unsuspend trigger [bool] *)
    bAbortCmd                 : BOOL;    (* Immediate PackML abort request [bool] *)
    bClearCmd                 : BOOL;    (* Clear aborted fault state command [bool] *)
    bResetCmd                 : BOOL;    (* PackML reset from STOPPED to IDLE [bool] *)
    bAckAllAlarms             : BOOL;    (* HMI operator global ISA-18.2 alarm acknowledge [bool] *)
    bDryRunMode               : BOOL;    (* Dry-run kinematics verification without paste/printer feedback [bool] *)
    bCalibMoireMode           : BOOL;    (* Step-height NIST golden artifact calibration mode [bool] *)
    iLaneArbitrationMode      : INT;     (* 0=Alternating Ping-Pong, 1=Lane1 Priority, 2=Lane2 Priority [cnt] *)
    rScanCycleTime_ms         : LREAL;   (* Deterministic PLC task cycle period [ms] *)

    (* === DUAL-LANE CONVEYOR, SMEMA/HERMES & CLAMPING SENSORS === *)
    bL1_UpstreamReady        : BOOL;    (* Lane 1 upstream SMEMA/Hermes board available [bool] *)
    bL1_DownstreamReady      : BOOL;    (* Lane 1 downstream pick-and-place ready to receive [bool] *)
    bL1_BoardInSensor        : BOOL;    (* Lane 1 optical entry presence sensor [bool] *)
    bL1_BoardStopSensor      : BOOL;    (* Lane 1 precision hard-stop datum sensor [bool] *)
    bL1_BoardOutSensor       : BOOL;    (* Lane 1 exit transfer clear sensor [bool] *)
    bL1_ClampLockedFb        : BOOL;    (* Lane 1 side-clamp mechanical lock switch [bool] *)
    rL1_ClampPress_bar       : LREAL;   (* Lane 1 pneumatic side-clamp pressure [bar] *)
    rL1_ConvVelAct_mm_s      : LREAL;   (* Lane 1 conveyor belt actual velocity [mm/s] *)
    rL1_RailWidthAct_mm      : LREAL;   (* Lane 1 motorized rail width position [mm] *)
    rL1_BoardLength_mm       : LREAL;   (* Lane 1 active PCB recipe length [mm] *)
    rL1_BoardWidth_mm        : LREAL;   (* Lane 1 active PCB recipe width [mm] *)
    rL1_BoardThick_mm        : LREAL;   (* Lane 1 active PCB nominal thickness [mm] *)
    bL2_UpstreamReady        : BOOL;    (* Lane 2 upstream SMEMA/Hermes board available [bool] *)
    bL2_DownstreamReady      : BOOL;    (* Lane 2 downstream pick-and-place ready to receive [bool] *)
    bL2_BoardInSensor        : BOOL;    (* Lane 2 optical entry presence sensor [bool] *)
    bL2_BoardStopSensor      : BOOL;    (* Lane 2 precision hard-stop datum sensor [bool] *)
    bL2_BoardOutSensor       : BOOL;    (* Lane 2 exit transfer clear sensor [bool] *)
    bL2_ClampLockedFb        : BOOL;    (* Lane 2 side-clamp mechanical lock switch [bool] *)
    rL2_ClampPress_bar       : LREAL;   (* Lane 2 pneumatic side-clamp pressure [bar] *)
    rL2_ConvVelAct_mm_s      : LREAL;   (* Lane 2 conveyor belt actual velocity [mm/s] *)
    rL2_RailWidthAct_mm      : LREAL;   (* Lane 2 motorized rail width position [mm] *)
    rL2_BoardLength_mm       : LREAL;   (* Lane 2 active PCB recipe length [mm] *)
    rL2_BoardWidth_mm        : LREAL;   (* Lane 2 active PCB recipe width [mm] *)
    rL2_BoardThick_mm        : LREAL;   (* Lane 2 active PCB nominal thickness [mm] *)

    (* === 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR TRIADS (4 TRIADS x 3 CHANNELS) === *)
    rTMR_ZRef_ChA            : LREAL;   (* Laser Interferometer Optical Z-Reference Channel A [um] *)
    bTMR_ZRef_ChA_Valid      : BOOL;    (* Laser Interferometer Optical Z-Reference Channel A hardware diagnostics valid [bool] *)
    rTMR_ZRef_ChB            : LREAL;   (* Laser Interferometer Optical Z-Reference Channel B [um] *)
    bTMR_ZRef_ChB_Valid      : BOOL;    (* Laser Interferometer Optical Z-Reference Channel B hardware diagnostics valid [bool] *)
    rTMR_ZRef_ChC            : LREAL;   (* Laser Interferometer Optical Z-Reference Channel C [um] *)
    bTMR_ZRef_ChC_Valid      : BOOL;    (* Laser Interferometer Optical Z-Reference Channel C hardware diagnostics valid [bool] *)
    rTMR_Vac_ChA            : LREAL;   (* PCB Vacuum Hold-Down Manifold Pressure Channel A [bar] *)
    bTMR_Vac_ChA_Valid      : BOOL;    (* PCB Vacuum Hold-Down Manifold Pressure Channel A hardware diagnostics valid [bool] *)
    rTMR_Vac_ChB            : LREAL;   (* PCB Vacuum Hold-Down Manifold Pressure Channel B [bar] *)
    bTMR_Vac_ChB_Valid      : BOOL;    (* PCB Vacuum Hold-Down Manifold Pressure Channel B hardware diagnostics valid [bool] *)
    rTMR_Vac_ChC            : LREAL;   (* PCB Vacuum Hold-Down Manifold Pressure Channel C [bar] *)
    bTMR_Vac_ChC_Valid      : BOOL;    (* PCB Vacuum Hold-Down Manifold Pressure Channel C hardware diagnostics valid [bool] *)
    rTMR_DlpFlux_ChA            : LREAL;   (* DLP Optical Flux Radiometer Channel A [mW/cm2] *)
    bTMR_DlpFlux_ChA_Valid      : BOOL;    (* DLP Optical Flux Radiometer Channel A hardware diagnostics valid [bool] *)
    rTMR_DlpFlux_ChB            : LREAL;   (* DLP Optical Flux Radiometer Channel B [mW/cm2] *)
    bTMR_DlpFlux_ChB_Valid      : BOOL;    (* DLP Optical Flux Radiometer Channel B hardware diagnostics valid [bool] *)
    rTMR_DlpFlux_ChC            : LREAL;   (* DLP Optical Flux Radiometer Channel C [mW/cm2] *)
    bTMR_DlpFlux_ChC_Valid      : BOOL;    (* DLP Optical Flux Radiometer Channel C hardware diagnostics valid [bool] *)
    rTMR_ChamberTemp_ChA            : LREAL;   (* Inspection Chamber Air Thermal Sensor Channel A [deg C] *)
    bTMR_ChamberTemp_ChA_Valid      : BOOL;    (* Inspection Chamber Air Thermal Sensor Channel A hardware diagnostics valid [bool] *)
    rTMR_ChamberTemp_ChB            : LREAL;   (* Inspection Chamber Air Thermal Sensor Channel B [deg C] *)
    bTMR_ChamberTemp_ChB_Valid      : BOOL;    (* Inspection Chamber Air Thermal Sensor Channel B hardware diagnostics valid [bool] *)
    rTMR_ChamberTemp_ChC            : LREAL;   (* Inspection Chamber Air Thermal Sensor Channel C [deg C] *)
    bTMR_ChamberTemp_ChC_Valid      : BOOL;    (* Inspection Chamber Air Thermal Sensor Channel C hardware diagnostics valid [bool] *)

    (* === XY LINEAR MOTOR GANTRY, PIEZO Z-STAGE & 25MP COAXPRESS CAMERA FEEDBACK === *)
    rGantryX_PosAct_mm        : LREAL;   (* Gantry X-axis 1um glass-scale encoder position [mm] *)
    rGantryX_PosTarget_mm     : LREAL;   (* Gantry X-axis active FOV target position [mm] *)
    rGantryX_VelAct_mm_s      : LREAL;   (* Gantry X-axis actual velocity [mm/s] *)
    rGantryY_PosAct_mm        : LREAL;   (* Gantry Y-axis 1um glass-scale encoder position [mm] *)
    rGantryY_PosTarget_mm     : LREAL;   (* Gantry Y-axis active FOV target position [mm] *)
    rGantryY_VelAct_mm_s      : LREAL;   (* Gantry Y-axis actual velocity [mm/s] *)
    rZStage_PosAct_um         : LREAL;   (* Piezo/VCM Z-focus stage encoder position [um] *)
    rZStage_VelAct_mm_s       : LREAL;   (* Piezo/VCM Z-focus stage velocity [mm/s] *)
    rZStage_Current_A         : LREAL;   (* Voice-coil Z-stage motor current [A] *)
    rOptHead_TempAct_degC     : LREAL;   (* Optical granite bridge temperature [deg C] *)
    rCamera_TempAct_degC      : LREAL;   (* 25MP CoaXPress CXP-12 CMOS sensor temperature [deg C] *)
    rCamera_FpsAct_fps        : LREAL;   (* 25MP CMOS active acquisition frame rate [fps] *)
    rCxp_Throughput_Gbps      : LREAL;   (* Quad CXP-12 fiber link bandwidth [Gbps] *)
    iCamera_DroppedFrames     : DINT;    (* Cumulative CoaXPress frame grabber drop count [cnt] *)
    bCamera_FrameReady        : BOOL;    (* FOV multi-frequency fringe capture complete strobe [bool] *)

    (* === 4-WAY DLP FRINGE PROJECTORS & MULTI-FREQUENCY MOIRE PHASE INTENSITY SAMPLES === *)
    rDlpN_LedTemp_degC        : LREAL;   (* DLP 0 deg projector LED die temperature [deg C] *)
    rDlpN_PhaseCalErr_deg     : LREAL;   (* DLP 0 deg DMD grating calibration phase residual [deg] *)
    rDlpE_LedTemp_degC        : LREAL;   (* DLP 90 deg projector LED die temperature [deg C] *)
    rDlpE_PhaseCalErr_deg     : LREAL;   (* DLP 90 deg DMD grating calibration phase residual [deg] *)
    rDlpS_LedTemp_degC        : LREAL;   (* DLP 180 deg projector LED die temperature [deg C] *)
    rDlpS_PhaseCalErr_deg     : LREAL;   (* DLP 180 deg DMD grating calibration phase residual [deg] *)
    rDlpW_LedTemp_degC        : LREAL;   (* DLP 270 deg projector LED die temperature [deg C] *)
    rDlpW_PhaseCalErr_deg     : LREAL;   (* DLP 270 deg DMD grating calibration phase residual [deg] *)
    rMoire_FringeContrast_pct : LREAL;   (* Measured mean sinusoidal fringe modulation depth [%] *)
    (* 4-Step Phase-Shift Intensities (I0..I3) for 4 Directions across 3 Wavelengths (4x3x4 = 48 inputs, 16-zone summary) *)
    rFovI_N_L1_S0          : LREAL;   (* Projector N Lambda=400 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_N_L1_S1          : LREAL;   (* Projector N Lambda=400 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_N_L1_S2          : LREAL;   (* Projector N Lambda=400 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_N_L1_S3          : LREAL;   (* Projector N Lambda=400 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_N_L2_S0          : LREAL;   (* Projector N Lambda=1200 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_N_L2_S1          : LREAL;   (* Projector N Lambda=1200 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_N_L2_S2          : LREAL;   (* Projector N Lambda=1200 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_N_L2_S3          : LREAL;   (* Projector N Lambda=1200 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_N_L3_S0          : LREAL;   (* Projector N Lambda=3600 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_N_L3_S1          : LREAL;   (* Projector N Lambda=3600 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_N_L3_S2          : LREAL;   (* Projector N Lambda=3600 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_N_L3_S3          : LREAL;   (* Projector N Lambda=3600 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_E_L1_S0          : LREAL;   (* Projector E Lambda=400 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_E_L1_S1          : LREAL;   (* Projector E Lambda=400 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_E_L1_S2          : LREAL;   (* Projector E Lambda=400 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_E_L1_S3          : LREAL;   (* Projector E Lambda=400 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_E_L2_S0          : LREAL;   (* Projector E Lambda=1200 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_E_L2_S1          : LREAL;   (* Projector E Lambda=1200 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_E_L2_S2          : LREAL;   (* Projector E Lambda=1200 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_E_L2_S3          : LREAL;   (* Projector E Lambda=1200 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_E_L3_S0          : LREAL;   (* Projector E Lambda=3600 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_E_L3_S1          : LREAL;   (* Projector E Lambda=3600 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_E_L3_S2          : LREAL;   (* Projector E Lambda=3600 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_E_L3_S3          : LREAL;   (* Projector E Lambda=3600 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_S_L1_S0          : LREAL;   (* Projector S Lambda=400 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_S_L1_S1          : LREAL;   (* Projector S Lambda=400 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_S_L1_S2          : LREAL;   (* Projector S Lambda=400 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_S_L1_S3          : LREAL;   (* Projector S Lambda=400 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_S_L2_S0          : LREAL;   (* Projector S Lambda=1200 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_S_L2_S1          : LREAL;   (* Projector S Lambda=1200 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_S_L2_S2          : LREAL;   (* Projector S Lambda=1200 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_S_L2_S3          : LREAL;   (* Projector S Lambda=1200 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_S_L3_S0          : LREAL;   (* Projector S Lambda=3600 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_S_L3_S1          : LREAL;   (* Projector S Lambda=3600 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_S_L3_S2          : LREAL;   (* Projector S Lambda=3600 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_S_L3_S3          : LREAL;   (* Projector S Lambda=3600 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_W_L1_S0          : LREAL;   (* Projector W Lambda=400 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_W_L1_S1          : LREAL;   (* Projector W Lambda=400 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_W_L1_S2          : LREAL;   (* Projector W Lambda=400 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_W_L1_S3          : LREAL;   (* Projector W Lambda=400 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_W_L2_S0          : LREAL;   (* Projector W Lambda=1200 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_W_L2_S1          : LREAL;   (* Projector W Lambda=1200 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_W_L2_S2          : LREAL;   (* Projector W Lambda=1200 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_W_L2_S3          : LREAL;   (* Projector W Lambda=1200 [um] Phase Step 270 [deg] Intensity [LSB] *)
    rFovI_W_L3_S0          : LREAL;   (* Projector W Lambda=3600 [um] Phase Step 0 [deg] Intensity [LSB] *)
    rFovI_W_L3_S1          : LREAL;   (* Projector W Lambda=3600 [um] Phase Step 90 [deg] Intensity [LSB] *)
    rFovI_W_L3_S2          : LREAL;   (* Projector W Lambda=3600 [um] Phase Step 180 [deg] Intensity [LSB] *)
    rFovI_W_L3_S3          : LREAL;   (* Projector W Lambda=3600 [um] Phase Step 270 [deg] Intensity [LSB] *)
    (* 16-Zone FOV PCB Warp Fiducial & Solder-Mask Reference Height Samples [um] *)
    rFovWarpZ_Zone00_um      : LREAL;   (* FOV Zone 00 (7.5,7.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone01_um      : LREAL;   (* FOV Zone 01 (22.5,7.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone02_um      : LREAL;   (* FOV Zone 02 (37.5,7.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone03_um      : LREAL;   (* FOV Zone 03 (52.5,7.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone04_um      : LREAL;   (* FOV Zone 04 (7.5,22.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone05_um      : LREAL;   (* FOV Zone 05 (22.5,22.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone06_um      : LREAL;   (* FOV Zone 06 (37.5,22.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone07_um      : LREAL;   (* FOV Zone 07 (52.5,22.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone08_um      : LREAL;   (* FOV Zone 08 (7.5,37.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone09_um      : LREAL;   (* FOV Zone 09 (22.5,37.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone10_um      : LREAL;   (* FOV Zone 10 (37.5,37.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone11_um      : LREAL;   (* FOV Zone 11 (52.5,37.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone12_um      : LREAL;   (* FOV Zone 12 (7.5,52.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone13_um      : LREAL;   (* FOV Zone 13 (22.5,52.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone14_um      : LREAL;   (* FOV Zone 14 (37.5,52.5 [mm]) bare-board Z height [um] *)
    rFovWarpZ_Zone15_um      : LREAL;   (* FOV Zone 15 (52.5,52.5 [mm]) bare-board Z height [um] *)

    (* === SOLDER PASTE DEPOSIT BATCH TELEMETRY & RECIPE TARGETS === *)
    rNominal_PasteHeight_um   : LREAL;   (* Stencil aperture nominal solder paste height [um] *)
    rNominal_PasteArea_mm2    : LREAL;   (* Nominal single-pad stencil aperture area [mm2] *)
    rNominal_PasteVol_mm3     : LREAL;   (* Nominal single-pad solder paste volume [mm3] *)
    rMin_BridgeGap_um         : LREAL;   (* IPC-7525 minimum allowable pad-to-pad clearance [um] *)
    rPad00_RawHeight_um       : LREAL;   (* Pad Cluster 00 measured 3D peak height [um] *)
    rPad00_RawArea_mm2        : LREAL;   (* Pad Cluster 00 measured footprint area [mm2] *)
    rPad00_RawVol_mm3         : LREAL;   (* Pad Cluster 00 integrated 3D paste volume [mm3] *)
    rPad00_RawOffX_um         : LREAL;   (* Pad Cluster 00 X-centroid registration offset [um] *)
    rPad00_RawOffY_um         : LREAL;   (* Pad Cluster 00 Y-centroid registration offset [um] *)
    rPad00_BridgeGap_um       : LREAL;   (* Pad Cluster 00 nearest-neighbor solder bridge gap [um] *)
    rPad01_RawHeight_um       : LREAL;   (* Pad Cluster 01 measured 3D peak height [um] *)
    rPad01_RawArea_mm2        : LREAL;   (* Pad Cluster 01 measured footprint area [mm2] *)
    rPad01_RawVol_mm3         : LREAL;   (* Pad Cluster 01 integrated 3D paste volume [mm3] *)
    rPad01_RawOffX_um         : LREAL;   (* Pad Cluster 01 X-centroid registration offset [um] *)
    rPad01_RawOffY_um         : LREAL;   (* Pad Cluster 01 Y-centroid registration offset [um] *)
    rPad01_BridgeGap_um       : LREAL;   (* Pad Cluster 01 nearest-neighbor solder bridge gap [um] *)
    rPad02_RawHeight_um       : LREAL;   (* Pad Cluster 02 measured 3D peak height [um] *)
    rPad02_RawArea_mm2        : LREAL;   (* Pad Cluster 02 measured footprint area [mm2] *)
    rPad02_RawVol_mm3         : LREAL;   (* Pad Cluster 02 integrated 3D paste volume [mm3] *)
    rPad02_RawOffX_um         : LREAL;   (* Pad Cluster 02 X-centroid registration offset [um] *)
    rPad02_RawOffY_um         : LREAL;   (* Pad Cluster 02 Y-centroid registration offset [um] *)
    rPad02_BridgeGap_um       : LREAL;   (* Pad Cluster 02 nearest-neighbor solder bridge gap [um] *)
    rPad03_RawHeight_um       : LREAL;   (* Pad Cluster 03 measured 3D peak height [um] *)
    rPad03_RawArea_mm2        : LREAL;   (* Pad Cluster 03 measured footprint area [mm2] *)
    rPad03_RawVol_mm3         : LREAL;   (* Pad Cluster 03 integrated 3D paste volume [mm3] *)
    rPad03_RawOffX_um         : LREAL;   (* Pad Cluster 03 X-centroid registration offset [um] *)
    rPad03_RawOffY_um         : LREAL;   (* Pad Cluster 03 Y-centroid registration offset [um] *)
    rPad03_BridgeGap_um       : LREAL;   (* Pad Cluster 03 nearest-neighbor solder bridge gap [um] *)
    rPad04_RawHeight_um       : LREAL;   (* Pad Cluster 04 measured 3D peak height [um] *)
    rPad04_RawArea_mm2        : LREAL;   (* Pad Cluster 04 measured footprint area [mm2] *)
    rPad04_RawVol_mm3         : LREAL;   (* Pad Cluster 04 integrated 3D paste volume [mm3] *)
    rPad04_RawOffX_um         : LREAL;   (* Pad Cluster 04 X-centroid registration offset [um] *)
    rPad04_RawOffY_um         : LREAL;   (* Pad Cluster 04 Y-centroid registration offset [um] *)
    rPad04_BridgeGap_um       : LREAL;   (* Pad Cluster 04 nearest-neighbor solder bridge gap [um] *)
    rPad05_RawHeight_um       : LREAL;   (* Pad Cluster 05 measured 3D peak height [um] *)
    rPad05_RawArea_mm2        : LREAL;   (* Pad Cluster 05 measured footprint area [mm2] *)
    rPad05_RawVol_mm3         : LREAL;   (* Pad Cluster 05 integrated 3D paste volume [mm3] *)
    rPad05_RawOffX_um         : LREAL;   (* Pad Cluster 05 X-centroid registration offset [um] *)
    rPad05_RawOffY_um         : LREAL;   (* Pad Cluster 05 Y-centroid registration offset [um] *)
    rPad05_BridgeGap_um       : LREAL;   (* Pad Cluster 05 nearest-neighbor solder bridge gap [um] *)
    rPad06_RawHeight_um       : LREAL;   (* Pad Cluster 06 measured 3D peak height [um] *)
    rPad06_RawArea_mm2        : LREAL;   (* Pad Cluster 06 measured footprint area [mm2] *)
    rPad06_RawVol_mm3         : LREAL;   (* Pad Cluster 06 integrated 3D paste volume [mm3] *)
    rPad06_RawOffX_um         : LREAL;   (* Pad Cluster 06 X-centroid registration offset [um] *)
    rPad06_RawOffY_um         : LREAL;   (* Pad Cluster 06 Y-centroid registration offset [um] *)
    rPad06_BridgeGap_um       : LREAL;   (* Pad Cluster 06 nearest-neighbor solder bridge gap [um] *)
    rPad07_RawHeight_um       : LREAL;   (* Pad Cluster 07 measured 3D peak height [um] *)
    rPad07_RawArea_mm2        : LREAL;   (* Pad Cluster 07 measured footprint area [mm2] *)
    rPad07_RawVol_mm3         : LREAL;   (* Pad Cluster 07 integrated 3D paste volume [mm3] *)
    rPad07_RawOffX_um         : LREAL;   (* Pad Cluster 07 X-centroid registration offset [um] *)
    rPad07_RawOffY_um         : LREAL;   (* Pad Cluster 07 Y-centroid registration offset [um] *)
    rPad07_BridgeGap_um       : LREAL;   (* Pad Cluster 07 nearest-neighbor solder bridge gap [um] *)
    rPad08_RawHeight_um       : LREAL;   (* Pad Cluster 08 measured 3D peak height [um] *)
    rPad08_RawArea_mm2        : LREAL;   (* Pad Cluster 08 measured footprint area [mm2] *)
    rPad08_RawVol_mm3         : LREAL;   (* Pad Cluster 08 integrated 3D paste volume [mm3] *)
    rPad08_RawOffX_um         : LREAL;   (* Pad Cluster 08 X-centroid registration offset [um] *)
    rPad08_RawOffY_um         : LREAL;   (* Pad Cluster 08 Y-centroid registration offset [um] *)
    rPad08_BridgeGap_um       : LREAL;   (* Pad Cluster 08 nearest-neighbor solder bridge gap [um] *)
    rPad09_RawHeight_um       : LREAL;   (* Pad Cluster 09 measured 3D peak height [um] *)
    rPad09_RawArea_mm2        : LREAL;   (* Pad Cluster 09 measured footprint area [mm2] *)
    rPad09_RawVol_mm3         : LREAL;   (* Pad Cluster 09 integrated 3D paste volume [mm3] *)
    rPad09_RawOffX_um         : LREAL;   (* Pad Cluster 09 X-centroid registration offset [um] *)
    rPad09_RawOffY_um         : LREAL;   (* Pad Cluster 09 Y-centroid registration offset [um] *)
    rPad09_BridgeGap_um       : LREAL;   (* Pad Cluster 09 nearest-neighbor solder bridge gap [um] *)
    rPad10_RawHeight_um       : LREAL;   (* Pad Cluster 10 measured 3D peak height [um] *)
    rPad10_RawArea_mm2        : LREAL;   (* Pad Cluster 10 measured footprint area [mm2] *)
    rPad10_RawVol_mm3         : LREAL;   (* Pad Cluster 10 integrated 3D paste volume [mm3] *)
    rPad10_RawOffX_um         : LREAL;   (* Pad Cluster 10 X-centroid registration offset [um] *)
    rPad10_RawOffY_um         : LREAL;   (* Pad Cluster 10 Y-centroid registration offset [um] *)
    rPad10_BridgeGap_um       : LREAL;   (* Pad Cluster 10 nearest-neighbor solder bridge gap [um] *)
    rPad11_RawHeight_um       : LREAL;   (* Pad Cluster 11 measured 3D peak height [um] *)
    rPad11_RawArea_mm2        : LREAL;   (* Pad Cluster 11 measured footprint area [mm2] *)
    rPad11_RawVol_mm3         : LREAL;   (* Pad Cluster 11 integrated 3D paste volume [mm3] *)
    rPad11_RawOffX_um         : LREAL;   (* Pad Cluster 11 X-centroid registration offset [um] *)
    rPad11_RawOffY_um         : LREAL;   (* Pad Cluster 11 Y-centroid registration offset [um] *)
    rPad11_BridgeGap_um       : LREAL;   (* Pad Cluster 11 nearest-neighbor solder bridge gap [um] *)
    rPad12_RawHeight_um       : LREAL;   (* Pad Cluster 12 measured 3D peak height [um] *)
    rPad12_RawArea_mm2        : LREAL;   (* Pad Cluster 12 measured footprint area [mm2] *)
    rPad12_RawVol_mm3         : LREAL;   (* Pad Cluster 12 integrated 3D paste volume [mm3] *)
    rPad12_RawOffX_um         : LREAL;   (* Pad Cluster 12 X-centroid registration offset [um] *)
    rPad12_RawOffY_um         : LREAL;   (* Pad Cluster 12 Y-centroid registration offset [um] *)
    rPad12_BridgeGap_um       : LREAL;   (* Pad Cluster 12 nearest-neighbor solder bridge gap [um] *)
    rPad13_RawHeight_um       : LREAL;   (* Pad Cluster 13 measured 3D peak height [um] *)
    rPad13_RawArea_mm2        : LREAL;   (* Pad Cluster 13 measured footprint area [mm2] *)
    rPad13_RawVol_mm3         : LREAL;   (* Pad Cluster 13 integrated 3D paste volume [mm3] *)
    rPad13_RawOffX_um         : LREAL;   (* Pad Cluster 13 X-centroid registration offset [um] *)
    rPad13_RawOffY_um         : LREAL;   (* Pad Cluster 13 Y-centroid registration offset [um] *)
    rPad13_BridgeGap_um       : LREAL;   (* Pad Cluster 13 nearest-neighbor solder bridge gap [um] *)
    rPad14_RawHeight_um       : LREAL;   (* Pad Cluster 14 measured 3D peak height [um] *)
    rPad14_RawArea_mm2        : LREAL;   (* Pad Cluster 14 measured footprint area [mm2] *)
    rPad14_RawVol_mm3         : LREAL;   (* Pad Cluster 14 integrated 3D paste volume [mm3] *)
    rPad14_RawOffX_um         : LREAL;   (* Pad Cluster 14 X-centroid registration offset [um] *)
    rPad14_RawOffY_um         : LREAL;   (* Pad Cluster 14 Y-centroid registration offset [um] *)
    rPad14_BridgeGap_um       : LREAL;   (* Pad Cluster 14 nearest-neighbor solder bridge gap [um] *)
    rPad15_RawHeight_um       : LREAL;   (* Pad Cluster 15 measured 3D peak height [um] *)
    rPad15_RawArea_mm2        : LREAL;   (* Pad Cluster 15 measured footprint area [mm2] *)
    rPad15_RawVol_mm3         : LREAL;   (* Pad Cluster 15 integrated 3D paste volume [mm3] *)
    rPad15_RawOffX_um         : LREAL;   (* Pad Cluster 15 X-centroid registration offset [um] *)
    rPad15_RawOffY_um         : LREAL;   (* Pad Cluster 15 Y-centroid registration offset [um] *)
    rPad15_BridgeGap_um       : LREAL;   (* Pad Cluster 15 nearest-neighbor solder bridge gap [um] *)
    rPad16_RawHeight_um       : LREAL;   (* Pad Cluster 16 measured 3D peak height [um] *)
    rPad16_RawArea_mm2        : LREAL;   (* Pad Cluster 16 measured footprint area [mm2] *)
    rPad16_RawVol_mm3         : LREAL;   (* Pad Cluster 16 integrated 3D paste volume [mm3] *)
    rPad16_RawOffX_um         : LREAL;   (* Pad Cluster 16 X-centroid registration offset [um] *)
    rPad16_RawOffY_um         : LREAL;   (* Pad Cluster 16 Y-centroid registration offset [um] *)
    rPad16_BridgeGap_um       : LREAL;   (* Pad Cluster 16 nearest-neighbor solder bridge gap [um] *)
    rPad17_RawHeight_um       : LREAL;   (* Pad Cluster 17 measured 3D peak height [um] *)
    rPad17_RawArea_mm2        : LREAL;   (* Pad Cluster 17 measured footprint area [mm2] *)
    rPad17_RawVol_mm3         : LREAL;   (* Pad Cluster 17 integrated 3D paste volume [mm3] *)
    rPad17_RawOffX_um         : LREAL;   (* Pad Cluster 17 X-centroid registration offset [um] *)
    rPad17_RawOffY_um         : LREAL;   (* Pad Cluster 17 Y-centroid registration offset [um] *)
    rPad17_BridgeGap_um       : LREAL;   (* Pad Cluster 17 nearest-neighbor solder bridge gap [um] *)
    rPad18_RawHeight_um       : LREAL;   (* Pad Cluster 18 measured 3D peak height [um] *)
    rPad18_RawArea_mm2        : LREAL;   (* Pad Cluster 18 measured footprint area [mm2] *)
    rPad18_RawVol_mm3         : LREAL;   (* Pad Cluster 18 integrated 3D paste volume [mm3] *)
    rPad18_RawOffX_um         : LREAL;   (* Pad Cluster 18 X-centroid registration offset [um] *)
    rPad18_RawOffY_um         : LREAL;   (* Pad Cluster 18 Y-centroid registration offset [um] *)
    rPad18_BridgeGap_um       : LREAL;   (* Pad Cluster 18 nearest-neighbor solder bridge gap [um] *)
    rPad19_RawHeight_um       : LREAL;   (* Pad Cluster 19 measured 3D peak height [um] *)
    rPad19_RawArea_mm2        : LREAL;   (* Pad Cluster 19 measured footprint area [mm2] *)
    rPad19_RawVol_mm3         : LREAL;   (* Pad Cluster 19 integrated 3D paste volume [mm3] *)
    rPad19_RawOffX_um         : LREAL;   (* Pad Cluster 19 X-centroid registration offset [um] *)
    rPad19_RawOffY_um         : LREAL;   (* Pad Cluster 19 Y-centroid registration offset [um] *)
    rPad19_BridgeGap_um       : LREAL;   (* Pad Cluster 19 nearest-neighbor solder bridge gap [um] *)
    rPad20_RawHeight_um       : LREAL;   (* Pad Cluster 20 measured 3D peak height [um] *)
    rPad20_RawArea_mm2        : LREAL;   (* Pad Cluster 20 measured footprint area [mm2] *)
    rPad20_RawVol_mm3         : LREAL;   (* Pad Cluster 20 integrated 3D paste volume [mm3] *)
    rPad20_RawOffX_um         : LREAL;   (* Pad Cluster 20 X-centroid registration offset [um] *)
    rPad20_RawOffY_um         : LREAL;   (* Pad Cluster 20 Y-centroid registration offset [um] *)
    rPad20_BridgeGap_um       : LREAL;   (* Pad Cluster 20 nearest-neighbor solder bridge gap [um] *)
    rPad21_RawHeight_um       : LREAL;   (* Pad Cluster 21 measured 3D peak height [um] *)
    rPad21_RawArea_mm2        : LREAL;   (* Pad Cluster 21 measured footprint area [mm2] *)
    rPad21_RawVol_mm3         : LREAL;   (* Pad Cluster 21 integrated 3D paste volume [mm3] *)
    rPad21_RawOffX_um         : LREAL;   (* Pad Cluster 21 X-centroid registration offset [um] *)
    rPad21_RawOffY_um         : LREAL;   (* Pad Cluster 21 Y-centroid registration offset [um] *)
    rPad21_BridgeGap_um       : LREAL;   (* Pad Cluster 21 nearest-neighbor solder bridge gap [um] *)
    rPad22_RawHeight_um       : LREAL;   (* Pad Cluster 22 measured 3D peak height [um] *)
    rPad22_RawArea_mm2        : LREAL;   (* Pad Cluster 22 measured footprint area [mm2] *)
    rPad22_RawVol_mm3         : LREAL;   (* Pad Cluster 22 integrated 3D paste volume [mm3] *)
    rPad22_RawOffX_um         : LREAL;   (* Pad Cluster 22 X-centroid registration offset [um] *)
    rPad22_RawOffY_um         : LREAL;   (* Pad Cluster 22 Y-centroid registration offset [um] *)
    rPad22_BridgeGap_um       : LREAL;   (* Pad Cluster 22 nearest-neighbor solder bridge gap [um] *)
    rPad23_RawHeight_um       : LREAL;   (* Pad Cluster 23 measured 3D peak height [um] *)
    rPad23_RawArea_mm2        : LREAL;   (* Pad Cluster 23 measured footprint area [mm2] *)
    rPad23_RawVol_mm3         : LREAL;   (* Pad Cluster 23 integrated 3D paste volume [mm3] *)
    rPad23_RawOffX_um         : LREAL;   (* Pad Cluster 23 X-centroid registration offset [um] *)
    rPad23_RawOffY_um         : LREAL;   (* Pad Cluster 23 Y-centroid registration offset [um] *)
    rPad23_BridgeGap_um       : LREAL;   (* Pad Cluster 23 nearest-neighbor solder bridge gap [um] *)

    (* === CLOSED-LOOP SMT SCREEN PRINTER INTERFACE & SPC LIMITS === *)
    bPrinter_Online           : BOOL;    (* Upstream SMT screen printer closed-loop TCP/CFX link online [bool] *)
    bPrinter_Busy             : BOOL;    (* Upstream SMT screen printer currently printing [bool] *)
    rPrinter_SqPressAct_N     : LREAL;   (* Printer actual squeegee blade force [N] *)
    rPrinter_PrintSpdAct_mm_s : LREAL;   (* Printer actual squeegee travel speed [mm/s] *)
    rPrinter_OffsetX_Act_um   : LREAL;   (* Printer current stencil alignment X offset [um] *)
    rPrinter_OffsetY_Act_um   : LREAL;   (* Printer current stencil alignment Y offset [um] *)
    rPrinter_Theta_Act_mrad   : LREAL;   (* Printer current stencil rotational theta offset [mrad] *)
    rSPC_Vol_USL_pct          : LREAL;   (* Upper Specification Limit for paste volume [%] *)
    rSPC_Vol_LSL_pct          : LREAL;   (* Lower Specification Limit for paste volume [%] *)
    rSPC_Hgt_USL_um           : LREAL;   (* Upper Specification Limit for paste height [um] *)
    rSPC_Hgt_LSL_um           : LREAL;   (* Lower Specification Limit for paste height [um] *)

    (* === ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL SAFETY INPUTS === *)
    bSafety_EStop_ChA         : BOOL;    (* Dual-channel E-Stop loop Channel A (TRUE=Healthy) [bool] *)
    bSafety_EStop_ChB         : BOOL;    (* Dual-channel E-Stop loop Channel B (TRUE=Healthy) [bool] *)
    bSafety_FrontGate_ChA     : BOOL;    (* Front inspection hood guard switch Channel A [bool] *)
    bSafety_FrontGate_ChB     : BOOL;    (* Front inspection hood guard switch Channel B [bool] *)
    bSafety_RearGate_ChA      : BOOL;    (* Rear maintenance door guard switch Channel A [bool] *)
    bSafety_RearGate_ChB      : BOOL;    (* Rear maintenance door guard switch Channel B [bool] *)
    bSafety_LaserCover_ChA    : BOOL;    (* Class-1 optical projector cover interlock Channel A [bool] *)
    bSafety_LaserCover_ChB    : BOOL;    (* Class-1 optical projector cover interlock Channel B [bool] *)
    bSafety_L1Curtain_ChA     : BOOL;    (* Lane 1 entry/exit muting light curtain Channel A [bool] *)
    bSafety_L1Curtain_ChB     : BOOL;    (* Lane 1 entry/exit muting light curtain Channel B [bool] *)
    bSafety_L2Curtain_ChA     : BOOL;    (* Lane 2 entry/exit muting light curtain Channel A [bool] *)
    bSafety_L2Curtain_ChB     : BOOL;    (* Lane 2 entry/exit muting light curtain Channel B [bool] *)
    bSafety_EDM_ContactorFb   : BOOL;    (* External Device Monitoring STO safety contactor NC feedback [bool] *)
    bSafety_ResetPB           : BOOL;    (* Monitored blue safety reset push-button [bool] *)
END_VAR

VAR_OUTPUT
    (* === PACKML STATE, DUAL-LANE STATUS & SAFETY INTERLOCKS === *)
    ePackMLState              : INT;     (* Current 17-state OMAC PackML FSM state (0..16) [cnt] *)
    iActiveLane               : INT;     (* Currently inspected conveyor lane (0=None, 1=Lane1, 2=Lane2) [cnt] *)
    bSystemReady              : BOOL;    (* Machine homed, calibrated, and safety healthy [bool] *)
    bInspectionActive         : BOOL;    (* Active 3D Moire fringe acquisition in progress [bool] *)
    bSafety_SafeStateActive   : BOOL;    (* Cat 4 PL e STO safe state active (drives/lasers inhibited) [bool] *)
    bSafety_STO_EnableCmd     : BOOL;    (* Dual-channel Safe Torque Off enable to XY/Z servo drives [bool] *)
    bSafety_GuardLockCmd      : BOOL;    (* Solenoid safety guard door lock energize command [bool] *)
    bSafety_InterlockTrip     : BOOL;    (* Any Cat 4 PL e channel or EDM discrepancy tripped [bool] *)

    (* === DUAL-LANE CONVEYOR, CLAMP & SMEMA/HERMES HANDSHAKES === *)
    bL1_UpstreamReq          : BOOL;    (* Lane 1 SMEMA/Hermes ready to accept upstream PCB [bool] *)
    bL1_BoardAvailableOut    : BOOL;    (* Lane 1 inspected PCB ready for downstream [bool] *)
    bL1_BoardPass            : BOOL;    (* Lane 1 final 3D SPI pass/fail judgment (TRUE=PASS) [bool] *)
    bL1_ClampEngagedCmd      : BOOL;    (* Lane 1 pneumatic side-clamp & support-pin command [bool] *)
    bL1_VacValveCmd          : BOOL;    (* Lane 1 vacuum hold-down solenoid command [bool] *)
    rL1_ConvSpeedCmd_mm_s    : LREAL;   (* Lane 1 conveyor motor speed command [mm/s] *)
    bL2_UpstreamReq          : BOOL;    (* Lane 2 SMEMA/Hermes ready to accept upstream PCB [bool] *)
    bL2_BoardAvailableOut    : BOOL;    (* Lane 2 inspected PCB ready for downstream [bool] *)
    bL2_BoardPass            : BOOL;    (* Lane 2 final 3D SPI pass/fail judgment (TRUE=PASS) [bool] *)
    bL2_ClampEngagedCmd      : BOOL;    (* Lane 2 pneumatic side-clamp & support-pin command [bool] *)
    bL2_VacValveCmd          : BOOL;    (* Lane 2 vacuum hold-down solenoid command [bool] *)
    rL2_ConvSpeedCmd_mm_s    : LREAL;   (* Lane 2 conveyor motor speed command [mm/s] *)

    (* === MPC OPTIMAL ACTUATOR COMMANDS & DLP TRIGGER CONTROL === *)
    rCmd_GantryX_Force_N      : LREAL;   (* MPC optimal Gantry X linear motor force [N] *)
    rCmd_GantryX_VelFF_mm_s   : LREAL;   (* MPC optimal Gantry X feedforward velocity [mm/s] *)
    rCmd_GantryY_Force_N      : LREAL;   (* MPC optimal Gantry Y linear motor force [N] *)
    rCmd_GantryY_VelFF_mm_s   : LREAL;   (* MPC optimal Gantry Y feedforward velocity [mm/s] *)
    rCmd_ZStage_Piezo_um      : LREAL;   (* MPC + PCB warp compensated piezo Z-focus command [um] *)
    rCmd_ZStage_VcmForce_N    : LREAL;   (* MPC optimal voice-coil Z-stage force [N] *)
    rCmd_OptCooling_W         : LREAL;   (* MPC optical head Peltier thermal control power [W] *)
    rCmd_DlpLedCurrent_A      : LREAL;   (* MPC regulated DLP blue/cyan LED drive current [A] *)
    rCmd_DlpExposure_ms       : LREAL;   (* Dynamic camera/DLP fringe exposure window [ms] *)
    bCmd_DlpTriggerSeq        : BOOL;    (* Hardware trigger pulse for 4-way 12-frame DLP sequence [bool] *)

    (* === 3D MOIRE PROFILOMETRY, PCB WARP & PASTE DEPOSIT ESTIMATES === *)
    rEst_ZRef_TMR_um          : LREAL;   (* 2oo3 TMR voted laser Z-reference [um] *)
    rEst_Vac_TMR_bar          : LREAL;   (* 2oo3 TMR voted PCB vacuum pressure [bar] *)
    rEst_DlpFlux_TMR_mW_cm2   : LREAL;   (* 2oo3 TMR voted DLP radiometric optical flux [mW/cm2] *)
    rEst_ChamberTemp_TMR_degC : LREAL;   (* 2oo3 TMR voted chamber temperature [deg C] *)
    rEst_UnwrappedHeight_um   : LREAL;   (* Multi-frequency 4-way fused Moire step height [um] *)
    rEst_PcbWarpMax_um        : LREAL;   (* Estimated peak-to-valley PCB warpage across FOV [um] *)
    rEst_PcbTiltX_mrad        : LREAL;   (* Estimated local PCB X-axis slope [mrad] *)
    rEst_PcbTiltY_mrad        : LREAL;   (* Estimated local PCB Y-axis slope [mrad] *)
    rEst_PasteMeanVol_pct     : LREAL;   (* Warp-compensated mean solder paste volume [%] *)
    rEst_PasteMeanArea_pct    : LREAL;   (* Mean solder paste footprint area [%] *)
    rEst_PasteMeanHgt_um      : LREAL;   (* Warp-compensated mean solder paste height [um] *)
    rEst_PasteMeanOffX_um     : LREAL;   (* Mean X-axis print registration offset [um] *)
    rEst_PasteMeanOffY_um     : LREAL;   (* Mean Y-axis print registration offset [um] *)
    rEst_PasteCoplanarity_um  : LREAL;   (* Multi-pad solder paste coplanarity spread [um] *)
    iDefect_BridgingCnt       : DINT;    (* Active board solder bridging defect count [cnt] *)
    iDefect_InsufficientCnt   : DINT;    (* Active board insufficient paste volume (<50%) count [cnt] *)
    iDefect_ExcessCnt         : DINT;    (* Active board excess paste volume (>150%) count [cnt] *)
    iDefect_MissingCnt        : DINT;    (* Active board missing deposit (<15%) count [cnt] *)
    iDefect_ShiftCnt          : DINT;    (* Active board XY misalignment (>35 um) count [cnt] *)

    (* === CLOSED-LOOP SMT SCREEN PRINTER CORRECTION OUTPUTS === *)
    bPrinter_CorrValid        : BOOL;    (* Validated closed-loop printer feedback packet ready [bool] *)
    rCmd_PrinterCorrX_um      : LREAL;   (* EWMA-damped printer stencil X alignment trim [um] *)
    rCmd_PrinterCorrY_um      : LREAL;   (* EWMA-damped printer stencil Y alignment trim [um] *)
    rCmd_PrinterCorrTheta_mrad: LREAL;   (* EWMA-damped printer stencil theta trim [mrad] *)
    rCmd_PrinterSqForceTrim_N : LREAL;   (* Printer squeegee pressure closed-loop trim [N] *)
    rCmd_PrinterSpdTrim_mm_s  : LREAL;   (* Printer squeegee speed closed-loop trim [mm/s] *)
    bCmd_PrinterTriggerWipe   : BOOL;    (* Request automatic under-stencil solvent wipe cycle [bool] *)
    bCmd_PrinterLineHold      : BOOL;    (* Upstream printer stop-line interlock on consecutive defects [bool] *)

    (* === 50-PANEL ROLLING SPC & 32-BIT BIT-PACKED TELEMETRY === *)
    rSPC_MeanVol_50_pct       : LREAL;   (* Rolling 50-panel solder paste volume mean [%] *)
    rSPC_StdVol_50_pct        : LREAL;   (* Rolling 50-panel solder paste volume std dev [%] *)
    rSPC_Cp_Volume            : LREAL;   (* Process potential capability Cp (volume) [cnt] *)
    rSPC_Cpk_Volume           : LREAL;   (* Process centering capability Cpk (volume) [cnt] *)
    rSPC_Cpk_Height           : LREAL;   (* Process centering capability Cpk (height) [cnt] *)
    bSPC_OutOfControl         : BOOL;    (* Western Electric SPC rule violation active [bool] *)
    dwStatusWord_0            : DWORD;   (* 32-bit packed system/PackML/lane status register 0 [cnt] *)
    dwStatusWord_1            : DWORD;   (* 32-bit packed optics/MPC/printer status register 1 [cnt] *)
    dwAlarmWord_0             : DWORD;   (* 32-bit packed ISA-18.2 alarm active flags 0..23 [cnt] *)
    dwAlarmWord_1             : DWORD;   (* 32-bit packed ISA-18.2 critical & ack flags [cnt] *)
    dwSafetyDiagWord          : DWORD;   (* 32-bit packed ISO 13849-1 Cat 4 PL e diagnostics [cnt] *)
    iHighestAlarmPriority     : INT;     (* Highest active ISA-18.2 priority (0=None, 1=Crit..4=Diag) [cnt] *)
    rMPC_TotalCost_J          : LREAL;   (* Converged receding-horizon MPC quadratic objective value [cnt] *)
END_VAR

VAR
    (* === INITIALIZATION & TIMING === *)
    bInitMatrices             : BOOL := FALSE; (* One-shot state-space & MPC matrix initialization [bool] *)
    rDt_s                     : LREAL := 0.002; (* Discrete sampling interval Ts [s] *)
    iScanCounter              : DINT := 0;      (* Monotonic PLC execution scan counter [cnt] *)
    iLoopIdx                  : INT := 0;       (* General loop iterator [cnt] *)
    iZoneIdx                  : INT := 0;       (* FOV zone iterator [cnt] *)
    rTmpVal                   : LREAL := 0.0;   (* General math scratchpad [cnt] *)
    rTmpSum                   : LREAL := 0.0;   (* General accumulator scratchpad [cnt] *)

    (* === PHASE 1: 2oo3 TMR VOTING STRUCTURES & DISCREPANCY TIMERS === *)
    (* Triad: Laser Interferometer Optical Z-Reference [um] *)
    rTMR_ZRef_Voted        : LREAL := 0.0; (* Voted output [um] *)
    rTMR_ZRef_PrevOut      : LREAL := 0.0; (* Previous scan output for bumpless slew [um] *)
    rTMR_ZRef_RawTarget    : LREAL := 0.0; (* Pre-slew raw voted target [um] *)
    rTMR_ZRef_DiscLim      : LREAL := 2.5; (* Max pairwise deviation [um] *)
    rTMR_ZRef_DiffAB       : LREAL := 0.0;   (* |ChA - ChB| discrepancy [um] *)
    rTMR_ZRef_DiffBC       : LREAL := 0.0;   (* |ChB - ChC| discrepancy [um] *)
    rTMR_ZRef_DiffAC       : LREAL := 0.0;   (* |ChA - ChC| discrepancy [um] *)
    bTMR_ZRef_OkA          : BOOL := TRUE;   (* Channel A range & fault health [bool] *)
    bTMR_ZRef_OkB          : BOOL := TRUE;   (* Channel B range & fault health [bool] *)
    bTMR_ZRef_OkC          : BOOL := TRUE;   (* Channel C range & fault health [bool] *)
    bTMR_ZRef_FaultA       : BOOL := FALSE;  (* Latched Channel A discrepancy fault [bool] *)
    bTMR_ZRef_FaultB       : BOOL := FALSE;  (* Latched Channel B discrepancy fault [bool] *)
    bTMR_ZRef_FaultC       : BOOL := FALSE;  (* Latched Channel C discrepancy fault [bool] *)
    bTMR_ZRef_Degraded1oo2 : BOOL := FALSE;  (* Operating in 1oo2 degraded mode [bool] *)
    bTMR_ZRef_Degraded1oo1 : BOOL := FALSE;  (* Operating in 1oo1 degraded mode [bool] *)
    bTMR_ZRef_AllFailed    : BOOL := FALSE;  (* Total triad loss safe fallback [bool] *)
    iTMR_ZRef_Mode         : INT := 3;       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SafeFallback [cnt] *)
    tonTMR_ZRef_DiscA      : TON;            (* Channel A discrepancy dwell timer [ms] *)
    tonTMR_ZRef_DiscB      : TON;            (* Channel B discrepancy dwell timer [ms] *)
    tonTMR_ZRef_DiscC      : TON;            (* Channel C discrepancy dwell timer [ms] *)
    tonTMR_ZRef_Reint      : TON;            (* Channel re-integration stability timer [ms] *)
    (* Triad: PCB Vacuum Hold-Down Manifold Pressure [bar] *)
    rTMR_Vac_Voted        : LREAL := -0.75; (* Voted output [bar] *)
    rTMR_Vac_PrevOut      : LREAL := -0.75; (* Previous scan output for bumpless slew [bar] *)
    rTMR_Vac_RawTarget    : LREAL := -0.75; (* Pre-slew raw voted target [bar] *)
    rTMR_Vac_DiscLim      : LREAL := 0.06; (* Max pairwise deviation [bar] *)
    rTMR_Vac_DiffAB       : LREAL := 0.0;   (* |ChA - ChB| discrepancy [bar] *)
    rTMR_Vac_DiffBC       : LREAL := 0.0;   (* |ChB - ChC| discrepancy [bar] *)
    rTMR_Vac_DiffAC       : LREAL := 0.0;   (* |ChA - ChC| discrepancy [bar] *)
    bTMR_Vac_OkA          : BOOL := TRUE;   (* Channel A range & fault health [bool] *)
    bTMR_Vac_OkB          : BOOL := TRUE;   (* Channel B range & fault health [bool] *)
    bTMR_Vac_OkC          : BOOL := TRUE;   (* Channel C range & fault health [bool] *)
    bTMR_Vac_FaultA       : BOOL := FALSE;  (* Latched Channel A discrepancy fault [bool] *)
    bTMR_Vac_FaultB       : BOOL := FALSE;  (* Latched Channel B discrepancy fault [bool] *)
    bTMR_Vac_FaultC       : BOOL := FALSE;  (* Latched Channel C discrepancy fault [bool] *)
    bTMR_Vac_Degraded1oo2 : BOOL := FALSE;  (* Operating in 1oo2 degraded mode [bool] *)
    bTMR_Vac_Degraded1oo1 : BOOL := FALSE;  (* Operating in 1oo1 degraded mode [bool] *)
    bTMR_Vac_AllFailed    : BOOL := FALSE;  (* Total triad loss safe fallback [bool] *)
    iTMR_Vac_Mode         : INT := 3;       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SafeFallback [cnt] *)
    tonTMR_Vac_DiscA      : TON;            (* Channel A discrepancy dwell timer [ms] *)
    tonTMR_Vac_DiscB      : TON;            (* Channel B discrepancy dwell timer [ms] *)
    tonTMR_Vac_DiscC      : TON;            (* Channel C discrepancy dwell timer [ms] *)
    tonTMR_Vac_Reint      : TON;            (* Channel re-integration stability timer [ms] *)
    (* Triad: DLP Optical Flux Radiometer [mW/cm2] *)
    rTMR_DlpFlux_Voted        : LREAL := 420.0; (* Voted output [mW/cm2] *)
    rTMR_DlpFlux_PrevOut      : LREAL := 420.0; (* Previous scan output for bumpless slew [mW/cm2] *)
    rTMR_DlpFlux_RawTarget    : LREAL := 420.0; (* Pre-slew raw voted target [mW/cm2] *)
    rTMR_DlpFlux_DiscLim      : LREAL := 18.0; (* Max pairwise deviation [mW/cm2] *)
    rTMR_DlpFlux_DiffAB       : LREAL := 0.0;   (* |ChA - ChB| discrepancy [mW/cm2] *)
    rTMR_DlpFlux_DiffBC       : LREAL := 0.0;   (* |ChB - ChC| discrepancy [mW/cm2] *)
    rTMR_DlpFlux_DiffAC       : LREAL := 0.0;   (* |ChA - ChC| discrepancy [mW/cm2] *)
    bTMR_DlpFlux_OkA          : BOOL := TRUE;   (* Channel A range & fault health [bool] *)
    bTMR_DlpFlux_OkB          : BOOL := TRUE;   (* Channel B range & fault health [bool] *)
    bTMR_DlpFlux_OkC          : BOOL := TRUE;   (* Channel C range & fault health [bool] *)
    bTMR_DlpFlux_FaultA       : BOOL := FALSE;  (* Latched Channel A discrepancy fault [bool] *)
    bTMR_DlpFlux_FaultB       : BOOL := FALSE;  (* Latched Channel B discrepancy fault [bool] *)
    bTMR_DlpFlux_FaultC       : BOOL := FALSE;  (* Latched Channel C discrepancy fault [bool] *)
    bTMR_DlpFlux_Degraded1oo2 : BOOL := FALSE;  (* Operating in 1oo2 degraded mode [bool] *)
    bTMR_DlpFlux_Degraded1oo1 : BOOL := FALSE;  (* Operating in 1oo1 degraded mode [bool] *)
    bTMR_DlpFlux_AllFailed    : BOOL := FALSE;  (* Total triad loss safe fallback [bool] *)
    iTMR_DlpFlux_Mode         : INT := 3;       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SafeFallback [cnt] *)
    tonTMR_DlpFlux_DiscA      : TON;            (* Channel A discrepancy dwell timer [ms] *)
    tonTMR_DlpFlux_DiscB      : TON;            (* Channel B discrepancy dwell timer [ms] *)
    tonTMR_DlpFlux_DiscC      : TON;            (* Channel C discrepancy dwell timer [ms] *)
    tonTMR_DlpFlux_Reint      : TON;            (* Channel re-integration stability timer [ms] *)
    (* Triad: Inspection Chamber Air Thermal Sensor [deg C] *)
    rTMR_ChamberTemp_Voted        : LREAL := 23.0; (* Voted output [deg C] *)
    rTMR_ChamberTemp_PrevOut      : LREAL := 23.0; (* Previous scan output for bumpless slew [deg C] *)
    rTMR_ChamberTemp_RawTarget    : LREAL := 23.0; (* Pre-slew raw voted target [deg C] *)
    rTMR_ChamberTemp_DiscLim      : LREAL := 0.6; (* Max pairwise deviation [deg C] *)
    rTMR_ChamberTemp_DiffAB       : LREAL := 0.0;   (* |ChA - ChB| discrepancy [deg C] *)
    rTMR_ChamberTemp_DiffBC       : LREAL := 0.0;   (* |ChB - ChC| discrepancy [deg C] *)
    rTMR_ChamberTemp_DiffAC       : LREAL := 0.0;   (* |ChA - ChC| discrepancy [deg C] *)
    bTMR_ChamberTemp_OkA          : BOOL := TRUE;   (* Channel A range & fault health [bool] *)
    bTMR_ChamberTemp_OkB          : BOOL := TRUE;   (* Channel B range & fault health [bool] *)
    bTMR_ChamberTemp_OkC          : BOOL := TRUE;   (* Channel C range & fault health [bool] *)
    bTMR_ChamberTemp_FaultA       : BOOL := FALSE;  (* Latched Channel A discrepancy fault [bool] *)
    bTMR_ChamberTemp_FaultB       : BOOL := FALSE;  (* Latched Channel B discrepancy fault [bool] *)
    bTMR_ChamberTemp_FaultC       : BOOL := FALSE;  (* Latched Channel C discrepancy fault [bool] *)
    bTMR_ChamberTemp_Degraded1oo2 : BOOL := FALSE;  (* Operating in 1oo2 degraded mode [bool] *)
    bTMR_ChamberTemp_Degraded1oo1 : BOOL := FALSE;  (* Operating in 1oo1 degraded mode [bool] *)
    bTMR_ChamberTemp_AllFailed    : BOOL := FALSE;  (* Total triad loss safe fallback [bool] *)
    iTMR_ChamberTemp_Mode         : INT := 3;       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SafeFallback [cnt] *)
    tonTMR_ChamberTemp_DiscA      : TON;            (* Channel A discrepancy dwell timer [ms] *)
    tonTMR_ChamberTemp_DiscB      : TON;            (* Channel B discrepancy dwell timer [ms] *)
    tonTMR_ChamberTemp_DiscC      : TON;            (* Channel C discrepancy dwell timer [ms] *)
    tonTMR_ChamberTemp_Reint      : TON;            (* Channel re-integration stability timer [ms] *)

    (* === PHASE 2: 8x8 DISCRETE STATE-SPACE MATRICES & LUENBERGER OBSERVER === *)
    A_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* Discrete state transition matrix A (8x8) [cnt] *)
    B_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* Discrete input coupling matrix B (8x8) [cnt] *)
    C_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* Discrete output observation matrix C (8x8) [cnt] *)
    D_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* Direct feedthrough matrix D (8x8) [cnt] *)
    L_Obs     : ARRAY[0..7, 0..7] OF LREAL; (* Luenberger observer innovation gain matrix (8x8) [cnt] *)
    Q_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* MPC stage state error penalty matrix Q (8x8) [cnt] *)
    R_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* MPC stage actuator effort penalty matrix R (8x8) [cnt] *)
    P_Mat     : ARRAY[0..7, 0..7] OF LREAL; (* MPC terminal state penalty matrix P (8x8) [cnt] *)

    x_k_0     : LREAL := 0.0; (* State x[0]: Gantry X-axis position tracking error [um] *)
    x_k_1     : LREAL := 0.0; (* State x[1]: Gantry X-axis scan velocity [mm/s] *)
    x_k_2     : LREAL := 0.0; (* State x[2]: Gantry Y-axis position tracking error [um] *)
    x_k_3     : LREAL := 0.0; (* State x[3]: Gantry Y-axis scan velocity [mm/s] *)
    x_k_4     : LREAL := 0.0; (* State x[4]: Piezo-VCM Z-focus stage relative displacement [um] *)
    x_k_5     : LREAL := 0.0; (* State x[5]: Piezo-VCM Z-focus stage vertical velocity [mm/s] *)
    x_k_6     : LREAL := 0.0; (* State x[6]: Optical bridge thermal Z-expansion drift [um] *)
    x_k_7     : LREAL := 0.0; (* State x[7]: DLP multi-frequency illuminator radiometric flux [mW/cm2] *)
    x_k1_0    : LREAL := 0.0; (* Next state x[k+1,0] [cnt] *)
    x_k1_1    : LREAL := 0.0; (* Next state x[k+1,1] [cnt] *)
    x_k1_2    : LREAL := 0.0; (* Next state x[k+1,2] [cnt] *)
    x_k1_3    : LREAL := 0.0; (* Next state x[k+1,3] [cnt] *)
    x_k1_4    : LREAL := 0.0; (* Next state x[k+1,4] [cnt] *)
    x_k1_5    : LREAL := 0.0; (* Next state x[k+1,5] [cnt] *)
    x_k1_6    : LREAL := 0.0; (* Next state x[k+1,6] [cnt] *)
    x_k1_7    : LREAL := 0.0; (* Next state x[k+1,7] [cnt] *)
    x_ref_0   : LREAL := 0.0; (* Reference trajectory state x_ref[0] [cnt] *)
    x_ref_1   : LREAL := 0.0; (* Reference trajectory state x_ref[1] [cnt] *)
    x_ref_2   : LREAL := 0.0; (* Reference trajectory state x_ref[2] [cnt] *)
    x_ref_3   : LREAL := 0.0; (* Reference trajectory state x_ref[3] [cnt] *)
    x_ref_4   : LREAL := 0.0; (* Reference trajectory state x_ref[4] [cnt] *)
    x_ref_5   : LREAL := 0.0; (* Reference trajectory state x_ref[5] [cnt] *)
    x_ref_6   : LREAL := 0.0; (* Reference trajectory state x_ref[6] [cnt] *)
    x_ref_7   : LREAL := 0.0; (* Reference trajectory state x_ref[7] [cnt] *)
    u_k_0     : LREAL := 0.0; (* Input u[0]: Gantry X linear motor force command [N] *)
    u_k_1     : LREAL := 0.0; (* Input u[1]: Gantry X velocity feedforward trim [mm/s] *)
    u_k_2     : LREAL := 0.0; (* Input u[2]: Gantry Y linear motor force command [N] *)
    u_k_3     : LREAL := 0.0; (* Input u[3]: Gantry Y velocity feedforward trim [mm/s] *)
    u_k_4     : LREAL := 0.0; (* Input u[4]: Piezo Z-stage fast focus command [um] *)
    u_k_5     : LREAL := 0.0; (* Input u[5]: Voice-coil Z-stage coarse thrust command [N] *)
    u_k_6     : LREAL := 0.0; (* Input u[6]: Optical head thermoelectric Peltier cooling trim [W] *)
    u_k_7     : LREAL := 0.0; (* Input u[7]: DLP blue/cyan LED driver current setpoint [A] *)
    y_k_0     : LREAL := 0.0; (* Predicted output y_k[0] [cnt] *)
    y_k_1     : LREAL := 0.0; (* Predicted output y_k[1] [cnt] *)
    y_k_2     : LREAL := 0.0; (* Predicted output y_k[2] [cnt] *)
    y_k_3     : LREAL := 0.0; (* Predicted output y_k[3] [cnt] *)
    y_k_4     : LREAL := 0.0; (* Predicted output y_k[4] [cnt] *)
    y_k_5     : LREAL := 0.0; (* Predicted output y_k[5] [cnt] *)
    y_k_6     : LREAL := 0.0; (* Predicted output y_k[6] [cnt] *)
    y_k_7     : LREAL := 0.0; (* Predicted output y_k[7] [cnt] *)
    y_meas_0  : LREAL := 0.0; (* Measured physical output y_meas[0] [cnt] *)
    y_meas_1  : LREAL := 0.0; (* Measured physical output y_meas[1] [cnt] *)
    y_meas_2  : LREAL := 0.0; (* Measured physical output y_meas[2] [cnt] *)
    y_meas_3  : LREAL := 0.0; (* Measured physical output y_meas[3] [cnt] *)
    y_meas_4  : LREAL := 0.0; (* Measured physical output y_meas[4] [cnt] *)
    y_meas_5  : LREAL := 0.0; (* Measured physical output y_meas[5] [cnt] *)
    y_meas_6  : LREAL := 0.0; (* Measured physical output y_meas[6] [cnt] *)
    y_meas_7  : LREAL := 0.0; (* Measured physical output y_meas[7] [cnt] *)
    y_innov_0 : LREAL := 0.0; (* Observer innovation y_meas - y_k [0] [cnt] *)
    y_innov_1 : LREAL := 0.0; (* Observer innovation y_meas - y_k [1] [cnt] *)
    y_innov_2 : LREAL := 0.0; (* Observer innovation y_meas - y_k [2] [cnt] *)
    y_innov_3 : LREAL := 0.0; (* Observer innovation y_meas - y_k [3] [cnt] *)
    y_innov_4 : LREAL := 0.0; (* Observer innovation y_meas - y_k [4] [cnt] *)
    y_innov_5 : LREAL := 0.0; (* Observer innovation y_meas - y_k [5] [cnt] *)
    y_innov_6 : LREAL := 0.0; (* Observer innovation y_meas - y_k [6] [cnt] *)
    y_innov_7 : LREAL := 0.0; (* Observer innovation y_meas - y_k [7] [cnt] *)

    (* === PHASE 2B: 4-WAY MULTI-FREQUENCY MOIRE PHASE PROFILOMETRY & UNWRAPPING === *)
    rPhi_N_L1_rad   : LREAL := 0.0; (* Wrapped phase N Lambda1 [-pi..pi] [rad] *)
    rMod_N_L1_lsb   : LREAL := 0.0; (* Fringe modulation amplitude N Lambda1 [LSB] *)
    rPhi_N_L2_rad   : LREAL := 0.0; (* Wrapped phase N Lambda2 [-pi..pi] [rad] *)
    rMod_N_L2_lsb   : LREAL := 0.0; (* Fringe modulation amplitude N Lambda2 [LSB] *)
    rPhi_N_L3_rad   : LREAL := 0.0; (* Wrapped phase N Lambda3 [-pi..pi] [rad] *)
    rMod_N_L3_lsb   : LREAL := 0.0; (* Fringe modulation amplitude N Lambda3 [LSB] *)
    rPhi_N_Beat12_rad : LREAL := 0.0; (* Synthetic beat phase Lambda12=600 [um] N [rad] *)
    rPhi_N_Beat23_rad : LREAL := 0.0; (* Synthetic beat phase Lambda23=1800 [um] N [rad] *)
    rPhi_N_Unwrap_rad : LREAL := 0.0; (* Temporally unwrapped absolute phase N [rad] *)
    rHgt_N_um         : LREAL := 0.0; (* Directional reconstructed 3D height N [um] *)
    rWt_N             : LREAL := 0.25;(* Shadow-free modulation fusion weight N [cnt] *)
    rPhi_E_L1_rad   : LREAL := 0.0; (* Wrapped phase E Lambda1 [-pi..pi] [rad] *)
    rMod_E_L1_lsb   : LREAL := 0.0; (* Fringe modulation amplitude E Lambda1 [LSB] *)
    rPhi_E_L2_rad   : LREAL := 0.0; (* Wrapped phase E Lambda2 [-pi..pi] [rad] *)
    rMod_E_L2_lsb   : LREAL := 0.0; (* Fringe modulation amplitude E Lambda2 [LSB] *)
    rPhi_E_L3_rad   : LREAL := 0.0; (* Wrapped phase E Lambda3 [-pi..pi] [rad] *)
    rMod_E_L3_lsb   : LREAL := 0.0; (* Fringe modulation amplitude E Lambda3 [LSB] *)
    rPhi_E_Beat12_rad : LREAL := 0.0; (* Synthetic beat phase Lambda12=600 [um] E [rad] *)
    rPhi_E_Beat23_rad : LREAL := 0.0; (* Synthetic beat phase Lambda23=1800 [um] E [rad] *)
    rPhi_E_Unwrap_rad : LREAL := 0.0; (* Temporally unwrapped absolute phase E [rad] *)
    rHgt_E_um         : LREAL := 0.0; (* Directional reconstructed 3D height E [um] *)
    rWt_E             : LREAL := 0.25;(* Shadow-free modulation fusion weight E [cnt] *)
    rPhi_S_L1_rad   : LREAL := 0.0; (* Wrapped phase S Lambda1 [-pi..pi] [rad] *)
    rMod_S_L1_lsb   : LREAL := 0.0; (* Fringe modulation amplitude S Lambda1 [LSB] *)
    rPhi_S_L2_rad   : LREAL := 0.0; (* Wrapped phase S Lambda2 [-pi..pi] [rad] *)
    rMod_S_L2_lsb   : LREAL := 0.0; (* Fringe modulation amplitude S Lambda2 [LSB] *)
    rPhi_S_L3_rad   : LREAL := 0.0; (* Wrapped phase S Lambda3 [-pi..pi] [rad] *)
    rMod_S_L3_lsb   : LREAL := 0.0; (* Fringe modulation amplitude S Lambda3 [LSB] *)
    rPhi_S_Beat12_rad : LREAL := 0.0; (* Synthetic beat phase Lambda12=600 [um] S [rad] *)
    rPhi_S_Beat23_rad : LREAL := 0.0; (* Synthetic beat phase Lambda23=1800 [um] S [rad] *)
    rPhi_S_Unwrap_rad : LREAL := 0.0; (* Temporally unwrapped absolute phase S [rad] *)
    rHgt_S_um         : LREAL := 0.0; (* Directional reconstructed 3D height S [um] *)
    rWt_S             : LREAL := 0.25;(* Shadow-free modulation fusion weight S [cnt] *)
    rPhi_W_L1_rad   : LREAL := 0.0; (* Wrapped phase W Lambda1 [-pi..pi] [rad] *)
    rMod_W_L1_lsb   : LREAL := 0.0; (* Fringe modulation amplitude W Lambda1 [LSB] *)
    rPhi_W_L2_rad   : LREAL := 0.0; (* Wrapped phase W Lambda2 [-pi..pi] [rad] *)
    rMod_W_L2_lsb   : LREAL := 0.0; (* Fringe modulation amplitude W Lambda2 [LSB] *)
    rPhi_W_L3_rad   : LREAL := 0.0; (* Wrapped phase W Lambda3 [-pi..pi] [rad] *)
    rMod_W_L3_lsb   : LREAL := 0.0; (* Fringe modulation amplitude W Lambda3 [LSB] *)
    rPhi_W_Beat12_rad : LREAL := 0.0; (* Synthetic beat phase Lambda12=600 [um] W [rad] *)
    rPhi_W_Beat23_rad : LREAL := 0.0; (* Synthetic beat phase Lambda23=1800 [um] W [rad] *)
    rPhi_W_Unwrap_rad : LREAL := 0.0; (* Temporally unwrapped absolute phase W [rad] *)
    rHgt_W_um         : LREAL := 0.0; (* Directional reconstructed 3D height W [um] *)
    rWt_W             : LREAL := 0.25;(* Shadow-free modulation fusion weight W [cnt] *)
    rMoire_Sens_um_rad        : LREAL := 63.661977; (* Effective Z sensitivity [um/rad] *)
    rMoire_Pi                 : LREAL := 3.14159265358979; (* Mathematical constant pi [rad] *)
    rMoire_TwoPi              : LREAL := 6.28318530717959; (* Mathematical constant 2*pi [rad] *)

    (* === PHASE 2C: QUADRATIC PCB WARP SURFACE FIT (z = a0 + a1*x + a2*y + a3*x^2 + a4*x*y + a5*y^2) === *)
    rWarp_Coeff_a0            : LREAL := 0.0; (* Quadratic warp model parameter a0 [um] *)
    rWarp_Coeff_a1            : LREAL := 0.0; (* Quadratic warp model parameter a1 [um] *)
    rWarp_Coeff_a2            : LREAL := 0.0; (* Quadratic warp model parameter a2 [um] *)
    rWarp_Coeff_a3            : LREAL := 0.0; (* Quadratic warp model parameter a3 [um] *)
    rWarp_Coeff_a4            : LREAL := 0.0; (* Quadratic warp model parameter a4 [um] *)
    rWarp_Coeff_a5            : LREAL := 0.0; (* Quadratic warp model parameter a5 [um] *)
    rWarp_FitZ_00_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 00 [um] *)
    rWarp_ResZ_00_um         : LREAL := 0.0; (* Warp surface residual at Zone 00 [um] *)
    rWarp_FitZ_01_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 01 [um] *)
    rWarp_ResZ_01_um         : LREAL := 0.0; (* Warp surface residual at Zone 01 [um] *)
    rWarp_FitZ_02_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 02 [um] *)
    rWarp_ResZ_02_um         : LREAL := 0.0; (* Warp surface residual at Zone 02 [um] *)
    rWarp_FitZ_03_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 03 [um] *)
    rWarp_ResZ_03_um         : LREAL := 0.0; (* Warp surface residual at Zone 03 [um] *)
    rWarp_FitZ_04_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 04 [um] *)
    rWarp_ResZ_04_um         : LREAL := 0.0; (* Warp surface residual at Zone 04 [um] *)
    rWarp_FitZ_05_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 05 [um] *)
    rWarp_ResZ_05_um         : LREAL := 0.0; (* Warp surface residual at Zone 05 [um] *)
    rWarp_FitZ_06_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 06 [um] *)
    rWarp_ResZ_06_um         : LREAL := 0.0; (* Warp surface residual at Zone 06 [um] *)
    rWarp_FitZ_07_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 07 [um] *)
    rWarp_ResZ_07_um         : LREAL := 0.0; (* Warp surface residual at Zone 07 [um] *)
    rWarp_FitZ_08_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 08 [um] *)
    rWarp_ResZ_08_um         : LREAL := 0.0; (* Warp surface residual at Zone 08 [um] *)
    rWarp_FitZ_09_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 09 [um] *)
    rWarp_ResZ_09_um         : LREAL := 0.0; (* Warp surface residual at Zone 09 [um] *)
    rWarp_FitZ_10_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 10 [um] *)
    rWarp_ResZ_10_um         : LREAL := 0.0; (* Warp surface residual at Zone 10 [um] *)
    rWarp_FitZ_11_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 11 [um] *)
    rWarp_ResZ_11_um         : LREAL := 0.0; (* Warp surface residual at Zone 11 [um] *)
    rWarp_FitZ_12_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 12 [um] *)
    rWarp_ResZ_12_um         : LREAL := 0.0; (* Warp surface residual at Zone 12 [um] *)
    rWarp_FitZ_13_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 13 [um] *)
    rWarp_ResZ_13_um         : LREAL := 0.0; (* Warp surface residual at Zone 13 [um] *)
    rWarp_FitZ_14_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 14 [um] *)
    rWarp_ResZ_14_um         : LREAL := 0.0; (* Warp surface residual at Zone 14 [um] *)
    rWarp_FitZ_15_um         : LREAL := 0.0; (* Fitted warp surface height at Zone 15 [um] *)
    rWarp_ResZ_15_um         : LREAL := 0.0; (* Warp surface residual at Zone 15 [um] *)
    rWarp_CenterComp_um       : LREAL := 0.0; (* Dynamic Z-focus feedforward at active FOV center [um] *)
    rWarp_MeanZ_um            : LREAL := 0.0; (* Mean bare-board reference plane Z [um] *)
    rWarp_MaxZ_um             : LREAL := 0.0; (* Maximum observed bare-board Z [um] *)
    rWarp_MinZ_um             : LREAL := 0.0; (* Minimum observed bare-board Z [um] *)
    rWarp_LearnRate           : LREAL := 0.15;(* Recursive gradient descent step for warp plane [cnt] *)

    (* === PHASE 2D: SOLDER PASTE DEPOSIT OBSERVER & CLOSED-LOOP PRINTER EWMA === *)
    rPad00_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 00 height [um] *)
    rPad00_VolPct            : LREAL := 100.0;(* Pad 00 normalized volume [%] *)
    rPad00_AreaPct           : LREAL := 100.0;(* Pad 00 normalized area [%] *)
    iPad00_DefectCode        : INT := 0;   (* Pad 00 defect classification bitmap [cnt] *)
    rPad01_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 01 height [um] *)
    rPad01_VolPct            : LREAL := 100.0;(* Pad 01 normalized volume [%] *)
    rPad01_AreaPct           : LREAL := 100.0;(* Pad 01 normalized area [%] *)
    iPad01_DefectCode        : INT := 0;   (* Pad 01 defect classification bitmap [cnt] *)
    rPad02_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 02 height [um] *)
    rPad02_VolPct            : LREAL := 100.0;(* Pad 02 normalized volume [%] *)
    rPad02_AreaPct           : LREAL := 100.0;(* Pad 02 normalized area [%] *)
    iPad02_DefectCode        : INT := 0;   (* Pad 02 defect classification bitmap [cnt] *)
    rPad03_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 03 height [um] *)
    rPad03_VolPct            : LREAL := 100.0;(* Pad 03 normalized volume [%] *)
    rPad03_AreaPct           : LREAL := 100.0;(* Pad 03 normalized area [%] *)
    iPad03_DefectCode        : INT := 0;   (* Pad 03 defect classification bitmap [cnt] *)
    rPad04_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 04 height [um] *)
    rPad04_VolPct            : LREAL := 100.0;(* Pad 04 normalized volume [%] *)
    rPad04_AreaPct           : LREAL := 100.0;(* Pad 04 normalized area [%] *)
    iPad04_DefectCode        : INT := 0;   (* Pad 04 defect classification bitmap [cnt] *)
    rPad05_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 05 height [um] *)
    rPad05_VolPct            : LREAL := 100.0;(* Pad 05 normalized volume [%] *)
    rPad05_AreaPct           : LREAL := 100.0;(* Pad 05 normalized area [%] *)
    iPad05_DefectCode        : INT := 0;   (* Pad 05 defect classification bitmap [cnt] *)
    rPad06_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 06 height [um] *)
    rPad06_VolPct            : LREAL := 100.0;(* Pad 06 normalized volume [%] *)
    rPad06_AreaPct           : LREAL := 100.0;(* Pad 06 normalized area [%] *)
    iPad06_DefectCode        : INT := 0;   (* Pad 06 defect classification bitmap [cnt] *)
    rPad07_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 07 height [um] *)
    rPad07_VolPct            : LREAL := 100.0;(* Pad 07 normalized volume [%] *)
    rPad07_AreaPct           : LREAL := 100.0;(* Pad 07 normalized area [%] *)
    iPad07_DefectCode        : INT := 0;   (* Pad 07 defect classification bitmap [cnt] *)
    rPad08_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 08 height [um] *)
    rPad08_VolPct            : LREAL := 100.0;(* Pad 08 normalized volume [%] *)
    rPad08_AreaPct           : LREAL := 100.0;(* Pad 08 normalized area [%] *)
    iPad08_DefectCode        : INT := 0;   (* Pad 08 defect classification bitmap [cnt] *)
    rPad09_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 09 height [um] *)
    rPad09_VolPct            : LREAL := 100.0;(* Pad 09 normalized volume [%] *)
    rPad09_AreaPct           : LREAL := 100.0;(* Pad 09 normalized area [%] *)
    iPad09_DefectCode        : INT := 0;   (* Pad 09 defect classification bitmap [cnt] *)
    rPad10_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 10 height [um] *)
    rPad10_VolPct            : LREAL := 100.0;(* Pad 10 normalized volume [%] *)
    rPad10_AreaPct           : LREAL := 100.0;(* Pad 10 normalized area [%] *)
    iPad10_DefectCode        : INT := 0;   (* Pad 10 defect classification bitmap [cnt] *)
    rPad11_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 11 height [um] *)
    rPad11_VolPct            : LREAL := 100.0;(* Pad 11 normalized volume [%] *)
    rPad11_AreaPct           : LREAL := 100.0;(* Pad 11 normalized area [%] *)
    iPad11_DefectCode        : INT := 0;   (* Pad 11 defect classification bitmap [cnt] *)
    rPad12_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 12 height [um] *)
    rPad12_VolPct            : LREAL := 100.0;(* Pad 12 normalized volume [%] *)
    rPad12_AreaPct           : LREAL := 100.0;(* Pad 12 normalized area [%] *)
    iPad12_DefectCode        : INT := 0;   (* Pad 12 defect classification bitmap [cnt] *)
    rPad13_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 13 height [um] *)
    rPad13_VolPct            : LREAL := 100.0;(* Pad 13 normalized volume [%] *)
    rPad13_AreaPct           : LREAL := 100.0;(* Pad 13 normalized area [%] *)
    iPad13_DefectCode        : INT := 0;   (* Pad 13 defect classification bitmap [cnt] *)
    rPad14_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 14 height [um] *)
    rPad14_VolPct            : LREAL := 100.0;(* Pad 14 normalized volume [%] *)
    rPad14_AreaPct           : LREAL := 100.0;(* Pad 14 normalized area [%] *)
    iPad14_DefectCode        : INT := 0;   (* Pad 14 defect classification bitmap [cnt] *)
    rPad15_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 15 height [um] *)
    rPad15_VolPct            : LREAL := 100.0;(* Pad 15 normalized volume [%] *)
    rPad15_AreaPct           : LREAL := 100.0;(* Pad 15 normalized area [%] *)
    iPad15_DefectCode        : INT := 0;   (* Pad 15 defect classification bitmap [cnt] *)
    rPad16_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 16 height [um] *)
    rPad16_VolPct            : LREAL := 100.0;(* Pad 16 normalized volume [%] *)
    rPad16_AreaPct           : LREAL := 100.0;(* Pad 16 normalized area [%] *)
    iPad16_DefectCode        : INT := 0;   (* Pad 16 defect classification bitmap [cnt] *)
    rPad17_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 17 height [um] *)
    rPad17_VolPct            : LREAL := 100.0;(* Pad 17 normalized volume [%] *)
    rPad17_AreaPct           : LREAL := 100.0;(* Pad 17 normalized area [%] *)
    iPad17_DefectCode        : INT := 0;   (* Pad 17 defect classification bitmap [cnt] *)
    rPad18_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 18 height [um] *)
    rPad18_VolPct            : LREAL := 100.0;(* Pad 18 normalized volume [%] *)
    rPad18_AreaPct           : LREAL := 100.0;(* Pad 18 normalized area [%] *)
    iPad18_DefectCode        : INT := 0;   (* Pad 18 defect classification bitmap [cnt] *)
    rPad19_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 19 height [um] *)
    rPad19_VolPct            : LREAL := 100.0;(* Pad 19 normalized volume [%] *)
    rPad19_AreaPct           : LREAL := 100.0;(* Pad 19 normalized area [%] *)
    iPad19_DefectCode        : INT := 0;   (* Pad 19 defect classification bitmap [cnt] *)
    rPad20_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 20 height [um] *)
    rPad20_VolPct            : LREAL := 100.0;(* Pad 20 normalized volume [%] *)
    rPad20_AreaPct           : LREAL := 100.0;(* Pad 20 normalized area [%] *)
    iPad20_DefectCode        : INT := 0;   (* Pad 20 defect classification bitmap [cnt] *)
    rPad21_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 21 height [um] *)
    rPad21_VolPct            : LREAL := 100.0;(* Pad 21 normalized volume [%] *)
    rPad21_AreaPct           : LREAL := 100.0;(* Pad 21 normalized area [%] *)
    iPad21_DefectCode        : INT := 0;   (* Pad 21 defect classification bitmap [cnt] *)
    rPad22_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 22 height [um] *)
    rPad22_VolPct            : LREAL := 100.0;(* Pad 22 normalized volume [%] *)
    rPad22_AreaPct           : LREAL := 100.0;(* Pad 22 normalized area [%] *)
    iPad22_DefectCode        : INT := 0;   (* Pad 22 defect classification bitmap [cnt] *)
    rPad23_CompHgt_um        : LREAL := 0.0; (* Warp-compensated Pad 23 height [um] *)
    rPad23_VolPct            : LREAL := 100.0;(* Pad 23 normalized volume [%] *)
    rPad23_AreaPct           : LREAL := 100.0;(* Pad 23 normalized area [%] *)
    iPad23_DefectCode        : INT := 0;   (* Pad 23 defect classification bitmap [cnt] *)
    rPrinter_EWMA_X_um        : LREAL := 0.0; (* EWMA filtered print registration error X [um] *)
    rPrinter_EWMA_Y_um        : LREAL := 0.0; (* EWMA filtered print registration error Y [um] *)
    rPrinter_EWMA_Theta_mrad  : LREAL := 0.0; (* EWMA filtered rotational theta error [mrad] *)
    rPrinter_EWMA_Vol_pct     : LREAL := 100.0;(* EWMA filtered paste volume [%] *)
    rPrinter_EWMA_Alpha       : LREAL := 0.25;(* EWMA smoothing factor alpha [cnt] *)
    iPrinter_BoardsSinceWipe  : DINT := 0;    (* Boards inspected since last stencil wipe [cnt] *)
    iPrinter_ConsecFailBoards : INT := 0;     (* Consecutive defective boards for line-hold [cnt] *)

    (* === PHASE 3: UNROLLED RECEDING-HORIZON MPC (N = 8 STEPS, PGD SOLVER) === *)
    iMpcHorizSteps            : INT := 8;     (* Receding-horizon prediction window N=8 steps [cnt] *)
    rMpc_StepAlpha            : LREAL := 0.008;(* Projected Gradient Descent step size alpha [cnt] *)
    rMpc_WarmStartDecay       : LREAL := 0.92; (* Warm-start shift decay factor [cnt] *)
    x_pred_0_0, x_pred_0_1, x_pred_0_2, x_pred_0_3, x_pred_0_4, x_pred_0_5, x_pred_0_6, x_pred_0_7 : LREAL := 0.0; (* MPC state k=0 [cnt] *)
    lam_0_0, lam_0_1, lam_0_2, lam_0_3, lam_0_4, lam_0_5, lam_0_6, lam_0_7 : LREAL := 0.0; (* MPC adjoint k=0 [cnt] *)
    x_pred_1_0, x_pred_1_1, x_pred_1_2, x_pred_1_3, x_pred_1_4, x_pred_1_5, x_pred_1_6, x_pred_1_7 : LREAL := 0.0; (* MPC state k=1 [cnt] *)
    lam_1_0, lam_1_1, lam_1_2, lam_1_3, lam_1_4, lam_1_5, lam_1_6, lam_1_7 : LREAL := 0.0; (* MPC adjoint k=1 [cnt] *)
    x_pred_2_0, x_pred_2_1, x_pred_2_2, x_pred_2_3, x_pred_2_4, x_pred_2_5, x_pred_2_6, x_pred_2_7 : LREAL := 0.0; (* MPC state k=2 [cnt] *)
    lam_2_0, lam_2_1, lam_2_2, lam_2_3, lam_2_4, lam_2_5, lam_2_6, lam_2_7 : LREAL := 0.0; (* MPC adjoint k=2 [cnt] *)
    x_pred_3_0, x_pred_3_1, x_pred_3_2, x_pred_3_3, x_pred_3_4, x_pred_3_5, x_pred_3_6, x_pred_3_7 : LREAL := 0.0; (* MPC state k=3 [cnt] *)
    lam_3_0, lam_3_1, lam_3_2, lam_3_3, lam_3_4, lam_3_5, lam_3_6, lam_3_7 : LREAL := 0.0; (* MPC adjoint k=3 [cnt] *)
    x_pred_4_0, x_pred_4_1, x_pred_4_2, x_pred_4_3, x_pred_4_4, x_pred_4_5, x_pred_4_6, x_pred_4_7 : LREAL := 0.0; (* MPC state k=4 [cnt] *)
    lam_4_0, lam_4_1, lam_4_2, lam_4_3, lam_4_4, lam_4_5, lam_4_6, lam_4_7 : LREAL := 0.0; (* MPC adjoint k=4 [cnt] *)
    x_pred_5_0, x_pred_5_1, x_pred_5_2, x_pred_5_3, x_pred_5_4, x_pred_5_5, x_pred_5_6, x_pred_5_7 : LREAL := 0.0; (* MPC state k=5 [cnt] *)
    lam_5_0, lam_5_1, lam_5_2, lam_5_3, lam_5_4, lam_5_5, lam_5_6, lam_5_7 : LREAL := 0.0; (* MPC adjoint k=5 [cnt] *)
    x_pred_6_0, x_pred_6_1, x_pred_6_2, x_pred_6_3, x_pred_6_4, x_pred_6_5, x_pred_6_6, x_pred_6_7 : LREAL := 0.0; (* MPC state k=6 [cnt] *)
    lam_6_0, lam_6_1, lam_6_2, lam_6_3, lam_6_4, lam_6_5, lam_6_6, lam_6_7 : LREAL := 0.0; (* MPC adjoint k=6 [cnt] *)
    x_pred_7_0, x_pred_7_1, x_pred_7_2, x_pred_7_3, x_pred_7_4, x_pred_7_5, x_pred_7_6, x_pred_7_7 : LREAL := 0.0; (* MPC state k=7 [cnt] *)
    lam_7_0, lam_7_1, lam_7_2, lam_7_3, lam_7_4, lam_7_5, lam_7_6, lam_7_7 : LREAL := 0.0; (* MPC adjoint k=7 [cnt] *)
    x_pred_8_0, x_pred_8_1, x_pred_8_2, x_pred_8_3, x_pred_8_4, x_pred_8_5, x_pred_8_6, x_pred_8_7 : LREAL := 0.0; (* MPC state k=8 [cnt] *)
    lam_8_0, lam_8_1, lam_8_2, lam_8_3, lam_8_4, lam_8_5, lam_8_6, lam_8_7 : LREAL := 0.0; (* MPC adjoint k=8 [cnt] *)
    u_pred_0_0, u_pred_0_1, u_pred_0_2, u_pred_0_3, u_pred_0_4, u_pred_0_5, u_pred_0_6, u_pred_0_7 : LREAL := 0.0; (* MPC input k=0 [cnt] *)
    grad_u_0_0, grad_u_0_1, grad_u_0_2, grad_u_0_3, grad_u_0_4, grad_u_0_5, grad_u_0_6, grad_u_0_7 : LREAL := 0.0; (* MPC grad k=0 [cnt] *)
    u_pred_1_0, u_pred_1_1, u_pred_1_2, u_pred_1_3, u_pred_1_4, u_pred_1_5, u_pred_1_6, u_pred_1_7 : LREAL := 0.0; (* MPC input k=1 [cnt] *)
    grad_u_1_0, grad_u_1_1, grad_u_1_2, grad_u_1_3, grad_u_1_4, grad_u_1_5, grad_u_1_6, grad_u_1_7 : LREAL := 0.0; (* MPC grad k=1 [cnt] *)
    u_pred_2_0, u_pred_2_1, u_pred_2_2, u_pred_2_3, u_pred_2_4, u_pred_2_5, u_pred_2_6, u_pred_2_7 : LREAL := 0.0; (* MPC input k=2 [cnt] *)
    grad_u_2_0, grad_u_2_1, grad_u_2_2, grad_u_2_3, grad_u_2_4, grad_u_2_5, grad_u_2_6, grad_u_2_7 : LREAL := 0.0; (* MPC grad k=2 [cnt] *)
    u_pred_3_0, u_pred_3_1, u_pred_3_2, u_pred_3_3, u_pred_3_4, u_pred_3_5, u_pred_3_6, u_pred_3_7 : LREAL := 0.0; (* MPC input k=3 [cnt] *)
    grad_u_3_0, grad_u_3_1, grad_u_3_2, grad_u_3_3, grad_u_3_4, grad_u_3_5, grad_u_3_6, grad_u_3_7 : LREAL := 0.0; (* MPC grad k=3 [cnt] *)
    u_pred_4_0, u_pred_4_1, u_pred_4_2, u_pred_4_3, u_pred_4_4, u_pred_4_5, u_pred_4_6, u_pred_4_7 : LREAL := 0.0; (* MPC input k=4 [cnt] *)
    grad_u_4_0, grad_u_4_1, grad_u_4_2, grad_u_4_3, grad_u_4_4, grad_u_4_5, grad_u_4_6, grad_u_4_7 : LREAL := 0.0; (* MPC grad k=4 [cnt] *)
    u_pred_5_0, u_pred_5_1, u_pred_5_2, u_pred_5_3, u_pred_5_4, u_pred_5_5, u_pred_5_6, u_pred_5_7 : LREAL := 0.0; (* MPC input k=5 [cnt] *)
    grad_u_5_0, grad_u_5_1, grad_u_5_2, grad_u_5_3, grad_u_5_4, grad_u_5_5, grad_u_5_6, grad_u_5_7 : LREAL := 0.0; (* MPC grad k=5 [cnt] *)
    u_pred_6_0, u_pred_6_1, u_pred_6_2, u_pred_6_3, u_pred_6_4, u_pred_6_5, u_pred_6_6, u_pred_6_7 : LREAL := 0.0; (* MPC input k=6 [cnt] *)
    grad_u_6_0, grad_u_6_1, grad_u_6_2, grad_u_6_3, grad_u_6_4, grad_u_6_5, grad_u_6_6, grad_u_6_7 : LREAL := 0.0; (* MPC grad k=6 [cnt] *)
    u_pred_7_0, u_pred_7_1, u_pred_7_2, u_pred_7_3, u_pred_7_4, u_pred_7_5, u_pred_7_6, u_pred_7_7 : LREAL := 0.0; (* MPC input k=7 [cnt] *)
    grad_u_7_0, grad_u_7_1, grad_u_7_2, grad_u_7_3, grad_u_7_4, grad_u_7_5, grad_u_7_6, grad_u_7_7 : LREAL := 0.0; (* MPC grad k=7 [cnt] *)
    u_min_0    : LREAL := -100.0; (* Actuator lower box bound idx=0 [cnt] *)
    u_max_0    : LREAL := 100.0;  (* Actuator upper box bound idx=0 [cnt] *)
    du_max_0   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=0 [cnt] *)
    u_prev_0   : LREAL := 0.0;    (* Previous applied actuator command idx=0 [cnt] *)
    u_min_1    : LREAL := -100.0; (* Actuator lower box bound idx=1 [cnt] *)
    u_max_1    : LREAL := 100.0;  (* Actuator upper box bound idx=1 [cnt] *)
    du_max_1   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=1 [cnt] *)
    u_prev_1   : LREAL := 0.0;    (* Previous applied actuator command idx=1 [cnt] *)
    u_min_2    : LREAL := -100.0; (* Actuator lower box bound idx=2 [cnt] *)
    u_max_2    : LREAL := 100.0;  (* Actuator upper box bound idx=2 [cnt] *)
    du_max_2   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=2 [cnt] *)
    u_prev_2   : LREAL := 0.0;    (* Previous applied actuator command idx=2 [cnt] *)
    u_min_3    : LREAL := -100.0; (* Actuator lower box bound idx=3 [cnt] *)
    u_max_3    : LREAL := 100.0;  (* Actuator upper box bound idx=3 [cnt] *)
    du_max_3   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=3 [cnt] *)
    u_prev_3   : LREAL := 0.0;    (* Previous applied actuator command idx=3 [cnt] *)
    u_min_4    : LREAL := -100.0; (* Actuator lower box bound idx=4 [cnt] *)
    u_max_4    : LREAL := 100.0;  (* Actuator upper box bound idx=4 [cnt] *)
    du_max_4   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=4 [cnt] *)
    u_prev_4   : LREAL := 0.0;    (* Previous applied actuator command idx=4 [cnt] *)
    u_min_5    : LREAL := -100.0; (* Actuator lower box bound idx=5 [cnt] *)
    u_max_5    : LREAL := 100.0;  (* Actuator upper box bound idx=5 [cnt] *)
    du_max_5   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=5 [cnt] *)
    u_prev_5   : LREAL := 0.0;    (* Previous applied actuator command idx=5 [cnt] *)
    u_min_6    : LREAL := -100.0; (* Actuator lower box bound idx=6 [cnt] *)
    u_max_6    : LREAL := 100.0;  (* Actuator upper box bound idx=6 [cnt] *)
    du_max_6   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=6 [cnt] *)
    u_prev_6   : LREAL := 0.0;    (* Previous applied actuator command idx=6 [cnt] *)
    u_min_7    : LREAL := -100.0; (* Actuator lower box bound idx=7 [cnt] *)
    u_max_7    : LREAL := 100.0;  (* Actuator upper box bound idx=7 [cnt] *)
    du_max_7   : LREAL := 25.0;   (* Actuator max slew rate per scan idx=7 [cnt] *)
    u_prev_7   : LREAL := 0.0;    (* Previous applied actuator command idx=7 [cnt] *)

    (* === PHASE 4: 17-STATE PACKML FSM & DUAL-LANE ARBITRATION === *)
    iFsm_State                : INT := 0;     (* Active PackML state (0..16) [cnt] *)
    iFsm_PrevState            : INT := 0;     (* Previous scan PackML state [cnt] *)
    iFsm_SubStep              : INT := 0;     (* Internal EXECUTE dual-lane scan sub-step [cnt] *)
    iLastServedLane           : INT := 2;     (* Ping-pong fair dual-lane arbiter memory [cnt] *)
    iFovCurrentIdx            : INT := 0;     (* Current FOV tile index within active PCB [cnt] *)
    iFovTotalCount            : INT := 16;    (* Total FOV tiles required for active PCB [cnt] *)
    bL1_InspectionDone        : BOOL := FALSE;(* Lane 1 current board scan complete flag [bool] *)
    bL2_InspectionDone        : BOOL := FALSE;(* Lane 2 current board scan complete flag [bool] *)
    tonFsm_Dwell              : TON;          (* PackML state minimum dwell timer [ms] *)
    tonFsm_ClampDwell         : TON;          (* Pneumatic clamp & vacuum stabilization timer [ms] *)
    tonFsm_DlpStrobe          : TON;          (* 4-way DLP 12-pattern camera exposure timer [ms] *)
    tonFsm_Timeout            : TON;          (* Active step watchdog timeout timer [ms] *)

    (* === PHASE 5: ANSI/ISA-18.2 24-CHANNEL ALARM MATRIX === *)
    rAlm01_GantryXErr_PV         : LREAL := 0.0;   (* Gantry X Tracking Error process value [um] *)
    bAlm01_GantryXErr_HH         : BOOL := FALSE;  (* Gantry X Tracking Error High-High active [bool] *)
    bAlm01_GantryXErr_H          : BOOL := FALSE;  (* Gantry X Tracking Error High active [bool] *)
    bAlm01_GantryXErr_L          : BOOL := FALSE;  (* Gantry X Tracking Error Low active [bool] *)
    bAlm01_GantryXErr_LL         : BOOL := FALSE;  (* Gantry X Tracking Error Low-Low active [bool] *)
    bAlm01_GantryXErr_Active     : BOOL := FALSE;  (* Gantry X Tracking Error debounced latched alarm [bool] *)
    bAlm01_GantryXErr_Acked      : BOOL := TRUE;   (* Gantry X Tracking Error operator acknowledged [bool] *)
    iAlm01_GantryXErr_EffPrio    : INT := 2;      (* Gantry X Tracking Error escalated priority [cnt] *)
    tonAlm01_GantryXErr_Deb      : TON;            (* Gantry X Tracking Error debounce timer (40 [ms]) [ms] *)
    tonAlm01_GantryXErr_Esc      : TON;            (* Gantry X Tracking Error unacknowledged escalation timer [ms] *)
    rAlm02_GantryYErr_PV         : LREAL := 0.0;   (* Gantry Y Tracking Error process value [um] *)
    bAlm02_GantryYErr_HH         : BOOL := FALSE;  (* Gantry Y Tracking Error High-High active [bool] *)
    bAlm02_GantryYErr_H          : BOOL := FALSE;  (* Gantry Y Tracking Error High active [bool] *)
    bAlm02_GantryYErr_L          : BOOL := FALSE;  (* Gantry Y Tracking Error Low active [bool] *)
    bAlm02_GantryYErr_LL         : BOOL := FALSE;  (* Gantry Y Tracking Error Low-Low active [bool] *)
    bAlm02_GantryYErr_Active     : BOOL := FALSE;  (* Gantry Y Tracking Error debounced latched alarm [bool] *)
    bAlm02_GantryYErr_Acked      : BOOL := TRUE;   (* Gantry Y Tracking Error operator acknowledged [bool] *)
    iAlm02_GantryYErr_EffPrio    : INT := 2;      (* Gantry Y Tracking Error escalated priority [cnt] *)
    tonAlm02_GantryYErr_Deb      : TON;            (* Gantry Y Tracking Error debounce timer (40 [ms]) [ms] *)
    tonAlm02_GantryYErr_Esc      : TON;            (* Gantry Y Tracking Error unacknowledged escalation timer [ms] *)
    rAlm03_ZStageErr_PV         : LREAL := 0.0;   (* Piezo Z-Stage Tracking Error process value [um] *)
    bAlm03_ZStageErr_HH         : BOOL := FALSE;  (* Piezo Z-Stage Tracking Error High-High active [bool] *)
    bAlm03_ZStageErr_H          : BOOL := FALSE;  (* Piezo Z-Stage Tracking Error High active [bool] *)
    bAlm03_ZStageErr_L          : BOOL := FALSE;  (* Piezo Z-Stage Tracking Error Low active [bool] *)
    bAlm03_ZStageErr_LL         : BOOL := FALSE;  (* Piezo Z-Stage Tracking Error Low-Low active [bool] *)
    bAlm03_ZStageErr_Active     : BOOL := FALSE;  (* Piezo Z-Stage Tracking Error debounced latched alarm [bool] *)
    bAlm03_ZStageErr_Acked      : BOOL := TRUE;   (* Piezo Z-Stage Tracking Error operator acknowledged [bool] *)
    iAlm03_ZStageErr_EffPrio    : INT := 2;      (* Piezo Z-Stage Tracking Error escalated priority [cnt] *)
    tonAlm03_ZStageErr_Deb      : TON;            (* Piezo Z-Stage Tracking Error debounce timer (30 [ms]) [ms] *)
    tonAlm03_ZStageErr_Esc      : TON;            (* Piezo Z-Stage Tracking Error unacknowledged escalation timer [ms] *)
    rAlm04_PcbWarpMax_PV         : LREAL := 0.0;   (* PCB Maximum Bow and Twist Warp process value [um] *)
    bAlm04_PcbWarpMax_HH         : BOOL := FALSE;  (* PCB Maximum Bow and Twist Warp High-High active [bool] *)
    bAlm04_PcbWarpMax_H          : BOOL := FALSE;  (* PCB Maximum Bow and Twist Warp High active [bool] *)
    bAlm04_PcbWarpMax_L          : BOOL := FALSE;  (* PCB Maximum Bow and Twist Warp Low active [bool] *)
    bAlm04_PcbWarpMax_LL         : BOOL := FALSE;  (* PCB Maximum Bow and Twist Warp Low-Low active [bool] *)
    bAlm04_PcbWarpMax_Active     : BOOL := FALSE;  (* PCB Maximum Bow and Twist Warp debounced latched alarm [bool] *)
    bAlm04_PcbWarpMax_Acked      : BOOL := TRUE;   (* PCB Maximum Bow and Twist Warp operator acknowledged [bool] *)
    iAlm04_PcbWarpMax_EffPrio    : INT := 2;      (* PCB Maximum Bow and Twist Warp escalated priority [cnt] *)
    tonAlm04_PcbWarpMax_Deb      : TON;            (* PCB Maximum Bow and Twist Warp debounce timer (100 [ms]) [ms] *)
    tonAlm04_PcbWarpMax_Esc      : TON;            (* PCB Maximum Bow and Twist Warp unacknowledged escalation timer [ms] *)
    rAlm05_DlpFlux_PV         : LREAL := 0.0;   (* DLP Optical Projection Flux process value [mW/cm2] *)
    bAlm05_DlpFlux_HH         : BOOL := FALSE;  (* DLP Optical Projection Flux High-High active [bool] *)
    bAlm05_DlpFlux_H          : BOOL := FALSE;  (* DLP Optical Projection Flux High active [bool] *)
    bAlm05_DlpFlux_L          : BOOL := FALSE;  (* DLP Optical Projection Flux Low active [bool] *)
    bAlm05_DlpFlux_LL         : BOOL := FALSE;  (* DLP Optical Projection Flux Low-Low active [bool] *)
    bAlm05_DlpFlux_Active     : BOOL := FALSE;  (* DLP Optical Projection Flux debounced latched alarm [bool] *)
    bAlm05_DlpFlux_Acked      : BOOL := TRUE;   (* DLP Optical Projection Flux operator acknowledged [bool] *)
    iAlm05_DlpFlux_EffPrio    : INT := 2;      (* DLP Optical Projection Flux escalated priority [cnt] *)
    tonAlm05_DlpFlux_Deb      : TON;            (* DLP Optical Projection Flux debounce timer (150 [ms]) [ms] *)
    tonAlm05_DlpFlux_Esc      : TON;            (* DLP Optical Projection Flux unacknowledged escalation timer [ms] *)
    rAlm06_DlpLedTempN_PV         : LREAL := 0.0;   (* DLP North Projector LED Temp process value [deg C] *)
    bAlm06_DlpLedTempN_HH         : BOOL := FALSE;  (* DLP North Projector LED Temp High-High active [bool] *)
    bAlm06_DlpLedTempN_H          : BOOL := FALSE;  (* DLP North Projector LED Temp High active [bool] *)
    bAlm06_DlpLedTempN_L          : BOOL := FALSE;  (* DLP North Projector LED Temp Low active [bool] *)
    bAlm06_DlpLedTempN_LL         : BOOL := FALSE;  (* DLP North Projector LED Temp Low-Low active [bool] *)
    bAlm06_DlpLedTempN_Active     : BOOL := FALSE;  (* DLP North Projector LED Temp debounced latched alarm [bool] *)
    bAlm06_DlpLedTempN_Acked      : BOOL := TRUE;   (* DLP North Projector LED Temp operator acknowledged [bool] *)
    iAlm06_DlpLedTempN_EffPrio    : INT := 2;      (* DLP North Projector LED Temp escalated priority [cnt] *)
    tonAlm06_DlpLedTempN_Deb      : TON;            (* DLP North Projector LED Temp debounce timer (500 [ms]) [ms] *)
    tonAlm06_DlpLedTempN_Esc      : TON;            (* DLP North Projector LED Temp unacknowledged escalation timer [ms] *)
    rAlm07_DlpLedTempE_PV         : LREAL := 0.0;   (* DLP East Projector LED Temp process value [deg C] *)
    bAlm07_DlpLedTempE_HH         : BOOL := FALSE;  (* DLP East Projector LED Temp High-High active [bool] *)
    bAlm07_DlpLedTempE_H          : BOOL := FALSE;  (* DLP East Projector LED Temp High active [bool] *)
    bAlm07_DlpLedTempE_L          : BOOL := FALSE;  (* DLP East Projector LED Temp Low active [bool] *)
    bAlm07_DlpLedTempE_LL         : BOOL := FALSE;  (* DLP East Projector LED Temp Low-Low active [bool] *)
    bAlm07_DlpLedTempE_Active     : BOOL := FALSE;  (* DLP East Projector LED Temp debounced latched alarm [bool] *)
    bAlm07_DlpLedTempE_Acked      : BOOL := TRUE;   (* DLP East Projector LED Temp operator acknowledged [bool] *)
    iAlm07_DlpLedTempE_EffPrio    : INT := 2;      (* DLP East Projector LED Temp escalated priority [cnt] *)
    tonAlm07_DlpLedTempE_Deb      : TON;            (* DLP East Projector LED Temp debounce timer (500 [ms]) [ms] *)
    tonAlm07_DlpLedTempE_Esc      : TON;            (* DLP East Projector LED Temp unacknowledged escalation timer [ms] *)
    rAlm08_DlpLedTempS_PV         : LREAL := 0.0;   (* DLP South Projector LED Temp process value [deg C] *)
    bAlm08_DlpLedTempS_HH         : BOOL := FALSE;  (* DLP South Projector LED Temp High-High active [bool] *)
    bAlm08_DlpLedTempS_H          : BOOL := FALSE;  (* DLP South Projector LED Temp High active [bool] *)
    bAlm08_DlpLedTempS_L          : BOOL := FALSE;  (* DLP South Projector LED Temp Low active [bool] *)
    bAlm08_DlpLedTempS_LL         : BOOL := FALSE;  (* DLP South Projector LED Temp Low-Low active [bool] *)
    bAlm08_DlpLedTempS_Active     : BOOL := FALSE;  (* DLP South Projector LED Temp debounced latched alarm [bool] *)
    bAlm08_DlpLedTempS_Acked      : BOOL := TRUE;   (* DLP South Projector LED Temp operator acknowledged [bool] *)
    iAlm08_DlpLedTempS_EffPrio    : INT := 2;      (* DLP South Projector LED Temp escalated priority [cnt] *)
    tonAlm08_DlpLedTempS_Deb      : TON;            (* DLP South Projector LED Temp debounce timer (500 [ms]) [ms] *)
    tonAlm08_DlpLedTempS_Esc      : TON;            (* DLP South Projector LED Temp unacknowledged escalation timer [ms] *)
    rAlm09_DlpLedTempW_PV         : LREAL := 0.0;   (* DLP West Projector LED Temp process value [deg C] *)
    bAlm09_DlpLedTempW_HH         : BOOL := FALSE;  (* DLP West Projector LED Temp High-High active [bool] *)
    bAlm09_DlpLedTempW_H          : BOOL := FALSE;  (* DLP West Projector LED Temp High active [bool] *)
    bAlm09_DlpLedTempW_L          : BOOL := FALSE;  (* DLP West Projector LED Temp Low active [bool] *)
    bAlm09_DlpLedTempW_LL         : BOOL := FALSE;  (* DLP West Projector LED Temp Low-Low active [bool] *)
    bAlm09_DlpLedTempW_Active     : BOOL := FALSE;  (* DLP West Projector LED Temp debounced latched alarm [bool] *)
    bAlm09_DlpLedTempW_Acked      : BOOL := TRUE;   (* DLP West Projector LED Temp operator acknowledged [bool] *)
    iAlm09_DlpLedTempW_EffPrio    : INT := 2;      (* DLP West Projector LED Temp escalated priority [cnt] *)
    tonAlm09_DlpLedTempW_Deb      : TON;            (* DLP West Projector LED Temp debounce timer (500 [ms]) [ms] *)
    tonAlm09_DlpLedTempW_Esc      : TON;            (* DLP West Projector LED Temp unacknowledged escalation timer [ms] *)
    rAlm10_CamTemp_PV         : LREAL := 0.0;   (* 25MP CoaXPress CMOS Sensor Temp process value [deg C] *)
    bAlm10_CamTemp_HH         : BOOL := FALSE;  (* 25MP CoaXPress CMOS Sensor Temp High-High active [bool] *)
    bAlm10_CamTemp_H          : BOOL := FALSE;  (* 25MP CoaXPress CMOS Sensor Temp High active [bool] *)
    bAlm10_CamTemp_L          : BOOL := FALSE;  (* 25MP CoaXPress CMOS Sensor Temp Low active [bool] *)
    bAlm10_CamTemp_LL         : BOOL := FALSE;  (* 25MP CoaXPress CMOS Sensor Temp Low-Low active [bool] *)
    bAlm10_CamTemp_Active     : BOOL := FALSE;  (* 25MP CoaXPress CMOS Sensor Temp debounced latched alarm [bool] *)
    bAlm10_CamTemp_Acked      : BOOL := TRUE;   (* 25MP CoaXPress CMOS Sensor Temp operator acknowledged [bool] *)
    iAlm10_CamTemp_EffPrio    : INT := 2;      (* 25MP CoaXPress CMOS Sensor Temp escalated priority [cnt] *)
    tonAlm10_CamTemp_Deb      : TON;            (* 25MP CoaXPress CMOS Sensor Temp debounce timer (500 [ms]) [ms] *)
    tonAlm10_CamTemp_Esc      : TON;            (* 25MP CoaXPress CMOS Sensor Temp unacknowledged escalation timer [ms] *)
    rAlm11_CamFps_PV         : LREAL := 0.0;   (* CoaXPress Camera Frame Rate process value [fps] *)
    bAlm11_CamFps_HH         : BOOL := FALSE;  (* CoaXPress Camera Frame Rate High-High active [bool] *)
    bAlm11_CamFps_H          : BOOL := FALSE;  (* CoaXPress Camera Frame Rate High active [bool] *)
    bAlm11_CamFps_L          : BOOL := FALSE;  (* CoaXPress Camera Frame Rate Low active [bool] *)
    bAlm11_CamFps_LL         : BOOL := FALSE;  (* CoaXPress Camera Frame Rate Low-Low active [bool] *)
    bAlm11_CamFps_Active     : BOOL := FALSE;  (* CoaXPress Camera Frame Rate debounced latched alarm [bool] *)
    bAlm11_CamFps_Acked      : BOOL := TRUE;   (* CoaXPress Camera Frame Rate operator acknowledged [bool] *)
    iAlm11_CamFps_EffPrio    : INT := 3;      (* CoaXPress Camera Frame Rate escalated priority [cnt] *)
    tonAlm11_CamFps_Deb      : TON;            (* CoaXPress Camera Frame Rate debounce timer (100 [ms]) [ms] *)
    tonAlm11_CamFps_Esc      : TON;            (* CoaXPress Camera Frame Rate unacknowledged escalation timer [ms] *)
    rAlm12_FringeContrast_PV         : LREAL := 0.0;   (* Moire Fringe Modulation Contrast process value [%] *)
    bAlm12_FringeContrast_HH         : BOOL := FALSE;  (* Moire Fringe Modulation Contrast High-High active [bool] *)
    bAlm12_FringeContrast_H          : BOOL := FALSE;  (* Moire Fringe Modulation Contrast High active [bool] *)
    bAlm12_FringeContrast_L          : BOOL := FALSE;  (* Moire Fringe Modulation Contrast Low active [bool] *)
    bAlm12_FringeContrast_LL         : BOOL := FALSE;  (* Moire Fringe Modulation Contrast Low-Low active [bool] *)
    bAlm12_FringeContrast_Active     : BOOL := FALSE;  (* Moire Fringe Modulation Contrast debounced latched alarm [bool] *)
    bAlm12_FringeContrast_Acked      : BOOL := TRUE;   (* Moire Fringe Modulation Contrast operator acknowledged [bool] *)
    iAlm12_FringeContrast_EffPrio    : INT := 2;      (* Moire Fringe Modulation Contrast escalated priority [cnt] *)
    tonAlm12_FringeContrast_Deb      : TON;            (* Moire Fringe Modulation Contrast debounce timer (80 [ms]) [ms] *)
    tonAlm12_FringeContrast_Esc      : TON;            (* Moire Fringe Modulation Contrast unacknowledged escalation timer [ms] *)
    rAlm13_VacPress_PV         : LREAL := 0.0;   (* PCB Vacuum Hold-Down Pressure process value [bar] *)
    bAlm13_VacPress_HH         : BOOL := FALSE;  (* PCB Vacuum Hold-Down Pressure High-High active [bool] *)
    bAlm13_VacPress_H          : BOOL := FALSE;  (* PCB Vacuum Hold-Down Pressure High active [bool] *)
    bAlm13_VacPress_L          : BOOL := FALSE;  (* PCB Vacuum Hold-Down Pressure Low active [bool] *)
    bAlm13_VacPress_LL         : BOOL := FALSE;  (* PCB Vacuum Hold-Down Pressure Low-Low active [bool] *)
    bAlm13_VacPress_Active     : BOOL := FALSE;  (* PCB Vacuum Hold-Down Pressure debounced latched alarm [bool] *)
    bAlm13_VacPress_Acked      : BOOL := TRUE;   (* PCB Vacuum Hold-Down Pressure operator acknowledged [bool] *)
    iAlm13_VacPress_EffPrio    : INT := 1;      (* PCB Vacuum Hold-Down Pressure escalated priority [cnt] *)
    tonAlm13_VacPress_Deb      : TON;            (* PCB Vacuum Hold-Down Pressure debounce timer (120 [ms]) [ms] *)
    tonAlm13_VacPress_Esc      : TON;            (* PCB Vacuum Hold-Down Pressure unacknowledged escalation timer [ms] *)
    rAlm14_L1ClampPress_PV         : LREAL := 0.0;   (* Lane 1 Pneumatic Side Clamp Pressure process value [bar] *)
    bAlm14_L1ClampPress_HH         : BOOL := FALSE;  (* Lane 1 Pneumatic Side Clamp Pressure High-High active [bool] *)
    bAlm14_L1ClampPress_H          : BOOL := FALSE;  (* Lane 1 Pneumatic Side Clamp Pressure High active [bool] *)
    bAlm14_L1ClampPress_L          : BOOL := FALSE;  (* Lane 1 Pneumatic Side Clamp Pressure Low active [bool] *)
    bAlm14_L1ClampPress_LL         : BOOL := FALSE;  (* Lane 1 Pneumatic Side Clamp Pressure Low-Low active [bool] *)
    bAlm14_L1ClampPress_Active     : BOOL := FALSE;  (* Lane 1 Pneumatic Side Clamp Pressure debounced latched alarm [bool] *)
    bAlm14_L1ClampPress_Acked      : BOOL := TRUE;   (* Lane 1 Pneumatic Side Clamp Pressure operator acknowledged [bool] *)
    iAlm14_L1ClampPress_EffPrio    : INT := 2;      (* Lane 1 Pneumatic Side Clamp Pressure escalated priority [cnt] *)
    tonAlm14_L1ClampPress_Deb      : TON;            (* Lane 1 Pneumatic Side Clamp Pressure debounce timer (150 [ms]) [ms] *)
    tonAlm14_L1ClampPress_Esc      : TON;            (* Lane 1 Pneumatic Side Clamp Pressure unacknowledged escalation timer [ms] *)
    rAlm15_L2ClampPress_PV         : LREAL := 0.0;   (* Lane 2 Pneumatic Side Clamp Pressure process value [bar] *)
    bAlm15_L2ClampPress_HH         : BOOL := FALSE;  (* Lane 2 Pneumatic Side Clamp Pressure High-High active [bool] *)
    bAlm15_L2ClampPress_H          : BOOL := FALSE;  (* Lane 2 Pneumatic Side Clamp Pressure High active [bool] *)
    bAlm15_L2ClampPress_L          : BOOL := FALSE;  (* Lane 2 Pneumatic Side Clamp Pressure Low active [bool] *)
    bAlm15_L2ClampPress_LL         : BOOL := FALSE;  (* Lane 2 Pneumatic Side Clamp Pressure Low-Low active [bool] *)
    bAlm15_L2ClampPress_Active     : BOOL := FALSE;  (* Lane 2 Pneumatic Side Clamp Pressure debounced latched alarm [bool] *)
    bAlm15_L2ClampPress_Acked      : BOOL := TRUE;   (* Lane 2 Pneumatic Side Clamp Pressure operator acknowledged [bool] *)
    iAlm15_L2ClampPress_EffPrio    : INT := 2;      (* Lane 2 Pneumatic Side Clamp Pressure escalated priority [cnt] *)
    tonAlm15_L2ClampPress_Deb      : TON;            (* Lane 2 Pneumatic Side Clamp Pressure debounce timer (150 [ms]) [ms] *)
    tonAlm15_L2ClampPress_Esc      : TON;            (* Lane 2 Pneumatic Side Clamp Pressure unacknowledged escalation timer [ms] *)
    rAlm16_ChamberTemp_PV         : LREAL := 0.0;   (* Inspection Chamber Thermal Stability process value [deg C] *)
    bAlm16_ChamberTemp_HH         : BOOL := FALSE;  (* Inspection Chamber Thermal Stability High-High active [bool] *)
    bAlm16_ChamberTemp_H          : BOOL := FALSE;  (* Inspection Chamber Thermal Stability High active [bool] *)
    bAlm16_ChamberTemp_L          : BOOL := FALSE;  (* Inspection Chamber Thermal Stability Low active [bool] *)
    bAlm16_ChamberTemp_LL         : BOOL := FALSE;  (* Inspection Chamber Thermal Stability Low-Low active [bool] *)
    bAlm16_ChamberTemp_Active     : BOOL := FALSE;  (* Inspection Chamber Thermal Stability debounced latched alarm [bool] *)
    bAlm16_ChamberTemp_Acked      : BOOL := TRUE;   (* Inspection Chamber Thermal Stability operator acknowledged [bool] *)
    iAlm16_ChamberTemp_EffPrio    : INT := 3;      (* Inspection Chamber Thermal Stability escalated priority [cnt] *)
    tonAlm16_ChamberTemp_Deb      : TON;            (* Inspection Chamber Thermal Stability debounce timer (1000 [ms]) [ms] *)
    tonAlm16_ChamberTemp_Esc      : TON;            (* Inspection Chamber Thermal Stability unacknowledged escalation timer [ms] *)
    rAlm17_OptThermDrift_PV         : LREAL := 0.0;   (* Optical Bridge Thermal Z-Drift process value [um] *)
    bAlm17_OptThermDrift_HH         : BOOL := FALSE;  (* Optical Bridge Thermal Z-Drift High-High active [bool] *)
    bAlm17_OptThermDrift_H          : BOOL := FALSE;  (* Optical Bridge Thermal Z-Drift High active [bool] *)
    bAlm17_OptThermDrift_L          : BOOL := FALSE;  (* Optical Bridge Thermal Z-Drift Low active [bool] *)
    bAlm17_OptThermDrift_LL         : BOOL := FALSE;  (* Optical Bridge Thermal Z-Drift Low-Low active [bool] *)
    bAlm17_OptThermDrift_Active     : BOOL := FALSE;  (* Optical Bridge Thermal Z-Drift debounced latched alarm [bool] *)
    bAlm17_OptThermDrift_Acked      : BOOL := TRUE;   (* Optical Bridge Thermal Z-Drift operator acknowledged [bool] *)
    iAlm17_OptThermDrift_EffPrio    : INT := 3;      (* Optical Bridge Thermal Z-Drift escalated priority [cnt] *)
    tonAlm17_OptThermDrift_Deb      : TON;            (* Optical Bridge Thermal Z-Drift debounce timer (500 [ms]) [ms] *)
    tonAlm17_OptThermDrift_Esc      : TON;            (* Optical Bridge Thermal Z-Drift unacknowledged escalation timer [ms] *)
    rAlm18_PasteVolMean_PV         : LREAL := 0.0;   (* Mean Solder Paste Volume process value [%] *)
    bAlm18_PasteVolMean_HH         : BOOL := FALSE;  (* Mean Solder Paste Volume High-High active [bool] *)
    bAlm18_PasteVolMean_H          : BOOL := FALSE;  (* Mean Solder Paste Volume High active [bool] *)
    bAlm18_PasteVolMean_L          : BOOL := FALSE;  (* Mean Solder Paste Volume Low active [bool] *)
    bAlm18_PasteVolMean_LL         : BOOL := FALSE;  (* Mean Solder Paste Volume Low-Low active [bool] *)
    bAlm18_PasteVolMean_Active     : BOOL := FALSE;  (* Mean Solder Paste Volume debounced latched alarm [bool] *)
    bAlm18_PasteVolMean_Acked      : BOOL := TRUE;   (* Mean Solder Paste Volume operator acknowledged [bool] *)
    iAlm18_PasteVolMean_EffPrio    : INT := 2;      (* Mean Solder Paste Volume escalated priority [cnt] *)
    tonAlm18_PasteVolMean_Deb      : TON;            (* Mean Solder Paste Volume debounce timer (50 [ms]) [ms] *)
    tonAlm18_PasteVolMean_Esc      : TON;            (* Mean Solder Paste Volume unacknowledged escalation timer [ms] *)
    rAlm19_PasteHgtMean_PV         : LREAL := 0.0;   (* Mean Solder Paste Height process value [um] *)
    bAlm19_PasteHgtMean_HH         : BOOL := FALSE;  (* Mean Solder Paste Height High-High active [bool] *)
    bAlm19_PasteHgtMean_H          : BOOL := FALSE;  (* Mean Solder Paste Height High active [bool] *)
    bAlm19_PasteHgtMean_L          : BOOL := FALSE;  (* Mean Solder Paste Height Low active [bool] *)
    bAlm19_PasteHgtMean_LL         : BOOL := FALSE;  (* Mean Solder Paste Height Low-Low active [bool] *)
    bAlm19_PasteHgtMean_Active     : BOOL := FALSE;  (* Mean Solder Paste Height debounced latched alarm [bool] *)
    bAlm19_PasteHgtMean_Acked      : BOOL := TRUE;   (* Mean Solder Paste Height operator acknowledged [bool] *)
    iAlm19_PasteHgtMean_EffPrio    : INT := 2;      (* Mean Solder Paste Height escalated priority [cnt] *)
    tonAlm19_PasteHgtMean_Deb      : TON;            (* Mean Solder Paste Height debounce timer (50 [ms]) [ms] *)
    tonAlm19_PasteHgtMean_Esc      : TON;            (* Mean Solder Paste Height unacknowledged escalation timer [ms] *)
    rAlm20_PasteOffX_PV         : LREAL := 0.0;   (* Solder Paste Mean X Registration process value [um] *)
    bAlm20_PasteOffX_HH         : BOOL := FALSE;  (* Solder Paste Mean X Registration High-High active [bool] *)
    bAlm20_PasteOffX_H          : BOOL := FALSE;  (* Solder Paste Mean X Registration High active [bool] *)
    bAlm20_PasteOffX_L          : BOOL := FALSE;  (* Solder Paste Mean X Registration Low active [bool] *)
    bAlm20_PasteOffX_LL         : BOOL := FALSE;  (* Solder Paste Mean X Registration Low-Low active [bool] *)
    bAlm20_PasteOffX_Active     : BOOL := FALSE;  (* Solder Paste Mean X Registration debounced latched alarm [bool] *)
    bAlm20_PasteOffX_Acked      : BOOL := TRUE;   (* Solder Paste Mean X Registration operator acknowledged [bool] *)
    iAlm20_PasteOffX_EffPrio    : INT := 2;      (* Solder Paste Mean X Registration escalated priority [cnt] *)
    tonAlm20_PasteOffX_Deb      : TON;            (* Solder Paste Mean X Registration debounce timer (50 [ms]) [ms] *)
    tonAlm20_PasteOffX_Esc      : TON;            (* Solder Paste Mean X Registration unacknowledged escalation timer [ms] *)
    rAlm21_PasteOffY_PV         : LREAL := 0.0;   (* Solder Paste Mean Y Registration process value [um] *)
    bAlm21_PasteOffY_HH         : BOOL := FALSE;  (* Solder Paste Mean Y Registration High-High active [bool] *)
    bAlm21_PasteOffY_H          : BOOL := FALSE;  (* Solder Paste Mean Y Registration High active [bool] *)
    bAlm21_PasteOffY_L          : BOOL := FALSE;  (* Solder Paste Mean Y Registration Low active [bool] *)
    bAlm21_PasteOffY_LL         : BOOL := FALSE;  (* Solder Paste Mean Y Registration Low-Low active [bool] *)
    bAlm21_PasteOffY_Active     : BOOL := FALSE;  (* Solder Paste Mean Y Registration debounced latched alarm [bool] *)
    bAlm21_PasteOffY_Acked      : BOOL := TRUE;   (* Solder Paste Mean Y Registration operator acknowledged [bool] *)
    iAlm21_PasteOffY_EffPrio    : INT := 2;      (* Solder Paste Mean Y Registration escalated priority [cnt] *)
    tonAlm21_PasteOffY_Deb      : TON;            (* Solder Paste Mean Y Registration debounce timer (50 [ms]) [ms] *)
    tonAlm21_PasteOffY_Esc      : TON;            (* Solder Paste Mean Y Registration unacknowledged escalation timer [ms] *)
    rAlm22_SpcCpkVol_PV         : LREAL := 0.0;   (* Rolling 50-Panel Volume Cpk process value [cnt] *)
    bAlm22_SpcCpkVol_HH         : BOOL := FALSE;  (* Rolling 50-Panel Volume Cpk High-High active [bool] *)
    bAlm22_SpcCpkVol_H          : BOOL := FALSE;  (* Rolling 50-Panel Volume Cpk High active [bool] *)
    bAlm22_SpcCpkVol_L          : BOOL := FALSE;  (* Rolling 50-Panel Volume Cpk Low active [bool] *)
    bAlm22_SpcCpkVol_LL         : BOOL := FALSE;  (* Rolling 50-Panel Volume Cpk Low-Low active [bool] *)
    bAlm22_SpcCpkVol_Active     : BOOL := FALSE;  (* Rolling 50-Panel Volume Cpk debounced latched alarm [bool] *)
    bAlm22_SpcCpkVol_Acked      : BOOL := TRUE;   (* Rolling 50-Panel Volume Cpk operator acknowledged [bool] *)
    iAlm22_SpcCpkVol_EffPrio    : INT := 2;      (* Rolling 50-Panel Volume Cpk escalated priority [cnt] *)
    tonAlm22_SpcCpkVol_Deb      : TON;            (* Rolling 50-Panel Volume Cpk debounce timer (100 [ms]) [ms] *)
    tonAlm22_SpcCpkVol_Esc      : TON;            (* Rolling 50-Panel Volume Cpk unacknowledged escalation timer [ms] *)
    rAlm23_PrinterCorrX_PV         : LREAL := 0.0;   (* Printer Closed-Loop X Correction process value [um] *)
    bAlm23_PrinterCorrX_HH         : BOOL := FALSE;  (* Printer Closed-Loop X Correction High-High active [bool] *)
    bAlm23_PrinterCorrX_H          : BOOL := FALSE;  (* Printer Closed-Loop X Correction High active [bool] *)
    bAlm23_PrinterCorrX_L          : BOOL := FALSE;  (* Printer Closed-Loop X Correction Low active [bool] *)
    bAlm23_PrinterCorrX_LL         : BOOL := FALSE;  (* Printer Closed-Loop X Correction Low-Low active [bool] *)
    bAlm23_PrinterCorrX_Active     : BOOL := FALSE;  (* Printer Closed-Loop X Correction debounced latched alarm [bool] *)
    bAlm23_PrinterCorrX_Acked      : BOOL := TRUE;   (* Printer Closed-Loop X Correction operator acknowledged [bool] *)
    iAlm23_PrinterCorrX_EffPrio    : INT := 3;      (* Printer Closed-Loop X Correction escalated priority [cnt] *)
    tonAlm23_PrinterCorrX_Deb      : TON;            (* Printer Closed-Loop X Correction debounce timer (200 [ms]) [ms] *)
    tonAlm23_PrinterCorrX_Esc      : TON;            (* Printer Closed-Loop X Correction unacknowledged escalation timer [ms] *)
    rAlm24_CxpBandwidth_PV         : LREAL := 0.0;   (* CoaXPress CXP-12 Link Throughput process value [Gbps] *)
    bAlm24_CxpBandwidth_HH         : BOOL := FALSE;  (* CoaXPress CXP-12 Link Throughput High-High active [bool] *)
    bAlm24_CxpBandwidth_H          : BOOL := FALSE;  (* CoaXPress CXP-12 Link Throughput High active [bool] *)
    bAlm24_CxpBandwidth_L          : BOOL := FALSE;  (* CoaXPress CXP-12 Link Throughput Low active [bool] *)
    bAlm24_CxpBandwidth_LL         : BOOL := FALSE;  (* CoaXPress CXP-12 Link Throughput Low-Low active [bool] *)
    bAlm24_CxpBandwidth_Active     : BOOL := FALSE;  (* CoaXPress CXP-12 Link Throughput debounced latched alarm [bool] *)
    bAlm24_CxpBandwidth_Acked      : BOOL := TRUE;   (* CoaXPress CXP-12 Link Throughput operator acknowledged [bool] *)
    iAlm24_CxpBandwidth_EffPrio    : INT := 3;      (* CoaXPress CXP-12 Link Throughput escalated priority [cnt] *)
    tonAlm24_CxpBandwidth_Deb      : TON;            (* CoaXPress CXP-12 Link Throughput debounce timer (100 [ms]) [ms] *)
    tonAlm24_CxpBandwidth_Esc      : TON;            (* CoaXPress CXP-12 Link Throughput unacknowledged escalation timer [ms] *)

    (* === PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY DIAGNOSTICS === *)
    bSif_EStop_Ok         : BOOL := FALSE; (* EStop dual-channel validated state [bool] *)
    bSif_EStop_DiscFault  : BOOL := FALSE; (* EStop ChA/ChB discrepancy fault [bool] *)
    tonSif_EStop_Disc     : TON;           (* EStop 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_FrontGate_Ok         : BOOL := FALSE; (* FrontGate dual-channel validated state [bool] *)
    bSif_FrontGate_DiscFault  : BOOL := FALSE; (* FrontGate ChA/ChB discrepancy fault [bool] *)
    tonSif_FrontGate_Disc     : TON;           (* FrontGate 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_RearGate_Ok         : BOOL := FALSE; (* RearGate dual-channel validated state [bool] *)
    bSif_RearGate_DiscFault  : BOOL := FALSE; (* RearGate ChA/ChB discrepancy fault [bool] *)
    tonSif_RearGate_Disc     : TON;           (* RearGate 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_LaserCover_Ok         : BOOL := FALSE; (* LaserCover dual-channel validated state [bool] *)
    bSif_LaserCover_DiscFault  : BOOL := FALSE; (* LaserCover ChA/ChB discrepancy fault [bool] *)
    tonSif_LaserCover_Disc     : TON;           (* LaserCover 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_L1Curtain_Ok         : BOOL := FALSE; (* L1Curtain dual-channel validated state [bool] *)
    bSif_L1Curtain_DiscFault  : BOOL := FALSE; (* L1Curtain ChA/ChB discrepancy fault [bool] *)
    tonSif_L1Curtain_Disc     : TON;           (* L1Curtain 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_L2Curtain_Ok         : BOOL := FALSE; (* L2Curtain dual-channel validated state [bool] *)
    bSif_L2Curtain_DiscFault  : BOOL := FALSE; (* L2Curtain ChA/ChB discrepancy fault [bool] *)
    tonSif_L2Curtain_Disc     : TON;           (* L2Curtain 500 [ms] dual-channel discrepancy timer [ms] *)
    bSif_EDM_Fault            : BOOL := FALSE; (* STO contactor EDM weld/failure fault [bool] *)
    tonSif_EDM_Check          : TON;           (* STO contactor EDM response timer [ms] *)
    bSif_ResetPrev            : BOOL := FALSE; (* Safety reset PB rising-edge memory [bool] *)
    bSif_ResetEdge            : BOOL := FALSE; (* Safety reset PB rising-edge pulse [bool] *)
    bSif_AllHealthy           : BOOL := FALSE; (* Aggregate Cat 4 PL e safety loop healthy [bool] *)

    (* === PHASE 7: ROLLING 50-PANEL SPC BUFFERS & TELEMETRY === *)
    arSPC_VolBuf_50           : ARRAY[0..49] OF LREAL; (* Rolling 50-panel paste volume buffer [%] *)
    arSPC_HgtBuf_50           : ARRAY[0..49] OF LREAL; (* Rolling 50-panel paste height buffer [um] *)
    arSPC_OffXBuf_50          : ARRAY[0..49] OF LREAL; (* Rolling 50-panel X offset buffer [um] *)
    arSPC_OffYBuf_50          : ARRAY[0..49] OF LREAL; (* Rolling 50-panel Y offset buffer [um] *)
    iSPC_WriteIdx             : INT := 0;      (* Circular 50-panel buffer write pointer [cnt] *)
    iSPC_SampleCount          : INT := 0;      (* Populated sample count (1..50) [cnt] *)
    bSPC_TriggerPrev          : BOOL := FALSE; (* Board-complete rising edge memory [bool] *)
    rSPC_MeanHgt_50_um        : LREAL := 120.0;(* Rolling 50-panel height mean [um] *)
    rSPC_StdHgt_50_um         : LREAL := 3.5;  (* Rolling 50-panel height std dev [um] *)
    iSPC_Beyond3Sigma         : INT := 0;      (* Western Electric Rule 1 violation count [cnt] *)
    iSPC_ZoneA2of3            : INT := 0;      (* Western Electric Rule 2 (2 of 3 beyond 2s) [cnt] *)
    iSPC_RunSameSide8         : INT := 0;      (* Western Electric Rule 4 (8 consecutive same side) [cnt] *)
    dwTmpWord                 : DWORD := 16#0; (* 32-bit bit-packing accumulator [cnt] *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 0: DETERMINISTIC SCAN TIMING & ONE-SHOT 8x8 STATE-SPACE / MPC MATRIX INITIALIZATION                              *)
(* ==================================================================================================================== *)
iScanCounter := iScanCounter + 1;
IF rScanCycleTime_ms >= 0.5 AND rScanCycleTime_ms <= 50.0 THEN
    rDt_s := rScanCycleTime_ms * 0.001;
ELSE
    rDt_s := 0.002; (* Default 2.0 [ms] deterministic optical servo cycle *)
END_IF;

IF NOT bInitMatrices THEN
    (* --- 8x8 Discrete State Transition Matrix A_Mat (Ts = 2 [ms], coupled XY gantry, piezo Z, thermal, DLP flux) --- *)
    (* A_Mat Row 0: Gantry X pos err [um] *)
    A_Mat[0,0] := 0.985000; A_Mat[0,1] := 0.001980; A_Mat[0,2] := 0.000120; A_Mat[0,3] := 0.000010; A_Mat[0,4] := 0.000000; A_Mat[0,5] := 0.000000; A_Mat[0,6] := 0.000450; A_Mat[0,7] := 0.000000;
    (* A_Mat Row 1: Gantry X vel [mm/s] *)
    A_Mat[1,0] := -0.420000; A_Mat[1,1] := 0.962000; A_Mat[1,2] := 0.000800; A_Mat[1,3] := 0.000250; A_Mat[1,4] := 0.000000; A_Mat[1,5] := 0.000000; A_Mat[1,6] := 0.000000; A_Mat[1,7] := 0.000000;
    (* A_Mat Row 2: Gantry Y pos err [um] *)
    A_Mat[2,0] := 0.000150; A_Mat[2,1] := 0.000012; A_Mat[2,2] := 0.984500; A_Mat[2,3] := 0.001985; A_Mat[2,4] := 0.000000; A_Mat[2,5] := 0.000000; A_Mat[2,6] := 0.000380; A_Mat[2,7] := 0.000000;
    (* A_Mat Row 3: Gantry Y vel [mm/s] *)
    A_Mat[3,0] := 0.000750; A_Mat[3,1] := 0.000220; A_Mat[3,2] := -0.435000; A_Mat[3,3] := 0.960500; A_Mat[3,4] := 0.000000; A_Mat[3,5] := 0.000000; A_Mat[3,6] := 0.000000; A_Mat[3,7] := 0.000000;
    (* A_Mat Row 4: Piezo Z pos [um] *)
    A_Mat[4,0] := 0.000000; A_Mat[4,1] := 0.000100; A_Mat[4,2] := 0.000000; A_Mat[4,3] := 0.000100; A_Mat[4,4] := 0.972000; A_Mat[4,5] := 0.001950; A_Mat[4,6] := 0.002500; A_Mat[4,7] := 0.000000;
    (* A_Mat Row 5: Piezo Z vel [mm/s] *)
    A_Mat[5,0] := 0.000000; A_Mat[5,1] := 0.000000; A_Mat[5,2] := 0.000000; A_Mat[5,3] := 0.000000; A_Mat[5,4] := -0.680000; A_Mat[5,5] := 0.915000; A_Mat[5,6] := 0.004000; A_Mat[5,7] := 0.000000;
    (* A_Mat Row 6: Optical thermal Z drift [um] *)
    A_Mat[6,0] := 0.000000; A_Mat[6,1] := 0.000020; A_Mat[6,2] := 0.000000; A_Mat[6,3] := 0.000020; A_Mat[6,4] := 0.000000; A_Mat[6,5] := 0.000000; A_Mat[6,6] := 0.999400; A_Mat[6,7] := 0.000180;
    (* A_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    A_Mat[7,0] := 0.000000; A_Mat[7,1] := 0.000000; A_Mat[7,2] := 0.000000; A_Mat[7,3] := 0.000000; A_Mat[7,4] := 0.000000; A_Mat[7,5] := 0.000000; A_Mat[7,6] := -0.012000; A_Mat[7,7] := 0.945000;

    (* B_Mat Row 0: Gantry X pos err [um] *)
    B_Mat[0,0] := 0.004200; B_Mat[0,1] := 0.001850; B_Mat[0,2] := 0.000050; B_Mat[0,3] := 0.000000; B_Mat[0,4] := 0.000000; B_Mat[0,5] := 0.000000; B_Mat[0,6] := 0.000000; B_Mat[0,7] := 0.000000;
    (* B_Mat Row 1: Gantry X vel [mm/s] *)
    B_Mat[1,0] := 0.145000; B_Mat[1,1] := 0.032000; B_Mat[1,2] := 0.000400; B_Mat[1,3] := 0.000000; B_Mat[1,4] := 0.000000; B_Mat[1,5] := 0.000000; B_Mat[1,6] := 0.000000; B_Mat[1,7] := 0.000000;
    (* B_Mat Row 2: Gantry Y pos err [um] *)
    B_Mat[2,0] := 0.000040; B_Mat[2,1] := 0.000000; B_Mat[2,2] := 0.004100; B_Mat[2,3] := 0.001820; B_Mat[2,4] := 0.000000; B_Mat[2,5] := 0.000000; B_Mat[2,6] := 0.000000; B_Mat[2,7] := 0.000000;
    (* B_Mat Row 3: Gantry Y vel [mm/s] *)
    B_Mat[3,0] := 0.000350; B_Mat[3,1] := 0.000000; B_Mat[3,2] := 0.142000; B_Mat[3,3] := 0.031000; B_Mat[3,4] := 0.000000; B_Mat[3,5] := 0.000000; B_Mat[3,6] := 0.000000; B_Mat[3,7] := 0.000000;
    (* B_Mat Row 4: Piezo Z pos [um] *)
    B_Mat[4,0] := 0.000000; B_Mat[4,1] := 0.000000; B_Mat[4,2] := 0.000000; B_Mat[4,3] := 0.000000; B_Mat[4,4] := 0.085000; B_Mat[4,5] := 0.012000; B_Mat[4,6] := -0.000800; B_Mat[4,7] := 0.000000;
    (* B_Mat Row 5: Piezo Z vel [mm/s] *)
    B_Mat[5,0] := 0.000000; B_Mat[5,1] := 0.000000; B_Mat[5,2] := 0.000000; B_Mat[5,3] := 0.000000; B_Mat[5,4] := 0.210000; B_Mat[5,5] := 0.285000; B_Mat[5,6] := 0.000000; B_Mat[5,7] := 0.000000;
    (* B_Mat Row 6: Optical thermal Z drift [um] *)
    B_Mat[6,0] := 0.000020; B_Mat[6,1] := 0.000000; B_Mat[6,2] := 0.000020; B_Mat[6,3] := 0.000000; B_Mat[6,4] := 0.000000; B_Mat[6,5] := 0.000050; B_Mat[6,6] := -0.004500; B_Mat[6,7] := 0.000850;
    (* B_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    B_Mat[7,0] := 0.000000; B_Mat[7,1] := 0.000000; B_Mat[7,2] := 0.000000; B_Mat[7,3] := 0.000000; B_Mat[7,4] := 0.000000; B_Mat[7,5] := 0.000000; B_Mat[7,6] := 0.002200; B_Mat[7,7] := 4.850000;

    (* C_Mat Row 0: Gantry X pos err [um] *)
    C_Mat[0,0] := 1.000000; C_Mat[0,1] := 0.000000; C_Mat[0,2] := 0.000000; C_Mat[0,3] := 0.000000; C_Mat[0,4] := 0.000000; C_Mat[0,5] := 0.000000; C_Mat[0,6] := 0.150000; C_Mat[0,7] := 0.000000;
    (* C_Mat Row 1: Gantry X vel [mm/s] *)
    C_Mat[1,0] := 0.000000; C_Mat[1,1] := 1.000000; C_Mat[1,2] := 0.000000; C_Mat[1,3] := 0.000000; C_Mat[1,4] := 0.000000; C_Mat[1,5] := 0.000000; C_Mat[1,6] := 0.000000; C_Mat[1,7] := 0.000000;
    (* C_Mat Row 2: Gantry Y pos err [um] *)
    C_Mat[2,0] := 0.000000; C_Mat[2,1] := 0.000000; C_Mat[2,2] := 1.000000; C_Mat[2,3] := 0.000000; C_Mat[2,4] := 0.000000; C_Mat[2,5] := 0.000000; C_Mat[2,6] := 0.120000; C_Mat[2,7] := 0.000000;
    (* C_Mat Row 3: Gantry Y vel [mm/s] *)
    C_Mat[3,0] := 0.000000; C_Mat[3,1] := 0.000000; C_Mat[3,2] := 0.000000; C_Mat[3,3] := 1.000000; C_Mat[3,4] := 0.000000; C_Mat[3,5] := 0.000000; C_Mat[3,6] := 0.000000; C_Mat[3,7] := 0.000000;
    (* C_Mat Row 4: Piezo Z pos [um] *)
    C_Mat[4,0] := 0.000000; C_Mat[4,1] := 0.000000; C_Mat[4,2] := 0.000000; C_Mat[4,3] := 0.000000; C_Mat[4,4] := 1.000000; C_Mat[4,5] := 0.000000; C_Mat[4,6] := 1.000000; C_Mat[4,7] := 0.000000;
    (* C_Mat Row 5: Piezo Z vel [mm/s] *)
    C_Mat[5,0] := 0.000000; C_Mat[5,1] := 0.000000; C_Mat[5,2] := 0.000000; C_Mat[5,3] := 0.000000; C_Mat[5,4] := 0.000000; C_Mat[5,5] := 1.000000; C_Mat[5,6] := 0.000000; C_Mat[5,7] := 0.000000;
    (* C_Mat Row 6: Optical thermal Z drift [um] *)
    C_Mat[6,0] := 0.000000; C_Mat[6,1] := 0.000000; C_Mat[6,2] := 0.000000; C_Mat[6,3] := 0.000000; C_Mat[6,4] := 0.000000; C_Mat[6,5] := 0.000000; C_Mat[6,6] := 1.000000; C_Mat[6,7] := 0.000000;
    (* C_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    C_Mat[7,0] := 0.000000; C_Mat[7,1] := 0.000000; C_Mat[7,2] := 0.000000; C_Mat[7,3] := 0.000000; C_Mat[7,4] := 0.000000; C_Mat[7,5] := 0.000000; C_Mat[7,6] := 0.000000; C_Mat[7,7] := 1.000000;

    (* D_Mat Row 0: Gantry X pos err [um] *)
    D_Mat[0,0] := 0.000000; D_Mat[0,1] := 0.000000; D_Mat[0,2] := 0.000000; D_Mat[0,3] := 0.000000; D_Mat[0,4] := 0.000000; D_Mat[0,5] := 0.000000; D_Mat[0,6] := 0.000000; D_Mat[0,7] := 0.000000;
    (* D_Mat Row 1: Gantry X vel [mm/s] *)
    D_Mat[1,0] := 0.000000; D_Mat[1,1] := 0.005000; D_Mat[1,2] := 0.000000; D_Mat[1,3] := 0.000000; D_Mat[1,4] := 0.000000; D_Mat[1,5] := 0.000000; D_Mat[1,6] := 0.000000; D_Mat[1,7] := 0.000000;
    (* D_Mat Row 2: Gantry Y pos err [um] *)
    D_Mat[2,0] := 0.000000; D_Mat[2,1] := 0.000000; D_Mat[2,2] := 0.000000; D_Mat[2,3] := 0.000000; D_Mat[2,4] := 0.000000; D_Mat[2,5] := 0.000000; D_Mat[2,6] := 0.000000; D_Mat[2,7] := 0.000000;
    (* D_Mat Row 3: Gantry Y vel [mm/s] *)
    D_Mat[3,0] := 0.000000; D_Mat[3,1] := 0.000000; D_Mat[3,2] := 0.000000; D_Mat[3,3] := 0.005000; D_Mat[3,4] := 0.000000; D_Mat[3,5] := 0.000000; D_Mat[3,6] := 0.000000; D_Mat[3,7] := 0.000000;
    (* D_Mat Row 4: Piezo Z pos [um] *)
    D_Mat[4,0] := 0.000000; D_Mat[4,1] := 0.000000; D_Mat[4,2] := 0.000000; D_Mat[4,3] := 0.000000; D_Mat[4,4] := 0.002000; D_Mat[4,5] := 0.000000; D_Mat[4,6] := 0.000000; D_Mat[4,7] := 0.000000;
    (* D_Mat Row 5: Piezo Z vel [mm/s] *)
    D_Mat[5,0] := 0.000000; D_Mat[5,1] := 0.000000; D_Mat[5,2] := 0.000000; D_Mat[5,3] := 0.000000; D_Mat[5,4] := 0.000000; D_Mat[5,5] := 0.000000; D_Mat[5,6] := 0.000000; D_Mat[5,7] := 0.000000;
    (* D_Mat Row 6: Optical thermal Z drift [um] *)
    D_Mat[6,0] := 0.000000; D_Mat[6,1] := 0.000000; D_Mat[6,2] := 0.000000; D_Mat[6,3] := 0.000000; D_Mat[6,4] := 0.000000; D_Mat[6,5] := 0.000000; D_Mat[6,6] := 0.000000; D_Mat[6,7] := 0.000000;
    (* D_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    D_Mat[7,0] := 0.000000; D_Mat[7,1] := 0.000000; D_Mat[7,2] := 0.000000; D_Mat[7,3] := 0.000000; D_Mat[7,4] := 0.000000; D_Mat[7,5] := 0.000000; D_Mat[7,6] := 0.000000; D_Mat[7,7] := 0.050000;

    (* L_Obs Row 0: Gantry X pos err [um] *)
    L_Obs[0,0] := 0.280000; L_Obs[0,1] := 0.000000; L_Obs[0,2] := 0.000000; L_Obs[0,3] := 0.000000; L_Obs[0,4] := 0.000000; L_Obs[0,5] := 0.000000; L_Obs[0,6] := -0.025000; L_Obs[0,7] := 0.000000;
    (* L_Obs Row 1: Gantry X vel [mm/s] *)
    L_Obs[1,0] := 0.000000; L_Obs[1,1] := 0.240000; L_Obs[1,2] := 0.000000; L_Obs[1,3] := 0.000000; L_Obs[1,4] := 0.000000; L_Obs[1,5] := 0.000000; L_Obs[1,6] := 0.000000; L_Obs[1,7] := 0.000000;
    (* L_Obs Row 2: Gantry Y pos err [um] *)
    L_Obs[2,0] := 0.000000; L_Obs[2,1] := 0.000000; L_Obs[2,2] := 0.280000; L_Obs[2,3] := 0.000000; L_Obs[2,4] := 0.000000; L_Obs[2,5] := 0.000000; L_Obs[2,6] := -0.020000; L_Obs[2,7] := 0.000000;
    (* L_Obs Row 3: Gantry Y vel [mm/s] *)
    L_Obs[3,0] := 0.000000; L_Obs[3,1] := 0.000000; L_Obs[3,2] := 0.000000; L_Obs[3,3] := 0.240000; L_Obs[3,4] := 0.000000; L_Obs[3,5] := 0.000000; L_Obs[3,6] := 0.000000; L_Obs[3,7] := 0.000000;
    (* L_Obs Row 4: Piezo Z pos [um] *)
    L_Obs[4,0] := 0.000000; L_Obs[4,1] := 0.000000; L_Obs[4,2] := 0.000000; L_Obs[4,3] := 0.000000; L_Obs[4,4] := 0.350000; L_Obs[4,5] := 0.000000; L_Obs[4,6] := -0.180000; L_Obs[4,7] := 0.000000;
    (* L_Obs Row 5: Piezo Z vel [mm/s] *)
    L_Obs[5,0] := 0.000000; L_Obs[5,1] := 0.000000; L_Obs[5,2] := 0.000000; L_Obs[5,3] := 0.000000; L_Obs[5,4] := 0.000000; L_Obs[5,5] := 0.220000; L_Obs[5,6] := 0.000000; L_Obs[5,7] := 0.000000;
    (* L_Obs Row 6: Optical thermal Z drift [um] *)
    L_Obs[6,0] := 0.000000; L_Obs[6,1] := 0.000000; L_Obs[6,2] := 0.000000; L_Obs[6,3] := 0.000000; L_Obs[6,4] := 0.000000; L_Obs[6,5] := 0.000000; L_Obs[6,6] := 0.140000; L_Obs[6,7] := 0.000000;
    (* L_Obs Row 7: DLP LED optical flux [mW/cm2] *)
    L_Obs[7,0] := 0.000000; L_Obs[7,1] := 0.000000; L_Obs[7,2] := 0.000000; L_Obs[7,3] := 0.000000; L_Obs[7,4] := 0.000000; L_Obs[7,5] := 0.000000; L_Obs[7,6] := 0.000000; L_Obs[7,7] := 0.300000;

    (* Q_Mat Row 0: Gantry X pos err [um] *)
    Q_Mat[0,0] := 18.000000; Q_Mat[0,1] := 0.500000; Q_Mat[0,2] := 0.000000; Q_Mat[0,3] := 0.000000; Q_Mat[0,4] := 0.000000; Q_Mat[0,5] := 0.000000; Q_Mat[0,6] := 0.000000; Q_Mat[0,7] := 0.000000;
    (* Q_Mat Row 1: Gantry X vel [mm/s] *)
    Q_Mat[1,0] := 0.500000; Q_Mat[1,1] := 2.500000; Q_Mat[1,2] := 0.000000; Q_Mat[1,3] := 0.000000; Q_Mat[1,4] := 0.000000; Q_Mat[1,5] := 0.000000; Q_Mat[1,6] := 0.000000; Q_Mat[1,7] := 0.000000;
    (* Q_Mat Row 2: Gantry Y pos err [um] *)
    Q_Mat[2,0] := 0.000000; Q_Mat[2,1] := 0.000000; Q_Mat[2,2] := 18.000000; Q_Mat[2,3] := 0.500000; Q_Mat[2,4] := 0.000000; Q_Mat[2,5] := 0.000000; Q_Mat[2,6] := 0.000000; Q_Mat[2,7] := 0.000000;
    (* Q_Mat Row 3: Gantry Y vel [mm/s] *)
    Q_Mat[3,0] := 0.000000; Q_Mat[3,1] := 0.000000; Q_Mat[3,2] := 0.500000; Q_Mat[3,3] := 2.500000; Q_Mat[3,4] := 0.000000; Q_Mat[3,5] := 0.000000; Q_Mat[3,6] := 0.000000; Q_Mat[3,7] := 0.000000;
    (* Q_Mat Row 4: Piezo Z pos [um] *)
    Q_Mat[4,0] := 0.000000; Q_Mat[4,1] := 0.000000; Q_Mat[4,2] := 0.000000; Q_Mat[4,3] := 0.000000; Q_Mat[4,4] := 45.000000; Q_Mat[4,5] := 0.800000; Q_Mat[4,6] := 0.000000; Q_Mat[4,7] := 0.000000;
    (* Q_Mat Row 5: Piezo Z vel [mm/s] *)
    Q_Mat[5,0] := 0.000000; Q_Mat[5,1] := 0.000000; Q_Mat[5,2] := 0.000000; Q_Mat[5,3] := 0.000000; Q_Mat[5,4] := 0.800000; Q_Mat[5,5] := 4.000000; Q_Mat[5,6] := 0.000000; Q_Mat[5,7] := 0.000000;
    (* Q_Mat Row 6: Optical thermal Z drift [um] *)
    Q_Mat[6,0] := 0.000000; Q_Mat[6,1] := 0.000000; Q_Mat[6,2] := 0.000000; Q_Mat[6,3] := 0.000000; Q_Mat[6,4] := 0.000000; Q_Mat[6,5] := 0.000000; Q_Mat[6,6] := 12.000000; Q_Mat[6,7] := 0.000000;
    (* Q_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    Q_Mat[7,0] := 0.000000; Q_Mat[7,1] := 0.000000; Q_Mat[7,2] := 0.000000; Q_Mat[7,3] := 0.000000; Q_Mat[7,4] := 0.000000; Q_Mat[7,5] := 0.000000; Q_Mat[7,6] := 0.000000; Q_Mat[7,7] := 0.350000;

    (* R_Mat Row 0: Gantry X pos err [um] *)
    R_Mat[0,0] := 0.080000; R_Mat[0,1] := 0.000000; R_Mat[0,2] := 0.000000; R_Mat[0,3] := 0.000000; R_Mat[0,4] := 0.000000; R_Mat[0,5] := 0.000000; R_Mat[0,6] := 0.000000; R_Mat[0,7] := 0.000000;
    (* R_Mat Row 1: Gantry X vel [mm/s] *)
    R_Mat[1,0] := 0.000000; R_Mat[1,1] := 0.150000; R_Mat[1,2] := 0.000000; R_Mat[1,3] := 0.000000; R_Mat[1,4] := 0.000000; R_Mat[1,5] := 0.000000; R_Mat[1,6] := 0.000000; R_Mat[1,7] := 0.000000;
    (* R_Mat Row 2: Gantry Y pos err [um] *)
    R_Mat[2,0] := 0.000000; R_Mat[2,1] := 0.000000; R_Mat[2,2] := 0.080000; R_Mat[2,3] := 0.000000; R_Mat[2,4] := 0.000000; R_Mat[2,5] := 0.000000; R_Mat[2,6] := 0.000000; R_Mat[2,7] := 0.000000;
    (* R_Mat Row 3: Gantry Y vel [mm/s] *)
    R_Mat[3,0] := 0.000000; R_Mat[3,1] := 0.000000; R_Mat[3,2] := 0.000000; R_Mat[3,3] := 0.150000; R_Mat[3,4] := 0.000000; R_Mat[3,5] := 0.000000; R_Mat[3,6] := 0.000000; R_Mat[3,7] := 0.000000;
    (* R_Mat Row 4: Piezo Z pos [um] *)
    R_Mat[4,0] := 0.000000; R_Mat[4,1] := 0.000000; R_Mat[4,2] := 0.000000; R_Mat[4,3] := 0.000000; R_Mat[4,4] := 0.050000; R_Mat[4,5] := 0.000000; R_Mat[4,6] := 0.000000; R_Mat[4,7] := 0.000000;
    (* R_Mat Row 5: Piezo Z vel [mm/s] *)
    R_Mat[5,0] := 0.000000; R_Mat[5,1] := 0.000000; R_Mat[5,2] := 0.000000; R_Mat[5,3] := 0.000000; R_Mat[5,4] := 0.000000; R_Mat[5,5] := 0.120000; R_Mat[5,6] := 0.000000; R_Mat[5,7] := 0.000000;
    (* R_Mat Row 6: Optical thermal Z drift [um] *)
    R_Mat[6,0] := 0.000000; R_Mat[6,1] := 0.000000; R_Mat[6,2] := 0.000000; R_Mat[6,3] := 0.000000; R_Mat[6,4] := 0.000000; R_Mat[6,5] := 0.000000; R_Mat[6,6] := 0.250000; R_Mat[6,7] := 0.000000;
    (* R_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    R_Mat[7,0] := 0.000000; R_Mat[7,1] := 0.000000; R_Mat[7,2] := 0.000000; R_Mat[7,3] := 0.000000; R_Mat[7,4] := 0.000000; R_Mat[7,5] := 0.000000; R_Mat[7,6] := 0.000000; R_Mat[7,7] := 0.100000;

    (* P_Mat Row 0: Gantry X pos err [um] *)
    P_Mat[0,0] := 42.000000; P_Mat[0,1] := 0.000000; P_Mat[0,2] := 0.000000; P_Mat[0,3] := 0.000000; P_Mat[0,4] := 0.000000; P_Mat[0,5] := 0.000000; P_Mat[0,6] := 0.000000; P_Mat[0,7] := 0.000000;
    (* P_Mat Row 1: Gantry X vel [mm/s] *)
    P_Mat[1,0] := 0.000000; P_Mat[1,1] := 6.000000; P_Mat[1,2] := 0.000000; P_Mat[1,3] := 0.000000; P_Mat[1,4] := 0.000000; P_Mat[1,5] := 0.000000; P_Mat[1,6] := 0.000000; P_Mat[1,7] := 0.000000;
    (* P_Mat Row 2: Gantry Y pos err [um] *)
    P_Mat[2,0] := 0.000000; P_Mat[2,1] := 0.000000; P_Mat[2,2] := 42.000000; P_Mat[2,3] := 0.000000; P_Mat[2,4] := 0.000000; P_Mat[2,5] := 0.000000; P_Mat[2,6] := 0.000000; P_Mat[2,7] := 0.000000;
    (* P_Mat Row 3: Gantry Y vel [mm/s] *)
    P_Mat[3,0] := 0.000000; P_Mat[3,1] := 0.000000; P_Mat[3,2] := 0.000000; P_Mat[3,3] := 6.000000; P_Mat[3,4] := 0.000000; P_Mat[3,5] := 0.000000; P_Mat[3,6] := 0.000000; P_Mat[3,7] := 0.000000;
    (* P_Mat Row 4: Piezo Z pos [um] *)
    P_Mat[4,0] := 0.000000; P_Mat[4,1] := 0.000000; P_Mat[4,2] := 0.000000; P_Mat[4,3] := 0.000000; P_Mat[4,4] := 95.000000; P_Mat[4,5] := 0.000000; P_Mat[4,6] := 0.000000; P_Mat[4,7] := 0.000000;
    (* P_Mat Row 5: Piezo Z vel [mm/s] *)
    P_Mat[5,0] := 0.000000; P_Mat[5,1] := 0.000000; P_Mat[5,2] := 0.000000; P_Mat[5,3] := 0.000000; P_Mat[5,4] := 0.000000; P_Mat[5,5] := 9.000000; P_Mat[5,6] := 0.000000; P_Mat[5,7] := 0.000000;
    (* P_Mat Row 6: Optical thermal Z drift [um] *)
    P_Mat[6,0] := 0.000000; P_Mat[6,1] := 0.000000; P_Mat[6,2] := 0.000000; P_Mat[6,3] := 0.000000; P_Mat[6,4] := 0.000000; P_Mat[6,5] := 0.000000; P_Mat[6,6] := 28.000000; P_Mat[6,7] := 0.000000;
    (* P_Mat Row 7: DLP LED optical flux [mW/cm2] *)
    P_Mat[7,0] := 0.000000; P_Mat[7,1] := 0.000000; P_Mat[7,2] := 0.000000; P_Mat[7,3] := 0.000000; P_Mat[7,4] := 0.000000; P_Mat[7,5] := 0.000000; P_Mat[7,6] := 0.000000; P_Mat[7,7] := 0.850000;

    u_min_0 := -180.00; u_max_0 := 180.00; du_max_0 := 35.00; (* Gantry X Force [N] *)
    u_min_1 := -1200.00; u_max_1 := 1200.00; du_max_1 := 150.00; (* Gantry X FF Vel [mm/s] *)
    u_min_2 := -180.00; u_max_2 := 180.00; du_max_2 := 35.00; (* Gantry Y Force [N] *)
    u_min_3 := -1200.00; u_max_3 := 1200.00; du_max_3 := 150.00; (* Gantry Y FF Vel [mm/s] *)
    u_min_4 := -250.00; u_max_4 := 250.00; du_max_4 := 40.00; (* Piezo Z Trim [um] *)
    u_min_5 := -45.00; u_max_5 := 45.00; du_max_5 := 12.00; (* VCM Z Force [N] *)
    u_min_6 := -60.00; u_max_6 := 60.00; du_max_6 := 8.00; (* Optical Cooling Power [W] *)
    u_min_7 := 0.00; u_max_7 := 18.00; du_max_7 := 2.50; (* DLP LED Drive Current [A] *)
    (* Pre-seed 50-panel SPC buffers with nominal calibration baseline *)
    FOR iLoopIdx := 0 TO 49 DO
        arSPC_VolBuf_50[iLoopIdx] := 100.0;
        arSPC_HgtBuf_50[iLoopIdx] := 120.0;
        arSPC_OffXBuf_50[iLoopIdx] := 0.0;
        arSPC_OffYBuf_50[iLoopIdx] := 0.0;
    END_FOR;
    iSPC_SampleCount := 50;
    bInitMatrices := TRUE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS TRANSFER *)
(* ==================================================================================================================== *)
IF bEnable THEN
    (* --- 2oo3 TMR TRIAD: Laser Interferometer Optical Z-Reference [um] (Range: -500.0..500.0, Discrepancy: 2.5 [um], Dwell: 150.0 [ms]) --- *)
    bTMR_ZRef_OkA := bTMR_ZRef_ChA_Valid AND (rTMR_ZRef_ChA >= -500.000) AND (rTMR_ZRef_ChA <= 500.000) AND NOT bTMR_ZRef_FaultA;
    bTMR_ZRef_OkB := bTMR_ZRef_ChB_Valid AND (rTMR_ZRef_ChB >= -500.000) AND (rTMR_ZRef_ChB <= 500.000) AND NOT bTMR_ZRef_FaultB;
    bTMR_ZRef_OkC := bTMR_ZRef_ChC_Valid AND (rTMR_ZRef_ChC >= -500.000) AND (rTMR_ZRef_ChC <= 500.000) AND NOT bTMR_ZRef_FaultC;

    rTMR_ZRef_DiffAB := ABS(rTMR_ZRef_ChA - rTMR_ZRef_ChB);
    rTMR_ZRef_DiffBC := ABS(rTMR_ZRef_ChB - rTMR_ZRef_ChC);
    rTMR_ZRef_DiffAC := ABS(rTMR_ZRef_ChA - rTMR_ZRef_ChC);

    tonTMR_ZRef_DiscA(IN := (bTMR_ZRef_OkB AND bTMR_ZRef_OkC AND (rTMR_ZRef_DiffBC <= rTMR_ZRef_DiscLim) AND ((rTMR_ZRef_DiffAB > rTMR_ZRef_DiscLim) OR (rTMR_ZRef_DiffAC > rTMR_ZRef_DiscLim))), PT := T#150MS);
    tonTMR_ZRef_DiscB(IN := (bTMR_ZRef_OkA AND bTMR_ZRef_OkC AND (rTMR_ZRef_DiffAC <= rTMR_ZRef_DiscLim) AND ((rTMR_ZRef_DiffAB > rTMR_ZRef_DiscLim) OR (rTMR_ZRef_DiffBC > rTMR_ZRef_DiscLim))), PT := T#150MS);
    tonTMR_ZRef_DiscC(IN := (bTMR_ZRef_OkA AND bTMR_ZRef_OkB AND (rTMR_ZRef_DiffAB <= rTMR_ZRef_DiscLim) AND ((rTMR_ZRef_DiffAC > rTMR_ZRef_DiscLim) OR (rTMR_ZRef_DiffBC > rTMR_ZRef_DiscLim))), PT := T#150MS);

    IF tonTMR_ZRef_DiscA.Q THEN bTMR_ZRef_FaultA := TRUE; END_IF;
    IF tonTMR_ZRef_DiscB.Q THEN bTMR_ZRef_FaultB := TRUE; END_IF;
    IF tonTMR_ZRef_DiscC.Q THEN bTMR_ZRef_FaultC := TRUE; END_IF;

    (* Re-integration stability window when operator requests fault clear *)
    tonTMR_ZRef_Reint(IN := (bClearCmd OR bResetCmd) AND (rTMR_ZRef_DiffAB <= (rTMR_ZRef_DiscLim * 0.5)) AND (rTMR_ZRef_DiffBC <= (rTMR_ZRef_DiscLim * 0.5)), PT := T#500MS);
    IF tonTMR_ZRef_Reint.Q THEN
        bTMR_ZRef_FaultA := FALSE;
        bTMR_ZRef_FaultB := FALSE;
        bTMR_ZRef_FaultC := FALSE;
    END_IF;

    (* 2oo3 Median / 1oo2 Mean / 1oo1 Hold / Safe-Fallback Voting Tree *)
    IF bTMR_ZRef_OkA AND bTMR_ZRef_OkB AND bTMR_ZRef_OkC THEN
        iTMR_ZRef_Mode := 3;
        bTMR_ZRef_Degraded1oo2 := FALSE;
        bTMR_ZRef_Degraded1oo1 := FALSE;
        bTMR_ZRef_AllFailed := FALSE;
        (* Exact 3-channel median voter *)
        IF ((rTMR_ZRef_ChA >= rTMR_ZRef_ChB) AND (rTMR_ZRef_ChA <= rTMR_ZRef_ChC)) OR ((rTMR_ZRef_ChA <= rTMR_ZRef_ChB) AND (rTMR_ZRef_ChA >= rTMR_ZRef_ChC)) THEN
            rTMR_ZRef_RawTarget := rTMR_ZRef_ChA;
        ELSIF ((rTMR_ZRef_ChB >= rTMR_ZRef_ChA) AND (rTMR_ZRef_ChB <= rTMR_ZRef_ChC)) OR ((rTMR_ZRef_ChB <= rTMR_ZRef_ChA) AND (rTMR_ZRef_ChB >= rTMR_ZRef_ChC)) THEN
            rTMR_ZRef_RawTarget := rTMR_ZRef_ChB;
        ELSE
            rTMR_ZRef_RawTarget := rTMR_ZRef_ChC;
        END_IF;
    ELSIF bTMR_ZRef_OkA AND bTMR_ZRef_OkB THEN
        iTMR_ZRef_Mode := 2; bTMR_ZRef_Degraded1oo2 := TRUE; bTMR_ZRef_Degraded1oo1 := FALSE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := 0.5 * (rTMR_ZRef_ChA + rTMR_ZRef_ChB);
    ELSIF bTMR_ZRef_OkB AND bTMR_ZRef_OkC THEN
        iTMR_ZRef_Mode := 2; bTMR_ZRef_Degraded1oo2 := TRUE; bTMR_ZRef_Degraded1oo1 := FALSE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := 0.5 * (rTMR_ZRef_ChB + rTMR_ZRef_ChC);
    ELSIF bTMR_ZRef_OkA AND bTMR_ZRef_OkC THEN
        iTMR_ZRef_Mode := 2; bTMR_ZRef_Degraded1oo2 := TRUE; bTMR_ZRef_Degraded1oo1 := FALSE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := 0.5 * (rTMR_ZRef_ChA + rTMR_ZRef_ChC);
    ELSIF bTMR_ZRef_OkA THEN
        iTMR_ZRef_Mode := 1; bTMR_ZRef_Degraded1oo2 := FALSE; bTMR_ZRef_Degraded1oo1 := TRUE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := rTMR_ZRef_ChA;
    ELSIF bTMR_ZRef_OkB THEN
        iTMR_ZRef_Mode := 1; bTMR_ZRef_Degraded1oo2 := FALSE; bTMR_ZRef_Degraded1oo1 := TRUE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := rTMR_ZRef_ChB;
    ELSIF bTMR_ZRef_OkC THEN
        iTMR_ZRef_Mode := 1; bTMR_ZRef_Degraded1oo2 := FALSE; bTMR_ZRef_Degraded1oo1 := TRUE; bTMR_ZRef_AllFailed := FALSE;
        rTMR_ZRef_RawTarget := rTMR_ZRef_ChC;
    ELSE
        iTMR_ZRef_Mode := 0; bTMR_ZRef_Degraded1oo2 := FALSE; bTMR_ZRef_Degraded1oo1 := FALSE; bTMR_ZRef_AllFailed := TRUE;
        rTMR_ZRef_RawTarget := 0.000; (* Safe deterministic fallback [um] *)
    END_IF;

    (* Bumpless Slew-Rate Limited Output Transition [um/scan] *)
    IF (rTMR_ZRef_RawTarget - rTMR_ZRef_PrevOut) > 50.000 THEN
        rTMR_ZRef_Voted := rTMR_ZRef_PrevOut + 50.000;
    ELSIF (rTMR_ZRef_RawTarget - rTMR_ZRef_PrevOut) < -50.000 THEN
        rTMR_ZRef_Voted := rTMR_ZRef_PrevOut - 50.000;
    ELSE
        rTMR_ZRef_Voted := rTMR_ZRef_RawTarget;
    END_IF;
    rTMR_ZRef_PrevOut := rTMR_ZRef_Voted;

    (* --- 2oo3 TMR TRIAD: PCB Vacuum Hold-Down Manifold Pressure [bar] (Range: -1.0..0.2, Discrepancy: 0.06 [bar], Dwell: 200.0 [ms]) --- *)
    bTMR_Vac_OkA := bTMR_Vac_ChA_Valid AND (rTMR_Vac_ChA >= -1.000) AND (rTMR_Vac_ChA <= 0.200) AND NOT bTMR_Vac_FaultA;
    bTMR_Vac_OkB := bTMR_Vac_ChB_Valid AND (rTMR_Vac_ChB >= -1.000) AND (rTMR_Vac_ChB <= 0.200) AND NOT bTMR_Vac_FaultB;
    bTMR_Vac_OkC := bTMR_Vac_ChC_Valid AND (rTMR_Vac_ChC >= -1.000) AND (rTMR_Vac_ChC <= 0.200) AND NOT bTMR_Vac_FaultC;

    rTMR_Vac_DiffAB := ABS(rTMR_Vac_ChA - rTMR_Vac_ChB);
    rTMR_Vac_DiffBC := ABS(rTMR_Vac_ChB - rTMR_Vac_ChC);
    rTMR_Vac_DiffAC := ABS(rTMR_Vac_ChA - rTMR_Vac_ChC);

    tonTMR_Vac_DiscA(IN := (bTMR_Vac_OkB AND bTMR_Vac_OkC AND (rTMR_Vac_DiffBC <= rTMR_Vac_DiscLim) AND ((rTMR_Vac_DiffAB > rTMR_Vac_DiscLim) OR (rTMR_Vac_DiffAC > rTMR_Vac_DiscLim))), PT := T#200MS);
    tonTMR_Vac_DiscB(IN := (bTMR_Vac_OkA AND bTMR_Vac_OkC AND (rTMR_Vac_DiffAC <= rTMR_Vac_DiscLim) AND ((rTMR_Vac_DiffAB > rTMR_Vac_DiscLim) OR (rTMR_Vac_DiffBC > rTMR_Vac_DiscLim))), PT := T#200MS);
    tonTMR_Vac_DiscC(IN := (bTMR_Vac_OkA AND bTMR_Vac_OkB AND (rTMR_Vac_DiffAB <= rTMR_Vac_DiscLim) AND ((rTMR_Vac_DiffAC > rTMR_Vac_DiscLim) OR (rTMR_Vac_DiffBC > rTMR_Vac_DiscLim))), PT := T#200MS);

    IF tonTMR_Vac_DiscA.Q THEN bTMR_Vac_FaultA := TRUE; END_IF;
    IF tonTMR_Vac_DiscB.Q THEN bTMR_Vac_FaultB := TRUE; END_IF;
    IF tonTMR_Vac_DiscC.Q THEN bTMR_Vac_FaultC := TRUE; END_IF;

    (* Re-integration stability window when operator requests fault clear *)
    tonTMR_Vac_Reint(IN := (bClearCmd OR bResetCmd) AND (rTMR_Vac_DiffAB <= (rTMR_Vac_DiscLim * 0.5)) AND (rTMR_Vac_DiffBC <= (rTMR_Vac_DiscLim * 0.5)), PT := T#500MS);
    IF tonTMR_Vac_Reint.Q THEN
        bTMR_Vac_FaultA := FALSE;
        bTMR_Vac_FaultB := FALSE;
        bTMR_Vac_FaultC := FALSE;
    END_IF;

    (* 2oo3 Median / 1oo2 Mean / 1oo1 Hold / Safe-Fallback Voting Tree *)
    IF bTMR_Vac_OkA AND bTMR_Vac_OkB AND bTMR_Vac_OkC THEN
        iTMR_Vac_Mode := 3;
        bTMR_Vac_Degraded1oo2 := FALSE;
        bTMR_Vac_Degraded1oo1 := FALSE;
        bTMR_Vac_AllFailed := FALSE;
        (* Exact 3-channel median voter *)
        IF ((rTMR_Vac_ChA >= rTMR_Vac_ChB) AND (rTMR_Vac_ChA <= rTMR_Vac_ChC)) OR ((rTMR_Vac_ChA <= rTMR_Vac_ChB) AND (rTMR_Vac_ChA >= rTMR_Vac_ChC)) THEN
            rTMR_Vac_RawTarget := rTMR_Vac_ChA;
        ELSIF ((rTMR_Vac_ChB >= rTMR_Vac_ChA) AND (rTMR_Vac_ChB <= rTMR_Vac_ChC)) OR ((rTMR_Vac_ChB <= rTMR_Vac_ChA) AND (rTMR_Vac_ChB >= rTMR_Vac_ChC)) THEN
            rTMR_Vac_RawTarget := rTMR_Vac_ChB;
        ELSE
            rTMR_Vac_RawTarget := rTMR_Vac_ChC;
        END_IF;
    ELSIF bTMR_Vac_OkA AND bTMR_Vac_OkB THEN
        iTMR_Vac_Mode := 2; bTMR_Vac_Degraded1oo2 := TRUE; bTMR_Vac_Degraded1oo1 := FALSE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := 0.5 * (rTMR_Vac_ChA + rTMR_Vac_ChB);
    ELSIF bTMR_Vac_OkB AND bTMR_Vac_OkC THEN
        iTMR_Vac_Mode := 2; bTMR_Vac_Degraded1oo2 := TRUE; bTMR_Vac_Degraded1oo1 := FALSE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := 0.5 * (rTMR_Vac_ChB + rTMR_Vac_ChC);
    ELSIF bTMR_Vac_OkA AND bTMR_Vac_OkC THEN
        iTMR_Vac_Mode := 2; bTMR_Vac_Degraded1oo2 := TRUE; bTMR_Vac_Degraded1oo1 := FALSE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := 0.5 * (rTMR_Vac_ChA + rTMR_Vac_ChC);
    ELSIF bTMR_Vac_OkA THEN
        iTMR_Vac_Mode := 1; bTMR_Vac_Degraded1oo2 := FALSE; bTMR_Vac_Degraded1oo1 := TRUE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := rTMR_Vac_ChA;
    ELSIF bTMR_Vac_OkB THEN
        iTMR_Vac_Mode := 1; bTMR_Vac_Degraded1oo2 := FALSE; bTMR_Vac_Degraded1oo1 := TRUE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := rTMR_Vac_ChB;
    ELSIF bTMR_Vac_OkC THEN
        iTMR_Vac_Mode := 1; bTMR_Vac_Degraded1oo2 := FALSE; bTMR_Vac_Degraded1oo1 := TRUE; bTMR_Vac_AllFailed := FALSE;
        rTMR_Vac_RawTarget := rTMR_Vac_ChC;
    ELSE
        iTMR_Vac_Mode := 0; bTMR_Vac_Degraded1oo2 := FALSE; bTMR_Vac_Degraded1oo1 := FALSE; bTMR_Vac_AllFailed := TRUE;
        rTMR_Vac_RawTarget := -0.750; (* Safe deterministic fallback [bar] *)
    END_IF;

    (* Bumpless Slew-Rate Limited Output Transition [bar/scan] *)
    IF (rTMR_Vac_RawTarget - rTMR_Vac_PrevOut) > 0.500 THEN
        rTMR_Vac_Voted := rTMR_Vac_PrevOut + 0.500;
    ELSIF (rTMR_Vac_RawTarget - rTMR_Vac_PrevOut) < -0.500 THEN
        rTMR_Vac_Voted := rTMR_Vac_PrevOut - 0.500;
    ELSE
        rTMR_Vac_Voted := rTMR_Vac_RawTarget;
    END_IF;
    rTMR_Vac_PrevOut := rTMR_Vac_Voted;

    (* --- 2oo3 TMR TRIAD: DLP Optical Flux Radiometer [mW/cm2] (Range: 0.0..800.0, Discrepancy: 18.0 [mW/cm2], Dwell: 120.0 [ms]) --- *)
    bTMR_DlpFlux_OkA := bTMR_DlpFlux_ChA_Valid AND (rTMR_DlpFlux_ChA >= 0.000) AND (rTMR_DlpFlux_ChA <= 800.000) AND NOT bTMR_DlpFlux_FaultA;
    bTMR_DlpFlux_OkB := bTMR_DlpFlux_ChB_Valid AND (rTMR_DlpFlux_ChB >= 0.000) AND (rTMR_DlpFlux_ChB <= 800.000) AND NOT bTMR_DlpFlux_FaultB;
    bTMR_DlpFlux_OkC := bTMR_DlpFlux_ChC_Valid AND (rTMR_DlpFlux_ChC >= 0.000) AND (rTMR_DlpFlux_ChC <= 800.000) AND NOT bTMR_DlpFlux_FaultC;

    rTMR_DlpFlux_DiffAB := ABS(rTMR_DlpFlux_ChA - rTMR_DlpFlux_ChB);
    rTMR_DlpFlux_DiffBC := ABS(rTMR_DlpFlux_ChB - rTMR_DlpFlux_ChC);
    rTMR_DlpFlux_DiffAC := ABS(rTMR_DlpFlux_ChA - rTMR_DlpFlux_ChC);

    tonTMR_DlpFlux_DiscA(IN := (bTMR_DlpFlux_OkB AND bTMR_DlpFlux_OkC AND (rTMR_DlpFlux_DiffBC <= rTMR_DlpFlux_DiscLim) AND ((rTMR_DlpFlux_DiffAB > rTMR_DlpFlux_DiscLim) OR (rTMR_DlpFlux_DiffAC > rTMR_DlpFlux_DiscLim))), PT := T#120MS);
    tonTMR_DlpFlux_DiscB(IN := (bTMR_DlpFlux_OkA AND bTMR_DlpFlux_OkC AND (rTMR_DlpFlux_DiffAC <= rTMR_DlpFlux_DiscLim) AND ((rTMR_DlpFlux_DiffAB > rTMR_DlpFlux_DiscLim) OR (rTMR_DlpFlux_DiffBC > rTMR_DlpFlux_DiscLim))), PT := T#120MS);
    tonTMR_DlpFlux_DiscC(IN := (bTMR_DlpFlux_OkA AND bTMR_DlpFlux_OkB AND (rTMR_DlpFlux_DiffAB <= rTMR_DlpFlux_DiscLim) AND ((rTMR_DlpFlux_DiffAC > rTMR_DlpFlux_DiscLim) OR (rTMR_DlpFlux_DiffBC > rTMR_DlpFlux_DiscLim))), PT := T#120MS);

    IF tonTMR_DlpFlux_DiscA.Q THEN bTMR_DlpFlux_FaultA := TRUE; END_IF;
    IF tonTMR_DlpFlux_DiscB.Q THEN bTMR_DlpFlux_FaultB := TRUE; END_IF;
    IF tonTMR_DlpFlux_DiscC.Q THEN bTMR_DlpFlux_FaultC := TRUE; END_IF;

    (* Re-integration stability window when operator requests fault clear *)
    tonTMR_DlpFlux_Reint(IN := (bClearCmd OR bResetCmd) AND (rTMR_DlpFlux_DiffAB <= (rTMR_DlpFlux_DiscLim * 0.5)) AND (rTMR_DlpFlux_DiffBC <= (rTMR_DlpFlux_DiscLim * 0.5)), PT := T#500MS);
    IF tonTMR_DlpFlux_Reint.Q THEN
        bTMR_DlpFlux_FaultA := FALSE;
        bTMR_DlpFlux_FaultB := FALSE;
        bTMR_DlpFlux_FaultC := FALSE;
    END_IF;

    (* 2oo3 Median / 1oo2 Mean / 1oo1 Hold / Safe-Fallback Voting Tree *)
    IF bTMR_DlpFlux_OkA AND bTMR_DlpFlux_OkB AND bTMR_DlpFlux_OkC THEN
        iTMR_DlpFlux_Mode := 3;
        bTMR_DlpFlux_Degraded1oo2 := FALSE;
        bTMR_DlpFlux_Degraded1oo1 := FALSE;
        bTMR_DlpFlux_AllFailed := FALSE;
        (* Exact 3-channel median voter *)
        IF ((rTMR_DlpFlux_ChA >= rTMR_DlpFlux_ChB) AND (rTMR_DlpFlux_ChA <= rTMR_DlpFlux_ChC)) OR ((rTMR_DlpFlux_ChA <= rTMR_DlpFlux_ChB) AND (rTMR_DlpFlux_ChA >= rTMR_DlpFlux_ChC)) THEN
            rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChA;
        ELSIF ((rTMR_DlpFlux_ChB >= rTMR_DlpFlux_ChA) AND (rTMR_DlpFlux_ChB <= rTMR_DlpFlux_ChC)) OR ((rTMR_DlpFlux_ChB <= rTMR_DlpFlux_ChA) AND (rTMR_DlpFlux_ChB >= rTMR_DlpFlux_ChC)) THEN
            rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChB;
        ELSE
            rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChC;
        END_IF;
    ELSIF bTMR_DlpFlux_OkA AND bTMR_DlpFlux_OkB THEN
        iTMR_DlpFlux_Mode := 2; bTMR_DlpFlux_Degraded1oo2 := TRUE; bTMR_DlpFlux_Degraded1oo1 := FALSE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := 0.5 * (rTMR_DlpFlux_ChA + rTMR_DlpFlux_ChB);
    ELSIF bTMR_DlpFlux_OkB AND bTMR_DlpFlux_OkC THEN
        iTMR_DlpFlux_Mode := 2; bTMR_DlpFlux_Degraded1oo2 := TRUE; bTMR_DlpFlux_Degraded1oo1 := FALSE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := 0.5 * (rTMR_DlpFlux_ChB + rTMR_DlpFlux_ChC);
    ELSIF bTMR_DlpFlux_OkA AND bTMR_DlpFlux_OkC THEN
        iTMR_DlpFlux_Mode := 2; bTMR_DlpFlux_Degraded1oo2 := TRUE; bTMR_DlpFlux_Degraded1oo1 := FALSE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := 0.5 * (rTMR_DlpFlux_ChA + rTMR_DlpFlux_ChC);
    ELSIF bTMR_DlpFlux_OkA THEN
        iTMR_DlpFlux_Mode := 1; bTMR_DlpFlux_Degraded1oo2 := FALSE; bTMR_DlpFlux_Degraded1oo1 := TRUE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChA;
    ELSIF bTMR_DlpFlux_OkB THEN
        iTMR_DlpFlux_Mode := 1; bTMR_DlpFlux_Degraded1oo2 := FALSE; bTMR_DlpFlux_Degraded1oo1 := TRUE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChB;
    ELSIF bTMR_DlpFlux_OkC THEN
        iTMR_DlpFlux_Mode := 1; bTMR_DlpFlux_Degraded1oo2 := FALSE; bTMR_DlpFlux_Degraded1oo1 := TRUE; bTMR_DlpFlux_AllFailed := FALSE;
        rTMR_DlpFlux_RawTarget := rTMR_DlpFlux_ChC;
    ELSE
        iTMR_DlpFlux_Mode := 0; bTMR_DlpFlux_Degraded1oo2 := FALSE; bTMR_DlpFlux_Degraded1oo1 := FALSE; bTMR_DlpFlux_AllFailed := TRUE;
        rTMR_DlpFlux_RawTarget := 420.000; (* Safe deterministic fallback [mW/cm2] *)
    END_IF;

    (* Bumpless Slew-Rate Limited Output Transition [mW/cm2/scan] *)
    IF (rTMR_DlpFlux_RawTarget - rTMR_DlpFlux_PrevOut) > 40.000 THEN
        rTMR_DlpFlux_Voted := rTMR_DlpFlux_PrevOut + 40.000;
    ELSIF (rTMR_DlpFlux_RawTarget - rTMR_DlpFlux_PrevOut) < -40.000 THEN
        rTMR_DlpFlux_Voted := rTMR_DlpFlux_PrevOut - 40.000;
    ELSE
        rTMR_DlpFlux_Voted := rTMR_DlpFlux_RawTarget;
    END_IF;
    rTMR_DlpFlux_PrevOut := rTMR_DlpFlux_Voted;

    (* --- 2oo3 TMR TRIAD: Inspection Chamber Air Thermal Sensor [deg C] (Range: 10.0..55.0, Discrepancy: 0.6 [deg C], Dwell: 500.0 [ms]) --- *)
    bTMR_ChamberTemp_OkA := bTMR_ChamberTemp_ChA_Valid AND (rTMR_ChamberTemp_ChA >= 10.000) AND (rTMR_ChamberTemp_ChA <= 55.000) AND NOT bTMR_ChamberTemp_FaultA;
    bTMR_ChamberTemp_OkB := bTMR_ChamberTemp_ChB_Valid AND (rTMR_ChamberTemp_ChB >= 10.000) AND (rTMR_ChamberTemp_ChB <= 55.000) AND NOT bTMR_ChamberTemp_FaultB;
    bTMR_ChamberTemp_OkC := bTMR_ChamberTemp_ChC_Valid AND (rTMR_ChamberTemp_ChC >= 10.000) AND (rTMR_ChamberTemp_ChC <= 55.000) AND NOT bTMR_ChamberTemp_FaultC;

    rTMR_ChamberTemp_DiffAB := ABS(rTMR_ChamberTemp_ChA - rTMR_ChamberTemp_ChB);
    rTMR_ChamberTemp_DiffBC := ABS(rTMR_ChamberTemp_ChB - rTMR_ChamberTemp_ChC);
    rTMR_ChamberTemp_DiffAC := ABS(rTMR_ChamberTemp_ChA - rTMR_ChamberTemp_ChC);

    tonTMR_ChamberTemp_DiscA(IN := (bTMR_ChamberTemp_OkB AND bTMR_ChamberTemp_OkC AND (rTMR_ChamberTemp_DiffBC <= rTMR_ChamberTemp_DiscLim) AND ((rTMR_ChamberTemp_DiffAB > rTMR_ChamberTemp_DiscLim) OR (rTMR_ChamberTemp_DiffAC > rTMR_ChamberTemp_DiscLim))), PT := T#500MS);
    tonTMR_ChamberTemp_DiscB(IN := (bTMR_ChamberTemp_OkA AND bTMR_ChamberTemp_OkC AND (rTMR_ChamberTemp_DiffAC <= rTMR_ChamberTemp_DiscLim) AND ((rTMR_ChamberTemp_DiffAB > rTMR_ChamberTemp_DiscLim) OR (rTMR_ChamberTemp_DiffBC > rTMR_ChamberTemp_DiscLim))), PT := T#500MS);
    tonTMR_ChamberTemp_DiscC(IN := (bTMR_ChamberTemp_OkA AND bTMR_ChamberTemp_OkB AND (rTMR_ChamberTemp_DiffAB <= rTMR_ChamberTemp_DiscLim) AND ((rTMR_ChamberTemp_DiffAC > rTMR_ChamberTemp_DiscLim) OR (rTMR_ChamberTemp_DiffBC > rTMR_ChamberTemp_DiscLim))), PT := T#500MS);

    IF tonTMR_ChamberTemp_DiscA.Q THEN bTMR_ChamberTemp_FaultA := TRUE; END_IF;
    IF tonTMR_ChamberTemp_DiscB.Q THEN bTMR_ChamberTemp_FaultB := TRUE; END_IF;
    IF tonTMR_ChamberTemp_DiscC.Q THEN bTMR_ChamberTemp_FaultC := TRUE; END_IF;

    (* Re-integration stability window when operator requests fault clear *)
    tonTMR_ChamberTemp_Reint(IN := (bClearCmd OR bResetCmd) AND (rTMR_ChamberTemp_DiffAB <= (rTMR_ChamberTemp_DiscLim * 0.5)) AND (rTMR_ChamberTemp_DiffBC <= (rTMR_ChamberTemp_DiscLim * 0.5)), PT := T#500MS);
    IF tonTMR_ChamberTemp_Reint.Q THEN
        bTMR_ChamberTemp_FaultA := FALSE;
        bTMR_ChamberTemp_FaultB := FALSE;
        bTMR_ChamberTemp_FaultC := FALSE;
    END_IF;

    (* 2oo3 Median / 1oo2 Mean / 1oo1 Hold / Safe-Fallback Voting Tree *)
    IF bTMR_ChamberTemp_OkA AND bTMR_ChamberTemp_OkB AND bTMR_ChamberTemp_OkC THEN
        iTMR_ChamberTemp_Mode := 3;
        bTMR_ChamberTemp_Degraded1oo2 := FALSE;
        bTMR_ChamberTemp_Degraded1oo1 := FALSE;
        bTMR_ChamberTemp_AllFailed := FALSE;
        (* Exact 3-channel median voter *)
        IF ((rTMR_ChamberTemp_ChA >= rTMR_ChamberTemp_ChB) AND (rTMR_ChamberTemp_ChA <= rTMR_ChamberTemp_ChC)) OR ((rTMR_ChamberTemp_ChA <= rTMR_ChamberTemp_ChB) AND (rTMR_ChamberTemp_ChA >= rTMR_ChamberTemp_ChC)) THEN
            rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChA;
        ELSIF ((rTMR_ChamberTemp_ChB >= rTMR_ChamberTemp_ChA) AND (rTMR_ChamberTemp_ChB <= rTMR_ChamberTemp_ChC)) OR ((rTMR_ChamberTemp_ChB <= rTMR_ChamberTemp_ChA) AND (rTMR_ChamberTemp_ChB >= rTMR_ChamberTemp_ChC)) THEN
            rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChB;
        ELSE
            rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChC;
        END_IF;
    ELSIF bTMR_ChamberTemp_OkA AND bTMR_ChamberTemp_OkB THEN
        iTMR_ChamberTemp_Mode := 2; bTMR_ChamberTemp_Degraded1oo2 := TRUE; bTMR_ChamberTemp_Degraded1oo1 := FALSE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := 0.5 * (rTMR_ChamberTemp_ChA + rTMR_ChamberTemp_ChB);
    ELSIF bTMR_ChamberTemp_OkB AND bTMR_ChamberTemp_OkC THEN
        iTMR_ChamberTemp_Mode := 2; bTMR_ChamberTemp_Degraded1oo2 := TRUE; bTMR_ChamberTemp_Degraded1oo1 := FALSE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := 0.5 * (rTMR_ChamberTemp_ChB + rTMR_ChamberTemp_ChC);
    ELSIF bTMR_ChamberTemp_OkA AND bTMR_ChamberTemp_OkC THEN
        iTMR_ChamberTemp_Mode := 2; bTMR_ChamberTemp_Degraded1oo2 := TRUE; bTMR_ChamberTemp_Degraded1oo1 := FALSE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := 0.5 * (rTMR_ChamberTemp_ChA + rTMR_ChamberTemp_ChC);
    ELSIF bTMR_ChamberTemp_OkA THEN
        iTMR_ChamberTemp_Mode := 1; bTMR_ChamberTemp_Degraded1oo2 := FALSE; bTMR_ChamberTemp_Degraded1oo1 := TRUE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChA;
    ELSIF bTMR_ChamberTemp_OkB THEN
        iTMR_ChamberTemp_Mode := 1; bTMR_ChamberTemp_Degraded1oo2 := FALSE; bTMR_ChamberTemp_Degraded1oo1 := TRUE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChB;
    ELSIF bTMR_ChamberTemp_OkC THEN
        iTMR_ChamberTemp_Mode := 1; bTMR_ChamberTemp_Degraded1oo2 := FALSE; bTMR_ChamberTemp_Degraded1oo1 := TRUE; bTMR_ChamberTemp_AllFailed := FALSE;
        rTMR_ChamberTemp_RawTarget := rTMR_ChamberTemp_ChC;
    ELSE
        iTMR_ChamberTemp_Mode := 0; bTMR_ChamberTemp_Degraded1oo2 := FALSE; bTMR_ChamberTemp_Degraded1oo1 := FALSE; bTMR_ChamberTemp_AllFailed := TRUE;
        rTMR_ChamberTemp_RawTarget := 23.000; (* Safe deterministic fallback [deg C] *)
    END_IF;

    (* Bumpless Slew-Rate Limited Output Transition [deg C/scan] *)
    IF (rTMR_ChamberTemp_RawTarget - rTMR_ChamberTemp_PrevOut) > 2.250 THEN
        rTMR_ChamberTemp_Voted := rTMR_ChamberTemp_PrevOut + 2.250;
    ELSIF (rTMR_ChamberTemp_RawTarget - rTMR_ChamberTemp_PrevOut) < -2.250 THEN
        rTMR_ChamberTemp_Voted := rTMR_ChamberTemp_PrevOut - 2.250;
    ELSE
        rTMR_ChamberTemp_Voted := rTMR_ChamberTemp_RawTarget;
    END_IF;
    rTMR_ChamberTemp_PrevOut := rTMR_ChamberTemp_Voted;

    rEst_ZRef_TMR_um          := rTMR_ZRef_Voted;
    rEst_Vac_TMR_bar          := rTMR_Vac_Voted;
    rEst_DlpFlux_TMR_mW_cm2   := rTMR_DlpFlux_Voted;
    rEst_ChamberTemp_TMR_degC := rTMR_ChamberTemp_Voted;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER, 4-WAY MOIRE PROFILOMETRY & PCB WARP COMPENSATION   *)
(* ==================================================================================================================== *)
(* --- 2A: Construct Physical Measurement Vector y_meas[0..7] from Encoders & 2oo3 TMR Sensors --- *)
y_meas_0 := (rGantryX_PosAct_mm - rGantryX_PosTarget_mm) * 1000.0; (* Gantry X tracking error [um] *)
y_meas_1 := rGantryX_VelAct_mm_s;                                   (* Gantry X velocity [mm/s] *)
y_meas_2 := (rGantryY_PosAct_mm - rGantryY_PosTarget_mm) * 1000.0; (* Gantry Y tracking error [um] *)
y_meas_3 := rGantryY_VelAct_mm_s;                                   (* Gantry Y velocity [mm/s] *)
y_meas_4 := rZStage_PosAct_um + rEst_ZRef_TMR_um;                   (* Piezo Z position + Z-ref [um] *)
y_meas_5 := rZStage_VelAct_mm_s;                                    (* Piezo Z velocity [mm/s] *)
y_meas_6 := (rOptHead_TempAct_degC - 23.0) * 1.45;                  (* Bridge thermal drift [um] *)
y_meas_7 := rEst_DlpFlux_TMR_mW_cm2;                                (* DLP optical flux [mW/cm2] *)

(* --- 2A.1: Unrolled Discrete Output Equation y_k = C_Mat * x_k + D_Mat * u_k (8x8 Explicit Expansion) --- *)
y_k_0 := ((C_Mat[0,0] * x_k_0) + (C_Mat[0,1] * x_k_1) + (C_Mat[0,2] * x_k_2) + (C_Mat[0,3] * x_k_3) + (C_Mat[0,4] * x_k_4) + (C_Mat[0,5] * x_k_5) + (C_Mat[0,6] * x_k_6) + (C_Mat[0,7] * x_k_7)) + ((D_Mat[0,0] * u_k_0) + (D_Mat[0,1] * u_k_1) + (D_Mat[0,2] * u_k_2) + (D_Mat[0,3] * u_k_3) + (D_Mat[0,4] * u_k_4) + (D_Mat[0,5] * u_k_5) + (D_Mat[0,6] * u_k_6) + (D_Mat[0,7] * u_k_7));
y_k_1 := ((C_Mat[1,0] * x_k_0) + (C_Mat[1,1] * x_k_1) + (C_Mat[1,2] * x_k_2) + (C_Mat[1,3] * x_k_3) + (C_Mat[1,4] * x_k_4) + (C_Mat[1,5] * x_k_5) + (C_Mat[1,6] * x_k_6) + (C_Mat[1,7] * x_k_7)) + ((D_Mat[1,0] * u_k_0) + (D_Mat[1,1] * u_k_1) + (D_Mat[1,2] * u_k_2) + (D_Mat[1,3] * u_k_3) + (D_Mat[1,4] * u_k_4) + (D_Mat[1,5] * u_k_5) + (D_Mat[1,6] * u_k_6) + (D_Mat[1,7] * u_k_7));
y_k_2 := ((C_Mat[2,0] * x_k_0) + (C_Mat[2,1] * x_k_1) + (C_Mat[2,2] * x_k_2) + (C_Mat[2,3] * x_k_3) + (C_Mat[2,4] * x_k_4) + (C_Mat[2,5] * x_k_5) + (C_Mat[2,6] * x_k_6) + (C_Mat[2,7] * x_k_7)) + ((D_Mat[2,0] * u_k_0) + (D_Mat[2,1] * u_k_1) + (D_Mat[2,2] * u_k_2) + (D_Mat[2,3] * u_k_3) + (D_Mat[2,4] * u_k_4) + (D_Mat[2,5] * u_k_5) + (D_Mat[2,6] * u_k_6) + (D_Mat[2,7] * u_k_7));
y_k_3 := ((C_Mat[3,0] * x_k_0) + (C_Mat[3,1] * x_k_1) + (C_Mat[3,2] * x_k_2) + (C_Mat[3,3] * x_k_3) + (C_Mat[3,4] * x_k_4) + (C_Mat[3,5] * x_k_5) + (C_Mat[3,6] * x_k_6) + (C_Mat[3,7] * x_k_7)) + ((D_Mat[3,0] * u_k_0) + (D_Mat[3,1] * u_k_1) + (D_Mat[3,2] * u_k_2) + (D_Mat[3,3] * u_k_3) + (D_Mat[3,4] * u_k_4) + (D_Mat[3,5] * u_k_5) + (D_Mat[3,6] * u_k_6) + (D_Mat[3,7] * u_k_7));
y_k_4 := ((C_Mat[4,0] * x_k_0) + (C_Mat[4,1] * x_k_1) + (C_Mat[4,2] * x_k_2) + (C_Mat[4,3] * x_k_3) + (C_Mat[4,4] * x_k_4) + (C_Mat[4,5] * x_k_5) + (C_Mat[4,6] * x_k_6) + (C_Mat[4,7] * x_k_7)) + ((D_Mat[4,0] * u_k_0) + (D_Mat[4,1] * u_k_1) + (D_Mat[4,2] * u_k_2) + (D_Mat[4,3] * u_k_3) + (D_Mat[4,4] * u_k_4) + (D_Mat[4,5] * u_k_5) + (D_Mat[4,6] * u_k_6) + (D_Mat[4,7] * u_k_7));
y_k_5 := ((C_Mat[5,0] * x_k_0) + (C_Mat[5,1] * x_k_1) + (C_Mat[5,2] * x_k_2) + (C_Mat[5,3] * x_k_3) + (C_Mat[5,4] * x_k_4) + (C_Mat[5,5] * x_k_5) + (C_Mat[5,6] * x_k_6) + (C_Mat[5,7] * x_k_7)) + ((D_Mat[5,0] * u_k_0) + (D_Mat[5,1] * u_k_1) + (D_Mat[5,2] * u_k_2) + (D_Mat[5,3] * u_k_3) + (D_Mat[5,4] * u_k_4) + (D_Mat[5,5] * u_k_5) + (D_Mat[5,6] * u_k_6) + (D_Mat[5,7] * u_k_7));
y_k_6 := ((C_Mat[6,0] * x_k_0) + (C_Mat[6,1] * x_k_1) + (C_Mat[6,2] * x_k_2) + (C_Mat[6,3] * x_k_3) + (C_Mat[6,4] * x_k_4) + (C_Mat[6,5] * x_k_5) + (C_Mat[6,6] * x_k_6) + (C_Mat[6,7] * x_k_7)) + ((D_Mat[6,0] * u_k_0) + (D_Mat[6,1] * u_k_1) + (D_Mat[6,2] * u_k_2) + (D_Mat[6,3] * u_k_3) + (D_Mat[6,4] * u_k_4) + (D_Mat[6,5] * u_k_5) + (D_Mat[6,6] * u_k_6) + (D_Mat[6,7] * u_k_7));
y_k_7 := ((C_Mat[7,0] * x_k_0) + (C_Mat[7,1] * x_k_1) + (C_Mat[7,2] * x_k_2) + (C_Mat[7,3] * x_k_3) + (C_Mat[7,4] * x_k_4) + (C_Mat[7,5] * x_k_5) + (C_Mat[7,6] * x_k_6) + (C_Mat[7,7] * x_k_7)) + ((D_Mat[7,0] * u_k_0) + (D_Mat[7,1] * u_k_1) + (D_Mat[7,2] * u_k_2) + (D_Mat[7,3] * u_k_3) + (D_Mat[7,4] * u_k_4) + (D_Mat[7,5] * u_k_5) + (D_Mat[7,6] * u_k_6) + (D_Mat[7,7] * u_k_7));

(* --- 2A.2: Observer Innovation Vector y_innov = y_meas - y_k --- *)
y_innov_0 := y_meas_0 - y_k_0;
y_innov_1 := y_meas_1 - y_k_1;
y_innov_2 := y_meas_2 - y_k_2;
y_innov_3 := y_meas_3 - y_k_3;
y_innov_4 := y_meas_4 - y_k_4;
y_innov_5 := y_meas_5 - y_k_5;
y_innov_6 := y_meas_6 - y_k_6;
y_innov_7 := y_meas_7 - y_k_7;

(* --- 2A.3: Unrolled Luenberger State Propagation x_k1 = A_Mat * x_k + B_Mat * u_k + L_Obs * y_innov --- *)
x_k1_0 := ((A_Mat[0,0] * x_k_0) + (A_Mat[0,1] * x_k_1) + (A_Mat[0,2] * x_k_2) + (A_Mat[0,3] * x_k_3) + (A_Mat[0,4] * x_k_4) + (A_Mat[0,5] * x_k_5) + (A_Mat[0,6] * x_k_6) + (A_Mat[0,7] * x_k_7)) + ((B_Mat[0,0] * u_k_0) + (B_Mat[0,1] * u_k_1) + (B_Mat[0,2] * u_k_2) + (B_Mat[0,3] * u_k_3) + (B_Mat[0,4] * u_k_4) + (B_Mat[0,5] * u_k_5) + (B_Mat[0,6] * u_k_6) + (B_Mat[0,7] * u_k_7)) + ((L_Obs[0,0] * y_innov_0) + (L_Obs[0,1] * y_innov_1) + (L_Obs[0,2] * y_innov_2) + (L_Obs[0,3] * y_innov_3) + (L_Obs[0,4] * y_innov_4) + (L_Obs[0,5] * y_innov_5) + (L_Obs[0,6] * y_innov_6) + (L_Obs[0,7] * y_innov_7));
x_k1_1 := ((A_Mat[1,0] * x_k_0) + (A_Mat[1,1] * x_k_1) + (A_Mat[1,2] * x_k_2) + (A_Mat[1,3] * x_k_3) + (A_Mat[1,4] * x_k_4) + (A_Mat[1,5] * x_k_5) + (A_Mat[1,6] * x_k_6) + (A_Mat[1,7] * x_k_7)) + ((B_Mat[1,0] * u_k_0) + (B_Mat[1,1] * u_k_1) + (B_Mat[1,2] * u_k_2) + (B_Mat[1,3] * u_k_3) + (B_Mat[1,4] * u_k_4) + (B_Mat[1,5] * u_k_5) + (B_Mat[1,6] * u_k_6) + (B_Mat[1,7] * u_k_7)) + ((L_Obs[1,0] * y_innov_0) + (L_Obs[1,1] * y_innov_1) + (L_Obs[1,2] * y_innov_2) + (L_Obs[1,3] * y_innov_3) + (L_Obs[1,4] * y_innov_4) + (L_Obs[1,5] * y_innov_5) + (L_Obs[1,6] * y_innov_6) + (L_Obs[1,7] * y_innov_7));
x_k1_2 := ((A_Mat[2,0] * x_k_0) + (A_Mat[2,1] * x_k_1) + (A_Mat[2,2] * x_k_2) + (A_Mat[2,3] * x_k_3) + (A_Mat[2,4] * x_k_4) + (A_Mat[2,5] * x_k_5) + (A_Mat[2,6] * x_k_6) + (A_Mat[2,7] * x_k_7)) + ((B_Mat[2,0] * u_k_0) + (B_Mat[2,1] * u_k_1) + (B_Mat[2,2] * u_k_2) + (B_Mat[2,3] * u_k_3) + (B_Mat[2,4] * u_k_4) + (B_Mat[2,5] * u_k_5) + (B_Mat[2,6] * u_k_6) + (B_Mat[2,7] * u_k_7)) + ((L_Obs[2,0] * y_innov_0) + (L_Obs[2,1] * y_innov_1) + (L_Obs[2,2] * y_innov_2) + (L_Obs[2,3] * y_innov_3) + (L_Obs[2,4] * y_innov_4) + (L_Obs[2,5] * y_innov_5) + (L_Obs[2,6] * y_innov_6) + (L_Obs[2,7] * y_innov_7));
x_k1_3 := ((A_Mat[3,0] * x_k_0) + (A_Mat[3,1] * x_k_1) + (A_Mat[3,2] * x_k_2) + (A_Mat[3,3] * x_k_3) + (A_Mat[3,4] * x_k_4) + (A_Mat[3,5] * x_k_5) + (A_Mat[3,6] * x_k_6) + (A_Mat[3,7] * x_k_7)) + ((B_Mat[3,0] * u_k_0) + (B_Mat[3,1] * u_k_1) + (B_Mat[3,2] * u_k_2) + (B_Mat[3,3] * u_k_3) + (B_Mat[3,4] * u_k_4) + (B_Mat[3,5] * u_k_5) + (B_Mat[3,6] * u_k_6) + (B_Mat[3,7] * u_k_7)) + ((L_Obs[3,0] * y_innov_0) + (L_Obs[3,1] * y_innov_1) + (L_Obs[3,2] * y_innov_2) + (L_Obs[3,3] * y_innov_3) + (L_Obs[3,4] * y_innov_4) + (L_Obs[3,5] * y_innov_5) + (L_Obs[3,6] * y_innov_6) + (L_Obs[3,7] * y_innov_7));
x_k1_4 := ((A_Mat[4,0] * x_k_0) + (A_Mat[4,1] * x_k_1) + (A_Mat[4,2] * x_k_2) + (A_Mat[4,3] * x_k_3) + (A_Mat[4,4] * x_k_4) + (A_Mat[4,5] * x_k_5) + (A_Mat[4,6] * x_k_6) + (A_Mat[4,7] * x_k_7)) + ((B_Mat[4,0] * u_k_0) + (B_Mat[4,1] * u_k_1) + (B_Mat[4,2] * u_k_2) + (B_Mat[4,3] * u_k_3) + (B_Mat[4,4] * u_k_4) + (B_Mat[4,5] * u_k_5) + (B_Mat[4,6] * u_k_6) + (B_Mat[4,7] * u_k_7)) + ((L_Obs[4,0] * y_innov_0) + (L_Obs[4,1] * y_innov_1) + (L_Obs[4,2] * y_innov_2) + (L_Obs[4,3] * y_innov_3) + (L_Obs[4,4] * y_innov_4) + (L_Obs[4,5] * y_innov_5) + (L_Obs[4,6] * y_innov_6) + (L_Obs[4,7] * y_innov_7));
x_k1_5 := ((A_Mat[5,0] * x_k_0) + (A_Mat[5,1] * x_k_1) + (A_Mat[5,2] * x_k_2) + (A_Mat[5,3] * x_k_3) + (A_Mat[5,4] * x_k_4) + (A_Mat[5,5] * x_k_5) + (A_Mat[5,6] * x_k_6) + (A_Mat[5,7] * x_k_7)) + ((B_Mat[5,0] * u_k_0) + (B_Mat[5,1] * u_k_1) + (B_Mat[5,2] * u_k_2) + (B_Mat[5,3] * u_k_3) + (B_Mat[5,4] * u_k_4) + (B_Mat[5,5] * u_k_5) + (B_Mat[5,6] * u_k_6) + (B_Mat[5,7] * u_k_7)) + ((L_Obs[5,0] * y_innov_0) + (L_Obs[5,1] * y_innov_1) + (L_Obs[5,2] * y_innov_2) + (L_Obs[5,3] * y_innov_3) + (L_Obs[5,4] * y_innov_4) + (L_Obs[5,5] * y_innov_5) + (L_Obs[5,6] * y_innov_6) + (L_Obs[5,7] * y_innov_7));
x_k1_6 := ((A_Mat[6,0] * x_k_0) + (A_Mat[6,1] * x_k_1) + (A_Mat[6,2] * x_k_2) + (A_Mat[6,3] * x_k_3) + (A_Mat[6,4] * x_k_4) + (A_Mat[6,5] * x_k_5) + (A_Mat[6,6] * x_k_6) + (A_Mat[6,7] * x_k_7)) + ((B_Mat[6,0] * u_k_0) + (B_Mat[6,1] * u_k_1) + (B_Mat[6,2] * u_k_2) + (B_Mat[6,3] * u_k_3) + (B_Mat[6,4] * u_k_4) + (B_Mat[6,5] * u_k_5) + (B_Mat[6,6] * u_k_6) + (B_Mat[6,7] * u_k_7)) + ((L_Obs[6,0] * y_innov_0) + (L_Obs[6,1] * y_innov_1) + (L_Obs[6,2] * y_innov_2) + (L_Obs[6,3] * y_innov_3) + (L_Obs[6,4] * y_innov_4) + (L_Obs[6,5] * y_innov_5) + (L_Obs[6,6] * y_innov_6) + (L_Obs[6,7] * y_innov_7));
x_k1_7 := ((A_Mat[7,0] * x_k_0) + (A_Mat[7,1] * x_k_1) + (A_Mat[7,2] * x_k_2) + (A_Mat[7,3] * x_k_3) + (A_Mat[7,4] * x_k_4) + (A_Mat[7,5] * x_k_5) + (A_Mat[7,6] * x_k_6) + (A_Mat[7,7] * x_k_7)) + ((B_Mat[7,0] * u_k_0) + (B_Mat[7,1] * u_k_1) + (B_Mat[7,2] * u_k_2) + (B_Mat[7,3] * u_k_3) + (B_Mat[7,4] * u_k_4) + (B_Mat[7,5] * u_k_5) + (B_Mat[7,6] * u_k_6) + (B_Mat[7,7] * u_k_7)) + ((L_Obs[7,0] * y_innov_0) + (L_Obs[7,1] * y_innov_1) + (L_Obs[7,2] * y_innov_2) + (L_Obs[7,3] * y_innov_3) + (L_Obs[7,4] * y_innov_4) + (L_Obs[7,5] * y_innov_5) + (L_Obs[7,6] * y_innov_6) + (L_Obs[7,7] * y_innov_7));

(* Commit updated cyber-physical state estimate *)
x_k_0 := x_k1_0;
x_k_1 := x_k1_1;
x_k_2 := x_k1_2;
x_k_3 := x_k1_3;
x_k_4 := x_k1_4;
x_k_5 := x_k1_5;
x_k_6 := x_k1_6;
x_k_7 := x_k1_7;

(* ==================================================================================================================== *)
(* PHASE 2B: 4-WAY AZIMUTHAL MULTI-FREQUENCY MOIRE PHASE-SHIFTING PROFILOMETRY & TEMPORAL PHASE UNWRAPPING              *)
(* Wavelengths: Lambda1=400 [um] (Fine), Lambda2=1200 [um] (Medium), Lambda3=3600 [um] (Coarse)                         *)
(* ==================================================================================================================== *)
(* --- Projector N (0 deg Azimuthal Illumination) 4-Step Phase Extraction --- *)
(* Lambda1 = 400 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_N_L1_lsb := 0.5 * SQRT(((rFovI_N_L1_S3 - rFovI_N_L1_S1) * (rFovI_N_L1_S3 - rFovI_N_L1_S1)) + ((rFovI_N_L1_S0 - rFovI_N_L1_S2) * (rFovI_N_L1_S0 - rFovI_N_L1_S2)));
IF ABS((rFovI_N_L1_S0 - rFovI_N_L1_S2)) > 1.0E-6 THEN
    IF (rFovI_N_L1_S0 - rFovI_N_L1_S2) > 0.0 THEN
        rPhi_N_L1_rad := ATAN((rFovI_N_L1_S3 - rFovI_N_L1_S1) / (rFovI_N_L1_S0 - rFovI_N_L1_S2));
    ELSIF (rFovI_N_L1_S3 - rFovI_N_L1_S1) >= 0.0 THEN
        rPhi_N_L1_rad := ATAN((rFovI_N_L1_S3 - rFovI_N_L1_S1) / (rFovI_N_L1_S0 - rFovI_N_L1_S2)) + rMoire_Pi;
    ELSE
        rPhi_N_L1_rad := ATAN((rFovI_N_L1_S3 - rFovI_N_L1_S1) / (rFovI_N_L1_S0 - rFovI_N_L1_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_N_L1_S3 - rFovI_N_L1_S1) > 0.0 THEN
        rPhi_N_L1_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_N_L1_S3 - rFovI_N_L1_S1) < 0.0 THEN
        rPhi_N_L1_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_N_L1_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_N_L1_rad := rPhi_N_L1_rad - (rDlpN_PhaseCalErr_deg * 0.0174532925199);

(* Lambda2 = 1200 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_N_L2_lsb := 0.5 * SQRT(((rFovI_N_L2_S3 - rFovI_N_L2_S1) * (rFovI_N_L2_S3 - rFovI_N_L2_S1)) + ((rFovI_N_L2_S0 - rFovI_N_L2_S2) * (rFovI_N_L2_S0 - rFovI_N_L2_S2)));
IF ABS((rFovI_N_L2_S0 - rFovI_N_L2_S2)) > 1.0E-6 THEN
    IF (rFovI_N_L2_S0 - rFovI_N_L2_S2) > 0.0 THEN
        rPhi_N_L2_rad := ATAN((rFovI_N_L2_S3 - rFovI_N_L2_S1) / (rFovI_N_L2_S0 - rFovI_N_L2_S2));
    ELSIF (rFovI_N_L2_S3 - rFovI_N_L2_S1) >= 0.0 THEN
        rPhi_N_L2_rad := ATAN((rFovI_N_L2_S3 - rFovI_N_L2_S1) / (rFovI_N_L2_S0 - rFovI_N_L2_S2)) + rMoire_Pi;
    ELSE
        rPhi_N_L2_rad := ATAN((rFovI_N_L2_S3 - rFovI_N_L2_S1) / (rFovI_N_L2_S0 - rFovI_N_L2_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_N_L2_S3 - rFovI_N_L2_S1) > 0.0 THEN
        rPhi_N_L2_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_N_L2_S3 - rFovI_N_L2_S1) < 0.0 THEN
        rPhi_N_L2_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_N_L2_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_N_L2_rad := rPhi_N_L2_rad - (rDlpN_PhaseCalErr_deg * 0.0174532925199);

(* Lambda3 = 3600 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_N_L3_lsb := 0.5 * SQRT(((rFovI_N_L3_S3 - rFovI_N_L3_S1) * (rFovI_N_L3_S3 - rFovI_N_L3_S1)) + ((rFovI_N_L3_S0 - rFovI_N_L3_S2) * (rFovI_N_L3_S0 - rFovI_N_L3_S2)));
IF ABS((rFovI_N_L3_S0 - rFovI_N_L3_S2)) > 1.0E-6 THEN
    IF (rFovI_N_L3_S0 - rFovI_N_L3_S2) > 0.0 THEN
        rPhi_N_L3_rad := ATAN((rFovI_N_L3_S3 - rFovI_N_L3_S1) / (rFovI_N_L3_S0 - rFovI_N_L3_S2));
    ELSIF (rFovI_N_L3_S3 - rFovI_N_L3_S1) >= 0.0 THEN
        rPhi_N_L3_rad := ATAN((rFovI_N_L3_S3 - rFovI_N_L3_S1) / (rFovI_N_L3_S0 - rFovI_N_L3_S2)) + rMoire_Pi;
    ELSE
        rPhi_N_L3_rad := ATAN((rFovI_N_L3_S3 - rFovI_N_L3_S1) / (rFovI_N_L3_S0 - rFovI_N_L3_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_N_L3_S3 - rFovI_N_L3_S1) > 0.0 THEN
        rPhi_N_L3_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_N_L3_S3 - rFovI_N_L3_S1) < 0.0 THEN
        rPhi_N_L3_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_N_L3_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_N_L3_rad := rPhi_N_L3_rad - (rDlpN_PhaseCalErr_deg * 0.0174532925199);

(* Multi-Frequency Hierarchical Temporal Phase Unwrapping for Projector N *)
(* Beat 1-2 (Lambda12 = (400*1200)/(1200-400) = 600 [um]), Beat 2-3 (Lambda23 = (1200*3600)/(3600-1200) = 1800 [um]) *)
rPhi_N_Beat12_rad := rPhi_N_L1_rad - rPhi_N_L2_rad;
IF rPhi_N_Beat12_rad < 0.0 THEN rPhi_N_Beat12_rad := rPhi_N_Beat12_rad + rMoire_TwoPi; END_IF;
rPhi_N_Beat23_rad := rPhi_N_L2_rad - rPhi_N_L3_rad;
IF rPhi_N_Beat23_rad < 0.0 THEN rPhi_N_Beat23_rad := rPhi_N_Beat23_rad + rMoire_TwoPi; END_IF;
(* Unwrap L2 using Beat23 (ratio = 1800/1200 = 1.5) then L1 using unwrapped L2 (ratio = 1200/400 = 3.0) *)
rTmpVal := (1.5 * rPhi_N_Beat23_rad - rPhi_N_L2_rad) / rMoire_TwoPi;
rPhi_N_Unwrap_rad := rPhi_N_L2_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
rTmpVal := (3.0 * rPhi_N_Unwrap_rad - rPhi_N_L1_rad) / rMoire_TwoPi;
rPhi_N_Unwrap_rad := rPhi_N_L1_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
(* Convert unwrapped phase [rad] to directional 3D height [um] *)
rHgt_N_um := rPhi_N_Unwrap_rad * rMoire_Sens_um_rad;

(* --- Projector E (90 deg Azimuthal Illumination) 4-Step Phase Extraction --- *)
(* Lambda1 = 400 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_E_L1_lsb := 0.5 * SQRT(((rFovI_E_L1_S3 - rFovI_E_L1_S1) * (rFovI_E_L1_S3 - rFovI_E_L1_S1)) + ((rFovI_E_L1_S0 - rFovI_E_L1_S2) * (rFovI_E_L1_S0 - rFovI_E_L1_S2)));
IF ABS((rFovI_E_L1_S0 - rFovI_E_L1_S2)) > 1.0E-6 THEN
    IF (rFovI_E_L1_S0 - rFovI_E_L1_S2) > 0.0 THEN
        rPhi_E_L1_rad := ATAN((rFovI_E_L1_S3 - rFovI_E_L1_S1) / (rFovI_E_L1_S0 - rFovI_E_L1_S2));
    ELSIF (rFovI_E_L1_S3 - rFovI_E_L1_S1) >= 0.0 THEN
        rPhi_E_L1_rad := ATAN((rFovI_E_L1_S3 - rFovI_E_L1_S1) / (rFovI_E_L1_S0 - rFovI_E_L1_S2)) + rMoire_Pi;
    ELSE
        rPhi_E_L1_rad := ATAN((rFovI_E_L1_S3 - rFovI_E_L1_S1) / (rFovI_E_L1_S0 - rFovI_E_L1_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_E_L1_S3 - rFovI_E_L1_S1) > 0.0 THEN
        rPhi_E_L1_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_E_L1_S3 - rFovI_E_L1_S1) < 0.0 THEN
        rPhi_E_L1_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_E_L1_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_E_L1_rad := rPhi_E_L1_rad - (rDlpE_PhaseCalErr_deg * 0.0174532925199);

(* Lambda2 = 1200 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_E_L2_lsb := 0.5 * SQRT(((rFovI_E_L2_S3 - rFovI_E_L2_S1) * (rFovI_E_L2_S3 - rFovI_E_L2_S1)) + ((rFovI_E_L2_S0 - rFovI_E_L2_S2) * (rFovI_E_L2_S0 - rFovI_E_L2_S2)));
IF ABS((rFovI_E_L2_S0 - rFovI_E_L2_S2)) > 1.0E-6 THEN
    IF (rFovI_E_L2_S0 - rFovI_E_L2_S2) > 0.0 THEN
        rPhi_E_L2_rad := ATAN((rFovI_E_L2_S3 - rFovI_E_L2_S1) / (rFovI_E_L2_S0 - rFovI_E_L2_S2));
    ELSIF (rFovI_E_L2_S3 - rFovI_E_L2_S1) >= 0.0 THEN
        rPhi_E_L2_rad := ATAN((rFovI_E_L2_S3 - rFovI_E_L2_S1) / (rFovI_E_L2_S0 - rFovI_E_L2_S2)) + rMoire_Pi;
    ELSE
        rPhi_E_L2_rad := ATAN((rFovI_E_L2_S3 - rFovI_E_L2_S1) / (rFovI_E_L2_S0 - rFovI_E_L2_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_E_L2_S3 - rFovI_E_L2_S1) > 0.0 THEN
        rPhi_E_L2_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_E_L2_S3 - rFovI_E_L2_S1) < 0.0 THEN
        rPhi_E_L2_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_E_L2_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_E_L2_rad := rPhi_E_L2_rad - (rDlpE_PhaseCalErr_deg * 0.0174532925199);

(* Lambda3 = 3600 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_E_L3_lsb := 0.5 * SQRT(((rFovI_E_L3_S3 - rFovI_E_L3_S1) * (rFovI_E_L3_S3 - rFovI_E_L3_S1)) + ((rFovI_E_L3_S0 - rFovI_E_L3_S2) * (rFovI_E_L3_S0 - rFovI_E_L3_S2)));
IF ABS((rFovI_E_L3_S0 - rFovI_E_L3_S2)) > 1.0E-6 THEN
    IF (rFovI_E_L3_S0 - rFovI_E_L3_S2) > 0.0 THEN
        rPhi_E_L3_rad := ATAN((rFovI_E_L3_S3 - rFovI_E_L3_S1) / (rFovI_E_L3_S0 - rFovI_E_L3_S2));
    ELSIF (rFovI_E_L3_S3 - rFovI_E_L3_S1) >= 0.0 THEN
        rPhi_E_L3_rad := ATAN((rFovI_E_L3_S3 - rFovI_E_L3_S1) / (rFovI_E_L3_S0 - rFovI_E_L3_S2)) + rMoire_Pi;
    ELSE
        rPhi_E_L3_rad := ATAN((rFovI_E_L3_S3 - rFovI_E_L3_S1) / (rFovI_E_L3_S0 - rFovI_E_L3_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_E_L3_S3 - rFovI_E_L3_S1) > 0.0 THEN
        rPhi_E_L3_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_E_L3_S3 - rFovI_E_L3_S1) < 0.0 THEN
        rPhi_E_L3_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_E_L3_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_E_L3_rad := rPhi_E_L3_rad - (rDlpE_PhaseCalErr_deg * 0.0174532925199);

(* Multi-Frequency Hierarchical Temporal Phase Unwrapping for Projector E *)
(* Beat 1-2 (Lambda12 = (400*1200)/(1200-400) = 600 [um]), Beat 2-3 (Lambda23 = (1200*3600)/(3600-1200) = 1800 [um]) *)
rPhi_E_Beat12_rad := rPhi_E_L1_rad - rPhi_E_L2_rad;
IF rPhi_E_Beat12_rad < 0.0 THEN rPhi_E_Beat12_rad := rPhi_E_Beat12_rad + rMoire_TwoPi; END_IF;
rPhi_E_Beat23_rad := rPhi_E_L2_rad - rPhi_E_L3_rad;
IF rPhi_E_Beat23_rad < 0.0 THEN rPhi_E_Beat23_rad := rPhi_E_Beat23_rad + rMoire_TwoPi; END_IF;
(* Unwrap L2 using Beat23 (ratio = 1800/1200 = 1.5) then L1 using unwrapped L2 (ratio = 1200/400 = 3.0) *)
rTmpVal := (1.5 * rPhi_E_Beat23_rad - rPhi_E_L2_rad) / rMoire_TwoPi;
rPhi_E_Unwrap_rad := rPhi_E_L2_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
rTmpVal := (3.0 * rPhi_E_Unwrap_rad - rPhi_E_L1_rad) / rMoire_TwoPi;
rPhi_E_Unwrap_rad := rPhi_E_L1_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
(* Convert unwrapped phase [rad] to directional 3D height [um] *)
rHgt_E_um := rPhi_E_Unwrap_rad * rMoire_Sens_um_rad;

(* --- Projector S (180 deg Azimuthal Illumination) 4-Step Phase Extraction --- *)
(* Lambda1 = 400 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_S_L1_lsb := 0.5 * SQRT(((rFovI_S_L1_S3 - rFovI_S_L1_S1) * (rFovI_S_L1_S3 - rFovI_S_L1_S1)) + ((rFovI_S_L1_S0 - rFovI_S_L1_S2) * (rFovI_S_L1_S0 - rFovI_S_L1_S2)));
IF ABS((rFovI_S_L1_S0 - rFovI_S_L1_S2)) > 1.0E-6 THEN
    IF (rFovI_S_L1_S0 - rFovI_S_L1_S2) > 0.0 THEN
        rPhi_S_L1_rad := ATAN((rFovI_S_L1_S3 - rFovI_S_L1_S1) / (rFovI_S_L1_S0 - rFovI_S_L1_S2));
    ELSIF (rFovI_S_L1_S3 - rFovI_S_L1_S1) >= 0.0 THEN
        rPhi_S_L1_rad := ATAN((rFovI_S_L1_S3 - rFovI_S_L1_S1) / (rFovI_S_L1_S0 - rFovI_S_L1_S2)) + rMoire_Pi;
    ELSE
        rPhi_S_L1_rad := ATAN((rFovI_S_L1_S3 - rFovI_S_L1_S1) / (rFovI_S_L1_S0 - rFovI_S_L1_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_S_L1_S3 - rFovI_S_L1_S1) > 0.0 THEN
        rPhi_S_L1_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_S_L1_S3 - rFovI_S_L1_S1) < 0.0 THEN
        rPhi_S_L1_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_S_L1_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_S_L1_rad := rPhi_S_L1_rad - (rDlpS_PhaseCalErr_deg * 0.0174532925199);

(* Lambda2 = 1200 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_S_L2_lsb := 0.5 * SQRT(((rFovI_S_L2_S3 - rFovI_S_L2_S1) * (rFovI_S_L2_S3 - rFovI_S_L2_S1)) + ((rFovI_S_L2_S0 - rFovI_S_L2_S2) * (rFovI_S_L2_S0 - rFovI_S_L2_S2)));
IF ABS((rFovI_S_L2_S0 - rFovI_S_L2_S2)) > 1.0E-6 THEN
    IF (rFovI_S_L2_S0 - rFovI_S_L2_S2) > 0.0 THEN
        rPhi_S_L2_rad := ATAN((rFovI_S_L2_S3 - rFovI_S_L2_S1) / (rFovI_S_L2_S0 - rFovI_S_L2_S2));
    ELSIF (rFovI_S_L2_S3 - rFovI_S_L2_S1) >= 0.0 THEN
        rPhi_S_L2_rad := ATAN((rFovI_S_L2_S3 - rFovI_S_L2_S1) / (rFovI_S_L2_S0 - rFovI_S_L2_S2)) + rMoire_Pi;
    ELSE
        rPhi_S_L2_rad := ATAN((rFovI_S_L2_S3 - rFovI_S_L2_S1) / (rFovI_S_L2_S0 - rFovI_S_L2_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_S_L2_S3 - rFovI_S_L2_S1) > 0.0 THEN
        rPhi_S_L2_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_S_L2_S3 - rFovI_S_L2_S1) < 0.0 THEN
        rPhi_S_L2_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_S_L2_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_S_L2_rad := rPhi_S_L2_rad - (rDlpS_PhaseCalErr_deg * 0.0174532925199);

(* Lambda3 = 3600 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_S_L3_lsb := 0.5 * SQRT(((rFovI_S_L3_S3 - rFovI_S_L3_S1) * (rFovI_S_L3_S3 - rFovI_S_L3_S1)) + ((rFovI_S_L3_S0 - rFovI_S_L3_S2) * (rFovI_S_L3_S0 - rFovI_S_L3_S2)));
IF ABS((rFovI_S_L3_S0 - rFovI_S_L3_S2)) > 1.0E-6 THEN
    IF (rFovI_S_L3_S0 - rFovI_S_L3_S2) > 0.0 THEN
        rPhi_S_L3_rad := ATAN((rFovI_S_L3_S3 - rFovI_S_L3_S1) / (rFovI_S_L3_S0 - rFovI_S_L3_S2));
    ELSIF (rFovI_S_L3_S3 - rFovI_S_L3_S1) >= 0.0 THEN
        rPhi_S_L3_rad := ATAN((rFovI_S_L3_S3 - rFovI_S_L3_S1) / (rFovI_S_L3_S0 - rFovI_S_L3_S2)) + rMoire_Pi;
    ELSE
        rPhi_S_L3_rad := ATAN((rFovI_S_L3_S3 - rFovI_S_L3_S1) / (rFovI_S_L3_S0 - rFovI_S_L3_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_S_L3_S3 - rFovI_S_L3_S1) > 0.0 THEN
        rPhi_S_L3_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_S_L3_S3 - rFovI_S_L3_S1) < 0.0 THEN
        rPhi_S_L3_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_S_L3_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_S_L3_rad := rPhi_S_L3_rad - (rDlpS_PhaseCalErr_deg * 0.0174532925199);

(* Multi-Frequency Hierarchical Temporal Phase Unwrapping for Projector S *)
(* Beat 1-2 (Lambda12 = (400*1200)/(1200-400) = 600 [um]), Beat 2-3 (Lambda23 = (1200*3600)/(3600-1200) = 1800 [um]) *)
rPhi_S_Beat12_rad := rPhi_S_L1_rad - rPhi_S_L2_rad;
IF rPhi_S_Beat12_rad < 0.0 THEN rPhi_S_Beat12_rad := rPhi_S_Beat12_rad + rMoire_TwoPi; END_IF;
rPhi_S_Beat23_rad := rPhi_S_L2_rad - rPhi_S_L3_rad;
IF rPhi_S_Beat23_rad < 0.0 THEN rPhi_S_Beat23_rad := rPhi_S_Beat23_rad + rMoire_TwoPi; END_IF;
(* Unwrap L2 using Beat23 (ratio = 1800/1200 = 1.5) then L1 using unwrapped L2 (ratio = 1200/400 = 3.0) *)
rTmpVal := (1.5 * rPhi_S_Beat23_rad - rPhi_S_L2_rad) / rMoire_TwoPi;
rPhi_S_Unwrap_rad := rPhi_S_L2_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
rTmpVal := (3.0 * rPhi_S_Unwrap_rad - rPhi_S_L1_rad) / rMoire_TwoPi;
rPhi_S_Unwrap_rad := rPhi_S_L1_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
(* Convert unwrapped phase [rad] to directional 3D height [um] *)
rHgt_S_um := rPhi_S_Unwrap_rad * rMoire_Sens_um_rad;

(* --- Projector W (270 deg Azimuthal Illumination) 4-Step Phase Extraction --- *)
(* Lambda1 = 400 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_W_L1_lsb := 0.5 * SQRT(((rFovI_W_L1_S3 - rFovI_W_L1_S1) * (rFovI_W_L1_S3 - rFovI_W_L1_S1)) + ((rFovI_W_L1_S0 - rFovI_W_L1_S2) * (rFovI_W_L1_S0 - rFovI_W_L1_S2)));
IF ABS((rFovI_W_L1_S0 - rFovI_W_L1_S2)) > 1.0E-6 THEN
    IF (rFovI_W_L1_S0 - rFovI_W_L1_S2) > 0.0 THEN
        rPhi_W_L1_rad := ATAN((rFovI_W_L1_S3 - rFovI_W_L1_S1) / (rFovI_W_L1_S0 - rFovI_W_L1_S2));
    ELSIF (rFovI_W_L1_S3 - rFovI_W_L1_S1) >= 0.0 THEN
        rPhi_W_L1_rad := ATAN((rFovI_W_L1_S3 - rFovI_W_L1_S1) / (rFovI_W_L1_S0 - rFovI_W_L1_S2)) + rMoire_Pi;
    ELSE
        rPhi_W_L1_rad := ATAN((rFovI_W_L1_S3 - rFovI_W_L1_S1) / (rFovI_W_L1_S0 - rFovI_W_L1_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_W_L1_S3 - rFovI_W_L1_S1) > 0.0 THEN
        rPhi_W_L1_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_W_L1_S3 - rFovI_W_L1_S1) < 0.0 THEN
        rPhi_W_L1_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_W_L1_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_W_L1_rad := rPhi_W_L1_rad - (rDlpW_PhaseCalErr_deg * 0.0174532925199);

(* Lambda2 = 1200 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_W_L2_lsb := 0.5 * SQRT(((rFovI_W_L2_S3 - rFovI_W_L2_S1) * (rFovI_W_L2_S3 - rFovI_W_L2_S1)) + ((rFovI_W_L2_S0 - rFovI_W_L2_S2) * (rFovI_W_L2_S0 - rFovI_W_L2_S2)));
IF ABS((rFovI_W_L2_S0 - rFovI_W_L2_S2)) > 1.0E-6 THEN
    IF (rFovI_W_L2_S0 - rFovI_W_L2_S2) > 0.0 THEN
        rPhi_W_L2_rad := ATAN((rFovI_W_L2_S3 - rFovI_W_L2_S1) / (rFovI_W_L2_S0 - rFovI_W_L2_S2));
    ELSIF (rFovI_W_L2_S3 - rFovI_W_L2_S1) >= 0.0 THEN
        rPhi_W_L2_rad := ATAN((rFovI_W_L2_S3 - rFovI_W_L2_S1) / (rFovI_W_L2_S0 - rFovI_W_L2_S2)) + rMoire_Pi;
    ELSE
        rPhi_W_L2_rad := ATAN((rFovI_W_L2_S3 - rFovI_W_L2_S1) / (rFovI_W_L2_S0 - rFovI_W_L2_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_W_L2_S3 - rFovI_W_L2_S1) > 0.0 THEN
        rPhi_W_L2_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_W_L2_S3 - rFovI_W_L2_S1) < 0.0 THEN
        rPhi_W_L2_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_W_L2_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_W_L2_rad := rPhi_W_L2_rad - (rDlpW_PhaseCalErr_deg * 0.0174532925199);

(* Lambda3 = 3600 [um]: Fringe Modulation M and Quadrant-Safe Wrapped Phase [rad] *)
rMod_W_L3_lsb := 0.5 * SQRT(((rFovI_W_L3_S3 - rFovI_W_L3_S1) * (rFovI_W_L3_S3 - rFovI_W_L3_S1)) + ((rFovI_W_L3_S0 - rFovI_W_L3_S2) * (rFovI_W_L3_S0 - rFovI_W_L3_S2)));
IF ABS((rFovI_W_L3_S0 - rFovI_W_L3_S2)) > 1.0E-6 THEN
    IF (rFovI_W_L3_S0 - rFovI_W_L3_S2) > 0.0 THEN
        rPhi_W_L3_rad := ATAN((rFovI_W_L3_S3 - rFovI_W_L3_S1) / (rFovI_W_L3_S0 - rFovI_W_L3_S2));
    ELSIF (rFovI_W_L3_S3 - rFovI_W_L3_S1) >= 0.0 THEN
        rPhi_W_L3_rad := ATAN((rFovI_W_L3_S3 - rFovI_W_L3_S1) / (rFovI_W_L3_S0 - rFovI_W_L3_S2)) + rMoire_Pi;
    ELSE
        rPhi_W_L3_rad := ATAN((rFovI_W_L3_S3 - rFovI_W_L3_S1) / (rFovI_W_L3_S0 - rFovI_W_L3_S2)) - rMoire_Pi;
    END_IF;
ELSE
    IF (rFovI_W_L3_S3 - rFovI_W_L3_S1) > 0.0 THEN
        rPhi_W_L3_rad := 0.5 * rMoire_Pi;
    ELSIF (rFovI_W_L3_S3 - rFovI_W_L3_S1) < 0.0 THEN
        rPhi_W_L3_rad := -0.5 * rMoire_Pi;
    ELSE
        rPhi_W_L3_rad := 0.0;
    END_IF;
END_IF;
(* Compensate DMD projector thermal grating residual [deg -> rad] *)
rPhi_W_L3_rad := rPhi_W_L3_rad - (rDlpW_PhaseCalErr_deg * 0.0174532925199);

(* Multi-Frequency Hierarchical Temporal Phase Unwrapping for Projector W *)
(* Beat 1-2 (Lambda12 = (400*1200)/(1200-400) = 600 [um]), Beat 2-3 (Lambda23 = (1200*3600)/(3600-1200) = 1800 [um]) *)
rPhi_W_Beat12_rad := rPhi_W_L1_rad - rPhi_W_L2_rad;
IF rPhi_W_Beat12_rad < 0.0 THEN rPhi_W_Beat12_rad := rPhi_W_Beat12_rad + rMoire_TwoPi; END_IF;
rPhi_W_Beat23_rad := rPhi_W_L2_rad - rPhi_W_L3_rad;
IF rPhi_W_Beat23_rad < 0.0 THEN rPhi_W_Beat23_rad := rPhi_W_Beat23_rad + rMoire_TwoPi; END_IF;
(* Unwrap L2 using Beat23 (ratio = 1800/1200 = 1.5) then L1 using unwrapped L2 (ratio = 1200/400 = 3.0) *)
rTmpVal := (1.5 * rPhi_W_Beat23_rad - rPhi_W_L2_rad) / rMoire_TwoPi;
rPhi_W_Unwrap_rad := rPhi_W_L2_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
rTmpVal := (3.0 * rPhi_W_Unwrap_rad - rPhi_W_L1_rad) / rMoire_TwoPi;
rPhi_W_Unwrap_rad := rPhi_W_L1_rad + (INT_TO_LREAL(LREAL_TO_INT(rTmpVal)) * rMoire_TwoPi);
(* Convert unwrapped phase [rad] to directional 3D height [um] *)
rHgt_W_um := rPhi_W_Unwrap_rad * rMoire_Sens_um_rad;

(* Shadow-Free 4-Way Modulation-Weighted Sensor Fusion (Suppresses Tall-Component Occlusion) *)
rTmpSum := rMod_N_L1_lsb + rMod_E_L1_lsb + rMod_S_L1_lsb + rMod_W_L1_lsb;
IF rTmpSum > 1.0 THEN
    rWt_N := rMod_N_L1_lsb / rTmpSum;
    rWt_E := rMod_E_L1_lsb / rTmpSum;
    rWt_S := rMod_S_L1_lsb / rTmpSum;
    rWt_W := rMod_W_L1_lsb / rTmpSum;
ELSE
    rWt_N := 0.25; rWt_E := 0.25; rWt_S := 0.25; rWt_W := 0.25;
END_IF;
rEst_UnwrappedHeight_um := (rWt_N * rHgt_N_um) + (rWt_E * rHgt_E_um) + (rWt_S * rHgt_S_um) + (rWt_W * rHgt_W_um) - x_k_6;

(* ==================================================================================================================== *)
(* PHASE 2C: REAL-TIME 16-ZONE QUADRATIC PCB WARP MODELING & PIEZO Z-STAGE AUTOFOCUS COMPENSATION                       *)
(* Surface Model: z_warp(x,y) = a0 + a1*x + a2*y + a3*x^2 + a4*x*y + a5*y^2  (Normalized FOV coords [-1..+1])         *)
(* ==================================================================================================================== *)
rWarp_MeanZ_um := 0.0; rWarp_MaxZ_um := -1.0E6; rWarp_MinZ_um := 1.0E6;
(* Zone 00 (x_norm=-0.75, y_norm=-0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_00_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.7500) + (rWarp_Coeff_a2 * -0.7500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * 0.5625) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_00_um := rFovWarpZ_Zone00_um - rWarp_FitZ_00_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_00_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_00_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_00_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_00_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_00_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_00_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone00_um);
IF rFovWarpZ_Zone00_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone00_um; END_IF;
IF rFovWarpZ_Zone00_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone00_um; END_IF;
(* Zone 01 (x_norm=-0.25, y_norm=-0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_01_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.2500) + (rWarp_Coeff_a2 * -0.7500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * 0.1875) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_01_um := rFovWarpZ_Zone01_um - rWarp_FitZ_01_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_01_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_01_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_01_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_01_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.1875 * rWarp_ResZ_01_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_01_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone01_um);
IF rFovWarpZ_Zone01_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone01_um; END_IF;
IF rFovWarpZ_Zone01_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone01_um; END_IF;
(* Zone 02 (x_norm=+0.25, y_norm=-0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_02_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.2500) + (rWarp_Coeff_a2 * -0.7500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * -0.1875) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_02_um := rFovWarpZ_Zone02_um - rWarp_FitZ_02_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_02_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_02_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_02_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_02_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.1875 * rWarp_ResZ_02_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_02_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone02_um);
IF rFovWarpZ_Zone02_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone02_um; END_IF;
IF rFovWarpZ_Zone02_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone02_um; END_IF;
(* Zone 03 (x_norm=+0.75, y_norm=-0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_03_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.7500) + (rWarp_Coeff_a2 * -0.7500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * -0.5625) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_03_um := rFovWarpZ_Zone03_um - rWarp_FitZ_03_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_03_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_03_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_03_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_03_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.5625 * rWarp_ResZ_03_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_03_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone03_um);
IF rFovWarpZ_Zone03_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone03_um; END_IF;
IF rFovWarpZ_Zone03_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone03_um; END_IF;
(* Zone 04 (x_norm=-0.75, y_norm=-0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_04_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.7500) + (rWarp_Coeff_a2 * -0.2500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * 0.1875) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_04_um := rFovWarpZ_Zone04_um - rWarp_FitZ_04_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_04_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_04_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_04_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_04_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.1875 * rWarp_ResZ_04_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_04_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone04_um);
IF rFovWarpZ_Zone04_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone04_um; END_IF;
IF rFovWarpZ_Zone04_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone04_um; END_IF;
(* Zone 05 (x_norm=-0.25, y_norm=-0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_05_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.2500) + (rWarp_Coeff_a2 * -0.2500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * 0.0625) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_05_um := rFovWarpZ_Zone05_um - rWarp_FitZ_05_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_05_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_05_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_05_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_05_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_05_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_05_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone05_um);
IF rFovWarpZ_Zone05_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone05_um; END_IF;
IF rFovWarpZ_Zone05_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone05_um; END_IF;
(* Zone 06 (x_norm=+0.25, y_norm=-0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_06_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.2500) + (rWarp_Coeff_a2 * -0.2500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * -0.0625) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_06_um := rFovWarpZ_Zone06_um - rWarp_FitZ_06_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_06_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_06_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_06_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_06_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.0625 * rWarp_ResZ_06_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_06_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone06_um);
IF rFovWarpZ_Zone06_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone06_um; END_IF;
IF rFovWarpZ_Zone06_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone06_um; END_IF;
(* Zone 07 (x_norm=+0.75, y_norm=-0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_07_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.7500) + (rWarp_Coeff_a2 * -0.2500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * -0.1875) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_07_um := rFovWarpZ_Zone07_um - rWarp_FitZ_07_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_07_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_07_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_07_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_07_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.1875 * rWarp_ResZ_07_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_07_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone07_um);
IF rFovWarpZ_Zone07_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone07_um; END_IF;
IF rFovWarpZ_Zone07_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone07_um; END_IF;
(* Zone 08 (x_norm=-0.75, y_norm=+0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_08_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.7500) + (rWarp_Coeff_a2 * 0.2500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * -0.1875) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_08_um := rFovWarpZ_Zone08_um - rWarp_FitZ_08_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_08_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_08_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_08_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_08_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.1875 * rWarp_ResZ_08_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_08_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone08_um);
IF rFovWarpZ_Zone08_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone08_um; END_IF;
IF rFovWarpZ_Zone08_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone08_um; END_IF;
(* Zone 09 (x_norm=-0.25, y_norm=+0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_09_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.2500) + (rWarp_Coeff_a2 * 0.2500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * -0.0625) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_09_um := rFovWarpZ_Zone09_um - rWarp_FitZ_09_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_09_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_09_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_09_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_09_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.0625 * rWarp_ResZ_09_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_09_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone09_um);
IF rFovWarpZ_Zone09_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone09_um; END_IF;
IF rFovWarpZ_Zone09_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone09_um; END_IF;
(* Zone 10 (x_norm=+0.25, y_norm=+0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_10_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.2500) + (rWarp_Coeff_a2 * 0.2500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * 0.0625) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_10_um := rFovWarpZ_Zone10_um - rWarp_FitZ_10_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_10_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_10_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_10_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_10_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_10_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_10_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone10_um);
IF rFovWarpZ_Zone10_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone10_um; END_IF;
IF rFovWarpZ_Zone10_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone10_um; END_IF;
(* Zone 11 (x_norm=+0.75, y_norm=+0.25) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_11_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.7500) + (rWarp_Coeff_a2 * 0.2500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * 0.1875) + (rWarp_Coeff_a5 * 0.0625);
rWarp_ResZ_11_um := rFovWarpZ_Zone11_um - rWarp_FitZ_11_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_11_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_11_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_11_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_11_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.1875 * rWarp_ResZ_11_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_11_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone11_um);
IF rFovWarpZ_Zone11_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone11_um; END_IF;
IF rFovWarpZ_Zone11_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone11_um; END_IF;
(* Zone 12 (x_norm=-0.75, y_norm=+0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_12_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.7500) + (rWarp_Coeff_a2 * 0.7500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * -0.5625) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_12_um := rFovWarpZ_Zone12_um - rWarp_FitZ_12_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_12_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.7500 * rWarp_ResZ_12_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_12_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_12_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.5625 * rWarp_ResZ_12_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_12_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone12_um);
IF rFovWarpZ_Zone12_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone12_um; END_IF;
IF rFovWarpZ_Zone12_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone12_um; END_IF;
(* Zone 13 (x_norm=-0.25, y_norm=+0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_13_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.2500) + (rWarp_Coeff_a2 * 0.7500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * -0.1875) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_13_um := rFovWarpZ_Zone13_um - rWarp_FitZ_13_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_13_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * -0.2500 * rWarp_ResZ_13_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_13_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_13_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * -0.1875 * rWarp_ResZ_13_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_13_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone13_um);
IF rFovWarpZ_Zone13_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone13_um; END_IF;
IF rFovWarpZ_Zone13_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone13_um; END_IF;
(* Zone 14 (x_norm=+0.25, y_norm=+0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_14_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.2500) + (rWarp_Coeff_a2 * 0.7500) + (rWarp_Coeff_a3 * 0.0625) + (rWarp_Coeff_a4 * 0.1875) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_14_um := rFovWarpZ_Zone14_um - rWarp_FitZ_14_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_14_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.2500 * rWarp_ResZ_14_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_14_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.0625 * rWarp_ResZ_14_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.1875 * rWarp_ResZ_14_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_14_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone14_um);
IF rFovWarpZ_Zone14_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone14_um; END_IF;
IF rFovWarpZ_Zone14_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone14_um; END_IF;
(* Zone 15 (x_norm=+0.75, y_norm=+0.75) Warp Fit & Recursive Gradient Descent Coefficient Update *)
rWarp_FitZ_15_um := rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.7500) + (rWarp_Coeff_a2 * 0.7500) + (rWarp_Coeff_a3 * 0.5625) + (rWarp_Coeff_a4 * 0.5625) + (rWarp_Coeff_a5 * 0.5625);
rWarp_ResZ_15_um := rFovWarpZ_Zone15_um - rWarp_FitZ_15_um;
rWarp_Coeff_a0 := rWarp_Coeff_a0 + (rWarp_LearnRate * 0.0625 * rWarp_ResZ_15_um);
rWarp_Coeff_a1 := rWarp_Coeff_a1 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_15_um);
rWarp_Coeff_a2 := rWarp_Coeff_a2 + (rWarp_LearnRate * 0.0625 * 0.7500 * rWarp_ResZ_15_um);
rWarp_Coeff_a3 := rWarp_Coeff_a3 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_15_um);
rWarp_Coeff_a4 := rWarp_Coeff_a4 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_15_um);
rWarp_Coeff_a5 := rWarp_Coeff_a5 + (rWarp_LearnRate * 0.0625 * 0.5625 * rWarp_ResZ_15_um);
rWarp_MeanZ_um := rWarp_MeanZ_um + (0.0625 * rFovWarpZ_Zone15_um);
IF rFovWarpZ_Zone15_um > rWarp_MaxZ_um THEN rWarp_MaxZ_um := rFovWarpZ_Zone15_um; END_IF;
IF rFovWarpZ_Zone15_um < rWarp_MinZ_um THEN rWarp_MinZ_um := rFovWarpZ_Zone15_um; END_IF;

rEst_PcbWarpMax_um := rWarp_MaxZ_um - rWarp_MinZ_um;
(* Local FOV center tilt [mrad] over 60 [mm] FOV half-span = 30 [mm] *)
rEst_PcbTiltX_mrad := rWarp_Coeff_a1 / 30.0;
rEst_PcbTiltY_mrad := rWarp_Coeff_a2 / 30.0;
rWarp_CenterComp_um := rWarp_Coeff_a0 + x_k_6; (* Dynamic Z-focus plane compensation [um] *)

(* ==================================================================================================================== *)
(* PHASE 2D: 24-CLUSTER SOLDER PASTE DEPOSIT OBSERVER & CLOSED-LOOP SMT SCREEN PRINTER CONTROLLER                       *)
(* ==================================================================================================================== *)
rEst_PasteMeanVol_pct := 0.0; rEst_PasteMeanArea_pct := 0.0; rEst_PasteMeanHgt_um := 0.0;
rEst_PasteMeanOffX_um := 0.0; rEst_PasteMeanOffY_um := 0.0;
rTmpVal := -1.0E6; rTmpSum := 1.0E6; (* Min/Max tracker for coplanarity *)
iDefect_BridgingCnt := 0; iDefect_InsufficientCnt := 0; iDefect_ExcessCnt := 0; iDefect_MissingCnt := 0; iDefect_ShiftCnt := 0;

(* Pad Cluster 00: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad00_CompHgt_um := rPad00_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad00_VolPct := (rPad00_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad00_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad00_AreaPct := (rPad00_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad00_AreaPct := 100.0;
END_IF;
iPad00_DefectCode := 0;
IF rPad00_BridgeGap_um < rMin_BridgeGap_um THEN iPad00_DefectCode := iPad00_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad00_VolPct < 15.0 THEN
    iPad00_DefectCode := iPad00_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad00_VolPct < 50.0 THEN
    iPad00_DefectCode := iPad00_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad00_VolPct > 150.0 THEN
    iPad00_DefectCode := iPad00_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad00_RawOffX_um) > 35.0) OR (ABS(rPad00_RawOffY_um) > 35.0) THEN
    iPad00_DefectCode := iPad00_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad00_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad00_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad00_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad00_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad00_RawOffY_um / 24.0);
IF rPad00_CompHgt_um > rTmpVal THEN rTmpVal := rPad00_CompHgt_um; END_IF;
IF rPad00_CompHgt_um < rTmpSum THEN rTmpSum := rPad00_CompHgt_um; END_IF;

(* Pad Cluster 01: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad01_CompHgt_um := rPad01_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad01_VolPct := (rPad01_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad01_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad01_AreaPct := (rPad01_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad01_AreaPct := 100.0;
END_IF;
iPad01_DefectCode := 0;
IF rPad01_BridgeGap_um < rMin_BridgeGap_um THEN iPad01_DefectCode := iPad01_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad01_VolPct < 15.0 THEN
    iPad01_DefectCode := iPad01_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad01_VolPct < 50.0 THEN
    iPad01_DefectCode := iPad01_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad01_VolPct > 150.0 THEN
    iPad01_DefectCode := iPad01_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad01_RawOffX_um) > 35.0) OR (ABS(rPad01_RawOffY_um) > 35.0) THEN
    iPad01_DefectCode := iPad01_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad01_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad01_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad01_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad01_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad01_RawOffY_um / 24.0);
IF rPad01_CompHgt_um > rTmpVal THEN rTmpVal := rPad01_CompHgt_um; END_IF;
IF rPad01_CompHgt_um < rTmpSum THEN rTmpSum := rPad01_CompHgt_um; END_IF;

(* Pad Cluster 02: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad02_CompHgt_um := rPad02_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad02_VolPct := (rPad02_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad02_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad02_AreaPct := (rPad02_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad02_AreaPct := 100.0;
END_IF;
iPad02_DefectCode := 0;
IF rPad02_BridgeGap_um < rMin_BridgeGap_um THEN iPad02_DefectCode := iPad02_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad02_VolPct < 15.0 THEN
    iPad02_DefectCode := iPad02_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad02_VolPct < 50.0 THEN
    iPad02_DefectCode := iPad02_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad02_VolPct > 150.0 THEN
    iPad02_DefectCode := iPad02_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad02_RawOffX_um) > 35.0) OR (ABS(rPad02_RawOffY_um) > 35.0) THEN
    iPad02_DefectCode := iPad02_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad02_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad02_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad02_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad02_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad02_RawOffY_um / 24.0);
IF rPad02_CompHgt_um > rTmpVal THEN rTmpVal := rPad02_CompHgt_um; END_IF;
IF rPad02_CompHgt_um < rTmpSum THEN rTmpSum := rPad02_CompHgt_um; END_IF;

(* Pad Cluster 03: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad03_CompHgt_um := rPad03_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad03_VolPct := (rPad03_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad03_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad03_AreaPct := (rPad03_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad03_AreaPct := 100.0;
END_IF;
iPad03_DefectCode := 0;
IF rPad03_BridgeGap_um < rMin_BridgeGap_um THEN iPad03_DefectCode := iPad03_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad03_VolPct < 15.0 THEN
    iPad03_DefectCode := iPad03_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad03_VolPct < 50.0 THEN
    iPad03_DefectCode := iPad03_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad03_VolPct > 150.0 THEN
    iPad03_DefectCode := iPad03_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad03_RawOffX_um) > 35.0) OR (ABS(rPad03_RawOffY_um) > 35.0) THEN
    iPad03_DefectCode := iPad03_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad03_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad03_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad03_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad03_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad03_RawOffY_um / 24.0);
IF rPad03_CompHgt_um > rTmpVal THEN rTmpVal := rPad03_CompHgt_um; END_IF;
IF rPad03_CompHgt_um < rTmpSum THEN rTmpSum := rPad03_CompHgt_um; END_IF;

(* Pad Cluster 04: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad04_CompHgt_um := rPad04_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad04_VolPct := (rPad04_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad04_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad04_AreaPct := (rPad04_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad04_AreaPct := 100.0;
END_IF;
iPad04_DefectCode := 0;
IF rPad04_BridgeGap_um < rMin_BridgeGap_um THEN iPad04_DefectCode := iPad04_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad04_VolPct < 15.0 THEN
    iPad04_DefectCode := iPad04_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad04_VolPct < 50.0 THEN
    iPad04_DefectCode := iPad04_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad04_VolPct > 150.0 THEN
    iPad04_DefectCode := iPad04_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad04_RawOffX_um) > 35.0) OR (ABS(rPad04_RawOffY_um) > 35.0) THEN
    iPad04_DefectCode := iPad04_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad04_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad04_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad04_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad04_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad04_RawOffY_um / 24.0);
IF rPad04_CompHgt_um > rTmpVal THEN rTmpVal := rPad04_CompHgt_um; END_IF;
IF rPad04_CompHgt_um < rTmpSum THEN rTmpSum := rPad04_CompHgt_um; END_IF;

(* Pad Cluster 05: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad05_CompHgt_um := rPad05_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * -0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad05_VolPct := (rPad05_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad05_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad05_AreaPct := (rPad05_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad05_AreaPct := 100.0;
END_IF;
iPad05_DefectCode := 0;
IF rPad05_BridgeGap_um < rMin_BridgeGap_um THEN iPad05_DefectCode := iPad05_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad05_VolPct < 15.0 THEN
    iPad05_DefectCode := iPad05_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad05_VolPct < 50.0 THEN
    iPad05_DefectCode := iPad05_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad05_VolPct > 150.0 THEN
    iPad05_DefectCode := iPad05_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad05_RawOffX_um) > 35.0) OR (ABS(rPad05_RawOffY_um) > 35.0) THEN
    iPad05_DefectCode := iPad05_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad05_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad05_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad05_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad05_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad05_RawOffY_um / 24.0);
IF rPad05_CompHgt_um > rTmpVal THEN rTmpVal := rPad05_CompHgt_um; END_IF;
IF rPad05_CompHgt_um < rTmpSum THEN rTmpSum := rPad05_CompHgt_um; END_IF;

(* Pad Cluster 06: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad06_CompHgt_um := rPad06_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad06_VolPct := (rPad06_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad06_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad06_AreaPct := (rPad06_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad06_AreaPct := 100.0;
END_IF;
iPad06_DefectCode := 0;
IF rPad06_BridgeGap_um < rMin_BridgeGap_um THEN iPad06_DefectCode := iPad06_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad06_VolPct < 15.0 THEN
    iPad06_DefectCode := iPad06_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad06_VolPct < 50.0 THEN
    iPad06_DefectCode := iPad06_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad06_VolPct > 150.0 THEN
    iPad06_DefectCode := iPad06_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad06_RawOffX_um) > 35.0) OR (ABS(rPad06_RawOffY_um) > 35.0) THEN
    iPad06_DefectCode := iPad06_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad06_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad06_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad06_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad06_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad06_RawOffY_um / 24.0);
IF rPad06_CompHgt_um > rTmpVal THEN rTmpVal := rPad06_CompHgt_um; END_IF;
IF rPad06_CompHgt_um < rTmpSum THEN rTmpSum := rPad06_CompHgt_um; END_IF;

(* Pad Cluster 07: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad07_CompHgt_um := rPad07_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad07_VolPct := (rPad07_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad07_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad07_AreaPct := (rPad07_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad07_AreaPct := 100.0;
END_IF;
iPad07_DefectCode := 0;
IF rPad07_BridgeGap_um < rMin_BridgeGap_um THEN iPad07_DefectCode := iPad07_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad07_VolPct < 15.0 THEN
    iPad07_DefectCode := iPad07_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad07_VolPct < 50.0 THEN
    iPad07_DefectCode := iPad07_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad07_VolPct > 150.0 THEN
    iPad07_DefectCode := iPad07_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad07_RawOffX_um) > 35.0) OR (ABS(rPad07_RawOffY_um) > 35.0) THEN
    iPad07_DefectCode := iPad07_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad07_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad07_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad07_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad07_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad07_RawOffY_um / 24.0);
IF rPad07_CompHgt_um > rTmpVal THEN rTmpVal := rPad07_CompHgt_um; END_IF;
IF rPad07_CompHgt_um < rTmpSum THEN rTmpSum := rPad07_CompHgt_um; END_IF;

(* Pad Cluster 08: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad08_CompHgt_um := rPad08_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad08_VolPct := (rPad08_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad08_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad08_AreaPct := (rPad08_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad08_AreaPct := 100.0;
END_IF;
iPad08_DefectCode := 0;
IF rPad08_BridgeGap_um < rMin_BridgeGap_um THEN iPad08_DefectCode := iPad08_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad08_VolPct < 15.0 THEN
    iPad08_DefectCode := iPad08_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad08_VolPct < 50.0 THEN
    iPad08_DefectCode := iPad08_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad08_VolPct > 150.0 THEN
    iPad08_DefectCode := iPad08_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad08_RawOffX_um) > 35.0) OR (ABS(rPad08_RawOffY_um) > 35.0) THEN
    iPad08_DefectCode := iPad08_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad08_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad08_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad08_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad08_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad08_RawOffY_um / 24.0);
IF rPad08_CompHgt_um > rTmpVal THEN rTmpVal := rPad08_CompHgt_um; END_IF;
IF rPad08_CompHgt_um < rTmpSum THEN rTmpSum := rPad08_CompHgt_um; END_IF;

(* Pad Cluster 09: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad09_CompHgt_um := rPad09_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad09_VolPct := (rPad09_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad09_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad09_AreaPct := (rPad09_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad09_AreaPct := 100.0;
END_IF;
iPad09_DefectCode := 0;
IF rPad09_BridgeGap_um < rMin_BridgeGap_um THEN iPad09_DefectCode := iPad09_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad09_VolPct < 15.0 THEN
    iPad09_DefectCode := iPad09_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad09_VolPct < 50.0 THEN
    iPad09_DefectCode := iPad09_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad09_VolPct > 150.0 THEN
    iPad09_DefectCode := iPad09_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad09_RawOffX_um) > 35.0) OR (ABS(rPad09_RawOffY_um) > 35.0) THEN
    iPad09_DefectCode := iPad09_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad09_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad09_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad09_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad09_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad09_RawOffY_um / 24.0);
IF rPad09_CompHgt_um > rTmpVal THEN rTmpVal := rPad09_CompHgt_um; END_IF;
IF rPad09_CompHgt_um < rTmpSum THEN rTmpSum := rPad09_CompHgt_um; END_IF;

(* Pad Cluster 10: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad10_CompHgt_um := rPad10_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad10_VolPct := (rPad10_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad10_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad10_AreaPct := (rPad10_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad10_AreaPct := 100.0;
END_IF;
iPad10_DefectCode := 0;
IF rPad10_BridgeGap_um < rMin_BridgeGap_um THEN iPad10_DefectCode := iPad10_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad10_VolPct < 15.0 THEN
    iPad10_DefectCode := iPad10_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad10_VolPct < 50.0 THEN
    iPad10_DefectCode := iPad10_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad10_VolPct > 150.0 THEN
    iPad10_DefectCode := iPad10_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad10_RawOffX_um) > 35.0) OR (ABS(rPad10_RawOffY_um) > 35.0) THEN
    iPad10_DefectCode := iPad10_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad10_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad10_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad10_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad10_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad10_RawOffY_um / 24.0);
IF rPad10_CompHgt_um > rTmpVal THEN rTmpVal := rPad10_CompHgt_um; END_IF;
IF rPad10_CompHgt_um < rTmpSum THEN rTmpSum := rPad10_CompHgt_um; END_IF;

(* Pad Cluster 11: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad11_CompHgt_um := rPad11_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * -0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad11_VolPct := (rPad11_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad11_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad11_AreaPct := (rPad11_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad11_AreaPct := 100.0;
END_IF;
iPad11_DefectCode := 0;
IF rPad11_BridgeGap_um < rMin_BridgeGap_um THEN iPad11_DefectCode := iPad11_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad11_VolPct < 15.0 THEN
    iPad11_DefectCode := iPad11_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad11_VolPct < 50.0 THEN
    iPad11_DefectCode := iPad11_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad11_VolPct > 150.0 THEN
    iPad11_DefectCode := iPad11_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad11_RawOffX_um) > 35.0) OR (ABS(rPad11_RawOffY_um) > 35.0) THEN
    iPad11_DefectCode := iPad11_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad11_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad11_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad11_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad11_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad11_RawOffY_um / 24.0);
IF rPad11_CompHgt_um > rTmpVal THEN rTmpVal := rPad11_CompHgt_um; END_IF;
IF rPad11_CompHgt_um < rTmpSum THEN rTmpSum := rPad11_CompHgt_um; END_IF;

(* Pad Cluster 12: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad12_CompHgt_um := rPad12_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad12_VolPct := (rPad12_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad12_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad12_AreaPct := (rPad12_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad12_AreaPct := 100.0;
END_IF;
iPad12_DefectCode := 0;
IF rPad12_BridgeGap_um < rMin_BridgeGap_um THEN iPad12_DefectCode := iPad12_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad12_VolPct < 15.0 THEN
    iPad12_DefectCode := iPad12_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad12_VolPct < 50.0 THEN
    iPad12_DefectCode := iPad12_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad12_VolPct > 150.0 THEN
    iPad12_DefectCode := iPad12_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad12_RawOffX_um) > 35.0) OR (ABS(rPad12_RawOffY_um) > 35.0) THEN
    iPad12_DefectCode := iPad12_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad12_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad12_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad12_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad12_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad12_RawOffY_um / 24.0);
IF rPad12_CompHgt_um > rTmpVal THEN rTmpVal := rPad12_CompHgt_um; END_IF;
IF rPad12_CompHgt_um < rTmpSum THEN rTmpSum := rPad12_CompHgt_um; END_IF;

(* Pad Cluster 13: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad13_CompHgt_um := rPad13_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad13_VolPct := (rPad13_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad13_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad13_AreaPct := (rPad13_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad13_AreaPct := 100.0;
END_IF;
iPad13_DefectCode := 0;
IF rPad13_BridgeGap_um < rMin_BridgeGap_um THEN iPad13_DefectCode := iPad13_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad13_VolPct < 15.0 THEN
    iPad13_DefectCode := iPad13_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad13_VolPct < 50.0 THEN
    iPad13_DefectCode := iPad13_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad13_VolPct > 150.0 THEN
    iPad13_DefectCode := iPad13_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad13_RawOffX_um) > 35.0) OR (ABS(rPad13_RawOffY_um) > 35.0) THEN
    iPad13_DefectCode := iPad13_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad13_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad13_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad13_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad13_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad13_RawOffY_um / 24.0);
IF rPad13_CompHgt_um > rTmpVal THEN rTmpVal := rPad13_CompHgt_um; END_IF;
IF rPad13_CompHgt_um < rTmpSum THEN rTmpSum := rPad13_CompHgt_um; END_IF;

(* Pad Cluster 14: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad14_CompHgt_um := rPad14_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad14_VolPct := (rPad14_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad14_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad14_AreaPct := (rPad14_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad14_AreaPct := 100.0;
END_IF;
iPad14_DefectCode := 0;
IF rPad14_BridgeGap_um < rMin_BridgeGap_um THEN iPad14_DefectCode := iPad14_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad14_VolPct < 15.0 THEN
    iPad14_DefectCode := iPad14_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad14_VolPct < 50.0 THEN
    iPad14_DefectCode := iPad14_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad14_VolPct > 150.0 THEN
    iPad14_DefectCode := iPad14_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad14_RawOffX_um) > 35.0) OR (ABS(rPad14_RawOffY_um) > 35.0) THEN
    iPad14_DefectCode := iPad14_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad14_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad14_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad14_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad14_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad14_RawOffY_um / 24.0);
IF rPad14_CompHgt_um > rTmpVal THEN rTmpVal := rPad14_CompHgt_um; END_IF;
IF rPad14_CompHgt_um < rTmpSum THEN rTmpSum := rPad14_CompHgt_um; END_IF;

(* Pad Cluster 15: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad15_CompHgt_um := rPad15_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad15_VolPct := (rPad15_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad15_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad15_AreaPct := (rPad15_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad15_AreaPct := 100.0;
END_IF;
iPad15_DefectCode := 0;
IF rPad15_BridgeGap_um < rMin_BridgeGap_um THEN iPad15_DefectCode := iPad15_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad15_VolPct < 15.0 THEN
    iPad15_DefectCode := iPad15_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad15_VolPct < 50.0 THEN
    iPad15_DefectCode := iPad15_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad15_VolPct > 150.0 THEN
    iPad15_DefectCode := iPad15_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad15_RawOffX_um) > 35.0) OR (ABS(rPad15_RawOffY_um) > 35.0) THEN
    iPad15_DefectCode := iPad15_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad15_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad15_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad15_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad15_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad15_RawOffY_um / 24.0);
IF rPad15_CompHgt_um > rTmpVal THEN rTmpVal := rPad15_CompHgt_um; END_IF;
IF rPad15_CompHgt_um < rTmpSum THEN rTmpSum := rPad15_CompHgt_um; END_IF;

(* Pad Cluster 16: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad16_CompHgt_um := rPad16_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad16_VolPct := (rPad16_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad16_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad16_AreaPct := (rPad16_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad16_AreaPct := 100.0;
END_IF;
iPad16_DefectCode := 0;
IF rPad16_BridgeGap_um < rMin_BridgeGap_um THEN iPad16_DefectCode := iPad16_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad16_VolPct < 15.0 THEN
    iPad16_DefectCode := iPad16_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad16_VolPct < 50.0 THEN
    iPad16_DefectCode := iPad16_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad16_VolPct > 150.0 THEN
    iPad16_DefectCode := iPad16_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad16_RawOffX_um) > 35.0) OR (ABS(rPad16_RawOffY_um) > 35.0) THEN
    iPad16_DefectCode := iPad16_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad16_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad16_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad16_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad16_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad16_RawOffY_um / 24.0);
IF rPad16_CompHgt_um > rTmpVal THEN rTmpVal := rPad16_CompHgt_um; END_IF;
IF rPad16_CompHgt_um < rTmpSum THEN rTmpSum := rPad16_CompHgt_um; END_IF;

(* Pad Cluster 17: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad17_CompHgt_um := rPad17_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * 0.250));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad17_VolPct := (rPad17_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad17_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad17_AreaPct := (rPad17_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad17_AreaPct := 100.0;
END_IF;
iPad17_DefectCode := 0;
IF rPad17_BridgeGap_um < rMin_BridgeGap_um THEN iPad17_DefectCode := iPad17_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad17_VolPct < 15.0 THEN
    iPad17_DefectCode := iPad17_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad17_VolPct < 50.0 THEN
    iPad17_DefectCode := iPad17_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad17_VolPct > 150.0 THEN
    iPad17_DefectCode := iPad17_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad17_RawOffX_um) > 35.0) OR (ABS(rPad17_RawOffY_um) > 35.0) THEN
    iPad17_DefectCode := iPad17_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad17_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad17_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad17_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad17_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad17_RawOffY_um / 24.0);
IF rPad17_CompHgt_um > rTmpVal THEN rTmpVal := rPad17_CompHgt_um; END_IF;
IF rPad17_CompHgt_um < rTmpSum THEN rTmpSum := rPad17_CompHgt_um; END_IF;

(* Pad Cluster 18: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad18_CompHgt_um := rPad18_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad18_VolPct := (rPad18_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad18_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad18_AreaPct := (rPad18_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad18_AreaPct := 100.0;
END_IF;
iPad18_DefectCode := 0;
IF rPad18_BridgeGap_um < rMin_BridgeGap_um THEN iPad18_DefectCode := iPad18_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad18_VolPct < 15.0 THEN
    iPad18_DefectCode := iPad18_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad18_VolPct < 50.0 THEN
    iPad18_DefectCode := iPad18_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad18_VolPct > 150.0 THEN
    iPad18_DefectCode := iPad18_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad18_RawOffX_um) > 35.0) OR (ABS(rPad18_RawOffY_um) > 35.0) THEN
    iPad18_DefectCode := iPad18_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad18_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad18_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad18_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad18_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad18_RawOffY_um / 24.0);
IF rPad18_CompHgt_um > rTmpVal THEN rTmpVal := rPad18_CompHgt_um; END_IF;
IF rPad18_CompHgt_um < rTmpSum THEN rTmpSum := rPad18_CompHgt_um; END_IF;

(* Pad Cluster 19: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad19_CompHgt_um := rPad19_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad19_VolPct := (rPad19_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad19_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad19_AreaPct := (rPad19_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad19_AreaPct := 100.0;
END_IF;
iPad19_DefectCode := 0;
IF rPad19_BridgeGap_um < rMin_BridgeGap_um THEN iPad19_DefectCode := iPad19_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad19_VolPct < 15.0 THEN
    iPad19_DefectCode := iPad19_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad19_VolPct < 50.0 THEN
    iPad19_DefectCode := iPad19_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad19_VolPct > 150.0 THEN
    iPad19_DefectCode := iPad19_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad19_RawOffX_um) > 35.0) OR (ABS(rPad19_RawOffY_um) > 35.0) THEN
    iPad19_DefectCode := iPad19_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad19_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad19_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad19_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad19_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad19_RawOffY_um / 24.0);
IF rPad19_CompHgt_um > rTmpVal THEN rTmpVal := rPad19_CompHgt_um; END_IF;
IF rPad19_CompHgt_um < rTmpSum THEN rTmpSum := rPad19_CompHgt_um; END_IF;

(* Pad Cluster 20: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad20_CompHgt_um := rPad20_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.750) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad20_VolPct := (rPad20_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad20_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad20_AreaPct := (rPad20_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad20_AreaPct := 100.0;
END_IF;
iPad20_DefectCode := 0;
IF rPad20_BridgeGap_um < rMin_BridgeGap_um THEN iPad20_DefectCode := iPad20_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad20_VolPct < 15.0 THEN
    iPad20_DefectCode := iPad20_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad20_VolPct < 50.0 THEN
    iPad20_DefectCode := iPad20_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad20_VolPct > 150.0 THEN
    iPad20_DefectCode := iPad20_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad20_RawOffX_um) > 35.0) OR (ABS(rPad20_RawOffY_um) > 35.0) THEN
    iPad20_DefectCode := iPad20_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad20_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad20_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad20_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad20_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad20_RawOffY_um / 24.0);
IF rPad20_CompHgt_um > rTmpVal THEN rTmpVal := rPad20_CompHgt_um; END_IF;
IF rPad20_CompHgt_um < rTmpSum THEN rTmpSum := rPad20_CompHgt_um; END_IF;

(* Pad Cluster 21: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad21_CompHgt_um := rPad21_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * -0.250) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad21_VolPct := (rPad21_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad21_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad21_AreaPct := (rPad21_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad21_AreaPct := 100.0;
END_IF;
iPad21_DefectCode := 0;
IF rPad21_BridgeGap_um < rMin_BridgeGap_um THEN iPad21_DefectCode := iPad21_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad21_VolPct < 15.0 THEN
    iPad21_DefectCode := iPad21_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad21_VolPct < 50.0 THEN
    iPad21_DefectCode := iPad21_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad21_VolPct > 150.0 THEN
    iPad21_DefectCode := iPad21_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad21_RawOffX_um) > 35.0) OR (ABS(rPad21_RawOffY_um) > 35.0) THEN
    iPad21_DefectCode := iPad21_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad21_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad21_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad21_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad21_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad21_RawOffY_um / 24.0);
IF rPad21_CompHgt_um > rTmpVal THEN rTmpVal := rPad21_CompHgt_um; END_IF;
IF rPad21_CompHgt_um < rTmpSum THEN rTmpSum := rPad21_CompHgt_um; END_IF;

(* Pad Cluster 22: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad22_CompHgt_um := rPad22_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.250) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad22_VolPct := (rPad22_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad22_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad22_AreaPct := (rPad22_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad22_AreaPct := 100.0;
END_IF;
iPad22_DefectCode := 0;
IF rPad22_BridgeGap_um < rMin_BridgeGap_um THEN iPad22_DefectCode := iPad22_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad22_VolPct < 15.0 THEN
    iPad22_DefectCode := iPad22_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad22_VolPct < 50.0 THEN
    iPad22_DefectCode := iPad22_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad22_VolPct > 150.0 THEN
    iPad22_DefectCode := iPad22_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad22_RawOffX_um) > 35.0) OR (ABS(rPad22_RawOffY_um) > 35.0) THEN
    iPad22_DefectCode := iPad22_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad22_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad22_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad22_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad22_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad22_RawOffY_um / 24.0);
IF rPad22_CompHgt_um > rTmpVal THEN rTmpVal := rPad22_CompHgt_um; END_IF;
IF rPad22_CompHgt_um < rTmpSum THEN rTmpSum := rPad22_CompHgt_um; END_IF;

(* Pad Cluster 23: Warp-Compensated Height [um], Normalized Vol [%], Area [%], Defect Flags *)
rPad23_CompHgt_um := rPad23_RawHeight_um - (rWarp_Coeff_a0 + (rWarp_Coeff_a1 * 0.750) + (rWarp_Coeff_a2 * 0.750));
IF rNominal_PasteVol_mm3 > 1.0E-6 THEN
    rPad23_VolPct := (rPad23_RawVol_mm3 / rNominal_PasteVol_mm3) * 100.0;
ELSE
    rPad23_VolPct := 100.0;
END_IF;
IF rNominal_PasteArea_mm2 > 1.0E-6 THEN
    rPad23_AreaPct := (rPad23_RawArea_mm2 / rNominal_PasteArea_mm2) * 100.0;
ELSE
    rPad23_AreaPct := 100.0;
END_IF;
iPad23_DefectCode := 0;
IF rPad23_BridgeGap_um < rMin_BridgeGap_um THEN iPad23_DefectCode := iPad23_DefectCode + 1; iDefect_BridgingCnt := iDefect_BridgingCnt + 1; END_IF;
IF rPad23_VolPct < 15.0 THEN
    iPad23_DefectCode := iPad23_DefectCode + 2; iDefect_MissingCnt := iDefect_MissingCnt + 1;
ELSIF rPad23_VolPct < 50.0 THEN
    iPad23_DefectCode := iPad23_DefectCode + 4; iDefect_InsufficientCnt := iDefect_InsufficientCnt + 1;
ELSIF rPad23_VolPct > 150.0 THEN
    iPad23_DefectCode := iPad23_DefectCode + 8; iDefect_ExcessCnt := iDefect_ExcessCnt + 1;
END_IF;
IF (ABS(rPad23_RawOffX_um) > 35.0) OR (ABS(rPad23_RawOffY_um) > 35.0) THEN
    iPad23_DefectCode := iPad23_DefectCode + 16; iDefect_ShiftCnt := iDefect_ShiftCnt + 1;
END_IF;
rEst_PasteMeanVol_pct  := rEst_PasteMeanVol_pct  + (rPad23_VolPct / 24.0);
rEst_PasteMeanArea_pct := rEst_PasteMeanArea_pct + (rPad23_AreaPct / 24.0);
rEst_PasteMeanHgt_um   := rEst_PasteMeanHgt_um   + (rPad23_CompHgt_um / 24.0);
rEst_PasteMeanOffX_um  := rEst_PasteMeanOffX_um  + (rPad23_RawOffX_um / 24.0);
rEst_PasteMeanOffY_um  := rEst_PasteMeanOffY_um  + (rPad23_RawOffY_um / 24.0);
IF rPad23_CompHgt_um > rTmpVal THEN rTmpVal := rPad23_CompHgt_um; END_IF;
IF rPad23_CompHgt_um < rTmpSum THEN rTmpSum := rPad23_CompHgt_um; END_IF;

rEst_PasteCoplanarity_um := rTmpVal - rTmpSum;

(* --- Closed-Loop SMT Screen Printer EWMA Feedback Controller (IPC-CFX / SECS-GEM) --- *)
IF bPrinter_Online AND NOT bDryRunMode AND NOT bCalibMoireMode THEN
    rPrinter_EWMA_X_um := (rPrinter_EWMA_Alpha * rEst_PasteMeanOffX_um) + ((1.0 - rPrinter_EWMA_Alpha) * rPrinter_EWMA_X_um);
    rPrinter_EWMA_Y_um := (rPrinter_EWMA_Alpha * rEst_PasteMeanOffY_um) + ((1.0 - rPrinter_EWMA_Alpha) * rPrinter_EWMA_Y_um);
    rPrinter_EWMA_Vol_pct := (rPrinter_EWMA_Alpha * rEst_PasteMeanVol_pct) + ((1.0 - rPrinter_EWMA_Alpha) * rPrinter_EWMA_Vol_pct);
    (* Estimate rotational stencil skew [mrad] from corner pad clusters 00 vs 23 across 120 [mm] span *)
    rPrinter_EWMA_Theta_mrad := (rPrinter_EWMA_Alpha * ((rPad23_RawOffY_um - rPad00_RawOffY_um) / 120.0)) + ((1.0 - rPrinter_EWMA_Alpha) * rPrinter_EWMA_Theta_mrad);
    (* Damped negative feedback gain K_p = -0.65 with deadband & saturation clamp *)
    IF ABS(rPrinter_EWMA_X_um) > 4.0 THEN rCmd_PrinterCorrX_um := -0.65 * rPrinter_EWMA_X_um; ELSE rCmd_PrinterCorrX_um := 0.0; END_IF;
    IF ABS(rPrinter_EWMA_Y_um) > 4.0 THEN rCmd_PrinterCorrY_um := -0.65 * rPrinter_EWMA_Y_um; ELSE rCmd_PrinterCorrY_um := 0.0; END_IF;
    IF ABS(rPrinter_EWMA_Theta_mrad) > 0.05 THEN rCmd_PrinterCorrTheta_mrad := -0.60 * rPrinter_EWMA_Theta_mrad; ELSE rCmd_PrinterCorrTheta_mrad := 0.0; END_IF;
    IF rCmd_PrinterCorrX_um > 120.0 THEN rCmd_PrinterCorrX_um := 120.0; ELSIF rCmd_PrinterCorrX_um < -120.0 THEN rCmd_PrinterCorrX_um := -120.0; END_IF;
    IF rCmd_PrinterCorrY_um > 120.0 THEN rCmd_PrinterCorrY_um := 120.0; ELSIF rCmd_PrinterCorrY_um < -120.0 THEN rCmd_PrinterCorrY_um := -120.0; END_IF;
    (* Squeegee force trim [N] and speed trim [mm/s] to stabilize mean volume around 100 [%] *)
    rCmd_PrinterSqForceTrim_N := (100.0 - rPrinter_EWMA_Vol_pct) * 0.45;
    IF rCmd_PrinterSqForceTrim_N > 15.0 THEN rCmd_PrinterSqForceTrim_N := 15.0; ELSIF rCmd_PrinterSqForceTrim_N < -15.0 THEN rCmd_PrinterSqForceTrim_N := -15.0; END_IF;
    rCmd_PrinterSpdTrim_mm_s := (rPrinter_EWMA_Vol_pct - 100.0) * 0.35;
    IF rCmd_PrinterSpdTrim_mm_s > 12.0 THEN rCmd_PrinterSpdTrim_mm_s := 12.0; ELSIF rCmd_PrinterSpdTrim_mm_s < -12.0 THEN rCmd_PrinterSpdTrim_mm_s := -12.0; END_IF;
    bCmd_PrinterTriggerWipe := (iDefect_BridgingCnt >= 2) OR (iPrinter_BoardsSinceWipe >= 25);
    bCmd_PrinterLineHold := (iPrinter_ConsecFailBoards >= 3) OR (iDefect_BridgingCnt >= 5);
    bPrinter_CorrValid := TRUE;
ELSE
    rCmd_PrinterCorrX_um := 0.0; rCmd_PrinterCorrY_um := 0.0; rCmd_PrinterCorrTheta_mrad := 0.0;
    rCmd_PrinterSqForceTrim_N := 0.0; rCmd_PrinterSpdTrim_mm_s := 0.0;
    bCmd_PrinterTriggerWipe := FALSE; bCmd_PrinterLineHold := FALSE; bPrinter_CorrValid := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 3: UNROLLED RECEDING-HORIZON MPC OPTIMIZATION (N = 8 STEPS, PGD SOLVER, BOX & SLEW CONSTRAINTS)              *)
(* Model Predictive Control Formulation with Prediction Horizon N = 8 Steps                                             *)
(* Objective: min J = sum_{k=0}^{7} [(x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k] + (x_8 - x_ref)^T P (x_8 - x_ref)  *)
(* ==================================================================================================================== *)
(* --- 3.1: Dynamic Reference Trajectory x_ref[0..7] from Dual-Lane Gantry Profile & PCB Warp Compensation --- *)
x_ref_0 := 0.0;                                           (* Zero X gantry tracking error [um] *)
IF bInspectionActive THEN
    x_ref_1 := (rGantryX_PosTarget_mm - rGantryX_PosAct_mm) * 8.0;
    IF x_ref_1 > 850.0 THEN x_ref_1 := 850.0; ELSIF x_ref_1 < -850.0 THEN x_ref_1 := -850.0; END_IF;
    x_ref_3 := (rGantryY_PosTarget_mm - rGantryY_PosAct_mm) * 8.0;
    IF x_ref_3 > 850.0 THEN x_ref_3 := 850.0; ELSIF x_ref_3 < -850.0 THEN x_ref_3 := -850.0; END_IF;
ELSE
    x_ref_1 := 0.0;
    x_ref_3 := 0.0;
END_IF;
x_ref_2 := 0.0;                                           (* Zero Y gantry tracking error [um] *)
x_ref_4 := rWarp_CenterComp_um;                           (* PCB warp compensated Z-focus target [um] *)
x_ref_5 := 0.0;                                           (* Zero Z-stage residual velocity [mm/s] *)
x_ref_6 := 0.0;                                           (* Zero optical bridge thermal drift [um] *)
IF (iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 9) OR (iFsm_State = 12) THEN
    x_ref_7 := 420.0;                                     (* Active DLP radiometric flux setpoint [mW/cm2] *)
ELSE
    x_ref_7 := 60.0;                                      (* Low-power optical standby flux [mW/cm2] *)
END_IF;

(* --- 3.2: Receding-Horizon Warm-Start Control Shift & Initial State Binding --- *)
x_pred_0_0 := x_k_0;
x_pred_0_1 := x_k_1;
x_pred_0_2 := x_k_2;
x_pred_0_3 := x_k_3;
x_pred_0_4 := x_k_4;
x_pred_0_5 := x_k_5;
x_pred_0_6 := x_k_6;
x_pred_0_7 := x_k_7;

u_pred_0_0 := u_pred_1_0; u_pred_0_1 := u_pred_1_1; u_pred_0_2 := u_pred_1_2; u_pred_0_3 := u_pred_1_3; u_pred_0_4 := u_pred_1_4; u_pred_0_5 := u_pred_1_5; u_pred_0_6 := u_pred_1_6; u_pred_0_7 := u_pred_1_7;
u_pred_1_0 := u_pred_2_0; u_pred_1_1 := u_pred_2_1; u_pred_1_2 := u_pred_2_2; u_pred_1_3 := u_pred_2_3; u_pred_1_4 := u_pred_2_4; u_pred_1_5 := u_pred_2_5; u_pred_1_6 := u_pred_2_6; u_pred_1_7 := u_pred_2_7;
u_pred_2_0 := u_pred_3_0; u_pred_2_1 := u_pred_3_1; u_pred_2_2 := u_pred_3_2; u_pred_2_3 := u_pred_3_3; u_pred_2_4 := u_pred_3_4; u_pred_2_5 := u_pred_3_5; u_pred_2_6 := u_pred_3_6; u_pred_2_7 := u_pred_3_7;
u_pred_3_0 := u_pred_4_0; u_pred_3_1 := u_pred_4_1; u_pred_3_2 := u_pred_4_2; u_pred_3_3 := u_pred_4_3; u_pred_3_4 := u_pred_4_4; u_pred_3_5 := u_pred_4_5; u_pred_3_6 := u_pred_4_6; u_pred_3_7 := u_pred_4_7;
u_pred_4_0 := u_pred_5_0; u_pred_4_1 := u_pred_5_1; u_pred_4_2 := u_pred_5_2; u_pred_4_3 := u_pred_5_3; u_pred_4_4 := u_pred_5_4; u_pred_4_5 := u_pred_5_5; u_pred_4_6 := u_pred_5_6; u_pred_4_7 := u_pred_5_7;
u_pred_5_0 := u_pred_6_0; u_pred_5_1 := u_pred_6_1; u_pred_5_2 := u_pred_6_2; u_pred_5_3 := u_pred_6_3; u_pred_5_4 := u_pred_6_4; u_pred_5_5 := u_pred_6_5; u_pred_5_6 := u_pred_6_6; u_pred_5_7 := u_pred_6_7;
u_pred_6_0 := u_pred_7_0; u_pred_6_1 := u_pred_7_1; u_pred_6_2 := u_pred_7_2; u_pred_6_3 := u_pred_7_3; u_pred_6_4 := u_pred_7_4; u_pred_6_5 := u_pred_7_5; u_pred_6_6 := u_pred_7_6; u_pred_6_7 := u_pred_7_7;
u_pred_7_0 := u_pred_7_0 * rMpc_WarmStartDecay; u_pred_7_1 := u_pred_7_1 * rMpc_WarmStartDecay; u_pred_7_2 := u_pred_7_2 * rMpc_WarmStartDecay; u_pred_7_3 := u_pred_7_3 * rMpc_WarmStartDecay; u_pred_7_4 := u_pred_7_4 * rMpc_WarmStartDecay; u_pred_7_5 := u_pred_7_5 * rMpc_WarmStartDecay; u_pred_7_6 := u_pred_7_6 * rMpc_WarmStartDecay; u_pred_7_7 := u_pred_7_7 * rMpc_WarmStartDecay;

(* ==================================================================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT (PGD) PASS 1 — FULL N=8 HORIZON UNROLL                                         *)
(* ==================================================================================================================== *)
(* --- Pass 1.A: Forward Trajectory Rollout x_{k+1} = A*x_k + B*u_k (k = 0..7) --- *)
(* Horizon Step k = 0 -> 1 *)
x_pred_1_0 := A_Mat[0,0]*x_pred_0_0 + A_Mat[0,1]*x_pred_0_1 + A_Mat[0,2]*x_pred_0_2 + A_Mat[0,3]*x_pred_0_3 + A_Mat[0,4]*x_pred_0_4 + A_Mat[0,5]*x_pred_0_5 + A_Mat[0,6]*x_pred_0_6 + A_Mat[0,7]*x_pred_0_7 + B_Mat[0,0]*u_pred_0_0 + B_Mat[0,1]*u_pred_0_1 + B_Mat[0,2]*u_pred_0_2 + B_Mat[0,3]*u_pred_0_3 + B_Mat[0,4]*u_pred_0_4 + B_Mat[0,5]*u_pred_0_5 + B_Mat[0,6]*u_pred_0_6 + B_Mat[0,7]*u_pred_0_7;
x_pred_1_1 := A_Mat[1,0]*x_pred_0_0 + A_Mat[1,1]*x_pred_0_1 + A_Mat[1,2]*x_pred_0_2 + A_Mat[1,3]*x_pred_0_3 + A_Mat[1,4]*x_pred_0_4 + A_Mat[1,5]*x_pred_0_5 + A_Mat[1,6]*x_pred_0_6 + A_Mat[1,7]*x_pred_0_7 + B_Mat[1,0]*u_pred_0_0 + B_Mat[1,1]*u_pred_0_1 + B_Mat[1,2]*u_pred_0_2 + B_Mat[1,3]*u_pred_0_3 + B_Mat[1,4]*u_pred_0_4 + B_Mat[1,5]*u_pred_0_5 + B_Mat[1,6]*u_pred_0_6 + B_Mat[1,7]*u_pred_0_7;
x_pred_1_2 := A_Mat[2,0]*x_pred_0_0 + A_Mat[2,1]*x_pred_0_1 + A_Mat[2,2]*x_pred_0_2 + A_Mat[2,3]*x_pred_0_3 + A_Mat[2,4]*x_pred_0_4 + A_Mat[2,5]*x_pred_0_5 + A_Mat[2,6]*x_pred_0_6 + A_Mat[2,7]*x_pred_0_7 + B_Mat[2,0]*u_pred_0_0 + B_Mat[2,1]*u_pred_0_1 + B_Mat[2,2]*u_pred_0_2 + B_Mat[2,3]*u_pred_0_3 + B_Mat[2,4]*u_pred_0_4 + B_Mat[2,5]*u_pred_0_5 + B_Mat[2,6]*u_pred_0_6 + B_Mat[2,7]*u_pred_0_7;
x_pred_1_3 := A_Mat[3,0]*x_pred_0_0 + A_Mat[3,1]*x_pred_0_1 + A_Mat[3,2]*x_pred_0_2 + A_Mat[3,3]*x_pred_0_3 + A_Mat[3,4]*x_pred_0_4 + A_Mat[3,5]*x_pred_0_5 + A_Mat[3,6]*x_pred_0_6 + A_Mat[3,7]*x_pred_0_7 + B_Mat[3,0]*u_pred_0_0 + B_Mat[3,1]*u_pred_0_1 + B_Mat[3,2]*u_pred_0_2 + B_Mat[3,3]*u_pred_0_3 + B_Mat[3,4]*u_pred_0_4 + B_Mat[3,5]*u_pred_0_5 + B_Mat[3,6]*u_pred_0_6 + B_Mat[3,7]*u_pred_0_7;
x_pred_1_4 := A_Mat[4,0]*x_pred_0_0 + A_Mat[4,1]*x_pred_0_1 + A_Mat[4,2]*x_pred_0_2 + A_Mat[4,3]*x_pred_0_3 + A_Mat[4,4]*x_pred_0_4 + A_Mat[4,5]*x_pred_0_5 + A_Mat[4,6]*x_pred_0_6 + A_Mat[4,7]*x_pred_0_7 + B_Mat[4,0]*u_pred_0_0 + B_Mat[4,1]*u_pred_0_1 + B_Mat[4,2]*u_pred_0_2 + B_Mat[4,3]*u_pred_0_3 + B_Mat[4,4]*u_pred_0_4 + B_Mat[4,5]*u_pred_0_5 + B_Mat[4,6]*u_pred_0_6 + B_Mat[4,7]*u_pred_0_7;
x_pred_1_5 := A_Mat[5,0]*x_pred_0_0 + A_Mat[5,1]*x_pred_0_1 + A_Mat[5,2]*x_pred_0_2 + A_Mat[5,3]*x_pred_0_3 + A_Mat[5,4]*x_pred_0_4 + A_Mat[5,5]*x_pred_0_5 + A_Mat[5,6]*x_pred_0_6 + A_Mat[5,7]*x_pred_0_7 + B_Mat[5,0]*u_pred_0_0 + B_Mat[5,1]*u_pred_0_1 + B_Mat[5,2]*u_pred_0_2 + B_Mat[5,3]*u_pred_0_3 + B_Mat[5,4]*u_pred_0_4 + B_Mat[5,5]*u_pred_0_5 + B_Mat[5,6]*u_pred_0_6 + B_Mat[5,7]*u_pred_0_7;
x_pred_1_6 := A_Mat[6,0]*x_pred_0_0 + A_Mat[6,1]*x_pred_0_1 + A_Mat[6,2]*x_pred_0_2 + A_Mat[6,3]*x_pred_0_3 + A_Mat[6,4]*x_pred_0_4 + A_Mat[6,5]*x_pred_0_5 + A_Mat[6,6]*x_pred_0_6 + A_Mat[6,7]*x_pred_0_7 + B_Mat[6,0]*u_pred_0_0 + B_Mat[6,1]*u_pred_0_1 + B_Mat[6,2]*u_pred_0_2 + B_Mat[6,3]*u_pred_0_3 + B_Mat[6,4]*u_pred_0_4 + B_Mat[6,5]*u_pred_0_5 + B_Mat[6,6]*u_pred_0_6 + B_Mat[6,7]*u_pred_0_7;
x_pred_1_7 := A_Mat[7,0]*x_pred_0_0 + A_Mat[7,1]*x_pred_0_1 + A_Mat[7,2]*x_pred_0_2 + A_Mat[7,3]*x_pred_0_3 + A_Mat[7,4]*x_pred_0_4 + A_Mat[7,5]*x_pred_0_5 + A_Mat[7,6]*x_pred_0_6 + A_Mat[7,7]*x_pred_0_7 + B_Mat[7,0]*u_pred_0_0 + B_Mat[7,1]*u_pred_0_1 + B_Mat[7,2]*u_pred_0_2 + B_Mat[7,3]*u_pred_0_3 + B_Mat[7,4]*u_pred_0_4 + B_Mat[7,5]*u_pred_0_5 + B_Mat[7,6]*u_pred_0_6 + B_Mat[7,7]*u_pred_0_7;
(* Horizon Step k = 1 -> 2 *)
x_pred_2_0 := A_Mat[0,0]*x_pred_1_0 + A_Mat[0,1]*x_pred_1_1 + A_Mat[0,2]*x_pred_1_2 + A_Mat[0,3]*x_pred_1_3 + A_Mat[0,4]*x_pred_1_4 + A_Mat[0,5]*x_pred_1_5 + A_Mat[0,6]*x_pred_1_6 + A_Mat[0,7]*x_pred_1_7 + B_Mat[0,0]*u_pred_1_0 + B_Mat[0,1]*u_pred_1_1 + B_Mat[0,2]*u_pred_1_2 + B_Mat[0,3]*u_pred_1_3 + B_Mat[0,4]*u_pred_1_4 + B_Mat[0,5]*u_pred_1_5 + B_Mat[0,6]*u_pred_1_6 + B_Mat[0,7]*u_pred_1_7;
x_pred_2_1 := A_Mat[1,0]*x_pred_1_0 + A_Mat[1,1]*x_pred_1_1 + A_Mat[1,2]*x_pred_1_2 + A_Mat[1,3]*x_pred_1_3 + A_Mat[1,4]*x_pred_1_4 + A_Mat[1,5]*x_pred_1_5 + A_Mat[1,6]*x_pred_1_6 + A_Mat[1,7]*x_pred_1_7 + B_Mat[1,0]*u_pred_1_0 + B_Mat[1,1]*u_pred_1_1 + B_Mat[1,2]*u_pred_1_2 + B_Mat[1,3]*u_pred_1_3 + B_Mat[1,4]*u_pred_1_4 + B_Mat[1,5]*u_pred_1_5 + B_Mat[1,6]*u_pred_1_6 + B_Mat[1,7]*u_pred_1_7;
x_pred_2_2 := A_Mat[2,0]*x_pred_1_0 + A_Mat[2,1]*x_pred_1_1 + A_Mat[2,2]*x_pred_1_2 + A_Mat[2,3]*x_pred_1_3 + A_Mat[2,4]*x_pred_1_4 + A_Mat[2,5]*x_pred_1_5 + A_Mat[2,6]*x_pred_1_6 + A_Mat[2,7]*x_pred_1_7 + B_Mat[2,0]*u_pred_1_0 + B_Mat[2,1]*u_pred_1_1 + B_Mat[2,2]*u_pred_1_2 + B_Mat[2,3]*u_pred_1_3 + B_Mat[2,4]*u_pred_1_4 + B_Mat[2,5]*u_pred_1_5 + B_Mat[2,6]*u_pred_1_6 + B_Mat[2,7]*u_pred_1_7;
x_pred_2_3 := A_Mat[3,0]*x_pred_1_0 + A_Mat[3,1]*x_pred_1_1 + A_Mat[3,2]*x_pred_1_2 + A_Mat[3,3]*x_pred_1_3 + A_Mat[3,4]*x_pred_1_4 + A_Mat[3,5]*x_pred_1_5 + A_Mat[3,6]*x_pred_1_6 + A_Mat[3,7]*x_pred_1_7 + B_Mat[3,0]*u_pred_1_0 + B_Mat[3,1]*u_pred_1_1 + B_Mat[3,2]*u_pred_1_2 + B_Mat[3,3]*u_pred_1_3 + B_Mat[3,4]*u_pred_1_4 + B_Mat[3,5]*u_pred_1_5 + B_Mat[3,6]*u_pred_1_6 + B_Mat[3,7]*u_pred_1_7;
x_pred_2_4 := A_Mat[4,0]*x_pred_1_0 + A_Mat[4,1]*x_pred_1_1 + A_Mat[4,2]*x_pred_1_2 + A_Mat[4,3]*x_pred_1_3 + A_Mat[4,4]*x_pred_1_4 + A_Mat[4,5]*x_pred_1_5 + A_Mat[4,6]*x_pred_1_6 + A_Mat[4,7]*x_pred_1_7 + B_Mat[4,0]*u_pred_1_0 + B_Mat[4,1]*u_pred_1_1 + B_Mat[4,2]*u_pred_1_2 + B_Mat[4,3]*u_pred_1_3 + B_Mat[4,4]*u_pred_1_4 + B_Mat[4,5]*u_pred_1_5 + B_Mat[4,6]*u_pred_1_6 + B_Mat[4,7]*u_pred_1_7;
x_pred_2_5 := A_Mat[5,0]*x_pred_1_0 + A_Mat[5,1]*x_pred_1_1 + A_Mat[5,2]*x_pred_1_2 + A_Mat[5,3]*x_pred_1_3 + A_Mat[5,4]*x_pred_1_4 + A_Mat[5,5]*x_pred_1_5 + A_Mat[5,6]*x_pred_1_6 + A_Mat[5,7]*x_pred_1_7 + B_Mat[5,0]*u_pred_1_0 + B_Mat[5,1]*u_pred_1_1 + B_Mat[5,2]*u_pred_1_2 + B_Mat[5,3]*u_pred_1_3 + B_Mat[5,4]*u_pred_1_4 + B_Mat[5,5]*u_pred_1_5 + B_Mat[5,6]*u_pred_1_6 + B_Mat[5,7]*u_pred_1_7;
x_pred_2_6 := A_Mat[6,0]*x_pred_1_0 + A_Mat[6,1]*x_pred_1_1 + A_Mat[6,2]*x_pred_1_2 + A_Mat[6,3]*x_pred_1_3 + A_Mat[6,4]*x_pred_1_4 + A_Mat[6,5]*x_pred_1_5 + A_Mat[6,6]*x_pred_1_6 + A_Mat[6,7]*x_pred_1_7 + B_Mat[6,0]*u_pred_1_0 + B_Mat[6,1]*u_pred_1_1 + B_Mat[6,2]*u_pred_1_2 + B_Mat[6,3]*u_pred_1_3 + B_Mat[6,4]*u_pred_1_4 + B_Mat[6,5]*u_pred_1_5 + B_Mat[6,6]*u_pred_1_6 + B_Mat[6,7]*u_pred_1_7;
x_pred_2_7 := A_Mat[7,0]*x_pred_1_0 + A_Mat[7,1]*x_pred_1_1 + A_Mat[7,2]*x_pred_1_2 + A_Mat[7,3]*x_pred_1_3 + A_Mat[7,4]*x_pred_1_4 + A_Mat[7,5]*x_pred_1_5 + A_Mat[7,6]*x_pred_1_6 + A_Mat[7,7]*x_pred_1_7 + B_Mat[7,0]*u_pred_1_0 + B_Mat[7,1]*u_pred_1_1 + B_Mat[7,2]*u_pred_1_2 + B_Mat[7,3]*u_pred_1_3 + B_Mat[7,4]*u_pred_1_4 + B_Mat[7,5]*u_pred_1_5 + B_Mat[7,6]*u_pred_1_6 + B_Mat[7,7]*u_pred_1_7;
(* Horizon Step k = 2 -> 3 *)
x_pred_3_0 := A_Mat[0,0]*x_pred_2_0 + A_Mat[0,1]*x_pred_2_1 + A_Mat[0,2]*x_pred_2_2 + A_Mat[0,3]*x_pred_2_3 + A_Mat[0,4]*x_pred_2_4 + A_Mat[0,5]*x_pred_2_5 + A_Mat[0,6]*x_pred_2_6 + A_Mat[0,7]*x_pred_2_7 + B_Mat[0,0]*u_pred_2_0 + B_Mat[0,1]*u_pred_2_1 + B_Mat[0,2]*u_pred_2_2 + B_Mat[0,3]*u_pred_2_3 + B_Mat[0,4]*u_pred_2_4 + B_Mat[0,5]*u_pred_2_5 + B_Mat[0,6]*u_pred_2_6 + B_Mat[0,7]*u_pred_2_7;
x_pred_3_1 := A_Mat[1,0]*x_pred_2_0 + A_Mat[1,1]*x_pred_2_1 + A_Mat[1,2]*x_pred_2_2 + A_Mat[1,3]*x_pred_2_3 + A_Mat[1,4]*x_pred_2_4 + A_Mat[1,5]*x_pred_2_5 + A_Mat[1,6]*x_pred_2_6 + A_Mat[1,7]*x_pred_2_7 + B_Mat[1,0]*u_pred_2_0 + B_Mat[1,1]*u_pred_2_1 + B_Mat[1,2]*u_pred_2_2 + B_Mat[1,3]*u_pred_2_3 + B_Mat[1,4]*u_pred_2_4 + B_Mat[1,5]*u_pred_2_5 + B_Mat[1,6]*u_pred_2_6 + B_Mat[1,7]*u_pred_2_7;
x_pred_3_2 := A_Mat[2,0]*x_pred_2_0 + A_Mat[2,1]*x_pred_2_1 + A_Mat[2,2]*x_pred_2_2 + A_Mat[2,3]*x_pred_2_3 + A_Mat[2,4]*x_pred_2_4 + A_Mat[2,5]*x_pred_2_5 + A_Mat[2,6]*x_pred_2_6 + A_Mat[2,7]*x_pred_2_7 + B_Mat[2,0]*u_pred_2_0 + B_Mat[2,1]*u_pred_2_1 + B_Mat[2,2]*u_pred_2_2 + B_Mat[2,3]*u_pred_2_3 + B_Mat[2,4]*u_pred_2_4 + B_Mat[2,5]*u_pred_2_5 + B_Mat[2,6]*u_pred_2_6 + B_Mat[2,7]*u_pred_2_7;
x_pred_3_3 := A_Mat[3,0]*x_pred_2_0 + A_Mat[3,1]*x_pred_2_1 + A_Mat[3,2]*x_pred_2_2 + A_Mat[3,3]*x_pred_2_3 + A_Mat[3,4]*x_pred_2_4 + A_Mat[3,5]*x_pred_2_5 + A_Mat[3,6]*x_pred_2_6 + A_Mat[3,7]*x_pred_2_7 + B_Mat[3,0]*u_pred_2_0 + B_Mat[3,1]*u_pred_2_1 + B_Mat[3,2]*u_pred_2_2 + B_Mat[3,3]*u_pred_2_3 + B_Mat[3,4]*u_pred_2_4 + B_Mat[3,5]*u_pred_2_5 + B_Mat[3,6]*u_pred_2_6 + B_Mat[3,7]*u_pred_2_7;
x_pred_3_4 := A_Mat[4,0]*x_pred_2_0 + A_Mat[4,1]*x_pred_2_1 + A_Mat[4,2]*x_pred_2_2 + A_Mat[4,3]*x_pred_2_3 + A_Mat[4,4]*x_pred_2_4 + A_Mat[4,5]*x_pred_2_5 + A_Mat[4,6]*x_pred_2_6 + A_Mat[4,7]*x_pred_2_7 + B_Mat[4,0]*u_pred_2_0 + B_Mat[4,1]*u_pred_2_1 + B_Mat[4,2]*u_pred_2_2 + B_Mat[4,3]*u_pred_2_3 + B_Mat[4,4]*u_pred_2_4 + B_Mat[4,5]*u_pred_2_5 + B_Mat[4,6]*u_pred_2_6 + B_Mat[4,7]*u_pred_2_7;
x_pred_3_5 := A_Mat[5,0]*x_pred_2_0 + A_Mat[5,1]*x_pred_2_1 + A_Mat[5,2]*x_pred_2_2 + A_Mat[5,3]*x_pred_2_3 + A_Mat[5,4]*x_pred_2_4 + A_Mat[5,5]*x_pred_2_5 + A_Mat[5,6]*x_pred_2_6 + A_Mat[5,7]*x_pred_2_7 + B_Mat[5,0]*u_pred_2_0 + B_Mat[5,1]*u_pred_2_1 + B_Mat[5,2]*u_pred_2_2 + B_Mat[5,3]*u_pred_2_3 + B_Mat[5,4]*u_pred_2_4 + B_Mat[5,5]*u_pred_2_5 + B_Mat[5,6]*u_pred_2_6 + B_Mat[5,7]*u_pred_2_7;
x_pred_3_6 := A_Mat[6,0]*x_pred_2_0 + A_Mat[6,1]*x_pred_2_1 + A_Mat[6,2]*x_pred_2_2 + A_Mat[6,3]*x_pred_2_3 + A_Mat[6,4]*x_pred_2_4 + A_Mat[6,5]*x_pred_2_5 + A_Mat[6,6]*x_pred_2_6 + A_Mat[6,7]*x_pred_2_7 + B_Mat[6,0]*u_pred_2_0 + B_Mat[6,1]*u_pred_2_1 + B_Mat[6,2]*u_pred_2_2 + B_Mat[6,3]*u_pred_2_3 + B_Mat[6,4]*u_pred_2_4 + B_Mat[6,5]*u_pred_2_5 + B_Mat[6,6]*u_pred_2_6 + B_Mat[6,7]*u_pred_2_7;
x_pred_3_7 := A_Mat[7,0]*x_pred_2_0 + A_Mat[7,1]*x_pred_2_1 + A_Mat[7,2]*x_pred_2_2 + A_Mat[7,3]*x_pred_2_3 + A_Mat[7,4]*x_pred_2_4 + A_Mat[7,5]*x_pred_2_5 + A_Mat[7,6]*x_pred_2_6 + A_Mat[7,7]*x_pred_2_7 + B_Mat[7,0]*u_pred_2_0 + B_Mat[7,1]*u_pred_2_1 + B_Mat[7,2]*u_pred_2_2 + B_Mat[7,3]*u_pred_2_3 + B_Mat[7,4]*u_pred_2_4 + B_Mat[7,5]*u_pred_2_5 + B_Mat[7,6]*u_pred_2_6 + B_Mat[7,7]*u_pred_2_7;
(* Horizon Step k = 3 -> 4 *)
x_pred_4_0 := A_Mat[0,0]*x_pred_3_0 + A_Mat[0,1]*x_pred_3_1 + A_Mat[0,2]*x_pred_3_2 + A_Mat[0,3]*x_pred_3_3 + A_Mat[0,4]*x_pred_3_4 + A_Mat[0,5]*x_pred_3_5 + A_Mat[0,6]*x_pred_3_6 + A_Mat[0,7]*x_pred_3_7 + B_Mat[0,0]*u_pred_3_0 + B_Mat[0,1]*u_pred_3_1 + B_Mat[0,2]*u_pred_3_2 + B_Mat[0,3]*u_pred_3_3 + B_Mat[0,4]*u_pred_3_4 + B_Mat[0,5]*u_pred_3_5 + B_Mat[0,6]*u_pred_3_6 + B_Mat[0,7]*u_pred_3_7;
x_pred_4_1 := A_Mat[1,0]*x_pred_3_0 + A_Mat[1,1]*x_pred_3_1 + A_Mat[1,2]*x_pred_3_2 + A_Mat[1,3]*x_pred_3_3 + A_Mat[1,4]*x_pred_3_4 + A_Mat[1,5]*x_pred_3_5 + A_Mat[1,6]*x_pred_3_6 + A_Mat[1,7]*x_pred_3_7 + B_Mat[1,0]*u_pred_3_0 + B_Mat[1,1]*u_pred_3_1 + B_Mat[1,2]*u_pred_3_2 + B_Mat[1,3]*u_pred_3_3 + B_Mat[1,4]*u_pred_3_4 + B_Mat[1,5]*u_pred_3_5 + B_Mat[1,6]*u_pred_3_6 + B_Mat[1,7]*u_pred_3_7;
x_pred_4_2 := A_Mat[2,0]*x_pred_3_0 + A_Mat[2,1]*x_pred_3_1 + A_Mat[2,2]*x_pred_3_2 + A_Mat[2,3]*x_pred_3_3 + A_Mat[2,4]*x_pred_3_4 + A_Mat[2,5]*x_pred_3_5 + A_Mat[2,6]*x_pred_3_6 + A_Mat[2,7]*x_pred_3_7 + B_Mat[2,0]*u_pred_3_0 + B_Mat[2,1]*u_pred_3_1 + B_Mat[2,2]*u_pred_3_2 + B_Mat[2,3]*u_pred_3_3 + B_Mat[2,4]*u_pred_3_4 + B_Mat[2,5]*u_pred_3_5 + B_Mat[2,6]*u_pred_3_6 + B_Mat[2,7]*u_pred_3_7;
x_pred_4_3 := A_Mat[3,0]*x_pred_3_0 + A_Mat[3,1]*x_pred_3_1 + A_Mat[3,2]*x_pred_3_2 + A_Mat[3,3]*x_pred_3_3 + A_Mat[3,4]*x_pred_3_4 + A_Mat[3,5]*x_pred_3_5 + A_Mat[3,6]*x_pred_3_6 + A_Mat[3,7]*x_pred_3_7 + B_Mat[3,0]*u_pred_3_0 + B_Mat[3,1]*u_pred_3_1 + B_Mat[3,2]*u_pred_3_2 + B_Mat[3,3]*u_pred_3_3 + B_Mat[3,4]*u_pred_3_4 + B_Mat[3,5]*u_pred_3_5 + B_Mat[3,6]*u_pred_3_6 + B_Mat[3,7]*u_pred_3_7;
x_pred_4_4 := A_Mat[4,0]*x_pred_3_0 + A_Mat[4,1]*x_pred_3_1 + A_Mat[4,2]*x_pred_3_2 + A_Mat[4,3]*x_pred_3_3 + A_Mat[4,4]*x_pred_3_4 + A_Mat[4,5]*x_pred_3_5 + A_Mat[4,6]*x_pred_3_6 + A_Mat[4,7]*x_pred_3_7 + B_Mat[4,0]*u_pred_3_0 + B_Mat[4,1]*u_pred_3_1 + B_Mat[4,2]*u_pred_3_2 + B_Mat[4,3]*u_pred_3_3 + B_Mat[4,4]*u_pred_3_4 + B_Mat[4,5]*u_pred_3_5 + B_Mat[4,6]*u_pred_3_6 + B_Mat[4,7]*u_pred_3_7;
x_pred_4_5 := A_Mat[5,0]*x_pred_3_0 + A_Mat[5,1]*x_pred_3_1 + A_Mat[5,2]*x_pred_3_2 + A_Mat[5,3]*x_pred_3_3 + A_Mat[5,4]*x_pred_3_4 + A_Mat[5,5]*x_pred_3_5 + A_Mat[5,6]*x_pred_3_6 + A_Mat[5,7]*x_pred_3_7 + B_Mat[5,0]*u_pred_3_0 + B_Mat[5,1]*u_pred_3_1 + B_Mat[5,2]*u_pred_3_2 + B_Mat[5,3]*u_pred_3_3 + B_Mat[5,4]*u_pred_3_4 + B_Mat[5,5]*u_pred_3_5 + B_Mat[5,6]*u_pred_3_6 + B_Mat[5,7]*u_pred_3_7;
x_pred_4_6 := A_Mat[6,0]*x_pred_3_0 + A_Mat[6,1]*x_pred_3_1 + A_Mat[6,2]*x_pred_3_2 + A_Mat[6,3]*x_pred_3_3 + A_Mat[6,4]*x_pred_3_4 + A_Mat[6,5]*x_pred_3_5 + A_Mat[6,6]*x_pred_3_6 + A_Mat[6,7]*x_pred_3_7 + B_Mat[6,0]*u_pred_3_0 + B_Mat[6,1]*u_pred_3_1 + B_Mat[6,2]*u_pred_3_2 + B_Mat[6,3]*u_pred_3_3 + B_Mat[6,4]*u_pred_3_4 + B_Mat[6,5]*u_pred_3_5 + B_Mat[6,6]*u_pred_3_6 + B_Mat[6,7]*u_pred_3_7;
x_pred_4_7 := A_Mat[7,0]*x_pred_3_0 + A_Mat[7,1]*x_pred_3_1 + A_Mat[7,2]*x_pred_3_2 + A_Mat[7,3]*x_pred_3_3 + A_Mat[7,4]*x_pred_3_4 + A_Mat[7,5]*x_pred_3_5 + A_Mat[7,6]*x_pred_3_6 + A_Mat[7,7]*x_pred_3_7 + B_Mat[7,0]*u_pred_3_0 + B_Mat[7,1]*u_pred_3_1 + B_Mat[7,2]*u_pred_3_2 + B_Mat[7,3]*u_pred_3_3 + B_Mat[7,4]*u_pred_3_4 + B_Mat[7,5]*u_pred_3_5 + B_Mat[7,6]*u_pred_3_6 + B_Mat[7,7]*u_pred_3_7;
(* Horizon Step k = 4 -> 5 *)
x_pred_5_0 := A_Mat[0,0]*x_pred_4_0 + A_Mat[0,1]*x_pred_4_1 + A_Mat[0,2]*x_pred_4_2 + A_Mat[0,3]*x_pred_4_3 + A_Mat[0,4]*x_pred_4_4 + A_Mat[0,5]*x_pred_4_5 + A_Mat[0,6]*x_pred_4_6 + A_Mat[0,7]*x_pred_4_7 + B_Mat[0,0]*u_pred_4_0 + B_Mat[0,1]*u_pred_4_1 + B_Mat[0,2]*u_pred_4_2 + B_Mat[0,3]*u_pred_4_3 + B_Mat[0,4]*u_pred_4_4 + B_Mat[0,5]*u_pred_4_5 + B_Mat[0,6]*u_pred_4_6 + B_Mat[0,7]*u_pred_4_7;
x_pred_5_1 := A_Mat[1,0]*x_pred_4_0 + A_Mat[1,1]*x_pred_4_1 + A_Mat[1,2]*x_pred_4_2 + A_Mat[1,3]*x_pred_4_3 + A_Mat[1,4]*x_pred_4_4 + A_Mat[1,5]*x_pred_4_5 + A_Mat[1,6]*x_pred_4_6 + A_Mat[1,7]*x_pred_4_7 + B_Mat[1,0]*u_pred_4_0 + B_Mat[1,1]*u_pred_4_1 + B_Mat[1,2]*u_pred_4_2 + B_Mat[1,3]*u_pred_4_3 + B_Mat[1,4]*u_pred_4_4 + B_Mat[1,5]*u_pred_4_5 + B_Mat[1,6]*u_pred_4_6 + B_Mat[1,7]*u_pred_4_7;
x_pred_5_2 := A_Mat[2,0]*x_pred_4_0 + A_Mat[2,1]*x_pred_4_1 + A_Mat[2,2]*x_pred_4_2 + A_Mat[2,3]*x_pred_4_3 + A_Mat[2,4]*x_pred_4_4 + A_Mat[2,5]*x_pred_4_5 + A_Mat[2,6]*x_pred_4_6 + A_Mat[2,7]*x_pred_4_7 + B_Mat[2,0]*u_pred_4_0 + B_Mat[2,1]*u_pred_4_1 + B_Mat[2,2]*u_pred_4_2 + B_Mat[2,3]*u_pred_4_3 + B_Mat[2,4]*u_pred_4_4 + B_Mat[2,5]*u_pred_4_5 + B_Mat[2,6]*u_pred_4_6 + B_Mat[2,7]*u_pred_4_7;
x_pred_5_3 := A_Mat[3,0]*x_pred_4_0 + A_Mat[3,1]*x_pred_4_1 + A_Mat[3,2]*x_pred_4_2 + A_Mat[3,3]*x_pred_4_3 + A_Mat[3,4]*x_pred_4_4 + A_Mat[3,5]*x_pred_4_5 + A_Mat[3,6]*x_pred_4_6 + A_Mat[3,7]*x_pred_4_7 + B_Mat[3,0]*u_pred_4_0 + B_Mat[3,1]*u_pred_4_1 + B_Mat[3,2]*u_pred_4_2 + B_Mat[3,3]*u_pred_4_3 + B_Mat[3,4]*u_pred_4_4 + B_Mat[3,5]*u_pred_4_5 + B_Mat[3,6]*u_pred_4_6 + B_Mat[3,7]*u_pred_4_7;
x_pred_5_4 := A_Mat[4,0]*x_pred_4_0 + A_Mat[4,1]*x_pred_4_1 + A_Mat[4,2]*x_pred_4_2 + A_Mat[4,3]*x_pred_4_3 + A_Mat[4,4]*x_pred_4_4 + A_Mat[4,5]*x_pred_4_5 + A_Mat[4,6]*x_pred_4_6 + A_Mat[4,7]*x_pred_4_7 + B_Mat[4,0]*u_pred_4_0 + B_Mat[4,1]*u_pred_4_1 + B_Mat[4,2]*u_pred_4_2 + B_Mat[4,3]*u_pred_4_3 + B_Mat[4,4]*u_pred_4_4 + B_Mat[4,5]*u_pred_4_5 + B_Mat[4,6]*u_pred_4_6 + B_Mat[4,7]*u_pred_4_7;
x_pred_5_5 := A_Mat[5,0]*x_pred_4_0 + A_Mat[5,1]*x_pred_4_1 + A_Mat[5,2]*x_pred_4_2 + A_Mat[5,3]*x_pred_4_3 + A_Mat[5,4]*x_pred_4_4 + A_Mat[5,5]*x_pred_4_5 + A_Mat[5,6]*x_pred_4_6 + A_Mat[5,7]*x_pred_4_7 + B_Mat[5,0]*u_pred_4_0 + B_Mat[5,1]*u_pred_4_1 + B_Mat[5,2]*u_pred_4_2 + B_Mat[5,3]*u_pred_4_3 + B_Mat[5,4]*u_pred_4_4 + B_Mat[5,5]*u_pred_4_5 + B_Mat[5,6]*u_pred_4_6 + B_Mat[5,7]*u_pred_4_7;
x_pred_5_6 := A_Mat[6,0]*x_pred_4_0 + A_Mat[6,1]*x_pred_4_1 + A_Mat[6,2]*x_pred_4_2 + A_Mat[6,3]*x_pred_4_3 + A_Mat[6,4]*x_pred_4_4 + A_Mat[6,5]*x_pred_4_5 + A_Mat[6,6]*x_pred_4_6 + A_Mat[6,7]*x_pred_4_7 + B_Mat[6,0]*u_pred_4_0 + B_Mat[6,1]*u_pred_4_1 + B_Mat[6,2]*u_pred_4_2 + B_Mat[6,3]*u_pred_4_3 + B_Mat[6,4]*u_pred_4_4 + B_Mat[6,5]*u_pred_4_5 + B_Mat[6,6]*u_pred_4_6 + B_Mat[6,7]*u_pred_4_7;
x_pred_5_7 := A_Mat[7,0]*x_pred_4_0 + A_Mat[7,1]*x_pred_4_1 + A_Mat[7,2]*x_pred_4_2 + A_Mat[7,3]*x_pred_4_3 + A_Mat[7,4]*x_pred_4_4 + A_Mat[7,5]*x_pred_4_5 + A_Mat[7,6]*x_pred_4_6 + A_Mat[7,7]*x_pred_4_7 + B_Mat[7,0]*u_pred_4_0 + B_Mat[7,1]*u_pred_4_1 + B_Mat[7,2]*u_pred_4_2 + B_Mat[7,3]*u_pred_4_3 + B_Mat[7,4]*u_pred_4_4 + B_Mat[7,5]*u_pred_4_5 + B_Mat[7,6]*u_pred_4_6 + B_Mat[7,7]*u_pred_4_7;
(* Horizon Step k = 5 -> 6 *)
x_pred_6_0 := A_Mat[0,0]*x_pred_5_0 + A_Mat[0,1]*x_pred_5_1 + A_Mat[0,2]*x_pred_5_2 + A_Mat[0,3]*x_pred_5_3 + A_Mat[0,4]*x_pred_5_4 + A_Mat[0,5]*x_pred_5_5 + A_Mat[0,6]*x_pred_5_6 + A_Mat[0,7]*x_pred_5_7 + B_Mat[0,0]*u_pred_5_0 + B_Mat[0,1]*u_pred_5_1 + B_Mat[0,2]*u_pred_5_2 + B_Mat[0,3]*u_pred_5_3 + B_Mat[0,4]*u_pred_5_4 + B_Mat[0,5]*u_pred_5_5 + B_Mat[0,6]*u_pred_5_6 + B_Mat[0,7]*u_pred_5_7;
x_pred_6_1 := A_Mat[1,0]*x_pred_5_0 + A_Mat[1,1]*x_pred_5_1 + A_Mat[1,2]*x_pred_5_2 + A_Mat[1,3]*x_pred_5_3 + A_Mat[1,4]*x_pred_5_4 + A_Mat[1,5]*x_pred_5_5 + A_Mat[1,6]*x_pred_5_6 + A_Mat[1,7]*x_pred_5_7 + B_Mat[1,0]*u_pred_5_0 + B_Mat[1,1]*u_pred_5_1 + B_Mat[1,2]*u_pred_5_2 + B_Mat[1,3]*u_pred_5_3 + B_Mat[1,4]*u_pred_5_4 + B_Mat[1,5]*u_pred_5_5 + B_Mat[1,6]*u_pred_5_6 + B_Mat[1,7]*u_pred_5_7;
x_pred_6_2 := A_Mat[2,0]*x_pred_5_0 + A_Mat[2,1]*x_pred_5_1 + A_Mat[2,2]*x_pred_5_2 + A_Mat[2,3]*x_pred_5_3 + A_Mat[2,4]*x_pred_5_4 + A_Mat[2,5]*x_pred_5_5 + A_Mat[2,6]*x_pred_5_6 + A_Mat[2,7]*x_pred_5_7 + B_Mat[2,0]*u_pred_5_0 + B_Mat[2,1]*u_pred_5_1 + B_Mat[2,2]*u_pred_5_2 + B_Mat[2,3]*u_pred_5_3 + B_Mat[2,4]*u_pred_5_4 + B_Mat[2,5]*u_pred_5_5 + B_Mat[2,6]*u_pred_5_6 + B_Mat[2,7]*u_pred_5_7;
x_pred_6_3 := A_Mat[3,0]*x_pred_5_0 + A_Mat[3,1]*x_pred_5_1 + A_Mat[3,2]*x_pred_5_2 + A_Mat[3,3]*x_pred_5_3 + A_Mat[3,4]*x_pred_5_4 + A_Mat[3,5]*x_pred_5_5 + A_Mat[3,6]*x_pred_5_6 + A_Mat[3,7]*x_pred_5_7 + B_Mat[3,0]*u_pred_5_0 + B_Mat[3,1]*u_pred_5_1 + B_Mat[3,2]*u_pred_5_2 + B_Mat[3,3]*u_pred_5_3 + B_Mat[3,4]*u_pred_5_4 + B_Mat[3,5]*u_pred_5_5 + B_Mat[3,6]*u_pred_5_6 + B_Mat[3,7]*u_pred_5_7;
x_pred_6_4 := A_Mat[4,0]*x_pred_5_0 + A_Mat[4,1]*x_pred_5_1 + A_Mat[4,2]*x_pred_5_2 + A_Mat[4,3]*x_pred_5_3 + A_Mat[4,4]*x_pred_5_4 + A_Mat[4,5]*x_pred_5_5 + A_Mat[4,6]*x_pred_5_6 + A_Mat[4,7]*x_pred_5_7 + B_Mat[4,0]*u_pred_5_0 + B_Mat[4,1]*u_pred_5_1 + B_Mat[4,2]*u_pred_5_2 + B_Mat[4,3]*u_pred_5_3 + B_Mat[4,4]*u_pred_5_4 + B_Mat[4,5]*u_pred_5_5 + B_Mat[4,6]*u_pred_5_6 + B_Mat[4,7]*u_pred_5_7;
x_pred_6_5 := A_Mat[5,0]*x_pred_5_0 + A_Mat[5,1]*x_pred_5_1 + A_Mat[5,2]*x_pred_5_2 + A_Mat[5,3]*x_pred_5_3 + A_Mat[5,4]*x_pred_5_4 + A_Mat[5,5]*x_pred_5_5 + A_Mat[5,6]*x_pred_5_6 + A_Mat[5,7]*x_pred_5_7 + B_Mat[5,0]*u_pred_5_0 + B_Mat[5,1]*u_pred_5_1 + B_Mat[5,2]*u_pred_5_2 + B_Mat[5,3]*u_pred_5_3 + B_Mat[5,4]*u_pred_5_4 + B_Mat[5,5]*u_pred_5_5 + B_Mat[5,6]*u_pred_5_6 + B_Mat[5,7]*u_pred_5_7;
x_pred_6_6 := A_Mat[6,0]*x_pred_5_0 + A_Mat[6,1]*x_pred_5_1 + A_Mat[6,2]*x_pred_5_2 + A_Mat[6,3]*x_pred_5_3 + A_Mat[6,4]*x_pred_5_4 + A_Mat[6,5]*x_pred_5_5 + A_Mat[6,6]*x_pred_5_6 + A_Mat[6,7]*x_pred_5_7 + B_Mat[6,0]*u_pred_5_0 + B_Mat[6,1]*u_pred_5_1 + B_Mat[6,2]*u_pred_5_2 + B_Mat[6,3]*u_pred_5_3 + B_Mat[6,4]*u_pred_5_4 + B_Mat[6,5]*u_pred_5_5 + B_Mat[6,6]*u_pred_5_6 + B_Mat[6,7]*u_pred_5_7;
x_pred_6_7 := A_Mat[7,0]*x_pred_5_0 + A_Mat[7,1]*x_pred_5_1 + A_Mat[7,2]*x_pred_5_2 + A_Mat[7,3]*x_pred_5_3 + A_Mat[7,4]*x_pred_5_4 + A_Mat[7,5]*x_pred_5_5 + A_Mat[7,6]*x_pred_5_6 + A_Mat[7,7]*x_pred_5_7 + B_Mat[7,0]*u_pred_5_0 + B_Mat[7,1]*u_pred_5_1 + B_Mat[7,2]*u_pred_5_2 + B_Mat[7,3]*u_pred_5_3 + B_Mat[7,4]*u_pred_5_4 + B_Mat[7,5]*u_pred_5_5 + B_Mat[7,6]*u_pred_5_6 + B_Mat[7,7]*u_pred_5_7;
(* Horizon Step k = 6 -> 7 *)
x_pred_7_0 := A_Mat[0,0]*x_pred_6_0 + A_Mat[0,1]*x_pred_6_1 + A_Mat[0,2]*x_pred_6_2 + A_Mat[0,3]*x_pred_6_3 + A_Mat[0,4]*x_pred_6_4 + A_Mat[0,5]*x_pred_6_5 + A_Mat[0,6]*x_pred_6_6 + A_Mat[0,7]*x_pred_6_7 + B_Mat[0,0]*u_pred_6_0 + B_Mat[0,1]*u_pred_6_1 + B_Mat[0,2]*u_pred_6_2 + B_Mat[0,3]*u_pred_6_3 + B_Mat[0,4]*u_pred_6_4 + B_Mat[0,5]*u_pred_6_5 + B_Mat[0,6]*u_pred_6_6 + B_Mat[0,7]*u_pred_6_7;
x_pred_7_1 := A_Mat[1,0]*x_pred_6_0 + A_Mat[1,1]*x_pred_6_1 + A_Mat[1,2]*x_pred_6_2 + A_Mat[1,3]*x_pred_6_3 + A_Mat[1,4]*x_pred_6_4 + A_Mat[1,5]*x_pred_6_5 + A_Mat[1,6]*x_pred_6_6 + A_Mat[1,7]*x_pred_6_7 + B_Mat[1,0]*u_pred_6_0 + B_Mat[1,1]*u_pred_6_1 + B_Mat[1,2]*u_pred_6_2 + B_Mat[1,3]*u_pred_6_3 + B_Mat[1,4]*u_pred_6_4 + B_Mat[1,5]*u_pred_6_5 + B_Mat[1,6]*u_pred_6_6 + B_Mat[1,7]*u_pred_6_7;
x_pred_7_2 := A_Mat[2,0]*x_pred_6_0 + A_Mat[2,1]*x_pred_6_1 + A_Mat[2,2]*x_pred_6_2 + A_Mat[2,3]*x_pred_6_3 + A_Mat[2,4]*x_pred_6_4 + A_Mat[2,5]*x_pred_6_5 + A_Mat[2,6]*x_pred_6_6 + A_Mat[2,7]*x_pred_6_7 + B_Mat[2,0]*u_pred_6_0 + B_Mat[2,1]*u_pred_6_1 + B_Mat[2,2]*u_pred_6_2 + B_Mat[2,3]*u_pred_6_3 + B_Mat[2,4]*u_pred_6_4 + B_Mat[2,5]*u_pred_6_5 + B_Mat[2,6]*u_pred_6_6 + B_Mat[2,7]*u_pred_6_7;
x_pred_7_3 := A_Mat[3,0]*x_pred_6_0 + A_Mat[3,1]*x_pred_6_1 + A_Mat[3,2]*x_pred_6_2 + A_Mat[3,3]*x_pred_6_3 + A_Mat[3,4]*x_pred_6_4 + A_Mat[3,5]*x_pred_6_5 + A_Mat[3,6]*x_pred_6_6 + A_Mat[3,7]*x_pred_6_7 + B_Mat[3,0]*u_pred_6_0 + B_Mat[3,1]*u_pred_6_1 + B_Mat[3,2]*u_pred_6_2 + B_Mat[3,3]*u_pred_6_3 + B_Mat[3,4]*u_pred_6_4 + B_Mat[3,5]*u_pred_6_5 + B_Mat[3,6]*u_pred_6_6 + B_Mat[3,7]*u_pred_6_7;
x_pred_7_4 := A_Mat[4,0]*x_pred_6_0 + A_Mat[4,1]*x_pred_6_1 + A_Mat[4,2]*x_pred_6_2 + A_Mat[4,3]*x_pred_6_3 + A_Mat[4,4]*x_pred_6_4 + A_Mat[4,5]*x_pred_6_5 + A_Mat[4,6]*x_pred_6_6 + A_Mat[4,7]*x_pred_6_7 + B_Mat[4,0]*u_pred_6_0 + B_Mat[4,1]*u_pred_6_1 + B_Mat[4,2]*u_pred_6_2 + B_Mat[4,3]*u_pred_6_3 + B_Mat[4,4]*u_pred_6_4 + B_Mat[4,5]*u_pred_6_5 + B_Mat[4,6]*u_pred_6_6 + B_Mat[4,7]*u_pred_6_7;
x_pred_7_5 := A_Mat[5,0]*x_pred_6_0 + A_Mat[5,1]*x_pred_6_1 + A_Mat[5,2]*x_pred_6_2 + A_Mat[5,3]*x_pred_6_3 + A_Mat[5,4]*x_pred_6_4 + A_Mat[5,5]*x_pred_6_5 + A_Mat[5,6]*x_pred_6_6 + A_Mat[5,7]*x_pred_6_7 + B_Mat[5,0]*u_pred_6_0 + B_Mat[5,1]*u_pred_6_1 + B_Mat[5,2]*u_pred_6_2 + B_Mat[5,3]*u_pred_6_3 + B_Mat[5,4]*u_pred_6_4 + B_Mat[5,5]*u_pred_6_5 + B_Mat[5,6]*u_pred_6_6 + B_Mat[5,7]*u_pred_6_7;
x_pred_7_6 := A_Mat[6,0]*x_pred_6_0 + A_Mat[6,1]*x_pred_6_1 + A_Mat[6,2]*x_pred_6_2 + A_Mat[6,3]*x_pred_6_3 + A_Mat[6,4]*x_pred_6_4 + A_Mat[6,5]*x_pred_6_5 + A_Mat[6,6]*x_pred_6_6 + A_Mat[6,7]*x_pred_6_7 + B_Mat[6,0]*u_pred_6_0 + B_Mat[6,1]*u_pred_6_1 + B_Mat[6,2]*u_pred_6_2 + B_Mat[6,3]*u_pred_6_3 + B_Mat[6,4]*u_pred_6_4 + B_Mat[6,5]*u_pred_6_5 + B_Mat[6,6]*u_pred_6_6 + B_Mat[6,7]*u_pred_6_7;
x_pred_7_7 := A_Mat[7,0]*x_pred_6_0 + A_Mat[7,1]*x_pred_6_1 + A_Mat[7,2]*x_pred_6_2 + A_Mat[7,3]*x_pred_6_3 + A_Mat[7,4]*x_pred_6_4 + A_Mat[7,5]*x_pred_6_5 + A_Mat[7,6]*x_pred_6_6 + A_Mat[7,7]*x_pred_6_7 + B_Mat[7,0]*u_pred_6_0 + B_Mat[7,1]*u_pred_6_1 + B_Mat[7,2]*u_pred_6_2 + B_Mat[7,3]*u_pred_6_3 + B_Mat[7,4]*u_pred_6_4 + B_Mat[7,5]*u_pred_6_5 + B_Mat[7,6]*u_pred_6_6 + B_Mat[7,7]*u_pred_6_7;
(* Horizon Step k = 7 -> 8 *)
x_pred_8_0 := A_Mat[0,0]*x_pred_7_0 + A_Mat[0,1]*x_pred_7_1 + A_Mat[0,2]*x_pred_7_2 + A_Mat[0,3]*x_pred_7_3 + A_Mat[0,4]*x_pred_7_4 + A_Mat[0,5]*x_pred_7_5 + A_Mat[0,6]*x_pred_7_6 + A_Mat[0,7]*x_pred_7_7 + B_Mat[0,0]*u_pred_7_0 + B_Mat[0,1]*u_pred_7_1 + B_Mat[0,2]*u_pred_7_2 + B_Mat[0,3]*u_pred_7_3 + B_Mat[0,4]*u_pred_7_4 + B_Mat[0,5]*u_pred_7_5 + B_Mat[0,6]*u_pred_7_6 + B_Mat[0,7]*u_pred_7_7;
x_pred_8_1 := A_Mat[1,0]*x_pred_7_0 + A_Mat[1,1]*x_pred_7_1 + A_Mat[1,2]*x_pred_7_2 + A_Mat[1,3]*x_pred_7_3 + A_Mat[1,4]*x_pred_7_4 + A_Mat[1,5]*x_pred_7_5 + A_Mat[1,6]*x_pred_7_6 + A_Mat[1,7]*x_pred_7_7 + B_Mat[1,0]*u_pred_7_0 + B_Mat[1,1]*u_pred_7_1 + B_Mat[1,2]*u_pred_7_2 + B_Mat[1,3]*u_pred_7_3 + B_Mat[1,4]*u_pred_7_4 + B_Mat[1,5]*u_pred_7_5 + B_Mat[1,6]*u_pred_7_6 + B_Mat[1,7]*u_pred_7_7;
x_pred_8_2 := A_Mat[2,0]*x_pred_7_0 + A_Mat[2,1]*x_pred_7_1 + A_Mat[2,2]*x_pred_7_2 + A_Mat[2,3]*x_pred_7_3 + A_Mat[2,4]*x_pred_7_4 + A_Mat[2,5]*x_pred_7_5 + A_Mat[2,6]*x_pred_7_6 + A_Mat[2,7]*x_pred_7_7 + B_Mat[2,0]*u_pred_7_0 + B_Mat[2,1]*u_pred_7_1 + B_Mat[2,2]*u_pred_7_2 + B_Mat[2,3]*u_pred_7_3 + B_Mat[2,4]*u_pred_7_4 + B_Mat[2,5]*u_pred_7_5 + B_Mat[2,6]*u_pred_7_6 + B_Mat[2,7]*u_pred_7_7;
x_pred_8_3 := A_Mat[3,0]*x_pred_7_0 + A_Mat[3,1]*x_pred_7_1 + A_Mat[3,2]*x_pred_7_2 + A_Mat[3,3]*x_pred_7_3 + A_Mat[3,4]*x_pred_7_4 + A_Mat[3,5]*x_pred_7_5 + A_Mat[3,6]*x_pred_7_6 + A_Mat[3,7]*x_pred_7_7 + B_Mat[3,0]*u_pred_7_0 + B_Mat[3,1]*u_pred_7_1 + B_Mat[3,2]*u_pred_7_2 + B_Mat[3,3]*u_pred_7_3 + B_Mat[3,4]*u_pred_7_4 + B_Mat[3,5]*u_pred_7_5 + B_Mat[3,6]*u_pred_7_6 + B_Mat[3,7]*u_pred_7_7;
x_pred_8_4 := A_Mat[4,0]*x_pred_7_0 + A_Mat[4,1]*x_pred_7_1 + A_Mat[4,2]*x_pred_7_2 + A_Mat[4,3]*x_pred_7_3 + A_Mat[4,4]*x_pred_7_4 + A_Mat[4,5]*x_pred_7_5 + A_Mat[4,6]*x_pred_7_6 + A_Mat[4,7]*x_pred_7_7 + B_Mat[4,0]*u_pred_7_0 + B_Mat[4,1]*u_pred_7_1 + B_Mat[4,2]*u_pred_7_2 + B_Mat[4,3]*u_pred_7_3 + B_Mat[4,4]*u_pred_7_4 + B_Mat[4,5]*u_pred_7_5 + B_Mat[4,6]*u_pred_7_6 + B_Mat[4,7]*u_pred_7_7;
x_pred_8_5 := A_Mat[5,0]*x_pred_7_0 + A_Mat[5,1]*x_pred_7_1 + A_Mat[5,2]*x_pred_7_2 + A_Mat[5,3]*x_pred_7_3 + A_Mat[5,4]*x_pred_7_4 + A_Mat[5,5]*x_pred_7_5 + A_Mat[5,6]*x_pred_7_6 + A_Mat[5,7]*x_pred_7_7 + B_Mat[5,0]*u_pred_7_0 + B_Mat[5,1]*u_pred_7_1 + B_Mat[5,2]*u_pred_7_2 + B_Mat[5,3]*u_pred_7_3 + B_Mat[5,4]*u_pred_7_4 + B_Mat[5,5]*u_pred_7_5 + B_Mat[5,6]*u_pred_7_6 + B_Mat[5,7]*u_pred_7_7;
x_pred_8_6 := A_Mat[6,0]*x_pred_7_0 + A_Mat[6,1]*x_pred_7_1 + A_Mat[6,2]*x_pred_7_2 + A_Mat[6,3]*x_pred_7_3 + A_Mat[6,4]*x_pred_7_4 + A_Mat[6,5]*x_pred_7_5 + A_Mat[6,6]*x_pred_7_6 + A_Mat[6,7]*x_pred_7_7 + B_Mat[6,0]*u_pred_7_0 + B_Mat[6,1]*u_pred_7_1 + B_Mat[6,2]*u_pred_7_2 + B_Mat[6,3]*u_pred_7_3 + B_Mat[6,4]*u_pred_7_4 + B_Mat[6,5]*u_pred_7_5 + B_Mat[6,6]*u_pred_7_6 + B_Mat[6,7]*u_pred_7_7;
x_pred_8_7 := A_Mat[7,0]*x_pred_7_0 + A_Mat[7,1]*x_pred_7_1 + A_Mat[7,2]*x_pred_7_2 + A_Mat[7,3]*x_pred_7_3 + A_Mat[7,4]*x_pred_7_4 + A_Mat[7,5]*x_pred_7_5 + A_Mat[7,6]*x_pred_7_6 + A_Mat[7,7]*x_pred_7_7 + B_Mat[7,0]*u_pred_7_0 + B_Mat[7,1]*u_pred_7_1 + B_Mat[7,2]*u_pred_7_2 + B_Mat[7,3]*u_pred_7_3 + B_Mat[7,4]*u_pred_7_4 + B_Mat[7,5]*u_pred_7_5 + B_Mat[7,6]*u_pred_7_6 + B_Mat[7,7]*u_pred_7_7;

(* --- Pass 1.B: Terminal Adjoint Co-State lam_8 = P * (x_8 - x_ref) --- *)
lam_8_0 := P_Mat[0,0]*(x_pred_8_0 - x_ref_0) + P_Mat[0,1]*(x_pred_8_1 - x_ref_1) + P_Mat[0,2]*(x_pred_8_2 - x_ref_2) + P_Mat[0,3]*(x_pred_8_3 - x_ref_3) + P_Mat[0,4]*(x_pred_8_4 - x_ref_4) + P_Mat[0,5]*(x_pred_8_5 - x_ref_5) + P_Mat[0,6]*(x_pred_8_6 - x_ref_6) + P_Mat[0,7]*(x_pred_8_7 - x_ref_7);
lam_8_1 := P_Mat[1,0]*(x_pred_8_0 - x_ref_0) + P_Mat[1,1]*(x_pred_8_1 - x_ref_1) + P_Mat[1,2]*(x_pred_8_2 - x_ref_2) + P_Mat[1,3]*(x_pred_8_3 - x_ref_3) + P_Mat[1,4]*(x_pred_8_4 - x_ref_4) + P_Mat[1,5]*(x_pred_8_5 - x_ref_5) + P_Mat[1,6]*(x_pred_8_6 - x_ref_6) + P_Mat[1,7]*(x_pred_8_7 - x_ref_7);
lam_8_2 := P_Mat[2,0]*(x_pred_8_0 - x_ref_0) + P_Mat[2,1]*(x_pred_8_1 - x_ref_1) + P_Mat[2,2]*(x_pred_8_2 - x_ref_2) + P_Mat[2,3]*(x_pred_8_3 - x_ref_3) + P_Mat[2,4]*(x_pred_8_4 - x_ref_4) + P_Mat[2,5]*(x_pred_8_5 - x_ref_5) + P_Mat[2,6]*(x_pred_8_6 - x_ref_6) + P_Mat[2,7]*(x_pred_8_7 - x_ref_7);
lam_8_3 := P_Mat[3,0]*(x_pred_8_0 - x_ref_0) + P_Mat[3,1]*(x_pred_8_1 - x_ref_1) + P_Mat[3,2]*(x_pred_8_2 - x_ref_2) + P_Mat[3,3]*(x_pred_8_3 - x_ref_3) + P_Mat[3,4]*(x_pred_8_4 - x_ref_4) + P_Mat[3,5]*(x_pred_8_5 - x_ref_5) + P_Mat[3,6]*(x_pred_8_6 - x_ref_6) + P_Mat[3,7]*(x_pred_8_7 - x_ref_7);
lam_8_4 := P_Mat[4,0]*(x_pred_8_0 - x_ref_0) + P_Mat[4,1]*(x_pred_8_1 - x_ref_1) + P_Mat[4,2]*(x_pred_8_2 - x_ref_2) + P_Mat[4,3]*(x_pred_8_3 - x_ref_3) + P_Mat[4,4]*(x_pred_8_4 - x_ref_4) + P_Mat[4,5]*(x_pred_8_5 - x_ref_5) + P_Mat[4,6]*(x_pred_8_6 - x_ref_6) + P_Mat[4,7]*(x_pred_8_7 - x_ref_7);
lam_8_5 := P_Mat[5,0]*(x_pred_8_0 - x_ref_0) + P_Mat[5,1]*(x_pred_8_1 - x_ref_1) + P_Mat[5,2]*(x_pred_8_2 - x_ref_2) + P_Mat[5,3]*(x_pred_8_3 - x_ref_3) + P_Mat[5,4]*(x_pred_8_4 - x_ref_4) + P_Mat[5,5]*(x_pred_8_5 - x_ref_5) + P_Mat[5,6]*(x_pred_8_6 - x_ref_6) + P_Mat[5,7]*(x_pred_8_7 - x_ref_7);
lam_8_6 := P_Mat[6,0]*(x_pred_8_0 - x_ref_0) + P_Mat[6,1]*(x_pred_8_1 - x_ref_1) + P_Mat[6,2]*(x_pred_8_2 - x_ref_2) + P_Mat[6,3]*(x_pred_8_3 - x_ref_3) + P_Mat[6,4]*(x_pred_8_4 - x_ref_4) + P_Mat[6,5]*(x_pred_8_5 - x_ref_5) + P_Mat[6,6]*(x_pred_8_6 - x_ref_6) + P_Mat[6,7]*(x_pred_8_7 - x_ref_7);
lam_8_7 := P_Mat[7,0]*(x_pred_8_0 - x_ref_0) + P_Mat[7,1]*(x_pred_8_1 - x_ref_1) + P_Mat[7,2]*(x_pred_8_2 - x_ref_2) + P_Mat[7,3]*(x_pred_8_3 - x_ref_3) + P_Mat[7,4]*(x_pred_8_4 - x_ref_4) + P_Mat[7,5]*(x_pred_8_5 - x_ref_5) + P_Mat[7,6]*(x_pred_8_6 - x_ref_6) + P_Mat[7,7]*(x_pred_8_7 - x_ref_7);

(* --- Pass 1.C: Backward Adjoint Sweep lam_k = Q*(x_k - x_ref) + A^T * lam_{k+1} (k = 7..0) --- *)
(* Adjoint Step k = 7 *)
lam_7_0 := Q_Mat[0,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,0]*lam_8_0 + A_Mat[1,0]*lam_8_1 + A_Mat[2,0]*lam_8_2 + A_Mat[3,0]*lam_8_3 + A_Mat[4,0]*lam_8_4 + A_Mat[5,0]*lam_8_5 + A_Mat[6,0]*lam_8_6 + A_Mat[7,0]*lam_8_7;
lam_7_1 := Q_Mat[1,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,1]*lam_8_0 + A_Mat[1,1]*lam_8_1 + A_Mat[2,1]*lam_8_2 + A_Mat[3,1]*lam_8_3 + A_Mat[4,1]*lam_8_4 + A_Mat[5,1]*lam_8_5 + A_Mat[6,1]*lam_8_6 + A_Mat[7,1]*lam_8_7;
lam_7_2 := Q_Mat[2,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,2]*lam_8_0 + A_Mat[1,2]*lam_8_1 + A_Mat[2,2]*lam_8_2 + A_Mat[3,2]*lam_8_3 + A_Mat[4,2]*lam_8_4 + A_Mat[5,2]*lam_8_5 + A_Mat[6,2]*lam_8_6 + A_Mat[7,2]*lam_8_7;
lam_7_3 := Q_Mat[3,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,3]*lam_8_0 + A_Mat[1,3]*lam_8_1 + A_Mat[2,3]*lam_8_2 + A_Mat[3,3]*lam_8_3 + A_Mat[4,3]*lam_8_4 + A_Mat[5,3]*lam_8_5 + A_Mat[6,3]*lam_8_6 + A_Mat[7,3]*lam_8_7;
lam_7_4 := Q_Mat[4,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,4]*lam_8_0 + A_Mat[1,4]*lam_8_1 + A_Mat[2,4]*lam_8_2 + A_Mat[3,4]*lam_8_3 + A_Mat[4,4]*lam_8_4 + A_Mat[5,4]*lam_8_5 + A_Mat[6,4]*lam_8_6 + A_Mat[7,4]*lam_8_7;
lam_7_5 := Q_Mat[5,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,5]*lam_8_0 + A_Mat[1,5]*lam_8_1 + A_Mat[2,5]*lam_8_2 + A_Mat[3,5]*lam_8_3 + A_Mat[4,5]*lam_8_4 + A_Mat[5,5]*lam_8_5 + A_Mat[6,5]*lam_8_6 + A_Mat[7,5]*lam_8_7;
lam_7_6 := Q_Mat[6,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,6]*lam_8_0 + A_Mat[1,6]*lam_8_1 + A_Mat[2,6]*lam_8_2 + A_Mat[3,6]*lam_8_3 + A_Mat[4,6]*lam_8_4 + A_Mat[5,6]*lam_8_5 + A_Mat[6,6]*lam_8_6 + A_Mat[7,6]*lam_8_7;
lam_7_7 := Q_Mat[7,0]*(x_pred_7_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_7_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_7_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_7_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_7_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_7_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_7_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_7_7 - x_ref_7) + A_Mat[0,7]*lam_8_0 + A_Mat[1,7]*lam_8_1 + A_Mat[2,7]*lam_8_2 + A_Mat[3,7]*lam_8_3 + A_Mat[4,7]*lam_8_4 + A_Mat[5,7]*lam_8_5 + A_Mat[6,7]*lam_8_6 + A_Mat[7,7]*lam_8_7;
(* Adjoint Step k = 6 *)
lam_6_0 := Q_Mat[0,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,0]*lam_7_0 + A_Mat[1,0]*lam_7_1 + A_Mat[2,0]*lam_7_2 + A_Mat[3,0]*lam_7_3 + A_Mat[4,0]*lam_7_4 + A_Mat[5,0]*lam_7_5 + A_Mat[6,0]*lam_7_6 + A_Mat[7,0]*lam_7_7;
lam_6_1 := Q_Mat[1,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,1]*lam_7_0 + A_Mat[1,1]*lam_7_1 + A_Mat[2,1]*lam_7_2 + A_Mat[3,1]*lam_7_3 + A_Mat[4,1]*lam_7_4 + A_Mat[5,1]*lam_7_5 + A_Mat[6,1]*lam_7_6 + A_Mat[7,1]*lam_7_7;
lam_6_2 := Q_Mat[2,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,2]*lam_7_0 + A_Mat[1,2]*lam_7_1 + A_Mat[2,2]*lam_7_2 + A_Mat[3,2]*lam_7_3 + A_Mat[4,2]*lam_7_4 + A_Mat[5,2]*lam_7_5 + A_Mat[6,2]*lam_7_6 + A_Mat[7,2]*lam_7_7;
lam_6_3 := Q_Mat[3,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,3]*lam_7_0 + A_Mat[1,3]*lam_7_1 + A_Mat[2,3]*lam_7_2 + A_Mat[3,3]*lam_7_3 + A_Mat[4,3]*lam_7_4 + A_Mat[5,3]*lam_7_5 + A_Mat[6,3]*lam_7_6 + A_Mat[7,3]*lam_7_7;
lam_6_4 := Q_Mat[4,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,4]*lam_7_0 + A_Mat[1,4]*lam_7_1 + A_Mat[2,4]*lam_7_2 + A_Mat[3,4]*lam_7_3 + A_Mat[4,4]*lam_7_4 + A_Mat[5,4]*lam_7_5 + A_Mat[6,4]*lam_7_6 + A_Mat[7,4]*lam_7_7;
lam_6_5 := Q_Mat[5,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,5]*lam_7_0 + A_Mat[1,5]*lam_7_1 + A_Mat[2,5]*lam_7_2 + A_Mat[3,5]*lam_7_3 + A_Mat[4,5]*lam_7_4 + A_Mat[5,5]*lam_7_5 + A_Mat[6,5]*lam_7_6 + A_Mat[7,5]*lam_7_7;
lam_6_6 := Q_Mat[6,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,6]*lam_7_0 + A_Mat[1,6]*lam_7_1 + A_Mat[2,6]*lam_7_2 + A_Mat[3,6]*lam_7_3 + A_Mat[4,6]*lam_7_4 + A_Mat[5,6]*lam_7_5 + A_Mat[6,6]*lam_7_6 + A_Mat[7,6]*lam_7_7;
lam_6_7 := Q_Mat[7,0]*(x_pred_6_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_6_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_6_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_6_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_6_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_6_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_6_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_6_7 - x_ref_7) + A_Mat[0,7]*lam_7_0 + A_Mat[1,7]*lam_7_1 + A_Mat[2,7]*lam_7_2 + A_Mat[3,7]*lam_7_3 + A_Mat[4,7]*lam_7_4 + A_Mat[5,7]*lam_7_5 + A_Mat[6,7]*lam_7_6 + A_Mat[7,7]*lam_7_7;
(* Adjoint Step k = 5 *)
lam_5_0 := Q_Mat[0,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,0]*lam_6_0 + A_Mat[1,0]*lam_6_1 + A_Mat[2,0]*lam_6_2 + A_Mat[3,0]*lam_6_3 + A_Mat[4,0]*lam_6_4 + A_Mat[5,0]*lam_6_5 + A_Mat[6,0]*lam_6_6 + A_Mat[7,0]*lam_6_7;
lam_5_1 := Q_Mat[1,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,1]*lam_6_0 + A_Mat[1,1]*lam_6_1 + A_Mat[2,1]*lam_6_2 + A_Mat[3,1]*lam_6_3 + A_Mat[4,1]*lam_6_4 + A_Mat[5,1]*lam_6_5 + A_Mat[6,1]*lam_6_6 + A_Mat[7,1]*lam_6_7;
lam_5_2 := Q_Mat[2,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,2]*lam_6_0 + A_Mat[1,2]*lam_6_1 + A_Mat[2,2]*lam_6_2 + A_Mat[3,2]*lam_6_3 + A_Mat[4,2]*lam_6_4 + A_Mat[5,2]*lam_6_5 + A_Mat[6,2]*lam_6_6 + A_Mat[7,2]*lam_6_7;
lam_5_3 := Q_Mat[3,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,3]*lam_6_0 + A_Mat[1,3]*lam_6_1 + A_Mat[2,3]*lam_6_2 + A_Mat[3,3]*lam_6_3 + A_Mat[4,3]*lam_6_4 + A_Mat[5,3]*lam_6_5 + A_Mat[6,3]*lam_6_6 + A_Mat[7,3]*lam_6_7;
lam_5_4 := Q_Mat[4,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,4]*lam_6_0 + A_Mat[1,4]*lam_6_1 + A_Mat[2,4]*lam_6_2 + A_Mat[3,4]*lam_6_3 + A_Mat[4,4]*lam_6_4 + A_Mat[5,4]*lam_6_5 + A_Mat[6,4]*lam_6_6 + A_Mat[7,4]*lam_6_7;
lam_5_5 := Q_Mat[5,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,5]*lam_6_0 + A_Mat[1,5]*lam_6_1 + A_Mat[2,5]*lam_6_2 + A_Mat[3,5]*lam_6_3 + A_Mat[4,5]*lam_6_4 + A_Mat[5,5]*lam_6_5 + A_Mat[6,5]*lam_6_6 + A_Mat[7,5]*lam_6_7;
lam_5_6 := Q_Mat[6,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,6]*lam_6_0 + A_Mat[1,6]*lam_6_1 + A_Mat[2,6]*lam_6_2 + A_Mat[3,6]*lam_6_3 + A_Mat[4,6]*lam_6_4 + A_Mat[5,6]*lam_6_5 + A_Mat[6,6]*lam_6_6 + A_Mat[7,6]*lam_6_7;
lam_5_7 := Q_Mat[7,0]*(x_pred_5_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_5_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_5_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_5_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_5_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_5_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_5_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_5_7 - x_ref_7) + A_Mat[0,7]*lam_6_0 + A_Mat[1,7]*lam_6_1 + A_Mat[2,7]*lam_6_2 + A_Mat[3,7]*lam_6_3 + A_Mat[4,7]*lam_6_4 + A_Mat[5,7]*lam_6_5 + A_Mat[6,7]*lam_6_6 + A_Mat[7,7]*lam_6_7;
(* Adjoint Step k = 4 *)
lam_4_0 := Q_Mat[0,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,0]*lam_5_0 + A_Mat[1,0]*lam_5_1 + A_Mat[2,0]*lam_5_2 + A_Mat[3,0]*lam_5_3 + A_Mat[4,0]*lam_5_4 + A_Mat[5,0]*lam_5_5 + A_Mat[6,0]*lam_5_6 + A_Mat[7,0]*lam_5_7;
lam_4_1 := Q_Mat[1,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,1]*lam_5_0 + A_Mat[1,1]*lam_5_1 + A_Mat[2,1]*lam_5_2 + A_Mat[3,1]*lam_5_3 + A_Mat[4,1]*lam_5_4 + A_Mat[5,1]*lam_5_5 + A_Mat[6,1]*lam_5_6 + A_Mat[7,1]*lam_5_7;
lam_4_2 := Q_Mat[2,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,2]*lam_5_0 + A_Mat[1,2]*lam_5_1 + A_Mat[2,2]*lam_5_2 + A_Mat[3,2]*lam_5_3 + A_Mat[4,2]*lam_5_4 + A_Mat[5,2]*lam_5_5 + A_Mat[6,2]*lam_5_6 + A_Mat[7,2]*lam_5_7;
lam_4_3 := Q_Mat[3,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,3]*lam_5_0 + A_Mat[1,3]*lam_5_1 + A_Mat[2,3]*lam_5_2 + A_Mat[3,3]*lam_5_3 + A_Mat[4,3]*lam_5_4 + A_Mat[5,3]*lam_5_5 + A_Mat[6,3]*lam_5_6 + A_Mat[7,3]*lam_5_7;
lam_4_4 := Q_Mat[4,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,4]*lam_5_0 + A_Mat[1,4]*lam_5_1 + A_Mat[2,4]*lam_5_2 + A_Mat[3,4]*lam_5_3 + A_Mat[4,4]*lam_5_4 + A_Mat[5,4]*lam_5_5 + A_Mat[6,4]*lam_5_6 + A_Mat[7,4]*lam_5_7;
lam_4_5 := Q_Mat[5,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,5]*lam_5_0 + A_Mat[1,5]*lam_5_1 + A_Mat[2,5]*lam_5_2 + A_Mat[3,5]*lam_5_3 + A_Mat[4,5]*lam_5_4 + A_Mat[5,5]*lam_5_5 + A_Mat[6,5]*lam_5_6 + A_Mat[7,5]*lam_5_7;
lam_4_6 := Q_Mat[6,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,6]*lam_5_0 + A_Mat[1,6]*lam_5_1 + A_Mat[2,6]*lam_5_2 + A_Mat[3,6]*lam_5_3 + A_Mat[4,6]*lam_5_4 + A_Mat[5,6]*lam_5_5 + A_Mat[6,6]*lam_5_6 + A_Mat[7,6]*lam_5_7;
lam_4_7 := Q_Mat[7,0]*(x_pred_4_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_4_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_4_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_4_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_4_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_4_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_4_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_4_7 - x_ref_7) + A_Mat[0,7]*lam_5_0 + A_Mat[1,7]*lam_5_1 + A_Mat[2,7]*lam_5_2 + A_Mat[3,7]*lam_5_3 + A_Mat[4,7]*lam_5_4 + A_Mat[5,7]*lam_5_5 + A_Mat[6,7]*lam_5_6 + A_Mat[7,7]*lam_5_7;
(* Adjoint Step k = 3 *)
lam_3_0 := Q_Mat[0,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,0]*lam_4_0 + A_Mat[1,0]*lam_4_1 + A_Mat[2,0]*lam_4_2 + A_Mat[3,0]*lam_4_3 + A_Mat[4,0]*lam_4_4 + A_Mat[5,0]*lam_4_5 + A_Mat[6,0]*lam_4_6 + A_Mat[7,0]*lam_4_7;
lam_3_1 := Q_Mat[1,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,1]*lam_4_0 + A_Mat[1,1]*lam_4_1 + A_Mat[2,1]*lam_4_2 + A_Mat[3,1]*lam_4_3 + A_Mat[4,1]*lam_4_4 + A_Mat[5,1]*lam_4_5 + A_Mat[6,1]*lam_4_6 + A_Mat[7,1]*lam_4_7;
lam_3_2 := Q_Mat[2,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,2]*lam_4_0 + A_Mat[1,2]*lam_4_1 + A_Mat[2,2]*lam_4_2 + A_Mat[3,2]*lam_4_3 + A_Mat[4,2]*lam_4_4 + A_Mat[5,2]*lam_4_5 + A_Mat[6,2]*lam_4_6 + A_Mat[7,2]*lam_4_7;
lam_3_3 := Q_Mat[3,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,3]*lam_4_0 + A_Mat[1,3]*lam_4_1 + A_Mat[2,3]*lam_4_2 + A_Mat[3,3]*lam_4_3 + A_Mat[4,3]*lam_4_4 + A_Mat[5,3]*lam_4_5 + A_Mat[6,3]*lam_4_6 + A_Mat[7,3]*lam_4_7;
lam_3_4 := Q_Mat[4,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,4]*lam_4_0 + A_Mat[1,4]*lam_4_1 + A_Mat[2,4]*lam_4_2 + A_Mat[3,4]*lam_4_3 + A_Mat[4,4]*lam_4_4 + A_Mat[5,4]*lam_4_5 + A_Mat[6,4]*lam_4_6 + A_Mat[7,4]*lam_4_7;
lam_3_5 := Q_Mat[5,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,5]*lam_4_0 + A_Mat[1,5]*lam_4_1 + A_Mat[2,5]*lam_4_2 + A_Mat[3,5]*lam_4_3 + A_Mat[4,5]*lam_4_4 + A_Mat[5,5]*lam_4_5 + A_Mat[6,5]*lam_4_6 + A_Mat[7,5]*lam_4_7;
lam_3_6 := Q_Mat[6,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,6]*lam_4_0 + A_Mat[1,6]*lam_4_1 + A_Mat[2,6]*lam_4_2 + A_Mat[3,6]*lam_4_3 + A_Mat[4,6]*lam_4_4 + A_Mat[5,6]*lam_4_5 + A_Mat[6,6]*lam_4_6 + A_Mat[7,6]*lam_4_7;
lam_3_7 := Q_Mat[7,0]*(x_pred_3_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_3_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_3_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_3_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_3_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_3_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_3_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_3_7 - x_ref_7) + A_Mat[0,7]*lam_4_0 + A_Mat[1,7]*lam_4_1 + A_Mat[2,7]*lam_4_2 + A_Mat[3,7]*lam_4_3 + A_Mat[4,7]*lam_4_4 + A_Mat[5,7]*lam_4_5 + A_Mat[6,7]*lam_4_6 + A_Mat[7,7]*lam_4_7;
(* Adjoint Step k = 2 *)
lam_2_0 := Q_Mat[0,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,0]*lam_3_0 + A_Mat[1,0]*lam_3_1 + A_Mat[2,0]*lam_3_2 + A_Mat[3,0]*lam_3_3 + A_Mat[4,0]*lam_3_4 + A_Mat[5,0]*lam_3_5 + A_Mat[6,0]*lam_3_6 + A_Mat[7,0]*lam_3_7;
lam_2_1 := Q_Mat[1,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,1]*lam_3_0 + A_Mat[1,1]*lam_3_1 + A_Mat[2,1]*lam_3_2 + A_Mat[3,1]*lam_3_3 + A_Mat[4,1]*lam_3_4 + A_Mat[5,1]*lam_3_5 + A_Mat[6,1]*lam_3_6 + A_Mat[7,1]*lam_3_7;
lam_2_2 := Q_Mat[2,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,2]*lam_3_0 + A_Mat[1,2]*lam_3_1 + A_Mat[2,2]*lam_3_2 + A_Mat[3,2]*lam_3_3 + A_Mat[4,2]*lam_3_4 + A_Mat[5,2]*lam_3_5 + A_Mat[6,2]*lam_3_6 + A_Mat[7,2]*lam_3_7;
lam_2_3 := Q_Mat[3,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,3]*lam_3_0 + A_Mat[1,3]*lam_3_1 + A_Mat[2,3]*lam_3_2 + A_Mat[3,3]*lam_3_3 + A_Mat[4,3]*lam_3_4 + A_Mat[5,3]*lam_3_5 + A_Mat[6,3]*lam_3_6 + A_Mat[7,3]*lam_3_7;
lam_2_4 := Q_Mat[4,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,4]*lam_3_0 + A_Mat[1,4]*lam_3_1 + A_Mat[2,4]*lam_3_2 + A_Mat[3,4]*lam_3_3 + A_Mat[4,4]*lam_3_4 + A_Mat[5,4]*lam_3_5 + A_Mat[6,4]*lam_3_6 + A_Mat[7,4]*lam_3_7;
lam_2_5 := Q_Mat[5,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,5]*lam_3_0 + A_Mat[1,5]*lam_3_1 + A_Mat[2,5]*lam_3_2 + A_Mat[3,5]*lam_3_3 + A_Mat[4,5]*lam_3_4 + A_Mat[5,5]*lam_3_5 + A_Mat[6,5]*lam_3_6 + A_Mat[7,5]*lam_3_7;
lam_2_6 := Q_Mat[6,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,6]*lam_3_0 + A_Mat[1,6]*lam_3_1 + A_Mat[2,6]*lam_3_2 + A_Mat[3,6]*lam_3_3 + A_Mat[4,6]*lam_3_4 + A_Mat[5,6]*lam_3_5 + A_Mat[6,6]*lam_3_6 + A_Mat[7,6]*lam_3_7;
lam_2_7 := Q_Mat[7,0]*(x_pred_2_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_2_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_2_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_2_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_2_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_2_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_2_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_2_7 - x_ref_7) + A_Mat[0,7]*lam_3_0 + A_Mat[1,7]*lam_3_1 + A_Mat[2,7]*lam_3_2 + A_Mat[3,7]*lam_3_3 + A_Mat[4,7]*lam_3_4 + A_Mat[5,7]*lam_3_5 + A_Mat[6,7]*lam_3_6 + A_Mat[7,7]*lam_3_7;
(* Adjoint Step k = 1 *)
lam_1_0 := Q_Mat[0,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,0]*lam_2_0 + A_Mat[1,0]*lam_2_1 + A_Mat[2,0]*lam_2_2 + A_Mat[3,0]*lam_2_3 + A_Mat[4,0]*lam_2_4 + A_Mat[5,0]*lam_2_5 + A_Mat[6,0]*lam_2_6 + A_Mat[7,0]*lam_2_7;
lam_1_1 := Q_Mat[1,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,1]*lam_2_0 + A_Mat[1,1]*lam_2_1 + A_Mat[2,1]*lam_2_2 + A_Mat[3,1]*lam_2_3 + A_Mat[4,1]*lam_2_4 + A_Mat[5,1]*lam_2_5 + A_Mat[6,1]*lam_2_6 + A_Mat[7,1]*lam_2_7;
lam_1_2 := Q_Mat[2,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,2]*lam_2_0 + A_Mat[1,2]*lam_2_1 + A_Mat[2,2]*lam_2_2 + A_Mat[3,2]*lam_2_3 + A_Mat[4,2]*lam_2_4 + A_Mat[5,2]*lam_2_5 + A_Mat[6,2]*lam_2_6 + A_Mat[7,2]*lam_2_7;
lam_1_3 := Q_Mat[3,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,3]*lam_2_0 + A_Mat[1,3]*lam_2_1 + A_Mat[2,3]*lam_2_2 + A_Mat[3,3]*lam_2_3 + A_Mat[4,3]*lam_2_4 + A_Mat[5,3]*lam_2_5 + A_Mat[6,3]*lam_2_6 + A_Mat[7,3]*lam_2_7;
lam_1_4 := Q_Mat[4,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,4]*lam_2_0 + A_Mat[1,4]*lam_2_1 + A_Mat[2,4]*lam_2_2 + A_Mat[3,4]*lam_2_3 + A_Mat[4,4]*lam_2_4 + A_Mat[5,4]*lam_2_5 + A_Mat[6,4]*lam_2_6 + A_Mat[7,4]*lam_2_7;
lam_1_5 := Q_Mat[5,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,5]*lam_2_0 + A_Mat[1,5]*lam_2_1 + A_Mat[2,5]*lam_2_2 + A_Mat[3,5]*lam_2_3 + A_Mat[4,5]*lam_2_4 + A_Mat[5,5]*lam_2_5 + A_Mat[6,5]*lam_2_6 + A_Mat[7,5]*lam_2_7;
lam_1_6 := Q_Mat[6,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,6]*lam_2_0 + A_Mat[1,6]*lam_2_1 + A_Mat[2,6]*lam_2_2 + A_Mat[3,6]*lam_2_3 + A_Mat[4,6]*lam_2_4 + A_Mat[5,6]*lam_2_5 + A_Mat[6,6]*lam_2_6 + A_Mat[7,6]*lam_2_7;
lam_1_7 := Q_Mat[7,0]*(x_pred_1_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_1_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_1_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_1_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_1_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_1_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_1_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_1_7 - x_ref_7) + A_Mat[0,7]*lam_2_0 + A_Mat[1,7]*lam_2_1 + A_Mat[2,7]*lam_2_2 + A_Mat[3,7]*lam_2_3 + A_Mat[4,7]*lam_2_4 + A_Mat[5,7]*lam_2_5 + A_Mat[6,7]*lam_2_6 + A_Mat[7,7]*lam_2_7;
(* Adjoint Step k = 0 *)
lam_0_0 := Q_Mat[0,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[0,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[0,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[0,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[0,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[0,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[0,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[0,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,0]*lam_1_0 + A_Mat[1,0]*lam_1_1 + A_Mat[2,0]*lam_1_2 + A_Mat[3,0]*lam_1_3 + A_Mat[4,0]*lam_1_4 + A_Mat[5,0]*lam_1_5 + A_Mat[6,0]*lam_1_6 + A_Mat[7,0]*lam_1_7;
lam_0_1 := Q_Mat[1,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[1,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[1,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[1,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[1,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[1,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[1,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,1]*lam_1_0 + A_Mat[1,1]*lam_1_1 + A_Mat[2,1]*lam_1_2 + A_Mat[3,1]*lam_1_3 + A_Mat[4,1]*lam_1_4 + A_Mat[5,1]*lam_1_5 + A_Mat[6,1]*lam_1_6 + A_Mat[7,1]*lam_1_7;
lam_0_2 := Q_Mat[2,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[2,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[2,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[2,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[2,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[2,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[2,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,2]*lam_1_0 + A_Mat[1,2]*lam_1_1 + A_Mat[2,2]*lam_1_2 + A_Mat[3,2]*lam_1_3 + A_Mat[4,2]*lam_1_4 + A_Mat[5,2]*lam_1_5 + A_Mat[6,2]*lam_1_6 + A_Mat[7,2]*lam_1_7;
lam_0_3 := Q_Mat[3,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[3,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[3,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[3,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[3,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[3,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[3,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,3]*lam_1_0 + A_Mat[1,3]*lam_1_1 + A_Mat[2,3]*lam_1_2 + A_Mat[3,3]*lam_1_3 + A_Mat[4,3]*lam_1_4 + A_Mat[5,3]*lam_1_5 + A_Mat[6,3]*lam_1_6 + A_Mat[7,3]*lam_1_7;
lam_0_4 := Q_Mat[4,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[4,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[4,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[4,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[4,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[4,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[4,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,4]*lam_1_0 + A_Mat[1,4]*lam_1_1 + A_Mat[2,4]*lam_1_2 + A_Mat[3,4]*lam_1_3 + A_Mat[4,4]*lam_1_4 + A_Mat[5,4]*lam_1_5 + A_Mat[6,4]*lam_1_6 + A_Mat[7,4]*lam_1_7;
lam_0_5 := Q_Mat[5,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[5,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[5,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[5,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[5,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[5,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[5,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,5]*lam_1_0 + A_Mat[1,5]*lam_1_1 + A_Mat[2,5]*lam_1_2 + A_Mat[3,5]*lam_1_3 + A_Mat[4,5]*lam_1_4 + A_Mat[5,5]*lam_1_5 + A_Mat[6,5]*lam_1_6 + A_Mat[7,5]*lam_1_7;
lam_0_6 := Q_Mat[6,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[6,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[6,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[6,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[6,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[6,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[6,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,6]*lam_1_0 + A_Mat[1,6]*lam_1_1 + A_Mat[2,6]*lam_1_2 + A_Mat[3,6]*lam_1_3 + A_Mat[4,6]*lam_1_4 + A_Mat[5,6]*lam_1_5 + A_Mat[6,6]*lam_1_6 + A_Mat[7,6]*lam_1_7;
lam_0_7 := Q_Mat[7,0]*(x_pred_0_0 - x_ref_0) + Q_Mat[7,1]*(x_pred_0_1 - x_ref_1) + Q_Mat[7,2]*(x_pred_0_2 - x_ref_2) + Q_Mat[7,3]*(x_pred_0_3 - x_ref_3) + Q_Mat[7,4]*(x_pred_0_4 - x_ref_4) + Q_Mat[7,5]*(x_pred_0_5 - x_ref_5) + Q_Mat[7,6]*(x_pred_0_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_0_7 - x_ref_7) + A_Mat[0,7]*lam_1_0 + A_Mat[1,7]*lam_1_1 + A_Mat[2,7]*lam_1_2 + A_Mat[3,7]*lam_1_3 + A_Mat[4,7]*lam_1_4 + A_Mat[5,7]*lam_1_5 + A_Mat[6,7]*lam_1_6 + A_Mat[7,7]*lam_1_7;

(* --- Pass 1.D: Control Gradient grad_u_k = R*u_k + B^T*lam_{k+1} & Box Projection (k = 0..7) --- *)
(* Control Gradient & PGD Projection at Horizon Step k = 0 *)
grad_u_0_0 := R_Mat[0,0]*u_pred_0_0 + R_Mat[0,1]*u_pred_0_1 + R_Mat[0,2]*u_pred_0_2 + R_Mat[0,3]*u_pred_0_3 + R_Mat[0,4]*u_pred_0_4 + R_Mat[0,5]*u_pred_0_5 + R_Mat[0,6]*u_pred_0_6 + R_Mat[0,7]*u_pred_0_7 + B_Mat[0,0]*lam_1_0 + B_Mat[1,0]*lam_1_1 + B_Mat[2,0]*lam_1_2 + B_Mat[3,0]*lam_1_3 + B_Mat[4,0]*lam_1_4 + B_Mat[5,0]*lam_1_5 + B_Mat[6,0]*lam_1_6 + B_Mat[7,0]*lam_1_7;
u_pred_0_0 := u_pred_0_0 - rMpc_StepAlpha*grad_u_0_0;
IF u_pred_0_0 > u_max_0 THEN u_pred_0_0 := u_max_0; ELSIF u_pred_0_0 < u_min_0 THEN u_pred_0_0 := u_min_0; END_IF;
grad_u_0_1 := R_Mat[1,0]*u_pred_0_0 + R_Mat[1,1]*u_pred_0_1 + R_Mat[1,2]*u_pred_0_2 + R_Mat[1,3]*u_pred_0_3 + R_Mat[1,4]*u_pred_0_4 + R_Mat[1,5]*u_pred_0_5 + R_Mat[1,6]*u_pred_0_6 + R_Mat[1,7]*u_pred_0_7 + B_Mat[0,1]*lam_1_0 + B_Mat[1,1]*lam_1_1 + B_Mat[2,1]*lam_1_2 + B_Mat[3,1]*lam_1_3 + B_Mat[4,1]*lam_1_4 + B_Mat[5,1]*lam_1_5 + B_Mat[6,1]*lam_1_6 + B_Mat[7,1]*lam_1_7;
u_pred_0_1 := u_pred_0_1 - rMpc_StepAlpha*grad_u_0_1;
IF u_pred_0_1 > u_max_1 THEN u_pred_0_1 := u_max_1; ELSIF u_pred_0_1 < u_min_1 THEN u_pred_0_1 := u_min_1; END_IF;
grad_u_0_2 := R_Mat[2,0]*u_pred_0_0 + R_Mat[2,1]*u_pred_0_1 + R_Mat[2,2]*u_pred_0_2 + R_Mat[2,3]*u_pred_0_3 + R_Mat[2,4]*u_pred_0_4 + R_Mat[2,5]*u_pred_0_5 + R_Mat[2,6]*u_pred_0_6 + R_Mat[2,7]*u_pred_0_7 + B_Mat[0,2]*lam_1_0 + B_Mat[1,2]*lam_1_1 + B_Mat[2,2]*lam_1_2 + B_Mat[3,2]*lam_1_3 + B_Mat[4,2]*lam_1_4 + B_Mat[5,2]*lam_1_5 + B_Mat[6,2]*lam_1_6 + B_Mat[7,2]*lam_1_7;
u_pred_0_2 := u_pred_0_2 - rMpc_StepAlpha*grad_u_0_2;
IF u_pred_0_2 > u_max_2 THEN u_pred_0_2 := u_max_2; ELSIF u_pred_0_2 < u_min_2 THEN u_pred_0_2 := u_min_2; END_IF;
grad_u_0_3 := R_Mat[3,0]*u_pred_0_0 + R_Mat[3,1]*u_pred_0_1 + R_Mat[3,2]*u_pred_0_2 + R_Mat[3,3]*u_pred_0_3 + R_Mat[3,4]*u_pred_0_4 + R_Mat[3,5]*u_pred_0_5 + R_Mat[3,6]*u_pred_0_6 + R_Mat[3,7]*u_pred_0_7 + B_Mat[0,3]*lam_1_0 + B_Mat[1,3]*lam_1_1 + B_Mat[2,3]*lam_1_2 + B_Mat[3,3]*lam_1_3 + B_Mat[4,3]*lam_1_4 + B_Mat[5,3]*lam_1_5 + B_Mat[6,3]*lam_1_6 + B_Mat[7,3]*lam_1_7;
u_pred_0_3 := u_pred_0_3 - rMpc_StepAlpha*grad_u_0_3;
IF u_pred_0_3 > u_max_3 THEN u_pred_0_3 := u_max_3; ELSIF u_pred_0_3 < u_min_3 THEN u_pred_0_3 := u_min_3; END_IF;
grad_u_0_4 := R_Mat[4,0]*u_pred_0_0 + R_Mat[4,1]*u_pred_0_1 + R_Mat[4,2]*u_pred_0_2 + R_Mat[4,3]*u_pred_0_3 + R_Mat[4,4]*u_pred_0_4 + R_Mat[4,5]*u_pred_0_5 + R_Mat[4,6]*u_pred_0_6 + R_Mat[4,7]*u_pred_0_7 + B_Mat[0,4]*lam_1_0 + B_Mat[1,4]*lam_1_1 + B_Mat[2,4]*lam_1_2 + B_Mat[3,4]*lam_1_3 + B_Mat[4,4]*lam_1_4 + B_Mat[5,4]*lam_1_5 + B_Mat[6,4]*lam_1_6 + B_Mat[7,4]*lam_1_7;
u_pred_0_4 := u_pred_0_4 - rMpc_StepAlpha*grad_u_0_4;
IF u_pred_0_4 > u_max_4 THEN u_pred_0_4 := u_max_4; ELSIF u_pred_0_4 < u_min_4 THEN u_pred_0_4 := u_min_4; END_IF;
grad_u_0_5 := R_Mat[5,0]*u_pred_0_0 + R_Mat[5,1]*u_pred_0_1 + R_Mat[5,2]*u_pred_0_2 + R_Mat[5,3]*u_pred_0_3 + R_Mat[5,4]*u_pred_0_4 + R_Mat[5,5]*u_pred_0_5 + R_Mat[5,6]*u_pred_0_6 + R_Mat[5,7]*u_pred_0_7 + B_Mat[0,5]*lam_1_0 + B_Mat[1,5]*lam_1_1 + B_Mat[2,5]*lam_1_2 + B_Mat[3,5]*lam_1_3 + B_Mat[4,5]*lam_1_4 + B_Mat[5,5]*lam_1_5 + B_Mat[6,5]*lam_1_6 + B_Mat[7,5]*lam_1_7;
u_pred_0_5 := u_pred_0_5 - rMpc_StepAlpha*grad_u_0_5;
IF u_pred_0_5 > u_max_5 THEN u_pred_0_5 := u_max_5; ELSIF u_pred_0_5 < u_min_5 THEN u_pred_0_5 := u_min_5; END_IF;
grad_u_0_6 := R_Mat[6,0]*u_pred_0_0 + R_Mat[6,1]*u_pred_0_1 + R_Mat[6,2]*u_pred_0_2 + R_Mat[6,3]*u_pred_0_3 + R_Mat[6,4]*u_pred_0_4 + R_Mat[6,5]*u_pred_0_5 + R_Mat[6,6]*u_pred_0_6 + R_Mat[6,7]*u_pred_0_7 + B_Mat[0,6]*lam_1_0 + B_Mat[1,6]*lam_1_1 + B_Mat[2,6]*lam_1_2 + B_Mat[3,6]*lam_1_3 + B_Mat[4,6]*lam_1_4 + B_Mat[5,6]*lam_1_5 + B_Mat[6,6]*lam_1_6 + B_Mat[7,6]*lam_1_7;
u_pred_0_6 := u_pred_0_6 - rMpc_StepAlpha*grad_u_0_6;
IF u_pred_0_6 > u_max_6 THEN u_pred_0_6 := u_max_6; ELSIF u_pred_0_6 < u_min_6 THEN u_pred_0_6 := u_min_6; END_IF;
grad_u_0_7 := R_Mat[7,0]*u_pred_0_0 + R_Mat[7,1]*u_pred_0_1 + R_Mat[7,2]*u_pred_0_2 + R_Mat[7,3]*u_pred_0_3 + R_Mat[7,4]*u_pred_0_4 + R_Mat[7,5]*u_pred_0_5 + R_Mat[7,6]*u_pred_0_6 + R_Mat[7,7]*u_pred_0_7 + B_Mat[0,7]*lam_1_0 + B_Mat[1,7]*lam_1_1 + B_Mat[2,7]*lam_1_2 + B_Mat[3,7]*lam_1_3 + B_Mat[4,7]*lam_1_4 + B_Mat[5,7]*lam_1_5 + B_Mat[6,7]*lam_1_6 + B_Mat[7,7]*lam_1_7;
u_pred_0_7 := u_pred_0_7 - rMpc_StepAlpha*grad_u_0_7;
IF u_pred_0_7 > u_max_7 THEN u_pred_0_7 := u_max_7; ELSIF u_pred_0_7 < u_min_7 THEN u_pred_0_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 1 *)
grad_u_1_0 := R_Mat[0,0]*u_pred_1_0 + R_Mat[0,1]*u_pred_1_1 + R_Mat[0,2]*u_pred_1_2 + R_Mat[0,3]*u_pred_1_3 + R_Mat[0,4]*u_pred_1_4 + R_Mat[0,5]*u_pred_1_5 + R_Mat[0,6]*u_pred_1_6 + R_Mat[0,7]*u_pred_1_7 + B_Mat[0,0]*lam_2_0 + B_Mat[1,0]*lam_2_1 + B_Mat[2,0]*lam_2_2 + B_Mat[3,0]*lam_2_3 + B_Mat[4,0]*lam_2_4 + B_Mat[5,0]*lam_2_5 + B_Mat[6,0]*lam_2_6 + B_Mat[7,0]*lam_2_7;
u_pred_1_0 := u_pred_1_0 - rMpc_StepAlpha*grad_u_1_0;
IF u_pred_1_0 > u_max_0 THEN u_pred_1_0 := u_max_0; ELSIF u_pred_1_0 < u_min_0 THEN u_pred_1_0 := u_min_0; END_IF;
grad_u_1_1 := R_Mat[1,0]*u_pred_1_0 + R_Mat[1,1]*u_pred_1_1 + R_Mat[1,2]*u_pred_1_2 + R_Mat[1,3]*u_pred_1_3 + R_Mat[1,4]*u_pred_1_4 + R_Mat[1,5]*u_pred_1_5 + R_Mat[1,6]*u_pred_1_6 + R_Mat[1,7]*u_pred_1_7 + B_Mat[0,1]*lam_2_0 + B_Mat[1,1]*lam_2_1 + B_Mat[2,1]*lam_2_2 + B_Mat[3,1]*lam_2_3 + B_Mat[4,1]*lam_2_4 + B_Mat[5,1]*lam_2_5 + B_Mat[6,1]*lam_2_6 + B_Mat[7,1]*lam_2_7;
u_pred_1_1 := u_pred_1_1 - rMpc_StepAlpha*grad_u_1_1;
IF u_pred_1_1 > u_max_1 THEN u_pred_1_1 := u_max_1; ELSIF u_pred_1_1 < u_min_1 THEN u_pred_1_1 := u_min_1; END_IF;
grad_u_1_2 := R_Mat[2,0]*u_pred_1_0 + R_Mat[2,1]*u_pred_1_1 + R_Mat[2,2]*u_pred_1_2 + R_Mat[2,3]*u_pred_1_3 + R_Mat[2,4]*u_pred_1_4 + R_Mat[2,5]*u_pred_1_5 + R_Mat[2,6]*u_pred_1_6 + R_Mat[2,7]*u_pred_1_7 + B_Mat[0,2]*lam_2_0 + B_Mat[1,2]*lam_2_1 + B_Mat[2,2]*lam_2_2 + B_Mat[3,2]*lam_2_3 + B_Mat[4,2]*lam_2_4 + B_Mat[5,2]*lam_2_5 + B_Mat[6,2]*lam_2_6 + B_Mat[7,2]*lam_2_7;
u_pred_1_2 := u_pred_1_2 - rMpc_StepAlpha*grad_u_1_2;
IF u_pred_1_2 > u_max_2 THEN u_pred_1_2 := u_max_2; ELSIF u_pred_1_2 < u_min_2 THEN u_pred_1_2 := u_min_2; END_IF;
grad_u_1_3 := R_Mat[3,0]*u_pred_1_0 + R_Mat[3,1]*u_pred_1_1 + R_Mat[3,2]*u_pred_1_2 + R_Mat[3,3]*u_pred_1_3 + R_Mat[3,4]*u_pred_1_4 + R_Mat[3,5]*u_pred_1_5 + R_Mat[3,6]*u_pred_1_6 + R_Mat[3,7]*u_pred_1_7 + B_Mat[0,3]*lam_2_0 + B_Mat[1,3]*lam_2_1 + B_Mat[2,3]*lam_2_2 + B_Mat[3,3]*lam_2_3 + B_Mat[4,3]*lam_2_4 + B_Mat[5,3]*lam_2_5 + B_Mat[6,3]*lam_2_6 + B_Mat[7,3]*lam_2_7;
u_pred_1_3 := u_pred_1_3 - rMpc_StepAlpha*grad_u_1_3;
IF u_pred_1_3 > u_max_3 THEN u_pred_1_3 := u_max_3; ELSIF u_pred_1_3 < u_min_3 THEN u_pred_1_3 := u_min_3; END_IF;
grad_u_1_4 := R_Mat[4,0]*u_pred_1_0 + R_Mat[4,1]*u_pred_1_1 + R_Mat[4,2]*u_pred_1_2 + R_Mat[4,3]*u_pred_1_3 + R_Mat[4,4]*u_pred_1_4 + R_Mat[4,5]*u_pred_1_5 + R_Mat[4,6]*u_pred_1_6 + R_Mat[4,7]*u_pred_1_7 + B_Mat[0,4]*lam_2_0 + B_Mat[1,4]*lam_2_1 + B_Mat[2,4]*lam_2_2 + B_Mat[3,4]*lam_2_3 + B_Mat[4,4]*lam_2_4 + B_Mat[5,4]*lam_2_5 + B_Mat[6,4]*lam_2_6 + B_Mat[7,4]*lam_2_7;
u_pred_1_4 := u_pred_1_4 - rMpc_StepAlpha*grad_u_1_4;
IF u_pred_1_4 > u_max_4 THEN u_pred_1_4 := u_max_4; ELSIF u_pred_1_4 < u_min_4 THEN u_pred_1_4 := u_min_4; END_IF;
grad_u_1_5 := R_Mat[5,0]*u_pred_1_0 + R_Mat[5,1]*u_pred_1_1 + R_Mat[5,2]*u_pred_1_2 + R_Mat[5,3]*u_pred_1_3 + R_Mat[5,4]*u_pred_1_4 + R_Mat[5,5]*u_pred_1_5 + R_Mat[5,6]*u_pred_1_6 + R_Mat[5,7]*u_pred_1_7 + B_Mat[0,5]*lam_2_0 + B_Mat[1,5]*lam_2_1 + B_Mat[2,5]*lam_2_2 + B_Mat[3,5]*lam_2_3 + B_Mat[4,5]*lam_2_4 + B_Mat[5,5]*lam_2_5 + B_Mat[6,5]*lam_2_6 + B_Mat[7,5]*lam_2_7;
u_pred_1_5 := u_pred_1_5 - rMpc_StepAlpha*grad_u_1_5;
IF u_pred_1_5 > u_max_5 THEN u_pred_1_5 := u_max_5; ELSIF u_pred_1_5 < u_min_5 THEN u_pred_1_5 := u_min_5; END_IF;
grad_u_1_6 := R_Mat[6,0]*u_pred_1_0 + R_Mat[6,1]*u_pred_1_1 + R_Mat[6,2]*u_pred_1_2 + R_Mat[6,3]*u_pred_1_3 + R_Mat[6,4]*u_pred_1_4 + R_Mat[6,5]*u_pred_1_5 + R_Mat[6,6]*u_pred_1_6 + R_Mat[6,7]*u_pred_1_7 + B_Mat[0,6]*lam_2_0 + B_Mat[1,6]*lam_2_1 + B_Mat[2,6]*lam_2_2 + B_Mat[3,6]*lam_2_3 + B_Mat[4,6]*lam_2_4 + B_Mat[5,6]*lam_2_5 + B_Mat[6,6]*lam_2_6 + B_Mat[7,6]*lam_2_7;
u_pred_1_6 := u_pred_1_6 - rMpc_StepAlpha*grad_u_1_6;
IF u_pred_1_6 > u_max_6 THEN u_pred_1_6 := u_max_6; ELSIF u_pred_1_6 < u_min_6 THEN u_pred_1_6 := u_min_6; END_IF;
grad_u_1_7 := R_Mat[7,0]*u_pred_1_0 + R_Mat[7,1]*u_pred_1_1 + R_Mat[7,2]*u_pred_1_2 + R_Mat[7,3]*u_pred_1_3 + R_Mat[7,4]*u_pred_1_4 + R_Mat[7,5]*u_pred_1_5 + R_Mat[7,6]*u_pred_1_6 + R_Mat[7,7]*u_pred_1_7 + B_Mat[0,7]*lam_2_0 + B_Mat[1,7]*lam_2_1 + B_Mat[2,7]*lam_2_2 + B_Mat[3,7]*lam_2_3 + B_Mat[4,7]*lam_2_4 + B_Mat[5,7]*lam_2_5 + B_Mat[6,7]*lam_2_6 + B_Mat[7,7]*lam_2_7;
u_pred_1_7 := u_pred_1_7 - rMpc_StepAlpha*grad_u_1_7;
IF u_pred_1_7 > u_max_7 THEN u_pred_1_7 := u_max_7; ELSIF u_pred_1_7 < u_min_7 THEN u_pred_1_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 2 *)
grad_u_2_0 := R_Mat[0,0]*u_pred_2_0 + R_Mat[0,1]*u_pred_2_1 + R_Mat[0,2]*u_pred_2_2 + R_Mat[0,3]*u_pred_2_3 + R_Mat[0,4]*u_pred_2_4 + R_Mat[0,5]*u_pred_2_5 + R_Mat[0,6]*u_pred_2_6 + R_Mat[0,7]*u_pred_2_7 + B_Mat[0,0]*lam_3_0 + B_Mat[1,0]*lam_3_1 + B_Mat[2,0]*lam_3_2 + B_Mat[3,0]*lam_3_3 + B_Mat[4,0]*lam_3_4 + B_Mat[5,0]*lam_3_5 + B_Mat[6,0]*lam_3_6 + B_Mat[7,0]*lam_3_7;
u_pred_2_0 := u_pred_2_0 - rMpc_StepAlpha*grad_u_2_0;
IF u_pred_2_0 > u_max_0 THEN u_pred_2_0 := u_max_0; ELSIF u_pred_2_0 < u_min_0 THEN u_pred_2_0 := u_min_0; END_IF;
grad_u_2_1 := R_Mat[1,0]*u_pred_2_0 + R_Mat[1,1]*u_pred_2_1 + R_Mat[1,2]*u_pred_2_2 + R_Mat[1,3]*u_pred_2_3 + R_Mat[1,4]*u_pred_2_4 + R_Mat[1,5]*u_pred_2_5 + R_Mat[1,6]*u_pred_2_6 + R_Mat[1,7]*u_pred_2_7 + B_Mat[0,1]*lam_3_0 + B_Mat[1,1]*lam_3_1 + B_Mat[2,1]*lam_3_2 + B_Mat[3,1]*lam_3_3 + B_Mat[4,1]*lam_3_4 + B_Mat[5,1]*lam_3_5 + B_Mat[6,1]*lam_3_6 + B_Mat[7,1]*lam_3_7;
u_pred_2_1 := u_pred_2_1 - rMpc_StepAlpha*grad_u_2_1;
IF u_pred_2_1 > u_max_1 THEN u_pred_2_1 := u_max_1; ELSIF u_pred_2_1 < u_min_1 THEN u_pred_2_1 := u_min_1; END_IF;
grad_u_2_2 := R_Mat[2,0]*u_pred_2_0 + R_Mat[2,1]*u_pred_2_1 + R_Mat[2,2]*u_pred_2_2 + R_Mat[2,3]*u_pred_2_3 + R_Mat[2,4]*u_pred_2_4 + R_Mat[2,5]*u_pred_2_5 + R_Mat[2,6]*u_pred_2_6 + R_Mat[2,7]*u_pred_2_7 + B_Mat[0,2]*lam_3_0 + B_Mat[1,2]*lam_3_1 + B_Mat[2,2]*lam_3_2 + B_Mat[3,2]*lam_3_3 + B_Mat[4,2]*lam_3_4 + B_Mat[5,2]*lam_3_5 + B_Mat[6,2]*lam_3_6 + B_Mat[7,2]*lam_3_7;
u_pred_2_2 := u_pred_2_2 - rMpc_StepAlpha*grad_u_2_2;
IF u_pred_2_2 > u_max_2 THEN u_pred_2_2 := u_max_2; ELSIF u_pred_2_2 < u_min_2 THEN u_pred_2_2 := u_min_2; END_IF;
grad_u_2_3 := R_Mat[3,0]*u_pred_2_0 + R_Mat[3,1]*u_pred_2_1 + R_Mat[3,2]*u_pred_2_2 + R_Mat[3,3]*u_pred_2_3 + R_Mat[3,4]*u_pred_2_4 + R_Mat[3,5]*u_pred_2_5 + R_Mat[3,6]*u_pred_2_6 + R_Mat[3,7]*u_pred_2_7 + B_Mat[0,3]*lam_3_0 + B_Mat[1,3]*lam_3_1 + B_Mat[2,3]*lam_3_2 + B_Mat[3,3]*lam_3_3 + B_Mat[4,3]*lam_3_4 + B_Mat[5,3]*lam_3_5 + B_Mat[6,3]*lam_3_6 + B_Mat[7,3]*lam_3_7;
u_pred_2_3 := u_pred_2_3 - rMpc_StepAlpha*grad_u_2_3;
IF u_pred_2_3 > u_max_3 THEN u_pred_2_3 := u_max_3; ELSIF u_pred_2_3 < u_min_3 THEN u_pred_2_3 := u_min_3; END_IF;
grad_u_2_4 := R_Mat[4,0]*u_pred_2_0 + R_Mat[4,1]*u_pred_2_1 + R_Mat[4,2]*u_pred_2_2 + R_Mat[4,3]*u_pred_2_3 + R_Mat[4,4]*u_pred_2_4 + R_Mat[4,5]*u_pred_2_5 + R_Mat[4,6]*u_pred_2_6 + R_Mat[4,7]*u_pred_2_7 + B_Mat[0,4]*lam_3_0 + B_Mat[1,4]*lam_3_1 + B_Mat[2,4]*lam_3_2 + B_Mat[3,4]*lam_3_3 + B_Mat[4,4]*lam_3_4 + B_Mat[5,4]*lam_3_5 + B_Mat[6,4]*lam_3_6 + B_Mat[7,4]*lam_3_7;
u_pred_2_4 := u_pred_2_4 - rMpc_StepAlpha*grad_u_2_4;
IF u_pred_2_4 > u_max_4 THEN u_pred_2_4 := u_max_4; ELSIF u_pred_2_4 < u_min_4 THEN u_pred_2_4 := u_min_4; END_IF;
grad_u_2_5 := R_Mat[5,0]*u_pred_2_0 + R_Mat[5,1]*u_pred_2_1 + R_Mat[5,2]*u_pred_2_2 + R_Mat[5,3]*u_pred_2_3 + R_Mat[5,4]*u_pred_2_4 + R_Mat[5,5]*u_pred_2_5 + R_Mat[5,6]*u_pred_2_6 + R_Mat[5,7]*u_pred_2_7 + B_Mat[0,5]*lam_3_0 + B_Mat[1,5]*lam_3_1 + B_Mat[2,5]*lam_3_2 + B_Mat[3,5]*lam_3_3 + B_Mat[4,5]*lam_3_4 + B_Mat[5,5]*lam_3_5 + B_Mat[6,5]*lam_3_6 + B_Mat[7,5]*lam_3_7;
u_pred_2_5 := u_pred_2_5 - rMpc_StepAlpha*grad_u_2_5;
IF u_pred_2_5 > u_max_5 THEN u_pred_2_5 := u_max_5; ELSIF u_pred_2_5 < u_min_5 THEN u_pred_2_5 := u_min_5; END_IF;
grad_u_2_6 := R_Mat[6,0]*u_pred_2_0 + R_Mat[6,1]*u_pred_2_1 + R_Mat[6,2]*u_pred_2_2 + R_Mat[6,3]*u_pred_2_3 + R_Mat[6,4]*u_pred_2_4 + R_Mat[6,5]*u_pred_2_5 + R_Mat[6,6]*u_pred_2_6 + R_Mat[6,7]*u_pred_2_7 + B_Mat[0,6]*lam_3_0 + B_Mat[1,6]*lam_3_1 + B_Mat[2,6]*lam_3_2 + B_Mat[3,6]*lam_3_3 + B_Mat[4,6]*lam_3_4 + B_Mat[5,6]*lam_3_5 + B_Mat[6,6]*lam_3_6 + B_Mat[7,6]*lam_3_7;
u_pred_2_6 := u_pred_2_6 - rMpc_StepAlpha*grad_u_2_6;
IF u_pred_2_6 > u_max_6 THEN u_pred_2_6 := u_max_6; ELSIF u_pred_2_6 < u_min_6 THEN u_pred_2_6 := u_min_6; END_IF;
grad_u_2_7 := R_Mat[7,0]*u_pred_2_0 + R_Mat[7,1]*u_pred_2_1 + R_Mat[7,2]*u_pred_2_2 + R_Mat[7,3]*u_pred_2_3 + R_Mat[7,4]*u_pred_2_4 + R_Mat[7,5]*u_pred_2_5 + R_Mat[7,6]*u_pred_2_6 + R_Mat[7,7]*u_pred_2_7 + B_Mat[0,7]*lam_3_0 + B_Mat[1,7]*lam_3_1 + B_Mat[2,7]*lam_3_2 + B_Mat[3,7]*lam_3_3 + B_Mat[4,7]*lam_3_4 + B_Mat[5,7]*lam_3_5 + B_Mat[6,7]*lam_3_6 + B_Mat[7,7]*lam_3_7;
u_pred_2_7 := u_pred_2_7 - rMpc_StepAlpha*grad_u_2_7;
IF u_pred_2_7 > u_max_7 THEN u_pred_2_7 := u_max_7; ELSIF u_pred_2_7 < u_min_7 THEN u_pred_2_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 3 *)
grad_u_3_0 := R_Mat[0,0]*u_pred_3_0 + R_Mat[0,1]*u_pred_3_1 + R_Mat[0,2]*u_pred_3_2 + R_Mat[0,3]*u_pred_3_3 + R_Mat[0,4]*u_pred_3_4 + R_Mat[0,5]*u_pred_3_5 + R_Mat[0,6]*u_pred_3_6 + R_Mat[0,7]*u_pred_3_7 + B_Mat[0,0]*lam_4_0 + B_Mat[1,0]*lam_4_1 + B_Mat[2,0]*lam_4_2 + B_Mat[3,0]*lam_4_3 + B_Mat[4,0]*lam_4_4 + B_Mat[5,0]*lam_4_5 + B_Mat[6,0]*lam_4_6 + B_Mat[7,0]*lam_4_7;
u_pred_3_0 := u_pred_3_0 - rMpc_StepAlpha*grad_u_3_0;
IF u_pred_3_0 > u_max_0 THEN u_pred_3_0 := u_max_0; ELSIF u_pred_3_0 < u_min_0 THEN u_pred_3_0 := u_min_0; END_IF;
grad_u_3_1 := R_Mat[1,0]*u_pred_3_0 + R_Mat[1,1]*u_pred_3_1 + R_Mat[1,2]*u_pred_3_2 + R_Mat[1,3]*u_pred_3_3 + R_Mat[1,4]*u_pred_3_4 + R_Mat[1,5]*u_pred_3_5 + R_Mat[1,6]*u_pred_3_6 + R_Mat[1,7]*u_pred_3_7 + B_Mat[0,1]*lam_4_0 + B_Mat[1,1]*lam_4_1 + B_Mat[2,1]*lam_4_2 + B_Mat[3,1]*lam_4_3 + B_Mat[4,1]*lam_4_4 + B_Mat[5,1]*lam_4_5 + B_Mat[6,1]*lam_4_6 + B_Mat[7,1]*lam_4_7;
u_pred_3_1 := u_pred_3_1 - rMpc_StepAlpha*grad_u_3_1;
IF u_pred_3_1 > u_max_1 THEN u_pred_3_1 := u_max_1; ELSIF u_pred_3_1 < u_min_1 THEN u_pred_3_1 := u_min_1; END_IF;
grad_u_3_2 := R_Mat[2,0]*u_pred_3_0 + R_Mat[2,1]*u_pred_3_1 + R_Mat[2,2]*u_pred_3_2 + R_Mat[2,3]*u_pred_3_3 + R_Mat[2,4]*u_pred_3_4 + R_Mat[2,5]*u_pred_3_5 + R_Mat[2,6]*u_pred_3_6 + R_Mat[2,7]*u_pred_3_7 + B_Mat[0,2]*lam_4_0 + B_Mat[1,2]*lam_4_1 + B_Mat[2,2]*lam_4_2 + B_Mat[3,2]*lam_4_3 + B_Mat[4,2]*lam_4_4 + B_Mat[5,2]*lam_4_5 + B_Mat[6,2]*lam_4_6 + B_Mat[7,2]*lam_4_7;
u_pred_3_2 := u_pred_3_2 - rMpc_StepAlpha*grad_u_3_2;
IF u_pred_3_2 > u_max_2 THEN u_pred_3_2 := u_max_2; ELSIF u_pred_3_2 < u_min_2 THEN u_pred_3_2 := u_min_2; END_IF;
grad_u_3_3 := R_Mat[3,0]*u_pred_3_0 + R_Mat[3,1]*u_pred_3_1 + R_Mat[3,2]*u_pred_3_2 + R_Mat[3,3]*u_pred_3_3 + R_Mat[3,4]*u_pred_3_4 + R_Mat[3,5]*u_pred_3_5 + R_Mat[3,6]*u_pred_3_6 + R_Mat[3,7]*u_pred_3_7 + B_Mat[0,3]*lam_4_0 + B_Mat[1,3]*lam_4_1 + B_Mat[2,3]*lam_4_2 + B_Mat[3,3]*lam_4_3 + B_Mat[4,3]*lam_4_4 + B_Mat[5,3]*lam_4_5 + B_Mat[6,3]*lam_4_6 + B_Mat[7,3]*lam_4_7;
u_pred_3_3 := u_pred_3_3 - rMpc_StepAlpha*grad_u_3_3;
IF u_pred_3_3 > u_max_3 THEN u_pred_3_3 := u_max_3; ELSIF u_pred_3_3 < u_min_3 THEN u_pred_3_3 := u_min_3; END_IF;
grad_u_3_4 := R_Mat[4,0]*u_pred_3_0 + R_Mat[4,1]*u_pred_3_1 + R_Mat[4,2]*u_pred_3_2 + R_Mat[4,3]*u_pred_3_3 + R_Mat[4,4]*u_pred_3_4 + R_Mat[4,5]*u_pred_3_5 + R_Mat[4,6]*u_pred_3_6 + R_Mat[4,7]*u_pred_3_7 + B_Mat[0,4]*lam_4_0 + B_Mat[1,4]*lam_4_1 + B_Mat[2,4]*lam_4_2 + B_Mat[3,4]*lam_4_3 + B_Mat[4,4]*lam_4_4 + B_Mat[5,4]*lam_4_5 + B_Mat[6,4]*lam_4_6 + B_Mat[7,4]*lam_4_7;
u_pred_3_4 := u_pred_3_4 - rMpc_StepAlpha*grad_u_3_4;
IF u_pred_3_4 > u_max_4 THEN u_pred_3_4 := u_max_4; ELSIF u_pred_3_4 < u_min_4 THEN u_pred_3_4 := u_min_4; END_IF;
grad_u_3_5 := R_Mat[5,0]*u_pred_3_0 + R_Mat[5,1]*u_pred_3_1 + R_Mat[5,2]*u_pred_3_2 + R_Mat[5,3]*u_pred_3_3 + R_Mat[5,4]*u_pred_3_4 + R_Mat[5,5]*u_pred_3_5 + R_Mat[5,6]*u_pred_3_6 + R_Mat[5,7]*u_pred_3_7 + B_Mat[0,5]*lam_4_0 + B_Mat[1,5]*lam_4_1 + B_Mat[2,5]*lam_4_2 + B_Mat[3,5]*lam_4_3 + B_Mat[4,5]*lam_4_4 + B_Mat[5,5]*lam_4_5 + B_Mat[6,5]*lam_4_6 + B_Mat[7,5]*lam_4_7;
u_pred_3_5 := u_pred_3_5 - rMpc_StepAlpha*grad_u_3_5;
IF u_pred_3_5 > u_max_5 THEN u_pred_3_5 := u_max_5; ELSIF u_pred_3_5 < u_min_5 THEN u_pred_3_5 := u_min_5; END_IF;
grad_u_3_6 := R_Mat[6,0]*u_pred_3_0 + R_Mat[6,1]*u_pred_3_1 + R_Mat[6,2]*u_pred_3_2 + R_Mat[6,3]*u_pred_3_3 + R_Mat[6,4]*u_pred_3_4 + R_Mat[6,5]*u_pred_3_5 + R_Mat[6,6]*u_pred_3_6 + R_Mat[6,7]*u_pred_3_7 + B_Mat[0,6]*lam_4_0 + B_Mat[1,6]*lam_4_1 + B_Mat[2,6]*lam_4_2 + B_Mat[3,6]*lam_4_3 + B_Mat[4,6]*lam_4_4 + B_Mat[5,6]*lam_4_5 + B_Mat[6,6]*lam_4_6 + B_Mat[7,6]*lam_4_7;
u_pred_3_6 := u_pred_3_6 - rMpc_StepAlpha*grad_u_3_6;
IF u_pred_3_6 > u_max_6 THEN u_pred_3_6 := u_max_6; ELSIF u_pred_3_6 < u_min_6 THEN u_pred_3_6 := u_min_6; END_IF;
grad_u_3_7 := R_Mat[7,0]*u_pred_3_0 + R_Mat[7,1]*u_pred_3_1 + R_Mat[7,2]*u_pred_3_2 + R_Mat[7,3]*u_pred_3_3 + R_Mat[7,4]*u_pred_3_4 + R_Mat[7,5]*u_pred_3_5 + R_Mat[7,6]*u_pred_3_6 + R_Mat[7,7]*u_pred_3_7 + B_Mat[0,7]*lam_4_0 + B_Mat[1,7]*lam_4_1 + B_Mat[2,7]*lam_4_2 + B_Mat[3,7]*lam_4_3 + B_Mat[4,7]*lam_4_4 + B_Mat[5,7]*lam_4_5 + B_Mat[6,7]*lam_4_6 + B_Mat[7,7]*lam_4_7;
u_pred_3_7 := u_pred_3_7 - rMpc_StepAlpha*grad_u_3_7;
IF u_pred_3_7 > u_max_7 THEN u_pred_3_7 := u_max_7; ELSIF u_pred_3_7 < u_min_7 THEN u_pred_3_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 4 *)
grad_u_4_0 := R_Mat[0,0]*u_pred_4_0 + R_Mat[0,1]*u_pred_4_1 + R_Mat[0,2]*u_pred_4_2 + R_Mat[0,3]*u_pred_4_3 + R_Mat[0,4]*u_pred_4_4 + R_Mat[0,5]*u_pred_4_5 + R_Mat[0,6]*u_pred_4_6 + R_Mat[0,7]*u_pred_4_7 + B_Mat[0,0]*lam_5_0 + B_Mat[1,0]*lam_5_1 + B_Mat[2,0]*lam_5_2 + B_Mat[3,0]*lam_5_3 + B_Mat[4,0]*lam_5_4 + B_Mat[5,0]*lam_5_5 + B_Mat[6,0]*lam_5_6 + B_Mat[7,0]*lam_5_7;
u_pred_4_0 := u_pred_4_0 - rMpc_StepAlpha*grad_u_4_0;
IF u_pred_4_0 > u_max_0 THEN u_pred_4_0 := u_max_0; ELSIF u_pred_4_0 < u_min_0 THEN u_pred_4_0 := u_min_0; END_IF;
grad_u_4_1 := R_Mat[1,0]*u_pred_4_0 + R_Mat[1,1]*u_pred_4_1 + R_Mat[1,2]*u_pred_4_2 + R_Mat[1,3]*u_pred_4_3 + R_Mat[1,4]*u_pred_4_4 + R_Mat[1,5]*u_pred_4_5 + R_Mat[1,6]*u_pred_4_6 + R_Mat[1,7]*u_pred_4_7 + B_Mat[0,1]*lam_5_0 + B_Mat[1,1]*lam_5_1 + B_Mat[2,1]*lam_5_2 + B_Mat[3,1]*lam_5_3 + B_Mat[4,1]*lam_5_4 + B_Mat[5,1]*lam_5_5 + B_Mat[6,1]*lam_5_6 + B_Mat[7,1]*lam_5_7;
u_pred_4_1 := u_pred_4_1 - rMpc_StepAlpha*grad_u_4_1;
IF u_pred_4_1 > u_max_1 THEN u_pred_4_1 := u_max_1; ELSIF u_pred_4_1 < u_min_1 THEN u_pred_4_1 := u_min_1; END_IF;
grad_u_4_2 := R_Mat[2,0]*u_pred_4_0 + R_Mat[2,1]*u_pred_4_1 + R_Mat[2,2]*u_pred_4_2 + R_Mat[2,3]*u_pred_4_3 + R_Mat[2,4]*u_pred_4_4 + R_Mat[2,5]*u_pred_4_5 + R_Mat[2,6]*u_pred_4_6 + R_Mat[2,7]*u_pred_4_7 + B_Mat[0,2]*lam_5_0 + B_Mat[1,2]*lam_5_1 + B_Mat[2,2]*lam_5_2 + B_Mat[3,2]*lam_5_3 + B_Mat[4,2]*lam_5_4 + B_Mat[5,2]*lam_5_5 + B_Mat[6,2]*lam_5_6 + B_Mat[7,2]*lam_5_7;
u_pred_4_2 := u_pred_4_2 - rMpc_StepAlpha*grad_u_4_2;
IF u_pred_4_2 > u_max_2 THEN u_pred_4_2 := u_max_2; ELSIF u_pred_4_2 < u_min_2 THEN u_pred_4_2 := u_min_2; END_IF;
grad_u_4_3 := R_Mat[3,0]*u_pred_4_0 + R_Mat[3,1]*u_pred_4_1 + R_Mat[3,2]*u_pred_4_2 + R_Mat[3,3]*u_pred_4_3 + R_Mat[3,4]*u_pred_4_4 + R_Mat[3,5]*u_pred_4_5 + R_Mat[3,6]*u_pred_4_6 + R_Mat[3,7]*u_pred_4_7 + B_Mat[0,3]*lam_5_0 + B_Mat[1,3]*lam_5_1 + B_Mat[2,3]*lam_5_2 + B_Mat[3,3]*lam_5_3 + B_Mat[4,3]*lam_5_4 + B_Mat[5,3]*lam_5_5 + B_Mat[6,3]*lam_5_6 + B_Mat[7,3]*lam_5_7;
u_pred_4_3 := u_pred_4_3 - rMpc_StepAlpha*grad_u_4_3;
IF u_pred_4_3 > u_max_3 THEN u_pred_4_3 := u_max_3; ELSIF u_pred_4_3 < u_min_3 THEN u_pred_4_3 := u_min_3; END_IF;
grad_u_4_4 := R_Mat[4,0]*u_pred_4_0 + R_Mat[4,1]*u_pred_4_1 + R_Mat[4,2]*u_pred_4_2 + R_Mat[4,3]*u_pred_4_3 + R_Mat[4,4]*u_pred_4_4 + R_Mat[4,5]*u_pred_4_5 + R_Mat[4,6]*u_pred_4_6 + R_Mat[4,7]*u_pred_4_7 + B_Mat[0,4]*lam_5_0 + B_Mat[1,4]*lam_5_1 + B_Mat[2,4]*lam_5_2 + B_Mat[3,4]*lam_5_3 + B_Mat[4,4]*lam_5_4 + B_Mat[5,4]*lam_5_5 + B_Mat[6,4]*lam_5_6 + B_Mat[7,4]*lam_5_7;
u_pred_4_4 := u_pred_4_4 - rMpc_StepAlpha*grad_u_4_4;
IF u_pred_4_4 > u_max_4 THEN u_pred_4_4 := u_max_4; ELSIF u_pred_4_4 < u_min_4 THEN u_pred_4_4 := u_min_4; END_IF;
grad_u_4_5 := R_Mat[5,0]*u_pred_4_0 + R_Mat[5,1]*u_pred_4_1 + R_Mat[5,2]*u_pred_4_2 + R_Mat[5,3]*u_pred_4_3 + R_Mat[5,4]*u_pred_4_4 + R_Mat[5,5]*u_pred_4_5 + R_Mat[5,6]*u_pred_4_6 + R_Mat[5,7]*u_pred_4_7 + B_Mat[0,5]*lam_5_0 + B_Mat[1,5]*lam_5_1 + B_Mat[2,5]*lam_5_2 + B_Mat[3,5]*lam_5_3 + B_Mat[4,5]*lam_5_4 + B_Mat[5,5]*lam_5_5 + B_Mat[6,5]*lam_5_6 + B_Mat[7,5]*lam_5_7;
u_pred_4_5 := u_pred_4_5 - rMpc_StepAlpha*grad_u_4_5;
IF u_pred_4_5 > u_max_5 THEN u_pred_4_5 := u_max_5; ELSIF u_pred_4_5 < u_min_5 THEN u_pred_4_5 := u_min_5; END_IF;
grad_u_4_6 := R_Mat[6,0]*u_pred_4_0 + R_Mat[6,1]*u_pred_4_1 + R_Mat[6,2]*u_pred_4_2 + R_Mat[6,3]*u_pred_4_3 + R_Mat[6,4]*u_pred_4_4 + R_Mat[6,5]*u_pred_4_5 + R_Mat[6,6]*u_pred_4_6 + R_Mat[6,7]*u_pred_4_7 + B_Mat[0,6]*lam_5_0 + B_Mat[1,6]*lam_5_1 + B_Mat[2,6]*lam_5_2 + B_Mat[3,6]*lam_5_3 + B_Mat[4,6]*lam_5_4 + B_Mat[5,6]*lam_5_5 + B_Mat[6,6]*lam_5_6 + B_Mat[7,6]*lam_5_7;
u_pred_4_6 := u_pred_4_6 - rMpc_StepAlpha*grad_u_4_6;
IF u_pred_4_6 > u_max_6 THEN u_pred_4_6 := u_max_6; ELSIF u_pred_4_6 < u_min_6 THEN u_pred_4_6 := u_min_6; END_IF;
grad_u_4_7 := R_Mat[7,0]*u_pred_4_0 + R_Mat[7,1]*u_pred_4_1 + R_Mat[7,2]*u_pred_4_2 + R_Mat[7,3]*u_pred_4_3 + R_Mat[7,4]*u_pred_4_4 + R_Mat[7,5]*u_pred_4_5 + R_Mat[7,6]*u_pred_4_6 + R_Mat[7,7]*u_pred_4_7 + B_Mat[0,7]*lam_5_0 + B_Mat[1,7]*lam_5_1 + B_Mat[2,7]*lam_5_2 + B_Mat[3,7]*lam_5_3 + B_Mat[4,7]*lam_5_4 + B_Mat[5,7]*lam_5_5 + B_Mat[6,7]*lam_5_6 + B_Mat[7,7]*lam_5_7;
u_pred_4_7 := u_pred_4_7 - rMpc_StepAlpha*grad_u_4_7;
IF u_pred_4_7 > u_max_7 THEN u_pred_4_7 := u_max_7; ELSIF u_pred_4_7 < u_min_7 THEN u_pred_4_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 5 *)
grad_u_5_0 := R_Mat[0,0]*u_pred_5_0 + R_Mat[0,1]*u_pred_5_1 + R_Mat[0,2]*u_pred_5_2 + R_Mat[0,3]*u_pred_5_3 + R_Mat[0,4]*u_pred_5_4 + R_Mat[0,5]*u_pred_5_5 + R_Mat[0,6]*u_pred_5_6 + R_Mat[0,7]*u_pred_5_7 + B_Mat[0,0]*lam_6_0 + B_Mat[1,0]*lam_6_1 + B_Mat[2,0]*lam_6_2 + B_Mat[3,0]*lam_6_3 + B_Mat[4,0]*lam_6_4 + B_Mat[5,0]*lam_6_5 + B_Mat[6,0]*lam_6_6 + B_Mat[7,0]*lam_6_7;
u_pred_5_0 := u_pred_5_0 - rMpc_StepAlpha*grad_u_5_0;
IF u_pred_5_0 > u_max_0 THEN u_pred_5_0 := u_max_0; ELSIF u_pred_5_0 < u_min_0 THEN u_pred_5_0 := u_min_0; END_IF;
grad_u_5_1 := R_Mat[1,0]*u_pred_5_0 + R_Mat[1,1]*u_pred_5_1 + R_Mat[1,2]*u_pred_5_2 + R_Mat[1,3]*u_pred_5_3 + R_Mat[1,4]*u_pred_5_4 + R_Mat[1,5]*u_pred_5_5 + R_Mat[1,6]*u_pred_5_6 + R_Mat[1,7]*u_pred_5_7 + B_Mat[0,1]*lam_6_0 + B_Mat[1,1]*lam_6_1 + B_Mat[2,1]*lam_6_2 + B_Mat[3,1]*lam_6_3 + B_Mat[4,1]*lam_6_4 + B_Mat[5,1]*lam_6_5 + B_Mat[6,1]*lam_6_6 + B_Mat[7,1]*lam_6_7;
u_pred_5_1 := u_pred_5_1 - rMpc_StepAlpha*grad_u_5_1;
IF u_pred_5_1 > u_max_1 THEN u_pred_5_1 := u_max_1; ELSIF u_pred_5_1 < u_min_1 THEN u_pred_5_1 := u_min_1; END_IF;
grad_u_5_2 := R_Mat[2,0]*u_pred_5_0 + R_Mat[2,1]*u_pred_5_1 + R_Mat[2,2]*u_pred_5_2 + R_Mat[2,3]*u_pred_5_3 + R_Mat[2,4]*u_pred_5_4 + R_Mat[2,5]*u_pred_5_5 + R_Mat[2,6]*u_pred_5_6 + R_Mat[2,7]*u_pred_5_7 + B_Mat[0,2]*lam_6_0 + B_Mat[1,2]*lam_6_1 + B_Mat[2,2]*lam_6_2 + B_Mat[3,2]*lam_6_3 + B_Mat[4,2]*lam_6_4 + B_Mat[5,2]*lam_6_5 + B_Mat[6,2]*lam_6_6 + B_Mat[7,2]*lam_6_7;
u_pred_5_2 := u_pred_5_2 - rMpc_StepAlpha*grad_u_5_2;
IF u_pred_5_2 > u_max_2 THEN u_pred_5_2 := u_max_2; ELSIF u_pred_5_2 < u_min_2 THEN u_pred_5_2 := u_min_2; END_IF;
grad_u_5_3 := R_Mat[3,0]*u_pred_5_0 + R_Mat[3,1]*u_pred_5_1 + R_Mat[3,2]*u_pred_5_2 + R_Mat[3,3]*u_pred_5_3 + R_Mat[3,4]*u_pred_5_4 + R_Mat[3,5]*u_pred_5_5 + R_Mat[3,6]*u_pred_5_6 + R_Mat[3,7]*u_pred_5_7 + B_Mat[0,3]*lam_6_0 + B_Mat[1,3]*lam_6_1 + B_Mat[2,3]*lam_6_2 + B_Mat[3,3]*lam_6_3 + B_Mat[4,3]*lam_6_4 + B_Mat[5,3]*lam_6_5 + B_Mat[6,3]*lam_6_6 + B_Mat[7,3]*lam_6_7;
u_pred_5_3 := u_pred_5_3 - rMpc_StepAlpha*grad_u_5_3;
IF u_pred_5_3 > u_max_3 THEN u_pred_5_3 := u_max_3; ELSIF u_pred_5_3 < u_min_3 THEN u_pred_5_3 := u_min_3; END_IF;
grad_u_5_4 := R_Mat[4,0]*u_pred_5_0 + R_Mat[4,1]*u_pred_5_1 + R_Mat[4,2]*u_pred_5_2 + R_Mat[4,3]*u_pred_5_3 + R_Mat[4,4]*u_pred_5_4 + R_Mat[4,5]*u_pred_5_5 + R_Mat[4,6]*u_pred_5_6 + R_Mat[4,7]*u_pred_5_7 + B_Mat[0,4]*lam_6_0 + B_Mat[1,4]*lam_6_1 + B_Mat[2,4]*lam_6_2 + B_Mat[3,4]*lam_6_3 + B_Mat[4,4]*lam_6_4 + B_Mat[5,4]*lam_6_5 + B_Mat[6,4]*lam_6_6 + B_Mat[7,4]*lam_6_7;
u_pred_5_4 := u_pred_5_4 - rMpc_StepAlpha*grad_u_5_4;
IF u_pred_5_4 > u_max_4 THEN u_pred_5_4 := u_max_4; ELSIF u_pred_5_4 < u_min_4 THEN u_pred_5_4 := u_min_4; END_IF;
grad_u_5_5 := R_Mat[5,0]*u_pred_5_0 + R_Mat[5,1]*u_pred_5_1 + R_Mat[5,2]*u_pred_5_2 + R_Mat[5,3]*u_pred_5_3 + R_Mat[5,4]*u_pred_5_4 + R_Mat[5,5]*u_pred_5_5 + R_Mat[5,6]*u_pred_5_6 + R_Mat[5,7]*u_pred_5_7 + B_Mat[0,5]*lam_6_0 + B_Mat[1,5]*lam_6_1 + B_Mat[2,5]*lam_6_2 + B_Mat[3,5]*lam_6_3 + B_Mat[4,5]*lam_6_4 + B_Mat[5,5]*lam_6_5 + B_Mat[6,5]*lam_6_6 + B_Mat[7,5]*lam_6_7;
u_pred_5_5 := u_pred_5_5 - rMpc_StepAlpha*grad_u_5_5;
IF u_pred_5_5 > u_max_5 THEN u_pred_5_5 := u_max_5; ELSIF u_pred_5_5 < u_min_5 THEN u_pred_5_5 := u_min_5; END_IF;
grad_u_5_6 := R_Mat[6,0]*u_pred_5_0 + R_Mat[6,1]*u_pred_5_1 + R_Mat[6,2]*u_pred_5_2 + R_Mat[6,3]*u_pred_5_3 + R_Mat[6,4]*u_pred_5_4 + R_Mat[6,5]*u_pred_5_5 + R_Mat[6,6]*u_pred_5_6 + R_Mat[6,7]*u_pred_5_7 + B_Mat[0,6]*lam_6_0 + B_Mat[1,6]*lam_6_1 + B_Mat[2,6]*lam_6_2 + B_Mat[3,6]*lam_6_3 + B_Mat[4,6]*lam_6_4 + B_Mat[5,6]*lam_6_5 + B_Mat[6,6]*lam_6_6 + B_Mat[7,6]*lam_6_7;
u_pred_5_6 := u_pred_5_6 - rMpc_StepAlpha*grad_u_5_6;
IF u_pred_5_6 > u_max_6 THEN u_pred_5_6 := u_max_6; ELSIF u_pred_5_6 < u_min_6 THEN u_pred_5_6 := u_min_6; END_IF;
grad_u_5_7 := R_Mat[7,0]*u_pred_5_0 + R_Mat[7,1]*u_pred_5_1 + R_Mat[7,2]*u_pred_5_2 + R_Mat[7,3]*u_pred_5_3 + R_Mat[7,4]*u_pred_5_4 + R_Mat[7,5]*u_pred_5_5 + R_Mat[7,6]*u_pred_5_6 + R_Mat[7,7]*u_pred_5_7 + B_Mat[0,7]*lam_6_0 + B_Mat[1,7]*lam_6_1 + B_Mat[2,7]*lam_6_2 + B_Mat[3,7]*lam_6_3 + B_Mat[4,7]*lam_6_4 + B_Mat[5,7]*lam_6_5 + B_Mat[6,7]*lam_6_6 + B_Mat[7,7]*lam_6_7;
u_pred_5_7 := u_pred_5_7 - rMpc_StepAlpha*grad_u_5_7;
IF u_pred_5_7 > u_max_7 THEN u_pred_5_7 := u_max_7; ELSIF u_pred_5_7 < u_min_7 THEN u_pred_5_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 6 *)
grad_u_6_0 := R_Mat[0,0]*u_pred_6_0 + R_Mat[0,1]*u_pred_6_1 + R_Mat[0,2]*u_pred_6_2 + R_Mat[0,3]*u_pred_6_3 + R_Mat[0,4]*u_pred_6_4 + R_Mat[0,5]*u_pred_6_5 + R_Mat[0,6]*u_pred_6_6 + R_Mat[0,7]*u_pred_6_7 + B_Mat[0,0]*lam_7_0 + B_Mat[1,0]*lam_7_1 + B_Mat[2,0]*lam_7_2 + B_Mat[3,0]*lam_7_3 + B_Mat[4,0]*lam_7_4 + B_Mat[5,0]*lam_7_5 + B_Mat[6,0]*lam_7_6 + B_Mat[7,0]*lam_7_7;
u_pred_6_0 := u_pred_6_0 - rMpc_StepAlpha*grad_u_6_0;
IF u_pred_6_0 > u_max_0 THEN u_pred_6_0 := u_max_0; ELSIF u_pred_6_0 < u_min_0 THEN u_pred_6_0 := u_min_0; END_IF;
grad_u_6_1 := R_Mat[1,0]*u_pred_6_0 + R_Mat[1,1]*u_pred_6_1 + R_Mat[1,2]*u_pred_6_2 + R_Mat[1,3]*u_pred_6_3 + R_Mat[1,4]*u_pred_6_4 + R_Mat[1,5]*u_pred_6_5 + R_Mat[1,6]*u_pred_6_6 + R_Mat[1,7]*u_pred_6_7 + B_Mat[0,1]*lam_7_0 + B_Mat[1,1]*lam_7_1 + B_Mat[2,1]*lam_7_2 + B_Mat[3,1]*lam_7_3 + B_Mat[4,1]*lam_7_4 + B_Mat[5,1]*lam_7_5 + B_Mat[6,1]*lam_7_6 + B_Mat[7,1]*lam_7_7;
u_pred_6_1 := u_pred_6_1 - rMpc_StepAlpha*grad_u_6_1;
IF u_pred_6_1 > u_max_1 THEN u_pred_6_1 := u_max_1; ELSIF u_pred_6_1 < u_min_1 THEN u_pred_6_1 := u_min_1; END_IF;
grad_u_6_2 := R_Mat[2,0]*u_pred_6_0 + R_Mat[2,1]*u_pred_6_1 + R_Mat[2,2]*u_pred_6_2 + R_Mat[2,3]*u_pred_6_3 + R_Mat[2,4]*u_pred_6_4 + R_Mat[2,5]*u_pred_6_5 + R_Mat[2,6]*u_pred_6_6 + R_Mat[2,7]*u_pred_6_7 + B_Mat[0,2]*lam_7_0 + B_Mat[1,2]*lam_7_1 + B_Mat[2,2]*lam_7_2 + B_Mat[3,2]*lam_7_3 + B_Mat[4,2]*lam_7_4 + B_Mat[5,2]*lam_7_5 + B_Mat[6,2]*lam_7_6 + B_Mat[7,2]*lam_7_7;
u_pred_6_2 := u_pred_6_2 - rMpc_StepAlpha*grad_u_6_2;
IF u_pred_6_2 > u_max_2 THEN u_pred_6_2 := u_max_2; ELSIF u_pred_6_2 < u_min_2 THEN u_pred_6_2 := u_min_2; END_IF;
grad_u_6_3 := R_Mat[3,0]*u_pred_6_0 + R_Mat[3,1]*u_pred_6_1 + R_Mat[3,2]*u_pred_6_2 + R_Mat[3,3]*u_pred_6_3 + R_Mat[3,4]*u_pred_6_4 + R_Mat[3,5]*u_pred_6_5 + R_Mat[3,6]*u_pred_6_6 + R_Mat[3,7]*u_pred_6_7 + B_Mat[0,3]*lam_7_0 + B_Mat[1,3]*lam_7_1 + B_Mat[2,3]*lam_7_2 + B_Mat[3,3]*lam_7_3 + B_Mat[4,3]*lam_7_4 + B_Mat[5,3]*lam_7_5 + B_Mat[6,3]*lam_7_6 + B_Mat[7,3]*lam_7_7;
u_pred_6_3 := u_pred_6_3 - rMpc_StepAlpha*grad_u_6_3;
IF u_pred_6_3 > u_max_3 THEN u_pred_6_3 := u_max_3; ELSIF u_pred_6_3 < u_min_3 THEN u_pred_6_3 := u_min_3; END_IF;
grad_u_6_4 := R_Mat[4,0]*u_pred_6_0 + R_Mat[4,1]*u_pred_6_1 + R_Mat[4,2]*u_pred_6_2 + R_Mat[4,3]*u_pred_6_3 + R_Mat[4,4]*u_pred_6_4 + R_Mat[4,5]*u_pred_6_5 + R_Mat[4,6]*u_pred_6_6 + R_Mat[4,7]*u_pred_6_7 + B_Mat[0,4]*lam_7_0 + B_Mat[1,4]*lam_7_1 + B_Mat[2,4]*lam_7_2 + B_Mat[3,4]*lam_7_3 + B_Mat[4,4]*lam_7_4 + B_Mat[5,4]*lam_7_5 + B_Mat[6,4]*lam_7_6 + B_Mat[7,4]*lam_7_7;
u_pred_6_4 := u_pred_6_4 - rMpc_StepAlpha*grad_u_6_4;
IF u_pred_6_4 > u_max_4 THEN u_pred_6_4 := u_max_4; ELSIF u_pred_6_4 < u_min_4 THEN u_pred_6_4 := u_min_4; END_IF;
grad_u_6_5 := R_Mat[5,0]*u_pred_6_0 + R_Mat[5,1]*u_pred_6_1 + R_Mat[5,2]*u_pred_6_2 + R_Mat[5,3]*u_pred_6_3 + R_Mat[5,4]*u_pred_6_4 + R_Mat[5,5]*u_pred_6_5 + R_Mat[5,6]*u_pred_6_6 + R_Mat[5,7]*u_pred_6_7 + B_Mat[0,5]*lam_7_0 + B_Mat[1,5]*lam_7_1 + B_Mat[2,5]*lam_7_2 + B_Mat[3,5]*lam_7_3 + B_Mat[4,5]*lam_7_4 + B_Mat[5,5]*lam_7_5 + B_Mat[6,5]*lam_7_6 + B_Mat[7,5]*lam_7_7;
u_pred_6_5 := u_pred_6_5 - rMpc_StepAlpha*grad_u_6_5;
IF u_pred_6_5 > u_max_5 THEN u_pred_6_5 := u_max_5; ELSIF u_pred_6_5 < u_min_5 THEN u_pred_6_5 := u_min_5; END_IF;
grad_u_6_6 := R_Mat[6,0]*u_pred_6_0 + R_Mat[6,1]*u_pred_6_1 + R_Mat[6,2]*u_pred_6_2 + R_Mat[6,3]*u_pred_6_3 + R_Mat[6,4]*u_pred_6_4 + R_Mat[6,5]*u_pred_6_5 + R_Mat[6,6]*u_pred_6_6 + R_Mat[6,7]*u_pred_6_7 + B_Mat[0,6]*lam_7_0 + B_Mat[1,6]*lam_7_1 + B_Mat[2,6]*lam_7_2 + B_Mat[3,6]*lam_7_3 + B_Mat[4,6]*lam_7_4 + B_Mat[5,6]*lam_7_5 + B_Mat[6,6]*lam_7_6 + B_Mat[7,6]*lam_7_7;
u_pred_6_6 := u_pred_6_6 - rMpc_StepAlpha*grad_u_6_6;
IF u_pred_6_6 > u_max_6 THEN u_pred_6_6 := u_max_6; ELSIF u_pred_6_6 < u_min_6 THEN u_pred_6_6 := u_min_6; END_IF;
grad_u_6_7 := R_Mat[7,0]*u_pred_6_0 + R_Mat[7,1]*u_pred_6_1 + R_Mat[7,2]*u_pred_6_2 + R_Mat[7,3]*u_pred_6_3 + R_Mat[7,4]*u_pred_6_4 + R_Mat[7,5]*u_pred_6_5 + R_Mat[7,6]*u_pred_6_6 + R_Mat[7,7]*u_pred_6_7 + B_Mat[0,7]*lam_7_0 + B_Mat[1,7]*lam_7_1 + B_Mat[2,7]*lam_7_2 + B_Mat[3,7]*lam_7_3 + B_Mat[4,7]*lam_7_4 + B_Mat[5,7]*lam_7_5 + B_Mat[6,7]*lam_7_6 + B_Mat[7,7]*lam_7_7;
u_pred_6_7 := u_pred_6_7 - rMpc_StepAlpha*grad_u_6_7;
IF u_pred_6_7 > u_max_7 THEN u_pred_6_7 := u_max_7; ELSIF u_pred_6_7 < u_min_7 THEN u_pred_6_7 := u_min_7; END_IF;
(* Control Gradient & PGD Projection at Horizon Step k = 7 *)
grad_u_7_0 := R_Mat[0,0]*u_pred_7_0 + R_Mat[0,1]*u_pred_7_1 + R_Mat[0,2]*u_pred_7_2 + R_Mat[0,3]*u_pred_7_3 + R_Mat[0,4]*u_pred_7_4 + R_Mat[0,5]*u_pred_7_5 + R_Mat[0,6]*u_pred_7_6 + R_Mat[0,7]*u_pred_7_7 + B_Mat[0,0]*lam_8_0 + B_Mat[1,0]*lam_8_1 + B_Mat[2,0]*lam_8_2 + B_Mat[3,0]*lam_8_3 + B_Mat[4,0]*lam_8_4 + B_Mat[5,0]*lam_8_5 + B_Mat[6,0]*lam_8_6 + B_Mat[7,0]*lam_8_7;
u_pred_7_0 := u_pred_7_0 - rMpc_StepAlpha*grad_u_7_0;
IF u_pred_7_0 > u_max_0 THEN u_pred_7_0 := u_max_0; ELSIF u_pred_7_0 < u_min_0 THEN u_pred_7_0 := u_min_0; END_IF;
grad_u_7_1 := R_Mat[1,0]*u_pred_7_0 + R_Mat[1,1]*u_pred_7_1 + R_Mat[1,2]*u_pred_7_2 + R_Mat[1,3]*u_pred_7_3 + R_Mat[1,4]*u_pred_7_4 + R_Mat[1,5]*u_pred_7_5 + R_Mat[1,6]*u_pred_7_6 + R_Mat[1,7]*u_pred_7_7 + B_Mat[0,1]*lam_8_0 + B_Mat[1,1]*lam_8_1 + B_Mat[2,1]*lam_8_2 + B_Mat[3,1]*lam_8_3 + B_Mat[4,1]*lam_8_4 + B_Mat[5,1]*lam_8_5 + B_Mat[6,1]*lam_8_6 + B_Mat[7,1]*lam_8_7;
u_pred_7_1 := u_pred_7_1 - rMpc_StepAlpha*grad_u_7_1;
IF u_pred_7_1 > u_max_1 THEN u_pred_7_1 := u_max_1; ELSIF u_pred_7_1 < u_min_1 THEN u_pred_7_1 := u_min_1; END_IF;
grad_u_7_2 := R_Mat[2,0]*u_pred_7_0 + R_Mat[2,1]*u_pred_7_1 + R_Mat[2,2]*u_pred_7_2 + R_Mat[2,3]*u_pred_7_3 + R_Mat[2,4]*u_pred_7_4 + R_Mat[2,5]*u_pred_7_5 + R_Mat[2,6]*u_pred_7_6 + R_Mat[2,7]*u_pred_7_7 + B_Mat[0,2]*lam_8_0 + B_Mat[1,2]*lam_8_1 + B_Mat[2,2]*lam_8_2 + B_Mat[3,2]*lam_8_3 + B_Mat[4,2]*lam_8_4 + B_Mat[5,2]*lam_8_5 + B_Mat[6,2]*lam_8_6 + B_Mat[7,2]*lam_8_7;
u_pred_7_2 := u_pred_7_2 - rMpc_StepAlpha*grad_u_7_2;
IF u_pred_7_2 > u_max_2 THEN u_pred_7_2 := u_max_2; ELSIF u_pred_7_2 < u_min_2 THEN u_pred_7_2 := u_min_2; END_IF;
grad_u_7_3 := R_Mat[3,0]*u_pred_7_0 + R_Mat[3,1]*u_pred_7_1 + R_Mat[3,2]*u_pred_7_2 + R_Mat[3,3]*u_pred_7_3 + R_Mat[3,4]*u_pred_7_4 + R_Mat[3,5]*u_pred_7_5 + R_Mat[3,6]*u_pred_7_6 + R_Mat[3,7]*u_pred_7_7 + B_Mat[0,3]*lam_8_0 + B_Mat[1,3]*lam_8_1 + B_Mat[2,3]*lam_8_2 + B_Mat[3,3]*lam_8_3 + B_Mat[4,3]*lam_8_4 + B_Mat[5,3]*lam_8_5 + B_Mat[6,3]*lam_8_6 + B_Mat[7,3]*lam_8_7;
u_pred_7_3 := u_pred_7_3 - rMpc_StepAlpha*grad_u_7_3;
IF u_pred_7_3 > u_max_3 THEN u_pred_7_3 := u_max_3; ELSIF u_pred_7_3 < u_min_3 THEN u_pred_7_3 := u_min_3; END_IF;
grad_u_7_4 := R_Mat[4,0]*u_pred_7_0 + R_Mat[4,1]*u_pred_7_1 + R_Mat[4,2]*u_pred_7_2 + R_Mat[4,3]*u_pred_7_3 + R_Mat[4,4]*u_pred_7_4 + R_Mat[4,5]*u_pred_7_5 + R_Mat[4,6]*u_pred_7_6 + R_Mat[4,7]*u_pred_7_7 + B_Mat[0,4]*lam_8_0 + B_Mat[1,4]*lam_8_1 + B_Mat[2,4]*lam_8_2 + B_Mat[3,4]*lam_8_3 + B_Mat[4,4]*lam_8_4 + B_Mat[5,4]*lam_8_5 + B_Mat[6,4]*lam_8_6 + B_Mat[7,4]*lam_8_7;
u_pred_7_4 := u_pred_7_4 - rMpc_StepAlpha*grad_u_7_4;
IF u_pred_7_4 > u_max_4 THEN u_pred_7_4 := u_max_4; ELSIF u_pred_7_4 < u_min_4 THEN u_pred_7_4 := u_min_4; END_IF;
grad_u_7_5 := R_Mat[5,0]*u_pred_7_0 + R_Mat[5,1]*u_pred_7_1 + R_Mat[5,2]*u_pred_7_2 + R_Mat[5,3]*u_pred_7_3 + R_Mat[5,4]*u_pred_7_4 + R_Mat[5,5]*u_pred_7_5 + R_Mat[5,6]*u_pred_7_6 + R_Mat[5,7]*u_pred_7_7 + B_Mat[0,5]*lam_8_0 + B_Mat[1,5]*lam_8_1 + B_Mat[2,5]*lam_8_2 + B_Mat[3,5]*lam_8_3 + B_Mat[4,5]*lam_8_4 + B_Mat[5,5]*lam_8_5 + B_Mat[6,5]*lam_8_6 + B_Mat[7,5]*lam_8_7;
u_pred_7_5 := u_pred_7_5 - rMpc_StepAlpha*grad_u_7_5;
IF u_pred_7_5 > u_max_5 THEN u_pred_7_5 := u_max_5; ELSIF u_pred_7_5 < u_min_5 THEN u_pred_7_5 := u_min_5; END_IF;
grad_u_7_6 := R_Mat[6,0]*u_pred_7_0 + R_Mat[6,1]*u_pred_7_1 + R_Mat[6,2]*u_pred_7_2 + R_Mat[6,3]*u_pred_7_3 + R_Mat[6,4]*u_pred_7_4 + R_Mat[6,5]*u_pred_7_5 + R_Mat[6,6]*u_pred_7_6 + R_Mat[6,7]*u_pred_7_7 + B_Mat[0,6]*lam_8_0 + B_Mat[1,6]*lam_8_1 + B_Mat[2,6]*lam_8_2 + B_Mat[3,6]*lam_8_3 + B_Mat[4,6]*lam_8_4 + B_Mat[5,6]*lam_8_5 + B_Mat[6,6]*lam_8_6 + B_Mat[7,6]*lam_8_7;
u_pred_7_6 := u_pred_7_6 - rMpc_StepAlpha*grad_u_7_6;
IF u_pred_7_6 > u_max_6 THEN u_pred_7_6 := u_max_6; ELSIF u_pred_7_6 < u_min_6 THEN u_pred_7_6 := u_min_6; END_IF;
grad_u_7_7 := R_Mat[7,0]*u_pred_7_0 + R_Mat[7,1]*u_pred_7_1 + R_Mat[7,2]*u_pred_7_2 + R_Mat[7,3]*u_pred_7_3 + R_Mat[7,4]*u_pred_7_4 + R_Mat[7,5]*u_pred_7_5 + R_Mat[7,6]*u_pred_7_6 + R_Mat[7,7]*u_pred_7_7 + B_Mat[0,7]*lam_8_0 + B_Mat[1,7]*lam_8_1 + B_Mat[2,7]*lam_8_2 + B_Mat[3,7]*lam_8_3 + B_Mat[4,7]*lam_8_4 + B_Mat[5,7]*lam_8_5 + B_Mat[6,7]*lam_8_6 + B_Mat[7,7]*lam_8_7;
u_pred_7_7 := u_pred_7_7 - rMpc_StepAlpha*grad_u_7_7;
IF u_pred_7_7 > u_max_7 THEN u_pred_7_7 := u_max_7; ELSIF u_pred_7_7 < u_min_7 THEN u_pred_7_7 := u_min_7; END_IF;

(* --- 3.3: Final Converged Rollout & Quadratic Objective Value rMPC_TotalCost_J --- *)
x_pred_1_0 := A_Mat[0,0]*x_pred_0_0 + A_Mat[0,1]*x_pred_0_1 + A_Mat[0,2]*x_pred_0_2 + A_Mat[0,3]*x_pred_0_3 + A_Mat[0,4]*x_pred_0_4 + A_Mat[0,5]*x_pred_0_5 + A_Mat[0,6]*x_pred_0_6 + A_Mat[0,7]*x_pred_0_7 + B_Mat[0,0]*u_pred_0_0 + B_Mat[0,1]*u_pred_0_1 + B_Mat[0,2]*u_pred_0_2 + B_Mat[0,3]*u_pred_0_3 + B_Mat[0,4]*u_pred_0_4 + B_Mat[0,5]*u_pred_0_5 + B_Mat[0,6]*u_pred_0_6 + B_Mat[0,7]*u_pred_0_7;
x_pred_1_1 := A_Mat[1,0]*x_pred_0_0 + A_Mat[1,1]*x_pred_0_1 + A_Mat[1,2]*x_pred_0_2 + A_Mat[1,3]*x_pred_0_3 + A_Mat[1,4]*x_pred_0_4 + A_Mat[1,5]*x_pred_0_5 + A_Mat[1,6]*x_pred_0_6 + A_Mat[1,7]*x_pred_0_7 + B_Mat[1,0]*u_pred_0_0 + B_Mat[1,1]*u_pred_0_1 + B_Mat[1,2]*u_pred_0_2 + B_Mat[1,3]*u_pred_0_3 + B_Mat[1,4]*u_pred_0_4 + B_Mat[1,5]*u_pred_0_5 + B_Mat[1,6]*u_pred_0_6 + B_Mat[1,7]*u_pred_0_7;
x_pred_1_2 := A_Mat[2,0]*x_pred_0_0 + A_Mat[2,1]*x_pred_0_1 + A_Mat[2,2]*x_pred_0_2 + A_Mat[2,3]*x_pred_0_3 + A_Mat[2,4]*x_pred_0_4 + A_Mat[2,5]*x_pred_0_5 + A_Mat[2,6]*x_pred_0_6 + A_Mat[2,7]*x_pred_0_7 + B_Mat[2,0]*u_pred_0_0 + B_Mat[2,1]*u_pred_0_1 + B_Mat[2,2]*u_pred_0_2 + B_Mat[2,3]*u_pred_0_3 + B_Mat[2,4]*u_pred_0_4 + B_Mat[2,5]*u_pred_0_5 + B_Mat[2,6]*u_pred_0_6 + B_Mat[2,7]*u_pred_0_7;
x_pred_1_3 := A_Mat[3,0]*x_pred_0_0 + A_Mat[3,1]*x_pred_0_1 + A_Mat[3,2]*x_pred_0_2 + A_Mat[3,3]*x_pred_0_3 + A_Mat[3,4]*x_pred_0_4 + A_Mat[3,5]*x_pred_0_5 + A_Mat[3,6]*x_pred_0_6 + A_Mat[3,7]*x_pred_0_7 + B_Mat[3,0]*u_pred_0_0 + B_Mat[3,1]*u_pred_0_1 + B_Mat[3,2]*u_pred_0_2 + B_Mat[3,3]*u_pred_0_3 + B_Mat[3,4]*u_pred_0_4 + B_Mat[3,5]*u_pred_0_5 + B_Mat[3,6]*u_pred_0_6 + B_Mat[3,7]*u_pred_0_7;
x_pred_1_4 := A_Mat[4,0]*x_pred_0_0 + A_Mat[4,1]*x_pred_0_1 + A_Mat[4,2]*x_pred_0_2 + A_Mat[4,3]*x_pred_0_3 + A_Mat[4,4]*x_pred_0_4 + A_Mat[4,5]*x_pred_0_5 + A_Mat[4,6]*x_pred_0_6 + A_Mat[4,7]*x_pred_0_7 + B_Mat[4,0]*u_pred_0_0 + B_Mat[4,1]*u_pred_0_1 + B_Mat[4,2]*u_pred_0_2 + B_Mat[4,3]*u_pred_0_3 + B_Mat[4,4]*u_pred_0_4 + B_Mat[4,5]*u_pred_0_5 + B_Mat[4,6]*u_pred_0_6 + B_Mat[4,7]*u_pred_0_7;
x_pred_1_5 := A_Mat[5,0]*x_pred_0_0 + A_Mat[5,1]*x_pred_0_1 + A_Mat[5,2]*x_pred_0_2 + A_Mat[5,3]*x_pred_0_3 + A_Mat[5,4]*x_pred_0_4 + A_Mat[5,5]*x_pred_0_5 + A_Mat[5,6]*x_pred_0_6 + A_Mat[5,7]*x_pred_0_7 + B_Mat[5,0]*u_pred_0_0 + B_Mat[5,1]*u_pred_0_1 + B_Mat[5,2]*u_pred_0_2 + B_Mat[5,3]*u_pred_0_3 + B_Mat[5,4]*u_pred_0_4 + B_Mat[5,5]*u_pred_0_5 + B_Mat[5,6]*u_pred_0_6 + B_Mat[5,7]*u_pred_0_7;
x_pred_1_6 := A_Mat[6,0]*x_pred_0_0 + A_Mat[6,1]*x_pred_0_1 + A_Mat[6,2]*x_pred_0_2 + A_Mat[6,3]*x_pred_0_3 + A_Mat[6,4]*x_pred_0_4 + A_Mat[6,5]*x_pred_0_5 + A_Mat[6,6]*x_pred_0_6 + A_Mat[6,7]*x_pred_0_7 + B_Mat[6,0]*u_pred_0_0 + B_Mat[6,1]*u_pred_0_1 + B_Mat[6,2]*u_pred_0_2 + B_Mat[6,3]*u_pred_0_3 + B_Mat[6,4]*u_pred_0_4 + B_Mat[6,5]*u_pred_0_5 + B_Mat[6,6]*u_pred_0_6 + B_Mat[6,7]*u_pred_0_7;
x_pred_1_7 := A_Mat[7,0]*x_pred_0_0 + A_Mat[7,1]*x_pred_0_1 + A_Mat[7,2]*x_pred_0_2 + A_Mat[7,3]*x_pred_0_3 + A_Mat[7,4]*x_pred_0_4 + A_Mat[7,5]*x_pred_0_5 + A_Mat[7,6]*x_pred_0_6 + A_Mat[7,7]*x_pred_0_7 + B_Mat[7,0]*u_pred_0_0 + B_Mat[7,1]*u_pred_0_1 + B_Mat[7,2]*u_pred_0_2 + B_Mat[7,3]*u_pred_0_3 + B_Mat[7,4]*u_pred_0_4 + B_Mat[7,5]*u_pred_0_5 + B_Mat[7,6]*u_pred_0_6 + B_Mat[7,7]*u_pred_0_7;
x_pred_2_0 := A_Mat[0,0]*x_pred_1_0 + A_Mat[0,1]*x_pred_1_1 + A_Mat[0,2]*x_pred_1_2 + A_Mat[0,3]*x_pred_1_3 + A_Mat[0,4]*x_pred_1_4 + A_Mat[0,5]*x_pred_1_5 + A_Mat[0,6]*x_pred_1_6 + A_Mat[0,7]*x_pred_1_7 + B_Mat[0,0]*u_pred_1_0 + B_Mat[0,1]*u_pred_1_1 + B_Mat[0,2]*u_pred_1_2 + B_Mat[0,3]*u_pred_1_3 + B_Mat[0,4]*u_pred_1_4 + B_Mat[0,5]*u_pred_1_5 + B_Mat[0,6]*u_pred_1_6 + B_Mat[0,7]*u_pred_1_7;
x_pred_2_1 := A_Mat[1,0]*x_pred_1_0 + A_Mat[1,1]*x_pred_1_1 + A_Mat[1,2]*x_pred_1_2 + A_Mat[1,3]*x_pred_1_3 + A_Mat[1,4]*x_pred_1_4 + A_Mat[1,5]*x_pred_1_5 + A_Mat[1,6]*x_pred_1_6 + A_Mat[1,7]*x_pred_1_7 + B_Mat[1,0]*u_pred_1_0 + B_Mat[1,1]*u_pred_1_1 + B_Mat[1,2]*u_pred_1_2 + B_Mat[1,3]*u_pred_1_3 + B_Mat[1,4]*u_pred_1_4 + B_Mat[1,5]*u_pred_1_5 + B_Mat[1,6]*u_pred_1_6 + B_Mat[1,7]*u_pred_1_7;
x_pred_2_2 := A_Mat[2,0]*x_pred_1_0 + A_Mat[2,1]*x_pred_1_1 + A_Mat[2,2]*x_pred_1_2 + A_Mat[2,3]*x_pred_1_3 + A_Mat[2,4]*x_pred_1_4 + A_Mat[2,5]*x_pred_1_5 + A_Mat[2,6]*x_pred_1_6 + A_Mat[2,7]*x_pred_1_7 + B_Mat[2,0]*u_pred_1_0 + B_Mat[2,1]*u_pred_1_1 + B_Mat[2,2]*u_pred_1_2 + B_Mat[2,3]*u_pred_1_3 + B_Mat[2,4]*u_pred_1_4 + B_Mat[2,5]*u_pred_1_5 + B_Mat[2,6]*u_pred_1_6 + B_Mat[2,7]*u_pred_1_7;
x_pred_2_3 := A_Mat[3,0]*x_pred_1_0 + A_Mat[3,1]*x_pred_1_1 + A_Mat[3,2]*x_pred_1_2 + A_Mat[3,3]*x_pred_1_3 + A_Mat[3,4]*x_pred_1_4 + A_Mat[3,5]*x_pred_1_5 + A_Mat[3,6]*x_pred_1_6 + A_Mat[3,7]*x_pred_1_7 + B_Mat[3,0]*u_pred_1_0 + B_Mat[3,1]*u_pred_1_1 + B_Mat[3,2]*u_pred_1_2 + B_Mat[3,3]*u_pred_1_3 + B_Mat[3,4]*u_pred_1_4 + B_Mat[3,5]*u_pred_1_5 + B_Mat[3,6]*u_pred_1_6 + B_Mat[3,7]*u_pred_1_7;
x_pred_2_4 := A_Mat[4,0]*x_pred_1_0 + A_Mat[4,1]*x_pred_1_1 + A_Mat[4,2]*x_pred_1_2 + A_Mat[4,3]*x_pred_1_3 + A_Mat[4,4]*x_pred_1_4 + A_Mat[4,5]*x_pred_1_5 + A_Mat[4,6]*x_pred_1_6 + A_Mat[4,7]*x_pred_1_7 + B_Mat[4,0]*u_pred_1_0 + B_Mat[4,1]*u_pred_1_1 + B_Mat[4,2]*u_pred_1_2 + B_Mat[4,3]*u_pred_1_3 + B_Mat[4,4]*u_pred_1_4 + B_Mat[4,5]*u_pred_1_5 + B_Mat[4,6]*u_pred_1_6 + B_Mat[4,7]*u_pred_1_7;
x_pred_2_5 := A_Mat[5,0]*x_pred_1_0 + A_Mat[5,1]*x_pred_1_1 + A_Mat[5,2]*x_pred_1_2 + A_Mat[5,3]*x_pred_1_3 + A_Mat[5,4]*x_pred_1_4 + A_Mat[5,5]*x_pred_1_5 + A_Mat[5,6]*x_pred_1_6 + A_Mat[5,7]*x_pred_1_7 + B_Mat[5,0]*u_pred_1_0 + B_Mat[5,1]*u_pred_1_1 + B_Mat[5,2]*u_pred_1_2 + B_Mat[5,3]*u_pred_1_3 + B_Mat[5,4]*u_pred_1_4 + B_Mat[5,5]*u_pred_1_5 + B_Mat[5,6]*u_pred_1_6 + B_Mat[5,7]*u_pred_1_7;
x_pred_2_6 := A_Mat[6,0]*x_pred_1_0 + A_Mat[6,1]*x_pred_1_1 + A_Mat[6,2]*x_pred_1_2 + A_Mat[6,3]*x_pred_1_3 + A_Mat[6,4]*x_pred_1_4 + A_Mat[6,5]*x_pred_1_5 + A_Mat[6,6]*x_pred_1_6 + A_Mat[6,7]*x_pred_1_7 + B_Mat[6,0]*u_pred_1_0 + B_Mat[6,1]*u_pred_1_1 + B_Mat[6,2]*u_pred_1_2 + B_Mat[6,3]*u_pred_1_3 + B_Mat[6,4]*u_pred_1_4 + B_Mat[6,5]*u_pred_1_5 + B_Mat[6,6]*u_pred_1_6 + B_Mat[6,7]*u_pred_1_7;
x_pred_2_7 := A_Mat[7,0]*x_pred_1_0 + A_Mat[7,1]*x_pred_1_1 + A_Mat[7,2]*x_pred_1_2 + A_Mat[7,3]*x_pred_1_3 + A_Mat[7,4]*x_pred_1_4 + A_Mat[7,5]*x_pred_1_5 + A_Mat[7,6]*x_pred_1_6 + A_Mat[7,7]*x_pred_1_7 + B_Mat[7,0]*u_pred_1_0 + B_Mat[7,1]*u_pred_1_1 + B_Mat[7,2]*u_pred_1_2 + B_Mat[7,3]*u_pred_1_3 + B_Mat[7,4]*u_pred_1_4 + B_Mat[7,5]*u_pred_1_5 + B_Mat[7,6]*u_pred_1_6 + B_Mat[7,7]*u_pred_1_7;
x_pred_3_0 := A_Mat[0,0]*x_pred_2_0 + A_Mat[0,1]*x_pred_2_1 + A_Mat[0,2]*x_pred_2_2 + A_Mat[0,3]*x_pred_2_3 + A_Mat[0,4]*x_pred_2_4 + A_Mat[0,5]*x_pred_2_5 + A_Mat[0,6]*x_pred_2_6 + A_Mat[0,7]*x_pred_2_7 + B_Mat[0,0]*u_pred_2_0 + B_Mat[0,1]*u_pred_2_1 + B_Mat[0,2]*u_pred_2_2 + B_Mat[0,3]*u_pred_2_3 + B_Mat[0,4]*u_pred_2_4 + B_Mat[0,5]*u_pred_2_5 + B_Mat[0,6]*u_pred_2_6 + B_Mat[0,7]*u_pred_2_7;
x_pred_3_1 := A_Mat[1,0]*x_pred_2_0 + A_Mat[1,1]*x_pred_2_1 + A_Mat[1,2]*x_pred_2_2 + A_Mat[1,3]*x_pred_2_3 + A_Mat[1,4]*x_pred_2_4 + A_Mat[1,5]*x_pred_2_5 + A_Mat[1,6]*x_pred_2_6 + A_Mat[1,7]*x_pred_2_7 + B_Mat[1,0]*u_pred_2_0 + B_Mat[1,1]*u_pred_2_1 + B_Mat[1,2]*u_pred_2_2 + B_Mat[1,3]*u_pred_2_3 + B_Mat[1,4]*u_pred_2_4 + B_Mat[1,5]*u_pred_2_5 + B_Mat[1,6]*u_pred_2_6 + B_Mat[1,7]*u_pred_2_7;
x_pred_3_2 := A_Mat[2,0]*x_pred_2_0 + A_Mat[2,1]*x_pred_2_1 + A_Mat[2,2]*x_pred_2_2 + A_Mat[2,3]*x_pred_2_3 + A_Mat[2,4]*x_pred_2_4 + A_Mat[2,5]*x_pred_2_5 + A_Mat[2,6]*x_pred_2_6 + A_Mat[2,7]*x_pred_2_7 + B_Mat[2,0]*u_pred_2_0 + B_Mat[2,1]*u_pred_2_1 + B_Mat[2,2]*u_pred_2_2 + B_Mat[2,3]*u_pred_2_3 + B_Mat[2,4]*u_pred_2_4 + B_Mat[2,5]*u_pred_2_5 + B_Mat[2,6]*u_pred_2_6 + B_Mat[2,7]*u_pred_2_7;
x_pred_3_3 := A_Mat[3,0]*x_pred_2_0 + A_Mat[3,1]*x_pred_2_1 + A_Mat[3,2]*x_pred_2_2 + A_Mat[3,3]*x_pred_2_3 + A_Mat[3,4]*x_pred_2_4 + A_Mat[3,5]*x_pred_2_5 + A_Mat[3,6]*x_pred_2_6 + A_Mat[3,7]*x_pred_2_7 + B_Mat[3,0]*u_pred_2_0 + B_Mat[3,1]*u_pred_2_1 + B_Mat[3,2]*u_pred_2_2 + B_Mat[3,3]*u_pred_2_3 + B_Mat[3,4]*u_pred_2_4 + B_Mat[3,5]*u_pred_2_5 + B_Mat[3,6]*u_pred_2_6 + B_Mat[3,7]*u_pred_2_7;
x_pred_3_4 := A_Mat[4,0]*x_pred_2_0 + A_Mat[4,1]*x_pred_2_1 + A_Mat[4,2]*x_pred_2_2 + A_Mat[4,3]*x_pred_2_3 + A_Mat[4,4]*x_pred_2_4 + A_Mat[4,5]*x_pred_2_5 + A_Mat[4,6]*x_pred_2_6 + A_Mat[4,7]*x_pred_2_7 + B_Mat[4,0]*u_pred_2_0 + B_Mat[4,1]*u_pred_2_1 + B_Mat[4,2]*u_pred_2_2 + B_Mat[4,3]*u_pred_2_3 + B_Mat[4,4]*u_pred_2_4 + B_Mat[4,5]*u_pred_2_5 + B_Mat[4,6]*u_pred_2_6 + B_Mat[4,7]*u_pred_2_7;
x_pred_3_5 := A_Mat[5,0]*x_pred_2_0 + A_Mat[5,1]*x_pred_2_1 + A_Mat[5,2]*x_pred_2_2 + A_Mat[5,3]*x_pred_2_3 + A_Mat[5,4]*x_pred_2_4 + A_Mat[5,5]*x_pred_2_5 + A_Mat[5,6]*x_pred_2_6 + A_Mat[5,7]*x_pred_2_7 + B_Mat[5,0]*u_pred_2_0 + B_Mat[5,1]*u_pred_2_1 + B_Mat[5,2]*u_pred_2_2 + B_Mat[5,3]*u_pred_2_3 + B_Mat[5,4]*u_pred_2_4 + B_Mat[5,5]*u_pred_2_5 + B_Mat[5,6]*u_pred_2_6 + B_Mat[5,7]*u_pred_2_7;
x_pred_3_6 := A_Mat[6,0]*x_pred_2_0 + A_Mat[6,1]*x_pred_2_1 + A_Mat[6,2]*x_pred_2_2 + A_Mat[6,3]*x_pred_2_3 + A_Mat[6,4]*x_pred_2_4 + A_Mat[6,5]*x_pred_2_5 + A_Mat[6,6]*x_pred_2_6 + A_Mat[6,7]*x_pred_2_7 + B_Mat[6,0]*u_pred_2_0 + B_Mat[6,1]*u_pred_2_1 + B_Mat[6,2]*u_pred_2_2 + B_Mat[6,3]*u_pred_2_3 + B_Mat[6,4]*u_pred_2_4 + B_Mat[6,5]*u_pred_2_5 + B_Mat[6,6]*u_pred_2_6 + B_Mat[6,7]*u_pred_2_7;
x_pred_3_7 := A_Mat[7,0]*x_pred_2_0 + A_Mat[7,1]*x_pred_2_1 + A_Mat[7,2]*x_pred_2_2 + A_Mat[7,3]*x_pred_2_3 + A_Mat[7,4]*x_pred_2_4 + A_Mat[7,5]*x_pred_2_5 + A_Mat[7,6]*x_pred_2_6 + A_Mat[7,7]*x_pred_2_7 + B_Mat[7,0]*u_pred_2_0 + B_Mat[7,1]*u_pred_2_1 + B_Mat[7,2]*u_pred_2_2 + B_Mat[7,3]*u_pred_2_3 + B_Mat[7,4]*u_pred_2_4 + B_Mat[7,5]*u_pred_2_5 + B_Mat[7,6]*u_pred_2_6 + B_Mat[7,7]*u_pred_2_7;
x_pred_4_0 := A_Mat[0,0]*x_pred_3_0 + A_Mat[0,1]*x_pred_3_1 + A_Mat[0,2]*x_pred_3_2 + A_Mat[0,3]*x_pred_3_3 + A_Mat[0,4]*x_pred_3_4 + A_Mat[0,5]*x_pred_3_5 + A_Mat[0,6]*x_pred_3_6 + A_Mat[0,7]*x_pred_3_7 + B_Mat[0,0]*u_pred_3_0 + B_Mat[0,1]*u_pred_3_1 + B_Mat[0,2]*u_pred_3_2 + B_Mat[0,3]*u_pred_3_3 + B_Mat[0,4]*u_pred_3_4 + B_Mat[0,5]*u_pred_3_5 + B_Mat[0,6]*u_pred_3_6 + B_Mat[0,7]*u_pred_3_7;
x_pred_4_1 := A_Mat[1,0]*x_pred_3_0 + A_Mat[1,1]*x_pred_3_1 + A_Mat[1,2]*x_pred_3_2 + A_Mat[1,3]*x_pred_3_3 + A_Mat[1,4]*x_pred_3_4 + A_Mat[1,5]*x_pred_3_5 + A_Mat[1,6]*x_pred_3_6 + A_Mat[1,7]*x_pred_3_7 + B_Mat[1,0]*u_pred_3_0 + B_Mat[1,1]*u_pred_3_1 + B_Mat[1,2]*u_pred_3_2 + B_Mat[1,3]*u_pred_3_3 + B_Mat[1,4]*u_pred_3_4 + B_Mat[1,5]*u_pred_3_5 + B_Mat[1,6]*u_pred_3_6 + B_Mat[1,7]*u_pred_3_7;
x_pred_4_2 := A_Mat[2,0]*x_pred_3_0 + A_Mat[2,1]*x_pred_3_1 + A_Mat[2,2]*x_pred_3_2 + A_Mat[2,3]*x_pred_3_3 + A_Mat[2,4]*x_pred_3_4 + A_Mat[2,5]*x_pred_3_5 + A_Mat[2,6]*x_pred_3_6 + A_Mat[2,7]*x_pred_3_7 + B_Mat[2,0]*u_pred_3_0 + B_Mat[2,1]*u_pred_3_1 + B_Mat[2,2]*u_pred_3_2 + B_Mat[2,3]*u_pred_3_3 + B_Mat[2,4]*u_pred_3_4 + B_Mat[2,5]*u_pred_3_5 + B_Mat[2,6]*u_pred_3_6 + B_Mat[2,7]*u_pred_3_7;
x_pred_4_3 := A_Mat[3,0]*x_pred_3_0 + A_Mat[3,1]*x_pred_3_1 + A_Mat[3,2]*x_pred_3_2 + A_Mat[3,3]*x_pred_3_3 + A_Mat[3,4]*x_pred_3_4 + A_Mat[3,5]*x_pred_3_5 + A_Mat[3,6]*x_pred_3_6 + A_Mat[3,7]*x_pred_3_7 + B_Mat[3,0]*u_pred_3_0 + B_Mat[3,1]*u_pred_3_1 + B_Mat[3,2]*u_pred_3_2 + B_Mat[3,3]*u_pred_3_3 + B_Mat[3,4]*u_pred_3_4 + B_Mat[3,5]*u_pred_3_5 + B_Mat[3,6]*u_pred_3_6 + B_Mat[3,7]*u_pred_3_7;
x_pred_4_4 := A_Mat[4,0]*x_pred_3_0 + A_Mat[4,1]*x_pred_3_1 + A_Mat[4,2]*x_pred_3_2 + A_Mat[4,3]*x_pred_3_3 + A_Mat[4,4]*x_pred_3_4 + A_Mat[4,5]*x_pred_3_5 + A_Mat[4,6]*x_pred_3_6 + A_Mat[4,7]*x_pred_3_7 + B_Mat[4,0]*u_pred_3_0 + B_Mat[4,1]*u_pred_3_1 + B_Mat[4,2]*u_pred_3_2 + B_Mat[4,3]*u_pred_3_3 + B_Mat[4,4]*u_pred_3_4 + B_Mat[4,5]*u_pred_3_5 + B_Mat[4,6]*u_pred_3_6 + B_Mat[4,7]*u_pred_3_7;
x_pred_4_5 := A_Mat[5,0]*x_pred_3_0 + A_Mat[5,1]*x_pred_3_1 + A_Mat[5,2]*x_pred_3_2 + A_Mat[5,3]*x_pred_3_3 + A_Mat[5,4]*x_pred_3_4 + A_Mat[5,5]*x_pred_3_5 + A_Mat[5,6]*x_pred_3_6 + A_Mat[5,7]*x_pred_3_7 + B_Mat[5,0]*u_pred_3_0 + B_Mat[5,1]*u_pred_3_1 + B_Mat[5,2]*u_pred_3_2 + B_Mat[5,3]*u_pred_3_3 + B_Mat[5,4]*u_pred_3_4 + B_Mat[5,5]*u_pred_3_5 + B_Mat[5,6]*u_pred_3_6 + B_Mat[5,7]*u_pred_3_7;
x_pred_4_6 := A_Mat[6,0]*x_pred_3_0 + A_Mat[6,1]*x_pred_3_1 + A_Mat[6,2]*x_pred_3_2 + A_Mat[6,3]*x_pred_3_3 + A_Mat[6,4]*x_pred_3_4 + A_Mat[6,5]*x_pred_3_5 + A_Mat[6,6]*x_pred_3_6 + A_Mat[6,7]*x_pred_3_7 + B_Mat[6,0]*u_pred_3_0 + B_Mat[6,1]*u_pred_3_1 + B_Mat[6,2]*u_pred_3_2 + B_Mat[6,3]*u_pred_3_3 + B_Mat[6,4]*u_pred_3_4 + B_Mat[6,5]*u_pred_3_5 + B_Mat[6,6]*u_pred_3_6 + B_Mat[6,7]*u_pred_3_7;
x_pred_4_7 := A_Mat[7,0]*x_pred_3_0 + A_Mat[7,1]*x_pred_3_1 + A_Mat[7,2]*x_pred_3_2 + A_Mat[7,3]*x_pred_3_3 + A_Mat[7,4]*x_pred_3_4 + A_Mat[7,5]*x_pred_3_5 + A_Mat[7,6]*x_pred_3_6 + A_Mat[7,7]*x_pred_3_7 + B_Mat[7,0]*u_pred_3_0 + B_Mat[7,1]*u_pred_3_1 + B_Mat[7,2]*u_pred_3_2 + B_Mat[7,3]*u_pred_3_3 + B_Mat[7,4]*u_pred_3_4 + B_Mat[7,5]*u_pred_3_5 + B_Mat[7,6]*u_pred_3_6 + B_Mat[7,7]*u_pred_3_7;
x_pred_5_0 := A_Mat[0,0]*x_pred_4_0 + A_Mat[0,1]*x_pred_4_1 + A_Mat[0,2]*x_pred_4_2 + A_Mat[0,3]*x_pred_4_3 + A_Mat[0,4]*x_pred_4_4 + A_Mat[0,5]*x_pred_4_5 + A_Mat[0,6]*x_pred_4_6 + A_Mat[0,7]*x_pred_4_7 + B_Mat[0,0]*u_pred_4_0 + B_Mat[0,1]*u_pred_4_1 + B_Mat[0,2]*u_pred_4_2 + B_Mat[0,3]*u_pred_4_3 + B_Mat[0,4]*u_pred_4_4 + B_Mat[0,5]*u_pred_4_5 + B_Mat[0,6]*u_pred_4_6 + B_Mat[0,7]*u_pred_4_7;
x_pred_5_1 := A_Mat[1,0]*x_pred_4_0 + A_Mat[1,1]*x_pred_4_1 + A_Mat[1,2]*x_pred_4_2 + A_Mat[1,3]*x_pred_4_3 + A_Mat[1,4]*x_pred_4_4 + A_Mat[1,5]*x_pred_4_5 + A_Mat[1,6]*x_pred_4_6 + A_Mat[1,7]*x_pred_4_7 + B_Mat[1,0]*u_pred_4_0 + B_Mat[1,1]*u_pred_4_1 + B_Mat[1,2]*u_pred_4_2 + B_Mat[1,3]*u_pred_4_3 + B_Mat[1,4]*u_pred_4_4 + B_Mat[1,5]*u_pred_4_5 + B_Mat[1,6]*u_pred_4_6 + B_Mat[1,7]*u_pred_4_7;
x_pred_5_2 := A_Mat[2,0]*x_pred_4_0 + A_Mat[2,1]*x_pred_4_1 + A_Mat[2,2]*x_pred_4_2 + A_Mat[2,3]*x_pred_4_3 + A_Mat[2,4]*x_pred_4_4 + A_Mat[2,5]*x_pred_4_5 + A_Mat[2,6]*x_pred_4_6 + A_Mat[2,7]*x_pred_4_7 + B_Mat[2,0]*u_pred_4_0 + B_Mat[2,1]*u_pred_4_1 + B_Mat[2,2]*u_pred_4_2 + B_Mat[2,3]*u_pred_4_3 + B_Mat[2,4]*u_pred_4_4 + B_Mat[2,5]*u_pred_4_5 + B_Mat[2,6]*u_pred_4_6 + B_Mat[2,7]*u_pred_4_7;
x_pred_5_3 := A_Mat[3,0]*x_pred_4_0 + A_Mat[3,1]*x_pred_4_1 + A_Mat[3,2]*x_pred_4_2 + A_Mat[3,3]*x_pred_4_3 + A_Mat[3,4]*x_pred_4_4 + A_Mat[3,5]*x_pred_4_5 + A_Mat[3,6]*x_pred_4_6 + A_Mat[3,7]*x_pred_4_7 + B_Mat[3,0]*u_pred_4_0 + B_Mat[3,1]*u_pred_4_1 + B_Mat[3,2]*u_pred_4_2 + B_Mat[3,3]*u_pred_4_3 + B_Mat[3,4]*u_pred_4_4 + B_Mat[3,5]*u_pred_4_5 + B_Mat[3,6]*u_pred_4_6 + B_Mat[3,7]*u_pred_4_7;
x_pred_5_4 := A_Mat[4,0]*x_pred_4_0 + A_Mat[4,1]*x_pred_4_1 + A_Mat[4,2]*x_pred_4_2 + A_Mat[4,3]*x_pred_4_3 + A_Mat[4,4]*x_pred_4_4 + A_Mat[4,5]*x_pred_4_5 + A_Mat[4,6]*x_pred_4_6 + A_Mat[4,7]*x_pred_4_7 + B_Mat[4,0]*u_pred_4_0 + B_Mat[4,1]*u_pred_4_1 + B_Mat[4,2]*u_pred_4_2 + B_Mat[4,3]*u_pred_4_3 + B_Mat[4,4]*u_pred_4_4 + B_Mat[4,5]*u_pred_4_5 + B_Mat[4,6]*u_pred_4_6 + B_Mat[4,7]*u_pred_4_7;
x_pred_5_5 := A_Mat[5,0]*x_pred_4_0 + A_Mat[5,1]*x_pred_4_1 + A_Mat[5,2]*x_pred_4_2 + A_Mat[5,3]*x_pred_4_3 + A_Mat[5,4]*x_pred_4_4 + A_Mat[5,5]*x_pred_4_5 + A_Mat[5,6]*x_pred_4_6 + A_Mat[5,7]*x_pred_4_7 + B_Mat[5,0]*u_pred_4_0 + B_Mat[5,1]*u_pred_4_1 + B_Mat[5,2]*u_pred_4_2 + B_Mat[5,3]*u_pred_4_3 + B_Mat[5,4]*u_pred_4_4 + B_Mat[5,5]*u_pred_4_5 + B_Mat[5,6]*u_pred_4_6 + B_Mat[5,7]*u_pred_4_7;
x_pred_5_6 := A_Mat[6,0]*x_pred_4_0 + A_Mat[6,1]*x_pred_4_1 + A_Mat[6,2]*x_pred_4_2 + A_Mat[6,3]*x_pred_4_3 + A_Mat[6,4]*x_pred_4_4 + A_Mat[6,5]*x_pred_4_5 + A_Mat[6,6]*x_pred_4_6 + A_Mat[6,7]*x_pred_4_7 + B_Mat[6,0]*u_pred_4_0 + B_Mat[6,1]*u_pred_4_1 + B_Mat[6,2]*u_pred_4_2 + B_Mat[6,3]*u_pred_4_3 + B_Mat[6,4]*u_pred_4_4 + B_Mat[6,5]*u_pred_4_5 + B_Mat[6,6]*u_pred_4_6 + B_Mat[6,7]*u_pred_4_7;
x_pred_5_7 := A_Mat[7,0]*x_pred_4_0 + A_Mat[7,1]*x_pred_4_1 + A_Mat[7,2]*x_pred_4_2 + A_Mat[7,3]*x_pred_4_3 + A_Mat[7,4]*x_pred_4_4 + A_Mat[7,5]*x_pred_4_5 + A_Mat[7,6]*x_pred_4_6 + A_Mat[7,7]*x_pred_4_7 + B_Mat[7,0]*u_pred_4_0 + B_Mat[7,1]*u_pred_4_1 + B_Mat[7,2]*u_pred_4_2 + B_Mat[7,3]*u_pred_4_3 + B_Mat[7,4]*u_pred_4_4 + B_Mat[7,5]*u_pred_4_5 + B_Mat[7,6]*u_pred_4_6 + B_Mat[7,7]*u_pred_4_7;
x_pred_6_0 := A_Mat[0,0]*x_pred_5_0 + A_Mat[0,1]*x_pred_5_1 + A_Mat[0,2]*x_pred_5_2 + A_Mat[0,3]*x_pred_5_3 + A_Mat[0,4]*x_pred_5_4 + A_Mat[0,5]*x_pred_5_5 + A_Mat[0,6]*x_pred_5_6 + A_Mat[0,7]*x_pred_5_7 + B_Mat[0,0]*u_pred_5_0 + B_Mat[0,1]*u_pred_5_1 + B_Mat[0,2]*u_pred_5_2 + B_Mat[0,3]*u_pred_5_3 + B_Mat[0,4]*u_pred_5_4 + B_Mat[0,5]*u_pred_5_5 + B_Mat[0,6]*u_pred_5_6 + B_Mat[0,7]*u_pred_5_7;
x_pred_6_1 := A_Mat[1,0]*x_pred_5_0 + A_Mat[1,1]*x_pred_5_1 + A_Mat[1,2]*x_pred_5_2 + A_Mat[1,3]*x_pred_5_3 + A_Mat[1,4]*x_pred_5_4 + A_Mat[1,5]*x_pred_5_5 + A_Mat[1,6]*x_pred_5_6 + A_Mat[1,7]*x_pred_5_7 + B_Mat[1,0]*u_pred_5_0 + B_Mat[1,1]*u_pred_5_1 + B_Mat[1,2]*u_pred_5_2 + B_Mat[1,3]*u_pred_5_3 + B_Mat[1,4]*u_pred_5_4 + B_Mat[1,5]*u_pred_5_5 + B_Mat[1,6]*u_pred_5_6 + B_Mat[1,7]*u_pred_5_7;
x_pred_6_2 := A_Mat[2,0]*x_pred_5_0 + A_Mat[2,1]*x_pred_5_1 + A_Mat[2,2]*x_pred_5_2 + A_Mat[2,3]*x_pred_5_3 + A_Mat[2,4]*x_pred_5_4 + A_Mat[2,5]*x_pred_5_5 + A_Mat[2,6]*x_pred_5_6 + A_Mat[2,7]*x_pred_5_7 + B_Mat[2,0]*u_pred_5_0 + B_Mat[2,1]*u_pred_5_1 + B_Mat[2,2]*u_pred_5_2 + B_Mat[2,3]*u_pred_5_3 + B_Mat[2,4]*u_pred_5_4 + B_Mat[2,5]*u_pred_5_5 + B_Mat[2,6]*u_pred_5_6 + B_Mat[2,7]*u_pred_5_7;
x_pred_6_3 := A_Mat[3,0]*x_pred_5_0 + A_Mat[3,1]*x_pred_5_1 + A_Mat[3,2]*x_pred_5_2 + A_Mat[3,3]*x_pred_5_3 + A_Mat[3,4]*x_pred_5_4 + A_Mat[3,5]*x_pred_5_5 + A_Mat[3,6]*x_pred_5_6 + A_Mat[3,7]*x_pred_5_7 + B_Mat[3,0]*u_pred_5_0 + B_Mat[3,1]*u_pred_5_1 + B_Mat[3,2]*u_pred_5_2 + B_Mat[3,3]*u_pred_5_3 + B_Mat[3,4]*u_pred_5_4 + B_Mat[3,5]*u_pred_5_5 + B_Mat[3,6]*u_pred_5_6 + B_Mat[3,7]*u_pred_5_7;
x_pred_6_4 := A_Mat[4,0]*x_pred_5_0 + A_Mat[4,1]*x_pred_5_1 + A_Mat[4,2]*x_pred_5_2 + A_Mat[4,3]*x_pred_5_3 + A_Mat[4,4]*x_pred_5_4 + A_Mat[4,5]*x_pred_5_5 + A_Mat[4,6]*x_pred_5_6 + A_Mat[4,7]*x_pred_5_7 + B_Mat[4,0]*u_pred_5_0 + B_Mat[4,1]*u_pred_5_1 + B_Mat[4,2]*u_pred_5_2 + B_Mat[4,3]*u_pred_5_3 + B_Mat[4,4]*u_pred_5_4 + B_Mat[4,5]*u_pred_5_5 + B_Mat[4,6]*u_pred_5_6 + B_Mat[4,7]*u_pred_5_7;
x_pred_6_5 := A_Mat[5,0]*x_pred_5_0 + A_Mat[5,1]*x_pred_5_1 + A_Mat[5,2]*x_pred_5_2 + A_Mat[5,3]*x_pred_5_3 + A_Mat[5,4]*x_pred_5_4 + A_Mat[5,5]*x_pred_5_5 + A_Mat[5,6]*x_pred_5_6 + A_Mat[5,7]*x_pred_5_7 + B_Mat[5,0]*u_pred_5_0 + B_Mat[5,1]*u_pred_5_1 + B_Mat[5,2]*u_pred_5_2 + B_Mat[5,3]*u_pred_5_3 + B_Mat[5,4]*u_pred_5_4 + B_Mat[5,5]*u_pred_5_5 + B_Mat[5,6]*u_pred_5_6 + B_Mat[5,7]*u_pred_5_7;
x_pred_6_6 := A_Mat[6,0]*x_pred_5_0 + A_Mat[6,1]*x_pred_5_1 + A_Mat[6,2]*x_pred_5_2 + A_Mat[6,3]*x_pred_5_3 + A_Mat[6,4]*x_pred_5_4 + A_Mat[6,5]*x_pred_5_5 + A_Mat[6,6]*x_pred_5_6 + A_Mat[6,7]*x_pred_5_7 + B_Mat[6,0]*u_pred_5_0 + B_Mat[6,1]*u_pred_5_1 + B_Mat[6,2]*u_pred_5_2 + B_Mat[6,3]*u_pred_5_3 + B_Mat[6,4]*u_pred_5_4 + B_Mat[6,5]*u_pred_5_5 + B_Mat[6,6]*u_pred_5_6 + B_Mat[6,7]*u_pred_5_7;
x_pred_6_7 := A_Mat[7,0]*x_pred_5_0 + A_Mat[7,1]*x_pred_5_1 + A_Mat[7,2]*x_pred_5_2 + A_Mat[7,3]*x_pred_5_3 + A_Mat[7,4]*x_pred_5_4 + A_Mat[7,5]*x_pred_5_5 + A_Mat[7,6]*x_pred_5_6 + A_Mat[7,7]*x_pred_5_7 + B_Mat[7,0]*u_pred_5_0 + B_Mat[7,1]*u_pred_5_1 + B_Mat[7,2]*u_pred_5_2 + B_Mat[7,3]*u_pred_5_3 + B_Mat[7,4]*u_pred_5_4 + B_Mat[7,5]*u_pred_5_5 + B_Mat[7,6]*u_pred_5_6 + B_Mat[7,7]*u_pred_5_7;
x_pred_7_0 := A_Mat[0,0]*x_pred_6_0 + A_Mat[0,1]*x_pred_6_1 + A_Mat[0,2]*x_pred_6_2 + A_Mat[0,3]*x_pred_6_3 + A_Mat[0,4]*x_pred_6_4 + A_Mat[0,5]*x_pred_6_5 + A_Mat[0,6]*x_pred_6_6 + A_Mat[0,7]*x_pred_6_7 + B_Mat[0,0]*u_pred_6_0 + B_Mat[0,1]*u_pred_6_1 + B_Mat[0,2]*u_pred_6_2 + B_Mat[0,3]*u_pred_6_3 + B_Mat[0,4]*u_pred_6_4 + B_Mat[0,5]*u_pred_6_5 + B_Mat[0,6]*u_pred_6_6 + B_Mat[0,7]*u_pred_6_7;
x_pred_7_1 := A_Mat[1,0]*x_pred_6_0 + A_Mat[1,1]*x_pred_6_1 + A_Mat[1,2]*x_pred_6_2 + A_Mat[1,3]*x_pred_6_3 + A_Mat[1,4]*x_pred_6_4 + A_Mat[1,5]*x_pred_6_5 + A_Mat[1,6]*x_pred_6_6 + A_Mat[1,7]*x_pred_6_7 + B_Mat[1,0]*u_pred_6_0 + B_Mat[1,1]*u_pred_6_1 + B_Mat[1,2]*u_pred_6_2 + B_Mat[1,3]*u_pred_6_3 + B_Mat[1,4]*u_pred_6_4 + B_Mat[1,5]*u_pred_6_5 + B_Mat[1,6]*u_pred_6_6 + B_Mat[1,7]*u_pred_6_7;
x_pred_7_2 := A_Mat[2,0]*x_pred_6_0 + A_Mat[2,1]*x_pred_6_1 + A_Mat[2,2]*x_pred_6_2 + A_Mat[2,3]*x_pred_6_3 + A_Mat[2,4]*x_pred_6_4 + A_Mat[2,5]*x_pred_6_5 + A_Mat[2,6]*x_pred_6_6 + A_Mat[2,7]*x_pred_6_7 + B_Mat[2,0]*u_pred_6_0 + B_Mat[2,1]*u_pred_6_1 + B_Mat[2,2]*u_pred_6_2 + B_Mat[2,3]*u_pred_6_3 + B_Mat[2,4]*u_pred_6_4 + B_Mat[2,5]*u_pred_6_5 + B_Mat[2,6]*u_pred_6_6 + B_Mat[2,7]*u_pred_6_7;
x_pred_7_3 := A_Mat[3,0]*x_pred_6_0 + A_Mat[3,1]*x_pred_6_1 + A_Mat[3,2]*x_pred_6_2 + A_Mat[3,3]*x_pred_6_3 + A_Mat[3,4]*x_pred_6_4 + A_Mat[3,5]*x_pred_6_5 + A_Mat[3,6]*x_pred_6_6 + A_Mat[3,7]*x_pred_6_7 + B_Mat[3,0]*u_pred_6_0 + B_Mat[3,1]*u_pred_6_1 + B_Mat[3,2]*u_pred_6_2 + B_Mat[3,3]*u_pred_6_3 + B_Mat[3,4]*u_pred_6_4 + B_Mat[3,5]*u_pred_6_5 + B_Mat[3,6]*u_pred_6_6 + B_Mat[3,7]*u_pred_6_7;
x_pred_7_4 := A_Mat[4,0]*x_pred_6_0 + A_Mat[4,1]*x_pred_6_1 + A_Mat[4,2]*x_pred_6_2 + A_Mat[4,3]*x_pred_6_3 + A_Mat[4,4]*x_pred_6_4 + A_Mat[4,5]*x_pred_6_5 + A_Mat[4,6]*x_pred_6_6 + A_Mat[4,7]*x_pred_6_7 + B_Mat[4,0]*u_pred_6_0 + B_Mat[4,1]*u_pred_6_1 + B_Mat[4,2]*u_pred_6_2 + B_Mat[4,3]*u_pred_6_3 + B_Mat[4,4]*u_pred_6_4 + B_Mat[4,5]*u_pred_6_5 + B_Mat[4,6]*u_pred_6_6 + B_Mat[4,7]*u_pred_6_7;
x_pred_7_5 := A_Mat[5,0]*x_pred_6_0 + A_Mat[5,1]*x_pred_6_1 + A_Mat[5,2]*x_pred_6_2 + A_Mat[5,3]*x_pred_6_3 + A_Mat[5,4]*x_pred_6_4 + A_Mat[5,5]*x_pred_6_5 + A_Mat[5,6]*x_pred_6_6 + A_Mat[5,7]*x_pred_6_7 + B_Mat[5,0]*u_pred_6_0 + B_Mat[5,1]*u_pred_6_1 + B_Mat[5,2]*u_pred_6_2 + B_Mat[5,3]*u_pred_6_3 + B_Mat[5,4]*u_pred_6_4 + B_Mat[5,5]*u_pred_6_5 + B_Mat[5,6]*u_pred_6_6 + B_Mat[5,7]*u_pred_6_7;
x_pred_7_6 := A_Mat[6,0]*x_pred_6_0 + A_Mat[6,1]*x_pred_6_1 + A_Mat[6,2]*x_pred_6_2 + A_Mat[6,3]*x_pred_6_3 + A_Mat[6,4]*x_pred_6_4 + A_Mat[6,5]*x_pred_6_5 + A_Mat[6,6]*x_pred_6_6 + A_Mat[6,7]*x_pred_6_7 + B_Mat[6,0]*u_pred_6_0 + B_Mat[6,1]*u_pred_6_1 + B_Mat[6,2]*u_pred_6_2 + B_Mat[6,3]*u_pred_6_3 + B_Mat[6,4]*u_pred_6_4 + B_Mat[6,5]*u_pred_6_5 + B_Mat[6,6]*u_pred_6_6 + B_Mat[6,7]*u_pred_6_7;
x_pred_7_7 := A_Mat[7,0]*x_pred_6_0 + A_Mat[7,1]*x_pred_6_1 + A_Mat[7,2]*x_pred_6_2 + A_Mat[7,3]*x_pred_6_3 + A_Mat[7,4]*x_pred_6_4 + A_Mat[7,5]*x_pred_6_5 + A_Mat[7,6]*x_pred_6_6 + A_Mat[7,7]*x_pred_6_7 + B_Mat[7,0]*u_pred_6_0 + B_Mat[7,1]*u_pred_6_1 + B_Mat[7,2]*u_pred_6_2 + B_Mat[7,3]*u_pred_6_3 + B_Mat[7,4]*u_pred_6_4 + B_Mat[7,5]*u_pred_6_5 + B_Mat[7,6]*u_pred_6_6 + B_Mat[7,7]*u_pred_6_7;
x_pred_8_0 := A_Mat[0,0]*x_pred_7_0 + A_Mat[0,1]*x_pred_7_1 + A_Mat[0,2]*x_pred_7_2 + A_Mat[0,3]*x_pred_7_3 + A_Mat[0,4]*x_pred_7_4 + A_Mat[0,5]*x_pred_7_5 + A_Mat[0,6]*x_pred_7_6 + A_Mat[0,7]*x_pred_7_7 + B_Mat[0,0]*u_pred_7_0 + B_Mat[0,1]*u_pred_7_1 + B_Mat[0,2]*u_pred_7_2 + B_Mat[0,3]*u_pred_7_3 + B_Mat[0,4]*u_pred_7_4 + B_Mat[0,5]*u_pred_7_5 + B_Mat[0,6]*u_pred_7_6 + B_Mat[0,7]*u_pred_7_7;
x_pred_8_1 := A_Mat[1,0]*x_pred_7_0 + A_Mat[1,1]*x_pred_7_1 + A_Mat[1,2]*x_pred_7_2 + A_Mat[1,3]*x_pred_7_3 + A_Mat[1,4]*x_pred_7_4 + A_Mat[1,5]*x_pred_7_5 + A_Mat[1,6]*x_pred_7_6 + A_Mat[1,7]*x_pred_7_7 + B_Mat[1,0]*u_pred_7_0 + B_Mat[1,1]*u_pred_7_1 + B_Mat[1,2]*u_pred_7_2 + B_Mat[1,3]*u_pred_7_3 + B_Mat[1,4]*u_pred_7_4 + B_Mat[1,5]*u_pred_7_5 + B_Mat[1,6]*u_pred_7_6 + B_Mat[1,7]*u_pred_7_7;
x_pred_8_2 := A_Mat[2,0]*x_pred_7_0 + A_Mat[2,1]*x_pred_7_1 + A_Mat[2,2]*x_pred_7_2 + A_Mat[2,3]*x_pred_7_3 + A_Mat[2,4]*x_pred_7_4 + A_Mat[2,5]*x_pred_7_5 + A_Mat[2,6]*x_pred_7_6 + A_Mat[2,7]*x_pred_7_7 + B_Mat[2,0]*u_pred_7_0 + B_Mat[2,1]*u_pred_7_1 + B_Mat[2,2]*u_pred_7_2 + B_Mat[2,3]*u_pred_7_3 + B_Mat[2,4]*u_pred_7_4 + B_Mat[2,5]*u_pred_7_5 + B_Mat[2,6]*u_pred_7_6 + B_Mat[2,7]*u_pred_7_7;
x_pred_8_3 := A_Mat[3,0]*x_pred_7_0 + A_Mat[3,1]*x_pred_7_1 + A_Mat[3,2]*x_pred_7_2 + A_Mat[3,3]*x_pred_7_3 + A_Mat[3,4]*x_pred_7_4 + A_Mat[3,5]*x_pred_7_5 + A_Mat[3,6]*x_pred_7_6 + A_Mat[3,7]*x_pred_7_7 + B_Mat[3,0]*u_pred_7_0 + B_Mat[3,1]*u_pred_7_1 + B_Mat[3,2]*u_pred_7_2 + B_Mat[3,3]*u_pred_7_3 + B_Mat[3,4]*u_pred_7_4 + B_Mat[3,5]*u_pred_7_5 + B_Mat[3,6]*u_pred_7_6 + B_Mat[3,7]*u_pred_7_7;
x_pred_8_4 := A_Mat[4,0]*x_pred_7_0 + A_Mat[4,1]*x_pred_7_1 + A_Mat[4,2]*x_pred_7_2 + A_Mat[4,3]*x_pred_7_3 + A_Mat[4,4]*x_pred_7_4 + A_Mat[4,5]*x_pred_7_5 + A_Mat[4,6]*x_pred_7_6 + A_Mat[4,7]*x_pred_7_7 + B_Mat[4,0]*u_pred_7_0 + B_Mat[4,1]*u_pred_7_1 + B_Mat[4,2]*u_pred_7_2 + B_Mat[4,3]*u_pred_7_3 + B_Mat[4,4]*u_pred_7_4 + B_Mat[4,5]*u_pred_7_5 + B_Mat[4,6]*u_pred_7_6 + B_Mat[4,7]*u_pred_7_7;
x_pred_8_5 := A_Mat[5,0]*x_pred_7_0 + A_Mat[5,1]*x_pred_7_1 + A_Mat[5,2]*x_pred_7_2 + A_Mat[5,3]*x_pred_7_3 + A_Mat[5,4]*x_pred_7_4 + A_Mat[5,5]*x_pred_7_5 + A_Mat[5,6]*x_pred_7_6 + A_Mat[5,7]*x_pred_7_7 + B_Mat[5,0]*u_pred_7_0 + B_Mat[5,1]*u_pred_7_1 + B_Mat[5,2]*u_pred_7_2 + B_Mat[5,3]*u_pred_7_3 + B_Mat[5,4]*u_pred_7_4 + B_Mat[5,5]*u_pred_7_5 + B_Mat[5,6]*u_pred_7_6 + B_Mat[5,7]*u_pred_7_7;
x_pred_8_6 := A_Mat[6,0]*x_pred_7_0 + A_Mat[6,1]*x_pred_7_1 + A_Mat[6,2]*x_pred_7_2 + A_Mat[6,3]*x_pred_7_3 + A_Mat[6,4]*x_pred_7_4 + A_Mat[6,5]*x_pred_7_5 + A_Mat[6,6]*x_pred_7_6 + A_Mat[6,7]*x_pred_7_7 + B_Mat[6,0]*u_pred_7_0 + B_Mat[6,1]*u_pred_7_1 + B_Mat[6,2]*u_pred_7_2 + B_Mat[6,3]*u_pred_7_3 + B_Mat[6,4]*u_pred_7_4 + B_Mat[6,5]*u_pred_7_5 + B_Mat[6,6]*u_pred_7_6 + B_Mat[6,7]*u_pred_7_7;
x_pred_8_7 := A_Mat[7,0]*x_pred_7_0 + A_Mat[7,1]*x_pred_7_1 + A_Mat[7,2]*x_pred_7_2 + A_Mat[7,3]*x_pred_7_3 + A_Mat[7,4]*x_pred_7_4 + A_Mat[7,5]*x_pred_7_5 + A_Mat[7,6]*x_pred_7_6 + A_Mat[7,7]*x_pred_7_7 + B_Mat[7,0]*u_pred_7_0 + B_Mat[7,1]*u_pred_7_1 + B_Mat[7,2]*u_pred_7_2 + B_Mat[7,3]*u_pred_7_3 + B_Mat[7,4]*u_pred_7_4 + B_Mat[7,5]*u_pred_7_5 + B_Mat[7,6]*u_pred_7_6 + B_Mat[7,7]*u_pred_7_7;

rMPC_TotalCost_J := 0.0;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_0_0 - x_ref_0)*(x_pred_0_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_0_1 - x_ref_1)*(x_pred_0_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_0_2 - x_ref_2)*(x_pred_0_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_0_3 - x_ref_3)*(x_pred_0_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_0_4 - x_ref_4)*(x_pred_0_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_0_5 - x_ref_5)*(x_pred_0_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_0_6 - x_ref_6)*(x_pred_0_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_0_7 - x_ref_7)*(x_pred_0_7 - x_ref_7) + R_Mat[0,0]*u_pred_0_0*u_pred_0_0 + R_Mat[1,1]*u_pred_0_1*u_pred_0_1 + R_Mat[2,2]*u_pred_0_2*u_pred_0_2 + R_Mat[3,3]*u_pred_0_3*u_pred_0_3 + R_Mat[4,4]*u_pred_0_4*u_pred_0_4 + R_Mat[5,5]*u_pred_0_5*u_pred_0_5 + R_Mat[6,6]*u_pred_0_6*u_pred_0_6 + R_Mat[7,7]*u_pred_0_7*u_pred_0_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_1_0 - x_ref_0)*(x_pred_1_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_1_1 - x_ref_1)*(x_pred_1_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_1_2 - x_ref_2)*(x_pred_1_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_1_3 - x_ref_3)*(x_pred_1_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_1_4 - x_ref_4)*(x_pred_1_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_1_5 - x_ref_5)*(x_pred_1_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_1_6 - x_ref_6)*(x_pred_1_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_1_7 - x_ref_7)*(x_pred_1_7 - x_ref_7) + R_Mat[0,0]*u_pred_1_0*u_pred_1_0 + R_Mat[1,1]*u_pred_1_1*u_pred_1_1 + R_Mat[2,2]*u_pred_1_2*u_pred_1_2 + R_Mat[3,3]*u_pred_1_3*u_pred_1_3 + R_Mat[4,4]*u_pred_1_4*u_pred_1_4 + R_Mat[5,5]*u_pred_1_5*u_pred_1_5 + R_Mat[6,6]*u_pred_1_6*u_pred_1_6 + R_Mat[7,7]*u_pred_1_7*u_pred_1_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_2_0 - x_ref_0)*(x_pred_2_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_2_1 - x_ref_1)*(x_pred_2_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_2_2 - x_ref_2)*(x_pred_2_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_2_3 - x_ref_3)*(x_pred_2_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_2_4 - x_ref_4)*(x_pred_2_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_2_5 - x_ref_5)*(x_pred_2_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_2_6 - x_ref_6)*(x_pred_2_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_2_7 - x_ref_7)*(x_pred_2_7 - x_ref_7) + R_Mat[0,0]*u_pred_2_0*u_pred_2_0 + R_Mat[1,1]*u_pred_2_1*u_pred_2_1 + R_Mat[2,2]*u_pred_2_2*u_pred_2_2 + R_Mat[3,3]*u_pred_2_3*u_pred_2_3 + R_Mat[4,4]*u_pred_2_4*u_pred_2_4 + R_Mat[5,5]*u_pred_2_5*u_pred_2_5 + R_Mat[6,6]*u_pred_2_6*u_pred_2_6 + R_Mat[7,7]*u_pred_2_7*u_pred_2_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_3_0 - x_ref_0)*(x_pred_3_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_3_1 - x_ref_1)*(x_pred_3_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_3_2 - x_ref_2)*(x_pred_3_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_3_3 - x_ref_3)*(x_pred_3_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_3_4 - x_ref_4)*(x_pred_3_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_3_5 - x_ref_5)*(x_pred_3_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_3_6 - x_ref_6)*(x_pred_3_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_3_7 - x_ref_7)*(x_pred_3_7 - x_ref_7) + R_Mat[0,0]*u_pred_3_0*u_pred_3_0 + R_Mat[1,1]*u_pred_3_1*u_pred_3_1 + R_Mat[2,2]*u_pred_3_2*u_pred_3_2 + R_Mat[3,3]*u_pred_3_3*u_pred_3_3 + R_Mat[4,4]*u_pred_3_4*u_pred_3_4 + R_Mat[5,5]*u_pred_3_5*u_pred_3_5 + R_Mat[6,6]*u_pred_3_6*u_pred_3_6 + R_Mat[7,7]*u_pred_3_7*u_pred_3_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_4_0 - x_ref_0)*(x_pred_4_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_4_1 - x_ref_1)*(x_pred_4_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_4_2 - x_ref_2)*(x_pred_4_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_4_3 - x_ref_3)*(x_pred_4_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_4_4 - x_ref_4)*(x_pred_4_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_4_5 - x_ref_5)*(x_pred_4_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_4_6 - x_ref_6)*(x_pred_4_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_4_7 - x_ref_7)*(x_pred_4_7 - x_ref_7) + R_Mat[0,0]*u_pred_4_0*u_pred_4_0 + R_Mat[1,1]*u_pred_4_1*u_pred_4_1 + R_Mat[2,2]*u_pred_4_2*u_pred_4_2 + R_Mat[3,3]*u_pred_4_3*u_pred_4_3 + R_Mat[4,4]*u_pred_4_4*u_pred_4_4 + R_Mat[5,5]*u_pred_4_5*u_pred_4_5 + R_Mat[6,6]*u_pred_4_6*u_pred_4_6 + R_Mat[7,7]*u_pred_4_7*u_pred_4_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_5_0 - x_ref_0)*(x_pred_5_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_5_1 - x_ref_1)*(x_pred_5_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_5_2 - x_ref_2)*(x_pred_5_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_5_3 - x_ref_3)*(x_pred_5_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_5_4 - x_ref_4)*(x_pred_5_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_5_5 - x_ref_5)*(x_pred_5_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_5_6 - x_ref_6)*(x_pred_5_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_5_7 - x_ref_7)*(x_pred_5_7 - x_ref_7) + R_Mat[0,0]*u_pred_5_0*u_pred_5_0 + R_Mat[1,1]*u_pred_5_1*u_pred_5_1 + R_Mat[2,2]*u_pred_5_2*u_pred_5_2 + R_Mat[3,3]*u_pred_5_3*u_pred_5_3 + R_Mat[4,4]*u_pred_5_4*u_pred_5_4 + R_Mat[5,5]*u_pred_5_5*u_pred_5_5 + R_Mat[6,6]*u_pred_5_6*u_pred_5_6 + R_Mat[7,7]*u_pred_5_7*u_pred_5_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_6_0 - x_ref_0)*(x_pred_6_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_6_1 - x_ref_1)*(x_pred_6_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_6_2 - x_ref_2)*(x_pred_6_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_6_3 - x_ref_3)*(x_pred_6_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_6_4 - x_ref_4)*(x_pred_6_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_6_5 - x_ref_5)*(x_pred_6_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_6_6 - x_ref_6)*(x_pred_6_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_6_7 - x_ref_7)*(x_pred_6_7 - x_ref_7) + R_Mat[0,0]*u_pred_6_0*u_pred_6_0 + R_Mat[1,1]*u_pred_6_1*u_pred_6_1 + R_Mat[2,2]*u_pred_6_2*u_pred_6_2 + R_Mat[3,3]*u_pred_6_3*u_pred_6_3 + R_Mat[4,4]*u_pred_6_4*u_pred_6_4 + R_Mat[5,5]*u_pred_6_5*u_pred_6_5 + R_Mat[6,6]*u_pred_6_6*u_pred_6_6 + R_Mat[7,7]*u_pred_6_7*u_pred_6_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + Q_Mat[0,0]*(x_pred_7_0 - x_ref_0)*(x_pred_7_0 - x_ref_0) + Q_Mat[1,1]*(x_pred_7_1 - x_ref_1)*(x_pred_7_1 - x_ref_1) + Q_Mat[2,2]*(x_pred_7_2 - x_ref_2)*(x_pred_7_2 - x_ref_2) + Q_Mat[3,3]*(x_pred_7_3 - x_ref_3)*(x_pred_7_3 - x_ref_3) + Q_Mat[4,4]*(x_pred_7_4 - x_ref_4)*(x_pred_7_4 - x_ref_4) + Q_Mat[5,5]*(x_pred_7_5 - x_ref_5)*(x_pred_7_5 - x_ref_5) + Q_Mat[6,6]*(x_pred_7_6 - x_ref_6)*(x_pred_7_6 - x_ref_6) + Q_Mat[7,7]*(x_pred_7_7 - x_ref_7)*(x_pred_7_7 - x_ref_7) + R_Mat[0,0]*u_pred_7_0*u_pred_7_0 + R_Mat[1,1]*u_pred_7_1*u_pred_7_1 + R_Mat[2,2]*u_pred_7_2*u_pred_7_2 + R_Mat[3,3]*u_pred_7_3*u_pred_7_3 + R_Mat[4,4]*u_pred_7_4*u_pred_7_4 + R_Mat[5,5]*u_pred_7_5*u_pred_7_5 + R_Mat[6,6]*u_pred_7_6*u_pred_7_6 + R_Mat[7,7]*u_pred_7_7*u_pred_7_7;
rMPC_TotalCost_J := rMPC_TotalCost_J + P_Mat[0,0]*(x_pred_8_0 - x_ref_0)*(x_pred_8_0 - x_ref_0) + P_Mat[1,1]*(x_pred_8_1 - x_ref_1)*(x_pred_8_1 - x_ref_1) + P_Mat[2,2]*(x_pred_8_2 - x_ref_2)*(x_pred_8_2 - x_ref_2) + P_Mat[3,3]*(x_pred_8_3 - x_ref_3)*(x_pred_8_3 - x_ref_3) + P_Mat[4,4]*(x_pred_8_4 - x_ref_4)*(x_pred_8_4 - x_ref_4) + P_Mat[5,5]*(x_pred_8_5 - x_ref_5)*(x_pred_8_5 - x_ref_5) + P_Mat[6,6]*(x_pred_8_6 - x_ref_6)*(x_pred_8_6 - x_ref_6) + P_Mat[7,7]*(x_pred_8_7 - x_ref_7)*(x_pred_8_7 - x_ref_7);

(* --- 3.4: Receding-Horizon First-Step Extraction with Slew-Rate Clamping & Safety Gate --- *)
IF bSafety_STO_EnableCmd AND NOT bSafety_SafeStateActive AND ((iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 9) OR (iFsm_State = 12)) THEN
    IF (u_pred_0_0 - u_prev_0) > du_max_0 THEN
        u_k_0 := u_prev_0 + du_max_0;
    ELSIF (u_pred_0_0 - u_prev_0) < -du_max_0 THEN
        u_k_0 := u_prev_0 - du_max_0;
    ELSE
        u_k_0 := u_pred_0_0;
    END_IF;
    IF u_k_0 > u_max_0 THEN u_k_0 := u_max_0; ELSIF u_k_0 < u_min_0 THEN u_k_0 := u_min_0; END_IF;
    IF (u_pred_0_1 - u_prev_1) > du_max_1 THEN
        u_k_1 := u_prev_1 + du_max_1;
    ELSIF (u_pred_0_1 - u_prev_1) < -du_max_1 THEN
        u_k_1 := u_prev_1 - du_max_1;
    ELSE
        u_k_1 := u_pred_0_1;
    END_IF;
    IF u_k_1 > u_max_1 THEN u_k_1 := u_max_1; ELSIF u_k_1 < u_min_1 THEN u_k_1 := u_min_1; END_IF;
    IF (u_pred_0_2 - u_prev_2) > du_max_2 THEN
        u_k_2 := u_prev_2 + du_max_2;
    ELSIF (u_pred_0_2 - u_prev_2) < -du_max_2 THEN
        u_k_2 := u_prev_2 - du_max_2;
    ELSE
        u_k_2 := u_pred_0_2;
    END_IF;
    IF u_k_2 > u_max_2 THEN u_k_2 := u_max_2; ELSIF u_k_2 < u_min_2 THEN u_k_2 := u_min_2; END_IF;
    IF (u_pred_0_3 - u_prev_3) > du_max_3 THEN
        u_k_3 := u_prev_3 + du_max_3;
    ELSIF (u_pred_0_3 - u_prev_3) < -du_max_3 THEN
        u_k_3 := u_prev_3 - du_max_3;
    ELSE
        u_k_3 := u_pred_0_3;
    END_IF;
    IF u_k_3 > u_max_3 THEN u_k_3 := u_max_3; ELSIF u_k_3 < u_min_3 THEN u_k_3 := u_min_3; END_IF;
    IF (u_pred_0_4 - u_prev_4) > du_max_4 THEN
        u_k_4 := u_prev_4 + du_max_4;
    ELSIF (u_pred_0_4 - u_prev_4) < -du_max_4 THEN
        u_k_4 := u_prev_4 - du_max_4;
    ELSE
        u_k_4 := u_pred_0_4;
    END_IF;
    IF u_k_4 > u_max_4 THEN u_k_4 := u_max_4; ELSIF u_k_4 < u_min_4 THEN u_k_4 := u_min_4; END_IF;
    IF (u_pred_0_5 - u_prev_5) > du_max_5 THEN
        u_k_5 := u_prev_5 + du_max_5;
    ELSIF (u_pred_0_5 - u_prev_5) < -du_max_5 THEN
        u_k_5 := u_prev_5 - du_max_5;
    ELSE
        u_k_5 := u_pred_0_5;
    END_IF;
    IF u_k_5 > u_max_5 THEN u_k_5 := u_max_5; ELSIF u_k_5 < u_min_5 THEN u_k_5 := u_min_5; END_IF;
    IF (u_pred_0_6 - u_prev_6) > du_max_6 THEN
        u_k_6 := u_prev_6 + du_max_6;
    ELSIF (u_pred_0_6 - u_prev_6) < -du_max_6 THEN
        u_k_6 := u_prev_6 - du_max_6;
    ELSE
        u_k_6 := u_pred_0_6;
    END_IF;
    IF u_k_6 > u_max_6 THEN u_k_6 := u_max_6; ELSIF u_k_6 < u_min_6 THEN u_k_6 := u_min_6; END_IF;
    IF (u_pred_0_7 - u_prev_7) > du_max_7 THEN
        u_k_7 := u_prev_7 + du_max_7;
    ELSIF (u_pred_0_7 - u_prev_7) < -du_max_7 THEN
        u_k_7 := u_prev_7 - du_max_7;
    ELSE
        u_k_7 := u_pred_0_7;
    END_IF;
    IF u_k_7 > u_max_7 THEN u_k_7 := u_max_7; ELSIF u_k_7 < u_min_7 THEN u_k_7 := u_min_7; END_IF;
ELSE
    u_k_0 := 0.0;
    u_k_1 := 0.0;
    u_k_2 := 0.0;
    u_k_3 := 0.0;
    u_k_4 := 0.0;
    u_k_5 := 0.0;
    u_k_6 := 0.0;
    u_k_7 := 0.0;
END_IF;
u_prev_0 := u_k_0;
u_prev_1 := u_k_1;
u_prev_2 := u_k_2;
u_prev_3 := u_k_3;
u_prev_4 := u_k_4;
u_prev_5 := u_k_5;
u_prev_6 := u_k_6;
u_prev_7 := u_k_7;

(* Map optimal MPC control vector u_k[0..7] to physical SPI motion & optical actuators *)
rCmd_GantryX_Force_N    := u_k_0;
rCmd_GantryX_VelFF_mm_s := u_k_1;
rCmd_GantryY_Force_N    := u_k_2;
rCmd_GantryY_VelFF_mm_s := u_k_3;
rCmd_ZStage_Piezo_um    := rWarp_CenterComp_um + u_k_4;
rCmd_ZStage_VcmForce_N  := u_k_5;
rCmd_OptCooling_W       := u_k_6;
rCmd_DlpLedCurrent_A    := u_k_7;
(* Dynamic exposure compensation [ms] inversely scaled by voted DLP radiometric flux *)
IF rEst_DlpFlux_TMR_mW_cm2 > 50.0 THEN
    rCmd_DlpExposure_ms := (420.0 / rEst_DlpFlux_TMR_mW_cm2) * 3.2;
    IF rCmd_DlpExposure_ms > 8.0 THEN rCmd_DlpExposure_ms := 8.0; ELSIF rCmd_DlpExposure_ms < 1.2 THEN rCmd_DlpExposure_ms := 1.2; END_IF;
ELSE
    rCmd_DlpExposure_ms := 3.2;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC OMAC PACKML FINITE STATE MACHINE & DUAL-LANE SPI INSPECTION ARBITRATION               *)
(* ==================================================================================================================== *)
(* Global High-Priority Safety Override: Any Cat 4 PL e trip forces immediate ABORTING (14) *)
IF (bSafety_InterlockTrip OR NOT bSif_AllHealthy) AND (iFsm_State <> 14) AND (iFsm_State <> 15) AND (iFsm_State <> 16) THEN
    iFsm_PrevState := iFsm_State;
    iFsm_State := 14; (* ABORTING *)
END_IF;

(* Dwell & Watchdog Timers *)
tonFsm_Dwell(IN := (iFsm_State = iFsm_PrevState), PT := T#150MS);
tonFsm_ClampDwell(IN := (iFsm_State = 4) AND (iFsm_SubStep = 2), PT := T#120MS);
tonFsm_DlpStrobe(IN := (iFsm_State = 4) AND (iFsm_SubStep = 4), PT := T#45MS);
tonFsm_Timeout(IN := (iFsm_State = 1) OR (iFsm_State = 3) OR (iFsm_State = 5) OR (iFsm_State = 7) OR (iFsm_State = 10) OR (iFsm_State = 13), PT := T#8000MS);
iFsm_PrevState := iFsm_State;

(* Default safe outputs updated inside active states *)
bInspectionActive := FALSE;
bCmd_DlpTriggerSeq := FALSE;

CASE iFsm_State OF
    0: (* STOPPED: Machine stopped safely with drives disabled and conveyor clamps released *)
        bSystemReady := FALSE;
        iActiveLane := 0;
        bL1_UpstreamReq := FALSE; bL2_UpstreamReq := FALSE;
        bL1_BoardAvailableOut := FALSE; bL2_BoardAvailableOut := FALSE;
        bL1_ClampEngagedCmd := FALSE; bL2_ClampEngagedCmd := FALSE;
        bL1_VacValveCmd := FALSE; bL2_VacValveCmd := FALSE;
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bResetCmd AND bSif_AllHealthy AND bEnable THEN
            iFsm_State := 1;
        END_IF;

    1: (* RESETTING: Homing XY linear gantry, piezo Z-stage, clearing FIFO buffers, checking rail width *)
        bSystemReady := FALSE;
        bL1_ClampEngagedCmd := FALSE; bL2_ClampEngagedCmd := FALSE;
        bL1_VacValveCmd := FALSE; bL2_VacValveCmd := FALSE;
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        iFovCurrentIdx := 0;
        bL1_InspectionDone := FALSE; bL2_InspectionDone := FALSE;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q AND (ABS(rGantryX_VelAct_mm_s) < 2.0) AND (ABS(rGantryY_VelAct_mm_s) < 2.0) AND (rEst_ChamberTemp_TMR_degC >= 16.0) AND (rEst_ChamberTemp_TMR_degC <= 32.0) THEN
            iFsm_State := 2;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    2: (* IDLE: All axes homed, CoaXPress CXP-12 link synchronized, awaiting dual-lane start command *)
        bSystemReady := TRUE;
        bL1_UpstreamReq := NOT bL1_BoardStopSensor;
        bL2_UpstreamReq := NOT bL2_BoardStopSensor;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF bStartAuto AND bSif_AllHealthy AND (rCxp_Throughput_Gbps >= 35.0) THEN
            iFsm_State := 3;
        END_IF;

    3: (* STARTING: Pre-charging 4-way DLP blue/cyan LEDs, locking safety guard solenoids, verifying vacuum pump *)
        bSystemReady := TRUE;
        iFsm_SubStep := 0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q AND (rEst_DlpFlux_TMR_mW_cm2 >= 250.0) THEN
            iFsm_State := 4;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    4: (* EXECUTE: Active Dual-Lane Moire 3D SPI Inspection & Closed-Loop Printer Control *)
        bSystemReady := TRUE;
        bInspectionActive := TRUE;
        (* Independent Dual-Lane Conveyor Pre-Loading & Exit Transfer *)
        IF NOT bL1_BoardStopSensor AND (bL1_UpstreamReady OR bL1_BoardInSensor) AND (iActiveLane <> 1) THEN
            bL1_UpstreamReq := TRUE;
            rL1_ConvSpeedCmd_mm_s := 320.0;
        ELSIF bL1_BoardStopSensor AND NOT bL1_InspectionDone THEN
            bL1_UpstreamReq := FALSE;
            rL1_ConvSpeedCmd_mm_s := 0.0;
        ELSIF bL1_InspectionDone THEN
            bL1_BoardAvailableOut := TRUE;
            IF bL1_DownstreamReady THEN
                rL1_ConvSpeedCmd_mm_s := 350.0;
                IF bL1_BoardOutSensor AND NOT bL1_BoardStopSensor THEN
                    bL1_InspectionDone := FALSE;
                    bL1_BoardAvailableOut := FALSE;
                END_IF;
            ELSE
                rL1_ConvSpeedCmd_mm_s := 0.0;
            END_IF;
        END_IF;

        IF NOT bL2_BoardStopSensor AND (bL2_UpstreamReady OR bL2_BoardInSensor) AND (iActiveLane <> 2) THEN
            bL2_UpstreamReq := TRUE;
            rL2_ConvSpeedCmd_mm_s := 320.0;
        ELSIF bL2_BoardStopSensor AND NOT bL2_InspectionDone THEN
            bL2_UpstreamReq := FALSE;
            rL2_ConvSpeedCmd_mm_s := 0.0;
        ELSIF bL2_InspectionDone THEN
            bL2_BoardAvailableOut := TRUE;
            IF bL2_DownstreamReady THEN
                rL2_ConvSpeedCmd_mm_s := 350.0;
                IF bL2_BoardOutSensor AND NOT bL2_BoardStopSensor THEN
                    bL2_InspectionDone := FALSE;
                    bL2_BoardAvailableOut := FALSE;
                END_IF;
            ELSE
                rL2_ConvSpeedCmd_mm_s := 0.0;
            END_IF;
        END_IF;

        (* Dual-Lane Gantry Optical Head Arbitration Sub-Sequencer *)
        IF iFsm_SubStep = 0 THEN (* Arbitrate next ready lane: 0=Ping-Pong, 1=Lane1 Priority, 2=Lane2 Priority *)
            iActiveLane := 0;
            IF iLaneArbitrationMode = 1 THEN
                IF bL1_BoardStopSensor AND NOT bL1_InspectionDone THEN
                    iActiveLane := 1; iFsm_SubStep := 1;
                ELSIF bL2_BoardStopSensor AND NOT bL2_InspectionDone THEN
                    iActiveLane := 2; iFsm_SubStep := 1;
                END_IF;
            ELSIF iLaneArbitrationMode = 2 THEN
                IF bL2_BoardStopSensor AND NOT bL2_InspectionDone THEN
                    iActiveLane := 2; iFsm_SubStep := 1;
                ELSIF bL1_BoardStopSensor AND NOT bL1_InspectionDone THEN
                    iActiveLane := 1; iFsm_SubStep := 1;
                END_IF;
            ELSE
                IF (iLastServedLane = 2) AND bL1_BoardStopSensor AND NOT bL1_InspectionDone THEN
                    iActiveLane := 1; iFsm_SubStep := 1;
                ELSIF (iLastServedLane = 1) AND bL2_BoardStopSensor AND NOT bL2_InspectionDone THEN
                    iActiveLane := 2; iFsm_SubStep := 1;
                ELSIF bL1_BoardStopSensor AND NOT bL1_InspectionDone THEN
                    iActiveLane := 1; iFsm_SubStep := 1;
                ELSIF bL2_BoardStopSensor AND NOT bL2_InspectionDone THEN
                    iActiveLane := 2; iFsm_SubStep := 1;
                END_IF;
            END_IF;
        ELSIF iFsm_SubStep = 1 THEN (* Engage pneumatic side clamps & vacuum hold-down pins on active lane *)
            IF iActiveLane = 1 THEN
                bL1_ClampEngagedCmd := TRUE; bL1_VacValveCmd := TRUE;
                IF bL1_ClampLockedFb AND (rL1_ClampPress_bar >= 4.0) THEN iFsm_SubStep := 2; END_IF;
            ELSIF iActiveLane = 2 THEN
                bL2_ClampEngagedCmd := TRUE; bL2_VacValveCmd := TRUE;
                IF bL2_ClampLockedFb AND (rL2_ClampPress_bar >= 4.0) THEN iFsm_SubStep := 2; END_IF;
            ELSE
                iFsm_SubStep := 0;
            END_IF;
        ELSIF iFsm_SubStep = 2 THEN (* Vacuum & PCB warp stabilization dwell (120 [ms]) *)
            IF tonFsm_ClampDwell.Q AND (rEst_Vac_TMR_bar <= -0.35) THEN
                iFovCurrentIdx := 0;
                iFsm_SubStep := 3;
            END_IF;
        ELSIF iFsm_SubStep = 3 THEN (* Step XY linear gantry to FOV tile & settle within 5.0 [um] *)
            IF (ABS(rGantryX_PosAct_mm - rGantryX_PosTarget_mm) * 1000.0 <= 5.0) AND (ABS(rGantryY_PosAct_mm - rGantryY_PosTarget_mm) * 1000.0 <= 5.0) AND (ABS(rGantryX_VelAct_mm_s) <= 1.5) AND (ABS(rGantryY_VelAct_mm_s) <= 1.5) THEN
                iFsm_SubStep := 4;
            END_IF;
        ELSIF iFsm_SubStep = 4 THEN (* Trigger 4-way 12-frame DLP multi-frequency Moire projection & 25MP CXP-12 capture *)
            bCmd_DlpTriggerSeq := TRUE;
            IF bCamera_FrameReady OR tonFsm_DlpStrobe.Q THEN
                iFovCurrentIdx := iFovCurrentIdx + 1;
                IF iFovCurrentIdx >= iFovTotalCount THEN
                    iFsm_SubStep := 5;
                ELSE
                    iFsm_SubStep := 3;
                END_IF;
            END_IF;
        ELSIF iFsm_SubStep = 5 THEN (* Release clamps/vacuum, latch Pass/Fail judgment, update printer & SPC *)
            IF iActiveLane = 1 THEN
                bL1_ClampEngagedCmd := FALSE; bL1_VacValveCmd := FALSE;
                bL1_BoardPass := (iDefect_BridgingCnt = 0) AND (iDefect_MissingCnt = 0) AND (iDefect_InsufficientCnt = 0) AND (iDefect_ExcessCnt = 0) AND (iDefect_ShiftCnt = 0);
                bL1_InspectionDone := TRUE;
                iLastServedLane := 1;
            ELSIF iActiveLane = 2 THEN
                bL2_ClampEngagedCmd := FALSE; bL2_VacValveCmd := FALSE;
                bL2_BoardPass := (iDefect_BridgingCnt = 0) AND (iDefect_MissingCnt = 0) AND (iDefect_InsufficientCnt = 0) AND (iDefect_ExcessCnt = 0) AND (iDefect_ShiftCnt = 0);
                bL2_InspectionDone := TRUE;
                iLastServedLane := 2;
            END_IF;
            iPrinter_BoardsSinceWipe := iPrinter_BoardsSinceWipe + 1;
            IF (iDefect_BridgingCnt + iDefect_MissingCnt + iDefect_InsufficientCnt + iDefect_ExcessCnt) > 0 THEN
                iPrinter_ConsecFailBoards := iPrinter_ConsecFailBoards + 1;
            ELSE
                iPrinter_ConsecFailBoards := 0;
            END_IF;
            IF bCmd_PrinterTriggerWipe THEN iPrinter_BoardsSinceWipe := 0; END_IF;
            iFsm_SubStep := 0;
        ELSE
            iFsm_SubStep := 0;
        END_IF;

        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF bHoldCmd THEN
            iFsm_State := 7;
        ELSIF bSuspendCmd OR (NOT bL1_BoardStopSensor AND NOT bL2_BoardStopSensor AND NOT bL1_UpstreamReady AND NOT bL2_UpstreamReady) THEN
            iFsm_State := 10;
        ELSIF bCalibMoireMode AND (iFsm_SubStep = 0) THEN
            iFsm_State := 5;
        END_IF;

    5: (* COMPLETING: Finalizing batch SPC summary, releasing active board clamps *)
        bL1_ClampEngagedCmd := FALSE; bL2_ClampEngagedCmd := FALSE;
        bL1_VacValveCmd := FALSE; bL2_VacValveCmd := FALSE;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF tonFsm_Dwell.Q THEN
            iFsm_State := 6;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    6: (* COMPLETE: Batch/calibration cycle completed cleanly, awaiting operator Reset *)
        bSystemReady := TRUE;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF bResetCmd THEN
            iFsm_State := 1;
        END_IF;

    7: (* HOLDING: Decelerating XY gantry and pausing DLP strobe triggers safely *)
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q AND (ABS(rGantryX_VelAct_mm_s) < 1.0) AND (ABS(rGantryY_VelAct_mm_s) < 1.0) THEN
            iFsm_State := 8;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    8: (* HELD: Inspection paused safely with PCB clamped and Z-stage parked *)
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF bUnholdCmd AND bSif_AllHealthy THEN
            iFsm_State := 9;
        END_IF;

    9: (* UNHOLDING: Re-verifying PCB warp plane & DLP optical flux before resuming *)
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q AND (rEst_DlpFlux_TMR_mW_cm2 >= 250.0) THEN
            iFsm_State := 4;
        END_IF;

    10: (* SUSPENDING: Transitioning to low-power optical standby on upstream/downstream starvation *)
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q THEN
            iFsm_State := 11;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    11: (* SUSPENDED: Low-power DLP standby awaiting PCB arrival on Lane 1 or Lane 2 *)
        bL1_UpstreamReq := NOT bL1_BoardStopSensor;
        bL2_UpstreamReq := NOT bL2_BoardStopSensor;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF bUnsuspendCmd OR bL1_UpstreamReady OR bL2_UpstreamReady OR bL1_BoardStopSensor OR bL2_BoardStopSensor THEN
            iFsm_State := 12;
        END_IF;

    12: (* UNSUSPENDING: Re-synchronizing CoaXPress frame grabber & DLP illumination *)
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF bStopCmd THEN
            iFsm_State := 13;
        ELSIF tonFsm_Dwell.Q AND (rEst_DlpFlux_TMR_mW_cm2 >= 250.0) THEN
            iFsm_State := 4;
        END_IF;

    13: (* STOPPING: Controlled gantry park, conveyor deceleration, and clamp release *)
        bSystemReady := FALSE;
        bL1_ClampEngagedCmd := FALSE; bL2_ClampEngagedCmd := FALSE;
        bL1_VacValveCmd := FALSE; bL2_VacValveCmd := FALSE;
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF tonFsm_Dwell.Q AND (ABS(rGantryX_VelAct_mm_s) < 1.0) AND (ABS(rGantryY_VelAct_mm_s) < 1.0) THEN
            iFsm_State := 0;
        ELSIF tonFsm_Timeout.Q THEN
            iFsm_State := 14;
        END_IF;

    14: (* ABORTING: Immediate STO torque cutoff, laser/DLP inhibit, and pneumatic bleed *)
        bSystemReady := FALSE;
        bL1_UpstreamReq := FALSE; bL2_UpstreamReq := FALSE;
        bL1_BoardAvailableOut := FALSE; bL2_BoardAvailableOut := FALSE;
        bL1_ClampEngagedCmd := FALSE; bL2_ClampEngagedCmd := FALSE;
        bL1_VacValveCmd := FALSE; bL2_VacValveCmd := FALSE;
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF NOT bSafety_STO_EnableCmd THEN
            iFsm_State := 15;
        END_IF;

    15: (* ABORTED: Safe state latched; requires verified Cat 4 PL e clear command *)
        bSystemReady := FALSE;
        rL1_ConvSpeedCmd_mm_s := 0.0; rL2_ConvSpeedCmd_mm_s := 0.0;
        IF bClearCmd AND bSif_AllHealthy AND NOT bSafety_InterlockTrip THEN
            iFsm_State := 16;
        END_IF;

    16: (* CLEARING: Verifying dual-channel reset edge & clearing latched hardware faults *)
        IF bAbortCmd OR bSafety_InterlockTrip THEN
            iFsm_State := 14;
        ELSIF tonFsm_Dwell.Q AND bSif_AllHealthy THEN
            iFsm_State := 0;
        END_IF;
    ELSE
        iFsm_State := 14;
END_CASE;
ePackMLState := iFsm_State;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS & OPTICAL ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & PRIORITY ESCALATION  *)
(* ==================================================================================================================== *)
(* Map real-time process & optical measurements into ISA-18.2 Alarm Process Value (PV) registers *)
rAlm01_GantryXErr_PV    := x_k_0;
rAlm02_GantryYErr_PV    := x_k_2;
rAlm03_ZStageErr_PV     := x_k_4 - rWarp_CenterComp_um;
rAlm04_PcbWarpMax_PV    := rEst_PcbWarpMax_um;
rAlm05_DlpFlux_PV       := rEst_DlpFlux_TMR_mW_cm2;
rAlm06_DlpLedTempN_PV   := rDlpN_LedTemp_degC;
rAlm07_DlpLedTempE_PV   := rDlpE_LedTemp_degC;
rAlm08_DlpLedTempS_PV   := rDlpS_LedTemp_degC;
rAlm09_DlpLedTempW_PV   := rDlpW_LedTemp_degC;
rAlm10_CamTemp_PV       := rCamera_TempAct_degC;
rAlm11_CamFps_PV        := rCamera_FpsAct_fps;
rAlm12_FringeContrast_PV:= rMoire_FringeContrast_pct;
rAlm13_VacPress_PV      := rEst_Vac_TMR_bar;
rAlm14_L1ClampPress_PV  := rL1_ClampPress_bar;
rAlm15_L2ClampPress_PV  := rL2_ClampPress_bar;
rAlm16_ChamberTemp_PV   := rEst_ChamberTemp_TMR_degC;
rAlm17_OptThermDrift_PV := x_k_6;
rAlm18_PasteVolMean_PV  := rEst_PasteMeanVol_pct;
rAlm19_PasteHgtMean_PV  := rEst_PasteMeanHgt_um;
rAlm20_PasteOffX_PV     := rEst_PasteMeanOffX_um;
rAlm21_PasteOffY_PV     := rEst_PasteMeanOffY_um;
rAlm22_SpcCpkVol_PV     := rSPC_Cpk_Volume;
rAlm23_PrinterCorrX_PV  := rCmd_PrinterCorrX_um;
rAlm24_CxpBandwidth_PV  := rCxp_Throughput_Gbps;

iHighestAlarmPriority := 0;

(* --- ISA-18.2 Alarm Channel: Gantry X Tracking Error [um] | Base Priority=2, HH=15.0, H=8.0, L=-8.0, LL=-15.0, DB=1.0 --- *)
IF rAlm01_GantryXErr_PV >= 15.000 THEN
    bAlm01_GantryXErr_HH := TRUE; bAlm01_GantryXErr_H := TRUE;
ELSIF rAlm01_GantryXErr_PV >= 8.000 THEN
    IF bAlm01_GantryXErr_HH AND (rAlm01_GantryXErr_PV <= (15.000 - 1.000)) THEN bAlm01_GantryXErr_HH := FALSE; END_IF;
    bAlm01_GantryXErr_H := TRUE;
ELSE
    IF bAlm01_GantryXErr_HH AND (rAlm01_GantryXErr_PV <= (15.000 - 1.000)) THEN bAlm01_GantryXErr_HH := FALSE; END_IF;
    IF bAlm01_GantryXErr_H AND (rAlm01_GantryXErr_PV <= (8.000 - 1.000)) THEN bAlm01_GantryXErr_H := FALSE; END_IF;
END_IF;

IF rAlm01_GantryXErr_PV <= -15.000 THEN
    bAlm01_GantryXErr_LL := TRUE; bAlm01_GantryXErr_L := TRUE;
ELSIF rAlm01_GantryXErr_PV <= -8.000 THEN
    IF bAlm01_GantryXErr_LL AND (rAlm01_GantryXErr_PV >= (-15.000 + 1.000)) THEN bAlm01_GantryXErr_LL := FALSE; END_IF;
    bAlm01_GantryXErr_L := TRUE;
ELSE
    IF bAlm01_GantryXErr_LL AND (rAlm01_GantryXErr_PV >= (-15.000 + 1.000)) THEN bAlm01_GantryXErr_LL := FALSE; END_IF;
    IF bAlm01_GantryXErr_L AND (rAlm01_GantryXErr_PV >= (-8.000 + 1.000)) THEN bAlm01_GantryXErr_L := FALSE; END_IF;
END_IF;

tonAlm01_GantryXErr_Deb(IN := (bAlm01_GantryXErr_HH OR bAlm01_GantryXErr_H OR bAlm01_GantryXErr_L OR bAlm01_GantryXErr_LL), PT := T#40MS);
IF tonAlm01_GantryXErr_Deb.Q THEN
    IF NOT bAlm01_GantryXErr_Active THEN bAlm01_GantryXErr_Acked := FALSE; END_IF;
    bAlm01_GantryXErr_Active := TRUE;
ELSIF NOT bAlm01_GantryXErr_HH AND NOT bAlm01_GantryXErr_H AND NOT bAlm01_GantryXErr_L AND NOT bAlm01_GantryXErr_LL AND bAlm01_GantryXErr_Acked THEN
    bAlm01_GantryXErr_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm01_GantryXErr_Active THEN bAlm01_GantryXErr_Acked := TRUE; END_IF;
tonAlm01_GantryXErr_Esc(IN := bAlm01_GantryXErr_Active AND NOT bAlm01_GantryXErr_Acked, PT := T#30000MS);
IF bAlm01_GantryXErr_Active THEN
    IF bAlm01_GantryXErr_HH OR bAlm01_GantryXErr_LL OR tonAlm01_GantryXErr_Esc.Q THEN
        iAlm01_GantryXErr_EffPrio := 1;
    ELSE
        iAlm01_GantryXErr_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm01_GantryXErr_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm01_GantryXErr_EffPrio;
    END_IF;
ELSE
    iAlm01_GantryXErr_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Gantry Y Tracking Error [um] | Base Priority=2, HH=15.0, H=8.0, L=-8.0, LL=-15.0, DB=1.0 --- *)
IF rAlm02_GantryYErr_PV >= 15.000 THEN
    bAlm02_GantryYErr_HH := TRUE; bAlm02_GantryYErr_H := TRUE;
ELSIF rAlm02_GantryYErr_PV >= 8.000 THEN
    IF bAlm02_GantryYErr_HH AND (rAlm02_GantryYErr_PV <= (15.000 - 1.000)) THEN bAlm02_GantryYErr_HH := FALSE; END_IF;
    bAlm02_GantryYErr_H := TRUE;
ELSE
    IF bAlm02_GantryYErr_HH AND (rAlm02_GantryYErr_PV <= (15.000 - 1.000)) THEN bAlm02_GantryYErr_HH := FALSE; END_IF;
    IF bAlm02_GantryYErr_H AND (rAlm02_GantryYErr_PV <= (8.000 - 1.000)) THEN bAlm02_GantryYErr_H := FALSE; END_IF;
END_IF;

IF rAlm02_GantryYErr_PV <= -15.000 THEN
    bAlm02_GantryYErr_LL := TRUE; bAlm02_GantryYErr_L := TRUE;
ELSIF rAlm02_GantryYErr_PV <= -8.000 THEN
    IF bAlm02_GantryYErr_LL AND (rAlm02_GantryYErr_PV >= (-15.000 + 1.000)) THEN bAlm02_GantryYErr_LL := FALSE; END_IF;
    bAlm02_GantryYErr_L := TRUE;
ELSE
    IF bAlm02_GantryYErr_LL AND (rAlm02_GantryYErr_PV >= (-15.000 + 1.000)) THEN bAlm02_GantryYErr_LL := FALSE; END_IF;
    IF bAlm02_GantryYErr_L AND (rAlm02_GantryYErr_PV >= (-8.000 + 1.000)) THEN bAlm02_GantryYErr_L := FALSE; END_IF;
END_IF;

tonAlm02_GantryYErr_Deb(IN := (bAlm02_GantryYErr_HH OR bAlm02_GantryYErr_H OR bAlm02_GantryYErr_L OR bAlm02_GantryYErr_LL), PT := T#40MS);
IF tonAlm02_GantryYErr_Deb.Q THEN
    IF NOT bAlm02_GantryYErr_Active THEN bAlm02_GantryYErr_Acked := FALSE; END_IF;
    bAlm02_GantryYErr_Active := TRUE;
ELSIF NOT bAlm02_GantryYErr_HH AND NOT bAlm02_GantryYErr_H AND NOT bAlm02_GantryYErr_L AND NOT bAlm02_GantryYErr_LL AND bAlm02_GantryYErr_Acked THEN
    bAlm02_GantryYErr_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm02_GantryYErr_Active THEN bAlm02_GantryYErr_Acked := TRUE; END_IF;
tonAlm02_GantryYErr_Esc(IN := bAlm02_GantryYErr_Active AND NOT bAlm02_GantryYErr_Acked, PT := T#30000MS);
IF bAlm02_GantryYErr_Active THEN
    IF bAlm02_GantryYErr_HH OR bAlm02_GantryYErr_LL OR tonAlm02_GantryYErr_Esc.Q THEN
        iAlm02_GantryYErr_EffPrio := 1;
    ELSE
        iAlm02_GantryYErr_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm02_GantryYErr_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm02_GantryYErr_EffPrio;
    END_IF;
ELSE
    iAlm02_GantryYErr_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Piezo Z-Stage Tracking Error [um] | Base Priority=2, HH=12.0, H=5.0, L=-5.0, LL=-12.0, DB=0.5 --- *)
IF rAlm03_ZStageErr_PV >= 12.000 THEN
    bAlm03_ZStageErr_HH := TRUE; bAlm03_ZStageErr_H := TRUE;
ELSIF rAlm03_ZStageErr_PV >= 5.000 THEN
    IF bAlm03_ZStageErr_HH AND (rAlm03_ZStageErr_PV <= (12.000 - 0.500)) THEN bAlm03_ZStageErr_HH := FALSE; END_IF;
    bAlm03_ZStageErr_H := TRUE;
ELSE
    IF bAlm03_ZStageErr_HH AND (rAlm03_ZStageErr_PV <= (12.000 - 0.500)) THEN bAlm03_ZStageErr_HH := FALSE; END_IF;
    IF bAlm03_ZStageErr_H AND (rAlm03_ZStageErr_PV <= (5.000 - 0.500)) THEN bAlm03_ZStageErr_H := FALSE; END_IF;
END_IF;

IF rAlm03_ZStageErr_PV <= -12.000 THEN
    bAlm03_ZStageErr_LL := TRUE; bAlm03_ZStageErr_L := TRUE;
ELSIF rAlm03_ZStageErr_PV <= -5.000 THEN
    IF bAlm03_ZStageErr_LL AND (rAlm03_ZStageErr_PV >= (-12.000 + 0.500)) THEN bAlm03_ZStageErr_LL := FALSE; END_IF;
    bAlm03_ZStageErr_L := TRUE;
ELSE
    IF bAlm03_ZStageErr_LL AND (rAlm03_ZStageErr_PV >= (-12.000 + 0.500)) THEN bAlm03_ZStageErr_LL := FALSE; END_IF;
    IF bAlm03_ZStageErr_L AND (rAlm03_ZStageErr_PV >= (-5.000 + 0.500)) THEN bAlm03_ZStageErr_L := FALSE; END_IF;
END_IF;

tonAlm03_ZStageErr_Deb(IN := (bAlm03_ZStageErr_HH OR bAlm03_ZStageErr_H OR bAlm03_ZStageErr_L OR bAlm03_ZStageErr_LL), PT := T#30MS);
IF tonAlm03_ZStageErr_Deb.Q THEN
    IF NOT bAlm03_ZStageErr_Active THEN bAlm03_ZStageErr_Acked := FALSE; END_IF;
    bAlm03_ZStageErr_Active := TRUE;
ELSIF NOT bAlm03_ZStageErr_HH AND NOT bAlm03_ZStageErr_H AND NOT bAlm03_ZStageErr_L AND NOT bAlm03_ZStageErr_LL AND bAlm03_ZStageErr_Acked THEN
    bAlm03_ZStageErr_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm03_ZStageErr_Active THEN bAlm03_ZStageErr_Acked := TRUE; END_IF;
tonAlm03_ZStageErr_Esc(IN := bAlm03_ZStageErr_Active AND NOT bAlm03_ZStageErr_Acked, PT := T#30000MS);
IF bAlm03_ZStageErr_Active THEN
    IF bAlm03_ZStageErr_HH OR bAlm03_ZStageErr_LL OR tonAlm03_ZStageErr_Esc.Q THEN
        iAlm03_ZStageErr_EffPrio := 1;
    ELSE
        iAlm03_ZStageErr_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm03_ZStageErr_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm03_ZStageErr_EffPrio;
    END_IF;
ELSE
    iAlm03_ZStageErr_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: PCB Maximum Bow and Twist Warp [um] | Base Priority=2, HH=850.0, H=550.0, L=-550.0, LL=-850.0, DB=25.0 --- *)
IF rAlm04_PcbWarpMax_PV >= 850.000 THEN
    bAlm04_PcbWarpMax_HH := TRUE; bAlm04_PcbWarpMax_H := TRUE;
ELSIF rAlm04_PcbWarpMax_PV >= 550.000 THEN
    IF bAlm04_PcbWarpMax_HH AND (rAlm04_PcbWarpMax_PV <= (850.000 - 25.000)) THEN bAlm04_PcbWarpMax_HH := FALSE; END_IF;
    bAlm04_PcbWarpMax_H := TRUE;
ELSE
    IF bAlm04_PcbWarpMax_HH AND (rAlm04_PcbWarpMax_PV <= (850.000 - 25.000)) THEN bAlm04_PcbWarpMax_HH := FALSE; END_IF;
    IF bAlm04_PcbWarpMax_H AND (rAlm04_PcbWarpMax_PV <= (550.000 - 25.000)) THEN bAlm04_PcbWarpMax_H := FALSE; END_IF;
END_IF;

IF rAlm04_PcbWarpMax_PV <= -850.000 THEN
    bAlm04_PcbWarpMax_LL := TRUE; bAlm04_PcbWarpMax_L := TRUE;
ELSIF rAlm04_PcbWarpMax_PV <= -550.000 THEN
    IF bAlm04_PcbWarpMax_LL AND (rAlm04_PcbWarpMax_PV >= (-850.000 + 25.000)) THEN bAlm04_PcbWarpMax_LL := FALSE; END_IF;
    bAlm04_PcbWarpMax_L := TRUE;
ELSE
    IF bAlm04_PcbWarpMax_LL AND (rAlm04_PcbWarpMax_PV >= (-850.000 + 25.000)) THEN bAlm04_PcbWarpMax_LL := FALSE; END_IF;
    IF bAlm04_PcbWarpMax_L AND (rAlm04_PcbWarpMax_PV >= (-550.000 + 25.000)) THEN bAlm04_PcbWarpMax_L := FALSE; END_IF;
END_IF;

tonAlm04_PcbWarpMax_Deb(IN := (bAlm04_PcbWarpMax_HH OR bAlm04_PcbWarpMax_H OR bAlm04_PcbWarpMax_L OR bAlm04_PcbWarpMax_LL), PT := T#100MS);
IF tonAlm04_PcbWarpMax_Deb.Q THEN
    IF NOT bAlm04_PcbWarpMax_Active THEN bAlm04_PcbWarpMax_Acked := FALSE; END_IF;
    bAlm04_PcbWarpMax_Active := TRUE;
ELSIF NOT bAlm04_PcbWarpMax_HH AND NOT bAlm04_PcbWarpMax_H AND NOT bAlm04_PcbWarpMax_L AND NOT bAlm04_PcbWarpMax_LL AND bAlm04_PcbWarpMax_Acked THEN
    bAlm04_PcbWarpMax_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm04_PcbWarpMax_Active THEN bAlm04_PcbWarpMax_Acked := TRUE; END_IF;
tonAlm04_PcbWarpMax_Esc(IN := bAlm04_PcbWarpMax_Active AND NOT bAlm04_PcbWarpMax_Acked, PT := T#30000MS);
IF bAlm04_PcbWarpMax_Active THEN
    IF bAlm04_PcbWarpMax_HH OR bAlm04_PcbWarpMax_LL OR tonAlm04_PcbWarpMax_Esc.Q THEN
        iAlm04_PcbWarpMax_EffPrio := 1;
    ELSE
        iAlm04_PcbWarpMax_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm04_PcbWarpMax_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm04_PcbWarpMax_EffPrio;
    END_IF;
ELSE
    iAlm04_PcbWarpMax_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: DLP Optical Projection Flux [mW/cm2] | Base Priority=2, HH=680.0, H=580.0, L=280.0, LL=180.0, DB=10.0 --- *)
IF rAlm05_DlpFlux_PV >= 680.000 THEN
    bAlm05_DlpFlux_HH := TRUE; bAlm05_DlpFlux_H := TRUE;
ELSIF rAlm05_DlpFlux_PV >= 580.000 THEN
    IF bAlm05_DlpFlux_HH AND (rAlm05_DlpFlux_PV <= (680.000 - 10.000)) THEN bAlm05_DlpFlux_HH := FALSE; END_IF;
    bAlm05_DlpFlux_H := TRUE;
ELSE
    IF bAlm05_DlpFlux_HH AND (rAlm05_DlpFlux_PV <= (680.000 - 10.000)) THEN bAlm05_DlpFlux_HH := FALSE; END_IF;
    IF bAlm05_DlpFlux_H AND (rAlm05_DlpFlux_PV <= (580.000 - 10.000)) THEN bAlm05_DlpFlux_H := FALSE; END_IF;
END_IF;

IF rAlm05_DlpFlux_PV <= 180.000 THEN
    bAlm05_DlpFlux_LL := TRUE; bAlm05_DlpFlux_L := TRUE;
ELSIF rAlm05_DlpFlux_PV <= 280.000 THEN
    IF bAlm05_DlpFlux_LL AND (rAlm05_DlpFlux_PV >= (180.000 + 10.000)) THEN bAlm05_DlpFlux_LL := FALSE; END_IF;
    bAlm05_DlpFlux_L := TRUE;
ELSE
    IF bAlm05_DlpFlux_LL AND (rAlm05_DlpFlux_PV >= (180.000 + 10.000)) THEN bAlm05_DlpFlux_LL := FALSE; END_IF;
    IF bAlm05_DlpFlux_L AND (rAlm05_DlpFlux_PV >= (280.000 + 10.000)) THEN bAlm05_DlpFlux_L := FALSE; END_IF;
END_IF;

tonAlm05_DlpFlux_Deb(IN := (bAlm05_DlpFlux_HH OR bAlm05_DlpFlux_H OR bAlm05_DlpFlux_L OR bAlm05_DlpFlux_LL), PT := T#150MS);
IF tonAlm05_DlpFlux_Deb.Q THEN
    IF NOT bAlm05_DlpFlux_Active THEN bAlm05_DlpFlux_Acked := FALSE; END_IF;
    bAlm05_DlpFlux_Active := TRUE;
ELSIF NOT bAlm05_DlpFlux_HH AND NOT bAlm05_DlpFlux_H AND NOT bAlm05_DlpFlux_L AND NOT bAlm05_DlpFlux_LL AND bAlm05_DlpFlux_Acked THEN
    bAlm05_DlpFlux_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm05_DlpFlux_Active THEN bAlm05_DlpFlux_Acked := TRUE; END_IF;
tonAlm05_DlpFlux_Esc(IN := bAlm05_DlpFlux_Active AND NOT bAlm05_DlpFlux_Acked, PT := T#30000MS);
IF bAlm05_DlpFlux_Active THEN
    IF bAlm05_DlpFlux_HH OR bAlm05_DlpFlux_LL OR tonAlm05_DlpFlux_Esc.Q THEN
        iAlm05_DlpFlux_EffPrio := 1;
    ELSE
        iAlm05_DlpFlux_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm05_DlpFlux_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm05_DlpFlux_EffPrio;
    END_IF;
ELSE
    iAlm05_DlpFlux_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: DLP North Projector LED Temp [deg C] | Base Priority=2, HH=75.0, H=65.0, L=15.0, LL=5.0, DB=2.0 --- *)
IF rAlm06_DlpLedTempN_PV >= 75.000 THEN
    bAlm06_DlpLedTempN_HH := TRUE; bAlm06_DlpLedTempN_H := TRUE;
ELSIF rAlm06_DlpLedTempN_PV >= 65.000 THEN
    IF bAlm06_DlpLedTempN_HH AND (rAlm06_DlpLedTempN_PV <= (75.000 - 2.000)) THEN bAlm06_DlpLedTempN_HH := FALSE; END_IF;
    bAlm06_DlpLedTempN_H := TRUE;
ELSE
    IF bAlm06_DlpLedTempN_HH AND (rAlm06_DlpLedTempN_PV <= (75.000 - 2.000)) THEN bAlm06_DlpLedTempN_HH := FALSE; END_IF;
    IF bAlm06_DlpLedTempN_H AND (rAlm06_DlpLedTempN_PV <= (65.000 - 2.000)) THEN bAlm06_DlpLedTempN_H := FALSE; END_IF;
END_IF;

IF rAlm06_DlpLedTempN_PV <= 5.000 THEN
    bAlm06_DlpLedTempN_LL := TRUE; bAlm06_DlpLedTempN_L := TRUE;
ELSIF rAlm06_DlpLedTempN_PV <= 15.000 THEN
    IF bAlm06_DlpLedTempN_LL AND (rAlm06_DlpLedTempN_PV >= (5.000 + 2.000)) THEN bAlm06_DlpLedTempN_LL := FALSE; END_IF;
    bAlm06_DlpLedTempN_L := TRUE;
ELSE
    IF bAlm06_DlpLedTempN_LL AND (rAlm06_DlpLedTempN_PV >= (5.000 + 2.000)) THEN bAlm06_DlpLedTempN_LL := FALSE; END_IF;
    IF bAlm06_DlpLedTempN_L AND (rAlm06_DlpLedTempN_PV >= (15.000 + 2.000)) THEN bAlm06_DlpLedTempN_L := FALSE; END_IF;
END_IF;

tonAlm06_DlpLedTempN_Deb(IN := (bAlm06_DlpLedTempN_HH OR bAlm06_DlpLedTempN_H OR bAlm06_DlpLedTempN_L OR bAlm06_DlpLedTempN_LL), PT := T#500MS);
IF tonAlm06_DlpLedTempN_Deb.Q THEN
    IF NOT bAlm06_DlpLedTempN_Active THEN bAlm06_DlpLedTempN_Acked := FALSE; END_IF;
    bAlm06_DlpLedTempN_Active := TRUE;
ELSIF NOT bAlm06_DlpLedTempN_HH AND NOT bAlm06_DlpLedTempN_H AND NOT bAlm06_DlpLedTempN_L AND NOT bAlm06_DlpLedTempN_LL AND bAlm06_DlpLedTempN_Acked THEN
    bAlm06_DlpLedTempN_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm06_DlpLedTempN_Active THEN bAlm06_DlpLedTempN_Acked := TRUE; END_IF;
tonAlm06_DlpLedTempN_Esc(IN := bAlm06_DlpLedTempN_Active AND NOT bAlm06_DlpLedTempN_Acked, PT := T#30000MS);
IF bAlm06_DlpLedTempN_Active THEN
    IF bAlm06_DlpLedTempN_HH OR bAlm06_DlpLedTempN_LL OR tonAlm06_DlpLedTempN_Esc.Q THEN
        iAlm06_DlpLedTempN_EffPrio := 1;
    ELSE
        iAlm06_DlpLedTempN_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm06_DlpLedTempN_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm06_DlpLedTempN_EffPrio;
    END_IF;
ELSE
    iAlm06_DlpLedTempN_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: DLP East Projector LED Temp [deg C] | Base Priority=2, HH=75.0, H=65.0, L=15.0, LL=5.0, DB=2.0 --- *)
IF rAlm07_DlpLedTempE_PV >= 75.000 THEN
    bAlm07_DlpLedTempE_HH := TRUE; bAlm07_DlpLedTempE_H := TRUE;
ELSIF rAlm07_DlpLedTempE_PV >= 65.000 THEN
    IF bAlm07_DlpLedTempE_HH AND (rAlm07_DlpLedTempE_PV <= (75.000 - 2.000)) THEN bAlm07_DlpLedTempE_HH := FALSE; END_IF;
    bAlm07_DlpLedTempE_H := TRUE;
ELSE
    IF bAlm07_DlpLedTempE_HH AND (rAlm07_DlpLedTempE_PV <= (75.000 - 2.000)) THEN bAlm07_DlpLedTempE_HH := FALSE; END_IF;
    IF bAlm07_DlpLedTempE_H AND (rAlm07_DlpLedTempE_PV <= (65.000 - 2.000)) THEN bAlm07_DlpLedTempE_H := FALSE; END_IF;
END_IF;

IF rAlm07_DlpLedTempE_PV <= 5.000 THEN
    bAlm07_DlpLedTempE_LL := TRUE; bAlm07_DlpLedTempE_L := TRUE;
ELSIF rAlm07_DlpLedTempE_PV <= 15.000 THEN
    IF bAlm07_DlpLedTempE_LL AND (rAlm07_DlpLedTempE_PV >= (5.000 + 2.000)) THEN bAlm07_DlpLedTempE_LL := FALSE; END_IF;
    bAlm07_DlpLedTempE_L := TRUE;
ELSE
    IF bAlm07_DlpLedTempE_LL AND (rAlm07_DlpLedTempE_PV >= (5.000 + 2.000)) THEN bAlm07_DlpLedTempE_LL := FALSE; END_IF;
    IF bAlm07_DlpLedTempE_L AND (rAlm07_DlpLedTempE_PV >= (15.000 + 2.000)) THEN bAlm07_DlpLedTempE_L := FALSE; END_IF;
END_IF;

tonAlm07_DlpLedTempE_Deb(IN := (bAlm07_DlpLedTempE_HH OR bAlm07_DlpLedTempE_H OR bAlm07_DlpLedTempE_L OR bAlm07_DlpLedTempE_LL), PT := T#500MS);
IF tonAlm07_DlpLedTempE_Deb.Q THEN
    IF NOT bAlm07_DlpLedTempE_Active THEN bAlm07_DlpLedTempE_Acked := FALSE; END_IF;
    bAlm07_DlpLedTempE_Active := TRUE;
ELSIF NOT bAlm07_DlpLedTempE_HH AND NOT bAlm07_DlpLedTempE_H AND NOT bAlm07_DlpLedTempE_L AND NOT bAlm07_DlpLedTempE_LL AND bAlm07_DlpLedTempE_Acked THEN
    bAlm07_DlpLedTempE_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm07_DlpLedTempE_Active THEN bAlm07_DlpLedTempE_Acked := TRUE; END_IF;
tonAlm07_DlpLedTempE_Esc(IN := bAlm07_DlpLedTempE_Active AND NOT bAlm07_DlpLedTempE_Acked, PT := T#30000MS);
IF bAlm07_DlpLedTempE_Active THEN
    IF bAlm07_DlpLedTempE_HH OR bAlm07_DlpLedTempE_LL OR tonAlm07_DlpLedTempE_Esc.Q THEN
        iAlm07_DlpLedTempE_EffPrio := 1;
    ELSE
        iAlm07_DlpLedTempE_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm07_DlpLedTempE_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm07_DlpLedTempE_EffPrio;
    END_IF;
ELSE
    iAlm07_DlpLedTempE_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: DLP South Projector LED Temp [deg C] | Base Priority=2, HH=75.0, H=65.0, L=15.0, LL=5.0, DB=2.0 --- *)
IF rAlm08_DlpLedTempS_PV >= 75.000 THEN
    bAlm08_DlpLedTempS_HH := TRUE; bAlm08_DlpLedTempS_H := TRUE;
ELSIF rAlm08_DlpLedTempS_PV >= 65.000 THEN
    IF bAlm08_DlpLedTempS_HH AND (rAlm08_DlpLedTempS_PV <= (75.000 - 2.000)) THEN bAlm08_DlpLedTempS_HH := FALSE; END_IF;
    bAlm08_DlpLedTempS_H := TRUE;
ELSE
    IF bAlm08_DlpLedTempS_HH AND (rAlm08_DlpLedTempS_PV <= (75.000 - 2.000)) THEN bAlm08_DlpLedTempS_HH := FALSE; END_IF;
    IF bAlm08_DlpLedTempS_H AND (rAlm08_DlpLedTempS_PV <= (65.000 - 2.000)) THEN bAlm08_DlpLedTempS_H := FALSE; END_IF;
END_IF;

IF rAlm08_DlpLedTempS_PV <= 5.000 THEN
    bAlm08_DlpLedTempS_LL := TRUE; bAlm08_DlpLedTempS_L := TRUE;
ELSIF rAlm08_DlpLedTempS_PV <= 15.000 THEN
    IF bAlm08_DlpLedTempS_LL AND (rAlm08_DlpLedTempS_PV >= (5.000 + 2.000)) THEN bAlm08_DlpLedTempS_LL := FALSE; END_IF;
    bAlm08_DlpLedTempS_L := TRUE;
ELSE
    IF bAlm08_DlpLedTempS_LL AND (rAlm08_DlpLedTempS_PV >= (5.000 + 2.000)) THEN bAlm08_DlpLedTempS_LL := FALSE; END_IF;
    IF bAlm08_DlpLedTempS_L AND (rAlm08_DlpLedTempS_PV >= (15.000 + 2.000)) THEN bAlm08_DlpLedTempS_L := FALSE; END_IF;
END_IF;

tonAlm08_DlpLedTempS_Deb(IN := (bAlm08_DlpLedTempS_HH OR bAlm08_DlpLedTempS_H OR bAlm08_DlpLedTempS_L OR bAlm08_DlpLedTempS_LL), PT := T#500MS);
IF tonAlm08_DlpLedTempS_Deb.Q THEN
    IF NOT bAlm08_DlpLedTempS_Active THEN bAlm08_DlpLedTempS_Acked := FALSE; END_IF;
    bAlm08_DlpLedTempS_Active := TRUE;
ELSIF NOT bAlm08_DlpLedTempS_HH AND NOT bAlm08_DlpLedTempS_H AND NOT bAlm08_DlpLedTempS_L AND NOT bAlm08_DlpLedTempS_LL AND bAlm08_DlpLedTempS_Acked THEN
    bAlm08_DlpLedTempS_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm08_DlpLedTempS_Active THEN bAlm08_DlpLedTempS_Acked := TRUE; END_IF;
tonAlm08_DlpLedTempS_Esc(IN := bAlm08_DlpLedTempS_Active AND NOT bAlm08_DlpLedTempS_Acked, PT := T#30000MS);
IF bAlm08_DlpLedTempS_Active THEN
    IF bAlm08_DlpLedTempS_HH OR bAlm08_DlpLedTempS_LL OR tonAlm08_DlpLedTempS_Esc.Q THEN
        iAlm08_DlpLedTempS_EffPrio := 1;
    ELSE
        iAlm08_DlpLedTempS_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm08_DlpLedTempS_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm08_DlpLedTempS_EffPrio;
    END_IF;
ELSE
    iAlm08_DlpLedTempS_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: DLP West Projector LED Temp [deg C] | Base Priority=2, HH=75.0, H=65.0, L=15.0, LL=5.0, DB=2.0 --- *)
IF rAlm09_DlpLedTempW_PV >= 75.000 THEN
    bAlm09_DlpLedTempW_HH := TRUE; bAlm09_DlpLedTempW_H := TRUE;
ELSIF rAlm09_DlpLedTempW_PV >= 65.000 THEN
    IF bAlm09_DlpLedTempW_HH AND (rAlm09_DlpLedTempW_PV <= (75.000 - 2.000)) THEN bAlm09_DlpLedTempW_HH := FALSE; END_IF;
    bAlm09_DlpLedTempW_H := TRUE;
ELSE
    IF bAlm09_DlpLedTempW_HH AND (rAlm09_DlpLedTempW_PV <= (75.000 - 2.000)) THEN bAlm09_DlpLedTempW_HH := FALSE; END_IF;
    IF bAlm09_DlpLedTempW_H AND (rAlm09_DlpLedTempW_PV <= (65.000 - 2.000)) THEN bAlm09_DlpLedTempW_H := FALSE; END_IF;
END_IF;

IF rAlm09_DlpLedTempW_PV <= 5.000 THEN
    bAlm09_DlpLedTempW_LL := TRUE; bAlm09_DlpLedTempW_L := TRUE;
ELSIF rAlm09_DlpLedTempW_PV <= 15.000 THEN
    IF bAlm09_DlpLedTempW_LL AND (rAlm09_DlpLedTempW_PV >= (5.000 + 2.000)) THEN bAlm09_DlpLedTempW_LL := FALSE; END_IF;
    bAlm09_DlpLedTempW_L := TRUE;
ELSE
    IF bAlm09_DlpLedTempW_LL AND (rAlm09_DlpLedTempW_PV >= (5.000 + 2.000)) THEN bAlm09_DlpLedTempW_LL := FALSE; END_IF;
    IF bAlm09_DlpLedTempW_L AND (rAlm09_DlpLedTempW_PV >= (15.000 + 2.000)) THEN bAlm09_DlpLedTempW_L := FALSE; END_IF;
END_IF;

tonAlm09_DlpLedTempW_Deb(IN := (bAlm09_DlpLedTempW_HH OR bAlm09_DlpLedTempW_H OR bAlm09_DlpLedTempW_L OR bAlm09_DlpLedTempW_LL), PT := T#500MS);
IF tonAlm09_DlpLedTempW_Deb.Q THEN
    IF NOT bAlm09_DlpLedTempW_Active THEN bAlm09_DlpLedTempW_Acked := FALSE; END_IF;
    bAlm09_DlpLedTempW_Active := TRUE;
ELSIF NOT bAlm09_DlpLedTempW_HH AND NOT bAlm09_DlpLedTempW_H AND NOT bAlm09_DlpLedTempW_L AND NOT bAlm09_DlpLedTempW_LL AND bAlm09_DlpLedTempW_Acked THEN
    bAlm09_DlpLedTempW_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm09_DlpLedTempW_Active THEN bAlm09_DlpLedTempW_Acked := TRUE; END_IF;
tonAlm09_DlpLedTempW_Esc(IN := bAlm09_DlpLedTempW_Active AND NOT bAlm09_DlpLedTempW_Acked, PT := T#30000MS);
IF bAlm09_DlpLedTempW_Active THEN
    IF bAlm09_DlpLedTempW_HH OR bAlm09_DlpLedTempW_LL OR tonAlm09_DlpLedTempW_Esc.Q THEN
        iAlm09_DlpLedTempW_EffPrio := 1;
    ELSE
        iAlm09_DlpLedTempW_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm09_DlpLedTempW_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm09_DlpLedTempW_EffPrio;
    END_IF;
ELSE
    iAlm09_DlpLedTempW_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: 25MP CoaXPress CMOS Sensor Temp [deg C] | Base Priority=2, HH=68.0, H=58.0, L=15.0, LL=8.0, DB=1.5 --- *)
IF rAlm10_CamTemp_PV >= 68.000 THEN
    bAlm10_CamTemp_HH := TRUE; bAlm10_CamTemp_H := TRUE;
ELSIF rAlm10_CamTemp_PV >= 58.000 THEN
    IF bAlm10_CamTemp_HH AND (rAlm10_CamTemp_PV <= (68.000 - 1.500)) THEN bAlm10_CamTemp_HH := FALSE; END_IF;
    bAlm10_CamTemp_H := TRUE;
ELSE
    IF bAlm10_CamTemp_HH AND (rAlm10_CamTemp_PV <= (68.000 - 1.500)) THEN bAlm10_CamTemp_HH := FALSE; END_IF;
    IF bAlm10_CamTemp_H AND (rAlm10_CamTemp_PV <= (58.000 - 1.500)) THEN bAlm10_CamTemp_H := FALSE; END_IF;
END_IF;

IF rAlm10_CamTemp_PV <= 8.000 THEN
    bAlm10_CamTemp_LL := TRUE; bAlm10_CamTemp_L := TRUE;
ELSIF rAlm10_CamTemp_PV <= 15.000 THEN
    IF bAlm10_CamTemp_LL AND (rAlm10_CamTemp_PV >= (8.000 + 1.500)) THEN bAlm10_CamTemp_LL := FALSE; END_IF;
    bAlm10_CamTemp_L := TRUE;
ELSE
    IF bAlm10_CamTemp_LL AND (rAlm10_CamTemp_PV >= (8.000 + 1.500)) THEN bAlm10_CamTemp_LL := FALSE; END_IF;
    IF bAlm10_CamTemp_L AND (rAlm10_CamTemp_PV >= (15.000 + 1.500)) THEN bAlm10_CamTemp_L := FALSE; END_IF;
END_IF;

tonAlm10_CamTemp_Deb(IN := (bAlm10_CamTemp_HH OR bAlm10_CamTemp_H OR bAlm10_CamTemp_L OR bAlm10_CamTemp_LL), PT := T#500MS);
IF tonAlm10_CamTemp_Deb.Q THEN
    IF NOT bAlm10_CamTemp_Active THEN bAlm10_CamTemp_Acked := FALSE; END_IF;
    bAlm10_CamTemp_Active := TRUE;
ELSIF NOT bAlm10_CamTemp_HH AND NOT bAlm10_CamTemp_H AND NOT bAlm10_CamTemp_L AND NOT bAlm10_CamTemp_LL AND bAlm10_CamTemp_Acked THEN
    bAlm10_CamTemp_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm10_CamTemp_Active THEN bAlm10_CamTemp_Acked := TRUE; END_IF;
tonAlm10_CamTemp_Esc(IN := bAlm10_CamTemp_Active AND NOT bAlm10_CamTemp_Acked, PT := T#30000MS);
IF bAlm10_CamTemp_Active THEN
    IF bAlm10_CamTemp_HH OR bAlm10_CamTemp_LL OR tonAlm10_CamTemp_Esc.Q THEN
        iAlm10_CamTemp_EffPrio := 1;
    ELSE
        iAlm10_CamTemp_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm10_CamTemp_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm10_CamTemp_EffPrio;
    END_IF;
ELSE
    iAlm10_CamTemp_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: CoaXPress Camera Frame Rate [fps] | Base Priority=3, HH=95.0, H=88.0, L=72.0, LL=55.0, DB=2.0 --- *)
IF rAlm11_CamFps_PV >= 95.000 THEN
    bAlm11_CamFps_HH := TRUE; bAlm11_CamFps_H := TRUE;
ELSIF rAlm11_CamFps_PV >= 88.000 THEN
    IF bAlm11_CamFps_HH AND (rAlm11_CamFps_PV <= (95.000 - 2.000)) THEN bAlm11_CamFps_HH := FALSE; END_IF;
    bAlm11_CamFps_H := TRUE;
ELSE
    IF bAlm11_CamFps_HH AND (rAlm11_CamFps_PV <= (95.000 - 2.000)) THEN bAlm11_CamFps_HH := FALSE; END_IF;
    IF bAlm11_CamFps_H AND (rAlm11_CamFps_PV <= (88.000 - 2.000)) THEN bAlm11_CamFps_H := FALSE; END_IF;
END_IF;

IF rAlm11_CamFps_PV <= 55.000 THEN
    bAlm11_CamFps_LL := TRUE; bAlm11_CamFps_L := TRUE;
ELSIF rAlm11_CamFps_PV <= 72.000 THEN
    IF bAlm11_CamFps_LL AND (rAlm11_CamFps_PV >= (55.000 + 2.000)) THEN bAlm11_CamFps_LL := FALSE; END_IF;
    bAlm11_CamFps_L := TRUE;
ELSE
    IF bAlm11_CamFps_LL AND (rAlm11_CamFps_PV >= (55.000 + 2.000)) THEN bAlm11_CamFps_LL := FALSE; END_IF;
    IF bAlm11_CamFps_L AND (rAlm11_CamFps_PV >= (72.000 + 2.000)) THEN bAlm11_CamFps_L := FALSE; END_IF;
END_IF;

tonAlm11_CamFps_Deb(IN := (bAlm11_CamFps_HH OR bAlm11_CamFps_H OR bAlm11_CamFps_L OR bAlm11_CamFps_LL), PT := T#100MS);
IF tonAlm11_CamFps_Deb.Q THEN
    IF NOT bAlm11_CamFps_Active THEN bAlm11_CamFps_Acked := FALSE; END_IF;
    bAlm11_CamFps_Active := TRUE;
ELSIF NOT bAlm11_CamFps_HH AND NOT bAlm11_CamFps_H AND NOT bAlm11_CamFps_L AND NOT bAlm11_CamFps_LL AND bAlm11_CamFps_Acked THEN
    bAlm11_CamFps_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm11_CamFps_Active THEN bAlm11_CamFps_Acked := TRUE; END_IF;
tonAlm11_CamFps_Esc(IN := bAlm11_CamFps_Active AND NOT bAlm11_CamFps_Acked, PT := T#30000MS);
IF bAlm11_CamFps_Active THEN
    IF bAlm11_CamFps_HH OR bAlm11_CamFps_LL OR tonAlm11_CamFps_Esc.Q THEN
        iAlm11_CamFps_EffPrio := 1;
    ELSE
        iAlm11_CamFps_EffPrio := 3;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm11_CamFps_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm11_CamFps_EffPrio;
    END_IF;
ELSE
    iAlm11_CamFps_EffPrio := 3;
END_IF;

(* --- ISA-18.2 Alarm Channel: Moire Fringe Modulation Contrast [%] | Base Priority=2, HH=99.5, H=96.0, L=38.0, LL=22.0, DB=2.5 --- *)
IF rAlm12_FringeContrast_PV >= 99.500 THEN
    bAlm12_FringeContrast_HH := TRUE; bAlm12_FringeContrast_H := TRUE;
ELSIF rAlm12_FringeContrast_PV >= 96.000 THEN
    IF bAlm12_FringeContrast_HH AND (rAlm12_FringeContrast_PV <= (99.500 - 2.500)) THEN bAlm12_FringeContrast_HH := FALSE; END_IF;
    bAlm12_FringeContrast_H := TRUE;
ELSE
    IF bAlm12_FringeContrast_HH AND (rAlm12_FringeContrast_PV <= (99.500 - 2.500)) THEN bAlm12_FringeContrast_HH := FALSE; END_IF;
    IF bAlm12_FringeContrast_H AND (rAlm12_FringeContrast_PV <= (96.000 - 2.500)) THEN bAlm12_FringeContrast_H := FALSE; END_IF;
END_IF;

IF rAlm12_FringeContrast_PV <= 22.000 THEN
    bAlm12_FringeContrast_LL := TRUE; bAlm12_FringeContrast_L := TRUE;
ELSIF rAlm12_FringeContrast_PV <= 38.000 THEN
    IF bAlm12_FringeContrast_LL AND (rAlm12_FringeContrast_PV >= (22.000 + 2.500)) THEN bAlm12_FringeContrast_LL := FALSE; END_IF;
    bAlm12_FringeContrast_L := TRUE;
ELSE
    IF bAlm12_FringeContrast_LL AND (rAlm12_FringeContrast_PV >= (22.000 + 2.500)) THEN bAlm12_FringeContrast_LL := FALSE; END_IF;
    IF bAlm12_FringeContrast_L AND (rAlm12_FringeContrast_PV >= (38.000 + 2.500)) THEN bAlm12_FringeContrast_L := FALSE; END_IF;
END_IF;

tonAlm12_FringeContrast_Deb(IN := (bAlm12_FringeContrast_HH OR bAlm12_FringeContrast_H OR bAlm12_FringeContrast_L OR bAlm12_FringeContrast_LL), PT := T#80MS);
IF tonAlm12_FringeContrast_Deb.Q THEN
    IF NOT bAlm12_FringeContrast_Active THEN bAlm12_FringeContrast_Acked := FALSE; END_IF;
    bAlm12_FringeContrast_Active := TRUE;
ELSIF NOT bAlm12_FringeContrast_HH AND NOT bAlm12_FringeContrast_H AND NOT bAlm12_FringeContrast_L AND NOT bAlm12_FringeContrast_LL AND bAlm12_FringeContrast_Acked THEN
    bAlm12_FringeContrast_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm12_FringeContrast_Active THEN bAlm12_FringeContrast_Acked := TRUE; END_IF;
tonAlm12_FringeContrast_Esc(IN := bAlm12_FringeContrast_Active AND NOT bAlm12_FringeContrast_Acked, PT := T#30000MS);
IF bAlm12_FringeContrast_Active THEN
    IF bAlm12_FringeContrast_HH OR bAlm12_FringeContrast_LL OR tonAlm12_FringeContrast_Esc.Q THEN
        iAlm12_FringeContrast_EffPrio := 1;
    ELSE
        iAlm12_FringeContrast_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm12_FringeContrast_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm12_FringeContrast_EffPrio;
    END_IF;
ELSE
    iAlm12_FringeContrast_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: PCB Vacuum Hold-Down Pressure [bar] | Base Priority=1, HH=-0.15, H=-0.35, L=-0.92, LL=-0.98, DB=0.03 --- *)
IF rAlm13_VacPress_PV >= -0.150 THEN
    bAlm13_VacPress_HH := TRUE; bAlm13_VacPress_H := TRUE;
ELSIF rAlm13_VacPress_PV >= -0.350 THEN
    IF bAlm13_VacPress_HH AND (rAlm13_VacPress_PV <= (-0.150 - 0.030)) THEN bAlm13_VacPress_HH := FALSE; END_IF;
    bAlm13_VacPress_H := TRUE;
ELSE
    IF bAlm13_VacPress_HH AND (rAlm13_VacPress_PV <= (-0.150 - 0.030)) THEN bAlm13_VacPress_HH := FALSE; END_IF;
    IF bAlm13_VacPress_H AND (rAlm13_VacPress_PV <= (-0.350 - 0.030)) THEN bAlm13_VacPress_H := FALSE; END_IF;
END_IF;

IF rAlm13_VacPress_PV <= -0.980 THEN
    bAlm13_VacPress_LL := TRUE; bAlm13_VacPress_L := TRUE;
ELSIF rAlm13_VacPress_PV <= -0.920 THEN
    IF bAlm13_VacPress_LL AND (rAlm13_VacPress_PV >= (-0.980 + 0.030)) THEN bAlm13_VacPress_LL := FALSE; END_IF;
    bAlm13_VacPress_L := TRUE;
ELSE
    IF bAlm13_VacPress_LL AND (rAlm13_VacPress_PV >= (-0.980 + 0.030)) THEN bAlm13_VacPress_LL := FALSE; END_IF;
    IF bAlm13_VacPress_L AND (rAlm13_VacPress_PV >= (-0.920 + 0.030)) THEN bAlm13_VacPress_L := FALSE; END_IF;
END_IF;

tonAlm13_VacPress_Deb(IN := (bAlm13_VacPress_HH OR bAlm13_VacPress_H OR bAlm13_VacPress_L OR bAlm13_VacPress_LL), PT := T#120MS);
IF tonAlm13_VacPress_Deb.Q THEN
    IF NOT bAlm13_VacPress_Active THEN bAlm13_VacPress_Acked := FALSE; END_IF;
    bAlm13_VacPress_Active := TRUE;
ELSIF NOT bAlm13_VacPress_HH AND NOT bAlm13_VacPress_H AND NOT bAlm13_VacPress_L AND NOT bAlm13_VacPress_LL AND bAlm13_VacPress_Acked THEN
    bAlm13_VacPress_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm13_VacPress_Active THEN bAlm13_VacPress_Acked := TRUE; END_IF;
tonAlm13_VacPress_Esc(IN := bAlm13_VacPress_Active AND NOT bAlm13_VacPress_Acked, PT := T#30000MS);
IF bAlm13_VacPress_Active THEN
    IF bAlm13_VacPress_HH OR bAlm13_VacPress_LL OR tonAlm13_VacPress_Esc.Q THEN
        iAlm13_VacPress_EffPrio := 1;
    ELSE
        iAlm13_VacPress_EffPrio := 1;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm13_VacPress_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm13_VacPress_EffPrio;
    END_IF;
ELSE
    iAlm13_VacPress_EffPrio := 1;
END_IF;

(* --- ISA-18.2 Alarm Channel: Lane 1 Pneumatic Side Clamp Pressure [bar] | Base Priority=2, HH=6.8, H=6.2, L=3.8, LL=3.0, DB=0.2 --- *)
IF rAlm14_L1ClampPress_PV >= 6.800 THEN
    bAlm14_L1ClampPress_HH := TRUE; bAlm14_L1ClampPress_H := TRUE;
ELSIF rAlm14_L1ClampPress_PV >= 6.200 THEN
    IF bAlm14_L1ClampPress_HH AND (rAlm14_L1ClampPress_PV <= (6.800 - 0.200)) THEN bAlm14_L1ClampPress_HH := FALSE; END_IF;
    bAlm14_L1ClampPress_H := TRUE;
ELSE
    IF bAlm14_L1ClampPress_HH AND (rAlm14_L1ClampPress_PV <= (6.800 - 0.200)) THEN bAlm14_L1ClampPress_HH := FALSE; END_IF;
    IF bAlm14_L1ClampPress_H AND (rAlm14_L1ClampPress_PV <= (6.200 - 0.200)) THEN bAlm14_L1ClampPress_H := FALSE; END_IF;
END_IF;

IF rAlm14_L1ClampPress_PV <= 3.000 THEN
    bAlm14_L1ClampPress_LL := TRUE; bAlm14_L1ClampPress_L := TRUE;
ELSIF rAlm14_L1ClampPress_PV <= 3.800 THEN
    IF bAlm14_L1ClampPress_LL AND (rAlm14_L1ClampPress_PV >= (3.000 + 0.200)) THEN bAlm14_L1ClampPress_LL := FALSE; END_IF;
    bAlm14_L1ClampPress_L := TRUE;
ELSE
    IF bAlm14_L1ClampPress_LL AND (rAlm14_L1ClampPress_PV >= (3.000 + 0.200)) THEN bAlm14_L1ClampPress_LL := FALSE; END_IF;
    IF bAlm14_L1ClampPress_L AND (rAlm14_L1ClampPress_PV >= (3.800 + 0.200)) THEN bAlm14_L1ClampPress_L := FALSE; END_IF;
END_IF;

tonAlm14_L1ClampPress_Deb(IN := (bAlm14_L1ClampPress_HH OR bAlm14_L1ClampPress_H OR bAlm14_L1ClampPress_L OR bAlm14_L1ClampPress_LL), PT := T#150MS);
IF tonAlm14_L1ClampPress_Deb.Q THEN
    IF NOT bAlm14_L1ClampPress_Active THEN bAlm14_L1ClampPress_Acked := FALSE; END_IF;
    bAlm14_L1ClampPress_Active := TRUE;
ELSIF NOT bAlm14_L1ClampPress_HH AND NOT bAlm14_L1ClampPress_H AND NOT bAlm14_L1ClampPress_L AND NOT bAlm14_L1ClampPress_LL AND bAlm14_L1ClampPress_Acked THEN
    bAlm14_L1ClampPress_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm14_L1ClampPress_Active THEN bAlm14_L1ClampPress_Acked := TRUE; END_IF;
tonAlm14_L1ClampPress_Esc(IN := bAlm14_L1ClampPress_Active AND NOT bAlm14_L1ClampPress_Acked, PT := T#30000MS);
IF bAlm14_L1ClampPress_Active THEN
    IF bAlm14_L1ClampPress_HH OR bAlm14_L1ClampPress_LL OR tonAlm14_L1ClampPress_Esc.Q THEN
        iAlm14_L1ClampPress_EffPrio := 1;
    ELSE
        iAlm14_L1ClampPress_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm14_L1ClampPress_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm14_L1ClampPress_EffPrio;
    END_IF;
ELSE
    iAlm14_L1ClampPress_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Lane 2 Pneumatic Side Clamp Pressure [bar] | Base Priority=2, HH=6.8, H=6.2, L=3.8, LL=3.0, DB=0.2 --- *)
IF rAlm15_L2ClampPress_PV >= 6.800 THEN
    bAlm15_L2ClampPress_HH := TRUE; bAlm15_L2ClampPress_H := TRUE;
ELSIF rAlm15_L2ClampPress_PV >= 6.200 THEN
    IF bAlm15_L2ClampPress_HH AND (rAlm15_L2ClampPress_PV <= (6.800 - 0.200)) THEN bAlm15_L2ClampPress_HH := FALSE; END_IF;
    bAlm15_L2ClampPress_H := TRUE;
ELSE
    IF bAlm15_L2ClampPress_HH AND (rAlm15_L2ClampPress_PV <= (6.800 - 0.200)) THEN bAlm15_L2ClampPress_HH := FALSE; END_IF;
    IF bAlm15_L2ClampPress_H AND (rAlm15_L2ClampPress_PV <= (6.200 - 0.200)) THEN bAlm15_L2ClampPress_H := FALSE; END_IF;
END_IF;

IF rAlm15_L2ClampPress_PV <= 3.000 THEN
    bAlm15_L2ClampPress_LL := TRUE; bAlm15_L2ClampPress_L := TRUE;
ELSIF rAlm15_L2ClampPress_PV <= 3.800 THEN
    IF bAlm15_L2ClampPress_LL AND (rAlm15_L2ClampPress_PV >= (3.000 + 0.200)) THEN bAlm15_L2ClampPress_LL := FALSE; END_IF;
    bAlm15_L2ClampPress_L := TRUE;
ELSE
    IF bAlm15_L2ClampPress_LL AND (rAlm15_L2ClampPress_PV >= (3.000 + 0.200)) THEN bAlm15_L2ClampPress_LL := FALSE; END_IF;
    IF bAlm15_L2ClampPress_L AND (rAlm15_L2ClampPress_PV >= (3.800 + 0.200)) THEN bAlm15_L2ClampPress_L := FALSE; END_IF;
END_IF;

tonAlm15_L2ClampPress_Deb(IN := (bAlm15_L2ClampPress_HH OR bAlm15_L2ClampPress_H OR bAlm15_L2ClampPress_L OR bAlm15_L2ClampPress_LL), PT := T#150MS);
IF tonAlm15_L2ClampPress_Deb.Q THEN
    IF NOT bAlm15_L2ClampPress_Active THEN bAlm15_L2ClampPress_Acked := FALSE; END_IF;
    bAlm15_L2ClampPress_Active := TRUE;
ELSIF NOT bAlm15_L2ClampPress_HH AND NOT bAlm15_L2ClampPress_H AND NOT bAlm15_L2ClampPress_L AND NOT bAlm15_L2ClampPress_LL AND bAlm15_L2ClampPress_Acked THEN
    bAlm15_L2ClampPress_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm15_L2ClampPress_Active THEN bAlm15_L2ClampPress_Acked := TRUE; END_IF;
tonAlm15_L2ClampPress_Esc(IN := bAlm15_L2ClampPress_Active AND NOT bAlm15_L2ClampPress_Acked, PT := T#30000MS);
IF bAlm15_L2ClampPress_Active THEN
    IF bAlm15_L2ClampPress_HH OR bAlm15_L2ClampPress_LL OR tonAlm15_L2ClampPress_Esc.Q THEN
        iAlm15_L2ClampPress_EffPrio := 1;
    ELSE
        iAlm15_L2ClampPress_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm15_L2ClampPress_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm15_L2ClampPress_EffPrio;
    END_IF;
ELSE
    iAlm15_L2ClampPress_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Inspection Chamber Thermal Stability [deg C] | Base Priority=3, HH=30.0, H=26.5, L=19.5, LL=16.0, DB=0.4 --- *)
IF rAlm16_ChamberTemp_PV >= 30.000 THEN
    bAlm16_ChamberTemp_HH := TRUE; bAlm16_ChamberTemp_H := TRUE;
ELSIF rAlm16_ChamberTemp_PV >= 26.500 THEN
    IF bAlm16_ChamberTemp_HH AND (rAlm16_ChamberTemp_PV <= (30.000 - 0.400)) THEN bAlm16_ChamberTemp_HH := FALSE; END_IF;
    bAlm16_ChamberTemp_H := TRUE;
ELSE
    IF bAlm16_ChamberTemp_HH AND (rAlm16_ChamberTemp_PV <= (30.000 - 0.400)) THEN bAlm16_ChamberTemp_HH := FALSE; END_IF;
    IF bAlm16_ChamberTemp_H AND (rAlm16_ChamberTemp_PV <= (26.500 - 0.400)) THEN bAlm16_ChamberTemp_H := FALSE; END_IF;
END_IF;

IF rAlm16_ChamberTemp_PV <= 16.000 THEN
    bAlm16_ChamberTemp_LL := TRUE; bAlm16_ChamberTemp_L := TRUE;
ELSIF rAlm16_ChamberTemp_PV <= 19.500 THEN
    IF bAlm16_ChamberTemp_LL AND (rAlm16_ChamberTemp_PV >= (16.000 + 0.400)) THEN bAlm16_ChamberTemp_LL := FALSE; END_IF;
    bAlm16_ChamberTemp_L := TRUE;
ELSE
    IF bAlm16_ChamberTemp_LL AND (rAlm16_ChamberTemp_PV >= (16.000 + 0.400)) THEN bAlm16_ChamberTemp_LL := FALSE; END_IF;
    IF bAlm16_ChamberTemp_L AND (rAlm16_ChamberTemp_PV >= (19.500 + 0.400)) THEN bAlm16_ChamberTemp_L := FALSE; END_IF;
END_IF;

tonAlm16_ChamberTemp_Deb(IN := (bAlm16_ChamberTemp_HH OR bAlm16_ChamberTemp_H OR bAlm16_ChamberTemp_L OR bAlm16_ChamberTemp_LL), PT := T#1000MS);
IF tonAlm16_ChamberTemp_Deb.Q THEN
    IF NOT bAlm16_ChamberTemp_Active THEN bAlm16_ChamberTemp_Acked := FALSE; END_IF;
    bAlm16_ChamberTemp_Active := TRUE;
ELSIF NOT bAlm16_ChamberTemp_HH AND NOT bAlm16_ChamberTemp_H AND NOT bAlm16_ChamberTemp_L AND NOT bAlm16_ChamberTemp_LL AND bAlm16_ChamberTemp_Acked THEN
    bAlm16_ChamberTemp_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm16_ChamberTemp_Active THEN bAlm16_ChamberTemp_Acked := TRUE; END_IF;
tonAlm16_ChamberTemp_Esc(IN := bAlm16_ChamberTemp_Active AND NOT bAlm16_ChamberTemp_Acked, PT := T#30000MS);
IF bAlm16_ChamberTemp_Active THEN
    IF bAlm16_ChamberTemp_HH OR bAlm16_ChamberTemp_LL OR tonAlm16_ChamberTemp_Esc.Q THEN
        iAlm16_ChamberTemp_EffPrio := 1;
    ELSE
        iAlm16_ChamberTemp_EffPrio := 3;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm16_ChamberTemp_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm16_ChamberTemp_EffPrio;
    END_IF;
ELSE
    iAlm16_ChamberTemp_EffPrio := 3;
END_IF;

(* --- ISA-18.2 Alarm Channel: Optical Bridge Thermal Z-Drift [um] | Base Priority=3, HH=18.0, H=10.0, L=-10.0, LL=-18.0, DB=1.0 --- *)
IF rAlm17_OptThermDrift_PV >= 18.000 THEN
    bAlm17_OptThermDrift_HH := TRUE; bAlm17_OptThermDrift_H := TRUE;
ELSIF rAlm17_OptThermDrift_PV >= 10.000 THEN
    IF bAlm17_OptThermDrift_HH AND (rAlm17_OptThermDrift_PV <= (18.000 - 1.000)) THEN bAlm17_OptThermDrift_HH := FALSE; END_IF;
    bAlm17_OptThermDrift_H := TRUE;
ELSE
    IF bAlm17_OptThermDrift_HH AND (rAlm17_OptThermDrift_PV <= (18.000 - 1.000)) THEN bAlm17_OptThermDrift_HH := FALSE; END_IF;
    IF bAlm17_OptThermDrift_H AND (rAlm17_OptThermDrift_PV <= (10.000 - 1.000)) THEN bAlm17_OptThermDrift_H := FALSE; END_IF;
END_IF;

IF rAlm17_OptThermDrift_PV <= -18.000 THEN
    bAlm17_OptThermDrift_LL := TRUE; bAlm17_OptThermDrift_L := TRUE;
ELSIF rAlm17_OptThermDrift_PV <= -10.000 THEN
    IF bAlm17_OptThermDrift_LL AND (rAlm17_OptThermDrift_PV >= (-18.000 + 1.000)) THEN bAlm17_OptThermDrift_LL := FALSE; END_IF;
    bAlm17_OptThermDrift_L := TRUE;
ELSE
    IF bAlm17_OptThermDrift_LL AND (rAlm17_OptThermDrift_PV >= (-18.000 + 1.000)) THEN bAlm17_OptThermDrift_LL := FALSE; END_IF;
    IF bAlm17_OptThermDrift_L AND (rAlm17_OptThermDrift_PV >= (-10.000 + 1.000)) THEN bAlm17_OptThermDrift_L := FALSE; END_IF;
END_IF;

tonAlm17_OptThermDrift_Deb(IN := (bAlm17_OptThermDrift_HH OR bAlm17_OptThermDrift_H OR bAlm17_OptThermDrift_L OR bAlm17_OptThermDrift_LL), PT := T#500MS);
IF tonAlm17_OptThermDrift_Deb.Q THEN
    IF NOT bAlm17_OptThermDrift_Active THEN bAlm17_OptThermDrift_Acked := FALSE; END_IF;
    bAlm17_OptThermDrift_Active := TRUE;
ELSIF NOT bAlm17_OptThermDrift_HH AND NOT bAlm17_OptThermDrift_H AND NOT bAlm17_OptThermDrift_L AND NOT bAlm17_OptThermDrift_LL AND bAlm17_OptThermDrift_Acked THEN
    bAlm17_OptThermDrift_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm17_OptThermDrift_Active THEN bAlm17_OptThermDrift_Acked := TRUE; END_IF;
tonAlm17_OptThermDrift_Esc(IN := bAlm17_OptThermDrift_Active AND NOT bAlm17_OptThermDrift_Acked, PT := T#30000MS);
IF bAlm17_OptThermDrift_Active THEN
    IF bAlm17_OptThermDrift_HH OR bAlm17_OptThermDrift_LL OR tonAlm17_OptThermDrift_Esc.Q THEN
        iAlm17_OptThermDrift_EffPrio := 1;
    ELSE
        iAlm17_OptThermDrift_EffPrio := 3;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm17_OptThermDrift_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm17_OptThermDrift_EffPrio;
    END_IF;
ELSE
    iAlm17_OptThermDrift_EffPrio := 3;
END_IF;

(* --- ISA-18.2 Alarm Channel: Mean Solder Paste Volume [%] | Base Priority=2, HH=155.0, H=130.0, L=70.0, LL=50.0, DB=3.0 --- *)
IF rAlm18_PasteVolMean_PV >= 155.000 THEN
    bAlm18_PasteVolMean_HH := TRUE; bAlm18_PasteVolMean_H := TRUE;
ELSIF rAlm18_PasteVolMean_PV >= 130.000 THEN
    IF bAlm18_PasteVolMean_HH AND (rAlm18_PasteVolMean_PV <= (155.000 - 3.000)) THEN bAlm18_PasteVolMean_HH := FALSE; END_IF;
    bAlm18_PasteVolMean_H := TRUE;
ELSE
    IF bAlm18_PasteVolMean_HH AND (rAlm18_PasteVolMean_PV <= (155.000 - 3.000)) THEN bAlm18_PasteVolMean_HH := FALSE; END_IF;
    IF bAlm18_PasteVolMean_H AND (rAlm18_PasteVolMean_PV <= (130.000 - 3.000)) THEN bAlm18_PasteVolMean_H := FALSE; END_IF;
END_IF;

IF rAlm18_PasteVolMean_PV <= 50.000 THEN
    bAlm18_PasteVolMean_LL := TRUE; bAlm18_PasteVolMean_L := TRUE;
ELSIF rAlm18_PasteVolMean_PV <= 70.000 THEN
    IF bAlm18_PasteVolMean_LL AND (rAlm18_PasteVolMean_PV >= (50.000 + 3.000)) THEN bAlm18_PasteVolMean_LL := FALSE; END_IF;
    bAlm18_PasteVolMean_L := TRUE;
ELSE
    IF bAlm18_PasteVolMean_LL AND (rAlm18_PasteVolMean_PV >= (50.000 + 3.000)) THEN bAlm18_PasteVolMean_LL := FALSE; END_IF;
    IF bAlm18_PasteVolMean_L AND (rAlm18_PasteVolMean_PV >= (70.000 + 3.000)) THEN bAlm18_PasteVolMean_L := FALSE; END_IF;
END_IF;

tonAlm18_PasteVolMean_Deb(IN := (bAlm18_PasteVolMean_HH OR bAlm18_PasteVolMean_H OR bAlm18_PasteVolMean_L OR bAlm18_PasteVolMean_LL), PT := T#50MS);
IF tonAlm18_PasteVolMean_Deb.Q THEN
    IF NOT bAlm18_PasteVolMean_Active THEN bAlm18_PasteVolMean_Acked := FALSE; END_IF;
    bAlm18_PasteVolMean_Active := TRUE;
ELSIF NOT bAlm18_PasteVolMean_HH AND NOT bAlm18_PasteVolMean_H AND NOT bAlm18_PasteVolMean_L AND NOT bAlm18_PasteVolMean_LL AND bAlm18_PasteVolMean_Acked THEN
    bAlm18_PasteVolMean_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm18_PasteVolMean_Active THEN bAlm18_PasteVolMean_Acked := TRUE; END_IF;
tonAlm18_PasteVolMean_Esc(IN := bAlm18_PasteVolMean_Active AND NOT bAlm18_PasteVolMean_Acked, PT := T#30000MS);
IF bAlm18_PasteVolMean_Active THEN
    IF bAlm18_PasteVolMean_HH OR bAlm18_PasteVolMean_LL OR tonAlm18_PasteVolMean_Esc.Q THEN
        iAlm18_PasteVolMean_EffPrio := 1;
    ELSE
        iAlm18_PasteVolMean_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm18_PasteVolMean_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm18_PasteVolMean_EffPrio;
    END_IF;
ELSE
    iAlm18_PasteVolMean_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Mean Solder Paste Height [um] | Base Priority=2, HH=185.0, H=155.0, L=85.0, LL=65.0, DB=3.0 --- *)
IF rAlm19_PasteHgtMean_PV >= 185.000 THEN
    bAlm19_PasteHgtMean_HH := TRUE; bAlm19_PasteHgtMean_H := TRUE;
ELSIF rAlm19_PasteHgtMean_PV >= 155.000 THEN
    IF bAlm19_PasteHgtMean_HH AND (rAlm19_PasteHgtMean_PV <= (185.000 - 3.000)) THEN bAlm19_PasteHgtMean_HH := FALSE; END_IF;
    bAlm19_PasteHgtMean_H := TRUE;
ELSE
    IF bAlm19_PasteHgtMean_HH AND (rAlm19_PasteHgtMean_PV <= (185.000 - 3.000)) THEN bAlm19_PasteHgtMean_HH := FALSE; END_IF;
    IF bAlm19_PasteHgtMean_H AND (rAlm19_PasteHgtMean_PV <= (155.000 - 3.000)) THEN bAlm19_PasteHgtMean_H := FALSE; END_IF;
END_IF;

IF rAlm19_PasteHgtMean_PV <= 65.000 THEN
    bAlm19_PasteHgtMean_LL := TRUE; bAlm19_PasteHgtMean_L := TRUE;
ELSIF rAlm19_PasteHgtMean_PV <= 85.000 THEN
    IF bAlm19_PasteHgtMean_LL AND (rAlm19_PasteHgtMean_PV >= (65.000 + 3.000)) THEN bAlm19_PasteHgtMean_LL := FALSE; END_IF;
    bAlm19_PasteHgtMean_L := TRUE;
ELSE
    IF bAlm19_PasteHgtMean_LL AND (rAlm19_PasteHgtMean_PV >= (65.000 + 3.000)) THEN bAlm19_PasteHgtMean_LL := FALSE; END_IF;
    IF bAlm19_PasteHgtMean_L AND (rAlm19_PasteHgtMean_PV >= (85.000 + 3.000)) THEN bAlm19_PasteHgtMean_L := FALSE; END_IF;
END_IF;

tonAlm19_PasteHgtMean_Deb(IN := (bAlm19_PasteHgtMean_HH OR bAlm19_PasteHgtMean_H OR bAlm19_PasteHgtMean_L OR bAlm19_PasteHgtMean_LL), PT := T#50MS);
IF tonAlm19_PasteHgtMean_Deb.Q THEN
    IF NOT bAlm19_PasteHgtMean_Active THEN bAlm19_PasteHgtMean_Acked := FALSE; END_IF;
    bAlm19_PasteHgtMean_Active := TRUE;
ELSIF NOT bAlm19_PasteHgtMean_HH AND NOT bAlm19_PasteHgtMean_H AND NOT bAlm19_PasteHgtMean_L AND NOT bAlm19_PasteHgtMean_LL AND bAlm19_PasteHgtMean_Acked THEN
    bAlm19_PasteHgtMean_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm19_PasteHgtMean_Active THEN bAlm19_PasteHgtMean_Acked := TRUE; END_IF;
tonAlm19_PasteHgtMean_Esc(IN := bAlm19_PasteHgtMean_Active AND NOT bAlm19_PasteHgtMean_Acked, PT := T#30000MS);
IF bAlm19_PasteHgtMean_Active THEN
    IF bAlm19_PasteHgtMean_HH OR bAlm19_PasteHgtMean_LL OR tonAlm19_PasteHgtMean_Esc.Q THEN
        iAlm19_PasteHgtMean_EffPrio := 1;
    ELSE
        iAlm19_PasteHgtMean_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm19_PasteHgtMean_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm19_PasteHgtMean_EffPrio;
    END_IF;
ELSE
    iAlm19_PasteHgtMean_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Solder Paste Mean X Registration [um] | Base Priority=2, HH=45.0, H=25.0, L=-25.0, LL=-45.0, DB=2.0 --- *)
IF rAlm20_PasteOffX_PV >= 45.000 THEN
    bAlm20_PasteOffX_HH := TRUE; bAlm20_PasteOffX_H := TRUE;
ELSIF rAlm20_PasteOffX_PV >= 25.000 THEN
    IF bAlm20_PasteOffX_HH AND (rAlm20_PasteOffX_PV <= (45.000 - 2.000)) THEN bAlm20_PasteOffX_HH := FALSE; END_IF;
    bAlm20_PasteOffX_H := TRUE;
ELSE
    IF bAlm20_PasteOffX_HH AND (rAlm20_PasteOffX_PV <= (45.000 - 2.000)) THEN bAlm20_PasteOffX_HH := FALSE; END_IF;
    IF bAlm20_PasteOffX_H AND (rAlm20_PasteOffX_PV <= (25.000 - 2.000)) THEN bAlm20_PasteOffX_H := FALSE; END_IF;
END_IF;

IF rAlm20_PasteOffX_PV <= -45.000 THEN
    bAlm20_PasteOffX_LL := TRUE; bAlm20_PasteOffX_L := TRUE;
ELSIF rAlm20_PasteOffX_PV <= -25.000 THEN
    IF bAlm20_PasteOffX_LL AND (rAlm20_PasteOffX_PV >= (-45.000 + 2.000)) THEN bAlm20_PasteOffX_LL := FALSE; END_IF;
    bAlm20_PasteOffX_L := TRUE;
ELSE
    IF bAlm20_PasteOffX_LL AND (rAlm20_PasteOffX_PV >= (-45.000 + 2.000)) THEN bAlm20_PasteOffX_LL := FALSE; END_IF;
    IF bAlm20_PasteOffX_L AND (rAlm20_PasteOffX_PV >= (-25.000 + 2.000)) THEN bAlm20_PasteOffX_L := FALSE; END_IF;
END_IF;

tonAlm20_PasteOffX_Deb(IN := (bAlm20_PasteOffX_HH OR bAlm20_PasteOffX_H OR bAlm20_PasteOffX_L OR bAlm20_PasteOffX_LL), PT := T#50MS);
IF tonAlm20_PasteOffX_Deb.Q THEN
    IF NOT bAlm20_PasteOffX_Active THEN bAlm20_PasteOffX_Acked := FALSE; END_IF;
    bAlm20_PasteOffX_Active := TRUE;
ELSIF NOT bAlm20_PasteOffX_HH AND NOT bAlm20_PasteOffX_H AND NOT bAlm20_PasteOffX_L AND NOT bAlm20_PasteOffX_LL AND bAlm20_PasteOffX_Acked THEN
    bAlm20_PasteOffX_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm20_PasteOffX_Active THEN bAlm20_PasteOffX_Acked := TRUE; END_IF;
tonAlm20_PasteOffX_Esc(IN := bAlm20_PasteOffX_Active AND NOT bAlm20_PasteOffX_Acked, PT := T#30000MS);
IF bAlm20_PasteOffX_Active THEN
    IF bAlm20_PasteOffX_HH OR bAlm20_PasteOffX_LL OR tonAlm20_PasteOffX_Esc.Q THEN
        iAlm20_PasteOffX_EffPrio := 1;
    ELSE
        iAlm20_PasteOffX_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm20_PasteOffX_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm20_PasteOffX_EffPrio;
    END_IF;
ELSE
    iAlm20_PasteOffX_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Solder Paste Mean Y Registration [um] | Base Priority=2, HH=45.0, H=25.0, L=-25.0, LL=-45.0, DB=2.0 --- *)
IF rAlm21_PasteOffY_PV >= 45.000 THEN
    bAlm21_PasteOffY_HH := TRUE; bAlm21_PasteOffY_H := TRUE;
ELSIF rAlm21_PasteOffY_PV >= 25.000 THEN
    IF bAlm21_PasteOffY_HH AND (rAlm21_PasteOffY_PV <= (45.000 - 2.000)) THEN bAlm21_PasteOffY_HH := FALSE; END_IF;
    bAlm21_PasteOffY_H := TRUE;
ELSE
    IF bAlm21_PasteOffY_HH AND (rAlm21_PasteOffY_PV <= (45.000 - 2.000)) THEN bAlm21_PasteOffY_HH := FALSE; END_IF;
    IF bAlm21_PasteOffY_H AND (rAlm21_PasteOffY_PV <= (25.000 - 2.000)) THEN bAlm21_PasteOffY_H := FALSE; END_IF;
END_IF;

IF rAlm21_PasteOffY_PV <= -45.000 THEN
    bAlm21_PasteOffY_LL := TRUE; bAlm21_PasteOffY_L := TRUE;
ELSIF rAlm21_PasteOffY_PV <= -25.000 THEN
    IF bAlm21_PasteOffY_LL AND (rAlm21_PasteOffY_PV >= (-45.000 + 2.000)) THEN bAlm21_PasteOffY_LL := FALSE; END_IF;
    bAlm21_PasteOffY_L := TRUE;
ELSE
    IF bAlm21_PasteOffY_LL AND (rAlm21_PasteOffY_PV >= (-45.000 + 2.000)) THEN bAlm21_PasteOffY_LL := FALSE; END_IF;
    IF bAlm21_PasteOffY_L AND (rAlm21_PasteOffY_PV >= (-25.000 + 2.000)) THEN bAlm21_PasteOffY_L := FALSE; END_IF;
END_IF;

tonAlm21_PasteOffY_Deb(IN := (bAlm21_PasteOffY_HH OR bAlm21_PasteOffY_H OR bAlm21_PasteOffY_L OR bAlm21_PasteOffY_LL), PT := T#50MS);
IF tonAlm21_PasteOffY_Deb.Q THEN
    IF NOT bAlm21_PasteOffY_Active THEN bAlm21_PasteOffY_Acked := FALSE; END_IF;
    bAlm21_PasteOffY_Active := TRUE;
ELSIF NOT bAlm21_PasteOffY_HH AND NOT bAlm21_PasteOffY_H AND NOT bAlm21_PasteOffY_L AND NOT bAlm21_PasteOffY_LL AND bAlm21_PasteOffY_Acked THEN
    bAlm21_PasteOffY_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm21_PasteOffY_Active THEN bAlm21_PasteOffY_Acked := TRUE; END_IF;
tonAlm21_PasteOffY_Esc(IN := bAlm21_PasteOffY_Active AND NOT bAlm21_PasteOffY_Acked, PT := T#30000MS);
IF bAlm21_PasteOffY_Active THEN
    IF bAlm21_PasteOffY_HH OR bAlm21_PasteOffY_LL OR tonAlm21_PasteOffY_Esc.Q THEN
        iAlm21_PasteOffY_EffPrio := 1;
    ELSE
        iAlm21_PasteOffY_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm21_PasteOffY_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm21_PasteOffY_EffPrio;
    END_IF;
ELSE
    iAlm21_PasteOffY_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Rolling 50-Panel Volume Cpk [cnt] | Base Priority=2, HH=9.9, H=9.5, L=1.33, LL=1.0, DB=0.05 --- *)
IF rAlm22_SpcCpkVol_PV >= 9.900 THEN
    bAlm22_SpcCpkVol_HH := TRUE; bAlm22_SpcCpkVol_H := TRUE;
ELSIF rAlm22_SpcCpkVol_PV >= 9.500 THEN
    IF bAlm22_SpcCpkVol_HH AND (rAlm22_SpcCpkVol_PV <= (9.900 - 0.050)) THEN bAlm22_SpcCpkVol_HH := FALSE; END_IF;
    bAlm22_SpcCpkVol_H := TRUE;
ELSE
    IF bAlm22_SpcCpkVol_HH AND (rAlm22_SpcCpkVol_PV <= (9.900 - 0.050)) THEN bAlm22_SpcCpkVol_HH := FALSE; END_IF;
    IF bAlm22_SpcCpkVol_H AND (rAlm22_SpcCpkVol_PV <= (9.500 - 0.050)) THEN bAlm22_SpcCpkVol_H := FALSE; END_IF;
END_IF;

IF rAlm22_SpcCpkVol_PV <= 1.000 THEN
    bAlm22_SpcCpkVol_LL := TRUE; bAlm22_SpcCpkVol_L := TRUE;
ELSIF rAlm22_SpcCpkVol_PV <= 1.330 THEN
    IF bAlm22_SpcCpkVol_LL AND (rAlm22_SpcCpkVol_PV >= (1.000 + 0.050)) THEN bAlm22_SpcCpkVol_LL := FALSE; END_IF;
    bAlm22_SpcCpkVol_L := TRUE;
ELSE
    IF bAlm22_SpcCpkVol_LL AND (rAlm22_SpcCpkVol_PV >= (1.000 + 0.050)) THEN bAlm22_SpcCpkVol_LL := FALSE; END_IF;
    IF bAlm22_SpcCpkVol_L AND (rAlm22_SpcCpkVol_PV >= (1.330 + 0.050)) THEN bAlm22_SpcCpkVol_L := FALSE; END_IF;
END_IF;

tonAlm22_SpcCpkVol_Deb(IN := (bAlm22_SpcCpkVol_HH OR bAlm22_SpcCpkVol_H OR bAlm22_SpcCpkVol_L OR bAlm22_SpcCpkVol_LL), PT := T#100MS);
IF tonAlm22_SpcCpkVol_Deb.Q THEN
    IF NOT bAlm22_SpcCpkVol_Active THEN bAlm22_SpcCpkVol_Acked := FALSE; END_IF;
    bAlm22_SpcCpkVol_Active := TRUE;
ELSIF NOT bAlm22_SpcCpkVol_HH AND NOT bAlm22_SpcCpkVol_H AND NOT bAlm22_SpcCpkVol_L AND NOT bAlm22_SpcCpkVol_LL AND bAlm22_SpcCpkVol_Acked THEN
    bAlm22_SpcCpkVol_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm22_SpcCpkVol_Active THEN bAlm22_SpcCpkVol_Acked := TRUE; END_IF;
tonAlm22_SpcCpkVol_Esc(IN := bAlm22_SpcCpkVol_Active AND NOT bAlm22_SpcCpkVol_Acked, PT := T#30000MS);
IF bAlm22_SpcCpkVol_Active THEN
    IF bAlm22_SpcCpkVol_HH OR bAlm22_SpcCpkVol_LL OR tonAlm22_SpcCpkVol_Esc.Q THEN
        iAlm22_SpcCpkVol_EffPrio := 1;
    ELSE
        iAlm22_SpcCpkVol_EffPrio := 2;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm22_SpcCpkVol_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm22_SpcCpkVol_EffPrio;
    END_IF;
ELSE
    iAlm22_SpcCpkVol_EffPrio := 2;
END_IF;

(* --- ISA-18.2 Alarm Channel: Printer Closed-Loop X Correction [um] | Base Priority=3, HH=120.0, H=85.0, L=-85.0, LL=-120.0, DB=5.0 --- *)
IF rAlm23_PrinterCorrX_PV >= 120.000 THEN
    bAlm23_PrinterCorrX_HH := TRUE; bAlm23_PrinterCorrX_H := TRUE;
ELSIF rAlm23_PrinterCorrX_PV >= 85.000 THEN
    IF bAlm23_PrinterCorrX_HH AND (rAlm23_PrinterCorrX_PV <= (120.000 - 5.000)) THEN bAlm23_PrinterCorrX_HH := FALSE; END_IF;
    bAlm23_PrinterCorrX_H := TRUE;
ELSE
    IF bAlm23_PrinterCorrX_HH AND (rAlm23_PrinterCorrX_PV <= (120.000 - 5.000)) THEN bAlm23_PrinterCorrX_HH := FALSE; END_IF;
    IF bAlm23_PrinterCorrX_H AND (rAlm23_PrinterCorrX_PV <= (85.000 - 5.000)) THEN bAlm23_PrinterCorrX_H := FALSE; END_IF;
END_IF;

IF rAlm23_PrinterCorrX_PV <= -120.000 THEN
    bAlm23_PrinterCorrX_LL := TRUE; bAlm23_PrinterCorrX_L := TRUE;
ELSIF rAlm23_PrinterCorrX_PV <= -85.000 THEN
    IF bAlm23_PrinterCorrX_LL AND (rAlm23_PrinterCorrX_PV >= (-120.000 + 5.000)) THEN bAlm23_PrinterCorrX_LL := FALSE; END_IF;
    bAlm23_PrinterCorrX_L := TRUE;
ELSE
    IF bAlm23_PrinterCorrX_LL AND (rAlm23_PrinterCorrX_PV >= (-120.000 + 5.000)) THEN bAlm23_PrinterCorrX_LL := FALSE; END_IF;
    IF bAlm23_PrinterCorrX_L AND (rAlm23_PrinterCorrX_PV >= (-85.000 + 5.000)) THEN bAlm23_PrinterCorrX_L := FALSE; END_IF;
END_IF;

tonAlm23_PrinterCorrX_Deb(IN := (bAlm23_PrinterCorrX_HH OR bAlm23_PrinterCorrX_H OR bAlm23_PrinterCorrX_L OR bAlm23_PrinterCorrX_LL), PT := T#200MS);
IF tonAlm23_PrinterCorrX_Deb.Q THEN
    IF NOT bAlm23_PrinterCorrX_Active THEN bAlm23_PrinterCorrX_Acked := FALSE; END_IF;
    bAlm23_PrinterCorrX_Active := TRUE;
ELSIF NOT bAlm23_PrinterCorrX_HH AND NOT bAlm23_PrinterCorrX_H AND NOT bAlm23_PrinterCorrX_L AND NOT bAlm23_PrinterCorrX_LL AND bAlm23_PrinterCorrX_Acked THEN
    bAlm23_PrinterCorrX_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm23_PrinterCorrX_Active THEN bAlm23_PrinterCorrX_Acked := TRUE; END_IF;
tonAlm23_PrinterCorrX_Esc(IN := bAlm23_PrinterCorrX_Active AND NOT bAlm23_PrinterCorrX_Acked, PT := T#30000MS);
IF bAlm23_PrinterCorrX_Active THEN
    IF bAlm23_PrinterCorrX_HH OR bAlm23_PrinterCorrX_LL OR tonAlm23_PrinterCorrX_Esc.Q THEN
        iAlm23_PrinterCorrX_EffPrio := 1;
    ELSE
        iAlm23_PrinterCorrX_EffPrio := 3;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm23_PrinterCorrX_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm23_PrinterCorrX_EffPrio;
    END_IF;
ELSE
    iAlm23_PrinterCorrX_EffPrio := 3;
END_IF;

(* --- ISA-18.2 Alarm Channel: CoaXPress CXP-12 Link Throughput [Gbps] | Base Priority=3, HH=52.0, H=50.0, L=38.0, LL=28.0, DB=1.0 --- *)
IF rAlm24_CxpBandwidth_PV >= 52.000 THEN
    bAlm24_CxpBandwidth_HH := TRUE; bAlm24_CxpBandwidth_H := TRUE;
ELSIF rAlm24_CxpBandwidth_PV >= 50.000 THEN
    IF bAlm24_CxpBandwidth_HH AND (rAlm24_CxpBandwidth_PV <= (52.000 - 1.000)) THEN bAlm24_CxpBandwidth_HH := FALSE; END_IF;
    bAlm24_CxpBandwidth_H := TRUE;
ELSE
    IF bAlm24_CxpBandwidth_HH AND (rAlm24_CxpBandwidth_PV <= (52.000 - 1.000)) THEN bAlm24_CxpBandwidth_HH := FALSE; END_IF;
    IF bAlm24_CxpBandwidth_H AND (rAlm24_CxpBandwidth_PV <= (50.000 - 1.000)) THEN bAlm24_CxpBandwidth_H := FALSE; END_IF;
END_IF;

IF rAlm24_CxpBandwidth_PV <= 28.000 THEN
    bAlm24_CxpBandwidth_LL := TRUE; bAlm24_CxpBandwidth_L := TRUE;
ELSIF rAlm24_CxpBandwidth_PV <= 38.000 THEN
    IF bAlm24_CxpBandwidth_LL AND (rAlm24_CxpBandwidth_PV >= (28.000 + 1.000)) THEN bAlm24_CxpBandwidth_LL := FALSE; END_IF;
    bAlm24_CxpBandwidth_L := TRUE;
ELSE
    IF bAlm24_CxpBandwidth_LL AND (rAlm24_CxpBandwidth_PV >= (28.000 + 1.000)) THEN bAlm24_CxpBandwidth_LL := FALSE; END_IF;
    IF bAlm24_CxpBandwidth_L AND (rAlm24_CxpBandwidth_PV >= (38.000 + 1.000)) THEN bAlm24_CxpBandwidth_L := FALSE; END_IF;
END_IF;

tonAlm24_CxpBandwidth_Deb(IN := (bAlm24_CxpBandwidth_HH OR bAlm24_CxpBandwidth_H OR bAlm24_CxpBandwidth_L OR bAlm24_CxpBandwidth_LL), PT := T#100MS);
IF tonAlm24_CxpBandwidth_Deb.Q THEN
    IF NOT bAlm24_CxpBandwidth_Active THEN bAlm24_CxpBandwidth_Acked := FALSE; END_IF;
    bAlm24_CxpBandwidth_Active := TRUE;
ELSIF NOT bAlm24_CxpBandwidth_HH AND NOT bAlm24_CxpBandwidth_H AND NOT bAlm24_CxpBandwidth_L AND NOT bAlm24_CxpBandwidth_LL AND bAlm24_CxpBandwidth_Acked THEN
    bAlm24_CxpBandwidth_Active := FALSE;
END_IF;
IF bAckAllAlarms AND bAlm24_CxpBandwidth_Active THEN bAlm24_CxpBandwidth_Acked := TRUE; END_IF;
tonAlm24_CxpBandwidth_Esc(IN := bAlm24_CxpBandwidth_Active AND NOT bAlm24_CxpBandwidth_Acked, PT := T#30000MS);
IF bAlm24_CxpBandwidth_Active THEN
    IF bAlm24_CxpBandwidth_HH OR bAlm24_CxpBandwidth_LL OR tonAlm24_CxpBandwidth_Esc.Q THEN
        iAlm24_CxpBandwidth_EffPrio := 1;
    ELSE
        iAlm24_CxpBandwidth_EffPrio := 3;
    END_IF;
    IF (iHighestAlarmPriority = 0) OR (iAlm24_CxpBandwidth_EffPrio < iHighestAlarmPriority) THEN
        iHighestAlarmPriority := iAlm24_CxpBandwidth_EffPrio;
    END_IF;
ELSE
    iAlm24_CxpBandwidth_EffPrio := 3;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS/SIF) DUAL-CHANNEL INTERLOCKS & STO EDM           *)
(* ==================================================================================================================== *)
bSif_ResetEdge := bSafety_ResetPB AND NOT bSif_ResetPrev;
bSif_ResetPrev := bSafety_ResetPB;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Emergency Stop Mushroom Loop (500 [ms] Discrepancy Window) --- *)
tonSif_EStop_Disc(IN := (bSafety_EStop_ChA XOR bSafety_EStop_ChB), PT := T#500MS);
IF tonSif_EStop_Disc.Q THEN
    bSif_EStop_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_EStop_ChA AND bSafety_EStop_ChB THEN
    bSif_EStop_DiscFault := FALSE;
END_IF;
bSif_EStop_Ok := bSafety_EStop_ChA AND bSafety_EStop_ChB AND NOT bSif_EStop_DiscFault;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Front Inspection Hood Solenoid Guard (500 [ms] Discrepancy Window) --- *)
tonSif_FrontGate_Disc(IN := (bSafety_FrontGate_ChA XOR bSafety_FrontGate_ChB), PT := T#500MS);
IF tonSif_FrontGate_Disc.Q THEN
    bSif_FrontGate_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_FrontGate_ChA AND bSafety_FrontGate_ChB THEN
    bSif_FrontGate_DiscFault := FALSE;
END_IF;
bSif_FrontGate_Ok := bSafety_FrontGate_ChA AND bSafety_FrontGate_ChB AND NOT bSif_FrontGate_DiscFault;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Rear Maintenance Door Solenoid Guard (500 [ms] Discrepancy Window) --- *)
tonSif_RearGate_Disc(IN := (bSafety_RearGate_ChA XOR bSafety_RearGate_ChB), PT := T#500MS);
IF tonSif_RearGate_Disc.Q THEN
    bSif_RearGate_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_RearGate_ChA AND bSafety_RearGate_ChB THEN
    bSif_RearGate_DiscFault := FALSE;
END_IF;
bSif_RearGate_Ok := bSafety_RearGate_ChA AND bSafety_RearGate_ChB AND NOT bSif_RearGate_DiscFault;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Class-1 DLP Optical Projector Cover (500 [ms] Discrepancy Window) --- *)
tonSif_LaserCover_Disc(IN := (bSafety_LaserCover_ChA XOR bSafety_LaserCover_ChB), PT := T#500MS);
IF tonSif_LaserCover_Disc.Q THEN
    bSif_LaserCover_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_LaserCover_ChA AND bSafety_LaserCover_ChB THEN
    bSif_LaserCover_DiscFault := FALSE;
END_IF;
bSif_LaserCover_Ok := bSafety_LaserCover_ChA AND bSafety_LaserCover_ChB AND NOT bSif_LaserCover_DiscFault;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Lane 1 Entry/Exit Muting Light Curtain (500 [ms] Discrepancy Window) --- *)
tonSif_L1Curtain_Disc(IN := (bSafety_L1Curtain_ChA XOR bSafety_L1Curtain_ChB), PT := T#500MS);
IF tonSif_L1Curtain_Disc.Q THEN
    bSif_L1Curtain_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_L1Curtain_ChA AND bSafety_L1Curtain_ChB THEN
    bSif_L1Curtain_DiscFault := FALSE;
END_IF;
bSif_L1Curtain_Ok := bSafety_L1Curtain_ChA AND bSafety_L1Curtain_ChB AND NOT bSif_L1Curtain_DiscFault;

(* --- Dual-Channel Cat 4 Cross-Monitoring: Lane 2 Entry/Exit Muting Light Curtain (500 [ms] Discrepancy Window) --- *)
tonSif_L2Curtain_Disc(IN := (bSafety_L2Curtain_ChA XOR bSafety_L2Curtain_ChB), PT := T#500MS);
IF tonSif_L2Curtain_Disc.Q THEN
    bSif_L2Curtain_DiscFault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_L2Curtain_ChA AND bSafety_L2Curtain_ChB THEN
    bSif_L2Curtain_DiscFault := FALSE;
END_IF;
bSif_L2Curtain_Ok := bSafety_L2Curtain_ChA AND bSafety_L2Curtain_ChB AND NOT bSif_L2Curtain_DiscFault;

(* --- External Device Monitoring (EDM) for Dual-Redundant STO Safety Contactors --- *)
(* When STO is disabled (bSafety_STO_EnableCmd=FALSE), EDM NC feedback must be TRUE within 150 [ms] *)
tonSif_EDM_Check(IN := (NOT bSafety_STO_EnableCmd AND NOT bSafety_EDM_ContactorFb) OR (bSafety_STO_EnableCmd AND bSafety_EDM_ContactorFb), PT := T#150MS);
IF tonSif_EDM_Check.Q THEN
    bSif_EDM_Fault := TRUE;
ELSIF bSif_ResetEdge AND bSafety_EDM_ContactorFb AND NOT bSafety_STO_EnableCmd THEN
    bSif_EDM_Fault := FALSE;
END_IF;

bSif_AllHealthy := bSif_EStop_Ok AND bSif_FrontGate_Ok AND bSif_RearGate_Ok AND bSif_LaserCover_Ok AND bSif_L1Curtain_Ok AND bSif_L2Curtain_Ok AND NOT bSif_EDM_Fault;
bSafety_InterlockTrip := NOT bSif_AllHealthy;

IF bSafety_InterlockTrip OR (iFsm_State = 14) OR (iFsm_State = 15) THEN
    bSafety_SafeStateActive := TRUE;
    bSafety_STO_EnableCmd := FALSE;
    bSafety_GuardLockCmd := FALSE;
ELSE
    bSafety_SafeStateActive := FALSE;
    bSafety_STO_EnableCmd := (iFsm_State = 1) OR (iFsm_State = 2) OR (iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 5) OR (iFsm_State = 7) OR (iFsm_State = 9) OR (iFsm_State = 12) OR (iFsm_State = 13);
    (* Solenoid safety guard locks energized whenever gantry is moving or DLP is active *)
    bSafety_GuardLockCmd := bSafety_STO_EnableCmd AND (ABS(rGantryX_VelAct_mm_s) > 0.5 OR ABS(rGantryY_VelAct_mm_s) > 0.5 OR bInspectionActive);
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: ROLLING 50-PANEL STATISTICAL PROCESS CONTROL (Cp, Cpk, WESTERN ELECTRIC RULES) & 32-BIT BIT-PACKED TELEMETRY *)
(* ==================================================================================================================== *)
(* Update circular 50-panel SPC buffers on rising edge of board inspection completion *)
IF (bL1_InspectionDone OR bL2_InspectionDone) AND NOT bSPC_TriggerPrev THEN
    arSPC_VolBuf_50[iSPC_WriteIdx] := rEst_PasteMeanVol_pct;
    arSPC_HgtBuf_50[iSPC_WriteIdx] := rEst_PasteMeanHgt_um;
    arSPC_OffXBuf_50[iSPC_WriteIdx] := rEst_PasteMeanOffX_um;
    arSPC_OffYBuf_50[iSPC_WriteIdx] := rEst_PasteMeanOffY_um;
    iSPC_WriteIdx := (iSPC_WriteIdx + 1) MOD 50;
    IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;
END_IF;
bSPC_TriggerPrev := bL1_InspectionDone OR bL2_InspectionDone;

(* Compute 50-Panel Mean & Sample Standard Deviation for Volume [%] and Height [um] *)
rTmpSum := 0.0; rTmpVal := 0.0;
FOR iLoopIdx := 0 TO 49 DO
    rTmpSum := rTmpSum + arSPC_VolBuf_50[iLoopIdx];
    rTmpVal := rTmpVal + arSPC_HgtBuf_50[iLoopIdx];
END_FOR;
rSPC_MeanVol_50_pct := rTmpSum / 50.0;
rSPC_MeanHgt_50_um := rTmpVal / 50.0;

rTmpSum := 0.0; rTmpVal := 0.0;
FOR iLoopIdx := 0 TO 49 DO
    rTmpSum := rTmpSum + ((arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct) * (arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct));
    rTmpVal := rTmpVal + ((arSPC_HgtBuf_50[iLoopIdx] - rSPC_MeanHgt_50_um) * (arSPC_HgtBuf_50[iLoopIdx] - rSPC_MeanHgt_50_um));
END_FOR;
rSPC_StdVol_50_pct := SQRT(rTmpSum / 49.0);
rSPC_StdHgt_50_um := SQRT(rTmpVal / 49.0);
IF rSPC_StdVol_50_pct < 0.25 THEN rSPC_StdVol_50_pct := 0.25; END_IF;
IF rSPC_StdHgt_50_um < 0.50 THEN rSPC_StdHgt_50_um := 0.50; END_IF;

(* Compute Cp and Cpk Capability Indices *)
rSPC_Cp_Volume := (rSPC_Vol_USL_pct - rSPC_Vol_LSL_pct) / (6.0 * rSPC_StdVol_50_pct);
rTmpSum := (rSPC_Vol_USL_pct - rSPC_MeanVol_50_pct) / (3.0 * rSPC_StdVol_50_pct);
rTmpVal := (rSPC_MeanVol_50_pct - rSPC_Vol_LSL_pct) / (3.0 * rSPC_StdVol_50_pct);
IF rTmpSum < rTmpVal THEN rSPC_Cpk_Volume := rTmpSum; ELSE rSPC_Cpk_Volume := rTmpVal; END_IF;

rTmpSum := (rSPC_Hgt_USL_um - rSPC_MeanHgt_50_um) / (3.0 * rSPC_StdHgt_50_um);
rTmpVal := (rSPC_MeanHgt_50_um - rSPC_Hgt_LSL_um) / (3.0 * rSPC_StdHgt_50_um);
IF rTmpSum < rTmpVal THEN rSPC_Cpk_Height := rTmpSum; ELSE rSPC_Cpk_Height := rTmpVal; END_IF;

(* Western Electric Rules 1, 2, 4 Evaluation over Rolling Window *)
iSPC_Beyond3Sigma := 0; iSPC_ZoneA2of3 := 0; iSPC_RunSameSide8 := 0;
FOR iLoopIdx := 0 TO 49 DO
    IF ABS(arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct) > (3.0 * rSPC_StdVol_50_pct) THEN
        iSPC_Beyond3Sigma := iSPC_Beyond3Sigma + 1;
    END_IF;
END_FOR;
FOR iLoopIdx := 0 TO 2 DO
    IF ABS(arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] - rSPC_MeanVol_50_pct) > (2.0 * rSPC_StdVol_50_pct) THEN
        iSPC_ZoneA2of3 := iSPC_ZoneA2of3 + 1;
    END_IF;
END_FOR;
FOR iLoopIdx := 0 TO 7 DO
    IF arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] > rSPC_MeanVol_50_pct THEN
        iSPC_RunSameSide8 := iSPC_RunSameSide8 + 1;
    ELSIF arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] < rSPC_MeanVol_50_pct THEN
        iSPC_RunSameSide8 := iSPC_RunSameSide8 - 1;
    END_IF;
END_FOR;
bSPC_OutOfControl := (iSPC_Beyond3Sigma > 0) OR (iSPC_ZoneA2of3 >= 2) OR (ABS(iSPC_RunSameSide8) >= 8);

(* --- 32-Bit Bit-Packed Industrial Telemetry Registers (dwStatusWord_0, dwStatusWord_1, dwAlarmWord_0/1, dwSafetyDiagWord) --- *)
dwTmpWord := DWORD#0;
IF bEnable THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF; (* Bit 0: Master PLC enable *)
IF bSystemReady THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF; (* Bit 1: Machine homed and ready *)
IF bInspectionActive THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF; (* Bit 2: Active 3D Moire inspection *)
IF bSafety_SafeStateActive THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF; (* Bit 3: Cat 4 PL e STO safe state active *)
IF bSafety_STO_EnableCmd THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF; (* Bit 4: Servo drive STO enabled *)
IF bSafety_GuardLockCmd THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF; (* Bit 5: Guard door solenoids locked *)
IF bDryRunMode THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF; (* Bit 6: Dry-run kinematics mode *)
IF bCalibMoireMode THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF; (* Bit 7: Golden artifact calibration mode *)
IF (iActiveLane = 1) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF; (* Bit 8: Lane 1 active under optical head *)
IF (iActiveLane = 2) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF; (* Bit 9: Lane 2 active under optical head *)
IF bL1_BoardStopSensor THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF; (* Bit 10: Lane 1 board at datum stop *)
IF bL2_BoardStopSensor THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF; (* Bit 11: Lane 2 board at datum stop *)
IF bL1_ClampLockedFb THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF; (* Bit 12: Lane 1 clamp locked *)
IF bL2_ClampLockedFb THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF; (* Bit 13: Lane 2 clamp locked *)
IF bL1_BoardPass THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF; (* Bit 14: Lane 1 last board PASS *)
IF bL2_BoardPass THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF; (* Bit 15: Lane 2 last board PASS *)
IF bL1_UpstreamReq THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF; (* Bit 16: Lane 1 SMEMA upstream request *)
IF bL2_UpstreamReq THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF; (* Bit 17: Lane 2 SMEMA upstream request *)
IF bL1_BoardAvailableOut THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF; (* Bit 18: Lane 1 SMEMA downstream available *)
IF bL2_BoardAvailableOut THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF; (* Bit 19: Lane 2 SMEMA downstream available *)
IF (iFsm_State = 4) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 20); END_IF; (* Bit 20: PackML EXECUTE active *)
IF (iFsm_State = 2) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 21); END_IF; (* Bit 21: PackML IDLE active *)
IF (iFsm_State = 8) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 22); END_IF; (* Bit 22: PackML HELD active *)
IF (iFsm_State = 11) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 23); END_IF; (* Bit 23: PackML SUSPENDED active *)
IF (iFsm_State = 15) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 24); END_IF; (* Bit 24: PackML ABORTED latched *)
IF bTMR_ZRef_Degraded1oo2 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 25); END_IF; (* Bit 25: TMR Z-Ref 1oo2 degraded *)
IF bTMR_Vac_Degraded1oo2 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 26); END_IF; (* Bit 26: TMR Vacuum 1oo2 degraded *)
IF bTMR_DlpFlux_Degraded1oo2 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 27); END_IF; (* Bit 27: TMR DLP Flux 1oo2 degraded *)
IF bTMR_ChamberTemp_Degraded1oo2 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 28); END_IF; (* Bit 28: TMR Chamber Temp 1oo2 degraded *)
IF bTMR_ZRef_AllFailed THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 29); END_IF; (* Bit 29: TMR Z-Ref total triad loss *)
IF bTMR_Vac_AllFailed THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 30); END_IF; (* Bit 30: TMR Vacuum total triad loss *)
IF bSPC_OutOfControl THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 31); END_IF; (* Bit 31: Western Electric SPC violation *)
dwStatusWord_0 := dwTmpWord;

dwTmpWord := DWORD#0;
IF bPrinter_Online THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF; (* Bit 0: Upstream SMT screen printer online *)
IF bPrinter_CorrValid THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF; (* Bit 1: Closed-loop printer correction valid *)
IF bCmd_PrinterTriggerWipe THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF; (* Bit 2: Printer automatic stencil wipe requested *)
IF bCmd_PrinterLineHold THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF; (* Bit 3: Printer consecutive defect line-hold *)
IF bCmd_DlpTriggerSeq THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF; (* Bit 4: 4-way DLP strobe trigger active *)
IF bCamera_FrameReady THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF; (* Bit 5: 25MP CoaXPress frame ready *)
IF (iCamera_DroppedFrames > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF; (* Bit 6: CXP-12 dropped frame detected *)
IF (rMoire_FringeContrast_pct >= 40.0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF; (* Bit 7: Moire fringe contrast healthy *)
IF (rEst_PcbWarpMax_um <= 550.0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF; (* Bit 8: PCB warpage within dynamic Z-range *)
IF (iDefect_BridgingCnt > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF; (* Bit 9: Solder bridging defect detected *)
IF (iDefect_InsufficientCnt > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF; (* Bit 10: Insufficient paste defect detected *)
IF (iDefect_ExcessCnt > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF; (* Bit 11: Excess paste defect detected *)
IF (iDefect_MissingCnt > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF; (* Bit 12: Missing paste deposit detected *)
IF (iDefect_ShiftCnt > 0) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF; (* Bit 13: Print registration XY shift detected *)
IF (rSPC_Cpk_Volume >= 1.33) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF; (* Bit 14: Paste volume Cpk >= 1.33 capable *)
IF (rSPC_Cpk_Height >= 1.33) THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF; (* Bit 15: Paste height Cpk >= 1.33 capable *)
dwStatusWord_1 := dwTmpWord;

(* Pack 24 ISA-18.2 Active Alarms into dwAlarmWord_0 [0..23] and Critical Flags into dwAlarmWord_1 *)
dwTmpWord := DWORD#0;
IF bAlm01_GantryXErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF bAlm02_GantryYErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF bAlm03_ZStageErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF bAlm04_PcbWarpMax_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF bAlm05_DlpFlux_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF;
IF bAlm06_DlpLedTempN_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF;
IF bAlm07_DlpLedTempE_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF;
IF bAlm08_DlpLedTempS_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF;
IF bAlm09_DlpLedTempW_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF bAlm10_CamTemp_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF bAlm11_CamFps_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF bAlm12_FringeContrast_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF bAlm13_VacPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF;
IF bAlm14_L1ClampPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
IF bAlm15_L2ClampPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF;
IF bAlm16_ChamberTemp_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF;
IF bAlm17_OptThermDrift_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF bAlm18_PasteVolMean_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
IF bAlm19_PasteHgtMean_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
IF bAlm20_PasteOffX_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF;
IF bAlm21_PasteOffY_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 20); END_IF;
IF bAlm22_SpcCpkVol_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 21); END_IF;
IF bAlm23_PrinterCorrX_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 22); END_IF;
IF bAlm24_CxpBandwidth_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 23); END_IF;
dwAlarmWord_0 := dwTmpWord;

dwTmpWord := DWORD#0;
IF (iAlm01_GantryXErr_EffPrio = 1) AND bAlm01_GantryXErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF (iAlm02_GantryYErr_EffPrio = 1) AND bAlm02_GantryYErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF (iAlm03_ZStageErr_EffPrio = 1) AND bAlm03_ZStageErr_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF (iAlm04_PcbWarpMax_EffPrio = 1) AND bAlm04_PcbWarpMax_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF (iAlm05_DlpFlux_EffPrio = 1) AND bAlm05_DlpFlux_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF;
IF (iAlm06_DlpLedTempN_EffPrio = 1) AND bAlm06_DlpLedTempN_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF;
IF (iAlm07_DlpLedTempE_EffPrio = 1) AND bAlm07_DlpLedTempE_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF;
IF (iAlm08_DlpLedTempS_EffPrio = 1) AND bAlm08_DlpLedTempS_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF;
IF (iAlm09_DlpLedTempW_EffPrio = 1) AND bAlm09_DlpLedTempW_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF (iAlm10_CamTemp_EffPrio = 1) AND bAlm10_CamTemp_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF (iAlm11_CamFps_EffPrio = 1) AND bAlm11_CamFps_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF (iAlm12_FringeContrast_EffPrio = 1) AND bAlm12_FringeContrast_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF (iAlm13_VacPress_EffPrio = 1) AND bAlm13_VacPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF;
IF (iAlm14_L1ClampPress_EffPrio = 1) AND bAlm14_L1ClampPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
IF (iAlm15_L2ClampPress_EffPrio = 1) AND bAlm15_L2ClampPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF;
IF (iAlm16_ChamberTemp_EffPrio = 1) AND bAlm16_ChamberTemp_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF;
IF (iAlm17_OptThermDrift_EffPrio = 1) AND bAlm17_OptThermDrift_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF (iAlm18_PasteVolMean_EffPrio = 1) AND bAlm18_PasteVolMean_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
IF (iAlm19_PasteHgtMean_EffPrio = 1) AND bAlm19_PasteHgtMean_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
IF (iAlm20_PasteOffX_EffPrio = 1) AND bAlm20_PasteOffX_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF;
IF (iAlm21_PasteOffY_EffPrio = 1) AND bAlm21_PasteOffY_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 20); END_IF;
IF (iAlm22_SpcCpkVol_EffPrio = 1) AND bAlm22_SpcCpkVol_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 21); END_IF;
IF (iAlm23_PrinterCorrX_EffPrio = 1) AND bAlm23_PrinterCorrX_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 22); END_IF;
IF (iAlm24_CxpBandwidth_EffPrio = 1) AND bAlm24_CxpBandwidth_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 23); END_IF;
dwAlarmWord_1 := dwTmpWord;

(* Pack ISO 13849-1 Cat 4 PL e Safety Diagnostics into dwSafetyDiagWord *)
dwTmpWord := DWORD#0;
IF bSif_EStop_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF bSif_FrontGate_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF bSif_RearGate_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF bSif_LaserCover_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF bSif_L1Curtain_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF;
IF bSif_L2Curtain_Ok THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF;
IF bSif_AllHealthy THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF;
IF bSafety_STO_EnableCmd THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF;
IF bSif_EStop_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF bSif_FrontGate_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF bSif_RearGate_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF bSif_LaserCover_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF bSif_L1Curtain_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF;
IF bSif_L2Curtain_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
IF bSif_EDM_Fault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF;
IF bSafety_InterlockTrip THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF;
dwSafetyDiagWord := dwTmpWord;

END_FUNCTION_BLOCK