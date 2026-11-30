FUNCTION_BLOCK FB_Electronics_FlipChip_ThermalCompressionBonder
(* ============================================================================ *)
(* MODULE      : FB_Electronics_FlipChip_ThermalCompressionBonder              *)
(* DOMAIN      : Electronics & Semiconductor Packaging - Advanced Flip-Chip TCB *)
(* STANDARD    : IEC 61131-3 Ed.3 Structured Text / ISA-88 / ISA-18.2 / PL e    *)
(* ARCHITECTURE: 2oo3 TMR + 8x8 State-Space + N=8 MPC + 17-State PackML + SPC   *)
(* PERFORMANCE : <0.5 [um] Align, 0.5-500 [N] <1 [ms] Settle, 200 [K/s], <20ppm *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Master Clock, Mode & PackML Operator Commands --- *)
    bEnable                  : BOOL := FALSE;    (* Master FB enable command [-] *)
    rCycleTime_ms            : LREAL := 0.25;    (* Deterministic PLC scan period [ms] *)
    bCmdStart                : BOOL := FALSE;    (* PackML operator Start command [-] *)
    bCmdStop                 : BOOL := FALSE;    (* PackML operator Stop command [-] *)
    bCmdHold                 : BOOL := FALSE;    (* PackML operator Hold command [-] *)
    bCmdUnhold               : BOOL := FALSE;    (* PackML operator Unhold command [-] *)
    bCmdSuspend              : BOOL := FALSE;    (* PackML operator Suspend command [-] *)
    bCmdUnsuspend            : BOOL := FALSE;    (* PackML operator Unsuspend command [-] *)
    bCmdReset                : BOOL := FALSE;    (* PackML operator Reset command [-] *)
    bCmdAbort                : BOOL := FALSE;    (* PackML operator Abort command [-] *)
    bCmdClear                : BOOL := FALSE;    (* PackML operator Clear fault command [-] *)
    bAutoMode                : BOOL := TRUE;     (* TRUE=MPC Auto, FALSE=Manual trim [-] *)
    bAlarmAckAll             : BOOL := FALSE;    (* ISA-18.2 global alarm acknowledge [-] *)
    bSpcResetStats           : BOOL := FALSE;    (* Reset 50-substrate SPC circular buffer [-] *)

    (* --- Recipe & Process Setpoints --- *)
    rSpBondForce_N           : LREAL := 180.0;   (* Target TCB Z-compression force 0.5..500 [N] *)
    rSpPreBondForce_N        : LREAL := 12.0;    (* Initial touchdown soft-land preload [N] *)
    rSpPeakTemp_C            : LREAL := 365.0;   (* Target ceramic pulse-heater peak [deg C] *)
    rSpPreHeatTemp_C         : LREAL := 150.0;   (* Pre-touchdown tool idle temperature [deg C] *)
    rSpHeatRampRate_Ks       : LREAL := 200.0;   (* Pulse-heater ramp rate up to 200 [K/s] *)
    rSpCoolRampRate_Ks       : LREAL := 120.0;   (* N2 quench cooling ramp rate [K/s] *)
    rSpBondDwell_ms          : LREAL := 850.0;   (* Reflow thermal compression dwell time [ms] *)
    rSpAnvilTemp_C           : LREAL := 100.0;   (* Heated vacuum anvil stage setpoint [deg C] *)
    rSpTargetO2_ppm          : LREAL := 12.0;    (* N2 purge chamber O2 target < 20 [ppm] *)
    rSpEnclosurePress_mbar   : LREAL := 2.5;     (* Positive laminar N2 overpressure [mbar] *)
    rSpTargetBLT_um          : LREAL := 18.5;    (* Target solder/Cu-pillar bond line thickness [um] *)
    rSpAlignX_um             : LREAL := 0.0;     (* Target die-to-substrate X offset [um] *)
    rSpAlignY_um             : LREAL := 0.0;     (* Target die-to-substrate Y offset [um] *)
    rSpAlignTheta_urad       : LREAL := 0.0;     (* Target die-to-substrate yaw angle [urad] *)
    rSpVacuumHold_mbar       : LREAL := -820.0;  (* Anvil substrate vacuum hold-down [mbar] *)
    rSpDieVacuum_mbar        : LREAL := -760.0;  (* Bond tool die pick vacuum [mbar] *)

    (* --- Triad 1: High-Bandwidth Z-Force Load Cell / Piezo Sensor Channels [N] --- *)
    rForceSens_ChA_N         : LREAL := 0.0;     (* Z-force strain/piezo channel A [N] *)
    rForceSens_ChB_N         : LREAL := 0.0;     (* Z-force strain/piezo channel B [N] *)
    rForceSens_ChC_N         : LREAL := 0.0;     (* Z-force strain/piezo channel C [N] *)

    (* --- Triad 2: Ceramic Pulse-Heater Thin-Film Pt1000 RTD Channels [deg C] --- *)
    rToolTemp_ChA_C          : LREAL := 25.0;    (* Pulse-heater Zone-1 center RTD A [deg C] *)
    rToolTemp_ChB_C          : LREAL := 25.0;    (* Pulse-heater Zone-1 center RTD B [deg C] *)
    rToolTemp_ChC_C          : LREAL := 25.0;    (* Pulse-heater Zone-1 center RTD C [deg C] *)
    rToolTempZone2_C         : LREAL := 25.0;    (* Pulse-heater Zone-2 perimeter RTD [deg C] *)
    rToolTempZone3_C         : LREAL := 25.0;    (* Pulse-heater Zone-3 perimeter RTD [deg C] *)
    rToolTempZone4_C         : LREAL := 25.0;    (* Pulse-heater Zone-4 guard ring RTD [deg C] *)

    (* --- Triad 3: Sub-Micron Z-Axis Optical Encoder & Laser Interferometer [um] --- *)
    rZPos_ChA_um             : LREAL := 25000.0; (* Bond head Z optical scale 5nm Ch A [um] *)
    rZPos_ChB_um             : LREAL := 25000.0; (* Bond head Z optical scale 5nm Ch B [um] *)
    rZPos_ChC_um             : LREAL := 25000.0; (* Bond head Z laser interferometer Ch C [um] *)

    (* --- Triad 4: Active Nitrogen Enclosure Zirconia O2 Analyzers [ppm] --- *)
    rO2Conc_ChA_ppm          : LREAL := 15.0;    (* Chamber Zirconia O2 sensor Ch A [ppm] *)
    rO2Conc_ChB_ppm          : LREAL := 15.0;    (* Chamber Zirconia O2 sensor Ch B [ppm] *)
    rO2Conc_ChC_ppm          : LREAL := 15.0;    (* Chamber Zirconia O2 sensor Ch C [ppm] *)
    rChamberDiffPress_mbar   : LREAL := 2.5;     (* Purge shroud differential pressure [mbar] *)
    rN2SupplyPress_bar       : LREAL := 5.8;     (* Ultra-high-purity N2 header pressure [bar] *)

    (* --- Triad 5: Heated Anvil Stage Vacuum & Thermal Sensors [mbar], [deg C] --- *)
    rAnvilVac_ChA_mbar       : LREAL := -820.0;  (* Anvil chuck vacuum transducer Ch A [mbar] *)
    rAnvilVac_ChB_mbar       : LREAL := -820.0;  (* Anvil chuck vacuum transducer Ch B [mbar] *)
    rAnvilVac_ChC_mbar       : LREAL := -820.0;  (* Anvil chuck vacuum transducer Ch C [mbar] *)
    rDiePickVac_mbar         : LREAL := 0.0;     (* Bond collet die pick vacuum [mbar] *)

    (* --- Triad 6: Heated Anvil Stage RTD Array [deg C] --- *)
    rAnvilTemp_ChA_C         : LREAL := 100.0;   (* Heated anvil RTD sensor Ch A [deg C] *)
    rAnvilTemp_ChB_C         : LREAL := 100.0;   (* Heated anvil RTD sensor Ch B [deg C] *)
    rAnvilTemp_ChC_C         : LREAL := 100.0;   (* Heated anvil RTD sensor Ch C [deg C] *)
    rAmbientTemp_C           : LREAL := 21.5;    (* Cleanroom granite frame reference [deg C] *)

    (* --- Multi-Camera Machine Vision & Stage Air-Bearing / Piezo Feedback --- *)
    bVisionDataValid         : BOOL := FALSE;    (* Dual-camera optical strobe lock valid [-] *)
    rVisionDieX_um           : LREAL := 0.0;     (* Up-looking camera die fiducial X [um] *)
    rVisionDieY_um           : LREAL := 0.0;     (* Up-looking camera die fiducial Y [um] *)
    rVisionDieTheta_urad     : LREAL := 0.0;     (* Up-looking camera die fiducial yaw [urad] *)
    rVisionSubX_um           : LREAL := 0.0;     (* Down-looking camera substrate pad X [um] *)
    rVisionSubY_um           : LREAL := 0.0;     (* Down-looking camera substrate pad Y [um] *)
    rVisionSubTheta_urad     : LREAL := 0.0;     (* Down-looking camera substrate yaw [urad] *)
    rStageX_Enc_um           : LREAL := 0.0;     (* Air-bearing X interferometer feedback [um] *)
    rStageY_Enc_um           : LREAL := 0.0;     (* Air-bearing Y interferometer feedback [um] *)
    rStageTheta_Enc_urad     : LREAL := 0.0;     (* Air-bearing Theta encoder feedback [urad] *)
    rCoplanarityTiltX_urad   : LREAL := 0.0;     (* Gimbal pitch tilt sensor X [urad] *)
    rCoplanarityTiltY_urad   : LREAL := 0.0;     (* Gimbal roll tilt sensor Y [urad] *)
    rVoiceCoilCurrFb_A       : LREAL := 0.0;     (* Voice-coil actuator phase current fb [A] *)
    rAirBearingSupply_bar    : LREAL := 4.5;     (* CDA air-bearing manifold pressure [bar] *)
    rCoolingWaterFlow_lpm    : LREAL := 4.2;     (* Bond head cooling jacket flow [lpm] *)

    (* --- Manual Override Inputs (Active when bAutoMode = FALSE) --- *)
    rManVcaCurrent_A         : LREAL := 0.0;     (* Manual voice-coil current trim [A] *)
    rManPulseHeat_pct        : LREAL := 0.0;     (* Manual ceramic heater power [%] *)
    rManPiezoX_um            : LREAL := 0.0;     (* Manual X nanopositioner trim [um] *)
    rManPiezoY_um            : LREAL := 0.0;     (* Manual Y nanopositioner trim [um] *)
    rManAnvilHeat_pct        : LREAL := 0.0;     (* Manual anvil heater power [%] *)
    rManN2Flow_slpm          : LREAL := 25.0;    (* Manual N2 purge flow [slpm] *)

    (* --- Dual-Channel ISO 13849-1 Cat 4 PL e Safety Inputs --- *)
    bSifEstop_Ch1            : BOOL := TRUE;     (* Dual-channel E-Stop contact 1 (NC) [-] *)
    bSifEstop_Ch2            : BOOL := TRUE;     (* Dual-channel E-Stop contact 2 (NC) [-] *)
    bSifLightCurtain_Ch1     : BOOL := TRUE;     (* Load/unload optical curtain OSSD1 [-] *)
    bSifLightCurtain_Ch2     : BOOL := TRUE;     (* Load/unload optical curtain OSSD2 [-] *)
    bSifHoodInterlock_Ch1    : BOOL := TRUE;     (* Enclosure hood RFID switch Ch1 [-] *)
    bSifHoodInterlock_Ch2    : BOOL := TRUE;     (* Enclosure hood RFID switch Ch2 [-] *)
    bSifOverTempCutout_Ch1   : BOOL := TRUE;     (* Hardware thermal fuse relay Ch1 [-] *)
    bSifOverTempCutout_Ch2   : BOOL := TRUE;     (* Hardware thermal fuse relay Ch2 [-] *)
    bSifVcaStoEdm_Ch1        : BOOL := TRUE;     (* VCA Safe Torque Off EDM feedback 1 [-] *)
    bSifVcaStoEdm_Ch2        : BOOL := TRUE;     (* VCA Safe Torque Off EDM feedback 2 [-] *)
    bSifSsrContactorEdm_Ch1  : BOOL := TRUE;     (* Pulse-heater main contactor EDM 1 [-] *)
    bSifSsrContactorEdm_Ch2  : BOOL := TRUE;     (* Pulse-heater main contactor EDM 2 [-] *)
    bSifSafetyResetPulse     : BOOL := FALSE;    (* Rising-edge safety relay reset [-] *)
    bSubstratePresent        : BOOL := FALSE;    (* Optical substrate presence sensor [-] *)
    bDiePresentOnWafer       : BOOL := FALSE;    (* Wafer table die ready interlock [-] *)
END_VAR

VAR_OUTPUT
    (* --- Primary Actuator & Motion Commands --- *)
    rCmdVcaCurrent_A         : LREAL := 0.0;     (* Voice-coil actuator current command [A] *)
    rCmdPulseHeatZ1_pct      : LREAL := 0.0;     (* Ceramic pulse-heater Zone-1 PWM [%] *)
    rCmdPulseHeatZ2_pct      : LREAL := 0.0;     (* Ceramic pulse-heater Zone-2 PWM [%] *)
    rCmdPulseHeatZ3_pct      : LREAL := 0.0;     (* Ceramic pulse-heater Zone-3 PWM [%] *)
    rCmdPulseHeatZ4_pct      : LREAL := 0.0;     (* Ceramic pulse-heater Zone-4 PWM [%] *)
    rCmdStagePiezoX_um       : LREAL := 0.0;     (* Fine piezo X alignment command [um] *)
    rCmdStagePiezoY_um       : LREAL := 0.0;     (* Fine piezo Y alignment command [um] *)
    rCmdStageTheta_urad      : LREAL := 0.0;     (* Fine yaw alignment command [urad] *)
    rCmdAnvilHeat_pct        : LREAL := 0.0;     (* Heated vacuum anvil SSR duty [%] *)
    rCmdN2PurgeFlow_slpm     : LREAL := 0.0;     (* Active N2 mass flow setpoint [slpm] *)
    rCmdN2QuenchValve_pct    : LREAL := 0.0;     (* High-flow N2 cooling quench valve [%] *)
    bCmdAnvilVacuumValve     : BOOL := FALSE;    (* Heated anvil vacuum solenoid cmd [-] *)
    bCmdDieColletVacValve    : BOOL := FALSE;    (* Bond tool die pick vacuum solenoid [-] *)
    bCmdDieBlowOffPulse      : BOOL := FALSE;    (* Controlled N2 release blow-off [-] *)
    bCmdVisionStrobeTrig     : BOOL := FALSE;    (* Dual-camera optical capture trigger [-] *)

    (* --- Voted Process Measurements & Estimated States --- *)
    rVotedZForce_N           : LREAL := 0.0;     (* 2oo3 voted dynamic Z-force [N] *)
    rVotedToolTemp_C         : LREAL := 25.0;    (* 2oo3 voted ceramic heater temp [deg C] *)
    rVotedZPos_um            : LREAL := 25000.0; (* 2oo3 voted bond head Z height [um] *)
    rVotedO2Conc_ppm         : LREAL := 15.0;    (* 2oo3 voted chamber O2 [ppm] *)
    rVotedAnvilVac_mbar      : LREAL := 0.0;     (* 2oo3 voted anvil vacuum [mbar] *)
    rVotedAnvilTemp_C        : LREAL := 100.0;   (* 2oo3 voted anvil temperature [deg C] *)
    rEstAlignRadialErr_nm    : LREAL := 0.0;     (* Estimated 2D alignment error [nm] *)
    rEstThermalZDrift_um     : LREAL := 0.0;     (* Estimated thermo-mechanical Z drift [um] *)
    rEstTouchdownSettle_ms   : LREAL := 0.0;     (* Measured last touchdown settle time [ms] *)
    rEstMeasuredBLT_um       : LREAL := 0.0;     (* Post-bond measured BLT [um] *)

    (* --- PackML & Bond Cycle Status Outputs --- *)
    iPackMLState             : INT := 2;         (* PackML active state ID (0..17) [-] *)
    iBondCycleStep           : INT := 0;         (* Sub-cycle TCB step ID (0..12) [-] *)
    bReadyForNextDie         : BOOL := FALSE;    (* Handshake ready for wafer pick [-] *)
    bBondCycleComplete       : BOOL := FALSE;    (* Single die bond cycle completed [-] *)
    udiBondedDieCount        : UDINT := 0;       (* Cumulative bonded die counter [-] *)
    rMpcObjectiveCost        : LREAL := 0.0;     (* Evaluated MPC quadratic cost J [-] *)

    (* --- Safety, Alarm & SPC Outputs --- *)
    bSafetyTripActive        : BOOL := FALSE;    (* Cat 4 PL e safety trip latched [-] *)
    bCmdStoEnable_VCA        : BOOL := FALSE;    (* Safe Torque Off permit to VCA drive [-] *)
    bCmdMainHeaterContactor  : BOOL := FALSE;    (* Safety contactor permit for pulse heat [-] *)
    iHighestAlarmPriority    : INT := 0;         (* Active ISA-18.2 max priority (0..4) [-] *)
    iActiveAlarmCount        : INT := 0;         (* Count of unacknowledged/active alarms [-] *)
    rSpcForceCpk             : LREAL := 0.0;     (* 50-die rolling Z-force Cpk [-] *)
    rSpcAlignCpk             : LREAL := 0.0;     (* 50-die rolling <0.5um alignment Cpk [-] *)
    rSpcTempCpk              : LREAL := 0.0;     (* 50-die rolling peak temp Cpk [-] *)
    rSpcBltCpk               : LREAL := 0.0;     (* 50-die rolling BLT Cpk [-] *)
    bSpcCapabilityPass       : BOOL := TRUE;     (* TRUE when all Cpk >= 1.67 [-] *)

    (* --- 32-Bit Packed Diagnostic & Telemetry Registers --- *)
    dwStatusWord0            : DWORD := 16#0;    (* Bit-packed FSM, TMR & motion status [-] *)
    dwStatusWord1            : DWORD := 16#0;    (* Bit-packed thermal, N2 & vacuum status [-] *)
    dwAlarmWord0             : DWORD := 16#0;    (* Bit-packed ISA-18.2 alarms 0..17 [-] *)
    dwSafetyDiagWord         : DWORD := 16#0;    (* Bit-packed Cat 4 PL e channel diag [-] *)
    dwSpcHealthWord          : DWORD := 16#0;    (* Bit-packed SPC Nelson rules & Cpk [-] *)
END_VAR

VAR
    (* --- 1. Initialization & Deterministic Timing --- *)
    bMatricesInitialized     : BOOL := FALSE;    (* One-shot state-space init flag [-] *)
    rDt_s                    : LREAL := 0.00025; (* Scan period in seconds [s] *)
    iIdxR                    : INT := 0;         (* General matrix row loop index [-] *)
    iIdxC                    : INT := 0;         (* General matrix column loop index [-] *)
    iIdxK                    : INT := 0;         (* MPC horizon step loop index [-] *)
    iIdxIter                 : INT := 0;         (* MPC PGD iteration loop index [-] *)

    (* --- 2. Discrete 8x8 State-Space Matrices (A, B, C, D) & Observer --- *)
    A_Sys                    : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Discrete state transition matrix [-] *)
    B_Sys                    : ARRAY[0..7, 0..5] OF LREAL; (* 8x6 Discrete input coupling matrix [-] *)
    C_Sys                    : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Output observation matrix [-] *)
    D_Sys                    : ARRAY[0..7, 0..5] OF LREAL; (* 8x6 Direct feedthrough matrix [-] *)
    L_Obs                    : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Luenberger observer gain matrix [-] *)
    x_State                  : ARRAY[0..7] OF LREAL;       (* Estimated state vector x[k] *)
    x_Next                   : ARRAY[0..7] OF LREAL;       (* Propagated state vector x[k+1] *)
    x_Ref                    : ARRAY[0..7] OF LREAL;       (* Dynamic reference state trajectory *)
    u_Act                    : ARRAY[0..5] OF LREAL;       (* Active 6-channel actuator vector u[k] *)
    u_Prev                   : ARRAY[0..5] OF LREAL;       (* Previous scan actuator vector u[k-1] *)
    y_Pred                   : ARRAY[0..7] OF LREAL;       (* Predicted output vector y_hat[k] *)
    y_Meas                   : ARRAY[0..7] OF LREAL;       (* Voted measured output vector y[k] *)
    y_Innov                  : ARRAY[0..7] OF LREAL;       (* Observer innovation (y_meas - y_pred) *)
    rThermalExpansionCoeff   : LREAL := 4.2E-6;            (* SiC/Invar head CTE [m/m/K] *)
    rEffectiveHeadLen_um     : LREAL := 42000.0;           (* Heated quill thermal length [um] *)
    rAbbeOffsetZ_um          : LREAL := 18500.0;           (* Z Abbe offset for X/Y drift [um] *)
    rVcaForceConst_NperA     : LREAL := 48.5;              (* Voice-coil motor constant [N/A] *)
    rVcaMovingMass_kg        : LREAL := 1.45;              (* Moving bond-head mass [kg] *)
    rSqueezeFilmDamp_Ns_m    : LREAL := 32.0;              (* Air-bearing / squeeze damping [N*s/m] *)
    rToolThermalCap_J_K      : LREAL := 2.85;              (* Ceramic heater thermal mass [J/K] *)
    rToolConvLoss_W_K        : LREAL := 0.42;              (* N2 convective heat loss [W/K] *)
    rMaxHeaterPower_W        : LREAL := 1200.0;            (* Ceramic pulse-heater peak power [W] *)
    rChamberVol_L            : LREAL := 18.5;              (* N2 purge micro-enclosure volume [L] *)

    (* --- 3. Receding-Horizon MPC (N=8 Unrolled Fast + Thermal Horizon) --- *)
    N_HORIZON                : INT := 10;                  (* Reference thermal horizon constant [-] *)
    N_MPC_STEPS              : INT := 8;                   (* Unrolled fast TCB MPC steps (0..7) [-] *)
    Q_MPC                    : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 State penalty matrix Q [-] *)
    R_MPC                    : ARRAY[0..5, 0..5] OF LREAL; (* 6x6 Control penalty matrix R [-] *)
    P_MPC                    : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Terminal Riccati penalty P [-] *)
    x_Pred                   : ARRAY[0..8, 0..7] OF LREAL; (* Predicted states x[k] for k=0..8 *)
    u_Horiz                  : ARRAY[0..7, 0..5] OF LREAL; (* Control sequence u[k] for k=0..7 *)
    u_Grad                   : ARRAY[0..7, 0..5] OF LREAL; (* Cost gradient dJ/du[k] for k=0..7 *)
    lambda_Costate           : ARRAY[0..8, 0..7] OF LREAL; (* Adjoint costate vectors lambda[k] *)
    u_Min                    : ARRAY[0..5] OF LREAL;       (* Actuator lower box bounds *)
    u_Max                    : ARRAY[0..5] OF LREAL;       (* Actuator upper box bounds *)
    du_SlewMax               : ARRAY[0..5] OF LREAL;       (* Per-scan actuator slew rate limits *)
    rMpcStepSize             : LREAL := 0.015;             (* PGD gradient step size alpha [-] *)
    rMpcCostCurr             : LREAL := 0.0;               (* Current PGD iteration cost J [-] *)
    rMpcCostPrev             : LREAL := 0.0;               (* Previous PGD iteration cost J [-] *)
    rZForceFeedFwd_A         : LREAL := 0.0;               (* Touchdown impact feedforward [A] *)
    rHeaterFeedFwd_pct       : LREAL := 0.0;               (* 200 K/s pulse ramp feedforward [%] *)
    rZoneBalanceBias2        : LREAL := 0.0;               (* Zone-2 thermal trim [%] *)
    rZoneBalanceBias3        : LREAL := 0.0;               (* Zone-3 thermal trim [%] *)
    rZoneBalanceBias4        : LREAL := 0.0;               (* Zone-4 guard thermal trim [%] *)

    (* --- 4. 2oo3 Triple Modular Redundancy (TMR) Voting Structures (6 Triads) --- *)
    (* Triad indices: 0=ZForce[N], 1=ToolTemp[degC], 2=ZPos[um], 3=O2[ppm], 4=AnvilVac[mbar], 5=AnvilTemp[degC] *)
    arrTmrChA                : ARRAY[0..5] OF LREAL;       (* Raw channel A readings *)
    arrTmrChB                : ARRAY[0..5] OF LREAL;       (* Raw channel B readings *)
    arrTmrChC                : ARRAY[0..5] OF LREAL;       (* Raw channel C readings *)
    arrTmrVoted              : ARRAY[0..5] OF LREAL;       (* 2oo3 voted/degraded outputs *)
    arrTmrPrevValid          : ARRAY[0..5] OF LREAL;       (* Bumpless hold last valid output *)
    arrTmrTol                : ARRAY[0..5] OF LREAL;       (* Pairwise discrepancy tolerances *)
    arrTmrRangeMin           : ARRAY[0..5] OF LREAL;       (* Physical sensor min OOR bound *)
    arrTmrRangeMax           : ARRAY[0..5] OF LREAL;       (* Physical sensor max OOR bound *)
    arrTmrDiscTimerAB_ms     : ARRAY[0..5] OF LREAL;       (* Discrepancy timer A-B [ms] *)
    arrTmrDiscTimerBC_ms     : ARRAY[0..5] OF LREAL;       (* Discrepancy timer B-C [ms] *)
    arrTmrDiscTimerAC_ms     : ARRAY[0..5] OF LREAL;       (* Discrepancy timer A-C [ms] *)
    rTmrDiscLimit_ms         : LREAL := 25.0;              (* TMR discrepancy trip window [ms] *)
    arrTmrFaultA             : ARRAY[0..5] OF BOOL;        (* Latched channel A fault flags *)
    arrTmrFaultB             : ARRAY[0..5] OF BOOL;        (* Latched channel B fault flags *)
    arrTmrFaultC             : ARRAY[0..5] OF BOOL;        (* Latched channel C fault flags *)
    arrTmrMode               : ARRAY[0..5] OF INT;         (* 3=2oo3, 2=1oo2, 1=Single, 0=Fail *)
    arrTmrDiscrepancyAlarm   : ARRAY[0..5] OF BOOL;        (* Triad discrepancy alarm bit *)
    arrTmrTotalLoss          : ARRAY[0..5] OF BOOL;        (* Triad complete voting loss *)

    (* --- 5. PackML 17-State FSM & TCB Sub-Cycle Variables --- *)
    eState                   : INT := 2;                   (* PackML state (starts STOPPED=2) *)
    ePrevState               : INT := 2;                   (* Previous scan PackML state *)
    rStateDwell_ms           : LREAL := 0.0;               (* Time in current PackML state [ms] *)
    iSubStep                 : INT := 0;                   (* Execute bonding sub-step 0..11 *)
    rSubStepTimer_ms         : LREAL := 0.0;               (* Time in current bonding sub-step [ms] *)
    bPurgeReady              : BOOL := FALSE;              (* O2 < 20 ppm & press OK [-] *)
    bAnvilThermalReady       : BOOL := FALSE;              (* Anvil within 100 +/- 1.5 [deg C] [-] *)
    bVisionAligned           : BOOL := FALSE;              (* Radial error < 0.5 [um] & yaw OK [-] *)
    bTouchdownDetected       : BOOL := FALSE;              (* Contact transition force spike [-] *)
    bTouchdownSettled        : BOOL := FALSE;              (* Force error < 1.5% within 1 [ms] [-] *)
    rTouchdownStart_ms       : LREAL := 0.0;               (* Timestamp of initial contact [ms] *)
    rMeasuredPeakTemp_C      : LREAL := 0.0;               (* Cycle peak ceramic tool temp [deg C] *)
    rMeasuredPeakForce_N     : LREAL := 0.0;               (* Cycle peak compression force [N] *)
    rTouchdownZ_um           : LREAL := 0.0;               (* Z height at initial contact [um] *)
    rReleaseZ_um             : LREAL := 0.0;               (* Z height after compression dwell [um] *)
    rVisionAlignErrX_um      : LREAL := 0.0;               (* Closed-loop die-pad X error [um] *)
    rVisionAlignErrY_um      : LREAL := 0.0;               (* Closed-loop die-pad Y error [um] *)
    rVisionAlignErrTh_urad   : LREAL := 0.0;               (* Closed-loop die-pad yaw error [urad] *)
    rDynamicRefTemp_C        : LREAL := 25.0;              (* Slew-limited 200 K/s temp traj [deg C] *)
    rDynamicRefForce_N       : LREAL := 0.0;               (* Slew-limited force trajectory [N] *)
    rDynamicRefZ_um          : LREAL := 25000.0;           (* Smooth Z-approach profile [um] *)

    (* --- 6. ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix (18 Channels) --- *)
    (* Channels 0..17 cover Force, ToolTemp1..4, ZPos, O2, AnvilVac, AnvilTemp, AlignErr, Coplanarity, etc. *)
    arrAlmPV                 : ARRAY[0..17] OF LREAL;      (* Alarm Process Variables *)
    arrAlmHH_Lim             : ARRAY[0..17] OF LREAL;      (* High-High trip limit *)
    arrAlmH_Lim              : ARRAY[0..17] OF LREAL;      (* High trip limit *)
    arrAlmL_Lim              : ARRAY[0..17] OF LREAL;      (* Low trip limit *)
    arrAlmLL_Lim             : ARRAY[0..17] OF LREAL;      (* Low-Low trip limit *)
    arrAlmDeadband           : ARRAY[0..17] OF LREAL;      (* Hysteresis deadband *)
    arrAlmOnDelay_ms         : ARRAY[0..17] OF LREAL;      (* On-debounce time [ms] *)
    arrAlmOffDelay_ms        : ARRAY[0..17] OF LREAL;      (* Off-debounce time [ms] *)
    arrAlmTimerOn_ms         : ARRAY[0..17] OF LREAL;      (* Active on-debounce accumulator [ms] *)
    arrAlmTimerOff_ms        : ARRAY[0..17] OF LREAL;      (* Active off-debounce accumulator [ms] *)
    arrAlmStateHH            : ARRAY[0..17] OF BOOL;       (* Latched/active HH state *)
    arrAlmStateH             : ARRAY[0..17] OF BOOL;       (* Active H state *)
    arrAlmStateL             : ARRAY[0..17] OF BOOL;       (* Active L state *)
    arrAlmStateLL            : ARRAY[0..17] OF BOOL;       (* Latched/active LL state *)
    arrAlmUnacked            : ARRAY[0..17] OF BOOL;       (* ISA-18.2 unacknowledged flag *)
    arrAlmShelved            : ARRAY[0..17] OF BOOL;       (* Operator temporary shelf flag *)
    arrAlmPriority           : ARRAY[0..17] OF INT;        (* Priority 0=None, 1=Low..4=Critical *)

    (* --- 7. ISO 13849-1 Cat 4 PL e Safety Instrumented Functions (SIF-01..06) --- *)
    arrSifCh1                : ARRAY[0..5] OF BOOL;        (* Dual-channel safety input 1 *)
    arrSifCh2                : ARRAY[0..5] OF BOOL;        (* Dual-channel safety input 2 *)
    arrSifDiscTimer_ms       : ARRAY[0..5] OF LREAL;       (* Cross-channel discrepancy timer [ms] *)
    rSifDiscMax_ms           : LREAL := 15.0;              (* Cat 4 max discrepancy window [ms] *)
    arrSifFaultLatched       : ARRAY[0..5] OF BOOL;        (* Safety channel fault latch *)
    arrSifTripped            : ARRAY[0..5] OF BOOL;        (* Individual SIF trip status *)
    bSifPrevReset            : BOOL := FALSE;              (* Edge detector for safety reset *)
    bSifGlobalLatched        : BOOL := FALSE;              (* Master Cat 4 PL e trip latch *)

    (* --- 8. Rolling 50-Substrate Statistical Process Control (SPC) Buffers --- *)
    arrSpcForceBuf           : ARRAY[0..49] OF LREAL;      (* Last 50 dies Z-force [N] *)
    arrSpcAlignBuf           : ARRAY[0..49] OF LREAL;      (* Last 50 dies alignment [nm] *)
    arrSpcTempBuf            : ARRAY[0..49] OF LREAL;      (* Last 50 dies peak temp [deg C] *)
    arrSpcBltBuf             : ARRAY[0..49] OF LREAL;      (* Last 50 dies BLT [um] *)
    iSpcWriteIdx             : INT := 0;                   (* Circular write pointer 0..49 *)
    iSpcSampleCount          : INT := 0;                   (* Valid sample count 0..50 *)
    bPrevCycleComplete       : BOOL := FALSE;              (* Rising-edge detector for SPC log *)
    rSpcMeanForce            : LREAL := 0.0;               (* Rolling mean Z-force [N] *)
    rSpcStdForce             : LREAL := 0.0;               (* Rolling sigma Z-force [N] *)
    rSpcMeanAlign            : LREAL := 0.0;               (* Rolling mean alignment [nm] *)
    rSpcStdAlign             : LREAL := 0.0;               (* Rolling sigma alignment [nm] *)
    rSpcMeanTemp             : LREAL := 0.0;               (* Rolling mean peak temp [deg C] *)
    rSpcStdTemp              : LREAL := 0.0;               (* Rolling sigma peak temp [deg C] *)
    rSpcMeanBlt              : LREAL := 0.0;               (* Rolling mean BLT [um] *)
    rSpcStdBlt               : LREAL := 0.0;               (* Rolling sigma BLT [um] *)
    bSpcWesternElectricRun   : BOOL := FALSE;              (* Nelson Rule 2: 9 pts same side *)
    bSpcTrendAlert           : BOOL := FALSE;              (* Nelson Rule 3: 6 pts monotonic *)

    (* --- 9. Deterministic Scratch & Intermediate Calculation Registers --- *)
    bTmrOorA                 : BOOL := FALSE;              (* TMR channel A OOR flag [-] *)
    bTmrOorB                 : BOOL := FALSE;              (* TMR channel B OOR flag [-] *)
    bTmrOorC                 : BOOL := FALSE;              (* TMR channel C OOR flag [-] *)
    rTmrDiffAB               : LREAL := 0.0;               (* TMR |A-B| discrepancy [-] *)
    rTmrDiffBC               : LREAL := 0.0;               (* TMR |B-C| discrepancy [-] *)
    rTmrDiffAC               : LREAL := 0.0;               (* TMR |A-C| discrepancy [-] *)
    bTmrLatchedDiscAB        : BOOL := FALSE;              (* TMR A-B timer expired [-] *)
    bTmrLatchedDiscBC        : BOOL := FALSE;              (* TMR B-C timer expired [-] *)
    bTmrLatchedDiscAC        : BOOL := FALSE;              (* TMR A-C timer expired [-] *)
    iTmrHealthyCnt           : INT := 3;                   (* Healthy channel counter [-] *)
    rTmrCandidate            : LREAL := 0.0;               (* Pre-filter voted candidate [-] *)
    rPhysZVelEst_mms         : LREAL := 0.0;               (* Derived Z-axis velocity [mm/s] *)
    rPrevZPosForVel_um       : LREAL := 25000.0;           (* Previous Z height for vel [um] *)
    rPhysThermalDeltaT_K     : LREAL := 0.0;               (* Head delta-T above ambient [K] *)
    rPhysThermalGrowth_um    : LREAL := 0.0;               (* Thermal quill elongation [um] *)
    rPhysMechDeflect_um      : LREAL := 0.0;               (* Structural force deflection [um] *)
    rPhysAbbeErrX_um         : LREAL := 0.0;               (* Abbe tilt X coupling [um] *)
    rPhysAbbeErrY_um         : LREAL := 0.0;               (* Abbe tilt Y coupling [um] *)
    arrMpcErr                : ARRAY[0..8, 0..7] OF LREAL; (* MPC horizon tracking error [-] *)
    rMpcStageCost            : LREAL := 0.0;               (* MPC stage quadratic cost [-] *)
    rMpcTermCost             : LREAL := 0.0;               (* MPC terminal Riccati cost [-] *)
    rMpcAlphaEff             : LREAL := 0.015;             (* Adaptive PGD step size [-] *)
    rMpcStepCmd              : LREAL := 0.0;               (* Unclamped PGD trial command [-] *)
    rMpcDeltaU               : LREAL := 0.0;               (* Per-scan slew increment [-] *)
    rVcaTouchdownDamp_A      : LREAL := 0.0;               (* Voice-coil active damping [A] *)
    rToolMeanZoneTemp_C      : LREAL := 25.0;              (* 4-zone mean ceramic temp [deg C] *)
    rZone2Err_C              : LREAL := 0.0;               (* Zone 1-2 thermal delta [deg C] *)
    rZone3Err_C              : LREAL := 0.0;               (* Zone 1-3 thermal delta [deg C] *)
    rZone4Err_C              : LREAL := 0.0;               (* Zone 1-4 thermal delta [deg C] *)
    bAlmRawTrip              : BOOL := FALSE;              (* ISA-18.2 raw limit trip [-] *)
    bAlmRawClear             : BOOL := FALSE;              (* ISA-18.2 hysteresis clear [-] *)
    rSpcSumF                 : LREAL := 0.0;               (* SPC rolling sum force [N] *)
    rSpcSumA                 : LREAL := 0.0;               (* SPC rolling sum align [nm] *)
    rSpcSumT                 : LREAL := 0.0;               (* SPC rolling sum temp [deg C] *)
    rSpcSumB                 : LREAL := 0.0;               (* SPC rolling sum BLT [um] *)
    rSpcInvN                 : LREAL := 0.02;              (* 1/N reciprocal [-] *)
    rSpcInvNm1               : LREAL := 0.0204;            (* 1/(N-1) Bessel reciprocal [-] *)
    rSpcVarF                 : LREAL := 0.0;               (* SPC variance force [N^2] *)
    rSpcVarA                 : LREAL := 0.0;               (* SPC variance align [nm^2] *)
    rSpcVarT                 : LREAL := 0.0;               (* SPC variance temp [deg C^2] *)
    rSpcVarB                 : LREAL := 0.0;               (* SPC variance BLT [um^2] *)
    rSpcCpu                  : LREAL := 0.0;               (* Upper capability index [-] *)
    rSpcCpl                  : LREAL := 0.0;               (* Lower capability index [-] *)
    iSpcRunAbove             : INT := 0;                   (* Nelson rule 2 counter [-] *)
    iSpcMonoUp               : INT := 0;                   (* Nelson rule 3 counter [-] *)
    bSifResetEdge            : BOOL := FALSE;              (* Safety reset rising edge [-] *)
    bSifSwOverForce          : BOOL := FALSE;              (* Cat 4 SW over-force trip [-] *)
    bSifSwOverTemp           : BOOL := FALSE;              (* Cat 4 SW over-temp trip [-] *)
    bSifO2Hazard             : BOOL := FALSE;              (* Active bond O2 > 100 ppm trip [-] *)
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION        *)
(* ============================================================================ *)
IF rCycleTime_ms > 0.05 THEN
    rDt_s := rCycleTime_ms * 0.001;
ELSE
    rDt_s := 0.00025;
END_IF;

(* --- Triad 0: ZForce_LoadCell [N] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[0] := rForceSens_ChA_N;
arrTmrChB[0] := rForceSens_ChB_N;
arrTmrChC[0] := rForceSens_ChC_N;
arrTmrRangeMin[0] := -20.0;
arrTmrRangeMax[0] := 550.0;
arrTmrTol[0] := 3.5;

bTmrOorA := (arrTmrChA[0] < arrTmrRangeMin[0]) OR (arrTmrChA[0] > arrTmrRangeMax[0]);
bTmrOorB := (arrTmrChB[0] < arrTmrRangeMin[0]) OR (arrTmrChB[0] > arrTmrRangeMax[0]);
bTmrOorC := (arrTmrChC[0] < arrTmrRangeMin[0]) OR (arrTmrChC[0] > arrTmrRangeMax[0]);

rTmrDiffAB := ABS(arrTmrChA[0] - arrTmrChB[0]);
rTmrDiffBC := ABS(arrTmrChB[0] - arrTmrChC[0]);
rTmrDiffAC := ABS(arrTmrChA[0] - arrTmrChC[0]);

IF (rTmrDiffAB > arrTmrTol[0]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[0] := arrTmrDiscTimerAB_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[0] := arrTmrDiscTimerAB_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[0] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[0]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[0] := arrTmrDiscTimerBC_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[0] := arrTmrDiscTimerBC_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[0] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[0]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[0] := arrTmrDiscTimerAC_ms[0] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[0] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[0] := arrTmrDiscTimerAC_ms[0] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[0] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[0] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[0] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[0] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[0] := bTmrOorA;
    arrTmrFaultB[0] := bTmrOorB;
    arrTmrFaultC[0] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[0] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[0] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[0] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[0] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[0] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[0] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for ZForce_LoadCell [N] *)
    IF ((arrTmrChA[0] >= arrTmrChB[0]) AND (arrTmrChA[0] <= arrTmrChC[0])) OR
       ((arrTmrChA[0] <= arrTmrChB[0]) AND (arrTmrChA[0] >= arrTmrChC[0])) THEN
        rTmrCandidate := arrTmrChA[0];
    ELSIF ((arrTmrChB[0] >= arrTmrChA[0]) AND (arrTmrChB[0] <= arrTmrChC[0])) OR
          ((arrTmrChB[0] <= arrTmrChA[0]) AND (arrTmrChB[0] >= arrTmrChC[0])) THEN
        rTmrCandidate := arrTmrChB[0];
    ELSE
        rTmrCandidate := arrTmrChC[0];
    END_IF;
    arrTmrTotalLoss[0] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for ZForce_LoadCell [N] *)
    IF arrTmrFaultA[0] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[0] + arrTmrChC[0]);
    ELSIF arrTmrFaultB[0] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[0] + arrTmrChC[0]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[0] + arrTmrChB[0]);
    END_IF;
    arrTmrTotalLoss[0] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for ZForce_LoadCell [N] *)
    IF NOT arrTmrFaultA[0] THEN
        rTmrCandidate := arrTmrChA[0];
    ELSIF NOT arrTmrFaultB[0] THEN
        rTmrCandidate := arrTmrChB[0];
    ELSE
        rTmrCandidate := arrTmrChC[0];
    END_IF;
    arrTmrTotalLoss[0] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for ZForce_LoadCell [N] *)
    rTmrCandidate := arrTmrPrevValid[0];
    arrTmrTotalLoss[0] := TRUE;
END_IF;

arrTmrVoted[0] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[0];
arrTmrPrevValid[0] := arrTmrVoted[0];

(* --- Triad 1: PulseHeater_RTD [deg C] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[1] := rToolTemp_ChA_C;
arrTmrChB[1] := rToolTemp_ChB_C;
arrTmrChC[1] := rToolTemp_ChC_C;
arrTmrRangeMin[1] := 5.0;
arrTmrRangeMax[1] := 460.0;
arrTmrTol[1] := 4.0;

bTmrOorA := (arrTmrChA[1] < arrTmrRangeMin[1]) OR (arrTmrChA[1] > arrTmrRangeMax[1]);
bTmrOorB := (arrTmrChB[1] < arrTmrRangeMin[1]) OR (arrTmrChB[1] > arrTmrRangeMax[1]);
bTmrOorC := (arrTmrChC[1] < arrTmrRangeMin[1]) OR (arrTmrChC[1] > arrTmrRangeMax[1]);

rTmrDiffAB := ABS(arrTmrChA[1] - arrTmrChB[1]);
rTmrDiffBC := ABS(arrTmrChB[1] - arrTmrChC[1]);
rTmrDiffAC := ABS(arrTmrChA[1] - arrTmrChC[1]);

IF (rTmrDiffAB > arrTmrTol[1]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[1] := arrTmrDiscTimerAB_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[1] := arrTmrDiscTimerAB_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[1] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[1]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[1] := arrTmrDiscTimerBC_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[1] := arrTmrDiscTimerBC_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[1] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[1]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[1] := arrTmrDiscTimerAC_ms[1] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[1] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[1] := arrTmrDiscTimerAC_ms[1] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[1] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[1] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[1] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[1] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[1] := bTmrOorA;
    arrTmrFaultB[1] := bTmrOorB;
    arrTmrFaultC[1] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[1] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[1] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[1] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[1] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[1] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[1] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for PulseHeater_RTD [deg C] *)
    IF ((arrTmrChA[1] >= arrTmrChB[1]) AND (arrTmrChA[1] <= arrTmrChC[1])) OR
       ((arrTmrChA[1] <= arrTmrChB[1]) AND (arrTmrChA[1] >= arrTmrChC[1])) THEN
        rTmrCandidate := arrTmrChA[1];
    ELSIF ((arrTmrChB[1] >= arrTmrChA[1]) AND (arrTmrChB[1] <= arrTmrChC[1])) OR
          ((arrTmrChB[1] <= arrTmrChA[1]) AND (arrTmrChB[1] >= arrTmrChC[1])) THEN
        rTmrCandidate := arrTmrChB[1];
    ELSE
        rTmrCandidate := arrTmrChC[1];
    END_IF;
    arrTmrTotalLoss[1] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for PulseHeater_RTD [deg C] *)
    IF arrTmrFaultA[1] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[1] + arrTmrChC[1]);
    ELSIF arrTmrFaultB[1] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[1] + arrTmrChC[1]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[1] + arrTmrChB[1]);
    END_IF;
    arrTmrTotalLoss[1] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for PulseHeater_RTD [deg C] *)
    IF NOT arrTmrFaultA[1] THEN
        rTmrCandidate := arrTmrChA[1];
    ELSIF NOT arrTmrFaultB[1] THEN
        rTmrCandidate := arrTmrChB[1];
    ELSE
        rTmrCandidate := arrTmrChC[1];
    END_IF;
    arrTmrTotalLoss[1] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for PulseHeater_RTD [deg C] *)
    rTmrCandidate := arrTmrPrevValid[1];
    arrTmrTotalLoss[1] := TRUE;
END_IF;

arrTmrVoted[1] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[1];
arrTmrPrevValid[1] := arrTmrVoted[1];

(* --- Triad 2: ZAxis_Interferometer [um] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[2] := rZPos_ChA_um;
arrTmrChB[2] := rZPos_ChB_um;
arrTmrChC[2] := rZPos_ChC_um;
arrTmrRangeMin[2] := -500.0;
arrTmrRangeMax[2] := 45000.0;
arrTmrTol[2] := 2.5;

bTmrOorA := (arrTmrChA[2] < arrTmrRangeMin[2]) OR (arrTmrChA[2] > arrTmrRangeMax[2]);
bTmrOorB := (arrTmrChB[2] < arrTmrRangeMin[2]) OR (arrTmrChB[2] > arrTmrRangeMax[2]);
bTmrOorC := (arrTmrChC[2] < arrTmrRangeMin[2]) OR (arrTmrChC[2] > arrTmrRangeMax[2]);

rTmrDiffAB := ABS(arrTmrChA[2] - arrTmrChB[2]);
rTmrDiffBC := ABS(arrTmrChB[2] - arrTmrChC[2]);
rTmrDiffAC := ABS(arrTmrChA[2] - arrTmrChC[2]);

IF (rTmrDiffAB > arrTmrTol[2]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[2] := arrTmrDiscTimerAB_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[2] := arrTmrDiscTimerAB_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[2] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[2]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[2] := arrTmrDiscTimerBC_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[2] := arrTmrDiscTimerBC_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[2] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[2]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[2] := arrTmrDiscTimerAC_ms[2] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[2] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[2] := arrTmrDiscTimerAC_ms[2] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[2] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[2] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[2] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[2] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[2] := bTmrOorA;
    arrTmrFaultB[2] := bTmrOorB;
    arrTmrFaultC[2] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[2] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[2] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[2] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[2] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[2] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[2] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for ZAxis_Interferometer [um] *)
    IF ((arrTmrChA[2] >= arrTmrChB[2]) AND (arrTmrChA[2] <= arrTmrChC[2])) OR
       ((arrTmrChA[2] <= arrTmrChB[2]) AND (arrTmrChA[2] >= arrTmrChC[2])) THEN
        rTmrCandidate := arrTmrChA[2];
    ELSIF ((arrTmrChB[2] >= arrTmrChA[2]) AND (arrTmrChB[2] <= arrTmrChC[2])) OR
          ((arrTmrChB[2] <= arrTmrChA[2]) AND (arrTmrChB[2] >= arrTmrChC[2])) THEN
        rTmrCandidate := arrTmrChB[2];
    ELSE
        rTmrCandidate := arrTmrChC[2];
    END_IF;
    arrTmrTotalLoss[2] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for ZAxis_Interferometer [um] *)
    IF arrTmrFaultA[2] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[2] + arrTmrChC[2]);
    ELSIF arrTmrFaultB[2] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[2] + arrTmrChC[2]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[2] + arrTmrChB[2]);
    END_IF;
    arrTmrTotalLoss[2] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for ZAxis_Interferometer [um] *)
    IF NOT arrTmrFaultA[2] THEN
        rTmrCandidate := arrTmrChA[2];
    ELSIF NOT arrTmrFaultB[2] THEN
        rTmrCandidate := arrTmrChB[2];
    ELSE
        rTmrCandidate := arrTmrChC[2];
    END_IF;
    arrTmrTotalLoss[2] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for ZAxis_Interferometer [um] *)
    rTmrCandidate := arrTmrPrevValid[2];
    arrTmrTotalLoss[2] := TRUE;
END_IF;

arrTmrVoted[2] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[2];
arrTmrPrevValid[2] := arrTmrVoted[2];

(* --- Triad 3: Enclosure_ZirconiaO2 [ppm] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[3] := rO2Conc_ChA_ppm;
arrTmrChB[3] := rO2Conc_ChB_ppm;
arrTmrChC[3] := rO2Conc_ChC_ppm;
arrTmrRangeMin[3] := 0.0;
arrTmrRangeMax[3] := 250000.0;
arrTmrTol[3] := 5.0;

bTmrOorA := (arrTmrChA[3] < arrTmrRangeMin[3]) OR (arrTmrChA[3] > arrTmrRangeMax[3]);
bTmrOorB := (arrTmrChB[3] < arrTmrRangeMin[3]) OR (arrTmrChB[3] > arrTmrRangeMax[3]);
bTmrOorC := (arrTmrChC[3] < arrTmrRangeMin[3]) OR (arrTmrChC[3] > arrTmrRangeMax[3]);

rTmrDiffAB := ABS(arrTmrChA[3] - arrTmrChB[3]);
rTmrDiffBC := ABS(arrTmrChB[3] - arrTmrChC[3]);
rTmrDiffAC := ABS(arrTmrChA[3] - arrTmrChC[3]);

IF (rTmrDiffAB > arrTmrTol[3]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[3] := arrTmrDiscTimerAB_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[3] := arrTmrDiscTimerAB_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[3] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[3]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[3] := arrTmrDiscTimerBC_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[3] := arrTmrDiscTimerBC_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[3] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[3]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[3] := arrTmrDiscTimerAC_ms[3] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[3] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[3] := arrTmrDiscTimerAC_ms[3] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[3] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[3] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[3] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[3] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[3] := bTmrOorA;
    arrTmrFaultB[3] := bTmrOorB;
    arrTmrFaultC[3] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[3] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[3] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[3] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[3] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[3] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[3] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for Enclosure_ZirconiaO2 [ppm] *)
    IF ((arrTmrChA[3] >= arrTmrChB[3]) AND (arrTmrChA[3] <= arrTmrChC[3])) OR
       ((arrTmrChA[3] <= arrTmrChB[3]) AND (arrTmrChA[3] >= arrTmrChC[3])) THEN
        rTmrCandidate := arrTmrChA[3];
    ELSIF ((arrTmrChB[3] >= arrTmrChA[3]) AND (arrTmrChB[3] <= arrTmrChC[3])) OR
          ((arrTmrChB[3] <= arrTmrChA[3]) AND (arrTmrChB[3] >= arrTmrChC[3])) THEN
        rTmrCandidate := arrTmrChB[3];
    ELSE
        rTmrCandidate := arrTmrChC[3];
    END_IF;
    arrTmrTotalLoss[3] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for Enclosure_ZirconiaO2 [ppm] *)
    IF arrTmrFaultA[3] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[3] + arrTmrChC[3]);
    ELSIF arrTmrFaultB[3] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[3] + arrTmrChC[3]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[3] + arrTmrChB[3]);
    END_IF;
    arrTmrTotalLoss[3] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for Enclosure_ZirconiaO2 [ppm] *)
    IF NOT arrTmrFaultA[3] THEN
        rTmrCandidate := arrTmrChA[3];
    ELSIF NOT arrTmrFaultB[3] THEN
        rTmrCandidate := arrTmrChB[3];
    ELSE
        rTmrCandidate := arrTmrChC[3];
    END_IF;
    arrTmrTotalLoss[3] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for Enclosure_ZirconiaO2 [ppm] *)
    rTmrCandidate := arrTmrPrevValid[3];
    arrTmrTotalLoss[3] := TRUE;
END_IF;

arrTmrVoted[3] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[3];
arrTmrPrevValid[3] := arrTmrVoted[3];

(* --- Triad 4: Anvil_Vacuum [mbar] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[4] := rAnvilVac_ChA_mbar;
arrTmrChB[4] := rAnvilVac_ChB_mbar;
arrTmrChC[4] := rAnvilVac_ChC_mbar;
arrTmrRangeMin[4] := -1013.25;
arrTmrRangeMax[4] := 100.0;
arrTmrTol[4] := 25.0;

bTmrOorA := (arrTmrChA[4] < arrTmrRangeMin[4]) OR (arrTmrChA[4] > arrTmrRangeMax[4]);
bTmrOorB := (arrTmrChB[4] < arrTmrRangeMin[4]) OR (arrTmrChB[4] > arrTmrRangeMax[4]);
bTmrOorC := (arrTmrChC[4] < arrTmrRangeMin[4]) OR (arrTmrChC[4] > arrTmrRangeMax[4]);

rTmrDiffAB := ABS(arrTmrChA[4] - arrTmrChB[4]);
rTmrDiffBC := ABS(arrTmrChB[4] - arrTmrChC[4]);
rTmrDiffAC := ABS(arrTmrChA[4] - arrTmrChC[4]);

IF (rTmrDiffAB > arrTmrTol[4]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[4] := arrTmrDiscTimerAB_ms[4] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[4] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[4] := arrTmrDiscTimerAB_ms[4] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[4] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[4]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[4] := arrTmrDiscTimerBC_ms[4] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[4] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[4] := arrTmrDiscTimerBC_ms[4] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[4] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[4]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[4] := arrTmrDiscTimerAC_ms[4] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[4] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[4] := arrTmrDiscTimerAC_ms[4] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[4] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[4] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[4] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[4] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[4] := bTmrOorA;
    arrTmrFaultB[4] := bTmrOorB;
    arrTmrFaultC[4] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[4] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[4] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[4] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[4] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[4] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[4] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[4] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[4] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for Anvil_Vacuum [mbar] *)
    IF ((arrTmrChA[4] >= arrTmrChB[4]) AND (arrTmrChA[4] <= arrTmrChC[4])) OR
       ((arrTmrChA[4] <= arrTmrChB[4]) AND (arrTmrChA[4] >= arrTmrChC[4])) THEN
        rTmrCandidate := arrTmrChA[4];
    ELSIF ((arrTmrChB[4] >= arrTmrChA[4]) AND (arrTmrChB[4] <= arrTmrChC[4])) OR
          ((arrTmrChB[4] <= arrTmrChA[4]) AND (arrTmrChB[4] >= arrTmrChC[4])) THEN
        rTmrCandidate := arrTmrChB[4];
    ELSE
        rTmrCandidate := arrTmrChC[4];
    END_IF;
    arrTmrTotalLoss[4] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for Anvil_Vacuum [mbar] *)
    IF arrTmrFaultA[4] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[4] + arrTmrChC[4]);
    ELSIF arrTmrFaultB[4] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[4] + arrTmrChC[4]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[4] + arrTmrChB[4]);
    END_IF;
    arrTmrTotalLoss[4] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for Anvil_Vacuum [mbar] *)
    IF NOT arrTmrFaultA[4] THEN
        rTmrCandidate := arrTmrChA[4];
    ELSIF NOT arrTmrFaultB[4] THEN
        rTmrCandidate := arrTmrChB[4];
    ELSE
        rTmrCandidate := arrTmrChC[4];
    END_IF;
    arrTmrTotalLoss[4] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for Anvil_Vacuum [mbar] *)
    rTmrCandidate := arrTmrPrevValid[4];
    arrTmrTotalLoss[4] := TRUE;
END_IF;

arrTmrVoted[4] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[4];
arrTmrPrevValid[4] := arrTmrVoted[4];

(* --- Triad 5: Anvil_StageRTD [deg C] 2oo3 TMR Voting & Discrepancy Logic --- *)
arrTmrChA[5] := rAnvilTemp_ChA_C;
arrTmrChB[5] := rAnvilTemp_ChB_C;
arrTmrChC[5] := rAnvilTemp_ChC_C;
arrTmrRangeMin[5] := 5.0;
arrTmrRangeMax[5] := 220.0;
arrTmrTol[5] := 2.5;

bTmrOorA := (arrTmrChA[5] < arrTmrRangeMin[5]) OR (arrTmrChA[5] > arrTmrRangeMax[5]);
bTmrOorB := (arrTmrChB[5] < arrTmrRangeMin[5]) OR (arrTmrChB[5] > arrTmrRangeMax[5]);
bTmrOorC := (arrTmrChC[5] < arrTmrRangeMin[5]) OR (arrTmrChC[5] > arrTmrRangeMax[5]);

rTmrDiffAB := ABS(arrTmrChA[5] - arrTmrChB[5]);
rTmrDiffBC := ABS(arrTmrChB[5] - arrTmrChC[5]);
rTmrDiffAC := ABS(arrTmrChA[5] - arrTmrChC[5]);

IF (rTmrDiffAB > arrTmrTol[5]) AND (NOT bTmrOorA) AND (NOT bTmrOorB) THEN
    arrTmrDiscTimerAB_ms[5] := arrTmrDiscTimerAB_ms[5] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAB_ms[5] > rCycleTime_ms THEN
        arrTmrDiscTimerAB_ms[5] := arrTmrDiscTimerAB_ms[5] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAB_ms[5] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffBC > arrTmrTol[5]) AND (NOT bTmrOorB) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerBC_ms[5] := arrTmrDiscTimerBC_ms[5] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerBC_ms[5] > rCycleTime_ms THEN
        arrTmrDiscTimerBC_ms[5] := arrTmrDiscTimerBC_ms[5] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerBC_ms[5] := 0.0;
    END_IF;
END_IF;

IF (rTmrDiffAC > arrTmrTol[5]) AND (NOT bTmrOorA) AND (NOT bTmrOorC) THEN
    arrTmrDiscTimerAC_ms[5] := arrTmrDiscTimerAC_ms[5] + rCycleTime_ms;
ELSE
    IF arrTmrDiscTimerAC_ms[5] > rCycleTime_ms THEN
        arrTmrDiscTimerAC_ms[5] := arrTmrDiscTimerAC_ms[5] - rCycleTime_ms;
    ELSE
        arrTmrDiscTimerAC_ms[5] := 0.0;
    END_IF;
END_IF;

bTmrLatchedDiscAB := (arrTmrDiscTimerAB_ms[5] >= rTmrDiscLimit_ms);
bTmrLatchedDiscBC := (arrTmrDiscTimerBC_ms[5] >= rTmrDiscLimit_ms);
bTmrLatchedDiscAC := (arrTmrDiscTimerAC_ms[5] >= rTmrDiscLimit_ms);

IF bCmdClear OR bCmdReset THEN
    arrTmrFaultA[5] := bTmrOorA;
    arrTmrFaultB[5] := bTmrOorB;
    arrTmrFaultC[5] := bTmrOorC;
END_IF;

IF bTmrOorA OR (bTmrLatchedDiscAB AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscBC)) THEN
    arrTmrFaultA[5] := TRUE;
END_IF;
IF bTmrOorB OR (bTmrLatchedDiscAB AND bTmrLatchedDiscBC AND (NOT bTmrLatchedDiscAC)) THEN
    arrTmrFaultB[5] := TRUE;
END_IF;
IF bTmrOorC OR (bTmrLatchedDiscBC AND bTmrLatchedDiscAC AND (NOT bTmrLatchedDiscAB)) THEN
    arrTmrFaultC[5] := TRUE;
END_IF;

arrTmrDiscrepancyAlarm[5] := bTmrLatchedDiscAB OR bTmrLatchedDiscBC OR bTmrLatchedDiscAC OR bTmrOorA OR bTmrOorB OR bTmrOorC;

iTmrHealthyCnt := 0;
IF NOT arrTmrFaultA[5] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultB[5] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
IF NOT arrTmrFaultC[5] THEN iTmrHealthyCnt := iTmrHealthyCnt + 1; END_IF;
arrTmrMode[5] := iTmrHealthyCnt;

IF iTmrHealthyCnt = 3 THEN
    (* 2oo3 Nominal Mid-Value / Median Selector for Anvil_StageRTD [deg C] *)
    IF ((arrTmrChA[5] >= arrTmrChB[5]) AND (arrTmrChA[5] <= arrTmrChC[5])) OR
       ((arrTmrChA[5] <= arrTmrChB[5]) AND (arrTmrChA[5] >= arrTmrChC[5])) THEN
        rTmrCandidate := arrTmrChA[5];
    ELSIF ((arrTmrChB[5] >= arrTmrChA[5]) AND (arrTmrChB[5] <= arrTmrChC[5])) OR
          ((arrTmrChB[5] <= arrTmrChA[5]) AND (arrTmrChB[5] >= arrTmrChC[5])) THEN
        rTmrCandidate := arrTmrChB[5];
    ELSE
        rTmrCandidate := arrTmrChC[5];
    END_IF;
    arrTmrTotalLoss[5] := FALSE;
ELSIF iTmrHealthyCnt = 2 THEN
    (* 1oo2 Degraded Bumpless Average for Anvil_StageRTD [deg C] *)
    IF arrTmrFaultA[5] THEN
        rTmrCandidate := 0.5 * (arrTmrChB[5] + arrTmrChC[5]);
    ELSIF arrTmrFaultB[5] THEN
        rTmrCandidate := 0.5 * (arrTmrChA[5] + arrTmrChC[5]);
    ELSE
        rTmrCandidate := 0.5 * (arrTmrChA[5] + arrTmrChB[5]);
    END_IF;
    arrTmrTotalLoss[5] := FALSE;
ELSIF iTmrHealthyCnt = 1 THEN
    (* 1oo1 Single-Channel Degraded Operation with Slew Protection for Anvil_StageRTD [deg C] *)
    IF NOT arrTmrFaultA[5] THEN
        rTmrCandidate := arrTmrChA[5];
    ELSIF NOT arrTmrFaultB[5] THEN
        rTmrCandidate := arrTmrChB[5];
    ELSE
        rTmrCandidate := arrTmrChC[5];
    END_IF;
    arrTmrTotalLoss[5] := FALSE;
ELSE
    (* Total Triad Loss: Bumpless Hold Last Valid Output for Anvil_StageRTD [deg C] *)
    rTmrCandidate := arrTmrPrevValid[5];
    arrTmrTotalLoss[5] := TRUE;
END_IF;

arrTmrVoted[5] := 0.85 * rTmrCandidate + 0.15 * arrTmrPrevValid[5];
arrTmrPrevValid[5] := arrTmrVoted[5];

(* Export 2oo3 Voted Engineering Measurements *)
rVotedZForce_N      := arrTmrVoted[0];
rVotedToolTemp_C    := arrTmrVoted[1];
rVotedZPos_um       := arrTmrVoted[2];
rVotedO2Conc_ppm    := arrTmrVoted[3];
rVotedAnvilVac_mbar := arrTmrVoted[4];
rVotedAnvilTemp_C   := arrTmrVoted[5];

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MODEL & 8x8 OBSERVER  *)
(* ============================================================================ *)
(* State Vector x[0..7]:                                                      *)
(*   x[0]: Bond Head Z Position [um]         x[4]: Thermal Z-Drift [um]       *)
(*   x[1]: Bond Head Z Velocity [mm/s]       x[5]: Die-Pad Align X Err [um]   *)
(*   x[2]: Voice-Coil Z-Force [N]            x[6]: Die-Pad Align Y Err [um]   *)
(*   x[3]: Ceramic Pulse Heater Temp [deg C] x[7]: Chamber O2 Conc [ppm]      *)
(* Input Vector u[0..5]:                                                      *)
(*   u[0]: Voice-Coil Current [A]            u[3]: Piezo Fine Y Trim [um]     *)
(*   u[1]: Ceramic Pulse Heat PWM [%]        u[4]: Heated Anvil Power [%]     *)
(*   u[2]: Piezo Fine X Trim [um]            u[5]: N2 Purge MFC Flow [slpm]   *)
(* ============================================================================ *)

IF NOT bMatricesInitialized THEN
    (* --- 2.1 Explicit 8x8 Discrete State Transition Matrix A_Sys (Ts=0.25ms) --- *)
    A_Sys[0,0] := +1.000000;
    A_Sys[0,1] := +0.250000;
    A_Sys[0,2] := -0.000420;
    A_Sys[0,3] := +0.000000;
    A_Sys[0,4] := +0.000000;
    A_Sys[0,5] := +0.000000;
    A_Sys[0,6] := +0.000000;
    A_Sys[0,7] := +0.000000;
    A_Sys[1,0] := -0.001200;
    A_Sys[1,1] := +0.994480;
    A_Sys[1,2] := -0.000172;
    A_Sys[1,3] := +0.000000;
    A_Sys[1,4] := +0.000000;
    A_Sys[1,5] := +0.000000;
    A_Sys[1,6] := +0.000000;
    A_Sys[1,7] := +0.000000;
    A_Sys[2,0] := +0.018500;
    A_Sys[2,1] := -0.042000;
    A_Sys[2,2] := +0.986500;
    A_Sys[2,3] := +0.000850;
    A_Sys[2,4] := +0.001200;
    A_Sys[2,5] := +0.000000;
    A_Sys[2,6] := +0.000000;
    A_Sys[2,7] := +0.000000;
    A_Sys[3,0] := +0.000000;
    A_Sys[3,1] := +0.000000;
    A_Sys[3,2] := +0.000000;
    A_Sys[3,3] := +0.999963;
    A_Sys[3,4] := +0.000000;
    A_Sys[3,5] := +0.000000;
    A_Sys[3,6] := +0.000000;
    A_Sys[3,7] := -0.000015;
    A_Sys[4,0] := +0.000000;
    A_Sys[4,1] := +0.000000;
    A_Sys[4,2] := -0.000080;
    A_Sys[4,3] := +0.000176;
    A_Sys[4,4] := +0.998500;
    A_Sys[4,5] := +0.000000;
    A_Sys[4,6] := +0.000000;
    A_Sys[4,7] := +0.000000;
    A_Sys[5,0] := +0.000000;
    A_Sys[5,1] := +0.000000;
    A_Sys[5,2] := +0.000025;
    A_Sys[5,3] := +0.000045;
    A_Sys[5,4] := +0.000030;
    A_Sys[5,5] := +0.992000;
    A_Sys[5,6] := +0.000250;
    A_Sys[5,7] := +0.000000;
    A_Sys[6,0] := +0.000000;
    A_Sys[6,1] := +0.000000;
    A_Sys[6,2] := +0.000020;
    A_Sys[6,3] := +0.000040;
    A_Sys[6,4] := +0.000028;
    A_Sys[6,5] := -0.000250;
    A_Sys[6,6] := +0.992000;
    A_Sys[6,7] := +0.000000;
    A_Sys[7,0] := +0.000000;
    A_Sys[7,1] := +0.000000;
    A_Sys[7,2] := +0.000000;
    A_Sys[7,3] := +0.000012;
    A_Sys[7,4] := +0.000000;
    A_Sys[7,5] := +0.000000;
    A_Sys[7,6] := +0.000000;
    A_Sys[7,7] := +0.999450;

    (* --- 2.2 Explicit 8x6 Discrete Input Coupling Matrix B_Sys --- *)
    B_Sys[0,0] := +0.001045;
    B_Sys[0,1] := +0.000000;
    B_Sys[0,2] := +0.000000;
    B_Sys[0,3] := +0.000000;
    B_Sys[0,4] := +0.000000;
    B_Sys[0,5] := +0.000000;
    B_Sys[1,0] := +0.008362;
    B_Sys[1,1] := +0.000000;
    B_Sys[1,2] := +0.000000;
    B_Sys[1,3] := +0.000000;
    B_Sys[1,4] := +0.000000;
    B_Sys[1,5] := +0.000000;
    B_Sys[2,0] := +0.654000;
    B_Sys[2,1] := +0.000120;
    B_Sys[2,2] := +0.000000;
    B_Sys[2,3] := +0.000000;
    B_Sys[2,4] := +0.000000;
    B_Sys[2,5] := -0.000040;
    B_Sys[3,0] := +0.000000;
    B_Sys[3,1] := +0.001053;
    B_Sys[3,2] := +0.000000;
    B_Sys[3,3] := +0.000000;
    B_Sys[3,4] := +0.000045;
    B_Sys[3,5] := -0.000180;
    B_Sys[4,0] := +0.000000;
    B_Sys[4,1] := +0.000018;
    B_Sys[4,2] := +0.000000;
    B_Sys[4,3] := +0.000000;
    B_Sys[4,4] := +0.000012;
    B_Sys[4,5] := +0.000000;
    B_Sys[5,0] := +0.000015;
    B_Sys[5,1] := +0.000000;
    B_Sys[5,2] := -0.085000;
    B_Sys[5,3] := +0.000400;
    B_Sys[5,4] := +0.000000;
    B_Sys[5,5] := +0.000000;
    B_Sys[6,0] := +0.000012;
    B_Sys[6,1] := +0.000000;
    B_Sys[6,2] := -0.000400;
    B_Sys[6,3] := -0.085000;
    B_Sys[6,4] := +0.000000;
    B_Sys[6,5] := +0.000000;
    B_Sys[7,0] := +0.000000;
    B_Sys[7,1] := +0.000000;
    B_Sys[7,2] := +0.000000;
    B_Sys[7,3] := +0.000000;
    B_Sys[7,4] := +0.000005;
    B_Sys[7,5] := -0.000420;

    (* --- 2.3 Explicit 8x8 Output Observation Matrix C_Sys --- *)
    C_Sys[0,0] := +1.000000;
    C_Sys[0,1] := +0.000000;
    C_Sys[0,2] := +0.000000;
    C_Sys[0,3] := +0.000000;
    C_Sys[0,4] := +1.000000;
    C_Sys[0,5] := +0.000000;
    C_Sys[0,6] := +0.000000;
    C_Sys[0,7] := +0.000000;
    C_Sys[1,0] := +0.000000;
    C_Sys[1,1] := +1.000000;
    C_Sys[1,2] := +0.000000;
    C_Sys[1,3] := +0.000000;
    C_Sys[1,4] := +0.000000;
    C_Sys[1,5] := +0.000000;
    C_Sys[1,6] := +0.000000;
    C_Sys[1,7] := +0.000000;
    C_Sys[2,0] := +0.000000;
    C_Sys[2,1] := +0.000000;
    C_Sys[2,2] := +1.000000;
    C_Sys[2,3] := +0.000000;
    C_Sys[2,4] := +0.000000;
    C_Sys[2,5] := +0.000000;
    C_Sys[2,6] := +0.000000;
    C_Sys[2,7] := +0.000000;
    C_Sys[3,0] := +0.000000;
    C_Sys[3,1] := +0.000000;
    C_Sys[3,2] := +0.000000;
    C_Sys[3,3] := +1.000000;
    C_Sys[3,4] := +0.000000;
    C_Sys[3,5] := +0.000000;
    C_Sys[3,6] := +0.000000;
    C_Sys[3,7] := +0.000000;
    C_Sys[4,0] := +0.000000;
    C_Sys[4,1] := +0.000000;
    C_Sys[4,2] := +0.000000;
    C_Sys[4,3] := +0.000000;
    C_Sys[4,4] := +1.000000;
    C_Sys[4,5] := +0.000000;
    C_Sys[4,6] := +0.000000;
    C_Sys[4,7] := +0.000000;
    C_Sys[5,0] := +0.000000;
    C_Sys[5,1] := +0.000000;
    C_Sys[5,2] := +0.000000;
    C_Sys[5,3] := +0.000000;
    C_Sys[5,4] := +0.000000;
    C_Sys[5,5] := +1.000000;
    C_Sys[5,6] := +0.000000;
    C_Sys[5,7] := +0.000000;
    C_Sys[6,0] := +0.000000;
    C_Sys[6,1] := +0.000000;
    C_Sys[6,2] := +0.000000;
    C_Sys[6,3] := +0.000000;
    C_Sys[6,4] := +0.000000;
    C_Sys[6,5] := +0.000000;
    C_Sys[6,6] := +1.000000;
    C_Sys[6,7] := +0.000000;
    C_Sys[7,0] := +0.000000;
    C_Sys[7,1] := +0.000000;
    C_Sys[7,2] := +0.000000;
    C_Sys[7,3] := +0.000000;
    C_Sys[7,4] := +0.000000;
    C_Sys[7,5] := +0.000000;
    C_Sys[7,6] := +0.000000;
    C_Sys[7,7] := +1.000000;

    (* --- 2.4 Explicit 8x6 Direct Feedthrough Matrix D_Sys --- *)
    D_Sys[0,0] := +0.000000;
    D_Sys[0,1] := +0.000000;
    D_Sys[0,2] := +0.000000;
    D_Sys[0,3] := +0.000000;
    D_Sys[0,4] := +0.000000;
    D_Sys[0,5] := +0.000000;
    D_Sys[1,0] := +0.000000;
    D_Sys[1,1] := +0.000000;
    D_Sys[1,2] := +0.000000;
    D_Sys[1,3] := +0.000000;
    D_Sys[1,4] := +0.000000;
    D_Sys[1,5] := +0.000000;
    D_Sys[2,0] := +0.025000;
    D_Sys[2,1] := +0.000000;
    D_Sys[2,2] := +0.000000;
    D_Sys[2,3] := +0.000000;
    D_Sys[2,4] := +0.000000;
    D_Sys[2,5] := +0.000000;
    D_Sys[3,0] := +0.000000;
    D_Sys[3,1] := +0.000000;
    D_Sys[3,2] := +0.000000;
    D_Sys[3,3] := +0.000000;
    D_Sys[3,4] := +0.000000;
    D_Sys[3,5] := +0.000000;
    D_Sys[4,0] := +0.000000;
    D_Sys[4,1] := +0.000000;
    D_Sys[4,2] := +0.000000;
    D_Sys[4,3] := +0.000000;
    D_Sys[4,4] := +0.000000;
    D_Sys[4,5] := +0.000000;
    D_Sys[5,0] := +0.000000;
    D_Sys[5,1] := +0.000000;
    D_Sys[5,2] := +0.012000;
    D_Sys[5,3] := +0.000000;
    D_Sys[5,4] := +0.000000;
    D_Sys[5,5] := +0.000000;
    D_Sys[6,0] := +0.000000;
    D_Sys[6,1] := +0.000000;
    D_Sys[6,2] := +0.000000;
    D_Sys[6,3] := +0.012000;
    D_Sys[6,4] := +0.000000;
    D_Sys[6,5] := +0.000000;
    D_Sys[7,0] := +0.000000;
    D_Sys[7,1] := +0.000000;
    D_Sys[7,2] := +0.000000;
    D_Sys[7,3] := +0.000000;
    D_Sys[7,4] := +0.000000;
    D_Sys[7,5] := +0.000000;

    (* --- 2.5 Explicit 8x8 Luenberger Observer Gain Matrix L_Obs --- *)
    L_Obs[0,0] := +0.420000;
    L_Obs[0,1] := +0.035000;
    L_Obs[0,2] := -0.000200;
    L_Obs[0,3] := +0.000000;
    L_Obs[0,4] := -0.150000;
    L_Obs[0,5] := +0.000000;
    L_Obs[0,6] := +0.000000;
    L_Obs[0,7] := +0.000000;
    L_Obs[1,0] := +0.085000;
    L_Obs[1,1] := +0.380000;
    L_Obs[1,2] := -0.000500;
    L_Obs[1,3] := +0.000000;
    L_Obs[1,4] := +0.000000;
    L_Obs[1,5] := +0.000000;
    L_Obs[1,6] := +0.000000;
    L_Obs[1,7] := +0.000000;
    L_Obs[2,0] := +0.001000;
    L_Obs[2,1] := -0.002000;
    L_Obs[2,2] := +0.550000;
    L_Obs[2,3] := +0.000400;
    L_Obs[2,4] := +0.000000;
    L_Obs[2,5] := +0.000000;
    L_Obs[2,6] := +0.000000;
    L_Obs[2,7] := +0.000000;
    L_Obs[3,0] := +0.000000;
    L_Obs[3,1] := +0.000000;
    L_Obs[3,2] := +0.000000;
    L_Obs[3,3] := +0.480000;
    L_Obs[3,4] := +0.000000;
    L_Obs[3,5] := +0.000000;
    L_Obs[3,6] := +0.000000;
    L_Obs[3,7] := -0.000100;
    L_Obs[4,0] := +0.002500;
    L_Obs[4,1] := +0.000000;
    L_Obs[4,2] := +0.000000;
    L_Obs[4,3] := +0.018000;
    L_Obs[4,4] := +0.220000;
    L_Obs[4,5] := +0.000000;
    L_Obs[4,6] := +0.000000;
    L_Obs[4,7] := +0.000000;
    L_Obs[5,0] := +0.000000;
    L_Obs[5,1] := +0.000000;
    L_Obs[5,2] := +0.000000;
    L_Obs[5,3] := +0.000000;
    L_Obs[5,4] := +0.000000;
    L_Obs[5,5] := +0.520000;
    L_Obs[5,6] := +0.004000;
    L_Obs[5,7] := +0.000000;
    L_Obs[6,0] := +0.000000;
    L_Obs[6,1] := +0.000000;
    L_Obs[6,2] := +0.000000;
    L_Obs[6,3] := +0.000000;
    L_Obs[6,4] := +0.000000;
    L_Obs[6,5] := -0.004000;
    L_Obs[6,6] := +0.520000;
    L_Obs[6,7] := +0.000000;
    L_Obs[7,0] := +0.000000;
    L_Obs[7,1] := +0.000000;
    L_Obs[7,2] := +0.000000;
    L_Obs[7,3] := +0.000000;
    L_Obs[7,4] := +0.000000;
    L_Obs[7,5] := +0.000000;
    L_Obs[7,6] := +0.000000;
    L_Obs[7,7] := +0.350000;

    (* --- 2.6 Explicit MPC Penalty Matrices Q_MPC (8x8), R_MPC (6x6), P_MPC (8x8) --- *)
    Q_MPC[0,0] := +12.000000;
    Q_MPC[0,1] := +0.000000;
    Q_MPC[0,2] := +0.000000;
    Q_MPC[0,3] := +0.000000;
    Q_MPC[0,4] := +0.000000;
    Q_MPC[0,5] := +0.000000;
    Q_MPC[0,6] := +0.000000;
    Q_MPC[0,7] := +0.000000;
    Q_MPC[1,0] := +0.000000;
    Q_MPC[1,1] := +2.500000;
    Q_MPC[1,2] := +0.000000;
    Q_MPC[1,3] := +0.000000;
    Q_MPC[1,4] := +0.000000;
    Q_MPC[1,5] := +0.000000;
    Q_MPC[1,6] := +0.000000;
    Q_MPC[1,7] := +0.000000;
    Q_MPC[2,0] := +0.000000;
    Q_MPC[2,1] := +0.000000;
    Q_MPC[2,2] := +45.000000;
    Q_MPC[2,3] := +0.000000;
    Q_MPC[2,4] := +0.000000;
    Q_MPC[2,5] := +0.000000;
    Q_MPC[2,6] := +0.000000;
    Q_MPC[2,7] := +0.000000;
    Q_MPC[3,0] := +0.000000;
    Q_MPC[3,1] := +0.000000;
    Q_MPC[3,2] := +0.000000;
    Q_MPC[3,3] := +38.000000;
    Q_MPC[3,4] := +0.000000;
    Q_MPC[3,5] := +0.000000;
    Q_MPC[3,6] := +0.000000;
    Q_MPC[3,7] := +0.000000;
    Q_MPC[4,0] := +0.000000;
    Q_MPC[4,1] := +0.000000;
    Q_MPC[4,2] := +0.000000;
    Q_MPC[4,3] := +0.000000;
    Q_MPC[4,4] := +18.000000;
    Q_MPC[4,5] := +0.000000;
    Q_MPC[4,6] := +0.000000;
    Q_MPC[4,7] := +0.000000;
    Q_MPC[5,0] := +0.000000;
    Q_MPC[5,1] := +0.000000;
    Q_MPC[5,2] := +0.000000;
    Q_MPC[5,3] := +0.000000;
    Q_MPC[5,4] := +0.350000;
    Q_MPC[5,5] := +120.000000;
    Q_MPC[5,6] := +0.350000;
    Q_MPC[5,7] := +0.000000;
    Q_MPC[6,0] := +0.000000;
    Q_MPC[6,1] := +0.000000;
    Q_MPC[6,2] := +0.000000;
    Q_MPC[6,3] := +0.000000;
    Q_MPC[6,4] := +0.000000;
    Q_MPC[6,5] := +0.350000;
    Q_MPC[6,6] := +120.000000;
    Q_MPC[6,7] := +0.350000;
    Q_MPC[7,0] := +0.000000;
    Q_MPC[7,1] := +0.000000;
    Q_MPC[7,2] := +0.000000;
    Q_MPC[7,3] := +0.000000;
    Q_MPC[7,4] := +0.000000;
    Q_MPC[7,5] := +0.000000;
    Q_MPC[7,6] := +0.000000;
    Q_MPC[7,7] := +15.000000;

    R_MPC[0,0] := +1.800000;
    R_MPC[0,1] := +0.000000;
    R_MPC[0,2] := +0.000000;
    R_MPC[0,3] := +0.000000;
    R_MPC[0,4] := +0.000000;
    R_MPC[0,5] := +0.000000;
    R_MPC[1,0] := +0.000000;
    R_MPC[1,1] := +0.250000;
    R_MPC[1,2] := +0.000000;
    R_MPC[1,3] := +0.000000;
    R_MPC[1,4] := +0.000000;
    R_MPC[1,5] := +0.000000;
    R_MPC[2,0] := +0.000000;
    R_MPC[2,1] := +0.000000;
    R_MPC[2,2] := +2.400000;
    R_MPC[2,3] := +0.000000;
    R_MPC[2,4] := +0.000000;
    R_MPC[2,5] := +0.000000;
    R_MPC[3,0] := +0.000000;
    R_MPC[3,1] := +0.000000;
    R_MPC[3,2] := +0.000000;
    R_MPC[3,3] := +2.400000;
    R_MPC[3,4] := +0.000000;
    R_MPC[3,5] := +0.000000;
    R_MPC[4,0] := +0.000000;
    R_MPC[4,1] := +0.000000;
    R_MPC[4,2] := +0.000000;
    R_MPC[4,3] := +0.000000;
    R_MPC[4,4] := +0.450000;
    R_MPC[4,5] := +0.000000;
    R_MPC[5,0] := +0.000000;
    R_MPC[5,1] := +0.000000;
    R_MPC[5,2] := +0.000000;
    R_MPC[5,3] := +0.000000;
    R_MPC[5,4] := +0.000000;
    R_MPC[5,5] := +0.300000;

    P_MPC[0,0] := +28.000000;
    P_MPC[0,1] := +0.000000;
    P_MPC[0,2] := +0.000000;
    P_MPC[0,3] := +0.000000;
    P_MPC[0,4] := +0.000000;
    P_MPC[0,5] := +0.000000;
    P_MPC[0,6] := +0.000000;
    P_MPC[0,7] := +0.000000;
    P_MPC[1,0] := +0.000000;
    P_MPC[1,1] := +6.000000;
    P_MPC[1,2] := +0.000000;
    P_MPC[1,3] := +0.000000;
    P_MPC[1,4] := +0.000000;
    P_MPC[1,5] := +0.000000;
    P_MPC[1,6] := +0.000000;
    P_MPC[1,7] := +0.000000;
    P_MPC[2,0] := +0.000000;
    P_MPC[2,1] := +0.000000;
    P_MPC[2,2] := +95.000000;
    P_MPC[2,3] := +0.000000;
    P_MPC[2,4] := +0.000000;
    P_MPC[2,5] := +0.000000;
    P_MPC[2,6] := +0.000000;
    P_MPC[2,7] := +0.000000;
    P_MPC[3,0] := +0.000000;
    P_MPC[3,1] := +0.000000;
    P_MPC[3,2] := +0.000000;
    P_MPC[3,3] := +82.000000;
    P_MPC[3,4] := +0.000000;
    P_MPC[3,5] := +0.000000;
    P_MPC[3,6] := +0.000000;
    P_MPC[3,7] := +0.000000;
    P_MPC[4,0] := +0.000000;
    P_MPC[4,1] := +0.000000;
    P_MPC[4,2] := +0.000000;
    P_MPC[4,3] := +0.000000;
    P_MPC[4,4] := +40.000000;
    P_MPC[4,5] := +0.000000;
    P_MPC[4,6] := +0.000000;
    P_MPC[4,7] := +0.000000;
    P_MPC[5,0] := +0.000000;
    P_MPC[5,1] := +0.000000;
    P_MPC[5,2] := +0.000000;
    P_MPC[5,3] := +0.000000;
    P_MPC[5,4] := +0.850000;
    P_MPC[5,5] := +260.000000;
    P_MPC[5,6] := +0.850000;
    P_MPC[5,7] := +0.000000;
    P_MPC[6,0] := +0.000000;
    P_MPC[6,1] := +0.000000;
    P_MPC[6,2] := +0.000000;
    P_MPC[6,3] := +0.000000;
    P_MPC[6,4] := +0.000000;
    P_MPC[6,5] := +0.850000;
    P_MPC[6,6] := +260.000000;
    P_MPC[6,7] := +0.850000;
    P_MPC[7,0] := +0.000000;
    P_MPC[7,1] := +0.000000;
    P_MPC[7,2] := +0.000000;
    P_MPC[7,3] := +0.000000;
    P_MPC[7,4] := +0.000000;
    P_MPC[7,5] := +0.000000;
    P_MPC[7,6] := +0.000000;
    P_MPC[7,7] := +32.000000;

    (* --- 2.7 Actuator Box Bounds & Per-Scan Slew Rate Limits --- *)
    u_Min[0] := -12.0000; u_Max[0] := 12.0000; du_SlewMax[0] := 3.5000;
    u_Min[1] := 0.0000; u_Max[1] := 100.0000; du_SlewMax[1] := 25.0000;
    u_Min[2] := -50.0000; u_Max[2] := 50.0000; du_SlewMax[2] := 2.5000;
    u_Min[3] := -50.0000; u_Max[3] := 50.0000; du_SlewMax[3] := 2.5000;
    u_Min[4] := 0.0000; u_Max[4] := 100.0000; du_SlewMax[4] := 5.0000;
    u_Min[5] := 2.0000; u_Max[5] := 80.0000; du_SlewMax[5] := 4.0000;

    (* --- 2.8 Initial State Seed from Live Sensors --- *)
    x_State[0] := rVotedZPos_um;
    x_State[1] := 0.0;
    x_State[2] := rVotedZForce_N;
    x_State[3] := rVotedToolTemp_C;
    x_State[4] := 0.0;
    x_State[5] := 0.0;
    x_State[6] := 0.0;
    x_State[7] := rVotedO2Conc_ppm;
    bMatricesInitialized := TRUE;
END_IF;

(* --- 2.9 First-Principles Cyber-Physical Compensation & Vision Fusion --- *)
rPhysZVelEst_mms := (rVotedZPos_um - rPrevZPosForVel_um) * 0.001 / rDt_s;
rPrevZPosForVel_um := rVotedZPos_um;

(* Thermo-mechanical Z-column expansion drift model: dZ = CTE * L_eff * dT - Compliance * F *)
rPhysThermalDeltaT_K := rVotedToolTemp_C - rAmbientTemp_C;
rPhysThermalGrowth_um := rThermalExpansionCoeff * rEffectiveHeadLen_um * rPhysThermalDeltaT_K;
rPhysMechDeflect_um := rVotedZForce_N * 0.0115; (* 11.5 nm/N bond head structural compliance *)
rEstThermalZDrift_um := rPhysThermalGrowth_um - rPhysMechDeflect_um;

(* Dual-camera die-to-substrate alignment fusion with Abbe tilt error cancellation *)
rPhysAbbeErrX_um := rAbbeOffsetZ_um * (rCoplanarityTiltX_urad * 1.0E-6);
rPhysAbbeErrY_um := rAbbeOffsetZ_um * (rCoplanarityTiltY_urad * 1.0E-6);
IF bVisionDataValid THEN
    rVisionAlignErrX_um := (rVisionDieX_um - rVisionSubX_um) - rSpAlignX_um + rPhysAbbeErrX_um;
    rVisionAlignErrY_um := (rVisionDieY_um - rVisionSubY_um) - rSpAlignY_um + rPhysAbbeErrY_um;
    rVisionAlignErrTh_urad := (rVisionDieTheta_urad - rVisionSubTheta_urad) - rSpAlignTheta_urad;
ELSE
    (* Dead-reckoning encoder propagation between camera strobe locks *)
    rVisionAlignErrX_um := (rStageX_Enc_um - rSpAlignX_um) * 0.05 + 0.95 * x_State[5];
    rVisionAlignErrY_um := (rStageY_Enc_um - rSpAlignY_um) * 0.05 + 0.95 * x_State[6];
    rVisionAlignErrTh_urad := rStageTheta_Enc_urad - rSpAlignTheta_urad;
END_IF;
rEstAlignRadialErr_nm := SQRT(rVisionAlignErrX_um * rVisionAlignErrX_um + rVisionAlignErrY_um * rVisionAlignErrY_um) * 1000.0;

(* Assemble Measurement Vector y_Meas[0..7] *)
y_Meas[0] := rVotedZPos_um;
y_Meas[1] := rPhysZVelEst_mms;
y_Meas[2] := rVotedZForce_N;
y_Meas[3] := rVotedToolTemp_C;
y_Meas[4] := rEstThermalZDrift_um;
y_Meas[5] := rVisionAlignErrX_um;
y_Meas[6] := rVisionAlignErrY_um;
y_Meas[7] := rVotedO2Conc_ppm;

(* --- 2.10 Unrolled Output Prediction: y_Pred = C_Sys * x_State + D_Sys * u_Act --- *)
y_Pred[0] :=
    C_Sys[0,0] * x_State[0] +
    C_Sys[0,1] * x_State[1] +
    C_Sys[0,2] * x_State[2] +
    C_Sys[0,3] * x_State[3] +
    C_Sys[0,4] * x_State[4] +
    C_Sys[0,5] * x_State[5] +
    C_Sys[0,6] * x_State[6] +
    C_Sys[0,7] * x_State[7] +
    D_Sys[0,0] * u_Act[0] +
    D_Sys[0,1] * u_Act[1] +
    D_Sys[0,2] * u_Act[2] +
    D_Sys[0,3] * u_Act[3] +
    D_Sys[0,4] * u_Act[4] +
    D_Sys[0,5] * u_Act[5];
y_Pred[1] :=
    C_Sys[1,0] * x_State[0] +
    C_Sys[1,1] * x_State[1] +
    C_Sys[1,2] * x_State[2] +
    C_Sys[1,3] * x_State[3] +
    C_Sys[1,4] * x_State[4] +
    C_Sys[1,5] * x_State[5] +
    C_Sys[1,6] * x_State[6] +
    C_Sys[1,7] * x_State[7] +
    D_Sys[1,0] * u_Act[0] +
    D_Sys[1,1] * u_Act[1] +
    D_Sys[1,2] * u_Act[2] +
    D_Sys[1,3] * u_Act[3] +
    D_Sys[1,4] * u_Act[4] +
    D_Sys[1,5] * u_Act[5];
y_Pred[2] :=
    C_Sys[2,0] * x_State[0] +
    C_Sys[2,1] * x_State[1] +
    C_Sys[2,2] * x_State[2] +
    C_Sys[2,3] * x_State[3] +
    C_Sys[2,4] * x_State[4] +
    C_Sys[2,5] * x_State[5] +
    C_Sys[2,6] * x_State[6] +
    C_Sys[2,7] * x_State[7] +
    D_Sys[2,0] * u_Act[0] +
    D_Sys[2,1] * u_Act[1] +
    D_Sys[2,2] * u_Act[2] +
    D_Sys[2,3] * u_Act[3] +
    D_Sys[2,4] * u_Act[4] +
    D_Sys[2,5] * u_Act[5];
y_Pred[3] :=
    C_Sys[3,0] * x_State[0] +
    C_Sys[3,1] * x_State[1] +
    C_Sys[3,2] * x_State[2] +
    C_Sys[3,3] * x_State[3] +
    C_Sys[3,4] * x_State[4] +
    C_Sys[3,5] * x_State[5] +
    C_Sys[3,6] * x_State[6] +
    C_Sys[3,7] * x_State[7] +
    D_Sys[3,0] * u_Act[0] +
    D_Sys[3,1] * u_Act[1] +
    D_Sys[3,2] * u_Act[2] +
    D_Sys[3,3] * u_Act[3] +
    D_Sys[3,4] * u_Act[4] +
    D_Sys[3,5] * u_Act[5];
y_Pred[4] :=
    C_Sys[4,0] * x_State[0] +
    C_Sys[4,1] * x_State[1] +
    C_Sys[4,2] * x_State[2] +
    C_Sys[4,3] * x_State[3] +
    C_Sys[4,4] * x_State[4] +
    C_Sys[4,5] * x_State[5] +
    C_Sys[4,6] * x_State[6] +
    C_Sys[4,7] * x_State[7] +
    D_Sys[4,0] * u_Act[0] +
    D_Sys[4,1] * u_Act[1] +
    D_Sys[4,2] * u_Act[2] +
    D_Sys[4,3] * u_Act[3] +
    D_Sys[4,4] * u_Act[4] +
    D_Sys[4,5] * u_Act[5];
y_Pred[5] :=
    C_Sys[5,0] * x_State[0] +
    C_Sys[5,1] * x_State[1] +
    C_Sys[5,2] * x_State[2] +
    C_Sys[5,3] * x_State[3] +
    C_Sys[5,4] * x_State[4] +
    C_Sys[5,5] * x_State[5] +
    C_Sys[5,6] * x_State[6] +
    C_Sys[5,7] * x_State[7] +
    D_Sys[5,0] * u_Act[0] +
    D_Sys[5,1] * u_Act[1] +
    D_Sys[5,2] * u_Act[2] +
    D_Sys[5,3] * u_Act[3] +
    D_Sys[5,4] * u_Act[4] +
    D_Sys[5,5] * u_Act[5];
y_Pred[6] :=
    C_Sys[6,0] * x_State[0] +
    C_Sys[6,1] * x_State[1] +
    C_Sys[6,2] * x_State[2] +
    C_Sys[6,3] * x_State[3] +
    C_Sys[6,4] * x_State[4] +
    C_Sys[6,5] * x_State[5] +
    C_Sys[6,6] * x_State[6] +
    C_Sys[6,7] * x_State[7] +
    D_Sys[6,0] * u_Act[0] +
    D_Sys[6,1] * u_Act[1] +
    D_Sys[6,2] * u_Act[2] +
    D_Sys[6,3] * u_Act[3] +
    D_Sys[6,4] * u_Act[4] +
    D_Sys[6,5] * u_Act[5];
y_Pred[7] :=
    C_Sys[7,0] * x_State[0] +
    C_Sys[7,1] * x_State[1] +
    C_Sys[7,2] * x_State[2] +
    C_Sys[7,3] * x_State[3] +
    C_Sys[7,4] * x_State[4] +
    C_Sys[7,5] * x_State[5] +
    C_Sys[7,6] * x_State[6] +
    C_Sys[7,7] * x_State[7] +
    D_Sys[7,0] * u_Act[0] +
    D_Sys[7,1] * u_Act[1] +
    D_Sys[7,2] * u_Act[2] +
    D_Sys[7,3] * u_Act[3] +
    D_Sys[7,4] * u_Act[4] +
    D_Sys[7,5] * u_Act[5];

(* --- 2.11 Observer Innovation Vector: y_Innov = y_Meas - y_Pred --- *)
y_Innov[0] := y_Meas[0] - y_Pred[0];
y_Innov[1] := y_Meas[1] - y_Pred[1];
y_Innov[2] := y_Meas[2] - y_Pred[2];
y_Innov[3] := y_Meas[3] - y_Pred[3];
y_Innov[4] := y_Meas[4] - y_Pred[4];
y_Innov[5] := y_Meas[5] - y_Pred[5];
y_Innov[6] := y_Meas[6] - y_Pred[6];
y_Innov[7] := y_Meas[7] - y_Pred[7];

(* --- 2.12 Unrolled State-Space Propagation & Luenberger Correction: x[k+1] = A*x + B*u + L*innov --- *)
x_Next[0] :=
    A_Sys[0,0] * x_State[0] +
    A_Sys[0,1] * x_State[1] +
    A_Sys[0,2] * x_State[2] +
    A_Sys[0,3] * x_State[3] +
    A_Sys[0,4] * x_State[4] +
    A_Sys[0,5] * x_State[5] +
    A_Sys[0,6] * x_State[6] +
    A_Sys[0,7] * x_State[7] +
    B_Sys[0,0] * u_Act[0] +
    B_Sys[0,1] * u_Act[1] +
    B_Sys[0,2] * u_Act[2] +
    B_Sys[0,3] * u_Act[3] +
    B_Sys[0,4] * u_Act[4] +
    B_Sys[0,5] * u_Act[5] +
    L_Obs[0,0] * y_Innov[0] +
    L_Obs[0,1] * y_Innov[1] +
    L_Obs[0,2] * y_Innov[2] +
    L_Obs[0,3] * y_Innov[3] +
    L_Obs[0,4] * y_Innov[4] +
    L_Obs[0,5] * y_Innov[5] +
    L_Obs[0,6] * y_Innov[6] +
    L_Obs[0,7] * y_Innov[7];
x_Next[1] :=
    A_Sys[1,0] * x_State[0] +
    A_Sys[1,1] * x_State[1] +
    A_Sys[1,2] * x_State[2] +
    A_Sys[1,3] * x_State[3] +
    A_Sys[1,4] * x_State[4] +
    A_Sys[1,5] * x_State[5] +
    A_Sys[1,6] * x_State[6] +
    A_Sys[1,7] * x_State[7] +
    B_Sys[1,0] * u_Act[0] +
    B_Sys[1,1] * u_Act[1] +
    B_Sys[1,2] * u_Act[2] +
    B_Sys[1,3] * u_Act[3] +
    B_Sys[1,4] * u_Act[4] +
    B_Sys[1,5] * u_Act[5] +
    L_Obs[1,0] * y_Innov[0] +
    L_Obs[1,1] * y_Innov[1] +
    L_Obs[1,2] * y_Innov[2] +
    L_Obs[1,3] * y_Innov[3] +
    L_Obs[1,4] * y_Innov[4] +
    L_Obs[1,5] * y_Innov[5] +
    L_Obs[1,6] * y_Innov[6] +
    L_Obs[1,7] * y_Innov[7];
x_Next[2] :=
    A_Sys[2,0] * x_State[0] +
    A_Sys[2,1] * x_State[1] +
    A_Sys[2,2] * x_State[2] +
    A_Sys[2,3] * x_State[3] +
    A_Sys[2,4] * x_State[4] +
    A_Sys[2,5] * x_State[5] +
    A_Sys[2,6] * x_State[6] +
    A_Sys[2,7] * x_State[7] +
    B_Sys[2,0] * u_Act[0] +
    B_Sys[2,1] * u_Act[1] +
    B_Sys[2,2] * u_Act[2] +
    B_Sys[2,3] * u_Act[3] +
    B_Sys[2,4] * u_Act[4] +
    B_Sys[2,5] * u_Act[5] +
    L_Obs[2,0] * y_Innov[0] +
    L_Obs[2,1] * y_Innov[1] +
    L_Obs[2,2] * y_Innov[2] +
    L_Obs[2,3] * y_Innov[3] +
    L_Obs[2,4] * y_Innov[4] +
    L_Obs[2,5] * y_Innov[5] +
    L_Obs[2,6] * y_Innov[6] +
    L_Obs[2,7] * y_Innov[7];
x_Next[3] :=
    A_Sys[3,0] * x_State[0] +
    A_Sys[3,1] * x_State[1] +
    A_Sys[3,2] * x_State[2] +
    A_Sys[3,3] * x_State[3] +
    A_Sys[3,4] * x_State[4] +
    A_Sys[3,5] * x_State[5] +
    A_Sys[3,6] * x_State[6] +
    A_Sys[3,7] * x_State[7] +
    B_Sys[3,0] * u_Act[0] +
    B_Sys[3,1] * u_Act[1] +
    B_Sys[3,2] * u_Act[2] +
    B_Sys[3,3] * u_Act[3] +
    B_Sys[3,4] * u_Act[4] +
    B_Sys[3,5] * u_Act[5] +
    L_Obs[3,0] * y_Innov[0] +
    L_Obs[3,1] * y_Innov[1] +
    L_Obs[3,2] * y_Innov[2] +
    L_Obs[3,3] * y_Innov[3] +
    L_Obs[3,4] * y_Innov[4] +
    L_Obs[3,5] * y_Innov[5] +
    L_Obs[3,6] * y_Innov[6] +
    L_Obs[3,7] * y_Innov[7];
x_Next[4] :=
    A_Sys[4,0] * x_State[0] +
    A_Sys[4,1] * x_State[1] +
    A_Sys[4,2] * x_State[2] +
    A_Sys[4,3] * x_State[3] +
    A_Sys[4,4] * x_State[4] +
    A_Sys[4,5] * x_State[5] +
    A_Sys[4,6] * x_State[6] +
    A_Sys[4,7] * x_State[7] +
    B_Sys[4,0] * u_Act[0] +
    B_Sys[4,1] * u_Act[1] +
    B_Sys[4,2] * u_Act[2] +
    B_Sys[4,3] * u_Act[3] +
    B_Sys[4,4] * u_Act[4] +
    B_Sys[4,5] * u_Act[5] +
    L_Obs[4,0] * y_Innov[0] +
    L_Obs[4,1] * y_Innov[1] +
    L_Obs[4,2] * y_Innov[2] +
    L_Obs[4,3] * y_Innov[3] +
    L_Obs[4,4] * y_Innov[4] +
    L_Obs[4,5] * y_Innov[5] +
    L_Obs[4,6] * y_Innov[6] +
    L_Obs[4,7] * y_Innov[7];
x_Next[5] :=
    A_Sys[5,0] * x_State[0] +
    A_Sys[5,1] * x_State[1] +
    A_Sys[5,2] * x_State[2] +
    A_Sys[5,3] * x_State[3] +
    A_Sys[5,4] * x_State[4] +
    A_Sys[5,5] * x_State[5] +
    A_Sys[5,6] * x_State[6] +
    A_Sys[5,7] * x_State[7] +
    B_Sys[5,0] * u_Act[0] +
    B_Sys[5,1] * u_Act[1] +
    B_Sys[5,2] * u_Act[2] +
    B_Sys[5,3] * u_Act[3] +
    B_Sys[5,4] * u_Act[4] +
    B_Sys[5,5] * u_Act[5] +
    L_Obs[5,0] * y_Innov[0] +
    L_Obs[5,1] * y_Innov[1] +
    L_Obs[5,2] * y_Innov[2] +
    L_Obs[5,3] * y_Innov[3] +
    L_Obs[5,4] * y_Innov[4] +
    L_Obs[5,5] * y_Innov[5] +
    L_Obs[5,6] * y_Innov[6] +
    L_Obs[5,7] * y_Innov[7];
x_Next[6] :=
    A_Sys[6,0] * x_State[0] +
    A_Sys[6,1] * x_State[1] +
    A_Sys[6,2] * x_State[2] +
    A_Sys[6,3] * x_State[3] +
    A_Sys[6,4] * x_State[4] +
    A_Sys[6,5] * x_State[5] +
    A_Sys[6,6] * x_State[6] +
    A_Sys[6,7] * x_State[7] +
    B_Sys[6,0] * u_Act[0] +
    B_Sys[6,1] * u_Act[1] +
    B_Sys[6,2] * u_Act[2] +
    B_Sys[6,3] * u_Act[3] +
    B_Sys[6,4] * u_Act[4] +
    B_Sys[6,5] * u_Act[5] +
    L_Obs[6,0] * y_Innov[0] +
    L_Obs[6,1] * y_Innov[1] +
    L_Obs[6,2] * y_Innov[2] +
    L_Obs[6,3] * y_Innov[3] +
    L_Obs[6,4] * y_Innov[4] +
    L_Obs[6,5] * y_Innov[5] +
    L_Obs[6,6] * y_Innov[6] +
    L_Obs[6,7] * y_Innov[7];
x_Next[7] :=
    A_Sys[7,0] * x_State[0] +
    A_Sys[7,1] * x_State[1] +
    A_Sys[7,2] * x_State[2] +
    A_Sys[7,3] * x_State[3] +
    A_Sys[7,4] * x_State[4] +
    A_Sys[7,5] * x_State[5] +
    A_Sys[7,6] * x_State[6] +
    A_Sys[7,7] * x_State[7] +
    B_Sys[7,0] * u_Act[0] +
    B_Sys[7,1] * u_Act[1] +
    B_Sys[7,2] * u_Act[2] +
    B_Sys[7,3] * u_Act[3] +
    B_Sys[7,4] * u_Act[4] +
    B_Sys[7,5] * u_Act[5] +
    L_Obs[7,0] * y_Innov[0] +
    L_Obs[7,1] * y_Innov[1] +
    L_Obs[7,2] * y_Innov[2] +
    L_Obs[7,3] * y_Innov[3] +
    L_Obs[7,4] * y_Innov[4] +
    L_Obs[7,5] * y_Innov[5] +
    L_Obs[7,6] * y_Innov[6] +
    L_Obs[7,7] * y_Innov[7];

(* --- 2.13 State Update & Nonlinear Squeeze-Film / Convective Boundary Clamp --- *)
x_State[0] := x_Next[0];
x_State[1] := x_Next[1];
x_State[2] := x_Next[2];
x_State[3] := x_Next[3];
x_State[4] := x_Next[4];
x_State[5] := x_Next[5];
x_State[6] := x_Next[6];
x_State[7] := x_Next[7];
IF x_State[3] < 10.0 THEN x_State[3] := 10.0; END_IF;
IF x_State[3] > 460.0 THEN x_State[3] := 460.0; END_IF;
IF x_State[7] < 0.1 THEN x_State[7] := 0.1; END_IF;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & SLEW CONSTRAINTS   *)
(* ============================================================================ *)

(* --- 3.1 Assemble Dynamic Reference State Trajectory x_Ref[0..7] --- *)
x_Ref[0] := rDynamicRefZ_um;
x_Ref[1] := 0.0;
x_Ref[2] := rDynamicRefForce_N;
x_Ref[3] := rDynamicRefTemp_C;
x_Ref[4] := rEstThermalZDrift_um;
x_Ref[5] := 0.0; (* Target die-to-substrate X residual = 0.0 [um] *)
x_Ref[6] := 0.0; (* Target die-to-substrate Y residual = 0.0 [um] *)
x_Ref[7] := rSpTargetO2_ppm;

(* --- 3.2 Warm-Start Receding-Horizon Control Shift u_Horiz[k] <- u_Horiz[k+1] --- *)
u_Horiz[0,0] := u_Horiz[1,0];
u_Horiz[0,1] := u_Horiz[1,1];
u_Horiz[0,2] := u_Horiz[1,2];
u_Horiz[0,3] := u_Horiz[1,3];
u_Horiz[0,4] := u_Horiz[1,4];
u_Horiz[0,5] := u_Horiz[1,5];
u_Horiz[1,0] := u_Horiz[2,0];
u_Horiz[1,1] := u_Horiz[2,1];
u_Horiz[1,2] := u_Horiz[2,2];
u_Horiz[1,3] := u_Horiz[2,3];
u_Horiz[1,4] := u_Horiz[2,4];
u_Horiz[1,5] := u_Horiz[2,5];
u_Horiz[2,0] := u_Horiz[3,0];
u_Horiz[2,1] := u_Horiz[3,1];
u_Horiz[2,2] := u_Horiz[3,2];
u_Horiz[2,3] := u_Horiz[3,3];
u_Horiz[2,4] := u_Horiz[3,4];
u_Horiz[2,5] := u_Horiz[3,5];
u_Horiz[3,0] := u_Horiz[4,0];
u_Horiz[3,1] := u_Horiz[4,1];
u_Horiz[3,2] := u_Horiz[4,2];
u_Horiz[3,3] := u_Horiz[4,3];
u_Horiz[3,4] := u_Horiz[4,4];
u_Horiz[3,5] := u_Horiz[4,5];
u_Horiz[4,0] := u_Horiz[5,0];
u_Horiz[4,1] := u_Horiz[5,1];
u_Horiz[4,2] := u_Horiz[5,2];
u_Horiz[4,3] := u_Horiz[5,3];
u_Horiz[4,4] := u_Horiz[5,4];
u_Horiz[4,5] := u_Horiz[5,5];
u_Horiz[5,0] := u_Horiz[6,0];
u_Horiz[5,1] := u_Horiz[6,1];
u_Horiz[5,2] := u_Horiz[6,2];
u_Horiz[5,3] := u_Horiz[6,3];
u_Horiz[5,4] := u_Horiz[6,4];
u_Horiz[5,5] := u_Horiz[6,5];
u_Horiz[6,0] := u_Horiz[7,0];
u_Horiz[6,1] := u_Horiz[7,1];
u_Horiz[6,2] := u_Horiz[7,2];
u_Horiz[6,3] := u_Horiz[7,3];
u_Horiz[6,4] := u_Horiz[7,4];
u_Horiz[6,5] := u_Horiz[7,5];
u_Horiz[7,0] := u_Horiz[6,0];
u_Horiz[7,1] := u_Horiz[6,1];
u_Horiz[7,2] := u_Horiz[6,2];
u_Horiz[7,3] := u_Horiz[6,3];
u_Horiz[7,4] := u_Horiz[6,4];
u_Horiz[7,5] := u_Horiz[6,5];

(* Seed Initial Prediction State x_Pred[0, 0..7] from Observer State x_State *)
x_Pred[0,0] := x_State[0];
x_Pred[0,1] := x_State[1];
x_Pred[0,2] := x_State[2];
x_Pred[0,3] := x_State[3];
x_Pred[0,4] := x_State[4];
x_Pred[0,5] := x_State[5];
x_Pred[0,6] := x_State[6];
x_Pred[0,7] := x_State[7];

(* Adaptive Gradient Step Size based on PackML Active Force/Thermal Phase *)
IF (eState = 6) AND (iSubStep >= 4) AND (iSubStep <= 8) THEN
    rMpcAlphaEff := 0.018;
ELSE
    rMpcAlphaEff := rMpcStepSize;
END_IF;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS 1 OF 2 (UNROLLED N=8 HORIZON)        *)
(* ======================================================================== *)
rMpcCostCurr := 0.0;

(* --- Pass 1 Forward Prediction Step k=0 -> k=1 --- *)
x_Pred[1,0] := A_Sys[0,0] * x_Pred[0,0] + A_Sys[0,1] * x_Pred[0,1] + A_Sys[0,2] * x_Pred[0,2] + A_Sys[0,3] * x_Pred[0,3] + A_Sys[0,4] * x_Pred[0,4] + A_Sys[0,5] * x_Pred[0,5] + A_Sys[0,6] * x_Pred[0,6] + A_Sys[0,7] * x_Pred[0,7] + B_Sys[0,0] * u_Horiz[0,0] + B_Sys[0,1] * u_Horiz[0,1] + B_Sys[0,2] * u_Horiz[0,2] + B_Sys[0,3] * u_Horiz[0,3] + B_Sys[0,4] * u_Horiz[0,4] + B_Sys[0,5] * u_Horiz[0,5];
x_Pred[1,1] := A_Sys[1,0] * x_Pred[0,0] + A_Sys[1,1] * x_Pred[0,1] + A_Sys[1,2] * x_Pred[0,2] + A_Sys[1,3] * x_Pred[0,3] + A_Sys[1,4] * x_Pred[0,4] + A_Sys[1,5] * x_Pred[0,5] + A_Sys[1,6] * x_Pred[0,6] + A_Sys[1,7] * x_Pred[0,7] + B_Sys[1,0] * u_Horiz[0,0] + B_Sys[1,1] * u_Horiz[0,1] + B_Sys[1,2] * u_Horiz[0,2] + B_Sys[1,3] * u_Horiz[0,3] + B_Sys[1,4] * u_Horiz[0,4] + B_Sys[1,5] * u_Horiz[0,5];
x_Pred[1,2] := A_Sys[2,0] * x_Pred[0,0] + A_Sys[2,1] * x_Pred[0,1] + A_Sys[2,2] * x_Pred[0,2] + A_Sys[2,3] * x_Pred[0,3] + A_Sys[2,4] * x_Pred[0,4] + A_Sys[2,5] * x_Pred[0,5] + A_Sys[2,6] * x_Pred[0,6] + A_Sys[2,7] * x_Pred[0,7] + B_Sys[2,0] * u_Horiz[0,0] + B_Sys[2,1] * u_Horiz[0,1] + B_Sys[2,2] * u_Horiz[0,2] + B_Sys[2,3] * u_Horiz[0,3] + B_Sys[2,4] * u_Horiz[0,4] + B_Sys[2,5] * u_Horiz[0,5];
x_Pred[1,3] := A_Sys[3,0] * x_Pred[0,0] + A_Sys[3,1] * x_Pred[0,1] + A_Sys[3,2] * x_Pred[0,2] + A_Sys[3,3] * x_Pred[0,3] + A_Sys[3,4] * x_Pred[0,4] + A_Sys[3,5] * x_Pred[0,5] + A_Sys[3,6] * x_Pred[0,6] + A_Sys[3,7] * x_Pred[0,7] + B_Sys[3,0] * u_Horiz[0,0] + B_Sys[3,1] * u_Horiz[0,1] + B_Sys[3,2] * u_Horiz[0,2] + B_Sys[3,3] * u_Horiz[0,3] + B_Sys[3,4] * u_Horiz[0,4] + B_Sys[3,5] * u_Horiz[0,5];
x_Pred[1,4] := A_Sys[4,0] * x_Pred[0,0] + A_Sys[4,1] * x_Pred[0,1] + A_Sys[4,2] * x_Pred[0,2] + A_Sys[4,3] * x_Pred[0,3] + A_Sys[4,4] * x_Pred[0,4] + A_Sys[4,5] * x_Pred[0,5] + A_Sys[4,6] * x_Pred[0,6] + A_Sys[4,7] * x_Pred[0,7] + B_Sys[4,0] * u_Horiz[0,0] + B_Sys[4,1] * u_Horiz[0,1] + B_Sys[4,2] * u_Horiz[0,2] + B_Sys[4,3] * u_Horiz[0,3] + B_Sys[4,4] * u_Horiz[0,4] + B_Sys[4,5] * u_Horiz[0,5];
x_Pred[1,5] := A_Sys[5,0] * x_Pred[0,0] + A_Sys[5,1] * x_Pred[0,1] + A_Sys[5,2] * x_Pred[0,2] + A_Sys[5,3] * x_Pred[0,3] + A_Sys[5,4] * x_Pred[0,4] + A_Sys[5,5] * x_Pred[0,5] + A_Sys[5,6] * x_Pred[0,6] + A_Sys[5,7] * x_Pred[0,7] + B_Sys[5,0] * u_Horiz[0,0] + B_Sys[5,1] * u_Horiz[0,1] + B_Sys[5,2] * u_Horiz[0,2] + B_Sys[5,3] * u_Horiz[0,3] + B_Sys[5,4] * u_Horiz[0,4] + B_Sys[5,5] * u_Horiz[0,5];
x_Pred[1,6] := A_Sys[6,0] * x_Pred[0,0] + A_Sys[6,1] * x_Pred[0,1] + A_Sys[6,2] * x_Pred[0,2] + A_Sys[6,3] * x_Pred[0,3] + A_Sys[6,4] * x_Pred[0,4] + A_Sys[6,5] * x_Pred[0,5] + A_Sys[6,6] * x_Pred[0,6] + A_Sys[6,7] * x_Pred[0,7] + B_Sys[6,0] * u_Horiz[0,0] + B_Sys[6,1] * u_Horiz[0,1] + B_Sys[6,2] * u_Horiz[0,2] + B_Sys[6,3] * u_Horiz[0,3] + B_Sys[6,4] * u_Horiz[0,4] + B_Sys[6,5] * u_Horiz[0,5];
x_Pred[1,7] := A_Sys[7,0] * x_Pred[0,0] + A_Sys[7,1] * x_Pred[0,1] + A_Sys[7,2] * x_Pred[0,2] + A_Sys[7,3] * x_Pred[0,3] + A_Sys[7,4] * x_Pred[0,4] + A_Sys[7,5] * x_Pred[0,5] + A_Sys[7,6] * x_Pred[0,6] + A_Sys[7,7] * x_Pred[0,7] + B_Sys[7,0] * u_Horiz[0,0] + B_Sys[7,1] * u_Horiz[0,1] + B_Sys[7,2] * u_Horiz[0,2] + B_Sys[7,3] * u_Horiz[0,3] + B_Sys[7,4] * u_Horiz[0,4] + B_Sys[7,5] * u_Horiz[0,5];
arrMpcErr[0,0] := x_Pred[0,0] - x_Ref[0];
arrMpcErr[0,1] := x_Pred[0,1] - x_Ref[1];
arrMpcErr[0,2] := x_Pred[0,2] - x_Ref[2];
arrMpcErr[0,3] := x_Pred[0,3] - x_Ref[3];
arrMpcErr[0,4] := x_Pred[0,4] - x_Ref[4];
arrMpcErr[0,5] := x_Pred[0,5] - x_Ref[5];
arrMpcErr[0,6] := x_Pred[0,6] - x_Ref[6];
arrMpcErr[0,7] := x_Pred[0,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[0,0] * Q_MPC[0,0] * arrMpcErr[0,0] + arrMpcErr[0,1] * Q_MPC[1,1] * arrMpcErr[0,1] + arrMpcErr[0,2] * Q_MPC[2,2] * arrMpcErr[0,2] + arrMpcErr[0,3] * Q_MPC[3,3] * arrMpcErr[0,3] + arrMpcErr[0,4] * Q_MPC[4,4] * arrMpcErr[0,4] + arrMpcErr[0,5] * Q_MPC[5,5] * arrMpcErr[0,5] + arrMpcErr[0,6] * Q_MPC[6,6] * arrMpcErr[0,6] + arrMpcErr[0,7] * Q_MPC[7,7] * arrMpcErr[0,7] + 2.0 * arrMpcErr[0,5] * Q_MPC[5,6] * arrMpcErr[0,6] + u_Horiz[0,0] * R_MPC[0,0] * u_Horiz[0,0] + u_Horiz[0,1] * R_MPC[1,1] * u_Horiz[0,1] + u_Horiz[0,2] * R_MPC[2,2] * u_Horiz[0,2] + u_Horiz[0,3] * R_MPC[3,3] * u_Horiz[0,3] + u_Horiz[0,4] * R_MPC[4,4] * u_Horiz[0,4] + u_Horiz[0,5] * R_MPC[5,5] * u_Horiz[0,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=1 -> k=2 --- *)
x_Pred[2,0] := A_Sys[0,0] * x_Pred[1,0] + A_Sys[0,1] * x_Pred[1,1] + A_Sys[0,2] * x_Pred[1,2] + A_Sys[0,3] * x_Pred[1,3] + A_Sys[0,4] * x_Pred[1,4] + A_Sys[0,5] * x_Pred[1,5] + A_Sys[0,6] * x_Pred[1,6] + A_Sys[0,7] * x_Pred[1,7] + B_Sys[0,0] * u_Horiz[1,0] + B_Sys[0,1] * u_Horiz[1,1] + B_Sys[0,2] * u_Horiz[1,2] + B_Sys[0,3] * u_Horiz[1,3] + B_Sys[0,4] * u_Horiz[1,4] + B_Sys[0,5] * u_Horiz[1,5];
x_Pred[2,1] := A_Sys[1,0] * x_Pred[1,0] + A_Sys[1,1] * x_Pred[1,1] + A_Sys[1,2] * x_Pred[1,2] + A_Sys[1,3] * x_Pred[1,3] + A_Sys[1,4] * x_Pred[1,4] + A_Sys[1,5] * x_Pred[1,5] + A_Sys[1,6] * x_Pred[1,6] + A_Sys[1,7] * x_Pred[1,7] + B_Sys[1,0] * u_Horiz[1,0] + B_Sys[1,1] * u_Horiz[1,1] + B_Sys[1,2] * u_Horiz[1,2] + B_Sys[1,3] * u_Horiz[1,3] + B_Sys[1,4] * u_Horiz[1,4] + B_Sys[1,5] * u_Horiz[1,5];
x_Pred[2,2] := A_Sys[2,0] * x_Pred[1,0] + A_Sys[2,1] * x_Pred[1,1] + A_Sys[2,2] * x_Pred[1,2] + A_Sys[2,3] * x_Pred[1,3] + A_Sys[2,4] * x_Pred[1,4] + A_Sys[2,5] * x_Pred[1,5] + A_Sys[2,6] * x_Pred[1,6] + A_Sys[2,7] * x_Pred[1,7] + B_Sys[2,0] * u_Horiz[1,0] + B_Sys[2,1] * u_Horiz[1,1] + B_Sys[2,2] * u_Horiz[1,2] + B_Sys[2,3] * u_Horiz[1,3] + B_Sys[2,4] * u_Horiz[1,4] + B_Sys[2,5] * u_Horiz[1,5];
x_Pred[2,3] := A_Sys[3,0] * x_Pred[1,0] + A_Sys[3,1] * x_Pred[1,1] + A_Sys[3,2] * x_Pred[1,2] + A_Sys[3,3] * x_Pred[1,3] + A_Sys[3,4] * x_Pred[1,4] + A_Sys[3,5] * x_Pred[1,5] + A_Sys[3,6] * x_Pred[1,6] + A_Sys[3,7] * x_Pred[1,7] + B_Sys[3,0] * u_Horiz[1,0] + B_Sys[3,1] * u_Horiz[1,1] + B_Sys[3,2] * u_Horiz[1,2] + B_Sys[3,3] * u_Horiz[1,3] + B_Sys[3,4] * u_Horiz[1,4] + B_Sys[3,5] * u_Horiz[1,5];
x_Pred[2,4] := A_Sys[4,0] * x_Pred[1,0] + A_Sys[4,1] * x_Pred[1,1] + A_Sys[4,2] * x_Pred[1,2] + A_Sys[4,3] * x_Pred[1,3] + A_Sys[4,4] * x_Pred[1,4] + A_Sys[4,5] * x_Pred[1,5] + A_Sys[4,6] * x_Pred[1,6] + A_Sys[4,7] * x_Pred[1,7] + B_Sys[4,0] * u_Horiz[1,0] + B_Sys[4,1] * u_Horiz[1,1] + B_Sys[4,2] * u_Horiz[1,2] + B_Sys[4,3] * u_Horiz[1,3] + B_Sys[4,4] * u_Horiz[1,4] + B_Sys[4,5] * u_Horiz[1,5];
x_Pred[2,5] := A_Sys[5,0] * x_Pred[1,0] + A_Sys[5,1] * x_Pred[1,1] + A_Sys[5,2] * x_Pred[1,2] + A_Sys[5,3] * x_Pred[1,3] + A_Sys[5,4] * x_Pred[1,4] + A_Sys[5,5] * x_Pred[1,5] + A_Sys[5,6] * x_Pred[1,6] + A_Sys[5,7] * x_Pred[1,7] + B_Sys[5,0] * u_Horiz[1,0] + B_Sys[5,1] * u_Horiz[1,1] + B_Sys[5,2] * u_Horiz[1,2] + B_Sys[5,3] * u_Horiz[1,3] + B_Sys[5,4] * u_Horiz[1,4] + B_Sys[5,5] * u_Horiz[1,5];
x_Pred[2,6] := A_Sys[6,0] * x_Pred[1,0] + A_Sys[6,1] * x_Pred[1,1] + A_Sys[6,2] * x_Pred[1,2] + A_Sys[6,3] * x_Pred[1,3] + A_Sys[6,4] * x_Pred[1,4] + A_Sys[6,5] * x_Pred[1,5] + A_Sys[6,6] * x_Pred[1,6] + A_Sys[6,7] * x_Pred[1,7] + B_Sys[6,0] * u_Horiz[1,0] + B_Sys[6,1] * u_Horiz[1,1] + B_Sys[6,2] * u_Horiz[1,2] + B_Sys[6,3] * u_Horiz[1,3] + B_Sys[6,4] * u_Horiz[1,4] + B_Sys[6,5] * u_Horiz[1,5];
x_Pred[2,7] := A_Sys[7,0] * x_Pred[1,0] + A_Sys[7,1] * x_Pred[1,1] + A_Sys[7,2] * x_Pred[1,2] + A_Sys[7,3] * x_Pred[1,3] + A_Sys[7,4] * x_Pred[1,4] + A_Sys[7,5] * x_Pred[1,5] + A_Sys[7,6] * x_Pred[1,6] + A_Sys[7,7] * x_Pred[1,7] + B_Sys[7,0] * u_Horiz[1,0] + B_Sys[7,1] * u_Horiz[1,1] + B_Sys[7,2] * u_Horiz[1,2] + B_Sys[7,3] * u_Horiz[1,3] + B_Sys[7,4] * u_Horiz[1,4] + B_Sys[7,5] * u_Horiz[1,5];
arrMpcErr[1,0] := x_Pred[1,0] - x_Ref[0];
arrMpcErr[1,1] := x_Pred[1,1] - x_Ref[1];
arrMpcErr[1,2] := x_Pred[1,2] - x_Ref[2];
arrMpcErr[1,3] := x_Pred[1,3] - x_Ref[3];
arrMpcErr[1,4] := x_Pred[1,4] - x_Ref[4];
arrMpcErr[1,5] := x_Pred[1,5] - x_Ref[5];
arrMpcErr[1,6] := x_Pred[1,6] - x_Ref[6];
arrMpcErr[1,7] := x_Pred[1,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[1,0] * Q_MPC[0,0] * arrMpcErr[1,0] + arrMpcErr[1,1] * Q_MPC[1,1] * arrMpcErr[1,1] + arrMpcErr[1,2] * Q_MPC[2,2] * arrMpcErr[1,2] + arrMpcErr[1,3] * Q_MPC[3,3] * arrMpcErr[1,3] + arrMpcErr[1,4] * Q_MPC[4,4] * arrMpcErr[1,4] + arrMpcErr[1,5] * Q_MPC[5,5] * arrMpcErr[1,5] + arrMpcErr[1,6] * Q_MPC[6,6] * arrMpcErr[1,6] + arrMpcErr[1,7] * Q_MPC[7,7] * arrMpcErr[1,7] + 2.0 * arrMpcErr[1,5] * Q_MPC[5,6] * arrMpcErr[1,6] + u_Horiz[1,0] * R_MPC[0,0] * u_Horiz[1,0] + u_Horiz[1,1] * R_MPC[1,1] * u_Horiz[1,1] + u_Horiz[1,2] * R_MPC[2,2] * u_Horiz[1,2] + u_Horiz[1,3] * R_MPC[3,3] * u_Horiz[1,3] + u_Horiz[1,4] * R_MPC[4,4] * u_Horiz[1,4] + u_Horiz[1,5] * R_MPC[5,5] * u_Horiz[1,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=2 -> k=3 --- *)
x_Pred[3,0] := A_Sys[0,0] * x_Pred[2,0] + A_Sys[0,1] * x_Pred[2,1] + A_Sys[0,2] * x_Pred[2,2] + A_Sys[0,3] * x_Pred[2,3] + A_Sys[0,4] * x_Pred[2,4] + A_Sys[0,5] * x_Pred[2,5] + A_Sys[0,6] * x_Pred[2,6] + A_Sys[0,7] * x_Pred[2,7] + B_Sys[0,0] * u_Horiz[2,0] + B_Sys[0,1] * u_Horiz[2,1] + B_Sys[0,2] * u_Horiz[2,2] + B_Sys[0,3] * u_Horiz[2,3] + B_Sys[0,4] * u_Horiz[2,4] + B_Sys[0,5] * u_Horiz[2,5];
x_Pred[3,1] := A_Sys[1,0] * x_Pred[2,0] + A_Sys[1,1] * x_Pred[2,1] + A_Sys[1,2] * x_Pred[2,2] + A_Sys[1,3] * x_Pred[2,3] + A_Sys[1,4] * x_Pred[2,4] + A_Sys[1,5] * x_Pred[2,5] + A_Sys[1,6] * x_Pred[2,6] + A_Sys[1,7] * x_Pred[2,7] + B_Sys[1,0] * u_Horiz[2,0] + B_Sys[1,1] * u_Horiz[2,1] + B_Sys[1,2] * u_Horiz[2,2] + B_Sys[1,3] * u_Horiz[2,3] + B_Sys[1,4] * u_Horiz[2,4] + B_Sys[1,5] * u_Horiz[2,5];
x_Pred[3,2] := A_Sys[2,0] * x_Pred[2,0] + A_Sys[2,1] * x_Pred[2,1] + A_Sys[2,2] * x_Pred[2,2] + A_Sys[2,3] * x_Pred[2,3] + A_Sys[2,4] * x_Pred[2,4] + A_Sys[2,5] * x_Pred[2,5] + A_Sys[2,6] * x_Pred[2,6] + A_Sys[2,7] * x_Pred[2,7] + B_Sys[2,0] * u_Horiz[2,0] + B_Sys[2,1] * u_Horiz[2,1] + B_Sys[2,2] * u_Horiz[2,2] + B_Sys[2,3] * u_Horiz[2,3] + B_Sys[2,4] * u_Horiz[2,4] + B_Sys[2,5] * u_Horiz[2,5];
x_Pred[3,3] := A_Sys[3,0] * x_Pred[2,0] + A_Sys[3,1] * x_Pred[2,1] + A_Sys[3,2] * x_Pred[2,2] + A_Sys[3,3] * x_Pred[2,3] + A_Sys[3,4] * x_Pred[2,4] + A_Sys[3,5] * x_Pred[2,5] + A_Sys[3,6] * x_Pred[2,6] + A_Sys[3,7] * x_Pred[2,7] + B_Sys[3,0] * u_Horiz[2,0] + B_Sys[3,1] * u_Horiz[2,1] + B_Sys[3,2] * u_Horiz[2,2] + B_Sys[3,3] * u_Horiz[2,3] + B_Sys[3,4] * u_Horiz[2,4] + B_Sys[3,5] * u_Horiz[2,5];
x_Pred[3,4] := A_Sys[4,0] * x_Pred[2,0] + A_Sys[4,1] * x_Pred[2,1] + A_Sys[4,2] * x_Pred[2,2] + A_Sys[4,3] * x_Pred[2,3] + A_Sys[4,4] * x_Pred[2,4] + A_Sys[4,5] * x_Pred[2,5] + A_Sys[4,6] * x_Pred[2,6] + A_Sys[4,7] * x_Pred[2,7] + B_Sys[4,0] * u_Horiz[2,0] + B_Sys[4,1] * u_Horiz[2,1] + B_Sys[4,2] * u_Horiz[2,2] + B_Sys[4,3] * u_Horiz[2,3] + B_Sys[4,4] * u_Horiz[2,4] + B_Sys[4,5] * u_Horiz[2,5];
x_Pred[3,5] := A_Sys[5,0] * x_Pred[2,0] + A_Sys[5,1] * x_Pred[2,1] + A_Sys[5,2] * x_Pred[2,2] + A_Sys[5,3] * x_Pred[2,3] + A_Sys[5,4] * x_Pred[2,4] + A_Sys[5,5] * x_Pred[2,5] + A_Sys[5,6] * x_Pred[2,6] + A_Sys[5,7] * x_Pred[2,7] + B_Sys[5,0] * u_Horiz[2,0] + B_Sys[5,1] * u_Horiz[2,1] + B_Sys[5,2] * u_Horiz[2,2] + B_Sys[5,3] * u_Horiz[2,3] + B_Sys[5,4] * u_Horiz[2,4] + B_Sys[5,5] * u_Horiz[2,5];
x_Pred[3,6] := A_Sys[6,0] * x_Pred[2,0] + A_Sys[6,1] * x_Pred[2,1] + A_Sys[6,2] * x_Pred[2,2] + A_Sys[6,3] * x_Pred[2,3] + A_Sys[6,4] * x_Pred[2,4] + A_Sys[6,5] * x_Pred[2,5] + A_Sys[6,6] * x_Pred[2,6] + A_Sys[6,7] * x_Pred[2,7] + B_Sys[6,0] * u_Horiz[2,0] + B_Sys[6,1] * u_Horiz[2,1] + B_Sys[6,2] * u_Horiz[2,2] + B_Sys[6,3] * u_Horiz[2,3] + B_Sys[6,4] * u_Horiz[2,4] + B_Sys[6,5] * u_Horiz[2,5];
x_Pred[3,7] := A_Sys[7,0] * x_Pred[2,0] + A_Sys[7,1] * x_Pred[2,1] + A_Sys[7,2] * x_Pred[2,2] + A_Sys[7,3] * x_Pred[2,3] + A_Sys[7,4] * x_Pred[2,4] + A_Sys[7,5] * x_Pred[2,5] + A_Sys[7,6] * x_Pred[2,6] + A_Sys[7,7] * x_Pred[2,7] + B_Sys[7,0] * u_Horiz[2,0] + B_Sys[7,1] * u_Horiz[2,1] + B_Sys[7,2] * u_Horiz[2,2] + B_Sys[7,3] * u_Horiz[2,3] + B_Sys[7,4] * u_Horiz[2,4] + B_Sys[7,5] * u_Horiz[2,5];
arrMpcErr[2,0] := x_Pred[2,0] - x_Ref[0];
arrMpcErr[2,1] := x_Pred[2,1] - x_Ref[1];
arrMpcErr[2,2] := x_Pred[2,2] - x_Ref[2];
arrMpcErr[2,3] := x_Pred[2,3] - x_Ref[3];
arrMpcErr[2,4] := x_Pred[2,4] - x_Ref[4];
arrMpcErr[2,5] := x_Pred[2,5] - x_Ref[5];
arrMpcErr[2,6] := x_Pred[2,6] - x_Ref[6];
arrMpcErr[2,7] := x_Pred[2,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[2,0] * Q_MPC[0,0] * arrMpcErr[2,0] + arrMpcErr[2,1] * Q_MPC[1,1] * arrMpcErr[2,1] + arrMpcErr[2,2] * Q_MPC[2,2] * arrMpcErr[2,2] + arrMpcErr[2,3] * Q_MPC[3,3] * arrMpcErr[2,3] + arrMpcErr[2,4] * Q_MPC[4,4] * arrMpcErr[2,4] + arrMpcErr[2,5] * Q_MPC[5,5] * arrMpcErr[2,5] + arrMpcErr[2,6] * Q_MPC[6,6] * arrMpcErr[2,6] + arrMpcErr[2,7] * Q_MPC[7,7] * arrMpcErr[2,7] + 2.0 * arrMpcErr[2,5] * Q_MPC[5,6] * arrMpcErr[2,6] + u_Horiz[2,0] * R_MPC[0,0] * u_Horiz[2,0] + u_Horiz[2,1] * R_MPC[1,1] * u_Horiz[2,1] + u_Horiz[2,2] * R_MPC[2,2] * u_Horiz[2,2] + u_Horiz[2,3] * R_MPC[3,3] * u_Horiz[2,3] + u_Horiz[2,4] * R_MPC[4,4] * u_Horiz[2,4] + u_Horiz[2,5] * R_MPC[5,5] * u_Horiz[2,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=3 -> k=4 --- *)
x_Pred[4,0] := A_Sys[0,0] * x_Pred[3,0] + A_Sys[0,1] * x_Pred[3,1] + A_Sys[0,2] * x_Pred[3,2] + A_Sys[0,3] * x_Pred[3,3] + A_Sys[0,4] * x_Pred[3,4] + A_Sys[0,5] * x_Pred[3,5] + A_Sys[0,6] * x_Pred[3,6] + A_Sys[0,7] * x_Pred[3,7] + B_Sys[0,0] * u_Horiz[3,0] + B_Sys[0,1] * u_Horiz[3,1] + B_Sys[0,2] * u_Horiz[3,2] + B_Sys[0,3] * u_Horiz[3,3] + B_Sys[0,4] * u_Horiz[3,4] + B_Sys[0,5] * u_Horiz[3,5];
x_Pred[4,1] := A_Sys[1,0] * x_Pred[3,0] + A_Sys[1,1] * x_Pred[3,1] + A_Sys[1,2] * x_Pred[3,2] + A_Sys[1,3] * x_Pred[3,3] + A_Sys[1,4] * x_Pred[3,4] + A_Sys[1,5] * x_Pred[3,5] + A_Sys[1,6] * x_Pred[3,6] + A_Sys[1,7] * x_Pred[3,7] + B_Sys[1,0] * u_Horiz[3,0] + B_Sys[1,1] * u_Horiz[3,1] + B_Sys[1,2] * u_Horiz[3,2] + B_Sys[1,3] * u_Horiz[3,3] + B_Sys[1,4] * u_Horiz[3,4] + B_Sys[1,5] * u_Horiz[3,5];
x_Pred[4,2] := A_Sys[2,0] * x_Pred[3,0] + A_Sys[2,1] * x_Pred[3,1] + A_Sys[2,2] * x_Pred[3,2] + A_Sys[2,3] * x_Pred[3,3] + A_Sys[2,4] * x_Pred[3,4] + A_Sys[2,5] * x_Pred[3,5] + A_Sys[2,6] * x_Pred[3,6] + A_Sys[2,7] * x_Pred[3,7] + B_Sys[2,0] * u_Horiz[3,0] + B_Sys[2,1] * u_Horiz[3,1] + B_Sys[2,2] * u_Horiz[3,2] + B_Sys[2,3] * u_Horiz[3,3] + B_Sys[2,4] * u_Horiz[3,4] + B_Sys[2,5] * u_Horiz[3,5];
x_Pred[4,3] := A_Sys[3,0] * x_Pred[3,0] + A_Sys[3,1] * x_Pred[3,1] + A_Sys[3,2] * x_Pred[3,2] + A_Sys[3,3] * x_Pred[3,3] + A_Sys[3,4] * x_Pred[3,4] + A_Sys[3,5] * x_Pred[3,5] + A_Sys[3,6] * x_Pred[3,6] + A_Sys[3,7] * x_Pred[3,7] + B_Sys[3,0] * u_Horiz[3,0] + B_Sys[3,1] * u_Horiz[3,1] + B_Sys[3,2] * u_Horiz[3,2] + B_Sys[3,3] * u_Horiz[3,3] + B_Sys[3,4] * u_Horiz[3,4] + B_Sys[3,5] * u_Horiz[3,5];
x_Pred[4,4] := A_Sys[4,0] * x_Pred[3,0] + A_Sys[4,1] * x_Pred[3,1] + A_Sys[4,2] * x_Pred[3,2] + A_Sys[4,3] * x_Pred[3,3] + A_Sys[4,4] * x_Pred[3,4] + A_Sys[4,5] * x_Pred[3,5] + A_Sys[4,6] * x_Pred[3,6] + A_Sys[4,7] * x_Pred[3,7] + B_Sys[4,0] * u_Horiz[3,0] + B_Sys[4,1] * u_Horiz[3,1] + B_Sys[4,2] * u_Horiz[3,2] + B_Sys[4,3] * u_Horiz[3,3] + B_Sys[4,4] * u_Horiz[3,4] + B_Sys[4,5] * u_Horiz[3,5];
x_Pred[4,5] := A_Sys[5,0] * x_Pred[3,0] + A_Sys[5,1] * x_Pred[3,1] + A_Sys[5,2] * x_Pred[3,2] + A_Sys[5,3] * x_Pred[3,3] + A_Sys[5,4] * x_Pred[3,4] + A_Sys[5,5] * x_Pred[3,5] + A_Sys[5,6] * x_Pred[3,6] + A_Sys[5,7] * x_Pred[3,7] + B_Sys[5,0] * u_Horiz[3,0] + B_Sys[5,1] * u_Horiz[3,1] + B_Sys[5,2] * u_Horiz[3,2] + B_Sys[5,3] * u_Horiz[3,3] + B_Sys[5,4] * u_Horiz[3,4] + B_Sys[5,5] * u_Horiz[3,5];
x_Pred[4,6] := A_Sys[6,0] * x_Pred[3,0] + A_Sys[6,1] * x_Pred[3,1] + A_Sys[6,2] * x_Pred[3,2] + A_Sys[6,3] * x_Pred[3,3] + A_Sys[6,4] * x_Pred[3,4] + A_Sys[6,5] * x_Pred[3,5] + A_Sys[6,6] * x_Pred[3,6] + A_Sys[6,7] * x_Pred[3,7] + B_Sys[6,0] * u_Horiz[3,0] + B_Sys[6,1] * u_Horiz[3,1] + B_Sys[6,2] * u_Horiz[3,2] + B_Sys[6,3] * u_Horiz[3,3] + B_Sys[6,4] * u_Horiz[3,4] + B_Sys[6,5] * u_Horiz[3,5];
x_Pred[4,7] := A_Sys[7,0] * x_Pred[3,0] + A_Sys[7,1] * x_Pred[3,1] + A_Sys[7,2] * x_Pred[3,2] + A_Sys[7,3] * x_Pred[3,3] + A_Sys[7,4] * x_Pred[3,4] + A_Sys[7,5] * x_Pred[3,5] + A_Sys[7,6] * x_Pred[3,6] + A_Sys[7,7] * x_Pred[3,7] + B_Sys[7,0] * u_Horiz[3,0] + B_Sys[7,1] * u_Horiz[3,1] + B_Sys[7,2] * u_Horiz[3,2] + B_Sys[7,3] * u_Horiz[3,3] + B_Sys[7,4] * u_Horiz[3,4] + B_Sys[7,5] * u_Horiz[3,5];
arrMpcErr[3,0] := x_Pred[3,0] - x_Ref[0];
arrMpcErr[3,1] := x_Pred[3,1] - x_Ref[1];
arrMpcErr[3,2] := x_Pred[3,2] - x_Ref[2];
arrMpcErr[3,3] := x_Pred[3,3] - x_Ref[3];
arrMpcErr[3,4] := x_Pred[3,4] - x_Ref[4];
arrMpcErr[3,5] := x_Pred[3,5] - x_Ref[5];
arrMpcErr[3,6] := x_Pred[3,6] - x_Ref[6];
arrMpcErr[3,7] := x_Pred[3,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[3,0] * Q_MPC[0,0] * arrMpcErr[3,0] + arrMpcErr[3,1] * Q_MPC[1,1] * arrMpcErr[3,1] + arrMpcErr[3,2] * Q_MPC[2,2] * arrMpcErr[3,2] + arrMpcErr[3,3] * Q_MPC[3,3] * arrMpcErr[3,3] + arrMpcErr[3,4] * Q_MPC[4,4] * arrMpcErr[3,4] + arrMpcErr[3,5] * Q_MPC[5,5] * arrMpcErr[3,5] + arrMpcErr[3,6] * Q_MPC[6,6] * arrMpcErr[3,6] + arrMpcErr[3,7] * Q_MPC[7,7] * arrMpcErr[3,7] + 2.0 * arrMpcErr[3,5] * Q_MPC[5,6] * arrMpcErr[3,6] + u_Horiz[3,0] * R_MPC[0,0] * u_Horiz[3,0] + u_Horiz[3,1] * R_MPC[1,1] * u_Horiz[3,1] + u_Horiz[3,2] * R_MPC[2,2] * u_Horiz[3,2] + u_Horiz[3,3] * R_MPC[3,3] * u_Horiz[3,3] + u_Horiz[3,4] * R_MPC[4,4] * u_Horiz[3,4] + u_Horiz[3,5] * R_MPC[5,5] * u_Horiz[3,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=4 -> k=5 --- *)
x_Pred[5,0] := A_Sys[0,0] * x_Pred[4,0] + A_Sys[0,1] * x_Pred[4,1] + A_Sys[0,2] * x_Pred[4,2] + A_Sys[0,3] * x_Pred[4,3] + A_Sys[0,4] * x_Pred[4,4] + A_Sys[0,5] * x_Pred[4,5] + A_Sys[0,6] * x_Pred[4,6] + A_Sys[0,7] * x_Pred[4,7] + B_Sys[0,0] * u_Horiz[4,0] + B_Sys[0,1] * u_Horiz[4,1] + B_Sys[0,2] * u_Horiz[4,2] + B_Sys[0,3] * u_Horiz[4,3] + B_Sys[0,4] * u_Horiz[4,4] + B_Sys[0,5] * u_Horiz[4,5];
x_Pred[5,1] := A_Sys[1,0] * x_Pred[4,0] + A_Sys[1,1] * x_Pred[4,1] + A_Sys[1,2] * x_Pred[4,2] + A_Sys[1,3] * x_Pred[4,3] + A_Sys[1,4] * x_Pred[4,4] + A_Sys[1,5] * x_Pred[4,5] + A_Sys[1,6] * x_Pred[4,6] + A_Sys[1,7] * x_Pred[4,7] + B_Sys[1,0] * u_Horiz[4,0] + B_Sys[1,1] * u_Horiz[4,1] + B_Sys[1,2] * u_Horiz[4,2] + B_Sys[1,3] * u_Horiz[4,3] + B_Sys[1,4] * u_Horiz[4,4] + B_Sys[1,5] * u_Horiz[4,5];
x_Pred[5,2] := A_Sys[2,0] * x_Pred[4,0] + A_Sys[2,1] * x_Pred[4,1] + A_Sys[2,2] * x_Pred[4,2] + A_Sys[2,3] * x_Pred[4,3] + A_Sys[2,4] * x_Pred[4,4] + A_Sys[2,5] * x_Pred[4,5] + A_Sys[2,6] * x_Pred[4,6] + A_Sys[2,7] * x_Pred[4,7] + B_Sys[2,0] * u_Horiz[4,0] + B_Sys[2,1] * u_Horiz[4,1] + B_Sys[2,2] * u_Horiz[4,2] + B_Sys[2,3] * u_Horiz[4,3] + B_Sys[2,4] * u_Horiz[4,4] + B_Sys[2,5] * u_Horiz[4,5];
x_Pred[5,3] := A_Sys[3,0] * x_Pred[4,0] + A_Sys[3,1] * x_Pred[4,1] + A_Sys[3,2] * x_Pred[4,2] + A_Sys[3,3] * x_Pred[4,3] + A_Sys[3,4] * x_Pred[4,4] + A_Sys[3,5] * x_Pred[4,5] + A_Sys[3,6] * x_Pred[4,6] + A_Sys[3,7] * x_Pred[4,7] + B_Sys[3,0] * u_Horiz[4,0] + B_Sys[3,1] * u_Horiz[4,1] + B_Sys[3,2] * u_Horiz[4,2] + B_Sys[3,3] * u_Horiz[4,3] + B_Sys[3,4] * u_Horiz[4,4] + B_Sys[3,5] * u_Horiz[4,5];
x_Pred[5,4] := A_Sys[4,0] * x_Pred[4,0] + A_Sys[4,1] * x_Pred[4,1] + A_Sys[4,2] * x_Pred[4,2] + A_Sys[4,3] * x_Pred[4,3] + A_Sys[4,4] * x_Pred[4,4] + A_Sys[4,5] * x_Pred[4,5] + A_Sys[4,6] * x_Pred[4,6] + A_Sys[4,7] * x_Pred[4,7] + B_Sys[4,0] * u_Horiz[4,0] + B_Sys[4,1] * u_Horiz[4,1] + B_Sys[4,2] * u_Horiz[4,2] + B_Sys[4,3] * u_Horiz[4,3] + B_Sys[4,4] * u_Horiz[4,4] + B_Sys[4,5] * u_Horiz[4,5];
x_Pred[5,5] := A_Sys[5,0] * x_Pred[4,0] + A_Sys[5,1] * x_Pred[4,1] + A_Sys[5,2] * x_Pred[4,2] + A_Sys[5,3] * x_Pred[4,3] + A_Sys[5,4] * x_Pred[4,4] + A_Sys[5,5] * x_Pred[4,5] + A_Sys[5,6] * x_Pred[4,6] + A_Sys[5,7] * x_Pred[4,7] + B_Sys[5,0] * u_Horiz[4,0] + B_Sys[5,1] * u_Horiz[4,1] + B_Sys[5,2] * u_Horiz[4,2] + B_Sys[5,3] * u_Horiz[4,3] + B_Sys[5,4] * u_Horiz[4,4] + B_Sys[5,5] * u_Horiz[4,5];
x_Pred[5,6] := A_Sys[6,0] * x_Pred[4,0] + A_Sys[6,1] * x_Pred[4,1] + A_Sys[6,2] * x_Pred[4,2] + A_Sys[6,3] * x_Pred[4,3] + A_Sys[6,4] * x_Pred[4,4] + A_Sys[6,5] * x_Pred[4,5] + A_Sys[6,6] * x_Pred[4,6] + A_Sys[6,7] * x_Pred[4,7] + B_Sys[6,0] * u_Horiz[4,0] + B_Sys[6,1] * u_Horiz[4,1] + B_Sys[6,2] * u_Horiz[4,2] + B_Sys[6,3] * u_Horiz[4,3] + B_Sys[6,4] * u_Horiz[4,4] + B_Sys[6,5] * u_Horiz[4,5];
x_Pred[5,7] := A_Sys[7,0] * x_Pred[4,0] + A_Sys[7,1] * x_Pred[4,1] + A_Sys[7,2] * x_Pred[4,2] + A_Sys[7,3] * x_Pred[4,3] + A_Sys[7,4] * x_Pred[4,4] + A_Sys[7,5] * x_Pred[4,5] + A_Sys[7,6] * x_Pred[4,6] + A_Sys[7,7] * x_Pred[4,7] + B_Sys[7,0] * u_Horiz[4,0] + B_Sys[7,1] * u_Horiz[4,1] + B_Sys[7,2] * u_Horiz[4,2] + B_Sys[7,3] * u_Horiz[4,3] + B_Sys[7,4] * u_Horiz[4,4] + B_Sys[7,5] * u_Horiz[4,5];
arrMpcErr[4,0] := x_Pred[4,0] - x_Ref[0];
arrMpcErr[4,1] := x_Pred[4,1] - x_Ref[1];
arrMpcErr[4,2] := x_Pred[4,2] - x_Ref[2];
arrMpcErr[4,3] := x_Pred[4,3] - x_Ref[3];
arrMpcErr[4,4] := x_Pred[4,4] - x_Ref[4];
arrMpcErr[4,5] := x_Pred[4,5] - x_Ref[5];
arrMpcErr[4,6] := x_Pred[4,6] - x_Ref[6];
arrMpcErr[4,7] := x_Pred[4,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[4,0] * Q_MPC[0,0] * arrMpcErr[4,0] + arrMpcErr[4,1] * Q_MPC[1,1] * arrMpcErr[4,1] + arrMpcErr[4,2] * Q_MPC[2,2] * arrMpcErr[4,2] + arrMpcErr[4,3] * Q_MPC[3,3] * arrMpcErr[4,3] + arrMpcErr[4,4] * Q_MPC[4,4] * arrMpcErr[4,4] + arrMpcErr[4,5] * Q_MPC[5,5] * arrMpcErr[4,5] + arrMpcErr[4,6] * Q_MPC[6,6] * arrMpcErr[4,6] + arrMpcErr[4,7] * Q_MPC[7,7] * arrMpcErr[4,7] + 2.0 * arrMpcErr[4,5] * Q_MPC[5,6] * arrMpcErr[4,6] + u_Horiz[4,0] * R_MPC[0,0] * u_Horiz[4,0] + u_Horiz[4,1] * R_MPC[1,1] * u_Horiz[4,1] + u_Horiz[4,2] * R_MPC[2,2] * u_Horiz[4,2] + u_Horiz[4,3] * R_MPC[3,3] * u_Horiz[4,3] + u_Horiz[4,4] * R_MPC[4,4] * u_Horiz[4,4] + u_Horiz[4,5] * R_MPC[5,5] * u_Horiz[4,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=5 -> k=6 --- *)
x_Pred[6,0] := A_Sys[0,0] * x_Pred[5,0] + A_Sys[0,1] * x_Pred[5,1] + A_Sys[0,2] * x_Pred[5,2] + A_Sys[0,3] * x_Pred[5,3] + A_Sys[0,4] * x_Pred[5,4] + A_Sys[0,5] * x_Pred[5,5] + A_Sys[0,6] * x_Pred[5,6] + A_Sys[0,7] * x_Pred[5,7] + B_Sys[0,0] * u_Horiz[5,0] + B_Sys[0,1] * u_Horiz[5,1] + B_Sys[0,2] * u_Horiz[5,2] + B_Sys[0,3] * u_Horiz[5,3] + B_Sys[0,4] * u_Horiz[5,4] + B_Sys[0,5] * u_Horiz[5,5];
x_Pred[6,1] := A_Sys[1,0] * x_Pred[5,0] + A_Sys[1,1] * x_Pred[5,1] + A_Sys[1,2] * x_Pred[5,2] + A_Sys[1,3] * x_Pred[5,3] + A_Sys[1,4] * x_Pred[5,4] + A_Sys[1,5] * x_Pred[5,5] + A_Sys[1,6] * x_Pred[5,6] + A_Sys[1,7] * x_Pred[5,7] + B_Sys[1,0] * u_Horiz[5,0] + B_Sys[1,1] * u_Horiz[5,1] + B_Sys[1,2] * u_Horiz[5,2] + B_Sys[1,3] * u_Horiz[5,3] + B_Sys[1,4] * u_Horiz[5,4] + B_Sys[1,5] * u_Horiz[5,5];
x_Pred[6,2] := A_Sys[2,0] * x_Pred[5,0] + A_Sys[2,1] * x_Pred[5,1] + A_Sys[2,2] * x_Pred[5,2] + A_Sys[2,3] * x_Pred[5,3] + A_Sys[2,4] * x_Pred[5,4] + A_Sys[2,5] * x_Pred[5,5] + A_Sys[2,6] * x_Pred[5,6] + A_Sys[2,7] * x_Pred[5,7] + B_Sys[2,0] * u_Horiz[5,0] + B_Sys[2,1] * u_Horiz[5,1] + B_Sys[2,2] * u_Horiz[5,2] + B_Sys[2,3] * u_Horiz[5,3] + B_Sys[2,4] * u_Horiz[5,4] + B_Sys[2,5] * u_Horiz[5,5];
x_Pred[6,3] := A_Sys[3,0] * x_Pred[5,0] + A_Sys[3,1] * x_Pred[5,1] + A_Sys[3,2] * x_Pred[5,2] + A_Sys[3,3] * x_Pred[5,3] + A_Sys[3,4] * x_Pred[5,4] + A_Sys[3,5] * x_Pred[5,5] + A_Sys[3,6] * x_Pred[5,6] + A_Sys[3,7] * x_Pred[5,7] + B_Sys[3,0] * u_Horiz[5,0] + B_Sys[3,1] * u_Horiz[5,1] + B_Sys[3,2] * u_Horiz[5,2] + B_Sys[3,3] * u_Horiz[5,3] + B_Sys[3,4] * u_Horiz[5,4] + B_Sys[3,5] * u_Horiz[5,5];
x_Pred[6,4] := A_Sys[4,0] * x_Pred[5,0] + A_Sys[4,1] * x_Pred[5,1] + A_Sys[4,2] * x_Pred[5,2] + A_Sys[4,3] * x_Pred[5,3] + A_Sys[4,4] * x_Pred[5,4] + A_Sys[4,5] * x_Pred[5,5] + A_Sys[4,6] * x_Pred[5,6] + A_Sys[4,7] * x_Pred[5,7] + B_Sys[4,0] * u_Horiz[5,0] + B_Sys[4,1] * u_Horiz[5,1] + B_Sys[4,2] * u_Horiz[5,2] + B_Sys[4,3] * u_Horiz[5,3] + B_Sys[4,4] * u_Horiz[5,4] + B_Sys[4,5] * u_Horiz[5,5];
x_Pred[6,5] := A_Sys[5,0] * x_Pred[5,0] + A_Sys[5,1] * x_Pred[5,1] + A_Sys[5,2] * x_Pred[5,2] + A_Sys[5,3] * x_Pred[5,3] + A_Sys[5,4] * x_Pred[5,4] + A_Sys[5,5] * x_Pred[5,5] + A_Sys[5,6] * x_Pred[5,6] + A_Sys[5,7] * x_Pred[5,7] + B_Sys[5,0] * u_Horiz[5,0] + B_Sys[5,1] * u_Horiz[5,1] + B_Sys[5,2] * u_Horiz[5,2] + B_Sys[5,3] * u_Horiz[5,3] + B_Sys[5,4] * u_Horiz[5,4] + B_Sys[5,5] * u_Horiz[5,5];
x_Pred[6,6] := A_Sys[6,0] * x_Pred[5,0] + A_Sys[6,1] * x_Pred[5,1] + A_Sys[6,2] * x_Pred[5,2] + A_Sys[6,3] * x_Pred[5,3] + A_Sys[6,4] * x_Pred[5,4] + A_Sys[6,5] * x_Pred[5,5] + A_Sys[6,6] * x_Pred[5,6] + A_Sys[6,7] * x_Pred[5,7] + B_Sys[6,0] * u_Horiz[5,0] + B_Sys[6,1] * u_Horiz[5,1] + B_Sys[6,2] * u_Horiz[5,2] + B_Sys[6,3] * u_Horiz[5,3] + B_Sys[6,4] * u_Horiz[5,4] + B_Sys[6,5] * u_Horiz[5,5];
x_Pred[6,7] := A_Sys[7,0] * x_Pred[5,0] + A_Sys[7,1] * x_Pred[5,1] + A_Sys[7,2] * x_Pred[5,2] + A_Sys[7,3] * x_Pred[5,3] + A_Sys[7,4] * x_Pred[5,4] + A_Sys[7,5] * x_Pred[5,5] + A_Sys[7,6] * x_Pred[5,6] + A_Sys[7,7] * x_Pred[5,7] + B_Sys[7,0] * u_Horiz[5,0] + B_Sys[7,1] * u_Horiz[5,1] + B_Sys[7,2] * u_Horiz[5,2] + B_Sys[7,3] * u_Horiz[5,3] + B_Sys[7,4] * u_Horiz[5,4] + B_Sys[7,5] * u_Horiz[5,5];
arrMpcErr[5,0] := x_Pred[5,0] - x_Ref[0];
arrMpcErr[5,1] := x_Pred[5,1] - x_Ref[1];
arrMpcErr[5,2] := x_Pred[5,2] - x_Ref[2];
arrMpcErr[5,3] := x_Pred[5,3] - x_Ref[3];
arrMpcErr[5,4] := x_Pred[5,4] - x_Ref[4];
arrMpcErr[5,5] := x_Pred[5,5] - x_Ref[5];
arrMpcErr[5,6] := x_Pred[5,6] - x_Ref[6];
arrMpcErr[5,7] := x_Pred[5,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[5,0] * Q_MPC[0,0] * arrMpcErr[5,0] + arrMpcErr[5,1] * Q_MPC[1,1] * arrMpcErr[5,1] + arrMpcErr[5,2] * Q_MPC[2,2] * arrMpcErr[5,2] + arrMpcErr[5,3] * Q_MPC[3,3] * arrMpcErr[5,3] + arrMpcErr[5,4] * Q_MPC[4,4] * arrMpcErr[5,4] + arrMpcErr[5,5] * Q_MPC[5,5] * arrMpcErr[5,5] + arrMpcErr[5,6] * Q_MPC[6,6] * arrMpcErr[5,6] + arrMpcErr[5,7] * Q_MPC[7,7] * arrMpcErr[5,7] + 2.0 * arrMpcErr[5,5] * Q_MPC[5,6] * arrMpcErr[5,6] + u_Horiz[5,0] * R_MPC[0,0] * u_Horiz[5,0] + u_Horiz[5,1] * R_MPC[1,1] * u_Horiz[5,1] + u_Horiz[5,2] * R_MPC[2,2] * u_Horiz[5,2] + u_Horiz[5,3] * R_MPC[3,3] * u_Horiz[5,3] + u_Horiz[5,4] * R_MPC[4,4] * u_Horiz[5,4] + u_Horiz[5,5] * R_MPC[5,5] * u_Horiz[5,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=6 -> k=7 --- *)
x_Pred[7,0] := A_Sys[0,0] * x_Pred[6,0] + A_Sys[0,1] * x_Pred[6,1] + A_Sys[0,2] * x_Pred[6,2] + A_Sys[0,3] * x_Pred[6,3] + A_Sys[0,4] * x_Pred[6,4] + A_Sys[0,5] * x_Pred[6,5] + A_Sys[0,6] * x_Pred[6,6] + A_Sys[0,7] * x_Pred[6,7] + B_Sys[0,0] * u_Horiz[6,0] + B_Sys[0,1] * u_Horiz[6,1] + B_Sys[0,2] * u_Horiz[6,2] + B_Sys[0,3] * u_Horiz[6,3] + B_Sys[0,4] * u_Horiz[6,4] + B_Sys[0,5] * u_Horiz[6,5];
x_Pred[7,1] := A_Sys[1,0] * x_Pred[6,0] + A_Sys[1,1] * x_Pred[6,1] + A_Sys[1,2] * x_Pred[6,2] + A_Sys[1,3] * x_Pred[6,3] + A_Sys[1,4] * x_Pred[6,4] + A_Sys[1,5] * x_Pred[6,5] + A_Sys[1,6] * x_Pred[6,6] + A_Sys[1,7] * x_Pred[6,7] + B_Sys[1,0] * u_Horiz[6,0] + B_Sys[1,1] * u_Horiz[6,1] + B_Sys[1,2] * u_Horiz[6,2] + B_Sys[1,3] * u_Horiz[6,3] + B_Sys[1,4] * u_Horiz[6,4] + B_Sys[1,5] * u_Horiz[6,5];
x_Pred[7,2] := A_Sys[2,0] * x_Pred[6,0] + A_Sys[2,1] * x_Pred[6,1] + A_Sys[2,2] * x_Pred[6,2] + A_Sys[2,3] * x_Pred[6,3] + A_Sys[2,4] * x_Pred[6,4] + A_Sys[2,5] * x_Pred[6,5] + A_Sys[2,6] * x_Pred[6,6] + A_Sys[2,7] * x_Pred[6,7] + B_Sys[2,0] * u_Horiz[6,0] + B_Sys[2,1] * u_Horiz[6,1] + B_Sys[2,2] * u_Horiz[6,2] + B_Sys[2,3] * u_Horiz[6,3] + B_Sys[2,4] * u_Horiz[6,4] + B_Sys[2,5] * u_Horiz[6,5];
x_Pred[7,3] := A_Sys[3,0] * x_Pred[6,0] + A_Sys[3,1] * x_Pred[6,1] + A_Sys[3,2] * x_Pred[6,2] + A_Sys[3,3] * x_Pred[6,3] + A_Sys[3,4] * x_Pred[6,4] + A_Sys[3,5] * x_Pred[6,5] + A_Sys[3,6] * x_Pred[6,6] + A_Sys[3,7] * x_Pred[6,7] + B_Sys[3,0] * u_Horiz[6,0] + B_Sys[3,1] * u_Horiz[6,1] + B_Sys[3,2] * u_Horiz[6,2] + B_Sys[3,3] * u_Horiz[6,3] + B_Sys[3,4] * u_Horiz[6,4] + B_Sys[3,5] * u_Horiz[6,5];
x_Pred[7,4] := A_Sys[4,0] * x_Pred[6,0] + A_Sys[4,1] * x_Pred[6,1] + A_Sys[4,2] * x_Pred[6,2] + A_Sys[4,3] * x_Pred[6,3] + A_Sys[4,4] * x_Pred[6,4] + A_Sys[4,5] * x_Pred[6,5] + A_Sys[4,6] * x_Pred[6,6] + A_Sys[4,7] * x_Pred[6,7] + B_Sys[4,0] * u_Horiz[6,0] + B_Sys[4,1] * u_Horiz[6,1] + B_Sys[4,2] * u_Horiz[6,2] + B_Sys[4,3] * u_Horiz[6,3] + B_Sys[4,4] * u_Horiz[6,4] + B_Sys[4,5] * u_Horiz[6,5];
x_Pred[7,5] := A_Sys[5,0] * x_Pred[6,0] + A_Sys[5,1] * x_Pred[6,1] + A_Sys[5,2] * x_Pred[6,2] + A_Sys[5,3] * x_Pred[6,3] + A_Sys[5,4] * x_Pred[6,4] + A_Sys[5,5] * x_Pred[6,5] + A_Sys[5,6] * x_Pred[6,6] + A_Sys[5,7] * x_Pred[6,7] + B_Sys[5,0] * u_Horiz[6,0] + B_Sys[5,1] * u_Horiz[6,1] + B_Sys[5,2] * u_Horiz[6,2] + B_Sys[5,3] * u_Horiz[6,3] + B_Sys[5,4] * u_Horiz[6,4] + B_Sys[5,5] * u_Horiz[6,5];
x_Pred[7,6] := A_Sys[6,0] * x_Pred[6,0] + A_Sys[6,1] * x_Pred[6,1] + A_Sys[6,2] * x_Pred[6,2] + A_Sys[6,3] * x_Pred[6,3] + A_Sys[6,4] * x_Pred[6,4] + A_Sys[6,5] * x_Pred[6,5] + A_Sys[6,6] * x_Pred[6,6] + A_Sys[6,7] * x_Pred[6,7] + B_Sys[6,0] * u_Horiz[6,0] + B_Sys[6,1] * u_Horiz[6,1] + B_Sys[6,2] * u_Horiz[6,2] + B_Sys[6,3] * u_Horiz[6,3] + B_Sys[6,4] * u_Horiz[6,4] + B_Sys[6,5] * u_Horiz[6,5];
x_Pred[7,7] := A_Sys[7,0] * x_Pred[6,0] + A_Sys[7,1] * x_Pred[6,1] + A_Sys[7,2] * x_Pred[6,2] + A_Sys[7,3] * x_Pred[6,3] + A_Sys[7,4] * x_Pred[6,4] + A_Sys[7,5] * x_Pred[6,5] + A_Sys[7,6] * x_Pred[6,6] + A_Sys[7,7] * x_Pred[6,7] + B_Sys[7,0] * u_Horiz[6,0] + B_Sys[7,1] * u_Horiz[6,1] + B_Sys[7,2] * u_Horiz[6,2] + B_Sys[7,3] * u_Horiz[6,3] + B_Sys[7,4] * u_Horiz[6,4] + B_Sys[7,5] * u_Horiz[6,5];
arrMpcErr[6,0] := x_Pred[6,0] - x_Ref[0];
arrMpcErr[6,1] := x_Pred[6,1] - x_Ref[1];
arrMpcErr[6,2] := x_Pred[6,2] - x_Ref[2];
arrMpcErr[6,3] := x_Pred[6,3] - x_Ref[3];
arrMpcErr[6,4] := x_Pred[6,4] - x_Ref[4];
arrMpcErr[6,5] := x_Pred[6,5] - x_Ref[5];
arrMpcErr[6,6] := x_Pred[6,6] - x_Ref[6];
arrMpcErr[6,7] := x_Pred[6,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[6,0] * Q_MPC[0,0] * arrMpcErr[6,0] + arrMpcErr[6,1] * Q_MPC[1,1] * arrMpcErr[6,1] + arrMpcErr[6,2] * Q_MPC[2,2] * arrMpcErr[6,2] + arrMpcErr[6,3] * Q_MPC[3,3] * arrMpcErr[6,3] + arrMpcErr[6,4] * Q_MPC[4,4] * arrMpcErr[6,4] + arrMpcErr[6,5] * Q_MPC[5,5] * arrMpcErr[6,5] + arrMpcErr[6,6] * Q_MPC[6,6] * arrMpcErr[6,6] + arrMpcErr[6,7] * Q_MPC[7,7] * arrMpcErr[6,7] + 2.0 * arrMpcErr[6,5] * Q_MPC[5,6] * arrMpcErr[6,6] + u_Horiz[6,0] * R_MPC[0,0] * u_Horiz[6,0] + u_Horiz[6,1] * R_MPC[1,1] * u_Horiz[6,1] + u_Horiz[6,2] * R_MPC[2,2] * u_Horiz[6,2] + u_Horiz[6,3] * R_MPC[3,3] * u_Horiz[6,3] + u_Horiz[6,4] * R_MPC[4,4] * u_Horiz[6,4] + u_Horiz[6,5] * R_MPC[5,5] * u_Horiz[6,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Forward Prediction Step k=7 -> k=8 --- *)
x_Pred[8,0] := A_Sys[0,0] * x_Pred[7,0] + A_Sys[0,1] * x_Pred[7,1] + A_Sys[0,2] * x_Pred[7,2] + A_Sys[0,3] * x_Pred[7,3] + A_Sys[0,4] * x_Pred[7,4] + A_Sys[0,5] * x_Pred[7,5] + A_Sys[0,6] * x_Pred[7,6] + A_Sys[0,7] * x_Pred[7,7] + B_Sys[0,0] * u_Horiz[7,0] + B_Sys[0,1] * u_Horiz[7,1] + B_Sys[0,2] * u_Horiz[7,2] + B_Sys[0,3] * u_Horiz[7,3] + B_Sys[0,4] * u_Horiz[7,4] + B_Sys[0,5] * u_Horiz[7,5];
x_Pred[8,1] := A_Sys[1,0] * x_Pred[7,0] + A_Sys[1,1] * x_Pred[7,1] + A_Sys[1,2] * x_Pred[7,2] + A_Sys[1,3] * x_Pred[7,3] + A_Sys[1,4] * x_Pred[7,4] + A_Sys[1,5] * x_Pred[7,5] + A_Sys[1,6] * x_Pred[7,6] + A_Sys[1,7] * x_Pred[7,7] + B_Sys[1,0] * u_Horiz[7,0] + B_Sys[1,1] * u_Horiz[7,1] + B_Sys[1,2] * u_Horiz[7,2] + B_Sys[1,3] * u_Horiz[7,3] + B_Sys[1,4] * u_Horiz[7,4] + B_Sys[1,5] * u_Horiz[7,5];
x_Pred[8,2] := A_Sys[2,0] * x_Pred[7,0] + A_Sys[2,1] * x_Pred[7,1] + A_Sys[2,2] * x_Pred[7,2] + A_Sys[2,3] * x_Pred[7,3] + A_Sys[2,4] * x_Pred[7,4] + A_Sys[2,5] * x_Pred[7,5] + A_Sys[2,6] * x_Pred[7,6] + A_Sys[2,7] * x_Pred[7,7] + B_Sys[2,0] * u_Horiz[7,0] + B_Sys[2,1] * u_Horiz[7,1] + B_Sys[2,2] * u_Horiz[7,2] + B_Sys[2,3] * u_Horiz[7,3] + B_Sys[2,4] * u_Horiz[7,4] + B_Sys[2,5] * u_Horiz[7,5];
x_Pred[8,3] := A_Sys[3,0] * x_Pred[7,0] + A_Sys[3,1] * x_Pred[7,1] + A_Sys[3,2] * x_Pred[7,2] + A_Sys[3,3] * x_Pred[7,3] + A_Sys[3,4] * x_Pred[7,4] + A_Sys[3,5] * x_Pred[7,5] + A_Sys[3,6] * x_Pred[7,6] + A_Sys[3,7] * x_Pred[7,7] + B_Sys[3,0] * u_Horiz[7,0] + B_Sys[3,1] * u_Horiz[7,1] + B_Sys[3,2] * u_Horiz[7,2] + B_Sys[3,3] * u_Horiz[7,3] + B_Sys[3,4] * u_Horiz[7,4] + B_Sys[3,5] * u_Horiz[7,5];
x_Pred[8,4] := A_Sys[4,0] * x_Pred[7,0] + A_Sys[4,1] * x_Pred[7,1] + A_Sys[4,2] * x_Pred[7,2] + A_Sys[4,3] * x_Pred[7,3] + A_Sys[4,4] * x_Pred[7,4] + A_Sys[4,5] * x_Pred[7,5] + A_Sys[4,6] * x_Pred[7,6] + A_Sys[4,7] * x_Pred[7,7] + B_Sys[4,0] * u_Horiz[7,0] + B_Sys[4,1] * u_Horiz[7,1] + B_Sys[4,2] * u_Horiz[7,2] + B_Sys[4,3] * u_Horiz[7,3] + B_Sys[4,4] * u_Horiz[7,4] + B_Sys[4,5] * u_Horiz[7,5];
x_Pred[8,5] := A_Sys[5,0] * x_Pred[7,0] + A_Sys[5,1] * x_Pred[7,1] + A_Sys[5,2] * x_Pred[7,2] + A_Sys[5,3] * x_Pred[7,3] + A_Sys[5,4] * x_Pred[7,4] + A_Sys[5,5] * x_Pred[7,5] + A_Sys[5,6] * x_Pred[7,6] + A_Sys[5,7] * x_Pred[7,7] + B_Sys[5,0] * u_Horiz[7,0] + B_Sys[5,1] * u_Horiz[7,1] + B_Sys[5,2] * u_Horiz[7,2] + B_Sys[5,3] * u_Horiz[7,3] + B_Sys[5,4] * u_Horiz[7,4] + B_Sys[5,5] * u_Horiz[7,5];
x_Pred[8,6] := A_Sys[6,0] * x_Pred[7,0] + A_Sys[6,1] * x_Pred[7,1] + A_Sys[6,2] * x_Pred[7,2] + A_Sys[6,3] * x_Pred[7,3] + A_Sys[6,4] * x_Pred[7,4] + A_Sys[6,5] * x_Pred[7,5] + A_Sys[6,6] * x_Pred[7,6] + A_Sys[6,7] * x_Pred[7,7] + B_Sys[6,0] * u_Horiz[7,0] + B_Sys[6,1] * u_Horiz[7,1] + B_Sys[6,2] * u_Horiz[7,2] + B_Sys[6,3] * u_Horiz[7,3] + B_Sys[6,4] * u_Horiz[7,4] + B_Sys[6,5] * u_Horiz[7,5];
x_Pred[8,7] := A_Sys[7,0] * x_Pred[7,0] + A_Sys[7,1] * x_Pred[7,1] + A_Sys[7,2] * x_Pred[7,2] + A_Sys[7,3] * x_Pred[7,3] + A_Sys[7,4] * x_Pred[7,4] + A_Sys[7,5] * x_Pred[7,5] + A_Sys[7,6] * x_Pred[7,6] + A_Sys[7,7] * x_Pred[7,7] + B_Sys[7,0] * u_Horiz[7,0] + B_Sys[7,1] * u_Horiz[7,1] + B_Sys[7,2] * u_Horiz[7,2] + B_Sys[7,3] * u_Horiz[7,3] + B_Sys[7,4] * u_Horiz[7,4] + B_Sys[7,5] * u_Horiz[7,5];
arrMpcErr[7,0] := x_Pred[7,0] - x_Ref[0];
arrMpcErr[7,1] := x_Pred[7,1] - x_Ref[1];
arrMpcErr[7,2] := x_Pred[7,2] - x_Ref[2];
arrMpcErr[7,3] := x_Pred[7,3] - x_Ref[3];
arrMpcErr[7,4] := x_Pred[7,4] - x_Ref[4];
arrMpcErr[7,5] := x_Pred[7,5] - x_Ref[5];
arrMpcErr[7,6] := x_Pred[7,6] - x_Ref[6];
arrMpcErr[7,7] := x_Pred[7,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[7,0] * Q_MPC[0,0] * arrMpcErr[7,0] + arrMpcErr[7,1] * Q_MPC[1,1] * arrMpcErr[7,1] + arrMpcErr[7,2] * Q_MPC[2,2] * arrMpcErr[7,2] + arrMpcErr[7,3] * Q_MPC[3,3] * arrMpcErr[7,3] + arrMpcErr[7,4] * Q_MPC[4,4] * arrMpcErr[7,4] + arrMpcErr[7,5] * Q_MPC[5,5] * arrMpcErr[7,5] + arrMpcErr[7,6] * Q_MPC[6,6] * arrMpcErr[7,6] + arrMpcErr[7,7] * Q_MPC[7,7] * arrMpcErr[7,7] + 2.0 * arrMpcErr[7,5] * Q_MPC[5,6] * arrMpcErr[7,6] + u_Horiz[7,0] * R_MPC[0,0] * u_Horiz[7,0] + u_Horiz[7,1] * R_MPC[1,1] * u_Horiz[7,1] + u_Horiz[7,2] * R_MPC[2,2] * u_Horiz[7,2] + u_Horiz[7,3] * R_MPC[3,3] * u_Horiz[7,3] + u_Horiz[7,4] * R_MPC[4,4] * u_Horiz[7,4] + u_Horiz[7,5] * R_MPC[5,5] * u_Horiz[7,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 1 Terminal Riccati Cost Step k=8 --- *)
arrMpcErr[8,0] := x_Pred[8,0] - x_Ref[0];
arrMpcErr[8,1] := x_Pred[8,1] - x_Ref[1];
arrMpcErr[8,2] := x_Pred[8,2] - x_Ref[2];
arrMpcErr[8,3] := x_Pred[8,3] - x_Ref[3];
arrMpcErr[8,4] := x_Pred[8,4] - x_Ref[4];
arrMpcErr[8,5] := x_Pred[8,5] - x_Ref[5];
arrMpcErr[8,6] := x_Pred[8,6] - x_Ref[6];
arrMpcErr[8,7] := x_Pred[8,7] - x_Ref[7];
rMpcTermCost := arrMpcErr[8,0] * P_MPC[0,0] * arrMpcErr[8,0] + arrMpcErr[8,1] * P_MPC[1,1] * arrMpcErr[8,1] + arrMpcErr[8,2] * P_MPC[2,2] * arrMpcErr[8,2] + arrMpcErr[8,3] * P_MPC[3,3] * arrMpcErr[8,3] + arrMpcErr[8,4] * P_MPC[4,4] * arrMpcErr[8,4] + arrMpcErr[8,5] * P_MPC[5,5] * arrMpcErr[8,5] + arrMpcErr[8,6] * P_MPC[6,6] * arrMpcErr[8,6] + arrMpcErr[8,7] * P_MPC[7,7] * arrMpcErr[8,7] + 2.0 * arrMpcErr[8,5] * P_MPC[5,6] * arrMpcErr[8,6];
rMpcCostCurr := rMpcCostCurr + rMpcTermCost;

(* --- Pass 1 Backward Adjoint Costate & Gradient Evaluation --- *)
lambda_Costate[8,0] := P_MPC[0,0] * arrMpcErr[8,0] + P_MPC[0,1] * arrMpcErr[8,1] + P_MPC[0,2] * arrMpcErr[8,2] + P_MPC[0,3] * arrMpcErr[8,3] + P_MPC[0,4] * arrMpcErr[8,4] + P_MPC[0,5] * arrMpcErr[8,5] + P_MPC[0,6] * arrMpcErr[8,6] + P_MPC[0,7] * arrMpcErr[8,7];
lambda_Costate[8,1] := P_MPC[1,0] * arrMpcErr[8,0] + P_MPC[1,1] * arrMpcErr[8,1] + P_MPC[1,2] * arrMpcErr[8,2] + P_MPC[1,3] * arrMpcErr[8,3] + P_MPC[1,4] * arrMpcErr[8,4] + P_MPC[1,5] * arrMpcErr[8,5] + P_MPC[1,6] * arrMpcErr[8,6] + P_MPC[1,7] * arrMpcErr[8,7];
lambda_Costate[8,2] := P_MPC[2,0] * arrMpcErr[8,0] + P_MPC[2,1] * arrMpcErr[8,1] + P_MPC[2,2] * arrMpcErr[8,2] + P_MPC[2,3] * arrMpcErr[8,3] + P_MPC[2,4] * arrMpcErr[8,4] + P_MPC[2,5] * arrMpcErr[8,5] + P_MPC[2,6] * arrMpcErr[8,6] + P_MPC[2,7] * arrMpcErr[8,7];
lambda_Costate[8,3] := P_MPC[3,0] * arrMpcErr[8,0] + P_MPC[3,1] * arrMpcErr[8,1] + P_MPC[3,2] * arrMpcErr[8,2] + P_MPC[3,3] * arrMpcErr[8,3] + P_MPC[3,4] * arrMpcErr[8,4] + P_MPC[3,5] * arrMpcErr[8,5] + P_MPC[3,6] * arrMpcErr[8,6] + P_MPC[3,7] * arrMpcErr[8,7];
lambda_Costate[8,4] := P_MPC[4,0] * arrMpcErr[8,0] + P_MPC[4,1] * arrMpcErr[8,1] + P_MPC[4,2] * arrMpcErr[8,2] + P_MPC[4,3] * arrMpcErr[8,3] + P_MPC[4,4] * arrMpcErr[8,4] + P_MPC[4,5] * arrMpcErr[8,5] + P_MPC[4,6] * arrMpcErr[8,6] + P_MPC[4,7] * arrMpcErr[8,7];
lambda_Costate[8,5] := P_MPC[5,0] * arrMpcErr[8,0] + P_MPC[5,1] * arrMpcErr[8,1] + P_MPC[5,2] * arrMpcErr[8,2] + P_MPC[5,3] * arrMpcErr[8,3] + P_MPC[5,4] * arrMpcErr[8,4] + P_MPC[5,5] * arrMpcErr[8,5] + P_MPC[5,6] * arrMpcErr[8,6] + P_MPC[5,7] * arrMpcErr[8,7];
lambda_Costate[8,6] := P_MPC[6,0] * arrMpcErr[8,0] + P_MPC[6,1] * arrMpcErr[8,1] + P_MPC[6,2] * arrMpcErr[8,2] + P_MPC[6,3] * arrMpcErr[8,3] + P_MPC[6,4] * arrMpcErr[8,4] + P_MPC[6,5] * arrMpcErr[8,5] + P_MPC[6,6] * arrMpcErr[8,6] + P_MPC[6,7] * arrMpcErr[8,7];
lambda_Costate[8,7] := P_MPC[7,0] * arrMpcErr[8,0] + P_MPC[7,1] * arrMpcErr[8,1] + P_MPC[7,2] * arrMpcErr[8,2] + P_MPC[7,3] * arrMpcErr[8,3] + P_MPC[7,4] * arrMpcErr[8,4] + P_MPC[7,5] * arrMpcErr[8,5] + P_MPC[7,6] * arrMpcErr[8,6] + P_MPC[7,7] * arrMpcErr[8,7];

(* Pass 1 Backward Costate & Control Gradient at k=7 *)
lambda_Costate[7,0] := Q_MPC[0,0] * arrMpcErr[7,0] + Q_MPC[0,1] * arrMpcErr[7,1] + Q_MPC[0,2] * arrMpcErr[7,2] + Q_MPC[0,3] * arrMpcErr[7,3] + Q_MPC[0,4] * arrMpcErr[7,4] + Q_MPC[0,5] * arrMpcErr[7,5] + Q_MPC[0,6] * arrMpcErr[7,6] + Q_MPC[0,7] * arrMpcErr[7,7] + A_Sys[0,0] * lambda_Costate[8,0] + A_Sys[1,0] * lambda_Costate[8,1] + A_Sys[2,0] * lambda_Costate[8,2] + A_Sys[3,0] * lambda_Costate[8,3] + A_Sys[4,0] * lambda_Costate[8,4] + A_Sys[5,0] * lambda_Costate[8,5] + A_Sys[6,0] * lambda_Costate[8,6] + A_Sys[7,0] * lambda_Costate[8,7];
lambda_Costate[7,1] := Q_MPC[1,0] * arrMpcErr[7,0] + Q_MPC[1,1] * arrMpcErr[7,1] + Q_MPC[1,2] * arrMpcErr[7,2] + Q_MPC[1,3] * arrMpcErr[7,3] + Q_MPC[1,4] * arrMpcErr[7,4] + Q_MPC[1,5] * arrMpcErr[7,5] + Q_MPC[1,6] * arrMpcErr[7,6] + Q_MPC[1,7] * arrMpcErr[7,7] + A_Sys[0,1] * lambda_Costate[8,0] + A_Sys[1,1] * lambda_Costate[8,1] + A_Sys[2,1] * lambda_Costate[8,2] + A_Sys[3,1] * lambda_Costate[8,3] + A_Sys[4,1] * lambda_Costate[8,4] + A_Sys[5,1] * lambda_Costate[8,5] + A_Sys[6,1] * lambda_Costate[8,6] + A_Sys[7,1] * lambda_Costate[8,7];
lambda_Costate[7,2] := Q_MPC[2,0] * arrMpcErr[7,0] + Q_MPC[2,1] * arrMpcErr[7,1] + Q_MPC[2,2] * arrMpcErr[7,2] + Q_MPC[2,3] * arrMpcErr[7,3] + Q_MPC[2,4] * arrMpcErr[7,4] + Q_MPC[2,5] * arrMpcErr[7,5] + Q_MPC[2,6] * arrMpcErr[7,6] + Q_MPC[2,7] * arrMpcErr[7,7] + A_Sys[0,2] * lambda_Costate[8,0] + A_Sys[1,2] * lambda_Costate[8,1] + A_Sys[2,2] * lambda_Costate[8,2] + A_Sys[3,2] * lambda_Costate[8,3] + A_Sys[4,2] * lambda_Costate[8,4] + A_Sys[5,2] * lambda_Costate[8,5] + A_Sys[6,2] * lambda_Costate[8,6] + A_Sys[7,2] * lambda_Costate[8,7];
lambda_Costate[7,3] := Q_MPC[3,0] * arrMpcErr[7,0] + Q_MPC[3,1] * arrMpcErr[7,1] + Q_MPC[3,2] * arrMpcErr[7,2] + Q_MPC[3,3] * arrMpcErr[7,3] + Q_MPC[3,4] * arrMpcErr[7,4] + Q_MPC[3,5] * arrMpcErr[7,5] + Q_MPC[3,6] * arrMpcErr[7,6] + Q_MPC[3,7] * arrMpcErr[7,7] + A_Sys[0,3] * lambda_Costate[8,0] + A_Sys[1,3] * lambda_Costate[8,1] + A_Sys[2,3] * lambda_Costate[8,2] + A_Sys[3,3] * lambda_Costate[8,3] + A_Sys[4,3] * lambda_Costate[8,4] + A_Sys[5,3] * lambda_Costate[8,5] + A_Sys[6,3] * lambda_Costate[8,6] + A_Sys[7,3] * lambda_Costate[8,7];
lambda_Costate[7,4] := Q_MPC[4,0] * arrMpcErr[7,0] + Q_MPC[4,1] * arrMpcErr[7,1] + Q_MPC[4,2] * arrMpcErr[7,2] + Q_MPC[4,3] * arrMpcErr[7,3] + Q_MPC[4,4] * arrMpcErr[7,4] + Q_MPC[4,5] * arrMpcErr[7,5] + Q_MPC[4,6] * arrMpcErr[7,6] + Q_MPC[4,7] * arrMpcErr[7,7] + A_Sys[0,4] * lambda_Costate[8,0] + A_Sys[1,4] * lambda_Costate[8,1] + A_Sys[2,4] * lambda_Costate[8,2] + A_Sys[3,4] * lambda_Costate[8,3] + A_Sys[4,4] * lambda_Costate[8,4] + A_Sys[5,4] * lambda_Costate[8,5] + A_Sys[6,4] * lambda_Costate[8,6] + A_Sys[7,4] * lambda_Costate[8,7];
lambda_Costate[7,5] := Q_MPC[5,0] * arrMpcErr[7,0] + Q_MPC[5,1] * arrMpcErr[7,1] + Q_MPC[5,2] * arrMpcErr[7,2] + Q_MPC[5,3] * arrMpcErr[7,3] + Q_MPC[5,4] * arrMpcErr[7,4] + Q_MPC[5,5] * arrMpcErr[7,5] + Q_MPC[5,6] * arrMpcErr[7,6] + Q_MPC[5,7] * arrMpcErr[7,7] + A_Sys[0,5] * lambda_Costate[8,0] + A_Sys[1,5] * lambda_Costate[8,1] + A_Sys[2,5] * lambda_Costate[8,2] + A_Sys[3,5] * lambda_Costate[8,3] + A_Sys[4,5] * lambda_Costate[8,4] + A_Sys[5,5] * lambda_Costate[8,5] + A_Sys[6,5] * lambda_Costate[8,6] + A_Sys[7,5] * lambda_Costate[8,7];
lambda_Costate[7,6] := Q_MPC[6,0] * arrMpcErr[7,0] + Q_MPC[6,1] * arrMpcErr[7,1] + Q_MPC[6,2] * arrMpcErr[7,2] + Q_MPC[6,3] * arrMpcErr[7,3] + Q_MPC[6,4] * arrMpcErr[7,4] + Q_MPC[6,5] * arrMpcErr[7,5] + Q_MPC[6,6] * arrMpcErr[7,6] + Q_MPC[6,7] * arrMpcErr[7,7] + A_Sys[0,6] * lambda_Costate[8,0] + A_Sys[1,6] * lambda_Costate[8,1] + A_Sys[2,6] * lambda_Costate[8,2] + A_Sys[3,6] * lambda_Costate[8,3] + A_Sys[4,6] * lambda_Costate[8,4] + A_Sys[5,6] * lambda_Costate[8,5] + A_Sys[6,6] * lambda_Costate[8,6] + A_Sys[7,6] * lambda_Costate[8,7];
lambda_Costate[7,7] := Q_MPC[7,0] * arrMpcErr[7,0] + Q_MPC[7,1] * arrMpcErr[7,1] + Q_MPC[7,2] * arrMpcErr[7,2] + Q_MPC[7,3] * arrMpcErr[7,3] + Q_MPC[7,4] * arrMpcErr[7,4] + Q_MPC[7,5] * arrMpcErr[7,5] + Q_MPC[7,6] * arrMpcErr[7,6] + Q_MPC[7,7] * arrMpcErr[7,7] + A_Sys[0,7] * lambda_Costate[8,0] + A_Sys[1,7] * lambda_Costate[8,1] + A_Sys[2,7] * lambda_Costate[8,2] + A_Sys[3,7] * lambda_Costate[8,3] + A_Sys[4,7] * lambda_Costate[8,4] + A_Sys[5,7] * lambda_Costate[8,5] + A_Sys[6,7] * lambda_Costate[8,6] + A_Sys[7,7] * lambda_Costate[8,7];
u_Grad[7,0] := R_MPC[0,0] * u_Horiz[7,0] + B_Sys[0,0] * lambda_Costate[8,0] + B_Sys[1,0] * lambda_Costate[8,1] + B_Sys[2,0] * lambda_Costate[8,2] + B_Sys[3,0] * lambda_Costate[8,3] + B_Sys[4,0] * lambda_Costate[8,4] + B_Sys[5,0] * lambda_Costate[8,5] + B_Sys[6,0] * lambda_Costate[8,6] + B_Sys[7,0] * lambda_Costate[8,7];
u_Grad[7,1] := R_MPC[1,1] * u_Horiz[7,1] + B_Sys[0,1] * lambda_Costate[8,0] + B_Sys[1,1] * lambda_Costate[8,1] + B_Sys[2,1] * lambda_Costate[8,2] + B_Sys[3,1] * lambda_Costate[8,3] + B_Sys[4,1] * lambda_Costate[8,4] + B_Sys[5,1] * lambda_Costate[8,5] + B_Sys[6,1] * lambda_Costate[8,6] + B_Sys[7,1] * lambda_Costate[8,7];
u_Grad[7,2] := R_MPC[2,2] * u_Horiz[7,2] + B_Sys[0,2] * lambda_Costate[8,0] + B_Sys[1,2] * lambda_Costate[8,1] + B_Sys[2,2] * lambda_Costate[8,2] + B_Sys[3,2] * lambda_Costate[8,3] + B_Sys[4,2] * lambda_Costate[8,4] + B_Sys[5,2] * lambda_Costate[8,5] + B_Sys[6,2] * lambda_Costate[8,6] + B_Sys[7,2] * lambda_Costate[8,7];
u_Grad[7,3] := R_MPC[3,3] * u_Horiz[7,3] + B_Sys[0,3] * lambda_Costate[8,0] + B_Sys[1,3] * lambda_Costate[8,1] + B_Sys[2,3] * lambda_Costate[8,2] + B_Sys[3,3] * lambda_Costate[8,3] + B_Sys[4,3] * lambda_Costate[8,4] + B_Sys[5,3] * lambda_Costate[8,5] + B_Sys[6,3] * lambda_Costate[8,6] + B_Sys[7,3] * lambda_Costate[8,7];
u_Grad[7,4] := R_MPC[4,4] * u_Horiz[7,4] + B_Sys[0,4] * lambda_Costate[8,0] + B_Sys[1,4] * lambda_Costate[8,1] + B_Sys[2,4] * lambda_Costate[8,2] + B_Sys[3,4] * lambda_Costate[8,3] + B_Sys[4,4] * lambda_Costate[8,4] + B_Sys[5,4] * lambda_Costate[8,5] + B_Sys[6,4] * lambda_Costate[8,6] + B_Sys[7,4] * lambda_Costate[8,7];
u_Grad[7,5] := R_MPC[5,5] * u_Horiz[7,5] + B_Sys[0,5] * lambda_Costate[8,0] + B_Sys[1,5] * lambda_Costate[8,1] + B_Sys[2,5] * lambda_Costate[8,2] + B_Sys[3,5] * lambda_Costate[8,3] + B_Sys[4,5] * lambda_Costate[8,4] + B_Sys[5,5] * lambda_Costate[8,5] + B_Sys[6,5] * lambda_Costate[8,6] + B_Sys[7,5] * lambda_Costate[8,7];

(* Pass 1 Backward Costate & Control Gradient at k=6 *)
lambda_Costate[6,0] := Q_MPC[0,0] * arrMpcErr[6,0] + Q_MPC[0,1] * arrMpcErr[6,1] + Q_MPC[0,2] * arrMpcErr[6,2] + Q_MPC[0,3] * arrMpcErr[6,3] + Q_MPC[0,4] * arrMpcErr[6,4] + Q_MPC[0,5] * arrMpcErr[6,5] + Q_MPC[0,6] * arrMpcErr[6,6] + Q_MPC[0,7] * arrMpcErr[6,7] + A_Sys[0,0] * lambda_Costate[7,0] + A_Sys[1,0] * lambda_Costate[7,1] + A_Sys[2,0] * lambda_Costate[7,2] + A_Sys[3,0] * lambda_Costate[7,3] + A_Sys[4,0] * lambda_Costate[7,4] + A_Sys[5,0] * lambda_Costate[7,5] + A_Sys[6,0] * lambda_Costate[7,6] + A_Sys[7,0] * lambda_Costate[7,7];
lambda_Costate[6,1] := Q_MPC[1,0] * arrMpcErr[6,0] + Q_MPC[1,1] * arrMpcErr[6,1] + Q_MPC[1,2] * arrMpcErr[6,2] + Q_MPC[1,3] * arrMpcErr[6,3] + Q_MPC[1,4] * arrMpcErr[6,4] + Q_MPC[1,5] * arrMpcErr[6,5] + Q_MPC[1,6] * arrMpcErr[6,6] + Q_MPC[1,7] * arrMpcErr[6,7] + A_Sys[0,1] * lambda_Costate[7,0] + A_Sys[1,1] * lambda_Costate[7,1] + A_Sys[2,1] * lambda_Costate[7,2] + A_Sys[3,1] * lambda_Costate[7,3] + A_Sys[4,1] * lambda_Costate[7,4] + A_Sys[5,1] * lambda_Costate[7,5] + A_Sys[6,1] * lambda_Costate[7,6] + A_Sys[7,1] * lambda_Costate[7,7];
lambda_Costate[6,2] := Q_MPC[2,0] * arrMpcErr[6,0] + Q_MPC[2,1] * arrMpcErr[6,1] + Q_MPC[2,2] * arrMpcErr[6,2] + Q_MPC[2,3] * arrMpcErr[6,3] + Q_MPC[2,4] * arrMpcErr[6,4] + Q_MPC[2,5] * arrMpcErr[6,5] + Q_MPC[2,6] * arrMpcErr[6,6] + Q_MPC[2,7] * arrMpcErr[6,7] + A_Sys[0,2] * lambda_Costate[7,0] + A_Sys[1,2] * lambda_Costate[7,1] + A_Sys[2,2] * lambda_Costate[7,2] + A_Sys[3,2] * lambda_Costate[7,3] + A_Sys[4,2] * lambda_Costate[7,4] + A_Sys[5,2] * lambda_Costate[7,5] + A_Sys[6,2] * lambda_Costate[7,6] + A_Sys[7,2] * lambda_Costate[7,7];
lambda_Costate[6,3] := Q_MPC[3,0] * arrMpcErr[6,0] + Q_MPC[3,1] * arrMpcErr[6,1] + Q_MPC[3,2] * arrMpcErr[6,2] + Q_MPC[3,3] * arrMpcErr[6,3] + Q_MPC[3,4] * arrMpcErr[6,4] + Q_MPC[3,5] * arrMpcErr[6,5] + Q_MPC[3,6] * arrMpcErr[6,6] + Q_MPC[3,7] * arrMpcErr[6,7] + A_Sys[0,3] * lambda_Costate[7,0] + A_Sys[1,3] * lambda_Costate[7,1] + A_Sys[2,3] * lambda_Costate[7,2] + A_Sys[3,3] * lambda_Costate[7,3] + A_Sys[4,3] * lambda_Costate[7,4] + A_Sys[5,3] * lambda_Costate[7,5] + A_Sys[6,3] * lambda_Costate[7,6] + A_Sys[7,3] * lambda_Costate[7,7];
lambda_Costate[6,4] := Q_MPC[4,0] * arrMpcErr[6,0] + Q_MPC[4,1] * arrMpcErr[6,1] + Q_MPC[4,2] * arrMpcErr[6,2] + Q_MPC[4,3] * arrMpcErr[6,3] + Q_MPC[4,4] * arrMpcErr[6,4] + Q_MPC[4,5] * arrMpcErr[6,5] + Q_MPC[4,6] * arrMpcErr[6,6] + Q_MPC[4,7] * arrMpcErr[6,7] + A_Sys[0,4] * lambda_Costate[7,0] + A_Sys[1,4] * lambda_Costate[7,1] + A_Sys[2,4] * lambda_Costate[7,2] + A_Sys[3,4] * lambda_Costate[7,3] + A_Sys[4,4] * lambda_Costate[7,4] + A_Sys[5,4] * lambda_Costate[7,5] + A_Sys[6,4] * lambda_Costate[7,6] + A_Sys[7,4] * lambda_Costate[7,7];
lambda_Costate[6,5] := Q_MPC[5,0] * arrMpcErr[6,0] + Q_MPC[5,1] * arrMpcErr[6,1] + Q_MPC[5,2] * arrMpcErr[6,2] + Q_MPC[5,3] * arrMpcErr[6,3] + Q_MPC[5,4] * arrMpcErr[6,4] + Q_MPC[5,5] * arrMpcErr[6,5] + Q_MPC[5,6] * arrMpcErr[6,6] + Q_MPC[5,7] * arrMpcErr[6,7] + A_Sys[0,5] * lambda_Costate[7,0] + A_Sys[1,5] * lambda_Costate[7,1] + A_Sys[2,5] * lambda_Costate[7,2] + A_Sys[3,5] * lambda_Costate[7,3] + A_Sys[4,5] * lambda_Costate[7,4] + A_Sys[5,5] * lambda_Costate[7,5] + A_Sys[6,5] * lambda_Costate[7,6] + A_Sys[7,5] * lambda_Costate[7,7];
lambda_Costate[6,6] := Q_MPC[6,0] * arrMpcErr[6,0] + Q_MPC[6,1] * arrMpcErr[6,1] + Q_MPC[6,2] * arrMpcErr[6,2] + Q_MPC[6,3] * arrMpcErr[6,3] + Q_MPC[6,4] * arrMpcErr[6,4] + Q_MPC[6,5] * arrMpcErr[6,5] + Q_MPC[6,6] * arrMpcErr[6,6] + Q_MPC[6,7] * arrMpcErr[6,7] + A_Sys[0,6] * lambda_Costate[7,0] + A_Sys[1,6] * lambda_Costate[7,1] + A_Sys[2,6] * lambda_Costate[7,2] + A_Sys[3,6] * lambda_Costate[7,3] + A_Sys[4,6] * lambda_Costate[7,4] + A_Sys[5,6] * lambda_Costate[7,5] + A_Sys[6,6] * lambda_Costate[7,6] + A_Sys[7,6] * lambda_Costate[7,7];
lambda_Costate[6,7] := Q_MPC[7,0] * arrMpcErr[6,0] + Q_MPC[7,1] * arrMpcErr[6,1] + Q_MPC[7,2] * arrMpcErr[6,2] + Q_MPC[7,3] * arrMpcErr[6,3] + Q_MPC[7,4] * arrMpcErr[6,4] + Q_MPC[7,5] * arrMpcErr[6,5] + Q_MPC[7,6] * arrMpcErr[6,6] + Q_MPC[7,7] * arrMpcErr[6,7] + A_Sys[0,7] * lambda_Costate[7,0] + A_Sys[1,7] * lambda_Costate[7,1] + A_Sys[2,7] * lambda_Costate[7,2] + A_Sys[3,7] * lambda_Costate[7,3] + A_Sys[4,7] * lambda_Costate[7,4] + A_Sys[5,7] * lambda_Costate[7,5] + A_Sys[6,7] * lambda_Costate[7,6] + A_Sys[7,7] * lambda_Costate[7,7];
u_Grad[6,0] := R_MPC[0,0] * u_Horiz[6,0] + B_Sys[0,0] * lambda_Costate[7,0] + B_Sys[1,0] * lambda_Costate[7,1] + B_Sys[2,0] * lambda_Costate[7,2] + B_Sys[3,0] * lambda_Costate[7,3] + B_Sys[4,0] * lambda_Costate[7,4] + B_Sys[5,0] * lambda_Costate[7,5] + B_Sys[6,0] * lambda_Costate[7,6] + B_Sys[7,0] * lambda_Costate[7,7];
u_Grad[6,1] := R_MPC[1,1] * u_Horiz[6,1] + B_Sys[0,1] * lambda_Costate[7,0] + B_Sys[1,1] * lambda_Costate[7,1] + B_Sys[2,1] * lambda_Costate[7,2] + B_Sys[3,1] * lambda_Costate[7,3] + B_Sys[4,1] * lambda_Costate[7,4] + B_Sys[5,1] * lambda_Costate[7,5] + B_Sys[6,1] * lambda_Costate[7,6] + B_Sys[7,1] * lambda_Costate[7,7];
u_Grad[6,2] := R_MPC[2,2] * u_Horiz[6,2] + B_Sys[0,2] * lambda_Costate[7,0] + B_Sys[1,2] * lambda_Costate[7,1] + B_Sys[2,2] * lambda_Costate[7,2] + B_Sys[3,2] * lambda_Costate[7,3] + B_Sys[4,2] * lambda_Costate[7,4] + B_Sys[5,2] * lambda_Costate[7,5] + B_Sys[6,2] * lambda_Costate[7,6] + B_Sys[7,2] * lambda_Costate[7,7];
u_Grad[6,3] := R_MPC[3,3] * u_Horiz[6,3] + B_Sys[0,3] * lambda_Costate[7,0] + B_Sys[1,3] * lambda_Costate[7,1] + B_Sys[2,3] * lambda_Costate[7,2] + B_Sys[3,3] * lambda_Costate[7,3] + B_Sys[4,3] * lambda_Costate[7,4] + B_Sys[5,3] * lambda_Costate[7,5] + B_Sys[6,3] * lambda_Costate[7,6] + B_Sys[7,3] * lambda_Costate[7,7];
u_Grad[6,4] := R_MPC[4,4] * u_Horiz[6,4] + B_Sys[0,4] * lambda_Costate[7,0] + B_Sys[1,4] * lambda_Costate[7,1] + B_Sys[2,4] * lambda_Costate[7,2] + B_Sys[3,4] * lambda_Costate[7,3] + B_Sys[4,4] * lambda_Costate[7,4] + B_Sys[5,4] * lambda_Costate[7,5] + B_Sys[6,4] * lambda_Costate[7,6] + B_Sys[7,4] * lambda_Costate[7,7];
u_Grad[6,5] := R_MPC[5,5] * u_Horiz[6,5] + B_Sys[0,5] * lambda_Costate[7,0] + B_Sys[1,5] * lambda_Costate[7,1] + B_Sys[2,5] * lambda_Costate[7,2] + B_Sys[3,5] * lambda_Costate[7,3] + B_Sys[4,5] * lambda_Costate[7,4] + B_Sys[5,5] * lambda_Costate[7,5] + B_Sys[6,5] * lambda_Costate[7,6] + B_Sys[7,5] * lambda_Costate[7,7];

(* Pass 1 Backward Costate & Control Gradient at k=5 *)
lambda_Costate[5,0] := Q_MPC[0,0] * arrMpcErr[5,0] + Q_MPC[0,1] * arrMpcErr[5,1] + Q_MPC[0,2] * arrMpcErr[5,2] + Q_MPC[0,3] * arrMpcErr[5,3] + Q_MPC[0,4] * arrMpcErr[5,4] + Q_MPC[0,5] * arrMpcErr[5,5] + Q_MPC[0,6] * arrMpcErr[5,6] + Q_MPC[0,7] * arrMpcErr[5,7] + A_Sys[0,0] * lambda_Costate[6,0] + A_Sys[1,0] * lambda_Costate[6,1] + A_Sys[2,0] * lambda_Costate[6,2] + A_Sys[3,0] * lambda_Costate[6,3] + A_Sys[4,0] * lambda_Costate[6,4] + A_Sys[5,0] * lambda_Costate[6,5] + A_Sys[6,0] * lambda_Costate[6,6] + A_Sys[7,0] * lambda_Costate[6,7];
lambda_Costate[5,1] := Q_MPC[1,0] * arrMpcErr[5,0] + Q_MPC[1,1] * arrMpcErr[5,1] + Q_MPC[1,2] * arrMpcErr[5,2] + Q_MPC[1,3] * arrMpcErr[5,3] + Q_MPC[1,4] * arrMpcErr[5,4] + Q_MPC[1,5] * arrMpcErr[5,5] + Q_MPC[1,6] * arrMpcErr[5,6] + Q_MPC[1,7] * arrMpcErr[5,7] + A_Sys[0,1] * lambda_Costate[6,0] + A_Sys[1,1] * lambda_Costate[6,1] + A_Sys[2,1] * lambda_Costate[6,2] + A_Sys[3,1] * lambda_Costate[6,3] + A_Sys[4,1] * lambda_Costate[6,4] + A_Sys[5,1] * lambda_Costate[6,5] + A_Sys[6,1] * lambda_Costate[6,6] + A_Sys[7,1] * lambda_Costate[6,7];
lambda_Costate[5,2] := Q_MPC[2,0] * arrMpcErr[5,0] + Q_MPC[2,1] * arrMpcErr[5,1] + Q_MPC[2,2] * arrMpcErr[5,2] + Q_MPC[2,3] * arrMpcErr[5,3] + Q_MPC[2,4] * arrMpcErr[5,4] + Q_MPC[2,5] * arrMpcErr[5,5] + Q_MPC[2,6] * arrMpcErr[5,6] + Q_MPC[2,7] * arrMpcErr[5,7] + A_Sys[0,2] * lambda_Costate[6,0] + A_Sys[1,2] * lambda_Costate[6,1] + A_Sys[2,2] * lambda_Costate[6,2] + A_Sys[3,2] * lambda_Costate[6,3] + A_Sys[4,2] * lambda_Costate[6,4] + A_Sys[5,2] * lambda_Costate[6,5] + A_Sys[6,2] * lambda_Costate[6,6] + A_Sys[7,2] * lambda_Costate[6,7];
lambda_Costate[5,3] := Q_MPC[3,0] * arrMpcErr[5,0] + Q_MPC[3,1] * arrMpcErr[5,1] + Q_MPC[3,2] * arrMpcErr[5,2] + Q_MPC[3,3] * arrMpcErr[5,3] + Q_MPC[3,4] * arrMpcErr[5,4] + Q_MPC[3,5] * arrMpcErr[5,5] + Q_MPC[3,6] * arrMpcErr[5,6] + Q_MPC[3,7] * arrMpcErr[5,7] + A_Sys[0,3] * lambda_Costate[6,0] + A_Sys[1,3] * lambda_Costate[6,1] + A_Sys[2,3] * lambda_Costate[6,2] + A_Sys[3,3] * lambda_Costate[6,3] + A_Sys[4,3] * lambda_Costate[6,4] + A_Sys[5,3] * lambda_Costate[6,5] + A_Sys[6,3] * lambda_Costate[6,6] + A_Sys[7,3] * lambda_Costate[6,7];
lambda_Costate[5,4] := Q_MPC[4,0] * arrMpcErr[5,0] + Q_MPC[4,1] * arrMpcErr[5,1] + Q_MPC[4,2] * arrMpcErr[5,2] + Q_MPC[4,3] * arrMpcErr[5,3] + Q_MPC[4,4] * arrMpcErr[5,4] + Q_MPC[4,5] * arrMpcErr[5,5] + Q_MPC[4,6] * arrMpcErr[5,6] + Q_MPC[4,7] * arrMpcErr[5,7] + A_Sys[0,4] * lambda_Costate[6,0] + A_Sys[1,4] * lambda_Costate[6,1] + A_Sys[2,4] * lambda_Costate[6,2] + A_Sys[3,4] * lambda_Costate[6,3] + A_Sys[4,4] * lambda_Costate[6,4] + A_Sys[5,4] * lambda_Costate[6,5] + A_Sys[6,4] * lambda_Costate[6,6] + A_Sys[7,4] * lambda_Costate[6,7];
lambda_Costate[5,5] := Q_MPC[5,0] * arrMpcErr[5,0] + Q_MPC[5,1] * arrMpcErr[5,1] + Q_MPC[5,2] * arrMpcErr[5,2] + Q_MPC[5,3] * arrMpcErr[5,3] + Q_MPC[5,4] * arrMpcErr[5,4] + Q_MPC[5,5] * arrMpcErr[5,5] + Q_MPC[5,6] * arrMpcErr[5,6] + Q_MPC[5,7] * arrMpcErr[5,7] + A_Sys[0,5] * lambda_Costate[6,0] + A_Sys[1,5] * lambda_Costate[6,1] + A_Sys[2,5] * lambda_Costate[6,2] + A_Sys[3,5] * lambda_Costate[6,3] + A_Sys[4,5] * lambda_Costate[6,4] + A_Sys[5,5] * lambda_Costate[6,5] + A_Sys[6,5] * lambda_Costate[6,6] + A_Sys[7,5] * lambda_Costate[6,7];
lambda_Costate[5,6] := Q_MPC[6,0] * arrMpcErr[5,0] + Q_MPC[6,1] * arrMpcErr[5,1] + Q_MPC[6,2] * arrMpcErr[5,2] + Q_MPC[6,3] * arrMpcErr[5,3] + Q_MPC[6,4] * arrMpcErr[5,4] + Q_MPC[6,5] * arrMpcErr[5,5] + Q_MPC[6,6] * arrMpcErr[5,6] + Q_MPC[6,7] * arrMpcErr[5,7] + A_Sys[0,6] * lambda_Costate[6,0] + A_Sys[1,6] * lambda_Costate[6,1] + A_Sys[2,6] * lambda_Costate[6,2] + A_Sys[3,6] * lambda_Costate[6,3] + A_Sys[4,6] * lambda_Costate[6,4] + A_Sys[5,6] * lambda_Costate[6,5] + A_Sys[6,6] * lambda_Costate[6,6] + A_Sys[7,6] * lambda_Costate[6,7];
lambda_Costate[5,7] := Q_MPC[7,0] * arrMpcErr[5,0] + Q_MPC[7,1] * arrMpcErr[5,1] + Q_MPC[7,2] * arrMpcErr[5,2] + Q_MPC[7,3] * arrMpcErr[5,3] + Q_MPC[7,4] * arrMpcErr[5,4] + Q_MPC[7,5] * arrMpcErr[5,5] + Q_MPC[7,6] * arrMpcErr[5,6] + Q_MPC[7,7] * arrMpcErr[5,7] + A_Sys[0,7] * lambda_Costate[6,0] + A_Sys[1,7] * lambda_Costate[6,1] + A_Sys[2,7] * lambda_Costate[6,2] + A_Sys[3,7] * lambda_Costate[6,3] + A_Sys[4,7] * lambda_Costate[6,4] + A_Sys[5,7] * lambda_Costate[6,5] + A_Sys[6,7] * lambda_Costate[6,6] + A_Sys[7,7] * lambda_Costate[6,7];
u_Grad[5,0] := R_MPC[0,0] * u_Horiz[5,0] + B_Sys[0,0] * lambda_Costate[6,0] + B_Sys[1,0] * lambda_Costate[6,1] + B_Sys[2,0] * lambda_Costate[6,2] + B_Sys[3,0] * lambda_Costate[6,3] + B_Sys[4,0] * lambda_Costate[6,4] + B_Sys[5,0] * lambda_Costate[6,5] + B_Sys[6,0] * lambda_Costate[6,6] + B_Sys[7,0] * lambda_Costate[6,7];
u_Grad[5,1] := R_MPC[1,1] * u_Horiz[5,1] + B_Sys[0,1] * lambda_Costate[6,0] + B_Sys[1,1] * lambda_Costate[6,1] + B_Sys[2,1] * lambda_Costate[6,2] + B_Sys[3,1] * lambda_Costate[6,3] + B_Sys[4,1] * lambda_Costate[6,4] + B_Sys[5,1] * lambda_Costate[6,5] + B_Sys[6,1] * lambda_Costate[6,6] + B_Sys[7,1] * lambda_Costate[6,7];
u_Grad[5,2] := R_MPC[2,2] * u_Horiz[5,2] + B_Sys[0,2] * lambda_Costate[6,0] + B_Sys[1,2] * lambda_Costate[6,1] + B_Sys[2,2] * lambda_Costate[6,2] + B_Sys[3,2] * lambda_Costate[6,3] + B_Sys[4,2] * lambda_Costate[6,4] + B_Sys[5,2] * lambda_Costate[6,5] + B_Sys[6,2] * lambda_Costate[6,6] + B_Sys[7,2] * lambda_Costate[6,7];
u_Grad[5,3] := R_MPC[3,3] * u_Horiz[5,3] + B_Sys[0,3] * lambda_Costate[6,0] + B_Sys[1,3] * lambda_Costate[6,1] + B_Sys[2,3] * lambda_Costate[6,2] + B_Sys[3,3] * lambda_Costate[6,3] + B_Sys[4,3] * lambda_Costate[6,4] + B_Sys[5,3] * lambda_Costate[6,5] + B_Sys[6,3] * lambda_Costate[6,6] + B_Sys[7,3] * lambda_Costate[6,7];
u_Grad[5,4] := R_MPC[4,4] * u_Horiz[5,4] + B_Sys[0,4] * lambda_Costate[6,0] + B_Sys[1,4] * lambda_Costate[6,1] + B_Sys[2,4] * lambda_Costate[6,2] + B_Sys[3,4] * lambda_Costate[6,3] + B_Sys[4,4] * lambda_Costate[6,4] + B_Sys[5,4] * lambda_Costate[6,5] + B_Sys[6,4] * lambda_Costate[6,6] + B_Sys[7,4] * lambda_Costate[6,7];
u_Grad[5,5] := R_MPC[5,5] * u_Horiz[5,5] + B_Sys[0,5] * lambda_Costate[6,0] + B_Sys[1,5] * lambda_Costate[6,1] + B_Sys[2,5] * lambda_Costate[6,2] + B_Sys[3,5] * lambda_Costate[6,3] + B_Sys[4,5] * lambda_Costate[6,4] + B_Sys[5,5] * lambda_Costate[6,5] + B_Sys[6,5] * lambda_Costate[6,6] + B_Sys[7,5] * lambda_Costate[6,7];

(* Pass 1 Backward Costate & Control Gradient at k=4 *)
lambda_Costate[4,0] := Q_MPC[0,0] * arrMpcErr[4,0] + Q_MPC[0,1] * arrMpcErr[4,1] + Q_MPC[0,2] * arrMpcErr[4,2] + Q_MPC[0,3] * arrMpcErr[4,3] + Q_MPC[0,4] * arrMpcErr[4,4] + Q_MPC[0,5] * arrMpcErr[4,5] + Q_MPC[0,6] * arrMpcErr[4,6] + Q_MPC[0,7] * arrMpcErr[4,7] + A_Sys[0,0] * lambda_Costate[5,0] + A_Sys[1,0] * lambda_Costate[5,1] + A_Sys[2,0] * lambda_Costate[5,2] + A_Sys[3,0] * lambda_Costate[5,3] + A_Sys[4,0] * lambda_Costate[5,4] + A_Sys[5,0] * lambda_Costate[5,5] + A_Sys[6,0] * lambda_Costate[5,6] + A_Sys[7,0] * lambda_Costate[5,7];
lambda_Costate[4,1] := Q_MPC[1,0] * arrMpcErr[4,0] + Q_MPC[1,1] * arrMpcErr[4,1] + Q_MPC[1,2] * arrMpcErr[4,2] + Q_MPC[1,3] * arrMpcErr[4,3] + Q_MPC[1,4] * arrMpcErr[4,4] + Q_MPC[1,5] * arrMpcErr[4,5] + Q_MPC[1,6] * arrMpcErr[4,6] + Q_MPC[1,7] * arrMpcErr[4,7] + A_Sys[0,1] * lambda_Costate[5,0] + A_Sys[1,1] * lambda_Costate[5,1] + A_Sys[2,1] * lambda_Costate[5,2] + A_Sys[3,1] * lambda_Costate[5,3] + A_Sys[4,1] * lambda_Costate[5,4] + A_Sys[5,1] * lambda_Costate[5,5] + A_Sys[6,1] * lambda_Costate[5,6] + A_Sys[7,1] * lambda_Costate[5,7];
lambda_Costate[4,2] := Q_MPC[2,0] * arrMpcErr[4,0] + Q_MPC[2,1] * arrMpcErr[4,1] + Q_MPC[2,2] * arrMpcErr[4,2] + Q_MPC[2,3] * arrMpcErr[4,3] + Q_MPC[2,4] * arrMpcErr[4,4] + Q_MPC[2,5] * arrMpcErr[4,5] + Q_MPC[2,6] * arrMpcErr[4,6] + Q_MPC[2,7] * arrMpcErr[4,7] + A_Sys[0,2] * lambda_Costate[5,0] + A_Sys[1,2] * lambda_Costate[5,1] + A_Sys[2,2] * lambda_Costate[5,2] + A_Sys[3,2] * lambda_Costate[5,3] + A_Sys[4,2] * lambda_Costate[5,4] + A_Sys[5,2] * lambda_Costate[5,5] + A_Sys[6,2] * lambda_Costate[5,6] + A_Sys[7,2] * lambda_Costate[5,7];
lambda_Costate[4,3] := Q_MPC[3,0] * arrMpcErr[4,0] + Q_MPC[3,1] * arrMpcErr[4,1] + Q_MPC[3,2] * arrMpcErr[4,2] + Q_MPC[3,3] * arrMpcErr[4,3] + Q_MPC[3,4] * arrMpcErr[4,4] + Q_MPC[3,5] * arrMpcErr[4,5] + Q_MPC[3,6] * arrMpcErr[4,6] + Q_MPC[3,7] * arrMpcErr[4,7] + A_Sys[0,3] * lambda_Costate[5,0] + A_Sys[1,3] * lambda_Costate[5,1] + A_Sys[2,3] * lambda_Costate[5,2] + A_Sys[3,3] * lambda_Costate[5,3] + A_Sys[4,3] * lambda_Costate[5,4] + A_Sys[5,3] * lambda_Costate[5,5] + A_Sys[6,3] * lambda_Costate[5,6] + A_Sys[7,3] * lambda_Costate[5,7];
lambda_Costate[4,4] := Q_MPC[4,0] * arrMpcErr[4,0] + Q_MPC[4,1] * arrMpcErr[4,1] + Q_MPC[4,2] * arrMpcErr[4,2] + Q_MPC[4,3] * arrMpcErr[4,3] + Q_MPC[4,4] * arrMpcErr[4,4] + Q_MPC[4,5] * arrMpcErr[4,5] + Q_MPC[4,6] * arrMpcErr[4,6] + Q_MPC[4,7] * arrMpcErr[4,7] + A_Sys[0,4] * lambda_Costate[5,0] + A_Sys[1,4] * lambda_Costate[5,1] + A_Sys[2,4] * lambda_Costate[5,2] + A_Sys[3,4] * lambda_Costate[5,3] + A_Sys[4,4] * lambda_Costate[5,4] + A_Sys[5,4] * lambda_Costate[5,5] + A_Sys[6,4] * lambda_Costate[5,6] + A_Sys[7,4] * lambda_Costate[5,7];
lambda_Costate[4,5] := Q_MPC[5,0] * arrMpcErr[4,0] + Q_MPC[5,1] * arrMpcErr[4,1] + Q_MPC[5,2] * arrMpcErr[4,2] + Q_MPC[5,3] * arrMpcErr[4,3] + Q_MPC[5,4] * arrMpcErr[4,4] + Q_MPC[5,5] * arrMpcErr[4,5] + Q_MPC[5,6] * arrMpcErr[4,6] + Q_MPC[5,7] * arrMpcErr[4,7] + A_Sys[0,5] * lambda_Costate[5,0] + A_Sys[1,5] * lambda_Costate[5,1] + A_Sys[2,5] * lambda_Costate[5,2] + A_Sys[3,5] * lambda_Costate[5,3] + A_Sys[4,5] * lambda_Costate[5,4] + A_Sys[5,5] * lambda_Costate[5,5] + A_Sys[6,5] * lambda_Costate[5,6] + A_Sys[7,5] * lambda_Costate[5,7];
lambda_Costate[4,6] := Q_MPC[6,0] * arrMpcErr[4,0] + Q_MPC[6,1] * arrMpcErr[4,1] + Q_MPC[6,2] * arrMpcErr[4,2] + Q_MPC[6,3] * arrMpcErr[4,3] + Q_MPC[6,4] * arrMpcErr[4,4] + Q_MPC[6,5] * arrMpcErr[4,5] + Q_MPC[6,6] * arrMpcErr[4,6] + Q_MPC[6,7] * arrMpcErr[4,7] + A_Sys[0,6] * lambda_Costate[5,0] + A_Sys[1,6] * lambda_Costate[5,1] + A_Sys[2,6] * lambda_Costate[5,2] + A_Sys[3,6] * lambda_Costate[5,3] + A_Sys[4,6] * lambda_Costate[5,4] + A_Sys[5,6] * lambda_Costate[5,5] + A_Sys[6,6] * lambda_Costate[5,6] + A_Sys[7,6] * lambda_Costate[5,7];
lambda_Costate[4,7] := Q_MPC[7,0] * arrMpcErr[4,0] + Q_MPC[7,1] * arrMpcErr[4,1] + Q_MPC[7,2] * arrMpcErr[4,2] + Q_MPC[7,3] * arrMpcErr[4,3] + Q_MPC[7,4] * arrMpcErr[4,4] + Q_MPC[7,5] * arrMpcErr[4,5] + Q_MPC[7,6] * arrMpcErr[4,6] + Q_MPC[7,7] * arrMpcErr[4,7] + A_Sys[0,7] * lambda_Costate[5,0] + A_Sys[1,7] * lambda_Costate[5,1] + A_Sys[2,7] * lambda_Costate[5,2] + A_Sys[3,7] * lambda_Costate[5,3] + A_Sys[4,7] * lambda_Costate[5,4] + A_Sys[5,7] * lambda_Costate[5,5] + A_Sys[6,7] * lambda_Costate[5,6] + A_Sys[7,7] * lambda_Costate[5,7];
u_Grad[4,0] := R_MPC[0,0] * u_Horiz[4,0] + B_Sys[0,0] * lambda_Costate[5,0] + B_Sys[1,0] * lambda_Costate[5,1] + B_Sys[2,0] * lambda_Costate[5,2] + B_Sys[3,0] * lambda_Costate[5,3] + B_Sys[4,0] * lambda_Costate[5,4] + B_Sys[5,0] * lambda_Costate[5,5] + B_Sys[6,0] * lambda_Costate[5,6] + B_Sys[7,0] * lambda_Costate[5,7];
u_Grad[4,1] := R_MPC[1,1] * u_Horiz[4,1] + B_Sys[0,1] * lambda_Costate[5,0] + B_Sys[1,1] * lambda_Costate[5,1] + B_Sys[2,1] * lambda_Costate[5,2] + B_Sys[3,1] * lambda_Costate[5,3] + B_Sys[4,1] * lambda_Costate[5,4] + B_Sys[5,1] * lambda_Costate[5,5] + B_Sys[6,1] * lambda_Costate[5,6] + B_Sys[7,1] * lambda_Costate[5,7];
u_Grad[4,2] := R_MPC[2,2] * u_Horiz[4,2] + B_Sys[0,2] * lambda_Costate[5,0] + B_Sys[1,2] * lambda_Costate[5,1] + B_Sys[2,2] * lambda_Costate[5,2] + B_Sys[3,2] * lambda_Costate[5,3] + B_Sys[4,2] * lambda_Costate[5,4] + B_Sys[5,2] * lambda_Costate[5,5] + B_Sys[6,2] * lambda_Costate[5,6] + B_Sys[7,2] * lambda_Costate[5,7];
u_Grad[4,3] := R_MPC[3,3] * u_Horiz[4,3] + B_Sys[0,3] * lambda_Costate[5,0] + B_Sys[1,3] * lambda_Costate[5,1] + B_Sys[2,3] * lambda_Costate[5,2] + B_Sys[3,3] * lambda_Costate[5,3] + B_Sys[4,3] * lambda_Costate[5,4] + B_Sys[5,3] * lambda_Costate[5,5] + B_Sys[6,3] * lambda_Costate[5,6] + B_Sys[7,3] * lambda_Costate[5,7];
u_Grad[4,4] := R_MPC[4,4] * u_Horiz[4,4] + B_Sys[0,4] * lambda_Costate[5,0] + B_Sys[1,4] * lambda_Costate[5,1] + B_Sys[2,4] * lambda_Costate[5,2] + B_Sys[3,4] * lambda_Costate[5,3] + B_Sys[4,4] * lambda_Costate[5,4] + B_Sys[5,4] * lambda_Costate[5,5] + B_Sys[6,4] * lambda_Costate[5,6] + B_Sys[7,4] * lambda_Costate[5,7];
u_Grad[4,5] := R_MPC[5,5] * u_Horiz[4,5] + B_Sys[0,5] * lambda_Costate[5,0] + B_Sys[1,5] * lambda_Costate[5,1] + B_Sys[2,5] * lambda_Costate[5,2] + B_Sys[3,5] * lambda_Costate[5,3] + B_Sys[4,5] * lambda_Costate[5,4] + B_Sys[5,5] * lambda_Costate[5,5] + B_Sys[6,5] * lambda_Costate[5,6] + B_Sys[7,5] * lambda_Costate[5,7];

(* Pass 1 Backward Costate & Control Gradient at k=3 *)
lambda_Costate[3,0] := Q_MPC[0,0] * arrMpcErr[3,0] + Q_MPC[0,1] * arrMpcErr[3,1] + Q_MPC[0,2] * arrMpcErr[3,2] + Q_MPC[0,3] * arrMpcErr[3,3] + Q_MPC[0,4] * arrMpcErr[3,4] + Q_MPC[0,5] * arrMpcErr[3,5] + Q_MPC[0,6] * arrMpcErr[3,6] + Q_MPC[0,7] * arrMpcErr[3,7] + A_Sys[0,0] * lambda_Costate[4,0] + A_Sys[1,0] * lambda_Costate[4,1] + A_Sys[2,0] * lambda_Costate[4,2] + A_Sys[3,0] * lambda_Costate[4,3] + A_Sys[4,0] * lambda_Costate[4,4] + A_Sys[5,0] * lambda_Costate[4,5] + A_Sys[6,0] * lambda_Costate[4,6] + A_Sys[7,0] * lambda_Costate[4,7];
lambda_Costate[3,1] := Q_MPC[1,0] * arrMpcErr[3,0] + Q_MPC[1,1] * arrMpcErr[3,1] + Q_MPC[1,2] * arrMpcErr[3,2] + Q_MPC[1,3] * arrMpcErr[3,3] + Q_MPC[1,4] * arrMpcErr[3,4] + Q_MPC[1,5] * arrMpcErr[3,5] + Q_MPC[1,6] * arrMpcErr[3,6] + Q_MPC[1,7] * arrMpcErr[3,7] + A_Sys[0,1] * lambda_Costate[4,0] + A_Sys[1,1] * lambda_Costate[4,1] + A_Sys[2,1] * lambda_Costate[4,2] + A_Sys[3,1] * lambda_Costate[4,3] + A_Sys[4,1] * lambda_Costate[4,4] + A_Sys[5,1] * lambda_Costate[4,5] + A_Sys[6,1] * lambda_Costate[4,6] + A_Sys[7,1] * lambda_Costate[4,7];
lambda_Costate[3,2] := Q_MPC[2,0] * arrMpcErr[3,0] + Q_MPC[2,1] * arrMpcErr[3,1] + Q_MPC[2,2] * arrMpcErr[3,2] + Q_MPC[2,3] * arrMpcErr[3,3] + Q_MPC[2,4] * arrMpcErr[3,4] + Q_MPC[2,5] * arrMpcErr[3,5] + Q_MPC[2,6] * arrMpcErr[3,6] + Q_MPC[2,7] * arrMpcErr[3,7] + A_Sys[0,2] * lambda_Costate[4,0] + A_Sys[1,2] * lambda_Costate[4,1] + A_Sys[2,2] * lambda_Costate[4,2] + A_Sys[3,2] * lambda_Costate[4,3] + A_Sys[4,2] * lambda_Costate[4,4] + A_Sys[5,2] * lambda_Costate[4,5] + A_Sys[6,2] * lambda_Costate[4,6] + A_Sys[7,2] * lambda_Costate[4,7];
lambda_Costate[3,3] := Q_MPC[3,0] * arrMpcErr[3,0] + Q_MPC[3,1] * arrMpcErr[3,1] + Q_MPC[3,2] * arrMpcErr[3,2] + Q_MPC[3,3] * arrMpcErr[3,3] + Q_MPC[3,4] * arrMpcErr[3,4] + Q_MPC[3,5] * arrMpcErr[3,5] + Q_MPC[3,6] * arrMpcErr[3,6] + Q_MPC[3,7] * arrMpcErr[3,7] + A_Sys[0,3] * lambda_Costate[4,0] + A_Sys[1,3] * lambda_Costate[4,1] + A_Sys[2,3] * lambda_Costate[4,2] + A_Sys[3,3] * lambda_Costate[4,3] + A_Sys[4,3] * lambda_Costate[4,4] + A_Sys[5,3] * lambda_Costate[4,5] + A_Sys[6,3] * lambda_Costate[4,6] + A_Sys[7,3] * lambda_Costate[4,7];
lambda_Costate[3,4] := Q_MPC[4,0] * arrMpcErr[3,0] + Q_MPC[4,1] * arrMpcErr[3,1] + Q_MPC[4,2] * arrMpcErr[3,2] + Q_MPC[4,3] * arrMpcErr[3,3] + Q_MPC[4,4] * arrMpcErr[3,4] + Q_MPC[4,5] * arrMpcErr[3,5] + Q_MPC[4,6] * arrMpcErr[3,6] + Q_MPC[4,7] * arrMpcErr[3,7] + A_Sys[0,4] * lambda_Costate[4,0] + A_Sys[1,4] * lambda_Costate[4,1] + A_Sys[2,4] * lambda_Costate[4,2] + A_Sys[3,4] * lambda_Costate[4,3] + A_Sys[4,4] * lambda_Costate[4,4] + A_Sys[5,4] * lambda_Costate[4,5] + A_Sys[6,4] * lambda_Costate[4,6] + A_Sys[7,4] * lambda_Costate[4,7];
lambda_Costate[3,5] := Q_MPC[5,0] * arrMpcErr[3,0] + Q_MPC[5,1] * arrMpcErr[3,1] + Q_MPC[5,2] * arrMpcErr[3,2] + Q_MPC[5,3] * arrMpcErr[3,3] + Q_MPC[5,4] * arrMpcErr[3,4] + Q_MPC[5,5] * arrMpcErr[3,5] + Q_MPC[5,6] * arrMpcErr[3,6] + Q_MPC[5,7] * arrMpcErr[3,7] + A_Sys[0,5] * lambda_Costate[4,0] + A_Sys[1,5] * lambda_Costate[4,1] + A_Sys[2,5] * lambda_Costate[4,2] + A_Sys[3,5] * lambda_Costate[4,3] + A_Sys[4,5] * lambda_Costate[4,4] + A_Sys[5,5] * lambda_Costate[4,5] + A_Sys[6,5] * lambda_Costate[4,6] + A_Sys[7,5] * lambda_Costate[4,7];
lambda_Costate[3,6] := Q_MPC[6,0] * arrMpcErr[3,0] + Q_MPC[6,1] * arrMpcErr[3,1] + Q_MPC[6,2] * arrMpcErr[3,2] + Q_MPC[6,3] * arrMpcErr[3,3] + Q_MPC[6,4] * arrMpcErr[3,4] + Q_MPC[6,5] * arrMpcErr[3,5] + Q_MPC[6,6] * arrMpcErr[3,6] + Q_MPC[6,7] * arrMpcErr[3,7] + A_Sys[0,6] * lambda_Costate[4,0] + A_Sys[1,6] * lambda_Costate[4,1] + A_Sys[2,6] * lambda_Costate[4,2] + A_Sys[3,6] * lambda_Costate[4,3] + A_Sys[4,6] * lambda_Costate[4,4] + A_Sys[5,6] * lambda_Costate[4,5] + A_Sys[6,6] * lambda_Costate[4,6] + A_Sys[7,6] * lambda_Costate[4,7];
lambda_Costate[3,7] := Q_MPC[7,0] * arrMpcErr[3,0] + Q_MPC[7,1] * arrMpcErr[3,1] + Q_MPC[7,2] * arrMpcErr[3,2] + Q_MPC[7,3] * arrMpcErr[3,3] + Q_MPC[7,4] * arrMpcErr[3,4] + Q_MPC[7,5] * arrMpcErr[3,5] + Q_MPC[7,6] * arrMpcErr[3,6] + Q_MPC[7,7] * arrMpcErr[3,7] + A_Sys[0,7] * lambda_Costate[4,0] + A_Sys[1,7] * lambda_Costate[4,1] + A_Sys[2,7] * lambda_Costate[4,2] + A_Sys[3,7] * lambda_Costate[4,3] + A_Sys[4,7] * lambda_Costate[4,4] + A_Sys[5,7] * lambda_Costate[4,5] + A_Sys[6,7] * lambda_Costate[4,6] + A_Sys[7,7] * lambda_Costate[4,7];
u_Grad[3,0] := R_MPC[0,0] * u_Horiz[3,0] + B_Sys[0,0] * lambda_Costate[4,0] + B_Sys[1,0] * lambda_Costate[4,1] + B_Sys[2,0] * lambda_Costate[4,2] + B_Sys[3,0] * lambda_Costate[4,3] + B_Sys[4,0] * lambda_Costate[4,4] + B_Sys[5,0] * lambda_Costate[4,5] + B_Sys[6,0] * lambda_Costate[4,6] + B_Sys[7,0] * lambda_Costate[4,7];
u_Grad[3,1] := R_MPC[1,1] * u_Horiz[3,1] + B_Sys[0,1] * lambda_Costate[4,0] + B_Sys[1,1] * lambda_Costate[4,1] + B_Sys[2,1] * lambda_Costate[4,2] + B_Sys[3,1] * lambda_Costate[4,3] + B_Sys[4,1] * lambda_Costate[4,4] + B_Sys[5,1] * lambda_Costate[4,5] + B_Sys[6,1] * lambda_Costate[4,6] + B_Sys[7,1] * lambda_Costate[4,7];
u_Grad[3,2] := R_MPC[2,2] * u_Horiz[3,2] + B_Sys[0,2] * lambda_Costate[4,0] + B_Sys[1,2] * lambda_Costate[4,1] + B_Sys[2,2] * lambda_Costate[4,2] + B_Sys[3,2] * lambda_Costate[4,3] + B_Sys[4,2] * lambda_Costate[4,4] + B_Sys[5,2] * lambda_Costate[4,5] + B_Sys[6,2] * lambda_Costate[4,6] + B_Sys[7,2] * lambda_Costate[4,7];
u_Grad[3,3] := R_MPC[3,3] * u_Horiz[3,3] + B_Sys[0,3] * lambda_Costate[4,0] + B_Sys[1,3] * lambda_Costate[4,1] + B_Sys[2,3] * lambda_Costate[4,2] + B_Sys[3,3] * lambda_Costate[4,3] + B_Sys[4,3] * lambda_Costate[4,4] + B_Sys[5,3] * lambda_Costate[4,5] + B_Sys[6,3] * lambda_Costate[4,6] + B_Sys[7,3] * lambda_Costate[4,7];
u_Grad[3,4] := R_MPC[4,4] * u_Horiz[3,4] + B_Sys[0,4] * lambda_Costate[4,0] + B_Sys[1,4] * lambda_Costate[4,1] + B_Sys[2,4] * lambda_Costate[4,2] + B_Sys[3,4] * lambda_Costate[4,3] + B_Sys[4,4] * lambda_Costate[4,4] + B_Sys[5,4] * lambda_Costate[4,5] + B_Sys[6,4] * lambda_Costate[4,6] + B_Sys[7,4] * lambda_Costate[4,7];
u_Grad[3,5] := R_MPC[5,5] * u_Horiz[3,5] + B_Sys[0,5] * lambda_Costate[4,0] + B_Sys[1,5] * lambda_Costate[4,1] + B_Sys[2,5] * lambda_Costate[4,2] + B_Sys[3,5] * lambda_Costate[4,3] + B_Sys[4,5] * lambda_Costate[4,4] + B_Sys[5,5] * lambda_Costate[4,5] + B_Sys[6,5] * lambda_Costate[4,6] + B_Sys[7,5] * lambda_Costate[4,7];

(* Pass 1 Backward Costate & Control Gradient at k=2 *)
lambda_Costate[2,0] := Q_MPC[0,0] * arrMpcErr[2,0] + Q_MPC[0,1] * arrMpcErr[2,1] + Q_MPC[0,2] * arrMpcErr[2,2] + Q_MPC[0,3] * arrMpcErr[2,3] + Q_MPC[0,4] * arrMpcErr[2,4] + Q_MPC[0,5] * arrMpcErr[2,5] + Q_MPC[0,6] * arrMpcErr[2,6] + Q_MPC[0,7] * arrMpcErr[2,7] + A_Sys[0,0] * lambda_Costate[3,0] + A_Sys[1,0] * lambda_Costate[3,1] + A_Sys[2,0] * lambda_Costate[3,2] + A_Sys[3,0] * lambda_Costate[3,3] + A_Sys[4,0] * lambda_Costate[3,4] + A_Sys[5,0] * lambda_Costate[3,5] + A_Sys[6,0] * lambda_Costate[3,6] + A_Sys[7,0] * lambda_Costate[3,7];
lambda_Costate[2,1] := Q_MPC[1,0] * arrMpcErr[2,0] + Q_MPC[1,1] * arrMpcErr[2,1] + Q_MPC[1,2] * arrMpcErr[2,2] + Q_MPC[1,3] * arrMpcErr[2,3] + Q_MPC[1,4] * arrMpcErr[2,4] + Q_MPC[1,5] * arrMpcErr[2,5] + Q_MPC[1,6] * arrMpcErr[2,6] + Q_MPC[1,7] * arrMpcErr[2,7] + A_Sys[0,1] * lambda_Costate[3,0] + A_Sys[1,1] * lambda_Costate[3,1] + A_Sys[2,1] * lambda_Costate[3,2] + A_Sys[3,1] * lambda_Costate[3,3] + A_Sys[4,1] * lambda_Costate[3,4] + A_Sys[5,1] * lambda_Costate[3,5] + A_Sys[6,1] * lambda_Costate[3,6] + A_Sys[7,1] * lambda_Costate[3,7];
lambda_Costate[2,2] := Q_MPC[2,0] * arrMpcErr[2,0] + Q_MPC[2,1] * arrMpcErr[2,1] + Q_MPC[2,2] * arrMpcErr[2,2] + Q_MPC[2,3] * arrMpcErr[2,3] + Q_MPC[2,4] * arrMpcErr[2,4] + Q_MPC[2,5] * arrMpcErr[2,5] + Q_MPC[2,6] * arrMpcErr[2,6] + Q_MPC[2,7] * arrMpcErr[2,7] + A_Sys[0,2] * lambda_Costate[3,0] + A_Sys[1,2] * lambda_Costate[3,1] + A_Sys[2,2] * lambda_Costate[3,2] + A_Sys[3,2] * lambda_Costate[3,3] + A_Sys[4,2] * lambda_Costate[3,4] + A_Sys[5,2] * lambda_Costate[3,5] + A_Sys[6,2] * lambda_Costate[3,6] + A_Sys[7,2] * lambda_Costate[3,7];
lambda_Costate[2,3] := Q_MPC[3,0] * arrMpcErr[2,0] + Q_MPC[3,1] * arrMpcErr[2,1] + Q_MPC[3,2] * arrMpcErr[2,2] + Q_MPC[3,3] * arrMpcErr[2,3] + Q_MPC[3,4] * arrMpcErr[2,4] + Q_MPC[3,5] * arrMpcErr[2,5] + Q_MPC[3,6] * arrMpcErr[2,6] + Q_MPC[3,7] * arrMpcErr[2,7] + A_Sys[0,3] * lambda_Costate[3,0] + A_Sys[1,3] * lambda_Costate[3,1] + A_Sys[2,3] * lambda_Costate[3,2] + A_Sys[3,3] * lambda_Costate[3,3] + A_Sys[4,3] * lambda_Costate[3,4] + A_Sys[5,3] * lambda_Costate[3,5] + A_Sys[6,3] * lambda_Costate[3,6] + A_Sys[7,3] * lambda_Costate[3,7];
lambda_Costate[2,4] := Q_MPC[4,0] * arrMpcErr[2,0] + Q_MPC[4,1] * arrMpcErr[2,1] + Q_MPC[4,2] * arrMpcErr[2,2] + Q_MPC[4,3] * arrMpcErr[2,3] + Q_MPC[4,4] * arrMpcErr[2,4] + Q_MPC[4,5] * arrMpcErr[2,5] + Q_MPC[4,6] * arrMpcErr[2,6] + Q_MPC[4,7] * arrMpcErr[2,7] + A_Sys[0,4] * lambda_Costate[3,0] + A_Sys[1,4] * lambda_Costate[3,1] + A_Sys[2,4] * lambda_Costate[3,2] + A_Sys[3,4] * lambda_Costate[3,3] + A_Sys[4,4] * lambda_Costate[3,4] + A_Sys[5,4] * lambda_Costate[3,5] + A_Sys[6,4] * lambda_Costate[3,6] + A_Sys[7,4] * lambda_Costate[3,7];
lambda_Costate[2,5] := Q_MPC[5,0] * arrMpcErr[2,0] + Q_MPC[5,1] * arrMpcErr[2,1] + Q_MPC[5,2] * arrMpcErr[2,2] + Q_MPC[5,3] * arrMpcErr[2,3] + Q_MPC[5,4] * arrMpcErr[2,4] + Q_MPC[5,5] * arrMpcErr[2,5] + Q_MPC[5,6] * arrMpcErr[2,6] + Q_MPC[5,7] * arrMpcErr[2,7] + A_Sys[0,5] * lambda_Costate[3,0] + A_Sys[1,5] * lambda_Costate[3,1] + A_Sys[2,5] * lambda_Costate[3,2] + A_Sys[3,5] * lambda_Costate[3,3] + A_Sys[4,5] * lambda_Costate[3,4] + A_Sys[5,5] * lambda_Costate[3,5] + A_Sys[6,5] * lambda_Costate[3,6] + A_Sys[7,5] * lambda_Costate[3,7];
lambda_Costate[2,6] := Q_MPC[6,0] * arrMpcErr[2,0] + Q_MPC[6,1] * arrMpcErr[2,1] + Q_MPC[6,2] * arrMpcErr[2,2] + Q_MPC[6,3] * arrMpcErr[2,3] + Q_MPC[6,4] * arrMpcErr[2,4] + Q_MPC[6,5] * arrMpcErr[2,5] + Q_MPC[6,6] * arrMpcErr[2,6] + Q_MPC[6,7] * arrMpcErr[2,7] + A_Sys[0,6] * lambda_Costate[3,0] + A_Sys[1,6] * lambda_Costate[3,1] + A_Sys[2,6] * lambda_Costate[3,2] + A_Sys[3,6] * lambda_Costate[3,3] + A_Sys[4,6] * lambda_Costate[3,4] + A_Sys[5,6] * lambda_Costate[3,5] + A_Sys[6,6] * lambda_Costate[3,6] + A_Sys[7,6] * lambda_Costate[3,7];
lambda_Costate[2,7] := Q_MPC[7,0] * arrMpcErr[2,0] + Q_MPC[7,1] * arrMpcErr[2,1] + Q_MPC[7,2] * arrMpcErr[2,2] + Q_MPC[7,3] * arrMpcErr[2,3] + Q_MPC[7,4] * arrMpcErr[2,4] + Q_MPC[7,5] * arrMpcErr[2,5] + Q_MPC[7,6] * arrMpcErr[2,6] + Q_MPC[7,7] * arrMpcErr[2,7] + A_Sys[0,7] * lambda_Costate[3,0] + A_Sys[1,7] * lambda_Costate[3,1] + A_Sys[2,7] * lambda_Costate[3,2] + A_Sys[3,7] * lambda_Costate[3,3] + A_Sys[4,7] * lambda_Costate[3,4] + A_Sys[5,7] * lambda_Costate[3,5] + A_Sys[6,7] * lambda_Costate[3,6] + A_Sys[7,7] * lambda_Costate[3,7];
u_Grad[2,0] := R_MPC[0,0] * u_Horiz[2,0] + B_Sys[0,0] * lambda_Costate[3,0] + B_Sys[1,0] * lambda_Costate[3,1] + B_Sys[2,0] * lambda_Costate[3,2] + B_Sys[3,0] * lambda_Costate[3,3] + B_Sys[4,0] * lambda_Costate[3,4] + B_Sys[5,0] * lambda_Costate[3,5] + B_Sys[6,0] * lambda_Costate[3,6] + B_Sys[7,0] * lambda_Costate[3,7];
u_Grad[2,1] := R_MPC[1,1] * u_Horiz[2,1] + B_Sys[0,1] * lambda_Costate[3,0] + B_Sys[1,1] * lambda_Costate[3,1] + B_Sys[2,1] * lambda_Costate[3,2] + B_Sys[3,1] * lambda_Costate[3,3] + B_Sys[4,1] * lambda_Costate[3,4] + B_Sys[5,1] * lambda_Costate[3,5] + B_Sys[6,1] * lambda_Costate[3,6] + B_Sys[7,1] * lambda_Costate[3,7];
u_Grad[2,2] := R_MPC[2,2] * u_Horiz[2,2] + B_Sys[0,2] * lambda_Costate[3,0] + B_Sys[1,2] * lambda_Costate[3,1] + B_Sys[2,2] * lambda_Costate[3,2] + B_Sys[3,2] * lambda_Costate[3,3] + B_Sys[4,2] * lambda_Costate[3,4] + B_Sys[5,2] * lambda_Costate[3,5] + B_Sys[6,2] * lambda_Costate[3,6] + B_Sys[7,2] * lambda_Costate[3,7];
u_Grad[2,3] := R_MPC[3,3] * u_Horiz[2,3] + B_Sys[0,3] * lambda_Costate[3,0] + B_Sys[1,3] * lambda_Costate[3,1] + B_Sys[2,3] * lambda_Costate[3,2] + B_Sys[3,3] * lambda_Costate[3,3] + B_Sys[4,3] * lambda_Costate[3,4] + B_Sys[5,3] * lambda_Costate[3,5] + B_Sys[6,3] * lambda_Costate[3,6] + B_Sys[7,3] * lambda_Costate[3,7];
u_Grad[2,4] := R_MPC[4,4] * u_Horiz[2,4] + B_Sys[0,4] * lambda_Costate[3,0] + B_Sys[1,4] * lambda_Costate[3,1] + B_Sys[2,4] * lambda_Costate[3,2] + B_Sys[3,4] * lambda_Costate[3,3] + B_Sys[4,4] * lambda_Costate[3,4] + B_Sys[5,4] * lambda_Costate[3,5] + B_Sys[6,4] * lambda_Costate[3,6] + B_Sys[7,4] * lambda_Costate[3,7];
u_Grad[2,5] := R_MPC[5,5] * u_Horiz[2,5] + B_Sys[0,5] * lambda_Costate[3,0] + B_Sys[1,5] * lambda_Costate[3,1] + B_Sys[2,5] * lambda_Costate[3,2] + B_Sys[3,5] * lambda_Costate[3,3] + B_Sys[4,5] * lambda_Costate[3,4] + B_Sys[5,5] * lambda_Costate[3,5] + B_Sys[6,5] * lambda_Costate[3,6] + B_Sys[7,5] * lambda_Costate[3,7];

(* Pass 1 Backward Costate & Control Gradient at k=1 *)
lambda_Costate[1,0] := Q_MPC[0,0] * arrMpcErr[1,0] + Q_MPC[0,1] * arrMpcErr[1,1] + Q_MPC[0,2] * arrMpcErr[1,2] + Q_MPC[0,3] * arrMpcErr[1,3] + Q_MPC[0,4] * arrMpcErr[1,4] + Q_MPC[0,5] * arrMpcErr[1,5] + Q_MPC[0,6] * arrMpcErr[1,6] + Q_MPC[0,7] * arrMpcErr[1,7] + A_Sys[0,0] * lambda_Costate[2,0] + A_Sys[1,0] * lambda_Costate[2,1] + A_Sys[2,0] * lambda_Costate[2,2] + A_Sys[3,0] * lambda_Costate[2,3] + A_Sys[4,0] * lambda_Costate[2,4] + A_Sys[5,0] * lambda_Costate[2,5] + A_Sys[6,0] * lambda_Costate[2,6] + A_Sys[7,0] * lambda_Costate[2,7];
lambda_Costate[1,1] := Q_MPC[1,0] * arrMpcErr[1,0] + Q_MPC[1,1] * arrMpcErr[1,1] + Q_MPC[1,2] * arrMpcErr[1,2] + Q_MPC[1,3] * arrMpcErr[1,3] + Q_MPC[1,4] * arrMpcErr[1,4] + Q_MPC[1,5] * arrMpcErr[1,5] + Q_MPC[1,6] * arrMpcErr[1,6] + Q_MPC[1,7] * arrMpcErr[1,7] + A_Sys[0,1] * lambda_Costate[2,0] + A_Sys[1,1] * lambda_Costate[2,1] + A_Sys[2,1] * lambda_Costate[2,2] + A_Sys[3,1] * lambda_Costate[2,3] + A_Sys[4,1] * lambda_Costate[2,4] + A_Sys[5,1] * lambda_Costate[2,5] + A_Sys[6,1] * lambda_Costate[2,6] + A_Sys[7,1] * lambda_Costate[2,7];
lambda_Costate[1,2] := Q_MPC[2,0] * arrMpcErr[1,0] + Q_MPC[2,1] * arrMpcErr[1,1] + Q_MPC[2,2] * arrMpcErr[1,2] + Q_MPC[2,3] * arrMpcErr[1,3] + Q_MPC[2,4] * arrMpcErr[1,4] + Q_MPC[2,5] * arrMpcErr[1,5] + Q_MPC[2,6] * arrMpcErr[1,6] + Q_MPC[2,7] * arrMpcErr[1,7] + A_Sys[0,2] * lambda_Costate[2,0] + A_Sys[1,2] * lambda_Costate[2,1] + A_Sys[2,2] * lambda_Costate[2,2] + A_Sys[3,2] * lambda_Costate[2,3] + A_Sys[4,2] * lambda_Costate[2,4] + A_Sys[5,2] * lambda_Costate[2,5] + A_Sys[6,2] * lambda_Costate[2,6] + A_Sys[7,2] * lambda_Costate[2,7];
lambda_Costate[1,3] := Q_MPC[3,0] * arrMpcErr[1,0] + Q_MPC[3,1] * arrMpcErr[1,1] + Q_MPC[3,2] * arrMpcErr[1,2] + Q_MPC[3,3] * arrMpcErr[1,3] + Q_MPC[3,4] * arrMpcErr[1,4] + Q_MPC[3,5] * arrMpcErr[1,5] + Q_MPC[3,6] * arrMpcErr[1,6] + Q_MPC[3,7] * arrMpcErr[1,7] + A_Sys[0,3] * lambda_Costate[2,0] + A_Sys[1,3] * lambda_Costate[2,1] + A_Sys[2,3] * lambda_Costate[2,2] + A_Sys[3,3] * lambda_Costate[2,3] + A_Sys[4,3] * lambda_Costate[2,4] + A_Sys[5,3] * lambda_Costate[2,5] + A_Sys[6,3] * lambda_Costate[2,6] + A_Sys[7,3] * lambda_Costate[2,7];
lambda_Costate[1,4] := Q_MPC[4,0] * arrMpcErr[1,0] + Q_MPC[4,1] * arrMpcErr[1,1] + Q_MPC[4,2] * arrMpcErr[1,2] + Q_MPC[4,3] * arrMpcErr[1,3] + Q_MPC[4,4] * arrMpcErr[1,4] + Q_MPC[4,5] * arrMpcErr[1,5] + Q_MPC[4,6] * arrMpcErr[1,6] + Q_MPC[4,7] * arrMpcErr[1,7] + A_Sys[0,4] * lambda_Costate[2,0] + A_Sys[1,4] * lambda_Costate[2,1] + A_Sys[2,4] * lambda_Costate[2,2] + A_Sys[3,4] * lambda_Costate[2,3] + A_Sys[4,4] * lambda_Costate[2,4] + A_Sys[5,4] * lambda_Costate[2,5] + A_Sys[6,4] * lambda_Costate[2,6] + A_Sys[7,4] * lambda_Costate[2,7];
lambda_Costate[1,5] := Q_MPC[5,0] * arrMpcErr[1,0] + Q_MPC[5,1] * arrMpcErr[1,1] + Q_MPC[5,2] * arrMpcErr[1,2] + Q_MPC[5,3] * arrMpcErr[1,3] + Q_MPC[5,4] * arrMpcErr[1,4] + Q_MPC[5,5] * arrMpcErr[1,5] + Q_MPC[5,6] * arrMpcErr[1,6] + Q_MPC[5,7] * arrMpcErr[1,7] + A_Sys[0,5] * lambda_Costate[2,0] + A_Sys[1,5] * lambda_Costate[2,1] + A_Sys[2,5] * lambda_Costate[2,2] + A_Sys[3,5] * lambda_Costate[2,3] + A_Sys[4,5] * lambda_Costate[2,4] + A_Sys[5,5] * lambda_Costate[2,5] + A_Sys[6,5] * lambda_Costate[2,6] + A_Sys[7,5] * lambda_Costate[2,7];
lambda_Costate[1,6] := Q_MPC[6,0] * arrMpcErr[1,0] + Q_MPC[6,1] * arrMpcErr[1,1] + Q_MPC[6,2] * arrMpcErr[1,2] + Q_MPC[6,3] * arrMpcErr[1,3] + Q_MPC[6,4] * arrMpcErr[1,4] + Q_MPC[6,5] * arrMpcErr[1,5] + Q_MPC[6,6] * arrMpcErr[1,6] + Q_MPC[6,7] * arrMpcErr[1,7] + A_Sys[0,6] * lambda_Costate[2,0] + A_Sys[1,6] * lambda_Costate[2,1] + A_Sys[2,6] * lambda_Costate[2,2] + A_Sys[3,6] * lambda_Costate[2,3] + A_Sys[4,6] * lambda_Costate[2,4] + A_Sys[5,6] * lambda_Costate[2,5] + A_Sys[6,6] * lambda_Costate[2,6] + A_Sys[7,6] * lambda_Costate[2,7];
lambda_Costate[1,7] := Q_MPC[7,0] * arrMpcErr[1,0] + Q_MPC[7,1] * arrMpcErr[1,1] + Q_MPC[7,2] * arrMpcErr[1,2] + Q_MPC[7,3] * arrMpcErr[1,3] + Q_MPC[7,4] * arrMpcErr[1,4] + Q_MPC[7,5] * arrMpcErr[1,5] + Q_MPC[7,6] * arrMpcErr[1,6] + Q_MPC[7,7] * arrMpcErr[1,7] + A_Sys[0,7] * lambda_Costate[2,0] + A_Sys[1,7] * lambda_Costate[2,1] + A_Sys[2,7] * lambda_Costate[2,2] + A_Sys[3,7] * lambda_Costate[2,3] + A_Sys[4,7] * lambda_Costate[2,4] + A_Sys[5,7] * lambda_Costate[2,5] + A_Sys[6,7] * lambda_Costate[2,6] + A_Sys[7,7] * lambda_Costate[2,7];
u_Grad[1,0] := R_MPC[0,0] * u_Horiz[1,0] + B_Sys[0,0] * lambda_Costate[2,0] + B_Sys[1,0] * lambda_Costate[2,1] + B_Sys[2,0] * lambda_Costate[2,2] + B_Sys[3,0] * lambda_Costate[2,3] + B_Sys[4,0] * lambda_Costate[2,4] + B_Sys[5,0] * lambda_Costate[2,5] + B_Sys[6,0] * lambda_Costate[2,6] + B_Sys[7,0] * lambda_Costate[2,7];
u_Grad[1,1] := R_MPC[1,1] * u_Horiz[1,1] + B_Sys[0,1] * lambda_Costate[2,0] + B_Sys[1,1] * lambda_Costate[2,1] + B_Sys[2,1] * lambda_Costate[2,2] + B_Sys[3,1] * lambda_Costate[2,3] + B_Sys[4,1] * lambda_Costate[2,4] + B_Sys[5,1] * lambda_Costate[2,5] + B_Sys[6,1] * lambda_Costate[2,6] + B_Sys[7,1] * lambda_Costate[2,7];
u_Grad[1,2] := R_MPC[2,2] * u_Horiz[1,2] + B_Sys[0,2] * lambda_Costate[2,0] + B_Sys[1,2] * lambda_Costate[2,1] + B_Sys[2,2] * lambda_Costate[2,2] + B_Sys[3,2] * lambda_Costate[2,3] + B_Sys[4,2] * lambda_Costate[2,4] + B_Sys[5,2] * lambda_Costate[2,5] + B_Sys[6,2] * lambda_Costate[2,6] + B_Sys[7,2] * lambda_Costate[2,7];
u_Grad[1,3] := R_MPC[3,3] * u_Horiz[1,3] + B_Sys[0,3] * lambda_Costate[2,0] + B_Sys[1,3] * lambda_Costate[2,1] + B_Sys[2,3] * lambda_Costate[2,2] + B_Sys[3,3] * lambda_Costate[2,3] + B_Sys[4,3] * lambda_Costate[2,4] + B_Sys[5,3] * lambda_Costate[2,5] + B_Sys[6,3] * lambda_Costate[2,6] + B_Sys[7,3] * lambda_Costate[2,7];
u_Grad[1,4] := R_MPC[4,4] * u_Horiz[1,4] + B_Sys[0,4] * lambda_Costate[2,0] + B_Sys[1,4] * lambda_Costate[2,1] + B_Sys[2,4] * lambda_Costate[2,2] + B_Sys[3,4] * lambda_Costate[2,3] + B_Sys[4,4] * lambda_Costate[2,4] + B_Sys[5,4] * lambda_Costate[2,5] + B_Sys[6,4] * lambda_Costate[2,6] + B_Sys[7,4] * lambda_Costate[2,7];
u_Grad[1,5] := R_MPC[5,5] * u_Horiz[1,5] + B_Sys[0,5] * lambda_Costate[2,0] + B_Sys[1,5] * lambda_Costate[2,1] + B_Sys[2,5] * lambda_Costate[2,2] + B_Sys[3,5] * lambda_Costate[2,3] + B_Sys[4,5] * lambda_Costate[2,4] + B_Sys[5,5] * lambda_Costate[2,5] + B_Sys[6,5] * lambda_Costate[2,6] + B_Sys[7,5] * lambda_Costate[2,7];

(* Pass 1 Backward Costate & Control Gradient at k=0 *)
lambda_Costate[0,0] := Q_MPC[0,0] * arrMpcErr[0,0] + Q_MPC[0,1] * arrMpcErr[0,1] + Q_MPC[0,2] * arrMpcErr[0,2] + Q_MPC[0,3] * arrMpcErr[0,3] + Q_MPC[0,4] * arrMpcErr[0,4] + Q_MPC[0,5] * arrMpcErr[0,5] + Q_MPC[0,6] * arrMpcErr[0,6] + Q_MPC[0,7] * arrMpcErr[0,7] + A_Sys[0,0] * lambda_Costate[1,0] + A_Sys[1,0] * lambda_Costate[1,1] + A_Sys[2,0] * lambda_Costate[1,2] + A_Sys[3,0] * lambda_Costate[1,3] + A_Sys[4,0] * lambda_Costate[1,4] + A_Sys[5,0] * lambda_Costate[1,5] + A_Sys[6,0] * lambda_Costate[1,6] + A_Sys[7,0] * lambda_Costate[1,7];
lambda_Costate[0,1] := Q_MPC[1,0] * arrMpcErr[0,0] + Q_MPC[1,1] * arrMpcErr[0,1] + Q_MPC[1,2] * arrMpcErr[0,2] + Q_MPC[1,3] * arrMpcErr[0,3] + Q_MPC[1,4] * arrMpcErr[0,4] + Q_MPC[1,5] * arrMpcErr[0,5] + Q_MPC[1,6] * arrMpcErr[0,6] + Q_MPC[1,7] * arrMpcErr[0,7] + A_Sys[0,1] * lambda_Costate[1,0] + A_Sys[1,1] * lambda_Costate[1,1] + A_Sys[2,1] * lambda_Costate[1,2] + A_Sys[3,1] * lambda_Costate[1,3] + A_Sys[4,1] * lambda_Costate[1,4] + A_Sys[5,1] * lambda_Costate[1,5] + A_Sys[6,1] * lambda_Costate[1,6] + A_Sys[7,1] * lambda_Costate[1,7];
lambda_Costate[0,2] := Q_MPC[2,0] * arrMpcErr[0,0] + Q_MPC[2,1] * arrMpcErr[0,1] + Q_MPC[2,2] * arrMpcErr[0,2] + Q_MPC[2,3] * arrMpcErr[0,3] + Q_MPC[2,4] * arrMpcErr[0,4] + Q_MPC[2,5] * arrMpcErr[0,5] + Q_MPC[2,6] * arrMpcErr[0,6] + Q_MPC[2,7] * arrMpcErr[0,7] + A_Sys[0,2] * lambda_Costate[1,0] + A_Sys[1,2] * lambda_Costate[1,1] + A_Sys[2,2] * lambda_Costate[1,2] + A_Sys[3,2] * lambda_Costate[1,3] + A_Sys[4,2] * lambda_Costate[1,4] + A_Sys[5,2] * lambda_Costate[1,5] + A_Sys[6,2] * lambda_Costate[1,6] + A_Sys[7,2] * lambda_Costate[1,7];
lambda_Costate[0,3] := Q_MPC[3,0] * arrMpcErr[0,0] + Q_MPC[3,1] * arrMpcErr[0,1] + Q_MPC[3,2] * arrMpcErr[0,2] + Q_MPC[3,3] * arrMpcErr[0,3] + Q_MPC[3,4] * arrMpcErr[0,4] + Q_MPC[3,5] * arrMpcErr[0,5] + Q_MPC[3,6] * arrMpcErr[0,6] + Q_MPC[3,7] * arrMpcErr[0,7] + A_Sys[0,3] * lambda_Costate[1,0] + A_Sys[1,3] * lambda_Costate[1,1] + A_Sys[2,3] * lambda_Costate[1,2] + A_Sys[3,3] * lambda_Costate[1,3] + A_Sys[4,3] * lambda_Costate[1,4] + A_Sys[5,3] * lambda_Costate[1,5] + A_Sys[6,3] * lambda_Costate[1,6] + A_Sys[7,3] * lambda_Costate[1,7];
lambda_Costate[0,4] := Q_MPC[4,0] * arrMpcErr[0,0] + Q_MPC[4,1] * arrMpcErr[0,1] + Q_MPC[4,2] * arrMpcErr[0,2] + Q_MPC[4,3] * arrMpcErr[0,3] + Q_MPC[4,4] * arrMpcErr[0,4] + Q_MPC[4,5] * arrMpcErr[0,5] + Q_MPC[4,6] * arrMpcErr[0,6] + Q_MPC[4,7] * arrMpcErr[0,7] + A_Sys[0,4] * lambda_Costate[1,0] + A_Sys[1,4] * lambda_Costate[1,1] + A_Sys[2,4] * lambda_Costate[1,2] + A_Sys[3,4] * lambda_Costate[1,3] + A_Sys[4,4] * lambda_Costate[1,4] + A_Sys[5,4] * lambda_Costate[1,5] + A_Sys[6,4] * lambda_Costate[1,6] + A_Sys[7,4] * lambda_Costate[1,7];
lambda_Costate[0,5] := Q_MPC[5,0] * arrMpcErr[0,0] + Q_MPC[5,1] * arrMpcErr[0,1] + Q_MPC[5,2] * arrMpcErr[0,2] + Q_MPC[5,3] * arrMpcErr[0,3] + Q_MPC[5,4] * arrMpcErr[0,4] + Q_MPC[5,5] * arrMpcErr[0,5] + Q_MPC[5,6] * arrMpcErr[0,6] + Q_MPC[5,7] * arrMpcErr[0,7] + A_Sys[0,5] * lambda_Costate[1,0] + A_Sys[1,5] * lambda_Costate[1,1] + A_Sys[2,5] * lambda_Costate[1,2] + A_Sys[3,5] * lambda_Costate[1,3] + A_Sys[4,5] * lambda_Costate[1,4] + A_Sys[5,5] * lambda_Costate[1,5] + A_Sys[6,5] * lambda_Costate[1,6] + A_Sys[7,5] * lambda_Costate[1,7];
lambda_Costate[0,6] := Q_MPC[6,0] * arrMpcErr[0,0] + Q_MPC[6,1] * arrMpcErr[0,1] + Q_MPC[6,2] * arrMpcErr[0,2] + Q_MPC[6,3] * arrMpcErr[0,3] + Q_MPC[6,4] * arrMpcErr[0,4] + Q_MPC[6,5] * arrMpcErr[0,5] + Q_MPC[6,6] * arrMpcErr[0,6] + Q_MPC[6,7] * arrMpcErr[0,7] + A_Sys[0,6] * lambda_Costate[1,0] + A_Sys[1,6] * lambda_Costate[1,1] + A_Sys[2,6] * lambda_Costate[1,2] + A_Sys[3,6] * lambda_Costate[1,3] + A_Sys[4,6] * lambda_Costate[1,4] + A_Sys[5,6] * lambda_Costate[1,5] + A_Sys[6,6] * lambda_Costate[1,6] + A_Sys[7,6] * lambda_Costate[1,7];
lambda_Costate[0,7] := Q_MPC[7,0] * arrMpcErr[0,0] + Q_MPC[7,1] * arrMpcErr[0,1] + Q_MPC[7,2] * arrMpcErr[0,2] + Q_MPC[7,3] * arrMpcErr[0,3] + Q_MPC[7,4] * arrMpcErr[0,4] + Q_MPC[7,5] * arrMpcErr[0,5] + Q_MPC[7,6] * arrMpcErr[0,6] + Q_MPC[7,7] * arrMpcErr[0,7] + A_Sys[0,7] * lambda_Costate[1,0] + A_Sys[1,7] * lambda_Costate[1,1] + A_Sys[2,7] * lambda_Costate[1,2] + A_Sys[3,7] * lambda_Costate[1,3] + A_Sys[4,7] * lambda_Costate[1,4] + A_Sys[5,7] * lambda_Costate[1,5] + A_Sys[6,7] * lambda_Costate[1,6] + A_Sys[7,7] * lambda_Costate[1,7];
u_Grad[0,0] := R_MPC[0,0] * u_Horiz[0,0] + B_Sys[0,0] * lambda_Costate[1,0] + B_Sys[1,0] * lambda_Costate[1,1] + B_Sys[2,0] * lambda_Costate[1,2] + B_Sys[3,0] * lambda_Costate[1,3] + B_Sys[4,0] * lambda_Costate[1,4] + B_Sys[5,0] * lambda_Costate[1,5] + B_Sys[6,0] * lambda_Costate[1,6] + B_Sys[7,0] * lambda_Costate[1,7];
u_Grad[0,1] := R_MPC[1,1] * u_Horiz[0,1] + B_Sys[0,1] * lambda_Costate[1,0] + B_Sys[1,1] * lambda_Costate[1,1] + B_Sys[2,1] * lambda_Costate[1,2] + B_Sys[3,1] * lambda_Costate[1,3] + B_Sys[4,1] * lambda_Costate[1,4] + B_Sys[5,1] * lambda_Costate[1,5] + B_Sys[6,1] * lambda_Costate[1,6] + B_Sys[7,1] * lambda_Costate[1,7];
u_Grad[0,2] := R_MPC[2,2] * u_Horiz[0,2] + B_Sys[0,2] * lambda_Costate[1,0] + B_Sys[1,2] * lambda_Costate[1,1] + B_Sys[2,2] * lambda_Costate[1,2] + B_Sys[3,2] * lambda_Costate[1,3] + B_Sys[4,2] * lambda_Costate[1,4] + B_Sys[5,2] * lambda_Costate[1,5] + B_Sys[6,2] * lambda_Costate[1,6] + B_Sys[7,2] * lambda_Costate[1,7];
u_Grad[0,3] := R_MPC[3,3] * u_Horiz[0,3] + B_Sys[0,3] * lambda_Costate[1,0] + B_Sys[1,3] * lambda_Costate[1,1] + B_Sys[2,3] * lambda_Costate[1,2] + B_Sys[3,3] * lambda_Costate[1,3] + B_Sys[4,3] * lambda_Costate[1,4] + B_Sys[5,3] * lambda_Costate[1,5] + B_Sys[6,3] * lambda_Costate[1,6] + B_Sys[7,3] * lambda_Costate[1,7];
u_Grad[0,4] := R_MPC[4,4] * u_Horiz[0,4] + B_Sys[0,4] * lambda_Costate[1,0] + B_Sys[1,4] * lambda_Costate[1,1] + B_Sys[2,4] * lambda_Costate[1,2] + B_Sys[3,4] * lambda_Costate[1,3] + B_Sys[4,4] * lambda_Costate[1,4] + B_Sys[5,4] * lambda_Costate[1,5] + B_Sys[6,4] * lambda_Costate[1,6] + B_Sys[7,4] * lambda_Costate[1,7];
u_Grad[0,5] := R_MPC[5,5] * u_Horiz[0,5] + B_Sys[0,5] * lambda_Costate[1,0] + B_Sys[1,5] * lambda_Costate[1,1] + B_Sys[2,5] * lambda_Costate[1,2] + B_Sys[3,5] * lambda_Costate[1,3] + B_Sys[4,5] * lambda_Costate[1,4] + B_Sys[5,5] * lambda_Costate[1,5] + B_Sys[6,5] * lambda_Costate[1,6] + B_Sys[7,5] * lambda_Costate[1,7];

(* --- Pass 1 Projected Gradient Step with Box & Slew Rate Clamping --- *)
rMpcStepCmd := u_Horiz[0,0] - rMpcAlphaEff * u_Grad[0,0];
rMpcDeltaU := rMpcStepCmd - u_Prev[0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Prev[0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Prev[0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[0,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,1] - rMpcAlphaEff * u_Grad[0,1];
rMpcDeltaU := rMpcStepCmd - u_Prev[1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Prev[1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Prev[1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[0,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,2] - rMpcAlphaEff * u_Grad[0,2];
rMpcDeltaU := rMpcStepCmd - u_Prev[2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Prev[2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Prev[2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[0,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,3] - rMpcAlphaEff * u_Grad[0,3];
rMpcDeltaU := rMpcStepCmd - u_Prev[3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Prev[3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Prev[3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[0,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,4] - rMpcAlphaEff * u_Grad[0,4];
rMpcDeltaU := rMpcStepCmd - u_Prev[4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Prev[4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Prev[4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[0,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,5] - rMpcAlphaEff * u_Grad[0,5];
rMpcDeltaU := rMpcStepCmd - u_Prev[5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Prev[5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Prev[5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[0,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,0] - rMpcAlphaEff * u_Grad[1,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[0,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[0,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[1,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,1] - rMpcAlphaEff * u_Grad[1,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[0,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[0,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[1,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,2] - rMpcAlphaEff * u_Grad[1,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[0,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[0,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[1,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,3] - rMpcAlphaEff * u_Grad[1,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[0,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[0,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[1,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,4] - rMpcAlphaEff * u_Grad[1,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[0,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[0,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[1,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,5] - rMpcAlphaEff * u_Grad[1,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[0,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[0,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[1,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,0] - rMpcAlphaEff * u_Grad[2,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[1,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[1,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[2,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,1] - rMpcAlphaEff * u_Grad[2,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[1,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[1,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[2,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,2] - rMpcAlphaEff * u_Grad[2,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[1,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[1,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[2,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,3] - rMpcAlphaEff * u_Grad[2,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[1,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[1,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[2,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,4] - rMpcAlphaEff * u_Grad[2,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[1,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[1,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[2,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,5] - rMpcAlphaEff * u_Grad[2,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[1,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[1,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[2,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,0] - rMpcAlphaEff * u_Grad[3,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[2,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[2,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[3,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,1] - rMpcAlphaEff * u_Grad[3,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[2,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[2,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[3,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,2] - rMpcAlphaEff * u_Grad[3,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[2,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[2,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[3,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,3] - rMpcAlphaEff * u_Grad[3,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[2,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[2,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[3,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,4] - rMpcAlphaEff * u_Grad[3,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[2,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[2,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[3,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,5] - rMpcAlphaEff * u_Grad[3,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[2,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[2,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[3,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,0] - rMpcAlphaEff * u_Grad[4,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[3,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[3,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[4,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,1] - rMpcAlphaEff * u_Grad[4,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[3,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[3,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[4,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,2] - rMpcAlphaEff * u_Grad[4,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[3,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[3,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[4,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,3] - rMpcAlphaEff * u_Grad[4,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[3,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[3,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[4,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,4] - rMpcAlphaEff * u_Grad[4,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[3,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[3,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[4,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,5] - rMpcAlphaEff * u_Grad[4,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[3,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[3,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[4,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,0] - rMpcAlphaEff * u_Grad[5,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[4,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[4,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[5,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,1] - rMpcAlphaEff * u_Grad[5,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[4,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[4,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[5,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,2] - rMpcAlphaEff * u_Grad[5,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[4,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[4,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[5,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,3] - rMpcAlphaEff * u_Grad[5,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[4,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[4,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[5,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,4] - rMpcAlphaEff * u_Grad[5,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[4,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[4,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[5,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,5] - rMpcAlphaEff * u_Grad[5,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[4,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[4,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[5,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,0] - rMpcAlphaEff * u_Grad[6,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[5,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[5,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[6,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,1] - rMpcAlphaEff * u_Grad[6,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[5,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[5,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[6,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,2] - rMpcAlphaEff * u_Grad[6,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[5,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[5,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[6,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,3] - rMpcAlphaEff * u_Grad[6,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[5,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[5,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[6,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,4] - rMpcAlphaEff * u_Grad[6,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[5,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[5,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[6,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,5] - rMpcAlphaEff * u_Grad[6,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[5,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[5,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[6,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,0] - rMpcAlphaEff * u_Grad[7,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[6,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[6,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[7,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,1] - rMpcAlphaEff * u_Grad[7,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[6,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[6,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[7,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,2] - rMpcAlphaEff * u_Grad[7,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[6,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[6,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[7,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,3] - rMpcAlphaEff * u_Grad[7,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[6,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[6,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[7,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,4] - rMpcAlphaEff * u_Grad[7,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[6,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[6,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[7,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,5] - rMpcAlphaEff * u_Grad[7,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[6,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[6,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[7,5] := rMpcStepCmd;
rMpcCostPrev := rMpcCostCurr;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS 2 OF 2 (UNROLLED N=8 HORIZON)        *)
(* ======================================================================== *)
rMpcCostCurr := 0.0;

(* --- Pass 2 Forward Prediction Step k=0 -> k=1 --- *)
x_Pred[1,0] := A_Sys[0,0] * x_Pred[0,0] + A_Sys[0,1] * x_Pred[0,1] + A_Sys[0,2] * x_Pred[0,2] + A_Sys[0,3] * x_Pred[0,3] + A_Sys[0,4] * x_Pred[0,4] + A_Sys[0,5] * x_Pred[0,5] + A_Sys[0,6] * x_Pred[0,6] + A_Sys[0,7] * x_Pred[0,7] + B_Sys[0,0] * u_Horiz[0,0] + B_Sys[0,1] * u_Horiz[0,1] + B_Sys[0,2] * u_Horiz[0,2] + B_Sys[0,3] * u_Horiz[0,3] + B_Sys[0,4] * u_Horiz[0,4] + B_Sys[0,5] * u_Horiz[0,5];
x_Pred[1,1] := A_Sys[1,0] * x_Pred[0,0] + A_Sys[1,1] * x_Pred[0,1] + A_Sys[1,2] * x_Pred[0,2] + A_Sys[1,3] * x_Pred[0,3] + A_Sys[1,4] * x_Pred[0,4] + A_Sys[1,5] * x_Pred[0,5] + A_Sys[1,6] * x_Pred[0,6] + A_Sys[1,7] * x_Pred[0,7] + B_Sys[1,0] * u_Horiz[0,0] + B_Sys[1,1] * u_Horiz[0,1] + B_Sys[1,2] * u_Horiz[0,2] + B_Sys[1,3] * u_Horiz[0,3] + B_Sys[1,4] * u_Horiz[0,4] + B_Sys[1,5] * u_Horiz[0,5];
x_Pred[1,2] := A_Sys[2,0] * x_Pred[0,0] + A_Sys[2,1] * x_Pred[0,1] + A_Sys[2,2] * x_Pred[0,2] + A_Sys[2,3] * x_Pred[0,3] + A_Sys[2,4] * x_Pred[0,4] + A_Sys[2,5] * x_Pred[0,5] + A_Sys[2,6] * x_Pred[0,6] + A_Sys[2,7] * x_Pred[0,7] + B_Sys[2,0] * u_Horiz[0,0] + B_Sys[2,1] * u_Horiz[0,1] + B_Sys[2,2] * u_Horiz[0,2] + B_Sys[2,3] * u_Horiz[0,3] + B_Sys[2,4] * u_Horiz[0,4] + B_Sys[2,5] * u_Horiz[0,5];
x_Pred[1,3] := A_Sys[3,0] * x_Pred[0,0] + A_Sys[3,1] * x_Pred[0,1] + A_Sys[3,2] * x_Pred[0,2] + A_Sys[3,3] * x_Pred[0,3] + A_Sys[3,4] * x_Pred[0,4] + A_Sys[3,5] * x_Pred[0,5] + A_Sys[3,6] * x_Pred[0,6] + A_Sys[3,7] * x_Pred[0,7] + B_Sys[3,0] * u_Horiz[0,0] + B_Sys[3,1] * u_Horiz[0,1] + B_Sys[3,2] * u_Horiz[0,2] + B_Sys[3,3] * u_Horiz[0,3] + B_Sys[3,4] * u_Horiz[0,4] + B_Sys[3,5] * u_Horiz[0,5];
x_Pred[1,4] := A_Sys[4,0] * x_Pred[0,0] + A_Sys[4,1] * x_Pred[0,1] + A_Sys[4,2] * x_Pred[0,2] + A_Sys[4,3] * x_Pred[0,3] + A_Sys[4,4] * x_Pred[0,4] + A_Sys[4,5] * x_Pred[0,5] + A_Sys[4,6] * x_Pred[0,6] + A_Sys[4,7] * x_Pred[0,7] + B_Sys[4,0] * u_Horiz[0,0] + B_Sys[4,1] * u_Horiz[0,1] + B_Sys[4,2] * u_Horiz[0,2] + B_Sys[4,3] * u_Horiz[0,3] + B_Sys[4,4] * u_Horiz[0,4] + B_Sys[4,5] * u_Horiz[0,5];
x_Pred[1,5] := A_Sys[5,0] * x_Pred[0,0] + A_Sys[5,1] * x_Pred[0,1] + A_Sys[5,2] * x_Pred[0,2] + A_Sys[5,3] * x_Pred[0,3] + A_Sys[5,4] * x_Pred[0,4] + A_Sys[5,5] * x_Pred[0,5] + A_Sys[5,6] * x_Pred[0,6] + A_Sys[5,7] * x_Pred[0,7] + B_Sys[5,0] * u_Horiz[0,0] + B_Sys[5,1] * u_Horiz[0,1] + B_Sys[5,2] * u_Horiz[0,2] + B_Sys[5,3] * u_Horiz[0,3] + B_Sys[5,4] * u_Horiz[0,4] + B_Sys[5,5] * u_Horiz[0,5];
x_Pred[1,6] := A_Sys[6,0] * x_Pred[0,0] + A_Sys[6,1] * x_Pred[0,1] + A_Sys[6,2] * x_Pred[0,2] + A_Sys[6,3] * x_Pred[0,3] + A_Sys[6,4] * x_Pred[0,4] + A_Sys[6,5] * x_Pred[0,5] + A_Sys[6,6] * x_Pred[0,6] + A_Sys[6,7] * x_Pred[0,7] + B_Sys[6,0] * u_Horiz[0,0] + B_Sys[6,1] * u_Horiz[0,1] + B_Sys[6,2] * u_Horiz[0,2] + B_Sys[6,3] * u_Horiz[0,3] + B_Sys[6,4] * u_Horiz[0,4] + B_Sys[6,5] * u_Horiz[0,5];
x_Pred[1,7] := A_Sys[7,0] * x_Pred[0,0] + A_Sys[7,1] * x_Pred[0,1] + A_Sys[7,2] * x_Pred[0,2] + A_Sys[7,3] * x_Pred[0,3] + A_Sys[7,4] * x_Pred[0,4] + A_Sys[7,5] * x_Pred[0,5] + A_Sys[7,6] * x_Pred[0,6] + A_Sys[7,7] * x_Pred[0,7] + B_Sys[7,0] * u_Horiz[0,0] + B_Sys[7,1] * u_Horiz[0,1] + B_Sys[7,2] * u_Horiz[0,2] + B_Sys[7,3] * u_Horiz[0,3] + B_Sys[7,4] * u_Horiz[0,4] + B_Sys[7,5] * u_Horiz[0,5];
arrMpcErr[0,0] := x_Pred[0,0] - x_Ref[0];
arrMpcErr[0,1] := x_Pred[0,1] - x_Ref[1];
arrMpcErr[0,2] := x_Pred[0,2] - x_Ref[2];
arrMpcErr[0,3] := x_Pred[0,3] - x_Ref[3];
arrMpcErr[0,4] := x_Pred[0,4] - x_Ref[4];
arrMpcErr[0,5] := x_Pred[0,5] - x_Ref[5];
arrMpcErr[0,6] := x_Pred[0,6] - x_Ref[6];
arrMpcErr[0,7] := x_Pred[0,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[0,0] * Q_MPC[0,0] * arrMpcErr[0,0] + arrMpcErr[0,1] * Q_MPC[1,1] * arrMpcErr[0,1] + arrMpcErr[0,2] * Q_MPC[2,2] * arrMpcErr[0,2] + arrMpcErr[0,3] * Q_MPC[3,3] * arrMpcErr[0,3] + arrMpcErr[0,4] * Q_MPC[4,4] * arrMpcErr[0,4] + arrMpcErr[0,5] * Q_MPC[5,5] * arrMpcErr[0,5] + arrMpcErr[0,6] * Q_MPC[6,6] * arrMpcErr[0,6] + arrMpcErr[0,7] * Q_MPC[7,7] * arrMpcErr[0,7] + 2.0 * arrMpcErr[0,5] * Q_MPC[5,6] * arrMpcErr[0,6] + u_Horiz[0,0] * R_MPC[0,0] * u_Horiz[0,0] + u_Horiz[0,1] * R_MPC[1,1] * u_Horiz[0,1] + u_Horiz[0,2] * R_MPC[2,2] * u_Horiz[0,2] + u_Horiz[0,3] * R_MPC[3,3] * u_Horiz[0,3] + u_Horiz[0,4] * R_MPC[4,4] * u_Horiz[0,4] + u_Horiz[0,5] * R_MPC[5,5] * u_Horiz[0,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=1 -> k=2 --- *)
x_Pred[2,0] := A_Sys[0,0] * x_Pred[1,0] + A_Sys[0,1] * x_Pred[1,1] + A_Sys[0,2] * x_Pred[1,2] + A_Sys[0,3] * x_Pred[1,3] + A_Sys[0,4] * x_Pred[1,4] + A_Sys[0,5] * x_Pred[1,5] + A_Sys[0,6] * x_Pred[1,6] + A_Sys[0,7] * x_Pred[1,7] + B_Sys[0,0] * u_Horiz[1,0] + B_Sys[0,1] * u_Horiz[1,1] + B_Sys[0,2] * u_Horiz[1,2] + B_Sys[0,3] * u_Horiz[1,3] + B_Sys[0,4] * u_Horiz[1,4] + B_Sys[0,5] * u_Horiz[1,5];
x_Pred[2,1] := A_Sys[1,0] * x_Pred[1,0] + A_Sys[1,1] * x_Pred[1,1] + A_Sys[1,2] * x_Pred[1,2] + A_Sys[1,3] * x_Pred[1,3] + A_Sys[1,4] * x_Pred[1,4] + A_Sys[1,5] * x_Pred[1,5] + A_Sys[1,6] * x_Pred[1,6] + A_Sys[1,7] * x_Pred[1,7] + B_Sys[1,0] * u_Horiz[1,0] + B_Sys[1,1] * u_Horiz[1,1] + B_Sys[1,2] * u_Horiz[1,2] + B_Sys[1,3] * u_Horiz[1,3] + B_Sys[1,4] * u_Horiz[1,4] + B_Sys[1,5] * u_Horiz[1,5];
x_Pred[2,2] := A_Sys[2,0] * x_Pred[1,0] + A_Sys[2,1] * x_Pred[1,1] + A_Sys[2,2] * x_Pred[1,2] + A_Sys[2,3] * x_Pred[1,3] + A_Sys[2,4] * x_Pred[1,4] + A_Sys[2,5] * x_Pred[1,5] + A_Sys[2,6] * x_Pred[1,6] + A_Sys[2,7] * x_Pred[1,7] + B_Sys[2,0] * u_Horiz[1,0] + B_Sys[2,1] * u_Horiz[1,1] + B_Sys[2,2] * u_Horiz[1,2] + B_Sys[2,3] * u_Horiz[1,3] + B_Sys[2,4] * u_Horiz[1,4] + B_Sys[2,5] * u_Horiz[1,5];
x_Pred[2,3] := A_Sys[3,0] * x_Pred[1,0] + A_Sys[3,1] * x_Pred[1,1] + A_Sys[3,2] * x_Pred[1,2] + A_Sys[3,3] * x_Pred[1,3] + A_Sys[3,4] * x_Pred[1,4] + A_Sys[3,5] * x_Pred[1,5] + A_Sys[3,6] * x_Pred[1,6] + A_Sys[3,7] * x_Pred[1,7] + B_Sys[3,0] * u_Horiz[1,0] + B_Sys[3,1] * u_Horiz[1,1] + B_Sys[3,2] * u_Horiz[1,2] + B_Sys[3,3] * u_Horiz[1,3] + B_Sys[3,4] * u_Horiz[1,4] + B_Sys[3,5] * u_Horiz[1,5];
x_Pred[2,4] := A_Sys[4,0] * x_Pred[1,0] + A_Sys[4,1] * x_Pred[1,1] + A_Sys[4,2] * x_Pred[1,2] + A_Sys[4,3] * x_Pred[1,3] + A_Sys[4,4] * x_Pred[1,4] + A_Sys[4,5] * x_Pred[1,5] + A_Sys[4,6] * x_Pred[1,6] + A_Sys[4,7] * x_Pred[1,7] + B_Sys[4,0] * u_Horiz[1,0] + B_Sys[4,1] * u_Horiz[1,1] + B_Sys[4,2] * u_Horiz[1,2] + B_Sys[4,3] * u_Horiz[1,3] + B_Sys[4,4] * u_Horiz[1,4] + B_Sys[4,5] * u_Horiz[1,5];
x_Pred[2,5] := A_Sys[5,0] * x_Pred[1,0] + A_Sys[5,1] * x_Pred[1,1] + A_Sys[5,2] * x_Pred[1,2] + A_Sys[5,3] * x_Pred[1,3] + A_Sys[5,4] * x_Pred[1,4] + A_Sys[5,5] * x_Pred[1,5] + A_Sys[5,6] * x_Pred[1,6] + A_Sys[5,7] * x_Pred[1,7] + B_Sys[5,0] * u_Horiz[1,0] + B_Sys[5,1] * u_Horiz[1,1] + B_Sys[5,2] * u_Horiz[1,2] + B_Sys[5,3] * u_Horiz[1,3] + B_Sys[5,4] * u_Horiz[1,4] + B_Sys[5,5] * u_Horiz[1,5];
x_Pred[2,6] := A_Sys[6,0] * x_Pred[1,0] + A_Sys[6,1] * x_Pred[1,1] + A_Sys[6,2] * x_Pred[1,2] + A_Sys[6,3] * x_Pred[1,3] + A_Sys[6,4] * x_Pred[1,4] + A_Sys[6,5] * x_Pred[1,5] + A_Sys[6,6] * x_Pred[1,6] + A_Sys[6,7] * x_Pred[1,7] + B_Sys[6,0] * u_Horiz[1,0] + B_Sys[6,1] * u_Horiz[1,1] + B_Sys[6,2] * u_Horiz[1,2] + B_Sys[6,3] * u_Horiz[1,3] + B_Sys[6,4] * u_Horiz[1,4] + B_Sys[6,5] * u_Horiz[1,5];
x_Pred[2,7] := A_Sys[7,0] * x_Pred[1,0] + A_Sys[7,1] * x_Pred[1,1] + A_Sys[7,2] * x_Pred[1,2] + A_Sys[7,3] * x_Pred[1,3] + A_Sys[7,4] * x_Pred[1,4] + A_Sys[7,5] * x_Pred[1,5] + A_Sys[7,6] * x_Pred[1,6] + A_Sys[7,7] * x_Pred[1,7] + B_Sys[7,0] * u_Horiz[1,0] + B_Sys[7,1] * u_Horiz[1,1] + B_Sys[7,2] * u_Horiz[1,2] + B_Sys[7,3] * u_Horiz[1,3] + B_Sys[7,4] * u_Horiz[1,4] + B_Sys[7,5] * u_Horiz[1,5];
arrMpcErr[1,0] := x_Pred[1,0] - x_Ref[0];
arrMpcErr[1,1] := x_Pred[1,1] - x_Ref[1];
arrMpcErr[1,2] := x_Pred[1,2] - x_Ref[2];
arrMpcErr[1,3] := x_Pred[1,3] - x_Ref[3];
arrMpcErr[1,4] := x_Pred[1,4] - x_Ref[4];
arrMpcErr[1,5] := x_Pred[1,5] - x_Ref[5];
arrMpcErr[1,6] := x_Pred[1,6] - x_Ref[6];
arrMpcErr[1,7] := x_Pred[1,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[1,0] * Q_MPC[0,0] * arrMpcErr[1,0] + arrMpcErr[1,1] * Q_MPC[1,1] * arrMpcErr[1,1] + arrMpcErr[1,2] * Q_MPC[2,2] * arrMpcErr[1,2] + arrMpcErr[1,3] * Q_MPC[3,3] * arrMpcErr[1,3] + arrMpcErr[1,4] * Q_MPC[4,4] * arrMpcErr[1,4] + arrMpcErr[1,5] * Q_MPC[5,5] * arrMpcErr[1,5] + arrMpcErr[1,6] * Q_MPC[6,6] * arrMpcErr[1,6] + arrMpcErr[1,7] * Q_MPC[7,7] * arrMpcErr[1,7] + 2.0 * arrMpcErr[1,5] * Q_MPC[5,6] * arrMpcErr[1,6] + u_Horiz[1,0] * R_MPC[0,0] * u_Horiz[1,0] + u_Horiz[1,1] * R_MPC[1,1] * u_Horiz[1,1] + u_Horiz[1,2] * R_MPC[2,2] * u_Horiz[1,2] + u_Horiz[1,3] * R_MPC[3,3] * u_Horiz[1,3] + u_Horiz[1,4] * R_MPC[4,4] * u_Horiz[1,4] + u_Horiz[1,5] * R_MPC[5,5] * u_Horiz[1,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=2 -> k=3 --- *)
x_Pred[3,0] := A_Sys[0,0] * x_Pred[2,0] + A_Sys[0,1] * x_Pred[2,1] + A_Sys[0,2] * x_Pred[2,2] + A_Sys[0,3] * x_Pred[2,3] + A_Sys[0,4] * x_Pred[2,4] + A_Sys[0,5] * x_Pred[2,5] + A_Sys[0,6] * x_Pred[2,6] + A_Sys[0,7] * x_Pred[2,7] + B_Sys[0,0] * u_Horiz[2,0] + B_Sys[0,1] * u_Horiz[2,1] + B_Sys[0,2] * u_Horiz[2,2] + B_Sys[0,3] * u_Horiz[2,3] + B_Sys[0,4] * u_Horiz[2,4] + B_Sys[0,5] * u_Horiz[2,5];
x_Pred[3,1] := A_Sys[1,0] * x_Pred[2,0] + A_Sys[1,1] * x_Pred[2,1] + A_Sys[1,2] * x_Pred[2,2] + A_Sys[1,3] * x_Pred[2,3] + A_Sys[1,4] * x_Pred[2,4] + A_Sys[1,5] * x_Pred[2,5] + A_Sys[1,6] * x_Pred[2,6] + A_Sys[1,7] * x_Pred[2,7] + B_Sys[1,0] * u_Horiz[2,0] + B_Sys[1,1] * u_Horiz[2,1] + B_Sys[1,2] * u_Horiz[2,2] + B_Sys[1,3] * u_Horiz[2,3] + B_Sys[1,4] * u_Horiz[2,4] + B_Sys[1,5] * u_Horiz[2,5];
x_Pred[3,2] := A_Sys[2,0] * x_Pred[2,0] + A_Sys[2,1] * x_Pred[2,1] + A_Sys[2,2] * x_Pred[2,2] + A_Sys[2,3] * x_Pred[2,3] + A_Sys[2,4] * x_Pred[2,4] + A_Sys[2,5] * x_Pred[2,5] + A_Sys[2,6] * x_Pred[2,6] + A_Sys[2,7] * x_Pred[2,7] + B_Sys[2,0] * u_Horiz[2,0] + B_Sys[2,1] * u_Horiz[2,1] + B_Sys[2,2] * u_Horiz[2,2] + B_Sys[2,3] * u_Horiz[2,3] + B_Sys[2,4] * u_Horiz[2,4] + B_Sys[2,5] * u_Horiz[2,5];
x_Pred[3,3] := A_Sys[3,0] * x_Pred[2,0] + A_Sys[3,1] * x_Pred[2,1] + A_Sys[3,2] * x_Pred[2,2] + A_Sys[3,3] * x_Pred[2,3] + A_Sys[3,4] * x_Pred[2,4] + A_Sys[3,5] * x_Pred[2,5] + A_Sys[3,6] * x_Pred[2,6] + A_Sys[3,7] * x_Pred[2,7] + B_Sys[3,0] * u_Horiz[2,0] + B_Sys[3,1] * u_Horiz[2,1] + B_Sys[3,2] * u_Horiz[2,2] + B_Sys[3,3] * u_Horiz[2,3] + B_Sys[3,4] * u_Horiz[2,4] + B_Sys[3,5] * u_Horiz[2,5];
x_Pred[3,4] := A_Sys[4,0] * x_Pred[2,0] + A_Sys[4,1] * x_Pred[2,1] + A_Sys[4,2] * x_Pred[2,2] + A_Sys[4,3] * x_Pred[2,3] + A_Sys[4,4] * x_Pred[2,4] + A_Sys[4,5] * x_Pred[2,5] + A_Sys[4,6] * x_Pred[2,6] + A_Sys[4,7] * x_Pred[2,7] + B_Sys[4,0] * u_Horiz[2,0] + B_Sys[4,1] * u_Horiz[2,1] + B_Sys[4,2] * u_Horiz[2,2] + B_Sys[4,3] * u_Horiz[2,3] + B_Sys[4,4] * u_Horiz[2,4] + B_Sys[4,5] * u_Horiz[2,5];
x_Pred[3,5] := A_Sys[5,0] * x_Pred[2,0] + A_Sys[5,1] * x_Pred[2,1] + A_Sys[5,2] * x_Pred[2,2] + A_Sys[5,3] * x_Pred[2,3] + A_Sys[5,4] * x_Pred[2,4] + A_Sys[5,5] * x_Pred[2,5] + A_Sys[5,6] * x_Pred[2,6] + A_Sys[5,7] * x_Pred[2,7] + B_Sys[5,0] * u_Horiz[2,0] + B_Sys[5,1] * u_Horiz[2,1] + B_Sys[5,2] * u_Horiz[2,2] + B_Sys[5,3] * u_Horiz[2,3] + B_Sys[5,4] * u_Horiz[2,4] + B_Sys[5,5] * u_Horiz[2,5];
x_Pred[3,6] := A_Sys[6,0] * x_Pred[2,0] + A_Sys[6,1] * x_Pred[2,1] + A_Sys[6,2] * x_Pred[2,2] + A_Sys[6,3] * x_Pred[2,3] + A_Sys[6,4] * x_Pred[2,4] + A_Sys[6,5] * x_Pred[2,5] + A_Sys[6,6] * x_Pred[2,6] + A_Sys[6,7] * x_Pred[2,7] + B_Sys[6,0] * u_Horiz[2,0] + B_Sys[6,1] * u_Horiz[2,1] + B_Sys[6,2] * u_Horiz[2,2] + B_Sys[6,3] * u_Horiz[2,3] + B_Sys[6,4] * u_Horiz[2,4] + B_Sys[6,5] * u_Horiz[2,5];
x_Pred[3,7] := A_Sys[7,0] * x_Pred[2,0] + A_Sys[7,1] * x_Pred[2,1] + A_Sys[7,2] * x_Pred[2,2] + A_Sys[7,3] * x_Pred[2,3] + A_Sys[7,4] * x_Pred[2,4] + A_Sys[7,5] * x_Pred[2,5] + A_Sys[7,6] * x_Pred[2,6] + A_Sys[7,7] * x_Pred[2,7] + B_Sys[7,0] * u_Horiz[2,0] + B_Sys[7,1] * u_Horiz[2,1] + B_Sys[7,2] * u_Horiz[2,2] + B_Sys[7,3] * u_Horiz[2,3] + B_Sys[7,4] * u_Horiz[2,4] + B_Sys[7,5] * u_Horiz[2,5];
arrMpcErr[2,0] := x_Pred[2,0] - x_Ref[0];
arrMpcErr[2,1] := x_Pred[2,1] - x_Ref[1];
arrMpcErr[2,2] := x_Pred[2,2] - x_Ref[2];
arrMpcErr[2,3] := x_Pred[2,3] - x_Ref[3];
arrMpcErr[2,4] := x_Pred[2,4] - x_Ref[4];
arrMpcErr[2,5] := x_Pred[2,5] - x_Ref[5];
arrMpcErr[2,6] := x_Pred[2,6] - x_Ref[6];
arrMpcErr[2,7] := x_Pred[2,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[2,0] * Q_MPC[0,0] * arrMpcErr[2,0] + arrMpcErr[2,1] * Q_MPC[1,1] * arrMpcErr[2,1] + arrMpcErr[2,2] * Q_MPC[2,2] * arrMpcErr[2,2] + arrMpcErr[2,3] * Q_MPC[3,3] * arrMpcErr[2,3] + arrMpcErr[2,4] * Q_MPC[4,4] * arrMpcErr[2,4] + arrMpcErr[2,5] * Q_MPC[5,5] * arrMpcErr[2,5] + arrMpcErr[2,6] * Q_MPC[6,6] * arrMpcErr[2,6] + arrMpcErr[2,7] * Q_MPC[7,7] * arrMpcErr[2,7] + 2.0 * arrMpcErr[2,5] * Q_MPC[5,6] * arrMpcErr[2,6] + u_Horiz[2,0] * R_MPC[0,0] * u_Horiz[2,0] + u_Horiz[2,1] * R_MPC[1,1] * u_Horiz[2,1] + u_Horiz[2,2] * R_MPC[2,2] * u_Horiz[2,2] + u_Horiz[2,3] * R_MPC[3,3] * u_Horiz[2,3] + u_Horiz[2,4] * R_MPC[4,4] * u_Horiz[2,4] + u_Horiz[2,5] * R_MPC[5,5] * u_Horiz[2,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=3 -> k=4 --- *)
x_Pred[4,0] := A_Sys[0,0] * x_Pred[3,0] + A_Sys[0,1] * x_Pred[3,1] + A_Sys[0,2] * x_Pred[3,2] + A_Sys[0,3] * x_Pred[3,3] + A_Sys[0,4] * x_Pred[3,4] + A_Sys[0,5] * x_Pred[3,5] + A_Sys[0,6] * x_Pred[3,6] + A_Sys[0,7] * x_Pred[3,7] + B_Sys[0,0] * u_Horiz[3,0] + B_Sys[0,1] * u_Horiz[3,1] + B_Sys[0,2] * u_Horiz[3,2] + B_Sys[0,3] * u_Horiz[3,3] + B_Sys[0,4] * u_Horiz[3,4] + B_Sys[0,5] * u_Horiz[3,5];
x_Pred[4,1] := A_Sys[1,0] * x_Pred[3,0] + A_Sys[1,1] * x_Pred[3,1] + A_Sys[1,2] * x_Pred[3,2] + A_Sys[1,3] * x_Pred[3,3] + A_Sys[1,4] * x_Pred[3,4] + A_Sys[1,5] * x_Pred[3,5] + A_Sys[1,6] * x_Pred[3,6] + A_Sys[1,7] * x_Pred[3,7] + B_Sys[1,0] * u_Horiz[3,0] + B_Sys[1,1] * u_Horiz[3,1] + B_Sys[1,2] * u_Horiz[3,2] + B_Sys[1,3] * u_Horiz[3,3] + B_Sys[1,4] * u_Horiz[3,4] + B_Sys[1,5] * u_Horiz[3,5];
x_Pred[4,2] := A_Sys[2,0] * x_Pred[3,0] + A_Sys[2,1] * x_Pred[3,1] + A_Sys[2,2] * x_Pred[3,2] + A_Sys[2,3] * x_Pred[3,3] + A_Sys[2,4] * x_Pred[3,4] + A_Sys[2,5] * x_Pred[3,5] + A_Sys[2,6] * x_Pred[3,6] + A_Sys[2,7] * x_Pred[3,7] + B_Sys[2,0] * u_Horiz[3,0] + B_Sys[2,1] * u_Horiz[3,1] + B_Sys[2,2] * u_Horiz[3,2] + B_Sys[2,3] * u_Horiz[3,3] + B_Sys[2,4] * u_Horiz[3,4] + B_Sys[2,5] * u_Horiz[3,5];
x_Pred[4,3] := A_Sys[3,0] * x_Pred[3,0] + A_Sys[3,1] * x_Pred[3,1] + A_Sys[3,2] * x_Pred[3,2] + A_Sys[3,3] * x_Pred[3,3] + A_Sys[3,4] * x_Pred[3,4] + A_Sys[3,5] * x_Pred[3,5] + A_Sys[3,6] * x_Pred[3,6] + A_Sys[3,7] * x_Pred[3,7] + B_Sys[3,0] * u_Horiz[3,0] + B_Sys[3,1] * u_Horiz[3,1] + B_Sys[3,2] * u_Horiz[3,2] + B_Sys[3,3] * u_Horiz[3,3] + B_Sys[3,4] * u_Horiz[3,4] + B_Sys[3,5] * u_Horiz[3,5];
x_Pred[4,4] := A_Sys[4,0] * x_Pred[3,0] + A_Sys[4,1] * x_Pred[3,1] + A_Sys[4,2] * x_Pred[3,2] + A_Sys[4,3] * x_Pred[3,3] + A_Sys[4,4] * x_Pred[3,4] + A_Sys[4,5] * x_Pred[3,5] + A_Sys[4,6] * x_Pred[3,6] + A_Sys[4,7] * x_Pred[3,7] + B_Sys[4,0] * u_Horiz[3,0] + B_Sys[4,1] * u_Horiz[3,1] + B_Sys[4,2] * u_Horiz[3,2] + B_Sys[4,3] * u_Horiz[3,3] + B_Sys[4,4] * u_Horiz[3,4] + B_Sys[4,5] * u_Horiz[3,5];
x_Pred[4,5] := A_Sys[5,0] * x_Pred[3,0] + A_Sys[5,1] * x_Pred[3,1] + A_Sys[5,2] * x_Pred[3,2] + A_Sys[5,3] * x_Pred[3,3] + A_Sys[5,4] * x_Pred[3,4] + A_Sys[5,5] * x_Pred[3,5] + A_Sys[5,6] * x_Pred[3,6] + A_Sys[5,7] * x_Pred[3,7] + B_Sys[5,0] * u_Horiz[3,0] + B_Sys[5,1] * u_Horiz[3,1] + B_Sys[5,2] * u_Horiz[3,2] + B_Sys[5,3] * u_Horiz[3,3] + B_Sys[5,4] * u_Horiz[3,4] + B_Sys[5,5] * u_Horiz[3,5];
x_Pred[4,6] := A_Sys[6,0] * x_Pred[3,0] + A_Sys[6,1] * x_Pred[3,1] + A_Sys[6,2] * x_Pred[3,2] + A_Sys[6,3] * x_Pred[3,3] + A_Sys[6,4] * x_Pred[3,4] + A_Sys[6,5] * x_Pred[3,5] + A_Sys[6,6] * x_Pred[3,6] + A_Sys[6,7] * x_Pred[3,7] + B_Sys[6,0] * u_Horiz[3,0] + B_Sys[6,1] * u_Horiz[3,1] + B_Sys[6,2] * u_Horiz[3,2] + B_Sys[6,3] * u_Horiz[3,3] + B_Sys[6,4] * u_Horiz[3,4] + B_Sys[6,5] * u_Horiz[3,5];
x_Pred[4,7] := A_Sys[7,0] * x_Pred[3,0] + A_Sys[7,1] * x_Pred[3,1] + A_Sys[7,2] * x_Pred[3,2] + A_Sys[7,3] * x_Pred[3,3] + A_Sys[7,4] * x_Pred[3,4] + A_Sys[7,5] * x_Pred[3,5] + A_Sys[7,6] * x_Pred[3,6] + A_Sys[7,7] * x_Pred[3,7] + B_Sys[7,0] * u_Horiz[3,0] + B_Sys[7,1] * u_Horiz[3,1] + B_Sys[7,2] * u_Horiz[3,2] + B_Sys[7,3] * u_Horiz[3,3] + B_Sys[7,4] * u_Horiz[3,4] + B_Sys[7,5] * u_Horiz[3,5];
arrMpcErr[3,0] := x_Pred[3,0] - x_Ref[0];
arrMpcErr[3,1] := x_Pred[3,1] - x_Ref[1];
arrMpcErr[3,2] := x_Pred[3,2] - x_Ref[2];
arrMpcErr[3,3] := x_Pred[3,3] - x_Ref[3];
arrMpcErr[3,4] := x_Pred[3,4] - x_Ref[4];
arrMpcErr[3,5] := x_Pred[3,5] - x_Ref[5];
arrMpcErr[3,6] := x_Pred[3,6] - x_Ref[6];
arrMpcErr[3,7] := x_Pred[3,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[3,0] * Q_MPC[0,0] * arrMpcErr[3,0] + arrMpcErr[3,1] * Q_MPC[1,1] * arrMpcErr[3,1] + arrMpcErr[3,2] * Q_MPC[2,2] * arrMpcErr[3,2] + arrMpcErr[3,3] * Q_MPC[3,3] * arrMpcErr[3,3] + arrMpcErr[3,4] * Q_MPC[4,4] * arrMpcErr[3,4] + arrMpcErr[3,5] * Q_MPC[5,5] * arrMpcErr[3,5] + arrMpcErr[3,6] * Q_MPC[6,6] * arrMpcErr[3,6] + arrMpcErr[3,7] * Q_MPC[7,7] * arrMpcErr[3,7] + 2.0 * arrMpcErr[3,5] * Q_MPC[5,6] * arrMpcErr[3,6] + u_Horiz[3,0] * R_MPC[0,0] * u_Horiz[3,0] + u_Horiz[3,1] * R_MPC[1,1] * u_Horiz[3,1] + u_Horiz[3,2] * R_MPC[2,2] * u_Horiz[3,2] + u_Horiz[3,3] * R_MPC[3,3] * u_Horiz[3,3] + u_Horiz[3,4] * R_MPC[4,4] * u_Horiz[3,4] + u_Horiz[3,5] * R_MPC[5,5] * u_Horiz[3,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=4 -> k=5 --- *)
x_Pred[5,0] := A_Sys[0,0] * x_Pred[4,0] + A_Sys[0,1] * x_Pred[4,1] + A_Sys[0,2] * x_Pred[4,2] + A_Sys[0,3] * x_Pred[4,3] + A_Sys[0,4] * x_Pred[4,4] + A_Sys[0,5] * x_Pred[4,5] + A_Sys[0,6] * x_Pred[4,6] + A_Sys[0,7] * x_Pred[4,7] + B_Sys[0,0] * u_Horiz[4,0] + B_Sys[0,1] * u_Horiz[4,1] + B_Sys[0,2] * u_Horiz[4,2] + B_Sys[0,3] * u_Horiz[4,3] + B_Sys[0,4] * u_Horiz[4,4] + B_Sys[0,5] * u_Horiz[4,5];
x_Pred[5,1] := A_Sys[1,0] * x_Pred[4,0] + A_Sys[1,1] * x_Pred[4,1] + A_Sys[1,2] * x_Pred[4,2] + A_Sys[1,3] * x_Pred[4,3] + A_Sys[1,4] * x_Pred[4,4] + A_Sys[1,5] * x_Pred[4,5] + A_Sys[1,6] * x_Pred[4,6] + A_Sys[1,7] * x_Pred[4,7] + B_Sys[1,0] * u_Horiz[4,0] + B_Sys[1,1] * u_Horiz[4,1] + B_Sys[1,2] * u_Horiz[4,2] + B_Sys[1,3] * u_Horiz[4,3] + B_Sys[1,4] * u_Horiz[4,4] + B_Sys[1,5] * u_Horiz[4,5];
x_Pred[5,2] := A_Sys[2,0] * x_Pred[4,0] + A_Sys[2,1] * x_Pred[4,1] + A_Sys[2,2] * x_Pred[4,2] + A_Sys[2,3] * x_Pred[4,3] + A_Sys[2,4] * x_Pred[4,4] + A_Sys[2,5] * x_Pred[4,5] + A_Sys[2,6] * x_Pred[4,6] + A_Sys[2,7] * x_Pred[4,7] + B_Sys[2,0] * u_Horiz[4,0] + B_Sys[2,1] * u_Horiz[4,1] + B_Sys[2,2] * u_Horiz[4,2] + B_Sys[2,3] * u_Horiz[4,3] + B_Sys[2,4] * u_Horiz[4,4] + B_Sys[2,5] * u_Horiz[4,5];
x_Pred[5,3] := A_Sys[3,0] * x_Pred[4,0] + A_Sys[3,1] * x_Pred[4,1] + A_Sys[3,2] * x_Pred[4,2] + A_Sys[3,3] * x_Pred[4,3] + A_Sys[3,4] * x_Pred[4,4] + A_Sys[3,5] * x_Pred[4,5] + A_Sys[3,6] * x_Pred[4,6] + A_Sys[3,7] * x_Pred[4,7] + B_Sys[3,0] * u_Horiz[4,0] + B_Sys[3,1] * u_Horiz[4,1] + B_Sys[3,2] * u_Horiz[4,2] + B_Sys[3,3] * u_Horiz[4,3] + B_Sys[3,4] * u_Horiz[4,4] + B_Sys[3,5] * u_Horiz[4,5];
x_Pred[5,4] := A_Sys[4,0] * x_Pred[4,0] + A_Sys[4,1] * x_Pred[4,1] + A_Sys[4,2] * x_Pred[4,2] + A_Sys[4,3] * x_Pred[4,3] + A_Sys[4,4] * x_Pred[4,4] + A_Sys[4,5] * x_Pred[4,5] + A_Sys[4,6] * x_Pred[4,6] + A_Sys[4,7] * x_Pred[4,7] + B_Sys[4,0] * u_Horiz[4,0] + B_Sys[4,1] * u_Horiz[4,1] + B_Sys[4,2] * u_Horiz[4,2] + B_Sys[4,3] * u_Horiz[4,3] + B_Sys[4,4] * u_Horiz[4,4] + B_Sys[4,5] * u_Horiz[4,5];
x_Pred[5,5] := A_Sys[5,0] * x_Pred[4,0] + A_Sys[5,1] * x_Pred[4,1] + A_Sys[5,2] * x_Pred[4,2] + A_Sys[5,3] * x_Pred[4,3] + A_Sys[5,4] * x_Pred[4,4] + A_Sys[5,5] * x_Pred[4,5] + A_Sys[5,6] * x_Pred[4,6] + A_Sys[5,7] * x_Pred[4,7] + B_Sys[5,0] * u_Horiz[4,0] + B_Sys[5,1] * u_Horiz[4,1] + B_Sys[5,2] * u_Horiz[4,2] + B_Sys[5,3] * u_Horiz[4,3] + B_Sys[5,4] * u_Horiz[4,4] + B_Sys[5,5] * u_Horiz[4,5];
x_Pred[5,6] := A_Sys[6,0] * x_Pred[4,0] + A_Sys[6,1] * x_Pred[4,1] + A_Sys[6,2] * x_Pred[4,2] + A_Sys[6,3] * x_Pred[4,3] + A_Sys[6,4] * x_Pred[4,4] + A_Sys[6,5] * x_Pred[4,5] + A_Sys[6,6] * x_Pred[4,6] + A_Sys[6,7] * x_Pred[4,7] + B_Sys[6,0] * u_Horiz[4,0] + B_Sys[6,1] * u_Horiz[4,1] + B_Sys[6,2] * u_Horiz[4,2] + B_Sys[6,3] * u_Horiz[4,3] + B_Sys[6,4] * u_Horiz[4,4] + B_Sys[6,5] * u_Horiz[4,5];
x_Pred[5,7] := A_Sys[7,0] * x_Pred[4,0] + A_Sys[7,1] * x_Pred[4,1] + A_Sys[7,2] * x_Pred[4,2] + A_Sys[7,3] * x_Pred[4,3] + A_Sys[7,4] * x_Pred[4,4] + A_Sys[7,5] * x_Pred[4,5] + A_Sys[7,6] * x_Pred[4,6] + A_Sys[7,7] * x_Pred[4,7] + B_Sys[7,0] * u_Horiz[4,0] + B_Sys[7,1] * u_Horiz[4,1] + B_Sys[7,2] * u_Horiz[4,2] + B_Sys[7,3] * u_Horiz[4,3] + B_Sys[7,4] * u_Horiz[4,4] + B_Sys[7,5] * u_Horiz[4,5];
arrMpcErr[4,0] := x_Pred[4,0] - x_Ref[0];
arrMpcErr[4,1] := x_Pred[4,1] - x_Ref[1];
arrMpcErr[4,2] := x_Pred[4,2] - x_Ref[2];
arrMpcErr[4,3] := x_Pred[4,3] - x_Ref[3];
arrMpcErr[4,4] := x_Pred[4,4] - x_Ref[4];
arrMpcErr[4,5] := x_Pred[4,5] - x_Ref[5];
arrMpcErr[4,6] := x_Pred[4,6] - x_Ref[6];
arrMpcErr[4,7] := x_Pred[4,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[4,0] * Q_MPC[0,0] * arrMpcErr[4,0] + arrMpcErr[4,1] * Q_MPC[1,1] * arrMpcErr[4,1] + arrMpcErr[4,2] * Q_MPC[2,2] * arrMpcErr[4,2] + arrMpcErr[4,3] * Q_MPC[3,3] * arrMpcErr[4,3] + arrMpcErr[4,4] * Q_MPC[4,4] * arrMpcErr[4,4] + arrMpcErr[4,5] * Q_MPC[5,5] * arrMpcErr[4,5] + arrMpcErr[4,6] * Q_MPC[6,6] * arrMpcErr[4,6] + arrMpcErr[4,7] * Q_MPC[7,7] * arrMpcErr[4,7] + 2.0 * arrMpcErr[4,5] * Q_MPC[5,6] * arrMpcErr[4,6] + u_Horiz[4,0] * R_MPC[0,0] * u_Horiz[4,0] + u_Horiz[4,1] * R_MPC[1,1] * u_Horiz[4,1] + u_Horiz[4,2] * R_MPC[2,2] * u_Horiz[4,2] + u_Horiz[4,3] * R_MPC[3,3] * u_Horiz[4,3] + u_Horiz[4,4] * R_MPC[4,4] * u_Horiz[4,4] + u_Horiz[4,5] * R_MPC[5,5] * u_Horiz[4,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=5 -> k=6 --- *)
x_Pred[6,0] := A_Sys[0,0] * x_Pred[5,0] + A_Sys[0,1] * x_Pred[5,1] + A_Sys[0,2] * x_Pred[5,2] + A_Sys[0,3] * x_Pred[5,3] + A_Sys[0,4] * x_Pred[5,4] + A_Sys[0,5] * x_Pred[5,5] + A_Sys[0,6] * x_Pred[5,6] + A_Sys[0,7] * x_Pred[5,7] + B_Sys[0,0] * u_Horiz[5,0] + B_Sys[0,1] * u_Horiz[5,1] + B_Sys[0,2] * u_Horiz[5,2] + B_Sys[0,3] * u_Horiz[5,3] + B_Sys[0,4] * u_Horiz[5,4] + B_Sys[0,5] * u_Horiz[5,5];
x_Pred[6,1] := A_Sys[1,0] * x_Pred[5,0] + A_Sys[1,1] * x_Pred[5,1] + A_Sys[1,2] * x_Pred[5,2] + A_Sys[1,3] * x_Pred[5,3] + A_Sys[1,4] * x_Pred[5,4] + A_Sys[1,5] * x_Pred[5,5] + A_Sys[1,6] * x_Pred[5,6] + A_Sys[1,7] * x_Pred[5,7] + B_Sys[1,0] * u_Horiz[5,0] + B_Sys[1,1] * u_Horiz[5,1] + B_Sys[1,2] * u_Horiz[5,2] + B_Sys[1,3] * u_Horiz[5,3] + B_Sys[1,4] * u_Horiz[5,4] + B_Sys[1,5] * u_Horiz[5,5];
x_Pred[6,2] := A_Sys[2,0] * x_Pred[5,0] + A_Sys[2,1] * x_Pred[5,1] + A_Sys[2,2] * x_Pred[5,2] + A_Sys[2,3] * x_Pred[5,3] + A_Sys[2,4] * x_Pred[5,4] + A_Sys[2,5] * x_Pred[5,5] + A_Sys[2,6] * x_Pred[5,6] + A_Sys[2,7] * x_Pred[5,7] + B_Sys[2,0] * u_Horiz[5,0] + B_Sys[2,1] * u_Horiz[5,1] + B_Sys[2,2] * u_Horiz[5,2] + B_Sys[2,3] * u_Horiz[5,3] + B_Sys[2,4] * u_Horiz[5,4] + B_Sys[2,5] * u_Horiz[5,5];
x_Pred[6,3] := A_Sys[3,0] * x_Pred[5,0] + A_Sys[3,1] * x_Pred[5,1] + A_Sys[3,2] * x_Pred[5,2] + A_Sys[3,3] * x_Pred[5,3] + A_Sys[3,4] * x_Pred[5,4] + A_Sys[3,5] * x_Pred[5,5] + A_Sys[3,6] * x_Pred[5,6] + A_Sys[3,7] * x_Pred[5,7] + B_Sys[3,0] * u_Horiz[5,0] + B_Sys[3,1] * u_Horiz[5,1] + B_Sys[3,2] * u_Horiz[5,2] + B_Sys[3,3] * u_Horiz[5,3] + B_Sys[3,4] * u_Horiz[5,4] + B_Sys[3,5] * u_Horiz[5,5];
x_Pred[6,4] := A_Sys[4,0] * x_Pred[5,0] + A_Sys[4,1] * x_Pred[5,1] + A_Sys[4,2] * x_Pred[5,2] + A_Sys[4,3] * x_Pred[5,3] + A_Sys[4,4] * x_Pred[5,4] + A_Sys[4,5] * x_Pred[5,5] + A_Sys[4,6] * x_Pred[5,6] + A_Sys[4,7] * x_Pred[5,7] + B_Sys[4,0] * u_Horiz[5,0] + B_Sys[4,1] * u_Horiz[5,1] + B_Sys[4,2] * u_Horiz[5,2] + B_Sys[4,3] * u_Horiz[5,3] + B_Sys[4,4] * u_Horiz[5,4] + B_Sys[4,5] * u_Horiz[5,5];
x_Pred[6,5] := A_Sys[5,0] * x_Pred[5,0] + A_Sys[5,1] * x_Pred[5,1] + A_Sys[5,2] * x_Pred[5,2] + A_Sys[5,3] * x_Pred[5,3] + A_Sys[5,4] * x_Pred[5,4] + A_Sys[5,5] * x_Pred[5,5] + A_Sys[5,6] * x_Pred[5,6] + A_Sys[5,7] * x_Pred[5,7] + B_Sys[5,0] * u_Horiz[5,0] + B_Sys[5,1] * u_Horiz[5,1] + B_Sys[5,2] * u_Horiz[5,2] + B_Sys[5,3] * u_Horiz[5,3] + B_Sys[5,4] * u_Horiz[5,4] + B_Sys[5,5] * u_Horiz[5,5];
x_Pred[6,6] := A_Sys[6,0] * x_Pred[5,0] + A_Sys[6,1] * x_Pred[5,1] + A_Sys[6,2] * x_Pred[5,2] + A_Sys[6,3] * x_Pred[5,3] + A_Sys[6,4] * x_Pred[5,4] + A_Sys[6,5] * x_Pred[5,5] + A_Sys[6,6] * x_Pred[5,6] + A_Sys[6,7] * x_Pred[5,7] + B_Sys[6,0] * u_Horiz[5,0] + B_Sys[6,1] * u_Horiz[5,1] + B_Sys[6,2] * u_Horiz[5,2] + B_Sys[6,3] * u_Horiz[5,3] + B_Sys[6,4] * u_Horiz[5,4] + B_Sys[6,5] * u_Horiz[5,5];
x_Pred[6,7] := A_Sys[7,0] * x_Pred[5,0] + A_Sys[7,1] * x_Pred[5,1] + A_Sys[7,2] * x_Pred[5,2] + A_Sys[7,3] * x_Pred[5,3] + A_Sys[7,4] * x_Pred[5,4] + A_Sys[7,5] * x_Pred[5,5] + A_Sys[7,6] * x_Pred[5,6] + A_Sys[7,7] * x_Pred[5,7] + B_Sys[7,0] * u_Horiz[5,0] + B_Sys[7,1] * u_Horiz[5,1] + B_Sys[7,2] * u_Horiz[5,2] + B_Sys[7,3] * u_Horiz[5,3] + B_Sys[7,4] * u_Horiz[5,4] + B_Sys[7,5] * u_Horiz[5,5];
arrMpcErr[5,0] := x_Pred[5,0] - x_Ref[0];
arrMpcErr[5,1] := x_Pred[5,1] - x_Ref[1];
arrMpcErr[5,2] := x_Pred[5,2] - x_Ref[2];
arrMpcErr[5,3] := x_Pred[5,3] - x_Ref[3];
arrMpcErr[5,4] := x_Pred[5,4] - x_Ref[4];
arrMpcErr[5,5] := x_Pred[5,5] - x_Ref[5];
arrMpcErr[5,6] := x_Pred[5,6] - x_Ref[6];
arrMpcErr[5,7] := x_Pred[5,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[5,0] * Q_MPC[0,0] * arrMpcErr[5,0] + arrMpcErr[5,1] * Q_MPC[1,1] * arrMpcErr[5,1] + arrMpcErr[5,2] * Q_MPC[2,2] * arrMpcErr[5,2] + arrMpcErr[5,3] * Q_MPC[3,3] * arrMpcErr[5,3] + arrMpcErr[5,4] * Q_MPC[4,4] * arrMpcErr[5,4] + arrMpcErr[5,5] * Q_MPC[5,5] * arrMpcErr[5,5] + arrMpcErr[5,6] * Q_MPC[6,6] * arrMpcErr[5,6] + arrMpcErr[5,7] * Q_MPC[7,7] * arrMpcErr[5,7] + 2.0 * arrMpcErr[5,5] * Q_MPC[5,6] * arrMpcErr[5,6] + u_Horiz[5,0] * R_MPC[0,0] * u_Horiz[5,0] + u_Horiz[5,1] * R_MPC[1,1] * u_Horiz[5,1] + u_Horiz[5,2] * R_MPC[2,2] * u_Horiz[5,2] + u_Horiz[5,3] * R_MPC[3,3] * u_Horiz[5,3] + u_Horiz[5,4] * R_MPC[4,4] * u_Horiz[5,4] + u_Horiz[5,5] * R_MPC[5,5] * u_Horiz[5,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=6 -> k=7 --- *)
x_Pred[7,0] := A_Sys[0,0] * x_Pred[6,0] + A_Sys[0,1] * x_Pred[6,1] + A_Sys[0,2] * x_Pred[6,2] + A_Sys[0,3] * x_Pred[6,3] + A_Sys[0,4] * x_Pred[6,4] + A_Sys[0,5] * x_Pred[6,5] + A_Sys[0,6] * x_Pred[6,6] + A_Sys[0,7] * x_Pred[6,7] + B_Sys[0,0] * u_Horiz[6,0] + B_Sys[0,1] * u_Horiz[6,1] + B_Sys[0,2] * u_Horiz[6,2] + B_Sys[0,3] * u_Horiz[6,3] + B_Sys[0,4] * u_Horiz[6,4] + B_Sys[0,5] * u_Horiz[6,5];
x_Pred[7,1] := A_Sys[1,0] * x_Pred[6,0] + A_Sys[1,1] * x_Pred[6,1] + A_Sys[1,2] * x_Pred[6,2] + A_Sys[1,3] * x_Pred[6,3] + A_Sys[1,4] * x_Pred[6,4] + A_Sys[1,5] * x_Pred[6,5] + A_Sys[1,6] * x_Pred[6,6] + A_Sys[1,7] * x_Pred[6,7] + B_Sys[1,0] * u_Horiz[6,0] + B_Sys[1,1] * u_Horiz[6,1] + B_Sys[1,2] * u_Horiz[6,2] + B_Sys[1,3] * u_Horiz[6,3] + B_Sys[1,4] * u_Horiz[6,4] + B_Sys[1,5] * u_Horiz[6,5];
x_Pred[7,2] := A_Sys[2,0] * x_Pred[6,0] + A_Sys[2,1] * x_Pred[6,1] + A_Sys[2,2] * x_Pred[6,2] + A_Sys[2,3] * x_Pred[6,3] + A_Sys[2,4] * x_Pred[6,4] + A_Sys[2,5] * x_Pred[6,5] + A_Sys[2,6] * x_Pred[6,6] + A_Sys[2,7] * x_Pred[6,7] + B_Sys[2,0] * u_Horiz[6,0] + B_Sys[2,1] * u_Horiz[6,1] + B_Sys[2,2] * u_Horiz[6,2] + B_Sys[2,3] * u_Horiz[6,3] + B_Sys[2,4] * u_Horiz[6,4] + B_Sys[2,5] * u_Horiz[6,5];
x_Pred[7,3] := A_Sys[3,0] * x_Pred[6,0] + A_Sys[3,1] * x_Pred[6,1] + A_Sys[3,2] * x_Pred[6,2] + A_Sys[3,3] * x_Pred[6,3] + A_Sys[3,4] * x_Pred[6,4] + A_Sys[3,5] * x_Pred[6,5] + A_Sys[3,6] * x_Pred[6,6] + A_Sys[3,7] * x_Pred[6,7] + B_Sys[3,0] * u_Horiz[6,0] + B_Sys[3,1] * u_Horiz[6,1] + B_Sys[3,2] * u_Horiz[6,2] + B_Sys[3,3] * u_Horiz[6,3] + B_Sys[3,4] * u_Horiz[6,4] + B_Sys[3,5] * u_Horiz[6,5];
x_Pred[7,4] := A_Sys[4,0] * x_Pred[6,0] + A_Sys[4,1] * x_Pred[6,1] + A_Sys[4,2] * x_Pred[6,2] + A_Sys[4,3] * x_Pred[6,3] + A_Sys[4,4] * x_Pred[6,4] + A_Sys[4,5] * x_Pred[6,5] + A_Sys[4,6] * x_Pred[6,6] + A_Sys[4,7] * x_Pred[6,7] + B_Sys[4,0] * u_Horiz[6,0] + B_Sys[4,1] * u_Horiz[6,1] + B_Sys[4,2] * u_Horiz[6,2] + B_Sys[4,3] * u_Horiz[6,3] + B_Sys[4,4] * u_Horiz[6,4] + B_Sys[4,5] * u_Horiz[6,5];
x_Pred[7,5] := A_Sys[5,0] * x_Pred[6,0] + A_Sys[5,1] * x_Pred[6,1] + A_Sys[5,2] * x_Pred[6,2] + A_Sys[5,3] * x_Pred[6,3] + A_Sys[5,4] * x_Pred[6,4] + A_Sys[5,5] * x_Pred[6,5] + A_Sys[5,6] * x_Pred[6,6] + A_Sys[5,7] * x_Pred[6,7] + B_Sys[5,0] * u_Horiz[6,0] + B_Sys[5,1] * u_Horiz[6,1] + B_Sys[5,2] * u_Horiz[6,2] + B_Sys[5,3] * u_Horiz[6,3] + B_Sys[5,4] * u_Horiz[6,4] + B_Sys[5,5] * u_Horiz[6,5];
x_Pred[7,6] := A_Sys[6,0] * x_Pred[6,0] + A_Sys[6,1] * x_Pred[6,1] + A_Sys[6,2] * x_Pred[6,2] + A_Sys[6,3] * x_Pred[6,3] + A_Sys[6,4] * x_Pred[6,4] + A_Sys[6,5] * x_Pred[6,5] + A_Sys[6,6] * x_Pred[6,6] + A_Sys[6,7] * x_Pred[6,7] + B_Sys[6,0] * u_Horiz[6,0] + B_Sys[6,1] * u_Horiz[6,1] + B_Sys[6,2] * u_Horiz[6,2] + B_Sys[6,3] * u_Horiz[6,3] + B_Sys[6,4] * u_Horiz[6,4] + B_Sys[6,5] * u_Horiz[6,5];
x_Pred[7,7] := A_Sys[7,0] * x_Pred[6,0] + A_Sys[7,1] * x_Pred[6,1] + A_Sys[7,2] * x_Pred[6,2] + A_Sys[7,3] * x_Pred[6,3] + A_Sys[7,4] * x_Pred[6,4] + A_Sys[7,5] * x_Pred[6,5] + A_Sys[7,6] * x_Pred[6,6] + A_Sys[7,7] * x_Pred[6,7] + B_Sys[7,0] * u_Horiz[6,0] + B_Sys[7,1] * u_Horiz[6,1] + B_Sys[7,2] * u_Horiz[6,2] + B_Sys[7,3] * u_Horiz[6,3] + B_Sys[7,4] * u_Horiz[6,4] + B_Sys[7,5] * u_Horiz[6,5];
arrMpcErr[6,0] := x_Pred[6,0] - x_Ref[0];
arrMpcErr[6,1] := x_Pred[6,1] - x_Ref[1];
arrMpcErr[6,2] := x_Pred[6,2] - x_Ref[2];
arrMpcErr[6,3] := x_Pred[6,3] - x_Ref[3];
arrMpcErr[6,4] := x_Pred[6,4] - x_Ref[4];
arrMpcErr[6,5] := x_Pred[6,5] - x_Ref[5];
arrMpcErr[6,6] := x_Pred[6,6] - x_Ref[6];
arrMpcErr[6,7] := x_Pred[6,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[6,0] * Q_MPC[0,0] * arrMpcErr[6,0] + arrMpcErr[6,1] * Q_MPC[1,1] * arrMpcErr[6,1] + arrMpcErr[6,2] * Q_MPC[2,2] * arrMpcErr[6,2] + arrMpcErr[6,3] * Q_MPC[3,3] * arrMpcErr[6,3] + arrMpcErr[6,4] * Q_MPC[4,4] * arrMpcErr[6,4] + arrMpcErr[6,5] * Q_MPC[5,5] * arrMpcErr[6,5] + arrMpcErr[6,6] * Q_MPC[6,6] * arrMpcErr[6,6] + arrMpcErr[6,7] * Q_MPC[7,7] * arrMpcErr[6,7] + 2.0 * arrMpcErr[6,5] * Q_MPC[5,6] * arrMpcErr[6,6] + u_Horiz[6,0] * R_MPC[0,0] * u_Horiz[6,0] + u_Horiz[6,1] * R_MPC[1,1] * u_Horiz[6,1] + u_Horiz[6,2] * R_MPC[2,2] * u_Horiz[6,2] + u_Horiz[6,3] * R_MPC[3,3] * u_Horiz[6,3] + u_Horiz[6,4] * R_MPC[4,4] * u_Horiz[6,4] + u_Horiz[6,5] * R_MPC[5,5] * u_Horiz[6,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Forward Prediction Step k=7 -> k=8 --- *)
x_Pred[8,0] := A_Sys[0,0] * x_Pred[7,0] + A_Sys[0,1] * x_Pred[7,1] + A_Sys[0,2] * x_Pred[7,2] + A_Sys[0,3] * x_Pred[7,3] + A_Sys[0,4] * x_Pred[7,4] + A_Sys[0,5] * x_Pred[7,5] + A_Sys[0,6] * x_Pred[7,6] + A_Sys[0,7] * x_Pred[7,7] + B_Sys[0,0] * u_Horiz[7,0] + B_Sys[0,1] * u_Horiz[7,1] + B_Sys[0,2] * u_Horiz[7,2] + B_Sys[0,3] * u_Horiz[7,3] + B_Sys[0,4] * u_Horiz[7,4] + B_Sys[0,5] * u_Horiz[7,5];
x_Pred[8,1] := A_Sys[1,0] * x_Pred[7,0] + A_Sys[1,1] * x_Pred[7,1] + A_Sys[1,2] * x_Pred[7,2] + A_Sys[1,3] * x_Pred[7,3] + A_Sys[1,4] * x_Pred[7,4] + A_Sys[1,5] * x_Pred[7,5] + A_Sys[1,6] * x_Pred[7,6] + A_Sys[1,7] * x_Pred[7,7] + B_Sys[1,0] * u_Horiz[7,0] + B_Sys[1,1] * u_Horiz[7,1] + B_Sys[1,2] * u_Horiz[7,2] + B_Sys[1,3] * u_Horiz[7,3] + B_Sys[1,4] * u_Horiz[7,4] + B_Sys[1,5] * u_Horiz[7,5];
x_Pred[8,2] := A_Sys[2,0] * x_Pred[7,0] + A_Sys[2,1] * x_Pred[7,1] + A_Sys[2,2] * x_Pred[7,2] + A_Sys[2,3] * x_Pred[7,3] + A_Sys[2,4] * x_Pred[7,4] + A_Sys[2,5] * x_Pred[7,5] + A_Sys[2,6] * x_Pred[7,6] + A_Sys[2,7] * x_Pred[7,7] + B_Sys[2,0] * u_Horiz[7,0] + B_Sys[2,1] * u_Horiz[7,1] + B_Sys[2,2] * u_Horiz[7,2] + B_Sys[2,3] * u_Horiz[7,3] + B_Sys[2,4] * u_Horiz[7,4] + B_Sys[2,5] * u_Horiz[7,5];
x_Pred[8,3] := A_Sys[3,0] * x_Pred[7,0] + A_Sys[3,1] * x_Pred[7,1] + A_Sys[3,2] * x_Pred[7,2] + A_Sys[3,3] * x_Pred[7,3] + A_Sys[3,4] * x_Pred[7,4] + A_Sys[3,5] * x_Pred[7,5] + A_Sys[3,6] * x_Pred[7,6] + A_Sys[3,7] * x_Pred[7,7] + B_Sys[3,0] * u_Horiz[7,0] + B_Sys[3,1] * u_Horiz[7,1] + B_Sys[3,2] * u_Horiz[7,2] + B_Sys[3,3] * u_Horiz[7,3] + B_Sys[3,4] * u_Horiz[7,4] + B_Sys[3,5] * u_Horiz[7,5];
x_Pred[8,4] := A_Sys[4,0] * x_Pred[7,0] + A_Sys[4,1] * x_Pred[7,1] + A_Sys[4,2] * x_Pred[7,2] + A_Sys[4,3] * x_Pred[7,3] + A_Sys[4,4] * x_Pred[7,4] + A_Sys[4,5] * x_Pred[7,5] + A_Sys[4,6] * x_Pred[7,6] + A_Sys[4,7] * x_Pred[7,7] + B_Sys[4,0] * u_Horiz[7,0] + B_Sys[4,1] * u_Horiz[7,1] + B_Sys[4,2] * u_Horiz[7,2] + B_Sys[4,3] * u_Horiz[7,3] + B_Sys[4,4] * u_Horiz[7,4] + B_Sys[4,5] * u_Horiz[7,5];
x_Pred[8,5] := A_Sys[5,0] * x_Pred[7,0] + A_Sys[5,1] * x_Pred[7,1] + A_Sys[5,2] * x_Pred[7,2] + A_Sys[5,3] * x_Pred[7,3] + A_Sys[5,4] * x_Pred[7,4] + A_Sys[5,5] * x_Pred[7,5] + A_Sys[5,6] * x_Pred[7,6] + A_Sys[5,7] * x_Pred[7,7] + B_Sys[5,0] * u_Horiz[7,0] + B_Sys[5,1] * u_Horiz[7,1] + B_Sys[5,2] * u_Horiz[7,2] + B_Sys[5,3] * u_Horiz[7,3] + B_Sys[5,4] * u_Horiz[7,4] + B_Sys[5,5] * u_Horiz[7,5];
x_Pred[8,6] := A_Sys[6,0] * x_Pred[7,0] + A_Sys[6,1] * x_Pred[7,1] + A_Sys[6,2] * x_Pred[7,2] + A_Sys[6,3] * x_Pred[7,3] + A_Sys[6,4] * x_Pred[7,4] + A_Sys[6,5] * x_Pred[7,5] + A_Sys[6,6] * x_Pred[7,6] + A_Sys[6,7] * x_Pred[7,7] + B_Sys[6,0] * u_Horiz[7,0] + B_Sys[6,1] * u_Horiz[7,1] + B_Sys[6,2] * u_Horiz[7,2] + B_Sys[6,3] * u_Horiz[7,3] + B_Sys[6,4] * u_Horiz[7,4] + B_Sys[6,5] * u_Horiz[7,5];
x_Pred[8,7] := A_Sys[7,0] * x_Pred[7,0] + A_Sys[7,1] * x_Pred[7,1] + A_Sys[7,2] * x_Pred[7,2] + A_Sys[7,3] * x_Pred[7,3] + A_Sys[7,4] * x_Pred[7,4] + A_Sys[7,5] * x_Pred[7,5] + A_Sys[7,6] * x_Pred[7,6] + A_Sys[7,7] * x_Pred[7,7] + B_Sys[7,0] * u_Horiz[7,0] + B_Sys[7,1] * u_Horiz[7,1] + B_Sys[7,2] * u_Horiz[7,2] + B_Sys[7,3] * u_Horiz[7,3] + B_Sys[7,4] * u_Horiz[7,4] + B_Sys[7,5] * u_Horiz[7,5];
arrMpcErr[7,0] := x_Pred[7,0] - x_Ref[0];
arrMpcErr[7,1] := x_Pred[7,1] - x_Ref[1];
arrMpcErr[7,2] := x_Pred[7,2] - x_Ref[2];
arrMpcErr[7,3] := x_Pred[7,3] - x_Ref[3];
arrMpcErr[7,4] := x_Pred[7,4] - x_Ref[4];
arrMpcErr[7,5] := x_Pred[7,5] - x_Ref[5];
arrMpcErr[7,6] := x_Pred[7,6] - x_Ref[6];
arrMpcErr[7,7] := x_Pred[7,7] - x_Ref[7];
rMpcStageCost := arrMpcErr[7,0] * Q_MPC[0,0] * arrMpcErr[7,0] + arrMpcErr[7,1] * Q_MPC[1,1] * arrMpcErr[7,1] + arrMpcErr[7,2] * Q_MPC[2,2] * arrMpcErr[7,2] + arrMpcErr[7,3] * Q_MPC[3,3] * arrMpcErr[7,3] + arrMpcErr[7,4] * Q_MPC[4,4] * arrMpcErr[7,4] + arrMpcErr[7,5] * Q_MPC[5,5] * arrMpcErr[7,5] + arrMpcErr[7,6] * Q_MPC[6,6] * arrMpcErr[7,6] + arrMpcErr[7,7] * Q_MPC[7,7] * arrMpcErr[7,7] + 2.0 * arrMpcErr[7,5] * Q_MPC[5,6] * arrMpcErr[7,6] + u_Horiz[7,0] * R_MPC[0,0] * u_Horiz[7,0] + u_Horiz[7,1] * R_MPC[1,1] * u_Horiz[7,1] + u_Horiz[7,2] * R_MPC[2,2] * u_Horiz[7,2] + u_Horiz[7,3] * R_MPC[3,3] * u_Horiz[7,3] + u_Horiz[7,4] * R_MPC[4,4] * u_Horiz[7,4] + u_Horiz[7,5] * R_MPC[5,5] * u_Horiz[7,5];
rMpcCostCurr := rMpcCostCurr + rMpcStageCost;

(* --- Pass 2 Terminal Riccati Cost Step k=8 --- *)
arrMpcErr[8,0] := x_Pred[8,0] - x_Ref[0];
arrMpcErr[8,1] := x_Pred[8,1] - x_Ref[1];
arrMpcErr[8,2] := x_Pred[8,2] - x_Ref[2];
arrMpcErr[8,3] := x_Pred[8,3] - x_Ref[3];
arrMpcErr[8,4] := x_Pred[8,4] - x_Ref[4];
arrMpcErr[8,5] := x_Pred[8,5] - x_Ref[5];
arrMpcErr[8,6] := x_Pred[8,6] - x_Ref[6];
arrMpcErr[8,7] := x_Pred[8,7] - x_Ref[7];
rMpcTermCost := arrMpcErr[8,0] * P_MPC[0,0] * arrMpcErr[8,0] + arrMpcErr[8,1] * P_MPC[1,1] * arrMpcErr[8,1] + arrMpcErr[8,2] * P_MPC[2,2] * arrMpcErr[8,2] + arrMpcErr[8,3] * P_MPC[3,3] * arrMpcErr[8,3] + arrMpcErr[8,4] * P_MPC[4,4] * arrMpcErr[8,4] + arrMpcErr[8,5] * P_MPC[5,5] * arrMpcErr[8,5] + arrMpcErr[8,6] * P_MPC[6,6] * arrMpcErr[8,6] + arrMpcErr[8,7] * P_MPC[7,7] * arrMpcErr[8,7] + 2.0 * arrMpcErr[8,5] * P_MPC[5,6] * arrMpcErr[8,6];
rMpcCostCurr := rMpcCostCurr + rMpcTermCost;

(* --- Pass 2 Backward Adjoint Costate & Gradient Evaluation --- *)
lambda_Costate[8,0] := P_MPC[0,0] * arrMpcErr[8,0] + P_MPC[0,1] * arrMpcErr[8,1] + P_MPC[0,2] * arrMpcErr[8,2] + P_MPC[0,3] * arrMpcErr[8,3] + P_MPC[0,4] * arrMpcErr[8,4] + P_MPC[0,5] * arrMpcErr[8,5] + P_MPC[0,6] * arrMpcErr[8,6] + P_MPC[0,7] * arrMpcErr[8,7];
lambda_Costate[8,1] := P_MPC[1,0] * arrMpcErr[8,0] + P_MPC[1,1] * arrMpcErr[8,1] + P_MPC[1,2] * arrMpcErr[8,2] + P_MPC[1,3] * arrMpcErr[8,3] + P_MPC[1,4] * arrMpcErr[8,4] + P_MPC[1,5] * arrMpcErr[8,5] + P_MPC[1,6] * arrMpcErr[8,6] + P_MPC[1,7] * arrMpcErr[8,7];
lambda_Costate[8,2] := P_MPC[2,0] * arrMpcErr[8,0] + P_MPC[2,1] * arrMpcErr[8,1] + P_MPC[2,2] * arrMpcErr[8,2] + P_MPC[2,3] * arrMpcErr[8,3] + P_MPC[2,4] * arrMpcErr[8,4] + P_MPC[2,5] * arrMpcErr[8,5] + P_MPC[2,6] * arrMpcErr[8,6] + P_MPC[2,7] * arrMpcErr[8,7];
lambda_Costate[8,3] := P_MPC[3,0] * arrMpcErr[8,0] + P_MPC[3,1] * arrMpcErr[8,1] + P_MPC[3,2] * arrMpcErr[8,2] + P_MPC[3,3] * arrMpcErr[8,3] + P_MPC[3,4] * arrMpcErr[8,4] + P_MPC[3,5] * arrMpcErr[8,5] + P_MPC[3,6] * arrMpcErr[8,6] + P_MPC[3,7] * arrMpcErr[8,7];
lambda_Costate[8,4] := P_MPC[4,0] * arrMpcErr[8,0] + P_MPC[4,1] * arrMpcErr[8,1] + P_MPC[4,2] * arrMpcErr[8,2] + P_MPC[4,3] * arrMpcErr[8,3] + P_MPC[4,4] * arrMpcErr[8,4] + P_MPC[4,5] * arrMpcErr[8,5] + P_MPC[4,6] * arrMpcErr[8,6] + P_MPC[4,7] * arrMpcErr[8,7];
lambda_Costate[8,5] := P_MPC[5,0] * arrMpcErr[8,0] + P_MPC[5,1] * arrMpcErr[8,1] + P_MPC[5,2] * arrMpcErr[8,2] + P_MPC[5,3] * arrMpcErr[8,3] + P_MPC[5,4] * arrMpcErr[8,4] + P_MPC[5,5] * arrMpcErr[8,5] + P_MPC[5,6] * arrMpcErr[8,6] + P_MPC[5,7] * arrMpcErr[8,7];
lambda_Costate[8,6] := P_MPC[6,0] * arrMpcErr[8,0] + P_MPC[6,1] * arrMpcErr[8,1] + P_MPC[6,2] * arrMpcErr[8,2] + P_MPC[6,3] * arrMpcErr[8,3] + P_MPC[6,4] * arrMpcErr[8,4] + P_MPC[6,5] * arrMpcErr[8,5] + P_MPC[6,6] * arrMpcErr[8,6] + P_MPC[6,7] * arrMpcErr[8,7];
lambda_Costate[8,7] := P_MPC[7,0] * arrMpcErr[8,0] + P_MPC[7,1] * arrMpcErr[8,1] + P_MPC[7,2] * arrMpcErr[8,2] + P_MPC[7,3] * arrMpcErr[8,3] + P_MPC[7,4] * arrMpcErr[8,4] + P_MPC[7,5] * arrMpcErr[8,5] + P_MPC[7,6] * arrMpcErr[8,6] + P_MPC[7,7] * arrMpcErr[8,7];

(* Pass 2 Backward Costate & Control Gradient at k=7 *)
lambda_Costate[7,0] := Q_MPC[0,0] * arrMpcErr[7,0] + Q_MPC[0,1] * arrMpcErr[7,1] + Q_MPC[0,2] * arrMpcErr[7,2] + Q_MPC[0,3] * arrMpcErr[7,3] + Q_MPC[0,4] * arrMpcErr[7,4] + Q_MPC[0,5] * arrMpcErr[7,5] + Q_MPC[0,6] * arrMpcErr[7,6] + Q_MPC[0,7] * arrMpcErr[7,7] + A_Sys[0,0] * lambda_Costate[8,0] + A_Sys[1,0] * lambda_Costate[8,1] + A_Sys[2,0] * lambda_Costate[8,2] + A_Sys[3,0] * lambda_Costate[8,3] + A_Sys[4,0] * lambda_Costate[8,4] + A_Sys[5,0] * lambda_Costate[8,5] + A_Sys[6,0] * lambda_Costate[8,6] + A_Sys[7,0] * lambda_Costate[8,7];
lambda_Costate[7,1] := Q_MPC[1,0] * arrMpcErr[7,0] + Q_MPC[1,1] * arrMpcErr[7,1] + Q_MPC[1,2] * arrMpcErr[7,2] + Q_MPC[1,3] * arrMpcErr[7,3] + Q_MPC[1,4] * arrMpcErr[7,4] + Q_MPC[1,5] * arrMpcErr[7,5] + Q_MPC[1,6] * arrMpcErr[7,6] + Q_MPC[1,7] * arrMpcErr[7,7] + A_Sys[0,1] * lambda_Costate[8,0] + A_Sys[1,1] * lambda_Costate[8,1] + A_Sys[2,1] * lambda_Costate[8,2] + A_Sys[3,1] * lambda_Costate[8,3] + A_Sys[4,1] * lambda_Costate[8,4] + A_Sys[5,1] * lambda_Costate[8,5] + A_Sys[6,1] * lambda_Costate[8,6] + A_Sys[7,1] * lambda_Costate[8,7];
lambda_Costate[7,2] := Q_MPC[2,0] * arrMpcErr[7,0] + Q_MPC[2,1] * arrMpcErr[7,1] + Q_MPC[2,2] * arrMpcErr[7,2] + Q_MPC[2,3] * arrMpcErr[7,3] + Q_MPC[2,4] * arrMpcErr[7,4] + Q_MPC[2,5] * arrMpcErr[7,5] + Q_MPC[2,6] * arrMpcErr[7,6] + Q_MPC[2,7] * arrMpcErr[7,7] + A_Sys[0,2] * lambda_Costate[8,0] + A_Sys[1,2] * lambda_Costate[8,1] + A_Sys[2,2] * lambda_Costate[8,2] + A_Sys[3,2] * lambda_Costate[8,3] + A_Sys[4,2] * lambda_Costate[8,4] + A_Sys[5,2] * lambda_Costate[8,5] + A_Sys[6,2] * lambda_Costate[8,6] + A_Sys[7,2] * lambda_Costate[8,7];
lambda_Costate[7,3] := Q_MPC[3,0] * arrMpcErr[7,0] + Q_MPC[3,1] * arrMpcErr[7,1] + Q_MPC[3,2] * arrMpcErr[7,2] + Q_MPC[3,3] * arrMpcErr[7,3] + Q_MPC[3,4] * arrMpcErr[7,4] + Q_MPC[3,5] * arrMpcErr[7,5] + Q_MPC[3,6] * arrMpcErr[7,6] + Q_MPC[3,7] * arrMpcErr[7,7] + A_Sys[0,3] * lambda_Costate[8,0] + A_Sys[1,3] * lambda_Costate[8,1] + A_Sys[2,3] * lambda_Costate[8,2] + A_Sys[3,3] * lambda_Costate[8,3] + A_Sys[4,3] * lambda_Costate[8,4] + A_Sys[5,3] * lambda_Costate[8,5] + A_Sys[6,3] * lambda_Costate[8,6] + A_Sys[7,3] * lambda_Costate[8,7];
lambda_Costate[7,4] := Q_MPC[4,0] * arrMpcErr[7,0] + Q_MPC[4,1] * arrMpcErr[7,1] + Q_MPC[4,2] * arrMpcErr[7,2] + Q_MPC[4,3] * arrMpcErr[7,3] + Q_MPC[4,4] * arrMpcErr[7,4] + Q_MPC[4,5] * arrMpcErr[7,5] + Q_MPC[4,6] * arrMpcErr[7,6] + Q_MPC[4,7] * arrMpcErr[7,7] + A_Sys[0,4] * lambda_Costate[8,0] + A_Sys[1,4] * lambda_Costate[8,1] + A_Sys[2,4] * lambda_Costate[8,2] + A_Sys[3,4] * lambda_Costate[8,3] + A_Sys[4,4] * lambda_Costate[8,4] + A_Sys[5,4] * lambda_Costate[8,5] + A_Sys[6,4] * lambda_Costate[8,6] + A_Sys[7,4] * lambda_Costate[8,7];
lambda_Costate[7,5] := Q_MPC[5,0] * arrMpcErr[7,0] + Q_MPC[5,1] * arrMpcErr[7,1] + Q_MPC[5,2] * arrMpcErr[7,2] + Q_MPC[5,3] * arrMpcErr[7,3] + Q_MPC[5,4] * arrMpcErr[7,4] + Q_MPC[5,5] * arrMpcErr[7,5] + Q_MPC[5,6] * arrMpcErr[7,6] + Q_MPC[5,7] * arrMpcErr[7,7] + A_Sys[0,5] * lambda_Costate[8,0] + A_Sys[1,5] * lambda_Costate[8,1] + A_Sys[2,5] * lambda_Costate[8,2] + A_Sys[3,5] * lambda_Costate[8,3] + A_Sys[4,5] * lambda_Costate[8,4] + A_Sys[5,5] * lambda_Costate[8,5] + A_Sys[6,5] * lambda_Costate[8,6] + A_Sys[7,5] * lambda_Costate[8,7];
lambda_Costate[7,6] := Q_MPC[6,0] * arrMpcErr[7,0] + Q_MPC[6,1] * arrMpcErr[7,1] + Q_MPC[6,2] * arrMpcErr[7,2] + Q_MPC[6,3] * arrMpcErr[7,3] + Q_MPC[6,4] * arrMpcErr[7,4] + Q_MPC[6,5] * arrMpcErr[7,5] + Q_MPC[6,6] * arrMpcErr[7,6] + Q_MPC[6,7] * arrMpcErr[7,7] + A_Sys[0,6] * lambda_Costate[8,0] + A_Sys[1,6] * lambda_Costate[8,1] + A_Sys[2,6] * lambda_Costate[8,2] + A_Sys[3,6] * lambda_Costate[8,3] + A_Sys[4,6] * lambda_Costate[8,4] + A_Sys[5,6] * lambda_Costate[8,5] + A_Sys[6,6] * lambda_Costate[8,6] + A_Sys[7,6] * lambda_Costate[8,7];
lambda_Costate[7,7] := Q_MPC[7,0] * arrMpcErr[7,0] + Q_MPC[7,1] * arrMpcErr[7,1] + Q_MPC[7,2] * arrMpcErr[7,2] + Q_MPC[7,3] * arrMpcErr[7,3] + Q_MPC[7,4] * arrMpcErr[7,4] + Q_MPC[7,5] * arrMpcErr[7,5] + Q_MPC[7,6] * arrMpcErr[7,6] + Q_MPC[7,7] * arrMpcErr[7,7] + A_Sys[0,7] * lambda_Costate[8,0] + A_Sys[1,7] * lambda_Costate[8,1] + A_Sys[2,7] * lambda_Costate[8,2] + A_Sys[3,7] * lambda_Costate[8,3] + A_Sys[4,7] * lambda_Costate[8,4] + A_Sys[5,7] * lambda_Costate[8,5] + A_Sys[6,7] * lambda_Costate[8,6] + A_Sys[7,7] * lambda_Costate[8,7];
u_Grad[7,0] := R_MPC[0,0] * u_Horiz[7,0] + B_Sys[0,0] * lambda_Costate[8,0] + B_Sys[1,0] * lambda_Costate[8,1] + B_Sys[2,0] * lambda_Costate[8,2] + B_Sys[3,0] * lambda_Costate[8,3] + B_Sys[4,0] * lambda_Costate[8,4] + B_Sys[5,0] * lambda_Costate[8,5] + B_Sys[6,0] * lambda_Costate[8,6] + B_Sys[7,0] * lambda_Costate[8,7];
u_Grad[7,1] := R_MPC[1,1] * u_Horiz[7,1] + B_Sys[0,1] * lambda_Costate[8,0] + B_Sys[1,1] * lambda_Costate[8,1] + B_Sys[2,1] * lambda_Costate[8,2] + B_Sys[3,1] * lambda_Costate[8,3] + B_Sys[4,1] * lambda_Costate[8,4] + B_Sys[5,1] * lambda_Costate[8,5] + B_Sys[6,1] * lambda_Costate[8,6] + B_Sys[7,1] * lambda_Costate[8,7];
u_Grad[7,2] := R_MPC[2,2] * u_Horiz[7,2] + B_Sys[0,2] * lambda_Costate[8,0] + B_Sys[1,2] * lambda_Costate[8,1] + B_Sys[2,2] * lambda_Costate[8,2] + B_Sys[3,2] * lambda_Costate[8,3] + B_Sys[4,2] * lambda_Costate[8,4] + B_Sys[5,2] * lambda_Costate[8,5] + B_Sys[6,2] * lambda_Costate[8,6] + B_Sys[7,2] * lambda_Costate[8,7];
u_Grad[7,3] := R_MPC[3,3] * u_Horiz[7,3] + B_Sys[0,3] * lambda_Costate[8,0] + B_Sys[1,3] * lambda_Costate[8,1] + B_Sys[2,3] * lambda_Costate[8,2] + B_Sys[3,3] * lambda_Costate[8,3] + B_Sys[4,3] * lambda_Costate[8,4] + B_Sys[5,3] * lambda_Costate[8,5] + B_Sys[6,3] * lambda_Costate[8,6] + B_Sys[7,3] * lambda_Costate[8,7];
u_Grad[7,4] := R_MPC[4,4] * u_Horiz[7,4] + B_Sys[0,4] * lambda_Costate[8,0] + B_Sys[1,4] * lambda_Costate[8,1] + B_Sys[2,4] * lambda_Costate[8,2] + B_Sys[3,4] * lambda_Costate[8,3] + B_Sys[4,4] * lambda_Costate[8,4] + B_Sys[5,4] * lambda_Costate[8,5] + B_Sys[6,4] * lambda_Costate[8,6] + B_Sys[7,4] * lambda_Costate[8,7];
u_Grad[7,5] := R_MPC[5,5] * u_Horiz[7,5] + B_Sys[0,5] * lambda_Costate[8,0] + B_Sys[1,5] * lambda_Costate[8,1] + B_Sys[2,5] * lambda_Costate[8,2] + B_Sys[3,5] * lambda_Costate[8,3] + B_Sys[4,5] * lambda_Costate[8,4] + B_Sys[5,5] * lambda_Costate[8,5] + B_Sys[6,5] * lambda_Costate[8,6] + B_Sys[7,5] * lambda_Costate[8,7];

(* Pass 2 Backward Costate & Control Gradient at k=6 *)
lambda_Costate[6,0] := Q_MPC[0,0] * arrMpcErr[6,0] + Q_MPC[0,1] * arrMpcErr[6,1] + Q_MPC[0,2] * arrMpcErr[6,2] + Q_MPC[0,3] * arrMpcErr[6,3] + Q_MPC[0,4] * arrMpcErr[6,4] + Q_MPC[0,5] * arrMpcErr[6,5] + Q_MPC[0,6] * arrMpcErr[6,6] + Q_MPC[0,7] * arrMpcErr[6,7] + A_Sys[0,0] * lambda_Costate[7,0] + A_Sys[1,0] * lambda_Costate[7,1] + A_Sys[2,0] * lambda_Costate[7,2] + A_Sys[3,0] * lambda_Costate[7,3] + A_Sys[4,0] * lambda_Costate[7,4] + A_Sys[5,0] * lambda_Costate[7,5] + A_Sys[6,0] * lambda_Costate[7,6] + A_Sys[7,0] * lambda_Costate[7,7];
lambda_Costate[6,1] := Q_MPC[1,0] * arrMpcErr[6,0] + Q_MPC[1,1] * arrMpcErr[6,1] + Q_MPC[1,2] * arrMpcErr[6,2] + Q_MPC[1,3] * arrMpcErr[6,3] + Q_MPC[1,4] * arrMpcErr[6,4] + Q_MPC[1,5] * arrMpcErr[6,5] + Q_MPC[1,6] * arrMpcErr[6,6] + Q_MPC[1,7] * arrMpcErr[6,7] + A_Sys[0,1] * lambda_Costate[7,0] + A_Sys[1,1] * lambda_Costate[7,1] + A_Sys[2,1] * lambda_Costate[7,2] + A_Sys[3,1] * lambda_Costate[7,3] + A_Sys[4,1] * lambda_Costate[7,4] + A_Sys[5,1] * lambda_Costate[7,5] + A_Sys[6,1] * lambda_Costate[7,6] + A_Sys[7,1] * lambda_Costate[7,7];
lambda_Costate[6,2] := Q_MPC[2,0] * arrMpcErr[6,0] + Q_MPC[2,1] * arrMpcErr[6,1] + Q_MPC[2,2] * arrMpcErr[6,2] + Q_MPC[2,3] * arrMpcErr[6,3] + Q_MPC[2,4] * arrMpcErr[6,4] + Q_MPC[2,5] * arrMpcErr[6,5] + Q_MPC[2,6] * arrMpcErr[6,6] + Q_MPC[2,7] * arrMpcErr[6,7] + A_Sys[0,2] * lambda_Costate[7,0] + A_Sys[1,2] * lambda_Costate[7,1] + A_Sys[2,2] * lambda_Costate[7,2] + A_Sys[3,2] * lambda_Costate[7,3] + A_Sys[4,2] * lambda_Costate[7,4] + A_Sys[5,2] * lambda_Costate[7,5] + A_Sys[6,2] * lambda_Costate[7,6] + A_Sys[7,2] * lambda_Costate[7,7];
lambda_Costate[6,3] := Q_MPC[3,0] * arrMpcErr[6,0] + Q_MPC[3,1] * arrMpcErr[6,1] + Q_MPC[3,2] * arrMpcErr[6,2] + Q_MPC[3,3] * arrMpcErr[6,3] + Q_MPC[3,4] * arrMpcErr[6,4] + Q_MPC[3,5] * arrMpcErr[6,5] + Q_MPC[3,6] * arrMpcErr[6,6] + Q_MPC[3,7] * arrMpcErr[6,7] + A_Sys[0,3] * lambda_Costate[7,0] + A_Sys[1,3] * lambda_Costate[7,1] + A_Sys[2,3] * lambda_Costate[7,2] + A_Sys[3,3] * lambda_Costate[7,3] + A_Sys[4,3] * lambda_Costate[7,4] + A_Sys[5,3] * lambda_Costate[7,5] + A_Sys[6,3] * lambda_Costate[7,6] + A_Sys[7,3] * lambda_Costate[7,7];
lambda_Costate[6,4] := Q_MPC[4,0] * arrMpcErr[6,0] + Q_MPC[4,1] * arrMpcErr[6,1] + Q_MPC[4,2] * arrMpcErr[6,2] + Q_MPC[4,3] * arrMpcErr[6,3] + Q_MPC[4,4] * arrMpcErr[6,4] + Q_MPC[4,5] * arrMpcErr[6,5] + Q_MPC[4,6] * arrMpcErr[6,6] + Q_MPC[4,7] * arrMpcErr[6,7] + A_Sys[0,4] * lambda_Costate[7,0] + A_Sys[1,4] * lambda_Costate[7,1] + A_Sys[2,4] * lambda_Costate[7,2] + A_Sys[3,4] * lambda_Costate[7,3] + A_Sys[4,4] * lambda_Costate[7,4] + A_Sys[5,4] * lambda_Costate[7,5] + A_Sys[6,4] * lambda_Costate[7,6] + A_Sys[7,4] * lambda_Costate[7,7];
lambda_Costate[6,5] := Q_MPC[5,0] * arrMpcErr[6,0] + Q_MPC[5,1] * arrMpcErr[6,1] + Q_MPC[5,2] * arrMpcErr[6,2] + Q_MPC[5,3] * arrMpcErr[6,3] + Q_MPC[5,4] * arrMpcErr[6,4] + Q_MPC[5,5] * arrMpcErr[6,5] + Q_MPC[5,6] * arrMpcErr[6,6] + Q_MPC[5,7] * arrMpcErr[6,7] + A_Sys[0,5] * lambda_Costate[7,0] + A_Sys[1,5] * lambda_Costate[7,1] + A_Sys[2,5] * lambda_Costate[7,2] + A_Sys[3,5] * lambda_Costate[7,3] + A_Sys[4,5] * lambda_Costate[7,4] + A_Sys[5,5] * lambda_Costate[7,5] + A_Sys[6,5] * lambda_Costate[7,6] + A_Sys[7,5] * lambda_Costate[7,7];
lambda_Costate[6,6] := Q_MPC[6,0] * arrMpcErr[6,0] + Q_MPC[6,1] * arrMpcErr[6,1] + Q_MPC[6,2] * arrMpcErr[6,2] + Q_MPC[6,3] * arrMpcErr[6,3] + Q_MPC[6,4] * arrMpcErr[6,4] + Q_MPC[6,5] * arrMpcErr[6,5] + Q_MPC[6,6] * arrMpcErr[6,6] + Q_MPC[6,7] * arrMpcErr[6,7] + A_Sys[0,6] * lambda_Costate[7,0] + A_Sys[1,6] * lambda_Costate[7,1] + A_Sys[2,6] * lambda_Costate[7,2] + A_Sys[3,6] * lambda_Costate[7,3] + A_Sys[4,6] * lambda_Costate[7,4] + A_Sys[5,6] * lambda_Costate[7,5] + A_Sys[6,6] * lambda_Costate[7,6] + A_Sys[7,6] * lambda_Costate[7,7];
lambda_Costate[6,7] := Q_MPC[7,0] * arrMpcErr[6,0] + Q_MPC[7,1] * arrMpcErr[6,1] + Q_MPC[7,2] * arrMpcErr[6,2] + Q_MPC[7,3] * arrMpcErr[6,3] + Q_MPC[7,4] * arrMpcErr[6,4] + Q_MPC[7,5] * arrMpcErr[6,5] + Q_MPC[7,6] * arrMpcErr[6,6] + Q_MPC[7,7] * arrMpcErr[6,7] + A_Sys[0,7] * lambda_Costate[7,0] + A_Sys[1,7] * lambda_Costate[7,1] + A_Sys[2,7] * lambda_Costate[7,2] + A_Sys[3,7] * lambda_Costate[7,3] + A_Sys[4,7] * lambda_Costate[7,4] + A_Sys[5,7] * lambda_Costate[7,5] + A_Sys[6,7] * lambda_Costate[7,6] + A_Sys[7,7] * lambda_Costate[7,7];
u_Grad[6,0] := R_MPC[0,0] * u_Horiz[6,0] + B_Sys[0,0] * lambda_Costate[7,0] + B_Sys[1,0] * lambda_Costate[7,1] + B_Sys[2,0] * lambda_Costate[7,2] + B_Sys[3,0] * lambda_Costate[7,3] + B_Sys[4,0] * lambda_Costate[7,4] + B_Sys[5,0] * lambda_Costate[7,5] + B_Sys[6,0] * lambda_Costate[7,6] + B_Sys[7,0] * lambda_Costate[7,7];
u_Grad[6,1] := R_MPC[1,1] * u_Horiz[6,1] + B_Sys[0,1] * lambda_Costate[7,0] + B_Sys[1,1] * lambda_Costate[7,1] + B_Sys[2,1] * lambda_Costate[7,2] + B_Sys[3,1] * lambda_Costate[7,3] + B_Sys[4,1] * lambda_Costate[7,4] + B_Sys[5,1] * lambda_Costate[7,5] + B_Sys[6,1] * lambda_Costate[7,6] + B_Sys[7,1] * lambda_Costate[7,7];
u_Grad[6,2] := R_MPC[2,2] * u_Horiz[6,2] + B_Sys[0,2] * lambda_Costate[7,0] + B_Sys[1,2] * lambda_Costate[7,1] + B_Sys[2,2] * lambda_Costate[7,2] + B_Sys[3,2] * lambda_Costate[7,3] + B_Sys[4,2] * lambda_Costate[7,4] + B_Sys[5,2] * lambda_Costate[7,5] + B_Sys[6,2] * lambda_Costate[7,6] + B_Sys[7,2] * lambda_Costate[7,7];
u_Grad[6,3] := R_MPC[3,3] * u_Horiz[6,3] + B_Sys[0,3] * lambda_Costate[7,0] + B_Sys[1,3] * lambda_Costate[7,1] + B_Sys[2,3] * lambda_Costate[7,2] + B_Sys[3,3] * lambda_Costate[7,3] + B_Sys[4,3] * lambda_Costate[7,4] + B_Sys[5,3] * lambda_Costate[7,5] + B_Sys[6,3] * lambda_Costate[7,6] + B_Sys[7,3] * lambda_Costate[7,7];
u_Grad[6,4] := R_MPC[4,4] * u_Horiz[6,4] + B_Sys[0,4] * lambda_Costate[7,0] + B_Sys[1,4] * lambda_Costate[7,1] + B_Sys[2,4] * lambda_Costate[7,2] + B_Sys[3,4] * lambda_Costate[7,3] + B_Sys[4,4] * lambda_Costate[7,4] + B_Sys[5,4] * lambda_Costate[7,5] + B_Sys[6,4] * lambda_Costate[7,6] + B_Sys[7,4] * lambda_Costate[7,7];
u_Grad[6,5] := R_MPC[5,5] * u_Horiz[6,5] + B_Sys[0,5] * lambda_Costate[7,0] + B_Sys[1,5] * lambda_Costate[7,1] + B_Sys[2,5] * lambda_Costate[7,2] + B_Sys[3,5] * lambda_Costate[7,3] + B_Sys[4,5] * lambda_Costate[7,4] + B_Sys[5,5] * lambda_Costate[7,5] + B_Sys[6,5] * lambda_Costate[7,6] + B_Sys[7,5] * lambda_Costate[7,7];

(* Pass 2 Backward Costate & Control Gradient at k=5 *)
lambda_Costate[5,0] := Q_MPC[0,0] * arrMpcErr[5,0] + Q_MPC[0,1] * arrMpcErr[5,1] + Q_MPC[0,2] * arrMpcErr[5,2] + Q_MPC[0,3] * arrMpcErr[5,3] + Q_MPC[0,4] * arrMpcErr[5,4] + Q_MPC[0,5] * arrMpcErr[5,5] + Q_MPC[0,6] * arrMpcErr[5,6] + Q_MPC[0,7] * arrMpcErr[5,7] + A_Sys[0,0] * lambda_Costate[6,0] + A_Sys[1,0] * lambda_Costate[6,1] + A_Sys[2,0] * lambda_Costate[6,2] + A_Sys[3,0] * lambda_Costate[6,3] + A_Sys[4,0] * lambda_Costate[6,4] + A_Sys[5,0] * lambda_Costate[6,5] + A_Sys[6,0] * lambda_Costate[6,6] + A_Sys[7,0] * lambda_Costate[6,7];
lambda_Costate[5,1] := Q_MPC[1,0] * arrMpcErr[5,0] + Q_MPC[1,1] * arrMpcErr[5,1] + Q_MPC[1,2] * arrMpcErr[5,2] + Q_MPC[1,3] * arrMpcErr[5,3] + Q_MPC[1,4] * arrMpcErr[5,4] + Q_MPC[1,5] * arrMpcErr[5,5] + Q_MPC[1,6] * arrMpcErr[5,6] + Q_MPC[1,7] * arrMpcErr[5,7] + A_Sys[0,1] * lambda_Costate[6,0] + A_Sys[1,1] * lambda_Costate[6,1] + A_Sys[2,1] * lambda_Costate[6,2] + A_Sys[3,1] * lambda_Costate[6,3] + A_Sys[4,1] * lambda_Costate[6,4] + A_Sys[5,1] * lambda_Costate[6,5] + A_Sys[6,1] * lambda_Costate[6,6] + A_Sys[7,1] * lambda_Costate[6,7];
lambda_Costate[5,2] := Q_MPC[2,0] * arrMpcErr[5,0] + Q_MPC[2,1] * arrMpcErr[5,1] + Q_MPC[2,2] * arrMpcErr[5,2] + Q_MPC[2,3] * arrMpcErr[5,3] + Q_MPC[2,4] * arrMpcErr[5,4] + Q_MPC[2,5] * arrMpcErr[5,5] + Q_MPC[2,6] * arrMpcErr[5,6] + Q_MPC[2,7] * arrMpcErr[5,7] + A_Sys[0,2] * lambda_Costate[6,0] + A_Sys[1,2] * lambda_Costate[6,1] + A_Sys[2,2] * lambda_Costate[6,2] + A_Sys[3,2] * lambda_Costate[6,3] + A_Sys[4,2] * lambda_Costate[6,4] + A_Sys[5,2] * lambda_Costate[6,5] + A_Sys[6,2] * lambda_Costate[6,6] + A_Sys[7,2] * lambda_Costate[6,7];
lambda_Costate[5,3] := Q_MPC[3,0] * arrMpcErr[5,0] + Q_MPC[3,1] * arrMpcErr[5,1] + Q_MPC[3,2] * arrMpcErr[5,2] + Q_MPC[3,3] * arrMpcErr[5,3] + Q_MPC[3,4] * arrMpcErr[5,4] + Q_MPC[3,5] * arrMpcErr[5,5] + Q_MPC[3,6] * arrMpcErr[5,6] + Q_MPC[3,7] * arrMpcErr[5,7] + A_Sys[0,3] * lambda_Costate[6,0] + A_Sys[1,3] * lambda_Costate[6,1] + A_Sys[2,3] * lambda_Costate[6,2] + A_Sys[3,3] * lambda_Costate[6,3] + A_Sys[4,3] * lambda_Costate[6,4] + A_Sys[5,3] * lambda_Costate[6,5] + A_Sys[6,3] * lambda_Costate[6,6] + A_Sys[7,3] * lambda_Costate[6,7];
lambda_Costate[5,4] := Q_MPC[4,0] * arrMpcErr[5,0] + Q_MPC[4,1] * arrMpcErr[5,1] + Q_MPC[4,2] * arrMpcErr[5,2] + Q_MPC[4,3] * arrMpcErr[5,3] + Q_MPC[4,4] * arrMpcErr[5,4] + Q_MPC[4,5] * arrMpcErr[5,5] + Q_MPC[4,6] * arrMpcErr[5,6] + Q_MPC[4,7] * arrMpcErr[5,7] + A_Sys[0,4] * lambda_Costate[6,0] + A_Sys[1,4] * lambda_Costate[6,1] + A_Sys[2,4] * lambda_Costate[6,2] + A_Sys[3,4] * lambda_Costate[6,3] + A_Sys[4,4] * lambda_Costate[6,4] + A_Sys[5,4] * lambda_Costate[6,5] + A_Sys[6,4] * lambda_Costate[6,6] + A_Sys[7,4] * lambda_Costate[6,7];
lambda_Costate[5,5] := Q_MPC[5,0] * arrMpcErr[5,0] + Q_MPC[5,1] * arrMpcErr[5,1] + Q_MPC[5,2] * arrMpcErr[5,2] + Q_MPC[5,3] * arrMpcErr[5,3] + Q_MPC[5,4] * arrMpcErr[5,4] + Q_MPC[5,5] * arrMpcErr[5,5] + Q_MPC[5,6] * arrMpcErr[5,6] + Q_MPC[5,7] * arrMpcErr[5,7] + A_Sys[0,5] * lambda_Costate[6,0] + A_Sys[1,5] * lambda_Costate[6,1] + A_Sys[2,5] * lambda_Costate[6,2] + A_Sys[3,5] * lambda_Costate[6,3] + A_Sys[4,5] * lambda_Costate[6,4] + A_Sys[5,5] * lambda_Costate[6,5] + A_Sys[6,5] * lambda_Costate[6,6] + A_Sys[7,5] * lambda_Costate[6,7];
lambda_Costate[5,6] := Q_MPC[6,0] * arrMpcErr[5,0] + Q_MPC[6,1] * arrMpcErr[5,1] + Q_MPC[6,2] * arrMpcErr[5,2] + Q_MPC[6,3] * arrMpcErr[5,3] + Q_MPC[6,4] * arrMpcErr[5,4] + Q_MPC[6,5] * arrMpcErr[5,5] + Q_MPC[6,6] * arrMpcErr[5,6] + Q_MPC[6,7] * arrMpcErr[5,7] + A_Sys[0,6] * lambda_Costate[6,0] + A_Sys[1,6] * lambda_Costate[6,1] + A_Sys[2,6] * lambda_Costate[6,2] + A_Sys[3,6] * lambda_Costate[6,3] + A_Sys[4,6] * lambda_Costate[6,4] + A_Sys[5,6] * lambda_Costate[6,5] + A_Sys[6,6] * lambda_Costate[6,6] + A_Sys[7,6] * lambda_Costate[6,7];
lambda_Costate[5,7] := Q_MPC[7,0] * arrMpcErr[5,0] + Q_MPC[7,1] * arrMpcErr[5,1] + Q_MPC[7,2] * arrMpcErr[5,2] + Q_MPC[7,3] * arrMpcErr[5,3] + Q_MPC[7,4] * arrMpcErr[5,4] + Q_MPC[7,5] * arrMpcErr[5,5] + Q_MPC[7,6] * arrMpcErr[5,6] + Q_MPC[7,7] * arrMpcErr[5,7] + A_Sys[0,7] * lambda_Costate[6,0] + A_Sys[1,7] * lambda_Costate[6,1] + A_Sys[2,7] * lambda_Costate[6,2] + A_Sys[3,7] * lambda_Costate[6,3] + A_Sys[4,7] * lambda_Costate[6,4] + A_Sys[5,7] * lambda_Costate[6,5] + A_Sys[6,7] * lambda_Costate[6,6] + A_Sys[7,7] * lambda_Costate[6,7];
u_Grad[5,0] := R_MPC[0,0] * u_Horiz[5,0] + B_Sys[0,0] * lambda_Costate[6,0] + B_Sys[1,0] * lambda_Costate[6,1] + B_Sys[2,0] * lambda_Costate[6,2] + B_Sys[3,0] * lambda_Costate[6,3] + B_Sys[4,0] * lambda_Costate[6,4] + B_Sys[5,0] * lambda_Costate[6,5] + B_Sys[6,0] * lambda_Costate[6,6] + B_Sys[7,0] * lambda_Costate[6,7];
u_Grad[5,1] := R_MPC[1,1] * u_Horiz[5,1] + B_Sys[0,1] * lambda_Costate[6,0] + B_Sys[1,1] * lambda_Costate[6,1] + B_Sys[2,1] * lambda_Costate[6,2] + B_Sys[3,1] * lambda_Costate[6,3] + B_Sys[4,1] * lambda_Costate[6,4] + B_Sys[5,1] * lambda_Costate[6,5] + B_Sys[6,1] * lambda_Costate[6,6] + B_Sys[7,1] * lambda_Costate[6,7];
u_Grad[5,2] := R_MPC[2,2] * u_Horiz[5,2] + B_Sys[0,2] * lambda_Costate[6,0] + B_Sys[1,2] * lambda_Costate[6,1] + B_Sys[2,2] * lambda_Costate[6,2] + B_Sys[3,2] * lambda_Costate[6,3] + B_Sys[4,2] * lambda_Costate[6,4] + B_Sys[5,2] * lambda_Costate[6,5] + B_Sys[6,2] * lambda_Costate[6,6] + B_Sys[7,2] * lambda_Costate[6,7];
u_Grad[5,3] := R_MPC[3,3] * u_Horiz[5,3] + B_Sys[0,3] * lambda_Costate[6,0] + B_Sys[1,3] * lambda_Costate[6,1] + B_Sys[2,3] * lambda_Costate[6,2] + B_Sys[3,3] * lambda_Costate[6,3] + B_Sys[4,3] * lambda_Costate[6,4] + B_Sys[5,3] * lambda_Costate[6,5] + B_Sys[6,3] * lambda_Costate[6,6] + B_Sys[7,3] * lambda_Costate[6,7];
u_Grad[5,4] := R_MPC[4,4] * u_Horiz[5,4] + B_Sys[0,4] * lambda_Costate[6,0] + B_Sys[1,4] * lambda_Costate[6,1] + B_Sys[2,4] * lambda_Costate[6,2] + B_Sys[3,4] * lambda_Costate[6,3] + B_Sys[4,4] * lambda_Costate[6,4] + B_Sys[5,4] * lambda_Costate[6,5] + B_Sys[6,4] * lambda_Costate[6,6] + B_Sys[7,4] * lambda_Costate[6,7];
u_Grad[5,5] := R_MPC[5,5] * u_Horiz[5,5] + B_Sys[0,5] * lambda_Costate[6,0] + B_Sys[1,5] * lambda_Costate[6,1] + B_Sys[2,5] * lambda_Costate[6,2] + B_Sys[3,5] * lambda_Costate[6,3] + B_Sys[4,5] * lambda_Costate[6,4] + B_Sys[5,5] * lambda_Costate[6,5] + B_Sys[6,5] * lambda_Costate[6,6] + B_Sys[7,5] * lambda_Costate[6,7];

(* Pass 2 Backward Costate & Control Gradient at k=4 *)
lambda_Costate[4,0] := Q_MPC[0,0] * arrMpcErr[4,0] + Q_MPC[0,1] * arrMpcErr[4,1] + Q_MPC[0,2] * arrMpcErr[4,2] + Q_MPC[0,3] * arrMpcErr[4,3] + Q_MPC[0,4] * arrMpcErr[4,4] + Q_MPC[0,5] * arrMpcErr[4,5] + Q_MPC[0,6] * arrMpcErr[4,6] + Q_MPC[0,7] * arrMpcErr[4,7] + A_Sys[0,0] * lambda_Costate[5,0] + A_Sys[1,0] * lambda_Costate[5,1] + A_Sys[2,0] * lambda_Costate[5,2] + A_Sys[3,0] * lambda_Costate[5,3] + A_Sys[4,0] * lambda_Costate[5,4] + A_Sys[5,0] * lambda_Costate[5,5] + A_Sys[6,0] * lambda_Costate[5,6] + A_Sys[7,0] * lambda_Costate[5,7];
lambda_Costate[4,1] := Q_MPC[1,0] * arrMpcErr[4,0] + Q_MPC[1,1] * arrMpcErr[4,1] + Q_MPC[1,2] * arrMpcErr[4,2] + Q_MPC[1,3] * arrMpcErr[4,3] + Q_MPC[1,4] * arrMpcErr[4,4] + Q_MPC[1,5] * arrMpcErr[4,5] + Q_MPC[1,6] * arrMpcErr[4,6] + Q_MPC[1,7] * arrMpcErr[4,7] + A_Sys[0,1] * lambda_Costate[5,0] + A_Sys[1,1] * lambda_Costate[5,1] + A_Sys[2,1] * lambda_Costate[5,2] + A_Sys[3,1] * lambda_Costate[5,3] + A_Sys[4,1] * lambda_Costate[5,4] + A_Sys[5,1] * lambda_Costate[5,5] + A_Sys[6,1] * lambda_Costate[5,6] + A_Sys[7,1] * lambda_Costate[5,7];
lambda_Costate[4,2] := Q_MPC[2,0] * arrMpcErr[4,0] + Q_MPC[2,1] * arrMpcErr[4,1] + Q_MPC[2,2] * arrMpcErr[4,2] + Q_MPC[2,3] * arrMpcErr[4,3] + Q_MPC[2,4] * arrMpcErr[4,4] + Q_MPC[2,5] * arrMpcErr[4,5] + Q_MPC[2,6] * arrMpcErr[4,6] + Q_MPC[2,7] * arrMpcErr[4,7] + A_Sys[0,2] * lambda_Costate[5,0] + A_Sys[1,2] * lambda_Costate[5,1] + A_Sys[2,2] * lambda_Costate[5,2] + A_Sys[3,2] * lambda_Costate[5,3] + A_Sys[4,2] * lambda_Costate[5,4] + A_Sys[5,2] * lambda_Costate[5,5] + A_Sys[6,2] * lambda_Costate[5,6] + A_Sys[7,2] * lambda_Costate[5,7];
lambda_Costate[4,3] := Q_MPC[3,0] * arrMpcErr[4,0] + Q_MPC[3,1] * arrMpcErr[4,1] + Q_MPC[3,2] * arrMpcErr[4,2] + Q_MPC[3,3] * arrMpcErr[4,3] + Q_MPC[3,4] * arrMpcErr[4,4] + Q_MPC[3,5] * arrMpcErr[4,5] + Q_MPC[3,6] * arrMpcErr[4,6] + Q_MPC[3,7] * arrMpcErr[4,7] + A_Sys[0,3] * lambda_Costate[5,0] + A_Sys[1,3] * lambda_Costate[5,1] + A_Sys[2,3] * lambda_Costate[5,2] + A_Sys[3,3] * lambda_Costate[5,3] + A_Sys[4,3] * lambda_Costate[5,4] + A_Sys[5,3] * lambda_Costate[5,5] + A_Sys[6,3] * lambda_Costate[5,6] + A_Sys[7,3] * lambda_Costate[5,7];
lambda_Costate[4,4] := Q_MPC[4,0] * arrMpcErr[4,0] + Q_MPC[4,1] * arrMpcErr[4,1] + Q_MPC[4,2] * arrMpcErr[4,2] + Q_MPC[4,3] * arrMpcErr[4,3] + Q_MPC[4,4] * arrMpcErr[4,4] + Q_MPC[4,5] * arrMpcErr[4,5] + Q_MPC[4,6] * arrMpcErr[4,6] + Q_MPC[4,7] * arrMpcErr[4,7] + A_Sys[0,4] * lambda_Costate[5,0] + A_Sys[1,4] * lambda_Costate[5,1] + A_Sys[2,4] * lambda_Costate[5,2] + A_Sys[3,4] * lambda_Costate[5,3] + A_Sys[4,4] * lambda_Costate[5,4] + A_Sys[5,4] * lambda_Costate[5,5] + A_Sys[6,4] * lambda_Costate[5,6] + A_Sys[7,4] * lambda_Costate[5,7];
lambda_Costate[4,5] := Q_MPC[5,0] * arrMpcErr[4,0] + Q_MPC[5,1] * arrMpcErr[4,1] + Q_MPC[5,2] * arrMpcErr[4,2] + Q_MPC[5,3] * arrMpcErr[4,3] + Q_MPC[5,4] * arrMpcErr[4,4] + Q_MPC[5,5] * arrMpcErr[4,5] + Q_MPC[5,6] * arrMpcErr[4,6] + Q_MPC[5,7] * arrMpcErr[4,7] + A_Sys[0,5] * lambda_Costate[5,0] + A_Sys[1,5] * lambda_Costate[5,1] + A_Sys[2,5] * lambda_Costate[5,2] + A_Sys[3,5] * lambda_Costate[5,3] + A_Sys[4,5] * lambda_Costate[5,4] + A_Sys[5,5] * lambda_Costate[5,5] + A_Sys[6,5] * lambda_Costate[5,6] + A_Sys[7,5] * lambda_Costate[5,7];
lambda_Costate[4,6] := Q_MPC[6,0] * arrMpcErr[4,0] + Q_MPC[6,1] * arrMpcErr[4,1] + Q_MPC[6,2] * arrMpcErr[4,2] + Q_MPC[6,3] * arrMpcErr[4,3] + Q_MPC[6,4] * arrMpcErr[4,4] + Q_MPC[6,5] * arrMpcErr[4,5] + Q_MPC[6,6] * arrMpcErr[4,6] + Q_MPC[6,7] * arrMpcErr[4,7] + A_Sys[0,6] * lambda_Costate[5,0] + A_Sys[1,6] * lambda_Costate[5,1] + A_Sys[2,6] * lambda_Costate[5,2] + A_Sys[3,6] * lambda_Costate[5,3] + A_Sys[4,6] * lambda_Costate[5,4] + A_Sys[5,6] * lambda_Costate[5,5] + A_Sys[6,6] * lambda_Costate[5,6] + A_Sys[7,6] * lambda_Costate[5,7];
lambda_Costate[4,7] := Q_MPC[7,0] * arrMpcErr[4,0] + Q_MPC[7,1] * arrMpcErr[4,1] + Q_MPC[7,2] * arrMpcErr[4,2] + Q_MPC[7,3] * arrMpcErr[4,3] + Q_MPC[7,4] * arrMpcErr[4,4] + Q_MPC[7,5] * arrMpcErr[4,5] + Q_MPC[7,6] * arrMpcErr[4,6] + Q_MPC[7,7] * arrMpcErr[4,7] + A_Sys[0,7] * lambda_Costate[5,0] + A_Sys[1,7] * lambda_Costate[5,1] + A_Sys[2,7] * lambda_Costate[5,2] + A_Sys[3,7] * lambda_Costate[5,3] + A_Sys[4,7] * lambda_Costate[5,4] + A_Sys[5,7] * lambda_Costate[5,5] + A_Sys[6,7] * lambda_Costate[5,6] + A_Sys[7,7] * lambda_Costate[5,7];
u_Grad[4,0] := R_MPC[0,0] * u_Horiz[4,0] + B_Sys[0,0] * lambda_Costate[5,0] + B_Sys[1,0] * lambda_Costate[5,1] + B_Sys[2,0] * lambda_Costate[5,2] + B_Sys[3,0] * lambda_Costate[5,3] + B_Sys[4,0] * lambda_Costate[5,4] + B_Sys[5,0] * lambda_Costate[5,5] + B_Sys[6,0] * lambda_Costate[5,6] + B_Sys[7,0] * lambda_Costate[5,7];
u_Grad[4,1] := R_MPC[1,1] * u_Horiz[4,1] + B_Sys[0,1] * lambda_Costate[5,0] + B_Sys[1,1] * lambda_Costate[5,1] + B_Sys[2,1] * lambda_Costate[5,2] + B_Sys[3,1] * lambda_Costate[5,3] + B_Sys[4,1] * lambda_Costate[5,4] + B_Sys[5,1] * lambda_Costate[5,5] + B_Sys[6,1] * lambda_Costate[5,6] + B_Sys[7,1] * lambda_Costate[5,7];
u_Grad[4,2] := R_MPC[2,2] * u_Horiz[4,2] + B_Sys[0,2] * lambda_Costate[5,0] + B_Sys[1,2] * lambda_Costate[5,1] + B_Sys[2,2] * lambda_Costate[5,2] + B_Sys[3,2] * lambda_Costate[5,3] + B_Sys[4,2] * lambda_Costate[5,4] + B_Sys[5,2] * lambda_Costate[5,5] + B_Sys[6,2] * lambda_Costate[5,6] + B_Sys[7,2] * lambda_Costate[5,7];
u_Grad[4,3] := R_MPC[3,3] * u_Horiz[4,3] + B_Sys[0,3] * lambda_Costate[5,0] + B_Sys[1,3] * lambda_Costate[5,1] + B_Sys[2,3] * lambda_Costate[5,2] + B_Sys[3,3] * lambda_Costate[5,3] + B_Sys[4,3] * lambda_Costate[5,4] + B_Sys[5,3] * lambda_Costate[5,5] + B_Sys[6,3] * lambda_Costate[5,6] + B_Sys[7,3] * lambda_Costate[5,7];
u_Grad[4,4] := R_MPC[4,4] * u_Horiz[4,4] + B_Sys[0,4] * lambda_Costate[5,0] + B_Sys[1,4] * lambda_Costate[5,1] + B_Sys[2,4] * lambda_Costate[5,2] + B_Sys[3,4] * lambda_Costate[5,3] + B_Sys[4,4] * lambda_Costate[5,4] + B_Sys[5,4] * lambda_Costate[5,5] + B_Sys[6,4] * lambda_Costate[5,6] + B_Sys[7,4] * lambda_Costate[5,7];
u_Grad[4,5] := R_MPC[5,5] * u_Horiz[4,5] + B_Sys[0,5] * lambda_Costate[5,0] + B_Sys[1,5] * lambda_Costate[5,1] + B_Sys[2,5] * lambda_Costate[5,2] + B_Sys[3,5] * lambda_Costate[5,3] + B_Sys[4,5] * lambda_Costate[5,4] + B_Sys[5,5] * lambda_Costate[5,5] + B_Sys[6,5] * lambda_Costate[5,6] + B_Sys[7,5] * lambda_Costate[5,7];

(* Pass 2 Backward Costate & Control Gradient at k=3 *)
lambda_Costate[3,0] := Q_MPC[0,0] * arrMpcErr[3,0] + Q_MPC[0,1] * arrMpcErr[3,1] + Q_MPC[0,2] * arrMpcErr[3,2] + Q_MPC[0,3] * arrMpcErr[3,3] + Q_MPC[0,4] * arrMpcErr[3,4] + Q_MPC[0,5] * arrMpcErr[3,5] + Q_MPC[0,6] * arrMpcErr[3,6] + Q_MPC[0,7] * arrMpcErr[3,7] + A_Sys[0,0] * lambda_Costate[4,0] + A_Sys[1,0] * lambda_Costate[4,1] + A_Sys[2,0] * lambda_Costate[4,2] + A_Sys[3,0] * lambda_Costate[4,3] + A_Sys[4,0] * lambda_Costate[4,4] + A_Sys[5,0] * lambda_Costate[4,5] + A_Sys[6,0] * lambda_Costate[4,6] + A_Sys[7,0] * lambda_Costate[4,7];
lambda_Costate[3,1] := Q_MPC[1,0] * arrMpcErr[3,0] + Q_MPC[1,1] * arrMpcErr[3,1] + Q_MPC[1,2] * arrMpcErr[3,2] + Q_MPC[1,3] * arrMpcErr[3,3] + Q_MPC[1,4] * arrMpcErr[3,4] + Q_MPC[1,5] * arrMpcErr[3,5] + Q_MPC[1,6] * arrMpcErr[3,6] + Q_MPC[1,7] * arrMpcErr[3,7] + A_Sys[0,1] * lambda_Costate[4,0] + A_Sys[1,1] * lambda_Costate[4,1] + A_Sys[2,1] * lambda_Costate[4,2] + A_Sys[3,1] * lambda_Costate[4,3] + A_Sys[4,1] * lambda_Costate[4,4] + A_Sys[5,1] * lambda_Costate[4,5] + A_Sys[6,1] * lambda_Costate[4,6] + A_Sys[7,1] * lambda_Costate[4,7];
lambda_Costate[3,2] := Q_MPC[2,0] * arrMpcErr[3,0] + Q_MPC[2,1] * arrMpcErr[3,1] + Q_MPC[2,2] * arrMpcErr[3,2] + Q_MPC[2,3] * arrMpcErr[3,3] + Q_MPC[2,4] * arrMpcErr[3,4] + Q_MPC[2,5] * arrMpcErr[3,5] + Q_MPC[2,6] * arrMpcErr[3,6] + Q_MPC[2,7] * arrMpcErr[3,7] + A_Sys[0,2] * lambda_Costate[4,0] + A_Sys[1,2] * lambda_Costate[4,1] + A_Sys[2,2] * lambda_Costate[4,2] + A_Sys[3,2] * lambda_Costate[4,3] + A_Sys[4,2] * lambda_Costate[4,4] + A_Sys[5,2] * lambda_Costate[4,5] + A_Sys[6,2] * lambda_Costate[4,6] + A_Sys[7,2] * lambda_Costate[4,7];
lambda_Costate[3,3] := Q_MPC[3,0] * arrMpcErr[3,0] + Q_MPC[3,1] * arrMpcErr[3,1] + Q_MPC[3,2] * arrMpcErr[3,2] + Q_MPC[3,3] * arrMpcErr[3,3] + Q_MPC[3,4] * arrMpcErr[3,4] + Q_MPC[3,5] * arrMpcErr[3,5] + Q_MPC[3,6] * arrMpcErr[3,6] + Q_MPC[3,7] * arrMpcErr[3,7] + A_Sys[0,3] * lambda_Costate[4,0] + A_Sys[1,3] * lambda_Costate[4,1] + A_Sys[2,3] * lambda_Costate[4,2] + A_Sys[3,3] * lambda_Costate[4,3] + A_Sys[4,3] * lambda_Costate[4,4] + A_Sys[5,3] * lambda_Costate[4,5] + A_Sys[6,3] * lambda_Costate[4,6] + A_Sys[7,3] * lambda_Costate[4,7];
lambda_Costate[3,4] := Q_MPC[4,0] * arrMpcErr[3,0] + Q_MPC[4,1] * arrMpcErr[3,1] + Q_MPC[4,2] * arrMpcErr[3,2] + Q_MPC[4,3] * arrMpcErr[3,3] + Q_MPC[4,4] * arrMpcErr[3,4] + Q_MPC[4,5] * arrMpcErr[3,5] + Q_MPC[4,6] * arrMpcErr[3,6] + Q_MPC[4,7] * arrMpcErr[3,7] + A_Sys[0,4] * lambda_Costate[4,0] + A_Sys[1,4] * lambda_Costate[4,1] + A_Sys[2,4] * lambda_Costate[4,2] + A_Sys[3,4] * lambda_Costate[4,3] + A_Sys[4,4] * lambda_Costate[4,4] + A_Sys[5,4] * lambda_Costate[4,5] + A_Sys[6,4] * lambda_Costate[4,6] + A_Sys[7,4] * lambda_Costate[4,7];
lambda_Costate[3,5] := Q_MPC[5,0] * arrMpcErr[3,0] + Q_MPC[5,1] * arrMpcErr[3,1] + Q_MPC[5,2] * arrMpcErr[3,2] + Q_MPC[5,3] * arrMpcErr[3,3] + Q_MPC[5,4] * arrMpcErr[3,4] + Q_MPC[5,5] * arrMpcErr[3,5] + Q_MPC[5,6] * arrMpcErr[3,6] + Q_MPC[5,7] * arrMpcErr[3,7] + A_Sys[0,5] * lambda_Costate[4,0] + A_Sys[1,5] * lambda_Costate[4,1] + A_Sys[2,5] * lambda_Costate[4,2] + A_Sys[3,5] * lambda_Costate[4,3] + A_Sys[4,5] * lambda_Costate[4,4] + A_Sys[5,5] * lambda_Costate[4,5] + A_Sys[6,5] * lambda_Costate[4,6] + A_Sys[7,5] * lambda_Costate[4,7];
lambda_Costate[3,6] := Q_MPC[6,0] * arrMpcErr[3,0] + Q_MPC[6,1] * arrMpcErr[3,1] + Q_MPC[6,2] * arrMpcErr[3,2] + Q_MPC[6,3] * arrMpcErr[3,3] + Q_MPC[6,4] * arrMpcErr[3,4] + Q_MPC[6,5] * arrMpcErr[3,5] + Q_MPC[6,6] * arrMpcErr[3,6] + Q_MPC[6,7] * arrMpcErr[3,7] + A_Sys[0,6] * lambda_Costate[4,0] + A_Sys[1,6] * lambda_Costate[4,1] + A_Sys[2,6] * lambda_Costate[4,2] + A_Sys[3,6] * lambda_Costate[4,3] + A_Sys[4,6] * lambda_Costate[4,4] + A_Sys[5,6] * lambda_Costate[4,5] + A_Sys[6,6] * lambda_Costate[4,6] + A_Sys[7,6] * lambda_Costate[4,7];
lambda_Costate[3,7] := Q_MPC[7,0] * arrMpcErr[3,0] + Q_MPC[7,1] * arrMpcErr[3,1] + Q_MPC[7,2] * arrMpcErr[3,2] + Q_MPC[7,3] * arrMpcErr[3,3] + Q_MPC[7,4] * arrMpcErr[3,4] + Q_MPC[7,5] * arrMpcErr[3,5] + Q_MPC[7,6] * arrMpcErr[3,6] + Q_MPC[7,7] * arrMpcErr[3,7] + A_Sys[0,7] * lambda_Costate[4,0] + A_Sys[1,7] * lambda_Costate[4,1] + A_Sys[2,7] * lambda_Costate[4,2] + A_Sys[3,7] * lambda_Costate[4,3] + A_Sys[4,7] * lambda_Costate[4,4] + A_Sys[5,7] * lambda_Costate[4,5] + A_Sys[6,7] * lambda_Costate[4,6] + A_Sys[7,7] * lambda_Costate[4,7];
u_Grad[3,0] := R_MPC[0,0] * u_Horiz[3,0] + B_Sys[0,0] * lambda_Costate[4,0] + B_Sys[1,0] * lambda_Costate[4,1] + B_Sys[2,0] * lambda_Costate[4,2] + B_Sys[3,0] * lambda_Costate[4,3] + B_Sys[4,0] * lambda_Costate[4,4] + B_Sys[5,0] * lambda_Costate[4,5] + B_Sys[6,0] * lambda_Costate[4,6] + B_Sys[7,0] * lambda_Costate[4,7];
u_Grad[3,1] := R_MPC[1,1] * u_Horiz[3,1] + B_Sys[0,1] * lambda_Costate[4,0] + B_Sys[1,1] * lambda_Costate[4,1] + B_Sys[2,1] * lambda_Costate[4,2] + B_Sys[3,1] * lambda_Costate[4,3] + B_Sys[4,1] * lambda_Costate[4,4] + B_Sys[5,1] * lambda_Costate[4,5] + B_Sys[6,1] * lambda_Costate[4,6] + B_Sys[7,1] * lambda_Costate[4,7];
u_Grad[3,2] := R_MPC[2,2] * u_Horiz[3,2] + B_Sys[0,2] * lambda_Costate[4,0] + B_Sys[1,2] * lambda_Costate[4,1] + B_Sys[2,2] * lambda_Costate[4,2] + B_Sys[3,2] * lambda_Costate[4,3] + B_Sys[4,2] * lambda_Costate[4,4] + B_Sys[5,2] * lambda_Costate[4,5] + B_Sys[6,2] * lambda_Costate[4,6] + B_Sys[7,2] * lambda_Costate[4,7];
u_Grad[3,3] := R_MPC[3,3] * u_Horiz[3,3] + B_Sys[0,3] * lambda_Costate[4,0] + B_Sys[1,3] * lambda_Costate[4,1] + B_Sys[2,3] * lambda_Costate[4,2] + B_Sys[3,3] * lambda_Costate[4,3] + B_Sys[4,3] * lambda_Costate[4,4] + B_Sys[5,3] * lambda_Costate[4,5] + B_Sys[6,3] * lambda_Costate[4,6] + B_Sys[7,3] * lambda_Costate[4,7];
u_Grad[3,4] := R_MPC[4,4] * u_Horiz[3,4] + B_Sys[0,4] * lambda_Costate[4,0] + B_Sys[1,4] * lambda_Costate[4,1] + B_Sys[2,4] * lambda_Costate[4,2] + B_Sys[3,4] * lambda_Costate[4,3] + B_Sys[4,4] * lambda_Costate[4,4] + B_Sys[5,4] * lambda_Costate[4,5] + B_Sys[6,4] * lambda_Costate[4,6] + B_Sys[7,4] * lambda_Costate[4,7];
u_Grad[3,5] := R_MPC[5,5] * u_Horiz[3,5] + B_Sys[0,5] * lambda_Costate[4,0] + B_Sys[1,5] * lambda_Costate[4,1] + B_Sys[2,5] * lambda_Costate[4,2] + B_Sys[3,5] * lambda_Costate[4,3] + B_Sys[4,5] * lambda_Costate[4,4] + B_Sys[5,5] * lambda_Costate[4,5] + B_Sys[6,5] * lambda_Costate[4,6] + B_Sys[7,5] * lambda_Costate[4,7];

(* Pass 2 Backward Costate & Control Gradient at k=2 *)
lambda_Costate[2,0] := Q_MPC[0,0] * arrMpcErr[2,0] + Q_MPC[0,1] * arrMpcErr[2,1] + Q_MPC[0,2] * arrMpcErr[2,2] + Q_MPC[0,3] * arrMpcErr[2,3] + Q_MPC[0,4] * arrMpcErr[2,4] + Q_MPC[0,5] * arrMpcErr[2,5] + Q_MPC[0,6] * arrMpcErr[2,6] + Q_MPC[0,7] * arrMpcErr[2,7] + A_Sys[0,0] * lambda_Costate[3,0] + A_Sys[1,0] * lambda_Costate[3,1] + A_Sys[2,0] * lambda_Costate[3,2] + A_Sys[3,0] * lambda_Costate[3,3] + A_Sys[4,0] * lambda_Costate[3,4] + A_Sys[5,0] * lambda_Costate[3,5] + A_Sys[6,0] * lambda_Costate[3,6] + A_Sys[7,0] * lambda_Costate[3,7];
lambda_Costate[2,1] := Q_MPC[1,0] * arrMpcErr[2,0] + Q_MPC[1,1] * arrMpcErr[2,1] + Q_MPC[1,2] * arrMpcErr[2,2] + Q_MPC[1,3] * arrMpcErr[2,3] + Q_MPC[1,4] * arrMpcErr[2,4] + Q_MPC[1,5] * arrMpcErr[2,5] + Q_MPC[1,6] * arrMpcErr[2,6] + Q_MPC[1,7] * arrMpcErr[2,7] + A_Sys[0,1] * lambda_Costate[3,0] + A_Sys[1,1] * lambda_Costate[3,1] + A_Sys[2,1] * lambda_Costate[3,2] + A_Sys[3,1] * lambda_Costate[3,3] + A_Sys[4,1] * lambda_Costate[3,4] + A_Sys[5,1] * lambda_Costate[3,5] + A_Sys[6,1] * lambda_Costate[3,6] + A_Sys[7,1] * lambda_Costate[3,7];
lambda_Costate[2,2] := Q_MPC[2,0] * arrMpcErr[2,0] + Q_MPC[2,1] * arrMpcErr[2,1] + Q_MPC[2,2] * arrMpcErr[2,2] + Q_MPC[2,3] * arrMpcErr[2,3] + Q_MPC[2,4] * arrMpcErr[2,4] + Q_MPC[2,5] * arrMpcErr[2,5] + Q_MPC[2,6] * arrMpcErr[2,6] + Q_MPC[2,7] * arrMpcErr[2,7] + A_Sys[0,2] * lambda_Costate[3,0] + A_Sys[1,2] * lambda_Costate[3,1] + A_Sys[2,2] * lambda_Costate[3,2] + A_Sys[3,2] * lambda_Costate[3,3] + A_Sys[4,2] * lambda_Costate[3,4] + A_Sys[5,2] * lambda_Costate[3,5] + A_Sys[6,2] * lambda_Costate[3,6] + A_Sys[7,2] * lambda_Costate[3,7];
lambda_Costate[2,3] := Q_MPC[3,0] * arrMpcErr[2,0] + Q_MPC[3,1] * arrMpcErr[2,1] + Q_MPC[3,2] * arrMpcErr[2,2] + Q_MPC[3,3] * arrMpcErr[2,3] + Q_MPC[3,4] * arrMpcErr[2,4] + Q_MPC[3,5] * arrMpcErr[2,5] + Q_MPC[3,6] * arrMpcErr[2,6] + Q_MPC[3,7] * arrMpcErr[2,7] + A_Sys[0,3] * lambda_Costate[3,0] + A_Sys[1,3] * lambda_Costate[3,1] + A_Sys[2,3] * lambda_Costate[3,2] + A_Sys[3,3] * lambda_Costate[3,3] + A_Sys[4,3] * lambda_Costate[3,4] + A_Sys[5,3] * lambda_Costate[3,5] + A_Sys[6,3] * lambda_Costate[3,6] + A_Sys[7,3] * lambda_Costate[3,7];
lambda_Costate[2,4] := Q_MPC[4,0] * arrMpcErr[2,0] + Q_MPC[4,1] * arrMpcErr[2,1] + Q_MPC[4,2] * arrMpcErr[2,2] + Q_MPC[4,3] * arrMpcErr[2,3] + Q_MPC[4,4] * arrMpcErr[2,4] + Q_MPC[4,5] * arrMpcErr[2,5] + Q_MPC[4,6] * arrMpcErr[2,6] + Q_MPC[4,7] * arrMpcErr[2,7] + A_Sys[0,4] * lambda_Costate[3,0] + A_Sys[1,4] * lambda_Costate[3,1] + A_Sys[2,4] * lambda_Costate[3,2] + A_Sys[3,4] * lambda_Costate[3,3] + A_Sys[4,4] * lambda_Costate[3,4] + A_Sys[5,4] * lambda_Costate[3,5] + A_Sys[6,4] * lambda_Costate[3,6] + A_Sys[7,4] * lambda_Costate[3,7];
lambda_Costate[2,5] := Q_MPC[5,0] * arrMpcErr[2,0] + Q_MPC[5,1] * arrMpcErr[2,1] + Q_MPC[5,2] * arrMpcErr[2,2] + Q_MPC[5,3] * arrMpcErr[2,3] + Q_MPC[5,4] * arrMpcErr[2,4] + Q_MPC[5,5] * arrMpcErr[2,5] + Q_MPC[5,6] * arrMpcErr[2,6] + Q_MPC[5,7] * arrMpcErr[2,7] + A_Sys[0,5] * lambda_Costate[3,0] + A_Sys[1,5] * lambda_Costate[3,1] + A_Sys[2,5] * lambda_Costate[3,2] + A_Sys[3,5] * lambda_Costate[3,3] + A_Sys[4,5] * lambda_Costate[3,4] + A_Sys[5,5] * lambda_Costate[3,5] + A_Sys[6,5] * lambda_Costate[3,6] + A_Sys[7,5] * lambda_Costate[3,7];
lambda_Costate[2,6] := Q_MPC[6,0] * arrMpcErr[2,0] + Q_MPC[6,1] * arrMpcErr[2,1] + Q_MPC[6,2] * arrMpcErr[2,2] + Q_MPC[6,3] * arrMpcErr[2,3] + Q_MPC[6,4] * arrMpcErr[2,4] + Q_MPC[6,5] * arrMpcErr[2,5] + Q_MPC[6,6] * arrMpcErr[2,6] + Q_MPC[6,7] * arrMpcErr[2,7] + A_Sys[0,6] * lambda_Costate[3,0] + A_Sys[1,6] * lambda_Costate[3,1] + A_Sys[2,6] * lambda_Costate[3,2] + A_Sys[3,6] * lambda_Costate[3,3] + A_Sys[4,6] * lambda_Costate[3,4] + A_Sys[5,6] * lambda_Costate[3,5] + A_Sys[6,6] * lambda_Costate[3,6] + A_Sys[7,6] * lambda_Costate[3,7];
lambda_Costate[2,7] := Q_MPC[7,0] * arrMpcErr[2,0] + Q_MPC[7,1] * arrMpcErr[2,1] + Q_MPC[7,2] * arrMpcErr[2,2] + Q_MPC[7,3] * arrMpcErr[2,3] + Q_MPC[7,4] * arrMpcErr[2,4] + Q_MPC[7,5] * arrMpcErr[2,5] + Q_MPC[7,6] * arrMpcErr[2,6] + Q_MPC[7,7] * arrMpcErr[2,7] + A_Sys[0,7] * lambda_Costate[3,0] + A_Sys[1,7] * lambda_Costate[3,1] + A_Sys[2,7] * lambda_Costate[3,2] + A_Sys[3,7] * lambda_Costate[3,3] + A_Sys[4,7] * lambda_Costate[3,4] + A_Sys[5,7] * lambda_Costate[3,5] + A_Sys[6,7] * lambda_Costate[3,6] + A_Sys[7,7] * lambda_Costate[3,7];
u_Grad[2,0] := R_MPC[0,0] * u_Horiz[2,0] + B_Sys[0,0] * lambda_Costate[3,0] + B_Sys[1,0] * lambda_Costate[3,1] + B_Sys[2,0] * lambda_Costate[3,2] + B_Sys[3,0] * lambda_Costate[3,3] + B_Sys[4,0] * lambda_Costate[3,4] + B_Sys[5,0] * lambda_Costate[3,5] + B_Sys[6,0] * lambda_Costate[3,6] + B_Sys[7,0] * lambda_Costate[3,7];
u_Grad[2,1] := R_MPC[1,1] * u_Horiz[2,1] + B_Sys[0,1] * lambda_Costate[3,0] + B_Sys[1,1] * lambda_Costate[3,1] + B_Sys[2,1] * lambda_Costate[3,2] + B_Sys[3,1] * lambda_Costate[3,3] + B_Sys[4,1] * lambda_Costate[3,4] + B_Sys[5,1] * lambda_Costate[3,5] + B_Sys[6,1] * lambda_Costate[3,6] + B_Sys[7,1] * lambda_Costate[3,7];
u_Grad[2,2] := R_MPC[2,2] * u_Horiz[2,2] + B_Sys[0,2] * lambda_Costate[3,0] + B_Sys[1,2] * lambda_Costate[3,1] + B_Sys[2,2] * lambda_Costate[3,2] + B_Sys[3,2] * lambda_Costate[3,3] + B_Sys[4,2] * lambda_Costate[3,4] + B_Sys[5,2] * lambda_Costate[3,5] + B_Sys[6,2] * lambda_Costate[3,6] + B_Sys[7,2] * lambda_Costate[3,7];
u_Grad[2,3] := R_MPC[3,3] * u_Horiz[2,3] + B_Sys[0,3] * lambda_Costate[3,0] + B_Sys[1,3] * lambda_Costate[3,1] + B_Sys[2,3] * lambda_Costate[3,2] + B_Sys[3,3] * lambda_Costate[3,3] + B_Sys[4,3] * lambda_Costate[3,4] + B_Sys[5,3] * lambda_Costate[3,5] + B_Sys[6,3] * lambda_Costate[3,6] + B_Sys[7,3] * lambda_Costate[3,7];
u_Grad[2,4] := R_MPC[4,4] * u_Horiz[2,4] + B_Sys[0,4] * lambda_Costate[3,0] + B_Sys[1,4] * lambda_Costate[3,1] + B_Sys[2,4] * lambda_Costate[3,2] + B_Sys[3,4] * lambda_Costate[3,3] + B_Sys[4,4] * lambda_Costate[3,4] + B_Sys[5,4] * lambda_Costate[3,5] + B_Sys[6,4] * lambda_Costate[3,6] + B_Sys[7,4] * lambda_Costate[3,7];
u_Grad[2,5] := R_MPC[5,5] * u_Horiz[2,5] + B_Sys[0,5] * lambda_Costate[3,0] + B_Sys[1,5] * lambda_Costate[3,1] + B_Sys[2,5] * lambda_Costate[3,2] + B_Sys[3,5] * lambda_Costate[3,3] + B_Sys[4,5] * lambda_Costate[3,4] + B_Sys[5,5] * lambda_Costate[3,5] + B_Sys[6,5] * lambda_Costate[3,6] + B_Sys[7,5] * lambda_Costate[3,7];

(* Pass 2 Backward Costate & Control Gradient at k=1 *)
lambda_Costate[1,0] := Q_MPC[0,0] * arrMpcErr[1,0] + Q_MPC[0,1] * arrMpcErr[1,1] + Q_MPC[0,2] * arrMpcErr[1,2] + Q_MPC[0,3] * arrMpcErr[1,3] + Q_MPC[0,4] * arrMpcErr[1,4] + Q_MPC[0,5] * arrMpcErr[1,5] + Q_MPC[0,6] * arrMpcErr[1,6] + Q_MPC[0,7] * arrMpcErr[1,7] + A_Sys[0,0] * lambda_Costate[2,0] + A_Sys[1,0] * lambda_Costate[2,1] + A_Sys[2,0] * lambda_Costate[2,2] + A_Sys[3,0] * lambda_Costate[2,3] + A_Sys[4,0] * lambda_Costate[2,4] + A_Sys[5,0] * lambda_Costate[2,5] + A_Sys[6,0] * lambda_Costate[2,6] + A_Sys[7,0] * lambda_Costate[2,7];
lambda_Costate[1,1] := Q_MPC[1,0] * arrMpcErr[1,0] + Q_MPC[1,1] * arrMpcErr[1,1] + Q_MPC[1,2] * arrMpcErr[1,2] + Q_MPC[1,3] * arrMpcErr[1,3] + Q_MPC[1,4] * arrMpcErr[1,4] + Q_MPC[1,5] * arrMpcErr[1,5] + Q_MPC[1,6] * arrMpcErr[1,6] + Q_MPC[1,7] * arrMpcErr[1,7] + A_Sys[0,1] * lambda_Costate[2,0] + A_Sys[1,1] * lambda_Costate[2,1] + A_Sys[2,1] * lambda_Costate[2,2] + A_Sys[3,1] * lambda_Costate[2,3] + A_Sys[4,1] * lambda_Costate[2,4] + A_Sys[5,1] * lambda_Costate[2,5] + A_Sys[6,1] * lambda_Costate[2,6] + A_Sys[7,1] * lambda_Costate[2,7];
lambda_Costate[1,2] := Q_MPC[2,0] * arrMpcErr[1,0] + Q_MPC[2,1] * arrMpcErr[1,1] + Q_MPC[2,2] * arrMpcErr[1,2] + Q_MPC[2,3] * arrMpcErr[1,3] + Q_MPC[2,4] * arrMpcErr[1,4] + Q_MPC[2,5] * arrMpcErr[1,5] + Q_MPC[2,6] * arrMpcErr[1,6] + Q_MPC[2,7] * arrMpcErr[1,7] + A_Sys[0,2] * lambda_Costate[2,0] + A_Sys[1,2] * lambda_Costate[2,1] + A_Sys[2,2] * lambda_Costate[2,2] + A_Sys[3,2] * lambda_Costate[2,3] + A_Sys[4,2] * lambda_Costate[2,4] + A_Sys[5,2] * lambda_Costate[2,5] + A_Sys[6,2] * lambda_Costate[2,6] + A_Sys[7,2] * lambda_Costate[2,7];
lambda_Costate[1,3] := Q_MPC[3,0] * arrMpcErr[1,0] + Q_MPC[3,1] * arrMpcErr[1,1] + Q_MPC[3,2] * arrMpcErr[1,2] + Q_MPC[3,3] * arrMpcErr[1,3] + Q_MPC[3,4] * arrMpcErr[1,4] + Q_MPC[3,5] * arrMpcErr[1,5] + Q_MPC[3,6] * arrMpcErr[1,6] + Q_MPC[3,7] * arrMpcErr[1,7] + A_Sys[0,3] * lambda_Costate[2,0] + A_Sys[1,3] * lambda_Costate[2,1] + A_Sys[2,3] * lambda_Costate[2,2] + A_Sys[3,3] * lambda_Costate[2,3] + A_Sys[4,3] * lambda_Costate[2,4] + A_Sys[5,3] * lambda_Costate[2,5] + A_Sys[6,3] * lambda_Costate[2,6] + A_Sys[7,3] * lambda_Costate[2,7];
lambda_Costate[1,4] := Q_MPC[4,0] * arrMpcErr[1,0] + Q_MPC[4,1] * arrMpcErr[1,1] + Q_MPC[4,2] * arrMpcErr[1,2] + Q_MPC[4,3] * arrMpcErr[1,3] + Q_MPC[4,4] * arrMpcErr[1,4] + Q_MPC[4,5] * arrMpcErr[1,5] + Q_MPC[4,6] * arrMpcErr[1,6] + Q_MPC[4,7] * arrMpcErr[1,7] + A_Sys[0,4] * lambda_Costate[2,0] + A_Sys[1,4] * lambda_Costate[2,1] + A_Sys[2,4] * lambda_Costate[2,2] + A_Sys[3,4] * lambda_Costate[2,3] + A_Sys[4,4] * lambda_Costate[2,4] + A_Sys[5,4] * lambda_Costate[2,5] + A_Sys[6,4] * lambda_Costate[2,6] + A_Sys[7,4] * lambda_Costate[2,7];
lambda_Costate[1,5] := Q_MPC[5,0] * arrMpcErr[1,0] + Q_MPC[5,1] * arrMpcErr[1,1] + Q_MPC[5,2] * arrMpcErr[1,2] + Q_MPC[5,3] * arrMpcErr[1,3] + Q_MPC[5,4] * arrMpcErr[1,4] + Q_MPC[5,5] * arrMpcErr[1,5] + Q_MPC[5,6] * arrMpcErr[1,6] + Q_MPC[5,7] * arrMpcErr[1,7] + A_Sys[0,5] * lambda_Costate[2,0] + A_Sys[1,5] * lambda_Costate[2,1] + A_Sys[2,5] * lambda_Costate[2,2] + A_Sys[3,5] * lambda_Costate[2,3] + A_Sys[4,5] * lambda_Costate[2,4] + A_Sys[5,5] * lambda_Costate[2,5] + A_Sys[6,5] * lambda_Costate[2,6] + A_Sys[7,5] * lambda_Costate[2,7];
lambda_Costate[1,6] := Q_MPC[6,0] * arrMpcErr[1,0] + Q_MPC[6,1] * arrMpcErr[1,1] + Q_MPC[6,2] * arrMpcErr[1,2] + Q_MPC[6,3] * arrMpcErr[1,3] + Q_MPC[6,4] * arrMpcErr[1,4] + Q_MPC[6,5] * arrMpcErr[1,5] + Q_MPC[6,6] * arrMpcErr[1,6] + Q_MPC[6,7] * arrMpcErr[1,7] + A_Sys[0,6] * lambda_Costate[2,0] + A_Sys[1,6] * lambda_Costate[2,1] + A_Sys[2,6] * lambda_Costate[2,2] + A_Sys[3,6] * lambda_Costate[2,3] + A_Sys[4,6] * lambda_Costate[2,4] + A_Sys[5,6] * lambda_Costate[2,5] + A_Sys[6,6] * lambda_Costate[2,6] + A_Sys[7,6] * lambda_Costate[2,7];
lambda_Costate[1,7] := Q_MPC[7,0] * arrMpcErr[1,0] + Q_MPC[7,1] * arrMpcErr[1,1] + Q_MPC[7,2] * arrMpcErr[1,2] + Q_MPC[7,3] * arrMpcErr[1,3] + Q_MPC[7,4] * arrMpcErr[1,4] + Q_MPC[7,5] * arrMpcErr[1,5] + Q_MPC[7,6] * arrMpcErr[1,6] + Q_MPC[7,7] * arrMpcErr[1,7] + A_Sys[0,7] * lambda_Costate[2,0] + A_Sys[1,7] * lambda_Costate[2,1] + A_Sys[2,7] * lambda_Costate[2,2] + A_Sys[3,7] * lambda_Costate[2,3] + A_Sys[4,7] * lambda_Costate[2,4] + A_Sys[5,7] * lambda_Costate[2,5] + A_Sys[6,7] * lambda_Costate[2,6] + A_Sys[7,7] * lambda_Costate[2,7];
u_Grad[1,0] := R_MPC[0,0] * u_Horiz[1,0] + B_Sys[0,0] * lambda_Costate[2,0] + B_Sys[1,0] * lambda_Costate[2,1] + B_Sys[2,0] * lambda_Costate[2,2] + B_Sys[3,0] * lambda_Costate[2,3] + B_Sys[4,0] * lambda_Costate[2,4] + B_Sys[5,0] * lambda_Costate[2,5] + B_Sys[6,0] * lambda_Costate[2,6] + B_Sys[7,0] * lambda_Costate[2,7];
u_Grad[1,1] := R_MPC[1,1] * u_Horiz[1,1] + B_Sys[0,1] * lambda_Costate[2,0] + B_Sys[1,1] * lambda_Costate[2,1] + B_Sys[2,1] * lambda_Costate[2,2] + B_Sys[3,1] * lambda_Costate[2,3] + B_Sys[4,1] * lambda_Costate[2,4] + B_Sys[5,1] * lambda_Costate[2,5] + B_Sys[6,1] * lambda_Costate[2,6] + B_Sys[7,1] * lambda_Costate[2,7];
u_Grad[1,2] := R_MPC[2,2] * u_Horiz[1,2] + B_Sys[0,2] * lambda_Costate[2,0] + B_Sys[1,2] * lambda_Costate[2,1] + B_Sys[2,2] * lambda_Costate[2,2] + B_Sys[3,2] * lambda_Costate[2,3] + B_Sys[4,2] * lambda_Costate[2,4] + B_Sys[5,2] * lambda_Costate[2,5] + B_Sys[6,2] * lambda_Costate[2,6] + B_Sys[7,2] * lambda_Costate[2,7];
u_Grad[1,3] := R_MPC[3,3] * u_Horiz[1,3] + B_Sys[0,3] * lambda_Costate[2,0] + B_Sys[1,3] * lambda_Costate[2,1] + B_Sys[2,3] * lambda_Costate[2,2] + B_Sys[3,3] * lambda_Costate[2,3] + B_Sys[4,3] * lambda_Costate[2,4] + B_Sys[5,3] * lambda_Costate[2,5] + B_Sys[6,3] * lambda_Costate[2,6] + B_Sys[7,3] * lambda_Costate[2,7];
u_Grad[1,4] := R_MPC[4,4] * u_Horiz[1,4] + B_Sys[0,4] * lambda_Costate[2,0] + B_Sys[1,4] * lambda_Costate[2,1] + B_Sys[2,4] * lambda_Costate[2,2] + B_Sys[3,4] * lambda_Costate[2,3] + B_Sys[4,4] * lambda_Costate[2,4] + B_Sys[5,4] * lambda_Costate[2,5] + B_Sys[6,4] * lambda_Costate[2,6] + B_Sys[7,4] * lambda_Costate[2,7];
u_Grad[1,5] := R_MPC[5,5] * u_Horiz[1,5] + B_Sys[0,5] * lambda_Costate[2,0] + B_Sys[1,5] * lambda_Costate[2,1] + B_Sys[2,5] * lambda_Costate[2,2] + B_Sys[3,5] * lambda_Costate[2,3] + B_Sys[4,5] * lambda_Costate[2,4] + B_Sys[5,5] * lambda_Costate[2,5] + B_Sys[6,5] * lambda_Costate[2,6] + B_Sys[7,5] * lambda_Costate[2,7];

(* Pass 2 Backward Costate & Control Gradient at k=0 *)
lambda_Costate[0,0] := Q_MPC[0,0] * arrMpcErr[0,0] + Q_MPC[0,1] * arrMpcErr[0,1] + Q_MPC[0,2] * arrMpcErr[0,2] + Q_MPC[0,3] * arrMpcErr[0,3] + Q_MPC[0,4] * arrMpcErr[0,4] + Q_MPC[0,5] * arrMpcErr[0,5] + Q_MPC[0,6] * arrMpcErr[0,6] + Q_MPC[0,7] * arrMpcErr[0,7] + A_Sys[0,0] * lambda_Costate[1,0] + A_Sys[1,0] * lambda_Costate[1,1] + A_Sys[2,0] * lambda_Costate[1,2] + A_Sys[3,0] * lambda_Costate[1,3] + A_Sys[4,0] * lambda_Costate[1,4] + A_Sys[5,0] * lambda_Costate[1,5] + A_Sys[6,0] * lambda_Costate[1,6] + A_Sys[7,0] * lambda_Costate[1,7];
lambda_Costate[0,1] := Q_MPC[1,0] * arrMpcErr[0,0] + Q_MPC[1,1] * arrMpcErr[0,1] + Q_MPC[1,2] * arrMpcErr[0,2] + Q_MPC[1,3] * arrMpcErr[0,3] + Q_MPC[1,4] * arrMpcErr[0,4] + Q_MPC[1,5] * arrMpcErr[0,5] + Q_MPC[1,6] * arrMpcErr[0,6] + Q_MPC[1,7] * arrMpcErr[0,7] + A_Sys[0,1] * lambda_Costate[1,0] + A_Sys[1,1] * lambda_Costate[1,1] + A_Sys[2,1] * lambda_Costate[1,2] + A_Sys[3,1] * lambda_Costate[1,3] + A_Sys[4,1] * lambda_Costate[1,4] + A_Sys[5,1] * lambda_Costate[1,5] + A_Sys[6,1] * lambda_Costate[1,6] + A_Sys[7,1] * lambda_Costate[1,7];
lambda_Costate[0,2] := Q_MPC[2,0] * arrMpcErr[0,0] + Q_MPC[2,1] * arrMpcErr[0,1] + Q_MPC[2,2] * arrMpcErr[0,2] + Q_MPC[2,3] * arrMpcErr[0,3] + Q_MPC[2,4] * arrMpcErr[0,4] + Q_MPC[2,5] * arrMpcErr[0,5] + Q_MPC[2,6] * arrMpcErr[0,6] + Q_MPC[2,7] * arrMpcErr[0,7] + A_Sys[0,2] * lambda_Costate[1,0] + A_Sys[1,2] * lambda_Costate[1,1] + A_Sys[2,2] * lambda_Costate[1,2] + A_Sys[3,2] * lambda_Costate[1,3] + A_Sys[4,2] * lambda_Costate[1,4] + A_Sys[5,2] * lambda_Costate[1,5] + A_Sys[6,2] * lambda_Costate[1,6] + A_Sys[7,2] * lambda_Costate[1,7];
lambda_Costate[0,3] := Q_MPC[3,0] * arrMpcErr[0,0] + Q_MPC[3,1] * arrMpcErr[0,1] + Q_MPC[3,2] * arrMpcErr[0,2] + Q_MPC[3,3] * arrMpcErr[0,3] + Q_MPC[3,4] * arrMpcErr[0,4] + Q_MPC[3,5] * arrMpcErr[0,5] + Q_MPC[3,6] * arrMpcErr[0,6] + Q_MPC[3,7] * arrMpcErr[0,7] + A_Sys[0,3] * lambda_Costate[1,0] + A_Sys[1,3] * lambda_Costate[1,1] + A_Sys[2,3] * lambda_Costate[1,2] + A_Sys[3,3] * lambda_Costate[1,3] + A_Sys[4,3] * lambda_Costate[1,4] + A_Sys[5,3] * lambda_Costate[1,5] + A_Sys[6,3] * lambda_Costate[1,6] + A_Sys[7,3] * lambda_Costate[1,7];
lambda_Costate[0,4] := Q_MPC[4,0] * arrMpcErr[0,0] + Q_MPC[4,1] * arrMpcErr[0,1] + Q_MPC[4,2] * arrMpcErr[0,2] + Q_MPC[4,3] * arrMpcErr[0,3] + Q_MPC[4,4] * arrMpcErr[0,4] + Q_MPC[4,5] * arrMpcErr[0,5] + Q_MPC[4,6] * arrMpcErr[0,6] + Q_MPC[4,7] * arrMpcErr[0,7] + A_Sys[0,4] * lambda_Costate[1,0] + A_Sys[1,4] * lambda_Costate[1,1] + A_Sys[2,4] * lambda_Costate[1,2] + A_Sys[3,4] * lambda_Costate[1,3] + A_Sys[4,4] * lambda_Costate[1,4] + A_Sys[5,4] * lambda_Costate[1,5] + A_Sys[6,4] * lambda_Costate[1,6] + A_Sys[7,4] * lambda_Costate[1,7];
lambda_Costate[0,5] := Q_MPC[5,0] * arrMpcErr[0,0] + Q_MPC[5,1] * arrMpcErr[0,1] + Q_MPC[5,2] * arrMpcErr[0,2] + Q_MPC[5,3] * arrMpcErr[0,3] + Q_MPC[5,4] * arrMpcErr[0,4] + Q_MPC[5,5] * arrMpcErr[0,5] + Q_MPC[5,6] * arrMpcErr[0,6] + Q_MPC[5,7] * arrMpcErr[0,7] + A_Sys[0,5] * lambda_Costate[1,0] + A_Sys[1,5] * lambda_Costate[1,1] + A_Sys[2,5] * lambda_Costate[1,2] + A_Sys[3,5] * lambda_Costate[1,3] + A_Sys[4,5] * lambda_Costate[1,4] + A_Sys[5,5] * lambda_Costate[1,5] + A_Sys[6,5] * lambda_Costate[1,6] + A_Sys[7,5] * lambda_Costate[1,7];
lambda_Costate[0,6] := Q_MPC[6,0] * arrMpcErr[0,0] + Q_MPC[6,1] * arrMpcErr[0,1] + Q_MPC[6,2] * arrMpcErr[0,2] + Q_MPC[6,3] * arrMpcErr[0,3] + Q_MPC[6,4] * arrMpcErr[0,4] + Q_MPC[6,5] * arrMpcErr[0,5] + Q_MPC[6,6] * arrMpcErr[0,6] + Q_MPC[6,7] * arrMpcErr[0,7] + A_Sys[0,6] * lambda_Costate[1,0] + A_Sys[1,6] * lambda_Costate[1,1] + A_Sys[2,6] * lambda_Costate[1,2] + A_Sys[3,6] * lambda_Costate[1,3] + A_Sys[4,6] * lambda_Costate[1,4] + A_Sys[5,6] * lambda_Costate[1,5] + A_Sys[6,6] * lambda_Costate[1,6] + A_Sys[7,6] * lambda_Costate[1,7];
lambda_Costate[0,7] := Q_MPC[7,0] * arrMpcErr[0,0] + Q_MPC[7,1] * arrMpcErr[0,1] + Q_MPC[7,2] * arrMpcErr[0,2] + Q_MPC[7,3] * arrMpcErr[0,3] + Q_MPC[7,4] * arrMpcErr[0,4] + Q_MPC[7,5] * arrMpcErr[0,5] + Q_MPC[7,6] * arrMpcErr[0,6] + Q_MPC[7,7] * arrMpcErr[0,7] + A_Sys[0,7] * lambda_Costate[1,0] + A_Sys[1,7] * lambda_Costate[1,1] + A_Sys[2,7] * lambda_Costate[1,2] + A_Sys[3,7] * lambda_Costate[1,3] + A_Sys[4,7] * lambda_Costate[1,4] + A_Sys[5,7] * lambda_Costate[1,5] + A_Sys[6,7] * lambda_Costate[1,6] + A_Sys[7,7] * lambda_Costate[1,7];
u_Grad[0,0] := R_MPC[0,0] * u_Horiz[0,0] + B_Sys[0,0] * lambda_Costate[1,0] + B_Sys[1,0] * lambda_Costate[1,1] + B_Sys[2,0] * lambda_Costate[1,2] + B_Sys[3,0] * lambda_Costate[1,3] + B_Sys[4,0] * lambda_Costate[1,4] + B_Sys[5,0] * lambda_Costate[1,5] + B_Sys[6,0] * lambda_Costate[1,6] + B_Sys[7,0] * lambda_Costate[1,7];
u_Grad[0,1] := R_MPC[1,1] * u_Horiz[0,1] + B_Sys[0,1] * lambda_Costate[1,0] + B_Sys[1,1] * lambda_Costate[1,1] + B_Sys[2,1] * lambda_Costate[1,2] + B_Sys[3,1] * lambda_Costate[1,3] + B_Sys[4,1] * lambda_Costate[1,4] + B_Sys[5,1] * lambda_Costate[1,5] + B_Sys[6,1] * lambda_Costate[1,6] + B_Sys[7,1] * lambda_Costate[1,7];
u_Grad[0,2] := R_MPC[2,2] * u_Horiz[0,2] + B_Sys[0,2] * lambda_Costate[1,0] + B_Sys[1,2] * lambda_Costate[1,1] + B_Sys[2,2] * lambda_Costate[1,2] + B_Sys[3,2] * lambda_Costate[1,3] + B_Sys[4,2] * lambda_Costate[1,4] + B_Sys[5,2] * lambda_Costate[1,5] + B_Sys[6,2] * lambda_Costate[1,6] + B_Sys[7,2] * lambda_Costate[1,7];
u_Grad[0,3] := R_MPC[3,3] * u_Horiz[0,3] + B_Sys[0,3] * lambda_Costate[1,0] + B_Sys[1,3] * lambda_Costate[1,1] + B_Sys[2,3] * lambda_Costate[1,2] + B_Sys[3,3] * lambda_Costate[1,3] + B_Sys[4,3] * lambda_Costate[1,4] + B_Sys[5,3] * lambda_Costate[1,5] + B_Sys[6,3] * lambda_Costate[1,6] + B_Sys[7,3] * lambda_Costate[1,7];
u_Grad[0,4] := R_MPC[4,4] * u_Horiz[0,4] + B_Sys[0,4] * lambda_Costate[1,0] + B_Sys[1,4] * lambda_Costate[1,1] + B_Sys[2,4] * lambda_Costate[1,2] + B_Sys[3,4] * lambda_Costate[1,3] + B_Sys[4,4] * lambda_Costate[1,4] + B_Sys[5,4] * lambda_Costate[1,5] + B_Sys[6,4] * lambda_Costate[1,6] + B_Sys[7,4] * lambda_Costate[1,7];
u_Grad[0,5] := R_MPC[5,5] * u_Horiz[0,5] + B_Sys[0,5] * lambda_Costate[1,0] + B_Sys[1,5] * lambda_Costate[1,1] + B_Sys[2,5] * lambda_Costate[1,2] + B_Sys[3,5] * lambda_Costate[1,3] + B_Sys[4,5] * lambda_Costate[1,4] + B_Sys[5,5] * lambda_Costate[1,5] + B_Sys[6,5] * lambda_Costate[1,6] + B_Sys[7,5] * lambda_Costate[1,7];

(* --- Pass 2 Projected Gradient Step with Box & Slew Rate Clamping --- *)
rMpcStepCmd := u_Horiz[0,0] - rMpcAlphaEff * u_Grad[0,0];
rMpcDeltaU := rMpcStepCmd - u_Prev[0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Prev[0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Prev[0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[0,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,1] - rMpcAlphaEff * u_Grad[0,1];
rMpcDeltaU := rMpcStepCmd - u_Prev[1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Prev[1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Prev[1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[0,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,2] - rMpcAlphaEff * u_Grad[0,2];
rMpcDeltaU := rMpcStepCmd - u_Prev[2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Prev[2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Prev[2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[0,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,3] - rMpcAlphaEff * u_Grad[0,3];
rMpcDeltaU := rMpcStepCmd - u_Prev[3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Prev[3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Prev[3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[0,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,4] - rMpcAlphaEff * u_Grad[0,4];
rMpcDeltaU := rMpcStepCmd - u_Prev[4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Prev[4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Prev[4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[0,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[0,5] - rMpcAlphaEff * u_Grad[0,5];
rMpcDeltaU := rMpcStepCmd - u_Prev[5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Prev[5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Prev[5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[0,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,0] - rMpcAlphaEff * u_Grad[1,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[0,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[0,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[1,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,1] - rMpcAlphaEff * u_Grad[1,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[0,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[0,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[1,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,2] - rMpcAlphaEff * u_Grad[1,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[0,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[0,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[1,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,3] - rMpcAlphaEff * u_Grad[1,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[0,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[0,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[1,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,4] - rMpcAlphaEff * u_Grad[1,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[0,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[0,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[1,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[1,5] - rMpcAlphaEff * u_Grad[1,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[0,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[0,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[0,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[1,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,0] - rMpcAlphaEff * u_Grad[2,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[1,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[1,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[2,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,1] - rMpcAlphaEff * u_Grad[2,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[1,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[1,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[2,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,2] - rMpcAlphaEff * u_Grad[2,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[1,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[1,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[2,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,3] - rMpcAlphaEff * u_Grad[2,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[1,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[1,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[2,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,4] - rMpcAlphaEff * u_Grad[2,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[1,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[1,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[2,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[2,5] - rMpcAlphaEff * u_Grad[2,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[1,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[1,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[1,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[2,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,0] - rMpcAlphaEff * u_Grad[3,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[2,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[2,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[3,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,1] - rMpcAlphaEff * u_Grad[3,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[2,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[2,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[3,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,2] - rMpcAlphaEff * u_Grad[3,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[2,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[2,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[3,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,3] - rMpcAlphaEff * u_Grad[3,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[2,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[2,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[3,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,4] - rMpcAlphaEff * u_Grad[3,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[2,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[2,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[3,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[3,5] - rMpcAlphaEff * u_Grad[3,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[2,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[2,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[2,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[3,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,0] - rMpcAlphaEff * u_Grad[4,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[3,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[3,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[4,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,1] - rMpcAlphaEff * u_Grad[4,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[3,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[3,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[4,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,2] - rMpcAlphaEff * u_Grad[4,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[3,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[3,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[4,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,3] - rMpcAlphaEff * u_Grad[4,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[3,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[3,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[4,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,4] - rMpcAlphaEff * u_Grad[4,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[3,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[3,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[4,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[4,5] - rMpcAlphaEff * u_Grad[4,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[3,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[3,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[3,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[4,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,0] - rMpcAlphaEff * u_Grad[5,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[4,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[4,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[5,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,1] - rMpcAlphaEff * u_Grad[5,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[4,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[4,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[5,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,2] - rMpcAlphaEff * u_Grad[5,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[4,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[4,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[5,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,3] - rMpcAlphaEff * u_Grad[5,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[4,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[4,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[5,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,4] - rMpcAlphaEff * u_Grad[5,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[4,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[4,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[5,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[5,5] - rMpcAlphaEff * u_Grad[5,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[4,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[4,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[4,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[5,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,0] - rMpcAlphaEff * u_Grad[6,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[5,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[5,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[6,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,1] - rMpcAlphaEff * u_Grad[6,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[5,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[5,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[6,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,2] - rMpcAlphaEff * u_Grad[6,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[5,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[5,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[6,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,3] - rMpcAlphaEff * u_Grad[6,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[5,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[5,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[6,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,4] - rMpcAlphaEff * u_Grad[6,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[5,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[5,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[6,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[6,5] - rMpcAlphaEff * u_Grad[6,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[5,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[5,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[5,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[6,5] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,0] - rMpcAlphaEff * u_Grad[7,0];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,0];
IF rMpcDeltaU > du_SlewMax[0] THEN
    rMpcStepCmd := u_Horiz[6,0] + du_SlewMax[0];
ELSIF rMpcDeltaU < (-du_SlewMax[0]) THEN
    rMpcStepCmd := u_Horiz[6,0] - du_SlewMax[0];
END_IF;
IF rMpcStepCmd > u_Max[0] THEN
    rMpcStepCmd := u_Max[0];
ELSIF rMpcStepCmd < u_Min[0] THEN
    rMpcStepCmd := u_Min[0];
END_IF;
u_Horiz[7,0] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,1] - rMpcAlphaEff * u_Grad[7,1];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,1];
IF rMpcDeltaU > du_SlewMax[1] THEN
    rMpcStepCmd := u_Horiz[6,1] + du_SlewMax[1];
ELSIF rMpcDeltaU < (-du_SlewMax[1]) THEN
    rMpcStepCmd := u_Horiz[6,1] - du_SlewMax[1];
END_IF;
IF rMpcStepCmd > u_Max[1] THEN
    rMpcStepCmd := u_Max[1];
ELSIF rMpcStepCmd < u_Min[1] THEN
    rMpcStepCmd := u_Min[1];
END_IF;
u_Horiz[7,1] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,2] - rMpcAlphaEff * u_Grad[7,2];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,2];
IF rMpcDeltaU > du_SlewMax[2] THEN
    rMpcStepCmd := u_Horiz[6,2] + du_SlewMax[2];
ELSIF rMpcDeltaU < (-du_SlewMax[2]) THEN
    rMpcStepCmd := u_Horiz[6,2] - du_SlewMax[2];
END_IF;
IF rMpcStepCmd > u_Max[2] THEN
    rMpcStepCmd := u_Max[2];
ELSIF rMpcStepCmd < u_Min[2] THEN
    rMpcStepCmd := u_Min[2];
END_IF;
u_Horiz[7,2] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,3] - rMpcAlphaEff * u_Grad[7,3];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,3];
IF rMpcDeltaU > du_SlewMax[3] THEN
    rMpcStepCmd := u_Horiz[6,3] + du_SlewMax[3];
ELSIF rMpcDeltaU < (-du_SlewMax[3]) THEN
    rMpcStepCmd := u_Horiz[6,3] - du_SlewMax[3];
END_IF;
IF rMpcStepCmd > u_Max[3] THEN
    rMpcStepCmd := u_Max[3];
ELSIF rMpcStepCmd < u_Min[3] THEN
    rMpcStepCmd := u_Min[3];
END_IF;
u_Horiz[7,3] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,4] - rMpcAlphaEff * u_Grad[7,4];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,4];
IF rMpcDeltaU > du_SlewMax[4] THEN
    rMpcStepCmd := u_Horiz[6,4] + du_SlewMax[4];
ELSIF rMpcDeltaU < (-du_SlewMax[4]) THEN
    rMpcStepCmd := u_Horiz[6,4] - du_SlewMax[4];
END_IF;
IF rMpcStepCmd > u_Max[4] THEN
    rMpcStepCmd := u_Max[4];
ELSIF rMpcStepCmd < u_Min[4] THEN
    rMpcStepCmd := u_Min[4];
END_IF;
u_Horiz[7,4] := rMpcStepCmd;
rMpcStepCmd := u_Horiz[7,5] - rMpcAlphaEff * u_Grad[7,5];
rMpcDeltaU := rMpcStepCmd - u_Horiz[6,5];
IF rMpcDeltaU > du_SlewMax[5] THEN
    rMpcStepCmd := u_Horiz[6,5] + du_SlewMax[5];
ELSIF rMpcDeltaU < (-du_SlewMax[5]) THEN
    rMpcStepCmd := u_Horiz[6,5] - du_SlewMax[5];
END_IF;
IF rMpcStepCmd > u_Max[5] THEN
    rMpcStepCmd := u_Max[5];
ELSIF rMpcStepCmd < u_Min[5] THEN
    rMpcStepCmd := u_Min[5];
END_IF;
u_Horiz[7,5] := rMpcStepCmd;
rMpcCostPrev := rMpcCostCurr;

(* --- 3.3 Slow Thermal & N2 Purge Horizon Supervision Loop (N_HORIZON=10) --- *)
rMpcObjectiveCost := rMpcCostCurr;
FOR iIdxK := 0 TO N_HORIZON - 1 DO
    IF iIdxK < N_MPC_STEPS THEN
        rMpcObjectiveCost := rMpcObjectiveCost + 0.001 * ABS(u_Horiz[iIdxK, 1] - u_Horiz[0, 1]);
    END_IF;
END_FOR;

(* --- 3.4 High-Bandwidth Voice-Coil Touchdown Feedforward (<1 ms Settle) --- *)
IF (eState = 6) AND ((iSubStep = 4) OR (iSubStep = 5)) THEN
    rVcaTouchdownDamp_A := -0.65 * rPhysZVelEst_mms - (rSpPreBondForce_N / rVcaForceConst_NperA);
    rZForceFeedFwd_A := (rDynamicRefForce_N / rVcaForceConst_NperA) + rVcaTouchdownDamp_A * 0.25;
ELSE
    rZForceFeedFwd_A := (rDynamicRefForce_N / rVcaForceConst_NperA) * 0.80;
END_IF;

(* Ceramic Pulse-Heater 200 K/s Ramp Feedforward & 4-Zone Spatial Balance *)
IF (eState = 6) AND (iSubStep = 6) THEN
    rHeaterFeedFwd_pct := ((rToolThermalCap_J_K * rSpHeatRampRate_Ks + rToolConvLoss_W_K * (rVotedToolTemp_C - rAmbientTemp_C)) / rMaxHeaterPower_W) * 100.0;
ELSE
    rHeaterFeedFwd_pct := (rToolConvLoss_W_K * (rDynamicRefTemp_C - rAmbientTemp_C) / rMaxHeaterPower_W) * 100.0;
END_IF;

rToolMeanZoneTemp_C := 0.25 * (rVotedToolTemp_C + rToolTempZone2_C + rToolTempZone3_C + rToolTempZone4_C);
rZone2Err_C := rVotedToolTemp_C - rToolTempZone2_C;
rZone3Err_C := rVotedToolTemp_C - rToolTempZone3_C;
rZone4Err_C := rVotedToolTemp_C - rToolTempZone4_C;
rZoneBalanceBias2 := 1.85 * rZone2Err_C;
rZoneBalanceBias3 := 1.85 * rZone3Err_C;
rZoneBalanceBias4 := 2.10 * rZone4Err_C;

(* --- 3.5 Bumpless Auto/Manual Actuator Command Handoff & Safety Gate --- *)
IF bAutoMode AND bEnable AND (NOT bSifGlobalLatched) THEN
    u_Act[0] := u_Horiz[0,0] + 0.15 * rZForceFeedFwd_A;
    u_Act[1] := u_Horiz[0,1] + 0.35 * rHeaterFeedFwd_pct;
    u_Act[2] := u_Horiz[0,2];
    u_Act[3] := u_Horiz[0,3];
    u_Act[4] := u_Horiz[0,4];
    u_Act[5] := u_Horiz[0,5];
ELSE
    u_Act[0] := rManVcaCurrent_A;
    u_Act[1] := rManPulseHeat_pct;
    u_Act[2] := rManPiezoX_um;
    u_Act[3] := rManPiezoY_um;
    u_Act[4] := rManAnvilHeat_pct;
    u_Act[5] := rManN2Flow_slpm;
    (* Bumpless tracking of manual mode into MPC warm-start buffer *)
    u_Horiz[0,0] := u_Act[0];
    u_Horiz[0,1] := u_Act[1];
    u_Horiz[0,2] := u_Act[2];
    u_Horiz[0,3] := u_Act[3];
    u_Horiz[0,4] := u_Act[4];
    u_Horiz[0,5] := u_Act[5];
    u_Horiz[1,0] := u_Act[0];
    u_Horiz[1,1] := u_Act[1];
    u_Horiz[1,2] := u_Act[2];
    u_Horiz[1,3] := u_Act[3];
    u_Horiz[1,4] := u_Act[4];
    u_Horiz[1,5] := u_Act[5];
    u_Horiz[2,0] := u_Act[0];
    u_Horiz[2,1] := u_Act[1];
    u_Horiz[2,2] := u_Act[2];
    u_Horiz[2,3] := u_Act[3];
    u_Horiz[2,4] := u_Act[4];
    u_Horiz[2,5] := u_Act[5];
    u_Horiz[3,0] := u_Act[0];
    u_Horiz[3,1] := u_Act[1];
    u_Horiz[3,2] := u_Act[2];
    u_Horiz[3,3] := u_Act[3];
    u_Horiz[3,4] := u_Act[4];
    u_Horiz[3,5] := u_Act[5];
    u_Horiz[4,0] := u_Act[0];
    u_Horiz[4,1] := u_Act[1];
    u_Horiz[4,2] := u_Act[2];
    u_Horiz[4,3] := u_Act[3];
    u_Horiz[4,4] := u_Act[4];
    u_Horiz[4,5] := u_Act[5];
    u_Horiz[5,0] := u_Act[0];
    u_Horiz[5,1] := u_Act[1];
    u_Horiz[5,2] := u_Act[2];
    u_Horiz[5,3] := u_Act[3];
    u_Horiz[5,4] := u_Act[4];
    u_Horiz[5,5] := u_Act[5];
    u_Horiz[6,0] := u_Act[0];
    u_Horiz[6,1] := u_Act[1];
    u_Horiz[6,2] := u_Act[2];
    u_Horiz[6,3] := u_Act[3];
    u_Horiz[6,4] := u_Act[4];
    u_Horiz[6,5] := u_Act[5];
    u_Horiz[7,0] := u_Act[0];
    u_Horiz[7,1] := u_Act[1];
    u_Horiz[7,2] := u_Act[2];
    u_Horiz[7,3] := u_Act[3];
    u_Horiz[7,4] := u_Act[4];
    u_Horiz[7,5] := u_Act[5];
END_IF;

(* Final Output Saturation & Prev Actuator Storage *)
IF u_Act[0] > u_Max[0] THEN u_Act[0] := u_Max[0]; END_IF;
IF u_Act[0] < u_Min[0] THEN u_Act[0] := u_Min[0]; END_IF;
u_Prev[0] := u_Act[0];
IF u_Act[1] > u_Max[1] THEN u_Act[1] := u_Max[1]; END_IF;
IF u_Act[1] < u_Min[1] THEN u_Act[1] := u_Min[1]; END_IF;
u_Prev[1] := u_Act[1];
IF u_Act[2] > u_Max[2] THEN u_Act[2] := u_Max[2]; END_IF;
IF u_Act[2] < u_Min[2] THEN u_Act[2] := u_Min[2]; END_IF;
u_Prev[2] := u_Act[2];
IF u_Act[3] > u_Max[3] THEN u_Act[3] := u_Max[3]; END_IF;
IF u_Act[3] < u_Min[3] THEN u_Act[3] := u_Min[3]; END_IF;
u_Prev[3] := u_Act[3];
IF u_Act[4] > u_Max[4] THEN u_Act[4] := u_Max[4]; END_IF;
IF u_Act[4] < u_Min[4] THEN u_Act[4] := u_Min[4]; END_IF;
u_Prev[4] := u_Act[4];
IF u_Act[5] > u_Max[5] THEN u_Act[5] := u_Max[5]; END_IF;
IF u_Act[5] < u_Min[5] THEN u_Act[5] := u_Min[5]; END_IF;
u_Prev[5] := u_Act[5];

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(* ============================================================================ *)
(* PackML States: 0=UNDEFINED, 1=CLEARING, 2=STOPPED, 3=STARTING, 4=IDLE,       *)
(* 5=SUSPENDED, 6=EXECUTE, 7=STOPPING, 8=ABORTING, 9=ABORTED, 10=HOLDING,       *)
(* 11=HELD, 12=UNHOLDING, 13=SUSPENDING, 14=UNSUSPENDING, 15=RESETTING,         *)
(* 16=COMPLETING, 17=COMPLETE                                                   *)
(* ============================================================================ *)

IF eState <> ePrevState THEN
    rStateDwell_ms := 0.0;
    ePrevState := eState;
ELSE
    rStateDwell_ms := rStateDwell_ms + rCycleTime_ms;
END_IF;

(* Evaluate Prerequisite Environmental Readiness Flags *)
bPurgeReady := (rVotedO2Conc_ppm < 20.0) AND (rChamberDiffPress_mbar >= 0.8) AND (rN2SupplyPress_bar >= 4.0);
bAnvilThermalReady := (ABS(rVotedAnvilTemp_C - rSpAnvilTemp_C) <= 2.5);
bVisionAligned := (rEstAlignRadialErr_nm < 500.0) AND (ABS(rVisionAlignErrTh_urad) < 50.0);

(* Highest-Priority Safety & Operator Abort Pre-emption *)
IF (bSifGlobalLatched OR bCmdAbort) AND (eState <> 8) AND (eState <> 9) THEN
    eState := 8;
END_IF;

(* Default Discrete Valve & Strobe Commands before State Overrides *)
bCmdVisionStrobeTrig := FALSE;
bCmdDieBlowOffPulse := FALSE;
bBondCycleComplete := FALSE;
bReadyForNextDie := FALSE;
rCmdN2QuenchValve_pct := 0.0;

CASE eState OF
    0:
        (* UNDEFINED -> Transition deterministically to ABORTING or STOPPED *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rAmbientTemp_C;
        IF bSifGlobalLatched THEN
            eState := 8;
        ELSE
            eState := 2;
        END_IF;

    1:
        (* CLEARING -> Safe retract, depressurize voice-coil, verify SIF reset *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := 50.0;
        bCmdAnvilVacuumValve := FALSE;
        bCmdDieColletVacValve := FALSE;
        iSubStep := 0;
        IF (NOT bSifGlobalLatched) AND (rVotedZPos_um >= 24500.0) AND (rStateDwell_ms >= 250.0) THEN
            eState := 2;
        END_IF;

    2:
        (* STOPPED -> Park bond head at top safe clearance, maintain N2 trickle purge *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := 50.0;
        bCmdAnvilVacuumValve := FALSE;
        bCmdDieColletVacValve := FALSE;
        iSubStep := 0;
        IF bCmdReset AND bEnable AND (NOT bSifGlobalLatched) THEN
            eState := 15;
        END_IF;

    3:
        (* STARTING -> Ramp Heated Anvil to 100 deg C, Purge Chamber <20 ppm O2, Pre-heat Tool *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bPurgeReady AND bAnvilThermalReady AND (ABS(rVotedToolTemp_C - rSpPreHeatTemp_C) <= 5.0) AND (rStateDwell_ms >= 500.0) THEN
            iSubStep := 0;
            rSubStepTimer_ms := 0.0;
            eState := 6;
        END_IF;

    4:
        (* IDLE -> Ready at thermal/N2 standby awaiting Start command *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        bReadyForNextDie := TRUE;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bCmdStart AND bEnable AND (iHighestAlarmPriority < 4) THEN
            eState := 3;
        END_IF;

    5:
        (* SUSPENDED -> Wait upstream wafer/substrate feed while maintaining N2 & 100 deg C anvil *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bCmdUnsuspend OR (bSubstratePresent AND bDiePresentOnWafer AND bPurgeReady) THEN
            eState := 14;
        END_IF;

    6:
        (* EXECUTE -> Active 12-Step High-Accuracy Thermal Compression Flip-Chip Bonding Cycle *)
        rSubStepTimer_ms := rSubStepTimer_ms + rCycleTime_ms;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bCmdHold THEN
            eState := 10;
        ELSIF bCmdSuspend OR (NOT bPurgeReady) THEN
            eState := 13;
        ELSIF (iSubStep = 11) AND (NOT bDiePresentOnWafer) THEN
            eState := 16;
        ELSIF rSubStepTimer_ms > 15000.0 THEN
            eState := 10;
        ELSE
            eState := 6;
        END_IF;

    7:
        (* STOPPING -> Controlled de-load, ramp heater to safe idle, retract Z *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := 50.0;
        rDynamicRefZ_um := 25000.0;
        bCmdDieColletVacValve := FALSE;
        bCmdAnvilVacuumValve := FALSE;
        IF (rVotedZPos_um >= 24500.0) AND (rVotedZForce_N <= 1.0) AND (rStateDwell_ms >= 100.0) THEN
            eState := 2;
        END_IF;

    8:
        (* ABORTING -> Immediate torque/heater zeroing & emergency quench *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := 25.0;
        rDynamicRefZ_um := 25000.0;
        rCmdN2QuenchValve_pct := 100.0;
        bCmdDieColletVacValve := FALSE;
        bCmdAnvilVacuumValve := FALSE;
        IF rStateDwell_ms >= 50.0 THEN
            eState := 9;
        END_IF;

    9:
        (* ABORTED -> Latched fault state awaiting operator Clear command *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := 25.0;
        rDynamicRefZ_um := 25000.0;
        IF bCmdClear AND (NOT bSifGlobalLatched) THEN
            eState := 1;
        END_IF;

    10:
        (* HOLDING -> Safe mid-cycle freeze, retract Z above die, drop force *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        rDynamicRefZ_um := 25000.0;
        IF (rVotedZPos_um >= 24000.0) AND (rVotedZForce_N <= 1.5) THEN
            eState := 11;
        ELSIF bCmdStop THEN
            eState := 7;
        END_IF;

    11:
        (* HELD -> Maintain heated anvil & N2 purge awaiting Unhold *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        rDynamicRefZ_um := 25000.0;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bCmdUnhold AND (iHighestAlarmPriority < 4) THEN
            eState := 12;
        END_IF;

    12:
        (* UNHOLDING -> Re-verify purge & thermal envelope before resuming Execute *)
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bPurgeReady AND bAnvilThermalReady AND (rStateDwell_ms >= 150.0) THEN
            iSubStep := 0;
            eState := 6;
        END_IF;

    13:
        (* SUSPENDING -> Controlled park while awaiting wafer/N2 recovery *)
        rDynamicRefForce_N := 0.0;
        rDynamicRefZ_um := 25000.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        IF (rVotedZPos_um >= 24000.0) THEN
            eState := 5;
        ELSIF bCmdStop THEN
            eState := 7;
        END_IF;

    14:
        (* UNSUSPENDING -> Re-establish vision strobe & resume Execute *)
        bCmdVisionStrobeTrig := TRUE;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bPurgeReady AND bAnvilThermalReady AND (rStateDwell_ms >= 100.0) THEN
            iSubStep := 0;
            eState := 6;
        END_IF;

    15:
        (* RESETTING -> Clear non-safety alarms, home Z/Piezo, transition to IDLE *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        iSubStep := 0;
        IF (rVotedZPos_um >= 24500.0) AND (rStateDwell_ms >= 200.0) THEN
            eState := 4;
        END_IF;

    16:
        (* COMPLETING -> Lot/wafer finished, release substrate vacuum & park *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        rDynamicRefTemp_C := rSpPreHeatTemp_C;
        bCmdAnvilVacuumValve := FALSE;
        bCmdDieColletVacValve := FALSE;
        IF (rVotedZPos_um >= 24500.0) AND (rStateDwell_ms >= 150.0) THEN
            eState := 17;
        END_IF;

    17:
        (* COMPLETE -> Wafer lot completed, wait Reset or Stop *)
        rDynamicRefZ_um := 25000.0;
        rDynamicRefForce_N := 0.0;
        IF bCmdStop THEN
            eState := 7;
        ELSIF bCmdReset THEN
            eState := 15;
        END_IF;

    ELSE
        eState := 8;
END_CASE;

(* --- 4.2 TCB Execute 12-Step Sub-Cycle Sequencer (Active when eState = 6) --- *)
IF eState = 6 THEN
    CASE iSubStep OF
        0:
            (* SubStep 0: Lock Substrate on 100 deg C Heated Vacuum Anvil *)
            rDynamicRefZ_um := 25000.0;
            rDynamicRefForce_N := 0.0;
            rDynamicRefTemp_C := rSpPreHeatTemp_C;
            bCmdAnvilVacuumValve := TRUE;
            IF bSubstratePresent AND (rVotedAnvilVac_mbar <= (rSpVacuumHold_mbar + 80.0)) AND bAnvilThermalReady AND bPurgeReady THEN
                iSubStep := 1;
                rSubStepTimer_ms := 0.0;
            ELSIF rSubStepTimer_ms > 5000.0 THEN
                eState := 10;
            END_IF;
        1:
            (* SubStep 1: Pick Die from Wafer & Confirm Collet Vacuum *)
            rDynamicRefZ_um := 18000.0;
            rDynamicRefForce_N := 0.0;
            bCmdDieColletVacValve := TRUE;
            IF bDiePresentOnWafer AND (rDiePickVac_mbar <= (rSpDieVacuum_mbar + 100.0)) AND (rSubStepTimer_ms >= 25.0) THEN
                iSubStep := 2;
                rSubStepTimer_ms := 0.0;
            ELSIF rSubStepTimer_ms > 3000.0 THEN
                eState := 10;
            END_IF;
        2:
            (* SubStep 2: Multi-Camera Up/Down Vision Strobe Capture *)
            rDynamicRefZ_um := 12000.0;
            bCmdVisionStrobeTrig := TRUE;
            IF bVisionDataValid AND (rSubStepTimer_ms >= 5.0) THEN
                iSubStep := 3;
                rSubStepTimer_ms := 0.0;
            ELSIF rSubStepTimer_ms > 1500.0 THEN
                eState := 10;
            END_IF;
        3:
            (* SubStep 3: Closed-Loop Piezo/Air-Bearing Sub-Micron Alignment < 0.5 um *)
            rDynamicRefZ_um := 2500.0;
            IF bVisionAligned AND (ABS(rCoplanarityTiltX_urad) < 25.0) AND (ABS(rCoplanarityTiltY_urad) < 25.0) AND (rSubStepTimer_ms >= 15.0) THEN
                iSubStep := 4;
                rSubStepTimer_ms := 0.0;
                bTouchdownDetected := FALSE;
                bTouchdownSettled := FALSE;
            ELSIF rSubStepTimer_ms > 2000.0 THEN
                eState := 10;
            END_IF;
        4:
            (* SubStep 4: Rapid Z-Approach to Pre-Touchdown Gap 120 um *)
            IF rDynamicRefZ_um > 120.0 THEN
                rDynamicRefZ_um := rDynamicRefZ_um - 25.0;
            ELSE
                rDynamicRefZ_um := 120.0;
            END_IF;
            rDynamicRefForce_N := 0.0;
            IF (rVotedZPos_um <= 135.0) OR (rVotedZForce_N >= 1.5) THEN
                iSubStep := 5;
                rSubStepTimer_ms := 0.0;
                rTouchdownStart_ms := 0.0;
            END_IF;
        5:
            (* SubStep 5: Voice-Coil Soft-Land Touchdown & < 1 ms Force Settle *)
            rDynamicRefZ_um := 0.0;
            rDynamicRefForce_N := rSpPreBondForce_N;
            IF (NOT bTouchdownDetected) AND (rVotedZForce_N >= (0.35 * rSpPreBondForce_N)) THEN
                bTouchdownDetected := TRUE;
                rTouchdownStart_ms := rSubStepTimer_ms;
                rTouchdownZ_um := rVotedZPos_um;
            END_IF;
            IF bTouchdownDetected AND (ABS(rVotedZForce_N - rSpPreBondForce_N) <= (0.025 * rSpPreBondForce_N + 0.3)) THEN
                bTouchdownSettled := TRUE;
                rEstTouchdownSettle_ms := rSubStepTimer_ms - rTouchdownStart_ms;
                iSubStep := 6;
                rSubStepTimer_ms := 0.0;
                rMeasuredPeakForce_N := rVotedZForce_N;
                rMeasuredPeakTemp_C := rVotedToolTemp_C;
            ELSIF rSubStepTimer_ms > 500.0 THEN
                eState := 10;
            END_IF;
        6:
            (* SubStep 6: Ramp Z-Force to Target Bonding Load 0.5..500 N *)
            IF rDynamicRefForce_N < rSpBondForce_N THEN
                rDynamicRefForce_N := rDynamicRefForce_N + (rSpBondForce_N - rSpPreBondForce_N) * 0.05;
                IF rDynamicRefForce_N > rSpBondForce_N THEN rDynamicRefForce_N := rSpBondForce_N; END_IF;
            END_IF;
            IF rVotedZForce_N > rMeasuredPeakForce_N THEN rMeasuredPeakForce_N := rVotedZForce_N; END_IF;
            IF (ABS(rVotedZForce_N - rSpBondForce_N) <= (0.02 * rSpBondForce_N + 0.5)) AND (rSubStepTimer_ms >= 10.0) THEN
                iSubStep := 7;
                rSubStepTimer_ms := 0.0;
            END_IF;
        7:
            (* SubStep 7: Ceramic Pulse-Heater 200 K/s Ramp to Reflow Peak 350..400 deg C *)
            rDynamicRefForce_N := rSpBondForce_N;
            rDynamicRefTemp_C := rDynamicRefTemp_C + rSpHeatRampRate_Ks * rDt_s;
            IF rDynamicRefTemp_C > rSpPeakTemp_C THEN rDynamicRefTemp_C := rSpPeakTemp_C; END_IF;
            IF rVotedToolTemp_C > rMeasuredPeakTemp_C THEN rMeasuredPeakTemp_C := rVotedToolTemp_C; END_IF;
            IF rVotedZForce_N > rMeasuredPeakForce_N THEN rMeasuredPeakForce_N := rVotedZForce_N; END_IF;
            IF (rVotedToolTemp_C >= (rSpPeakTemp_C - 2.5)) THEN
                iSubStep := 8;
                rSubStepTimer_ms := 0.0;
            ELSIF rSubStepTimer_ms > 5000.0 THEN
                eState := 10;
            END_IF;
        8:
            (* SubStep 8: Isothermal & Isobaric Thermal Compression Reflow Dwell *)
            rDynamicRefForce_N := rSpBondForce_N;
            rDynamicRefTemp_C := rSpPeakTemp_C;
            IF rVotedToolTemp_C > rMeasuredPeakTemp_C THEN rMeasuredPeakTemp_C := rVotedToolTemp_C; END_IF;
            IF rVotedZForce_N > rMeasuredPeakForce_N THEN rMeasuredPeakForce_N := rVotedZForce_N; END_IF;
            IF rSubStepTimer_ms >= rSpBondDwell_ms THEN
                rReleaseZ_um := rVotedZPos_um;
                rEstMeasuredBLT_um := rSpTargetBLT_um + (rReleaseZ_um - rTouchdownZ_um) * 0.05;
                iSubStep := 9;
                rSubStepTimer_ms := 0.0;
            END_IF;
        9:
            (* SubStep 9: Active N2 Quench Cool-Down Below Solder Solidus < 180 deg C *)
            rDynamicRefForce_N := 0.65 * rSpBondForce_N;
            rDynamicRefTemp_C := rDynamicRefTemp_C - rSpCoolRampRate_Ks * rDt_s;
            IF rDynamicRefTemp_C < rSpPreHeatTemp_C THEN rDynamicRefTemp_C := rSpPreHeatTemp_C; END_IF;
            rCmdN2QuenchValve_pct := 85.0;
            IF rVotedToolTemp_C <= 180.0 THEN
                iSubStep := 10;
                rSubStepTimer_ms := 0.0;
            ELSIF rSubStepTimer_ms > 8000.0 THEN
                eState := 10;
            END_IF;
        10:
            (* SubStep 10: Collet Vacuum Release, N2 Blow-Off Pulse & Safe Z-Retract *)
            rDynamicRefForce_N := 0.0;
            rDynamicRefTemp_C := rSpPreHeatTemp_C;
            bCmdDieColletVacValve := FALSE;
            IF rSubStepTimer_ms <= 12.0 THEN bCmdDieBlowOffPulse := TRUE; END_IF;
            IF rDynamicRefZ_um < 25000.0 THEN
                rDynamicRefZ_um := rDynamicRefZ_um + 45.0;
                IF rDynamicRefZ_um > 25000.0 THEN rDynamicRefZ_um := 25000.0; END_IF;
            END_IF;
            IF (rVotedZPos_um >= 24500.0) AND (rSubStepTimer_ms >= 35.0) THEN
                iSubStep := 11;
                rSubStepTimer_ms := 0.0;
            END_IF;
        11:
            (* SubStep 11: Post-Bond AOI Verification & Production Counter Commit *)
            bCmdAnvilVacuumValve := FALSE;
            bCmdVisionStrobeTrig := TRUE;
            bBondCycleComplete := TRUE;
            udiBondedDieCount := udiBondedDieCount + 1;
            iSubStep := 0;
            rSubStepTimer_ms := 0.0;
        ELSE
            iSubStep := 0;
    END_CASE;
END_IF;

iPackMLState := eState;
iBondCycleStep := iSubStep;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS & 50-SUBSTRATE SPC ENGINE   *)
(* ============================================================================ *)
iHighestAlarmPriority := 0;
iActiveAlarmCount := 0;

(* --- ISA-18.2 Alarm Channel 00: ZForce_Dynamic [N] --- *)
arrAlmPV[0] := rVotedZForce_N;
arrAlmHH_Lim[0] := 515.0000;
arrAlmH_Lim[0] := 480.0000;
arrAlmL_Lim[0] := -2.0000;
arrAlmLL_Lim[0] := -10.0000;
arrAlmDeadband[0] := 2.0000;
arrAlmOnDelay_ms[0] := 2.00;
arrAlmOffDelay_ms[0] := 10.00;

bAlmRawTrip := (arrAlmPV[0] >= arrAlmHH_Lim[0]) OR (arrAlmPV[0] >= arrAlmH_Lim[0]) OR
               (arrAlmPV[0] <= arrAlmL_Lim[0]) OR (arrAlmPV[0] <= arrAlmLL_Lim[0]);
bAlmRawClear := (arrAlmPV[0] <= (arrAlmH_Lim[0] - arrAlmDeadband[0])) AND
                (arrAlmPV[0] >= (arrAlmL_Lim[0] + arrAlmDeadband[0]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[0] := arrAlmTimerOn_ms[0] + rCycleTime_ms;
    arrAlmTimerOff_ms[0] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[0] := 0.0;
    arrAlmTimerOff_ms[0] := arrAlmTimerOff_ms[0] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[0] >= arrAlmHH_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateHH[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateHH[0] := TRUE;
ELSIF (arrAlmPV[0] <= (arrAlmHH_Lim[0] - arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateHH[0] := FALSE;
END_IF;

IF (arrAlmPV[0] >= arrAlmH_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateH[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateH[0] := TRUE;
ELSIF (arrAlmPV[0] <= (arrAlmH_Lim[0] - arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateH[0] := FALSE;
END_IF;

IF (arrAlmPV[0] <= arrAlmL_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateL[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateL[0] := TRUE;
ELSIF (arrAlmPV[0] >= (arrAlmL_Lim[0] + arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateL[0] := FALSE;
END_IF;

IF (arrAlmPV[0] <= arrAlmLL_Lim[0]) AND (arrAlmTimerOn_ms[0] >= arrAlmOnDelay_ms[0]) THEN
    IF NOT arrAlmStateLL[0] THEN arrAlmUnacked[0] := TRUE; END_IF;
    arrAlmStateLL[0] := TRUE;
ELSIF (arrAlmPV[0] >= (arrAlmLL_Lim[0] + arrAlmDeadband[0])) AND (arrAlmTimerOff_ms[0] >= arrAlmOffDelay_ms[0]) THEN
    arrAlmStateLL[0] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[0] := FALSE;
END_IF;

IF arrAlmShelved[0] THEN
    arrAlmPriority[0] := 0;
ELSIF arrAlmStateHH[0] OR arrAlmStateLL[0] THEN
    arrAlmPriority[0] := 4;
ELSIF arrAlmStateH[0] OR arrAlmStateL[0] THEN
    arrAlmPriority[0] := 2;
ELSE
    arrAlmPriority[0] := 0;
END_IF;

IF arrAlmPriority[0] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[0] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[0];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 01: PulseHeater_Z1_Temp [deg C] --- *)
arrAlmPV[1] := rVotedToolTemp_C;
arrAlmHH_Lim[1] := 435.0000;
arrAlmH_Lim[1] := 410.0000;
arrAlmL_Lim[1] := 15.0000;
arrAlmLL_Lim[1] := 8.0000;
arrAlmDeadband[1] := 3.0000;
arrAlmOnDelay_ms[1] := 5.00;
arrAlmOffDelay_ms[1] := 25.00;

bAlmRawTrip := (arrAlmPV[1] >= arrAlmHH_Lim[1]) OR (arrAlmPV[1] >= arrAlmH_Lim[1]) OR
               (arrAlmPV[1] <= arrAlmL_Lim[1]) OR (arrAlmPV[1] <= arrAlmLL_Lim[1]);
bAlmRawClear := (arrAlmPV[1] <= (arrAlmH_Lim[1] - arrAlmDeadband[1])) AND
                (arrAlmPV[1] >= (arrAlmL_Lim[1] + arrAlmDeadband[1]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[1] := arrAlmTimerOn_ms[1] + rCycleTime_ms;
    arrAlmTimerOff_ms[1] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[1] := 0.0;
    arrAlmTimerOff_ms[1] := arrAlmTimerOff_ms[1] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[1] >= arrAlmHH_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateHH[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateHH[1] := TRUE;
ELSIF (arrAlmPV[1] <= (arrAlmHH_Lim[1] - arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateHH[1] := FALSE;
END_IF;

IF (arrAlmPV[1] >= arrAlmH_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateH[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateH[1] := TRUE;
ELSIF (arrAlmPV[1] <= (arrAlmH_Lim[1] - arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateH[1] := FALSE;
END_IF;

IF (arrAlmPV[1] <= arrAlmL_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateL[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateL[1] := TRUE;
ELSIF (arrAlmPV[1] >= (arrAlmL_Lim[1] + arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateL[1] := FALSE;
END_IF;

IF (arrAlmPV[1] <= arrAlmLL_Lim[1]) AND (arrAlmTimerOn_ms[1] >= arrAlmOnDelay_ms[1]) THEN
    IF NOT arrAlmStateLL[1] THEN arrAlmUnacked[1] := TRUE; END_IF;
    arrAlmStateLL[1] := TRUE;
ELSIF (arrAlmPV[1] >= (arrAlmLL_Lim[1] + arrAlmDeadband[1])) AND (arrAlmTimerOff_ms[1] >= arrAlmOffDelay_ms[1]) THEN
    arrAlmStateLL[1] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[1] := FALSE;
END_IF;

IF arrAlmShelved[1] THEN
    arrAlmPriority[1] := 0;
ELSIF arrAlmStateHH[1] OR arrAlmStateLL[1] THEN
    arrAlmPriority[1] := 4;
ELSIF arrAlmStateH[1] OR arrAlmStateL[1] THEN
    arrAlmPriority[1] := 2;
ELSE
    arrAlmPriority[1] := 0;
END_IF;

IF arrAlmPriority[1] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[1] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[1];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 02: PulseHeater_Z2_Temp [deg C] --- *)
arrAlmPV[2] := rToolTempZone2_C;
arrAlmHH_Lim[2] := 435.0000;
arrAlmH_Lim[2] := 410.0000;
arrAlmL_Lim[2] := 15.0000;
arrAlmLL_Lim[2] := 8.0000;
arrAlmDeadband[2] := 3.0000;
arrAlmOnDelay_ms[2] := 5.00;
arrAlmOffDelay_ms[2] := 25.00;

bAlmRawTrip := (arrAlmPV[2] >= arrAlmHH_Lim[2]) OR (arrAlmPV[2] >= arrAlmH_Lim[2]) OR
               (arrAlmPV[2] <= arrAlmL_Lim[2]) OR (arrAlmPV[2] <= arrAlmLL_Lim[2]);
bAlmRawClear := (arrAlmPV[2] <= (arrAlmH_Lim[2] - arrAlmDeadband[2])) AND
                (arrAlmPV[2] >= (arrAlmL_Lim[2] + arrAlmDeadband[2]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[2] := arrAlmTimerOn_ms[2] + rCycleTime_ms;
    arrAlmTimerOff_ms[2] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[2] := 0.0;
    arrAlmTimerOff_ms[2] := arrAlmTimerOff_ms[2] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[2] >= arrAlmHH_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateHH[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateHH[2] := TRUE;
ELSIF (arrAlmPV[2] <= (arrAlmHH_Lim[2] - arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateHH[2] := FALSE;
END_IF;

IF (arrAlmPV[2] >= arrAlmH_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateH[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateH[2] := TRUE;
ELSIF (arrAlmPV[2] <= (arrAlmH_Lim[2] - arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateH[2] := FALSE;
END_IF;

IF (arrAlmPV[2] <= arrAlmL_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateL[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateL[2] := TRUE;
ELSIF (arrAlmPV[2] >= (arrAlmL_Lim[2] + arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateL[2] := FALSE;
END_IF;

IF (arrAlmPV[2] <= arrAlmLL_Lim[2]) AND (arrAlmTimerOn_ms[2] >= arrAlmOnDelay_ms[2]) THEN
    IF NOT arrAlmStateLL[2] THEN arrAlmUnacked[2] := TRUE; END_IF;
    arrAlmStateLL[2] := TRUE;
ELSIF (arrAlmPV[2] >= (arrAlmLL_Lim[2] + arrAlmDeadband[2])) AND (arrAlmTimerOff_ms[2] >= arrAlmOffDelay_ms[2]) THEN
    arrAlmStateLL[2] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[2] := FALSE;
END_IF;

IF arrAlmShelved[2] THEN
    arrAlmPriority[2] := 0;
ELSIF arrAlmStateHH[2] OR arrAlmStateLL[2] THEN
    arrAlmPriority[2] := 4;
ELSIF arrAlmStateH[2] OR arrAlmStateL[2] THEN
    arrAlmPriority[2] := 2;
ELSE
    arrAlmPriority[2] := 0;
END_IF;

IF arrAlmPriority[2] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[2] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[2];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 03: PulseHeater_Z3_Temp [deg C] --- *)
arrAlmPV[3] := rToolTempZone3_C;
arrAlmHH_Lim[3] := 435.0000;
arrAlmH_Lim[3] := 410.0000;
arrAlmL_Lim[3] := 15.0000;
arrAlmLL_Lim[3] := 8.0000;
arrAlmDeadband[3] := 3.0000;
arrAlmOnDelay_ms[3] := 5.00;
arrAlmOffDelay_ms[3] := 25.00;

bAlmRawTrip := (arrAlmPV[3] >= arrAlmHH_Lim[3]) OR (arrAlmPV[3] >= arrAlmH_Lim[3]) OR
               (arrAlmPV[3] <= arrAlmL_Lim[3]) OR (arrAlmPV[3] <= arrAlmLL_Lim[3]);
bAlmRawClear := (arrAlmPV[3] <= (arrAlmH_Lim[3] - arrAlmDeadband[3])) AND
                (arrAlmPV[3] >= (arrAlmL_Lim[3] + arrAlmDeadband[3]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[3] := arrAlmTimerOn_ms[3] + rCycleTime_ms;
    arrAlmTimerOff_ms[3] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[3] := 0.0;
    arrAlmTimerOff_ms[3] := arrAlmTimerOff_ms[3] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[3] >= arrAlmHH_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateHH[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateHH[3] := TRUE;
ELSIF (arrAlmPV[3] <= (arrAlmHH_Lim[3] - arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateHH[3] := FALSE;
END_IF;

IF (arrAlmPV[3] >= arrAlmH_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateH[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateH[3] := TRUE;
ELSIF (arrAlmPV[3] <= (arrAlmH_Lim[3] - arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateH[3] := FALSE;
END_IF;

IF (arrAlmPV[3] <= arrAlmL_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateL[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateL[3] := TRUE;
ELSIF (arrAlmPV[3] >= (arrAlmL_Lim[3] + arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateL[3] := FALSE;
END_IF;

IF (arrAlmPV[3] <= arrAlmLL_Lim[3]) AND (arrAlmTimerOn_ms[3] >= arrAlmOnDelay_ms[3]) THEN
    IF NOT arrAlmStateLL[3] THEN arrAlmUnacked[3] := TRUE; END_IF;
    arrAlmStateLL[3] := TRUE;
ELSIF (arrAlmPV[3] >= (arrAlmLL_Lim[3] + arrAlmDeadband[3])) AND (arrAlmTimerOff_ms[3] >= arrAlmOffDelay_ms[3]) THEN
    arrAlmStateLL[3] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[3] := FALSE;
END_IF;

IF arrAlmShelved[3] THEN
    arrAlmPriority[3] := 0;
ELSIF arrAlmStateHH[3] OR arrAlmStateLL[3] THEN
    arrAlmPriority[3] := 4;
ELSIF arrAlmStateH[3] OR arrAlmStateL[3] THEN
    arrAlmPriority[3] := 2;
ELSE
    arrAlmPriority[3] := 0;
END_IF;

IF arrAlmPriority[3] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[3] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[3];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 04: PulseHeater_Z4_Temp [deg C] --- *)
arrAlmPV[4] := rToolTempZone4_C;
arrAlmHH_Lim[4] := 435.0000;
arrAlmH_Lim[4] := 410.0000;
arrAlmL_Lim[4] := 15.0000;
arrAlmLL_Lim[4] := 8.0000;
arrAlmDeadband[4] := 3.0000;
arrAlmOnDelay_ms[4] := 5.00;
arrAlmOffDelay_ms[4] := 25.00;

bAlmRawTrip := (arrAlmPV[4] >= arrAlmHH_Lim[4]) OR (arrAlmPV[4] >= arrAlmH_Lim[4]) OR
               (arrAlmPV[4] <= arrAlmL_Lim[4]) OR (arrAlmPV[4] <= arrAlmLL_Lim[4]);
bAlmRawClear := (arrAlmPV[4] <= (arrAlmH_Lim[4] - arrAlmDeadband[4])) AND
                (arrAlmPV[4] >= (arrAlmL_Lim[4] + arrAlmDeadband[4]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[4] := arrAlmTimerOn_ms[4] + rCycleTime_ms;
    arrAlmTimerOff_ms[4] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[4] := 0.0;
    arrAlmTimerOff_ms[4] := arrAlmTimerOff_ms[4] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[4] >= arrAlmHH_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateHH[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateHH[4] := TRUE;
ELSIF (arrAlmPV[4] <= (arrAlmHH_Lim[4] - arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateHH[4] := FALSE;
END_IF;

IF (arrAlmPV[4] >= arrAlmH_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateH[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateH[4] := TRUE;
ELSIF (arrAlmPV[4] <= (arrAlmH_Lim[4] - arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateH[4] := FALSE;
END_IF;

IF (arrAlmPV[4] <= arrAlmL_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateL[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateL[4] := TRUE;
ELSIF (arrAlmPV[4] >= (arrAlmL_Lim[4] + arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateL[4] := FALSE;
END_IF;

IF (arrAlmPV[4] <= arrAlmLL_Lim[4]) AND (arrAlmTimerOn_ms[4] >= arrAlmOnDelay_ms[4]) THEN
    IF NOT arrAlmStateLL[4] THEN arrAlmUnacked[4] := TRUE; END_IF;
    arrAlmStateLL[4] := TRUE;
ELSIF (arrAlmPV[4] >= (arrAlmLL_Lim[4] + arrAlmDeadband[4])) AND (arrAlmTimerOff_ms[4] >= arrAlmOffDelay_ms[4]) THEN
    arrAlmStateLL[4] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[4] := FALSE;
END_IF;

IF arrAlmShelved[4] THEN
    arrAlmPriority[4] := 0;
ELSIF arrAlmStateHH[4] OR arrAlmStateLL[4] THEN
    arrAlmPriority[4] := 4;
ELSIF arrAlmStateH[4] OR arrAlmStateL[4] THEN
    arrAlmPriority[4] := 2;
ELSE
    arrAlmPriority[4] := 0;
END_IF;

IF arrAlmPriority[4] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[4] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[4];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 05: ZAxis_Height [um] --- *)
arrAlmPV[5] := rVotedZPos_um;
arrAlmHH_Lim[5] := 32000.0000;
arrAlmH_Lim[5] := 28000.0000;
arrAlmL_Lim[5] := -150.0000;
arrAlmLL_Lim[5] := -300.0000;
arrAlmDeadband[5] := 10.0000;
arrAlmOnDelay_ms[5] := 5.00;
arrAlmOffDelay_ms[5] := 20.00;

bAlmRawTrip := (arrAlmPV[5] >= arrAlmHH_Lim[5]) OR (arrAlmPV[5] >= arrAlmH_Lim[5]) OR
               (arrAlmPV[5] <= arrAlmL_Lim[5]) OR (arrAlmPV[5] <= arrAlmLL_Lim[5]);
bAlmRawClear := (arrAlmPV[5] <= (arrAlmH_Lim[5] - arrAlmDeadband[5])) AND
                (arrAlmPV[5] >= (arrAlmL_Lim[5] + arrAlmDeadband[5]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[5] := arrAlmTimerOn_ms[5] + rCycleTime_ms;
    arrAlmTimerOff_ms[5] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[5] := 0.0;
    arrAlmTimerOff_ms[5] := arrAlmTimerOff_ms[5] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[5] >= arrAlmHH_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateHH[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateHH[5] := TRUE;
ELSIF (arrAlmPV[5] <= (arrAlmHH_Lim[5] - arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateHH[5] := FALSE;
END_IF;

IF (arrAlmPV[5] >= arrAlmH_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateH[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateH[5] := TRUE;
ELSIF (arrAlmPV[5] <= (arrAlmH_Lim[5] - arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateH[5] := FALSE;
END_IF;

IF (arrAlmPV[5] <= arrAlmL_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateL[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateL[5] := TRUE;
ELSIF (arrAlmPV[5] >= (arrAlmL_Lim[5] + arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateL[5] := FALSE;
END_IF;

IF (arrAlmPV[5] <= arrAlmLL_Lim[5]) AND (arrAlmTimerOn_ms[5] >= arrAlmOnDelay_ms[5]) THEN
    IF NOT arrAlmStateLL[5] THEN arrAlmUnacked[5] := TRUE; END_IF;
    arrAlmStateLL[5] := TRUE;
ELSIF (arrAlmPV[5] >= (arrAlmLL_Lim[5] + arrAlmDeadband[5])) AND (arrAlmTimerOff_ms[5] >= arrAlmOffDelay_ms[5]) THEN
    arrAlmStateLL[5] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[5] := FALSE;
END_IF;

IF arrAlmShelved[5] THEN
    arrAlmPriority[5] := 0;
ELSIF arrAlmStateHH[5] OR arrAlmStateLL[5] THEN
    arrAlmPriority[5] := 4;
ELSIF arrAlmStateH[5] OR arrAlmStateL[5] THEN
    arrAlmPriority[5] := 2;
ELSE
    arrAlmPriority[5] := 0;
END_IF;

IF arrAlmPriority[5] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[5] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[5];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 06: Enclosure_O2_Conc [ppm] --- *)
arrAlmPV[6] := rVotedO2Conc_ppm;
arrAlmHH_Lim[6] := 50.0000;
arrAlmH_Lim[6] := 20.0000;
arrAlmL_Lim[6] := 0.0000;
arrAlmLL_Lim[6] := -1.0000;
arrAlmDeadband[6] := 1.5000;
arrAlmOnDelay_ms[6] := 50.00;
arrAlmOffDelay_ms[6] := 100.00;

bAlmRawTrip := (arrAlmPV[6] >= arrAlmHH_Lim[6]) OR (arrAlmPV[6] >= arrAlmH_Lim[6]) OR
               (arrAlmPV[6] <= arrAlmL_Lim[6]) OR (arrAlmPV[6] <= arrAlmLL_Lim[6]);
bAlmRawClear := (arrAlmPV[6] <= (arrAlmH_Lim[6] - arrAlmDeadband[6])) AND
                (arrAlmPV[6] >= (arrAlmL_Lim[6] + arrAlmDeadband[6]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[6] := arrAlmTimerOn_ms[6] + rCycleTime_ms;
    arrAlmTimerOff_ms[6] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[6] := 0.0;
    arrAlmTimerOff_ms[6] := arrAlmTimerOff_ms[6] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[6] >= arrAlmHH_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateHH[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateHH[6] := TRUE;
ELSIF (arrAlmPV[6] <= (arrAlmHH_Lim[6] - arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateHH[6] := FALSE;
END_IF;

IF (arrAlmPV[6] >= arrAlmH_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateH[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateH[6] := TRUE;
ELSIF (arrAlmPV[6] <= (arrAlmH_Lim[6] - arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateH[6] := FALSE;
END_IF;

IF (arrAlmPV[6] <= arrAlmL_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateL[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateL[6] := TRUE;
ELSIF (arrAlmPV[6] >= (arrAlmL_Lim[6] + arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateL[6] := FALSE;
END_IF;

IF (arrAlmPV[6] <= arrAlmLL_Lim[6]) AND (arrAlmTimerOn_ms[6] >= arrAlmOnDelay_ms[6]) THEN
    IF NOT arrAlmStateLL[6] THEN arrAlmUnacked[6] := TRUE; END_IF;
    arrAlmStateLL[6] := TRUE;
ELSIF (arrAlmPV[6] >= (arrAlmLL_Lim[6] + arrAlmDeadband[6])) AND (arrAlmTimerOff_ms[6] >= arrAlmOffDelay_ms[6]) THEN
    arrAlmStateLL[6] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[6] := FALSE;
END_IF;

IF arrAlmShelved[6] THEN
    arrAlmPriority[6] := 0;
ELSIF arrAlmStateHH[6] OR arrAlmStateLL[6] THEN
    arrAlmPriority[6] := 4;
ELSIF arrAlmStateH[6] OR arrAlmStateL[6] THEN
    arrAlmPriority[6] := 2;
ELSE
    arrAlmPriority[6] := 0;
END_IF;

IF arrAlmPriority[6] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[6] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[6];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 07: Anvil_Vacuum_Hold [mbar] --- *)
arrAlmPV[7] := rVotedAnvilVac_mbar;
arrAlmHH_Lim[7] := -350.0000;
arrAlmH_Lim[7] := -550.0000;
arrAlmL_Lim[7] := -990.0000;
arrAlmLL_Lim[7] := -1010.0000;
arrAlmDeadband[7] := 15.0000;
arrAlmOnDelay_ms[7] := 25.00;
arrAlmOffDelay_ms[7] := 50.00;

bAlmRawTrip := (arrAlmPV[7] >= arrAlmHH_Lim[7]) OR (arrAlmPV[7] >= arrAlmH_Lim[7]) OR
               (arrAlmPV[7] <= arrAlmL_Lim[7]) OR (arrAlmPV[7] <= arrAlmLL_Lim[7]);
bAlmRawClear := (arrAlmPV[7] <= (arrAlmH_Lim[7] - arrAlmDeadband[7])) AND
                (arrAlmPV[7] >= (arrAlmL_Lim[7] + arrAlmDeadband[7]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[7] := arrAlmTimerOn_ms[7] + rCycleTime_ms;
    arrAlmTimerOff_ms[7] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[7] := 0.0;
    arrAlmTimerOff_ms[7] := arrAlmTimerOff_ms[7] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[7] >= arrAlmHH_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateHH[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateHH[7] := TRUE;
ELSIF (arrAlmPV[7] <= (arrAlmHH_Lim[7] - arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateHH[7] := FALSE;
END_IF;

IF (arrAlmPV[7] >= arrAlmH_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateH[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateH[7] := TRUE;
ELSIF (arrAlmPV[7] <= (arrAlmH_Lim[7] - arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateH[7] := FALSE;
END_IF;

IF (arrAlmPV[7] <= arrAlmL_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateL[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateL[7] := TRUE;
ELSIF (arrAlmPV[7] >= (arrAlmL_Lim[7] + arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateL[7] := FALSE;
END_IF;

IF (arrAlmPV[7] <= arrAlmLL_Lim[7]) AND (arrAlmTimerOn_ms[7] >= arrAlmOnDelay_ms[7]) THEN
    IF NOT arrAlmStateLL[7] THEN arrAlmUnacked[7] := TRUE; END_IF;
    arrAlmStateLL[7] := TRUE;
ELSIF (arrAlmPV[7] >= (arrAlmLL_Lim[7] + arrAlmDeadband[7])) AND (arrAlmTimerOff_ms[7] >= arrAlmOffDelay_ms[7]) THEN
    arrAlmStateLL[7] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[7] := FALSE;
END_IF;

IF arrAlmShelved[7] THEN
    arrAlmPriority[7] := 0;
ELSIF arrAlmStateHH[7] OR arrAlmStateLL[7] THEN
    arrAlmPriority[7] := 4;
ELSIF arrAlmStateH[7] OR arrAlmStateL[7] THEN
    arrAlmPriority[7] := 2;
ELSE
    arrAlmPriority[7] := 0;
END_IF;

IF arrAlmPriority[7] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[7] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[7];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 08: Anvil_Stage_Temp [deg C] --- *)
arrAlmPV[8] := rVotedAnvilTemp_C;
arrAlmHH_Lim[8] := 120.0000;
arrAlmH_Lim[8] := 105.0000;
arrAlmL_Lim[8] := 95.0000;
arrAlmLL_Lim[8] := 80.0000;
arrAlmDeadband[8] := 1.0000;
arrAlmOnDelay_ms[8] := 100.00;
arrAlmOffDelay_ms[8] := 200.00;

bAlmRawTrip := (arrAlmPV[8] >= arrAlmHH_Lim[8]) OR (arrAlmPV[8] >= arrAlmH_Lim[8]) OR
               (arrAlmPV[8] <= arrAlmL_Lim[8]) OR (arrAlmPV[8] <= arrAlmLL_Lim[8]);
bAlmRawClear := (arrAlmPV[8] <= (arrAlmH_Lim[8] - arrAlmDeadband[8])) AND
                (arrAlmPV[8] >= (arrAlmL_Lim[8] + arrAlmDeadband[8]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[8] := arrAlmTimerOn_ms[8] + rCycleTime_ms;
    arrAlmTimerOff_ms[8] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[8] := 0.0;
    arrAlmTimerOff_ms[8] := arrAlmTimerOff_ms[8] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[8] >= arrAlmHH_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateHH[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateHH[8] := TRUE;
ELSIF (arrAlmPV[8] <= (arrAlmHH_Lim[8] - arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateHH[8] := FALSE;
END_IF;

IF (arrAlmPV[8] >= arrAlmH_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateH[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateH[8] := TRUE;
ELSIF (arrAlmPV[8] <= (arrAlmH_Lim[8] - arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateH[8] := FALSE;
END_IF;

IF (arrAlmPV[8] <= arrAlmL_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateL[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateL[8] := TRUE;
ELSIF (arrAlmPV[8] >= (arrAlmL_Lim[8] + arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateL[8] := FALSE;
END_IF;

IF (arrAlmPV[8] <= arrAlmLL_Lim[8]) AND (arrAlmTimerOn_ms[8] >= arrAlmOnDelay_ms[8]) THEN
    IF NOT arrAlmStateLL[8] THEN arrAlmUnacked[8] := TRUE; END_IF;
    arrAlmStateLL[8] := TRUE;
ELSIF (arrAlmPV[8] >= (arrAlmLL_Lim[8] + arrAlmDeadband[8])) AND (arrAlmTimerOff_ms[8] >= arrAlmOffDelay_ms[8]) THEN
    arrAlmStateLL[8] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[8] := FALSE;
END_IF;

IF arrAlmShelved[8] THEN
    arrAlmPriority[8] := 0;
ELSIF arrAlmStateHH[8] OR arrAlmStateLL[8] THEN
    arrAlmPriority[8] := 4;
ELSIF arrAlmStateH[8] OR arrAlmStateL[8] THEN
    arrAlmPriority[8] := 2;
ELSE
    arrAlmPriority[8] := 0;
END_IF;

IF arrAlmPriority[8] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[8] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[8];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 09: Align_Radial_Error [nm] --- *)
arrAlmPV[9] := rEstAlignRadialErr_nm;
arrAlmHH_Lim[9] := 1000.0000;
arrAlmH_Lim[9] := 500.0000;
arrAlmL_Lim[9] := -1.0000;
arrAlmLL_Lim[9] := -5.0000;
arrAlmDeadband[9] := 25.0000;
arrAlmOnDelay_ms[9] := 5.00;
arrAlmOffDelay_ms[9] := 20.00;

bAlmRawTrip := (arrAlmPV[9] >= arrAlmHH_Lim[9]) OR (arrAlmPV[9] >= arrAlmH_Lim[9]) OR
               (arrAlmPV[9] <= arrAlmL_Lim[9]) OR (arrAlmPV[9] <= arrAlmLL_Lim[9]);
bAlmRawClear := (arrAlmPV[9] <= (arrAlmH_Lim[9] - arrAlmDeadband[9])) AND
                (arrAlmPV[9] >= (arrAlmL_Lim[9] + arrAlmDeadband[9]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[9] := arrAlmTimerOn_ms[9] + rCycleTime_ms;
    arrAlmTimerOff_ms[9] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[9] := 0.0;
    arrAlmTimerOff_ms[9] := arrAlmTimerOff_ms[9] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[9] >= arrAlmHH_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateHH[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateHH[9] := TRUE;
ELSIF (arrAlmPV[9] <= (arrAlmHH_Lim[9] - arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateHH[9] := FALSE;
END_IF;

IF (arrAlmPV[9] >= arrAlmH_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateH[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateH[9] := TRUE;
ELSIF (arrAlmPV[9] <= (arrAlmH_Lim[9] - arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateH[9] := FALSE;
END_IF;

IF (arrAlmPV[9] <= arrAlmL_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateL[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateL[9] := TRUE;
ELSIF (arrAlmPV[9] >= (arrAlmL_Lim[9] + arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateL[9] := FALSE;
END_IF;

IF (arrAlmPV[9] <= arrAlmLL_Lim[9]) AND (arrAlmTimerOn_ms[9] >= arrAlmOnDelay_ms[9]) THEN
    IF NOT arrAlmStateLL[9] THEN arrAlmUnacked[9] := TRUE; END_IF;
    arrAlmStateLL[9] := TRUE;
ELSIF (arrAlmPV[9] >= (arrAlmLL_Lim[9] + arrAlmDeadband[9])) AND (arrAlmTimerOff_ms[9] >= arrAlmOffDelay_ms[9]) THEN
    arrAlmStateLL[9] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[9] := FALSE;
END_IF;

IF arrAlmShelved[9] THEN
    arrAlmPriority[9] := 0;
ELSIF arrAlmStateHH[9] OR arrAlmStateLL[9] THEN
    arrAlmPriority[9] := 4;
ELSIF arrAlmStateH[9] OR arrAlmStateL[9] THEN
    arrAlmPriority[9] := 2;
ELSE
    arrAlmPriority[9] := 0;
END_IF;

IF arrAlmPriority[9] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[9] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[9];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 10: Coplanarity_TiltX [urad] --- *)
arrAlmPV[10] := rCoplanarityTiltX_urad;
arrAlmHH_Lim[10] := 150.0000;
arrAlmH_Lim[10] := 50.0000;
arrAlmL_Lim[10] := -50.0000;
arrAlmLL_Lim[10] := -150.0000;
arrAlmDeadband[10] := 5.0000;
arrAlmOnDelay_ms[10] := 10.00;
arrAlmOffDelay_ms[10] := 25.00;

bAlmRawTrip := (arrAlmPV[10] >= arrAlmHH_Lim[10]) OR (arrAlmPV[10] >= arrAlmH_Lim[10]) OR
               (arrAlmPV[10] <= arrAlmL_Lim[10]) OR (arrAlmPV[10] <= arrAlmLL_Lim[10]);
bAlmRawClear := (arrAlmPV[10] <= (arrAlmH_Lim[10] - arrAlmDeadband[10])) AND
                (arrAlmPV[10] >= (arrAlmL_Lim[10] + arrAlmDeadband[10]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[10] := arrAlmTimerOn_ms[10] + rCycleTime_ms;
    arrAlmTimerOff_ms[10] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[10] := 0.0;
    arrAlmTimerOff_ms[10] := arrAlmTimerOff_ms[10] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[10] >= arrAlmHH_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateHH[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateHH[10] := TRUE;
ELSIF (arrAlmPV[10] <= (arrAlmHH_Lim[10] - arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateHH[10] := FALSE;
END_IF;

IF (arrAlmPV[10] >= arrAlmH_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateH[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateH[10] := TRUE;
ELSIF (arrAlmPV[10] <= (arrAlmH_Lim[10] - arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateH[10] := FALSE;
END_IF;

IF (arrAlmPV[10] <= arrAlmL_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateL[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateL[10] := TRUE;
ELSIF (arrAlmPV[10] >= (arrAlmL_Lim[10] + arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateL[10] := FALSE;
END_IF;

IF (arrAlmPV[10] <= arrAlmLL_Lim[10]) AND (arrAlmTimerOn_ms[10] >= arrAlmOnDelay_ms[10]) THEN
    IF NOT arrAlmStateLL[10] THEN arrAlmUnacked[10] := TRUE; END_IF;
    arrAlmStateLL[10] := TRUE;
ELSIF (arrAlmPV[10] >= (arrAlmLL_Lim[10] + arrAlmDeadband[10])) AND (arrAlmTimerOff_ms[10] >= arrAlmOffDelay_ms[10]) THEN
    arrAlmStateLL[10] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[10] := FALSE;
END_IF;

IF arrAlmShelved[10] THEN
    arrAlmPriority[10] := 0;
ELSIF arrAlmStateHH[10] OR arrAlmStateLL[10] THEN
    arrAlmPriority[10] := 4;
ELSIF arrAlmStateH[10] OR arrAlmStateL[10] THEN
    arrAlmPriority[10] := 2;
ELSE
    arrAlmPriority[10] := 0;
END_IF;

IF arrAlmPriority[10] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[10] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[10];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 11: Coplanarity_TiltY [urad] --- *)
arrAlmPV[11] := rCoplanarityTiltY_urad;
arrAlmHH_Lim[11] := 150.0000;
arrAlmH_Lim[11] := 50.0000;
arrAlmL_Lim[11] := -50.0000;
arrAlmLL_Lim[11] := -150.0000;
arrAlmDeadband[11] := 5.0000;
arrAlmOnDelay_ms[11] := 10.00;
arrAlmOffDelay_ms[11] := 25.00;

bAlmRawTrip := (arrAlmPV[11] >= arrAlmHH_Lim[11]) OR (arrAlmPV[11] >= arrAlmH_Lim[11]) OR
               (arrAlmPV[11] <= arrAlmL_Lim[11]) OR (arrAlmPV[11] <= arrAlmLL_Lim[11]);
bAlmRawClear := (arrAlmPV[11] <= (arrAlmH_Lim[11] - arrAlmDeadband[11])) AND
                (arrAlmPV[11] >= (arrAlmL_Lim[11] + arrAlmDeadband[11]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[11] := arrAlmTimerOn_ms[11] + rCycleTime_ms;
    arrAlmTimerOff_ms[11] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[11] := 0.0;
    arrAlmTimerOff_ms[11] := arrAlmTimerOff_ms[11] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[11] >= arrAlmHH_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateHH[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateHH[11] := TRUE;
ELSIF (arrAlmPV[11] <= (arrAlmHH_Lim[11] - arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateHH[11] := FALSE;
END_IF;

IF (arrAlmPV[11] >= arrAlmH_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateH[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateH[11] := TRUE;
ELSIF (arrAlmPV[11] <= (arrAlmH_Lim[11] - arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateH[11] := FALSE;
END_IF;

IF (arrAlmPV[11] <= arrAlmL_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateL[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateL[11] := TRUE;
ELSIF (arrAlmPV[11] >= (arrAlmL_Lim[11] + arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateL[11] := FALSE;
END_IF;

IF (arrAlmPV[11] <= arrAlmLL_Lim[11]) AND (arrAlmTimerOn_ms[11] >= arrAlmOnDelay_ms[11]) THEN
    IF NOT arrAlmStateLL[11] THEN arrAlmUnacked[11] := TRUE; END_IF;
    arrAlmStateLL[11] := TRUE;
ELSIF (arrAlmPV[11] >= (arrAlmLL_Lim[11] + arrAlmDeadband[11])) AND (arrAlmTimerOff_ms[11] >= arrAlmOffDelay_ms[11]) THEN
    arrAlmStateLL[11] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[11] := FALSE;
END_IF;

IF arrAlmShelved[11] THEN
    arrAlmPriority[11] := 0;
ELSIF arrAlmStateHH[11] OR arrAlmStateLL[11] THEN
    arrAlmPriority[11] := 4;
ELSIF arrAlmStateH[11] OR arrAlmStateL[11] THEN
    arrAlmPriority[11] := 2;
ELSE
    arrAlmPriority[11] := 0;
END_IF;

IF arrAlmPriority[11] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[11] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[11];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 12: Touchdown_Settle_Time [ms] --- *)
arrAlmPV[12] := rEstTouchdownSettle_ms;
arrAlmHH_Lim[12] := 3.5000;
arrAlmH_Lim[12] := 1.0000;
arrAlmL_Lim[12] := 0.0000;
arrAlmLL_Lim[12] := -0.5000;
arrAlmDeadband[12] := 0.0500;
arrAlmOnDelay_ms[12] := 1.00;
arrAlmOffDelay_ms[12] := 10.00;

bAlmRawTrip := (arrAlmPV[12] >= arrAlmHH_Lim[12]) OR (arrAlmPV[12] >= arrAlmH_Lim[12]) OR
               (arrAlmPV[12] <= arrAlmL_Lim[12]) OR (arrAlmPV[12] <= arrAlmLL_Lim[12]);
bAlmRawClear := (arrAlmPV[12] <= (arrAlmH_Lim[12] - arrAlmDeadband[12])) AND
                (arrAlmPV[12] >= (arrAlmL_Lim[12] + arrAlmDeadband[12]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[12] := arrAlmTimerOn_ms[12] + rCycleTime_ms;
    arrAlmTimerOff_ms[12] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[12] := 0.0;
    arrAlmTimerOff_ms[12] := arrAlmTimerOff_ms[12] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[12] >= arrAlmHH_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateHH[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateHH[12] := TRUE;
ELSIF (arrAlmPV[12] <= (arrAlmHH_Lim[12] - arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateHH[12] := FALSE;
END_IF;

IF (arrAlmPV[12] >= arrAlmH_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateH[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateH[12] := TRUE;
ELSIF (arrAlmPV[12] <= (arrAlmH_Lim[12] - arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateH[12] := FALSE;
END_IF;

IF (arrAlmPV[12] <= arrAlmL_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateL[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateL[12] := TRUE;
ELSIF (arrAlmPV[12] >= (arrAlmL_Lim[12] + arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateL[12] := FALSE;
END_IF;

IF (arrAlmPV[12] <= arrAlmLL_Lim[12]) AND (arrAlmTimerOn_ms[12] >= arrAlmOnDelay_ms[12]) THEN
    IF NOT arrAlmStateLL[12] THEN arrAlmUnacked[12] := TRUE; END_IF;
    arrAlmStateLL[12] := TRUE;
ELSIF (arrAlmPV[12] >= (arrAlmLL_Lim[12] + arrAlmDeadband[12])) AND (arrAlmTimerOff_ms[12] >= arrAlmOffDelay_ms[12]) THEN
    arrAlmStateLL[12] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[12] := FALSE;
END_IF;

IF arrAlmShelved[12] THEN
    arrAlmPriority[12] := 0;
ELSIF arrAlmStateHH[12] OR arrAlmStateLL[12] THEN
    arrAlmPriority[12] := 4;
ELSIF arrAlmStateH[12] OR arrAlmStateL[12] THEN
    arrAlmPriority[12] := 2;
ELSE
    arrAlmPriority[12] := 0;
END_IF;

IF arrAlmPriority[12] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[12] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[12];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 13: N2_Enclosure_DiffPress [mbar] --- *)
arrAlmPV[13] := rChamberDiffPress_mbar;
arrAlmHH_Lim[13] := 12.0000;
arrAlmH_Lim[13] := 6.0000;
arrAlmL_Lim[13] := 0.8000;
arrAlmLL_Lim[13] := 0.2000;
arrAlmDeadband[13] := 0.2000;
arrAlmOnDelay_ms[13] := 50.00;
arrAlmOffDelay_ms[13] := 100.00;

bAlmRawTrip := (arrAlmPV[13] >= arrAlmHH_Lim[13]) OR (arrAlmPV[13] >= arrAlmH_Lim[13]) OR
               (arrAlmPV[13] <= arrAlmL_Lim[13]) OR (arrAlmPV[13] <= arrAlmLL_Lim[13]);
bAlmRawClear := (arrAlmPV[13] <= (arrAlmH_Lim[13] - arrAlmDeadband[13])) AND
                (arrAlmPV[13] >= (arrAlmL_Lim[13] + arrAlmDeadband[13]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[13] := arrAlmTimerOn_ms[13] + rCycleTime_ms;
    arrAlmTimerOff_ms[13] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[13] := 0.0;
    arrAlmTimerOff_ms[13] := arrAlmTimerOff_ms[13] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[13] >= arrAlmHH_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateHH[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateHH[13] := TRUE;
ELSIF (arrAlmPV[13] <= (arrAlmHH_Lim[13] - arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateHH[13] := FALSE;
END_IF;

IF (arrAlmPV[13] >= arrAlmH_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateH[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateH[13] := TRUE;
ELSIF (arrAlmPV[13] <= (arrAlmH_Lim[13] - arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateH[13] := FALSE;
END_IF;

IF (arrAlmPV[13] <= arrAlmL_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateL[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateL[13] := TRUE;
ELSIF (arrAlmPV[13] >= (arrAlmL_Lim[13] + arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateL[13] := FALSE;
END_IF;

IF (arrAlmPV[13] <= arrAlmLL_Lim[13]) AND (arrAlmTimerOn_ms[13] >= arrAlmOnDelay_ms[13]) THEN
    IF NOT arrAlmStateLL[13] THEN arrAlmUnacked[13] := TRUE; END_IF;
    arrAlmStateLL[13] := TRUE;
ELSIF (arrAlmPV[13] >= (arrAlmLL_Lim[13] + arrAlmDeadband[13])) AND (arrAlmTimerOff_ms[13] >= arrAlmOffDelay_ms[13]) THEN
    arrAlmStateLL[13] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[13] := FALSE;
END_IF;

IF arrAlmShelved[13] THEN
    arrAlmPriority[13] := 0;
ELSIF arrAlmStateHH[13] OR arrAlmStateLL[13] THEN
    arrAlmPriority[13] := 4;
ELSIF arrAlmStateH[13] OR arrAlmStateL[13] THEN
    arrAlmPriority[13] := 2;
ELSE
    arrAlmPriority[13] := 0;
END_IF;

IF arrAlmPriority[13] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[13] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[13];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 14: N2_Supply_Header_Press [bar] --- *)
arrAlmPV[14] := rN2SupplyPress_bar;
arrAlmHH_Lim[14] := 8.5000;
arrAlmH_Lim[14] := 7.2000;
arrAlmL_Lim[14] := 4.2000;
arrAlmLL_Lim[14] := 3.5000;
arrAlmDeadband[14] := 0.1500;
arrAlmOnDelay_ms[14] := 50.00;
arrAlmOffDelay_ms[14] := 100.00;

bAlmRawTrip := (arrAlmPV[14] >= arrAlmHH_Lim[14]) OR (arrAlmPV[14] >= arrAlmH_Lim[14]) OR
               (arrAlmPV[14] <= arrAlmL_Lim[14]) OR (arrAlmPV[14] <= arrAlmLL_Lim[14]);
bAlmRawClear := (arrAlmPV[14] <= (arrAlmH_Lim[14] - arrAlmDeadband[14])) AND
                (arrAlmPV[14] >= (arrAlmL_Lim[14] + arrAlmDeadband[14]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[14] := arrAlmTimerOn_ms[14] + rCycleTime_ms;
    arrAlmTimerOff_ms[14] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[14] := 0.0;
    arrAlmTimerOff_ms[14] := arrAlmTimerOff_ms[14] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[14] >= arrAlmHH_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateHH[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateHH[14] := TRUE;
ELSIF (arrAlmPV[14] <= (arrAlmHH_Lim[14] - arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateHH[14] := FALSE;
END_IF;

IF (arrAlmPV[14] >= arrAlmH_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateH[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateH[14] := TRUE;
ELSIF (arrAlmPV[14] <= (arrAlmH_Lim[14] - arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateH[14] := FALSE;
END_IF;

IF (arrAlmPV[14] <= arrAlmL_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateL[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateL[14] := TRUE;
ELSIF (arrAlmPV[14] >= (arrAlmL_Lim[14] + arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateL[14] := FALSE;
END_IF;

IF (arrAlmPV[14] <= arrAlmLL_Lim[14]) AND (arrAlmTimerOn_ms[14] >= arrAlmOnDelay_ms[14]) THEN
    IF NOT arrAlmStateLL[14] THEN arrAlmUnacked[14] := TRUE; END_IF;
    arrAlmStateLL[14] := TRUE;
ELSIF (arrAlmPV[14] >= (arrAlmLL_Lim[14] + arrAlmDeadband[14])) AND (arrAlmTimerOff_ms[14] >= arrAlmOffDelay_ms[14]) THEN
    arrAlmStateLL[14] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[14] := FALSE;
END_IF;

IF arrAlmShelved[14] THEN
    arrAlmPriority[14] := 0;
ELSIF arrAlmStateHH[14] OR arrAlmStateLL[14] THEN
    arrAlmPriority[14] := 4;
ELSIF arrAlmStateH[14] OR arrAlmStateL[14] THEN
    arrAlmPriority[14] := 2;
ELSE
    arrAlmPriority[14] := 0;
END_IF;

IF arrAlmPriority[14] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[14] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[14];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 15: AirBearing_CDA_Press [bar] --- *)
arrAlmPV[15] := rAirBearingSupply_bar;
arrAlmHH_Lim[15] := 6.5000;
arrAlmH_Lim[15] := 5.5000;
arrAlmL_Lim[15] := 3.8000;
arrAlmLL_Lim[15] := 3.2000;
arrAlmDeadband[15] := 0.1000;
arrAlmOnDelay_ms[15] := 25.00;
arrAlmOffDelay_ms[15] := 50.00;

bAlmRawTrip := (arrAlmPV[15] >= arrAlmHH_Lim[15]) OR (arrAlmPV[15] >= arrAlmH_Lim[15]) OR
               (arrAlmPV[15] <= arrAlmL_Lim[15]) OR (arrAlmPV[15] <= arrAlmLL_Lim[15]);
bAlmRawClear := (arrAlmPV[15] <= (arrAlmH_Lim[15] - arrAlmDeadband[15])) AND
                (arrAlmPV[15] >= (arrAlmL_Lim[15] + arrAlmDeadband[15]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[15] := arrAlmTimerOn_ms[15] + rCycleTime_ms;
    arrAlmTimerOff_ms[15] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[15] := 0.0;
    arrAlmTimerOff_ms[15] := arrAlmTimerOff_ms[15] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[15] >= arrAlmHH_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateHH[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateHH[15] := TRUE;
ELSIF (arrAlmPV[15] <= (arrAlmHH_Lim[15] - arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateHH[15] := FALSE;
END_IF;

IF (arrAlmPV[15] >= arrAlmH_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateH[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateH[15] := TRUE;
ELSIF (arrAlmPV[15] <= (arrAlmH_Lim[15] - arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateH[15] := FALSE;
END_IF;

IF (arrAlmPV[15] <= arrAlmL_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateL[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateL[15] := TRUE;
ELSIF (arrAlmPV[15] >= (arrAlmL_Lim[15] + arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateL[15] := FALSE;
END_IF;

IF (arrAlmPV[15] <= arrAlmLL_Lim[15]) AND (arrAlmTimerOn_ms[15] >= arrAlmOnDelay_ms[15]) THEN
    IF NOT arrAlmStateLL[15] THEN arrAlmUnacked[15] := TRUE; END_IF;
    arrAlmStateLL[15] := TRUE;
ELSIF (arrAlmPV[15] >= (arrAlmLL_Lim[15] + arrAlmDeadband[15])) AND (arrAlmTimerOff_ms[15] >= arrAlmOffDelay_ms[15]) THEN
    arrAlmStateLL[15] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[15] := FALSE;
END_IF;

IF arrAlmShelved[15] THEN
    arrAlmPriority[15] := 0;
ELSIF arrAlmStateHH[15] OR arrAlmStateLL[15] THEN
    arrAlmPriority[15] := 4;
ELSIF arrAlmStateH[15] OR arrAlmStateL[15] THEN
    arrAlmPriority[15] := 2;
ELSE
    arrAlmPriority[15] := 0;
END_IF;

IF arrAlmPriority[15] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[15] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[15];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 16: Head_Cooling_Water_Flow [lpm] --- *)
arrAlmPV[16] := rCoolingWaterFlow_lpm;
arrAlmHH_Lim[16] := 9.0000;
arrAlmH_Lim[16] := 7.5000;
arrAlmL_Lim[16] := 2.5000;
arrAlmLL_Lim[16] := 1.8000;
arrAlmDeadband[16] := 0.2000;
arrAlmOnDelay_ms[16] := 50.00;
arrAlmOffDelay_ms[16] := 100.00;

bAlmRawTrip := (arrAlmPV[16] >= arrAlmHH_Lim[16]) OR (arrAlmPV[16] >= arrAlmH_Lim[16]) OR
               (arrAlmPV[16] <= arrAlmL_Lim[16]) OR (arrAlmPV[16] <= arrAlmLL_Lim[16]);
bAlmRawClear := (arrAlmPV[16] <= (arrAlmH_Lim[16] - arrAlmDeadband[16])) AND
                (arrAlmPV[16] >= (arrAlmL_Lim[16] + arrAlmDeadband[16]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[16] := arrAlmTimerOn_ms[16] + rCycleTime_ms;
    arrAlmTimerOff_ms[16] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[16] := 0.0;
    arrAlmTimerOff_ms[16] := arrAlmTimerOff_ms[16] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[16] >= arrAlmHH_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateHH[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateHH[16] := TRUE;
ELSIF (arrAlmPV[16] <= (arrAlmHH_Lim[16] - arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateHH[16] := FALSE;
END_IF;

IF (arrAlmPV[16] >= arrAlmH_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateH[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateH[16] := TRUE;
ELSIF (arrAlmPV[16] <= (arrAlmH_Lim[16] - arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateH[16] := FALSE;
END_IF;

IF (arrAlmPV[16] <= arrAlmL_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateL[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateL[16] := TRUE;
ELSIF (arrAlmPV[16] >= (arrAlmL_Lim[16] + arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateL[16] := FALSE;
END_IF;

IF (arrAlmPV[16] <= arrAlmLL_Lim[16]) AND (arrAlmTimerOn_ms[16] >= arrAlmOnDelay_ms[16]) THEN
    IF NOT arrAlmStateLL[16] THEN arrAlmUnacked[16] := TRUE; END_IF;
    arrAlmStateLL[16] := TRUE;
ELSIF (arrAlmPV[16] >= (arrAlmLL_Lim[16] + arrAlmDeadband[16])) AND (arrAlmTimerOff_ms[16] >= arrAlmOffDelay_ms[16]) THEN
    arrAlmStateLL[16] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[16] := FALSE;
END_IF;

IF arrAlmShelved[16] THEN
    arrAlmPriority[16] := 0;
ELSIF arrAlmStateHH[16] OR arrAlmStateLL[16] THEN
    arrAlmPriority[16] := 4;
ELSIF arrAlmStateH[16] OR arrAlmStateL[16] THEN
    arrAlmPriority[16] := 2;
ELSE
    arrAlmPriority[16] := 0;
END_IF;

IF arrAlmPriority[16] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[16] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[16];
    END_IF;
END_IF;

(* --- ISA-18.2 Alarm Channel 17: VCA_Phase_Current [A] --- *)
arrAlmPV[17] := rVoiceCoilCurrFb_A;
arrAlmHH_Lim[17] := 11.8000;
arrAlmH_Lim[17] := 10.5000;
arrAlmL_Lim[17] := -10.5000;
arrAlmLL_Lim[17] := -11.8000;
arrAlmDeadband[17] := 0.2500;
arrAlmOnDelay_ms[17] := 2.00;
arrAlmOffDelay_ms[17] := 10.00;

bAlmRawTrip := (arrAlmPV[17] >= arrAlmHH_Lim[17]) OR (arrAlmPV[17] >= arrAlmH_Lim[17]) OR
               (arrAlmPV[17] <= arrAlmL_Lim[17]) OR (arrAlmPV[17] <= arrAlmLL_Lim[17]);
bAlmRawClear := (arrAlmPV[17] <= (arrAlmH_Lim[17] - arrAlmDeadband[17])) AND
                (arrAlmPV[17] >= (arrAlmL_Lim[17] + arrAlmDeadband[17]));

IF bAlmRawTrip THEN
    arrAlmTimerOn_ms[17] := arrAlmTimerOn_ms[17] + rCycleTime_ms;
    arrAlmTimerOff_ms[17] := 0.0;
ELSIF bAlmRawClear THEN
    arrAlmTimerOn_ms[17] := 0.0;
    arrAlmTimerOff_ms[17] := arrAlmTimerOff_ms[17] + rCycleTime_ms;
END_IF;

IF (arrAlmPV[17] >= arrAlmHH_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateHH[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateHH[17] := TRUE;
ELSIF (arrAlmPV[17] <= (arrAlmHH_Lim[17] - arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateHH[17] := FALSE;
END_IF;

IF (arrAlmPV[17] >= arrAlmH_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateH[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateH[17] := TRUE;
ELSIF (arrAlmPV[17] <= (arrAlmH_Lim[17] - arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateH[17] := FALSE;
END_IF;

IF (arrAlmPV[17] <= arrAlmL_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateL[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateL[17] := TRUE;
ELSIF (arrAlmPV[17] >= (arrAlmL_Lim[17] + arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateL[17] := FALSE;
END_IF;

IF (arrAlmPV[17] <= arrAlmLL_Lim[17]) AND (arrAlmTimerOn_ms[17] >= arrAlmOnDelay_ms[17]) THEN
    IF NOT arrAlmStateLL[17] THEN arrAlmUnacked[17] := TRUE; END_IF;
    arrAlmStateLL[17] := TRUE;
ELSIF (arrAlmPV[17] >= (arrAlmLL_Lim[17] + arrAlmDeadband[17])) AND (arrAlmTimerOff_ms[17] >= arrAlmOffDelay_ms[17]) THEN
    arrAlmStateLL[17] := FALSE;
END_IF;

IF bAlarmAckAll THEN
    arrAlmUnacked[17] := FALSE;
END_IF;

IF arrAlmShelved[17] THEN
    arrAlmPriority[17] := 0;
ELSIF arrAlmStateHH[17] OR arrAlmStateLL[17] THEN
    arrAlmPriority[17] := 4;
ELSIF arrAlmStateH[17] OR arrAlmStateL[17] THEN
    arrAlmPriority[17] := 2;
ELSE
    arrAlmPriority[17] := 0;
END_IF;

IF arrAlmPriority[17] > 0 THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
    IF arrAlmPriority[17] > iHighestAlarmPriority THEN
        iHighestAlarmPriority := arrAlmPriority[17];
    END_IF;
END_IF;

(* --- 5.2 Rolling 50-Substrate SPC Cpk & Nelson Trend Engine --- *)
IF bSpcResetStats THEN
    FOR iIdxR := 0 TO 49 DO
        arrSpcForceBuf[iIdxR] := rSpBondForce_N;
        arrSpcAlignBuf[iIdxR] := 0.0;
        arrSpcTempBuf[iIdxR] := rSpPeakTemp_C;
        arrSpcBltBuf[iIdxR] := rSpTargetBLT_um;
    END_FOR;
    iSpcWriteIdx := 0;
    iSpcSampleCount := 0;
    bSpcWesternElectricRun := FALSE;
    bSpcTrendAlert := FALSE;
END_IF;

IF bBondCycleComplete AND (NOT bPrevCycleComplete) THEN
    arrSpcForceBuf[iSpcWriteIdx] := rMeasuredPeakForce_N;
    arrSpcAlignBuf[iSpcWriteIdx] := rEstAlignRadialErr_nm;
    arrSpcTempBuf[iSpcWriteIdx] := rMeasuredPeakTemp_C;
    arrSpcBltBuf[iSpcWriteIdx] := rEstMeasuredBLT_um;
    iSpcWriteIdx := (iSpcWriteIdx + 1) MOD 50;
    IF iSpcSampleCount < 50 THEN
        iSpcSampleCount := iSpcSampleCount + 1;
    END_IF;
END_IF;
bPrevCycleComplete := bBondCycleComplete;

IF iSpcSampleCount >= 5 THEN
    (* Compute Rolling Means across valid buffer samples *)
    rSpcSumF := 0.0; rSpcSumA := 0.0; rSpcSumT := 0.0; rSpcSumB := 0.0;
    FOR iIdxR := 0 TO iSpcSampleCount - 1 DO
        rSpcSumF := rSpcSumF + arrSpcForceBuf[iIdxR];
        rSpcSumA := rSpcSumA + arrSpcAlignBuf[iIdxR];
        rSpcSumT := rSpcSumT + arrSpcTempBuf[iIdxR];
        rSpcSumB := rSpcSumB + arrSpcBltBuf[iIdxR];
    END_FOR;
    rSpcInvN := 1.0 / INT_TO_LREAL(iSpcSampleCount);
    rSpcMeanForce := rSpcSumF * rSpcInvN;
    rSpcMeanAlign := rSpcSumA * rSpcInvN;
    rSpcMeanTemp  := rSpcSumT * rSpcInvN;
    rSpcMeanBlt   := rSpcSumB * rSpcInvN;

    (* Compute Sample Standard Deviations sigma *)
    rSpcVarF := 0.0; rSpcVarA := 0.0; rSpcVarT := 0.0; rSpcVarB := 0.0;
    FOR iIdxR := 0 TO iSpcSampleCount - 1 DO
        rSpcVarF := rSpcVarF + (arrSpcForceBuf[iIdxR] - rSpcMeanForce) * (arrSpcForceBuf[iIdxR] - rSpcMeanForce);
        rSpcVarA := rSpcVarA + (arrSpcAlignBuf[iIdxR] - rSpcMeanAlign) * (arrSpcAlignBuf[iIdxR] - rSpcMeanAlign);
        rSpcVarT := rSpcVarT + (arrSpcTempBuf[iIdxR] - rSpcMeanTemp) * (arrSpcTempBuf[iIdxR] - rSpcMeanTemp);
        rSpcVarB := rSpcVarB + (arrSpcBltBuf[iIdxR] - rSpcMeanBlt) * (arrSpcBltBuf[iIdxR] - rSpcMeanBlt);
    END_FOR;
    rSpcInvNm1 := 1.0 / INT_TO_LREAL(iSpcSampleCount - 1);
    rSpcStdForce := SQRT(rSpcVarF * rSpcInvNm1 + 1.0E-6);
    rSpcStdAlign := SQRT(rSpcVarA * rSpcInvNm1 + 1.0E-6);
    rSpcStdTemp  := SQRT(rSpcVarT * rSpcInvNm1 + 1.0E-6);
    rSpcStdBlt   := SQRT(rSpcVarB * rSpcInvNm1 + 1.0E-6);

    (* Evaluate Cpk = MIN((USL - mu)/(3*sigma), (mu - LSL)/(3*sigma)) *)
    (* Force spec: rSpBondForce_N +/- 5% [N] *)
    rSpcCpu := ((rSpBondForce_N * 1.05) - rSpcMeanForce) / (3.0 * rSpcStdForce);
    rSpcCpl := (rSpcMeanForce - (rSpBondForce_N * 0.95)) / (3.0 * rSpcStdForce);
    IF rSpcCpu < rSpcCpl THEN rSpcForceCpk := rSpcCpu; ELSE rSpcForceCpk := rSpcCpl; END_IF;

    (* Alignment spec: One-sided USL = 500.0 [nm] (< 0.5 um) *)
    rSpcAlignCpk := (500.0 - rSpcMeanAlign) / (3.0 * rSpcStdAlign);

    (* Peak Reflow Temp spec: rSpPeakTemp_C +/- 5.0 [deg C] *)
    rSpcCpu := ((rSpPeakTemp_C + 5.0) - rSpcMeanTemp) / (3.0 * rSpcStdTemp);
    rSpcCpl := (rSpcMeanTemp - (rSpPeakTemp_C - 5.0)) / (3.0 * rSpcStdTemp);
    IF rSpcCpu < rSpcCpl THEN rSpcTempCpk := rSpcCpu; ELSE rSpcTempCpk := rSpcCpl; END_IF;

    (* Bond Line Thickness spec: rSpTargetBLT_um +/- 1.5 [um] *)
    rSpcCpu := ((rSpTargetBLT_um + 1.5) - rSpcMeanBlt) / (3.0 * rSpcStdBlt);
    rSpcCpl := (rSpcMeanBlt - (rSpTargetBLT_um - 1.5)) / (3.0 * rSpcStdBlt);
    IF rSpcCpu < rSpcCpl THEN rSpcBltCpk := rSpcCpu; ELSE rSpcBltCpk := rSpcCpl; END_IF;

    bSpcCapabilityPass := (rSpcForceCpk >= 1.67) AND (rSpcAlignCpk >= 1.67) AND (rSpcTempCpk >= 1.67) AND (rSpcBltCpk >= 1.67);

    (* Nelson Rule 2: 9 consecutive alignment samples above mean *)
    iSpcRunAbove := 0;
    iSpcMonoUp := 0;
    FOR iIdxR := 0 TO iSpcSampleCount - 1 DO
        IF arrSpcAlignBuf[iIdxR] > rSpcMeanAlign THEN
            iSpcRunAbove := iSpcRunAbove + 1;
        ELSE
            iSpcRunAbove := 0;
        END_IF;
        IF iIdxR > 0 THEN
            IF arrSpcAlignBuf[iIdxR] > arrSpcAlignBuf[iIdxR - 1] THEN
                iSpcMonoUp := iSpcMonoUp + 1;
            ELSE
                iSpcMonoUp := 0;
            END_IF;
        END_IF;
    END_FOR;
    bSpcWesternElectricRun := (iSpcRunAbove >= 9);
    bSpcTrendAlert := (iSpcMonoUp >= 6);
ELSE
    rSpcForceCpk := 2.0;
    rSpcAlignCpk := 2.0;
    rSpcTempCpk  := 2.0;
    rSpcBltCpk   := 2.0;
    bSpcCapabilityPass := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (ISO 13849-1 CATEGORY 4 PL e INTERLOCKS) *)
(* ============================================================================ *)
bSifResetEdge := bSifSafetyResetPulse AND (NOT bSifPrevReset);
bSifPrevReset := bSifSafetyResetPulse;

(* --- SIF01_DualChannel_EStop: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[0] := bSifEstop_Ch1;
arrSifCh2[0] := bSifEstop_Ch2;
IF arrSifCh1[0] <> arrSifCh2[0] THEN
    arrSifDiscTimer_ms[0] := arrSifDiscTimer_ms[0] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[0] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[0] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[0] := TRUE;
END_IF;
IF (NOT arrSifCh1[0]) OR (NOT arrSifCh2[0]) OR arrSifFaultLatched[0] THEN
    arrSifTripped[0] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[0] AND arrSifCh2[0] AND (arrSifDiscTimer_ms[0] <= 0.01) THEN
    arrSifFaultLatched[0] := FALSE;
    arrSifTripped[0] := FALSE;
END_IF;

(* --- SIF02_Optical_LightCurtain: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[1] := bSifLightCurtain_Ch1;
arrSifCh2[1] := bSifLightCurtain_Ch2;
IF arrSifCh1[1] <> arrSifCh2[1] THEN
    arrSifDiscTimer_ms[1] := arrSifDiscTimer_ms[1] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[1] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[1] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[1] := TRUE;
END_IF;
IF (NOT arrSifCh1[1]) OR (NOT arrSifCh2[1]) OR arrSifFaultLatched[1] THEN
    arrSifTripped[1] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[1] AND arrSifCh2[1] AND (arrSifDiscTimer_ms[1] <= 0.01) THEN
    arrSifFaultLatched[1] := FALSE;
    arrSifTripped[1] := FALSE;
END_IF;

(* --- SIF03_Enclosure_Hood_RFID: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[2] := bSifHoodInterlock_Ch1;
arrSifCh2[2] := bSifHoodInterlock_Ch2;
IF arrSifCh1[2] <> arrSifCh2[2] THEN
    arrSifDiscTimer_ms[2] := arrSifDiscTimer_ms[2] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[2] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[2] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[2] := TRUE;
END_IF;
IF (NOT arrSifCh1[2]) OR (NOT arrSifCh2[2]) OR arrSifFaultLatched[2] THEN
    arrSifTripped[2] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[2] AND arrSifCh2[2] AND (arrSifDiscTimer_ms[2] <= 0.01) THEN
    arrSifFaultLatched[2] := FALSE;
    arrSifTripped[2] := FALSE;
END_IF;

(* --- SIF04_ThermalFuse_OverTemp: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[3] := bSifOverTempCutout_Ch1;
arrSifCh2[3] := bSifOverTempCutout_Ch2;
IF arrSifCh1[3] <> arrSifCh2[3] THEN
    arrSifDiscTimer_ms[3] := arrSifDiscTimer_ms[3] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[3] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[3] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[3] := TRUE;
END_IF;
IF (NOT arrSifCh1[3]) OR (NOT arrSifCh2[3]) OR arrSifFaultLatched[3] THEN
    arrSifTripped[3] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[3] AND arrSifCh2[3] AND (arrSifDiscTimer_ms[3] <= 0.01) THEN
    arrSifFaultLatched[3] := FALSE;
    arrSifTripped[3] := FALSE;
END_IF;

(* --- SIF05_VCA_STO_EDM_Monitor: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[4] := bSifVcaStoEdm_Ch1;
arrSifCh2[4] := bSifVcaStoEdm_Ch2;
IF arrSifCh1[4] <> arrSifCh2[4] THEN
    arrSifDiscTimer_ms[4] := arrSifDiscTimer_ms[4] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[4] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[4] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[4] := TRUE;
END_IF;
IF (NOT arrSifCh1[4]) OR (NOT arrSifCh2[4]) OR arrSifFaultLatched[4] THEN
    arrSifTripped[4] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[4] AND arrSifCh2[4] AND (arrSifDiscTimer_ms[4] <= 0.01) THEN
    arrSifFaultLatched[4] := FALSE;
    arrSifTripped[4] := FALSE;
END_IF;

(* --- SIF06_Heater_Contactor_EDM: Dual-Channel Cat 4 PL e Discrepancy & Cross-Check --- *)
arrSifCh1[5] := bSifSsrContactorEdm_Ch1;
arrSifCh2[5] := bSifSsrContactorEdm_Ch2;
IF arrSifCh1[5] <> arrSifCh2[5] THEN
    arrSifDiscTimer_ms[5] := arrSifDiscTimer_ms[5] + rCycleTime_ms;
ELSE
    arrSifDiscTimer_ms[5] := 0.0;
END_IF;
IF arrSifDiscTimer_ms[5] >= rSifDiscMax_ms THEN
    arrSifFaultLatched[5] := TRUE;
END_IF;
IF (NOT arrSifCh1[5]) OR (NOT arrSifCh2[5]) OR arrSifFaultLatched[5] THEN
    arrSifTripped[5] := TRUE;
END_IF;
IF bSifResetEdge AND arrSifCh1[5] AND arrSifCh2[5] AND (arrSifDiscTimer_ms[5] <= 0.01) THEN
    arrSifFaultLatched[5] := FALSE;
    arrSifTripped[5] := FALSE;
END_IF;

(* Software Cat 4 Backup Supervision: Over-Force > 525 [N] or Over-Temp > 445 [deg C] *)
bSifSwOverForce := (rVotedZForce_N > 525.0) OR (rVotedZForce_N < -25.0);
bSifSwOverTemp  := (rVotedToolTemp_C > 445.0) OR (rToolTempZone2_C > 445.0) OR (rToolTempZone3_C > 445.0) OR (rToolTempZone4_C > 445.0);
bSifO2Hazard    := (eState = 6) AND (rVotedO2Conc_ppm > 100.0);

IF arrSifTripped[0] OR arrSifTripped[1] OR arrSifTripped[2] OR arrSifTripped[3] OR
   arrSifTripped[4] OR arrSifTripped[5] OR bSifSwOverForce OR bSifSwOverTemp OR bSifO2Hazard THEN
    bSifGlobalLatched := TRUE;
ELSIF bSifResetEdge THEN
    bSifGlobalLatched := FALSE;
END_IF;

bSafetyTripActive := bSifGlobalLatched;
bCmdStoEnable_VCA := bEnable AND (NOT bSifGlobalLatched) AND (NOT arrSifTripped[0]) AND (NOT arrSifTripped[1]) AND (NOT arrSifTripped[2]);
bCmdMainHeaterContactor := bEnable AND (NOT bSifGlobalLatched) AND (NOT arrSifTripped[3]);

(* --- Final Hardware Actuator Output Projection & Safety Cutoff --- *)
IF bSafetyTripActive OR (NOT bEnable) THEN
    rCmdVcaCurrent_A     := 0.0;
    rCmdPulseHeatZ1_pct  := 0.0;
    rCmdPulseHeatZ2_pct  := 0.0;
    rCmdPulseHeatZ3_pct  := 0.0;
    rCmdPulseHeatZ4_pct  := 0.0;
    rCmdStagePiezoX_um   := 0.0;
    rCmdStagePiezoY_um   := 0.0;
    rCmdStageTheta_urad  := 0.0;
    rCmdAnvilHeat_pct    := 0.0;
    rCmdN2PurgeFlow_slpm := 15.0; (* Safe passive N2 blanket *)
ELSE
    rCmdVcaCurrent_A     := u_Act[0];
    rCmdPulseHeatZ1_pct  := u_Act[1];
    rCmdPulseHeatZ2_pct  := u_Act[1] + rZoneBalanceBias2;
    rCmdPulseHeatZ3_pct  := u_Act[1] + rZoneBalanceBias3;
    rCmdPulseHeatZ4_pct  := u_Act[1] + rZoneBalanceBias4;
    IF rCmdPulseHeatZ2_pct > 100.0 THEN rCmdPulseHeatZ2_pct := 100.0; ELSIF rCmdPulseHeatZ2_pct < 0.0 THEN rCmdPulseHeatZ2_pct := 0.0; END_IF;
    IF rCmdPulseHeatZ3_pct > 100.0 THEN rCmdPulseHeatZ3_pct := 100.0; ELSIF rCmdPulseHeatZ3_pct < 0.0 THEN rCmdPulseHeatZ3_pct := 0.0; END_IF;
    IF rCmdPulseHeatZ4_pct > 100.0 THEN rCmdPulseHeatZ4_pct := 100.0; ELSIF rCmdPulseHeatZ4_pct < 0.0 THEN rCmdPulseHeatZ4_pct := 0.0; END_IF;
    rCmdStagePiezoX_um   := u_Act[2];
    rCmdStagePiezoY_um   := u_Act[3];
    rCmdStageTheta_urad  := -0.85 * rVisionAlignErrTh_urad;
    rCmdAnvilHeat_pct    := u_Act[4];
    rCmdN2PurgeFlow_slpm := u_Act[5];
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS WORDS  *)
(* ============================================================================ *)
dwStatusWord0 := INT_TO_DWORD(eState) AND 16#0000001F;
dwStatusWord0 := dwStatusWord0 OR SHL(INT_TO_DWORD(iSubStep) AND 16#0000000F, 5);
IF bEnable THEN dwStatusWord0 := dwStatusWord0 OR 16#00000200; END_IF;
IF bAutoMode THEN dwStatusWord0 := dwStatusWord0 OR 16#00000400; END_IF;
IF bVisionAligned THEN dwStatusWord0 := dwStatusWord0 OR 16#00000800; END_IF;
IF bTouchdownDetected THEN dwStatusWord0 := dwStatusWord0 OR 16#00001000; END_IF;
IF bTouchdownSettled THEN dwStatusWord0 := dwStatusWord0 OR 16#00002000; END_IF;
IF bBondCycleComplete THEN dwStatusWord0 := dwStatusWord0 OR 16#00004000; END_IF;
IF bReadyForNextDie THEN dwStatusWord0 := dwStatusWord0 OR 16#00008000; END_IF;
FOR iIdxR := 0 TO 5 DO
    IF arrTmrDiscrepancyAlarm[iIdxR] THEN dwStatusWord0 := dwStatusWord0 OR SHL(DWORD#1, 16 + iIdxR); END_IF;
    IF arrTmrTotalLoss[iIdxR] THEN dwStatusWord0 := dwStatusWord0 OR SHL(DWORD#1, 22 + iIdxR); END_IF;
END_FOR;

dwStatusWord1 := 16#00000000;
IF bPurgeReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bAnvilThermalReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bCmdAnvilVacuumValve THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bCmdDieColletVacValve THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bCmdDieBlowOffPulse THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bCmdVisionStrobeTrig THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bVisionDataValid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bSubstratePresent THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bDiePresentOnWafer THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;

dwAlarmWord0 := 16#00000000;
FOR iIdxR := 0 TO 17 DO
    IF arrAlmPriority[iIdxR] > 0 THEN
        dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, iIdxR);
    END_IF;
END_FOR;

dwSafetyDiagWord := 16#00000000;
FOR iIdxR := 0 TO 5 DO
    IF arrSifTripped[iIdxR] THEN dwSafetyDiagWord := dwSafetyDiagWord OR SHL(DWORD#1, iIdxR); END_IF;
    IF arrSifFaultLatched[iIdxR] THEN dwSafetyDiagWord := dwSafetyDiagWord OR SHL(DWORD#1, 8 + iIdxR); END_IF;
END_FOR;
IF bSafetyTripActive THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00010000; END_IF;
IF bCmdStoEnable_VCA THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00020000; END_IF;
IF bCmdMainHeaterContactor THEN dwSafetyDiagWord := dwSafetyDiagWord OR 16#00040000; END_IF;

dwSpcHealthWord := INT_TO_DWORD(iSpcSampleCount) AND 16#0000003F;
IF bSpcCapabilityPass THEN dwSpcHealthWord := dwSpcHealthWord OR 16#00000100; END_IF;
IF bSpcWesternElectricRun THEN dwSpcHealthWord := dwSpcHealthWord OR 16#00000200; END_IF;
IF bSpcTrendAlert THEN dwSpcHealthWord := dwSpcHealthWord OR 16#00000400; END_IF;

END_FUNCTION_BLOCK