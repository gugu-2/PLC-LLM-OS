FUNCTION_BLOCK FB_Semiconductor_WaferProber_PrecisionThermoChuck
(* ============================================================================ *)
(* LUMINA CYBER-PHYSICAL SYSTEMS ARCHIVE - SEMICONDUCTOR FRONT-END / PACKAGING  *)
(* Asset      : 300mm Automated Wafer Prober & Precision Peltier Thermo-Chuck  *)
(* Standard   : IEC 61131-3 Structured Text | ISA-TR88.00.02 | ANSI/ISA-18.2  *)
(* Safety     : ISO 13849-1 Category 4 PL e | ISO 14644-1 Class 1 Cleanroom    *)
(* Kinematics : 6-DOF Hexapod Stewart Platform (< 0.2 [um] Repeatability)      *)
(* Thermal    : -40.0 [deg C] to +150.0 [deg C] Multi-Zone Peltier TEC Control *)
(* Contact    : Piezo Multi-Axis Z-Overdrive Load Cells & Scrub Verification   *)
(* Vacuum     : 3-Zone Differential Pressure Chuck (100/200/300 [mm] Concentric)*)
(* Math Core  : 8x8 Discrete State-Space Observer + Unrolled N=8 MPC via PGD   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Execution Timing & Master Supervisory Commands --- *)
    bEnable                  : BOOL := FALSE;      (* Master PLC scan enable [bool] *)
    rScanTime_s              : LREAL := 0.002;     (* Deterministic PLC cycle time: 2.0 [ms] -> 0.002 [s] *)
    bCmdStart                : BOOL := FALSE;      (* PackML Start command from SECS/GEM Host [bool] *)
    bCmdStop                 : BOOL := FALSE;      (* PackML Controlled Stop command [bool] *)
    bCmdHold                 : BOOL := FALSE;      (* PackML Hold command [bool] *)
    bCmdUnhold               : BOOL := FALSE;      (* PackML Unhold command [bool] *)
    bCmdSuspend              : BOOL := FALSE;      (* PackML Suspend command (Tester Wait) [bool] *)
    bCmdUnsuspend            : BOOL := FALSE;      (* PackML Unsuspend command [bool] *)
    bCmdReset                : BOOL := FALSE;      (* PackML Reset / Fault Clear rising edge [bool] *)
    bCmdAbort                : BOOL := FALSE;      (* PackML Immediate Abort command [bool] *)
    bCmdClear                : BOOL := FALSE;      (* PackML Clear Aborted state command [bool] *)
    bSafetyResetPB           : BOOL := FALSE;      (* Cat 4 PL e Hardware Safety Reset pushbutton [bool] *)
    bAlarmAckAll             : BOOL := FALSE;      (* ISA-18.2 Global Operator Alarm Acknowledge [bool] *)
    bAlarmShelveThermal      : BOOL := FALSE;      (* ISA-18.2 Shelve low-temp alarms during ramp [bool] *)

    (* --- 6-DOF Hexapod Linear & Angular Optical Encoder Feedback --- *)
    rHexEncX_um              : LREAL := 0.0;       (* Hexapod X-stage sub-micron glass scale position [um] *)
    rHexEncY_um              : LREAL := 0.0;       (* Hexapod Y-stage sub-micron glass scale position [um] *)
    rHexEncZ_ChA_um          : LREAL := 0.0;       (* Hexapod Z-axis optical encoder Channel A [um] *)
    rHexEncZ_ChB_um          : LREAL := 0.0;       (* Hexapod Z-axis optical encoder Channel B [um] *)
    rHexEncZ_ChC_um          : LREAL := 0.0;       (* Hexapod Z-axis optical encoder Channel C [um] *)
    rHexEncRx_urad           : LREAL := 0.0;       (* Hexapod pitch Rx interferometric angle [urad] *)
    rHexEncRy_urad           : LREAL := 0.0;       (* Hexapod roll Ry interferometric angle [urad] *)
    rHexEncRz_urad           : LREAL := 0.0;       (* Hexapod yaw/theta Rz optical rotary encoder [urad] *)
    rStageVelX_mms           : LREAL := 0.0;       (* Hexapod X instantaneous linear velocity [mm/s] *)
    rStageVelY_mms           : LREAL := 0.0;       (* Hexapod Y instantaneous linear velocity [mm/s] *)
    rStageVelZ_mms           : LREAL := 0.0;       (* Hexapod Z instantaneous linear velocity [mm/s] *)

    (* --- Thermo-Chuck 2oo3 TMR RTD PT1000 & Chiller Coolant Feedback --- *)
    rChuckTempCore_ChA_degC  : LREAL := 25.0;      (* Chuck Zone-1 Core RTD Channel A [-40..+150 deg C] *)
    rChuckTempCore_ChB_degC  : LREAL := 25.0;      (* Chuck Zone-1 Core RTD Channel B [-40..+150 deg C] *)
    rChuckTempCore_ChC_degC  : LREAL := 25.0;      (* Chuck Zone-1 Core RTD Channel C [-40..+150 deg C] *)
    rChuckTempMid_degC       : LREAL := 25.0;      (* Chuck Zone-2 Mid-Ring RTD temperature [deg C] *)
    rChuckTempEdge_ChA_degC  : LREAL := 25.0;      (* Chuck Zone-3 Outer Guard RTD Channel A [deg C] *)
    rChuckTempEdge_ChB_degC  : LREAL := 25.0;      (* Chuck Zone-3 Outer Guard RTD Channel B [deg C] *)
    rChuckTempEdge_ChC_degC  : LREAL := 25.0;      (* Chuck Zone-3 Outer Guard RTD Channel C [deg C] *)
    rCoolantSupplyTemp_degC  : LREAL := 18.0;      (* Galden/Fluorinert Chiller Supply Temp [deg C] *)
    rCoolantReturnTemp_degC  : LREAL := 20.0;      (* Galden/Fluorinert Chiller Return Temp [deg C] *)
    rCoolantFlow_Lmin        : LREAL := 8.5;       (* Heat-exchanger coolant volumetric flow [L/min] *)
    rCoolantPress_bar        : LREAL := 2.4;       (* Chiller manifold supply pressure [bar] *)
    rPeltierZone1Curr_A      : LREAL := 0.0;       (* Peltier TEC Bank 1 measured current [A] *)
    rPeltierZone2Curr_A      : LREAL := 0.0;       (* Peltier TEC Bank 2 measured current [A] *)
    rPeltierZone3Curr_A      : LREAL := 0.0;       (* Peltier TEC Bank 3 measured current [A] *)

    (* --- Piezo Z-Overdrive Contact Force Load Cells (2oo3 TMR) & Planarization --- *)
    rPiezoForce_ChA_N        : LREAL := 0.0;       (* Piezo Z-overdrive load cell Channel A [N] *)
    rPiezoForce_ChB_N        : LREAL := 0.0;       (* Piezo Z-overdrive load cell Channel B [N] *)
    rPiezoForce_ChC_N        : LREAL := 0.0;       (* Piezo Z-overdrive load cell Channel C [N] *)
    rProbeCardTiltX_um       : LREAL := 0.0;       (* Capacitive probe card planarity delta X [um] *)
    rProbeCardTiltY_um       : LREAL := 0.0;       (* Capacitive probe card planarity delta Y [um] *)
    rProbeCardTemp_degC      : LREAL := 25.0;      (* Probe card PCB/ceramic substrate temperature [deg C] *)

    (* --- Vacuum Chuck 3-Zone Differential Pressure & Pneumatic Purge --- *)
    rVacZone1_ChA_mbar       : LREAL := 0.0;       (* Center 100mm vacuum zone diff pressure Ch A [mbar] *)
    rVacZone1_ChB_mbar       : LREAL := 0.0;       (* Center 100mm vacuum zone diff pressure Ch B [mbar] *)
    rVacZone1_ChC_mbar       : LREAL := 0.0;       (* Center 100mm vacuum zone diff pressure Ch C [mbar] *)
    rVacZone2_mbar           : LREAL := 0.0;       (* Mid 200mm concentric vacuum zone diff pressure [mbar] *)
    rVacZone3_mbar           : LREAL := 0.0;       (* Outer 300mm concentric vacuum zone diff pressure [mbar] *)
    rCDAPurgeFlow_SLM        : LREAL := 12.0;      (* Clean Dry Air / N2 dew-point shroud purge [SLM] *)
    rEnclosureDewPoint_degC  : LREAL := -55.0;     (* Frost-free chamber purge dew point [deg C] *)

    (* --- Machine Vision Micro-Alignment & Needle Scrub Mark Verification --- *)
    bVisionResultValid       : BOOL := FALSE;      (* Dual-camera upper/lower vision acquisition valid [bool] *)
    rVisAlignErrX_um         : LREAL := 0.0;       (* Vision fiducial alignment X offset [um] *)
    rVisAlignErrY_um         : LREAL := 0.0;       (* Vision fiducial alignment Y offset [um] *)
    rVisAlignErrTheta_urad   : LREAL := 0.0;       (* Vision wafer theta angular error [urad] *)
    rVisScrubLength_um       : LREAL := 0.0;       (* Optical scrub mark length verification [um] *)
    rVisScrubWidth_um        : LREAL := 0.0;       (* Optical scrub mark width verification [um] *)
    rVisPadOffset_um         : LREAL := 0.0;       (* Needle tip to bond-pad center eccentricity [um] *)
    rVisConfidence_pct       : LREAL := 99.0;      (* Sub-pixel pattern match confidence [%] *)
    bWaferPresentEFEM        : BOOL := FALSE;      (* FOUP/EFEM robot wafer handoff present [bool] *)
    bTesterEOT_Pulse         : BOOL := FALSE;      (* ATE Tester End-Of-Test TTL handshake [bool] *)
    iTesterBinCode           : INT := 1;           (* ATE Tester die bin classification code [1..64] *)

    (* --- ISO 14644-1 Class 1 Cleanroom Environment & ESD Monitoring --- *)
    rCleanroomFlowVel_ms     : LREAL := 0.45;      (* FFU HEPA vertical laminar airflow velocity [m/s] *)
    rCleanroomDP_ChA_Pa      : LREAL := 15.0;      (* Enclosure positive diff pressure Ch A [Pa] *)
    rCleanroomDP_ChB_Pa      : LREAL := 15.0;      (* Enclosure positive diff pressure Ch B [Pa] *)
    rCleanroomDP_ChC_Pa      : LREAL := 15.0;      (* Enclosure positive diff pressure Ch C [Pa] *)
    rParticleCount_01um_m3   : LREAL := 4.0;       (* Laser particle counter >=0.1um [counts/m3] *)
    rESDIonizerBal_V         : LREAL := 1.5;       (* Bipolar ESD ionizer offset voltage [V] *)
    rAmbientCleanroom_degC   : LREAL := 21.0;      (* Cleanroom Class 1 ambient temperature [deg C] *)

    (* --- ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Interlocks --- *)
    bEStop_ChA_OK            : BOOL := TRUE;       (* Emergency Stop loop Channel A healthy [bool] *)
    bEStop_ChB_OK            : BOOL := TRUE;       (* Emergency Stop loop Channel B healthy [bool] *)
    bGuardDoor_ChA_OK        : BOOL := TRUE;       (* Prober enclosure & light curtain Ch A [bool] *)
    bGuardDoor_ChB_OK        : BOOL := TRUE;       (* Prober enclosure & light curtain Ch B [bool] *)
    bThermFuse_ChA_OK        : BOOL := TRUE;       (* Hardware chuck thermal limit relay Ch A [bool] *)
    bThermFuse_ChB_OK        : BOOL := TRUE;       (* Hardware chuck thermal limit relay Ch B [bool] *)
    bCoolantLeak_ChA_OK      : BOOL := TRUE;       (* Drip pan optical leak detector Ch A [bool] *)
    bCoolantLeak_ChB_OK      : BOOL := TRUE;       (* Drip pan optical leak detector Ch B [bool] *)
    bSTO_Feedback_OK         : BOOL := TRUE;       (* Safe Torque Off drive feedback contact [bool] *)

    (* --- Recipe & Setpoint Inputs --- *)
    rRecipeTempSP_degC       : LREAL := 85.0;      (* Target thermo-chuck test temperature [-40..+150 deg C] *)
    rRecipeOverdrive_um      : LREAL := 45.0;      (* Target Z-overdrive beyond first contact [um] *)
    rRecipeContactForce_N    : LREAL := 38.0;      (* Target total probe card contact force [N] *)
    rRecipeScrubTarget_um    : LREAL := 18.0;      (* Target needle scrub mark length [um] *)
    rRecipeDiePitchX_um      : LREAL := 8450.0;    (* Die stepping index pitch X [um] *)
    rRecipeDiePitchY_um      : LREAL := 6200.0;    (* Die stepping index pitch Y [um] *)
    iRecipeTotalDies         : INT := 420;         (* Total testable dies on 300mm wafer [count] *)
    rTargetX_um              : LREAL := 0.0;       (* Commanded nominal die target X [um] *)
    rTargetY_um              : LREAL := 0.0;       (* Commanded nominal die target Y [um] *)
    rTargetZ_um              : LREAL := 0.0;       (* Commanded nominal stage height Z [um] *)
END_VAR

VAR_OUTPUT
    (* --- 6-DOF Hexapod Micro-Stepping & Piezo Actuator Commands --- *)
    rCmdHexPosX_um           : LREAL := 0.0;       (* Commanded Hexapod X reference with thermal comp [um] *)
    rCmdHexPosY_um           : LREAL := 0.0;       (* Commanded Hexapod Y reference with thermal comp [um] *)
    rCmdHexPosZ_um           : LREAL := 0.0;       (* Commanded Hexapod Z reference [um] *)
    rCmdHexRx_urad           : LREAL := 0.0;       (* Commanded Hexapod pitch Rx planarization [urad] *)
    rCmdHexRy_urad           : LREAL := 0.0;       (* Commanded Hexapod roll Ry planarization [urad] *)
    rCmdHexRz_urad           : LREAL := 0.0;       (* Commanded Hexapod theta Rz alignment [urad] *)
    arrCmdStrutLen_um        : ARRAY[1..6] OF LREAL; (* Stewart platform inverse kinematics strut lengths [um] *)
    rCmdPiezoZ_V             : LREAL := 0.0;       (* Piezo fast-Z overdrive actuator voltage [0..150 V] *)

    (* --- Thermo-Chuck Peltier TEC Drives & Coolant Control --- *)
    rCmdPeltierZ1_A          : LREAL := 0.0;       (* Zone-1 Center Peltier bipolar current [-18..+18 A] *)
    rCmdPeltierZ2_A          : LREAL := 0.0;       (* Zone-2 Mid-Ring Peltier bipolar current [-18..+18 A] *)
    rCmdPeltierZ3_A          : LREAL := 0.0;       (* Zone-3 Outer Guard Peltier bipolar current [-18..+18 A] *)
    rCmdCoolantValve_pct     : LREAL := 0.0;       (* Chiller proportional bypass valve opening [0..100 %] *)
    rCmdCDAPurgeValve_pct    : LREAL := 0.0;       (* Dry N2/CDA thermal shroud purge valve [0..100 %] *)

    (* --- Vacuum Chuck Zone Solenoids & Wafer Handling Commands --- *)
    bCmdVacZone1_Valve       : BOOL := FALSE;      (* Zone-1 Center 100mm vacuum solenoid energize [bool] *)
    bCmdVacZone2_Valve       : BOOL := FALSE;      (* Zone-2 Mid 200mm vacuum solenoid energize [bool] *)
    bCmdVacZone3_Valve       : BOOL := FALSE;      (* Zone-3 Outer 300mm vacuum solenoid energize [bool] *)
    bCmdVacBreak_BlowOff     : BOOL := FALSE;      (* Positive CDA wafer release blow-off pulse [bool] *)
    bCmdLiftPinsUp           : BOOL := FALSE;      (* Chuck 3-pin wafer transfer lift actuators [bool] *)

    (* --- Tester & Vision Synchronization Outputs --- *)
    bVisionTrigger           : BOOL := FALSE;      (* Strobe trigger for wafer & scrub inspection [bool] *)
    bTesterSOT_Pulse         : BOOL := FALSE;      (* ATE Tester Start-Of-Test TTL pulse [bool] *)
    bDieSettledInTol         : BOOL := FALSE;      (* Stage repeatability < 0.2 [um] settled flag [bool] *)
    bThermoSoakReady         : BOOL := FALSE;      (* Chuck temp & gradient within soak tolerance [bool] *)

    (* --- PackML FSM & Equipment State Outputs --- *)
    iPackML_State            : INT := 1;           (* Active PackML state [0..16] *)
    iExecSubStep             : INT := 0;           (* Probing cycle sub-step [0..24] *)
    rStateDwell_ms           : LREAL := 0.0;       (* Current state elapsed dwell time [ms] *)
    iCurrentDieIdx           : INT := 0;           (* Current wafer die index [0..999] *)
    iWafersCompleted         : DINT := 0;          (* Cumulative wafers tested [count] *)
    rThroughput_dies_hr      : LREAL := 0.0;       (* Instantaneous probing throughput [dies/hr] *)

    (* --- Voted Process Values & Cyber-Physical Estimates --- *)
    rVotedChuckCore_degC     : LREAL := 25.0;      (* 2oo3 Voted Chuck Core Temperature [deg C] *)
    rVotedChuckEdge_degC     : LREAL := 25.0;      (* 2oo3 Voted Chuck Edge Temperature [deg C] *)
    rVotedContactForce_N     : LREAL := 0.0;       (* 2oo3 Voted Z-Overdrive Contact Force [N] *)
    rVotedHexZ_um            : LREAL := 0.0;       (* 2oo3 Voted Hexapod Z Position [um] *)
    rVotedVacZ1_mbar         : LREAL := 0.0;       (* 2oo3 Voted Vacuum Zone-1 Pressure [mbar] *)
    rVotedCleanroomDP_Pa     : LREAL := 15.0;      (* 2oo3 Voted Cleanroom Diff Pressure [Pa] *)
    rEstWaferBow_um          : LREAL := 0.0;       (* State-Space estimated wafer thermal warpage [um] *)
    rMPC_ObjectiveCost       : LREAL := 0.0;       (* Real-time MPC quadratic cost J_total [scalar] *)

    (* --- ISA-18.2 Alarms, Safety Cat 4 PL e & SPC Cpk Telemetry --- *)
    bAlarmActiveAny          : BOOL := FALSE;      (* Any ISA-18.2 alarm active [bool] *)
    bAlarmCriticalHH_LL      : BOOL := FALSE;      (* Priority 1 HH/LL critical alarm active [bool] *)
    iHighestAlarmPriority    : INT := 0;           (* 0=None, 1=Emergency, 2=High, 3=Med, 4=Low *)
    bSIF_SafeTorqueOff_Cmd   : BOOL := FALSE;      (* Cat 4 PL e Dual-Channel STO active (FALSE=Safe) *)
    bSIF_ThermalPowerCut     : BOOL := FALSE;      (* Hardware Peltier H-Bridge safe cutout [bool] *)
    bSIF_CleanroomPurgeFault : BOOL := FALSE;      (* ISO 14644-1 Class 1 flow/dP interlock trip [bool] *)
    rSPC_Force_Cpk           : LREAL := 1.67;      (* 50-wafer rolling Cpk for contact force [scalar] *)
    rSPC_Scrub_Cpk           : LREAL := 1.67;      (* 50-wafer rolling Cpk for needle scrub [scalar] *)
    rSPC_Thermal_Cpk         : LREAL := 1.67;      (* 50-wafer rolling Cpk for chuck uniformity [scalar] *)
    rSPC_Repeatability_Cpk   : LREAL := 1.67;      (* 50-wafer rolling Cpk for XY repeatability [scalar] *)
    dwStatusReg0             : DWORD := 16#00000000; (* 32-bit Telemetry Register 0: PackML & Motion *)
    dwStatusReg1             : DWORD := 16#00000000; (* 32-bit Telemetry Register 1: 2oo3 TMR Health *)
    dwStatusReg2             : DWORD := 16#00000000; (* 32-bit Telemetry Register 2: ISA-18.2 Alarms A *)
    dwStatusReg3             : DWORD := 16#00000000; (* 32-bit Telemetry Register 3: ISA-18.2 Alarms B *)
    dwStatusReg4             : DWORD := 16#00000000; (* 32-bit Telemetry Register 4: Safety SIF Cat 4 *)
    dwStatusReg5             : DWORD := 16#00000000; (* 32-bit Telemetry Register 5: Vacuum & Thermal *)
    dwStatusReg6             : DWORD := 16#00000000; (* 32-bit Telemetry Register 6: Vision & Probe *)
    dwStatusReg7             : DWORD := 16#00000000; (* 32-bit Telemetry Register 7: SPC Cpk & MPC *)
END_VAR

VAR
    (* === 1. INITIALIZATION & SYSTEM CONSTANTS === *)
    bInitialized             : BOOL := FALSE;      (* First-scan matrix & buffer init flag *)
    rDt                      : LREAL := 0.002;     (* Clamped integration step [s] *)
    rPi                      : LREAL := 3.141592653589793; (* Mathematical constant pi [rad] *)
    rSiCTE_ppmK              : LREAL := 2.6e-6;    (* Silicon CTE at 300K [1/K] *)
    rWaferRadius_um          : LREAL := 150000.0;  (* 300mm wafer nominal radius [um] *)
    rHexPlatformRad_um       : LREAL := 220000.0;  (* Hexapod upper joint circle radius [um] *)
    rHexBaseRad_um           : LREAL := 265000.0;  (* Hexapod base joint circle radius [um] *)
    rHexNomHeight_um         : LREAL := 185000.0;  (* Hexapod nominal Z stack height [um] *)
    rAbbeOffsetZ_um          : LREAL := 42500.0;   (* Chuck surface to encoder Abbe arm [um] *)

    (* === 2. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) STRUCTURES (6 TRIADS) === *)
    (* Triad T1_CoreT: Chuck Core RTD [deg C] *)
    rT1_CoreT_MinLim            : LREAL := -45.0;      (* Low physical range limit *)
    rT1_CoreT_MaxLim            : LREAL := 160.0;      (* High physical range limit *)
    rT1_CoreT_DiscTol           : LREAL := 1.2;     (* Discrepancy tolerance threshold *)
    rT1_CoreT_DiscDwellLim_ms   : LREAL := 500.0;   (* Discrepancy debounce dwell [ms] *)
    rT1_CoreT_PrevA             : LREAL := 0.0;
    rT1_CoreT_PrevB             : LREAL := 0.0;
    rT1_CoreT_PrevC             : LREAL := 0.0;
    rT1_CoreT_PrevVoted         : LREAL := 0.0;
    rT1_CoreT_DiffAB            : LREAL := 0.0;
    rT1_CoreT_DiffBC            : LREAL := 0.0;
    rT1_CoreT_DiffAC            : LREAL := 0.0;
    rT1_CoreT_TimerAB_ms        : LREAL := 0.0;
    rT1_CoreT_TimerBC_ms        : LREAL := 0.0;
    rT1_CoreT_TimerAC_ms        : LREAL := 0.0;
    bT1_CoreT_FaultA            : BOOL := FALSE;
    bT1_CoreT_FaultB            : BOOL := FALSE;
    bT1_CoreT_FaultC            : BOOL := FALSE;
    bT1_CoreT_RangeErrA         : BOOL := FALSE;
    bT1_CoreT_RangeErrB         : BOOL := FALSE;
    bT1_CoreT_RangeErrC         : BOOL := FALSE;
    bT1_CoreT_DiscLatchAB       : BOOL := FALSE;
    bT1_CoreT_DiscLatchBC       : BOOL := FALSE;
    bT1_CoreT_DiscLatchAC       : BOOL := FALSE;
    iT1_CoreT_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT1_CoreT_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* Triad T2_EdgeT: Chuck Edge RTD [deg C] *)
    rT2_EdgeT_MinLim            : LREAL := -45.0;      (* Low physical range limit *)
    rT2_EdgeT_MaxLim            : LREAL := 160.0;      (* High physical range limit *)
    rT2_EdgeT_DiscTol           : LREAL := 1.5;     (* Discrepancy tolerance threshold *)
    rT2_EdgeT_DiscDwellLim_ms   : LREAL := 500.0;   (* Discrepancy debounce dwell [ms] *)
    rT2_EdgeT_PrevA             : LREAL := 0.0;
    rT2_EdgeT_PrevB             : LREAL := 0.0;
    rT2_EdgeT_PrevC             : LREAL := 0.0;
    rT2_EdgeT_PrevVoted         : LREAL := 0.0;
    rT2_EdgeT_DiffAB            : LREAL := 0.0;
    rT2_EdgeT_DiffBC            : LREAL := 0.0;
    rT2_EdgeT_DiffAC            : LREAL := 0.0;
    rT2_EdgeT_TimerAB_ms        : LREAL := 0.0;
    rT2_EdgeT_TimerBC_ms        : LREAL := 0.0;
    rT2_EdgeT_TimerAC_ms        : LREAL := 0.0;
    bT2_EdgeT_FaultA            : BOOL := FALSE;
    bT2_EdgeT_FaultB            : BOOL := FALSE;
    bT2_EdgeT_FaultC            : BOOL := FALSE;
    bT2_EdgeT_RangeErrA         : BOOL := FALSE;
    bT2_EdgeT_RangeErrB         : BOOL := FALSE;
    bT2_EdgeT_RangeErrC         : BOOL := FALSE;
    bT2_EdgeT_DiscLatchAB       : BOOL := FALSE;
    bT2_EdgeT_DiscLatchBC       : BOOL := FALSE;
    bT2_EdgeT_DiscLatchAC       : BOOL := FALSE;
    iT2_EdgeT_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT2_EdgeT_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* Triad T3_Force: Piezo Contact Force [N] *)
    rT3_Force_MinLim            : LREAL := -5.0;      (* Low physical range limit *)
    rT3_Force_MaxLim            : LREAL := 150.0;      (* High physical range limit *)
    rT3_Force_DiscTol           : LREAL := 2.5;     (* Discrepancy tolerance threshold *)
    rT3_Force_DiscDwellLim_ms   : LREAL := 120.0;   (* Discrepancy debounce dwell [ms] *)
    rT3_Force_PrevA             : LREAL := 0.0;
    rT3_Force_PrevB             : LREAL := 0.0;
    rT3_Force_PrevC             : LREAL := 0.0;
    rT3_Force_PrevVoted         : LREAL := 0.0;
    rT3_Force_DiffAB            : LREAL := 0.0;
    rT3_Force_DiffBC            : LREAL := 0.0;
    rT3_Force_DiffAC            : LREAL := 0.0;
    rT3_Force_TimerAB_ms        : LREAL := 0.0;
    rT3_Force_TimerBC_ms        : LREAL := 0.0;
    rT3_Force_TimerAC_ms        : LREAL := 0.0;
    bT3_Force_FaultA            : BOOL := FALSE;
    bT3_Force_FaultB            : BOOL := FALSE;
    bT3_Force_FaultC            : BOOL := FALSE;
    bT3_Force_RangeErrA         : BOOL := FALSE;
    bT3_Force_RangeErrB         : BOOL := FALSE;
    bT3_Force_RangeErrC         : BOOL := FALSE;
    bT3_Force_DiscLatchAB       : BOOL := FALSE;
    bT3_Force_DiscLatchBC       : BOOL := FALSE;
    bT3_Force_DiscLatchAC       : BOOL := FALSE;
    iT3_Force_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT3_Force_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* Triad T4_HexZ: Hexapod Z Encoder [um] *)
    rT4_HexZ_MinLim            : LREAL := -5000.0;      (* Low physical range limit *)
    rT4_HexZ_MaxLim            : LREAL := 25000.0;      (* High physical range limit *)
    rT4_HexZ_DiscTol           : LREAL := 0.5;     (* Discrepancy tolerance threshold *)
    rT4_HexZ_DiscDwellLim_ms   : LREAL := 100.0;   (* Discrepancy debounce dwell [ms] *)
    rT4_HexZ_PrevA             : LREAL := 0.0;
    rT4_HexZ_PrevB             : LREAL := 0.0;
    rT4_HexZ_PrevC             : LREAL := 0.0;
    rT4_HexZ_PrevVoted         : LREAL := 0.0;
    rT4_HexZ_DiffAB            : LREAL := 0.0;
    rT4_HexZ_DiffBC            : LREAL := 0.0;
    rT4_HexZ_DiffAC            : LREAL := 0.0;
    rT4_HexZ_TimerAB_ms        : LREAL := 0.0;
    rT4_HexZ_TimerBC_ms        : LREAL := 0.0;
    rT4_HexZ_TimerAC_ms        : LREAL := 0.0;
    bT4_HexZ_FaultA            : BOOL := FALSE;
    bT4_HexZ_FaultB            : BOOL := FALSE;
    bT4_HexZ_FaultC            : BOOL := FALSE;
    bT4_HexZ_RangeErrA         : BOOL := FALSE;
    bT4_HexZ_RangeErrB         : BOOL := FALSE;
    bT4_HexZ_RangeErrC         : BOOL := FALSE;
    bT4_HexZ_DiscLatchAB       : BOOL := FALSE;
    bT4_HexZ_DiscLatchBC       : BOOL := FALSE;
    bT4_HexZ_DiscLatchAC       : BOOL := FALSE;
    iT4_HexZ_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT4_HexZ_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* Triad T5_VacZ1: Vacuum Zone-1 Diff [mbar] *)
    rT5_VacZ1_MinLim            : LREAL := -1020.0;      (* Low physical range limit *)
    rT5_VacZ1_MaxLim            : LREAL := 250.0;      (* High physical range limit *)
    rT5_VacZ1_DiscTol           : LREAL := 25.0;     (* Discrepancy tolerance threshold *)
    rT5_VacZ1_DiscDwellLim_ms   : LREAL := 400.0;   (* Discrepancy debounce dwell [ms] *)
    rT5_VacZ1_PrevA             : LREAL := 0.0;
    rT5_VacZ1_PrevB             : LREAL := 0.0;
    rT5_VacZ1_PrevC             : LREAL := 0.0;
    rT5_VacZ1_PrevVoted         : LREAL := 0.0;
    rT5_VacZ1_DiffAB            : LREAL := 0.0;
    rT5_VacZ1_DiffBC            : LREAL := 0.0;
    rT5_VacZ1_DiffAC            : LREAL := 0.0;
    rT5_VacZ1_TimerAB_ms        : LREAL := 0.0;
    rT5_VacZ1_TimerBC_ms        : LREAL := 0.0;
    rT5_VacZ1_TimerAC_ms        : LREAL := 0.0;
    bT5_VacZ1_FaultA            : BOOL := FALSE;
    bT5_VacZ1_FaultB            : BOOL := FALSE;
    bT5_VacZ1_FaultC            : BOOL := FALSE;
    bT5_VacZ1_RangeErrA         : BOOL := FALSE;
    bT5_VacZ1_RangeErrB         : BOOL := FALSE;
    bT5_VacZ1_RangeErrC         : BOOL := FALSE;
    bT5_VacZ1_DiscLatchAB       : BOOL := FALSE;
    bT5_VacZ1_DiscLatchBC       : BOOL := FALSE;
    bT5_VacZ1_DiscLatchAC       : BOOL := FALSE;
    iT5_VacZ1_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT5_VacZ1_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* Triad T6_CleanDP: Cleanroom Diff Press [Pa] *)
    rT6_CleanDP_MinLim            : LREAL := -50.0;      (* Low physical range limit *)
    rT6_CleanDP_MaxLim            : LREAL := 120.0;      (* High physical range limit *)
    rT6_CleanDP_DiscTol           : LREAL := 2.0;     (* Discrepancy tolerance threshold *)
    rT6_CleanDP_DiscDwellLim_ms   : LREAL := 1000.0;   (* Discrepancy debounce dwell [ms] *)
    rT6_CleanDP_PrevA             : LREAL := 0.0;
    rT6_CleanDP_PrevB             : LREAL := 0.0;
    rT6_CleanDP_PrevC             : LREAL := 0.0;
    rT6_CleanDP_PrevVoted         : LREAL := 0.0;
    rT6_CleanDP_DiffAB            : LREAL := 0.0;
    rT6_CleanDP_DiffBC            : LREAL := 0.0;
    rT6_CleanDP_DiffAC            : LREAL := 0.0;
    rT6_CleanDP_TimerAB_ms        : LREAL := 0.0;
    rT6_CleanDP_TimerBC_ms        : LREAL := 0.0;
    rT6_CleanDP_TimerAC_ms        : LREAL := 0.0;
    bT6_CleanDP_FaultA            : BOOL := FALSE;
    bT6_CleanDP_FaultB            : BOOL := FALSE;
    bT6_CleanDP_FaultC            : BOOL := FALSE;
    bT6_CleanDP_RangeErrA         : BOOL := FALSE;
    bT6_CleanDP_RangeErrB         : BOOL := FALSE;
    bT6_CleanDP_RangeErrC         : BOOL := FALSE;
    bT6_CleanDP_DiscLatchAB       : BOOL := FALSE;
    bT6_CleanDP_DiscLatchBC       : BOOL := FALSE;
    bT6_CleanDP_DiscLatchAC       : BOOL := FALSE;
    iT6_CleanDP_Mode              : INT := 3;           (* 3=2oo3, 2=1oo2 Degraded, 1=Single, 0=Fail *)
    rT6_CleanDP_BumplessBias      : LREAL := 0.0;       (* Bumpless transfer filter bias *)

    (* === 3. 8x8 DISCRETE STATE-SPACE MATRICES & OBSERVER VECTORS === *)
    (* States x[1..8]: 1=T_core[degC], 2=T_mid[degC], 3=T_edge[degC], 4=WaferBow[um], *)
    (*                 5=HexErrX[um], 6=HexErrY[um], 7=PiezoDeflZ[um], 8=Force[N]    *)
    arrA                     : ARRAY[1..8, 1..8] OF LREAL; (* System state transition matrix A *)
    arrB                     : ARRAY[1..8, 1..6] OF LREAL; (* Control input matrix B *)
    arrEw                    : ARRAY[1..8, 1..4] OF LREAL; (* Disturbance coupling matrix Ew *)
    arrC                     : ARRAY[1..8, 1..8] OF LREAL; (* Output observation matrix C *)
    arrD                     : ARRAY[1..8, 1..6] OF LREAL; (* Direct feedthrough matrix D *)
    arrL_Obs                 : ARRAY[1..8, 1..8] OF LREAL; (* Luenberger/Kalman observer gain L *)
    arrX_Est                 : ARRAY[1..8] OF LREAL;       (* Current state estimate x_hat[k] *)
    arrX_Pred                : ARRAY[1..8] OF LREAL;       (* A priori predicted state x[k|k-1] *)
    arrU_Act                 : ARRAY[1..6] OF LREAL;       (* Applied control vector u[k] *)
    arrU_Prev                : ARRAY[1..6] OF LREAL;       (* Previous cycle control vector u[k-1] *)
    arrW_Dist                : ARRAY[1..4] OF LREAL;       (* Measured disturbance vector w[k] *)
    arrY_Meas                : ARRAY[1..8] OF LREAL;       (* Voted physical measurement vector y[k] *)
    arrY_Hat                 : ARRAY[1..8] OF LREAL;       (* Predicted output y_hat[k] *)
    arrInnov                 : ARRAY[1..8] OF LREAL;       (* Observer innovation y - y_hat *)

    (* === 4. HEXAPOD STEWART PLATFORM KINEMATIC MATRICES & THERMAL COMP === *)
    arrHexBasePosX           : ARRAY[1..6] OF LREAL;       (* Base joint X coordinates [um] *)
    arrHexBasePosY           : ARRAY[1..6] OF LREAL;       (* Base joint Y coordinates [um] *)
    arrHexBasePosZ           : ARRAY[1..6] OF LREAL;       (* Base joint Z coordinates [um] *)
    arrHexPlatPosX           : ARRAY[1..6] OF LREAL;       (* Platform joint local X [um] *)
    arrHexPlatPosY           : ARRAY[1..6] OF LREAL;       (* Platform joint local Y [um] *)
    arrHexPlatPosZ           : ARRAY[1..6] OF LREAL;       (* Platform joint local Z [um] *)
    arrRotMat                : ARRAY[1..3, 1..3] OF LREAL; (* 3x3 SO(3) Euler rotation matrix *)
    rThermalExpCorrX_um      : LREAL := 0.0;               (* Silicon + Invar chuck radial comp X [um] *)
    rThermalExpCorrY_um      : LREAL := 0.0;               (* Silicon + Invar chuck radial comp Y [um] *)
    rThermalExpCorrZ_um      : LREAL := 0.0;               (* Vertical chuck stack expansion comp Z [um] *)
    rAbbeCompX_um            : LREAL := 0.0;               (* Abbe pitch Rx lateral compensation [um] *)
    rAbbeCompY_um            : LREAL := 0.0;               (* Abbe roll Ry lateral compensation [um] *)

    (* === 5. RECEDING-HORIZON MPC (N=8) & UNROLLED PGD MATRICES === *)
    arrQ                     : ARRAY[1..8, 1..8] OF LREAL; (* State tracking penalty Q *)
    arrR                     : ARRAY[1..6, 1..6] OF LREAL; (* Actuator magnitude penalty R *)
    arrR_Delta               : ARRAY[1..6, 1..6] OF LREAL; (* Actuator slew-rate penalty R_delta *)
    arrP_Term                : ARRAY[1..8, 1..8] OF LREAL; (* Terminal Lyapunov penalty P *)
    arrX_Ref                 : ARRAY[0..8, 1..8] OF LREAL; (* N=8 reference state trajectory *)
    arrX_Hor                 : ARRAY[0..8, 1..8] OF LREAL; (* N=8 predicted rollout states *)
    arrU_Hor                 : ARRAY[0..7, 1..6] OF LREAL; (* N=8 control sequence u[k] *)
    arrU_Min                 : ARRAY[1..6] OF LREAL;       (* Hard box lower actuator bounds *)
    arrU_Max                 : ARRAY[1..6] OF LREAL;       (* Hard box upper actuator bounds *)
    arrDU_Max                : ARRAY[1..6] OF LREAL;       (* Hard slew-rate limits per scan *)
    arrLambda                : ARRAY[0..8, 1..8] OF LREAL; (* Adjoint costate vectors lambda[k] *)
    arrGradU                 : ARRAY[0..7, 1..6] OF LREAL; (* Exact Hamiltonian gradient dJ/du[k] *)
    rPGD_StepSize            : LREAL := 0.015;             (* Projected Gradient Descent step alpha *)
    rMPC_StageCost           : LREAL := 0.0;               (* Accumulated stage quadratic cost *)
    rMPC_TermCost            : LREAL := 0.0;               (* Terminal Lyapunov quadratic cost *)
    rMPC_GradNorm            : LREAL := 0.0;               (* L2 norm of projected gradient *)
    bMPC_Converged           : BOOL := FALSE;              (* PGD optimality tolerance flag *)
    rTempRampTarget_degC     : LREAL := 25.0;              (* Slew-limited thermal ramp target [deg C] *)
    rZone1PID_Integ          : LREAL := 0.0;               (* Zone-1 Peltier integral trim [A] *)
    rZone2PID_Integ          : LREAL := 0.0;               (* Zone-2 Peltier integral trim [A] *)
    rZone3PID_Integ          : LREAL := 0.0;               (* Zone-3 Peltier integral trim [A] *)

    (* === 6. 17-STATE PACKML FSM & 24-STEP WAFER PROBING SEQUENCER === *)
    iPackML_PrevState        : INT := 1;                   (* Previous scan PackML state *)
    iExecPrevStep            : INT := 0;                   (* Previous probing sub-step *)
    rExecStepDwell_ms        : LREAL := 0.0;               (* Elapsed sub-step dwell time [ms] *)
    rSoakStableTimer_ms      : LREAL := 0.0;               (* Thermal soak stability dwell [ms] *)
    rStageSettleTimer_ms     : LREAL := 0.0;               (* Hexapod <0.2um settle timer [ms] *)
    rVacPullDownTimer_ms     : LREAL := 0.0;               (* 3-Zone vacuum stabilization timer [ms] *)
    rProbeTouchTimer_ms      : LREAL := 0.0;               (* Z-overdrive contact dwell timer [ms] *)
    rCycleElapsed_ms         : LREAL := 0.0;               (* Single-die test cycle timer [ms] *)
    rWaferElapsed_ms         : LREAL := 0.0;               (* Full-wafer test duration [ms] *)
    bVacHoldVerified         : BOOL := FALSE;              (* All 3 vacuum zones sealed [bool] *)
    bWaferAlignedOK          : BOOL := FALSE;              (* Global vision XY/Theta converged [bool] *)
    bFirstContactDetected    : BOOL := FALSE;              (* Piezo dF/dt contact threshold met [bool] *)
    rFirstContactZ_um        : LREAL := 0.0;               (* Captured probe-to-pad contact height [um] *)
    rPrevForce_N             : LREAL := 0.0;               (* Previous scan contact force [N] *)
    rForceRate_Ns            : LREAL := 0.0;               (* Force derivative dF/dt [N/s] *)
    iDieGridRow              : INT := 0;                   (* Current wafer map row index *)
    iDieGridCol              : INT := 0;                   (* Current wafer map column index *)
    iDiesPassed              : INT := 0;                   (* Wafer Bin-1 pass counter *)
    iDiesFailed              : INT := 0;                   (* Wafer non-Bin-1 fail counter *)
    iProbeCleanCounter       : INT := 0;                   (* Die contacts since last needle polish *)
    bNeedNeedlePolish        : BOOL := FALSE;              (* Trigger automated ceramic pad polish *)

    (* === 7. ANSI/ISA-18.2 24-TAG x 4-TIER ALARM MANAGEMENT MATRIX === *)
    (* ALM01_ChuckCoreTemp: Chuck Core Temp [deg C] *)
    rALM01_ChuckCoreTemp_HH_SP         : LREAL := 160.0;
    rALM01_ChuckCoreTemp_H_SP          : LREAL := 152.5;
    rALM01_ChuckCoreTemp_L_SP          : LREAL := -42.0;
    rALM01_ChuckCoreTemp_LL_SP         : LREAL := -45.0;
    rALM01_ChuckCoreTemp_Deadband      : LREAL := 1.0;
    rALM01_ChuckCoreTemp_Debounce_ms   : LREAL := 500.0;
    rALM01_ChuckCoreTemp_TimerHH_ms    : LREAL := 0.0;
    rALM01_ChuckCoreTemp_TimerH_ms     : LREAL := 0.0;
    rALM01_ChuckCoreTemp_TimerL_ms     : LREAL := 0.0;
    rALM01_ChuckCoreTemp_TimerLL_ms    : LREAL := 0.0;
    bALM01_ChuckCoreTemp_ActHH         : BOOL := FALSE;
    bALM01_ChuckCoreTemp_ActH          : BOOL := FALSE;
    bALM01_ChuckCoreTemp_ActL          : BOOL := FALSE;
    bALM01_ChuckCoreTemp_ActLL         : BOOL := FALSE;
    bALM01_ChuckCoreTemp_Acked         : BOOL := TRUE;
    bALM01_ChuckCoreTemp_Shelved       : BOOL := FALSE;
    iALM01_ChuckCoreTemp_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM02_ChuckMidTemp: Chuck Mid-Ring Temp [deg C] *)
    rALM02_ChuckMidTemp_HH_SP         : LREAL := 160.0;
    rALM02_ChuckMidTemp_H_SP          : LREAL := 153.0;
    rALM02_ChuckMidTemp_L_SP          : LREAL := -42.0;
    rALM02_ChuckMidTemp_LL_SP         : LREAL := -45.0;
    rALM02_ChuckMidTemp_Deadband      : LREAL := 1.0;
    rALM02_ChuckMidTemp_Debounce_ms   : LREAL := 500.0;
    rALM02_ChuckMidTemp_TimerHH_ms    : LREAL := 0.0;
    rALM02_ChuckMidTemp_TimerH_ms     : LREAL := 0.0;
    rALM02_ChuckMidTemp_TimerL_ms     : LREAL := 0.0;
    rALM02_ChuckMidTemp_TimerLL_ms    : LREAL := 0.0;
    bALM02_ChuckMidTemp_ActHH         : BOOL := FALSE;
    bALM02_ChuckMidTemp_ActH          : BOOL := FALSE;
    bALM02_ChuckMidTemp_ActL          : BOOL := FALSE;
    bALM02_ChuckMidTemp_ActLL         : BOOL := FALSE;
    bALM02_ChuckMidTemp_Acked         : BOOL := TRUE;
    bALM02_ChuckMidTemp_Shelved       : BOOL := FALSE;
    iALM02_ChuckMidTemp_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM03_ChuckEdgeTemp: Chuck Edge Temp [deg C] *)
    rALM03_ChuckEdgeTemp_HH_SP         : LREAL := 160.0;
    rALM03_ChuckEdgeTemp_H_SP          : LREAL := 153.5;
    rALM03_ChuckEdgeTemp_L_SP          : LREAL := -42.0;
    rALM03_ChuckEdgeTemp_LL_SP         : LREAL := -45.0;
    rALM03_ChuckEdgeTemp_Deadband      : LREAL := 1.0;
    rALM03_ChuckEdgeTemp_Debounce_ms   : LREAL := 500.0;
    rALM03_ChuckEdgeTemp_TimerHH_ms    : LREAL := 0.0;
    rALM03_ChuckEdgeTemp_TimerH_ms     : LREAL := 0.0;
    rALM03_ChuckEdgeTemp_TimerL_ms     : LREAL := 0.0;
    rALM03_ChuckEdgeTemp_TimerLL_ms    : LREAL := 0.0;
    bALM03_ChuckEdgeTemp_ActHH         : BOOL := FALSE;
    bALM03_ChuckEdgeTemp_ActH          : BOOL := FALSE;
    bALM03_ChuckEdgeTemp_ActL          : BOOL := FALSE;
    bALM03_ChuckEdgeTemp_ActLL         : BOOL := FALSE;
    bALM03_ChuckEdgeTemp_Acked         : BOOL := TRUE;
    bALM03_ChuckEdgeTemp_Shelved       : BOOL := FALSE;
    iALM03_ChuckEdgeTemp_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM04_ThermalGrad: Chuck Core-Edge dT [deg C] *)
    rALM04_ThermalGrad_HH_SP         : LREAL := 3.5;
    rALM04_ThermalGrad_H_SP          : LREAL := 1.5;
    rALM04_ThermalGrad_L_SP          : LREAL := -1.5;
    rALM04_ThermalGrad_LL_SP         : LREAL := -3.5;
    rALM04_ThermalGrad_Deadband      : LREAL := 0.2;
    rALM04_ThermalGrad_Debounce_ms   : LREAL := 1000.0;
    rALM04_ThermalGrad_TimerHH_ms    : LREAL := 0.0;
    rALM04_ThermalGrad_TimerH_ms     : LREAL := 0.0;
    rALM04_ThermalGrad_TimerL_ms     : LREAL := 0.0;
    rALM04_ThermalGrad_TimerLL_ms    : LREAL := 0.0;
    bALM04_ThermalGrad_ActHH         : BOOL := FALSE;
    bALM04_ThermalGrad_ActH          : BOOL := FALSE;
    bALM04_ThermalGrad_ActL          : BOOL := FALSE;
    bALM04_ThermalGrad_ActLL         : BOOL := FALSE;
    bALM04_ThermalGrad_Acked         : BOOL := TRUE;
    bALM04_ThermalGrad_Shelved       : BOOL := FALSE;
    iALM04_ThermalGrad_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM05_CoolantSupplyT: Coolant Supply Temp [deg C] *)
    rALM05_CoolantSupplyT_HH_SP         : LREAL := 35.0;
    rALM05_CoolantSupplyT_H_SP          : LREAL := 28.0;
    rALM05_CoolantSupplyT_L_SP          : LREAL := 5.0;
    rALM05_CoolantSupplyT_LL_SP         : LREAL := 0.0;
    rALM05_CoolantSupplyT_Deadband      : LREAL := 0.5;
    rALM05_CoolantSupplyT_Debounce_ms   : LREAL := 1000.0;
    rALM05_CoolantSupplyT_TimerHH_ms    : LREAL := 0.0;
    rALM05_CoolantSupplyT_TimerH_ms     : LREAL := 0.0;
    rALM05_CoolantSupplyT_TimerL_ms     : LREAL := 0.0;
    rALM05_CoolantSupplyT_TimerLL_ms    : LREAL := 0.0;
    bALM05_CoolantSupplyT_ActHH         : BOOL := FALSE;
    bALM05_CoolantSupplyT_ActH          : BOOL := FALSE;
    bALM05_CoolantSupplyT_ActL          : BOOL := FALSE;
    bALM05_CoolantSupplyT_ActLL         : BOOL := FALSE;
    bALM05_CoolantSupplyT_Acked         : BOOL := TRUE;
    bALM05_CoolantSupplyT_Shelved       : BOOL := FALSE;
    iALM05_CoolantSupplyT_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM06_CoolantReturnT: Coolant Return Temp [deg C] *)
    rALM06_CoolantReturnT_HH_SP         : LREAL := 45.0;
    rALM06_CoolantReturnT_H_SP          : LREAL := 36.0;
    rALM06_CoolantReturnT_L_SP          : LREAL := 5.0;
    rALM06_CoolantReturnT_LL_SP         : LREAL := 0.0;
    rALM06_CoolantReturnT_Deadband      : LREAL := 0.5;
    rALM06_CoolantReturnT_Debounce_ms   : LREAL := 1000.0;
    rALM06_CoolantReturnT_TimerHH_ms    : LREAL := 0.0;
    rALM06_CoolantReturnT_TimerH_ms     : LREAL := 0.0;
    rALM06_CoolantReturnT_TimerL_ms     : LREAL := 0.0;
    rALM06_CoolantReturnT_TimerLL_ms    : LREAL := 0.0;
    bALM06_CoolantReturnT_ActHH         : BOOL := FALSE;
    bALM06_CoolantReturnT_ActH          : BOOL := FALSE;
    bALM06_CoolantReturnT_ActL          : BOOL := FALSE;
    bALM06_CoolantReturnT_ActLL         : BOOL := FALSE;
    bALM06_CoolantReturnT_Acked         : BOOL := TRUE;
    bALM06_CoolantReturnT_Shelved       : BOOL := FALSE;
    iALM06_CoolantReturnT_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM07_CoolantFlow: Coolant Flow Rate [L/min] *)
    rALM07_CoolantFlow_HH_SP         : LREAL := 18.0;
    rALM07_CoolantFlow_H_SP          : LREAL := 14.0;
    rALM07_CoolantFlow_L_SP          : LREAL := 5.5;
    rALM07_CoolantFlow_LL_SP         : LREAL := 3.5;
    rALM07_CoolantFlow_Deadband      : LREAL := 0.3;
    rALM07_CoolantFlow_Debounce_ms   : LREAL := 400.0;
    rALM07_CoolantFlow_TimerHH_ms    : LREAL := 0.0;
    rALM07_CoolantFlow_TimerH_ms     : LREAL := 0.0;
    rALM07_CoolantFlow_TimerL_ms     : LREAL := 0.0;
    rALM07_CoolantFlow_TimerLL_ms    : LREAL := 0.0;
    bALM07_CoolantFlow_ActHH         : BOOL := FALSE;
    bALM07_CoolantFlow_ActH          : BOOL := FALSE;
    bALM07_CoolantFlow_ActL          : BOOL := FALSE;
    bALM07_CoolantFlow_ActLL         : BOOL := FALSE;
    bALM07_CoolantFlow_Acked         : BOOL := TRUE;
    bALM07_CoolantFlow_Shelved       : BOOL := FALSE;
    iALM07_CoolantFlow_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM08_CoolantPress: Coolant Pressure [bar] *)
    rALM08_CoolantPress_HH_SP         : LREAL := 5.5;
    rALM08_CoolantPress_H_SP          : LREAL := 4.2;
    rALM08_CoolantPress_L_SP          : LREAL := 1.2;
    rALM08_CoolantPress_LL_SP         : LREAL := 0.7;
    rALM08_CoolantPress_Deadband      : LREAL := 0.15;
    rALM08_CoolantPress_Debounce_ms   : LREAL := 400.0;
    rALM08_CoolantPress_TimerHH_ms    : LREAL := 0.0;
    rALM08_CoolantPress_TimerH_ms     : LREAL := 0.0;
    rALM08_CoolantPress_TimerL_ms     : LREAL := 0.0;
    rALM08_CoolantPress_TimerLL_ms    : LREAL := 0.0;
    bALM08_CoolantPress_ActHH         : BOOL := FALSE;
    bALM08_CoolantPress_ActH          : BOOL := FALSE;
    bALM08_CoolantPress_ActL          : BOOL := FALSE;
    bALM08_CoolantPress_ActLL         : BOOL := FALSE;
    bALM08_CoolantPress_Acked         : BOOL := TRUE;
    bALM08_CoolantPress_Shelved       : BOOL := FALSE;
    iALM08_CoolantPress_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM09_PiezoForce: Z-Overdrive Force [N] *)
    rALM09_PiezoForce_HH_SP         : LREAL := 115.0;
    rALM09_PiezoForce_H_SP          : LREAL := 85.0;
    rALM09_PiezoForce_L_SP          : LREAL := -2.0;
    rALM09_PiezoForce_LL_SP         : LREAL := -5.0;
    rALM09_PiezoForce_Deadband      : LREAL := 1.5;
    rALM09_PiezoForce_Debounce_ms   : LREAL := 40.0;
    rALM09_PiezoForce_TimerHH_ms    : LREAL := 0.0;
    rALM09_PiezoForce_TimerH_ms     : LREAL := 0.0;
    rALM09_PiezoForce_TimerL_ms     : LREAL := 0.0;
    rALM09_PiezoForce_TimerLL_ms    : LREAL := 0.0;
    bALM09_PiezoForce_ActHH         : BOOL := FALSE;
    bALM09_PiezoForce_ActH          : BOOL := FALSE;
    bALM09_PiezoForce_ActL          : BOOL := FALSE;
    bALM09_PiezoForce_ActLL         : BOOL := FALSE;
    bALM09_PiezoForce_Acked         : BOOL := TRUE;
    bALM09_PiezoForce_Shelved       : BOOL := FALSE;
    iALM09_PiezoForce_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM10_HexErrX: Hexapod Tracking Err X [um] *)
    rALM10_HexErrX_HH_SP         : LREAL := 2.5;
    rALM10_HexErrX_H_SP          : LREAL := 0.6;
    rALM10_HexErrX_L_SP          : LREAL := -0.6;
    rALM10_HexErrX_LL_SP         : LREAL := -2.5;
    rALM10_HexErrX_Deadband      : LREAL := 0.05;
    rALM10_HexErrX_Debounce_ms   : LREAL := 50.0;
    rALM10_HexErrX_TimerHH_ms    : LREAL := 0.0;
    rALM10_HexErrX_TimerH_ms     : LREAL := 0.0;
    rALM10_HexErrX_TimerL_ms     : LREAL := 0.0;
    rALM10_HexErrX_TimerLL_ms    : LREAL := 0.0;
    bALM10_HexErrX_ActHH         : BOOL := FALSE;
    bALM10_HexErrX_ActH          : BOOL := FALSE;
    bALM10_HexErrX_ActL          : BOOL := FALSE;
    bALM10_HexErrX_ActLL         : BOOL := FALSE;
    bALM10_HexErrX_Acked         : BOOL := TRUE;
    bALM10_HexErrX_Shelved       : BOOL := FALSE;
    iALM10_HexErrX_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM11_HexErrY: Hexapod Tracking Err Y [um] *)
    rALM11_HexErrY_HH_SP         : LREAL := 2.5;
    rALM11_HexErrY_H_SP          : LREAL := 0.6;
    rALM11_HexErrY_L_SP          : LREAL := -0.6;
    rALM11_HexErrY_LL_SP         : LREAL := -2.5;
    rALM11_HexErrY_Deadband      : LREAL := 0.05;
    rALM11_HexErrY_Debounce_ms   : LREAL := 50.0;
    rALM11_HexErrY_TimerHH_ms    : LREAL := 0.0;
    rALM11_HexErrY_TimerH_ms     : LREAL := 0.0;
    rALM11_HexErrY_TimerL_ms     : LREAL := 0.0;
    rALM11_HexErrY_TimerLL_ms    : LREAL := 0.0;
    bALM11_HexErrY_ActHH         : BOOL := FALSE;
    bALM11_HexErrY_ActH          : BOOL := FALSE;
    bALM11_HexErrY_ActL          : BOOL := FALSE;
    bALM11_HexErrY_ActLL         : BOOL := FALSE;
    bALM11_HexErrY_Acked         : BOOL := TRUE;
    bALM11_HexErrY_Shelved       : BOOL := FALSE;
    iALM11_HexErrY_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM12_HexErrZ: Hexapod Tracking Err Z [um] *)
    rALM12_HexErrZ_HH_SP         : LREAL := 5.0;
    rALM12_HexErrZ_H_SP          : LREAL := 1.2;
    rALM12_HexErrZ_L_SP          : LREAL := -1.2;
    rALM12_HexErrZ_LL_SP         : LREAL := -5.0;
    rALM12_HexErrZ_Deadband      : LREAL := 0.1;
    rALM12_HexErrZ_Debounce_ms   : LREAL := 50.0;
    rALM12_HexErrZ_TimerHH_ms    : LREAL := 0.0;
    rALM12_HexErrZ_TimerH_ms     : LREAL := 0.0;
    rALM12_HexErrZ_TimerL_ms     : LREAL := 0.0;
    rALM12_HexErrZ_TimerLL_ms    : LREAL := 0.0;
    bALM12_HexErrZ_ActHH         : BOOL := FALSE;
    bALM12_HexErrZ_ActH          : BOOL := FALSE;
    bALM12_HexErrZ_ActL          : BOOL := FALSE;
    bALM12_HexErrZ_ActLL         : BOOL := FALSE;
    bALM12_HexErrZ_Acked         : BOOL := TRUE;
    bALM12_HexErrZ_Shelved       : BOOL := FALSE;
    iALM12_HexErrZ_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM13_VacZone1: Vacuum Zone-1 100mm [mbar] *)
    rALM13_VacZone1_HH_SP         : LREAL := 50.0;
    rALM13_VacZone1_H_SP          : LREAL := -450.0;
    rALM13_VacZone1_L_SP          : LREAL := -950.0;
    rALM13_VacZone1_LL_SP         : LREAL := -1010.0;
    rALM13_VacZone1_Deadband      : LREAL := 15.0;
    rALM13_VacZone1_Debounce_ms   : LREAL := 250.0;
    rALM13_VacZone1_TimerHH_ms    : LREAL := 0.0;
    rALM13_VacZone1_TimerH_ms     : LREAL := 0.0;
    rALM13_VacZone1_TimerL_ms     : LREAL := 0.0;
    rALM13_VacZone1_TimerLL_ms    : LREAL := 0.0;
    bALM13_VacZone1_ActHH         : BOOL := FALSE;
    bALM13_VacZone1_ActH          : BOOL := FALSE;
    bALM13_VacZone1_ActL          : BOOL := FALSE;
    bALM13_VacZone1_ActLL         : BOOL := FALSE;
    bALM13_VacZone1_Acked         : BOOL := TRUE;
    bALM13_VacZone1_Shelved       : BOOL := FALSE;
    iALM13_VacZone1_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM14_VacZone2: Vacuum Zone-2 200mm [mbar] *)
    rALM14_VacZone2_HH_SP         : LREAL := 50.0;
    rALM14_VacZone2_H_SP          : LREAL := -420.0;
    rALM14_VacZone2_L_SP          : LREAL := -950.0;
    rALM14_VacZone2_LL_SP         : LREAL := -1010.0;
    rALM14_VacZone2_Deadband      : LREAL := 15.0;
    rALM14_VacZone2_Debounce_ms   : LREAL := 250.0;
    rALM14_VacZone2_TimerHH_ms    : LREAL := 0.0;
    rALM14_VacZone2_TimerH_ms     : LREAL := 0.0;
    rALM14_VacZone2_TimerL_ms     : LREAL := 0.0;
    rALM14_VacZone2_TimerLL_ms    : LREAL := 0.0;
    bALM14_VacZone2_ActHH         : BOOL := FALSE;
    bALM14_VacZone2_ActH          : BOOL := FALSE;
    bALM14_VacZone2_ActL          : BOOL := FALSE;
    bALM14_VacZone2_ActLL         : BOOL := FALSE;
    bALM14_VacZone2_Acked         : BOOL := TRUE;
    bALM14_VacZone2_Shelved       : BOOL := FALSE;
    iALM14_VacZone2_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM15_VacZone3: Vacuum Zone-3 300mm [mbar] *)
    rALM15_VacZone3_HH_SP         : LREAL := 50.0;
    rALM15_VacZone3_H_SP          : LREAL := -400.0;
    rALM15_VacZone3_L_SP          : LREAL := -950.0;
    rALM15_VacZone3_LL_SP         : LREAL := -1010.0;
    rALM15_VacZone3_Deadband      : LREAL := 15.0;
    rALM15_VacZone3_Debounce_ms   : LREAL := 250.0;
    rALM15_VacZone3_TimerHH_ms    : LREAL := 0.0;
    rALM15_VacZone3_TimerH_ms     : LREAL := 0.0;
    rALM15_VacZone3_TimerL_ms     : LREAL := 0.0;
    rALM15_VacZone3_TimerLL_ms    : LREAL := 0.0;
    bALM15_VacZone3_ActHH         : BOOL := FALSE;
    bALM15_VacZone3_ActH          : BOOL := FALSE;
    bALM15_VacZone3_ActL          : BOOL := FALSE;
    bALM15_VacZone3_ActLL         : BOOL := FALSE;
    bALM15_VacZone3_Acked         : BOOL := TRUE;
    bALM15_VacZone3_Shelved       : BOOL := FALSE;
    iALM15_VacZone3_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM16_CDAPurgeFlow: CDA Shroud Purge Flow [SLM] *)
    rALM16_CDAPurgeFlow_HH_SP         : LREAL := 35.0;
    rALM16_CDAPurgeFlow_H_SP          : LREAL := 25.0;
    rALM16_CDAPurgeFlow_L_SP          : LREAL := 6.0;
    rALM16_CDAPurgeFlow_LL_SP         : LREAL := 2.5;
    rALM16_CDAPurgeFlow_Deadband      : LREAL := 0.8;
    rALM16_CDAPurgeFlow_Debounce_ms   : LREAL := 600.0;
    rALM16_CDAPurgeFlow_TimerHH_ms    : LREAL := 0.0;
    rALM16_CDAPurgeFlow_TimerH_ms     : LREAL := 0.0;
    rALM16_CDAPurgeFlow_TimerL_ms     : LREAL := 0.0;
    rALM16_CDAPurgeFlow_TimerLL_ms    : LREAL := 0.0;
    bALM16_CDAPurgeFlow_ActHH         : BOOL := FALSE;
    bALM16_CDAPurgeFlow_ActH          : BOOL := FALSE;
    bALM16_CDAPurgeFlow_ActL          : BOOL := FALSE;
    bALM16_CDAPurgeFlow_ActLL         : BOOL := FALSE;
    bALM16_CDAPurgeFlow_Acked         : BOOL := TRUE;
    bALM16_CDAPurgeFlow_Shelved       : BOOL := FALSE;
    iALM16_CDAPurgeFlow_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM17_DewPoint: Chamber Dew Point [deg C] *)
    rALM17_DewPoint_HH_SP         : LREAL := -15.0;
    rALM17_DewPoint_H_SP          : LREAL := -30.0;
    rALM17_DewPoint_L_SP          : LREAL := -75.0;
    rALM17_DewPoint_LL_SP         : LREAL := -85.0;
    rALM17_DewPoint_Deadband      : LREAL := 2.0;
    rALM17_DewPoint_Debounce_ms   : LREAL := 1500.0;
    rALM17_DewPoint_TimerHH_ms    : LREAL := 0.0;
    rALM17_DewPoint_TimerH_ms     : LREAL := 0.0;
    rALM17_DewPoint_TimerL_ms     : LREAL := 0.0;
    rALM17_DewPoint_TimerLL_ms    : LREAL := 0.0;
    bALM17_DewPoint_ActHH         : BOOL := FALSE;
    bALM17_DewPoint_ActH          : BOOL := FALSE;
    bALM17_DewPoint_ActL          : BOOL := FALSE;
    bALM17_DewPoint_ActLL         : BOOL := FALSE;
    bALM17_DewPoint_Acked         : BOOL := TRUE;
    bALM17_DewPoint_Shelved       : BOOL := FALSE;
    iALM17_DewPoint_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM18_CleanroomVel: FFU Laminar Flow [m/s] *)
    rALM18_CleanroomVel_HH_SP         : LREAL := 0.75;
    rALM18_CleanroomVel_H_SP          : LREAL := 0.60;
    rALM18_CleanroomVel_L_SP          : LREAL := 0.36;
    rALM18_CleanroomVel_LL_SP         : LREAL := 0.28;
    rALM18_CleanroomVel_Deadband      : LREAL := 0.02;
    rALM18_CleanroomVel_Debounce_ms   : LREAL := 800.0;
    rALM18_CleanroomVel_TimerHH_ms    : LREAL := 0.0;
    rALM18_CleanroomVel_TimerH_ms     : LREAL := 0.0;
    rALM18_CleanroomVel_TimerL_ms     : LREAL := 0.0;
    rALM18_CleanroomVel_TimerLL_ms    : LREAL := 0.0;
    bALM18_CleanroomVel_ActHH         : BOOL := FALSE;
    bALM18_CleanroomVel_ActH          : BOOL := FALSE;
    bALM18_CleanroomVel_ActL          : BOOL := FALSE;
    bALM18_CleanroomVel_ActLL         : BOOL := FALSE;
    bALM18_CleanroomVel_Acked         : BOOL := TRUE;
    bALM18_CleanroomVel_Shelved       : BOOL := FALSE;
    iALM18_CleanroomVel_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM19_CleanroomDP: Cleanroom Enclosure dP [Pa] *)
    rALM19_CleanroomDP_HH_SP         : LREAL := 50.0;
    rALM19_CleanroomDP_H_SP          : LREAL := 35.0;
    rALM19_CleanroomDP_L_SP          : LREAL := 7.0;
    rALM19_CleanroomDP_LL_SP         : LREAL := 3.5;
    rALM19_CleanroomDP_Deadband      : LREAL := 1.0;
    rALM19_CleanroomDP_Debounce_ms   : LREAL := 800.0;
    rALM19_CleanroomDP_TimerHH_ms    : LREAL := 0.0;
    rALM19_CleanroomDP_TimerH_ms     : LREAL := 0.0;
    rALM19_CleanroomDP_TimerL_ms     : LREAL := 0.0;
    rALM19_CleanroomDP_TimerLL_ms    : LREAL := 0.0;
    bALM19_CleanroomDP_ActHH         : BOOL := FALSE;
    bALM19_CleanroomDP_ActH          : BOOL := FALSE;
    bALM19_CleanroomDP_ActL          : BOOL := FALSE;
    bALM19_CleanroomDP_ActLL         : BOOL := FALSE;
    bALM19_CleanroomDP_Acked         : BOOL := TRUE;
    bALM19_CleanroomDP_Shelved       : BOOL := FALSE;
    iALM19_CleanroomDP_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM20_ParticleCnt: ISO Class 1 Particles [/m3] *)
    rALM20_ParticleCnt_HH_SP         : LREAL := 10.0;
    rALM20_ParticleCnt_H_SP          : LREAL := 6.0;
    rALM20_ParticleCnt_L_SP          : LREAL := -0.5;
    rALM20_ParticleCnt_LL_SP         : LREAL := -1.0;
    rALM20_ParticleCnt_Deadband      : LREAL := 0.5;
    rALM20_ParticleCnt_Debounce_ms   : LREAL := 1000.0;
    rALM20_ParticleCnt_TimerHH_ms    : LREAL := 0.0;
    rALM20_ParticleCnt_TimerH_ms     : LREAL := 0.0;
    rALM20_ParticleCnt_TimerL_ms     : LREAL := 0.0;
    rALM20_ParticleCnt_TimerLL_ms    : LREAL := 0.0;
    bALM20_ParticleCnt_ActHH         : BOOL := FALSE;
    bALM20_ParticleCnt_ActH          : BOOL := FALSE;
    bALM20_ParticleCnt_ActL          : BOOL := FALSE;
    bALM20_ParticleCnt_ActLL         : BOOL := FALSE;
    bALM20_ParticleCnt_Acked         : BOOL := TRUE;
    bALM20_ParticleCnt_Shelved       : BOOL := FALSE;
    iALM20_ParticleCnt_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM21_ESDIonizer: ESD Ionizer Offset [V] *)
    rALM21_ESDIonizer_HH_SP         : LREAL := 25.0;
    rALM21_ESDIonizer_H_SP          : LREAL := 10.0;
    rALM21_ESDIonizer_L_SP          : LREAL := -10.0;
    rALM21_ESDIonizer_LL_SP         : LREAL := -25.0;
    rALM21_ESDIonizer_Deadband      : LREAL := 1.5;
    rALM21_ESDIonizer_Debounce_ms   : LREAL := 500.0;
    rALM21_ESDIonizer_TimerHH_ms    : LREAL := 0.0;
    rALM21_ESDIonizer_TimerH_ms     : LREAL := 0.0;
    rALM21_ESDIonizer_TimerL_ms     : LREAL := 0.0;
    rALM21_ESDIonizer_TimerLL_ms    : LREAL := 0.0;
    bALM21_ESDIonizer_ActHH         : BOOL := FALSE;
    bALM21_ESDIonizer_ActH          : BOOL := FALSE;
    bALM21_ESDIonizer_ActL          : BOOL := FALSE;
    bALM21_ESDIonizer_ActLL         : BOOL := FALSE;
    bALM21_ESDIonizer_Acked         : BOOL := TRUE;
    bALM21_ESDIonizer_Shelved       : BOOL := FALSE;
    iALM21_ESDIonizer_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM22_PeltierZ1Curr: Peltier Zone-1 Current [A] *)
    rALM22_PeltierZ1Curr_HH_SP         : LREAL := 19.5;
    rALM22_PeltierZ1Curr_H_SP          : LREAL := 17.5;
    rALM22_PeltierZ1Curr_L_SP          : LREAL := -17.5;
    rALM22_PeltierZ1Curr_LL_SP         : LREAL := -19.5;
    rALM22_PeltierZ1Curr_Deadband      : LREAL := 0.4;
    rALM22_PeltierZ1Curr_Debounce_ms   : LREAL := 200.0;
    rALM22_PeltierZ1Curr_TimerHH_ms    : LREAL := 0.0;
    rALM22_PeltierZ1Curr_TimerH_ms     : LREAL := 0.0;
    rALM22_PeltierZ1Curr_TimerL_ms     : LREAL := 0.0;
    rALM22_PeltierZ1Curr_TimerLL_ms    : LREAL := 0.0;
    bALM22_PeltierZ1Curr_ActHH         : BOOL := FALSE;
    bALM22_PeltierZ1Curr_ActH          : BOOL := FALSE;
    bALM22_PeltierZ1Curr_ActL          : BOOL := FALSE;
    bALM22_PeltierZ1Curr_ActLL         : BOOL := FALSE;
    bALM22_PeltierZ1Curr_Acked         : BOOL := TRUE;
    bALM22_PeltierZ1Curr_Shelved       : BOOL := FALSE;
    iALM22_PeltierZ1Curr_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM23_ScrubLength: Probe Scrub Length [um] *)
    rALM23_ScrubLength_HH_SP         : LREAL := 35.0;
    rALM23_ScrubLength_H_SP          : LREAL := 26.0;
    rALM23_ScrubLength_L_SP          : LREAL := 10.0;
    rALM23_ScrubLength_LL_SP         : LREAL := 5.0;
    rALM23_ScrubLength_Deadband      : LREAL := 1.0;
    rALM23_ScrubLength_Debounce_ms   : LREAL := 100.0;
    rALM23_ScrubLength_TimerHH_ms    : LREAL := 0.0;
    rALM23_ScrubLength_TimerH_ms     : LREAL := 0.0;
    rALM23_ScrubLength_TimerL_ms     : LREAL := 0.0;
    rALM23_ScrubLength_TimerLL_ms    : LREAL := 0.0;
    bALM23_ScrubLength_ActHH         : BOOL := FALSE;
    bALM23_ScrubLength_ActH          : BOOL := FALSE;
    bALM23_ScrubLength_ActL          : BOOL := FALSE;
    bALM23_ScrubLength_ActLL         : BOOL := FALSE;
    bALM23_ScrubLength_Acked         : BOOL := TRUE;
    bALM23_ScrubLength_Shelved       : BOOL := FALSE;
    iALM23_ScrubLength_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* ALM24_WaferBow: Estimated Wafer Bow [um] *)
    rALM24_WaferBow_HH_SP         : LREAL := 40.0;
    rALM24_WaferBow_H_SP          : LREAL := 20.0;
    rALM24_WaferBow_L_SP          : LREAL := -20.0;
    rALM24_WaferBow_LL_SP         : LREAL := -40.0;
    rALM24_WaferBow_Deadband      : LREAL := 1.5;
    rALM24_WaferBow_Debounce_ms   : LREAL := 400.0;
    rALM24_WaferBow_TimerHH_ms    : LREAL := 0.0;
    rALM24_WaferBow_TimerH_ms     : LREAL := 0.0;
    rALM24_WaferBow_TimerL_ms     : LREAL := 0.0;
    rALM24_WaferBow_TimerLL_ms    : LREAL := 0.0;
    bALM24_WaferBow_ActHH         : BOOL := FALSE;
    bALM24_WaferBow_ActH          : BOOL := FALSE;
    bALM24_WaferBow_ActL          : BOOL := FALSE;
    bALM24_WaferBow_ActLL         : BOOL := FALSE;
    bALM24_WaferBow_Acked         : BOOL := TRUE;
    bALM24_WaferBow_Shelved       : BOOL := FALSE;
    iALM24_WaferBow_ISAState      : INT := 0;               (* 0=Norm, 1=UnackAlm, 2=AckAlm, 3=RTN_Unack, 4=Shelved *)

    (* === 8. ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK VARIABLES === *)
    rSIF_EStopDisc_ms        : LREAL := 0.0;       (* Dual-channel E-Stop discrepancy timer [ms] *)
    rSIF_GuardDisc_ms        : LREAL := 0.0;       (* Dual-channel Guard Door discrepancy timer [ms] *)
    rSIF_ThermDisc_ms        : LREAL := 0.0;       (* Dual-channel Thermal Fuse discrepancy timer [ms] *)
    rSIF_LeakDisc_ms         : LREAL := 0.0;       (* Dual-channel Coolant Leak discrepancy timer [ms] *)
    bSIF_EStopLatched        : BOOL := FALSE;      (* Cat 4 E-Stop fault latch *)
    bSIF_GuardLatched        : BOOL := FALSE;      (* Cat 4 Guard Door fault latch *)
    bSIF_ThermLatched        : BOOL := FALSE;      (* Cat 4 Thermal Cutoff fault latch *)
    bSIF_LeakLatched         : BOOL := FALSE;      (* Cat 4 Coolant Leak fault latch *)
    bSIF_CrushLatched        : BOOL := FALSE;      (* Piezo over-force >120N hard crush latch *)
    bSIF_CleanroomLatched    : BOOL := FALSE;      (* Class 1 cleanroom pressure/velocity latch *)
    bSIF_ResetPrev           : BOOL := FALSE;      (* Edge detector for safety reset PB *)
    bSIF_GlobalSafeTrip      : BOOL := FALSE;      (* Consolidated Cat 4 PL e trip bit *)

    (* === 9. ROLLING 50-WAFER SPC Cpk BUFFERS & LOOP INDICES === *)
    arrSPC_Force_N           : ARRAY[1..50] OF LREAL; (* Rolling 50-wafer contact force [N] *)
    arrSPC_Scrub_um          : ARRAY[1..50] OF LREAL; (* Rolling 50-wafer scrub length [um] *)
    arrSPC_ThermalDT_degC    : ARRAY[1..50] OF LREAL; (* Rolling 50-wafer chuck dT [deg C] *)
    arrSPC_RepeatXY_um       : ARRAY[1..50] OF LREAL; (* Rolling 50-wafer XY error [um] *)
    iSPC_WriteIdx            : INT := 1;              (* Circular buffer write index [1..50] *)
    iSPC_SampleCount         : INT := 0;              (* Valid samples accumulated [0..50] *)
    bWaferDonePulsePrev      : BOOL := FALSE;         (* Wafer completion edge detector *)
    rSPC_Mean                : LREAL := 0.0;
    rSPC_SumSq               : LREAL := 0.0;
    rSPC_StdDev              : LREAL := 0.0;
    rSPC_Cpu                 : LREAL := 0.0;
    rSPC_Cpl                 : LREAL := 0.0;
    iIdx1                    : INT := 0;
    iIdx2                    : INT := 0;
    iIdx3                    : INT := 0;
    rTmp1                    : LREAL := 0.0;
    rTmp2                    : LREAL := 0.0;
    rTmp3                    : LREAL := 0.0;
    rTmp4                    : LREAL := 0.0;
    rTmp5                    : LREAL := 0.0;
    rTmp6                    : LREAL := 0.0;
END_VAR

(* ============================================================================ *)
(* PHASE 0: DETERMINISTIC FIRST-SCAN MATRIX, KINEMATIC & SPC INITIALIZATION     *)
(* ============================================================================ *)
IF rScanTime_s < 0.0005 THEN
    rDt := 0.0005; (* Lower scan clamp 0.5 [ms] *)
ELSIF rScanTime_s > 0.020 THEN
    rDt := 0.020;  (* Upper scan clamp 20.0 [ms] *)
ELSE
    rDt := rScanTime_s;
END_IF;

IF NOT bInitialized THEN
    (* --- 0.1 Initialize 8x8 Discrete State-Space System Matrix A (Ts = 2 [ms]) --- *)
    (* State Mapping: x1=T_core[degC], x2=T_mid[degC], x3=T_edge[degC], x4=WaferBow[um], *)
    (*                x5=HexErrX[um], x6=HexErrY[um], x7=PiezoDeflZ[um], x8=Force[N]     *)
    arrA[1, 1] := 0.998200;
    arrA[1, 2] := 0.001400;
    arrA[1, 3] := 0.000100;
    arrA[1, 4] := 0.000000;
    arrA[1, 5] := 0.000000;
    arrA[1, 6] := 0.000000;
    arrA[1, 7] := 0.000000;
    arrA[1, 8] := -0.000200;
    arrA[2, 1] := 0.001200;
    arrA[2, 2] := 0.997400;
    arrA[2, 3] := 0.001100;
    arrA[2, 4] := 0.000000;
    arrA[2, 5] := 0.000000;
    arrA[2, 6] := 0.000000;
    arrA[2, 7] := 0.000000;
    arrA[2, 8] := -0.000100;
    arrA[3, 1] := 0.000200;
    arrA[3, 2] := 0.001300;
    arrA[3, 3] := 0.997900;
    arrA[3, 4] := 0.000000;
    arrA[3, 5] := 0.000000;
    arrA[3, 6] := 0.000000;
    arrA[3, 7] := 0.000000;
    arrA[3, 8] := 0.000000;
    arrA[4, 1] := 0.014500;
    arrA[4, 2] := -0.004000;
    arrA[4, 3] := -0.010500;
    arrA[4, 4] := 0.992000;
    arrA[4, 5] := 0.000000;
    arrA[4, 6] := 0.000000;
    arrA[4, 7] := 0.001200;
    arrA[4, 8] := -0.003500;
    arrA[5, 1] := 0.000400;
    arrA[5, 2] := 0.000200;
    arrA[5, 3] := -0.000600;
    arrA[5, 4] := 0.002500;
    arrA[5, 5] := 0.915000;
    arrA[5, 6] := 0.004500;
    arrA[5, 7] := 0.000000;
    arrA[5, 8] := 0.001800;
    arrA[6, 1] := 0.000400;
    arrA[6, 2] := 0.000200;
    arrA[6, 3] := -0.000600;
    arrA[6, 4] := 0.002500;
    arrA[6, 5] := -0.004500;
    arrA[6, 6] := 0.915000;
    arrA[6, 7] := 0.000000;
    arrA[6, 8] := 0.001800;
    arrA[7, 1] := 0.000800;
    arrA[7, 2] := 0.000300;
    arrA[7, 3] := 0.000100;
    arrA[7, 4] := 0.008000;
    arrA[7, 5] := 0.000000;
    arrA[7, 6] := 0.000000;
    arrA[7, 7] := 0.885000;
    arrA[7, 8] := -0.024000;
    arrA[8, 1] := 0.000000;
    arrA[8, 2] := 0.000000;
    arrA[8, 3] := 0.000000;
    arrA[8, 4] := 0.012000;
    arrA[8, 5] := 0.000000;
    arrA[8, 6] := 0.000000;
    arrA[8, 7] := 0.185000;
    arrA[8, 8] := 0.862000;

    (* --- 0.2 Initialize 8x6 Discrete Control Input Matrix B --- *)
    (* u1=PeltierZ1[A], u2=PeltierZ2[A], u3=PeltierZ3[A], u4=HexVelX[mm/s], u5=HexVelY[mm/s], u6=PiezoZ[V] *)
    arrB[1, 1] := 0.018500;
    arrB[1, 2] := 0.002200;
    arrB[1, 3] := 0.000300;
    arrB[1, 4] := 0.000000;
    arrB[1, 5] := 0.000000;
    arrB[1, 6] := 0.000000;
    arrB[2, 1] := 0.002100;
    arrB[2, 2] := 0.017800;
    arrB[2, 3] := 0.002400;
    arrB[2, 4] := 0.000000;
    arrB[2, 5] := 0.000000;
    arrB[2, 6] := 0.000000;
    arrB[3, 1] := 0.000400;
    arrB[3, 2] := 0.002500;
    arrB[3, 3] := 0.019200;
    arrB[3, 4] := 0.000000;
    arrB[3, 5] := 0.000000;
    arrB[3, 6] := 0.000000;
    arrB[4, 1] := 0.001100;
    arrB[4, 2] := -0.000300;
    arrB[4, 3] := -0.000900;
    arrB[4, 4] := 0.000000;
    arrB[4, 5] := 0.000000;
    arrB[4, 6] := 0.000800;
    arrB[5, 1] := 0.000000;
    arrB[5, 2] := 0.000000;
    arrB[5, 3] := 0.000000;
    arrB[5, 4] := -1.850000;
    arrB[5, 5] := 0.012000;
    arrB[5, 6] := 0.000000;
    arrB[6, 1] := 0.000000;
    arrB[6, 2] := 0.000000;
    arrB[6, 3] := 0.000000;
    arrB[6, 4] := 0.012000;
    arrB[6, 5] := -1.850000;
    arrB[6, 6] := 0.000000;
    arrB[7, 1] := 0.000000;
    arrB[7, 2] := 0.000000;
    arrB[7, 3] := 0.000000;
    arrB[7, 4] := 0.000000;
    arrB[7, 5] := 0.000000;
    arrB[7, 6] := 0.095000;
    arrB[8, 1] := 0.000000;
    arrB[8, 2] := 0.000000;
    arrB[8, 3] := 0.000000;
    arrB[8, 4] := 0.000000;
    arrB[8, 5] := 0.000000;
    arrB[8, 6] := 0.072000;

    (* --- 0.3 Initialize 8x4 Disturbance Matrix Ew --- *)
    (* w1=CoolantTemp[degC], w2=AmbientTemp[degC], w3=ProbeCardTemp[degC], w4=VacPressNorm[bar] *)
    arrEw[1, 1] := 0.001200;
    arrEw[1, 2] := 0.000200;
    arrEw[1, 3] := 0.000400;
    arrEw[1, 4] := -0.001500;
    arrEw[2, 1] := 0.001400;
    arrEw[2, 2] := 0.000300;
    arrEw[2, 3] := 0.000200;
    arrEw[2, 4] := -0.001200;
    arrEw[3, 1] := 0.001600;
    arrEw[3, 2] := 0.000800;
    arrEw[3, 3] := 0.000100;
    arrEw[3, 4] := -0.000900;
    arrEw[4, 1] := 0.000200;
    arrEw[4, 2] := 0.000100;
    arrEw[4, 3] := 0.000500;
    arrEw[4, 4] := 0.004000;
    arrEw[5, 1] := 0.000000;
    arrEw[5, 2] := 0.000300;
    arrEw[5, 3] := 0.000100;
    arrEw[5, 4] := 0.000000;
    arrEw[6, 1] := 0.000000;
    arrEw[6, 2] := 0.000300;
    arrEw[6, 3] := 0.000100;
    arrEw[6, 4] := 0.000000;
    arrEw[7, 1] := 0.000000;
    arrEw[7, 2] := 0.000100;
    arrEw[7, 3] := 0.000200;
    arrEw[7, 4] := 0.001500;
    arrEw[8, 1] := 0.000000;
    arrEw[8, 2] := 0.000000;
    arrEw[8, 3] := 0.000400;
    arrEw[8, 4] := 0.002200;

    (* --- 0.4 Initialize 8x8 Output Matrix C, Feedthrough D, and Observer Gain L --- *)
    arrC[1, 1] := 1.000000;
    arrL_Obs[1, 1] := 0.420000;
    arrC[1, 2] := 0.000000;
    arrL_Obs[1, 2] := 0.025000;
    arrC[1, 3] := 0.000000;
    arrL_Obs[1, 3] := 0.000000;
    arrC[1, 4] := 0.000000;
    arrL_Obs[1, 4] := 0.000000;
    arrC[1, 5] := 0.000000;
    arrL_Obs[1, 5] := 0.000000;
    arrC[1, 6] := 0.000000;
    arrL_Obs[1, 6] := 0.000000;
    arrC[1, 7] := 0.000000;
    arrL_Obs[1, 7] := 0.000000;
    arrC[1, 8] := 0.000000;
    arrL_Obs[1, 8] := 0.000000;
    arrC[2, 1] := 0.000000;
    arrL_Obs[2, 1] := 0.025000;
    arrC[2, 2] := 1.000000;
    arrL_Obs[2, 2] := 0.420000;
    arrC[2, 3] := 0.000000;
    arrL_Obs[2, 3] := 0.025000;
    arrC[2, 4] := 0.000000;
    arrL_Obs[2, 4] := 0.000000;
    arrC[2, 5] := 0.000000;
    arrL_Obs[2, 5] := 0.000000;
    arrC[2, 6] := 0.000000;
    arrL_Obs[2, 6] := 0.000000;
    arrC[2, 7] := 0.000000;
    arrL_Obs[2, 7] := 0.000000;
    arrC[2, 8] := 0.000000;
    arrL_Obs[2, 8] := 0.000000;
    arrC[3, 1] := 0.000000;
    arrL_Obs[3, 1] := 0.000000;
    arrC[3, 2] := 0.000000;
    arrL_Obs[3, 2] := 0.025000;
    arrC[3, 3] := 1.000000;
    arrL_Obs[3, 3] := 0.420000;
    arrC[3, 4] := 0.000000;
    arrL_Obs[3, 4] := 0.025000;
    arrC[3, 5] := 0.000000;
    arrL_Obs[3, 5] := 0.000000;
    arrC[3, 6] := 0.000000;
    arrL_Obs[3, 6] := 0.000000;
    arrC[3, 7] := 0.000000;
    arrL_Obs[3, 7] := 0.000000;
    arrC[3, 8] := 0.000000;
    arrL_Obs[3, 8] := 0.000000;
    arrC[4, 1] := 0.015000;
    arrL_Obs[4, 1] := 0.000000;
    arrC[4, 2] := 0.000000;
    arrL_Obs[4, 2] := 0.000000;
    arrC[4, 3] := 0.000000;
    arrL_Obs[4, 3] := 0.025000;
    arrC[4, 4] := 1.000000;
    arrL_Obs[4, 4] := 0.420000;
    arrC[4, 5] := 0.000000;
    arrL_Obs[4, 5] := 0.025000;
    arrC[4, 6] := 0.000000;
    arrL_Obs[4, 6] := 0.000000;
    arrC[4, 7] := 0.000000;
    arrL_Obs[4, 7] := 0.000000;
    arrC[4, 8] := 0.000000;
    arrL_Obs[4, 8] := 0.000000;
    arrC[5, 1] := 0.000000;
    arrL_Obs[5, 1] := 0.000000;
    arrC[5, 2] := 0.000000;
    arrL_Obs[5, 2] := 0.000000;
    arrC[5, 3] := 0.000000;
    arrL_Obs[5, 3] := 0.000000;
    arrC[5, 4] := 0.000000;
    arrL_Obs[5, 4] := 0.025000;
    arrC[5, 5] := 1.000000;
    arrL_Obs[5, 5] := 0.420000;
    arrC[5, 6] := 0.000000;
    arrL_Obs[5, 6] := 0.025000;
    arrC[5, 7] := 0.000000;
    arrL_Obs[5, 7] := 0.000000;
    arrC[5, 8] := 0.000000;
    arrL_Obs[5, 8] := 0.000000;
    arrC[6, 1] := 0.000000;
    arrL_Obs[6, 1] := 0.000000;
    arrC[6, 2] := 0.000000;
    arrL_Obs[6, 2] := 0.000000;
    arrC[6, 3] := 0.000000;
    arrL_Obs[6, 3] := 0.000000;
    arrC[6, 4] := 0.000000;
    arrL_Obs[6, 4] := 0.000000;
    arrC[6, 5] := 0.000000;
    arrL_Obs[6, 5] := 0.025000;
    arrC[6, 6] := 1.000000;
    arrL_Obs[6, 6] := 0.420000;
    arrC[6, 7] := 0.000000;
    arrL_Obs[6, 7] := 0.025000;
    arrC[6, 8] := 0.000000;
    arrL_Obs[6, 8] := 0.000000;
    arrC[7, 1] := 0.000000;
    arrL_Obs[7, 1] := 0.000000;
    arrC[7, 2] := 0.000000;
    arrL_Obs[7, 2] := 0.000000;
    arrC[7, 3] := 0.000000;
    arrL_Obs[7, 3] := 0.000000;
    arrC[7, 4] := 0.000000;
    arrL_Obs[7, 4] := 0.000000;
    arrC[7, 5] := 0.000000;
    arrL_Obs[7, 5] := 0.000000;
    arrC[7, 6] := 0.000000;
    arrL_Obs[7, 6] := 0.025000;
    arrC[7, 7] := 1.000000;
    arrL_Obs[7, 7] := 0.420000;
    arrC[7, 8] := 0.000000;
    arrL_Obs[7, 8] := 0.025000;
    arrC[8, 1] := 0.000000;
    arrL_Obs[8, 1] := 0.000000;
    arrC[8, 2] := 0.000000;
    arrL_Obs[8, 2] := 0.000000;
    arrC[8, 3] := 0.000000;
    arrL_Obs[8, 3] := 0.000000;
    arrC[8, 4] := 0.000000;
    arrL_Obs[8, 4] := 0.000000;
    arrC[8, 5] := 0.000000;
    arrL_Obs[8, 5] := 0.000000;
    arrC[8, 6] := 0.000000;
    arrL_Obs[8, 6] := 0.000000;
    arrC[8, 7] := 0.000000;
    arrL_Obs[8, 7] := 0.025000;
    arrC[8, 8] := 1.000000;
    arrL_Obs[8, 8] := 0.420000;
    arrD[1, 1] := 0.002000;
    arrD[1, 2] := 0.000000;
    arrD[1, 3] := 0.000000;
    arrD[1, 4] := 0.000000;
    arrD[1, 5] := 0.000000;
    arrD[1, 6] := 0.000000;
    arrD[2, 1] := 0.000000;
    arrD[2, 2] := 0.002000;
    arrD[2, 3] := 0.000000;
    arrD[2, 4] := 0.000000;
    arrD[2, 5] := 0.000000;
    arrD[2, 6] := 0.000000;
    arrD[3, 1] := 0.000000;
    arrD[3, 2] := 0.000000;
    arrD[3, 3] := 0.002000;
    arrD[3, 4] := 0.000000;
    arrD[3, 5] := 0.000000;
    arrD[3, 6] := 0.000000;
    arrD[4, 1] := 0.000000;
    arrD[4, 2] := 0.000000;
    arrD[4, 3] := 0.000000;
    arrD[4, 4] := 0.000000;
    arrD[4, 5] := 0.000000;
    arrD[4, 6] := 0.000000;
    arrD[5, 1] := 0.000000;
    arrD[5, 2] := 0.000000;
    arrD[5, 3] := 0.000000;
    arrD[5, 4] := 0.000000;
    arrD[5, 5] := 0.000000;
    arrD[5, 6] := 0.000000;
    arrD[6, 1] := 0.000000;
    arrD[6, 2] := 0.000000;
    arrD[6, 3] := 0.000000;
    arrD[6, 4] := 0.000000;
    arrD[6, 5] := 0.000000;
    arrD[6, 6] := 0.000000;
    arrD[7, 1] := 0.000000;
    arrD[7, 2] := 0.000000;
    arrD[7, 3] := 0.000000;
    arrD[7, 4] := 0.000000;
    arrD[7, 5] := 0.000000;
    arrD[7, 6] := 0.000000;
    arrD[8, 1] := 0.000000;
    arrD[8, 2] := 0.000000;
    arrD[8, 3] := 0.000000;
    arrD[8, 4] := 0.000000;
    arrD[8, 5] := 0.000000;
    arrD[8, 6] := 0.000000;

    (* --- 0.5 Initialize MPC Penalty Matrices Q, R, R_Delta, P_Term & Bounds --- *)
    arrQ[1, 1] := 45.000000;
    arrP_Term[1, 1] := 120.000000;
    arrQ[1, 2] := -8.000000;
    arrP_Term[1, 2] := -15.000000;
    arrQ[1, 3] := 0.000000;
    arrP_Term[1, 3] := 0.000000;
    arrQ[1, 4] := 0.000000;
    arrP_Term[1, 4] := 0.000000;
    arrQ[1, 5] := 0.000000;
    arrP_Term[1, 5] := 0.000000;
    arrQ[1, 6] := 0.000000;
    arrP_Term[1, 6] := 0.000000;
    arrQ[1, 7] := 0.000000;
    arrP_Term[1, 7] := 0.000000;
    arrQ[1, 8] := 0.000000;
    arrP_Term[1, 8] := 0.000000;
    arrQ[2, 1] := -8.000000;
    arrP_Term[2, 1] := -15.000000;
    arrQ[2, 2] := 35.000000;
    arrP_Term[2, 2] := 95.000000;
    arrQ[2, 3] := -8.000000;
    arrP_Term[2, 3] := -15.000000;
    arrQ[2, 4] := 0.000000;
    arrP_Term[2, 4] := 0.000000;
    arrQ[2, 5] := 0.000000;
    arrP_Term[2, 5] := 0.000000;
    arrQ[2, 6] := 0.000000;
    arrP_Term[2, 6] := 0.000000;
    arrQ[2, 7] := 0.000000;
    arrP_Term[2, 7] := 0.000000;
    arrQ[2, 8] := 0.000000;
    arrP_Term[2, 8] := 0.000000;
    arrQ[3, 1] := 0.000000;
    arrP_Term[3, 1] := 0.000000;
    arrQ[3, 2] := -8.000000;
    arrP_Term[3, 2] := -15.000000;
    arrQ[3, 3] := 45.000000;
    arrP_Term[3, 3] := 120.000000;
    arrQ[3, 4] := 0.000000;
    arrP_Term[3, 4] := 0.000000;
    arrQ[3, 5] := 0.000000;
    arrP_Term[3, 5] := 0.000000;
    arrQ[3, 6] := 0.000000;
    arrP_Term[3, 6] := 0.000000;
    arrQ[3, 7] := 0.000000;
    arrP_Term[3, 7] := 0.000000;
    arrQ[3, 8] := 0.000000;
    arrP_Term[3, 8] := 0.000000;
    arrQ[4, 1] := 0.000000;
    arrP_Term[4, 1] := 0.000000;
    arrQ[4, 2] := 0.000000;
    arrP_Term[4, 2] := 0.000000;
    arrQ[4, 3] := 0.000000;
    arrP_Term[4, 3] := 0.000000;
    arrQ[4, 4] := 12.000000;
    arrP_Term[4, 4] := 35.000000;
    arrQ[4, 5] := 0.000000;
    arrP_Term[4, 5] := 0.000000;
    arrQ[4, 6] := 0.000000;
    arrP_Term[4, 6] := 0.000000;
    arrQ[4, 7] := 0.000000;
    arrP_Term[4, 7] := 0.000000;
    arrQ[4, 8] := 0.000000;
    arrP_Term[4, 8] := 0.000000;
    arrQ[5, 1] := 0.000000;
    arrP_Term[5, 1] := 0.000000;
    arrQ[5, 2] := 0.000000;
    arrP_Term[5, 2] := 0.000000;
    arrQ[5, 3] := 0.000000;
    arrP_Term[5, 3] := 0.000000;
    arrQ[5, 4] := 0.000000;
    arrP_Term[5, 4] := 0.000000;
    arrQ[5, 5] := 280.000000;
    arrP_Term[5, 5] := 620.000000;
    arrQ[5, 6] := 0.000000;
    arrP_Term[5, 6] := 0.000000;
    arrQ[5, 7] := 0.000000;
    arrP_Term[5, 7] := 0.000000;
    arrQ[5, 8] := 0.000000;
    arrP_Term[5, 8] := 0.000000;
    arrQ[6, 1] := 0.000000;
    arrP_Term[6, 1] := 0.000000;
    arrQ[6, 2] := 0.000000;
    arrP_Term[6, 2] := 0.000000;
    arrQ[6, 3] := 0.000000;
    arrP_Term[6, 3] := 0.000000;
    arrQ[6, 4] := 0.000000;
    arrP_Term[6, 4] := 0.000000;
    arrQ[6, 5] := 0.000000;
    arrP_Term[6, 5] := 0.000000;
    arrQ[6, 6] := 280.000000;
    arrP_Term[6, 6] := 620.000000;
    arrQ[6, 7] := 0.000000;
    arrP_Term[6, 7] := 0.000000;
    arrQ[6, 8] := 0.000000;
    arrP_Term[6, 8] := 0.000000;
    arrQ[7, 1] := 0.000000;
    arrP_Term[7, 1] := 0.000000;
    arrQ[7, 2] := 0.000000;
    arrP_Term[7, 2] := 0.000000;
    arrQ[7, 3] := 0.000000;
    arrP_Term[7, 3] := 0.000000;
    arrQ[7, 4] := 0.000000;
    arrP_Term[7, 4] := 0.000000;
    arrQ[7, 5] := 0.000000;
    arrP_Term[7, 5] := 0.000000;
    arrQ[7, 6] := 0.000000;
    arrP_Term[7, 6] := 0.000000;
    arrQ[7, 7] := 65.000000;
    arrP_Term[7, 7] := 145.000000;
    arrQ[7, 8] := 0.000000;
    arrP_Term[7, 8] := 0.000000;
    arrQ[8, 1] := 0.000000;
    arrP_Term[8, 1] := 0.000000;
    arrQ[8, 2] := 0.000000;
    arrP_Term[8, 2] := 0.000000;
    arrQ[8, 3] := 0.000000;
    arrP_Term[8, 3] := 0.000000;
    arrQ[8, 4] := 0.000000;
    arrP_Term[8, 4] := 0.000000;
    arrQ[8, 5] := 0.000000;
    arrP_Term[8, 5] := 0.000000;
    arrQ[8, 6] := 0.000000;
    arrP_Term[8, 6] := 0.000000;
    arrQ[8, 7] := 0.000000;
    arrP_Term[8, 7] := 0.000000;
    arrQ[8, 8] := 110.000000;
    arrP_Term[8, 8] := 240.000000;
    arrR[1, 1] := 0.250000;
    arrR_Delta[1, 1] := 1.200000;
    arrR[1, 2] := 0.000000;
    arrR_Delta[1, 2] := 0.000000;
    arrR[1, 3] := 0.000000;
    arrR_Delta[1, 3] := 0.000000;
    arrR[1, 4] := 0.000000;
    arrR_Delta[1, 4] := 0.000000;
    arrR[1, 5] := 0.000000;
    arrR_Delta[1, 5] := 0.000000;
    arrR[1, 6] := 0.000000;
    arrR_Delta[1, 6] := 0.000000;
    arrU_Min[1] := -18.0000;
    arrU_Max[1] := 18.0000;
    arrDU_Max[1] := 1.5000;
    arrU_Act[1] := 0.0;
    arrU_Prev[1] := 0.0;
    arrR[2, 1] := 0.000000;
    arrR_Delta[2, 1] := 0.000000;
    arrR[2, 2] := 0.250000;
    arrR_Delta[2, 2] := 1.200000;
    arrR[2, 3] := 0.000000;
    arrR_Delta[2, 3] := 0.000000;
    arrR[2, 4] := 0.000000;
    arrR_Delta[2, 4] := 0.000000;
    arrR[2, 5] := 0.000000;
    arrR_Delta[2, 5] := 0.000000;
    arrR[2, 6] := 0.000000;
    arrR_Delta[2, 6] := 0.000000;
    arrU_Min[2] := -18.0000;
    arrU_Max[2] := 18.0000;
    arrDU_Max[2] := 1.5000;
    arrU_Act[2] := 0.0;
    arrU_Prev[2] := 0.0;
    arrR[3, 1] := 0.000000;
    arrR_Delta[3, 1] := 0.000000;
    arrR[3, 2] := 0.000000;
    arrR_Delta[3, 2] := 0.000000;
    arrR[3, 3] := 0.250000;
    arrR_Delta[3, 3] := 1.200000;
    arrR[3, 4] := 0.000000;
    arrR_Delta[3, 4] := 0.000000;
    arrR[3, 5] := 0.000000;
    arrR_Delta[3, 5] := 0.000000;
    arrR[3, 6] := 0.000000;
    arrR_Delta[3, 6] := 0.000000;
    arrU_Min[3] := -18.0000;
    arrU_Max[3] := 18.0000;
    arrDU_Max[3] := 1.5000;
    arrU_Act[3] := 0.0;
    arrU_Prev[3] := 0.0;
    arrR[4, 1] := 0.000000;
    arrR_Delta[4, 1] := 0.000000;
    arrR[4, 2] := 0.000000;
    arrR_Delta[4, 2] := 0.000000;
    arrR[4, 3] := 0.000000;
    arrR_Delta[4, 3] := 0.000000;
    arrR[4, 4] := 1.500000;
    arrR_Delta[4, 4] := 4.500000;
    arrR[4, 5] := 0.000000;
    arrR_Delta[4, 5] := 0.000000;
    arrR[4, 6] := 0.000000;
    arrR_Delta[4, 6] := 0.000000;
    arrU_Min[4] := -25.0000;
    arrU_Max[4] := 25.0000;
    arrDU_Max[4] := 3.0000;
    arrU_Act[4] := 0.0;
    arrU_Prev[4] := 0.0;
    arrR[5, 1] := 0.000000;
    arrR_Delta[5, 1] := 0.000000;
    arrR[5, 2] := 0.000000;
    arrR_Delta[5, 2] := 0.000000;
    arrR[5, 3] := 0.000000;
    arrR_Delta[5, 3] := 0.000000;
    arrR[5, 4] := 0.000000;
    arrR_Delta[5, 4] := 0.000000;
    arrR[5, 5] := 1.500000;
    arrR_Delta[5, 5] := 4.500000;
    arrR[5, 6] := 0.000000;
    arrR_Delta[5, 6] := 0.000000;
    arrU_Min[5] := -25.0000;
    arrU_Max[5] := 25.0000;
    arrDU_Max[5] := 3.0000;
    arrU_Act[5] := 0.0;
    arrU_Prev[5] := 0.0;
    arrR[6, 1] := 0.000000;
    arrR_Delta[6, 1] := 0.000000;
    arrR[6, 2] := 0.000000;
    arrR_Delta[6, 2] := 0.000000;
    arrR[6, 3] := 0.000000;
    arrR_Delta[6, 3] := 0.000000;
    arrR[6, 4] := 0.000000;
    arrR_Delta[6, 4] := 0.000000;
    arrR[6, 5] := 0.000000;
    arrR_Delta[6, 5] := 0.000000;
    arrR[6, 6] := 0.180000;
    arrR_Delta[6, 6] := 0.850000;
    arrU_Min[6] := 0.0000;
    arrU_Max[6] := 150.0000;
    arrDU_Max[6] := 8.0000;
    arrU_Act[6] := 0.0;
    arrU_Prev[6] := 0.0;

    (* --- 0.6 Initialize 6-DOF Hexapod Stewart Platform Joint Geometry (60-deg Symmetric Pairs) --- *)
    arrHexBasePosX[1] := 255970.3440;  arrHexBasePosY[1] := 68587.0470;  arrHexBasePosZ[1] := 0.0;
    arrHexPlatPosX[1] := 199387.7131;  arrHexPlatPosY[1] := 92976.0176;  arrHexPlatPosZ[1] := 0.0;
    arrHexBasePosX[2] := 187383.2970;  arrHexBasePosY[2] := 187383.2970;  arrHexBasePosZ[2] := 0.0;
    arrHexPlatPosX[2] := 180213.4497;  arrHexPlatPosY[2] := 126186.8160;  arrHexPlatPosZ[2] := 0.0;
    arrHexBasePosX[3] := -187383.2970;  arrHexBasePosY[3] := 187383.2970;  arrHexBasePosZ[3] := 0.0;
    arrHexPlatPosX[3] := -180213.4497;  arrHexPlatPosY[3] := 126186.8160;  arrHexPlatPosZ[3] := 0.0;
    arrHexBasePosX[4] := -255970.3440;  arrHexBasePosY[4] := 68587.0470;  arrHexBasePosZ[4] := 0.0;
    arrHexPlatPosX[4] := -199387.7131;  arrHexPlatPosY[4] := 92976.0176;  arrHexPlatPosZ[4] := 0.0;
    arrHexBasePosX[5] := -68587.0470;  arrHexBasePosY[5] := -255970.3440;  arrHexBasePosZ[5] := 0.0;
    arrHexPlatPosX[5] := -19174.2634;  arrHexPlatPosY[5] := -219162.8336;  arrHexPlatPosZ[5] := 0.0;
    arrHexBasePosX[6] := 68587.0470;  arrHexBasePosY[6] := -255970.3440;  arrHexBasePosZ[6] := 0.0;
    arrHexPlatPosX[6] := 19174.2634;  arrHexPlatPosY[6] := -219162.8336;  arrHexPlatPosZ[6] := 0.0;

    (* --- 0.7 Seed State Vector and Rolling 50-Wafer SPC Buffers --- *)
    arrX_Est[1] := rChuckTempCore_ChA_degC;
    arrX_Est[2] := rChuckTempMid_degC;
    arrX_Est[3] := rChuckTempEdge_ChA_degC;
    arrX_Est[4] := 0.0; arrX_Est[5] := 0.0; arrX_Est[6] := 0.0; arrX_Est[7] := 0.0; arrX_Est[8] := 0.0;
    FOR iIdx1 := 1 TO 50 DO
        arrSPC_Force_N[iIdx1] := rRecipeContactForce_N;
        arrSPC_Scrub_um[iIdx1] := rRecipeScrubTarget_um;
        arrSPC_ThermalDT_degC[iIdx1] := 0.12;
        arrSPC_RepeatXY_um[iIdx1] := 0.08;
    END_FOR;
    rTempRampTarget_degC := rChuckTempCore_ChA_degC;
    bInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          AND BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS            *)
(* ============================================================================ *)
(* --- TMR TRIAD T1_CoreT: Thermo-Chuck Zone-1 Core RTD [deg C] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT1_CoreT_RangeErrA := (rChuckTempCore_ChA_degC < rT1_CoreT_MinLim) OR (rChuckTempCore_ChA_degC > rT1_CoreT_MaxLim) OR (ABS(rChuckTempCore_ChA_degC - rT1_CoreT_PrevA) > (15.0 * rDt + rT1_CoreT_DiscTol));
bT1_CoreT_RangeErrB := (rChuckTempCore_ChB_degC < rT1_CoreT_MinLim) OR (rChuckTempCore_ChB_degC > rT1_CoreT_MaxLim) OR (ABS(rChuckTempCore_ChB_degC - rT1_CoreT_PrevB) > (15.0 * rDt + rT1_CoreT_DiscTol));
bT1_CoreT_RangeErrC := (rChuckTempCore_ChC_degC < rT1_CoreT_MinLim) OR (rChuckTempCore_ChC_degC > rT1_CoreT_MaxLim) OR (ABS(rChuckTempCore_ChC_degC - rT1_CoreT_PrevC) > (15.0 * rDt + rT1_CoreT_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT1_CoreT_DiffAB := ABS(rChuckTempCore_ChA_degC - rChuckTempCore_ChB_degC);
rT1_CoreT_DiffBC := ABS(rChuckTempCore_ChB_degC - rChuckTempCore_ChC_degC);
rT1_CoreT_DiffAC := ABS(rChuckTempCore_ChA_degC - rChuckTempCore_ChC_degC);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT1_CoreT_DiffAB > rT1_CoreT_DiscTol) AND (NOT bT1_CoreT_RangeErrA) AND (NOT bT1_CoreT_RangeErrB) THEN
    rT1_CoreT_TimerAB_ms := rT1_CoreT_TimerAB_ms + (rDt * 1000.0);
    IF rT1_CoreT_TimerAB_ms >= rT1_CoreT_DiscDwellLim_ms THEN
        bT1_CoreT_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT1_CoreT_TimerAB_ms := 0.0;
    IF rT1_CoreT_DiffAB <= (rT1_CoreT_DiscTol * 0.5) THEN
        bT1_CoreT_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT1_CoreT_DiffBC > rT1_CoreT_DiscTol) AND (NOT bT1_CoreT_RangeErrB) AND (NOT bT1_CoreT_RangeErrC) THEN
    rT1_CoreT_TimerBC_ms := rT1_CoreT_TimerBC_ms + (rDt * 1000.0);
    IF rT1_CoreT_TimerBC_ms >= rT1_CoreT_DiscDwellLim_ms THEN
        bT1_CoreT_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT1_CoreT_TimerBC_ms := 0.0;
    IF rT1_CoreT_DiffBC <= (rT1_CoreT_DiscTol * 0.5) THEN
        bT1_CoreT_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT1_CoreT_DiffAC > rT1_CoreT_DiscTol) AND (NOT bT1_CoreT_RangeErrA) AND (NOT bT1_CoreT_RangeErrC) THEN
    rT1_CoreT_TimerAC_ms := rT1_CoreT_TimerAC_ms + (rDt * 1000.0);
    IF rT1_CoreT_TimerAC_ms >= rT1_CoreT_DiscDwellLim_ms THEN
        bT1_CoreT_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT1_CoreT_TimerAC_ms := 0.0;
    IF rT1_CoreT_DiffAC <= (rT1_CoreT_DiscTol * 0.5) THEN
        bT1_CoreT_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT1_CoreT_FaultA := bT1_CoreT_RangeErrA OR (bT1_CoreT_DiscLatchAB AND bT1_CoreT_DiscLatchAC AND (NOT bT1_CoreT_DiscLatchBC));
bT1_CoreT_FaultB := bT1_CoreT_RangeErrB OR (bT1_CoreT_DiscLatchAB AND bT1_CoreT_DiscLatchBC AND (NOT bT1_CoreT_DiscLatchAC));
bT1_CoreT_FaultC := bT1_CoreT_RangeErrC OR (bT1_CoreT_DiscLatchBC AND bT1_CoreT_DiscLatchAC AND (NOT bT1_CoreT_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT1_CoreT_FaultA) AND (NOT bT1_CoreT_FaultB) AND (NOT bT1_CoreT_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT1_CoreT_Mode := 3;
    IF ((rChuckTempCore_ChA_degC >= rChuckTempCore_ChB_degC) AND (rChuckTempCore_ChA_degC <= rChuckTempCore_ChC_degC)) OR ((rChuckTempCore_ChA_degC <= rChuckTempCore_ChB_degC) AND (rChuckTempCore_ChA_degC >= rChuckTempCore_ChC_degC)) THEN
        rTmp1 := rChuckTempCore_ChA_degC;
    ELSIF ((rChuckTempCore_ChB_degC >= rChuckTempCore_ChA_degC) AND (rChuckTempCore_ChB_degC <= rChuckTempCore_ChC_degC)) OR ((rChuckTempCore_ChB_degC <= rChuckTempCore_ChA_degC) AND (rChuckTempCore_ChB_degC >= rChuckTempCore_ChC_degC)) THEN
        rTmp1 := rChuckTempCore_ChB_degC;
    ELSE
        rTmp1 := rChuckTempCore_ChC_degC;
    END_IF;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedChuckCore_degC := rTmp1 + rT1_CoreT_BumplessBias;
ELSIF (NOT bT1_CoreT_FaultA) AND (NOT bT1_CoreT_FaultB) AND bT1_CoreT_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT1_CoreT_Mode = 3 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - (0.5 * (rChuckTempCore_ChA_degC + rChuckTempCore_ChB_degC));
    END_IF;
    iT1_CoreT_Mode := 2;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.96;
    rVotedChuckCore_degC := (0.5 * (rChuckTempCore_ChA_degC + rChuckTempCore_ChB_degC)) + rT1_CoreT_BumplessBias;
ELSIF (NOT bT1_CoreT_FaultA) AND bT1_CoreT_FaultB AND (NOT bT1_CoreT_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT1_CoreT_Mode = 3 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - (0.5 * (rChuckTempCore_ChA_degC + rChuckTempCore_ChC_degC));
    END_IF;
    iT1_CoreT_Mode := 2;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.96;
    rVotedChuckCore_degC := (0.5 * (rChuckTempCore_ChA_degC + rChuckTempCore_ChC_degC)) + rT1_CoreT_BumplessBias;
ELSIF bT1_CoreT_FaultA AND (NOT bT1_CoreT_FaultB) AND (NOT bT1_CoreT_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT1_CoreT_Mode = 3 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - (0.5 * (rChuckTempCore_ChB_degC + rChuckTempCore_ChC_degC));
    END_IF;
    iT1_CoreT_Mode := 2;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.96;
    rVotedChuckCore_degC := (0.5 * (rChuckTempCore_ChB_degC + rChuckTempCore_ChC_degC)) + rT1_CoreT_BumplessBias;
ELSIF (NOT bT1_CoreT_FaultA) AND bT1_CoreT_FaultB AND bT1_CoreT_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT1_CoreT_Mode >= 2 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - rChuckTempCore_ChA_degC;
    END_IF;
    iT1_CoreT_Mode := 1;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.98;
    rVotedChuckCore_degC := rChuckTempCore_ChA_degC + rT1_CoreT_BumplessBias;
ELSIF bT1_CoreT_FaultA AND (NOT bT1_CoreT_FaultB) AND bT1_CoreT_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT1_CoreT_Mode >= 2 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - rChuckTempCore_ChB_degC;
    END_IF;
    iT1_CoreT_Mode := 1;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.98;
    rVotedChuckCore_degC := rChuckTempCore_ChB_degC + rT1_CoreT_BumplessBias;
ELSIF bT1_CoreT_FaultA AND bT1_CoreT_FaultB AND (NOT bT1_CoreT_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT1_CoreT_Mode >= 2 THEN
        rT1_CoreT_BumplessBias := rT1_CoreT_PrevVoted - rChuckTempCore_ChC_degC;
    END_IF;
    iT1_CoreT_Mode := 1;
    rT1_CoreT_BumplessBias := rT1_CoreT_BumplessBias * 0.98;
    rVotedChuckCore_degC := rChuckTempCore_ChC_degC + rT1_CoreT_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT1_CoreT_Mode := 0;
    IF (rT1_CoreT_PrevVoted >= rT1_CoreT_MinLim) AND (rT1_CoreT_PrevVoted <= rT1_CoreT_MaxLim) THEN
        rVotedChuckCore_degC := rT1_CoreT_PrevVoted;
    ELSE
        rVotedChuckCore_degC := 25.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT1_CoreT_PrevA := rChuckTempCore_ChA_degC;
rT1_CoreT_PrevB := rChuckTempCore_ChB_degC;
rT1_CoreT_PrevC := rChuckTempCore_ChC_degC;
rT1_CoreT_PrevVoted := rVotedChuckCore_degC;

(* --- TMR TRIAD T2_EdgeT: Thermo-Chuck Zone-3 Edge Guard RTD [deg C] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT2_EdgeT_RangeErrA := (rChuckTempEdge_ChA_degC < rT2_EdgeT_MinLim) OR (rChuckTempEdge_ChA_degC > rT2_EdgeT_MaxLim) OR (ABS(rChuckTempEdge_ChA_degC - rT2_EdgeT_PrevA) > (15.0 * rDt + rT2_EdgeT_DiscTol));
bT2_EdgeT_RangeErrB := (rChuckTempEdge_ChB_degC < rT2_EdgeT_MinLim) OR (rChuckTempEdge_ChB_degC > rT2_EdgeT_MaxLim) OR (ABS(rChuckTempEdge_ChB_degC - rT2_EdgeT_PrevB) > (15.0 * rDt + rT2_EdgeT_DiscTol));
bT2_EdgeT_RangeErrC := (rChuckTempEdge_ChC_degC < rT2_EdgeT_MinLim) OR (rChuckTempEdge_ChC_degC > rT2_EdgeT_MaxLim) OR (ABS(rChuckTempEdge_ChC_degC - rT2_EdgeT_PrevC) > (15.0 * rDt + rT2_EdgeT_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT2_EdgeT_DiffAB := ABS(rChuckTempEdge_ChA_degC - rChuckTempEdge_ChB_degC);
rT2_EdgeT_DiffBC := ABS(rChuckTempEdge_ChB_degC - rChuckTempEdge_ChC_degC);
rT2_EdgeT_DiffAC := ABS(rChuckTempEdge_ChA_degC - rChuckTempEdge_ChC_degC);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT2_EdgeT_DiffAB > rT2_EdgeT_DiscTol) AND (NOT bT2_EdgeT_RangeErrA) AND (NOT bT2_EdgeT_RangeErrB) THEN
    rT2_EdgeT_TimerAB_ms := rT2_EdgeT_TimerAB_ms + (rDt * 1000.0);
    IF rT2_EdgeT_TimerAB_ms >= rT2_EdgeT_DiscDwellLim_ms THEN
        bT2_EdgeT_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT2_EdgeT_TimerAB_ms := 0.0;
    IF rT2_EdgeT_DiffAB <= (rT2_EdgeT_DiscTol * 0.5) THEN
        bT2_EdgeT_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT2_EdgeT_DiffBC > rT2_EdgeT_DiscTol) AND (NOT bT2_EdgeT_RangeErrB) AND (NOT bT2_EdgeT_RangeErrC) THEN
    rT2_EdgeT_TimerBC_ms := rT2_EdgeT_TimerBC_ms + (rDt * 1000.0);
    IF rT2_EdgeT_TimerBC_ms >= rT2_EdgeT_DiscDwellLim_ms THEN
        bT2_EdgeT_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT2_EdgeT_TimerBC_ms := 0.0;
    IF rT2_EdgeT_DiffBC <= (rT2_EdgeT_DiscTol * 0.5) THEN
        bT2_EdgeT_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT2_EdgeT_DiffAC > rT2_EdgeT_DiscTol) AND (NOT bT2_EdgeT_RangeErrA) AND (NOT bT2_EdgeT_RangeErrC) THEN
    rT2_EdgeT_TimerAC_ms := rT2_EdgeT_TimerAC_ms + (rDt * 1000.0);
    IF rT2_EdgeT_TimerAC_ms >= rT2_EdgeT_DiscDwellLim_ms THEN
        bT2_EdgeT_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT2_EdgeT_TimerAC_ms := 0.0;
    IF rT2_EdgeT_DiffAC <= (rT2_EdgeT_DiscTol * 0.5) THEN
        bT2_EdgeT_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT2_EdgeT_FaultA := bT2_EdgeT_RangeErrA OR (bT2_EdgeT_DiscLatchAB AND bT2_EdgeT_DiscLatchAC AND (NOT bT2_EdgeT_DiscLatchBC));
bT2_EdgeT_FaultB := bT2_EdgeT_RangeErrB OR (bT2_EdgeT_DiscLatchAB AND bT2_EdgeT_DiscLatchBC AND (NOT bT2_EdgeT_DiscLatchAC));
bT2_EdgeT_FaultC := bT2_EdgeT_RangeErrC OR (bT2_EdgeT_DiscLatchBC AND bT2_EdgeT_DiscLatchAC AND (NOT bT2_EdgeT_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT2_EdgeT_FaultA) AND (NOT bT2_EdgeT_FaultB) AND (NOT bT2_EdgeT_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT2_EdgeT_Mode := 3;
    IF ((rChuckTempEdge_ChA_degC >= rChuckTempEdge_ChB_degC) AND (rChuckTempEdge_ChA_degC <= rChuckTempEdge_ChC_degC)) OR ((rChuckTempEdge_ChA_degC <= rChuckTempEdge_ChB_degC) AND (rChuckTempEdge_ChA_degC >= rChuckTempEdge_ChC_degC)) THEN
        rTmp1 := rChuckTempEdge_ChA_degC;
    ELSIF ((rChuckTempEdge_ChB_degC >= rChuckTempEdge_ChA_degC) AND (rChuckTempEdge_ChB_degC <= rChuckTempEdge_ChC_degC)) OR ((rChuckTempEdge_ChB_degC <= rChuckTempEdge_ChA_degC) AND (rChuckTempEdge_ChB_degC >= rChuckTempEdge_ChC_degC)) THEN
        rTmp1 := rChuckTempEdge_ChB_degC;
    ELSE
        rTmp1 := rChuckTempEdge_ChC_degC;
    END_IF;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedChuckEdge_degC := rTmp1 + rT2_EdgeT_BumplessBias;
ELSIF (NOT bT2_EdgeT_FaultA) AND (NOT bT2_EdgeT_FaultB) AND bT2_EdgeT_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT2_EdgeT_Mode = 3 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - (0.5 * (rChuckTempEdge_ChA_degC + rChuckTempEdge_ChB_degC));
    END_IF;
    iT2_EdgeT_Mode := 2;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.96;
    rVotedChuckEdge_degC := (0.5 * (rChuckTempEdge_ChA_degC + rChuckTempEdge_ChB_degC)) + rT2_EdgeT_BumplessBias;
ELSIF (NOT bT2_EdgeT_FaultA) AND bT2_EdgeT_FaultB AND (NOT bT2_EdgeT_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT2_EdgeT_Mode = 3 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - (0.5 * (rChuckTempEdge_ChA_degC + rChuckTempEdge_ChC_degC));
    END_IF;
    iT2_EdgeT_Mode := 2;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.96;
    rVotedChuckEdge_degC := (0.5 * (rChuckTempEdge_ChA_degC + rChuckTempEdge_ChC_degC)) + rT2_EdgeT_BumplessBias;
ELSIF bT2_EdgeT_FaultA AND (NOT bT2_EdgeT_FaultB) AND (NOT bT2_EdgeT_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT2_EdgeT_Mode = 3 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - (0.5 * (rChuckTempEdge_ChB_degC + rChuckTempEdge_ChC_degC));
    END_IF;
    iT2_EdgeT_Mode := 2;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.96;
    rVotedChuckEdge_degC := (0.5 * (rChuckTempEdge_ChB_degC + rChuckTempEdge_ChC_degC)) + rT2_EdgeT_BumplessBias;
ELSIF (NOT bT2_EdgeT_FaultA) AND bT2_EdgeT_FaultB AND bT2_EdgeT_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT2_EdgeT_Mode >= 2 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - rChuckTempEdge_ChA_degC;
    END_IF;
    iT2_EdgeT_Mode := 1;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.98;
    rVotedChuckEdge_degC := rChuckTempEdge_ChA_degC + rT2_EdgeT_BumplessBias;
ELSIF bT2_EdgeT_FaultA AND (NOT bT2_EdgeT_FaultB) AND bT2_EdgeT_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT2_EdgeT_Mode >= 2 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - rChuckTempEdge_ChB_degC;
    END_IF;
    iT2_EdgeT_Mode := 1;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.98;
    rVotedChuckEdge_degC := rChuckTempEdge_ChB_degC + rT2_EdgeT_BumplessBias;
ELSIF bT2_EdgeT_FaultA AND bT2_EdgeT_FaultB AND (NOT bT2_EdgeT_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT2_EdgeT_Mode >= 2 THEN
        rT2_EdgeT_BumplessBias := rT2_EdgeT_PrevVoted - rChuckTempEdge_ChC_degC;
    END_IF;
    iT2_EdgeT_Mode := 1;
    rT2_EdgeT_BumplessBias := rT2_EdgeT_BumplessBias * 0.98;
    rVotedChuckEdge_degC := rChuckTempEdge_ChC_degC + rT2_EdgeT_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT2_EdgeT_Mode := 0;
    IF (rT2_EdgeT_PrevVoted >= rT2_EdgeT_MinLim) AND (rT2_EdgeT_PrevVoted <= rT2_EdgeT_MaxLim) THEN
        rVotedChuckEdge_degC := rT2_EdgeT_PrevVoted;
    ELSE
        rVotedChuckEdge_degC := 25.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT2_EdgeT_PrevA := rChuckTempEdge_ChA_degC;
rT2_EdgeT_PrevB := rChuckTempEdge_ChB_degC;
rT2_EdgeT_PrevC := rChuckTempEdge_ChC_degC;
rT2_EdgeT_PrevVoted := rVotedChuckEdge_degC;

(* --- TMR TRIAD T3_Force: Piezo Multi-Axis Z-Overdrive Load Cell [N] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT3_Force_RangeErrA := (rPiezoForce_ChA_N < rT3_Force_MinLim) OR (rPiezoForce_ChA_N > rT3_Force_MaxLim) OR (ABS(rPiezoForce_ChA_N - rT3_Force_PrevA) > (450.0 * rDt + rT3_Force_DiscTol));
bT3_Force_RangeErrB := (rPiezoForce_ChB_N < rT3_Force_MinLim) OR (rPiezoForce_ChB_N > rT3_Force_MaxLim) OR (ABS(rPiezoForce_ChB_N - rT3_Force_PrevB) > (450.0 * rDt + rT3_Force_DiscTol));
bT3_Force_RangeErrC := (rPiezoForce_ChC_N < rT3_Force_MinLim) OR (rPiezoForce_ChC_N > rT3_Force_MaxLim) OR (ABS(rPiezoForce_ChC_N - rT3_Force_PrevC) > (450.0 * rDt + rT3_Force_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT3_Force_DiffAB := ABS(rPiezoForce_ChA_N - rPiezoForce_ChB_N);
rT3_Force_DiffBC := ABS(rPiezoForce_ChB_N - rPiezoForce_ChC_N);
rT3_Force_DiffAC := ABS(rPiezoForce_ChA_N - rPiezoForce_ChC_N);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT3_Force_DiffAB > rT3_Force_DiscTol) AND (NOT bT3_Force_RangeErrA) AND (NOT bT3_Force_RangeErrB) THEN
    rT3_Force_TimerAB_ms := rT3_Force_TimerAB_ms + (rDt * 1000.0);
    IF rT3_Force_TimerAB_ms >= rT3_Force_DiscDwellLim_ms THEN
        bT3_Force_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT3_Force_TimerAB_ms := 0.0;
    IF rT3_Force_DiffAB <= (rT3_Force_DiscTol * 0.5) THEN
        bT3_Force_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT3_Force_DiffBC > rT3_Force_DiscTol) AND (NOT bT3_Force_RangeErrB) AND (NOT bT3_Force_RangeErrC) THEN
    rT3_Force_TimerBC_ms := rT3_Force_TimerBC_ms + (rDt * 1000.0);
    IF rT3_Force_TimerBC_ms >= rT3_Force_DiscDwellLim_ms THEN
        bT3_Force_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT3_Force_TimerBC_ms := 0.0;
    IF rT3_Force_DiffBC <= (rT3_Force_DiscTol * 0.5) THEN
        bT3_Force_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT3_Force_DiffAC > rT3_Force_DiscTol) AND (NOT bT3_Force_RangeErrA) AND (NOT bT3_Force_RangeErrC) THEN
    rT3_Force_TimerAC_ms := rT3_Force_TimerAC_ms + (rDt * 1000.0);
    IF rT3_Force_TimerAC_ms >= rT3_Force_DiscDwellLim_ms THEN
        bT3_Force_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT3_Force_TimerAC_ms := 0.0;
    IF rT3_Force_DiffAC <= (rT3_Force_DiscTol * 0.5) THEN
        bT3_Force_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT3_Force_FaultA := bT3_Force_RangeErrA OR (bT3_Force_DiscLatchAB AND bT3_Force_DiscLatchAC AND (NOT bT3_Force_DiscLatchBC));
bT3_Force_FaultB := bT3_Force_RangeErrB OR (bT3_Force_DiscLatchAB AND bT3_Force_DiscLatchBC AND (NOT bT3_Force_DiscLatchAC));
bT3_Force_FaultC := bT3_Force_RangeErrC OR (bT3_Force_DiscLatchBC AND bT3_Force_DiscLatchAC AND (NOT bT3_Force_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT3_Force_FaultA) AND (NOT bT3_Force_FaultB) AND (NOT bT3_Force_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT3_Force_Mode := 3;
    IF ((rPiezoForce_ChA_N >= rPiezoForce_ChB_N) AND (rPiezoForce_ChA_N <= rPiezoForce_ChC_N)) OR ((rPiezoForce_ChA_N <= rPiezoForce_ChB_N) AND (rPiezoForce_ChA_N >= rPiezoForce_ChC_N)) THEN
        rTmp1 := rPiezoForce_ChA_N;
    ELSIF ((rPiezoForce_ChB_N >= rPiezoForce_ChA_N) AND (rPiezoForce_ChB_N <= rPiezoForce_ChC_N)) OR ((rPiezoForce_ChB_N <= rPiezoForce_ChA_N) AND (rPiezoForce_ChB_N >= rPiezoForce_ChC_N)) THEN
        rTmp1 := rPiezoForce_ChB_N;
    ELSE
        rTmp1 := rPiezoForce_ChC_N;
    END_IF;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedContactForce_N := rTmp1 + rT3_Force_BumplessBias;
ELSIF (NOT bT3_Force_FaultA) AND (NOT bT3_Force_FaultB) AND bT3_Force_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT3_Force_Mode = 3 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - (0.5 * (rPiezoForce_ChA_N + rPiezoForce_ChB_N));
    END_IF;
    iT3_Force_Mode := 2;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.96;
    rVotedContactForce_N := (0.5 * (rPiezoForce_ChA_N + rPiezoForce_ChB_N)) + rT3_Force_BumplessBias;
ELSIF (NOT bT3_Force_FaultA) AND bT3_Force_FaultB AND (NOT bT3_Force_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT3_Force_Mode = 3 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - (0.5 * (rPiezoForce_ChA_N + rPiezoForce_ChC_N));
    END_IF;
    iT3_Force_Mode := 2;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.96;
    rVotedContactForce_N := (0.5 * (rPiezoForce_ChA_N + rPiezoForce_ChC_N)) + rT3_Force_BumplessBias;
ELSIF bT3_Force_FaultA AND (NOT bT3_Force_FaultB) AND (NOT bT3_Force_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT3_Force_Mode = 3 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - (0.5 * (rPiezoForce_ChB_N + rPiezoForce_ChC_N));
    END_IF;
    iT3_Force_Mode := 2;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.96;
    rVotedContactForce_N := (0.5 * (rPiezoForce_ChB_N + rPiezoForce_ChC_N)) + rT3_Force_BumplessBias;
ELSIF (NOT bT3_Force_FaultA) AND bT3_Force_FaultB AND bT3_Force_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT3_Force_Mode >= 2 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - rPiezoForce_ChA_N;
    END_IF;
    iT3_Force_Mode := 1;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.98;
    rVotedContactForce_N := rPiezoForce_ChA_N + rT3_Force_BumplessBias;
ELSIF bT3_Force_FaultA AND (NOT bT3_Force_FaultB) AND bT3_Force_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT3_Force_Mode >= 2 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - rPiezoForce_ChB_N;
    END_IF;
    iT3_Force_Mode := 1;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.98;
    rVotedContactForce_N := rPiezoForce_ChB_N + rT3_Force_BumplessBias;
ELSIF bT3_Force_FaultA AND bT3_Force_FaultB AND (NOT bT3_Force_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT3_Force_Mode >= 2 THEN
        rT3_Force_BumplessBias := rT3_Force_PrevVoted - rPiezoForce_ChC_N;
    END_IF;
    iT3_Force_Mode := 1;
    rT3_Force_BumplessBias := rT3_Force_BumplessBias * 0.98;
    rVotedContactForce_N := rPiezoForce_ChC_N + rT3_Force_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT3_Force_Mode := 0;
    IF (rT3_Force_PrevVoted >= rT3_Force_MinLim) AND (rT3_Force_PrevVoted <= rT3_Force_MaxLim) THEN
        rVotedContactForce_N := rT3_Force_PrevVoted;
    ELSE
        rVotedContactForce_N := 0.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT3_Force_PrevA := rPiezoForce_ChA_N;
rT3_Force_PrevB := rPiezoForce_ChB_N;
rT3_Force_PrevC := rPiezoForce_ChC_N;
rT3_Force_PrevVoted := rVotedContactForce_N;

(* --- TMR TRIAD T4_HexZ: Hexapod Z-Axis Sub-Micron Optical Encoder [um] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT4_HexZ_RangeErrA := (rHexEncZ_ChA_um < rT4_HexZ_MinLim) OR (rHexEncZ_ChA_um > rT4_HexZ_MaxLim) OR (ABS(rHexEncZ_ChA_um - rT4_HexZ_PrevA) > (5000.0 * rDt + rT4_HexZ_DiscTol));
bT4_HexZ_RangeErrB := (rHexEncZ_ChB_um < rT4_HexZ_MinLim) OR (rHexEncZ_ChB_um > rT4_HexZ_MaxLim) OR (ABS(rHexEncZ_ChB_um - rT4_HexZ_PrevB) > (5000.0 * rDt + rT4_HexZ_DiscTol));
bT4_HexZ_RangeErrC := (rHexEncZ_ChC_um < rT4_HexZ_MinLim) OR (rHexEncZ_ChC_um > rT4_HexZ_MaxLim) OR (ABS(rHexEncZ_ChC_um - rT4_HexZ_PrevC) > (5000.0 * rDt + rT4_HexZ_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT4_HexZ_DiffAB := ABS(rHexEncZ_ChA_um - rHexEncZ_ChB_um);
rT4_HexZ_DiffBC := ABS(rHexEncZ_ChB_um - rHexEncZ_ChC_um);
rT4_HexZ_DiffAC := ABS(rHexEncZ_ChA_um - rHexEncZ_ChC_um);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT4_HexZ_DiffAB > rT4_HexZ_DiscTol) AND (NOT bT4_HexZ_RangeErrA) AND (NOT bT4_HexZ_RangeErrB) THEN
    rT4_HexZ_TimerAB_ms := rT4_HexZ_TimerAB_ms + (rDt * 1000.0);
    IF rT4_HexZ_TimerAB_ms >= rT4_HexZ_DiscDwellLim_ms THEN
        bT4_HexZ_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT4_HexZ_TimerAB_ms := 0.0;
    IF rT4_HexZ_DiffAB <= (rT4_HexZ_DiscTol * 0.5) THEN
        bT4_HexZ_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT4_HexZ_DiffBC > rT4_HexZ_DiscTol) AND (NOT bT4_HexZ_RangeErrB) AND (NOT bT4_HexZ_RangeErrC) THEN
    rT4_HexZ_TimerBC_ms := rT4_HexZ_TimerBC_ms + (rDt * 1000.0);
    IF rT4_HexZ_TimerBC_ms >= rT4_HexZ_DiscDwellLim_ms THEN
        bT4_HexZ_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT4_HexZ_TimerBC_ms := 0.0;
    IF rT4_HexZ_DiffBC <= (rT4_HexZ_DiscTol * 0.5) THEN
        bT4_HexZ_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT4_HexZ_DiffAC > rT4_HexZ_DiscTol) AND (NOT bT4_HexZ_RangeErrA) AND (NOT bT4_HexZ_RangeErrC) THEN
    rT4_HexZ_TimerAC_ms := rT4_HexZ_TimerAC_ms + (rDt * 1000.0);
    IF rT4_HexZ_TimerAC_ms >= rT4_HexZ_DiscDwellLim_ms THEN
        bT4_HexZ_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT4_HexZ_TimerAC_ms := 0.0;
    IF rT4_HexZ_DiffAC <= (rT4_HexZ_DiscTol * 0.5) THEN
        bT4_HexZ_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT4_HexZ_FaultA := bT4_HexZ_RangeErrA OR (bT4_HexZ_DiscLatchAB AND bT4_HexZ_DiscLatchAC AND (NOT bT4_HexZ_DiscLatchBC));
bT4_HexZ_FaultB := bT4_HexZ_RangeErrB OR (bT4_HexZ_DiscLatchAB AND bT4_HexZ_DiscLatchBC AND (NOT bT4_HexZ_DiscLatchAC));
bT4_HexZ_FaultC := bT4_HexZ_RangeErrC OR (bT4_HexZ_DiscLatchBC AND bT4_HexZ_DiscLatchAC AND (NOT bT4_HexZ_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT4_HexZ_FaultA) AND (NOT bT4_HexZ_FaultB) AND (NOT bT4_HexZ_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT4_HexZ_Mode := 3;
    IF ((rHexEncZ_ChA_um >= rHexEncZ_ChB_um) AND (rHexEncZ_ChA_um <= rHexEncZ_ChC_um)) OR ((rHexEncZ_ChA_um <= rHexEncZ_ChB_um) AND (rHexEncZ_ChA_um >= rHexEncZ_ChC_um)) THEN
        rTmp1 := rHexEncZ_ChA_um;
    ELSIF ((rHexEncZ_ChB_um >= rHexEncZ_ChA_um) AND (rHexEncZ_ChB_um <= rHexEncZ_ChC_um)) OR ((rHexEncZ_ChB_um <= rHexEncZ_ChA_um) AND (rHexEncZ_ChB_um >= rHexEncZ_ChC_um)) THEN
        rTmp1 := rHexEncZ_ChB_um;
    ELSE
        rTmp1 := rHexEncZ_ChC_um;
    END_IF;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedHexZ_um := rTmp1 + rT4_HexZ_BumplessBias;
ELSIF (NOT bT4_HexZ_FaultA) AND (NOT bT4_HexZ_FaultB) AND bT4_HexZ_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT4_HexZ_Mode = 3 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - (0.5 * (rHexEncZ_ChA_um + rHexEncZ_ChB_um));
    END_IF;
    iT4_HexZ_Mode := 2;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.96;
    rVotedHexZ_um := (0.5 * (rHexEncZ_ChA_um + rHexEncZ_ChB_um)) + rT4_HexZ_BumplessBias;
ELSIF (NOT bT4_HexZ_FaultA) AND bT4_HexZ_FaultB AND (NOT bT4_HexZ_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT4_HexZ_Mode = 3 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - (0.5 * (rHexEncZ_ChA_um + rHexEncZ_ChC_um));
    END_IF;
    iT4_HexZ_Mode := 2;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.96;
    rVotedHexZ_um := (0.5 * (rHexEncZ_ChA_um + rHexEncZ_ChC_um)) + rT4_HexZ_BumplessBias;
ELSIF bT4_HexZ_FaultA AND (NOT bT4_HexZ_FaultB) AND (NOT bT4_HexZ_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT4_HexZ_Mode = 3 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - (0.5 * (rHexEncZ_ChB_um + rHexEncZ_ChC_um));
    END_IF;
    iT4_HexZ_Mode := 2;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.96;
    rVotedHexZ_um := (0.5 * (rHexEncZ_ChB_um + rHexEncZ_ChC_um)) + rT4_HexZ_BumplessBias;
ELSIF (NOT bT4_HexZ_FaultA) AND bT4_HexZ_FaultB AND bT4_HexZ_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT4_HexZ_Mode >= 2 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - rHexEncZ_ChA_um;
    END_IF;
    iT4_HexZ_Mode := 1;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.98;
    rVotedHexZ_um := rHexEncZ_ChA_um + rT4_HexZ_BumplessBias;
ELSIF bT4_HexZ_FaultA AND (NOT bT4_HexZ_FaultB) AND bT4_HexZ_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT4_HexZ_Mode >= 2 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - rHexEncZ_ChB_um;
    END_IF;
    iT4_HexZ_Mode := 1;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.98;
    rVotedHexZ_um := rHexEncZ_ChB_um + rT4_HexZ_BumplessBias;
ELSIF bT4_HexZ_FaultA AND bT4_HexZ_FaultB AND (NOT bT4_HexZ_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT4_HexZ_Mode >= 2 THEN
        rT4_HexZ_BumplessBias := rT4_HexZ_PrevVoted - rHexEncZ_ChC_um;
    END_IF;
    iT4_HexZ_Mode := 1;
    rT4_HexZ_BumplessBias := rT4_HexZ_BumplessBias * 0.98;
    rVotedHexZ_um := rHexEncZ_ChC_um + rT4_HexZ_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT4_HexZ_Mode := 0;
    IF (rT4_HexZ_PrevVoted >= rT4_HexZ_MinLim) AND (rT4_HexZ_PrevVoted <= rT4_HexZ_MaxLim) THEN
        rVotedHexZ_um := rT4_HexZ_PrevVoted;
    ELSE
        rVotedHexZ_um := 0.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT4_HexZ_PrevA := rHexEncZ_ChA_um;
rT4_HexZ_PrevB := rHexEncZ_ChB_um;
rT4_HexZ_PrevC := rHexEncZ_ChC_um;
rT4_HexZ_PrevVoted := rVotedHexZ_um;

(* --- TMR TRIAD T5_VacZ1: Vacuum Chuck Zone-1 100mm Diff Pressure [mbar] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT5_VacZ1_RangeErrA := (rVacZone1_ChA_mbar < rT5_VacZ1_MinLim) OR (rVacZone1_ChA_mbar > rT5_VacZ1_MaxLim) OR (ABS(rVacZone1_ChA_mbar - rT5_VacZ1_PrevA) > (2000.0 * rDt + rT5_VacZ1_DiscTol));
bT5_VacZ1_RangeErrB := (rVacZone1_ChB_mbar < rT5_VacZ1_MinLim) OR (rVacZone1_ChB_mbar > rT5_VacZ1_MaxLim) OR (ABS(rVacZone1_ChB_mbar - rT5_VacZ1_PrevB) > (2000.0 * rDt + rT5_VacZ1_DiscTol));
bT5_VacZ1_RangeErrC := (rVacZone1_ChC_mbar < rT5_VacZ1_MinLim) OR (rVacZone1_ChC_mbar > rT5_VacZ1_MaxLim) OR (ABS(rVacZone1_ChC_mbar - rT5_VacZ1_PrevC) > (2000.0 * rDt + rT5_VacZ1_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT5_VacZ1_DiffAB := ABS(rVacZone1_ChA_mbar - rVacZone1_ChB_mbar);
rT5_VacZ1_DiffBC := ABS(rVacZone1_ChB_mbar - rVacZone1_ChC_mbar);
rT5_VacZ1_DiffAC := ABS(rVacZone1_ChA_mbar - rVacZone1_ChC_mbar);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT5_VacZ1_DiffAB > rT5_VacZ1_DiscTol) AND (NOT bT5_VacZ1_RangeErrA) AND (NOT bT5_VacZ1_RangeErrB) THEN
    rT5_VacZ1_TimerAB_ms := rT5_VacZ1_TimerAB_ms + (rDt * 1000.0);
    IF rT5_VacZ1_TimerAB_ms >= rT5_VacZ1_DiscDwellLim_ms THEN
        bT5_VacZ1_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT5_VacZ1_TimerAB_ms := 0.0;
    IF rT5_VacZ1_DiffAB <= (rT5_VacZ1_DiscTol * 0.5) THEN
        bT5_VacZ1_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT5_VacZ1_DiffBC > rT5_VacZ1_DiscTol) AND (NOT bT5_VacZ1_RangeErrB) AND (NOT bT5_VacZ1_RangeErrC) THEN
    rT5_VacZ1_TimerBC_ms := rT5_VacZ1_TimerBC_ms + (rDt * 1000.0);
    IF rT5_VacZ1_TimerBC_ms >= rT5_VacZ1_DiscDwellLim_ms THEN
        bT5_VacZ1_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT5_VacZ1_TimerBC_ms := 0.0;
    IF rT5_VacZ1_DiffBC <= (rT5_VacZ1_DiscTol * 0.5) THEN
        bT5_VacZ1_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT5_VacZ1_DiffAC > rT5_VacZ1_DiscTol) AND (NOT bT5_VacZ1_RangeErrA) AND (NOT bT5_VacZ1_RangeErrC) THEN
    rT5_VacZ1_TimerAC_ms := rT5_VacZ1_TimerAC_ms + (rDt * 1000.0);
    IF rT5_VacZ1_TimerAC_ms >= rT5_VacZ1_DiscDwellLim_ms THEN
        bT5_VacZ1_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT5_VacZ1_TimerAC_ms := 0.0;
    IF rT5_VacZ1_DiffAC <= (rT5_VacZ1_DiscTol * 0.5) THEN
        bT5_VacZ1_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT5_VacZ1_FaultA := bT5_VacZ1_RangeErrA OR (bT5_VacZ1_DiscLatchAB AND bT5_VacZ1_DiscLatchAC AND (NOT bT5_VacZ1_DiscLatchBC));
bT5_VacZ1_FaultB := bT5_VacZ1_RangeErrB OR (bT5_VacZ1_DiscLatchAB AND bT5_VacZ1_DiscLatchBC AND (NOT bT5_VacZ1_DiscLatchAC));
bT5_VacZ1_FaultC := bT5_VacZ1_RangeErrC OR (bT5_VacZ1_DiscLatchBC AND bT5_VacZ1_DiscLatchAC AND (NOT bT5_VacZ1_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT5_VacZ1_FaultA) AND (NOT bT5_VacZ1_FaultB) AND (NOT bT5_VacZ1_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT5_VacZ1_Mode := 3;
    IF ((rVacZone1_ChA_mbar >= rVacZone1_ChB_mbar) AND (rVacZone1_ChA_mbar <= rVacZone1_ChC_mbar)) OR ((rVacZone1_ChA_mbar <= rVacZone1_ChB_mbar) AND (rVacZone1_ChA_mbar >= rVacZone1_ChC_mbar)) THEN
        rTmp1 := rVacZone1_ChA_mbar;
    ELSIF ((rVacZone1_ChB_mbar >= rVacZone1_ChA_mbar) AND (rVacZone1_ChB_mbar <= rVacZone1_ChC_mbar)) OR ((rVacZone1_ChB_mbar <= rVacZone1_ChA_mbar) AND (rVacZone1_ChB_mbar >= rVacZone1_ChC_mbar)) THEN
        rTmp1 := rVacZone1_ChB_mbar;
    ELSE
        rTmp1 := rVacZone1_ChC_mbar;
    END_IF;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedVacZ1_mbar := rTmp1 + rT5_VacZ1_BumplessBias;
ELSIF (NOT bT5_VacZ1_FaultA) AND (NOT bT5_VacZ1_FaultB) AND bT5_VacZ1_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT5_VacZ1_Mode = 3 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - (0.5 * (rVacZone1_ChA_mbar + rVacZone1_ChB_mbar));
    END_IF;
    iT5_VacZ1_Mode := 2;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.96;
    rVotedVacZ1_mbar := (0.5 * (rVacZone1_ChA_mbar + rVacZone1_ChB_mbar)) + rT5_VacZ1_BumplessBias;
ELSIF (NOT bT5_VacZ1_FaultA) AND bT5_VacZ1_FaultB AND (NOT bT5_VacZ1_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT5_VacZ1_Mode = 3 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - (0.5 * (rVacZone1_ChA_mbar + rVacZone1_ChC_mbar));
    END_IF;
    iT5_VacZ1_Mode := 2;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.96;
    rVotedVacZ1_mbar := (0.5 * (rVacZone1_ChA_mbar + rVacZone1_ChC_mbar)) + rT5_VacZ1_BumplessBias;
ELSIF bT5_VacZ1_FaultA AND (NOT bT5_VacZ1_FaultB) AND (NOT bT5_VacZ1_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT5_VacZ1_Mode = 3 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - (0.5 * (rVacZone1_ChB_mbar + rVacZone1_ChC_mbar));
    END_IF;
    iT5_VacZ1_Mode := 2;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.96;
    rVotedVacZ1_mbar := (0.5 * (rVacZone1_ChB_mbar + rVacZone1_ChC_mbar)) + rT5_VacZ1_BumplessBias;
ELSIF (NOT bT5_VacZ1_FaultA) AND bT5_VacZ1_FaultB AND bT5_VacZ1_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT5_VacZ1_Mode >= 2 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - rVacZone1_ChA_mbar;
    END_IF;
    iT5_VacZ1_Mode := 1;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.98;
    rVotedVacZ1_mbar := rVacZone1_ChA_mbar + rT5_VacZ1_BumplessBias;
ELSIF bT5_VacZ1_FaultA AND (NOT bT5_VacZ1_FaultB) AND bT5_VacZ1_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT5_VacZ1_Mode >= 2 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - rVacZone1_ChB_mbar;
    END_IF;
    iT5_VacZ1_Mode := 1;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.98;
    rVotedVacZ1_mbar := rVacZone1_ChB_mbar + rT5_VacZ1_BumplessBias;
ELSIF bT5_VacZ1_FaultA AND bT5_VacZ1_FaultB AND (NOT bT5_VacZ1_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT5_VacZ1_Mode >= 2 THEN
        rT5_VacZ1_BumplessBias := rT5_VacZ1_PrevVoted - rVacZone1_ChC_mbar;
    END_IF;
    iT5_VacZ1_Mode := 1;
    rT5_VacZ1_BumplessBias := rT5_VacZ1_BumplessBias * 0.98;
    rVotedVacZ1_mbar := rVacZone1_ChC_mbar + rT5_VacZ1_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT5_VacZ1_Mode := 0;
    IF (rT5_VacZ1_PrevVoted >= rT5_VacZ1_MinLim) AND (rT5_VacZ1_PrevVoted <= rT5_VacZ1_MaxLim) THEN
        rVotedVacZ1_mbar := rT5_VacZ1_PrevVoted;
    ELSE
        rVotedVacZ1_mbar := 0.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT5_VacZ1_PrevA := rVacZone1_ChA_mbar;
rT5_VacZ1_PrevB := rVacZone1_ChB_mbar;
rT5_VacZ1_PrevC := rVacZone1_ChC_mbar;
rT5_VacZ1_PrevVoted := rVotedVacZ1_mbar;

(* --- TMR TRIAD T6_CleanDP: ISO 14644-1 Class 1 Enclosure Diff Press [Pa] --- *)
(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)
bT6_CleanDP_RangeErrA := (rCleanroomDP_ChA_Pa < rT6_CleanDP_MinLim) OR (rCleanroomDP_ChA_Pa > rT6_CleanDP_MaxLim) OR (ABS(rCleanroomDP_ChA_Pa - rT6_CleanDP_PrevA) > (50.0 * rDt + rT6_CleanDP_DiscTol));
bT6_CleanDP_RangeErrB := (rCleanroomDP_ChB_Pa < rT6_CleanDP_MinLim) OR (rCleanroomDP_ChB_Pa > rT6_CleanDP_MaxLim) OR (ABS(rCleanroomDP_ChB_Pa - rT6_CleanDP_PrevB) > (50.0 * rDt + rT6_CleanDP_DiscTol));
bT6_CleanDP_RangeErrC := (rCleanroomDP_ChC_Pa < rT6_CleanDP_MinLim) OR (rCleanroomDP_ChC_Pa > rT6_CleanDP_MaxLim) OR (ABS(rCleanroomDP_ChC_Pa - rT6_CleanDP_PrevC) > (50.0 * rDt + rT6_CleanDP_DiscTol));

(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)
rT6_CleanDP_DiffAB := ABS(rCleanroomDP_ChA_Pa - rCleanroomDP_ChB_Pa);
rT6_CleanDP_DiffBC := ABS(rCleanroomDP_ChB_Pa - rCleanroomDP_ChC_Pa);
rT6_CleanDP_DiffAC := ABS(rCleanroomDP_ChA_Pa - rCleanroomDP_ChC_Pa);

(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)
IF (rT6_CleanDP_DiffAB > rT6_CleanDP_DiscTol) AND (NOT bT6_CleanDP_RangeErrA) AND (NOT bT6_CleanDP_RangeErrB) THEN
    rT6_CleanDP_TimerAB_ms := rT6_CleanDP_TimerAB_ms + (rDt * 1000.0);
    IF rT6_CleanDP_TimerAB_ms >= rT6_CleanDP_DiscDwellLim_ms THEN
        bT6_CleanDP_DiscLatchAB := TRUE;
    END_IF;
ELSE
    rT6_CleanDP_TimerAB_ms := 0.0;
    IF rT6_CleanDP_DiffAB <= (rT6_CleanDP_DiscTol * 0.5) THEN
        bT6_CleanDP_DiscLatchAB := FALSE;
    END_IF;
END_IF;

IF (rT6_CleanDP_DiffBC > rT6_CleanDP_DiscTol) AND (NOT bT6_CleanDP_RangeErrB) AND (NOT bT6_CleanDP_RangeErrC) THEN
    rT6_CleanDP_TimerBC_ms := rT6_CleanDP_TimerBC_ms + (rDt * 1000.0);
    IF rT6_CleanDP_TimerBC_ms >= rT6_CleanDP_DiscDwellLim_ms THEN
        bT6_CleanDP_DiscLatchBC := TRUE;
    END_IF;
ELSE
    rT6_CleanDP_TimerBC_ms := 0.0;
    IF rT6_CleanDP_DiffBC <= (rT6_CleanDP_DiscTol * 0.5) THEN
        bT6_CleanDP_DiscLatchBC := FALSE;
    END_IF;
END_IF;

IF (rT6_CleanDP_DiffAC > rT6_CleanDP_DiscTol) AND (NOT bT6_CleanDP_RangeErrA) AND (NOT bT6_CleanDP_RangeErrC) THEN
    rT6_CleanDP_TimerAC_ms := rT6_CleanDP_TimerAC_ms + (rDt * 1000.0);
    IF rT6_CleanDP_TimerAC_ms >= rT6_CleanDP_DiscDwellLim_ms THEN
        bT6_CleanDP_DiscLatchAC := TRUE;
    END_IF;
ELSE
    rT6_CleanDP_TimerAC_ms := 0.0;
    IF rT6_CleanDP_DiffAC <= (rT6_CleanDP_DiscTol * 0.5) THEN
        bT6_CleanDP_DiscLatchAC := FALSE;
    END_IF;
END_IF;

(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)
bT6_CleanDP_FaultA := bT6_CleanDP_RangeErrA OR (bT6_CleanDP_DiscLatchAB AND bT6_CleanDP_DiscLatchAC AND (NOT bT6_CleanDP_DiscLatchBC));
bT6_CleanDP_FaultB := bT6_CleanDP_RangeErrB OR (bT6_CleanDP_DiscLatchAB AND bT6_CleanDP_DiscLatchBC AND (NOT bT6_CleanDP_DiscLatchAC));
bT6_CleanDP_FaultC := bT6_CleanDP_RangeErrC OR (bT6_CleanDP_DiscLatchBC AND bT6_CleanDP_DiscLatchAC AND (NOT bT6_CleanDP_DiscLatchAB));

(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)
IF (NOT bT6_CleanDP_FaultA) AND (NOT bT6_CleanDP_FaultB) AND (NOT bT6_CleanDP_FaultC) THEN
    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)
    iT6_CleanDP_Mode := 3;
    IF ((rCleanroomDP_ChA_Pa >= rCleanroomDP_ChB_Pa) AND (rCleanroomDP_ChA_Pa <= rCleanroomDP_ChC_Pa)) OR ((rCleanroomDP_ChA_Pa <= rCleanroomDP_ChB_Pa) AND (rCleanroomDP_ChA_Pa >= rCleanroomDP_ChC_Pa)) THEN
        rTmp1 := rCleanroomDP_ChA_Pa;
    ELSIF ((rCleanroomDP_ChB_Pa >= rCleanroomDP_ChA_Pa) AND (rCleanroomDP_ChB_Pa <= rCleanroomDP_ChC_Pa)) OR ((rCleanroomDP_ChB_Pa <= rCleanroomDP_ChA_Pa) AND (rCleanroomDP_ChB_Pa >= rCleanroomDP_ChC_Pa)) THEN
        rTmp1 := rCleanroomDP_ChB_Pa;
    ELSE
        rTmp1 := rCleanroomDP_ChC_Pa;
    END_IF;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.92; (* Decay residual transfer bias *)
    rVotedCleanroomDP_Pa := rTmp1 + rT6_CleanDP_BumplessBias;
ELSIF (NOT bT6_CleanDP_FaultA) AND (NOT bT6_CleanDP_FaultB) AND bT6_CleanDP_FaultC THEN
    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)
    IF iT6_CleanDP_Mode = 3 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - (0.5 * (rCleanroomDP_ChA_Pa + rCleanroomDP_ChB_Pa));
    END_IF;
    iT6_CleanDP_Mode := 2;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.96;
    rVotedCleanroomDP_Pa := (0.5 * (rCleanroomDP_ChA_Pa + rCleanroomDP_ChB_Pa)) + rT6_CleanDP_BumplessBias;
ELSIF (NOT bT6_CleanDP_FaultA) AND bT6_CleanDP_FaultB AND (NOT bT6_CleanDP_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)
    IF iT6_CleanDP_Mode = 3 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - (0.5 * (rCleanroomDP_ChA_Pa + rCleanroomDP_ChC_Pa));
    END_IF;
    iT6_CleanDP_Mode := 2;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.96;
    rVotedCleanroomDP_Pa := (0.5 * (rCleanroomDP_ChA_Pa + rCleanroomDP_ChC_Pa)) + rT6_CleanDP_BumplessBias;
ELSIF bT6_CleanDP_FaultA AND (NOT bT6_CleanDP_FaultB) AND (NOT bT6_CleanDP_FaultC) THEN
    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)
    IF iT6_CleanDP_Mode = 3 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - (0.5 * (rCleanroomDP_ChB_Pa + rCleanroomDP_ChC_Pa));
    END_IF;
    iT6_CleanDP_Mode := 2;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.96;
    rVotedCleanroomDP_Pa := (0.5 * (rCleanroomDP_ChB_Pa + rCleanroomDP_ChC_Pa)) + rT6_CleanDP_BumplessBias;
ELSIF (NOT bT6_CleanDP_FaultA) AND bT6_CleanDP_FaultB AND bT6_CleanDP_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel A Valid *)
    IF iT6_CleanDP_Mode >= 2 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - rCleanroomDP_ChA_Pa;
    END_IF;
    iT6_CleanDP_Mode := 1;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.98;
    rVotedCleanroomDP_Pa := rCleanroomDP_ChA_Pa + rT6_CleanDP_BumplessBias;
ELSIF bT6_CleanDP_FaultA AND (NOT bT6_CleanDP_FaultB) AND bT6_CleanDP_FaultC THEN
    (* Critical 1oo1 Mode: Only Channel B Valid *)
    IF iT6_CleanDP_Mode >= 2 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - rCleanroomDP_ChB_Pa;
    END_IF;
    iT6_CleanDP_Mode := 1;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.98;
    rVotedCleanroomDP_Pa := rCleanroomDP_ChB_Pa + rT6_CleanDP_BumplessBias;
ELSIF bT6_CleanDP_FaultA AND bT6_CleanDP_FaultB AND (NOT bT6_CleanDP_FaultC) THEN
    (* Critical 1oo1 Mode: Only Channel C Valid *)
    IF iT6_CleanDP_Mode >= 2 THEN
        rT6_CleanDP_BumplessBias := rT6_CleanDP_PrevVoted - rCleanroomDP_ChC_Pa;
    END_IF;
    iT6_CleanDP_Mode := 1;
    rT6_CleanDP_BumplessBias := rT6_CleanDP_BumplessBias * 0.98;
    rVotedCleanroomDP_Pa := rCleanroomDP_ChC_Pa + rT6_CleanDP_BumplessBias;
ELSE
    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)
    iT6_CleanDP_Mode := 0;
    IF (rT6_CleanDP_PrevVoted >= rT6_CleanDP_MinLim) AND (rT6_CleanDP_PrevVoted <= rT6_CleanDP_MaxLim) THEN
        rVotedCleanroomDP_Pa := rT6_CleanDP_PrevVoted;
    ELSE
        rVotedCleanroomDP_Pa := 15.0;
    END_IF;
END_IF;

(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)
rT6_CleanDP_PrevA := rCleanroomDP_ChA_Pa;
rT6_CleanDP_PrevB := rCleanroomDP_ChB_Pa;
rT6_CleanDP_PrevC := rCleanroomDP_ChC_Pa;
rT6_CleanDP_PrevVoted := rVotedCleanroomDP_Pa;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE ESTIMATION & KINEMATICS   *)
(*          x[k+1] = A*x[k] + B*u[k] + Ew*w[k], y_hat[k] = C*x[k] + D*u[k]    *)
(* ============================================================================ *)

(* --- 2.1 Assemble Voted Physical Measurement Vector y_meas[1..8] & Disturbances w[1..4] --- *)
arrY_Meas[1] := rVotedChuckCore_degC;                       (* y1: Core Temp [deg C] *)
arrY_Meas[2] := rChuckTempMid_degC;                         (* y2: Mid-Ring Temp [deg C] *)
arrY_Meas[3] := rVotedChuckEdge_degC;                       (* y3: Edge Guard Temp [deg C] *)
arrY_Meas[4] := (rVotedChuckCore_degC - rVotedChuckEdge_degC) * 4.2 + (rProbeCardTiltX_um * 0.35); (* y4: Thermal Bow Proxy [um] *)
arrY_Meas[5] := rTargetX_um - rHexEncX_um + rVisAlignErrX_um; (* y5: Hexapod X Err [um] *)
arrY_Meas[6] := rTargetY_um - rHexEncY_um + rVisAlignErrY_um; (* y6: Hexapod Y Err [um] *)
arrY_Meas[7] := rVotedHexZ_um - rTargetZ_um;                (* y7: Z Overdrive Defl [um] *)
arrY_Meas[8] := rVotedContactForce_N;                       (* y8: Piezo Contact Force [N] *)

arrW_Dist[1] := rCoolantSupplyTemp_degC - 20.0;             (* w1: Coolant deviation [deg C] *)
arrW_Dist[2] := rAmbientCleanroom_degC - 21.0;              (* w2: Cleanroom ambient drift [deg C] *)
arrW_Dist[3] := rProbeCardTemp_degC - 25.0;                 (* w3: Probe card sink drift [deg C] *)
arrW_Dist[4] := (rVotedVacZ1_mbar + 850.0) * 0.001;         (* w4: Chuck vacuum thermal resistance [bar] *)

(* --- 2.2 Explicit Unrolled State Propagation: x_pred = A*x_est + B*u_act + Ew*w_dist --- *)
(* State Row 1: x1: Chuck Core Thermal Core Temp [deg C] *)
arrX_Pred[1] :=
    (arrA[1, 1] * arrX_Est[1]) +
    (arrA[1, 2] * arrX_Est[2]) +
    (arrA[1, 3] * arrX_Est[3]) +
    (arrA[1, 4] * arrX_Est[4]) +
    (arrA[1, 5] * arrX_Est[5]) +
    (arrA[1, 6] * arrX_Est[6]) +
    (arrA[1, 7] * arrX_Est[7]) +
    (arrA[1, 8] * arrX_Est[8]) +
    (arrB[1, 1] * arrU_Act[1]) +
    (arrB[1, 2] * arrU_Act[2]) +
    (arrB[1, 3] * arrU_Act[3]) +
    (arrB[1, 4] * arrU_Act[4]) +
    (arrB[1, 5] * arrU_Act[5]) +
    (arrB[1, 6] * arrU_Act[6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);

(* State Row 2: x2: Chuck Mid-Ring Radial Temp [deg C] *)
arrX_Pred[2] :=
    (arrA[2, 1] * arrX_Est[1]) +
    (arrA[2, 2] * arrX_Est[2]) +
    (arrA[2, 3] * arrX_Est[3]) +
    (arrA[2, 4] * arrX_Est[4]) +
    (arrA[2, 5] * arrX_Est[5]) +
    (arrA[2, 6] * arrX_Est[6]) +
    (arrA[2, 7] * arrX_Est[7]) +
    (arrA[2, 8] * arrX_Est[8]) +
    (arrB[2, 1] * arrU_Act[1]) +
    (arrB[2, 2] * arrU_Act[2]) +
    (arrB[2, 3] * arrU_Act[3]) +
    (arrB[2, 4] * arrU_Act[4]) +
    (arrB[2, 5] * arrU_Act[5]) +
    (arrB[2, 6] * arrU_Act[6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);

(* State Row 3: x3: Chuck Outer Edge Guard Temp [deg C] *)
arrX_Pred[3] :=
    (arrA[3, 1] * arrX_Est[1]) +
    (arrA[3, 2] * arrX_Est[2]) +
    (arrA[3, 3] * arrX_Est[3]) +
    (arrA[3, 4] * arrX_Est[4]) +
    (arrA[3, 5] * arrX_Est[5]) +
    (arrA[3, 6] * arrX_Est[6]) +
    (arrA[3, 7] * arrX_Est[7]) +
    (arrA[3, 8] * arrX_Est[8]) +
    (arrB[3, 1] * arrU_Act[1]) +
    (arrB[3, 2] * arrU_Act[2]) +
    (arrB[3, 3] * arrU_Act[3]) +
    (arrB[3, 4] * arrU_Act[4]) +
    (arrB[3, 5] * arrU_Act[5]) +
    (arrB[3, 6] * arrU_Act[6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);

(* State Row 4: x4: Thermo-Elastic Wafer Bow Deflection [um] *)
arrX_Pred[4] :=
    (arrA[4, 1] * arrX_Est[1]) +
    (arrA[4, 2] * arrX_Est[2]) +
    (arrA[4, 3] * arrX_Est[3]) +
    (arrA[4, 4] * arrX_Est[4]) +
    (arrA[4, 5] * arrX_Est[5]) +
    (arrA[4, 6] * arrX_Est[6]) +
    (arrA[4, 7] * arrX_Est[7]) +
    (arrA[4, 8] * arrX_Est[8]) +
    (arrB[4, 1] * arrU_Act[1]) +
    (arrB[4, 2] * arrU_Act[2]) +
    (arrB[4, 3] * arrU_Act[3]) +
    (arrB[4, 4] * arrU_Act[4]) +
    (arrB[4, 5] * arrU_Act[5]) +
    (arrB[4, 6] * arrU_Act[6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);

(* State Row 5: x5: Hexapod X Micro-Stage Tracking Error [um] *)
arrX_Pred[5] :=
    (arrA[5, 1] * arrX_Est[1]) +
    (arrA[5, 2] * arrX_Est[2]) +
    (arrA[5, 3] * arrX_Est[3]) +
    (arrA[5, 4] * arrX_Est[4]) +
    (arrA[5, 5] * arrX_Est[5]) +
    (arrA[5, 6] * arrX_Est[6]) +
    (arrA[5, 7] * arrX_Est[7]) +
    (arrA[5, 8] * arrX_Est[8]) +
    (arrB[5, 1] * arrU_Act[1]) +
    (arrB[5, 2] * arrU_Act[2]) +
    (arrB[5, 3] * arrU_Act[3]) +
    (arrB[5, 4] * arrU_Act[4]) +
    (arrB[5, 5] * arrU_Act[5]) +
    (arrB[5, 6] * arrU_Act[6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);

(* State Row 6: x6: Hexapod Y Micro-Stage Tracking Error [um] *)
arrX_Pred[6] :=
    (arrA[6, 1] * arrX_Est[1]) +
    (arrA[6, 2] * arrX_Est[2]) +
    (arrA[6, 3] * arrX_Est[3]) +
    (arrA[6, 4] * arrX_Est[4]) +
    (arrA[6, 5] * arrX_Est[5]) +
    (arrA[6, 6] * arrX_Est[6]) +
    (arrA[6, 7] * arrX_Est[7]) +
    (arrA[6, 8] * arrX_Est[8]) +
    (arrB[6, 1] * arrU_Act[1]) +
    (arrB[6, 2] * arrU_Act[2]) +
    (arrB[6, 3] * arrU_Act[3]) +
    (arrB[6, 4] * arrU_Act[4]) +
    (arrB[6, 5] * arrU_Act[5]) +
    (arrB[6, 6] * arrU_Act[6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);

(* State Row 7: x7: Piezo Z-Overdrive Structural Compliance [um] *)
arrX_Pred[7] :=
    (arrA[7, 1] * arrX_Est[1]) +
    (arrA[7, 2] * arrX_Est[2]) +
    (arrA[7, 3] * arrX_Est[3]) +
    (arrA[7, 4] * arrX_Est[4]) +
    (arrA[7, 5] * arrX_Est[5]) +
    (arrA[7, 6] * arrX_Est[6]) +
    (arrA[7, 7] * arrX_Est[7]) +
    (arrA[7, 8] * arrX_Est[8]) +
    (arrB[7, 1] * arrU_Act[1]) +
    (arrB[7, 2] * arrU_Act[2]) +
    (arrB[7, 3] * arrU_Act[3]) +
    (arrB[7, 4] * arrU_Act[4]) +
    (arrB[7, 5] * arrU_Act[5]) +
    (arrB[7, 6] * arrU_Act[6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);

(* State Row 8: x8: Probe-to-Pad Contact Force Dynamics [N] *)
arrX_Pred[8] :=
    (arrA[8, 1] * arrX_Est[1]) +
    (arrA[8, 2] * arrX_Est[2]) +
    (arrA[8, 3] * arrX_Est[3]) +
    (arrA[8, 4] * arrX_Est[4]) +
    (arrA[8, 5] * arrX_Est[5]) +
    (arrA[8, 6] * arrX_Est[6]) +
    (arrA[8, 7] * arrX_Est[7]) +
    (arrA[8, 8] * arrX_Est[8]) +
    (arrB[8, 1] * arrU_Act[1]) +
    (arrB[8, 2] * arrU_Act[2]) +
    (arrB[8, 3] * arrU_Act[3]) +
    (arrB[8, 4] * arrU_Act[4]) +
    (arrB[8, 5] * arrU_Act[5]) +
    (arrB[8, 6] * arrU_Act[6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- 2.3 Explicit Unrolled Output Measurement Prediction: y_hat = C*x_pred + D*u_act --- *)
(* Output Prediction Row 1 *)
arrY_Hat[1] :=
    (arrC[1, 1] * arrX_Pred[1]) +
    (arrC[1, 2] * arrX_Pred[2]) +
    (arrC[1, 3] * arrX_Pred[3]) +
    (arrC[1, 4] * arrX_Pred[4]) +
    (arrC[1, 5] * arrX_Pred[5]) +
    (arrC[1, 6] * arrX_Pred[6]) +
    (arrC[1, 7] * arrX_Pred[7]) +
    (arrC[1, 8] * arrX_Pred[8]) +
    (arrD[1, 1] * arrU_Act[1]) +
    (arrD[1, 2] * arrU_Act[2]) +
    (arrD[1, 3] * arrU_Act[3]) +
    (arrD[1, 4] * arrU_Act[4]) +
    (arrD[1, 5] * arrU_Act[5]) +
    (arrD[1, 6] * arrU_Act[6]);

(* Output Prediction Row 2 *)
arrY_Hat[2] :=
    (arrC[2, 1] * arrX_Pred[1]) +
    (arrC[2, 2] * arrX_Pred[2]) +
    (arrC[2, 3] * arrX_Pred[3]) +
    (arrC[2, 4] * arrX_Pred[4]) +
    (arrC[2, 5] * arrX_Pred[5]) +
    (arrC[2, 6] * arrX_Pred[6]) +
    (arrC[2, 7] * arrX_Pred[7]) +
    (arrC[2, 8] * arrX_Pred[8]) +
    (arrD[2, 1] * arrU_Act[1]) +
    (arrD[2, 2] * arrU_Act[2]) +
    (arrD[2, 3] * arrU_Act[3]) +
    (arrD[2, 4] * arrU_Act[4]) +
    (arrD[2, 5] * arrU_Act[5]) +
    (arrD[2, 6] * arrU_Act[6]);

(* Output Prediction Row 3 *)
arrY_Hat[3] :=
    (arrC[3, 1] * arrX_Pred[1]) +
    (arrC[3, 2] * arrX_Pred[2]) +
    (arrC[3, 3] * arrX_Pred[3]) +
    (arrC[3, 4] * arrX_Pred[4]) +
    (arrC[3, 5] * arrX_Pred[5]) +
    (arrC[3, 6] * arrX_Pred[6]) +
    (arrC[3, 7] * arrX_Pred[7]) +
    (arrC[3, 8] * arrX_Pred[8]) +
    (arrD[3, 1] * arrU_Act[1]) +
    (arrD[3, 2] * arrU_Act[2]) +
    (arrD[3, 3] * arrU_Act[3]) +
    (arrD[3, 4] * arrU_Act[4]) +
    (arrD[3, 5] * arrU_Act[5]) +
    (arrD[3, 6] * arrU_Act[6]);

(* Output Prediction Row 4 *)
arrY_Hat[4] :=
    (arrC[4, 1] * arrX_Pred[1]) +
    (arrC[4, 2] * arrX_Pred[2]) +
    (arrC[4, 3] * arrX_Pred[3]) +
    (arrC[4, 4] * arrX_Pred[4]) +
    (arrC[4, 5] * arrX_Pred[5]) +
    (arrC[4, 6] * arrX_Pred[6]) +
    (arrC[4, 7] * arrX_Pred[7]) +
    (arrC[4, 8] * arrX_Pred[8]) +
    (arrD[4, 1] * arrU_Act[1]) +
    (arrD[4, 2] * arrU_Act[2]) +
    (arrD[4, 3] * arrU_Act[3]) +
    (arrD[4, 4] * arrU_Act[4]) +
    (arrD[4, 5] * arrU_Act[5]) +
    (arrD[4, 6] * arrU_Act[6]);

(* Output Prediction Row 5 *)
arrY_Hat[5] :=
    (arrC[5, 1] * arrX_Pred[1]) +
    (arrC[5, 2] * arrX_Pred[2]) +
    (arrC[5, 3] * arrX_Pred[3]) +
    (arrC[5, 4] * arrX_Pred[4]) +
    (arrC[5, 5] * arrX_Pred[5]) +
    (arrC[5, 6] * arrX_Pred[6]) +
    (arrC[5, 7] * arrX_Pred[7]) +
    (arrC[5, 8] * arrX_Pred[8]) +
    (arrD[5, 1] * arrU_Act[1]) +
    (arrD[5, 2] * arrU_Act[2]) +
    (arrD[5, 3] * arrU_Act[3]) +
    (arrD[5, 4] * arrU_Act[4]) +
    (arrD[5, 5] * arrU_Act[5]) +
    (arrD[5, 6] * arrU_Act[6]);

(* Output Prediction Row 6 *)
arrY_Hat[6] :=
    (arrC[6, 1] * arrX_Pred[1]) +
    (arrC[6, 2] * arrX_Pred[2]) +
    (arrC[6, 3] * arrX_Pred[3]) +
    (arrC[6, 4] * arrX_Pred[4]) +
    (arrC[6, 5] * arrX_Pred[5]) +
    (arrC[6, 6] * arrX_Pred[6]) +
    (arrC[6, 7] * arrX_Pred[7]) +
    (arrC[6, 8] * arrX_Pred[8]) +
    (arrD[6, 1] * arrU_Act[1]) +
    (arrD[6, 2] * arrU_Act[2]) +
    (arrD[6, 3] * arrU_Act[3]) +
    (arrD[6, 4] * arrU_Act[4]) +
    (arrD[6, 5] * arrU_Act[5]) +
    (arrD[6, 6] * arrU_Act[6]);

(* Output Prediction Row 7 *)
arrY_Hat[7] :=
    (arrC[7, 1] * arrX_Pred[1]) +
    (arrC[7, 2] * arrX_Pred[2]) +
    (arrC[7, 3] * arrX_Pred[3]) +
    (arrC[7, 4] * arrX_Pred[4]) +
    (arrC[7, 5] * arrX_Pred[5]) +
    (arrC[7, 6] * arrX_Pred[6]) +
    (arrC[7, 7] * arrX_Pred[7]) +
    (arrC[7, 8] * arrX_Pred[8]) +
    (arrD[7, 1] * arrU_Act[1]) +
    (arrD[7, 2] * arrU_Act[2]) +
    (arrD[7, 3] * arrU_Act[3]) +
    (arrD[7, 4] * arrU_Act[4]) +
    (arrD[7, 5] * arrU_Act[5]) +
    (arrD[7, 6] * arrU_Act[6]);

(* Output Prediction Row 8 *)
arrY_Hat[8] :=
    (arrC[8, 1] * arrX_Pred[1]) +
    (arrC[8, 2] * arrX_Pred[2]) +
    (arrC[8, 3] * arrX_Pred[3]) +
    (arrC[8, 4] * arrX_Pred[4]) +
    (arrC[8, 5] * arrX_Pred[5]) +
    (arrC[8, 6] * arrX_Pred[6]) +
    (arrC[8, 7] * arrX_Pred[7]) +
    (arrC[8, 8] * arrX_Pred[8]) +
    (arrD[8, 1] * arrU_Act[1]) +
    (arrD[8, 2] * arrU_Act[2]) +
    (arrD[8, 3] * arrU_Act[3]) +
    (arrD[8, 4] * arrU_Act[4]) +
    (arrD[8, 5] * arrU_Act[5]) +
    (arrD[8, 6] * arrU_Act[6]);

(* --- 2.4 Compute Observer Innovation Vector e_obs = y_meas - y_hat --- *)
arrInnov[1] := arrY_Meas[1] - arrY_Hat[1];
arrInnov[2] := arrY_Meas[2] - arrY_Hat[2];
arrInnov[3] := arrY_Meas[3] - arrY_Hat[3];
arrInnov[4] := arrY_Meas[4] - arrY_Hat[4];
arrInnov[5] := arrY_Meas[5] - arrY_Hat[5];
arrInnov[6] := arrY_Meas[6] - arrY_Hat[6];
arrInnov[7] := arrY_Meas[7] - arrY_Hat[7];
arrInnov[8] := arrY_Meas[8] - arrY_Hat[8];

(* --- 2.5 Explicit Unrolled Luenberger / Steady-State Kalman State Update: x_est = x_pred + L*innov --- *)
(* Corrected State Estimate Row 1: x1: Chuck Core Thermal Core Temp [deg C] *)
arrX_Est[1] := arrX_Pred[1] +
    (arrL_Obs[1, 1] * arrInnov[1]) +
    (arrL_Obs[1, 2] * arrInnov[2]) +
    (arrL_Obs[1, 3] * arrInnov[3]) +
    (arrL_Obs[1, 4] * arrInnov[4]) +
    (arrL_Obs[1, 5] * arrInnov[5]) +
    (arrL_Obs[1, 6] * arrInnov[6]) +
    (arrL_Obs[1, 7] * arrInnov[7]) +
    (arrL_Obs[1, 8] * arrInnov[8]);

(* Corrected State Estimate Row 2: x2: Chuck Mid-Ring Radial Temp [deg C] *)
arrX_Est[2] := arrX_Pred[2] +
    (arrL_Obs[2, 1] * arrInnov[1]) +
    (arrL_Obs[2, 2] * arrInnov[2]) +
    (arrL_Obs[2, 3] * arrInnov[3]) +
    (arrL_Obs[2, 4] * arrInnov[4]) +
    (arrL_Obs[2, 5] * arrInnov[5]) +
    (arrL_Obs[2, 6] * arrInnov[6]) +
    (arrL_Obs[2, 7] * arrInnov[7]) +
    (arrL_Obs[2, 8] * arrInnov[8]);

(* Corrected State Estimate Row 3: x3: Chuck Outer Edge Guard Temp [deg C] *)
arrX_Est[3] := arrX_Pred[3] +
    (arrL_Obs[3, 1] * arrInnov[1]) +
    (arrL_Obs[3, 2] * arrInnov[2]) +
    (arrL_Obs[3, 3] * arrInnov[3]) +
    (arrL_Obs[3, 4] * arrInnov[4]) +
    (arrL_Obs[3, 5] * arrInnov[5]) +
    (arrL_Obs[3, 6] * arrInnov[6]) +
    (arrL_Obs[3, 7] * arrInnov[7]) +
    (arrL_Obs[3, 8] * arrInnov[8]);

(* Corrected State Estimate Row 4: x4: Thermo-Elastic Wafer Bow Deflection [um] *)
arrX_Est[4] := arrX_Pred[4] +
    (arrL_Obs[4, 1] * arrInnov[1]) +
    (arrL_Obs[4, 2] * arrInnov[2]) +
    (arrL_Obs[4, 3] * arrInnov[3]) +
    (arrL_Obs[4, 4] * arrInnov[4]) +
    (arrL_Obs[4, 5] * arrInnov[5]) +
    (arrL_Obs[4, 6] * arrInnov[6]) +
    (arrL_Obs[4, 7] * arrInnov[7]) +
    (arrL_Obs[4, 8] * arrInnov[8]);

(* Corrected State Estimate Row 5: x5: Hexapod X Micro-Stage Tracking Error [um] *)
arrX_Est[5] := arrX_Pred[5] +
    (arrL_Obs[5, 1] * arrInnov[1]) +
    (arrL_Obs[5, 2] * arrInnov[2]) +
    (arrL_Obs[5, 3] * arrInnov[3]) +
    (arrL_Obs[5, 4] * arrInnov[4]) +
    (arrL_Obs[5, 5] * arrInnov[5]) +
    (arrL_Obs[5, 6] * arrInnov[6]) +
    (arrL_Obs[5, 7] * arrInnov[7]) +
    (arrL_Obs[5, 8] * arrInnov[8]);

(* Corrected State Estimate Row 6: x6: Hexapod Y Micro-Stage Tracking Error [um] *)
arrX_Est[6] := arrX_Pred[6] +
    (arrL_Obs[6, 1] * arrInnov[1]) +
    (arrL_Obs[6, 2] * arrInnov[2]) +
    (arrL_Obs[6, 3] * arrInnov[3]) +
    (arrL_Obs[6, 4] * arrInnov[4]) +
    (arrL_Obs[6, 5] * arrInnov[5]) +
    (arrL_Obs[6, 6] * arrInnov[6]) +
    (arrL_Obs[6, 7] * arrInnov[7]) +
    (arrL_Obs[6, 8] * arrInnov[8]);

(* Corrected State Estimate Row 7: x7: Piezo Z-Overdrive Structural Compliance [um] *)
arrX_Est[7] := arrX_Pred[7] +
    (arrL_Obs[7, 1] * arrInnov[1]) +
    (arrL_Obs[7, 2] * arrInnov[2]) +
    (arrL_Obs[7, 3] * arrInnov[3]) +
    (arrL_Obs[7, 4] * arrInnov[4]) +
    (arrL_Obs[7, 5] * arrInnov[5]) +
    (arrL_Obs[7, 6] * arrInnov[6]) +
    (arrL_Obs[7, 7] * arrInnov[7]) +
    (arrL_Obs[7, 8] * arrInnov[8]);

(* Corrected State Estimate Row 8: x8: Probe-to-Pad Contact Force Dynamics [N] *)
arrX_Est[8] := arrX_Pred[8] +
    (arrL_Obs[8, 1] * arrInnov[1]) +
    (arrL_Obs[8, 2] * arrInnov[2]) +
    (arrL_Obs[8, 3] * arrInnov[3]) +
    (arrL_Obs[8, 4] * arrInnov[4]) +
    (arrL_Obs[8, 5] * arrInnov[5]) +
    (arrL_Obs[8, 6] * arrInnov[6]) +
    (arrL_Obs[8, 7] * arrInnov[7]) +
    (arrL_Obs[8, 8] * arrInnov[8]);

(* --- 2.6 Physical Clamping & Wafer Bow State Export --- *)
IF arrX_Est[1] < -55.0 THEN arrX_Est[1] := -55.0; ELSIF arrX_Est[1] > 175.0 THEN arrX_Est[1] := 175.0; END_IF;
IF arrX_Est[2] < -55.0 THEN arrX_Est[2] := -55.0; ELSIF arrX_Est[2] > 175.0 THEN arrX_Est[2] := 175.0; END_IF;
IF arrX_Est[3] < -55.0 THEN arrX_Est[3] := -55.0; ELSIF arrX_Est[3] > 175.0 THEN arrX_Est[3] := 175.0; END_IF;
IF arrX_Est[4] < -150.0 THEN arrX_Est[4] := -150.0; ELSIF arrX_Est[4] > 150.0 THEN arrX_Est[4] := 150.0; END_IF;
IF arrX_Est[8] < -10.0 THEN arrX_Est[8] := -10.0; ELSIF arrX_Est[8] > 160.0 THEN arrX_Est[8] := 160.0; END_IF;
rEstWaferBow_um := arrX_Est[4];

(* --- 2.7 Silicon Wafer CTE Thermal Expansion & Abbe Offset Compensation --- *)
(* Reference calibration temperature = 25.0 [deg C]. Compensates 300mm Si radial growth + Invar chuck Z-growth *)
rTmp1 := arrX_Est[1] - 25.0; (* Core delta T [K] *)
rTmp2 := (rTargetX_um * rSiCTE_ppmK * rTmp1) + (0.45e-6 * rTargetX_um * (arrX_Est[3] - 25.0));
rTmp3 := (rTargetY_um * rSiCTE_ppmK * rTmp1) + (0.45e-6 * rTargetY_um * (arrX_Est[3] - 25.0));
rThermalExpCorrX_um := -rTmp2;
rThermalExpCorrY_um := -rTmp3;
(* Chuck vertical Z-stack thermal expansion (1.8 [um/K] effective ceramic + Cu base) *)
rThermalExpCorrZ_um := -(1.82 * rTmp1) - (0.35 * (rEstWaferBow_um));
(* Abbe lateral offset compensation from interferometric pitch/roll [urad] * arm [um] *)
rAbbeCompX_um := -(rHexEncRy_urad * 1.0e-6) * rAbbeOffsetZ_um;
rAbbeCompY_um :=  (rHexEncRx_urad * 1.0e-6) * rAbbeOffsetZ_um;

(* --- 2.8 6-DOF Hexapod Stewart-Platform SO(3) Rotation & Inverse Kinematics --- *)
(* Compute small-angle + full trigonometric SO(3) rotation matrix R = Rz(rz)*Ry(ry)*Rx(rx) *)
rTmp1 := rCmdHexRx_urad * 1.0e-6; (* Roll Rx [rad] *)
rTmp2 := rCmdHexRy_urad * 1.0e-6; (* Pitch Ry [rad] *)
rTmp3 := rCmdHexRz_urad * 1.0e-6; (* Yaw Rz [rad] *)
arrRotMat[1, 1] := COS(rTmp3) * COS(rTmp2);
arrRotMat[1, 2] := (COS(rTmp3) * SIN(rTmp2) * SIN(rTmp1)) - (SIN(rTmp3) * COS(rTmp1));
arrRotMat[1, 3] := (COS(rTmp3) * SIN(rTmp2) * COS(rTmp1)) + (SIN(rTmp3) * SIN(rTmp1));
arrRotMat[2, 1] := SIN(rTmp3) * COS(rTmp2);
arrRotMat[2, 2] := (SIN(rTmp3) * SIN(rTmp2) * SIN(rTmp1)) + (COS(rTmp3) * COS(rTmp1));
arrRotMat[2, 3] := (SIN(rTmp3) * SIN(rTmp2) * COS(rTmp1)) - (COS(rTmp3) * SIN(rTmp1));
arrRotMat[3, 1] := -SIN(rTmp2);
arrRotMat[3, 2] := COS(rTmp2) * SIN(rTmp1);
arrRotMat[3, 3] := COS(rTmp2) * COS(rTmp1);

(* Unrolled Inverse Kinematics for Struts 1..6: L_i = || P_vec + R*p_i - b_i ||_2 [um] *)
(* Strut 1 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[1]) + (arrRotMat[1,2]*arrHexPlatPosY[1]) + (arrRotMat[1,3]*arrHexPlatPosZ[1])) - arrHexBasePosX[1];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[1]) + (arrRotMat[2,2]*arrHexPlatPosY[1]) + (arrRotMat[2,3]*arrHexPlatPosZ[1])) - arrHexBasePosY[1];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[1]) + (arrRotMat[3,2]*arrHexPlatPosY[1]) + (arrRotMat[3,3]*arrHexPlatPosZ[1])) - arrHexBasePosZ[1];
arrCmdStrutLen_um[1] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* Strut 2 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[2]) + (arrRotMat[1,2]*arrHexPlatPosY[2]) + (arrRotMat[1,3]*arrHexPlatPosZ[2])) - arrHexBasePosX[2];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[2]) + (arrRotMat[2,2]*arrHexPlatPosY[2]) + (arrRotMat[2,3]*arrHexPlatPosZ[2])) - arrHexBasePosY[2];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[2]) + (arrRotMat[3,2]*arrHexPlatPosY[2]) + (arrRotMat[3,3]*arrHexPlatPosZ[2])) - arrHexBasePosZ[2];
arrCmdStrutLen_um[2] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* Strut 3 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[3]) + (arrRotMat[1,2]*arrHexPlatPosY[3]) + (arrRotMat[1,3]*arrHexPlatPosZ[3])) - arrHexBasePosX[3];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[3]) + (arrRotMat[2,2]*arrHexPlatPosY[3]) + (arrRotMat[2,3]*arrHexPlatPosZ[3])) - arrHexBasePosY[3];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[3]) + (arrRotMat[3,2]*arrHexPlatPosY[3]) + (arrRotMat[3,3]*arrHexPlatPosZ[3])) - arrHexBasePosZ[3];
arrCmdStrutLen_um[3] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* Strut 4 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[4]) + (arrRotMat[1,2]*arrHexPlatPosY[4]) + (arrRotMat[1,3]*arrHexPlatPosZ[4])) - arrHexBasePosX[4];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[4]) + (arrRotMat[2,2]*arrHexPlatPosY[4]) + (arrRotMat[2,3]*arrHexPlatPosZ[4])) - arrHexBasePosY[4];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[4]) + (arrRotMat[3,2]*arrHexPlatPosY[4]) + (arrRotMat[3,3]*arrHexPlatPosZ[4])) - arrHexBasePosZ[4];
arrCmdStrutLen_um[4] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* Strut 5 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[5]) + (arrRotMat[1,2]*arrHexPlatPosY[5]) + (arrRotMat[1,3]*arrHexPlatPosZ[5])) - arrHexBasePosX[5];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[5]) + (arrRotMat[2,2]*arrHexPlatPosY[5]) + (arrRotMat[2,3]*arrHexPlatPosZ[5])) - arrHexBasePosY[5];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[5]) + (arrRotMat[3,2]*arrHexPlatPosY[5]) + (arrRotMat[3,3]*arrHexPlatPosZ[5])) - arrHexBasePosZ[5];
arrCmdStrutLen_um[5] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* Strut 6 Vector Calculation *)
rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[6]) + (arrRotMat[1,2]*arrHexPlatPosY[6]) + (arrRotMat[1,3]*arrHexPlatPosZ[6])) - arrHexBasePosX[6];
rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[6]) + (arrRotMat[2,2]*arrHexPlatPosY[6]) + (arrRotMat[2,3]*arrHexPlatPosZ[6])) - arrHexBasePosY[6];
rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[6]) + (arrRotMat[3,2]*arrHexPlatPosY[6]) + (arrRotMat[3,3]*arrHexPlatPosZ[6])) - arrHexBasePosZ[6];
arrCmdStrutLen_um[6] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) VIA UNROLLED PGD          *)
(*          Minimize J = Sum_{k=0..7}[e^T Q e + u^T R u + du^T R_d du]        *)
(*                       + e_8^T P e_8                                        *)
(* ============================================================================ *)

(* --- 3.1 Thermal Ramp Slew-Limiter (-40.0 to +150.0 [deg C], max 0.35 [C/s]) --- *)
rTmp1 := rRecipeTempSP_degC;
IF rTmp1 < -40.0 THEN rTmp1 := -40.0; ELSIF rTmp1 > 150.0 THEN rTmp1 := 150.0; END_IF;
rTmp2 := rTmp1 - rTempRampTarget_degC;
rTmp3 := 0.35 * rDt; (* Max thermal ramp 0.35 [deg C/s] = 21.0 [deg C/min] *)
IF rTmp2 > rTmp3 THEN
    rTempRampTarget_degC := rTempRampTarget_degC + rTmp3;
ELSIF rTmp2 < -rTmp3 THEN
    rTempRampTarget_degC := rTempRampTarget_degC - rTmp3;
ELSE
    rTempRampTarget_degC := rTmp1;
END_IF;

(* --- 3.2 Construct N=8 Reference Trajectory arrX_Ref[0..8, 1..8] --- *)
arrX_Ref[0, 1] := rTempRampTarget_degC;
arrX_Ref[0, 2] := rTempRampTarget_degC;
arrX_Ref[0, 3] := rTempRampTarget_degC;
arrX_Ref[0, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[0, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[0, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[0, 7] := rRecipeOverdrive_um;
    arrX_Ref[0, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[0, 7] := 0.0;
    arrX_Ref[0, 8] := 0.0;
END_IF;
arrX_Ref[1, 1] := rTempRampTarget_degC;
arrX_Ref[1, 2] := rTempRampTarget_degC;
arrX_Ref[1, 3] := rTempRampTarget_degC;
arrX_Ref[1, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[1, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[1, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[1, 7] := rRecipeOverdrive_um;
    arrX_Ref[1, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[1, 7] := 0.0;
    arrX_Ref[1, 8] := 0.0;
END_IF;
arrX_Ref[2, 1] := rTempRampTarget_degC;
arrX_Ref[2, 2] := rTempRampTarget_degC;
arrX_Ref[2, 3] := rTempRampTarget_degC;
arrX_Ref[2, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[2, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[2, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[2, 7] := rRecipeOverdrive_um;
    arrX_Ref[2, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[2, 7] := 0.0;
    arrX_Ref[2, 8] := 0.0;
END_IF;
arrX_Ref[3, 1] := rTempRampTarget_degC;
arrX_Ref[3, 2] := rTempRampTarget_degC;
arrX_Ref[3, 3] := rTempRampTarget_degC;
arrX_Ref[3, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[3, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[3, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[3, 7] := rRecipeOverdrive_um;
    arrX_Ref[3, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[3, 7] := 0.0;
    arrX_Ref[3, 8] := 0.0;
END_IF;
arrX_Ref[4, 1] := rTempRampTarget_degC;
arrX_Ref[4, 2] := rTempRampTarget_degC;
arrX_Ref[4, 3] := rTempRampTarget_degC;
arrX_Ref[4, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[4, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[4, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[4, 7] := rRecipeOverdrive_um;
    arrX_Ref[4, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[4, 7] := 0.0;
    arrX_Ref[4, 8] := 0.0;
END_IF;
arrX_Ref[5, 1] := rTempRampTarget_degC;
arrX_Ref[5, 2] := rTempRampTarget_degC;
arrX_Ref[5, 3] := rTempRampTarget_degC;
arrX_Ref[5, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[5, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[5, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[5, 7] := rRecipeOverdrive_um;
    arrX_Ref[5, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[5, 7] := 0.0;
    arrX_Ref[5, 8] := 0.0;
END_IF;
arrX_Ref[6, 1] := rTempRampTarget_degC;
arrX_Ref[6, 2] := rTempRampTarget_degC;
arrX_Ref[6, 3] := rTempRampTarget_degC;
arrX_Ref[6, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[6, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[6, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[6, 7] := rRecipeOverdrive_um;
    arrX_Ref[6, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[6, 7] := 0.0;
    arrX_Ref[6, 8] := 0.0;
END_IF;
arrX_Ref[7, 1] := rTempRampTarget_degC;
arrX_Ref[7, 2] := rTempRampTarget_degC;
arrX_Ref[7, 3] := rTempRampTarget_degC;
arrX_Ref[7, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[7, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[7, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[7, 7] := rRecipeOverdrive_um;
    arrX_Ref[7, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[7, 7] := 0.0;
    arrX_Ref[7, 8] := 0.0;
END_IF;
arrX_Ref[8, 1] := rTempRampTarget_degC;
arrX_Ref[8, 2] := rTempRampTarget_degC;
arrX_Ref[8, 3] := rTempRampTarget_degC;
arrX_Ref[8, 4] := 0.0; (* Zero wafer warpage target [um] *)
arrX_Ref[8, 5] := 0.0; (* Zero Hexapod X error [um] *)
arrX_Ref[8, 6] := 0.0; (* Zero Hexapod Y error [um] *)
IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN
    arrX_Ref[8, 7] := rRecipeOverdrive_um;
    arrX_Ref[8, 8] := rRecipeContactForce_N;
ELSE
    arrX_Ref[8, 7] := 0.0;
    arrX_Ref[8, 8] := 0.0;
END_IF;

(* --- 3.3 Warm-Start Horizon Control Sequence U_Hor[0..7, 1..6] via Time-Shift --- *)
arrU_Hor[0, 1] := arrU_Hor[1, 1];
arrU_Hor[0, 2] := arrU_Hor[1, 2];
arrU_Hor[0, 3] := arrU_Hor[1, 3];
arrU_Hor[0, 4] := arrU_Hor[1, 4];
arrU_Hor[0, 5] := arrU_Hor[1, 5];
arrU_Hor[0, 6] := arrU_Hor[1, 6];
arrU_Hor[1, 1] := arrU_Hor[2, 1];
arrU_Hor[1, 2] := arrU_Hor[2, 2];
arrU_Hor[1, 3] := arrU_Hor[2, 3];
arrU_Hor[1, 4] := arrU_Hor[2, 4];
arrU_Hor[1, 5] := arrU_Hor[2, 5];
arrU_Hor[1, 6] := arrU_Hor[2, 6];
arrU_Hor[2, 1] := arrU_Hor[3, 1];
arrU_Hor[2, 2] := arrU_Hor[3, 2];
arrU_Hor[2, 3] := arrU_Hor[3, 3];
arrU_Hor[2, 4] := arrU_Hor[3, 4];
arrU_Hor[2, 5] := arrU_Hor[3, 5];
arrU_Hor[2, 6] := arrU_Hor[3, 6];
arrU_Hor[3, 1] := arrU_Hor[4, 1];
arrU_Hor[3, 2] := arrU_Hor[4, 2];
arrU_Hor[3, 3] := arrU_Hor[4, 3];
arrU_Hor[3, 4] := arrU_Hor[4, 4];
arrU_Hor[3, 5] := arrU_Hor[4, 5];
arrU_Hor[3, 6] := arrU_Hor[4, 6];
arrU_Hor[4, 1] := arrU_Hor[5, 1];
arrU_Hor[4, 2] := arrU_Hor[5, 2];
arrU_Hor[4, 3] := arrU_Hor[5, 3];
arrU_Hor[4, 4] := arrU_Hor[5, 4];
arrU_Hor[4, 5] := arrU_Hor[5, 5];
arrU_Hor[4, 6] := arrU_Hor[5, 6];
arrU_Hor[5, 1] := arrU_Hor[6, 1];
arrU_Hor[5, 2] := arrU_Hor[6, 2];
arrU_Hor[5, 3] := arrU_Hor[6, 3];
arrU_Hor[5, 4] := arrU_Hor[6, 4];
arrU_Hor[5, 5] := arrU_Hor[6, 5];
arrU_Hor[5, 6] := arrU_Hor[6, 6];
arrU_Hor[6, 1] := arrU_Hor[7, 1];
arrU_Hor[6, 2] := arrU_Hor[7, 2];
arrU_Hor[6, 3] := arrU_Hor[7, 3];
arrU_Hor[6, 4] := arrU_Hor[7, 4];
arrU_Hor[6, 5] := arrU_Hor[7, 5];
arrU_Hor[6, 6] := arrU_Hor[7, 6];
arrU_Hor[7, 1] := arrU_Hor[6, 1];
arrU_Hor[7, 2] := arrU_Hor[6, 2];
arrU_Hor[7, 3] := arrU_Hor[6, 3];
arrU_Hor[7, 4] := arrU_Hor[6, 4];
arrU_Hor[7, 5] := arrU_Hor[6, 5];
arrU_Hor[7, 6] := arrU_Hor[6, 6];

(* Seed Horizon Root State x_hor[0] from State-Space Observer Estimate *)
arrX_Hor[0, 1] := arrX_Est[1];
arrX_Hor[0, 2] := arrX_Est[2];
arrX_Hor[0, 3] := arrX_Est[3];
arrX_Hor[0, 4] := arrX_Est[4];
arrX_Hor[0, 5] := arrX_Est[5];
arrX_Hor[0, 6] := arrX_Est[6];
arrX_Hor[0, 7] := arrX_Est[7];
arrX_Hor[0, 8] := arrX_Est[8];

(* ========================================================================== *)
(* MPC PGD PASS #1 (FULLY UNROLLED N=8 FORWARD ROLLOUT & COSTATE BACKPROP)    *)
(* ========================================================================== *)

(* --- Forward Rollout Stage k = 0 -> 1 --- *)
arrX_Hor[1, 1] :=
    (arrA[1, 1] * arrX_Hor[0, 1]) +
    (arrA[1, 2] * arrX_Hor[0, 2]) +
    (arrA[1, 3] * arrX_Hor[0, 3]) +
    (arrA[1, 4] * arrX_Hor[0, 4]) +
    (arrA[1, 5] * arrX_Hor[0, 5]) +
    (arrA[1, 6] * arrX_Hor[0, 6]) +
    (arrA[1, 7] * arrX_Hor[0, 7]) +
    (arrA[1, 8] * arrX_Hor[0, 8]) +
    (arrB[1, 1] * arrU_Hor[0, 1]) +
    (arrB[1, 2] * arrU_Hor[0, 2]) +
    (arrB[1, 3] * arrU_Hor[0, 3]) +
    (arrB[1, 4] * arrU_Hor[0, 4]) +
    (arrB[1, 5] * arrU_Hor[0, 5]) +
    (arrB[1, 6] * arrU_Hor[0, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[1, 2] :=
    (arrA[2, 1] * arrX_Hor[0, 1]) +
    (arrA[2, 2] * arrX_Hor[0, 2]) +
    (arrA[2, 3] * arrX_Hor[0, 3]) +
    (arrA[2, 4] * arrX_Hor[0, 4]) +
    (arrA[2, 5] * arrX_Hor[0, 5]) +
    (arrA[2, 6] * arrX_Hor[0, 6]) +
    (arrA[2, 7] * arrX_Hor[0, 7]) +
    (arrA[2, 8] * arrX_Hor[0, 8]) +
    (arrB[2, 1] * arrU_Hor[0, 1]) +
    (arrB[2, 2] * arrU_Hor[0, 2]) +
    (arrB[2, 3] * arrU_Hor[0, 3]) +
    (arrB[2, 4] * arrU_Hor[0, 4]) +
    (arrB[2, 5] * arrU_Hor[0, 5]) +
    (arrB[2, 6] * arrU_Hor[0, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[1, 3] :=
    (arrA[3, 1] * arrX_Hor[0, 1]) +
    (arrA[3, 2] * arrX_Hor[0, 2]) +
    (arrA[3, 3] * arrX_Hor[0, 3]) +
    (arrA[3, 4] * arrX_Hor[0, 4]) +
    (arrA[3, 5] * arrX_Hor[0, 5]) +
    (arrA[3, 6] * arrX_Hor[0, 6]) +
    (arrA[3, 7] * arrX_Hor[0, 7]) +
    (arrA[3, 8] * arrX_Hor[0, 8]) +
    (arrB[3, 1] * arrU_Hor[0, 1]) +
    (arrB[3, 2] * arrU_Hor[0, 2]) +
    (arrB[3, 3] * arrU_Hor[0, 3]) +
    (arrB[3, 4] * arrU_Hor[0, 4]) +
    (arrB[3, 5] * arrU_Hor[0, 5]) +
    (arrB[3, 6] * arrU_Hor[0, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[1, 4] :=
    (arrA[4, 1] * arrX_Hor[0, 1]) +
    (arrA[4, 2] * arrX_Hor[0, 2]) +
    (arrA[4, 3] * arrX_Hor[0, 3]) +
    (arrA[4, 4] * arrX_Hor[0, 4]) +
    (arrA[4, 5] * arrX_Hor[0, 5]) +
    (arrA[4, 6] * arrX_Hor[0, 6]) +
    (arrA[4, 7] * arrX_Hor[0, 7]) +
    (arrA[4, 8] * arrX_Hor[0, 8]) +
    (arrB[4, 1] * arrU_Hor[0, 1]) +
    (arrB[4, 2] * arrU_Hor[0, 2]) +
    (arrB[4, 3] * arrU_Hor[0, 3]) +
    (arrB[4, 4] * arrU_Hor[0, 4]) +
    (arrB[4, 5] * arrU_Hor[0, 5]) +
    (arrB[4, 6] * arrU_Hor[0, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[1, 5] :=
    (arrA[5, 1] * arrX_Hor[0, 1]) +
    (arrA[5, 2] * arrX_Hor[0, 2]) +
    (arrA[5, 3] * arrX_Hor[0, 3]) +
    (arrA[5, 4] * arrX_Hor[0, 4]) +
    (arrA[5, 5] * arrX_Hor[0, 5]) +
    (arrA[5, 6] * arrX_Hor[0, 6]) +
    (arrA[5, 7] * arrX_Hor[0, 7]) +
    (arrA[5, 8] * arrX_Hor[0, 8]) +
    (arrB[5, 1] * arrU_Hor[0, 1]) +
    (arrB[5, 2] * arrU_Hor[0, 2]) +
    (arrB[5, 3] * arrU_Hor[0, 3]) +
    (arrB[5, 4] * arrU_Hor[0, 4]) +
    (arrB[5, 5] * arrU_Hor[0, 5]) +
    (arrB[5, 6] * arrU_Hor[0, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[1, 6] :=
    (arrA[6, 1] * arrX_Hor[0, 1]) +
    (arrA[6, 2] * arrX_Hor[0, 2]) +
    (arrA[6, 3] * arrX_Hor[0, 3]) +
    (arrA[6, 4] * arrX_Hor[0, 4]) +
    (arrA[6, 5] * arrX_Hor[0, 5]) +
    (arrA[6, 6] * arrX_Hor[0, 6]) +
    (arrA[6, 7] * arrX_Hor[0, 7]) +
    (arrA[6, 8] * arrX_Hor[0, 8]) +
    (arrB[6, 1] * arrU_Hor[0, 1]) +
    (arrB[6, 2] * arrU_Hor[0, 2]) +
    (arrB[6, 3] * arrU_Hor[0, 3]) +
    (arrB[6, 4] * arrU_Hor[0, 4]) +
    (arrB[6, 5] * arrU_Hor[0, 5]) +
    (arrB[6, 6] * arrU_Hor[0, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[1, 7] :=
    (arrA[7, 1] * arrX_Hor[0, 1]) +
    (arrA[7, 2] * arrX_Hor[0, 2]) +
    (arrA[7, 3] * arrX_Hor[0, 3]) +
    (arrA[7, 4] * arrX_Hor[0, 4]) +
    (arrA[7, 5] * arrX_Hor[0, 5]) +
    (arrA[7, 6] * arrX_Hor[0, 6]) +
    (arrA[7, 7] * arrX_Hor[0, 7]) +
    (arrA[7, 8] * arrX_Hor[0, 8]) +
    (arrB[7, 1] * arrU_Hor[0, 1]) +
    (arrB[7, 2] * arrU_Hor[0, 2]) +
    (arrB[7, 3] * arrU_Hor[0, 3]) +
    (arrB[7, 4] * arrU_Hor[0, 4]) +
    (arrB[7, 5] * arrU_Hor[0, 5]) +
    (arrB[7, 6] * arrU_Hor[0, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[1, 8] :=
    (arrA[8, 1] * arrX_Hor[0, 1]) +
    (arrA[8, 2] * arrX_Hor[0, 2]) +
    (arrA[8, 3] * arrX_Hor[0, 3]) +
    (arrA[8, 4] * arrX_Hor[0, 4]) +
    (arrA[8, 5] * arrX_Hor[0, 5]) +
    (arrA[8, 6] * arrX_Hor[0, 6]) +
    (arrA[8, 7] * arrX_Hor[0, 7]) +
    (arrA[8, 8] * arrX_Hor[0, 8]) +
    (arrB[8, 1] * arrU_Hor[0, 1]) +
    (arrB[8, 2] * arrU_Hor[0, 2]) +
    (arrB[8, 3] * arrU_Hor[0, 3]) +
    (arrB[8, 4] * arrU_Hor[0, 4]) +
    (arrB[8, 5] * arrU_Hor[0, 5]) +
    (arrB[8, 6] * arrU_Hor[0, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 1 -> 2 --- *)
arrX_Hor[2, 1] :=
    (arrA[1, 1] * arrX_Hor[1, 1]) +
    (arrA[1, 2] * arrX_Hor[1, 2]) +
    (arrA[1, 3] * arrX_Hor[1, 3]) +
    (arrA[1, 4] * arrX_Hor[1, 4]) +
    (arrA[1, 5] * arrX_Hor[1, 5]) +
    (arrA[1, 6] * arrX_Hor[1, 6]) +
    (arrA[1, 7] * arrX_Hor[1, 7]) +
    (arrA[1, 8] * arrX_Hor[1, 8]) +
    (arrB[1, 1] * arrU_Hor[1, 1]) +
    (arrB[1, 2] * arrU_Hor[1, 2]) +
    (arrB[1, 3] * arrU_Hor[1, 3]) +
    (arrB[1, 4] * arrU_Hor[1, 4]) +
    (arrB[1, 5] * arrU_Hor[1, 5]) +
    (arrB[1, 6] * arrU_Hor[1, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[2, 2] :=
    (arrA[2, 1] * arrX_Hor[1, 1]) +
    (arrA[2, 2] * arrX_Hor[1, 2]) +
    (arrA[2, 3] * arrX_Hor[1, 3]) +
    (arrA[2, 4] * arrX_Hor[1, 4]) +
    (arrA[2, 5] * arrX_Hor[1, 5]) +
    (arrA[2, 6] * arrX_Hor[1, 6]) +
    (arrA[2, 7] * arrX_Hor[1, 7]) +
    (arrA[2, 8] * arrX_Hor[1, 8]) +
    (arrB[2, 1] * arrU_Hor[1, 1]) +
    (arrB[2, 2] * arrU_Hor[1, 2]) +
    (arrB[2, 3] * arrU_Hor[1, 3]) +
    (arrB[2, 4] * arrU_Hor[1, 4]) +
    (arrB[2, 5] * arrU_Hor[1, 5]) +
    (arrB[2, 6] * arrU_Hor[1, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[2, 3] :=
    (arrA[3, 1] * arrX_Hor[1, 1]) +
    (arrA[3, 2] * arrX_Hor[1, 2]) +
    (arrA[3, 3] * arrX_Hor[1, 3]) +
    (arrA[3, 4] * arrX_Hor[1, 4]) +
    (arrA[3, 5] * arrX_Hor[1, 5]) +
    (arrA[3, 6] * arrX_Hor[1, 6]) +
    (arrA[3, 7] * arrX_Hor[1, 7]) +
    (arrA[3, 8] * arrX_Hor[1, 8]) +
    (arrB[3, 1] * arrU_Hor[1, 1]) +
    (arrB[3, 2] * arrU_Hor[1, 2]) +
    (arrB[3, 3] * arrU_Hor[1, 3]) +
    (arrB[3, 4] * arrU_Hor[1, 4]) +
    (arrB[3, 5] * arrU_Hor[1, 5]) +
    (arrB[3, 6] * arrU_Hor[1, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[2, 4] :=
    (arrA[4, 1] * arrX_Hor[1, 1]) +
    (arrA[4, 2] * arrX_Hor[1, 2]) +
    (arrA[4, 3] * arrX_Hor[1, 3]) +
    (arrA[4, 4] * arrX_Hor[1, 4]) +
    (arrA[4, 5] * arrX_Hor[1, 5]) +
    (arrA[4, 6] * arrX_Hor[1, 6]) +
    (arrA[4, 7] * arrX_Hor[1, 7]) +
    (arrA[4, 8] * arrX_Hor[1, 8]) +
    (arrB[4, 1] * arrU_Hor[1, 1]) +
    (arrB[4, 2] * arrU_Hor[1, 2]) +
    (arrB[4, 3] * arrU_Hor[1, 3]) +
    (arrB[4, 4] * arrU_Hor[1, 4]) +
    (arrB[4, 5] * arrU_Hor[1, 5]) +
    (arrB[4, 6] * arrU_Hor[1, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[2, 5] :=
    (arrA[5, 1] * arrX_Hor[1, 1]) +
    (arrA[5, 2] * arrX_Hor[1, 2]) +
    (arrA[5, 3] * arrX_Hor[1, 3]) +
    (arrA[5, 4] * arrX_Hor[1, 4]) +
    (arrA[5, 5] * arrX_Hor[1, 5]) +
    (arrA[5, 6] * arrX_Hor[1, 6]) +
    (arrA[5, 7] * arrX_Hor[1, 7]) +
    (arrA[5, 8] * arrX_Hor[1, 8]) +
    (arrB[5, 1] * arrU_Hor[1, 1]) +
    (arrB[5, 2] * arrU_Hor[1, 2]) +
    (arrB[5, 3] * arrU_Hor[1, 3]) +
    (arrB[5, 4] * arrU_Hor[1, 4]) +
    (arrB[5, 5] * arrU_Hor[1, 5]) +
    (arrB[5, 6] * arrU_Hor[1, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[2, 6] :=
    (arrA[6, 1] * arrX_Hor[1, 1]) +
    (arrA[6, 2] * arrX_Hor[1, 2]) +
    (arrA[6, 3] * arrX_Hor[1, 3]) +
    (arrA[6, 4] * arrX_Hor[1, 4]) +
    (arrA[6, 5] * arrX_Hor[1, 5]) +
    (arrA[6, 6] * arrX_Hor[1, 6]) +
    (arrA[6, 7] * arrX_Hor[1, 7]) +
    (arrA[6, 8] * arrX_Hor[1, 8]) +
    (arrB[6, 1] * arrU_Hor[1, 1]) +
    (arrB[6, 2] * arrU_Hor[1, 2]) +
    (arrB[6, 3] * arrU_Hor[1, 3]) +
    (arrB[6, 4] * arrU_Hor[1, 4]) +
    (arrB[6, 5] * arrU_Hor[1, 5]) +
    (arrB[6, 6] * arrU_Hor[1, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[2, 7] :=
    (arrA[7, 1] * arrX_Hor[1, 1]) +
    (arrA[7, 2] * arrX_Hor[1, 2]) +
    (arrA[7, 3] * arrX_Hor[1, 3]) +
    (arrA[7, 4] * arrX_Hor[1, 4]) +
    (arrA[7, 5] * arrX_Hor[1, 5]) +
    (arrA[7, 6] * arrX_Hor[1, 6]) +
    (arrA[7, 7] * arrX_Hor[1, 7]) +
    (arrA[7, 8] * arrX_Hor[1, 8]) +
    (arrB[7, 1] * arrU_Hor[1, 1]) +
    (arrB[7, 2] * arrU_Hor[1, 2]) +
    (arrB[7, 3] * arrU_Hor[1, 3]) +
    (arrB[7, 4] * arrU_Hor[1, 4]) +
    (arrB[7, 5] * arrU_Hor[1, 5]) +
    (arrB[7, 6] * arrU_Hor[1, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[2, 8] :=
    (arrA[8, 1] * arrX_Hor[1, 1]) +
    (arrA[8, 2] * arrX_Hor[1, 2]) +
    (arrA[8, 3] * arrX_Hor[1, 3]) +
    (arrA[8, 4] * arrX_Hor[1, 4]) +
    (arrA[8, 5] * arrX_Hor[1, 5]) +
    (arrA[8, 6] * arrX_Hor[1, 6]) +
    (arrA[8, 7] * arrX_Hor[1, 7]) +
    (arrA[8, 8] * arrX_Hor[1, 8]) +
    (arrB[8, 1] * arrU_Hor[1, 1]) +
    (arrB[8, 2] * arrU_Hor[1, 2]) +
    (arrB[8, 3] * arrU_Hor[1, 3]) +
    (arrB[8, 4] * arrU_Hor[1, 4]) +
    (arrB[8, 5] * arrU_Hor[1, 5]) +
    (arrB[8, 6] * arrU_Hor[1, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 2 -> 3 --- *)
arrX_Hor[3, 1] :=
    (arrA[1, 1] * arrX_Hor[2, 1]) +
    (arrA[1, 2] * arrX_Hor[2, 2]) +
    (arrA[1, 3] * arrX_Hor[2, 3]) +
    (arrA[1, 4] * arrX_Hor[2, 4]) +
    (arrA[1, 5] * arrX_Hor[2, 5]) +
    (arrA[1, 6] * arrX_Hor[2, 6]) +
    (arrA[1, 7] * arrX_Hor[2, 7]) +
    (arrA[1, 8] * arrX_Hor[2, 8]) +
    (arrB[1, 1] * arrU_Hor[2, 1]) +
    (arrB[1, 2] * arrU_Hor[2, 2]) +
    (arrB[1, 3] * arrU_Hor[2, 3]) +
    (arrB[1, 4] * arrU_Hor[2, 4]) +
    (arrB[1, 5] * arrU_Hor[2, 5]) +
    (arrB[1, 6] * arrU_Hor[2, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[3, 2] :=
    (arrA[2, 1] * arrX_Hor[2, 1]) +
    (arrA[2, 2] * arrX_Hor[2, 2]) +
    (arrA[2, 3] * arrX_Hor[2, 3]) +
    (arrA[2, 4] * arrX_Hor[2, 4]) +
    (arrA[2, 5] * arrX_Hor[2, 5]) +
    (arrA[2, 6] * arrX_Hor[2, 6]) +
    (arrA[2, 7] * arrX_Hor[2, 7]) +
    (arrA[2, 8] * arrX_Hor[2, 8]) +
    (arrB[2, 1] * arrU_Hor[2, 1]) +
    (arrB[2, 2] * arrU_Hor[2, 2]) +
    (arrB[2, 3] * arrU_Hor[2, 3]) +
    (arrB[2, 4] * arrU_Hor[2, 4]) +
    (arrB[2, 5] * arrU_Hor[2, 5]) +
    (arrB[2, 6] * arrU_Hor[2, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[3, 3] :=
    (arrA[3, 1] * arrX_Hor[2, 1]) +
    (arrA[3, 2] * arrX_Hor[2, 2]) +
    (arrA[3, 3] * arrX_Hor[2, 3]) +
    (arrA[3, 4] * arrX_Hor[2, 4]) +
    (arrA[3, 5] * arrX_Hor[2, 5]) +
    (arrA[3, 6] * arrX_Hor[2, 6]) +
    (arrA[3, 7] * arrX_Hor[2, 7]) +
    (arrA[3, 8] * arrX_Hor[2, 8]) +
    (arrB[3, 1] * arrU_Hor[2, 1]) +
    (arrB[3, 2] * arrU_Hor[2, 2]) +
    (arrB[3, 3] * arrU_Hor[2, 3]) +
    (arrB[3, 4] * arrU_Hor[2, 4]) +
    (arrB[3, 5] * arrU_Hor[2, 5]) +
    (arrB[3, 6] * arrU_Hor[2, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[3, 4] :=
    (arrA[4, 1] * arrX_Hor[2, 1]) +
    (arrA[4, 2] * arrX_Hor[2, 2]) +
    (arrA[4, 3] * arrX_Hor[2, 3]) +
    (arrA[4, 4] * arrX_Hor[2, 4]) +
    (arrA[4, 5] * arrX_Hor[2, 5]) +
    (arrA[4, 6] * arrX_Hor[2, 6]) +
    (arrA[4, 7] * arrX_Hor[2, 7]) +
    (arrA[4, 8] * arrX_Hor[2, 8]) +
    (arrB[4, 1] * arrU_Hor[2, 1]) +
    (arrB[4, 2] * arrU_Hor[2, 2]) +
    (arrB[4, 3] * arrU_Hor[2, 3]) +
    (arrB[4, 4] * arrU_Hor[2, 4]) +
    (arrB[4, 5] * arrU_Hor[2, 5]) +
    (arrB[4, 6] * arrU_Hor[2, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[3, 5] :=
    (arrA[5, 1] * arrX_Hor[2, 1]) +
    (arrA[5, 2] * arrX_Hor[2, 2]) +
    (arrA[5, 3] * arrX_Hor[2, 3]) +
    (arrA[5, 4] * arrX_Hor[2, 4]) +
    (arrA[5, 5] * arrX_Hor[2, 5]) +
    (arrA[5, 6] * arrX_Hor[2, 6]) +
    (arrA[5, 7] * arrX_Hor[2, 7]) +
    (arrA[5, 8] * arrX_Hor[2, 8]) +
    (arrB[5, 1] * arrU_Hor[2, 1]) +
    (arrB[5, 2] * arrU_Hor[2, 2]) +
    (arrB[5, 3] * arrU_Hor[2, 3]) +
    (arrB[5, 4] * arrU_Hor[2, 4]) +
    (arrB[5, 5] * arrU_Hor[2, 5]) +
    (arrB[5, 6] * arrU_Hor[2, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[3, 6] :=
    (arrA[6, 1] * arrX_Hor[2, 1]) +
    (arrA[6, 2] * arrX_Hor[2, 2]) +
    (arrA[6, 3] * arrX_Hor[2, 3]) +
    (arrA[6, 4] * arrX_Hor[2, 4]) +
    (arrA[6, 5] * arrX_Hor[2, 5]) +
    (arrA[6, 6] * arrX_Hor[2, 6]) +
    (arrA[6, 7] * arrX_Hor[2, 7]) +
    (arrA[6, 8] * arrX_Hor[2, 8]) +
    (arrB[6, 1] * arrU_Hor[2, 1]) +
    (arrB[6, 2] * arrU_Hor[2, 2]) +
    (arrB[6, 3] * arrU_Hor[2, 3]) +
    (arrB[6, 4] * arrU_Hor[2, 4]) +
    (arrB[6, 5] * arrU_Hor[2, 5]) +
    (arrB[6, 6] * arrU_Hor[2, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[3, 7] :=
    (arrA[7, 1] * arrX_Hor[2, 1]) +
    (arrA[7, 2] * arrX_Hor[2, 2]) +
    (arrA[7, 3] * arrX_Hor[2, 3]) +
    (arrA[7, 4] * arrX_Hor[2, 4]) +
    (arrA[7, 5] * arrX_Hor[2, 5]) +
    (arrA[7, 6] * arrX_Hor[2, 6]) +
    (arrA[7, 7] * arrX_Hor[2, 7]) +
    (arrA[7, 8] * arrX_Hor[2, 8]) +
    (arrB[7, 1] * arrU_Hor[2, 1]) +
    (arrB[7, 2] * arrU_Hor[2, 2]) +
    (arrB[7, 3] * arrU_Hor[2, 3]) +
    (arrB[7, 4] * arrU_Hor[2, 4]) +
    (arrB[7, 5] * arrU_Hor[2, 5]) +
    (arrB[7, 6] * arrU_Hor[2, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[3, 8] :=
    (arrA[8, 1] * arrX_Hor[2, 1]) +
    (arrA[8, 2] * arrX_Hor[2, 2]) +
    (arrA[8, 3] * arrX_Hor[2, 3]) +
    (arrA[8, 4] * arrX_Hor[2, 4]) +
    (arrA[8, 5] * arrX_Hor[2, 5]) +
    (arrA[8, 6] * arrX_Hor[2, 6]) +
    (arrA[8, 7] * arrX_Hor[2, 7]) +
    (arrA[8, 8] * arrX_Hor[2, 8]) +
    (arrB[8, 1] * arrU_Hor[2, 1]) +
    (arrB[8, 2] * arrU_Hor[2, 2]) +
    (arrB[8, 3] * arrU_Hor[2, 3]) +
    (arrB[8, 4] * arrU_Hor[2, 4]) +
    (arrB[8, 5] * arrU_Hor[2, 5]) +
    (arrB[8, 6] * arrU_Hor[2, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 3 -> 4 --- *)
arrX_Hor[4, 1] :=
    (arrA[1, 1] * arrX_Hor[3, 1]) +
    (arrA[1, 2] * arrX_Hor[3, 2]) +
    (arrA[1, 3] * arrX_Hor[3, 3]) +
    (arrA[1, 4] * arrX_Hor[3, 4]) +
    (arrA[1, 5] * arrX_Hor[3, 5]) +
    (arrA[1, 6] * arrX_Hor[3, 6]) +
    (arrA[1, 7] * arrX_Hor[3, 7]) +
    (arrA[1, 8] * arrX_Hor[3, 8]) +
    (arrB[1, 1] * arrU_Hor[3, 1]) +
    (arrB[1, 2] * arrU_Hor[3, 2]) +
    (arrB[1, 3] * arrU_Hor[3, 3]) +
    (arrB[1, 4] * arrU_Hor[3, 4]) +
    (arrB[1, 5] * arrU_Hor[3, 5]) +
    (arrB[1, 6] * arrU_Hor[3, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[4, 2] :=
    (arrA[2, 1] * arrX_Hor[3, 1]) +
    (arrA[2, 2] * arrX_Hor[3, 2]) +
    (arrA[2, 3] * arrX_Hor[3, 3]) +
    (arrA[2, 4] * arrX_Hor[3, 4]) +
    (arrA[2, 5] * arrX_Hor[3, 5]) +
    (arrA[2, 6] * arrX_Hor[3, 6]) +
    (arrA[2, 7] * arrX_Hor[3, 7]) +
    (arrA[2, 8] * arrX_Hor[3, 8]) +
    (arrB[2, 1] * arrU_Hor[3, 1]) +
    (arrB[2, 2] * arrU_Hor[3, 2]) +
    (arrB[2, 3] * arrU_Hor[3, 3]) +
    (arrB[2, 4] * arrU_Hor[3, 4]) +
    (arrB[2, 5] * arrU_Hor[3, 5]) +
    (arrB[2, 6] * arrU_Hor[3, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[4, 3] :=
    (arrA[3, 1] * arrX_Hor[3, 1]) +
    (arrA[3, 2] * arrX_Hor[3, 2]) +
    (arrA[3, 3] * arrX_Hor[3, 3]) +
    (arrA[3, 4] * arrX_Hor[3, 4]) +
    (arrA[3, 5] * arrX_Hor[3, 5]) +
    (arrA[3, 6] * arrX_Hor[3, 6]) +
    (arrA[3, 7] * arrX_Hor[3, 7]) +
    (arrA[3, 8] * arrX_Hor[3, 8]) +
    (arrB[3, 1] * arrU_Hor[3, 1]) +
    (arrB[3, 2] * arrU_Hor[3, 2]) +
    (arrB[3, 3] * arrU_Hor[3, 3]) +
    (arrB[3, 4] * arrU_Hor[3, 4]) +
    (arrB[3, 5] * arrU_Hor[3, 5]) +
    (arrB[3, 6] * arrU_Hor[3, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[4, 4] :=
    (arrA[4, 1] * arrX_Hor[3, 1]) +
    (arrA[4, 2] * arrX_Hor[3, 2]) +
    (arrA[4, 3] * arrX_Hor[3, 3]) +
    (arrA[4, 4] * arrX_Hor[3, 4]) +
    (arrA[4, 5] * arrX_Hor[3, 5]) +
    (arrA[4, 6] * arrX_Hor[3, 6]) +
    (arrA[4, 7] * arrX_Hor[3, 7]) +
    (arrA[4, 8] * arrX_Hor[3, 8]) +
    (arrB[4, 1] * arrU_Hor[3, 1]) +
    (arrB[4, 2] * arrU_Hor[3, 2]) +
    (arrB[4, 3] * arrU_Hor[3, 3]) +
    (arrB[4, 4] * arrU_Hor[3, 4]) +
    (arrB[4, 5] * arrU_Hor[3, 5]) +
    (arrB[4, 6] * arrU_Hor[3, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[4, 5] :=
    (arrA[5, 1] * arrX_Hor[3, 1]) +
    (arrA[5, 2] * arrX_Hor[3, 2]) +
    (arrA[5, 3] * arrX_Hor[3, 3]) +
    (arrA[5, 4] * arrX_Hor[3, 4]) +
    (arrA[5, 5] * arrX_Hor[3, 5]) +
    (arrA[5, 6] * arrX_Hor[3, 6]) +
    (arrA[5, 7] * arrX_Hor[3, 7]) +
    (arrA[5, 8] * arrX_Hor[3, 8]) +
    (arrB[5, 1] * arrU_Hor[3, 1]) +
    (arrB[5, 2] * arrU_Hor[3, 2]) +
    (arrB[5, 3] * arrU_Hor[3, 3]) +
    (arrB[5, 4] * arrU_Hor[3, 4]) +
    (arrB[5, 5] * arrU_Hor[3, 5]) +
    (arrB[5, 6] * arrU_Hor[3, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[4, 6] :=
    (arrA[6, 1] * arrX_Hor[3, 1]) +
    (arrA[6, 2] * arrX_Hor[3, 2]) +
    (arrA[6, 3] * arrX_Hor[3, 3]) +
    (arrA[6, 4] * arrX_Hor[3, 4]) +
    (arrA[6, 5] * arrX_Hor[3, 5]) +
    (arrA[6, 6] * arrX_Hor[3, 6]) +
    (arrA[6, 7] * arrX_Hor[3, 7]) +
    (arrA[6, 8] * arrX_Hor[3, 8]) +
    (arrB[6, 1] * arrU_Hor[3, 1]) +
    (arrB[6, 2] * arrU_Hor[3, 2]) +
    (arrB[6, 3] * arrU_Hor[3, 3]) +
    (arrB[6, 4] * arrU_Hor[3, 4]) +
    (arrB[6, 5] * arrU_Hor[3, 5]) +
    (arrB[6, 6] * arrU_Hor[3, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[4, 7] :=
    (arrA[7, 1] * arrX_Hor[3, 1]) +
    (arrA[7, 2] * arrX_Hor[3, 2]) +
    (arrA[7, 3] * arrX_Hor[3, 3]) +
    (arrA[7, 4] * arrX_Hor[3, 4]) +
    (arrA[7, 5] * arrX_Hor[3, 5]) +
    (arrA[7, 6] * arrX_Hor[3, 6]) +
    (arrA[7, 7] * arrX_Hor[3, 7]) +
    (arrA[7, 8] * arrX_Hor[3, 8]) +
    (arrB[7, 1] * arrU_Hor[3, 1]) +
    (arrB[7, 2] * arrU_Hor[3, 2]) +
    (arrB[7, 3] * arrU_Hor[3, 3]) +
    (arrB[7, 4] * arrU_Hor[3, 4]) +
    (arrB[7, 5] * arrU_Hor[3, 5]) +
    (arrB[7, 6] * arrU_Hor[3, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[4, 8] :=
    (arrA[8, 1] * arrX_Hor[3, 1]) +
    (arrA[8, 2] * arrX_Hor[3, 2]) +
    (arrA[8, 3] * arrX_Hor[3, 3]) +
    (arrA[8, 4] * arrX_Hor[3, 4]) +
    (arrA[8, 5] * arrX_Hor[3, 5]) +
    (arrA[8, 6] * arrX_Hor[3, 6]) +
    (arrA[8, 7] * arrX_Hor[3, 7]) +
    (arrA[8, 8] * arrX_Hor[3, 8]) +
    (arrB[8, 1] * arrU_Hor[3, 1]) +
    (arrB[8, 2] * arrU_Hor[3, 2]) +
    (arrB[8, 3] * arrU_Hor[3, 3]) +
    (arrB[8, 4] * arrU_Hor[3, 4]) +
    (arrB[8, 5] * arrU_Hor[3, 5]) +
    (arrB[8, 6] * arrU_Hor[3, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 4 -> 5 --- *)
arrX_Hor[5, 1] :=
    (arrA[1, 1] * arrX_Hor[4, 1]) +
    (arrA[1, 2] * arrX_Hor[4, 2]) +
    (arrA[1, 3] * arrX_Hor[4, 3]) +
    (arrA[1, 4] * arrX_Hor[4, 4]) +
    (arrA[1, 5] * arrX_Hor[4, 5]) +
    (arrA[1, 6] * arrX_Hor[4, 6]) +
    (arrA[1, 7] * arrX_Hor[4, 7]) +
    (arrA[1, 8] * arrX_Hor[4, 8]) +
    (arrB[1, 1] * arrU_Hor[4, 1]) +
    (arrB[1, 2] * arrU_Hor[4, 2]) +
    (arrB[1, 3] * arrU_Hor[4, 3]) +
    (arrB[1, 4] * arrU_Hor[4, 4]) +
    (arrB[1, 5] * arrU_Hor[4, 5]) +
    (arrB[1, 6] * arrU_Hor[4, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[5, 2] :=
    (arrA[2, 1] * arrX_Hor[4, 1]) +
    (arrA[2, 2] * arrX_Hor[4, 2]) +
    (arrA[2, 3] * arrX_Hor[4, 3]) +
    (arrA[2, 4] * arrX_Hor[4, 4]) +
    (arrA[2, 5] * arrX_Hor[4, 5]) +
    (arrA[2, 6] * arrX_Hor[4, 6]) +
    (arrA[2, 7] * arrX_Hor[4, 7]) +
    (arrA[2, 8] * arrX_Hor[4, 8]) +
    (arrB[2, 1] * arrU_Hor[4, 1]) +
    (arrB[2, 2] * arrU_Hor[4, 2]) +
    (arrB[2, 3] * arrU_Hor[4, 3]) +
    (arrB[2, 4] * arrU_Hor[4, 4]) +
    (arrB[2, 5] * arrU_Hor[4, 5]) +
    (arrB[2, 6] * arrU_Hor[4, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[5, 3] :=
    (arrA[3, 1] * arrX_Hor[4, 1]) +
    (arrA[3, 2] * arrX_Hor[4, 2]) +
    (arrA[3, 3] * arrX_Hor[4, 3]) +
    (arrA[3, 4] * arrX_Hor[4, 4]) +
    (arrA[3, 5] * arrX_Hor[4, 5]) +
    (arrA[3, 6] * arrX_Hor[4, 6]) +
    (arrA[3, 7] * arrX_Hor[4, 7]) +
    (arrA[3, 8] * arrX_Hor[4, 8]) +
    (arrB[3, 1] * arrU_Hor[4, 1]) +
    (arrB[3, 2] * arrU_Hor[4, 2]) +
    (arrB[3, 3] * arrU_Hor[4, 3]) +
    (arrB[3, 4] * arrU_Hor[4, 4]) +
    (arrB[3, 5] * arrU_Hor[4, 5]) +
    (arrB[3, 6] * arrU_Hor[4, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[5, 4] :=
    (arrA[4, 1] * arrX_Hor[4, 1]) +
    (arrA[4, 2] * arrX_Hor[4, 2]) +
    (arrA[4, 3] * arrX_Hor[4, 3]) +
    (arrA[4, 4] * arrX_Hor[4, 4]) +
    (arrA[4, 5] * arrX_Hor[4, 5]) +
    (arrA[4, 6] * arrX_Hor[4, 6]) +
    (arrA[4, 7] * arrX_Hor[4, 7]) +
    (arrA[4, 8] * arrX_Hor[4, 8]) +
    (arrB[4, 1] * arrU_Hor[4, 1]) +
    (arrB[4, 2] * arrU_Hor[4, 2]) +
    (arrB[4, 3] * arrU_Hor[4, 3]) +
    (arrB[4, 4] * arrU_Hor[4, 4]) +
    (arrB[4, 5] * arrU_Hor[4, 5]) +
    (arrB[4, 6] * arrU_Hor[4, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[5, 5] :=
    (arrA[5, 1] * arrX_Hor[4, 1]) +
    (arrA[5, 2] * arrX_Hor[4, 2]) +
    (arrA[5, 3] * arrX_Hor[4, 3]) +
    (arrA[5, 4] * arrX_Hor[4, 4]) +
    (arrA[5, 5] * arrX_Hor[4, 5]) +
    (arrA[5, 6] * arrX_Hor[4, 6]) +
    (arrA[5, 7] * arrX_Hor[4, 7]) +
    (arrA[5, 8] * arrX_Hor[4, 8]) +
    (arrB[5, 1] * arrU_Hor[4, 1]) +
    (arrB[5, 2] * arrU_Hor[4, 2]) +
    (arrB[5, 3] * arrU_Hor[4, 3]) +
    (arrB[5, 4] * arrU_Hor[4, 4]) +
    (arrB[5, 5] * arrU_Hor[4, 5]) +
    (arrB[5, 6] * arrU_Hor[4, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[5, 6] :=
    (arrA[6, 1] * arrX_Hor[4, 1]) +
    (arrA[6, 2] * arrX_Hor[4, 2]) +
    (arrA[6, 3] * arrX_Hor[4, 3]) +
    (arrA[6, 4] * arrX_Hor[4, 4]) +
    (arrA[6, 5] * arrX_Hor[4, 5]) +
    (arrA[6, 6] * arrX_Hor[4, 6]) +
    (arrA[6, 7] * arrX_Hor[4, 7]) +
    (arrA[6, 8] * arrX_Hor[4, 8]) +
    (arrB[6, 1] * arrU_Hor[4, 1]) +
    (arrB[6, 2] * arrU_Hor[4, 2]) +
    (arrB[6, 3] * arrU_Hor[4, 3]) +
    (arrB[6, 4] * arrU_Hor[4, 4]) +
    (arrB[6, 5] * arrU_Hor[4, 5]) +
    (arrB[6, 6] * arrU_Hor[4, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[5, 7] :=
    (arrA[7, 1] * arrX_Hor[4, 1]) +
    (arrA[7, 2] * arrX_Hor[4, 2]) +
    (arrA[7, 3] * arrX_Hor[4, 3]) +
    (arrA[7, 4] * arrX_Hor[4, 4]) +
    (arrA[7, 5] * arrX_Hor[4, 5]) +
    (arrA[7, 6] * arrX_Hor[4, 6]) +
    (arrA[7, 7] * arrX_Hor[4, 7]) +
    (arrA[7, 8] * arrX_Hor[4, 8]) +
    (arrB[7, 1] * arrU_Hor[4, 1]) +
    (arrB[7, 2] * arrU_Hor[4, 2]) +
    (arrB[7, 3] * arrU_Hor[4, 3]) +
    (arrB[7, 4] * arrU_Hor[4, 4]) +
    (arrB[7, 5] * arrU_Hor[4, 5]) +
    (arrB[7, 6] * arrU_Hor[4, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[5, 8] :=
    (arrA[8, 1] * arrX_Hor[4, 1]) +
    (arrA[8, 2] * arrX_Hor[4, 2]) +
    (arrA[8, 3] * arrX_Hor[4, 3]) +
    (arrA[8, 4] * arrX_Hor[4, 4]) +
    (arrA[8, 5] * arrX_Hor[4, 5]) +
    (arrA[8, 6] * arrX_Hor[4, 6]) +
    (arrA[8, 7] * arrX_Hor[4, 7]) +
    (arrA[8, 8] * arrX_Hor[4, 8]) +
    (arrB[8, 1] * arrU_Hor[4, 1]) +
    (arrB[8, 2] * arrU_Hor[4, 2]) +
    (arrB[8, 3] * arrU_Hor[4, 3]) +
    (arrB[8, 4] * arrU_Hor[4, 4]) +
    (arrB[8, 5] * arrU_Hor[4, 5]) +
    (arrB[8, 6] * arrU_Hor[4, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 5 -> 6 --- *)
arrX_Hor[6, 1] :=
    (arrA[1, 1] * arrX_Hor[5, 1]) +
    (arrA[1, 2] * arrX_Hor[5, 2]) +
    (arrA[1, 3] * arrX_Hor[5, 3]) +
    (arrA[1, 4] * arrX_Hor[5, 4]) +
    (arrA[1, 5] * arrX_Hor[5, 5]) +
    (arrA[1, 6] * arrX_Hor[5, 6]) +
    (arrA[1, 7] * arrX_Hor[5, 7]) +
    (arrA[1, 8] * arrX_Hor[5, 8]) +
    (arrB[1, 1] * arrU_Hor[5, 1]) +
    (arrB[1, 2] * arrU_Hor[5, 2]) +
    (arrB[1, 3] * arrU_Hor[5, 3]) +
    (arrB[1, 4] * arrU_Hor[5, 4]) +
    (arrB[1, 5] * arrU_Hor[5, 5]) +
    (arrB[1, 6] * arrU_Hor[5, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[6, 2] :=
    (arrA[2, 1] * arrX_Hor[5, 1]) +
    (arrA[2, 2] * arrX_Hor[5, 2]) +
    (arrA[2, 3] * arrX_Hor[5, 3]) +
    (arrA[2, 4] * arrX_Hor[5, 4]) +
    (arrA[2, 5] * arrX_Hor[5, 5]) +
    (arrA[2, 6] * arrX_Hor[5, 6]) +
    (arrA[2, 7] * arrX_Hor[5, 7]) +
    (arrA[2, 8] * arrX_Hor[5, 8]) +
    (arrB[2, 1] * arrU_Hor[5, 1]) +
    (arrB[2, 2] * arrU_Hor[5, 2]) +
    (arrB[2, 3] * arrU_Hor[5, 3]) +
    (arrB[2, 4] * arrU_Hor[5, 4]) +
    (arrB[2, 5] * arrU_Hor[5, 5]) +
    (arrB[2, 6] * arrU_Hor[5, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[6, 3] :=
    (arrA[3, 1] * arrX_Hor[5, 1]) +
    (arrA[3, 2] * arrX_Hor[5, 2]) +
    (arrA[3, 3] * arrX_Hor[5, 3]) +
    (arrA[3, 4] * arrX_Hor[5, 4]) +
    (arrA[3, 5] * arrX_Hor[5, 5]) +
    (arrA[3, 6] * arrX_Hor[5, 6]) +
    (arrA[3, 7] * arrX_Hor[5, 7]) +
    (arrA[3, 8] * arrX_Hor[5, 8]) +
    (arrB[3, 1] * arrU_Hor[5, 1]) +
    (arrB[3, 2] * arrU_Hor[5, 2]) +
    (arrB[3, 3] * arrU_Hor[5, 3]) +
    (arrB[3, 4] * arrU_Hor[5, 4]) +
    (arrB[3, 5] * arrU_Hor[5, 5]) +
    (arrB[3, 6] * arrU_Hor[5, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[6, 4] :=
    (arrA[4, 1] * arrX_Hor[5, 1]) +
    (arrA[4, 2] * arrX_Hor[5, 2]) +
    (arrA[4, 3] * arrX_Hor[5, 3]) +
    (arrA[4, 4] * arrX_Hor[5, 4]) +
    (arrA[4, 5] * arrX_Hor[5, 5]) +
    (arrA[4, 6] * arrX_Hor[5, 6]) +
    (arrA[4, 7] * arrX_Hor[5, 7]) +
    (arrA[4, 8] * arrX_Hor[5, 8]) +
    (arrB[4, 1] * arrU_Hor[5, 1]) +
    (arrB[4, 2] * arrU_Hor[5, 2]) +
    (arrB[4, 3] * arrU_Hor[5, 3]) +
    (arrB[4, 4] * arrU_Hor[5, 4]) +
    (arrB[4, 5] * arrU_Hor[5, 5]) +
    (arrB[4, 6] * arrU_Hor[5, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[6, 5] :=
    (arrA[5, 1] * arrX_Hor[5, 1]) +
    (arrA[5, 2] * arrX_Hor[5, 2]) +
    (arrA[5, 3] * arrX_Hor[5, 3]) +
    (arrA[5, 4] * arrX_Hor[5, 4]) +
    (arrA[5, 5] * arrX_Hor[5, 5]) +
    (arrA[5, 6] * arrX_Hor[5, 6]) +
    (arrA[5, 7] * arrX_Hor[5, 7]) +
    (arrA[5, 8] * arrX_Hor[5, 8]) +
    (arrB[5, 1] * arrU_Hor[5, 1]) +
    (arrB[5, 2] * arrU_Hor[5, 2]) +
    (arrB[5, 3] * arrU_Hor[5, 3]) +
    (arrB[5, 4] * arrU_Hor[5, 4]) +
    (arrB[5, 5] * arrU_Hor[5, 5]) +
    (arrB[5, 6] * arrU_Hor[5, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[6, 6] :=
    (arrA[6, 1] * arrX_Hor[5, 1]) +
    (arrA[6, 2] * arrX_Hor[5, 2]) +
    (arrA[6, 3] * arrX_Hor[5, 3]) +
    (arrA[6, 4] * arrX_Hor[5, 4]) +
    (arrA[6, 5] * arrX_Hor[5, 5]) +
    (arrA[6, 6] * arrX_Hor[5, 6]) +
    (arrA[6, 7] * arrX_Hor[5, 7]) +
    (arrA[6, 8] * arrX_Hor[5, 8]) +
    (arrB[6, 1] * arrU_Hor[5, 1]) +
    (arrB[6, 2] * arrU_Hor[5, 2]) +
    (arrB[6, 3] * arrU_Hor[5, 3]) +
    (arrB[6, 4] * arrU_Hor[5, 4]) +
    (arrB[6, 5] * arrU_Hor[5, 5]) +
    (arrB[6, 6] * arrU_Hor[5, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[6, 7] :=
    (arrA[7, 1] * arrX_Hor[5, 1]) +
    (arrA[7, 2] * arrX_Hor[5, 2]) +
    (arrA[7, 3] * arrX_Hor[5, 3]) +
    (arrA[7, 4] * arrX_Hor[5, 4]) +
    (arrA[7, 5] * arrX_Hor[5, 5]) +
    (arrA[7, 6] * arrX_Hor[5, 6]) +
    (arrA[7, 7] * arrX_Hor[5, 7]) +
    (arrA[7, 8] * arrX_Hor[5, 8]) +
    (arrB[7, 1] * arrU_Hor[5, 1]) +
    (arrB[7, 2] * arrU_Hor[5, 2]) +
    (arrB[7, 3] * arrU_Hor[5, 3]) +
    (arrB[7, 4] * arrU_Hor[5, 4]) +
    (arrB[7, 5] * arrU_Hor[5, 5]) +
    (arrB[7, 6] * arrU_Hor[5, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[6, 8] :=
    (arrA[8, 1] * arrX_Hor[5, 1]) +
    (arrA[8, 2] * arrX_Hor[5, 2]) +
    (arrA[8, 3] * arrX_Hor[5, 3]) +
    (arrA[8, 4] * arrX_Hor[5, 4]) +
    (arrA[8, 5] * arrX_Hor[5, 5]) +
    (arrA[8, 6] * arrX_Hor[5, 6]) +
    (arrA[8, 7] * arrX_Hor[5, 7]) +
    (arrA[8, 8] * arrX_Hor[5, 8]) +
    (arrB[8, 1] * arrU_Hor[5, 1]) +
    (arrB[8, 2] * arrU_Hor[5, 2]) +
    (arrB[8, 3] * arrU_Hor[5, 3]) +
    (arrB[8, 4] * arrU_Hor[5, 4]) +
    (arrB[8, 5] * arrU_Hor[5, 5]) +
    (arrB[8, 6] * arrU_Hor[5, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 6 -> 7 --- *)
arrX_Hor[7, 1] :=
    (arrA[1, 1] * arrX_Hor[6, 1]) +
    (arrA[1, 2] * arrX_Hor[6, 2]) +
    (arrA[1, 3] * arrX_Hor[6, 3]) +
    (arrA[1, 4] * arrX_Hor[6, 4]) +
    (arrA[1, 5] * arrX_Hor[6, 5]) +
    (arrA[1, 6] * arrX_Hor[6, 6]) +
    (arrA[1, 7] * arrX_Hor[6, 7]) +
    (arrA[1, 8] * arrX_Hor[6, 8]) +
    (arrB[1, 1] * arrU_Hor[6, 1]) +
    (arrB[1, 2] * arrU_Hor[6, 2]) +
    (arrB[1, 3] * arrU_Hor[6, 3]) +
    (arrB[1, 4] * arrU_Hor[6, 4]) +
    (arrB[1, 5] * arrU_Hor[6, 5]) +
    (arrB[1, 6] * arrU_Hor[6, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[7, 2] :=
    (arrA[2, 1] * arrX_Hor[6, 1]) +
    (arrA[2, 2] * arrX_Hor[6, 2]) +
    (arrA[2, 3] * arrX_Hor[6, 3]) +
    (arrA[2, 4] * arrX_Hor[6, 4]) +
    (arrA[2, 5] * arrX_Hor[6, 5]) +
    (arrA[2, 6] * arrX_Hor[6, 6]) +
    (arrA[2, 7] * arrX_Hor[6, 7]) +
    (arrA[2, 8] * arrX_Hor[6, 8]) +
    (arrB[2, 1] * arrU_Hor[6, 1]) +
    (arrB[2, 2] * arrU_Hor[6, 2]) +
    (arrB[2, 3] * arrU_Hor[6, 3]) +
    (arrB[2, 4] * arrU_Hor[6, 4]) +
    (arrB[2, 5] * arrU_Hor[6, 5]) +
    (arrB[2, 6] * arrU_Hor[6, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[7, 3] :=
    (arrA[3, 1] * arrX_Hor[6, 1]) +
    (arrA[3, 2] * arrX_Hor[6, 2]) +
    (arrA[3, 3] * arrX_Hor[6, 3]) +
    (arrA[3, 4] * arrX_Hor[6, 4]) +
    (arrA[3, 5] * arrX_Hor[6, 5]) +
    (arrA[3, 6] * arrX_Hor[6, 6]) +
    (arrA[3, 7] * arrX_Hor[6, 7]) +
    (arrA[3, 8] * arrX_Hor[6, 8]) +
    (arrB[3, 1] * arrU_Hor[6, 1]) +
    (arrB[3, 2] * arrU_Hor[6, 2]) +
    (arrB[3, 3] * arrU_Hor[6, 3]) +
    (arrB[3, 4] * arrU_Hor[6, 4]) +
    (arrB[3, 5] * arrU_Hor[6, 5]) +
    (arrB[3, 6] * arrU_Hor[6, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[7, 4] :=
    (arrA[4, 1] * arrX_Hor[6, 1]) +
    (arrA[4, 2] * arrX_Hor[6, 2]) +
    (arrA[4, 3] * arrX_Hor[6, 3]) +
    (arrA[4, 4] * arrX_Hor[6, 4]) +
    (arrA[4, 5] * arrX_Hor[6, 5]) +
    (arrA[4, 6] * arrX_Hor[6, 6]) +
    (arrA[4, 7] * arrX_Hor[6, 7]) +
    (arrA[4, 8] * arrX_Hor[6, 8]) +
    (arrB[4, 1] * arrU_Hor[6, 1]) +
    (arrB[4, 2] * arrU_Hor[6, 2]) +
    (arrB[4, 3] * arrU_Hor[6, 3]) +
    (arrB[4, 4] * arrU_Hor[6, 4]) +
    (arrB[4, 5] * arrU_Hor[6, 5]) +
    (arrB[4, 6] * arrU_Hor[6, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[7, 5] :=
    (arrA[5, 1] * arrX_Hor[6, 1]) +
    (arrA[5, 2] * arrX_Hor[6, 2]) +
    (arrA[5, 3] * arrX_Hor[6, 3]) +
    (arrA[5, 4] * arrX_Hor[6, 4]) +
    (arrA[5, 5] * arrX_Hor[6, 5]) +
    (arrA[5, 6] * arrX_Hor[6, 6]) +
    (arrA[5, 7] * arrX_Hor[6, 7]) +
    (arrA[5, 8] * arrX_Hor[6, 8]) +
    (arrB[5, 1] * arrU_Hor[6, 1]) +
    (arrB[5, 2] * arrU_Hor[6, 2]) +
    (arrB[5, 3] * arrU_Hor[6, 3]) +
    (arrB[5, 4] * arrU_Hor[6, 4]) +
    (arrB[5, 5] * arrU_Hor[6, 5]) +
    (arrB[5, 6] * arrU_Hor[6, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[7, 6] :=
    (arrA[6, 1] * arrX_Hor[6, 1]) +
    (arrA[6, 2] * arrX_Hor[6, 2]) +
    (arrA[6, 3] * arrX_Hor[6, 3]) +
    (arrA[6, 4] * arrX_Hor[6, 4]) +
    (arrA[6, 5] * arrX_Hor[6, 5]) +
    (arrA[6, 6] * arrX_Hor[6, 6]) +
    (arrA[6, 7] * arrX_Hor[6, 7]) +
    (arrA[6, 8] * arrX_Hor[6, 8]) +
    (arrB[6, 1] * arrU_Hor[6, 1]) +
    (arrB[6, 2] * arrU_Hor[6, 2]) +
    (arrB[6, 3] * arrU_Hor[6, 3]) +
    (arrB[6, 4] * arrU_Hor[6, 4]) +
    (arrB[6, 5] * arrU_Hor[6, 5]) +
    (arrB[6, 6] * arrU_Hor[6, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[7, 7] :=
    (arrA[7, 1] * arrX_Hor[6, 1]) +
    (arrA[7, 2] * arrX_Hor[6, 2]) +
    (arrA[7, 3] * arrX_Hor[6, 3]) +
    (arrA[7, 4] * arrX_Hor[6, 4]) +
    (arrA[7, 5] * arrX_Hor[6, 5]) +
    (arrA[7, 6] * arrX_Hor[6, 6]) +
    (arrA[7, 7] * arrX_Hor[6, 7]) +
    (arrA[7, 8] * arrX_Hor[6, 8]) +
    (arrB[7, 1] * arrU_Hor[6, 1]) +
    (arrB[7, 2] * arrU_Hor[6, 2]) +
    (arrB[7, 3] * arrU_Hor[6, 3]) +
    (arrB[7, 4] * arrU_Hor[6, 4]) +
    (arrB[7, 5] * arrU_Hor[6, 5]) +
    (arrB[7, 6] * arrU_Hor[6, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[7, 8] :=
    (arrA[8, 1] * arrX_Hor[6, 1]) +
    (arrA[8, 2] * arrX_Hor[6, 2]) +
    (arrA[8, 3] * arrX_Hor[6, 3]) +
    (arrA[8, 4] * arrX_Hor[6, 4]) +
    (arrA[8, 5] * arrX_Hor[6, 5]) +
    (arrA[8, 6] * arrX_Hor[6, 6]) +
    (arrA[8, 7] * arrX_Hor[6, 7]) +
    (arrA[8, 8] * arrX_Hor[6, 8]) +
    (arrB[8, 1] * arrU_Hor[6, 1]) +
    (arrB[8, 2] * arrU_Hor[6, 2]) +
    (arrB[8, 3] * arrU_Hor[6, 3]) +
    (arrB[8, 4] * arrU_Hor[6, 4]) +
    (arrB[8, 5] * arrU_Hor[6, 5]) +
    (arrB[8, 6] * arrU_Hor[6, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Forward Rollout Stage k = 7 -> 8 --- *)
arrX_Hor[8, 1] :=
    (arrA[1, 1] * arrX_Hor[7, 1]) +
    (arrA[1, 2] * arrX_Hor[7, 2]) +
    (arrA[1, 3] * arrX_Hor[7, 3]) +
    (arrA[1, 4] * arrX_Hor[7, 4]) +
    (arrA[1, 5] * arrX_Hor[7, 5]) +
    (arrA[1, 6] * arrX_Hor[7, 6]) +
    (arrA[1, 7] * arrX_Hor[7, 7]) +
    (arrA[1, 8] * arrX_Hor[7, 8]) +
    (arrB[1, 1] * arrU_Hor[7, 1]) +
    (arrB[1, 2] * arrU_Hor[7, 2]) +
    (arrB[1, 3] * arrU_Hor[7, 3]) +
    (arrB[1, 4] * arrU_Hor[7, 4]) +
    (arrB[1, 5] * arrU_Hor[7, 5]) +
    (arrB[1, 6] * arrU_Hor[7, 6]) +
    (arrEw[1, 1] * arrW_Dist[1]) +
    (arrEw[1, 2] * arrW_Dist[2]) +
    (arrEw[1, 3] * arrW_Dist[3]) +
    (arrEw[1, 4] * arrW_Dist[4]);
arrX_Hor[8, 2] :=
    (arrA[2, 1] * arrX_Hor[7, 1]) +
    (arrA[2, 2] * arrX_Hor[7, 2]) +
    (arrA[2, 3] * arrX_Hor[7, 3]) +
    (arrA[2, 4] * arrX_Hor[7, 4]) +
    (arrA[2, 5] * arrX_Hor[7, 5]) +
    (arrA[2, 6] * arrX_Hor[7, 6]) +
    (arrA[2, 7] * arrX_Hor[7, 7]) +
    (arrA[2, 8] * arrX_Hor[7, 8]) +
    (arrB[2, 1] * arrU_Hor[7, 1]) +
    (arrB[2, 2] * arrU_Hor[7, 2]) +
    (arrB[2, 3] * arrU_Hor[7, 3]) +
    (arrB[2, 4] * arrU_Hor[7, 4]) +
    (arrB[2, 5] * arrU_Hor[7, 5]) +
    (arrB[2, 6] * arrU_Hor[7, 6]) +
    (arrEw[2, 1] * arrW_Dist[1]) +
    (arrEw[2, 2] * arrW_Dist[2]) +
    (arrEw[2, 3] * arrW_Dist[3]) +
    (arrEw[2, 4] * arrW_Dist[4]);
arrX_Hor[8, 3] :=
    (arrA[3, 1] * arrX_Hor[7, 1]) +
    (arrA[3, 2] * arrX_Hor[7, 2]) +
    (arrA[3, 3] * arrX_Hor[7, 3]) +
    (arrA[3, 4] * arrX_Hor[7, 4]) +
    (arrA[3, 5] * arrX_Hor[7, 5]) +
    (arrA[3, 6] * arrX_Hor[7, 6]) +
    (arrA[3, 7] * arrX_Hor[7, 7]) +
    (arrA[3, 8] * arrX_Hor[7, 8]) +
    (arrB[3, 1] * arrU_Hor[7, 1]) +
    (arrB[3, 2] * arrU_Hor[7, 2]) +
    (arrB[3, 3] * arrU_Hor[7, 3]) +
    (arrB[3, 4] * arrU_Hor[7, 4]) +
    (arrB[3, 5] * arrU_Hor[7, 5]) +
    (arrB[3, 6] * arrU_Hor[7, 6]) +
    (arrEw[3, 1] * arrW_Dist[1]) +
    (arrEw[3, 2] * arrW_Dist[2]) +
    (arrEw[3, 3] * arrW_Dist[3]) +
    (arrEw[3, 4] * arrW_Dist[4]);
arrX_Hor[8, 4] :=
    (arrA[4, 1] * arrX_Hor[7, 1]) +
    (arrA[4, 2] * arrX_Hor[7, 2]) +
    (arrA[4, 3] * arrX_Hor[7, 3]) +
    (arrA[4, 4] * arrX_Hor[7, 4]) +
    (arrA[4, 5] * arrX_Hor[7, 5]) +
    (arrA[4, 6] * arrX_Hor[7, 6]) +
    (arrA[4, 7] * arrX_Hor[7, 7]) +
    (arrA[4, 8] * arrX_Hor[7, 8]) +
    (arrB[4, 1] * arrU_Hor[7, 1]) +
    (arrB[4, 2] * arrU_Hor[7, 2]) +
    (arrB[4, 3] * arrU_Hor[7, 3]) +
    (arrB[4, 4] * arrU_Hor[7, 4]) +
    (arrB[4, 5] * arrU_Hor[7, 5]) +
    (arrB[4, 6] * arrU_Hor[7, 6]) +
    (arrEw[4, 1] * arrW_Dist[1]) +
    (arrEw[4, 2] * arrW_Dist[2]) +
    (arrEw[4, 3] * arrW_Dist[3]) +
    (arrEw[4, 4] * arrW_Dist[4]);
arrX_Hor[8, 5] :=
    (arrA[5, 1] * arrX_Hor[7, 1]) +
    (arrA[5, 2] * arrX_Hor[7, 2]) +
    (arrA[5, 3] * arrX_Hor[7, 3]) +
    (arrA[5, 4] * arrX_Hor[7, 4]) +
    (arrA[5, 5] * arrX_Hor[7, 5]) +
    (arrA[5, 6] * arrX_Hor[7, 6]) +
    (arrA[5, 7] * arrX_Hor[7, 7]) +
    (arrA[5, 8] * arrX_Hor[7, 8]) +
    (arrB[5, 1] * arrU_Hor[7, 1]) +
    (arrB[5, 2] * arrU_Hor[7, 2]) +
    (arrB[5, 3] * arrU_Hor[7, 3]) +
    (arrB[5, 4] * arrU_Hor[7, 4]) +
    (arrB[5, 5] * arrU_Hor[7, 5]) +
    (arrB[5, 6] * arrU_Hor[7, 6]) +
    (arrEw[5, 1] * arrW_Dist[1]) +
    (arrEw[5, 2] * arrW_Dist[2]) +
    (arrEw[5, 3] * arrW_Dist[3]) +
    (arrEw[5, 4] * arrW_Dist[4]);
arrX_Hor[8, 6] :=
    (arrA[6, 1] * arrX_Hor[7, 1]) +
    (arrA[6, 2] * arrX_Hor[7, 2]) +
    (arrA[6, 3] * arrX_Hor[7, 3]) +
    (arrA[6, 4] * arrX_Hor[7, 4]) +
    (arrA[6, 5] * arrX_Hor[7, 5]) +
    (arrA[6, 6] * arrX_Hor[7, 6]) +
    (arrA[6, 7] * arrX_Hor[7, 7]) +
    (arrA[6, 8] * arrX_Hor[7, 8]) +
    (arrB[6, 1] * arrU_Hor[7, 1]) +
    (arrB[6, 2] * arrU_Hor[7, 2]) +
    (arrB[6, 3] * arrU_Hor[7, 3]) +
    (arrB[6, 4] * arrU_Hor[7, 4]) +
    (arrB[6, 5] * arrU_Hor[7, 5]) +
    (arrB[6, 6] * arrU_Hor[7, 6]) +
    (arrEw[6, 1] * arrW_Dist[1]) +
    (arrEw[6, 2] * arrW_Dist[2]) +
    (arrEw[6, 3] * arrW_Dist[3]) +
    (arrEw[6, 4] * arrW_Dist[4]);
arrX_Hor[8, 7] :=
    (arrA[7, 1] * arrX_Hor[7, 1]) +
    (arrA[7, 2] * arrX_Hor[7, 2]) +
    (arrA[7, 3] * arrX_Hor[7, 3]) +
    (arrA[7, 4] * arrX_Hor[7, 4]) +
    (arrA[7, 5] * arrX_Hor[7, 5]) +
    (arrA[7, 6] * arrX_Hor[7, 6]) +
    (arrA[7, 7] * arrX_Hor[7, 7]) +
    (arrA[7, 8] * arrX_Hor[7, 8]) +
    (arrB[7, 1] * arrU_Hor[7, 1]) +
    (arrB[7, 2] * arrU_Hor[7, 2]) +
    (arrB[7, 3] * arrU_Hor[7, 3]) +
    (arrB[7, 4] * arrU_Hor[7, 4]) +
    (arrB[7, 5] * arrU_Hor[7, 5]) +
    (arrB[7, 6] * arrU_Hor[7, 6]) +
    (arrEw[7, 1] * arrW_Dist[1]) +
    (arrEw[7, 2] * arrW_Dist[2]) +
    (arrEw[7, 3] * arrW_Dist[3]) +
    (arrEw[7, 4] * arrW_Dist[4]);
arrX_Hor[8, 8] :=
    (arrA[8, 1] * arrX_Hor[7, 1]) +
    (arrA[8, 2] * arrX_Hor[7, 2]) +
    (arrA[8, 3] * arrX_Hor[7, 3]) +
    (arrA[8, 4] * arrX_Hor[7, 4]) +
    (arrA[8, 5] * arrX_Hor[7, 5]) +
    (arrA[8, 6] * arrX_Hor[7, 6]) +
    (arrA[8, 7] * arrX_Hor[7, 7]) +
    (arrA[8, 8] * arrX_Hor[7, 8]) +
    (arrB[8, 1] * arrU_Hor[7, 1]) +
    (arrB[8, 2] * arrU_Hor[7, 2]) +
    (arrB[8, 3] * arrU_Hor[7, 3]) +
    (arrB[8, 4] * arrU_Hor[7, 4]) +
    (arrB[8, 5] * arrU_Hor[7, 5]) +
    (arrB[8, 6] * arrU_Hor[7, 6]) +
    (arrEw[8, 1] * arrW_Dist[1]) +
    (arrEw[8, 2] * arrW_Dist[2]) +
    (arrEw[8, 3] * arrW_Dist[3]) +
    (arrEw[8, 4] * arrW_Dist[4]);

(* --- Terminal Adjoint Costate lambda[8] = P_Term * (x_hor[8] - x_ref[8]) --- *)
arrLambda[8, 1] :=
    (arrP_Term[1, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[1, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[1, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[1, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[1, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[1, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[1, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[1, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 2] :=
    (arrP_Term[2, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[2, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[2, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[2, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[2, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[2, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[2, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[2, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 3] :=
    (arrP_Term[3, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[3, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[3, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[3, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[3, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[3, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[3, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[3, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 4] :=
    (arrP_Term[4, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[4, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[4, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[4, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[4, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[4, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[4, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[4, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 5] :=
    (arrP_Term[5, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[5, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[5, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[5, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[5, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[5, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[5, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[5, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 6] :=
    (arrP_Term[6, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[6, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[6, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[6, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[6, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[6, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[6, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[6, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 7] :=
    (arrP_Term[7, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[7, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[7, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[7, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[7, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[7, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[7, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[7, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
arrLambda[8, 8] :=
    (arrP_Term[8, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1])) +
    (arrP_Term[8, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2])) +
    (arrP_Term[8, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3])) +
    (arrP_Term[8, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4])) +
    (arrP_Term[8, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5])) +
    (arrP_Term[8, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6])) +
    (arrP_Term[8, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7])) +
    (arrP_Term[8, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));

(* --- Backward Adjoint Costate Stage k = 7 --- *)
arrLambda[7, 1] :=
    (arrQ[1, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[1, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[1, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[1, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[1, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[1, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[1, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[1, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 1] * arrLambda[8, 1]) +
    (arrA[2, 1] * arrLambda[8, 2]) +
    (arrA[3, 1] * arrLambda[8, 3]) +
    (arrA[4, 1] * arrLambda[8, 4]) +
    (arrA[5, 1] * arrLambda[8, 5]) +
    (arrA[6, 1] * arrLambda[8, 6]) +
    (arrA[7, 1] * arrLambda[8, 7]) +
    (arrA[8, 1] * arrLambda[8, 8]);
arrLambda[7, 2] :=
    (arrQ[2, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[2, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[2, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[2, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[2, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[2, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[2, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[2, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 2] * arrLambda[8, 1]) +
    (arrA[2, 2] * arrLambda[8, 2]) +
    (arrA[3, 2] * arrLambda[8, 3]) +
    (arrA[4, 2] * arrLambda[8, 4]) +
    (arrA[5, 2] * arrLambda[8, 5]) +
    (arrA[6, 2] * arrLambda[8, 6]) +
    (arrA[7, 2] * arrLambda[8, 7]) +
    (arrA[8, 2] * arrLambda[8, 8]);
arrLambda[7, 3] :=
    (arrQ[3, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[3, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[3, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[3, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[3, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[3, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[3, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[3, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 3] * arrLambda[8, 1]) +
    (arrA[2, 3] * arrLambda[8, 2]) +
    (arrA[3, 3] * arrLambda[8, 3]) +
    (arrA[4, 3] * arrLambda[8, 4]) +
    (arrA[5, 3] * arrLambda[8, 5]) +
    (arrA[6, 3] * arrLambda[8, 6]) +
    (arrA[7, 3] * arrLambda[8, 7]) +
    (arrA[8, 3] * arrLambda[8, 8]);
arrLambda[7, 4] :=
    (arrQ[4, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[4, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[4, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[4, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[4, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[4, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[4, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[4, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 4] * arrLambda[8, 1]) +
    (arrA[2, 4] * arrLambda[8, 2]) +
    (arrA[3, 4] * arrLambda[8, 3]) +
    (arrA[4, 4] * arrLambda[8, 4]) +
    (arrA[5, 4] * arrLambda[8, 5]) +
    (arrA[6, 4] * arrLambda[8, 6]) +
    (arrA[7, 4] * arrLambda[8, 7]) +
    (arrA[8, 4] * arrLambda[8, 8]);
arrLambda[7, 5] :=
    (arrQ[5, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[5, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[5, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[5, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[5, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[5, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[5, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[5, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 5] * arrLambda[8, 1]) +
    (arrA[2, 5] * arrLambda[8, 2]) +
    (arrA[3, 5] * arrLambda[8, 3]) +
    (arrA[4, 5] * arrLambda[8, 4]) +
    (arrA[5, 5] * arrLambda[8, 5]) +
    (arrA[6, 5] * arrLambda[8, 6]) +
    (arrA[7, 5] * arrLambda[8, 7]) +
    (arrA[8, 5] * arrLambda[8, 8]);
arrLambda[7, 6] :=
    (arrQ[6, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[6, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[6, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[6, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[6, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[6, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[6, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[6, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 6] * arrLambda[8, 1]) +
    (arrA[2, 6] * arrLambda[8, 2]) +
    (arrA[3, 6] * arrLambda[8, 3]) +
    (arrA[4, 6] * arrLambda[8, 4]) +
    (arrA[5, 6] * arrLambda[8, 5]) +
    (arrA[6, 6] * arrLambda[8, 6]) +
    (arrA[7, 6] * arrLambda[8, 7]) +
    (arrA[8, 6] * arrLambda[8, 8]);
arrLambda[7, 7] :=
    (arrQ[7, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[7, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[7, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[7, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[7, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[7, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[7, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[7, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 7] * arrLambda[8, 1]) +
    (arrA[2, 7] * arrLambda[8, 2]) +
    (arrA[3, 7] * arrLambda[8, 3]) +
    (arrA[4, 7] * arrLambda[8, 4]) +
    (arrA[5, 7] * arrLambda[8, 5]) +
    (arrA[6, 7] * arrLambda[8, 6]) +
    (arrA[7, 7] * arrLambda[8, 7]) +
    (arrA[8, 7] * arrLambda[8, 8]);
arrLambda[7, 8] :=
    (arrQ[8, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1])) +
    (arrQ[8, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2])) +
    (arrQ[8, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3])) +
    (arrQ[8, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4])) +
    (arrQ[8, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5])) +
    (arrQ[8, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6])) +
    (arrQ[8, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7])) +
    (arrQ[8, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8])) +
    (arrA[1, 8] * arrLambda[8, 1]) +
    (arrA[2, 8] * arrLambda[8, 2]) +
    (arrA[3, 8] * arrLambda[8, 3]) +
    (arrA[4, 8] * arrLambda[8, 4]) +
    (arrA[5, 8] * arrLambda[8, 5]) +
    (arrA[6, 8] * arrLambda[8, 6]) +
    (arrA[7, 8] * arrLambda[8, 7]) +
    (arrA[8, 8] * arrLambda[8, 8]);

(* --- Backward Adjoint Costate Stage k = 6 --- *)
arrLambda[6, 1] :=
    (arrQ[1, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[1, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[1, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[1, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[1, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[1, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[1, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[1, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 1] * arrLambda[7, 1]) +
    (arrA[2, 1] * arrLambda[7, 2]) +
    (arrA[3, 1] * arrLambda[7, 3]) +
    (arrA[4, 1] * arrLambda[7, 4]) +
    (arrA[5, 1] * arrLambda[7, 5]) +
    (arrA[6, 1] * arrLambda[7, 6]) +
    (arrA[7, 1] * arrLambda[7, 7]) +
    (arrA[8, 1] * arrLambda[7, 8]);
arrLambda[6, 2] :=
    (arrQ[2, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[2, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[2, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[2, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[2, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[2, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[2, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[2, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 2] * arrLambda[7, 1]) +
    (arrA[2, 2] * arrLambda[7, 2]) +
    (arrA[3, 2] * arrLambda[7, 3]) +
    (arrA[4, 2] * arrLambda[7, 4]) +
    (arrA[5, 2] * arrLambda[7, 5]) +
    (arrA[6, 2] * arrLambda[7, 6]) +
    (arrA[7, 2] * arrLambda[7, 7]) +
    (arrA[8, 2] * arrLambda[7, 8]);
arrLambda[6, 3] :=
    (arrQ[3, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[3, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[3, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[3, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[3, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[3, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[3, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[3, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 3] * arrLambda[7, 1]) +
    (arrA[2, 3] * arrLambda[7, 2]) +
    (arrA[3, 3] * arrLambda[7, 3]) +
    (arrA[4, 3] * arrLambda[7, 4]) +
    (arrA[5, 3] * arrLambda[7, 5]) +
    (arrA[6, 3] * arrLambda[7, 6]) +
    (arrA[7, 3] * arrLambda[7, 7]) +
    (arrA[8, 3] * arrLambda[7, 8]);
arrLambda[6, 4] :=
    (arrQ[4, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[4, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[4, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[4, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[4, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[4, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[4, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[4, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 4] * arrLambda[7, 1]) +
    (arrA[2, 4] * arrLambda[7, 2]) +
    (arrA[3, 4] * arrLambda[7, 3]) +
    (arrA[4, 4] * arrLambda[7, 4]) +
    (arrA[5, 4] * arrLambda[7, 5]) +
    (arrA[6, 4] * arrLambda[7, 6]) +
    (arrA[7, 4] * arrLambda[7, 7]) +
    (arrA[8, 4] * arrLambda[7, 8]);
arrLambda[6, 5] :=
    (arrQ[5, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[5, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[5, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[5, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[5, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[5, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[5, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[5, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 5] * arrLambda[7, 1]) +
    (arrA[2, 5] * arrLambda[7, 2]) +
    (arrA[3, 5] * arrLambda[7, 3]) +
    (arrA[4, 5] * arrLambda[7, 4]) +
    (arrA[5, 5] * arrLambda[7, 5]) +
    (arrA[6, 5] * arrLambda[7, 6]) +
    (arrA[7, 5] * arrLambda[7, 7]) +
    (arrA[8, 5] * arrLambda[7, 8]);
arrLambda[6, 6] :=
    (arrQ[6, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[6, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[6, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[6, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[6, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[6, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[6, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[6, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 6] * arrLambda[7, 1]) +
    (arrA[2, 6] * arrLambda[7, 2]) +
    (arrA[3, 6] * arrLambda[7, 3]) +
    (arrA[4, 6] * arrLambda[7, 4]) +
    (arrA[5, 6] * arrLambda[7, 5]) +
    (arrA[6, 6] * arrLambda[7, 6]) +
    (arrA[7, 6] * arrLambda[7, 7]) +
    (arrA[8, 6] * arrLambda[7, 8]);
arrLambda[6, 7] :=
    (arrQ[7, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[7, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[7, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[7, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[7, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[7, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[7, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[7, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 7] * arrLambda[7, 1]) +
    (arrA[2, 7] * arrLambda[7, 2]) +
    (arrA[3, 7] * arrLambda[7, 3]) +
    (arrA[4, 7] * arrLambda[7, 4]) +
    (arrA[5, 7] * arrLambda[7, 5]) +
    (arrA[6, 7] * arrLambda[7, 6]) +
    (arrA[7, 7] * arrLambda[7, 7]) +
    (arrA[8, 7] * arrLambda[7, 8]);
arrLambda[6, 8] :=
    (arrQ[8, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1])) +
    (arrQ[8, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2])) +
    (arrQ[8, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3])) +
    (arrQ[8, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4])) +
    (arrQ[8, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5])) +
    (arrQ[8, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6])) +
    (arrQ[8, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7])) +
    (arrQ[8, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8])) +
    (arrA[1, 8] * arrLambda[7, 1]) +
    (arrA[2, 8] * arrLambda[7, 2]) +
    (arrA[3, 8] * arrLambda[7, 3]) +
    (arrA[4, 8] * arrLambda[7, 4]) +
    (arrA[5, 8] * arrLambda[7, 5]) +
    (arrA[6, 8] * arrLambda[7, 6]) +
    (arrA[7, 8] * arrLambda[7, 7]) +
    (arrA[8, 8] * arrLambda[7, 8]);

(* --- Backward Adjoint Costate Stage k = 5 --- *)
arrLambda[5, 1] :=
    (arrQ[1, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[1, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[1, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[1, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[1, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[1, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[1, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[1, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 1] * arrLambda[6, 1]) +
    (arrA[2, 1] * arrLambda[6, 2]) +
    (arrA[3, 1] * arrLambda[6, 3]) +
    (arrA[4, 1] * arrLambda[6, 4]) +
    (arrA[5, 1] * arrLambda[6, 5]) +
    (arrA[6, 1] * arrLambda[6, 6]) +
    (arrA[7, 1] * arrLambda[6, 7]) +
    (arrA[8, 1] * arrLambda[6, 8]);
arrLambda[5, 2] :=
    (arrQ[2, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[2, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[2, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[2, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[2, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[2, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[2, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[2, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 2] * arrLambda[6, 1]) +
    (arrA[2, 2] * arrLambda[6, 2]) +
    (arrA[3, 2] * arrLambda[6, 3]) +
    (arrA[4, 2] * arrLambda[6, 4]) +
    (arrA[5, 2] * arrLambda[6, 5]) +
    (arrA[6, 2] * arrLambda[6, 6]) +
    (arrA[7, 2] * arrLambda[6, 7]) +
    (arrA[8, 2] * arrLambda[6, 8]);
arrLambda[5, 3] :=
    (arrQ[3, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[3, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[3, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[3, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[3, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[3, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[3, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[3, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 3] * arrLambda[6, 1]) +
    (arrA[2, 3] * arrLambda[6, 2]) +
    (arrA[3, 3] * arrLambda[6, 3]) +
    (arrA[4, 3] * arrLambda[6, 4]) +
    (arrA[5, 3] * arrLambda[6, 5]) +
    (arrA[6, 3] * arrLambda[6, 6]) +
    (arrA[7, 3] * arrLambda[6, 7]) +
    (arrA[8, 3] * arrLambda[6, 8]);
arrLambda[5, 4] :=
    (arrQ[4, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[4, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[4, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[4, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[4, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[4, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[4, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[4, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 4] * arrLambda[6, 1]) +
    (arrA[2, 4] * arrLambda[6, 2]) +
    (arrA[3, 4] * arrLambda[6, 3]) +
    (arrA[4, 4] * arrLambda[6, 4]) +
    (arrA[5, 4] * arrLambda[6, 5]) +
    (arrA[6, 4] * arrLambda[6, 6]) +
    (arrA[7, 4] * arrLambda[6, 7]) +
    (arrA[8, 4] * arrLambda[6, 8]);
arrLambda[5, 5] :=
    (arrQ[5, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[5, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[5, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[5, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[5, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[5, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[5, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[5, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 5] * arrLambda[6, 1]) +
    (arrA[2, 5] * arrLambda[6, 2]) +
    (arrA[3, 5] * arrLambda[6, 3]) +
    (arrA[4, 5] * arrLambda[6, 4]) +
    (arrA[5, 5] * arrLambda[6, 5]) +
    (arrA[6, 5] * arrLambda[6, 6]) +
    (arrA[7, 5] * arrLambda[6, 7]) +
    (arrA[8, 5] * arrLambda[6, 8]);
arrLambda[5, 6] :=
    (arrQ[6, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[6, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[6, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[6, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[6, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[6, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[6, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[6, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 6] * arrLambda[6, 1]) +
    (arrA[2, 6] * arrLambda[6, 2]) +
    (arrA[3, 6] * arrLambda[6, 3]) +
    (arrA[4, 6] * arrLambda[6, 4]) +
    (arrA[5, 6] * arrLambda[6, 5]) +
    (arrA[6, 6] * arrLambda[6, 6]) +
    (arrA[7, 6] * arrLambda[6, 7]) +
    (arrA[8, 6] * arrLambda[6, 8]);
arrLambda[5, 7] :=
    (arrQ[7, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[7, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[7, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[7, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[7, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[7, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[7, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[7, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 7] * arrLambda[6, 1]) +
    (arrA[2, 7] * arrLambda[6, 2]) +
    (arrA[3, 7] * arrLambda[6, 3]) +
    (arrA[4, 7] * arrLambda[6, 4]) +
    (arrA[5, 7] * arrLambda[6, 5]) +
    (arrA[6, 7] * arrLambda[6, 6]) +
    (arrA[7, 7] * arrLambda[6, 7]) +
    (arrA[8, 7] * arrLambda[6, 8]);
arrLambda[5, 8] :=
    (arrQ[8, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1])) +
    (arrQ[8, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2])) +
    (arrQ[8, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3])) +
    (arrQ[8, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4])) +
    (arrQ[8, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5])) +
    (arrQ[8, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6])) +
    (arrQ[8, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7])) +
    (arrQ[8, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8])) +
    (arrA[1, 8] * arrLambda[6, 1]) +
    (arrA[2, 8] * arrLambda[6, 2]) +
    (arrA[3, 8] * arrLambda[6, 3]) +
    (arrA[4, 8] * arrLambda[6, 4]) +
    (arrA[5, 8] * arrLambda[6, 5]) +
    (arrA[6, 8] * arrLambda[6, 6]) +
    (arrA[7, 8] * arrLambda[6, 7]) +
    (arrA[8, 8] * arrLambda[6, 8]);

(* --- Backward Adjoint Costate Stage k = 4 --- *)
arrLambda[4, 1] :=
    (arrQ[1, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[1, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[1, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[1, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[1, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[1, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[1, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[1, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 1] * arrLambda[5, 1]) +
    (arrA[2, 1] * arrLambda[5, 2]) +
    (arrA[3, 1] * arrLambda[5, 3]) +
    (arrA[4, 1] * arrLambda[5, 4]) +
    (arrA[5, 1] * arrLambda[5, 5]) +
    (arrA[6, 1] * arrLambda[5, 6]) +
    (arrA[7, 1] * arrLambda[5, 7]) +
    (arrA[8, 1] * arrLambda[5, 8]);
arrLambda[4, 2] :=
    (arrQ[2, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[2, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[2, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[2, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[2, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[2, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[2, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[2, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 2] * arrLambda[5, 1]) +
    (arrA[2, 2] * arrLambda[5, 2]) +
    (arrA[3, 2] * arrLambda[5, 3]) +
    (arrA[4, 2] * arrLambda[5, 4]) +
    (arrA[5, 2] * arrLambda[5, 5]) +
    (arrA[6, 2] * arrLambda[5, 6]) +
    (arrA[7, 2] * arrLambda[5, 7]) +
    (arrA[8, 2] * arrLambda[5, 8]);
arrLambda[4, 3] :=
    (arrQ[3, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[3, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[3, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[3, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[3, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[3, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[3, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[3, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 3] * arrLambda[5, 1]) +
    (arrA[2, 3] * arrLambda[5, 2]) +
    (arrA[3, 3] * arrLambda[5, 3]) +
    (arrA[4, 3] * arrLambda[5, 4]) +
    (arrA[5, 3] * arrLambda[5, 5]) +
    (arrA[6, 3] * arrLambda[5, 6]) +
    (arrA[7, 3] * arrLambda[5, 7]) +
    (arrA[8, 3] * arrLambda[5, 8]);
arrLambda[4, 4] :=
    (arrQ[4, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[4, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[4, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[4, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[4, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[4, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[4, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[4, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 4] * arrLambda[5, 1]) +
    (arrA[2, 4] * arrLambda[5, 2]) +
    (arrA[3, 4] * arrLambda[5, 3]) +
    (arrA[4, 4] * arrLambda[5, 4]) +
    (arrA[5, 4] * arrLambda[5, 5]) +
    (arrA[6, 4] * arrLambda[5, 6]) +
    (arrA[7, 4] * arrLambda[5, 7]) +
    (arrA[8, 4] * arrLambda[5, 8]);
arrLambda[4, 5] :=
    (arrQ[5, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[5, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[5, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[5, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[5, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[5, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[5, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[5, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 5] * arrLambda[5, 1]) +
    (arrA[2, 5] * arrLambda[5, 2]) +
    (arrA[3, 5] * arrLambda[5, 3]) +
    (arrA[4, 5] * arrLambda[5, 4]) +
    (arrA[5, 5] * arrLambda[5, 5]) +
    (arrA[6, 5] * arrLambda[5, 6]) +
    (arrA[7, 5] * arrLambda[5, 7]) +
    (arrA[8, 5] * arrLambda[5, 8]);
arrLambda[4, 6] :=
    (arrQ[6, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[6, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[6, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[6, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[6, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[6, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[6, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[6, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 6] * arrLambda[5, 1]) +
    (arrA[2, 6] * arrLambda[5, 2]) +
    (arrA[3, 6] * arrLambda[5, 3]) +
    (arrA[4, 6] * arrLambda[5, 4]) +
    (arrA[5, 6] * arrLambda[5, 5]) +
    (arrA[6, 6] * arrLambda[5, 6]) +
    (arrA[7, 6] * arrLambda[5, 7]) +
    (arrA[8, 6] * arrLambda[5, 8]);
arrLambda[4, 7] :=
    (arrQ[7, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[7, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[7, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[7, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[7, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[7, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[7, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[7, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 7] * arrLambda[5, 1]) +
    (arrA[2, 7] * arrLambda[5, 2]) +
    (arrA[3, 7] * arrLambda[5, 3]) +
    (arrA[4, 7] * arrLambda[5, 4]) +
    (arrA[5, 7] * arrLambda[5, 5]) +
    (arrA[6, 7] * arrLambda[5, 6]) +
    (arrA[7, 7] * arrLambda[5, 7]) +
    (arrA[8, 7] * arrLambda[5, 8]);
arrLambda[4, 8] :=
    (arrQ[8, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1])) +
    (arrQ[8, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2])) +
    (arrQ[8, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3])) +
    (arrQ[8, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4])) +
    (arrQ[8, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5])) +
    (arrQ[8, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6])) +
    (arrQ[8, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7])) +
    (arrQ[8, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8])) +
    (arrA[1, 8] * arrLambda[5, 1]) +
    (arrA[2, 8] * arrLambda[5, 2]) +
    (arrA[3, 8] * arrLambda[5, 3]) +
    (arrA[4, 8] * arrLambda[5, 4]) +
    (arrA[5, 8] * arrLambda[5, 5]) +
    (arrA[6, 8] * arrLambda[5, 6]) +
    (arrA[7, 8] * arrLambda[5, 7]) +
    (arrA[8, 8] * arrLambda[5, 8]);

(* --- Backward Adjoint Costate Stage k = 3 --- *)
arrLambda[3, 1] :=
    (arrQ[1, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[1, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[1, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[1, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[1, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[1, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[1, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[1, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 1] * arrLambda[4, 1]) +
    (arrA[2, 1] * arrLambda[4, 2]) +
    (arrA[3, 1] * arrLambda[4, 3]) +
    (arrA[4, 1] * arrLambda[4, 4]) +
    (arrA[5, 1] * arrLambda[4, 5]) +
    (arrA[6, 1] * arrLambda[4, 6]) +
    (arrA[7, 1] * arrLambda[4, 7]) +
    (arrA[8, 1] * arrLambda[4, 8]);
arrLambda[3, 2] :=
    (arrQ[2, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[2, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[2, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[2, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[2, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[2, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[2, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[2, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 2] * arrLambda[4, 1]) +
    (arrA[2, 2] * arrLambda[4, 2]) +
    (arrA[3, 2] * arrLambda[4, 3]) +
    (arrA[4, 2] * arrLambda[4, 4]) +
    (arrA[5, 2] * arrLambda[4, 5]) +
    (arrA[6, 2] * arrLambda[4, 6]) +
    (arrA[7, 2] * arrLambda[4, 7]) +
    (arrA[8, 2] * arrLambda[4, 8]);
arrLambda[3, 3] :=
    (arrQ[3, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[3, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[3, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[3, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[3, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[3, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[3, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[3, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 3] * arrLambda[4, 1]) +
    (arrA[2, 3] * arrLambda[4, 2]) +
    (arrA[3, 3] * arrLambda[4, 3]) +
    (arrA[4, 3] * arrLambda[4, 4]) +
    (arrA[5, 3] * arrLambda[4, 5]) +
    (arrA[6, 3] * arrLambda[4, 6]) +
    (arrA[7, 3] * arrLambda[4, 7]) +
    (arrA[8, 3] * arrLambda[4, 8]);
arrLambda[3, 4] :=
    (arrQ[4, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[4, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[4, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[4, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[4, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[4, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[4, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[4, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 4] * arrLambda[4, 1]) +
    (arrA[2, 4] * arrLambda[4, 2]) +
    (arrA[3, 4] * arrLambda[4, 3]) +
    (arrA[4, 4] * arrLambda[4, 4]) +
    (arrA[5, 4] * arrLambda[4, 5]) +
    (arrA[6, 4] * arrLambda[4, 6]) +
    (arrA[7, 4] * arrLambda[4, 7]) +
    (arrA[8, 4] * arrLambda[4, 8]);
arrLambda[3, 5] :=
    (arrQ[5, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[5, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[5, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[5, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[5, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[5, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[5, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[5, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 5] * arrLambda[4, 1]) +
    (arrA[2, 5] * arrLambda[4, 2]) +
    (arrA[3, 5] * arrLambda[4, 3]) +
    (arrA[4, 5] * arrLambda[4, 4]) +
    (arrA[5, 5] * arrLambda[4, 5]) +
    (arrA[6, 5] * arrLambda[4, 6]) +
    (arrA[7, 5] * arrLambda[4, 7]) +
    (arrA[8, 5] * arrLambda[4, 8]);
arrLambda[3, 6] :=
    (arrQ[6, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[6, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[6, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[6, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[6, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[6, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[6, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[6, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 6] * arrLambda[4, 1]) +
    (arrA[2, 6] * arrLambda[4, 2]) +
    (arrA[3, 6] * arrLambda[4, 3]) +
    (arrA[4, 6] * arrLambda[4, 4]) +
    (arrA[5, 6] * arrLambda[4, 5]) +
    (arrA[6, 6] * arrLambda[4, 6]) +
    (arrA[7, 6] * arrLambda[4, 7]) +
    (arrA[8, 6] * arrLambda[4, 8]);
arrLambda[3, 7] :=
    (arrQ[7, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[7, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[7, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[7, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[7, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[7, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[7, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[7, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 7] * arrLambda[4, 1]) +
    (arrA[2, 7] * arrLambda[4, 2]) +
    (arrA[3, 7] * arrLambda[4, 3]) +
    (arrA[4, 7] * arrLambda[4, 4]) +
    (arrA[5, 7] * arrLambda[4, 5]) +
    (arrA[6, 7] * arrLambda[4, 6]) +
    (arrA[7, 7] * arrLambda[4, 7]) +
    (arrA[8, 7] * arrLambda[4, 8]);
arrLambda[3, 8] :=
    (arrQ[8, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1])) +
    (arrQ[8, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2])) +
    (arrQ[8, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3])) +
    (arrQ[8, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4])) +
    (arrQ[8, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5])) +
    (arrQ[8, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6])) +
    (arrQ[8, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7])) +
    (arrQ[8, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8])) +
    (arrA[1, 8] * arrLambda[4, 1]) +
    (arrA[2, 8] * arrLambda[4, 2]) +
    (arrA[3, 8] * arrLambda[4, 3]) +
    (arrA[4, 8] * arrLambda[4, 4]) +
    (arrA[5, 8] * arrLambda[4, 5]) +
    (arrA[6, 8] * arrLambda[4, 6]) +
    (arrA[7, 8] * arrLambda[4, 7]) +
    (arrA[8, 8] * arrLambda[4, 8]);

(* --- Backward Adjoint Costate Stage k = 2 --- *)
arrLambda[2, 1] :=
    (arrQ[1, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[1, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[1, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[1, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[1, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[1, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[1, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[1, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 1] * arrLambda[3, 1]) +
    (arrA[2, 1] * arrLambda[3, 2]) +
    (arrA[3, 1] * arrLambda[3, 3]) +
    (arrA[4, 1] * arrLambda[3, 4]) +
    (arrA[5, 1] * arrLambda[3, 5]) +
    (arrA[6, 1] * arrLambda[3, 6]) +
    (arrA[7, 1] * arrLambda[3, 7]) +
    (arrA[8, 1] * arrLambda[3, 8]);
arrLambda[2, 2] :=
    (arrQ[2, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[2, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[2, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[2, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[2, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[2, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[2, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[2, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 2] * arrLambda[3, 1]) +
    (arrA[2, 2] * arrLambda[3, 2]) +
    (arrA[3, 2] * arrLambda[3, 3]) +
    (arrA[4, 2] * arrLambda[3, 4]) +
    (arrA[5, 2] * arrLambda[3, 5]) +
    (arrA[6, 2] * arrLambda[3, 6]) +
    (arrA[7, 2] * arrLambda[3, 7]) +
    (arrA[8, 2] * arrLambda[3, 8]);
arrLambda[2, 3] :=
    (arrQ[3, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[3, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[3, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[3, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[3, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[3, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[3, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[3, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 3] * arrLambda[3, 1]) +
    (arrA[2, 3] * arrLambda[3, 2]) +
    (arrA[3, 3] * arrLambda[3, 3]) +
    (arrA[4, 3] * arrLambda[3, 4]) +
    (arrA[5, 3] * arrLambda[3, 5]) +
    (arrA[6, 3] * arrLambda[3, 6]) +
    (arrA[7, 3] * arrLambda[3, 7]) +
    (arrA[8, 3] * arrLambda[3, 8]);
arrLambda[2, 4] :=
    (arrQ[4, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[4, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[4, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[4, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[4, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[4, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[4, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[4, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 4] * arrLambda[3, 1]) +
    (arrA[2, 4] * arrLambda[3, 2]) +
    (arrA[3, 4] * arrLambda[3, 3]) +
    (arrA[4, 4] * arrLambda[3, 4]) +
    (arrA[5, 4] * arrLambda[3, 5]) +
    (arrA[6, 4] * arrLambda[3, 6]) +
    (arrA[7, 4] * arrLambda[3, 7]) +
    (arrA[8, 4] * arrLambda[3, 8]);
arrLambda[2, 5] :=
    (arrQ[5, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[5, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[5, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[5, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[5, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[5, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[5, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[5, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 5] * arrLambda[3, 1]) +
    (arrA[2, 5] * arrLambda[3, 2]) +
    (arrA[3, 5] * arrLambda[3, 3]) +
    (arrA[4, 5] * arrLambda[3, 4]) +
    (arrA[5, 5] * arrLambda[3, 5]) +
    (arrA[6, 5] * arrLambda[3, 6]) +
    (arrA[7, 5] * arrLambda[3, 7]) +
    (arrA[8, 5] * arrLambda[3, 8]);
arrLambda[2, 6] :=
    (arrQ[6, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[6, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[6, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[6, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[6, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[6, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[6, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[6, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 6] * arrLambda[3, 1]) +
    (arrA[2, 6] * arrLambda[3, 2]) +
    (arrA[3, 6] * arrLambda[3, 3]) +
    (arrA[4, 6] * arrLambda[3, 4]) +
    (arrA[5, 6] * arrLambda[3, 5]) +
    (arrA[6, 6] * arrLambda[3, 6]) +
    (arrA[7, 6] * arrLambda[3, 7]) +
    (arrA[8, 6] * arrLambda[3, 8]);
arrLambda[2, 7] :=
    (arrQ[7, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[7, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[7, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[7, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[7, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[7, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[7, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[7, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 7] * arrLambda[3, 1]) +
    (arrA[2, 7] * arrLambda[3, 2]) +
    (arrA[3, 7] * arrLambda[3, 3]) +
    (arrA[4, 7] * arrLambda[3, 4]) +
    (arrA[5, 7] * arrLambda[3, 5]) +
    (arrA[6, 7] * arrLambda[3, 6]) +
    (arrA[7, 7] * arrLambda[3, 7]) +
    (arrA[8, 7] * arrLambda[3, 8]);
arrLambda[2, 8] :=
    (arrQ[8, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1])) +
    (arrQ[8, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2])) +
    (arrQ[8, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3])) +
    (arrQ[8, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4])) +
    (arrQ[8, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5])) +
    (arrQ[8, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6])) +
    (arrQ[8, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7])) +
    (arrQ[8, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8])) +
    (arrA[1, 8] * arrLambda[3, 1]) +
    (arrA[2, 8] * arrLambda[3, 2]) +
    (arrA[3, 8] * arrLambda[3, 3]) +
    (arrA[4, 8] * arrLambda[3, 4]) +
    (arrA[5, 8] * arrLambda[3, 5]) +
    (arrA[6, 8] * arrLambda[3, 6]) +
    (arrA[7, 8] * arrLambda[3, 7]) +
    (arrA[8, 8] * arrLambda[3, 8]);

(* --- Backward Adjoint Costate Stage k = 1 --- *)
arrLambda[1, 1] :=
    (arrQ[1, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[1, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[1, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[1, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[1, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[1, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[1, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[1, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 1] * arrLambda[2, 1]) +
    (arrA[2, 1] * arrLambda[2, 2]) +
    (arrA[3, 1] * arrLambda[2, 3]) +
    (arrA[4, 1] * arrLambda[2, 4]) +
    (arrA[5, 1] * arrLambda[2, 5]) +
    (arrA[6, 1] * arrLambda[2, 6]) +
    (arrA[7, 1] * arrLambda[2, 7]) +
    (arrA[8, 1] * arrLambda[2, 8]);
arrLambda[1, 2] :=
    (arrQ[2, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[2, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[2, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[2, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[2, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[2, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[2, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[2, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 2] * arrLambda[2, 1]) +
    (arrA[2, 2] * arrLambda[2, 2]) +
    (arrA[3, 2] * arrLambda[2, 3]) +
    (arrA[4, 2] * arrLambda[2, 4]) +
    (arrA[5, 2] * arrLambda[2, 5]) +
    (arrA[6, 2] * arrLambda[2, 6]) +
    (arrA[7, 2] * arrLambda[2, 7]) +
    (arrA[8, 2] * arrLambda[2, 8]);
arrLambda[1, 3] :=
    (arrQ[3, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[3, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[3, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[3, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[3, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[3, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[3, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[3, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 3] * arrLambda[2, 1]) +
    (arrA[2, 3] * arrLambda[2, 2]) +
    (arrA[3, 3] * arrLambda[2, 3]) +
    (arrA[4, 3] * arrLambda[2, 4]) +
    (arrA[5, 3] * arrLambda[2, 5]) +
    (arrA[6, 3] * arrLambda[2, 6]) +
    (arrA[7, 3] * arrLambda[2, 7]) +
    (arrA[8, 3] * arrLambda[2, 8]);
arrLambda[1, 4] :=
    (arrQ[4, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[4, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[4, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[4, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[4, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[4, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[4, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[4, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 4] * arrLambda[2, 1]) +
    (arrA[2, 4] * arrLambda[2, 2]) +
    (arrA[3, 4] * arrLambda[2, 3]) +
    (arrA[4, 4] * arrLambda[2, 4]) +
    (arrA[5, 4] * arrLambda[2, 5]) +
    (arrA[6, 4] * arrLambda[2, 6]) +
    (arrA[7, 4] * arrLambda[2, 7]) +
    (arrA[8, 4] * arrLambda[2, 8]);
arrLambda[1, 5] :=
    (arrQ[5, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[5, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[5, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[5, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[5, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[5, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[5, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[5, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 5] * arrLambda[2, 1]) +
    (arrA[2, 5] * arrLambda[2, 2]) +
    (arrA[3, 5] * arrLambda[2, 3]) +
    (arrA[4, 5] * arrLambda[2, 4]) +
    (arrA[5, 5] * arrLambda[2, 5]) +
    (arrA[6, 5] * arrLambda[2, 6]) +
    (arrA[7, 5] * arrLambda[2, 7]) +
    (arrA[8, 5] * arrLambda[2, 8]);
arrLambda[1, 6] :=
    (arrQ[6, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[6, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[6, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[6, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[6, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[6, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[6, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[6, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 6] * arrLambda[2, 1]) +
    (arrA[2, 6] * arrLambda[2, 2]) +
    (arrA[3, 6] * arrLambda[2, 3]) +
    (arrA[4, 6] * arrLambda[2, 4]) +
    (arrA[5, 6] * arrLambda[2, 5]) +
    (arrA[6, 6] * arrLambda[2, 6]) +
    (arrA[7, 6] * arrLambda[2, 7]) +
    (arrA[8, 6] * arrLambda[2, 8]);
arrLambda[1, 7] :=
    (arrQ[7, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[7, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[7, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[7, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[7, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[7, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[7, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[7, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 7] * arrLambda[2, 1]) +
    (arrA[2, 7] * arrLambda[2, 2]) +
    (arrA[3, 7] * arrLambda[2, 3]) +
    (arrA[4, 7] * arrLambda[2, 4]) +
    (arrA[5, 7] * arrLambda[2, 5]) +
    (arrA[6, 7] * arrLambda[2, 6]) +
    (arrA[7, 7] * arrLambda[2, 7]) +
    (arrA[8, 7] * arrLambda[2, 8]);
arrLambda[1, 8] :=
    (arrQ[8, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1])) +
    (arrQ[8, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2])) +
    (arrQ[8, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3])) +
    (arrQ[8, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4])) +
    (arrQ[8, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5])) +
    (arrQ[8, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6])) +
    (arrQ[8, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7])) +
    (arrQ[8, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8])) +
    (arrA[1, 8] * arrLambda[2, 1]) +
    (arrA[2, 8] * arrLambda[2, 2]) +
    (arrA[3, 8] * arrLambda[2, 3]) +
    (arrA[4, 8] * arrLambda[2, 4]) +
    (arrA[5, 8] * arrLambda[2, 5]) +
    (arrA[6, 8] * arrLambda[2, 6]) +
    (arrA[7, 8] * arrLambda[2, 7]) +
    (arrA[8, 8] * arrLambda[2, 8]);

(* --- Backward Adjoint Costate Stage k = 0 --- *)
arrLambda[0, 1] :=
    (arrQ[1, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[1, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[1, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[1, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[1, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[1, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[1, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[1, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 1] * arrLambda[1, 1]) +
    (arrA[2, 1] * arrLambda[1, 2]) +
    (arrA[3, 1] * arrLambda[1, 3]) +
    (arrA[4, 1] * arrLambda[1, 4]) +
    (arrA[5, 1] * arrLambda[1, 5]) +
    (arrA[6, 1] * arrLambda[1, 6]) +
    (arrA[7, 1] * arrLambda[1, 7]) +
    (arrA[8, 1] * arrLambda[1, 8]);
arrLambda[0, 2] :=
    (arrQ[2, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[2, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[2, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[2, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[2, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[2, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[2, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[2, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 2] * arrLambda[1, 1]) +
    (arrA[2, 2] * arrLambda[1, 2]) +
    (arrA[3, 2] * arrLambda[1, 3]) +
    (arrA[4, 2] * arrLambda[1, 4]) +
    (arrA[5, 2] * arrLambda[1, 5]) +
    (arrA[6, 2] * arrLambda[1, 6]) +
    (arrA[7, 2] * arrLambda[1, 7]) +
    (arrA[8, 2] * arrLambda[1, 8]);
arrLambda[0, 3] :=
    (arrQ[3, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[3, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[3, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[3, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[3, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[3, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[3, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[3, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 3] * arrLambda[1, 1]) +
    (arrA[2, 3] * arrLambda[1, 2]) +
    (arrA[3, 3] * arrLambda[1, 3]) +
    (arrA[4, 3] * arrLambda[1, 4]) +
    (arrA[5, 3] * arrLambda[1, 5]) +
    (arrA[6, 3] * arrLambda[1, 6]) +
    (arrA[7, 3] * arrLambda[1, 7]) +
    (arrA[8, 3] * arrLambda[1, 8]);
arrLambda[0, 4] :=
    (arrQ[4, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[4, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[4, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[4, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[4, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[4, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[4, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[4, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 4] * arrLambda[1, 1]) +
    (arrA[2, 4] * arrLambda[1, 2]) +
    (arrA[3, 4] * arrLambda[1, 3]) +
    (arrA[4, 4] * arrLambda[1, 4]) +
    (arrA[5, 4] * arrLambda[1, 5]) +
    (arrA[6, 4] * arrLambda[1, 6]) +
    (arrA[7, 4] * arrLambda[1, 7]) +
    (arrA[8, 4] * arrLambda[1, 8]);
arrLambda[0, 5] :=
    (arrQ[5, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[5, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[5, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[5, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[5, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[5, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[5, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[5, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 5] * arrLambda[1, 1]) +
    (arrA[2, 5] * arrLambda[1, 2]) +
    (arrA[3, 5] * arrLambda[1, 3]) +
    (arrA[4, 5] * arrLambda[1, 4]) +
    (arrA[5, 5] * arrLambda[1, 5]) +
    (arrA[6, 5] * arrLambda[1, 6]) +
    (arrA[7, 5] * arrLambda[1, 7]) +
    (arrA[8, 5] * arrLambda[1, 8]);
arrLambda[0, 6] :=
    (arrQ[6, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[6, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[6, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[6, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[6, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[6, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[6, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[6, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 6] * arrLambda[1, 1]) +
    (arrA[2, 6] * arrLambda[1, 2]) +
    (arrA[3, 6] * arrLambda[1, 3]) +
    (arrA[4, 6] * arrLambda[1, 4]) +
    (arrA[5, 6] * arrLambda[1, 5]) +
    (arrA[6, 6] * arrLambda[1, 6]) +
    (arrA[7, 6] * arrLambda[1, 7]) +
    (arrA[8, 6] * arrLambda[1, 8]);
arrLambda[0, 7] :=
    (arrQ[7, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[7, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[7, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[7, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[7, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[7, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[7, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[7, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 7] * arrLambda[1, 1]) +
    (arrA[2, 7] * arrLambda[1, 2]) +
    (arrA[3, 7] * arrLambda[1, 3]) +
    (arrA[4, 7] * arrLambda[1, 4]) +
    (arrA[5, 7] * arrLambda[1, 5]) +
    (arrA[6, 7] * arrLambda[1, 6]) +
    (arrA[7, 7] * arrLambda[1, 7]) +
    (arrA[8, 7] * arrLambda[1, 8]);
arrLambda[0, 8] :=
    (arrQ[8, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1])) +
    (arrQ[8, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2])) +
    (arrQ[8, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3])) +
    (arrQ[8, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4])) +
    (arrQ[8, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5])) +
    (arrQ[8, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6])) +
    (arrQ[8, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7])) +
    (arrQ[8, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8])) +
    (arrA[1, 8] * arrLambda[1, 1]) +
    (arrA[2, 8] * arrLambda[1, 2]) +
    (arrA[3, 8] * arrLambda[1, 3]) +
    (arrA[4, 8] * arrLambda[1, 4]) +
    (arrA[5, 8] * arrLambda[1, 5]) +
    (arrA[6, 8] * arrLambda[1, 6]) +
    (arrA[7, 8] * arrLambda[1, 7]) +
    (arrA[8, 8] * arrLambda[1, 8]);

(* --- Hamiltonian Gradient Evaluation & Box/Slew Projection (PGD Pass #1) --- *)
rMPC_GradNorm := 0.0;
(* Control Stage k = 0 *)
arrGradU[0, 1] :=
    (arrR[1, 1] * arrU_Hor[0, 1]) +
    (arrR[1, 2] * arrU_Hor[0, 2]) +
    (arrR[1, 3] * arrU_Hor[0, 3]) +
    (arrR[1, 4] * arrU_Hor[0, 4]) +
    (arrR[1, 5] * arrU_Hor[0, 5]) +
    (arrR[1, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[0, 1] - arrU_Prev[1])) +
    (arrB[1, 1] * arrLambda[1, 1]) +
    (arrB[2, 1] * arrLambda[1, 2]) +
    (arrB[3, 1] * arrLambda[1, 3]) +
    (arrB[4, 1] * arrLambda[1, 4]) +
    (arrB[5, 1] * arrLambda[1, 5]) +
    (arrB[6, 1] * arrLambda[1, 6]) +
    (arrB[7, 1] * arrLambda[1, 7]) +
    (arrB[8, 1] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 1] * arrGradU[0, 1]);
arrU_Hor[0, 1] := arrU_Hor[0, 1] - (0.008 * arrGradU[0, 1]);
IF arrU_Hor[0, 1] < arrU_Min[1] THEN arrU_Hor[0, 1] := arrU_Min[1];
ELSIF arrU_Hor[0, 1] > arrU_Max[1] THEN arrU_Hor[0, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[0, 1] - arrU_Prev[1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[0, 1] := arrU_Prev[1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[0, 1] := arrU_Prev[1] - arrDU_Max[1]; END_IF;
arrGradU[0, 2] :=
    (arrR[2, 1] * arrU_Hor[0, 1]) +
    (arrR[2, 2] * arrU_Hor[0, 2]) +
    (arrR[2, 3] * arrU_Hor[0, 3]) +
    (arrR[2, 4] * arrU_Hor[0, 4]) +
    (arrR[2, 5] * arrU_Hor[0, 5]) +
    (arrR[2, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[0, 2] - arrU_Prev[2])) +
    (arrB[1, 2] * arrLambda[1, 1]) +
    (arrB[2, 2] * arrLambda[1, 2]) +
    (arrB[3, 2] * arrLambda[1, 3]) +
    (arrB[4, 2] * arrLambda[1, 4]) +
    (arrB[5, 2] * arrLambda[1, 5]) +
    (arrB[6, 2] * arrLambda[1, 6]) +
    (arrB[7, 2] * arrLambda[1, 7]) +
    (arrB[8, 2] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 2] * arrGradU[0, 2]);
arrU_Hor[0, 2] := arrU_Hor[0, 2] - (0.008 * arrGradU[0, 2]);
IF arrU_Hor[0, 2] < arrU_Min[2] THEN arrU_Hor[0, 2] := arrU_Min[2];
ELSIF arrU_Hor[0, 2] > arrU_Max[2] THEN arrU_Hor[0, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[0, 2] - arrU_Prev[2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[0, 2] := arrU_Prev[2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[0, 2] := arrU_Prev[2] - arrDU_Max[2]; END_IF;
arrGradU[0, 3] :=
    (arrR[3, 1] * arrU_Hor[0, 1]) +
    (arrR[3, 2] * arrU_Hor[0, 2]) +
    (arrR[3, 3] * arrU_Hor[0, 3]) +
    (arrR[3, 4] * arrU_Hor[0, 4]) +
    (arrR[3, 5] * arrU_Hor[0, 5]) +
    (arrR[3, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[0, 3] - arrU_Prev[3])) +
    (arrB[1, 3] * arrLambda[1, 1]) +
    (arrB[2, 3] * arrLambda[1, 2]) +
    (arrB[3, 3] * arrLambda[1, 3]) +
    (arrB[4, 3] * arrLambda[1, 4]) +
    (arrB[5, 3] * arrLambda[1, 5]) +
    (arrB[6, 3] * arrLambda[1, 6]) +
    (arrB[7, 3] * arrLambda[1, 7]) +
    (arrB[8, 3] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 3] * arrGradU[0, 3]);
arrU_Hor[0, 3] := arrU_Hor[0, 3] - (0.008 * arrGradU[0, 3]);
IF arrU_Hor[0, 3] < arrU_Min[3] THEN arrU_Hor[0, 3] := arrU_Min[3];
ELSIF arrU_Hor[0, 3] > arrU_Max[3] THEN arrU_Hor[0, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[0, 3] - arrU_Prev[3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[0, 3] := arrU_Prev[3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[0, 3] := arrU_Prev[3] - arrDU_Max[3]; END_IF;
arrGradU[0, 4] :=
    (arrR[4, 1] * arrU_Hor[0, 1]) +
    (arrR[4, 2] * arrU_Hor[0, 2]) +
    (arrR[4, 3] * arrU_Hor[0, 3]) +
    (arrR[4, 4] * arrU_Hor[0, 4]) +
    (arrR[4, 5] * arrU_Hor[0, 5]) +
    (arrR[4, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[0, 4] - arrU_Prev[4])) +
    (arrB[1, 4] * arrLambda[1, 1]) +
    (arrB[2, 4] * arrLambda[1, 2]) +
    (arrB[3, 4] * arrLambda[1, 3]) +
    (arrB[4, 4] * arrLambda[1, 4]) +
    (arrB[5, 4] * arrLambda[1, 5]) +
    (arrB[6, 4] * arrLambda[1, 6]) +
    (arrB[7, 4] * arrLambda[1, 7]) +
    (arrB[8, 4] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 4] * arrGradU[0, 4]);
arrU_Hor[0, 4] := arrU_Hor[0, 4] - (0.002 * arrGradU[0, 4]);
IF arrU_Hor[0, 4] < arrU_Min[4] THEN arrU_Hor[0, 4] := arrU_Min[4];
ELSIF arrU_Hor[0, 4] > arrU_Max[4] THEN arrU_Hor[0, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[0, 4] - arrU_Prev[4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[0, 4] := arrU_Prev[4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[0, 4] := arrU_Prev[4] - arrDU_Max[4]; END_IF;
arrGradU[0, 5] :=
    (arrR[5, 1] * arrU_Hor[0, 1]) +
    (arrR[5, 2] * arrU_Hor[0, 2]) +
    (arrR[5, 3] * arrU_Hor[0, 3]) +
    (arrR[5, 4] * arrU_Hor[0, 4]) +
    (arrR[5, 5] * arrU_Hor[0, 5]) +
    (arrR[5, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[0, 5] - arrU_Prev[5])) +
    (arrB[1, 5] * arrLambda[1, 1]) +
    (arrB[2, 5] * arrLambda[1, 2]) +
    (arrB[3, 5] * arrLambda[1, 3]) +
    (arrB[4, 5] * arrLambda[1, 4]) +
    (arrB[5, 5] * arrLambda[1, 5]) +
    (arrB[6, 5] * arrLambda[1, 6]) +
    (arrB[7, 5] * arrLambda[1, 7]) +
    (arrB[8, 5] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 5] * arrGradU[0, 5]);
arrU_Hor[0, 5] := arrU_Hor[0, 5] - (0.002 * arrGradU[0, 5]);
IF arrU_Hor[0, 5] < arrU_Min[5] THEN arrU_Hor[0, 5] := arrU_Min[5];
ELSIF arrU_Hor[0, 5] > arrU_Max[5] THEN arrU_Hor[0, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[0, 5] - arrU_Prev[5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[0, 5] := arrU_Prev[5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[0, 5] := arrU_Prev[5] - arrDU_Max[5]; END_IF;
arrGradU[0, 6] :=
    (arrR[6, 1] * arrU_Hor[0, 1]) +
    (arrR[6, 2] * arrU_Hor[0, 2]) +
    (arrR[6, 3] * arrU_Hor[0, 3]) +
    (arrR[6, 4] * arrU_Hor[0, 4]) +
    (arrR[6, 5] * arrU_Hor[0, 5]) +
    (arrR[6, 6] * arrU_Hor[0, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[0, 6] - arrU_Prev[6])) +
    (arrB[1, 6] * arrLambda[1, 1]) +
    (arrB[2, 6] * arrLambda[1, 2]) +
    (arrB[3, 6] * arrLambda[1, 3]) +
    (arrB[4, 6] * arrLambda[1, 4]) +
    (arrB[5, 6] * arrLambda[1, 5]) +
    (arrB[6, 6] * arrLambda[1, 6]) +
    (arrB[7, 6] * arrLambda[1, 7]) +
    (arrB[8, 6] * arrLambda[1, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[0, 6] * arrGradU[0, 6]);
arrU_Hor[0, 6] := arrU_Hor[0, 6] - (0.020 * arrGradU[0, 6]);
IF arrU_Hor[0, 6] < arrU_Min[6] THEN arrU_Hor[0, 6] := arrU_Min[6];
ELSIF arrU_Hor[0, 6] > arrU_Max[6] THEN arrU_Hor[0, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[0, 6] - arrU_Prev[6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[0, 6] := arrU_Prev[6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[0, 6] := arrU_Prev[6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 1 *)
arrGradU[1, 1] :=
    (arrR[1, 1] * arrU_Hor[1, 1]) +
    (arrR[1, 2] * arrU_Hor[1, 2]) +
    (arrR[1, 3] * arrU_Hor[1, 3]) +
    (arrR[1, 4] * arrU_Hor[1, 4]) +
    (arrR[1, 5] * arrU_Hor[1, 5]) +
    (arrR[1, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[1, 1] - arrU_Hor[0, 1])) +
    (arrB[1, 1] * arrLambda[2, 1]) +
    (arrB[2, 1] * arrLambda[2, 2]) +
    (arrB[3, 1] * arrLambda[2, 3]) +
    (arrB[4, 1] * arrLambda[2, 4]) +
    (arrB[5, 1] * arrLambda[2, 5]) +
    (arrB[6, 1] * arrLambda[2, 6]) +
    (arrB[7, 1] * arrLambda[2, 7]) +
    (arrB[8, 1] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 1] * arrGradU[1, 1]);
arrU_Hor[1, 1] := arrU_Hor[1, 1] - (0.008 * arrGradU[1, 1]);
IF arrU_Hor[1, 1] < arrU_Min[1] THEN arrU_Hor[1, 1] := arrU_Min[1];
ELSIF arrU_Hor[1, 1] > arrU_Max[1] THEN arrU_Hor[1, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[1, 1] - arrU_Hor[0, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[1, 1] := arrU_Hor[0, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[1, 1] := arrU_Hor[0, 1] - arrDU_Max[1]; END_IF;
arrGradU[1, 2] :=
    (arrR[2, 1] * arrU_Hor[1, 1]) +
    (arrR[2, 2] * arrU_Hor[1, 2]) +
    (arrR[2, 3] * arrU_Hor[1, 3]) +
    (arrR[2, 4] * arrU_Hor[1, 4]) +
    (arrR[2, 5] * arrU_Hor[1, 5]) +
    (arrR[2, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[1, 2] - arrU_Hor[0, 2])) +
    (arrB[1, 2] * arrLambda[2, 1]) +
    (arrB[2, 2] * arrLambda[2, 2]) +
    (arrB[3, 2] * arrLambda[2, 3]) +
    (arrB[4, 2] * arrLambda[2, 4]) +
    (arrB[5, 2] * arrLambda[2, 5]) +
    (arrB[6, 2] * arrLambda[2, 6]) +
    (arrB[7, 2] * arrLambda[2, 7]) +
    (arrB[8, 2] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 2] * arrGradU[1, 2]);
arrU_Hor[1, 2] := arrU_Hor[1, 2] - (0.008 * arrGradU[1, 2]);
IF arrU_Hor[1, 2] < arrU_Min[2] THEN arrU_Hor[1, 2] := arrU_Min[2];
ELSIF arrU_Hor[1, 2] > arrU_Max[2] THEN arrU_Hor[1, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[1, 2] - arrU_Hor[0, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[1, 2] := arrU_Hor[0, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[1, 2] := arrU_Hor[0, 2] - arrDU_Max[2]; END_IF;
arrGradU[1, 3] :=
    (arrR[3, 1] * arrU_Hor[1, 1]) +
    (arrR[3, 2] * arrU_Hor[1, 2]) +
    (arrR[3, 3] * arrU_Hor[1, 3]) +
    (arrR[3, 4] * arrU_Hor[1, 4]) +
    (arrR[3, 5] * arrU_Hor[1, 5]) +
    (arrR[3, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[1, 3] - arrU_Hor[0, 3])) +
    (arrB[1, 3] * arrLambda[2, 1]) +
    (arrB[2, 3] * arrLambda[2, 2]) +
    (arrB[3, 3] * arrLambda[2, 3]) +
    (arrB[4, 3] * arrLambda[2, 4]) +
    (arrB[5, 3] * arrLambda[2, 5]) +
    (arrB[6, 3] * arrLambda[2, 6]) +
    (arrB[7, 3] * arrLambda[2, 7]) +
    (arrB[8, 3] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 3] * arrGradU[1, 3]);
arrU_Hor[1, 3] := arrU_Hor[1, 3] - (0.008 * arrGradU[1, 3]);
IF arrU_Hor[1, 3] < arrU_Min[3] THEN arrU_Hor[1, 3] := arrU_Min[3];
ELSIF arrU_Hor[1, 3] > arrU_Max[3] THEN arrU_Hor[1, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[1, 3] - arrU_Hor[0, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[1, 3] := arrU_Hor[0, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[1, 3] := arrU_Hor[0, 3] - arrDU_Max[3]; END_IF;
arrGradU[1, 4] :=
    (arrR[4, 1] * arrU_Hor[1, 1]) +
    (arrR[4, 2] * arrU_Hor[1, 2]) +
    (arrR[4, 3] * arrU_Hor[1, 3]) +
    (arrR[4, 4] * arrU_Hor[1, 4]) +
    (arrR[4, 5] * arrU_Hor[1, 5]) +
    (arrR[4, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[1, 4] - arrU_Hor[0, 4])) +
    (arrB[1, 4] * arrLambda[2, 1]) +
    (arrB[2, 4] * arrLambda[2, 2]) +
    (arrB[3, 4] * arrLambda[2, 3]) +
    (arrB[4, 4] * arrLambda[2, 4]) +
    (arrB[5, 4] * arrLambda[2, 5]) +
    (arrB[6, 4] * arrLambda[2, 6]) +
    (arrB[7, 4] * arrLambda[2, 7]) +
    (arrB[8, 4] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 4] * arrGradU[1, 4]);
arrU_Hor[1, 4] := arrU_Hor[1, 4] - (0.002 * arrGradU[1, 4]);
IF arrU_Hor[1, 4] < arrU_Min[4] THEN arrU_Hor[1, 4] := arrU_Min[4];
ELSIF arrU_Hor[1, 4] > arrU_Max[4] THEN arrU_Hor[1, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[1, 4] - arrU_Hor[0, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[1, 4] := arrU_Hor[0, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[1, 4] := arrU_Hor[0, 4] - arrDU_Max[4]; END_IF;
arrGradU[1, 5] :=
    (arrR[5, 1] * arrU_Hor[1, 1]) +
    (arrR[5, 2] * arrU_Hor[1, 2]) +
    (arrR[5, 3] * arrU_Hor[1, 3]) +
    (arrR[5, 4] * arrU_Hor[1, 4]) +
    (arrR[5, 5] * arrU_Hor[1, 5]) +
    (arrR[5, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[1, 5] - arrU_Hor[0, 5])) +
    (arrB[1, 5] * arrLambda[2, 1]) +
    (arrB[2, 5] * arrLambda[2, 2]) +
    (arrB[3, 5] * arrLambda[2, 3]) +
    (arrB[4, 5] * arrLambda[2, 4]) +
    (arrB[5, 5] * arrLambda[2, 5]) +
    (arrB[6, 5] * arrLambda[2, 6]) +
    (arrB[7, 5] * arrLambda[2, 7]) +
    (arrB[8, 5] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 5] * arrGradU[1, 5]);
arrU_Hor[1, 5] := arrU_Hor[1, 5] - (0.002 * arrGradU[1, 5]);
IF arrU_Hor[1, 5] < arrU_Min[5] THEN arrU_Hor[1, 5] := arrU_Min[5];
ELSIF arrU_Hor[1, 5] > arrU_Max[5] THEN arrU_Hor[1, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[1, 5] - arrU_Hor[0, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[1, 5] := arrU_Hor[0, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[1, 5] := arrU_Hor[0, 5] - arrDU_Max[5]; END_IF;
arrGradU[1, 6] :=
    (arrR[6, 1] * arrU_Hor[1, 1]) +
    (arrR[6, 2] * arrU_Hor[1, 2]) +
    (arrR[6, 3] * arrU_Hor[1, 3]) +
    (arrR[6, 4] * arrU_Hor[1, 4]) +
    (arrR[6, 5] * arrU_Hor[1, 5]) +
    (arrR[6, 6] * arrU_Hor[1, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[1, 6] - arrU_Hor[0, 6])) +
    (arrB[1, 6] * arrLambda[2, 1]) +
    (arrB[2, 6] * arrLambda[2, 2]) +
    (arrB[3, 6] * arrLambda[2, 3]) +
    (arrB[4, 6] * arrLambda[2, 4]) +
    (arrB[5, 6] * arrLambda[2, 5]) +
    (arrB[6, 6] * arrLambda[2, 6]) +
    (arrB[7, 6] * arrLambda[2, 7]) +
    (arrB[8, 6] * arrLambda[2, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[1, 6] * arrGradU[1, 6]);
arrU_Hor[1, 6] := arrU_Hor[1, 6] - (0.020 * arrGradU[1, 6]);
IF arrU_Hor[1, 6] < arrU_Min[6] THEN arrU_Hor[1, 6] := arrU_Min[6];
ELSIF arrU_Hor[1, 6] > arrU_Max[6] THEN arrU_Hor[1, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[1, 6] - arrU_Hor[0, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[1, 6] := arrU_Hor[0, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[1, 6] := arrU_Hor[0, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 2 *)
arrGradU[2, 1] :=
    (arrR[1, 1] * arrU_Hor[2, 1]) +
    (arrR[1, 2] * arrU_Hor[2, 2]) +
    (arrR[1, 3] * arrU_Hor[2, 3]) +
    (arrR[1, 4] * arrU_Hor[2, 4]) +
    (arrR[1, 5] * arrU_Hor[2, 5]) +
    (arrR[1, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[2, 1] - arrU_Hor[1, 1])) +
    (arrB[1, 1] * arrLambda[3, 1]) +
    (arrB[2, 1] * arrLambda[3, 2]) +
    (arrB[3, 1] * arrLambda[3, 3]) +
    (arrB[4, 1] * arrLambda[3, 4]) +
    (arrB[5, 1] * arrLambda[3, 5]) +
    (arrB[6, 1] * arrLambda[3, 6]) +
    (arrB[7, 1] * arrLambda[3, 7]) +
    (arrB[8, 1] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 1] * arrGradU[2, 1]);
arrU_Hor[2, 1] := arrU_Hor[2, 1] - (0.008 * arrGradU[2, 1]);
IF arrU_Hor[2, 1] < arrU_Min[1] THEN arrU_Hor[2, 1] := arrU_Min[1];
ELSIF arrU_Hor[2, 1] > arrU_Max[1] THEN arrU_Hor[2, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[2, 1] - arrU_Hor[1, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[2, 1] := arrU_Hor[1, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[2, 1] := arrU_Hor[1, 1] - arrDU_Max[1]; END_IF;
arrGradU[2, 2] :=
    (arrR[2, 1] * arrU_Hor[2, 1]) +
    (arrR[2, 2] * arrU_Hor[2, 2]) +
    (arrR[2, 3] * arrU_Hor[2, 3]) +
    (arrR[2, 4] * arrU_Hor[2, 4]) +
    (arrR[2, 5] * arrU_Hor[2, 5]) +
    (arrR[2, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[2, 2] - arrU_Hor[1, 2])) +
    (arrB[1, 2] * arrLambda[3, 1]) +
    (arrB[2, 2] * arrLambda[3, 2]) +
    (arrB[3, 2] * arrLambda[3, 3]) +
    (arrB[4, 2] * arrLambda[3, 4]) +
    (arrB[5, 2] * arrLambda[3, 5]) +
    (arrB[6, 2] * arrLambda[3, 6]) +
    (arrB[7, 2] * arrLambda[3, 7]) +
    (arrB[8, 2] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 2] * arrGradU[2, 2]);
arrU_Hor[2, 2] := arrU_Hor[2, 2] - (0.008 * arrGradU[2, 2]);
IF arrU_Hor[2, 2] < arrU_Min[2] THEN arrU_Hor[2, 2] := arrU_Min[2];
ELSIF arrU_Hor[2, 2] > arrU_Max[2] THEN arrU_Hor[2, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[2, 2] - arrU_Hor[1, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[2, 2] := arrU_Hor[1, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[2, 2] := arrU_Hor[1, 2] - arrDU_Max[2]; END_IF;
arrGradU[2, 3] :=
    (arrR[3, 1] * arrU_Hor[2, 1]) +
    (arrR[3, 2] * arrU_Hor[2, 2]) +
    (arrR[3, 3] * arrU_Hor[2, 3]) +
    (arrR[3, 4] * arrU_Hor[2, 4]) +
    (arrR[3, 5] * arrU_Hor[2, 5]) +
    (arrR[3, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[2, 3] - arrU_Hor[1, 3])) +
    (arrB[1, 3] * arrLambda[3, 1]) +
    (arrB[2, 3] * arrLambda[3, 2]) +
    (arrB[3, 3] * arrLambda[3, 3]) +
    (arrB[4, 3] * arrLambda[3, 4]) +
    (arrB[5, 3] * arrLambda[3, 5]) +
    (arrB[6, 3] * arrLambda[3, 6]) +
    (arrB[7, 3] * arrLambda[3, 7]) +
    (arrB[8, 3] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 3] * arrGradU[2, 3]);
arrU_Hor[2, 3] := arrU_Hor[2, 3] - (0.008 * arrGradU[2, 3]);
IF arrU_Hor[2, 3] < arrU_Min[3] THEN arrU_Hor[2, 3] := arrU_Min[3];
ELSIF arrU_Hor[2, 3] > arrU_Max[3] THEN arrU_Hor[2, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[2, 3] - arrU_Hor[1, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[2, 3] := arrU_Hor[1, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[2, 3] := arrU_Hor[1, 3] - arrDU_Max[3]; END_IF;
arrGradU[2, 4] :=
    (arrR[4, 1] * arrU_Hor[2, 1]) +
    (arrR[4, 2] * arrU_Hor[2, 2]) +
    (arrR[4, 3] * arrU_Hor[2, 3]) +
    (arrR[4, 4] * arrU_Hor[2, 4]) +
    (arrR[4, 5] * arrU_Hor[2, 5]) +
    (arrR[4, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[2, 4] - arrU_Hor[1, 4])) +
    (arrB[1, 4] * arrLambda[3, 1]) +
    (arrB[2, 4] * arrLambda[3, 2]) +
    (arrB[3, 4] * arrLambda[3, 3]) +
    (arrB[4, 4] * arrLambda[3, 4]) +
    (arrB[5, 4] * arrLambda[3, 5]) +
    (arrB[6, 4] * arrLambda[3, 6]) +
    (arrB[7, 4] * arrLambda[3, 7]) +
    (arrB[8, 4] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 4] * arrGradU[2, 4]);
arrU_Hor[2, 4] := arrU_Hor[2, 4] - (0.002 * arrGradU[2, 4]);
IF arrU_Hor[2, 4] < arrU_Min[4] THEN arrU_Hor[2, 4] := arrU_Min[4];
ELSIF arrU_Hor[2, 4] > arrU_Max[4] THEN arrU_Hor[2, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[2, 4] - arrU_Hor[1, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[2, 4] := arrU_Hor[1, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[2, 4] := arrU_Hor[1, 4] - arrDU_Max[4]; END_IF;
arrGradU[2, 5] :=
    (arrR[5, 1] * arrU_Hor[2, 1]) +
    (arrR[5, 2] * arrU_Hor[2, 2]) +
    (arrR[5, 3] * arrU_Hor[2, 3]) +
    (arrR[5, 4] * arrU_Hor[2, 4]) +
    (arrR[5, 5] * arrU_Hor[2, 5]) +
    (arrR[5, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[2, 5] - arrU_Hor[1, 5])) +
    (arrB[1, 5] * arrLambda[3, 1]) +
    (arrB[2, 5] * arrLambda[3, 2]) +
    (arrB[3, 5] * arrLambda[3, 3]) +
    (arrB[4, 5] * arrLambda[3, 4]) +
    (arrB[5, 5] * arrLambda[3, 5]) +
    (arrB[6, 5] * arrLambda[3, 6]) +
    (arrB[7, 5] * arrLambda[3, 7]) +
    (arrB[8, 5] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 5] * arrGradU[2, 5]);
arrU_Hor[2, 5] := arrU_Hor[2, 5] - (0.002 * arrGradU[2, 5]);
IF arrU_Hor[2, 5] < arrU_Min[5] THEN arrU_Hor[2, 5] := arrU_Min[5];
ELSIF arrU_Hor[2, 5] > arrU_Max[5] THEN arrU_Hor[2, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[2, 5] - arrU_Hor[1, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[2, 5] := arrU_Hor[1, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[2, 5] := arrU_Hor[1, 5] - arrDU_Max[5]; END_IF;
arrGradU[2, 6] :=
    (arrR[6, 1] * arrU_Hor[2, 1]) +
    (arrR[6, 2] * arrU_Hor[2, 2]) +
    (arrR[6, 3] * arrU_Hor[2, 3]) +
    (arrR[6, 4] * arrU_Hor[2, 4]) +
    (arrR[6, 5] * arrU_Hor[2, 5]) +
    (arrR[6, 6] * arrU_Hor[2, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[2, 6] - arrU_Hor[1, 6])) +
    (arrB[1, 6] * arrLambda[3, 1]) +
    (arrB[2, 6] * arrLambda[3, 2]) +
    (arrB[3, 6] * arrLambda[3, 3]) +
    (arrB[4, 6] * arrLambda[3, 4]) +
    (arrB[5, 6] * arrLambda[3, 5]) +
    (arrB[6, 6] * arrLambda[3, 6]) +
    (arrB[7, 6] * arrLambda[3, 7]) +
    (arrB[8, 6] * arrLambda[3, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[2, 6] * arrGradU[2, 6]);
arrU_Hor[2, 6] := arrU_Hor[2, 6] - (0.020 * arrGradU[2, 6]);
IF arrU_Hor[2, 6] < arrU_Min[6] THEN arrU_Hor[2, 6] := arrU_Min[6];
ELSIF arrU_Hor[2, 6] > arrU_Max[6] THEN arrU_Hor[2, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[2, 6] - arrU_Hor[1, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[2, 6] := arrU_Hor[1, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[2, 6] := arrU_Hor[1, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 3 *)
arrGradU[3, 1] :=
    (arrR[1, 1] * arrU_Hor[3, 1]) +
    (arrR[1, 2] * arrU_Hor[3, 2]) +
    (arrR[1, 3] * arrU_Hor[3, 3]) +
    (arrR[1, 4] * arrU_Hor[3, 4]) +
    (arrR[1, 5] * arrU_Hor[3, 5]) +
    (arrR[1, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[3, 1] - arrU_Hor[2, 1])) +
    (arrB[1, 1] * arrLambda[4, 1]) +
    (arrB[2, 1] * arrLambda[4, 2]) +
    (arrB[3, 1] * arrLambda[4, 3]) +
    (arrB[4, 1] * arrLambda[4, 4]) +
    (arrB[5, 1] * arrLambda[4, 5]) +
    (arrB[6, 1] * arrLambda[4, 6]) +
    (arrB[7, 1] * arrLambda[4, 7]) +
    (arrB[8, 1] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 1] * arrGradU[3, 1]);
arrU_Hor[3, 1] := arrU_Hor[3, 1] - (0.008 * arrGradU[3, 1]);
IF arrU_Hor[3, 1] < arrU_Min[1] THEN arrU_Hor[3, 1] := arrU_Min[1];
ELSIF arrU_Hor[3, 1] > arrU_Max[1] THEN arrU_Hor[3, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[3, 1] - arrU_Hor[2, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[3, 1] := arrU_Hor[2, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[3, 1] := arrU_Hor[2, 1] - arrDU_Max[1]; END_IF;
arrGradU[3, 2] :=
    (arrR[2, 1] * arrU_Hor[3, 1]) +
    (arrR[2, 2] * arrU_Hor[3, 2]) +
    (arrR[2, 3] * arrU_Hor[3, 3]) +
    (arrR[2, 4] * arrU_Hor[3, 4]) +
    (arrR[2, 5] * arrU_Hor[3, 5]) +
    (arrR[2, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[3, 2] - arrU_Hor[2, 2])) +
    (arrB[1, 2] * arrLambda[4, 1]) +
    (arrB[2, 2] * arrLambda[4, 2]) +
    (arrB[3, 2] * arrLambda[4, 3]) +
    (arrB[4, 2] * arrLambda[4, 4]) +
    (arrB[5, 2] * arrLambda[4, 5]) +
    (arrB[6, 2] * arrLambda[4, 6]) +
    (arrB[7, 2] * arrLambda[4, 7]) +
    (arrB[8, 2] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 2] * arrGradU[3, 2]);
arrU_Hor[3, 2] := arrU_Hor[3, 2] - (0.008 * arrGradU[3, 2]);
IF arrU_Hor[3, 2] < arrU_Min[2] THEN arrU_Hor[3, 2] := arrU_Min[2];
ELSIF arrU_Hor[3, 2] > arrU_Max[2] THEN arrU_Hor[3, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[3, 2] - arrU_Hor[2, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[3, 2] := arrU_Hor[2, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[3, 2] := arrU_Hor[2, 2] - arrDU_Max[2]; END_IF;
arrGradU[3, 3] :=
    (arrR[3, 1] * arrU_Hor[3, 1]) +
    (arrR[3, 2] * arrU_Hor[3, 2]) +
    (arrR[3, 3] * arrU_Hor[3, 3]) +
    (arrR[3, 4] * arrU_Hor[3, 4]) +
    (arrR[3, 5] * arrU_Hor[3, 5]) +
    (arrR[3, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[3, 3] - arrU_Hor[2, 3])) +
    (arrB[1, 3] * arrLambda[4, 1]) +
    (arrB[2, 3] * arrLambda[4, 2]) +
    (arrB[3, 3] * arrLambda[4, 3]) +
    (arrB[4, 3] * arrLambda[4, 4]) +
    (arrB[5, 3] * arrLambda[4, 5]) +
    (arrB[6, 3] * arrLambda[4, 6]) +
    (arrB[7, 3] * arrLambda[4, 7]) +
    (arrB[8, 3] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 3] * arrGradU[3, 3]);
arrU_Hor[3, 3] := arrU_Hor[3, 3] - (0.008 * arrGradU[3, 3]);
IF arrU_Hor[3, 3] < arrU_Min[3] THEN arrU_Hor[3, 3] := arrU_Min[3];
ELSIF arrU_Hor[3, 3] > arrU_Max[3] THEN arrU_Hor[3, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[3, 3] - arrU_Hor[2, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[3, 3] := arrU_Hor[2, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[3, 3] := arrU_Hor[2, 3] - arrDU_Max[3]; END_IF;
arrGradU[3, 4] :=
    (arrR[4, 1] * arrU_Hor[3, 1]) +
    (arrR[4, 2] * arrU_Hor[3, 2]) +
    (arrR[4, 3] * arrU_Hor[3, 3]) +
    (arrR[4, 4] * arrU_Hor[3, 4]) +
    (arrR[4, 5] * arrU_Hor[3, 5]) +
    (arrR[4, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[3, 4] - arrU_Hor[2, 4])) +
    (arrB[1, 4] * arrLambda[4, 1]) +
    (arrB[2, 4] * arrLambda[4, 2]) +
    (arrB[3, 4] * arrLambda[4, 3]) +
    (arrB[4, 4] * arrLambda[4, 4]) +
    (arrB[5, 4] * arrLambda[4, 5]) +
    (arrB[6, 4] * arrLambda[4, 6]) +
    (arrB[7, 4] * arrLambda[4, 7]) +
    (arrB[8, 4] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 4] * arrGradU[3, 4]);
arrU_Hor[3, 4] := arrU_Hor[3, 4] - (0.002 * arrGradU[3, 4]);
IF arrU_Hor[3, 4] < arrU_Min[4] THEN arrU_Hor[3, 4] := arrU_Min[4];
ELSIF arrU_Hor[3, 4] > arrU_Max[4] THEN arrU_Hor[3, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[3, 4] - arrU_Hor[2, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[3, 4] := arrU_Hor[2, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[3, 4] := arrU_Hor[2, 4] - arrDU_Max[4]; END_IF;
arrGradU[3, 5] :=
    (arrR[5, 1] * arrU_Hor[3, 1]) +
    (arrR[5, 2] * arrU_Hor[3, 2]) +
    (arrR[5, 3] * arrU_Hor[3, 3]) +
    (arrR[5, 4] * arrU_Hor[3, 4]) +
    (arrR[5, 5] * arrU_Hor[3, 5]) +
    (arrR[5, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[3, 5] - arrU_Hor[2, 5])) +
    (arrB[1, 5] * arrLambda[4, 1]) +
    (arrB[2, 5] * arrLambda[4, 2]) +
    (arrB[3, 5] * arrLambda[4, 3]) +
    (arrB[4, 5] * arrLambda[4, 4]) +
    (arrB[5, 5] * arrLambda[4, 5]) +
    (arrB[6, 5] * arrLambda[4, 6]) +
    (arrB[7, 5] * arrLambda[4, 7]) +
    (arrB[8, 5] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 5] * arrGradU[3, 5]);
arrU_Hor[3, 5] := arrU_Hor[3, 5] - (0.002 * arrGradU[3, 5]);
IF arrU_Hor[3, 5] < arrU_Min[5] THEN arrU_Hor[3, 5] := arrU_Min[5];
ELSIF arrU_Hor[3, 5] > arrU_Max[5] THEN arrU_Hor[3, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[3, 5] - arrU_Hor[2, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[3, 5] := arrU_Hor[2, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[3, 5] := arrU_Hor[2, 5] - arrDU_Max[5]; END_IF;
arrGradU[3, 6] :=
    (arrR[6, 1] * arrU_Hor[3, 1]) +
    (arrR[6, 2] * arrU_Hor[3, 2]) +
    (arrR[6, 3] * arrU_Hor[3, 3]) +
    (arrR[6, 4] * arrU_Hor[3, 4]) +
    (arrR[6, 5] * arrU_Hor[3, 5]) +
    (arrR[6, 6] * arrU_Hor[3, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[3, 6] - arrU_Hor[2, 6])) +
    (arrB[1, 6] * arrLambda[4, 1]) +
    (arrB[2, 6] * arrLambda[4, 2]) +
    (arrB[3, 6] * arrLambda[4, 3]) +
    (arrB[4, 6] * arrLambda[4, 4]) +
    (arrB[5, 6] * arrLambda[4, 5]) +
    (arrB[6, 6] * arrLambda[4, 6]) +
    (arrB[7, 6] * arrLambda[4, 7]) +
    (arrB[8, 6] * arrLambda[4, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[3, 6] * arrGradU[3, 6]);
arrU_Hor[3, 6] := arrU_Hor[3, 6] - (0.020 * arrGradU[3, 6]);
IF arrU_Hor[3, 6] < arrU_Min[6] THEN arrU_Hor[3, 6] := arrU_Min[6];
ELSIF arrU_Hor[3, 6] > arrU_Max[6] THEN arrU_Hor[3, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[3, 6] - arrU_Hor[2, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[3, 6] := arrU_Hor[2, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[3, 6] := arrU_Hor[2, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 4 *)
arrGradU[4, 1] :=
    (arrR[1, 1] * arrU_Hor[4, 1]) +
    (arrR[1, 2] * arrU_Hor[4, 2]) +
    (arrR[1, 3] * arrU_Hor[4, 3]) +
    (arrR[1, 4] * arrU_Hor[4, 4]) +
    (arrR[1, 5] * arrU_Hor[4, 5]) +
    (arrR[1, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[4, 1] - arrU_Hor[3, 1])) +
    (arrB[1, 1] * arrLambda[5, 1]) +
    (arrB[2, 1] * arrLambda[5, 2]) +
    (arrB[3, 1] * arrLambda[5, 3]) +
    (arrB[4, 1] * arrLambda[5, 4]) +
    (arrB[5, 1] * arrLambda[5, 5]) +
    (arrB[6, 1] * arrLambda[5, 6]) +
    (arrB[7, 1] * arrLambda[5, 7]) +
    (arrB[8, 1] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 1] * arrGradU[4, 1]);
arrU_Hor[4, 1] := arrU_Hor[4, 1] - (0.008 * arrGradU[4, 1]);
IF arrU_Hor[4, 1] < arrU_Min[1] THEN arrU_Hor[4, 1] := arrU_Min[1];
ELSIF arrU_Hor[4, 1] > arrU_Max[1] THEN arrU_Hor[4, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[4, 1] - arrU_Hor[3, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[4, 1] := arrU_Hor[3, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[4, 1] := arrU_Hor[3, 1] - arrDU_Max[1]; END_IF;
arrGradU[4, 2] :=
    (arrR[2, 1] * arrU_Hor[4, 1]) +
    (arrR[2, 2] * arrU_Hor[4, 2]) +
    (arrR[2, 3] * arrU_Hor[4, 3]) +
    (arrR[2, 4] * arrU_Hor[4, 4]) +
    (arrR[2, 5] * arrU_Hor[4, 5]) +
    (arrR[2, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[4, 2] - arrU_Hor[3, 2])) +
    (arrB[1, 2] * arrLambda[5, 1]) +
    (arrB[2, 2] * arrLambda[5, 2]) +
    (arrB[3, 2] * arrLambda[5, 3]) +
    (arrB[4, 2] * arrLambda[5, 4]) +
    (arrB[5, 2] * arrLambda[5, 5]) +
    (arrB[6, 2] * arrLambda[5, 6]) +
    (arrB[7, 2] * arrLambda[5, 7]) +
    (arrB[8, 2] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 2] * arrGradU[4, 2]);
arrU_Hor[4, 2] := arrU_Hor[4, 2] - (0.008 * arrGradU[4, 2]);
IF arrU_Hor[4, 2] < arrU_Min[2] THEN arrU_Hor[4, 2] := arrU_Min[2];
ELSIF arrU_Hor[4, 2] > arrU_Max[2] THEN arrU_Hor[4, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[4, 2] - arrU_Hor[3, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[4, 2] := arrU_Hor[3, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[4, 2] := arrU_Hor[3, 2] - arrDU_Max[2]; END_IF;
arrGradU[4, 3] :=
    (arrR[3, 1] * arrU_Hor[4, 1]) +
    (arrR[3, 2] * arrU_Hor[4, 2]) +
    (arrR[3, 3] * arrU_Hor[4, 3]) +
    (arrR[3, 4] * arrU_Hor[4, 4]) +
    (arrR[3, 5] * arrU_Hor[4, 5]) +
    (arrR[3, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[4, 3] - arrU_Hor[3, 3])) +
    (arrB[1, 3] * arrLambda[5, 1]) +
    (arrB[2, 3] * arrLambda[5, 2]) +
    (arrB[3, 3] * arrLambda[5, 3]) +
    (arrB[4, 3] * arrLambda[5, 4]) +
    (arrB[5, 3] * arrLambda[5, 5]) +
    (arrB[6, 3] * arrLambda[5, 6]) +
    (arrB[7, 3] * arrLambda[5, 7]) +
    (arrB[8, 3] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 3] * arrGradU[4, 3]);
arrU_Hor[4, 3] := arrU_Hor[4, 3] - (0.008 * arrGradU[4, 3]);
IF arrU_Hor[4, 3] < arrU_Min[3] THEN arrU_Hor[4, 3] := arrU_Min[3];
ELSIF arrU_Hor[4, 3] > arrU_Max[3] THEN arrU_Hor[4, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[4, 3] - arrU_Hor[3, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[4, 3] := arrU_Hor[3, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[4, 3] := arrU_Hor[3, 3] - arrDU_Max[3]; END_IF;
arrGradU[4, 4] :=
    (arrR[4, 1] * arrU_Hor[4, 1]) +
    (arrR[4, 2] * arrU_Hor[4, 2]) +
    (arrR[4, 3] * arrU_Hor[4, 3]) +
    (arrR[4, 4] * arrU_Hor[4, 4]) +
    (arrR[4, 5] * arrU_Hor[4, 5]) +
    (arrR[4, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[4, 4] - arrU_Hor[3, 4])) +
    (arrB[1, 4] * arrLambda[5, 1]) +
    (arrB[2, 4] * arrLambda[5, 2]) +
    (arrB[3, 4] * arrLambda[5, 3]) +
    (arrB[4, 4] * arrLambda[5, 4]) +
    (arrB[5, 4] * arrLambda[5, 5]) +
    (arrB[6, 4] * arrLambda[5, 6]) +
    (arrB[7, 4] * arrLambda[5, 7]) +
    (arrB[8, 4] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 4] * arrGradU[4, 4]);
arrU_Hor[4, 4] := arrU_Hor[4, 4] - (0.002 * arrGradU[4, 4]);
IF arrU_Hor[4, 4] < arrU_Min[4] THEN arrU_Hor[4, 4] := arrU_Min[4];
ELSIF arrU_Hor[4, 4] > arrU_Max[4] THEN arrU_Hor[4, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[4, 4] - arrU_Hor[3, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[4, 4] := arrU_Hor[3, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[4, 4] := arrU_Hor[3, 4] - arrDU_Max[4]; END_IF;
arrGradU[4, 5] :=
    (arrR[5, 1] * arrU_Hor[4, 1]) +
    (arrR[5, 2] * arrU_Hor[4, 2]) +
    (arrR[5, 3] * arrU_Hor[4, 3]) +
    (arrR[5, 4] * arrU_Hor[4, 4]) +
    (arrR[5, 5] * arrU_Hor[4, 5]) +
    (arrR[5, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[4, 5] - arrU_Hor[3, 5])) +
    (arrB[1, 5] * arrLambda[5, 1]) +
    (arrB[2, 5] * arrLambda[5, 2]) +
    (arrB[3, 5] * arrLambda[5, 3]) +
    (arrB[4, 5] * arrLambda[5, 4]) +
    (arrB[5, 5] * arrLambda[5, 5]) +
    (arrB[6, 5] * arrLambda[5, 6]) +
    (arrB[7, 5] * arrLambda[5, 7]) +
    (arrB[8, 5] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 5] * arrGradU[4, 5]);
arrU_Hor[4, 5] := arrU_Hor[4, 5] - (0.002 * arrGradU[4, 5]);
IF arrU_Hor[4, 5] < arrU_Min[5] THEN arrU_Hor[4, 5] := arrU_Min[5];
ELSIF arrU_Hor[4, 5] > arrU_Max[5] THEN arrU_Hor[4, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[4, 5] - arrU_Hor[3, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[4, 5] := arrU_Hor[3, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[4, 5] := arrU_Hor[3, 5] - arrDU_Max[5]; END_IF;
arrGradU[4, 6] :=
    (arrR[6, 1] * arrU_Hor[4, 1]) +
    (arrR[6, 2] * arrU_Hor[4, 2]) +
    (arrR[6, 3] * arrU_Hor[4, 3]) +
    (arrR[6, 4] * arrU_Hor[4, 4]) +
    (arrR[6, 5] * arrU_Hor[4, 5]) +
    (arrR[6, 6] * arrU_Hor[4, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[4, 6] - arrU_Hor[3, 6])) +
    (arrB[1, 6] * arrLambda[5, 1]) +
    (arrB[2, 6] * arrLambda[5, 2]) +
    (arrB[3, 6] * arrLambda[5, 3]) +
    (arrB[4, 6] * arrLambda[5, 4]) +
    (arrB[5, 6] * arrLambda[5, 5]) +
    (arrB[6, 6] * arrLambda[5, 6]) +
    (arrB[7, 6] * arrLambda[5, 7]) +
    (arrB[8, 6] * arrLambda[5, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[4, 6] * arrGradU[4, 6]);
arrU_Hor[4, 6] := arrU_Hor[4, 6] - (0.020 * arrGradU[4, 6]);
IF arrU_Hor[4, 6] < arrU_Min[6] THEN arrU_Hor[4, 6] := arrU_Min[6];
ELSIF arrU_Hor[4, 6] > arrU_Max[6] THEN arrU_Hor[4, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[4, 6] - arrU_Hor[3, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[4, 6] := arrU_Hor[3, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[4, 6] := arrU_Hor[3, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 5 *)
arrGradU[5, 1] :=
    (arrR[1, 1] * arrU_Hor[5, 1]) +
    (arrR[1, 2] * arrU_Hor[5, 2]) +
    (arrR[1, 3] * arrU_Hor[5, 3]) +
    (arrR[1, 4] * arrU_Hor[5, 4]) +
    (arrR[1, 5] * arrU_Hor[5, 5]) +
    (arrR[1, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[5, 1] - arrU_Hor[4, 1])) +
    (arrB[1, 1] * arrLambda[6, 1]) +
    (arrB[2, 1] * arrLambda[6, 2]) +
    (arrB[3, 1] * arrLambda[6, 3]) +
    (arrB[4, 1] * arrLambda[6, 4]) +
    (arrB[5, 1] * arrLambda[6, 5]) +
    (arrB[6, 1] * arrLambda[6, 6]) +
    (arrB[7, 1] * arrLambda[6, 7]) +
    (arrB[8, 1] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 1] * arrGradU[5, 1]);
arrU_Hor[5, 1] := arrU_Hor[5, 1] - (0.008 * arrGradU[5, 1]);
IF arrU_Hor[5, 1] < arrU_Min[1] THEN arrU_Hor[5, 1] := arrU_Min[1];
ELSIF arrU_Hor[5, 1] > arrU_Max[1] THEN arrU_Hor[5, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[5, 1] - arrU_Hor[4, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[5, 1] := arrU_Hor[4, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[5, 1] := arrU_Hor[4, 1] - arrDU_Max[1]; END_IF;
arrGradU[5, 2] :=
    (arrR[2, 1] * arrU_Hor[5, 1]) +
    (arrR[2, 2] * arrU_Hor[5, 2]) +
    (arrR[2, 3] * arrU_Hor[5, 3]) +
    (arrR[2, 4] * arrU_Hor[5, 4]) +
    (arrR[2, 5] * arrU_Hor[5, 5]) +
    (arrR[2, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[5, 2] - arrU_Hor[4, 2])) +
    (arrB[1, 2] * arrLambda[6, 1]) +
    (arrB[2, 2] * arrLambda[6, 2]) +
    (arrB[3, 2] * arrLambda[6, 3]) +
    (arrB[4, 2] * arrLambda[6, 4]) +
    (arrB[5, 2] * arrLambda[6, 5]) +
    (arrB[6, 2] * arrLambda[6, 6]) +
    (arrB[7, 2] * arrLambda[6, 7]) +
    (arrB[8, 2] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 2] * arrGradU[5, 2]);
arrU_Hor[5, 2] := arrU_Hor[5, 2] - (0.008 * arrGradU[5, 2]);
IF arrU_Hor[5, 2] < arrU_Min[2] THEN arrU_Hor[5, 2] := arrU_Min[2];
ELSIF arrU_Hor[5, 2] > arrU_Max[2] THEN arrU_Hor[5, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[5, 2] - arrU_Hor[4, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[5, 2] := arrU_Hor[4, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[5, 2] := arrU_Hor[4, 2] - arrDU_Max[2]; END_IF;
arrGradU[5, 3] :=
    (arrR[3, 1] * arrU_Hor[5, 1]) +
    (arrR[3, 2] * arrU_Hor[5, 2]) +
    (arrR[3, 3] * arrU_Hor[5, 3]) +
    (arrR[3, 4] * arrU_Hor[5, 4]) +
    (arrR[3, 5] * arrU_Hor[5, 5]) +
    (arrR[3, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[5, 3] - arrU_Hor[4, 3])) +
    (arrB[1, 3] * arrLambda[6, 1]) +
    (arrB[2, 3] * arrLambda[6, 2]) +
    (arrB[3, 3] * arrLambda[6, 3]) +
    (arrB[4, 3] * arrLambda[6, 4]) +
    (arrB[5, 3] * arrLambda[6, 5]) +
    (arrB[6, 3] * arrLambda[6, 6]) +
    (arrB[7, 3] * arrLambda[6, 7]) +
    (arrB[8, 3] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 3] * arrGradU[5, 3]);
arrU_Hor[5, 3] := arrU_Hor[5, 3] - (0.008 * arrGradU[5, 3]);
IF arrU_Hor[5, 3] < arrU_Min[3] THEN arrU_Hor[5, 3] := arrU_Min[3];
ELSIF arrU_Hor[5, 3] > arrU_Max[3] THEN arrU_Hor[5, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[5, 3] - arrU_Hor[4, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[5, 3] := arrU_Hor[4, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[5, 3] := arrU_Hor[4, 3] - arrDU_Max[3]; END_IF;
arrGradU[5, 4] :=
    (arrR[4, 1] * arrU_Hor[5, 1]) +
    (arrR[4, 2] * arrU_Hor[5, 2]) +
    (arrR[4, 3] * arrU_Hor[5, 3]) +
    (arrR[4, 4] * arrU_Hor[5, 4]) +
    (arrR[4, 5] * arrU_Hor[5, 5]) +
    (arrR[4, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[5, 4] - arrU_Hor[4, 4])) +
    (arrB[1, 4] * arrLambda[6, 1]) +
    (arrB[2, 4] * arrLambda[6, 2]) +
    (arrB[3, 4] * arrLambda[6, 3]) +
    (arrB[4, 4] * arrLambda[6, 4]) +
    (arrB[5, 4] * arrLambda[6, 5]) +
    (arrB[6, 4] * arrLambda[6, 6]) +
    (arrB[7, 4] * arrLambda[6, 7]) +
    (arrB[8, 4] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 4] * arrGradU[5, 4]);
arrU_Hor[5, 4] := arrU_Hor[5, 4] - (0.002 * arrGradU[5, 4]);
IF arrU_Hor[5, 4] < arrU_Min[4] THEN arrU_Hor[5, 4] := arrU_Min[4];
ELSIF arrU_Hor[5, 4] > arrU_Max[4] THEN arrU_Hor[5, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[5, 4] - arrU_Hor[4, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[5, 4] := arrU_Hor[4, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[5, 4] := arrU_Hor[4, 4] - arrDU_Max[4]; END_IF;
arrGradU[5, 5] :=
    (arrR[5, 1] * arrU_Hor[5, 1]) +
    (arrR[5, 2] * arrU_Hor[5, 2]) +
    (arrR[5, 3] * arrU_Hor[5, 3]) +
    (arrR[5, 4] * arrU_Hor[5, 4]) +
    (arrR[5, 5] * arrU_Hor[5, 5]) +
    (arrR[5, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[5, 5] - arrU_Hor[4, 5])) +
    (arrB[1, 5] * arrLambda[6, 1]) +
    (arrB[2, 5] * arrLambda[6, 2]) +
    (arrB[3, 5] * arrLambda[6, 3]) +
    (arrB[4, 5] * arrLambda[6, 4]) +
    (arrB[5, 5] * arrLambda[6, 5]) +
    (arrB[6, 5] * arrLambda[6, 6]) +
    (arrB[7, 5] * arrLambda[6, 7]) +
    (arrB[8, 5] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 5] * arrGradU[5, 5]);
arrU_Hor[5, 5] := arrU_Hor[5, 5] - (0.002 * arrGradU[5, 5]);
IF arrU_Hor[5, 5] < arrU_Min[5] THEN arrU_Hor[5, 5] := arrU_Min[5];
ELSIF arrU_Hor[5, 5] > arrU_Max[5] THEN arrU_Hor[5, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[5, 5] - arrU_Hor[4, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[5, 5] := arrU_Hor[4, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[5, 5] := arrU_Hor[4, 5] - arrDU_Max[5]; END_IF;
arrGradU[5, 6] :=
    (arrR[6, 1] * arrU_Hor[5, 1]) +
    (arrR[6, 2] * arrU_Hor[5, 2]) +
    (arrR[6, 3] * arrU_Hor[5, 3]) +
    (arrR[6, 4] * arrU_Hor[5, 4]) +
    (arrR[6, 5] * arrU_Hor[5, 5]) +
    (arrR[6, 6] * arrU_Hor[5, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[5, 6] - arrU_Hor[4, 6])) +
    (arrB[1, 6] * arrLambda[6, 1]) +
    (arrB[2, 6] * arrLambda[6, 2]) +
    (arrB[3, 6] * arrLambda[6, 3]) +
    (arrB[4, 6] * arrLambda[6, 4]) +
    (arrB[5, 6] * arrLambda[6, 5]) +
    (arrB[6, 6] * arrLambda[6, 6]) +
    (arrB[7, 6] * arrLambda[6, 7]) +
    (arrB[8, 6] * arrLambda[6, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[5, 6] * arrGradU[5, 6]);
arrU_Hor[5, 6] := arrU_Hor[5, 6] - (0.020 * arrGradU[5, 6]);
IF arrU_Hor[5, 6] < arrU_Min[6] THEN arrU_Hor[5, 6] := arrU_Min[6];
ELSIF arrU_Hor[5, 6] > arrU_Max[6] THEN arrU_Hor[5, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[5, 6] - arrU_Hor[4, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[5, 6] := arrU_Hor[4, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[5, 6] := arrU_Hor[4, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 6 *)
arrGradU[6, 1] :=
    (arrR[1, 1] * arrU_Hor[6, 1]) +
    (arrR[1, 2] * arrU_Hor[6, 2]) +
    (arrR[1, 3] * arrU_Hor[6, 3]) +
    (arrR[1, 4] * arrU_Hor[6, 4]) +
    (arrR[1, 5] * arrU_Hor[6, 5]) +
    (arrR[1, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[6, 1] - arrU_Hor[5, 1])) +
    (arrB[1, 1] * arrLambda[7, 1]) +
    (arrB[2, 1] * arrLambda[7, 2]) +
    (arrB[3, 1] * arrLambda[7, 3]) +
    (arrB[4, 1] * arrLambda[7, 4]) +
    (arrB[5, 1] * arrLambda[7, 5]) +
    (arrB[6, 1] * arrLambda[7, 6]) +
    (arrB[7, 1] * arrLambda[7, 7]) +
    (arrB[8, 1] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 1] * arrGradU[6, 1]);
arrU_Hor[6, 1] := arrU_Hor[6, 1] - (0.008 * arrGradU[6, 1]);
IF arrU_Hor[6, 1] < arrU_Min[1] THEN arrU_Hor[6, 1] := arrU_Min[1];
ELSIF arrU_Hor[6, 1] > arrU_Max[1] THEN arrU_Hor[6, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[6, 1] - arrU_Hor[5, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[6, 1] := arrU_Hor[5, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[6, 1] := arrU_Hor[5, 1] - arrDU_Max[1]; END_IF;
arrGradU[6, 2] :=
    (arrR[2, 1] * arrU_Hor[6, 1]) +
    (arrR[2, 2] * arrU_Hor[6, 2]) +
    (arrR[2, 3] * arrU_Hor[6, 3]) +
    (arrR[2, 4] * arrU_Hor[6, 4]) +
    (arrR[2, 5] * arrU_Hor[6, 5]) +
    (arrR[2, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[6, 2] - arrU_Hor[5, 2])) +
    (arrB[1, 2] * arrLambda[7, 1]) +
    (arrB[2, 2] * arrLambda[7, 2]) +
    (arrB[3, 2] * arrLambda[7, 3]) +
    (arrB[4, 2] * arrLambda[7, 4]) +
    (arrB[5, 2] * arrLambda[7, 5]) +
    (arrB[6, 2] * arrLambda[7, 6]) +
    (arrB[7, 2] * arrLambda[7, 7]) +
    (arrB[8, 2] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 2] * arrGradU[6, 2]);
arrU_Hor[6, 2] := arrU_Hor[6, 2] - (0.008 * arrGradU[6, 2]);
IF arrU_Hor[6, 2] < arrU_Min[2] THEN arrU_Hor[6, 2] := arrU_Min[2];
ELSIF arrU_Hor[6, 2] > arrU_Max[2] THEN arrU_Hor[6, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[6, 2] - arrU_Hor[5, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[6, 2] := arrU_Hor[5, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[6, 2] := arrU_Hor[5, 2] - arrDU_Max[2]; END_IF;
arrGradU[6, 3] :=
    (arrR[3, 1] * arrU_Hor[6, 1]) +
    (arrR[3, 2] * arrU_Hor[6, 2]) +
    (arrR[3, 3] * arrU_Hor[6, 3]) +
    (arrR[3, 4] * arrU_Hor[6, 4]) +
    (arrR[3, 5] * arrU_Hor[6, 5]) +
    (arrR[3, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[6, 3] - arrU_Hor[5, 3])) +
    (arrB[1, 3] * arrLambda[7, 1]) +
    (arrB[2, 3] * arrLambda[7, 2]) +
    (arrB[3, 3] * arrLambda[7, 3]) +
    (arrB[4, 3] * arrLambda[7, 4]) +
    (arrB[5, 3] * arrLambda[7, 5]) +
    (arrB[6, 3] * arrLambda[7, 6]) +
    (arrB[7, 3] * arrLambda[7, 7]) +
    (arrB[8, 3] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 3] * arrGradU[6, 3]);
arrU_Hor[6, 3] := arrU_Hor[6, 3] - (0.008 * arrGradU[6, 3]);
IF arrU_Hor[6, 3] < arrU_Min[3] THEN arrU_Hor[6, 3] := arrU_Min[3];
ELSIF arrU_Hor[6, 3] > arrU_Max[3] THEN arrU_Hor[6, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[6, 3] - arrU_Hor[5, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[6, 3] := arrU_Hor[5, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[6, 3] := arrU_Hor[5, 3] - arrDU_Max[3]; END_IF;
arrGradU[6, 4] :=
    (arrR[4, 1] * arrU_Hor[6, 1]) +
    (arrR[4, 2] * arrU_Hor[6, 2]) +
    (arrR[4, 3] * arrU_Hor[6, 3]) +
    (arrR[4, 4] * arrU_Hor[6, 4]) +
    (arrR[4, 5] * arrU_Hor[6, 5]) +
    (arrR[4, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[6, 4] - arrU_Hor[5, 4])) +
    (arrB[1, 4] * arrLambda[7, 1]) +
    (arrB[2, 4] * arrLambda[7, 2]) +
    (arrB[3, 4] * arrLambda[7, 3]) +
    (arrB[4, 4] * arrLambda[7, 4]) +
    (arrB[5, 4] * arrLambda[7, 5]) +
    (arrB[6, 4] * arrLambda[7, 6]) +
    (arrB[7, 4] * arrLambda[7, 7]) +
    (arrB[8, 4] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 4] * arrGradU[6, 4]);
arrU_Hor[6, 4] := arrU_Hor[6, 4] - (0.002 * arrGradU[6, 4]);
IF arrU_Hor[6, 4] < arrU_Min[4] THEN arrU_Hor[6, 4] := arrU_Min[4];
ELSIF arrU_Hor[6, 4] > arrU_Max[4] THEN arrU_Hor[6, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[6, 4] - arrU_Hor[5, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[6, 4] := arrU_Hor[5, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[6, 4] := arrU_Hor[5, 4] - arrDU_Max[4]; END_IF;
arrGradU[6, 5] :=
    (arrR[5, 1] * arrU_Hor[6, 1]) +
    (arrR[5, 2] * arrU_Hor[6, 2]) +
    (arrR[5, 3] * arrU_Hor[6, 3]) +
    (arrR[5, 4] * arrU_Hor[6, 4]) +
    (arrR[5, 5] * arrU_Hor[6, 5]) +
    (arrR[5, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[6, 5] - arrU_Hor[5, 5])) +
    (arrB[1, 5] * arrLambda[7, 1]) +
    (arrB[2, 5] * arrLambda[7, 2]) +
    (arrB[3, 5] * arrLambda[7, 3]) +
    (arrB[4, 5] * arrLambda[7, 4]) +
    (arrB[5, 5] * arrLambda[7, 5]) +
    (arrB[6, 5] * arrLambda[7, 6]) +
    (arrB[7, 5] * arrLambda[7, 7]) +
    (arrB[8, 5] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 5] * arrGradU[6, 5]);
arrU_Hor[6, 5] := arrU_Hor[6, 5] - (0.002 * arrGradU[6, 5]);
IF arrU_Hor[6, 5] < arrU_Min[5] THEN arrU_Hor[6, 5] := arrU_Min[5];
ELSIF arrU_Hor[6, 5] > arrU_Max[5] THEN arrU_Hor[6, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[6, 5] - arrU_Hor[5, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[6, 5] := arrU_Hor[5, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[6, 5] := arrU_Hor[5, 5] - arrDU_Max[5]; END_IF;
arrGradU[6, 6] :=
    (arrR[6, 1] * arrU_Hor[6, 1]) +
    (arrR[6, 2] * arrU_Hor[6, 2]) +
    (arrR[6, 3] * arrU_Hor[6, 3]) +
    (arrR[6, 4] * arrU_Hor[6, 4]) +
    (arrR[6, 5] * arrU_Hor[6, 5]) +
    (arrR[6, 6] * arrU_Hor[6, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[6, 6] - arrU_Hor[5, 6])) +
    (arrB[1, 6] * arrLambda[7, 1]) +
    (arrB[2, 6] * arrLambda[7, 2]) +
    (arrB[3, 6] * arrLambda[7, 3]) +
    (arrB[4, 6] * arrLambda[7, 4]) +
    (arrB[5, 6] * arrLambda[7, 5]) +
    (arrB[6, 6] * arrLambda[7, 6]) +
    (arrB[7, 6] * arrLambda[7, 7]) +
    (arrB[8, 6] * arrLambda[7, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[6, 6] * arrGradU[6, 6]);
arrU_Hor[6, 6] := arrU_Hor[6, 6] - (0.020 * arrGradU[6, 6]);
IF arrU_Hor[6, 6] < arrU_Min[6] THEN arrU_Hor[6, 6] := arrU_Min[6];
ELSIF arrU_Hor[6, 6] > arrU_Max[6] THEN arrU_Hor[6, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[6, 6] - arrU_Hor[5, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[6, 6] := arrU_Hor[5, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[6, 6] := arrU_Hor[5, 6] - arrDU_Max[6]; END_IF;

(* Control Stage k = 7 *)
arrGradU[7, 1] :=
    (arrR[1, 1] * arrU_Hor[7, 1]) +
    (arrR[1, 2] * arrU_Hor[7, 2]) +
    (arrR[1, 3] * arrU_Hor[7, 3]) +
    (arrR[1, 4] * arrU_Hor[7, 4]) +
    (arrR[1, 5] * arrU_Hor[7, 5]) +
    (arrR[1, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[1, 1] * (arrU_Hor[7, 1] - arrU_Hor[6, 1])) +
    (arrB[1, 1] * arrLambda[8, 1]) +
    (arrB[2, 1] * arrLambda[8, 2]) +
    (arrB[3, 1] * arrLambda[8, 3]) +
    (arrB[4, 1] * arrLambda[8, 4]) +
    (arrB[5, 1] * arrLambda[8, 5]) +
    (arrB[6, 1] * arrLambda[8, 6]) +
    (arrB[7, 1] * arrLambda[8, 7]) +
    (arrB[8, 1] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 1] * arrGradU[7, 1]);
arrU_Hor[7, 1] := arrU_Hor[7, 1] - (0.008 * arrGradU[7, 1]);
IF arrU_Hor[7, 1] < arrU_Min[1] THEN arrU_Hor[7, 1] := arrU_Min[1];
ELSIF arrU_Hor[7, 1] > arrU_Max[1] THEN arrU_Hor[7, 1] := arrU_Max[1]; END_IF;
rTmp4 := arrU_Hor[7, 1] - arrU_Hor[6, 1];
IF rTmp4 > arrDU_Max[1] THEN arrU_Hor[7, 1] := arrU_Hor[6, 1] + arrDU_Max[1];
ELSIF rTmp4 < -arrDU_Max[1] THEN arrU_Hor[7, 1] := arrU_Hor[6, 1] - arrDU_Max[1]; END_IF;
arrGradU[7, 2] :=
    (arrR[2, 1] * arrU_Hor[7, 1]) +
    (arrR[2, 2] * arrU_Hor[7, 2]) +
    (arrR[2, 3] * arrU_Hor[7, 3]) +
    (arrR[2, 4] * arrU_Hor[7, 4]) +
    (arrR[2, 5] * arrU_Hor[7, 5]) +
    (arrR[2, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[2, 2] * (arrU_Hor[7, 2] - arrU_Hor[6, 2])) +
    (arrB[1, 2] * arrLambda[8, 1]) +
    (arrB[2, 2] * arrLambda[8, 2]) +
    (arrB[3, 2] * arrLambda[8, 3]) +
    (arrB[4, 2] * arrLambda[8, 4]) +
    (arrB[5, 2] * arrLambda[8, 5]) +
    (arrB[6, 2] * arrLambda[8, 6]) +
    (arrB[7, 2] * arrLambda[8, 7]) +
    (arrB[8, 2] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 2] * arrGradU[7, 2]);
arrU_Hor[7, 2] := arrU_Hor[7, 2] - (0.008 * arrGradU[7, 2]);
IF arrU_Hor[7, 2] < arrU_Min[2] THEN arrU_Hor[7, 2] := arrU_Min[2];
ELSIF arrU_Hor[7, 2] > arrU_Max[2] THEN arrU_Hor[7, 2] := arrU_Max[2]; END_IF;
rTmp4 := arrU_Hor[7, 2] - arrU_Hor[6, 2];
IF rTmp4 > arrDU_Max[2] THEN arrU_Hor[7, 2] := arrU_Hor[6, 2] + arrDU_Max[2];
ELSIF rTmp4 < -arrDU_Max[2] THEN arrU_Hor[7, 2] := arrU_Hor[6, 2] - arrDU_Max[2]; END_IF;
arrGradU[7, 3] :=
    (arrR[3, 1] * arrU_Hor[7, 1]) +
    (arrR[3, 2] * arrU_Hor[7, 2]) +
    (arrR[3, 3] * arrU_Hor[7, 3]) +
    (arrR[3, 4] * arrU_Hor[7, 4]) +
    (arrR[3, 5] * arrU_Hor[7, 5]) +
    (arrR[3, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[3, 3] * (arrU_Hor[7, 3] - arrU_Hor[6, 3])) +
    (arrB[1, 3] * arrLambda[8, 1]) +
    (arrB[2, 3] * arrLambda[8, 2]) +
    (arrB[3, 3] * arrLambda[8, 3]) +
    (arrB[4, 3] * arrLambda[8, 4]) +
    (arrB[5, 3] * arrLambda[8, 5]) +
    (arrB[6, 3] * arrLambda[8, 6]) +
    (arrB[7, 3] * arrLambda[8, 7]) +
    (arrB[8, 3] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 3] * arrGradU[7, 3]);
arrU_Hor[7, 3] := arrU_Hor[7, 3] - (0.008 * arrGradU[7, 3]);
IF arrU_Hor[7, 3] < arrU_Min[3] THEN arrU_Hor[7, 3] := arrU_Min[3];
ELSIF arrU_Hor[7, 3] > arrU_Max[3] THEN arrU_Hor[7, 3] := arrU_Max[3]; END_IF;
rTmp4 := arrU_Hor[7, 3] - arrU_Hor[6, 3];
IF rTmp4 > arrDU_Max[3] THEN arrU_Hor[7, 3] := arrU_Hor[6, 3] + arrDU_Max[3];
ELSIF rTmp4 < -arrDU_Max[3] THEN arrU_Hor[7, 3] := arrU_Hor[6, 3] - arrDU_Max[3]; END_IF;
arrGradU[7, 4] :=
    (arrR[4, 1] * arrU_Hor[7, 1]) +
    (arrR[4, 2] * arrU_Hor[7, 2]) +
    (arrR[4, 3] * arrU_Hor[7, 3]) +
    (arrR[4, 4] * arrU_Hor[7, 4]) +
    (arrR[4, 5] * arrU_Hor[7, 5]) +
    (arrR[4, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[4, 4] * (arrU_Hor[7, 4] - arrU_Hor[6, 4])) +
    (arrB[1, 4] * arrLambda[8, 1]) +
    (arrB[2, 4] * arrLambda[8, 2]) +
    (arrB[3, 4] * arrLambda[8, 3]) +
    (arrB[4, 4] * arrLambda[8, 4]) +
    (arrB[5, 4] * arrLambda[8, 5]) +
    (arrB[6, 4] * arrLambda[8, 6]) +
    (arrB[7, 4] * arrLambda[8, 7]) +
    (arrB[8, 4] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 4] * arrGradU[7, 4]);
arrU_Hor[7, 4] := arrU_Hor[7, 4] - (0.002 * arrGradU[7, 4]);
IF arrU_Hor[7, 4] < arrU_Min[4] THEN arrU_Hor[7, 4] := arrU_Min[4];
ELSIF arrU_Hor[7, 4] > arrU_Max[4] THEN arrU_Hor[7, 4] := arrU_Max[4]; END_IF;
rTmp4 := arrU_Hor[7, 4] - arrU_Hor[6, 4];
IF rTmp4 > arrDU_Max[4] THEN arrU_Hor[7, 4] := arrU_Hor[6, 4] + arrDU_Max[4];
ELSIF rTmp4 < -arrDU_Max[4] THEN arrU_Hor[7, 4] := arrU_Hor[6, 4] - arrDU_Max[4]; END_IF;
arrGradU[7, 5] :=
    (arrR[5, 1] * arrU_Hor[7, 1]) +
    (arrR[5, 2] * arrU_Hor[7, 2]) +
    (arrR[5, 3] * arrU_Hor[7, 3]) +
    (arrR[5, 4] * arrU_Hor[7, 4]) +
    (arrR[5, 5] * arrU_Hor[7, 5]) +
    (arrR[5, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[5, 5] * (arrU_Hor[7, 5] - arrU_Hor[6, 5])) +
    (arrB[1, 5] * arrLambda[8, 1]) +
    (arrB[2, 5] * arrLambda[8, 2]) +
    (arrB[3, 5] * arrLambda[8, 3]) +
    (arrB[4, 5] * arrLambda[8, 4]) +
    (arrB[5, 5] * arrLambda[8, 5]) +
    (arrB[6, 5] * arrLambda[8, 6]) +
    (arrB[7, 5] * arrLambda[8, 7]) +
    (arrB[8, 5] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 5] * arrGradU[7, 5]);
arrU_Hor[7, 5] := arrU_Hor[7, 5] - (0.002 * arrGradU[7, 5]);
IF arrU_Hor[7, 5] < arrU_Min[5] THEN arrU_Hor[7, 5] := arrU_Min[5];
ELSIF arrU_Hor[7, 5] > arrU_Max[5] THEN arrU_Hor[7, 5] := arrU_Max[5]; END_IF;
rTmp4 := arrU_Hor[7, 5] - arrU_Hor[6, 5];
IF rTmp4 > arrDU_Max[5] THEN arrU_Hor[7, 5] := arrU_Hor[6, 5] + arrDU_Max[5];
ELSIF rTmp4 < -arrDU_Max[5] THEN arrU_Hor[7, 5] := arrU_Hor[6, 5] - arrDU_Max[5]; END_IF;
arrGradU[7, 6] :=
    (arrR[6, 1] * arrU_Hor[7, 1]) +
    (arrR[6, 2] * arrU_Hor[7, 2]) +
    (arrR[6, 3] * arrU_Hor[7, 3]) +
    (arrR[6, 4] * arrU_Hor[7, 4]) +
    (arrR[6, 5] * arrU_Hor[7, 5]) +
    (arrR[6, 6] * arrU_Hor[7, 6]) +
    (arrR_Delta[6, 6] * (arrU_Hor[7, 6] - arrU_Hor[6, 6])) +
    (arrB[1, 6] * arrLambda[8, 1]) +
    (arrB[2, 6] * arrLambda[8, 2]) +
    (arrB[3, 6] * arrLambda[8, 3]) +
    (arrB[4, 6] * arrLambda[8, 4]) +
    (arrB[5, 6] * arrLambda[8, 5]) +
    (arrB[6, 6] * arrLambda[8, 6]) +
    (arrB[7, 6] * arrLambda[8, 7]) +
    (arrB[8, 6] * arrLambda[8, 8]);
rMPC_GradNorm := rMPC_GradNorm + (arrGradU[7, 6] * arrGradU[7, 6]);
arrU_Hor[7, 6] := arrU_Hor[7, 6] - (0.020 * arrGradU[7, 6]);
IF arrU_Hor[7, 6] < arrU_Min[6] THEN arrU_Hor[7, 6] := arrU_Min[6];
ELSIF arrU_Hor[7, 6] > arrU_Max[6] THEN arrU_Hor[7, 6] := arrU_Max[6]; END_IF;
rTmp4 := arrU_Hor[7, 6] - arrU_Hor[6, 6];
IF rTmp4 > arrDU_Max[6] THEN arrU_Hor[7, 6] := arrU_Hor[6, 6] + arrDU_Max[6];
ELSIF rTmp4 < -arrDU_Max[6] THEN arrU_Hor[7, 6] := arrU_Hor[6, 6] - arrDU_Max[6]; END_IF;

(* ========================================================================== *)
(* MPC PGD PASSES #2..#4: DETERMINISTIC REFINEMENT & PROJECTION LOOP          *)
(* ========================================================================== *)
FOR iIdx3 := 2 TO 4 DO
    (* Forward N=8 Rollout *)
    FOR iIdx1 := 0 TO 7 DO
        FOR iIdx2 := 1 TO 8 DO
            rTmp1 := 0.0;
            rTmp1 := rTmp1 + (arrA[iIdx2,1]*arrX_Hor[iIdx1,1]) + (arrA[iIdx2,2]*arrX_Hor[iIdx1,2]) + (arrA[iIdx2,3]*arrX_Hor[iIdx1,3]) + (arrA[iIdx2,4]*arrX_Hor[iIdx1,4]);
            rTmp1 := rTmp1 + (arrA[iIdx2,5]*arrX_Hor[iIdx1,5]) + (arrA[iIdx2,6]*arrX_Hor[iIdx1,6]) + (arrA[iIdx2,7]*arrX_Hor[iIdx1,7]) + (arrA[iIdx2,8]*arrX_Hor[iIdx1,8]);
            rTmp1 := rTmp1 + (arrB[iIdx2,1]*arrU_Hor[iIdx1,1]) + (arrB[iIdx2,2]*arrU_Hor[iIdx1,2]) + (arrB[iIdx2,3]*arrU_Hor[iIdx1,3]);
            rTmp1 := rTmp1 + (arrB[iIdx2,4]*arrU_Hor[iIdx1,4]) + (arrB[iIdx2,5]*arrU_Hor[iIdx1,5]) + (arrB[iIdx2,6]*arrU_Hor[iIdx1,6]);
            rTmp1 := rTmp1 + (arrEw[iIdx2,1]*arrW_Dist[1]) + (arrEw[iIdx2,2]*arrW_Dist[2]) + (arrEw[iIdx2,3]*arrW_Dist[3]) + (arrEw[iIdx2,4]*arrW_Dist[4]);
            arrX_Hor[iIdx1 + 1, iIdx2] := rTmp1;
        END_FOR;
    END_FOR;
    (* Terminal Costate *)
    FOR iIdx2 := 1 TO 8 DO
        rTmp2 := 0.0;
        rTmp2 := rTmp2 + (arrP_Term[iIdx2,1]*(arrX_Hor[8,1]-arrX_Ref[8,1])) + (arrP_Term[iIdx2,2]*(arrX_Hor[8,2]-arrX_Ref[8,2]));
        rTmp2 := rTmp2 + (arrP_Term[iIdx2,3]*(arrX_Hor[8,3]-arrX_Ref[8,3])) + (arrP_Term[iIdx2,4]*(arrX_Hor[8,4]-arrX_Ref[8,4]));
        rTmp2 := rTmp2 + (arrP_Term[iIdx2,5]*(arrX_Hor[8,5]-arrX_Ref[8,5])) + (arrP_Term[iIdx2,6]*(arrX_Hor[8,6]-arrX_Ref[8,6]));
        rTmp2 := rTmp2 + (arrP_Term[iIdx2,7]*(arrX_Hor[8,7]-arrX_Ref[8,7])) + (arrP_Term[iIdx2,8]*(arrX_Hor[8,8]-arrX_Ref[8,8]));
        arrLambda[8, iIdx2] := rTmp2;
    END_FOR;
    (* Backward Adjoint Pass *)
    FOR iIdx1 := 7 TO 0 BY -1 DO
        FOR iIdx2 := 1 TO 8 DO
            rTmp2 := (arrQ[iIdx2,1]*(arrX_Hor[iIdx1,1]-arrX_Ref[iIdx1,1])) + (arrQ[iIdx2,2]*(arrX_Hor[iIdx1,2]-arrX_Ref[iIdx1,2]));
            rTmp2 := rTmp2 + (arrQ[iIdx2,3]*(arrX_Hor[iIdx1,3]-arrX_Ref[iIdx1,3])) + (arrQ[iIdx2,4]*(arrX_Hor[iIdx1,4]-arrX_Ref[iIdx1,4]));
            rTmp2 := rTmp2 + (arrQ[iIdx2,5]*(arrX_Hor[iIdx1,5]-arrX_Ref[iIdx1,5])) + (arrQ[iIdx2,6]*(arrX_Hor[iIdx1,6]-arrX_Ref[iIdx1,6]));
            rTmp2 := rTmp2 + (arrQ[iIdx2,7]*(arrX_Hor[iIdx1,7]-arrX_Ref[iIdx1,7])) + (arrQ[iIdx2,8]*(arrX_Hor[iIdx1,8]-arrX_Ref[iIdx1,8]));
            rTmp2 := rTmp2 + (arrA[1,iIdx2]*arrLambda[iIdx1+1,1]) + (arrA[2,iIdx2]*arrLambda[iIdx1+1,2]) + (arrA[3,iIdx2]*arrLambda[iIdx1+1,3]) + (arrA[4,iIdx2]*arrLambda[iIdx1+1,4]);
            rTmp2 := rTmp2 + (arrA[5,iIdx2]*arrLambda[iIdx1+1,5]) + (arrA[6,iIdx2]*arrLambda[iIdx1+1,6]) + (arrA[7,iIdx2]*arrLambda[iIdx1+1,7]) + (arrA[8,iIdx2]*arrLambda[iIdx1+1,8]);
            arrLambda[iIdx1, iIdx2] := rTmp2;
        END_FOR;
    END_FOR;
    (* Gradient Descent & Constraint Projection *)
    rMPC_GradNorm := 0.0;
    FOR iIdx1 := 0 TO 7 DO
        FOR iIdx2 := 1 TO 6 DO
            rTmp3 := (arrR[iIdx2,iIdx2] * arrU_Hor[iIdx1,iIdx2]);
            IF iIdx1 = 0 THEN
                rTmp3 := rTmp3 + (arrR_Delta[iIdx2,iIdx2] * (arrU_Hor[0,iIdx2] - arrU_Prev[iIdx2]));
            ELSE
                rTmp3 := rTmp3 + (arrR_Delta[iIdx2,iIdx2] * (arrU_Hor[iIdx1,iIdx2] - arrU_Hor[iIdx1-1,iIdx2]));
            END_IF;
            rTmp3 := rTmp3 + (arrB[1,iIdx2]*arrLambda[iIdx1+1,1]) + (arrB[2,iIdx2]*arrLambda[iIdx1+1,2]) + (arrB[3,iIdx2]*arrLambda[iIdx1+1,3]) + (arrB[4,iIdx2]*arrLambda[iIdx1+1,4]);
            rTmp3 := rTmp3 + (arrB[5,iIdx2]*arrLambda[iIdx1+1,5]) + (arrB[6,iIdx2]*arrLambda[iIdx1+1,6]) + (arrB[7,iIdx2]*arrLambda[iIdx1+1,7]) + (arrB[8,iIdx2]*arrLambda[iIdx1+1,8]);
            arrGradU[iIdx1, iIdx2] := rTmp3;
            rMPC_GradNorm := rMPC_GradNorm + (rTmp3 * rTmp3);
            arrU_Hor[iIdx1, iIdx2] := arrU_Hor[iIdx1, iIdx2] - (0.006 * rTmp3);
            IF arrU_Hor[iIdx1, iIdx2] < arrU_Min[iIdx2] THEN arrU_Hor[iIdx1, iIdx2] := arrU_Min[iIdx2];
            ELSIF arrU_Hor[iIdx1, iIdx2] > arrU_Max[iIdx2] THEN arrU_Hor[iIdx1, iIdx2] := arrU_Max[iIdx2]; END_IF;
        END_FOR;
    END_FOR;
END_FOR;

(* --- 3.4 Exact Unrolled Quadratic Cost Evaluation J_total = J_stage + J_term --- *)
rMPC_StageCost := 0.0;
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[0, 1] - arrX_Ref[0, 1]) * (arrX_Hor[0, 1] - arrX_Ref[0, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[0, 2] - arrX_Ref[0, 2]) * (arrX_Hor[0, 2] - arrX_Ref[0, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[0, 3] - arrX_Ref[0, 3]) * (arrX_Hor[0, 3] - arrX_Ref[0, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[0, 4] - arrX_Ref[0, 4]) * (arrX_Hor[0, 4] - arrX_Ref[0, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[0, 5] - arrX_Ref[0, 5]) * (arrX_Hor[0, 5] - arrX_Ref[0, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[0, 6] - arrX_Ref[0, 6]) * (arrX_Hor[0, 6] - arrX_Ref[0, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[0, 7] - arrX_Ref[0, 7]) * (arrX_Hor[0, 7] - arrX_Ref[0, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[0, 8] - arrX_Ref[0, 8]) * (arrX_Hor[0, 8] - arrX_Ref[0, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[0, 1] * arrU_Hor[0, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[0, 2] * arrU_Hor[0, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[0, 3] * arrU_Hor[0, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[0, 4] * arrU_Hor[0, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[0, 5] * arrU_Hor[0, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[0, 6] * arrU_Hor[0, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[1, 1] - arrX_Ref[1, 1]) * (arrX_Hor[1, 1] - arrX_Ref[1, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[1, 2] - arrX_Ref[1, 2]) * (arrX_Hor[1, 2] - arrX_Ref[1, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[1, 3] - arrX_Ref[1, 3]) * (arrX_Hor[1, 3] - arrX_Ref[1, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[1, 4] - arrX_Ref[1, 4]) * (arrX_Hor[1, 4] - arrX_Ref[1, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[1, 5] - arrX_Ref[1, 5]) * (arrX_Hor[1, 5] - arrX_Ref[1, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[1, 6] - arrX_Ref[1, 6]) * (arrX_Hor[1, 6] - arrX_Ref[1, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[1, 7] - arrX_Ref[1, 7]) * (arrX_Hor[1, 7] - arrX_Ref[1, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[1, 8] - arrX_Ref[1, 8]) * (arrX_Hor[1, 8] - arrX_Ref[1, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[1, 1] * arrU_Hor[1, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[1, 2] * arrU_Hor[1, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[1, 3] * arrU_Hor[1, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[1, 4] * arrU_Hor[1, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[1, 5] * arrU_Hor[1, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[1, 6] * arrU_Hor[1, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[2, 1] - arrX_Ref[2, 1]) * (arrX_Hor[2, 1] - arrX_Ref[2, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[2, 2] - arrX_Ref[2, 2]) * (arrX_Hor[2, 2] - arrX_Ref[2, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[2, 3] - arrX_Ref[2, 3]) * (arrX_Hor[2, 3] - arrX_Ref[2, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[2, 4] - arrX_Ref[2, 4]) * (arrX_Hor[2, 4] - arrX_Ref[2, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[2, 5] - arrX_Ref[2, 5]) * (arrX_Hor[2, 5] - arrX_Ref[2, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[2, 6] - arrX_Ref[2, 6]) * (arrX_Hor[2, 6] - arrX_Ref[2, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[2, 7] - arrX_Ref[2, 7]) * (arrX_Hor[2, 7] - arrX_Ref[2, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[2, 8] - arrX_Ref[2, 8]) * (arrX_Hor[2, 8] - arrX_Ref[2, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[2, 1] * arrU_Hor[2, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[2, 2] * arrU_Hor[2, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[2, 3] * arrU_Hor[2, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[2, 4] * arrU_Hor[2, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[2, 5] * arrU_Hor[2, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[2, 6] * arrU_Hor[2, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[3, 1] - arrX_Ref[3, 1]) * (arrX_Hor[3, 1] - arrX_Ref[3, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[3, 2] - arrX_Ref[3, 2]) * (arrX_Hor[3, 2] - arrX_Ref[3, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[3, 3] - arrX_Ref[3, 3]) * (arrX_Hor[3, 3] - arrX_Ref[3, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[3, 4] - arrX_Ref[3, 4]) * (arrX_Hor[3, 4] - arrX_Ref[3, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[3, 5] - arrX_Ref[3, 5]) * (arrX_Hor[3, 5] - arrX_Ref[3, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[3, 6] - arrX_Ref[3, 6]) * (arrX_Hor[3, 6] - arrX_Ref[3, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[3, 7] - arrX_Ref[3, 7]) * (arrX_Hor[3, 7] - arrX_Ref[3, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[3, 8] - arrX_Ref[3, 8]) * (arrX_Hor[3, 8] - arrX_Ref[3, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[3, 1] * arrU_Hor[3, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[3, 2] * arrU_Hor[3, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[3, 3] * arrU_Hor[3, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[3, 4] * arrU_Hor[3, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[3, 5] * arrU_Hor[3, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[3, 6] * arrU_Hor[3, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[4, 1] - arrX_Ref[4, 1]) * (arrX_Hor[4, 1] - arrX_Ref[4, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[4, 2] - arrX_Ref[4, 2]) * (arrX_Hor[4, 2] - arrX_Ref[4, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[4, 3] - arrX_Ref[4, 3]) * (arrX_Hor[4, 3] - arrX_Ref[4, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[4, 4] - arrX_Ref[4, 4]) * (arrX_Hor[4, 4] - arrX_Ref[4, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[4, 5] - arrX_Ref[4, 5]) * (arrX_Hor[4, 5] - arrX_Ref[4, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[4, 6] - arrX_Ref[4, 6]) * (arrX_Hor[4, 6] - arrX_Ref[4, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[4, 7] - arrX_Ref[4, 7]) * (arrX_Hor[4, 7] - arrX_Ref[4, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[4, 8] - arrX_Ref[4, 8]) * (arrX_Hor[4, 8] - arrX_Ref[4, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[4, 1] * arrU_Hor[4, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[4, 2] * arrU_Hor[4, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[4, 3] * arrU_Hor[4, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[4, 4] * arrU_Hor[4, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[4, 5] * arrU_Hor[4, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[4, 6] * arrU_Hor[4, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[5, 1] - arrX_Ref[5, 1]) * (arrX_Hor[5, 1] - arrX_Ref[5, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[5, 2] - arrX_Ref[5, 2]) * (arrX_Hor[5, 2] - arrX_Ref[5, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[5, 3] - arrX_Ref[5, 3]) * (arrX_Hor[5, 3] - arrX_Ref[5, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[5, 4] - arrX_Ref[5, 4]) * (arrX_Hor[5, 4] - arrX_Ref[5, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[5, 5] - arrX_Ref[5, 5]) * (arrX_Hor[5, 5] - arrX_Ref[5, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[5, 6] - arrX_Ref[5, 6]) * (arrX_Hor[5, 6] - arrX_Ref[5, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[5, 7] - arrX_Ref[5, 7]) * (arrX_Hor[5, 7] - arrX_Ref[5, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[5, 8] - arrX_Ref[5, 8]) * (arrX_Hor[5, 8] - arrX_Ref[5, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[5, 1] * arrU_Hor[5, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[5, 2] * arrU_Hor[5, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[5, 3] * arrU_Hor[5, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[5, 4] * arrU_Hor[5, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[5, 5] * arrU_Hor[5, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[5, 6] * arrU_Hor[5, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[6, 1] - arrX_Ref[6, 1]) * (arrX_Hor[6, 1] - arrX_Ref[6, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[6, 2] - arrX_Ref[6, 2]) * (arrX_Hor[6, 2] - arrX_Ref[6, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[6, 3] - arrX_Ref[6, 3]) * (arrX_Hor[6, 3] - arrX_Ref[6, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[6, 4] - arrX_Ref[6, 4]) * (arrX_Hor[6, 4] - arrX_Ref[6, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[6, 5] - arrX_Ref[6, 5]) * (arrX_Hor[6, 5] - arrX_Ref[6, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[6, 6] - arrX_Ref[6, 6]) * (arrX_Hor[6, 6] - arrX_Ref[6, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[6, 7] - arrX_Ref[6, 7]) * (arrX_Hor[6, 7] - arrX_Ref[6, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[6, 8] - arrX_Ref[6, 8]) * (arrX_Hor[6, 8] - arrX_Ref[6, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[6, 1] * arrU_Hor[6, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[6, 2] * arrU_Hor[6, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[6, 3] * arrU_Hor[6, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[6, 4] * arrU_Hor[6, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[6, 5] * arrU_Hor[6, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[6, 6] * arrU_Hor[6, 6]);
rMPC_StageCost := rMPC_StageCost + (arrQ[1, 1] * (arrX_Hor[7, 1] - arrX_Ref[7, 1]) * (arrX_Hor[7, 1] - arrX_Ref[7, 1]));
rMPC_StageCost := rMPC_StageCost + (arrQ[2, 2] * (arrX_Hor[7, 2] - arrX_Ref[7, 2]) * (arrX_Hor[7, 2] - arrX_Ref[7, 2]));
rMPC_StageCost := rMPC_StageCost + (arrQ[3, 3] * (arrX_Hor[7, 3] - arrX_Ref[7, 3]) * (arrX_Hor[7, 3] - arrX_Ref[7, 3]));
rMPC_StageCost := rMPC_StageCost + (arrQ[4, 4] * (arrX_Hor[7, 4] - arrX_Ref[7, 4]) * (arrX_Hor[7, 4] - arrX_Ref[7, 4]));
rMPC_StageCost := rMPC_StageCost + (arrQ[5, 5] * (arrX_Hor[7, 5] - arrX_Ref[7, 5]) * (arrX_Hor[7, 5] - arrX_Ref[7, 5]));
rMPC_StageCost := rMPC_StageCost + (arrQ[6, 6] * (arrX_Hor[7, 6] - arrX_Ref[7, 6]) * (arrX_Hor[7, 6] - arrX_Ref[7, 6]));
rMPC_StageCost := rMPC_StageCost + (arrQ[7, 7] * (arrX_Hor[7, 7] - arrX_Ref[7, 7]) * (arrX_Hor[7, 7] - arrX_Ref[7, 7]));
rMPC_StageCost := rMPC_StageCost + (arrQ[8, 8] * (arrX_Hor[7, 8] - arrX_Ref[7, 8]) * (arrX_Hor[7, 8] - arrX_Ref[7, 8]));
rMPC_StageCost := rMPC_StageCost + (arrR[1, 1] * arrU_Hor[7, 1] * arrU_Hor[7, 1]);
rMPC_StageCost := rMPC_StageCost + (arrR[2, 2] * arrU_Hor[7, 2] * arrU_Hor[7, 2]);
rMPC_StageCost := rMPC_StageCost + (arrR[3, 3] * arrU_Hor[7, 3] * arrU_Hor[7, 3]);
rMPC_StageCost := rMPC_StageCost + (arrR[4, 4] * arrU_Hor[7, 4] * arrU_Hor[7, 4]);
rMPC_StageCost := rMPC_StageCost + (arrR[5, 5] * arrU_Hor[7, 5] * arrU_Hor[7, 5]);
rMPC_StageCost := rMPC_StageCost + (arrR[6, 6] * arrU_Hor[7, 6] * arrU_Hor[7, 6]);
rMPC_TermCost := 0.0;
rMPC_TermCost := rMPC_TermCost + (arrP_Term[1, 1] * (arrX_Hor[8, 1] - arrX_Ref[8, 1]) * (arrX_Hor[8, 1] - arrX_Ref[8, 1]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[2, 2] * (arrX_Hor[8, 2] - arrX_Ref[8, 2]) * (arrX_Hor[8, 2] - arrX_Ref[8, 2]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[3, 3] * (arrX_Hor[8, 3] - arrX_Ref[8, 3]) * (arrX_Hor[8, 3] - arrX_Ref[8, 3]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[4, 4] * (arrX_Hor[8, 4] - arrX_Ref[8, 4]) * (arrX_Hor[8, 4] - arrX_Ref[8, 4]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[5, 5] * (arrX_Hor[8, 5] - arrX_Ref[8, 5]) * (arrX_Hor[8, 5] - arrX_Ref[8, 5]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[6, 6] * (arrX_Hor[8, 6] - arrX_Ref[8, 6]) * (arrX_Hor[8, 6] - arrX_Ref[8, 6]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[7, 7] * (arrX_Hor[8, 7] - arrX_Ref[8, 7]) * (arrX_Hor[8, 7] - arrX_Ref[8, 7]));
rMPC_TermCost := rMPC_TermCost + (arrP_Term[8, 8] * (arrX_Hor[8, 8] - arrX_Ref[8, 8]) * (arrX_Hor[8, 8] - arrX_Ref[8, 8]));
rMPC_ObjectiveCost := rMPC_StageCost + rMPC_TermCost;
rMPC_GradNorm := SQRT(rMPC_GradNorm);
bMPC_Converged := (rMPC_GradNorm < 250.0);

(* --- 3.5 Receding-Horizon Control Application & Anti-Windup Peltier PID Fusion --- *)
IF bEnable AND (NOT bSIF_GlobalSafeTrip) AND (iPackML_State <> 1) AND (iPackML_State <> 10) THEN
    rTmp1 := rTempRampTarget_degC - arrX_Est[1];
    rTmp2 := rTempRampTarget_degC - arrX_Est[2];
    rTmp3 := rTempRampTarget_degC - arrX_Est[3];
    IF ABS(arrU_Hor[0, 1]) < 17.5 THEN
        rZone1PID_Integ := rZone1PID_Integ + (0.45 * rTmp1 * rDt);
    END_IF;
    IF ABS(arrU_Hor[0, 2]) < 17.5 THEN
        rZone2PID_Integ := rZone2PID_Integ + (0.42 * rTmp2 * rDt);
    END_IF;
    IF ABS(arrU_Hor[0, 3]) < 17.5 THEN
        rZone3PID_Integ := rZone3PID_Integ + (0.48 * rTmp3 * rDt);
    END_IF;
    IF rZone1PID_Integ > 6.0 THEN rZone1PID_Integ := 6.0; ELSIF rZone1PID_Integ < -6.0 THEN rZone1PID_Integ := -6.0; END_IF;
    IF rZone2PID_Integ > 6.0 THEN rZone2PID_Integ := 6.0; ELSIF rZone2PID_Integ < -6.0 THEN rZone2PID_Integ := -6.0; END_IF;
    IF rZone3PID_Integ > 6.0 THEN rZone3PID_Integ := 6.0; ELSIF rZone3PID_Integ < -6.0 THEN rZone3PID_Integ := -6.0; END_IF;

    arrU_Act[1] := arrU_Hor[0, 1] + rZone1PID_Integ;
    arrU_Act[2] := arrU_Hor[0, 2] + rZone2PID_Integ;
    arrU_Act[3] := arrU_Hor[0, 3] + rZone3PID_Integ;
    arrU_Act[4] := arrU_Hor[0, 4];
    arrU_Act[5] := arrU_Hor[0, 5];
    arrU_Act[6] := arrU_Hor[0, 6];
ELSE
    arrU_Act[1] := 0.0; arrU_Act[2] := 0.0; arrU_Act[3] := 0.0;
    arrU_Act[4] := 0.0; arrU_Act[5] := 0.0; arrU_Act[6] := 0.0;
    rZone1PID_Integ := 0.0; rZone2PID_Integ := 0.0; rZone3PID_Integ := 0.0;
END_IF;

IF arrU_Act[1] > 18.0 THEN arrU_Act[1] := 18.0; ELSIF arrU_Act[1] < -18.0 THEN arrU_Act[1] := -18.0; END_IF;
IF arrU_Act[2] > 18.0 THEN arrU_Act[2] := 18.0; ELSIF arrU_Act[2] < -18.0 THEN arrU_Act[2] := -18.0; END_IF;
IF arrU_Act[3] > 18.0 THEN arrU_Act[3] := 18.0; ELSIF arrU_Act[3] < -18.0 THEN arrU_Act[3] := -18.0; END_IF;
IF arrU_Act[6] > 150.0 THEN arrU_Act[6] := 150.0; ELSIF arrU_Act[6] < 0.0 THEN arrU_Act[6] := 0.0; END_IF;

rCmdPeltierZ1_A := arrU_Act[1];
rCmdPeltierZ2_A := arrU_Act[2];
rCmdPeltierZ3_A := arrU_Act[3];
rCmdPiezoZ_V   := arrU_Act[6];
rTmp4 := (ABS(arrU_Act[1]) + ABS(arrU_Act[2]) + ABS(arrU_Act[3])) * 1.45;
IF rTempRampTarget_degC < 15.0 THEN
    rTmp4 := rTmp4 + ((20.0 - rTempRampTarget_degC) * 0.85);
END_IF;
IF rTmp4 < 15.0 THEN rTmp4 := 15.0; ELSIF rTmp4 > 100.0 THEN rTmp4 := 100.0; END_IF;
rCmdCoolantValve_pct := rTmp4;

IF rVotedChuckCore_degC < 10.0 THEN
    rCmdCDAPurgeValve_pct := 45.0 + ((10.0 - rVotedChuckCore_degC) * 1.1);
ELSE
    rCmdCDAPurgeValve_pct := 25.0;
END_IF;
IF rCmdCDAPurgeValve_pct > 100.0 THEN rCmdCDAPurgeValve_pct := 100.0; END_IF;

FOR iIdx1 := 1 TO 6 DO
    arrU_Prev[iIdx1] := arrU_Act[iIdx1];
END_FOR;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML FINITE STATE MACHINE (ISA-TR88.00.02) *)
(*          AND 24-STEP 300MM WAFER PROBING & SCRUB VERIFICATION SEQUENCER      *)
(* ============================================================================ *)

(* --- 4.1 Piezo Contact Force Derivative dF/dt & Thermal Soak Readiness --- *)
rForceRate_Ns := (rVotedContactForce_N - rPrevForce_N) / rDt;
rPrevForce_N := rVotedContactForce_N;

rTmp1 := ABS(rVotedChuckCore_degC - rRecipeTempSP_degC);
rTmp2 := ABS(rVotedChuckCore_degC - rVotedChuckEdge_degC);
IF (rTmp1 <= 0.25) AND (rTmp2 <= 0.35) AND (ABS(rChuckTempMid_degC - rRecipeTempSP_degC) <= 0.30) THEN
    rSoakStableTimer_ms := rSoakStableTimer_ms + (rDt * 1000.0);
    IF rSoakStableTimer_ms >= 5000.0 THEN
        bThermoSoakReady := TRUE;
    END_IF;
ELSE
    rSoakStableTimer_ms := 0.0;
    bThermoSoakReady := FALSE;
END_IF;

(* --- 4.2 Stage Sub-Micron Settling Verification (< 0.2 [um] Repeatability Window) --- *)
rTmp3 := SQRT(((rTargetX_um - rHexEncX_um) * (rTargetX_um - rHexEncX_um)) + ((rTargetY_um - rHexEncY_um) * (rTargetY_um - rHexEncY_um)));
IF (rTmp3 < 0.18) AND (ABS(rStageVelX_mms) < 0.02) AND (ABS(rStageVelY_mms) < 0.02) THEN
    rStageSettleTimer_ms := rStageSettleTimer_ms + (rDt * 1000.0);
    IF rStageSettleTimer_ms >= 12.0 THEN
        bDieSettledInTol := TRUE;
    END_IF;
ELSE
    rStageSettleTimer_ms := 0.0;
    bDieSettledInTol := FALSE;
END_IF;

(* --- 4.3 Track State Dwell Timer & Edge Transitions --- *)
IF iPackML_State <> iPackML_PrevState THEN
    rStateDwell_ms := 0.0;
    iPackML_PrevState := iPackML_State;
ELSE
    rStateDwell_ms := rStateDwell_ms + (rDt * 1000.0);
END_IF;

IF iExecSubStep <> iExecPrevStep THEN
    rExecStepDwell_ms := 0.0;
    iExecPrevStep := iExecSubStep;
ELSE
    rExecStepDwell_ms := rExecStepDwell_ms + (rDt * 1000.0);
END_IF;

(* Global Safety / Abort Override into PackML State 9 (Aborting) *)
IF (bSIF_GlobalSafeTrip OR bCmdAbort OR (NOT bEnable)) AND (iPackML_State <> 9) AND (iPackML_State <> 10) AND (iPackML_State <> 0) THEN
    iPackML_State := 9; (* Enter Aborting *)
END_IF;

(* --- 4.4 17-State PackML Finite State Machine --- *)
CASE iPackML_State OF

    0: (* === PACKML STATE 0: CLEARING === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        bCmdVacBreak_BlowOff := FALSE;
        rCmdHexPosZ_um := -2500.0; (* Safe Z clearance below probe card *)
        IF (NOT bSIF_GlobalSafeTrip) AND (rStateDwell_ms >= 500.0) THEN
            iPackML_State := 1; (* Transition to Stopped *)
        END_IF;

    1: (* === PACKML STATE 1: STOPPED === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        bCmdVacZone1_Valve := FALSE;
        bCmdVacZone2_Valve := FALSE;
        bCmdVacZone3_Valve := FALSE;
        bCmdLiftPinsUp := FALSE;
        rCmdHexPosX_um := 0.0;
        rCmdHexPosY_um := 0.0;
        rCmdHexPosZ_um := -3000.0;
        iExecSubStep := 0;
        IF bCmdReset AND bEnable AND (NOT bSIF_GlobalSafeTrip) AND (NOT bAlarmCriticalHH_LL) THEN
            iPackML_State := 14; (* Transition to Resetting *)
        END_IF;

    2: (* === PACKML STATE 2: STARTING === *)
        (* Home Hexapod 6-DOF Stage, Pre-cool/heat Chuck, Verify Cleanroom Class 1 *)
        rCmdHexPosX_um := rThermalExpCorrX_um + rAbbeCompX_um;
        rCmdHexPosY_um := rThermalExpCorrY_um + rAbbeCompY_um;
        rCmdHexPosZ_um := -1500.0;
        rCmdHexRx_urad := -rProbeCardTiltX_um * 12.5;
        rCmdHexRy_urad := -rProbeCardTiltY_um * 12.5;
        rCmdHexRz_urad := 0.0;
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF (rStateDwell_ms >= 800.0) AND (rCleanroomFlowVel_ms >= 0.36) AND (rVotedCleanroomDP_Pa >= 8.0) THEN
            iExecSubStep := 1;
            iCurrentDieIdx := 0;
            rWaferElapsed_ms := 0.0;
            iPackML_State := 7; (* Transition to Executing *)
        END_IF;

    3: (* === PACKML STATE 3: IDLE === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        rCmdHexPosZ_um := -2000.0;
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF bCmdStart AND (NOT bAlarmCriticalHH_LL) AND (rVotedCleanroomDP_Pa >= 8.0) THEN
            iPackML_State := 2; (* Transition to Starting *)
        END_IF;

    4: (* === PACKML STATE 4: SUSPENDING (Tester Wait / Thermal Re-Soak) === *)
        bTesterSOT_Pulse := FALSE;
        rCmdHexPosZ_um := -500.0; (* Retract Z off probe needles *)
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF (ABS(rVotedHexZ_um - (-500.0)) < 2.0) AND (rVotedContactForce_N < 0.5) THEN
            iPackML_State := 5; (* Transition to Suspended *)
        END_IF;

    5: (* === PACKML STATE 5: SUSPENDED === *)
        bTesterSOT_Pulse := FALSE;
        rCmdHexPosZ_um := -500.0;
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF bCmdUnsuspend AND bThermoSoakReady THEN
            iPackML_State := 6; (* Transition to Unsuspending *)
        END_IF;

    6: (* === PACKML STATE 6: UNSUSPENDING === *)
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF rStateDwell_ms >= 200.0 THEN
            iPackML_State := 7; (* Resume Executing *)
        END_IF;

    7: (* === PACKML STATE 7: EXECUTING (24-Step Wafer Probing Sub-Sequencer) === *)
        rWaferElapsed_ms := rWaferElapsed_ms + (rDt * 1000.0);
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF bCmdHold THEN
            iPackML_State := 11;
        ELSIF bCmdSuspend THEN
            iPackML_State := 4;
        ELSE
            (* Execute Deterministic 24-Step 300mm Wafer Probing Cycle *)
            CASE iExecSubStep OF

                0: (* Sub-step 0: Entry Initialization *)
                    iExecSubStep := 1;

                1: (* Sub-step 1: Move Chuck to EFEM Wafer Load Position & Raise Lift Pins *)
                    rCmdHexPosX_um := -120000.0;
                    rCmdHexPosY_um := 0.0;
                    rCmdHexPosZ_um := -3500.0;
                    bCmdVacZone1_Valve := FALSE;
                    bCmdVacZone2_Valve := FALSE;
                    bCmdVacZone3_Valve := FALSE;
                    bCmdLiftPinsUp := TRUE;
                    IF (ABS(rHexEncX_um - (-120000.0)) < 5.0) AND bWaferPresentEFEM AND (rExecStepDwell_ms >= 300.0) THEN
                        iExecSubStep := 2;
                    END_IF;

                2: (* Sub-step 2: Retract Lift Pins & Seat 300mm Wafer onto Thermo-Chuck *)
                    bCmdLiftPinsUp := FALSE;
                    IF rExecStepDwell_ms >= 450.0 THEN
                        iExecSubStep := 3;
                    END_IF;

                3: (* Sub-step 3: Vacuum Zone-1 Center 100mm Pull-Down (Flatten Center First) *)
                    bCmdVacZone1_Valve := TRUE;
                    IF (rVotedVacZ1_mbar <= -720.0) AND (rExecStepDwell_ms >= 250.0) THEN
                        iExecSubStep := 4;
                    END_IF;

                4: (* Sub-step 4: Vacuum Zone-2 Mid 200mm Pull-Down *)
                    bCmdVacZone2_Valve := TRUE;
                    IF (rVacZone2_mbar <= -700.0) AND (rExecStepDwell_ms >= 250.0) THEN
                        iExecSubStep := 5;
                    END_IF;

                5: (* Sub-step 5: Vacuum Zone-3 Outer 300mm Pull-Down & Leak Integrity Check *)
                    bCmdVacZone3_Valve := TRUE;
                    IF (rVacZone3_mbar <= -680.0) AND (rExecStepDwell_ms >= 400.0) THEN
                        bVacHoldVerified := TRUE;
                        iExecSubStep := 6;
                    END_IF;

                6: (* Sub-step 6: Chuck Thermal Soak & Spatial Gradient Stabilization *)
                    rCmdHexPosX_um := 0.0;
                    rCmdHexPosY_um := 0.0;
                    rCmdHexPosZ_um := -1200.0;
                    IF bThermoSoakReady AND bVacHoldVerified THEN
                        iExecSubStep := 7;
                    END_IF;

                7: (* Sub-step 7: Machine Vision Upper/Lower Global Wafer Micro-Alignment *)
                    bVisionTrigger := TRUE;
                    rCmdHexPosX_um := rThermalExpCorrX_um + rAbbeCompX_um - rVisAlignErrX_um;
                    rCmdHexPosY_um := rThermalExpCorrY_um + rAbbeCompY_um - rVisAlignErrY_um;
                    rCmdHexRz_urad := rCmdHexRz_urad - rVisAlignErrTheta_urad;
                    IF bVisionResultValid AND (rVisConfidence_pct >= 95.0) AND (ABS(rVisAlignErrX_um) < 0.25) AND (ABS(rVisAlignErrY_um) < 0.25) AND (ABS(rVisAlignErrTheta_urad) < 5.0) THEN
                        bVisionTrigger := FALSE;
                        bWaferAlignedOK := TRUE;
                        iCurrentDieIdx := 1;
                        iDieGridRow := 1;
                        iDieGridCol := 1;
                        iDiesPassed := 0;
                        iDiesFailed := 0;
                        iExecSubStep := 8;
                    END_IF;

                8: (* Sub-step 8: Step Hexapod to Target Die Coordinates (X, Y) with <0.2um Precision *)
                    rTmp4 := (INT_TO_LREAL(iDieGridCol - 1) * rRecipeDiePitchX_um) - 120000.0;
                    rTmp5 := (INT_TO_LREAL(iDieGridRow - 1) * rRecipeDiePitchY_um) - 120000.0;
                    rCmdHexPosX_um := rTmp4 + rThermalExpCorrX_um + rAbbeCompX_um;
                    rCmdHexPosY_um := rTmp5 + rThermalExpCorrY_um + rAbbeCompY_um;
                    rCmdHexPosZ_um := -250.0; (* Approach plane 250 [um] below probe tips *)
                    rCmdHexRx_urad := -rProbeCardTiltX_um * 12.5;
                    rCmdHexRy_urad := -rProbeCardTiltY_um * 12.5;
                    IF bDieSettledInTol AND (rExecStepDwell_ms >= 20.0) THEN
                        bFirstContactDetected := FALSE;
                        iExecSubStep := 9;
                    END_IF;

                9: (* Sub-step 9: Controlled Z-Approach & Piezo dF/dt First-Contact Detection *)
                    rCmdHexPosZ_um := rCmdHexPosZ_um + (1.25 * (rDt * 1000.0)); (* 1.25 [mm/s] fine Z-approach *)
                    IF (rVotedContactForce_N >= 1.5) AND (rForceRate_Ns >= 8.0) THEN
                        bFirstContactDetected := TRUE;
                        rFirstContactZ_um := rVotedHexZ_um;
                        iExecSubStep := 10;
                    ELSIF rCmdHexPosZ_um >= 500.0 THEN
                        (* Missed touchdown safety cap -> retract and hold *)
                        iPackML_State := 11;
                    END_IF;

                10: (* Sub-step 10: Apply Calibrated Z-Overdrive & MPC Force Regulation *)
                    rCmdHexPosZ_um := rFirstContactZ_um + rRecipeOverdrive_um;
                    IF (ABS(rVotedContactForce_N - rRecipeContactForce_N) <= 1.2) AND (rExecStepDwell_ms >= 16.0) THEN
                        iExecSubStep := 11;
                    END_IF;

                11: (* Sub-step 11: Probe Scrub Dwell & Stabilization *)
                    IF rExecStepDwell_ms >= 10.0 THEN
                        bTesterSOT_Pulse := TRUE;
                        rCycleElapsed_ms := 0.0;
                        iExecSubStep := 12;
                    END_IF;

                12: (* Sub-step 12: ATE Tester Active Measurement Handshake (Wait for EOT) *)
                    rCycleElapsed_ms := rCycleElapsed_ms + (rDt * 1000.0);
                    IF rExecStepDwell_ms >= 8.0 THEN
                        bTesterSOT_Pulse := FALSE;
                    END_IF;
                    IF bTesterEOT_Pulse THEN
                        IF iTesterBinCode = 1 THEN
                            iDiesPassed := iDiesPassed + 1;
                        ELSE
                            iDiesFailed := iDiesFailed + 1;
                        END_IF;
                        iProbeCleanCounter := iProbeCleanCounter + 1;
                        iExecSubStep := 13;
                    END_IF;

                13: (* Sub-step 13: Z-Axis Controlled Separation from Bond Pads *)
                    rCmdHexPosZ_um := rFirstContactZ_um - 220.0;
                    IF (rVotedContactForce_N <= 0.25) AND (ABS(rVotedHexZ_um - rCmdHexPosZ_um) <= 3.0) THEN
                        iExecSubStep := 14;
                    END_IF;

                14: (* Sub-step 14: Periodic Optical Needle Scrub Mark Verification *)
                    IF (iCurrentDieIdx MOD 10) = 0 THEN
                        bVisionTrigger := TRUE;
                        IF bVisionResultValid AND (rExecStepDwell_ms >= 25.0) THEN
                            bVisionTrigger := FALSE;
                            IF (rVisScrubLength_um < 10.0) OR (rVisScrubLength_um > 30.0) OR (rVisPadOffset_um > 4.5) THEN
                                bNeedNeedlePolish := TRUE;
                            END_IF;
                            iExecSubStep := 15;
                        END_IF;
                    ELSE
                        iExecSubStep := 15;
                    END_IF;

                15: (* Sub-step 15: Automated Ceramic Probe Needle Polish Cycle (If Required) *)
                    IF bNeedNeedlePolish OR (iProbeCleanCounter >= 120) THEN
                        rCmdHexPosX_um := 165000.0; (* Off-chuck ceramic lapping plate *)
                        rCmdHexPosY_um := 165000.0;
                        rCmdHexPosZ_um := -40.0;
                        IF rExecStepDwell_ms >= 600.0 THEN
                            iProbeCleanCounter := 0;
                            bNeedNeedlePolish := FALSE;
                            iExecSubStep := 16;
                        END_IF;
                    ELSE
                        iExecSubStep := 16;
                    END_IF;

                16: (* Sub-step 16: Advance Die Grid Coordinates & Check Wafer Completion *)
                    IF rWaferElapsed_ms > 1.0 THEN
                        rThroughput_dies_hr := (INT_TO_LREAL(iCurrentDieIdx) * 3600000.0) / rWaferElapsed_ms;
                    END_IF;
                    IF iCurrentDieIdx >= iRecipeTotalDies THEN
                        iExecSubStep := 17; (* Proceed to Wafer Unload *)
                    ELSE
                        iCurrentDieIdx := iCurrentDieIdx + 1;
                        iDieGridCol := iDieGridCol + 1;
                        IF iDieGridCol > 22 THEN
                            iDieGridCol := 1;
                            iDieGridRow := iDieGridRow + 1;
                        END_IF;
                        iExecSubStep := 8; (* Next Die Index *)
                    END_IF;

                17: (* Sub-step 17: Move Stage to Unload Position & De-energize Vacuum Zones *)
                    rCmdHexPosX_um := -120000.0;
                    rCmdHexPosY_um := 0.0;
                    rCmdHexPosZ_um := -3500.0;
                    IF ABS(rHexEncX_um - (-120000.0)) < 5.0 THEN
                        bCmdVacZone3_Valve := FALSE;
                        bCmdVacZone2_Valve := FALSE;
                        bCmdVacZone1_Valve := FALSE;
                        bVacHoldVerified := FALSE;
                        iExecSubStep := 18;
                    END_IF;

                18: (* Sub-step 18: Positive CDA Wafer Release Blow-Off Pulse *)
                    bCmdVacBreak_BlowOff := TRUE;
                    IF rExecStepDwell_ms >= 220.0 THEN
                        bCmdVacBreak_BlowOff := FALSE;
                        iExecSubStep := 19;
                    END_IF;

                19: (* Sub-step 19: Raise Lift Pins for EFEM Robot End-Effector Pickup *)
                    bCmdLiftPinsUp := TRUE;
                    IF (NOT bWaferPresentEFEM) AND (rExecStepDwell_ms >= 400.0) THEN
                        iExecSubStep := 20;
                    END_IF;

                20: (* Sub-step 20: Lower Lift Pins & Increment Completed Wafer Counter *)
                    bCmdLiftPinsUp := FALSE;
                    iWafersCompleted := iWafersCompleted + 1;
                    iExecSubStep := 21;

                21: (* Sub-step 21: Trigger PackML Completing Transition *)
                    iPackML_State := 15; (* Transition to Completing *)

                22..24: (* Sub-steps 22..24: Reserved Diagnostic Calibration Hooks *)
                    iExecSubStep := 21;
            ELSE
                iExecSubStep := 0;
            END_CASE;
        END_IF;

    8: (* === PACKML STATE 8: STOPPING === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        rCmdHexPosZ_um := -3000.0;
        IF (ABS(rVotedHexZ_um - (-3000.0)) < 5.0) AND (rVotedContactForce_N < 0.2) THEN
            bCmdVacZone3_Valve := FALSE;
            bCmdVacZone2_Valve := FALSE;
            bCmdVacZone1_Valve := FALSE;
            iPackML_State := 1; (* Transition to Stopped *)
        END_IF;

    9: (* === PACKML STATE 9: ABORTING === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        bCmdVacBreak_BlowOff := FALSE;
        rCmdHexPosZ_um := -3500.0;
        IF rStateDwell_ms >= 150.0 THEN
            iPackML_State := 10; (* Transition to Aborted *)
        END_IF;

    10: (* === PACKML STATE 10: ABORTED === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        IF bCmdClear AND (NOT bSIF_GlobalSafeTrip) AND bEnable THEN
            iPackML_State := 0; (* Transition to Clearing *)
        END_IF;

    11: (* === PACKML STATE 11: HOLDING === *)
        bTesterSOT_Pulse := FALSE;
        rCmdHexPosZ_um := -800.0; (* Safe Z clearance while holding vacuum & temp *)
        IF ABS(rVotedHexZ_um - (-800.0)) < 3.0 THEN
            iPackML_State := 12; (* Transition to Held *)
        END_IF;

    12: (* === PACKML STATE 12: HELD === *)
        bTesterSOT_Pulse := FALSE;
        rCmdHexPosZ_um := -800.0;
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF bCmdUnhold AND (NOT bAlarmCriticalHH_LL) THEN
            iPackML_State := 13; (* Transition to Unholding *)
        END_IF;

    13: (* === PACKML STATE 13: UNHOLDING === *)
        IF bCmdStop THEN
            iPackML_State := 8;
        ELSIF rStateDwell_ms >= 200.0 THEN
            iPackML_State := 7; (* Resume Executing *)
        END_IF;

    14: (* === PACKML STATE 14: RESETTING === *)
        bWaferAlignedOK := FALSE;
        bVacHoldVerified := FALSE;
        bFirstContactDetected := FALSE;
        iExecSubStep := 0;
        IF rStateDwell_ms >= 400.0 THEN
            iPackML_State := 3; (* Transition to Idle *)
        END_IF;

    15: (* === PACKML STATE 15: COMPLETING === *)
        bTesterSOT_Pulse := FALSE;
        bVisionTrigger := FALSE;
        IF rStateDwell_ms >= 250.0 THEN
            iPackML_State := 16; (* Transition to Complete *)
        END_IF;

    16: (* === PACKML STATE 16: COMPLETE === *)
        IF bCmdReset THEN
            iPackML_State := 14; (* Transition to Resetting for Next Wafer *)
        ELSIF bCmdStop THEN
            iPackML_State := 8;
        END_IF;

ELSE
    iPackML_State := 10; (* Undefined state fallback -> Aborted *)
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS   *)
(*          AND DEBOUNCE ACROSS 24 CRITICAL WAFER PROBER & CHUCK TAGS           *)
(* ============================================================================ *)

bAlarmActiveAny := FALSE;
bAlarmCriticalHH_LL := FALSE;
iHighestAlarmPriority := 0;

(* --- ISA-18.2 ALARM BLOCK ALM01_ChuckCoreTemp: Chuck Zone-1 Core Temp [deg C] --- *)
rTmp1 := rVotedChuckCore_degC;
bALM01_ChuckCoreTemp_Shelved := bAlarmShelveThermal;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM01_ChuckCoreTemp_HH_SP THEN
    rALM01_ChuckCoreTemp_TimerHH_ms := rALM01_ChuckCoreTemp_TimerHH_ms + (rDt * 1000.0);
    IF rALM01_ChuckCoreTemp_TimerHH_ms >= rALM01_ChuckCoreTemp_Debounce_ms THEN
        bALM01_ChuckCoreTemp_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM01_ChuckCoreTemp_HH_SP - rALM01_ChuckCoreTemp_Deadband) THEN
    rALM01_ChuckCoreTemp_TimerHH_ms := 0.0;
    bALM01_ChuckCoreTemp_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM01_ChuckCoreTemp_H_SP THEN
    rALM01_ChuckCoreTemp_TimerH_ms := rALM01_ChuckCoreTemp_TimerH_ms + (rDt * 1000.0);
    IF rALM01_ChuckCoreTemp_TimerH_ms >= rALM01_ChuckCoreTemp_Debounce_ms THEN
        bALM01_ChuckCoreTemp_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM01_ChuckCoreTemp_H_SP - rALM01_ChuckCoreTemp_Deadband) THEN
    rALM01_ChuckCoreTemp_TimerH_ms := 0.0;
    bALM01_ChuckCoreTemp_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM01_ChuckCoreTemp_L_SP THEN
    rALM01_ChuckCoreTemp_TimerL_ms := rALM01_ChuckCoreTemp_TimerL_ms + (rDt * 1000.0);
    IF rALM01_ChuckCoreTemp_TimerL_ms >= rALM01_ChuckCoreTemp_Debounce_ms THEN
        bALM01_ChuckCoreTemp_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM01_ChuckCoreTemp_L_SP + rALM01_ChuckCoreTemp_Deadband) THEN
    rALM01_ChuckCoreTemp_TimerL_ms := 0.0;
    bALM01_ChuckCoreTemp_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM01_ChuckCoreTemp_LL_SP THEN
    rALM01_ChuckCoreTemp_TimerLL_ms := rALM01_ChuckCoreTemp_TimerLL_ms + (rDt * 1000.0);
    IF rALM01_ChuckCoreTemp_TimerLL_ms >= rALM01_ChuckCoreTemp_Debounce_ms THEN
        bALM01_ChuckCoreTemp_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM01_ChuckCoreTemp_LL_SP + rALM01_ChuckCoreTemp_Deadband) THEN
    rALM01_ChuckCoreTemp_TimerLL_ms := 0.0;
    bALM01_ChuckCoreTemp_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM01_ChuckCoreTemp_Shelved THEN
    iALM01_ChuckCoreTemp_ISAState := 4; (* Shelved *)
ELSE
    IF bALM01_ChuckCoreTemp_ActHH OR bALM01_ChuckCoreTemp_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM01_ChuckCoreTemp_Acked := TRUE; ELSE bALM01_ChuckCoreTemp_Acked := FALSE; END_IF;
        IF bALM01_ChuckCoreTemp_Acked THEN iALM01_ChuckCoreTemp_ISAState := 2; ELSE iALM01_ChuckCoreTemp_ISAState := 1; END_IF;
    ELSIF bALM01_ChuckCoreTemp_ActH OR bALM01_ChuckCoreTemp_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM01_ChuckCoreTemp_Acked := TRUE; END_IF;
        IF bALM01_ChuckCoreTemp_Acked THEN iALM01_ChuckCoreTemp_ISAState := 2; ELSE iALM01_ChuckCoreTemp_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM01_ChuckCoreTemp_Acked := TRUE; END_IF;
        IF bALM01_ChuckCoreTemp_Acked THEN
            iALM01_ChuckCoreTemp_ISAState := 0; (* Normal *)
        ELSE
            iALM01_ChuckCoreTemp_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM02_ChuckMidTemp: Chuck Zone-2 Mid Temp [deg C] --- *)
rTmp1 := rChuckTempMid_degC;
bALM02_ChuckMidTemp_Shelved := bAlarmShelveThermal;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM02_ChuckMidTemp_HH_SP THEN
    rALM02_ChuckMidTemp_TimerHH_ms := rALM02_ChuckMidTemp_TimerHH_ms + (rDt * 1000.0);
    IF rALM02_ChuckMidTemp_TimerHH_ms >= rALM02_ChuckMidTemp_Debounce_ms THEN
        bALM02_ChuckMidTemp_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM02_ChuckMidTemp_HH_SP - rALM02_ChuckMidTemp_Deadband) THEN
    rALM02_ChuckMidTemp_TimerHH_ms := 0.0;
    bALM02_ChuckMidTemp_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM02_ChuckMidTemp_H_SP THEN
    rALM02_ChuckMidTemp_TimerH_ms := rALM02_ChuckMidTemp_TimerH_ms + (rDt * 1000.0);
    IF rALM02_ChuckMidTemp_TimerH_ms >= rALM02_ChuckMidTemp_Debounce_ms THEN
        bALM02_ChuckMidTemp_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM02_ChuckMidTemp_H_SP - rALM02_ChuckMidTemp_Deadband) THEN
    rALM02_ChuckMidTemp_TimerH_ms := 0.0;
    bALM02_ChuckMidTemp_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM02_ChuckMidTemp_L_SP THEN
    rALM02_ChuckMidTemp_TimerL_ms := rALM02_ChuckMidTemp_TimerL_ms + (rDt * 1000.0);
    IF rALM02_ChuckMidTemp_TimerL_ms >= rALM02_ChuckMidTemp_Debounce_ms THEN
        bALM02_ChuckMidTemp_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM02_ChuckMidTemp_L_SP + rALM02_ChuckMidTemp_Deadband) THEN
    rALM02_ChuckMidTemp_TimerL_ms := 0.0;
    bALM02_ChuckMidTemp_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM02_ChuckMidTemp_LL_SP THEN
    rALM02_ChuckMidTemp_TimerLL_ms := rALM02_ChuckMidTemp_TimerLL_ms + (rDt * 1000.0);
    IF rALM02_ChuckMidTemp_TimerLL_ms >= rALM02_ChuckMidTemp_Debounce_ms THEN
        bALM02_ChuckMidTemp_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM02_ChuckMidTemp_LL_SP + rALM02_ChuckMidTemp_Deadband) THEN
    rALM02_ChuckMidTemp_TimerLL_ms := 0.0;
    bALM02_ChuckMidTemp_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM02_ChuckMidTemp_Shelved THEN
    iALM02_ChuckMidTemp_ISAState := 4; (* Shelved *)
ELSE
    IF bALM02_ChuckMidTemp_ActHH OR bALM02_ChuckMidTemp_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM02_ChuckMidTemp_Acked := TRUE; ELSE bALM02_ChuckMidTemp_Acked := FALSE; END_IF;
        IF bALM02_ChuckMidTemp_Acked THEN iALM02_ChuckMidTemp_ISAState := 2; ELSE iALM02_ChuckMidTemp_ISAState := 1; END_IF;
    ELSIF bALM02_ChuckMidTemp_ActH OR bALM02_ChuckMidTemp_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM02_ChuckMidTemp_Acked := TRUE; END_IF;
        IF bALM02_ChuckMidTemp_Acked THEN iALM02_ChuckMidTemp_ISAState := 2; ELSE iALM02_ChuckMidTemp_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM02_ChuckMidTemp_Acked := TRUE; END_IF;
        IF bALM02_ChuckMidTemp_Acked THEN
            iALM02_ChuckMidTemp_ISAState := 0; (* Normal *)
        ELSE
            iALM02_ChuckMidTemp_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM03_ChuckEdgeTemp: Chuck Zone-3 Edge Temp [deg C] --- *)
rTmp1 := rVotedChuckEdge_degC;
bALM03_ChuckEdgeTemp_Shelved := bAlarmShelveThermal;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM03_ChuckEdgeTemp_HH_SP THEN
    rALM03_ChuckEdgeTemp_TimerHH_ms := rALM03_ChuckEdgeTemp_TimerHH_ms + (rDt * 1000.0);
    IF rALM03_ChuckEdgeTemp_TimerHH_ms >= rALM03_ChuckEdgeTemp_Debounce_ms THEN
        bALM03_ChuckEdgeTemp_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM03_ChuckEdgeTemp_HH_SP - rALM03_ChuckEdgeTemp_Deadband) THEN
    rALM03_ChuckEdgeTemp_TimerHH_ms := 0.0;
    bALM03_ChuckEdgeTemp_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM03_ChuckEdgeTemp_H_SP THEN
    rALM03_ChuckEdgeTemp_TimerH_ms := rALM03_ChuckEdgeTemp_TimerH_ms + (rDt * 1000.0);
    IF rALM03_ChuckEdgeTemp_TimerH_ms >= rALM03_ChuckEdgeTemp_Debounce_ms THEN
        bALM03_ChuckEdgeTemp_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM03_ChuckEdgeTemp_H_SP - rALM03_ChuckEdgeTemp_Deadband) THEN
    rALM03_ChuckEdgeTemp_TimerH_ms := 0.0;
    bALM03_ChuckEdgeTemp_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM03_ChuckEdgeTemp_L_SP THEN
    rALM03_ChuckEdgeTemp_TimerL_ms := rALM03_ChuckEdgeTemp_TimerL_ms + (rDt * 1000.0);
    IF rALM03_ChuckEdgeTemp_TimerL_ms >= rALM03_ChuckEdgeTemp_Debounce_ms THEN
        bALM03_ChuckEdgeTemp_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM03_ChuckEdgeTemp_L_SP + rALM03_ChuckEdgeTemp_Deadband) THEN
    rALM03_ChuckEdgeTemp_TimerL_ms := 0.0;
    bALM03_ChuckEdgeTemp_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM03_ChuckEdgeTemp_LL_SP THEN
    rALM03_ChuckEdgeTemp_TimerLL_ms := rALM03_ChuckEdgeTemp_TimerLL_ms + (rDt * 1000.0);
    IF rALM03_ChuckEdgeTemp_TimerLL_ms >= rALM03_ChuckEdgeTemp_Debounce_ms THEN
        bALM03_ChuckEdgeTemp_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM03_ChuckEdgeTemp_LL_SP + rALM03_ChuckEdgeTemp_Deadband) THEN
    rALM03_ChuckEdgeTemp_TimerLL_ms := 0.0;
    bALM03_ChuckEdgeTemp_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM03_ChuckEdgeTemp_Shelved THEN
    iALM03_ChuckEdgeTemp_ISAState := 4; (* Shelved *)
ELSE
    IF bALM03_ChuckEdgeTemp_ActHH OR bALM03_ChuckEdgeTemp_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM03_ChuckEdgeTemp_Acked := TRUE; ELSE bALM03_ChuckEdgeTemp_Acked := FALSE; END_IF;
        IF bALM03_ChuckEdgeTemp_Acked THEN iALM03_ChuckEdgeTemp_ISAState := 2; ELSE iALM03_ChuckEdgeTemp_ISAState := 1; END_IF;
    ELSIF bALM03_ChuckEdgeTemp_ActH OR bALM03_ChuckEdgeTemp_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM03_ChuckEdgeTemp_Acked := TRUE; END_IF;
        IF bALM03_ChuckEdgeTemp_Acked THEN iALM03_ChuckEdgeTemp_ISAState := 2; ELSE iALM03_ChuckEdgeTemp_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM03_ChuckEdgeTemp_Acked := TRUE; END_IF;
        IF bALM03_ChuckEdgeTemp_Acked THEN
            iALM03_ChuckEdgeTemp_ISAState := 0; (* Normal *)
        ELSE
            iALM03_ChuckEdgeTemp_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM04_ThermalGrad: Chuck Radial Delta-T [deg C] --- *)
rTmp1 := (rVotedChuckCore_degC - rVotedChuckEdge_degC);
bALM04_ThermalGrad_Shelved := bAlarmShelveThermal;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM04_ThermalGrad_HH_SP THEN
    rALM04_ThermalGrad_TimerHH_ms := rALM04_ThermalGrad_TimerHH_ms + (rDt * 1000.0);
    IF rALM04_ThermalGrad_TimerHH_ms >= rALM04_ThermalGrad_Debounce_ms THEN
        bALM04_ThermalGrad_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM04_ThermalGrad_HH_SP - rALM04_ThermalGrad_Deadband) THEN
    rALM04_ThermalGrad_TimerHH_ms := 0.0;
    bALM04_ThermalGrad_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM04_ThermalGrad_H_SP THEN
    rALM04_ThermalGrad_TimerH_ms := rALM04_ThermalGrad_TimerH_ms + (rDt * 1000.0);
    IF rALM04_ThermalGrad_TimerH_ms >= rALM04_ThermalGrad_Debounce_ms THEN
        bALM04_ThermalGrad_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM04_ThermalGrad_H_SP - rALM04_ThermalGrad_Deadband) THEN
    rALM04_ThermalGrad_TimerH_ms := 0.0;
    bALM04_ThermalGrad_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM04_ThermalGrad_L_SP THEN
    rALM04_ThermalGrad_TimerL_ms := rALM04_ThermalGrad_TimerL_ms + (rDt * 1000.0);
    IF rALM04_ThermalGrad_TimerL_ms >= rALM04_ThermalGrad_Debounce_ms THEN
        bALM04_ThermalGrad_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM04_ThermalGrad_L_SP + rALM04_ThermalGrad_Deadband) THEN
    rALM04_ThermalGrad_TimerL_ms := 0.0;
    bALM04_ThermalGrad_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM04_ThermalGrad_LL_SP THEN
    rALM04_ThermalGrad_TimerLL_ms := rALM04_ThermalGrad_TimerLL_ms + (rDt * 1000.0);
    IF rALM04_ThermalGrad_TimerLL_ms >= rALM04_ThermalGrad_Debounce_ms THEN
        bALM04_ThermalGrad_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM04_ThermalGrad_LL_SP + rALM04_ThermalGrad_Deadband) THEN
    rALM04_ThermalGrad_TimerLL_ms := 0.0;
    bALM04_ThermalGrad_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM04_ThermalGrad_Shelved THEN
    iALM04_ThermalGrad_ISAState := 4; (* Shelved *)
ELSE
    IF bALM04_ThermalGrad_ActHH OR bALM04_ThermalGrad_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM04_ThermalGrad_Acked := TRUE; ELSE bALM04_ThermalGrad_Acked := FALSE; END_IF;
        IF bALM04_ThermalGrad_Acked THEN iALM04_ThermalGrad_ISAState := 2; ELSE iALM04_ThermalGrad_ISAState := 1; END_IF;
    ELSIF bALM04_ThermalGrad_ActH OR bALM04_ThermalGrad_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM04_ThermalGrad_Acked := TRUE; END_IF;
        IF bALM04_ThermalGrad_Acked THEN iALM04_ThermalGrad_ISAState := 2; ELSE iALM04_ThermalGrad_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM04_ThermalGrad_Acked := TRUE; END_IF;
        IF bALM04_ThermalGrad_Acked THEN
            iALM04_ThermalGrad_ISAState := 0; (* Normal *)
        ELSE
            iALM04_ThermalGrad_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM05_CoolantSupplyT: Chiller Coolant Supply Temp [deg C] --- *)
rTmp1 := rCoolantSupplyTemp_degC;
bALM05_CoolantSupplyT_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM05_CoolantSupplyT_HH_SP THEN
    rALM05_CoolantSupplyT_TimerHH_ms := rALM05_CoolantSupplyT_TimerHH_ms + (rDt * 1000.0);
    IF rALM05_CoolantSupplyT_TimerHH_ms >= rALM05_CoolantSupplyT_Debounce_ms THEN
        bALM05_CoolantSupplyT_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM05_CoolantSupplyT_HH_SP - rALM05_CoolantSupplyT_Deadband) THEN
    rALM05_CoolantSupplyT_TimerHH_ms := 0.0;
    bALM05_CoolantSupplyT_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM05_CoolantSupplyT_H_SP THEN
    rALM05_CoolantSupplyT_TimerH_ms := rALM05_CoolantSupplyT_TimerH_ms + (rDt * 1000.0);
    IF rALM05_CoolantSupplyT_TimerH_ms >= rALM05_CoolantSupplyT_Debounce_ms THEN
        bALM05_CoolantSupplyT_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM05_CoolantSupplyT_H_SP - rALM05_CoolantSupplyT_Deadband) THEN
    rALM05_CoolantSupplyT_TimerH_ms := 0.0;
    bALM05_CoolantSupplyT_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM05_CoolantSupplyT_L_SP THEN
    rALM05_CoolantSupplyT_TimerL_ms := rALM05_CoolantSupplyT_TimerL_ms + (rDt * 1000.0);
    IF rALM05_CoolantSupplyT_TimerL_ms >= rALM05_CoolantSupplyT_Debounce_ms THEN
        bALM05_CoolantSupplyT_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM05_CoolantSupplyT_L_SP + rALM05_CoolantSupplyT_Deadband) THEN
    rALM05_CoolantSupplyT_TimerL_ms := 0.0;
    bALM05_CoolantSupplyT_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM05_CoolantSupplyT_LL_SP THEN
    rALM05_CoolantSupplyT_TimerLL_ms := rALM05_CoolantSupplyT_TimerLL_ms + (rDt * 1000.0);
    IF rALM05_CoolantSupplyT_TimerLL_ms >= rALM05_CoolantSupplyT_Debounce_ms THEN
        bALM05_CoolantSupplyT_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM05_CoolantSupplyT_LL_SP + rALM05_CoolantSupplyT_Deadband) THEN
    rALM05_CoolantSupplyT_TimerLL_ms := 0.0;
    bALM05_CoolantSupplyT_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM05_CoolantSupplyT_Shelved THEN
    iALM05_CoolantSupplyT_ISAState := 4; (* Shelved *)
ELSE
    IF bALM05_CoolantSupplyT_ActHH OR bALM05_CoolantSupplyT_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM05_CoolantSupplyT_Acked := TRUE; ELSE bALM05_CoolantSupplyT_Acked := FALSE; END_IF;
        IF bALM05_CoolantSupplyT_Acked THEN iALM05_CoolantSupplyT_ISAState := 2; ELSE iALM05_CoolantSupplyT_ISAState := 1; END_IF;
    ELSIF bALM05_CoolantSupplyT_ActH OR bALM05_CoolantSupplyT_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM05_CoolantSupplyT_Acked := TRUE; END_IF;
        IF bALM05_CoolantSupplyT_Acked THEN iALM05_CoolantSupplyT_ISAState := 2; ELSE iALM05_CoolantSupplyT_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM05_CoolantSupplyT_Acked := TRUE; END_IF;
        IF bALM05_CoolantSupplyT_Acked THEN
            iALM05_CoolantSupplyT_ISAState := 0; (* Normal *)
        ELSE
            iALM05_CoolantSupplyT_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM06_CoolantReturnT: Chiller Coolant Return Temp [deg C] --- *)
rTmp1 := rCoolantReturnTemp_degC;
bALM06_CoolantReturnT_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM06_CoolantReturnT_HH_SP THEN
    rALM06_CoolantReturnT_TimerHH_ms := rALM06_CoolantReturnT_TimerHH_ms + (rDt * 1000.0);
    IF rALM06_CoolantReturnT_TimerHH_ms >= rALM06_CoolantReturnT_Debounce_ms THEN
        bALM06_CoolantReturnT_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM06_CoolantReturnT_HH_SP - rALM06_CoolantReturnT_Deadband) THEN
    rALM06_CoolantReturnT_TimerHH_ms := 0.0;
    bALM06_CoolantReturnT_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM06_CoolantReturnT_H_SP THEN
    rALM06_CoolantReturnT_TimerH_ms := rALM06_CoolantReturnT_TimerH_ms + (rDt * 1000.0);
    IF rALM06_CoolantReturnT_TimerH_ms >= rALM06_CoolantReturnT_Debounce_ms THEN
        bALM06_CoolantReturnT_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM06_CoolantReturnT_H_SP - rALM06_CoolantReturnT_Deadband) THEN
    rALM06_CoolantReturnT_TimerH_ms := 0.0;
    bALM06_CoolantReturnT_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM06_CoolantReturnT_L_SP THEN
    rALM06_CoolantReturnT_TimerL_ms := rALM06_CoolantReturnT_TimerL_ms + (rDt * 1000.0);
    IF rALM06_CoolantReturnT_TimerL_ms >= rALM06_CoolantReturnT_Debounce_ms THEN
        bALM06_CoolantReturnT_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM06_CoolantReturnT_L_SP + rALM06_CoolantReturnT_Deadband) THEN
    rALM06_CoolantReturnT_TimerL_ms := 0.0;
    bALM06_CoolantReturnT_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM06_CoolantReturnT_LL_SP THEN
    rALM06_CoolantReturnT_TimerLL_ms := rALM06_CoolantReturnT_TimerLL_ms + (rDt * 1000.0);
    IF rALM06_CoolantReturnT_TimerLL_ms >= rALM06_CoolantReturnT_Debounce_ms THEN
        bALM06_CoolantReturnT_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM06_CoolantReturnT_LL_SP + rALM06_CoolantReturnT_Deadband) THEN
    rALM06_CoolantReturnT_TimerLL_ms := 0.0;
    bALM06_CoolantReturnT_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM06_CoolantReturnT_Shelved THEN
    iALM06_CoolantReturnT_ISAState := 4; (* Shelved *)
ELSE
    IF bALM06_CoolantReturnT_ActHH OR bALM06_CoolantReturnT_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM06_CoolantReturnT_Acked := TRUE; ELSE bALM06_CoolantReturnT_Acked := FALSE; END_IF;
        IF bALM06_CoolantReturnT_Acked THEN iALM06_CoolantReturnT_ISAState := 2; ELSE iALM06_CoolantReturnT_ISAState := 1; END_IF;
    ELSIF bALM06_CoolantReturnT_ActH OR bALM06_CoolantReturnT_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM06_CoolantReturnT_Acked := TRUE; END_IF;
        IF bALM06_CoolantReturnT_Acked THEN iALM06_CoolantReturnT_ISAState := 2; ELSE iALM06_CoolantReturnT_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM06_CoolantReturnT_Acked := TRUE; END_IF;
        IF bALM06_CoolantReturnT_Acked THEN
            iALM06_CoolantReturnT_ISAState := 0; (* Normal *)
        ELSE
            iALM06_CoolantReturnT_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM07_CoolantFlow: Chiller Coolant Flow [L/min] --- *)
rTmp1 := rCoolantFlow_Lmin;
bALM07_CoolantFlow_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM07_CoolantFlow_HH_SP THEN
    rALM07_CoolantFlow_TimerHH_ms := rALM07_CoolantFlow_TimerHH_ms + (rDt * 1000.0);
    IF rALM07_CoolantFlow_TimerHH_ms >= rALM07_CoolantFlow_Debounce_ms THEN
        bALM07_CoolantFlow_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM07_CoolantFlow_HH_SP - rALM07_CoolantFlow_Deadband) THEN
    rALM07_CoolantFlow_TimerHH_ms := 0.0;
    bALM07_CoolantFlow_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM07_CoolantFlow_H_SP THEN
    rALM07_CoolantFlow_TimerH_ms := rALM07_CoolantFlow_TimerH_ms + (rDt * 1000.0);
    IF rALM07_CoolantFlow_TimerH_ms >= rALM07_CoolantFlow_Debounce_ms THEN
        bALM07_CoolantFlow_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM07_CoolantFlow_H_SP - rALM07_CoolantFlow_Deadband) THEN
    rALM07_CoolantFlow_TimerH_ms := 0.0;
    bALM07_CoolantFlow_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM07_CoolantFlow_L_SP THEN
    rALM07_CoolantFlow_TimerL_ms := rALM07_CoolantFlow_TimerL_ms + (rDt * 1000.0);
    IF rALM07_CoolantFlow_TimerL_ms >= rALM07_CoolantFlow_Debounce_ms THEN
        bALM07_CoolantFlow_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM07_CoolantFlow_L_SP + rALM07_CoolantFlow_Deadband) THEN
    rALM07_CoolantFlow_TimerL_ms := 0.0;
    bALM07_CoolantFlow_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM07_CoolantFlow_LL_SP THEN
    rALM07_CoolantFlow_TimerLL_ms := rALM07_CoolantFlow_TimerLL_ms + (rDt * 1000.0);
    IF rALM07_CoolantFlow_TimerLL_ms >= rALM07_CoolantFlow_Debounce_ms THEN
        bALM07_CoolantFlow_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM07_CoolantFlow_LL_SP + rALM07_CoolantFlow_Deadband) THEN
    rALM07_CoolantFlow_TimerLL_ms := 0.0;
    bALM07_CoolantFlow_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM07_CoolantFlow_Shelved THEN
    iALM07_CoolantFlow_ISAState := 4; (* Shelved *)
ELSE
    IF bALM07_CoolantFlow_ActHH OR bALM07_CoolantFlow_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM07_CoolantFlow_Acked := TRUE; ELSE bALM07_CoolantFlow_Acked := FALSE; END_IF;
        IF bALM07_CoolantFlow_Acked THEN iALM07_CoolantFlow_ISAState := 2; ELSE iALM07_CoolantFlow_ISAState := 1; END_IF;
    ELSIF bALM07_CoolantFlow_ActH OR bALM07_CoolantFlow_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM07_CoolantFlow_Acked := TRUE; END_IF;
        IF bALM07_CoolantFlow_Acked THEN iALM07_CoolantFlow_ISAState := 2; ELSE iALM07_CoolantFlow_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM07_CoolantFlow_Acked := TRUE; END_IF;
        IF bALM07_CoolantFlow_Acked THEN
            iALM07_CoolantFlow_ISAState := 0; (* Normal *)
        ELSE
            iALM07_CoolantFlow_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM08_CoolantPress: Chiller Manifold Pressure [bar] --- *)
rTmp1 := rCoolantPress_bar;
bALM08_CoolantPress_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM08_CoolantPress_HH_SP THEN
    rALM08_CoolantPress_TimerHH_ms := rALM08_CoolantPress_TimerHH_ms + (rDt * 1000.0);
    IF rALM08_CoolantPress_TimerHH_ms >= rALM08_CoolantPress_Debounce_ms THEN
        bALM08_CoolantPress_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM08_CoolantPress_HH_SP - rALM08_CoolantPress_Deadband) THEN
    rALM08_CoolantPress_TimerHH_ms := 0.0;
    bALM08_CoolantPress_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM08_CoolantPress_H_SP THEN
    rALM08_CoolantPress_TimerH_ms := rALM08_CoolantPress_TimerH_ms + (rDt * 1000.0);
    IF rALM08_CoolantPress_TimerH_ms >= rALM08_CoolantPress_Debounce_ms THEN
        bALM08_CoolantPress_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM08_CoolantPress_H_SP - rALM08_CoolantPress_Deadband) THEN
    rALM08_CoolantPress_TimerH_ms := 0.0;
    bALM08_CoolantPress_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM08_CoolantPress_L_SP THEN
    rALM08_CoolantPress_TimerL_ms := rALM08_CoolantPress_TimerL_ms + (rDt * 1000.0);
    IF rALM08_CoolantPress_TimerL_ms >= rALM08_CoolantPress_Debounce_ms THEN
        bALM08_CoolantPress_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM08_CoolantPress_L_SP + rALM08_CoolantPress_Deadband) THEN
    rALM08_CoolantPress_TimerL_ms := 0.0;
    bALM08_CoolantPress_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM08_CoolantPress_LL_SP THEN
    rALM08_CoolantPress_TimerLL_ms := rALM08_CoolantPress_TimerLL_ms + (rDt * 1000.0);
    IF rALM08_CoolantPress_TimerLL_ms >= rALM08_CoolantPress_Debounce_ms THEN
        bALM08_CoolantPress_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM08_CoolantPress_LL_SP + rALM08_CoolantPress_Deadband) THEN
    rALM08_CoolantPress_TimerLL_ms := 0.0;
    bALM08_CoolantPress_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM08_CoolantPress_Shelved THEN
    iALM08_CoolantPress_ISAState := 4; (* Shelved *)
ELSE
    IF bALM08_CoolantPress_ActHH OR bALM08_CoolantPress_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM08_CoolantPress_Acked := TRUE; ELSE bALM08_CoolantPress_Acked := FALSE; END_IF;
        IF bALM08_CoolantPress_Acked THEN iALM08_CoolantPress_ISAState := 2; ELSE iALM08_CoolantPress_ISAState := 1; END_IF;
    ELSIF bALM08_CoolantPress_ActH OR bALM08_CoolantPress_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM08_CoolantPress_Acked := TRUE; END_IF;
        IF bALM08_CoolantPress_Acked THEN iALM08_CoolantPress_ISAState := 2; ELSE iALM08_CoolantPress_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM08_CoolantPress_Acked := TRUE; END_IF;
        IF bALM08_CoolantPress_Acked THEN
            iALM08_CoolantPress_ISAState := 0; (* Normal *)
        ELSE
            iALM08_CoolantPress_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM09_PiezoForce: Piezo Z-Overdrive Contact Force [N] --- *)
rTmp1 := rVotedContactForce_N;
bALM09_PiezoForce_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM09_PiezoForce_HH_SP THEN
    rALM09_PiezoForce_TimerHH_ms := rALM09_PiezoForce_TimerHH_ms + (rDt * 1000.0);
    IF rALM09_PiezoForce_TimerHH_ms >= rALM09_PiezoForce_Debounce_ms THEN
        bALM09_PiezoForce_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM09_PiezoForce_HH_SP - rALM09_PiezoForce_Deadband) THEN
    rALM09_PiezoForce_TimerHH_ms := 0.0;
    bALM09_PiezoForce_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM09_PiezoForce_H_SP THEN
    rALM09_PiezoForce_TimerH_ms := rALM09_PiezoForce_TimerH_ms + (rDt * 1000.0);
    IF rALM09_PiezoForce_TimerH_ms >= rALM09_PiezoForce_Debounce_ms THEN
        bALM09_PiezoForce_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM09_PiezoForce_H_SP - rALM09_PiezoForce_Deadband) THEN
    rALM09_PiezoForce_TimerH_ms := 0.0;
    bALM09_PiezoForce_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM09_PiezoForce_L_SP THEN
    rALM09_PiezoForce_TimerL_ms := rALM09_PiezoForce_TimerL_ms + (rDt * 1000.0);
    IF rALM09_PiezoForce_TimerL_ms >= rALM09_PiezoForce_Debounce_ms THEN
        bALM09_PiezoForce_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM09_PiezoForce_L_SP + rALM09_PiezoForce_Deadband) THEN
    rALM09_PiezoForce_TimerL_ms := 0.0;
    bALM09_PiezoForce_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM09_PiezoForce_LL_SP THEN
    rALM09_PiezoForce_TimerLL_ms := rALM09_PiezoForce_TimerLL_ms + (rDt * 1000.0);
    IF rALM09_PiezoForce_TimerLL_ms >= rALM09_PiezoForce_Debounce_ms THEN
        bALM09_PiezoForce_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM09_PiezoForce_LL_SP + rALM09_PiezoForce_Deadband) THEN
    rALM09_PiezoForce_TimerLL_ms := 0.0;
    bALM09_PiezoForce_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM09_PiezoForce_Shelved THEN
    iALM09_PiezoForce_ISAState := 4; (* Shelved *)
ELSE
    IF bALM09_PiezoForce_ActHH OR bALM09_PiezoForce_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM09_PiezoForce_Acked := TRUE; ELSE bALM09_PiezoForce_Acked := FALSE; END_IF;
        IF bALM09_PiezoForce_Acked THEN iALM09_PiezoForce_ISAState := 2; ELSE iALM09_PiezoForce_ISAState := 1; END_IF;
    ELSIF bALM09_PiezoForce_ActH OR bALM09_PiezoForce_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM09_PiezoForce_Acked := TRUE; END_IF;
        IF bALM09_PiezoForce_Acked THEN iALM09_PiezoForce_ISAState := 2; ELSE iALM09_PiezoForce_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM09_PiezoForce_Acked := TRUE; END_IF;
        IF bALM09_PiezoForce_Acked THEN
            iALM09_PiezoForce_ISAState := 0; (* Normal *)
        ELSE
            iALM09_PiezoForce_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM10_HexErrX: Hexapod X Tracking Error [um] --- *)
rTmp1 := (rTargetX_um - rHexEncX_um);
bALM10_HexErrX_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM10_HexErrX_HH_SP THEN
    rALM10_HexErrX_TimerHH_ms := rALM10_HexErrX_TimerHH_ms + (rDt * 1000.0);
    IF rALM10_HexErrX_TimerHH_ms >= rALM10_HexErrX_Debounce_ms THEN
        bALM10_HexErrX_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM10_HexErrX_HH_SP - rALM10_HexErrX_Deadband) THEN
    rALM10_HexErrX_TimerHH_ms := 0.0;
    bALM10_HexErrX_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM10_HexErrX_H_SP THEN
    rALM10_HexErrX_TimerH_ms := rALM10_HexErrX_TimerH_ms + (rDt * 1000.0);
    IF rALM10_HexErrX_TimerH_ms >= rALM10_HexErrX_Debounce_ms THEN
        bALM10_HexErrX_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM10_HexErrX_H_SP - rALM10_HexErrX_Deadband) THEN
    rALM10_HexErrX_TimerH_ms := 0.0;
    bALM10_HexErrX_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM10_HexErrX_L_SP THEN
    rALM10_HexErrX_TimerL_ms := rALM10_HexErrX_TimerL_ms + (rDt * 1000.0);
    IF rALM10_HexErrX_TimerL_ms >= rALM10_HexErrX_Debounce_ms THEN
        bALM10_HexErrX_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM10_HexErrX_L_SP + rALM10_HexErrX_Deadband) THEN
    rALM10_HexErrX_TimerL_ms := 0.0;
    bALM10_HexErrX_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM10_HexErrX_LL_SP THEN
    rALM10_HexErrX_TimerLL_ms := rALM10_HexErrX_TimerLL_ms + (rDt * 1000.0);
    IF rALM10_HexErrX_TimerLL_ms >= rALM10_HexErrX_Debounce_ms THEN
        bALM10_HexErrX_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM10_HexErrX_LL_SP + rALM10_HexErrX_Deadband) THEN
    rALM10_HexErrX_TimerLL_ms := 0.0;
    bALM10_HexErrX_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM10_HexErrX_Shelved THEN
    iALM10_HexErrX_ISAState := 4; (* Shelved *)
ELSE
    IF bALM10_HexErrX_ActHH OR bALM10_HexErrX_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM10_HexErrX_Acked := TRUE; ELSE bALM10_HexErrX_Acked := FALSE; END_IF;
        IF bALM10_HexErrX_Acked THEN iALM10_HexErrX_ISAState := 2; ELSE iALM10_HexErrX_ISAState := 1; END_IF;
    ELSIF bALM10_HexErrX_ActH OR bALM10_HexErrX_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM10_HexErrX_Acked := TRUE; END_IF;
        IF bALM10_HexErrX_Acked THEN iALM10_HexErrX_ISAState := 2; ELSE iALM10_HexErrX_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM10_HexErrX_Acked := TRUE; END_IF;
        IF bALM10_HexErrX_Acked THEN
            iALM10_HexErrX_ISAState := 0; (* Normal *)
        ELSE
            iALM10_HexErrX_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM11_HexErrY: Hexapod Y Tracking Error [um] --- *)
rTmp1 := (rTargetY_um - rHexEncY_um);
bALM11_HexErrY_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM11_HexErrY_HH_SP THEN
    rALM11_HexErrY_TimerHH_ms := rALM11_HexErrY_TimerHH_ms + (rDt * 1000.0);
    IF rALM11_HexErrY_TimerHH_ms >= rALM11_HexErrY_Debounce_ms THEN
        bALM11_HexErrY_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM11_HexErrY_HH_SP - rALM11_HexErrY_Deadband) THEN
    rALM11_HexErrY_TimerHH_ms := 0.0;
    bALM11_HexErrY_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM11_HexErrY_H_SP THEN
    rALM11_HexErrY_TimerH_ms := rALM11_HexErrY_TimerH_ms + (rDt * 1000.0);
    IF rALM11_HexErrY_TimerH_ms >= rALM11_HexErrY_Debounce_ms THEN
        bALM11_HexErrY_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM11_HexErrY_H_SP - rALM11_HexErrY_Deadband) THEN
    rALM11_HexErrY_TimerH_ms := 0.0;
    bALM11_HexErrY_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM11_HexErrY_L_SP THEN
    rALM11_HexErrY_TimerL_ms := rALM11_HexErrY_TimerL_ms + (rDt * 1000.0);
    IF rALM11_HexErrY_TimerL_ms >= rALM11_HexErrY_Debounce_ms THEN
        bALM11_HexErrY_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM11_HexErrY_L_SP + rALM11_HexErrY_Deadband) THEN
    rALM11_HexErrY_TimerL_ms := 0.0;
    bALM11_HexErrY_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM11_HexErrY_LL_SP THEN
    rALM11_HexErrY_TimerLL_ms := rALM11_HexErrY_TimerLL_ms + (rDt * 1000.0);
    IF rALM11_HexErrY_TimerLL_ms >= rALM11_HexErrY_Debounce_ms THEN
        bALM11_HexErrY_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM11_HexErrY_LL_SP + rALM11_HexErrY_Deadband) THEN
    rALM11_HexErrY_TimerLL_ms := 0.0;
    bALM11_HexErrY_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM11_HexErrY_Shelved THEN
    iALM11_HexErrY_ISAState := 4; (* Shelved *)
ELSE
    IF bALM11_HexErrY_ActHH OR bALM11_HexErrY_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM11_HexErrY_Acked := TRUE; ELSE bALM11_HexErrY_Acked := FALSE; END_IF;
        IF bALM11_HexErrY_Acked THEN iALM11_HexErrY_ISAState := 2; ELSE iALM11_HexErrY_ISAState := 1; END_IF;
    ELSIF bALM11_HexErrY_ActH OR bALM11_HexErrY_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM11_HexErrY_Acked := TRUE; END_IF;
        IF bALM11_HexErrY_Acked THEN iALM11_HexErrY_ISAState := 2; ELSE iALM11_HexErrY_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM11_HexErrY_Acked := TRUE; END_IF;
        IF bALM11_HexErrY_Acked THEN
            iALM11_HexErrY_ISAState := 0; (* Normal *)
        ELSE
            iALM11_HexErrY_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM12_HexErrZ: Hexapod Z Tracking Error [um] --- *)
rTmp1 := (rCmdHexPosZ_um - rVotedHexZ_um);
bALM12_HexErrZ_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM12_HexErrZ_HH_SP THEN
    rALM12_HexErrZ_TimerHH_ms := rALM12_HexErrZ_TimerHH_ms + (rDt * 1000.0);
    IF rALM12_HexErrZ_TimerHH_ms >= rALM12_HexErrZ_Debounce_ms THEN
        bALM12_HexErrZ_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM12_HexErrZ_HH_SP - rALM12_HexErrZ_Deadband) THEN
    rALM12_HexErrZ_TimerHH_ms := 0.0;
    bALM12_HexErrZ_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM12_HexErrZ_H_SP THEN
    rALM12_HexErrZ_TimerH_ms := rALM12_HexErrZ_TimerH_ms + (rDt * 1000.0);
    IF rALM12_HexErrZ_TimerH_ms >= rALM12_HexErrZ_Debounce_ms THEN
        bALM12_HexErrZ_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM12_HexErrZ_H_SP - rALM12_HexErrZ_Deadband) THEN
    rALM12_HexErrZ_TimerH_ms := 0.0;
    bALM12_HexErrZ_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM12_HexErrZ_L_SP THEN
    rALM12_HexErrZ_TimerL_ms := rALM12_HexErrZ_TimerL_ms + (rDt * 1000.0);
    IF rALM12_HexErrZ_TimerL_ms >= rALM12_HexErrZ_Debounce_ms THEN
        bALM12_HexErrZ_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM12_HexErrZ_L_SP + rALM12_HexErrZ_Deadband) THEN
    rALM12_HexErrZ_TimerL_ms := 0.0;
    bALM12_HexErrZ_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM12_HexErrZ_LL_SP THEN
    rALM12_HexErrZ_TimerLL_ms := rALM12_HexErrZ_TimerLL_ms + (rDt * 1000.0);
    IF rALM12_HexErrZ_TimerLL_ms >= rALM12_HexErrZ_Debounce_ms THEN
        bALM12_HexErrZ_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM12_HexErrZ_LL_SP + rALM12_HexErrZ_Deadband) THEN
    rALM12_HexErrZ_TimerLL_ms := 0.0;
    bALM12_HexErrZ_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM12_HexErrZ_Shelved THEN
    iALM12_HexErrZ_ISAState := 4; (* Shelved *)
ELSE
    IF bALM12_HexErrZ_ActHH OR bALM12_HexErrZ_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM12_HexErrZ_Acked := TRUE; ELSE bALM12_HexErrZ_Acked := FALSE; END_IF;
        IF bALM12_HexErrZ_Acked THEN iALM12_HexErrZ_ISAState := 2; ELSE iALM12_HexErrZ_ISAState := 1; END_IF;
    ELSIF bALM12_HexErrZ_ActH OR bALM12_HexErrZ_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM12_HexErrZ_Acked := TRUE; END_IF;
        IF bALM12_HexErrZ_Acked THEN iALM12_HexErrZ_ISAState := 2; ELSE iALM12_HexErrZ_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM12_HexErrZ_Acked := TRUE; END_IF;
        IF bALM12_HexErrZ_Acked THEN
            iALM12_HexErrZ_ISAState := 0; (* Normal *)
        ELSE
            iALM12_HexErrZ_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM13_VacZone1: Vacuum Zone-1 100mm Pressure [mbar] --- *)
rTmp1 := rVotedVacZ1_mbar;
bALM13_VacZone1_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM13_VacZone1_HH_SP THEN
    rALM13_VacZone1_TimerHH_ms := rALM13_VacZone1_TimerHH_ms + (rDt * 1000.0);
    IF rALM13_VacZone1_TimerHH_ms >= rALM13_VacZone1_Debounce_ms THEN
        bALM13_VacZone1_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM13_VacZone1_HH_SP - rALM13_VacZone1_Deadband) THEN
    rALM13_VacZone1_TimerHH_ms := 0.0;
    bALM13_VacZone1_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM13_VacZone1_H_SP THEN
    rALM13_VacZone1_TimerH_ms := rALM13_VacZone1_TimerH_ms + (rDt * 1000.0);
    IF rALM13_VacZone1_TimerH_ms >= rALM13_VacZone1_Debounce_ms THEN
        bALM13_VacZone1_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM13_VacZone1_H_SP - rALM13_VacZone1_Deadband) THEN
    rALM13_VacZone1_TimerH_ms := 0.0;
    bALM13_VacZone1_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM13_VacZone1_L_SP THEN
    rALM13_VacZone1_TimerL_ms := rALM13_VacZone1_TimerL_ms + (rDt * 1000.0);
    IF rALM13_VacZone1_TimerL_ms >= rALM13_VacZone1_Debounce_ms THEN
        bALM13_VacZone1_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM13_VacZone1_L_SP + rALM13_VacZone1_Deadband) THEN
    rALM13_VacZone1_TimerL_ms := 0.0;
    bALM13_VacZone1_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM13_VacZone1_LL_SP THEN
    rALM13_VacZone1_TimerLL_ms := rALM13_VacZone1_TimerLL_ms + (rDt * 1000.0);
    IF rALM13_VacZone1_TimerLL_ms >= rALM13_VacZone1_Debounce_ms THEN
        bALM13_VacZone1_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM13_VacZone1_LL_SP + rALM13_VacZone1_Deadband) THEN
    rALM13_VacZone1_TimerLL_ms := 0.0;
    bALM13_VacZone1_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM13_VacZone1_Shelved THEN
    iALM13_VacZone1_ISAState := 4; (* Shelved *)
ELSE
    IF bALM13_VacZone1_ActHH OR bALM13_VacZone1_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM13_VacZone1_Acked := TRUE; ELSE bALM13_VacZone1_Acked := FALSE; END_IF;
        IF bALM13_VacZone1_Acked THEN iALM13_VacZone1_ISAState := 2; ELSE iALM13_VacZone1_ISAState := 1; END_IF;
    ELSIF bALM13_VacZone1_ActH OR bALM13_VacZone1_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM13_VacZone1_Acked := TRUE; END_IF;
        IF bALM13_VacZone1_Acked THEN iALM13_VacZone1_ISAState := 2; ELSE iALM13_VacZone1_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM13_VacZone1_Acked := TRUE; END_IF;
        IF bALM13_VacZone1_Acked THEN
            iALM13_VacZone1_ISAState := 0; (* Normal *)
        ELSE
            iALM13_VacZone1_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM14_VacZone2: Vacuum Zone-2 200mm Pressure [mbar] --- *)
rTmp1 := rVacZone2_mbar;
bALM14_VacZone2_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM14_VacZone2_HH_SP THEN
    rALM14_VacZone2_TimerHH_ms := rALM14_VacZone2_TimerHH_ms + (rDt * 1000.0);
    IF rALM14_VacZone2_TimerHH_ms >= rALM14_VacZone2_Debounce_ms THEN
        bALM14_VacZone2_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM14_VacZone2_HH_SP - rALM14_VacZone2_Deadband) THEN
    rALM14_VacZone2_TimerHH_ms := 0.0;
    bALM14_VacZone2_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM14_VacZone2_H_SP THEN
    rALM14_VacZone2_TimerH_ms := rALM14_VacZone2_TimerH_ms + (rDt * 1000.0);
    IF rALM14_VacZone2_TimerH_ms >= rALM14_VacZone2_Debounce_ms THEN
        bALM14_VacZone2_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM14_VacZone2_H_SP - rALM14_VacZone2_Deadband) THEN
    rALM14_VacZone2_TimerH_ms := 0.0;
    bALM14_VacZone2_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM14_VacZone2_L_SP THEN
    rALM14_VacZone2_TimerL_ms := rALM14_VacZone2_TimerL_ms + (rDt * 1000.0);
    IF rALM14_VacZone2_TimerL_ms >= rALM14_VacZone2_Debounce_ms THEN
        bALM14_VacZone2_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM14_VacZone2_L_SP + rALM14_VacZone2_Deadband) THEN
    rALM14_VacZone2_TimerL_ms := 0.0;
    bALM14_VacZone2_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM14_VacZone2_LL_SP THEN
    rALM14_VacZone2_TimerLL_ms := rALM14_VacZone2_TimerLL_ms + (rDt * 1000.0);
    IF rALM14_VacZone2_TimerLL_ms >= rALM14_VacZone2_Debounce_ms THEN
        bALM14_VacZone2_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM14_VacZone2_LL_SP + rALM14_VacZone2_Deadband) THEN
    rALM14_VacZone2_TimerLL_ms := 0.0;
    bALM14_VacZone2_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM14_VacZone2_Shelved THEN
    iALM14_VacZone2_ISAState := 4; (* Shelved *)
ELSE
    IF bALM14_VacZone2_ActHH OR bALM14_VacZone2_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM14_VacZone2_Acked := TRUE; ELSE bALM14_VacZone2_Acked := FALSE; END_IF;
        IF bALM14_VacZone2_Acked THEN iALM14_VacZone2_ISAState := 2; ELSE iALM14_VacZone2_ISAState := 1; END_IF;
    ELSIF bALM14_VacZone2_ActH OR bALM14_VacZone2_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM14_VacZone2_Acked := TRUE; END_IF;
        IF bALM14_VacZone2_Acked THEN iALM14_VacZone2_ISAState := 2; ELSE iALM14_VacZone2_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM14_VacZone2_Acked := TRUE; END_IF;
        IF bALM14_VacZone2_Acked THEN
            iALM14_VacZone2_ISAState := 0; (* Normal *)
        ELSE
            iALM14_VacZone2_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM15_VacZone3: Vacuum Zone-3 300mm Pressure [mbar] --- *)
rTmp1 := rVacZone3_mbar;
bALM15_VacZone3_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM15_VacZone3_HH_SP THEN
    rALM15_VacZone3_TimerHH_ms := rALM15_VacZone3_TimerHH_ms + (rDt * 1000.0);
    IF rALM15_VacZone3_TimerHH_ms >= rALM15_VacZone3_Debounce_ms THEN
        bALM15_VacZone3_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM15_VacZone3_HH_SP - rALM15_VacZone3_Deadband) THEN
    rALM15_VacZone3_TimerHH_ms := 0.0;
    bALM15_VacZone3_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM15_VacZone3_H_SP THEN
    rALM15_VacZone3_TimerH_ms := rALM15_VacZone3_TimerH_ms + (rDt * 1000.0);
    IF rALM15_VacZone3_TimerH_ms >= rALM15_VacZone3_Debounce_ms THEN
        bALM15_VacZone3_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM15_VacZone3_H_SP - rALM15_VacZone3_Deadband) THEN
    rALM15_VacZone3_TimerH_ms := 0.0;
    bALM15_VacZone3_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM15_VacZone3_L_SP THEN
    rALM15_VacZone3_TimerL_ms := rALM15_VacZone3_TimerL_ms + (rDt * 1000.0);
    IF rALM15_VacZone3_TimerL_ms >= rALM15_VacZone3_Debounce_ms THEN
        bALM15_VacZone3_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM15_VacZone3_L_SP + rALM15_VacZone3_Deadband) THEN
    rALM15_VacZone3_TimerL_ms := 0.0;
    bALM15_VacZone3_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM15_VacZone3_LL_SP THEN
    rALM15_VacZone3_TimerLL_ms := rALM15_VacZone3_TimerLL_ms + (rDt * 1000.0);
    IF rALM15_VacZone3_TimerLL_ms >= rALM15_VacZone3_Debounce_ms THEN
        bALM15_VacZone3_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM15_VacZone3_LL_SP + rALM15_VacZone3_Deadband) THEN
    rALM15_VacZone3_TimerLL_ms := 0.0;
    bALM15_VacZone3_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM15_VacZone3_Shelved THEN
    iALM15_VacZone3_ISAState := 4; (* Shelved *)
ELSE
    IF bALM15_VacZone3_ActHH OR bALM15_VacZone3_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM15_VacZone3_Acked := TRUE; ELSE bALM15_VacZone3_Acked := FALSE; END_IF;
        IF bALM15_VacZone3_Acked THEN iALM15_VacZone3_ISAState := 2; ELSE iALM15_VacZone3_ISAState := 1; END_IF;
    ELSIF bALM15_VacZone3_ActH OR bALM15_VacZone3_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM15_VacZone3_Acked := TRUE; END_IF;
        IF bALM15_VacZone3_Acked THEN iALM15_VacZone3_ISAState := 2; ELSE iALM15_VacZone3_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM15_VacZone3_Acked := TRUE; END_IF;
        IF bALM15_VacZone3_Acked THEN
            iALM15_VacZone3_ISAState := 0; (* Normal *)
        ELSE
            iALM15_VacZone3_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM16_CDAPurgeFlow: CDA/N2 Shroud Purge Flow [SLM] --- *)
rTmp1 := rCDAPurgeFlow_SLM;
bALM16_CDAPurgeFlow_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM16_CDAPurgeFlow_HH_SP THEN
    rALM16_CDAPurgeFlow_TimerHH_ms := rALM16_CDAPurgeFlow_TimerHH_ms + (rDt * 1000.0);
    IF rALM16_CDAPurgeFlow_TimerHH_ms >= rALM16_CDAPurgeFlow_Debounce_ms THEN
        bALM16_CDAPurgeFlow_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM16_CDAPurgeFlow_HH_SP - rALM16_CDAPurgeFlow_Deadband) THEN
    rALM16_CDAPurgeFlow_TimerHH_ms := 0.0;
    bALM16_CDAPurgeFlow_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM16_CDAPurgeFlow_H_SP THEN
    rALM16_CDAPurgeFlow_TimerH_ms := rALM16_CDAPurgeFlow_TimerH_ms + (rDt * 1000.0);
    IF rALM16_CDAPurgeFlow_TimerH_ms >= rALM16_CDAPurgeFlow_Debounce_ms THEN
        bALM16_CDAPurgeFlow_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM16_CDAPurgeFlow_H_SP - rALM16_CDAPurgeFlow_Deadband) THEN
    rALM16_CDAPurgeFlow_TimerH_ms := 0.0;
    bALM16_CDAPurgeFlow_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM16_CDAPurgeFlow_L_SP THEN
    rALM16_CDAPurgeFlow_TimerL_ms := rALM16_CDAPurgeFlow_TimerL_ms + (rDt * 1000.0);
    IF rALM16_CDAPurgeFlow_TimerL_ms >= rALM16_CDAPurgeFlow_Debounce_ms THEN
        bALM16_CDAPurgeFlow_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM16_CDAPurgeFlow_L_SP + rALM16_CDAPurgeFlow_Deadband) THEN
    rALM16_CDAPurgeFlow_TimerL_ms := 0.0;
    bALM16_CDAPurgeFlow_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM16_CDAPurgeFlow_LL_SP THEN
    rALM16_CDAPurgeFlow_TimerLL_ms := rALM16_CDAPurgeFlow_TimerLL_ms + (rDt * 1000.0);
    IF rALM16_CDAPurgeFlow_TimerLL_ms >= rALM16_CDAPurgeFlow_Debounce_ms THEN
        bALM16_CDAPurgeFlow_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM16_CDAPurgeFlow_LL_SP + rALM16_CDAPurgeFlow_Deadband) THEN
    rALM16_CDAPurgeFlow_TimerLL_ms := 0.0;
    bALM16_CDAPurgeFlow_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM16_CDAPurgeFlow_Shelved THEN
    iALM16_CDAPurgeFlow_ISAState := 4; (* Shelved *)
ELSE
    IF bALM16_CDAPurgeFlow_ActHH OR bALM16_CDAPurgeFlow_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM16_CDAPurgeFlow_Acked := TRUE; ELSE bALM16_CDAPurgeFlow_Acked := FALSE; END_IF;
        IF bALM16_CDAPurgeFlow_Acked THEN iALM16_CDAPurgeFlow_ISAState := 2; ELSE iALM16_CDAPurgeFlow_ISAState := 1; END_IF;
    ELSIF bALM16_CDAPurgeFlow_ActH OR bALM16_CDAPurgeFlow_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM16_CDAPurgeFlow_Acked := TRUE; END_IF;
        IF bALM16_CDAPurgeFlow_Acked THEN iALM16_CDAPurgeFlow_ISAState := 2; ELSE iALM16_CDAPurgeFlow_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM16_CDAPurgeFlow_Acked := TRUE; END_IF;
        IF bALM16_CDAPurgeFlow_Acked THEN
            iALM16_CDAPurgeFlow_ISAState := 0; (* Normal *)
        ELSE
            iALM16_CDAPurgeFlow_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM17_DewPoint: Chamber Frost-Free Dew Point [deg C] --- *)
rTmp1 := rEnclosureDewPoint_degC;
bALM17_DewPoint_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM17_DewPoint_HH_SP THEN
    rALM17_DewPoint_TimerHH_ms := rALM17_DewPoint_TimerHH_ms + (rDt * 1000.0);
    IF rALM17_DewPoint_TimerHH_ms >= rALM17_DewPoint_Debounce_ms THEN
        bALM17_DewPoint_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM17_DewPoint_HH_SP - rALM17_DewPoint_Deadband) THEN
    rALM17_DewPoint_TimerHH_ms := 0.0;
    bALM17_DewPoint_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM17_DewPoint_H_SP THEN
    rALM17_DewPoint_TimerH_ms := rALM17_DewPoint_TimerH_ms + (rDt * 1000.0);
    IF rALM17_DewPoint_TimerH_ms >= rALM17_DewPoint_Debounce_ms THEN
        bALM17_DewPoint_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM17_DewPoint_H_SP - rALM17_DewPoint_Deadband) THEN
    rALM17_DewPoint_TimerH_ms := 0.0;
    bALM17_DewPoint_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM17_DewPoint_L_SP THEN
    rALM17_DewPoint_TimerL_ms := rALM17_DewPoint_TimerL_ms + (rDt * 1000.0);
    IF rALM17_DewPoint_TimerL_ms >= rALM17_DewPoint_Debounce_ms THEN
        bALM17_DewPoint_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM17_DewPoint_L_SP + rALM17_DewPoint_Deadband) THEN
    rALM17_DewPoint_TimerL_ms := 0.0;
    bALM17_DewPoint_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM17_DewPoint_LL_SP THEN
    rALM17_DewPoint_TimerLL_ms := rALM17_DewPoint_TimerLL_ms + (rDt * 1000.0);
    IF rALM17_DewPoint_TimerLL_ms >= rALM17_DewPoint_Debounce_ms THEN
        bALM17_DewPoint_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM17_DewPoint_LL_SP + rALM17_DewPoint_Deadband) THEN
    rALM17_DewPoint_TimerLL_ms := 0.0;
    bALM17_DewPoint_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM17_DewPoint_Shelved THEN
    iALM17_DewPoint_ISAState := 4; (* Shelved *)
ELSE
    IF bALM17_DewPoint_ActHH OR bALM17_DewPoint_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM17_DewPoint_Acked := TRUE; ELSE bALM17_DewPoint_Acked := FALSE; END_IF;
        IF bALM17_DewPoint_Acked THEN iALM17_DewPoint_ISAState := 2; ELSE iALM17_DewPoint_ISAState := 1; END_IF;
    ELSIF bALM17_DewPoint_ActH OR bALM17_DewPoint_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM17_DewPoint_Acked := TRUE; END_IF;
        IF bALM17_DewPoint_Acked THEN iALM17_DewPoint_ISAState := 2; ELSE iALM17_DewPoint_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM17_DewPoint_Acked := TRUE; END_IF;
        IF bALM17_DewPoint_Acked THEN
            iALM17_DewPoint_ISAState := 0; (* Normal *)
        ELSE
            iALM17_DewPoint_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM18_CleanroomVel: ISO Class 1 FFU Airflow Vel [m/s] --- *)
rTmp1 := rCleanroomFlowVel_ms;
bALM18_CleanroomVel_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM18_CleanroomVel_HH_SP THEN
    rALM18_CleanroomVel_TimerHH_ms := rALM18_CleanroomVel_TimerHH_ms + (rDt * 1000.0);
    IF rALM18_CleanroomVel_TimerHH_ms >= rALM18_CleanroomVel_Debounce_ms THEN
        bALM18_CleanroomVel_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM18_CleanroomVel_HH_SP - rALM18_CleanroomVel_Deadband) THEN
    rALM18_CleanroomVel_TimerHH_ms := 0.0;
    bALM18_CleanroomVel_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM18_CleanroomVel_H_SP THEN
    rALM18_CleanroomVel_TimerH_ms := rALM18_CleanroomVel_TimerH_ms + (rDt * 1000.0);
    IF rALM18_CleanroomVel_TimerH_ms >= rALM18_CleanroomVel_Debounce_ms THEN
        bALM18_CleanroomVel_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM18_CleanroomVel_H_SP - rALM18_CleanroomVel_Deadband) THEN
    rALM18_CleanroomVel_TimerH_ms := 0.0;
    bALM18_CleanroomVel_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM18_CleanroomVel_L_SP THEN
    rALM18_CleanroomVel_TimerL_ms := rALM18_CleanroomVel_TimerL_ms + (rDt * 1000.0);
    IF rALM18_CleanroomVel_TimerL_ms >= rALM18_CleanroomVel_Debounce_ms THEN
        bALM18_CleanroomVel_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM18_CleanroomVel_L_SP + rALM18_CleanroomVel_Deadband) THEN
    rALM18_CleanroomVel_TimerL_ms := 0.0;
    bALM18_CleanroomVel_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM18_CleanroomVel_LL_SP THEN
    rALM18_CleanroomVel_TimerLL_ms := rALM18_CleanroomVel_TimerLL_ms + (rDt * 1000.0);
    IF rALM18_CleanroomVel_TimerLL_ms >= rALM18_CleanroomVel_Debounce_ms THEN
        bALM18_CleanroomVel_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM18_CleanroomVel_LL_SP + rALM18_CleanroomVel_Deadband) THEN
    rALM18_CleanroomVel_TimerLL_ms := 0.0;
    bALM18_CleanroomVel_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM18_CleanroomVel_Shelved THEN
    iALM18_CleanroomVel_ISAState := 4; (* Shelved *)
ELSE
    IF bALM18_CleanroomVel_ActHH OR bALM18_CleanroomVel_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM18_CleanroomVel_Acked := TRUE; ELSE bALM18_CleanroomVel_Acked := FALSE; END_IF;
        IF bALM18_CleanroomVel_Acked THEN iALM18_CleanroomVel_ISAState := 2; ELSE iALM18_CleanroomVel_ISAState := 1; END_IF;
    ELSIF bALM18_CleanroomVel_ActH OR bALM18_CleanroomVel_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM18_CleanroomVel_Acked := TRUE; END_IF;
        IF bALM18_CleanroomVel_Acked THEN iALM18_CleanroomVel_ISAState := 2; ELSE iALM18_CleanroomVel_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM18_CleanroomVel_Acked := TRUE; END_IF;
        IF bALM18_CleanroomVel_Acked THEN
            iALM18_CleanroomVel_ISAState := 0; (* Normal *)
        ELSE
            iALM18_CleanroomVel_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM19_CleanroomDP: Cleanroom Enclosure Diff Press [Pa] --- *)
rTmp1 := rVotedCleanroomDP_Pa;
bALM19_CleanroomDP_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM19_CleanroomDP_HH_SP THEN
    rALM19_CleanroomDP_TimerHH_ms := rALM19_CleanroomDP_TimerHH_ms + (rDt * 1000.0);
    IF rALM19_CleanroomDP_TimerHH_ms >= rALM19_CleanroomDP_Debounce_ms THEN
        bALM19_CleanroomDP_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM19_CleanroomDP_HH_SP - rALM19_CleanroomDP_Deadband) THEN
    rALM19_CleanroomDP_TimerHH_ms := 0.0;
    bALM19_CleanroomDP_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM19_CleanroomDP_H_SP THEN
    rALM19_CleanroomDP_TimerH_ms := rALM19_CleanroomDP_TimerH_ms + (rDt * 1000.0);
    IF rALM19_CleanroomDP_TimerH_ms >= rALM19_CleanroomDP_Debounce_ms THEN
        bALM19_CleanroomDP_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM19_CleanroomDP_H_SP - rALM19_CleanroomDP_Deadband) THEN
    rALM19_CleanroomDP_TimerH_ms := 0.0;
    bALM19_CleanroomDP_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM19_CleanroomDP_L_SP THEN
    rALM19_CleanroomDP_TimerL_ms := rALM19_CleanroomDP_TimerL_ms + (rDt * 1000.0);
    IF rALM19_CleanroomDP_TimerL_ms >= rALM19_CleanroomDP_Debounce_ms THEN
        bALM19_CleanroomDP_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM19_CleanroomDP_L_SP + rALM19_CleanroomDP_Deadband) THEN
    rALM19_CleanroomDP_TimerL_ms := 0.0;
    bALM19_CleanroomDP_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM19_CleanroomDP_LL_SP THEN
    rALM19_CleanroomDP_TimerLL_ms := rALM19_CleanroomDP_TimerLL_ms + (rDt * 1000.0);
    IF rALM19_CleanroomDP_TimerLL_ms >= rALM19_CleanroomDP_Debounce_ms THEN
        bALM19_CleanroomDP_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM19_CleanroomDP_LL_SP + rALM19_CleanroomDP_Deadband) THEN
    rALM19_CleanroomDP_TimerLL_ms := 0.0;
    bALM19_CleanroomDP_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM19_CleanroomDP_Shelved THEN
    iALM19_CleanroomDP_ISAState := 4; (* Shelved *)
ELSE
    IF bALM19_CleanroomDP_ActHH OR bALM19_CleanroomDP_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM19_CleanroomDP_Acked := TRUE; ELSE bALM19_CleanroomDP_Acked := FALSE; END_IF;
        IF bALM19_CleanroomDP_Acked THEN iALM19_CleanroomDP_ISAState := 2; ELSE iALM19_CleanroomDP_ISAState := 1; END_IF;
    ELSIF bALM19_CleanroomDP_ActH OR bALM19_CleanroomDP_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM19_CleanroomDP_Acked := TRUE; END_IF;
        IF bALM19_CleanroomDP_Acked THEN iALM19_CleanroomDP_ISAState := 2; ELSE iALM19_CleanroomDP_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM19_CleanroomDP_Acked := TRUE; END_IF;
        IF bALM19_CleanroomDP_Acked THEN
            iALM19_CleanroomDP_ISAState := 0; (* Normal *)
        ELSE
            iALM19_CleanroomDP_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM20_ParticleCnt: ISO Class 1 Particle Count [/m3] --- *)
rTmp1 := rParticleCount_01um_m3;
bALM20_ParticleCnt_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM20_ParticleCnt_HH_SP THEN
    rALM20_ParticleCnt_TimerHH_ms := rALM20_ParticleCnt_TimerHH_ms + (rDt * 1000.0);
    IF rALM20_ParticleCnt_TimerHH_ms >= rALM20_ParticleCnt_Debounce_ms THEN
        bALM20_ParticleCnt_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM20_ParticleCnt_HH_SP - rALM20_ParticleCnt_Deadband) THEN
    rALM20_ParticleCnt_TimerHH_ms := 0.0;
    bALM20_ParticleCnt_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM20_ParticleCnt_H_SP THEN
    rALM20_ParticleCnt_TimerH_ms := rALM20_ParticleCnt_TimerH_ms + (rDt * 1000.0);
    IF rALM20_ParticleCnt_TimerH_ms >= rALM20_ParticleCnt_Debounce_ms THEN
        bALM20_ParticleCnt_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM20_ParticleCnt_H_SP - rALM20_ParticleCnt_Deadband) THEN
    rALM20_ParticleCnt_TimerH_ms := 0.0;
    bALM20_ParticleCnt_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM20_ParticleCnt_L_SP THEN
    rALM20_ParticleCnt_TimerL_ms := rALM20_ParticleCnt_TimerL_ms + (rDt * 1000.0);
    IF rALM20_ParticleCnt_TimerL_ms >= rALM20_ParticleCnt_Debounce_ms THEN
        bALM20_ParticleCnt_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM20_ParticleCnt_L_SP + rALM20_ParticleCnt_Deadband) THEN
    rALM20_ParticleCnt_TimerL_ms := 0.0;
    bALM20_ParticleCnt_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM20_ParticleCnt_LL_SP THEN
    rALM20_ParticleCnt_TimerLL_ms := rALM20_ParticleCnt_TimerLL_ms + (rDt * 1000.0);
    IF rALM20_ParticleCnt_TimerLL_ms >= rALM20_ParticleCnt_Debounce_ms THEN
        bALM20_ParticleCnt_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM20_ParticleCnt_LL_SP + rALM20_ParticleCnt_Deadband) THEN
    rALM20_ParticleCnt_TimerLL_ms := 0.0;
    bALM20_ParticleCnt_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM20_ParticleCnt_Shelved THEN
    iALM20_ParticleCnt_ISAState := 4; (* Shelved *)
ELSE
    IF bALM20_ParticleCnt_ActHH OR bALM20_ParticleCnt_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM20_ParticleCnt_Acked := TRUE; ELSE bALM20_ParticleCnt_Acked := FALSE; END_IF;
        IF bALM20_ParticleCnt_Acked THEN iALM20_ParticleCnt_ISAState := 2; ELSE iALM20_ParticleCnt_ISAState := 1; END_IF;
    ELSIF bALM20_ParticleCnt_ActH OR bALM20_ParticleCnt_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM20_ParticleCnt_Acked := TRUE; END_IF;
        IF bALM20_ParticleCnt_Acked THEN iALM20_ParticleCnt_ISAState := 2; ELSE iALM20_ParticleCnt_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM20_ParticleCnt_Acked := TRUE; END_IF;
        IF bALM20_ParticleCnt_Acked THEN
            iALM20_ParticleCnt_ISAState := 0; (* Normal *)
        ELSE
            iALM20_ParticleCnt_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM21_ESDIonizer: Bipolar ESD Ionizer Balance [V] --- *)
rTmp1 := rESDIonizerBal_V;
bALM21_ESDIonizer_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM21_ESDIonizer_HH_SP THEN
    rALM21_ESDIonizer_TimerHH_ms := rALM21_ESDIonizer_TimerHH_ms + (rDt * 1000.0);
    IF rALM21_ESDIonizer_TimerHH_ms >= rALM21_ESDIonizer_Debounce_ms THEN
        bALM21_ESDIonizer_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM21_ESDIonizer_HH_SP - rALM21_ESDIonizer_Deadband) THEN
    rALM21_ESDIonizer_TimerHH_ms := 0.0;
    bALM21_ESDIonizer_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM21_ESDIonizer_H_SP THEN
    rALM21_ESDIonizer_TimerH_ms := rALM21_ESDIonizer_TimerH_ms + (rDt * 1000.0);
    IF rALM21_ESDIonizer_TimerH_ms >= rALM21_ESDIonizer_Debounce_ms THEN
        bALM21_ESDIonizer_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM21_ESDIonizer_H_SP - rALM21_ESDIonizer_Deadband) THEN
    rALM21_ESDIonizer_TimerH_ms := 0.0;
    bALM21_ESDIonizer_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM21_ESDIonizer_L_SP THEN
    rALM21_ESDIonizer_TimerL_ms := rALM21_ESDIonizer_TimerL_ms + (rDt * 1000.0);
    IF rALM21_ESDIonizer_TimerL_ms >= rALM21_ESDIonizer_Debounce_ms THEN
        bALM21_ESDIonizer_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM21_ESDIonizer_L_SP + rALM21_ESDIonizer_Deadband) THEN
    rALM21_ESDIonizer_TimerL_ms := 0.0;
    bALM21_ESDIonizer_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM21_ESDIonizer_LL_SP THEN
    rALM21_ESDIonizer_TimerLL_ms := rALM21_ESDIonizer_TimerLL_ms + (rDt * 1000.0);
    IF rALM21_ESDIonizer_TimerLL_ms >= rALM21_ESDIonizer_Debounce_ms THEN
        bALM21_ESDIonizer_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM21_ESDIonizer_LL_SP + rALM21_ESDIonizer_Deadband) THEN
    rALM21_ESDIonizer_TimerLL_ms := 0.0;
    bALM21_ESDIonizer_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM21_ESDIonizer_Shelved THEN
    iALM21_ESDIonizer_ISAState := 4; (* Shelved *)
ELSE
    IF bALM21_ESDIonizer_ActHH OR bALM21_ESDIonizer_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM21_ESDIonizer_Acked := TRUE; ELSE bALM21_ESDIonizer_Acked := FALSE; END_IF;
        IF bALM21_ESDIonizer_Acked THEN iALM21_ESDIonizer_ISAState := 2; ELSE iALM21_ESDIonizer_ISAState := 1; END_IF;
    ELSIF bALM21_ESDIonizer_ActH OR bALM21_ESDIonizer_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM21_ESDIonizer_Acked := TRUE; END_IF;
        IF bALM21_ESDIonizer_Acked THEN iALM21_ESDIonizer_ISAState := 2; ELSE iALM21_ESDIonizer_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM21_ESDIonizer_Acked := TRUE; END_IF;
        IF bALM21_ESDIonizer_Acked THEN
            iALM21_ESDIonizer_ISAState := 0; (* Normal *)
        ELSE
            iALM21_ESDIonizer_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM22_PeltierZ1Curr: Peltier TEC Zone-1 Current [A] --- *)
rTmp1 := rPeltierZone1Curr_A;
bALM22_PeltierZ1Curr_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM22_PeltierZ1Curr_HH_SP THEN
    rALM22_PeltierZ1Curr_TimerHH_ms := rALM22_PeltierZ1Curr_TimerHH_ms + (rDt * 1000.0);
    IF rALM22_PeltierZ1Curr_TimerHH_ms >= rALM22_PeltierZ1Curr_Debounce_ms THEN
        bALM22_PeltierZ1Curr_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM22_PeltierZ1Curr_HH_SP - rALM22_PeltierZ1Curr_Deadband) THEN
    rALM22_PeltierZ1Curr_TimerHH_ms := 0.0;
    bALM22_PeltierZ1Curr_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM22_PeltierZ1Curr_H_SP THEN
    rALM22_PeltierZ1Curr_TimerH_ms := rALM22_PeltierZ1Curr_TimerH_ms + (rDt * 1000.0);
    IF rALM22_PeltierZ1Curr_TimerH_ms >= rALM22_PeltierZ1Curr_Debounce_ms THEN
        bALM22_PeltierZ1Curr_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM22_PeltierZ1Curr_H_SP - rALM22_PeltierZ1Curr_Deadband) THEN
    rALM22_PeltierZ1Curr_TimerH_ms := 0.0;
    bALM22_PeltierZ1Curr_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM22_PeltierZ1Curr_L_SP THEN
    rALM22_PeltierZ1Curr_TimerL_ms := rALM22_PeltierZ1Curr_TimerL_ms + (rDt * 1000.0);
    IF rALM22_PeltierZ1Curr_TimerL_ms >= rALM22_PeltierZ1Curr_Debounce_ms THEN
        bALM22_PeltierZ1Curr_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM22_PeltierZ1Curr_L_SP + rALM22_PeltierZ1Curr_Deadband) THEN
    rALM22_PeltierZ1Curr_TimerL_ms := 0.0;
    bALM22_PeltierZ1Curr_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM22_PeltierZ1Curr_LL_SP THEN
    rALM22_PeltierZ1Curr_TimerLL_ms := rALM22_PeltierZ1Curr_TimerLL_ms + (rDt * 1000.0);
    IF rALM22_PeltierZ1Curr_TimerLL_ms >= rALM22_PeltierZ1Curr_Debounce_ms THEN
        bALM22_PeltierZ1Curr_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM22_PeltierZ1Curr_LL_SP + rALM22_PeltierZ1Curr_Deadband) THEN
    rALM22_PeltierZ1Curr_TimerLL_ms := 0.0;
    bALM22_PeltierZ1Curr_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM22_PeltierZ1Curr_Shelved THEN
    iALM22_PeltierZ1Curr_ISAState := 4; (* Shelved *)
ELSE
    IF bALM22_PeltierZ1Curr_ActHH OR bALM22_PeltierZ1Curr_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM22_PeltierZ1Curr_Acked := TRUE; ELSE bALM22_PeltierZ1Curr_Acked := FALSE; END_IF;
        IF bALM22_PeltierZ1Curr_Acked THEN iALM22_PeltierZ1Curr_ISAState := 2; ELSE iALM22_PeltierZ1Curr_ISAState := 1; END_IF;
    ELSIF bALM22_PeltierZ1Curr_ActH OR bALM22_PeltierZ1Curr_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM22_PeltierZ1Curr_Acked := TRUE; END_IF;
        IF bALM22_PeltierZ1Curr_Acked THEN iALM22_PeltierZ1Curr_ISAState := 2; ELSE iALM22_PeltierZ1Curr_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM22_PeltierZ1Curr_Acked := TRUE; END_IF;
        IF bALM22_PeltierZ1Curr_Acked THEN
            iALM22_PeltierZ1Curr_ISAState := 0; (* Normal *)
        ELSE
            iALM22_PeltierZ1Curr_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM23_ScrubLength: Needle Scrub Mark Length [um] --- *)
rTmp1 := rVisScrubLength_um;
bALM23_ScrubLength_Shelved := FALSE;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM23_ScrubLength_HH_SP THEN
    rALM23_ScrubLength_TimerHH_ms := rALM23_ScrubLength_TimerHH_ms + (rDt * 1000.0);
    IF rALM23_ScrubLength_TimerHH_ms >= rALM23_ScrubLength_Debounce_ms THEN
        bALM23_ScrubLength_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM23_ScrubLength_HH_SP - rALM23_ScrubLength_Deadband) THEN
    rALM23_ScrubLength_TimerHH_ms := 0.0;
    bALM23_ScrubLength_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM23_ScrubLength_H_SP THEN
    rALM23_ScrubLength_TimerH_ms := rALM23_ScrubLength_TimerH_ms + (rDt * 1000.0);
    IF rALM23_ScrubLength_TimerH_ms >= rALM23_ScrubLength_Debounce_ms THEN
        bALM23_ScrubLength_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM23_ScrubLength_H_SP - rALM23_ScrubLength_Deadband) THEN
    rALM23_ScrubLength_TimerH_ms := 0.0;
    bALM23_ScrubLength_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM23_ScrubLength_L_SP THEN
    rALM23_ScrubLength_TimerL_ms := rALM23_ScrubLength_TimerL_ms + (rDt * 1000.0);
    IF rALM23_ScrubLength_TimerL_ms >= rALM23_ScrubLength_Debounce_ms THEN
        bALM23_ScrubLength_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM23_ScrubLength_L_SP + rALM23_ScrubLength_Deadband) THEN
    rALM23_ScrubLength_TimerL_ms := 0.0;
    bALM23_ScrubLength_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM23_ScrubLength_LL_SP THEN
    rALM23_ScrubLength_TimerLL_ms := rALM23_ScrubLength_TimerLL_ms + (rDt * 1000.0);
    IF rALM23_ScrubLength_TimerLL_ms >= rALM23_ScrubLength_Debounce_ms THEN
        bALM23_ScrubLength_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM23_ScrubLength_LL_SP + rALM23_ScrubLength_Deadband) THEN
    rALM23_ScrubLength_TimerLL_ms := 0.0;
    bALM23_ScrubLength_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM23_ScrubLength_Shelved THEN
    iALM23_ScrubLength_ISAState := 4; (* Shelved *)
ELSE
    IF bALM23_ScrubLength_ActHH OR bALM23_ScrubLength_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM23_ScrubLength_Acked := TRUE; ELSE bALM23_ScrubLength_Acked := FALSE; END_IF;
        IF bALM23_ScrubLength_Acked THEN iALM23_ScrubLength_ISAState := 2; ELSE iALM23_ScrubLength_ISAState := 1; END_IF;
    ELSIF bALM23_ScrubLength_ActH OR bALM23_ScrubLength_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM23_ScrubLength_Acked := TRUE; END_IF;
        IF bALM23_ScrubLength_Acked THEN iALM23_ScrubLength_ISAState := 2; ELSE iALM23_ScrubLength_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM23_ScrubLength_Acked := TRUE; END_IF;
        IF bALM23_ScrubLength_Acked THEN
            iALM23_ScrubLength_ISAState := 0; (* Normal *)
        ELSE
            iALM23_ScrubLength_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* --- ISA-18.2 ALARM BLOCK ALM24_WaferBow: Estimated Wafer Thermal Bow [um] --- *)
rTmp1 := rEstWaferBow_um;
bALM24_WaferBow_Shelved := bAlarmShelveThermal;

(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM24_WaferBow_HH_SP THEN
    rALM24_WaferBow_TimerHH_ms := rALM24_WaferBow_TimerHH_ms + (rDt * 1000.0);
    IF rALM24_WaferBow_TimerHH_ms >= rALM24_WaferBow_Debounce_ms THEN
        bALM24_WaferBow_ActHH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM24_WaferBow_HH_SP - rALM24_WaferBow_Deadband) THEN
    rALM24_WaferBow_TimerHH_ms := 0.0;
    bALM24_WaferBow_ActHH := FALSE;
END_IF;

(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)
IF rTmp1 >= rALM24_WaferBow_H_SP THEN
    rALM24_WaferBow_TimerH_ms := rALM24_WaferBow_TimerH_ms + (rDt * 1000.0);
    IF rALM24_WaferBow_TimerH_ms >= rALM24_WaferBow_Debounce_ms THEN
        bALM24_WaferBow_ActH := TRUE;
    END_IF;
ELSIF rTmp1 <= (rALM24_WaferBow_H_SP - rALM24_WaferBow_Deadband) THEN
    rALM24_WaferBow_TimerH_ms := 0.0;
    bALM24_WaferBow_ActH := FALSE;
END_IF;

(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM24_WaferBow_L_SP THEN
    rALM24_WaferBow_TimerL_ms := rALM24_WaferBow_TimerL_ms + (rDt * 1000.0);
    IF rALM24_WaferBow_TimerL_ms >= rALM24_WaferBow_Debounce_ms THEN
        bALM24_WaferBow_ActL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM24_WaferBow_L_SP + rALM24_WaferBow_Deadband) THEN
    rALM24_WaferBow_TimerL_ms := 0.0;
    bALM24_WaferBow_ActL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)
IF rTmp1 <= rALM24_WaferBow_LL_SP THEN
    rALM24_WaferBow_TimerLL_ms := rALM24_WaferBow_TimerLL_ms + (rDt * 1000.0);
    IF rALM24_WaferBow_TimerLL_ms >= rALM24_WaferBow_Debounce_ms THEN
        bALM24_WaferBow_ActLL := TRUE;
    END_IF;
ELSIF rTmp1 >= (rALM24_WaferBow_LL_SP + rALM24_WaferBow_Deadband) THEN
    rALM24_WaferBow_TimerLL_ms := 0.0;
    bALM24_WaferBow_ActLL := FALSE;
END_IF;

(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)
IF bALM24_WaferBow_Shelved THEN
    iALM24_WaferBow_ISAState := 4; (* Shelved *)
ELSE
    IF bALM24_WaferBow_ActHH OR bALM24_WaferBow_ActLL THEN
        bAlarmActiveAny := TRUE;
        bAlarmCriticalHH_LL := TRUE;
        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)
        IF bAlarmAckAll THEN bALM24_WaferBow_Acked := TRUE; ELSE bALM24_WaferBow_Acked := FALSE; END_IF;
        IF bALM24_WaferBow_Acked THEN iALM24_WaferBow_ISAState := 2; ELSE iALM24_WaferBow_ISAState := 1; END_IF;
    ELSIF bALM24_WaferBow_ActH OR bALM24_WaferBow_ActL THEN
        bAlarmActiveAny := TRUE;
        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN
            iHighestAlarmPriority := 2; (* Priority 2: High *)
        END_IF;
        IF bAlarmAckAll THEN bALM24_WaferBow_Acked := TRUE; END_IF;
        IF bALM24_WaferBow_Acked THEN iALM24_WaferBow_ISAState := 2; ELSE iALM24_WaferBow_ISAState := 1; END_IF;
    ELSE
        IF bAlarmAckAll THEN bALM24_WaferBow_Acked := TRUE; END_IF;
        IF bALM24_WaferBow_Acked THEN
            iALM24_WaferBow_ISAState := 0; (* Normal *)
        ELSE
            iALM24_WaferBow_ISAState := 3; (* Return-to-Normal Unacknowledged *)
        END_IF;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e      *)
(*          DUAL-CHANNEL CROSS-MONITORED INTERLOCKS & CLASS 1 CLEANROOM FLOW    *)
(* ============================================================================ *)

(* --- 6.1 SIF-01: Dual-Channel Emergency Stop Loop (20 [ms] Discrepancy Monitor) --- *)
IF bEStop_ChA_OK XOR bEStop_ChB_OK THEN
    rSIF_EStopDisc_ms := rSIF_EStopDisc_ms + (rDt * 1000.0);
    IF rSIF_EStopDisc_ms >= 20.0 THEN
        bSIF_EStopLatched := TRUE;
    END_IF;
ELSE
    rSIF_EStopDisc_ms := 0.0;
END_IF;
IF (NOT bEStop_ChA_OK) OR (NOT bEStop_ChB_OK) THEN
    bSIF_EStopLatched := TRUE;
END_IF;

(* --- 6.2 SIF-02: Dual-Channel Enclosure Guard Door & Light Curtain Interlock --- *)
IF bGuardDoor_ChA_OK XOR bGuardDoor_ChB_OK THEN
    rSIF_GuardDisc_ms := rSIF_GuardDisc_ms + (rDt * 1000.0);
    IF rSIF_GuardDisc_ms >= 20.0 THEN
        bSIF_GuardLatched := TRUE;
    END_IF;
ELSE
    rSIF_GuardDisc_ms := 0.0;
END_IF;
IF (NOT bGuardDoor_ChA_OK) OR (NOT bGuardDoor_ChB_OK) THEN
    bSIF_GuardLatched := TRUE;
END_IF;

(* --- 6.3 SIF-03: Thermo-Chuck Hardware Over-Temp / Cryo Limit Relay Interlock --- *)
IF bThermFuse_ChA_OK XOR bThermFuse_ChB_OK THEN
    rSIF_ThermDisc_ms := rSIF_ThermDisc_ms + (rDt * 1000.0);
    IF rSIF_ThermDisc_ms >= 20.0 THEN
        bSIF_ThermLatched := TRUE;
    END_IF;
ELSE
    rSIF_ThermDisc_ms := 0.0;
END_IF;
IF (NOT bThermFuse_ChA_OK) OR (NOT bThermFuse_ChB_OK) OR (rVotedChuckCore_degC > 165.0) OR (rVotedChuckCore_degC < -48.0) THEN
    bSIF_ThermLatched := TRUE;
END_IF;

(* --- 6.4 SIF-04: Piezo Z-Overdrive Probe Card Crush Protection (> 120.0 [N]) --- *)
IF (rVotedContactForce_N > 120.0) OR (rPiezoForce_ChA_N > 125.0) OR (rPiezoForce_ChB_N > 125.0) THEN
    bSIF_CrushLatched := TRUE;
END_IF;

(* --- 6.5 SIF-05: Chiller Dielectric Coolant Leak Detection Interlock --- *)
IF bCoolantLeak_ChA_OK XOR bCoolantLeak_ChB_OK THEN
    rSIF_LeakDisc_ms := rSIF_LeakDisc_ms + (rDt * 1000.0);
    IF rSIF_LeakDisc_ms >= 30.0 THEN
        bSIF_LeakLatched := TRUE;
    END_IF;
ELSE
    rSIF_LeakDisc_ms := 0.0;
END_IF;
IF (NOT bCoolantLeak_ChA_OK) OR (NOT bCoolantLeak_ChB_OK) THEN
    bSIF_LeakLatched := TRUE;
END_IF;

(* --- 6.6 SIF-06: ISO 14644-1 Class 1 Cleanroom Laminar Airflow & dP Interlock --- *)
IF (rCleanroomFlowVel_ms < 0.28) OR (rVotedCleanroomDP_Pa < 3.5) OR (rParticleCount_01um_m3 > 10.0) THEN
    bSIF_CleanroomLatched := TRUE;
    bSIF_CleanroomPurgeFault := TRUE;
ELSE
    bSIF_CleanroomPurgeFault := FALSE;
END_IF;

(* --- 6.7 Cat 4 PL e Non-Automatic Manual Reset Verification (Rising Edge Only) --- *)
IF bSafetyResetPB AND (NOT bSIF_ResetPrev) THEN
    IF bEStop_ChA_OK AND bEStop_ChB_OK AND (rSIF_EStopDisc_ms = 0.0) THEN
        bSIF_EStopLatched := FALSE;
    END_IF;
    IF bGuardDoor_ChA_OK AND bGuardDoor_ChB_OK AND (rSIF_GuardDisc_ms = 0.0) THEN
        bSIF_GuardLatched := FALSE;
    END_IF;
    IF bThermFuse_ChA_OK AND bThermFuse_ChB_OK AND (rVotedChuckCore_degC <= 150.0) AND (rVotedChuckCore_degC >= -40.0) THEN
        bSIF_ThermLatched := FALSE;
    END_IF;
    IF rVotedContactForce_N <= 5.0 THEN
        bSIF_CrushLatched := FALSE;
    END_IF;
    IF bCoolantLeak_ChA_OK AND bCoolantLeak_ChB_OK AND (rSIF_LeakDisc_ms = 0.0) THEN
        bSIF_LeakLatched := FALSE;
    END_IF;
    IF (rCleanroomFlowVel_ms >= 0.36) AND (rVotedCleanroomDP_Pa >= 8.0) AND (rParticleCount_01um_m3 <= 6.0) THEN
        bSIF_CleanroomLatched := FALSE;
    END_IF;
END_IF;
bSIF_ResetPrev := bSafetyResetPB;

(* --- 6.8 Drive Safe Torque Off (STO) & Peltier H-Bridge Contactor Outputs --- *)
bSIF_GlobalSafeTrip := bSIF_EStopLatched OR bSIF_GuardLatched OR bSIF_ThermLatched OR bSIF_CrushLatched OR bSIF_LeakLatched OR bSIF_CleanroomLatched;
IF bSIF_GlobalSafeTrip OR (NOT bEnable) THEN
    bSIF_SafeTorqueOff_Cmd := FALSE; (* Active-low dual-channel STO drop *)
    bSIF_ThermalPowerCut   := TRUE;  (* Open Peltier H-bridge safety contactors *)
    rCmdPeltierZ1_A        := 0.0;
    rCmdPeltierZ2_A        := 0.0;
    rCmdPeltierZ3_A        := 0.0;
    rCmdPiezoZ_V           := 0.0;
ELSE
    bSIF_SafeTorqueOff_Cmd := TRUE;  (* Servo drives permitted to energize *)
    bSIF_ThermalPowerCut   := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 7: ROLLING 50-WAFER SPC Cpk ENGINE & 32-BIT BIT-PACKED TELEMETRY      *)
(* ============================================================================ *)

(* --- 7.1 Capture Rolling 50-Wafer Quality Metrics on PackML Completing (State 15) --- *)
IF (iPackML_State = 15) AND (NOT bWaferDonePulsePrev) THEN
    arrSPC_Force_N[iSPC_WriteIdx]        := rVotedContactForce_N;
    arrSPC_Scrub_um[iSPC_WriteIdx]       := rVisScrubLength_um;
    arrSPC_ThermalDT_degC[iSPC_WriteIdx] := ABS(rVotedChuckCore_degC - rVotedChuckEdge_degC);
    arrSPC_RepeatXY_um[iSPC_WriteIdx]    := SQRT(((rTargetX_um - rHexEncX_um) * (rTargetX_um - rHexEncX_um)) + ((rTargetY_um - rHexEncY_um) * (rTargetY_um - rHexEncY_um)));
    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN
        iSPC_WriteIdx := 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
END_IF;
bWaferDonePulsePrev := (iPackML_State = 15);

(* --- 7.2 Rolling 50-Wafer Cpk Calculation: Z-Overdrive Contact Force [N] --- *)
rSPC_Mean := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rSPC_Mean := rSPC_Mean + arrSPC_Force_N[iIdx1];
END_FOR;
rSPC_Mean := rSPC_Mean / 50.0;
rSPC_SumSq := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rTmp1 := arrSPC_Force_N[iIdx1] - rSPC_Mean;
    rSPC_SumSq := rSPC_SumSq + (rTmp1 * rTmp1);
END_FOR;
rSPC_StdDev := SQRT(rSPC_SumSq / 49.0);
IF rSPC_StdDev < 0.0001 THEN
    rSPC_StdDev := 0.0001; (* Prevent division by zero on zero-variance run *)
END_IF;
rSPC_Cpu := ((rRecipeContactForce_N + 4.0) - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_Cpl := (rSPC_Mean - (rRecipeContactForce_N - 4.0)) / (3.0 * rSPC_StdDev);
IF rSPC_Cpu < rSPC_Cpl THEN
    rSPC_Force_Cpk := rSPC_Cpu;
ELSE
    rSPC_Force_Cpk := rSPC_Cpl;
END_IF;

(* --- 7.2 Rolling 50-Wafer Cpk Calculation: Probe Needle Scrub Length [um] --- *)
rSPC_Mean := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rSPC_Mean := rSPC_Mean + arrSPC_Scrub_um[iIdx1];
END_FOR;
rSPC_Mean := rSPC_Mean / 50.0;
rSPC_SumSq := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rTmp1 := arrSPC_Scrub_um[iIdx1] - rSPC_Mean;
    rSPC_SumSq := rSPC_SumSq + (rTmp1 * rTmp1);
END_FOR;
rSPC_StdDev := SQRT(rSPC_SumSq / 49.0);
IF rSPC_StdDev < 0.0001 THEN
    rSPC_StdDev := 0.0001; (* Prevent division by zero on zero-variance run *)
END_IF;
rSPC_Cpu := ((rRecipeScrubTarget_um + 5.0) - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_Cpl := (rSPC_Mean - (rRecipeScrubTarget_um - 5.0)) / (3.0 * rSPC_StdDev);
IF rSPC_Cpu < rSPC_Cpl THEN
    rSPC_Scrub_Cpk := rSPC_Cpu;
ELSE
    rSPC_Scrub_Cpk := rSPC_Cpl;
END_IF;

(* --- 7.2 Rolling 50-Wafer Cpk Calculation: Chuck Core-Edge Uniformity [deg C] --- *)
rSPC_Mean := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rSPC_Mean := rSPC_Mean + arrSPC_ThermalDT_degC[iIdx1];
END_FOR;
rSPC_Mean := rSPC_Mean / 50.0;
rSPC_SumSq := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rTmp1 := arrSPC_ThermalDT_degC[iIdx1] - rSPC_Mean;
    rSPC_SumSq := rSPC_SumSq + (rTmp1 * rTmp1);
END_FOR;
rSPC_StdDev := SQRT(rSPC_SumSq / 49.0);
IF rSPC_StdDev < 0.0001 THEN
    rSPC_StdDev := 0.0001; (* Prevent division by zero on zero-variance run *)
END_IF;
rSPC_Cpu := ((0.50) - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_Cpl := (rSPC_Mean - (0.0)) / (3.0 * rSPC_StdDev);
IF rSPC_Cpu < rSPC_Cpl THEN
    rSPC_Thermal_Cpk := rSPC_Cpu;
ELSE
    rSPC_Thermal_Cpk := rSPC_Cpl;
END_IF;

(* --- 7.2 Rolling 50-Wafer Cpk Calculation: Hexapod XY Repeatability [um] --- *)
rSPC_Mean := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rSPC_Mean := rSPC_Mean + arrSPC_RepeatXY_um[iIdx1];
END_FOR;
rSPC_Mean := rSPC_Mean / 50.0;
rSPC_SumSq := 0.0;
FOR iIdx1 := 1 TO 50 DO
    rTmp1 := arrSPC_RepeatXY_um[iIdx1] - rSPC_Mean;
    rSPC_SumSq := rSPC_SumSq + (rTmp1 * rTmp1);
END_FOR;
rSPC_StdDev := SQRT(rSPC_SumSq / 49.0);
IF rSPC_StdDev < 0.0001 THEN
    rSPC_StdDev := 0.0001; (* Prevent division by zero on zero-variance run *)
END_IF;
rSPC_Cpu := ((0.20) - rSPC_Mean) / (3.0 * rSPC_StdDev);
rSPC_Cpl := (rSPC_Mean - (0.0)) / (3.0 * rSPC_StdDev);
IF rSPC_Cpu < rSPC_Cpl THEN
    rSPC_Repeatability_Cpk := rSPC_Cpu;
ELSE
    rSPC_Repeatability_Cpk := rSPC_Cpl;
END_IF;

(* --- 7.3 Assemble 8x 32-Bit Industrial Telemetry & SECS/GEM Diagnostic Registers --- *)
(* dwStatusReg0: Bits 0..4=PackML State, Bits 5..9=ExecSubStep, Bit10=Enable, Bit11=Settled, Bit12=SoakReady, Bit13=VacVerified, Bit14=Aligned, Bit15=FirstContact *)
dwStatusReg0 := INT_TO_DWORD(iPackML_State AND 16#1F)
    OR SHL(INT_TO_DWORD(iExecSubStep AND 16#1F), 5)
    OR SHL(BOOL_TO_DWORD(bEnable), 10)
    OR SHL(BOOL_TO_DWORD(bDieSettledInTol), 11)
    OR SHL(BOOL_TO_DWORD(bThermoSoakReady), 12)
    OR SHL(BOOL_TO_DWORD(bVacHoldVerified), 13)
    OR SHL(BOOL_TO_DWORD(bWaferAlignedOK), 14)
    OR SHL(BOOL_TO_DWORD(bFirstContactDetected), 15)
    OR SHL(BOOL_TO_DWORD(bTesterSOT_Pulse), 16)
    OR SHL(BOOL_TO_DWORD(bTesterEOT_Pulse), 17)
    OR SHL(BOOL_TO_DWORD(bVisionTrigger), 18)
    OR SHL(BOOL_TO_DWORD(bNeedNeedlePolish), 19);

(* dwStatusReg1: 2oo3 TMR Triad Modes & Per-Channel Fault Map *)
dwStatusReg1 := INT_TO_DWORD(iT1_CoreT_Mode AND 16#03)
    OR SHL(INT_TO_DWORD(iT2_EdgeT_Mode AND 16#03), 2)
    OR SHL(INT_TO_DWORD(iT3_Force_Mode AND 16#03), 4)
    OR SHL(INT_TO_DWORD(iT4_HexZ_Mode AND 16#03), 6)
    OR SHL(INT_TO_DWORD(iT5_VacZ1_Mode AND 16#03), 8)
    OR SHL(INT_TO_DWORD(iT6_CleanDP_Mode AND 16#03), 10)
    OR SHL(BOOL_TO_DWORD(bT1_CoreT_FaultA), 12)
    OR SHL(BOOL_TO_DWORD(bT1_CoreT_FaultB), 13)
    OR SHL(BOOL_TO_DWORD(bT1_CoreT_FaultC), 14)
    OR SHL(BOOL_TO_DWORD(bT2_EdgeT_FaultA), 15)
    OR SHL(BOOL_TO_DWORD(bT2_EdgeT_FaultB), 16)
    OR SHL(BOOL_TO_DWORD(bT2_EdgeT_FaultC), 17)
    OR SHL(BOOL_TO_DWORD(bT3_Force_FaultA), 18)
    OR SHL(BOOL_TO_DWORD(bT3_Force_FaultB), 19)
    OR SHL(BOOL_TO_DWORD(bT3_Force_FaultC), 20)
    OR SHL(BOOL_TO_DWORD(bT4_HexZ_FaultA), 21)
    OR SHL(BOOL_TO_DWORD(bT4_HexZ_FaultB), 22)
    OR SHL(BOOL_TO_DWORD(bT4_HexZ_FaultC), 23)
    OR SHL(BOOL_TO_DWORD(bT5_VacZ1_FaultA), 24)
    OR SHL(BOOL_TO_DWORD(bT5_VacZ1_FaultB), 25)
    OR SHL(BOOL_TO_DWORD(bT5_VacZ1_FaultC), 26)
    OR SHL(BOOL_TO_DWORD(bT6_CleanDP_FaultA), 27)
    OR SHL(BOOL_TO_DWORD(bT6_CleanDP_FaultB), 28)
    OR SHL(BOOL_TO_DWORD(bT6_CleanDP_FaultC), 29);

(* dwStatusReg2: ISA-18.2 Active Alarm Flags Tags 01..16 (HH/LL Critical & H/L Warn) *)
dwStatusReg2 := BOOL_TO_DWORD(bALM01_ChuckCoreTemp_ActHH OR bALM01_ChuckCoreTemp_ActLL)
    OR SHL(BOOL_TO_DWORD(bALM02_ChuckMidTemp_ActHH OR bALM02_ChuckMidTemp_ActLL), 1)
    OR SHL(BOOL_TO_DWORD(bALM03_ChuckEdgeTemp_ActHH OR bALM03_ChuckEdgeTemp_ActLL), 2)
    OR SHL(BOOL_TO_DWORD(bALM04_ThermalGrad_ActHH OR bALM04_ThermalGrad_ActLL), 3)
    OR SHL(BOOL_TO_DWORD(bALM05_CoolantSupplyT_ActHH OR bALM05_CoolantSupplyT_ActLL), 4)
    OR SHL(BOOL_TO_DWORD(bALM06_CoolantReturnT_ActHH OR bALM06_CoolantReturnT_ActLL), 5)
    OR SHL(BOOL_TO_DWORD(bALM07_CoolantFlow_ActHH OR bALM07_CoolantFlow_ActLL), 6)
    OR SHL(BOOL_TO_DWORD(bALM08_CoolantPress_ActHH OR bALM08_CoolantPress_ActLL), 7)
    OR SHL(BOOL_TO_DWORD(bALM09_PiezoForce_ActHH OR bALM09_PiezoForce_ActLL), 8)
    OR SHL(BOOL_TO_DWORD(bALM10_HexErrX_ActHH OR bALM10_HexErrX_ActLL), 9)
    OR SHL(BOOL_TO_DWORD(bALM11_HexErrY_ActHH OR bALM11_HexErrY_ActLL), 10)
    OR SHL(BOOL_TO_DWORD(bALM12_HexErrZ_ActHH OR bALM12_HexErrZ_ActLL), 11)
    OR SHL(BOOL_TO_DWORD(bALM13_VacZone1_ActHH OR bALM13_VacZone1_ActLL), 12)
    OR SHL(BOOL_TO_DWORD(bALM14_VacZone2_ActHH OR bALM14_VacZone2_ActLL), 13)
    OR SHL(BOOL_TO_DWORD(bALM15_VacZone3_ActHH OR bALM15_VacZone3_ActLL), 14)
    OR SHL(BOOL_TO_DWORD(bALM16_CDAPurgeFlow_ActHH OR bALM16_CDAPurgeFlow_ActLL), 15);

(* dwStatusReg3: ISA-18.2 Active Alarm Flags Tags 17..24 + Global Alarm Priority *)
dwStatusReg3 := BOOL_TO_DWORD(bALM17_DewPoint_ActHH OR bALM17_DewPoint_ActLL)
    OR SHL(BOOL_TO_DWORD(bALM18_CleanroomVel_ActHH OR bALM18_CleanroomVel_ActLL), 1)
    OR SHL(BOOL_TO_DWORD(bALM19_CleanroomDP_ActHH OR bALM19_CleanroomDP_ActLL), 2)
    OR SHL(BOOL_TO_DWORD(bALM20_ParticleCnt_ActHH OR bALM20_ParticleCnt_ActLL), 3)
    OR SHL(BOOL_TO_DWORD(bALM21_ESDIonizer_ActHH OR bALM21_ESDIonizer_ActLL), 4)
    OR SHL(BOOL_TO_DWORD(bALM22_PeltierZ1Curr_ActHH OR bALM22_PeltierZ1Curr_ActLL), 5)
    OR SHL(BOOL_TO_DWORD(bALM23_ScrubLength_ActHH OR bALM23_ScrubLength_ActLL), 6)
    OR SHL(BOOL_TO_DWORD(bALM24_WaferBow_ActHH OR bALM24_WaferBow_ActLL), 7)
    OR SHL(BOOL_TO_DWORD(bAlarmActiveAny), 16)
    OR SHL(BOOL_TO_DWORD(bAlarmCriticalHH_LL), 17)
    OR SHL(INT_TO_DWORD(iHighestAlarmPriority AND 16#07), 18);

(* dwStatusReg4: ISO 13849-1 Category 4 PL e Safety SIF Latches & STO Feedback *)
dwStatusReg4 := BOOL_TO_DWORD(bSIF_GlobalSafeTrip)
    OR SHL(BOOL_TO_DWORD(bSIF_SafeTorqueOff_Cmd), 1)
    OR SHL(BOOL_TO_DWORD(bSTO_Feedback_OK), 2)
    OR SHL(BOOL_TO_DWORD(bSIF_ThermalPowerCut), 3)
    OR SHL(BOOL_TO_DWORD(bSIF_EStopLatched), 4)
    OR SHL(BOOL_TO_DWORD(bSIF_GuardLatched), 5)
    OR SHL(BOOL_TO_DWORD(bSIF_ThermLatched), 6)
    OR SHL(BOOL_TO_DWORD(bSIF_CrushLatched), 7)
    OR SHL(BOOL_TO_DWORD(bSIF_LeakLatched), 8)
    OR SHL(BOOL_TO_DWORD(bSIF_CleanroomLatched), 9);

(* dwStatusReg5: Vacuum Chuck Zone Valves, Lift Pins & Cryo/Heat Mode *)
dwStatusReg5 := BOOL_TO_DWORD(bCmdVacZone1_Valve)
    OR SHL(BOOL_TO_DWORD(bCmdVacZone2_Valve), 1)
    OR SHL(BOOL_TO_DWORD(bCmdVacZone3_Valve), 2)
    OR SHL(BOOL_TO_DWORD(bCmdVacBreak_BlowOff), 3)
    OR SHL(BOOL_TO_DWORD(bCmdLiftPinsUp), 4)
    OR SHL(BOOL_TO_DWORD(rTempRampTarget_degC < 0.0), 5)
    OR SHL(BOOL_TO_DWORD(rTempRampTarget_degC > 85.0), 6)
    OR SHL(BOOL_TO_DWORD(bAlarmShelveThermal), 7);

(* dwStatusReg6: Vision Confidence & Die Binning Summary *)
dwStatusReg6 := INT_TO_DWORD(iCurrentDieIdx AND 16#3FF)
    OR SHL(INT_TO_DWORD(iDiesPassed AND 16#3FF), 10)
    OR SHL(INT_TO_DWORD(iDiesFailed AND 16#3FF), 20)
    OR SHL(BOOL_TO_DWORD(bVisionResultValid), 30);

(* dwStatusReg7: MPC Convergence & 50-Wafer SPC Cpk Capability Flags (>= 1.33 Gate) *)
dwStatusReg7 := BOOL_TO_DWORD(bMPC_Converged)
    OR SHL(BOOL_TO_DWORD(rSPC_Force_Cpk >= 1.33), 1)
    OR SHL(BOOL_TO_DWORD(rSPC_Scrub_Cpk >= 1.33), 2)
    OR SHL(BOOL_TO_DWORD(rSPC_Thermal_Cpk >= 1.33), 3)
    OR SHL(BOOL_TO_DWORD(rSPC_Repeatability_Cpk >= 1.33), 4)
    OR SHL(INT_TO_DWORD(iSPC_SampleCount AND 16#3F), 8);

END_FUNCTION_BLOCK