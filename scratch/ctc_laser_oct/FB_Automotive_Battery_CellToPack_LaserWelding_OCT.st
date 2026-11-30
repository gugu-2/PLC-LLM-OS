FUNCTION_BLOCK FB_Automotive_Battery_CellToPack_LaserWelding_OCT
(* ============================================================================ *)
(* LUMINA V7 PRINCIPAL AUTOMATION FELLOW - CYBER-PHYSICAL SYSTEMS ARCHITECTURE  *)
(* Asset      : EV Battery Cell-to-Pack (CTP) High-Speed Laser Busbar Welding  *)
(*              Cell with Coaxial Optical Coherence Tomography (OCT) Profiler   *)
(* Laser      : 8.0 kW Multi-Beam Core/Ring Fiber Laser (1070 nm Wavelength)    *)
(* Metrology  : Real-Time Coaxial OCT Keyhole Capillary Depth (< 10 um res.)    *)
(*              Multi-Channel Coaxial Melt Pool High-Speed Pyrometer            *)
(* Fixture    : Pneumatic Individual Cell Terminal Clamp w/ 2oo3 TMR LVDT Voting *)
(* Scanner    : High-Speed 3-Axis Galvanometer Vector + Wobble Interpolation    *)
(* Safety     : ISO 13849-1 Category 4 PL e Laser Enclosure & Shutter Interlocks*)
(* Standard   : IEC 61131-3 Ed.3 Structured Text / OMAC PackML / ANSI/ISA-18.2 *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Supervisory PackML & Production Cell Commands --- *)
    bCmdStart                   : BOOL;     (* PackML Start production cycle command [-] *)
    bCmdStop                    : BOOL;     (* PackML Controlled Stop command [-] *)
    bCmdHold                    : BOOL;     (* PackML Hold cycle command [-] *)
    bCmdUnhold                  : BOOL;     (* PackML Unhold / resume command [-] *)
    bCmdSuspend                 : BOOL;     (* PackML Suspend upstream/downstream wait [-] *)
    bCmdUnsuspend               : BOOL;     (* PackML Unsuspend command [-] *)
    bCmdReset                   : BOOL;     (* PackML Reset from Stopped/Complete [-] *)
    bCmdAbort                   : BOOL;     (* PackML Immediate Abort command [-] *)
    bCmdClear                   : BOOL;     (* PackML Clear faulted Aborted state [-] *)
    bCmdAlarmAck                : BOOL;     (* ISA-18.2 Operator Alarm Acknowledge [-] *)
    bCmdManualMode              : BOOL;     (* Select Manual maintenance mode [-] *)
    bCmdDryRunMode              : BOOL;     (* Select Dry-Run laser-off verification mode [-] *)
    bPackFixturePresent         : BOOL;     (* CTP battery pack carrier seated sensor [-] *)
    bPackBarcodeValid           : BOOL;     (* MES Battery Pack VIN/Serial validated [-] *)
    iRecipeWeldScheduleID       : INT;      (* Selected busbar material/thickness recipe [1..16] *)
    iTargetCellTabCount         : INT;      (* Total busbar weld tabs per CTP module [1..48] *)
    rSampleTime_ms              : REAL;     (* Deterministic PLC cyclic task scan period [ms] *)

    (* --- 8 kW Multi-Beam Fiber Laser (1070 nm) Process Feedback --- *)
    rLaserCorePowerFb_kW        : REAL;     (* Core fiber beam measured optical power [kW] *)
    rLaserRingPowerFb_kW        : REAL;     (* Ring fiber beam measured optical power [kW] *)
    rLaserBackRefl_W            : REAL;     (* 1070 nm optical back-reflection power [W] *)
    rLaserChillerFlow_Lmin      : REAL;     (* Laser resonator DI water coolant flow [L/min] *)
    rLaserChillerTemp_degC      : REAL;     (* Laser resonator coolant supply temp [deg C] *)
    rLaserCollimatorTemp_degC   : REAL;     (* Processing head collimator optic temp [deg C] *)
    rCoverGlassTemp_degC        : REAL;     (* Protective cover-glass thermal sensor [deg C] *)
    rCoverGlassScatter_pct      : REAL;     (* Cover-glass spatter scatter attenuation [%] *)
    bLaserReady                 : BOOL;     (* Fiber laser controller ready status [-] *)
    bLaserEmissionActive        : BOOL;     (* Fiber laser optical emission active flag [-] *)

    (* --- Real-Time Coaxial OCT Keyhole Depth Profiler (< 10 um) TMR Triad --- *)
    rOCT_KeyholeDepthChA_um     : REAL;     (* OCT keyhole capillary depth Channel A [um] *)
    rOCT_KeyholeDepthChB_um     : REAL;     (* OCT keyhole capillary depth Channel B [um] *)
    rOCT_KeyholeDepthChC_um     : REAL;     (* OCT keyhole capillary depth Channel C [um] *)
    rOCT_SignalNoiseRatio_dB    : REAL;     (* OCT interferometric SNR quality metric [dB] *)
    rOCT_SurfaceHeight_um       : REAL;     (* OCT pre-weld busbar top surface Z-height [um] *)
    rOCT_TerminalGap_um         : REAL;     (* Measured busbar-to-cell-terminal air gap [um] *)
    bOCT_ScannerSynced          : BOOL;     (* OCT galvo sample-arm phase lock valid [-] *)

    (* --- Multi-Channel Coaxial Melt Pool High-Speed Pyrometer TMR Triad --- *)
    rPyro_MeltTempChA_degC      : REAL;     (* Coaxial IR melt pool pyrometer Ch A [deg C] *)
    rPyro_MeltTempChB_degC      : REAL;     (* Coaxial IR melt pool pyrometer Ch B [deg C] *)
    rPyro_MeltTempChC_degC      : REAL;     (* Coaxial IR melt pool pyrometer Ch C [deg C] *)
    rPyro_PlasmaEmission_V      : REAL;     (* 400-550 nm plasma plume photodiode [V] *)
    rPyro_SpatterEvents_Hz      : REAL;     (* High-speed spatter ejection event rate [Hz] *)

    (* --- Pneumatic Cell Terminal Clamping Fixture 2oo3 TMR LVDT & Pressure --- *)
    rClamp_ForceChA_kN          : REAL;     (* Cell terminal clamp LVDT force Ch A [kN] *)
    rClamp_ForceChB_kN          : REAL;     (* Cell terminal clamp LVDT force Ch B [kN] *)
    rClamp_ForceChC_kN          : REAL;     (* Cell terminal clamp LVDT force Ch C [kN] *)
    rClamp_PressChA_bar         : REAL;     (* Pneumatic manifold clamping pressure Ch A [bar] *)
    rClamp_PressChB_bar         : REAL;     (* Pneumatic manifold clamping pressure Ch B [bar] *)
    rClamp_PressChC_bar         : REAL;     (* Pneumatic manifold clamping pressure Ch C [bar] *)
    rShieldGas_FlowFb_Lmin      : REAL;     (* Coaxial Argon/N2 cross-jet & shield flow [L/min] *)
    rShieldGas_SupplyPress_bar  : REAL;     (* Shielding gas header supply pressure [bar] *)

    (* --- High-Speed 3-Axis Galvanometer Scanner Encoders --- *)
    rGalvo_PosX_mm              : REAL;     (* Galvo X-mirror optical field position [mm] *)
    rGalvo_PosY_mm              : REAL;     (* Galvo Y-mirror optical field position [mm] *)
    rGalvo_FocusZ_mm            : REAL;     (* Dynamic Z-focus vario-scan lens pos [mm] *)
    rGalvo_MirrorTemp_degC      : REAL;     (* Galvo servo coil housing temperature [deg C] *)
    bGalvo_ServoReady           : BOOL;     (* Galvo XY2-100 / SL2-100 bus synchronized [-] *)

    (* --- Process Target References & MPC Tuning Inputs --- *)
    rTargetKeyholeDepth_um      : REAL;     (* Desired busbar penetration keyhole depth [um] *)
    rTargetMeltTemp_degC        : REAL;     (* Desired melt pool equilibrium temperature [deg C] *)
    rTargetClampForce_kN        : REAL;     (* Desired terminal pneumatic clamp force [kN] *)
    rNominalScanVel_mm_s        : REAL;     (* Nominal galvo vector welding velocity [mm/s] *)
    rWobbleFreqSetpoint_Hz      : REAL;     (* Beam oscillation wobble frequency [Hz] *)
    rWobbleAmpSetpoint_um       : REAL;     (* Beam oscillation wobble radius amplitude [um] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Laser Safety Interlocks --- *)
    bSafe_EStopChA              : BOOL;     (* Dual-channel E-Stop contact A (TRUE=Healthy) [-] *)
    bSafe_EStopChB              : BOOL;     (* Dual-channel E-Stop contact B (TRUE=Healthy) [-] *)
    bSafe_EnclosureDoorChA      : BOOL;     (* Laser-tight cell door interlock OSSD A [-] *)
    bSafe_EnclosureDoorChB      : BOOL;     (* Laser-tight cell door interlock OSSD B [-] *)
    bSafe_ShutterClosedFbChA    : BOOL;     (* Mechanical safety beam shutter closed Ch A [-] *)
    bSafe_ShutterClosedFbChB    : BOOL;     (* Mechanical safety beam shutter closed Ch B [-] *)
    bSafe_ContactorEDM_ChA      : BOOL;     (* Laser HV/interlock contactor EDM feedback A [-] *)
    bSafe_ContactorEDM_ChB      : BOOL;     (* Laser HV/interlock contactor EDM feedback B [-] *)
    rSafe_FumeExtract_dP_Pa     : REAL;     (* Laser plume HEPA extraction differential [Pa] *)
    bSafe_PerimeterLightCurtain : BOOL;     (* Pack conveyor load/unload light curtain [-] *)
    bSafe_SafetyRelayResetPulse : BOOL;     (* Hardware safety relay monitored reset pulse [-] *)
END_VAR

VAR_OUTPUT
    (* --- Fiber Laser & Optical Head Actuation Commands --- *)
    rCmdLaserCorePower_kW       : REAL;     (* MPC optimal core beam power setpoint [kW] *)
    rCmdLaserRingPower_kW       : REAL;     (* MPC optimal ring beam power setpoint [kW] *)
    rCmdLaserCoreDuty_pct       : REAL;     (* Core laser analog/EtherCAT modulation [%] *)
    rCmdLaserRingDuty_pct       : REAL;     (* Ring laser analog/EtherCAT modulation [%] *)
    bCmdLaserEmissionEnable     : BOOL;     (* Hardware laser emission gate command [-] *)
    bCmdSafetyShutterOpen       : BOOL;     (* Dual-channel safety beam shutter open cmd [-] *)

    (* --- High-Speed Galvanometer Vector & Wobble Commands --- *)
    rCmdGalvo_PosX_mm           : REAL;     (* Interpolated galvo X trajectory setpoint [mm] *)
    rCmdGalvo_PosY_mm           : REAL;     (* Interpolated galvo Y trajectory setpoint [mm] *)
    rCmdGalvo_FocusZ_mm         : REAL;     (* Thermal drift compensated Z focus cmd [mm] *)
    rCmdGalvo_ScanVel_mm_s      : REAL;     (* MPC optimal seam travel velocity [mm/s] *)
    rCmdGalvo_WobbleFreq_Hz     : REAL;     (* Active wobble oscillation frequency [Hz] *)
    rCmdGalvo_WobbleAmp_um      : REAL;     (* Active wobble oscillation amplitude [um] *)

    (* --- Pneumatic Fixture & Assist Shielding Gas Actuation --- *)
    rCmdClamp_PropPress_bar     : REAL;     (* Proportional pressure regulator setpoint [bar] *)
    rCmdClamp_ValveDuty_pct     : REAL;     (* Proportional valve PWM/analog output [%] *)
    bCmdClamp_EngageSolenoid    : BOOL;     (* Dual-acting cell clamp engage solenoid [-] *)
    rCmdShieldGas_Flow_Lmin     : REAL;     (* Coaxial shielding gas MFC setpoint [L/min] *)

    (* --- Cyber-Physical Estimator & Quality Telemetry Outputs --- *)
    rEstKeyholeDepth_um         : REAL;     (* Luenberger fused keyhole penetration [um] *)
    rEstMeltPoolTemp_degC       : REAL;     (* Luenberger fused melt pool temp [deg C] *)
    rEstTerminalGap_um          : REAL;     (* Estimated residual busbar-terminal gap [um] *)
    rVotedClampForce_kN         : REAL;     (* 2oo3 TMR voted terminal clamp force [kN] *)
    rVotedClampPress_bar        : REAL;     (* 2oo3 TMR voted clamp supply pressure [bar] *)
    rWeldLineEnergy_J_mm        : REAL;     (* Instantaneous linear weld energy [J/mm] *)
    rTotalSeamEnergy_J          : REAL;     (* Integrated optical weld energy on tab [J] *)
    rWeldQualityScore_pct       : REAL;     (* Composite OCT/pyrometer weld score [%] *)

    (* --- PackML FSM, Safety, ISA-18.2 Alarms & SPC Outputs --- *)
    iPackML_State               : INT;      (* Current OMAC PackML state [0..17] *)
    iPackML_SubState            : INT;      (* Execute sub-stage index [0..10] *)
    iCurrentCellTabIdx          : INT;      (* Active CTP busbar tab index [1..48] *)
    bSafetyInterlockHealthy     : BOOL;     (* Cat 4 PL e aggregate safety permit [-] *)
    bSafeContactorEnableOut     : BOOL;     (* Redundant safety contactor coil output [-] *)
    bAlarmActiveCritical        : BOOL;     (* ISA-18.2 Priority 1 critical alarm active [-] *)
    bAlarmActiveAny             : BOOL;     (* ISA-18.2 Any unacknowledged/active alarm [-] *)
    iHighestAlarmPriority       : INT;      (* Highest active ISA-18.2 priority [0..4] *)
    rMPC_CostObjective          : REAL;     (* Receding horizon MPC quadratic cost J [-] *)
    rSPC_Depth_Cpk              : REAL;     (* Rolling 50-pack OCT depth process Cpk [-] *)
    rSPC_ClampForce_Cpk         : REAL;     (* Rolling 50-pack clamp force process Cpk [-] *)
    rCycleTime_ms               : REAL;     (* Total pack busbar welding cycle time [ms] *)
    dwStatusRegister0           : DWORD;    (* 32-bit PackML/Motion/Laser status word [-] *)
    dwStatusRegister1           : DWORD;    (* 32-bit TMR/Observer/MPC health word [-] *)
    dwAlarmRegister0            : DWORD;    (* 32-bit ISA-18.2 alarm bitfield word 0 [-] *)
    dwAlarmRegister1            : DWORD;    (* 32-bit ISA-18.2 alarm bitfield word 1 [-] *)
    dwSafetyDiagRegister        : DWORD;    (* 32-bit Cat 4 PL e safety diagnostics [-] *)
END_VAR

VAR
    (* --- Timing & Scan Normalization --- *)
    rDt_s                       : REAL := 0.001;  (* Normalized scan step dt [s] *)
    rScanClock_s                : REAL := 0.0;    (* Cumulative monotonic cell clock [s] *)
    bFirstScanInit              : BOOL := TRUE;   (* First-scan matrix initialization latch [-] *)

    (* ======================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & DISCREPANCY STRUCTURES     *)
    (* 4 Sensor Triads: 1=ClampForce[kN], 2=OCT_Depth[um], 3=Pyro[degC], 4=Bar  *)
    (* ======================================================================== *)
    (* Triad 1: Pneumatic Cell Terminal Clamping Force LVDT [kN] *)
    rTMR1_ValOut                : REAL := 0.0;    (* Voted output [kN] *)
    rTMR1_LastGood              : REAL := 1.25;   (* Bumpless last valid force [kN] *)
    rTMR1_DeltaAB               : REAL := 0.0;    (* |ChA - ChB| discrepancy [kN] *)
    rTMR1_DeltaBC               : REAL := 0.0;    (* |ChB - ChC| discrepancy [kN] *)
    rTMR1_DeltaCA               : REAL := 0.0;    (* |ChC - ChA| discrepancy [kN] *)
    rTMR1_DiscrepLimit          : REAL := 0.12;   (* Max allowable LVDT deviation [kN] *)
    rTMR1_TimerAB_ms            : REAL := 0.0;    (* Discrepancy debounce timer AB [ms] *)
    rTMR1_TimerBC_ms            : REAL := 0.0;    (* Discrepancy debounce timer BC [ms] *)
    rTMR1_TimerCA_ms            : REAL := 0.0;    (* Discrepancy debounce timer CA [ms] *)
    rTMR1_PrevA                 : REAL := 0.0;    (* Previous ChA for freeze check [kN] *)
    rTMR1_PrevB                 : REAL := 0.0;    (* Previous ChB for freeze check [kN] *)
    rTMR1_PrevC                 : REAL := 0.0;    (* Previous ChC for freeze check [kN] *)
    rTMR1_FreezeTimerA_ms       : REAL := 0.0;    (* ChA signal freeze dwell [ms] *)
    rTMR1_FreezeTimerB_ms       : REAL := 0.0;    (* ChB signal freeze dwell [ms] *)
    rTMR1_FreezeTimerC_ms       : REAL := 0.0;    (* ChC signal freeze dwell [ms] *)
    bTMR1_FaultChA              : BOOL := FALSE;  (* ChA health fault latch [-] *)
    bTMR1_FaultChB              : BOOL := FALSE;  (* ChB health fault latch [-] *)
    bTMR1_FaultChC              : BOOL := FALSE;  (* ChC health fault latch [-] *)
    iTMR1_VoteMode              : INT  := 3;      (* 3=2oo3, 2=1oo2, 1=1oo1, 0=FailSafe [-] *)
    rTMR1_HealthScore_pct       : REAL := 100.0;  (* Triad 1 redundancy confidence [%] *)

    (* Triad 2: Coaxial OCT Keyhole Depth Profiler (<10 um) [um] *)
    rTMR2_ValOut                : REAL := 0.0;    (* Voted keyhole depth [um] *)
    rTMR2_LastGood              : REAL := 0.0;    (* Bumpless last valid depth [um] *)
    rTMR2_DeltaAB               : REAL := 0.0;    (* |ChA - ChB| OCT discrepancy [um] *)
    rTMR2_DeltaBC               : REAL := 0.0;    (* |ChB - ChC| OCT discrepancy [um] *)
    rTMR2_DeltaCA               : REAL := 0.0;    (* |ChC - ChA| OCT discrepancy [um] *)
    rTMR2_DiscrepLimit          : REAL := 35.0;   (* Max OCT inter-channel deviation [um] *)
    rTMR2_TimerAB_ms            : REAL := 0.0;    (* OCT discrepancy dwell AB [ms] *)
    rTMR2_TimerBC_ms            : REAL := 0.0;    (* OCT discrepancy dwell BC [ms] *)
    rTMR2_TimerCA_ms            : REAL := 0.0;    (* OCT discrepancy dwell CA [ms] *)
    rTMR2_PrevA                 : REAL := 0.0;    (* Previous OCT ChA [um] *)
    rTMR2_PrevB                 : REAL := 0.0;    (* Previous OCT ChB [um] *)
    rTMR2_PrevC                 : REAL := 0.0;    (* Previous OCT ChC [um] *)
    rTMR2_FreezeTimerA_ms       : REAL := 0.0;    (* OCT ChA freeze dwell [ms] *)
    rTMR2_FreezeTimerB_ms       : REAL := 0.0;    (* OCT ChB freeze dwell [ms] *)
    rTMR2_FreezeTimerC_ms       : REAL := 0.0;    (* OCT ChC freeze dwell [ms] *)
    bTMR2_FaultChA              : BOOL := FALSE;  (* OCT ChA fault flag [-] *)
    bTMR2_FaultChB              : BOOL := FALSE;  (* OCT ChB fault flag [-] *)
    bTMR2_FaultChC              : BOOL := FALSE;  (* OCT ChC fault flag [-] *)
    iTMR2_VoteMode              : INT  := 3;      (* 3=2oo3, 2=1oo2, 1=1oo1, 0=FailSafe [-] *)
    rTMR2_HealthScore_pct       : REAL := 100.0;  (* Triad 2 redundancy confidence [%] *)

    (* Triad 3: Coaxial Melt Pool High-Speed IR Pyrometer [deg C] *)
    rTMR3_ValOut                : REAL := 25.0;   (* Voted melt pool temp [deg C] *)
    rTMR3_LastGood              : REAL := 25.0;   (* Bumpless last valid temp [deg C] *)
    rTMR3_DeltaAB               : REAL := 0.0;    (* |ChA - ChB| pyrometer delta [deg C] *)
    rTMR3_DeltaBC               : REAL := 0.0;    (* |ChB - ChC| pyrometer delta [deg C] *)
    rTMR3_DeltaCA               : REAL := 0.0;    (* |ChC - ChA| pyrometer delta [deg C] *)
    rTMR3_DiscrepLimit          : REAL := 85.0;   (* Max pyrometer channel spread [deg C] *)
    rTMR3_TimerAB_ms            : REAL := 0.0;    (* Pyrometer discrepancy dwell AB [ms] *)
    rTMR3_TimerBC_ms            : REAL := 0.0;    (* Pyrometer discrepancy dwell BC [ms] *)
    rTMR3_TimerCA_ms            : REAL := 0.0;    (* Pyrometer discrepancy dwell CA [ms] *)
    rTMR3_PrevA                 : REAL := 25.0;   (* Previous Pyrometer ChA [deg C] *)
    rTMR3_PrevB                 : REAL := 25.0;   (* Previous Pyrometer ChB [deg C] *)
    rTMR3_PrevC                 : REAL := 25.0;   (* Previous Pyrometer ChC [deg C] *)
    rTMR3_FreezeTimerA_ms       : REAL := 0.0;    (* Pyrometer ChA freeze dwell [ms] *)
    rTMR3_FreezeTimerB_ms       : REAL := 0.0;    (* Pyrometer ChB freeze dwell [ms] *)
    rTMR3_FreezeTimerC_ms       : REAL := 0.0;    (* Pyrometer ChC freeze dwell [ms] *)
    bTMR3_FaultChA              : BOOL := FALSE;  (* Pyrometer ChA fault flag [-] *)
    bTMR3_FaultChB              : BOOL := FALSE;  (* Pyrometer ChB fault flag [-] *)
    bTMR3_FaultChC              : BOOL := FALSE;  (* Pyrometer ChC fault flag [-] *)
    iTMR3_VoteMode              : INT  := 3;      (* 3=2oo3, 2=1oo2, 1=1oo1, 0=FailSafe [-] *)
    rTMR3_HealthScore_pct       : REAL := 100.0;  (* Triad 3 redundancy confidence [%] *)

    (* Triad 4: Pneumatic Clamping Manifold Pressure [bar] *)
    rTMR4_ValOut                : REAL := 0.0;    (* Voted pneumatic pressure [bar] *)
    rTMR4_LastGood              : REAL := 6.0;    (* Bumpless last valid pressure [bar] *)
    rTMR4_DeltaAB               : REAL := 0.0;    (* |ChA - ChB| pressure delta [bar] *)
    rTMR4_DeltaBC               : REAL := 0.0;    (* |ChB - ChC| pressure delta [bar] *)
    rTMR4_DeltaCA               : REAL := 0.0;    (* |ChC - ChA| pressure delta [bar] *)
    rTMR4_DiscrepLimit          : REAL := 0.35;   (* Max pressure channel deviation [bar] *)
    rTMR4_TimerAB_ms            : REAL := 0.0;    (* Pressure discrepancy dwell AB [ms] *)
    rTMR4_TimerBC_ms            : REAL := 0.0;    (* Pressure discrepancy dwell BC [ms] *)
    rTMR4_TimerCA_ms            : REAL := 0.0;    (* Pressure discrepancy dwell CA [ms] *)
    rTMR4_PrevA                 : REAL := 0.0;    (* Previous Pressure ChA [bar] *)
    rTMR4_PrevB                 : REAL := 0.0;    (* Previous Pressure ChB [bar] *)
    rTMR4_PrevC                 : REAL := 0.0;    (* Previous Pressure ChC [bar] *)
    rTMR4_FreezeTimerA_ms       : REAL := 0.0;    (* Pressure ChA freeze dwell [ms] *)
    rTMR4_FreezeTimerB_ms       : REAL := 0.0;    (* Pressure ChB freeze dwell [ms] *)
    rTMR4_FreezeTimerC_ms       : REAL := 0.0;    (* Pressure ChC freeze dwell [ms] *)
    bTMR4_FaultChA              : BOOL := FALSE;  (* Pressure ChA fault flag [-] *)
    bTMR4_FaultChB              : BOOL := FALSE;  (* Pressure ChB fault flag [-] *)
    bTMR4_FaultChC              : BOOL := FALSE;  (* Pressure ChC fault flag [-] *)
    iTMR4_VoteMode              : INT  := 3;      (* 3=2oo3, 2=1oo2, 1=1oo1, 0=FailSafe [-] *)
    rTMR4_HealthScore_pct       : REAL := 100.0;  (* Triad 4 redundancy confidence [%] *)
    rTMR_DegradeBlendAlpha      : REAL := 0.15;   (* Bumpless degradation slew filter [-] *)

    (* ======================================================================== *)
    (* 8x8 DISCRETE STATE-SPACE CYBER-PHYSICAL MODEL & LUENBERGER OBSERVER      *)
    (* States x[1..8]:                                                          *)
    (*   x[1]: Keyhole Vapor Capillary Depth [um]                               *)
    (*   x[2]: Melt Pool Surface Temperature [deg C]                            *)
    (*   x[3]: Core Beam Absorbed Energy Density [J/mm^2]                       *)
    (*   x[4]: Ring Beam Pre-Heating Thermal Field [deg C]                      *)
    (*   x[5]: Metal Vapor Plasma Plume Attenuation [%]                         *)
    (*   x[6]: Residual Busbar-to-Terminal Air Gap [um]                         *)
    (*   x[7]: Effective Pneumatic Clamp Force [kN]                             *)
    (*   x[8]: Cover-Glass Thermal Lensing Z-Focus Drift [um]                   *)
    (* Inputs u[1..4]: CorePower[kW], RingPower[kW], ScanVel[mm/s], Clamp[bar]  *)
    (* Outputs y[1..4]: OCT_Depth[um], PyroTemp[degC], ClampForce[kN], ZDrift   *)
    (* ======================================================================== *)
    rX_State_1                 : REAL := 0.0;    (* State vector x[1] *)
    rX_Next_1                  : REAL := 0.0;    (* Propagated state x_next[1] *)
    rAx_Term_1                 : REAL := 0.0;    (* Matrix product (A*x)[1] *)
    rBu_Term_1                 : REAL := 0.0;    (* Matrix product (B*u)[1] *)
    rLe_Term_1                 : REAL := 0.0;    (* Observer correction (L*e)[1] *)
    rX_State_2                 : REAL := 0.0;    (* State vector x[2] *)
    rX_Next_2                  : REAL := 0.0;    (* Propagated state x_next[2] *)
    rAx_Term_2                 : REAL := 0.0;    (* Matrix product (A*x)[2] *)
    rBu_Term_2                 : REAL := 0.0;    (* Matrix product (B*u)[2] *)
    rLe_Term_2                 : REAL := 0.0;    (* Observer correction (L*e)[2] *)
    rX_State_3                 : REAL := 0.0;    (* State vector x[3] *)
    rX_Next_3                  : REAL := 0.0;    (* Propagated state x_next[3] *)
    rAx_Term_3                 : REAL := 0.0;    (* Matrix product (A*x)[3] *)
    rBu_Term_3                 : REAL := 0.0;    (* Matrix product (B*u)[3] *)
    rLe_Term_3                 : REAL := 0.0;    (* Observer correction (L*e)[3] *)
    rX_State_4                 : REAL := 0.0;    (* State vector x[4] *)
    rX_Next_4                  : REAL := 0.0;    (* Propagated state x_next[4] *)
    rAx_Term_4                 : REAL := 0.0;    (* Matrix product (A*x)[4] *)
    rBu_Term_4                 : REAL := 0.0;    (* Matrix product (B*u)[4] *)
    rLe_Term_4                 : REAL := 0.0;    (* Observer correction (L*e)[4] *)
    rX_State_5                 : REAL := 0.0;    (* State vector x[5] *)
    rX_Next_5                  : REAL := 0.0;    (* Propagated state x_next[5] *)
    rAx_Term_5                 : REAL := 0.0;    (* Matrix product (A*x)[5] *)
    rBu_Term_5                 : REAL := 0.0;    (* Matrix product (B*u)[5] *)
    rLe_Term_5                 : REAL := 0.0;    (* Observer correction (L*e)[5] *)
    rX_State_6                 : REAL := 0.0;    (* State vector x[6] *)
    rX_Next_6                  : REAL := 0.0;    (* Propagated state x_next[6] *)
    rAx_Term_6                 : REAL := 0.0;    (* Matrix product (A*x)[6] *)
    rBu_Term_6                 : REAL := 0.0;    (* Matrix product (B*u)[6] *)
    rLe_Term_6                 : REAL := 0.0;    (* Observer correction (L*e)[6] *)
    rX_State_7                 : REAL := 0.0;    (* State vector x[7] *)
    rX_Next_7                  : REAL := 0.0;    (* Propagated state x_next[7] *)
    rAx_Term_7                 : REAL := 0.0;    (* Matrix product (A*x)[7] *)
    rBu_Term_7                 : REAL := 0.0;    (* Matrix product (B*u)[7] *)
    rLe_Term_7                 : REAL := 0.0;    (* Observer correction (L*e)[7] *)
    rX_State_8                 : REAL := 0.0;    (* State vector x[8] *)
    rX_Next_8                  : REAL := 0.0;    (* Propagated state x_next[8] *)
    rAx_Term_8                 : REAL := 0.0;    (* Matrix product (A*x)[8] *)
    rBu_Term_8                 : REAL := 0.0;    (* Matrix product (B*u)[8] *)
    rLe_Term_8                 : REAL := 0.0;    (* Observer correction (L*e)[8] *)
    rU_Input_1                 : REAL := 0.0;    (* Manipulated input u[1] *)
    rU_Prev_1                  : REAL := 0.0;    (* Previous scan input u_prev[1] *)
    rY_Meas_1                  : REAL := 0.0;    (* Voted sensor measurement y[1] *)
    rY_Hat_1                   : REAL := 0.0;    (* Predicted output y_hat[1] *)
    rY_Innov_1                 : REAL := 0.0;    (* Innovation error (y - y_hat)[1] *)
    rU_Input_2                 : REAL := 0.0;    (* Manipulated input u[2] *)
    rU_Prev_2                  : REAL := 0.0;    (* Previous scan input u_prev[2] *)
    rY_Meas_2                  : REAL := 0.0;    (* Voted sensor measurement y[2] *)
    rY_Hat_2                   : REAL := 0.0;    (* Predicted output y_hat[2] *)
    rY_Innov_2                 : REAL := 0.0;    (* Innovation error (y - y_hat)[2] *)
    rU_Input_3                 : REAL := 0.0;    (* Manipulated input u[3] *)
    rU_Prev_3                  : REAL := 0.0;    (* Previous scan input u_prev[3] *)
    rY_Meas_3                  : REAL := 0.0;    (* Voted sensor measurement y[3] *)
    rY_Hat_3                   : REAL := 0.0;    (* Predicted output y_hat[3] *)
    rY_Innov_3                 : REAL := 0.0;    (* Innovation error (y - y_hat)[3] *)
    rU_Input_4                 : REAL := 0.0;    (* Manipulated input u[4] *)
    rU_Prev_4                  : REAL := 0.0;    (* Previous scan input u_prev[4] *)
    rY_Meas_4                  : REAL := 0.0;    (* Voted sensor measurement y[4] *)
    rY_Hat_4                   : REAL := 0.0;    (* Predicted output y_hat[4] *)
    rY_Innov_4                 : REAL := 0.0;    (* Innovation error (y - y_hat)[4] *)

    (* 8x8 State Transition Matrix A[i,j] *)
    rA_1_1                    : REAL := 0.9150; (* State matrix A[1,1] [-] *)
    rA_1_2                    : REAL := 0.0420; (* State matrix A[1,2] [-] *)
    rA_1_3                    : REAL := 1.8500; (* State matrix A[1,3] [-] *)
    rA_1_4                    : REAL := 0.0180; (* State matrix A[1,4] [-] *)
    rA_1_5                    : REAL := -0.6200; (* State matrix A[1,5] [-] *)
    rA_1_6                    : REAL := -0.1450; (* State matrix A[1,6] [-] *)
    rA_1_7                    : REAL := 2.4000; (* State matrix A[1,7] [-] *)
    rA_1_8                    : REAL := -0.0850; (* State matrix A[1,8] [-] *)
    rA_2_1                    : REAL := 0.1250; (* State matrix A[2,1] [-] *)
    rA_2_2                    : REAL := 0.8920; (* State matrix A[2,2] [-] *)
    rA_2_3                    : REAL := 4.6500; (* State matrix A[2,3] [-] *)
    rA_2_4                    : REAL := 0.2150; (* State matrix A[2,4] [-] *)
    rA_2_5                    : REAL := -1.1800; (* State matrix A[2,5] [-] *)
    rA_2_6                    : REAL := 0.0950; (* State matrix A[2,6] [-] *)
    rA_2_7                    : REAL := -0.4500; (* State matrix A[2,7] [-] *)
    rA_2_8                    : REAL := -0.1100; (* State matrix A[2,8] [-] *)
    rA_3_1                    : REAL := 0.0120; (* State matrix A[3,1] [-] *)
    rA_3_2                    : REAL := 0.0085; (* State matrix A[3,2] [-] *)
    rA_3_3                    : REAL := 0.8400; (* State matrix A[3,3] [-] *)
    rA_3_4                    : REAL := 0.0240; (* State matrix A[3,4] [-] *)
    rA_3_5                    : REAL := -0.1950; (* State matrix A[3,5] [-] *)
    rA_3_6                    : REAL := -0.0060; (* State matrix A[3,6] [-] *)
    rA_3_7                    : REAL := 0.0150; (* State matrix A[3,7] [-] *)
    rA_3_8                    : REAL := -0.0120; (* State matrix A[3,8] [-] *)
    rA_4_1                    : REAL := 0.0090; (* State matrix A[4,1] [-] *)
    rA_4_2                    : REAL := 0.0640; (* State matrix A[4,2] [-] *)
    rA_4_3                    : REAL := 0.3100; (* State matrix A[4,3] [-] *)
    rA_4_4                    : REAL := 0.9350; (* State matrix A[4,4] [-] *)
    rA_4_5                    : REAL := -0.0450; (* State matrix A[4,5] [-] *)
    rA_4_6                    : REAL := 0.0220; (* State matrix A[4,6] [-] *)
    rA_4_7                    : REAL := -0.1800; (* State matrix A[4,7] [-] *)
    rA_4_8                    : REAL := -0.0080; (* State matrix A[4,8] [-] *)
    rA_5_1                    : REAL := 0.0185; (* State matrix A[5,1] [-] *)
    rA_5_2                    : REAL := 0.0140; (* State matrix A[5,2] [-] *)
    rA_5_3                    : REAL := 0.2850; (* State matrix A[5,3] [-] *)
    rA_5_4                    : REAL := 0.0065; (* State matrix A[5,4] [-] *)
    rA_5_5                    : REAL := 0.7850; (* State matrix A[5,5] [-] *)
    rA_5_6                    : REAL := 0.0080; (* State matrix A[5,6] [-] *)
    rA_5_7                    : REAL := -0.0250; (* State matrix A[5,7] [-] *)
    rA_5_8                    : REAL := 0.0040; (* State matrix A[5,8] [-] *)
    rA_6_1                    : REAL := -0.0045; (* State matrix A[6,1] [-] *)
    rA_6_2                    : REAL := -0.0020; (* State matrix A[6,2] [-] *)
    rA_6_3                    : REAL := -0.0150; (* State matrix A[6,3] [-] *)
    rA_6_4                    : REAL := -0.0035; (* State matrix A[6,4] [-] *)
    rA_6_5                    : REAL := 0.0020; (* State matrix A[6,5] [-] *)
    rA_6_6                    : REAL := 0.9450; (* State matrix A[6,6] [-] *)
    rA_6_7                    : REAL := -1.8500; (* State matrix A[6,7] [-] *)
    rA_6_8                    : REAL := 0.0010; (* State matrix A[6,8] [-] *)
    rA_7_1                    : REAL := 0.0000; (* State matrix A[7,1] [-] *)
    rA_7_2                    : REAL := 0.0000; (* State matrix A[7,2] [-] *)
    rA_7_3                    : REAL := 0.0000; (* State matrix A[7,3] [-] *)
    rA_7_4                    : REAL := 0.0000; (* State matrix A[7,4] [-] *)
    rA_7_5                    : REAL := 0.0000; (* State matrix A[7,5] [-] *)
    rA_7_6                    : REAL := -0.0012; (* State matrix A[7,6] [-] *)
    rA_7_7                    : REAL := 0.9280; (* State matrix A[7,7] [-] *)
    rA_7_8                    : REAL := 0.0000; (* State matrix A[7,8] [-] *)
    rA_8_1                    : REAL := 0.0025; (* State matrix A[8,1] [-] *)
    rA_8_2                    : REAL := 0.0018; (* State matrix A[8,2] [-] *)
    rA_8_3                    : REAL := 0.0950; (* State matrix A[8,3] [-] *)
    rA_8_4                    : REAL := 0.0042; (* State matrix A[8,4] [-] *)
    rA_8_5                    : REAL := 0.0320; (* State matrix A[8,5] [-] *)
    rA_8_6                    : REAL := 0.0000; (* State matrix A[8,6] [-] *)
    rA_8_7                    : REAL := 0.0000; (* State matrix A[8,7] [-] *)
    rA_8_8                    : REAL := 0.9880; (* State matrix A[8,8] [-] *)

    (* 8x4 Input Coupling Matrix B[i,j] *)
    rB_1_1                    : REAL := 24.5000; (* Input matrix B[1,1] [-] *)
    rB_1_2                    : REAL := 4.2000; (* Input matrix B[1,2] [-] *)
    rB_1_3                    : REAL := -0.3150; (* Input matrix B[1,3] [-] *)
    rB_1_4                    : REAL := 1.8500; (* Input matrix B[1,4] [-] *)
    rB_2_1                    : REAL := 48.2000; (* Input matrix B[2,1] [-] *)
    rB_2_2                    : REAL := 26.4000; (* Input matrix B[2,2] [-] *)
    rB_2_3                    : REAL := -0.5800; (* Input matrix B[2,3] [-] *)
    rB_2_4                    : REAL := -0.6500; (* Input matrix B[2,4] [-] *)
    rB_3_1                    : REAL := 3.8500; (* Input matrix B[3,1] [-] *)
    rB_3_2                    : REAL := 0.6200; (* Input matrix B[3,2] [-] *)
    rB_3_3                    : REAL := -0.0480; (* Input matrix B[3,3] [-] *)
    rB_3_4                    : REAL := 0.0250; (* Input matrix B[3,4] [-] *)
    rB_4_1                    : REAL := 2.4000; (* Input matrix B[4,1] [-] *)
    rB_4_2                    : REAL := 14.8000; (* Input matrix B[4,2] [-] *)
    rB_4_3                    : REAL := -0.1450; (* Input matrix B[4,3] [-] *)
    rB_4_4                    : REAL := -0.2100; (* Input matrix B[4,4] [-] *)
    rB_5_1                    : REAL := 1.4200; (* Input matrix B[5,1] [-] *)
    rB_5_2                    : REAL := 0.2800; (* Input matrix B[5,2] [-] *)
    rB_5_3                    : REAL := -0.0160; (* Input matrix B[5,3] [-] *)
    rB_5_4                    : REAL := -0.0100; (* Input matrix B[5,4] [-] *)
    rB_6_1                    : REAL := -0.1200; (* Input matrix B[6,1] [-] *)
    rB_6_2                    : REAL := -0.0850; (* Input matrix B[6,2] [-] *)
    rB_6_3                    : REAL := 0.0040; (* Input matrix B[6,3] [-] *)
    rB_6_4                    : REAL := -1.6400; (* Input matrix B[6,4] [-] *)
    rB_7_1                    : REAL := 0.0000; (* Input matrix B[7,1] [-] *)
    rB_7_2                    : REAL := 0.0000; (* Input matrix B[7,2] [-] *)
    rB_7_3                    : REAL := 0.0000; (* Input matrix B[7,3] [-] *)
    rB_7_4                    : REAL := 0.0425; (* Input matrix B[7,4] [-] *)
    rB_8_1                    : REAL := 0.1850; (* Input matrix B[8,1] [-] *)
    rB_8_2                    : REAL := 0.1400; (* Input matrix B[8,2] [-] *)
    rB_8_3                    : REAL := -0.0025; (* Input matrix B[8,3] [-] *)
    rB_8_4                    : REAL := 0.0000; (* Input matrix B[8,4] [-] *)

    (* 4x8 Observation Matrix C[i,j] *)
    rC_1_1                    : REAL := 1.0000; (* Output matrix C[1,1] [-] *)
    rC_1_2                    : REAL := 0.0000; (* Output matrix C[1,2] [-] *)
    rC_1_3                    : REAL := 0.0000; (* Output matrix C[1,3] [-] *)
    rC_1_4                    : REAL := 0.0000; (* Output matrix C[1,4] [-] *)
    rC_1_5                    : REAL := -0.4500; (* Output matrix C[1,5] [-] *)
    rC_1_6                    : REAL := -0.1200; (* Output matrix C[1,6] [-] *)
    rC_1_7                    : REAL := 0.0000; (* Output matrix C[1,7] [-] *)
    rC_1_8                    : REAL := -0.1800; (* Output matrix C[1,8] [-] *)
    rC_2_1                    : REAL := 0.0000; (* Output matrix C[2,1] [-] *)
    rC_2_2                    : REAL := 1.0000; (* Output matrix C[2,2] [-] *)
    rC_2_3                    : REAL := 0.0000; (* Output matrix C[2,3] [-] *)
    rC_2_4                    : REAL := 0.1450; (* Output matrix C[2,4] [-] *)
    rC_2_5                    : REAL := -1.2500; (* Output matrix C[2,5] [-] *)
    rC_2_6                    : REAL := 0.0000; (* Output matrix C[2,6] [-] *)
    rC_2_7                    : REAL := 0.0000; (* Output matrix C[2,7] [-] *)
    rC_2_8                    : REAL := 0.0000; (* Output matrix C[2,8] [-] *)
    rC_3_1                    : REAL := 0.0000; (* Output matrix C[3,1] [-] *)
    rC_3_2                    : REAL := 0.0000; (* Output matrix C[3,2] [-] *)
    rC_3_3                    : REAL := 0.0000; (* Output matrix C[3,3] [-] *)
    rC_3_4                    : REAL := 0.0000; (* Output matrix C[3,4] [-] *)
    rC_3_5                    : REAL := 0.0000; (* Output matrix C[3,5] [-] *)
    rC_3_6                    : REAL := -0.0025; (* Output matrix C[3,6] [-] *)
    rC_3_7                    : REAL := 1.0000; (* Output matrix C[3,7] [-] *)
    rC_3_8                    : REAL := 0.0000; (* Output matrix C[3,8] [-] *)
    rC_4_1                    : REAL := 0.0150; (* Output matrix C[4,1] [-] *)
    rC_4_2                    : REAL := 0.0080; (* Output matrix C[4,2] [-] *)
    rC_4_3                    : REAL := 0.0000; (* Output matrix C[4,3] [-] *)
    rC_4_4                    : REAL := 0.0000; (* Output matrix C[4,4] [-] *)
    rC_4_5                    : REAL := 0.0000; (* Output matrix C[4,5] [-] *)
    rC_4_6                    : REAL := 0.0000; (* Output matrix C[4,6] [-] *)
    rC_4_7                    : REAL := 0.0000; (* Output matrix C[4,7] [-] *)
    rC_4_8                    : REAL := 1.0000; (* Output matrix C[4,8] [-] *)

    (* 4x4 Direct Feedthrough Matrix D[i,j] *)
    rD_1_1                    : REAL := 0.1200; (* Feedthrough matrix D[1,1] [-] *)
    rD_1_2                    : REAL := 0.0200; (* Feedthrough matrix D[1,2] [-] *)
    rD_1_3                    : REAL := -0.0040; (* Feedthrough matrix D[1,3] [-] *)
    rD_1_4                    : REAL := 0.0000; (* Feedthrough matrix D[1,4] [-] *)
    rD_2_1                    : REAL := 1.4500; (* Feedthrough matrix D[2,1] [-] *)
    rD_2_2                    : REAL := 0.8500; (* Feedthrough matrix D[2,2] [-] *)
    rD_2_3                    : REAL := -0.0120; (* Feedthrough matrix D[2,3] [-] *)
    rD_2_4                    : REAL := 0.0000; (* Feedthrough matrix D[2,4] [-] *)
    rD_3_1                    : REAL := 0.0000; (* Feedthrough matrix D[3,1] [-] *)
    rD_3_2                    : REAL := 0.0000; (* Feedthrough matrix D[3,2] [-] *)
    rD_3_3                    : REAL := 0.0000; (* Feedthrough matrix D[3,3] [-] *)
    rD_3_4                    : REAL := 0.0035; (* Feedthrough matrix D[3,4] [-] *)
    rD_4_1                    : REAL := 0.0050; (* Feedthrough matrix D[4,1] [-] *)
    rD_4_2                    : REAL := 0.0040; (* Feedthrough matrix D[4,2] [-] *)
    rD_4_3                    : REAL := 0.0000; (* Feedthrough matrix D[4,3] [-] *)
    rD_4_4                    : REAL := 0.0000; (* Feedthrough matrix D[4,4] [-] *)

    (* 8x4 Luenberger Observer Gain Matrix L[i,j] *)
    rL_1_1                    : REAL := 0.3400; (* Observer gain L[1,1] [-] *)
    rL_1_2                    : REAL := 0.0250; (* Observer gain L[1,2] [-] *)
    rL_1_3                    : REAL := 0.1200; (* Observer gain L[1,3] [-] *)
    rL_1_4                    : REAL := -0.0450; (* Observer gain L[1,4] [-] *)
    rL_2_1                    : REAL := 0.0850; (* Observer gain L[2,1] [-] *)
    rL_2_2                    : REAL := 0.3800; (* Observer gain L[2,2] [-] *)
    rL_2_3                    : REAL := -0.0400; (* Observer gain L[2,3] [-] *)
    rL_2_4                    : REAL := -0.0150; (* Observer gain L[2,4] [-] *)
    rL_3_1                    : REAL := 0.0220; (* Observer gain L[3,1] [-] *)
    rL_3_2                    : REAL := 0.0140; (* Observer gain L[3,2] [-] *)
    rL_3_3                    : REAL := 0.0050; (* Observer gain L[3,3] [-] *)
    rL_3_4                    : REAL := -0.0080; (* Observer gain L[3,4] [-] *)
    rL_4_1                    : REAL := 0.0120; (* Observer gain L[4,1] [-] *)
    rL_4_2                    : REAL := 0.0950; (* Observer gain L[4,2] [-] *)
    rL_4_3                    : REAL := -0.0120; (* Observer gain L[4,3] [-] *)
    rL_4_4                    : REAL := -0.0040; (* Observer gain L[4,4] [-] *)
    rL_5_1                    : REAL := 0.0150; (* Observer gain L[5,1] [-] *)
    rL_5_2                    : REAL := 0.0180; (* Observer gain L[5,2] [-] *)
    rL_5_3                    : REAL := -0.0020; (* Observer gain L[5,3] [-] *)
    rL_5_4                    : REAL := 0.0120; (* Observer gain L[5,4] [-] *)
    rL_6_1                    : REAL := -0.0180; (* Observer gain L[6,1] [-] *)
    rL_6_2                    : REAL := -0.0050; (* Observer gain L[6,2] [-] *)
    rL_6_3                    : REAL := -0.2800; (* Observer gain L[6,3] [-] *)
    rL_6_4                    : REAL := 0.0050; (* Observer gain L[6,4] [-] *)
    rL_7_1                    : REAL := 0.0000; (* Observer gain L[7,1] [-] *)
    rL_7_2                    : REAL := 0.0000; (* Observer gain L[7,2] [-] *)
    rL_7_3                    : REAL := 0.4200; (* Observer gain L[7,3] [-] *)
    rL_7_4                    : REAL := 0.0000; (* Observer gain L[7,4] [-] *)
    rL_8_1                    : REAL := 0.0080; (* Observer gain L[8,1] [-] *)
    rL_8_2                    : REAL := 0.0040; (* Observer gain L[8,2] [-] *)
    rL_8_3                    : REAL := 0.0000; (* Observer gain L[8,3] [-] *)
    rL_8_4                    : REAL := 0.3600; (* Observer gain L[8,4] [-] *)

    (* --- Derived First-Principles Laser-Material Physics Telemetry --- *)
    rPhys_LineEnergy_J_mm       : REAL := 0.0;    (* Linear energy E_L = (Pc+Pr)/v [J/mm] *)
    rPhys_CoreRingRatio_pct     : REAL := 75.0;   (* Core-to-total power ratio [%] *)
    rPhys_BeerLambertAtten_pct  : REAL := 0.0;    (* Plasma plume optical attenuation [%] *)
    rPhys_RecoilPressure_bar    : REAL := 0.0;    (* Keyhole vapor recoil pressure [bar] *)
    rPhys_KeyholeAspectRatio    : REAL := 0.0;    (* Depth-to-spot-diameter aspect ratio [-] *)
    rPhys_SpatterRiskIndex_pct  : REAL := 0.0;    (* Real-time spatter ejection risk [%] *)
    rPhys_ThermalLensShift_mm   : REAL := 0.0;    (* Optical focal shift due to lens heat [mm] *)

    (* ======================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) RECEDING HORIZON N=8 VARIABLES            *)
    (* ======================================================================== *)
    rMPC_Q_1                    : REAL := 12.5000; (* Stage state penalty Q[1,1] [-] *)
    rMPC_P_1                    : REAL := 28.0000; (* Terminal state penalty P[1,1] [-] *)
    rMPC_Ref_1                  : REAL := 0.0;    (* Target state reference x_ref[1] *)
    rMPC_Q_2                    : REAL := 1.8500; (* Stage state penalty Q[2,2] [-] *)
    rMPC_P_2                    : REAL := 4.2000; (* Terminal state penalty P[2,2] [-] *)
    rMPC_Ref_2                  : REAL := 0.0;    (* Target state reference x_ref[2] *)
    rMPC_Q_3                    : REAL := 0.4500; (* Stage state penalty Q[3,3] [-] *)
    rMPC_P_3                    : REAL := 1.1000; (* Terminal state penalty P[3,3] [-] *)
    rMPC_Ref_3                  : REAL := 0.0;    (* Target state reference x_ref[3] *)
    rMPC_Q_4                    : REAL := 0.3500; (* Stage state penalty Q[4,4] [-] *)
    rMPC_P_4                    : REAL := 0.8000; (* Terminal state penalty P[4,4] [-] *)
    rMPC_Ref_4                  : REAL := 0.0;    (* Target state reference x_ref[4] *)
    rMPC_Q_5                    : REAL := 2.1000; (* Stage state penalty Q[5,5] [-] *)
    rMPC_P_5                    : REAL := 4.5000; (* Terminal state penalty P[5,5] [-] *)
    rMPC_Ref_5                  : REAL := 0.0;    (* Target state reference x_ref[5] *)
    rMPC_Q_6                    : REAL := 4.5000; (* Stage state penalty Q[6,6] [-] *)
    rMPC_P_6                    : REAL := 9.8000; (* Terminal state penalty P[6,6] [-] *)
    rMPC_Ref_6                  : REAL := 0.0;    (* Target state reference x_ref[6] *)
    rMPC_Q_7                    : REAL := 8.2000; (* Stage state penalty Q[7,7] [-] *)
    rMPC_P_7                    : REAL := 18.5000; (* Terminal state penalty P[7,7] [-] *)
    rMPC_Ref_7                  : REAL := 0.0;    (* Target state reference x_ref[7] *)
    rMPC_Q_8                    : REAL := 0.9000; (* Stage state penalty Q[8,8] [-] *)
    rMPC_P_8                    : REAL := 2.1000; (* Terminal state penalty P[8,8] [-] *)
    rMPC_Ref_8                  : REAL := 0.0;    (* Target state reference x_ref[8] *)
    rMPC_R_1                    : REAL := 0.8500; (* Control move penalty R[1,1] [-] *)
    rMPC_R_2                    : REAL := 0.6500; (* Control move penalty R[2,2] [-] *)
    rMPC_R_3                    : REAL := 0.0450; (* Control move penalty R[3,3] [-] *)
    rMPC_R_4                    : REAL := 1.4000; (* Control move penalty R[4,4] [-] *)

    rMPC_X_1_1                  : REAL := 0.0;    (* Horizon step k+1 predicted state 1 *)
    rMPC_E_1_1                  : REAL := 0.0;    (* Horizon step k+1 tracking error 1 *)
    rMPC_X_1_2                  : REAL := 0.0;    (* Horizon step k+1 predicted state 2 *)
    rMPC_E_1_2                  : REAL := 0.0;    (* Horizon step k+1 tracking error 2 *)
    rMPC_X_1_3                  : REAL := 0.0;    (* Horizon step k+1 predicted state 3 *)
    rMPC_E_1_3                  : REAL := 0.0;    (* Horizon step k+1 tracking error 3 *)
    rMPC_X_1_4                  : REAL := 0.0;    (* Horizon step k+1 predicted state 4 *)
    rMPC_E_1_4                  : REAL := 0.0;    (* Horizon step k+1 tracking error 4 *)
    rMPC_X_1_5                  : REAL := 0.0;    (* Horizon step k+1 predicted state 5 *)
    rMPC_E_1_5                  : REAL := 0.0;    (* Horizon step k+1 tracking error 5 *)
    rMPC_X_1_6                  : REAL := 0.0;    (* Horizon step k+1 predicted state 6 *)
    rMPC_E_1_6                  : REAL := 0.0;    (* Horizon step k+1 tracking error 6 *)
    rMPC_X_1_7                  : REAL := 0.0;    (* Horizon step k+1 predicted state 7 *)
    rMPC_E_1_7                  : REAL := 0.0;    (* Horizon step k+1 tracking error 7 *)
    rMPC_X_1_8                  : REAL := 0.0;    (* Horizon step k+1 predicted state 8 *)
    rMPC_E_1_8                  : REAL := 0.0;    (* Horizon step k+1 tracking error 8 *)
    rMPC_X_2_1                  : REAL := 0.0;    (* Horizon step k+2 predicted state 1 *)
    rMPC_E_2_1                  : REAL := 0.0;    (* Horizon step k+2 tracking error 1 *)
    rMPC_X_2_2                  : REAL := 0.0;    (* Horizon step k+2 predicted state 2 *)
    rMPC_E_2_2                  : REAL := 0.0;    (* Horizon step k+2 tracking error 2 *)
    rMPC_X_2_3                  : REAL := 0.0;    (* Horizon step k+2 predicted state 3 *)
    rMPC_E_2_3                  : REAL := 0.0;    (* Horizon step k+2 tracking error 3 *)
    rMPC_X_2_4                  : REAL := 0.0;    (* Horizon step k+2 predicted state 4 *)
    rMPC_E_2_4                  : REAL := 0.0;    (* Horizon step k+2 tracking error 4 *)
    rMPC_X_2_5                  : REAL := 0.0;    (* Horizon step k+2 predicted state 5 *)
    rMPC_E_2_5                  : REAL := 0.0;    (* Horizon step k+2 tracking error 5 *)
    rMPC_X_2_6                  : REAL := 0.0;    (* Horizon step k+2 predicted state 6 *)
    rMPC_E_2_6                  : REAL := 0.0;    (* Horizon step k+2 tracking error 6 *)
    rMPC_X_2_7                  : REAL := 0.0;    (* Horizon step k+2 predicted state 7 *)
    rMPC_E_2_7                  : REAL := 0.0;    (* Horizon step k+2 tracking error 7 *)
    rMPC_X_2_8                  : REAL := 0.0;    (* Horizon step k+2 predicted state 8 *)
    rMPC_E_2_8                  : REAL := 0.0;    (* Horizon step k+2 tracking error 8 *)
    rMPC_X_3_1                  : REAL := 0.0;    (* Horizon step k+3 predicted state 1 *)
    rMPC_E_3_1                  : REAL := 0.0;    (* Horizon step k+3 tracking error 1 *)
    rMPC_X_3_2                  : REAL := 0.0;    (* Horizon step k+3 predicted state 2 *)
    rMPC_E_3_2                  : REAL := 0.0;    (* Horizon step k+3 tracking error 2 *)
    rMPC_X_3_3                  : REAL := 0.0;    (* Horizon step k+3 predicted state 3 *)
    rMPC_E_3_3                  : REAL := 0.0;    (* Horizon step k+3 tracking error 3 *)
    rMPC_X_3_4                  : REAL := 0.0;    (* Horizon step k+3 predicted state 4 *)
    rMPC_E_3_4                  : REAL := 0.0;    (* Horizon step k+3 tracking error 4 *)
    rMPC_X_3_5                  : REAL := 0.0;    (* Horizon step k+3 predicted state 5 *)
    rMPC_E_3_5                  : REAL := 0.0;    (* Horizon step k+3 tracking error 5 *)
    rMPC_X_3_6                  : REAL := 0.0;    (* Horizon step k+3 predicted state 6 *)
    rMPC_E_3_6                  : REAL := 0.0;    (* Horizon step k+3 tracking error 6 *)
    rMPC_X_3_7                  : REAL := 0.0;    (* Horizon step k+3 predicted state 7 *)
    rMPC_E_3_7                  : REAL := 0.0;    (* Horizon step k+3 tracking error 7 *)
    rMPC_X_3_8                  : REAL := 0.0;    (* Horizon step k+3 predicted state 8 *)
    rMPC_E_3_8                  : REAL := 0.0;    (* Horizon step k+3 tracking error 8 *)
    rMPC_X_4_1                  : REAL := 0.0;    (* Horizon step k+4 predicted state 1 *)
    rMPC_E_4_1                  : REAL := 0.0;    (* Horizon step k+4 tracking error 1 *)
    rMPC_X_4_2                  : REAL := 0.0;    (* Horizon step k+4 predicted state 2 *)
    rMPC_E_4_2                  : REAL := 0.0;    (* Horizon step k+4 tracking error 2 *)
    rMPC_X_4_3                  : REAL := 0.0;    (* Horizon step k+4 predicted state 3 *)
    rMPC_E_4_3                  : REAL := 0.0;    (* Horizon step k+4 tracking error 3 *)
    rMPC_X_4_4                  : REAL := 0.0;    (* Horizon step k+4 predicted state 4 *)
    rMPC_E_4_4                  : REAL := 0.0;    (* Horizon step k+4 tracking error 4 *)
    rMPC_X_4_5                  : REAL := 0.0;    (* Horizon step k+4 predicted state 5 *)
    rMPC_E_4_5                  : REAL := 0.0;    (* Horizon step k+4 tracking error 5 *)
    rMPC_X_4_6                  : REAL := 0.0;    (* Horizon step k+4 predicted state 6 *)
    rMPC_E_4_6                  : REAL := 0.0;    (* Horizon step k+4 tracking error 6 *)
    rMPC_X_4_7                  : REAL := 0.0;    (* Horizon step k+4 predicted state 7 *)
    rMPC_E_4_7                  : REAL := 0.0;    (* Horizon step k+4 tracking error 7 *)
    rMPC_X_4_8                  : REAL := 0.0;    (* Horizon step k+4 predicted state 8 *)
    rMPC_E_4_8                  : REAL := 0.0;    (* Horizon step k+4 tracking error 8 *)
    rMPC_X_5_1                  : REAL := 0.0;    (* Horizon step k+5 predicted state 1 *)
    rMPC_E_5_1                  : REAL := 0.0;    (* Horizon step k+5 tracking error 1 *)
    rMPC_X_5_2                  : REAL := 0.0;    (* Horizon step k+5 predicted state 2 *)
    rMPC_E_5_2                  : REAL := 0.0;    (* Horizon step k+5 tracking error 2 *)
    rMPC_X_5_3                  : REAL := 0.0;    (* Horizon step k+5 predicted state 3 *)
    rMPC_E_5_3                  : REAL := 0.0;    (* Horizon step k+5 tracking error 3 *)
    rMPC_X_5_4                  : REAL := 0.0;    (* Horizon step k+5 predicted state 4 *)
    rMPC_E_5_4                  : REAL := 0.0;    (* Horizon step k+5 tracking error 4 *)
    rMPC_X_5_5                  : REAL := 0.0;    (* Horizon step k+5 predicted state 5 *)
    rMPC_E_5_5                  : REAL := 0.0;    (* Horizon step k+5 tracking error 5 *)
    rMPC_X_5_6                  : REAL := 0.0;    (* Horizon step k+5 predicted state 6 *)
    rMPC_E_5_6                  : REAL := 0.0;    (* Horizon step k+5 tracking error 6 *)
    rMPC_X_5_7                  : REAL := 0.0;    (* Horizon step k+5 predicted state 7 *)
    rMPC_E_5_7                  : REAL := 0.0;    (* Horizon step k+5 tracking error 7 *)
    rMPC_X_5_8                  : REAL := 0.0;    (* Horizon step k+5 predicted state 8 *)
    rMPC_E_5_8                  : REAL := 0.0;    (* Horizon step k+5 tracking error 8 *)
    rMPC_X_6_1                  : REAL := 0.0;    (* Horizon step k+6 predicted state 1 *)
    rMPC_E_6_1                  : REAL := 0.0;    (* Horizon step k+6 tracking error 1 *)
    rMPC_X_6_2                  : REAL := 0.0;    (* Horizon step k+6 predicted state 2 *)
    rMPC_E_6_2                  : REAL := 0.0;    (* Horizon step k+6 tracking error 2 *)
    rMPC_X_6_3                  : REAL := 0.0;    (* Horizon step k+6 predicted state 3 *)
    rMPC_E_6_3                  : REAL := 0.0;    (* Horizon step k+6 tracking error 3 *)
    rMPC_X_6_4                  : REAL := 0.0;    (* Horizon step k+6 predicted state 4 *)
    rMPC_E_6_4                  : REAL := 0.0;    (* Horizon step k+6 tracking error 4 *)
    rMPC_X_6_5                  : REAL := 0.0;    (* Horizon step k+6 predicted state 5 *)
    rMPC_E_6_5                  : REAL := 0.0;    (* Horizon step k+6 tracking error 5 *)
    rMPC_X_6_6                  : REAL := 0.0;    (* Horizon step k+6 predicted state 6 *)
    rMPC_E_6_6                  : REAL := 0.0;    (* Horizon step k+6 tracking error 6 *)
    rMPC_X_6_7                  : REAL := 0.0;    (* Horizon step k+6 predicted state 7 *)
    rMPC_E_6_7                  : REAL := 0.0;    (* Horizon step k+6 tracking error 7 *)
    rMPC_X_6_8                  : REAL := 0.0;    (* Horizon step k+6 predicted state 8 *)
    rMPC_E_6_8                  : REAL := 0.0;    (* Horizon step k+6 tracking error 8 *)
    rMPC_X_7_1                  : REAL := 0.0;    (* Horizon step k+7 predicted state 1 *)
    rMPC_E_7_1                  : REAL := 0.0;    (* Horizon step k+7 tracking error 1 *)
    rMPC_X_7_2                  : REAL := 0.0;    (* Horizon step k+7 predicted state 2 *)
    rMPC_E_7_2                  : REAL := 0.0;    (* Horizon step k+7 tracking error 2 *)
    rMPC_X_7_3                  : REAL := 0.0;    (* Horizon step k+7 predicted state 3 *)
    rMPC_E_7_3                  : REAL := 0.0;    (* Horizon step k+7 tracking error 3 *)
    rMPC_X_7_4                  : REAL := 0.0;    (* Horizon step k+7 predicted state 4 *)
    rMPC_E_7_4                  : REAL := 0.0;    (* Horizon step k+7 tracking error 4 *)
    rMPC_X_7_5                  : REAL := 0.0;    (* Horizon step k+7 predicted state 5 *)
    rMPC_E_7_5                  : REAL := 0.0;    (* Horizon step k+7 tracking error 5 *)
    rMPC_X_7_6                  : REAL := 0.0;    (* Horizon step k+7 predicted state 6 *)
    rMPC_E_7_6                  : REAL := 0.0;    (* Horizon step k+7 tracking error 6 *)
    rMPC_X_7_7                  : REAL := 0.0;    (* Horizon step k+7 predicted state 7 *)
    rMPC_E_7_7                  : REAL := 0.0;    (* Horizon step k+7 tracking error 7 *)
    rMPC_X_7_8                  : REAL := 0.0;    (* Horizon step k+7 predicted state 8 *)
    rMPC_E_7_8                  : REAL := 0.0;    (* Horizon step k+7 tracking error 8 *)
    rMPC_X_8_1                  : REAL := 0.0;    (* Horizon step k+8 predicted state 1 *)
    rMPC_E_8_1                  : REAL := 0.0;    (* Horizon step k+8 tracking error 1 *)
    rMPC_X_8_2                  : REAL := 0.0;    (* Horizon step k+8 predicted state 2 *)
    rMPC_E_8_2                  : REAL := 0.0;    (* Horizon step k+8 tracking error 2 *)
    rMPC_X_8_3                  : REAL := 0.0;    (* Horizon step k+8 predicted state 3 *)
    rMPC_E_8_3                  : REAL := 0.0;    (* Horizon step k+8 tracking error 3 *)
    rMPC_X_8_4                  : REAL := 0.0;    (* Horizon step k+8 predicted state 4 *)
    rMPC_E_8_4                  : REAL := 0.0;    (* Horizon step k+8 tracking error 4 *)
    rMPC_X_8_5                  : REAL := 0.0;    (* Horizon step k+8 predicted state 5 *)
    rMPC_E_8_5                  : REAL := 0.0;    (* Horizon step k+8 tracking error 5 *)
    rMPC_X_8_6                  : REAL := 0.0;    (* Horizon step k+8 predicted state 6 *)
    rMPC_E_8_6                  : REAL := 0.0;    (* Horizon step k+8 tracking error 6 *)
    rMPC_X_8_7                  : REAL := 0.0;    (* Horizon step k+8 predicted state 7 *)
    rMPC_E_8_7                  : REAL := 0.0;    (* Horizon step k+8 tracking error 7 *)
    rMPC_X_8_8                  : REAL := 0.0;    (* Horizon step k+8 predicted state 8 *)
    rMPC_E_8_8                  : REAL := 0.0;    (* Horizon step k+8 tracking error 8 *)
    rMPC_U_0_1                  : REAL := 0.0;    (* Horizon step k+0 control input 1 *)
    rMPC_GradU_0_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[0,1] *)
    rMPC_DU_0_1                 : REAL := 0.0;    (* Slew delta u[0,1] - u[-1,1] *)
    rMPC_U_0_2                  : REAL := 0.0;    (* Horizon step k+0 control input 2 *)
    rMPC_GradU_0_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[0,2] *)
    rMPC_DU_0_2                 : REAL := 0.0;    (* Slew delta u[0,2] - u[-1,2] *)
    rMPC_U_0_3                  : REAL := 0.0;    (* Horizon step k+0 control input 3 *)
    rMPC_GradU_0_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[0,3] *)
    rMPC_DU_0_3                 : REAL := 0.0;    (* Slew delta u[0,3] - u[-1,3] *)
    rMPC_U_0_4                  : REAL := 0.0;    (* Horizon step k+0 control input 4 *)
    rMPC_GradU_0_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[0,4] *)
    rMPC_DU_0_4                 : REAL := 0.0;    (* Slew delta u[0,4] - u[-1,4] *)
    rMPC_U_1_1                  : REAL := 0.0;    (* Horizon step k+1 control input 1 *)
    rMPC_GradU_1_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[1,1] *)
    rMPC_DU_1_1                 : REAL := 0.0;    (* Slew delta u[1,1] - u[0,1] *)
    rMPC_U_1_2                  : REAL := 0.0;    (* Horizon step k+1 control input 2 *)
    rMPC_GradU_1_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[1,2] *)
    rMPC_DU_1_2                 : REAL := 0.0;    (* Slew delta u[1,2] - u[0,2] *)
    rMPC_U_1_3                  : REAL := 0.0;    (* Horizon step k+1 control input 3 *)
    rMPC_GradU_1_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[1,3] *)
    rMPC_DU_1_3                 : REAL := 0.0;    (* Slew delta u[1,3] - u[0,3] *)
    rMPC_U_1_4                  : REAL := 0.0;    (* Horizon step k+1 control input 4 *)
    rMPC_GradU_1_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[1,4] *)
    rMPC_DU_1_4                 : REAL := 0.0;    (* Slew delta u[1,4] - u[0,4] *)
    rMPC_U_2_1                  : REAL := 0.0;    (* Horizon step k+2 control input 1 *)
    rMPC_GradU_2_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[2,1] *)
    rMPC_DU_2_1                 : REAL := 0.0;    (* Slew delta u[2,1] - u[1,1] *)
    rMPC_U_2_2                  : REAL := 0.0;    (* Horizon step k+2 control input 2 *)
    rMPC_GradU_2_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[2,2] *)
    rMPC_DU_2_2                 : REAL := 0.0;    (* Slew delta u[2,2] - u[1,2] *)
    rMPC_U_2_3                  : REAL := 0.0;    (* Horizon step k+2 control input 3 *)
    rMPC_GradU_2_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[2,3] *)
    rMPC_DU_2_3                 : REAL := 0.0;    (* Slew delta u[2,3] - u[1,3] *)
    rMPC_U_2_4                  : REAL := 0.0;    (* Horizon step k+2 control input 4 *)
    rMPC_GradU_2_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[2,4] *)
    rMPC_DU_2_4                 : REAL := 0.0;    (* Slew delta u[2,4] - u[1,4] *)
    rMPC_U_3_1                  : REAL := 0.0;    (* Horizon step k+3 control input 1 *)
    rMPC_GradU_3_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[3,1] *)
    rMPC_DU_3_1                 : REAL := 0.0;    (* Slew delta u[3,1] - u[2,1] *)
    rMPC_U_3_2                  : REAL := 0.0;    (* Horizon step k+3 control input 2 *)
    rMPC_GradU_3_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[3,2] *)
    rMPC_DU_3_2                 : REAL := 0.0;    (* Slew delta u[3,2] - u[2,2] *)
    rMPC_U_3_3                  : REAL := 0.0;    (* Horizon step k+3 control input 3 *)
    rMPC_GradU_3_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[3,3] *)
    rMPC_DU_3_3                 : REAL := 0.0;    (* Slew delta u[3,3] - u[2,3] *)
    rMPC_U_3_4                  : REAL := 0.0;    (* Horizon step k+3 control input 4 *)
    rMPC_GradU_3_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[3,4] *)
    rMPC_DU_3_4                 : REAL := 0.0;    (* Slew delta u[3,4] - u[2,4] *)
    rMPC_U_4_1                  : REAL := 0.0;    (* Horizon step k+4 control input 1 *)
    rMPC_GradU_4_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[4,1] *)
    rMPC_DU_4_1                 : REAL := 0.0;    (* Slew delta u[4,1] - u[3,1] *)
    rMPC_U_4_2                  : REAL := 0.0;    (* Horizon step k+4 control input 2 *)
    rMPC_GradU_4_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[4,2] *)
    rMPC_DU_4_2                 : REAL := 0.0;    (* Slew delta u[4,2] - u[3,2] *)
    rMPC_U_4_3                  : REAL := 0.0;    (* Horizon step k+4 control input 3 *)
    rMPC_GradU_4_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[4,3] *)
    rMPC_DU_4_3                 : REAL := 0.0;    (* Slew delta u[4,3] - u[3,3] *)
    rMPC_U_4_4                  : REAL := 0.0;    (* Horizon step k+4 control input 4 *)
    rMPC_GradU_4_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[4,4] *)
    rMPC_DU_4_4                 : REAL := 0.0;    (* Slew delta u[4,4] - u[3,4] *)
    rMPC_U_5_1                  : REAL := 0.0;    (* Horizon step k+5 control input 1 *)
    rMPC_GradU_5_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[5,1] *)
    rMPC_DU_5_1                 : REAL := 0.0;    (* Slew delta u[5,1] - u[4,1] *)
    rMPC_U_5_2                  : REAL := 0.0;    (* Horizon step k+5 control input 2 *)
    rMPC_GradU_5_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[5,2] *)
    rMPC_DU_5_2                 : REAL := 0.0;    (* Slew delta u[5,2] - u[4,2] *)
    rMPC_U_5_3                  : REAL := 0.0;    (* Horizon step k+5 control input 3 *)
    rMPC_GradU_5_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[5,3] *)
    rMPC_DU_5_3                 : REAL := 0.0;    (* Slew delta u[5,3] - u[4,3] *)
    rMPC_U_5_4                  : REAL := 0.0;    (* Horizon step k+5 control input 4 *)
    rMPC_GradU_5_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[5,4] *)
    rMPC_DU_5_4                 : REAL := 0.0;    (* Slew delta u[5,4] - u[4,4] *)
    rMPC_U_6_1                  : REAL := 0.0;    (* Horizon step k+6 control input 1 *)
    rMPC_GradU_6_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[6,1] *)
    rMPC_DU_6_1                 : REAL := 0.0;    (* Slew delta u[6,1] - u[5,1] *)
    rMPC_U_6_2                  : REAL := 0.0;    (* Horizon step k+6 control input 2 *)
    rMPC_GradU_6_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[6,2] *)
    rMPC_DU_6_2                 : REAL := 0.0;    (* Slew delta u[6,2] - u[5,2] *)
    rMPC_U_6_3                  : REAL := 0.0;    (* Horizon step k+6 control input 3 *)
    rMPC_GradU_6_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[6,3] *)
    rMPC_DU_6_3                 : REAL := 0.0;    (* Slew delta u[6,3] - u[5,3] *)
    rMPC_U_6_4                  : REAL := 0.0;    (* Horizon step k+6 control input 4 *)
    rMPC_GradU_6_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[6,4] *)
    rMPC_DU_6_4                 : REAL := 0.0;    (* Slew delta u[6,4] - u[5,4] *)
    rMPC_U_7_1                  : REAL := 0.0;    (* Horizon step k+7 control input 1 *)
    rMPC_GradU_7_1              : REAL := 0.0;    (* PGD cost gradient dJ/du[7,1] *)
    rMPC_DU_7_1                 : REAL := 0.0;    (* Slew delta u[7,1] - u[6,1] *)
    rMPC_U_7_2                  : REAL := 0.0;    (* Horizon step k+7 control input 2 *)
    rMPC_GradU_7_2              : REAL := 0.0;    (* PGD cost gradient dJ/du[7,2] *)
    rMPC_DU_7_2                 : REAL := 0.0;    (* Slew delta u[7,2] - u[6,2] *)
    rMPC_U_7_3                  : REAL := 0.0;    (* Horizon step k+7 control input 3 *)
    rMPC_GradU_7_3              : REAL := 0.0;    (* PGD cost gradient dJ/du[7,3] *)
    rMPC_DU_7_3                 : REAL := 0.0;    (* Slew delta u[7,3] - u[6,3] *)
    rMPC_U_7_4                  : REAL := 0.0;    (* Horizon step k+7 control input 4 *)
    rMPC_GradU_7_4              : REAL := 0.0;    (* PGD cost gradient dJ/du[7,4] *)
    rMPC_DU_7_4                 : REAL := 0.0;    (* Slew delta u[7,4] - u[6,4] *)
    rMPC_StepAlpha_1            : REAL := 0.0028; (* PGD step size for Core Power [kW] *)
    rMPC_StepAlpha_2            : REAL := 0.0032; (* PGD step size for Ring Power [kW] *)
    rMPC_StepAlpha_3            : REAL := 0.0850; (* PGD step size for Scan Vel [mm/s] *)
    rMPC_StepAlpha_4            : REAL := 0.0150; (* PGD step size for Clamp Press [bar] *)
    rMPC_StageCostAccum         : REAL := 0.0;    (* Running stage cost sum J_stage [-] *)
    rMPC_TerminalCost           : REAL := 0.0;    (* Terminal cost J_term [-] *)
    rMPC_ControlCostAccum       : REAL := 0.0;    (* Control move cost J_du [-] *)
    rMPC_Umin_1                 : REAL := 0.50;   (* Core power lower limit [kW] *)
    rMPC_Umax_1                 : REAL := 6.00;   (* Core power upper limit [kW] *)
    rMPC_Umin_2                 : REAL := 0.20;   (* Ring power lower limit [kW] *)
    rMPC_Umax_2                 : REAL := 2.00;   (* Ring power upper limit [kW] *)
    rMPC_Umin_3                 : REAL := 80.0;   (* Scan velocity lower limit [mm/s] *)
    rMPC_Umax_3                 : REAL := 650.0;  (* Scan velocity upper limit [mm/s] *)
    rMPC_Umin_4                 : REAL := 2.50;   (* Clamp pressure lower limit [bar] *)
    rMPC_Umax_4                 : REAL := 8.50;   (* Clamp pressure upper limit [bar] *)
    rMPC_SlewMax_1              : REAL := 0.18;   (* Max Core power delta per scan [kW] *)
    rMPC_SlewMax_2              : REAL := 0.12;   (* Max Ring power delta per scan [kW] *)
    rMPC_SlewMax_3              : REAL := 12.0;   (* Max Scan vel delta per scan [mm/s] *)
    rMPC_SlewMax_4              : REAL := 0.25;   (* Max Clamp press delta per scan [bar] *)
    rMPC_ActiveCmdCore_kW       : REAL := 0.0;    (* Slew-limited active core cmd [kW] *)
    rMPC_ActiveCmdRing_kW       : REAL := 0.0;    (* Slew-limited active ring cmd [kW] *)
    rMPC_ActiveCmdVel_mm_s      : REAL := 280.0;  (* Slew-limited active vel cmd [mm/s] *)
    rMPC_ActiveCmdPress_bar     : REAL := 5.5;    (* Slew-limited active press cmd [bar] *)

    (* ======================================================================== *)
    (* 17-STATE OMAC PACKML FINITE STATE MACHINE & TRAJECTORY SEQUENCER         *)
    (* ======================================================================== *)
    iFSM_State                  : INT  := 2;      (* 0..17 PackML State (init=2 Stopped) *)
    iFSM_PrevState              : INT  := 2;      (* Previous scan PackML state [-] *)
    iFSM_ExecSubState           : INT  := 0;      (* Execute sub-stage [0..10] *)
    rFSM_StateDwell_ms          : REAL := 0.0;    (* Elapsed time in current PackML state [ms] *)
    rFSM_SubStateDwell_ms       : REAL := 0.0;    (* Elapsed time in Execute sub-stage [ms] *)
    rFSM_PackCycleTimer_ms      : REAL := 0.0;    (* Active CTP pack cycle elapsed time [ms] *)
    rFSM_SeamProgress_pct       : REAL := 0.0;    (* Current busbar weld path completion [%] *)
    rFSM_WobblePhase_rad        : REAL := 0.0;    (* Circular/infinity wobble phase [rad] *)
    rFSM_TabLength_mm           : REAL := 28.0;   (* Nominal busbar weld seam length [mm] *)
    rFSM_TabOriginX_mm          : REAL := 0.0;    (* Active cell tab X origin in field [mm] *)
    rFSM_TabOriginY_mm          : REAL := 0.0;    (* Active cell tab Y origin in field [mm] *)
    rFSM_RampFactor             : REAL := 0.0;    (* Laser ramp-in/crater-fill scale [0..1] *)
    rFSM_TabDepthAccum_um       : REAL := 0.0;    (* Running sum of OCT depth over tab [um] *)
    iFSM_TabDepthSamples        : INT  := 0;      (* Sample counter over active tab [-] *)
    rFSM_TabMeanDepth_um        : REAL := 0.0;    (* Mean verified keyhole depth on tab [um] *)
    rFSM_PackMeanDepthAccum_um  : REAL := 0.0;    (* Pack-wide mean OCT depth accumulator [um] *)
    rFSM_PackMeanForceAccum_kN  : REAL := 0.0;    (* Pack-wide mean clamp force accum [kN] *)
    iFSM_PassedTabsCount        : INT  := 0;      (* Tabs passing OCT post-weld criteria [-] *)
    iFSM_FailedTabsCount        : INT  := 0;      (* Tabs failing OCT post-weld criteria [-] *)
    bFSM_TabPassFlag            : BOOL := FALSE;  (* Current tab pass/fail verdict [-] *)
    bFSM_PackCompleteLatch      : BOOL := FALSE;  (* All CTP pack tabs welded latch [-] *)

    (* ======================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER ALARM MATRIX (16 TAGS x HH/H/L/LL + DEADBAND)   *)
    (* ======================================================================== *)
    (* ALM01_KeyholeDepth: OCT Keyhole Penetration Depth [um] *)
    rALM01_KeyholeDepth_HH_Lim     : REAL := 1950.0;
    rALM01_KeyholeDepth_H_Lim      : REAL := 1750.0;
    rALM01_KeyholeDepth_L_Lim      : REAL := 1150.0;
    rALM01_KeyholeDepth_LL_Lim     : REAL := 950.0;
    rALM01_KeyholeDepth_Deadband   : REAL := 35.0;
    rALM01_KeyholeDepth_Debounce_ms: REAL := 25.0;
    rALM01_KeyholeDepth_TmrHH_ms   : REAL := 0.0;
    rALM01_KeyholeDepth_TmrH_ms    : REAL := 0.0;
    rALM01_KeyholeDepth_TmrL_ms    : REAL := 0.0;
    rALM01_KeyholeDepth_TmrLL_ms   : REAL := 0.0;
    bALM01_KeyholeDepth_HH         : BOOL := FALSE;
    bALM01_KeyholeDepth_H          : BOOL := FALSE;
    bALM01_KeyholeDepth_L          : BOOL := FALSE;
    bALM01_KeyholeDepth_LL         : BOOL := FALSE;
    bALM01_KeyholeDepth_Ack        : BOOL := TRUE;
    bALM01_KeyholeDepth_Shelved    : BOOL := FALSE;
    iALM01_KeyholeDepth_Priority   : INT  := 0;
    (* ALM02_MeltPoolTemp: Coaxial Melt Pool Temp [deg C] *)
    rALM02_MeltPoolTemp_HH_Lim     : REAL := 1950.0;
    rALM02_MeltPoolTemp_H_Lim      : REAL := 1680.0;
    rALM02_MeltPoolTemp_L_Lim      : REAL := 950.0;
    rALM02_MeltPoolTemp_LL_Lim     : REAL := 720.0;
    rALM02_MeltPoolTemp_Deadband   : REAL := 25.0;
    rALM02_MeltPoolTemp_Debounce_ms: REAL := 20.0;
    rALM02_MeltPoolTemp_TmrHH_ms   : REAL := 0.0;
    rALM02_MeltPoolTemp_TmrH_ms    : REAL := 0.0;
    rALM02_MeltPoolTemp_TmrL_ms    : REAL := 0.0;
    rALM02_MeltPoolTemp_TmrLL_ms   : REAL := 0.0;
    bALM02_MeltPoolTemp_HH         : BOOL := FALSE;
    bALM02_MeltPoolTemp_H          : BOOL := FALSE;
    bALM02_MeltPoolTemp_L          : BOOL := FALSE;
    bALM02_MeltPoolTemp_LL         : BOOL := FALSE;
    bALM02_MeltPoolTemp_Ack        : BOOL := TRUE;
    bALM02_MeltPoolTemp_Shelved    : BOOL := FALSE;
    iALM02_MeltPoolTemp_Priority   : INT  := 0;
    (* ALM03_ClampForce: Cell Terminal Clamp Force [kN] *)
    rALM03_ClampForce_HH_Lim     : REAL := 3.20;
    rALM03_ClampForce_H_Lim      : REAL := 2.65;
    rALM03_ClampForce_L_Lim      : REAL := 0.95;
    rALM03_ClampForce_LL_Lim     : REAL := 0.65;
    rALM03_ClampForce_Deadband   : REAL := 0.05;
    rALM03_ClampForce_Debounce_ms: REAL := 30.0;
    rALM03_ClampForce_TmrHH_ms   : REAL := 0.0;
    rALM03_ClampForce_TmrH_ms    : REAL := 0.0;
    rALM03_ClampForce_TmrL_ms    : REAL := 0.0;
    rALM03_ClampForce_TmrLL_ms   : REAL := 0.0;
    bALM03_ClampForce_HH         : BOOL := FALSE;
    bALM03_ClampForce_H          : BOOL := FALSE;
    bALM03_ClampForce_L          : BOOL := FALSE;
    bALM03_ClampForce_LL         : BOOL := FALSE;
    bALM03_ClampForce_Ack        : BOOL := TRUE;
    bALM03_ClampForce_Shelved    : BOOL := FALSE;
    iALM03_ClampForce_Priority   : INT  := 0;
    (* ALM04_ClampPress: Pneumatic Manifold Pressure [bar] *)
    rALM04_ClampPress_HH_Lim     : REAL := 8.20;
    rALM04_ClampPress_H_Lim      : REAL := 7.40;
    rALM04_ClampPress_L_Lim      : REAL := 4.10;
    rALM04_ClampPress_LL_Lim     : REAL := 3.20;
    rALM04_ClampPress_Deadband   : REAL := 0.15;
    rALM04_ClampPress_Debounce_ms: REAL := 40.0;
    rALM04_ClampPress_TmrHH_ms   : REAL := 0.0;
    rALM04_ClampPress_TmrH_ms    : REAL := 0.0;
    rALM04_ClampPress_TmrL_ms    : REAL := 0.0;
    rALM04_ClampPress_TmrLL_ms   : REAL := 0.0;
    bALM04_ClampPress_HH         : BOOL := FALSE;
    bALM04_ClampPress_H          : BOOL := FALSE;
    bALM04_ClampPress_L          : BOOL := FALSE;
    bALM04_ClampPress_LL         : BOOL := FALSE;
    bALM04_ClampPress_Ack        : BOOL := TRUE;
    bALM04_ClampPress_Shelved    : BOOL := FALSE;
    iALM04_ClampPress_Priority   : INT  := 0;
    (* ALM05_CorePower: Core Fiber Laser Power [kW] *)
    rALM05_CorePower_HH_Lim     : REAL := 7.40;
    rALM05_CorePower_H_Lim      : REAL := 6.50;
    rALM05_CorePower_L_Lim      : REAL := 0.40;
    rALM05_CorePower_LL_Lim     : REAL := 0.15;
    rALM05_CorePower_Deadband   : REAL := 0.10;
    rALM05_CorePower_Debounce_ms: REAL := 15.0;
    rALM05_CorePower_TmrHH_ms   : REAL := 0.0;
    rALM05_CorePower_TmrH_ms    : REAL := 0.0;
    rALM05_CorePower_TmrL_ms    : REAL := 0.0;
    rALM05_CorePower_TmrLL_ms   : REAL := 0.0;
    bALM05_CorePower_HH         : BOOL := FALSE;
    bALM05_CorePower_H          : BOOL := FALSE;
    bALM05_CorePower_L          : BOOL := FALSE;
    bALM05_CorePower_LL         : BOOL := FALSE;
    bALM05_CorePower_Ack        : BOOL := TRUE;
    bALM05_CorePower_Shelved    : BOOL := FALSE;
    iALM05_CorePower_Priority   : INT  := 0;
    (* ALM06_RingPower: Ring Fiber Laser Power [kW] *)
    rALM06_RingPower_HH_Lim     : REAL := 2.25;
    rALM06_RingPower_H_Lim      : REAL := 2.05;
    rALM06_RingPower_L_Lim      : REAL := 0.15;
    rALM06_RingPower_LL_Lim     : REAL := 0.05;
    rALM06_RingPower_Deadband   : REAL := 0.05;
    rALM06_RingPower_Debounce_ms: REAL := 15.0;
    rALM06_RingPower_TmrHH_ms   : REAL := 0.0;
    rALM06_RingPower_TmrH_ms    : REAL := 0.0;
    rALM06_RingPower_TmrL_ms    : REAL := 0.0;
    rALM06_RingPower_TmrLL_ms   : REAL := 0.0;
    bALM06_RingPower_HH         : BOOL := FALSE;
    bALM06_RingPower_H          : BOOL := FALSE;
    bALM06_RingPower_L          : BOOL := FALSE;
    bALM06_RingPower_LL         : BOOL := FALSE;
    bALM06_RingPower_Ack        : BOOL := TRUE;
    bALM06_RingPower_Shelved    : BOOL := FALSE;
    iALM06_RingPower_Priority   : INT  := 0;
    (* ALM07_BackRefl: 1070nm Laser Back-Reflection [W] *)
    rALM07_BackRefl_HH_Lim     : REAL := 450.0;
    rALM07_BackRefl_H_Lim      : REAL := 280.0;
    rALM07_BackRefl_L_Lim      : REAL := -1.0;
    rALM07_BackRefl_LL_Lim     : REAL := -5.0;
    rALM07_BackRefl_Deadband   : REAL := 15.0;
    rALM07_BackRefl_Debounce_ms: REAL := 10.0;
    rALM07_BackRefl_TmrHH_ms   : REAL := 0.0;
    rALM07_BackRefl_TmrH_ms    : REAL := 0.0;
    rALM07_BackRefl_TmrL_ms    : REAL := 0.0;
    rALM07_BackRefl_TmrLL_ms   : REAL := 0.0;
    bALM07_BackRefl_HH         : BOOL := FALSE;
    bALM07_BackRefl_H          : BOOL := FALSE;
    bALM07_BackRefl_L          : BOOL := FALSE;
    bALM07_BackRefl_LL         : BOOL := FALSE;
    bALM07_BackRefl_Ack        : BOOL := TRUE;
    bALM07_BackRefl_Shelved    : BOOL := FALSE;
    iALM07_BackRefl_Priority   : INT  := 0;
    (* ALM08_CoverGlassT: Cover-Glass Temperature [deg C] *)
    rALM08_CoverGlassT_HH_Lim     : REAL := 72.0;
    rALM08_CoverGlassT_H_Lim      : REAL := 58.0;
    rALM08_CoverGlassT_L_Lim      : REAL := 12.0;
    rALM08_CoverGlassT_LL_Lim     : REAL := 5.0;
    rALM08_CoverGlassT_Deadband   : REAL := 2.0;
    rALM08_CoverGlassT_Debounce_ms: REAL := 150.0;
    rALM08_CoverGlassT_TmrHH_ms   : REAL := 0.0;
    rALM08_CoverGlassT_TmrH_ms    : REAL := 0.0;
    rALM08_CoverGlassT_TmrL_ms    : REAL := 0.0;
    rALM08_CoverGlassT_TmrLL_ms   : REAL := 0.0;
    bALM08_CoverGlassT_HH         : BOOL := FALSE;
    bALM08_CoverGlassT_H          : BOOL := FALSE;
    bALM08_CoverGlassT_L          : BOOL := FALSE;
    bALM08_CoverGlassT_LL         : BOOL := FALSE;
    bALM08_CoverGlassT_Ack        : BOOL := TRUE;
    bALM08_CoverGlassT_Shelved    : BOOL := FALSE;
    iALM08_CoverGlassT_Priority   : INT  := 0;
    (* ALM09_CoverScatter: Cover-Glass Scatter Loss [%] *)
    rALM09_CoverScatter_HH_Lim     : REAL := 18.0;
    rALM09_CoverScatter_H_Lim      : REAL := 10.0;
    rALM09_CoverScatter_L_Lim      : REAL := -1.0;
    rALM09_CoverScatter_LL_Lim     : REAL := -2.0;
    rALM09_CoverScatter_Deadband   : REAL := 0.8;
    rALM09_CoverScatter_Debounce_ms: REAL := 100.0;
    rALM09_CoverScatter_TmrHH_ms   : REAL := 0.0;
    rALM09_CoverScatter_TmrH_ms    : REAL := 0.0;
    rALM09_CoverScatter_TmrL_ms    : REAL := 0.0;
    rALM09_CoverScatter_TmrLL_ms   : REAL := 0.0;
    bALM09_CoverScatter_HH         : BOOL := FALSE;
    bALM09_CoverScatter_H          : BOOL := FALSE;
    bALM09_CoverScatter_L          : BOOL := FALSE;
    bALM09_CoverScatter_LL         : BOOL := FALSE;
    bALM09_CoverScatter_Ack        : BOOL := TRUE;
    bALM09_CoverScatter_Shelved    : BOOL := FALSE;
    iALM09_CoverScatter_Priority   : INT  := 0;
    (* ALM10_ChillerFlow: Resonator Coolant Flow [L/min] *)
    rALM10_ChillerFlow_HH_Lim     : REAL := 85.0;
    rALM10_ChillerFlow_H_Lim      : REAL := 72.0;
    rALM10_ChillerFlow_L_Lim      : REAL := 28.0;
    rALM10_ChillerFlow_LL_Lim     : REAL := 22.0;
    rALM10_ChillerFlow_Deadband   : REAL := 1.5;
    rALM10_ChillerFlow_Debounce_ms: REAL := 80.0;
    rALM10_ChillerFlow_TmrHH_ms   : REAL := 0.0;
    rALM10_ChillerFlow_TmrH_ms    : REAL := 0.0;
    rALM10_ChillerFlow_TmrL_ms    : REAL := 0.0;
    rALM10_ChillerFlow_TmrLL_ms   : REAL := 0.0;
    bALM10_ChillerFlow_HH         : BOOL := FALSE;
    bALM10_ChillerFlow_H          : BOOL := FALSE;
    bALM10_ChillerFlow_L          : BOOL := FALSE;
    bALM10_ChillerFlow_LL         : BOOL := FALSE;
    bALM10_ChillerFlow_Ack        : BOOL := TRUE;
    bALM10_ChillerFlow_Shelved    : BOOL := FALSE;
    iALM10_ChillerFlow_Priority   : INT  := 0;
    (* ALM11_ChillerTemp: Resonator Coolant Temp [deg C] *)
    rALM11_ChillerTemp_HH_Lim     : REAL := 32.0;
    rALM11_ChillerTemp_H_Lim      : REAL := 27.5;
    rALM11_ChillerTemp_L_Lim      : REAL := 16.0;
    rALM11_ChillerTemp_LL_Lim     : REAL := 12.0;
    rALM11_ChillerTemp_Deadband   : REAL := 0.5;
    rALM11_ChillerTemp_Debounce_ms: REAL := 120.0;
    rALM11_ChillerTemp_TmrHH_ms   : REAL := 0.0;
    rALM11_ChillerTemp_TmrH_ms    : REAL := 0.0;
    rALM11_ChillerTemp_TmrL_ms    : REAL := 0.0;
    rALM11_ChillerTemp_TmrLL_ms   : REAL := 0.0;
    bALM11_ChillerTemp_HH         : BOOL := FALSE;
    bALM11_ChillerTemp_H          : BOOL := FALSE;
    bALM11_ChillerTemp_L          : BOOL := FALSE;
    bALM11_ChillerTemp_LL         : BOOL := FALSE;
    bALM11_ChillerTemp_Ack        : BOOL := TRUE;
    bALM11_ChillerTemp_Shelved    : BOOL := FALSE;
    iALM11_ChillerTemp_Priority   : INT  := 0;
    (* ALM12_TerminalGap: Busbar-Terminal Air Gap [um] *)
    rALM12_TerminalGap_HH_Lim     : REAL := 220.0;
    rALM12_TerminalGap_H_Lim      : REAL := 140.0;
    rALM12_TerminalGap_L_Lim      : REAL := -10.0;
    rALM12_TerminalGap_LL_Lim     : REAL := -20.0;
    rALM12_TerminalGap_Deadband   : REAL := 8.0;
    rALM12_TerminalGap_Debounce_ms: REAL := 20.0;
    rALM12_TerminalGap_TmrHH_ms   : REAL := 0.0;
    rALM12_TerminalGap_TmrH_ms    : REAL := 0.0;
    rALM12_TerminalGap_TmrL_ms    : REAL := 0.0;
    rALM12_TerminalGap_TmrLL_ms   : REAL := 0.0;
    bALM12_TerminalGap_HH         : BOOL := FALSE;
    bALM12_TerminalGap_H          : BOOL := FALSE;
    bALM12_TerminalGap_L          : BOOL := FALSE;
    bALM12_TerminalGap_LL         : BOOL := FALSE;
    bALM12_TerminalGap_Ack        : BOOL := TRUE;
    bALM12_TerminalGap_Shelved    : BOOL := FALSE;
    iALM12_TerminalGap_Priority   : INT  := 0;
    (* ALM13_PlasmaVolt: Plasma Emission Photodiode [V] *)
    rALM13_PlasmaVolt_HH_Lim     : REAL := 9.20;
    rALM13_PlasmaVolt_H_Lim      : REAL := 7.80;
    rALM13_PlasmaVolt_L_Lim      : REAL := 0.30;
    rALM13_PlasmaVolt_LL_Lim     : REAL := 0.10;
    rALM13_PlasmaVolt_Deadband   : REAL := 0.20;
    rALM13_PlasmaVolt_Debounce_ms: REAL := 15.0;
    rALM13_PlasmaVolt_TmrHH_ms   : REAL := 0.0;
    rALM13_PlasmaVolt_TmrH_ms    : REAL := 0.0;
    rALM13_PlasmaVolt_TmrL_ms    : REAL := 0.0;
    rALM13_PlasmaVolt_TmrLL_ms   : REAL := 0.0;
    bALM13_PlasmaVolt_HH         : BOOL := FALSE;
    bALM13_PlasmaVolt_H          : BOOL := FALSE;
    bALM13_PlasmaVolt_L          : BOOL := FALSE;
    bALM13_PlasmaVolt_LL         : BOOL := FALSE;
    bALM13_PlasmaVolt_Ack        : BOOL := TRUE;
    bALM13_PlasmaVolt_Shelved    : BOOL := FALSE;
    iALM13_PlasmaVolt_Priority   : INT  := 0;
    (* ALM14_SpatterRate: High-Speed Spatter Rate [Hz] *)
    rALM14_SpatterRate_HH_Lim     : REAL := 850.0;
    rALM14_SpatterRate_H_Lim      : REAL := 420.0;
    rALM14_SpatterRate_L_Lim      : REAL := -1.0;
    rALM14_SpatterRate_LL_Lim     : REAL := -5.0;
    rALM14_SpatterRate_Deadband   : REAL := 25.0;
    rALM14_SpatterRate_Debounce_ms: REAL := 20.0;
    rALM14_SpatterRate_TmrHH_ms   : REAL := 0.0;
    rALM14_SpatterRate_TmrH_ms    : REAL := 0.0;
    rALM14_SpatterRate_TmrL_ms    : REAL := 0.0;
    rALM14_SpatterRate_TmrLL_ms   : REAL := 0.0;
    bALM14_SpatterRate_HH         : BOOL := FALSE;
    bALM14_SpatterRate_H          : BOOL := FALSE;
    bALM14_SpatterRate_L          : BOOL := FALSE;
    bALM14_SpatterRate_LL         : BOOL := FALSE;
    bALM14_SpatterRate_Ack        : BOOL := TRUE;
    bALM14_SpatterRate_Shelved    : BOOL := FALSE;
    iALM14_SpatterRate_Priority   : INT  := 0;
    (* ALM15_ShieldFlow: Shielding Gas Flow [L/min] *)
    rALM15_ShieldFlow_HH_Lim     : REAL := 42.0;
    rALM15_ShieldFlow_H_Lim      : REAL := 35.0;
    rALM15_ShieldFlow_L_Lim      : REAL := 14.0;
    rALM15_ShieldFlow_LL_Lim     : REAL := 10.0;
    rALM15_ShieldFlow_Deadband   : REAL := 1.0;
    rALM15_ShieldFlow_Debounce_ms: REAL := 60.0;
    rALM15_ShieldFlow_TmrHH_ms   : REAL := 0.0;
    rALM15_ShieldFlow_TmrH_ms    : REAL := 0.0;
    rALM15_ShieldFlow_TmrL_ms    : REAL := 0.0;
    rALM15_ShieldFlow_TmrLL_ms   : REAL := 0.0;
    bALM15_ShieldFlow_HH         : BOOL := FALSE;
    bALM15_ShieldFlow_H          : BOOL := FALSE;
    bALM15_ShieldFlow_L          : BOOL := FALSE;
    bALM15_ShieldFlow_LL         : BOOL := FALSE;
    bALM15_ShieldFlow_Ack        : BOOL := TRUE;
    bALM15_ShieldFlow_Shelved    : BOOL := FALSE;
    iALM15_ShieldFlow_Priority   : INT  := 0;
    (* ALM16_FumeExtractDP: HEPA Extraction dP [Pa] *)
    rALM16_FumeExtractDP_HH_Lim     : REAL := 2800.0;
    rALM16_FumeExtractDP_H_Lim      : REAL := 2200.0;
    rALM16_FumeExtractDP_L_Lim      : REAL := 650.0;
    rALM16_FumeExtractDP_LL_Lim     : REAL := 420.0;
    rALM16_FumeExtractDP_Deadband   : REAL := 35.0;
    rALM16_FumeExtractDP_Debounce_ms: REAL := 100.0;
    rALM16_FumeExtractDP_TmrHH_ms   : REAL := 0.0;
    rALM16_FumeExtractDP_TmrH_ms    : REAL := 0.0;
    rALM16_FumeExtractDP_TmrL_ms    : REAL := 0.0;
    rALM16_FumeExtractDP_TmrLL_ms   : REAL := 0.0;
    bALM16_FumeExtractDP_HH         : BOOL := FALSE;
    bALM16_FumeExtractDP_H          : BOOL := FALSE;
    bALM16_FumeExtractDP_L          : BOOL := FALSE;
    bALM16_FumeExtractDP_LL         : BOOL := FALSE;
    bALM16_FumeExtractDP_Ack        : BOOL := TRUE;
    bALM16_FumeExtractDP_Shelved    : BOOL := FALSE;
    iALM16_FumeExtractDP_Priority   : INT  := 0;

    (* ======================================================================== *)
    (* ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED SYSTEM (SIF) VARIABLES        *)
    (* ======================================================================== *)
    rSafe_EStopDiscrep_ms       : REAL := 0.0;    (* E-Stop dual-channel skew timer [ms] *)
    rSafe_DoorDiscrep_ms        : REAL := 0.0;    (* Enclosure door dual-channel skew [ms] *)
    rSafe_ShutterDiscrep_ms     : REAL := 0.0;    (* Beam shutter dual-channel skew [ms] *)
    rSafe_ContactorEDM_Tmr_ms   : REAL := 0.0;    (* Contactor EDM verification timer [ms] *)
    rSafe_StopCat1Ramp_ms       : REAL := 0.0;    (* Safe Stop Cat 1 ramp-down timer [ms] *)
    bSafe_EStopFault            : BOOL := FALSE;  (* E-Stop tripped or cross-short fault [-] *)
    bSafe_DoorFault             : BOOL := FALSE;  (* Enclosure door open or OSSD fault [-] *)
    bSafe_ShutterFault          : BOOL := FALSE;  (* Safety beam shutter position fault [-] *)
    bSafe_EDMFault              : BOOL := FALSE;  (* Redundant contactor weld/EDM fault [-] *)
    bSafe_FumeFault             : BOOL := FALSE;  (* Plume HEPA ventilation interlock fault [-] *)
    bSafe_ChillerFault          : BOOL := FALSE;  (* Optical thermal interlock fault [-] *)
    bSafe_TripLatch             : BOOL := FALSE;  (* Master Cat 4 PL e trip latch [-] *)

    (* ======================================================================== *)
    (* ROLLING 50-PACK STATISTICAL PROCESS CONTROL (SPC) Cpk BUFFERS            *)
    (* ======================================================================== *)
    arSPC_DepthHistory_um       : ARRAY[1..50] OF REAL; (* 50-pack OCT depth buffer [um] *)
    arSPC_ForceHistory_kN       : ARRAY[1..50] OF REAL; (* 50-pack clamp force buffer [kN] *)
    arSPC_EnergyHistory_J       : ARRAY[1..50] OF REAL; (* 50-pack tab weld energy [J] *)
    iSPC_WriteIdx               : INT  := 1;      (* Circular SPC ring buffer index [1..50] *)
    iSPC_SampleCount            : INT  := 0;      (* Active populated pack count [0..50] *)
    rSPC_DepthMean_um           : REAL := 1450.0; (* Mean keyhole depth [um] *)
    rSPC_DepthStdDev_um         : REAL := 25.0;   (* Std deviation keyhole depth [um] *)
    rSPC_DepthUSL_um            : REAL := 1700.0; (* Upper spec limit keyhole depth [um] *)
    rSPC_DepthLSL_um            : REAL := 1200.0; (* Lower spec limit keyhole depth [um] *)
    rSPC_ForceMean_kN           : REAL := 1.80;   (* Mean terminal clamp force [kN] *)
    rSPC_ForceStdDev_kN         : REAL := 0.05;   (* Std deviation clamp force [kN] *)
    rSPC_ForceUSL_kN            : REAL := 2.40;   (* Upper spec limit clamp force [kN] *)
    rSPC_ForceLSL_kN            : REAL := 1.20;   (* Lower spec limit clamp force [kN] *)
    iLoopIdx                    : INT  := 1;      (* General deterministic loop index [-] *)
    rTempAccumA                 : REAL := 0.0;    (* Scratchpad real accumulator A [-] *)
    rTempAccumB                 : REAL := 0.0;    (* Scratchpad real accumulator B [-] *)
    rTempSumSqA                 : REAL := 0.0;    (* Scratchpad variance sum A [-] *)
    rTempSumSqB                 : REAL := 0.0;    (* Scratchpad variance sum B [-] *)
    bPrevPackComplete           : BOOL := FALSE;  (* Edge trigger for SPC pack commit [-] *)
END_VAR

(* ============================================================================ *)
(* EXECUTION BODY: DETERMINISTIC SCAN TIME NORMALIZATION & INITIALIZATION     *)
(* ============================================================================ *)
IF rSampleTime_ms >= 0.25 AND rSampleTime_ms <= 50.0 THEN
    rDt_s := rSampleTime_ms * 0.001;
ELSE
    rDt_s := 0.001;
END_IF;
rScanClock_s := rScanClock_s + rDt_s;

IF bFirstScanInit THEN
    rX_State_1 := 0.0;
    rX_State_2 := 25.0;
    rX_State_3 := 0.0;
    rX_State_4 := 25.0;
    rX_State_5 := 0.0;
    rX_State_6 := 45.0;
    rX_State_7 := 0.0;
    rX_State_8 := 0.0;
    FOR iLoopIdx := 1 TO 50 DO
        arSPC_DepthHistory_um[iLoopIdx] := 1450.0;
        arSPC_ForceHistory_kN[iLoopIdx] := 1.80;
        arSPC_EnergyHistory_J[iLoopIdx] := 185.0;
    END_FOR;
    iSPC_SampleCount := 0;
    iSPC_WriteIdx := 1;
    bFirstScanInit := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          & BUMPLESS DEGRADATION ACROSS 4 CRITICAL CTP SENSOR TRIADS          *)
(* ============================================================================ *)

(* ---------------------------------------------------------------------------- *)
(* TMR TRIAD 1: Pneumatic Cell Terminal Clamping Force LVDT [kN] *)
(* Range Bounds: [0.000, 5.000] kN | Discrepancy Dwell: 40.0 ms *)
(* ---------------------------------------------------------------------------- *)
(* Step 1.1.1: Out-of-Range & Wire-Break Validation for Channels A, B, C *)
IF (rClamp_ForceChA_kN < 0.0000) OR (rClamp_ForceChA_kN > 5.0000) THEN
    bTMR1_FaultChA := TRUE;
ELSE
    IF ABS(rClamp_ForceChA_kN - rTMR1_PrevA) <= 0.000100 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR1_FreezeTimerA_ms := rTMR1_FreezeTimerA_ms + rSampleTime_ms;
        ELSE
            rTMR1_FreezeTimerA_ms := 0.0;
        END_IF;
    ELSE
        rTMR1_FreezeTimerA_ms := 0.0;
    END_IF;
    IF rTMR1_FreezeTimerA_ms >= 1500.0 THEN
        bTMR1_FaultChA := TRUE;
    END_IF;
END_IF;
rTMR1_PrevA := rClamp_ForceChA_kN;

IF (rClamp_ForceChB_kN < 0.0000) OR (rClamp_ForceChB_kN > 5.0000) THEN
    bTMR1_FaultChB := TRUE;
ELSE
    IF ABS(rClamp_ForceChB_kN - rTMR1_PrevB) <= 0.000100 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR1_FreezeTimerB_ms := rTMR1_FreezeTimerB_ms + rSampleTime_ms;
        ELSE
            rTMR1_FreezeTimerB_ms := 0.0;
        END_IF;
    ELSE
        rTMR1_FreezeTimerB_ms := 0.0;
    END_IF;
    IF rTMR1_FreezeTimerB_ms >= 1500.0 THEN
        bTMR1_FaultChB := TRUE;
    END_IF;
END_IF;
rTMR1_PrevB := rClamp_ForceChB_kN;

IF (rClamp_ForceChC_kN < 0.0000) OR (rClamp_ForceChC_kN > 5.0000) THEN
    bTMR1_FaultChC := TRUE;
ELSE
    IF ABS(rClamp_ForceChC_kN - rTMR1_PrevC) <= 0.000100 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR1_FreezeTimerC_ms := rTMR1_FreezeTimerC_ms + rSampleTime_ms;
        ELSE
            rTMR1_FreezeTimerC_ms := 0.0;
        END_IF;
    ELSE
        rTMR1_FreezeTimerC_ms := 0.0;
    END_IF;
    IF rTMR1_FreezeTimerC_ms >= 1500.0 THEN
        bTMR1_FaultChC := TRUE;
    END_IF;
END_IF;
rTMR1_PrevC := rClamp_ForceChC_kN;

(* Step 1.1.2: Pairwise Cross-Channel Discrepancy Detection & Debounce Timers *)
rTMR1_DeltaAB := ABS(rClamp_ForceChA_kN - rClamp_ForceChB_kN);
rTMR1_DeltaBC := ABS(rClamp_ForceChB_kN - rClamp_ForceChC_kN);
rTMR1_DeltaCA := ABS(rClamp_ForceChC_kN - rClamp_ForceChA_kN);

IF rTMR1_DeltaAB > rTMR1_DiscrepLimit THEN
    rTMR1_TimerAB_ms := rTMR1_TimerAB_ms + rSampleTime_ms;
ELSE
    rTMR1_TimerAB_ms := MAX(0.0, rTMR1_TimerAB_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR1_DeltaBC > rTMR1_DiscrepLimit THEN
    rTMR1_TimerBC_ms := rTMR1_TimerBC_ms + rSampleTime_ms;
ELSE
    rTMR1_TimerBC_ms := MAX(0.0, rTMR1_TimerBC_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR1_DeltaCA > rTMR1_DiscrepLimit THEN
    rTMR1_TimerCA_ms := rTMR1_TimerCA_ms + rSampleTime_ms;
ELSE
    rTMR1_TimerCA_ms := MAX(0.0, rTMR1_TimerCA_ms - (2.0 * rSampleTime_ms));
END_IF;

(* Step 1.1.3: Fault Isolation via 2oo3 Cross-Pair Discrepancy Logic *)
IF (rTMR1_TimerAB_ms >= 40.0) AND (rTMR1_TimerCA_ms >= 40.0) AND (rTMR1_TimerBC_ms < 40.0) THEN
    bTMR1_FaultChA := TRUE;
END_IF;
IF (rTMR1_TimerAB_ms >= 40.0) AND (rTMR1_TimerBC_ms >= 40.0) AND (rTMR1_TimerCA_ms < 40.0) THEN
    bTMR1_FaultChB := TRUE;
END_IF;
IF (rTMR1_TimerBC_ms >= 40.0) AND (rTMR1_TimerCA_ms >= 40.0) AND (rTMR1_TimerAB_ms < 40.0) THEN
    bTMR1_FaultChC := TRUE;
END_IF;

(* Operator Reset Recovery if Channel Returns Within Physical Range & Coherence *)
IF bCmdReset OR bCmdClear THEN
    IF (rClamp_ForceChA_kN >= 0.0000) AND (rClamp_ForceChA_kN <= 5.0000) THEN
        bTMR1_FaultChA := FALSE;
        rTMR1_FreezeTimerA_ms := 0.0;
    END_IF;
    IF (rClamp_ForceChB_kN >= 0.0000) AND (rClamp_ForceChB_kN <= 5.0000) THEN
        bTMR1_FaultChB := FALSE;
        rTMR1_FreezeTimerB_ms := 0.0;
    END_IF;
    IF (rClamp_ForceChC_kN >= 0.0000) AND (rClamp_ForceChC_kN <= 5.0000) THEN
        bTMR1_FaultChC := FALSE;
        rTMR1_FreezeTimerC_ms := 0.0;
    END_IF;
    rTMR1_TimerAB_ms := 0.0;
    rTMR1_TimerBC_ms := 0.0;
    rTMR1_TimerCA_ms := 0.0;
END_IF;

(* Step 1.1.4: Exact 2oo3 Median Voting & Bumpless Graceful Degradation *)
IF (NOT bTMR1_FaultChA) AND (NOT bTMR1_FaultChB) AND (NOT bTMR1_FaultChC) THEN
    iTMR1_VoteMode := 3; (* Full 2oo3 TMR Median Selection *)
    IF (rClamp_ForceChA_kN <= rClamp_ForceChB_kN AND rClamp_ForceChB_kN <= rClamp_ForceChC_kN) OR (rClamp_ForceChC_kN <= rClamp_ForceChB_kN AND rClamp_ForceChB_kN <= rClamp_ForceChA_kN) THEN
        rTMR1_ValOut := rClamp_ForceChB_kN;
    ELSIF (rClamp_ForceChB_kN <= rClamp_ForceChA_kN AND rClamp_ForceChA_kN <= rClamp_ForceChC_kN) OR (rClamp_ForceChC_kN <= rClamp_ForceChA_kN AND rClamp_ForceChA_kN <= rClamp_ForceChB_kN) THEN
        rTMR1_ValOut := rClamp_ForceChA_kN;
    ELSE
        rTMR1_ValOut := rClamp_ForceChC_kN;
    END_IF;
    rTMR1_LastGood := rTMR1_ValOut;
    rTMR1_HealthScore_pct := 100.0 - MIN(15.0, (rTMR1_DeltaAB + rTMR1_DeltaBC + rTMR1_DeltaCA) * 0.05);
ELSIF (NOT bTMR1_FaultChA) AND (NOT bTMR1_FaultChB) AND bTMR1_FaultChC THEN
    iTMR1_VoteMode := 2; (* Degraded 1oo2 AB Averaging w/ Bumpless Blend *)
    IF rTMR1_TimerAB_ms < 40.0 THEN
        rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_ForceChA_kN + rClamp_ForceChB_kN)) - rTMR1_LastGood);
        rTMR1_LastGood := rTMR1_ValOut;
        rTMR1_HealthScore_pct := 66.7;
    ELSE
        iTMR1_VoteMode := 0;
        rTMR1_ValOut := rTMR1_LastGood;
        rTMR1_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR1_FaultChB) AND (NOT bTMR1_FaultChC) AND bTMR1_FaultChA THEN
    iTMR1_VoteMode := 2; (* Degraded 1oo2 BC Averaging w/ Bumpless Blend *)
    IF rTMR1_TimerBC_ms < 40.0 THEN
        rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_ForceChB_kN + rClamp_ForceChC_kN)) - rTMR1_LastGood);
        rTMR1_LastGood := rTMR1_ValOut;
        rTMR1_HealthScore_pct := 66.7;
    ELSE
        iTMR1_VoteMode := 0;
        rTMR1_ValOut := rTMR1_LastGood;
        rTMR1_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR1_FaultChA) AND (NOT bTMR1_FaultChC) AND bTMR1_FaultChB THEN
    iTMR1_VoteMode := 2; (* Degraded 1oo2 AC Averaging w/ Bumpless Blend *)
    IF rTMR1_TimerCA_ms < 40.0 THEN
        rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_ForceChA_kN + rClamp_ForceChC_kN)) - rTMR1_LastGood);
        rTMR1_LastGood := rTMR1_ValOut;
        rTMR1_HealthScore_pct := 66.7;
    ELSE
        iTMR1_VoteMode := 0;
        rTMR1_ValOut := rTMR1_LastGood;
        rTMR1_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR1_FaultChA) AND bTMR1_FaultChB AND bTMR1_FaultChC THEN
    iTMR1_VoteMode := 1; (* Degraded 1oo1 Channel A Only *)
    rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * (rClamp_ForceChA_kN - rTMR1_LastGood);
    rTMR1_LastGood := rTMR1_ValOut;
    rTMR1_HealthScore_pct := 33.3;
ELSIF bTMR1_FaultChA AND (NOT bTMR1_FaultChB) AND bTMR1_FaultChC THEN
    iTMR1_VoteMode := 1; (* Degraded 1oo1 Channel B Only *)
    rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * (rClamp_ForceChB_kN - rTMR1_LastGood);
    rTMR1_LastGood := rTMR1_ValOut;
    rTMR1_HealthScore_pct := 33.3;
ELSIF bTMR1_FaultChA AND bTMR1_FaultChB AND (NOT bTMR1_FaultChC) THEN
    iTMR1_VoteMode := 1; (* Degraded 1oo1 Channel C Only *)
    rTMR1_ValOut := rTMR1_LastGood + rTMR_DegradeBlendAlpha * (rClamp_ForceChC_kN - rTMR1_LastGood);
    rTMR1_LastGood := rTMR1_ValOut;
    rTMR1_HealthScore_pct := 33.3;
ELSE
    iTMR1_VoteMode := 0; (* Complete Triad Loss - Fail-Safe Hold *)
    IF rTMR1_LastGood > 0.0000 THEN
        rTMR1_ValOut := rTMR1_LastGood;
    ELSE
        rTMR1_ValOut := 0.0000;
    END_IF;
    rTMR1_HealthScore_pct := 0.0;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* TMR TRIAD 2: Coaxial OCT Keyhole Vapor Capillary Depth Profiler (< 10 um) [um] *)
(* Range Bounds: [-50.000, 3500.000] um | Discrepancy Dwell: 15.0 ms *)
(* ---------------------------------------------------------------------------- *)
(* Step 1.2.1: Out-of-Range & Wire-Break Validation for Channels A, B, C *)
IF (rOCT_KeyholeDepthChA_um < -50.0000) OR (rOCT_KeyholeDepthChA_um > 3500.0000) THEN
    bTMR2_FaultChA := TRUE;
ELSE
    IF ABS(rOCT_KeyholeDepthChA_um - rTMR2_PrevA) <= 0.050000 THEN
        IF bLaserEmissionActive THEN
            rTMR2_FreezeTimerA_ms := rTMR2_FreezeTimerA_ms + rSampleTime_ms;
        ELSE
            rTMR2_FreezeTimerA_ms := 0.0;
        END_IF;
    ELSE
        rTMR2_FreezeTimerA_ms := 0.0;
    END_IF;
    IF rTMR2_FreezeTimerA_ms >= 250.0 THEN
        bTMR2_FaultChA := TRUE;
    END_IF;
END_IF;
rTMR2_PrevA := rOCT_KeyholeDepthChA_um;

IF (rOCT_KeyholeDepthChB_um < -50.0000) OR (rOCT_KeyholeDepthChB_um > 3500.0000) THEN
    bTMR2_FaultChB := TRUE;
ELSE
    IF ABS(rOCT_KeyholeDepthChB_um - rTMR2_PrevB) <= 0.050000 THEN
        IF bLaserEmissionActive THEN
            rTMR2_FreezeTimerB_ms := rTMR2_FreezeTimerB_ms + rSampleTime_ms;
        ELSE
            rTMR2_FreezeTimerB_ms := 0.0;
        END_IF;
    ELSE
        rTMR2_FreezeTimerB_ms := 0.0;
    END_IF;
    IF rTMR2_FreezeTimerB_ms >= 250.0 THEN
        bTMR2_FaultChB := TRUE;
    END_IF;
END_IF;
rTMR2_PrevB := rOCT_KeyholeDepthChB_um;

IF (rOCT_KeyholeDepthChC_um < -50.0000) OR (rOCT_KeyholeDepthChC_um > 3500.0000) THEN
    bTMR2_FaultChC := TRUE;
ELSE
    IF ABS(rOCT_KeyholeDepthChC_um - rTMR2_PrevC) <= 0.050000 THEN
        IF bLaserEmissionActive THEN
            rTMR2_FreezeTimerC_ms := rTMR2_FreezeTimerC_ms + rSampleTime_ms;
        ELSE
            rTMR2_FreezeTimerC_ms := 0.0;
        END_IF;
    ELSE
        rTMR2_FreezeTimerC_ms := 0.0;
    END_IF;
    IF rTMR2_FreezeTimerC_ms >= 250.0 THEN
        bTMR2_FaultChC := TRUE;
    END_IF;
END_IF;
rTMR2_PrevC := rOCT_KeyholeDepthChC_um;

(* Step 1.2.2: Pairwise Cross-Channel Discrepancy Detection & Debounce Timers *)
rTMR2_DeltaAB := ABS(rOCT_KeyholeDepthChA_um - rOCT_KeyholeDepthChB_um);
rTMR2_DeltaBC := ABS(rOCT_KeyholeDepthChB_um - rOCT_KeyholeDepthChC_um);
rTMR2_DeltaCA := ABS(rOCT_KeyholeDepthChC_um - rOCT_KeyholeDepthChA_um);

IF rTMR2_DeltaAB > rTMR2_DiscrepLimit THEN
    rTMR2_TimerAB_ms := rTMR2_TimerAB_ms + rSampleTime_ms;
ELSE
    rTMR2_TimerAB_ms := MAX(0.0, rTMR2_TimerAB_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR2_DeltaBC > rTMR2_DiscrepLimit THEN
    rTMR2_TimerBC_ms := rTMR2_TimerBC_ms + rSampleTime_ms;
ELSE
    rTMR2_TimerBC_ms := MAX(0.0, rTMR2_TimerBC_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR2_DeltaCA > rTMR2_DiscrepLimit THEN
    rTMR2_TimerCA_ms := rTMR2_TimerCA_ms + rSampleTime_ms;
ELSE
    rTMR2_TimerCA_ms := MAX(0.0, rTMR2_TimerCA_ms - (2.0 * rSampleTime_ms));
END_IF;

(* Step 1.2.3: Fault Isolation via 2oo3 Cross-Pair Discrepancy Logic *)
IF (rTMR2_TimerAB_ms >= 15.0) AND (rTMR2_TimerCA_ms >= 15.0) AND (rTMR2_TimerBC_ms < 15.0) THEN
    bTMR2_FaultChA := TRUE;
END_IF;
IF (rTMR2_TimerAB_ms >= 15.0) AND (rTMR2_TimerBC_ms >= 15.0) AND (rTMR2_TimerCA_ms < 15.0) THEN
    bTMR2_FaultChB := TRUE;
END_IF;
IF (rTMR2_TimerBC_ms >= 15.0) AND (rTMR2_TimerCA_ms >= 15.0) AND (rTMR2_TimerAB_ms < 15.0) THEN
    bTMR2_FaultChC := TRUE;
END_IF;

(* Operator Reset Recovery if Channel Returns Within Physical Range & Coherence *)
IF bCmdReset OR bCmdClear THEN
    IF (rOCT_KeyholeDepthChA_um >= -50.0000) AND (rOCT_KeyholeDepthChA_um <= 3500.0000) THEN
        bTMR2_FaultChA := FALSE;
        rTMR2_FreezeTimerA_ms := 0.0;
    END_IF;
    IF (rOCT_KeyholeDepthChB_um >= -50.0000) AND (rOCT_KeyholeDepthChB_um <= 3500.0000) THEN
        bTMR2_FaultChB := FALSE;
        rTMR2_FreezeTimerB_ms := 0.0;
    END_IF;
    IF (rOCT_KeyholeDepthChC_um >= -50.0000) AND (rOCT_KeyholeDepthChC_um <= 3500.0000) THEN
        bTMR2_FaultChC := FALSE;
        rTMR2_FreezeTimerC_ms := 0.0;
    END_IF;
    rTMR2_TimerAB_ms := 0.0;
    rTMR2_TimerBC_ms := 0.0;
    rTMR2_TimerCA_ms := 0.0;
END_IF;

(* Step 1.2.4: Exact 2oo3 Median Voting & Bumpless Graceful Degradation *)
IF (NOT bTMR2_FaultChA) AND (NOT bTMR2_FaultChB) AND (NOT bTMR2_FaultChC) THEN
    iTMR2_VoteMode := 3; (* Full 2oo3 TMR Median Selection *)
    IF (rOCT_KeyholeDepthChA_um <= rOCT_KeyholeDepthChB_um AND rOCT_KeyholeDepthChB_um <= rOCT_KeyholeDepthChC_um) OR (rOCT_KeyholeDepthChC_um <= rOCT_KeyholeDepthChB_um AND rOCT_KeyholeDepthChB_um <= rOCT_KeyholeDepthChA_um) THEN
        rTMR2_ValOut := rOCT_KeyholeDepthChB_um;
    ELSIF (rOCT_KeyholeDepthChB_um <= rOCT_KeyholeDepthChA_um AND rOCT_KeyholeDepthChA_um <= rOCT_KeyholeDepthChC_um) OR (rOCT_KeyholeDepthChC_um <= rOCT_KeyholeDepthChA_um AND rOCT_KeyholeDepthChA_um <= rOCT_KeyholeDepthChB_um) THEN
        rTMR2_ValOut := rOCT_KeyholeDepthChA_um;
    ELSE
        rTMR2_ValOut := rOCT_KeyholeDepthChC_um;
    END_IF;
    rTMR2_LastGood := rTMR2_ValOut;
    rTMR2_HealthScore_pct := 100.0 - MIN(15.0, (rTMR2_DeltaAB + rTMR2_DeltaBC + rTMR2_DeltaCA) * 0.05);
ELSIF (NOT bTMR2_FaultChA) AND (NOT bTMR2_FaultChB) AND bTMR2_FaultChC THEN
    iTMR2_VoteMode := 2; (* Degraded 1oo2 AB Averaging w/ Bumpless Blend *)
    IF rTMR2_TimerAB_ms < 15.0 THEN
        rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rOCT_KeyholeDepthChA_um + rOCT_KeyholeDepthChB_um)) - rTMR2_LastGood);
        rTMR2_LastGood := rTMR2_ValOut;
        rTMR2_HealthScore_pct := 66.7;
    ELSE
        iTMR2_VoteMode := 0;
        rTMR2_ValOut := rTMR2_LastGood;
        rTMR2_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR2_FaultChB) AND (NOT bTMR2_FaultChC) AND bTMR2_FaultChA THEN
    iTMR2_VoteMode := 2; (* Degraded 1oo2 BC Averaging w/ Bumpless Blend *)
    IF rTMR2_TimerBC_ms < 15.0 THEN
        rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rOCT_KeyholeDepthChB_um + rOCT_KeyholeDepthChC_um)) - rTMR2_LastGood);
        rTMR2_LastGood := rTMR2_ValOut;
        rTMR2_HealthScore_pct := 66.7;
    ELSE
        iTMR2_VoteMode := 0;
        rTMR2_ValOut := rTMR2_LastGood;
        rTMR2_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR2_FaultChA) AND (NOT bTMR2_FaultChC) AND bTMR2_FaultChB THEN
    iTMR2_VoteMode := 2; (* Degraded 1oo2 AC Averaging w/ Bumpless Blend *)
    IF rTMR2_TimerCA_ms < 15.0 THEN
        rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rOCT_KeyholeDepthChA_um + rOCT_KeyholeDepthChC_um)) - rTMR2_LastGood);
        rTMR2_LastGood := rTMR2_ValOut;
        rTMR2_HealthScore_pct := 66.7;
    ELSE
        iTMR2_VoteMode := 0;
        rTMR2_ValOut := rTMR2_LastGood;
        rTMR2_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR2_FaultChA) AND bTMR2_FaultChB AND bTMR2_FaultChC THEN
    iTMR2_VoteMode := 1; (* Degraded 1oo1 Channel A Only *)
    rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * (rOCT_KeyholeDepthChA_um - rTMR2_LastGood);
    rTMR2_LastGood := rTMR2_ValOut;
    rTMR2_HealthScore_pct := 33.3;
ELSIF bTMR2_FaultChA AND (NOT bTMR2_FaultChB) AND bTMR2_FaultChC THEN
    iTMR2_VoteMode := 1; (* Degraded 1oo1 Channel B Only *)
    rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * (rOCT_KeyholeDepthChB_um - rTMR2_LastGood);
    rTMR2_LastGood := rTMR2_ValOut;
    rTMR2_HealthScore_pct := 33.3;
ELSIF bTMR2_FaultChA AND bTMR2_FaultChB AND (NOT bTMR2_FaultChC) THEN
    iTMR2_VoteMode := 1; (* Degraded 1oo1 Channel C Only *)
    rTMR2_ValOut := rTMR2_LastGood + rTMR_DegradeBlendAlpha * (rOCT_KeyholeDepthChC_um - rTMR2_LastGood);
    rTMR2_LastGood := rTMR2_ValOut;
    rTMR2_HealthScore_pct := 33.3;
ELSE
    iTMR2_VoteMode := 0; (* Complete Triad Loss - Fail-Safe Hold *)
    IF rTMR2_LastGood > -50.0000 THEN
        rTMR2_ValOut := rTMR2_LastGood;
    ELSE
        rTMR2_ValOut := 0.0000;
    END_IF;
    rTMR2_HealthScore_pct := 0.0;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* TMR TRIAD 3: Multi-Channel Coaxial High-Speed Melt Pool IR Pyrometer [deg C] *)
(* Range Bounds: [10.000, 3200.000] deg C | Discrepancy Dwell: 20.0 ms *)
(* ---------------------------------------------------------------------------- *)
(* Step 1.3.1: Out-of-Range & Wire-Break Validation for Channels A, B, C *)
IF (rPyro_MeltTempChA_degC < 10.0000) OR (rPyro_MeltTempChA_degC > 3200.0000) THEN
    bTMR3_FaultChA := TRUE;
ELSE
    IF ABS(rPyro_MeltTempChA_degC - rTMR3_PrevA) <= 0.100000 THEN
        IF bLaserEmissionActive THEN
            rTMR3_FreezeTimerA_ms := rTMR3_FreezeTimerA_ms + rSampleTime_ms;
        ELSE
            rTMR3_FreezeTimerA_ms := 0.0;
        END_IF;
    ELSE
        rTMR3_FreezeTimerA_ms := 0.0;
    END_IF;
    IF rTMR3_FreezeTimerA_ms >= 300.0 THEN
        bTMR3_FaultChA := TRUE;
    END_IF;
END_IF;
rTMR3_PrevA := rPyro_MeltTempChA_degC;

IF (rPyro_MeltTempChB_degC < 10.0000) OR (rPyro_MeltTempChB_degC > 3200.0000) THEN
    bTMR3_FaultChB := TRUE;
ELSE
    IF ABS(rPyro_MeltTempChB_degC - rTMR3_PrevB) <= 0.100000 THEN
        IF bLaserEmissionActive THEN
            rTMR3_FreezeTimerB_ms := rTMR3_FreezeTimerB_ms + rSampleTime_ms;
        ELSE
            rTMR3_FreezeTimerB_ms := 0.0;
        END_IF;
    ELSE
        rTMR3_FreezeTimerB_ms := 0.0;
    END_IF;
    IF rTMR3_FreezeTimerB_ms >= 300.0 THEN
        bTMR3_FaultChB := TRUE;
    END_IF;
END_IF;
rTMR3_PrevB := rPyro_MeltTempChB_degC;

IF (rPyro_MeltTempChC_degC < 10.0000) OR (rPyro_MeltTempChC_degC > 3200.0000) THEN
    bTMR3_FaultChC := TRUE;
ELSE
    IF ABS(rPyro_MeltTempChC_degC - rTMR3_PrevC) <= 0.100000 THEN
        IF bLaserEmissionActive THEN
            rTMR3_FreezeTimerC_ms := rTMR3_FreezeTimerC_ms + rSampleTime_ms;
        ELSE
            rTMR3_FreezeTimerC_ms := 0.0;
        END_IF;
    ELSE
        rTMR3_FreezeTimerC_ms := 0.0;
    END_IF;
    IF rTMR3_FreezeTimerC_ms >= 300.0 THEN
        bTMR3_FaultChC := TRUE;
    END_IF;
END_IF;
rTMR3_PrevC := rPyro_MeltTempChC_degC;

(* Step 1.3.2: Pairwise Cross-Channel Discrepancy Detection & Debounce Timers *)
rTMR3_DeltaAB := ABS(rPyro_MeltTempChA_degC - rPyro_MeltTempChB_degC);
rTMR3_DeltaBC := ABS(rPyro_MeltTempChB_degC - rPyro_MeltTempChC_degC);
rTMR3_DeltaCA := ABS(rPyro_MeltTempChC_degC - rPyro_MeltTempChA_degC);

IF rTMR3_DeltaAB > rTMR3_DiscrepLimit THEN
    rTMR3_TimerAB_ms := rTMR3_TimerAB_ms + rSampleTime_ms;
ELSE
    rTMR3_TimerAB_ms := MAX(0.0, rTMR3_TimerAB_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR3_DeltaBC > rTMR3_DiscrepLimit THEN
    rTMR3_TimerBC_ms := rTMR3_TimerBC_ms + rSampleTime_ms;
ELSE
    rTMR3_TimerBC_ms := MAX(0.0, rTMR3_TimerBC_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR3_DeltaCA > rTMR3_DiscrepLimit THEN
    rTMR3_TimerCA_ms := rTMR3_TimerCA_ms + rSampleTime_ms;
ELSE
    rTMR3_TimerCA_ms := MAX(0.0, rTMR3_TimerCA_ms - (2.0 * rSampleTime_ms));
END_IF;

(* Step 1.3.3: Fault Isolation via 2oo3 Cross-Pair Discrepancy Logic *)
IF (rTMR3_TimerAB_ms >= 20.0) AND (rTMR3_TimerCA_ms >= 20.0) AND (rTMR3_TimerBC_ms < 20.0) THEN
    bTMR3_FaultChA := TRUE;
END_IF;
IF (rTMR3_TimerAB_ms >= 20.0) AND (rTMR3_TimerBC_ms >= 20.0) AND (rTMR3_TimerCA_ms < 20.0) THEN
    bTMR3_FaultChB := TRUE;
END_IF;
IF (rTMR3_TimerBC_ms >= 20.0) AND (rTMR3_TimerCA_ms >= 20.0) AND (rTMR3_TimerAB_ms < 20.0) THEN
    bTMR3_FaultChC := TRUE;
END_IF;

(* Operator Reset Recovery if Channel Returns Within Physical Range & Coherence *)
IF bCmdReset OR bCmdClear THEN
    IF (rPyro_MeltTempChA_degC >= 10.0000) AND (rPyro_MeltTempChA_degC <= 3200.0000) THEN
        bTMR3_FaultChA := FALSE;
        rTMR3_FreezeTimerA_ms := 0.0;
    END_IF;
    IF (rPyro_MeltTempChB_degC >= 10.0000) AND (rPyro_MeltTempChB_degC <= 3200.0000) THEN
        bTMR3_FaultChB := FALSE;
        rTMR3_FreezeTimerB_ms := 0.0;
    END_IF;
    IF (rPyro_MeltTempChC_degC >= 10.0000) AND (rPyro_MeltTempChC_degC <= 3200.0000) THEN
        bTMR3_FaultChC := FALSE;
        rTMR3_FreezeTimerC_ms := 0.0;
    END_IF;
    rTMR3_TimerAB_ms := 0.0;
    rTMR3_TimerBC_ms := 0.0;
    rTMR3_TimerCA_ms := 0.0;
END_IF;

(* Step 1.3.4: Exact 2oo3 Median Voting & Bumpless Graceful Degradation *)
IF (NOT bTMR3_FaultChA) AND (NOT bTMR3_FaultChB) AND (NOT bTMR3_FaultChC) THEN
    iTMR3_VoteMode := 3; (* Full 2oo3 TMR Median Selection *)
    IF (rPyro_MeltTempChA_degC <= rPyro_MeltTempChB_degC AND rPyro_MeltTempChB_degC <= rPyro_MeltTempChC_degC) OR (rPyro_MeltTempChC_degC <= rPyro_MeltTempChB_degC AND rPyro_MeltTempChB_degC <= rPyro_MeltTempChA_degC) THEN
        rTMR3_ValOut := rPyro_MeltTempChB_degC;
    ELSIF (rPyro_MeltTempChB_degC <= rPyro_MeltTempChA_degC AND rPyro_MeltTempChA_degC <= rPyro_MeltTempChC_degC) OR (rPyro_MeltTempChC_degC <= rPyro_MeltTempChA_degC AND rPyro_MeltTempChA_degC <= rPyro_MeltTempChB_degC) THEN
        rTMR3_ValOut := rPyro_MeltTempChA_degC;
    ELSE
        rTMR3_ValOut := rPyro_MeltTempChC_degC;
    END_IF;
    rTMR3_LastGood := rTMR3_ValOut;
    rTMR3_HealthScore_pct := 100.0 - MIN(15.0, (rTMR3_DeltaAB + rTMR3_DeltaBC + rTMR3_DeltaCA) * 0.05);
ELSIF (NOT bTMR3_FaultChA) AND (NOT bTMR3_FaultChB) AND bTMR3_FaultChC THEN
    iTMR3_VoteMode := 2; (* Degraded 1oo2 AB Averaging w/ Bumpless Blend *)
    IF rTMR3_TimerAB_ms < 20.0 THEN
        rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rPyro_MeltTempChA_degC + rPyro_MeltTempChB_degC)) - rTMR3_LastGood);
        rTMR3_LastGood := rTMR3_ValOut;
        rTMR3_HealthScore_pct := 66.7;
    ELSE
        iTMR3_VoteMode := 0;
        rTMR3_ValOut := rTMR3_LastGood;
        rTMR3_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR3_FaultChB) AND (NOT bTMR3_FaultChC) AND bTMR3_FaultChA THEN
    iTMR3_VoteMode := 2; (* Degraded 1oo2 BC Averaging w/ Bumpless Blend *)
    IF rTMR3_TimerBC_ms < 20.0 THEN
        rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rPyro_MeltTempChB_degC + rPyro_MeltTempChC_degC)) - rTMR3_LastGood);
        rTMR3_LastGood := rTMR3_ValOut;
        rTMR3_HealthScore_pct := 66.7;
    ELSE
        iTMR3_VoteMode := 0;
        rTMR3_ValOut := rTMR3_LastGood;
        rTMR3_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR3_FaultChA) AND (NOT bTMR3_FaultChC) AND bTMR3_FaultChB THEN
    iTMR3_VoteMode := 2; (* Degraded 1oo2 AC Averaging w/ Bumpless Blend *)
    IF rTMR3_TimerCA_ms < 20.0 THEN
        rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rPyro_MeltTempChA_degC + rPyro_MeltTempChC_degC)) - rTMR3_LastGood);
        rTMR3_LastGood := rTMR3_ValOut;
        rTMR3_HealthScore_pct := 66.7;
    ELSE
        iTMR3_VoteMode := 0;
        rTMR3_ValOut := rTMR3_LastGood;
        rTMR3_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR3_FaultChA) AND bTMR3_FaultChB AND bTMR3_FaultChC THEN
    iTMR3_VoteMode := 1; (* Degraded 1oo1 Channel A Only *)
    rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * (rPyro_MeltTempChA_degC - rTMR3_LastGood);
    rTMR3_LastGood := rTMR3_ValOut;
    rTMR3_HealthScore_pct := 33.3;
ELSIF bTMR3_FaultChA AND (NOT bTMR3_FaultChB) AND bTMR3_FaultChC THEN
    iTMR3_VoteMode := 1; (* Degraded 1oo1 Channel B Only *)
    rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * (rPyro_MeltTempChB_degC - rTMR3_LastGood);
    rTMR3_LastGood := rTMR3_ValOut;
    rTMR3_HealthScore_pct := 33.3;
ELSIF bTMR3_FaultChA AND bTMR3_FaultChB AND (NOT bTMR3_FaultChC) THEN
    iTMR3_VoteMode := 1; (* Degraded 1oo1 Channel C Only *)
    rTMR3_ValOut := rTMR3_LastGood + rTMR_DegradeBlendAlpha * (rPyro_MeltTempChC_degC - rTMR3_LastGood);
    rTMR3_LastGood := rTMR3_ValOut;
    rTMR3_HealthScore_pct := 33.3;
ELSE
    iTMR3_VoteMode := 0; (* Complete Triad Loss - Fail-Safe Hold *)
    IF rTMR3_LastGood > 10.0000 THEN
        rTMR3_ValOut := rTMR3_LastGood;
    ELSE
        rTMR3_ValOut := 25.0000;
    END_IF;
    rTMR3_HealthScore_pct := 0.0;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* TMR TRIAD 4: Pneumatic Clamping Manifold Supply Pressure [bar] *)
(* Range Bounds: [0.000, 12.000] bar | Discrepancy Dwell: 50.0 ms *)
(* ---------------------------------------------------------------------------- *)
(* Step 1.4.1: Out-of-Range & Wire-Break Validation for Channels A, B, C *)
IF (rClamp_PressChA_bar < 0.0000) OR (rClamp_PressChA_bar > 12.0000) THEN
    bTMR4_FaultChA := TRUE;
ELSE
    IF ABS(rClamp_PressChA_bar - rTMR4_PrevA) <= 0.001000 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR4_FreezeTimerA_ms := rTMR4_FreezeTimerA_ms + rSampleTime_ms;
        ELSE
            rTMR4_FreezeTimerA_ms := 0.0;
        END_IF;
    ELSE
        rTMR4_FreezeTimerA_ms := 0.0;
    END_IF;
    IF rTMR4_FreezeTimerA_ms >= 2000.0 THEN
        bTMR4_FaultChA := TRUE;
    END_IF;
END_IF;
rTMR4_PrevA := rClamp_PressChA_bar;

IF (rClamp_PressChB_bar < 0.0000) OR (rClamp_PressChB_bar > 12.0000) THEN
    bTMR4_FaultChB := TRUE;
ELSE
    IF ABS(rClamp_PressChB_bar - rTMR4_PrevB) <= 0.001000 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR4_FreezeTimerB_ms := rTMR4_FreezeTimerB_ms + rSampleTime_ms;
        ELSE
            rTMR4_FreezeTimerB_ms := 0.0;
        END_IF;
    ELSE
        rTMR4_FreezeTimerB_ms := 0.0;
    END_IF;
    IF rTMR4_FreezeTimerB_ms >= 2000.0 THEN
        bTMR4_FaultChB := TRUE;
    END_IF;
END_IF;
rTMR4_PrevB := rClamp_PressChB_bar;

IF (rClamp_PressChC_bar < 0.0000) OR (rClamp_PressChC_bar > 12.0000) THEN
    bTMR4_FaultChC := TRUE;
ELSE
    IF ABS(rClamp_PressChC_bar - rTMR4_PrevC) <= 0.001000 THEN
        IF bCmdClamp_EngageSolenoid THEN
            rTMR4_FreezeTimerC_ms := rTMR4_FreezeTimerC_ms + rSampleTime_ms;
        ELSE
            rTMR4_FreezeTimerC_ms := 0.0;
        END_IF;
    ELSE
        rTMR4_FreezeTimerC_ms := 0.0;
    END_IF;
    IF rTMR4_FreezeTimerC_ms >= 2000.0 THEN
        bTMR4_FaultChC := TRUE;
    END_IF;
END_IF;
rTMR4_PrevC := rClamp_PressChC_bar;

(* Step 1.4.2: Pairwise Cross-Channel Discrepancy Detection & Debounce Timers *)
rTMR4_DeltaAB := ABS(rClamp_PressChA_bar - rClamp_PressChB_bar);
rTMR4_DeltaBC := ABS(rClamp_PressChB_bar - rClamp_PressChC_bar);
rTMR4_DeltaCA := ABS(rClamp_PressChC_bar - rClamp_PressChA_bar);

IF rTMR4_DeltaAB > rTMR4_DiscrepLimit THEN
    rTMR4_TimerAB_ms := rTMR4_TimerAB_ms + rSampleTime_ms;
ELSE
    rTMR4_TimerAB_ms := MAX(0.0, rTMR4_TimerAB_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR4_DeltaBC > rTMR4_DiscrepLimit THEN
    rTMR4_TimerBC_ms := rTMR4_TimerBC_ms + rSampleTime_ms;
ELSE
    rTMR4_TimerBC_ms := MAX(0.0, rTMR4_TimerBC_ms - (2.0 * rSampleTime_ms));
END_IF;

IF rTMR4_DeltaCA > rTMR4_DiscrepLimit THEN
    rTMR4_TimerCA_ms := rTMR4_TimerCA_ms + rSampleTime_ms;
ELSE
    rTMR4_TimerCA_ms := MAX(0.0, rTMR4_TimerCA_ms - (2.0 * rSampleTime_ms));
END_IF;

(* Step 1.4.3: Fault Isolation via 2oo3 Cross-Pair Discrepancy Logic *)
IF (rTMR4_TimerAB_ms >= 50.0) AND (rTMR4_TimerCA_ms >= 50.0) AND (rTMR4_TimerBC_ms < 50.0) THEN
    bTMR4_FaultChA := TRUE;
END_IF;
IF (rTMR4_TimerAB_ms >= 50.0) AND (rTMR4_TimerBC_ms >= 50.0) AND (rTMR4_TimerCA_ms < 50.0) THEN
    bTMR4_FaultChB := TRUE;
END_IF;
IF (rTMR4_TimerBC_ms >= 50.0) AND (rTMR4_TimerCA_ms >= 50.0) AND (rTMR4_TimerAB_ms < 50.0) THEN
    bTMR4_FaultChC := TRUE;
END_IF;

(* Operator Reset Recovery if Channel Returns Within Physical Range & Coherence *)
IF bCmdReset OR bCmdClear THEN
    IF (rClamp_PressChA_bar >= 0.0000) AND (rClamp_PressChA_bar <= 12.0000) THEN
        bTMR4_FaultChA := FALSE;
        rTMR4_FreezeTimerA_ms := 0.0;
    END_IF;
    IF (rClamp_PressChB_bar >= 0.0000) AND (rClamp_PressChB_bar <= 12.0000) THEN
        bTMR4_FaultChB := FALSE;
        rTMR4_FreezeTimerB_ms := 0.0;
    END_IF;
    IF (rClamp_PressChC_bar >= 0.0000) AND (rClamp_PressChC_bar <= 12.0000) THEN
        bTMR4_FaultChC := FALSE;
        rTMR4_FreezeTimerC_ms := 0.0;
    END_IF;
    rTMR4_TimerAB_ms := 0.0;
    rTMR4_TimerBC_ms := 0.0;
    rTMR4_TimerCA_ms := 0.0;
END_IF;

(* Step 1.4.4: Exact 2oo3 Median Voting & Bumpless Graceful Degradation *)
IF (NOT bTMR4_FaultChA) AND (NOT bTMR4_FaultChB) AND (NOT bTMR4_FaultChC) THEN
    iTMR4_VoteMode := 3; (* Full 2oo3 TMR Median Selection *)
    IF (rClamp_PressChA_bar <= rClamp_PressChB_bar AND rClamp_PressChB_bar <= rClamp_PressChC_bar) OR (rClamp_PressChC_bar <= rClamp_PressChB_bar AND rClamp_PressChB_bar <= rClamp_PressChA_bar) THEN
        rTMR4_ValOut := rClamp_PressChB_bar;
    ELSIF (rClamp_PressChB_bar <= rClamp_PressChA_bar AND rClamp_PressChA_bar <= rClamp_PressChC_bar) OR (rClamp_PressChC_bar <= rClamp_PressChA_bar AND rClamp_PressChA_bar <= rClamp_PressChB_bar) THEN
        rTMR4_ValOut := rClamp_PressChA_bar;
    ELSE
        rTMR4_ValOut := rClamp_PressChC_bar;
    END_IF;
    rTMR4_LastGood := rTMR4_ValOut;
    rTMR4_HealthScore_pct := 100.0 - MIN(15.0, (rTMR4_DeltaAB + rTMR4_DeltaBC + rTMR4_DeltaCA) * 0.05);
ELSIF (NOT bTMR4_FaultChA) AND (NOT bTMR4_FaultChB) AND bTMR4_FaultChC THEN
    iTMR4_VoteMode := 2; (* Degraded 1oo2 AB Averaging w/ Bumpless Blend *)
    IF rTMR4_TimerAB_ms < 50.0 THEN
        rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_PressChA_bar + rClamp_PressChB_bar)) - rTMR4_LastGood);
        rTMR4_LastGood := rTMR4_ValOut;
        rTMR4_HealthScore_pct := 66.7;
    ELSE
        iTMR4_VoteMode := 0;
        rTMR4_ValOut := rTMR4_LastGood;
        rTMR4_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR4_FaultChB) AND (NOT bTMR4_FaultChC) AND bTMR4_FaultChA THEN
    iTMR4_VoteMode := 2; (* Degraded 1oo2 BC Averaging w/ Bumpless Blend *)
    IF rTMR4_TimerBC_ms < 50.0 THEN
        rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_PressChB_bar + rClamp_PressChC_bar)) - rTMR4_LastGood);
        rTMR4_LastGood := rTMR4_ValOut;
        rTMR4_HealthScore_pct := 66.7;
    ELSE
        iTMR4_VoteMode := 0;
        rTMR4_ValOut := rTMR4_LastGood;
        rTMR4_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR4_FaultChA) AND (NOT bTMR4_FaultChC) AND bTMR4_FaultChB THEN
    iTMR4_VoteMode := 2; (* Degraded 1oo2 AC Averaging w/ Bumpless Blend *)
    IF rTMR4_TimerCA_ms < 50.0 THEN
        rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * (rClamp_PressChA_bar + rClamp_PressChC_bar)) - rTMR4_LastGood);
        rTMR4_LastGood := rTMR4_ValOut;
        rTMR4_HealthScore_pct := 66.7;
    ELSE
        iTMR4_VoteMode := 0;
        rTMR4_ValOut := rTMR4_LastGood;
        rTMR4_HealthScore_pct := 0.0;
    END_IF;
ELSIF (NOT bTMR4_FaultChA) AND bTMR4_FaultChB AND bTMR4_FaultChC THEN
    iTMR4_VoteMode := 1; (* Degraded 1oo1 Channel A Only *)
    rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * (rClamp_PressChA_bar - rTMR4_LastGood);
    rTMR4_LastGood := rTMR4_ValOut;
    rTMR4_HealthScore_pct := 33.3;
ELSIF bTMR4_FaultChA AND (NOT bTMR4_FaultChB) AND bTMR4_FaultChC THEN
    iTMR4_VoteMode := 1; (* Degraded 1oo1 Channel B Only *)
    rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * (rClamp_PressChB_bar - rTMR4_LastGood);
    rTMR4_LastGood := rTMR4_ValOut;
    rTMR4_HealthScore_pct := 33.3;
ELSIF bTMR4_FaultChA AND bTMR4_FaultChB AND (NOT bTMR4_FaultChC) THEN
    iTMR4_VoteMode := 1; (* Degraded 1oo1 Channel C Only *)
    rTMR4_ValOut := rTMR4_LastGood + rTMR_DegradeBlendAlpha * (rClamp_PressChC_bar - rTMR4_LastGood);
    rTMR4_LastGood := rTMR4_ValOut;
    rTMR4_HealthScore_pct := 33.3;
ELSE
    iTMR4_VoteMode := 0; (* Complete Triad Loss - Fail-Safe Hold *)
    IF rTMR4_LastGood > 0.0000 THEN
        rTMR4_ValOut := rTMR4_LastGood;
    ELSE
        rTMR4_ValOut := 0.0000;
    END_IF;
    rTMR4_HealthScore_pct := 0.0;
END_IF;

(* Map Voted Outputs to External Diagnostics & State-Space Measurement Vector *)
rVotedClampForce_kN := rTMR1_ValOut;
rVotedClampPress_bar := rTMR4_ValOut;
rY_Meas_1 := rTMR2_ValOut; (* Voted OCT Keyhole Depth [um] *)
rY_Meas_2 := rTMR3_ValOut; (* Voted Melt Pool Temp [deg C] *)
rY_Meas_3 := rTMR1_ValOut; (* Voted LVDT Clamp Force [kN] *)
rY_Meas_4 := (rCoverGlassTemp_degC - 25.0) * 1.45 + (rCoverGlassScatter_pct * 2.10); (* Cover-glass thermal focal drift [um] *)

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION         *)
(*          y_hat[k] = C*x[k] + D*u[k]                                          *)
(*          x[k+1]   = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])             *)
(* ============================================================================ *)

(* Step 2.1: Latch Active Control Input Vector u[1..4] from Feedback/Actuators *)
rU_Input_1 := rLaserCorePowerFb_kW;     (* Core 1070nm beam optical power [kW] *)
rU_Input_2 := rLaserRingPowerFb_kW;     (* Ring 1070nm beam optical power [kW] *)
IF rCmdGalvo_ScanVel_mm_s >= 1.0 THEN
    rU_Input_3 := rCmdGalvo_ScanVel_mm_s; (* Active galvo vector scan speed [mm/s] *)
ELSE
    rU_Input_3 := 1.0;
END_IF;
rU_Input_4 := rTMR4_ValOut;             (* Voted pneumatic clamp pressure [bar] *)

(* Step 2.2: First-Principles 1070 nm Fiber Laser-Material Physics Coupling *)
rPhys_LineEnergy_J_mm := ((rU_Input_1 + rU_Input_2) * 1000.0) / MAX(10.0, rU_Input_3); (* [J/mm] *)
IF (rU_Input_1 + rU_Input_2) > 0.05 THEN
    rPhys_CoreRingRatio_pct := (rU_Input_1 / (rU_Input_1 + rU_Input_2)) * 100.0; (* [%] *)
ELSE
    rPhys_CoreRingRatio_pct := 75.0;
END_IF;
(* Beer-Lambert Plasma Plume Attenuation: alpha = 1 - exp(-k_pl * V_plasma) *)
rPhys_BeerLambertAtten_pct := (1.0 - EXP(-0.085 * MAX(0.0, rPyro_PlasmaEmission_V))) * 100.0; (* [%] *)
(* Clausius-Clapeyron Keyhole Vapor Recoil Pressure Approximation [bar] *)
IF rTMR3_ValOut > 1200.0 THEN
    rPhys_RecoilPressure_bar := 1.013 * EXP(4.65 * (1.0 - (2450.0 / MAX(1200.0, rTMR3_ValOut)))); (* [bar] *)
ELSE
    rPhys_RecoilPressure_bar := 0.0;
END_IF;
(* Keyhole Aspect Ratio = Depth[um] / Effective Core Spot Diameter (80 um) *)
rPhys_KeyholeAspectRatio := MAX(0.0, rX_State_1) / 80.0; (* [-] *)
(* Optical Cover-Glass Thermal Lensing Focal Shift [mm] *)
rPhys_ThermalLensShift_mm := (rCoverGlassTemp_degC - 25.0) * 0.0042 + (rCoverGlassScatter_pct * 0.0115); (* [mm] *)
(* Composite Spatter Ejection Risk Index [%] *)
rPhys_SpatterRiskIndex_pct := MIN(100.0, MAX(0.0, (rPyro_SpatterEvents_Hz * 0.11) + (rX_State_6 * 0.28) + (rPhys_CoreRingRatio_pct - 68.0) * 0.45)); (* [%] *)

(* Step 2.3: Explicit Unrolled Output Observation Matrix Product y_hat[k] = C*x[k] + D*u[k] *)
(* Output 1: Predicted OCT Keyhole Depth [um] *)
rY_Hat_1 := ((rC_1_1 * rX_State_1) + (rC_1_2 * rX_State_2) + (rC_1_3 * rX_State_3) + (rC_1_4 * rX_State_4) + (rC_1_5 * rX_State_5) + (rC_1_6 * rX_State_6) + (rC_1_7 * rX_State_7) + (rC_1_8 * rX_State_8)) + ((rD_1_1 * rU_Input_1) + (rD_1_2 * rU_Input_2) + (rD_1_3 * rU_Input_3) + (rD_1_4 * rU_Input_4));
rY_Innov_1 := rY_Meas_1 - rY_Hat_1;
(* Output 2: Predicted Melt Pool Temperature [deg C] *)
rY_Hat_2 := ((rC_2_1 * rX_State_1) + (rC_2_2 * rX_State_2) + (rC_2_3 * rX_State_3) + (rC_2_4 * rX_State_4) + (rC_2_5 * rX_State_5) + (rC_2_6 * rX_State_6) + (rC_2_7 * rX_State_7) + (rC_2_8 * rX_State_8)) + ((rD_2_1 * rU_Input_1) + (rD_2_2 * rU_Input_2) + (rD_2_3 * rU_Input_3) + (rD_2_4 * rU_Input_4));
rY_Innov_2 := rY_Meas_2 - rY_Hat_2;
(* Output 3: Predicted LVDT Clamp Force [kN] *)
rY_Hat_3 := ((rC_3_1 * rX_State_1) + (rC_3_2 * rX_State_2) + (rC_3_3 * rX_State_3) + (rC_3_4 * rX_State_4) + (rC_3_5 * rX_State_5) + (rC_3_6 * rX_State_6) + (rC_3_7 * rX_State_7) + (rC_3_8 * rX_State_8)) + ((rD_3_1 * rU_Input_1) + (rD_3_2 * rU_Input_2) + (rD_3_3 * rU_Input_3) + (rD_3_4 * rU_Input_4));
rY_Innov_3 := rY_Meas_3 - rY_Hat_3;
(* Output 4: Predicted Galvo Thermal Z-Drift [um] *)
rY_Hat_4 := ((rC_4_1 * rX_State_1) + (rC_4_2 * rX_State_2) + (rC_4_3 * rX_State_3) + (rC_4_4 * rX_State_4) + (rC_4_5 * rX_State_5) + (rC_4_6 * rX_State_6) + (rC_4_7 * rX_State_7) + (rC_4_8 * rX_State_8)) + ((rD_4_1 * rU_Input_1) + (rD_4_2 * rU_Input_2) + (rD_4_3 * rU_Input_3) + (rD_4_4 * rU_Input_4));
rY_Innov_4 := rY_Meas_4 - rY_Hat_4;

(* Step 2.4: Explicit Unrolled State Transition Matrix Product (A * x[k]) *)
(* State Row 1: Keyhole Vapor Capillary Depth [um] *)
rAx_Term_1 := (rA_1_1 * rX_State_1) + (rA_1_2 * rX_State_2) + (rA_1_3 * rX_State_3) + (rA_1_4 * rX_State_4)
            + (rA_1_5 * rX_State_5) + (rA_1_6 * rX_State_6) + (rA_1_7 * rX_State_7) + (rA_1_8 * rX_State_8);
(* State Row 2: Melt Pool Surface Temperature [deg C] *)
rAx_Term_2 := (rA_2_1 * rX_State_1) + (rA_2_2 * rX_State_2) + (rA_2_3 * rX_State_3) + (rA_2_4 * rX_State_4)
            + (rA_2_5 * rX_State_5) + (rA_2_6 * rX_State_6) + (rA_2_7 * rX_State_7) + (rA_2_8 * rX_State_8);
(* State Row 3: Core Beam Absorbed Energy Density [J/mm^2] *)
rAx_Term_3 := (rA_3_1 * rX_State_1) + (rA_3_2 * rX_State_2) + (rA_3_3 * rX_State_3) + (rA_3_4 * rX_State_4)
            + (rA_3_5 * rX_State_5) + (rA_3_6 * rX_State_6) + (rA_3_7 * rX_State_7) + (rA_3_8 * rX_State_8);
(* State Row 4: Ring Beam Pre-Heating Thermal Field [deg C] *)
rAx_Term_4 := (rA_4_1 * rX_State_1) + (rA_4_2 * rX_State_2) + (rA_4_3 * rX_State_3) + (rA_4_4 * rX_State_4)
            + (rA_4_5 * rX_State_5) + (rA_4_6 * rX_State_6) + (rA_4_7 * rX_State_7) + (rA_4_8 * rX_State_8);
(* State Row 5: Metal Vapor Plasma Plume Attenuation [%] *)
rAx_Term_5 := (rA_5_1 * rX_State_1) + (rA_5_2 * rX_State_2) + (rA_5_3 * rX_State_3) + (rA_5_4 * rX_State_4)
            + (rA_5_5 * rX_State_5) + (rA_5_6 * rX_State_6) + (rA_5_7 * rX_State_7) + (rA_5_8 * rX_State_8);
(* State Row 6: Residual Busbar-to-Terminal Air Gap [um] *)
rAx_Term_6 := (rA_6_1 * rX_State_1) + (rA_6_2 * rX_State_2) + (rA_6_3 * rX_State_3) + (rA_6_4 * rX_State_4)
            + (rA_6_5 * rX_State_5) + (rA_6_6 * rX_State_6) + (rA_6_7 * rX_State_7) + (rA_6_8 * rX_State_8);
(* State Row 7: Effective Pneumatic Clamp Force [kN] *)
rAx_Term_7 := (rA_7_1 * rX_State_1) + (rA_7_2 * rX_State_2) + (rA_7_3 * rX_State_3) + (rA_7_4 * rX_State_4)
            + (rA_7_5 * rX_State_5) + (rA_7_6 * rX_State_6) + (rA_7_7 * rX_State_7) + (rA_7_8 * rX_State_8);
(* State Row 8: Cover-Glass Thermal Lensing Z-Focus Drift [um] *)
rAx_Term_8 := (rA_8_1 * rX_State_1) + (rA_8_2 * rX_State_2) + (rA_8_3 * rX_State_3) + (rA_8_4 * rX_State_4)
            + (rA_8_5 * rX_State_5) + (rA_8_6 * rX_State_6) + (rA_8_7 * rX_State_7) + (rA_8_8 * rX_State_8);

(* Step 2.5: Explicit Unrolled Control Input Coupling Matrix Product (B * u[k]) *)
rBu_Term_1 := (rB_1_1 * rU_Input_1) + (rB_1_2 * rU_Input_2) + (rB_1_3 * rU_Input_3) + (rB_1_4 * rU_Input_4);
rBu_Term_2 := (rB_2_1 * rU_Input_1) + (rB_2_2 * rU_Input_2) + (rB_2_3 * rU_Input_3) + (rB_2_4 * rU_Input_4);
rBu_Term_3 := (rB_3_1 * rU_Input_1) + (rB_3_2 * rU_Input_2) + (rB_3_3 * rU_Input_3) + (rB_3_4 * rU_Input_4);
rBu_Term_4 := (rB_4_1 * rU_Input_1) + (rB_4_2 * rU_Input_2) + (rB_4_3 * rU_Input_3) + (rB_4_4 * rU_Input_4);
rBu_Term_5 := (rB_5_1 * rU_Input_1) + (rB_5_2 * rU_Input_2) + (rB_5_3 * rU_Input_3) + (rB_5_4 * rU_Input_4);
rBu_Term_6 := (rB_6_1 * rU_Input_1) + (rB_6_2 * rU_Input_2) + (rB_6_3 * rU_Input_3) + (rB_6_4 * rU_Input_4);
rBu_Term_7 := (rB_7_1 * rU_Input_1) + (rB_7_2 * rU_Input_2) + (rB_7_3 * rU_Input_3) + (rB_7_4 * rU_Input_4);
rBu_Term_8 := (rB_8_1 * rU_Input_1) + (rB_8_2 * rU_Input_2) + (rB_8_3 * rU_Input_3) + (rB_8_4 * rU_Input_4);

(* Step 2.6: Explicit Unrolled Luenberger Observer Innovation Correction (L * e[k]) *)
rLe_Term_1 := (rL_1_1 * rY_Innov_1) + (rL_1_2 * rY_Innov_2) + (rL_1_3 * rY_Innov_3) + (rL_1_4 * rY_Innov_4);
rLe_Term_2 := (rL_2_1 * rY_Innov_1) + (rL_2_2 * rY_Innov_2) + (rL_2_3 * rY_Innov_3) + (rL_2_4 * rY_Innov_4);
rLe_Term_3 := (rL_3_1 * rY_Innov_1) + (rL_3_2 * rY_Innov_2) + (rL_3_3 * rY_Innov_3) + (rL_3_4 * rY_Innov_4);
rLe_Term_4 := (rL_4_1 * rY_Innov_1) + (rL_4_2 * rY_Innov_2) + (rL_4_3 * rY_Innov_3) + (rL_4_4 * rY_Innov_4);
rLe_Term_5 := (rL_5_1 * rY_Innov_1) + (rL_5_2 * rY_Innov_2) + (rL_5_3 * rY_Innov_3) + (rL_5_4 * rY_Innov_4);
rLe_Term_6 := (rL_6_1 * rY_Innov_1) + (rL_6_2 * rY_Innov_2) + (rL_6_3 * rY_Innov_3) + (rL_6_4 * rY_Innov_4);
rLe_Term_7 := (rL_7_1 * rY_Innov_1) + (rL_7_2 * rY_Innov_2) + (rL_7_3 * rY_Innov_3) + (rL_7_4 * rY_Innov_4);
rLe_Term_8 := (rL_8_1 * rY_Innov_1) + (rL_8_2 * rY_Innov_2) + (rL_8_3 * rY_Innov_3) + (rL_8_4 * rY_Innov_4);

(* Step 2.7: Discrete-Time State Vector Propagation x[k+1] = Ax + Bu + Le & Physical Clamping *)
rX_Next_1 := rAx_Term_1 + rBu_Term_1 + rLe_Term_1; (* Keyhole Depth [um] *)
IF rX_Next_1 < 0.00 THEN
    rX_Next_1 := 0.00;
ELSIF rX_Next_1 > 3200.00 THEN
    rX_Next_1 := 3200.00;
END_IF;
rX_State_1 := rX_Next_1;
rX_Next_2 := rAx_Term_2 + rBu_Term_2 + rLe_Term_2; (* Melt Pool Temperature [deg C] *)
IF rX_Next_2 < 20.00 THEN
    rX_Next_2 := 20.00;
ELSIF rX_Next_2 > 3100.00 THEN
    rX_Next_2 := 3100.00;
END_IF;
rX_State_2 := rX_Next_2;
rX_Next_3 := rAx_Term_3 + rBu_Term_3 + rLe_Term_3; (* Core Energy Density [J/mm^2] *)
IF rX_Next_3 < 0.00 THEN
    rX_Next_3 := 0.00;
ELSIF rX_Next_3 > 250.00 THEN
    rX_Next_3 := 250.00;
END_IF;
rX_State_3 := rX_Next_3;
rX_Next_4 := rAx_Term_4 + rBu_Term_4 + rLe_Term_4; (* Ring Preheat Field [deg C] *)
IF rX_Next_4 < 20.00 THEN
    rX_Next_4 := 20.00;
ELSIF rX_Next_4 > 1400.00 THEN
    rX_Next_4 := 1400.00;
END_IF;
rX_State_4 := rX_Next_4;
rX_Next_5 := rAx_Term_5 + rBu_Term_5 + rLe_Term_5; (* Plasma Plume Attenuation [%] *)
IF rX_Next_5 < 0.00 THEN
    rX_Next_5 := 0.00;
ELSIF rX_Next_5 > 65.00 THEN
    rX_Next_5 := 65.00;
END_IF;
rX_State_5 := rX_Next_5;
rX_Next_6 := rAx_Term_6 + rBu_Term_6 + rLe_Term_6; (* Terminal Air Gap [um] *)
IF rX_Next_6 < 0.00 THEN
    rX_Next_6 := 0.00;
ELSIF rX_Next_6 > 450.00 THEN
    rX_Next_6 := 450.00;
END_IF;
rX_State_6 := rX_Next_6;
rX_Next_7 := rAx_Term_7 + rBu_Term_7 + rLe_Term_7; (* Pneumatic Clamp Force [kN] *)
IF rX_Next_7 < 0.00 THEN
    rX_Next_7 := 0.00;
ELSIF rX_Next_7 > 5.00 THEN
    rX_Next_7 := 5.00;
END_IF;
rX_State_7 := rX_Next_7;
rX_Next_8 := rAx_Term_8 + rBu_Term_8 + rLe_Term_8; (* Cover-Glass Z-Focus Drift [um] *)
IF rX_Next_8 < -150.00 THEN
    rX_Next_8 := -150.00;
ELSIF rX_Next_8 > 450.00 THEN
    rX_Next_8 := 450.00;
END_IF;
rX_State_8 := rX_Next_8;

(* Step 2.8: Map Fused State Estimates to Diagnostic Outputs *)
rEstKeyholeDepth_um  := rX_State_1; (* Fused keyhole penetration [um] *)
rEstMeltPoolTemp_degC := rX_State_2; (* Fused melt pool temp [deg C] *)
rEstTerminalGap_um   := rX_State_6; (* Fused residual busbar-terminal gap [um] *)

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8 HORIZON, nx = 8, nu = 4)  *)
(*          Unrolled Prediction Rollout + Adjoint Gradient Backpropagation +    *)
(*          Projected Gradient Descent (PGD) + Box & Slew-Rate Saturation       *)
(* ============================================================================ *)

(* Step 3.1: Dynamic CTP Busbar Weld Trajectory Target Reference Vector x_ref[1..8] *)
IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN
    (* Active Laser Keyhole Ignition / Steady Seam / Crater-Fill Ramp *)
    rMPC_Ref_1 := MAX(200.0, rTargetKeyholeDepth_um * rFSM_RampFactor); (* Target keyhole depth [um] *)
    rMPC_Ref_2 := 25.0 + (MAX(600.0, rTargetMeltTemp_degC) - 25.0) * rFSM_RampFactor; (* Target melt temp [deg C] *)
    rMPC_Ref_3 := 38.0 * rFSM_RampFactor; (* Target absorbed core energy density [J/mm^2] *)
    rMPC_Ref_4 := 25.0 + 410.0 * rFSM_RampFactor; (* Target ring preheat field [deg C] *)
    rMPC_Ref_5 := 6.5 * rFSM_RampFactor; (* Nominal acceptable plasma plume attenuation [%] *)
    rMPC_Ref_6 := 12.0; (* Desired post-clamp busbar-terminal air gap [um] *)
    rMPC_Ref_7 := MAX(0.8, rTargetClampForce_kN); (* Target terminal clamp force [kN] *)
    rMPC_Ref_8 := 0.0; (* Target thermal lensing Z-focus drift [um] *)
ELSE
    (* Non-Welding / Positioning / Idle Reference *)
    rMPC_Ref_1 := 0.0;
    rMPC_Ref_2 := 25.0;
    rMPC_Ref_3 := 0.0;
    rMPC_Ref_4 := 25.0;
    rMPC_Ref_5 := 0.0;
    rMPC_Ref_6 := 15.0;
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_Ref_7 := MAX(0.8, rTargetClampForce_kN);
    ELSE
        rMPC_Ref_7 := 0.0;
    END_IF;
    rMPC_Ref_8 := 0.0;
END_IF;

(* Step 3.2: Warm-Start Horizon Control Sequence u[0..7, 1..4] via Receding Shift *)
IF (iFSM_State <> 6) OR (iFSM_ExecSubState < 4) OR (iFSM_ExecSubState > 6) THEN
    rMPC_U_0_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_0_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_0_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_0_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_0_4 := 0.0;
    END_IF;
    rMPC_U_1_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_1_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_1_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_1_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_1_4 := 0.0;
    END_IF;
    rMPC_U_2_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_2_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_2_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_2_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_2_4 := 0.0;
    END_IF;
    rMPC_U_3_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_3_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_3_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_3_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_3_4 := 0.0;
    END_IF;
    rMPC_U_4_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_4_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_4_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_4_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_4_4 := 0.0;
    END_IF;
    rMPC_U_5_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_5_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_5_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_5_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_5_4 := 0.0;
    END_IF;
    rMPC_U_6_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_6_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_6_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_6_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_6_4 := 0.0;
    END_IF;
    rMPC_U_7_1 := 0.0; (* Core power warm-start [kW] *)
    rMPC_U_7_2 := 0.0; (* Ring power warm-start [kW] *)
    rMPC_U_7_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_U_7_4 := 5.50; (* Nominal clamping pressure [bar] *)
    ELSE
        rMPC_U_7_4 := 0.0;
    END_IF;
ELSE
    (* Shift Horizon Optimal Sequence k+1 -> k for Receding Warm-Start *)
    rMPC_U_0_1 := rMPC_U_1_1;
    rMPC_U_0_2 := rMPC_U_1_2;
    rMPC_U_0_3 := rMPC_U_1_3;
    rMPC_U_0_4 := rMPC_U_1_4;
    rMPC_U_1_1 := rMPC_U_2_1;
    rMPC_U_1_2 := rMPC_U_2_2;
    rMPC_U_1_3 := rMPC_U_2_3;
    rMPC_U_1_4 := rMPC_U_2_4;
    rMPC_U_2_1 := rMPC_U_3_1;
    rMPC_U_2_2 := rMPC_U_3_2;
    rMPC_U_2_3 := rMPC_U_3_3;
    rMPC_U_2_4 := rMPC_U_3_4;
    rMPC_U_3_1 := rMPC_U_4_1;
    rMPC_U_3_2 := rMPC_U_4_2;
    rMPC_U_3_3 := rMPC_U_4_3;
    rMPC_U_3_4 := rMPC_U_4_4;
    rMPC_U_4_1 := rMPC_U_5_1;
    rMPC_U_4_2 := rMPC_U_5_2;
    rMPC_U_4_3 := rMPC_U_5_3;
    rMPC_U_4_4 := rMPC_U_5_4;
    rMPC_U_5_1 := rMPC_U_6_1;
    rMPC_U_5_2 := rMPC_U_6_2;
    rMPC_U_5_3 := rMPC_U_6_3;
    rMPC_U_5_4 := rMPC_U_6_4;
    rMPC_U_6_1 := rMPC_U_7_1;
    rMPC_U_6_2 := rMPC_U_7_2;
    rMPC_U_6_3 := rMPC_U_7_3;
    rMPC_U_6_4 := rMPC_U_7_4;
    rMPC_U_7_1 := rMPC_U_6_1;
    rMPC_U_7_2 := rMPC_U_6_2;
    rMPC_U_7_3 := rMPC_U_6_3;
    rMPC_U_7_4 := rMPC_U_6_4;
END_IF;

(* Step 3.3: Unrolled Forward Prediction Rollout Across N = 8 Horizon Steps (Pass 1) *)
(* --- Forward Horizon Step k + 1 --- *)
rMPC_X_1_1 := ((rA_1_1 * rX_State_1) + (rA_1_2 * rX_State_2) + (rA_1_3 * rX_State_3) + (rA_1_4 * rX_State_4) + (rA_1_5 * rX_State_5) + (rA_1_6 * rX_State_6) + (rA_1_7 * rX_State_7) + (rA_1_8 * rX_State_8)) + ((rB_1_1 * rMPC_U_0_1) + (rB_1_2 * rMPC_U_0_2) + (rB_1_3 * rMPC_U_0_3) + (rB_1_4 * rMPC_U_0_4));
rMPC_E_1_1 := rMPC_X_1_1 - rMPC_Ref_1;
rMPC_X_1_2 := ((rA_2_1 * rX_State_1) + (rA_2_2 * rX_State_2) + (rA_2_3 * rX_State_3) + (rA_2_4 * rX_State_4) + (rA_2_5 * rX_State_5) + (rA_2_6 * rX_State_6) + (rA_2_7 * rX_State_7) + (rA_2_8 * rX_State_8)) + ((rB_2_1 * rMPC_U_0_1) + (rB_2_2 * rMPC_U_0_2) + (rB_2_3 * rMPC_U_0_3) + (rB_2_4 * rMPC_U_0_4));
rMPC_E_1_2 := rMPC_X_1_2 - rMPC_Ref_2;
rMPC_X_1_3 := ((rA_3_1 * rX_State_1) + (rA_3_2 * rX_State_2) + (rA_3_3 * rX_State_3) + (rA_3_4 * rX_State_4) + (rA_3_5 * rX_State_5) + (rA_3_6 * rX_State_6) + (rA_3_7 * rX_State_7) + (rA_3_8 * rX_State_8)) + ((rB_3_1 * rMPC_U_0_1) + (rB_3_2 * rMPC_U_0_2) + (rB_3_3 * rMPC_U_0_3) + (rB_3_4 * rMPC_U_0_4));
rMPC_E_1_3 := rMPC_X_1_3 - rMPC_Ref_3;
rMPC_X_1_4 := ((rA_4_1 * rX_State_1) + (rA_4_2 * rX_State_2) + (rA_4_3 * rX_State_3) + (rA_4_4 * rX_State_4) + (rA_4_5 * rX_State_5) + (rA_4_6 * rX_State_6) + (rA_4_7 * rX_State_7) + (rA_4_8 * rX_State_8)) + ((rB_4_1 * rMPC_U_0_1) + (rB_4_2 * rMPC_U_0_2) + (rB_4_3 * rMPC_U_0_3) + (rB_4_4 * rMPC_U_0_4));
rMPC_E_1_4 := rMPC_X_1_4 - rMPC_Ref_4;
rMPC_X_1_5 := ((rA_5_1 * rX_State_1) + (rA_5_2 * rX_State_2) + (rA_5_3 * rX_State_3) + (rA_5_4 * rX_State_4) + (rA_5_5 * rX_State_5) + (rA_5_6 * rX_State_6) + (rA_5_7 * rX_State_7) + (rA_5_8 * rX_State_8)) + ((rB_5_1 * rMPC_U_0_1) + (rB_5_2 * rMPC_U_0_2) + (rB_5_3 * rMPC_U_0_3) + (rB_5_4 * rMPC_U_0_4));
rMPC_E_1_5 := rMPC_X_1_5 - rMPC_Ref_5;
rMPC_X_1_6 := ((rA_6_1 * rX_State_1) + (rA_6_2 * rX_State_2) + (rA_6_3 * rX_State_3) + (rA_6_4 * rX_State_4) + (rA_6_5 * rX_State_5) + (rA_6_6 * rX_State_6) + (rA_6_7 * rX_State_7) + (rA_6_8 * rX_State_8)) + ((rB_6_1 * rMPC_U_0_1) + (rB_6_2 * rMPC_U_0_2) + (rB_6_3 * rMPC_U_0_3) + (rB_6_4 * rMPC_U_0_4));
rMPC_E_1_6 := rMPC_X_1_6 - rMPC_Ref_6;
rMPC_X_1_7 := ((rA_7_1 * rX_State_1) + (rA_7_2 * rX_State_2) + (rA_7_3 * rX_State_3) + (rA_7_4 * rX_State_4) + (rA_7_5 * rX_State_5) + (rA_7_6 * rX_State_6) + (rA_7_7 * rX_State_7) + (rA_7_8 * rX_State_8)) + ((rB_7_1 * rMPC_U_0_1) + (rB_7_2 * rMPC_U_0_2) + (rB_7_3 * rMPC_U_0_3) + (rB_7_4 * rMPC_U_0_4));
rMPC_E_1_7 := rMPC_X_1_7 - rMPC_Ref_7;
rMPC_X_1_8 := ((rA_8_1 * rX_State_1) + (rA_8_2 * rX_State_2) + (rA_8_3 * rX_State_3) + (rA_8_4 * rX_State_4) + (rA_8_5 * rX_State_5) + (rA_8_6 * rX_State_6) + (rA_8_7 * rX_State_7) + (rA_8_8 * rX_State_8)) + ((rB_8_1 * rMPC_U_0_1) + (rB_8_2 * rMPC_U_0_2) + (rB_8_3 * rMPC_U_0_3) + (rB_8_4 * rMPC_U_0_4));
rMPC_E_1_8 := rMPC_X_1_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 2 --- *)
rMPC_X_2_1 := ((rA_1_1 * rMPC_X_1_1) + (rA_1_2 * rMPC_X_1_2) + (rA_1_3 * rMPC_X_1_3) + (rA_1_4 * rMPC_X_1_4) + (rA_1_5 * rMPC_X_1_5) + (rA_1_6 * rMPC_X_1_6) + (rA_1_7 * rMPC_X_1_7) + (rA_1_8 * rMPC_X_1_8)) + ((rB_1_1 * rMPC_U_1_1) + (rB_1_2 * rMPC_U_1_2) + (rB_1_3 * rMPC_U_1_3) + (rB_1_4 * rMPC_U_1_4));
rMPC_E_2_1 := rMPC_X_2_1 - rMPC_Ref_1;
rMPC_X_2_2 := ((rA_2_1 * rMPC_X_1_1) + (rA_2_2 * rMPC_X_1_2) + (rA_2_3 * rMPC_X_1_3) + (rA_2_4 * rMPC_X_1_4) + (rA_2_5 * rMPC_X_1_5) + (rA_2_6 * rMPC_X_1_6) + (rA_2_7 * rMPC_X_1_7) + (rA_2_8 * rMPC_X_1_8)) + ((rB_2_1 * rMPC_U_1_1) + (rB_2_2 * rMPC_U_1_2) + (rB_2_3 * rMPC_U_1_3) + (rB_2_4 * rMPC_U_1_4));
rMPC_E_2_2 := rMPC_X_2_2 - rMPC_Ref_2;
rMPC_X_2_3 := ((rA_3_1 * rMPC_X_1_1) + (rA_3_2 * rMPC_X_1_2) + (rA_3_3 * rMPC_X_1_3) + (rA_3_4 * rMPC_X_1_4) + (rA_3_5 * rMPC_X_1_5) + (rA_3_6 * rMPC_X_1_6) + (rA_3_7 * rMPC_X_1_7) + (rA_3_8 * rMPC_X_1_8)) + ((rB_3_1 * rMPC_U_1_1) + (rB_3_2 * rMPC_U_1_2) + (rB_3_3 * rMPC_U_1_3) + (rB_3_4 * rMPC_U_1_4));
rMPC_E_2_3 := rMPC_X_2_3 - rMPC_Ref_3;
rMPC_X_2_4 := ((rA_4_1 * rMPC_X_1_1) + (rA_4_2 * rMPC_X_1_2) + (rA_4_3 * rMPC_X_1_3) + (rA_4_4 * rMPC_X_1_4) + (rA_4_5 * rMPC_X_1_5) + (rA_4_6 * rMPC_X_1_6) + (rA_4_7 * rMPC_X_1_7) + (rA_4_8 * rMPC_X_1_8)) + ((rB_4_1 * rMPC_U_1_1) + (rB_4_2 * rMPC_U_1_2) + (rB_4_3 * rMPC_U_1_3) + (rB_4_4 * rMPC_U_1_4));
rMPC_E_2_4 := rMPC_X_2_4 - rMPC_Ref_4;
rMPC_X_2_5 := ((rA_5_1 * rMPC_X_1_1) + (rA_5_2 * rMPC_X_1_2) + (rA_5_3 * rMPC_X_1_3) + (rA_5_4 * rMPC_X_1_4) + (rA_5_5 * rMPC_X_1_5) + (rA_5_6 * rMPC_X_1_6) + (rA_5_7 * rMPC_X_1_7) + (rA_5_8 * rMPC_X_1_8)) + ((rB_5_1 * rMPC_U_1_1) + (rB_5_2 * rMPC_U_1_2) + (rB_5_3 * rMPC_U_1_3) + (rB_5_4 * rMPC_U_1_4));
rMPC_E_2_5 := rMPC_X_2_5 - rMPC_Ref_5;
rMPC_X_2_6 := ((rA_6_1 * rMPC_X_1_1) + (rA_6_2 * rMPC_X_1_2) + (rA_6_3 * rMPC_X_1_3) + (rA_6_4 * rMPC_X_1_4) + (rA_6_5 * rMPC_X_1_5) + (rA_6_6 * rMPC_X_1_6) + (rA_6_7 * rMPC_X_1_7) + (rA_6_8 * rMPC_X_1_8)) + ((rB_6_1 * rMPC_U_1_1) + (rB_6_2 * rMPC_U_1_2) + (rB_6_3 * rMPC_U_1_3) + (rB_6_4 * rMPC_U_1_4));
rMPC_E_2_6 := rMPC_X_2_6 - rMPC_Ref_6;
rMPC_X_2_7 := ((rA_7_1 * rMPC_X_1_1) + (rA_7_2 * rMPC_X_1_2) + (rA_7_3 * rMPC_X_1_3) + (rA_7_4 * rMPC_X_1_4) + (rA_7_5 * rMPC_X_1_5) + (rA_7_6 * rMPC_X_1_6) + (rA_7_7 * rMPC_X_1_7) + (rA_7_8 * rMPC_X_1_8)) + ((rB_7_1 * rMPC_U_1_1) + (rB_7_2 * rMPC_U_1_2) + (rB_7_3 * rMPC_U_1_3) + (rB_7_4 * rMPC_U_1_4));
rMPC_E_2_7 := rMPC_X_2_7 - rMPC_Ref_7;
rMPC_X_2_8 := ((rA_8_1 * rMPC_X_1_1) + (rA_8_2 * rMPC_X_1_2) + (rA_8_3 * rMPC_X_1_3) + (rA_8_4 * rMPC_X_1_4) + (rA_8_5 * rMPC_X_1_5) + (rA_8_6 * rMPC_X_1_6) + (rA_8_7 * rMPC_X_1_7) + (rA_8_8 * rMPC_X_1_8)) + ((rB_8_1 * rMPC_U_1_1) + (rB_8_2 * rMPC_U_1_2) + (rB_8_3 * rMPC_U_1_3) + (rB_8_4 * rMPC_U_1_4));
rMPC_E_2_8 := rMPC_X_2_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 3 --- *)
rMPC_X_3_1 := ((rA_1_1 * rMPC_X_2_1) + (rA_1_2 * rMPC_X_2_2) + (rA_1_3 * rMPC_X_2_3) + (rA_1_4 * rMPC_X_2_4) + (rA_1_5 * rMPC_X_2_5) + (rA_1_6 * rMPC_X_2_6) + (rA_1_7 * rMPC_X_2_7) + (rA_1_8 * rMPC_X_2_8)) + ((rB_1_1 * rMPC_U_2_1) + (rB_1_2 * rMPC_U_2_2) + (rB_1_3 * rMPC_U_2_3) + (rB_1_4 * rMPC_U_2_4));
rMPC_E_3_1 := rMPC_X_3_1 - rMPC_Ref_1;
rMPC_X_3_2 := ((rA_2_1 * rMPC_X_2_1) + (rA_2_2 * rMPC_X_2_2) + (rA_2_3 * rMPC_X_2_3) + (rA_2_4 * rMPC_X_2_4) + (rA_2_5 * rMPC_X_2_5) + (rA_2_6 * rMPC_X_2_6) + (rA_2_7 * rMPC_X_2_7) + (rA_2_8 * rMPC_X_2_8)) + ((rB_2_1 * rMPC_U_2_1) + (rB_2_2 * rMPC_U_2_2) + (rB_2_3 * rMPC_U_2_3) + (rB_2_4 * rMPC_U_2_4));
rMPC_E_3_2 := rMPC_X_3_2 - rMPC_Ref_2;
rMPC_X_3_3 := ((rA_3_1 * rMPC_X_2_1) + (rA_3_2 * rMPC_X_2_2) + (rA_3_3 * rMPC_X_2_3) + (rA_3_4 * rMPC_X_2_4) + (rA_3_5 * rMPC_X_2_5) + (rA_3_6 * rMPC_X_2_6) + (rA_3_7 * rMPC_X_2_7) + (rA_3_8 * rMPC_X_2_8)) + ((rB_3_1 * rMPC_U_2_1) + (rB_3_2 * rMPC_U_2_2) + (rB_3_3 * rMPC_U_2_3) + (rB_3_4 * rMPC_U_2_4));
rMPC_E_3_3 := rMPC_X_3_3 - rMPC_Ref_3;
rMPC_X_3_4 := ((rA_4_1 * rMPC_X_2_1) + (rA_4_2 * rMPC_X_2_2) + (rA_4_3 * rMPC_X_2_3) + (rA_4_4 * rMPC_X_2_4) + (rA_4_5 * rMPC_X_2_5) + (rA_4_6 * rMPC_X_2_6) + (rA_4_7 * rMPC_X_2_7) + (rA_4_8 * rMPC_X_2_8)) + ((rB_4_1 * rMPC_U_2_1) + (rB_4_2 * rMPC_U_2_2) + (rB_4_3 * rMPC_U_2_3) + (rB_4_4 * rMPC_U_2_4));
rMPC_E_3_4 := rMPC_X_3_4 - rMPC_Ref_4;
rMPC_X_3_5 := ((rA_5_1 * rMPC_X_2_1) + (rA_5_2 * rMPC_X_2_2) + (rA_5_3 * rMPC_X_2_3) + (rA_5_4 * rMPC_X_2_4) + (rA_5_5 * rMPC_X_2_5) + (rA_5_6 * rMPC_X_2_6) + (rA_5_7 * rMPC_X_2_7) + (rA_5_8 * rMPC_X_2_8)) + ((rB_5_1 * rMPC_U_2_1) + (rB_5_2 * rMPC_U_2_2) + (rB_5_3 * rMPC_U_2_3) + (rB_5_4 * rMPC_U_2_4));
rMPC_E_3_5 := rMPC_X_3_5 - rMPC_Ref_5;
rMPC_X_3_6 := ((rA_6_1 * rMPC_X_2_1) + (rA_6_2 * rMPC_X_2_2) + (rA_6_3 * rMPC_X_2_3) + (rA_6_4 * rMPC_X_2_4) + (rA_6_5 * rMPC_X_2_5) + (rA_6_6 * rMPC_X_2_6) + (rA_6_7 * rMPC_X_2_7) + (rA_6_8 * rMPC_X_2_8)) + ((rB_6_1 * rMPC_U_2_1) + (rB_6_2 * rMPC_U_2_2) + (rB_6_3 * rMPC_U_2_3) + (rB_6_4 * rMPC_U_2_4));
rMPC_E_3_6 := rMPC_X_3_6 - rMPC_Ref_6;
rMPC_X_3_7 := ((rA_7_1 * rMPC_X_2_1) + (rA_7_2 * rMPC_X_2_2) + (rA_7_3 * rMPC_X_2_3) + (rA_7_4 * rMPC_X_2_4) + (rA_7_5 * rMPC_X_2_5) + (rA_7_6 * rMPC_X_2_6) + (rA_7_7 * rMPC_X_2_7) + (rA_7_8 * rMPC_X_2_8)) + ((rB_7_1 * rMPC_U_2_1) + (rB_7_2 * rMPC_U_2_2) + (rB_7_3 * rMPC_U_2_3) + (rB_7_4 * rMPC_U_2_4));
rMPC_E_3_7 := rMPC_X_3_7 - rMPC_Ref_7;
rMPC_X_3_8 := ((rA_8_1 * rMPC_X_2_1) + (rA_8_2 * rMPC_X_2_2) + (rA_8_3 * rMPC_X_2_3) + (rA_8_4 * rMPC_X_2_4) + (rA_8_5 * rMPC_X_2_5) + (rA_8_6 * rMPC_X_2_6) + (rA_8_7 * rMPC_X_2_7) + (rA_8_8 * rMPC_X_2_8)) + ((rB_8_1 * rMPC_U_2_1) + (rB_8_2 * rMPC_U_2_2) + (rB_8_3 * rMPC_U_2_3) + (rB_8_4 * rMPC_U_2_4));
rMPC_E_3_8 := rMPC_X_3_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 4 --- *)
rMPC_X_4_1 := ((rA_1_1 * rMPC_X_3_1) + (rA_1_2 * rMPC_X_3_2) + (rA_1_3 * rMPC_X_3_3) + (rA_1_4 * rMPC_X_3_4) + (rA_1_5 * rMPC_X_3_5) + (rA_1_6 * rMPC_X_3_6) + (rA_1_7 * rMPC_X_3_7) + (rA_1_8 * rMPC_X_3_8)) + ((rB_1_1 * rMPC_U_3_1) + (rB_1_2 * rMPC_U_3_2) + (rB_1_3 * rMPC_U_3_3) + (rB_1_4 * rMPC_U_3_4));
rMPC_E_4_1 := rMPC_X_4_1 - rMPC_Ref_1;
rMPC_X_4_2 := ((rA_2_1 * rMPC_X_3_1) + (rA_2_2 * rMPC_X_3_2) + (rA_2_3 * rMPC_X_3_3) + (rA_2_4 * rMPC_X_3_4) + (rA_2_5 * rMPC_X_3_5) + (rA_2_6 * rMPC_X_3_6) + (rA_2_7 * rMPC_X_3_7) + (rA_2_8 * rMPC_X_3_8)) + ((rB_2_1 * rMPC_U_3_1) + (rB_2_2 * rMPC_U_3_2) + (rB_2_3 * rMPC_U_3_3) + (rB_2_4 * rMPC_U_3_4));
rMPC_E_4_2 := rMPC_X_4_2 - rMPC_Ref_2;
rMPC_X_4_3 := ((rA_3_1 * rMPC_X_3_1) + (rA_3_2 * rMPC_X_3_2) + (rA_3_3 * rMPC_X_3_3) + (rA_3_4 * rMPC_X_3_4) + (rA_3_5 * rMPC_X_3_5) + (rA_3_6 * rMPC_X_3_6) + (rA_3_7 * rMPC_X_3_7) + (rA_3_8 * rMPC_X_3_8)) + ((rB_3_1 * rMPC_U_3_1) + (rB_3_2 * rMPC_U_3_2) + (rB_3_3 * rMPC_U_3_3) + (rB_3_4 * rMPC_U_3_4));
rMPC_E_4_3 := rMPC_X_4_3 - rMPC_Ref_3;
rMPC_X_4_4 := ((rA_4_1 * rMPC_X_3_1) + (rA_4_2 * rMPC_X_3_2) + (rA_4_3 * rMPC_X_3_3) + (rA_4_4 * rMPC_X_3_4) + (rA_4_5 * rMPC_X_3_5) + (rA_4_6 * rMPC_X_3_6) + (rA_4_7 * rMPC_X_3_7) + (rA_4_8 * rMPC_X_3_8)) + ((rB_4_1 * rMPC_U_3_1) + (rB_4_2 * rMPC_U_3_2) + (rB_4_3 * rMPC_U_3_3) + (rB_4_4 * rMPC_U_3_4));
rMPC_E_4_4 := rMPC_X_4_4 - rMPC_Ref_4;
rMPC_X_4_5 := ((rA_5_1 * rMPC_X_3_1) + (rA_5_2 * rMPC_X_3_2) + (rA_5_3 * rMPC_X_3_3) + (rA_5_4 * rMPC_X_3_4) + (rA_5_5 * rMPC_X_3_5) + (rA_5_6 * rMPC_X_3_6) + (rA_5_7 * rMPC_X_3_7) + (rA_5_8 * rMPC_X_3_8)) + ((rB_5_1 * rMPC_U_3_1) + (rB_5_2 * rMPC_U_3_2) + (rB_5_3 * rMPC_U_3_3) + (rB_5_4 * rMPC_U_3_4));
rMPC_E_4_5 := rMPC_X_4_5 - rMPC_Ref_5;
rMPC_X_4_6 := ((rA_6_1 * rMPC_X_3_1) + (rA_6_2 * rMPC_X_3_2) + (rA_6_3 * rMPC_X_3_3) + (rA_6_4 * rMPC_X_3_4) + (rA_6_5 * rMPC_X_3_5) + (rA_6_6 * rMPC_X_3_6) + (rA_6_7 * rMPC_X_3_7) + (rA_6_8 * rMPC_X_3_8)) + ((rB_6_1 * rMPC_U_3_1) + (rB_6_2 * rMPC_U_3_2) + (rB_6_3 * rMPC_U_3_3) + (rB_6_4 * rMPC_U_3_4));
rMPC_E_4_6 := rMPC_X_4_6 - rMPC_Ref_6;
rMPC_X_4_7 := ((rA_7_1 * rMPC_X_3_1) + (rA_7_2 * rMPC_X_3_2) + (rA_7_3 * rMPC_X_3_3) + (rA_7_4 * rMPC_X_3_4) + (rA_7_5 * rMPC_X_3_5) + (rA_7_6 * rMPC_X_3_6) + (rA_7_7 * rMPC_X_3_7) + (rA_7_8 * rMPC_X_3_8)) + ((rB_7_1 * rMPC_U_3_1) + (rB_7_2 * rMPC_U_3_2) + (rB_7_3 * rMPC_U_3_3) + (rB_7_4 * rMPC_U_3_4));
rMPC_E_4_7 := rMPC_X_4_7 - rMPC_Ref_7;
rMPC_X_4_8 := ((rA_8_1 * rMPC_X_3_1) + (rA_8_2 * rMPC_X_3_2) + (rA_8_3 * rMPC_X_3_3) + (rA_8_4 * rMPC_X_3_4) + (rA_8_5 * rMPC_X_3_5) + (rA_8_6 * rMPC_X_3_6) + (rA_8_7 * rMPC_X_3_7) + (rA_8_8 * rMPC_X_3_8)) + ((rB_8_1 * rMPC_U_3_1) + (rB_8_2 * rMPC_U_3_2) + (rB_8_3 * rMPC_U_3_3) + (rB_8_4 * rMPC_U_3_4));
rMPC_E_4_8 := rMPC_X_4_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 5 --- *)
rMPC_X_5_1 := ((rA_1_1 * rMPC_X_4_1) + (rA_1_2 * rMPC_X_4_2) + (rA_1_3 * rMPC_X_4_3) + (rA_1_4 * rMPC_X_4_4) + (rA_1_5 * rMPC_X_4_5) + (rA_1_6 * rMPC_X_4_6) + (rA_1_7 * rMPC_X_4_7) + (rA_1_8 * rMPC_X_4_8)) + ((rB_1_1 * rMPC_U_4_1) + (rB_1_2 * rMPC_U_4_2) + (rB_1_3 * rMPC_U_4_3) + (rB_1_4 * rMPC_U_4_4));
rMPC_E_5_1 := rMPC_X_5_1 - rMPC_Ref_1;
rMPC_X_5_2 := ((rA_2_1 * rMPC_X_4_1) + (rA_2_2 * rMPC_X_4_2) + (rA_2_3 * rMPC_X_4_3) + (rA_2_4 * rMPC_X_4_4) + (rA_2_5 * rMPC_X_4_5) + (rA_2_6 * rMPC_X_4_6) + (rA_2_7 * rMPC_X_4_7) + (rA_2_8 * rMPC_X_4_8)) + ((rB_2_1 * rMPC_U_4_1) + (rB_2_2 * rMPC_U_4_2) + (rB_2_3 * rMPC_U_4_3) + (rB_2_4 * rMPC_U_4_4));
rMPC_E_5_2 := rMPC_X_5_2 - rMPC_Ref_2;
rMPC_X_5_3 := ((rA_3_1 * rMPC_X_4_1) + (rA_3_2 * rMPC_X_4_2) + (rA_3_3 * rMPC_X_4_3) + (rA_3_4 * rMPC_X_4_4) + (rA_3_5 * rMPC_X_4_5) + (rA_3_6 * rMPC_X_4_6) + (rA_3_7 * rMPC_X_4_7) + (rA_3_8 * rMPC_X_4_8)) + ((rB_3_1 * rMPC_U_4_1) + (rB_3_2 * rMPC_U_4_2) + (rB_3_3 * rMPC_U_4_3) + (rB_3_4 * rMPC_U_4_4));
rMPC_E_5_3 := rMPC_X_5_3 - rMPC_Ref_3;
rMPC_X_5_4 := ((rA_4_1 * rMPC_X_4_1) + (rA_4_2 * rMPC_X_4_2) + (rA_4_3 * rMPC_X_4_3) + (rA_4_4 * rMPC_X_4_4) + (rA_4_5 * rMPC_X_4_5) + (rA_4_6 * rMPC_X_4_6) + (rA_4_7 * rMPC_X_4_7) + (rA_4_8 * rMPC_X_4_8)) + ((rB_4_1 * rMPC_U_4_1) + (rB_4_2 * rMPC_U_4_2) + (rB_4_3 * rMPC_U_4_3) + (rB_4_4 * rMPC_U_4_4));
rMPC_E_5_4 := rMPC_X_5_4 - rMPC_Ref_4;
rMPC_X_5_5 := ((rA_5_1 * rMPC_X_4_1) + (rA_5_2 * rMPC_X_4_2) + (rA_5_3 * rMPC_X_4_3) + (rA_5_4 * rMPC_X_4_4) + (rA_5_5 * rMPC_X_4_5) + (rA_5_6 * rMPC_X_4_6) + (rA_5_7 * rMPC_X_4_7) + (rA_5_8 * rMPC_X_4_8)) + ((rB_5_1 * rMPC_U_4_1) + (rB_5_2 * rMPC_U_4_2) + (rB_5_3 * rMPC_U_4_3) + (rB_5_4 * rMPC_U_4_4));
rMPC_E_5_5 := rMPC_X_5_5 - rMPC_Ref_5;
rMPC_X_5_6 := ((rA_6_1 * rMPC_X_4_1) + (rA_6_2 * rMPC_X_4_2) + (rA_6_3 * rMPC_X_4_3) + (rA_6_4 * rMPC_X_4_4) + (rA_6_5 * rMPC_X_4_5) + (rA_6_6 * rMPC_X_4_6) + (rA_6_7 * rMPC_X_4_7) + (rA_6_8 * rMPC_X_4_8)) + ((rB_6_1 * rMPC_U_4_1) + (rB_6_2 * rMPC_U_4_2) + (rB_6_3 * rMPC_U_4_3) + (rB_6_4 * rMPC_U_4_4));
rMPC_E_5_6 := rMPC_X_5_6 - rMPC_Ref_6;
rMPC_X_5_7 := ((rA_7_1 * rMPC_X_4_1) + (rA_7_2 * rMPC_X_4_2) + (rA_7_3 * rMPC_X_4_3) + (rA_7_4 * rMPC_X_4_4) + (rA_7_5 * rMPC_X_4_5) + (rA_7_6 * rMPC_X_4_6) + (rA_7_7 * rMPC_X_4_7) + (rA_7_8 * rMPC_X_4_8)) + ((rB_7_1 * rMPC_U_4_1) + (rB_7_2 * rMPC_U_4_2) + (rB_7_3 * rMPC_U_4_3) + (rB_7_4 * rMPC_U_4_4));
rMPC_E_5_7 := rMPC_X_5_7 - rMPC_Ref_7;
rMPC_X_5_8 := ((rA_8_1 * rMPC_X_4_1) + (rA_8_2 * rMPC_X_4_2) + (rA_8_3 * rMPC_X_4_3) + (rA_8_4 * rMPC_X_4_4) + (rA_8_5 * rMPC_X_4_5) + (rA_8_6 * rMPC_X_4_6) + (rA_8_7 * rMPC_X_4_7) + (rA_8_8 * rMPC_X_4_8)) + ((rB_8_1 * rMPC_U_4_1) + (rB_8_2 * rMPC_U_4_2) + (rB_8_3 * rMPC_U_4_3) + (rB_8_4 * rMPC_U_4_4));
rMPC_E_5_8 := rMPC_X_5_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 6 --- *)
rMPC_X_6_1 := ((rA_1_1 * rMPC_X_5_1) + (rA_1_2 * rMPC_X_5_2) + (rA_1_3 * rMPC_X_5_3) + (rA_1_4 * rMPC_X_5_4) + (rA_1_5 * rMPC_X_5_5) + (rA_1_6 * rMPC_X_5_6) + (rA_1_7 * rMPC_X_5_7) + (rA_1_8 * rMPC_X_5_8)) + ((rB_1_1 * rMPC_U_5_1) + (rB_1_2 * rMPC_U_5_2) + (rB_1_3 * rMPC_U_5_3) + (rB_1_4 * rMPC_U_5_4));
rMPC_E_6_1 := rMPC_X_6_1 - rMPC_Ref_1;
rMPC_X_6_2 := ((rA_2_1 * rMPC_X_5_1) + (rA_2_2 * rMPC_X_5_2) + (rA_2_3 * rMPC_X_5_3) + (rA_2_4 * rMPC_X_5_4) + (rA_2_5 * rMPC_X_5_5) + (rA_2_6 * rMPC_X_5_6) + (rA_2_7 * rMPC_X_5_7) + (rA_2_8 * rMPC_X_5_8)) + ((rB_2_1 * rMPC_U_5_1) + (rB_2_2 * rMPC_U_5_2) + (rB_2_3 * rMPC_U_5_3) + (rB_2_4 * rMPC_U_5_4));
rMPC_E_6_2 := rMPC_X_6_2 - rMPC_Ref_2;
rMPC_X_6_3 := ((rA_3_1 * rMPC_X_5_1) + (rA_3_2 * rMPC_X_5_2) + (rA_3_3 * rMPC_X_5_3) + (rA_3_4 * rMPC_X_5_4) + (rA_3_5 * rMPC_X_5_5) + (rA_3_6 * rMPC_X_5_6) + (rA_3_7 * rMPC_X_5_7) + (rA_3_8 * rMPC_X_5_8)) + ((rB_3_1 * rMPC_U_5_1) + (rB_3_2 * rMPC_U_5_2) + (rB_3_3 * rMPC_U_5_3) + (rB_3_4 * rMPC_U_5_4));
rMPC_E_6_3 := rMPC_X_6_3 - rMPC_Ref_3;
rMPC_X_6_4 := ((rA_4_1 * rMPC_X_5_1) + (rA_4_2 * rMPC_X_5_2) + (rA_4_3 * rMPC_X_5_3) + (rA_4_4 * rMPC_X_5_4) + (rA_4_5 * rMPC_X_5_5) + (rA_4_6 * rMPC_X_5_6) + (rA_4_7 * rMPC_X_5_7) + (rA_4_8 * rMPC_X_5_8)) + ((rB_4_1 * rMPC_U_5_1) + (rB_4_2 * rMPC_U_5_2) + (rB_4_3 * rMPC_U_5_3) + (rB_4_4 * rMPC_U_5_4));
rMPC_E_6_4 := rMPC_X_6_4 - rMPC_Ref_4;
rMPC_X_6_5 := ((rA_5_1 * rMPC_X_5_1) + (rA_5_2 * rMPC_X_5_2) + (rA_5_3 * rMPC_X_5_3) + (rA_5_4 * rMPC_X_5_4) + (rA_5_5 * rMPC_X_5_5) + (rA_5_6 * rMPC_X_5_6) + (rA_5_7 * rMPC_X_5_7) + (rA_5_8 * rMPC_X_5_8)) + ((rB_5_1 * rMPC_U_5_1) + (rB_5_2 * rMPC_U_5_2) + (rB_5_3 * rMPC_U_5_3) + (rB_5_4 * rMPC_U_5_4));
rMPC_E_6_5 := rMPC_X_6_5 - rMPC_Ref_5;
rMPC_X_6_6 := ((rA_6_1 * rMPC_X_5_1) + (rA_6_2 * rMPC_X_5_2) + (rA_6_3 * rMPC_X_5_3) + (rA_6_4 * rMPC_X_5_4) + (rA_6_5 * rMPC_X_5_5) + (rA_6_6 * rMPC_X_5_6) + (rA_6_7 * rMPC_X_5_7) + (rA_6_8 * rMPC_X_5_8)) + ((rB_6_1 * rMPC_U_5_1) + (rB_6_2 * rMPC_U_5_2) + (rB_6_3 * rMPC_U_5_3) + (rB_6_4 * rMPC_U_5_4));
rMPC_E_6_6 := rMPC_X_6_6 - rMPC_Ref_6;
rMPC_X_6_7 := ((rA_7_1 * rMPC_X_5_1) + (rA_7_2 * rMPC_X_5_2) + (rA_7_3 * rMPC_X_5_3) + (rA_7_4 * rMPC_X_5_4) + (rA_7_5 * rMPC_X_5_5) + (rA_7_6 * rMPC_X_5_6) + (rA_7_7 * rMPC_X_5_7) + (rA_7_8 * rMPC_X_5_8)) + ((rB_7_1 * rMPC_U_5_1) + (rB_7_2 * rMPC_U_5_2) + (rB_7_3 * rMPC_U_5_3) + (rB_7_4 * rMPC_U_5_4));
rMPC_E_6_7 := rMPC_X_6_7 - rMPC_Ref_7;
rMPC_X_6_8 := ((rA_8_1 * rMPC_X_5_1) + (rA_8_2 * rMPC_X_5_2) + (rA_8_3 * rMPC_X_5_3) + (rA_8_4 * rMPC_X_5_4) + (rA_8_5 * rMPC_X_5_5) + (rA_8_6 * rMPC_X_5_6) + (rA_8_7 * rMPC_X_5_7) + (rA_8_8 * rMPC_X_5_8)) + ((rB_8_1 * rMPC_U_5_1) + (rB_8_2 * rMPC_U_5_2) + (rB_8_3 * rMPC_U_5_3) + (rB_8_4 * rMPC_U_5_4));
rMPC_E_6_8 := rMPC_X_6_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 7 --- *)
rMPC_X_7_1 := ((rA_1_1 * rMPC_X_6_1) + (rA_1_2 * rMPC_X_6_2) + (rA_1_3 * rMPC_X_6_3) + (rA_1_4 * rMPC_X_6_4) + (rA_1_5 * rMPC_X_6_5) + (rA_1_6 * rMPC_X_6_6) + (rA_1_7 * rMPC_X_6_7) + (rA_1_8 * rMPC_X_6_8)) + ((rB_1_1 * rMPC_U_6_1) + (rB_1_2 * rMPC_U_6_2) + (rB_1_3 * rMPC_U_6_3) + (rB_1_4 * rMPC_U_6_4));
rMPC_E_7_1 := rMPC_X_7_1 - rMPC_Ref_1;
rMPC_X_7_2 := ((rA_2_1 * rMPC_X_6_1) + (rA_2_2 * rMPC_X_6_2) + (rA_2_3 * rMPC_X_6_3) + (rA_2_4 * rMPC_X_6_4) + (rA_2_5 * rMPC_X_6_5) + (rA_2_6 * rMPC_X_6_6) + (rA_2_7 * rMPC_X_6_7) + (rA_2_8 * rMPC_X_6_8)) + ((rB_2_1 * rMPC_U_6_1) + (rB_2_2 * rMPC_U_6_2) + (rB_2_3 * rMPC_U_6_3) + (rB_2_4 * rMPC_U_6_4));
rMPC_E_7_2 := rMPC_X_7_2 - rMPC_Ref_2;
rMPC_X_7_3 := ((rA_3_1 * rMPC_X_6_1) + (rA_3_2 * rMPC_X_6_2) + (rA_3_3 * rMPC_X_6_3) + (rA_3_4 * rMPC_X_6_4) + (rA_3_5 * rMPC_X_6_5) + (rA_3_6 * rMPC_X_6_6) + (rA_3_7 * rMPC_X_6_7) + (rA_3_8 * rMPC_X_6_8)) + ((rB_3_1 * rMPC_U_6_1) + (rB_3_2 * rMPC_U_6_2) + (rB_3_3 * rMPC_U_6_3) + (rB_3_4 * rMPC_U_6_4));
rMPC_E_7_3 := rMPC_X_7_3 - rMPC_Ref_3;
rMPC_X_7_4 := ((rA_4_1 * rMPC_X_6_1) + (rA_4_2 * rMPC_X_6_2) + (rA_4_3 * rMPC_X_6_3) + (rA_4_4 * rMPC_X_6_4) + (rA_4_5 * rMPC_X_6_5) + (rA_4_6 * rMPC_X_6_6) + (rA_4_7 * rMPC_X_6_7) + (rA_4_8 * rMPC_X_6_8)) + ((rB_4_1 * rMPC_U_6_1) + (rB_4_2 * rMPC_U_6_2) + (rB_4_3 * rMPC_U_6_3) + (rB_4_4 * rMPC_U_6_4));
rMPC_E_7_4 := rMPC_X_7_4 - rMPC_Ref_4;
rMPC_X_7_5 := ((rA_5_1 * rMPC_X_6_1) + (rA_5_2 * rMPC_X_6_2) + (rA_5_3 * rMPC_X_6_3) + (rA_5_4 * rMPC_X_6_4) + (rA_5_5 * rMPC_X_6_5) + (rA_5_6 * rMPC_X_6_6) + (rA_5_7 * rMPC_X_6_7) + (rA_5_8 * rMPC_X_6_8)) + ((rB_5_1 * rMPC_U_6_1) + (rB_5_2 * rMPC_U_6_2) + (rB_5_3 * rMPC_U_6_3) + (rB_5_4 * rMPC_U_6_4));
rMPC_E_7_5 := rMPC_X_7_5 - rMPC_Ref_5;
rMPC_X_7_6 := ((rA_6_1 * rMPC_X_6_1) + (rA_6_2 * rMPC_X_6_2) + (rA_6_3 * rMPC_X_6_3) + (rA_6_4 * rMPC_X_6_4) + (rA_6_5 * rMPC_X_6_5) + (rA_6_6 * rMPC_X_6_6) + (rA_6_7 * rMPC_X_6_7) + (rA_6_8 * rMPC_X_6_8)) + ((rB_6_1 * rMPC_U_6_1) + (rB_6_2 * rMPC_U_6_2) + (rB_6_3 * rMPC_U_6_3) + (rB_6_4 * rMPC_U_6_4));
rMPC_E_7_6 := rMPC_X_7_6 - rMPC_Ref_6;
rMPC_X_7_7 := ((rA_7_1 * rMPC_X_6_1) + (rA_7_2 * rMPC_X_6_2) + (rA_7_3 * rMPC_X_6_3) + (rA_7_4 * rMPC_X_6_4) + (rA_7_5 * rMPC_X_6_5) + (rA_7_6 * rMPC_X_6_6) + (rA_7_7 * rMPC_X_6_7) + (rA_7_8 * rMPC_X_6_8)) + ((rB_7_1 * rMPC_U_6_1) + (rB_7_2 * rMPC_U_6_2) + (rB_7_3 * rMPC_U_6_3) + (rB_7_4 * rMPC_U_6_4));
rMPC_E_7_7 := rMPC_X_7_7 - rMPC_Ref_7;
rMPC_X_7_8 := ((rA_8_1 * rMPC_X_6_1) + (rA_8_2 * rMPC_X_6_2) + (rA_8_3 * rMPC_X_6_3) + (rA_8_4 * rMPC_X_6_4) + (rA_8_5 * rMPC_X_6_5) + (rA_8_6 * rMPC_X_6_6) + (rA_8_7 * rMPC_X_6_7) + (rA_8_8 * rMPC_X_6_8)) + ((rB_8_1 * rMPC_U_6_1) + (rB_8_2 * rMPC_U_6_2) + (rB_8_3 * rMPC_U_6_3) + (rB_8_4 * rMPC_U_6_4));
rMPC_E_7_8 := rMPC_X_7_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 8 --- *)
rMPC_X_8_1 := ((rA_1_1 * rMPC_X_7_1) + (rA_1_2 * rMPC_X_7_2) + (rA_1_3 * rMPC_X_7_3) + (rA_1_4 * rMPC_X_7_4) + (rA_1_5 * rMPC_X_7_5) + (rA_1_6 * rMPC_X_7_6) + (rA_1_7 * rMPC_X_7_7) + (rA_1_8 * rMPC_X_7_8)) + ((rB_1_1 * rMPC_U_7_1) + (rB_1_2 * rMPC_U_7_2) + (rB_1_3 * rMPC_U_7_3) + (rB_1_4 * rMPC_U_7_4));
rMPC_E_8_1 := rMPC_X_8_1 - rMPC_Ref_1;
rMPC_X_8_2 := ((rA_2_1 * rMPC_X_7_1) + (rA_2_2 * rMPC_X_7_2) + (rA_2_3 * rMPC_X_7_3) + (rA_2_4 * rMPC_X_7_4) + (rA_2_5 * rMPC_X_7_5) + (rA_2_6 * rMPC_X_7_6) + (rA_2_7 * rMPC_X_7_7) + (rA_2_8 * rMPC_X_7_8)) + ((rB_2_1 * rMPC_U_7_1) + (rB_2_2 * rMPC_U_7_2) + (rB_2_3 * rMPC_U_7_3) + (rB_2_4 * rMPC_U_7_4));
rMPC_E_8_2 := rMPC_X_8_2 - rMPC_Ref_2;
rMPC_X_8_3 := ((rA_3_1 * rMPC_X_7_1) + (rA_3_2 * rMPC_X_7_2) + (rA_3_3 * rMPC_X_7_3) + (rA_3_4 * rMPC_X_7_4) + (rA_3_5 * rMPC_X_7_5) + (rA_3_6 * rMPC_X_7_6) + (rA_3_7 * rMPC_X_7_7) + (rA_3_8 * rMPC_X_7_8)) + ((rB_3_1 * rMPC_U_7_1) + (rB_3_2 * rMPC_U_7_2) + (rB_3_3 * rMPC_U_7_3) + (rB_3_4 * rMPC_U_7_4));
rMPC_E_8_3 := rMPC_X_8_3 - rMPC_Ref_3;
rMPC_X_8_4 := ((rA_4_1 * rMPC_X_7_1) + (rA_4_2 * rMPC_X_7_2) + (rA_4_3 * rMPC_X_7_3) + (rA_4_4 * rMPC_X_7_4) + (rA_4_5 * rMPC_X_7_5) + (rA_4_6 * rMPC_X_7_6) + (rA_4_7 * rMPC_X_7_7) + (rA_4_8 * rMPC_X_7_8)) + ((rB_4_1 * rMPC_U_7_1) + (rB_4_2 * rMPC_U_7_2) + (rB_4_3 * rMPC_U_7_3) + (rB_4_4 * rMPC_U_7_4));
rMPC_E_8_4 := rMPC_X_8_4 - rMPC_Ref_4;
rMPC_X_8_5 := ((rA_5_1 * rMPC_X_7_1) + (rA_5_2 * rMPC_X_7_2) + (rA_5_3 * rMPC_X_7_3) + (rA_5_4 * rMPC_X_7_4) + (rA_5_5 * rMPC_X_7_5) + (rA_5_6 * rMPC_X_7_6) + (rA_5_7 * rMPC_X_7_7) + (rA_5_8 * rMPC_X_7_8)) + ((rB_5_1 * rMPC_U_7_1) + (rB_5_2 * rMPC_U_7_2) + (rB_5_3 * rMPC_U_7_3) + (rB_5_4 * rMPC_U_7_4));
rMPC_E_8_5 := rMPC_X_8_5 - rMPC_Ref_5;
rMPC_X_8_6 := ((rA_6_1 * rMPC_X_7_1) + (rA_6_2 * rMPC_X_7_2) + (rA_6_3 * rMPC_X_7_3) + (rA_6_4 * rMPC_X_7_4) + (rA_6_5 * rMPC_X_7_5) + (rA_6_6 * rMPC_X_7_6) + (rA_6_7 * rMPC_X_7_7) + (rA_6_8 * rMPC_X_7_8)) + ((rB_6_1 * rMPC_U_7_1) + (rB_6_2 * rMPC_U_7_2) + (rB_6_3 * rMPC_U_7_3) + (rB_6_4 * rMPC_U_7_4));
rMPC_E_8_6 := rMPC_X_8_6 - rMPC_Ref_6;
rMPC_X_8_7 := ((rA_7_1 * rMPC_X_7_1) + (rA_7_2 * rMPC_X_7_2) + (rA_7_3 * rMPC_X_7_3) + (rA_7_4 * rMPC_X_7_4) + (rA_7_5 * rMPC_X_7_5) + (rA_7_6 * rMPC_X_7_6) + (rA_7_7 * rMPC_X_7_7) + (rA_7_8 * rMPC_X_7_8)) + ((rB_7_1 * rMPC_U_7_1) + (rB_7_2 * rMPC_U_7_2) + (rB_7_3 * rMPC_U_7_3) + (rB_7_4 * rMPC_U_7_4));
rMPC_E_8_7 := rMPC_X_8_7 - rMPC_Ref_7;
rMPC_X_8_8 := ((rA_8_1 * rMPC_X_7_1) + (rA_8_2 * rMPC_X_7_2) + (rA_8_3 * rMPC_X_7_3) + (rA_8_4 * rMPC_X_7_4) + (rA_8_5 * rMPC_X_7_5) + (rA_8_6 * rMPC_X_7_6) + (rA_8_7 * rMPC_X_7_7) + (rA_8_8 * rMPC_X_7_8)) + ((rB_8_1 * rMPC_U_7_1) + (rB_8_2 * rMPC_U_7_2) + (rB_8_3 * rMPC_U_7_3) + (rB_8_4 * rMPC_U_7_4));
rMPC_E_8_8 := rMPC_X_8_8 - rMPC_Ref_8;

(* Step 3.4: Unrolled Control Slew Delta & Quadratic Cost Functional Evaluation J *)
rMPC_StageCostAccum := 0.0;
rMPC_ControlCostAccum := 0.0;
rMPC_DU_0_1 := rMPC_U_0_1 - rU_Prev_1;
rMPC_DU_0_2 := rMPC_U_0_2 - rU_Prev_2;
rMPC_DU_0_3 := rMPC_U_0_3 - rU_Prev_3;
rMPC_DU_0_4 := rMPC_U_0_4 - rU_Prev_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_0_1 * rMPC_DU_0_1)
    + (rMPC_R_2 * rMPC_DU_0_2 * rMPC_DU_0_2)
    + (rMPC_R_3 * rMPC_DU_0_3 * rMPC_DU_0_3)
    + (rMPC_R_4 * rMPC_DU_0_4 * rMPC_DU_0_4);
rMPC_DU_1_1 := rMPC_U_1_1 - rMPC_U_0_1;
rMPC_DU_1_2 := rMPC_U_1_2 - rMPC_U_0_2;
rMPC_DU_1_3 := rMPC_U_1_3 - rMPC_U_0_3;
rMPC_DU_1_4 := rMPC_U_1_4 - rMPC_U_0_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_1_1 * rMPC_DU_1_1)
    + (rMPC_R_2 * rMPC_DU_1_2 * rMPC_DU_1_2)
    + (rMPC_R_3 * rMPC_DU_1_3 * rMPC_DU_1_3)
    + (rMPC_R_4 * rMPC_DU_1_4 * rMPC_DU_1_4);
rMPC_DU_2_1 := rMPC_U_2_1 - rMPC_U_1_1;
rMPC_DU_2_2 := rMPC_U_2_2 - rMPC_U_1_2;
rMPC_DU_2_3 := rMPC_U_2_3 - rMPC_U_1_3;
rMPC_DU_2_4 := rMPC_U_2_4 - rMPC_U_1_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_2_1 * rMPC_DU_2_1)
    + (rMPC_R_2 * rMPC_DU_2_2 * rMPC_DU_2_2)
    + (rMPC_R_3 * rMPC_DU_2_3 * rMPC_DU_2_3)
    + (rMPC_R_4 * rMPC_DU_2_4 * rMPC_DU_2_4);
rMPC_DU_3_1 := rMPC_U_3_1 - rMPC_U_2_1;
rMPC_DU_3_2 := rMPC_U_3_2 - rMPC_U_2_2;
rMPC_DU_3_3 := rMPC_U_3_3 - rMPC_U_2_3;
rMPC_DU_3_4 := rMPC_U_3_4 - rMPC_U_2_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_3_1 * rMPC_DU_3_1)
    + (rMPC_R_2 * rMPC_DU_3_2 * rMPC_DU_3_2)
    + (rMPC_R_3 * rMPC_DU_3_3 * rMPC_DU_3_3)
    + (rMPC_R_4 * rMPC_DU_3_4 * rMPC_DU_3_4);
rMPC_DU_4_1 := rMPC_U_4_1 - rMPC_U_3_1;
rMPC_DU_4_2 := rMPC_U_4_2 - rMPC_U_3_2;
rMPC_DU_4_3 := rMPC_U_4_3 - rMPC_U_3_3;
rMPC_DU_4_4 := rMPC_U_4_4 - rMPC_U_3_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_4_1 * rMPC_DU_4_1)
    + (rMPC_R_2 * rMPC_DU_4_2 * rMPC_DU_4_2)
    + (rMPC_R_3 * rMPC_DU_4_3 * rMPC_DU_4_3)
    + (rMPC_R_4 * rMPC_DU_4_4 * rMPC_DU_4_4);
rMPC_DU_5_1 := rMPC_U_5_1 - rMPC_U_4_1;
rMPC_DU_5_2 := rMPC_U_5_2 - rMPC_U_4_2;
rMPC_DU_5_3 := rMPC_U_5_3 - rMPC_U_4_3;
rMPC_DU_5_4 := rMPC_U_5_4 - rMPC_U_4_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_5_1 * rMPC_DU_5_1)
    + (rMPC_R_2 * rMPC_DU_5_2 * rMPC_DU_5_2)
    + (rMPC_R_3 * rMPC_DU_5_3 * rMPC_DU_5_3)
    + (rMPC_R_4 * rMPC_DU_5_4 * rMPC_DU_5_4);
rMPC_DU_6_1 := rMPC_U_6_1 - rMPC_U_5_1;
rMPC_DU_6_2 := rMPC_U_6_2 - rMPC_U_5_2;
rMPC_DU_6_3 := rMPC_U_6_3 - rMPC_U_5_3;
rMPC_DU_6_4 := rMPC_U_6_4 - rMPC_U_5_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_6_1 * rMPC_DU_6_1)
    + (rMPC_R_2 * rMPC_DU_6_2 * rMPC_DU_6_2)
    + (rMPC_R_3 * rMPC_DU_6_3 * rMPC_DU_6_3)
    + (rMPC_R_4 * rMPC_DU_6_4 * rMPC_DU_6_4);
rMPC_DU_7_1 := rMPC_U_7_1 - rMPC_U_6_1;
rMPC_DU_7_2 := rMPC_U_7_2 - rMPC_U_6_2;
rMPC_DU_7_3 := rMPC_U_7_3 - rMPC_U_6_3;
rMPC_DU_7_4 := rMPC_U_7_4 - rMPC_U_6_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_7_1 * rMPC_DU_7_1)
    + (rMPC_R_2 * rMPC_DU_7_2 * rMPC_DU_7_2)
    + (rMPC_R_3 * rMPC_DU_7_3 * rMPC_DU_7_3)
    + (rMPC_R_4 * rMPC_DU_7_4 * rMPC_DU_7_4);

rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_1_1 * rMPC_E_1_1) + (rMPC_Q_2 * rMPC_E_1_2 * rMPC_E_1_2)
    + (rMPC_Q_3 * rMPC_E_1_3 * rMPC_E_1_3) + (rMPC_Q_4 * rMPC_E_1_4 * rMPC_E_1_4)
    + (rMPC_Q_5 * rMPC_E_1_5 * rMPC_E_1_5) + (rMPC_Q_6 * rMPC_E_1_6 * rMPC_E_1_6)
    + (rMPC_Q_7 * rMPC_E_1_7 * rMPC_E_1_7) + (rMPC_Q_8 * rMPC_E_1_8 * rMPC_E_1_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_2_1 * rMPC_E_2_1) + (rMPC_Q_2 * rMPC_E_2_2 * rMPC_E_2_2)
    + (rMPC_Q_3 * rMPC_E_2_3 * rMPC_E_2_3) + (rMPC_Q_4 * rMPC_E_2_4 * rMPC_E_2_4)
    + (rMPC_Q_5 * rMPC_E_2_5 * rMPC_E_2_5) + (rMPC_Q_6 * rMPC_E_2_6 * rMPC_E_2_6)
    + (rMPC_Q_7 * rMPC_E_2_7 * rMPC_E_2_7) + (rMPC_Q_8 * rMPC_E_2_8 * rMPC_E_2_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_3_1 * rMPC_E_3_1) + (rMPC_Q_2 * rMPC_E_3_2 * rMPC_E_3_2)
    + (rMPC_Q_3 * rMPC_E_3_3 * rMPC_E_3_3) + (rMPC_Q_4 * rMPC_E_3_4 * rMPC_E_3_4)
    + (rMPC_Q_5 * rMPC_E_3_5 * rMPC_E_3_5) + (rMPC_Q_6 * rMPC_E_3_6 * rMPC_E_3_6)
    + (rMPC_Q_7 * rMPC_E_3_7 * rMPC_E_3_7) + (rMPC_Q_8 * rMPC_E_3_8 * rMPC_E_3_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_4_1 * rMPC_E_4_1) + (rMPC_Q_2 * rMPC_E_4_2 * rMPC_E_4_2)
    + (rMPC_Q_3 * rMPC_E_4_3 * rMPC_E_4_3) + (rMPC_Q_4 * rMPC_E_4_4 * rMPC_E_4_4)
    + (rMPC_Q_5 * rMPC_E_4_5 * rMPC_E_4_5) + (rMPC_Q_6 * rMPC_E_4_6 * rMPC_E_4_6)
    + (rMPC_Q_7 * rMPC_E_4_7 * rMPC_E_4_7) + (rMPC_Q_8 * rMPC_E_4_8 * rMPC_E_4_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_5_1 * rMPC_E_5_1) + (rMPC_Q_2 * rMPC_E_5_2 * rMPC_E_5_2)
    + (rMPC_Q_3 * rMPC_E_5_3 * rMPC_E_5_3) + (rMPC_Q_4 * rMPC_E_5_4 * rMPC_E_5_4)
    + (rMPC_Q_5 * rMPC_E_5_5 * rMPC_E_5_5) + (rMPC_Q_6 * rMPC_E_5_6 * rMPC_E_5_6)
    + (rMPC_Q_7 * rMPC_E_5_7 * rMPC_E_5_7) + (rMPC_Q_8 * rMPC_E_5_8 * rMPC_E_5_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_6_1 * rMPC_E_6_1) + (rMPC_Q_2 * rMPC_E_6_2 * rMPC_E_6_2)
    + (rMPC_Q_3 * rMPC_E_6_3 * rMPC_E_6_3) + (rMPC_Q_4 * rMPC_E_6_4 * rMPC_E_6_4)
    + (rMPC_Q_5 * rMPC_E_6_5 * rMPC_E_6_5) + (rMPC_Q_6 * rMPC_E_6_6 * rMPC_E_6_6)
    + (rMPC_Q_7 * rMPC_E_6_7 * rMPC_E_6_7) + (rMPC_Q_8 * rMPC_E_6_8 * rMPC_E_6_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_7_1 * rMPC_E_7_1) + (rMPC_Q_2 * rMPC_E_7_2 * rMPC_E_7_2)
    + (rMPC_Q_3 * rMPC_E_7_3 * rMPC_E_7_3) + (rMPC_Q_4 * rMPC_E_7_4 * rMPC_E_7_4)
    + (rMPC_Q_5 * rMPC_E_7_5 * rMPC_E_7_5) + (rMPC_Q_6 * rMPC_E_7_6 * rMPC_E_7_6)
    + (rMPC_Q_7 * rMPC_E_7_7 * rMPC_E_7_7) + (rMPC_Q_8 * rMPC_E_7_8 * rMPC_E_7_8);

rMPC_TerminalCost := (rMPC_P_1 * rMPC_E_8_1 * rMPC_E_8_1) + (rMPC_P_2 * rMPC_E_8_2 * rMPC_E_8_2)
                  + (rMPC_P_3 * rMPC_E_8_3 * rMPC_E_8_3) + (rMPC_P_4 * rMPC_E_8_4 * rMPC_E_8_4)
                  + (rMPC_P_5 * rMPC_E_8_5 * rMPC_E_8_5) + (rMPC_P_6 * rMPC_E_8_6 * rMPC_E_8_6)
                  + (rMPC_P_7 * rMPC_E_8_7 * rMPC_E_8_7) + (rMPC_P_8 * rMPC_E_8_8 * rMPC_E_8_8);
rMPC_CostObjective := rMPC_StageCostAccum + rMPC_ControlCostAccum + rMPC_TerminalCost;

(* Step 3.5: Explicit Unrolled Adjoint Sensitivity Gradient & PGD Optimization *)
IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN
    (* --- Backward Gradient Evaluation at Horizon Step h = 7 --- *)
    rMPC_GradU_7_1 := 2.0 * ((rB_1_1 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_1 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_1 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_1 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_1 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_1 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_1 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_1 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_7_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[7,1] *)
    rMPC_U_7_1 := rMPC_U_7_1 - (rMPC_StepAlpha_1 * rMPC_GradU_7_1);
    IF rMPC_U_7_1 < rMPC_Umin_1 THEN
        rMPC_U_7_1 := rMPC_Umin_1;
    ELSIF rMPC_U_7_1 > rMPC_Umax_1 THEN
        rMPC_U_7_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_7_2 := 2.0 * ((rB_1_2 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_2 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_2 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_2 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_2 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_2 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_2 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_2 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_7_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[7,2] *)
    rMPC_U_7_2 := rMPC_U_7_2 - (rMPC_StepAlpha_2 * rMPC_GradU_7_2);
    IF rMPC_U_7_2 < rMPC_Umin_2 THEN
        rMPC_U_7_2 := rMPC_Umin_2;
    ELSIF rMPC_U_7_2 > rMPC_Umax_2 THEN
        rMPC_U_7_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_7_3 := 2.0 * ((rB_1_3 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_3 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_3 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_3 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_3 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_3 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_3 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_3 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_7_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[7,3] *)
    rMPC_U_7_3 := rMPC_U_7_3 - (rMPC_StepAlpha_3 * rMPC_GradU_7_3);
    IF rMPC_U_7_3 < rMPC_Umin_3 THEN
        rMPC_U_7_3 := rMPC_Umin_3;
    ELSIF rMPC_U_7_3 > rMPC_Umax_3 THEN
        rMPC_U_7_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_7_4 := 2.0 * ((rB_1_4 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_4 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_4 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_4 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_4 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_4 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_4 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_4 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_7_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[7,4] *)
    rMPC_U_7_4 := rMPC_U_7_4 - (rMPC_StepAlpha_4 * rMPC_GradU_7_4);
    IF rMPC_U_7_4 < rMPC_Umin_4 THEN
        rMPC_U_7_4 := rMPC_Umin_4;
    ELSIF rMPC_U_7_4 > rMPC_Umax_4 THEN
        rMPC_U_7_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 6 --- *)
    rMPC_GradU_6_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_7_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_6_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[6,1] *)
    rMPC_U_6_1 := rMPC_U_6_1 - (rMPC_StepAlpha_1 * rMPC_GradU_6_1);
    IF rMPC_U_6_1 < rMPC_Umin_1 THEN
        rMPC_U_6_1 := rMPC_Umin_1;
    ELSIF rMPC_U_6_1 > rMPC_Umax_1 THEN
        rMPC_U_6_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_6_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_7_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_6_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[6,2] *)
    rMPC_U_6_2 := rMPC_U_6_2 - (rMPC_StepAlpha_2 * rMPC_GradU_6_2);
    IF rMPC_U_6_2 < rMPC_Umin_2 THEN
        rMPC_U_6_2 := rMPC_Umin_2;
    ELSIF rMPC_U_6_2 > rMPC_Umax_2 THEN
        rMPC_U_6_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_6_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_7_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_6_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[6,3] *)
    rMPC_U_6_3 := rMPC_U_6_3 - (rMPC_StepAlpha_3 * rMPC_GradU_6_3);
    IF rMPC_U_6_3 < rMPC_Umin_3 THEN
        rMPC_U_6_3 := rMPC_Umin_3;
    ELSIF rMPC_U_6_3 > rMPC_Umax_3 THEN
        rMPC_U_6_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_6_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_7_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_6_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[6,4] *)
    rMPC_U_6_4 := rMPC_U_6_4 - (rMPC_StepAlpha_4 * rMPC_GradU_6_4);
    IF rMPC_U_6_4 < rMPC_Umin_4 THEN
        rMPC_U_6_4 := rMPC_Umin_4;
    ELSIF rMPC_U_6_4 > rMPC_Umax_4 THEN
        rMPC_U_6_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 5 --- *)
    rMPC_GradU_5_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_6_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_5_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[5,1] *)
    rMPC_U_5_1 := rMPC_U_5_1 - (rMPC_StepAlpha_1 * rMPC_GradU_5_1);
    IF rMPC_U_5_1 < rMPC_Umin_1 THEN
        rMPC_U_5_1 := rMPC_Umin_1;
    ELSIF rMPC_U_5_1 > rMPC_Umax_1 THEN
        rMPC_U_5_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_5_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_6_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_5_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[5,2] *)
    rMPC_U_5_2 := rMPC_U_5_2 - (rMPC_StepAlpha_2 * rMPC_GradU_5_2);
    IF rMPC_U_5_2 < rMPC_Umin_2 THEN
        rMPC_U_5_2 := rMPC_Umin_2;
    ELSIF rMPC_U_5_2 > rMPC_Umax_2 THEN
        rMPC_U_5_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_5_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_6_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_5_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[5,3] *)
    rMPC_U_5_3 := rMPC_U_5_3 - (rMPC_StepAlpha_3 * rMPC_GradU_5_3);
    IF rMPC_U_5_3 < rMPC_Umin_3 THEN
        rMPC_U_5_3 := rMPC_Umin_3;
    ELSIF rMPC_U_5_3 > rMPC_Umax_3 THEN
        rMPC_U_5_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_5_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_6_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_5_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[5,4] *)
    rMPC_U_5_4 := rMPC_U_5_4 - (rMPC_StepAlpha_4 * rMPC_GradU_5_4);
    IF rMPC_U_5_4 < rMPC_Umin_4 THEN
        rMPC_U_5_4 := rMPC_Umin_4;
    ELSIF rMPC_U_5_4 > rMPC_Umax_4 THEN
        rMPC_U_5_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 4 --- *)
    rMPC_GradU_4_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_5_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_4_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[4,1] *)
    rMPC_U_4_1 := rMPC_U_4_1 - (rMPC_StepAlpha_1 * rMPC_GradU_4_1);
    IF rMPC_U_4_1 < rMPC_Umin_1 THEN
        rMPC_U_4_1 := rMPC_Umin_1;
    ELSIF rMPC_U_4_1 > rMPC_Umax_1 THEN
        rMPC_U_4_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_4_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_5_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_4_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[4,2] *)
    rMPC_U_4_2 := rMPC_U_4_2 - (rMPC_StepAlpha_2 * rMPC_GradU_4_2);
    IF rMPC_U_4_2 < rMPC_Umin_2 THEN
        rMPC_U_4_2 := rMPC_Umin_2;
    ELSIF rMPC_U_4_2 > rMPC_Umax_2 THEN
        rMPC_U_4_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_4_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_5_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_4_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[4,3] *)
    rMPC_U_4_3 := rMPC_U_4_3 - (rMPC_StepAlpha_3 * rMPC_GradU_4_3);
    IF rMPC_U_4_3 < rMPC_Umin_3 THEN
        rMPC_U_4_3 := rMPC_Umin_3;
    ELSIF rMPC_U_4_3 > rMPC_Umax_3 THEN
        rMPC_U_4_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_4_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_5_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_4_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[4,4] *)
    rMPC_U_4_4 := rMPC_U_4_4 - (rMPC_StepAlpha_4 * rMPC_GradU_4_4);
    IF rMPC_U_4_4 < rMPC_Umin_4 THEN
        rMPC_U_4_4 := rMPC_Umin_4;
    ELSIF rMPC_U_4_4 > rMPC_Umax_4 THEN
        rMPC_U_4_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 3 --- *)
    rMPC_GradU_3_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_4_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_3_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[3,1] *)
    rMPC_U_3_1 := rMPC_U_3_1 - (rMPC_StepAlpha_1 * rMPC_GradU_3_1);
    IF rMPC_U_3_1 < rMPC_Umin_1 THEN
        rMPC_U_3_1 := rMPC_Umin_1;
    ELSIF rMPC_U_3_1 > rMPC_Umax_1 THEN
        rMPC_U_3_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_3_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_4_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_3_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[3,2] *)
    rMPC_U_3_2 := rMPC_U_3_2 - (rMPC_StepAlpha_2 * rMPC_GradU_3_2);
    IF rMPC_U_3_2 < rMPC_Umin_2 THEN
        rMPC_U_3_2 := rMPC_Umin_2;
    ELSIF rMPC_U_3_2 > rMPC_Umax_2 THEN
        rMPC_U_3_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_3_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_4_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_3_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[3,3] *)
    rMPC_U_3_3 := rMPC_U_3_3 - (rMPC_StepAlpha_3 * rMPC_GradU_3_3);
    IF rMPC_U_3_3 < rMPC_Umin_3 THEN
        rMPC_U_3_3 := rMPC_Umin_3;
    ELSIF rMPC_U_3_3 > rMPC_Umax_3 THEN
        rMPC_U_3_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_3_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_4_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_3_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[3,4] *)
    rMPC_U_3_4 := rMPC_U_3_4 - (rMPC_StepAlpha_4 * rMPC_GradU_3_4);
    IF rMPC_U_3_4 < rMPC_Umin_4 THEN
        rMPC_U_3_4 := rMPC_Umin_4;
    ELSIF rMPC_U_3_4 > rMPC_Umax_4 THEN
        rMPC_U_3_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 2 --- *)
    rMPC_GradU_2_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_3_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_2_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[2,1] *)
    rMPC_U_2_1 := rMPC_U_2_1 - (rMPC_StepAlpha_1 * rMPC_GradU_2_1);
    IF rMPC_U_2_1 < rMPC_Umin_1 THEN
        rMPC_U_2_1 := rMPC_Umin_1;
    ELSIF rMPC_U_2_1 > rMPC_Umax_1 THEN
        rMPC_U_2_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_2_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_3_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_2_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[2,2] *)
    rMPC_U_2_2 := rMPC_U_2_2 - (rMPC_StepAlpha_2 * rMPC_GradU_2_2);
    IF rMPC_U_2_2 < rMPC_Umin_2 THEN
        rMPC_U_2_2 := rMPC_Umin_2;
    ELSIF rMPC_U_2_2 > rMPC_Umax_2 THEN
        rMPC_U_2_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_2_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_3_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_2_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[2,3] *)
    rMPC_U_2_3 := rMPC_U_2_3 - (rMPC_StepAlpha_3 * rMPC_GradU_2_3);
    IF rMPC_U_2_3 < rMPC_Umin_3 THEN
        rMPC_U_2_3 := rMPC_Umin_3;
    ELSIF rMPC_U_2_3 > rMPC_Umax_3 THEN
        rMPC_U_2_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_2_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_3_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_2_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[2,4] *)
    rMPC_U_2_4 := rMPC_U_2_4 - (rMPC_StepAlpha_4 * rMPC_GradU_2_4);
    IF rMPC_U_2_4 < rMPC_Umin_4 THEN
        rMPC_U_2_4 := rMPC_Umin_4;
    ELSIF rMPC_U_2_4 > rMPC_Umax_4 THEN
        rMPC_U_2_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 1 --- *)
    rMPC_GradU_1_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_2_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_1_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[1,1] *)
    rMPC_U_1_1 := rMPC_U_1_1 - (rMPC_StepAlpha_1 * rMPC_GradU_1_1);
    IF rMPC_U_1_1 < rMPC_Umin_1 THEN
        rMPC_U_1_1 := rMPC_Umin_1;
    ELSIF rMPC_U_1_1 > rMPC_Umax_1 THEN
        rMPC_U_1_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_1_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_2_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_1_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[1,2] *)
    rMPC_U_1_2 := rMPC_U_1_2 - (rMPC_StepAlpha_2 * rMPC_GradU_1_2);
    IF rMPC_U_1_2 < rMPC_Umin_2 THEN
        rMPC_U_1_2 := rMPC_Umin_2;
    ELSIF rMPC_U_1_2 > rMPC_Umax_2 THEN
        rMPC_U_1_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_1_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_2_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_1_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[1,3] *)
    rMPC_U_1_3 := rMPC_U_1_3 - (rMPC_StepAlpha_3 * rMPC_GradU_1_3);
    IF rMPC_U_1_3 < rMPC_Umin_3 THEN
        rMPC_U_1_3 := rMPC_Umin_3;
    ELSIF rMPC_U_1_3 > rMPC_Umax_3 THEN
        rMPC_U_1_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_1_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_2_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_1_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[1,4] *)
    rMPC_U_1_4 := rMPC_U_1_4 - (rMPC_StepAlpha_4 * rMPC_GradU_1_4);
    IF rMPC_U_1_4 < rMPC_Umin_4 THEN
        rMPC_U_1_4 := rMPC_Umin_4;
    ELSIF rMPC_U_1_4 > rMPC_Umax_4 THEN
        rMPC_U_1_4 := rMPC_Umax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 0 --- *)
    rMPC_GradU_0_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_1_8)) + 1.2 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_0_1);
    (* Projected Gradient Descent Update & Box Constraint Projection u[0,1] *)
    rMPC_U_0_1 := rMPC_U_0_1 - (rMPC_StepAlpha_1 * rMPC_GradU_0_1);
    IF rMPC_U_0_1 < rMPC_Umin_1 THEN
        rMPC_U_0_1 := rMPC_Umin_1;
    ELSIF rMPC_U_0_1 > rMPC_Umax_1 THEN
        rMPC_U_0_1 := rMPC_Umax_1;
    END_IF;
    rMPC_GradU_0_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_1_8)) + 1.2 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_0_2);
    (* Projected Gradient Descent Update & Box Constraint Projection u[0,2] *)
    rMPC_U_0_2 := rMPC_U_0_2 - (rMPC_StepAlpha_2 * rMPC_GradU_0_2);
    IF rMPC_U_0_2 < rMPC_Umin_2 THEN
        rMPC_U_0_2 := rMPC_Umin_2;
    ELSIF rMPC_U_0_2 > rMPC_Umax_2 THEN
        rMPC_U_0_2 := rMPC_Umax_2;
    END_IF;
    rMPC_GradU_0_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_1_8)) + 1.2 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_0_3);
    (* Projected Gradient Descent Update & Box Constraint Projection u[0,3] *)
    rMPC_U_0_3 := rMPC_U_0_3 - (rMPC_StepAlpha_3 * rMPC_GradU_0_3);
    IF rMPC_U_0_3 < rMPC_Umin_3 THEN
        rMPC_U_0_3 := rMPC_Umin_3;
    ELSIF rMPC_U_0_3 > rMPC_Umax_3 THEN
        rMPC_U_0_3 := rMPC_Umax_3;
    END_IF;
    rMPC_GradU_0_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_1_8)) + 1.2 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_0_4);
    (* Projected Gradient Descent Update & Box Constraint Projection u[0,4] *)
    rMPC_U_0_4 := rMPC_U_0_4 - (rMPC_StepAlpha_4 * rMPC_GradU_0_4);
    IF rMPC_U_0_4 < rMPC_Umin_4 THEN
        rMPC_U_0_4 := rMPC_Umin_4;
    ELSIF rMPC_U_0_4 > rMPC_Umax_4 THEN
        rMPC_U_0_4 := rMPC_Umax_4;
    END_IF;

    (* --- Second Unrolled Forward Rollout & PGD Refinement Pass (Pass 2) --- *)
    rMPC_X_1_1 := ((rA_1_1 * rX_State_1) + (rA_1_2 * rX_State_2) + (rA_1_3 * rX_State_3) + (rA_1_4 * rX_State_4) + (rA_1_5 * rX_State_5) + (rA_1_6 * rX_State_6) + (rA_1_7 * rX_State_7) + (rA_1_8 * rX_State_8)) + ((rB_1_1 * rMPC_U_0_1) + (rB_1_2 * rMPC_U_0_2) + (rB_1_3 * rMPC_U_0_3) + (rB_1_4 * rMPC_U_0_4));
    rMPC_E_1_1 := rMPC_X_1_1 - rMPC_Ref_1;
    rMPC_X_1_2 := ((rA_2_1 * rX_State_1) + (rA_2_2 * rX_State_2) + (rA_2_3 * rX_State_3) + (rA_2_4 * rX_State_4) + (rA_2_5 * rX_State_5) + (rA_2_6 * rX_State_6) + (rA_2_7 * rX_State_7) + (rA_2_8 * rX_State_8)) + ((rB_2_1 * rMPC_U_0_1) + (rB_2_2 * rMPC_U_0_2) + (rB_2_3 * rMPC_U_0_3) + (rB_2_4 * rMPC_U_0_4));
    rMPC_E_1_2 := rMPC_X_1_2 - rMPC_Ref_2;
    rMPC_X_1_3 := ((rA_3_1 * rX_State_1) + (rA_3_2 * rX_State_2) + (rA_3_3 * rX_State_3) + (rA_3_4 * rX_State_4) + (rA_3_5 * rX_State_5) + (rA_3_6 * rX_State_6) + (rA_3_7 * rX_State_7) + (rA_3_8 * rX_State_8)) + ((rB_3_1 * rMPC_U_0_1) + (rB_3_2 * rMPC_U_0_2) + (rB_3_3 * rMPC_U_0_3) + (rB_3_4 * rMPC_U_0_4));
    rMPC_E_1_3 := rMPC_X_1_3 - rMPC_Ref_3;
    rMPC_X_1_4 := ((rA_4_1 * rX_State_1) + (rA_4_2 * rX_State_2) + (rA_4_3 * rX_State_3) + (rA_4_4 * rX_State_4) + (rA_4_5 * rX_State_5) + (rA_4_6 * rX_State_6) + (rA_4_7 * rX_State_7) + (rA_4_8 * rX_State_8)) + ((rB_4_1 * rMPC_U_0_1) + (rB_4_2 * rMPC_U_0_2) + (rB_4_3 * rMPC_U_0_3) + (rB_4_4 * rMPC_U_0_4));
    rMPC_E_1_4 := rMPC_X_1_4 - rMPC_Ref_4;
    rMPC_X_1_5 := ((rA_5_1 * rX_State_1) + (rA_5_2 * rX_State_2) + (rA_5_3 * rX_State_3) + (rA_5_4 * rX_State_4) + (rA_5_5 * rX_State_5) + (rA_5_6 * rX_State_6) + (rA_5_7 * rX_State_7) + (rA_5_8 * rX_State_8)) + ((rB_5_1 * rMPC_U_0_1) + (rB_5_2 * rMPC_U_0_2) + (rB_5_3 * rMPC_U_0_3) + (rB_5_4 * rMPC_U_0_4));
    rMPC_E_1_5 := rMPC_X_1_5 - rMPC_Ref_5;
    rMPC_X_1_6 := ((rA_6_1 * rX_State_1) + (rA_6_2 * rX_State_2) + (rA_6_3 * rX_State_3) + (rA_6_4 * rX_State_4) + (rA_6_5 * rX_State_5) + (rA_6_6 * rX_State_6) + (rA_6_7 * rX_State_7) + (rA_6_8 * rX_State_8)) + ((rB_6_1 * rMPC_U_0_1) + (rB_6_2 * rMPC_U_0_2) + (rB_6_3 * rMPC_U_0_3) + (rB_6_4 * rMPC_U_0_4));
    rMPC_E_1_6 := rMPC_X_1_6 - rMPC_Ref_6;
    rMPC_X_1_7 := ((rA_7_1 * rX_State_1) + (rA_7_2 * rX_State_2) + (rA_7_3 * rX_State_3) + (rA_7_4 * rX_State_4) + (rA_7_5 * rX_State_5) + (rA_7_6 * rX_State_6) + (rA_7_7 * rX_State_7) + (rA_7_8 * rX_State_8)) + ((rB_7_1 * rMPC_U_0_1) + (rB_7_2 * rMPC_U_0_2) + (rB_7_3 * rMPC_U_0_3) + (rB_7_4 * rMPC_U_0_4));
    rMPC_E_1_7 := rMPC_X_1_7 - rMPC_Ref_7;
    rMPC_X_1_8 := ((rA_8_1 * rX_State_1) + (rA_8_2 * rX_State_2) + (rA_8_3 * rX_State_3) + (rA_8_4 * rX_State_4) + (rA_8_5 * rX_State_5) + (rA_8_6 * rX_State_6) + (rA_8_7 * rX_State_7) + (rA_8_8 * rX_State_8)) + ((rB_8_1 * rMPC_U_0_1) + (rB_8_2 * rMPC_U_0_2) + (rB_8_3 * rMPC_U_0_3) + (rB_8_4 * rMPC_U_0_4));
    rMPC_E_1_8 := rMPC_X_1_8 - rMPC_Ref_8;
    rMPC_X_2_1 := ((rA_1_1 * rMPC_X_1_1) + (rA_1_2 * rMPC_X_1_2) + (rA_1_3 * rMPC_X_1_3) + (rA_1_4 * rMPC_X_1_4) + (rA_1_5 * rMPC_X_1_5) + (rA_1_6 * rMPC_X_1_6) + (rA_1_7 * rMPC_X_1_7) + (rA_1_8 * rMPC_X_1_8)) + ((rB_1_1 * rMPC_U_1_1) + (rB_1_2 * rMPC_U_1_2) + (rB_1_3 * rMPC_U_1_3) + (rB_1_4 * rMPC_U_1_4));
    rMPC_E_2_1 := rMPC_X_2_1 - rMPC_Ref_1;
    rMPC_X_2_2 := ((rA_2_1 * rMPC_X_1_1) + (rA_2_2 * rMPC_X_1_2) + (rA_2_3 * rMPC_X_1_3) + (rA_2_4 * rMPC_X_1_4) + (rA_2_5 * rMPC_X_1_5) + (rA_2_6 * rMPC_X_1_6) + (rA_2_7 * rMPC_X_1_7) + (rA_2_8 * rMPC_X_1_8)) + ((rB_2_1 * rMPC_U_1_1) + (rB_2_2 * rMPC_U_1_2) + (rB_2_3 * rMPC_U_1_3) + (rB_2_4 * rMPC_U_1_4));
    rMPC_E_2_2 := rMPC_X_2_2 - rMPC_Ref_2;
    rMPC_X_2_3 := ((rA_3_1 * rMPC_X_1_1) + (rA_3_2 * rMPC_X_1_2) + (rA_3_3 * rMPC_X_1_3) + (rA_3_4 * rMPC_X_1_4) + (rA_3_5 * rMPC_X_1_5) + (rA_3_6 * rMPC_X_1_6) + (rA_3_7 * rMPC_X_1_7) + (rA_3_8 * rMPC_X_1_8)) + ((rB_3_1 * rMPC_U_1_1) + (rB_3_2 * rMPC_U_1_2) + (rB_3_3 * rMPC_U_1_3) + (rB_3_4 * rMPC_U_1_4));
    rMPC_E_2_3 := rMPC_X_2_3 - rMPC_Ref_3;
    rMPC_X_2_4 := ((rA_4_1 * rMPC_X_1_1) + (rA_4_2 * rMPC_X_1_2) + (rA_4_3 * rMPC_X_1_3) + (rA_4_4 * rMPC_X_1_4) + (rA_4_5 * rMPC_X_1_5) + (rA_4_6 * rMPC_X_1_6) + (rA_4_7 * rMPC_X_1_7) + (rA_4_8 * rMPC_X_1_8)) + ((rB_4_1 * rMPC_U_1_1) + (rB_4_2 * rMPC_U_1_2) + (rB_4_3 * rMPC_U_1_3) + (rB_4_4 * rMPC_U_1_4));
    rMPC_E_2_4 := rMPC_X_2_4 - rMPC_Ref_4;
    rMPC_X_2_5 := ((rA_5_1 * rMPC_X_1_1) + (rA_5_2 * rMPC_X_1_2) + (rA_5_3 * rMPC_X_1_3) + (rA_5_4 * rMPC_X_1_4) + (rA_5_5 * rMPC_X_1_5) + (rA_5_6 * rMPC_X_1_6) + (rA_5_7 * rMPC_X_1_7) + (rA_5_8 * rMPC_X_1_8)) + ((rB_5_1 * rMPC_U_1_1) + (rB_5_2 * rMPC_U_1_2) + (rB_5_3 * rMPC_U_1_3) + (rB_5_4 * rMPC_U_1_4));
    rMPC_E_2_5 := rMPC_X_2_5 - rMPC_Ref_5;
    rMPC_X_2_6 := ((rA_6_1 * rMPC_X_1_1) + (rA_6_2 * rMPC_X_1_2) + (rA_6_3 * rMPC_X_1_3) + (rA_6_4 * rMPC_X_1_4) + (rA_6_5 * rMPC_X_1_5) + (rA_6_6 * rMPC_X_1_6) + (rA_6_7 * rMPC_X_1_7) + (rA_6_8 * rMPC_X_1_8)) + ((rB_6_1 * rMPC_U_1_1) + (rB_6_2 * rMPC_U_1_2) + (rB_6_3 * rMPC_U_1_3) + (rB_6_4 * rMPC_U_1_4));
    rMPC_E_2_6 := rMPC_X_2_6 - rMPC_Ref_6;
    rMPC_X_2_7 := ((rA_7_1 * rMPC_X_1_1) + (rA_7_2 * rMPC_X_1_2) + (rA_7_3 * rMPC_X_1_3) + (rA_7_4 * rMPC_X_1_4) + (rA_7_5 * rMPC_X_1_5) + (rA_7_6 * rMPC_X_1_6) + (rA_7_7 * rMPC_X_1_7) + (rA_7_8 * rMPC_X_1_8)) + ((rB_7_1 * rMPC_U_1_1) + (rB_7_2 * rMPC_U_1_2) + (rB_7_3 * rMPC_U_1_3) + (rB_7_4 * rMPC_U_1_4));
    rMPC_E_2_7 := rMPC_X_2_7 - rMPC_Ref_7;
    rMPC_X_2_8 := ((rA_8_1 * rMPC_X_1_1) + (rA_8_2 * rMPC_X_1_2) + (rA_8_3 * rMPC_X_1_3) + (rA_8_4 * rMPC_X_1_4) + (rA_8_5 * rMPC_X_1_5) + (rA_8_6 * rMPC_X_1_6) + (rA_8_7 * rMPC_X_1_7) + (rA_8_8 * rMPC_X_1_8)) + ((rB_8_1 * rMPC_U_1_1) + (rB_8_2 * rMPC_U_1_2) + (rB_8_3 * rMPC_U_1_3) + (rB_8_4 * rMPC_U_1_4));
    rMPC_E_2_8 := rMPC_X_2_8 - rMPC_Ref_8;
    rMPC_X_3_1 := ((rA_1_1 * rMPC_X_2_1) + (rA_1_2 * rMPC_X_2_2) + (rA_1_3 * rMPC_X_2_3) + (rA_1_4 * rMPC_X_2_4) + (rA_1_5 * rMPC_X_2_5) + (rA_1_6 * rMPC_X_2_6) + (rA_1_7 * rMPC_X_2_7) + (rA_1_8 * rMPC_X_2_8)) + ((rB_1_1 * rMPC_U_2_1) + (rB_1_2 * rMPC_U_2_2) + (rB_1_3 * rMPC_U_2_3) + (rB_1_4 * rMPC_U_2_4));
    rMPC_E_3_1 := rMPC_X_3_1 - rMPC_Ref_1;
    rMPC_X_3_2 := ((rA_2_1 * rMPC_X_2_1) + (rA_2_2 * rMPC_X_2_2) + (rA_2_3 * rMPC_X_2_3) + (rA_2_4 * rMPC_X_2_4) + (rA_2_5 * rMPC_X_2_5) + (rA_2_6 * rMPC_X_2_6) + (rA_2_7 * rMPC_X_2_7) + (rA_2_8 * rMPC_X_2_8)) + ((rB_2_1 * rMPC_U_2_1) + (rB_2_2 * rMPC_U_2_2) + (rB_2_3 * rMPC_U_2_3) + (rB_2_4 * rMPC_U_2_4));
    rMPC_E_3_2 := rMPC_X_3_2 - rMPC_Ref_2;
    rMPC_X_3_3 := ((rA_3_1 * rMPC_X_2_1) + (rA_3_2 * rMPC_X_2_2) + (rA_3_3 * rMPC_X_2_3) + (rA_3_4 * rMPC_X_2_4) + (rA_3_5 * rMPC_X_2_5) + (rA_3_6 * rMPC_X_2_6) + (rA_3_7 * rMPC_X_2_7) + (rA_3_8 * rMPC_X_2_8)) + ((rB_3_1 * rMPC_U_2_1) + (rB_3_2 * rMPC_U_2_2) + (rB_3_3 * rMPC_U_2_3) + (rB_3_4 * rMPC_U_2_4));
    rMPC_E_3_3 := rMPC_X_3_3 - rMPC_Ref_3;
    rMPC_X_3_4 := ((rA_4_1 * rMPC_X_2_1) + (rA_4_2 * rMPC_X_2_2) + (rA_4_3 * rMPC_X_2_3) + (rA_4_4 * rMPC_X_2_4) + (rA_4_5 * rMPC_X_2_5) + (rA_4_6 * rMPC_X_2_6) + (rA_4_7 * rMPC_X_2_7) + (rA_4_8 * rMPC_X_2_8)) + ((rB_4_1 * rMPC_U_2_1) + (rB_4_2 * rMPC_U_2_2) + (rB_4_3 * rMPC_U_2_3) + (rB_4_4 * rMPC_U_2_4));
    rMPC_E_3_4 := rMPC_X_3_4 - rMPC_Ref_4;
    rMPC_X_3_5 := ((rA_5_1 * rMPC_X_2_1) + (rA_5_2 * rMPC_X_2_2) + (rA_5_3 * rMPC_X_2_3) + (rA_5_4 * rMPC_X_2_4) + (rA_5_5 * rMPC_X_2_5) + (rA_5_6 * rMPC_X_2_6) + (rA_5_7 * rMPC_X_2_7) + (rA_5_8 * rMPC_X_2_8)) + ((rB_5_1 * rMPC_U_2_1) + (rB_5_2 * rMPC_U_2_2) + (rB_5_3 * rMPC_U_2_3) + (rB_5_4 * rMPC_U_2_4));
    rMPC_E_3_5 := rMPC_X_3_5 - rMPC_Ref_5;
    rMPC_X_3_6 := ((rA_6_1 * rMPC_X_2_1) + (rA_6_2 * rMPC_X_2_2) + (rA_6_3 * rMPC_X_2_3) + (rA_6_4 * rMPC_X_2_4) + (rA_6_5 * rMPC_X_2_5) + (rA_6_6 * rMPC_X_2_6) + (rA_6_7 * rMPC_X_2_7) + (rA_6_8 * rMPC_X_2_8)) + ((rB_6_1 * rMPC_U_2_1) + (rB_6_2 * rMPC_U_2_2) + (rB_6_3 * rMPC_U_2_3) + (rB_6_4 * rMPC_U_2_4));
    rMPC_E_3_6 := rMPC_X_3_6 - rMPC_Ref_6;
    rMPC_X_3_7 := ((rA_7_1 * rMPC_X_2_1) + (rA_7_2 * rMPC_X_2_2) + (rA_7_3 * rMPC_X_2_3) + (rA_7_4 * rMPC_X_2_4) + (rA_7_5 * rMPC_X_2_5) + (rA_7_6 * rMPC_X_2_6) + (rA_7_7 * rMPC_X_2_7) + (rA_7_8 * rMPC_X_2_8)) + ((rB_7_1 * rMPC_U_2_1) + (rB_7_2 * rMPC_U_2_2) + (rB_7_3 * rMPC_U_2_3) + (rB_7_4 * rMPC_U_2_4));
    rMPC_E_3_7 := rMPC_X_3_7 - rMPC_Ref_7;
    rMPC_X_3_8 := ((rA_8_1 * rMPC_X_2_1) + (rA_8_2 * rMPC_X_2_2) + (rA_8_3 * rMPC_X_2_3) + (rA_8_4 * rMPC_X_2_4) + (rA_8_5 * rMPC_X_2_5) + (rA_8_6 * rMPC_X_2_6) + (rA_8_7 * rMPC_X_2_7) + (rA_8_8 * rMPC_X_2_8)) + ((rB_8_1 * rMPC_U_2_1) + (rB_8_2 * rMPC_U_2_2) + (rB_8_3 * rMPC_U_2_3) + (rB_8_4 * rMPC_U_2_4));
    rMPC_E_3_8 := rMPC_X_3_8 - rMPC_Ref_8;
    rMPC_X_4_1 := ((rA_1_1 * rMPC_X_3_1) + (rA_1_2 * rMPC_X_3_2) + (rA_1_3 * rMPC_X_3_3) + (rA_1_4 * rMPC_X_3_4) + (rA_1_5 * rMPC_X_3_5) + (rA_1_6 * rMPC_X_3_6) + (rA_1_7 * rMPC_X_3_7) + (rA_1_8 * rMPC_X_3_8)) + ((rB_1_1 * rMPC_U_3_1) + (rB_1_2 * rMPC_U_3_2) + (rB_1_3 * rMPC_U_3_3) + (rB_1_4 * rMPC_U_3_4));
    rMPC_E_4_1 := rMPC_X_4_1 - rMPC_Ref_1;
    rMPC_X_4_2 := ((rA_2_1 * rMPC_X_3_1) + (rA_2_2 * rMPC_X_3_2) + (rA_2_3 * rMPC_X_3_3) + (rA_2_4 * rMPC_X_3_4) + (rA_2_5 * rMPC_X_3_5) + (rA_2_6 * rMPC_X_3_6) + (rA_2_7 * rMPC_X_3_7) + (rA_2_8 * rMPC_X_3_8)) + ((rB_2_1 * rMPC_U_3_1) + (rB_2_2 * rMPC_U_3_2) + (rB_2_3 * rMPC_U_3_3) + (rB_2_4 * rMPC_U_3_4));
    rMPC_E_4_2 := rMPC_X_4_2 - rMPC_Ref_2;
    rMPC_X_4_3 := ((rA_3_1 * rMPC_X_3_1) + (rA_3_2 * rMPC_X_3_2) + (rA_3_3 * rMPC_X_3_3) + (rA_3_4 * rMPC_X_3_4) + (rA_3_5 * rMPC_X_3_5) + (rA_3_6 * rMPC_X_3_6) + (rA_3_7 * rMPC_X_3_7) + (rA_3_8 * rMPC_X_3_8)) + ((rB_3_1 * rMPC_U_3_1) + (rB_3_2 * rMPC_U_3_2) + (rB_3_3 * rMPC_U_3_3) + (rB_3_4 * rMPC_U_3_4));
    rMPC_E_4_3 := rMPC_X_4_3 - rMPC_Ref_3;
    rMPC_X_4_4 := ((rA_4_1 * rMPC_X_3_1) + (rA_4_2 * rMPC_X_3_2) + (rA_4_3 * rMPC_X_3_3) + (rA_4_4 * rMPC_X_3_4) + (rA_4_5 * rMPC_X_3_5) + (rA_4_6 * rMPC_X_3_6) + (rA_4_7 * rMPC_X_3_7) + (rA_4_8 * rMPC_X_3_8)) + ((rB_4_1 * rMPC_U_3_1) + (rB_4_2 * rMPC_U_3_2) + (rB_4_3 * rMPC_U_3_3) + (rB_4_4 * rMPC_U_3_4));
    rMPC_E_4_4 := rMPC_X_4_4 - rMPC_Ref_4;
    rMPC_X_4_5 := ((rA_5_1 * rMPC_X_3_1) + (rA_5_2 * rMPC_X_3_2) + (rA_5_3 * rMPC_X_3_3) + (rA_5_4 * rMPC_X_3_4) + (rA_5_5 * rMPC_X_3_5) + (rA_5_6 * rMPC_X_3_6) + (rA_5_7 * rMPC_X_3_7) + (rA_5_8 * rMPC_X_3_8)) + ((rB_5_1 * rMPC_U_3_1) + (rB_5_2 * rMPC_U_3_2) + (rB_5_3 * rMPC_U_3_3) + (rB_5_4 * rMPC_U_3_4));
    rMPC_E_4_5 := rMPC_X_4_5 - rMPC_Ref_5;
    rMPC_X_4_6 := ((rA_6_1 * rMPC_X_3_1) + (rA_6_2 * rMPC_X_3_2) + (rA_6_3 * rMPC_X_3_3) + (rA_6_4 * rMPC_X_3_4) + (rA_6_5 * rMPC_X_3_5) + (rA_6_6 * rMPC_X_3_6) + (rA_6_7 * rMPC_X_3_7) + (rA_6_8 * rMPC_X_3_8)) + ((rB_6_1 * rMPC_U_3_1) + (rB_6_2 * rMPC_U_3_2) + (rB_6_3 * rMPC_U_3_3) + (rB_6_4 * rMPC_U_3_4));
    rMPC_E_4_6 := rMPC_X_4_6 - rMPC_Ref_6;
    rMPC_X_4_7 := ((rA_7_1 * rMPC_X_3_1) + (rA_7_2 * rMPC_X_3_2) + (rA_7_3 * rMPC_X_3_3) + (rA_7_4 * rMPC_X_3_4) + (rA_7_5 * rMPC_X_3_5) + (rA_7_6 * rMPC_X_3_6) + (rA_7_7 * rMPC_X_3_7) + (rA_7_8 * rMPC_X_3_8)) + ((rB_7_1 * rMPC_U_3_1) + (rB_7_2 * rMPC_U_3_2) + (rB_7_3 * rMPC_U_3_3) + (rB_7_4 * rMPC_U_3_4));
    rMPC_E_4_7 := rMPC_X_4_7 - rMPC_Ref_7;
    rMPC_X_4_8 := ((rA_8_1 * rMPC_X_3_1) + (rA_8_2 * rMPC_X_3_2) + (rA_8_3 * rMPC_X_3_3) + (rA_8_4 * rMPC_X_3_4) + (rA_8_5 * rMPC_X_3_5) + (rA_8_6 * rMPC_X_3_6) + (rA_8_7 * rMPC_X_3_7) + (rA_8_8 * rMPC_X_3_8)) + ((rB_8_1 * rMPC_U_3_1) + (rB_8_2 * rMPC_U_3_2) + (rB_8_3 * rMPC_U_3_3) + (rB_8_4 * rMPC_U_3_4));
    rMPC_E_4_8 := rMPC_X_4_8 - rMPC_Ref_8;
    rMPC_X_5_1 := ((rA_1_1 * rMPC_X_4_1) + (rA_1_2 * rMPC_X_4_2) + (rA_1_3 * rMPC_X_4_3) + (rA_1_4 * rMPC_X_4_4) + (rA_1_5 * rMPC_X_4_5) + (rA_1_6 * rMPC_X_4_6) + (rA_1_7 * rMPC_X_4_7) + (rA_1_8 * rMPC_X_4_8)) + ((rB_1_1 * rMPC_U_4_1) + (rB_1_2 * rMPC_U_4_2) + (rB_1_3 * rMPC_U_4_3) + (rB_1_4 * rMPC_U_4_4));
    rMPC_E_5_1 := rMPC_X_5_1 - rMPC_Ref_1;
    rMPC_X_5_2 := ((rA_2_1 * rMPC_X_4_1) + (rA_2_2 * rMPC_X_4_2) + (rA_2_3 * rMPC_X_4_3) + (rA_2_4 * rMPC_X_4_4) + (rA_2_5 * rMPC_X_4_5) + (rA_2_6 * rMPC_X_4_6) + (rA_2_7 * rMPC_X_4_7) + (rA_2_8 * rMPC_X_4_8)) + ((rB_2_1 * rMPC_U_4_1) + (rB_2_2 * rMPC_U_4_2) + (rB_2_3 * rMPC_U_4_3) + (rB_2_4 * rMPC_U_4_4));
    rMPC_E_5_2 := rMPC_X_5_2 - rMPC_Ref_2;
    rMPC_X_5_3 := ((rA_3_1 * rMPC_X_4_1) + (rA_3_2 * rMPC_X_4_2) + (rA_3_3 * rMPC_X_4_3) + (rA_3_4 * rMPC_X_4_4) + (rA_3_5 * rMPC_X_4_5) + (rA_3_6 * rMPC_X_4_6) + (rA_3_7 * rMPC_X_4_7) + (rA_3_8 * rMPC_X_4_8)) + ((rB_3_1 * rMPC_U_4_1) + (rB_3_2 * rMPC_U_4_2) + (rB_3_3 * rMPC_U_4_3) + (rB_3_4 * rMPC_U_4_4));
    rMPC_E_5_3 := rMPC_X_5_3 - rMPC_Ref_3;
    rMPC_X_5_4 := ((rA_4_1 * rMPC_X_4_1) + (rA_4_2 * rMPC_X_4_2) + (rA_4_3 * rMPC_X_4_3) + (rA_4_4 * rMPC_X_4_4) + (rA_4_5 * rMPC_X_4_5) + (rA_4_6 * rMPC_X_4_6) + (rA_4_7 * rMPC_X_4_7) + (rA_4_8 * rMPC_X_4_8)) + ((rB_4_1 * rMPC_U_4_1) + (rB_4_2 * rMPC_U_4_2) + (rB_4_3 * rMPC_U_4_3) + (rB_4_4 * rMPC_U_4_4));
    rMPC_E_5_4 := rMPC_X_5_4 - rMPC_Ref_4;
    rMPC_X_5_5 := ((rA_5_1 * rMPC_X_4_1) + (rA_5_2 * rMPC_X_4_2) + (rA_5_3 * rMPC_X_4_3) + (rA_5_4 * rMPC_X_4_4) + (rA_5_5 * rMPC_X_4_5) + (rA_5_6 * rMPC_X_4_6) + (rA_5_7 * rMPC_X_4_7) + (rA_5_8 * rMPC_X_4_8)) + ((rB_5_1 * rMPC_U_4_1) + (rB_5_2 * rMPC_U_4_2) + (rB_5_3 * rMPC_U_4_3) + (rB_5_4 * rMPC_U_4_4));
    rMPC_E_5_5 := rMPC_X_5_5 - rMPC_Ref_5;
    rMPC_X_5_6 := ((rA_6_1 * rMPC_X_4_1) + (rA_6_2 * rMPC_X_4_2) + (rA_6_3 * rMPC_X_4_3) + (rA_6_4 * rMPC_X_4_4) + (rA_6_5 * rMPC_X_4_5) + (rA_6_6 * rMPC_X_4_6) + (rA_6_7 * rMPC_X_4_7) + (rA_6_8 * rMPC_X_4_8)) + ((rB_6_1 * rMPC_U_4_1) + (rB_6_2 * rMPC_U_4_2) + (rB_6_3 * rMPC_U_4_3) + (rB_6_4 * rMPC_U_4_4));
    rMPC_E_5_6 := rMPC_X_5_6 - rMPC_Ref_6;
    rMPC_X_5_7 := ((rA_7_1 * rMPC_X_4_1) + (rA_7_2 * rMPC_X_4_2) + (rA_7_3 * rMPC_X_4_3) + (rA_7_4 * rMPC_X_4_4) + (rA_7_5 * rMPC_X_4_5) + (rA_7_6 * rMPC_X_4_6) + (rA_7_7 * rMPC_X_4_7) + (rA_7_8 * rMPC_X_4_8)) + ((rB_7_1 * rMPC_U_4_1) + (rB_7_2 * rMPC_U_4_2) + (rB_7_3 * rMPC_U_4_3) + (rB_7_4 * rMPC_U_4_4));
    rMPC_E_5_7 := rMPC_X_5_7 - rMPC_Ref_7;
    rMPC_X_5_8 := ((rA_8_1 * rMPC_X_4_1) + (rA_8_2 * rMPC_X_4_2) + (rA_8_3 * rMPC_X_4_3) + (rA_8_4 * rMPC_X_4_4) + (rA_8_5 * rMPC_X_4_5) + (rA_8_6 * rMPC_X_4_6) + (rA_8_7 * rMPC_X_4_7) + (rA_8_8 * rMPC_X_4_8)) + ((rB_8_1 * rMPC_U_4_1) + (rB_8_2 * rMPC_U_4_2) + (rB_8_3 * rMPC_U_4_3) + (rB_8_4 * rMPC_U_4_4));
    rMPC_E_5_8 := rMPC_X_5_8 - rMPC_Ref_8;
    rMPC_X_6_1 := ((rA_1_1 * rMPC_X_5_1) + (rA_1_2 * rMPC_X_5_2) + (rA_1_3 * rMPC_X_5_3) + (rA_1_4 * rMPC_X_5_4) + (rA_1_5 * rMPC_X_5_5) + (rA_1_6 * rMPC_X_5_6) + (rA_1_7 * rMPC_X_5_7) + (rA_1_8 * rMPC_X_5_8)) + ((rB_1_1 * rMPC_U_5_1) + (rB_1_2 * rMPC_U_5_2) + (rB_1_3 * rMPC_U_5_3) + (rB_1_4 * rMPC_U_5_4));
    rMPC_E_6_1 := rMPC_X_6_1 - rMPC_Ref_1;
    rMPC_X_6_2 := ((rA_2_1 * rMPC_X_5_1) + (rA_2_2 * rMPC_X_5_2) + (rA_2_3 * rMPC_X_5_3) + (rA_2_4 * rMPC_X_5_4) + (rA_2_5 * rMPC_X_5_5) + (rA_2_6 * rMPC_X_5_6) + (rA_2_7 * rMPC_X_5_7) + (rA_2_8 * rMPC_X_5_8)) + ((rB_2_1 * rMPC_U_5_1) + (rB_2_2 * rMPC_U_5_2) + (rB_2_3 * rMPC_U_5_3) + (rB_2_4 * rMPC_U_5_4));
    rMPC_E_6_2 := rMPC_X_6_2 - rMPC_Ref_2;
    rMPC_X_6_3 := ((rA_3_1 * rMPC_X_5_1) + (rA_3_2 * rMPC_X_5_2) + (rA_3_3 * rMPC_X_5_3) + (rA_3_4 * rMPC_X_5_4) + (rA_3_5 * rMPC_X_5_5) + (rA_3_6 * rMPC_X_5_6) + (rA_3_7 * rMPC_X_5_7) + (rA_3_8 * rMPC_X_5_8)) + ((rB_3_1 * rMPC_U_5_1) + (rB_3_2 * rMPC_U_5_2) + (rB_3_3 * rMPC_U_5_3) + (rB_3_4 * rMPC_U_5_4));
    rMPC_E_6_3 := rMPC_X_6_3 - rMPC_Ref_3;
    rMPC_X_6_4 := ((rA_4_1 * rMPC_X_5_1) + (rA_4_2 * rMPC_X_5_2) + (rA_4_3 * rMPC_X_5_3) + (rA_4_4 * rMPC_X_5_4) + (rA_4_5 * rMPC_X_5_5) + (rA_4_6 * rMPC_X_5_6) + (rA_4_7 * rMPC_X_5_7) + (rA_4_8 * rMPC_X_5_8)) + ((rB_4_1 * rMPC_U_5_1) + (rB_4_2 * rMPC_U_5_2) + (rB_4_3 * rMPC_U_5_3) + (rB_4_4 * rMPC_U_5_4));
    rMPC_E_6_4 := rMPC_X_6_4 - rMPC_Ref_4;
    rMPC_X_6_5 := ((rA_5_1 * rMPC_X_5_1) + (rA_5_2 * rMPC_X_5_2) + (rA_5_3 * rMPC_X_5_3) + (rA_5_4 * rMPC_X_5_4) + (rA_5_5 * rMPC_X_5_5) + (rA_5_6 * rMPC_X_5_6) + (rA_5_7 * rMPC_X_5_7) + (rA_5_8 * rMPC_X_5_8)) + ((rB_5_1 * rMPC_U_5_1) + (rB_5_2 * rMPC_U_5_2) + (rB_5_3 * rMPC_U_5_3) + (rB_5_4 * rMPC_U_5_4));
    rMPC_E_6_5 := rMPC_X_6_5 - rMPC_Ref_5;
    rMPC_X_6_6 := ((rA_6_1 * rMPC_X_5_1) + (rA_6_2 * rMPC_X_5_2) + (rA_6_3 * rMPC_X_5_3) + (rA_6_4 * rMPC_X_5_4) + (rA_6_5 * rMPC_X_5_5) + (rA_6_6 * rMPC_X_5_6) + (rA_6_7 * rMPC_X_5_7) + (rA_6_8 * rMPC_X_5_8)) + ((rB_6_1 * rMPC_U_5_1) + (rB_6_2 * rMPC_U_5_2) + (rB_6_3 * rMPC_U_5_3) + (rB_6_4 * rMPC_U_5_4));
    rMPC_E_6_6 := rMPC_X_6_6 - rMPC_Ref_6;
    rMPC_X_6_7 := ((rA_7_1 * rMPC_X_5_1) + (rA_7_2 * rMPC_X_5_2) + (rA_7_3 * rMPC_X_5_3) + (rA_7_4 * rMPC_X_5_4) + (rA_7_5 * rMPC_X_5_5) + (rA_7_6 * rMPC_X_5_6) + (rA_7_7 * rMPC_X_5_7) + (rA_7_8 * rMPC_X_5_8)) + ((rB_7_1 * rMPC_U_5_1) + (rB_7_2 * rMPC_U_5_2) + (rB_7_3 * rMPC_U_5_3) + (rB_7_4 * rMPC_U_5_4));
    rMPC_E_6_7 := rMPC_X_6_7 - rMPC_Ref_7;
    rMPC_X_6_8 := ((rA_8_1 * rMPC_X_5_1) + (rA_8_2 * rMPC_X_5_2) + (rA_8_3 * rMPC_X_5_3) + (rA_8_4 * rMPC_X_5_4) + (rA_8_5 * rMPC_X_5_5) + (rA_8_6 * rMPC_X_5_6) + (rA_8_7 * rMPC_X_5_7) + (rA_8_8 * rMPC_X_5_8)) + ((rB_8_1 * rMPC_U_5_1) + (rB_8_2 * rMPC_U_5_2) + (rB_8_3 * rMPC_U_5_3) + (rB_8_4 * rMPC_U_5_4));
    rMPC_E_6_8 := rMPC_X_6_8 - rMPC_Ref_8;
    rMPC_X_7_1 := ((rA_1_1 * rMPC_X_6_1) + (rA_1_2 * rMPC_X_6_2) + (rA_1_3 * rMPC_X_6_3) + (rA_1_4 * rMPC_X_6_4) + (rA_1_5 * rMPC_X_6_5) + (rA_1_6 * rMPC_X_6_6) + (rA_1_7 * rMPC_X_6_7) + (rA_1_8 * rMPC_X_6_8)) + ((rB_1_1 * rMPC_U_6_1) + (rB_1_2 * rMPC_U_6_2) + (rB_1_3 * rMPC_U_6_3) + (rB_1_4 * rMPC_U_6_4));
    rMPC_E_7_1 := rMPC_X_7_1 - rMPC_Ref_1;
    rMPC_X_7_2 := ((rA_2_1 * rMPC_X_6_1) + (rA_2_2 * rMPC_X_6_2) + (rA_2_3 * rMPC_X_6_3) + (rA_2_4 * rMPC_X_6_4) + (rA_2_5 * rMPC_X_6_5) + (rA_2_6 * rMPC_X_6_6) + (rA_2_7 * rMPC_X_6_7) + (rA_2_8 * rMPC_X_6_8)) + ((rB_2_1 * rMPC_U_6_1) + (rB_2_2 * rMPC_U_6_2) + (rB_2_3 * rMPC_U_6_3) + (rB_2_4 * rMPC_U_6_4));
    rMPC_E_7_2 := rMPC_X_7_2 - rMPC_Ref_2;
    rMPC_X_7_3 := ((rA_3_1 * rMPC_X_6_1) + (rA_3_2 * rMPC_X_6_2) + (rA_3_3 * rMPC_X_6_3) + (rA_3_4 * rMPC_X_6_4) + (rA_3_5 * rMPC_X_6_5) + (rA_3_6 * rMPC_X_6_6) + (rA_3_7 * rMPC_X_6_7) + (rA_3_8 * rMPC_X_6_8)) + ((rB_3_1 * rMPC_U_6_1) + (rB_3_2 * rMPC_U_6_2) + (rB_3_3 * rMPC_U_6_3) + (rB_3_4 * rMPC_U_6_4));
    rMPC_E_7_3 := rMPC_X_7_3 - rMPC_Ref_3;
    rMPC_X_7_4 := ((rA_4_1 * rMPC_X_6_1) + (rA_4_2 * rMPC_X_6_2) + (rA_4_3 * rMPC_X_6_3) + (rA_4_4 * rMPC_X_6_4) + (rA_4_5 * rMPC_X_6_5) + (rA_4_6 * rMPC_X_6_6) + (rA_4_7 * rMPC_X_6_7) + (rA_4_8 * rMPC_X_6_8)) + ((rB_4_1 * rMPC_U_6_1) + (rB_4_2 * rMPC_U_6_2) + (rB_4_3 * rMPC_U_6_3) + (rB_4_4 * rMPC_U_6_4));
    rMPC_E_7_4 := rMPC_X_7_4 - rMPC_Ref_4;
    rMPC_X_7_5 := ((rA_5_1 * rMPC_X_6_1) + (rA_5_2 * rMPC_X_6_2) + (rA_5_3 * rMPC_X_6_3) + (rA_5_4 * rMPC_X_6_4) + (rA_5_5 * rMPC_X_6_5) + (rA_5_6 * rMPC_X_6_6) + (rA_5_7 * rMPC_X_6_7) + (rA_5_8 * rMPC_X_6_8)) + ((rB_5_1 * rMPC_U_6_1) + (rB_5_2 * rMPC_U_6_2) + (rB_5_3 * rMPC_U_6_3) + (rB_5_4 * rMPC_U_6_4));
    rMPC_E_7_5 := rMPC_X_7_5 - rMPC_Ref_5;
    rMPC_X_7_6 := ((rA_6_1 * rMPC_X_6_1) + (rA_6_2 * rMPC_X_6_2) + (rA_6_3 * rMPC_X_6_3) + (rA_6_4 * rMPC_X_6_4) + (rA_6_5 * rMPC_X_6_5) + (rA_6_6 * rMPC_X_6_6) + (rA_6_7 * rMPC_X_6_7) + (rA_6_8 * rMPC_X_6_8)) + ((rB_6_1 * rMPC_U_6_1) + (rB_6_2 * rMPC_U_6_2) + (rB_6_3 * rMPC_U_6_3) + (rB_6_4 * rMPC_U_6_4));
    rMPC_E_7_6 := rMPC_X_7_6 - rMPC_Ref_6;
    rMPC_X_7_7 := ((rA_7_1 * rMPC_X_6_1) + (rA_7_2 * rMPC_X_6_2) + (rA_7_3 * rMPC_X_6_3) + (rA_7_4 * rMPC_X_6_4) + (rA_7_5 * rMPC_X_6_5) + (rA_7_6 * rMPC_X_6_6) + (rA_7_7 * rMPC_X_6_7) + (rA_7_8 * rMPC_X_6_8)) + ((rB_7_1 * rMPC_U_6_1) + (rB_7_2 * rMPC_U_6_2) + (rB_7_3 * rMPC_U_6_3) + (rB_7_4 * rMPC_U_6_4));
    rMPC_E_7_7 := rMPC_X_7_7 - rMPC_Ref_7;
    rMPC_X_7_8 := ((rA_8_1 * rMPC_X_6_1) + (rA_8_2 * rMPC_X_6_2) + (rA_8_3 * rMPC_X_6_3) + (rA_8_4 * rMPC_X_6_4) + (rA_8_5 * rMPC_X_6_5) + (rA_8_6 * rMPC_X_6_6) + (rA_8_7 * rMPC_X_6_7) + (rA_8_8 * rMPC_X_6_8)) + ((rB_8_1 * rMPC_U_6_1) + (rB_8_2 * rMPC_U_6_2) + (rB_8_3 * rMPC_U_6_3) + (rB_8_4 * rMPC_U_6_4));
    rMPC_E_7_8 := rMPC_X_7_8 - rMPC_Ref_8;
    rMPC_X_8_1 := ((rA_1_1 * rMPC_X_7_1) + (rA_1_2 * rMPC_X_7_2) + (rA_1_3 * rMPC_X_7_3) + (rA_1_4 * rMPC_X_7_4) + (rA_1_5 * rMPC_X_7_5) + (rA_1_6 * rMPC_X_7_6) + (rA_1_7 * rMPC_X_7_7) + (rA_1_8 * rMPC_X_7_8)) + ((rB_1_1 * rMPC_U_7_1) + (rB_1_2 * rMPC_U_7_2) + (rB_1_3 * rMPC_U_7_3) + (rB_1_4 * rMPC_U_7_4));
    rMPC_E_8_1 := rMPC_X_8_1 - rMPC_Ref_1;
    rMPC_X_8_2 := ((rA_2_1 * rMPC_X_7_1) + (rA_2_2 * rMPC_X_7_2) + (rA_2_3 * rMPC_X_7_3) + (rA_2_4 * rMPC_X_7_4) + (rA_2_5 * rMPC_X_7_5) + (rA_2_6 * rMPC_X_7_6) + (rA_2_7 * rMPC_X_7_7) + (rA_2_8 * rMPC_X_7_8)) + ((rB_2_1 * rMPC_U_7_1) + (rB_2_2 * rMPC_U_7_2) + (rB_2_3 * rMPC_U_7_3) + (rB_2_4 * rMPC_U_7_4));
    rMPC_E_8_2 := rMPC_X_8_2 - rMPC_Ref_2;
    rMPC_X_8_3 := ((rA_3_1 * rMPC_X_7_1) + (rA_3_2 * rMPC_X_7_2) + (rA_3_3 * rMPC_X_7_3) + (rA_3_4 * rMPC_X_7_4) + (rA_3_5 * rMPC_X_7_5) + (rA_3_6 * rMPC_X_7_6) + (rA_3_7 * rMPC_X_7_7) + (rA_3_8 * rMPC_X_7_8)) + ((rB_3_1 * rMPC_U_7_1) + (rB_3_2 * rMPC_U_7_2) + (rB_3_3 * rMPC_U_7_3) + (rB_3_4 * rMPC_U_7_4));
    rMPC_E_8_3 := rMPC_X_8_3 - rMPC_Ref_3;
    rMPC_X_8_4 := ((rA_4_1 * rMPC_X_7_1) + (rA_4_2 * rMPC_X_7_2) + (rA_4_3 * rMPC_X_7_3) + (rA_4_4 * rMPC_X_7_4) + (rA_4_5 * rMPC_X_7_5) + (rA_4_6 * rMPC_X_7_6) + (rA_4_7 * rMPC_X_7_7) + (rA_4_8 * rMPC_X_7_8)) + ((rB_4_1 * rMPC_U_7_1) + (rB_4_2 * rMPC_U_7_2) + (rB_4_3 * rMPC_U_7_3) + (rB_4_4 * rMPC_U_7_4));
    rMPC_E_8_4 := rMPC_X_8_4 - rMPC_Ref_4;
    rMPC_X_8_5 := ((rA_5_1 * rMPC_X_7_1) + (rA_5_2 * rMPC_X_7_2) + (rA_5_3 * rMPC_X_7_3) + (rA_5_4 * rMPC_X_7_4) + (rA_5_5 * rMPC_X_7_5) + (rA_5_6 * rMPC_X_7_6) + (rA_5_7 * rMPC_X_7_7) + (rA_5_8 * rMPC_X_7_8)) + ((rB_5_1 * rMPC_U_7_1) + (rB_5_2 * rMPC_U_7_2) + (rB_5_3 * rMPC_U_7_3) + (rB_5_4 * rMPC_U_7_4));
    rMPC_E_8_5 := rMPC_X_8_5 - rMPC_Ref_5;
    rMPC_X_8_6 := ((rA_6_1 * rMPC_X_7_1) + (rA_6_2 * rMPC_X_7_2) + (rA_6_3 * rMPC_X_7_3) + (rA_6_4 * rMPC_X_7_4) + (rA_6_5 * rMPC_X_7_5) + (rA_6_6 * rMPC_X_7_6) + (rA_6_7 * rMPC_X_7_7) + (rA_6_8 * rMPC_X_7_8)) + ((rB_6_1 * rMPC_U_7_1) + (rB_6_2 * rMPC_U_7_2) + (rB_6_3 * rMPC_U_7_3) + (rB_6_4 * rMPC_U_7_4));
    rMPC_E_8_6 := rMPC_X_8_6 - rMPC_Ref_6;
    rMPC_X_8_7 := ((rA_7_1 * rMPC_X_7_1) + (rA_7_2 * rMPC_X_7_2) + (rA_7_3 * rMPC_X_7_3) + (rA_7_4 * rMPC_X_7_4) + (rA_7_5 * rMPC_X_7_5) + (rA_7_6 * rMPC_X_7_6) + (rA_7_7 * rMPC_X_7_7) + (rA_7_8 * rMPC_X_7_8)) + ((rB_7_1 * rMPC_U_7_1) + (rB_7_2 * rMPC_U_7_2) + (rB_7_3 * rMPC_U_7_3) + (rB_7_4 * rMPC_U_7_4));
    rMPC_E_8_7 := rMPC_X_8_7 - rMPC_Ref_7;
    rMPC_X_8_8 := ((rA_8_1 * rMPC_X_7_1) + (rA_8_2 * rMPC_X_7_2) + (rA_8_3 * rMPC_X_7_3) + (rA_8_4 * rMPC_X_7_4) + (rA_8_5 * rMPC_X_7_5) + (rA_8_6 * rMPC_X_7_6) + (rA_8_7 * rMPC_X_7_7) + (rA_8_8 * rMPC_X_7_8)) + ((rB_8_1 * rMPC_U_7_1) + (rB_8_2 * rMPC_U_7_2) + (rB_8_3 * rMPC_U_7_3) + (rB_8_4 * rMPC_U_7_4));
    rMPC_E_8_8 := rMPC_X_8_8 - rMPC_Ref_8;

    rMPC_DU_7_1 := rMPC_U_7_1 - rMPC_U_6_1;
    rMPC_GradU_7_1 := 2.0 * ((rB_1_1 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_1 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_1 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_1 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_1 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_1 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_1 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_1 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_7_1);
    rMPC_U_7_1 := rMPC_U_7_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_7_1);
    IF rMPC_U_7_1 < rMPC_Umin_1 THEN
        rMPC_U_7_1 := rMPC_Umin_1;
    ELSIF rMPC_U_7_1 > rMPC_Umax_1 THEN
        rMPC_U_7_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_7_2 := rMPC_U_7_2 - rMPC_U_6_2;
    rMPC_GradU_7_2 := 2.0 * ((rB_1_2 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_2 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_2 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_2 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_2 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_2 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_2 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_2 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_7_2);
    rMPC_U_7_2 := rMPC_U_7_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_7_2);
    IF rMPC_U_7_2 < rMPC_Umin_2 THEN
        rMPC_U_7_2 := rMPC_Umin_2;
    ELSIF rMPC_U_7_2 > rMPC_Umax_2 THEN
        rMPC_U_7_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_7_3 := rMPC_U_7_3 - rMPC_U_6_3;
    rMPC_GradU_7_3 := 2.0 * ((rB_1_3 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_3 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_3 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_3 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_3 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_3 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_3 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_3 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_7_3);
    rMPC_U_7_3 := rMPC_U_7_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_7_3);
    IF rMPC_U_7_3 < rMPC_Umin_3 THEN
        rMPC_U_7_3 := rMPC_Umin_3;
    ELSIF rMPC_U_7_3 > rMPC_Umax_3 THEN
        rMPC_U_7_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_7_4 := rMPC_U_7_4 - rMPC_U_6_4;
    rMPC_GradU_7_4 := 2.0 * ((rB_1_4 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_4 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_4 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_4 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_4 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_4 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_4 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_4 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_7_4);
    rMPC_U_7_4 := rMPC_U_7_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_7_4);
    IF rMPC_U_7_4 < rMPC_Umin_4 THEN
        rMPC_U_7_4 := rMPC_Umin_4;
    ELSIF rMPC_U_7_4 > rMPC_Umax_4 THEN
        rMPC_U_7_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_6_1 := rMPC_U_6_1 - rMPC_U_5_1;
    rMPC_GradU_6_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_6_1);
    rMPC_U_6_1 := rMPC_U_6_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_6_1);
    IF rMPC_U_6_1 < rMPC_Umin_1 THEN
        rMPC_U_6_1 := rMPC_Umin_1;
    ELSIF rMPC_U_6_1 > rMPC_Umax_1 THEN
        rMPC_U_6_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_6_2 := rMPC_U_6_2 - rMPC_U_5_2;
    rMPC_GradU_6_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_6_2);
    rMPC_U_6_2 := rMPC_U_6_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_6_2);
    IF rMPC_U_6_2 < rMPC_Umin_2 THEN
        rMPC_U_6_2 := rMPC_Umin_2;
    ELSIF rMPC_U_6_2 > rMPC_Umax_2 THEN
        rMPC_U_6_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_6_3 := rMPC_U_6_3 - rMPC_U_5_3;
    rMPC_GradU_6_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_6_3);
    rMPC_U_6_3 := rMPC_U_6_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_6_3);
    IF rMPC_U_6_3 < rMPC_Umin_3 THEN
        rMPC_U_6_3 := rMPC_Umin_3;
    ELSIF rMPC_U_6_3 > rMPC_Umax_3 THEN
        rMPC_U_6_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_6_4 := rMPC_U_6_4 - rMPC_U_5_4;
    rMPC_GradU_6_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_6_4);
    rMPC_U_6_4 := rMPC_U_6_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_6_4);
    IF rMPC_U_6_4 < rMPC_Umin_4 THEN
        rMPC_U_6_4 := rMPC_Umin_4;
    ELSIF rMPC_U_6_4 > rMPC_Umax_4 THEN
        rMPC_U_6_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_5_1 := rMPC_U_5_1 - rMPC_U_4_1;
    rMPC_GradU_5_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_5_1);
    rMPC_U_5_1 := rMPC_U_5_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_5_1);
    IF rMPC_U_5_1 < rMPC_Umin_1 THEN
        rMPC_U_5_1 := rMPC_Umin_1;
    ELSIF rMPC_U_5_1 > rMPC_Umax_1 THEN
        rMPC_U_5_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_5_2 := rMPC_U_5_2 - rMPC_U_4_2;
    rMPC_GradU_5_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_5_2);
    rMPC_U_5_2 := rMPC_U_5_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_5_2);
    IF rMPC_U_5_2 < rMPC_Umin_2 THEN
        rMPC_U_5_2 := rMPC_Umin_2;
    ELSIF rMPC_U_5_2 > rMPC_Umax_2 THEN
        rMPC_U_5_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_5_3 := rMPC_U_5_3 - rMPC_U_4_3;
    rMPC_GradU_5_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_5_3);
    rMPC_U_5_3 := rMPC_U_5_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_5_3);
    IF rMPC_U_5_3 < rMPC_Umin_3 THEN
        rMPC_U_5_3 := rMPC_Umin_3;
    ELSIF rMPC_U_5_3 > rMPC_Umax_3 THEN
        rMPC_U_5_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_5_4 := rMPC_U_5_4 - rMPC_U_4_4;
    rMPC_GradU_5_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_5_4);
    rMPC_U_5_4 := rMPC_U_5_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_5_4);
    IF rMPC_U_5_4 < rMPC_Umin_4 THEN
        rMPC_U_5_4 := rMPC_Umin_4;
    ELSIF rMPC_U_5_4 > rMPC_Umax_4 THEN
        rMPC_U_5_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_4_1 := rMPC_U_4_1 - rMPC_U_3_1;
    rMPC_GradU_4_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_4_1);
    rMPC_U_4_1 := rMPC_U_4_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_4_1);
    IF rMPC_U_4_1 < rMPC_Umin_1 THEN
        rMPC_U_4_1 := rMPC_Umin_1;
    ELSIF rMPC_U_4_1 > rMPC_Umax_1 THEN
        rMPC_U_4_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_4_2 := rMPC_U_4_2 - rMPC_U_3_2;
    rMPC_GradU_4_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_4_2);
    rMPC_U_4_2 := rMPC_U_4_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_4_2);
    IF rMPC_U_4_2 < rMPC_Umin_2 THEN
        rMPC_U_4_2 := rMPC_Umin_2;
    ELSIF rMPC_U_4_2 > rMPC_Umax_2 THEN
        rMPC_U_4_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_4_3 := rMPC_U_4_3 - rMPC_U_3_3;
    rMPC_GradU_4_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_4_3);
    rMPC_U_4_3 := rMPC_U_4_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_4_3);
    IF rMPC_U_4_3 < rMPC_Umin_3 THEN
        rMPC_U_4_3 := rMPC_Umin_3;
    ELSIF rMPC_U_4_3 > rMPC_Umax_3 THEN
        rMPC_U_4_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_4_4 := rMPC_U_4_4 - rMPC_U_3_4;
    rMPC_GradU_4_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_4_4);
    rMPC_U_4_4 := rMPC_U_4_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_4_4);
    IF rMPC_U_4_4 < rMPC_Umin_4 THEN
        rMPC_U_4_4 := rMPC_Umin_4;
    ELSIF rMPC_U_4_4 > rMPC_Umax_4 THEN
        rMPC_U_4_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_3_1 := rMPC_U_3_1 - rMPC_U_2_1;
    rMPC_GradU_3_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_3_1);
    rMPC_U_3_1 := rMPC_U_3_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_3_1);
    IF rMPC_U_3_1 < rMPC_Umin_1 THEN
        rMPC_U_3_1 := rMPC_Umin_1;
    ELSIF rMPC_U_3_1 > rMPC_Umax_1 THEN
        rMPC_U_3_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_3_2 := rMPC_U_3_2 - rMPC_U_2_2;
    rMPC_GradU_3_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_3_2);
    rMPC_U_3_2 := rMPC_U_3_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_3_2);
    IF rMPC_U_3_2 < rMPC_Umin_2 THEN
        rMPC_U_3_2 := rMPC_Umin_2;
    ELSIF rMPC_U_3_2 > rMPC_Umax_2 THEN
        rMPC_U_3_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_3_3 := rMPC_U_3_3 - rMPC_U_2_3;
    rMPC_GradU_3_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_3_3);
    rMPC_U_3_3 := rMPC_U_3_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_3_3);
    IF rMPC_U_3_3 < rMPC_Umin_3 THEN
        rMPC_U_3_3 := rMPC_Umin_3;
    ELSIF rMPC_U_3_3 > rMPC_Umax_3 THEN
        rMPC_U_3_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_3_4 := rMPC_U_3_4 - rMPC_U_2_4;
    rMPC_GradU_3_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_3_4);
    rMPC_U_3_4 := rMPC_U_3_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_3_4);
    IF rMPC_U_3_4 < rMPC_Umin_4 THEN
        rMPC_U_3_4 := rMPC_Umin_4;
    ELSIF rMPC_U_3_4 > rMPC_Umax_4 THEN
        rMPC_U_3_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_2_1 := rMPC_U_2_1 - rMPC_U_1_1;
    rMPC_GradU_2_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_2_1);
    rMPC_U_2_1 := rMPC_U_2_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_2_1);
    IF rMPC_U_2_1 < rMPC_Umin_1 THEN
        rMPC_U_2_1 := rMPC_Umin_1;
    ELSIF rMPC_U_2_1 > rMPC_Umax_1 THEN
        rMPC_U_2_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_2_2 := rMPC_U_2_2 - rMPC_U_1_2;
    rMPC_GradU_2_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_2_2);
    rMPC_U_2_2 := rMPC_U_2_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_2_2);
    IF rMPC_U_2_2 < rMPC_Umin_2 THEN
        rMPC_U_2_2 := rMPC_Umin_2;
    ELSIF rMPC_U_2_2 > rMPC_Umax_2 THEN
        rMPC_U_2_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_2_3 := rMPC_U_2_3 - rMPC_U_1_3;
    rMPC_GradU_2_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_2_3);
    rMPC_U_2_3 := rMPC_U_2_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_2_3);
    IF rMPC_U_2_3 < rMPC_Umin_3 THEN
        rMPC_U_2_3 := rMPC_Umin_3;
    ELSIF rMPC_U_2_3 > rMPC_Umax_3 THEN
        rMPC_U_2_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_2_4 := rMPC_U_2_4 - rMPC_U_1_4;
    rMPC_GradU_2_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_2_4);
    rMPC_U_2_4 := rMPC_U_2_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_2_4);
    IF rMPC_U_2_4 < rMPC_Umin_4 THEN
        rMPC_U_2_4 := rMPC_Umin_4;
    ELSIF rMPC_U_2_4 > rMPC_Umax_4 THEN
        rMPC_U_2_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_1_1 := rMPC_U_1_1 - rMPC_U_0_1;
    rMPC_GradU_1_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_1_1);
    rMPC_U_1_1 := rMPC_U_1_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_1_1);
    IF rMPC_U_1_1 < rMPC_Umin_1 THEN
        rMPC_U_1_1 := rMPC_Umin_1;
    ELSIF rMPC_U_1_1 > rMPC_Umax_1 THEN
        rMPC_U_1_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_1_2 := rMPC_U_1_2 - rMPC_U_0_2;
    rMPC_GradU_1_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_1_2);
    rMPC_U_1_2 := rMPC_U_1_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_1_2);
    IF rMPC_U_1_2 < rMPC_Umin_2 THEN
        rMPC_U_1_2 := rMPC_Umin_2;
    ELSIF rMPC_U_1_2 > rMPC_Umax_2 THEN
        rMPC_U_1_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_1_3 := rMPC_U_1_3 - rMPC_U_0_3;
    rMPC_GradU_1_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_1_3);
    rMPC_U_1_3 := rMPC_U_1_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_1_3);
    IF rMPC_U_1_3 < rMPC_Umin_3 THEN
        rMPC_U_1_3 := rMPC_Umin_3;
    ELSIF rMPC_U_1_3 > rMPC_Umax_3 THEN
        rMPC_U_1_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_1_4 := rMPC_U_1_4 - rMPC_U_0_4;
    rMPC_GradU_1_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_1_4);
    rMPC_U_1_4 := rMPC_U_1_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_1_4);
    IF rMPC_U_1_4 < rMPC_Umin_4 THEN
        rMPC_U_1_4 := rMPC_Umin_4;
    ELSIF rMPC_U_1_4 > rMPC_Umax_4 THEN
        rMPC_U_1_4 := rMPC_Umax_4;
    END_IF;
    rMPC_DU_0_1 := rMPC_U_0_1 - rU_Prev_1;
    rMPC_GradU_0_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_1_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_0_1);
    rMPC_U_0_1 := rMPC_U_0_1 - (0.65 * rMPC_StepAlpha_1 * rMPC_GradU_0_1);
    IF rMPC_U_0_1 < rMPC_Umin_1 THEN
        rMPC_U_0_1 := rMPC_Umin_1;
    ELSIF rMPC_U_0_1 > rMPC_Umax_1 THEN
        rMPC_U_0_1 := rMPC_Umax_1;
    END_IF;
    rMPC_DU_0_2 := rMPC_U_0_2 - rU_Prev_2;
    rMPC_GradU_0_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_1_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_0_2);
    rMPC_U_0_2 := rMPC_U_0_2 - (0.65 * rMPC_StepAlpha_2 * rMPC_GradU_0_2);
    IF rMPC_U_0_2 < rMPC_Umin_2 THEN
        rMPC_U_0_2 := rMPC_Umin_2;
    ELSIF rMPC_U_0_2 > rMPC_Umax_2 THEN
        rMPC_U_0_2 := rMPC_Umax_2;
    END_IF;
    rMPC_DU_0_3 := rMPC_U_0_3 - rU_Prev_3;
    rMPC_GradU_0_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_1_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_0_3);
    rMPC_U_0_3 := rMPC_U_0_3 - (0.65 * rMPC_StepAlpha_3 * rMPC_GradU_0_3);
    IF rMPC_U_0_3 < rMPC_Umin_3 THEN
        rMPC_U_0_3 := rMPC_Umin_3;
    ELSIF rMPC_U_0_3 > rMPC_Umax_3 THEN
        rMPC_U_0_3 := rMPC_Umax_3;
    END_IF;
    rMPC_DU_0_4 := rMPC_U_0_4 - rU_Prev_4;
    rMPC_GradU_0_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_1_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_0_4);
    rMPC_U_0_4 := rMPC_U_0_4 - (0.65 * rMPC_StepAlpha_4 * rMPC_GradU_0_4);
    IF rMPC_U_0_4 < rMPC_Umin_4 THEN
        rMPC_U_0_4 := rMPC_Umin_4;
    ELSIF rMPC_U_0_4 > rMPC_Umax_4 THEN
        rMPC_U_0_4 := rMPC_Umax_4;
    END_IF;
END_IF;

(* Step 3.6: Actuator Slew-Rate Limiting & Gap-Adaptive Feedforward Compensation *)
IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN
    (* Apply Ramping Factor & Air-Gap Feedforward Boost on Core Power *)
    rTempAccumA := (rMPC_U_0_1 * rFSM_RampFactor) + MIN(0.45, MAX(0.0, (rX_State_6 - 15.0) * 0.0045));
    IF (rTempAccumA - rMPC_ActiveCmdCore_kW) > rMPC_SlewMax_1 THEN
        rMPC_ActiveCmdCore_kW := rMPC_ActiveCmdCore_kW + rMPC_SlewMax_1;
    ELSIF (rTempAccumA - rMPC_ActiveCmdCore_kW) < -rMPC_SlewMax_1 THEN
        rMPC_ActiveCmdCore_kW := rMPC_ActiveCmdCore_kW - rMPC_SlewMax_1;
    ELSE
        rMPC_ActiveCmdCore_kW := rTempAccumA;
    END_IF;
    rMPC_ActiveCmdCore_kW := MAX(0.0, MIN(rMPC_Umax_1, rMPC_ActiveCmdCore_kW));

    (* Slew-Limit Ring Beam Pre-Heat Power *)
    rTempAccumB := rMPC_U_0_2 * rFSM_RampFactor;
    IF (rTempAccumB - rMPC_ActiveCmdRing_kW) > rMPC_SlewMax_2 THEN
        rMPC_ActiveCmdRing_kW := rMPC_ActiveCmdRing_kW + rMPC_SlewMax_2;
    ELSIF (rTempAccumB - rMPC_ActiveCmdRing_kW) < -rMPC_SlewMax_2 THEN
        rMPC_ActiveCmdRing_kW := rMPC_ActiveCmdRing_kW - rMPC_SlewMax_2;
    ELSE
        rMPC_ActiveCmdRing_kW := rTempAccumB;
    END_IF;
    rMPC_ActiveCmdRing_kW := MAX(0.0, MIN(rMPC_Umax_2, rMPC_ActiveCmdRing_kW));

    (* Slew-Limit Galvanometer Travel Velocity *)
    IF (rMPC_U_0_3 - rMPC_ActiveCmdVel_mm_s) > rMPC_SlewMax_3 THEN
        rMPC_ActiveCmdVel_mm_s := rMPC_ActiveCmdVel_mm_s + rMPC_SlewMax_3;
    ELSIF (rMPC_U_0_3 - rMPC_ActiveCmdVel_mm_s) < -rMPC_SlewMax_3 THEN
        rMPC_ActiveCmdVel_mm_s := rMPC_ActiveCmdVel_mm_s - rMPC_SlewMax_3;
    ELSE
        rMPC_ActiveCmdVel_mm_s := rMPC_U_0_3;
    END_IF;
    rMPC_ActiveCmdVel_mm_s := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rMPC_ActiveCmdVel_mm_s));

    (* Slew-Limit Pneumatic Clamping Pressure *)
    IF (rMPC_U_0_4 - rMPC_ActiveCmdPress_bar) > rMPC_SlewMax_4 THEN
        rMPC_ActiveCmdPress_bar := rMPC_ActiveCmdPress_bar + rMPC_SlewMax_4;
    ELSIF (rMPC_U_0_4 - rMPC_ActiveCmdPress_bar) < -rMPC_SlewMax_4 THEN
        rMPC_ActiveCmdPress_bar := rMPC_ActiveCmdPress_bar - rMPC_SlewMax_4;
    ELSE
        rMPC_ActiveCmdPress_bar := rMPC_U_0_4;
    END_IF;
    rMPC_ActiveCmdPress_bar := MAX(rMPC_Umin_4, MIN(rMPC_Umax_4, rMPC_ActiveCmdPress_bar));
ELSE
    (* Bumpless Zero-Power Tracking Outside Active Laser Welding Stages *)
    rMPC_ActiveCmdCore_kW := MAX(0.0, rMPC_ActiveCmdCore_kW - (2.0 * rMPC_SlewMax_1));
    rMPC_ActiveCmdRing_kW := MAX(0.0, rMPC_ActiveCmdRing_kW - (2.0 * rMPC_SlewMax_2));
    rMPC_ActiveCmdVel_mm_s := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s));
    IF bCmdClamp_EngageSolenoid THEN
        rMPC_ActiveCmdPress_bar := 5.50;
    ELSE
        rMPC_ActiveCmdPress_bar := 0.0;
    END_IF;
END_IF;

rU_Prev_1 := rMPC_ActiveCmdCore_kW;
rU_Prev_2 := rMPC_ActiveCmdRing_kW;
rU_Prev_3 := rMPC_ActiveCmdVel_mm_s;
rU_Prev_4 := rMPC_ActiveCmdPress_bar;

(* ============================================================================ *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(*          WITH 16-RECIPE MATERIAL MATRIX & 48-TAB GALVO WOBBLE INTERPOLATOR *)
(* ============================================================================ *)

(* Step 4.1: PackML State Dwell Timer & Edge-Tracking *)
IF iFSM_State <> iFSM_PrevState THEN
    rFSM_StateDwell_ms := 0.0;
    iFSM_PrevState := iFSM_State;
ELSE
    rFSM_StateDwell_ms := rFSM_StateDwell_ms + rSampleTime_ms;
END_IF;

(* Step 4.2: 16-Recipe EV Battery Busbar Material & Thickness Weld Schedule Lookup *)
CASE iRecipeWeldScheduleID OF
    1: (* Recipe 1: Al 1050 1.2mm to Al Prismatic Can Terminal *)
        rFSM_TabLength_mm := 28.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 3.80; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.15; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1570.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1130.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.10; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.20; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1730.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1590.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1110.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 970.00; (* [um] *)
    2: (* Recipe 2: Al 1050 1.8mm to Al Prismatic Can Terminal *)
        rFSM_TabLength_mm := 32.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.60; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.40; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 2070.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1630.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.40; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.50; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 2230.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 2090.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1610.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1470.00; (* [um] *)
    3: (* Recipe 3: Cu-ETP 0.8mm to Cu Pouch Tab (High Reflectivity) *)
        rFSM_TabLength_mm := 24.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.90; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.55; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1140.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 700.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 1.95; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.05; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1300.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1160.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 680.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 540.00; (* [um] *)
    4: (* Recipe 4: Cu-ETP 1.2mm to Cu Prismatic Terminal *)
        rFSM_TabLength_mm := 26.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 5.40; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.75; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1600.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1160.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.30; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.40; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1760.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1620.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1140.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1000.00; (* [um] *)
    5: (* Recipe 5: Cu-Al Clad 1.5mm Dissimilar Busbar Joint *)
        rFSM_TabLength_mm := 28.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.40; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.60; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1640.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1200.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.50; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.60; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1800.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1660.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1180.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1040.00; (* [um] *)
    6: (* Recipe 6: Ni-Plated Cu 0.6mm to 21700 Cylindrical Cell Cap *)
        rFSM_TabLength_mm := 16.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 3.20; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 0.90; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 700.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 260.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 1.60; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 0.70; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 860.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 720.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 240.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 100.00; (* [um] *)
    7: (* Recipe 7: Ni-Plated Steel 0.4mm to 4680 Structural Tab *)
        rFSM_TabLength_mm := 18.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 2.80; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 0.75; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 610.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 170.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 1.70; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 0.80; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 770.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 630.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 150.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 10.00; (* [um] *)
    8: (* Recipe 8: Al 3003 2.0mm HV Collector Busbar Seam *)
        rFSM_TabLength_mm := 36.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 5.10; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.65; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 2270.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1830.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.65; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.75; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 2430.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 2290.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1810.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1670.00; (* [um] *)
    9: (* Recipe 9: CuSn6 0.9mm Cell Sensing FPC Flex Busbar *)
        rFSM_TabLength_mm := 20.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 3.95; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.10; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1040.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 600.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 1.80; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 0.90; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1200.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1060.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 580.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 440.00; (* [um] *)
    10: (* Recipe 10: Al 6061-T6 1.5mm Pack End-Plate Grounding *)
        rFSM_TabLength_mm := 30.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.70; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.50; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1800.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1360.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.55; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.65; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1960.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1820.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1340.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1200.00; (* [um] *)
    11: (* Recipe 11: Cu-OFHC 1.5mm High-Current HV Interconnect *)
        rFSM_TabLength_mm := 34.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 5.75; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.85; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1840.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1400.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.60; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.70; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 2000.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1860.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1380.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1240.00; (* [um] *)
    12: (* Recipe 12: Al-Mg5 1.4mm Blade Cell Module Busbar *)
        rFSM_TabLength_mm := 28.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.15; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.25; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1680.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1240.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.25; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.35; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1840.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1700.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1220.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1080.00; (* [um] *)
    13: (* Recipe 13: Ni-Cr-Cu 0.7mm Fuse-Link Terminal Bridge *)
        rFSM_TabLength_mm := 18.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 3.45; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 0.95; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 860.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 420.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 1.65; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 0.75; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1020.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 880.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 400.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 260.00; (* [um] *)
    14: (* Recipe 14: Al 1050 2.5mm Heavy Commercial Pack Busbar *)
        rFSM_TabLength_mm := 40.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 5.85; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.90; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 2700.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 2260.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.85; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.95; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 2860.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 2720.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 2240.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 2100.00; (* [um] *)
    15: (* Recipe 15: Cu-Ag 1.0mm Ultra-Low-Resistance Shunt Joint *)
        rFSM_TabLength_mm := 26.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 5.15; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.65; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1340.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 900.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.15; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.25; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1500.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1360.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 880.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 740.00; (* [um] *)
    16: (* Recipe 16: Calibration Coupon Al/Cu Reference Verification *)
        rFSM_TabLength_mm := 25.00; (* Busbar seam length [mm] *)
        rMPC_Umax_1 := 4.20; (* Max recipe core power [kW] *)
        rMPC_Umax_2 := 1.30; (* Max recipe ring power [kW] *)
        rSPC_DepthUSL_um := 1620.00; (* Recipe OCT USL [um] *)
        rSPC_DepthLSL_um := 1180.00; (* Recipe OCT LSL [um] *)
        rSPC_ForceUSL_kN := 2.20; (* Recipe Clamp USL [kN] *)
        rSPC_ForceLSL_kN := 1.30; (* Recipe Clamp LSL [kN] *)
        rALM01_KeyholeDepth_HH_Lim := 1780.00; (* [um] *)
        rALM01_KeyholeDepth_H_Lim  := 1640.00; (* [um] *)
        rALM01_KeyholeDepth_L_Lim  := 1160.00; (* [um] *)
        rALM01_KeyholeDepth_LL_Lim := 1020.00; (* [um] *)
    ELSE (* Fallback Safe Baseline Schedule *)
        rFSM_TabLength_mm := 28.00;
        rMPC_Umax_1 := 4.20;
        rMPC_Umax_2 := 1.30;
        rSPC_DepthUSL_um := 1700.0;
        rSPC_DepthLSL_um := 1200.0;
END_CASE;

(* Step 4.3: 48-Cell Busbar Tab Coordinate Array Lookup (4x12 CTP Matrix) *)
CASE iCurrentCellTabIdx OF
    1: (* Tab 01: Row 1, Col 1 *)
        rFSM_TabOriginX_mm := -165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    2: (* Tab 02: Row 1, Col 2 *)
        rFSM_TabOriginX_mm := -135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    3: (* Tab 03: Row 1, Col 3 *)
        rFSM_TabOriginX_mm := -105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    4: (* Tab 04: Row 1, Col 4 *)
        rFSM_TabOriginX_mm := -75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    5: (* Tab 05: Row 1, Col 5 *)
        rFSM_TabOriginX_mm := -45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    6: (* Tab 06: Row 1, Col 6 *)
        rFSM_TabOriginX_mm := -15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    7: (* Tab 07: Row 1, Col 7 *)
        rFSM_TabOriginX_mm := 15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    8: (* Tab 08: Row 1, Col 8 *)
        rFSM_TabOriginX_mm := 45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    9: (* Tab 09: Row 1, Col 9 *)
        rFSM_TabOriginX_mm := 75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    10: (* Tab 10: Row 1, Col 10 *)
        rFSM_TabOriginX_mm := 105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    11: (* Tab 11: Row 1, Col 11 *)
        rFSM_TabOriginX_mm := 135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    12: (* Tab 12: Row 1, Col 12 *)
        rFSM_TabOriginX_mm := 165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -90.00; (* Galvo Y origin [mm] *)
    13: (* Tab 13: Row 2, Col 1 *)
        rFSM_TabOriginX_mm := -165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    14: (* Tab 14: Row 2, Col 2 *)
        rFSM_TabOriginX_mm := -135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    15: (* Tab 15: Row 2, Col 3 *)
        rFSM_TabOriginX_mm := -105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    16: (* Tab 16: Row 2, Col 4 *)
        rFSM_TabOriginX_mm := -75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    17: (* Tab 17: Row 2, Col 5 *)
        rFSM_TabOriginX_mm := -45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    18: (* Tab 18: Row 2, Col 6 *)
        rFSM_TabOriginX_mm := -15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    19: (* Tab 19: Row 2, Col 7 *)
        rFSM_TabOriginX_mm := 15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    20: (* Tab 20: Row 2, Col 8 *)
        rFSM_TabOriginX_mm := 45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    21: (* Tab 21: Row 2, Col 9 *)
        rFSM_TabOriginX_mm := 75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    22: (* Tab 22: Row 2, Col 10 *)
        rFSM_TabOriginX_mm := 105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    23: (* Tab 23: Row 2, Col 11 *)
        rFSM_TabOriginX_mm := 135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    24: (* Tab 24: Row 2, Col 12 *)
        rFSM_TabOriginX_mm := 165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := -30.00; (* Galvo Y origin [mm] *)
    25: (* Tab 25: Row 3, Col 1 *)
        rFSM_TabOriginX_mm := -165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    26: (* Tab 26: Row 3, Col 2 *)
        rFSM_TabOriginX_mm := -135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    27: (* Tab 27: Row 3, Col 3 *)
        rFSM_TabOriginX_mm := -105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    28: (* Tab 28: Row 3, Col 4 *)
        rFSM_TabOriginX_mm := -75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    29: (* Tab 29: Row 3, Col 5 *)
        rFSM_TabOriginX_mm := -45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    30: (* Tab 30: Row 3, Col 6 *)
        rFSM_TabOriginX_mm := -15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    31: (* Tab 31: Row 3, Col 7 *)
        rFSM_TabOriginX_mm := 15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    32: (* Tab 32: Row 3, Col 8 *)
        rFSM_TabOriginX_mm := 45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    33: (* Tab 33: Row 3, Col 9 *)
        rFSM_TabOriginX_mm := 75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    34: (* Tab 34: Row 3, Col 10 *)
        rFSM_TabOriginX_mm := 105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    35: (* Tab 35: Row 3, Col 11 *)
        rFSM_TabOriginX_mm := 135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    36: (* Tab 36: Row 3, Col 12 *)
        rFSM_TabOriginX_mm := 165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 30.00; (* Galvo Y origin [mm] *)
    37: (* Tab 37: Row 4, Col 1 *)
        rFSM_TabOriginX_mm := -165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    38: (* Tab 38: Row 4, Col 2 *)
        rFSM_TabOriginX_mm := -135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    39: (* Tab 39: Row 4, Col 3 *)
        rFSM_TabOriginX_mm := -105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    40: (* Tab 40: Row 4, Col 4 *)
        rFSM_TabOriginX_mm := -75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    41: (* Tab 41: Row 4, Col 5 *)
        rFSM_TabOriginX_mm := -45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    42: (* Tab 42: Row 4, Col 6 *)
        rFSM_TabOriginX_mm := -15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    43: (* Tab 43: Row 4, Col 7 *)
        rFSM_TabOriginX_mm := 15.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    44: (* Tab 44: Row 4, Col 8 *)
        rFSM_TabOriginX_mm := 45.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    45: (* Tab 45: Row 4, Col 9 *)
        rFSM_TabOriginX_mm := 75.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    46: (* Tab 46: Row 4, Col 10 *)
        rFSM_TabOriginX_mm := 105.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    47: (* Tab 47: Row 4, Col 11 *)
        rFSM_TabOriginX_mm := 135.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    48: (* Tab 48: Row 4, Col 12 *)
        rFSM_TabOriginX_mm := 165.00; (* Galvo X origin [mm] *)
        rFSM_TabOriginY_mm := 90.00; (* Galvo Y origin [mm] *)
    ELSE
        rFSM_TabOriginX_mm := 0.0;
        rFSM_TabOriginY_mm := 0.0;
END_CASE;

(* Step 4.4: Global Abort & Safety Trip Override into PackML State 8 (Aborting) *)
IF (bCmdAbort OR bSafe_TripLatch OR bAlarmActiveCritical) AND (iFSM_State <> 8) AND (iFSM_State <> 9) AND (iFSM_State <> 1) THEN
    iFSM_State := 8; (* Transition immediately to PackML Aborting *)
    iFSM_ExecSubState := 0;
    rFSM_SubStateDwell_ms := 0.0;
    rFSM_RampFactor := 0.0;
END_IF;

(* Step 4.5: 17-State OMAC PackML Deterministic State Transition Machine *)
CASE iFSM_State OF
    0: (* State 0: UNDEFINED -> Initialize into STOPPED *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        iFSM_ExecSubState := 0;
        IF rFSM_StateDwell_ms >= 100.0 THEN
            iFSM_State := 2; (* Move to Stopped *)
        END_IF;

    1: (* State 1: CLEARING -> Clear Safety & Fault Latches *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        IF (NOT bSafe_TripLatch) AND (NOT bAlarmActiveCritical) AND (rFSM_StateDwell_ms >= 250.0) THEN
            iFSM_State := 2; (* Cleared -> Stopped *)
        END_IF;

    2: (* State 2: STOPPED -> Safe Quiescent State *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        rFSM_RampFactor := 0.0;
        iFSM_ExecSubState := 0;
        rFSM_SeamProgress_pct := 0.0;
        IF bCmdReset AND bSafetyInterlockHealthy AND (NOT bAlarmActiveCritical) THEN
            iFSM_State := 15; (* Stopped -> Resetting *)
        END_IF;

    3: (* State 3: STARTING -> Pre-Weld Chiller, Gas Purge & Galvo Home Verification *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        rCmdShieldGas_Flow_Lmin := 24.0; (* Pre-purge coaxial N2/Ar shield gas [L/min] *)
        rCmdGalvo_PosX_mm := 0.0;
        rCmdGalvo_PosY_mm := 0.0;
        IF bCmdStop THEN
            iFSM_State := 7; (* Starting -> Stopping *)
        ELSIF (bLaserReady OR bCmdDryRunMode) AND bGalvo_ServoReady AND bOCT_ScannerSynced AND bPackFixturePresent AND (rShieldGas_FlowFb_Lmin >= 18.0) AND (rFSM_StateDwell_ms >= 350.0) THEN
            iCurrentCellTabIdx := 1;
            iFSM_PassedTabsCount := 0;
            iFSM_FailedTabsCount := 0;
            rFSM_PackCycleTimer_ms := 0.0;
            rFSM_PackMeanDepthAccum_um := 0.0;
            rFSM_PackMeanForceAccum_kN := 0.0;
            iFSM_ExecSubState := 1;
            rFSM_SubStateDwell_ms := 0.0;
            iFSM_State := 6; (* Starting -> Execute *)
        END_IF;

    4: (* State 4: IDLE -> Armed & Ready for CTP Pack Production Start *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        rCmdShieldGas_Flow_Lmin := 4.0; (* Low standby purge [L/min] *)
        IF bCmdStop THEN
            iFSM_State := 7; (* Idle -> Stopping *)
        ELSIF bCmdStart AND bSafetyInterlockHealthy AND bPackFixturePresent AND bPackBarcodeValid THEN
            iFSM_State := 3; (* Idle -> Starting *)
        END_IF;

    5: (* State 5: SUSPENDED -> Waiting on Upstream/Downstream MES or Pack Transfer *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        rCmdShieldGas_Flow_Lmin := 6.0;
        IF bCmdStop THEN
            iFSM_State := 7; (* Suspended -> Stopping *)
        ELSIF bCmdUnsuspend AND bSafetyInterlockHealthy THEN
            iFSM_State := 14; (* Suspended -> Unsuspending *)
        END_IF;

    6: (* State 6: EXECUTE -> Active Multi-Tab CTP Laser Busbar Welding Sequence *)
        rFSM_PackCycleTimer_ms := rFSM_PackCycleTimer_ms + rSampleTime_ms;
        rFSM_SubStateDwell_ms := rFSM_SubStateDwell_ms + rSampleTime_ms;
        IF bCmdStop THEN
            iFSM_State := 7; (* Execute -> Stopping *)
        ELSIF bCmdHold THEN
            iFSM_State := 10; (* Execute -> Holding *)
        ELSIF bCmdSuspend THEN
            iFSM_State := 13; (* Execute -> Suspending *)
        ELSE
            CASE iFSM_ExecSubState OF
                1: (* SubState 1: Galvo Jump to Cell Tab Origin & Pneumatic Clamp Engage *)
                    bCmdLaserEmissionEnable := FALSE;
                    bCmdSafetyShutterOpen := FALSE;
                    bCmdClamp_EngageSolenoid := TRUE;
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm;
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm;
                    rCmdShieldGas_Flow_Lmin := 26.0;
                    rFSM_RampFactor := 0.0;
                    rFSM_SeamProgress_pct := 0.0;
                    rTotalSeamEnergy_J := 0.0;
                    rFSM_TabDepthAccum_um := 0.0;
                    iFSM_TabDepthSamples := 0;
                    IF (rTMR1_ValOut >= (0.85 * rTargetClampForce_kN)) AND (rFSM_SubStateDwell_ms >= 80.0) THEN
                        iFSM_ExecSubState := 2;
                        rFSM_SubStateDwell_ms := 0.0;
                    END_IF;

                2: (* SubState 2: OCT Pre-Weld Surface Height & Terminal Air-Gap Metrology Scan *)
                    bCmdLaserEmissionEnable := FALSE;
                    bCmdSafetyShutterOpen := FALSE;
                    bCmdClamp_EngageSolenoid := TRUE;
                    rTempAccumA := MIN(1.0, rFSM_SubStateDwell_ms / 40.0);
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm + (rTempAccumA * rFSM_TabLength_mm);
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm;
                    IF (rFSM_SubStateDwell_ms >= 45.0) THEN
                        IF (rOCT_TerminalGap_um <= rALM12_TerminalGap_HH_Lim) AND (rOCT_SignalNoiseRatio_dB >= 18.0) THEN
                            iFSM_ExecSubState := 3;
                            rFSM_SubStateDwell_ms := 0.0;
                        ELSE
                            (* Excessive Gap Detected -> Re-Seat Clamp Pressure Pulse *)
                            iFSM_ExecSubState := 1;
                            rFSM_SubStateDwell_ms := 0.0;
                        END_IF;
                    END_IF;

                3: (* SubState 3: Safety Shutter Open & Galvo Return to Seam Start Point *)
                    bCmdClamp_EngageSolenoid := TRUE;
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm;
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm;
                    IF (NOT bCmdDryRunMode) AND bSafetyInterlockHealthy THEN
                        bCmdSafetyShutterOpen := TRUE;
                    ELSE
                        bCmdSafetyShutterOpen := FALSE;
                    END_IF;
                    IF (bCmdDryRunMode OR ((NOT bSafe_ShutterClosedFbChA) AND (NOT bSafe_ShutterClosedFbChB))) AND (rFSM_SubStateDwell_ms >= 35.0) THEN
                        iFSM_ExecSubState := 4;
                        rFSM_SubStateDwell_ms := 0.0;
                        rFSM_WobblePhase_rad := 0.0;
                    END_IF;

                4: (* SubState 4: Laser Keyhole Ignition & Smooth Power Ramp-In (15 ms) *)
                    bCmdClamp_EngageSolenoid := TRUE;
                    IF (NOT bCmdDryRunMode) AND bSafetyInterlockHealthy THEN
                        bCmdLaserEmissionEnable := TRUE;
                    ELSE
                        bCmdLaserEmissionEnable := FALSE;
                    END_IF;
                    rFSM_RampFactor := MIN(1.0, rFSM_SubStateDwell_ms / 15.0);
                    rFSM_WobblePhase_rad := rFSM_WobblePhase_rad + (6.2831853 * rWobbleFreqSetpoint_Hz * rDt_s);
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm + ((rWobbleAmpSetpoint_um * 0.001) * COS(rFSM_WobblePhase_rad));
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm + ((rWobbleAmpSetpoint_um * 0.001) * SIN(2.0 * rFSM_WobblePhase_rad) * 0.5);
                    IF rFSM_SubStateDwell_ms >= 15.0 THEN
                        iFSM_ExecSubState := 5;
                        rFSM_SubStateDwell_ms := 0.0;
                    END_IF;

                5: (* SubState 5: Closed-Loop MPC Seam Welding w/ Figure-8 Wobble Interpolation *)
                    bCmdClamp_EngageSolenoid := TRUE;
                    IF (NOT bCmdDryRunMode) AND bSafetyInterlockHealthy THEN
                        bCmdLaserEmissionEnable := TRUE;
                    ELSE
                        bCmdLaserEmissionEnable := FALSE;
                    END_IF;
                    rFSM_RampFactor := 1.0;
                    rFSM_SeamProgress_pct := MIN(100.0, rFSM_SeamProgress_pct + ((rMPC_ActiveCmdVel_mm_s * rDt_s) / MAX(1.0, rFSM_TabLength_mm)) * 100.0);
                    rFSM_WobblePhase_rad := rFSM_WobblePhase_rad + (6.2831853 * rWobbleFreqSetpoint_Hz * rDt_s);
                    IF rFSM_WobblePhase_rad > 628.31853 THEN
                        rFSM_WobblePhase_rad := rFSM_WobblePhase_rad - 628.31853;
                    END_IF;
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm + ((rFSM_SeamProgress_pct * 0.01) * rFSM_TabLength_mm) + ((rWobbleAmpSetpoint_um * 0.001) * COS(rFSM_WobblePhase_rad));
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm + ((rWobbleAmpSetpoint_um * 0.001) * SIN(2.0 * rFSM_WobblePhase_rad) * 0.5);
                    rTotalSeamEnergy_J := rTotalSeamEnergy_J + ((rLaserCorePowerFb_kW + rLaserRingPowerFb_kW) * 1000.0 * rDt_s);
                    rFSM_TabDepthAccum_um := rFSM_TabDepthAccum_um + rX_State_1;
                    iFSM_TabDepthSamples := iFSM_TabDepthSamples + 1;
                    IF rFSM_SeamProgress_pct >= 92.0 THEN
                        iFSM_ExecSubState := 6;
                        rFSM_SubStateDwell_ms := 0.0;
                    END_IF;

                6: (* SubState 6: Keyhole Collapse Suppression & Crater-Fill Ramp-Out (18 ms) *)
                    bCmdClamp_EngageSolenoid := TRUE;
                    IF (NOT bCmdDryRunMode) AND bSafetyInterlockHealthy THEN
                        bCmdLaserEmissionEnable := TRUE;
                    ELSE
                        bCmdLaserEmissionEnable := FALSE;
                    END_IF;
                    rFSM_RampFactor := MAX(0.0, 1.0 - (rFSM_SubStateDwell_ms / 18.0));
                    rFSM_SeamProgress_pct := MIN(100.0, rFSM_SeamProgress_pct + ((rMPC_ActiveCmdVel_mm_s * 0.5 * rDt_s) / MAX(1.0, rFSM_TabLength_mm)) * 100.0);
                    rFSM_WobblePhase_rad := rFSM_WobblePhase_rad + (6.2831853 * rWobbleFreqSetpoint_Hz * rDt_s);
                    rCmdGalvo_PosX_mm := rFSM_TabOriginX_mm + ((rFSM_SeamProgress_pct * 0.01) * rFSM_TabLength_mm) + ((rWobbleAmpSetpoint_um * 0.0005) * COS(rFSM_WobblePhase_rad));
                    rCmdGalvo_PosY_mm := rFSM_TabOriginY_mm + ((rWobbleAmpSetpoint_um * 0.0005) * SIN(2.0 * rFSM_WobblePhase_rad) * 0.5);
                    rTotalSeamEnergy_J := rTotalSeamEnergy_J + ((rLaserCorePowerFb_kW + rLaserRingPowerFb_kW) * 1000.0 * rDt_s);
                    IF rFSM_SubStateDwell_ms >= 18.0 THEN
                        bCmdLaserEmissionEnable := FALSE;
                        iFSM_ExecSubState := 7;
                        rFSM_SubStateDwell_ms := 0.0;
                    END_IF;

                7: (* SubState 7: Post-Weld OCT Bead Profile & Keyhole Penetration Verification *)
                    bCmdLaserEmissionEnable := FALSE;
                    bCmdSafetyShutterOpen := FALSE;
                    bCmdClamp_EngageSolenoid := TRUE;
                    IF iFSM_TabDepthSamples > 0 THEN
                        rFSM_TabMeanDepth_um := rFSM_TabDepthAccum_um / INT_TO_REAL(iFSM_TabDepthSamples);
                    ELSE
                        rFSM_TabMeanDepth_um := rTargetKeyholeDepth_um;
                    END_IF;
                    IF rFSM_SubStateDwell_ms >= 25.0 THEN
                        IF bCmdDryRunMode OR ((rFSM_TabMeanDepth_um >= rSPC_DepthLSL_um) AND (rFSM_TabMeanDepth_um <= rSPC_DepthUSL_um)) THEN
                            bFSM_TabPassFlag := TRUE;
                            iFSM_PassedTabsCount := iFSM_PassedTabsCount + 1;
                        ELSE
                            bFSM_TabPassFlag := FALSE;
                            iFSM_FailedTabsCount := iFSM_FailedTabsCount + 1;
                        END_IF;
                        rFSM_PackMeanDepthAccum_um := rFSM_PackMeanDepthAccum_um + rFSM_TabMeanDepth_um;
                        rFSM_PackMeanForceAccum_kN := rFSM_PackMeanForceAccum_kN + rTMR1_ValOut;
                        iFSM_ExecSubState := 8;
                        rFSM_SubStateDwell_ms := 0.0;
                    END_IF;

                8: (* SubState 8: Pneumatic Terminal Unclamp & Next CTP Cell Tab Indexing *)
                    bCmdLaserEmissionEnable := FALSE;
                    bCmdSafetyShutterOpen := FALSE;
                    bCmdClamp_EngageSolenoid := FALSE;
                    IF (rTMR1_ValOut <= 0.15) AND (rFSM_SubStateDwell_ms >= 40.0) THEN
                        IF iCurrentCellTabIdx < MIN(48, MAX(1, iTargetCellTabCount)) THEN
                            iCurrentCellTabIdx := iCurrentCellTabIdx + 1;
                            iFSM_ExecSubState := 1;
                            rFSM_SubStateDwell_ms := 0.0;
                        ELSE
                            bFSM_PackCompleteLatch := TRUE;
                            rCycleTime_ms := rFSM_PackCycleTimer_ms;
                            iFSM_State := 16; (* Execute -> Completing *)
                            iFSM_ExecSubState := 0;
                            rFSM_SubStateDwell_ms := 0.0;
                        END_IF;
                    END_IF;
                ELSE
                    iFSM_ExecSubState := 1;
                    rFSM_SubStateDwell_ms := 0.0;
            END_CASE;
        END_IF;

    7: (* State 7: STOPPING -> Controlled Deceleration & Safe Beam Shutdown *)
        bCmdLaserEmissionEnable := FALSE;
        rFSM_RampFactor := 0.0;
        IF rFSM_StateDwell_ms >= 50.0 THEN
            bCmdSafetyShutterOpen := FALSE;
            bCmdClamp_EngageSolenoid := FALSE;
        END_IF;
        IF (NOT bLaserEmissionActive) AND bSafe_ShutterClosedFbChA AND bSafe_ShutterClosedFbChB AND (rFSM_StateDwell_ms >= 150.0) THEN
            iFSM_State := 2; (* Stopping -> Stopped *)
        END_IF;

    8: (* State 8: ABORTING -> Immediate Cat 0/1 Laser & Pneumatic De-Energization *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        rCmdShieldGas_Flow_Lmin := 0.0;
        rFSM_RampFactor := 0.0;
        IF (NOT bLaserEmissionActive) AND (rFSM_StateDwell_ms >= 80.0) THEN
            iFSM_State := 9; (* Aborting -> Aborted *)
        END_IF;

    9: (* State 9: ABORTED -> Latched Safe Faulted State Requiring Clear *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        IF bCmdClear AND bSafetyInterlockHealthy AND (NOT bSafe_TripLatch) THEN
            iFSM_State := 1; (* Aborted -> Clearing *)
        END_IF;

    10: (* State 10: HOLDING -> Controlled Pause with Shutter Closed & Clamp Held *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        rFSM_RampFactor := 0.0;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF (NOT bLaserEmissionActive) AND (rFSM_StateDwell_ms >= 100.0) THEN
            iFSM_State := 11; (* Holding -> Held *)
        END_IF;

    11: (* State 11: HELD -> Operator Inspection / Pause State *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF bCmdUnhold AND bSafetyInterlockHealthy AND (NOT bAlarmActiveCritical) THEN
            iFSM_State := 12; (* Held -> Unholding *)
        END_IF;

    12: (* State 12: UNHOLDING -> Re-Verify Shield Gas & OCT Sync Before Resume *)
        rCmdShieldGas_Flow_Lmin := 26.0;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF (rShieldGas_FlowFb_Lmin >= 18.0) AND bOCT_ScannerSynced AND (rFSM_StateDwell_ms >= 150.0) THEN
            iFSM_ExecSubState := 3;
            rFSM_SubStateDwell_ms := 0.0;
            iFSM_State := 6; (* Unholding -> Execute *)
        END_IF;

    13: (* State 13: SUSPENDING -> Transition to Upstream/Downstream Wait *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF rFSM_StateDwell_ms >= 100.0 THEN
            iFSM_State := 5; (* Suspending -> Suspended *)
        END_IF;

    14: (* State 14: UNSUSPENDING -> Re-Synchronize Cell Subsystems *)
        rCmdShieldGas_Flow_Lmin := 26.0;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF (rShieldGas_FlowFb_Lmin >= 18.0) AND (rFSM_StateDwell_ms >= 150.0) THEN
            iFSM_State := 6; (* Unsuspending -> Execute *)
        END_IF;

    15: (* State 15: RESETTING -> Zero Diagnostics, Home Galvos & Arm Idle *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        bFSM_PackCompleteLatch := FALSE;
        rCmdGalvo_PosX_mm := 0.0;
        rCmdGalvo_PosY_mm := 0.0;
        IF bCmdStop THEN
            iFSM_State := 7;
        ELSIF bSafetyInterlockHealthy AND bGalvo_ServoReady AND (rFSM_StateDwell_ms >= 200.0) THEN
            iFSM_State := 4; (* Resetting -> Idle *)
        END_IF;

    16: (* State 16: COMPLETING -> Finalize Pack Quality Telemetry & Unclamp *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        rCmdShieldGas_Flow_Lmin := 8.0;
        IF rFSM_StateDwell_ms >= 120.0 THEN
            iFSM_State := 17; (* Completing -> Complete *)
        END_IF;

    17: (* State 17: COMPLETE -> Pack Welding Finished, Await Reset/Unload *)
        bCmdLaserEmissionEnable := FALSE;
        bCmdSafetyShutterOpen := FALSE;
        bCmdClamp_EngageSolenoid := FALSE;
        rCmdShieldGas_Flow_Lmin := 4.0;
        IF bCmdReset THEN
            iFSM_State := 15; (* Complete -> Resetting *)
        ELSIF bCmdStop THEN
            iFSM_State := 7; (* Complete -> Stopping *)
        END_IF;

    ELSE
        iFSM_State := 2;
END_CASE;
iPackML_State := iFSM_State;
iPackML_SubState := iFSM_ExecSubState;

(* Step 4.6: Map Optimal MPC Actuation & Thermal Lensing Z-Focus Compensation *)
IF bCmdLaserEmissionEnable AND (NOT bCmdDryRunMode) THEN
    rCmdLaserCorePower_kW := rMPC_ActiveCmdCore_kW;
    rCmdLaserRingPower_kW := rMPC_ActiveCmdRing_kW;
ELSE
    rCmdLaserCorePower_kW := 0.0;
    rCmdLaserRingPower_kW := 0.0;
END_IF;
rCmdLaserCoreDuty_pct := MIN(100.0, MAX(0.0, (rCmdLaserCorePower_kW / 6.0) * 100.0));
rCmdLaserRingDuty_pct := MIN(100.0, MAX(0.0, (rCmdLaserRingPower_kW / 2.0) * 100.0));
rCmdGalvo_ScanVel_mm_s := rMPC_ActiveCmdVel_mm_s;
rCmdGalvo_WobbleFreq_Hz := rWobbleFreqSetpoint_Hz;
rCmdGalvo_WobbleAmp_um := rWobbleAmpSetpoint_um;
(* Dynamic Z-Axis Vario-Scan Compensation: Surface Height + Cover-Glass Thermal Lensing *)
rCmdGalvo_FocusZ_mm := (rOCT_SurfaceHeight_um * 0.001) - rPhys_ThermalLensShift_mm;
IF bCmdClamp_EngageSolenoid THEN
    rCmdClamp_PropPress_bar := rMPC_ActiveCmdPress_bar;
ELSE
    rCmdClamp_PropPress_bar := 0.0;
END_IF;
rCmdClamp_ValveDuty_pct := MIN(100.0, MAX(0.0, (rCmdClamp_PropPress_bar / 10.0) * 100.0));

(* Composite Real-Time Weld Seam Quality Score [%] *)
rWeldQualityScore_pct := MAX(0.0, MIN(100.0, 100.0 - (ABS(rX_State_1 - rTargetKeyholeDepth_um) * 0.04) - (rPhys_SpatterRiskIndex_pct * 0.35) - (MAX(0.0, rX_State_6 - 25.0) * 0.25)));
rWeldLineEnergy_J_mm := rPhys_LineEnergy_J_mm;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS    *)
(*          DEBOUNCE TIMERS, SHELVING, AND PRIORITY ESCALATION                  *)
(* ============================================================================ *)

bAlarmActiveCritical := FALSE;
bAlarmActiveAny := FALSE;
iHighestAlarmPriority := 0;

(* Alarm Shelving Rules During Dry-Run or Maintenance Mode *)
bALM01_KeyholeDepth_Shelved := bCmdDryRunMode OR bCmdManualMode;
bALM02_MeltPoolTemp_Shelved := bCmdDryRunMode OR bCmdManualMode;
bALM05_CorePower_Shelved    := bCmdDryRunMode;
bALM06_RingPower_Shelved    := bCmdDryRunMode;
bALM13_PlasmaVolt_Shelved   := bCmdDryRunMode;
bALM14_SpatterRate_Shelved  := bCmdDryRunMode;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM01_KeyholeDepth — OCT Keyhole Capillary Depth [um] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM01_KeyholeDepth_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState = 5)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR2_ValOut >= rALM01_KeyholeDepth_HH_Lim THEN
        rALM01_KeyholeDepth_TmrHH_ms := rALM01_KeyholeDepth_TmrHH_ms + rSampleTime_ms;
        IF rALM01_KeyholeDepth_TmrHH_ms >= rALM01_KeyholeDepth_Debounce_ms THEN
            IF NOT bALM01_KeyholeDepth_HH THEN
                bALM01_KeyholeDepth_Ack := FALSE;
            END_IF;
            bALM01_KeyholeDepth_HH := TRUE;
        END_IF;
    ELSIF rTMR2_ValOut <= (rALM01_KeyholeDepth_HH_Lim - rALM01_KeyholeDepth_Deadband) THEN
        rALM01_KeyholeDepth_TmrHH_ms := 0.0;
        IF bALM01_KeyholeDepth_Ack THEN
            bALM01_KeyholeDepth_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rTMR2_ValOut >= rALM01_KeyholeDepth_H_Lim THEN
        rALM01_KeyholeDepth_TmrH_ms := rALM01_KeyholeDepth_TmrH_ms + rSampleTime_ms;
        IF rALM01_KeyholeDepth_TmrH_ms >= rALM01_KeyholeDepth_Debounce_ms THEN
            IF NOT bALM01_KeyholeDepth_H THEN
                bALM01_KeyholeDepth_Ack := FALSE;
            END_IF;
            bALM01_KeyholeDepth_H := TRUE;
        END_IF;
    ELSIF rTMR2_ValOut <= (rALM01_KeyholeDepth_H_Lim - rALM01_KeyholeDepth_Deadband) THEN
        rALM01_KeyholeDepth_TmrH_ms := 0.0;
        IF bALM01_KeyholeDepth_Ack THEN
            bALM01_KeyholeDepth_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rTMR2_ValOut <= rALM01_KeyholeDepth_L_Lim THEN
        rALM01_KeyholeDepth_TmrL_ms := rALM01_KeyholeDepth_TmrL_ms + rSampleTime_ms;
        IF rALM01_KeyholeDepth_TmrL_ms >= rALM01_KeyholeDepth_Debounce_ms THEN
            IF NOT bALM01_KeyholeDepth_L THEN
                bALM01_KeyholeDepth_Ack := FALSE;
            END_IF;
            bALM01_KeyholeDepth_L := TRUE;
        END_IF;
    ELSIF rTMR2_ValOut >= (rALM01_KeyholeDepth_L_Lim + rALM01_KeyholeDepth_Deadband) THEN
        rALM01_KeyholeDepth_TmrL_ms := 0.0;
        IF bALM01_KeyholeDepth_Ack THEN
            bALM01_KeyholeDepth_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR2_ValOut <= rALM01_KeyholeDepth_LL_Lim THEN
        rALM01_KeyholeDepth_TmrLL_ms := rALM01_KeyholeDepth_TmrLL_ms + rSampleTime_ms;
        IF rALM01_KeyholeDepth_TmrLL_ms >= rALM01_KeyholeDepth_Debounce_ms THEN
            IF NOT bALM01_KeyholeDepth_LL THEN
                bALM01_KeyholeDepth_Ack := FALSE;
            END_IF;
            bALM01_KeyholeDepth_LL := TRUE;
        END_IF;
    ELSIF rTMR2_ValOut >= (rALM01_KeyholeDepth_LL_Lim + rALM01_KeyholeDepth_Deadband) THEN
        rALM01_KeyholeDepth_TmrLL_ms := 0.0;
        IF bALM01_KeyholeDepth_Ack THEN
            bALM01_KeyholeDepth_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM01_KeyholeDepth_TmrHH_ms := 0.0;
    rALM01_KeyholeDepth_TmrH_ms  := 0.0;
    rALM01_KeyholeDepth_TmrL_ms  := 0.0;
    rALM01_KeyholeDepth_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM01_KeyholeDepth_Shelved THEN
        bALM01_KeyholeDepth_HH := FALSE;
        bALM01_KeyholeDepth_H  := FALSE;
        bALM01_KeyholeDepth_L  := FALSE;
        bALM01_KeyholeDepth_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM01_KeyholeDepth_Ack := TRUE;
END_IF;
IF bALM01_KeyholeDepth_HH OR bALM01_KeyholeDepth_LL THEN
    iALM01_KeyholeDepth_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM01_KeyholeDepth_H THEN
    iALM01_KeyholeDepth_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM01_KeyholeDepth_L THEN
    iALM01_KeyholeDepth_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM01_KeyholeDepth_Priority := 0;
END_IF;
IF (iALM01_KeyholeDepth_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM01_KeyholeDepth_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM01_KeyholeDepth_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM02_MeltPoolTemp — Coaxial Melt Pool Pyrometer Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM02_MeltPoolTemp_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState = 5)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR3_ValOut >= rALM02_MeltPoolTemp_HH_Lim THEN
        rALM02_MeltPoolTemp_TmrHH_ms := rALM02_MeltPoolTemp_TmrHH_ms + rSampleTime_ms;
        IF rALM02_MeltPoolTemp_TmrHH_ms >= rALM02_MeltPoolTemp_Debounce_ms THEN
            IF NOT bALM02_MeltPoolTemp_HH THEN
                bALM02_MeltPoolTemp_Ack := FALSE;
            END_IF;
            bALM02_MeltPoolTemp_HH := TRUE;
        END_IF;
    ELSIF rTMR3_ValOut <= (rALM02_MeltPoolTemp_HH_Lim - rALM02_MeltPoolTemp_Deadband) THEN
        rALM02_MeltPoolTemp_TmrHH_ms := 0.0;
        IF bALM02_MeltPoolTemp_Ack THEN
            bALM02_MeltPoolTemp_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rTMR3_ValOut >= rALM02_MeltPoolTemp_H_Lim THEN
        rALM02_MeltPoolTemp_TmrH_ms := rALM02_MeltPoolTemp_TmrH_ms + rSampleTime_ms;
        IF rALM02_MeltPoolTemp_TmrH_ms >= rALM02_MeltPoolTemp_Debounce_ms THEN
            IF NOT bALM02_MeltPoolTemp_H THEN
                bALM02_MeltPoolTemp_Ack := FALSE;
            END_IF;
            bALM02_MeltPoolTemp_H := TRUE;
        END_IF;
    ELSIF rTMR3_ValOut <= (rALM02_MeltPoolTemp_H_Lim - rALM02_MeltPoolTemp_Deadband) THEN
        rALM02_MeltPoolTemp_TmrH_ms := 0.0;
        IF bALM02_MeltPoolTemp_Ack THEN
            bALM02_MeltPoolTemp_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rTMR3_ValOut <= rALM02_MeltPoolTemp_L_Lim THEN
        rALM02_MeltPoolTemp_TmrL_ms := rALM02_MeltPoolTemp_TmrL_ms + rSampleTime_ms;
        IF rALM02_MeltPoolTemp_TmrL_ms >= rALM02_MeltPoolTemp_Debounce_ms THEN
            IF NOT bALM02_MeltPoolTemp_L THEN
                bALM02_MeltPoolTemp_Ack := FALSE;
            END_IF;
            bALM02_MeltPoolTemp_L := TRUE;
        END_IF;
    ELSIF rTMR3_ValOut >= (rALM02_MeltPoolTemp_L_Lim + rALM02_MeltPoolTemp_Deadband) THEN
        rALM02_MeltPoolTemp_TmrL_ms := 0.0;
        IF bALM02_MeltPoolTemp_Ack THEN
            bALM02_MeltPoolTemp_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR3_ValOut <= rALM02_MeltPoolTemp_LL_Lim THEN
        rALM02_MeltPoolTemp_TmrLL_ms := rALM02_MeltPoolTemp_TmrLL_ms + rSampleTime_ms;
        IF rALM02_MeltPoolTemp_TmrLL_ms >= rALM02_MeltPoolTemp_Debounce_ms THEN
            IF NOT bALM02_MeltPoolTemp_LL THEN
                bALM02_MeltPoolTemp_Ack := FALSE;
            END_IF;
            bALM02_MeltPoolTemp_LL := TRUE;
        END_IF;
    ELSIF rTMR3_ValOut >= (rALM02_MeltPoolTemp_LL_Lim + rALM02_MeltPoolTemp_Deadband) THEN
        rALM02_MeltPoolTemp_TmrLL_ms := 0.0;
        IF bALM02_MeltPoolTemp_Ack THEN
            bALM02_MeltPoolTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM02_MeltPoolTemp_TmrHH_ms := 0.0;
    rALM02_MeltPoolTemp_TmrH_ms  := 0.0;
    rALM02_MeltPoolTemp_TmrL_ms  := 0.0;
    rALM02_MeltPoolTemp_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM02_MeltPoolTemp_Shelved THEN
        bALM02_MeltPoolTemp_HH := FALSE;
        bALM02_MeltPoolTemp_H  := FALSE;
        bALM02_MeltPoolTemp_L  := FALSE;
        bALM02_MeltPoolTemp_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM02_MeltPoolTemp_Ack := TRUE;
END_IF;
IF bALM02_MeltPoolTemp_HH OR bALM02_MeltPoolTemp_LL THEN
    iALM02_MeltPoolTemp_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM02_MeltPoolTemp_H THEN
    iALM02_MeltPoolTemp_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM02_MeltPoolTemp_L THEN
    iALM02_MeltPoolTemp_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM02_MeltPoolTemp_Priority := 0;
END_IF;
IF (iALM02_MeltPoolTemp_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM02_MeltPoolTemp_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM02_MeltPoolTemp_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM03_ClampForce — Pneumatic Terminal Clamp Force [kN] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM03_ClampForce_Shelved) AND (bCmdClamp_EngageSolenoid AND (iFSM_ExecSubState >= 2)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR1_ValOut >= rALM03_ClampForce_HH_Lim THEN
        rALM03_ClampForce_TmrHH_ms := rALM03_ClampForce_TmrHH_ms + rSampleTime_ms;
        IF rALM03_ClampForce_TmrHH_ms >= rALM03_ClampForce_Debounce_ms THEN
            IF NOT bALM03_ClampForce_HH THEN
                bALM03_ClampForce_Ack := FALSE;
            END_IF;
            bALM03_ClampForce_HH := TRUE;
        END_IF;
    ELSIF rTMR1_ValOut <= (rALM03_ClampForce_HH_Lim - rALM03_ClampForce_Deadband) THEN
        rALM03_ClampForce_TmrHH_ms := 0.0;
        IF bALM03_ClampForce_Ack THEN
            bALM03_ClampForce_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rTMR1_ValOut >= rALM03_ClampForce_H_Lim THEN
        rALM03_ClampForce_TmrH_ms := rALM03_ClampForce_TmrH_ms + rSampleTime_ms;
        IF rALM03_ClampForce_TmrH_ms >= rALM03_ClampForce_Debounce_ms THEN
            IF NOT bALM03_ClampForce_H THEN
                bALM03_ClampForce_Ack := FALSE;
            END_IF;
            bALM03_ClampForce_H := TRUE;
        END_IF;
    ELSIF rTMR1_ValOut <= (rALM03_ClampForce_H_Lim - rALM03_ClampForce_Deadband) THEN
        rALM03_ClampForce_TmrH_ms := 0.0;
        IF bALM03_ClampForce_Ack THEN
            bALM03_ClampForce_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rTMR1_ValOut <= rALM03_ClampForce_L_Lim THEN
        rALM03_ClampForce_TmrL_ms := rALM03_ClampForce_TmrL_ms + rSampleTime_ms;
        IF rALM03_ClampForce_TmrL_ms >= rALM03_ClampForce_Debounce_ms THEN
            IF NOT bALM03_ClampForce_L THEN
                bALM03_ClampForce_Ack := FALSE;
            END_IF;
            bALM03_ClampForce_L := TRUE;
        END_IF;
    ELSIF rTMR1_ValOut >= (rALM03_ClampForce_L_Lim + rALM03_ClampForce_Deadband) THEN
        rALM03_ClampForce_TmrL_ms := 0.0;
        IF bALM03_ClampForce_Ack THEN
            bALM03_ClampForce_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR1_ValOut <= rALM03_ClampForce_LL_Lim THEN
        rALM03_ClampForce_TmrLL_ms := rALM03_ClampForce_TmrLL_ms + rSampleTime_ms;
        IF rALM03_ClampForce_TmrLL_ms >= rALM03_ClampForce_Debounce_ms THEN
            IF NOT bALM03_ClampForce_LL THEN
                bALM03_ClampForce_Ack := FALSE;
            END_IF;
            bALM03_ClampForce_LL := TRUE;
        END_IF;
    ELSIF rTMR1_ValOut >= (rALM03_ClampForce_LL_Lim + rALM03_ClampForce_Deadband) THEN
        rALM03_ClampForce_TmrLL_ms := 0.0;
        IF bALM03_ClampForce_Ack THEN
            bALM03_ClampForce_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM03_ClampForce_TmrHH_ms := 0.0;
    rALM03_ClampForce_TmrH_ms  := 0.0;
    rALM03_ClampForce_TmrL_ms  := 0.0;
    rALM03_ClampForce_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM03_ClampForce_Shelved THEN
        bALM03_ClampForce_HH := FALSE;
        bALM03_ClampForce_H  := FALSE;
        bALM03_ClampForce_L  := FALSE;
        bALM03_ClampForce_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM03_ClampForce_Ack := TRUE;
END_IF;
IF bALM03_ClampForce_HH OR bALM03_ClampForce_LL THEN
    iALM03_ClampForce_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM03_ClampForce_H THEN
    iALM03_ClampForce_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM03_ClampForce_L THEN
    iALM03_ClampForce_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM03_ClampForce_Priority := 0;
END_IF;
IF (iALM03_ClampForce_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM03_ClampForce_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM03_ClampForce_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM04_ClampPress — Clamping Manifold Supply Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM04_ClampPress_Shelved) AND (bCmdClamp_EngageSolenoid) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR4_ValOut >= rALM04_ClampPress_HH_Lim THEN
        rALM04_ClampPress_TmrHH_ms := rALM04_ClampPress_TmrHH_ms + rSampleTime_ms;
        IF rALM04_ClampPress_TmrHH_ms >= rALM04_ClampPress_Debounce_ms THEN
            IF NOT bALM04_ClampPress_HH THEN
                bALM04_ClampPress_Ack := FALSE;
            END_IF;
            bALM04_ClampPress_HH := TRUE;
        END_IF;
    ELSIF rTMR4_ValOut <= (rALM04_ClampPress_HH_Lim - rALM04_ClampPress_Deadband) THEN
        rALM04_ClampPress_TmrHH_ms := 0.0;
        IF bALM04_ClampPress_Ack THEN
            bALM04_ClampPress_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rTMR4_ValOut >= rALM04_ClampPress_H_Lim THEN
        rALM04_ClampPress_TmrH_ms := rALM04_ClampPress_TmrH_ms + rSampleTime_ms;
        IF rALM04_ClampPress_TmrH_ms >= rALM04_ClampPress_Debounce_ms THEN
            IF NOT bALM04_ClampPress_H THEN
                bALM04_ClampPress_Ack := FALSE;
            END_IF;
            bALM04_ClampPress_H := TRUE;
        END_IF;
    ELSIF rTMR4_ValOut <= (rALM04_ClampPress_H_Lim - rALM04_ClampPress_Deadband) THEN
        rALM04_ClampPress_TmrH_ms := 0.0;
        IF bALM04_ClampPress_Ack THEN
            bALM04_ClampPress_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rTMR4_ValOut <= rALM04_ClampPress_L_Lim THEN
        rALM04_ClampPress_TmrL_ms := rALM04_ClampPress_TmrL_ms + rSampleTime_ms;
        IF rALM04_ClampPress_TmrL_ms >= rALM04_ClampPress_Debounce_ms THEN
            IF NOT bALM04_ClampPress_L THEN
                bALM04_ClampPress_Ack := FALSE;
            END_IF;
            bALM04_ClampPress_L := TRUE;
        END_IF;
    ELSIF rTMR4_ValOut >= (rALM04_ClampPress_L_Lim + rALM04_ClampPress_Deadband) THEN
        rALM04_ClampPress_TmrL_ms := 0.0;
        IF bALM04_ClampPress_Ack THEN
            bALM04_ClampPress_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rTMR4_ValOut <= rALM04_ClampPress_LL_Lim THEN
        rALM04_ClampPress_TmrLL_ms := rALM04_ClampPress_TmrLL_ms + rSampleTime_ms;
        IF rALM04_ClampPress_TmrLL_ms >= rALM04_ClampPress_Debounce_ms THEN
            IF NOT bALM04_ClampPress_LL THEN
                bALM04_ClampPress_Ack := FALSE;
            END_IF;
            bALM04_ClampPress_LL := TRUE;
        END_IF;
    ELSIF rTMR4_ValOut >= (rALM04_ClampPress_LL_Lim + rALM04_ClampPress_Deadband) THEN
        rALM04_ClampPress_TmrLL_ms := 0.0;
        IF bALM04_ClampPress_Ack THEN
            bALM04_ClampPress_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM04_ClampPress_TmrHH_ms := 0.0;
    rALM04_ClampPress_TmrH_ms  := 0.0;
    rALM04_ClampPress_TmrL_ms  := 0.0;
    rALM04_ClampPress_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM04_ClampPress_Shelved THEN
        bALM04_ClampPress_HH := FALSE;
        bALM04_ClampPress_H  := FALSE;
        bALM04_ClampPress_L  := FALSE;
        bALM04_ClampPress_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM04_ClampPress_Ack := TRUE;
END_IF;
IF bALM04_ClampPress_HH OR bALM04_ClampPress_LL THEN
    iALM04_ClampPress_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM04_ClampPress_H THEN
    iALM04_ClampPress_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM04_ClampPress_L THEN
    iALM04_ClampPress_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM04_ClampPress_Priority := 0;
END_IF;
IF (iALM04_ClampPress_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM04_ClampPress_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM04_ClampPress_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM05_CorePower — 8kW Core Fiber Beam Optical Power [kW] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM05_CorePower_Shelved) AND (bLaserEmissionActive) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserCorePowerFb_kW >= rALM05_CorePower_HH_Lim THEN
        rALM05_CorePower_TmrHH_ms := rALM05_CorePower_TmrHH_ms + rSampleTime_ms;
        IF rALM05_CorePower_TmrHH_ms >= rALM05_CorePower_Debounce_ms THEN
            IF NOT bALM05_CorePower_HH THEN
                bALM05_CorePower_Ack := FALSE;
            END_IF;
            bALM05_CorePower_HH := TRUE;
        END_IF;
    ELSIF rLaserCorePowerFb_kW <= (rALM05_CorePower_HH_Lim - rALM05_CorePower_Deadband) THEN
        rALM05_CorePower_TmrHH_ms := 0.0;
        IF bALM05_CorePower_Ack THEN
            bALM05_CorePower_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rLaserCorePowerFb_kW >= rALM05_CorePower_H_Lim THEN
        rALM05_CorePower_TmrH_ms := rALM05_CorePower_TmrH_ms + rSampleTime_ms;
        IF rALM05_CorePower_TmrH_ms >= rALM05_CorePower_Debounce_ms THEN
            IF NOT bALM05_CorePower_H THEN
                bALM05_CorePower_Ack := FALSE;
            END_IF;
            bALM05_CorePower_H := TRUE;
        END_IF;
    ELSIF rLaserCorePowerFb_kW <= (rALM05_CorePower_H_Lim - rALM05_CorePower_Deadband) THEN
        rALM05_CorePower_TmrH_ms := 0.0;
        IF bALM05_CorePower_Ack THEN
            bALM05_CorePower_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rLaserCorePowerFb_kW <= rALM05_CorePower_L_Lim THEN
        rALM05_CorePower_TmrL_ms := rALM05_CorePower_TmrL_ms + rSampleTime_ms;
        IF rALM05_CorePower_TmrL_ms >= rALM05_CorePower_Debounce_ms THEN
            IF NOT bALM05_CorePower_L THEN
                bALM05_CorePower_Ack := FALSE;
            END_IF;
            bALM05_CorePower_L := TRUE;
        END_IF;
    ELSIF rLaserCorePowerFb_kW >= (rALM05_CorePower_L_Lim + rALM05_CorePower_Deadband) THEN
        rALM05_CorePower_TmrL_ms := 0.0;
        IF bALM05_CorePower_Ack THEN
            bALM05_CorePower_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserCorePowerFb_kW <= rALM05_CorePower_LL_Lim THEN
        rALM05_CorePower_TmrLL_ms := rALM05_CorePower_TmrLL_ms + rSampleTime_ms;
        IF rALM05_CorePower_TmrLL_ms >= rALM05_CorePower_Debounce_ms THEN
            IF NOT bALM05_CorePower_LL THEN
                bALM05_CorePower_Ack := FALSE;
            END_IF;
            bALM05_CorePower_LL := TRUE;
        END_IF;
    ELSIF rLaserCorePowerFb_kW >= (rALM05_CorePower_LL_Lim + rALM05_CorePower_Deadband) THEN
        rALM05_CorePower_TmrLL_ms := 0.0;
        IF bALM05_CorePower_Ack THEN
            bALM05_CorePower_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM05_CorePower_TmrHH_ms := 0.0;
    rALM05_CorePower_TmrH_ms  := 0.0;
    rALM05_CorePower_TmrL_ms  := 0.0;
    rALM05_CorePower_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM05_CorePower_Shelved THEN
        bALM05_CorePower_HH := FALSE;
        bALM05_CorePower_H  := FALSE;
        bALM05_CorePower_L  := FALSE;
        bALM05_CorePower_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM05_CorePower_Ack := TRUE;
END_IF;
IF bALM05_CorePower_HH OR bALM05_CorePower_LL THEN
    iALM05_CorePower_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM05_CorePower_H THEN
    iALM05_CorePower_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM05_CorePower_L THEN
    iALM05_CorePower_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM05_CorePower_Priority := 0;
END_IF;
IF (iALM05_CorePower_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM05_CorePower_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM05_CorePower_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM06_RingPower — Ring Fiber Beam Optical Power [kW] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM06_RingPower_Shelved) AND (bLaserEmissionActive) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserRingPowerFb_kW >= rALM06_RingPower_HH_Lim THEN
        rALM06_RingPower_TmrHH_ms := rALM06_RingPower_TmrHH_ms + rSampleTime_ms;
        IF rALM06_RingPower_TmrHH_ms >= rALM06_RingPower_Debounce_ms THEN
            IF NOT bALM06_RingPower_HH THEN
                bALM06_RingPower_Ack := FALSE;
            END_IF;
            bALM06_RingPower_HH := TRUE;
        END_IF;
    ELSIF rLaserRingPowerFb_kW <= (rALM06_RingPower_HH_Lim - rALM06_RingPower_Deadband) THEN
        rALM06_RingPower_TmrHH_ms := 0.0;
        IF bALM06_RingPower_Ack THEN
            bALM06_RingPower_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rLaserRingPowerFb_kW >= rALM06_RingPower_H_Lim THEN
        rALM06_RingPower_TmrH_ms := rALM06_RingPower_TmrH_ms + rSampleTime_ms;
        IF rALM06_RingPower_TmrH_ms >= rALM06_RingPower_Debounce_ms THEN
            IF NOT bALM06_RingPower_H THEN
                bALM06_RingPower_Ack := FALSE;
            END_IF;
            bALM06_RingPower_H := TRUE;
        END_IF;
    ELSIF rLaserRingPowerFb_kW <= (rALM06_RingPower_H_Lim - rALM06_RingPower_Deadband) THEN
        rALM06_RingPower_TmrH_ms := 0.0;
        IF bALM06_RingPower_Ack THEN
            bALM06_RingPower_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rLaserRingPowerFb_kW <= rALM06_RingPower_L_Lim THEN
        rALM06_RingPower_TmrL_ms := rALM06_RingPower_TmrL_ms + rSampleTime_ms;
        IF rALM06_RingPower_TmrL_ms >= rALM06_RingPower_Debounce_ms THEN
            IF NOT bALM06_RingPower_L THEN
                bALM06_RingPower_Ack := FALSE;
            END_IF;
            bALM06_RingPower_L := TRUE;
        END_IF;
    ELSIF rLaserRingPowerFb_kW >= (rALM06_RingPower_L_Lim + rALM06_RingPower_Deadband) THEN
        rALM06_RingPower_TmrL_ms := 0.0;
        IF bALM06_RingPower_Ack THEN
            bALM06_RingPower_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserRingPowerFb_kW <= rALM06_RingPower_LL_Lim THEN
        rALM06_RingPower_TmrLL_ms := rALM06_RingPower_TmrLL_ms + rSampleTime_ms;
        IF rALM06_RingPower_TmrLL_ms >= rALM06_RingPower_Debounce_ms THEN
            IF NOT bALM06_RingPower_LL THEN
                bALM06_RingPower_Ack := FALSE;
            END_IF;
            bALM06_RingPower_LL := TRUE;
        END_IF;
    ELSIF rLaserRingPowerFb_kW >= (rALM06_RingPower_LL_Lim + rALM06_RingPower_Deadband) THEN
        rALM06_RingPower_TmrLL_ms := 0.0;
        IF bALM06_RingPower_Ack THEN
            bALM06_RingPower_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM06_RingPower_TmrHH_ms := 0.0;
    rALM06_RingPower_TmrH_ms  := 0.0;
    rALM06_RingPower_TmrL_ms  := 0.0;
    rALM06_RingPower_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM06_RingPower_Shelved THEN
        bALM06_RingPower_HH := FALSE;
        bALM06_RingPower_H  := FALSE;
        bALM06_RingPower_L  := FALSE;
        bALM06_RingPower_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM06_RingPower_Ack := TRUE;
END_IF;
IF bALM06_RingPower_HH OR bALM06_RingPower_LL THEN
    iALM06_RingPower_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM06_RingPower_H THEN
    iALM06_RingPower_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM06_RingPower_L THEN
    iALM06_RingPower_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM06_RingPower_Priority := 0;
END_IF;
IF (iALM06_RingPower_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM06_RingPower_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM06_RingPower_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM07_BackRefl — 1070nm Optical Back-Reflection [W] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM07_BackRefl_Shelved) AND (TRUE) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserBackRefl_W >= rALM07_BackRefl_HH_Lim THEN
        rALM07_BackRefl_TmrHH_ms := rALM07_BackRefl_TmrHH_ms + rSampleTime_ms;
        IF rALM07_BackRefl_TmrHH_ms >= rALM07_BackRefl_Debounce_ms THEN
            IF NOT bALM07_BackRefl_HH THEN
                bALM07_BackRefl_Ack := FALSE;
            END_IF;
            bALM07_BackRefl_HH := TRUE;
        END_IF;
    ELSIF rLaserBackRefl_W <= (rALM07_BackRefl_HH_Lim - rALM07_BackRefl_Deadband) THEN
        rALM07_BackRefl_TmrHH_ms := 0.0;
        IF bALM07_BackRefl_Ack THEN
            bALM07_BackRefl_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rLaserBackRefl_W >= rALM07_BackRefl_H_Lim THEN
        rALM07_BackRefl_TmrH_ms := rALM07_BackRefl_TmrH_ms + rSampleTime_ms;
        IF rALM07_BackRefl_TmrH_ms >= rALM07_BackRefl_Debounce_ms THEN
            IF NOT bALM07_BackRefl_H THEN
                bALM07_BackRefl_Ack := FALSE;
            END_IF;
            bALM07_BackRefl_H := TRUE;
        END_IF;
    ELSIF rLaserBackRefl_W <= (rALM07_BackRefl_H_Lim - rALM07_BackRefl_Deadband) THEN
        rALM07_BackRefl_TmrH_ms := 0.0;
        IF bALM07_BackRefl_Ack THEN
            bALM07_BackRefl_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rLaserBackRefl_W <= rALM07_BackRefl_L_Lim THEN
        rALM07_BackRefl_TmrL_ms := rALM07_BackRefl_TmrL_ms + rSampleTime_ms;
        IF rALM07_BackRefl_TmrL_ms >= rALM07_BackRefl_Debounce_ms THEN
            IF NOT bALM07_BackRefl_L THEN
                bALM07_BackRefl_Ack := FALSE;
            END_IF;
            bALM07_BackRefl_L := TRUE;
        END_IF;
    ELSIF rLaserBackRefl_W >= (rALM07_BackRefl_L_Lim + rALM07_BackRefl_Deadband) THEN
        rALM07_BackRefl_TmrL_ms := 0.0;
        IF bALM07_BackRefl_Ack THEN
            bALM07_BackRefl_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserBackRefl_W <= rALM07_BackRefl_LL_Lim THEN
        rALM07_BackRefl_TmrLL_ms := rALM07_BackRefl_TmrLL_ms + rSampleTime_ms;
        IF rALM07_BackRefl_TmrLL_ms >= rALM07_BackRefl_Debounce_ms THEN
            IF NOT bALM07_BackRefl_LL THEN
                bALM07_BackRefl_Ack := FALSE;
            END_IF;
            bALM07_BackRefl_LL := TRUE;
        END_IF;
    ELSIF rLaserBackRefl_W >= (rALM07_BackRefl_LL_Lim + rALM07_BackRefl_Deadband) THEN
        rALM07_BackRefl_TmrLL_ms := 0.0;
        IF bALM07_BackRefl_Ack THEN
            bALM07_BackRefl_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM07_BackRefl_TmrHH_ms := 0.0;
    rALM07_BackRefl_TmrH_ms  := 0.0;
    rALM07_BackRefl_TmrL_ms  := 0.0;
    rALM07_BackRefl_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM07_BackRefl_Shelved THEN
        bALM07_BackRefl_HH := FALSE;
        bALM07_BackRefl_H  := FALSE;
        bALM07_BackRefl_L  := FALSE;
        bALM07_BackRefl_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM07_BackRefl_Ack := TRUE;
END_IF;
IF bALM07_BackRefl_HH OR bALM07_BackRefl_LL THEN
    iALM07_BackRefl_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM07_BackRefl_H THEN
    iALM07_BackRefl_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM07_BackRefl_L THEN
    iALM07_BackRefl_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM07_BackRefl_Priority := 0;
END_IF;
IF (iALM07_BackRefl_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM07_BackRefl_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM07_BackRefl_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM08_CoverGlassT — Protective Cover-Glass Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM08_CoverGlassT_Shelved) AND (TRUE) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rCoverGlassTemp_degC >= rALM08_CoverGlassT_HH_Lim THEN
        rALM08_CoverGlassT_TmrHH_ms := rALM08_CoverGlassT_TmrHH_ms + rSampleTime_ms;
        IF rALM08_CoverGlassT_TmrHH_ms >= rALM08_CoverGlassT_Debounce_ms THEN
            IF NOT bALM08_CoverGlassT_HH THEN
                bALM08_CoverGlassT_Ack := FALSE;
            END_IF;
            bALM08_CoverGlassT_HH := TRUE;
        END_IF;
    ELSIF rCoverGlassTemp_degC <= (rALM08_CoverGlassT_HH_Lim - rALM08_CoverGlassT_Deadband) THEN
        rALM08_CoverGlassT_TmrHH_ms := 0.0;
        IF bALM08_CoverGlassT_Ack THEN
            bALM08_CoverGlassT_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rCoverGlassTemp_degC >= rALM08_CoverGlassT_H_Lim THEN
        rALM08_CoverGlassT_TmrH_ms := rALM08_CoverGlassT_TmrH_ms + rSampleTime_ms;
        IF rALM08_CoverGlassT_TmrH_ms >= rALM08_CoverGlassT_Debounce_ms THEN
            IF NOT bALM08_CoverGlassT_H THEN
                bALM08_CoverGlassT_Ack := FALSE;
            END_IF;
            bALM08_CoverGlassT_H := TRUE;
        END_IF;
    ELSIF rCoverGlassTemp_degC <= (rALM08_CoverGlassT_H_Lim - rALM08_CoverGlassT_Deadband) THEN
        rALM08_CoverGlassT_TmrH_ms := 0.0;
        IF bALM08_CoverGlassT_Ack THEN
            bALM08_CoverGlassT_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rCoverGlassTemp_degC <= rALM08_CoverGlassT_L_Lim THEN
        rALM08_CoverGlassT_TmrL_ms := rALM08_CoverGlassT_TmrL_ms + rSampleTime_ms;
        IF rALM08_CoverGlassT_TmrL_ms >= rALM08_CoverGlassT_Debounce_ms THEN
            IF NOT bALM08_CoverGlassT_L THEN
                bALM08_CoverGlassT_Ack := FALSE;
            END_IF;
            bALM08_CoverGlassT_L := TRUE;
        END_IF;
    ELSIF rCoverGlassTemp_degC >= (rALM08_CoverGlassT_L_Lim + rALM08_CoverGlassT_Deadband) THEN
        rALM08_CoverGlassT_TmrL_ms := 0.0;
        IF bALM08_CoverGlassT_Ack THEN
            bALM08_CoverGlassT_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rCoverGlassTemp_degC <= rALM08_CoverGlassT_LL_Lim THEN
        rALM08_CoverGlassT_TmrLL_ms := rALM08_CoverGlassT_TmrLL_ms + rSampleTime_ms;
        IF rALM08_CoverGlassT_TmrLL_ms >= rALM08_CoverGlassT_Debounce_ms THEN
            IF NOT bALM08_CoverGlassT_LL THEN
                bALM08_CoverGlassT_Ack := FALSE;
            END_IF;
            bALM08_CoverGlassT_LL := TRUE;
        END_IF;
    ELSIF rCoverGlassTemp_degC >= (rALM08_CoverGlassT_LL_Lim + rALM08_CoverGlassT_Deadband) THEN
        rALM08_CoverGlassT_TmrLL_ms := 0.0;
        IF bALM08_CoverGlassT_Ack THEN
            bALM08_CoverGlassT_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM08_CoverGlassT_TmrHH_ms := 0.0;
    rALM08_CoverGlassT_TmrH_ms  := 0.0;
    rALM08_CoverGlassT_TmrL_ms  := 0.0;
    rALM08_CoverGlassT_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM08_CoverGlassT_Shelved THEN
        bALM08_CoverGlassT_HH := FALSE;
        bALM08_CoverGlassT_H  := FALSE;
        bALM08_CoverGlassT_L  := FALSE;
        bALM08_CoverGlassT_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM08_CoverGlassT_Ack := TRUE;
END_IF;
IF bALM08_CoverGlassT_HH OR bALM08_CoverGlassT_LL THEN
    iALM08_CoverGlassT_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM08_CoverGlassT_H THEN
    iALM08_CoverGlassT_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM08_CoverGlassT_L THEN
    iALM08_CoverGlassT_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM08_CoverGlassT_Priority := 0;
END_IF;
IF (iALM08_CoverGlassT_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM08_CoverGlassT_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM08_CoverGlassT_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM09_CoverScatter — Cover-Glass Spatter Scatter Loss [%] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM09_CoverScatter_Shelved) AND (TRUE) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rCoverGlassScatter_pct >= rALM09_CoverScatter_HH_Lim THEN
        rALM09_CoverScatter_TmrHH_ms := rALM09_CoverScatter_TmrHH_ms + rSampleTime_ms;
        IF rALM09_CoverScatter_TmrHH_ms >= rALM09_CoverScatter_Debounce_ms THEN
            IF NOT bALM09_CoverScatter_HH THEN
                bALM09_CoverScatter_Ack := FALSE;
            END_IF;
            bALM09_CoverScatter_HH := TRUE;
        END_IF;
    ELSIF rCoverGlassScatter_pct <= (rALM09_CoverScatter_HH_Lim - rALM09_CoverScatter_Deadband) THEN
        rALM09_CoverScatter_TmrHH_ms := 0.0;
        IF bALM09_CoverScatter_Ack THEN
            bALM09_CoverScatter_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rCoverGlassScatter_pct >= rALM09_CoverScatter_H_Lim THEN
        rALM09_CoverScatter_TmrH_ms := rALM09_CoverScatter_TmrH_ms + rSampleTime_ms;
        IF rALM09_CoverScatter_TmrH_ms >= rALM09_CoverScatter_Debounce_ms THEN
            IF NOT bALM09_CoverScatter_H THEN
                bALM09_CoverScatter_Ack := FALSE;
            END_IF;
            bALM09_CoverScatter_H := TRUE;
        END_IF;
    ELSIF rCoverGlassScatter_pct <= (rALM09_CoverScatter_H_Lim - rALM09_CoverScatter_Deadband) THEN
        rALM09_CoverScatter_TmrH_ms := 0.0;
        IF bALM09_CoverScatter_Ack THEN
            bALM09_CoverScatter_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rCoverGlassScatter_pct <= rALM09_CoverScatter_L_Lim THEN
        rALM09_CoverScatter_TmrL_ms := rALM09_CoverScatter_TmrL_ms + rSampleTime_ms;
        IF rALM09_CoverScatter_TmrL_ms >= rALM09_CoverScatter_Debounce_ms THEN
            IF NOT bALM09_CoverScatter_L THEN
                bALM09_CoverScatter_Ack := FALSE;
            END_IF;
            bALM09_CoverScatter_L := TRUE;
        END_IF;
    ELSIF rCoverGlassScatter_pct >= (rALM09_CoverScatter_L_Lim + rALM09_CoverScatter_Deadband) THEN
        rALM09_CoverScatter_TmrL_ms := 0.0;
        IF bALM09_CoverScatter_Ack THEN
            bALM09_CoverScatter_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rCoverGlassScatter_pct <= rALM09_CoverScatter_LL_Lim THEN
        rALM09_CoverScatter_TmrLL_ms := rALM09_CoverScatter_TmrLL_ms + rSampleTime_ms;
        IF rALM09_CoverScatter_TmrLL_ms >= rALM09_CoverScatter_Debounce_ms THEN
            IF NOT bALM09_CoverScatter_LL THEN
                bALM09_CoverScatter_Ack := FALSE;
            END_IF;
            bALM09_CoverScatter_LL := TRUE;
        END_IF;
    ELSIF rCoverGlassScatter_pct >= (rALM09_CoverScatter_LL_Lim + rALM09_CoverScatter_Deadband) THEN
        rALM09_CoverScatter_TmrLL_ms := 0.0;
        IF bALM09_CoverScatter_Ack THEN
            bALM09_CoverScatter_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM09_CoverScatter_TmrHH_ms := 0.0;
    rALM09_CoverScatter_TmrH_ms  := 0.0;
    rALM09_CoverScatter_TmrL_ms  := 0.0;
    rALM09_CoverScatter_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM09_CoverScatter_Shelved THEN
        bALM09_CoverScatter_HH := FALSE;
        bALM09_CoverScatter_H  := FALSE;
        bALM09_CoverScatter_L  := FALSE;
        bALM09_CoverScatter_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM09_CoverScatter_Ack := TRUE;
END_IF;
IF bALM09_CoverScatter_HH OR bALM09_CoverScatter_LL THEN
    iALM09_CoverScatter_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM09_CoverScatter_H THEN
    iALM09_CoverScatter_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM09_CoverScatter_L THEN
    iALM09_CoverScatter_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM09_CoverScatter_Priority := 0;
END_IF;
IF (iALM09_CoverScatter_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM09_CoverScatter_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM09_CoverScatter_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM10_ChillerFlow — Resonator DI Coolant Flow Rate [L/min] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM10_ChillerFlow_Shelved) AND (TRUE) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserChillerFlow_Lmin >= rALM10_ChillerFlow_HH_Lim THEN
        rALM10_ChillerFlow_TmrHH_ms := rALM10_ChillerFlow_TmrHH_ms + rSampleTime_ms;
        IF rALM10_ChillerFlow_TmrHH_ms >= rALM10_ChillerFlow_Debounce_ms THEN
            IF NOT bALM10_ChillerFlow_HH THEN
                bALM10_ChillerFlow_Ack := FALSE;
            END_IF;
            bALM10_ChillerFlow_HH := TRUE;
        END_IF;
    ELSIF rLaserChillerFlow_Lmin <= (rALM10_ChillerFlow_HH_Lim - rALM10_ChillerFlow_Deadband) THEN
        rALM10_ChillerFlow_TmrHH_ms := 0.0;
        IF bALM10_ChillerFlow_Ack THEN
            bALM10_ChillerFlow_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rLaserChillerFlow_Lmin >= rALM10_ChillerFlow_H_Lim THEN
        rALM10_ChillerFlow_TmrH_ms := rALM10_ChillerFlow_TmrH_ms + rSampleTime_ms;
        IF rALM10_ChillerFlow_TmrH_ms >= rALM10_ChillerFlow_Debounce_ms THEN
            IF NOT bALM10_ChillerFlow_H THEN
                bALM10_ChillerFlow_Ack := FALSE;
            END_IF;
            bALM10_ChillerFlow_H := TRUE;
        END_IF;
    ELSIF rLaserChillerFlow_Lmin <= (rALM10_ChillerFlow_H_Lim - rALM10_ChillerFlow_Deadband) THEN
        rALM10_ChillerFlow_TmrH_ms := 0.0;
        IF bALM10_ChillerFlow_Ack THEN
            bALM10_ChillerFlow_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rLaserChillerFlow_Lmin <= rALM10_ChillerFlow_L_Lim THEN
        rALM10_ChillerFlow_TmrL_ms := rALM10_ChillerFlow_TmrL_ms + rSampleTime_ms;
        IF rALM10_ChillerFlow_TmrL_ms >= rALM10_ChillerFlow_Debounce_ms THEN
            IF NOT bALM10_ChillerFlow_L THEN
                bALM10_ChillerFlow_Ack := FALSE;
            END_IF;
            bALM10_ChillerFlow_L := TRUE;
        END_IF;
    ELSIF rLaserChillerFlow_Lmin >= (rALM10_ChillerFlow_L_Lim + rALM10_ChillerFlow_Deadband) THEN
        rALM10_ChillerFlow_TmrL_ms := 0.0;
        IF bALM10_ChillerFlow_Ack THEN
            bALM10_ChillerFlow_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserChillerFlow_Lmin <= rALM10_ChillerFlow_LL_Lim THEN
        rALM10_ChillerFlow_TmrLL_ms := rALM10_ChillerFlow_TmrLL_ms + rSampleTime_ms;
        IF rALM10_ChillerFlow_TmrLL_ms >= rALM10_ChillerFlow_Debounce_ms THEN
            IF NOT bALM10_ChillerFlow_LL THEN
                bALM10_ChillerFlow_Ack := FALSE;
            END_IF;
            bALM10_ChillerFlow_LL := TRUE;
        END_IF;
    ELSIF rLaserChillerFlow_Lmin >= (rALM10_ChillerFlow_LL_Lim + rALM10_ChillerFlow_Deadband) THEN
        rALM10_ChillerFlow_TmrLL_ms := 0.0;
        IF bALM10_ChillerFlow_Ack THEN
            bALM10_ChillerFlow_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM10_ChillerFlow_TmrHH_ms := 0.0;
    rALM10_ChillerFlow_TmrH_ms  := 0.0;
    rALM10_ChillerFlow_TmrL_ms  := 0.0;
    rALM10_ChillerFlow_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM10_ChillerFlow_Shelved THEN
        bALM10_ChillerFlow_HH := FALSE;
        bALM10_ChillerFlow_H  := FALSE;
        bALM10_ChillerFlow_L  := FALSE;
        bALM10_ChillerFlow_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM10_ChillerFlow_Ack := TRUE;
END_IF;
IF bALM10_ChillerFlow_HH OR bALM10_ChillerFlow_LL THEN
    iALM10_ChillerFlow_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM10_ChillerFlow_H THEN
    iALM10_ChillerFlow_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM10_ChillerFlow_L THEN
    iALM10_ChillerFlow_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM10_ChillerFlow_Priority := 0;
END_IF;
IF (iALM10_ChillerFlow_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM10_ChillerFlow_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM10_ChillerFlow_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM11_ChillerTemp — Resonator DI Coolant Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM11_ChillerTemp_Shelved) AND (TRUE) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserChillerTemp_degC >= rALM11_ChillerTemp_HH_Lim THEN
        rALM11_ChillerTemp_TmrHH_ms := rALM11_ChillerTemp_TmrHH_ms + rSampleTime_ms;
        IF rALM11_ChillerTemp_TmrHH_ms >= rALM11_ChillerTemp_Debounce_ms THEN
            IF NOT bALM11_ChillerTemp_HH THEN
                bALM11_ChillerTemp_Ack := FALSE;
            END_IF;
            bALM11_ChillerTemp_HH := TRUE;
        END_IF;
    ELSIF rLaserChillerTemp_degC <= (rALM11_ChillerTemp_HH_Lim - rALM11_ChillerTemp_Deadband) THEN
        rALM11_ChillerTemp_TmrHH_ms := 0.0;
        IF bALM11_ChillerTemp_Ack THEN
            bALM11_ChillerTemp_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rLaserChillerTemp_degC >= rALM11_ChillerTemp_H_Lim THEN
        rALM11_ChillerTemp_TmrH_ms := rALM11_ChillerTemp_TmrH_ms + rSampleTime_ms;
        IF rALM11_ChillerTemp_TmrH_ms >= rALM11_ChillerTemp_Debounce_ms THEN
            IF NOT bALM11_ChillerTemp_H THEN
                bALM11_ChillerTemp_Ack := FALSE;
            END_IF;
            bALM11_ChillerTemp_H := TRUE;
        END_IF;
    ELSIF rLaserChillerTemp_degC <= (rALM11_ChillerTemp_H_Lim - rALM11_ChillerTemp_Deadband) THEN
        rALM11_ChillerTemp_TmrH_ms := 0.0;
        IF bALM11_ChillerTemp_Ack THEN
            bALM11_ChillerTemp_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rLaserChillerTemp_degC <= rALM11_ChillerTemp_L_Lim THEN
        rALM11_ChillerTemp_TmrL_ms := rALM11_ChillerTemp_TmrL_ms + rSampleTime_ms;
        IF rALM11_ChillerTemp_TmrL_ms >= rALM11_ChillerTemp_Debounce_ms THEN
            IF NOT bALM11_ChillerTemp_L THEN
                bALM11_ChillerTemp_Ack := FALSE;
            END_IF;
            bALM11_ChillerTemp_L := TRUE;
        END_IF;
    ELSIF rLaserChillerTemp_degC >= (rALM11_ChillerTemp_L_Lim + rALM11_ChillerTemp_Deadband) THEN
        rALM11_ChillerTemp_TmrL_ms := 0.0;
        IF bALM11_ChillerTemp_Ack THEN
            bALM11_ChillerTemp_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rLaserChillerTemp_degC <= rALM11_ChillerTemp_LL_Lim THEN
        rALM11_ChillerTemp_TmrLL_ms := rALM11_ChillerTemp_TmrLL_ms + rSampleTime_ms;
        IF rALM11_ChillerTemp_TmrLL_ms >= rALM11_ChillerTemp_Debounce_ms THEN
            IF NOT bALM11_ChillerTemp_LL THEN
                bALM11_ChillerTemp_Ack := FALSE;
            END_IF;
            bALM11_ChillerTemp_LL := TRUE;
        END_IF;
    ELSIF rLaserChillerTemp_degC >= (rALM11_ChillerTemp_LL_Lim + rALM11_ChillerTemp_Deadband) THEN
        rALM11_ChillerTemp_TmrLL_ms := 0.0;
        IF bALM11_ChillerTemp_Ack THEN
            bALM11_ChillerTemp_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM11_ChillerTemp_TmrHH_ms := 0.0;
    rALM11_ChillerTemp_TmrH_ms  := 0.0;
    rALM11_ChillerTemp_TmrL_ms  := 0.0;
    rALM11_ChillerTemp_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM11_ChillerTemp_Shelved THEN
        bALM11_ChillerTemp_HH := FALSE;
        bALM11_ChillerTemp_H  := FALSE;
        bALM11_ChillerTemp_L  := FALSE;
        bALM11_ChillerTemp_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM11_ChillerTemp_Ack := TRUE;
END_IF;
IF bALM11_ChillerTemp_HH OR bALM11_ChillerTemp_LL THEN
    iALM11_ChillerTemp_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM11_ChillerTemp_H THEN
    iALM11_ChillerTemp_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM11_ChillerTemp_L THEN
    iALM11_ChillerTemp_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM11_ChillerTemp_Priority := 0;
END_IF;
IF (iALM11_ChillerTemp_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM11_ChillerTemp_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM11_ChillerTemp_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM12_TerminalGap — Busbar-to-Terminal Air Gap [um] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM12_TerminalGap_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState = 2)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rOCT_TerminalGap_um >= rALM12_TerminalGap_HH_Lim THEN
        rALM12_TerminalGap_TmrHH_ms := rALM12_TerminalGap_TmrHH_ms + rSampleTime_ms;
        IF rALM12_TerminalGap_TmrHH_ms >= rALM12_TerminalGap_Debounce_ms THEN
            IF NOT bALM12_TerminalGap_HH THEN
                bALM12_TerminalGap_Ack := FALSE;
            END_IF;
            bALM12_TerminalGap_HH := TRUE;
        END_IF;
    ELSIF rOCT_TerminalGap_um <= (rALM12_TerminalGap_HH_Lim - rALM12_TerminalGap_Deadband) THEN
        rALM12_TerminalGap_TmrHH_ms := 0.0;
        IF bALM12_TerminalGap_Ack THEN
            bALM12_TerminalGap_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rOCT_TerminalGap_um >= rALM12_TerminalGap_H_Lim THEN
        rALM12_TerminalGap_TmrH_ms := rALM12_TerminalGap_TmrH_ms + rSampleTime_ms;
        IF rALM12_TerminalGap_TmrH_ms >= rALM12_TerminalGap_Debounce_ms THEN
            IF NOT bALM12_TerminalGap_H THEN
                bALM12_TerminalGap_Ack := FALSE;
            END_IF;
            bALM12_TerminalGap_H := TRUE;
        END_IF;
    ELSIF rOCT_TerminalGap_um <= (rALM12_TerminalGap_H_Lim - rALM12_TerminalGap_Deadband) THEN
        rALM12_TerminalGap_TmrH_ms := 0.0;
        IF bALM12_TerminalGap_Ack THEN
            bALM12_TerminalGap_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rOCT_TerminalGap_um <= rALM12_TerminalGap_L_Lim THEN
        rALM12_TerminalGap_TmrL_ms := rALM12_TerminalGap_TmrL_ms + rSampleTime_ms;
        IF rALM12_TerminalGap_TmrL_ms >= rALM12_TerminalGap_Debounce_ms THEN
            IF NOT bALM12_TerminalGap_L THEN
                bALM12_TerminalGap_Ack := FALSE;
            END_IF;
            bALM12_TerminalGap_L := TRUE;
        END_IF;
    ELSIF rOCT_TerminalGap_um >= (rALM12_TerminalGap_L_Lim + rALM12_TerminalGap_Deadband) THEN
        rALM12_TerminalGap_TmrL_ms := 0.0;
        IF bALM12_TerminalGap_Ack THEN
            bALM12_TerminalGap_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rOCT_TerminalGap_um <= rALM12_TerminalGap_LL_Lim THEN
        rALM12_TerminalGap_TmrLL_ms := rALM12_TerminalGap_TmrLL_ms + rSampleTime_ms;
        IF rALM12_TerminalGap_TmrLL_ms >= rALM12_TerminalGap_Debounce_ms THEN
            IF NOT bALM12_TerminalGap_LL THEN
                bALM12_TerminalGap_Ack := FALSE;
            END_IF;
            bALM12_TerminalGap_LL := TRUE;
        END_IF;
    ELSIF rOCT_TerminalGap_um >= (rALM12_TerminalGap_LL_Lim + rALM12_TerminalGap_Deadband) THEN
        rALM12_TerminalGap_TmrLL_ms := 0.0;
        IF bALM12_TerminalGap_Ack THEN
            bALM12_TerminalGap_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM12_TerminalGap_TmrHH_ms := 0.0;
    rALM12_TerminalGap_TmrH_ms  := 0.0;
    rALM12_TerminalGap_TmrL_ms  := 0.0;
    rALM12_TerminalGap_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM12_TerminalGap_Shelved THEN
        bALM12_TerminalGap_HH := FALSE;
        bALM12_TerminalGap_H  := FALSE;
        bALM12_TerminalGap_L  := FALSE;
        bALM12_TerminalGap_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM12_TerminalGap_Ack := TRUE;
END_IF;
IF bALM12_TerminalGap_HH OR bALM12_TerminalGap_LL THEN
    iALM12_TerminalGap_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM12_TerminalGap_H THEN
    iALM12_TerminalGap_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM12_TerminalGap_L THEN
    iALM12_TerminalGap_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM12_TerminalGap_Priority := 0;
END_IF;
IF (iALM12_TerminalGap_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM12_TerminalGap_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM12_TerminalGap_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM13_PlasmaVolt — Plasma Plume UV/Vis Photodiode [V] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM13_PlasmaVolt_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState = 5)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rPyro_PlasmaEmission_V >= rALM13_PlasmaVolt_HH_Lim THEN
        rALM13_PlasmaVolt_TmrHH_ms := rALM13_PlasmaVolt_TmrHH_ms + rSampleTime_ms;
        IF rALM13_PlasmaVolt_TmrHH_ms >= rALM13_PlasmaVolt_Debounce_ms THEN
            IF NOT bALM13_PlasmaVolt_HH THEN
                bALM13_PlasmaVolt_Ack := FALSE;
            END_IF;
            bALM13_PlasmaVolt_HH := TRUE;
        END_IF;
    ELSIF rPyro_PlasmaEmission_V <= (rALM13_PlasmaVolt_HH_Lim - rALM13_PlasmaVolt_Deadband) THEN
        rALM13_PlasmaVolt_TmrHH_ms := 0.0;
        IF bALM13_PlasmaVolt_Ack THEN
            bALM13_PlasmaVolt_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rPyro_PlasmaEmission_V >= rALM13_PlasmaVolt_H_Lim THEN
        rALM13_PlasmaVolt_TmrH_ms := rALM13_PlasmaVolt_TmrH_ms + rSampleTime_ms;
        IF rALM13_PlasmaVolt_TmrH_ms >= rALM13_PlasmaVolt_Debounce_ms THEN
            IF NOT bALM13_PlasmaVolt_H THEN
                bALM13_PlasmaVolt_Ack := FALSE;
            END_IF;
            bALM13_PlasmaVolt_H := TRUE;
        END_IF;
    ELSIF rPyro_PlasmaEmission_V <= (rALM13_PlasmaVolt_H_Lim - rALM13_PlasmaVolt_Deadband) THEN
        rALM13_PlasmaVolt_TmrH_ms := 0.0;
        IF bALM13_PlasmaVolt_Ack THEN
            bALM13_PlasmaVolt_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rPyro_PlasmaEmission_V <= rALM13_PlasmaVolt_L_Lim THEN
        rALM13_PlasmaVolt_TmrL_ms := rALM13_PlasmaVolt_TmrL_ms + rSampleTime_ms;
        IF rALM13_PlasmaVolt_TmrL_ms >= rALM13_PlasmaVolt_Debounce_ms THEN
            IF NOT bALM13_PlasmaVolt_L THEN
                bALM13_PlasmaVolt_Ack := FALSE;
            END_IF;
            bALM13_PlasmaVolt_L := TRUE;
        END_IF;
    ELSIF rPyro_PlasmaEmission_V >= (rALM13_PlasmaVolt_L_Lim + rALM13_PlasmaVolt_Deadband) THEN
        rALM13_PlasmaVolt_TmrL_ms := 0.0;
        IF bALM13_PlasmaVolt_Ack THEN
            bALM13_PlasmaVolt_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rPyro_PlasmaEmission_V <= rALM13_PlasmaVolt_LL_Lim THEN
        rALM13_PlasmaVolt_TmrLL_ms := rALM13_PlasmaVolt_TmrLL_ms + rSampleTime_ms;
        IF rALM13_PlasmaVolt_TmrLL_ms >= rALM13_PlasmaVolt_Debounce_ms THEN
            IF NOT bALM13_PlasmaVolt_LL THEN
                bALM13_PlasmaVolt_Ack := FALSE;
            END_IF;
            bALM13_PlasmaVolt_LL := TRUE;
        END_IF;
    ELSIF rPyro_PlasmaEmission_V >= (rALM13_PlasmaVolt_LL_Lim + rALM13_PlasmaVolt_Deadband) THEN
        rALM13_PlasmaVolt_TmrLL_ms := 0.0;
        IF bALM13_PlasmaVolt_Ack THEN
            bALM13_PlasmaVolt_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM13_PlasmaVolt_TmrHH_ms := 0.0;
    rALM13_PlasmaVolt_TmrH_ms  := 0.0;
    rALM13_PlasmaVolt_TmrL_ms  := 0.0;
    rALM13_PlasmaVolt_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM13_PlasmaVolt_Shelved THEN
        bALM13_PlasmaVolt_HH := FALSE;
        bALM13_PlasmaVolt_H  := FALSE;
        bALM13_PlasmaVolt_L  := FALSE;
        bALM13_PlasmaVolt_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM13_PlasmaVolt_Ack := TRUE;
END_IF;
IF bALM13_PlasmaVolt_HH OR bALM13_PlasmaVolt_LL THEN
    iALM13_PlasmaVolt_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM13_PlasmaVolt_H THEN
    iALM13_PlasmaVolt_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM13_PlasmaVolt_L THEN
    iALM13_PlasmaVolt_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM13_PlasmaVolt_Priority := 0;
END_IF;
IF (iALM13_PlasmaVolt_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM13_PlasmaVolt_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM13_PlasmaVolt_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM14_SpatterRate — High-Speed Spatter Ejection Rate [Hz] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM14_SpatterRate_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState = 5)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rPyro_SpatterEvents_Hz >= rALM14_SpatterRate_HH_Lim THEN
        rALM14_SpatterRate_TmrHH_ms := rALM14_SpatterRate_TmrHH_ms + rSampleTime_ms;
        IF rALM14_SpatterRate_TmrHH_ms >= rALM14_SpatterRate_Debounce_ms THEN
            IF NOT bALM14_SpatterRate_HH THEN
                bALM14_SpatterRate_Ack := FALSE;
            END_IF;
            bALM14_SpatterRate_HH := TRUE;
        END_IF;
    ELSIF rPyro_SpatterEvents_Hz <= (rALM14_SpatterRate_HH_Lim - rALM14_SpatterRate_Deadband) THEN
        rALM14_SpatterRate_TmrHH_ms := 0.0;
        IF bALM14_SpatterRate_Ack THEN
            bALM14_SpatterRate_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rPyro_SpatterEvents_Hz >= rALM14_SpatterRate_H_Lim THEN
        rALM14_SpatterRate_TmrH_ms := rALM14_SpatterRate_TmrH_ms + rSampleTime_ms;
        IF rALM14_SpatterRate_TmrH_ms >= rALM14_SpatterRate_Debounce_ms THEN
            IF NOT bALM14_SpatterRate_H THEN
                bALM14_SpatterRate_Ack := FALSE;
            END_IF;
            bALM14_SpatterRate_H := TRUE;
        END_IF;
    ELSIF rPyro_SpatterEvents_Hz <= (rALM14_SpatterRate_H_Lim - rALM14_SpatterRate_Deadband) THEN
        rALM14_SpatterRate_TmrH_ms := 0.0;
        IF bALM14_SpatterRate_Ack THEN
            bALM14_SpatterRate_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rPyro_SpatterEvents_Hz <= rALM14_SpatterRate_L_Lim THEN
        rALM14_SpatterRate_TmrL_ms := rALM14_SpatterRate_TmrL_ms + rSampleTime_ms;
        IF rALM14_SpatterRate_TmrL_ms >= rALM14_SpatterRate_Debounce_ms THEN
            IF NOT bALM14_SpatterRate_L THEN
                bALM14_SpatterRate_Ack := FALSE;
            END_IF;
            bALM14_SpatterRate_L := TRUE;
        END_IF;
    ELSIF rPyro_SpatterEvents_Hz >= (rALM14_SpatterRate_L_Lim + rALM14_SpatterRate_Deadband) THEN
        rALM14_SpatterRate_TmrL_ms := 0.0;
        IF bALM14_SpatterRate_Ack THEN
            bALM14_SpatterRate_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rPyro_SpatterEvents_Hz <= rALM14_SpatterRate_LL_Lim THEN
        rALM14_SpatterRate_TmrLL_ms := rALM14_SpatterRate_TmrLL_ms + rSampleTime_ms;
        IF rALM14_SpatterRate_TmrLL_ms >= rALM14_SpatterRate_Debounce_ms THEN
            IF NOT bALM14_SpatterRate_LL THEN
                bALM14_SpatterRate_Ack := FALSE;
            END_IF;
            bALM14_SpatterRate_LL := TRUE;
        END_IF;
    ELSIF rPyro_SpatterEvents_Hz >= (rALM14_SpatterRate_LL_Lim + rALM14_SpatterRate_Deadband) THEN
        rALM14_SpatterRate_TmrLL_ms := 0.0;
        IF bALM14_SpatterRate_Ack THEN
            bALM14_SpatterRate_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM14_SpatterRate_TmrHH_ms := 0.0;
    rALM14_SpatterRate_TmrH_ms  := 0.0;
    rALM14_SpatterRate_TmrL_ms  := 0.0;
    rALM14_SpatterRate_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM14_SpatterRate_Shelved THEN
        bALM14_SpatterRate_HH := FALSE;
        bALM14_SpatterRate_H  := FALSE;
        bALM14_SpatterRate_L  := FALSE;
        bALM14_SpatterRate_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM14_SpatterRate_Ack := TRUE;
END_IF;
IF bALM14_SpatterRate_HH OR bALM14_SpatterRate_LL THEN
    iALM14_SpatterRate_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM14_SpatterRate_H THEN
    iALM14_SpatterRate_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM14_SpatterRate_L THEN
    iALM14_SpatterRate_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM14_SpatterRate_Priority := 0;
END_IF;
IF (iALM14_SpatterRate_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM14_SpatterRate_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM14_SpatterRate_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM15_ShieldFlow — Coaxial Shielding Gas Flow Rate [L/min] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM15_ShieldFlow_Shelved) AND ((iFSM_State = 6) AND (iFSM_ExecSubState >= 3)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rShieldGas_FlowFb_Lmin >= rALM15_ShieldFlow_HH_Lim THEN
        rALM15_ShieldFlow_TmrHH_ms := rALM15_ShieldFlow_TmrHH_ms + rSampleTime_ms;
        IF rALM15_ShieldFlow_TmrHH_ms >= rALM15_ShieldFlow_Debounce_ms THEN
            IF NOT bALM15_ShieldFlow_HH THEN
                bALM15_ShieldFlow_Ack := FALSE;
            END_IF;
            bALM15_ShieldFlow_HH := TRUE;
        END_IF;
    ELSIF rShieldGas_FlowFb_Lmin <= (rALM15_ShieldFlow_HH_Lim - rALM15_ShieldFlow_Deadband) THEN
        rALM15_ShieldFlow_TmrHH_ms := 0.0;
        IF bALM15_ShieldFlow_Ack THEN
            bALM15_ShieldFlow_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rShieldGas_FlowFb_Lmin >= rALM15_ShieldFlow_H_Lim THEN
        rALM15_ShieldFlow_TmrH_ms := rALM15_ShieldFlow_TmrH_ms + rSampleTime_ms;
        IF rALM15_ShieldFlow_TmrH_ms >= rALM15_ShieldFlow_Debounce_ms THEN
            IF NOT bALM15_ShieldFlow_H THEN
                bALM15_ShieldFlow_Ack := FALSE;
            END_IF;
            bALM15_ShieldFlow_H := TRUE;
        END_IF;
    ELSIF rShieldGas_FlowFb_Lmin <= (rALM15_ShieldFlow_H_Lim - rALM15_ShieldFlow_Deadband) THEN
        rALM15_ShieldFlow_TmrH_ms := 0.0;
        IF bALM15_ShieldFlow_Ack THEN
            bALM15_ShieldFlow_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rShieldGas_FlowFb_Lmin <= rALM15_ShieldFlow_L_Lim THEN
        rALM15_ShieldFlow_TmrL_ms := rALM15_ShieldFlow_TmrL_ms + rSampleTime_ms;
        IF rALM15_ShieldFlow_TmrL_ms >= rALM15_ShieldFlow_Debounce_ms THEN
            IF NOT bALM15_ShieldFlow_L THEN
                bALM15_ShieldFlow_Ack := FALSE;
            END_IF;
            bALM15_ShieldFlow_L := TRUE;
        END_IF;
    ELSIF rShieldGas_FlowFb_Lmin >= (rALM15_ShieldFlow_L_Lim + rALM15_ShieldFlow_Deadband) THEN
        rALM15_ShieldFlow_TmrL_ms := 0.0;
        IF bALM15_ShieldFlow_Ack THEN
            bALM15_ShieldFlow_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rShieldGas_FlowFb_Lmin <= rALM15_ShieldFlow_LL_Lim THEN
        rALM15_ShieldFlow_TmrLL_ms := rALM15_ShieldFlow_TmrLL_ms + rSampleTime_ms;
        IF rALM15_ShieldFlow_TmrLL_ms >= rALM15_ShieldFlow_Debounce_ms THEN
            IF NOT bALM15_ShieldFlow_LL THEN
                bALM15_ShieldFlow_Ack := FALSE;
            END_IF;
            bALM15_ShieldFlow_LL := TRUE;
        END_IF;
    ELSIF rShieldGas_FlowFb_Lmin >= (rALM15_ShieldFlow_LL_Lim + rALM15_ShieldFlow_Deadband) THEN
        rALM15_ShieldFlow_TmrLL_ms := 0.0;
        IF bALM15_ShieldFlow_Ack THEN
            bALM15_ShieldFlow_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM15_ShieldFlow_TmrHH_ms := 0.0;
    rALM15_ShieldFlow_TmrH_ms  := 0.0;
    rALM15_ShieldFlow_TmrL_ms  := 0.0;
    rALM15_ShieldFlow_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM15_ShieldFlow_Shelved THEN
        bALM15_ShieldFlow_HH := FALSE;
        bALM15_ShieldFlow_H  := FALSE;
        bALM15_ShieldFlow_L  := FALSE;
        bALM15_ShieldFlow_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM15_ShieldFlow_Ack := TRUE;
END_IF;
IF bALM15_ShieldFlow_HH OR bALM15_ShieldFlow_LL THEN
    iALM15_ShieldFlow_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM15_ShieldFlow_H THEN
    iALM15_ShieldFlow_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM15_ShieldFlow_L THEN
    iALM15_ShieldFlow_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM15_ShieldFlow_Priority := 0;
END_IF;
IF (iALM15_ShieldFlow_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM15_ShieldFlow_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM15_ShieldFlow_Priority;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM BLOCK: ALM16_FumeExtractDP — HEPA Laser Plume Extraction dP [Pa] *)
(* ---------------------------------------------------------------------------- *)
IF (NOT bALM16_FumeExtractDP_Shelved) AND ((iFSM_State = 6) OR (iFSM_State = 3)) THEN
    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)
    IF rSafe_FumeExtract_dP_Pa >= rALM16_FumeExtractDP_HH_Lim THEN
        rALM16_FumeExtractDP_TmrHH_ms := rALM16_FumeExtractDP_TmrHH_ms + rSampleTime_ms;
        IF rALM16_FumeExtractDP_TmrHH_ms >= rALM16_FumeExtractDP_Debounce_ms THEN
            IF NOT bALM16_FumeExtractDP_HH THEN
                bALM16_FumeExtractDP_Ack := FALSE;
            END_IF;
            bALM16_FumeExtractDP_HH := TRUE;
        END_IF;
    ELSIF rSafe_FumeExtract_dP_Pa <= (rALM16_FumeExtractDP_HH_Lim - rALM16_FumeExtractDP_Deadband) THEN
        rALM16_FumeExtractDP_TmrHH_ms := 0.0;
        IF bALM16_FumeExtractDP_Ack THEN
            bALM16_FumeExtractDP_HH := FALSE;
        END_IF;
    END_IF;

    (* High (H) Priority 2 Trip & Deadband Hysteresis *)
    IF rSafe_FumeExtract_dP_Pa >= rALM16_FumeExtractDP_H_Lim THEN
        rALM16_FumeExtractDP_TmrH_ms := rALM16_FumeExtractDP_TmrH_ms + rSampleTime_ms;
        IF rALM16_FumeExtractDP_TmrH_ms >= rALM16_FumeExtractDP_Debounce_ms THEN
            IF NOT bALM16_FumeExtractDP_H THEN
                bALM16_FumeExtractDP_Ack := FALSE;
            END_IF;
            bALM16_FumeExtractDP_H := TRUE;
        END_IF;
    ELSIF rSafe_FumeExtract_dP_Pa <= (rALM16_FumeExtractDP_H_Lim - rALM16_FumeExtractDP_Deadband) THEN
        rALM16_FumeExtractDP_TmrH_ms := 0.0;
        IF bALM16_FumeExtractDP_Ack THEN
            bALM16_FumeExtractDP_H := FALSE;
        END_IF;
    END_IF;

    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)
    IF rSafe_FumeExtract_dP_Pa <= rALM16_FumeExtractDP_L_Lim THEN
        rALM16_FumeExtractDP_TmrL_ms := rALM16_FumeExtractDP_TmrL_ms + rSampleTime_ms;
        IF rALM16_FumeExtractDP_TmrL_ms >= rALM16_FumeExtractDP_Debounce_ms THEN
            IF NOT bALM16_FumeExtractDP_L THEN
                bALM16_FumeExtractDP_Ack := FALSE;
            END_IF;
            bALM16_FumeExtractDP_L := TRUE;
        END_IF;
    ELSIF rSafe_FumeExtract_dP_Pa >= (rALM16_FumeExtractDP_L_Lim + rALM16_FumeExtractDP_Deadband) THEN
        rALM16_FumeExtractDP_TmrL_ms := 0.0;
        IF bALM16_FumeExtractDP_Ack THEN
            bALM16_FumeExtractDP_L := FALSE;
        END_IF;
    END_IF;

    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)
    IF rSafe_FumeExtract_dP_Pa <= rALM16_FumeExtractDP_LL_Lim THEN
        rALM16_FumeExtractDP_TmrLL_ms := rALM16_FumeExtractDP_TmrLL_ms + rSampleTime_ms;
        IF rALM16_FumeExtractDP_TmrLL_ms >= rALM16_FumeExtractDP_Debounce_ms THEN
            IF NOT bALM16_FumeExtractDP_LL THEN
                bALM16_FumeExtractDP_Ack := FALSE;
            END_IF;
            bALM16_FumeExtractDP_LL := TRUE;
        END_IF;
    ELSIF rSafe_FumeExtract_dP_Pa >= (rALM16_FumeExtractDP_LL_Lim + rALM16_FumeExtractDP_Deadband) THEN
        rALM16_FumeExtractDP_TmrLL_ms := 0.0;
        IF bALM16_FumeExtractDP_Ack THEN
            bALM16_FumeExtractDP_LL := FALSE;
        END_IF;
    END_IF;
ELSE
    rALM16_FumeExtractDP_TmrHH_ms := 0.0;
    rALM16_FumeExtractDP_TmrH_ms  := 0.0;
    rALM16_FumeExtractDP_TmrL_ms  := 0.0;
    rALM16_FumeExtractDP_TmrLL_ms := 0.0;
    IF bCmdAlarmAck OR bALM16_FumeExtractDP_Shelved THEN
        bALM16_FumeExtractDP_HH := FALSE;
        bALM16_FumeExtractDP_H  := FALSE;
        bALM16_FumeExtractDP_L  := FALSE;
        bALM16_FumeExtractDP_LL := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Priority Escalation Calculation *)
IF bCmdAlarmAck THEN
    bALM16_FumeExtractDP_Ack := TRUE;
END_IF;
IF bALM16_FumeExtractDP_HH OR bALM16_FumeExtractDP_LL THEN
    iALM16_FumeExtractDP_Priority := 1; (* Priority 1: Critical / Emergency *)
    bAlarmActiveCritical := TRUE;
    bAlarmActiveAny := TRUE;
ELSIF bALM16_FumeExtractDP_H THEN
    iALM16_FumeExtractDP_Priority := 2; (* Priority 2: High Process Deviation *)
    bAlarmActiveAny := TRUE;
ELSIF bALM16_FumeExtractDP_L THEN
    iALM16_FumeExtractDP_Priority := 3; (* Priority 3: Medium Warning *)
    bAlarmActiveAny := TRUE;
ELSE
    iALM16_FumeExtractDP_Priority := 0;
END_IF;
IF (iALM16_FumeExtractDP_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (iALM16_FumeExtractDP_Priority < iHighestAlarmPriority)) THEN
    iHighestAlarmPriority := iALM16_FumeExtractDP_Priority;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e      *)
(*          DUAL-CHANNEL CROSS-MONITORING, EDM & BEAM SHUTTER INTERLOCKS      *)
(* ============================================================================ *)

(* Step 6.1: Dual-Channel Emergency Stop Cross-Monitoring (Max 20 ms Skew) *)
IF (NOT bSafe_EStopChA) OR (NOT bSafe_EStopChB) THEN
    IF bSafe_EStopChA <> bSafe_EStopChB THEN
        rSafe_EStopDiscrep_ms := rSafe_EStopDiscrep_ms + rSampleTime_ms;
        IF rSafe_EStopDiscrep_ms >= 20.0 THEN
            bSafe_EStopFault := TRUE;
        END_IF;
    ELSE
        bSafe_EStopFault := TRUE; (* Both channels opened -> Immediate E-Stop Trip *)
        rSafe_EStopDiscrep_ms := 0.0;
    END_IF;
ELSE
    rSafe_EStopDiscrep_ms := 0.0;
    IF bSafe_SafetyRelayResetPulse AND bCmdClear THEN
        bSafe_EStopFault := FALSE;
    END_IF;
END_IF;

(* Step 6.2: Laser-Tight Enclosure Door OSSD Dual-Channel Interlock (Max 25 ms Skew) *)
IF (NOT bSafe_EnclosureDoorChA) OR (NOT bSafe_EnclosureDoorChB) OR (NOT bSafe_PerimeterLightCurtain) THEN
    IF bSafe_EnclosureDoorChA <> bSafe_EnclosureDoorChB THEN
        rSafe_DoorDiscrep_ms := rSafe_DoorDiscrep_ms + rSampleTime_ms;
        IF rSafe_DoorDiscrep_ms >= 25.0 THEN
            bSafe_DoorFault := TRUE;
        END_IF;
    ELSE
        bSafe_DoorFault := TRUE;
        rSafe_DoorDiscrep_ms := 0.0;
    END_IF;
ELSE
    rSafe_DoorDiscrep_ms := 0.0;
    IF bSafe_SafetyRelayResetPulse AND (bCmdClear OR bCmdReset) THEN
        bSafe_DoorFault := FALSE;
    END_IF;
END_IF;

(* Step 6.3: Mechanical Laser Safety Beam Shutter Dual-Channel Feedback Check *)
IF bSafe_ShutterClosedFbChA <> bSafe_ShutterClosedFbChB THEN
    rSafe_ShutterDiscrep_ms := rSafe_ShutterDiscrep_ms + rSampleTime_ms;
    IF rSafe_ShutterDiscrep_ms >= 40.0 THEN
        bSafe_ShutterFault := TRUE;
    END_IF;
ELSIF bCmdSafetyShutterOpen AND bSafe_ShutterClosedFbChA AND bSafe_ShutterClosedFbChB THEN
    rSafe_ShutterDiscrep_ms := rSafe_ShutterDiscrep_ms + rSampleTime_ms;
    IF rSafe_ShutterDiscrep_ms >= 150.0 THEN
        bSafe_ShutterFault := TRUE; (* Shutter failed to open on command *)
    END_IF;
ELSIF (NOT bCmdSafetyShutterOpen) AND (NOT bSafe_ShutterClosedFbChA) AND (NOT bSafe_ShutterClosedFbChB) THEN
    rSafe_ShutterDiscrep_ms := rSafe_ShutterDiscrep_ms + rSampleTime_ms;
    IF rSafe_ShutterDiscrep_ms >= 120.0 THEN
        bSafe_ShutterFault := TRUE; (* Shutter stuck open -> Cat 4 Fault *)
    END_IF;
ELSE
    rSafe_ShutterDiscrep_ms := 0.0;
    IF bSafe_SafetyRelayResetPulse AND bCmdClear THEN
        bSafe_ShutterFault := FALSE;
    END_IF;
END_IF;

(* Step 6.4: Redundant Laser HV Contactor External Device Monitoring (EDM) *)
IF (bSafeContactorEnableOut AND (bSafe_ContactorEDM_ChA OR bSafe_ContactorEDM_ChB))
   OR ((NOT bSafeContactorEnableOut) AND ((NOT bSafe_ContactorEDM_ChA) OR (NOT bSafe_ContactorEDM_ChB))) THEN
    rSafe_ContactorEDM_Tmr_ms := rSafe_ContactorEDM_Tmr_ms + rSampleTime_ms;
    IF rSafe_ContactorEDM_Tmr_ms >= 50.0 THEN
        bSafe_EDMFault := TRUE; (* Welded contactor or coil open-circuit detected *)
    END_IF;
ELSE
    rSafe_ContactorEDM_Tmr_ms := 0.0;
    IF bSafe_SafetyRelayResetPulse AND bCmdClear THEN
        bSafe_EDMFault := FALSE;
    END_IF;
END_IF;

(* Step 6.5: HEPA Plume Extraction & Optical Chiller Thermal Interlocks *)
IF bLaserEmissionActive AND (rSafe_FumeExtract_dP_Pa < 420.0) THEN
    bSafe_FumeFault := TRUE;
ELSIF (rSafe_FumeExtract_dP_Pa >= 680.0) AND (bCmdClear OR bCmdReset) THEN
    bSafe_FumeFault := FALSE;
END_IF;

IF (rLaserChillerFlow_Lmin < 22.0) OR (rLaserChillerTemp_degC > 32.0) OR (rLaserCollimatorTemp_degC > 65.0) THEN
    bSafe_ChillerFault := TRUE;
ELSIF (rLaserChillerFlow_Lmin >= 28.0) AND (rLaserChillerTemp_degC <= 27.0) AND (rLaserCollimatorTemp_degC <= 52.0) AND (bCmdClear OR bCmdReset) THEN
    bSafe_ChillerFault := FALSE;
END_IF;

(* Step 6.6: Aggregate Cat 4 PL e Safety Permit & Hardwired Contactor Output *)
IF bSafe_EStopFault OR bSafe_DoorFault OR bSafe_ShutterFault OR bSafe_EDMFault OR bSafe_FumeFault OR bSafe_ChillerFault THEN
    bSafe_TripLatch := TRUE;
    bSafetyInterlockHealthy := FALSE;
    bSafeContactorEnableOut := FALSE;
    bCmdLaserEmissionEnable := FALSE;
    bCmdSafetyShutterOpen := FALSE;
    rCmdLaserCorePower_kW := 0.0;
    rCmdLaserRingPower_kW := 0.0;
    rSafe_StopCat1Ramp_ms := rSafe_StopCat1Ramp_ms + rSampleTime_ms;
ELSE
    IF bSafe_SafetyRelayResetPulse AND bCmdClear THEN
        bSafe_TripLatch := FALSE;
    END_IF;
    IF NOT bSafe_TripLatch THEN
        bSafetyInterlockHealthy := TRUE;
        bSafeContactorEnableOut := TRUE;
        rSafe_StopCat1Ramp_ms := 0.0;
    ELSE
        bSafetyInterlockHealthy := FALSE;
        bSafeContactorEnableOut := FALSE;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & SPC ENGINE    *)
(* ============================================================================ *)

(* Step 7.1: Rolling 50-Pack Statistical Process Control (SPC Cp / Cpk) Engine *)
IF bFSM_PackCompleteLatch AND (NOT bPrevPackComplete) THEN
    IF iTargetCellTabCount > 0 THEN
        arSPC_DepthHistory_um[iSPC_WriteIdx] := rFSM_PackMeanDepthAccum_um / INT_TO_REAL(iTargetCellTabCount);
        arSPC_ForceHistory_kN[iSPC_WriteIdx] := rFSM_PackMeanForceAccum_kN / INT_TO_REAL(iTargetCellTabCount);
    ELSE
        arSPC_DepthHistory_um[iSPC_WriteIdx] := rX_State_1;
        arSPC_ForceHistory_kN[iSPC_WriteIdx] := rTMR1_ValOut;
    END_IF;
    arSPC_EnergyHistory_J[iSPC_WriteIdx] := rTotalSeamEnergy_J;
    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN
        iSPC_WriteIdx := 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

    (* Compute Exact 50-Pack Mean mu and Standard Deviation sigma *)
    rTempAccumA := 0.0;
    rTempAccumB := 0.0;
    FOR iLoopIdx := 1 TO 50 DO
        rTempAccumA := rTempAccumA + arSPC_DepthHistory_um[iLoopIdx];
        rTempAccumB := rTempAccumB + arSPC_ForceHistory_kN[iLoopIdx];
    END_FOR;
    rSPC_DepthMean_um := rTempAccumA / 50.0;
    rSPC_ForceMean_kN := rTempAccumB / 50.0;

    rTempSumSqA := 0.0;
    rTempSumSqB := 0.0;
    FOR iLoopIdx := 1 TO 50 DO
        rTempSumSqA := rTempSumSqA + ((arSPC_DepthHistory_um[iLoopIdx] - rSPC_DepthMean_um) * (arSPC_DepthHistory_um[iLoopIdx] - rSPC_DepthMean_um));
        rTempSumSqB := rTempSumSqB + ((arSPC_ForceHistory_kN[iLoopIdx] - rSPC_ForceMean_kN) * (arSPC_ForceHistory_kN[iLoopIdx] - rSPC_ForceMean_kN));
    END_FOR;
    rSPC_DepthStdDev_um := MAX(1.0, SQRT(rTempSumSqA / 49.0));
    rSPC_ForceStdDev_kN := MAX(0.005, SQRT(rTempSumSqB / 49.0));

    (* Compute Process Capability Index Cpk = min((USL-mu)/(3*sigma), (mu-LSL)/(3*sigma)) *)
    rSPC_Depth_Cpk := MIN((rSPC_DepthUSL_um - rSPC_DepthMean_um) / (3.0 * rSPC_DepthStdDev_um),
                          (rSPC_DepthMean_um - rSPC_DepthLSL_um) / (3.0 * rSPC_DepthStdDev_um));
    rSPC_ClampForce_Cpk := MIN((rSPC_ForceUSL_kN - rSPC_ForceMean_kN) / (3.0 * rSPC_ForceStdDev_kN),
                               (rSPC_ForceMean_kN - rSPC_ForceLSL_kN) / (3.0 * rSPC_ForceStdDev_kN));
END_IF;
bPrevPackComplete := bFSM_PackCompleteLatch;

(* Step 7.2: 32-Bit Bit-Packed Status Register 0 (PackML, Laser, Galvo, Fixture) *)
dwStatusRegister0 := INT_TO_DWORD(iFSM_State) AND 16#0000001F;
dwStatusRegister0 := dwStatusRegister0 OR SHL(INT_TO_DWORD(iFSM_ExecSubState) AND 16#0000000F, 5);
dwStatusRegister0 := dwStatusRegister0 OR SHL(INT_TO_DWORD(iCurrentCellTabIdx) AND 16#0000003F, 9);
IF bLaserReady              THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00008000; END_IF;
IF bLaserEmissionActive     THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00010000; END_IF;
IF bCmdSafetyShutterOpen    THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00020000; END_IF;
IF bGalvo_ServoReady        THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00040000; END_IF;
IF bOCT_ScannerSynced       THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00080000; END_IF;
IF bPackFixturePresent      THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00100000; END_IF;
IF bPackBarcodeValid        THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00200000; END_IF;
IF bCmdClamp_EngageSolenoid THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00400000; END_IF;
IF bCmdDryRunMode           THEN dwStatusRegister0 := dwStatusRegister0 OR 16#00800000; END_IF;
IF bCmdManualMode           THEN dwStatusRegister0 := dwStatusRegister0 OR 16#01000000; END_IF;
IF bFSM_TabPassFlag         THEN dwStatusRegister0 := dwStatusRegister0 OR 16#02000000; END_IF;
IF bFSM_PackCompleteLatch   THEN dwStatusRegister0 := dwStatusRegister0 OR 16#04000000; END_IF;
IF bSafetyInterlockHealthy  THEN dwStatusRegister0 := dwStatusRegister0 OR 16#08000000; END_IF;
IF bSafeContactorEnableOut  THEN dwStatusRegister0 := dwStatusRegister0 OR 16#10000000; END_IF;
IF bAlarmActiveCritical     THEN dwStatusRegister0 := dwStatusRegister0 OR 16#20000000; END_IF;
IF bAlarmActiveAny          THEN dwStatusRegister0 := dwStatusRegister0 OR 16#40000000; END_IF;

(* Step 7.3: 32-Bit Bit-Packed Status Register 1 (TMR Modes & Channel Faults) *)
dwStatusRegister1 := INT_TO_DWORD(iTMR1_VoteMode) AND 16#00000003;
dwStatusRegister1 := dwStatusRegister1 OR SHL(INT_TO_DWORD(iTMR2_VoteMode) AND 16#00000003, 2);
dwStatusRegister1 := dwStatusRegister1 OR SHL(INT_TO_DWORD(iTMR3_VoteMode) AND 16#00000003, 4);
dwStatusRegister1 := dwStatusRegister1 OR SHL(INT_TO_DWORD(iTMR4_VoteMode) AND 16#00000003, 6);
IF bTMR1_FaultChA THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000100; END_IF;
IF bTMR1_FaultChB THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000200; END_IF;
IF bTMR1_FaultChC THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000400; END_IF;
IF bTMR2_FaultChA THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000800; END_IF;
IF bTMR2_FaultChB THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00001000; END_IF;
IF bTMR2_FaultChC THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00002000; END_IF;
IF bTMR3_FaultChA THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00004000; END_IF;
IF bTMR3_FaultChB THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00008000; END_IF;
IF bTMR3_FaultChC THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00010000; END_IF;
IF bTMR4_FaultChA THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00020000; END_IF;
IF bTMR4_FaultChB THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00040000; END_IF;
IF bTMR4_FaultChC THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00080000; END_IF;

(* Step 7.4: 32-Bit ISA-18.2 Alarm Bitfields (Words 0 & 1) & Safety Diag Word *)
dwAlarmRegister0 := 16#00000000;
IF bALM01_KeyholeDepth_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 0); END_IF;
IF bALM01_KeyholeDepth_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 0); END_IF;
IF bALM01_KeyholeDepth_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 0); END_IF;
IF bALM01_KeyholeDepth_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 0); END_IF;
IF bALM02_MeltPoolTemp_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 4); END_IF;
IF bALM02_MeltPoolTemp_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 4); END_IF;
IF bALM02_MeltPoolTemp_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 4); END_IF;
IF bALM02_MeltPoolTemp_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 4); END_IF;
IF bALM03_ClampForce_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 8); END_IF;
IF bALM03_ClampForce_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 8); END_IF;
IF bALM03_ClampForce_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 8); END_IF;
IF bALM03_ClampForce_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 8); END_IF;
IF bALM04_ClampPress_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 12); END_IF;
IF bALM04_ClampPress_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 12); END_IF;
IF bALM04_ClampPress_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 12); END_IF;
IF bALM04_ClampPress_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 12); END_IF;
IF bALM05_CorePower_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 16); END_IF;
IF bALM05_CorePower_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 16); END_IF;
IF bALM05_CorePower_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 16); END_IF;
IF bALM05_CorePower_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 16); END_IF;
IF bALM06_RingPower_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 20); END_IF;
IF bALM06_RingPower_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 20); END_IF;
IF bALM06_RingPower_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 20); END_IF;
IF bALM06_RingPower_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 20); END_IF;
IF bALM07_BackRefl_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 24); END_IF;
IF bALM07_BackRefl_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 24); END_IF;
IF bALM07_BackRefl_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 24); END_IF;
IF bALM07_BackRefl_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 24); END_IF;
IF bALM08_CoverGlassT_HH THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000001, 28); END_IF;
IF bALM08_CoverGlassT_H  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000002, 28); END_IF;
IF bALM08_CoverGlassT_L  THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000004, 28); END_IF;
IF bALM08_CoverGlassT_LL THEN dwAlarmRegister0 := dwAlarmRegister0 OR SHL(16#00000008, 28); END_IF;

dwAlarmRegister1 := 16#00000000;
IF bALM09_CoverScatter_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 0); END_IF;
IF bALM09_CoverScatter_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 0); END_IF;
IF bALM09_CoverScatter_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 0); END_IF;
IF bALM09_CoverScatter_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 0); END_IF;
IF bALM10_ChillerFlow_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 4); END_IF;
IF bALM10_ChillerFlow_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 4); END_IF;
IF bALM10_ChillerFlow_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 4); END_IF;
IF bALM10_ChillerFlow_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 4); END_IF;
IF bALM11_ChillerTemp_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 8); END_IF;
IF bALM11_ChillerTemp_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 8); END_IF;
IF bALM11_ChillerTemp_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 8); END_IF;
IF bALM11_ChillerTemp_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 8); END_IF;
IF bALM12_TerminalGap_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 12); END_IF;
IF bALM12_TerminalGap_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 12); END_IF;
IF bALM12_TerminalGap_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 12); END_IF;
IF bALM12_TerminalGap_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 12); END_IF;
IF bALM13_PlasmaVolt_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 16); END_IF;
IF bALM13_PlasmaVolt_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 16); END_IF;
IF bALM13_PlasmaVolt_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 16); END_IF;
IF bALM13_PlasmaVolt_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 16); END_IF;
IF bALM14_SpatterRate_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 20); END_IF;
IF bALM14_SpatterRate_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 20); END_IF;
IF bALM14_SpatterRate_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 20); END_IF;
IF bALM14_SpatterRate_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 20); END_IF;
IF bALM15_ShieldFlow_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 24); END_IF;
IF bALM15_ShieldFlow_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 24); END_IF;
IF bALM15_ShieldFlow_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 24); END_IF;
IF bALM15_ShieldFlow_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 24); END_IF;
IF bALM16_FumeExtractDP_HH THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000001, 28); END_IF;
IF bALM16_FumeExtractDP_H  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000002, 28); END_IF;
IF bALM16_FumeExtractDP_L  THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000004, 28); END_IF;
IF bALM16_FumeExtractDP_LL THEN dwAlarmRegister1 := dwAlarmRegister1 OR SHL(16#00000008, 28); END_IF;

dwSafetyDiagRegister := 16#00000000;
IF bSafe_EStopFault           THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000001; END_IF;
IF bSafe_DoorFault            THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000002; END_IF;
IF bSafe_ShutterFault         THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000004; END_IF;
IF bSafe_EDMFault             THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000008; END_IF;
IF bSafe_FumeFault            THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000010; END_IF;
IF bSafe_ChillerFault         THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000020; END_IF;
IF bSafe_TripLatch            THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000040; END_IF;
IF bSafetyInterlockHealthy    THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000080; END_IF;
IF bSafe_EStopChA             THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000100; END_IF;
IF bSafe_EStopChB             THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000200; END_IF;
IF bSafe_EnclosureDoorChA     THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000400; END_IF;
IF bSafe_EnclosureDoorChB     THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00000800; END_IF;
IF bSafe_ShutterClosedFbChA   THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00001000; END_IF;
IF bSafe_ShutterClosedFbChB   THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00002000; END_IF;
IF bSafe_ContactorEDM_ChA     THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00004000; END_IF;
IF bSafe_ContactorEDM_ChB     THEN dwSafetyDiagRegister := dwSafetyDiagRegister OR 16#00008000; END_IF;

END_FUNCTION_BLOCK