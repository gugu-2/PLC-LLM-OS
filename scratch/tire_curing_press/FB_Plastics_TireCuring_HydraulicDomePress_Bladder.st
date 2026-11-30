FUNCTION_BLOCK FB_Plastics_TireCuring_HydraulicDomePress_Bladder
(* ============================================================================ *)
(* DUAL-CAVITY PASSENGER CAR RADIAL (PCR) TIRE HYDRAULIC DOME CURING PRESS     *)
(* Standard      : IEC 61131-3 Ed.3 Structured Text (ST)                       *)
(* Capacity      : 12,000 [kN] Hydraulic Dome Clamp / 24.0 [bar] N2 / 200 [deg C]*)
(* Safety Rating : ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3               *)
(* Architecture  : 2oo3 TMR + 8x8 State-Space Observer + Arrhenius-Isayev ECU  *)
(*                 + N=8 Unrolled Receding-Horizon MPC + 17-State PackML FSM   *)
(*                 + ANSI/ISA-18.2 Alarm Matrix + 50-Tire Rolling SPC Cpk      *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Scan & Master Clock Timing --- *)
    rScanTime_ms                     : REAL := 10.0;        (* PLC deterministic cyclic task period [ms] *)
    bFirstScan                       : BOOL := FALSE;       (* First scan initialization pulse [-] *)
    udCycleCounter_MES               : UDINT := 0;          (* Master MES production sequence counter [-] *)
    bEnableController                : BOOL := TRUE;        (* Master drive & process controller enable [-] *)
    bSimulationMode                  : BOOL := FALSE;       (* Hardware-in-the-loop digital twin bypass [-] *)

    (* --- PackML ISA-88 Operator & MES Commands --- *)
    bCmd_Start                       : BOOL := FALSE;       (* PackML Start curing production command [-] *)
    bCmd_Stop                        : BOOL := FALSE;       (* PackML Controlled Stop at cycle end [-] *)
    bCmd_Hold                        : BOOL := FALSE;       (* PackML Hold process at safe dwell [-] *)
    bCmd_Unhold                      : BOOL := FALSE;       (* PackML Resume from Held state [-] *)
    bCmd_Suspend                     : BOOL := FALSE;       (* PackML Suspend waiting for green tire [-] *)
    bCmd_Unsuspend                   : BOOL := FALSE;       (* PackML Resume from Suspended state [-] *)
    bCmd_Abort                       : BOOL := FALSE;       (* PackML Immediate Emergency Abort [-] *)
    bCmd_Clear                       : BOOL := FALSE;       (* PackML Clear faulted Aborted state [-] *)
    bCmd_Reset                       : BOOL := FALSE;       (* PackML Reset from Stopped/Complete to Idle [-] *)
    bCmd_AlarmAck                    : BOOL := FALSE;       (* ISA-18.2 Global alarm acknowledge pulse [-] *)
    bCmd_AutoMPC_Enable              : BOOL := TRUE;        (* Enable N=8 MPC supervisory trajectory control [-] *)
    bCmd_SingleCavityMode_A          : BOOL := FALSE;       (* Run Cavity A only (Cavity B isolated) [-] *)
    bCmd_SingleCavityMode_B          : BOOL := FALSE;       (* Run Cavity B only (Cavity A isolated) [-] *)

    (* --- 2oo3 TMR Triad 1: Main Hydraulic Dome Clamping Force [kN] (0..15000 kN) --- *)
    rClampForce_ChA_kN               : REAL := 0.0;         (* Tie-bar strain bridge Channel A [kN] *)
    rClampForce_ChB_kN               : REAL := 0.0;         (* Tie-bar strain bridge Channel B [kN] *)
    rClampForce_ChC_kN               : REAL := 0.0;         (* Tie-bar strain bridge Channel C [kN] *)
    bClampForce_ChA_HWOK             : BOOL := TRUE;        (* Channel A 4-20mA/HART diagnostics healthy [-] *)
    bClampForce_ChB_HWOK             : BOOL := TRUE;        (* Channel B 4-20mA/HART diagnostics healthy [-] *)
    bClampForce_ChC_HWOK             : BOOL := TRUE;        (* Channel C 4-20mA/HART diagnostics healthy [-] *)

    (* --- 2oo3 TMR Triad 2: Main Dome Hydraulic Cylinder Pressure [bar] (0..400 bar) --- *)
    rHydDomePress_ChA_bar            : REAL := 0.0;         (* Main hydraulic cylinder pressure ChA [bar] *)
    rHydDomePress_ChB_bar            : REAL := 0.0;         (* Main hydraulic cylinder pressure ChB [bar] *)
    rHydDomePress_ChC_bar            : REAL := 0.0;         (* Main hydraulic cylinder pressure ChC [bar] *)
    bHydDomePress_ChA_HWOK           : BOOL := TRUE;        (* Hydraulic pressure ChA loop healthy [-] *)
    bHydDomePress_ChB_HWOK           : BOOL := TRUE;        (* Hydraulic pressure ChB loop healthy [-] *)
    bHydDomePress_ChC_HWOK           : BOOL := TRUE;        (* Hydraulic pressure ChC loop healthy [-] *)

    (* --- 2oo3 TMR Triad 3: Cavity A Internal Bladder Pressure [bar] (-1..35 bar) --- *)
    rBladderPressA_ChA_bar           : REAL := 0.0;         (* Cavity A bladder internal pressure ChA [bar] *)
    rBladderPressA_ChB_bar           : REAL := 0.0;         (* Cavity A bladder internal pressure ChB [bar] *)
    rBladderPressA_ChC_bar           : REAL := 0.0;         (* Cavity A bladder internal pressure ChC [bar] *)
    bBladderPressA_ChA_HWOK          : BOOL := TRUE;        (* Cavity A pressure ChA loop healthy [-] *)
    bBladderPressA_ChB_HWOK          : BOOL := TRUE;        (* Cavity A pressure ChB loop healthy [-] *)
    bBladderPressA_ChC_HWOK          : BOOL := TRUE;        (* Cavity A pressure ChC loop healthy [-] *)

    (* --- 2oo3 TMR Triad 4: Cavity A Internal Bladder Temp [deg C] (0..260 deg C) --- *)
    rBladderTempA_ChA_degC           : REAL := 150.0;       (* Cavity A bladder RTD Pt100 ChA [deg C] *)
    rBladderTempA_ChB_degC           : REAL := 150.0;       (* Cavity A bladder RTD Pt100 ChB [deg C] *)
    rBladderTempA_ChC_degC           : REAL := 150.0;       (* Cavity A bladder RTD Pt100 ChC [deg C] *)
    bBladderTempA_ChA_HWOK           : BOOL := TRUE;        (* Cavity A RTD ChA wire diagnostics OK [-] *)
    bBladderTempA_ChB_HWOK           : BOOL := TRUE;        (* Cavity A RTD ChB wire diagnostics OK [-] *)
    bBladderTempA_ChC_HWOK           : BOOL := TRUE;        (* Cavity A RTD ChC wire diagnostics OK [-] *)

    (* --- 2oo3 TMR Triad 5: Cavity B Internal Bladder Pressure [bar] (-1..35 bar) --- *)
    rBladderPressB_ChA_bar           : REAL := 0.0;         (* Cavity B bladder internal pressure ChA [bar] *)
    rBladderPressB_ChB_bar           : REAL := 0.0;         (* Cavity B bladder internal pressure ChB [bar] *)
    rBladderPressB_ChC_bar           : REAL := 0.0;         (* Cavity B bladder internal pressure ChC [bar] *)
    bBladderPressB_ChA_HWOK          : BOOL := TRUE;        (* Cavity B pressure ChA loop healthy [-] *)
    bBladderPressB_ChB_HWOK          : BOOL := TRUE;        (* Cavity B pressure ChB loop healthy [-] *)
    bBladderPressB_ChC_HWOK          : BOOL := TRUE;        (* Cavity B pressure ChC loop healthy [-] *)

    (* --- 2oo3 TMR Triad 6: Cavity B Internal Bladder Temp [deg C] (0..260 deg C) --- *)
    rBladderTempB_ChA_degC           : REAL := 150.0;       (* Cavity B bladder RTD Pt100 ChA [deg C] *)
    rBladderTempB_ChB_degC           : REAL := 150.0;       (* Cavity B bladder RTD Pt100 ChB [deg C] *)
    rBladderTempB_ChC_degC           : REAL := 150.0;       (* Cavity B bladder RTD Pt100 ChC [deg C] *)
    bBladderTempB_ChA_HWOK           : BOOL := TRUE;        (* Cavity B RTD ChA wire diagnostics OK [-] *)
    bBladderTempB_ChB_HWOK           : BOOL := TRUE;        (* Cavity B RTD ChB wire diagnostics OK [-] *)
    bBladderTempB_ChC_HWOK           : BOOL := TRUE;        (* Cavity B RTD ChC wire diagnostics OK [-] *)

    (* --- Hydraulic Dome, Tie-Bar & Segmented Mold Container Feedback --- *)
    rDomePos_Left_mm                 : REAL := 1250.0;      (* Hydraulic dome left linear encoder [mm] *)
    rDomePos_Right_mm                : REAL := 1250.0;      (* Hydraulic dome right linear encoder [mm] *)
    rBayonetLockRing_Angle_deg       : REAL := 0.0;         (* Dome bayonet lock ring rotation [deg] *)
    bBayonetLock_Engaged_LS          : BOOL := FALSE;       (* Bayonet lock ring fully engaged limit [-] *)
    bBayonetLock_Released_LS         : BOOL := TRUE;        (* Bayonet lock ring fully unlocked limit [-] *)
    rTieBarForce_FL_kN               : REAL := 0.0;         (* Front-Left tie-bar clamp load [kN] *)
    rTieBarForce_FR_kN               : REAL := 0.0;         (* Front-Right tie-bar clamp load [kN] *)
    rTieBarForce_RL_kN               : REAL := 0.0;         (* Rear-Left tie-bar clamp load [kN] *)
    rTieBarForce_RR_kN               : REAL := 0.0;         (* Rear-Right tie-bar clamp load [kN] *)
    rSegMoldA_SqueezePos_mm          : REAL := 0.0;         (* Cavity A segmented mold cone stroke [mm] *)
    rSegMoldB_SqueezePos_mm          : REAL := 0.0;         (* Cavity B segmented mold cone stroke [mm] *)
    rSegMoldA_RadialGap_mm           : REAL := 18.0;        (* Cavity A radial segment expansion gap [mm] *)
    rSegMoldB_RadialGap_mm           : REAL := 18.0;        (* Cavity B radial segment expansion gap [mm] *)
    rHydAccumPress_bar               : REAL := 260.0;       (* Nitrogen hydraulic accumulator pressure [bar] *)
    rHydOilTemp_degC                 : REAL := 44.0;        (* Hydraulic power unit reservoir temp [deg C] *)
    rHydOilLevel_pct                 : REAL := 88.0;        (* Hydraulic reservoir oil level [%] *)

    (* --- Center Mechanism, Stretch Rod & Bead Clamp Feedback --- *)
    rCenterPostA_Pos_mm              : REAL := 0.0;         (* Cavity A bladder stretch rod stroke [mm] *)
    rCenterPostB_Pos_mm              : REAL := 0.0;         (* Cavity B bladder stretch rod stroke [mm] *)
    rUpperBeadRingA_Pos_mm           : REAL := 0.0;         (* Cavity A upper bead clamp height [mm] *)
    rUpperBeadRingB_Pos_mm           : REAL := 0.0;         (* Cavity B upper bead clamp height [mm] *)
    bGreenTireLoaded_A               : BOOL := FALSE;       (* Cavity A green tire optical/laser present [-] *)
    bGreenTireLoaded_B               : BOOL := FALSE;       (* Cavity B green tire optical/laser present [-] *)
    bLoaderArm_Clear                 : BOOL := TRUE;        (* Automatic green-tire loader clear of press [-] *)
    bUnloaderArm_Clear               : BOOL := TRUE;        (* Automatic cured-tire unloader clear [-] *)
    bPCI_ReadyToReceive_A            : BOOL := TRUE;        (* Post-Cure Inflator Station A ready [-] *)
    bPCI_ReadyToReceive_B            : BOOL := TRUE;        (* Post-Cure Inflator Station B ready [-] *)

    (* --- Mold / Platen / Dome Thermal Zones & Utility Headers --- *)
    rTemp_TopPlatenA_degC            : REAL := 178.0;       (* Cavity A upper sidewall platen temp [deg C] *)
    rTemp_BotPlatenA_degC            : REAL := 178.0;       (* Cavity A lower sidewall platen temp [deg C] *)
    rTemp_TreadRingA_degC            : REAL := 176.0;       (* Cavity A segmented tread container [deg C] *)
    rTemp_TopPlatenB_degC            : REAL := 178.0;       (* Cavity B upper sidewall platen temp [deg C] *)
    rTemp_BotPlatenB_degC            : REAL := 178.0;       (* Cavity B lower sidewall platen temp [deg C] *)
    rTemp_TreadRingB_degC            : REAL := 176.0;       (* Cavity B segmented tread container [deg C] *)
    rTemp_DomeChamber_degC           : REAL := 168.0;       (* Pressurized hydraulic dome air temp [deg C] *)
    rSteamHeader_Press_bar           : REAL := 18.5;        (* Plant saturated steam header pressure [bar] *)
    rSteamHeader_Temp_degC           : REAL := 211.0;       (* Plant saturated steam header temp [deg C] *)
    rShapingSteam_Header_bar         : REAL := 3.2;         (* Low-pressure shaping steam header [bar] *)
    rNitrogenHeader_Press_bar        : REAL := 26.5;        (* High-pressure N2 cure header [bar] *)
    rNitrogenHeader_Temp_degC        : REAL := 195.0;       (* Pre-heated N2 cure header temp [deg C] *)
    rVacuumHeader_Press_bar          : REAL := -0.82;       (* Bladder collapse vacuum header [bar] *)
    rCoolingWater_Temp_degC          : REAL := 28.0;        (* Hydraulic/mold cooling water temp [deg C] *)

    (* --- Condensate Drain Level & Differential Pressure Sensors --- *)
    rCondensateLevelA_mm             : REAL := 15.0;        (* Cavity A bladder condensate pot level [mm] *)
    rCondensateDiffPressA_bar        : REAL := 0.25;        (* Cavity A steam trap delta-P [bar] *)
    rCondensateTempA_degC            : REAL := 182.0;       (* Cavity A drain leg temperature [deg C] *)
    rCondensateLevelB_mm             : REAL := 15.0;        (* Cavity B bladder condensate pot level [mm] *)
    rCondensateDiffPressB_bar        : REAL := 0.25;        (* Cavity B steam trap delta-P [bar] *)
    rCondensateTempB_degC            : REAL := 182.0;       (* Cavity B drain leg temperature [deg C] *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Instrumented System (SIS) Inputs --- *)
    bEStop_ChA_NC                    : BOOL := TRUE;        (* Hardwired Emergency Stop Channel A (NC) [-] *)
    bEStop_ChB_NC                    : BOOL := TRUE;        (* Hardwired Emergency Stop Channel B (NC) [-] *)
    bLightCurtain_Front_OSSD1        : BOOL := TRUE;        (* Front optical curtain OSSD1 clear [-] *)
    bLightCurtain_Front_OSSD2        : BOOL := TRUE;        (* Front optical curtain OSSD2 clear [-] *)
    bLightCurtain_Rear_OSSD1         : BOOL := TRUE;        (* Rear optical curtain OSSD1 clear [-] *)
    bLightCurtain_Rear_OSSD2         : BOOL := TRUE;        (* Rear optical curtain OSSD2 clear [-] *)
    bSafetyLockPawl_A_Ext_ChA        : BOOL := FALSE;       (* Mechanical safety lock pawl A extended ChA [-] *)
    bSafetyLockPawl_A_Ext_ChB        : BOOL := FALSE;       (* Mechanical safety lock pawl A extended ChB [-] *)
    bSafetyLockPawl_B_Ext_ChA        : BOOL := FALSE;       (* Mechanical safety lock pawl B extended ChA [-] *)
    bSafetyLockPawl_B_Ext_ChB        : BOOL := FALSE;       (* Mechanical safety lock pawl B extended ChB [-] *)
    bZeroEnergy_EDM_Feedback         : BOOL := TRUE;        (* Safety contactor EDM feedback healthy [-] *)
    bSafetyGate_SideFence_Closed     : BOOL := TRUE;        (* Perimeter guard door dual-channel closed [-] *)
    bSafetyReset_Pushbutton          : BOOL := FALSE;       (* Manual supervised safety relay reset [-] *)

    (* --- PCR Tire Recipe & Vulcanization Kinetic Setpoints --- *)
    rRecipe_TargetClampForce_kN      : REAL := 12000.0;     (* Target dome hydraulic clamping force [kN] *)
    rRecipe_ShapePress_bar           : REAL := 2.20;        (* Green tire shaping steam pressure [bar] *)
    rRecipe_ShapeTime_s              : REAL := 18.0;        (* Shaping dwell duration [s] *)
    rRecipe_SteamCurePress_bar       : REAL := 17.50;       (* Heating steam phase pressure [bar] *)
    rRecipe_SteamCureTemp_degC       : REAL := 204.0;       (* Heating steam target temperature [deg C] *)
    rRecipe_SteamCureTime_s          : REAL := 210.0;       (* Steam heating phase duration [s] *)
    rRecipe_N2CurePress_bar          : REAL := 24.00;       (* High-pressure nitrogen cure target [bar] *)
    rRecipe_N2CureTemp_degC          : REAL := 200.0;       (* Nitrogen cure phase temperature [deg C] *)
    rRecipe_N2CureMaxTime_s          : REAL := 420.0;       (* Max nitrogen phase timeout [s] *)
    rRecipe_TargetECU                : REAL := 38.5;        (* Target Arrhenius Equivalent Cure Units [ECU] *)
    rRecipe_TargetT90_Frac           : REAL := 0.92;        (* Target Kamal-Isayev degree of cure alpha [-] *)
    rRecipe_PlatenTempSP_degC        : REAL := 180.0;       (* Platen & mold wall setpoint [deg C] *)
    rRecipe_TireSpecWidth_mm         : REAL := 225.0;       (* PCR tire section width (e.g. 225/45R17) [mm] *)
    rRecipe_StretchHeight_mm         : REAL := 415.0;       (* Center post cured shaping height [mm] *)
END_VAR

VAR_OUTPUT
    (* --- Hydraulic & Mechanical Actuators --- *)
    rCmd_MainClampValve_pct          : REAL := 0.0;         (* Main dome proportional clamp valve [%] *)
    rCmd_DomeLiftValve_pct           : REAL := 0.0;         (* Dome lift/lower proportional servo valve [%] *)
    rCmd_HydPumpVFD_Hz               : REAL := 0.0;         (* Hydraulic power pack VFD speed [Hz] *)
    rCmd_BayonetLockValve_pct        : REAL := 0.0;         (* Bayonet lock ring rotary actuator [%] *)
    rCmd_SegMoldA_CloseValve_pct     : REAL := 0.0;         (* Cavity A segmented mold squeeze valve [%] *)
    rCmd_SegMoldB_CloseValve_pct     : REAL := 0.0;         (* Cavity B segmented mold squeeze valve [%] *)
    rCmd_CenterPostA_Servo_mm        : REAL := 0.0;         (* Cavity A center mechanism target stroke [mm] *)
    rCmd_CenterPostB_Servo_mm        : REAL := 0.0;         (* Cavity B center mechanism target stroke [mm] *)

    (* --- Bladder Steam, Nitrogen, Vacuum & Condensate Valves --- *)
    rCmd_ShapeSteamValveA_pct        : REAL := 0.0;         (* Cavity A shaping steam proportional valve [%] *)
    rCmd_ShapeSteamValveB_pct        : REAL := 0.0;         (* Cavity B shaping steam proportional valve [%] *)
    rCmd_CureSteamValveA_pct         : REAL := 0.0;         (* Cavity A HP heating steam control valve [%] *)
    rCmd_CureSteamValveB_pct         : REAL := 0.0;         (* Cavity B HP heating steam control valve [%] *)
    rCmd_N2CureValveA_pct            : REAL := 0.0;         (* Cavity A 24-bar N2 supply control valve [%] *)
    rCmd_N2CureValveB_pct            : REAL := 0.0;         (* Cavity B 24-bar N2 supply control valve [%] *)
    rCmd_ExhaustValveA_pct           : REAL := 0.0;         (* Cavity A blowdown/N2 recovery valve [%] *)
    rCmd_ExhaustValveB_pct           : REAL := 0.0;         (* Cavity B blowdown/N2 recovery valve [%] *)
    rCmd_CondensateDrainA_pct        : REAL := 0.0;         (* Cavity A modulating condensate drain [%] *)
    rCmd_CondensateDrainB_pct        : REAL := 0.0;         (* Cavity B modulating condensate drain [%] *)
    bCmd_VacuumValveA                : BOOL := FALSE;       (* Cavity A bladder vacuum exhaust isolation [-] *)
    bCmd_VacuumValveB                : BOOL := FALSE;       (* Cavity B bladder vacuum exhaust isolation [-] *)
    bCmd_N2RecoverySolenoidA         : BOOL := FALSE;       (* Cavity A N2 closed-loop recovery valve [-] *)
    bCmd_N2RecoverySolenoidB         : BOOL := FALSE;       (* Cavity B N2 closed-loop recovery valve [-] *)

    (* --- Mold Platen Thermal Zone SSR / Steam Control Outputs --- *)
    rCmd_TopPlatenA_Heat_pct         : REAL := 0.0;         (* Cavity A upper platen heating duty [%] *)
    rCmd_BotPlatenA_Heat_pct         : REAL := 0.0;         (* Cavity A lower platen heating duty [%] *)
    rCmd_TreadRingA_Heat_pct         : REAL := 0.0;         (* Cavity A tread container heating duty [%] *)
    rCmd_TopPlatenB_Heat_pct         : REAL := 0.0;         (* Cavity B upper platen heating duty [%] *)
    rCmd_BotPlatenB_Heat_pct         : REAL := 0.0;         (* Cavity B lower platen heating duty [%] *)
    rCmd_TreadRingB_Heat_pct         : REAL := 0.0;         (* Cavity B tread container heating duty [%] *)
    rCmd_DomeHeater_pct              : REAL := 0.0;         (* Hydraulic dome thermal jacket duty [%] *)

    (* --- Voted Process Values & Non-Isothermal Vulcanization Outputs --- *)
    rVoted_ClampForce_kN             : REAL := 0.0;         (* 2oo3 Voted clamping force [kN] *)
    rVoted_HydDomePress_bar          : REAL := 0.0;         (* 2oo3 Voted dome hydraulic pressure [bar] *)
    rVoted_BladderPressA_bar         : REAL := 0.0;         (* 2oo3 Voted Cavity A bladder pressure [bar] *)
    rVoted_BladderTempA_degC         : REAL := 150.0;       (* 2oo3 Voted Cavity A bladder temp [deg C] *)
    rVoted_BladderPressB_bar         : REAL := 0.0;         (* 2oo3 Voted Cavity B bladder pressure [bar] *)
    rVoted_BladderTempB_degC         : REAL := 150.0;       (* 2oo3 Voted Cavity B bladder temp [deg C] *)
    rObs_TireCrownCoreTempA_degC     : REAL := 25.0;        (* State-space estimated Cavity A crown temp [deg C] *)
    rObs_TireCrownCoreTempB_degC     : REAL := 25.0;        (* State-space estimated Cavity B crown temp [deg C] *)
    rObs_CureECU_A                   : REAL := 0.0;         (* Cavity A Arrhenius Equivalent Cure Units [ECU] *)
    rObs_CureECU_B                   : REAL := 0.0;         (* Cavity B Arrhenius Equivalent Cure Units [ECU] *)
    rObs_DegreeOfCure_A              : REAL := 0.0;         (* Cavity A Isayev-Kamal cure alpha (0..1) [-] *)
    rObs_DegreeOfCure_B              : REAL := 0.0;         (* Cavity B Isayev-Kamal cure alpha (0..1) [-] *)
    rObs_CureT90_Remain_s            : REAL := 0.0;         (* Predicted remaining cure time to t90 [s] *)

    (* --- Safety, PackML Status & SPC Quality KPIs --- *)
    iPackML_State                    : INT := 0;            (* Current 17-state PackML FSM code (0..17) [-] *)
    iCure_SubStep                    : INT := 0;            (* Active vulcanization cycle step (0..16) [-] *)
    bSIF_SafetyHealthy               : BOOL := FALSE;       (* Cat 4 PL e global safety relay state [-] *)
    bSIF_SafeToOpenDome              : BOOL := FALSE;       (* Zero-pressure interlock verified <0.15 bar [-] *)
    bCmd_SafetyLockPawl_Engage       : BOOL := FALSE;       (* Engage mechanical ratchet safety pawls [-] *)
    bCmd_SteamN2_SafetyShutoff       : BOOL := FALSE;       (* Dual-channel SSOV steam/N2 isolation [-] *)
    bTireQualityPass_A               : BOOL := FALSE;       (* Cavity A vulcanization within ECU/t90 spec [-] *)
    bTireQualityPass_B               : BOOL := FALSE;       (* Cavity B vulcanization within ECU/t90 spec [-] *)
    rSPC_Cpk_ECU_A                   : REAL := 1.67;        (* Rolling 50-tire Cpk for Cavity A ECU [-] *)
    rSPC_Cpk_ECU_B                   : REAL := 1.67;        (* Rolling 50-tire Cpk for Cavity B ECU [-] *)
    rSPC_Cpk_ClampForce              : REAL := 1.67;        (* Rolling 50-tire Cpk for Clamp Force [-] *)
    rTotalEnergy_kJ                  : REAL := 0.0;         (* Current cycle thermal + hydraulic energy [kJ] *)
    dwTelemetry_Status0              : DWORD := 0;          (* 32-bit packed PackML/TMR/MPC status register [-] *)
    dwTelemetry_Status1              : DWORD := 0;          (* 32-bit packed valve/cavity/cure register [-] *)
    dwTelemetry_Alarm0               : DWORD := 0;          (* 32-bit packed ISA-18.2 alarm active word [-] *)
    dwTelemetry_SafetySIF            : DWORD := 0;          (* 32-bit packed Cat 4 PL e SIF diagnostic word [-] *)
END_VAR

VAR
    (* --- Internal Timing & Numerical Constants --- *)
    rDt_s                            : REAL := 0.010;       (* Scan interval in seconds [s] *)
    rDt_min                          : REAL := 0.00016667;  (* Scan interval in minutes [min] *)
    rR_GasConst_JmolK                : REAL := 8.314462;    (* Universal gas constant [J/(mol*K)] *)
    rActiveCycleTime_s               : REAL := 0.0;         (* Elapsed vulcanization cycle timer [s] *)
    rSubStepTimer_s                  : REAL := 0.0;         (* Current substep dwell timer [s] *)
    rMPC_TotalCost_J                 : REAL := 0.0;         (* Evaluated MPC horizon quadratic cost [-] *)
    rMPC_SlewLimitedFlag             : BOOL := FALSE;       (* True if MPC step clamped by slew limit [-] *)
    i                                : INT := 0;            (* Generic bounded loop index [-] *)
    j                                : INT := 0;            (* Generic bounded loop index [-] *)

    (* --- 8x8 Discrete Cyber-Physical State-Space Observer Matrices (Ts = 10 ms) --- *)
    (* States x[1..8]:                                                              *)
    (*   x[1]: Hydraulic Dome Clamping Force [kN] (scaled x1e-3 -> MN)              *)
    (*   x[2]: Cavity A Internal Bladder Pressure [bar]                             *)
    (*   x[3]: Cavity A Internal Bladder Fluid Temperature [deg C]                  *)
    (*   x[4]: Cavity A PCR Tire Tread-Belt Core Temperature [deg C]                *)
    (*   x[5]: Cavity B Internal Bladder Pressure [bar]                             *)
    (*   x[6]: Cavity B Internal Bladder Fluid Temperature [deg C]                  *)
    (*   x[7]: Cavity B PCR Tire Tread-Belt Core Temperature [deg C]                *)
    (*   x[8]: Mean Mold/Platen Thermal Block Temperature [deg C]                   *)
    (* Inputs u[1..6]:                                                              *)
    (*   u[1]: Main Hydraulic Clamp Proportional Valve [%]                          *)
    (*   u[2]: Cavity A Steam/N2 Pressurization Net Flow Command [%]                *)
    (*   u[3]: Cavity A Condensate Purge & Exhaust Cooling Command [%]              *)
    (*   u[4]: Cavity B Steam/N2 Pressurization Net Flow Command [%]                *)
    (*   u[5]: Cavity B Condensate Purge & Exhaust Cooling Command [%]              *)
    (*   u[6]: Platen & Tread Ring Thermal Heating Duty [%]                         *)
    (* Outputs y[1..6]: [ClampForce_MN, PressA_bar, TempA_degC, PressB_bar, TempB_degC, PlatenAvg_degC] *)
    A_mat                            : ARRAY[1..8, 1..8] OF REAL;
    B_mat                            : ARRAY[1..8, 1..6] OF REAL;
    C_mat                            : ARRAY[1..6, 1..8] OF REAL;
    D_mat                            : ARRAY[1..6, 1..6] OF REAL;
    L_obs                            : ARRAY[1..8, 1..6] OF REAL;
    x_hat                            : ARRAY[1..8] OF REAL;
    x_pred                           : ARRAY[1..8] OF REAL;
    x_ref                            : ARRAY[1..8] OF REAL;
    u_vec                            : ARRAY[1..6] OF REAL;
    u_prev                           : ARRAY[1..6] OF REAL;
    u_min                            : ARRAY[1..6] OF REAL;
    u_max                            : ARRAY[1..6] OF REAL;
    du_max                           : ARRAY[1..6] OF REAL;
    y_meas                           : ARRAY[1..6] OF REAL;
    y_hat                            : ARRAY[1..6] OF REAL;
    y_innov                          : ARRAY[1..6] OF REAL;

    (* --- Unrolled Receding-Horizon MPC (N=8) Cost & Gradient Vectors --- *)
    Q_diag                           : ARRAY[1..8] OF REAL;
    R_diag                           : ARRAY[1..6] OF REAL;
    P_term                           : ARRAY[1..8, 1..8] OF REAL;
    X_hor1, X_hor2, X_hor3, X_hor4   : ARRAY[1..8] OF REAL;
    X_hor5, X_hor6, X_hor7, X_hor8   : ARRAY[1..8] OF REAL;
    E_hor1, E_hor2, E_hor3, E_hor4   : ARRAY[1..8] OF REAL;
    E_hor5, E_hor6, E_hor7, E_hor8   : ARRAY[1..8] OF REAL;
    U_hor1, U_hor2, U_hor3, U_hor4   : ARRAY[1..6] OF REAL;
    U_hor5, U_hor6, U_hor7, U_hor8   : ARRAY[1..6] OF REAL;
    Lam1, Lam2, Lam3, Lam4           : ARRAY[1..8] OF REAL;
    Lam5, Lam6, Lam7, Lam8           : ARRAY[1..8] OF REAL;
    GradU1, GradU2, GradU3, GradU4   : ARRAY[1..6] OF REAL;
    GradU5, GradU6, GradU7, GradU8   : ARRAY[1..6] OF REAL;
    rMPC_StepAlpha                   : REAL := 0.015;       (* PGD descent step size [-] *)
    rMPC_ClampSlack_MN               : REAL := 0.0;         (* Soft constraint violation slack [MN] *)

    (* --- 2oo3 TMR Voting Internal State & Discrepancy Timers (6 Triads) --- *)
    rTMR_Tol_Clamp_kN                : REAL := 180.0;       (* Clamp force 2oo3 discrepancy limit [kN] *)
    rTMR_Tol_HydPress_bar            : REAL := 5.0;         (* Hydraulic press 2oo3 discrepancy limit [bar] *)
    rTMR_Tol_BladPress_bar           : REAL := 0.45;        (* Bladder press 2oo3 discrepancy limit [bar] *)
    rTMR_Tol_BladTemp_degC           : REAL := 2.5;         (* Bladder temp 2oo3 discrepancy limit [deg C] *)
    rTMR_DiscrepTime_ms              : REAL := 250.0;       (* Discrepancy confirmation debounce [ms] *)
    rTMR_Clamp_Timer12_ms            : REAL := 0.0;         (* Clamp triad ChA-ChB discrepancy timer [ms] *)
    rTMR_Clamp_Timer23_ms            : REAL := 0.0;         (* Clamp triad ChB-ChC discrepancy timer [ms] *)
    rTMR_Clamp_Timer13_ms            : REAL := 0.0;         (* Clamp triad ChA-ChC discrepancy timer [ms] *)
    rTMR_Hyd_Timer12_ms              : REAL := 0.0;         (* Hyd press ChA-ChB discrepancy timer [ms] *)
    rTMR_Hyd_Timer23_ms              : REAL := 0.0;         (* Hyd press ChB-ChC discrepancy timer [ms] *)
    rTMR_Hyd_Timer13_ms              : REAL := 0.0;         (* Hyd press ChA-ChC discrepancy timer [ms] *)
    rTMR_PA_Timer12_ms               : REAL := 0.0;         (* PressA ChA-ChB discrepancy timer [ms] *)
    rTMR_PA_Timer23_ms               : REAL := 0.0;         (* PressA ChB-ChC discrepancy timer [ms] *)
    rTMR_PA_Timer13_ms               : REAL := 0.0;         (* PressA ChA-ChC discrepancy timer [ms] *)
    rTMR_TA_Timer12_ms               : REAL := 0.0;         (* TempA ChA-ChB discrepancy timer [ms] *)
    rTMR_TA_Timer23_ms               : REAL := 0.0;         (* TempA ChB-ChC discrepancy timer [ms] *)
    rTMR_TA_Timer13_ms               : REAL := 0.0;         (* TempA ChA-ChC discrepancy timer [ms] *)
    rTMR_PB_Timer12_ms               : REAL := 0.0;         (* PressB ChA-ChB discrepancy timer [ms] *)
    rTMR_PB_Timer23_ms               : REAL := 0.0;         (* PressB ChB-ChC discrepancy timer [ms] *)
    rTMR_PB_Timer13_ms               : REAL := 0.0;         (* PressB ChA-ChC discrepancy timer [ms] *)
    rTMR_TB_Timer12_ms               : REAL := 0.0;         (* TempB ChA-ChB discrepancy timer [ms] *)
    rTMR_TB_Timer23_ms               : REAL := 0.0;         (* TempB ChB-ChC discrepancy timer [ms] *)
    rTMR_TB_Timer13_ms               : REAL := 0.0;         (* TempB ChA-ChC discrepancy timer [ms] *)
    iTMR_Mode_Clamp                  : INT := 3;            (* 3=2oo3, 2=1oo2 degraded, 1=1oo1, 0=Fault [-] *)
    iTMR_Mode_HydPress               : INT := 3;            (* Hydraulic pressure voting mode [-] *)
    iTMR_Mode_BladPressA             : INT := 3;            (* Cavity A bladder pressure voting mode [-] *)
    iTMR_Mode_BladTempA              : INT := 3;            (* Cavity A bladder temp voting mode [-] *)
    iTMR_Mode_BladPressB             : INT := 3;            (* Cavity B bladder pressure voting mode [-] *)
    iTMR_Mode_BladTempB              : INT := 3;            (* Cavity B bladder temp voting mode [-] *)
    bTMR_Fault_Clamp                 : BOOL := FALSE;       (* Complete triad failure Clamp Force [-] *)
    bTMR_Fault_HydPress              : BOOL := FALSE;       (* Complete triad failure Hyd Pressure [-] *)
    bTMR_Fault_BladPressA            : BOOL := FALSE;       (* Complete triad failure Bladder Press A [-] *)
    bTMR_Fault_BladTempA             : BOOL := FALSE;       (* Complete triad failure Bladder Temp A [-] *)
    bTMR_Fault_BladPressB            : BOOL := FALSE;       (* Complete triad failure Bladder Press B [-] *)
    bTMR_Fault_BladTempB             : BOOL := FALSE;       (* Complete triad failure Bladder Temp B [-] *)
    rTMR_HealthScore_pct             : REAL := 100.0;       (* Overall 18-channel sensor health [%] *)
    rTMR_ClampPrev_kN                : REAL := 0.0;         (* Bumpless previous scan value [kN] *)
    rTMR_HydPrev_bar                 : REAL := 0.0;         (* Bumpless previous scan value [bar] *)
    rTMR_PAPrev_bar                  : REAL := 0.0;         (* Bumpless previous scan value [bar] *)
    rTMR_TAPrev_degC                 : REAL := 150.0;       (* Bumpless previous scan value [deg C] *)
    rTMR_PBPrev_bar                  : REAL := 0.0;         (* Bumpless previous scan value [bar] *)
    rTMR_TBPrev_degC                 : REAL := 150.0;       (* Bumpless previous scan value [deg C] *)

    (* --- Non-Isothermal Arrhenius-Isayev Tire Cross-Section Cure Nodes (8 per Cavity) --- *)
    (* Node 1: Tread Crown, 2: Tread Shoulder, 3: Belt Edge, 4: Inner Liner,        *)
    (* Node 5: Upper Sidewall, 6: Lower Sidewall, 7: Bead Apex, 8: Bladder Wall     *)
    rNodeTempA_degC                  : ARRAY[1..8] OF REAL; (* Cavity A 8-node tire temps [deg C] *)
    rNodeTempB_degC                  : ARRAY[1..8] OF REAL; (* Cavity B 8-node tire temps [deg C] *)
    rNodeInductA_frac                : ARRAY[1..8] OF REAL; (* Cavity A Isayev induction integral [-] *)
    rNodeInductB_frac                : ARRAY[1..8] OF REAL; (* Cavity B Isayev induction integral [-] *)
    rNodeAlphaA                      : ARRAY[1..8] OF REAL; (* Cavity A degree of cure (0..1) [-] *)
    rNodeAlphaB                      : ARRAY[1..8] OF REAL; (* Cavity B degree of cure (0..1) [-] *)
    rNodeECUA                        : ARRAY[1..8] OF REAL; (* Cavity A node Equivalent Cure Units [ECU] *)
    rNodeECUB                        : ARRAY[1..8] OF REAL; (* Cavity B node Equivalent Cure Units [ECU] *)
    rNodeEa_Jmol                     : ARRAY[1..8] OF REAL; (* Rubber compound activation energy [J/mol] *)
    rNodeK0_1s                       : ARRAY[1..8] OF REAL; (* Arrhenius pre-exponential factor [1/s] *)
    rNodeTi0_s                       : ARRAY[1..8] OF REAL; (* Isayev induction pre-factor [s] *)
    rNodeEaInd_Jmol                  : ARRAY[1..8] OF REAL; (* Induction activation energy [J/mol] *)
    rCavityA_SatSteamTemp_degC       : REAL := 100.0;       (* Antoine saturated steam correlation [deg C] *)
    rCavityB_SatSteamTemp_degC       : REAL := 100.0;       (* Antoine saturated steam correlation [deg C] *)
    rCavityA_Superheat_degC          : REAL := 0.0;         (* Steam superheat / subcooling margin [deg C] *)
    rCavityB_Superheat_degC          : REAL := 0.0;         (* Steam superheat / subcooling margin [deg C] *)

    (* --- Anti-Windup Decoupled PID Backup & Thermal Zone Regulators --- *)
    rPID_Clamp_Int                   : REAL := 0.0;         (* Hydraulic clamp PID integral term [%] *)
    rPID_Clamp_PrevErr               : REAL := 0.0;         (* Hydraulic clamp previous error [kN] *)
    rPID_PressA_Int                  : REAL := 0.0;         (* Cavity A bladder pressure integral [%] *)
    rPID_PressA_PrevErr              : REAL := 0.0;         (* Cavity A bladder pressure prev error [bar] *)
    rPID_PressB_Int                  : REAL := 0.0;         (* Cavity B bladder pressure integral [%] *)
    rPID_PressB_PrevErr              : REAL := 0.0;         (* Cavity B bladder pressure prev error [bar] *)
    rPID_CondA_Int                   : REAL := 0.0;         (* Cavity A condensate level integral [%] *)
    rPID_CondB_Int                   : REAL := 0.0;         (* Cavity B condensate level integral [%] *)
    rPID_Platen_Int                  : ARRAY[1..7] OF REAL; (* 7 Thermal zone integral accumulators [%] *)
    rPID_Platen_PrevErr              : ARRAY[1..7] OF REAL; (* 7 Thermal zone prev errors [deg C] *)

    (* --- PackML FSM & Sequencer Internal Memory --- *)
    iPrevPackML_State                : INT := 0;            (* Previous scan PackML state [-] *)
    rPackML_DwellTimer_s             : REAL := 0.0;         (* Time spent in current PackML state [s] *)
    rLeakTest_StartPressA_bar        : REAL := 0.0;         (* Shaping bead-pinch leak test start A [bar] *)
    rLeakTest_StartPressB_bar        : REAL := 0.0;         (* Shaping bead-pinch leak test start B [bar] *)
    bMoldClosed_Verified             : BOOL := FALSE;       (* Dual-cavity mold & bayonet locked OK [-] *)
    bCycleCompleteLatched            : BOOL := FALSE;       (* Vulcanization cycle finished latch [-] *)
    rN2_MassConsumed_kg              : REAL := 0.0;         (* Cycle nitrogen mass consumed [kg] *)
    rSteam_MassConsumed_kg           : REAL := 0.0;         (* Cycle steam mass consumed [kg] *)
    rHydEnergy_kJ                    : REAL := 0.0;         (* Cycle hydraulic shaft work [kJ] *)
    rThermalEnergy_kJ                : REAL := 0.0;         (* Cycle thermal platen + steam heat [kJ] *)

    (* --- ANSI/ISA-18.2 32-Alarm Matrix State Variables --- *)
    bAlarm_Raw                       : ARRAY[1..32] OF BOOL;(* Raw threshold comparison state [-] *)
    bAlarm_Active                    : ARRAY[1..32] OF BOOL;(* Debounced active alarm state [-] *)
    bAlarm_Latched                   : ARRAY[1..32] OF BOOL;(* Unacknowledged latched alarm state [-] *)
    bAlarm_Shelved                   : ARRAY[1..32] OF BOOL;(* Operator-shelved alarm state [-] *)
    iAlarm_Priority                  : ARRAY[1..32] OF INT; (* 1=Crit, 2=High, 3=Med, 4=Diag [-] *)
    rAlarm_OnTimer_ms                : ARRAY[1..32] OF REAL;(* On-delay debounce timer [ms] *)
    rAlarm_OffTimer_ms               : ARRAY[1..32] OF REAL;(* Off-delay reset debounce timer [ms] *)
    rAlarm_UnackTimer_s              : ARRAY[1..32] OF REAL;(* SLA priority escalation timer [s] *)
    iFirstOut_AlarmID                : INT := 0;            (* First-out root cause alarm index (1..32) [-] *)
    iActiveCriticalAlarms            : INT := 0;            (* Count of active Priority 1 alarms [-] *)

    (* --- Cat 4 PL e Safety Instrumented Function (SIF) Internals --- *)
    rSIF_EStopDiscrep_ms             : REAL := 0.0;         (* E-Stop ChA/ChB discrepancy timer [ms] *)
    rSIF_CurtainFrontDiscrep_ms      : REAL := 0.0;         (* Front OSSD1/2 discrepancy timer [ms] *)
    rSIF_CurtainRearDiscrep_ms       : REAL := 0.0;         (* Rear OSSD1/2 discrepancy timer [ms] *)
    rSIF_PawlADiscrep_ms             : REAL := 0.0;         (* Lock pawl A ChA/ChB discrepancy [ms] *)
    rSIF_PawlBDiscrep_ms             : REAL := 0.0;         (* Lock pawl B ChA/ChB discrepancy [ms] *)
    bSIF_EStop_Fault                 : BOOL := FALSE;       (* E-Stop dual-channel fault latch [-] *)
    bSIF_Curtain_Fault               : BOOL := FALSE;       (* Light curtain cross-channel fault [-] *)
    bSIF_Pawl_Fault                  : BOOL := FALSE;       (* Mechanical lock pawl fault [-] *)
    bSIF_EDM_Fault                   : BOOL := FALSE;       (* Contactor EDM monitoring fault [-] *)
    bSIF_ZeroEnergyOK                : BOOL := FALSE;       (* Both bladders < 0.15 bar verified [-] *)
    bSIF_OverTonnageTrip             : BOOL := FALSE;       (* Clamping force > 12800 kN trip [-] *)

    (* --- 50-Tire Rolling SPC Cpk Statistical Quality Buffers --- *)
    rSPC_Buf_ECU_A                   : ARRAY[1..50] OF REAL;(* Last 50 tires Cavity A ECU [ECU] *)
    rSPC_Buf_ECU_B                   : ARRAY[1..50] OF REAL;(* Last 50 tires Cavity B ECU [ECU] *)
    rSPC_Buf_Clamp_kN                : ARRAY[1..50] OF REAL;(* Last 50 cycles peak clamp force [kN] *)
    rSPC_Buf_N2Press_bar             : ARRAY[1..50] OF REAL;(* Last 50 cycles mean N2 pressure [bar] *)
    rSPC_Buf_CycleTime_s             : ARRAY[1..50] OF REAL;(* Last 50 cycles total cure time [s] *)
    iSPC_SampleCount                 : INT := 0;            (* Valid samples in circular buffer (0..50) [-] *)
    bSPC_UpdateTrigger_Prev          : BOOL := FALSE;       (* Edge detector for cycle completion [-] *)
    rSPC_Mean_ECU_A                  : REAL := 38.5;        (* Rolling mean ECU Cavity A [ECU] *)
    rSPC_Std_ECU_A                   : REAL := 0.25;        (* Rolling std dev ECU Cavity A [ECU] *)
    rSPC_Mean_ECU_B                  : REAL := 38.5;        (* Rolling mean ECU Cavity B [ECU] *)
    rSPC_Std_ECU_B                   : REAL := 0.25;        (* Rolling std dev ECU Cavity B [ECU] *)
    rSPC_Mean_Clamp_kN               : REAL := 12000.0;     (* Rolling mean clamp force [kN] *)
    rSPC_Std_Clamp_kN                : REAL := 45.0;        (* Rolling std dev clamp force [kN] *)
    rSPC_Mean_N2_bar                 : REAL := 24.0;        (* Rolling mean N2 pressure [bar] *)
    rSPC_Std_N2_bar                  : REAL := 0.08;        (* Rolling std dev N2 pressure [bar] *)
    rSPC_Mean_Cycle_s                : REAL := 648.0;       (* Rolling mean cycle time [s] *)
    rSPC_Std_Cycle_s                 : REAL := 2.5;         (* Rolling std dev cycle time [s] *)
    rSPC_Cpk_N2Press                 : REAL := 1.67;        (* Rolling Cpk for 24-bar N2 pressure [-] *)
    rSPC_Cpk_CycleTime               : REAL := 1.67;        (* Rolling Cpk for total cycle time [-] *)

    (* --- Phase 1 TMR Local Scratch Variables --- *)
    bTMR_CF_ValidA, bTMR_CF_ValidB, bTMR_CF_ValidC : BOOL := TRUE;
    bTMR_CF_Disc12, bTMR_CF_Disc23, bTMR_CF_Disc13 : BOOL := FALSE;
    bTMR_CF_ChA_OK, bTMR_CF_ChB_OK, bTMR_CF_ChC_OK : BOOL := TRUE;
    rTMR_CF_D12, rTMR_CF_D23, rTMR_CF_D13        : REAL := 0.0;
    rTMR_CF_RawVoted, rTMR_CF_AlphaFilt     : REAL := 0.0;
    iTMR_CF_OKCount                      : INT := 3;
    bTMR_HP_ValidA, bTMR_HP_ValidB, bTMR_HP_ValidC : BOOL := TRUE;
    bTMR_HP_Disc12, bTMR_HP_Disc23, bTMR_HP_Disc13 : BOOL := FALSE;
    bTMR_HP_ChA_OK, bTMR_HP_ChB_OK, bTMR_HP_ChC_OK : BOOL := TRUE;
    rTMR_HP_D12, rTMR_HP_D23, rTMR_HP_D13        : REAL := 0.0;
    rTMR_HP_RawVoted, rTMR_HP_AlphaFilt     : REAL := 0.0;
    iTMR_HP_OKCount                      : INT := 3;
    bTMR_PA_ValidA, bTMR_PA_ValidB, bTMR_PA_ValidC : BOOL := TRUE;
    bTMR_PA_Disc12, bTMR_PA_Disc23, bTMR_PA_Disc13 : BOOL := FALSE;
    bTMR_PA_ChA_OK, bTMR_PA_ChB_OK, bTMR_PA_ChC_OK : BOOL := TRUE;
    rTMR_PA_D12, rTMR_PA_D23, rTMR_PA_D13        : REAL := 0.0;
    rTMR_PA_RawVoted, rTMR_PA_AlphaFilt     : REAL := 0.0;
    iTMR_PA_OKCount                      : INT := 3;
    bTMR_TA_ValidA, bTMR_TA_ValidB, bTMR_TA_ValidC : BOOL := TRUE;
    bTMR_TA_Disc12, bTMR_TA_Disc23, bTMR_TA_Disc13 : BOOL := FALSE;
    bTMR_TA_ChA_OK, bTMR_TA_ChB_OK, bTMR_TA_ChC_OK : BOOL := TRUE;
    rTMR_TA_D12, rTMR_TA_D23, rTMR_TA_D13        : REAL := 0.0;
    rTMR_TA_RawVoted, rTMR_TA_AlphaFilt     : REAL := 0.0;
    iTMR_TA_OKCount                      : INT := 3;
    bTMR_PB_ValidA, bTMR_PB_ValidB, bTMR_PB_ValidC : BOOL := TRUE;
    bTMR_PB_Disc12, bTMR_PB_Disc23, bTMR_PB_Disc13 : BOOL := FALSE;
    bTMR_PB_ChA_OK, bTMR_PB_ChB_OK, bTMR_PB_ChC_OK : BOOL := TRUE;
    rTMR_PB_D12, rTMR_PB_D23, rTMR_PB_D13        : REAL := 0.0;
    rTMR_PB_RawVoted, rTMR_PB_AlphaFilt     : REAL := 0.0;
    iTMR_PB_OKCount                      : INT := 3;
    bTMR_TB_ValidA, bTMR_TB_ValidB, bTMR_TB_ValidC : BOOL := TRUE;
    bTMR_TB_Disc12, bTMR_TB_Disc23, bTMR_TB_Disc13 : BOOL := FALSE;
    bTMR_TB_ChA_OK, bTMR_TB_ChB_OK, bTMR_TB_ChC_OK : BOOL := TRUE;
    rTMR_TB_D12, rTMR_TB_D23, rTMR_TB_D13        : REAL := 0.0;
    rTMR_TB_RawVoted, rTMR_TB_AlphaFilt     : REAL := 0.0;
    iTMR_TB_OKCount                      : INT := 3;

    (* --- Phase 2 Observer & Vulcanization Kinetics Scratch Variables --- *)
    rPlatenAvg_degC                  : REAL := 178.0;       (* Mean 6-zone platen/tread ring temp [deg C] *)
    rCondThermalPenaltyA             : REAL := 1.0;         (* Bladder A condensate heat-transfer derating [-] *)
    rCondThermalPenaltyB             : REAL := 1.0;         (* Bladder B condensate heat-transfer derating [-] *)
    rTempK_Node                      : REAL := 423.15;      (* Absolute nodal temperature [K] *)
    rArrhExp_Cure                    : REAL := 0.0;         (* Arrhenius exponent -Ea/(R*T_K) [-] *)
    rArrhExp_Ind                     : REAL := 0.0;         (* Induction Arrhenius exponent [-] *)
    rRateK_1s                        : REAL := 0.0;         (* Instantaneous cure rate constant [1/s] *)
    rIndTime_s                       : REAL := 100.0;       (* Instantaneous Isayev induction time [s] *)
    rDAlpha_dt                       : REAL := 0.0;         (* Autocatalytic cure rate [1/s] *)
    rQ10_Factor                      : REAL := 1.0;         (* Equivalent Cure Unit Q10 rate multiplier [-] *)
    rHeatFlux_Node_W                 : REAL := 0.0;         (* Nodal conductive/convective flux [W] *)
    rMaxNodeTempA_degC               : REAL := 28.0;        (* Hottest rubber node in Cavity A [deg C] *)
    rMinNodeTempA_degC               : REAL := 28.0;        (* Coldest rubber node in Cavity A [deg C] *)
    rMaxNodeTempB_degC               : REAL := 28.0;        (* Hottest rubber node in Cavity B [deg C] *)
    rMinNodeTempB_degC               : REAL := 28.0;        (* Coldest rubber node in Cavity B [deg C] *)
    rMinECUA_CurePoint               : REAL := 0.0;         (* Governing minimum ECU across Cavity A [ECU] *)
    rMinECUB_CurePoint               : REAL := 0.0;         (* Governing minimum ECU across Cavity B [ECU] *)
    rMinAlphaA_CurePoint             : REAL := 0.0;         (* Governing minimum degree of cure A [-] *)
    rMinAlphaB_CurePoint             : REAL := 0.0;         (* Governing minimum degree of cure B [-] *)
    rSteamEnthalpy_fg_kJkg           : REAL := 1938.0;      (* Latent heat of vaporization h_fg [kJ/kg] *)
    rSteamEnthalpy_g_kJkg            : REAL := 2794.0;      (* Saturated vapor enthalpy h_g [kJ/kg] *)
    rBladderA_HeatLoss_kW            : REAL := 0.0;         (* Cavity A bladder heat transfer rate [kW] *)
    rBladderB_HeatLoss_kW            : REAL := 0.0;         (* Cavity B bladder heat transfer rate [kW] *)
    rBladderA_N2Density_kgm3         : REAL := 0.0;         (* Cavity A N2 ideal-gas density [kg/m3] *)
    rBladderB_N2Density_kgm3         : REAL := 0.0;         (* Cavity B N2 ideal-gas density [kg/m3] *)
    rBladderA_FatigueDamage          : REAL := 0.0;         (* Miner cumulative bladder fatigue [-] *)
    rBladderB_FatigueDamage          : REAL := 0.0;         (* Miner cumulative bladder fatigue [-] *)
    rBladderA_LifeRemain_pct         : REAL := 100.0;       (* Estimated remaining bladder life [%] *)
    rBladderB_LifeRemain_pct         : REAL := 100.0;       (* Estimated remaining bladder life [%] *)
    rCondensateFilmThickA_mm         : REAL := 0.20;        (* Nusselt film thickness inside A [mm] *)
    rCondensateFilmThickB_mm         : REAL := 0.20;        (* Nusselt film thickness inside B [mm] *)

    (* --- Phase 3 MPC & Backup PID Scratch Variables --- *)
    rMPC_StageCost_J                 : REAL := 0.0;         (* Horizon steps 1..7 stage cost [-] *)
    rMPC_TermCost_J                  : REAL := 0.0;         (* Horizon step 8 terminal cost e8'Pe8 [-] *)
    rMPC_DeltaU                      : REAL := 0.0;         (* Candidate actuator move delta [%] *)
    rMPC_CandU                       : REAL := 0.0;         (* Candidate actuator command [%] *)
    rMPC_ClampRaw                    : REAL := 0.0;         (* Slew-clamped MPC output [%] *)
    rPID_Err                         : REAL := 0.0;         (* Backup PID instantaneous error [-] *)
    rPID_Deriv                       : REAL := 0.0;         (* Backup PID filtered derivative [-] *)
    rPID_Out                         : REAL := 0.0;         (* Backup PID unsaturated output [%] *)
    rMPC_Out_Clamp_pct               : REAL := 0.0;         (* MPC optimal hydraulic clamp command [%] *)
    rMPC_Out_PressA_pct              : REAL := 0.0;         (* MPC optimal Cavity A pressurize cmd [%] *)
    rMPC_Out_ExhaustA_pct            : REAL := 0.0;         (* MPC optimal Cavity A exhaust/drain [%] *)
    rMPC_Out_PressB_pct              : REAL := 0.0;         (* MPC optimal Cavity B pressurize cmd [%] *)
    rMPC_Out_ExhaustB_pct            : REAL := 0.0;         (* MPC optimal Cavity B exhaust/drain [%] *)
    rMPC_Out_PlatenHeat_pct          : REAL := 0.0;         (* MPC optimal platen heating duty [%] *)

    (* --- Phase 4 PackML FSM, Cure Sequencer & Thermal Zone Scratch Variables --- *)
    rTieBarImbalance_kN              : REAL := 0.0;         (* Max-Min across 4 tie-bars [kN] *)
    rTieBarMax_kN                    : REAL := 0.0;         (* Peak individual tie-bar load [kN] *)
    rTieBarMin_kN                    : REAL := 0.0;         (* Minimum individual tie-bar load [kN] *)
    rDomeSkew_mm                     : REAL := 0.0;         (* Left-Right dome encoder skew [mm] *)
    rLeakDecayA_bar                  : REAL := 0.0;         (* Shaping bead-pinch pressure drop A [bar] *)
    rLeakDecayB_bar                  : REAL := 0.0;         (* Shaping bead-pinch pressure drop B [bar] *)
    rCondErrA_mm                     : REAL := 0.0;         (* Cavity A condensate pot level err [mm] *)
    rCondErrB_mm                     : REAL := 0.0;         (* Cavity B condensate pot level err [mm] *)
    rCondTrapDeltaT_A_degC           : REAL := 0.0;         (* Cavity A steam trap subcooling [deg C] *)
    rCondTrapDeltaT_B_degC           : REAL := 0.0;         (* Cavity B steam trap subcooling [deg C] *)
    rZoneErr                         : REAL := 0.0;         (* Platen thermal zone error [deg C] *)
    rZoneDeriv                       : REAL := 0.0;         (* Platen thermal zone derivative [deg C/s] *)
    rZoneOut                         : REAL := 0.0;         (* Platen thermal zone PID duty [%] *)
    bCureComplete_A                  : BOOL := FALSE;       (* Cavity A Arrhenius ECU & alpha met [-] *)
    bCureComplete_B                  : BOOL := FALSE;       (* Cavity B Arrhenius ECU & alpha met [-] *)
    rPeakClampThisCycle_kN           : REAL := 0.0;         (* Peak clamping force captured [kN] *)
    rN2MeanPressSum_bar              : REAL := 0.0;         (* Accumulator for N2 phase mean press [bar] *)
    iN2MeanSampleCount               : DINT := 0;           (* Sample count during N2 cure phase [-] *)
    rN2MeanPressCycle_bar            : REAL := 24.0;        (* Computed mean N2 cure pressure [bar] *)
    rSegMoldA_CamAngle_tan           : REAL := 0.2679;      (* tan(15 deg) taper cam ratio [-] *)
    rSegMoldA_EstRadius_mm           : REAL := 320.0;       (* Cavity A tread segment radius [mm] *)
    rSegMoldB_EstRadius_mm           : REAL := 320.0;       (* Cavity B tread segment radius [mm] *)
    rSegMoldA_PinchForce_kN          : REAL := 0.0;         (* Estimated segment flash pinch force [kN] *)
    rSegMoldB_PinchForce_kN          : REAL := 0.0;         (* Estimated segment flash pinch force [kN] *)
    rHydBulkModulus_MPa              : REAL := 1420.0;      (* Effective oil bulk modulus [MPa] *)
    rHydAccumGasVol_L                : REAL := 18.5;        (* Polytropic N2 accumulator gas vol [L] *)
    rHydFlowDemand_Lmin              : REAL := 0.0;         (* Estimated pump flow demand [L/min] *)

    (* --- Phase 6 Cat 4 PL e Safety SIF Local Scratch Variables --- *)
    bSIF_EStop_OK                    : BOOL := FALSE;       (* Dual-channel E-Stop loop healthy [-] *)
    bSIF_CurtainFront_OK             : BOOL := FALSE;       (* Front light curtain OSSD1/2 healthy [-] *)
    bSIF_CurtainRear_OK              : BOOL := FALSE;       (* Rear light curtain OSSD1/2 healthy [-] *)
    bSIF_PawlsVerified_OK            : BOOL := FALSE;       (* Mechanical lock pawls engaged when open [-] *)
    bSIF_DomeIsOpen                  : BOOL := FALSE;       (* Hydraulic dome above 800 mm open threshold [-] *)

    (* --- Phase 7 SPC Cpk Calculation Scratch Variables --- *)
    bSPC_UpdateEdge                  : BOOL := FALSE;       (* Rising edge of cycle complete [-] *)
    rSPC_Sum                         : REAL := 0.0;         (* Summation accumulator [-] *)
    rSPC_VarSum                      : REAL := 0.0;         (* Squared deviation accumulator [-] *)
    rSPC_Diff                        : REAL := 0.0;         (* Sample minus mean [-] *)
    rSPC_CpkUpper                    : REAL := 1.67;        (* Upper specification Cpk_u [-] *)
    rSPC_CpkLower                    : REAL := 1.67;        (* Lower specification Cpk_l [-] *)
    bSPC_NelsonRule1_3Sigma          : BOOL := FALSE;       (* Nelson Rule 1: Point > 3*sigma [-] *)
    bSPC_NelsonRule2_9PtRun          : BOOL := FALSE;       (* Nelson Rule 2: 9 pts same side of mean [-] *)
    bSPC_NelsonRule3_6PtTrend        : BOOL := FALSE;       (* Nelson Rule 3: 6 pts monotonic drift [-] *)
    iSPC_RunAboveCnt                 : INT := 0;            (* Count of consecutive pts > mean [-] *)
    iSPC_RunBelowCnt                 : INT := 0;            (* Count of consecutive pts < mean [-] *)
    iSPC_TrendUpCnt                  : INT := 0;            (* Count of consecutive rising pts [-] *)
    iSPC_TrendDnCnt                  : INT := 0;            (* Count of consecutive falling pts [-] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: FIRST-SCAN DETERMINISTIC MATRIX & KINETIC PARAMETER INITIALIZATION  *)
(* ============================================================================ *)
IF rScanTime_ms >= 1.0 THEN
    rDt_s := rScanTime_ms * 0.001;
ELSE
    rDt_s := 0.010;
END_IF;
rDt_min := rDt_s / 60.0;

IF bFirstScan OR (iPackML_State = 0) THEN
    (* --- Initialize 8x8 Discrete System Transition Matrix A (Ts = 0.010 s) --- *)
    (* Row 1: Hydraulic Dome Clamping Force [MN] dynamics (tau_hyd = 0.18 s) *)
    A_mat[1,1] := 0.9460; A_mat[1,2] := 0.0012; A_mat[1,3] := 0.0000; A_mat[1,4] := 0.0000;
    A_mat[1,5] := 0.0012; A_mat[1,6] := 0.0000; A_mat[1,7] := 0.0000; A_mat[1,8] := 0.0004;
    (* Row 2: Cavity A Bladder Pressure [bar] dynamics (tau_p = 0.35 s, coupled to TempA) *)
    A_mat[2,1] := 0.0005; A_mat[2,2] := 0.9718; A_mat[2,3] := 0.0028; A_mat[2,4] := 0.0002;
    A_mat[2,5] := 0.0000; A_mat[2,6] := 0.0000; A_mat[2,7] := 0.0000; A_mat[2,8] := 0.0003;
    (* Row 3: Cavity A Bladder Fluid Temperature [deg C] dynamics *)
    A_mat[3,1] := 0.0000; A_mat[3,2] := 0.0065; A_mat[3,3] := 0.9925; A_mat[3,4] := 0.0032;
    A_mat[3,5] := 0.0000; A_mat[3,6] := 0.0000; A_mat[3,7] := 0.0000; A_mat[3,8] := 0.0024;
    (* Row 4: Cavity A PCR Tire Tread-Belt Core Temperature [deg C] thermal diffusion *)
    A_mat[4,1] := 0.0001; A_mat[4,2] := 0.0004; A_mat[4,3] := 0.0048; A_mat[4,4] := 0.9912;
    A_mat[4,5] := 0.0000; A_mat[4,6] := 0.0000; A_mat[4,7] := 0.0000; A_mat[4,8] := 0.0038;
    (* Row 5: Cavity B Bladder Pressure [bar] dynamics *)
    A_mat[5,1] := 0.0005; A_mat[5,2] := 0.0000; A_mat[5,3] := 0.0000; A_mat[5,4] := 0.0000;
    A_mat[5,5] := 0.9718; A_mat[5,6] := 0.0028; A_mat[5,7] := 0.0002; A_mat[5,8] := 0.0003;
    (* Row 6: Cavity B Bladder Fluid Temperature [deg C] dynamics *)
    A_mat[6,1] := 0.0000; A_mat[6,2] := 0.0000; A_mat[6,3] := 0.0000; A_mat[6,4] := 0.0000;
    A_mat[6,5] := 0.0065; A_mat[6,6] := 0.9925; A_mat[6,7] := 0.0032; A_mat[6,8] := 0.0024;
    (* Row 7: Cavity B PCR Tire Tread-Belt Core Temperature [deg C] thermal diffusion *)
    A_mat[7,1] := 0.0001; A_mat[7,2] := 0.0000; A_mat[7,3] := 0.0000; A_mat[7,4] := 0.0000;
    A_mat[7,5] := 0.0004; A_mat[7,6] := 0.0048; A_mat[7,7] := 0.9912; A_mat[7,8] := 0.0038;
    (* Row 8: Mean Mold/Platen Thermal Block Temperature [deg C] *)
    A_mat[8,1] := 0.0000; A_mat[8,2] := 0.0002; A_mat[8,3] := 0.0015; A_mat[8,4] := 0.0018;
    A_mat[8,5] := 0.0002; A_mat[8,6] := 0.0015; A_mat[8,7] := 0.0018; A_mat[8,8] := 0.9945;

    (* --- Initialize 8x6 Discrete Control Input Matrix B --- *)
    B_mat[1,1] := 0.0085; B_mat[1,2] := -0.0003; B_mat[1,3] := 0.0001; B_mat[1,4] := -0.0003; B_mat[1,5] := 0.0001; B_mat[1,6] := 0.0000;
    B_mat[2,1] := 0.0002; B_mat[2,2] :=  0.0092; B_mat[2,3] := -0.0074; B_mat[2,4] :=  0.0000; B_mat[2,5] := 0.0000; B_mat[2,6] := 0.0001;
    B_mat[3,1] := 0.0000; B_mat[3,2] :=  0.0110; B_mat[3,3] := -0.0045; B_mat[3,4] :=  0.0000; B_mat[3,5] := 0.0000; B_mat[3,6] := 0.0012;
    B_mat[4,1] := 0.0001; B_mat[4,2] :=  0.0008; B_mat[4,3] := -0.0002; B_mat[4,4] :=  0.0000; B_mat[4,5] := 0.0000; B_mat[4,6] := 0.0024;
    B_mat[5,1] := 0.0002; B_mat[5,2] :=  0.0000; B_mat[5,3] :=  0.0000; B_mat[5,4] :=  0.0092; B_mat[5,5] := -0.0074; B_mat[5,6] := 0.0001;
    B_mat[6,1] := 0.0000; B_mat[6,2] :=  0.0000; B_mat[6,3] :=  0.0000; B_mat[6,4] :=  0.0110; B_mat[6,5] := -0.0045; B_mat[6,6] := 0.0012;
    B_mat[7,1] := 0.0001; B_mat[7,2] :=  0.0000; B_mat[7,3] :=  0.0000; B_mat[7,4] :=  0.0008; B_mat[7,5] := -0.0002; B_mat[7,6] := 0.0024;
    B_mat[8,1] := 0.0000; B_mat[8,2] :=  0.0004; B_mat[8,3] := -0.0001; B_mat[8,4] :=  0.0004; B_mat[8,5] := -0.0001; B_mat[8,6] := 0.0095;

    (* --- Initialize 6x8 Measurement Matrix C & 6x6 Feedthrough Matrix D --- *)
    C_mat[1,1] := 1.0000; C_mat[1,2] := 0.0000; C_mat[1,3] := 0.0000; C_mat[1,4] := 0.0000; C_mat[1,5] := 0.0000; C_mat[1,6] := 0.0000; C_mat[1,7] := 0.0000; C_mat[1,8] := 0.0000;
    C_mat[2,1] := 0.0000; C_mat[2,2] := 1.0000; C_mat[2,3] := 0.0000; C_mat[2,4] := 0.0000; C_mat[2,5] := 0.0000; C_mat[2,6] := 0.0000; C_mat[2,7] := 0.0000; C_mat[2,8] := 0.0000;
    C_mat[3,1] := 0.0000; C_mat[3,2] := 0.0000; C_mat[3,3] := 0.9600; C_mat[3,4] := 0.0400; C_mat[3,5] := 0.0000; C_mat[3,6] := 0.0000; C_mat[3,7] := 0.0000; C_mat[3,8] := 0.0000;
    C_mat[4,1] := 0.0000; C_mat[4,2] := 0.0000; C_mat[4,3] := 0.0000; C_mat[4,4] := 0.0000; C_mat[4,5] := 1.0000; C_mat[4,6] := 0.0000; C_mat[4,7] := 0.0000; C_mat[4,8] := 0.0000;
    C_mat[5,1] := 0.0000; C_mat[5,2] := 0.0000; C_mat[5,3] := 0.0000; C_mat[5,4] := 0.0000; C_mat[5,5] := 0.0000; C_mat[5,6] := 0.9600; C_mat[5,7] := 0.0400; C_mat[5,8] := 0.0000;
    C_mat[6,1] := 0.0000; C_mat[6,2] := 0.0000; C_mat[6,3] := 0.0000; C_mat[6,4] := 0.0250; C_mat[6,5] := 0.0000; C_mat[6,6] := 0.0000; C_mat[6,7] := 0.0250; C_mat[6,8] := 0.9500;

    D_mat[1,1] := 0.0012; D_mat[1,2] := 0.0000; D_mat[1,3] := 0.0000; D_mat[1,4] := 0.0000; D_mat[1,5] := 0.0000; D_mat[1,6] := 0.0000;
    D_mat[2,1] := 0.0000; D_mat[2,2] := 0.0015; D_mat[2,3] := -0.0010; D_mat[2,4] := 0.0000; D_mat[2,5] := 0.0000; D_mat[2,6] := 0.0000;
    D_mat[3,1] := 0.0000; D_mat[3,2] := 0.0005; D_mat[3,3] := -0.0002; D_mat[3,4] := 0.0000; D_mat[3,5] := 0.0000; D_mat[3,6] := 0.0000;
    D_mat[4,1] := 0.0000; D_mat[4,2] := 0.0000; D_mat[4,3] :=  0.0000; D_mat[4,4] := 0.0015; D_mat[4,5] := -0.0010; D_mat[4,6] := 0.0000;
    D_mat[5,1] := 0.0000; D_mat[5,2] := 0.0000; D_mat[5,3] :=  0.0000; D_mat[5,4] := 0.0005; D_mat[5,5] := -0.0002; D_mat[5,6] := 0.0000;
    D_mat[6,1] := 0.0000; D_mat[6,2] := 0.0000; D_mat[6,3] :=  0.0000; D_mat[6,4] := 0.0000; D_mat[6,5] :=  0.0000; D_mat[6,6] := 0.0008;

    (* --- Initialize 8x6 Steady-State Kalman/Luenberger Observer Gain Matrix L --- *)
    L_obs[1,1] := 0.4200; L_obs[1,2] := 0.0080; L_obs[1,3] := 0.0000; L_obs[1,4] := 0.0080; L_obs[1,5] := 0.0000; L_obs[1,6] := 0.0010;
    L_obs[2,1] := 0.0040; L_obs[2,2] := 0.4800; L_obs[2,3] := 0.0150; L_obs[2,4] := 0.0000; L_obs[2,5] := 0.0000; L_obs[2,6] := 0.0020;
    L_obs[3,1] := 0.0000; L_obs[3,2] := 0.0250; L_obs[3,3] := 0.3900; L_obs[3,4] := 0.0000; L_obs[3,5] := 0.0000; L_obs[3,6] := 0.0120;
    L_obs[4,1] := 0.0000; L_obs[4,2] := 0.0060; L_obs[4,3] := 0.0850; L_obs[4,4] := 0.0000; L_obs[4,5] := 0.0000; L_obs[4,6] := 0.0650;
    L_obs[5,1] := 0.0040; L_obs[5,2] := 0.0000; L_obs[5,3] := 0.0000; L_obs[5,4] := 0.4800; L_obs[5,5] := 0.0150; L_obs[5,6] := 0.0020;
    L_obs[6,1] := 0.0000; L_obs[6,2] := 0.0000; L_obs[6,3] := 0.0000; L_obs[6,4] := 0.0250; L_obs[6,5] := 0.3900; L_obs[6,6] := 0.0120;
    L_obs[7,1] := 0.0000; L_obs[7,2] := 0.0000; L_obs[7,3] := 0.0000; L_obs[7,4] := 0.0060; L_obs[7,5] := 0.0850; L_obs[7,6] := 0.0650;
    L_obs[8,1] := 0.0000; L_obs[8,2] := 0.0020; L_obs[8,3] := 0.0140; L_obs[8,4] := 0.0020; L_obs[8,5] := 0.0140; L_obs[8,6] := 0.4400;

    (* --- Initialize MPC Q, R, Terminal P Matrices & Actuator Bounds --- *)
    Q_diag[1] := 120.0; Q_diag[2] := 85.0; Q_diag[3] := 42.0; Q_diag[4] := 60.0;
    Q_diag[5] := 85.0;  Q_diag[6] := 42.0; Q_diag[7] := 60.0; Q_diag[8] := 55.0;
    R_diag[1] := 0.45;  R_diag[2] := 0.60; R_diag[3] := 0.85;
    R_diag[4] := 0.60;  R_diag[5] := 0.85; R_diag[6] := 0.35;
    u_min[1] := 0.0; u_max[1] := 100.0; du_max[1] := 2.5;
    u_min[2] := 0.0; u_max[2] := 100.0; du_max[2] := 3.0;
    u_min[3] := 0.0; u_max[3] := 100.0; du_max[3] := 3.5;
    u_min[4] := 0.0; u_max[4] := 100.0; du_max[4] := 3.0;
    u_min[5] := 0.0; u_max[5] := 100.0; du_max[5] := 3.5;
    u_min[6] := 0.0; u_max[6] := 100.0; du_max[6] := 1.5;

    P_term[1,1] := 360.0; P_term[1,2] := 4.5;   P_term[1,3] := 0.0;   P_term[1,4] := 0.0;   P_term[1,5] := 4.5;   P_term[1,6] := 0.0;   P_term[1,7] := 0.0;   P_term[1,8] := 1.2;
    P_term[2,1] := 4.5;   P_term[2,2] := 255.0; P_term[2,3] := 18.0;  P_term[2,4] := 6.0;   P_term[2,5] := 0.0;   P_term[2,6] := 0.0;   P_term[2,7] := 0.0;   P_term[2,8] := 2.5;
    P_term[3,1] := 0.0;   P_term[3,2] := 18.0;  P_term[3,3] := 140.0; P_term[3,4] := 24.0;  P_term[3,5] := 0.0;   P_term[3,6] := 0.0;   P_term[3,7] := 0.0;   P_term[3,8] := 8.5;
    P_term[4,1] := 0.0;   P_term[4,2] := 6.0;   P_term[4,3] := 24.0;  P_term[4,4] := 210.0; P_term[4,5] := 0.0;   P_term[4,6] := 0.0;   P_term[4,7] := 0.0;   P_term[4,8] := 14.0;
    P_term[5,1] := 4.5;   P_term[5,2] := 0.0;   P_term[5,3] := 0.0;   P_term[5,4] := 0.0;   P_term[5,5] := 255.0; P_term[5,6] := 18.0;  P_term[5,7] := 6.0;   P_term[5,8] := 2.5;
    P_term[6,1] := 0.0;   P_term[6,2] := 0.0;   P_term[6,3] := 0.0;   P_term[6,4] := 0.0;   P_term[6,5] := 18.0;  P_term[6,6] := 140.0; P_term[6,7] := 24.0;  P_term[6,8] := 8.5;
    P_term[7,1] := 0.0;   P_term[7,2] := 0.0;   P_term[7,3] := 0.0;   P_term[7,4] := 0.0;   P_term[7,5] := 6.0;   P_term[7,6] := 24.0;  P_term[7,7] := 210.0; P_term[7,8] := 14.0;
    P_term[8,1] := 1.2;   P_term[8,2] := 2.5;   P_term[8,3] := 8.5;   P_term[8,4] := 14.0;  P_term[8,5] := 2.5;   P_term[8,6] := 8.5;   P_term[8,7] := 14.0;  P_term[8,8] := 175.0;

    (* --- Initialize Arrhenius-Isayev Rubber Vulcanization Kinetic Constants --- *)
    (* Compound profiles for 8 PCR tire regions [J/mol], [1/s], [s] *)
    rNodeEa_Jmol[1] := 88500.0; rNodeK0_1s[1] := 1.45E7; rNodeTi0_s[1] := 1.10E-7; rNodeEaInd_Jmol[1] := 82400.0; (* Tread Crown *)
    rNodeEa_Jmol[2] := 88500.0; rNodeK0_1s[2] := 1.45E7; rNodeTi0_s[2] := 1.10E-7; rNodeEaInd_Jmol[2] := 82400.0; (* Tread Shoulder *)
    rNodeEa_Jmol[3] := 91200.0; rNodeK0_1s[3] := 2.80E7; rNodeTi0_s[3] := 8.50E-8; rNodeEaInd_Jmol[3] := 84600.0; (* Steel Belt Skim *)
    rNodeEa_Jmol[4] := 93800.0; rNodeK0_1s[4] := 4.10E7; rNodeTi0_s[4] := 1.40E-7; rNodeEaInd_Jmol[4] := 86100.0; (* Halobutyl Inner Liner *)
    rNodeEa_Jmol[5] := 85400.0; rNodeK0_1s[5] := 9.20E6; rNodeTi0_s[5] := 1.65E-7; rNodeEaInd_Jmol[5] := 79800.0; (* Upper Sidewall *)
    rNodeEa_Jmol[6] := 85400.0; rNodeK0_1s[6] := 9.20E6; rNodeTi0_s[6] := 1.65E-7; rNodeEaInd_Jmol[6] := 79800.0; (* Lower Sidewall *)
    rNodeEa_Jmol[7] := 95600.0; rNodeK0_1s[7] := 6.80E7; rNodeTi0_s[7] := 6.20E-8; rNodeEaInd_Jmol[7] := 88200.0; (* Hard Bead Apex *)
    rNodeEa_Jmol[8] := 98200.0; rNodeK0_1s[8] := 1.20E6; rNodeTi0_s[8] := 5.00E-7; rNodeEaInd_Jmol[8] := 90500.0; (* Butyl Bladder Wall *)

    FOR i := 1 TO 8 DO
        rNodeTempA_degC[i] := 28.0;
        rNodeTempB_degC[i] := 28.0;
        rNodeInductA_frac[i] := 0.0;
        rNodeInductB_frac[i] := 0.0;
        rNodeAlphaA[i] := 0.0;
        rNodeAlphaB[i] := 0.0;
        rNodeECUA[i] := 0.0;
        rNodeECUB[i] := 0.0;
        x_hat[i] := 0.0;
        x_pred[i] := 0.0;
        x_ref[i] := 0.0;
    END_FOR;
    x_hat[3] := 150.0; x_hat[4] := 28.0; x_hat[6] := 150.0; x_hat[7] := 28.0; x_hat[8] := 178.0;

    (* --- Initialize ISA-18.2 32-Alarm Priorities --- *)
    FOR i := 1 TO 32 DO
        bAlarm_Raw[i] := FALSE;
        bAlarm_Active[i] := FALSE;
        bAlarm_Latched[i] := FALSE;
        bAlarm_Shelved[i] := FALSE;
        rAlarm_OnTimer_ms[i] := 0.0;
        rAlarm_OffTimer_ms[i] := 0.0;
        rAlarm_UnackTimer_s[i] := 0.0;
        IF i <= 8 THEN
            iAlarm_Priority[i] := 1; (* Priority 1: Critical Safety/Equipment Protection *)
        ELSIF i <= 18 THEN
            iAlarm_Priority[i] := 2; (* Priority 2: High Process/Cure Quality Deviation *)
        ELSIF i <= 26 THEN
            iAlarm_Priority[i] := 3; (* Priority 3: Medium Utility/Condensate Warning *)
        ELSE
            iAlarm_Priority[i] := 4; (* Priority 4: Diagnostic / TMR Degraded / Maintenance *)
        END_IF;
    END_FOR;

    (* --- Seed 50-Tire SPC Quality Buffers with Nominal Baseline --- *)
    FOR i := 1 TO 50 DO
        rSPC_Buf_ECU_A[i] := 38.5;
        rSPC_Buf_ECU_B[i] := 38.5;
        rSPC_Buf_Clamp_kN[i] := 12000.0;
        rSPC_Buf_N2Press_bar[i] := 24.0;
        rSPC_Buf_CycleTime_s[i] := 648.0;
    END_FOR;
    iSPC_SampleCount := 50;
    iPackML_State := 2; (* Transition to STOPPED after initialization *)
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          AND BUMPLESS DEGRADATION ACROSS 6 SENSOR TRIADS (18 CHANNELS)       *)
(* ============================================================================ *)

(* --- TRIAD 1: MAIN HYDRAULIC DOME CLAMPING FORCE [kN] --- *)
bTMR_CF_ValidA := bClampForce_ChA_HWOK AND (rClampForce_ChA_kN >= -50.00) AND (rClampForce_ChA_kN <= 15000.00);
bTMR_CF_ValidB := bClampForce_ChB_HWOK AND (rClampForce_ChB_kN >= -50.00) AND (rClampForce_ChB_kN <= 15000.00);
bTMR_CF_ValidC := bClampForce_ChC_HWOK AND (rClampForce_ChC_kN >= -50.00) AND (rClampForce_ChC_kN <= 15000.00);

(* Pairwise absolute deviation checks against [kN] discrepancy tolerance *)
rTMR_CF_D12 := ABS(rClampForce_ChA_kN - rClampForce_ChB_kN);
rTMR_CF_D23 := ABS(rClampForce_ChB_kN - rClampForce_ChC_kN);
rTMR_CF_D13 := ABS(rClampForce_ChA_kN - rClampForce_ChC_kN);

IF bTMR_CF_ValidA AND bTMR_CF_ValidB AND (rTMR_CF_D12 > rTMR_Tol_Clamp_kN) THEN
    rTMR_Clamp_Timer12_ms := MIN(rTMR_Clamp_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Clamp_Timer12_ms := MAX(rTMR_Clamp_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_CF_ValidB AND bTMR_CF_ValidC AND (rTMR_CF_D23 > rTMR_Tol_Clamp_kN) THEN
    rTMR_Clamp_Timer23_ms := MIN(rTMR_Clamp_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Clamp_Timer23_ms := MAX(rTMR_Clamp_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_CF_ValidA AND bTMR_CF_ValidC AND (rTMR_CF_D13 > rTMR_Tol_Clamp_kN) THEN
    rTMR_Clamp_Timer13_ms := MIN(rTMR_Clamp_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Clamp_Timer13_ms := MAX(rTMR_Clamp_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_CF_Disc12 := (rTMR_Clamp_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_CF_Disc23 := (rTMR_Clamp_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_CF_Disc13 := (rTMR_Clamp_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_CF_ChA_OK := bTMR_CF_ValidA AND NOT (bTMR_CF_Disc12 AND bTMR_CF_Disc13 AND NOT bTMR_CF_Disc23);
bTMR_CF_ChB_OK := bTMR_CF_ValidB AND NOT (bTMR_CF_Disc12 AND bTMR_CF_Disc23 AND NOT bTMR_CF_Disc13);
bTMR_CF_ChC_OK := bTMR_CF_ValidC AND NOT (bTMR_CF_Disc13 AND bTMR_CF_Disc23 AND NOT bTMR_CF_Disc12);

iTMR_CF_OKCount := BOOL_TO_INT(bTMR_CF_ChA_OK) + BOOL_TO_INT(bTMR_CF_ChB_OK) + BOOL_TO_INT(bTMR_CF_ChC_OK);

IF iTMR_CF_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rClampForce_ChA_kN >= rClampForce_ChB_kN) AND (rClampForce_ChA_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChA_kN <= rClampForce_ChB_kN) AND (rClampForce_ChA_kN >= rClampForce_ChC_kN)) THEN
        rTMR_CF_RawVoted := rClampForce_ChA_kN;
    ELSIF ((rClampForce_ChB_kN >= rClampForce_ChA_kN) AND (rClampForce_ChB_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChB_kN <= rClampForce_ChA_kN) AND (rClampForce_ChB_kN >= rClampForce_ChC_kN)) THEN
        rTMR_CF_RawVoted := rClampForce_ChB_kN;
    ELSE
        rTMR_CF_RawVoted := rClampForce_ChC_kN;
    END_IF;
    iTMR_Mode_Clamp := 3;
    bTMR_Fault_Clamp := FALSE;
ELSIF iTMR_CF_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_CF_ChA_OK AND bTMR_CF_ChB_OK THEN
        rTMR_CF_RawVoted := 0.5 * (rClampForce_ChA_kN + rClampForce_ChB_kN);
    ELSIF bTMR_CF_ChB_OK AND bTMR_CF_ChC_OK THEN
        rTMR_CF_RawVoted := 0.5 * (rClampForce_ChB_kN + rClampForce_ChC_kN);
    ELSE
        rTMR_CF_RawVoted := 0.5 * (rClampForce_ChA_kN + rClampForce_ChC_kN);
    END_IF;
    iTMR_Mode_Clamp := 2;
    bTMR_Fault_Clamp := FALSE;
ELSIF iTMR_CF_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_CF_ChA_OK THEN
        rTMR_CF_RawVoted := rClampForce_ChA_kN;
    ELSIF bTMR_CF_ChB_OK THEN
        rTMR_CF_RawVoted := rClampForce_ChB_kN;
    ELSE
        rTMR_CF_RawVoted := rClampForce_ChC_kN;
    END_IF;
    iTMR_Mode_Clamp := 1;
    bTMR_Fault_Clamp := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_CF_RawVoted := rTMR_ClampPrev_kN;
    iTMR_Mode_Clamp := 0;
    bTMR_Fault_Clamp := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.025 [s]) *)
rTMR_CF_AlphaFilt := rDt_s / (0.0250 + rDt_s);
rVoted_ClampForce_kN := rTMR_ClampPrev_kN + rTMR_CF_AlphaFilt * (rTMR_CF_RawVoted - rTMR_ClampPrev_kN);
rTMR_ClampPrev_kN := rVoted_ClampForce_kN;

(* --- TRIAD 2: MAIN DOME HYDRAULIC SYSTEM PRESSURE [bar] --- *)
bTMR_HP_ValidA := bHydDomePress_ChA_HWOK AND (rHydDomePress_ChA_bar >= -1.00) AND (rHydDomePress_ChA_bar <= 400.00);
bTMR_HP_ValidB := bHydDomePress_ChB_HWOK AND (rHydDomePress_ChB_bar >= -1.00) AND (rHydDomePress_ChB_bar <= 400.00);
bTMR_HP_ValidC := bHydDomePress_ChC_HWOK AND (rHydDomePress_ChC_bar >= -1.00) AND (rHydDomePress_ChC_bar <= 400.00);

(* Pairwise absolute deviation checks against [bar] discrepancy tolerance *)
rTMR_HP_D12 := ABS(rHydDomePress_ChA_bar - rHydDomePress_ChB_bar);
rTMR_HP_D23 := ABS(rHydDomePress_ChB_bar - rHydDomePress_ChC_bar);
rTMR_HP_D13 := ABS(rHydDomePress_ChA_bar - rHydDomePress_ChC_bar);

IF bTMR_HP_ValidA AND bTMR_HP_ValidB AND (rTMR_HP_D12 > rTMR_Tol_HydPress_bar) THEN
    rTMR_Hyd_Timer12_ms := MIN(rTMR_Hyd_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Hyd_Timer12_ms := MAX(rTMR_Hyd_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_HP_ValidB AND bTMR_HP_ValidC AND (rTMR_HP_D23 > rTMR_Tol_HydPress_bar) THEN
    rTMR_Hyd_Timer23_ms := MIN(rTMR_Hyd_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Hyd_Timer23_ms := MAX(rTMR_Hyd_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_HP_ValidA AND bTMR_HP_ValidC AND (rTMR_HP_D13 > rTMR_Tol_HydPress_bar) THEN
    rTMR_Hyd_Timer13_ms := MIN(rTMR_Hyd_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_Hyd_Timer13_ms := MAX(rTMR_Hyd_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_HP_Disc12 := (rTMR_Hyd_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_HP_Disc23 := (rTMR_Hyd_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_HP_Disc13 := (rTMR_Hyd_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_HP_ChA_OK := bTMR_HP_ValidA AND NOT (bTMR_HP_Disc12 AND bTMR_HP_Disc13 AND NOT bTMR_HP_Disc23);
bTMR_HP_ChB_OK := bTMR_HP_ValidB AND NOT (bTMR_HP_Disc12 AND bTMR_HP_Disc23 AND NOT bTMR_HP_Disc13);
bTMR_HP_ChC_OK := bTMR_HP_ValidC AND NOT (bTMR_HP_Disc13 AND bTMR_HP_Disc23 AND NOT bTMR_HP_Disc12);

iTMR_HP_OKCount := BOOL_TO_INT(bTMR_HP_ChA_OK) + BOOL_TO_INT(bTMR_HP_ChB_OK) + BOOL_TO_INT(bTMR_HP_ChC_OK);

IF iTMR_HP_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rHydDomePress_ChA_bar >= rHydDomePress_ChB_bar) AND (rHydDomePress_ChA_bar <= rHydDomePress_ChC_bar)) OR ((rHydDomePress_ChA_bar <= rHydDomePress_ChB_bar) AND (rHydDomePress_ChA_bar >= rHydDomePress_ChC_bar)) THEN
        rTMR_HP_RawVoted := rHydDomePress_ChA_bar;
    ELSIF ((rHydDomePress_ChB_bar >= rHydDomePress_ChA_bar) AND (rHydDomePress_ChB_bar <= rHydDomePress_ChC_bar)) OR ((rHydDomePress_ChB_bar <= rHydDomePress_ChA_bar) AND (rHydDomePress_ChB_bar >= rHydDomePress_ChC_bar)) THEN
        rTMR_HP_RawVoted := rHydDomePress_ChB_bar;
    ELSE
        rTMR_HP_RawVoted := rHydDomePress_ChC_bar;
    END_IF;
    iTMR_Mode_HydPress := 3;
    bTMR_Fault_HydPress := FALSE;
ELSIF iTMR_HP_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_HP_ChA_OK AND bTMR_HP_ChB_OK THEN
        rTMR_HP_RawVoted := 0.5 * (rHydDomePress_ChA_bar + rHydDomePress_ChB_bar);
    ELSIF bTMR_HP_ChB_OK AND bTMR_HP_ChC_OK THEN
        rTMR_HP_RawVoted := 0.5 * (rHydDomePress_ChB_bar + rHydDomePress_ChC_bar);
    ELSE
        rTMR_HP_RawVoted := 0.5 * (rHydDomePress_ChA_bar + rHydDomePress_ChC_bar);
    END_IF;
    iTMR_Mode_HydPress := 2;
    bTMR_Fault_HydPress := FALSE;
ELSIF iTMR_HP_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_HP_ChA_OK THEN
        rTMR_HP_RawVoted := rHydDomePress_ChA_bar;
    ELSIF bTMR_HP_ChB_OK THEN
        rTMR_HP_RawVoted := rHydDomePress_ChB_bar;
    ELSE
        rTMR_HP_RawVoted := rHydDomePress_ChC_bar;
    END_IF;
    iTMR_Mode_HydPress := 1;
    bTMR_Fault_HydPress := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_HP_RawVoted := rTMR_HydPrev_bar;
    iTMR_Mode_HydPress := 0;
    bTMR_Fault_HydPress := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.020 [s]) *)
rTMR_HP_AlphaFilt := rDt_s / (0.0200 + rDt_s);
rVoted_HydDomePress_bar := rTMR_HydPrev_bar + rTMR_HP_AlphaFilt * (rTMR_HP_RawVoted - rTMR_HydPrev_bar);
rTMR_HydPrev_bar := rVoted_HydDomePress_bar;

(* --- TRIAD 3: CAVITY A INTERNAL BLADDER PRESSURE [bar] --- *)
bTMR_PA_ValidA := bBladderPressA_ChA_HWOK AND (rBladderPressA_ChA_bar >= -1.00) AND (rBladderPressA_ChA_bar <= 35.00);
bTMR_PA_ValidB := bBladderPressA_ChB_HWOK AND (rBladderPressA_ChB_bar >= -1.00) AND (rBladderPressA_ChB_bar <= 35.00);
bTMR_PA_ValidC := bBladderPressA_ChC_HWOK AND (rBladderPressA_ChC_bar >= -1.00) AND (rBladderPressA_ChC_bar <= 35.00);

(* Pairwise absolute deviation checks against [bar] discrepancy tolerance *)
rTMR_PA_D12 := ABS(rBladderPressA_ChA_bar - rBladderPressA_ChB_bar);
rTMR_PA_D23 := ABS(rBladderPressA_ChB_bar - rBladderPressA_ChC_bar);
rTMR_PA_D13 := ABS(rBladderPressA_ChA_bar - rBladderPressA_ChC_bar);

IF bTMR_PA_ValidA AND bTMR_PA_ValidB AND (rTMR_PA_D12 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PA_Timer12_ms := MIN(rTMR_PA_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PA_Timer12_ms := MAX(rTMR_PA_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_PA_ValidB AND bTMR_PA_ValidC AND (rTMR_PA_D23 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PA_Timer23_ms := MIN(rTMR_PA_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PA_Timer23_ms := MAX(rTMR_PA_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_PA_ValidA AND bTMR_PA_ValidC AND (rTMR_PA_D13 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PA_Timer13_ms := MIN(rTMR_PA_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PA_Timer13_ms := MAX(rTMR_PA_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_PA_Disc12 := (rTMR_PA_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_PA_Disc23 := (rTMR_PA_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_PA_Disc13 := (rTMR_PA_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_PA_ChA_OK := bTMR_PA_ValidA AND NOT (bTMR_PA_Disc12 AND bTMR_PA_Disc13 AND NOT bTMR_PA_Disc23);
bTMR_PA_ChB_OK := bTMR_PA_ValidB AND NOT (bTMR_PA_Disc12 AND bTMR_PA_Disc23 AND NOT bTMR_PA_Disc13);
bTMR_PA_ChC_OK := bTMR_PA_ValidC AND NOT (bTMR_PA_Disc13 AND bTMR_PA_Disc23 AND NOT bTMR_PA_Disc12);

iTMR_PA_OKCount := BOOL_TO_INT(bTMR_PA_ChA_OK) + BOOL_TO_INT(bTMR_PA_ChB_OK) + BOOL_TO_INT(bTMR_PA_ChC_OK);

IF iTMR_PA_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rBladderPressA_ChA_bar >= rBladderPressA_ChB_bar) AND (rBladderPressA_ChA_bar <= rBladderPressA_ChC_bar)) OR ((rBladderPressA_ChA_bar <= rBladderPressA_ChB_bar) AND (rBladderPressA_ChA_bar >= rBladderPressA_ChC_bar)) THEN
        rTMR_PA_RawVoted := rBladderPressA_ChA_bar;
    ELSIF ((rBladderPressA_ChB_bar >= rBladderPressA_ChA_bar) AND (rBladderPressA_ChB_bar <= rBladderPressA_ChC_bar)) OR ((rBladderPressA_ChB_bar <= rBladderPressA_ChA_bar) AND (rBladderPressA_ChB_bar >= rBladderPressA_ChC_bar)) THEN
        rTMR_PA_RawVoted := rBladderPressA_ChB_bar;
    ELSE
        rTMR_PA_RawVoted := rBladderPressA_ChC_bar;
    END_IF;
    iTMR_Mode_BladPressA := 3;
    bTMR_Fault_BladPressA := FALSE;
ELSIF iTMR_PA_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_PA_ChA_OK AND bTMR_PA_ChB_OK THEN
        rTMR_PA_RawVoted := 0.5 * (rBladderPressA_ChA_bar + rBladderPressA_ChB_bar);
    ELSIF bTMR_PA_ChB_OK AND bTMR_PA_ChC_OK THEN
        rTMR_PA_RawVoted := 0.5 * (rBladderPressA_ChB_bar + rBladderPressA_ChC_bar);
    ELSE
        rTMR_PA_RawVoted := 0.5 * (rBladderPressA_ChA_bar + rBladderPressA_ChC_bar);
    END_IF;
    iTMR_Mode_BladPressA := 2;
    bTMR_Fault_BladPressA := FALSE;
ELSIF iTMR_PA_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_PA_ChA_OK THEN
        rTMR_PA_RawVoted := rBladderPressA_ChA_bar;
    ELSIF bTMR_PA_ChB_OK THEN
        rTMR_PA_RawVoted := rBladderPressA_ChB_bar;
    ELSE
        rTMR_PA_RawVoted := rBladderPressA_ChC_bar;
    END_IF;
    iTMR_Mode_BladPressA := 1;
    bTMR_Fault_BladPressA := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_PA_RawVoted := rTMR_PAPrev_bar;
    iTMR_Mode_BladPressA := 0;
    bTMR_Fault_BladPressA := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.030 [s]) *)
rTMR_PA_AlphaFilt := rDt_s / (0.0300 + rDt_s);
rVoted_BladderPressA_bar := rTMR_PAPrev_bar + rTMR_PA_AlphaFilt * (rTMR_PA_RawVoted - rTMR_PAPrev_bar);
rTMR_PAPrev_bar := rVoted_BladderPressA_bar;

(* --- TRIAD 4: CAVITY A INTERNAL BLADDER TEMPERATURE [deg C] --- *)
bTMR_TA_ValidA := bBladderTempA_ChA_HWOK AND (rBladderTempA_ChA_degC >= 0.00) AND (rBladderTempA_ChA_degC <= 260.00);
bTMR_TA_ValidB := bBladderTempA_ChB_HWOK AND (rBladderTempA_ChB_degC >= 0.00) AND (rBladderTempA_ChB_degC <= 260.00);
bTMR_TA_ValidC := bBladderTempA_ChC_HWOK AND (rBladderTempA_ChC_degC >= 0.00) AND (rBladderTempA_ChC_degC <= 260.00);

(* Pairwise absolute deviation checks against [deg C] discrepancy tolerance *)
rTMR_TA_D12 := ABS(rBladderTempA_ChA_degC - rBladderTempA_ChB_degC);
rTMR_TA_D23 := ABS(rBladderTempA_ChB_degC - rBladderTempA_ChC_degC);
rTMR_TA_D13 := ABS(rBladderTempA_ChA_degC - rBladderTempA_ChC_degC);

IF bTMR_TA_ValidA AND bTMR_TA_ValidB AND (rTMR_TA_D12 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TA_Timer12_ms := MIN(rTMR_TA_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TA_Timer12_ms := MAX(rTMR_TA_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_TA_ValidB AND bTMR_TA_ValidC AND (rTMR_TA_D23 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TA_Timer23_ms := MIN(rTMR_TA_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TA_Timer23_ms := MAX(rTMR_TA_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_TA_ValidA AND bTMR_TA_ValidC AND (rTMR_TA_D13 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TA_Timer13_ms := MIN(rTMR_TA_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TA_Timer13_ms := MAX(rTMR_TA_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_TA_Disc12 := (rTMR_TA_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_TA_Disc23 := (rTMR_TA_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_TA_Disc13 := (rTMR_TA_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_TA_ChA_OK := bTMR_TA_ValidA AND NOT (bTMR_TA_Disc12 AND bTMR_TA_Disc13 AND NOT bTMR_TA_Disc23);
bTMR_TA_ChB_OK := bTMR_TA_ValidB AND NOT (bTMR_TA_Disc12 AND bTMR_TA_Disc23 AND NOT bTMR_TA_Disc13);
bTMR_TA_ChC_OK := bTMR_TA_ValidC AND NOT (bTMR_TA_Disc13 AND bTMR_TA_Disc23 AND NOT bTMR_TA_Disc12);

iTMR_TA_OKCount := BOOL_TO_INT(bTMR_TA_ChA_OK) + BOOL_TO_INT(bTMR_TA_ChB_OK) + BOOL_TO_INT(bTMR_TA_ChC_OK);

IF iTMR_TA_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rBladderTempA_ChA_degC >= rBladderTempA_ChB_degC) AND (rBladderTempA_ChA_degC <= rBladderTempA_ChC_degC)) OR ((rBladderTempA_ChA_degC <= rBladderTempA_ChB_degC) AND (rBladderTempA_ChA_degC >= rBladderTempA_ChC_degC)) THEN
        rTMR_TA_RawVoted := rBladderTempA_ChA_degC;
    ELSIF ((rBladderTempA_ChB_degC >= rBladderTempA_ChA_degC) AND (rBladderTempA_ChB_degC <= rBladderTempA_ChC_degC)) OR ((rBladderTempA_ChB_degC <= rBladderTempA_ChA_degC) AND (rBladderTempA_ChB_degC >= rBladderTempA_ChC_degC)) THEN
        rTMR_TA_RawVoted := rBladderTempA_ChB_degC;
    ELSE
        rTMR_TA_RawVoted := rBladderTempA_ChC_degC;
    END_IF;
    iTMR_Mode_BladTempA := 3;
    bTMR_Fault_BladTempA := FALSE;
ELSIF iTMR_TA_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_TA_ChA_OK AND bTMR_TA_ChB_OK THEN
        rTMR_TA_RawVoted := 0.5 * (rBladderTempA_ChA_degC + rBladderTempA_ChB_degC);
    ELSIF bTMR_TA_ChB_OK AND bTMR_TA_ChC_OK THEN
        rTMR_TA_RawVoted := 0.5 * (rBladderTempA_ChB_degC + rBladderTempA_ChC_degC);
    ELSE
        rTMR_TA_RawVoted := 0.5 * (rBladderTempA_ChA_degC + rBladderTempA_ChC_degC);
    END_IF;
    iTMR_Mode_BladTempA := 2;
    bTMR_Fault_BladTempA := FALSE;
ELSIF iTMR_TA_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_TA_ChA_OK THEN
        rTMR_TA_RawVoted := rBladderTempA_ChA_degC;
    ELSIF bTMR_TA_ChB_OK THEN
        rTMR_TA_RawVoted := rBladderTempA_ChB_degC;
    ELSE
        rTMR_TA_RawVoted := rBladderTempA_ChC_degC;
    END_IF;
    iTMR_Mode_BladTempA := 1;
    bTMR_Fault_BladTempA := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_TA_RawVoted := rTMR_TAPrev_degC;
    iTMR_Mode_BladTempA := 0;
    bTMR_Fault_BladTempA := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.050 [s]) *)
rTMR_TA_AlphaFilt := rDt_s / (0.0500 + rDt_s);
rVoted_BladderTempA_degC := rTMR_TAPrev_degC + rTMR_TA_AlphaFilt * (rTMR_TA_RawVoted - rTMR_TAPrev_degC);
rTMR_TAPrev_degC := rVoted_BladderTempA_degC;

(* --- TRIAD 5: CAVITY B INTERNAL BLADDER PRESSURE [bar] --- *)
bTMR_PB_ValidA := bBladderPressB_ChA_HWOK AND (rBladderPressB_ChA_bar >= -1.00) AND (rBladderPressB_ChA_bar <= 35.00);
bTMR_PB_ValidB := bBladderPressB_ChB_HWOK AND (rBladderPressB_ChB_bar >= -1.00) AND (rBladderPressB_ChB_bar <= 35.00);
bTMR_PB_ValidC := bBladderPressB_ChC_HWOK AND (rBladderPressB_ChC_bar >= -1.00) AND (rBladderPressB_ChC_bar <= 35.00);

(* Pairwise absolute deviation checks against [bar] discrepancy tolerance *)
rTMR_PB_D12 := ABS(rBladderPressB_ChA_bar - rBladderPressB_ChB_bar);
rTMR_PB_D23 := ABS(rBladderPressB_ChB_bar - rBladderPressB_ChC_bar);
rTMR_PB_D13 := ABS(rBladderPressB_ChA_bar - rBladderPressB_ChC_bar);

IF bTMR_PB_ValidA AND bTMR_PB_ValidB AND (rTMR_PB_D12 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PB_Timer12_ms := MIN(rTMR_PB_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PB_Timer12_ms := MAX(rTMR_PB_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_PB_ValidB AND bTMR_PB_ValidC AND (rTMR_PB_D23 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PB_Timer23_ms := MIN(rTMR_PB_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PB_Timer23_ms := MAX(rTMR_PB_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_PB_ValidA AND bTMR_PB_ValidC AND (rTMR_PB_D13 > rTMR_Tol_BladPress_bar) THEN
    rTMR_PB_Timer13_ms := MIN(rTMR_PB_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_PB_Timer13_ms := MAX(rTMR_PB_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_PB_Disc12 := (rTMR_PB_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_PB_Disc23 := (rTMR_PB_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_PB_Disc13 := (rTMR_PB_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_PB_ChA_OK := bTMR_PB_ValidA AND NOT (bTMR_PB_Disc12 AND bTMR_PB_Disc13 AND NOT bTMR_PB_Disc23);
bTMR_PB_ChB_OK := bTMR_PB_ValidB AND NOT (bTMR_PB_Disc12 AND bTMR_PB_Disc23 AND NOT bTMR_PB_Disc13);
bTMR_PB_ChC_OK := bTMR_PB_ValidC AND NOT (bTMR_PB_Disc13 AND bTMR_PB_Disc23 AND NOT bTMR_PB_Disc12);

iTMR_PB_OKCount := BOOL_TO_INT(bTMR_PB_ChA_OK) + BOOL_TO_INT(bTMR_PB_ChB_OK) + BOOL_TO_INT(bTMR_PB_ChC_OK);

IF iTMR_PB_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rBladderPressB_ChA_bar >= rBladderPressB_ChB_bar) AND (rBladderPressB_ChA_bar <= rBladderPressB_ChC_bar)) OR ((rBladderPressB_ChA_bar <= rBladderPressB_ChB_bar) AND (rBladderPressB_ChA_bar >= rBladderPressB_ChC_bar)) THEN
        rTMR_PB_RawVoted := rBladderPressB_ChA_bar;
    ELSIF ((rBladderPressB_ChB_bar >= rBladderPressB_ChA_bar) AND (rBladderPressB_ChB_bar <= rBladderPressB_ChC_bar)) OR ((rBladderPressB_ChB_bar <= rBladderPressB_ChA_bar) AND (rBladderPressB_ChB_bar >= rBladderPressB_ChC_bar)) THEN
        rTMR_PB_RawVoted := rBladderPressB_ChB_bar;
    ELSE
        rTMR_PB_RawVoted := rBladderPressB_ChC_bar;
    END_IF;
    iTMR_Mode_BladPressB := 3;
    bTMR_Fault_BladPressB := FALSE;
ELSIF iTMR_PB_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_PB_ChA_OK AND bTMR_PB_ChB_OK THEN
        rTMR_PB_RawVoted := 0.5 * (rBladderPressB_ChA_bar + rBladderPressB_ChB_bar);
    ELSIF bTMR_PB_ChB_OK AND bTMR_PB_ChC_OK THEN
        rTMR_PB_RawVoted := 0.5 * (rBladderPressB_ChB_bar + rBladderPressB_ChC_bar);
    ELSE
        rTMR_PB_RawVoted := 0.5 * (rBladderPressB_ChA_bar + rBladderPressB_ChC_bar);
    END_IF;
    iTMR_Mode_BladPressB := 2;
    bTMR_Fault_BladPressB := FALSE;
ELSIF iTMR_PB_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_PB_ChA_OK THEN
        rTMR_PB_RawVoted := rBladderPressB_ChA_bar;
    ELSIF bTMR_PB_ChB_OK THEN
        rTMR_PB_RawVoted := rBladderPressB_ChB_bar;
    ELSE
        rTMR_PB_RawVoted := rBladderPressB_ChC_bar;
    END_IF;
    iTMR_Mode_BladPressB := 1;
    bTMR_Fault_BladPressB := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_PB_RawVoted := rTMR_PBPrev_bar;
    iTMR_Mode_BladPressB := 0;
    bTMR_Fault_BladPressB := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.030 [s]) *)
rTMR_PB_AlphaFilt := rDt_s / (0.0300 + rDt_s);
rVoted_BladderPressB_bar := rTMR_PBPrev_bar + rTMR_PB_AlphaFilt * (rTMR_PB_RawVoted - rTMR_PBPrev_bar);
rTMR_PBPrev_bar := rVoted_BladderPressB_bar;

(* --- TRIAD 6: CAVITY B INTERNAL BLADDER TEMPERATURE [deg C] --- *)
bTMR_TB_ValidA := bBladderTempB_ChA_HWOK AND (rBladderTempB_ChA_degC >= 0.00) AND (rBladderTempB_ChA_degC <= 260.00);
bTMR_TB_ValidB := bBladderTempB_ChB_HWOK AND (rBladderTempB_ChB_degC >= 0.00) AND (rBladderTempB_ChB_degC <= 260.00);
bTMR_TB_ValidC := bBladderTempB_ChC_HWOK AND (rBladderTempB_ChC_degC >= 0.00) AND (rBladderTempB_ChC_degC <= 260.00);

(* Pairwise absolute deviation checks against [deg C] discrepancy tolerance *)
rTMR_TB_D12 := ABS(rBladderTempB_ChA_degC - rBladderTempB_ChB_degC);
rTMR_TB_D23 := ABS(rBladderTempB_ChB_degC - rBladderTempB_ChC_degC);
rTMR_TB_D13 := ABS(rBladderTempB_ChA_degC - rBladderTempB_ChC_degC);

IF bTMR_TB_ValidA AND bTMR_TB_ValidB AND (rTMR_TB_D12 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TB_Timer12_ms := MIN(rTMR_TB_Timer12_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TB_Timer12_ms := MAX(rTMR_TB_Timer12_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_TB_ValidB AND bTMR_TB_ValidC AND (rTMR_TB_D23 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TB_Timer23_ms := MIN(rTMR_TB_Timer23_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TB_Timer23_ms := MAX(rTMR_TB_Timer23_ms - rScanTime_ms * 2.0, 0.0);
END_IF;
IF bTMR_TB_ValidA AND bTMR_TB_ValidC AND (rTMR_TB_D13 > rTMR_Tol_BladTemp_degC) THEN
    rTMR_TB_Timer13_ms := MIN(rTMR_TB_Timer13_ms + rScanTime_ms, 5000.0);
ELSE
    rTMR_TB_Timer13_ms := MAX(rTMR_TB_Timer13_ms - rScanTime_ms * 2.0, 0.0);
END_IF;

bTMR_TB_Disc12 := (rTMR_TB_Timer12_ms >= rTMR_DiscrepTime_ms);
bTMR_TB_Disc23 := (rTMR_TB_Timer23_ms >= rTMR_DiscrepTime_ms);
bTMR_TB_Disc13 := (rTMR_TB_Timer13_ms >= rTMR_DiscrepTime_ms);

(* Isolate single drifting channel when two pairwise discrepancy timers trip *)
bTMR_TB_ChA_OK := bTMR_TB_ValidA AND NOT (bTMR_TB_Disc12 AND bTMR_TB_Disc13 AND NOT bTMR_TB_Disc23);
bTMR_TB_ChB_OK := bTMR_TB_ValidB AND NOT (bTMR_TB_Disc12 AND bTMR_TB_Disc23 AND NOT bTMR_TB_Disc13);
bTMR_TB_ChC_OK := bTMR_TB_ValidC AND NOT (bTMR_TB_Disc13 AND bTMR_TB_Disc23 AND NOT bTMR_TB_Disc12);

iTMR_TB_OKCount := BOOL_TO_INT(bTMR_TB_ChA_OK) + BOOL_TO_INT(bTMR_TB_ChB_OK) + BOOL_TO_INT(bTMR_TB_ChC_OK);

IF iTMR_TB_OKCount = 3 THEN
    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)
    IF ((rBladderTempB_ChA_degC >= rBladderTempB_ChB_degC) AND (rBladderTempB_ChA_degC <= rBladderTempB_ChC_degC)) OR ((rBladderTempB_ChA_degC <= rBladderTempB_ChB_degC) AND (rBladderTempB_ChA_degC >= rBladderTempB_ChC_degC)) THEN
        rTMR_TB_RawVoted := rBladderTempB_ChA_degC;
    ELSIF ((rBladderTempB_ChB_degC >= rBladderTempB_ChA_degC) AND (rBladderTempB_ChB_degC <= rBladderTempB_ChC_degC)) OR ((rBladderTempB_ChB_degC <= rBladderTempB_ChA_degC) AND (rBladderTempB_ChB_degC >= rBladderTempB_ChC_degC)) THEN
        rTMR_TB_RawVoted := rBladderTempB_ChB_degC;
    ELSE
        rTMR_TB_RawVoted := rBladderTempB_ChC_degC;
    END_IF;
    iTMR_Mode_BladTempB := 3;
    bTMR_Fault_BladTempB := FALSE;
ELSIF iTMR_TB_OKCount = 2 THEN
    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)
    IF bTMR_TB_ChA_OK AND bTMR_TB_ChB_OK THEN
        rTMR_TB_RawVoted := 0.5 * (rBladderTempB_ChA_degC + rBladderTempB_ChB_degC);
    ELSIF bTMR_TB_ChB_OK AND bTMR_TB_ChC_OK THEN
        rTMR_TB_RawVoted := 0.5 * (rBladderTempB_ChB_degC + rBladderTempB_ChC_degC);
    ELSE
        rTMR_TB_RawVoted := 0.5 * (rBladderTempB_ChA_degC + rBladderTempB_ChC_degC);
    END_IF;
    iTMR_Mode_BladTempB := 2;
    bTMR_Fault_BladTempB := FALSE;
ELSIF iTMR_TB_OKCount = 1 THEN
    (* Critical 1oo1 Last-Good Channel Hold *)
    IF bTMR_TB_ChA_OK THEN
        rTMR_TB_RawVoted := rBladderTempB_ChA_degC;
    ELSIF bTMR_TB_ChB_OK THEN
        rTMR_TB_RawVoted := rBladderTempB_ChB_degC;
    ELSE
        rTMR_TB_RawVoted := rBladderTempB_ChC_degC;
    END_IF;
    iTMR_Mode_BladTempB := 1;
    bTMR_Fault_BladTempB := FALSE;
ELSE
    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)
    rTMR_TB_RawVoted := rTMR_TBPrev_degC;
    iTMR_Mode_BladTempB := 0;
    bTMR_Fault_BladTempB := TRUE;
END_IF;

(* Bumpless first-order transition filter (tau = 0.050 [s]) *)
rTMR_TB_AlphaFilt := rDt_s / (0.0500 + rDt_s);
rVoted_BladderTempB_degC := rTMR_TBPrev_degC + rTMR_TB_AlphaFilt * (rTMR_TB_RawVoted - rTMR_TBPrev_degC);
rTMR_TBPrev_degC := rVoted_BladderTempB_degC;

(* Compute aggregate 18-channel TMR diagnostic health index [%] *)
rTMR_HealthScore_pct := (INT_TO_REAL(iTMR_CF_OKCount + iTMR_HP_OKCount + iTMR_PA_OKCount
    + iTMR_TA_OKCount + iTMR_PB_OKCount + iTMR_TB_OKCount) / 18.0) * 100.0;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION          *)
(*          AND NON-ISOTHERMAL ARRHENIUS-ISAYEV VULCANIZATION OBSERVER          *)
(* ============================================================================ *)

(* --- 2.1 Assemble Measurement Vector y_meas[1..6] & Normalized Inputs u[1..6] --- *)
rPlatenAvg_degC := (rTemp_TopPlatenA_degC + rTemp_BotPlatenA_degC + rTemp_TreadRingA_degC
    + rTemp_TopPlatenB_degC + rTemp_BotPlatenB_degC + rTemp_TreadRingB_degC) / 6.0;

y_meas[1] := rVoted_ClampForce_kN * 0.001;     (* Scaled MN for numerical conditioning [MN] *)
y_meas[2] := rVoted_BladderPressA_bar;         (* Cavity A internal pressure [bar] *)
y_meas[3] := rVoted_BladderTempA_degC;         (* Cavity A internal temperature [deg C] *)
y_meas[4] := rVoted_BladderPressB_bar;         (* Cavity B internal pressure [bar] *)
y_meas[5] := rVoted_BladderTempB_degC;         (* Cavity B internal temperature [deg C] *)
y_meas[6] := rPlatenAvg_degC;                  (* Mean 6-zone platen/tread temperature [deg C] *)

u_vec[1] := rCmd_MainClampValve_pct;
u_vec[2] := MAX(rCmd_ShapeSteamValveA_pct, MAX(rCmd_CureSteamValveA_pct, rCmd_N2CureValveA_pct));
u_vec[3] := MAX(rCmd_ExhaustValveA_pct, rCmd_CondensateDrainA_pct);
u_vec[4] := MAX(rCmd_ShapeSteamValveB_pct, MAX(rCmd_CureSteamValveB_pct, rCmd_N2CureValveB_pct));
u_vec[5] := MAX(rCmd_ExhaustValveB_pct, rCmd_CondensateDrainB_pct);
u_vec[6] := (rCmd_TopPlatenA_Heat_pct + rCmd_BotPlatenA_Heat_pct + rCmd_TreadRingA_Heat_pct
    + rCmd_TopPlatenB_Heat_pct + rCmd_BotPlatenB_Heat_pct + rCmd_TreadRingB_Heat_pct) / 6.0;

(* --- 2.2 Explicit Unrolled 8x8 State Prediction: x_pred = A*x_hat + B*u_vec --- *)
x_pred[1] :=
      (A_mat[1,1] * x_hat[1] + A_mat[1,2] * x_hat[2] + A_mat[1,3] * x_hat[3] + A_mat[1,4] * x_hat[4] + A_mat[1,5] * x_hat[5] + A_mat[1,6] * x_hat[6] + A_mat[1,7] * x_hat[7] + A_mat[1,8] * x_hat[8])
    + (B_mat[1,1] * u_vec[1] + B_mat[1,2] * u_vec[2] + B_mat[1,3] * u_vec[3] + B_mat[1,4] * u_vec[4] + B_mat[1,5] * u_vec[5] + B_mat[1,6] * u_vec[6]);
x_pred[2] :=
      (A_mat[2,1] * x_hat[1] + A_mat[2,2] * x_hat[2] + A_mat[2,3] * x_hat[3] + A_mat[2,4] * x_hat[4] + A_mat[2,5] * x_hat[5] + A_mat[2,6] * x_hat[6] + A_mat[2,7] * x_hat[7] + A_mat[2,8] * x_hat[8])
    + (B_mat[2,1] * u_vec[1] + B_mat[2,2] * u_vec[2] + B_mat[2,3] * u_vec[3] + B_mat[2,4] * u_vec[4] + B_mat[2,5] * u_vec[5] + B_mat[2,6] * u_vec[6]);
x_pred[3] :=
      (A_mat[3,1] * x_hat[1] + A_mat[3,2] * x_hat[2] + A_mat[3,3] * x_hat[3] + A_mat[3,4] * x_hat[4] + A_mat[3,5] * x_hat[5] + A_mat[3,6] * x_hat[6] + A_mat[3,7] * x_hat[7] + A_mat[3,8] * x_hat[8])
    + (B_mat[3,1] * u_vec[1] + B_mat[3,2] * u_vec[2] + B_mat[3,3] * u_vec[3] + B_mat[3,4] * u_vec[4] + B_mat[3,5] * u_vec[5] + B_mat[3,6] * u_vec[6]);
x_pred[4] :=
      (A_mat[4,1] * x_hat[1] + A_mat[4,2] * x_hat[2] + A_mat[4,3] * x_hat[3] + A_mat[4,4] * x_hat[4] + A_mat[4,5] * x_hat[5] + A_mat[4,6] * x_hat[6] + A_mat[4,7] * x_hat[7] + A_mat[4,8] * x_hat[8])
    + (B_mat[4,1] * u_vec[1] + B_mat[4,2] * u_vec[2] + B_mat[4,3] * u_vec[3] + B_mat[4,4] * u_vec[4] + B_mat[4,5] * u_vec[5] + B_mat[4,6] * u_vec[6]);
x_pred[5] :=
      (A_mat[5,1] * x_hat[1] + A_mat[5,2] * x_hat[2] + A_mat[5,3] * x_hat[3] + A_mat[5,4] * x_hat[4] + A_mat[5,5] * x_hat[5] + A_mat[5,6] * x_hat[6] + A_mat[5,7] * x_hat[7] + A_mat[5,8] * x_hat[8])
    + (B_mat[5,1] * u_vec[1] + B_mat[5,2] * u_vec[2] + B_mat[5,3] * u_vec[3] + B_mat[5,4] * u_vec[4] + B_mat[5,5] * u_vec[5] + B_mat[5,6] * u_vec[6]);
x_pred[6] :=
      (A_mat[6,1] * x_hat[1] + A_mat[6,2] * x_hat[2] + A_mat[6,3] * x_hat[3] + A_mat[6,4] * x_hat[4] + A_mat[6,5] * x_hat[5] + A_mat[6,6] * x_hat[6] + A_mat[6,7] * x_hat[7] + A_mat[6,8] * x_hat[8])
    + (B_mat[6,1] * u_vec[1] + B_mat[6,2] * u_vec[2] + B_mat[6,3] * u_vec[3] + B_mat[6,4] * u_vec[4] + B_mat[6,5] * u_vec[5] + B_mat[6,6] * u_vec[6]);
x_pred[7] :=
      (A_mat[7,1] * x_hat[1] + A_mat[7,2] * x_hat[2] + A_mat[7,3] * x_hat[3] + A_mat[7,4] * x_hat[4] + A_mat[7,5] * x_hat[5] + A_mat[7,6] * x_hat[6] + A_mat[7,7] * x_hat[7] + A_mat[7,8] * x_hat[8])
    + (B_mat[7,1] * u_vec[1] + B_mat[7,2] * u_vec[2] + B_mat[7,3] * u_vec[3] + B_mat[7,4] * u_vec[4] + B_mat[7,5] * u_vec[5] + B_mat[7,6] * u_vec[6]);
x_pred[8] :=
      (A_mat[8,1] * x_hat[1] + A_mat[8,2] * x_hat[2] + A_mat[8,3] * x_hat[3] + A_mat[8,4] * x_hat[4] + A_mat[8,5] * x_hat[5] + A_mat[8,6] * x_hat[6] + A_mat[8,7] * x_hat[7] + A_mat[8,8] * x_hat[8])
    + (B_mat[8,1] * u_vec[1] + B_mat[8,2] * u_vec[2] + B_mat[8,3] * u_vec[3] + B_mat[8,4] * u_vec[4] + B_mat[8,5] * u_vec[5] + B_mat[8,6] * u_vec[6]);

(* --- 2.3 Explicit Unrolled 6x8 Output Prediction: y_hat = C*x_hat + D*u_vec --- *)
y_hat[1] :=
      (C_mat[1,1] * x_hat[1] + C_mat[1,2] * x_hat[2] + C_mat[1,3] * x_hat[3] + C_mat[1,4] * x_hat[4] + C_mat[1,5] * x_hat[5] + C_mat[1,6] * x_hat[6] + C_mat[1,7] * x_hat[7] + C_mat[1,8] * x_hat[8])
    + (D_mat[1,1] * u_vec[1] + D_mat[1,2] * u_vec[2] + D_mat[1,3] * u_vec[3] + D_mat[1,4] * u_vec[4] + D_mat[1,5] * u_vec[5] + D_mat[1,6] * u_vec[6]);
y_hat[2] :=
      (C_mat[2,1] * x_hat[1] + C_mat[2,2] * x_hat[2] + C_mat[2,3] * x_hat[3] + C_mat[2,4] * x_hat[4] + C_mat[2,5] * x_hat[5] + C_mat[2,6] * x_hat[6] + C_mat[2,7] * x_hat[7] + C_mat[2,8] * x_hat[8])
    + (D_mat[2,1] * u_vec[1] + D_mat[2,2] * u_vec[2] + D_mat[2,3] * u_vec[3] + D_mat[2,4] * u_vec[4] + D_mat[2,5] * u_vec[5] + D_mat[2,6] * u_vec[6]);
y_hat[3] :=
      (C_mat[3,1] * x_hat[1] + C_mat[3,2] * x_hat[2] + C_mat[3,3] * x_hat[3] + C_mat[3,4] * x_hat[4] + C_mat[3,5] * x_hat[5] + C_mat[3,6] * x_hat[6] + C_mat[3,7] * x_hat[7] + C_mat[3,8] * x_hat[8])
    + (D_mat[3,1] * u_vec[1] + D_mat[3,2] * u_vec[2] + D_mat[3,3] * u_vec[3] + D_mat[3,4] * u_vec[4] + D_mat[3,5] * u_vec[5] + D_mat[3,6] * u_vec[6]);
y_hat[4] :=
      (C_mat[4,1] * x_hat[1] + C_mat[4,2] * x_hat[2] + C_mat[4,3] * x_hat[3] + C_mat[4,4] * x_hat[4] + C_mat[4,5] * x_hat[5] + C_mat[4,6] * x_hat[6] + C_mat[4,7] * x_hat[7] + C_mat[4,8] * x_hat[8])
    + (D_mat[4,1] * u_vec[1] + D_mat[4,2] * u_vec[2] + D_mat[4,3] * u_vec[3] + D_mat[4,4] * u_vec[4] + D_mat[4,5] * u_vec[5] + D_mat[4,6] * u_vec[6]);
y_hat[5] :=
      (C_mat[5,1] * x_hat[1] + C_mat[5,2] * x_hat[2] + C_mat[5,3] * x_hat[3] + C_mat[5,4] * x_hat[4] + C_mat[5,5] * x_hat[5] + C_mat[5,6] * x_hat[6] + C_mat[5,7] * x_hat[7] + C_mat[5,8] * x_hat[8])
    + (D_mat[5,1] * u_vec[1] + D_mat[5,2] * u_vec[2] + D_mat[5,3] * u_vec[3] + D_mat[5,4] * u_vec[4] + D_mat[5,5] * u_vec[5] + D_mat[5,6] * u_vec[6]);
y_hat[6] :=
      (C_mat[6,1] * x_hat[1] + C_mat[6,2] * x_hat[2] + C_mat[6,3] * x_hat[3] + C_mat[6,4] * x_hat[4] + C_mat[6,5] * x_hat[5] + C_mat[6,6] * x_hat[6] + C_mat[6,7] * x_hat[7] + C_mat[6,8] * x_hat[8])
    + (D_mat[6,1] * u_vec[1] + D_mat[6,2] * u_vec[2] + D_mat[6,3] * u_vec[3] + D_mat[6,4] * u_vec[4] + D_mat[6,5] * u_vec[5] + D_mat[6,6] * u_vec[6]);

(* --- 2.4 Innovation Vector: y_innov[k] = y_meas[k] - y_hat[k] --- *)
y_innov[1] := y_meas[1] - y_hat[1];
y_innov[2] := y_meas[2] - y_hat[2];
y_innov[3] := y_meas[3] - y_hat[3];
y_innov[4] := y_meas[4] - y_hat[4];
y_innov[5] := y_meas[5] - y_hat[5];
y_innov[6] := y_meas[6] - y_hat[6];

(* --- 2.5 Explicit Unrolled Luenberger/Kalman State Update: x_hat = x_pred + L*y_innov --- *)
x_hat[1] := x_pred[1] + (L_obs[1,1] * y_innov[1] + L_obs[1,2] * y_innov[2] + L_obs[1,3] * y_innov[3] + L_obs[1,4] * y_innov[4] + L_obs[1,5] * y_innov[5] + L_obs[1,6] * y_innov[6]);
x_hat[2] := x_pred[2] + (L_obs[2,1] * y_innov[1] + L_obs[2,2] * y_innov[2] + L_obs[2,3] * y_innov[3] + L_obs[2,4] * y_innov[4] + L_obs[2,5] * y_innov[5] + L_obs[2,6] * y_innov[6]);
x_hat[3] := x_pred[3] + (L_obs[3,1] * y_innov[1] + L_obs[3,2] * y_innov[2] + L_obs[3,3] * y_innov[3] + L_obs[3,4] * y_innov[4] + L_obs[3,5] * y_innov[5] + L_obs[3,6] * y_innov[6]);
x_hat[4] := x_pred[4] + (L_obs[4,1] * y_innov[1] + L_obs[4,2] * y_innov[2] + L_obs[4,3] * y_innov[3] + L_obs[4,4] * y_innov[4] + L_obs[4,5] * y_innov[5] + L_obs[4,6] * y_innov[6]);
x_hat[5] := x_pred[5] + (L_obs[5,1] * y_innov[1] + L_obs[5,2] * y_innov[2] + L_obs[5,3] * y_innov[3] + L_obs[5,4] * y_innov[4] + L_obs[5,5] * y_innov[5] + L_obs[5,6] * y_innov[6]);
x_hat[6] := x_pred[6] + (L_obs[6,1] * y_innov[1] + L_obs[6,2] * y_innov[2] + L_obs[6,3] * y_innov[3] + L_obs[6,4] * y_innov[4] + L_obs[6,5] * y_innov[5] + L_obs[6,6] * y_innov[6]);
x_hat[7] := x_pred[7] + (L_obs[7,1] * y_innov[1] + L_obs[7,2] * y_innov[2] + L_obs[7,3] * y_innov[3] + L_obs[7,4] * y_innov[4] + L_obs[7,5] * y_innov[5] + L_obs[7,6] * y_innov[6]);
x_hat[8] := x_pred[8] + (L_obs[8,1] * y_innov[1] + L_obs[8,2] * y_innov[2] + L_obs[8,3] * y_innov[3] + L_obs[8,4] * y_innov[4] + L_obs[8,5] * y_innov[5] + L_obs[8,6] * y_innov[6]);

(* Enforce physical state bounds on estimated state vector x_hat[1..8] *)
x_hat[1] := LIMIT(0.0, x_hat[1], 15.0);
x_hat[2] := LIMIT(-1.0, x_hat[2], 35.0);
x_hat[3] := LIMIT(15.0, x_hat[3], 250.0);
x_hat[4] := LIMIT(15.0, x_hat[4], 240.0);
x_hat[5] := LIMIT(-1.0, x_hat[5], 35.0);
x_hat[6] := LIMIT(15.0, x_hat[6], 250.0);
x_hat[7] := LIMIT(15.0, x_hat[7], 240.0);
x_hat[8] := LIMIT(15.0, x_hat[8], 240.0);

rObs_TireCrownCoreTempA_degC := x_hat[4];
rObs_TireCrownCoreTempB_degC := x_hat[7];

(* --- 2.6 Saturated Steam Antoine Correlation & Condensate Heat-Transfer Derating --- *)
(* T_sat(P_abs) = B / (A - ln(P_mmHg)) - C; approximated around 1..25 [bar] *)
IF rVoted_BladderPressA_bar > -0.80 THEN
    rCavityA_SatSteamTemp_degC := (1730.63 / (8.07131 - (LN(MAX(rVoted_BladderPressA_bar + 1.01325, 0.15) * 750.062) / 2.302585))) - 233.426;
ELSE
    rCavityA_SatSteamTemp_degC := 60.0;
END_IF;
IF rVoted_BladderPressB_bar > -0.80 THEN
    rCavityB_SatSteamTemp_degC := (1730.63 / (8.07131 - (LN(MAX(rVoted_BladderPressB_bar + 1.01325, 0.15) * 750.062) / 2.302585))) - 233.426;
ELSE
    rCavityB_SatSteamTemp_degC := 60.0;
END_IF;
rCavityA_Superheat_degC := rVoted_BladderTempA_degC - rCavityA_SatSteamTemp_degC;
rCavityB_Superheat_degC := rVoted_BladderTempB_degC - rCavityB_SatSteamTemp_degC;

(* Condensate accumulation in bottom of bladder reduces internal heat-transfer coefficient *)
rCondThermalPenaltyA := LIMIT(0.45, 1.0 - MAX(rCondensateLevelA_mm - 20.0, 0.0) * 0.008, 1.0);
rCondThermalPenaltyB := LIMIT(0.45, 1.0 - MAX(rCondensateLevelB_mm - 20.0, 0.0) * 0.008, 1.0);

(* --- 2.7 16-Node Non-Isothermal Arrhenius-Isayev-Kamal Cure Kinetics --- *)
(* Active integration when tire is clamped inside heated mold (SubSteps 3..14) *)
IF (iPackML_State = 6) AND (iCure_SubStep >= 3) AND (iCure_SubStep <= 14) THEN
    (* === CAVITY A: 8 TIRE CROSS-SECTION NODES === *)
    (* Cavity A Node 1: Tread Crown Center *)
    rHeatFlux_Node_W := 0.4800 * (rTemp_TreadRingA_degC - rNodeTempA_degC[1])
        + (0.1800 * rCondThermalPenaltyA) * (rNodeTempA_degC[4] - rNodeTempA_degC[1])
        + 0.3400 * ((rNodeTempA_degC[2] - rNodeTempA_degC[1]) + (rNodeTempA_degC[3] - rNodeTempA_degC[1]));
    rNodeTempA_degC[1] := LIMIT(15.0, rNodeTempA_degC[1] + rHeatFlux_Node_W * 0.085000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[1] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[1] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[1] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[1] < 1.0 THEN
        rNodeInductA_frac[1] := MIN(rNodeInductA_frac[1] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[1] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[1] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[1] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[1], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[1], 0.0), 1.45);
        rNodeAlphaA[1] := LIMIT(0.0, rNodeAlphaA[1] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[1] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[1] - 150.0) / 10.0);
        rNodeECUA[1] := rNodeECUA[1] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 2: Tread Shoulder *)
    rHeatFlux_Node_W := 0.5200 * (rTemp_TreadRingA_degC - rNodeTempA_degC[2])
        + (0.2000 * rCondThermalPenaltyA) * (rNodeTempA_degC[3] - rNodeTempA_degC[2])
        + 0.2800 * ((rNodeTempA_degC[1] - rNodeTempA_degC[2]) + (rNodeTempA_degC[5] - rNodeTempA_degC[2]));
    rNodeTempA_degC[2] := LIMIT(15.0, rNodeTempA_degC[2] + rHeatFlux_Node_W * 0.092000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[2] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[2] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[2] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[2] < 1.0 THEN
        rNodeInductA_frac[2] := MIN(rNodeInductA_frac[2] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[2] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[2] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[2] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[2], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[2], 0.0), 1.45);
        rNodeAlphaA[2] := LIMIT(0.0, rNodeAlphaA[2] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[2] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[2] - 150.0) / 10.0);
        rNodeECUA[2] := rNodeECUA[2] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 3: Steel Belt Edge (Critical Slow-Cure Node) *)
    rHeatFlux_Node_W := 0.3200 * (rTemp_TreadRingA_degC - rNodeTempA_degC[3])
        + (0.2400 * rCondThermalPenaltyA) * (rNodeTempA_degC[4] - rNodeTempA_degC[3])
        + 0.3000 * ((rNodeTempA_degC[1] - rNodeTempA_degC[3]) + (rNodeTempA_degC[2] - rNodeTempA_degC[3]));
    rNodeTempA_degC[3] := LIMIT(15.0, rNodeTempA_degC[3] + rHeatFlux_Node_W * 0.072000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[3] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[3] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[3] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[3] < 1.0 THEN
        rNodeInductA_frac[3] := MIN(rNodeInductA_frac[3] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[3] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[3] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[3] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[3], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[3], 0.0), 1.45);
        rNodeAlphaA[3] := LIMIT(0.0, rNodeAlphaA[3] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[3] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[3] - 150.0) / 10.0);
        rNodeECUA[3] := rNodeECUA[3] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 4: Halobutyl Inner Liner *)
    rHeatFlux_Node_W := 0.1200 * (rTemp_BotPlatenA_degC - rNodeTempA_degC[4])
        + (0.6500 * rCondThermalPenaltyA) * (rNodeTempA_degC[8] - rNodeTempA_degC[4])
        + 0.2300 * ((rNodeTempA_degC[3] - rNodeTempA_degC[4]) + (rNodeTempA_degC[6] - rNodeTempA_degC[4]));
    rNodeTempA_degC[4] := LIMIT(15.0, rNodeTempA_degC[4] + rHeatFlux_Node_W * 0.115000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[4] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[4] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[4] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[4] < 1.0 THEN
        rNodeInductA_frac[4] := MIN(rNodeInductA_frac[4] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[4] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[4] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[4] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[4], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[4], 0.0), 1.45);
        rNodeAlphaA[4] := LIMIT(0.0, rNodeAlphaA[4] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[4] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[4] - 150.0) / 10.0);
        rNodeECUA[4] := rNodeECUA[4] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 5: Upper Sidewall *)
    rHeatFlux_Node_W := 0.5800 * (rTemp_TopPlatenA_degC - rNodeTempA_degC[5])
        + (0.2400 * rCondThermalPenaltyA) * (rNodeTempA_degC[8] - rNodeTempA_degC[5])
        + 0.1800 * ((rNodeTempA_degC[2] - rNodeTempA_degC[5]) + (rNodeTempA_degC[6] - rNodeTempA_degC[5]));
    rNodeTempA_degC[5] := LIMIT(15.0, rNodeTempA_degC[5] + rHeatFlux_Node_W * 0.128000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[5] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[5] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[5] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[5] < 1.0 THEN
        rNodeInductA_frac[5] := MIN(rNodeInductA_frac[5] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[5] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[5] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[5] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[5], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[5], 0.0), 1.45);
        rNodeAlphaA[5] := LIMIT(0.0, rNodeAlphaA[5] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[5] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[5] - 150.0) / 10.0);
        rNodeECUA[5] := rNodeECUA[5] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 6: Lower Sidewall *)
    rHeatFlux_Node_W := 0.5800 * (rTemp_BotPlatenA_degC - rNodeTempA_degC[6])
        + (0.2400 * rCondThermalPenaltyA) * (rNodeTempA_degC[8] - rNodeTempA_degC[6])
        + 0.1800 * ((rNodeTempA_degC[4] - rNodeTempA_degC[6]) + (rNodeTempA_degC[7] - rNodeTempA_degC[6]));
    rNodeTempA_degC[6] := LIMIT(15.0, rNodeTempA_degC[6] + rHeatFlux_Node_W * 0.128000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[6] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[6] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[6] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[6] < 1.0 THEN
        rNodeInductA_frac[6] := MIN(rNodeInductA_frac[6] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[6] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[6] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[6] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[6], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[6], 0.0), 1.45);
        rNodeAlphaA[6] := LIMIT(0.0, rNodeAlphaA[6] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[6] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[6] - 150.0) / 10.0);
        rNodeECUA[6] := rNodeECUA[6] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 7: Hard Bead Apex (Thick Mass) *)
    rHeatFlux_Node_W := 0.4200 * (rTemp_BotPlatenA_degC - rNodeTempA_degC[7])
        + (0.2800 * rCondThermalPenaltyA) * (rNodeTempA_degC[8] - rNodeTempA_degC[7])
        + 0.2200 * ((rNodeTempA_degC[6] - rNodeTempA_degC[7]) + (rNodeTempA_degC[4] - rNodeTempA_degC[7]));
    rNodeTempA_degC[7] := LIMIT(15.0, rNodeTempA_degC[7] + rHeatFlux_Node_W * 0.068000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[7] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[7] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[7] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[7] < 1.0 THEN
        rNodeInductA_frac[7] := MIN(rNodeInductA_frac[7] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[7] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[7] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[7] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[7], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[7], 0.0), 1.45);
        rNodeAlphaA[7] := LIMIT(0.0, rNodeAlphaA[7] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[7] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[7] - 150.0) / 10.0);
        rNodeECUA[7] := rNodeECUA[7] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity A Node 8: Butyl Bladder Inner Wall *)
    rHeatFlux_Node_W := 0.0800 * (rTemp_BotPlatenA_degC - rNodeTempA_degC[8])
        + (0.8500 * rCondThermalPenaltyA) * (rVoted_BladderTempA_degC - rNodeTempA_degC[8])
        + 0.1200 * ((rNodeTempA_degC[4] - rNodeTempA_degC[8]) + (rNodeTempA_degC[6] - rNodeTempA_degC[8]));
    rNodeTempA_degC[8] := LIMIT(15.0, rNodeTempA_degC[8] + rHeatFlux_Node_W * 0.210000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempA_degC[8] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[8] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[8] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductA_frac[8] < 1.0 THEN
        rNodeInductA_frac[8] := MIN(rNodeInductA_frac[8] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductA_frac[8] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[8] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[8] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaA[8], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaA[8], 0.0), 1.45);
        rNodeAlphaA[8] := LIMIT(0.0, rNodeAlphaA[8] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempA_degC[8] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempA_degC[8] - 150.0) / 10.0);
        rNodeECUA[8] := rNodeECUA[8] + rQ10_Factor * rDt_min;
    END_IF;

    (* === CAVITY B: 8 TIRE CROSS-SECTION NODES === *)
    (* Cavity B Node 1: Tread Crown Center *)
    rHeatFlux_Node_W := 0.4800 * (rTemp_TreadRingB_degC - rNodeTempB_degC[1])
        + (0.1800 * rCondThermalPenaltyB) * (rNodeTempB_degC[4] - rNodeTempB_degC[1])
        + 0.3400 * ((rNodeTempB_degC[2] - rNodeTempB_degC[1]) + (rNodeTempB_degC[3] - rNodeTempB_degC[1]));
    rNodeTempB_degC[1] := LIMIT(15.0, rNodeTempB_degC[1] + rHeatFlux_Node_W * 0.085000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[1] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[1] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[1] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[1] < 1.0 THEN
        rNodeInductB_frac[1] := MIN(rNodeInductB_frac[1] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[1] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[1] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[1] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[1], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[1], 0.0), 1.45);
        rNodeAlphaB[1] := LIMIT(0.0, rNodeAlphaB[1] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[1] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[1] - 150.0) / 10.0);
        rNodeECUB[1] := rNodeECUB[1] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 2: Tread Shoulder *)
    rHeatFlux_Node_W := 0.5200 * (rTemp_TreadRingB_degC - rNodeTempB_degC[2])
        + (0.2000 * rCondThermalPenaltyB) * (rNodeTempB_degC[3] - rNodeTempB_degC[2])
        + 0.2800 * ((rNodeTempB_degC[1] - rNodeTempB_degC[2]) + (rNodeTempB_degC[5] - rNodeTempB_degC[2]));
    rNodeTempB_degC[2] := LIMIT(15.0, rNodeTempB_degC[2] + rHeatFlux_Node_W * 0.092000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[2] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[2] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[2] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[2] < 1.0 THEN
        rNodeInductB_frac[2] := MIN(rNodeInductB_frac[2] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[2] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[2] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[2] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[2], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[2], 0.0), 1.45);
        rNodeAlphaB[2] := LIMIT(0.0, rNodeAlphaB[2] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[2] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[2] - 150.0) / 10.0);
        rNodeECUB[2] := rNodeECUB[2] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 3: Steel Belt Edge (Critical Slow-Cure Node) *)
    rHeatFlux_Node_W := 0.3200 * (rTemp_TreadRingB_degC - rNodeTempB_degC[3])
        + (0.2400 * rCondThermalPenaltyB) * (rNodeTempB_degC[4] - rNodeTempB_degC[3])
        + 0.3000 * ((rNodeTempB_degC[1] - rNodeTempB_degC[3]) + (rNodeTempB_degC[2] - rNodeTempB_degC[3]));
    rNodeTempB_degC[3] := LIMIT(15.0, rNodeTempB_degC[3] + rHeatFlux_Node_W * 0.072000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[3] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[3] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[3] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[3] < 1.0 THEN
        rNodeInductB_frac[3] := MIN(rNodeInductB_frac[3] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[3] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[3] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[3] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[3], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[3], 0.0), 1.45);
        rNodeAlphaB[3] := LIMIT(0.0, rNodeAlphaB[3] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[3] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[3] - 150.0) / 10.0);
        rNodeECUB[3] := rNodeECUB[3] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 4: Halobutyl Inner Liner *)
    rHeatFlux_Node_W := 0.1200 * (rTemp_BotPlatenB_degC - rNodeTempB_degC[4])
        + (0.6500 * rCondThermalPenaltyB) * (rNodeTempB_degC[8] - rNodeTempB_degC[4])
        + 0.2300 * ((rNodeTempB_degC[3] - rNodeTempB_degC[4]) + (rNodeTempB_degC[6] - rNodeTempB_degC[4]));
    rNodeTempB_degC[4] := LIMIT(15.0, rNodeTempB_degC[4] + rHeatFlux_Node_W * 0.115000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[4] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[4] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[4] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[4] < 1.0 THEN
        rNodeInductB_frac[4] := MIN(rNodeInductB_frac[4] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[4] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[4] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[4] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[4], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[4], 0.0), 1.45);
        rNodeAlphaB[4] := LIMIT(0.0, rNodeAlphaB[4] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[4] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[4] - 150.0) / 10.0);
        rNodeECUB[4] := rNodeECUB[4] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 5: Upper Sidewall *)
    rHeatFlux_Node_W := 0.5800 * (rTemp_TopPlatenB_degC - rNodeTempB_degC[5])
        + (0.2400 * rCondThermalPenaltyB) * (rNodeTempB_degC[8] - rNodeTempB_degC[5])
        + 0.1800 * ((rNodeTempB_degC[2] - rNodeTempB_degC[5]) + (rNodeTempB_degC[6] - rNodeTempB_degC[5]));
    rNodeTempB_degC[5] := LIMIT(15.0, rNodeTempB_degC[5] + rHeatFlux_Node_W * 0.128000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[5] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[5] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[5] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[5] < 1.0 THEN
        rNodeInductB_frac[5] := MIN(rNodeInductB_frac[5] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[5] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[5] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[5] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[5], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[5], 0.0), 1.45);
        rNodeAlphaB[5] := LIMIT(0.0, rNodeAlphaB[5] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[5] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[5] - 150.0) / 10.0);
        rNodeECUB[5] := rNodeECUB[5] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 6: Lower Sidewall *)
    rHeatFlux_Node_W := 0.5800 * (rTemp_BotPlatenB_degC - rNodeTempB_degC[6])
        + (0.2400 * rCondThermalPenaltyB) * (rNodeTempB_degC[8] - rNodeTempB_degC[6])
        + 0.1800 * ((rNodeTempB_degC[4] - rNodeTempB_degC[6]) + (rNodeTempB_degC[7] - rNodeTempB_degC[6]));
    rNodeTempB_degC[6] := LIMIT(15.0, rNodeTempB_degC[6] + rHeatFlux_Node_W * 0.128000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[6] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[6] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[6] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[6] < 1.0 THEN
        rNodeInductB_frac[6] := MIN(rNodeInductB_frac[6] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[6] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[6] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[6] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[6], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[6], 0.0), 1.45);
        rNodeAlphaB[6] := LIMIT(0.0, rNodeAlphaB[6] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[6] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[6] - 150.0) / 10.0);
        rNodeECUB[6] := rNodeECUB[6] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 7: Hard Bead Apex (Thick Mass) *)
    rHeatFlux_Node_W := 0.4200 * (rTemp_BotPlatenB_degC - rNodeTempB_degC[7])
        + (0.2800 * rCondThermalPenaltyB) * (rNodeTempB_degC[8] - rNodeTempB_degC[7])
        + 0.2200 * ((rNodeTempB_degC[6] - rNodeTempB_degC[7]) + (rNodeTempB_degC[4] - rNodeTempB_degC[7]));
    rNodeTempB_degC[7] := LIMIT(15.0, rNodeTempB_degC[7] + rHeatFlux_Node_W * 0.068000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[7] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[7] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[7] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[7] < 1.0 THEN
        rNodeInductB_frac[7] := MIN(rNodeInductB_frac[7] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[7] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[7] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[7] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[7], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[7], 0.0), 1.45);
        rNodeAlphaB[7] := LIMIT(0.0, rNodeAlphaB[7] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[7] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[7] - 150.0) / 10.0);
        rNodeECUB[7] := rNodeECUB[7] + rQ10_Factor * rDt_min;
    END_IF;

    (* Cavity B Node 8: Butyl Bladder Inner Wall *)
    rHeatFlux_Node_W := 0.0800 * (rTemp_BotPlatenB_degC - rNodeTempB_degC[8])
        + (0.8500 * rCondThermalPenaltyB) * (rVoted_BladderTempB_degC - rNodeTempB_degC[8])
        + 0.1200 * ((rNodeTempB_degC[4] - rNodeTempB_degC[8]) + (rNodeTempB_degC[6] - rNodeTempB_degC[8]));
    rNodeTempB_degC[8] := LIMIT(15.0, rNodeTempB_degC[8] + rHeatFlux_Node_W * 0.210000 * rDt_s, 245.0);
    rTempK_Node := rNodeTempB_degC[8] + 273.15;
    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[8] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
    rIndTime_s := MAX(rNodeTi0_s[8] * EXP(-rArrhExp_Ind), 1.0);
    IF rNodeInductB_frac[8] < 1.0 THEN
        rNodeInductB_frac[8] := MIN(rNodeInductB_frac[8] + (rDt_s / rIndTime_s), 1.0);
    END_IF;
    IF rNodeInductB_frac[8] >= 1.0 THEN
        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[8] / (rR_GasConst_JmolK * rTempK_Node), -5.0);
        rRateK_1s := rNodeK0_1s[8] * EXP(rArrhExp_Cure);
        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX(rNodeAlphaB[8], 0.001), 0.35))
            * EXPT(MAX(1.0 - rNodeAlphaB[8], 0.0), 1.45);
        rNodeAlphaB[8] := LIMIT(0.0, rNodeAlphaB[8] + rDAlpha_dt * rDt_s, 0.9995);
    END_IF;
    IF rNodeTempB_degC[8] >= 100.0 THEN
        rQ10_Factor := EXPT(2.0, (rNodeTempB_degC[8] - 150.0) / 10.0);
        rNodeECUB[8] := rNodeECUB[8] + rQ10_Factor * rDt_min;
    END_IF;

    (* Governing cold-spot cure metrics across Nodes 1..7 (excluding bladder) *)
    rMinECUA_CurePoint := MIN(rNodeECUA[1], MIN(rNodeECUA[2], MIN(rNodeECUA[3],
        MIN(rNodeECUA[4], MIN(rNodeECUA[5], MIN(rNodeECUA[6], rNodeECUA[7]))))));
    rMinECUB_CurePoint := MIN(rNodeECUB[1], MIN(rNodeECUB[2], MIN(rNodeECUB[3],
        MIN(rNodeECUB[4], MIN(rNodeECUB[5], MIN(rNodeECUB[6], rNodeECUB[7]))))));
    rMinAlphaA_CurePoint := MIN(rNodeAlphaA[1], MIN(rNodeAlphaA[2], MIN(rNodeAlphaA[3],
        MIN(rNodeAlphaA[4], MIN(rNodeAlphaA[5], MIN(rNodeAlphaA[6], rNodeAlphaA[7]))))));
    rMinAlphaB_CurePoint := MIN(rNodeAlphaB[1], MIN(rNodeAlphaB[2], MIN(rNodeAlphaB[3],
        MIN(rNodeAlphaB[4], MIN(rNodeAlphaB[5], MIN(rNodeAlphaB[6], rNodeAlphaB[7]))))));

    rMaxNodeTempA_degC := MAX(rNodeTempA_degC[1], MAX(rNodeTempA_degC[2], MAX(rNodeTempA_degC[3],
        MAX(rNodeTempA_degC[4], MAX(rNodeTempA_degC[5], MAX(rNodeTempA_degC[6], rNodeTempA_degC[7]))))));
    rMinNodeTempA_degC := MIN(rNodeTempA_degC[1], MIN(rNodeTempA_degC[2], MIN(rNodeTempA_degC[3],
        MIN(rNodeTempA_degC[4], MIN(rNodeTempA_degC[5], MIN(rNodeTempA_degC[6], rNodeTempA_degC[7]))))));
    rMaxNodeTempB_degC := MAX(rNodeTempB_degC[1], MAX(rNodeTempB_degC[2], MAX(rNodeTempB_degC[3],
        MAX(rNodeTempB_degC[4], MAX(rNodeTempB_degC[5], MAX(rNodeTempB_degC[6], rNodeTempB_degC[7]))))));
    rMinNodeTempB_degC := MIN(rNodeTempB_degC[1], MIN(rNodeTempB_degC[2], MIN(rNodeTempB_degC[3],
        MIN(rNodeTempB_degC[4], MIN(rNodeTempB_degC[5], MIN(rNodeTempB_degC[6], rNodeTempB_degC[7]))))));

    IF bCmd_SingleCavityMode_A THEN
        rObs_CureECU_A := rMinECUA_CurePoint;
        rObs_DegreeOfCure_A := rMinAlphaA_CurePoint;
        rObs_CureECU_B := rRecipe_TargetECU;
        rObs_DegreeOfCure_B := rRecipe_TargetT90_Frac;
    ELSIF bCmd_SingleCavityMode_B THEN
        rObs_CureECU_A := rRecipe_TargetECU;
        rObs_DegreeOfCure_A := rRecipe_TargetT90_Frac;
        rObs_CureECU_B := rMinECUB_CurePoint;
        rObs_DegreeOfCure_B := rMinAlphaB_CurePoint;
    ELSE
        rObs_CureECU_A := rMinECUA_CurePoint;
        rObs_DegreeOfCure_A := rMinAlphaA_CurePoint;
        rObs_CureECU_B := rMinECUB_CurePoint;
        rObs_DegreeOfCure_B := rMinAlphaB_CurePoint;
    END_IF;

    (* Estimate remaining cure time [s] based on slowest node Q10 rate *)
    rQ10_Factor := EXPT(2.0, (MIN(rMinNodeTempA_degC, rMinNodeTempB_degC) - 150.0) / 10.0);
    IF rQ10_Factor > 0.05 THEN
        rObs_CureT90_Remain_s := MAX((rRecipe_TargetECU - MIN(rObs_CureECU_A, rObs_CureECU_B)) / rQ10_Factor * 60.0, 0.0);
    ELSE
        rObs_CureT90_Remain_s := 999.0;
    END_IF;
END_IF;

(* --- 2.8 Steam Latent Enthalpy & Nitrogen Compressible Gas Density Balance --- *)
(* Linearized IAPWS-IF97 saturation enthalpy fit across 14..22 [bar] *)
rSteamEnthalpy_fg_kJkg := LIMIT(1750.0, 2257.0 - 15.8 * MAX(rVoted_BladderTempA_degC - 100.0, 0.0) * 0.25, 2260.0);
rSteamEnthalpy_g_kJkg  := LIMIT(2650.0, 2675.0 + 1.15 * MAX(rVoted_BladderTempA_degC - 100.0, 0.0), 2810.0);
rCondensateFilmThickA_mm := LIMIT(0.05, 0.12 + 0.015 * MAX(rCondensateLevelA_mm - 12.0, 0.0), 2.50);
rCondensateFilmThickB_mm := LIMIT(0.05, 0.12 + 0.015 * MAX(rCondensateLevelB_mm - 12.0, 0.0), 2.50);
rBladderA_HeatLoss_kW := (1.45 / rCondensateFilmThickA_mm) * MAX(rVoted_BladderTempA_degC - rNodeTempA_degC[4], 0.0) * 0.085;
rBladderB_HeatLoss_kW := (1.45 / rCondensateFilmThickB_mm) * MAX(rVoted_BladderTempB_degC - rNodeTempB_degC[4], 0.0) * 0.085;

(* Nitrogen gas density rho = P_abs * M_N2 / (Z * R * T_K), M_N2 = 0.0280134 [kg/mol] *)
rBladderA_N2Density_kgm3 := (MAX(rVoted_BladderPressA_bar + 1.01325, 0.1) * 100000.0 * 0.0280134)
    / (1.008 * rR_GasConst_JmolK * (rVoted_BladderTempA_degC + 273.15));
rBladderB_N2Density_kgm3 := (MAX(rVoted_BladderPressB_bar + 1.01325, 0.1) * 100000.0 * 0.0280134)
    / (1.008 * rR_GasConst_JmolK * (rVoted_BladderTempB_degC + 273.15));

(* --- 2.9 Butyl Bladder Elastomer Thermal-Mechanical Fatigue Life Observer --- *)
(* Miner cumulative damage across stretch cycles and high-temperature N2 dwell *)
IF (iPackML_State = 6) AND (iCure_SubStep >= 8) AND (iCure_SubStep <= 11) THEN
    rBladderA_FatigueDamage := rBladderA_FatigueDamage
        + (1.2E-7 * EXPT(2.0, MAX(rNodeTempA_degC[8] - 190.0, 0.0) / 12.0)
        * (1.0 + 0.02 * MAX(rVoted_BladderPressA_bar - 18.0, 0.0))) * rDt_s;
    rBladderB_FatigueDamage := rBladderB_FatigueDamage
        + (1.2E-7 * EXPT(2.0, MAX(rNodeTempB_degC[8] - 190.0, 0.0) / 12.0)
        * (1.0 + 0.02 * MAX(rVoted_BladderPressB_bar - 18.0, 0.0))) * rDt_s;
END_IF;
rBladderA_LifeRemain_pct := LIMIT(0.0, (1.0 - rBladderA_FatigueDamage) * 100.0, 100.0);
rBladderB_LifeRemain_pct := LIMIT(0.0, (1.0 - rBladderB_FatigueDamage) * 100.0, 100.0);

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD         *)
(*          AND ACTUATOR SLEW-RATE / BOX CONSTRAINTS                            *)
(* ============================================================================ *)

(* --- 3.1 Build Dynamic Target Reference Vector x_ref[1..8] from Cure Step --- *)
IF (iPackML_State = 6) THEN
    CASE iCure_SubStep OF
        1, 2: (* Green Tire Load & Low-Pressure Shaping Steam *)
            x_ref[1] := 0.25;
            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 128.0; x_ref[4] := 45.0;
            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 128.0; x_ref[7] := 45.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
        3, 4: (* Segmented Mold Squeeze & Dome Bayonet Lock *)
            x_ref[1] := 4.50;
            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 135.0; x_ref[4] := 65.0;
            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 135.0; x_ref[7] := 65.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
        5, 6: (* 12,000 kN Clamp Force Build & Bead-Pinch Leak Test *)
            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;
            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 142.0; x_ref[4] := 85.0;
            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 142.0; x_ref[7] := 85.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
        7, 8: (* Saturated Steam Purge & HP Steam Cure Ramp *)
            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;
            x_ref[2] := rRecipe_SteamCurePress_bar; x_ref[3] := rRecipe_SteamCureTemp_degC; x_ref[4] := 168.0;
            x_ref[5] := rRecipe_SteamCurePress_bar; x_ref[6] := rRecipe_SteamCureTemp_degC; x_ref[7] := 168.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
        9, 10, 11: (* 24-bar High-Pressure Nitrogen Isobaric Vulcanization *)
            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;
            x_ref[2] := rRecipe_N2CurePress_bar; x_ref[3] := rRecipe_N2CureTemp_degC; x_ref[4] := 178.0;
            x_ref[5] := rRecipe_N2CurePress_bar; x_ref[6] := rRecipe_N2CureTemp_degC; x_ref[7] := 178.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
        12, 13: (* Nitrogen Recovery Blowdown & Vacuum Stripping *)
            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;
            x_ref[2] := -0.60; x_ref[3] := 110.0; x_ref[4] := 172.0;
            x_ref[5] := -0.60; x_ref[6] := 110.0; x_ref[7] := 172.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
    ELSE (* Decompression, Dome Open & Unload *)
            x_ref[1] := 0.0;
            x_ref[2] := 0.0; x_ref[3] := 105.0; x_ref[4] := 155.0;
            x_ref[5] := 0.0; x_ref[6] := 105.0; x_ref[7] := 155.0;
            x_ref[8] := rRecipe_PlatenTempSP_degC;
    END_CASE;
ELSE
    x_ref[1] := 0.0;
    x_ref[2] := 0.0; x_ref[3] := 120.0; x_ref[4] := 40.0;
    x_ref[5] := 0.0; x_ref[6] := 120.0; x_ref[7] := 40.0;
    x_ref[8] := rRecipe_PlatenTempSP_degC;
END_IF;

(* --- 3.2 Warm-Start Horizon Control Trajectory U_hor1..8 via Shift --- *)
U_hor1[1] := U_hor2[1]; U_hor2[1] := U_hor3[1]; U_hor3[1] := U_hor4[1];
U_hor4[1] := U_hor5[1]; U_hor5[1] := U_hor6[1]; U_hor6[1] := U_hor7[1];
U_hor7[1] := U_hor8[1];
U_hor1[2] := U_hor2[2]; U_hor2[2] := U_hor3[2]; U_hor3[2] := U_hor4[2];
U_hor4[2] := U_hor5[2]; U_hor5[2] := U_hor6[2]; U_hor6[2] := U_hor7[2];
U_hor7[2] := U_hor8[2];
U_hor1[3] := U_hor2[3]; U_hor2[3] := U_hor3[3]; U_hor3[3] := U_hor4[3];
U_hor4[3] := U_hor5[3]; U_hor5[3] := U_hor6[3]; U_hor6[3] := U_hor7[3];
U_hor7[3] := U_hor8[3];
U_hor1[4] := U_hor2[4]; U_hor2[4] := U_hor3[4]; U_hor3[4] := U_hor4[4];
U_hor4[4] := U_hor5[4]; U_hor5[4] := U_hor6[4]; U_hor6[4] := U_hor7[4];
U_hor7[4] := U_hor8[4];
U_hor1[5] := U_hor2[5]; U_hor2[5] := U_hor3[5]; U_hor3[5] := U_hor4[5];
U_hor4[5] := U_hor5[5]; U_hor5[5] := U_hor6[5]; U_hor6[5] := U_hor7[5];
U_hor7[5] := U_hor8[5];
U_hor1[6] := U_hor2[6]; U_hor2[6] := U_hor3[6]; U_hor3[6] := U_hor4[6];
U_hor4[6] := U_hor5[6]; U_hor5[6] := U_hor6[6]; U_hor6[6] := U_hor7[6];
U_hor7[6] := U_hor8[6];

(* --- 3.3 PGD Optimization Pass 1: Unrolled N=8 Forward & Adjoint Backward Sweep --- *)
    (* Horizon Step k = 1: State Forward Propagation X_hor1 = A*x_hat + B*U_hor1 *)
    X_hor1[1] := (A_mat[1,1] * x_hat[1] + A_mat[1,2] * x_hat[2] + A_mat[1,3] * x_hat[3] + A_mat[1,4] * x_hat[4] + A_mat[1,5] * x_hat[5] + A_mat[1,6] * x_hat[6] + A_mat[1,7] * x_hat[7] + A_mat[1,8] * x_hat[8]) + (B_mat[1,1] * U_hor1[1] + B_mat[1,2] * U_hor1[2] + B_mat[1,3] * U_hor1[3] + B_mat[1,4] * U_hor1[4] + B_mat[1,5] * U_hor1[5] + B_mat[1,6] * U_hor1[6]);
    E_hor1[1] := X_hor1[1] - x_ref[1];
    X_hor1[2] := (A_mat[2,1] * x_hat[1] + A_mat[2,2] * x_hat[2] + A_mat[2,3] * x_hat[3] + A_mat[2,4] * x_hat[4] + A_mat[2,5] * x_hat[5] + A_mat[2,6] * x_hat[6] + A_mat[2,7] * x_hat[7] + A_mat[2,8] * x_hat[8]) + (B_mat[2,1] * U_hor1[1] + B_mat[2,2] * U_hor1[2] + B_mat[2,3] * U_hor1[3] + B_mat[2,4] * U_hor1[4] + B_mat[2,5] * U_hor1[5] + B_mat[2,6] * U_hor1[6]);
    E_hor1[2] := X_hor1[2] - x_ref[2];
    X_hor1[3] := (A_mat[3,1] * x_hat[1] + A_mat[3,2] * x_hat[2] + A_mat[3,3] * x_hat[3] + A_mat[3,4] * x_hat[4] + A_mat[3,5] * x_hat[5] + A_mat[3,6] * x_hat[6] + A_mat[3,7] * x_hat[7] + A_mat[3,8] * x_hat[8]) + (B_mat[3,1] * U_hor1[1] + B_mat[3,2] * U_hor1[2] + B_mat[3,3] * U_hor1[3] + B_mat[3,4] * U_hor1[4] + B_mat[3,5] * U_hor1[5] + B_mat[3,6] * U_hor1[6]);
    E_hor1[3] := X_hor1[3] - x_ref[3];
    X_hor1[4] := (A_mat[4,1] * x_hat[1] + A_mat[4,2] * x_hat[2] + A_mat[4,3] * x_hat[3] + A_mat[4,4] * x_hat[4] + A_mat[4,5] * x_hat[5] + A_mat[4,6] * x_hat[6] + A_mat[4,7] * x_hat[7] + A_mat[4,8] * x_hat[8]) + (B_mat[4,1] * U_hor1[1] + B_mat[4,2] * U_hor1[2] + B_mat[4,3] * U_hor1[3] + B_mat[4,4] * U_hor1[4] + B_mat[4,5] * U_hor1[5] + B_mat[4,6] * U_hor1[6]);
    E_hor1[4] := X_hor1[4] - x_ref[4];
    X_hor1[5] := (A_mat[5,1] * x_hat[1] + A_mat[5,2] * x_hat[2] + A_mat[5,3] * x_hat[3] + A_mat[5,4] * x_hat[4] + A_mat[5,5] * x_hat[5] + A_mat[5,6] * x_hat[6] + A_mat[5,7] * x_hat[7] + A_mat[5,8] * x_hat[8]) + (B_mat[5,1] * U_hor1[1] + B_mat[5,2] * U_hor1[2] + B_mat[5,3] * U_hor1[3] + B_mat[5,4] * U_hor1[4] + B_mat[5,5] * U_hor1[5] + B_mat[5,6] * U_hor1[6]);
    E_hor1[5] := X_hor1[5] - x_ref[5];
    X_hor1[6] := (A_mat[6,1] * x_hat[1] + A_mat[6,2] * x_hat[2] + A_mat[6,3] * x_hat[3] + A_mat[6,4] * x_hat[4] + A_mat[6,5] * x_hat[5] + A_mat[6,6] * x_hat[6] + A_mat[6,7] * x_hat[7] + A_mat[6,8] * x_hat[8]) + (B_mat[6,1] * U_hor1[1] + B_mat[6,2] * U_hor1[2] + B_mat[6,3] * U_hor1[3] + B_mat[6,4] * U_hor1[4] + B_mat[6,5] * U_hor1[5] + B_mat[6,6] * U_hor1[6]);
    E_hor1[6] := X_hor1[6] - x_ref[6];
    X_hor1[7] := (A_mat[7,1] * x_hat[1] + A_mat[7,2] * x_hat[2] + A_mat[7,3] * x_hat[3] + A_mat[7,4] * x_hat[4] + A_mat[7,5] * x_hat[5] + A_mat[7,6] * x_hat[6] + A_mat[7,7] * x_hat[7] + A_mat[7,8] * x_hat[8]) + (B_mat[7,1] * U_hor1[1] + B_mat[7,2] * U_hor1[2] + B_mat[7,3] * U_hor1[3] + B_mat[7,4] * U_hor1[4] + B_mat[7,5] * U_hor1[5] + B_mat[7,6] * U_hor1[6]);
    E_hor1[7] := X_hor1[7] - x_ref[7];
    X_hor1[8] := (A_mat[8,1] * x_hat[1] + A_mat[8,2] * x_hat[2] + A_mat[8,3] * x_hat[3] + A_mat[8,4] * x_hat[4] + A_mat[8,5] * x_hat[5] + A_mat[8,6] * x_hat[6] + A_mat[8,7] * x_hat[7] + A_mat[8,8] * x_hat[8]) + (B_mat[8,1] * U_hor1[1] + B_mat[8,2] * U_hor1[2] + B_mat[8,3] * U_hor1[3] + B_mat[8,4] * U_hor1[4] + B_mat[8,5] * U_hor1[5] + B_mat[8,6] * U_hor1[6]);
    E_hor1[8] := X_hor1[8] - x_ref[8];

    (* Horizon Step k = 2: State Forward Propagation X_hor2 = A*X_hor1 + B*U_hor2 *)
    X_hor2[1] := (A_mat[1,1] * X_hor1[1] + A_mat[1,2] * X_hor1[2] + A_mat[1,3] * X_hor1[3] + A_mat[1,4] * X_hor1[4] + A_mat[1,5] * X_hor1[5] + A_mat[1,6] * X_hor1[6] + A_mat[1,7] * X_hor1[7] + A_mat[1,8] * X_hor1[8]) + (B_mat[1,1] * U_hor2[1] + B_mat[1,2] * U_hor2[2] + B_mat[1,3] * U_hor2[3] + B_mat[1,4] * U_hor2[4] + B_mat[1,5] * U_hor2[5] + B_mat[1,6] * U_hor2[6]);
    E_hor2[1] := X_hor2[1] - x_ref[1];
    X_hor2[2] := (A_mat[2,1] * X_hor1[1] + A_mat[2,2] * X_hor1[2] + A_mat[2,3] * X_hor1[3] + A_mat[2,4] * X_hor1[4] + A_mat[2,5] * X_hor1[5] + A_mat[2,6] * X_hor1[6] + A_mat[2,7] * X_hor1[7] + A_mat[2,8] * X_hor1[8]) + (B_mat[2,1] * U_hor2[1] + B_mat[2,2] * U_hor2[2] + B_mat[2,3] * U_hor2[3] + B_mat[2,4] * U_hor2[4] + B_mat[2,5] * U_hor2[5] + B_mat[2,6] * U_hor2[6]);
    E_hor2[2] := X_hor2[2] - x_ref[2];
    X_hor2[3] := (A_mat[3,1] * X_hor1[1] + A_mat[3,2] * X_hor1[2] + A_mat[3,3] * X_hor1[3] + A_mat[3,4] * X_hor1[4] + A_mat[3,5] * X_hor1[5] + A_mat[3,6] * X_hor1[6] + A_mat[3,7] * X_hor1[7] + A_mat[3,8] * X_hor1[8]) + (B_mat[3,1] * U_hor2[1] + B_mat[3,2] * U_hor2[2] + B_mat[3,3] * U_hor2[3] + B_mat[3,4] * U_hor2[4] + B_mat[3,5] * U_hor2[5] + B_mat[3,6] * U_hor2[6]);
    E_hor2[3] := X_hor2[3] - x_ref[3];
    X_hor2[4] := (A_mat[4,1] * X_hor1[1] + A_mat[4,2] * X_hor1[2] + A_mat[4,3] * X_hor1[3] + A_mat[4,4] * X_hor1[4] + A_mat[4,5] * X_hor1[5] + A_mat[4,6] * X_hor1[6] + A_mat[4,7] * X_hor1[7] + A_mat[4,8] * X_hor1[8]) + (B_mat[4,1] * U_hor2[1] + B_mat[4,2] * U_hor2[2] + B_mat[4,3] * U_hor2[3] + B_mat[4,4] * U_hor2[4] + B_mat[4,5] * U_hor2[5] + B_mat[4,6] * U_hor2[6]);
    E_hor2[4] := X_hor2[4] - x_ref[4];
    X_hor2[5] := (A_mat[5,1] * X_hor1[1] + A_mat[5,2] * X_hor1[2] + A_mat[5,3] * X_hor1[3] + A_mat[5,4] * X_hor1[4] + A_mat[5,5] * X_hor1[5] + A_mat[5,6] * X_hor1[6] + A_mat[5,7] * X_hor1[7] + A_mat[5,8] * X_hor1[8]) + (B_mat[5,1] * U_hor2[1] + B_mat[5,2] * U_hor2[2] + B_mat[5,3] * U_hor2[3] + B_mat[5,4] * U_hor2[4] + B_mat[5,5] * U_hor2[5] + B_mat[5,6] * U_hor2[6]);
    E_hor2[5] := X_hor2[5] - x_ref[5];
    X_hor2[6] := (A_mat[6,1] * X_hor1[1] + A_mat[6,2] * X_hor1[2] + A_mat[6,3] * X_hor1[3] + A_mat[6,4] * X_hor1[4] + A_mat[6,5] * X_hor1[5] + A_mat[6,6] * X_hor1[6] + A_mat[6,7] * X_hor1[7] + A_mat[6,8] * X_hor1[8]) + (B_mat[6,1] * U_hor2[1] + B_mat[6,2] * U_hor2[2] + B_mat[6,3] * U_hor2[3] + B_mat[6,4] * U_hor2[4] + B_mat[6,5] * U_hor2[5] + B_mat[6,6] * U_hor2[6]);
    E_hor2[6] := X_hor2[6] - x_ref[6];
    X_hor2[7] := (A_mat[7,1] * X_hor1[1] + A_mat[7,2] * X_hor1[2] + A_mat[7,3] * X_hor1[3] + A_mat[7,4] * X_hor1[4] + A_mat[7,5] * X_hor1[5] + A_mat[7,6] * X_hor1[6] + A_mat[7,7] * X_hor1[7] + A_mat[7,8] * X_hor1[8]) + (B_mat[7,1] * U_hor2[1] + B_mat[7,2] * U_hor2[2] + B_mat[7,3] * U_hor2[3] + B_mat[7,4] * U_hor2[4] + B_mat[7,5] * U_hor2[5] + B_mat[7,6] * U_hor2[6]);
    E_hor2[7] := X_hor2[7] - x_ref[7];
    X_hor2[8] := (A_mat[8,1] * X_hor1[1] + A_mat[8,2] * X_hor1[2] + A_mat[8,3] * X_hor1[3] + A_mat[8,4] * X_hor1[4] + A_mat[8,5] * X_hor1[5] + A_mat[8,6] * X_hor1[6] + A_mat[8,7] * X_hor1[7] + A_mat[8,8] * X_hor1[8]) + (B_mat[8,1] * U_hor2[1] + B_mat[8,2] * U_hor2[2] + B_mat[8,3] * U_hor2[3] + B_mat[8,4] * U_hor2[4] + B_mat[8,5] * U_hor2[5] + B_mat[8,6] * U_hor2[6]);
    E_hor2[8] := X_hor2[8] - x_ref[8];

    (* Horizon Step k = 3: State Forward Propagation X_hor3 = A*X_hor2 + B*U_hor3 *)
    X_hor3[1] := (A_mat[1,1] * X_hor2[1] + A_mat[1,2] * X_hor2[2] + A_mat[1,3] * X_hor2[3] + A_mat[1,4] * X_hor2[4] + A_mat[1,5] * X_hor2[5] + A_mat[1,6] * X_hor2[6] + A_mat[1,7] * X_hor2[7] + A_mat[1,8] * X_hor2[8]) + (B_mat[1,1] * U_hor3[1] + B_mat[1,2] * U_hor3[2] + B_mat[1,3] * U_hor3[3] + B_mat[1,4] * U_hor3[4] + B_mat[1,5] * U_hor3[5] + B_mat[1,6] * U_hor3[6]);
    E_hor3[1] := X_hor3[1] - x_ref[1];
    X_hor3[2] := (A_mat[2,1] * X_hor2[1] + A_mat[2,2] * X_hor2[2] + A_mat[2,3] * X_hor2[3] + A_mat[2,4] * X_hor2[4] + A_mat[2,5] * X_hor2[5] + A_mat[2,6] * X_hor2[6] + A_mat[2,7] * X_hor2[7] + A_mat[2,8] * X_hor2[8]) + (B_mat[2,1] * U_hor3[1] + B_mat[2,2] * U_hor3[2] + B_mat[2,3] * U_hor3[3] + B_mat[2,4] * U_hor3[4] + B_mat[2,5] * U_hor3[5] + B_mat[2,6] * U_hor3[6]);
    E_hor3[2] := X_hor3[2] - x_ref[2];
    X_hor3[3] := (A_mat[3,1] * X_hor2[1] + A_mat[3,2] * X_hor2[2] + A_mat[3,3] * X_hor2[3] + A_mat[3,4] * X_hor2[4] + A_mat[3,5] * X_hor2[5] + A_mat[3,6] * X_hor2[6] + A_mat[3,7] * X_hor2[7] + A_mat[3,8] * X_hor2[8]) + (B_mat[3,1] * U_hor3[1] + B_mat[3,2] * U_hor3[2] + B_mat[3,3] * U_hor3[3] + B_mat[3,4] * U_hor3[4] + B_mat[3,5] * U_hor3[5] + B_mat[3,6] * U_hor3[6]);
    E_hor3[3] := X_hor3[3] - x_ref[3];
    X_hor3[4] := (A_mat[4,1] * X_hor2[1] + A_mat[4,2] * X_hor2[2] + A_mat[4,3] * X_hor2[3] + A_mat[4,4] * X_hor2[4] + A_mat[4,5] * X_hor2[5] + A_mat[4,6] * X_hor2[6] + A_mat[4,7] * X_hor2[7] + A_mat[4,8] * X_hor2[8]) + (B_mat[4,1] * U_hor3[1] + B_mat[4,2] * U_hor3[2] + B_mat[4,3] * U_hor3[3] + B_mat[4,4] * U_hor3[4] + B_mat[4,5] * U_hor3[5] + B_mat[4,6] * U_hor3[6]);
    E_hor3[4] := X_hor3[4] - x_ref[4];
    X_hor3[5] := (A_mat[5,1] * X_hor2[1] + A_mat[5,2] * X_hor2[2] + A_mat[5,3] * X_hor2[3] + A_mat[5,4] * X_hor2[4] + A_mat[5,5] * X_hor2[5] + A_mat[5,6] * X_hor2[6] + A_mat[5,7] * X_hor2[7] + A_mat[5,8] * X_hor2[8]) + (B_mat[5,1] * U_hor3[1] + B_mat[5,2] * U_hor3[2] + B_mat[5,3] * U_hor3[3] + B_mat[5,4] * U_hor3[4] + B_mat[5,5] * U_hor3[5] + B_mat[5,6] * U_hor3[6]);
    E_hor3[5] := X_hor3[5] - x_ref[5];
    X_hor3[6] := (A_mat[6,1] * X_hor2[1] + A_mat[6,2] * X_hor2[2] + A_mat[6,3] * X_hor2[3] + A_mat[6,4] * X_hor2[4] + A_mat[6,5] * X_hor2[5] + A_mat[6,6] * X_hor2[6] + A_mat[6,7] * X_hor2[7] + A_mat[6,8] * X_hor2[8]) + (B_mat[6,1] * U_hor3[1] + B_mat[6,2] * U_hor3[2] + B_mat[6,3] * U_hor3[3] + B_mat[6,4] * U_hor3[4] + B_mat[6,5] * U_hor3[5] + B_mat[6,6] * U_hor3[6]);
    E_hor3[6] := X_hor3[6] - x_ref[6];
    X_hor3[7] := (A_mat[7,1] * X_hor2[1] + A_mat[7,2] * X_hor2[2] + A_mat[7,3] * X_hor2[3] + A_mat[7,4] * X_hor2[4] + A_mat[7,5] * X_hor2[5] + A_mat[7,6] * X_hor2[6] + A_mat[7,7] * X_hor2[7] + A_mat[7,8] * X_hor2[8]) + (B_mat[7,1] * U_hor3[1] + B_mat[7,2] * U_hor3[2] + B_mat[7,3] * U_hor3[3] + B_mat[7,4] * U_hor3[4] + B_mat[7,5] * U_hor3[5] + B_mat[7,6] * U_hor3[6]);
    E_hor3[7] := X_hor3[7] - x_ref[7];
    X_hor3[8] := (A_mat[8,1] * X_hor2[1] + A_mat[8,2] * X_hor2[2] + A_mat[8,3] * X_hor2[3] + A_mat[8,4] * X_hor2[4] + A_mat[8,5] * X_hor2[5] + A_mat[8,6] * X_hor2[6] + A_mat[8,7] * X_hor2[7] + A_mat[8,8] * X_hor2[8]) + (B_mat[8,1] * U_hor3[1] + B_mat[8,2] * U_hor3[2] + B_mat[8,3] * U_hor3[3] + B_mat[8,4] * U_hor3[4] + B_mat[8,5] * U_hor3[5] + B_mat[8,6] * U_hor3[6]);
    E_hor3[8] := X_hor3[8] - x_ref[8];

    (* Horizon Step k = 4: State Forward Propagation X_hor4 = A*X_hor3 + B*U_hor4 *)
    X_hor4[1] := (A_mat[1,1] * X_hor3[1] + A_mat[1,2] * X_hor3[2] + A_mat[1,3] * X_hor3[3] + A_mat[1,4] * X_hor3[4] + A_mat[1,5] * X_hor3[5] + A_mat[1,6] * X_hor3[6] + A_mat[1,7] * X_hor3[7] + A_mat[1,8] * X_hor3[8]) + (B_mat[1,1] * U_hor4[1] + B_mat[1,2] * U_hor4[2] + B_mat[1,3] * U_hor4[3] + B_mat[1,4] * U_hor4[4] + B_mat[1,5] * U_hor4[5] + B_mat[1,6] * U_hor4[6]);
    E_hor4[1] := X_hor4[1] - x_ref[1];
    X_hor4[2] := (A_mat[2,1] * X_hor3[1] + A_mat[2,2] * X_hor3[2] + A_mat[2,3] * X_hor3[3] + A_mat[2,4] * X_hor3[4] + A_mat[2,5] * X_hor3[5] + A_mat[2,6] * X_hor3[6] + A_mat[2,7] * X_hor3[7] + A_mat[2,8] * X_hor3[8]) + (B_mat[2,1] * U_hor4[1] + B_mat[2,2] * U_hor4[2] + B_mat[2,3] * U_hor4[3] + B_mat[2,4] * U_hor4[4] + B_mat[2,5] * U_hor4[5] + B_mat[2,6] * U_hor4[6]);
    E_hor4[2] := X_hor4[2] - x_ref[2];
    X_hor4[3] := (A_mat[3,1] * X_hor3[1] + A_mat[3,2] * X_hor3[2] + A_mat[3,3] * X_hor3[3] + A_mat[3,4] * X_hor3[4] + A_mat[3,5] * X_hor3[5] + A_mat[3,6] * X_hor3[6] + A_mat[3,7] * X_hor3[7] + A_mat[3,8] * X_hor3[8]) + (B_mat[3,1] * U_hor4[1] + B_mat[3,2] * U_hor4[2] + B_mat[3,3] * U_hor4[3] + B_mat[3,4] * U_hor4[4] + B_mat[3,5] * U_hor4[5] + B_mat[3,6] * U_hor4[6]);
    E_hor4[3] := X_hor4[3] - x_ref[3];
    X_hor4[4] := (A_mat[4,1] * X_hor3[1] + A_mat[4,2] * X_hor3[2] + A_mat[4,3] * X_hor3[3] + A_mat[4,4] * X_hor3[4] + A_mat[4,5] * X_hor3[5] + A_mat[4,6] * X_hor3[6] + A_mat[4,7] * X_hor3[7] + A_mat[4,8] * X_hor3[8]) + (B_mat[4,1] * U_hor4[1] + B_mat[4,2] * U_hor4[2] + B_mat[4,3] * U_hor4[3] + B_mat[4,4] * U_hor4[4] + B_mat[4,5] * U_hor4[5] + B_mat[4,6] * U_hor4[6]);
    E_hor4[4] := X_hor4[4] - x_ref[4];
    X_hor4[5] := (A_mat[5,1] * X_hor3[1] + A_mat[5,2] * X_hor3[2] + A_mat[5,3] * X_hor3[3] + A_mat[5,4] * X_hor3[4] + A_mat[5,5] * X_hor3[5] + A_mat[5,6] * X_hor3[6] + A_mat[5,7] * X_hor3[7] + A_mat[5,8] * X_hor3[8]) + (B_mat[5,1] * U_hor4[1] + B_mat[5,2] * U_hor4[2] + B_mat[5,3] * U_hor4[3] + B_mat[5,4] * U_hor4[4] + B_mat[5,5] * U_hor4[5] + B_mat[5,6] * U_hor4[6]);
    E_hor4[5] := X_hor4[5] - x_ref[5];
    X_hor4[6] := (A_mat[6,1] * X_hor3[1] + A_mat[6,2] * X_hor3[2] + A_mat[6,3] * X_hor3[3] + A_mat[6,4] * X_hor3[4] + A_mat[6,5] * X_hor3[5] + A_mat[6,6] * X_hor3[6] + A_mat[6,7] * X_hor3[7] + A_mat[6,8] * X_hor3[8]) + (B_mat[6,1] * U_hor4[1] + B_mat[6,2] * U_hor4[2] + B_mat[6,3] * U_hor4[3] + B_mat[6,4] * U_hor4[4] + B_mat[6,5] * U_hor4[5] + B_mat[6,6] * U_hor4[6]);
    E_hor4[6] := X_hor4[6] - x_ref[6];
    X_hor4[7] := (A_mat[7,1] * X_hor3[1] + A_mat[7,2] * X_hor3[2] + A_mat[7,3] * X_hor3[3] + A_mat[7,4] * X_hor3[4] + A_mat[7,5] * X_hor3[5] + A_mat[7,6] * X_hor3[6] + A_mat[7,7] * X_hor3[7] + A_mat[7,8] * X_hor3[8]) + (B_mat[7,1] * U_hor4[1] + B_mat[7,2] * U_hor4[2] + B_mat[7,3] * U_hor4[3] + B_mat[7,4] * U_hor4[4] + B_mat[7,5] * U_hor4[5] + B_mat[7,6] * U_hor4[6]);
    E_hor4[7] := X_hor4[7] - x_ref[7];
    X_hor4[8] := (A_mat[8,1] * X_hor3[1] + A_mat[8,2] * X_hor3[2] + A_mat[8,3] * X_hor3[3] + A_mat[8,4] * X_hor3[4] + A_mat[8,5] * X_hor3[5] + A_mat[8,6] * X_hor3[6] + A_mat[8,7] * X_hor3[7] + A_mat[8,8] * X_hor3[8]) + (B_mat[8,1] * U_hor4[1] + B_mat[8,2] * U_hor4[2] + B_mat[8,3] * U_hor4[3] + B_mat[8,4] * U_hor4[4] + B_mat[8,5] * U_hor4[5] + B_mat[8,6] * U_hor4[6]);
    E_hor4[8] := X_hor4[8] - x_ref[8];

    (* Horizon Step k = 5: State Forward Propagation X_hor5 = A*X_hor4 + B*U_hor5 *)
    X_hor5[1] := (A_mat[1,1] * X_hor4[1] + A_mat[1,2] * X_hor4[2] + A_mat[1,3] * X_hor4[3] + A_mat[1,4] * X_hor4[4] + A_mat[1,5] * X_hor4[5] + A_mat[1,6] * X_hor4[6] + A_mat[1,7] * X_hor4[7] + A_mat[1,8] * X_hor4[8]) + (B_mat[1,1] * U_hor5[1] + B_mat[1,2] * U_hor5[2] + B_mat[1,3] * U_hor5[3] + B_mat[1,4] * U_hor5[4] + B_mat[1,5] * U_hor5[5] + B_mat[1,6] * U_hor5[6]);
    E_hor5[1] := X_hor5[1] - x_ref[1];
    X_hor5[2] := (A_mat[2,1] * X_hor4[1] + A_mat[2,2] * X_hor4[2] + A_mat[2,3] * X_hor4[3] + A_mat[2,4] * X_hor4[4] + A_mat[2,5] * X_hor4[5] + A_mat[2,6] * X_hor4[6] + A_mat[2,7] * X_hor4[7] + A_mat[2,8] * X_hor4[8]) + (B_mat[2,1] * U_hor5[1] + B_mat[2,2] * U_hor5[2] + B_mat[2,3] * U_hor5[3] + B_mat[2,4] * U_hor5[4] + B_mat[2,5] * U_hor5[5] + B_mat[2,6] * U_hor5[6]);
    E_hor5[2] := X_hor5[2] - x_ref[2];
    X_hor5[3] := (A_mat[3,1] * X_hor4[1] + A_mat[3,2] * X_hor4[2] + A_mat[3,3] * X_hor4[3] + A_mat[3,4] * X_hor4[4] + A_mat[3,5] * X_hor4[5] + A_mat[3,6] * X_hor4[6] + A_mat[3,7] * X_hor4[7] + A_mat[3,8] * X_hor4[8]) + (B_mat[3,1] * U_hor5[1] + B_mat[3,2] * U_hor5[2] + B_mat[3,3] * U_hor5[3] + B_mat[3,4] * U_hor5[4] + B_mat[3,5] * U_hor5[5] + B_mat[3,6] * U_hor5[6]);
    E_hor5[3] := X_hor5[3] - x_ref[3];
    X_hor5[4] := (A_mat[4,1] * X_hor4[1] + A_mat[4,2] * X_hor4[2] + A_mat[4,3] * X_hor4[3] + A_mat[4,4] * X_hor4[4] + A_mat[4,5] * X_hor4[5] + A_mat[4,6] * X_hor4[6] + A_mat[4,7] * X_hor4[7] + A_mat[4,8] * X_hor4[8]) + (B_mat[4,1] * U_hor5[1] + B_mat[4,2] * U_hor5[2] + B_mat[4,3] * U_hor5[3] + B_mat[4,4] * U_hor5[4] + B_mat[4,5] * U_hor5[5] + B_mat[4,6] * U_hor5[6]);
    E_hor5[4] := X_hor5[4] - x_ref[4];
    X_hor5[5] := (A_mat[5,1] * X_hor4[1] + A_mat[5,2] * X_hor4[2] + A_mat[5,3] * X_hor4[3] + A_mat[5,4] * X_hor4[4] + A_mat[5,5] * X_hor4[5] + A_mat[5,6] * X_hor4[6] + A_mat[5,7] * X_hor4[7] + A_mat[5,8] * X_hor4[8]) + (B_mat[5,1] * U_hor5[1] + B_mat[5,2] * U_hor5[2] + B_mat[5,3] * U_hor5[3] + B_mat[5,4] * U_hor5[4] + B_mat[5,5] * U_hor5[5] + B_mat[5,6] * U_hor5[6]);
    E_hor5[5] := X_hor5[5] - x_ref[5];
    X_hor5[6] := (A_mat[6,1] * X_hor4[1] + A_mat[6,2] * X_hor4[2] + A_mat[6,3] * X_hor4[3] + A_mat[6,4] * X_hor4[4] + A_mat[6,5] * X_hor4[5] + A_mat[6,6] * X_hor4[6] + A_mat[6,7] * X_hor4[7] + A_mat[6,8] * X_hor4[8]) + (B_mat[6,1] * U_hor5[1] + B_mat[6,2] * U_hor5[2] + B_mat[6,3] * U_hor5[3] + B_mat[6,4] * U_hor5[4] + B_mat[6,5] * U_hor5[5] + B_mat[6,6] * U_hor5[6]);
    E_hor5[6] := X_hor5[6] - x_ref[6];
    X_hor5[7] := (A_mat[7,1] * X_hor4[1] + A_mat[7,2] * X_hor4[2] + A_mat[7,3] * X_hor4[3] + A_mat[7,4] * X_hor4[4] + A_mat[7,5] * X_hor4[5] + A_mat[7,6] * X_hor4[6] + A_mat[7,7] * X_hor4[7] + A_mat[7,8] * X_hor4[8]) + (B_mat[7,1] * U_hor5[1] + B_mat[7,2] * U_hor5[2] + B_mat[7,3] * U_hor5[3] + B_mat[7,4] * U_hor5[4] + B_mat[7,5] * U_hor5[5] + B_mat[7,6] * U_hor5[6]);
    E_hor5[7] := X_hor5[7] - x_ref[7];
    X_hor5[8] := (A_mat[8,1] * X_hor4[1] + A_mat[8,2] * X_hor4[2] + A_mat[8,3] * X_hor4[3] + A_mat[8,4] * X_hor4[4] + A_mat[8,5] * X_hor4[5] + A_mat[8,6] * X_hor4[6] + A_mat[8,7] * X_hor4[7] + A_mat[8,8] * X_hor4[8]) + (B_mat[8,1] * U_hor5[1] + B_mat[8,2] * U_hor5[2] + B_mat[8,3] * U_hor5[3] + B_mat[8,4] * U_hor5[4] + B_mat[8,5] * U_hor5[5] + B_mat[8,6] * U_hor5[6]);
    E_hor5[8] := X_hor5[8] - x_ref[8];

    (* Horizon Step k = 6: State Forward Propagation X_hor6 = A*X_hor5 + B*U_hor6 *)
    X_hor6[1] := (A_mat[1,1] * X_hor5[1] + A_mat[1,2] * X_hor5[2] + A_mat[1,3] * X_hor5[3] + A_mat[1,4] * X_hor5[4] + A_mat[1,5] * X_hor5[5] + A_mat[1,6] * X_hor5[6] + A_mat[1,7] * X_hor5[7] + A_mat[1,8] * X_hor5[8]) + (B_mat[1,1] * U_hor6[1] + B_mat[1,2] * U_hor6[2] + B_mat[1,3] * U_hor6[3] + B_mat[1,4] * U_hor6[4] + B_mat[1,5] * U_hor6[5] + B_mat[1,6] * U_hor6[6]);
    E_hor6[1] := X_hor6[1] - x_ref[1];
    X_hor6[2] := (A_mat[2,1] * X_hor5[1] + A_mat[2,2] * X_hor5[2] + A_mat[2,3] * X_hor5[3] + A_mat[2,4] * X_hor5[4] + A_mat[2,5] * X_hor5[5] + A_mat[2,6] * X_hor5[6] + A_mat[2,7] * X_hor5[7] + A_mat[2,8] * X_hor5[8]) + (B_mat[2,1] * U_hor6[1] + B_mat[2,2] * U_hor6[2] + B_mat[2,3] * U_hor6[3] + B_mat[2,4] * U_hor6[4] + B_mat[2,5] * U_hor6[5] + B_mat[2,6] * U_hor6[6]);
    E_hor6[2] := X_hor6[2] - x_ref[2];
    X_hor6[3] := (A_mat[3,1] * X_hor5[1] + A_mat[3,2] * X_hor5[2] + A_mat[3,3] * X_hor5[3] + A_mat[3,4] * X_hor5[4] + A_mat[3,5] * X_hor5[5] + A_mat[3,6] * X_hor5[6] + A_mat[3,7] * X_hor5[7] + A_mat[3,8] * X_hor5[8]) + (B_mat[3,1] * U_hor6[1] + B_mat[3,2] * U_hor6[2] + B_mat[3,3] * U_hor6[3] + B_mat[3,4] * U_hor6[4] + B_mat[3,5] * U_hor6[5] + B_mat[3,6] * U_hor6[6]);
    E_hor6[3] := X_hor6[3] - x_ref[3];
    X_hor6[4] := (A_mat[4,1] * X_hor5[1] + A_mat[4,2] * X_hor5[2] + A_mat[4,3] * X_hor5[3] + A_mat[4,4] * X_hor5[4] + A_mat[4,5] * X_hor5[5] + A_mat[4,6] * X_hor5[6] + A_mat[4,7] * X_hor5[7] + A_mat[4,8] * X_hor5[8]) + (B_mat[4,1] * U_hor6[1] + B_mat[4,2] * U_hor6[2] + B_mat[4,3] * U_hor6[3] + B_mat[4,4] * U_hor6[4] + B_mat[4,5] * U_hor6[5] + B_mat[4,6] * U_hor6[6]);
    E_hor6[4] := X_hor6[4] - x_ref[4];
    X_hor6[5] := (A_mat[5,1] * X_hor5[1] + A_mat[5,2] * X_hor5[2] + A_mat[5,3] * X_hor5[3] + A_mat[5,4] * X_hor5[4] + A_mat[5,5] * X_hor5[5] + A_mat[5,6] * X_hor5[6] + A_mat[5,7] * X_hor5[7] + A_mat[5,8] * X_hor5[8]) + (B_mat[5,1] * U_hor6[1] + B_mat[5,2] * U_hor6[2] + B_mat[5,3] * U_hor6[3] + B_mat[5,4] * U_hor6[4] + B_mat[5,5] * U_hor6[5] + B_mat[5,6] * U_hor6[6]);
    E_hor6[5] := X_hor6[5] - x_ref[5];
    X_hor6[6] := (A_mat[6,1] * X_hor5[1] + A_mat[6,2] * X_hor5[2] + A_mat[6,3] * X_hor5[3] + A_mat[6,4] * X_hor5[4] + A_mat[6,5] * X_hor5[5] + A_mat[6,6] * X_hor5[6] + A_mat[6,7] * X_hor5[7] + A_mat[6,8] * X_hor5[8]) + (B_mat[6,1] * U_hor6[1] + B_mat[6,2] * U_hor6[2] + B_mat[6,3] * U_hor6[3] + B_mat[6,4] * U_hor6[4] + B_mat[6,5] * U_hor6[5] + B_mat[6,6] * U_hor6[6]);
    E_hor6[6] := X_hor6[6] - x_ref[6];
    X_hor6[7] := (A_mat[7,1] * X_hor5[1] + A_mat[7,2] * X_hor5[2] + A_mat[7,3] * X_hor5[3] + A_mat[7,4] * X_hor5[4] + A_mat[7,5] * X_hor5[5] + A_mat[7,6] * X_hor5[6] + A_mat[7,7] * X_hor5[7] + A_mat[7,8] * X_hor5[8]) + (B_mat[7,1] * U_hor6[1] + B_mat[7,2] * U_hor6[2] + B_mat[7,3] * U_hor6[3] + B_mat[7,4] * U_hor6[4] + B_mat[7,5] * U_hor6[5] + B_mat[7,6] * U_hor6[6]);
    E_hor6[7] := X_hor6[7] - x_ref[7];
    X_hor6[8] := (A_mat[8,1] * X_hor5[1] + A_mat[8,2] * X_hor5[2] + A_mat[8,3] * X_hor5[3] + A_mat[8,4] * X_hor5[4] + A_mat[8,5] * X_hor5[5] + A_mat[8,6] * X_hor5[6] + A_mat[8,7] * X_hor5[7] + A_mat[8,8] * X_hor5[8]) + (B_mat[8,1] * U_hor6[1] + B_mat[8,2] * U_hor6[2] + B_mat[8,3] * U_hor6[3] + B_mat[8,4] * U_hor6[4] + B_mat[8,5] * U_hor6[5] + B_mat[8,6] * U_hor6[6]);
    E_hor6[8] := X_hor6[8] - x_ref[8];

    (* Horizon Step k = 7: State Forward Propagation X_hor7 = A*X_hor6 + B*U_hor7 *)
    X_hor7[1] := (A_mat[1,1] * X_hor6[1] + A_mat[1,2] * X_hor6[2] + A_mat[1,3] * X_hor6[3] + A_mat[1,4] * X_hor6[4] + A_mat[1,5] * X_hor6[5] + A_mat[1,6] * X_hor6[6] + A_mat[1,7] * X_hor6[7] + A_mat[1,8] * X_hor6[8]) + (B_mat[1,1] * U_hor7[1] + B_mat[1,2] * U_hor7[2] + B_mat[1,3] * U_hor7[3] + B_mat[1,4] * U_hor7[4] + B_mat[1,5] * U_hor7[5] + B_mat[1,6] * U_hor7[6]);
    E_hor7[1] := X_hor7[1] - x_ref[1];
    X_hor7[2] := (A_mat[2,1] * X_hor6[1] + A_mat[2,2] * X_hor6[2] + A_mat[2,3] * X_hor6[3] + A_mat[2,4] * X_hor6[4] + A_mat[2,5] * X_hor6[5] + A_mat[2,6] * X_hor6[6] + A_mat[2,7] * X_hor6[7] + A_mat[2,8] * X_hor6[8]) + (B_mat[2,1] * U_hor7[1] + B_mat[2,2] * U_hor7[2] + B_mat[2,3] * U_hor7[3] + B_mat[2,4] * U_hor7[4] + B_mat[2,5] * U_hor7[5] + B_mat[2,6] * U_hor7[6]);
    E_hor7[2] := X_hor7[2] - x_ref[2];
    X_hor7[3] := (A_mat[3,1] * X_hor6[1] + A_mat[3,2] * X_hor6[2] + A_mat[3,3] * X_hor6[3] + A_mat[3,4] * X_hor6[4] + A_mat[3,5] * X_hor6[5] + A_mat[3,6] * X_hor6[6] + A_mat[3,7] * X_hor6[7] + A_mat[3,8] * X_hor6[8]) + (B_mat[3,1] * U_hor7[1] + B_mat[3,2] * U_hor7[2] + B_mat[3,3] * U_hor7[3] + B_mat[3,4] * U_hor7[4] + B_mat[3,5] * U_hor7[5] + B_mat[3,6] * U_hor7[6]);
    E_hor7[3] := X_hor7[3] - x_ref[3];
    X_hor7[4] := (A_mat[4,1] * X_hor6[1] + A_mat[4,2] * X_hor6[2] + A_mat[4,3] * X_hor6[3] + A_mat[4,4] * X_hor6[4] + A_mat[4,5] * X_hor6[5] + A_mat[4,6] * X_hor6[6] + A_mat[4,7] * X_hor6[7] + A_mat[4,8] * X_hor6[8]) + (B_mat[4,1] * U_hor7[1] + B_mat[4,2] * U_hor7[2] + B_mat[4,3] * U_hor7[3] + B_mat[4,4] * U_hor7[4] + B_mat[4,5] * U_hor7[5] + B_mat[4,6] * U_hor7[6]);
    E_hor7[4] := X_hor7[4] - x_ref[4];
    X_hor7[5] := (A_mat[5,1] * X_hor6[1] + A_mat[5,2] * X_hor6[2] + A_mat[5,3] * X_hor6[3] + A_mat[5,4] * X_hor6[4] + A_mat[5,5] * X_hor6[5] + A_mat[5,6] * X_hor6[6] + A_mat[5,7] * X_hor6[7] + A_mat[5,8] * X_hor6[8]) + (B_mat[5,1] * U_hor7[1] + B_mat[5,2] * U_hor7[2] + B_mat[5,3] * U_hor7[3] + B_mat[5,4] * U_hor7[4] + B_mat[5,5] * U_hor7[5] + B_mat[5,6] * U_hor7[6]);
    E_hor7[5] := X_hor7[5] - x_ref[5];
    X_hor7[6] := (A_mat[6,1] * X_hor6[1] + A_mat[6,2] * X_hor6[2] + A_mat[6,3] * X_hor6[3] + A_mat[6,4] * X_hor6[4] + A_mat[6,5] * X_hor6[5] + A_mat[6,6] * X_hor6[6] + A_mat[6,7] * X_hor6[7] + A_mat[6,8] * X_hor6[8]) + (B_mat[6,1] * U_hor7[1] + B_mat[6,2] * U_hor7[2] + B_mat[6,3] * U_hor7[3] + B_mat[6,4] * U_hor7[4] + B_mat[6,5] * U_hor7[5] + B_mat[6,6] * U_hor7[6]);
    E_hor7[6] := X_hor7[6] - x_ref[6];
    X_hor7[7] := (A_mat[7,1] * X_hor6[1] + A_mat[7,2] * X_hor6[2] + A_mat[7,3] * X_hor6[3] + A_mat[7,4] * X_hor6[4] + A_mat[7,5] * X_hor6[5] + A_mat[7,6] * X_hor6[6] + A_mat[7,7] * X_hor6[7] + A_mat[7,8] * X_hor6[8]) + (B_mat[7,1] * U_hor7[1] + B_mat[7,2] * U_hor7[2] + B_mat[7,3] * U_hor7[3] + B_mat[7,4] * U_hor7[4] + B_mat[7,5] * U_hor7[5] + B_mat[7,6] * U_hor7[6]);
    E_hor7[7] := X_hor7[7] - x_ref[7];
    X_hor7[8] := (A_mat[8,1] * X_hor6[1] + A_mat[8,2] * X_hor6[2] + A_mat[8,3] * X_hor6[3] + A_mat[8,4] * X_hor6[4] + A_mat[8,5] * X_hor6[5] + A_mat[8,6] * X_hor6[6] + A_mat[8,7] * X_hor6[7] + A_mat[8,8] * X_hor6[8]) + (B_mat[8,1] * U_hor7[1] + B_mat[8,2] * U_hor7[2] + B_mat[8,3] * U_hor7[3] + B_mat[8,4] * U_hor7[4] + B_mat[8,5] * U_hor7[5] + B_mat[8,6] * U_hor7[6]);
    E_hor7[8] := X_hor7[8] - x_ref[8];

    (* Horizon Step k = 8: State Forward Propagation X_hor8 = A*X_hor7 + B*U_hor8 *)
    X_hor8[1] := (A_mat[1,1] * X_hor7[1] + A_mat[1,2] * X_hor7[2] + A_mat[1,3] * X_hor7[3] + A_mat[1,4] * X_hor7[4] + A_mat[1,5] * X_hor7[5] + A_mat[1,6] * X_hor7[6] + A_mat[1,7] * X_hor7[7] + A_mat[1,8] * X_hor7[8]) + (B_mat[1,1] * U_hor8[1] + B_mat[1,2] * U_hor8[2] + B_mat[1,3] * U_hor8[3] + B_mat[1,4] * U_hor8[4] + B_mat[1,5] * U_hor8[5] + B_mat[1,6] * U_hor8[6]);
    E_hor8[1] := X_hor8[1] - x_ref[1];
    X_hor8[2] := (A_mat[2,1] * X_hor7[1] + A_mat[2,2] * X_hor7[2] + A_mat[2,3] * X_hor7[3] + A_mat[2,4] * X_hor7[4] + A_mat[2,5] * X_hor7[5] + A_mat[2,6] * X_hor7[6] + A_mat[2,7] * X_hor7[7] + A_mat[2,8] * X_hor7[8]) + (B_mat[2,1] * U_hor8[1] + B_mat[2,2] * U_hor8[2] + B_mat[2,3] * U_hor8[3] + B_mat[2,4] * U_hor8[4] + B_mat[2,5] * U_hor8[5] + B_mat[2,6] * U_hor8[6]);
    E_hor8[2] := X_hor8[2] - x_ref[2];
    X_hor8[3] := (A_mat[3,1] * X_hor7[1] + A_mat[3,2] * X_hor7[2] + A_mat[3,3] * X_hor7[3] + A_mat[3,4] * X_hor7[4] + A_mat[3,5] * X_hor7[5] + A_mat[3,6] * X_hor7[6] + A_mat[3,7] * X_hor7[7] + A_mat[3,8] * X_hor7[8]) + (B_mat[3,1] * U_hor8[1] + B_mat[3,2] * U_hor8[2] + B_mat[3,3] * U_hor8[3] + B_mat[3,4] * U_hor8[4] + B_mat[3,5] * U_hor8[5] + B_mat[3,6] * U_hor8[6]);
    E_hor8[3] := X_hor8[3] - x_ref[3];
    X_hor8[4] := (A_mat[4,1] * X_hor7[1] + A_mat[4,2] * X_hor7[2] + A_mat[4,3] * X_hor7[3] + A_mat[4,4] * X_hor7[4] + A_mat[4,5] * X_hor7[5] + A_mat[4,6] * X_hor7[6] + A_mat[4,7] * X_hor7[7] + A_mat[4,8] * X_hor7[8]) + (B_mat[4,1] * U_hor8[1] + B_mat[4,2] * U_hor8[2] + B_mat[4,3] * U_hor8[3] + B_mat[4,4] * U_hor8[4] + B_mat[4,5] * U_hor8[5] + B_mat[4,6] * U_hor8[6]);
    E_hor8[4] := X_hor8[4] - x_ref[4];
    X_hor8[5] := (A_mat[5,1] * X_hor7[1] + A_mat[5,2] * X_hor7[2] + A_mat[5,3] * X_hor7[3] + A_mat[5,4] * X_hor7[4] + A_mat[5,5] * X_hor7[5] + A_mat[5,6] * X_hor7[6] + A_mat[5,7] * X_hor7[7] + A_mat[5,8] * X_hor7[8]) + (B_mat[5,1] * U_hor8[1] + B_mat[5,2] * U_hor8[2] + B_mat[5,3] * U_hor8[3] + B_mat[5,4] * U_hor8[4] + B_mat[5,5] * U_hor8[5] + B_mat[5,6] * U_hor8[6]);
    E_hor8[5] := X_hor8[5] - x_ref[5];
    X_hor8[6] := (A_mat[6,1] * X_hor7[1] + A_mat[6,2] * X_hor7[2] + A_mat[6,3] * X_hor7[3] + A_mat[6,4] * X_hor7[4] + A_mat[6,5] * X_hor7[5] + A_mat[6,6] * X_hor7[6] + A_mat[6,7] * X_hor7[7] + A_mat[6,8] * X_hor7[8]) + (B_mat[6,1] * U_hor8[1] + B_mat[6,2] * U_hor8[2] + B_mat[6,3] * U_hor8[3] + B_mat[6,4] * U_hor8[4] + B_mat[6,5] * U_hor8[5] + B_mat[6,6] * U_hor8[6]);
    E_hor8[6] := X_hor8[6] - x_ref[6];
    X_hor8[7] := (A_mat[7,1] * X_hor7[1] + A_mat[7,2] * X_hor7[2] + A_mat[7,3] * X_hor7[3] + A_mat[7,4] * X_hor7[4] + A_mat[7,5] * X_hor7[5] + A_mat[7,6] * X_hor7[6] + A_mat[7,7] * X_hor7[7] + A_mat[7,8] * X_hor7[8]) + (B_mat[7,1] * U_hor8[1] + B_mat[7,2] * U_hor8[2] + B_mat[7,3] * U_hor8[3] + B_mat[7,4] * U_hor8[4] + B_mat[7,5] * U_hor8[5] + B_mat[7,6] * U_hor8[6]);
    E_hor8[7] := X_hor8[7] - x_ref[7];
    X_hor8[8] := (A_mat[8,1] * X_hor7[1] + A_mat[8,2] * X_hor7[2] + A_mat[8,3] * X_hor7[3] + A_mat[8,4] * X_hor7[4] + A_mat[8,5] * X_hor7[5] + A_mat[8,6] * X_hor7[6] + A_mat[8,7] * X_hor7[7] + A_mat[8,8] * X_hor7[8]) + (B_mat[8,1] * U_hor8[1] + B_mat[8,2] * U_hor8[2] + B_mat[8,3] * U_hor8[3] + B_mat[8,4] * U_hor8[4] + B_mat[8,5] * U_hor8[5] + B_mat[8,6] * U_hor8[6]);
    E_hor8[8] := X_hor8[8] - x_ref[8];

(* Terminal Adjoint Co-State Lam8 = P_term * E_hor8 (Explicit 8x8 Product) *)
Lam8[1] := P_term[1,1] * E_hor8[1] + P_term[1,2] * E_hor8[2] + P_term[1,3] * E_hor8[3] + P_term[1,4] * E_hor8[4] + P_term[1,5] * E_hor8[5] + P_term[1,6] * E_hor8[6] + P_term[1,7] * E_hor8[7] + P_term[1,8] * E_hor8[8];
Lam8[2] := P_term[2,1] * E_hor8[1] + P_term[2,2] * E_hor8[2] + P_term[2,3] * E_hor8[3] + P_term[2,4] * E_hor8[4] + P_term[2,5] * E_hor8[5] + P_term[2,6] * E_hor8[6] + P_term[2,7] * E_hor8[7] + P_term[2,8] * E_hor8[8];
Lam8[3] := P_term[3,1] * E_hor8[1] + P_term[3,2] * E_hor8[2] + P_term[3,3] * E_hor8[3] + P_term[3,4] * E_hor8[4] + P_term[3,5] * E_hor8[5] + P_term[3,6] * E_hor8[6] + P_term[3,7] * E_hor8[7] + P_term[3,8] * E_hor8[8];
Lam8[4] := P_term[4,1] * E_hor8[1] + P_term[4,2] * E_hor8[2] + P_term[4,3] * E_hor8[3] + P_term[4,4] * E_hor8[4] + P_term[4,5] * E_hor8[5] + P_term[4,6] * E_hor8[6] + P_term[4,7] * E_hor8[7] + P_term[4,8] * E_hor8[8];
Lam8[5] := P_term[5,1] * E_hor8[1] + P_term[5,2] * E_hor8[2] + P_term[5,3] * E_hor8[3] + P_term[5,4] * E_hor8[4] + P_term[5,5] * E_hor8[5] + P_term[5,6] * E_hor8[6] + P_term[5,7] * E_hor8[7] + P_term[5,8] * E_hor8[8];
Lam8[6] := P_term[6,1] * E_hor8[1] + P_term[6,2] * E_hor8[2] + P_term[6,3] * E_hor8[3] + P_term[6,4] * E_hor8[4] + P_term[6,5] * E_hor8[5] + P_term[6,6] * E_hor8[6] + P_term[6,7] * E_hor8[7] + P_term[6,8] * E_hor8[8];
Lam8[7] := P_term[7,1] * E_hor8[1] + P_term[7,2] * E_hor8[2] + P_term[7,3] * E_hor8[3] + P_term[7,4] * E_hor8[4] + P_term[7,5] * E_hor8[5] + P_term[7,6] * E_hor8[6] + P_term[7,7] * E_hor8[7] + P_term[7,8] * E_hor8[8];
Lam8[8] := P_term[8,1] * E_hor8[1] + P_term[8,2] * E_hor8[2] + P_term[8,3] * E_hor8[3] + P_term[8,4] * E_hor8[4] + P_term[8,5] * E_hor8[5] + P_term[8,6] * E_hor8[6] + P_term[8,7] * E_hor8[7] + P_term[8,8] * E_hor8[8];

    (* Adjoint Co-State Sweep Step k = 8: Lam8 = Q*E_hor8 + A^T * Lam8 *)
    Lam8[1] := Q_diag[1] * E_hor8[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam8[2] := Q_diag[2] * E_hor8[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam8[3] := Q_diag[3] * E_hor8[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam8[4] := Q_diag[4] * E_hor8[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam8[5] := Q_diag[5] * E_hor8[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam8[6] := Q_diag[6] * E_hor8[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam8[7] := Q_diag[7] * E_hor8[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam8[8] := Q_diag[8] * E_hor8[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 8 *)
    GradU8[1] := R_diag[1] * (U_hor8[1] - U_hor7[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor8[1] - rMPC_StepAlpha * GradU8[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor7[1], du_max[1]);
    U_hor8[1] := LIMIT(u_min[1], U_hor7[1] + rMPC_DeltaU, u_max[1]);
    GradU8[2] := R_diag[2] * (U_hor8[2] - U_hor7[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor8[2] - rMPC_StepAlpha * GradU8[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor7[2], du_max[2]);
    U_hor8[2] := LIMIT(u_min[2], U_hor7[2] + rMPC_DeltaU, u_max[2]);
    GradU8[3] := R_diag[3] * (U_hor8[3] - U_hor7[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor8[3] - rMPC_StepAlpha * GradU8[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor7[3], du_max[3]);
    U_hor8[3] := LIMIT(u_min[3], U_hor7[3] + rMPC_DeltaU, u_max[3]);
    GradU8[4] := R_diag[4] * (U_hor8[4] - U_hor7[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor8[4] - rMPC_StepAlpha * GradU8[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor7[4], du_max[4]);
    U_hor8[4] := LIMIT(u_min[4], U_hor7[4] + rMPC_DeltaU, u_max[4]);
    GradU8[5] := R_diag[5] * (U_hor8[5] - U_hor7[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor8[5] - rMPC_StepAlpha * GradU8[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor7[5], du_max[5]);
    U_hor8[5] := LIMIT(u_min[5], U_hor7[5] + rMPC_DeltaU, u_max[5]);
    GradU8[6] := R_diag[6] * (U_hor8[6] - U_hor7[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor8[6] - rMPC_StepAlpha * GradU8[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor7[6], du_max[6]);
    U_hor8[6] := LIMIT(u_min[6], U_hor7[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 7: Lam7 = Q*E_hor7 + A^T * Lam8 *)
    Lam7[1] := Q_diag[1] * E_hor7[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam7[2] := Q_diag[2] * E_hor7[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam7[3] := Q_diag[3] * E_hor7[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam7[4] := Q_diag[4] * E_hor7[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam7[5] := Q_diag[5] * E_hor7[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam7[6] := Q_diag[6] * E_hor7[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam7[7] := Q_diag[7] * E_hor7[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam7[8] := Q_diag[8] * E_hor7[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 7 *)
    GradU7[1] := R_diag[1] * (U_hor7[1] - U_hor6[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor7[1] - rMPC_StepAlpha * GradU7[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor6[1], du_max[1]);
    U_hor7[1] := LIMIT(u_min[1], U_hor6[1] + rMPC_DeltaU, u_max[1]);
    GradU7[2] := R_diag[2] * (U_hor7[2] - U_hor6[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor7[2] - rMPC_StepAlpha * GradU7[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor6[2], du_max[2]);
    U_hor7[2] := LIMIT(u_min[2], U_hor6[2] + rMPC_DeltaU, u_max[2]);
    GradU7[3] := R_diag[3] * (U_hor7[3] - U_hor6[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor7[3] - rMPC_StepAlpha * GradU7[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor6[3], du_max[3]);
    U_hor7[3] := LIMIT(u_min[3], U_hor6[3] + rMPC_DeltaU, u_max[3]);
    GradU7[4] := R_diag[4] * (U_hor7[4] - U_hor6[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor7[4] - rMPC_StepAlpha * GradU7[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor6[4], du_max[4]);
    U_hor7[4] := LIMIT(u_min[4], U_hor6[4] + rMPC_DeltaU, u_max[4]);
    GradU7[5] := R_diag[5] * (U_hor7[5] - U_hor6[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor7[5] - rMPC_StepAlpha * GradU7[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor6[5], du_max[5]);
    U_hor7[5] := LIMIT(u_min[5], U_hor6[5] + rMPC_DeltaU, u_max[5]);
    GradU7[6] := R_diag[6] * (U_hor7[6] - U_hor6[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor7[6] - rMPC_StepAlpha * GradU7[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor6[6], du_max[6]);
    U_hor7[6] := LIMIT(u_min[6], U_hor6[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 6: Lam6 = Q*E_hor6 + A^T * Lam7 *)
    Lam6[1] := Q_diag[1] * E_hor6[1] + (A_mat[1,1] * Lam7[1] + A_mat[2,1] * Lam7[2] + A_mat[3,1] * Lam7[3] + A_mat[4,1] * Lam7[4] + A_mat[5,1] * Lam7[5] + A_mat[6,1] * Lam7[6] + A_mat[7,1] * Lam7[7] + A_mat[8,1] * Lam7[8]);
    Lam6[2] := Q_diag[2] * E_hor6[2] + (A_mat[1,2] * Lam7[1] + A_mat[2,2] * Lam7[2] + A_mat[3,2] * Lam7[3] + A_mat[4,2] * Lam7[4] + A_mat[5,2] * Lam7[5] + A_mat[6,2] * Lam7[6] + A_mat[7,2] * Lam7[7] + A_mat[8,2] * Lam7[8]);
    Lam6[3] := Q_diag[3] * E_hor6[3] + (A_mat[1,3] * Lam7[1] + A_mat[2,3] * Lam7[2] + A_mat[3,3] * Lam7[3] + A_mat[4,3] * Lam7[4] + A_mat[5,3] * Lam7[5] + A_mat[6,3] * Lam7[6] + A_mat[7,3] * Lam7[7] + A_mat[8,3] * Lam7[8]);
    Lam6[4] := Q_diag[4] * E_hor6[4] + (A_mat[1,4] * Lam7[1] + A_mat[2,4] * Lam7[2] + A_mat[3,4] * Lam7[3] + A_mat[4,4] * Lam7[4] + A_mat[5,4] * Lam7[5] + A_mat[6,4] * Lam7[6] + A_mat[7,4] * Lam7[7] + A_mat[8,4] * Lam7[8]);
    Lam6[5] := Q_diag[5] * E_hor6[5] + (A_mat[1,5] * Lam7[1] + A_mat[2,5] * Lam7[2] + A_mat[3,5] * Lam7[3] + A_mat[4,5] * Lam7[4] + A_mat[5,5] * Lam7[5] + A_mat[6,5] * Lam7[6] + A_mat[7,5] * Lam7[7] + A_mat[8,5] * Lam7[8]);
    Lam6[6] := Q_diag[6] * E_hor6[6] + (A_mat[1,6] * Lam7[1] + A_mat[2,6] * Lam7[2] + A_mat[3,6] * Lam7[3] + A_mat[4,6] * Lam7[4] + A_mat[5,6] * Lam7[5] + A_mat[6,6] * Lam7[6] + A_mat[7,6] * Lam7[7] + A_mat[8,6] * Lam7[8]);
    Lam6[7] := Q_diag[7] * E_hor6[7] + (A_mat[1,7] * Lam7[1] + A_mat[2,7] * Lam7[2] + A_mat[3,7] * Lam7[3] + A_mat[4,7] * Lam7[4] + A_mat[5,7] * Lam7[5] + A_mat[6,7] * Lam7[6] + A_mat[7,7] * Lam7[7] + A_mat[8,7] * Lam7[8]);
    Lam6[8] := Q_diag[8] * E_hor6[8] + (A_mat[1,8] * Lam7[1] + A_mat[2,8] * Lam7[2] + A_mat[3,8] * Lam7[3] + A_mat[4,8] * Lam7[4] + A_mat[5,8] * Lam7[5] + A_mat[6,8] * Lam7[6] + A_mat[7,8] * Lam7[7] + A_mat[8,8] * Lam7[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 6 *)
    GradU6[1] := R_diag[1] * (U_hor6[1] - U_hor5[1]) + (B_mat[1,1] * Lam7[1] + B_mat[2,1] * Lam7[2] + B_mat[3,1] * Lam7[3] + B_mat[4,1] * Lam7[4] + B_mat[5,1] * Lam7[5] + B_mat[6,1] * Lam7[6] + B_mat[7,1] * Lam7[7] + B_mat[8,1] * Lam7[8]);
    rMPC_CandU := U_hor6[1] - rMPC_StepAlpha * GradU6[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor5[1], du_max[1]);
    U_hor6[1] := LIMIT(u_min[1], U_hor5[1] + rMPC_DeltaU, u_max[1]);
    GradU6[2] := R_diag[2] * (U_hor6[2] - U_hor5[2]) + (B_mat[1,2] * Lam7[1] + B_mat[2,2] * Lam7[2] + B_mat[3,2] * Lam7[3] + B_mat[4,2] * Lam7[4] + B_mat[5,2] * Lam7[5] + B_mat[6,2] * Lam7[6] + B_mat[7,2] * Lam7[7] + B_mat[8,2] * Lam7[8]);
    rMPC_CandU := U_hor6[2] - rMPC_StepAlpha * GradU6[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor5[2], du_max[2]);
    U_hor6[2] := LIMIT(u_min[2], U_hor5[2] + rMPC_DeltaU, u_max[2]);
    GradU6[3] := R_diag[3] * (U_hor6[3] - U_hor5[3]) + (B_mat[1,3] * Lam7[1] + B_mat[2,3] * Lam7[2] + B_mat[3,3] * Lam7[3] + B_mat[4,3] * Lam7[4] + B_mat[5,3] * Lam7[5] + B_mat[6,3] * Lam7[6] + B_mat[7,3] * Lam7[7] + B_mat[8,3] * Lam7[8]);
    rMPC_CandU := U_hor6[3] - rMPC_StepAlpha * GradU6[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor5[3], du_max[3]);
    U_hor6[3] := LIMIT(u_min[3], U_hor5[3] + rMPC_DeltaU, u_max[3]);
    GradU6[4] := R_diag[4] * (U_hor6[4] - U_hor5[4]) + (B_mat[1,4] * Lam7[1] + B_mat[2,4] * Lam7[2] + B_mat[3,4] * Lam7[3] + B_mat[4,4] * Lam7[4] + B_mat[5,4] * Lam7[5] + B_mat[6,4] * Lam7[6] + B_mat[7,4] * Lam7[7] + B_mat[8,4] * Lam7[8]);
    rMPC_CandU := U_hor6[4] - rMPC_StepAlpha * GradU6[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor5[4], du_max[4]);
    U_hor6[4] := LIMIT(u_min[4], U_hor5[4] + rMPC_DeltaU, u_max[4]);
    GradU6[5] := R_diag[5] * (U_hor6[5] - U_hor5[5]) + (B_mat[1,5] * Lam7[1] + B_mat[2,5] * Lam7[2] + B_mat[3,5] * Lam7[3] + B_mat[4,5] * Lam7[4] + B_mat[5,5] * Lam7[5] + B_mat[6,5] * Lam7[6] + B_mat[7,5] * Lam7[7] + B_mat[8,5] * Lam7[8]);
    rMPC_CandU := U_hor6[5] - rMPC_StepAlpha * GradU6[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor5[5], du_max[5]);
    U_hor6[5] := LIMIT(u_min[5], U_hor5[5] + rMPC_DeltaU, u_max[5]);
    GradU6[6] := R_diag[6] * (U_hor6[6] - U_hor5[6]) + (B_mat[1,6] * Lam7[1] + B_mat[2,6] * Lam7[2] + B_mat[3,6] * Lam7[3] + B_mat[4,6] * Lam7[4] + B_mat[5,6] * Lam7[5] + B_mat[6,6] * Lam7[6] + B_mat[7,6] * Lam7[7] + B_mat[8,6] * Lam7[8]);
    rMPC_CandU := U_hor6[6] - rMPC_StepAlpha * GradU6[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor5[6], du_max[6]);
    U_hor6[6] := LIMIT(u_min[6], U_hor5[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 5: Lam5 = Q*E_hor5 + A^T * Lam6 *)
    Lam5[1] := Q_diag[1] * E_hor5[1] + (A_mat[1,1] * Lam6[1] + A_mat[2,1] * Lam6[2] + A_mat[3,1] * Lam6[3] + A_mat[4,1] * Lam6[4] + A_mat[5,1] * Lam6[5] + A_mat[6,1] * Lam6[6] + A_mat[7,1] * Lam6[7] + A_mat[8,1] * Lam6[8]);
    Lam5[2] := Q_diag[2] * E_hor5[2] + (A_mat[1,2] * Lam6[1] + A_mat[2,2] * Lam6[2] + A_mat[3,2] * Lam6[3] + A_mat[4,2] * Lam6[4] + A_mat[5,2] * Lam6[5] + A_mat[6,2] * Lam6[6] + A_mat[7,2] * Lam6[7] + A_mat[8,2] * Lam6[8]);
    Lam5[3] := Q_diag[3] * E_hor5[3] + (A_mat[1,3] * Lam6[1] + A_mat[2,3] * Lam6[2] + A_mat[3,3] * Lam6[3] + A_mat[4,3] * Lam6[4] + A_mat[5,3] * Lam6[5] + A_mat[6,3] * Lam6[6] + A_mat[7,3] * Lam6[7] + A_mat[8,3] * Lam6[8]);
    Lam5[4] := Q_diag[4] * E_hor5[4] + (A_mat[1,4] * Lam6[1] + A_mat[2,4] * Lam6[2] + A_mat[3,4] * Lam6[3] + A_mat[4,4] * Lam6[4] + A_mat[5,4] * Lam6[5] + A_mat[6,4] * Lam6[6] + A_mat[7,4] * Lam6[7] + A_mat[8,4] * Lam6[8]);
    Lam5[5] := Q_diag[5] * E_hor5[5] + (A_mat[1,5] * Lam6[1] + A_mat[2,5] * Lam6[2] + A_mat[3,5] * Lam6[3] + A_mat[4,5] * Lam6[4] + A_mat[5,5] * Lam6[5] + A_mat[6,5] * Lam6[6] + A_mat[7,5] * Lam6[7] + A_mat[8,5] * Lam6[8]);
    Lam5[6] := Q_diag[6] * E_hor5[6] + (A_mat[1,6] * Lam6[1] + A_mat[2,6] * Lam6[2] + A_mat[3,6] * Lam6[3] + A_mat[4,6] * Lam6[4] + A_mat[5,6] * Lam6[5] + A_mat[6,6] * Lam6[6] + A_mat[7,6] * Lam6[7] + A_mat[8,6] * Lam6[8]);
    Lam5[7] := Q_diag[7] * E_hor5[7] + (A_mat[1,7] * Lam6[1] + A_mat[2,7] * Lam6[2] + A_mat[3,7] * Lam6[3] + A_mat[4,7] * Lam6[4] + A_mat[5,7] * Lam6[5] + A_mat[6,7] * Lam6[6] + A_mat[7,7] * Lam6[7] + A_mat[8,7] * Lam6[8]);
    Lam5[8] := Q_diag[8] * E_hor5[8] + (A_mat[1,8] * Lam6[1] + A_mat[2,8] * Lam6[2] + A_mat[3,8] * Lam6[3] + A_mat[4,8] * Lam6[4] + A_mat[5,8] * Lam6[5] + A_mat[6,8] * Lam6[6] + A_mat[7,8] * Lam6[7] + A_mat[8,8] * Lam6[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 5 *)
    GradU5[1] := R_diag[1] * (U_hor5[1] - U_hor4[1]) + (B_mat[1,1] * Lam6[1] + B_mat[2,1] * Lam6[2] + B_mat[3,1] * Lam6[3] + B_mat[4,1] * Lam6[4] + B_mat[5,1] * Lam6[5] + B_mat[6,1] * Lam6[6] + B_mat[7,1] * Lam6[7] + B_mat[8,1] * Lam6[8]);
    rMPC_CandU := U_hor5[1] - rMPC_StepAlpha * GradU5[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor4[1], du_max[1]);
    U_hor5[1] := LIMIT(u_min[1], U_hor4[1] + rMPC_DeltaU, u_max[1]);
    GradU5[2] := R_diag[2] * (U_hor5[2] - U_hor4[2]) + (B_mat[1,2] * Lam6[1] + B_mat[2,2] * Lam6[2] + B_mat[3,2] * Lam6[3] + B_mat[4,2] * Lam6[4] + B_mat[5,2] * Lam6[5] + B_mat[6,2] * Lam6[6] + B_mat[7,2] * Lam6[7] + B_mat[8,2] * Lam6[8]);
    rMPC_CandU := U_hor5[2] - rMPC_StepAlpha * GradU5[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor4[2], du_max[2]);
    U_hor5[2] := LIMIT(u_min[2], U_hor4[2] + rMPC_DeltaU, u_max[2]);
    GradU5[3] := R_diag[3] * (U_hor5[3] - U_hor4[3]) + (B_mat[1,3] * Lam6[1] + B_mat[2,3] * Lam6[2] + B_mat[3,3] * Lam6[3] + B_mat[4,3] * Lam6[4] + B_mat[5,3] * Lam6[5] + B_mat[6,3] * Lam6[6] + B_mat[7,3] * Lam6[7] + B_mat[8,3] * Lam6[8]);
    rMPC_CandU := U_hor5[3] - rMPC_StepAlpha * GradU5[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor4[3], du_max[3]);
    U_hor5[3] := LIMIT(u_min[3], U_hor4[3] + rMPC_DeltaU, u_max[3]);
    GradU5[4] := R_diag[4] * (U_hor5[4] - U_hor4[4]) + (B_mat[1,4] * Lam6[1] + B_mat[2,4] * Lam6[2] + B_mat[3,4] * Lam6[3] + B_mat[4,4] * Lam6[4] + B_mat[5,4] * Lam6[5] + B_mat[6,4] * Lam6[6] + B_mat[7,4] * Lam6[7] + B_mat[8,4] * Lam6[8]);
    rMPC_CandU := U_hor5[4] - rMPC_StepAlpha * GradU5[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor4[4], du_max[4]);
    U_hor5[4] := LIMIT(u_min[4], U_hor4[4] + rMPC_DeltaU, u_max[4]);
    GradU5[5] := R_diag[5] * (U_hor5[5] - U_hor4[5]) + (B_mat[1,5] * Lam6[1] + B_mat[2,5] * Lam6[2] + B_mat[3,5] * Lam6[3] + B_mat[4,5] * Lam6[4] + B_mat[5,5] * Lam6[5] + B_mat[6,5] * Lam6[6] + B_mat[7,5] * Lam6[7] + B_mat[8,5] * Lam6[8]);
    rMPC_CandU := U_hor5[5] - rMPC_StepAlpha * GradU5[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor4[5], du_max[5]);
    U_hor5[5] := LIMIT(u_min[5], U_hor4[5] + rMPC_DeltaU, u_max[5]);
    GradU5[6] := R_diag[6] * (U_hor5[6] - U_hor4[6]) + (B_mat[1,6] * Lam6[1] + B_mat[2,6] * Lam6[2] + B_mat[3,6] * Lam6[3] + B_mat[4,6] * Lam6[4] + B_mat[5,6] * Lam6[5] + B_mat[6,6] * Lam6[6] + B_mat[7,6] * Lam6[7] + B_mat[8,6] * Lam6[8]);
    rMPC_CandU := U_hor5[6] - rMPC_StepAlpha * GradU5[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor4[6], du_max[6]);
    U_hor5[6] := LIMIT(u_min[6], U_hor4[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 4: Lam4 = Q*E_hor4 + A^T * Lam5 *)
    Lam4[1] := Q_diag[1] * E_hor4[1] + (A_mat[1,1] * Lam5[1] + A_mat[2,1] * Lam5[2] + A_mat[3,1] * Lam5[3] + A_mat[4,1] * Lam5[4] + A_mat[5,1] * Lam5[5] + A_mat[6,1] * Lam5[6] + A_mat[7,1] * Lam5[7] + A_mat[8,1] * Lam5[8]);
    Lam4[2] := Q_diag[2] * E_hor4[2] + (A_mat[1,2] * Lam5[1] + A_mat[2,2] * Lam5[2] + A_mat[3,2] * Lam5[3] + A_mat[4,2] * Lam5[4] + A_mat[5,2] * Lam5[5] + A_mat[6,2] * Lam5[6] + A_mat[7,2] * Lam5[7] + A_mat[8,2] * Lam5[8]);
    Lam4[3] := Q_diag[3] * E_hor4[3] + (A_mat[1,3] * Lam5[1] + A_mat[2,3] * Lam5[2] + A_mat[3,3] * Lam5[3] + A_mat[4,3] * Lam5[4] + A_mat[5,3] * Lam5[5] + A_mat[6,3] * Lam5[6] + A_mat[7,3] * Lam5[7] + A_mat[8,3] * Lam5[8]);
    Lam4[4] := Q_diag[4] * E_hor4[4] + (A_mat[1,4] * Lam5[1] + A_mat[2,4] * Lam5[2] + A_mat[3,4] * Lam5[3] + A_mat[4,4] * Lam5[4] + A_mat[5,4] * Lam5[5] + A_mat[6,4] * Lam5[6] + A_mat[7,4] * Lam5[7] + A_mat[8,4] * Lam5[8]);
    Lam4[5] := Q_diag[5] * E_hor4[5] + (A_mat[1,5] * Lam5[1] + A_mat[2,5] * Lam5[2] + A_mat[3,5] * Lam5[3] + A_mat[4,5] * Lam5[4] + A_mat[5,5] * Lam5[5] + A_mat[6,5] * Lam5[6] + A_mat[7,5] * Lam5[7] + A_mat[8,5] * Lam5[8]);
    Lam4[6] := Q_diag[6] * E_hor4[6] + (A_mat[1,6] * Lam5[1] + A_mat[2,6] * Lam5[2] + A_mat[3,6] * Lam5[3] + A_mat[4,6] * Lam5[4] + A_mat[5,6] * Lam5[5] + A_mat[6,6] * Lam5[6] + A_mat[7,6] * Lam5[7] + A_mat[8,6] * Lam5[8]);
    Lam4[7] := Q_diag[7] * E_hor4[7] + (A_mat[1,7] * Lam5[1] + A_mat[2,7] * Lam5[2] + A_mat[3,7] * Lam5[3] + A_mat[4,7] * Lam5[4] + A_mat[5,7] * Lam5[5] + A_mat[6,7] * Lam5[6] + A_mat[7,7] * Lam5[7] + A_mat[8,7] * Lam5[8]);
    Lam4[8] := Q_diag[8] * E_hor4[8] + (A_mat[1,8] * Lam5[1] + A_mat[2,8] * Lam5[2] + A_mat[3,8] * Lam5[3] + A_mat[4,8] * Lam5[4] + A_mat[5,8] * Lam5[5] + A_mat[6,8] * Lam5[6] + A_mat[7,8] * Lam5[7] + A_mat[8,8] * Lam5[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 4 *)
    GradU4[1] := R_diag[1] * (U_hor4[1] - U_hor3[1]) + (B_mat[1,1] * Lam5[1] + B_mat[2,1] * Lam5[2] + B_mat[3,1] * Lam5[3] + B_mat[4,1] * Lam5[4] + B_mat[5,1] * Lam5[5] + B_mat[6,1] * Lam5[6] + B_mat[7,1] * Lam5[7] + B_mat[8,1] * Lam5[8]);
    rMPC_CandU := U_hor4[1] - rMPC_StepAlpha * GradU4[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor3[1], du_max[1]);
    U_hor4[1] := LIMIT(u_min[1], U_hor3[1] + rMPC_DeltaU, u_max[1]);
    GradU4[2] := R_diag[2] * (U_hor4[2] - U_hor3[2]) + (B_mat[1,2] * Lam5[1] + B_mat[2,2] * Lam5[2] + B_mat[3,2] * Lam5[3] + B_mat[4,2] * Lam5[4] + B_mat[5,2] * Lam5[5] + B_mat[6,2] * Lam5[6] + B_mat[7,2] * Lam5[7] + B_mat[8,2] * Lam5[8]);
    rMPC_CandU := U_hor4[2] - rMPC_StepAlpha * GradU4[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor3[2], du_max[2]);
    U_hor4[2] := LIMIT(u_min[2], U_hor3[2] + rMPC_DeltaU, u_max[2]);
    GradU4[3] := R_diag[3] * (U_hor4[3] - U_hor3[3]) + (B_mat[1,3] * Lam5[1] + B_mat[2,3] * Lam5[2] + B_mat[3,3] * Lam5[3] + B_mat[4,3] * Lam5[4] + B_mat[5,3] * Lam5[5] + B_mat[6,3] * Lam5[6] + B_mat[7,3] * Lam5[7] + B_mat[8,3] * Lam5[8]);
    rMPC_CandU := U_hor4[3] - rMPC_StepAlpha * GradU4[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor3[3], du_max[3]);
    U_hor4[3] := LIMIT(u_min[3], U_hor3[3] + rMPC_DeltaU, u_max[3]);
    GradU4[4] := R_diag[4] * (U_hor4[4] - U_hor3[4]) + (B_mat[1,4] * Lam5[1] + B_mat[2,4] * Lam5[2] + B_mat[3,4] * Lam5[3] + B_mat[4,4] * Lam5[4] + B_mat[5,4] * Lam5[5] + B_mat[6,4] * Lam5[6] + B_mat[7,4] * Lam5[7] + B_mat[8,4] * Lam5[8]);
    rMPC_CandU := U_hor4[4] - rMPC_StepAlpha * GradU4[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor3[4], du_max[4]);
    U_hor4[4] := LIMIT(u_min[4], U_hor3[4] + rMPC_DeltaU, u_max[4]);
    GradU4[5] := R_diag[5] * (U_hor4[5] - U_hor3[5]) + (B_mat[1,5] * Lam5[1] + B_mat[2,5] * Lam5[2] + B_mat[3,5] * Lam5[3] + B_mat[4,5] * Lam5[4] + B_mat[5,5] * Lam5[5] + B_mat[6,5] * Lam5[6] + B_mat[7,5] * Lam5[7] + B_mat[8,5] * Lam5[8]);
    rMPC_CandU := U_hor4[5] - rMPC_StepAlpha * GradU4[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor3[5], du_max[5]);
    U_hor4[5] := LIMIT(u_min[5], U_hor3[5] + rMPC_DeltaU, u_max[5]);
    GradU4[6] := R_diag[6] * (U_hor4[6] - U_hor3[6]) + (B_mat[1,6] * Lam5[1] + B_mat[2,6] * Lam5[2] + B_mat[3,6] * Lam5[3] + B_mat[4,6] * Lam5[4] + B_mat[5,6] * Lam5[5] + B_mat[6,6] * Lam5[6] + B_mat[7,6] * Lam5[7] + B_mat[8,6] * Lam5[8]);
    rMPC_CandU := U_hor4[6] - rMPC_StepAlpha * GradU4[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor3[6], du_max[6]);
    U_hor4[6] := LIMIT(u_min[6], U_hor3[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 3: Lam3 = Q*E_hor3 + A^T * Lam4 *)
    Lam3[1] := Q_diag[1] * E_hor3[1] + (A_mat[1,1] * Lam4[1] + A_mat[2,1] * Lam4[2] + A_mat[3,1] * Lam4[3] + A_mat[4,1] * Lam4[4] + A_mat[5,1] * Lam4[5] + A_mat[6,1] * Lam4[6] + A_mat[7,1] * Lam4[7] + A_mat[8,1] * Lam4[8]);
    Lam3[2] := Q_diag[2] * E_hor3[2] + (A_mat[1,2] * Lam4[1] + A_mat[2,2] * Lam4[2] + A_mat[3,2] * Lam4[3] + A_mat[4,2] * Lam4[4] + A_mat[5,2] * Lam4[5] + A_mat[6,2] * Lam4[6] + A_mat[7,2] * Lam4[7] + A_mat[8,2] * Lam4[8]);
    Lam3[3] := Q_diag[3] * E_hor3[3] + (A_mat[1,3] * Lam4[1] + A_mat[2,3] * Lam4[2] + A_mat[3,3] * Lam4[3] + A_mat[4,3] * Lam4[4] + A_mat[5,3] * Lam4[5] + A_mat[6,3] * Lam4[6] + A_mat[7,3] * Lam4[7] + A_mat[8,3] * Lam4[8]);
    Lam3[4] := Q_diag[4] * E_hor3[4] + (A_mat[1,4] * Lam4[1] + A_mat[2,4] * Lam4[2] + A_mat[3,4] * Lam4[3] + A_mat[4,4] * Lam4[4] + A_mat[5,4] * Lam4[5] + A_mat[6,4] * Lam4[6] + A_mat[7,4] * Lam4[7] + A_mat[8,4] * Lam4[8]);
    Lam3[5] := Q_diag[5] * E_hor3[5] + (A_mat[1,5] * Lam4[1] + A_mat[2,5] * Lam4[2] + A_mat[3,5] * Lam4[3] + A_mat[4,5] * Lam4[4] + A_mat[5,5] * Lam4[5] + A_mat[6,5] * Lam4[6] + A_mat[7,5] * Lam4[7] + A_mat[8,5] * Lam4[8]);
    Lam3[6] := Q_diag[6] * E_hor3[6] + (A_mat[1,6] * Lam4[1] + A_mat[2,6] * Lam4[2] + A_mat[3,6] * Lam4[3] + A_mat[4,6] * Lam4[4] + A_mat[5,6] * Lam4[5] + A_mat[6,6] * Lam4[6] + A_mat[7,6] * Lam4[7] + A_mat[8,6] * Lam4[8]);
    Lam3[7] := Q_diag[7] * E_hor3[7] + (A_mat[1,7] * Lam4[1] + A_mat[2,7] * Lam4[2] + A_mat[3,7] * Lam4[3] + A_mat[4,7] * Lam4[4] + A_mat[5,7] * Lam4[5] + A_mat[6,7] * Lam4[6] + A_mat[7,7] * Lam4[7] + A_mat[8,7] * Lam4[8]);
    Lam3[8] := Q_diag[8] * E_hor3[8] + (A_mat[1,8] * Lam4[1] + A_mat[2,8] * Lam4[2] + A_mat[3,8] * Lam4[3] + A_mat[4,8] * Lam4[4] + A_mat[5,8] * Lam4[5] + A_mat[6,8] * Lam4[6] + A_mat[7,8] * Lam4[7] + A_mat[8,8] * Lam4[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 3 *)
    GradU3[1] := R_diag[1] * (U_hor3[1] - U_hor2[1]) + (B_mat[1,1] * Lam4[1] + B_mat[2,1] * Lam4[2] + B_mat[3,1] * Lam4[3] + B_mat[4,1] * Lam4[4] + B_mat[5,1] * Lam4[5] + B_mat[6,1] * Lam4[6] + B_mat[7,1] * Lam4[7] + B_mat[8,1] * Lam4[8]);
    rMPC_CandU := U_hor3[1] - rMPC_StepAlpha * GradU3[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor2[1], du_max[1]);
    U_hor3[1] := LIMIT(u_min[1], U_hor2[1] + rMPC_DeltaU, u_max[1]);
    GradU3[2] := R_diag[2] * (U_hor3[2] - U_hor2[2]) + (B_mat[1,2] * Lam4[1] + B_mat[2,2] * Lam4[2] + B_mat[3,2] * Lam4[3] + B_mat[4,2] * Lam4[4] + B_mat[5,2] * Lam4[5] + B_mat[6,2] * Lam4[6] + B_mat[7,2] * Lam4[7] + B_mat[8,2] * Lam4[8]);
    rMPC_CandU := U_hor3[2] - rMPC_StepAlpha * GradU3[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor2[2], du_max[2]);
    U_hor3[2] := LIMIT(u_min[2], U_hor2[2] + rMPC_DeltaU, u_max[2]);
    GradU3[3] := R_diag[3] * (U_hor3[3] - U_hor2[3]) + (B_mat[1,3] * Lam4[1] + B_mat[2,3] * Lam4[2] + B_mat[3,3] * Lam4[3] + B_mat[4,3] * Lam4[4] + B_mat[5,3] * Lam4[5] + B_mat[6,3] * Lam4[6] + B_mat[7,3] * Lam4[7] + B_mat[8,3] * Lam4[8]);
    rMPC_CandU := U_hor3[3] - rMPC_StepAlpha * GradU3[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor2[3], du_max[3]);
    U_hor3[3] := LIMIT(u_min[3], U_hor2[3] + rMPC_DeltaU, u_max[3]);
    GradU3[4] := R_diag[4] * (U_hor3[4] - U_hor2[4]) + (B_mat[1,4] * Lam4[1] + B_mat[2,4] * Lam4[2] + B_mat[3,4] * Lam4[3] + B_mat[4,4] * Lam4[4] + B_mat[5,4] * Lam4[5] + B_mat[6,4] * Lam4[6] + B_mat[7,4] * Lam4[7] + B_mat[8,4] * Lam4[8]);
    rMPC_CandU := U_hor3[4] - rMPC_StepAlpha * GradU3[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor2[4], du_max[4]);
    U_hor3[4] := LIMIT(u_min[4], U_hor2[4] + rMPC_DeltaU, u_max[4]);
    GradU3[5] := R_diag[5] * (U_hor3[5] - U_hor2[5]) + (B_mat[1,5] * Lam4[1] + B_mat[2,5] * Lam4[2] + B_mat[3,5] * Lam4[3] + B_mat[4,5] * Lam4[4] + B_mat[5,5] * Lam4[5] + B_mat[6,5] * Lam4[6] + B_mat[7,5] * Lam4[7] + B_mat[8,5] * Lam4[8]);
    rMPC_CandU := U_hor3[5] - rMPC_StepAlpha * GradU3[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor2[5], du_max[5]);
    U_hor3[5] := LIMIT(u_min[5], U_hor2[5] + rMPC_DeltaU, u_max[5]);
    GradU3[6] := R_diag[6] * (U_hor3[6] - U_hor2[6]) + (B_mat[1,6] * Lam4[1] + B_mat[2,6] * Lam4[2] + B_mat[3,6] * Lam4[3] + B_mat[4,6] * Lam4[4] + B_mat[5,6] * Lam4[5] + B_mat[6,6] * Lam4[6] + B_mat[7,6] * Lam4[7] + B_mat[8,6] * Lam4[8]);
    rMPC_CandU := U_hor3[6] - rMPC_StepAlpha * GradU3[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor2[6], du_max[6]);
    U_hor3[6] := LIMIT(u_min[6], U_hor2[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 2: Lam2 = Q*E_hor2 + A^T * Lam3 *)
    Lam2[1] := Q_diag[1] * E_hor2[1] + (A_mat[1,1] * Lam3[1] + A_mat[2,1] * Lam3[2] + A_mat[3,1] * Lam3[3] + A_mat[4,1] * Lam3[4] + A_mat[5,1] * Lam3[5] + A_mat[6,1] * Lam3[6] + A_mat[7,1] * Lam3[7] + A_mat[8,1] * Lam3[8]);
    Lam2[2] := Q_diag[2] * E_hor2[2] + (A_mat[1,2] * Lam3[1] + A_mat[2,2] * Lam3[2] + A_mat[3,2] * Lam3[3] + A_mat[4,2] * Lam3[4] + A_mat[5,2] * Lam3[5] + A_mat[6,2] * Lam3[6] + A_mat[7,2] * Lam3[7] + A_mat[8,2] * Lam3[8]);
    Lam2[3] := Q_diag[3] * E_hor2[3] + (A_mat[1,3] * Lam3[1] + A_mat[2,3] * Lam3[2] + A_mat[3,3] * Lam3[3] + A_mat[4,3] * Lam3[4] + A_mat[5,3] * Lam3[5] + A_mat[6,3] * Lam3[6] + A_mat[7,3] * Lam3[7] + A_mat[8,3] * Lam3[8]);
    Lam2[4] := Q_diag[4] * E_hor2[4] + (A_mat[1,4] * Lam3[1] + A_mat[2,4] * Lam3[2] + A_mat[3,4] * Lam3[3] + A_mat[4,4] * Lam3[4] + A_mat[5,4] * Lam3[5] + A_mat[6,4] * Lam3[6] + A_mat[7,4] * Lam3[7] + A_mat[8,4] * Lam3[8]);
    Lam2[5] := Q_diag[5] * E_hor2[5] + (A_mat[1,5] * Lam3[1] + A_mat[2,5] * Lam3[2] + A_mat[3,5] * Lam3[3] + A_mat[4,5] * Lam3[4] + A_mat[5,5] * Lam3[5] + A_mat[6,5] * Lam3[6] + A_mat[7,5] * Lam3[7] + A_mat[8,5] * Lam3[8]);
    Lam2[6] := Q_diag[6] * E_hor2[6] + (A_mat[1,6] * Lam3[1] + A_mat[2,6] * Lam3[2] + A_mat[3,6] * Lam3[3] + A_mat[4,6] * Lam3[4] + A_mat[5,6] * Lam3[5] + A_mat[6,6] * Lam3[6] + A_mat[7,6] * Lam3[7] + A_mat[8,6] * Lam3[8]);
    Lam2[7] := Q_diag[7] * E_hor2[7] + (A_mat[1,7] * Lam3[1] + A_mat[2,7] * Lam3[2] + A_mat[3,7] * Lam3[3] + A_mat[4,7] * Lam3[4] + A_mat[5,7] * Lam3[5] + A_mat[6,7] * Lam3[6] + A_mat[7,7] * Lam3[7] + A_mat[8,7] * Lam3[8]);
    Lam2[8] := Q_diag[8] * E_hor2[8] + (A_mat[1,8] * Lam3[1] + A_mat[2,8] * Lam3[2] + A_mat[3,8] * Lam3[3] + A_mat[4,8] * Lam3[4] + A_mat[5,8] * Lam3[5] + A_mat[6,8] * Lam3[6] + A_mat[7,8] * Lam3[7] + A_mat[8,8] * Lam3[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 2 *)
    GradU2[1] := R_diag[1] * (U_hor2[1] - U_hor1[1]) + (B_mat[1,1] * Lam3[1] + B_mat[2,1] * Lam3[2] + B_mat[3,1] * Lam3[3] + B_mat[4,1] * Lam3[4] + B_mat[5,1] * Lam3[5] + B_mat[6,1] * Lam3[6] + B_mat[7,1] * Lam3[7] + B_mat[8,1] * Lam3[8]);
    rMPC_CandU := U_hor2[1] - rMPC_StepAlpha * GradU2[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor1[1], du_max[1]);
    U_hor2[1] := LIMIT(u_min[1], U_hor1[1] + rMPC_DeltaU, u_max[1]);
    GradU2[2] := R_diag[2] * (U_hor2[2] - U_hor1[2]) + (B_mat[1,2] * Lam3[1] + B_mat[2,2] * Lam3[2] + B_mat[3,2] * Lam3[3] + B_mat[4,2] * Lam3[4] + B_mat[5,2] * Lam3[5] + B_mat[6,2] * Lam3[6] + B_mat[7,2] * Lam3[7] + B_mat[8,2] * Lam3[8]);
    rMPC_CandU := U_hor2[2] - rMPC_StepAlpha * GradU2[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor1[2], du_max[2]);
    U_hor2[2] := LIMIT(u_min[2], U_hor1[2] + rMPC_DeltaU, u_max[2]);
    GradU2[3] := R_diag[3] * (U_hor2[3] - U_hor1[3]) + (B_mat[1,3] * Lam3[1] + B_mat[2,3] * Lam3[2] + B_mat[3,3] * Lam3[3] + B_mat[4,3] * Lam3[4] + B_mat[5,3] * Lam3[5] + B_mat[6,3] * Lam3[6] + B_mat[7,3] * Lam3[7] + B_mat[8,3] * Lam3[8]);
    rMPC_CandU := U_hor2[3] - rMPC_StepAlpha * GradU2[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor1[3], du_max[3]);
    U_hor2[3] := LIMIT(u_min[3], U_hor1[3] + rMPC_DeltaU, u_max[3]);
    GradU2[4] := R_diag[4] * (U_hor2[4] - U_hor1[4]) + (B_mat[1,4] * Lam3[1] + B_mat[2,4] * Lam3[2] + B_mat[3,4] * Lam3[3] + B_mat[4,4] * Lam3[4] + B_mat[5,4] * Lam3[5] + B_mat[6,4] * Lam3[6] + B_mat[7,4] * Lam3[7] + B_mat[8,4] * Lam3[8]);
    rMPC_CandU := U_hor2[4] - rMPC_StepAlpha * GradU2[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor1[4], du_max[4]);
    U_hor2[4] := LIMIT(u_min[4], U_hor1[4] + rMPC_DeltaU, u_max[4]);
    GradU2[5] := R_diag[5] * (U_hor2[5] - U_hor1[5]) + (B_mat[1,5] * Lam3[1] + B_mat[2,5] * Lam3[2] + B_mat[3,5] * Lam3[3] + B_mat[4,5] * Lam3[4] + B_mat[5,5] * Lam3[5] + B_mat[6,5] * Lam3[6] + B_mat[7,5] * Lam3[7] + B_mat[8,5] * Lam3[8]);
    rMPC_CandU := U_hor2[5] - rMPC_StepAlpha * GradU2[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor1[5], du_max[5]);
    U_hor2[5] := LIMIT(u_min[5], U_hor1[5] + rMPC_DeltaU, u_max[5]);
    GradU2[6] := R_diag[6] * (U_hor2[6] - U_hor1[6]) + (B_mat[1,6] * Lam3[1] + B_mat[2,6] * Lam3[2] + B_mat[3,6] * Lam3[3] + B_mat[4,6] * Lam3[4] + B_mat[5,6] * Lam3[5] + B_mat[6,6] * Lam3[6] + B_mat[7,6] * Lam3[7] + B_mat[8,6] * Lam3[8]);
    rMPC_CandU := U_hor2[6] - rMPC_StepAlpha * GradU2[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor1[6], du_max[6]);
    U_hor2[6] := LIMIT(u_min[6], U_hor1[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 1: Lam1 = Q*E_hor1 + A^T * Lam2 *)
    Lam1[1] := Q_diag[1] * E_hor1[1] + (A_mat[1,1] * Lam2[1] + A_mat[2,1] * Lam2[2] + A_mat[3,1] * Lam2[3] + A_mat[4,1] * Lam2[4] + A_mat[5,1] * Lam2[5] + A_mat[6,1] * Lam2[6] + A_mat[7,1] * Lam2[7] + A_mat[8,1] * Lam2[8]);
    Lam1[2] := Q_diag[2] * E_hor1[2] + (A_mat[1,2] * Lam2[1] + A_mat[2,2] * Lam2[2] + A_mat[3,2] * Lam2[3] + A_mat[4,2] * Lam2[4] + A_mat[5,2] * Lam2[5] + A_mat[6,2] * Lam2[6] + A_mat[7,2] * Lam2[7] + A_mat[8,2] * Lam2[8]);
    Lam1[3] := Q_diag[3] * E_hor1[3] + (A_mat[1,3] * Lam2[1] + A_mat[2,3] * Lam2[2] + A_mat[3,3] * Lam2[3] + A_mat[4,3] * Lam2[4] + A_mat[5,3] * Lam2[5] + A_mat[6,3] * Lam2[6] + A_mat[7,3] * Lam2[7] + A_mat[8,3] * Lam2[8]);
    Lam1[4] := Q_diag[4] * E_hor1[4] + (A_mat[1,4] * Lam2[1] + A_mat[2,4] * Lam2[2] + A_mat[3,4] * Lam2[3] + A_mat[4,4] * Lam2[4] + A_mat[5,4] * Lam2[5] + A_mat[6,4] * Lam2[6] + A_mat[7,4] * Lam2[7] + A_mat[8,4] * Lam2[8]);
    Lam1[5] := Q_diag[5] * E_hor1[5] + (A_mat[1,5] * Lam2[1] + A_mat[2,5] * Lam2[2] + A_mat[3,5] * Lam2[3] + A_mat[4,5] * Lam2[4] + A_mat[5,5] * Lam2[5] + A_mat[6,5] * Lam2[6] + A_mat[7,5] * Lam2[7] + A_mat[8,5] * Lam2[8]);
    Lam1[6] := Q_diag[6] * E_hor1[6] + (A_mat[1,6] * Lam2[1] + A_mat[2,6] * Lam2[2] + A_mat[3,6] * Lam2[3] + A_mat[4,6] * Lam2[4] + A_mat[5,6] * Lam2[5] + A_mat[6,6] * Lam2[6] + A_mat[7,6] * Lam2[7] + A_mat[8,6] * Lam2[8]);
    Lam1[7] := Q_diag[7] * E_hor1[7] + (A_mat[1,7] * Lam2[1] + A_mat[2,7] * Lam2[2] + A_mat[3,7] * Lam2[3] + A_mat[4,7] * Lam2[4] + A_mat[5,7] * Lam2[5] + A_mat[6,7] * Lam2[6] + A_mat[7,7] * Lam2[7] + A_mat[8,7] * Lam2[8]);
    Lam1[8] := Q_diag[8] * E_hor1[8] + (A_mat[1,8] * Lam2[1] + A_mat[2,8] * Lam2[2] + A_mat[3,8] * Lam2[3] + A_mat[4,8] * Lam2[4] + A_mat[5,8] * Lam2[5] + A_mat[6,8] * Lam2[6] + A_mat[7,8] * Lam2[7] + A_mat[8,8] * Lam2[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 1 *)
    GradU1[1] := R_diag[1] * (U_hor1[1] - u_prev[1]) + (B_mat[1,1] * Lam2[1] + B_mat[2,1] * Lam2[2] + B_mat[3,1] * Lam2[3] + B_mat[4,1] * Lam2[4] + B_mat[5,1] * Lam2[5] + B_mat[6,1] * Lam2[6] + B_mat[7,1] * Lam2[7] + B_mat[8,1] * Lam2[8]);
    rMPC_CandU := U_hor1[1] - rMPC_StepAlpha * GradU1[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - u_prev[1], du_max[1]);
    U_hor1[1] := LIMIT(u_min[1], u_prev[1] + rMPC_DeltaU, u_max[1]);
    GradU1[2] := R_diag[2] * (U_hor1[2] - u_prev[2]) + (B_mat[1,2] * Lam2[1] + B_mat[2,2] * Lam2[2] + B_mat[3,2] * Lam2[3] + B_mat[4,2] * Lam2[4] + B_mat[5,2] * Lam2[5] + B_mat[6,2] * Lam2[6] + B_mat[7,2] * Lam2[7] + B_mat[8,2] * Lam2[8]);
    rMPC_CandU := U_hor1[2] - rMPC_StepAlpha * GradU1[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - u_prev[2], du_max[2]);
    U_hor1[2] := LIMIT(u_min[2], u_prev[2] + rMPC_DeltaU, u_max[2]);
    GradU1[3] := R_diag[3] * (U_hor1[3] - u_prev[3]) + (B_mat[1,3] * Lam2[1] + B_mat[2,3] * Lam2[2] + B_mat[3,3] * Lam2[3] + B_mat[4,3] * Lam2[4] + B_mat[5,3] * Lam2[5] + B_mat[6,3] * Lam2[6] + B_mat[7,3] * Lam2[7] + B_mat[8,3] * Lam2[8]);
    rMPC_CandU := U_hor1[3] - rMPC_StepAlpha * GradU1[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - u_prev[3], du_max[3]);
    U_hor1[3] := LIMIT(u_min[3], u_prev[3] + rMPC_DeltaU, u_max[3]);
    GradU1[4] := R_diag[4] * (U_hor1[4] - u_prev[4]) + (B_mat[1,4] * Lam2[1] + B_mat[2,4] * Lam2[2] + B_mat[3,4] * Lam2[3] + B_mat[4,4] * Lam2[4] + B_mat[5,4] * Lam2[5] + B_mat[6,4] * Lam2[6] + B_mat[7,4] * Lam2[7] + B_mat[8,4] * Lam2[8]);
    rMPC_CandU := U_hor1[4] - rMPC_StepAlpha * GradU1[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - u_prev[4], du_max[4]);
    U_hor1[4] := LIMIT(u_min[4], u_prev[4] + rMPC_DeltaU, u_max[4]);
    GradU1[5] := R_diag[5] * (U_hor1[5] - u_prev[5]) + (B_mat[1,5] * Lam2[1] + B_mat[2,5] * Lam2[2] + B_mat[3,5] * Lam2[3] + B_mat[4,5] * Lam2[4] + B_mat[5,5] * Lam2[5] + B_mat[6,5] * Lam2[6] + B_mat[7,5] * Lam2[7] + B_mat[8,5] * Lam2[8]);
    rMPC_CandU := U_hor1[5] - rMPC_StepAlpha * GradU1[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - u_prev[5], du_max[5]);
    U_hor1[5] := LIMIT(u_min[5], u_prev[5] + rMPC_DeltaU, u_max[5]);
    GradU1[6] := R_diag[6] * (U_hor1[6] - u_prev[6]) + (B_mat[1,6] * Lam2[1] + B_mat[2,6] * Lam2[2] + B_mat[3,6] * Lam2[3] + B_mat[4,6] * Lam2[4] + B_mat[5,6] * Lam2[5] + B_mat[6,6] * Lam2[6] + B_mat[7,6] * Lam2[7] + B_mat[8,6] * Lam2[8]);
    rMPC_CandU := U_hor1[6] - rMPC_StepAlpha * GradU1[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - u_prev[6], du_max[6]);
    U_hor1[6] := LIMIT(u_min[6], u_prev[6] + rMPC_DeltaU, u_max[6]);

(* --- 3.4 PGD Optimization Pass 2: Second Refinement Sweep Across N=8 Horizon --- *)
    (* Horizon Step k = 1: State Forward Propagation X_hor1 = A*x_hat + B*U_hor1 *)
    X_hor1[1] := (A_mat[1,1] * x_hat[1] + A_mat[1,2] * x_hat[2] + A_mat[1,3] * x_hat[3] + A_mat[1,4] * x_hat[4] + A_mat[1,5] * x_hat[5] + A_mat[1,6] * x_hat[6] + A_mat[1,7] * x_hat[7] + A_mat[1,8] * x_hat[8]) + (B_mat[1,1] * U_hor1[1] + B_mat[1,2] * U_hor1[2] + B_mat[1,3] * U_hor1[3] + B_mat[1,4] * U_hor1[4] + B_mat[1,5] * U_hor1[5] + B_mat[1,6] * U_hor1[6]);
    E_hor1[1] := X_hor1[1] - x_ref[1];
    X_hor1[2] := (A_mat[2,1] * x_hat[1] + A_mat[2,2] * x_hat[2] + A_mat[2,3] * x_hat[3] + A_mat[2,4] * x_hat[4] + A_mat[2,5] * x_hat[5] + A_mat[2,6] * x_hat[6] + A_mat[2,7] * x_hat[7] + A_mat[2,8] * x_hat[8]) + (B_mat[2,1] * U_hor1[1] + B_mat[2,2] * U_hor1[2] + B_mat[2,3] * U_hor1[3] + B_mat[2,4] * U_hor1[4] + B_mat[2,5] * U_hor1[5] + B_mat[2,6] * U_hor1[6]);
    E_hor1[2] := X_hor1[2] - x_ref[2];
    X_hor1[3] := (A_mat[3,1] * x_hat[1] + A_mat[3,2] * x_hat[2] + A_mat[3,3] * x_hat[3] + A_mat[3,4] * x_hat[4] + A_mat[3,5] * x_hat[5] + A_mat[3,6] * x_hat[6] + A_mat[3,7] * x_hat[7] + A_mat[3,8] * x_hat[8]) + (B_mat[3,1] * U_hor1[1] + B_mat[3,2] * U_hor1[2] + B_mat[3,3] * U_hor1[3] + B_mat[3,4] * U_hor1[4] + B_mat[3,5] * U_hor1[5] + B_mat[3,6] * U_hor1[6]);
    E_hor1[3] := X_hor1[3] - x_ref[3];
    X_hor1[4] := (A_mat[4,1] * x_hat[1] + A_mat[4,2] * x_hat[2] + A_mat[4,3] * x_hat[3] + A_mat[4,4] * x_hat[4] + A_mat[4,5] * x_hat[5] + A_mat[4,6] * x_hat[6] + A_mat[4,7] * x_hat[7] + A_mat[4,8] * x_hat[8]) + (B_mat[4,1] * U_hor1[1] + B_mat[4,2] * U_hor1[2] + B_mat[4,3] * U_hor1[3] + B_mat[4,4] * U_hor1[4] + B_mat[4,5] * U_hor1[5] + B_mat[4,6] * U_hor1[6]);
    E_hor1[4] := X_hor1[4] - x_ref[4];
    X_hor1[5] := (A_mat[5,1] * x_hat[1] + A_mat[5,2] * x_hat[2] + A_mat[5,3] * x_hat[3] + A_mat[5,4] * x_hat[4] + A_mat[5,5] * x_hat[5] + A_mat[5,6] * x_hat[6] + A_mat[5,7] * x_hat[7] + A_mat[5,8] * x_hat[8]) + (B_mat[5,1] * U_hor1[1] + B_mat[5,2] * U_hor1[2] + B_mat[5,3] * U_hor1[3] + B_mat[5,4] * U_hor1[4] + B_mat[5,5] * U_hor1[5] + B_mat[5,6] * U_hor1[6]);
    E_hor1[5] := X_hor1[5] - x_ref[5];
    X_hor1[6] := (A_mat[6,1] * x_hat[1] + A_mat[6,2] * x_hat[2] + A_mat[6,3] * x_hat[3] + A_mat[6,4] * x_hat[4] + A_mat[6,5] * x_hat[5] + A_mat[6,6] * x_hat[6] + A_mat[6,7] * x_hat[7] + A_mat[6,8] * x_hat[8]) + (B_mat[6,1] * U_hor1[1] + B_mat[6,2] * U_hor1[2] + B_mat[6,3] * U_hor1[3] + B_mat[6,4] * U_hor1[4] + B_mat[6,5] * U_hor1[5] + B_mat[6,6] * U_hor1[6]);
    E_hor1[6] := X_hor1[6] - x_ref[6];
    X_hor1[7] := (A_mat[7,1] * x_hat[1] + A_mat[7,2] * x_hat[2] + A_mat[7,3] * x_hat[3] + A_mat[7,4] * x_hat[4] + A_mat[7,5] * x_hat[5] + A_mat[7,6] * x_hat[6] + A_mat[7,7] * x_hat[7] + A_mat[7,8] * x_hat[8]) + (B_mat[7,1] * U_hor1[1] + B_mat[7,2] * U_hor1[2] + B_mat[7,3] * U_hor1[3] + B_mat[7,4] * U_hor1[4] + B_mat[7,5] * U_hor1[5] + B_mat[7,6] * U_hor1[6]);
    E_hor1[7] := X_hor1[7] - x_ref[7];
    X_hor1[8] := (A_mat[8,1] * x_hat[1] + A_mat[8,2] * x_hat[2] + A_mat[8,3] * x_hat[3] + A_mat[8,4] * x_hat[4] + A_mat[8,5] * x_hat[5] + A_mat[8,6] * x_hat[6] + A_mat[8,7] * x_hat[7] + A_mat[8,8] * x_hat[8]) + (B_mat[8,1] * U_hor1[1] + B_mat[8,2] * U_hor1[2] + B_mat[8,3] * U_hor1[3] + B_mat[8,4] * U_hor1[4] + B_mat[8,5] * U_hor1[5] + B_mat[8,6] * U_hor1[6]);
    E_hor1[8] := X_hor1[8] - x_ref[8];

    (* Horizon Step k = 2: State Forward Propagation X_hor2 = A*X_hor1 + B*U_hor2 *)
    X_hor2[1] := (A_mat[1,1] * X_hor1[1] + A_mat[1,2] * X_hor1[2] + A_mat[1,3] * X_hor1[3] + A_mat[1,4] * X_hor1[4] + A_mat[1,5] * X_hor1[5] + A_mat[1,6] * X_hor1[6] + A_mat[1,7] * X_hor1[7] + A_mat[1,8] * X_hor1[8]) + (B_mat[1,1] * U_hor2[1] + B_mat[1,2] * U_hor2[2] + B_mat[1,3] * U_hor2[3] + B_mat[1,4] * U_hor2[4] + B_mat[1,5] * U_hor2[5] + B_mat[1,6] * U_hor2[6]);
    E_hor2[1] := X_hor2[1] - x_ref[1];
    X_hor2[2] := (A_mat[2,1] * X_hor1[1] + A_mat[2,2] * X_hor1[2] + A_mat[2,3] * X_hor1[3] + A_mat[2,4] * X_hor1[4] + A_mat[2,5] * X_hor1[5] + A_mat[2,6] * X_hor1[6] + A_mat[2,7] * X_hor1[7] + A_mat[2,8] * X_hor1[8]) + (B_mat[2,1] * U_hor2[1] + B_mat[2,2] * U_hor2[2] + B_mat[2,3] * U_hor2[3] + B_mat[2,4] * U_hor2[4] + B_mat[2,5] * U_hor2[5] + B_mat[2,6] * U_hor2[6]);
    E_hor2[2] := X_hor2[2] - x_ref[2];
    X_hor2[3] := (A_mat[3,1] * X_hor1[1] + A_mat[3,2] * X_hor1[2] + A_mat[3,3] * X_hor1[3] + A_mat[3,4] * X_hor1[4] + A_mat[3,5] * X_hor1[5] + A_mat[3,6] * X_hor1[6] + A_mat[3,7] * X_hor1[7] + A_mat[3,8] * X_hor1[8]) + (B_mat[3,1] * U_hor2[1] + B_mat[3,2] * U_hor2[2] + B_mat[3,3] * U_hor2[3] + B_mat[3,4] * U_hor2[4] + B_mat[3,5] * U_hor2[5] + B_mat[3,6] * U_hor2[6]);
    E_hor2[3] := X_hor2[3] - x_ref[3];
    X_hor2[4] := (A_mat[4,1] * X_hor1[1] + A_mat[4,2] * X_hor1[2] + A_mat[4,3] * X_hor1[3] + A_mat[4,4] * X_hor1[4] + A_mat[4,5] * X_hor1[5] + A_mat[4,6] * X_hor1[6] + A_mat[4,7] * X_hor1[7] + A_mat[4,8] * X_hor1[8]) + (B_mat[4,1] * U_hor2[1] + B_mat[4,2] * U_hor2[2] + B_mat[4,3] * U_hor2[3] + B_mat[4,4] * U_hor2[4] + B_mat[4,5] * U_hor2[5] + B_mat[4,6] * U_hor2[6]);
    E_hor2[4] := X_hor2[4] - x_ref[4];
    X_hor2[5] := (A_mat[5,1] * X_hor1[1] + A_mat[5,2] * X_hor1[2] + A_mat[5,3] * X_hor1[3] + A_mat[5,4] * X_hor1[4] + A_mat[5,5] * X_hor1[5] + A_mat[5,6] * X_hor1[6] + A_mat[5,7] * X_hor1[7] + A_mat[5,8] * X_hor1[8]) + (B_mat[5,1] * U_hor2[1] + B_mat[5,2] * U_hor2[2] + B_mat[5,3] * U_hor2[3] + B_mat[5,4] * U_hor2[4] + B_mat[5,5] * U_hor2[5] + B_mat[5,6] * U_hor2[6]);
    E_hor2[5] := X_hor2[5] - x_ref[5];
    X_hor2[6] := (A_mat[6,1] * X_hor1[1] + A_mat[6,2] * X_hor1[2] + A_mat[6,3] * X_hor1[3] + A_mat[6,4] * X_hor1[4] + A_mat[6,5] * X_hor1[5] + A_mat[6,6] * X_hor1[6] + A_mat[6,7] * X_hor1[7] + A_mat[6,8] * X_hor1[8]) + (B_mat[6,1] * U_hor2[1] + B_mat[6,2] * U_hor2[2] + B_mat[6,3] * U_hor2[3] + B_mat[6,4] * U_hor2[4] + B_mat[6,5] * U_hor2[5] + B_mat[6,6] * U_hor2[6]);
    E_hor2[6] := X_hor2[6] - x_ref[6];
    X_hor2[7] := (A_mat[7,1] * X_hor1[1] + A_mat[7,2] * X_hor1[2] + A_mat[7,3] * X_hor1[3] + A_mat[7,4] * X_hor1[4] + A_mat[7,5] * X_hor1[5] + A_mat[7,6] * X_hor1[6] + A_mat[7,7] * X_hor1[7] + A_mat[7,8] * X_hor1[8]) + (B_mat[7,1] * U_hor2[1] + B_mat[7,2] * U_hor2[2] + B_mat[7,3] * U_hor2[3] + B_mat[7,4] * U_hor2[4] + B_mat[7,5] * U_hor2[5] + B_mat[7,6] * U_hor2[6]);
    E_hor2[7] := X_hor2[7] - x_ref[7];
    X_hor2[8] := (A_mat[8,1] * X_hor1[1] + A_mat[8,2] * X_hor1[2] + A_mat[8,3] * X_hor1[3] + A_mat[8,4] * X_hor1[4] + A_mat[8,5] * X_hor1[5] + A_mat[8,6] * X_hor1[6] + A_mat[8,7] * X_hor1[7] + A_mat[8,8] * X_hor1[8]) + (B_mat[8,1] * U_hor2[1] + B_mat[8,2] * U_hor2[2] + B_mat[8,3] * U_hor2[3] + B_mat[8,4] * U_hor2[4] + B_mat[8,5] * U_hor2[5] + B_mat[8,6] * U_hor2[6]);
    E_hor2[8] := X_hor2[8] - x_ref[8];

    (* Horizon Step k = 3: State Forward Propagation X_hor3 = A*X_hor2 + B*U_hor3 *)
    X_hor3[1] := (A_mat[1,1] * X_hor2[1] + A_mat[1,2] * X_hor2[2] + A_mat[1,3] * X_hor2[3] + A_mat[1,4] * X_hor2[4] + A_mat[1,5] * X_hor2[5] + A_mat[1,6] * X_hor2[6] + A_mat[1,7] * X_hor2[7] + A_mat[1,8] * X_hor2[8]) + (B_mat[1,1] * U_hor3[1] + B_mat[1,2] * U_hor3[2] + B_mat[1,3] * U_hor3[3] + B_mat[1,4] * U_hor3[4] + B_mat[1,5] * U_hor3[5] + B_mat[1,6] * U_hor3[6]);
    E_hor3[1] := X_hor3[1] - x_ref[1];
    X_hor3[2] := (A_mat[2,1] * X_hor2[1] + A_mat[2,2] * X_hor2[2] + A_mat[2,3] * X_hor2[3] + A_mat[2,4] * X_hor2[4] + A_mat[2,5] * X_hor2[5] + A_mat[2,6] * X_hor2[6] + A_mat[2,7] * X_hor2[7] + A_mat[2,8] * X_hor2[8]) + (B_mat[2,1] * U_hor3[1] + B_mat[2,2] * U_hor3[2] + B_mat[2,3] * U_hor3[3] + B_mat[2,4] * U_hor3[4] + B_mat[2,5] * U_hor3[5] + B_mat[2,6] * U_hor3[6]);
    E_hor3[2] := X_hor3[2] - x_ref[2];
    X_hor3[3] := (A_mat[3,1] * X_hor2[1] + A_mat[3,2] * X_hor2[2] + A_mat[3,3] * X_hor2[3] + A_mat[3,4] * X_hor2[4] + A_mat[3,5] * X_hor2[5] + A_mat[3,6] * X_hor2[6] + A_mat[3,7] * X_hor2[7] + A_mat[3,8] * X_hor2[8]) + (B_mat[3,1] * U_hor3[1] + B_mat[3,2] * U_hor3[2] + B_mat[3,3] * U_hor3[3] + B_mat[3,4] * U_hor3[4] + B_mat[3,5] * U_hor3[5] + B_mat[3,6] * U_hor3[6]);
    E_hor3[3] := X_hor3[3] - x_ref[3];
    X_hor3[4] := (A_mat[4,1] * X_hor2[1] + A_mat[4,2] * X_hor2[2] + A_mat[4,3] * X_hor2[3] + A_mat[4,4] * X_hor2[4] + A_mat[4,5] * X_hor2[5] + A_mat[4,6] * X_hor2[6] + A_mat[4,7] * X_hor2[7] + A_mat[4,8] * X_hor2[8]) + (B_mat[4,1] * U_hor3[1] + B_mat[4,2] * U_hor3[2] + B_mat[4,3] * U_hor3[3] + B_mat[4,4] * U_hor3[4] + B_mat[4,5] * U_hor3[5] + B_mat[4,6] * U_hor3[6]);
    E_hor3[4] := X_hor3[4] - x_ref[4];
    X_hor3[5] := (A_mat[5,1] * X_hor2[1] + A_mat[5,2] * X_hor2[2] + A_mat[5,3] * X_hor2[3] + A_mat[5,4] * X_hor2[4] + A_mat[5,5] * X_hor2[5] + A_mat[5,6] * X_hor2[6] + A_mat[5,7] * X_hor2[7] + A_mat[5,8] * X_hor2[8]) + (B_mat[5,1] * U_hor3[1] + B_mat[5,2] * U_hor3[2] + B_mat[5,3] * U_hor3[3] + B_mat[5,4] * U_hor3[4] + B_mat[5,5] * U_hor3[5] + B_mat[5,6] * U_hor3[6]);
    E_hor3[5] := X_hor3[5] - x_ref[5];
    X_hor3[6] := (A_mat[6,1] * X_hor2[1] + A_mat[6,2] * X_hor2[2] + A_mat[6,3] * X_hor2[3] + A_mat[6,4] * X_hor2[4] + A_mat[6,5] * X_hor2[5] + A_mat[6,6] * X_hor2[6] + A_mat[6,7] * X_hor2[7] + A_mat[6,8] * X_hor2[8]) + (B_mat[6,1] * U_hor3[1] + B_mat[6,2] * U_hor3[2] + B_mat[6,3] * U_hor3[3] + B_mat[6,4] * U_hor3[4] + B_mat[6,5] * U_hor3[5] + B_mat[6,6] * U_hor3[6]);
    E_hor3[6] := X_hor3[6] - x_ref[6];
    X_hor3[7] := (A_mat[7,1] * X_hor2[1] + A_mat[7,2] * X_hor2[2] + A_mat[7,3] * X_hor2[3] + A_mat[7,4] * X_hor2[4] + A_mat[7,5] * X_hor2[5] + A_mat[7,6] * X_hor2[6] + A_mat[7,7] * X_hor2[7] + A_mat[7,8] * X_hor2[8]) + (B_mat[7,1] * U_hor3[1] + B_mat[7,2] * U_hor3[2] + B_mat[7,3] * U_hor3[3] + B_mat[7,4] * U_hor3[4] + B_mat[7,5] * U_hor3[5] + B_mat[7,6] * U_hor3[6]);
    E_hor3[7] := X_hor3[7] - x_ref[7];
    X_hor3[8] := (A_mat[8,1] * X_hor2[1] + A_mat[8,2] * X_hor2[2] + A_mat[8,3] * X_hor2[3] + A_mat[8,4] * X_hor2[4] + A_mat[8,5] * X_hor2[5] + A_mat[8,6] * X_hor2[6] + A_mat[8,7] * X_hor2[7] + A_mat[8,8] * X_hor2[8]) + (B_mat[8,1] * U_hor3[1] + B_mat[8,2] * U_hor3[2] + B_mat[8,3] * U_hor3[3] + B_mat[8,4] * U_hor3[4] + B_mat[8,5] * U_hor3[5] + B_mat[8,6] * U_hor3[6]);
    E_hor3[8] := X_hor3[8] - x_ref[8];

    (* Horizon Step k = 4: State Forward Propagation X_hor4 = A*X_hor3 + B*U_hor4 *)
    X_hor4[1] := (A_mat[1,1] * X_hor3[1] + A_mat[1,2] * X_hor3[2] + A_mat[1,3] * X_hor3[3] + A_mat[1,4] * X_hor3[4] + A_mat[1,5] * X_hor3[5] + A_mat[1,6] * X_hor3[6] + A_mat[1,7] * X_hor3[7] + A_mat[1,8] * X_hor3[8]) + (B_mat[1,1] * U_hor4[1] + B_mat[1,2] * U_hor4[2] + B_mat[1,3] * U_hor4[3] + B_mat[1,4] * U_hor4[4] + B_mat[1,5] * U_hor4[5] + B_mat[1,6] * U_hor4[6]);
    E_hor4[1] := X_hor4[1] - x_ref[1];
    X_hor4[2] := (A_mat[2,1] * X_hor3[1] + A_mat[2,2] * X_hor3[2] + A_mat[2,3] * X_hor3[3] + A_mat[2,4] * X_hor3[4] + A_mat[2,5] * X_hor3[5] + A_mat[2,6] * X_hor3[6] + A_mat[2,7] * X_hor3[7] + A_mat[2,8] * X_hor3[8]) + (B_mat[2,1] * U_hor4[1] + B_mat[2,2] * U_hor4[2] + B_mat[2,3] * U_hor4[3] + B_mat[2,4] * U_hor4[4] + B_mat[2,5] * U_hor4[5] + B_mat[2,6] * U_hor4[6]);
    E_hor4[2] := X_hor4[2] - x_ref[2];
    X_hor4[3] := (A_mat[3,1] * X_hor3[1] + A_mat[3,2] * X_hor3[2] + A_mat[3,3] * X_hor3[3] + A_mat[3,4] * X_hor3[4] + A_mat[3,5] * X_hor3[5] + A_mat[3,6] * X_hor3[6] + A_mat[3,7] * X_hor3[7] + A_mat[3,8] * X_hor3[8]) + (B_mat[3,1] * U_hor4[1] + B_mat[3,2] * U_hor4[2] + B_mat[3,3] * U_hor4[3] + B_mat[3,4] * U_hor4[4] + B_mat[3,5] * U_hor4[5] + B_mat[3,6] * U_hor4[6]);
    E_hor4[3] := X_hor4[3] - x_ref[3];
    X_hor4[4] := (A_mat[4,1] * X_hor3[1] + A_mat[4,2] * X_hor3[2] + A_mat[4,3] * X_hor3[3] + A_mat[4,4] * X_hor3[4] + A_mat[4,5] * X_hor3[5] + A_mat[4,6] * X_hor3[6] + A_mat[4,7] * X_hor3[7] + A_mat[4,8] * X_hor3[8]) + (B_mat[4,1] * U_hor4[1] + B_mat[4,2] * U_hor4[2] + B_mat[4,3] * U_hor4[3] + B_mat[4,4] * U_hor4[4] + B_mat[4,5] * U_hor4[5] + B_mat[4,6] * U_hor4[6]);
    E_hor4[4] := X_hor4[4] - x_ref[4];
    X_hor4[5] := (A_mat[5,1] * X_hor3[1] + A_mat[5,2] * X_hor3[2] + A_mat[5,3] * X_hor3[3] + A_mat[5,4] * X_hor3[4] + A_mat[5,5] * X_hor3[5] + A_mat[5,6] * X_hor3[6] + A_mat[5,7] * X_hor3[7] + A_mat[5,8] * X_hor3[8]) + (B_mat[5,1] * U_hor4[1] + B_mat[5,2] * U_hor4[2] + B_mat[5,3] * U_hor4[3] + B_mat[5,4] * U_hor4[4] + B_mat[5,5] * U_hor4[5] + B_mat[5,6] * U_hor4[6]);
    E_hor4[5] := X_hor4[5] - x_ref[5];
    X_hor4[6] := (A_mat[6,1] * X_hor3[1] + A_mat[6,2] * X_hor3[2] + A_mat[6,3] * X_hor3[3] + A_mat[6,4] * X_hor3[4] + A_mat[6,5] * X_hor3[5] + A_mat[6,6] * X_hor3[6] + A_mat[6,7] * X_hor3[7] + A_mat[6,8] * X_hor3[8]) + (B_mat[6,1] * U_hor4[1] + B_mat[6,2] * U_hor4[2] + B_mat[6,3] * U_hor4[3] + B_mat[6,4] * U_hor4[4] + B_mat[6,5] * U_hor4[5] + B_mat[6,6] * U_hor4[6]);
    E_hor4[6] := X_hor4[6] - x_ref[6];
    X_hor4[7] := (A_mat[7,1] * X_hor3[1] + A_mat[7,2] * X_hor3[2] + A_mat[7,3] * X_hor3[3] + A_mat[7,4] * X_hor3[4] + A_mat[7,5] * X_hor3[5] + A_mat[7,6] * X_hor3[6] + A_mat[7,7] * X_hor3[7] + A_mat[7,8] * X_hor3[8]) + (B_mat[7,1] * U_hor4[1] + B_mat[7,2] * U_hor4[2] + B_mat[7,3] * U_hor4[3] + B_mat[7,4] * U_hor4[4] + B_mat[7,5] * U_hor4[5] + B_mat[7,6] * U_hor4[6]);
    E_hor4[7] := X_hor4[7] - x_ref[7];
    X_hor4[8] := (A_mat[8,1] * X_hor3[1] + A_mat[8,2] * X_hor3[2] + A_mat[8,3] * X_hor3[3] + A_mat[8,4] * X_hor3[4] + A_mat[8,5] * X_hor3[5] + A_mat[8,6] * X_hor3[6] + A_mat[8,7] * X_hor3[7] + A_mat[8,8] * X_hor3[8]) + (B_mat[8,1] * U_hor4[1] + B_mat[8,2] * U_hor4[2] + B_mat[8,3] * U_hor4[3] + B_mat[8,4] * U_hor4[4] + B_mat[8,5] * U_hor4[5] + B_mat[8,6] * U_hor4[6]);
    E_hor4[8] := X_hor4[8] - x_ref[8];

    (* Horizon Step k = 5: State Forward Propagation X_hor5 = A*X_hor4 + B*U_hor5 *)
    X_hor5[1] := (A_mat[1,1] * X_hor4[1] + A_mat[1,2] * X_hor4[2] + A_mat[1,3] * X_hor4[3] + A_mat[1,4] * X_hor4[4] + A_mat[1,5] * X_hor4[5] + A_mat[1,6] * X_hor4[6] + A_mat[1,7] * X_hor4[7] + A_mat[1,8] * X_hor4[8]) + (B_mat[1,1] * U_hor5[1] + B_mat[1,2] * U_hor5[2] + B_mat[1,3] * U_hor5[3] + B_mat[1,4] * U_hor5[4] + B_mat[1,5] * U_hor5[5] + B_mat[1,6] * U_hor5[6]);
    E_hor5[1] := X_hor5[1] - x_ref[1];
    X_hor5[2] := (A_mat[2,1] * X_hor4[1] + A_mat[2,2] * X_hor4[2] + A_mat[2,3] * X_hor4[3] + A_mat[2,4] * X_hor4[4] + A_mat[2,5] * X_hor4[5] + A_mat[2,6] * X_hor4[6] + A_mat[2,7] * X_hor4[7] + A_mat[2,8] * X_hor4[8]) + (B_mat[2,1] * U_hor5[1] + B_mat[2,2] * U_hor5[2] + B_mat[2,3] * U_hor5[3] + B_mat[2,4] * U_hor5[4] + B_mat[2,5] * U_hor5[5] + B_mat[2,6] * U_hor5[6]);
    E_hor5[2] := X_hor5[2] - x_ref[2];
    X_hor5[3] := (A_mat[3,1] * X_hor4[1] + A_mat[3,2] * X_hor4[2] + A_mat[3,3] * X_hor4[3] + A_mat[3,4] * X_hor4[4] + A_mat[3,5] * X_hor4[5] + A_mat[3,6] * X_hor4[6] + A_mat[3,7] * X_hor4[7] + A_mat[3,8] * X_hor4[8]) + (B_mat[3,1] * U_hor5[1] + B_mat[3,2] * U_hor5[2] + B_mat[3,3] * U_hor5[3] + B_mat[3,4] * U_hor5[4] + B_mat[3,5] * U_hor5[5] + B_mat[3,6] * U_hor5[6]);
    E_hor5[3] := X_hor5[3] - x_ref[3];
    X_hor5[4] := (A_mat[4,1] * X_hor4[1] + A_mat[4,2] * X_hor4[2] + A_mat[4,3] * X_hor4[3] + A_mat[4,4] * X_hor4[4] + A_mat[4,5] * X_hor4[5] + A_mat[4,6] * X_hor4[6] + A_mat[4,7] * X_hor4[7] + A_mat[4,8] * X_hor4[8]) + (B_mat[4,1] * U_hor5[1] + B_mat[4,2] * U_hor5[2] + B_mat[4,3] * U_hor5[3] + B_mat[4,4] * U_hor5[4] + B_mat[4,5] * U_hor5[5] + B_mat[4,6] * U_hor5[6]);
    E_hor5[4] := X_hor5[4] - x_ref[4];
    X_hor5[5] := (A_mat[5,1] * X_hor4[1] + A_mat[5,2] * X_hor4[2] + A_mat[5,3] * X_hor4[3] + A_mat[5,4] * X_hor4[4] + A_mat[5,5] * X_hor4[5] + A_mat[5,6] * X_hor4[6] + A_mat[5,7] * X_hor4[7] + A_mat[5,8] * X_hor4[8]) + (B_mat[5,1] * U_hor5[1] + B_mat[5,2] * U_hor5[2] + B_mat[5,3] * U_hor5[3] + B_mat[5,4] * U_hor5[4] + B_mat[5,5] * U_hor5[5] + B_mat[5,6] * U_hor5[6]);
    E_hor5[5] := X_hor5[5] - x_ref[5];
    X_hor5[6] := (A_mat[6,1] * X_hor4[1] + A_mat[6,2] * X_hor4[2] + A_mat[6,3] * X_hor4[3] + A_mat[6,4] * X_hor4[4] + A_mat[6,5] * X_hor4[5] + A_mat[6,6] * X_hor4[6] + A_mat[6,7] * X_hor4[7] + A_mat[6,8] * X_hor4[8]) + (B_mat[6,1] * U_hor5[1] + B_mat[6,2] * U_hor5[2] + B_mat[6,3] * U_hor5[3] + B_mat[6,4] * U_hor5[4] + B_mat[6,5] * U_hor5[5] + B_mat[6,6] * U_hor5[6]);
    E_hor5[6] := X_hor5[6] - x_ref[6];
    X_hor5[7] := (A_mat[7,1] * X_hor4[1] + A_mat[7,2] * X_hor4[2] + A_mat[7,3] * X_hor4[3] + A_mat[7,4] * X_hor4[4] + A_mat[7,5] * X_hor4[5] + A_mat[7,6] * X_hor4[6] + A_mat[7,7] * X_hor4[7] + A_mat[7,8] * X_hor4[8]) + (B_mat[7,1] * U_hor5[1] + B_mat[7,2] * U_hor5[2] + B_mat[7,3] * U_hor5[3] + B_mat[7,4] * U_hor5[4] + B_mat[7,5] * U_hor5[5] + B_mat[7,6] * U_hor5[6]);
    E_hor5[7] := X_hor5[7] - x_ref[7];
    X_hor5[8] := (A_mat[8,1] * X_hor4[1] + A_mat[8,2] * X_hor4[2] + A_mat[8,3] * X_hor4[3] + A_mat[8,4] * X_hor4[4] + A_mat[8,5] * X_hor4[5] + A_mat[8,6] * X_hor4[6] + A_mat[8,7] * X_hor4[7] + A_mat[8,8] * X_hor4[8]) + (B_mat[8,1] * U_hor5[1] + B_mat[8,2] * U_hor5[2] + B_mat[8,3] * U_hor5[3] + B_mat[8,4] * U_hor5[4] + B_mat[8,5] * U_hor5[5] + B_mat[8,6] * U_hor5[6]);
    E_hor5[8] := X_hor5[8] - x_ref[8];

    (* Horizon Step k = 6: State Forward Propagation X_hor6 = A*X_hor5 + B*U_hor6 *)
    X_hor6[1] := (A_mat[1,1] * X_hor5[1] + A_mat[1,2] * X_hor5[2] + A_mat[1,3] * X_hor5[3] + A_mat[1,4] * X_hor5[4] + A_mat[1,5] * X_hor5[5] + A_mat[1,6] * X_hor5[6] + A_mat[1,7] * X_hor5[7] + A_mat[1,8] * X_hor5[8]) + (B_mat[1,1] * U_hor6[1] + B_mat[1,2] * U_hor6[2] + B_mat[1,3] * U_hor6[3] + B_mat[1,4] * U_hor6[4] + B_mat[1,5] * U_hor6[5] + B_mat[1,6] * U_hor6[6]);
    E_hor6[1] := X_hor6[1] - x_ref[1];
    X_hor6[2] := (A_mat[2,1] * X_hor5[1] + A_mat[2,2] * X_hor5[2] + A_mat[2,3] * X_hor5[3] + A_mat[2,4] * X_hor5[4] + A_mat[2,5] * X_hor5[5] + A_mat[2,6] * X_hor5[6] + A_mat[2,7] * X_hor5[7] + A_mat[2,8] * X_hor5[8]) + (B_mat[2,1] * U_hor6[1] + B_mat[2,2] * U_hor6[2] + B_mat[2,3] * U_hor6[3] + B_mat[2,4] * U_hor6[4] + B_mat[2,5] * U_hor6[5] + B_mat[2,6] * U_hor6[6]);
    E_hor6[2] := X_hor6[2] - x_ref[2];
    X_hor6[3] := (A_mat[3,1] * X_hor5[1] + A_mat[3,2] * X_hor5[2] + A_mat[3,3] * X_hor5[3] + A_mat[3,4] * X_hor5[4] + A_mat[3,5] * X_hor5[5] + A_mat[3,6] * X_hor5[6] + A_mat[3,7] * X_hor5[7] + A_mat[3,8] * X_hor5[8]) + (B_mat[3,1] * U_hor6[1] + B_mat[3,2] * U_hor6[2] + B_mat[3,3] * U_hor6[3] + B_mat[3,4] * U_hor6[4] + B_mat[3,5] * U_hor6[5] + B_mat[3,6] * U_hor6[6]);
    E_hor6[3] := X_hor6[3] - x_ref[3];
    X_hor6[4] := (A_mat[4,1] * X_hor5[1] + A_mat[4,2] * X_hor5[2] + A_mat[4,3] * X_hor5[3] + A_mat[4,4] * X_hor5[4] + A_mat[4,5] * X_hor5[5] + A_mat[4,6] * X_hor5[6] + A_mat[4,7] * X_hor5[7] + A_mat[4,8] * X_hor5[8]) + (B_mat[4,1] * U_hor6[1] + B_mat[4,2] * U_hor6[2] + B_mat[4,3] * U_hor6[3] + B_mat[4,4] * U_hor6[4] + B_mat[4,5] * U_hor6[5] + B_mat[4,6] * U_hor6[6]);
    E_hor6[4] := X_hor6[4] - x_ref[4];
    X_hor6[5] := (A_mat[5,1] * X_hor5[1] + A_mat[5,2] * X_hor5[2] + A_mat[5,3] * X_hor5[3] + A_mat[5,4] * X_hor5[4] + A_mat[5,5] * X_hor5[5] + A_mat[5,6] * X_hor5[6] + A_mat[5,7] * X_hor5[7] + A_mat[5,8] * X_hor5[8]) + (B_mat[5,1] * U_hor6[1] + B_mat[5,2] * U_hor6[2] + B_mat[5,3] * U_hor6[3] + B_mat[5,4] * U_hor6[4] + B_mat[5,5] * U_hor6[5] + B_mat[5,6] * U_hor6[6]);
    E_hor6[5] := X_hor6[5] - x_ref[5];
    X_hor6[6] := (A_mat[6,1] * X_hor5[1] + A_mat[6,2] * X_hor5[2] + A_mat[6,3] * X_hor5[3] + A_mat[6,4] * X_hor5[4] + A_mat[6,5] * X_hor5[5] + A_mat[6,6] * X_hor5[6] + A_mat[6,7] * X_hor5[7] + A_mat[6,8] * X_hor5[8]) + (B_mat[6,1] * U_hor6[1] + B_mat[6,2] * U_hor6[2] + B_mat[6,3] * U_hor6[3] + B_mat[6,4] * U_hor6[4] + B_mat[6,5] * U_hor6[5] + B_mat[6,6] * U_hor6[6]);
    E_hor6[6] := X_hor6[6] - x_ref[6];
    X_hor6[7] := (A_mat[7,1] * X_hor5[1] + A_mat[7,2] * X_hor5[2] + A_mat[7,3] * X_hor5[3] + A_mat[7,4] * X_hor5[4] + A_mat[7,5] * X_hor5[5] + A_mat[7,6] * X_hor5[6] + A_mat[7,7] * X_hor5[7] + A_mat[7,8] * X_hor5[8]) + (B_mat[7,1] * U_hor6[1] + B_mat[7,2] * U_hor6[2] + B_mat[7,3] * U_hor6[3] + B_mat[7,4] * U_hor6[4] + B_mat[7,5] * U_hor6[5] + B_mat[7,6] * U_hor6[6]);
    E_hor6[7] := X_hor6[7] - x_ref[7];
    X_hor6[8] := (A_mat[8,1] * X_hor5[1] + A_mat[8,2] * X_hor5[2] + A_mat[8,3] * X_hor5[3] + A_mat[8,4] * X_hor5[4] + A_mat[8,5] * X_hor5[5] + A_mat[8,6] * X_hor5[6] + A_mat[8,7] * X_hor5[7] + A_mat[8,8] * X_hor5[8]) + (B_mat[8,1] * U_hor6[1] + B_mat[8,2] * U_hor6[2] + B_mat[8,3] * U_hor6[3] + B_mat[8,4] * U_hor6[4] + B_mat[8,5] * U_hor6[5] + B_mat[8,6] * U_hor6[6]);
    E_hor6[8] := X_hor6[8] - x_ref[8];

    (* Horizon Step k = 7: State Forward Propagation X_hor7 = A*X_hor6 + B*U_hor7 *)
    X_hor7[1] := (A_mat[1,1] * X_hor6[1] + A_mat[1,2] * X_hor6[2] + A_mat[1,3] * X_hor6[3] + A_mat[1,4] * X_hor6[4] + A_mat[1,5] * X_hor6[5] + A_mat[1,6] * X_hor6[6] + A_mat[1,7] * X_hor6[7] + A_mat[1,8] * X_hor6[8]) + (B_mat[1,1] * U_hor7[1] + B_mat[1,2] * U_hor7[2] + B_mat[1,3] * U_hor7[3] + B_mat[1,4] * U_hor7[4] + B_mat[1,5] * U_hor7[5] + B_mat[1,6] * U_hor7[6]);
    E_hor7[1] := X_hor7[1] - x_ref[1];
    X_hor7[2] := (A_mat[2,1] * X_hor6[1] + A_mat[2,2] * X_hor6[2] + A_mat[2,3] * X_hor6[3] + A_mat[2,4] * X_hor6[4] + A_mat[2,5] * X_hor6[5] + A_mat[2,6] * X_hor6[6] + A_mat[2,7] * X_hor6[7] + A_mat[2,8] * X_hor6[8]) + (B_mat[2,1] * U_hor7[1] + B_mat[2,2] * U_hor7[2] + B_mat[2,3] * U_hor7[3] + B_mat[2,4] * U_hor7[4] + B_mat[2,5] * U_hor7[5] + B_mat[2,6] * U_hor7[6]);
    E_hor7[2] := X_hor7[2] - x_ref[2];
    X_hor7[3] := (A_mat[3,1] * X_hor6[1] + A_mat[3,2] * X_hor6[2] + A_mat[3,3] * X_hor6[3] + A_mat[3,4] * X_hor6[4] + A_mat[3,5] * X_hor6[5] + A_mat[3,6] * X_hor6[6] + A_mat[3,7] * X_hor6[7] + A_mat[3,8] * X_hor6[8]) + (B_mat[3,1] * U_hor7[1] + B_mat[3,2] * U_hor7[2] + B_mat[3,3] * U_hor7[3] + B_mat[3,4] * U_hor7[4] + B_mat[3,5] * U_hor7[5] + B_mat[3,6] * U_hor7[6]);
    E_hor7[3] := X_hor7[3] - x_ref[3];
    X_hor7[4] := (A_mat[4,1] * X_hor6[1] + A_mat[4,2] * X_hor6[2] + A_mat[4,3] * X_hor6[3] + A_mat[4,4] * X_hor6[4] + A_mat[4,5] * X_hor6[5] + A_mat[4,6] * X_hor6[6] + A_mat[4,7] * X_hor6[7] + A_mat[4,8] * X_hor6[8]) + (B_mat[4,1] * U_hor7[1] + B_mat[4,2] * U_hor7[2] + B_mat[4,3] * U_hor7[3] + B_mat[4,4] * U_hor7[4] + B_mat[4,5] * U_hor7[5] + B_mat[4,6] * U_hor7[6]);
    E_hor7[4] := X_hor7[4] - x_ref[4];
    X_hor7[5] := (A_mat[5,1] * X_hor6[1] + A_mat[5,2] * X_hor6[2] + A_mat[5,3] * X_hor6[3] + A_mat[5,4] * X_hor6[4] + A_mat[5,5] * X_hor6[5] + A_mat[5,6] * X_hor6[6] + A_mat[5,7] * X_hor6[7] + A_mat[5,8] * X_hor6[8]) + (B_mat[5,1] * U_hor7[1] + B_mat[5,2] * U_hor7[2] + B_mat[5,3] * U_hor7[3] + B_mat[5,4] * U_hor7[4] + B_mat[5,5] * U_hor7[5] + B_mat[5,6] * U_hor7[6]);
    E_hor7[5] := X_hor7[5] - x_ref[5];
    X_hor7[6] := (A_mat[6,1] * X_hor6[1] + A_mat[6,2] * X_hor6[2] + A_mat[6,3] * X_hor6[3] + A_mat[6,4] * X_hor6[4] + A_mat[6,5] * X_hor6[5] + A_mat[6,6] * X_hor6[6] + A_mat[6,7] * X_hor6[7] + A_mat[6,8] * X_hor6[8]) + (B_mat[6,1] * U_hor7[1] + B_mat[6,2] * U_hor7[2] + B_mat[6,3] * U_hor7[3] + B_mat[6,4] * U_hor7[4] + B_mat[6,5] * U_hor7[5] + B_mat[6,6] * U_hor7[6]);
    E_hor7[6] := X_hor7[6] - x_ref[6];
    X_hor7[7] := (A_mat[7,1] * X_hor6[1] + A_mat[7,2] * X_hor6[2] + A_mat[7,3] * X_hor6[3] + A_mat[7,4] * X_hor6[4] + A_mat[7,5] * X_hor6[5] + A_mat[7,6] * X_hor6[6] + A_mat[7,7] * X_hor6[7] + A_mat[7,8] * X_hor6[8]) + (B_mat[7,1] * U_hor7[1] + B_mat[7,2] * U_hor7[2] + B_mat[7,3] * U_hor7[3] + B_mat[7,4] * U_hor7[4] + B_mat[7,5] * U_hor7[5] + B_mat[7,6] * U_hor7[6]);
    E_hor7[7] := X_hor7[7] - x_ref[7];
    X_hor7[8] := (A_mat[8,1] * X_hor6[1] + A_mat[8,2] * X_hor6[2] + A_mat[8,3] * X_hor6[3] + A_mat[8,4] * X_hor6[4] + A_mat[8,5] * X_hor6[5] + A_mat[8,6] * X_hor6[6] + A_mat[8,7] * X_hor6[7] + A_mat[8,8] * X_hor6[8]) + (B_mat[8,1] * U_hor7[1] + B_mat[8,2] * U_hor7[2] + B_mat[8,3] * U_hor7[3] + B_mat[8,4] * U_hor7[4] + B_mat[8,5] * U_hor7[5] + B_mat[8,6] * U_hor7[6]);
    E_hor7[8] := X_hor7[8] - x_ref[8];

    (* Horizon Step k = 8: State Forward Propagation X_hor8 = A*X_hor7 + B*U_hor8 *)
    X_hor8[1] := (A_mat[1,1] * X_hor7[1] + A_mat[1,2] * X_hor7[2] + A_mat[1,3] * X_hor7[3] + A_mat[1,4] * X_hor7[4] + A_mat[1,5] * X_hor7[5] + A_mat[1,6] * X_hor7[6] + A_mat[1,7] * X_hor7[7] + A_mat[1,8] * X_hor7[8]) + (B_mat[1,1] * U_hor8[1] + B_mat[1,2] * U_hor8[2] + B_mat[1,3] * U_hor8[3] + B_mat[1,4] * U_hor8[4] + B_mat[1,5] * U_hor8[5] + B_mat[1,6] * U_hor8[6]);
    E_hor8[1] := X_hor8[1] - x_ref[1];
    X_hor8[2] := (A_mat[2,1] * X_hor7[1] + A_mat[2,2] * X_hor7[2] + A_mat[2,3] * X_hor7[3] + A_mat[2,4] * X_hor7[4] + A_mat[2,5] * X_hor7[5] + A_mat[2,6] * X_hor7[6] + A_mat[2,7] * X_hor7[7] + A_mat[2,8] * X_hor7[8]) + (B_mat[2,1] * U_hor8[1] + B_mat[2,2] * U_hor8[2] + B_mat[2,3] * U_hor8[3] + B_mat[2,4] * U_hor8[4] + B_mat[2,5] * U_hor8[5] + B_mat[2,6] * U_hor8[6]);
    E_hor8[2] := X_hor8[2] - x_ref[2];
    X_hor8[3] := (A_mat[3,1] * X_hor7[1] + A_mat[3,2] * X_hor7[2] + A_mat[3,3] * X_hor7[3] + A_mat[3,4] * X_hor7[4] + A_mat[3,5] * X_hor7[5] + A_mat[3,6] * X_hor7[6] + A_mat[3,7] * X_hor7[7] + A_mat[3,8] * X_hor7[8]) + (B_mat[3,1] * U_hor8[1] + B_mat[3,2] * U_hor8[2] + B_mat[3,3] * U_hor8[3] + B_mat[3,4] * U_hor8[4] + B_mat[3,5] * U_hor8[5] + B_mat[3,6] * U_hor8[6]);
    E_hor8[3] := X_hor8[3] - x_ref[3];
    X_hor8[4] := (A_mat[4,1] * X_hor7[1] + A_mat[4,2] * X_hor7[2] + A_mat[4,3] * X_hor7[3] + A_mat[4,4] * X_hor7[4] + A_mat[4,5] * X_hor7[5] + A_mat[4,6] * X_hor7[6] + A_mat[4,7] * X_hor7[7] + A_mat[4,8] * X_hor7[8]) + (B_mat[4,1] * U_hor8[1] + B_mat[4,2] * U_hor8[2] + B_mat[4,3] * U_hor8[3] + B_mat[4,4] * U_hor8[4] + B_mat[4,5] * U_hor8[5] + B_mat[4,6] * U_hor8[6]);
    E_hor8[4] := X_hor8[4] - x_ref[4];
    X_hor8[5] := (A_mat[5,1] * X_hor7[1] + A_mat[5,2] * X_hor7[2] + A_mat[5,3] * X_hor7[3] + A_mat[5,4] * X_hor7[4] + A_mat[5,5] * X_hor7[5] + A_mat[5,6] * X_hor7[6] + A_mat[5,7] * X_hor7[7] + A_mat[5,8] * X_hor7[8]) + (B_mat[5,1] * U_hor8[1] + B_mat[5,2] * U_hor8[2] + B_mat[5,3] * U_hor8[3] + B_mat[5,4] * U_hor8[4] + B_mat[5,5] * U_hor8[5] + B_mat[5,6] * U_hor8[6]);
    E_hor8[5] := X_hor8[5] - x_ref[5];
    X_hor8[6] := (A_mat[6,1] * X_hor7[1] + A_mat[6,2] * X_hor7[2] + A_mat[6,3] * X_hor7[3] + A_mat[6,4] * X_hor7[4] + A_mat[6,5] * X_hor7[5] + A_mat[6,6] * X_hor7[6] + A_mat[6,7] * X_hor7[7] + A_mat[6,8] * X_hor7[8]) + (B_mat[6,1] * U_hor8[1] + B_mat[6,2] * U_hor8[2] + B_mat[6,3] * U_hor8[3] + B_mat[6,4] * U_hor8[4] + B_mat[6,5] * U_hor8[5] + B_mat[6,6] * U_hor8[6]);
    E_hor8[6] := X_hor8[6] - x_ref[6];
    X_hor8[7] := (A_mat[7,1] * X_hor7[1] + A_mat[7,2] * X_hor7[2] + A_mat[7,3] * X_hor7[3] + A_mat[7,4] * X_hor7[4] + A_mat[7,5] * X_hor7[5] + A_mat[7,6] * X_hor7[6] + A_mat[7,7] * X_hor7[7] + A_mat[7,8] * X_hor7[8]) + (B_mat[7,1] * U_hor8[1] + B_mat[7,2] * U_hor8[2] + B_mat[7,3] * U_hor8[3] + B_mat[7,4] * U_hor8[4] + B_mat[7,5] * U_hor8[5] + B_mat[7,6] * U_hor8[6]);
    E_hor8[7] := X_hor8[7] - x_ref[7];
    X_hor8[8] := (A_mat[8,1] * X_hor7[1] + A_mat[8,2] * X_hor7[2] + A_mat[8,3] * X_hor7[3] + A_mat[8,4] * X_hor7[4] + A_mat[8,5] * X_hor7[5] + A_mat[8,6] * X_hor7[6] + A_mat[8,7] * X_hor7[7] + A_mat[8,8] * X_hor7[8]) + (B_mat[8,1] * U_hor8[1] + B_mat[8,2] * U_hor8[2] + B_mat[8,3] * U_hor8[3] + B_mat[8,4] * U_hor8[4] + B_mat[8,5] * U_hor8[5] + B_mat[8,6] * U_hor8[6]);
    E_hor8[8] := X_hor8[8] - x_ref[8];

(* Terminal Adjoint Co-State Pass 2 *)
Lam8[1] := P_term[1,1] * E_hor8[1] + P_term[1,2] * E_hor8[2] + P_term[1,3] * E_hor8[3] + P_term[1,4] * E_hor8[4] + P_term[1,5] * E_hor8[5] + P_term[1,6] * E_hor8[6] + P_term[1,7] * E_hor8[7] + P_term[1,8] * E_hor8[8];
Lam8[2] := P_term[2,1] * E_hor8[1] + P_term[2,2] * E_hor8[2] + P_term[2,3] * E_hor8[3] + P_term[2,4] * E_hor8[4] + P_term[2,5] * E_hor8[5] + P_term[2,6] * E_hor8[6] + P_term[2,7] * E_hor8[7] + P_term[2,8] * E_hor8[8];
Lam8[3] := P_term[3,1] * E_hor8[1] + P_term[3,2] * E_hor8[2] + P_term[3,3] * E_hor8[3] + P_term[3,4] * E_hor8[4] + P_term[3,5] * E_hor8[5] + P_term[3,6] * E_hor8[6] + P_term[3,7] * E_hor8[7] + P_term[3,8] * E_hor8[8];
Lam8[4] := P_term[4,1] * E_hor8[1] + P_term[4,2] * E_hor8[2] + P_term[4,3] * E_hor8[3] + P_term[4,4] * E_hor8[4] + P_term[4,5] * E_hor8[5] + P_term[4,6] * E_hor8[6] + P_term[4,7] * E_hor8[7] + P_term[4,8] * E_hor8[8];
Lam8[5] := P_term[5,1] * E_hor8[1] + P_term[5,2] * E_hor8[2] + P_term[5,3] * E_hor8[3] + P_term[5,4] * E_hor8[4] + P_term[5,5] * E_hor8[5] + P_term[5,6] * E_hor8[6] + P_term[5,7] * E_hor8[7] + P_term[5,8] * E_hor8[8];
Lam8[6] := P_term[6,1] * E_hor8[1] + P_term[6,2] * E_hor8[2] + P_term[6,3] * E_hor8[3] + P_term[6,4] * E_hor8[4] + P_term[6,5] * E_hor8[5] + P_term[6,6] * E_hor8[6] + P_term[6,7] * E_hor8[7] + P_term[6,8] * E_hor8[8];
Lam8[7] := P_term[7,1] * E_hor8[1] + P_term[7,2] * E_hor8[2] + P_term[7,3] * E_hor8[3] + P_term[7,4] * E_hor8[4] + P_term[7,5] * E_hor8[5] + P_term[7,6] * E_hor8[6] + P_term[7,7] * E_hor8[7] + P_term[7,8] * E_hor8[8];
Lam8[8] := P_term[8,1] * E_hor8[1] + P_term[8,2] * E_hor8[2] + P_term[8,3] * E_hor8[3] + P_term[8,4] * E_hor8[4] + P_term[8,5] * E_hor8[5] + P_term[8,6] * E_hor8[6] + P_term[8,7] * E_hor8[7] + P_term[8,8] * E_hor8[8];

    (* Adjoint Co-State Sweep Step k = 8: Lam8 = Q*E_hor8 + A^T * Lam8 *)
    Lam8[1] := Q_diag[1] * E_hor8[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam8[2] := Q_diag[2] * E_hor8[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam8[3] := Q_diag[3] * E_hor8[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam8[4] := Q_diag[4] * E_hor8[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam8[5] := Q_diag[5] * E_hor8[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam8[6] := Q_diag[6] * E_hor8[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam8[7] := Q_diag[7] * E_hor8[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam8[8] := Q_diag[8] * E_hor8[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 8 *)
    GradU8[1] := R_diag[1] * (U_hor8[1] - U_hor7[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor8[1] - rMPC_StepAlpha * GradU8[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor7[1], du_max[1]);
    U_hor8[1] := LIMIT(u_min[1], U_hor7[1] + rMPC_DeltaU, u_max[1]);
    GradU8[2] := R_diag[2] * (U_hor8[2] - U_hor7[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor8[2] - rMPC_StepAlpha * GradU8[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor7[2], du_max[2]);
    U_hor8[2] := LIMIT(u_min[2], U_hor7[2] + rMPC_DeltaU, u_max[2]);
    GradU8[3] := R_diag[3] * (U_hor8[3] - U_hor7[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor8[3] - rMPC_StepAlpha * GradU8[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor7[3], du_max[3]);
    U_hor8[3] := LIMIT(u_min[3], U_hor7[3] + rMPC_DeltaU, u_max[3]);
    GradU8[4] := R_diag[4] * (U_hor8[4] - U_hor7[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor8[4] - rMPC_StepAlpha * GradU8[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor7[4], du_max[4]);
    U_hor8[4] := LIMIT(u_min[4], U_hor7[4] + rMPC_DeltaU, u_max[4]);
    GradU8[5] := R_diag[5] * (U_hor8[5] - U_hor7[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor8[5] - rMPC_StepAlpha * GradU8[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor7[5], du_max[5]);
    U_hor8[5] := LIMIT(u_min[5], U_hor7[5] + rMPC_DeltaU, u_max[5]);
    GradU8[6] := R_diag[6] * (U_hor8[6] - U_hor7[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor8[6] - rMPC_StepAlpha * GradU8[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor7[6], du_max[6]);
    U_hor8[6] := LIMIT(u_min[6], U_hor7[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 7: Lam7 = Q*E_hor7 + A^T * Lam8 *)
    Lam7[1] := Q_diag[1] * E_hor7[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam7[2] := Q_diag[2] * E_hor7[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam7[3] := Q_diag[3] * E_hor7[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam7[4] := Q_diag[4] * E_hor7[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam7[5] := Q_diag[5] * E_hor7[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam7[6] := Q_diag[6] * E_hor7[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam7[7] := Q_diag[7] * E_hor7[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam7[8] := Q_diag[8] * E_hor7[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 7 *)
    GradU7[1] := R_diag[1] * (U_hor7[1] - U_hor6[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor7[1] - rMPC_StepAlpha * GradU7[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor6[1], du_max[1]);
    U_hor7[1] := LIMIT(u_min[1], U_hor6[1] + rMPC_DeltaU, u_max[1]);
    GradU7[2] := R_diag[2] * (U_hor7[2] - U_hor6[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor7[2] - rMPC_StepAlpha * GradU7[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor6[2], du_max[2]);
    U_hor7[2] := LIMIT(u_min[2], U_hor6[2] + rMPC_DeltaU, u_max[2]);
    GradU7[3] := R_diag[3] * (U_hor7[3] - U_hor6[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor7[3] - rMPC_StepAlpha * GradU7[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor6[3], du_max[3]);
    U_hor7[3] := LIMIT(u_min[3], U_hor6[3] + rMPC_DeltaU, u_max[3]);
    GradU7[4] := R_diag[4] * (U_hor7[4] - U_hor6[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor7[4] - rMPC_StepAlpha * GradU7[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor6[4], du_max[4]);
    U_hor7[4] := LIMIT(u_min[4], U_hor6[4] + rMPC_DeltaU, u_max[4]);
    GradU7[5] := R_diag[5] * (U_hor7[5] - U_hor6[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor7[5] - rMPC_StepAlpha * GradU7[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor6[5], du_max[5]);
    U_hor7[5] := LIMIT(u_min[5], U_hor6[5] + rMPC_DeltaU, u_max[5]);
    GradU7[6] := R_diag[6] * (U_hor7[6] - U_hor6[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor7[6] - rMPC_StepAlpha * GradU7[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor6[6], du_max[6]);
    U_hor7[6] := LIMIT(u_min[6], U_hor6[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 6: Lam6 = Q*E_hor6 + A^T * Lam7 *)
    Lam6[1] := Q_diag[1] * E_hor6[1] + (A_mat[1,1] * Lam7[1] + A_mat[2,1] * Lam7[2] + A_mat[3,1] * Lam7[3] + A_mat[4,1] * Lam7[4] + A_mat[5,1] * Lam7[5] + A_mat[6,1] * Lam7[6] + A_mat[7,1] * Lam7[7] + A_mat[8,1] * Lam7[8]);
    Lam6[2] := Q_diag[2] * E_hor6[2] + (A_mat[1,2] * Lam7[1] + A_mat[2,2] * Lam7[2] + A_mat[3,2] * Lam7[3] + A_mat[4,2] * Lam7[4] + A_mat[5,2] * Lam7[5] + A_mat[6,2] * Lam7[6] + A_mat[7,2] * Lam7[7] + A_mat[8,2] * Lam7[8]);
    Lam6[3] := Q_diag[3] * E_hor6[3] + (A_mat[1,3] * Lam7[1] + A_mat[2,3] * Lam7[2] + A_mat[3,3] * Lam7[3] + A_mat[4,3] * Lam7[4] + A_mat[5,3] * Lam7[5] + A_mat[6,3] * Lam7[6] + A_mat[7,3] * Lam7[7] + A_mat[8,3] * Lam7[8]);
    Lam6[4] := Q_diag[4] * E_hor6[4] + (A_mat[1,4] * Lam7[1] + A_mat[2,4] * Lam7[2] + A_mat[3,4] * Lam7[3] + A_mat[4,4] * Lam7[4] + A_mat[5,4] * Lam7[5] + A_mat[6,4] * Lam7[6] + A_mat[7,4] * Lam7[7] + A_mat[8,4] * Lam7[8]);
    Lam6[5] := Q_diag[5] * E_hor6[5] + (A_mat[1,5] * Lam7[1] + A_mat[2,5] * Lam7[2] + A_mat[3,5] * Lam7[3] + A_mat[4,5] * Lam7[4] + A_mat[5,5] * Lam7[5] + A_mat[6,5] * Lam7[6] + A_mat[7,5] * Lam7[7] + A_mat[8,5] * Lam7[8]);
    Lam6[6] := Q_diag[6] * E_hor6[6] + (A_mat[1,6] * Lam7[1] + A_mat[2,6] * Lam7[2] + A_mat[3,6] * Lam7[3] + A_mat[4,6] * Lam7[4] + A_mat[5,6] * Lam7[5] + A_mat[6,6] * Lam7[6] + A_mat[7,6] * Lam7[7] + A_mat[8,6] * Lam7[8]);
    Lam6[7] := Q_diag[7] * E_hor6[7] + (A_mat[1,7] * Lam7[1] + A_mat[2,7] * Lam7[2] + A_mat[3,7] * Lam7[3] + A_mat[4,7] * Lam7[4] + A_mat[5,7] * Lam7[5] + A_mat[6,7] * Lam7[6] + A_mat[7,7] * Lam7[7] + A_mat[8,7] * Lam7[8]);
    Lam6[8] := Q_diag[8] * E_hor6[8] + (A_mat[1,8] * Lam7[1] + A_mat[2,8] * Lam7[2] + A_mat[3,8] * Lam7[3] + A_mat[4,8] * Lam7[4] + A_mat[5,8] * Lam7[5] + A_mat[6,8] * Lam7[6] + A_mat[7,8] * Lam7[7] + A_mat[8,8] * Lam7[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 6 *)
    GradU6[1] := R_diag[1] * (U_hor6[1] - U_hor5[1]) + (B_mat[1,1] * Lam7[1] + B_mat[2,1] * Lam7[2] + B_mat[3,1] * Lam7[3] + B_mat[4,1] * Lam7[4] + B_mat[5,1] * Lam7[5] + B_mat[6,1] * Lam7[6] + B_mat[7,1] * Lam7[7] + B_mat[8,1] * Lam7[8]);
    rMPC_CandU := U_hor6[1] - rMPC_StepAlpha * GradU6[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor5[1], du_max[1]);
    U_hor6[1] := LIMIT(u_min[1], U_hor5[1] + rMPC_DeltaU, u_max[1]);
    GradU6[2] := R_diag[2] * (U_hor6[2] - U_hor5[2]) + (B_mat[1,2] * Lam7[1] + B_mat[2,2] * Lam7[2] + B_mat[3,2] * Lam7[3] + B_mat[4,2] * Lam7[4] + B_mat[5,2] * Lam7[5] + B_mat[6,2] * Lam7[6] + B_mat[7,2] * Lam7[7] + B_mat[8,2] * Lam7[8]);
    rMPC_CandU := U_hor6[2] - rMPC_StepAlpha * GradU6[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor5[2], du_max[2]);
    U_hor6[2] := LIMIT(u_min[2], U_hor5[2] + rMPC_DeltaU, u_max[2]);
    GradU6[3] := R_diag[3] * (U_hor6[3] - U_hor5[3]) + (B_mat[1,3] * Lam7[1] + B_mat[2,3] * Lam7[2] + B_mat[3,3] * Lam7[3] + B_mat[4,3] * Lam7[4] + B_mat[5,3] * Lam7[5] + B_mat[6,3] * Lam7[6] + B_mat[7,3] * Lam7[7] + B_mat[8,3] * Lam7[8]);
    rMPC_CandU := U_hor6[3] - rMPC_StepAlpha * GradU6[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor5[3], du_max[3]);
    U_hor6[3] := LIMIT(u_min[3], U_hor5[3] + rMPC_DeltaU, u_max[3]);
    GradU6[4] := R_diag[4] * (U_hor6[4] - U_hor5[4]) + (B_mat[1,4] * Lam7[1] + B_mat[2,4] * Lam7[2] + B_mat[3,4] * Lam7[3] + B_mat[4,4] * Lam7[4] + B_mat[5,4] * Lam7[5] + B_mat[6,4] * Lam7[6] + B_mat[7,4] * Lam7[7] + B_mat[8,4] * Lam7[8]);
    rMPC_CandU := U_hor6[4] - rMPC_StepAlpha * GradU6[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor5[4], du_max[4]);
    U_hor6[4] := LIMIT(u_min[4], U_hor5[4] + rMPC_DeltaU, u_max[4]);
    GradU6[5] := R_diag[5] * (U_hor6[5] - U_hor5[5]) + (B_mat[1,5] * Lam7[1] + B_mat[2,5] * Lam7[2] + B_mat[3,5] * Lam7[3] + B_mat[4,5] * Lam7[4] + B_mat[5,5] * Lam7[5] + B_mat[6,5] * Lam7[6] + B_mat[7,5] * Lam7[7] + B_mat[8,5] * Lam7[8]);
    rMPC_CandU := U_hor6[5] - rMPC_StepAlpha * GradU6[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor5[5], du_max[5]);
    U_hor6[5] := LIMIT(u_min[5], U_hor5[5] + rMPC_DeltaU, u_max[5]);
    GradU6[6] := R_diag[6] * (U_hor6[6] - U_hor5[6]) + (B_mat[1,6] * Lam7[1] + B_mat[2,6] * Lam7[2] + B_mat[3,6] * Lam7[3] + B_mat[4,6] * Lam7[4] + B_mat[5,6] * Lam7[5] + B_mat[6,6] * Lam7[6] + B_mat[7,6] * Lam7[7] + B_mat[8,6] * Lam7[8]);
    rMPC_CandU := U_hor6[6] - rMPC_StepAlpha * GradU6[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor5[6], du_max[6]);
    U_hor6[6] := LIMIT(u_min[6], U_hor5[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 5: Lam5 = Q*E_hor5 + A^T * Lam6 *)
    Lam5[1] := Q_diag[1] * E_hor5[1] + (A_mat[1,1] * Lam6[1] + A_mat[2,1] * Lam6[2] + A_mat[3,1] * Lam6[3] + A_mat[4,1] * Lam6[4] + A_mat[5,1] * Lam6[5] + A_mat[6,1] * Lam6[6] + A_mat[7,1] * Lam6[7] + A_mat[8,1] * Lam6[8]);
    Lam5[2] := Q_diag[2] * E_hor5[2] + (A_mat[1,2] * Lam6[1] + A_mat[2,2] * Lam6[2] + A_mat[3,2] * Lam6[3] + A_mat[4,2] * Lam6[4] + A_mat[5,2] * Lam6[5] + A_mat[6,2] * Lam6[6] + A_mat[7,2] * Lam6[7] + A_mat[8,2] * Lam6[8]);
    Lam5[3] := Q_diag[3] * E_hor5[3] + (A_mat[1,3] * Lam6[1] + A_mat[2,3] * Lam6[2] + A_mat[3,3] * Lam6[3] + A_mat[4,3] * Lam6[4] + A_mat[5,3] * Lam6[5] + A_mat[6,3] * Lam6[6] + A_mat[7,3] * Lam6[7] + A_mat[8,3] * Lam6[8]);
    Lam5[4] := Q_diag[4] * E_hor5[4] + (A_mat[1,4] * Lam6[1] + A_mat[2,4] * Lam6[2] + A_mat[3,4] * Lam6[3] + A_mat[4,4] * Lam6[4] + A_mat[5,4] * Lam6[5] + A_mat[6,4] * Lam6[6] + A_mat[7,4] * Lam6[7] + A_mat[8,4] * Lam6[8]);
    Lam5[5] := Q_diag[5] * E_hor5[5] + (A_mat[1,5] * Lam6[1] + A_mat[2,5] * Lam6[2] + A_mat[3,5] * Lam6[3] + A_mat[4,5] * Lam6[4] + A_mat[5,5] * Lam6[5] + A_mat[6,5] * Lam6[6] + A_mat[7,5] * Lam6[7] + A_mat[8,5] * Lam6[8]);
    Lam5[6] := Q_diag[6] * E_hor5[6] + (A_mat[1,6] * Lam6[1] + A_mat[2,6] * Lam6[2] + A_mat[3,6] * Lam6[3] + A_mat[4,6] * Lam6[4] + A_mat[5,6] * Lam6[5] + A_mat[6,6] * Lam6[6] + A_mat[7,6] * Lam6[7] + A_mat[8,6] * Lam6[8]);
    Lam5[7] := Q_diag[7] * E_hor5[7] + (A_mat[1,7] * Lam6[1] + A_mat[2,7] * Lam6[2] + A_mat[3,7] * Lam6[3] + A_mat[4,7] * Lam6[4] + A_mat[5,7] * Lam6[5] + A_mat[6,7] * Lam6[6] + A_mat[7,7] * Lam6[7] + A_mat[8,7] * Lam6[8]);
    Lam5[8] := Q_diag[8] * E_hor5[8] + (A_mat[1,8] * Lam6[1] + A_mat[2,8] * Lam6[2] + A_mat[3,8] * Lam6[3] + A_mat[4,8] * Lam6[4] + A_mat[5,8] * Lam6[5] + A_mat[6,8] * Lam6[6] + A_mat[7,8] * Lam6[7] + A_mat[8,8] * Lam6[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 5 *)
    GradU5[1] := R_diag[1] * (U_hor5[1] - U_hor4[1]) + (B_mat[1,1] * Lam6[1] + B_mat[2,1] * Lam6[2] + B_mat[3,1] * Lam6[3] + B_mat[4,1] * Lam6[4] + B_mat[5,1] * Lam6[5] + B_mat[6,1] * Lam6[6] + B_mat[7,1] * Lam6[7] + B_mat[8,1] * Lam6[8]);
    rMPC_CandU := U_hor5[1] - rMPC_StepAlpha * GradU5[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor4[1], du_max[1]);
    U_hor5[1] := LIMIT(u_min[1], U_hor4[1] + rMPC_DeltaU, u_max[1]);
    GradU5[2] := R_diag[2] * (U_hor5[2] - U_hor4[2]) + (B_mat[1,2] * Lam6[1] + B_mat[2,2] * Lam6[2] + B_mat[3,2] * Lam6[3] + B_mat[4,2] * Lam6[4] + B_mat[5,2] * Lam6[5] + B_mat[6,2] * Lam6[6] + B_mat[7,2] * Lam6[7] + B_mat[8,2] * Lam6[8]);
    rMPC_CandU := U_hor5[2] - rMPC_StepAlpha * GradU5[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor4[2], du_max[2]);
    U_hor5[2] := LIMIT(u_min[2], U_hor4[2] + rMPC_DeltaU, u_max[2]);
    GradU5[3] := R_diag[3] * (U_hor5[3] - U_hor4[3]) + (B_mat[1,3] * Lam6[1] + B_mat[2,3] * Lam6[2] + B_mat[3,3] * Lam6[3] + B_mat[4,3] * Lam6[4] + B_mat[5,3] * Lam6[5] + B_mat[6,3] * Lam6[6] + B_mat[7,3] * Lam6[7] + B_mat[8,3] * Lam6[8]);
    rMPC_CandU := U_hor5[3] - rMPC_StepAlpha * GradU5[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor4[3], du_max[3]);
    U_hor5[3] := LIMIT(u_min[3], U_hor4[3] + rMPC_DeltaU, u_max[3]);
    GradU5[4] := R_diag[4] * (U_hor5[4] - U_hor4[4]) + (B_mat[1,4] * Lam6[1] + B_mat[2,4] * Lam6[2] + B_mat[3,4] * Lam6[3] + B_mat[4,4] * Lam6[4] + B_mat[5,4] * Lam6[5] + B_mat[6,4] * Lam6[6] + B_mat[7,4] * Lam6[7] + B_mat[8,4] * Lam6[8]);
    rMPC_CandU := U_hor5[4] - rMPC_StepAlpha * GradU5[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor4[4], du_max[4]);
    U_hor5[4] := LIMIT(u_min[4], U_hor4[4] + rMPC_DeltaU, u_max[4]);
    GradU5[5] := R_diag[5] * (U_hor5[5] - U_hor4[5]) + (B_mat[1,5] * Lam6[1] + B_mat[2,5] * Lam6[2] + B_mat[3,5] * Lam6[3] + B_mat[4,5] * Lam6[4] + B_mat[5,5] * Lam6[5] + B_mat[6,5] * Lam6[6] + B_mat[7,5] * Lam6[7] + B_mat[8,5] * Lam6[8]);
    rMPC_CandU := U_hor5[5] - rMPC_StepAlpha * GradU5[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor4[5], du_max[5]);
    U_hor5[5] := LIMIT(u_min[5], U_hor4[5] + rMPC_DeltaU, u_max[5]);
    GradU5[6] := R_diag[6] * (U_hor5[6] - U_hor4[6]) + (B_mat[1,6] * Lam6[1] + B_mat[2,6] * Lam6[2] + B_mat[3,6] * Lam6[3] + B_mat[4,6] * Lam6[4] + B_mat[5,6] * Lam6[5] + B_mat[6,6] * Lam6[6] + B_mat[7,6] * Lam6[7] + B_mat[8,6] * Lam6[8]);
    rMPC_CandU := U_hor5[6] - rMPC_StepAlpha * GradU5[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor4[6], du_max[6]);
    U_hor5[6] := LIMIT(u_min[6], U_hor4[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 4: Lam4 = Q*E_hor4 + A^T * Lam5 *)
    Lam4[1] := Q_diag[1] * E_hor4[1] + (A_mat[1,1] * Lam5[1] + A_mat[2,1] * Lam5[2] + A_mat[3,1] * Lam5[3] + A_mat[4,1] * Lam5[4] + A_mat[5,1] * Lam5[5] + A_mat[6,1] * Lam5[6] + A_mat[7,1] * Lam5[7] + A_mat[8,1] * Lam5[8]);
    Lam4[2] := Q_diag[2] * E_hor4[2] + (A_mat[1,2] * Lam5[1] + A_mat[2,2] * Lam5[2] + A_mat[3,2] * Lam5[3] + A_mat[4,2] * Lam5[4] + A_mat[5,2] * Lam5[5] + A_mat[6,2] * Lam5[6] + A_mat[7,2] * Lam5[7] + A_mat[8,2] * Lam5[8]);
    Lam4[3] := Q_diag[3] * E_hor4[3] + (A_mat[1,3] * Lam5[1] + A_mat[2,3] * Lam5[2] + A_mat[3,3] * Lam5[3] + A_mat[4,3] * Lam5[4] + A_mat[5,3] * Lam5[5] + A_mat[6,3] * Lam5[6] + A_mat[7,3] * Lam5[7] + A_mat[8,3] * Lam5[8]);
    Lam4[4] := Q_diag[4] * E_hor4[4] + (A_mat[1,4] * Lam5[1] + A_mat[2,4] * Lam5[2] + A_mat[3,4] * Lam5[3] + A_mat[4,4] * Lam5[4] + A_mat[5,4] * Lam5[5] + A_mat[6,4] * Lam5[6] + A_mat[7,4] * Lam5[7] + A_mat[8,4] * Lam5[8]);
    Lam4[5] := Q_diag[5] * E_hor4[5] + (A_mat[1,5] * Lam5[1] + A_mat[2,5] * Lam5[2] + A_mat[3,5] * Lam5[3] + A_mat[4,5] * Lam5[4] + A_mat[5,5] * Lam5[5] + A_mat[6,5] * Lam5[6] + A_mat[7,5] * Lam5[7] + A_mat[8,5] * Lam5[8]);
    Lam4[6] := Q_diag[6] * E_hor4[6] + (A_mat[1,6] * Lam5[1] + A_mat[2,6] * Lam5[2] + A_mat[3,6] * Lam5[3] + A_mat[4,6] * Lam5[4] + A_mat[5,6] * Lam5[5] + A_mat[6,6] * Lam5[6] + A_mat[7,6] * Lam5[7] + A_mat[8,6] * Lam5[8]);
    Lam4[7] := Q_diag[7] * E_hor4[7] + (A_mat[1,7] * Lam5[1] + A_mat[2,7] * Lam5[2] + A_mat[3,7] * Lam5[3] + A_mat[4,7] * Lam5[4] + A_mat[5,7] * Lam5[5] + A_mat[6,7] * Lam5[6] + A_mat[7,7] * Lam5[7] + A_mat[8,7] * Lam5[8]);
    Lam4[8] := Q_diag[8] * E_hor4[8] + (A_mat[1,8] * Lam5[1] + A_mat[2,8] * Lam5[2] + A_mat[3,8] * Lam5[3] + A_mat[4,8] * Lam5[4] + A_mat[5,8] * Lam5[5] + A_mat[6,8] * Lam5[6] + A_mat[7,8] * Lam5[7] + A_mat[8,8] * Lam5[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 4 *)
    GradU4[1] := R_diag[1] * (U_hor4[1] - U_hor3[1]) + (B_mat[1,1] * Lam5[1] + B_mat[2,1] * Lam5[2] + B_mat[3,1] * Lam5[3] + B_mat[4,1] * Lam5[4] + B_mat[5,1] * Lam5[5] + B_mat[6,1] * Lam5[6] + B_mat[7,1] * Lam5[7] + B_mat[8,1] * Lam5[8]);
    rMPC_CandU := U_hor4[1] - rMPC_StepAlpha * GradU4[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor3[1], du_max[1]);
    U_hor4[1] := LIMIT(u_min[1], U_hor3[1] + rMPC_DeltaU, u_max[1]);
    GradU4[2] := R_diag[2] * (U_hor4[2] - U_hor3[2]) + (B_mat[1,2] * Lam5[1] + B_mat[2,2] * Lam5[2] + B_mat[3,2] * Lam5[3] + B_mat[4,2] * Lam5[4] + B_mat[5,2] * Lam5[5] + B_mat[6,2] * Lam5[6] + B_mat[7,2] * Lam5[7] + B_mat[8,2] * Lam5[8]);
    rMPC_CandU := U_hor4[2] - rMPC_StepAlpha * GradU4[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor3[2], du_max[2]);
    U_hor4[2] := LIMIT(u_min[2], U_hor3[2] + rMPC_DeltaU, u_max[2]);
    GradU4[3] := R_diag[3] * (U_hor4[3] - U_hor3[3]) + (B_mat[1,3] * Lam5[1] + B_mat[2,3] * Lam5[2] + B_mat[3,3] * Lam5[3] + B_mat[4,3] * Lam5[4] + B_mat[5,3] * Lam5[5] + B_mat[6,3] * Lam5[6] + B_mat[7,3] * Lam5[7] + B_mat[8,3] * Lam5[8]);
    rMPC_CandU := U_hor4[3] - rMPC_StepAlpha * GradU4[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor3[3], du_max[3]);
    U_hor4[3] := LIMIT(u_min[3], U_hor3[3] + rMPC_DeltaU, u_max[3]);
    GradU4[4] := R_diag[4] * (U_hor4[4] - U_hor3[4]) + (B_mat[1,4] * Lam5[1] + B_mat[2,4] * Lam5[2] + B_mat[3,4] * Lam5[3] + B_mat[4,4] * Lam5[4] + B_mat[5,4] * Lam5[5] + B_mat[6,4] * Lam5[6] + B_mat[7,4] * Lam5[7] + B_mat[8,4] * Lam5[8]);
    rMPC_CandU := U_hor4[4] - rMPC_StepAlpha * GradU4[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor3[4], du_max[4]);
    U_hor4[4] := LIMIT(u_min[4], U_hor3[4] + rMPC_DeltaU, u_max[4]);
    GradU4[5] := R_diag[5] * (U_hor4[5] - U_hor3[5]) + (B_mat[1,5] * Lam5[1] + B_mat[2,5] * Lam5[2] + B_mat[3,5] * Lam5[3] + B_mat[4,5] * Lam5[4] + B_mat[5,5] * Lam5[5] + B_mat[6,5] * Lam5[6] + B_mat[7,5] * Lam5[7] + B_mat[8,5] * Lam5[8]);
    rMPC_CandU := U_hor4[5] - rMPC_StepAlpha * GradU4[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor3[5], du_max[5]);
    U_hor4[5] := LIMIT(u_min[5], U_hor3[5] + rMPC_DeltaU, u_max[5]);
    GradU4[6] := R_diag[6] * (U_hor4[6] - U_hor3[6]) + (B_mat[1,6] * Lam5[1] + B_mat[2,6] * Lam5[2] + B_mat[3,6] * Lam5[3] + B_mat[4,6] * Lam5[4] + B_mat[5,6] * Lam5[5] + B_mat[6,6] * Lam5[6] + B_mat[7,6] * Lam5[7] + B_mat[8,6] * Lam5[8]);
    rMPC_CandU := U_hor4[6] - rMPC_StepAlpha * GradU4[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor3[6], du_max[6]);
    U_hor4[6] := LIMIT(u_min[6], U_hor3[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 3: Lam3 = Q*E_hor3 + A^T * Lam4 *)
    Lam3[1] := Q_diag[1] * E_hor3[1] + (A_mat[1,1] * Lam4[1] + A_mat[2,1] * Lam4[2] + A_mat[3,1] * Lam4[3] + A_mat[4,1] * Lam4[4] + A_mat[5,1] * Lam4[5] + A_mat[6,1] * Lam4[6] + A_mat[7,1] * Lam4[7] + A_mat[8,1] * Lam4[8]);
    Lam3[2] := Q_diag[2] * E_hor3[2] + (A_mat[1,2] * Lam4[1] + A_mat[2,2] * Lam4[2] + A_mat[3,2] * Lam4[3] + A_mat[4,2] * Lam4[4] + A_mat[5,2] * Lam4[5] + A_mat[6,2] * Lam4[6] + A_mat[7,2] * Lam4[7] + A_mat[8,2] * Lam4[8]);
    Lam3[3] := Q_diag[3] * E_hor3[3] + (A_mat[1,3] * Lam4[1] + A_mat[2,3] * Lam4[2] + A_mat[3,3] * Lam4[3] + A_mat[4,3] * Lam4[4] + A_mat[5,3] * Lam4[5] + A_mat[6,3] * Lam4[6] + A_mat[7,3] * Lam4[7] + A_mat[8,3] * Lam4[8]);
    Lam3[4] := Q_diag[4] * E_hor3[4] + (A_mat[1,4] * Lam4[1] + A_mat[2,4] * Lam4[2] + A_mat[3,4] * Lam4[3] + A_mat[4,4] * Lam4[4] + A_mat[5,4] * Lam4[5] + A_mat[6,4] * Lam4[6] + A_mat[7,4] * Lam4[7] + A_mat[8,4] * Lam4[8]);
    Lam3[5] := Q_diag[5] * E_hor3[5] + (A_mat[1,5] * Lam4[1] + A_mat[2,5] * Lam4[2] + A_mat[3,5] * Lam4[3] + A_mat[4,5] * Lam4[4] + A_mat[5,5] * Lam4[5] + A_mat[6,5] * Lam4[6] + A_mat[7,5] * Lam4[7] + A_mat[8,5] * Lam4[8]);
    Lam3[6] := Q_diag[6] * E_hor3[6] + (A_mat[1,6] * Lam4[1] + A_mat[2,6] * Lam4[2] + A_mat[3,6] * Lam4[3] + A_mat[4,6] * Lam4[4] + A_mat[5,6] * Lam4[5] + A_mat[6,6] * Lam4[6] + A_mat[7,6] * Lam4[7] + A_mat[8,6] * Lam4[8]);
    Lam3[7] := Q_diag[7] * E_hor3[7] + (A_mat[1,7] * Lam4[1] + A_mat[2,7] * Lam4[2] + A_mat[3,7] * Lam4[3] + A_mat[4,7] * Lam4[4] + A_mat[5,7] * Lam4[5] + A_mat[6,7] * Lam4[6] + A_mat[7,7] * Lam4[7] + A_mat[8,7] * Lam4[8]);
    Lam3[8] := Q_diag[8] * E_hor3[8] + (A_mat[1,8] * Lam4[1] + A_mat[2,8] * Lam4[2] + A_mat[3,8] * Lam4[3] + A_mat[4,8] * Lam4[4] + A_mat[5,8] * Lam4[5] + A_mat[6,8] * Lam4[6] + A_mat[7,8] * Lam4[7] + A_mat[8,8] * Lam4[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 3 *)
    GradU3[1] := R_diag[1] * (U_hor3[1] - U_hor2[1]) + (B_mat[1,1] * Lam4[1] + B_mat[2,1] * Lam4[2] + B_mat[3,1] * Lam4[3] + B_mat[4,1] * Lam4[4] + B_mat[5,1] * Lam4[5] + B_mat[6,1] * Lam4[6] + B_mat[7,1] * Lam4[7] + B_mat[8,1] * Lam4[8]);
    rMPC_CandU := U_hor3[1] - rMPC_StepAlpha * GradU3[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor2[1], du_max[1]);
    U_hor3[1] := LIMIT(u_min[1], U_hor2[1] + rMPC_DeltaU, u_max[1]);
    GradU3[2] := R_diag[2] * (U_hor3[2] - U_hor2[2]) + (B_mat[1,2] * Lam4[1] + B_mat[2,2] * Lam4[2] + B_mat[3,2] * Lam4[3] + B_mat[4,2] * Lam4[4] + B_mat[5,2] * Lam4[5] + B_mat[6,2] * Lam4[6] + B_mat[7,2] * Lam4[7] + B_mat[8,2] * Lam4[8]);
    rMPC_CandU := U_hor3[2] - rMPC_StepAlpha * GradU3[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor2[2], du_max[2]);
    U_hor3[2] := LIMIT(u_min[2], U_hor2[2] + rMPC_DeltaU, u_max[2]);
    GradU3[3] := R_diag[3] * (U_hor3[3] - U_hor2[3]) + (B_mat[1,3] * Lam4[1] + B_mat[2,3] * Lam4[2] + B_mat[3,3] * Lam4[3] + B_mat[4,3] * Lam4[4] + B_mat[5,3] * Lam4[5] + B_mat[6,3] * Lam4[6] + B_mat[7,3] * Lam4[7] + B_mat[8,3] * Lam4[8]);
    rMPC_CandU := U_hor3[3] - rMPC_StepAlpha * GradU3[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor2[3], du_max[3]);
    U_hor3[3] := LIMIT(u_min[3], U_hor2[3] + rMPC_DeltaU, u_max[3]);
    GradU3[4] := R_diag[4] * (U_hor3[4] - U_hor2[4]) + (B_mat[1,4] * Lam4[1] + B_mat[2,4] * Lam4[2] + B_mat[3,4] * Lam4[3] + B_mat[4,4] * Lam4[4] + B_mat[5,4] * Lam4[5] + B_mat[6,4] * Lam4[6] + B_mat[7,4] * Lam4[7] + B_mat[8,4] * Lam4[8]);
    rMPC_CandU := U_hor3[4] - rMPC_StepAlpha * GradU3[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor2[4], du_max[4]);
    U_hor3[4] := LIMIT(u_min[4], U_hor2[4] + rMPC_DeltaU, u_max[4]);
    GradU3[5] := R_diag[5] * (U_hor3[5] - U_hor2[5]) + (B_mat[1,5] * Lam4[1] + B_mat[2,5] * Lam4[2] + B_mat[3,5] * Lam4[3] + B_mat[4,5] * Lam4[4] + B_mat[5,5] * Lam4[5] + B_mat[6,5] * Lam4[6] + B_mat[7,5] * Lam4[7] + B_mat[8,5] * Lam4[8]);
    rMPC_CandU := U_hor3[5] - rMPC_StepAlpha * GradU3[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor2[5], du_max[5]);
    U_hor3[5] := LIMIT(u_min[5], U_hor2[5] + rMPC_DeltaU, u_max[5]);
    GradU3[6] := R_diag[6] * (U_hor3[6] - U_hor2[6]) + (B_mat[1,6] * Lam4[1] + B_mat[2,6] * Lam4[2] + B_mat[3,6] * Lam4[3] + B_mat[4,6] * Lam4[4] + B_mat[5,6] * Lam4[5] + B_mat[6,6] * Lam4[6] + B_mat[7,6] * Lam4[7] + B_mat[8,6] * Lam4[8]);
    rMPC_CandU := U_hor3[6] - rMPC_StepAlpha * GradU3[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor2[6], du_max[6]);
    U_hor3[6] := LIMIT(u_min[6], U_hor2[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 2: Lam2 = Q*E_hor2 + A^T * Lam3 *)
    Lam2[1] := Q_diag[1] * E_hor2[1] + (A_mat[1,1] * Lam3[1] + A_mat[2,1] * Lam3[2] + A_mat[3,1] * Lam3[3] + A_mat[4,1] * Lam3[4] + A_mat[5,1] * Lam3[5] + A_mat[6,1] * Lam3[6] + A_mat[7,1] * Lam3[7] + A_mat[8,1] * Lam3[8]);
    Lam2[2] := Q_diag[2] * E_hor2[2] + (A_mat[1,2] * Lam3[1] + A_mat[2,2] * Lam3[2] + A_mat[3,2] * Lam3[3] + A_mat[4,2] * Lam3[4] + A_mat[5,2] * Lam3[5] + A_mat[6,2] * Lam3[6] + A_mat[7,2] * Lam3[7] + A_mat[8,2] * Lam3[8]);
    Lam2[3] := Q_diag[3] * E_hor2[3] + (A_mat[1,3] * Lam3[1] + A_mat[2,3] * Lam3[2] + A_mat[3,3] * Lam3[3] + A_mat[4,3] * Lam3[4] + A_mat[5,3] * Lam3[5] + A_mat[6,3] * Lam3[6] + A_mat[7,3] * Lam3[7] + A_mat[8,3] * Lam3[8]);
    Lam2[4] := Q_diag[4] * E_hor2[4] + (A_mat[1,4] * Lam3[1] + A_mat[2,4] * Lam3[2] + A_mat[3,4] * Lam3[3] + A_mat[4,4] * Lam3[4] + A_mat[5,4] * Lam3[5] + A_mat[6,4] * Lam3[6] + A_mat[7,4] * Lam3[7] + A_mat[8,4] * Lam3[8]);
    Lam2[5] := Q_diag[5] * E_hor2[5] + (A_mat[1,5] * Lam3[1] + A_mat[2,5] * Lam3[2] + A_mat[3,5] * Lam3[3] + A_mat[4,5] * Lam3[4] + A_mat[5,5] * Lam3[5] + A_mat[6,5] * Lam3[6] + A_mat[7,5] * Lam3[7] + A_mat[8,5] * Lam3[8]);
    Lam2[6] := Q_diag[6] * E_hor2[6] + (A_mat[1,6] * Lam3[1] + A_mat[2,6] * Lam3[2] + A_mat[3,6] * Lam3[3] + A_mat[4,6] * Lam3[4] + A_mat[5,6] * Lam3[5] + A_mat[6,6] * Lam3[6] + A_mat[7,6] * Lam3[7] + A_mat[8,6] * Lam3[8]);
    Lam2[7] := Q_diag[7] * E_hor2[7] + (A_mat[1,7] * Lam3[1] + A_mat[2,7] * Lam3[2] + A_mat[3,7] * Lam3[3] + A_mat[4,7] * Lam3[4] + A_mat[5,7] * Lam3[5] + A_mat[6,7] * Lam3[6] + A_mat[7,7] * Lam3[7] + A_mat[8,7] * Lam3[8]);
    Lam2[8] := Q_diag[8] * E_hor2[8] + (A_mat[1,8] * Lam3[1] + A_mat[2,8] * Lam3[2] + A_mat[3,8] * Lam3[3] + A_mat[4,8] * Lam3[4] + A_mat[5,8] * Lam3[5] + A_mat[6,8] * Lam3[6] + A_mat[7,8] * Lam3[7] + A_mat[8,8] * Lam3[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 2 *)
    GradU2[1] := R_diag[1] * (U_hor2[1] - U_hor1[1]) + (B_mat[1,1] * Lam3[1] + B_mat[2,1] * Lam3[2] + B_mat[3,1] * Lam3[3] + B_mat[4,1] * Lam3[4] + B_mat[5,1] * Lam3[5] + B_mat[6,1] * Lam3[6] + B_mat[7,1] * Lam3[7] + B_mat[8,1] * Lam3[8]);
    rMPC_CandU := U_hor2[1] - rMPC_StepAlpha * GradU2[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor1[1], du_max[1]);
    U_hor2[1] := LIMIT(u_min[1], U_hor1[1] + rMPC_DeltaU, u_max[1]);
    GradU2[2] := R_diag[2] * (U_hor2[2] - U_hor1[2]) + (B_mat[1,2] * Lam3[1] + B_mat[2,2] * Lam3[2] + B_mat[3,2] * Lam3[3] + B_mat[4,2] * Lam3[4] + B_mat[5,2] * Lam3[5] + B_mat[6,2] * Lam3[6] + B_mat[7,2] * Lam3[7] + B_mat[8,2] * Lam3[8]);
    rMPC_CandU := U_hor2[2] - rMPC_StepAlpha * GradU2[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor1[2], du_max[2]);
    U_hor2[2] := LIMIT(u_min[2], U_hor1[2] + rMPC_DeltaU, u_max[2]);
    GradU2[3] := R_diag[3] * (U_hor2[3] - U_hor1[3]) + (B_mat[1,3] * Lam3[1] + B_mat[2,3] * Lam3[2] + B_mat[3,3] * Lam3[3] + B_mat[4,3] * Lam3[4] + B_mat[5,3] * Lam3[5] + B_mat[6,3] * Lam3[6] + B_mat[7,3] * Lam3[7] + B_mat[8,3] * Lam3[8]);
    rMPC_CandU := U_hor2[3] - rMPC_StepAlpha * GradU2[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor1[3], du_max[3]);
    U_hor2[3] := LIMIT(u_min[3], U_hor1[3] + rMPC_DeltaU, u_max[3]);
    GradU2[4] := R_diag[4] * (U_hor2[4] - U_hor1[4]) + (B_mat[1,4] * Lam3[1] + B_mat[2,4] * Lam3[2] + B_mat[3,4] * Lam3[3] + B_mat[4,4] * Lam3[4] + B_mat[5,4] * Lam3[5] + B_mat[6,4] * Lam3[6] + B_mat[7,4] * Lam3[7] + B_mat[8,4] * Lam3[8]);
    rMPC_CandU := U_hor2[4] - rMPC_StepAlpha * GradU2[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor1[4], du_max[4]);
    U_hor2[4] := LIMIT(u_min[4], U_hor1[4] + rMPC_DeltaU, u_max[4]);
    GradU2[5] := R_diag[5] * (U_hor2[5] - U_hor1[5]) + (B_mat[1,5] * Lam3[1] + B_mat[2,5] * Lam3[2] + B_mat[3,5] * Lam3[3] + B_mat[4,5] * Lam3[4] + B_mat[5,5] * Lam3[5] + B_mat[6,5] * Lam3[6] + B_mat[7,5] * Lam3[7] + B_mat[8,5] * Lam3[8]);
    rMPC_CandU := U_hor2[5] - rMPC_StepAlpha * GradU2[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor1[5], du_max[5]);
    U_hor2[5] := LIMIT(u_min[5], U_hor1[5] + rMPC_DeltaU, u_max[5]);
    GradU2[6] := R_diag[6] * (U_hor2[6] - U_hor1[6]) + (B_mat[1,6] * Lam3[1] + B_mat[2,6] * Lam3[2] + B_mat[3,6] * Lam3[3] + B_mat[4,6] * Lam3[4] + B_mat[5,6] * Lam3[5] + B_mat[6,6] * Lam3[6] + B_mat[7,6] * Lam3[7] + B_mat[8,6] * Lam3[8]);
    rMPC_CandU := U_hor2[6] - rMPC_StepAlpha * GradU2[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor1[6], du_max[6]);
    U_hor2[6] := LIMIT(u_min[6], U_hor1[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 1: Lam1 = Q*E_hor1 + A^T * Lam2 *)
    Lam1[1] := Q_diag[1] * E_hor1[1] + (A_mat[1,1] * Lam2[1] + A_mat[2,1] * Lam2[2] + A_mat[3,1] * Lam2[3] + A_mat[4,1] * Lam2[4] + A_mat[5,1] * Lam2[5] + A_mat[6,1] * Lam2[6] + A_mat[7,1] * Lam2[7] + A_mat[8,1] * Lam2[8]);
    Lam1[2] := Q_diag[2] * E_hor1[2] + (A_mat[1,2] * Lam2[1] + A_mat[2,2] * Lam2[2] + A_mat[3,2] * Lam2[3] + A_mat[4,2] * Lam2[4] + A_mat[5,2] * Lam2[5] + A_mat[6,2] * Lam2[6] + A_mat[7,2] * Lam2[7] + A_mat[8,2] * Lam2[8]);
    Lam1[3] := Q_diag[3] * E_hor1[3] + (A_mat[1,3] * Lam2[1] + A_mat[2,3] * Lam2[2] + A_mat[3,3] * Lam2[3] + A_mat[4,3] * Lam2[4] + A_mat[5,3] * Lam2[5] + A_mat[6,3] * Lam2[6] + A_mat[7,3] * Lam2[7] + A_mat[8,3] * Lam2[8]);
    Lam1[4] := Q_diag[4] * E_hor1[4] + (A_mat[1,4] * Lam2[1] + A_mat[2,4] * Lam2[2] + A_mat[3,4] * Lam2[3] + A_mat[4,4] * Lam2[4] + A_mat[5,4] * Lam2[5] + A_mat[6,4] * Lam2[6] + A_mat[7,4] * Lam2[7] + A_mat[8,4] * Lam2[8]);
    Lam1[5] := Q_diag[5] * E_hor1[5] + (A_mat[1,5] * Lam2[1] + A_mat[2,5] * Lam2[2] + A_mat[3,5] * Lam2[3] + A_mat[4,5] * Lam2[4] + A_mat[5,5] * Lam2[5] + A_mat[6,5] * Lam2[6] + A_mat[7,5] * Lam2[7] + A_mat[8,5] * Lam2[8]);
    Lam1[6] := Q_diag[6] * E_hor1[6] + (A_mat[1,6] * Lam2[1] + A_mat[2,6] * Lam2[2] + A_mat[3,6] * Lam2[3] + A_mat[4,6] * Lam2[4] + A_mat[5,6] * Lam2[5] + A_mat[6,6] * Lam2[6] + A_mat[7,6] * Lam2[7] + A_mat[8,6] * Lam2[8]);
    Lam1[7] := Q_diag[7] * E_hor1[7] + (A_mat[1,7] * Lam2[1] + A_mat[2,7] * Lam2[2] + A_mat[3,7] * Lam2[3] + A_mat[4,7] * Lam2[4] + A_mat[5,7] * Lam2[5] + A_mat[6,7] * Lam2[6] + A_mat[7,7] * Lam2[7] + A_mat[8,7] * Lam2[8]);
    Lam1[8] := Q_diag[8] * E_hor1[8] + (A_mat[1,8] * Lam2[1] + A_mat[2,8] * Lam2[2] + A_mat[3,8] * Lam2[3] + A_mat[4,8] * Lam2[4] + A_mat[5,8] * Lam2[5] + A_mat[6,8] * Lam2[6] + A_mat[7,8] * Lam2[7] + A_mat[8,8] * Lam2[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 1 *)
    GradU1[1] := R_diag[1] * (U_hor1[1] - u_prev[1]) + (B_mat[1,1] * Lam2[1] + B_mat[2,1] * Lam2[2] + B_mat[3,1] * Lam2[3] + B_mat[4,1] * Lam2[4] + B_mat[5,1] * Lam2[5] + B_mat[6,1] * Lam2[6] + B_mat[7,1] * Lam2[7] + B_mat[8,1] * Lam2[8]);
    rMPC_CandU := U_hor1[1] - rMPC_StepAlpha * GradU1[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - u_prev[1], du_max[1]);
    U_hor1[1] := LIMIT(u_min[1], u_prev[1] + rMPC_DeltaU, u_max[1]);
    GradU1[2] := R_diag[2] * (U_hor1[2] - u_prev[2]) + (B_mat[1,2] * Lam2[1] + B_mat[2,2] * Lam2[2] + B_mat[3,2] * Lam2[3] + B_mat[4,2] * Lam2[4] + B_mat[5,2] * Lam2[5] + B_mat[6,2] * Lam2[6] + B_mat[7,2] * Lam2[7] + B_mat[8,2] * Lam2[8]);
    rMPC_CandU := U_hor1[2] - rMPC_StepAlpha * GradU1[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - u_prev[2], du_max[2]);
    U_hor1[2] := LIMIT(u_min[2], u_prev[2] + rMPC_DeltaU, u_max[2]);
    GradU1[3] := R_diag[3] * (U_hor1[3] - u_prev[3]) + (B_mat[1,3] * Lam2[1] + B_mat[2,3] * Lam2[2] + B_mat[3,3] * Lam2[3] + B_mat[4,3] * Lam2[4] + B_mat[5,3] * Lam2[5] + B_mat[6,3] * Lam2[6] + B_mat[7,3] * Lam2[7] + B_mat[8,3] * Lam2[8]);
    rMPC_CandU := U_hor1[3] - rMPC_StepAlpha * GradU1[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - u_prev[3], du_max[3]);
    U_hor1[3] := LIMIT(u_min[3], u_prev[3] + rMPC_DeltaU, u_max[3]);
    GradU1[4] := R_diag[4] * (U_hor1[4] - u_prev[4]) + (B_mat[1,4] * Lam2[1] + B_mat[2,4] * Lam2[2] + B_mat[3,4] * Lam2[3] + B_mat[4,4] * Lam2[4] + B_mat[5,4] * Lam2[5] + B_mat[6,4] * Lam2[6] + B_mat[7,4] * Lam2[7] + B_mat[8,4] * Lam2[8]);
    rMPC_CandU := U_hor1[4] - rMPC_StepAlpha * GradU1[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - u_prev[4], du_max[4]);
    U_hor1[4] := LIMIT(u_min[4], u_prev[4] + rMPC_DeltaU, u_max[4]);
    GradU1[5] := R_diag[5] * (U_hor1[5] - u_prev[5]) + (B_mat[1,5] * Lam2[1] + B_mat[2,5] * Lam2[2] + B_mat[3,5] * Lam2[3] + B_mat[4,5] * Lam2[4] + B_mat[5,5] * Lam2[5] + B_mat[6,5] * Lam2[6] + B_mat[7,5] * Lam2[7] + B_mat[8,5] * Lam2[8]);
    rMPC_CandU := U_hor1[5] - rMPC_StepAlpha * GradU1[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - u_prev[5], du_max[5]);
    U_hor1[5] := LIMIT(u_min[5], u_prev[5] + rMPC_DeltaU, u_max[5]);
    GradU1[6] := R_diag[6] * (U_hor1[6] - u_prev[6]) + (B_mat[1,6] * Lam2[1] + B_mat[2,6] * Lam2[2] + B_mat[3,6] * Lam2[3] + B_mat[4,6] * Lam2[4] + B_mat[5,6] * Lam2[5] + B_mat[6,6] * Lam2[6] + B_mat[7,6] * Lam2[7] + B_mat[8,6] * Lam2[8]);
    rMPC_CandU := U_hor1[6] - rMPC_StepAlpha * GradU1[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - u_prev[6], du_max[6]);
    U_hor1[6] := LIMIT(u_min[6], u_prev[6] + rMPC_DeltaU, u_max[6]);

(* --- 3.4B PGD Optimization Pass 3: Final Convergence Sweep Across N=8 Horizon --- *)
    (* Horizon Step k = 1: State Forward Propagation X_hor1 = A*x_hat + B*U_hor1 *)
    X_hor1[1] := (A_mat[1,1] * x_hat[1] + A_mat[1,2] * x_hat[2] + A_mat[1,3] * x_hat[3] + A_mat[1,4] * x_hat[4] + A_mat[1,5] * x_hat[5] + A_mat[1,6] * x_hat[6] + A_mat[1,7] * x_hat[7] + A_mat[1,8] * x_hat[8]) + (B_mat[1,1] * U_hor1[1] + B_mat[1,2] * U_hor1[2] + B_mat[1,3] * U_hor1[3] + B_mat[1,4] * U_hor1[4] + B_mat[1,5] * U_hor1[5] + B_mat[1,6] * U_hor1[6]);
    E_hor1[1] := X_hor1[1] - x_ref[1];
    X_hor1[2] := (A_mat[2,1] * x_hat[1] + A_mat[2,2] * x_hat[2] + A_mat[2,3] * x_hat[3] + A_mat[2,4] * x_hat[4] + A_mat[2,5] * x_hat[5] + A_mat[2,6] * x_hat[6] + A_mat[2,7] * x_hat[7] + A_mat[2,8] * x_hat[8]) + (B_mat[2,1] * U_hor1[1] + B_mat[2,2] * U_hor1[2] + B_mat[2,3] * U_hor1[3] + B_mat[2,4] * U_hor1[4] + B_mat[2,5] * U_hor1[5] + B_mat[2,6] * U_hor1[6]);
    E_hor1[2] := X_hor1[2] - x_ref[2];
    X_hor1[3] := (A_mat[3,1] * x_hat[1] + A_mat[3,2] * x_hat[2] + A_mat[3,3] * x_hat[3] + A_mat[3,4] * x_hat[4] + A_mat[3,5] * x_hat[5] + A_mat[3,6] * x_hat[6] + A_mat[3,7] * x_hat[7] + A_mat[3,8] * x_hat[8]) + (B_mat[3,1] * U_hor1[1] + B_mat[3,2] * U_hor1[2] + B_mat[3,3] * U_hor1[3] + B_mat[3,4] * U_hor1[4] + B_mat[3,5] * U_hor1[5] + B_mat[3,6] * U_hor1[6]);
    E_hor1[3] := X_hor1[3] - x_ref[3];
    X_hor1[4] := (A_mat[4,1] * x_hat[1] + A_mat[4,2] * x_hat[2] + A_mat[4,3] * x_hat[3] + A_mat[4,4] * x_hat[4] + A_mat[4,5] * x_hat[5] + A_mat[4,6] * x_hat[6] + A_mat[4,7] * x_hat[7] + A_mat[4,8] * x_hat[8]) + (B_mat[4,1] * U_hor1[1] + B_mat[4,2] * U_hor1[2] + B_mat[4,3] * U_hor1[3] + B_mat[4,4] * U_hor1[4] + B_mat[4,5] * U_hor1[5] + B_mat[4,6] * U_hor1[6]);
    E_hor1[4] := X_hor1[4] - x_ref[4];
    X_hor1[5] := (A_mat[5,1] * x_hat[1] + A_mat[5,2] * x_hat[2] + A_mat[5,3] * x_hat[3] + A_mat[5,4] * x_hat[4] + A_mat[5,5] * x_hat[5] + A_mat[5,6] * x_hat[6] + A_mat[5,7] * x_hat[7] + A_mat[5,8] * x_hat[8]) + (B_mat[5,1] * U_hor1[1] + B_mat[5,2] * U_hor1[2] + B_mat[5,3] * U_hor1[3] + B_mat[5,4] * U_hor1[4] + B_mat[5,5] * U_hor1[5] + B_mat[5,6] * U_hor1[6]);
    E_hor1[5] := X_hor1[5] - x_ref[5];
    X_hor1[6] := (A_mat[6,1] * x_hat[1] + A_mat[6,2] * x_hat[2] + A_mat[6,3] * x_hat[3] + A_mat[6,4] * x_hat[4] + A_mat[6,5] * x_hat[5] + A_mat[6,6] * x_hat[6] + A_mat[6,7] * x_hat[7] + A_mat[6,8] * x_hat[8]) + (B_mat[6,1] * U_hor1[1] + B_mat[6,2] * U_hor1[2] + B_mat[6,3] * U_hor1[3] + B_mat[6,4] * U_hor1[4] + B_mat[6,5] * U_hor1[5] + B_mat[6,6] * U_hor1[6]);
    E_hor1[6] := X_hor1[6] - x_ref[6];
    X_hor1[7] := (A_mat[7,1] * x_hat[1] + A_mat[7,2] * x_hat[2] + A_mat[7,3] * x_hat[3] + A_mat[7,4] * x_hat[4] + A_mat[7,5] * x_hat[5] + A_mat[7,6] * x_hat[6] + A_mat[7,7] * x_hat[7] + A_mat[7,8] * x_hat[8]) + (B_mat[7,1] * U_hor1[1] + B_mat[7,2] * U_hor1[2] + B_mat[7,3] * U_hor1[3] + B_mat[7,4] * U_hor1[4] + B_mat[7,5] * U_hor1[5] + B_mat[7,6] * U_hor1[6]);
    E_hor1[7] := X_hor1[7] - x_ref[7];
    X_hor1[8] := (A_mat[8,1] * x_hat[1] + A_mat[8,2] * x_hat[2] + A_mat[8,3] * x_hat[3] + A_mat[8,4] * x_hat[4] + A_mat[8,5] * x_hat[5] + A_mat[8,6] * x_hat[6] + A_mat[8,7] * x_hat[7] + A_mat[8,8] * x_hat[8]) + (B_mat[8,1] * U_hor1[1] + B_mat[8,2] * U_hor1[2] + B_mat[8,3] * U_hor1[3] + B_mat[8,4] * U_hor1[4] + B_mat[8,5] * U_hor1[5] + B_mat[8,6] * U_hor1[6]);
    E_hor1[8] := X_hor1[8] - x_ref[8];

    (* Horizon Step k = 2: State Forward Propagation X_hor2 = A*X_hor1 + B*U_hor2 *)
    X_hor2[1] := (A_mat[1,1] * X_hor1[1] + A_mat[1,2] * X_hor1[2] + A_mat[1,3] * X_hor1[3] + A_mat[1,4] * X_hor1[4] + A_mat[1,5] * X_hor1[5] + A_mat[1,6] * X_hor1[6] + A_mat[1,7] * X_hor1[7] + A_mat[1,8] * X_hor1[8]) + (B_mat[1,1] * U_hor2[1] + B_mat[1,2] * U_hor2[2] + B_mat[1,3] * U_hor2[3] + B_mat[1,4] * U_hor2[4] + B_mat[1,5] * U_hor2[5] + B_mat[1,6] * U_hor2[6]);
    E_hor2[1] := X_hor2[1] - x_ref[1];
    X_hor2[2] := (A_mat[2,1] * X_hor1[1] + A_mat[2,2] * X_hor1[2] + A_mat[2,3] * X_hor1[3] + A_mat[2,4] * X_hor1[4] + A_mat[2,5] * X_hor1[5] + A_mat[2,6] * X_hor1[6] + A_mat[2,7] * X_hor1[7] + A_mat[2,8] * X_hor1[8]) + (B_mat[2,1] * U_hor2[1] + B_mat[2,2] * U_hor2[2] + B_mat[2,3] * U_hor2[3] + B_mat[2,4] * U_hor2[4] + B_mat[2,5] * U_hor2[5] + B_mat[2,6] * U_hor2[6]);
    E_hor2[2] := X_hor2[2] - x_ref[2];
    X_hor2[3] := (A_mat[3,1] * X_hor1[1] + A_mat[3,2] * X_hor1[2] + A_mat[3,3] * X_hor1[3] + A_mat[3,4] * X_hor1[4] + A_mat[3,5] * X_hor1[5] + A_mat[3,6] * X_hor1[6] + A_mat[3,7] * X_hor1[7] + A_mat[3,8] * X_hor1[8]) + (B_mat[3,1] * U_hor2[1] + B_mat[3,2] * U_hor2[2] + B_mat[3,3] * U_hor2[3] + B_mat[3,4] * U_hor2[4] + B_mat[3,5] * U_hor2[5] + B_mat[3,6] * U_hor2[6]);
    E_hor2[3] := X_hor2[3] - x_ref[3];
    X_hor2[4] := (A_mat[4,1] * X_hor1[1] + A_mat[4,2] * X_hor1[2] + A_mat[4,3] * X_hor1[3] + A_mat[4,4] * X_hor1[4] + A_mat[4,5] * X_hor1[5] + A_mat[4,6] * X_hor1[6] + A_mat[4,7] * X_hor1[7] + A_mat[4,8] * X_hor1[8]) + (B_mat[4,1] * U_hor2[1] + B_mat[4,2] * U_hor2[2] + B_mat[4,3] * U_hor2[3] + B_mat[4,4] * U_hor2[4] + B_mat[4,5] * U_hor2[5] + B_mat[4,6] * U_hor2[6]);
    E_hor2[4] := X_hor2[4] - x_ref[4];
    X_hor2[5] := (A_mat[5,1] * X_hor1[1] + A_mat[5,2] * X_hor1[2] + A_mat[5,3] * X_hor1[3] + A_mat[5,4] * X_hor1[4] + A_mat[5,5] * X_hor1[5] + A_mat[5,6] * X_hor1[6] + A_mat[5,7] * X_hor1[7] + A_mat[5,8] * X_hor1[8]) + (B_mat[5,1] * U_hor2[1] + B_mat[5,2] * U_hor2[2] + B_mat[5,3] * U_hor2[3] + B_mat[5,4] * U_hor2[4] + B_mat[5,5] * U_hor2[5] + B_mat[5,6] * U_hor2[6]);
    E_hor2[5] := X_hor2[5] - x_ref[5];
    X_hor2[6] := (A_mat[6,1] * X_hor1[1] + A_mat[6,2] * X_hor1[2] + A_mat[6,3] * X_hor1[3] + A_mat[6,4] * X_hor1[4] + A_mat[6,5] * X_hor1[5] + A_mat[6,6] * X_hor1[6] + A_mat[6,7] * X_hor1[7] + A_mat[6,8] * X_hor1[8]) + (B_mat[6,1] * U_hor2[1] + B_mat[6,2] * U_hor2[2] + B_mat[6,3] * U_hor2[3] + B_mat[6,4] * U_hor2[4] + B_mat[6,5] * U_hor2[5] + B_mat[6,6] * U_hor2[6]);
    E_hor2[6] := X_hor2[6] - x_ref[6];
    X_hor2[7] := (A_mat[7,1] * X_hor1[1] + A_mat[7,2] * X_hor1[2] + A_mat[7,3] * X_hor1[3] + A_mat[7,4] * X_hor1[4] + A_mat[7,5] * X_hor1[5] + A_mat[7,6] * X_hor1[6] + A_mat[7,7] * X_hor1[7] + A_mat[7,8] * X_hor1[8]) + (B_mat[7,1] * U_hor2[1] + B_mat[7,2] * U_hor2[2] + B_mat[7,3] * U_hor2[3] + B_mat[7,4] * U_hor2[4] + B_mat[7,5] * U_hor2[5] + B_mat[7,6] * U_hor2[6]);
    E_hor2[7] := X_hor2[7] - x_ref[7];
    X_hor2[8] := (A_mat[8,1] * X_hor1[1] + A_mat[8,2] * X_hor1[2] + A_mat[8,3] * X_hor1[3] + A_mat[8,4] * X_hor1[4] + A_mat[8,5] * X_hor1[5] + A_mat[8,6] * X_hor1[6] + A_mat[8,7] * X_hor1[7] + A_mat[8,8] * X_hor1[8]) + (B_mat[8,1] * U_hor2[1] + B_mat[8,2] * U_hor2[2] + B_mat[8,3] * U_hor2[3] + B_mat[8,4] * U_hor2[4] + B_mat[8,5] * U_hor2[5] + B_mat[8,6] * U_hor2[6]);
    E_hor2[8] := X_hor2[8] - x_ref[8];

    (* Horizon Step k = 3: State Forward Propagation X_hor3 = A*X_hor2 + B*U_hor3 *)
    X_hor3[1] := (A_mat[1,1] * X_hor2[1] + A_mat[1,2] * X_hor2[2] + A_mat[1,3] * X_hor2[3] + A_mat[1,4] * X_hor2[4] + A_mat[1,5] * X_hor2[5] + A_mat[1,6] * X_hor2[6] + A_mat[1,7] * X_hor2[7] + A_mat[1,8] * X_hor2[8]) + (B_mat[1,1] * U_hor3[1] + B_mat[1,2] * U_hor3[2] + B_mat[1,3] * U_hor3[3] + B_mat[1,4] * U_hor3[4] + B_mat[1,5] * U_hor3[5] + B_mat[1,6] * U_hor3[6]);
    E_hor3[1] := X_hor3[1] - x_ref[1];
    X_hor3[2] := (A_mat[2,1] * X_hor2[1] + A_mat[2,2] * X_hor2[2] + A_mat[2,3] * X_hor2[3] + A_mat[2,4] * X_hor2[4] + A_mat[2,5] * X_hor2[5] + A_mat[2,6] * X_hor2[6] + A_mat[2,7] * X_hor2[7] + A_mat[2,8] * X_hor2[8]) + (B_mat[2,1] * U_hor3[1] + B_mat[2,2] * U_hor3[2] + B_mat[2,3] * U_hor3[3] + B_mat[2,4] * U_hor3[4] + B_mat[2,5] * U_hor3[5] + B_mat[2,6] * U_hor3[6]);
    E_hor3[2] := X_hor3[2] - x_ref[2];
    X_hor3[3] := (A_mat[3,1] * X_hor2[1] + A_mat[3,2] * X_hor2[2] + A_mat[3,3] * X_hor2[3] + A_mat[3,4] * X_hor2[4] + A_mat[3,5] * X_hor2[5] + A_mat[3,6] * X_hor2[6] + A_mat[3,7] * X_hor2[7] + A_mat[3,8] * X_hor2[8]) + (B_mat[3,1] * U_hor3[1] + B_mat[3,2] * U_hor3[2] + B_mat[3,3] * U_hor3[3] + B_mat[3,4] * U_hor3[4] + B_mat[3,5] * U_hor3[5] + B_mat[3,6] * U_hor3[6]);
    E_hor3[3] := X_hor3[3] - x_ref[3];
    X_hor3[4] := (A_mat[4,1] * X_hor2[1] + A_mat[4,2] * X_hor2[2] + A_mat[4,3] * X_hor2[3] + A_mat[4,4] * X_hor2[4] + A_mat[4,5] * X_hor2[5] + A_mat[4,6] * X_hor2[6] + A_mat[4,7] * X_hor2[7] + A_mat[4,8] * X_hor2[8]) + (B_mat[4,1] * U_hor3[1] + B_mat[4,2] * U_hor3[2] + B_mat[4,3] * U_hor3[3] + B_mat[4,4] * U_hor3[4] + B_mat[4,5] * U_hor3[5] + B_mat[4,6] * U_hor3[6]);
    E_hor3[4] := X_hor3[4] - x_ref[4];
    X_hor3[5] := (A_mat[5,1] * X_hor2[1] + A_mat[5,2] * X_hor2[2] + A_mat[5,3] * X_hor2[3] + A_mat[5,4] * X_hor2[4] + A_mat[5,5] * X_hor2[5] + A_mat[5,6] * X_hor2[6] + A_mat[5,7] * X_hor2[7] + A_mat[5,8] * X_hor2[8]) + (B_mat[5,1] * U_hor3[1] + B_mat[5,2] * U_hor3[2] + B_mat[5,3] * U_hor3[3] + B_mat[5,4] * U_hor3[4] + B_mat[5,5] * U_hor3[5] + B_mat[5,6] * U_hor3[6]);
    E_hor3[5] := X_hor3[5] - x_ref[5];
    X_hor3[6] := (A_mat[6,1] * X_hor2[1] + A_mat[6,2] * X_hor2[2] + A_mat[6,3] * X_hor2[3] + A_mat[6,4] * X_hor2[4] + A_mat[6,5] * X_hor2[5] + A_mat[6,6] * X_hor2[6] + A_mat[6,7] * X_hor2[7] + A_mat[6,8] * X_hor2[8]) + (B_mat[6,1] * U_hor3[1] + B_mat[6,2] * U_hor3[2] + B_mat[6,3] * U_hor3[3] + B_mat[6,4] * U_hor3[4] + B_mat[6,5] * U_hor3[5] + B_mat[6,6] * U_hor3[6]);
    E_hor3[6] := X_hor3[6] - x_ref[6];
    X_hor3[7] := (A_mat[7,1] * X_hor2[1] + A_mat[7,2] * X_hor2[2] + A_mat[7,3] * X_hor2[3] + A_mat[7,4] * X_hor2[4] + A_mat[7,5] * X_hor2[5] + A_mat[7,6] * X_hor2[6] + A_mat[7,7] * X_hor2[7] + A_mat[7,8] * X_hor2[8]) + (B_mat[7,1] * U_hor3[1] + B_mat[7,2] * U_hor3[2] + B_mat[7,3] * U_hor3[3] + B_mat[7,4] * U_hor3[4] + B_mat[7,5] * U_hor3[5] + B_mat[7,6] * U_hor3[6]);
    E_hor3[7] := X_hor3[7] - x_ref[7];
    X_hor3[8] := (A_mat[8,1] * X_hor2[1] + A_mat[8,2] * X_hor2[2] + A_mat[8,3] * X_hor2[3] + A_mat[8,4] * X_hor2[4] + A_mat[8,5] * X_hor2[5] + A_mat[8,6] * X_hor2[6] + A_mat[8,7] * X_hor2[7] + A_mat[8,8] * X_hor2[8]) + (B_mat[8,1] * U_hor3[1] + B_mat[8,2] * U_hor3[2] + B_mat[8,3] * U_hor3[3] + B_mat[8,4] * U_hor3[4] + B_mat[8,5] * U_hor3[5] + B_mat[8,6] * U_hor3[6]);
    E_hor3[8] := X_hor3[8] - x_ref[8];

    (* Horizon Step k = 4: State Forward Propagation X_hor4 = A*X_hor3 + B*U_hor4 *)
    X_hor4[1] := (A_mat[1,1] * X_hor3[1] + A_mat[1,2] * X_hor3[2] + A_mat[1,3] * X_hor3[3] + A_mat[1,4] * X_hor3[4] + A_mat[1,5] * X_hor3[5] + A_mat[1,6] * X_hor3[6] + A_mat[1,7] * X_hor3[7] + A_mat[1,8] * X_hor3[8]) + (B_mat[1,1] * U_hor4[1] + B_mat[1,2] * U_hor4[2] + B_mat[1,3] * U_hor4[3] + B_mat[1,4] * U_hor4[4] + B_mat[1,5] * U_hor4[5] + B_mat[1,6] * U_hor4[6]);
    E_hor4[1] := X_hor4[1] - x_ref[1];
    X_hor4[2] := (A_mat[2,1] * X_hor3[1] + A_mat[2,2] * X_hor3[2] + A_mat[2,3] * X_hor3[3] + A_mat[2,4] * X_hor3[4] + A_mat[2,5] * X_hor3[5] + A_mat[2,6] * X_hor3[6] + A_mat[2,7] * X_hor3[7] + A_mat[2,8] * X_hor3[8]) + (B_mat[2,1] * U_hor4[1] + B_mat[2,2] * U_hor4[2] + B_mat[2,3] * U_hor4[3] + B_mat[2,4] * U_hor4[4] + B_mat[2,5] * U_hor4[5] + B_mat[2,6] * U_hor4[6]);
    E_hor4[2] := X_hor4[2] - x_ref[2];
    X_hor4[3] := (A_mat[3,1] * X_hor3[1] + A_mat[3,2] * X_hor3[2] + A_mat[3,3] * X_hor3[3] + A_mat[3,4] * X_hor3[4] + A_mat[3,5] * X_hor3[5] + A_mat[3,6] * X_hor3[6] + A_mat[3,7] * X_hor3[7] + A_mat[3,8] * X_hor3[8]) + (B_mat[3,1] * U_hor4[1] + B_mat[3,2] * U_hor4[2] + B_mat[3,3] * U_hor4[3] + B_mat[3,4] * U_hor4[4] + B_mat[3,5] * U_hor4[5] + B_mat[3,6] * U_hor4[6]);
    E_hor4[3] := X_hor4[3] - x_ref[3];
    X_hor4[4] := (A_mat[4,1] * X_hor3[1] + A_mat[4,2] * X_hor3[2] + A_mat[4,3] * X_hor3[3] + A_mat[4,4] * X_hor3[4] + A_mat[4,5] * X_hor3[5] + A_mat[4,6] * X_hor3[6] + A_mat[4,7] * X_hor3[7] + A_mat[4,8] * X_hor3[8]) + (B_mat[4,1] * U_hor4[1] + B_mat[4,2] * U_hor4[2] + B_mat[4,3] * U_hor4[3] + B_mat[4,4] * U_hor4[4] + B_mat[4,5] * U_hor4[5] + B_mat[4,6] * U_hor4[6]);
    E_hor4[4] := X_hor4[4] - x_ref[4];
    X_hor4[5] := (A_mat[5,1] * X_hor3[1] + A_mat[5,2] * X_hor3[2] + A_mat[5,3] * X_hor3[3] + A_mat[5,4] * X_hor3[4] + A_mat[5,5] * X_hor3[5] + A_mat[5,6] * X_hor3[6] + A_mat[5,7] * X_hor3[7] + A_mat[5,8] * X_hor3[8]) + (B_mat[5,1] * U_hor4[1] + B_mat[5,2] * U_hor4[2] + B_mat[5,3] * U_hor4[3] + B_mat[5,4] * U_hor4[4] + B_mat[5,5] * U_hor4[5] + B_mat[5,6] * U_hor4[6]);
    E_hor4[5] := X_hor4[5] - x_ref[5];
    X_hor4[6] := (A_mat[6,1] * X_hor3[1] + A_mat[6,2] * X_hor3[2] + A_mat[6,3] * X_hor3[3] + A_mat[6,4] * X_hor3[4] + A_mat[6,5] * X_hor3[5] + A_mat[6,6] * X_hor3[6] + A_mat[6,7] * X_hor3[7] + A_mat[6,8] * X_hor3[8]) + (B_mat[6,1] * U_hor4[1] + B_mat[6,2] * U_hor4[2] + B_mat[6,3] * U_hor4[3] + B_mat[6,4] * U_hor4[4] + B_mat[6,5] * U_hor4[5] + B_mat[6,6] * U_hor4[6]);
    E_hor4[6] := X_hor4[6] - x_ref[6];
    X_hor4[7] := (A_mat[7,1] * X_hor3[1] + A_mat[7,2] * X_hor3[2] + A_mat[7,3] * X_hor3[3] + A_mat[7,4] * X_hor3[4] + A_mat[7,5] * X_hor3[5] + A_mat[7,6] * X_hor3[6] + A_mat[7,7] * X_hor3[7] + A_mat[7,8] * X_hor3[8]) + (B_mat[7,1] * U_hor4[1] + B_mat[7,2] * U_hor4[2] + B_mat[7,3] * U_hor4[3] + B_mat[7,4] * U_hor4[4] + B_mat[7,5] * U_hor4[5] + B_mat[7,6] * U_hor4[6]);
    E_hor4[7] := X_hor4[7] - x_ref[7];
    X_hor4[8] := (A_mat[8,1] * X_hor3[1] + A_mat[8,2] * X_hor3[2] + A_mat[8,3] * X_hor3[3] + A_mat[8,4] * X_hor3[4] + A_mat[8,5] * X_hor3[5] + A_mat[8,6] * X_hor3[6] + A_mat[8,7] * X_hor3[7] + A_mat[8,8] * X_hor3[8]) + (B_mat[8,1] * U_hor4[1] + B_mat[8,2] * U_hor4[2] + B_mat[8,3] * U_hor4[3] + B_mat[8,4] * U_hor4[4] + B_mat[8,5] * U_hor4[5] + B_mat[8,6] * U_hor4[6]);
    E_hor4[8] := X_hor4[8] - x_ref[8];

    (* Horizon Step k = 5: State Forward Propagation X_hor5 = A*X_hor4 + B*U_hor5 *)
    X_hor5[1] := (A_mat[1,1] * X_hor4[1] + A_mat[1,2] * X_hor4[2] + A_mat[1,3] * X_hor4[3] + A_mat[1,4] * X_hor4[4] + A_mat[1,5] * X_hor4[5] + A_mat[1,6] * X_hor4[6] + A_mat[1,7] * X_hor4[7] + A_mat[1,8] * X_hor4[8]) + (B_mat[1,1] * U_hor5[1] + B_mat[1,2] * U_hor5[2] + B_mat[1,3] * U_hor5[3] + B_mat[1,4] * U_hor5[4] + B_mat[1,5] * U_hor5[5] + B_mat[1,6] * U_hor5[6]);
    E_hor5[1] := X_hor5[1] - x_ref[1];
    X_hor5[2] := (A_mat[2,1] * X_hor4[1] + A_mat[2,2] * X_hor4[2] + A_mat[2,3] * X_hor4[3] + A_mat[2,4] * X_hor4[4] + A_mat[2,5] * X_hor4[5] + A_mat[2,6] * X_hor4[6] + A_mat[2,7] * X_hor4[7] + A_mat[2,8] * X_hor4[8]) + (B_mat[2,1] * U_hor5[1] + B_mat[2,2] * U_hor5[2] + B_mat[2,3] * U_hor5[3] + B_mat[2,4] * U_hor5[4] + B_mat[2,5] * U_hor5[5] + B_mat[2,6] * U_hor5[6]);
    E_hor5[2] := X_hor5[2] - x_ref[2];
    X_hor5[3] := (A_mat[3,1] * X_hor4[1] + A_mat[3,2] * X_hor4[2] + A_mat[3,3] * X_hor4[3] + A_mat[3,4] * X_hor4[4] + A_mat[3,5] * X_hor4[5] + A_mat[3,6] * X_hor4[6] + A_mat[3,7] * X_hor4[7] + A_mat[3,8] * X_hor4[8]) + (B_mat[3,1] * U_hor5[1] + B_mat[3,2] * U_hor5[2] + B_mat[3,3] * U_hor5[3] + B_mat[3,4] * U_hor5[4] + B_mat[3,5] * U_hor5[5] + B_mat[3,6] * U_hor5[6]);
    E_hor5[3] := X_hor5[3] - x_ref[3];
    X_hor5[4] := (A_mat[4,1] * X_hor4[1] + A_mat[4,2] * X_hor4[2] + A_mat[4,3] * X_hor4[3] + A_mat[4,4] * X_hor4[4] + A_mat[4,5] * X_hor4[5] + A_mat[4,6] * X_hor4[6] + A_mat[4,7] * X_hor4[7] + A_mat[4,8] * X_hor4[8]) + (B_mat[4,1] * U_hor5[1] + B_mat[4,2] * U_hor5[2] + B_mat[4,3] * U_hor5[3] + B_mat[4,4] * U_hor5[4] + B_mat[4,5] * U_hor5[5] + B_mat[4,6] * U_hor5[6]);
    E_hor5[4] := X_hor5[4] - x_ref[4];
    X_hor5[5] := (A_mat[5,1] * X_hor4[1] + A_mat[5,2] * X_hor4[2] + A_mat[5,3] * X_hor4[3] + A_mat[5,4] * X_hor4[4] + A_mat[5,5] * X_hor4[5] + A_mat[5,6] * X_hor4[6] + A_mat[5,7] * X_hor4[7] + A_mat[5,8] * X_hor4[8]) + (B_mat[5,1] * U_hor5[1] + B_mat[5,2] * U_hor5[2] + B_mat[5,3] * U_hor5[3] + B_mat[5,4] * U_hor5[4] + B_mat[5,5] * U_hor5[5] + B_mat[5,6] * U_hor5[6]);
    E_hor5[5] := X_hor5[5] - x_ref[5];
    X_hor5[6] := (A_mat[6,1] * X_hor4[1] + A_mat[6,2] * X_hor4[2] + A_mat[6,3] * X_hor4[3] + A_mat[6,4] * X_hor4[4] + A_mat[6,5] * X_hor4[5] + A_mat[6,6] * X_hor4[6] + A_mat[6,7] * X_hor4[7] + A_mat[6,8] * X_hor4[8]) + (B_mat[6,1] * U_hor5[1] + B_mat[6,2] * U_hor5[2] + B_mat[6,3] * U_hor5[3] + B_mat[6,4] * U_hor5[4] + B_mat[6,5] * U_hor5[5] + B_mat[6,6] * U_hor5[6]);
    E_hor5[6] := X_hor5[6] - x_ref[6];
    X_hor5[7] := (A_mat[7,1] * X_hor4[1] + A_mat[7,2] * X_hor4[2] + A_mat[7,3] * X_hor4[3] + A_mat[7,4] * X_hor4[4] + A_mat[7,5] * X_hor4[5] + A_mat[7,6] * X_hor4[6] + A_mat[7,7] * X_hor4[7] + A_mat[7,8] * X_hor4[8]) + (B_mat[7,1] * U_hor5[1] + B_mat[7,2] * U_hor5[2] + B_mat[7,3] * U_hor5[3] + B_mat[7,4] * U_hor5[4] + B_mat[7,5] * U_hor5[5] + B_mat[7,6] * U_hor5[6]);
    E_hor5[7] := X_hor5[7] - x_ref[7];
    X_hor5[8] := (A_mat[8,1] * X_hor4[1] + A_mat[8,2] * X_hor4[2] + A_mat[8,3] * X_hor4[3] + A_mat[8,4] * X_hor4[4] + A_mat[8,5] * X_hor4[5] + A_mat[8,6] * X_hor4[6] + A_mat[8,7] * X_hor4[7] + A_mat[8,8] * X_hor4[8]) + (B_mat[8,1] * U_hor5[1] + B_mat[8,2] * U_hor5[2] + B_mat[8,3] * U_hor5[3] + B_mat[8,4] * U_hor5[4] + B_mat[8,5] * U_hor5[5] + B_mat[8,6] * U_hor5[6]);
    E_hor5[8] := X_hor5[8] - x_ref[8];

    (* Horizon Step k = 6: State Forward Propagation X_hor6 = A*X_hor5 + B*U_hor6 *)
    X_hor6[1] := (A_mat[1,1] * X_hor5[1] + A_mat[1,2] * X_hor5[2] + A_mat[1,3] * X_hor5[3] + A_mat[1,4] * X_hor5[4] + A_mat[1,5] * X_hor5[5] + A_mat[1,6] * X_hor5[6] + A_mat[1,7] * X_hor5[7] + A_mat[1,8] * X_hor5[8]) + (B_mat[1,1] * U_hor6[1] + B_mat[1,2] * U_hor6[2] + B_mat[1,3] * U_hor6[3] + B_mat[1,4] * U_hor6[4] + B_mat[1,5] * U_hor6[5] + B_mat[1,6] * U_hor6[6]);
    E_hor6[1] := X_hor6[1] - x_ref[1];
    X_hor6[2] := (A_mat[2,1] * X_hor5[1] + A_mat[2,2] * X_hor5[2] + A_mat[2,3] * X_hor5[3] + A_mat[2,4] * X_hor5[4] + A_mat[2,5] * X_hor5[5] + A_mat[2,6] * X_hor5[6] + A_mat[2,7] * X_hor5[7] + A_mat[2,8] * X_hor5[8]) + (B_mat[2,1] * U_hor6[1] + B_mat[2,2] * U_hor6[2] + B_mat[2,3] * U_hor6[3] + B_mat[2,4] * U_hor6[4] + B_mat[2,5] * U_hor6[5] + B_mat[2,6] * U_hor6[6]);
    E_hor6[2] := X_hor6[2] - x_ref[2];
    X_hor6[3] := (A_mat[3,1] * X_hor5[1] + A_mat[3,2] * X_hor5[2] + A_mat[3,3] * X_hor5[3] + A_mat[3,4] * X_hor5[4] + A_mat[3,5] * X_hor5[5] + A_mat[3,6] * X_hor5[6] + A_mat[3,7] * X_hor5[7] + A_mat[3,8] * X_hor5[8]) + (B_mat[3,1] * U_hor6[1] + B_mat[3,2] * U_hor6[2] + B_mat[3,3] * U_hor6[3] + B_mat[3,4] * U_hor6[4] + B_mat[3,5] * U_hor6[5] + B_mat[3,6] * U_hor6[6]);
    E_hor6[3] := X_hor6[3] - x_ref[3];
    X_hor6[4] := (A_mat[4,1] * X_hor5[1] + A_mat[4,2] * X_hor5[2] + A_mat[4,3] * X_hor5[3] + A_mat[4,4] * X_hor5[4] + A_mat[4,5] * X_hor5[5] + A_mat[4,6] * X_hor5[6] + A_mat[4,7] * X_hor5[7] + A_mat[4,8] * X_hor5[8]) + (B_mat[4,1] * U_hor6[1] + B_mat[4,2] * U_hor6[2] + B_mat[4,3] * U_hor6[3] + B_mat[4,4] * U_hor6[4] + B_mat[4,5] * U_hor6[5] + B_mat[4,6] * U_hor6[6]);
    E_hor6[4] := X_hor6[4] - x_ref[4];
    X_hor6[5] := (A_mat[5,1] * X_hor5[1] + A_mat[5,2] * X_hor5[2] + A_mat[5,3] * X_hor5[3] + A_mat[5,4] * X_hor5[4] + A_mat[5,5] * X_hor5[5] + A_mat[5,6] * X_hor5[6] + A_mat[5,7] * X_hor5[7] + A_mat[5,8] * X_hor5[8]) + (B_mat[5,1] * U_hor6[1] + B_mat[5,2] * U_hor6[2] + B_mat[5,3] * U_hor6[3] + B_mat[5,4] * U_hor6[4] + B_mat[5,5] * U_hor6[5] + B_mat[5,6] * U_hor6[6]);
    E_hor6[5] := X_hor6[5] - x_ref[5];
    X_hor6[6] := (A_mat[6,1] * X_hor5[1] + A_mat[6,2] * X_hor5[2] + A_mat[6,3] * X_hor5[3] + A_mat[6,4] * X_hor5[4] + A_mat[6,5] * X_hor5[5] + A_mat[6,6] * X_hor5[6] + A_mat[6,7] * X_hor5[7] + A_mat[6,8] * X_hor5[8]) + (B_mat[6,1] * U_hor6[1] + B_mat[6,2] * U_hor6[2] + B_mat[6,3] * U_hor6[3] + B_mat[6,4] * U_hor6[4] + B_mat[6,5] * U_hor6[5] + B_mat[6,6] * U_hor6[6]);
    E_hor6[6] := X_hor6[6] - x_ref[6];
    X_hor6[7] := (A_mat[7,1] * X_hor5[1] + A_mat[7,2] * X_hor5[2] + A_mat[7,3] * X_hor5[3] + A_mat[7,4] * X_hor5[4] + A_mat[7,5] * X_hor5[5] + A_mat[7,6] * X_hor5[6] + A_mat[7,7] * X_hor5[7] + A_mat[7,8] * X_hor5[8]) + (B_mat[7,1] * U_hor6[1] + B_mat[7,2] * U_hor6[2] + B_mat[7,3] * U_hor6[3] + B_mat[7,4] * U_hor6[4] + B_mat[7,5] * U_hor6[5] + B_mat[7,6] * U_hor6[6]);
    E_hor6[7] := X_hor6[7] - x_ref[7];
    X_hor6[8] := (A_mat[8,1] * X_hor5[1] + A_mat[8,2] * X_hor5[2] + A_mat[8,3] * X_hor5[3] + A_mat[8,4] * X_hor5[4] + A_mat[8,5] * X_hor5[5] + A_mat[8,6] * X_hor5[6] + A_mat[8,7] * X_hor5[7] + A_mat[8,8] * X_hor5[8]) + (B_mat[8,1] * U_hor6[1] + B_mat[8,2] * U_hor6[2] + B_mat[8,3] * U_hor6[3] + B_mat[8,4] * U_hor6[4] + B_mat[8,5] * U_hor6[5] + B_mat[8,6] * U_hor6[6]);
    E_hor6[8] := X_hor6[8] - x_ref[8];

    (* Horizon Step k = 7: State Forward Propagation X_hor7 = A*X_hor6 + B*U_hor7 *)
    X_hor7[1] := (A_mat[1,1] * X_hor6[1] + A_mat[1,2] * X_hor6[2] + A_mat[1,3] * X_hor6[3] + A_mat[1,4] * X_hor6[4] + A_mat[1,5] * X_hor6[5] + A_mat[1,6] * X_hor6[6] + A_mat[1,7] * X_hor6[7] + A_mat[1,8] * X_hor6[8]) + (B_mat[1,1] * U_hor7[1] + B_mat[1,2] * U_hor7[2] + B_mat[1,3] * U_hor7[3] + B_mat[1,4] * U_hor7[4] + B_mat[1,5] * U_hor7[5] + B_mat[1,6] * U_hor7[6]);
    E_hor7[1] := X_hor7[1] - x_ref[1];
    X_hor7[2] := (A_mat[2,1] * X_hor6[1] + A_mat[2,2] * X_hor6[2] + A_mat[2,3] * X_hor6[3] + A_mat[2,4] * X_hor6[4] + A_mat[2,5] * X_hor6[5] + A_mat[2,6] * X_hor6[6] + A_mat[2,7] * X_hor6[7] + A_mat[2,8] * X_hor6[8]) + (B_mat[2,1] * U_hor7[1] + B_mat[2,2] * U_hor7[2] + B_mat[2,3] * U_hor7[3] + B_mat[2,4] * U_hor7[4] + B_mat[2,5] * U_hor7[5] + B_mat[2,6] * U_hor7[6]);
    E_hor7[2] := X_hor7[2] - x_ref[2];
    X_hor7[3] := (A_mat[3,1] * X_hor6[1] + A_mat[3,2] * X_hor6[2] + A_mat[3,3] * X_hor6[3] + A_mat[3,4] * X_hor6[4] + A_mat[3,5] * X_hor6[5] + A_mat[3,6] * X_hor6[6] + A_mat[3,7] * X_hor6[7] + A_mat[3,8] * X_hor6[8]) + (B_mat[3,1] * U_hor7[1] + B_mat[3,2] * U_hor7[2] + B_mat[3,3] * U_hor7[3] + B_mat[3,4] * U_hor7[4] + B_mat[3,5] * U_hor7[5] + B_mat[3,6] * U_hor7[6]);
    E_hor7[3] := X_hor7[3] - x_ref[3];
    X_hor7[4] := (A_mat[4,1] * X_hor6[1] + A_mat[4,2] * X_hor6[2] + A_mat[4,3] * X_hor6[3] + A_mat[4,4] * X_hor6[4] + A_mat[4,5] * X_hor6[5] + A_mat[4,6] * X_hor6[6] + A_mat[4,7] * X_hor6[7] + A_mat[4,8] * X_hor6[8]) + (B_mat[4,1] * U_hor7[1] + B_mat[4,2] * U_hor7[2] + B_mat[4,3] * U_hor7[3] + B_mat[4,4] * U_hor7[4] + B_mat[4,5] * U_hor7[5] + B_mat[4,6] * U_hor7[6]);
    E_hor7[4] := X_hor7[4] - x_ref[4];
    X_hor7[5] := (A_mat[5,1] * X_hor6[1] + A_mat[5,2] * X_hor6[2] + A_mat[5,3] * X_hor6[3] + A_mat[5,4] * X_hor6[4] + A_mat[5,5] * X_hor6[5] + A_mat[5,6] * X_hor6[6] + A_mat[5,7] * X_hor6[7] + A_mat[5,8] * X_hor6[8]) + (B_mat[5,1] * U_hor7[1] + B_mat[5,2] * U_hor7[2] + B_mat[5,3] * U_hor7[3] + B_mat[5,4] * U_hor7[4] + B_mat[5,5] * U_hor7[5] + B_mat[5,6] * U_hor7[6]);
    E_hor7[5] := X_hor7[5] - x_ref[5];
    X_hor7[6] := (A_mat[6,1] * X_hor6[1] + A_mat[6,2] * X_hor6[2] + A_mat[6,3] * X_hor6[3] + A_mat[6,4] * X_hor6[4] + A_mat[6,5] * X_hor6[5] + A_mat[6,6] * X_hor6[6] + A_mat[6,7] * X_hor6[7] + A_mat[6,8] * X_hor6[8]) + (B_mat[6,1] * U_hor7[1] + B_mat[6,2] * U_hor7[2] + B_mat[6,3] * U_hor7[3] + B_mat[6,4] * U_hor7[4] + B_mat[6,5] * U_hor7[5] + B_mat[6,6] * U_hor7[6]);
    E_hor7[6] := X_hor7[6] - x_ref[6];
    X_hor7[7] := (A_mat[7,1] * X_hor6[1] + A_mat[7,2] * X_hor6[2] + A_mat[7,3] * X_hor6[3] + A_mat[7,4] * X_hor6[4] + A_mat[7,5] * X_hor6[5] + A_mat[7,6] * X_hor6[6] + A_mat[7,7] * X_hor6[7] + A_mat[7,8] * X_hor6[8]) + (B_mat[7,1] * U_hor7[1] + B_mat[7,2] * U_hor7[2] + B_mat[7,3] * U_hor7[3] + B_mat[7,4] * U_hor7[4] + B_mat[7,5] * U_hor7[5] + B_mat[7,6] * U_hor7[6]);
    E_hor7[7] := X_hor7[7] - x_ref[7];
    X_hor7[8] := (A_mat[8,1] * X_hor6[1] + A_mat[8,2] * X_hor6[2] + A_mat[8,3] * X_hor6[3] + A_mat[8,4] * X_hor6[4] + A_mat[8,5] * X_hor6[5] + A_mat[8,6] * X_hor6[6] + A_mat[8,7] * X_hor6[7] + A_mat[8,8] * X_hor6[8]) + (B_mat[8,1] * U_hor7[1] + B_mat[8,2] * U_hor7[2] + B_mat[8,3] * U_hor7[3] + B_mat[8,4] * U_hor7[4] + B_mat[8,5] * U_hor7[5] + B_mat[8,6] * U_hor7[6]);
    E_hor7[8] := X_hor7[8] - x_ref[8];

    (* Horizon Step k = 8: State Forward Propagation X_hor8 = A*X_hor7 + B*U_hor8 *)
    X_hor8[1] := (A_mat[1,1] * X_hor7[1] + A_mat[1,2] * X_hor7[2] + A_mat[1,3] * X_hor7[3] + A_mat[1,4] * X_hor7[4] + A_mat[1,5] * X_hor7[5] + A_mat[1,6] * X_hor7[6] + A_mat[1,7] * X_hor7[7] + A_mat[1,8] * X_hor7[8]) + (B_mat[1,1] * U_hor8[1] + B_mat[1,2] * U_hor8[2] + B_mat[1,3] * U_hor8[3] + B_mat[1,4] * U_hor8[4] + B_mat[1,5] * U_hor8[5] + B_mat[1,6] * U_hor8[6]);
    E_hor8[1] := X_hor8[1] - x_ref[1];
    X_hor8[2] := (A_mat[2,1] * X_hor7[1] + A_mat[2,2] * X_hor7[2] + A_mat[2,3] * X_hor7[3] + A_mat[2,4] * X_hor7[4] + A_mat[2,5] * X_hor7[5] + A_mat[2,6] * X_hor7[6] + A_mat[2,7] * X_hor7[7] + A_mat[2,8] * X_hor7[8]) + (B_mat[2,1] * U_hor8[1] + B_mat[2,2] * U_hor8[2] + B_mat[2,3] * U_hor8[3] + B_mat[2,4] * U_hor8[4] + B_mat[2,5] * U_hor8[5] + B_mat[2,6] * U_hor8[6]);
    E_hor8[2] := X_hor8[2] - x_ref[2];
    X_hor8[3] := (A_mat[3,1] * X_hor7[1] + A_mat[3,2] * X_hor7[2] + A_mat[3,3] * X_hor7[3] + A_mat[3,4] * X_hor7[4] + A_mat[3,5] * X_hor7[5] + A_mat[3,6] * X_hor7[6] + A_mat[3,7] * X_hor7[7] + A_mat[3,8] * X_hor7[8]) + (B_mat[3,1] * U_hor8[1] + B_mat[3,2] * U_hor8[2] + B_mat[3,3] * U_hor8[3] + B_mat[3,4] * U_hor8[4] + B_mat[3,5] * U_hor8[5] + B_mat[3,6] * U_hor8[6]);
    E_hor8[3] := X_hor8[3] - x_ref[3];
    X_hor8[4] := (A_mat[4,1] * X_hor7[1] + A_mat[4,2] * X_hor7[2] + A_mat[4,3] * X_hor7[3] + A_mat[4,4] * X_hor7[4] + A_mat[4,5] * X_hor7[5] + A_mat[4,6] * X_hor7[6] + A_mat[4,7] * X_hor7[7] + A_mat[4,8] * X_hor7[8]) + (B_mat[4,1] * U_hor8[1] + B_mat[4,2] * U_hor8[2] + B_mat[4,3] * U_hor8[3] + B_mat[4,4] * U_hor8[4] + B_mat[4,5] * U_hor8[5] + B_mat[4,6] * U_hor8[6]);
    E_hor8[4] := X_hor8[4] - x_ref[4];
    X_hor8[5] := (A_mat[5,1] * X_hor7[1] + A_mat[5,2] * X_hor7[2] + A_mat[5,3] * X_hor7[3] + A_mat[5,4] * X_hor7[4] + A_mat[5,5] * X_hor7[5] + A_mat[5,6] * X_hor7[6] + A_mat[5,7] * X_hor7[7] + A_mat[5,8] * X_hor7[8]) + (B_mat[5,1] * U_hor8[1] + B_mat[5,2] * U_hor8[2] + B_mat[5,3] * U_hor8[3] + B_mat[5,4] * U_hor8[4] + B_mat[5,5] * U_hor8[5] + B_mat[5,6] * U_hor8[6]);
    E_hor8[5] := X_hor8[5] - x_ref[5];
    X_hor8[6] := (A_mat[6,1] * X_hor7[1] + A_mat[6,2] * X_hor7[2] + A_mat[6,3] * X_hor7[3] + A_mat[6,4] * X_hor7[4] + A_mat[6,5] * X_hor7[5] + A_mat[6,6] * X_hor7[6] + A_mat[6,7] * X_hor7[7] + A_mat[6,8] * X_hor7[8]) + (B_mat[6,1] * U_hor8[1] + B_mat[6,2] * U_hor8[2] + B_mat[6,3] * U_hor8[3] + B_mat[6,4] * U_hor8[4] + B_mat[6,5] * U_hor8[5] + B_mat[6,6] * U_hor8[6]);
    E_hor8[6] := X_hor8[6] - x_ref[6];
    X_hor8[7] := (A_mat[7,1] * X_hor7[1] + A_mat[7,2] * X_hor7[2] + A_mat[7,3] * X_hor7[3] + A_mat[7,4] * X_hor7[4] + A_mat[7,5] * X_hor7[5] + A_mat[7,6] * X_hor7[6] + A_mat[7,7] * X_hor7[7] + A_mat[7,8] * X_hor7[8]) + (B_mat[7,1] * U_hor8[1] + B_mat[7,2] * U_hor8[2] + B_mat[7,3] * U_hor8[3] + B_mat[7,4] * U_hor8[4] + B_mat[7,5] * U_hor8[5] + B_mat[7,6] * U_hor8[6]);
    E_hor8[7] := X_hor8[7] - x_ref[7];
    X_hor8[8] := (A_mat[8,1] * X_hor7[1] + A_mat[8,2] * X_hor7[2] + A_mat[8,3] * X_hor7[3] + A_mat[8,4] * X_hor7[4] + A_mat[8,5] * X_hor7[5] + A_mat[8,6] * X_hor7[6] + A_mat[8,7] * X_hor7[7] + A_mat[8,8] * X_hor7[8]) + (B_mat[8,1] * U_hor8[1] + B_mat[8,2] * U_hor8[2] + B_mat[8,3] * U_hor8[3] + B_mat[8,4] * U_hor8[4] + B_mat[8,5] * U_hor8[5] + B_mat[8,6] * U_hor8[6]);
    E_hor8[8] := X_hor8[8] - x_ref[8];

(* Terminal Adjoint Co-State Pass 3 *)
Lam8[1] := P_term[1,1] * E_hor8[1] + P_term[1,2] * E_hor8[2] + P_term[1,3] * E_hor8[3] + P_term[1,4] * E_hor8[4] + P_term[1,5] * E_hor8[5] + P_term[1,6] * E_hor8[6] + P_term[1,7] * E_hor8[7] + P_term[1,8] * E_hor8[8];
Lam8[2] := P_term[2,1] * E_hor8[1] + P_term[2,2] * E_hor8[2] + P_term[2,3] * E_hor8[3] + P_term[2,4] * E_hor8[4] + P_term[2,5] * E_hor8[5] + P_term[2,6] * E_hor8[6] + P_term[2,7] * E_hor8[7] + P_term[2,8] * E_hor8[8];
Lam8[3] := P_term[3,1] * E_hor8[1] + P_term[3,2] * E_hor8[2] + P_term[3,3] * E_hor8[3] + P_term[3,4] * E_hor8[4] + P_term[3,5] * E_hor8[5] + P_term[3,6] * E_hor8[6] + P_term[3,7] * E_hor8[7] + P_term[3,8] * E_hor8[8];
Lam8[4] := P_term[4,1] * E_hor8[1] + P_term[4,2] * E_hor8[2] + P_term[4,3] * E_hor8[3] + P_term[4,4] * E_hor8[4] + P_term[4,5] * E_hor8[5] + P_term[4,6] * E_hor8[6] + P_term[4,7] * E_hor8[7] + P_term[4,8] * E_hor8[8];
Lam8[5] := P_term[5,1] * E_hor8[1] + P_term[5,2] * E_hor8[2] + P_term[5,3] * E_hor8[3] + P_term[5,4] * E_hor8[4] + P_term[5,5] * E_hor8[5] + P_term[5,6] * E_hor8[6] + P_term[5,7] * E_hor8[7] + P_term[5,8] * E_hor8[8];
Lam8[6] := P_term[6,1] * E_hor8[1] + P_term[6,2] * E_hor8[2] + P_term[6,3] * E_hor8[3] + P_term[6,4] * E_hor8[4] + P_term[6,5] * E_hor8[5] + P_term[6,6] * E_hor8[6] + P_term[6,7] * E_hor8[7] + P_term[6,8] * E_hor8[8];
Lam8[7] := P_term[7,1] * E_hor8[1] + P_term[7,2] * E_hor8[2] + P_term[7,3] * E_hor8[3] + P_term[7,4] * E_hor8[4] + P_term[7,5] * E_hor8[5] + P_term[7,6] * E_hor8[6] + P_term[7,7] * E_hor8[7] + P_term[7,8] * E_hor8[8];
Lam8[8] := P_term[8,1] * E_hor8[1] + P_term[8,2] * E_hor8[2] + P_term[8,3] * E_hor8[3] + P_term[8,4] * E_hor8[4] + P_term[8,5] * E_hor8[5] + P_term[8,6] * E_hor8[6] + P_term[8,7] * E_hor8[7] + P_term[8,8] * E_hor8[8];

    (* Adjoint Co-State Sweep Step k = 8: Lam8 = Q*E_hor8 + A^T * Lam8 *)
    Lam8[1] := Q_diag[1] * E_hor8[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam8[2] := Q_diag[2] * E_hor8[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam8[3] := Q_diag[3] * E_hor8[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam8[4] := Q_diag[4] * E_hor8[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam8[5] := Q_diag[5] * E_hor8[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam8[6] := Q_diag[6] * E_hor8[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam8[7] := Q_diag[7] * E_hor8[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam8[8] := Q_diag[8] * E_hor8[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 8 *)
    GradU8[1] := R_diag[1] * (U_hor8[1] - U_hor7[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor8[1] - rMPC_StepAlpha * GradU8[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor7[1], du_max[1]);
    U_hor8[1] := LIMIT(u_min[1], U_hor7[1] + rMPC_DeltaU, u_max[1]);
    GradU8[2] := R_diag[2] * (U_hor8[2] - U_hor7[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor8[2] - rMPC_StepAlpha * GradU8[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor7[2], du_max[2]);
    U_hor8[2] := LIMIT(u_min[2], U_hor7[2] + rMPC_DeltaU, u_max[2]);
    GradU8[3] := R_diag[3] * (U_hor8[3] - U_hor7[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor8[3] - rMPC_StepAlpha * GradU8[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor7[3], du_max[3]);
    U_hor8[3] := LIMIT(u_min[3], U_hor7[3] + rMPC_DeltaU, u_max[3]);
    GradU8[4] := R_diag[4] * (U_hor8[4] - U_hor7[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor8[4] - rMPC_StepAlpha * GradU8[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor7[4], du_max[4]);
    U_hor8[4] := LIMIT(u_min[4], U_hor7[4] + rMPC_DeltaU, u_max[4]);
    GradU8[5] := R_diag[5] * (U_hor8[5] - U_hor7[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor8[5] - rMPC_StepAlpha * GradU8[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor7[5], du_max[5]);
    U_hor8[5] := LIMIT(u_min[5], U_hor7[5] + rMPC_DeltaU, u_max[5]);
    GradU8[6] := R_diag[6] * (U_hor8[6] - U_hor7[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor8[6] - rMPC_StepAlpha * GradU8[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor7[6], du_max[6]);
    U_hor8[6] := LIMIT(u_min[6], U_hor7[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 7: Lam7 = Q*E_hor7 + A^T * Lam8 *)
    Lam7[1] := Q_diag[1] * E_hor7[1] + (A_mat[1,1] * Lam8[1] + A_mat[2,1] * Lam8[2] + A_mat[3,1] * Lam8[3] + A_mat[4,1] * Lam8[4] + A_mat[5,1] * Lam8[5] + A_mat[6,1] * Lam8[6] + A_mat[7,1] * Lam8[7] + A_mat[8,1] * Lam8[8]);
    Lam7[2] := Q_diag[2] * E_hor7[2] + (A_mat[1,2] * Lam8[1] + A_mat[2,2] * Lam8[2] + A_mat[3,2] * Lam8[3] + A_mat[4,2] * Lam8[4] + A_mat[5,2] * Lam8[5] + A_mat[6,2] * Lam8[6] + A_mat[7,2] * Lam8[7] + A_mat[8,2] * Lam8[8]);
    Lam7[3] := Q_diag[3] * E_hor7[3] + (A_mat[1,3] * Lam8[1] + A_mat[2,3] * Lam8[2] + A_mat[3,3] * Lam8[3] + A_mat[4,3] * Lam8[4] + A_mat[5,3] * Lam8[5] + A_mat[6,3] * Lam8[6] + A_mat[7,3] * Lam8[7] + A_mat[8,3] * Lam8[8]);
    Lam7[4] := Q_diag[4] * E_hor7[4] + (A_mat[1,4] * Lam8[1] + A_mat[2,4] * Lam8[2] + A_mat[3,4] * Lam8[3] + A_mat[4,4] * Lam8[4] + A_mat[5,4] * Lam8[5] + A_mat[6,4] * Lam8[6] + A_mat[7,4] * Lam8[7] + A_mat[8,4] * Lam8[8]);
    Lam7[5] := Q_diag[5] * E_hor7[5] + (A_mat[1,5] * Lam8[1] + A_mat[2,5] * Lam8[2] + A_mat[3,5] * Lam8[3] + A_mat[4,5] * Lam8[4] + A_mat[5,5] * Lam8[5] + A_mat[6,5] * Lam8[6] + A_mat[7,5] * Lam8[7] + A_mat[8,5] * Lam8[8]);
    Lam7[6] := Q_diag[6] * E_hor7[6] + (A_mat[1,6] * Lam8[1] + A_mat[2,6] * Lam8[2] + A_mat[3,6] * Lam8[3] + A_mat[4,6] * Lam8[4] + A_mat[5,6] * Lam8[5] + A_mat[6,6] * Lam8[6] + A_mat[7,6] * Lam8[7] + A_mat[8,6] * Lam8[8]);
    Lam7[7] := Q_diag[7] * E_hor7[7] + (A_mat[1,7] * Lam8[1] + A_mat[2,7] * Lam8[2] + A_mat[3,7] * Lam8[3] + A_mat[4,7] * Lam8[4] + A_mat[5,7] * Lam8[5] + A_mat[6,7] * Lam8[6] + A_mat[7,7] * Lam8[7] + A_mat[8,7] * Lam8[8]);
    Lam7[8] := Q_diag[8] * E_hor7[8] + (A_mat[1,8] * Lam8[1] + A_mat[2,8] * Lam8[2] + A_mat[3,8] * Lam8[3] + A_mat[4,8] * Lam8[4] + A_mat[5,8] * Lam8[5] + A_mat[6,8] * Lam8[6] + A_mat[7,8] * Lam8[7] + A_mat[8,8] * Lam8[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 7 *)
    GradU7[1] := R_diag[1] * (U_hor7[1] - U_hor6[1]) + (B_mat[1,1] * Lam8[1] + B_mat[2,1] * Lam8[2] + B_mat[3,1] * Lam8[3] + B_mat[4,1] * Lam8[4] + B_mat[5,1] * Lam8[5] + B_mat[6,1] * Lam8[6] + B_mat[7,1] * Lam8[7] + B_mat[8,1] * Lam8[8]);
    rMPC_CandU := U_hor7[1] - rMPC_StepAlpha * GradU7[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor6[1], du_max[1]);
    U_hor7[1] := LIMIT(u_min[1], U_hor6[1] + rMPC_DeltaU, u_max[1]);
    GradU7[2] := R_diag[2] * (U_hor7[2] - U_hor6[2]) + (B_mat[1,2] * Lam8[1] + B_mat[2,2] * Lam8[2] + B_mat[3,2] * Lam8[3] + B_mat[4,2] * Lam8[4] + B_mat[5,2] * Lam8[5] + B_mat[6,2] * Lam8[6] + B_mat[7,2] * Lam8[7] + B_mat[8,2] * Lam8[8]);
    rMPC_CandU := U_hor7[2] - rMPC_StepAlpha * GradU7[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor6[2], du_max[2]);
    U_hor7[2] := LIMIT(u_min[2], U_hor6[2] + rMPC_DeltaU, u_max[2]);
    GradU7[3] := R_diag[3] * (U_hor7[3] - U_hor6[3]) + (B_mat[1,3] * Lam8[1] + B_mat[2,3] * Lam8[2] + B_mat[3,3] * Lam8[3] + B_mat[4,3] * Lam8[4] + B_mat[5,3] * Lam8[5] + B_mat[6,3] * Lam8[6] + B_mat[7,3] * Lam8[7] + B_mat[8,3] * Lam8[8]);
    rMPC_CandU := U_hor7[3] - rMPC_StepAlpha * GradU7[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor6[3], du_max[3]);
    U_hor7[3] := LIMIT(u_min[3], U_hor6[3] + rMPC_DeltaU, u_max[3]);
    GradU7[4] := R_diag[4] * (U_hor7[4] - U_hor6[4]) + (B_mat[1,4] * Lam8[1] + B_mat[2,4] * Lam8[2] + B_mat[3,4] * Lam8[3] + B_mat[4,4] * Lam8[4] + B_mat[5,4] * Lam8[5] + B_mat[6,4] * Lam8[6] + B_mat[7,4] * Lam8[7] + B_mat[8,4] * Lam8[8]);
    rMPC_CandU := U_hor7[4] - rMPC_StepAlpha * GradU7[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor6[4], du_max[4]);
    U_hor7[4] := LIMIT(u_min[4], U_hor6[4] + rMPC_DeltaU, u_max[4]);
    GradU7[5] := R_diag[5] * (U_hor7[5] - U_hor6[5]) + (B_mat[1,5] * Lam8[1] + B_mat[2,5] * Lam8[2] + B_mat[3,5] * Lam8[3] + B_mat[4,5] * Lam8[4] + B_mat[5,5] * Lam8[5] + B_mat[6,5] * Lam8[6] + B_mat[7,5] * Lam8[7] + B_mat[8,5] * Lam8[8]);
    rMPC_CandU := U_hor7[5] - rMPC_StepAlpha * GradU7[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor6[5], du_max[5]);
    U_hor7[5] := LIMIT(u_min[5], U_hor6[5] + rMPC_DeltaU, u_max[5]);
    GradU7[6] := R_diag[6] * (U_hor7[6] - U_hor6[6]) + (B_mat[1,6] * Lam8[1] + B_mat[2,6] * Lam8[2] + B_mat[3,6] * Lam8[3] + B_mat[4,6] * Lam8[4] + B_mat[5,6] * Lam8[5] + B_mat[6,6] * Lam8[6] + B_mat[7,6] * Lam8[7] + B_mat[8,6] * Lam8[8]);
    rMPC_CandU := U_hor7[6] - rMPC_StepAlpha * GradU7[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor6[6], du_max[6]);
    U_hor7[6] := LIMIT(u_min[6], U_hor6[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 6: Lam6 = Q*E_hor6 + A^T * Lam7 *)
    Lam6[1] := Q_diag[1] * E_hor6[1] + (A_mat[1,1] * Lam7[1] + A_mat[2,1] * Lam7[2] + A_mat[3,1] * Lam7[3] + A_mat[4,1] * Lam7[4] + A_mat[5,1] * Lam7[5] + A_mat[6,1] * Lam7[6] + A_mat[7,1] * Lam7[7] + A_mat[8,1] * Lam7[8]);
    Lam6[2] := Q_diag[2] * E_hor6[2] + (A_mat[1,2] * Lam7[1] + A_mat[2,2] * Lam7[2] + A_mat[3,2] * Lam7[3] + A_mat[4,2] * Lam7[4] + A_mat[5,2] * Lam7[5] + A_mat[6,2] * Lam7[6] + A_mat[7,2] * Lam7[7] + A_mat[8,2] * Lam7[8]);
    Lam6[3] := Q_diag[3] * E_hor6[3] + (A_mat[1,3] * Lam7[1] + A_mat[2,3] * Lam7[2] + A_mat[3,3] * Lam7[3] + A_mat[4,3] * Lam7[4] + A_mat[5,3] * Lam7[5] + A_mat[6,3] * Lam7[6] + A_mat[7,3] * Lam7[7] + A_mat[8,3] * Lam7[8]);
    Lam6[4] := Q_diag[4] * E_hor6[4] + (A_mat[1,4] * Lam7[1] + A_mat[2,4] * Lam7[2] + A_mat[3,4] * Lam7[3] + A_mat[4,4] * Lam7[4] + A_mat[5,4] * Lam7[5] + A_mat[6,4] * Lam7[6] + A_mat[7,4] * Lam7[7] + A_mat[8,4] * Lam7[8]);
    Lam6[5] := Q_diag[5] * E_hor6[5] + (A_mat[1,5] * Lam7[1] + A_mat[2,5] * Lam7[2] + A_mat[3,5] * Lam7[3] + A_mat[4,5] * Lam7[4] + A_mat[5,5] * Lam7[5] + A_mat[6,5] * Lam7[6] + A_mat[7,5] * Lam7[7] + A_mat[8,5] * Lam7[8]);
    Lam6[6] := Q_diag[6] * E_hor6[6] + (A_mat[1,6] * Lam7[1] + A_mat[2,6] * Lam7[2] + A_mat[3,6] * Lam7[3] + A_mat[4,6] * Lam7[4] + A_mat[5,6] * Lam7[5] + A_mat[6,6] * Lam7[6] + A_mat[7,6] * Lam7[7] + A_mat[8,6] * Lam7[8]);
    Lam6[7] := Q_diag[7] * E_hor6[7] + (A_mat[1,7] * Lam7[1] + A_mat[2,7] * Lam7[2] + A_mat[3,7] * Lam7[3] + A_mat[4,7] * Lam7[4] + A_mat[5,7] * Lam7[5] + A_mat[6,7] * Lam7[6] + A_mat[7,7] * Lam7[7] + A_mat[8,7] * Lam7[8]);
    Lam6[8] := Q_diag[8] * E_hor6[8] + (A_mat[1,8] * Lam7[1] + A_mat[2,8] * Lam7[2] + A_mat[3,8] * Lam7[3] + A_mat[4,8] * Lam7[4] + A_mat[5,8] * Lam7[5] + A_mat[6,8] * Lam7[6] + A_mat[7,8] * Lam7[7] + A_mat[8,8] * Lam7[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 6 *)
    GradU6[1] := R_diag[1] * (U_hor6[1] - U_hor5[1]) + (B_mat[1,1] * Lam7[1] + B_mat[2,1] * Lam7[2] + B_mat[3,1] * Lam7[3] + B_mat[4,1] * Lam7[4] + B_mat[5,1] * Lam7[5] + B_mat[6,1] * Lam7[6] + B_mat[7,1] * Lam7[7] + B_mat[8,1] * Lam7[8]);
    rMPC_CandU := U_hor6[1] - rMPC_StepAlpha * GradU6[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor5[1], du_max[1]);
    U_hor6[1] := LIMIT(u_min[1], U_hor5[1] + rMPC_DeltaU, u_max[1]);
    GradU6[2] := R_diag[2] * (U_hor6[2] - U_hor5[2]) + (B_mat[1,2] * Lam7[1] + B_mat[2,2] * Lam7[2] + B_mat[3,2] * Lam7[3] + B_mat[4,2] * Lam7[4] + B_mat[5,2] * Lam7[5] + B_mat[6,2] * Lam7[6] + B_mat[7,2] * Lam7[7] + B_mat[8,2] * Lam7[8]);
    rMPC_CandU := U_hor6[2] - rMPC_StepAlpha * GradU6[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor5[2], du_max[2]);
    U_hor6[2] := LIMIT(u_min[2], U_hor5[2] + rMPC_DeltaU, u_max[2]);
    GradU6[3] := R_diag[3] * (U_hor6[3] - U_hor5[3]) + (B_mat[1,3] * Lam7[1] + B_mat[2,3] * Lam7[2] + B_mat[3,3] * Lam7[3] + B_mat[4,3] * Lam7[4] + B_mat[5,3] * Lam7[5] + B_mat[6,3] * Lam7[6] + B_mat[7,3] * Lam7[7] + B_mat[8,3] * Lam7[8]);
    rMPC_CandU := U_hor6[3] - rMPC_StepAlpha * GradU6[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor5[3], du_max[3]);
    U_hor6[3] := LIMIT(u_min[3], U_hor5[3] + rMPC_DeltaU, u_max[3]);
    GradU6[4] := R_diag[4] * (U_hor6[4] - U_hor5[4]) + (B_mat[1,4] * Lam7[1] + B_mat[2,4] * Lam7[2] + B_mat[3,4] * Lam7[3] + B_mat[4,4] * Lam7[4] + B_mat[5,4] * Lam7[5] + B_mat[6,4] * Lam7[6] + B_mat[7,4] * Lam7[7] + B_mat[8,4] * Lam7[8]);
    rMPC_CandU := U_hor6[4] - rMPC_StepAlpha * GradU6[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor5[4], du_max[4]);
    U_hor6[4] := LIMIT(u_min[4], U_hor5[4] + rMPC_DeltaU, u_max[4]);
    GradU6[5] := R_diag[5] * (U_hor6[5] - U_hor5[5]) + (B_mat[1,5] * Lam7[1] + B_mat[2,5] * Lam7[2] + B_mat[3,5] * Lam7[3] + B_mat[4,5] * Lam7[4] + B_mat[5,5] * Lam7[5] + B_mat[6,5] * Lam7[6] + B_mat[7,5] * Lam7[7] + B_mat[8,5] * Lam7[8]);
    rMPC_CandU := U_hor6[5] - rMPC_StepAlpha * GradU6[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor5[5], du_max[5]);
    U_hor6[5] := LIMIT(u_min[5], U_hor5[5] + rMPC_DeltaU, u_max[5]);
    GradU6[6] := R_diag[6] * (U_hor6[6] - U_hor5[6]) + (B_mat[1,6] * Lam7[1] + B_mat[2,6] * Lam7[2] + B_mat[3,6] * Lam7[3] + B_mat[4,6] * Lam7[4] + B_mat[5,6] * Lam7[5] + B_mat[6,6] * Lam7[6] + B_mat[7,6] * Lam7[7] + B_mat[8,6] * Lam7[8]);
    rMPC_CandU := U_hor6[6] - rMPC_StepAlpha * GradU6[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor5[6], du_max[6]);
    U_hor6[6] := LIMIT(u_min[6], U_hor5[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 5: Lam5 = Q*E_hor5 + A^T * Lam6 *)
    Lam5[1] := Q_diag[1] * E_hor5[1] + (A_mat[1,1] * Lam6[1] + A_mat[2,1] * Lam6[2] + A_mat[3,1] * Lam6[3] + A_mat[4,1] * Lam6[4] + A_mat[5,1] * Lam6[5] + A_mat[6,1] * Lam6[6] + A_mat[7,1] * Lam6[7] + A_mat[8,1] * Lam6[8]);
    Lam5[2] := Q_diag[2] * E_hor5[2] + (A_mat[1,2] * Lam6[1] + A_mat[2,2] * Lam6[2] + A_mat[3,2] * Lam6[3] + A_mat[4,2] * Lam6[4] + A_mat[5,2] * Lam6[5] + A_mat[6,2] * Lam6[6] + A_mat[7,2] * Lam6[7] + A_mat[8,2] * Lam6[8]);
    Lam5[3] := Q_diag[3] * E_hor5[3] + (A_mat[1,3] * Lam6[1] + A_mat[2,3] * Lam6[2] + A_mat[3,3] * Lam6[3] + A_mat[4,3] * Lam6[4] + A_mat[5,3] * Lam6[5] + A_mat[6,3] * Lam6[6] + A_mat[7,3] * Lam6[7] + A_mat[8,3] * Lam6[8]);
    Lam5[4] := Q_diag[4] * E_hor5[4] + (A_mat[1,4] * Lam6[1] + A_mat[2,4] * Lam6[2] + A_mat[3,4] * Lam6[3] + A_mat[4,4] * Lam6[4] + A_mat[5,4] * Lam6[5] + A_mat[6,4] * Lam6[6] + A_mat[7,4] * Lam6[7] + A_mat[8,4] * Lam6[8]);
    Lam5[5] := Q_diag[5] * E_hor5[5] + (A_mat[1,5] * Lam6[1] + A_mat[2,5] * Lam6[2] + A_mat[3,5] * Lam6[3] + A_mat[4,5] * Lam6[4] + A_mat[5,5] * Lam6[5] + A_mat[6,5] * Lam6[6] + A_mat[7,5] * Lam6[7] + A_mat[8,5] * Lam6[8]);
    Lam5[6] := Q_diag[6] * E_hor5[6] + (A_mat[1,6] * Lam6[1] + A_mat[2,6] * Lam6[2] + A_mat[3,6] * Lam6[3] + A_mat[4,6] * Lam6[4] + A_mat[5,6] * Lam6[5] + A_mat[6,6] * Lam6[6] + A_mat[7,6] * Lam6[7] + A_mat[8,6] * Lam6[8]);
    Lam5[7] := Q_diag[7] * E_hor5[7] + (A_mat[1,7] * Lam6[1] + A_mat[2,7] * Lam6[2] + A_mat[3,7] * Lam6[3] + A_mat[4,7] * Lam6[4] + A_mat[5,7] * Lam6[5] + A_mat[6,7] * Lam6[6] + A_mat[7,7] * Lam6[7] + A_mat[8,7] * Lam6[8]);
    Lam5[8] := Q_diag[8] * E_hor5[8] + (A_mat[1,8] * Lam6[1] + A_mat[2,8] * Lam6[2] + A_mat[3,8] * Lam6[3] + A_mat[4,8] * Lam6[4] + A_mat[5,8] * Lam6[5] + A_mat[6,8] * Lam6[6] + A_mat[7,8] * Lam6[7] + A_mat[8,8] * Lam6[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 5 *)
    GradU5[1] := R_diag[1] * (U_hor5[1] - U_hor4[1]) + (B_mat[1,1] * Lam6[1] + B_mat[2,1] * Lam6[2] + B_mat[3,1] * Lam6[3] + B_mat[4,1] * Lam6[4] + B_mat[5,1] * Lam6[5] + B_mat[6,1] * Lam6[6] + B_mat[7,1] * Lam6[7] + B_mat[8,1] * Lam6[8]);
    rMPC_CandU := U_hor5[1] - rMPC_StepAlpha * GradU5[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor4[1], du_max[1]);
    U_hor5[1] := LIMIT(u_min[1], U_hor4[1] + rMPC_DeltaU, u_max[1]);
    GradU5[2] := R_diag[2] * (U_hor5[2] - U_hor4[2]) + (B_mat[1,2] * Lam6[1] + B_mat[2,2] * Lam6[2] + B_mat[3,2] * Lam6[3] + B_mat[4,2] * Lam6[4] + B_mat[5,2] * Lam6[5] + B_mat[6,2] * Lam6[6] + B_mat[7,2] * Lam6[7] + B_mat[8,2] * Lam6[8]);
    rMPC_CandU := U_hor5[2] - rMPC_StepAlpha * GradU5[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor4[2], du_max[2]);
    U_hor5[2] := LIMIT(u_min[2], U_hor4[2] + rMPC_DeltaU, u_max[2]);
    GradU5[3] := R_diag[3] * (U_hor5[3] - U_hor4[3]) + (B_mat[1,3] * Lam6[1] + B_mat[2,3] * Lam6[2] + B_mat[3,3] * Lam6[3] + B_mat[4,3] * Lam6[4] + B_mat[5,3] * Lam6[5] + B_mat[6,3] * Lam6[6] + B_mat[7,3] * Lam6[7] + B_mat[8,3] * Lam6[8]);
    rMPC_CandU := U_hor5[3] - rMPC_StepAlpha * GradU5[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor4[3], du_max[3]);
    U_hor5[3] := LIMIT(u_min[3], U_hor4[3] + rMPC_DeltaU, u_max[3]);
    GradU5[4] := R_diag[4] * (U_hor5[4] - U_hor4[4]) + (B_mat[1,4] * Lam6[1] + B_mat[2,4] * Lam6[2] + B_mat[3,4] * Lam6[3] + B_mat[4,4] * Lam6[4] + B_mat[5,4] * Lam6[5] + B_mat[6,4] * Lam6[6] + B_mat[7,4] * Lam6[7] + B_mat[8,4] * Lam6[8]);
    rMPC_CandU := U_hor5[4] - rMPC_StepAlpha * GradU5[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor4[4], du_max[4]);
    U_hor5[4] := LIMIT(u_min[4], U_hor4[4] + rMPC_DeltaU, u_max[4]);
    GradU5[5] := R_diag[5] * (U_hor5[5] - U_hor4[5]) + (B_mat[1,5] * Lam6[1] + B_mat[2,5] * Lam6[2] + B_mat[3,5] * Lam6[3] + B_mat[4,5] * Lam6[4] + B_mat[5,5] * Lam6[5] + B_mat[6,5] * Lam6[6] + B_mat[7,5] * Lam6[7] + B_mat[8,5] * Lam6[8]);
    rMPC_CandU := U_hor5[5] - rMPC_StepAlpha * GradU5[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor4[5], du_max[5]);
    U_hor5[5] := LIMIT(u_min[5], U_hor4[5] + rMPC_DeltaU, u_max[5]);
    GradU5[6] := R_diag[6] * (U_hor5[6] - U_hor4[6]) + (B_mat[1,6] * Lam6[1] + B_mat[2,6] * Lam6[2] + B_mat[3,6] * Lam6[3] + B_mat[4,6] * Lam6[4] + B_mat[5,6] * Lam6[5] + B_mat[6,6] * Lam6[6] + B_mat[7,6] * Lam6[7] + B_mat[8,6] * Lam6[8]);
    rMPC_CandU := U_hor5[6] - rMPC_StepAlpha * GradU5[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor4[6], du_max[6]);
    U_hor5[6] := LIMIT(u_min[6], U_hor4[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 4: Lam4 = Q*E_hor4 + A^T * Lam5 *)
    Lam4[1] := Q_diag[1] * E_hor4[1] + (A_mat[1,1] * Lam5[1] + A_mat[2,1] * Lam5[2] + A_mat[3,1] * Lam5[3] + A_mat[4,1] * Lam5[4] + A_mat[5,1] * Lam5[5] + A_mat[6,1] * Lam5[6] + A_mat[7,1] * Lam5[7] + A_mat[8,1] * Lam5[8]);
    Lam4[2] := Q_diag[2] * E_hor4[2] + (A_mat[1,2] * Lam5[1] + A_mat[2,2] * Lam5[2] + A_mat[3,2] * Lam5[3] + A_mat[4,2] * Lam5[4] + A_mat[5,2] * Lam5[5] + A_mat[6,2] * Lam5[6] + A_mat[7,2] * Lam5[7] + A_mat[8,2] * Lam5[8]);
    Lam4[3] := Q_diag[3] * E_hor4[3] + (A_mat[1,3] * Lam5[1] + A_mat[2,3] * Lam5[2] + A_mat[3,3] * Lam5[3] + A_mat[4,3] * Lam5[4] + A_mat[5,3] * Lam5[5] + A_mat[6,3] * Lam5[6] + A_mat[7,3] * Lam5[7] + A_mat[8,3] * Lam5[8]);
    Lam4[4] := Q_diag[4] * E_hor4[4] + (A_mat[1,4] * Lam5[1] + A_mat[2,4] * Lam5[2] + A_mat[3,4] * Lam5[3] + A_mat[4,4] * Lam5[4] + A_mat[5,4] * Lam5[5] + A_mat[6,4] * Lam5[6] + A_mat[7,4] * Lam5[7] + A_mat[8,4] * Lam5[8]);
    Lam4[5] := Q_diag[5] * E_hor4[5] + (A_mat[1,5] * Lam5[1] + A_mat[2,5] * Lam5[2] + A_mat[3,5] * Lam5[3] + A_mat[4,5] * Lam5[4] + A_mat[5,5] * Lam5[5] + A_mat[6,5] * Lam5[6] + A_mat[7,5] * Lam5[7] + A_mat[8,5] * Lam5[8]);
    Lam4[6] := Q_diag[6] * E_hor4[6] + (A_mat[1,6] * Lam5[1] + A_mat[2,6] * Lam5[2] + A_mat[3,6] * Lam5[3] + A_mat[4,6] * Lam5[4] + A_mat[5,6] * Lam5[5] + A_mat[6,6] * Lam5[6] + A_mat[7,6] * Lam5[7] + A_mat[8,6] * Lam5[8]);
    Lam4[7] := Q_diag[7] * E_hor4[7] + (A_mat[1,7] * Lam5[1] + A_mat[2,7] * Lam5[2] + A_mat[3,7] * Lam5[3] + A_mat[4,7] * Lam5[4] + A_mat[5,7] * Lam5[5] + A_mat[6,7] * Lam5[6] + A_mat[7,7] * Lam5[7] + A_mat[8,7] * Lam5[8]);
    Lam4[8] := Q_diag[8] * E_hor4[8] + (A_mat[1,8] * Lam5[1] + A_mat[2,8] * Lam5[2] + A_mat[3,8] * Lam5[3] + A_mat[4,8] * Lam5[4] + A_mat[5,8] * Lam5[5] + A_mat[6,8] * Lam5[6] + A_mat[7,8] * Lam5[7] + A_mat[8,8] * Lam5[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 4 *)
    GradU4[1] := R_diag[1] * (U_hor4[1] - U_hor3[1]) + (B_mat[1,1] * Lam5[1] + B_mat[2,1] * Lam5[2] + B_mat[3,1] * Lam5[3] + B_mat[4,1] * Lam5[4] + B_mat[5,1] * Lam5[5] + B_mat[6,1] * Lam5[6] + B_mat[7,1] * Lam5[7] + B_mat[8,1] * Lam5[8]);
    rMPC_CandU := U_hor4[1] - rMPC_StepAlpha * GradU4[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor3[1], du_max[1]);
    U_hor4[1] := LIMIT(u_min[1], U_hor3[1] + rMPC_DeltaU, u_max[1]);
    GradU4[2] := R_diag[2] * (U_hor4[2] - U_hor3[2]) + (B_mat[1,2] * Lam5[1] + B_mat[2,2] * Lam5[2] + B_mat[3,2] * Lam5[3] + B_mat[4,2] * Lam5[4] + B_mat[5,2] * Lam5[5] + B_mat[6,2] * Lam5[6] + B_mat[7,2] * Lam5[7] + B_mat[8,2] * Lam5[8]);
    rMPC_CandU := U_hor4[2] - rMPC_StepAlpha * GradU4[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor3[2], du_max[2]);
    U_hor4[2] := LIMIT(u_min[2], U_hor3[2] + rMPC_DeltaU, u_max[2]);
    GradU4[3] := R_diag[3] * (U_hor4[3] - U_hor3[3]) + (B_mat[1,3] * Lam5[1] + B_mat[2,3] * Lam5[2] + B_mat[3,3] * Lam5[3] + B_mat[4,3] * Lam5[4] + B_mat[5,3] * Lam5[5] + B_mat[6,3] * Lam5[6] + B_mat[7,3] * Lam5[7] + B_mat[8,3] * Lam5[8]);
    rMPC_CandU := U_hor4[3] - rMPC_StepAlpha * GradU4[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor3[3], du_max[3]);
    U_hor4[3] := LIMIT(u_min[3], U_hor3[3] + rMPC_DeltaU, u_max[3]);
    GradU4[4] := R_diag[4] * (U_hor4[4] - U_hor3[4]) + (B_mat[1,4] * Lam5[1] + B_mat[2,4] * Lam5[2] + B_mat[3,4] * Lam5[3] + B_mat[4,4] * Lam5[4] + B_mat[5,4] * Lam5[5] + B_mat[6,4] * Lam5[6] + B_mat[7,4] * Lam5[7] + B_mat[8,4] * Lam5[8]);
    rMPC_CandU := U_hor4[4] - rMPC_StepAlpha * GradU4[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor3[4], du_max[4]);
    U_hor4[4] := LIMIT(u_min[4], U_hor3[4] + rMPC_DeltaU, u_max[4]);
    GradU4[5] := R_diag[5] * (U_hor4[5] - U_hor3[5]) + (B_mat[1,5] * Lam5[1] + B_mat[2,5] * Lam5[2] + B_mat[3,5] * Lam5[3] + B_mat[4,5] * Lam5[4] + B_mat[5,5] * Lam5[5] + B_mat[6,5] * Lam5[6] + B_mat[7,5] * Lam5[7] + B_mat[8,5] * Lam5[8]);
    rMPC_CandU := U_hor4[5] - rMPC_StepAlpha * GradU4[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor3[5], du_max[5]);
    U_hor4[5] := LIMIT(u_min[5], U_hor3[5] + rMPC_DeltaU, u_max[5]);
    GradU4[6] := R_diag[6] * (U_hor4[6] - U_hor3[6]) + (B_mat[1,6] * Lam5[1] + B_mat[2,6] * Lam5[2] + B_mat[3,6] * Lam5[3] + B_mat[4,6] * Lam5[4] + B_mat[5,6] * Lam5[5] + B_mat[6,6] * Lam5[6] + B_mat[7,6] * Lam5[7] + B_mat[8,6] * Lam5[8]);
    rMPC_CandU := U_hor4[6] - rMPC_StepAlpha * GradU4[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor3[6], du_max[6]);
    U_hor4[6] := LIMIT(u_min[6], U_hor3[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 3: Lam3 = Q*E_hor3 + A^T * Lam4 *)
    Lam3[1] := Q_diag[1] * E_hor3[1] + (A_mat[1,1] * Lam4[1] + A_mat[2,1] * Lam4[2] + A_mat[3,1] * Lam4[3] + A_mat[4,1] * Lam4[4] + A_mat[5,1] * Lam4[5] + A_mat[6,1] * Lam4[6] + A_mat[7,1] * Lam4[7] + A_mat[8,1] * Lam4[8]);
    Lam3[2] := Q_diag[2] * E_hor3[2] + (A_mat[1,2] * Lam4[1] + A_mat[2,2] * Lam4[2] + A_mat[3,2] * Lam4[3] + A_mat[4,2] * Lam4[4] + A_mat[5,2] * Lam4[5] + A_mat[6,2] * Lam4[6] + A_mat[7,2] * Lam4[7] + A_mat[8,2] * Lam4[8]);
    Lam3[3] := Q_diag[3] * E_hor3[3] + (A_mat[1,3] * Lam4[1] + A_mat[2,3] * Lam4[2] + A_mat[3,3] * Lam4[3] + A_mat[4,3] * Lam4[4] + A_mat[5,3] * Lam4[5] + A_mat[6,3] * Lam4[6] + A_mat[7,3] * Lam4[7] + A_mat[8,3] * Lam4[8]);
    Lam3[4] := Q_diag[4] * E_hor3[4] + (A_mat[1,4] * Lam4[1] + A_mat[2,4] * Lam4[2] + A_mat[3,4] * Lam4[3] + A_mat[4,4] * Lam4[4] + A_mat[5,4] * Lam4[5] + A_mat[6,4] * Lam4[6] + A_mat[7,4] * Lam4[7] + A_mat[8,4] * Lam4[8]);
    Lam3[5] := Q_diag[5] * E_hor3[5] + (A_mat[1,5] * Lam4[1] + A_mat[2,5] * Lam4[2] + A_mat[3,5] * Lam4[3] + A_mat[4,5] * Lam4[4] + A_mat[5,5] * Lam4[5] + A_mat[6,5] * Lam4[6] + A_mat[7,5] * Lam4[7] + A_mat[8,5] * Lam4[8]);
    Lam3[6] := Q_diag[6] * E_hor3[6] + (A_mat[1,6] * Lam4[1] + A_mat[2,6] * Lam4[2] + A_mat[3,6] * Lam4[3] + A_mat[4,6] * Lam4[4] + A_mat[5,6] * Lam4[5] + A_mat[6,6] * Lam4[6] + A_mat[7,6] * Lam4[7] + A_mat[8,6] * Lam4[8]);
    Lam3[7] := Q_diag[7] * E_hor3[7] + (A_mat[1,7] * Lam4[1] + A_mat[2,7] * Lam4[2] + A_mat[3,7] * Lam4[3] + A_mat[4,7] * Lam4[4] + A_mat[5,7] * Lam4[5] + A_mat[6,7] * Lam4[6] + A_mat[7,7] * Lam4[7] + A_mat[8,7] * Lam4[8]);
    Lam3[8] := Q_diag[8] * E_hor3[8] + (A_mat[1,8] * Lam4[1] + A_mat[2,8] * Lam4[2] + A_mat[3,8] * Lam4[3] + A_mat[4,8] * Lam4[4] + A_mat[5,8] * Lam4[5] + A_mat[6,8] * Lam4[6] + A_mat[7,8] * Lam4[7] + A_mat[8,8] * Lam4[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 3 *)
    GradU3[1] := R_diag[1] * (U_hor3[1] - U_hor2[1]) + (B_mat[1,1] * Lam4[1] + B_mat[2,1] * Lam4[2] + B_mat[3,1] * Lam4[3] + B_mat[4,1] * Lam4[4] + B_mat[5,1] * Lam4[5] + B_mat[6,1] * Lam4[6] + B_mat[7,1] * Lam4[7] + B_mat[8,1] * Lam4[8]);
    rMPC_CandU := U_hor3[1] - rMPC_StepAlpha * GradU3[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor2[1], du_max[1]);
    U_hor3[1] := LIMIT(u_min[1], U_hor2[1] + rMPC_DeltaU, u_max[1]);
    GradU3[2] := R_diag[2] * (U_hor3[2] - U_hor2[2]) + (B_mat[1,2] * Lam4[1] + B_mat[2,2] * Lam4[2] + B_mat[3,2] * Lam4[3] + B_mat[4,2] * Lam4[4] + B_mat[5,2] * Lam4[5] + B_mat[6,2] * Lam4[6] + B_mat[7,2] * Lam4[7] + B_mat[8,2] * Lam4[8]);
    rMPC_CandU := U_hor3[2] - rMPC_StepAlpha * GradU3[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor2[2], du_max[2]);
    U_hor3[2] := LIMIT(u_min[2], U_hor2[2] + rMPC_DeltaU, u_max[2]);
    GradU3[3] := R_diag[3] * (U_hor3[3] - U_hor2[3]) + (B_mat[1,3] * Lam4[1] + B_mat[2,3] * Lam4[2] + B_mat[3,3] * Lam4[3] + B_mat[4,3] * Lam4[4] + B_mat[5,3] * Lam4[5] + B_mat[6,3] * Lam4[6] + B_mat[7,3] * Lam4[7] + B_mat[8,3] * Lam4[8]);
    rMPC_CandU := U_hor3[3] - rMPC_StepAlpha * GradU3[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor2[3], du_max[3]);
    U_hor3[3] := LIMIT(u_min[3], U_hor2[3] + rMPC_DeltaU, u_max[3]);
    GradU3[4] := R_diag[4] * (U_hor3[4] - U_hor2[4]) + (B_mat[1,4] * Lam4[1] + B_mat[2,4] * Lam4[2] + B_mat[3,4] * Lam4[3] + B_mat[4,4] * Lam4[4] + B_mat[5,4] * Lam4[5] + B_mat[6,4] * Lam4[6] + B_mat[7,4] * Lam4[7] + B_mat[8,4] * Lam4[8]);
    rMPC_CandU := U_hor3[4] - rMPC_StepAlpha * GradU3[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor2[4], du_max[4]);
    U_hor3[4] := LIMIT(u_min[4], U_hor2[4] + rMPC_DeltaU, u_max[4]);
    GradU3[5] := R_diag[5] * (U_hor3[5] - U_hor2[5]) + (B_mat[1,5] * Lam4[1] + B_mat[2,5] * Lam4[2] + B_mat[3,5] * Lam4[3] + B_mat[4,5] * Lam4[4] + B_mat[5,5] * Lam4[5] + B_mat[6,5] * Lam4[6] + B_mat[7,5] * Lam4[7] + B_mat[8,5] * Lam4[8]);
    rMPC_CandU := U_hor3[5] - rMPC_StepAlpha * GradU3[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor2[5], du_max[5]);
    U_hor3[5] := LIMIT(u_min[5], U_hor2[5] + rMPC_DeltaU, u_max[5]);
    GradU3[6] := R_diag[6] * (U_hor3[6] - U_hor2[6]) + (B_mat[1,6] * Lam4[1] + B_mat[2,6] * Lam4[2] + B_mat[3,6] * Lam4[3] + B_mat[4,6] * Lam4[4] + B_mat[5,6] * Lam4[5] + B_mat[6,6] * Lam4[6] + B_mat[7,6] * Lam4[7] + B_mat[8,6] * Lam4[8]);
    rMPC_CandU := U_hor3[6] - rMPC_StepAlpha * GradU3[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor2[6], du_max[6]);
    U_hor3[6] := LIMIT(u_min[6], U_hor2[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 2: Lam2 = Q*E_hor2 + A^T * Lam3 *)
    Lam2[1] := Q_diag[1] * E_hor2[1] + (A_mat[1,1] * Lam3[1] + A_mat[2,1] * Lam3[2] + A_mat[3,1] * Lam3[3] + A_mat[4,1] * Lam3[4] + A_mat[5,1] * Lam3[5] + A_mat[6,1] * Lam3[6] + A_mat[7,1] * Lam3[7] + A_mat[8,1] * Lam3[8]);
    Lam2[2] := Q_diag[2] * E_hor2[2] + (A_mat[1,2] * Lam3[1] + A_mat[2,2] * Lam3[2] + A_mat[3,2] * Lam3[3] + A_mat[4,2] * Lam3[4] + A_mat[5,2] * Lam3[5] + A_mat[6,2] * Lam3[6] + A_mat[7,2] * Lam3[7] + A_mat[8,2] * Lam3[8]);
    Lam2[3] := Q_diag[3] * E_hor2[3] + (A_mat[1,3] * Lam3[1] + A_mat[2,3] * Lam3[2] + A_mat[3,3] * Lam3[3] + A_mat[4,3] * Lam3[4] + A_mat[5,3] * Lam3[5] + A_mat[6,3] * Lam3[6] + A_mat[7,3] * Lam3[7] + A_mat[8,3] * Lam3[8]);
    Lam2[4] := Q_diag[4] * E_hor2[4] + (A_mat[1,4] * Lam3[1] + A_mat[2,4] * Lam3[2] + A_mat[3,4] * Lam3[3] + A_mat[4,4] * Lam3[4] + A_mat[5,4] * Lam3[5] + A_mat[6,4] * Lam3[6] + A_mat[7,4] * Lam3[7] + A_mat[8,4] * Lam3[8]);
    Lam2[5] := Q_diag[5] * E_hor2[5] + (A_mat[1,5] * Lam3[1] + A_mat[2,5] * Lam3[2] + A_mat[3,5] * Lam3[3] + A_mat[4,5] * Lam3[4] + A_mat[5,5] * Lam3[5] + A_mat[6,5] * Lam3[6] + A_mat[7,5] * Lam3[7] + A_mat[8,5] * Lam3[8]);
    Lam2[6] := Q_diag[6] * E_hor2[6] + (A_mat[1,6] * Lam3[1] + A_mat[2,6] * Lam3[2] + A_mat[3,6] * Lam3[3] + A_mat[4,6] * Lam3[4] + A_mat[5,6] * Lam3[5] + A_mat[6,6] * Lam3[6] + A_mat[7,6] * Lam3[7] + A_mat[8,6] * Lam3[8]);
    Lam2[7] := Q_diag[7] * E_hor2[7] + (A_mat[1,7] * Lam3[1] + A_mat[2,7] * Lam3[2] + A_mat[3,7] * Lam3[3] + A_mat[4,7] * Lam3[4] + A_mat[5,7] * Lam3[5] + A_mat[6,7] * Lam3[6] + A_mat[7,7] * Lam3[7] + A_mat[8,7] * Lam3[8]);
    Lam2[8] := Q_diag[8] * E_hor2[8] + (A_mat[1,8] * Lam3[1] + A_mat[2,8] * Lam3[2] + A_mat[3,8] * Lam3[3] + A_mat[4,8] * Lam3[4] + A_mat[5,8] * Lam3[5] + A_mat[6,8] * Lam3[6] + A_mat[7,8] * Lam3[7] + A_mat[8,8] * Lam3[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 2 *)
    GradU2[1] := R_diag[1] * (U_hor2[1] - U_hor1[1]) + (B_mat[1,1] * Lam3[1] + B_mat[2,1] * Lam3[2] + B_mat[3,1] * Lam3[3] + B_mat[4,1] * Lam3[4] + B_mat[5,1] * Lam3[5] + B_mat[6,1] * Lam3[6] + B_mat[7,1] * Lam3[7] + B_mat[8,1] * Lam3[8]);
    rMPC_CandU := U_hor2[1] - rMPC_StepAlpha * GradU2[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - U_hor1[1], du_max[1]);
    U_hor2[1] := LIMIT(u_min[1], U_hor1[1] + rMPC_DeltaU, u_max[1]);
    GradU2[2] := R_diag[2] * (U_hor2[2] - U_hor1[2]) + (B_mat[1,2] * Lam3[1] + B_mat[2,2] * Lam3[2] + B_mat[3,2] * Lam3[3] + B_mat[4,2] * Lam3[4] + B_mat[5,2] * Lam3[5] + B_mat[6,2] * Lam3[6] + B_mat[7,2] * Lam3[7] + B_mat[8,2] * Lam3[8]);
    rMPC_CandU := U_hor2[2] - rMPC_StepAlpha * GradU2[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - U_hor1[2], du_max[2]);
    U_hor2[2] := LIMIT(u_min[2], U_hor1[2] + rMPC_DeltaU, u_max[2]);
    GradU2[3] := R_diag[3] * (U_hor2[3] - U_hor1[3]) + (B_mat[1,3] * Lam3[1] + B_mat[2,3] * Lam3[2] + B_mat[3,3] * Lam3[3] + B_mat[4,3] * Lam3[4] + B_mat[5,3] * Lam3[5] + B_mat[6,3] * Lam3[6] + B_mat[7,3] * Lam3[7] + B_mat[8,3] * Lam3[8]);
    rMPC_CandU := U_hor2[3] - rMPC_StepAlpha * GradU2[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - U_hor1[3], du_max[3]);
    U_hor2[3] := LIMIT(u_min[3], U_hor1[3] + rMPC_DeltaU, u_max[3]);
    GradU2[4] := R_diag[4] * (U_hor2[4] - U_hor1[4]) + (B_mat[1,4] * Lam3[1] + B_mat[2,4] * Lam3[2] + B_mat[3,4] * Lam3[3] + B_mat[4,4] * Lam3[4] + B_mat[5,4] * Lam3[5] + B_mat[6,4] * Lam3[6] + B_mat[7,4] * Lam3[7] + B_mat[8,4] * Lam3[8]);
    rMPC_CandU := U_hor2[4] - rMPC_StepAlpha * GradU2[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - U_hor1[4], du_max[4]);
    U_hor2[4] := LIMIT(u_min[4], U_hor1[4] + rMPC_DeltaU, u_max[4]);
    GradU2[5] := R_diag[5] * (U_hor2[5] - U_hor1[5]) + (B_mat[1,5] * Lam3[1] + B_mat[2,5] * Lam3[2] + B_mat[3,5] * Lam3[3] + B_mat[4,5] * Lam3[4] + B_mat[5,5] * Lam3[5] + B_mat[6,5] * Lam3[6] + B_mat[7,5] * Lam3[7] + B_mat[8,5] * Lam3[8]);
    rMPC_CandU := U_hor2[5] - rMPC_StepAlpha * GradU2[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - U_hor1[5], du_max[5]);
    U_hor2[5] := LIMIT(u_min[5], U_hor1[5] + rMPC_DeltaU, u_max[5]);
    GradU2[6] := R_diag[6] * (U_hor2[6] - U_hor1[6]) + (B_mat[1,6] * Lam3[1] + B_mat[2,6] * Lam3[2] + B_mat[3,6] * Lam3[3] + B_mat[4,6] * Lam3[4] + B_mat[5,6] * Lam3[5] + B_mat[6,6] * Lam3[6] + B_mat[7,6] * Lam3[7] + B_mat[8,6] * Lam3[8]);
    rMPC_CandU := U_hor2[6] - rMPC_StepAlpha * GradU2[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - U_hor1[6], du_max[6]);
    U_hor2[6] := LIMIT(u_min[6], U_hor1[6] + rMPC_DeltaU, u_max[6]);

    (* Adjoint Co-State Sweep Step k = 1: Lam1 = Q*E_hor1 + A^T * Lam2 *)
    Lam1[1] := Q_diag[1] * E_hor1[1] + (A_mat[1,1] * Lam2[1] + A_mat[2,1] * Lam2[2] + A_mat[3,1] * Lam2[3] + A_mat[4,1] * Lam2[4] + A_mat[5,1] * Lam2[5] + A_mat[6,1] * Lam2[6] + A_mat[7,1] * Lam2[7] + A_mat[8,1] * Lam2[8]);
    Lam1[2] := Q_diag[2] * E_hor1[2] + (A_mat[1,2] * Lam2[1] + A_mat[2,2] * Lam2[2] + A_mat[3,2] * Lam2[3] + A_mat[4,2] * Lam2[4] + A_mat[5,2] * Lam2[5] + A_mat[6,2] * Lam2[6] + A_mat[7,2] * Lam2[7] + A_mat[8,2] * Lam2[8]);
    Lam1[3] := Q_diag[3] * E_hor1[3] + (A_mat[1,3] * Lam2[1] + A_mat[2,3] * Lam2[2] + A_mat[3,3] * Lam2[3] + A_mat[4,3] * Lam2[4] + A_mat[5,3] * Lam2[5] + A_mat[6,3] * Lam2[6] + A_mat[7,3] * Lam2[7] + A_mat[8,3] * Lam2[8]);
    Lam1[4] := Q_diag[4] * E_hor1[4] + (A_mat[1,4] * Lam2[1] + A_mat[2,4] * Lam2[2] + A_mat[3,4] * Lam2[3] + A_mat[4,4] * Lam2[4] + A_mat[5,4] * Lam2[5] + A_mat[6,4] * Lam2[6] + A_mat[7,4] * Lam2[7] + A_mat[8,4] * Lam2[8]);
    Lam1[5] := Q_diag[5] * E_hor1[5] + (A_mat[1,5] * Lam2[1] + A_mat[2,5] * Lam2[2] + A_mat[3,5] * Lam2[3] + A_mat[4,5] * Lam2[4] + A_mat[5,5] * Lam2[5] + A_mat[6,5] * Lam2[6] + A_mat[7,5] * Lam2[7] + A_mat[8,5] * Lam2[8]);
    Lam1[6] := Q_diag[6] * E_hor1[6] + (A_mat[1,6] * Lam2[1] + A_mat[2,6] * Lam2[2] + A_mat[3,6] * Lam2[3] + A_mat[4,6] * Lam2[4] + A_mat[5,6] * Lam2[5] + A_mat[6,6] * Lam2[6] + A_mat[7,6] * Lam2[7] + A_mat[8,6] * Lam2[8]);
    Lam1[7] := Q_diag[7] * E_hor1[7] + (A_mat[1,7] * Lam2[1] + A_mat[2,7] * Lam2[2] + A_mat[3,7] * Lam2[3] + A_mat[4,7] * Lam2[4] + A_mat[5,7] * Lam2[5] + A_mat[6,7] * Lam2[6] + A_mat[7,7] * Lam2[7] + A_mat[8,7] * Lam2[8]);
    Lam1[8] := Q_diag[8] * E_hor1[8] + (A_mat[1,8] * Lam2[1] + A_mat[2,8] * Lam2[2] + A_mat[3,8] * Lam2[3] + A_mat[4,8] * Lam2[4] + A_mat[5,8] * Lam2[5] + A_mat[6,8] * Lam2[6] + A_mat[7,8] * Lam2[7] + A_mat[8,8] * Lam2[8]);
    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = 1 *)
    GradU1[1] := R_diag[1] * (U_hor1[1] - u_prev[1]) + (B_mat[1,1] * Lam2[1] + B_mat[2,1] * Lam2[2] + B_mat[3,1] * Lam2[3] + B_mat[4,1] * Lam2[4] + B_mat[5,1] * Lam2[5] + B_mat[6,1] * Lam2[6] + B_mat[7,1] * Lam2[7] + B_mat[8,1] * Lam2[8]);
    rMPC_CandU := U_hor1[1] - rMPC_StepAlpha * GradU1[1];
    rMPC_CandU := LIMIT(u_min[1], rMPC_CandU, u_max[1]);
    rMPC_DeltaU := LIMIT(-du_max[1], rMPC_CandU - u_prev[1], du_max[1]);
    U_hor1[1] := LIMIT(u_min[1], u_prev[1] + rMPC_DeltaU, u_max[1]);
    GradU1[2] := R_diag[2] * (U_hor1[2] - u_prev[2]) + (B_mat[1,2] * Lam2[1] + B_mat[2,2] * Lam2[2] + B_mat[3,2] * Lam2[3] + B_mat[4,2] * Lam2[4] + B_mat[5,2] * Lam2[5] + B_mat[6,2] * Lam2[6] + B_mat[7,2] * Lam2[7] + B_mat[8,2] * Lam2[8]);
    rMPC_CandU := U_hor1[2] - rMPC_StepAlpha * GradU1[2];
    rMPC_CandU := LIMIT(u_min[2], rMPC_CandU, u_max[2]);
    rMPC_DeltaU := LIMIT(-du_max[2], rMPC_CandU - u_prev[2], du_max[2]);
    U_hor1[2] := LIMIT(u_min[2], u_prev[2] + rMPC_DeltaU, u_max[2]);
    GradU1[3] := R_diag[3] * (U_hor1[3] - u_prev[3]) + (B_mat[1,3] * Lam2[1] + B_mat[2,3] * Lam2[2] + B_mat[3,3] * Lam2[3] + B_mat[4,3] * Lam2[4] + B_mat[5,3] * Lam2[5] + B_mat[6,3] * Lam2[6] + B_mat[7,3] * Lam2[7] + B_mat[8,3] * Lam2[8]);
    rMPC_CandU := U_hor1[3] - rMPC_StepAlpha * GradU1[3];
    rMPC_CandU := LIMIT(u_min[3], rMPC_CandU, u_max[3]);
    rMPC_DeltaU := LIMIT(-du_max[3], rMPC_CandU - u_prev[3], du_max[3]);
    U_hor1[3] := LIMIT(u_min[3], u_prev[3] + rMPC_DeltaU, u_max[3]);
    GradU1[4] := R_diag[4] * (U_hor1[4] - u_prev[4]) + (B_mat[1,4] * Lam2[1] + B_mat[2,4] * Lam2[2] + B_mat[3,4] * Lam2[3] + B_mat[4,4] * Lam2[4] + B_mat[5,4] * Lam2[5] + B_mat[6,4] * Lam2[6] + B_mat[7,4] * Lam2[7] + B_mat[8,4] * Lam2[8]);
    rMPC_CandU := U_hor1[4] - rMPC_StepAlpha * GradU1[4];
    rMPC_CandU := LIMIT(u_min[4], rMPC_CandU, u_max[4]);
    rMPC_DeltaU := LIMIT(-du_max[4], rMPC_CandU - u_prev[4], du_max[4]);
    U_hor1[4] := LIMIT(u_min[4], u_prev[4] + rMPC_DeltaU, u_max[4]);
    GradU1[5] := R_diag[5] * (U_hor1[5] - u_prev[5]) + (B_mat[1,5] * Lam2[1] + B_mat[2,5] * Lam2[2] + B_mat[3,5] * Lam2[3] + B_mat[4,5] * Lam2[4] + B_mat[5,5] * Lam2[5] + B_mat[6,5] * Lam2[6] + B_mat[7,5] * Lam2[7] + B_mat[8,5] * Lam2[8]);
    rMPC_CandU := U_hor1[5] - rMPC_StepAlpha * GradU1[5];
    rMPC_CandU := LIMIT(u_min[5], rMPC_CandU, u_max[5]);
    rMPC_DeltaU := LIMIT(-du_max[5], rMPC_CandU - u_prev[5], du_max[5]);
    U_hor1[5] := LIMIT(u_min[5], u_prev[5] + rMPC_DeltaU, u_max[5]);
    GradU1[6] := R_diag[6] * (U_hor1[6] - u_prev[6]) + (B_mat[1,6] * Lam2[1] + B_mat[2,6] * Lam2[2] + B_mat[3,6] * Lam2[3] + B_mat[4,6] * Lam2[4] + B_mat[5,6] * Lam2[5] + B_mat[6,6] * Lam2[6] + B_mat[7,6] * Lam2[7] + B_mat[8,6] * Lam2[8]);
    rMPC_CandU := U_hor1[6] - rMPC_StepAlpha * GradU1[6];
    rMPC_CandU := LIMIT(u_min[6], rMPC_CandU, u_max[6]);
    rMPC_DeltaU := LIMIT(-du_max[6], rMPC_CandU - u_prev[6], du_max[6]);
    U_hor1[6] := LIMIT(u_min[6], u_prev[6] + rMPC_DeltaU, u_max[6]);

(* --- 3.5 Explicit Quadratic Horizon Cost Evaluation J = J_stage + e8'*P*e8 --- *)
rMPC_StageCost_J := 0.0;
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor1[1] * E_hor1[1] + Q_diag[2] * E_hor1[2] * E_hor1[2] + Q_diag[3] * E_hor1[3] * E_hor1[3] + Q_diag[4] * E_hor1[4] * E_hor1[4] + Q_diag[5] * E_hor1[5] * E_hor1[5] + Q_diag[6] * E_hor1[6] * E_hor1[6] + Q_diag[7] * E_hor1[7] * E_hor1[7] + Q_diag[8] * E_hor1[8] * E_hor1[8]) + (R_diag[1] * (U_hor1[1] - u_prev[1]) * (U_hor1[1] - u_prev[1]) + R_diag[2] * (U_hor1[2] - u_prev[2]) * (U_hor1[2] - u_prev[2]) + R_diag[3] * (U_hor1[3] - u_prev[3]) * (U_hor1[3] - u_prev[3]) + R_diag[4] * (U_hor1[4] - u_prev[4]) * (U_hor1[4] - u_prev[4]) + R_diag[5] * (U_hor1[5] - u_prev[5]) * (U_hor1[5] - u_prev[5]) + R_diag[6] * (U_hor1[6] - u_prev[6]) * (U_hor1[6] - u_prev[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor2[1] * E_hor2[1] + Q_diag[2] * E_hor2[2] * E_hor2[2] + Q_diag[3] * E_hor2[3] * E_hor2[3] + Q_diag[4] * E_hor2[4] * E_hor2[4] + Q_diag[5] * E_hor2[5] * E_hor2[5] + Q_diag[6] * E_hor2[6] * E_hor2[6] + Q_diag[7] * E_hor2[7] * E_hor2[7] + Q_diag[8] * E_hor2[8] * E_hor2[8]) + (R_diag[1] * (U_hor2[1] - U_hor1[1]) * (U_hor2[1] - U_hor1[1]) + R_diag[2] * (U_hor2[2] - U_hor1[2]) * (U_hor2[2] - U_hor1[2]) + R_diag[3] * (U_hor2[3] - U_hor1[3]) * (U_hor2[3] - U_hor1[3]) + R_diag[4] * (U_hor2[4] - U_hor1[4]) * (U_hor2[4] - U_hor1[4]) + R_diag[5] * (U_hor2[5] - U_hor1[5]) * (U_hor2[5] - U_hor1[5]) + R_diag[6] * (U_hor2[6] - U_hor1[6]) * (U_hor2[6] - U_hor1[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor3[1] * E_hor3[1] + Q_diag[2] * E_hor3[2] * E_hor3[2] + Q_diag[3] * E_hor3[3] * E_hor3[3] + Q_diag[4] * E_hor3[4] * E_hor3[4] + Q_diag[5] * E_hor3[5] * E_hor3[5] + Q_diag[6] * E_hor3[6] * E_hor3[6] + Q_diag[7] * E_hor3[7] * E_hor3[7] + Q_diag[8] * E_hor3[8] * E_hor3[8]) + (R_diag[1] * (U_hor3[1] - U_hor2[1]) * (U_hor3[1] - U_hor2[1]) + R_diag[2] * (U_hor3[2] - U_hor2[2]) * (U_hor3[2] - U_hor2[2]) + R_diag[3] * (U_hor3[3] - U_hor2[3]) * (U_hor3[3] - U_hor2[3]) + R_diag[4] * (U_hor3[4] - U_hor2[4]) * (U_hor3[4] - U_hor2[4]) + R_diag[5] * (U_hor3[5] - U_hor2[5]) * (U_hor3[5] - U_hor2[5]) + R_diag[6] * (U_hor3[6] - U_hor2[6]) * (U_hor3[6] - U_hor2[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor4[1] * E_hor4[1] + Q_diag[2] * E_hor4[2] * E_hor4[2] + Q_diag[3] * E_hor4[3] * E_hor4[3] + Q_diag[4] * E_hor4[4] * E_hor4[4] + Q_diag[5] * E_hor4[5] * E_hor4[5] + Q_diag[6] * E_hor4[6] * E_hor4[6] + Q_diag[7] * E_hor4[7] * E_hor4[7] + Q_diag[8] * E_hor4[8] * E_hor4[8]) + (R_diag[1] * (U_hor4[1] - U_hor3[1]) * (U_hor4[1] - U_hor3[1]) + R_diag[2] * (U_hor4[2] - U_hor3[2]) * (U_hor4[2] - U_hor3[2]) + R_diag[3] * (U_hor4[3] - U_hor3[3]) * (U_hor4[3] - U_hor3[3]) + R_diag[4] * (U_hor4[4] - U_hor3[4]) * (U_hor4[4] - U_hor3[4]) + R_diag[5] * (U_hor4[5] - U_hor3[5]) * (U_hor4[5] - U_hor3[5]) + R_diag[6] * (U_hor4[6] - U_hor3[6]) * (U_hor4[6] - U_hor3[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor5[1] * E_hor5[1] + Q_diag[2] * E_hor5[2] * E_hor5[2] + Q_diag[3] * E_hor5[3] * E_hor5[3] + Q_diag[4] * E_hor5[4] * E_hor5[4] + Q_diag[5] * E_hor5[5] * E_hor5[5] + Q_diag[6] * E_hor5[6] * E_hor5[6] + Q_diag[7] * E_hor5[7] * E_hor5[7] + Q_diag[8] * E_hor5[8] * E_hor5[8]) + (R_diag[1] * (U_hor5[1] - U_hor4[1]) * (U_hor5[1] - U_hor4[1]) + R_diag[2] * (U_hor5[2] - U_hor4[2]) * (U_hor5[2] - U_hor4[2]) + R_diag[3] * (U_hor5[3] - U_hor4[3]) * (U_hor5[3] - U_hor4[3]) + R_diag[4] * (U_hor5[4] - U_hor4[4]) * (U_hor5[4] - U_hor4[4]) + R_diag[5] * (U_hor5[5] - U_hor4[5]) * (U_hor5[5] - U_hor4[5]) + R_diag[6] * (U_hor5[6] - U_hor4[6]) * (U_hor5[6] - U_hor4[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor6[1] * E_hor6[1] + Q_diag[2] * E_hor6[2] * E_hor6[2] + Q_diag[3] * E_hor6[3] * E_hor6[3] + Q_diag[4] * E_hor6[4] * E_hor6[4] + Q_diag[5] * E_hor6[5] * E_hor6[5] + Q_diag[6] * E_hor6[6] * E_hor6[6] + Q_diag[7] * E_hor6[7] * E_hor6[7] + Q_diag[8] * E_hor6[8] * E_hor6[8]) + (R_diag[1] * (U_hor6[1] - U_hor5[1]) * (U_hor6[1] - U_hor5[1]) + R_diag[2] * (U_hor6[2] - U_hor5[2]) * (U_hor6[2] - U_hor5[2]) + R_diag[3] * (U_hor6[3] - U_hor5[3]) * (U_hor6[3] - U_hor5[3]) + R_diag[4] * (U_hor6[4] - U_hor5[4]) * (U_hor6[4] - U_hor5[4]) + R_diag[5] * (U_hor6[5] - U_hor5[5]) * (U_hor6[5] - U_hor5[5]) + R_diag[6] * (U_hor6[6] - U_hor5[6]) * (U_hor6[6] - U_hor5[6]));
rMPC_StageCost_J := rMPC_StageCost_J + (Q_diag[1] * E_hor7[1] * E_hor7[1] + Q_diag[2] * E_hor7[2] * E_hor7[2] + Q_diag[3] * E_hor7[3] * E_hor7[3] + Q_diag[4] * E_hor7[4] * E_hor7[4] + Q_diag[5] * E_hor7[5] * E_hor7[5] + Q_diag[6] * E_hor7[6] * E_hor7[6] + Q_diag[7] * E_hor7[7] * E_hor7[7] + Q_diag[8] * E_hor7[8] * E_hor7[8]) + (R_diag[1] * (U_hor7[1] - U_hor6[1]) * (U_hor7[1] - U_hor6[1]) + R_diag[2] * (U_hor7[2] - U_hor6[2]) * (U_hor7[2] - U_hor6[2]) + R_diag[3] * (U_hor7[3] - U_hor6[3]) * (U_hor7[3] - U_hor6[3]) + R_diag[4] * (U_hor7[4] - U_hor6[4]) * (U_hor7[4] - U_hor6[4]) + R_diag[5] * (U_hor7[5] - U_hor6[5]) * (U_hor7[5] - U_hor6[5]) + R_diag[6] * (U_hor7[6] - U_hor6[6]) * (U_hor7[6] - U_hor6[6]));

(* Explicit Terminal Cost J_term = E_hor8^T * P_term * E_hor8 *)
rMPC_TermCost_J := 0.0;
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[1] * (P_term[1,1] * E_hor8[1] + P_term[1,2] * E_hor8[2] + P_term[1,3] * E_hor8[3] + P_term[1,4] * E_hor8[4] + P_term[1,5] * E_hor8[5] + P_term[1,6] * E_hor8[6] + P_term[1,7] * E_hor8[7] + P_term[1,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[2] * (P_term[2,1] * E_hor8[1] + P_term[2,2] * E_hor8[2] + P_term[2,3] * E_hor8[3] + P_term[2,4] * E_hor8[4] + P_term[2,5] * E_hor8[5] + P_term[2,6] * E_hor8[6] + P_term[2,7] * E_hor8[7] + P_term[2,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[3] * (P_term[3,1] * E_hor8[1] + P_term[3,2] * E_hor8[2] + P_term[3,3] * E_hor8[3] + P_term[3,4] * E_hor8[4] + P_term[3,5] * E_hor8[5] + P_term[3,6] * E_hor8[6] + P_term[3,7] * E_hor8[7] + P_term[3,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[4] * (P_term[4,1] * E_hor8[1] + P_term[4,2] * E_hor8[2] + P_term[4,3] * E_hor8[3] + P_term[4,4] * E_hor8[4] + P_term[4,5] * E_hor8[5] + P_term[4,6] * E_hor8[6] + P_term[4,7] * E_hor8[7] + P_term[4,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[5] * (P_term[5,1] * E_hor8[1] + P_term[5,2] * E_hor8[2] + P_term[5,3] * E_hor8[3] + P_term[5,4] * E_hor8[4] + P_term[5,5] * E_hor8[5] + P_term[5,6] * E_hor8[6] + P_term[5,7] * E_hor8[7] + P_term[5,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[6] * (P_term[6,1] * E_hor8[1] + P_term[6,2] * E_hor8[2] + P_term[6,3] * E_hor8[3] + P_term[6,4] * E_hor8[4] + P_term[6,5] * E_hor8[5] + P_term[6,6] * E_hor8[6] + P_term[6,7] * E_hor8[7] + P_term[6,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[7] * (P_term[7,1] * E_hor8[1] + P_term[7,2] * E_hor8[2] + P_term[7,3] * E_hor8[3] + P_term[7,4] * E_hor8[4] + P_term[7,5] * E_hor8[5] + P_term[7,6] * E_hor8[6] + P_term[7,7] * E_hor8[7] + P_term[7,8] * E_hor8[8]);
rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[8] * (P_term[8,1] * E_hor8[1] + P_term[8,2] * E_hor8[2] + P_term[8,3] * E_hor8[3] + P_term[8,4] * E_hor8[4] + P_term[8,5] * E_hor8[5] + P_term[8,6] * E_hor8[6] + P_term[8,7] * E_hor8[7] + P_term[8,8] * E_hor8[8]);

rMPC_ClampSlack_MN := MAX(x_hat[1] - 12.60, 0.0);
rMPC_TotalCost_J := rMPC_StageCost_J + rMPC_TermCost_J + 1500.0 * rMPC_ClampSlack_MN * rMPC_ClampSlack_MN;

(* --- 3.6 Enforce Final Slew-Rate Clamping & Soft Constraint Clamp Protection --- *)
rMPC_SlewLimitedFlag := FALSE;
IF ABS(U_hor1[1] - u_prev[1]) >= (du_max[1] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;
IF ABS(U_hor1[2] - u_prev[2]) >= (du_max[2] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;
IF ABS(U_hor1[4] - u_prev[4]) >= (du_max[4] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;

rMPC_Out_Clamp_pct      := LIMIT(0.0, U_hor1[1] - 25.0 * rMPC_ClampSlack_MN, 100.0);
rMPC_Out_PressA_pct     := LIMIT(0.0, U_hor1[2], 100.0);
rMPC_Out_ExhaustA_pct   := LIMIT(0.0, U_hor1[3], 100.0);
rMPC_Out_PressB_pct     := LIMIT(0.0, U_hor1[4], 100.0);
rMPC_Out_ExhaustB_pct   := LIMIT(0.0, U_hor1[5], 100.0);
rMPC_Out_PlatenHeat_pct := LIMIT(0.0, U_hor1[6], 100.0);

(* --- 3.7 Anti-Windup Decoupled PID Backup Regulators (Bumpless Tracking) --- *)
(* Clamp Force PID [kN] *)
rPID_Err := (x_ref[1] * 1000.0) - rVoted_ClampForce_kN;
rPID_Deriv := (rPID_Err - rPID_Clamp_PrevErr) / rDt_s;
rPID_Clamp_PrevErr := rPID_Err;
IF bCmd_AutoMPC_Enable THEN
    rPID_Clamp_Int := LIMIT(-20.0, rMPC_Out_Clamp_pct - 0.015 * rPID_Err, 100.0);
ELSE
    rPID_Out := 0.015 * rPID_Err + rPID_Clamp_Int + 0.0008 * rPID_Deriv;
    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN
        rPID_Clamp_Int := LIMIT(-20.0, rPID_Clamp_Int + 0.004 * rPID_Err * rDt_s, 100.0);
    END_IF;
END_IF;

(* Cavity A Bladder Pressure PID [bar] *)
rPID_Err := x_ref[2] - rVoted_BladderPressA_bar;
rPID_Deriv := (rPID_Err - rPID_PressA_PrevErr) / rDt_s;
rPID_PressA_PrevErr := rPID_Err;
IF bCmd_AutoMPC_Enable THEN
    rPID_PressA_Int := LIMIT(-20.0, rMPC_Out_PressA_pct - 6.5 * rPID_Err, 100.0);
ELSE
    rPID_Out := 6.5 * rPID_Err + rPID_PressA_Int + 0.25 * rPID_Deriv;
    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN
        rPID_PressA_Int := LIMIT(-20.0, rPID_PressA_Int + 1.8 * rPID_Err * rDt_s, 100.0);
    END_IF;
END_IF;

(* Cavity B Bladder Pressure PID [bar] *)
rPID_Err := x_ref[5] - rVoted_BladderPressB_bar;
rPID_Deriv := (rPID_Err - rPID_PressB_PrevErr) / rDt_s;
rPID_PressB_PrevErr := rPID_Err;
IF bCmd_AutoMPC_Enable THEN
    rPID_PressB_Int := LIMIT(-20.0, rMPC_Out_PressB_pct - 6.5 * rPID_Err, 100.0);
ELSE
    rPID_Out := 6.5 * rPID_Err + rPID_PressB_Int + 0.25 * rPID_Deriv;
    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN
        rPID_PressB_Int := LIMIT(-20.0, rPID_PressB_Int + 1.8 * rPID_Err * rDt_s, 100.0);
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(*          AND 16-SUBSTEP HYDRAULIC DOME VULCANIZATION SEQUENCER               *)
(* ============================================================================ *)

(* --- 4.1 Tie-Bar Load Distribution & Dome Parallelism Skew Monitoring --- *)
rTieBarMax_kN := MAX(rTieBarForce_FL_kN, MAX(rTieBarForce_FR_kN, MAX(rTieBarForce_RL_kN, rTieBarForce_RR_kN)));
rTieBarMin_kN := MIN(rTieBarForce_FL_kN, MIN(rTieBarForce_FR_kN, MIN(rTieBarForce_RL_kN, rTieBarForce_RR_kN)));
rTieBarImbalance_kN := rTieBarMax_kN - rTieBarMin_kN;
rDomeSkew_mm := ABS(rDomePos_Left_mm - rDomePos_Right_mm);

(* --- 4.2 PackML State Dwell Timer & Edge Detection --- *)
IF iPackML_State <> iPrevPackML_State THEN
    rPackML_DwellTimer_s := 0.0;
    iPrevPackML_State := iPackML_State;
ELSE
    rPackML_DwellTimer_s := rPackML_DwellTimer_s + rDt_s;
END_IF;

(* --- 4.3 Global PackML Safety & Abort Preemption Checks --- *)
IF bCmd_Abort OR NOT bSIF_SafetyHealthy OR (iActiveCriticalAlarms > 0) THEN
    IF (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
        iPackML_State := 8; (* ABORTING *)
    END_IF;
END_IF;

(* --- 4.4 17-State ISA-88 / PackML Deterministic State Machine --- *)
CASE iPackML_State OF
    0: (* UNDEFINED / POWER-ON INIT *)
        iCure_SubStep := 0;
        rCmd_MainClampValve_pct := 0.0;
        rCmd_DomeLiftValve_pct := 0.0;
        rCmd_HydPumpVFD_Hz := 0.0;
        IF bFirstScan = FALSE THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    1: (* CLEARING: Reset safety latches and verify zero-pressure depressurization *)
        rCmd_MainClampValve_pct := 0.0;
        rCmd_ShapeSteamValveA_pct := 0.0; rCmd_ShapeSteamValveB_pct := 0.0;
        rCmd_CureSteamValveA_pct := 0.0;  rCmd_CureSteamValveB_pct := 0.0;
        rCmd_N2CureValveA_pct := 0.0;     rCmd_N2CureValveB_pct := 0.0;
        rCmd_ExhaustValveA_pct := 50.0;   rCmd_ExhaustValveB_pct := 50.0;
        rCmd_CondensateDrainA_pct := 100.0; rCmd_CondensateDrainB_pct := 100.0;
        bCmd_VacuumValveA := FALSE;       bCmd_VacuumValveB := FALSE;
        rCmd_HydPumpVFD_Hz := 0.0;
        IF bSIF_SafetyHealthy AND bSIF_ZeroEnergyOK AND (rPackML_DwellTimer_s >= 1.5) THEN
            iCure_SubStep := 0;
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED: Press depressurized, hydraulic pump standby, lock pawl engaged if dome open *)
        rCmd_MainClampValve_pct := 0.0;
        rCmd_DomeLiftValve_pct := 0.0;
        rCmd_BayonetLockValve_pct := 0.0;
        rCmd_SegMoldA_CloseValve_pct := 0.0; rCmd_SegMoldB_CloseValve_pct := 0.0;
        rCmd_ShapeSteamValveA_pct := 0.0;    rCmd_ShapeSteamValveB_pct := 0.0;
        rCmd_CureSteamValveA_pct := 0.0;     rCmd_CureSteamValveB_pct := 0.0;
        rCmd_N2CureValveA_pct := 0.0;        rCmd_N2CureValveB_pct := 0.0;
        rCmd_ExhaustValveA_pct := 10.0;      rCmd_ExhaustValveB_pct := 10.0;
        rCmd_HydPumpVFD_Hz := 12.0;
        IF bCmd_Reset AND bSIF_SafetyHealthy AND bEnableController THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING: Spin up Hydraulic Power Unit VFD, check accumulator & platen soak *)
        rCmd_HydPumpVFD_Hz := 50.0;
        rCmd_ExhaustValveA_pct := 0.0; rCmd_ExhaustValveB_pct := 0.0;
        bCycleCompleteLatched := FALSE;
        IF (rHydAccumPress_bar >= 235.0) AND (rPlatenAvg_degC >= (rRecipe_PlatenTempSP_degC - 8.0))
           AND (rPackML_DwellTimer_s >= 1.0) THEN
            rActiveCycleTime_s := 0.0;
            rSubStepTimer_s := 0.0;
            rPeakClampThisCycle_kN := 0.0;
            rN2MeanPressSum_bar := 0.0;
            iN2MeanSampleCount := 0;
            rN2_MassConsumed_kg := 0.0;
            rSteam_MassConsumed_kg := 0.0;
            rHydEnergy_kJ := 0.0;
            rThermalEnergy_kJ := 0.0;
            FOR i := 1 TO 8 DO
                rNodeTempA_degC[i] := 28.0; rNodeTempB_degC[i] := 28.0;
                rNodeInductA_frac[i] := 0.0; rNodeInductB_frac[i] := 0.0;
                rNodeAlphaA[i] := 0.0; rNodeAlphaB[i] := 0.0;
                rNodeECUA[i] := 0.0; rNodeECUB[i] := 0.0;
            END_FOR;
            bCureComplete_A := FALSE; bCureComplete_B := FALSE;
            iCure_SubStep := 1;
            iPackML_State := 6; (* EXECUTE *)
        ELSIF bCmd_Stop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    4: (* IDLE: Hydraulic accumulator charged, mold heated, ready for Start command *)
        rCmd_HydPumpVFD_Hz := 25.0;
        rCmd_MainClampValve_pct := 0.0;
        IF bCmd_Start AND bSIF_SafetyHealthy AND bLoaderArm_Clear AND bUnloaderArm_Clear THEN
            iPackML_State := 3; (* STARTING *)
        ELSIF bCmd_Stop THEN
            iPackML_State := 7; (* STOPPING *)
        ELSIF bCmd_Suspend THEN
            iPackML_State := 13; (* SUSPENDING *)
        END_IF;

    5: (* SUSPENDED: Waiting on upstream green-tire conveyor / loader supply *)
        rCmd_HydPumpVFD_Hz := 18.0;
        IF bCmd_Unsuspend AND (bGreenTireLoaded_A OR bGreenTireLoaded_B) THEN
            iPackML_State := 14; (* UNSUSPENDING *)
        ELSIF bCmd_Stop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE: 16-SubStep Dual-Cavity PCR Tire Vulcanization Production Cycle *)
        rActiveCycleTime_s := rActiveCycleTime_s + rDt_s;
        rSubStepTimer_s := rSubStepTimer_s + rDt_s;
        rCmd_HydPumpVFD_Hz := 55.0;
        IF rVoted_ClampForce_kN > rPeakClampThisCycle_kN THEN
            rPeakClampThisCycle_kN := rVoted_ClampForce_kN;
        END_IF;

        IF bCmd_Hold THEN
            iPackML_State := 10; (* HOLDING *)
        ELSIF bCmd_Stop AND (iCure_SubStep >= 15) THEN
            iPackML_State := 7; (* STOPPING after unload *)
        END_IF;

        CASE iCure_SubStep OF
            1: (* SubStep 1: Green Tire Presence & Loader Arm Clearance Verification *)
                rCmd_DomeLiftValve_pct := 0.0;
                rCmd_MainClampValve_pct := 0.0;
                rCmd_CenterPostA_Servo_mm := 280.0;
                rCmd_CenterPostB_Servo_mm := 280.0;
                IF bLoaderArm_Clear AND bUnloaderArm_Clear AND ((bGreenTireLoaded_A AND bGreenTireLoaded_B)
                   OR (bCmd_SingleCavityMode_A AND bGreenTireLoaded_A)
                   OR (bCmd_SingleCavityMode_B AND bGreenTireLoaded_B)) THEN
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 2;
                END_IF;

            2: (* SubStep 2: Center Post Stretch & Low-Pressure Shaping Steam Pre-Inflation *)
                rCmd_CenterPostA_Servo_mm := rRecipe_StretchHeight_mm;
                rCmd_CenterPostB_Servo_mm := rRecipe_StretchHeight_mm;
                IF NOT bCmd_SingleCavityMode_B THEN
                    rCmd_ShapeSteamValveA_pct := LIMIT(0.0, (rRecipe_ShapePress_bar - rVoted_BladderPressA_bar) * 28.0, 75.0);
                END_IF;
                IF NOT bCmd_SingleCavityMode_A THEN
                    rCmd_ShapeSteamValveB_pct := LIMIT(0.0, (rRecipe_ShapePress_bar - rVoted_BladderPressB_bar) * 28.0, 75.0);
                END_IF;
                IF (rSubStepTimer_s >= rRecipe_ShapeTime_s)
                   AND (bCmd_SingleCavityMode_B OR (rVoted_BladderPressA_bar >= (rRecipe_ShapePress_bar - 0.25)))
                   AND (bCmd_SingleCavityMode_A OR (rVoted_BladderPressB_bar >= (rRecipe_ShapePress_bar - 0.25))) THEN
                    rCmd_ShapeSteamValveA_pct := 0.0;
                    rCmd_ShapeSteamValveB_pct := 0.0;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 3;
                END_IF;

            3: (* SubStep 3: Segmented Mold Container Closing & Radial Tread Segment Squeeze *)
                rCmd_SegMoldA_CloseValve_pct := 85.0;
                rCmd_SegMoldB_CloseValve_pct := 85.0;
                rCmd_DomeLiftValve_pct := -40.0; (* Controlled dome descent [%] *)
                IF (rSegMoldA_RadialGap_mm <= 0.35) AND (rSegMoldB_RadialGap_mm <= 0.35) THEN
                    rCmd_SegMoldA_CloseValve_pct := 35.0; (* Hold seated *)
                    rCmd_SegMoldB_CloseValve_pct := 35.0;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 4;
                END_IF;

            4: (* SubStep 4: Hydraulic Dome Seating & Bayonet Lock Ring Engagement *)
                rCmd_DomeLiftValve_pct := -15.0;
                IF (rDomePos_Left_mm <= 5.0) AND (rDomePos_Right_mm <= 5.0) AND (rDomeSkew_mm <= 1.2) THEN
                    rCmd_DomeLiftValve_pct := 0.0;
                    rCmd_BayonetLockValve_pct := 75.0;
                    IF bBayonetLock_Engaged_LS AND (rBayonetLockRing_Angle_deg >= 14.5) THEN
                        rCmd_BayonetLockValve_pct := 0.0;
                        bMoldClosed_Verified := TRUE;
                        rSubStepTimer_s := 0.0;
                        iCure_SubStep := 5;
                    END_IF;
                END_IF;

            5: (* SubStep 5: 12,000 kN Hydraulic Dome Clamping Force Ramp & Tie-Bar Equalization *)
                IF bCmd_AutoMPC_Enable THEN
                    rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                ELSE
                    rCmd_MainClampValve_pct := LIMIT(0.0, 0.015 * (rRecipe_TargetClampForce_kN - rVoted_ClampForce_kN) + rPID_Clamp_Int, 100.0);
                END_IF;
                IF (rVoted_ClampForce_kN >= (rRecipe_TargetClampForce_kN * 0.96)) AND (rTieBarImbalance_kN <= 350.0) THEN
                    rLeakTest_StartPressA_bar := rVoted_BladderPressA_bar;
                    rLeakTest_StartPressB_bar := rVoted_BladderPressB_bar;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 6;
                END_IF;

            6: (* SubStep 6: Shaping Bead-Pinch & Bladder Integrity Decay Leak Test (4.0 s) *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                rLeakDecayA_bar := rLeakTest_StartPressA_bar - rVoted_BladderPressA_bar;
                rLeakDecayB_bar := rLeakTest_StartPressB_bar - rVoted_BladderPressB_bar;
                IF (rSubStepTimer_s >= 4.0) AND (rLeakDecayA_bar <= 0.18) AND (rLeakDecayB_bar <= 0.18) THEN
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 7;
                END_IF;

            7: (* SubStep 7: Internal Bladder Heating Steam Purge & Air Sweep (8.0 s) *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                IF NOT bCmd_SingleCavityMode_B THEN
                    rCmd_CureSteamValveA_pct := 65.0;
                    rCmd_ExhaustValveA_pct := 30.0;
                END_IF;
                IF NOT bCmd_SingleCavityMode_A THEN
                    rCmd_CureSteamValveB_pct := 65.0;
                    rCmd_ExhaustValveB_pct := 30.0;
                END_IF;
                IF rSubStepTimer_s >= 8.0 THEN
                    rCmd_ExhaustValveA_pct := 0.0;
                    rCmd_ExhaustValveB_pct := 0.0;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 8;
                END_IF;

            8: (* SubStep 8: Saturated Heating Steam Cure Ramp & Soak (17.5 bar / 204 deg C) *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                IF bCmd_AutoMPC_Enable THEN
                    IF NOT bCmd_SingleCavityMode_B THEN rCmd_CureSteamValveA_pct := rMPC_Out_PressA_pct; END_IF;
                    IF NOT bCmd_SingleCavityMode_A THEN rCmd_CureSteamValveB_pct := rMPC_Out_PressB_pct; END_IF;
                ELSE
                    IF NOT bCmd_SingleCavityMode_B THEN
                        rCmd_CureSteamValveA_pct := LIMIT(0.0, 6.5 * (rRecipe_SteamCurePress_bar - rVoted_BladderPressA_bar) + rPID_PressA_Int, 100.0);
                    END_IF;
                    IF NOT bCmd_SingleCavityMode_A THEN
                        rCmd_CureSteamValveB_pct := LIMIT(0.0, 6.5 * (rRecipe_SteamCurePress_bar - rVoted_BladderPressB_bar) + rPID_PressB_Int, 100.0);
                    END_IF;
                END_IF;
                rSteam_MassConsumed_kg := rSteam_MassConsumed_kg + (rCmd_CureSteamValveA_pct + rCmd_CureSteamValveB_pct) * 0.0018 * rDt_s;
                IF rSubStepTimer_s >= rRecipe_SteamCureTime_s THEN
                    rCmd_CureSteamValveA_pct := 0.0;
                    rCmd_CureSteamValveB_pct := 0.0;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 9;
                END_IF;

            9: (* SubStep 9: Bumpless Steam-to-Nitrogen Crossover Valve Sequencing (3.0 s) *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                rCmd_CureSteamValveA_pct := 0.0; rCmd_CureSteamValveB_pct := 0.0;
                IF NOT bCmd_SingleCavityMode_B THEN rCmd_N2CureValveA_pct := 45.0; END_IF;
                IF NOT bCmd_SingleCavityMode_A THEN rCmd_N2CureValveB_pct := 45.0; END_IF;
                IF (rSubStepTimer_s >= 3.0) AND ((rVoted_BladderPressA_bar >= 18.0) OR bCmd_SingleCavityMode_B) THEN
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 10;
                END_IF;

            10: (* SubStep 10: High-Pressure Nitrogen Isobaric Cure (24.0 bar / 200 deg C) *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                IF bCmd_AutoMPC_Enable THEN
                    IF NOT bCmd_SingleCavityMode_B THEN rCmd_N2CureValveA_pct := rMPC_Out_PressA_pct; END_IF;
                    IF NOT bCmd_SingleCavityMode_A THEN rCmd_N2CureValveB_pct := rMPC_Out_PressB_pct; END_IF;
                ELSE
                    IF NOT bCmd_SingleCavityMode_B THEN
                        rCmd_N2CureValveA_pct := LIMIT(0.0, 6.5 * (rRecipe_N2CurePress_bar - rVoted_BladderPressA_bar) + rPID_PressA_Int, 100.0);
                    END_IF;
                    IF NOT bCmd_SingleCavityMode_A THEN
                        rCmd_N2CureValveB_pct := LIMIT(0.0, 6.5 * (rRecipe_N2CurePress_bar - rVoted_BladderPressB_bar) + rPID_PressB_Int, 100.0);
                    END_IF;
                END_IF;
                rN2_MassConsumed_kg := rN2_MassConsumed_kg + (rCmd_N2CureValveA_pct + rCmd_N2CureValveB_pct) * 0.0024 * rDt_s;
                rN2MeanPressSum_bar := rN2MeanPressSum_bar + 0.5 * (rVoted_BladderPressA_bar + rVoted_BladderPressB_bar);
                iN2MeanSampleCount := iN2MeanSampleCount + 1;
                bCureComplete_A := bCmd_SingleCavityMode_B OR ((rObs_CureECU_A >= rRecipe_TargetECU) AND (rObs_DegreeOfCure_A >= rRecipe_TargetT90_Frac));
                bCureComplete_B := bCmd_SingleCavityMode_A OR ((rObs_CureECU_B >= rRecipe_TargetECU) AND (rObs_DegreeOfCure_B >= rRecipe_TargetT90_Frac));
                IF (bCureComplete_A AND bCureComplete_B) OR (rSubStepTimer_s >= rRecipe_N2CureMaxTime_s) THEN
                    rCmd_N2CureValveA_pct := 0.0;
                    rCmd_N2CureValveB_pct := 0.0;
                    IF iN2MeanSampleCount > 0 THEN
                        rN2MeanPressCycle_bar := rN2MeanPressSum_bar / DINT_TO_REAL(iN2MeanSampleCount);
                    END_IF;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 11;
                END_IF;

            11: (* SubStep 11: Arrhenius End-Point & Cross-Section Quality Verification *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                bTireQualityPass_A := (rObs_CureECU_A >= (rRecipe_TargetECU - 1.5)) AND (rObs_CureECU_A <= (rRecipe_TargetECU + 6.0)) AND (rObs_DegreeOfCure_A >= rRecipe_TargetT90_Frac);
                bTireQualityPass_B := (rObs_CureECU_B >= (rRecipe_TargetECU - 1.5)) AND (rObs_CureECU_B <= (rRecipe_TargetECU + 6.0)) AND (rObs_DegreeOfCure_B >= rRecipe_TargetT90_Frac);
                IF rSubStepTimer_s >= 1.0 THEN
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 12;
                END_IF;

            12: (* SubStep 12: High-Pressure Nitrogen Closed-Loop Recovery & Blowdown *)
                rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
                IF rVoted_BladderPressA_bar > 4.5 THEN
                    bCmd_N2RecoverySolenoidA := TRUE;
                    rCmd_ExhaustValveA_pct := 0.0;
                ELSE
                    bCmd_N2RecoverySolenoidA := FALSE;
                    rCmd_ExhaustValveA_pct := 100.0;
                END_IF;
                IF rVoted_BladderPressB_bar > 4.5 THEN
                    bCmd_N2RecoverySolenoidB := TRUE;
                    rCmd_ExhaustValveB_pct := 0.0;
                ELSE
                    bCmd_N2RecoverySolenoidB := FALSE;
                    rCmd_ExhaustValveB_pct := 100.0;
                END_IF;
                IF (rVoted_BladderPressA_bar <= 0.12) AND (rVoted_BladderPressB_bar <= 0.12) THEN
                    bCmd_N2RecoverySolenoidA := FALSE; bCmd_N2RecoverySolenoidB := FALSE;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 13;
                END_IF;

            13: (* SubStep 13: Internal Bladder Vacuum Exhaust (-0.65 bar) & Collapse *)
                rCmd_ExhaustValveA_pct := 0.0; rCmd_ExhaustValveB_pct := 0.0;
                bCmd_VacuumValveA := TRUE;     bCmd_VacuumValveB := TRUE;
                IF ((rVoted_BladderPressA_bar <= -0.55) AND (rVoted_BladderPressB_bar <= -0.55)) OR (rSubStepTimer_s >= 12.0) THEN
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 14;
                END_IF;

            14: (* SubStep 14: Hydraulic Decompression, Bayonet Unlock & Dome Opening *)
                rCmd_MainClampValve_pct := 0.0;
                IF (rVoted_ClampForce_kN <= 50.0) AND bSIF_ZeroEnergyOK THEN
                    rCmd_BayonetLockValve_pct := -75.0;
                    IF bBayonetLock_Released_LS THEN
                        rCmd_BayonetLockValve_pct := 0.0;
                        bMoldClosed_Verified := FALSE;
                        rCmd_DomeLiftValve_pct := 65.0;
                        IF (rDomePos_Left_mm >= 1200.0) AND (rDomePos_Right_mm >= 1200.0) THEN
                            rCmd_DomeLiftValve_pct := 0.0;
                            rSubStepTimer_s := 0.0;
                            iCure_SubStep := 15;
                        END_IF;
                    END_IF;
                END_IF;

            15: (* SubStep 15: Segmented Mold Radial Retraction & Bladder Stripping *)
                rCmd_SegMoldA_CloseValve_pct := -80.0;
                rCmd_SegMoldB_CloseValve_pct := -80.0;
                rCmd_CenterPostA_Servo_mm := 520.0;
                rCmd_CenterPostB_Servo_mm := 520.0;
                IF (rSegMoldA_RadialGap_mm >= 16.0) AND (rSegMoldB_RadialGap_mm >= 16.0) AND (rSubStepTimer_s >= 6.0) THEN
                    bCmd_VacuumValveA := FALSE; bCmd_VacuumValveB := FALSE;
                    rCmd_SegMoldA_CloseValve_pct := 0.0; rCmd_SegMoldB_CloseValve_pct := 0.0;
                    rSubStepTimer_s := 0.0;
                    iCure_SubStep := 16;
                END_IF;

            16: (* SubStep 16: Post-Cure Inflator (PCI) Transfer & Cycle Completion *)
                IF bPCI_ReadyToReceive_A AND bPCI_ReadyToReceive_B AND (rSubStepTimer_s >= 3.0) THEN
                    bCycleCompleteLatched := TRUE;
                    iPackML_State := 16; (* COMPLETING *)
                END_IF;
        ELSE
            iCure_SubStep := 1;
        END_CASE;

    7: (* STOPPING: Safe depressurization and bring dome to rest *)
        rCmd_ShapeSteamValveA_pct := 0.0; rCmd_ShapeSteamValveB_pct := 0.0;
        rCmd_CureSteamValveA_pct := 0.0;  rCmd_CureSteamValveB_pct := 0.0;
        rCmd_N2CureValveA_pct := 0.0;     rCmd_N2CureValveB_pct := 0.0;
        rCmd_ExhaustValveA_pct := 60.0;   rCmd_ExhaustValveB_pct := 60.0;
        rCmd_MainClampValve_pct := 0.0;
        IF bSIF_ZeroEnergyOK AND (rVoted_ClampForce_kN <= 25.0) THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING: Immediate Safety Trip De-energize *)
        rCmd_MainClampValve_pct := 0.0; rCmd_DomeLiftValve_pct := 0.0;
        rCmd_HydPumpVFD_Hz := 0.0;      rCmd_BayonetLockValve_pct := 0.0;
        rCmd_SegMoldA_CloseValve_pct := 0.0; rCmd_SegMoldB_CloseValve_pct := 0.0;
        rCmd_ShapeSteamValveA_pct := 0.0; rCmd_ShapeSteamValveB_pct := 0.0;
        rCmd_CureSteamValveA_pct := 0.0;  rCmd_CureSteamValveB_pct := 0.0;
        rCmd_N2CureValveA_pct := 0.0;     rCmd_N2CureValveB_pct := 0.0;
        rCmd_ExhaustValveA_pct := 100.0;  rCmd_ExhaustValveB_pct := 100.0;
        IF rPackML_DwellTimer_s >= 0.5 THEN
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED: Locked out until fault cleared and operator resets safety *)
        rCmd_HydPumpVFD_Hz := 0.0;
        rCmd_ExhaustValveA_pct := 100.0; rCmd_ExhaustValveB_pct := 100.0;
        IF bCmd_Clear AND bSIF_SafetyHealthy THEN
            iPackML_State := 1; (* CLEARING *)
        END_IF;

    10: (* HOLDING: Maintain clamp force and thermal dwell safely *)
        rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
        rCmd_CureSteamValveA_pct := 0.0; rCmd_CureSteamValveB_pct := 0.0;
        rCmd_N2CureValveA_pct := 0.0;    rCmd_N2CureValveB_pct := 0.0;
        IF rPackML_DwellTimer_s >= 0.5 THEN
            iPackML_State := 11; (* HELD *)
        END_IF;

    11: (* HELD: Process held in iso-clamp waiting for Unhold *)
        rCmd_MainClampValve_pct := rMPC_Out_Clamp_pct;
        IF bCmd_Unhold AND bSIF_SafetyHealthy THEN
            iPackML_State := 12; (* UNHOLDING *)
        ELSIF bCmd_Stop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    12: (* UNHOLDING: Re-stabilize bladder pressure before resuming Execute *)
        IF rPackML_DwellTimer_s >= 1.0 THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    13: (* SUSPENDING: Park dome open and idle hydraulic pump *)
        rCmd_HydPumpVFD_Hz := 18.0;
        IF rPackML_DwellTimer_s >= 0.5 THEN
            iPackML_State := 5; (* SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING: Re-pressurize hydraulic accumulator before Idle *)
        rCmd_HydPumpVFD_Hz := 45.0;
        IF (rHydAccumPress_bar >= 230.0) AND (rPackML_DwellTimer_s >= 1.0) THEN
            iPackML_State := 4; (* IDLE *)
        END_IF;

    15: (* RESETTING: Verify zero-energy, home center posts, verify interlocks *)
        rCmd_CenterPostA_Servo_mm := 280.0;
        rCmd_CenterPostB_Servo_mm := 280.0;
        rCmd_ExhaustValveA_pct := 0.0; rCmd_ExhaustValveB_pct := 0.0;
        IF bSIF_SafetyHealthy AND bSIF_ZeroEnergyOK AND (rPackML_DwellTimer_s >= 1.0) THEN
            iCure_SubStep := 0;
            iPackML_State := 4; (* IDLE *)
        END_IF;

    16: (* COMPLETING: Finalize SPC & cycle energy accounting *)
        rCmd_MainClampValve_pct := 0.0;
        IF rPackML_DwellTimer_s >= 0.5 THEN
            iPackML_State := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE: Await Reset or automatic continuous restart *)
        IF bCmd_Reset THEN
            iPackML_State := 15; (* RESETTING *)
        ELSIF bCmd_Start AND bGreenTireLoaded_A AND bGreenTireLoaded_B AND bLoaderArm_Clear THEN
            iPackML_State := 3; (* STARTING next tire cycle *)
        ELSIF bCmd_Stop THEN
            iPackML_State := 7; (* STOPPING *)
        END_IF;
ELSE
    iPackML_State := 2; (* STOPPED *)
END_CASE;

(* --- 4.5 Condensate Drain Level Differential Pressure Control (Cavity A & B) --- *)
rCondErrA_mm := rCondensateLevelA_mm - 18.0; (* Target pot level 18 [mm] *)
rCondTrapDeltaT_A_degC := rVoted_BladderTempA_degC - rCondensateTempA_degC;
IF (iPackML_State = 6) AND (iCure_SubStep >= 7) AND (iCure_SubStep <= 11) THEN
    rPID_CondA_Int := LIMIT(0.0, rPID_CondA_Int + 0.45 * rCondErrA_mm * rDt_s, 100.0);
    rCmd_CondensateDrainA_pct := LIMIT(5.0, 2.2 * rCondErrA_mm + rPID_CondA_Int + MAX(rCondTrapDeltaT_A_degC - 8.0, 0.0) * 3.5, 100.0);
    IF rCondensateDiffPressA_bar < 0.08 THEN
        (* Prevent live steam blow-through by throttling minimum drain *)
        rCmd_CondensateDrainA_pct := MIN(rCmd_CondensateDrainA_pct, 12.0);
    END_IF;
ELSE
    rPID_CondA_Int := 0.0;
    rCmd_CondensateDrainA_pct := 0.0;
END_IF;

rCondErrB_mm := rCondensateLevelB_mm - 18.0;
rCondTrapDeltaT_B_degC := rVoted_BladderTempB_degC - rCondensateTempB_degC;
IF (iPackML_State = 6) AND (iCure_SubStep >= 7) AND (iCure_SubStep <= 11) THEN
    rPID_CondB_Int := LIMIT(0.0, rPID_CondB_Int + 0.45 * rCondErrB_mm * rDt_s, 100.0);
    rCmd_CondensateDrainB_pct := LIMIT(5.0, 2.2 * rCondErrB_mm + rPID_CondB_Int + MAX(rCondTrapDeltaT_B_degC - 8.0, 0.0) * 3.5, 100.0);
    IF rCondensateDiffPressB_bar < 0.08 THEN
        rCmd_CondensateDrainB_pct := MIN(rCmd_CondensateDrainB_pct, 12.0);
    END_IF;
ELSE
    rPID_CondB_Int := 0.0;
    rCmd_CondensateDrainB_pct := 0.0;
END_IF;

(* --- 4.6 7-Zone Mold, Platen & Hydraulic Dome Thermal PID Regulators --- *)
(* Zone 1: Cavity A Top Sidewall Platen *)
rZoneErr := (rRecipe_PlatenTempSP_degC) - rTemp_TopPlatenA_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[1]) / rDt_s;
rPID_Platen_PrevErr[1] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[1] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[1] := LIMIT(0.0, rPID_Platen_Int[1] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_TopPlatenA_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_TopPlatenA_Heat_pct := 0.0;
END_IF;

(* Zone 2: Cavity A Bottom Sidewall Platen *)
rZoneErr := (rRecipe_PlatenTempSP_degC) - rTemp_BotPlatenA_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[2]) / rDt_s;
rPID_Platen_PrevErr[2] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[2] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[2] := LIMIT(0.0, rPID_Platen_Int[2] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_BotPlatenA_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_BotPlatenA_Heat_pct := 0.0;
END_IF;

(* Zone 3: Cavity A Segmented Tread Ring *)
rZoneErr := (rRecipe_PlatenTempSP_degC - 2.0) - rTemp_TreadRingA_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[3]) / rDt_s;
rPID_Platen_PrevErr[3] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[3] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[3] := LIMIT(0.0, rPID_Platen_Int[3] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_TreadRingA_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_TreadRingA_Heat_pct := 0.0;
END_IF;

(* Zone 4: Cavity B Top Sidewall Platen *)
rZoneErr := (rRecipe_PlatenTempSP_degC) - rTemp_TopPlatenB_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[4]) / rDt_s;
rPID_Platen_PrevErr[4] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[4] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[4] := LIMIT(0.0, rPID_Platen_Int[4] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_TopPlatenB_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_TopPlatenB_Heat_pct := 0.0;
END_IF;

(* Zone 5: Cavity B Bottom Sidewall Platen *)
rZoneErr := (rRecipe_PlatenTempSP_degC) - rTemp_BotPlatenB_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[5]) / rDt_s;
rPID_Platen_PrevErr[5] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[5] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[5] := LIMIT(0.0, rPID_Platen_Int[5] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_BotPlatenB_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_BotPlatenB_Heat_pct := 0.0;
END_IF;

(* Zone 6: Cavity B Segmented Tread Ring *)
rZoneErr := (rRecipe_PlatenTempSP_degC - 2.0) - rTemp_TreadRingB_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[6]) / rDt_s;
rPID_Platen_PrevErr[6] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[6] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[6] := LIMIT(0.0, rPID_Platen_Int[6] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_TreadRingB_Heat_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_TreadRingB_Heat_pct := 0.0;
END_IF;

(* Zone 7: Hydraulic Dome Thermal Jacket *)
rZoneErr := (rRecipe_PlatenTempSP_degC - 10.0) - rTemp_DomeChamber_degC;
rZoneDeriv := (rZoneErr - rPID_Platen_PrevErr[7]) / rDt_s;
rPID_Platen_PrevErr[7] := rZoneErr;
rZoneOut := 4.2 * rZoneErr + rPID_Platen_Int[7] + 0.65 * rZoneDeriv;
IF (rZoneOut >= 0.0) AND (rZoneOut <= 100.0) THEN
    rPID_Platen_Int[7] := LIMIT(0.0, rPID_Platen_Int[7] + 0.12 * rZoneErr * rDt_s, 100.0);
END_IF;
IF bEnableController AND bSIF_SafetyHealthy THEN
    rCmd_DomeHeater_pct := LIMIT(0.0, rZoneOut, 100.0);
ELSE
    rCmd_DomeHeater_pct := 0.0;
END_IF;

(* --- 4.7 Update Previous Control Memory u_prev[1..6] & Cycle Energy Accounting --- *)
u_prev[1] := rCmd_MainClampValve_pct;
u_prev[2] := MAX(rCmd_ShapeSteamValveA_pct, MAX(rCmd_CureSteamValveA_pct, rCmd_N2CureValveA_pct));
u_prev[3] := MAX(rCmd_ExhaustValveA_pct, rCmd_CondensateDrainA_pct);
u_prev[4] := MAX(rCmd_ShapeSteamValveB_pct, MAX(rCmd_CureSteamValveB_pct, rCmd_N2CureValveB_pct));
u_prev[5] := MAX(rCmd_ExhaustValveB_pct, rCmd_CondensateDrainB_pct);
u_prev[6] := (rCmd_TopPlatenA_Heat_pct + rCmd_BotPlatenA_Heat_pct + rCmd_TreadRingA_Heat_pct
    + rCmd_TopPlatenB_Heat_pct + rCmd_BotPlatenB_Heat_pct + rCmd_TreadRingB_Heat_pct) / 6.0;

rHydEnergy_kJ := rHydEnergy_kJ + (rCmd_HydPumpVFD_Hz / 50.0) * 42.0 * rDt_s;
rThermalEnergy_kJ := rThermalEnergy_kJ + (u_prev[6] * 0.85 + (rCmd_CureSteamValveA_pct + rCmd_CureSteamValveB_pct) * 1.15) * rDt_s;
rTotalEnergy_kJ := rHydEnergy_kJ + rThermalEnergy_kJ;

(* --- 4.8 Segmented Mold 8-Segment Taper-Cam Kinematics & Hydraulic Bulk Modulus --- *)
rSegMoldA_EstRadius_mm := 312.5 + rSegMoldA_RadialGap_mm;
rSegMoldB_EstRadius_mm := 312.5 + rSegMoldB_RadialGap_mm;
rSegMoldA_PinchForce_kN := MAX(0.0, rVoted_ClampForce_kN * 0.38 * rSegMoldA_CamAngle_tan
    - (rVoted_BladderPressA_bar * 0.1 * 185.0));
rSegMoldB_PinchForce_kN := MAX(0.0, rVoted_ClampForce_kN * 0.38 * rSegMoldA_CamAngle_tan
    - (rVoted_BladderPressB_bar * 0.1 * 185.0));

(* Effective hydraulic fluid bulk modulus derated by oil temperature [deg C] & entrained air *)
rHydBulkModulus_MPa := LIMIT(950.0, 1520.0 - 4.8 * MAX(rHydOilTemp_degC - 25.0, 0.0), 1550.0);
(* Adiabatic N2 accumulator gas volume P0*V0^1.4 = P*V^1.4, P0=180 bar, V0=24 L *)
rHydAccumGasVol_L := LIMIT(5.0, 24.0 * EXPT(180.0 / MAX(rHydAccumPress_bar, 50.0), 0.714286), 45.0);
rHydFlowDemand_Lmin := (rCmd_HydPumpVFD_Hz / 50.0) * 165.0;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS    *)
(*          32-ALARM MATRIX, DEBOUNCE TIMERS & SLA PRIORITY ESCALATION          *)
(* ============================================================================ *)

(* Alarm 01: HH Clamp Over-Tonnage > 12,800 kN [kN] *)
IF rVoted_ClampForce_kN >= 12800.0 THEN
    bAlarm_Raw[1] := TRUE;
ELSIF rVoted_ClampForce_kN <= 12200.0 THEN
    bAlarm_Raw[1] := FALSE;
END_IF;
IF bAlarm_Raw[1] THEN
    rAlarm_OffTimer_ms[1] := 0.0;
    rAlarm_OnTimer_ms[1] := MIN(rAlarm_OnTimer_ms[1] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[1] >= 50.0 THEN
        bAlarm_Active[1] := TRUE;
        IF NOT bAlarm_Shelved[1] THEN
            bAlarm_Latched[1] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 1;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[1] := 0.0;
    rAlarm_OffTimer_ms[1] := MIN(rAlarm_OffTimer_ms[1] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[1] >= 500.0 THEN
        bAlarm_Active[1] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[1] AND NOT bAlarm_Active[1] AND bCmd_AlarmAck THEN
    bAlarm_Latched[1] := FALSE;
    rAlarm_UnackTimer_s[1] := 0.0;
ELSIF bAlarm_Latched[1] THEN
    rAlarm_UnackTimer_s[1] := rAlarm_UnackTimer_s[1] + rDt_s;
    IF (rAlarm_UnackTimer_s[1] >= 30.0) AND (iAlarm_Priority[1] > 1) THEN
        iAlarm_Priority[1] := iAlarm_Priority[1] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[1] := 0.0;
    END_IF;
END_IF;

(* Alarm 02: HH Hyd Dome Press > 345 bar [bar] *)
IF rVoted_HydDomePress_bar >= 345.0 THEN
    bAlarm_Raw[2] := TRUE;
ELSIF rVoted_HydDomePress_bar <= 325.0 THEN
    bAlarm_Raw[2] := FALSE;
END_IF;
IF bAlarm_Raw[2] THEN
    rAlarm_OffTimer_ms[2] := 0.0;
    rAlarm_OnTimer_ms[2] := MIN(rAlarm_OnTimer_ms[2] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[2] >= 50.0 THEN
        bAlarm_Active[2] := TRUE;
        IF NOT bAlarm_Shelved[2] THEN
            bAlarm_Latched[2] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 2;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[2] := 0.0;
    rAlarm_OffTimer_ms[2] := MIN(rAlarm_OffTimer_ms[2] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[2] >= 500.0 THEN
        bAlarm_Active[2] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[2] AND NOT bAlarm_Active[2] AND bCmd_AlarmAck THEN
    bAlarm_Latched[2] := FALSE;
    rAlarm_UnackTimer_s[2] := 0.0;
ELSIF bAlarm_Latched[2] THEN
    rAlarm_UnackTimer_s[2] := rAlarm_UnackTimer_s[2] + rDt_s;
    IF (rAlarm_UnackTimer_s[2] >= 30.0) AND (iAlarm_Priority[2] > 1) THEN
        iAlarm_Priority[2] := iAlarm_Priority[2] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[2] := 0.0;
    END_IF;
END_IF;

(* Alarm 03: HH Bladder A Over-Pressure > 26.5 bar [bar] *)
IF rVoted_BladderPressA_bar >= 26.5 THEN
    bAlarm_Raw[3] := TRUE;
ELSIF rVoted_BladderPressA_bar <= 25.2 THEN
    bAlarm_Raw[3] := FALSE;
END_IF;
IF bAlarm_Raw[3] THEN
    rAlarm_OffTimer_ms[3] := 0.0;
    rAlarm_OnTimer_ms[3] := MIN(rAlarm_OnTimer_ms[3] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[3] >= 80.0 THEN
        bAlarm_Active[3] := TRUE;
        IF NOT bAlarm_Shelved[3] THEN
            bAlarm_Latched[3] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 3;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[3] := 0.0;
    rAlarm_OffTimer_ms[3] := MIN(rAlarm_OffTimer_ms[3] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[3] >= 500.0 THEN
        bAlarm_Active[3] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[3] AND NOT bAlarm_Active[3] AND bCmd_AlarmAck THEN
    bAlarm_Latched[3] := FALSE;
    rAlarm_UnackTimer_s[3] := 0.0;
ELSIF bAlarm_Latched[3] THEN
    rAlarm_UnackTimer_s[3] := rAlarm_UnackTimer_s[3] + rDt_s;
    IF (rAlarm_UnackTimer_s[3] >= 30.0) AND (iAlarm_Priority[3] > 1) THEN
        iAlarm_Priority[3] := iAlarm_Priority[3] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[3] := 0.0;
    END_IF;
END_IF;

(* Alarm 04: HH Bladder B Over-Pressure > 26.5 bar [bar] *)
IF rVoted_BladderPressB_bar >= 26.5 THEN
    bAlarm_Raw[4] := TRUE;
ELSIF rVoted_BladderPressB_bar <= 25.2 THEN
    bAlarm_Raw[4] := FALSE;
END_IF;
IF bAlarm_Raw[4] THEN
    rAlarm_OffTimer_ms[4] := 0.0;
    rAlarm_OnTimer_ms[4] := MIN(rAlarm_OnTimer_ms[4] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[4] >= 80.0 THEN
        bAlarm_Active[4] := TRUE;
        IF NOT bAlarm_Shelved[4] THEN
            bAlarm_Latched[4] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 4;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[4] := 0.0;
    rAlarm_OffTimer_ms[4] := MIN(rAlarm_OffTimer_ms[4] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[4] >= 500.0 THEN
        bAlarm_Active[4] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[4] AND NOT bAlarm_Active[4] AND bCmd_AlarmAck THEN
    bAlarm_Latched[4] := FALSE;
    rAlarm_UnackTimer_s[4] := 0.0;
ELSIF bAlarm_Latched[4] THEN
    rAlarm_UnackTimer_s[4] := rAlarm_UnackTimer_s[4] + rDt_s;
    IF (rAlarm_UnackTimer_s[4] >= 30.0) AND (iAlarm_Priority[4] > 1) THEN
        iAlarm_Priority[4] := iAlarm_Priority[4] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[4] := 0.0;
    END_IF;
END_IF;

(* Alarm 05: LL Clamp Force Loss During Cure < 10,800 kN [kN] *)
IF (iPackML_State = 6) AND (iCure_SubStep >= 6) AND (iCure_SubStep <= 11) AND (rVoted_ClampForce_kN <= 10800.0) THEN
    bAlarm_Raw[5] := TRUE;
ELSIF rVoted_ClampForce_kN >= 11300.0 THEN
    bAlarm_Raw[5] := FALSE;
END_IF;
IF bAlarm_Raw[5] THEN
    rAlarm_OffTimer_ms[5] := 0.0;
    rAlarm_OnTimer_ms[5] := MIN(rAlarm_OnTimer_ms[5] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[5] >= 150.0 THEN
        bAlarm_Active[5] := TRUE;
        IF NOT bAlarm_Shelved[5] THEN
            bAlarm_Latched[5] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 5;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[5] := 0.0;
    rAlarm_OffTimer_ms[5] := MIN(rAlarm_OffTimer_ms[5] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[5] >= 500.0 THEN
        bAlarm_Active[5] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[5] AND NOT bAlarm_Active[5] AND bCmd_AlarmAck THEN
    bAlarm_Latched[5] := FALSE;
    rAlarm_UnackTimer_s[5] := 0.0;
ELSIF bAlarm_Latched[5] THEN
    rAlarm_UnackTimer_s[5] := rAlarm_UnackTimer_s[5] + rDt_s;
    IF (rAlarm_UnackTimer_s[5] >= 30.0) AND (iAlarm_Priority[5] > 1) THEN
        iAlarm_Priority[5] := iAlarm_Priority[5] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[5] := 0.0;
    END_IF;
END_IF;

(* Alarm 06: HH Tie-Bar Eccentricity Imbalance > 950 kN [kN] *)
IF bMoldClosed_Verified AND (rTieBarImbalance_kN >= 950.0) THEN
    bAlarm_Raw[6] := TRUE;
ELSIF rTieBarImbalance_kN <= 700.0 THEN
    bAlarm_Raw[6] := FALSE;
END_IF;
IF bAlarm_Raw[6] THEN
    rAlarm_OffTimer_ms[6] := 0.0;
    rAlarm_OnTimer_ms[6] := MIN(rAlarm_OnTimer_ms[6] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[6] >= 200.0 THEN
        bAlarm_Active[6] := TRUE;
        IF NOT bAlarm_Shelved[6] THEN
            bAlarm_Latched[6] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 6;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[6] := 0.0;
    rAlarm_OffTimer_ms[6] := MIN(rAlarm_OffTimer_ms[6] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[6] >= 1000.0 THEN
        bAlarm_Active[6] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[6] AND NOT bAlarm_Active[6] AND bCmd_AlarmAck THEN
    bAlarm_Latched[6] := FALSE;
    rAlarm_UnackTimer_s[6] := 0.0;
ELSIF bAlarm_Latched[6] THEN
    rAlarm_UnackTimer_s[6] := rAlarm_UnackTimer_s[6] + rDt_s;
    IF (rAlarm_UnackTimer_s[6] >= 30.0) AND (iAlarm_Priority[6] > 1) THEN
        iAlarm_Priority[6] := iAlarm_Priority[6] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[6] := 0.0;
    END_IF;
END_IF;

(* Alarm 07: HH Dome Parallelism Skew > 4.5 mm [mm] *)
IF rDomeSkew_mm >= 4.5 THEN
    bAlarm_Raw[7] := TRUE;
ELSIF rDomeSkew_mm <= 2.5 THEN
    bAlarm_Raw[7] := FALSE;
END_IF;
IF bAlarm_Raw[7] THEN
    rAlarm_OffTimer_ms[7] := 0.0;
    rAlarm_OnTimer_ms[7] := MIN(rAlarm_OnTimer_ms[7] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[7] >= 100.0 THEN
        bAlarm_Active[7] := TRUE;
        IF NOT bAlarm_Shelved[7] THEN
            bAlarm_Latched[7] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 7;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[7] := 0.0;
    rAlarm_OffTimer_ms[7] := MIN(rAlarm_OffTimer_ms[7] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[7] >= 500.0 THEN
        bAlarm_Active[7] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[7] AND NOT bAlarm_Active[7] AND bCmd_AlarmAck THEN
    bAlarm_Latched[7] := FALSE;
    rAlarm_UnackTimer_s[7] := 0.0;
ELSIF bAlarm_Latched[7] THEN
    rAlarm_UnackTimer_s[7] := rAlarm_UnackTimer_s[7] + rDt_s;
    IF (rAlarm_UnackTimer_s[7] >= 30.0) AND (iAlarm_Priority[7] > 1) THEN
        iAlarm_Priority[7] := iAlarm_Priority[7] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[7] := 0.0;
    END_IF;
END_IF;

(* Alarm 08: Cat 4 PL e Safety SIF Trip Active [bool] *)
IF NOT bSIF_SafetyHealthy THEN
    bAlarm_Raw[8] := TRUE;
ELSIF bSIF_SafetyHealthy THEN
    bAlarm_Raw[8] := FALSE;
END_IF;
IF bAlarm_Raw[8] THEN
    rAlarm_OffTimer_ms[8] := 0.0;
    rAlarm_OnTimer_ms[8] := MIN(rAlarm_OnTimer_ms[8] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[8] >= 10.0 THEN
        bAlarm_Active[8] := TRUE;
        IF NOT bAlarm_Shelved[8] THEN
            bAlarm_Latched[8] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 8;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[8] := 0.0;
    rAlarm_OffTimer_ms[8] := MIN(rAlarm_OffTimer_ms[8] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[8] >= 200.0 THEN
        bAlarm_Active[8] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[8] AND NOT bAlarm_Active[8] AND bCmd_AlarmAck THEN
    bAlarm_Latched[8] := FALSE;
    rAlarm_UnackTimer_s[8] := 0.0;
ELSIF bAlarm_Latched[8] THEN
    rAlarm_UnackTimer_s[8] := rAlarm_UnackTimer_s[8] + rDt_s;
    IF (rAlarm_UnackTimer_s[8] >= 15.0) AND (iAlarm_Priority[8] > 1) THEN
        iAlarm_Priority[8] := iAlarm_Priority[8] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[8] := 0.0;
    END_IF;
END_IF;

(* Alarm 09: H Bladder A Pressure High > 25.2 bar [bar] *)
IF rVoted_BladderPressA_bar >= 25.2 THEN
    bAlarm_Raw[9] := TRUE;
ELSIF rVoted_BladderPressA_bar <= 24.5 THEN
    bAlarm_Raw[9] := FALSE;
END_IF;
IF bAlarm_Raw[9] THEN
    rAlarm_OffTimer_ms[9] := 0.0;
    rAlarm_OnTimer_ms[9] := MIN(rAlarm_OnTimer_ms[9] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[9] >= 250.0 THEN
        bAlarm_Active[9] := TRUE;
        IF NOT bAlarm_Shelved[9] THEN
            bAlarm_Latched[9] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 9;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[9] := 0.0;
    rAlarm_OffTimer_ms[9] := MIN(rAlarm_OffTimer_ms[9] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[9] >= 1000.0 THEN
        bAlarm_Active[9] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[9] AND NOT bAlarm_Active[9] AND bCmd_AlarmAck THEN
    bAlarm_Latched[9] := FALSE;
    rAlarm_UnackTimer_s[9] := 0.0;
ELSIF bAlarm_Latched[9] THEN
    rAlarm_UnackTimer_s[9] := rAlarm_UnackTimer_s[9] + rDt_s;
    IF (rAlarm_UnackTimer_s[9] >= 120.0) AND (iAlarm_Priority[9] > 1) THEN
        iAlarm_Priority[9] := iAlarm_Priority[9] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[9] := 0.0;
    END_IF;
END_IF;

(* Alarm 10: H Bladder B Pressure High > 25.2 bar [bar] *)
IF rVoted_BladderPressB_bar >= 25.2 THEN
    bAlarm_Raw[10] := TRUE;
ELSIF rVoted_BladderPressB_bar <= 24.5 THEN
    bAlarm_Raw[10] := FALSE;
END_IF;
IF bAlarm_Raw[10] THEN
    rAlarm_OffTimer_ms[10] := 0.0;
    rAlarm_OnTimer_ms[10] := MIN(rAlarm_OnTimer_ms[10] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[10] >= 250.0 THEN
        bAlarm_Active[10] := TRUE;
        IF NOT bAlarm_Shelved[10] THEN
            bAlarm_Latched[10] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 10;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[10] := 0.0;
    rAlarm_OffTimer_ms[10] := MIN(rAlarm_OffTimer_ms[10] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[10] >= 1000.0 THEN
        bAlarm_Active[10] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[10] AND NOT bAlarm_Active[10] AND bCmd_AlarmAck THEN
    bAlarm_Latched[10] := FALSE;
    rAlarm_UnackTimer_s[10] := 0.0;
ELSIF bAlarm_Latched[10] THEN
    rAlarm_UnackTimer_s[10] := rAlarm_UnackTimer_s[10] + rDt_s;
    IF (rAlarm_UnackTimer_s[10] >= 120.0) AND (iAlarm_Priority[10] > 1) THEN
        iAlarm_Priority[10] := iAlarm_Priority[10] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[10] := 0.0;
    END_IF;
END_IF;

(* Alarm 11: L Bladder A Cure Pressure Low During N2 < 22.8 bar [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 10) AND (rSubStepTimer_s > 15.0) AND (rVoted_BladderPressA_bar <= 22.8) THEN
    bAlarm_Raw[11] := TRUE;
ELSIF rVoted_BladderPressA_bar >= 23.4 THEN
    bAlarm_Raw[11] := FALSE;
END_IF;
IF bAlarm_Raw[11] THEN
    rAlarm_OffTimer_ms[11] := 0.0;
    rAlarm_OnTimer_ms[11] := MIN(rAlarm_OnTimer_ms[11] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[11] >= 500.0 THEN
        bAlarm_Active[11] := TRUE;
        IF NOT bAlarm_Shelved[11] THEN
            bAlarm_Latched[11] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 11;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[11] := 0.0;
    rAlarm_OffTimer_ms[11] := MIN(rAlarm_OffTimer_ms[11] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[11] >= 1000.0 THEN
        bAlarm_Active[11] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[11] AND NOT bAlarm_Active[11] AND bCmd_AlarmAck THEN
    bAlarm_Latched[11] := FALSE;
    rAlarm_UnackTimer_s[11] := 0.0;
ELSIF bAlarm_Latched[11] THEN
    rAlarm_UnackTimer_s[11] := rAlarm_UnackTimer_s[11] + rDt_s;
    IF (rAlarm_UnackTimer_s[11] >= 120.0) AND (iAlarm_Priority[11] > 1) THEN
        iAlarm_Priority[11] := iAlarm_Priority[11] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[11] := 0.0;
    END_IF;
END_IF;

(* Alarm 12: L Bladder B Cure Pressure Low During N2 < 22.8 bar [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 10) AND (rSubStepTimer_s > 15.0) AND (rVoted_BladderPressB_bar <= 22.8) THEN
    bAlarm_Raw[12] := TRUE;
ELSIF rVoted_BladderPressB_bar >= 23.4 THEN
    bAlarm_Raw[12] := FALSE;
END_IF;
IF bAlarm_Raw[12] THEN
    rAlarm_OffTimer_ms[12] := 0.0;
    rAlarm_OnTimer_ms[12] := MIN(rAlarm_OnTimer_ms[12] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[12] >= 500.0 THEN
        bAlarm_Active[12] := TRUE;
        IF NOT bAlarm_Shelved[12] THEN
            bAlarm_Latched[12] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 12;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[12] := 0.0;
    rAlarm_OffTimer_ms[12] := MIN(rAlarm_OffTimer_ms[12] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[12] >= 1000.0 THEN
        bAlarm_Active[12] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[12] AND NOT bAlarm_Active[12] AND bCmd_AlarmAck THEN
    bAlarm_Latched[12] := FALSE;
    rAlarm_UnackTimer_s[12] := 0.0;
ELSIF bAlarm_Latched[12] THEN
    rAlarm_UnackTimer_s[12] := rAlarm_UnackTimer_s[12] + rDt_s;
    IF (rAlarm_UnackTimer_s[12] >= 120.0) AND (iAlarm_Priority[12] > 1) THEN
        iAlarm_Priority[12] := iAlarm_Priority[12] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[12] := 0.0;
    END_IF;
END_IF;

(* Alarm 13: HH Bladder A Temp Over-Temp > 218 deg C [deg C] *)
IF rVoted_BladderTempA_degC >= 218.0 THEN
    bAlarm_Raw[13] := TRUE;
ELSIF rVoted_BladderTempA_degC <= 212.0 THEN
    bAlarm_Raw[13] := FALSE;
END_IF;
IF bAlarm_Raw[13] THEN
    rAlarm_OffTimer_ms[13] := 0.0;
    rAlarm_OnTimer_ms[13] := MIN(rAlarm_OnTimer_ms[13] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[13] >= 500.0 THEN
        bAlarm_Active[13] := TRUE;
        IF NOT bAlarm_Shelved[13] THEN
            bAlarm_Latched[13] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 13;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[13] := 0.0;
    rAlarm_OffTimer_ms[13] := MIN(rAlarm_OffTimer_ms[13] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[13] >= 1000.0 THEN
        bAlarm_Active[13] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[13] AND NOT bAlarm_Active[13] AND bCmd_AlarmAck THEN
    bAlarm_Latched[13] := FALSE;
    rAlarm_UnackTimer_s[13] := 0.0;
ELSIF bAlarm_Latched[13] THEN
    rAlarm_UnackTimer_s[13] := rAlarm_UnackTimer_s[13] + rDt_s;
    IF (rAlarm_UnackTimer_s[13] >= 120.0) AND (iAlarm_Priority[13] > 1) THEN
        iAlarm_Priority[13] := iAlarm_Priority[13] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[13] := 0.0;
    END_IF;
END_IF;

(* Alarm 14: HH Bladder B Temp Over-Temp > 218 deg C [deg C] *)
IF rVoted_BladderTempB_degC >= 218.0 THEN
    bAlarm_Raw[14] := TRUE;
ELSIF rVoted_BladderTempB_degC <= 212.0 THEN
    bAlarm_Raw[14] := FALSE;
END_IF;
IF bAlarm_Raw[14] THEN
    rAlarm_OffTimer_ms[14] := 0.0;
    rAlarm_OnTimer_ms[14] := MIN(rAlarm_OnTimer_ms[14] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[14] >= 500.0 THEN
        bAlarm_Active[14] := TRUE;
        IF NOT bAlarm_Shelved[14] THEN
            bAlarm_Latched[14] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 14;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[14] := 0.0;
    rAlarm_OffTimer_ms[14] := MIN(rAlarm_OffTimer_ms[14] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[14] >= 1000.0 THEN
        bAlarm_Active[14] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[14] AND NOT bAlarm_Active[14] AND bCmd_AlarmAck THEN
    bAlarm_Latched[14] := FALSE;
    rAlarm_UnackTimer_s[14] := 0.0;
ELSIF bAlarm_Latched[14] THEN
    rAlarm_UnackTimer_s[14] := rAlarm_UnackTimer_s[14] + rDt_s;
    IF (rAlarm_UnackTimer_s[14] >= 120.0) AND (iAlarm_Priority[14] > 1) THEN
        iAlarm_Priority[14] := iAlarm_Priority[14] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[14] := 0.0;
    END_IF;
END_IF;

(* Alarm 15: LL Cavity A Bead-Pinch Shaping Leak Detected [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 6) AND (rLeakDecayA_bar > 0.18) THEN
    bAlarm_Raw[15] := TRUE;
ELSIF iCure_SubStep <> 6 THEN
    bAlarm_Raw[15] := FALSE;
END_IF;
IF bAlarm_Raw[15] THEN
    rAlarm_OffTimer_ms[15] := 0.0;
    rAlarm_OnTimer_ms[15] := MIN(rAlarm_OnTimer_ms[15] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[15] >= 300.0 THEN
        bAlarm_Active[15] := TRUE;
        IF NOT bAlarm_Shelved[15] THEN
            bAlarm_Latched[15] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 15;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[15] := 0.0;
    rAlarm_OffTimer_ms[15] := MIN(rAlarm_OffTimer_ms[15] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[15] >= 500.0 THEN
        bAlarm_Active[15] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[15] AND NOT bAlarm_Active[15] AND bCmd_AlarmAck THEN
    bAlarm_Latched[15] := FALSE;
    rAlarm_UnackTimer_s[15] := 0.0;
ELSIF bAlarm_Latched[15] THEN
    rAlarm_UnackTimer_s[15] := rAlarm_UnackTimer_s[15] + rDt_s;
    IF (rAlarm_UnackTimer_s[15] >= 120.0) AND (iAlarm_Priority[15] > 1) THEN
        iAlarm_Priority[15] := iAlarm_Priority[15] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[15] := 0.0;
    END_IF;
END_IF;

(* Alarm 16: LL Cavity B Bead-Pinch Shaping Leak Detected [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 6) AND (rLeakDecayB_bar > 0.18) THEN
    bAlarm_Raw[16] := TRUE;
ELSIF iCure_SubStep <> 6 THEN
    bAlarm_Raw[16] := FALSE;
END_IF;
IF bAlarm_Raw[16] THEN
    rAlarm_OffTimer_ms[16] := 0.0;
    rAlarm_OnTimer_ms[16] := MIN(rAlarm_OnTimer_ms[16] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[16] >= 300.0 THEN
        bAlarm_Active[16] := TRUE;
        IF NOT bAlarm_Shelved[16] THEN
            bAlarm_Latched[16] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 16;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[16] := 0.0;
    rAlarm_OffTimer_ms[16] := MIN(rAlarm_OffTimer_ms[16] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[16] >= 500.0 THEN
        bAlarm_Active[16] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[16] AND NOT bAlarm_Active[16] AND bCmd_AlarmAck THEN
    bAlarm_Latched[16] := FALSE;
    rAlarm_UnackTimer_s[16] := 0.0;
ELSIF bAlarm_Latched[16] THEN
    rAlarm_UnackTimer_s[16] := rAlarm_UnackTimer_s[16] + rDt_s;
    IF (rAlarm_UnackTimer_s[16] >= 120.0) AND (iAlarm_Priority[16] > 1) THEN
        iAlarm_Priority[16] := iAlarm_Priority[16] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[16] := 0.0;
    END_IF;
END_IF;

(* Alarm 17: L Cavity A Under-Cure Arrhenius ECU Out-of-Spec [ECU] *)
IF bCycleCompleteLatched AND NOT bTireQualityPass_A THEN
    bAlarm_Raw[17] := TRUE;
ELSIF NOT bCycleCompleteLatched THEN
    bAlarm_Raw[17] := FALSE;
END_IF;
IF bAlarm_Raw[17] THEN
    rAlarm_OffTimer_ms[17] := 0.0;
    rAlarm_OnTimer_ms[17] := MIN(rAlarm_OnTimer_ms[17] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[17] >= 100.0 THEN
        bAlarm_Active[17] := TRUE;
        IF NOT bAlarm_Shelved[17] THEN
            bAlarm_Latched[17] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 17;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[17] := 0.0;
    rAlarm_OffTimer_ms[17] := MIN(rAlarm_OffTimer_ms[17] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[17] >= 500.0 THEN
        bAlarm_Active[17] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[17] AND NOT bAlarm_Active[17] AND bCmd_AlarmAck THEN
    bAlarm_Latched[17] := FALSE;
    rAlarm_UnackTimer_s[17] := 0.0;
ELSIF bAlarm_Latched[17] THEN
    rAlarm_UnackTimer_s[17] := rAlarm_UnackTimer_s[17] + rDt_s;
    IF (rAlarm_UnackTimer_s[17] >= 180.0) AND (iAlarm_Priority[17] > 1) THEN
        iAlarm_Priority[17] := iAlarm_Priority[17] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[17] := 0.0;
    END_IF;
END_IF;

(* Alarm 18: L Cavity B Under-Cure Arrhenius ECU Out-of-Spec [ECU] *)
IF bCycleCompleteLatched AND NOT bTireQualityPass_B THEN
    bAlarm_Raw[18] := TRUE;
ELSIF NOT bCycleCompleteLatched THEN
    bAlarm_Raw[18] := FALSE;
END_IF;
IF bAlarm_Raw[18] THEN
    rAlarm_OffTimer_ms[18] := 0.0;
    rAlarm_OnTimer_ms[18] := MIN(rAlarm_OnTimer_ms[18] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[18] >= 100.0 THEN
        bAlarm_Active[18] := TRUE;
        IF NOT bAlarm_Shelved[18] THEN
            bAlarm_Latched[18] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 18;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[18] := 0.0;
    rAlarm_OffTimer_ms[18] := MIN(rAlarm_OffTimer_ms[18] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[18] >= 500.0 THEN
        bAlarm_Active[18] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[18] AND NOT bAlarm_Active[18] AND bCmd_AlarmAck THEN
    bAlarm_Latched[18] := FALSE;
    rAlarm_UnackTimer_s[18] := 0.0;
ELSIF bAlarm_Latched[18] THEN
    rAlarm_UnackTimer_s[18] := rAlarm_UnackTimer_s[18] + rDt_s;
    IF (rAlarm_UnackTimer_s[18] >= 180.0) AND (iAlarm_Priority[18] > 1) THEN
        iAlarm_Priority[18] := iAlarm_Priority[18] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[18] := 0.0;
    END_IF;
END_IF;

(* Alarm 19: H Cavity A Condensate Pot Flooding > 45 mm [mm] *)
IF rCondensateLevelA_mm >= 45.0 THEN
    bAlarm_Raw[19] := TRUE;
ELSIF rCondensateLevelA_mm <= 32.0 THEN
    bAlarm_Raw[19] := FALSE;
END_IF;
IF bAlarm_Raw[19] THEN
    rAlarm_OffTimer_ms[19] := 0.0;
    rAlarm_OnTimer_ms[19] := MIN(rAlarm_OnTimer_ms[19] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[19] >= 1000.0 THEN
        bAlarm_Active[19] := TRUE;
        IF NOT bAlarm_Shelved[19] THEN
            bAlarm_Latched[19] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 19;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[19] := 0.0;
    rAlarm_OffTimer_ms[19] := MIN(rAlarm_OffTimer_ms[19] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[19] >= 2000.0 THEN
        bAlarm_Active[19] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[19] AND NOT bAlarm_Active[19] AND bCmd_AlarmAck THEN
    bAlarm_Latched[19] := FALSE;
    rAlarm_UnackTimer_s[19] := 0.0;
ELSIF bAlarm_Latched[19] THEN
    rAlarm_UnackTimer_s[19] := rAlarm_UnackTimer_s[19] + rDt_s;
    IF (rAlarm_UnackTimer_s[19] >= 300.0) AND (iAlarm_Priority[19] > 1) THEN
        iAlarm_Priority[19] := iAlarm_Priority[19] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[19] := 0.0;
    END_IF;
END_IF;

(* Alarm 20: H Cavity B Condensate Pot Flooding > 45 mm [mm] *)
IF rCondensateLevelB_mm >= 45.0 THEN
    bAlarm_Raw[20] := TRUE;
ELSIF rCondensateLevelB_mm <= 32.0 THEN
    bAlarm_Raw[20] := FALSE;
END_IF;
IF bAlarm_Raw[20] THEN
    rAlarm_OffTimer_ms[20] := 0.0;
    rAlarm_OnTimer_ms[20] := MIN(rAlarm_OnTimer_ms[20] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[20] >= 1000.0 THEN
        bAlarm_Active[20] := TRUE;
        IF NOT bAlarm_Shelved[20] THEN
            bAlarm_Latched[20] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 20;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[20] := 0.0;
    rAlarm_OffTimer_ms[20] := MIN(rAlarm_OffTimer_ms[20] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[20] >= 2000.0 THEN
        bAlarm_Active[20] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[20] AND NOT bAlarm_Active[20] AND bCmd_AlarmAck THEN
    bAlarm_Latched[20] := FALSE;
    rAlarm_UnackTimer_s[20] := 0.0;
ELSIF bAlarm_Latched[20] THEN
    rAlarm_UnackTimer_s[20] := rAlarm_UnackTimer_s[20] + rDt_s;
    IF (rAlarm_UnackTimer_s[20] >= 300.0) AND (iAlarm_Priority[20] > 1) THEN
        iAlarm_Priority[20] := iAlarm_Priority[20] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[20] := 0.0;
    END_IF;
END_IF;

(* Alarm 21: L Cavity A Steam Trap Blow-Through DeltaP < 0.05 bar [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 8) AND (rCondensateDiffPressA_bar <= 0.05) THEN
    bAlarm_Raw[21] := TRUE;
ELSIF rCondensateDiffPressA_bar >= 0.12 THEN
    bAlarm_Raw[21] := FALSE;
END_IF;
IF bAlarm_Raw[21] THEN
    rAlarm_OffTimer_ms[21] := 0.0;
    rAlarm_OnTimer_ms[21] := MIN(rAlarm_OnTimer_ms[21] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[21] >= 2000.0 THEN
        bAlarm_Active[21] := TRUE;
        IF NOT bAlarm_Shelved[21] THEN
            bAlarm_Latched[21] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 21;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[21] := 0.0;
    rAlarm_OffTimer_ms[21] := MIN(rAlarm_OffTimer_ms[21] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[21] >= 2000.0 THEN
        bAlarm_Active[21] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[21] AND NOT bAlarm_Active[21] AND bCmd_AlarmAck THEN
    bAlarm_Latched[21] := FALSE;
    rAlarm_UnackTimer_s[21] := 0.0;
ELSIF bAlarm_Latched[21] THEN
    rAlarm_UnackTimer_s[21] := rAlarm_UnackTimer_s[21] + rDt_s;
    IF (rAlarm_UnackTimer_s[21] >= 300.0) AND (iAlarm_Priority[21] > 1) THEN
        iAlarm_Priority[21] := iAlarm_Priority[21] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[21] := 0.0;
    END_IF;
END_IF;

(* Alarm 22: L Cavity B Steam Trap Blow-Through DeltaP < 0.05 bar [bar] *)
IF (iPackML_State = 6) AND (iCure_SubStep = 8) AND (rCondensateDiffPressB_bar <= 0.05) THEN
    bAlarm_Raw[22] := TRUE;
ELSIF rCondensateDiffPressB_bar >= 0.12 THEN
    bAlarm_Raw[22] := FALSE;
END_IF;
IF bAlarm_Raw[22] THEN
    rAlarm_OffTimer_ms[22] := 0.0;
    rAlarm_OnTimer_ms[22] := MIN(rAlarm_OnTimer_ms[22] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[22] >= 2000.0 THEN
        bAlarm_Active[22] := TRUE;
        IF NOT bAlarm_Shelved[22] THEN
            bAlarm_Latched[22] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 22;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[22] := 0.0;
    rAlarm_OffTimer_ms[22] := MIN(rAlarm_OffTimer_ms[22] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[22] >= 2000.0 THEN
        bAlarm_Active[22] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[22] AND NOT bAlarm_Active[22] AND bCmd_AlarmAck THEN
    bAlarm_Latched[22] := FALSE;
    rAlarm_UnackTimer_s[22] := 0.0;
ELSIF bAlarm_Latched[22] THEN
    rAlarm_UnackTimer_s[22] := rAlarm_UnackTimer_s[22] + rDt_s;
    IF (rAlarm_UnackTimer_s[22] >= 300.0) AND (iAlarm_Priority[22] > 1) THEN
        iAlarm_Priority[22] := iAlarm_Priority[22] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[22] := 0.0;
    END_IF;
END_IF;

(* Alarm 23: L Plant Steam Header Pressure Low < 16.5 bar [bar] *)
IF rSteamHeader_Press_bar <= 16.5 THEN
    bAlarm_Raw[23] := TRUE;
ELSIF rSteamHeader_Press_bar >= 17.2 THEN
    bAlarm_Raw[23] := FALSE;
END_IF;
IF bAlarm_Raw[23] THEN
    rAlarm_OffTimer_ms[23] := 0.0;
    rAlarm_OnTimer_ms[23] := MIN(rAlarm_OnTimer_ms[23] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[23] >= 1500.0 THEN
        bAlarm_Active[23] := TRUE;
        IF NOT bAlarm_Shelved[23] THEN
            bAlarm_Latched[23] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 23;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[23] := 0.0;
    rAlarm_OffTimer_ms[23] := MIN(rAlarm_OffTimer_ms[23] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[23] >= 2000.0 THEN
        bAlarm_Active[23] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[23] AND NOT bAlarm_Active[23] AND bCmd_AlarmAck THEN
    bAlarm_Latched[23] := FALSE;
    rAlarm_UnackTimer_s[23] := 0.0;
ELSIF bAlarm_Latched[23] THEN
    rAlarm_UnackTimer_s[23] := rAlarm_UnackTimer_s[23] + rDt_s;
    IF (rAlarm_UnackTimer_s[23] >= 300.0) AND (iAlarm_Priority[23] > 1) THEN
        iAlarm_Priority[23] := iAlarm_Priority[23] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[23] := 0.0;
    END_IF;
END_IF;

(* Alarm 24: L High-Pressure Nitrogen Header Low < 24.8 bar [bar] *)
IF rNitrogenHeader_Press_bar <= 24.8 THEN
    bAlarm_Raw[24] := TRUE;
ELSIF rNitrogenHeader_Press_bar >= 25.4 THEN
    bAlarm_Raw[24] := FALSE;
END_IF;
IF bAlarm_Raw[24] THEN
    rAlarm_OffTimer_ms[24] := 0.0;
    rAlarm_OnTimer_ms[24] := MIN(rAlarm_OnTimer_ms[24] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[24] >= 1500.0 THEN
        bAlarm_Active[24] := TRUE;
        IF NOT bAlarm_Shelved[24] THEN
            bAlarm_Latched[24] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 24;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[24] := 0.0;
    rAlarm_OffTimer_ms[24] := MIN(rAlarm_OffTimer_ms[24] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[24] >= 2000.0 THEN
        bAlarm_Active[24] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[24] AND NOT bAlarm_Active[24] AND bCmd_AlarmAck THEN
    bAlarm_Latched[24] := FALSE;
    rAlarm_UnackTimer_s[24] := 0.0;
ELSIF bAlarm_Latched[24] THEN
    rAlarm_UnackTimer_s[24] := rAlarm_UnackTimer_s[24] + rDt_s;
    IF (rAlarm_UnackTimer_s[24] >= 300.0) AND (iAlarm_Priority[24] > 1) THEN
        iAlarm_Priority[24] := iAlarm_Priority[24] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[24] := 0.0;
    END_IF;
END_IF;

(* Alarm 25: H Hydraulic Reservoir Oil Over-Temp > 62 deg C [deg C] *)
IF rHydOilTemp_degC >= 62.0 THEN
    bAlarm_Raw[25] := TRUE;
ELSIF rHydOilTemp_degC <= 56.0 THEN
    bAlarm_Raw[25] := FALSE;
END_IF;
IF bAlarm_Raw[25] THEN
    rAlarm_OffTimer_ms[25] := 0.0;
    rAlarm_OnTimer_ms[25] := MIN(rAlarm_OnTimer_ms[25] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[25] >= 2000.0 THEN
        bAlarm_Active[25] := TRUE;
        IF NOT bAlarm_Shelved[25] THEN
            bAlarm_Latched[25] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 25;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[25] := 0.0;
    rAlarm_OffTimer_ms[25] := MIN(rAlarm_OffTimer_ms[25] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[25] >= 3000.0 THEN
        bAlarm_Active[25] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[25] AND NOT bAlarm_Active[25] AND bCmd_AlarmAck THEN
    bAlarm_Latched[25] := FALSE;
    rAlarm_UnackTimer_s[25] := 0.0;
ELSIF bAlarm_Latched[25] THEN
    rAlarm_UnackTimer_s[25] := rAlarm_UnackTimer_s[25] + rDt_s;
    IF (rAlarm_UnackTimer_s[25] >= 300.0) AND (iAlarm_Priority[25] > 1) THEN
        iAlarm_Priority[25] := iAlarm_Priority[25] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[25] := 0.0;
    END_IF;
END_IF;

(* Alarm 26: L Hydraulic Reservoir Oil Level Low < 35 pct [%] *)
IF rHydOilLevel_pct <= 35.0 THEN
    bAlarm_Raw[26] := TRUE;
ELSIF rHydOilLevel_pct >= 42.0 THEN
    bAlarm_Raw[26] := FALSE;
END_IF;
IF bAlarm_Raw[26] THEN
    rAlarm_OffTimer_ms[26] := 0.0;
    rAlarm_OnTimer_ms[26] := MIN(rAlarm_OnTimer_ms[26] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[26] >= 1000.0 THEN
        bAlarm_Active[26] := TRUE;
        IF NOT bAlarm_Shelved[26] THEN
            bAlarm_Latched[26] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 26;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[26] := 0.0;
    rAlarm_OffTimer_ms[26] := MIN(rAlarm_OffTimer_ms[26] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[26] >= 2000.0 THEN
        bAlarm_Active[26] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[26] AND NOT bAlarm_Active[26] AND bCmd_AlarmAck THEN
    bAlarm_Latched[26] := FALSE;
    rAlarm_UnackTimer_s[26] := 0.0;
ELSIF bAlarm_Latched[26] THEN
    rAlarm_UnackTimer_s[26] := rAlarm_UnackTimer_s[26] + rDt_s;
    IF (rAlarm_UnackTimer_s[26] >= 300.0) AND (iAlarm_Priority[26] > 1) THEN
        iAlarm_Priority[26] := iAlarm_Priority[26] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[26] := 0.0;
    END_IF;
END_IF;

(* Alarm 27: TMR Triad 1 Clamp Force Degraded (< 2oo3) [mode] *)
IF iTMR_Mode_Clamp < 3 THEN
    bAlarm_Raw[27] := TRUE;
ELSIF iTMR_Mode_Clamp = 3 THEN
    bAlarm_Raw[27] := FALSE;
END_IF;
IF bAlarm_Raw[27] THEN
    rAlarm_OffTimer_ms[27] := 0.0;
    rAlarm_OnTimer_ms[27] := MIN(rAlarm_OnTimer_ms[27] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[27] >= 500.0 THEN
        bAlarm_Active[27] := TRUE;
        IF NOT bAlarm_Shelved[27] THEN
            bAlarm_Latched[27] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 27;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[27] := 0.0;
    rAlarm_OffTimer_ms[27] := MIN(rAlarm_OffTimer_ms[27] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[27] >= 1000.0 THEN
        bAlarm_Active[27] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[27] AND NOT bAlarm_Active[27] AND bCmd_AlarmAck THEN
    bAlarm_Latched[27] := FALSE;
    rAlarm_UnackTimer_s[27] := 0.0;
ELSIF bAlarm_Latched[27] THEN
    rAlarm_UnackTimer_s[27] := rAlarm_UnackTimer_s[27] + rDt_s;
    IF (rAlarm_UnackTimer_s[27] >= 600.0) AND (iAlarm_Priority[27] > 1) THEN
        iAlarm_Priority[27] := iAlarm_Priority[27] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[27] := 0.0;
    END_IF;
END_IF;

(* Alarm 28: TMR Triad 2 Hyd Pressure Degraded (< 2oo3) [mode] *)
IF iTMR_Mode_HydPress < 3 THEN
    bAlarm_Raw[28] := TRUE;
ELSIF iTMR_Mode_HydPress = 3 THEN
    bAlarm_Raw[28] := FALSE;
END_IF;
IF bAlarm_Raw[28] THEN
    rAlarm_OffTimer_ms[28] := 0.0;
    rAlarm_OnTimer_ms[28] := MIN(rAlarm_OnTimer_ms[28] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[28] >= 500.0 THEN
        bAlarm_Active[28] := TRUE;
        IF NOT bAlarm_Shelved[28] THEN
            bAlarm_Latched[28] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 28;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[28] := 0.0;
    rAlarm_OffTimer_ms[28] := MIN(rAlarm_OffTimer_ms[28] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[28] >= 1000.0 THEN
        bAlarm_Active[28] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[28] AND NOT bAlarm_Active[28] AND bCmd_AlarmAck THEN
    bAlarm_Latched[28] := FALSE;
    rAlarm_UnackTimer_s[28] := 0.0;
ELSIF bAlarm_Latched[28] THEN
    rAlarm_UnackTimer_s[28] := rAlarm_UnackTimer_s[28] + rDt_s;
    IF (rAlarm_UnackTimer_s[28] >= 600.0) AND (iAlarm_Priority[28] > 1) THEN
        iAlarm_Priority[28] := iAlarm_Priority[28] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[28] := 0.0;
    END_IF;
END_IF;

(* Alarm 29: TMR Triad 3/4 Cavity A Bladder Sensor Degraded [mode] *)
IF (iTMR_Mode_BladPressA < 3) OR (iTMR_Mode_BladTempA < 3) THEN
    bAlarm_Raw[29] := TRUE;
ELSIF (iTMR_Mode_BladPressA = 3) AND (iTMR_Mode_BladTempA = 3) THEN
    bAlarm_Raw[29] := FALSE;
END_IF;
IF bAlarm_Raw[29] THEN
    rAlarm_OffTimer_ms[29] := 0.0;
    rAlarm_OnTimer_ms[29] := MIN(rAlarm_OnTimer_ms[29] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[29] >= 500.0 THEN
        bAlarm_Active[29] := TRUE;
        IF NOT bAlarm_Shelved[29] THEN
            bAlarm_Latched[29] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 29;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[29] := 0.0;
    rAlarm_OffTimer_ms[29] := MIN(rAlarm_OffTimer_ms[29] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[29] >= 1000.0 THEN
        bAlarm_Active[29] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[29] AND NOT bAlarm_Active[29] AND bCmd_AlarmAck THEN
    bAlarm_Latched[29] := FALSE;
    rAlarm_UnackTimer_s[29] := 0.0;
ELSIF bAlarm_Latched[29] THEN
    rAlarm_UnackTimer_s[29] := rAlarm_UnackTimer_s[29] + rDt_s;
    IF (rAlarm_UnackTimer_s[29] >= 600.0) AND (iAlarm_Priority[29] > 1) THEN
        iAlarm_Priority[29] := iAlarm_Priority[29] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[29] := 0.0;
    END_IF;
END_IF;

(* Alarm 30: TMR Triad 5/6 Cavity B Bladder Sensor Degraded [mode] *)
IF (iTMR_Mode_BladPressB < 3) OR (iTMR_Mode_BladTempB < 3) THEN
    bAlarm_Raw[30] := TRUE;
ELSIF (iTMR_Mode_BladPressB = 3) AND (iTMR_Mode_BladTempB = 3) THEN
    bAlarm_Raw[30] := FALSE;
END_IF;
IF bAlarm_Raw[30] THEN
    rAlarm_OffTimer_ms[30] := 0.0;
    rAlarm_OnTimer_ms[30] := MIN(rAlarm_OnTimer_ms[30] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[30] >= 500.0 THEN
        bAlarm_Active[30] := TRUE;
        IF NOT bAlarm_Shelved[30] THEN
            bAlarm_Latched[30] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 30;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[30] := 0.0;
    rAlarm_OffTimer_ms[30] := MIN(rAlarm_OffTimer_ms[30] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[30] >= 1000.0 THEN
        bAlarm_Active[30] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[30] AND NOT bAlarm_Active[30] AND bCmd_AlarmAck THEN
    bAlarm_Latched[30] := FALSE;
    rAlarm_UnackTimer_s[30] := 0.0;
ELSIF bAlarm_Latched[30] THEN
    rAlarm_UnackTimer_s[30] := rAlarm_UnackTimer_s[30] + rDt_s;
    IF (rAlarm_UnackTimer_s[30] >= 600.0) AND (iAlarm_Priority[30] > 1) THEN
        iAlarm_Priority[30] := iAlarm_Priority[30] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[30] := 0.0;
    END_IF;
END_IF;

(* Alarm 31: SPC Capability Drift Cpk ECU < 1.33 [Cpk] *)
IF (rSPC_Cpk_ECU_A < 1.33) OR (rSPC_Cpk_ECU_B < 1.33) THEN
    bAlarm_Raw[31] := TRUE;
ELSIF (rSPC_Cpk_ECU_A >= 1.40) AND (rSPC_Cpk_ECU_B >= 1.40) THEN
    bAlarm_Raw[31] := FALSE;
END_IF;
IF bAlarm_Raw[31] THEN
    rAlarm_OffTimer_ms[31] := 0.0;
    rAlarm_OnTimer_ms[31] := MIN(rAlarm_OnTimer_ms[31] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[31] >= 1000.0 THEN
        bAlarm_Active[31] := TRUE;
        IF NOT bAlarm_Shelved[31] THEN
            bAlarm_Latched[31] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 31;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[31] := 0.0;
    rAlarm_OffTimer_ms[31] := MIN(rAlarm_OffTimer_ms[31] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[31] >= 2000.0 THEN
        bAlarm_Active[31] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[31] AND NOT bAlarm_Active[31] AND bCmd_AlarmAck THEN
    bAlarm_Latched[31] := FALSE;
    rAlarm_UnackTimer_s[31] := 0.0;
ELSIF bAlarm_Latched[31] THEN
    rAlarm_UnackTimer_s[31] := rAlarm_UnackTimer_s[31] + rDt_s;
    IF (rAlarm_UnackTimer_s[31] >= 600.0) AND (iAlarm_Priority[31] > 1) THEN
        iAlarm_Priority[31] := iAlarm_Priority[31] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[31] := 0.0;
    END_IF;
END_IF;

(* Alarm 32: MPC Horizon Slew-Rate Saturation Warning [flag] *)
IF rMPC_SlewLimitedFlag AND (iPackML_State = 6) THEN
    bAlarm_Raw[32] := TRUE;
ELSIF NOT rMPC_SlewLimitedFlag THEN
    bAlarm_Raw[32] := FALSE;
END_IF;
IF bAlarm_Raw[32] THEN
    rAlarm_OffTimer_ms[32] := 0.0;
    rAlarm_OnTimer_ms[32] := MIN(rAlarm_OnTimer_ms[32] + rScanTime_ms, 60000.0);
    IF rAlarm_OnTimer_ms[32] >= 2000.0 THEN
        bAlarm_Active[32] := TRUE;
        IF NOT bAlarm_Shelved[32] THEN
            bAlarm_Latched[32] := TRUE;
            IF iFirstOut_AlarmID = 0 THEN
                iFirstOut_AlarmID := 32;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rAlarm_OnTimer_ms[32] := 0.0;
    rAlarm_OffTimer_ms[32] := MIN(rAlarm_OffTimer_ms[32] + rScanTime_ms, 60000.0);
    IF rAlarm_OffTimer_ms[32] >= 1000.0 THEN
        bAlarm_Active[32] := FALSE;
    END_IF;
END_IF;
IF bAlarm_Latched[32] AND NOT bAlarm_Active[32] AND bCmd_AlarmAck THEN
    bAlarm_Latched[32] := FALSE;
    rAlarm_UnackTimer_s[32] := 0.0;
ELSIF bAlarm_Latched[32] THEN
    rAlarm_UnackTimer_s[32] := rAlarm_UnackTimer_s[32] + rDt_s;
    IF (rAlarm_UnackTimer_s[32] >= 600.0) AND (iAlarm_Priority[32] > 1) THEN
        iAlarm_Priority[32] := iAlarm_Priority[32] - 1; (* Escalate unacknowledged alarm *)
        rAlarm_UnackTimer_s[32] := 0.0;
    END_IF;
END_IF;

(* Clear First-Out ID when all alarms are cleared & acknowledged *)
iActiveCriticalAlarms := BOOL_TO_INT(bAlarm_Active[1]) + BOOL_TO_INT(bAlarm_Active[2])
    + BOOL_TO_INT(bAlarm_Active[3]) + BOOL_TO_INT(bAlarm_Active[4])
    + BOOL_TO_INT(bAlarm_Active[5]) + BOOL_TO_INT(bAlarm_Active[6])
    + BOOL_TO_INT(bAlarm_Active[7]) + BOOL_TO_INT(bAlarm_Active[8]);

IF bCmd_AlarmAck AND (iActiveCriticalAlarms = 0) AND NOT bAlarm_Latched[1]
   AND NOT bAlarm_Latched[2] AND NOT bAlarm_Latched[8] THEN
    iFirstOut_AlarmID := 0;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e     *)
(*          DUAL-CHANNEL INTERLOCKS, LOCK PAWLS & ZERO-ENERGY LOCKOUT         *)
(* ============================================================================ *)

(* --- 6.1 Dual-Channel E-Stop Cross-Channel Discrepancy Check (<= 50 ms) --- *)
IF bEStop_ChA_NC <> bEStop_ChB_NC THEN
    rSIF_EStopDiscrep_ms := MIN(rSIF_EStopDiscrep_ms + rScanTime_ms, 5000.0);
    IF rSIF_EStopDiscrep_ms >= 50.0 THEN
        bSIF_EStop_Fault := TRUE;
    END_IF;
ELSE
    rSIF_EStopDiscrep_ms := 0.0;
END_IF;
IF bSafetyReset_Pushbutton AND bEStop_ChA_NC AND bEStop_ChB_NC THEN
    bSIF_EStop_Fault := FALSE;
END_IF;
bSIF_EStop_OK := bEStop_ChA_NC AND bEStop_ChB_NC AND NOT bSIF_EStop_Fault;

(* --- 6.2 Front & Rear Safety Light Curtains (OSSD1/OSSD2 <= 30 ms) --- *)
IF bLightCurtain_Front_OSSD1 <> bLightCurtain_Front_OSSD2 THEN
    rSIF_CurtainFrontDiscrep_ms := MIN(rSIF_CurtainFrontDiscrep_ms + rScanTime_ms, 5000.0);
ELSE
    rSIF_CurtainFrontDiscrep_ms := 0.0;
END_IF;
IF bLightCurtain_Rear_OSSD1 <> bLightCurtain_Rear_OSSD2 THEN
    rSIF_CurtainRearDiscrep_ms := MIN(rSIF_CurtainRearDiscrep_ms + rScanTime_ms, 5000.0);
ELSE
    rSIF_CurtainRearDiscrep_ms := 0.0;
END_IF;
IF (rSIF_CurtainFrontDiscrep_ms >= 30.0) OR (rSIF_CurtainRearDiscrep_ms >= 30.0) THEN
    bSIF_Curtain_Fault := TRUE;
END_IF;
IF bSafetyReset_Pushbutton AND bLightCurtain_Front_OSSD1 AND bLightCurtain_Front_OSSD2
   AND bLightCurtain_Rear_OSSD1 AND bLightCurtain_Rear_OSSD2 THEN
    bSIF_Curtain_Fault := FALSE;
END_IF;
bSIF_CurtainFront_OK := bLightCurtain_Front_OSSD1 AND bLightCurtain_Front_OSSD2 AND NOT bSIF_Curtain_Fault;
bSIF_CurtainRear_OK  := bLightCurtain_Rear_OSSD1 AND bLightCurtain_Rear_OSSD2 AND NOT bSIF_Curtain_Fault;

(* --- 6.3 Mechanical Safety Ratchet Lock Pawls (Dual-Channel ChA/ChB) --- *)
bSIF_DomeIsOpen := (rDomePos_Left_mm >= 800.0) AND (rDomePos_Right_mm >= 800.0);
IF bSIF_DomeIsOpen AND (iPackML_State <> 6) THEN
    bCmd_SafetyLockPawl_Engage := TRUE;
ELSIF (iPackML_State = 6) AND (iCure_SubStep >= 3) AND (iCure_SubStep <= 13) THEN
    bCmd_SafetyLockPawl_Engage := FALSE;
ELSE
    bCmd_SafetyLockPawl_Engage := bSIF_DomeIsOpen;
END_IF;

IF bSafetyLockPawl_A_Ext_ChA <> bSafetyLockPawl_A_Ext_ChB THEN
    rSIF_PawlADiscrep_ms := MIN(rSIF_PawlADiscrep_ms + rScanTime_ms, 5000.0);
ELSE
    rSIF_PawlADiscrep_ms := 0.0;
END_IF;
IF bSafetyLockPawl_B_Ext_ChA <> bSafetyLockPawl_B_Ext_ChB THEN
    rSIF_PawlBDiscrep_ms := MIN(rSIF_PawlBDiscrep_ms + rScanTime_ms, 5000.0);
ELSE
    rSIF_PawlBDiscrep_ms := 0.0;
END_IF;
IF (rSIF_PawlADiscrep_ms >= 100.0) OR (rSIF_PawlBDiscrep_ms >= 100.0) THEN
    bSIF_Pawl_Fault := TRUE;
ELSIF bSafetyReset_Pushbutton THEN
    bSIF_Pawl_Fault := FALSE;
END_IF;
bSIF_PawlsVerified_OK := (NOT bSIF_DomeIsOpen) OR (bSafetyLockPawl_A_Ext_ChA AND bSafetyLockPawl_A_Ext_ChB AND bSafetyLockPawl_B_Ext_ChA AND bSafetyLockPawl_B_Ext_ChB);

(* --- 6.4 Zero-Energy Bladder Depressurization & Dome Unlock Interlock --- *)
(* CRITICAL HAZARD PREVENTION: Prevents explosive mold separation under 24 bar N2/Steam *)
bSIF_ZeroEnergyOK := (rVoted_BladderPressA_bar <= 0.15) AND (rVoted_BladderPressB_bar <= 0.15)
    AND (NOT bTMR_Fault_BladPressA) AND (NOT bTMR_Fault_BladPressB);
bSIF_SafeToOpenDome := bSIF_ZeroEnergyOK AND (rVoted_ClampForce_kN <= 50.0) AND bSIF_EStop_OK;

(* --- 6.5 12,800 kN Over-Tonnage Relief & Contactor EDM Verification --- *)
IF rVoted_ClampForce_kN >= 12800.0 THEN
    bSIF_OverTonnageTrip := TRUE;
ELSIF bSafetyReset_Pushbutton AND (rVoted_ClampForce_kN <= 11500.0) THEN
    bSIF_OverTonnageTrip := FALSE;
END_IF;
bSIF_EDM_Fault := NOT bZeroEnergy_EDM_Feedback;

(* --- 6.6 Aggregate Cat 4 PL e Safety Relay Healthy & Hard Output Overrides --- *)
bSIF_SafetyHealthy := bSIF_EStop_OK AND bSIF_CurtainFront_OK AND bSIF_CurtainRear_OK
    AND bSafetyGate_SideFence_Closed AND (NOT bSIF_Pawl_Fault)
    AND (NOT bSIF_EDM_Fault) AND (NOT bSIF_OverTonnageTrip);

IF NOT bSIF_SafetyHealthy THEN
    (* Safe Torque Off / Safe Stop 1: De-energize all hydraulic, steam & N2 valves *)
    bCmd_SteamN2_SafetyShutoff := FALSE;
    rCmd_MainClampValve_pct := 0.0;
    rCmd_DomeLiftValve_pct := 0.0;
    rCmd_HydPumpVFD_Hz := 0.0;
    rCmd_BayonetLockValve_pct := 0.0;
    rCmd_SegMoldA_CloseValve_pct := 0.0;
    rCmd_SegMoldB_CloseValve_pct := 0.0;
    rCmd_ShapeSteamValveA_pct := 0.0; rCmd_ShapeSteamValveB_pct := 0.0;
    rCmd_CureSteamValveA_pct := 0.0;  rCmd_CureSteamValveB_pct := 0.0;
    rCmd_N2CureValveA_pct := 0.0;     rCmd_N2CureValveB_pct := 0.0;
    rCmd_ExhaustValveA_pct := 100.0;  rCmd_ExhaustValveB_pct := 100.0;
ELSE
    bCmd_SteamN2_SafetyShutoff := TRUE;
END_IF;

IF NOT bSIF_SafeToOpenDome THEN
    (* Hard Interlock: Inhibit bayonet unlock or dome upward motion while pressurized *)
    IF rCmd_BayonetLockValve_pct < 0.0 THEN rCmd_BayonetLockValve_pct := 0.0; END_IF;
    IF rCmd_DomeLiftValve_pct > 0.0 THEN rCmd_DomeLiftValve_pct := 0.0; END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & 50-TIRE ROLLING SPC Cpk   *)
(* ============================================================================ *)

(* --- 7.1 Rolling 50-Tire Circular Buffer & Cpk Update on Cycle Completion --- *)
bSPC_UpdateEdge := bCycleCompleteLatched AND NOT bSPC_UpdateTrigger_Prev;
bSPC_UpdateTrigger_Prev := bCycleCompleteLatched;

IF bSPC_UpdateEdge THEN
    iSPC_SampleCount := MIN(iSPC_SampleCount + 1, 50);
    (* SPC KPI: Cavity A Equivalent Cure Units [ECU] (Rolling 50-Tire Window) *)
    FOR i := 50 TO 2 BY -1 DO
        rSPC_Buf_ECU_A[i] := rSPC_Buf_ECU_A[i - 1];
    END_FOR;
    rSPC_Buf_ECU_A[1] := rObs_CureECU_A;
    rSPC_Sum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Sum := rSPC_Sum + rSPC_Buf_ECU_A[i];
    END_FOR;
    rSPC_Mean_ECU_A := rSPC_Sum / 50.0;
    rSPC_VarSum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Diff := rSPC_Buf_ECU_A[i] - rSPC_Mean_ECU_A;
        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Std_ECU_A := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);
    rSPC_CpkUpper := ((rRecipe_TargetECU + 4.5) - rSPC_Mean_ECU_A) / (3.0 * rSPC_Std_ECU_A);
    rSPC_CpkLower := (rSPC_Mean_ECU_A - (rRecipe_TargetECU - 1.5)) / (3.0 * rSPC_Std_ECU_A);
    rSPC_Cpk_ECU_A := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);

    (* SPC KPI: Cavity B Equivalent Cure Units [ECU] (Rolling 50-Tire Window) *)
    FOR i := 50 TO 2 BY -1 DO
        rSPC_Buf_ECU_B[i] := rSPC_Buf_ECU_B[i - 1];
    END_FOR;
    rSPC_Buf_ECU_B[1] := rObs_CureECU_B;
    rSPC_Sum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Sum := rSPC_Sum + rSPC_Buf_ECU_B[i];
    END_FOR;
    rSPC_Mean_ECU_B := rSPC_Sum / 50.0;
    rSPC_VarSum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Diff := rSPC_Buf_ECU_B[i] - rSPC_Mean_ECU_B;
        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Std_ECU_B := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);
    rSPC_CpkUpper := ((rRecipe_TargetECU + 4.5) - rSPC_Mean_ECU_B) / (3.0 * rSPC_Std_ECU_B);
    rSPC_CpkLower := (rSPC_Mean_ECU_B - (rRecipe_TargetECU - 1.5)) / (3.0 * rSPC_Std_ECU_B);
    rSPC_Cpk_ECU_B := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);

    (* SPC KPI: Peak Hydraulic Dome Clamping Force [kN] (Rolling 50-Tire Window) *)
    FOR i := 50 TO 2 BY -1 DO
        rSPC_Buf_Clamp_kN[i] := rSPC_Buf_Clamp_kN[i - 1];
    END_FOR;
    rSPC_Buf_Clamp_kN[1] := rPeakClampThisCycle_kN;
    rSPC_Sum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Sum := rSPC_Sum + rSPC_Buf_Clamp_kN[i];
    END_FOR;
    rSPC_Mean_Clamp_kN := rSPC_Sum / 50.0;
    rSPC_VarSum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Diff := rSPC_Buf_Clamp_kN[i] - rSPC_Mean_Clamp_kN;
        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Std_Clamp_kN := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);
    rSPC_CpkUpper := ((rRecipe_TargetClampForce_kN + 450.0) - rSPC_Mean_Clamp_kN) / (3.0 * rSPC_Std_Clamp_kN);
    rSPC_CpkLower := (rSPC_Mean_Clamp_kN - (rRecipe_TargetClampForce_kN - 450.0)) / (3.0 * rSPC_Std_Clamp_kN);
    rSPC_Cpk_ClampForce := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);

    (* SPC KPI: Mean Nitrogen Cure Pressure [bar] (Rolling 50-Tire Window) *)
    FOR i := 50 TO 2 BY -1 DO
        rSPC_Buf_N2Press_bar[i] := rSPC_Buf_N2Press_bar[i - 1];
    END_FOR;
    rSPC_Buf_N2Press_bar[1] := rN2MeanPressCycle_bar;
    rSPC_Sum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Sum := rSPC_Sum + rSPC_Buf_N2Press_bar[i];
    END_FOR;
    rSPC_Mean_N2_bar := rSPC_Sum / 50.0;
    rSPC_VarSum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Diff := rSPC_Buf_N2Press_bar[i] - rSPC_Mean_N2_bar;
        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Std_N2_bar := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);
    rSPC_CpkUpper := ((rRecipe_N2CurePress_bar + 0.65) - rSPC_Mean_N2_bar) / (3.0 * rSPC_Std_N2_bar);
    rSPC_CpkLower := (rSPC_Mean_N2_bar - (rRecipe_N2CurePress_bar - 0.65)) / (3.0 * rSPC_Std_N2_bar);
    rSPC_Cpk_N2Press := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);

    (* SPC KPI: Total Vulcanization Cycle Time [s] (Rolling 50-Tire Window) *)
    FOR i := 50 TO 2 BY -1 DO
        rSPC_Buf_CycleTime_s[i] := rSPC_Buf_CycleTime_s[i - 1];
    END_FOR;
    rSPC_Buf_CycleTime_s[1] := rActiveCycleTime_s;
    rSPC_Sum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Sum := rSPC_Sum + rSPC_Buf_CycleTime_s[i];
    END_FOR;
    rSPC_Mean_Cycle_s := rSPC_Sum / 50.0;
    rSPC_VarSum := 0.0;
    FOR i := 1 TO 50 DO
        rSPC_Diff := rSPC_Buf_CycleTime_s[i] - rSPC_Mean_Cycle_s;
        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Std_Cycle_s := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);
    rSPC_CpkUpper := (680.0 - rSPC_Mean_Cycle_s) / (3.0 * rSPC_Std_Cycle_s);
    rSPC_CpkLower := (rSPC_Mean_Cycle_s - 610.0) / (3.0 * rSPC_Std_Cycle_s);
    rSPC_Cpk_CycleTime := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);

    (* --- 7.1B Western Electric / Nelson SPC Out-of-Control Trend Rules (Cavity A ECU) --- *)
    bSPC_NelsonRule1_3Sigma := ABS(rSPC_Buf_ECU_A[1] - rSPC_Mean_ECU_A) > (3.0 * rSPC_Std_ECU_A);
    iSPC_RunAboveCnt := 0; iSPC_RunBelowCnt := 0;
    FOR i := 1 TO 9 DO
        IF rSPC_Buf_ECU_A[i] > rSPC_Mean_ECU_A THEN
            iSPC_RunAboveCnt := iSPC_RunAboveCnt + 1;
        ELSIF rSPC_Buf_ECU_A[i] < rSPC_Mean_ECU_A THEN
            iSPC_RunBelowCnt := iSPC_RunBelowCnt + 1;
        END_IF;
    END_FOR;
    bSPC_NelsonRule2_9PtRun := (iSPC_RunAboveCnt >= 9) OR (iSPC_RunBelowCnt >= 9);
    iSPC_TrendUpCnt := 0; iSPC_TrendDnCnt := 0;
    FOR i := 1 TO 5 DO
        IF rSPC_Buf_ECU_A[i] > rSPC_Buf_ECU_A[i + 1] THEN
            iSPC_TrendUpCnt := iSPC_TrendUpCnt + 1;
        ELSIF rSPC_Buf_ECU_A[i] < rSPC_Buf_ECU_A[i + 1] THEN
            iSPC_TrendDnCnt := iSPC_TrendDnCnt + 1;
        END_IF;
    END_FOR;
    bSPC_NelsonRule3_6PtTrend := (iSPC_TrendUpCnt >= 5) OR (iSPC_TrendDnCnt >= 5);
END_IF;

(* --- 7.2 Pack 32-Bit Telemetry Register 0 (PackML, TMR, MPC, Mode Bits) --- *)
dwTelemetry_Status0 := 0;
dwTelemetry_Status0 := dwTelemetry_Status0 OR INT_TO_DWORD(LIMIT(0, iPackML_State, 31));
dwTelemetry_Status0 := dwTelemetry_Status0 OR SHL(INT_TO_DWORD(LIMIT(0, iCure_SubStep, 31)), 5);
IF bEnableController        THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00000400; END_IF;
IF bCmd_AutoMPC_Enable      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00000800; END_IF;
IF rMPC_SlewLimitedFlag     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00001000; END_IF;
IF bSimulationMode          THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00002000; END_IF;
IF bCmd_SingleCavityMode_A  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00004000; END_IF;
IF bCmd_SingleCavityMode_B  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00008000; END_IF;
IF iTMR_Mode_Clamp = 3      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00010000; END_IF;
IF iTMR_Mode_HydPress = 3   THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00020000; END_IF;
IF iTMR_Mode_BladPressA = 3 THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00040000; END_IF;
IF iTMR_Mode_BladTempA = 3  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00080000; END_IF;
IF iTMR_Mode_BladPressB = 3 THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00100000; END_IF;
IF iTMR_Mode_BladTempB = 3  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00200000; END_IF;
IF bTMR_Fault_Clamp         THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00400000; END_IF;
IF bTMR_Fault_HydPress      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00800000; END_IF;
IF bTMR_Fault_BladPressA    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#01000000; END_IF;
IF bTMR_Fault_BladTempA     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#02000000; END_IF;
IF bTMR_Fault_BladPressB    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#04000000; END_IF;
IF bTMR_Fault_BladTempB     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#08000000; END_IF;
IF bMoldClosed_Verified     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#10000000; END_IF;
IF bCycleCompleteLatched    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#20000000; END_IF;
IF bTireQualityPass_A       THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#40000000; END_IF;
IF bTireQualityPass_B       THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#80000000; END_IF;

(* --- 7.3 Pack 32-Bit Telemetry Register 1 (Valves, Interlocks, Cure State) --- *)
dwTelemetry_Status1 := 0;
IF rCmd_ShapeSteamValveA_pct > 1.0 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000001; END_IF;
IF rCmd_ShapeSteamValveB_pct > 1.0 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000002; END_IF;
IF rCmd_CureSteamValveA_pct > 1.0  THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000004; END_IF;
IF rCmd_CureSteamValveB_pct > 1.0  THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000008; END_IF;
IF rCmd_N2CureValveA_pct > 1.0     THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000010; END_IF;
IF rCmd_N2CureValveB_pct > 1.0     THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000020; END_IF;
IF rCmd_ExhaustValveA_pct > 1.0    THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000040; END_IF;
IF rCmd_ExhaustValveB_pct > 1.0    THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000080; END_IF;
IF bCmd_VacuumValveA               THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000100; END_IF;
IF bCmd_VacuumValveB               THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000200; END_IF;
IF bCmd_N2RecoverySolenoidA        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000400; END_IF;
IF bCmd_N2RecoverySolenoidB        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000800; END_IF;
IF bBayonetLock_Engaged_LS         THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00001000; END_IF;
IF bBayonetLock_Released_LS        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00002000; END_IF;
IF bGreenTireLoaded_A              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00004000; END_IF;
IF bGreenTireLoaded_B              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00008000; END_IF;
IF bCureComplete_A                 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00010000; END_IF;
IF bCureComplete_B                 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00020000; END_IF;
IF bLoaderArm_Clear                THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00040000; END_IF;
IF bUnloaderArm_Clear              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00080000; END_IF;
IF bPCI_ReadyToReceive_A           THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00100000; END_IF;
IF bPCI_ReadyToReceive_B           THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00200000; END_IF;

(* --- 7.4 Pack 32-Bit ISA-18.2 Alarm Word 0 (Alarms 1..32) --- *)
dwTelemetry_Alarm0 := 0;
FOR i := 1 TO 32 DO
    IF bAlarm_Active[i] THEN
        dwTelemetry_Alarm0 := dwTelemetry_Alarm0 OR SHL(DWORD#1, i - 1);
    END_IF;
END_FOR;

(* --- 7.5 Pack 32-Bit Cat 4 PL e Safety SIF Diagnostic Word --- *)
dwTelemetry_SafetySIF := 0;
IF bSIF_SafetyHealthy           THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000001; END_IF;
IF bSIF_SafeToOpenDome          THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000002; END_IF;
IF bSIF_ZeroEnergyOK            THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000004; END_IF;
IF bSIF_EStop_OK                THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000008; END_IF;
IF bSIF_CurtainFront_OK         THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000010; END_IF;
IF bSIF_CurtainRear_OK          THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000020; END_IF;
IF bSIF_PawlsVerified_OK        THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000040; END_IF;
IF bCmd_SafetyLockPawl_Engage   THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000080; END_IF;
IF bCmd_SteamN2_SafetyShutoff   THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000100; END_IF;
IF bSIF_EStop_Fault             THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000200; END_IF;
IF bSIF_Curtain_Fault           THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000400; END_IF;
IF bSIF_Pawl_Fault              THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000800; END_IF;
IF bSIF_EDM_Fault               THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00001000; END_IF;
IF bSIF_OverTonnageTrip         THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00002000; END_IF;
IF bSafetyGate_SideFence_Closed THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00004000; END_IF;

END_FUNCTION_BLOCK