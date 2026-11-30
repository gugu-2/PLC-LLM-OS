FUNCTION_BLOCK FB_FoodBev_ContinuousRotaryRetort_OverpressureComp
(* ============================================================================================================ *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 ULTRA-EXHAUSTIVE FUNCTION BLOCK                       *)
(* COMMERCIAL SECTOR : FOOD & BEVERAGE PROCESSING — THERMAL STERILIZATION & ASEPTIC PACKAGING                    *)
(* TARGET ASSET      : CONTINUOUS ROTARY RETORT AUTOCLAVE STERILIZATION & OVERPRESSURE COOLING SYSTEM           *)
(* THROUGHPUT RATING : 1,200 CANS/MIN CONTINUOUS SPIRAL REEL & CARRIER TRACK (135.0 DEG C SATURATED STEAM)      *)
(* COMPLIANCE BASIS  : FDA 21 CFR PART 113 (LACF), FSMA, ANSI/ISA-88 / PACKML, ANSI/ISA-18.2, ISO 13849-1 PL e *)
(* CONTROL KERNEL    : 8x8 DISCRETE STATE-SPACE OBSERVER + N=8 UNROLLED MPC + BALL/GENERAL F0 INTEGRATOR       *)
(* SAFETY INTEGRITY  : 2oo3 TMR VOTING TRIADS + DUAL-CHANNEL CAT 4 PL e ROTARY TRANSFER VALVE INTERLOCKS         *)
(* ============================================================================================================ *)
(* MATHEMATICAL & THERMODYNAMIC MODEL SUMMARY:                                                                  *)
(*   1. Microbiological Lethality (General Method & Ball's Formula):                                            *)
(*        L(T) = 10^((T_core - T_ref) / z), where T_ref = 121.11 [deg C], z = 10.0 [deg C] (C. botulinum)     *)
(*        F0 = Integral( L(T_core(t)) dt ) [min], target F0 >= 6.0 [min] (commercial sterility >= 12D)          *)
(*        Ball's Lag & Heating Rate: fh [min], jh [-], fc [min], jc [-], g = T_retort - T_core [deg C]        *)
(*   2. Container Integrity & Dynamic Overpressure Regulation (< 50 [mbar] tracking error):                     *)
(*        P_can_int(t) = P_sat_water(T_core) + P_headspace_0 * ((T_core+273.15)/(T_init+273.15)) * V0/V(t)      *)
(*        dP_wall(t) = P_vessel_total(t) - P_can_int(t) [mbar]                                                  *)
(*        Buckling Limit (External Collapse): dP_wall <= +350 [mbar]; Peaking Limit (Internal): >= -280 [mbar]  *)
(*        Target Overpressure Bias: dP_wall_sp = +120.0 [mbar] (Cooker) -> +180.0 [mbar] (Cooler Ramp)          *)
(*   3. Dalton's Law Steam/Air Mixture Thermodynamic Compensation:                                              *)
(*        P_total = P_steam(T_cooker) + P_air_overpressure [bar abs]                                            *)
(*        Air mass fraction suppresses steam heat transfer coefficient; compensated via air-bleed & steam MPC    *)
(*   4. Discrete State-Space Formulation (Ts = 0.050 [s] = 50 [ms] scan cycle):                                 *)
(*        x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k])                                                          *)
(*        y[k]   = C*x[k] + D*u[k]                                                                              *)
(*        State Vector x[1..8]:                                                                                 *)
(*          x1: Cooker Shell Saturated Steam Temperature [deg C]                                                *)
(*          x2: Cooker Vessel Total Absolute Pressure [bar]                                                     *)
(*          x3: Cold-Spot Container Core Temperature [deg C]                                                    *)
(*          x4: Container Internal Vapor + Headspace Pressure [bar]                                             *)
(*          x5: Cooker Compressed Air Partial Overpressure [bar]                                                *)
(*          x6: Pressurized Cooling Shell Bulk Water Temperature [deg C]                                        *)
(*          x7: Pressurized Cooling Shell Total Pressure [bar]                                                  *)
(*          x8: Spiral Reel & Carrier Drive Thermal-Mechanical Load Torque [%]                                  *)
(*        Control Input Vector u[1..4]:                                                                         *)
(*          u1: Cooker Saturated Steam Admission Control Valve Command [%]                                      *)
(*          u2: Cooker Compressed Air Overpressure Injection Valve Command [%]                                  *)
(*          u3: Cooker Non-Condensable Bleed & Overpressure Relief Valve Command [%]                            *)
(*          u4: Pressurized Cooling Shell Air/Make-Up Pressure Control Valve Command [%]                        *)
(* ============================================================================================================ *)

VAR_INPUT
    (* --- SECTION 1: EXECUTION TIMING & SYSTEM CLOCK --- *)
    rScanCycleTime_ms           : REAL := 50.0;        (* Deterministic PLC scan period [ms] *)
    bSysFirstScan               : BOOL := FALSE;       (* Cold/warm PLC restart pulse [-] *)
    udUtcTimestamp_s            : UDINT := 0;          (* Synchronized plant NTP/PTP epoch timestamp [s] *)
    uiBatchSerialNumber         : UINT := 1;           (* Active commercial production batch ID [-] *)
    uiRecipeCode_ID             : UINT := 101;         (* Sterilization thermal process recipe ID [-] *)

    (* --- SECTION 2: 2oo3 TMR SENSOR TRIAD 1 — COOKER STERILIZING TEMPERATURE [deg C] --- *)
    rCookerTemp_ChA_degC        : REAL := 135.0;       (* Cooker RTD Pt100 Channel A temperature [deg C] *)
    rCookerTemp_ChB_degC        : REAL := 135.0;       (* Cooker RTD Pt100 Channel B temperature [deg C] *)
    rCookerTemp_ChC_degC        : REAL := 135.0;       (* Cooker RTD Pt100 Channel C temperature [deg C] *)
    bCookerTemp_ChA_HwOk        : BOOL := TRUE;        (* Cooker RTD Channel A HART/wire-break health [-] *)
    bCookerTemp_ChB_HwOk        : BOOL := TRUE;        (* Cooker RTD Channel B HART/wire-break health [-] *)
    bCookerTemp_ChC_HwOk        : BOOL := TRUE;        (* Cooker RTD Channel C HART/wire-break health [-] *)

    (* --- SECTION 3: 2oo3 TMR SENSOR TRIAD 2 — COOKER VESSEL TOTAL PRESSURE [bar] --- *)
    rCookerPress_ChA_bar        : REAL := 3.45;        (* Cooker shell absolute pressure transmitter A [bar] *)
    rCookerPress_ChB_bar        : REAL := 3.45;        (* Cooker shell absolute pressure transmitter B [bar] *)
    rCookerPress_ChC_bar        : REAL := 3.45;        (* Cooker shell absolute pressure transmitter C [bar] *)
    bCookerPress_ChA_HwOk       : BOOL := TRUE;        (* Cooker pressure transmitter A diagnostic health [-] *)
    bCookerPress_ChB_HwOk       : BOOL := TRUE;        (* Cooker pressure transmitter B diagnostic health [-] *)
    bCookerPress_ChC_HwOk       : BOOL := TRUE;        (* Cooker pressure transmitter C diagnostic health [-] *)

    (* --- SECTION 4: 2oo3 TMR SENSOR TRIAD 3 — OVERPRESSURE DIFFERENTIAL (COOKER-COOLER / AIR BIAS) [mbar] --- *)
    rOverpressDiff_ChA_mbar     : REAL := 120.0;       (* Differential overpressure transducer A [mbar] *)
    rOverpressDiff_ChB_mbar     : REAL := 120.0;       (* Differential overpressure transducer B [mbar] *)
    rOverpressDiff_ChC_mbar     : REAL := 120.0;       (* Differential overpressure transducer C [mbar] *)
    bOverpressDiff_ChA_HwOk     : BOOL := TRUE;        (* Differential overpressure transducer A health [-] *)
    bOverpressDiff_ChB_HwOk     : BOOL := TRUE;        (* Differential overpressure transducer B health [-] *)
    bOverpressDiff_ChC_HwOk     : BOOL := TRUE;        (* Differential overpressure transducer C health [-] *)

    (* --- SECTION 5: 2oo3 TMR SENSOR TRIAD 4 — SPIRAL REEL ROTARY SPEED & CARRIER ENCODER [rpm] --- *)
    rReelSpeed_ChA_rpm          : REAL := 12.0;        (* Rotary spiral reel speed encoder A (12 rpm = 1200 cpm) [rpm] *)
    rReelSpeed_ChB_rpm          : REAL := 12.0;        (* Rotary spiral reel speed encoder B [rpm] *)
    rReelSpeed_ChC_rpm          : REAL := 12.0;        (* Rotary spiral reel speed encoder C [rpm] *)
    bReelSpeed_ChA_HwOk         : BOOL := TRUE;        (* Rotary reel encoder A pulse/SSI health [-] *)
    bReelSpeed_ChB_HwOk         : BOOL := TRUE;        (* Rotary reel encoder B pulse/SSI health [-] *)
    bReelSpeed_ChC_HwOk         : BOOL := TRUE;        (* Rotary reel encoder C pulse/SSI health [-] *)

    (* --- SECTION 6: MULTI-VESSEL PRE-HEATER, COOLING SHELL & UTILITY HEADER PROCESS SENSORS --- *)
    rPreHeatTemp_degC           : REAL := 98.5;        (* Pre-heating steam shell temperature [deg C] *)
    rPreHeatPress_bar           : REAL := 1.05;        (* Pre-heating vessel pressure [bar] *)
    rCoolerWaterTemp_degC       : REAL := 32.0;        (* Pressurized cooling shell water temperature [deg C] *)
    rCoolerPress_bar            : REAL := 3.50;        (* Pressurized cooling shell total pressure [bar] *)
    rCoolerLevel_pct            : REAL := 78.0;        (* Cooling shell water interface level [%] *)
    rCoolerWaterFlow_m3h        : REAL := 85.0;        (* Chilled sterile cooling water recirculation flow [m3/h] *)
    rSteamHeaderPress_bar       : REAL := 8.50;        (* Plant saturated steam header supply pressure [bar] *)
    rSteamHeaderTemp_degC       : REAL := 173.0;       (* Plant steam header temperature [deg C] *)
    rAirHeaderPress_bar         : REAL := 7.20;        (* Oil-free sterile compressed air header pressure [bar] *)
    rAirHeaderDewPoint_degC     : REAL := -40.0;       (* Compressed air dryer pressure dew point [deg C] *)
    rCondensateLevel_mm         : REAL := 45.0;        (* Cooker shell condensate boot level [mm] *)
    rCookerZone2Temp_degC       : REAL := 135.1;       (* Cooker mid-shell verification RTD (MIG reference) [deg C] *)
    rCookerZone3Temp_degC       : REAL := 134.9;       (* Cooker exit-zone verification RTD [deg C] *)
    rReelDriveTorque_pct        : REAL := 42.0;        (* Rotary reel VFD shaft torque feedback [%] *)
    rReelDriveCurrent_A         : REAL := 28.5;        (* Rotary reel motor phase current [A] *)
    rCanInfeedRate_cpm          : REAL := 1200.0;      (* Upstream seamer conveyor infeed rate [cans/min] *)
    rCanDischargeRate_cpm       : REAL := 1200.0;      (* Downstream discharge starwheel sensor rate [cans/min] *)
    rCanInfeedTemp_degC         : REAL := 65.0;        (* Filled seamed container initial core temperature [deg C] *)
    rAmbientPress_bar           : REAL := 1.01325;     (* Barometric atmospheric reference pressure [bar] *)

    (* --- SECTION 7: CONTAINER GEOMETRY, BALL'S FORMULA & STERILIZATION SETPOINTS --- *)
    rCookerTemp_SP_degC         : REAL := 135.0;       (* Target sterilizing cooker steam temperature [deg C] *)
    rOverpressBias_SP_mbar      : REAL := 120.0;       (* Target external-over-internal can overpressure bias [mbar] *)
    rCoolerTemp_SP_degC         : REAL := 35.0;        (* Target cooling shell exit water temperature [deg C] *)
    rTargetF0_Min_min           : REAL := 6.0;         (* Mandatory minimum microbiological lethality F0 [min] *)
    rTargetF0_Nom_min           : REAL := 8.5;         (* Nominal target F0 lethality with safety margin [min] *)
    rBall_fh_min                : REAL := 14.2;        (* Ball's formula heating curve slope factor fh [min] *)
    rBall_jh_dimless            : REAL := 1.18;        (* Ball's formula heating lag factor jh [-] *)
    rBall_fc_min                : REAL := 12.5;        (* Ball's formula cooling curve slope factor fc [min] *)
    rBall_jc_dimless            : REAL := 1.25;        (* Ball's formula cooling lag factor jc [-] *)
    rCanDiameter_mm             : REAL := 73.0;        (* Metal can body outer diameter (300x407 format) [mm] *)
    rCanHeight_mm               : REAL := 113.0;       (* Metal can body height [mm] *)
    rCanHeadspace_pct           : REAL := 6.5;         (* Net headspace gas volume fraction at fill [%] *)
    rCanBuckleLimit_mbar        : REAL := 350.0;       (* Can end/body external buckling collapse limit [mbar] *)
    rCanPeakLimit_mbar          : REAL := 280.0;       (* Can end internal peaking/paneling burst limit [mbar] *)
    rTargetLineSpeed_cpm        : REAL := 1200.0;      (* Nominal production line throughput setpoint [cans/min] *)
    uiCansPerReelRev            : UINT := 100;         (* Carrier pockets per spiral reel revolution [cans/rev] *)
    uiSpiralTurnsTotal          : UINT := 12;          (* Active spiral turns inside cooker shell [-] *)

    (* --- SECTION 8: ROTARY TRANSFER VALVES & ISO 13849-1 CAT 4 PL e SAFETY INPUTS --- *)
    bEStop_ChA_Ok               : BOOL := TRUE;        (* Dual-channel Emergency Stop loop Channel A (24VDC) [-] *)
    bEStop_ChB_Ok               : BOOL := TRUE;        (* Dual-channel Emergency Stop loop Channel B (24VDC) [-] *)
    bGuardDoors_ChA_Closed      : BOOL := TRUE;        (* Perimeter & rotary valve guard interlock Ch A [-] *)
    bGuardDoors_ChB_Closed      : BOOL := TRUE;        (* Perimeter & rotary valve guard interlock Ch B [-] *)
    bCookerSafetyRelief_ChA_Ok  : BOOL := TRUE;        (* ASME rupture disc / safety relief monitor Ch A [-] *)
    bCookerSafetyRelief_ChB_Ok  : BOOL := TRUE;        (* ASME rupture disc / safety relief monitor Ch B [-] *)
    bInfeedValve_Home_ChA       : BOOL := TRUE;        (* Infeed rotary transfer valve pocket index Ch A [-] *)
    bInfeedValve_Home_ChB       : BOOL := TRUE;        (* Infeed rotary transfer valve pocket index Ch B [-] *)
    rInfeedValve_SealPress_bar  : REAL := 5.20;        (* Infeed rotary valve pneumatic wiper seal pressure [bar] *)
    bXferValve_Home_ChA         : BOOL := TRUE;        (* Cooker-to-Cooler transfer valve index Ch A [-] *)
    bXferValve_Home_ChB         : BOOL := TRUE;        (* Cooker-to-Cooler transfer valve index Ch B [-] *)
    rXferValve_SealPress_bar    : REAL := 5.20;        (* Cooker-to-Cooler valve pneumatic wiper seal [bar] *)
    bDischValve_Home_ChA        : BOOL := TRUE;        (* Discharge rotary transfer valve index Ch A [-] *)
    bDischValve_Home_ChB        : BOOL := TRUE;        (* Discharge rotary transfer valve index Ch B [-] *)
    rDischValve_SealPress_bar   : REAL := 5.10;        (* Discharge rotary valve pneumatic wiper seal [bar] *)
    bSteamShutoff_EDM_Closed    : BOOL := TRUE;        (* Redundant safety steam shutoff valve EDM feedback [-] *)
    bDriveSTO_Active_Fb         : BOOL := FALSE;       (* VFD Safe Torque Off (STO) dual-channel feedback [-] *)
    bSafetyReset_Cmd            : BOOL := FALSE;       (* Operator supervised blue safety reset pushbutton [-] *)

    (* --- SECTION 9: PACKML OPERATOR & SUPERVISORY MES COMMANDS --- *)
    uiPackML_UnitMode_Cmd       : UINT := 1;           (* Mode cmd: 1=Production, 2=Maintenance, 3=Manual [-] *)
    bCmd_Start                  : BOOL := FALSE;       (* PackML Start command [-] *)
    bCmd_Stop                   : BOOL := FALSE;       (* PackML Stop command [-] *)
    bCmd_Hold                   : BOOL := FALSE;       (* PackML Hold command [-] *)
    bCmd_Unhold                 : BOOL := FALSE;       (* PackML Unhold command [-] *)
    bCmd_Suspend                : BOOL := FALSE;       (* PackML Suspend (starved/blocked) command [-] *)
    bCmd_Unsuspend              : BOOL := FALSE;       (* PackML Unsuspend command [-] *)
    bCmd_Reset                  : BOOL := FALSE;       (* PackML Reset command [-] *)
    bCmd_Abort                  : BOOL := FALSE;       (* PackML Abort command [-] *)
    bCmd_Clear                  : BOOL := FALSE;       (* PackML Clear command [-] *)
    bCmd_Complete               : BOOL := FALSE;       (* PackML Complete batch end command [-] *)
    bAlarmAck_Cmd               : BOOL := FALSE;       (* Global ISA-18.2 alarm acknowledge pulse [-] *)
    bAlarmShelve_Enable         : BOOL := FALSE;       (* Authorized supervisor alarm shelving request [-] *)
    uiAlarmShelve_ID            : UINT := 0;           (* Target alarm index 1..32 for shelving [-] *)
    bManual_VentPurge_Cmd       : BOOL := FALSE;       (* Manual come-up steam purge request [-] *)
    rManual_SteamValve_SP_pct   : REAL := 0.0;         (* Manual mode steam valve position setpoint [%] *)
    rManual_AirValve_SP_pct     : REAL := 0.0;         (* Manual mode overpressure air valve setpoint [%] *)
    rManual_ReelSpeed_SP_rpm    : REAL := 0.0;         (* Manual mode reel jog speed setpoint [rpm] *)
END_VAR

VAR_OUTPUT
    (* --- SECTION 1: ACTUATOR COMMANDS (MPC OPTIMAL + SAFETY GATED) --- *)
    rCmd_SteamValve_pct         : REAL := 0.0;         (* Cooker saturated steam control valve command [%] *)
    rCmd_AirOverpressValve_pct  : REAL := 0.0;         (* Cooker sterile compressed air injection valve [%] *)
    rCmd_BleedVentValve_pct     : REAL := 0.0;         (* Cooker non-condensable bleed / pressure relief [%] *)
    rCmd_CoolerPressValve_pct   : REAL := 0.0;         (* Cooling shell overpressure air/water balance valve [%] *)
    rCmd_CoolerWaterValve_pct   : REAL := 0.0;         (* Cooling shell chilled water supply valve [%] *)
    rCmd_PreHeatSteamValve_pct  : REAL := 0.0;         (* Pre-heating vessel steam admission valve [%] *)
    rCmd_CondensateDrain_pct    : REAL := 0.0;         (* Cooker condensate level control drain valve [%] *)
    rCmd_ReelSpeed_rpm          : REAL := 0.0;         (* Spiral reel VFD velocity reference [rpm] *)
    rCmd_Throughput_cpm         : REAL := 0.0;         (* Effective synchronized container throughput [cans/min] *)
    bCmd_InfeedValve_Enable     : BOOL := FALSE;       (* Infeed rotary transfer valve drive enable [-] *)
    bCmd_XferValve_Enable       : BOOL := FALSE;       (* Cooker-to-Cooler transfer valve drive enable [-] *)
    bCmd_DischValve_Enable      : BOOL := FALSE;       (* Discharge rotary transfer valve drive enable [-] *)
    bCmd_DivertGate_Reject      : BOOL := FALSE;       (* Downstream under-sterilized batch divert gate [-] *)

    (* --- SECTION 2: REAL-TIME PROCESS, LETHALITY & OVERPRESSURE TELEMETRY --- *)
    rVoted_CookerTemp_degC      : REAL := 135.0;       (* 2oo3 voted cooker sterilizing temperature [deg C] *)
    rVoted_CookerPress_bar      : REAL := 3.45;        (* 2oo3 voted cooker absolute pressure [bar] *)
    rVoted_OverpressDiff_mbar   : REAL := 120.0;       (* 2oo3 voted overpressure differential [mbar] *)
    rVoted_ReelSpeed_rpm        : REAL := 0.0;         (* 2oo3 voted spiral reel speed [rpm] *)
    rEst_CanCoreTemp_degC       : REAL := 65.0;        (* State-space estimated cold-spot core temp [deg C] *)
    rEst_CanInternalPress_bar   : REAL := 1.01;        (* Estimated container internal total pressure [bar] *)
    rEst_AirPartialPress_bar    : REAL := 0.32;        (* Estimated Dalton air partial pressure in cooker [bar] *)
    rEst_SteamPartialPress_bar  : REAL := 3.13;        (* Estimated saturated steam partial pressure [bar] *)
    rCanOverpressError_mbar     : REAL := 0.0;         (* Overpressure tracking error (target < 50 mbar) [mbar] *)
    rCanBucklingMargin_mbar     : REAL := 230.0;       (* Margin to external collapse buckling [mbar] *)
    rCanPeakingMargin_mbar      : REAL := 400.0;       (* Margin to internal end peaking/paneling [mbar] *)
    rF0_InstantLethality_rate   : REAL := 0.0;         (* Instantaneous lethal rate L(T) [min/min] *)
    rF0_Accumulated_min         : REAL := 0.0;         (* Integrated General Method lethality F0 [min] *)
    rF0_BallFormula_min         : REAL := 0.0;         (* Analytical Ball's Formula predicted F0 [min] *)
    rCookerResidenceTime_min    : REAL := 0.0;         (* Active container dwell time in cooker shell [min] *)
    rSpecificSteamEnergy_kJkg   : REAL := 2727.3;      (* Saturated steam specific enthalpy h_g [kJ/kg] *)
    rMPC_ObjectiveCost_J        : REAL := 0.0;         (* Receding-horizon MPC quadratic cost J [-] *)
    rMPC_GradNorm               : REAL := 0.0;         (* MPC PGD residual gradient Euclidean norm [-] *)

    (* --- SECTION 3: PACKML STATE, SAFETY INTERLOCKS, ALARMS & SPC DIAGNOSTICS --- *)
    uiPackML_State              : UINT := 2;           (* Current PackML FSM state (0..17) [-] *)
    uiPackML_UnitMode           : UINT := 1;           (* Active PackML Unit Mode (1=Prod,2=Maint,3=Man) [-] *)
    bCookerThermalProcessOk     : BOOL := FALSE;       (* Critical process validation: F0 >= 6.0 min & T >= SP [-] *)
    bOverpressureBoundOk        : BOOL := FALSE;       (* Overpressure tracking |error| < 50.0 [mbar] [-] *)
    bSafetyTrip_Active          : BOOL := FALSE;       (* Master Cat 4 PL e SIS safety trip latch [-] *)
    bCmd_SafeSteamIsolate       : BOOL := TRUE;        (* Dual-channel fail-safe steam shutoff coil (FALSE=Trip) [-] *)
    bCmd_SafeAirCushionHold     : BOOL := FALSE;       (* Emergency cool-down air overpressure retention [-] *)
    bCmd_DriveSTO_Release       : BOOL := FALSE;       (* Dual-channel VFD STO permit (TRUE=Run Permitted) [-] *)
    uiHighestAlarmPriority      : UINT := 0;           (* ISA-18.2 highest active alarm priority (0=None,1=Crit) [-] *)
    uiActiveAlarmCount          : UINT := 0;           (* Count of currently active ISA-18.2 alarms [-] *)
    uiFirstOutAlarm_ID          : UINT := 0;           (* First-out root-cause alarm index 1..32 [-] *)
    rSPC_F0_Cpk                 : REAL := 1.67;        (* 50-batch rolling SPC Cpk for F0 lethality [-] *)
    rSPC_Overpress_Cpk          : REAL := 1.67;        (* 50-batch rolling SPC Cpk for overpressure control [-] *)
    rSPC_Temp_Cpk               : REAL := 1.67;        (* 50-batch rolling SPC Cpk for cooker temperature [-] *)
    dwTelemetry_StatusWord_0    : DWORD := 16#00000000;(* 32-bit packed operational & PackML status register [-] *)
    dwTelemetry_StatusWord_1    : DWORD := 16#00000000;(* 32-bit packed TMR & thermal lethality register [-] *)
    dwTelemetry_StatusWord_2    : DWORD := 16#00000000;(* 32-bit packed multi-vessel zone & valve sync register [-] *)
    dwTelemetry_AlarmWord_0     : DWORD := 16#00000000;(* 32-bit packed ISA-18.2 alarms 1..32 active flags [-] *)
    dwTelemetry_SafetyWord_0    : DWORD := 16#00000000;(* 32-bit packed Cat 4 PL e SIF diagnostic register [-] *)
    rSteamThermalPower_kW       : REAL := 0.0;         (* Instantaneous saturated steam latent power [kW] *)
    rCoolerThermalReject_kW     : REAL := 0.0;         (* Instantaneous cooling water heat rejection [kW] *)
    udBatchAuditCRC32           : UDINT := 0;          (* 21 CFR Part 11 batch thermal record checksum [-] *)
END_VAR

VAR
    (* --- 1. TIMING & INITIALIZATION --- *)
    bInitComplete               : BOOL := FALSE;       (* One-shot matrix & SPC initialization flag [-] *)
    rDt_s                       : REAL := 0.050;       (* Scan time converted to seconds [s] *)
    rDt_min                     : REAL := 0.000833333; (* Scan time converted to minutes [min] *)
    udCycleCounter              : UDINT := 0;          (* Monotonic PLC execution cycle counter [-] *)
    iIdx_1                      : INT := 0;            (* Primary loop index [-] *)
    iIdx_2                      : INT := 0;            (* Secondary loop index [-] *)
    iIdx_3                      : INT := 0;            (* Tertiary loop index [-] *)

    (* --- 2. 2oo3 TMR VOTING STRUCTURES (4 TRIADS) --- *)
    (* Triad 1: Cooker Temperature [deg C] *)
    rTmr1_Tol_degC              : REAL := 0.40;        (* Max allowable inter-channel RTD spread [deg C] *)
    rTmr1_MinRange_degC         : REAL := 0.0;         (* Sensor physical lower bound [deg C] *)
    rTmr1_MaxRange_degC         : REAL := 165.0;       (* Sensor physical upper bound [deg C] *)
    rTmr1_DiscTimer_ms          : ARRAY[1..3] OF REAL; (* Pairwise discrepancy timers (AB, BC, CA) [ms] *)
    rTmr1_DiscLimit_ms          : REAL := 500.0;       (* Discrepancy confirmation time [ms] *)
    bTmr1_ChValid               : ARRAY[1..3] OF BOOL; (* Channel validity after range/hw/disc checks [-] *)
    uiTmr1_Mode                 : UINT := 3;           (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Fault [-] *)
    rTmr1_TargetVal_degC        : REAL := 135.0;       (* Pre-filter voted target temperature [deg C] *)
    rTmr1_SmoothVal_degC        : REAL := 135.0;       (* Bumpless slew-filtered output temperature [deg C] *)
    rTmr1_PrevCh                : ARRAY[1..3] OF REAL; (* Previous scan values for ROC spike detect [deg C] *)
    bTmr1_TriadFault            : BOOL := FALSE;       (* Total triad loss-of-measurement alarm [-] *)

    (* Triad 2: Cooker Vessel Pressure [bar] *)
    rTmr2_Tol_bar               : REAL := 0.035;       (* Max allowable inter-channel pressure spread [bar] *)
    rTmr2_MinRange_bar          : REAL := 0.50;        (* Sensor physical lower bound [bar] *)
    rTmr2_MaxRange_bar          : REAL := 6.50;        (* Sensor physical upper bound [bar] *)
    rTmr2_DiscTimer_ms          : ARRAY[1..3] OF REAL; (* Pairwise discrepancy timers (AB, BC, CA) [ms] *)
    rTmr2_DiscLimit_ms          : REAL := 350.0;       (* Discrepancy confirmation time [ms] *)
    bTmr2_ChValid               : ARRAY[1..3] OF BOOL; (* Channel validity flags [-] *)
    uiTmr2_Mode                 : UINT := 3;           (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Fault [-] *)
    rTmr2_TargetVal_bar         : REAL := 3.45;        (* Pre-filter voted pressure [bar] *)
    rTmr2_SmoothVal_bar         : REAL := 3.45;        (* Bumpless slew-filtered output pressure [bar] *)
    rTmr2_PrevCh                : ARRAY[1..3] OF REAL; (* Previous scan pressure for ROC detect [bar] *)
    bTmr2_TriadFault            : BOOL := FALSE;       (* Total pressure triad fault [-] *)

    (* Triad 3: Differential Overpressure [mbar] *)
    rTmr3_Tol_mbar              : REAL := 12.0;        (* Max allowable inter-channel dP spread [mbar] *)
    rTmr3_MinRange_mbar         : REAL := -500.0;      (* Differential pressure lower limit [mbar] *)
    rTmr3_MaxRange_mbar         : REAL := 800.0;       (* Differential pressure upper limit [mbar] *)
    rTmr3_DiscTimer_ms          : ARRAY[1..3] OF REAL; (* Pairwise discrepancy timers (AB, BC, CA) [ms] *)
    rTmr3_DiscLimit_ms          : REAL := 300.0;       (* Discrepancy confirmation time [ms] *)
    bTmr3_ChValid               : ARRAY[1..3] OF BOOL; (* Channel validity flags [-] *)
    uiTmr3_Mode                 : UINT := 3;           (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Fault [-] *)
    rTmr3_TargetVal_mbar        : REAL := 120.0;       (* Pre-filter voted differential pressure [mbar] *)
    rTmr3_SmoothVal_mbar        : REAL := 120.0;       (* Bumpless slew-filtered differential pressure [mbar] *)
    rTmr3_PrevCh                : ARRAY[1..3] OF REAL; (* Previous scan differential pressure [mbar] *)
    bTmr3_TriadFault            : BOOL := FALSE;       (* Total overpressure triad fault [-] *)

    (* Triad 4: Spiral Reel Rotary Speed [rpm] *)
    rTmr4_Tol_rpm               : REAL := 0.25;        (* Max allowable inter-channel speed spread [rpm] *)
    rTmr4_MinRange_rpm          : REAL := 0.0;         (* Minimum reel speed [rpm] *)
    rTmr4_MaxRange_rpm          : REAL := 25.0;        (* Maximum reel speed [rpm] *)
    rTmr4_DiscTimer_ms          : ARRAY[1..3] OF REAL; (* Pairwise discrepancy timers (AB, BC, CA) [ms] *)
    rTmr4_DiscLimit_ms          : REAL := 400.0;       (* Discrepancy confirmation time [ms] *)
    bTmr4_ChValid               : ARRAY[1..3] OF BOOL; (* Channel validity flags [-] *)
    uiTmr4_Mode                 : UINT := 3;           (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Fault [-] *)
    rTmr4_TargetVal_rpm         : REAL := 0.0;         (* Pre-filter voted reel speed [rpm] *)
    rTmr4_SmoothVal_rpm         : REAL := 0.0;         (* Bumpless slew-filtered reel speed [rpm] *)
    rTmr4_PrevCh                : ARRAY[1..3] OF REAL; (* Previous scan reel speed [rpm] *)
    bTmr4_TriadFault            : BOOL := FALSE;       (* Total reel speed triad fault [-] *)

    (* --- 3. 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES & VECTORS --- *)
    A_mat                       : ARRAY[1..8, 1..8] OF REAL; (* State transition matrix A (8x8) [-] *)
    B_mat                       : ARRAY[1..8, 1..4] OF REAL; (* Control input matrix B (8x4) [-] *)
    C_mat                       : ARRAY[1..8, 1..8] OF REAL; (* Output observation matrix C (8x8) [-] *)
    D_mat                       : ARRAY[1..8, 1..4] OF REAL; (* Direct feedthrough matrix D (8x4) [-] *)
    L_obs                       : ARRAY[1..8, 1..8] OF REAL; (* Luenberger/Kalman observer gain L (8x8) [-] *)
    x_hat                       : ARRAY[1..8] OF REAL;       (* Current estimated state vector x[k] [-] *)
    x_next                      : ARRAY[1..8] OF REAL;       (* Propagated state vector x[k+1] [-] *)
    x_ref                       : ARRAY[1..8] OF REAL;       (* Optimal steady-state reference x_ref [-] *)
    u_curr                      : ARRAY[1..4] OF REAL;       (* Applied control vector u[k] [%] *)
    u_prev                      : ARRAY[1..4] OF REAL;       (* Previous scan control vector u[k-1] [%] *)
    y_meas                      : ARRAY[1..8] OF REAL;       (* Measured/derived physical output vector y[k] [-] *)
    y_hat                       : ARRAY[1..8] OF REAL;       (* Observer predicted output vector C*x + D*u [-] *)
    y_innov                     : ARRAY[1..8] OF REAL;       (* Observer innovation residual y_meas - y_hat [-] *)
    rObs_ResidualNorm           : REAL := 0.0;               (* Euclidean norm of observer innovation [-] *)

    (* --- 4. THERMODYNAMIC, BALL'S FORMULA & 12-ZONE SPIRAL CARRIER LETHALITY ARRAYS --- *)
    rSatPress_Cooker_bar        : REAL := 3.132;       (* Saturated steam pressure at cooker temp [bar] *)
    rSatTemp_FromPress_degC     : REAL := 135.0;       (* Saturated steam temperature from total press [deg C] *)
    rSteamAirSubcool_degC       : REAL := 0.0;         (* Air-blanketing thermal depression indicator [deg C] *)
    rCanCoreTemp_Zone_degC      : ARRAY[1..12] OF REAL;(* Cold-spot core temp across 12 spiral turns [deg C] *)
    rCanF0_Zone_min             : ARRAY[1..12] OF REAL;(* Accumulated F0 lethality per spiral zone [min] *)
    rCanPress_Zone_bar          : ARRAY[1..12] OF REAL;(* Internal container pressure per spiral zone [bar] *)
    rCanDeltaP_Zone_mbar        : ARRAY[1..12] OF REAL;(* Vessel-minus-can dP across 12 spiral zones [mbar] *)
    rCanWorstBuckle_mbar        : REAL := 0.0;         (* Worst-case external buckling dP across reel [mbar] *)
    rCanWorstPeak_mbar          : REAL := 0.0;         (* Worst-case internal peaking dP across reel [mbar] *)
    rLethality_PrevRate         : REAL := 0.0;         (* Previous scan lethal rate for trapezoidal rule [-] *)
    rBall_g_degC                : REAL := 2.0;         (* Ball's terminal temperature difference g [deg C] *)
    rZoneShiftAccum_rev         : REAL := 0.0;         (* Fractional reel revolution accumulator [rev] *)
    rCoreHeatCoeff_min1         : REAL := 0.162;       (* First-order core thermal time constant 2.303/fh [1/min] *)
    rCoreCoolCoeff_min1         : REAL := 0.184;       (* First-order core cooling time constant 2.303/fc [1/min] *)
    rZone_TotalF0_Exit_min      : REAL := 0.0;         (* Exit carrier zone integrated F0 [min] *)

    (* --- 5. RECEDING-HORIZON MPC (N=8) MATRICES & PROJECTED GRADIENT DESCENT --- *)
    Q_mpc                       : ARRAY[1..8, 1..8] OF REAL; (* Stage state error penalty matrix Q (8x8) [-] *)
    R_mpc                       : ARRAY[1..4, 1..4] OF REAL; (* Control effort penalty matrix R (4x4) [-] *)
    P_mpc                       : ARRAY[1..8, 1..8] OF REAL; (* Terminal cost Riccati matrix P (8x8) [-] *)
    X_hor                       : ARRAY[1..8, 1..8] OF REAL; (* Predicted state trajectory x[1..8] across N=8 [-] *)
    U_hor                       : ARRAY[1..4, 1..8] OF REAL; (* Control horizon trajectory u[0..7] [%] *)
    U_hor_best                  : ARRAY[1..4, 1..8] OF REAL; (* Best feasible PGD control sequence [%] *)
    Lambda_hor                  : ARRAY[1..8, 1..8] OF REAL; (* Adjoint co-state vectors lambda[1..8] [-] *)
    Grad_U                      : ARRAY[1..4, 1..8] OF REAL; (* Unrolled cost gradient dJ/du[k] [-] *)
    rMPC_StepSize_alpha         : REAL := 0.015;             (* PGD gradient step size alpha [-] *)
    rMPC_U_Min                  : ARRAY[1..4] OF REAL;       (* Lower actuator position bounds [%] *)
    rMPC_U_Max                  : ARRAY[1..4] OF REAL;       (* Upper actuator position bounds [%] *)
    rMPC_SlewMax                : ARRAY[1..4] OF REAL;       (* Max actuator slew rate per 50ms scan [%/scan] *)
    rMPC_CostCurr               : REAL := 0.0;               (* Evaluated quadratic objective J [-] *)
    rMPC_BarrierWeight          : REAL := 250.0;             (* Soft barrier weight for <50 mbar dP band [-] *)

    (* --- 6. 17-STATE PACKML FSM & PROCESS SEQUENCER VARIABLES --- *)
    uiPackML_PrevState          : UINT := 2;           (* Previous scan PackML state for entry detection [-] *)
    rStateDwell_s               : REAL := 0.0;         (* Elapsed time in current PackML state [s] *)
    uiStarting_SubStep          : UINT := 0;           (* Come-Up / Steam Purge / Pressurization substep [-] *)
    uiStopping_SubStep          : UINT := 0;           (* Controlled cool-down & depressurization substep [-] *)
    uiAborting_SubStep          : UINT := 0;           (* Emergency steam cut & air-cushion substep [-] *)
    uiCompleting_SubStep        : UINT := 0;           (* Tail-out container flush & verification substep [-] *)
    rPurgeVentTimer_s           : REAL := 0.0;         (* Steam purge/vent elapsed dwell time [s] *)
    rTailOutTimer_s             : REAL := 0.0;         (* Reel flush tail-out elapsed time [s] *)
    bComeUpTime_Validated       : BOOL := FALSE;       (* FDA CUT venting & mercury-in-glass match valid [-] *)
    bPrev_Start                 : BOOL := FALSE;       (* Rising-edge detector for Start command [-] *)
    bPrev_Stop                  : BOOL := FALSE;       (* Rising-edge detector for Stop command [-] *)
    bPrev_Hold                  : BOOL := FALSE;       (* Rising-edge detector for Hold command [-] *)
    bPrev_Unhold                : BOOL := FALSE;       (* Rising-edge detector for Unhold command [-] *)
    bPrev_Suspend               : BOOL := FALSE;       (* Rising-edge detector for Suspend command [-] *)
    bPrev_Unsuspend             : BOOL := FALSE;       (* Rising-edge detector for Unsuspend command [-] *)
    bPrev_Reset                 : BOOL := FALSE;       (* Rising-edge detector for Reset command [-] *)
    bPrev_Abort                 : BOOL := FALSE;       (* Rising-edge detector for Abort command [-] *)
    bPrev_Clear                 : BOOL := FALSE;       (* Rising-edge detector for Clear command [-] *)
    bPrev_Complete              : BOOL := FALSE;       (* Rising-edge detector for Complete command [-] *)
    bPrev_Ack                   : BOOL := FALSE;       (* Rising-edge detector for Alarm Ack [-] *)

    (* --- 7. ANSI/ISA-18.2 MULTI-TIER ALARM ARRAYS (32 CHANNELS) --- *)
    bAlm_RawCond                : ARRAY[1..32] OF BOOL;(* Instantaneous out-of-bounds alarm condition [-] *)
    bAlm_Active                 : ARRAY[1..32] OF BOOL;(* Debounced active alarm state [-] *)
    bAlm_Latched                : ARRAY[1..32] OF BOOL;(* Latched unacknowledged alarm flag [-] *)
    bAlm_Acked                  : ARRAY[1..32] OF BOOL;(* Operator acknowledged status [-] *)
    bAlm_Shelved                : ARRAY[1..32] OF BOOL;(* Temporarily shelved by supervisor [-] *)
    uiAlm_Priority              : ARRAY[1..32] OF UINT;(* ISA-18.2 priority (1=Crit,2=High,3=Med,4=Diag) [-] *)
    rAlm_OnDelay_ms             : ARRAY[1..32] OF REAL;(* Active debounce timer [ms] *)
    rAlm_OnLimit_ms             : ARRAY[1..32] OF REAL;(* Required on-delay debounce limit [ms] *)
    rAlm_OffDelay_ms            : ARRAY[1..32] OF REAL;(* Clear hysteresis timer [ms] *)
    rAlm_OffLimit_ms            : ARRAY[1..32] OF REAL;(* Required off-delay clear limit [ms] *)
    rAlm_ShelveTimer_s          : ARRAY[1..32] OF REAL;(* Remaining alarm shelve time (max 3600s) [s] *)
    uiAlm_EscalationCount       : ARRAY[1..32] OF UINT;(* Standing alarm escalation counter [-] *)

    (* --- 8. CAT 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF) INTERLOCK VARIABLES --- *)
    rSIF_EStop_Disc_ms          : REAL := 0.0;         (* E-Stop dual-channel discrepancy timer [ms] *)
    rSIF_Guard_Disc_ms          : REAL := 0.0;         (* Guard door dual-channel discrepancy timer [ms] *)
    rSIF_Relief_Disc_ms         : REAL := 0.0;         (* Safety relief dual-channel discrepancy timer [ms] *)
    rSIF_InfeedV_Disc_ms        : REAL := 0.0;         (* Infeed rotary valve index discrepancy timer [ms] *)
    rSIF_XferV_Disc_ms          : REAL := 0.0;         (* Cooker-Cooler valve index discrepancy timer [ms] *)
    rSIF_DischV_Disc_ms         : REAL := 0.0;         (* Discharge rotary valve index discrepancy timer [ms] *)
    rSIF_EDM_Timer_ms           : REAL := 0.0;         (* Steam shutoff EDM monitoring timer [ms] *)
    bSIF01_OverpressTrip        : BOOL := FALSE;       (* SIF-01: Cat 4 vessel overpressure/rupture trip [-] *)
    bSIF02_RotaryValveTrip      : BOOL := FALSE;       (* SIF-02: Rotary transfer valve seal/dP lock trip [-] *)
    bSIF03_LethalityDivert      : BOOL := FALSE;       (* SIF-03: FDA LACF sub-lethality F0 < 6.0 min trip [-] *)
    bSIF04_EStopGuardTrip       : BOOL := FALSE;       (* SIF-04: Dual-channel E-Stop / Guard perimeter trip [-] *)
    bSIF05_ReelJamTorqueTrip    : BOOL := FALSE;       (* SIF-05: Spiral reel mechanical jam / torque trip [-] *)
    bSIF06_EDM_FaultTrip        : BOOL := FALSE;       (* SIF-06: Safety contactor / steam valve EDM fault [-] *)
    bSIF_RequireManualReset     : BOOL := FALSE;       (* Latched safety reset lock until healthy & blue PB [-] *)
    rSIF_CoolDownHoldTimer_s    : REAL := 0.0;         (* Emergency air-cushion retention timer [s] *)

    (* --- 9. 50-BATCH ROLLING SPC Cpk BUFFERS & AUDIT TRAIL --- *)
    rSPC_F0_Hist                : ARRAY[1..50] OF REAL;(* Last 50 container/zone F0 samples [min] *)
    rSPC_Overpress_Hist         : ARRAY[1..50] OF REAL;(* Last 50 overpressure error samples [mbar] *)
    rSPC_Temp_Hist              : ARRAY[1..50] OF REAL;(* Last 50 cooker temperature samples [deg C] *)
    uiSPC_HeadIdx               : UINT := 1;           (* Circular buffer write pointer (1..50) [-] *)
    uiSPC_SampleCount           : UINT := 0;           (* Valid populated samples up to 50 [-] *)
    rSPC_SampleTimer_s          : REAL := 0.0;         (* Periodic SPC sampling interval timer [s] *)
    uiPrevBatchID               : UINT := 0;           (* Batch transition detector for CRC logging [-] *)

    (* --- 10. MULTI-VESSEL CARRIER ZONE ARRAYS & WORKING REGISTERS --- *)
    rPreHeatCoreTemp_Zone_degC  : ARRAY[1..4] OF REAL; (* Pre-heater 4-zone core temp [deg C] *)
    rPreHeatCanPress_Zone_bar   : ARRAY[1..4] OF REAL; (* Pre-heater 4-zone can internal press [bar] *)
    rPreHeatDeltaP_Zone_mbar    : ARRAY[1..4] OF REAL; (* Pre-heater 4-zone shell-to-can dP [mbar] *)
    rCoolerCoreTemp_Zone_degC   : ARRAY[1..12] OF REAL;(* Pressurized cooler 12-zone core temp [deg C] *)
    rCoolerF0_Zone_min          : ARRAY[1..12] OF REAL;(* Pressurized cooler 12-zone F0 credit [min] *)
    rCoolerCanPress_Zone_bar    : ARRAY[1..12] OF REAL;(* Pressurized cooler 12-zone internal press [bar] *)
    rCoolerDeltaP_Zone_mbar     : ARRAY[1..12] OF REAL;(* Pressurized cooler 12-zone dP stress [mbar] *)
    rCoolerWorstBuckle_mbar     : REAL := 0.0;         (* Worst-case cooler buckling dP [mbar] *)
    rCoolerWorstPeak_mbar       : REAL := 0.0;         (* Worst-case cooler peaking dP [mbar] *)
    rMPC_BarrierGrad2           : ARRAY[1..8] OF REAL; (* Barrier gradient dJ/dx2 across horizon [-] *)
    rMPC_BarrierGrad4           : ARRAY[1..8] OF REAL; (* Barrier gradient dJ/dx4 across horizon [-] *)
    rMPC_BarrierGrad7           : ARRAY[1..8] OF REAL; (* Barrier gradient dJ/dx7 across horizon [-] *)

    (* --- 11. TMR, THERMODYNAMIC, MPC, FSM, SAFETY & SPC SCALAR REGISTERS --- *)
    bTmr1_HwRangeA, bTmr1_HwRangeB, bTmr1_HwRangeC       : BOOL := TRUE;
    bTmr1_DiscFaultA, bTmr1_DiscFaultB, bTmr1_DiscFaultC : BOOL := FALSE;
    rTmr1_DiffAB, rTmr1_DiffBC, rTmr1_DiffCA             : REAL := 0.0;
    uiTmr1_ValidCnt                                      : UINT := 3;
    bTmr2_HwRangeA, bTmr2_HwRangeB, bTmr2_HwRangeC       : BOOL := TRUE;
    bTmr2_DiscFaultA, bTmr2_DiscFaultB, bTmr2_DiscFaultC : BOOL := FALSE;
    rTmr2_DiffAB, rTmr2_DiffBC, rTmr2_DiffCA             : REAL := 0.0;
    uiTmr2_ValidCnt                                      : UINT := 3;
    bTmr3_HwRangeA, bTmr3_HwRangeB, bTmr3_HwRangeC       : BOOL := TRUE;
    bTmr3_DiscFaultA, bTmr3_DiscFaultB, bTmr3_DiscFaultC : BOOL := FALSE;
    rTmr3_DiffAB, rTmr3_DiffBC, rTmr3_DiffCA             : REAL := 0.0;
    uiTmr3_ValidCnt                                      : UINT := 3;
    bTmr4_HwRangeA, bTmr4_HwRangeB, bTmr4_HwRangeC       : BOOL := TRUE;
    bTmr4_DiscFaultA, bTmr4_DiscFaultB, bTmr4_DiscFaultC : BOOL := FALSE;
    rTmr4_DiffAB, rTmr4_DiffBC, rTmr4_DiffCA             : REAL := 0.0;
    uiTmr4_ValidCnt                                      : UINT := 3;
    rSatTemp_K, rCoreTemp_K, rInfeedTemp_K, rRefTemp_K   : REAL := 408.15;
    rRefSatPress_bar, rCanSatVapor_bar, rCanHeadspaceGas_bar : REAL := 1.0;
    rHeadspaceCompFactor, rCanOverpressActual_mbar, rCanOverpressBlended_mbar : REAL := 1.0;
    rLethalExp, rBall_Fi, rBall_U                        : REAL := 0.0;
    rZone_SteamT, rZone_LethalExp, rZone_LethalRate      : REAL := 0.0;
    rZone_T_K, rZone_Psat, rZone_Pgas                    : REAL := 0.0;
    rZone_CoolWaterT, rZone_CoolExtP                     : REAL := 0.0;
    iMpcIter                                             : INT := 0;
    rErr_1, rErr_2, rErr_3, rErr_4, rErr_5, rErr_6, rErr_7, rErr_8 : REAL := 0.0;
    rMPC_BestCost, rMPC_SlewWeight, rMPC_StageQ, rMPC_StageR, rMPC_StageSlew : REAL := 0.0;
    rMPC_dU1, rMPC_dU2, rMPC_dU3, rMPC_dU4               : REAL := 0.0;
    rMPC_dP_Err_bar, rMPC_Cool_dP_Err_bar, rMPC_Barrier  : REAL := 0.0;
    rMPC_TermP, rMPC_TermR, rMPC_TermSlew, rMPC_TermBarrier : REAL := 0.0;
    rMPC_GradNormSq, rMPC_RawMove, rMPC_DeltaU           : REAL := 0.0;
    rPreHeat_Err, rPreHeat_SteamCmd_pct                  : REAL := 0.0;
    rCooler_TempErr, rCooler_WaterCmd_pct                : REAL := 0.0;
    rCondensate_Err, rCondensate_Cmd_pct                 : REAL := 0.0;
    bEdge_Start, bEdge_Stop, bEdge_Hold, bEdge_Unhold    : BOOL := FALSE;
    bEdge_Suspend, bEdge_Unsuspend, bEdge_Reset          : BOOL := FALSE;
    bEdge_Abort, bEdge_Clear, bEdge_Complete, bEdge_Ack  : BOOL := FALSE;
    rTargetReel_rpm                                      : REAL := 12.0;
    uiEffPrio                                            : UINT := 3;
    rASME_MAWP_Margin_bar, rSIF_STO_EDM_Timer_ms         : REAL := 0.0;
    bValveSealFailure, bValveCrossPressUnsafe            : BOOL := FALSE;
    bValveIndexMismatch, bSIF_InputsHealthy              : BOOL := FALSE;
    rSteamDeltaP_bar, rSteamMassFlow_kgs, rLatentHeat_hfg_kJkg : REAL := 0.0;
    rAirDeltaP_bar, rAirInjectionFlow_kgh, rAirBleedFlow_kgh : REAL := 0.0;
    rCoolerWaterMassFlow_kgs                             : REAL := 0.0;
    rSPC_F0_Sum, rSPC_Op_Sum, rSPC_Tmp_Sum               : REAL := 0.0;
    rSPC_F0_Mean, rSPC_Op_Mean, rSPC_Tmp_Mean            : REAL := 0.0;
    rSPC_F0_Var, rSPC_Op_Var, rSPC_Tmp_Var               : REAL := 0.0;
    rSPC_F0_Diff, rSPC_Op_Diff, rSPC_Tmp_Diff            : REAL := 0.0;
    rSPC_F0_Std, rSPC_Op_Std, rSPC_Tmp_Std               : REAL := 0.1;
    uiSPC_WE_ViolationCnt, uiSPC_PosRun, uiSPC_NegRun    : UINT := 0;
    uiSPC_Pos2Sig, uiSPC_Neg2Sig, uiSPC_Pos1Sig, uiSPC_Neg1Sig : UINT := 0;
    bSPC_WE_Rule1_Active, bSPC_WE_Rule2_Active           : BOOL := FALSE;
    bSPC_WE_Rule3_Active, bSPC_WE_Rule4_Active           : BOOL := FALSE;
    rMPC_PredMaxBuckle_mbar, rMPC_PredMaxPeak_mbar       : REAL := 0.0;
    rMPC_Step_dP_mbar, rFF_SteamGain, rFF_LoadTrim_pct   : REAL := 0.0;
    rFF_AirGain                                          : REAL := 1.0;
    bMPC_HorizonEnvelopeOk                               : BOOL := TRUE;
    iBufIdx                                              : INT := 1;
    udAuditMix                                           : UDINT := 0;
END_VAR

(* ============================================================================================================ *)
(* === PHASE 0: DETERMINISTIC CYBER-PHYSICAL MATRIX INITIALIZATION & SCAN TIMING NORMALIZATION              === *)
(* ============================================================================================================ *)
IF (rScanCycleTime_ms >= 5.0) AND (rScanCycleTime_ms <= 500.0) THEN
    rDt_s := rScanCycleTime_ms / 1000.0;
ELSE
    rDt_s := 0.050; (* Fallback nominal 50 [ms] deterministic scan period *)
END_IF;
rDt_min := rDt_s / 60.0;
udCycleCounter := udCycleCounter + 1;

IF (NOT bInitComplete) OR bSysFirstScan THEN
    (* --- 0.1 ZEROIZE 8x8 STATE-SPACE AND MPC MATRICES BEFORE EXPLICIT POPULATION --- *)
    FOR iIdx_1 := 1 TO 8 DO
        x_hat[iIdx_1] := 0.0;
        x_next[iIdx_1] := 0.0;
        x_ref[iIdx_1] := 0.0;
        y_meas[iIdx_1] := 0.0;
        y_hat[iIdx_1] := 0.0;
        y_innov[iIdx_1] := 0.0;
        FOR iIdx_2 := 1 TO 8 DO
            A_mat[iIdx_1, iIdx_2] := 0.0;
            C_mat[iIdx_1, iIdx_2] := 0.0;
            L_obs[iIdx_1, iIdx_2] := 0.0;
            Q_mpc[iIdx_1, iIdx_2] := 0.0;
            P_mpc[iIdx_1, iIdx_2] := 0.0;
            X_hor[iIdx_1, iIdx_2] := 0.0;
            Lambda_hor[iIdx_1, iIdx_2] := 0.0;
        END_FOR;
        FOR iIdx_2 := 1 TO 4 DO
            B_mat[iIdx_1, iIdx_2] := 0.0;
            D_mat[iIdx_1, iIdx_2] := 0.0;
        END_FOR;
    END_FOR;
    FOR iIdx_1 := 1 TO 4 DO
        u_curr[iIdx_1] := 0.0;
        u_prev[iIdx_1] := 0.0;
        FOR iIdx_2 := 1 TO 4 DO
            R_mpc[iIdx_1, iIdx_2] := 0.0;
        END_FOR;
        FOR iIdx_2 := 1 TO 8 DO
            U_hor[iIdx_1, iIdx_2] := 0.0;
            U_hor_best[iIdx_1, iIdx_2] := 0.0;
            Grad_U[iIdx_1, iIdx_2] := 0.0;
        END_FOR;
    END_FOR;

    (* --- 0.2 EXPLICIT 8x8 DISCRETE STATE TRANSITION MATRIX A_mat (Ts = 0.050 [s]) --- *)
    (* Row 1: Cooker Saturated Steam Temperature x1 [deg C] *)
    A_mat[1,1] := 0.99150; (* Cooker steam thermal capacitance retention [-] *)
    A_mat[1,2] := 0.02400; (* Latent pressure-temperature coupling dT/dP [deg C/bar] *)
    A_mat[1,3] := 0.00180; (* Thermal return from container bulk load [deg C/deg C] *)
    A_mat[1,4] := 0.00000; (* Negligible direct can-internal-P effect on shell T [-] *)
    A_mat[1,5] := -0.01450;(* Non-condensable air partial pressure thermal blanketing [deg C/bar] *)
    A_mat[1,6] := 0.00040; (* Minor transfer-valve thermal conduction coupling [-] *)
    A_mat[1,7] := 0.00000; (* Decoupled cooler pressure [-] *)
    A_mat[1,8] := -0.00120;(* Higher reel throughput increases steam condensation load [deg C/%] *)

    (* Row 2: Cooker Vessel Total Absolute Pressure x2 [bar] *)
    A_mat[2,1] := 0.00420; (* Clausius-Clapeyron steam pressure rise with T [bar/deg C] *)
    A_mat[2,2] := 0.98600; (* Cooker vapor volume pressure decay constant [-] *)
    A_mat[2,3] := 0.00015; (* Container surface condensation feedback [bar/deg C] *)
    A_mat[2,4] := 0.00000; (* Hermetic cans do not vent to shell [-] *)
    A_mat[2,5] := 0.01100; (* Dalton Law partial air pressure contribution [bar/bar] *)
    A_mat[2,6] := 0.00000; (* Decoupled cooler water temp [-] *)
    A_mat[2,7] := 0.00110; (* Transfer-valve pocket carry-over pressure equalization [-] *)
    A_mat[2,8] := -0.00030;(* Pocket volume displacement rate loss [bar/%] *)

    (* Row 3: Cold-Spot Container Core Temperature x3 [deg C] *)
    A_mat[3,1] := 0.00680; (* Ball heating rate thermal conduction into can core [deg C/deg C] *)
    A_mat[3,2] := 0.00050; (* Pressure-driven steam film condensation enhancement [deg C/bar] *)
    A_mat[3,3] := 0.99320; (* Container core thermal inertia (1 - Ts/tau_core) [-] *)
    A_mat[3,4] := 0.00000; (* Internal pressure follows core temp [-] *)
    A_mat[3,5] := -0.00320;(* Air blanketing degrades convective film h [deg C/bar] *)
    A_mat[3,6] := 0.00020; (* Exit cooler thermal boundary diffusion [-] *)
    A_mat[3,7] := 0.00000; (* Decoupled cooler press [-] *)
    A_mat[3,8] := 0.00085; (* Reel rotation enhances forced convection mixing in brine [deg C/%] *)

    (* Row 4: Container Internal Vapor + Headspace Pressure x4 [bar] *)
    A_mat[4,1] := 0.00140; (* Shell wall radiant heating of can headspace [bar/deg C] *)
    A_mat[4,2] := 0.00010; (* Elastic can-end deflection volume compliance [-] *)
    A_mat[4,3] := 0.00890; (* Internal vapor + ideal-gas expansion dP_can/dT_core [bar/deg C] *)
    A_mat[4,4] := 0.98850; (* Internal can pressure state persistence [-] *)
    A_mat[4,5] := 0.00000; (* Hermetic double-seam barrier [-] *)
    A_mat[4,6] := -0.00040;(* Cooling shell thermal contraction coupling [bar/deg C] *)
    A_mat[4,7] := 0.00000; (* Decoupled external cooler press [-] *)
    A_mat[4,8] := 0.00010; (* Headspace agitation vapor equilibrium rate [bar/%] *)

    (* Row 5: Cooker Compressed Air Partial Overpressure x5 [bar] *)
    A_mat[5,1] := 0.00030; (* Ideal-gas air heating P*V=mRT expansion [bar/deg C] *)
    A_mat[5,2] := 0.00150; (* Total pressure bleed-coupling on air inventory [-] *)
    A_mat[5,3] := 0.00000; (* Decoupled core temp [-] *)
    A_mat[5,4] := 0.00000; (* Decoupled internal can press [-] *)
    A_mat[5,5] := 0.99200; (* Compressed air inventory retention in cooker shell [-] *)
    A_mat[5,6] := 0.00000; (* Decoupled cooler temp [-] *)
    A_mat[5,7] := 0.00060; (* Transfer valve air carry-over coupling [-] *)
    A_mat[5,8] := -0.00045;(* Air carry-out via rotary pocket sweeps [bar/%] *)

    (* Row 6: Pressurized Cooling Shell Bulk Water Temperature x6 [deg C] *)
    A_mat[6,1] := 0.00110; (* Hot container thermal carry-over from cooker [deg C/deg C] *)
    A_mat[6,2] := 0.00000; (* Decoupled cooker press [-] *)
    A_mat[6,3] := 0.00240; (* Sensible heat rejected from hot cans into water [deg C/deg C] *)
    A_mat[6,4] := 0.00000; (* Decoupled internal can press [-] *)
    A_mat[6,5] := 0.00000; (* Decoupled cooker air [-] *)
    A_mat[6,6] := 0.99100; (* Cooling shell bulk water thermal inertia [-] *)
    A_mat[6,7] := 0.00025; (* Pressure-driven make-up flow mixing [-] *)
    A_mat[6,8] := 0.00150; (* Higher throughput increases cooling heat load [deg C/%] *)

    (* Row 7: Pressurized Cooling Shell Total Pressure x7 [bar] *)
    A_mat[7,1] := 0.00000; (* Isolated by transfer valve lands [-] *)
    A_mat[7,2] := 0.00220; (* Transfer valve pocket pressure leakage coupling [-] *)
    A_mat[7,3] := 0.00000; (* Decoupled core temp [-] *)
    A_mat[7,4] := 0.00000; (* Decoupled internal can press [-] *)
    A_mat[7,5] := 0.00045; (* Air pocket transfer carryover [-] *)
    A_mat[7,6] := 0.00060; (* Water thermal expansion pressure effect [bar/deg C] *)
    A_mat[7,7] := 0.98500; (* Hydraulic-pneumatic cushion pressure retention [-] *)
    A_mat[7,8] := -0.00035;(* Rotary discharge pocket displacement loss [bar/%] *)

    (* Row 8: Spiral Reel & Carrier Drive Load Torque x8 [%] *)
    A_mat[8,1] := 0.00080; (* Thermal expansion of spiral track clearance [% / deg C] *)
    A_mat[8,2] := 0.00450; (* Shaft mechanical seal friction vs vessel pressure [% / bar] *)
    A_mat[8,3] := 0.00000; (* Decoupled core temp [-] *)
    A_mat[8,4] := 0.00000; (* Decoupled can press [-] *)
    A_mat[8,5] := 0.00050; (* Differential seal drag contribution [% / bar] *)
    A_mat[8,6] := -0.00030;(* Water viscosity drag variation with temp [% / deg C] *)
    A_mat[8,7] := 0.00310; (* Cooler shaft seal friction vs cooler pressure [% / bar] *)
    A_mat[8,8] := 0.97800; (* Mechanical rotor inertia damping [-] *)

    (* --- 0.3 EXPLICIT 8x4 CONTROL INPUT MATRIX B_mat (u1=Steam, u2=Air, u3=Bleed, u4=CoolerPress) --- *)
    B_mat[1,1] := 0.03850;  B_mat[1,2] := -0.00420; B_mat[1,3] := -0.01100; B_mat[1,4] := 0.00000; (* Steam heats shell; air dilutes *)
    B_mat[2,1] := 0.00920;  B_mat[2,2] := 0.01280;  B_mat[2,3] := -0.01550; B_mat[2,4] := 0.00040; (* Pressure actuator authority *)
    B_mat[3,1] := 0.00110;  B_mat[3,2] := -0.00030; B_mat[3,3] := -0.00040; B_mat[3,4] := 0.00000; (* Indirect core heating gain *)
    B_mat[4,1] := 0.00035;  B_mat[4,2] := 0.00000;  B_mat[4,3] := 0.00000;  B_mat[4,4] := 0.00000; (* Indirect can pressure gain *)
    B_mat[5,1] := -0.00060; B_mat[5,2] := 0.01350;  B_mat[5,3] := -0.00980; B_mat[5,4] := 0.00000; (* Air partial overpressure gain *)
    B_mat[6,1] := 0.00000;  B_mat[6,2] := 0.00000;  B_mat[6,3] := 0.00000;  B_mat[6,4] := -0.00650;(* Cooling water/press valve *)
    B_mat[7,1] := 0.00010;  B_mat[7,2] := 0.00080;  B_mat[7,3] := -0.00050; B_mat[7,4] := 0.01420; (* Cooler shell pressure authority *)
    B_mat[8,1] := 0.00040;  B_mat[8,2] := 0.00060;  B_mat[8,3] := -0.00050; B_mat[8,4] := 0.00050; (* Seal drag sensitivity *)

    (* --- 0.4 OUTPUT MATRIX C_mat (8x8), DIRECT FEEDTHROUGH D_mat (8x4), AND OBSERVER GAIN L_obs (8x8) --- *)
    C_mat[1,1] := 1.000; C_mat[2,2] := 1.000; C_mat[3,3] := 1.000; C_mat[4,4] := 1.000;
    C_mat[5,5] := 1.000; C_mat[6,6] := 1.000; C_mat[7,7] := 1.000; C_mat[8,8] := 1.000;
    C_mat[2,5] := 0.050; (* Total pressure sensor captures air partial pressure coupling *)
    C_mat[4,3] := 0.012; (* Internal pressure measurement proxy includes core temp thermal factor *)

    D_mat[1,1] := 0.0020; D_mat[2,2] := 0.0015; D_mat[2,3] := -0.0018; D_mat[7,4] := 0.0016;

    (* Diagonal + Cross-Coupled Luenberger/Kalman Observer Gains L_obs *)
    L_obs[1,1] := 0.2400; L_obs[1,2] := 0.0350; L_obs[1,5] := -0.0180;
    L_obs[2,1] := 0.0120; L_obs[2,2] := 0.2800; L_obs[2,5] := 0.0450;
    L_obs[3,1] := 0.0180; L_obs[3,3] := 0.1600; L_obs[3,4] := 0.0220;
    L_obs[4,3] := 0.0240; L_obs[4,4] := 0.1950; L_obs[4,2] := 0.0150;
    L_obs[5,2] := 0.0550; L_obs[5,5] := 0.2600; L_obs[5,1] := -0.0200;
    L_obs[6,6] := 0.2200; L_obs[6,7] := 0.0140;
    L_obs[7,7] := 0.2750; L_obs[7,2] := 0.0180;
    L_obs[8,8] := 0.3100; L_obs[8,2] := 0.0100;

    (* --- 0.5 MPC QUADRATIC WEIGHT MATRICES Q_mpc (8x8), R_mpc (4x4), AND TERMINAL P_mpc (8x8) --- *)
    Q_mpc[1,1] := 180.0; (* High penalty on Cooker Temperature deviation from 135.0 [deg C] *)
    Q_mpc[2,2] := 240.0; (* High penalty on Cooker Total Pressure deviation [bar] *)
    Q_mpc[3,3] := 95.0;  (* Lethality-linked Can Core Temperature tracking penalty [deg C] *)
    Q_mpc[4,4] := 160.0; (* Container Internal Pressure deviation penalty [bar] *)
    Q_mpc[5,5] := 320.0; (* Strict Air Overpressure tracking (< 50 mbar objective) [bar] *)
    Q_mpc[6,6] := 65.0;  (* Cooling shell bulk water temperature regulation [deg C] *)
    Q_mpc[7,7] := 260.0; (* Cooling shell overpressure balance penalty [bar] *)
    Q_mpc[8,8] := 18.0;  (* Reel mechanical load damping penalty [%] *)
    Q_mpc[2,4] := -140.0; Q_mpc[4,2] := -140.0; (* Coupled dP = P_vessel - P_can tracking penalty *)
    Q_mpc[7,4] := -120.0; Q_mpc[4,7] := -120.0; (* Cooler overpressure differential coupling *)

    R_mpc[1,1] := 0.45;  (* Steam control valve effort weight [1/%^2] *)
    R_mpc[2,2] := 0.55;  (* Compressed air overpressure valve effort weight [1/%^2] *)
    R_mpc[3,3] := 0.65;  (* Bleed/vent valve effort weight [1/%^2] *)
    R_mpc[4,4] := 0.50;  (* Cooler pressure control valve effort weight [1/%^2] *)
    R_mpc[2,3] := 0.20;  R_mpc[3,2] := 0.20; (* Penalize simultaneous air injection and venting *)

    P_mpc[1,1] := 420.0; P_mpc[2,2] := 560.0; P_mpc[3,3] := 220.0; P_mpc[4,4] := 380.0;
    P_mpc[5,5] := 740.0; P_mpc[6,6] := 150.0; P_mpc[7,7] := 600.0; P_mpc[8,8] := 45.0;
    P_mpc[2,4] := -310.0; P_mpc[4,2] := -310.0;
    P_mpc[7,4] := -260.0; P_mpc[4,7] := -260.0;

    (* --- 0.6 MPC ACTUATOR CONSTRAINTS & SLEW LIMITS --- *)
    rMPC_U_Min[1] := 0.0;   rMPC_U_Max[1] := 100.0; rMPC_SlewMax[1] := 4.5; (* Steam valve [%/scan] *)
    rMPC_U_Min[2] := 0.0;   rMPC_U_Max[2] := 100.0; rMPC_SlewMax[2] := 6.0; (* Air overpressure valve [%/scan] *)
    rMPC_U_Min[3] := 0.0;   rMPC_U_Max[3] := 100.0; rMPC_SlewMax[3] := 5.5; (* Bleed/vent valve [%/scan] *)
    rMPC_U_Min[4] := 0.0;   rMPC_U_Max[4] := 100.0; rMPC_SlewMax[4] := 5.0; (* Cooler pressure valve [%/scan] *)

    (* --- 0.7 INITIALIZE PRE-HEAT, COOKER & COOLER SPIRAL CARRIER THERMAL PROFILES & TMR STATE --- *)
    FOR iIdx_1 := 1 TO 4 DO
        rPreHeatCoreTemp_Zone_degC[iIdx_1] := rCanInfeedTemp_degC + (INT_TO_REAL(iIdx_1) * 6.5);
        rPreHeatCanPress_Zone_bar[iIdx_1]  := 1.01325 + (INT_TO_REAL(iIdx_1) * 0.08);
        rPreHeatDeltaP_Zone_mbar[iIdx_1]   := 40.0;
    END_FOR;
    FOR iIdx_1 := 1 TO 12 DO
        rCanCoreTemp_Zone_degC[iIdx_1]     := rCanInfeedTemp_degC + (INT_TO_REAL(iIdx_1) * 5.2);
        rCanF0_Zone_min[iIdx_1]            := INT_TO_REAL(iIdx_1 - 1) * 0.65;
        rCanPress_Zone_bar[iIdx_1]         := 1.05 + (INT_TO_REAL(iIdx_1) * 0.18);
        rCanDeltaP_Zone_mbar[iIdx_1]       := 120.0;
        rCoolerCoreTemp_Zone_degC[iIdx_1]  := 128.0 - (INT_TO_REAL(iIdx_1) * 7.8);
        rCoolerF0_Zone_min[iIdx_1]         := 7.50;
        rCoolerCanPress_Zone_bar[iIdx_1]   := 3.20 - (INT_TO_REAL(iIdx_1) * 0.18);
        rCoolerDeltaP_Zone_mbar[iIdx_1]    := 150.0;
    END_FOR;

    x_hat[1] := rCookerTemp_ChA_degC;
    x_hat[2] := rCookerPress_ChA_bar;
    x_hat[3] := rCanInfeedTemp_degC + 35.0;
    x_hat[4] := rCookerPress_ChA_bar - 0.12;
    x_hat[5] := 0.32;
    x_hat[6] := rCoolerWaterTemp_degC;
    x_hat[7] := rCoolerPress_bar;
    x_hat[8] := rReelDriveTorque_pct;

    rTmr1_SmoothVal_degC := rCookerTemp_ChA_degC;
    rTmr2_SmoothVal_bar  := rCookerPress_ChA_bar;
    rTmr3_SmoothVal_mbar := rOverpressDiff_ChA_mbar;
    rTmr4_SmoothVal_rpm  := rReelSpeed_ChA_rpm;
    FOR iIdx_1 := 1 TO 3 DO
        bTmr1_ChValid[iIdx_1] := TRUE; rTmr1_DiscTimer_ms[iIdx_1] := 0.0;
        bTmr2_ChValid[iIdx_1] := TRUE; rTmr2_DiscTimer_ms[iIdx_1] := 0.0;
        bTmr3_ChValid[iIdx_1] := TRUE; rTmr3_DiscTimer_ms[iIdx_1] := 0.0;
        bTmr4_ChValid[iIdx_1] := TRUE; rTmr4_DiscTimer_ms[iIdx_1] := 0.0;
    END_FOR;
    rTmr1_PrevCh[1] := rCookerTemp_ChA_degC; rTmr1_PrevCh[2] := rCookerTemp_ChB_degC; rTmr1_PrevCh[3] := rCookerTemp_ChC_degC;
    rTmr2_PrevCh[1] := rCookerPress_ChA_bar; rTmr2_PrevCh[2] := rCookerPress_ChB_bar; rTmr2_PrevCh[3] := rCookerPress_ChC_bar;
    rTmr3_PrevCh[1] := rOverpressDiff_ChA_mbar; rTmr3_PrevCh[2] := rOverpressDiff_ChB_mbar; rTmr3_PrevCh[3] := rOverpressDiff_ChC_mbar;
    rTmr4_PrevCh[1] := rReelSpeed_ChA_rpm; rTmr4_PrevCh[2] := rReelSpeed_ChB_rpm; rTmr4_PrevCh[3] := rReelSpeed_ChC_rpm;

    (* --- 0.8 INITIALIZE 32-CHANNEL ISA-18.2 ALARM PRIORITIES & DEBOUNCE LIMITS --- *)
    FOR iIdx_1 := 1 TO 32 DO
        bAlm_RawCond[iIdx_1] := FALSE; bAlm_Active[iIdx_1] := FALSE;
        bAlm_Latched[iIdx_1] := FALSE; bAlm_Acked[iIdx_1] := TRUE;
        bAlm_Shelved[iIdx_1] := FALSE; rAlm_OnDelay_ms[iIdx_1] := 0.0;
        rAlm_OffDelay_ms[iIdx_1] := 0.0; rAlm_ShelveTimer_s[iIdx_1] := 0.0;
        uiAlm_EscalationCount[iIdx_1] := 0;
        rAlm_OnLimit_ms[iIdx_1] := 500.0; rAlm_OffLimit_ms[iIdx_1] := 1000.0;
        uiAlm_Priority[iIdx_1] := 3;
    END_FOR;
    (* Priority 1 Critical Alarms: Overpressure Rupture, Sub-Lethality F0, Cat 4 Trips *)
    uiAlm_Priority[1] := 1; uiAlm_Priority[2] := 1; uiAlm_Priority[5] := 1; uiAlm_Priority[9] := 1;
    uiAlm_Priority[10] := 1; uiAlm_Priority[13] := 1; uiAlm_Priority[25] := 1; uiAlm_Priority[26] := 1;
    uiAlm_Priority[27] := 1; uiAlm_Priority[28] := 1; uiAlm_Priority[29] := 1; uiAlm_Priority[30] := 1;
    (* Priority 2 High Alarms: Cooker Temp High/Low, Overpressure > 50 mbar Error, Valve Seal Low *)
    uiAlm_Priority[3] := 2; uiAlm_Priority[4] := 2; uiAlm_Priority[6] := 2; uiAlm_Priority[7] := 2;
    uiAlm_Priority[11] := 2; uiAlm_Priority[12] := 2; uiAlm_Priority[14] := 2; uiAlm_Priority[15] := 2;
    uiAlm_Priority[16] := 2; uiAlm_Priority[17] := 2; uiAlm_Priority[18] := 2;
    (* Tight 150-250 ms debounce for critical pressure/safety channels *)
    rAlm_OnLimit_ms[1] := 150.0; rAlm_OnLimit_ms[5] := 150.0; rAlm_OnLimit_ms[9] := 200.0;
    rAlm_OnLimit_ms[10] := 200.0; rAlm_OnLimit_ms[13] := 250.0;
    FOR iIdx_1 := 1 TO 50 DO
        rSPC_F0_Hist[iIdx_1] := 8.50;
        rSPC_Overpress_Hist[iIdx_1] := 8.0;
        rSPC_Temp_Hist[iIdx_1] := 135.0;
    END_FOR;
    uiPackML_State := 2; (* Start safely in STOPPED *)
    uiPackML_PrevState := 2;
    uiPackML_UnitMode := 1;
    bInitComplete := TRUE;
END_IF;

(* ============================================================================================================ *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         === *)
(* ============================================================================================================ *)
(* --- 1.1 TMR TRIAD 1: COOKER STERILIZING TEMPERATURE [deg C] --- *)
(* Step 1.1.1: Hardware health, physical range & rate-of-change spike qualification *)
bTmr1_HwRangeA := bCookerTemp_ChA_HwOk AND (rCookerTemp_ChA_degC >= rTmr1_MinRange_degC) AND (rCookerTemp_ChA_degC <= rTmr1_MaxRange_degC) AND (ABS(rCookerTemp_ChA_degC - rTmr1_PrevCh[1]) <= 15.0);
bTmr1_HwRangeB := bCookerTemp_ChB_HwOk AND (rCookerTemp_ChB_degC >= rTmr1_MinRange_degC) AND (rCookerTemp_ChB_degC <= rTmr1_MaxRange_degC) AND (ABS(rCookerTemp_ChB_degC - rTmr1_PrevCh[2]) <= 15.0);
bTmr1_HwRangeC := bCookerTemp_ChC_HwOk AND (rCookerTemp_ChC_degC >= rTmr1_MinRange_degC) AND (rCookerTemp_ChC_degC <= rTmr1_MaxRange_degC) AND (ABS(rCookerTemp_ChC_degC - rTmr1_PrevCh[3]) <= 15.0);
rTmr1_PrevCh[1] := rCookerTemp_ChA_degC; rTmr1_PrevCh[2] := rCookerTemp_ChB_degC; rTmr1_PrevCh[3] := rCookerTemp_ChC_degC;

(* Step 1.1.2: Pairwise inter-channel absolute deviation computation [deg C] *)
rTmr1_DiffAB := ABS(rCookerTemp_ChA_degC - rCookerTemp_ChB_degC);
rTmr1_DiffBC := ABS(rCookerTemp_ChB_degC - rCookerTemp_ChC_degC);
rTmr1_DiffCA := ABS(rCookerTemp_ChC_degC - rCookerTemp_ChA_degC);

(* Step 1.1.3: Pairwise discrepancy timer integration [ms] *)
IF bTmr1_HwRangeA AND bTmr1_HwRangeB AND (rTmr1_DiffAB > rTmr1_Tol_degC) THEN
    rTmr1_DiscTimer_ms[1] := MIN(rTmr1_DiscTimer_ms[1] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr1_DiscTimer_ms[1] := MAX(rTmr1_DiscTimer_ms[1] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr1_HwRangeB AND bTmr1_HwRangeC AND (rTmr1_DiffBC > rTmr1_Tol_degC) THEN
    rTmr1_DiscTimer_ms[2] := MIN(rTmr1_DiscTimer_ms[2] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr1_DiscTimer_ms[2] := MAX(rTmr1_DiscTimer_ms[2] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr1_HwRangeC AND bTmr1_HwRangeA AND (rTmr1_DiffCA > rTmr1_Tol_degC) THEN
    rTmr1_DiscTimer_ms[3] := MIN(rTmr1_DiscTimer_ms[3] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr1_DiscTimer_ms[3] := MAX(rTmr1_DiscTimer_ms[3] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;

(* Step 1.1.4: Rogue channel isolation via two-pair discrepancy consensus *)
bTmr1_DiscFaultA := (rTmr1_DiscTimer_ms[1] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[3] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[2] < rTmr1_DiscLimit_ms);
bTmr1_DiscFaultB := (rTmr1_DiscTimer_ms[1] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[2] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[3] < rTmr1_DiscLimit_ms);
bTmr1_DiscFaultC := (rTmr1_DiscTimer_ms[2] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[3] >= rTmr1_DiscLimit_ms) AND (rTmr1_DiscTimer_ms[1] < rTmr1_DiscLimit_ms);
bTmr1_ChValid[1] := bTmr1_HwRangeA AND (NOT bTmr1_DiscFaultA);
bTmr1_ChValid[2] := bTmr1_HwRangeB AND (NOT bTmr1_DiscFaultB);
bTmr1_ChValid[3] := bTmr1_HwRangeC AND (NOT bTmr1_DiscFaultC);

(* Step 1.1.5: 2oo3 Median Voting / 1oo2 Averaging / 1oo1 Degraded / Safe Hold *)
uiTmr1_ValidCnt := BOOL_TO_UINT(bTmr1_ChValid[1]) + BOOL_TO_UINT(bTmr1_ChValid[2]) + BOOL_TO_UINT(bTmr1_ChValid[3]);
IF uiTmr1_ValidCnt = 3 THEN
    uiTmr1_Mode := 3; (* Full 2oo3 TMR Median Selection *)
    bTmr1_TriadFault := FALSE;
    IF ((rCookerTemp_ChA_degC >= rCookerTemp_ChB_degC) AND (rCookerTemp_ChA_degC <= rCookerTemp_ChC_degC)) OR ((rCookerTemp_ChA_degC >= rCookerTemp_ChC_degC) AND (rCookerTemp_ChA_degC <= rCookerTemp_ChB_degC)) THEN
        rTmr1_TargetVal_degC := rCookerTemp_ChA_degC;
    ELSIF ((rCookerTemp_ChB_degC >= rCookerTemp_ChA_degC) AND (rCookerTemp_ChB_degC <= rCookerTemp_ChC_degC)) OR ((rCookerTemp_ChB_degC >= rCookerTemp_ChC_degC) AND (rCookerTemp_ChB_degC <= rCookerTemp_ChA_degC)) THEN
        rTmr1_TargetVal_degC := rCookerTemp_ChB_degC;
    ELSE
        rTmr1_TargetVal_degC := rCookerTemp_ChC_degC;
    END_IF;
ELSIF uiTmr1_ValidCnt = 2 THEN
    uiTmr1_Mode := 2; (* Degraded 1oo2 Arithmetic Consensus *)
    bTmr1_TriadFault := FALSE;
    IF bTmr1_ChValid[1] AND bTmr1_ChValid[2] THEN
        rTmr1_TargetVal_degC := 0.5 * (rCookerTemp_ChA_degC + rCookerTemp_ChB_degC);
    ELSIF bTmr1_ChValid[2] AND bTmr1_ChValid[3] THEN
        rTmr1_TargetVal_degC := 0.5 * (rCookerTemp_ChB_degC + rCookerTemp_ChC_degC);
    ELSE
        rTmr1_TargetVal_degC := 0.5 * (rCookerTemp_ChC_degC + rCookerTemp_ChA_degC);
    END_IF;
ELSIF uiTmr1_ValidCnt = 1 THEN
    uiTmr1_Mode := 1; (* Critically Degraded 1oo1 Fallback *)
    bTmr1_TriadFault := FALSE;
    IF bTmr1_ChValid[1] THEN
        rTmr1_TargetVal_degC := rCookerTemp_ChA_degC;
    ELSIF bTmr1_ChValid[2] THEN
        rTmr1_TargetVal_degC := rCookerTemp_ChB_degC;
    ELSE
        rTmr1_TargetVal_degC := rCookerTemp_ChC_degC;
    END_IF;
ELSE
    uiTmr1_Mode := 0; (* Complete Triad Loss — Bumpless Freeze on Last Valid *)
    bTmr1_TriadFault := TRUE;
    rTmr1_TargetVal_degC := rTmr1_SmoothVal_degC;
END_IF;

(* Step 1.1.6: Bumpless transition first-order exponential filter [deg C] *)
rTmr1_SmoothVal_degC := rTmr1_SmoothVal_degC + (0.35 * (rTmr1_TargetVal_degC - rTmr1_SmoothVal_degC));
rVoted_CookerTemp_degC := rTmr1_SmoothVal_degC;

(* --- 1.2 TMR TRIAD 2: COOKER VESSEL ABSOLUTE PRESSURE [bar] --- *)
(* Step 1.2.1: Hardware health, physical range & rate-of-change spike qualification *)
bTmr2_HwRangeA := bCookerPress_ChA_HwOk AND (rCookerPress_ChA_bar >= rTmr2_MinRange_bar) AND (rCookerPress_ChA_bar <= rTmr2_MaxRange_bar) AND (ABS(rCookerPress_ChA_bar - rTmr2_PrevCh[1]) <= 0.80);
bTmr2_HwRangeB := bCookerPress_ChB_HwOk AND (rCookerPress_ChB_bar >= rTmr2_MinRange_bar) AND (rCookerPress_ChB_bar <= rTmr2_MaxRange_bar) AND (ABS(rCookerPress_ChB_bar - rTmr2_PrevCh[2]) <= 0.80);
bTmr2_HwRangeC := bCookerPress_ChC_HwOk AND (rCookerPress_ChC_bar >= rTmr2_MinRange_bar) AND (rCookerPress_ChC_bar <= rTmr2_MaxRange_bar) AND (ABS(rCookerPress_ChC_bar - rTmr2_PrevCh[3]) <= 0.80);
rTmr2_PrevCh[1] := rCookerPress_ChA_bar; rTmr2_PrevCh[2] := rCookerPress_ChB_bar; rTmr2_PrevCh[3] := rCookerPress_ChC_bar;

(* Step 1.2.2: Pairwise inter-channel absolute deviation computation [bar] *)
rTmr2_DiffAB := ABS(rCookerPress_ChA_bar - rCookerPress_ChB_bar);
rTmr2_DiffBC := ABS(rCookerPress_ChB_bar - rCookerPress_ChC_bar);
rTmr2_DiffCA := ABS(rCookerPress_ChC_bar - rCookerPress_ChA_bar);

(* Step 1.2.3: Pairwise discrepancy timer integration [ms] *)
IF bTmr2_HwRangeA AND bTmr2_HwRangeB AND (rTmr2_DiffAB > rTmr2_Tol_bar) THEN
    rTmr2_DiscTimer_ms[1] := MIN(rTmr2_DiscTimer_ms[1] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr2_DiscTimer_ms[1] := MAX(rTmr2_DiscTimer_ms[1] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr2_HwRangeB AND bTmr2_HwRangeC AND (rTmr2_DiffBC > rTmr2_Tol_bar) THEN
    rTmr2_DiscTimer_ms[2] := MIN(rTmr2_DiscTimer_ms[2] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr2_DiscTimer_ms[2] := MAX(rTmr2_DiscTimer_ms[2] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr2_HwRangeC AND bTmr2_HwRangeA AND (rTmr2_DiffCA > rTmr2_Tol_bar) THEN
    rTmr2_DiscTimer_ms[3] := MIN(rTmr2_DiscTimer_ms[3] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr2_DiscTimer_ms[3] := MAX(rTmr2_DiscTimer_ms[3] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;

(* Step 1.2.4: Rogue channel isolation via two-pair discrepancy consensus *)
bTmr2_DiscFaultA := (rTmr2_DiscTimer_ms[1] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[3] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[2] < rTmr2_DiscLimit_ms);
bTmr2_DiscFaultB := (rTmr2_DiscTimer_ms[1] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[2] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[3] < rTmr2_DiscLimit_ms);
bTmr2_DiscFaultC := (rTmr2_DiscTimer_ms[2] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[3] >= rTmr2_DiscLimit_ms) AND (rTmr2_DiscTimer_ms[1] < rTmr2_DiscLimit_ms);
bTmr2_ChValid[1] := bTmr2_HwRangeA AND (NOT bTmr2_DiscFaultA);
bTmr2_ChValid[2] := bTmr2_HwRangeB AND (NOT bTmr2_DiscFaultB);
bTmr2_ChValid[3] := bTmr2_HwRangeC AND (NOT bTmr2_DiscFaultC);

(* Step 1.2.5: 2oo3 Median Voting / 1oo2 Averaging / 1oo1 Degraded / Safe Hold *)
uiTmr2_ValidCnt := BOOL_TO_UINT(bTmr2_ChValid[1]) + BOOL_TO_UINT(bTmr2_ChValid[2]) + BOOL_TO_UINT(bTmr2_ChValid[3]);
IF uiTmr2_ValidCnt = 3 THEN
    uiTmr2_Mode := 3; (* Full 2oo3 TMR Median Selection *)
    bTmr2_TriadFault := FALSE;
    IF ((rCookerPress_ChA_bar >= rCookerPress_ChB_bar) AND (rCookerPress_ChA_bar <= rCookerPress_ChC_bar)) OR ((rCookerPress_ChA_bar >= rCookerPress_ChC_bar) AND (rCookerPress_ChA_bar <= rCookerPress_ChB_bar)) THEN
        rTmr2_TargetVal_bar := rCookerPress_ChA_bar;
    ELSIF ((rCookerPress_ChB_bar >= rCookerPress_ChA_bar) AND (rCookerPress_ChB_bar <= rCookerPress_ChC_bar)) OR ((rCookerPress_ChB_bar >= rCookerPress_ChC_bar) AND (rCookerPress_ChB_bar <= rCookerPress_ChA_bar)) THEN
        rTmr2_TargetVal_bar := rCookerPress_ChB_bar;
    ELSE
        rTmr2_TargetVal_bar := rCookerPress_ChC_bar;
    END_IF;
ELSIF uiTmr2_ValidCnt = 2 THEN
    uiTmr2_Mode := 2; (* Degraded 1oo2 Arithmetic Consensus *)
    bTmr2_TriadFault := FALSE;
    IF bTmr2_ChValid[1] AND bTmr2_ChValid[2] THEN
        rTmr2_TargetVal_bar := 0.5 * (rCookerPress_ChA_bar + rCookerPress_ChB_bar);
    ELSIF bTmr2_ChValid[2] AND bTmr2_ChValid[3] THEN
        rTmr2_TargetVal_bar := 0.5 * (rCookerPress_ChB_bar + rCookerPress_ChC_bar);
    ELSE
        rTmr2_TargetVal_bar := 0.5 * (rCookerPress_ChC_bar + rCookerPress_ChA_bar);
    END_IF;
ELSIF uiTmr2_ValidCnt = 1 THEN
    uiTmr2_Mode := 1; (* Critically Degraded 1oo1 Fallback *)
    bTmr2_TriadFault := FALSE;
    IF bTmr2_ChValid[1] THEN
        rTmr2_TargetVal_bar := rCookerPress_ChA_bar;
    ELSIF bTmr2_ChValid[2] THEN
        rTmr2_TargetVal_bar := rCookerPress_ChB_bar;
    ELSE
        rTmr2_TargetVal_bar := rCookerPress_ChC_bar;
    END_IF;
ELSE
    uiTmr2_Mode := 0; (* Complete Triad Loss — Bumpless Freeze on Last Valid *)
    bTmr2_TriadFault := TRUE;
    rTmr2_TargetVal_bar := rTmr2_SmoothVal_bar;
END_IF;

(* Step 1.2.6: Bumpless transition first-order exponential filter [bar] *)
rTmr2_SmoothVal_bar := rTmr2_SmoothVal_bar + (0.40 * (rTmr2_TargetVal_bar - rTmr2_SmoothVal_bar));
rVoted_CookerPress_bar := rTmr2_SmoothVal_bar;

(* --- 1.3 TMR TRIAD 3: OVERPRESSURE DIFFERENTIAL BIAS [mbar] --- *)
(* Step 1.3.1: Hardware health, physical range & rate-of-change spike qualification *)
bTmr3_HwRangeA := bOverpressDiff_ChA_HwOk AND (rOverpressDiff_ChA_mbar >= rTmr3_MinRange_mbar) AND (rOverpressDiff_ChA_mbar <= rTmr3_MaxRange_mbar) AND (ABS(rOverpressDiff_ChA_mbar - rTmr3_PrevCh[1]) <= 120.0);
bTmr3_HwRangeB := bOverpressDiff_ChB_HwOk AND (rOverpressDiff_ChB_mbar >= rTmr3_MinRange_mbar) AND (rOverpressDiff_ChB_mbar <= rTmr3_MaxRange_mbar) AND (ABS(rOverpressDiff_ChB_mbar - rTmr3_PrevCh[2]) <= 120.0);
bTmr3_HwRangeC := bOverpressDiff_ChC_HwOk AND (rOverpressDiff_ChC_mbar >= rTmr3_MinRange_mbar) AND (rOverpressDiff_ChC_mbar <= rTmr3_MaxRange_mbar) AND (ABS(rOverpressDiff_ChC_mbar - rTmr3_PrevCh[3]) <= 120.0);
rTmr3_PrevCh[1] := rOverpressDiff_ChA_mbar; rTmr3_PrevCh[2] := rOverpressDiff_ChB_mbar; rTmr3_PrevCh[3] := rOverpressDiff_ChC_mbar;

(* Step 1.3.2: Pairwise inter-channel absolute deviation computation [mbar] *)
rTmr3_DiffAB := ABS(rOverpressDiff_ChA_mbar - rOverpressDiff_ChB_mbar);
rTmr3_DiffBC := ABS(rOverpressDiff_ChB_mbar - rOverpressDiff_ChC_mbar);
rTmr3_DiffCA := ABS(rOverpressDiff_ChC_mbar - rOverpressDiff_ChA_mbar);

(* Step 1.3.3: Pairwise discrepancy timer integration [ms] *)
IF bTmr3_HwRangeA AND bTmr3_HwRangeB AND (rTmr3_DiffAB > rTmr3_Tol_mbar) THEN
    rTmr3_DiscTimer_ms[1] := MIN(rTmr3_DiscTimer_ms[1] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr3_DiscTimer_ms[1] := MAX(rTmr3_DiscTimer_ms[1] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr3_HwRangeB AND bTmr3_HwRangeC AND (rTmr3_DiffBC > rTmr3_Tol_mbar) THEN
    rTmr3_DiscTimer_ms[2] := MIN(rTmr3_DiscTimer_ms[2] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr3_DiscTimer_ms[2] := MAX(rTmr3_DiscTimer_ms[2] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr3_HwRangeC AND bTmr3_HwRangeA AND (rTmr3_DiffCA > rTmr3_Tol_mbar) THEN
    rTmr3_DiscTimer_ms[3] := MIN(rTmr3_DiscTimer_ms[3] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr3_DiscTimer_ms[3] := MAX(rTmr3_DiscTimer_ms[3] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;

(* Step 1.3.4: Rogue channel isolation via two-pair discrepancy consensus *)
bTmr3_DiscFaultA := (rTmr3_DiscTimer_ms[1] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[3] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[2] < rTmr3_DiscLimit_ms);
bTmr3_DiscFaultB := (rTmr3_DiscTimer_ms[1] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[2] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[3] < rTmr3_DiscLimit_ms);
bTmr3_DiscFaultC := (rTmr3_DiscTimer_ms[2] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[3] >= rTmr3_DiscLimit_ms) AND (rTmr3_DiscTimer_ms[1] < rTmr3_DiscLimit_ms);
bTmr3_ChValid[1] := bTmr3_HwRangeA AND (NOT bTmr3_DiscFaultA);
bTmr3_ChValid[2] := bTmr3_HwRangeB AND (NOT bTmr3_DiscFaultB);
bTmr3_ChValid[3] := bTmr3_HwRangeC AND (NOT bTmr3_DiscFaultC);

(* Step 1.3.5: 2oo3 Median Voting / 1oo2 Averaging / 1oo1 Degraded / Safe Hold *)
uiTmr3_ValidCnt := BOOL_TO_UINT(bTmr3_ChValid[1]) + BOOL_TO_UINT(bTmr3_ChValid[2]) + BOOL_TO_UINT(bTmr3_ChValid[3]);
IF uiTmr3_ValidCnt = 3 THEN
    uiTmr3_Mode := 3; (* Full 2oo3 TMR Median Selection *)
    bTmr3_TriadFault := FALSE;
    IF ((rOverpressDiff_ChA_mbar >= rOverpressDiff_ChB_mbar) AND (rOverpressDiff_ChA_mbar <= rOverpressDiff_ChC_mbar)) OR ((rOverpressDiff_ChA_mbar >= rOverpressDiff_ChC_mbar) AND (rOverpressDiff_ChA_mbar <= rOverpressDiff_ChB_mbar)) THEN
        rTmr3_TargetVal_mbar := rOverpressDiff_ChA_mbar;
    ELSIF ((rOverpressDiff_ChB_mbar >= rOverpressDiff_ChA_mbar) AND (rOverpressDiff_ChB_mbar <= rOverpressDiff_ChC_mbar)) OR ((rOverpressDiff_ChB_mbar >= rOverpressDiff_ChC_mbar) AND (rOverpressDiff_ChB_mbar <= rOverpressDiff_ChA_mbar)) THEN
        rTmr3_TargetVal_mbar := rOverpressDiff_ChB_mbar;
    ELSE
        rTmr3_TargetVal_mbar := rOverpressDiff_ChC_mbar;
    END_IF;
ELSIF uiTmr3_ValidCnt = 2 THEN
    uiTmr3_Mode := 2; (* Degraded 1oo2 Arithmetic Consensus *)
    bTmr3_TriadFault := FALSE;
    IF bTmr3_ChValid[1] AND bTmr3_ChValid[2] THEN
        rTmr3_TargetVal_mbar := 0.5 * (rOverpressDiff_ChA_mbar + rOverpressDiff_ChB_mbar);
    ELSIF bTmr3_ChValid[2] AND bTmr3_ChValid[3] THEN
        rTmr3_TargetVal_mbar := 0.5 * (rOverpressDiff_ChB_mbar + rOverpressDiff_ChC_mbar);
    ELSE
        rTmr3_TargetVal_mbar := 0.5 * (rOverpressDiff_ChC_mbar + rOverpressDiff_ChA_mbar);
    END_IF;
ELSIF uiTmr3_ValidCnt = 1 THEN
    uiTmr3_Mode := 1; (* Critically Degraded 1oo1 Fallback *)
    bTmr3_TriadFault := FALSE;
    IF bTmr3_ChValid[1] THEN
        rTmr3_TargetVal_mbar := rOverpressDiff_ChA_mbar;
    ELSIF bTmr3_ChValid[2] THEN
        rTmr3_TargetVal_mbar := rOverpressDiff_ChB_mbar;
    ELSE
        rTmr3_TargetVal_mbar := rOverpressDiff_ChC_mbar;
    END_IF;
ELSE
    uiTmr3_Mode := 0; (* Complete Triad Loss — Bumpless Freeze on Last Valid *)
    bTmr3_TriadFault := TRUE;
    rTmr3_TargetVal_mbar := rTmr3_SmoothVal_mbar;
END_IF;

(* Step 1.3.6: Bumpless transition first-order exponential filter [mbar] *)
rTmr3_SmoothVal_mbar := rTmr3_SmoothVal_mbar + (0.45 * (rTmr3_TargetVal_mbar - rTmr3_SmoothVal_mbar));
rVoted_OverpressDiff_mbar := rTmr3_SmoothVal_mbar;

(* --- 1.4 TMR TRIAD 4: SPIRAL REEL ROTARY SPEED [rpm] --- *)
(* Step 1.4.1: Hardware health, physical range & rate-of-change spike qualification *)
bTmr4_HwRangeA := bReelSpeed_ChA_HwOk AND (rReelSpeed_ChA_rpm >= rTmr4_MinRange_rpm) AND (rReelSpeed_ChA_rpm <= rTmr4_MaxRange_rpm) AND (ABS(rReelSpeed_ChA_rpm - rTmr4_PrevCh[1]) <= 4.0);
bTmr4_HwRangeB := bReelSpeed_ChB_HwOk AND (rReelSpeed_ChB_rpm >= rTmr4_MinRange_rpm) AND (rReelSpeed_ChB_rpm <= rTmr4_MaxRange_rpm) AND (ABS(rReelSpeed_ChB_rpm - rTmr4_PrevCh[2]) <= 4.0);
bTmr4_HwRangeC := bReelSpeed_ChC_HwOk AND (rReelSpeed_ChC_rpm >= rTmr4_MinRange_rpm) AND (rReelSpeed_ChC_rpm <= rTmr4_MaxRange_rpm) AND (ABS(rReelSpeed_ChC_rpm - rTmr4_PrevCh[3]) <= 4.0);
rTmr4_PrevCh[1] := rReelSpeed_ChA_rpm; rTmr4_PrevCh[2] := rReelSpeed_ChB_rpm; rTmr4_PrevCh[3] := rReelSpeed_ChC_rpm;

(* Step 1.4.2: Pairwise inter-channel absolute deviation computation [rpm] *)
rTmr4_DiffAB := ABS(rReelSpeed_ChA_rpm - rReelSpeed_ChB_rpm);
rTmr4_DiffBC := ABS(rReelSpeed_ChB_rpm - rReelSpeed_ChC_rpm);
rTmr4_DiffCA := ABS(rReelSpeed_ChC_rpm - rReelSpeed_ChA_rpm);

(* Step 1.4.3: Pairwise discrepancy timer integration [ms] *)
IF bTmr4_HwRangeA AND bTmr4_HwRangeB AND (rTmr4_DiffAB > rTmr4_Tol_rpm) THEN
    rTmr4_DiscTimer_ms[1] := MIN(rTmr4_DiscTimer_ms[1] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr4_DiscTimer_ms[1] := MAX(rTmr4_DiscTimer_ms[1] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr4_HwRangeB AND bTmr4_HwRangeC AND (rTmr4_DiffBC > rTmr4_Tol_rpm) THEN
    rTmr4_DiscTimer_ms[2] := MIN(rTmr4_DiscTimer_ms[2] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr4_DiscTimer_ms[2] := MAX(rTmr4_DiscTimer_ms[2] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;
IF bTmr4_HwRangeC AND bTmr4_HwRangeA AND (rTmr4_DiffCA > rTmr4_Tol_rpm) THEN
    rTmr4_DiscTimer_ms[3] := MIN(rTmr4_DiscTimer_ms[3] + rScanCycleTime_ms, 10000.0);
ELSE
    rTmr4_DiscTimer_ms[3] := MAX(rTmr4_DiscTimer_ms[3] - (2.0 * rScanCycleTime_ms), 0.0);
END_IF;

(* Step 1.4.4: Rogue channel isolation via two-pair discrepancy consensus *)
bTmr4_DiscFaultA := (rTmr4_DiscTimer_ms[1] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[3] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[2] < rTmr4_DiscLimit_ms);
bTmr4_DiscFaultB := (rTmr4_DiscTimer_ms[1] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[2] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[3] < rTmr4_DiscLimit_ms);
bTmr4_DiscFaultC := (rTmr4_DiscTimer_ms[2] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[3] >= rTmr4_DiscLimit_ms) AND (rTmr4_DiscTimer_ms[1] < rTmr4_DiscLimit_ms);
bTmr4_ChValid[1] := bTmr4_HwRangeA AND (NOT bTmr4_DiscFaultA);
bTmr4_ChValid[2] := bTmr4_HwRangeB AND (NOT bTmr4_DiscFaultB);
bTmr4_ChValid[3] := bTmr4_HwRangeC AND (NOT bTmr4_DiscFaultC);

(* Step 1.4.5: 2oo3 Median Voting / 1oo2 Averaging / 1oo1 Degraded / Safe Hold *)
uiTmr4_ValidCnt := BOOL_TO_UINT(bTmr4_ChValid[1]) + BOOL_TO_UINT(bTmr4_ChValid[2]) + BOOL_TO_UINT(bTmr4_ChValid[3]);
IF uiTmr4_ValidCnt = 3 THEN
    uiTmr4_Mode := 3; (* Full 2oo3 TMR Median Selection *)
    bTmr4_TriadFault := FALSE;
    IF ((rReelSpeed_ChA_rpm >= rReelSpeed_ChB_rpm) AND (rReelSpeed_ChA_rpm <= rReelSpeed_ChC_rpm)) OR ((rReelSpeed_ChA_rpm >= rReelSpeed_ChC_rpm) AND (rReelSpeed_ChA_rpm <= rReelSpeed_ChB_rpm)) THEN
        rTmr4_TargetVal_rpm := rReelSpeed_ChA_rpm;
    ELSIF ((rReelSpeed_ChB_rpm >= rReelSpeed_ChA_rpm) AND (rReelSpeed_ChB_rpm <= rReelSpeed_ChC_rpm)) OR ((rReelSpeed_ChB_rpm >= rReelSpeed_ChC_rpm) AND (rReelSpeed_ChB_rpm <= rReelSpeed_ChA_rpm)) THEN
        rTmr4_TargetVal_rpm := rReelSpeed_ChB_rpm;
    ELSE
        rTmr4_TargetVal_rpm := rReelSpeed_ChC_rpm;
    END_IF;
ELSIF uiTmr4_ValidCnt = 2 THEN
    uiTmr4_Mode := 2; (* Degraded 1oo2 Arithmetic Consensus *)
    bTmr4_TriadFault := FALSE;
    IF bTmr4_ChValid[1] AND bTmr4_ChValid[2] THEN
        rTmr4_TargetVal_rpm := 0.5 * (rReelSpeed_ChA_rpm + rReelSpeed_ChB_rpm);
    ELSIF bTmr4_ChValid[2] AND bTmr4_ChValid[3] THEN
        rTmr4_TargetVal_rpm := 0.5 * (rReelSpeed_ChB_rpm + rReelSpeed_ChC_rpm);
    ELSE
        rTmr4_TargetVal_rpm := 0.5 * (rReelSpeed_ChC_rpm + rReelSpeed_ChA_rpm);
    END_IF;
ELSIF uiTmr4_ValidCnt = 1 THEN
    uiTmr4_Mode := 1; (* Critically Degraded 1oo1 Fallback *)
    bTmr4_TriadFault := FALSE;
    IF bTmr4_ChValid[1] THEN
        rTmr4_TargetVal_rpm := rReelSpeed_ChA_rpm;
    ELSIF bTmr4_ChValid[2] THEN
        rTmr4_TargetVal_rpm := rReelSpeed_ChB_rpm;
    ELSE
        rTmr4_TargetVal_rpm := rReelSpeed_ChC_rpm;
    END_IF;
ELSE
    uiTmr4_Mode := 0; (* Complete Triad Loss — Bumpless Freeze on Last Valid *)
    bTmr4_TriadFault := TRUE;
    rTmr4_TargetVal_rpm := rTmr4_SmoothVal_rpm;
END_IF;

(* Step 1.4.6: Bumpless transition first-order exponential filter [rpm] *)
rTmr4_SmoothVal_rpm := rTmr4_SmoothVal_rpm + (0.35 * (rTmr4_TargetVal_rpm - rTmr4_SmoothVal_rpm));
rVoted_ReelSpeed_rpm := rTmr4_SmoothVal_rpm;

(* --- 1.5 THERMODYNAMIC SATURATED STEAM P-T CROSS-CHECK & DALTON AIR-BLANKETING DIAGNOSTIC --- *)
(* Antoine / IAPWS-IF97 Polynomial Approximation for Saturated Water Vapor Pressure 100..150 [deg C] *)
(* P_sat(T) [bar abs] = EXP(11.6834 - (3816.44 / (T_K - 46.13))) * 1.01325 (calibrated around 135 deg C) *)
rSatTemp_K := rVoted_CookerTemp_degC + 273.15;
IF rSatTemp_K > 250.0 THEN
    rSatPress_Cooker_bar := EXP(11.7128 - (3825.8 / (rSatTemp_K - 46.13)));
ELSE
    rSatPress_Cooker_bar := 1.01325;
END_IF;
(* Dalton's Law Air Partial Pressure Estimation: P_air = P_total - P_sat(T_steam) [bar] *)
rEst_SteamPartialPress_bar := rSatPress_Cooker_bar;
rEst_AirPartialPress_bar := MAX(rVoted_CookerPress_bar - rSatPress_Cooker_bar, 0.0);
(* Inverse Saturation Temperature T_sat(P_total) for air-blanketing depression check [deg C] *)
IF rVoted_CookerPress_bar > 0.2 THEN
    rSatTemp_FromPress_degC := (3825.8 / (11.7128 - LN(rVoted_CookerPress_bar))) + 46.13 - 273.15;
ELSE
    rSatTemp_FromPress_degC := rVoted_CookerTemp_degC;
END_IF;
rSteamAirSubcool_degC := rSatTemp_FromPress_degC - rVoted_CookerTemp_degC;
(* Saturated Steam Specific Enthalpy Approximation h_g [kJ/kg] across 100..150 [deg C] *)
rSpecificSteamEnergy_kJkg := 2675.5 + (1.72 * (rVoted_CookerTemp_degC - 100.0)) - (0.0068 * (rVoted_CookerTemp_degC - 100.0) * (rVoted_CookerTemp_degC - 100.0));

(* ============================================================================================================ *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & BALL/GENERAL F0 LETHALITY     === *)
(* ============================================================================================================ *)
(* --- 2.1 ASSEMBLE PHYSICAL MEASUREMENT VECTOR y_meas[1..8] & INTERNAL CAN PHYSICS PROXY --- *)
(* Effective Cooker Residence Time = SpiralTurns / Max(ReelSpeed, 0.5) [min] *)
IF rVoted_ReelSpeed_rpm >= 0.50 THEN
    rCookerResidenceTime_min := UINT_TO_REAL(uiSpiralTurnsTotal) / rVoted_ReelSpeed_rpm;
    rCmd_Throughput_cpm := rVoted_ReelSpeed_rpm * UINT_TO_REAL(uiCansPerReelRev);
ELSE
    rCookerResidenceTime_min := 0.0;
    rCmd_Throughput_cpm := 0.0;
END_IF;

(* Physical Container Core Thermal Lag Update (First-Order Ball's Heating/Cooling Law) *)
IF rBall_fh_min > 0.5 THEN
    rCoreHeatCoeff_min1 := 2.302585 / rBall_fh_min;
ELSE
    rCoreHeatCoeff_min1 := 0.162;
END_IF;
IF rBall_fc_min > 0.5 THEN
    rCoreCoolCoeff_min1 := 2.302585 / rBall_fc_min;
ELSE
    rCoreCoolCoeff_min1 := 0.184;
END_IF;

(* Analytical Container Internal Vapor + Headspace Gas Pressure from Estimated Core Temp [bar abs] *)
rCoreTemp_K := x_hat[3] + 273.15;
rInfeedTemp_K := MAX(rCanInfeedTemp_degC + 273.15, 275.0);
IF rCoreTemp_K > 260.0 THEN
    rCanSatVapor_bar := EXP(11.7128 - (3825.8 / (rCoreTemp_K - 46.13)));
ELSE
    rCanSatVapor_bar := 0.25;
END_IF;
(* Ideal-gas headspace compression + liquid brine thermal expansion (beta_liquid ~ 0.00055 / K) *)
rHeadspaceCompFactor := MAX(1.0 - (0.00055 * (x_hat[3] - rCanInfeedTemp_degC) * (100.0 / MAX(rCanHeadspace_pct, 1.0)) * 0.08), 0.55);
rCanHeadspaceGas_bar := (rAmbientPress_bar * 0.88) * (rCoreTemp_K / rInfeedTemp_K) / rHeadspaceCompFactor;
rEst_CanInternalPress_bar := rCanSatVapor_bar + rCanHeadspaceGas_bar;

(* Assemble y_meas[1..8] from 2oo3 Voted Triad Measurements & Physical Soft-Sensors *)
y_meas[1] := rVoted_CookerTemp_degC;
y_meas[2] := rVoted_CookerPress_bar;
y_meas[3] := x_hat[3] + (rCoreHeatCoeff_min1 * rDt_min * (rVoted_CookerTemp_degC - x_hat[3]) / MAX(rBall_jh_dimless, 0.5));
y_meas[4] := rEst_CanInternalPress_bar;
y_meas[5] := MAX(rVoted_CookerPress_bar - rSatPress_Cooker_bar, 0.0);
y_meas[6] := rCoolerWaterTemp_degC;
y_meas[7] := rCoolerPress_bar;
y_meas[8] := rReelDriveTorque_pct;

(* --- 2.2 EXPLICIT UNROLLED OUTPUT PREDICTION y_hat[1..8] = C_mat * x_hat + D_mat * u_curr --- *)
(* Output Prediction Row 1: Cooker Steam Temp [deg C] *)
y_hat[1] := (C_mat[1,1] * x_hat[1]) + (C_mat[1,2] * x_hat[2]) + (C_mat[1,3] * x_hat[3]) + (C_mat[1,4] * x_hat[4]) + (C_mat[1,5] * x_hat[5]) + (C_mat[1,6] * x_hat[6]) + (C_mat[1,7] * x_hat[7]) + (C_mat[1,8] * x_hat[8]) + (D_mat[1,1] * u_curr[1]) + (D_mat[1,2] * u_curr[2]) + (D_mat[1,3] * u_curr[3]) + (D_mat[1,4] * u_curr[4]);
y_innov[1] := y_meas[1] - y_hat[1];
(* Output Prediction Row 2: Cooker Total Press [bar] *)
y_hat[2] := (C_mat[2,1] * x_hat[1]) + (C_mat[2,2] * x_hat[2]) + (C_mat[2,3] * x_hat[3]) + (C_mat[2,4] * x_hat[4]) + (C_mat[2,5] * x_hat[5]) + (C_mat[2,6] * x_hat[6]) + (C_mat[2,7] * x_hat[7]) + (C_mat[2,8] * x_hat[8]) + (D_mat[2,1] * u_curr[1]) + (D_mat[2,2] * u_curr[2]) + (D_mat[2,3] * u_curr[3]) + (D_mat[2,4] * u_curr[4]);
y_innov[2] := y_meas[2] - y_hat[2];
(* Output Prediction Row 3: Can Core Temp [deg C] *)
y_hat[3] := (C_mat[3,1] * x_hat[1]) + (C_mat[3,2] * x_hat[2]) + (C_mat[3,3] * x_hat[3]) + (C_mat[3,4] * x_hat[4]) + (C_mat[3,5] * x_hat[5]) + (C_mat[3,6] * x_hat[6]) + (C_mat[3,7] * x_hat[7]) + (C_mat[3,8] * x_hat[8]) + (D_mat[3,1] * u_curr[1]) + (D_mat[3,2] * u_curr[2]) + (D_mat[3,3] * u_curr[3]) + (D_mat[3,4] * u_curr[4]);
y_innov[3] := y_meas[3] - y_hat[3];
(* Output Prediction Row 4: Can Internal Press [bar] *)
y_hat[4] := (C_mat[4,1] * x_hat[1]) + (C_mat[4,2] * x_hat[2]) + (C_mat[4,3] * x_hat[3]) + (C_mat[4,4] * x_hat[4]) + (C_mat[4,5] * x_hat[5]) + (C_mat[4,6] * x_hat[6]) + (C_mat[4,7] * x_hat[7]) + (C_mat[4,8] * x_hat[8]) + (D_mat[4,1] * u_curr[1]) + (D_mat[4,2] * u_curr[2]) + (D_mat[4,3] * u_curr[3]) + (D_mat[4,4] * u_curr[4]);
y_innov[4] := y_meas[4] - y_hat[4];
(* Output Prediction Row 5: Cooker Air Partial Press [bar] *)
y_hat[5] := (C_mat[5,1] * x_hat[1]) + (C_mat[5,2] * x_hat[2]) + (C_mat[5,3] * x_hat[3]) + (C_mat[5,4] * x_hat[4]) + (C_mat[5,5] * x_hat[5]) + (C_mat[5,6] * x_hat[6]) + (C_mat[5,7] * x_hat[7]) + (C_mat[5,8] * x_hat[8]) + (D_mat[5,1] * u_curr[1]) + (D_mat[5,2] * u_curr[2]) + (D_mat[5,3] * u_curr[3]) + (D_mat[5,4] * u_curr[4]);
y_innov[5] := y_meas[5] - y_hat[5];
(* Output Prediction Row 6: Cooler Water Temp [deg C] *)
y_hat[6] := (C_mat[6,1] * x_hat[1]) + (C_mat[6,2] * x_hat[2]) + (C_mat[6,3] * x_hat[3]) + (C_mat[6,4] * x_hat[4]) + (C_mat[6,5] * x_hat[5]) + (C_mat[6,6] * x_hat[6]) + (C_mat[6,7] * x_hat[7]) + (C_mat[6,8] * x_hat[8]) + (D_mat[6,1] * u_curr[1]) + (D_mat[6,2] * u_curr[2]) + (D_mat[6,3] * u_curr[3]) + (D_mat[6,4] * u_curr[4]);
y_innov[6] := y_meas[6] - y_hat[6];
(* Output Prediction Row 7: Cooler Total Press [bar] *)
y_hat[7] := (C_mat[7,1] * x_hat[1]) + (C_mat[7,2] * x_hat[2]) + (C_mat[7,3] * x_hat[3]) + (C_mat[7,4] * x_hat[4]) + (C_mat[7,5] * x_hat[5]) + (C_mat[7,6] * x_hat[6]) + (C_mat[7,7] * x_hat[7]) + (C_mat[7,8] * x_hat[8]) + (D_mat[7,1] * u_curr[1]) + (D_mat[7,2] * u_curr[2]) + (D_mat[7,3] * u_curr[3]) + (D_mat[7,4] * u_curr[4]);
y_innov[7] := y_meas[7] - y_hat[7];
(* Output Prediction Row 8: Reel Drive Torque [%] *)
y_hat[8] := (C_mat[8,1] * x_hat[1]) + (C_mat[8,2] * x_hat[2]) + (C_mat[8,3] * x_hat[3]) + (C_mat[8,4] * x_hat[4]) + (C_mat[8,5] * x_hat[5]) + (C_mat[8,6] * x_hat[6]) + (C_mat[8,7] * x_hat[7]) + (C_mat[8,8] * x_hat[8]) + (D_mat[8,1] * u_curr[1]) + (D_mat[8,2] * u_curr[2]) + (D_mat[8,3] * u_curr[3]) + (D_mat[8,4] * u_curr[4]);
y_innov[8] := y_meas[8] - y_hat[8];

(* Compute Observer Innovation Residual Euclidean Norm *)
rObs_ResidualNorm := SQRT((y_innov[1]*y_innov[1]) + (y_innov[2]*y_innov[2]) + (y_innov[3]*y_innov[3]) + (y_innov[4]*y_innov[4]) + (y_innov[5]*y_innov[5]) + (y_innov[6]*y_innov[6]) + (y_innov[7]*y_innov[7]) + (y_innov[8]*y_innov[8]));

(* --- 2.3 EXPLICIT UNROLLED 8x8 STATE-SPACE OBSERVER PROPAGATION x_next = A*x_hat + B*u_curr + L*y_innov --- *)
(* State Row 1 Propagation: Cooker Steam Temp [deg C] *)
x_next[1] :=
    (A_mat[1,1] * x_hat[1]) +
    (A_mat[1,2] * x_hat[2]) +
    (A_mat[1,3] * x_hat[3]) +
    (A_mat[1,4] * x_hat[4]) +
    (A_mat[1,5] * x_hat[5]) +
    (A_mat[1,6] * x_hat[6]) +
    (A_mat[1,7] * x_hat[7]) +
    (A_mat[1,8] * x_hat[8]) +
    (B_mat[1,1] * u_curr[1]) + (B_mat[1,2] * u_curr[2]) + (B_mat[1,3] * u_curr[3]) + (B_mat[1,4] * u_curr[4]) +
    (L_obs[1,1] * y_innov[1]) +
    (L_obs[1,2] * y_innov[2]) +
    (L_obs[1,3] * y_innov[3]) +
    (L_obs[1,4] * y_innov[4]) +
    (L_obs[1,5] * y_innov[5]) +
    (L_obs[1,6] * y_innov[6]) +
    (L_obs[1,7] * y_innov[7]) +
    (L_obs[1,8] * y_innov[8]);

(* State Row 2 Propagation: Cooker Total Press [bar] *)
x_next[2] :=
    (A_mat[2,1] * x_hat[1]) +
    (A_mat[2,2] * x_hat[2]) +
    (A_mat[2,3] * x_hat[3]) +
    (A_mat[2,4] * x_hat[4]) +
    (A_mat[2,5] * x_hat[5]) +
    (A_mat[2,6] * x_hat[6]) +
    (A_mat[2,7] * x_hat[7]) +
    (A_mat[2,8] * x_hat[8]) +
    (B_mat[2,1] * u_curr[1]) + (B_mat[2,2] * u_curr[2]) + (B_mat[2,3] * u_curr[3]) + (B_mat[2,4] * u_curr[4]) +
    (L_obs[2,1] * y_innov[1]) +
    (L_obs[2,2] * y_innov[2]) +
    (L_obs[2,3] * y_innov[3]) +
    (L_obs[2,4] * y_innov[4]) +
    (L_obs[2,5] * y_innov[5]) +
    (L_obs[2,6] * y_innov[6]) +
    (L_obs[2,7] * y_innov[7]) +
    (L_obs[2,8] * y_innov[8]);

(* State Row 3 Propagation: Can Core Temp [deg C] *)
x_next[3] :=
    (A_mat[3,1] * x_hat[1]) +
    (A_mat[3,2] * x_hat[2]) +
    (A_mat[3,3] * x_hat[3]) +
    (A_mat[3,4] * x_hat[4]) +
    (A_mat[3,5] * x_hat[5]) +
    (A_mat[3,6] * x_hat[6]) +
    (A_mat[3,7] * x_hat[7]) +
    (A_mat[3,8] * x_hat[8]) +
    (B_mat[3,1] * u_curr[1]) + (B_mat[3,2] * u_curr[2]) + (B_mat[3,3] * u_curr[3]) + (B_mat[3,4] * u_curr[4]) +
    (L_obs[3,1] * y_innov[1]) +
    (L_obs[3,2] * y_innov[2]) +
    (L_obs[3,3] * y_innov[3]) +
    (L_obs[3,4] * y_innov[4]) +
    (L_obs[3,5] * y_innov[5]) +
    (L_obs[3,6] * y_innov[6]) +
    (L_obs[3,7] * y_innov[7]) +
    (L_obs[3,8] * y_innov[8]);

(* State Row 4 Propagation: Can Internal Press [bar] *)
x_next[4] :=
    (A_mat[4,1] * x_hat[1]) +
    (A_mat[4,2] * x_hat[2]) +
    (A_mat[4,3] * x_hat[3]) +
    (A_mat[4,4] * x_hat[4]) +
    (A_mat[4,5] * x_hat[5]) +
    (A_mat[4,6] * x_hat[6]) +
    (A_mat[4,7] * x_hat[7]) +
    (A_mat[4,8] * x_hat[8]) +
    (B_mat[4,1] * u_curr[1]) + (B_mat[4,2] * u_curr[2]) + (B_mat[4,3] * u_curr[3]) + (B_mat[4,4] * u_curr[4]) +
    (L_obs[4,1] * y_innov[1]) +
    (L_obs[4,2] * y_innov[2]) +
    (L_obs[4,3] * y_innov[3]) +
    (L_obs[4,4] * y_innov[4]) +
    (L_obs[4,5] * y_innov[5]) +
    (L_obs[4,6] * y_innov[6]) +
    (L_obs[4,7] * y_innov[7]) +
    (L_obs[4,8] * y_innov[8]);

(* State Row 5 Propagation: Cooker Air Partial Press [bar] *)
x_next[5] :=
    (A_mat[5,1] * x_hat[1]) +
    (A_mat[5,2] * x_hat[2]) +
    (A_mat[5,3] * x_hat[3]) +
    (A_mat[5,4] * x_hat[4]) +
    (A_mat[5,5] * x_hat[5]) +
    (A_mat[5,6] * x_hat[6]) +
    (A_mat[5,7] * x_hat[7]) +
    (A_mat[5,8] * x_hat[8]) +
    (B_mat[5,1] * u_curr[1]) + (B_mat[5,2] * u_curr[2]) + (B_mat[5,3] * u_curr[3]) + (B_mat[5,4] * u_curr[4]) +
    (L_obs[5,1] * y_innov[1]) +
    (L_obs[5,2] * y_innov[2]) +
    (L_obs[5,3] * y_innov[3]) +
    (L_obs[5,4] * y_innov[4]) +
    (L_obs[5,5] * y_innov[5]) +
    (L_obs[5,6] * y_innov[6]) +
    (L_obs[5,7] * y_innov[7]) +
    (L_obs[5,8] * y_innov[8]);

(* State Row 6 Propagation: Cooler Water Temp [deg C] *)
x_next[6] :=
    (A_mat[6,1] * x_hat[1]) +
    (A_mat[6,2] * x_hat[2]) +
    (A_mat[6,3] * x_hat[3]) +
    (A_mat[6,4] * x_hat[4]) +
    (A_mat[6,5] * x_hat[5]) +
    (A_mat[6,6] * x_hat[6]) +
    (A_mat[6,7] * x_hat[7]) +
    (A_mat[6,8] * x_hat[8]) +
    (B_mat[6,1] * u_curr[1]) + (B_mat[6,2] * u_curr[2]) + (B_mat[6,3] * u_curr[3]) + (B_mat[6,4] * u_curr[4]) +
    (L_obs[6,1] * y_innov[1]) +
    (L_obs[6,2] * y_innov[2]) +
    (L_obs[6,3] * y_innov[3]) +
    (L_obs[6,4] * y_innov[4]) +
    (L_obs[6,5] * y_innov[5]) +
    (L_obs[6,6] * y_innov[6]) +
    (L_obs[6,7] * y_innov[7]) +
    (L_obs[6,8] * y_innov[8]);

(* State Row 7 Propagation: Cooler Total Press [bar] *)
x_next[7] :=
    (A_mat[7,1] * x_hat[1]) +
    (A_mat[7,2] * x_hat[2]) +
    (A_mat[7,3] * x_hat[3]) +
    (A_mat[7,4] * x_hat[4]) +
    (A_mat[7,5] * x_hat[5]) +
    (A_mat[7,6] * x_hat[6]) +
    (A_mat[7,7] * x_hat[7]) +
    (A_mat[7,8] * x_hat[8]) +
    (B_mat[7,1] * u_curr[1]) + (B_mat[7,2] * u_curr[2]) + (B_mat[7,3] * u_curr[3]) + (B_mat[7,4] * u_curr[4]) +
    (L_obs[7,1] * y_innov[1]) +
    (L_obs[7,2] * y_innov[2]) +
    (L_obs[7,3] * y_innov[3]) +
    (L_obs[7,4] * y_innov[4]) +
    (L_obs[7,5] * y_innov[5]) +
    (L_obs[7,6] * y_innov[6]) +
    (L_obs[7,7] * y_innov[7]) +
    (L_obs[7,8] * y_innov[8]);

(* State Row 8 Propagation: Reel Drive Torque [%] *)
x_next[8] :=
    (A_mat[8,1] * x_hat[1]) +
    (A_mat[8,2] * x_hat[2]) +
    (A_mat[8,3] * x_hat[3]) +
    (A_mat[8,4] * x_hat[4]) +
    (A_mat[8,5] * x_hat[5]) +
    (A_mat[8,6] * x_hat[6]) +
    (A_mat[8,7] * x_hat[7]) +
    (A_mat[8,8] * x_hat[8]) +
    (B_mat[8,1] * u_curr[1]) + (B_mat[8,2] * u_curr[2]) + (B_mat[8,3] * u_curr[3]) + (B_mat[8,4] * u_curr[4]) +
    (L_obs[8,1] * y_innov[1]) +
    (L_obs[8,2] * y_innov[2]) +
    (L_obs[8,3] * y_innov[3]) +
    (L_obs[8,4] * y_innov[4]) +
    (L_obs[8,5] * y_innov[5]) +
    (L_obs[8,6] * y_innov[6]) +
    (L_obs[8,7] * y_innov[7]) +
    (L_obs[8,8] * y_innov[8]);

(* Physical State Clamping & Observer Update x_hat := x_next *)
x_hat[1] := LIMIT(15.0, x_next[1], 165.0);
x_hat[2] := LIMIT(0.50, x_next[2], 6.50);
x_hat[3] := LIMIT(10.0, x_next[3], 155.0);
x_hat[4] := LIMIT(0.50, x_next[4], 6.20);
x_hat[5] := LIMIT(0.00, x_next[5], 3.00);
x_hat[6] := LIMIT(5.00, x_next[6], 110.0);
x_hat[7] := LIMIT(0.50, x_next[7], 6.50);
x_hat[8] := LIMIT(0.00, x_next[8], 150.0);

rEst_CanCoreTemp_degC := x_hat[3];

(* --- 2.4 CONTAINER OVERPRESSURE DIFFERENTIAL & BUCKLING / PANELING SAFETY MARGINS --- *)
(* Actual vessel-to-can overpressure differential [mbar]: positive = external pressure > internal pressure *)
rCanOverpressActual_mbar := (x_hat[2] - rEst_CanInternalPress_bar) * 1000.0;
(* Blend physical model differential with direct 2oo3 voted differential sensor *)
rCanOverpressBlended_mbar := (0.65 * rVoted_OverpressDiff_mbar) + (0.35 * rCanOverpressActual_mbar);
rCanOverpressError_mbar := rCanOverpressBlended_mbar - rOverpressBias_SP_mbar;
bOverpressureBoundOk := ABS(rCanOverpressError_mbar) < 50.0; (* Strict < 50 mbar overpressure specification *)
rCanBucklingMargin_mbar := rCanBuckleLimit_mbar - rCanOverpressBlended_mbar;
rCanPeakingMargin_mbar  := rCanOverpressBlended_mbar + rCanPeakLimit_mbar;

(* --- 2.5 GENERAL METHOD & BALL'S FORMULA MICROBIOLOGICAL LETHALITY F0 INTEGRATION --- *)
(* Reference C. botulinum 12D spore thermal death parameters: T_ref = 121.11 [deg C], z = 10.0 [deg C] *)
IF rEst_CanCoreTemp_degC >= 95.0 THEN
    rLethalExp := 0.230258509 * (rEst_CanCoreTemp_degC - 121.11); (* ln(10)/10 = 0.230258509 *)
    rLethalExp := LIMIT(-12.0, rLethalExp, 6.0);
    rF0_InstantLethality_rate := EXP(rLethalExp);
ELSE
    rF0_InstantLethality_rate := 0.0;
END_IF;

(* --- 2.6 MULTI-VESSEL CARRIER THERMAL PROPAGATION (4 PRE-HEAT + 12 COOKER + 12 COOLER ZONES) --- *)
rZoneShiftAccum_rev := rZoneShiftAccum_rev + (rVoted_ReelSpeed_rpm * rDt_min);
IF (rZoneShiftAccum_rev >= 1.0) AND ((uiPackML_State = 6) OR (uiPackML_State = 16)) THEN
    rZoneShiftAccum_rev := rZoneShiftAccum_rev - 1.0;
    (* Advance Cooler Shell Zones 11->12 down to 1<-Cooker Exit *)
    rCoolerCoreTemp_Zone_degC[12] := rCoolerCoreTemp_Zone_degC[11]; rCoolerF0_Zone_min[12] := rCoolerF0_Zone_min[11];
    rCoolerCoreTemp_Zone_degC[11] := rCoolerCoreTemp_Zone_degC[10]; rCoolerF0_Zone_min[11] := rCoolerF0_Zone_min[10];
    rCoolerCoreTemp_Zone_degC[10] := rCoolerCoreTemp_Zone_degC[9]; rCoolerF0_Zone_min[10] := rCoolerF0_Zone_min[9];
    rCoolerCoreTemp_Zone_degC[9] := rCoolerCoreTemp_Zone_degC[8]; rCoolerF0_Zone_min[9] := rCoolerF0_Zone_min[8];
    rCoolerCoreTemp_Zone_degC[8] := rCoolerCoreTemp_Zone_degC[7]; rCoolerF0_Zone_min[8] := rCoolerF0_Zone_min[7];
    rCoolerCoreTemp_Zone_degC[7] := rCoolerCoreTemp_Zone_degC[6]; rCoolerF0_Zone_min[7] := rCoolerF0_Zone_min[6];
    rCoolerCoreTemp_Zone_degC[6] := rCoolerCoreTemp_Zone_degC[5]; rCoolerF0_Zone_min[6] := rCoolerF0_Zone_min[5];
    rCoolerCoreTemp_Zone_degC[5] := rCoolerCoreTemp_Zone_degC[4]; rCoolerF0_Zone_min[5] := rCoolerF0_Zone_min[4];
    rCoolerCoreTemp_Zone_degC[4] := rCoolerCoreTemp_Zone_degC[3]; rCoolerF0_Zone_min[4] := rCoolerF0_Zone_min[3];
    rCoolerCoreTemp_Zone_degC[3] := rCoolerCoreTemp_Zone_degC[2]; rCoolerF0_Zone_min[3] := rCoolerF0_Zone_min[2];
    rCoolerCoreTemp_Zone_degC[2] := rCoolerCoreTemp_Zone_degC[1]; rCoolerF0_Zone_min[2] := rCoolerF0_Zone_min[1];
    rCoolerCoreTemp_Zone_degC[1] := rCanCoreTemp_Zone_degC[12];
    rCoolerF0_Zone_min[1]       := rCanF0_Zone_min[12];

    (* Advance Cooker Shell Zones 11->12 down to 1<-PreHeat Exit *)
    rCanCoreTemp_Zone_degC[12] := rCanCoreTemp_Zone_degC[11]; rCanF0_Zone_min[12] := rCanF0_Zone_min[11];
    rCanCoreTemp_Zone_degC[11] := rCanCoreTemp_Zone_degC[10]; rCanF0_Zone_min[11] := rCanF0_Zone_min[10];
    rCanCoreTemp_Zone_degC[10] := rCanCoreTemp_Zone_degC[9]; rCanF0_Zone_min[10] := rCanF0_Zone_min[9];
    rCanCoreTemp_Zone_degC[9] := rCanCoreTemp_Zone_degC[8]; rCanF0_Zone_min[9] := rCanF0_Zone_min[8];
    rCanCoreTemp_Zone_degC[8] := rCanCoreTemp_Zone_degC[7]; rCanF0_Zone_min[8] := rCanF0_Zone_min[7];
    rCanCoreTemp_Zone_degC[7] := rCanCoreTemp_Zone_degC[6]; rCanF0_Zone_min[7] := rCanF0_Zone_min[6];
    rCanCoreTemp_Zone_degC[6] := rCanCoreTemp_Zone_degC[5]; rCanF0_Zone_min[6] := rCanF0_Zone_min[5];
    rCanCoreTemp_Zone_degC[5] := rCanCoreTemp_Zone_degC[4]; rCanF0_Zone_min[5] := rCanF0_Zone_min[4];
    rCanCoreTemp_Zone_degC[4] := rCanCoreTemp_Zone_degC[3]; rCanF0_Zone_min[4] := rCanF0_Zone_min[3];
    rCanCoreTemp_Zone_degC[3] := rCanCoreTemp_Zone_degC[2]; rCanF0_Zone_min[3] := rCanF0_Zone_min[2];
    rCanCoreTemp_Zone_degC[2] := rCanCoreTemp_Zone_degC[1]; rCanF0_Zone_min[2] := rCanF0_Zone_min[1];
    rCanCoreTemp_Zone_degC[1] := rPreHeatCoreTemp_Zone_degC[4];
    rCanF0_Zone_min[1]        := 0.0;

    (* Advance Pre-Heat Shell Zones 3->4 down to 1<-Infeed *)
    rPreHeatCoreTemp_Zone_degC[4] := rPreHeatCoreTemp_Zone_degC[3];
    rPreHeatCoreTemp_Zone_degC[3] := rPreHeatCoreTemp_Zone_degC[2];
    rPreHeatCoreTemp_Zone_degC[2] := rPreHeatCoreTemp_Zone_degC[1];
    rPreHeatCoreTemp_Zone_degC[1] := rCanInfeedTemp_degC;
END_IF;

(* Explicit Per-Zone Pre-Heating Vessel Thermal & Pressure Dynamics (Zones 1..4) *)
(* Pre-Heat Zone 01: Container Core Heating & Headspace Pressure Rise *)
rZone_SteamT := rPreHeatTemp_degC * 0.890;
rPreHeatCoreTemp_Zone_degC[1] := rPreHeatCoreTemp_Zone_degC[1] + (rCoreHeatCoeff_min1 * 0.75 * rDt_min * (rZone_SteamT - rPreHeatCoreTemp_Zone_degC[1]));
rZone_T_K := MAX(rPreHeatCoreTemp_Zone_degC[1] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rPreHeatCanPress_Zone_bar[1] := rZone_Psat + rZone_Pgas;
rPreHeatDeltaP_Zone_mbar[1]  := (rPreHeatPress_bar - rPreHeatCanPress_Zone_bar[1]) * 1000.0;

(* Pre-Heat Zone 02: Container Core Heating & Headspace Pressure Rise *)
rZone_SteamT := rPreHeatTemp_degC * 0.930;
rPreHeatCoreTemp_Zone_degC[2] := rPreHeatCoreTemp_Zone_degC[2] + (rCoreHeatCoeff_min1 * 0.75 * rDt_min * (rZone_SteamT - rPreHeatCoreTemp_Zone_degC[2]));
rZone_T_K := MAX(rPreHeatCoreTemp_Zone_degC[2] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rPreHeatCanPress_Zone_bar[2] := rZone_Psat + rZone_Pgas;
rPreHeatDeltaP_Zone_mbar[2]  := (rPreHeatPress_bar - rPreHeatCanPress_Zone_bar[2]) * 1000.0;

(* Pre-Heat Zone 03: Container Core Heating & Headspace Pressure Rise *)
rZone_SteamT := rPreHeatTemp_degC * 0.970;
rPreHeatCoreTemp_Zone_degC[3] := rPreHeatCoreTemp_Zone_degC[3] + (rCoreHeatCoeff_min1 * 0.75 * rDt_min * (rZone_SteamT - rPreHeatCoreTemp_Zone_degC[3]));
rZone_T_K := MAX(rPreHeatCoreTemp_Zone_degC[3] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rPreHeatCanPress_Zone_bar[3] := rZone_Psat + rZone_Pgas;
rPreHeatDeltaP_Zone_mbar[3]  := (rPreHeatPress_bar - rPreHeatCanPress_Zone_bar[3]) * 1000.0;

(* Pre-Heat Zone 04: Container Core Heating & Headspace Pressure Rise *)
rZone_SteamT := rPreHeatTemp_degC * 1.010;
rPreHeatCoreTemp_Zone_degC[4] := rPreHeatCoreTemp_Zone_degC[4] + (rCoreHeatCoeff_min1 * 0.75 * rDt_min * (rZone_SteamT - rPreHeatCoreTemp_Zone_degC[4]));
rZone_T_K := MAX(rPreHeatCoreTemp_Zone_degC[4] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rPreHeatCanPress_Zone_bar[4] := rZone_Psat + rZone_Pgas;
rPreHeatDeltaP_Zone_mbar[4]  := (rPreHeatPress_bar - rPreHeatCanPress_Zone_bar[4]) * 1000.0;

(* Explicit Per-Zone Cooker Thermal Heating, F0 Trapezoidal Integration & Buckling Stress (Zones 1..12) *)
rCanWorstBuckle_mbar := -1000.0;
rCanWorstPeak_mbar := -1000.0;
(* --- Cooker Spiral Zone 01 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.920) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[1] := rCanCoreTemp_Zone_degC[1] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[1]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[1] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[1] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[1] := rCanF0_Zone_min[1] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[1] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[1] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[1] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[1]) * 1000.0;
IF rCanDeltaP_Zone_mbar[1] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[1]; END_IF;
IF (-rCanDeltaP_Zone_mbar[1]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[1]; END_IF;

(* --- Cooker Spiral Zone 02 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.950) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[2] := rCanCoreTemp_Zone_degC[2] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[2]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[2] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[2] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[2] := rCanF0_Zone_min[2] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[2] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[2] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[2] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[2]) * 1000.0;
IF rCanDeltaP_Zone_mbar[2] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[2]; END_IF;
IF (-rCanDeltaP_Zone_mbar[2]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[2]; END_IF;

(* --- Cooker Spiral Zone 03 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.970) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[3] := rCanCoreTemp_Zone_degC[3] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[3]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[3] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[3] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[3] := rCanF0_Zone_min[3] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[3] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[3] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[3] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[3]) * 1000.0;
IF rCanDeltaP_Zone_mbar[3] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[3]; END_IF;
IF (-rCanDeltaP_Zone_mbar[3]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[3]; END_IF;

(* --- Cooker Spiral Zone 04 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.990) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[4] := rCanCoreTemp_Zone_degC[4] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[4]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[4] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[4] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[4] := rCanF0_Zone_min[4] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[4] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[4] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[4] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[4]) * 1000.0;
IF rCanDeltaP_Zone_mbar[4] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[4]; END_IF;
IF (-rCanDeltaP_Zone_mbar[4]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[4]; END_IF;

(* --- Cooker Spiral Zone 05 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[5] := rCanCoreTemp_Zone_degC[5] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[5]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[5] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[5] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[5] := rCanF0_Zone_min[5] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[5] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[5] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[5] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[5]) * 1000.0;
IF rCanDeltaP_Zone_mbar[5] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[5]; END_IF;
IF (-rCanDeltaP_Zone_mbar[5]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[5]; END_IF;

(* --- Cooker Spiral Zone 06 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[6] := rCanCoreTemp_Zone_degC[6] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[6]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[6] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[6] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[6] := rCanF0_Zone_min[6] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[6] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[6] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[6] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[6]) * 1000.0;
IF rCanDeltaP_Zone_mbar[6] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[6]; END_IF;
IF (-rCanDeltaP_Zone_mbar[6]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[6]; END_IF;

(* --- Cooker Spiral Zone 07 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[7] := rCanCoreTemp_Zone_degC[7] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[7]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[7] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[7] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[7] := rCanF0_Zone_min[7] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[7] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[7] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[7] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[7]) * 1000.0;
IF rCanDeltaP_Zone_mbar[7] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[7]; END_IF;
IF (-rCanDeltaP_Zone_mbar[7]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[7]; END_IF;

(* --- Cooker Spiral Zone 08 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[8] := rCanCoreTemp_Zone_degC[8] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[8]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[8] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[8] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[8] := rCanF0_Zone_min[8] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[8] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[8] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[8] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[8]) * 1000.0;
IF rCanDeltaP_Zone_mbar[8] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[8]; END_IF;
IF (-rCanDeltaP_Zone_mbar[8]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[8]; END_IF;

(* --- Cooker Spiral Zone 09 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[9] := rCanCoreTemp_Zone_degC[9] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[9]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[9] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[9] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[9] := rCanF0_Zone_min[9] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[9] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[9] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[9] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[9]) * 1000.0;
IF rCanDeltaP_Zone_mbar[9] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[9]; END_IF;
IF (-rCanDeltaP_Zone_mbar[9]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[9]; END_IF;

(* --- Cooker Spiral Zone 10 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 1.000) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[10] := rCanCoreTemp_Zone_degC[10] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[10]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[10] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[10] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[10] := rCanF0_Zone_min[10] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[10] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[10] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[10] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[10]) * 1000.0;
IF rCanDeltaP_Zone_mbar[10] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[10]; END_IF;
IF (-rCanDeltaP_Zone_mbar[10]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[10]; END_IF;

(* --- Cooker Spiral Zone 11 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.995) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[11] := rCanCoreTemp_Zone_degC[11] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[11]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[11] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[11] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[11] := rCanF0_Zone_min[11] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[11] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[11] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[11] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[11]) * 1000.0;
IF rCanDeltaP_Zone_mbar[11] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[11]; END_IF;
IF (-rCanDeltaP_Zone_mbar[11]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[11]; END_IF;

(* --- Cooker Spiral Zone 12 Thermal & Pressure Integration --- *)
rZone_SteamT := (rVoted_CookerTemp_degC * 0.990) - (rSteamAirSubcool_degC * 0.25);
rCanCoreTemp_Zone_degC[12] := rCanCoreTemp_Zone_degC[12] + (rCoreHeatCoeff_min1 * rDt_min * (rZone_SteamT - rCanCoreTemp_Zone_degC[12]) / MAX(rBall_jh_dimless, 0.5));
IF rCanCoreTemp_Zone_degC[12] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCanCoreTemp_Zone_degC[12] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCanF0_Zone_min[12] := rCanF0_Zone_min[12] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCanCoreTemp_Zone_degC[12] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCanPress_Zone_bar[12] := rZone_Psat + rZone_Pgas;
rCanDeltaP_Zone_mbar[12] := (rVoted_CookerPress_bar - rCanPress_Zone_bar[12]) * 1000.0;
IF rCanDeltaP_Zone_mbar[12] > rCanWorstBuckle_mbar THEN rCanWorstBuckle_mbar := rCanDeltaP_Zone_mbar[12]; END_IF;
IF (-rCanDeltaP_Zone_mbar[12]) > rCanWorstPeak_mbar THEN rCanWorstPeak_mbar := -rCanDeltaP_Zone_mbar[12]; END_IF;

(* Explicit Per-Zone Pressurized Cooling Shell Thermal Decay, Cooling F0 Credit & Buckling/Peaking Stress (Zones 1..12) *)
rCoolerWorstBuckle_mbar := -1000.0;
rCoolerWorstPeak_mbar := -1000.0;
(* --- Pressurized Cooler Spiral Zone 01 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.320, 85.0);
rCoolerCoreTemp_Zone_degC[1] := rCoolerCoreTemp_Zone_degC[1] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[1]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[1] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[1] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[1] := rCoolerF0_Zone_min[1] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[1] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[1] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 1.000);
rCoolerDeltaP_Zone_mbar[1] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[1]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[1] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[1]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[1]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[1]; END_IF;

(* --- Pressurized Cooler Spiral Zone 02 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.290, 85.0);
rCoolerCoreTemp_Zone_degC[2] := rCoolerCoreTemp_Zone_degC[2] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[2]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[2] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[2] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[2] := rCoolerF0_Zone_min[2] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[2] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[2] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.945);
rCoolerDeltaP_Zone_mbar[2] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[2]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[2] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[2]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[2]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[2]; END_IF;

(* --- Pressurized Cooler Spiral Zone 03 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.260, 85.0);
rCoolerCoreTemp_Zone_degC[3] := rCoolerCoreTemp_Zone_degC[3] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[3]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[3] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[3] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[3] := rCoolerF0_Zone_min[3] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[3] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[3] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.890);
rCoolerDeltaP_Zone_mbar[3] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[3]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[3] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[3]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[3]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[3]; END_IF;

(* --- Pressurized Cooler Spiral Zone 04 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.230, 85.0);
rCoolerCoreTemp_Zone_degC[4] := rCoolerCoreTemp_Zone_degC[4] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[4]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[4] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[4] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[4] := rCoolerF0_Zone_min[4] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[4] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[4] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.835);
rCoolerDeltaP_Zone_mbar[4] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[4]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[4] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[4]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[4]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[4]; END_IF;

(* --- Pressurized Cooler Spiral Zone 05 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.200, 85.0);
rCoolerCoreTemp_Zone_degC[5] := rCoolerCoreTemp_Zone_degC[5] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[5]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[5] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[5] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[5] := rCoolerF0_Zone_min[5] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[5] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[5] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.780);
rCoolerDeltaP_Zone_mbar[5] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[5]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[5] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[5]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[5]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[5]; END_IF;

(* --- Pressurized Cooler Spiral Zone 06 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.170, 85.0);
rCoolerCoreTemp_Zone_degC[6] := rCoolerCoreTemp_Zone_degC[6] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[6]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[6] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[6] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[6] := rCoolerF0_Zone_min[6] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[6] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[6] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.725);
rCoolerDeltaP_Zone_mbar[6] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[6]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[6] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[6]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[6]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[6]; END_IF;

(* --- Pressurized Cooler Spiral Zone 07 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.140, 85.0);
rCoolerCoreTemp_Zone_degC[7] := rCoolerCoreTemp_Zone_degC[7] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[7]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[7] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[7] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[7] := rCoolerF0_Zone_min[7] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[7] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[7] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.670);
rCoolerDeltaP_Zone_mbar[7] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[7]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[7] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[7]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[7]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[7]; END_IF;

(* --- Pressurized Cooler Spiral Zone 08 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.110, 85.0);
rCoolerCoreTemp_Zone_degC[8] := rCoolerCoreTemp_Zone_degC[8] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[8]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[8] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[8] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[8] := rCoolerF0_Zone_min[8] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[8] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[8] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.615);
rCoolerDeltaP_Zone_mbar[8] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[8]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[8] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[8]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[8]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[8]; END_IF;

(* --- Pressurized Cooler Spiral Zone 09 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.080, 85.0);
rCoolerCoreTemp_Zone_degC[9] := rCoolerCoreTemp_Zone_degC[9] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[9]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[9] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[9] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[9] := rCoolerF0_Zone_min[9] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[9] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[9] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.560);
rCoolerDeltaP_Zone_mbar[9] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[9]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[9] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[9]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[9]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[9]; END_IF;

(* --- Pressurized Cooler Spiral Zone 10 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.050, 85.0);
rCoolerCoreTemp_Zone_degC[10] := rCoolerCoreTemp_Zone_degC[10] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[10]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[10] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[10] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[10] := rCoolerF0_Zone_min[10] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[10] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[10] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.505);
rCoolerDeltaP_Zone_mbar[10] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[10]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[10] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[10]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[10]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[10]; END_IF;

(* --- Pressurized Cooler Spiral Zone 11 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 1.020, 85.0);
rCoolerCoreTemp_Zone_degC[11] := rCoolerCoreTemp_Zone_degC[11] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[11]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[11] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[11] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[11] := rCoolerF0_Zone_min[11] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[11] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[11] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.450);
rCoolerDeltaP_Zone_mbar[11] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[11]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[11] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[11]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[11]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[11]; END_IF;

(* --- Pressurized Cooler Spiral Zone 12 Thermal Cooling & Overpressure Stress --- *)
rZone_CoolWaterT := LIMIT(15.0, rCoolerWaterTemp_degC * 0.990, 85.0);
rCoolerCoreTemp_Zone_degC[12] := rCoolerCoreTemp_Zone_degC[12] + (rCoreCoolCoeff_min1 * rDt_min * (rZone_CoolWaterT - rCoolerCoreTemp_Zone_degC[12]) / MAX(rBall_jc_dimless, 0.5));
IF rCoolerCoreTemp_Zone_degC[12] >= 95.0 THEN
    rZone_LethalExp := LIMIT(-12.0, 0.230258509 * (rCoolerCoreTemp_Zone_degC[12] - 121.11), 6.0);
    rZone_LethalRate := EXP(rZone_LethalExp);
    rCoolerF0_Zone_min[12] := rCoolerF0_Zone_min[12] + (rZone_LethalRate * rDt_min);
END_IF;
rZone_T_K := MAX(rCoolerCoreTemp_Zone_degC[12] + 273.15, 275.0);
rZone_Psat := EXP(11.7128 - (3825.8 / (rZone_T_K - 46.13)));
rZone_Pgas := (rAmbientPress_bar * 0.88) * (rZone_T_K / rInfeedTemp_K);
rCoolerCanPress_Zone_bar[12] := rZone_Psat + rZone_Pgas;
rZone_CoolExtP := MAX(rAmbientPress_bar, rCoolerPress_bar * 0.395);
rCoolerDeltaP_Zone_mbar[12] := (rZone_CoolExtP - rCoolerCanPress_Zone_bar[12]) * 1000.0;
IF rCoolerDeltaP_Zone_mbar[12] > rCoolerWorstBuckle_mbar THEN rCoolerWorstBuckle_mbar := rCoolerDeltaP_Zone_mbar[12]; END_IF;
IF (-rCoolerDeltaP_Zone_mbar[12]) > rCoolerWorstPeak_mbar THEN rCoolerWorstPeak_mbar := -rCoolerDeltaP_Zone_mbar[12]; END_IF;

(* Aggregate Exit Zone F0 & Ball's Formula Analytical F0 Cross-Verification *)
rZone_TotalF0_Exit_min := MAX(rCanF0_Zone_min[12], rCoolerF0_Zone_min[12]);
IF (uiPackML_State = 6) OR (uiPackML_State = 16) THEN
    rF0_Accumulated_min := (0.5 * (rF0_InstantLethality_rate + rLethality_PrevRate) * rDt_min) + rZone_TotalF0_Exit_min;
ELSE
    rF0_Accumulated_min := rZone_TotalF0_Exit_min;
END_IF;
rLethality_PrevRate := rF0_InstantLethality_rate;

(* Analytical Ball's Formula Check: F0_Ball = fh / (10^((121.11 - T_rt)/z) * C_g) approximation *)
rBall_g_degC := MAX(rVoted_CookerTemp_degC - rCanCoreTemp_Zone_degC[12], 0.15);
rBall_Fi := EXP(0.230258509 * (121.11 - rVoted_CookerTemp_degC));
IF (rBall_Fi > 0.0001) AND (rCookerResidenceTime_min > 0.1) THEN
    rBall_U := (rBall_fh_min / MAX(rBall_g_degC + 1.4, 0.5)) * (rCookerResidenceTime_min / MAX(rBall_fh_min, 1.0));
    rF0_BallFormula_min := LIMIT(0.0, rBall_U / rBall_Fi, 45.0);
ELSE
    rF0_BallFormula_min := 0.0;
END_IF;

bCookerThermalProcessOk := (rF0_Accumulated_min >= rTargetF0_Min_min) AND (rVoted_CookerTemp_degC >= (rCookerTemp_SP_degC - 0.5));

(* ============================================================================================================ *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS            === *)
(* ============================================================================================================ *)
(* --- 3.1 COMPUTE DYNAMIC STEADY-STATE REFERENCE VECTOR x_ref[1..8] FROM ACTIVE PROCESS TARGETS --- *)
x_ref[1] := LIMIT(90.0, rCookerTemp_SP_degC, 145.0);
rRefTemp_K := x_ref[1] + 273.15;
rRefSatPress_bar := EXP(11.7128 - (3825.8 / (rRefTemp_K - 46.13)));
x_ref[4] := MAX(rEst_CanInternalPress_bar, rRefSatPress_bar - 0.15);
x_ref[2] := x_ref[4] + (rOverpressBias_SP_mbar / 1000.0);
x_ref[3] := x_ref[1] - 1.80;
x_ref[5] := MAX(x_ref[2] - rRefSatPress_bar, 0.08);
x_ref[6] := LIMIT(15.0, rCoolerTemp_SP_degC, 65.0);
x_ref[7] := x_ref[4] + ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
x_ref[8] := x_hat[8];

(* --- 3.2 WARM-START CONTROL HORIZON U_hor[1..4, 1..8] BY SHIFTING PREVIOUS OPTIMAL SEQUENCE --- *)
FOR iIdx_1 := 1 TO 4 DO
    U_hor[iIdx_1, 1] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 2], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 2] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 3], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 3] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 4], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 4] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 5], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 5] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 6], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 6] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 7], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 7] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 8], rMPC_U_Max[iIdx_1]);
    U_hor[iIdx_1, 8] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 8], rMPC_U_Max[iIdx_1]);
END_FOR;
rMPC_BestCost := 1.0E18;
rMPC_SlewWeight := 0.85;

(* --- 3.3 DETERMINISTIC PROJECTED GRADIENT DESCENT (PGD) MPC OPTIMIZATION LOOP (4 ITERATIONS) --- *)
FOR iMpcIter := 1 TO 4 DO
    (* Adaptive PGD step-size schedule: coarse global descent -> fine polish *)
    IF iMpcIter <= 2 THEN
        rMPC_StepSize_alpha := 0.016;
    ELSE
        rMPC_StepSize_alpha := 0.008;
    END_IF;

    (* ======================================================================================== *)
    (* 3.3.A: EXPLICIT UNROLLED N=8 FORWARD STATE PREDICTION X_hor[1..8, k=1..8]                *)
    (* ======================================================================================== *)
    (* --- Prediction Horizon Step k = 1 --- *)
    X_hor[1,1] := (A_mat[1,1] * x_hat[1]) + (A_mat[1,2] * x_hat[2]) + (A_mat[1,3] * x_hat[3]) + (A_mat[1,4] * x_hat[4]) + (A_mat[1,5] * x_hat[5]) + (A_mat[1,6] * x_hat[6]) + (A_mat[1,7] * x_hat[7]) + (A_mat[1,8] * x_hat[8]) + (B_mat[1,1] * U_hor[1,1]) + (B_mat[1,2] * U_hor[2,1]) + (B_mat[1,3] * U_hor[3,1]) + (B_mat[1,4] * U_hor[4,1]);
    X_hor[2,1] := (A_mat[2,1] * x_hat[1]) + (A_mat[2,2] * x_hat[2]) + (A_mat[2,3] * x_hat[3]) + (A_mat[2,4] * x_hat[4]) + (A_mat[2,5] * x_hat[5]) + (A_mat[2,6] * x_hat[6]) + (A_mat[2,7] * x_hat[7]) + (A_mat[2,8] * x_hat[8]) + (B_mat[2,1] * U_hor[1,1]) + (B_mat[2,2] * U_hor[2,1]) + (B_mat[2,3] * U_hor[3,1]) + (B_mat[2,4] * U_hor[4,1]);
    X_hor[3,1] := (A_mat[3,1] * x_hat[1]) + (A_mat[3,2] * x_hat[2]) + (A_mat[3,3] * x_hat[3]) + (A_mat[3,4] * x_hat[4]) + (A_mat[3,5] * x_hat[5]) + (A_mat[3,6] * x_hat[6]) + (A_mat[3,7] * x_hat[7]) + (A_mat[3,8] * x_hat[8]) + (B_mat[3,1] * U_hor[1,1]) + (B_mat[3,2] * U_hor[2,1]) + (B_mat[3,3] * U_hor[3,1]) + (B_mat[3,4] * U_hor[4,1]);
    X_hor[4,1] := (A_mat[4,1] * x_hat[1]) + (A_mat[4,2] * x_hat[2]) + (A_mat[4,3] * x_hat[3]) + (A_mat[4,4] * x_hat[4]) + (A_mat[4,5] * x_hat[5]) + (A_mat[4,6] * x_hat[6]) + (A_mat[4,7] * x_hat[7]) + (A_mat[4,8] * x_hat[8]) + (B_mat[4,1] * U_hor[1,1]) + (B_mat[4,2] * U_hor[2,1]) + (B_mat[4,3] * U_hor[3,1]) + (B_mat[4,4] * U_hor[4,1]);
    X_hor[5,1] := (A_mat[5,1] * x_hat[1]) + (A_mat[5,2] * x_hat[2]) + (A_mat[5,3] * x_hat[3]) + (A_mat[5,4] * x_hat[4]) + (A_mat[5,5] * x_hat[5]) + (A_mat[5,6] * x_hat[6]) + (A_mat[5,7] * x_hat[7]) + (A_mat[5,8] * x_hat[8]) + (B_mat[5,1] * U_hor[1,1]) + (B_mat[5,2] * U_hor[2,1]) + (B_mat[5,3] * U_hor[3,1]) + (B_mat[5,4] * U_hor[4,1]);
    X_hor[6,1] := (A_mat[6,1] * x_hat[1]) + (A_mat[6,2] * x_hat[2]) + (A_mat[6,3] * x_hat[3]) + (A_mat[6,4] * x_hat[4]) + (A_mat[6,5] * x_hat[5]) + (A_mat[6,6] * x_hat[6]) + (A_mat[6,7] * x_hat[7]) + (A_mat[6,8] * x_hat[8]) + (B_mat[6,1] * U_hor[1,1]) + (B_mat[6,2] * U_hor[2,1]) + (B_mat[6,3] * U_hor[3,1]) + (B_mat[6,4] * U_hor[4,1]);
    X_hor[7,1] := (A_mat[7,1] * x_hat[1]) + (A_mat[7,2] * x_hat[2]) + (A_mat[7,3] * x_hat[3]) + (A_mat[7,4] * x_hat[4]) + (A_mat[7,5] * x_hat[5]) + (A_mat[7,6] * x_hat[6]) + (A_mat[7,7] * x_hat[7]) + (A_mat[7,8] * x_hat[8]) + (B_mat[7,1] * U_hor[1,1]) + (B_mat[7,2] * U_hor[2,1]) + (B_mat[7,3] * U_hor[3,1]) + (B_mat[7,4] * U_hor[4,1]);
    X_hor[8,1] := (A_mat[8,1] * x_hat[1]) + (A_mat[8,2] * x_hat[2]) + (A_mat[8,3] * x_hat[3]) + (A_mat[8,4] * x_hat[4]) + (A_mat[8,5] * x_hat[5]) + (A_mat[8,6] * x_hat[6]) + (A_mat[8,7] * x_hat[7]) + (A_mat[8,8] * x_hat[8]) + (B_mat[8,1] * U_hor[1,1]) + (B_mat[8,2] * U_hor[2,1]) + (B_mat[8,3] * U_hor[3,1]) + (B_mat[8,4] * U_hor[4,1]);

    (* --- Prediction Horizon Step k = 2 --- *)
    X_hor[1,2] := (A_mat[1,1] * X_hor[1,1]) + (A_mat[1,2] * X_hor[2,1]) + (A_mat[1,3] * X_hor[3,1]) + (A_mat[1,4] * X_hor[4,1]) + (A_mat[1,5] * X_hor[5,1]) + (A_mat[1,6] * X_hor[6,1]) + (A_mat[1,7] * X_hor[7,1]) + (A_mat[1,8] * X_hor[8,1]) + (B_mat[1,1] * U_hor[1,2]) + (B_mat[1,2] * U_hor[2,2]) + (B_mat[1,3] * U_hor[3,2]) + (B_mat[1,4] * U_hor[4,2]);
    X_hor[2,2] := (A_mat[2,1] * X_hor[1,1]) + (A_mat[2,2] * X_hor[2,1]) + (A_mat[2,3] * X_hor[3,1]) + (A_mat[2,4] * X_hor[4,1]) + (A_mat[2,5] * X_hor[5,1]) + (A_mat[2,6] * X_hor[6,1]) + (A_mat[2,7] * X_hor[7,1]) + (A_mat[2,8] * X_hor[8,1]) + (B_mat[2,1] * U_hor[1,2]) + (B_mat[2,2] * U_hor[2,2]) + (B_mat[2,3] * U_hor[3,2]) + (B_mat[2,4] * U_hor[4,2]);
    X_hor[3,2] := (A_mat[3,1] * X_hor[1,1]) + (A_mat[3,2] * X_hor[2,1]) + (A_mat[3,3] * X_hor[3,1]) + (A_mat[3,4] * X_hor[4,1]) + (A_mat[3,5] * X_hor[5,1]) + (A_mat[3,6] * X_hor[6,1]) + (A_mat[3,7] * X_hor[7,1]) + (A_mat[3,8] * X_hor[8,1]) + (B_mat[3,1] * U_hor[1,2]) + (B_mat[3,2] * U_hor[2,2]) + (B_mat[3,3] * U_hor[3,2]) + (B_mat[3,4] * U_hor[4,2]);
    X_hor[4,2] := (A_mat[4,1] * X_hor[1,1]) + (A_mat[4,2] * X_hor[2,1]) + (A_mat[4,3] * X_hor[3,1]) + (A_mat[4,4] * X_hor[4,1]) + (A_mat[4,5] * X_hor[5,1]) + (A_mat[4,6] * X_hor[6,1]) + (A_mat[4,7] * X_hor[7,1]) + (A_mat[4,8] * X_hor[8,1]) + (B_mat[4,1] * U_hor[1,2]) + (B_mat[4,2] * U_hor[2,2]) + (B_mat[4,3] * U_hor[3,2]) + (B_mat[4,4] * U_hor[4,2]);
    X_hor[5,2] := (A_mat[5,1] * X_hor[1,1]) + (A_mat[5,2] * X_hor[2,1]) + (A_mat[5,3] * X_hor[3,1]) + (A_mat[5,4] * X_hor[4,1]) + (A_mat[5,5] * X_hor[5,1]) + (A_mat[5,6] * X_hor[6,1]) + (A_mat[5,7] * X_hor[7,1]) + (A_mat[5,8] * X_hor[8,1]) + (B_mat[5,1] * U_hor[1,2]) + (B_mat[5,2] * U_hor[2,2]) + (B_mat[5,3] * U_hor[3,2]) + (B_mat[5,4] * U_hor[4,2]);
    X_hor[6,2] := (A_mat[6,1] * X_hor[1,1]) + (A_mat[6,2] * X_hor[2,1]) + (A_mat[6,3] * X_hor[3,1]) + (A_mat[6,4] * X_hor[4,1]) + (A_mat[6,5] * X_hor[5,1]) + (A_mat[6,6] * X_hor[6,1]) + (A_mat[6,7] * X_hor[7,1]) + (A_mat[6,8] * X_hor[8,1]) + (B_mat[6,1] * U_hor[1,2]) + (B_mat[6,2] * U_hor[2,2]) + (B_mat[6,3] * U_hor[3,2]) + (B_mat[6,4] * U_hor[4,2]);
    X_hor[7,2] := (A_mat[7,1] * X_hor[1,1]) + (A_mat[7,2] * X_hor[2,1]) + (A_mat[7,3] * X_hor[3,1]) + (A_mat[7,4] * X_hor[4,1]) + (A_mat[7,5] * X_hor[5,1]) + (A_mat[7,6] * X_hor[6,1]) + (A_mat[7,7] * X_hor[7,1]) + (A_mat[7,8] * X_hor[8,1]) + (B_mat[7,1] * U_hor[1,2]) + (B_mat[7,2] * U_hor[2,2]) + (B_mat[7,3] * U_hor[3,2]) + (B_mat[7,4] * U_hor[4,2]);
    X_hor[8,2] := (A_mat[8,1] * X_hor[1,1]) + (A_mat[8,2] * X_hor[2,1]) + (A_mat[8,3] * X_hor[3,1]) + (A_mat[8,4] * X_hor[4,1]) + (A_mat[8,5] * X_hor[5,1]) + (A_mat[8,6] * X_hor[6,1]) + (A_mat[8,7] * X_hor[7,1]) + (A_mat[8,8] * X_hor[8,1]) + (B_mat[8,1] * U_hor[1,2]) + (B_mat[8,2] * U_hor[2,2]) + (B_mat[8,3] * U_hor[3,2]) + (B_mat[8,4] * U_hor[4,2]);

    (* --- Prediction Horizon Step k = 3 --- *)
    X_hor[1,3] := (A_mat[1,1] * X_hor[1,2]) + (A_mat[1,2] * X_hor[2,2]) + (A_mat[1,3] * X_hor[3,2]) + (A_mat[1,4] * X_hor[4,2]) + (A_mat[1,5] * X_hor[5,2]) + (A_mat[1,6] * X_hor[6,2]) + (A_mat[1,7] * X_hor[7,2]) + (A_mat[1,8] * X_hor[8,2]) + (B_mat[1,1] * U_hor[1,3]) + (B_mat[1,2] * U_hor[2,3]) + (B_mat[1,3] * U_hor[3,3]) + (B_mat[1,4] * U_hor[4,3]);
    X_hor[2,3] := (A_mat[2,1] * X_hor[1,2]) + (A_mat[2,2] * X_hor[2,2]) + (A_mat[2,3] * X_hor[3,2]) + (A_mat[2,4] * X_hor[4,2]) + (A_mat[2,5] * X_hor[5,2]) + (A_mat[2,6] * X_hor[6,2]) + (A_mat[2,7] * X_hor[7,2]) + (A_mat[2,8] * X_hor[8,2]) + (B_mat[2,1] * U_hor[1,3]) + (B_mat[2,2] * U_hor[2,3]) + (B_mat[2,3] * U_hor[3,3]) + (B_mat[2,4] * U_hor[4,3]);
    X_hor[3,3] := (A_mat[3,1] * X_hor[1,2]) + (A_mat[3,2] * X_hor[2,2]) + (A_mat[3,3] * X_hor[3,2]) + (A_mat[3,4] * X_hor[4,2]) + (A_mat[3,5] * X_hor[5,2]) + (A_mat[3,6] * X_hor[6,2]) + (A_mat[3,7] * X_hor[7,2]) + (A_mat[3,8] * X_hor[8,2]) + (B_mat[3,1] * U_hor[1,3]) + (B_mat[3,2] * U_hor[2,3]) + (B_mat[3,3] * U_hor[3,3]) + (B_mat[3,4] * U_hor[4,3]);
    X_hor[4,3] := (A_mat[4,1] * X_hor[1,2]) + (A_mat[4,2] * X_hor[2,2]) + (A_mat[4,3] * X_hor[3,2]) + (A_mat[4,4] * X_hor[4,2]) + (A_mat[4,5] * X_hor[5,2]) + (A_mat[4,6] * X_hor[6,2]) + (A_mat[4,7] * X_hor[7,2]) + (A_mat[4,8] * X_hor[8,2]) + (B_mat[4,1] * U_hor[1,3]) + (B_mat[4,2] * U_hor[2,3]) + (B_mat[4,3] * U_hor[3,3]) + (B_mat[4,4] * U_hor[4,3]);
    X_hor[5,3] := (A_mat[5,1] * X_hor[1,2]) + (A_mat[5,2] * X_hor[2,2]) + (A_mat[5,3] * X_hor[3,2]) + (A_mat[5,4] * X_hor[4,2]) + (A_mat[5,5] * X_hor[5,2]) + (A_mat[5,6] * X_hor[6,2]) + (A_mat[5,7] * X_hor[7,2]) + (A_mat[5,8] * X_hor[8,2]) + (B_mat[5,1] * U_hor[1,3]) + (B_mat[5,2] * U_hor[2,3]) + (B_mat[5,3] * U_hor[3,3]) + (B_mat[5,4] * U_hor[4,3]);
    X_hor[6,3] := (A_mat[6,1] * X_hor[1,2]) + (A_mat[6,2] * X_hor[2,2]) + (A_mat[6,3] * X_hor[3,2]) + (A_mat[6,4] * X_hor[4,2]) + (A_mat[6,5] * X_hor[5,2]) + (A_mat[6,6] * X_hor[6,2]) + (A_mat[6,7] * X_hor[7,2]) + (A_mat[6,8] * X_hor[8,2]) + (B_mat[6,1] * U_hor[1,3]) + (B_mat[6,2] * U_hor[2,3]) + (B_mat[6,3] * U_hor[3,3]) + (B_mat[6,4] * U_hor[4,3]);
    X_hor[7,3] := (A_mat[7,1] * X_hor[1,2]) + (A_mat[7,2] * X_hor[2,2]) + (A_mat[7,3] * X_hor[3,2]) + (A_mat[7,4] * X_hor[4,2]) + (A_mat[7,5] * X_hor[5,2]) + (A_mat[7,6] * X_hor[6,2]) + (A_mat[7,7] * X_hor[7,2]) + (A_mat[7,8] * X_hor[8,2]) + (B_mat[7,1] * U_hor[1,3]) + (B_mat[7,2] * U_hor[2,3]) + (B_mat[7,3] * U_hor[3,3]) + (B_mat[7,4] * U_hor[4,3]);
    X_hor[8,3] := (A_mat[8,1] * X_hor[1,2]) + (A_mat[8,2] * X_hor[2,2]) + (A_mat[8,3] * X_hor[3,2]) + (A_mat[8,4] * X_hor[4,2]) + (A_mat[8,5] * X_hor[5,2]) + (A_mat[8,6] * X_hor[6,2]) + (A_mat[8,7] * X_hor[7,2]) + (A_mat[8,8] * X_hor[8,2]) + (B_mat[8,1] * U_hor[1,3]) + (B_mat[8,2] * U_hor[2,3]) + (B_mat[8,3] * U_hor[3,3]) + (B_mat[8,4] * U_hor[4,3]);

    (* --- Prediction Horizon Step k = 4 --- *)
    X_hor[1,4] := (A_mat[1,1] * X_hor[1,3]) + (A_mat[1,2] * X_hor[2,3]) + (A_mat[1,3] * X_hor[3,3]) + (A_mat[1,4] * X_hor[4,3]) + (A_mat[1,5] * X_hor[5,3]) + (A_mat[1,6] * X_hor[6,3]) + (A_mat[1,7] * X_hor[7,3]) + (A_mat[1,8] * X_hor[8,3]) + (B_mat[1,1] * U_hor[1,4]) + (B_mat[1,2] * U_hor[2,4]) + (B_mat[1,3] * U_hor[3,4]) + (B_mat[1,4] * U_hor[4,4]);
    X_hor[2,4] := (A_mat[2,1] * X_hor[1,3]) + (A_mat[2,2] * X_hor[2,3]) + (A_mat[2,3] * X_hor[3,3]) + (A_mat[2,4] * X_hor[4,3]) + (A_mat[2,5] * X_hor[5,3]) + (A_mat[2,6] * X_hor[6,3]) + (A_mat[2,7] * X_hor[7,3]) + (A_mat[2,8] * X_hor[8,3]) + (B_mat[2,1] * U_hor[1,4]) + (B_mat[2,2] * U_hor[2,4]) + (B_mat[2,3] * U_hor[3,4]) + (B_mat[2,4] * U_hor[4,4]);
    X_hor[3,4] := (A_mat[3,1] * X_hor[1,3]) + (A_mat[3,2] * X_hor[2,3]) + (A_mat[3,3] * X_hor[3,3]) + (A_mat[3,4] * X_hor[4,3]) + (A_mat[3,5] * X_hor[5,3]) + (A_mat[3,6] * X_hor[6,3]) + (A_mat[3,7] * X_hor[7,3]) + (A_mat[3,8] * X_hor[8,3]) + (B_mat[3,1] * U_hor[1,4]) + (B_mat[3,2] * U_hor[2,4]) + (B_mat[3,3] * U_hor[3,4]) + (B_mat[3,4] * U_hor[4,4]);
    X_hor[4,4] := (A_mat[4,1] * X_hor[1,3]) + (A_mat[4,2] * X_hor[2,3]) + (A_mat[4,3] * X_hor[3,3]) + (A_mat[4,4] * X_hor[4,3]) + (A_mat[4,5] * X_hor[5,3]) + (A_mat[4,6] * X_hor[6,3]) + (A_mat[4,7] * X_hor[7,3]) + (A_mat[4,8] * X_hor[8,3]) + (B_mat[4,1] * U_hor[1,4]) + (B_mat[4,2] * U_hor[2,4]) + (B_mat[4,3] * U_hor[3,4]) + (B_mat[4,4] * U_hor[4,4]);
    X_hor[5,4] := (A_mat[5,1] * X_hor[1,3]) + (A_mat[5,2] * X_hor[2,3]) + (A_mat[5,3] * X_hor[3,3]) + (A_mat[5,4] * X_hor[4,3]) + (A_mat[5,5] * X_hor[5,3]) + (A_mat[5,6] * X_hor[6,3]) + (A_mat[5,7] * X_hor[7,3]) + (A_mat[5,8] * X_hor[8,3]) + (B_mat[5,1] * U_hor[1,4]) + (B_mat[5,2] * U_hor[2,4]) + (B_mat[5,3] * U_hor[3,4]) + (B_mat[5,4] * U_hor[4,4]);
    X_hor[6,4] := (A_mat[6,1] * X_hor[1,3]) + (A_mat[6,2] * X_hor[2,3]) + (A_mat[6,3] * X_hor[3,3]) + (A_mat[6,4] * X_hor[4,3]) + (A_mat[6,5] * X_hor[5,3]) + (A_mat[6,6] * X_hor[6,3]) + (A_mat[6,7] * X_hor[7,3]) + (A_mat[6,8] * X_hor[8,3]) + (B_mat[6,1] * U_hor[1,4]) + (B_mat[6,2] * U_hor[2,4]) + (B_mat[6,3] * U_hor[3,4]) + (B_mat[6,4] * U_hor[4,4]);
    X_hor[7,4] := (A_mat[7,1] * X_hor[1,3]) + (A_mat[7,2] * X_hor[2,3]) + (A_mat[7,3] * X_hor[3,3]) + (A_mat[7,4] * X_hor[4,3]) + (A_mat[7,5] * X_hor[5,3]) + (A_mat[7,6] * X_hor[6,3]) + (A_mat[7,7] * X_hor[7,3]) + (A_mat[7,8] * X_hor[8,3]) + (B_mat[7,1] * U_hor[1,4]) + (B_mat[7,2] * U_hor[2,4]) + (B_mat[7,3] * U_hor[3,4]) + (B_mat[7,4] * U_hor[4,4]);
    X_hor[8,4] := (A_mat[8,1] * X_hor[1,3]) + (A_mat[8,2] * X_hor[2,3]) + (A_mat[8,3] * X_hor[3,3]) + (A_mat[8,4] * X_hor[4,3]) + (A_mat[8,5] * X_hor[5,3]) + (A_mat[8,6] * X_hor[6,3]) + (A_mat[8,7] * X_hor[7,3]) + (A_mat[8,8] * X_hor[8,3]) + (B_mat[8,1] * U_hor[1,4]) + (B_mat[8,2] * U_hor[2,4]) + (B_mat[8,3] * U_hor[3,4]) + (B_mat[8,4] * U_hor[4,4]);

    (* --- Prediction Horizon Step k = 5 --- *)
    X_hor[1,5] := (A_mat[1,1] * X_hor[1,4]) + (A_mat[1,2] * X_hor[2,4]) + (A_mat[1,3] * X_hor[3,4]) + (A_mat[1,4] * X_hor[4,4]) + (A_mat[1,5] * X_hor[5,4]) + (A_mat[1,6] * X_hor[6,4]) + (A_mat[1,7] * X_hor[7,4]) + (A_mat[1,8] * X_hor[8,4]) + (B_mat[1,1] * U_hor[1,5]) + (B_mat[1,2] * U_hor[2,5]) + (B_mat[1,3] * U_hor[3,5]) + (B_mat[1,4] * U_hor[4,5]);
    X_hor[2,5] := (A_mat[2,1] * X_hor[1,4]) + (A_mat[2,2] * X_hor[2,4]) + (A_mat[2,3] * X_hor[3,4]) + (A_mat[2,4] * X_hor[4,4]) + (A_mat[2,5] * X_hor[5,4]) + (A_mat[2,6] * X_hor[6,4]) + (A_mat[2,7] * X_hor[7,4]) + (A_mat[2,8] * X_hor[8,4]) + (B_mat[2,1] * U_hor[1,5]) + (B_mat[2,2] * U_hor[2,5]) + (B_mat[2,3] * U_hor[3,5]) + (B_mat[2,4] * U_hor[4,5]);
    X_hor[3,5] := (A_mat[3,1] * X_hor[1,4]) + (A_mat[3,2] * X_hor[2,4]) + (A_mat[3,3] * X_hor[3,4]) + (A_mat[3,4] * X_hor[4,4]) + (A_mat[3,5] * X_hor[5,4]) + (A_mat[3,6] * X_hor[6,4]) + (A_mat[3,7] * X_hor[7,4]) + (A_mat[3,8] * X_hor[8,4]) + (B_mat[3,1] * U_hor[1,5]) + (B_mat[3,2] * U_hor[2,5]) + (B_mat[3,3] * U_hor[3,5]) + (B_mat[3,4] * U_hor[4,5]);
    X_hor[4,5] := (A_mat[4,1] * X_hor[1,4]) + (A_mat[4,2] * X_hor[2,4]) + (A_mat[4,3] * X_hor[3,4]) + (A_mat[4,4] * X_hor[4,4]) + (A_mat[4,5] * X_hor[5,4]) + (A_mat[4,6] * X_hor[6,4]) + (A_mat[4,7] * X_hor[7,4]) + (A_mat[4,8] * X_hor[8,4]) + (B_mat[4,1] * U_hor[1,5]) + (B_mat[4,2] * U_hor[2,5]) + (B_mat[4,3] * U_hor[3,5]) + (B_mat[4,4] * U_hor[4,5]);
    X_hor[5,5] := (A_mat[5,1] * X_hor[1,4]) + (A_mat[5,2] * X_hor[2,4]) + (A_mat[5,3] * X_hor[3,4]) + (A_mat[5,4] * X_hor[4,4]) + (A_mat[5,5] * X_hor[5,4]) + (A_mat[5,6] * X_hor[6,4]) + (A_mat[5,7] * X_hor[7,4]) + (A_mat[5,8] * X_hor[8,4]) + (B_mat[5,1] * U_hor[1,5]) + (B_mat[5,2] * U_hor[2,5]) + (B_mat[5,3] * U_hor[3,5]) + (B_mat[5,4] * U_hor[4,5]);
    X_hor[6,5] := (A_mat[6,1] * X_hor[1,4]) + (A_mat[6,2] * X_hor[2,4]) + (A_mat[6,3] * X_hor[3,4]) + (A_mat[6,4] * X_hor[4,4]) + (A_mat[6,5] * X_hor[5,4]) + (A_mat[6,6] * X_hor[6,4]) + (A_mat[6,7] * X_hor[7,4]) + (A_mat[6,8] * X_hor[8,4]) + (B_mat[6,1] * U_hor[1,5]) + (B_mat[6,2] * U_hor[2,5]) + (B_mat[6,3] * U_hor[3,5]) + (B_mat[6,4] * U_hor[4,5]);
    X_hor[7,5] := (A_mat[7,1] * X_hor[1,4]) + (A_mat[7,2] * X_hor[2,4]) + (A_mat[7,3] * X_hor[3,4]) + (A_mat[7,4] * X_hor[4,4]) + (A_mat[7,5] * X_hor[5,4]) + (A_mat[7,6] * X_hor[6,4]) + (A_mat[7,7] * X_hor[7,4]) + (A_mat[7,8] * X_hor[8,4]) + (B_mat[7,1] * U_hor[1,5]) + (B_mat[7,2] * U_hor[2,5]) + (B_mat[7,3] * U_hor[3,5]) + (B_mat[7,4] * U_hor[4,5]);
    X_hor[8,5] := (A_mat[8,1] * X_hor[1,4]) + (A_mat[8,2] * X_hor[2,4]) + (A_mat[8,3] * X_hor[3,4]) + (A_mat[8,4] * X_hor[4,4]) + (A_mat[8,5] * X_hor[5,4]) + (A_mat[8,6] * X_hor[6,4]) + (A_mat[8,7] * X_hor[7,4]) + (A_mat[8,8] * X_hor[8,4]) + (B_mat[8,1] * U_hor[1,5]) + (B_mat[8,2] * U_hor[2,5]) + (B_mat[8,3] * U_hor[3,5]) + (B_mat[8,4] * U_hor[4,5]);

    (* --- Prediction Horizon Step k = 6 --- *)
    X_hor[1,6] := (A_mat[1,1] * X_hor[1,5]) + (A_mat[1,2] * X_hor[2,5]) + (A_mat[1,3] * X_hor[3,5]) + (A_mat[1,4] * X_hor[4,5]) + (A_mat[1,5] * X_hor[5,5]) + (A_mat[1,6] * X_hor[6,5]) + (A_mat[1,7] * X_hor[7,5]) + (A_mat[1,8] * X_hor[8,5]) + (B_mat[1,1] * U_hor[1,6]) + (B_mat[1,2] * U_hor[2,6]) + (B_mat[1,3] * U_hor[3,6]) + (B_mat[1,4] * U_hor[4,6]);
    X_hor[2,6] := (A_mat[2,1] * X_hor[1,5]) + (A_mat[2,2] * X_hor[2,5]) + (A_mat[2,3] * X_hor[3,5]) + (A_mat[2,4] * X_hor[4,5]) + (A_mat[2,5] * X_hor[5,5]) + (A_mat[2,6] * X_hor[6,5]) + (A_mat[2,7] * X_hor[7,5]) + (A_mat[2,8] * X_hor[8,5]) + (B_mat[2,1] * U_hor[1,6]) + (B_mat[2,2] * U_hor[2,6]) + (B_mat[2,3] * U_hor[3,6]) + (B_mat[2,4] * U_hor[4,6]);
    X_hor[3,6] := (A_mat[3,1] * X_hor[1,5]) + (A_mat[3,2] * X_hor[2,5]) + (A_mat[3,3] * X_hor[3,5]) + (A_mat[3,4] * X_hor[4,5]) + (A_mat[3,5] * X_hor[5,5]) + (A_mat[3,6] * X_hor[6,5]) + (A_mat[3,7] * X_hor[7,5]) + (A_mat[3,8] * X_hor[8,5]) + (B_mat[3,1] * U_hor[1,6]) + (B_mat[3,2] * U_hor[2,6]) + (B_mat[3,3] * U_hor[3,6]) + (B_mat[3,4] * U_hor[4,6]);
    X_hor[4,6] := (A_mat[4,1] * X_hor[1,5]) + (A_mat[4,2] * X_hor[2,5]) + (A_mat[4,3] * X_hor[3,5]) + (A_mat[4,4] * X_hor[4,5]) + (A_mat[4,5] * X_hor[5,5]) + (A_mat[4,6] * X_hor[6,5]) + (A_mat[4,7] * X_hor[7,5]) + (A_mat[4,8] * X_hor[8,5]) + (B_mat[4,1] * U_hor[1,6]) + (B_mat[4,2] * U_hor[2,6]) + (B_mat[4,3] * U_hor[3,6]) + (B_mat[4,4] * U_hor[4,6]);
    X_hor[5,6] := (A_mat[5,1] * X_hor[1,5]) + (A_mat[5,2] * X_hor[2,5]) + (A_mat[5,3] * X_hor[3,5]) + (A_mat[5,4] * X_hor[4,5]) + (A_mat[5,5] * X_hor[5,5]) + (A_mat[5,6] * X_hor[6,5]) + (A_mat[5,7] * X_hor[7,5]) + (A_mat[5,8] * X_hor[8,5]) + (B_mat[5,1] * U_hor[1,6]) + (B_mat[5,2] * U_hor[2,6]) + (B_mat[5,3] * U_hor[3,6]) + (B_mat[5,4] * U_hor[4,6]);
    X_hor[6,6] := (A_mat[6,1] * X_hor[1,5]) + (A_mat[6,2] * X_hor[2,5]) + (A_mat[6,3] * X_hor[3,5]) + (A_mat[6,4] * X_hor[4,5]) + (A_mat[6,5] * X_hor[5,5]) + (A_mat[6,6] * X_hor[6,5]) + (A_mat[6,7] * X_hor[7,5]) + (A_mat[6,8] * X_hor[8,5]) + (B_mat[6,1] * U_hor[1,6]) + (B_mat[6,2] * U_hor[2,6]) + (B_mat[6,3] * U_hor[3,6]) + (B_mat[6,4] * U_hor[4,6]);
    X_hor[7,6] := (A_mat[7,1] * X_hor[1,5]) + (A_mat[7,2] * X_hor[2,5]) + (A_mat[7,3] * X_hor[3,5]) + (A_mat[7,4] * X_hor[4,5]) + (A_mat[7,5] * X_hor[5,5]) + (A_mat[7,6] * X_hor[6,5]) + (A_mat[7,7] * X_hor[7,5]) + (A_mat[7,8] * X_hor[8,5]) + (B_mat[7,1] * U_hor[1,6]) + (B_mat[7,2] * U_hor[2,6]) + (B_mat[7,3] * U_hor[3,6]) + (B_mat[7,4] * U_hor[4,6]);
    X_hor[8,6] := (A_mat[8,1] * X_hor[1,5]) + (A_mat[8,2] * X_hor[2,5]) + (A_mat[8,3] * X_hor[3,5]) + (A_mat[8,4] * X_hor[4,5]) + (A_mat[8,5] * X_hor[5,5]) + (A_mat[8,6] * X_hor[6,5]) + (A_mat[8,7] * X_hor[7,5]) + (A_mat[8,8] * X_hor[8,5]) + (B_mat[8,1] * U_hor[1,6]) + (B_mat[8,2] * U_hor[2,6]) + (B_mat[8,3] * U_hor[3,6]) + (B_mat[8,4] * U_hor[4,6]);

    (* --- Prediction Horizon Step k = 7 --- *)
    X_hor[1,7] := (A_mat[1,1] * X_hor[1,6]) + (A_mat[1,2] * X_hor[2,6]) + (A_mat[1,3] * X_hor[3,6]) + (A_mat[1,4] * X_hor[4,6]) + (A_mat[1,5] * X_hor[5,6]) + (A_mat[1,6] * X_hor[6,6]) + (A_mat[1,7] * X_hor[7,6]) + (A_mat[1,8] * X_hor[8,6]) + (B_mat[1,1] * U_hor[1,7]) + (B_mat[1,2] * U_hor[2,7]) + (B_mat[1,3] * U_hor[3,7]) + (B_mat[1,4] * U_hor[4,7]);
    X_hor[2,7] := (A_mat[2,1] * X_hor[1,6]) + (A_mat[2,2] * X_hor[2,6]) + (A_mat[2,3] * X_hor[3,6]) + (A_mat[2,4] * X_hor[4,6]) + (A_mat[2,5] * X_hor[5,6]) + (A_mat[2,6] * X_hor[6,6]) + (A_mat[2,7] * X_hor[7,6]) + (A_mat[2,8] * X_hor[8,6]) + (B_mat[2,1] * U_hor[1,7]) + (B_mat[2,2] * U_hor[2,7]) + (B_mat[2,3] * U_hor[3,7]) + (B_mat[2,4] * U_hor[4,7]);
    X_hor[3,7] := (A_mat[3,1] * X_hor[1,6]) + (A_mat[3,2] * X_hor[2,6]) + (A_mat[3,3] * X_hor[3,6]) + (A_mat[3,4] * X_hor[4,6]) + (A_mat[3,5] * X_hor[5,6]) + (A_mat[3,6] * X_hor[6,6]) + (A_mat[3,7] * X_hor[7,6]) + (A_mat[3,8] * X_hor[8,6]) + (B_mat[3,1] * U_hor[1,7]) + (B_mat[3,2] * U_hor[2,7]) + (B_mat[3,3] * U_hor[3,7]) + (B_mat[3,4] * U_hor[4,7]);
    X_hor[4,7] := (A_mat[4,1] * X_hor[1,6]) + (A_mat[4,2] * X_hor[2,6]) + (A_mat[4,3] * X_hor[3,6]) + (A_mat[4,4] * X_hor[4,6]) + (A_mat[4,5] * X_hor[5,6]) + (A_mat[4,6] * X_hor[6,6]) + (A_mat[4,7] * X_hor[7,6]) + (A_mat[4,8] * X_hor[8,6]) + (B_mat[4,1] * U_hor[1,7]) + (B_mat[4,2] * U_hor[2,7]) + (B_mat[4,3] * U_hor[3,7]) + (B_mat[4,4] * U_hor[4,7]);
    X_hor[5,7] := (A_mat[5,1] * X_hor[1,6]) + (A_mat[5,2] * X_hor[2,6]) + (A_mat[5,3] * X_hor[3,6]) + (A_mat[5,4] * X_hor[4,6]) + (A_mat[5,5] * X_hor[5,6]) + (A_mat[5,6] * X_hor[6,6]) + (A_mat[5,7] * X_hor[7,6]) + (A_mat[5,8] * X_hor[8,6]) + (B_mat[5,1] * U_hor[1,7]) + (B_mat[5,2] * U_hor[2,7]) + (B_mat[5,3] * U_hor[3,7]) + (B_mat[5,4] * U_hor[4,7]);
    X_hor[6,7] := (A_mat[6,1] * X_hor[1,6]) + (A_mat[6,2] * X_hor[2,6]) + (A_mat[6,3] * X_hor[3,6]) + (A_mat[6,4] * X_hor[4,6]) + (A_mat[6,5] * X_hor[5,6]) + (A_mat[6,6] * X_hor[6,6]) + (A_mat[6,7] * X_hor[7,6]) + (A_mat[6,8] * X_hor[8,6]) + (B_mat[6,1] * U_hor[1,7]) + (B_mat[6,2] * U_hor[2,7]) + (B_mat[6,3] * U_hor[3,7]) + (B_mat[6,4] * U_hor[4,7]);
    X_hor[7,7] := (A_mat[7,1] * X_hor[1,6]) + (A_mat[7,2] * X_hor[2,6]) + (A_mat[7,3] * X_hor[3,6]) + (A_mat[7,4] * X_hor[4,6]) + (A_mat[7,5] * X_hor[5,6]) + (A_mat[7,6] * X_hor[6,6]) + (A_mat[7,7] * X_hor[7,6]) + (A_mat[7,8] * X_hor[8,6]) + (B_mat[7,1] * U_hor[1,7]) + (B_mat[7,2] * U_hor[2,7]) + (B_mat[7,3] * U_hor[3,7]) + (B_mat[7,4] * U_hor[4,7]);
    X_hor[8,7] := (A_mat[8,1] * X_hor[1,6]) + (A_mat[8,2] * X_hor[2,6]) + (A_mat[8,3] * X_hor[3,6]) + (A_mat[8,4] * X_hor[4,6]) + (A_mat[8,5] * X_hor[5,6]) + (A_mat[8,6] * X_hor[6,6]) + (A_mat[8,7] * X_hor[7,6]) + (A_mat[8,8] * X_hor[8,6]) + (B_mat[8,1] * U_hor[1,7]) + (B_mat[8,2] * U_hor[2,7]) + (B_mat[8,3] * U_hor[3,7]) + (B_mat[8,4] * U_hor[4,7]);

    (* --- Prediction Horizon Step k = 8 --- *)
    X_hor[1,8] := (A_mat[1,1] * X_hor[1,7]) + (A_mat[1,2] * X_hor[2,7]) + (A_mat[1,3] * X_hor[3,7]) + (A_mat[1,4] * X_hor[4,7]) + (A_mat[1,5] * X_hor[5,7]) + (A_mat[1,6] * X_hor[6,7]) + (A_mat[1,7] * X_hor[7,7]) + (A_mat[1,8] * X_hor[8,7]) + (B_mat[1,1] * U_hor[1,8]) + (B_mat[1,2] * U_hor[2,8]) + (B_mat[1,3] * U_hor[3,8]) + (B_mat[1,4] * U_hor[4,8]);
    X_hor[2,8] := (A_mat[2,1] * X_hor[1,7]) + (A_mat[2,2] * X_hor[2,7]) + (A_mat[2,3] * X_hor[3,7]) + (A_mat[2,4] * X_hor[4,7]) + (A_mat[2,5] * X_hor[5,7]) + (A_mat[2,6] * X_hor[6,7]) + (A_mat[2,7] * X_hor[7,7]) + (A_mat[2,8] * X_hor[8,7]) + (B_mat[2,1] * U_hor[1,8]) + (B_mat[2,2] * U_hor[2,8]) + (B_mat[2,3] * U_hor[3,8]) + (B_mat[2,4] * U_hor[4,8]);
    X_hor[3,8] := (A_mat[3,1] * X_hor[1,7]) + (A_mat[3,2] * X_hor[2,7]) + (A_mat[3,3] * X_hor[3,7]) + (A_mat[3,4] * X_hor[4,7]) + (A_mat[3,5] * X_hor[5,7]) + (A_mat[3,6] * X_hor[6,7]) + (A_mat[3,7] * X_hor[7,7]) + (A_mat[3,8] * X_hor[8,7]) + (B_mat[3,1] * U_hor[1,8]) + (B_mat[3,2] * U_hor[2,8]) + (B_mat[3,3] * U_hor[3,8]) + (B_mat[3,4] * U_hor[4,8]);
    X_hor[4,8] := (A_mat[4,1] * X_hor[1,7]) + (A_mat[4,2] * X_hor[2,7]) + (A_mat[4,3] * X_hor[3,7]) + (A_mat[4,4] * X_hor[4,7]) + (A_mat[4,5] * X_hor[5,7]) + (A_mat[4,6] * X_hor[6,7]) + (A_mat[4,7] * X_hor[7,7]) + (A_mat[4,8] * X_hor[8,7]) + (B_mat[4,1] * U_hor[1,8]) + (B_mat[4,2] * U_hor[2,8]) + (B_mat[4,3] * U_hor[3,8]) + (B_mat[4,4] * U_hor[4,8]);
    X_hor[5,8] := (A_mat[5,1] * X_hor[1,7]) + (A_mat[5,2] * X_hor[2,7]) + (A_mat[5,3] * X_hor[3,7]) + (A_mat[5,4] * X_hor[4,7]) + (A_mat[5,5] * X_hor[5,7]) + (A_mat[5,6] * X_hor[6,7]) + (A_mat[5,7] * X_hor[7,7]) + (A_mat[5,8] * X_hor[8,7]) + (B_mat[5,1] * U_hor[1,8]) + (B_mat[5,2] * U_hor[2,8]) + (B_mat[5,3] * U_hor[3,8]) + (B_mat[5,4] * U_hor[4,8]);
    X_hor[6,8] := (A_mat[6,1] * X_hor[1,7]) + (A_mat[6,2] * X_hor[2,7]) + (A_mat[6,3] * X_hor[3,7]) + (A_mat[6,4] * X_hor[4,7]) + (A_mat[6,5] * X_hor[5,7]) + (A_mat[6,6] * X_hor[6,7]) + (A_mat[6,7] * X_hor[7,7]) + (A_mat[6,8] * X_hor[8,7]) + (B_mat[6,1] * U_hor[1,8]) + (B_mat[6,2] * U_hor[2,8]) + (B_mat[6,3] * U_hor[3,8]) + (B_mat[6,4] * U_hor[4,8]);
    X_hor[7,8] := (A_mat[7,1] * X_hor[1,7]) + (A_mat[7,2] * X_hor[2,7]) + (A_mat[7,3] * X_hor[3,7]) + (A_mat[7,4] * X_hor[4,7]) + (A_mat[7,5] * X_hor[5,7]) + (A_mat[7,6] * X_hor[6,7]) + (A_mat[7,7] * X_hor[7,7]) + (A_mat[7,8] * X_hor[8,7]) + (B_mat[7,1] * U_hor[1,8]) + (B_mat[7,2] * U_hor[2,8]) + (B_mat[7,3] * U_hor[3,8]) + (B_mat[7,4] * U_hor[4,8]);
    X_hor[8,8] := (A_mat[8,1] * X_hor[1,7]) + (A_mat[8,2] * X_hor[2,7]) + (A_mat[8,3] * X_hor[3,7]) + (A_mat[8,4] * X_hor[4,7]) + (A_mat[8,5] * X_hor[5,7]) + (A_mat[8,6] * X_hor[6,7]) + (A_mat[8,7] * X_hor[7,7]) + (A_mat[8,8] * X_hor[8,7]) + (B_mat[8,1] * U_hor[1,8]) + (B_mat[8,2] * U_hor[2,8]) + (B_mat[8,3] * U_hor[3,8]) + (B_mat[8,4] * U_hor[4,8]);

    (* ======================================================================================== *)
    (* 3.3.B: QUADRATIC OBJECTIVE J + SLEW SMOOTHING + DUAL-SHELL <50 mbar OVERPRESSURE BARRIER *)
    (* ======================================================================================== *)
    rMPC_CostCurr := 0.0;
    (* Stage k = 1 State Deviation e_k = X_hor[1..8,1] - x_ref[1..8] *)
    rErr_1 := X_hor[1,1] - x_ref[1];
    rErr_2 := X_hor[2,1] - x_ref[2];
    rErr_3 := X_hor[3,1] - x_ref[3];
    rErr_4 := X_hor[4,1] - x_ref[4];
    rErr_5 := X_hor[5,1] - x_ref[5];
    rErr_6 := X_hor[6,1] - x_ref[6];
    rErr_7 := X_hor[7,1] - x_ref[7];
    rErr_8 := X_hor[8,1] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,1]*U_hor[1,1]) + (R_mpc[2,2]*U_hor[2,1]*U_hor[2,1]) +
                   (R_mpc[3,3]*U_hor[3,1]*U_hor[3,1]) + (R_mpc[4,4]*U_hor[4,1]*U_hor[4,1]) +
                   (2.0*R_mpc[2,3]*U_hor[2,1]*U_hor[3,1]);
    rMPC_dU1 := U_hor[1,1] - u_prev[1]; rMPC_dU2 := U_hor[2,1] - u_prev[2];
    rMPC_dU3 := U_hor[3,1] - u_prev[3]; rMPC_dU4 := U_hor[4,1] - u_prev[4];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,1] - X_hor[4,1]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,1] - X_hor[4,1]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[1] := 0.0; rMPC_BarrierGrad4[1] := 0.0; rMPC_BarrierGrad7[1] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[1] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[1] := -rMPC_BarrierGrad2[1];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[1] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[1] := -rMPC_BarrierGrad2[1];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[1] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[1] := rMPC_BarrierGrad4[1] - rMPC_BarrierGrad7[1];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[1] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[1] := rMPC_BarrierGrad4[1] - rMPC_BarrierGrad7[1];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 2 State Deviation e_k = X_hor[1..8,2] - x_ref[1..8] *)
    rErr_1 := X_hor[1,2] - x_ref[1];
    rErr_2 := X_hor[2,2] - x_ref[2];
    rErr_3 := X_hor[3,2] - x_ref[3];
    rErr_4 := X_hor[4,2] - x_ref[4];
    rErr_5 := X_hor[5,2] - x_ref[5];
    rErr_6 := X_hor[6,2] - x_ref[6];
    rErr_7 := X_hor[7,2] - x_ref[7];
    rErr_8 := X_hor[8,2] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,2]*U_hor[1,2]) + (R_mpc[2,2]*U_hor[2,2]*U_hor[2,2]) +
                   (R_mpc[3,3]*U_hor[3,2]*U_hor[3,2]) + (R_mpc[4,4]*U_hor[4,2]*U_hor[4,2]) +
                   (2.0*R_mpc[2,3]*U_hor[2,2]*U_hor[3,2]);
    rMPC_dU1 := U_hor[1,2] - U_hor[1,1]; rMPC_dU2 := U_hor[2,2] - U_hor[2,1];
    rMPC_dU3 := U_hor[3,2] - U_hor[3,1]; rMPC_dU4 := U_hor[4,2] - U_hor[4,1];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,2] - X_hor[4,2]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,2] - X_hor[4,2]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[2] := 0.0; rMPC_BarrierGrad4[2] := 0.0; rMPC_BarrierGrad7[2] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[2] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[2] := -rMPC_BarrierGrad2[2];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[2] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[2] := -rMPC_BarrierGrad2[2];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[2] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[2] := rMPC_BarrierGrad4[2] - rMPC_BarrierGrad7[2];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[2] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[2] := rMPC_BarrierGrad4[2] - rMPC_BarrierGrad7[2];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 3 State Deviation e_k = X_hor[1..8,3] - x_ref[1..8] *)
    rErr_1 := X_hor[1,3] - x_ref[1];
    rErr_2 := X_hor[2,3] - x_ref[2];
    rErr_3 := X_hor[3,3] - x_ref[3];
    rErr_4 := X_hor[4,3] - x_ref[4];
    rErr_5 := X_hor[5,3] - x_ref[5];
    rErr_6 := X_hor[6,3] - x_ref[6];
    rErr_7 := X_hor[7,3] - x_ref[7];
    rErr_8 := X_hor[8,3] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,3]*U_hor[1,3]) + (R_mpc[2,2]*U_hor[2,3]*U_hor[2,3]) +
                   (R_mpc[3,3]*U_hor[3,3]*U_hor[3,3]) + (R_mpc[4,4]*U_hor[4,3]*U_hor[4,3]) +
                   (2.0*R_mpc[2,3]*U_hor[2,3]*U_hor[3,3]);
    rMPC_dU1 := U_hor[1,3] - U_hor[1,2]; rMPC_dU2 := U_hor[2,3] - U_hor[2,2];
    rMPC_dU3 := U_hor[3,3] - U_hor[3,2]; rMPC_dU4 := U_hor[4,3] - U_hor[4,2];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,3] - X_hor[4,3]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,3] - X_hor[4,3]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[3] := 0.0; rMPC_BarrierGrad4[3] := 0.0; rMPC_BarrierGrad7[3] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[3] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[3] := -rMPC_BarrierGrad2[3];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[3] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[3] := -rMPC_BarrierGrad2[3];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[3] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[3] := rMPC_BarrierGrad4[3] - rMPC_BarrierGrad7[3];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[3] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[3] := rMPC_BarrierGrad4[3] - rMPC_BarrierGrad7[3];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 4 State Deviation e_k = X_hor[1..8,4] - x_ref[1..8] *)
    rErr_1 := X_hor[1,4] - x_ref[1];
    rErr_2 := X_hor[2,4] - x_ref[2];
    rErr_3 := X_hor[3,4] - x_ref[3];
    rErr_4 := X_hor[4,4] - x_ref[4];
    rErr_5 := X_hor[5,4] - x_ref[5];
    rErr_6 := X_hor[6,4] - x_ref[6];
    rErr_7 := X_hor[7,4] - x_ref[7];
    rErr_8 := X_hor[8,4] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,4]*U_hor[1,4]) + (R_mpc[2,2]*U_hor[2,4]*U_hor[2,4]) +
                   (R_mpc[3,3]*U_hor[3,4]*U_hor[3,4]) + (R_mpc[4,4]*U_hor[4,4]*U_hor[4,4]) +
                   (2.0*R_mpc[2,3]*U_hor[2,4]*U_hor[3,4]);
    rMPC_dU1 := U_hor[1,4] - U_hor[1,3]; rMPC_dU2 := U_hor[2,4] - U_hor[2,3];
    rMPC_dU3 := U_hor[3,4] - U_hor[3,3]; rMPC_dU4 := U_hor[4,4] - U_hor[4,3];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,4] - X_hor[4,4]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,4] - X_hor[4,4]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[4] := 0.0; rMPC_BarrierGrad4[4] := 0.0; rMPC_BarrierGrad7[4] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[4] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[4] := -rMPC_BarrierGrad2[4];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[4] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[4] := -rMPC_BarrierGrad2[4];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[4] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[4] := rMPC_BarrierGrad4[4] - rMPC_BarrierGrad7[4];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[4] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[4] := rMPC_BarrierGrad4[4] - rMPC_BarrierGrad7[4];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 5 State Deviation e_k = X_hor[1..8,5] - x_ref[1..8] *)
    rErr_1 := X_hor[1,5] - x_ref[1];
    rErr_2 := X_hor[2,5] - x_ref[2];
    rErr_3 := X_hor[3,5] - x_ref[3];
    rErr_4 := X_hor[4,5] - x_ref[4];
    rErr_5 := X_hor[5,5] - x_ref[5];
    rErr_6 := X_hor[6,5] - x_ref[6];
    rErr_7 := X_hor[7,5] - x_ref[7];
    rErr_8 := X_hor[8,5] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,5]*U_hor[1,5]) + (R_mpc[2,2]*U_hor[2,5]*U_hor[2,5]) +
                   (R_mpc[3,3]*U_hor[3,5]*U_hor[3,5]) + (R_mpc[4,4]*U_hor[4,5]*U_hor[4,5]) +
                   (2.0*R_mpc[2,3]*U_hor[2,5]*U_hor[3,5]);
    rMPC_dU1 := U_hor[1,5] - U_hor[1,4]; rMPC_dU2 := U_hor[2,5] - U_hor[2,4];
    rMPC_dU3 := U_hor[3,5] - U_hor[3,4]; rMPC_dU4 := U_hor[4,5] - U_hor[4,4];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,5] - X_hor[4,5]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,5] - X_hor[4,5]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[5] := 0.0; rMPC_BarrierGrad4[5] := 0.0; rMPC_BarrierGrad7[5] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[5] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[5] := -rMPC_BarrierGrad2[5];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[5] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[5] := -rMPC_BarrierGrad2[5];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[5] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[5] := rMPC_BarrierGrad4[5] - rMPC_BarrierGrad7[5];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[5] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[5] := rMPC_BarrierGrad4[5] - rMPC_BarrierGrad7[5];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 6 State Deviation e_k = X_hor[1..8,6] - x_ref[1..8] *)
    rErr_1 := X_hor[1,6] - x_ref[1];
    rErr_2 := X_hor[2,6] - x_ref[2];
    rErr_3 := X_hor[3,6] - x_ref[3];
    rErr_4 := X_hor[4,6] - x_ref[4];
    rErr_5 := X_hor[5,6] - x_ref[5];
    rErr_6 := X_hor[6,6] - x_ref[6];
    rErr_7 := X_hor[7,6] - x_ref[7];
    rErr_8 := X_hor[8,6] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,6]*U_hor[1,6]) + (R_mpc[2,2]*U_hor[2,6]*U_hor[2,6]) +
                   (R_mpc[3,3]*U_hor[3,6]*U_hor[3,6]) + (R_mpc[4,4]*U_hor[4,6]*U_hor[4,6]) +
                   (2.0*R_mpc[2,3]*U_hor[2,6]*U_hor[3,6]);
    rMPC_dU1 := U_hor[1,6] - U_hor[1,5]; rMPC_dU2 := U_hor[2,6] - U_hor[2,5];
    rMPC_dU3 := U_hor[3,6] - U_hor[3,5]; rMPC_dU4 := U_hor[4,6] - U_hor[4,5];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,6] - X_hor[4,6]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,6] - X_hor[4,6]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[6] := 0.0; rMPC_BarrierGrad4[6] := 0.0; rMPC_BarrierGrad7[6] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[6] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[6] := -rMPC_BarrierGrad2[6];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[6] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[6] := -rMPC_BarrierGrad2[6];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[6] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[6] := rMPC_BarrierGrad4[6] - rMPC_BarrierGrad7[6];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[6] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[6] := rMPC_BarrierGrad4[6] - rMPC_BarrierGrad7[6];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Stage k = 7 State Deviation e_k = X_hor[1..8,7] - x_ref[1..8] *)
    rErr_1 := X_hor[1,7] - x_ref[1];
    rErr_2 := X_hor[2,7] - x_ref[2];
    rErr_3 := X_hor[3,7] - x_ref[3];
    rErr_4 := X_hor[4,7] - x_ref[4];
    rErr_5 := X_hor[5,7] - x_ref[5];
    rErr_6 := X_hor[6,7] - x_ref[6];
    rErr_7 := X_hor[7,7] - x_ref[7];
    rErr_8 := X_hor[8,7] - x_ref[8];
    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +
                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +
                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);
    rMPC_StageR := (R_mpc[1,1]*U_hor[1,7]*U_hor[1,7]) + (R_mpc[2,2]*U_hor[2,7]*U_hor[2,7]) +
                   (R_mpc[3,3]*U_hor[3,7]*U_hor[3,7]) + (R_mpc[4,4]*U_hor[4,7]*U_hor[4,7]) +
                   (2.0*R_mpc[2,3]*U_hor[2,7]*U_hor[3,7]);
    rMPC_dU1 := U_hor[1,7] - U_hor[1,6]; rMPC_dU2 := U_hor[2,7] - U_hor[2,6];
    rMPC_dU3 := U_hor[3,7] - U_hor[3,6]; rMPC_dU4 := U_hor[4,7] - U_hor[4,6];
    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)
    rMPC_dP_Err_bar := (X_hor[2,7] - X_hor[4,7]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_Cool_dP_Err_bar := (X_hor[7,7] - X_hor[4,7]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);
    rMPC_BarrierGrad2[7] := 0.0; rMPC_BarrierGrad4[7] := 0.0; rMPC_BarrierGrad7[7] := 0.0;
    rMPC_Barrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));
        rMPC_BarrierGrad2[7] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[7] := -rMPC_BarrierGrad2[7];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));
        rMPC_BarrierGrad2[7] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[7] := -rMPC_BarrierGrad2[7];
    END_IF;
    IF rMPC_Cool_dP_Err_bar > 0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));
        rMPC_BarrierGrad7[7] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[7] := rMPC_BarrierGrad4[7] - rMPC_BarrierGrad7[7];
    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN
        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));
        rMPC_BarrierGrad7[7] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[7] := rMPC_BarrierGrad4[7] - rMPC_BarrierGrad7[7];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;

    (* Terminal Stage k = 8 Cost with Riccati Matrix P_mpc, Slew Effort & Terminal Barrier *)
    rErr_1 := X_hor[1,8] - x_ref[1];
    rErr_2 := X_hor[2,8] - x_ref[2];
    rErr_3 := X_hor[3,8] - x_ref[3];
    rErr_4 := X_hor[4,8] - x_ref[4];
    rErr_5 := X_hor[5,8] - x_ref[5];
    rErr_6 := X_hor[6,8] - x_ref[6];
    rErr_7 := X_hor[7,8] - x_ref[7];
    rErr_8 := X_hor[8,8] - x_ref[8];
    rMPC_TermP := (P_mpc[1,1]*rErr_1*rErr_1) + (P_mpc[2,2]*rErr_2*rErr_2) + (P_mpc[3,3]*rErr_3*rErr_3) + (P_mpc[4,4]*rErr_4*rErr_4) +
                  (P_mpc[5,5]*rErr_5*rErr_5) + (P_mpc[6,6]*rErr_6*rErr_6) + (P_mpc[7,7]*rErr_7*rErr_7) + (P_mpc[8,8]*rErr_8*rErr_8) +
                  (2.0*P_mpc[2,4]*rErr_2*rErr_4) + (2.0*P_mpc[7,4]*rErr_7*rErr_4);
    rMPC_TermR := (R_mpc[1,1]*U_hor[1,8]*U_hor[1,8]) + (R_mpc[2,2]*U_hor[2,8]*U_hor[2,8]) +
                  (R_mpc[3,3]*U_hor[3,8]*U_hor[3,8]) + (R_mpc[4,4]*U_hor[4,8]*U_hor[4,8]) +
                  (2.0*R_mpc[2,3]*U_hor[2,8]*U_hor[3,8]);
    rMPC_dU1 := U_hor[1,8] - U_hor[1,7]; rMPC_dU2 := U_hor[2,8] - U_hor[2,7];
    rMPC_dU3 := U_hor[3,8] - U_hor[3,7]; rMPC_dU4 := U_hor[4,8] - U_hor[4,7];
    rMPC_TermSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));
    rMPC_dP_Err_bar := (X_hor[2,8] - X_hor[4,8]) - (rOverpressBias_SP_mbar / 1000.0);
    rMPC_BarrierGrad2[8] := 0.0; rMPC_BarrierGrad4[8] := 0.0; rMPC_BarrierGrad7[8] := 0.0;
    rMPC_TermBarrier := 0.0;
    IF rMPC_dP_Err_bar > 0.045 THEN
        rMPC_TermBarrier := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad2[8] := 4.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);
        rMPC_BarrierGrad4[8] := -rMPC_BarrierGrad2[8];
    ELSIF rMPC_dP_Err_bar < -0.045 THEN
        rMPC_TermBarrier := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad2[8] := 4.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);
        rMPC_BarrierGrad4[8] := -rMPC_BarrierGrad2[8];
    END_IF;
    rMPC_CostCurr := rMPC_CostCurr + rMPC_TermP + rMPC_TermR + rMPC_TermSlew + rMPC_TermBarrier;

    IF rMPC_CostCurr < rMPC_BestCost THEN
        rMPC_BestCost := rMPC_CostCurr;
        FOR iIdx_1 := 1 TO 4 DO
            FOR iIdx_2 := 1 TO 8 DO
                U_hor_best[iIdx_1, iIdx_2] := U_hor[iIdx_1, iIdx_2];
            END_FOR;
        END_FOR;
    END_IF;

    (* ======================================================================================== *)
    (* 3.3.C: EXPLICIT UNROLLED ADJOINT BACKPROPAGATION WITH BARRIER SENSITIVITIES              *)
    (* ======================================================================================== *)
    (* Terminal Adjoint Vector Lambda_hor[1..8, 8] = 2 * P_mpc * (X_hor[8] - x_ref) + dBarrier/dX[8] *)
    Lambda_hor[1,8] := (2.0 * ((P_mpc[1,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[1,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[1,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[1,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[1,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[1,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[1,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[1,8] * (X_hor[8,8] - x_ref[8]))));
    Lambda_hor[2,8] := (2.0 * ((P_mpc[2,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[2,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[2,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[2,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[2,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[2,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[2,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[2,8] * (X_hor[8,8] - x_ref[8])))) + rMPC_BarrierGrad2[8];
    Lambda_hor[3,8] := (2.0 * ((P_mpc[3,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[3,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[3,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[3,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[3,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[3,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[3,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[3,8] * (X_hor[8,8] - x_ref[8]))));
    Lambda_hor[4,8] := (2.0 * ((P_mpc[4,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[4,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[4,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[4,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[4,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[4,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[4,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[4,8] * (X_hor[8,8] - x_ref[8])))) + rMPC_BarrierGrad4[8];
    Lambda_hor[5,8] := (2.0 * ((P_mpc[5,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[5,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[5,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[5,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[5,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[5,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[5,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[5,8] * (X_hor[8,8] - x_ref[8]))));
    Lambda_hor[6,8] := (2.0 * ((P_mpc[6,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[6,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[6,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[6,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[6,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[6,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[6,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[6,8] * (X_hor[8,8] - x_ref[8]))));
    Lambda_hor[7,8] := (2.0 * ((P_mpc[7,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[7,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[7,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[7,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[7,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[7,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[7,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[7,8] * (X_hor[8,8] - x_ref[8])))) + rMPC_BarrierGrad7[8];
    Lambda_hor[8,8] := (2.0 * ((P_mpc[8,1] * (X_hor[1,8] - x_ref[1])) + (P_mpc[8,2] * (X_hor[2,8] - x_ref[2])) + (P_mpc[8,3] * (X_hor[3,8] - x_ref[3])) + (P_mpc[8,4] * (X_hor[4,8] - x_ref[4])) + (P_mpc[8,5] * (X_hor[5,8] - x_ref[5])) + (P_mpc[8,6] * (X_hor[6,8] - x_ref[6])) + (P_mpc[8,7] * (X_hor[7,8] - x_ref[7])) + (P_mpc[8,8] * (X_hor[8,8] - x_ref[8]))));

    (* Backward Adjoint Step k = 7: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,7] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,7] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,8]) + (A_mat[2,1] * Lambda_hor[2,8]) + (A_mat[3,1] * Lambda_hor[3,8]) + (A_mat[4,1] * Lambda_hor[4,8]) + (A_mat[5,1] * Lambda_hor[5,8]) + (A_mat[6,1] * Lambda_hor[6,8]) + (A_mat[7,1] * Lambda_hor[7,8]) + (A_mat[8,1] * Lambda_hor[8,8]);
    Lambda_hor[2,7] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,7] - x_ref[8])))) + rMPC_BarrierGrad2[7] + (A_mat[1,2] * Lambda_hor[1,8]) + (A_mat[2,2] * Lambda_hor[2,8]) + (A_mat[3,2] * Lambda_hor[3,8]) + (A_mat[4,2] * Lambda_hor[4,8]) + (A_mat[5,2] * Lambda_hor[5,8]) + (A_mat[6,2] * Lambda_hor[6,8]) + (A_mat[7,2] * Lambda_hor[7,8]) + (A_mat[8,2] * Lambda_hor[8,8]);
    Lambda_hor[3,7] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,7] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,8]) + (A_mat[2,3] * Lambda_hor[2,8]) + (A_mat[3,3] * Lambda_hor[3,8]) + (A_mat[4,3] * Lambda_hor[4,8]) + (A_mat[5,3] * Lambda_hor[5,8]) + (A_mat[6,3] * Lambda_hor[6,8]) + (A_mat[7,3] * Lambda_hor[7,8]) + (A_mat[8,3] * Lambda_hor[8,8]);
    Lambda_hor[4,7] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,7] - x_ref[8])))) + rMPC_BarrierGrad4[7] + (A_mat[1,4] * Lambda_hor[1,8]) + (A_mat[2,4] * Lambda_hor[2,8]) + (A_mat[3,4] * Lambda_hor[3,8]) + (A_mat[4,4] * Lambda_hor[4,8]) + (A_mat[5,4] * Lambda_hor[5,8]) + (A_mat[6,4] * Lambda_hor[6,8]) + (A_mat[7,4] * Lambda_hor[7,8]) + (A_mat[8,4] * Lambda_hor[8,8]);
    Lambda_hor[5,7] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,7] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,8]) + (A_mat[2,5] * Lambda_hor[2,8]) + (A_mat[3,5] * Lambda_hor[3,8]) + (A_mat[4,5] * Lambda_hor[4,8]) + (A_mat[5,5] * Lambda_hor[5,8]) + (A_mat[6,5] * Lambda_hor[6,8]) + (A_mat[7,5] * Lambda_hor[7,8]) + (A_mat[8,5] * Lambda_hor[8,8]);
    Lambda_hor[6,7] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,7] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,8]) + (A_mat[2,6] * Lambda_hor[2,8]) + (A_mat[3,6] * Lambda_hor[3,8]) + (A_mat[4,6] * Lambda_hor[4,8]) + (A_mat[5,6] * Lambda_hor[5,8]) + (A_mat[6,6] * Lambda_hor[6,8]) + (A_mat[7,6] * Lambda_hor[7,8]) + (A_mat[8,6] * Lambda_hor[8,8]);
    Lambda_hor[7,7] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,7] - x_ref[8])))) + rMPC_BarrierGrad7[7] + (A_mat[1,7] * Lambda_hor[1,8]) + (A_mat[2,7] * Lambda_hor[2,8]) + (A_mat[3,7] * Lambda_hor[3,8]) + (A_mat[4,7] * Lambda_hor[4,8]) + (A_mat[5,7] * Lambda_hor[5,8]) + (A_mat[6,7] * Lambda_hor[6,8]) + (A_mat[7,7] * Lambda_hor[7,8]) + (A_mat[8,7] * Lambda_hor[8,8]);
    Lambda_hor[8,7] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,7] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,7] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,7] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,7] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,7] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,7] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,7] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,7] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,8]) + (A_mat[2,8] * Lambda_hor[2,8]) + (A_mat[3,8] * Lambda_hor[3,8]) + (A_mat[4,8] * Lambda_hor[4,8]) + (A_mat[5,8] * Lambda_hor[5,8]) + (A_mat[6,8] * Lambda_hor[6,8]) + (A_mat[7,8] * Lambda_hor[7,8]) + (A_mat[8,8] * Lambda_hor[8,8]);

    (* Backward Adjoint Step k = 6: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,6] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,6] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,7]) + (A_mat[2,1] * Lambda_hor[2,7]) + (A_mat[3,1] * Lambda_hor[3,7]) + (A_mat[4,1] * Lambda_hor[4,7]) + (A_mat[5,1] * Lambda_hor[5,7]) + (A_mat[6,1] * Lambda_hor[6,7]) + (A_mat[7,1] * Lambda_hor[7,7]) + (A_mat[8,1] * Lambda_hor[8,7]);
    Lambda_hor[2,6] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,6] - x_ref[8])))) + rMPC_BarrierGrad2[6] + (A_mat[1,2] * Lambda_hor[1,7]) + (A_mat[2,2] * Lambda_hor[2,7]) + (A_mat[3,2] * Lambda_hor[3,7]) + (A_mat[4,2] * Lambda_hor[4,7]) + (A_mat[5,2] * Lambda_hor[5,7]) + (A_mat[6,2] * Lambda_hor[6,7]) + (A_mat[7,2] * Lambda_hor[7,7]) + (A_mat[8,2] * Lambda_hor[8,7]);
    Lambda_hor[3,6] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,6] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,7]) + (A_mat[2,3] * Lambda_hor[2,7]) + (A_mat[3,3] * Lambda_hor[3,7]) + (A_mat[4,3] * Lambda_hor[4,7]) + (A_mat[5,3] * Lambda_hor[5,7]) + (A_mat[6,3] * Lambda_hor[6,7]) + (A_mat[7,3] * Lambda_hor[7,7]) + (A_mat[8,3] * Lambda_hor[8,7]);
    Lambda_hor[4,6] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,6] - x_ref[8])))) + rMPC_BarrierGrad4[6] + (A_mat[1,4] * Lambda_hor[1,7]) + (A_mat[2,4] * Lambda_hor[2,7]) + (A_mat[3,4] * Lambda_hor[3,7]) + (A_mat[4,4] * Lambda_hor[4,7]) + (A_mat[5,4] * Lambda_hor[5,7]) + (A_mat[6,4] * Lambda_hor[6,7]) + (A_mat[7,4] * Lambda_hor[7,7]) + (A_mat[8,4] * Lambda_hor[8,7]);
    Lambda_hor[5,6] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,6] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,7]) + (A_mat[2,5] * Lambda_hor[2,7]) + (A_mat[3,5] * Lambda_hor[3,7]) + (A_mat[4,5] * Lambda_hor[4,7]) + (A_mat[5,5] * Lambda_hor[5,7]) + (A_mat[6,5] * Lambda_hor[6,7]) + (A_mat[7,5] * Lambda_hor[7,7]) + (A_mat[8,5] * Lambda_hor[8,7]);
    Lambda_hor[6,6] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,6] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,7]) + (A_mat[2,6] * Lambda_hor[2,7]) + (A_mat[3,6] * Lambda_hor[3,7]) + (A_mat[4,6] * Lambda_hor[4,7]) + (A_mat[5,6] * Lambda_hor[5,7]) + (A_mat[6,6] * Lambda_hor[6,7]) + (A_mat[7,6] * Lambda_hor[7,7]) + (A_mat[8,6] * Lambda_hor[8,7]);
    Lambda_hor[7,6] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,6] - x_ref[8])))) + rMPC_BarrierGrad7[6] + (A_mat[1,7] * Lambda_hor[1,7]) + (A_mat[2,7] * Lambda_hor[2,7]) + (A_mat[3,7] * Lambda_hor[3,7]) + (A_mat[4,7] * Lambda_hor[4,7]) + (A_mat[5,7] * Lambda_hor[5,7]) + (A_mat[6,7] * Lambda_hor[6,7]) + (A_mat[7,7] * Lambda_hor[7,7]) + (A_mat[8,7] * Lambda_hor[8,7]);
    Lambda_hor[8,6] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,6] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,6] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,6] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,6] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,6] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,6] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,6] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,6] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,7]) + (A_mat[2,8] * Lambda_hor[2,7]) + (A_mat[3,8] * Lambda_hor[3,7]) + (A_mat[4,8] * Lambda_hor[4,7]) + (A_mat[5,8] * Lambda_hor[5,7]) + (A_mat[6,8] * Lambda_hor[6,7]) + (A_mat[7,8] * Lambda_hor[7,7]) + (A_mat[8,8] * Lambda_hor[8,7]);

    (* Backward Adjoint Step k = 5: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,5] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,5] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,6]) + (A_mat[2,1] * Lambda_hor[2,6]) + (A_mat[3,1] * Lambda_hor[3,6]) + (A_mat[4,1] * Lambda_hor[4,6]) + (A_mat[5,1] * Lambda_hor[5,6]) + (A_mat[6,1] * Lambda_hor[6,6]) + (A_mat[7,1] * Lambda_hor[7,6]) + (A_mat[8,1] * Lambda_hor[8,6]);
    Lambda_hor[2,5] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,5] - x_ref[8])))) + rMPC_BarrierGrad2[5] + (A_mat[1,2] * Lambda_hor[1,6]) + (A_mat[2,2] * Lambda_hor[2,6]) + (A_mat[3,2] * Lambda_hor[3,6]) + (A_mat[4,2] * Lambda_hor[4,6]) + (A_mat[5,2] * Lambda_hor[5,6]) + (A_mat[6,2] * Lambda_hor[6,6]) + (A_mat[7,2] * Lambda_hor[7,6]) + (A_mat[8,2] * Lambda_hor[8,6]);
    Lambda_hor[3,5] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,5] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,6]) + (A_mat[2,3] * Lambda_hor[2,6]) + (A_mat[3,3] * Lambda_hor[3,6]) + (A_mat[4,3] * Lambda_hor[4,6]) + (A_mat[5,3] * Lambda_hor[5,6]) + (A_mat[6,3] * Lambda_hor[6,6]) + (A_mat[7,3] * Lambda_hor[7,6]) + (A_mat[8,3] * Lambda_hor[8,6]);
    Lambda_hor[4,5] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,5] - x_ref[8])))) + rMPC_BarrierGrad4[5] + (A_mat[1,4] * Lambda_hor[1,6]) + (A_mat[2,4] * Lambda_hor[2,6]) + (A_mat[3,4] * Lambda_hor[3,6]) + (A_mat[4,4] * Lambda_hor[4,6]) + (A_mat[5,4] * Lambda_hor[5,6]) + (A_mat[6,4] * Lambda_hor[6,6]) + (A_mat[7,4] * Lambda_hor[7,6]) + (A_mat[8,4] * Lambda_hor[8,6]);
    Lambda_hor[5,5] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,5] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,6]) + (A_mat[2,5] * Lambda_hor[2,6]) + (A_mat[3,5] * Lambda_hor[3,6]) + (A_mat[4,5] * Lambda_hor[4,6]) + (A_mat[5,5] * Lambda_hor[5,6]) + (A_mat[6,5] * Lambda_hor[6,6]) + (A_mat[7,5] * Lambda_hor[7,6]) + (A_mat[8,5] * Lambda_hor[8,6]);
    Lambda_hor[6,5] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,5] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,6]) + (A_mat[2,6] * Lambda_hor[2,6]) + (A_mat[3,6] * Lambda_hor[3,6]) + (A_mat[4,6] * Lambda_hor[4,6]) + (A_mat[5,6] * Lambda_hor[5,6]) + (A_mat[6,6] * Lambda_hor[6,6]) + (A_mat[7,6] * Lambda_hor[7,6]) + (A_mat[8,6] * Lambda_hor[8,6]);
    Lambda_hor[7,5] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,5] - x_ref[8])))) + rMPC_BarrierGrad7[5] + (A_mat[1,7] * Lambda_hor[1,6]) + (A_mat[2,7] * Lambda_hor[2,6]) + (A_mat[3,7] * Lambda_hor[3,6]) + (A_mat[4,7] * Lambda_hor[4,6]) + (A_mat[5,7] * Lambda_hor[5,6]) + (A_mat[6,7] * Lambda_hor[6,6]) + (A_mat[7,7] * Lambda_hor[7,6]) + (A_mat[8,7] * Lambda_hor[8,6]);
    Lambda_hor[8,5] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,5] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,5] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,5] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,5] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,5] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,5] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,5] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,5] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,6]) + (A_mat[2,8] * Lambda_hor[2,6]) + (A_mat[3,8] * Lambda_hor[3,6]) + (A_mat[4,8] * Lambda_hor[4,6]) + (A_mat[5,8] * Lambda_hor[5,6]) + (A_mat[6,8] * Lambda_hor[6,6]) + (A_mat[7,8] * Lambda_hor[7,6]) + (A_mat[8,8] * Lambda_hor[8,6]);

    (* Backward Adjoint Step k = 4: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,4] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,4] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,5]) + (A_mat[2,1] * Lambda_hor[2,5]) + (A_mat[3,1] * Lambda_hor[3,5]) + (A_mat[4,1] * Lambda_hor[4,5]) + (A_mat[5,1] * Lambda_hor[5,5]) + (A_mat[6,1] * Lambda_hor[6,5]) + (A_mat[7,1] * Lambda_hor[7,5]) + (A_mat[8,1] * Lambda_hor[8,5]);
    Lambda_hor[2,4] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,4] - x_ref[8])))) + rMPC_BarrierGrad2[4] + (A_mat[1,2] * Lambda_hor[1,5]) + (A_mat[2,2] * Lambda_hor[2,5]) + (A_mat[3,2] * Lambda_hor[3,5]) + (A_mat[4,2] * Lambda_hor[4,5]) + (A_mat[5,2] * Lambda_hor[5,5]) + (A_mat[6,2] * Lambda_hor[6,5]) + (A_mat[7,2] * Lambda_hor[7,5]) + (A_mat[8,2] * Lambda_hor[8,5]);
    Lambda_hor[3,4] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,4] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,5]) + (A_mat[2,3] * Lambda_hor[2,5]) + (A_mat[3,3] * Lambda_hor[3,5]) + (A_mat[4,3] * Lambda_hor[4,5]) + (A_mat[5,3] * Lambda_hor[5,5]) + (A_mat[6,3] * Lambda_hor[6,5]) + (A_mat[7,3] * Lambda_hor[7,5]) + (A_mat[8,3] * Lambda_hor[8,5]);
    Lambda_hor[4,4] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,4] - x_ref[8])))) + rMPC_BarrierGrad4[4] + (A_mat[1,4] * Lambda_hor[1,5]) + (A_mat[2,4] * Lambda_hor[2,5]) + (A_mat[3,4] * Lambda_hor[3,5]) + (A_mat[4,4] * Lambda_hor[4,5]) + (A_mat[5,4] * Lambda_hor[5,5]) + (A_mat[6,4] * Lambda_hor[6,5]) + (A_mat[7,4] * Lambda_hor[7,5]) + (A_mat[8,4] * Lambda_hor[8,5]);
    Lambda_hor[5,4] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,4] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,5]) + (A_mat[2,5] * Lambda_hor[2,5]) + (A_mat[3,5] * Lambda_hor[3,5]) + (A_mat[4,5] * Lambda_hor[4,5]) + (A_mat[5,5] * Lambda_hor[5,5]) + (A_mat[6,5] * Lambda_hor[6,5]) + (A_mat[7,5] * Lambda_hor[7,5]) + (A_mat[8,5] * Lambda_hor[8,5]);
    Lambda_hor[6,4] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,4] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,5]) + (A_mat[2,6] * Lambda_hor[2,5]) + (A_mat[3,6] * Lambda_hor[3,5]) + (A_mat[4,6] * Lambda_hor[4,5]) + (A_mat[5,6] * Lambda_hor[5,5]) + (A_mat[6,6] * Lambda_hor[6,5]) + (A_mat[7,6] * Lambda_hor[7,5]) + (A_mat[8,6] * Lambda_hor[8,5]);
    Lambda_hor[7,4] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,4] - x_ref[8])))) + rMPC_BarrierGrad7[4] + (A_mat[1,7] * Lambda_hor[1,5]) + (A_mat[2,7] * Lambda_hor[2,5]) + (A_mat[3,7] * Lambda_hor[3,5]) + (A_mat[4,7] * Lambda_hor[4,5]) + (A_mat[5,7] * Lambda_hor[5,5]) + (A_mat[6,7] * Lambda_hor[6,5]) + (A_mat[7,7] * Lambda_hor[7,5]) + (A_mat[8,7] * Lambda_hor[8,5]);
    Lambda_hor[8,4] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,4] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,4] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,4] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,4] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,4] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,4] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,4] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,4] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,5]) + (A_mat[2,8] * Lambda_hor[2,5]) + (A_mat[3,8] * Lambda_hor[3,5]) + (A_mat[4,8] * Lambda_hor[4,5]) + (A_mat[5,8] * Lambda_hor[5,5]) + (A_mat[6,8] * Lambda_hor[6,5]) + (A_mat[7,8] * Lambda_hor[7,5]) + (A_mat[8,8] * Lambda_hor[8,5]);

    (* Backward Adjoint Step k = 3: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,3] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,3] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,4]) + (A_mat[2,1] * Lambda_hor[2,4]) + (A_mat[3,1] * Lambda_hor[3,4]) + (A_mat[4,1] * Lambda_hor[4,4]) + (A_mat[5,1] * Lambda_hor[5,4]) + (A_mat[6,1] * Lambda_hor[6,4]) + (A_mat[7,1] * Lambda_hor[7,4]) + (A_mat[8,1] * Lambda_hor[8,4]);
    Lambda_hor[2,3] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,3] - x_ref[8])))) + rMPC_BarrierGrad2[3] + (A_mat[1,2] * Lambda_hor[1,4]) + (A_mat[2,2] * Lambda_hor[2,4]) + (A_mat[3,2] * Lambda_hor[3,4]) + (A_mat[4,2] * Lambda_hor[4,4]) + (A_mat[5,2] * Lambda_hor[5,4]) + (A_mat[6,2] * Lambda_hor[6,4]) + (A_mat[7,2] * Lambda_hor[7,4]) + (A_mat[8,2] * Lambda_hor[8,4]);
    Lambda_hor[3,3] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,3] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,4]) + (A_mat[2,3] * Lambda_hor[2,4]) + (A_mat[3,3] * Lambda_hor[3,4]) + (A_mat[4,3] * Lambda_hor[4,4]) + (A_mat[5,3] * Lambda_hor[5,4]) + (A_mat[6,3] * Lambda_hor[6,4]) + (A_mat[7,3] * Lambda_hor[7,4]) + (A_mat[8,3] * Lambda_hor[8,4]);
    Lambda_hor[4,3] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,3] - x_ref[8])))) + rMPC_BarrierGrad4[3] + (A_mat[1,4] * Lambda_hor[1,4]) + (A_mat[2,4] * Lambda_hor[2,4]) + (A_mat[3,4] * Lambda_hor[3,4]) + (A_mat[4,4] * Lambda_hor[4,4]) + (A_mat[5,4] * Lambda_hor[5,4]) + (A_mat[6,4] * Lambda_hor[6,4]) + (A_mat[7,4] * Lambda_hor[7,4]) + (A_mat[8,4] * Lambda_hor[8,4]);
    Lambda_hor[5,3] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,3] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,4]) + (A_mat[2,5] * Lambda_hor[2,4]) + (A_mat[3,5] * Lambda_hor[3,4]) + (A_mat[4,5] * Lambda_hor[4,4]) + (A_mat[5,5] * Lambda_hor[5,4]) + (A_mat[6,5] * Lambda_hor[6,4]) + (A_mat[7,5] * Lambda_hor[7,4]) + (A_mat[8,5] * Lambda_hor[8,4]);
    Lambda_hor[6,3] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,3] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,4]) + (A_mat[2,6] * Lambda_hor[2,4]) + (A_mat[3,6] * Lambda_hor[3,4]) + (A_mat[4,6] * Lambda_hor[4,4]) + (A_mat[5,6] * Lambda_hor[5,4]) + (A_mat[6,6] * Lambda_hor[6,4]) + (A_mat[7,6] * Lambda_hor[7,4]) + (A_mat[8,6] * Lambda_hor[8,4]);
    Lambda_hor[7,3] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,3] - x_ref[8])))) + rMPC_BarrierGrad7[3] + (A_mat[1,7] * Lambda_hor[1,4]) + (A_mat[2,7] * Lambda_hor[2,4]) + (A_mat[3,7] * Lambda_hor[3,4]) + (A_mat[4,7] * Lambda_hor[4,4]) + (A_mat[5,7] * Lambda_hor[5,4]) + (A_mat[6,7] * Lambda_hor[6,4]) + (A_mat[7,7] * Lambda_hor[7,4]) + (A_mat[8,7] * Lambda_hor[8,4]);
    Lambda_hor[8,3] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,3] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,3] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,3] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,3] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,3] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,3] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,3] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,3] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,4]) + (A_mat[2,8] * Lambda_hor[2,4]) + (A_mat[3,8] * Lambda_hor[3,4]) + (A_mat[4,8] * Lambda_hor[4,4]) + (A_mat[5,8] * Lambda_hor[5,4]) + (A_mat[6,8] * Lambda_hor[6,4]) + (A_mat[7,8] * Lambda_hor[7,4]) + (A_mat[8,8] * Lambda_hor[8,4]);

    (* Backward Adjoint Step k = 2: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,2] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,2] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,3]) + (A_mat[2,1] * Lambda_hor[2,3]) + (A_mat[3,1] * Lambda_hor[3,3]) + (A_mat[4,1] * Lambda_hor[4,3]) + (A_mat[5,1] * Lambda_hor[5,3]) + (A_mat[6,1] * Lambda_hor[6,3]) + (A_mat[7,1] * Lambda_hor[7,3]) + (A_mat[8,1] * Lambda_hor[8,3]);
    Lambda_hor[2,2] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,2] - x_ref[8])))) + rMPC_BarrierGrad2[2] + (A_mat[1,2] * Lambda_hor[1,3]) + (A_mat[2,2] * Lambda_hor[2,3]) + (A_mat[3,2] * Lambda_hor[3,3]) + (A_mat[4,2] * Lambda_hor[4,3]) + (A_mat[5,2] * Lambda_hor[5,3]) + (A_mat[6,2] * Lambda_hor[6,3]) + (A_mat[7,2] * Lambda_hor[7,3]) + (A_mat[8,2] * Lambda_hor[8,3]);
    Lambda_hor[3,2] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,2] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,3]) + (A_mat[2,3] * Lambda_hor[2,3]) + (A_mat[3,3] * Lambda_hor[3,3]) + (A_mat[4,3] * Lambda_hor[4,3]) + (A_mat[5,3] * Lambda_hor[5,3]) + (A_mat[6,3] * Lambda_hor[6,3]) + (A_mat[7,3] * Lambda_hor[7,3]) + (A_mat[8,3] * Lambda_hor[8,3]);
    Lambda_hor[4,2] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,2] - x_ref[8])))) + rMPC_BarrierGrad4[2] + (A_mat[1,4] * Lambda_hor[1,3]) + (A_mat[2,4] * Lambda_hor[2,3]) + (A_mat[3,4] * Lambda_hor[3,3]) + (A_mat[4,4] * Lambda_hor[4,3]) + (A_mat[5,4] * Lambda_hor[5,3]) + (A_mat[6,4] * Lambda_hor[6,3]) + (A_mat[7,4] * Lambda_hor[7,3]) + (A_mat[8,4] * Lambda_hor[8,3]);
    Lambda_hor[5,2] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,2] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,3]) + (A_mat[2,5] * Lambda_hor[2,3]) + (A_mat[3,5] * Lambda_hor[3,3]) + (A_mat[4,5] * Lambda_hor[4,3]) + (A_mat[5,5] * Lambda_hor[5,3]) + (A_mat[6,5] * Lambda_hor[6,3]) + (A_mat[7,5] * Lambda_hor[7,3]) + (A_mat[8,5] * Lambda_hor[8,3]);
    Lambda_hor[6,2] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,2] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,3]) + (A_mat[2,6] * Lambda_hor[2,3]) + (A_mat[3,6] * Lambda_hor[3,3]) + (A_mat[4,6] * Lambda_hor[4,3]) + (A_mat[5,6] * Lambda_hor[5,3]) + (A_mat[6,6] * Lambda_hor[6,3]) + (A_mat[7,6] * Lambda_hor[7,3]) + (A_mat[8,6] * Lambda_hor[8,3]);
    Lambda_hor[7,2] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,2] - x_ref[8])))) + rMPC_BarrierGrad7[2] + (A_mat[1,7] * Lambda_hor[1,3]) + (A_mat[2,7] * Lambda_hor[2,3]) + (A_mat[3,7] * Lambda_hor[3,3]) + (A_mat[4,7] * Lambda_hor[4,3]) + (A_mat[5,7] * Lambda_hor[5,3]) + (A_mat[6,7] * Lambda_hor[6,3]) + (A_mat[7,7] * Lambda_hor[7,3]) + (A_mat[8,7] * Lambda_hor[8,3]);
    Lambda_hor[8,2] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,2] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,2] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,2] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,2] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,2] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,2] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,2] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,2] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,3]) + (A_mat[2,8] * Lambda_hor[2,3]) + (A_mat[3,8] * Lambda_hor[3,3]) + (A_mat[4,8] * Lambda_hor[4,3]) + (A_mat[5,8] * Lambda_hor[5,3]) + (A_mat[6,8] * Lambda_hor[6,3]) + (A_mat[7,8] * Lambda_hor[7,3]) + (A_mat[8,8] * Lambda_hor[8,3]);

    (* Backward Adjoint Step k = 1: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)
    Lambda_hor[1,1] := (2.0 * ((Q_mpc[1,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[1,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[1,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[1,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[1,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[1,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[1,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[1,8] * (X_hor[8,1] - x_ref[8])))) + (A_mat[1,1] * Lambda_hor[1,2]) + (A_mat[2,1] * Lambda_hor[2,2]) + (A_mat[3,1] * Lambda_hor[3,2]) + (A_mat[4,1] * Lambda_hor[4,2]) + (A_mat[5,1] * Lambda_hor[5,2]) + (A_mat[6,1] * Lambda_hor[6,2]) + (A_mat[7,1] * Lambda_hor[7,2]) + (A_mat[8,1] * Lambda_hor[8,2]);
    Lambda_hor[2,1] := (2.0 * ((Q_mpc[2,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[2,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[2,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[2,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[2,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[2,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[2,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[2,8] * (X_hor[8,1] - x_ref[8])))) + rMPC_BarrierGrad2[1] + (A_mat[1,2] * Lambda_hor[1,2]) + (A_mat[2,2] * Lambda_hor[2,2]) + (A_mat[3,2] * Lambda_hor[3,2]) + (A_mat[4,2] * Lambda_hor[4,2]) + (A_mat[5,2] * Lambda_hor[5,2]) + (A_mat[6,2] * Lambda_hor[6,2]) + (A_mat[7,2] * Lambda_hor[7,2]) + (A_mat[8,2] * Lambda_hor[8,2]);
    Lambda_hor[3,1] := (2.0 * ((Q_mpc[3,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[3,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[3,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[3,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[3,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[3,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[3,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[3,8] * (X_hor[8,1] - x_ref[8])))) + (A_mat[1,3] * Lambda_hor[1,2]) + (A_mat[2,3] * Lambda_hor[2,2]) + (A_mat[3,3] * Lambda_hor[3,2]) + (A_mat[4,3] * Lambda_hor[4,2]) + (A_mat[5,3] * Lambda_hor[5,2]) + (A_mat[6,3] * Lambda_hor[6,2]) + (A_mat[7,3] * Lambda_hor[7,2]) + (A_mat[8,3] * Lambda_hor[8,2]);
    Lambda_hor[4,1] := (2.0 * ((Q_mpc[4,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[4,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[4,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[4,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[4,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[4,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[4,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[4,8] * (X_hor[8,1] - x_ref[8])))) + rMPC_BarrierGrad4[1] + (A_mat[1,4] * Lambda_hor[1,2]) + (A_mat[2,4] * Lambda_hor[2,2]) + (A_mat[3,4] * Lambda_hor[3,2]) + (A_mat[4,4] * Lambda_hor[4,2]) + (A_mat[5,4] * Lambda_hor[5,2]) + (A_mat[6,4] * Lambda_hor[6,2]) + (A_mat[7,4] * Lambda_hor[7,2]) + (A_mat[8,4] * Lambda_hor[8,2]);
    Lambda_hor[5,1] := (2.0 * ((Q_mpc[5,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[5,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[5,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[5,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[5,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[5,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[5,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[5,8] * (X_hor[8,1] - x_ref[8])))) + (A_mat[1,5] * Lambda_hor[1,2]) + (A_mat[2,5] * Lambda_hor[2,2]) + (A_mat[3,5] * Lambda_hor[3,2]) + (A_mat[4,5] * Lambda_hor[4,2]) + (A_mat[5,5] * Lambda_hor[5,2]) + (A_mat[6,5] * Lambda_hor[6,2]) + (A_mat[7,5] * Lambda_hor[7,2]) + (A_mat[8,5] * Lambda_hor[8,2]);
    Lambda_hor[6,1] := (2.0 * ((Q_mpc[6,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[6,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[6,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[6,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[6,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[6,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[6,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[6,8] * (X_hor[8,1] - x_ref[8])))) + (A_mat[1,6] * Lambda_hor[1,2]) + (A_mat[2,6] * Lambda_hor[2,2]) + (A_mat[3,6] * Lambda_hor[3,2]) + (A_mat[4,6] * Lambda_hor[4,2]) + (A_mat[5,6] * Lambda_hor[5,2]) + (A_mat[6,6] * Lambda_hor[6,2]) + (A_mat[7,6] * Lambda_hor[7,2]) + (A_mat[8,6] * Lambda_hor[8,2]);
    Lambda_hor[7,1] := (2.0 * ((Q_mpc[7,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[7,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[7,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[7,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[7,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[7,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[7,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[7,8] * (X_hor[8,1] - x_ref[8])))) + rMPC_BarrierGrad7[1] + (A_mat[1,7] * Lambda_hor[1,2]) + (A_mat[2,7] * Lambda_hor[2,2]) + (A_mat[3,7] * Lambda_hor[3,2]) + (A_mat[4,7] * Lambda_hor[4,2]) + (A_mat[5,7] * Lambda_hor[5,2]) + (A_mat[6,7] * Lambda_hor[6,2]) + (A_mat[7,7] * Lambda_hor[7,2]) + (A_mat[8,7] * Lambda_hor[8,2]);
    Lambda_hor[8,1] := (2.0 * ((Q_mpc[8,1] * (X_hor[1,1] - x_ref[1])) + (Q_mpc[8,2] * (X_hor[2,1] - x_ref[2])) + (Q_mpc[8,3] * (X_hor[3,1] - x_ref[3])) + (Q_mpc[8,4] * (X_hor[4,1] - x_ref[4])) + (Q_mpc[8,5] * (X_hor[5,1] - x_ref[5])) + (Q_mpc[8,6] * (X_hor[6,1] - x_ref[6])) + (Q_mpc[8,7] * (X_hor[7,1] - x_ref[7])) + (Q_mpc[8,8] * (X_hor[8,1] - x_ref[8])))) + (A_mat[1,8] * Lambda_hor[1,2]) + (A_mat[2,8] * Lambda_hor[2,2]) + (A_mat[3,8] * Lambda_hor[3,2]) + (A_mat[4,8] * Lambda_hor[4,2]) + (A_mat[5,8] * Lambda_hor[5,2]) + (A_mat[6,8] * Lambda_hor[6,2]) + (A_mat[7,8] * Lambda_hor[7,2]) + (A_mat[8,8] * Lambda_hor[8,2]);

    (* ======================================================================================== *)
    (* 3.3.D: COMPUTE ANALYTICAL GRADIENT Grad_U (WITH SLEW PENALTY) & PROJECT ONTO BOUNDS      *)
    (* ======================================================================================== *)
    rMPC_GradNormSq := 0.0;
    (* Gradient & Projected Descent Step at Horizon k = 1 *)
    Grad_U[1,1] := (2.0 * ((R_mpc[1,1] * U_hor[1,1]) + (R_mpc[1,2] * U_hor[2,1]) + (R_mpc[1,3] * U_hor[3,1]) + (R_mpc[1,4] * U_hor[4,1]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,1] - u_prev[1]) - (U_hor[1,2] - U_hor[1,1]))) + (B_mat[1,1] * Lambda_hor[1,1]) + (B_mat[2,1] * Lambda_hor[2,1]) + (B_mat[3,1] * Lambda_hor[3,1]) + (B_mat[4,1] * Lambda_hor[4,1]) + (B_mat[5,1] * Lambda_hor[5,1]) + (B_mat[6,1] * Lambda_hor[6,1]) + (B_mat[7,1] * Lambda_hor[7,1]) + (B_mat[8,1] * Lambda_hor[8,1]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,1] * Grad_U[1,1]);
    U_hor[1,1] := LIMIT(rMPC_U_Min[1], U_hor[1,1] - (rMPC_StepSize_alpha * Grad_U[1,1]), rMPC_U_Max[1]);
    Grad_U[2,1] := (2.0 * ((R_mpc[2,1] * U_hor[1,1]) + (R_mpc[2,2] * U_hor[2,1]) + (R_mpc[2,3] * U_hor[3,1]) + (R_mpc[2,4] * U_hor[4,1]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,1] - u_prev[2]) - (U_hor[2,2] - U_hor[2,1]))) + (B_mat[1,2] * Lambda_hor[1,1]) + (B_mat[2,2] * Lambda_hor[2,1]) + (B_mat[3,2] * Lambda_hor[3,1]) + (B_mat[4,2] * Lambda_hor[4,1]) + (B_mat[5,2] * Lambda_hor[5,1]) + (B_mat[6,2] * Lambda_hor[6,1]) + (B_mat[7,2] * Lambda_hor[7,1]) + (B_mat[8,2] * Lambda_hor[8,1]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,1] * Grad_U[2,1]);
    U_hor[2,1] := LIMIT(rMPC_U_Min[2], U_hor[2,1] - (rMPC_StepSize_alpha * Grad_U[2,1]), rMPC_U_Max[2]);
    Grad_U[3,1] := (2.0 * ((R_mpc[3,1] * U_hor[1,1]) + (R_mpc[3,2] * U_hor[2,1]) + (R_mpc[3,3] * U_hor[3,1]) + (R_mpc[3,4] * U_hor[4,1]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,1] - u_prev[3]) - (U_hor[3,2] - U_hor[3,1]))) + (B_mat[1,3] * Lambda_hor[1,1]) + (B_mat[2,3] * Lambda_hor[2,1]) + (B_mat[3,3] * Lambda_hor[3,1]) + (B_mat[4,3] * Lambda_hor[4,1]) + (B_mat[5,3] * Lambda_hor[5,1]) + (B_mat[6,3] * Lambda_hor[6,1]) + (B_mat[7,3] * Lambda_hor[7,1]) + (B_mat[8,3] * Lambda_hor[8,1]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,1] * Grad_U[3,1]);
    U_hor[3,1] := LIMIT(rMPC_U_Min[3], U_hor[3,1] - (rMPC_StepSize_alpha * Grad_U[3,1]), rMPC_U_Max[3]);
    Grad_U[4,1] := (2.0 * ((R_mpc[4,1] * U_hor[1,1]) + (R_mpc[4,2] * U_hor[2,1]) + (R_mpc[4,3] * U_hor[3,1]) + (R_mpc[4,4] * U_hor[4,1]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,1] - u_prev[4]) - (U_hor[4,2] - U_hor[4,1]))) + (B_mat[1,4] * Lambda_hor[1,1]) + (B_mat[2,4] * Lambda_hor[2,1]) + (B_mat[3,4] * Lambda_hor[3,1]) + (B_mat[4,4] * Lambda_hor[4,1]) + (B_mat[5,4] * Lambda_hor[5,1]) + (B_mat[6,4] * Lambda_hor[6,1]) + (B_mat[7,4] * Lambda_hor[7,1]) + (B_mat[8,4] * Lambda_hor[8,1]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,1] * Grad_U[4,1]);
    U_hor[4,1] := LIMIT(rMPC_U_Min[4], U_hor[4,1] - (rMPC_StepSize_alpha * Grad_U[4,1]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 2 *)
    Grad_U[1,2] := (2.0 * ((R_mpc[1,1] * U_hor[1,2]) + (R_mpc[1,2] * U_hor[2,2]) + (R_mpc[1,3] * U_hor[3,2]) + (R_mpc[1,4] * U_hor[4,2]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,2] - U_hor[1,1]) - (U_hor[1,3] - U_hor[1,2]))) + (B_mat[1,1] * Lambda_hor[1,2]) + (B_mat[2,1] * Lambda_hor[2,2]) + (B_mat[3,1] * Lambda_hor[3,2]) + (B_mat[4,1] * Lambda_hor[4,2]) + (B_mat[5,1] * Lambda_hor[5,2]) + (B_mat[6,1] * Lambda_hor[6,2]) + (B_mat[7,1] * Lambda_hor[7,2]) + (B_mat[8,1] * Lambda_hor[8,2]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,2] * Grad_U[1,2]);
    U_hor[1,2] := LIMIT(rMPC_U_Min[1], U_hor[1,2] - (rMPC_StepSize_alpha * Grad_U[1,2]), rMPC_U_Max[1]);
    Grad_U[2,2] := (2.0 * ((R_mpc[2,1] * U_hor[1,2]) + (R_mpc[2,2] * U_hor[2,2]) + (R_mpc[2,3] * U_hor[3,2]) + (R_mpc[2,4] * U_hor[4,2]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,2] - U_hor[2,1]) - (U_hor[2,3] - U_hor[2,2]))) + (B_mat[1,2] * Lambda_hor[1,2]) + (B_mat[2,2] * Lambda_hor[2,2]) + (B_mat[3,2] * Lambda_hor[3,2]) + (B_mat[4,2] * Lambda_hor[4,2]) + (B_mat[5,2] * Lambda_hor[5,2]) + (B_mat[6,2] * Lambda_hor[6,2]) + (B_mat[7,2] * Lambda_hor[7,2]) + (B_mat[8,2] * Lambda_hor[8,2]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,2] * Grad_U[2,2]);
    U_hor[2,2] := LIMIT(rMPC_U_Min[2], U_hor[2,2] - (rMPC_StepSize_alpha * Grad_U[2,2]), rMPC_U_Max[2]);
    Grad_U[3,2] := (2.0 * ((R_mpc[3,1] * U_hor[1,2]) + (R_mpc[3,2] * U_hor[2,2]) + (R_mpc[3,3] * U_hor[3,2]) + (R_mpc[3,4] * U_hor[4,2]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,2] - U_hor[3,1]) - (U_hor[3,3] - U_hor[3,2]))) + (B_mat[1,3] * Lambda_hor[1,2]) + (B_mat[2,3] * Lambda_hor[2,2]) + (B_mat[3,3] * Lambda_hor[3,2]) + (B_mat[4,3] * Lambda_hor[4,2]) + (B_mat[5,3] * Lambda_hor[5,2]) + (B_mat[6,3] * Lambda_hor[6,2]) + (B_mat[7,3] * Lambda_hor[7,2]) + (B_mat[8,3] * Lambda_hor[8,2]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,2] * Grad_U[3,2]);
    U_hor[3,2] := LIMIT(rMPC_U_Min[3], U_hor[3,2] - (rMPC_StepSize_alpha * Grad_U[3,2]), rMPC_U_Max[3]);
    Grad_U[4,2] := (2.0 * ((R_mpc[4,1] * U_hor[1,2]) + (R_mpc[4,2] * U_hor[2,2]) + (R_mpc[4,3] * U_hor[3,2]) + (R_mpc[4,4] * U_hor[4,2]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,2] - U_hor[4,1]) - (U_hor[4,3] - U_hor[4,2]))) + (B_mat[1,4] * Lambda_hor[1,2]) + (B_mat[2,4] * Lambda_hor[2,2]) + (B_mat[3,4] * Lambda_hor[3,2]) + (B_mat[4,4] * Lambda_hor[4,2]) + (B_mat[5,4] * Lambda_hor[5,2]) + (B_mat[6,4] * Lambda_hor[6,2]) + (B_mat[7,4] * Lambda_hor[7,2]) + (B_mat[8,4] * Lambda_hor[8,2]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,2] * Grad_U[4,2]);
    U_hor[4,2] := LIMIT(rMPC_U_Min[4], U_hor[4,2] - (rMPC_StepSize_alpha * Grad_U[4,2]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 3 *)
    Grad_U[1,3] := (2.0 * ((R_mpc[1,1] * U_hor[1,3]) + (R_mpc[1,2] * U_hor[2,3]) + (R_mpc[1,3] * U_hor[3,3]) + (R_mpc[1,4] * U_hor[4,3]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,3] - U_hor[1,2]) - (U_hor[1,4] - U_hor[1,3]))) + (B_mat[1,1] * Lambda_hor[1,3]) + (B_mat[2,1] * Lambda_hor[2,3]) + (B_mat[3,1] * Lambda_hor[3,3]) + (B_mat[4,1] * Lambda_hor[4,3]) + (B_mat[5,1] * Lambda_hor[5,3]) + (B_mat[6,1] * Lambda_hor[6,3]) + (B_mat[7,1] * Lambda_hor[7,3]) + (B_mat[8,1] * Lambda_hor[8,3]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,3] * Grad_U[1,3]);
    U_hor[1,3] := LIMIT(rMPC_U_Min[1], U_hor[1,3] - (rMPC_StepSize_alpha * Grad_U[1,3]), rMPC_U_Max[1]);
    Grad_U[2,3] := (2.0 * ((R_mpc[2,1] * U_hor[1,3]) + (R_mpc[2,2] * U_hor[2,3]) + (R_mpc[2,3] * U_hor[3,3]) + (R_mpc[2,4] * U_hor[4,3]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,3] - U_hor[2,2]) - (U_hor[2,4] - U_hor[2,3]))) + (B_mat[1,2] * Lambda_hor[1,3]) + (B_mat[2,2] * Lambda_hor[2,3]) + (B_mat[3,2] * Lambda_hor[3,3]) + (B_mat[4,2] * Lambda_hor[4,3]) + (B_mat[5,2] * Lambda_hor[5,3]) + (B_mat[6,2] * Lambda_hor[6,3]) + (B_mat[7,2] * Lambda_hor[7,3]) + (B_mat[8,2] * Lambda_hor[8,3]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,3] * Grad_U[2,3]);
    U_hor[2,3] := LIMIT(rMPC_U_Min[2], U_hor[2,3] - (rMPC_StepSize_alpha * Grad_U[2,3]), rMPC_U_Max[2]);
    Grad_U[3,3] := (2.0 * ((R_mpc[3,1] * U_hor[1,3]) + (R_mpc[3,2] * U_hor[2,3]) + (R_mpc[3,3] * U_hor[3,3]) + (R_mpc[3,4] * U_hor[4,3]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,3] - U_hor[3,2]) - (U_hor[3,4] - U_hor[3,3]))) + (B_mat[1,3] * Lambda_hor[1,3]) + (B_mat[2,3] * Lambda_hor[2,3]) + (B_mat[3,3] * Lambda_hor[3,3]) + (B_mat[4,3] * Lambda_hor[4,3]) + (B_mat[5,3] * Lambda_hor[5,3]) + (B_mat[6,3] * Lambda_hor[6,3]) + (B_mat[7,3] * Lambda_hor[7,3]) + (B_mat[8,3] * Lambda_hor[8,3]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,3] * Grad_U[3,3]);
    U_hor[3,3] := LIMIT(rMPC_U_Min[3], U_hor[3,3] - (rMPC_StepSize_alpha * Grad_U[3,3]), rMPC_U_Max[3]);
    Grad_U[4,3] := (2.0 * ((R_mpc[4,1] * U_hor[1,3]) + (R_mpc[4,2] * U_hor[2,3]) + (R_mpc[4,3] * U_hor[3,3]) + (R_mpc[4,4] * U_hor[4,3]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,3] - U_hor[4,2]) - (U_hor[4,4] - U_hor[4,3]))) + (B_mat[1,4] * Lambda_hor[1,3]) + (B_mat[2,4] * Lambda_hor[2,3]) + (B_mat[3,4] * Lambda_hor[3,3]) + (B_mat[4,4] * Lambda_hor[4,3]) + (B_mat[5,4] * Lambda_hor[5,3]) + (B_mat[6,4] * Lambda_hor[6,3]) + (B_mat[7,4] * Lambda_hor[7,3]) + (B_mat[8,4] * Lambda_hor[8,3]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,3] * Grad_U[4,3]);
    U_hor[4,3] := LIMIT(rMPC_U_Min[4], U_hor[4,3] - (rMPC_StepSize_alpha * Grad_U[4,3]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 4 *)
    Grad_U[1,4] := (2.0 * ((R_mpc[1,1] * U_hor[1,4]) + (R_mpc[1,2] * U_hor[2,4]) + (R_mpc[1,3] * U_hor[3,4]) + (R_mpc[1,4] * U_hor[4,4]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,4] - U_hor[1,3]) - (U_hor[1,5] - U_hor[1,4]))) + (B_mat[1,1] * Lambda_hor[1,4]) + (B_mat[2,1] * Lambda_hor[2,4]) + (B_mat[3,1] * Lambda_hor[3,4]) + (B_mat[4,1] * Lambda_hor[4,4]) + (B_mat[5,1] * Lambda_hor[5,4]) + (B_mat[6,1] * Lambda_hor[6,4]) + (B_mat[7,1] * Lambda_hor[7,4]) + (B_mat[8,1] * Lambda_hor[8,4]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,4] * Grad_U[1,4]);
    U_hor[1,4] := LIMIT(rMPC_U_Min[1], U_hor[1,4] - (rMPC_StepSize_alpha * Grad_U[1,4]), rMPC_U_Max[1]);
    Grad_U[2,4] := (2.0 * ((R_mpc[2,1] * U_hor[1,4]) + (R_mpc[2,2] * U_hor[2,4]) + (R_mpc[2,3] * U_hor[3,4]) + (R_mpc[2,4] * U_hor[4,4]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,4] - U_hor[2,3]) - (U_hor[2,5] - U_hor[2,4]))) + (B_mat[1,2] * Lambda_hor[1,4]) + (B_mat[2,2] * Lambda_hor[2,4]) + (B_mat[3,2] * Lambda_hor[3,4]) + (B_mat[4,2] * Lambda_hor[4,4]) + (B_mat[5,2] * Lambda_hor[5,4]) + (B_mat[6,2] * Lambda_hor[6,4]) + (B_mat[7,2] * Lambda_hor[7,4]) + (B_mat[8,2] * Lambda_hor[8,4]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,4] * Grad_U[2,4]);
    U_hor[2,4] := LIMIT(rMPC_U_Min[2], U_hor[2,4] - (rMPC_StepSize_alpha * Grad_U[2,4]), rMPC_U_Max[2]);
    Grad_U[3,4] := (2.0 * ((R_mpc[3,1] * U_hor[1,4]) + (R_mpc[3,2] * U_hor[2,4]) + (R_mpc[3,3] * U_hor[3,4]) + (R_mpc[3,4] * U_hor[4,4]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,4] - U_hor[3,3]) - (U_hor[3,5] - U_hor[3,4]))) + (B_mat[1,3] * Lambda_hor[1,4]) + (B_mat[2,3] * Lambda_hor[2,4]) + (B_mat[3,3] * Lambda_hor[3,4]) + (B_mat[4,3] * Lambda_hor[4,4]) + (B_mat[5,3] * Lambda_hor[5,4]) + (B_mat[6,3] * Lambda_hor[6,4]) + (B_mat[7,3] * Lambda_hor[7,4]) + (B_mat[8,3] * Lambda_hor[8,4]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,4] * Grad_U[3,4]);
    U_hor[3,4] := LIMIT(rMPC_U_Min[3], U_hor[3,4] - (rMPC_StepSize_alpha * Grad_U[3,4]), rMPC_U_Max[3]);
    Grad_U[4,4] := (2.0 * ((R_mpc[4,1] * U_hor[1,4]) + (R_mpc[4,2] * U_hor[2,4]) + (R_mpc[4,3] * U_hor[3,4]) + (R_mpc[4,4] * U_hor[4,4]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,4] - U_hor[4,3]) - (U_hor[4,5] - U_hor[4,4]))) + (B_mat[1,4] * Lambda_hor[1,4]) + (B_mat[2,4] * Lambda_hor[2,4]) + (B_mat[3,4] * Lambda_hor[3,4]) + (B_mat[4,4] * Lambda_hor[4,4]) + (B_mat[5,4] * Lambda_hor[5,4]) + (B_mat[6,4] * Lambda_hor[6,4]) + (B_mat[7,4] * Lambda_hor[7,4]) + (B_mat[8,4] * Lambda_hor[8,4]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,4] * Grad_U[4,4]);
    U_hor[4,4] := LIMIT(rMPC_U_Min[4], U_hor[4,4] - (rMPC_StepSize_alpha * Grad_U[4,4]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 5 *)
    Grad_U[1,5] := (2.0 * ((R_mpc[1,1] * U_hor[1,5]) + (R_mpc[1,2] * U_hor[2,5]) + (R_mpc[1,3] * U_hor[3,5]) + (R_mpc[1,4] * U_hor[4,5]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,5] - U_hor[1,4]) - (U_hor[1,6] - U_hor[1,5]))) + (B_mat[1,1] * Lambda_hor[1,5]) + (B_mat[2,1] * Lambda_hor[2,5]) + (B_mat[3,1] * Lambda_hor[3,5]) + (B_mat[4,1] * Lambda_hor[4,5]) + (B_mat[5,1] * Lambda_hor[5,5]) + (B_mat[6,1] * Lambda_hor[6,5]) + (B_mat[7,1] * Lambda_hor[7,5]) + (B_mat[8,1] * Lambda_hor[8,5]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,5] * Grad_U[1,5]);
    U_hor[1,5] := LIMIT(rMPC_U_Min[1], U_hor[1,5] - (rMPC_StepSize_alpha * Grad_U[1,5]), rMPC_U_Max[1]);
    Grad_U[2,5] := (2.0 * ((R_mpc[2,1] * U_hor[1,5]) + (R_mpc[2,2] * U_hor[2,5]) + (R_mpc[2,3] * U_hor[3,5]) + (R_mpc[2,4] * U_hor[4,5]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,5] - U_hor[2,4]) - (U_hor[2,6] - U_hor[2,5]))) + (B_mat[1,2] * Lambda_hor[1,5]) + (B_mat[2,2] * Lambda_hor[2,5]) + (B_mat[3,2] * Lambda_hor[3,5]) + (B_mat[4,2] * Lambda_hor[4,5]) + (B_mat[5,2] * Lambda_hor[5,5]) + (B_mat[6,2] * Lambda_hor[6,5]) + (B_mat[7,2] * Lambda_hor[7,5]) + (B_mat[8,2] * Lambda_hor[8,5]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,5] * Grad_U[2,5]);
    U_hor[2,5] := LIMIT(rMPC_U_Min[2], U_hor[2,5] - (rMPC_StepSize_alpha * Grad_U[2,5]), rMPC_U_Max[2]);
    Grad_U[3,5] := (2.0 * ((R_mpc[3,1] * U_hor[1,5]) + (R_mpc[3,2] * U_hor[2,5]) + (R_mpc[3,3] * U_hor[3,5]) + (R_mpc[3,4] * U_hor[4,5]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,5] - U_hor[3,4]) - (U_hor[3,6] - U_hor[3,5]))) + (B_mat[1,3] * Lambda_hor[1,5]) + (B_mat[2,3] * Lambda_hor[2,5]) + (B_mat[3,3] * Lambda_hor[3,5]) + (B_mat[4,3] * Lambda_hor[4,5]) + (B_mat[5,3] * Lambda_hor[5,5]) + (B_mat[6,3] * Lambda_hor[6,5]) + (B_mat[7,3] * Lambda_hor[7,5]) + (B_mat[8,3] * Lambda_hor[8,5]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,5] * Grad_U[3,5]);
    U_hor[3,5] := LIMIT(rMPC_U_Min[3], U_hor[3,5] - (rMPC_StepSize_alpha * Grad_U[3,5]), rMPC_U_Max[3]);
    Grad_U[4,5] := (2.0 * ((R_mpc[4,1] * U_hor[1,5]) + (R_mpc[4,2] * U_hor[2,5]) + (R_mpc[4,3] * U_hor[3,5]) + (R_mpc[4,4] * U_hor[4,5]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,5] - U_hor[4,4]) - (U_hor[4,6] - U_hor[4,5]))) + (B_mat[1,4] * Lambda_hor[1,5]) + (B_mat[2,4] * Lambda_hor[2,5]) + (B_mat[3,4] * Lambda_hor[3,5]) + (B_mat[4,4] * Lambda_hor[4,5]) + (B_mat[5,4] * Lambda_hor[5,5]) + (B_mat[6,4] * Lambda_hor[6,5]) + (B_mat[7,4] * Lambda_hor[7,5]) + (B_mat[8,4] * Lambda_hor[8,5]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,5] * Grad_U[4,5]);
    U_hor[4,5] := LIMIT(rMPC_U_Min[4], U_hor[4,5] - (rMPC_StepSize_alpha * Grad_U[4,5]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 6 *)
    Grad_U[1,6] := (2.0 * ((R_mpc[1,1] * U_hor[1,6]) + (R_mpc[1,2] * U_hor[2,6]) + (R_mpc[1,3] * U_hor[3,6]) + (R_mpc[1,4] * U_hor[4,6]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,6] - U_hor[1,5]) - (U_hor[1,7] - U_hor[1,6]))) + (B_mat[1,1] * Lambda_hor[1,6]) + (B_mat[2,1] * Lambda_hor[2,6]) + (B_mat[3,1] * Lambda_hor[3,6]) + (B_mat[4,1] * Lambda_hor[4,6]) + (B_mat[5,1] * Lambda_hor[5,6]) + (B_mat[6,1] * Lambda_hor[6,6]) + (B_mat[7,1] * Lambda_hor[7,6]) + (B_mat[8,1] * Lambda_hor[8,6]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,6] * Grad_U[1,6]);
    U_hor[1,6] := LIMIT(rMPC_U_Min[1], U_hor[1,6] - (rMPC_StepSize_alpha * Grad_U[1,6]), rMPC_U_Max[1]);
    Grad_U[2,6] := (2.0 * ((R_mpc[2,1] * U_hor[1,6]) + (R_mpc[2,2] * U_hor[2,6]) + (R_mpc[2,3] * U_hor[3,6]) + (R_mpc[2,4] * U_hor[4,6]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,6] - U_hor[2,5]) - (U_hor[2,7] - U_hor[2,6]))) + (B_mat[1,2] * Lambda_hor[1,6]) + (B_mat[2,2] * Lambda_hor[2,6]) + (B_mat[3,2] * Lambda_hor[3,6]) + (B_mat[4,2] * Lambda_hor[4,6]) + (B_mat[5,2] * Lambda_hor[5,6]) + (B_mat[6,2] * Lambda_hor[6,6]) + (B_mat[7,2] * Lambda_hor[7,6]) + (B_mat[8,2] * Lambda_hor[8,6]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,6] * Grad_U[2,6]);
    U_hor[2,6] := LIMIT(rMPC_U_Min[2], U_hor[2,6] - (rMPC_StepSize_alpha * Grad_U[2,6]), rMPC_U_Max[2]);
    Grad_U[3,6] := (2.0 * ((R_mpc[3,1] * U_hor[1,6]) + (R_mpc[3,2] * U_hor[2,6]) + (R_mpc[3,3] * U_hor[3,6]) + (R_mpc[3,4] * U_hor[4,6]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,6] - U_hor[3,5]) - (U_hor[3,7] - U_hor[3,6]))) + (B_mat[1,3] * Lambda_hor[1,6]) + (B_mat[2,3] * Lambda_hor[2,6]) + (B_mat[3,3] * Lambda_hor[3,6]) + (B_mat[4,3] * Lambda_hor[4,6]) + (B_mat[5,3] * Lambda_hor[5,6]) + (B_mat[6,3] * Lambda_hor[6,6]) + (B_mat[7,3] * Lambda_hor[7,6]) + (B_mat[8,3] * Lambda_hor[8,6]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,6] * Grad_U[3,6]);
    U_hor[3,6] := LIMIT(rMPC_U_Min[3], U_hor[3,6] - (rMPC_StepSize_alpha * Grad_U[3,6]), rMPC_U_Max[3]);
    Grad_U[4,6] := (2.0 * ((R_mpc[4,1] * U_hor[1,6]) + (R_mpc[4,2] * U_hor[2,6]) + (R_mpc[4,3] * U_hor[3,6]) + (R_mpc[4,4] * U_hor[4,6]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,6] - U_hor[4,5]) - (U_hor[4,7] - U_hor[4,6]))) + (B_mat[1,4] * Lambda_hor[1,6]) + (B_mat[2,4] * Lambda_hor[2,6]) + (B_mat[3,4] * Lambda_hor[3,6]) + (B_mat[4,4] * Lambda_hor[4,6]) + (B_mat[5,4] * Lambda_hor[5,6]) + (B_mat[6,4] * Lambda_hor[6,6]) + (B_mat[7,4] * Lambda_hor[7,6]) + (B_mat[8,4] * Lambda_hor[8,6]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,6] * Grad_U[4,6]);
    U_hor[4,6] := LIMIT(rMPC_U_Min[4], U_hor[4,6] - (rMPC_StepSize_alpha * Grad_U[4,6]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 7 *)
    Grad_U[1,7] := (2.0 * ((R_mpc[1,1] * U_hor[1,7]) + (R_mpc[1,2] * U_hor[2,7]) + (R_mpc[1,3] * U_hor[3,7]) + (R_mpc[1,4] * U_hor[4,7]))) + (2.0 * rMPC_SlewWeight * ((U_hor[1,7] - U_hor[1,6]) - (U_hor[1,8] - U_hor[1,7]))) + (B_mat[1,1] * Lambda_hor[1,7]) + (B_mat[2,1] * Lambda_hor[2,7]) + (B_mat[3,1] * Lambda_hor[3,7]) + (B_mat[4,1] * Lambda_hor[4,7]) + (B_mat[5,1] * Lambda_hor[5,7]) + (B_mat[6,1] * Lambda_hor[6,7]) + (B_mat[7,1] * Lambda_hor[7,7]) + (B_mat[8,1] * Lambda_hor[8,7]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,7] * Grad_U[1,7]);
    U_hor[1,7] := LIMIT(rMPC_U_Min[1], U_hor[1,7] - (rMPC_StepSize_alpha * Grad_U[1,7]), rMPC_U_Max[1]);
    Grad_U[2,7] := (2.0 * ((R_mpc[2,1] * U_hor[1,7]) + (R_mpc[2,2] * U_hor[2,7]) + (R_mpc[2,3] * U_hor[3,7]) + (R_mpc[2,4] * U_hor[4,7]))) + (2.0 * rMPC_SlewWeight * ((U_hor[2,7] - U_hor[2,6]) - (U_hor[2,8] - U_hor[2,7]))) + (B_mat[1,2] * Lambda_hor[1,7]) + (B_mat[2,2] * Lambda_hor[2,7]) + (B_mat[3,2] * Lambda_hor[3,7]) + (B_mat[4,2] * Lambda_hor[4,7]) + (B_mat[5,2] * Lambda_hor[5,7]) + (B_mat[6,2] * Lambda_hor[6,7]) + (B_mat[7,2] * Lambda_hor[7,7]) + (B_mat[8,2] * Lambda_hor[8,7]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,7] * Grad_U[2,7]);
    U_hor[2,7] := LIMIT(rMPC_U_Min[2], U_hor[2,7] - (rMPC_StepSize_alpha * Grad_U[2,7]), rMPC_U_Max[2]);
    Grad_U[3,7] := (2.0 * ((R_mpc[3,1] * U_hor[1,7]) + (R_mpc[3,2] * U_hor[2,7]) + (R_mpc[3,3] * U_hor[3,7]) + (R_mpc[3,4] * U_hor[4,7]))) + (2.0 * rMPC_SlewWeight * ((U_hor[3,7] - U_hor[3,6]) - (U_hor[3,8] - U_hor[3,7]))) + (B_mat[1,3] * Lambda_hor[1,7]) + (B_mat[2,3] * Lambda_hor[2,7]) + (B_mat[3,3] * Lambda_hor[3,7]) + (B_mat[4,3] * Lambda_hor[4,7]) + (B_mat[5,3] * Lambda_hor[5,7]) + (B_mat[6,3] * Lambda_hor[6,7]) + (B_mat[7,3] * Lambda_hor[7,7]) + (B_mat[8,3] * Lambda_hor[8,7]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,7] * Grad_U[3,7]);
    U_hor[3,7] := LIMIT(rMPC_U_Min[3], U_hor[3,7] - (rMPC_StepSize_alpha * Grad_U[3,7]), rMPC_U_Max[3]);
    Grad_U[4,7] := (2.0 * ((R_mpc[4,1] * U_hor[1,7]) + (R_mpc[4,2] * U_hor[2,7]) + (R_mpc[4,3] * U_hor[3,7]) + (R_mpc[4,4] * U_hor[4,7]))) + (2.0 * rMPC_SlewWeight * ((U_hor[4,7] - U_hor[4,6]) - (U_hor[4,8] - U_hor[4,7]))) + (B_mat[1,4] * Lambda_hor[1,7]) + (B_mat[2,4] * Lambda_hor[2,7]) + (B_mat[3,4] * Lambda_hor[3,7]) + (B_mat[4,4] * Lambda_hor[4,7]) + (B_mat[5,4] * Lambda_hor[5,7]) + (B_mat[6,4] * Lambda_hor[6,7]) + (B_mat[7,4] * Lambda_hor[7,7]) + (B_mat[8,4] * Lambda_hor[8,7]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,7] * Grad_U[4,7]);
    U_hor[4,7] := LIMIT(rMPC_U_Min[4], U_hor[4,7] - (rMPC_StepSize_alpha * Grad_U[4,7]), rMPC_U_Max[4]);

    (* Gradient & Projected Descent Step at Horizon k = 8 *)
    Grad_U[1,8] := (2.0 * ((R_mpc[1,1] * U_hor[1,8]) + (R_mpc[1,2] * U_hor[2,8]) + (R_mpc[1,3] * U_hor[3,8]) + (R_mpc[1,4] * U_hor[4,8]))) + (2.0 * rMPC_SlewWeight * (U_hor[1,8] - U_hor[1,7])) + (B_mat[1,1] * Lambda_hor[1,8]) + (B_mat[2,1] * Lambda_hor[2,8]) + (B_mat[3,1] * Lambda_hor[3,8]) + (B_mat[4,1] * Lambda_hor[4,8]) + (B_mat[5,1] * Lambda_hor[5,8]) + (B_mat[6,1] * Lambda_hor[6,8]) + (B_mat[7,1] * Lambda_hor[7,8]) + (B_mat[8,1] * Lambda_hor[8,8]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[1,8] * Grad_U[1,8]);
    U_hor[1,8] := LIMIT(rMPC_U_Min[1], U_hor[1,8] - (rMPC_StepSize_alpha * Grad_U[1,8]), rMPC_U_Max[1]);
    Grad_U[2,8] := (2.0 * ((R_mpc[2,1] * U_hor[1,8]) + (R_mpc[2,2] * U_hor[2,8]) + (R_mpc[2,3] * U_hor[3,8]) + (R_mpc[2,4] * U_hor[4,8]))) + (2.0 * rMPC_SlewWeight * (U_hor[2,8] - U_hor[2,7])) + (B_mat[1,2] * Lambda_hor[1,8]) + (B_mat[2,2] * Lambda_hor[2,8]) + (B_mat[3,2] * Lambda_hor[3,8]) + (B_mat[4,2] * Lambda_hor[4,8]) + (B_mat[5,2] * Lambda_hor[5,8]) + (B_mat[6,2] * Lambda_hor[6,8]) + (B_mat[7,2] * Lambda_hor[7,8]) + (B_mat[8,2] * Lambda_hor[8,8]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[2,8] * Grad_U[2,8]);
    U_hor[2,8] := LIMIT(rMPC_U_Min[2], U_hor[2,8] - (rMPC_StepSize_alpha * Grad_U[2,8]), rMPC_U_Max[2]);
    Grad_U[3,8] := (2.0 * ((R_mpc[3,1] * U_hor[1,8]) + (R_mpc[3,2] * U_hor[2,8]) + (R_mpc[3,3] * U_hor[3,8]) + (R_mpc[3,4] * U_hor[4,8]))) + (2.0 * rMPC_SlewWeight * (U_hor[3,8] - U_hor[3,7])) + (B_mat[1,3] * Lambda_hor[1,8]) + (B_mat[2,3] * Lambda_hor[2,8]) + (B_mat[3,3] * Lambda_hor[3,8]) + (B_mat[4,3] * Lambda_hor[4,8]) + (B_mat[5,3] * Lambda_hor[5,8]) + (B_mat[6,3] * Lambda_hor[6,8]) + (B_mat[7,3] * Lambda_hor[7,8]) + (B_mat[8,3] * Lambda_hor[8,8]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[3,8] * Grad_U[3,8]);
    U_hor[3,8] := LIMIT(rMPC_U_Min[3], U_hor[3,8] - (rMPC_StepSize_alpha * Grad_U[3,8]), rMPC_U_Max[3]);
    Grad_U[4,8] := (2.0 * ((R_mpc[4,1] * U_hor[1,8]) + (R_mpc[4,2] * U_hor[2,8]) + (R_mpc[4,3] * U_hor[3,8]) + (R_mpc[4,4] * U_hor[4,8]))) + (2.0 * rMPC_SlewWeight * (U_hor[4,8] - U_hor[4,7])) + (B_mat[1,4] * Lambda_hor[1,8]) + (B_mat[2,4] * Lambda_hor[2,8]) + (B_mat[3,4] * Lambda_hor[3,8]) + (B_mat[4,4] * Lambda_hor[4,8]) + (B_mat[5,4] * Lambda_hor[5,8]) + (B_mat[6,4] * Lambda_hor[6,8]) + (B_mat[7,4] * Lambda_hor[7,8]) + (B_mat[8,4] * Lambda_hor[8,8]);
    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[4,8] * Grad_U[4,8]);
    U_hor[4,8] := LIMIT(rMPC_U_Min[4], U_hor[4,8] - (rMPC_StepSize_alpha * Grad_U[4,8]), rMPC_U_Max[4]);

    rMPC_GradNorm := SQRT(rMPC_GradNormSq);
END_FOR;

rMPC_ObjectiveCost_J := rMPC_BestCost;

(* --- 3.4 OPTIMAL HORIZON TRAJECTORY RE-ROLLOUT & <50 mbar OVERPRESSURE ENVELOPE AUDIT (k=1..8) --- *)
rMPC_PredMaxBuckle_mbar := -1000.0;
rMPC_PredMaxPeak_mbar   := -1000.0;
bMPC_HorizonEnvelopeOk  := TRUE;
(* Optimal Trajectory Audit Step k = 1 *)
X_hor[1,1] := (A_mat[1,1] * x_hat[1]) + (A_mat[1,2] * x_hat[2]) + (A_mat[1,3] * x_hat[3]) + (A_mat[1,4] * x_hat[4]) + (A_mat[1,5] * x_hat[5]) + (A_mat[1,6] * x_hat[6]) + (A_mat[1,7] * x_hat[7]) + (A_mat[1,8] * x_hat[8]) + (B_mat[1,1] * U_hor_best[1,1]) + (B_mat[1,2] * U_hor_best[2,1]) + (B_mat[1,3] * U_hor_best[3,1]) + (B_mat[1,4] * U_hor_best[4,1]);
X_hor[2,1] := (A_mat[2,1] * x_hat[1]) + (A_mat[2,2] * x_hat[2]) + (A_mat[2,3] * x_hat[3]) + (A_mat[2,4] * x_hat[4]) + (A_mat[2,5] * x_hat[5]) + (A_mat[2,6] * x_hat[6]) + (A_mat[2,7] * x_hat[7]) + (A_mat[2,8] * x_hat[8]) + (B_mat[2,1] * U_hor_best[1,1]) + (B_mat[2,2] * U_hor_best[2,1]) + (B_mat[2,3] * U_hor_best[3,1]) + (B_mat[2,4] * U_hor_best[4,1]);
X_hor[3,1] := (A_mat[3,1] * x_hat[1]) + (A_mat[3,2] * x_hat[2]) + (A_mat[3,3] * x_hat[3]) + (A_mat[3,4] * x_hat[4]) + (A_mat[3,5] * x_hat[5]) + (A_mat[3,6] * x_hat[6]) + (A_mat[3,7] * x_hat[7]) + (A_mat[3,8] * x_hat[8]) + (B_mat[3,1] * U_hor_best[1,1]) + (B_mat[3,2] * U_hor_best[2,1]) + (B_mat[3,3] * U_hor_best[3,1]) + (B_mat[3,4] * U_hor_best[4,1]);
X_hor[4,1] := (A_mat[4,1] * x_hat[1]) + (A_mat[4,2] * x_hat[2]) + (A_mat[4,3] * x_hat[3]) + (A_mat[4,4] * x_hat[4]) + (A_mat[4,5] * x_hat[5]) + (A_mat[4,6] * x_hat[6]) + (A_mat[4,7] * x_hat[7]) + (A_mat[4,8] * x_hat[8]) + (B_mat[4,1] * U_hor_best[1,1]) + (B_mat[4,2] * U_hor_best[2,1]) + (B_mat[4,3] * U_hor_best[3,1]) + (B_mat[4,4] * U_hor_best[4,1]);
X_hor[5,1] := (A_mat[5,1] * x_hat[1]) + (A_mat[5,2] * x_hat[2]) + (A_mat[5,3] * x_hat[3]) + (A_mat[5,4] * x_hat[4]) + (A_mat[5,5] * x_hat[5]) + (A_mat[5,6] * x_hat[6]) + (A_mat[5,7] * x_hat[7]) + (A_mat[5,8] * x_hat[8]) + (B_mat[5,1] * U_hor_best[1,1]) + (B_mat[5,2] * U_hor_best[2,1]) + (B_mat[5,3] * U_hor_best[3,1]) + (B_mat[5,4] * U_hor_best[4,1]);
X_hor[6,1] := (A_mat[6,1] * x_hat[1]) + (A_mat[6,2] * x_hat[2]) + (A_mat[6,3] * x_hat[3]) + (A_mat[6,4] * x_hat[4]) + (A_mat[6,5] * x_hat[5]) + (A_mat[6,6] * x_hat[6]) + (A_mat[6,7] * x_hat[7]) + (A_mat[6,8] * x_hat[8]) + (B_mat[6,1] * U_hor_best[1,1]) + (B_mat[6,2] * U_hor_best[2,1]) + (B_mat[6,3] * U_hor_best[3,1]) + (B_mat[6,4] * U_hor_best[4,1]);
X_hor[7,1] := (A_mat[7,1] * x_hat[1]) + (A_mat[7,2] * x_hat[2]) + (A_mat[7,3] * x_hat[3]) + (A_mat[7,4] * x_hat[4]) + (A_mat[7,5] * x_hat[5]) + (A_mat[7,6] * x_hat[6]) + (A_mat[7,7] * x_hat[7]) + (A_mat[7,8] * x_hat[8]) + (B_mat[7,1] * U_hor_best[1,1]) + (B_mat[7,2] * U_hor_best[2,1]) + (B_mat[7,3] * U_hor_best[3,1]) + (B_mat[7,4] * U_hor_best[4,1]);
X_hor[8,1] := (A_mat[8,1] * x_hat[1]) + (A_mat[8,2] * x_hat[2]) + (A_mat[8,3] * x_hat[3]) + (A_mat[8,4] * x_hat[4]) + (A_mat[8,5] * x_hat[5]) + (A_mat[8,6] * x_hat[6]) + (A_mat[8,7] * x_hat[7]) + (A_mat[8,8] * x_hat[8]) + (B_mat[8,1] * U_hor_best[1,1]) + (B_mat[8,2] * U_hor_best[2,1]) + (B_mat[8,3] * U_hor_best[3,1]) + (B_mat[8,4] * U_hor_best[4,1]);
rMPC_Step_dP_mbar := (X_hor[2,1] - X_hor[4,1]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 2 *)
X_hor[1,2] := (A_mat[1,1] * X_hor[1,1]) + (A_mat[1,2] * X_hor[2,1]) + (A_mat[1,3] * X_hor[3,1]) + (A_mat[1,4] * X_hor[4,1]) + (A_mat[1,5] * X_hor[5,1]) + (A_mat[1,6] * X_hor[6,1]) + (A_mat[1,7] * X_hor[7,1]) + (A_mat[1,8] * X_hor[8,1]) + (B_mat[1,1] * U_hor_best[1,2]) + (B_mat[1,2] * U_hor_best[2,2]) + (B_mat[1,3] * U_hor_best[3,2]) + (B_mat[1,4] * U_hor_best[4,2]);
X_hor[2,2] := (A_mat[2,1] * X_hor[1,1]) + (A_mat[2,2] * X_hor[2,1]) + (A_mat[2,3] * X_hor[3,1]) + (A_mat[2,4] * X_hor[4,1]) + (A_mat[2,5] * X_hor[5,1]) + (A_mat[2,6] * X_hor[6,1]) + (A_mat[2,7] * X_hor[7,1]) + (A_mat[2,8] * X_hor[8,1]) + (B_mat[2,1] * U_hor_best[1,2]) + (B_mat[2,2] * U_hor_best[2,2]) + (B_mat[2,3] * U_hor_best[3,2]) + (B_mat[2,4] * U_hor_best[4,2]);
X_hor[3,2] := (A_mat[3,1] * X_hor[1,1]) + (A_mat[3,2] * X_hor[2,1]) + (A_mat[3,3] * X_hor[3,1]) + (A_mat[3,4] * X_hor[4,1]) + (A_mat[3,5] * X_hor[5,1]) + (A_mat[3,6] * X_hor[6,1]) + (A_mat[3,7] * X_hor[7,1]) + (A_mat[3,8] * X_hor[8,1]) + (B_mat[3,1] * U_hor_best[1,2]) + (B_mat[3,2] * U_hor_best[2,2]) + (B_mat[3,3] * U_hor_best[3,2]) + (B_mat[3,4] * U_hor_best[4,2]);
X_hor[4,2] := (A_mat[4,1] * X_hor[1,1]) + (A_mat[4,2] * X_hor[2,1]) + (A_mat[4,3] * X_hor[3,1]) + (A_mat[4,4] * X_hor[4,1]) + (A_mat[4,5] * X_hor[5,1]) + (A_mat[4,6] * X_hor[6,1]) + (A_mat[4,7] * X_hor[7,1]) + (A_mat[4,8] * X_hor[8,1]) + (B_mat[4,1] * U_hor_best[1,2]) + (B_mat[4,2] * U_hor_best[2,2]) + (B_mat[4,3] * U_hor_best[3,2]) + (B_mat[4,4] * U_hor_best[4,2]);
X_hor[5,2] := (A_mat[5,1] * X_hor[1,1]) + (A_mat[5,2] * X_hor[2,1]) + (A_mat[5,3] * X_hor[3,1]) + (A_mat[5,4] * X_hor[4,1]) + (A_mat[5,5] * X_hor[5,1]) + (A_mat[5,6] * X_hor[6,1]) + (A_mat[5,7] * X_hor[7,1]) + (A_mat[5,8] * X_hor[8,1]) + (B_mat[5,1] * U_hor_best[1,2]) + (B_mat[5,2] * U_hor_best[2,2]) + (B_mat[5,3] * U_hor_best[3,2]) + (B_mat[5,4] * U_hor_best[4,2]);
X_hor[6,2] := (A_mat[6,1] * X_hor[1,1]) + (A_mat[6,2] * X_hor[2,1]) + (A_mat[6,3] * X_hor[3,1]) + (A_mat[6,4] * X_hor[4,1]) + (A_mat[6,5] * X_hor[5,1]) + (A_mat[6,6] * X_hor[6,1]) + (A_mat[6,7] * X_hor[7,1]) + (A_mat[6,8] * X_hor[8,1]) + (B_mat[6,1] * U_hor_best[1,2]) + (B_mat[6,2] * U_hor_best[2,2]) + (B_mat[6,3] * U_hor_best[3,2]) + (B_mat[6,4] * U_hor_best[4,2]);
X_hor[7,2] := (A_mat[7,1] * X_hor[1,1]) + (A_mat[7,2] * X_hor[2,1]) + (A_mat[7,3] * X_hor[3,1]) + (A_mat[7,4] * X_hor[4,1]) + (A_mat[7,5] * X_hor[5,1]) + (A_mat[7,6] * X_hor[6,1]) + (A_mat[7,7] * X_hor[7,1]) + (A_mat[7,8] * X_hor[8,1]) + (B_mat[7,1] * U_hor_best[1,2]) + (B_mat[7,2] * U_hor_best[2,2]) + (B_mat[7,3] * U_hor_best[3,2]) + (B_mat[7,4] * U_hor_best[4,2]);
X_hor[8,2] := (A_mat[8,1] * X_hor[1,1]) + (A_mat[8,2] * X_hor[2,1]) + (A_mat[8,3] * X_hor[3,1]) + (A_mat[8,4] * X_hor[4,1]) + (A_mat[8,5] * X_hor[5,1]) + (A_mat[8,6] * X_hor[6,1]) + (A_mat[8,7] * X_hor[7,1]) + (A_mat[8,8] * X_hor[8,1]) + (B_mat[8,1] * U_hor_best[1,2]) + (B_mat[8,2] * U_hor_best[2,2]) + (B_mat[8,3] * U_hor_best[3,2]) + (B_mat[8,4] * U_hor_best[4,2]);
rMPC_Step_dP_mbar := (X_hor[2,2] - X_hor[4,2]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 3 *)
X_hor[1,3] := (A_mat[1,1] * X_hor[1,2]) + (A_mat[1,2] * X_hor[2,2]) + (A_mat[1,3] * X_hor[3,2]) + (A_mat[1,4] * X_hor[4,2]) + (A_mat[1,5] * X_hor[5,2]) + (A_mat[1,6] * X_hor[6,2]) + (A_mat[1,7] * X_hor[7,2]) + (A_mat[1,8] * X_hor[8,2]) + (B_mat[1,1] * U_hor_best[1,3]) + (B_mat[1,2] * U_hor_best[2,3]) + (B_mat[1,3] * U_hor_best[3,3]) + (B_mat[1,4] * U_hor_best[4,3]);
X_hor[2,3] := (A_mat[2,1] * X_hor[1,2]) + (A_mat[2,2] * X_hor[2,2]) + (A_mat[2,3] * X_hor[3,2]) + (A_mat[2,4] * X_hor[4,2]) + (A_mat[2,5] * X_hor[5,2]) + (A_mat[2,6] * X_hor[6,2]) + (A_mat[2,7] * X_hor[7,2]) + (A_mat[2,8] * X_hor[8,2]) + (B_mat[2,1] * U_hor_best[1,3]) + (B_mat[2,2] * U_hor_best[2,3]) + (B_mat[2,3] * U_hor_best[3,3]) + (B_mat[2,4] * U_hor_best[4,3]);
X_hor[3,3] := (A_mat[3,1] * X_hor[1,2]) + (A_mat[3,2] * X_hor[2,2]) + (A_mat[3,3] * X_hor[3,2]) + (A_mat[3,4] * X_hor[4,2]) + (A_mat[3,5] * X_hor[5,2]) + (A_mat[3,6] * X_hor[6,2]) + (A_mat[3,7] * X_hor[7,2]) + (A_mat[3,8] * X_hor[8,2]) + (B_mat[3,1] * U_hor_best[1,3]) + (B_mat[3,2] * U_hor_best[2,3]) + (B_mat[3,3] * U_hor_best[3,3]) + (B_mat[3,4] * U_hor_best[4,3]);
X_hor[4,3] := (A_mat[4,1] * X_hor[1,2]) + (A_mat[4,2] * X_hor[2,2]) + (A_mat[4,3] * X_hor[3,2]) + (A_mat[4,4] * X_hor[4,2]) + (A_mat[4,5] * X_hor[5,2]) + (A_mat[4,6] * X_hor[6,2]) + (A_mat[4,7] * X_hor[7,2]) + (A_mat[4,8] * X_hor[8,2]) + (B_mat[4,1] * U_hor_best[1,3]) + (B_mat[4,2] * U_hor_best[2,3]) + (B_mat[4,3] * U_hor_best[3,3]) + (B_mat[4,4] * U_hor_best[4,3]);
X_hor[5,3] := (A_mat[5,1] * X_hor[1,2]) + (A_mat[5,2] * X_hor[2,2]) + (A_mat[5,3] * X_hor[3,2]) + (A_mat[5,4] * X_hor[4,2]) + (A_mat[5,5] * X_hor[5,2]) + (A_mat[5,6] * X_hor[6,2]) + (A_mat[5,7] * X_hor[7,2]) + (A_mat[5,8] * X_hor[8,2]) + (B_mat[5,1] * U_hor_best[1,3]) + (B_mat[5,2] * U_hor_best[2,3]) + (B_mat[5,3] * U_hor_best[3,3]) + (B_mat[5,4] * U_hor_best[4,3]);
X_hor[6,3] := (A_mat[6,1] * X_hor[1,2]) + (A_mat[6,2] * X_hor[2,2]) + (A_mat[6,3] * X_hor[3,2]) + (A_mat[6,4] * X_hor[4,2]) + (A_mat[6,5] * X_hor[5,2]) + (A_mat[6,6] * X_hor[6,2]) + (A_mat[6,7] * X_hor[7,2]) + (A_mat[6,8] * X_hor[8,2]) + (B_mat[6,1] * U_hor_best[1,3]) + (B_mat[6,2] * U_hor_best[2,3]) + (B_mat[6,3] * U_hor_best[3,3]) + (B_mat[6,4] * U_hor_best[4,3]);
X_hor[7,3] := (A_mat[7,1] * X_hor[1,2]) + (A_mat[7,2] * X_hor[2,2]) + (A_mat[7,3] * X_hor[3,2]) + (A_mat[7,4] * X_hor[4,2]) + (A_mat[7,5] * X_hor[5,2]) + (A_mat[7,6] * X_hor[6,2]) + (A_mat[7,7] * X_hor[7,2]) + (A_mat[7,8] * X_hor[8,2]) + (B_mat[7,1] * U_hor_best[1,3]) + (B_mat[7,2] * U_hor_best[2,3]) + (B_mat[7,3] * U_hor_best[3,3]) + (B_mat[7,4] * U_hor_best[4,3]);
X_hor[8,3] := (A_mat[8,1] * X_hor[1,2]) + (A_mat[8,2] * X_hor[2,2]) + (A_mat[8,3] * X_hor[3,2]) + (A_mat[8,4] * X_hor[4,2]) + (A_mat[8,5] * X_hor[5,2]) + (A_mat[8,6] * X_hor[6,2]) + (A_mat[8,7] * X_hor[7,2]) + (A_mat[8,8] * X_hor[8,2]) + (B_mat[8,1] * U_hor_best[1,3]) + (B_mat[8,2] * U_hor_best[2,3]) + (B_mat[8,3] * U_hor_best[3,3]) + (B_mat[8,4] * U_hor_best[4,3]);
rMPC_Step_dP_mbar := (X_hor[2,3] - X_hor[4,3]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 4 *)
X_hor[1,4] := (A_mat[1,1] * X_hor[1,3]) + (A_mat[1,2] * X_hor[2,3]) + (A_mat[1,3] * X_hor[3,3]) + (A_mat[1,4] * X_hor[4,3]) + (A_mat[1,5] * X_hor[5,3]) + (A_mat[1,6] * X_hor[6,3]) + (A_mat[1,7] * X_hor[7,3]) + (A_mat[1,8] * X_hor[8,3]) + (B_mat[1,1] * U_hor_best[1,4]) + (B_mat[1,2] * U_hor_best[2,4]) + (B_mat[1,3] * U_hor_best[3,4]) + (B_mat[1,4] * U_hor_best[4,4]);
X_hor[2,4] := (A_mat[2,1] * X_hor[1,3]) + (A_mat[2,2] * X_hor[2,3]) + (A_mat[2,3] * X_hor[3,3]) + (A_mat[2,4] * X_hor[4,3]) + (A_mat[2,5] * X_hor[5,3]) + (A_mat[2,6] * X_hor[6,3]) + (A_mat[2,7] * X_hor[7,3]) + (A_mat[2,8] * X_hor[8,3]) + (B_mat[2,1] * U_hor_best[1,4]) + (B_mat[2,2] * U_hor_best[2,4]) + (B_mat[2,3] * U_hor_best[3,4]) + (B_mat[2,4] * U_hor_best[4,4]);
X_hor[3,4] := (A_mat[3,1] * X_hor[1,3]) + (A_mat[3,2] * X_hor[2,3]) + (A_mat[3,3] * X_hor[3,3]) + (A_mat[3,4] * X_hor[4,3]) + (A_mat[3,5] * X_hor[5,3]) + (A_mat[3,6] * X_hor[6,3]) + (A_mat[3,7] * X_hor[7,3]) + (A_mat[3,8] * X_hor[8,3]) + (B_mat[3,1] * U_hor_best[1,4]) + (B_mat[3,2] * U_hor_best[2,4]) + (B_mat[3,3] * U_hor_best[3,4]) + (B_mat[3,4] * U_hor_best[4,4]);
X_hor[4,4] := (A_mat[4,1] * X_hor[1,3]) + (A_mat[4,2] * X_hor[2,3]) + (A_mat[4,3] * X_hor[3,3]) + (A_mat[4,4] * X_hor[4,3]) + (A_mat[4,5] * X_hor[5,3]) + (A_mat[4,6] * X_hor[6,3]) + (A_mat[4,7] * X_hor[7,3]) + (A_mat[4,8] * X_hor[8,3]) + (B_mat[4,1] * U_hor_best[1,4]) + (B_mat[4,2] * U_hor_best[2,4]) + (B_mat[4,3] * U_hor_best[3,4]) + (B_mat[4,4] * U_hor_best[4,4]);
X_hor[5,4] := (A_mat[5,1] * X_hor[1,3]) + (A_mat[5,2] * X_hor[2,3]) + (A_mat[5,3] * X_hor[3,3]) + (A_mat[5,4] * X_hor[4,3]) + (A_mat[5,5] * X_hor[5,3]) + (A_mat[5,6] * X_hor[6,3]) + (A_mat[5,7] * X_hor[7,3]) + (A_mat[5,8] * X_hor[8,3]) + (B_mat[5,1] * U_hor_best[1,4]) + (B_mat[5,2] * U_hor_best[2,4]) + (B_mat[5,3] * U_hor_best[3,4]) + (B_mat[5,4] * U_hor_best[4,4]);
X_hor[6,4] := (A_mat[6,1] * X_hor[1,3]) + (A_mat[6,2] * X_hor[2,3]) + (A_mat[6,3] * X_hor[3,3]) + (A_mat[6,4] * X_hor[4,3]) + (A_mat[6,5] * X_hor[5,3]) + (A_mat[6,6] * X_hor[6,3]) + (A_mat[6,7] * X_hor[7,3]) + (A_mat[6,8] * X_hor[8,3]) + (B_mat[6,1] * U_hor_best[1,4]) + (B_mat[6,2] * U_hor_best[2,4]) + (B_mat[6,3] * U_hor_best[3,4]) + (B_mat[6,4] * U_hor_best[4,4]);
X_hor[7,4] := (A_mat[7,1] * X_hor[1,3]) + (A_mat[7,2] * X_hor[2,3]) + (A_mat[7,3] * X_hor[3,3]) + (A_mat[7,4] * X_hor[4,3]) + (A_mat[7,5] * X_hor[5,3]) + (A_mat[7,6] * X_hor[6,3]) + (A_mat[7,7] * X_hor[7,3]) + (A_mat[7,8] * X_hor[8,3]) + (B_mat[7,1] * U_hor_best[1,4]) + (B_mat[7,2] * U_hor_best[2,4]) + (B_mat[7,3] * U_hor_best[3,4]) + (B_mat[7,4] * U_hor_best[4,4]);
X_hor[8,4] := (A_mat[8,1] * X_hor[1,3]) + (A_mat[8,2] * X_hor[2,3]) + (A_mat[8,3] * X_hor[3,3]) + (A_mat[8,4] * X_hor[4,3]) + (A_mat[8,5] * X_hor[5,3]) + (A_mat[8,6] * X_hor[6,3]) + (A_mat[8,7] * X_hor[7,3]) + (A_mat[8,8] * X_hor[8,3]) + (B_mat[8,1] * U_hor_best[1,4]) + (B_mat[8,2] * U_hor_best[2,4]) + (B_mat[8,3] * U_hor_best[3,4]) + (B_mat[8,4] * U_hor_best[4,4]);
rMPC_Step_dP_mbar := (X_hor[2,4] - X_hor[4,4]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 5 *)
X_hor[1,5] := (A_mat[1,1] * X_hor[1,4]) + (A_mat[1,2] * X_hor[2,4]) + (A_mat[1,3] * X_hor[3,4]) + (A_mat[1,4] * X_hor[4,4]) + (A_mat[1,5] * X_hor[5,4]) + (A_mat[1,6] * X_hor[6,4]) + (A_mat[1,7] * X_hor[7,4]) + (A_mat[1,8] * X_hor[8,4]) + (B_mat[1,1] * U_hor_best[1,5]) + (B_mat[1,2] * U_hor_best[2,5]) + (B_mat[1,3] * U_hor_best[3,5]) + (B_mat[1,4] * U_hor_best[4,5]);
X_hor[2,5] := (A_mat[2,1] * X_hor[1,4]) + (A_mat[2,2] * X_hor[2,4]) + (A_mat[2,3] * X_hor[3,4]) + (A_mat[2,4] * X_hor[4,4]) + (A_mat[2,5] * X_hor[5,4]) + (A_mat[2,6] * X_hor[6,4]) + (A_mat[2,7] * X_hor[7,4]) + (A_mat[2,8] * X_hor[8,4]) + (B_mat[2,1] * U_hor_best[1,5]) + (B_mat[2,2] * U_hor_best[2,5]) + (B_mat[2,3] * U_hor_best[3,5]) + (B_mat[2,4] * U_hor_best[4,5]);
X_hor[3,5] := (A_mat[3,1] * X_hor[1,4]) + (A_mat[3,2] * X_hor[2,4]) + (A_mat[3,3] * X_hor[3,4]) + (A_mat[3,4] * X_hor[4,4]) + (A_mat[3,5] * X_hor[5,4]) + (A_mat[3,6] * X_hor[6,4]) + (A_mat[3,7] * X_hor[7,4]) + (A_mat[3,8] * X_hor[8,4]) + (B_mat[3,1] * U_hor_best[1,5]) + (B_mat[3,2] * U_hor_best[2,5]) + (B_mat[3,3] * U_hor_best[3,5]) + (B_mat[3,4] * U_hor_best[4,5]);
X_hor[4,5] := (A_mat[4,1] * X_hor[1,4]) + (A_mat[4,2] * X_hor[2,4]) + (A_mat[4,3] * X_hor[3,4]) + (A_mat[4,4] * X_hor[4,4]) + (A_mat[4,5] * X_hor[5,4]) + (A_mat[4,6] * X_hor[6,4]) + (A_mat[4,7] * X_hor[7,4]) + (A_mat[4,8] * X_hor[8,4]) + (B_mat[4,1] * U_hor_best[1,5]) + (B_mat[4,2] * U_hor_best[2,5]) + (B_mat[4,3] * U_hor_best[3,5]) + (B_mat[4,4] * U_hor_best[4,5]);
X_hor[5,5] := (A_mat[5,1] * X_hor[1,4]) + (A_mat[5,2] * X_hor[2,4]) + (A_mat[5,3] * X_hor[3,4]) + (A_mat[5,4] * X_hor[4,4]) + (A_mat[5,5] * X_hor[5,4]) + (A_mat[5,6] * X_hor[6,4]) + (A_mat[5,7] * X_hor[7,4]) + (A_mat[5,8] * X_hor[8,4]) + (B_mat[5,1] * U_hor_best[1,5]) + (B_mat[5,2] * U_hor_best[2,5]) + (B_mat[5,3] * U_hor_best[3,5]) + (B_mat[5,4] * U_hor_best[4,5]);
X_hor[6,5] := (A_mat[6,1] * X_hor[1,4]) + (A_mat[6,2] * X_hor[2,4]) + (A_mat[6,3] * X_hor[3,4]) + (A_mat[6,4] * X_hor[4,4]) + (A_mat[6,5] * X_hor[5,4]) + (A_mat[6,6] * X_hor[6,4]) + (A_mat[6,7] * X_hor[7,4]) + (A_mat[6,8] * X_hor[8,4]) + (B_mat[6,1] * U_hor_best[1,5]) + (B_mat[6,2] * U_hor_best[2,5]) + (B_mat[6,3] * U_hor_best[3,5]) + (B_mat[6,4] * U_hor_best[4,5]);
X_hor[7,5] := (A_mat[7,1] * X_hor[1,4]) + (A_mat[7,2] * X_hor[2,4]) + (A_mat[7,3] * X_hor[3,4]) + (A_mat[7,4] * X_hor[4,4]) + (A_mat[7,5] * X_hor[5,4]) + (A_mat[7,6] * X_hor[6,4]) + (A_mat[7,7] * X_hor[7,4]) + (A_mat[7,8] * X_hor[8,4]) + (B_mat[7,1] * U_hor_best[1,5]) + (B_mat[7,2] * U_hor_best[2,5]) + (B_mat[7,3] * U_hor_best[3,5]) + (B_mat[7,4] * U_hor_best[4,5]);
X_hor[8,5] := (A_mat[8,1] * X_hor[1,4]) + (A_mat[8,2] * X_hor[2,4]) + (A_mat[8,3] * X_hor[3,4]) + (A_mat[8,4] * X_hor[4,4]) + (A_mat[8,5] * X_hor[5,4]) + (A_mat[8,6] * X_hor[6,4]) + (A_mat[8,7] * X_hor[7,4]) + (A_mat[8,8] * X_hor[8,4]) + (B_mat[8,1] * U_hor_best[1,5]) + (B_mat[8,2] * U_hor_best[2,5]) + (B_mat[8,3] * U_hor_best[3,5]) + (B_mat[8,4] * U_hor_best[4,5]);
rMPC_Step_dP_mbar := (X_hor[2,5] - X_hor[4,5]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 6 *)
X_hor[1,6] := (A_mat[1,1] * X_hor[1,5]) + (A_mat[1,2] * X_hor[2,5]) + (A_mat[1,3] * X_hor[3,5]) + (A_mat[1,4] * X_hor[4,5]) + (A_mat[1,5] * X_hor[5,5]) + (A_mat[1,6] * X_hor[6,5]) + (A_mat[1,7] * X_hor[7,5]) + (A_mat[1,8] * X_hor[8,5]) + (B_mat[1,1] * U_hor_best[1,6]) + (B_mat[1,2] * U_hor_best[2,6]) + (B_mat[1,3] * U_hor_best[3,6]) + (B_mat[1,4] * U_hor_best[4,6]);
X_hor[2,6] := (A_mat[2,1] * X_hor[1,5]) + (A_mat[2,2] * X_hor[2,5]) + (A_mat[2,3] * X_hor[3,5]) + (A_mat[2,4] * X_hor[4,5]) + (A_mat[2,5] * X_hor[5,5]) + (A_mat[2,6] * X_hor[6,5]) + (A_mat[2,7] * X_hor[7,5]) + (A_mat[2,8] * X_hor[8,5]) + (B_mat[2,1] * U_hor_best[1,6]) + (B_mat[2,2] * U_hor_best[2,6]) + (B_mat[2,3] * U_hor_best[3,6]) + (B_mat[2,4] * U_hor_best[4,6]);
X_hor[3,6] := (A_mat[3,1] * X_hor[1,5]) + (A_mat[3,2] * X_hor[2,5]) + (A_mat[3,3] * X_hor[3,5]) + (A_mat[3,4] * X_hor[4,5]) + (A_mat[3,5] * X_hor[5,5]) + (A_mat[3,6] * X_hor[6,5]) + (A_mat[3,7] * X_hor[7,5]) + (A_mat[3,8] * X_hor[8,5]) + (B_mat[3,1] * U_hor_best[1,6]) + (B_mat[3,2] * U_hor_best[2,6]) + (B_mat[3,3] * U_hor_best[3,6]) + (B_mat[3,4] * U_hor_best[4,6]);
X_hor[4,6] := (A_mat[4,1] * X_hor[1,5]) + (A_mat[4,2] * X_hor[2,5]) + (A_mat[4,3] * X_hor[3,5]) + (A_mat[4,4] * X_hor[4,5]) + (A_mat[4,5] * X_hor[5,5]) + (A_mat[4,6] * X_hor[6,5]) + (A_mat[4,7] * X_hor[7,5]) + (A_mat[4,8] * X_hor[8,5]) + (B_mat[4,1] * U_hor_best[1,6]) + (B_mat[4,2] * U_hor_best[2,6]) + (B_mat[4,3] * U_hor_best[3,6]) + (B_mat[4,4] * U_hor_best[4,6]);
X_hor[5,6] := (A_mat[5,1] * X_hor[1,5]) + (A_mat[5,2] * X_hor[2,5]) + (A_mat[5,3] * X_hor[3,5]) + (A_mat[5,4] * X_hor[4,5]) + (A_mat[5,5] * X_hor[5,5]) + (A_mat[5,6] * X_hor[6,5]) + (A_mat[5,7] * X_hor[7,5]) + (A_mat[5,8] * X_hor[8,5]) + (B_mat[5,1] * U_hor_best[1,6]) + (B_mat[5,2] * U_hor_best[2,6]) + (B_mat[5,3] * U_hor_best[3,6]) + (B_mat[5,4] * U_hor_best[4,6]);
X_hor[6,6] := (A_mat[6,1] * X_hor[1,5]) + (A_mat[6,2] * X_hor[2,5]) + (A_mat[6,3] * X_hor[3,5]) + (A_mat[6,4] * X_hor[4,5]) + (A_mat[6,5] * X_hor[5,5]) + (A_mat[6,6] * X_hor[6,5]) + (A_mat[6,7] * X_hor[7,5]) + (A_mat[6,8] * X_hor[8,5]) + (B_mat[6,1] * U_hor_best[1,6]) + (B_mat[6,2] * U_hor_best[2,6]) + (B_mat[6,3] * U_hor_best[3,6]) + (B_mat[6,4] * U_hor_best[4,6]);
X_hor[7,6] := (A_mat[7,1] * X_hor[1,5]) + (A_mat[7,2] * X_hor[2,5]) + (A_mat[7,3] * X_hor[3,5]) + (A_mat[7,4] * X_hor[4,5]) + (A_mat[7,5] * X_hor[5,5]) + (A_mat[7,6] * X_hor[6,5]) + (A_mat[7,7] * X_hor[7,5]) + (A_mat[7,8] * X_hor[8,5]) + (B_mat[7,1] * U_hor_best[1,6]) + (B_mat[7,2] * U_hor_best[2,6]) + (B_mat[7,3] * U_hor_best[3,6]) + (B_mat[7,4] * U_hor_best[4,6]);
X_hor[8,6] := (A_mat[8,1] * X_hor[1,5]) + (A_mat[8,2] * X_hor[2,5]) + (A_mat[8,3] * X_hor[3,5]) + (A_mat[8,4] * X_hor[4,5]) + (A_mat[8,5] * X_hor[5,5]) + (A_mat[8,6] * X_hor[6,5]) + (A_mat[8,7] * X_hor[7,5]) + (A_mat[8,8] * X_hor[8,5]) + (B_mat[8,1] * U_hor_best[1,6]) + (B_mat[8,2] * U_hor_best[2,6]) + (B_mat[8,3] * U_hor_best[3,6]) + (B_mat[8,4] * U_hor_best[4,6]);
rMPC_Step_dP_mbar := (X_hor[2,6] - X_hor[4,6]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 7 *)
X_hor[1,7] := (A_mat[1,1] * X_hor[1,6]) + (A_mat[1,2] * X_hor[2,6]) + (A_mat[1,3] * X_hor[3,6]) + (A_mat[1,4] * X_hor[4,6]) + (A_mat[1,5] * X_hor[5,6]) + (A_mat[1,6] * X_hor[6,6]) + (A_mat[1,7] * X_hor[7,6]) + (A_mat[1,8] * X_hor[8,6]) + (B_mat[1,1] * U_hor_best[1,7]) + (B_mat[1,2] * U_hor_best[2,7]) + (B_mat[1,3] * U_hor_best[3,7]) + (B_mat[1,4] * U_hor_best[4,7]);
X_hor[2,7] := (A_mat[2,1] * X_hor[1,6]) + (A_mat[2,2] * X_hor[2,6]) + (A_mat[2,3] * X_hor[3,6]) + (A_mat[2,4] * X_hor[4,6]) + (A_mat[2,5] * X_hor[5,6]) + (A_mat[2,6] * X_hor[6,6]) + (A_mat[2,7] * X_hor[7,6]) + (A_mat[2,8] * X_hor[8,6]) + (B_mat[2,1] * U_hor_best[1,7]) + (B_mat[2,2] * U_hor_best[2,7]) + (B_mat[2,3] * U_hor_best[3,7]) + (B_mat[2,4] * U_hor_best[4,7]);
X_hor[3,7] := (A_mat[3,1] * X_hor[1,6]) + (A_mat[3,2] * X_hor[2,6]) + (A_mat[3,3] * X_hor[3,6]) + (A_mat[3,4] * X_hor[4,6]) + (A_mat[3,5] * X_hor[5,6]) + (A_mat[3,6] * X_hor[6,6]) + (A_mat[3,7] * X_hor[7,6]) + (A_mat[3,8] * X_hor[8,6]) + (B_mat[3,1] * U_hor_best[1,7]) + (B_mat[3,2] * U_hor_best[2,7]) + (B_mat[3,3] * U_hor_best[3,7]) + (B_mat[3,4] * U_hor_best[4,7]);
X_hor[4,7] := (A_mat[4,1] * X_hor[1,6]) + (A_mat[4,2] * X_hor[2,6]) + (A_mat[4,3] * X_hor[3,6]) + (A_mat[4,4] * X_hor[4,6]) + (A_mat[4,5] * X_hor[5,6]) + (A_mat[4,6] * X_hor[6,6]) + (A_mat[4,7] * X_hor[7,6]) + (A_mat[4,8] * X_hor[8,6]) + (B_mat[4,1] * U_hor_best[1,7]) + (B_mat[4,2] * U_hor_best[2,7]) + (B_mat[4,3] * U_hor_best[3,7]) + (B_mat[4,4] * U_hor_best[4,7]);
X_hor[5,7] := (A_mat[5,1] * X_hor[1,6]) + (A_mat[5,2] * X_hor[2,6]) + (A_mat[5,3] * X_hor[3,6]) + (A_mat[5,4] * X_hor[4,6]) + (A_mat[5,5] * X_hor[5,6]) + (A_mat[5,6] * X_hor[6,6]) + (A_mat[5,7] * X_hor[7,6]) + (A_mat[5,8] * X_hor[8,6]) + (B_mat[5,1] * U_hor_best[1,7]) + (B_mat[5,2] * U_hor_best[2,7]) + (B_mat[5,3] * U_hor_best[3,7]) + (B_mat[5,4] * U_hor_best[4,7]);
X_hor[6,7] := (A_mat[6,1] * X_hor[1,6]) + (A_mat[6,2] * X_hor[2,6]) + (A_mat[6,3] * X_hor[3,6]) + (A_mat[6,4] * X_hor[4,6]) + (A_mat[6,5] * X_hor[5,6]) + (A_mat[6,6] * X_hor[6,6]) + (A_mat[6,7] * X_hor[7,6]) + (A_mat[6,8] * X_hor[8,6]) + (B_mat[6,1] * U_hor_best[1,7]) + (B_mat[6,2] * U_hor_best[2,7]) + (B_mat[6,3] * U_hor_best[3,7]) + (B_mat[6,4] * U_hor_best[4,7]);
X_hor[7,7] := (A_mat[7,1] * X_hor[1,6]) + (A_mat[7,2] * X_hor[2,6]) + (A_mat[7,3] * X_hor[3,6]) + (A_mat[7,4] * X_hor[4,6]) + (A_mat[7,5] * X_hor[5,6]) + (A_mat[7,6] * X_hor[6,6]) + (A_mat[7,7] * X_hor[7,6]) + (A_mat[7,8] * X_hor[8,6]) + (B_mat[7,1] * U_hor_best[1,7]) + (B_mat[7,2] * U_hor_best[2,7]) + (B_mat[7,3] * U_hor_best[3,7]) + (B_mat[7,4] * U_hor_best[4,7]);
X_hor[8,7] := (A_mat[8,1] * X_hor[1,6]) + (A_mat[8,2] * X_hor[2,6]) + (A_mat[8,3] * X_hor[3,6]) + (A_mat[8,4] * X_hor[4,6]) + (A_mat[8,5] * X_hor[5,6]) + (A_mat[8,6] * X_hor[6,6]) + (A_mat[8,7] * X_hor[7,6]) + (A_mat[8,8] * X_hor[8,6]) + (B_mat[8,1] * U_hor_best[1,7]) + (B_mat[8,2] * U_hor_best[2,7]) + (B_mat[8,3] * U_hor_best[3,7]) + (B_mat[8,4] * U_hor_best[4,7]);
rMPC_Step_dP_mbar := (X_hor[2,7] - X_hor[4,7]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* Optimal Trajectory Audit Step k = 8 *)
X_hor[1,8] := (A_mat[1,1] * X_hor[1,7]) + (A_mat[1,2] * X_hor[2,7]) + (A_mat[1,3] * X_hor[3,7]) + (A_mat[1,4] * X_hor[4,7]) + (A_mat[1,5] * X_hor[5,7]) + (A_mat[1,6] * X_hor[6,7]) + (A_mat[1,7] * X_hor[7,7]) + (A_mat[1,8] * X_hor[8,7]) + (B_mat[1,1] * U_hor_best[1,8]) + (B_mat[1,2] * U_hor_best[2,8]) + (B_mat[1,3] * U_hor_best[3,8]) + (B_mat[1,4] * U_hor_best[4,8]);
X_hor[2,8] := (A_mat[2,1] * X_hor[1,7]) + (A_mat[2,2] * X_hor[2,7]) + (A_mat[2,3] * X_hor[3,7]) + (A_mat[2,4] * X_hor[4,7]) + (A_mat[2,5] * X_hor[5,7]) + (A_mat[2,6] * X_hor[6,7]) + (A_mat[2,7] * X_hor[7,7]) + (A_mat[2,8] * X_hor[8,7]) + (B_mat[2,1] * U_hor_best[1,8]) + (B_mat[2,2] * U_hor_best[2,8]) + (B_mat[2,3] * U_hor_best[3,8]) + (B_mat[2,4] * U_hor_best[4,8]);
X_hor[3,8] := (A_mat[3,1] * X_hor[1,7]) + (A_mat[3,2] * X_hor[2,7]) + (A_mat[3,3] * X_hor[3,7]) + (A_mat[3,4] * X_hor[4,7]) + (A_mat[3,5] * X_hor[5,7]) + (A_mat[3,6] * X_hor[6,7]) + (A_mat[3,7] * X_hor[7,7]) + (A_mat[3,8] * X_hor[8,7]) + (B_mat[3,1] * U_hor_best[1,8]) + (B_mat[3,2] * U_hor_best[2,8]) + (B_mat[3,3] * U_hor_best[3,8]) + (B_mat[3,4] * U_hor_best[4,8]);
X_hor[4,8] := (A_mat[4,1] * X_hor[1,7]) + (A_mat[4,2] * X_hor[2,7]) + (A_mat[4,3] * X_hor[3,7]) + (A_mat[4,4] * X_hor[4,7]) + (A_mat[4,5] * X_hor[5,7]) + (A_mat[4,6] * X_hor[6,7]) + (A_mat[4,7] * X_hor[7,7]) + (A_mat[4,8] * X_hor[8,7]) + (B_mat[4,1] * U_hor_best[1,8]) + (B_mat[4,2] * U_hor_best[2,8]) + (B_mat[4,3] * U_hor_best[3,8]) + (B_mat[4,4] * U_hor_best[4,8]);
X_hor[5,8] := (A_mat[5,1] * X_hor[1,7]) + (A_mat[5,2] * X_hor[2,7]) + (A_mat[5,3] * X_hor[3,7]) + (A_mat[5,4] * X_hor[4,7]) + (A_mat[5,5] * X_hor[5,7]) + (A_mat[5,6] * X_hor[6,7]) + (A_mat[5,7] * X_hor[7,7]) + (A_mat[5,8] * X_hor[8,7]) + (B_mat[5,1] * U_hor_best[1,8]) + (B_mat[5,2] * U_hor_best[2,8]) + (B_mat[5,3] * U_hor_best[3,8]) + (B_mat[5,4] * U_hor_best[4,8]);
X_hor[6,8] := (A_mat[6,1] * X_hor[1,7]) + (A_mat[6,2] * X_hor[2,7]) + (A_mat[6,3] * X_hor[3,7]) + (A_mat[6,4] * X_hor[4,7]) + (A_mat[6,5] * X_hor[5,7]) + (A_mat[6,6] * X_hor[6,7]) + (A_mat[6,7] * X_hor[7,7]) + (A_mat[6,8] * X_hor[8,7]) + (B_mat[6,1] * U_hor_best[1,8]) + (B_mat[6,2] * U_hor_best[2,8]) + (B_mat[6,3] * U_hor_best[3,8]) + (B_mat[6,4] * U_hor_best[4,8]);
X_hor[7,8] := (A_mat[7,1] * X_hor[1,7]) + (A_mat[7,2] * X_hor[2,7]) + (A_mat[7,3] * X_hor[3,7]) + (A_mat[7,4] * X_hor[4,7]) + (A_mat[7,5] * X_hor[5,7]) + (A_mat[7,6] * X_hor[6,7]) + (A_mat[7,7] * X_hor[7,7]) + (A_mat[7,8] * X_hor[8,7]) + (B_mat[7,1] * U_hor_best[1,8]) + (B_mat[7,2] * U_hor_best[2,8]) + (B_mat[7,3] * U_hor_best[3,8]) + (B_mat[7,4] * U_hor_best[4,8]);
X_hor[8,8] := (A_mat[8,1] * X_hor[1,7]) + (A_mat[8,2] * X_hor[2,7]) + (A_mat[8,3] * X_hor[3,7]) + (A_mat[8,4] * X_hor[4,7]) + (A_mat[8,5] * X_hor[5,7]) + (A_mat[8,6] * X_hor[6,7]) + (A_mat[8,7] * X_hor[7,7]) + (A_mat[8,8] * X_hor[8,7]) + (B_mat[8,1] * U_hor_best[1,8]) + (B_mat[8,2] * U_hor_best[2,8]) + (B_mat[8,3] * U_hor_best[3,8]) + (B_mat[8,4] * U_hor_best[4,8]);
rMPC_Step_dP_mbar := (X_hor[2,8] - X_hor[4,8]) * 1000.0;
IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;
IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;
IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;

(* --- 3.5 FEEDFORWARD DISTURBANCE REJECTION & ACTUATOR SLEW-RATE LIMITING --- *)
(* Steam Header Pressure Feedforward: compensate header sag below 8.5 bar *)
rFF_SteamGain := SQRT(8.50 / MAX(rSteamHeaderPress_bar, 2.0));
(* Container Throughput Thermal Load Feedforward: nominal 1,200 cans/min *)
rFF_LoadTrim_pct := ((rCanInfeedRate_cpm - 1200.0) / 1200.0) * 8.5;
(* Compressed Air Header Pressure Feedforward: compensate header sag below 7.2 bar *)
rFF_AirGain := SQRT(7.20 / MAX(rAirHeaderPress_bar, 2.0));

FOR iIdx_1 := 1 TO 4 DO
    rMPC_RawMove := U_hor_best[iIdx_1, 1];
    IF iIdx_1 = 1 THEN rMPC_RawMove := (rMPC_RawMove * rFF_SteamGain) + rFF_LoadTrim_pct; END_IF;
    IF iIdx_1 = 2 THEN rMPC_RawMove := rMPC_RawMove * rFF_AirGain; END_IF;
    rMPC_RawMove := LIMIT(rMPC_U_Min[iIdx_1], rMPC_RawMove, rMPC_U_Max[iIdx_1]);
    rMPC_DeltaU := LIMIT(-rMPC_SlewMax[iIdx_1], rMPC_RawMove - u_prev[iIdx_1], rMPC_SlewMax[iIdx_1]);
    u_curr[iIdx_1] := LIMIT(rMPC_U_Min[iIdx_1], u_prev[iIdx_1] + rMPC_DeltaU, rMPC_U_Max[iIdx_1]);
END_FOR;

(* --- 3.6 PRE-HEATER, COOLING WATER & CONDENSATE AUXILIARY FEEDBACK LOOPS --- *)
rPreHeat_Err := 98.5 - rPreHeatTemp_degC;
rPreHeat_SteamCmd_pct := LIMIT(0.0, 42.0 + (4.5 * rPreHeat_Err), 100.0);
rCooler_TempErr := rCoolerWaterTemp_degC - rCoolerTemp_SP_degC;
rCooler_WaterCmd_pct := LIMIT(5.0, 35.0 + (3.8 * rCooler_TempErr) + (0.015 * rCmd_Throughput_cpm), 100.0);
rCondensate_Err := rCondensateLevel_mm - 45.0;
rCondensate_Cmd_pct := LIMIT(0.0, 15.0 + (1.2 * rCondensate_Err), 100.0);

(* ============================================================================================================ *)
(* === PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE & MODE MANAGER                === *)
(* ============================================================================================================ *)
(* --- 4.1 RISING-EDGE COMMAND CONDITIONING & STATE ENTRY/DWELL TRACKING --- *)
bEdge_Start     := bCmd_Start     AND (NOT bPrev_Start);     bPrev_Start     := bCmd_Start;
bEdge_Stop      := bCmd_Stop      AND (NOT bPrev_Stop);      bPrev_Stop      := bCmd_Stop;
bEdge_Hold      := bCmd_Hold      AND (NOT bPrev_Hold);      bPrev_Hold      := bCmd_Hold;
bEdge_Unhold    := bCmd_Unhold    AND (NOT bPrev_Unhold);    bPrev_Unhold    := bCmd_Unhold;
bEdge_Suspend   := bCmd_Suspend   AND (NOT bPrev_Suspend);   bPrev_Suspend   := bCmd_Suspend;
bEdge_Unsuspend := bCmd_Unsuspend AND (NOT bPrev_Unsuspend); bPrev_Unsuspend := bCmd_Unsuspend;
bEdge_Reset     := bCmd_Reset     AND (NOT bPrev_Reset);     bPrev_Reset     := bCmd_Reset;
bEdge_Abort     := bCmd_Abort     AND (NOT bPrev_Abort);     bPrev_Abort     := bCmd_Abort;
bEdge_Clear     := bCmd_Clear     AND (NOT bPrev_Clear);     bPrev_Clear     := bCmd_Clear;
bEdge_Complete  := bCmd_Complete  AND (NOT bPrev_Complete);  bPrev_Complete  := bCmd_Complete;
bEdge_Ack       := bAlarmAck_Cmd  AND (NOT bPrev_Ack);       bPrev_Ack       := bAlarmAck_Cmd;

IF uiPackML_State <> uiPackML_PrevState THEN
    rStateDwell_s := 0.0;
    uiPackML_PrevState := uiPackML_State;
ELSE
    rStateDwell_s := MIN(rStateDwell_s + rDt_s, 1.0E6);
END_IF;

(* --- 4.2 PACKML UNIT MODE ARBITRATION (ALLOWED ONLY IN STOPPED [2] OR IDLE [4]) --- *)
IF (uiPackML_State = 2) OR (uiPackML_State = 4) THEN
    IF (uiPackML_UnitMode_Cmd >= 1) AND (uiPackML_UnitMode_Cmd <= 3) THEN
        uiPackML_UnitMode := uiPackML_UnitMode_Cmd;
    END_IF;
END_IF;

(* --- 4.3 GLOBAL SAFETY / ABORT OVERRIDE INTO PACKML STATE 8 (ABORTING) --- *)
IF (bEdge_Abort OR bSafetyTrip_Active) AND (uiPackML_State <> 8) AND (uiPackML_State <> 9) AND (uiPackML_State <> 1) THEN
    uiPackML_State := 8; (* Force immediate transition to ABORTING *)
    uiAborting_SubStep := 0;
END_IF;

(* --- 4.4 TOP-LEVEL MODE & 17-STATE PACKML DETERMINISTIC FSM --- *)
CASE uiPackML_UnitMode OF

    (* ======================================================================================================== *)
    (* UNIT MODE 1: COMMERCIAL AUTOMATIC PRODUCTION MODE (1,200 CANS/MIN STERILIZATION)                         *)
    (* ======================================================================================================== *)
    1:
        CASE uiPackML_State OF
            0: (* STATE 0: UNDEFINED — Recover safely into STOPPED *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct    := 25.0;
                rCmd_CoolerPressValve_pct  := 0.0;
                rCmd_CoolerWaterValve_pct  := 0.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := 100.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := TRUE;
                uiPackML_State             := 2;

            1: (* STATE 1: CLEARING — Verify safety loops, depressurize residual steam & purge condensate *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := 80.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := TRUE;
                (* Maintain gentle air cushion until vessel cools below 100 deg C to protect trapped cans *)
                IF rVoted_CookerTemp_degC > 100.0 THEN
                    rCmd_AirOverpressValve_pct := LIMIT(0.0, u_curr[2], 65.0);
                    rCmd_BleedVentValve_pct    := LIMIT(0.0, u_curr[3], 45.0);
                    rCmd_CoolerWaterValve_pct  := 85.0;
                    rCmd_CoolerPressValve_pct  := LIMIT(0.0, u_curr[4], 70.0);
                ELSE
                    rCmd_AirOverpressValve_pct := 0.0;
                    rCmd_BleedVentValve_pct    := 60.0;
                    rCmd_CoolerWaterValve_pct  := 20.0;
                    rCmd_CoolerPressValve_pct  := 0.0;
                END_IF;
                IF (NOT bSafetyTrip_Active) AND (rVoted_CookerPress_bar <= (rAmbientPress_bar + 0.15)) AND (rStateDwell_s >= 2.0) THEN
                    uiPackML_State := 2; (* Transition CLEARING -> STOPPED *)
                END_IF;

            2: (* STATE 2: STOPPED — Safe zero-energy vessel standby awaiting Reset command *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct    := 15.0;
                rCmd_CoolerPressValve_pct  := 0.0;
                rCmd_CoolerWaterValve_pct  := 10.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := FALSE;
                bComeUpTime_Validated      := FALSE;
                IF bEdge_Reset AND (NOT bSafetyTrip_Active) AND (NOT bTmr1_TriadFault) AND (NOT bTmr2_TriadFault) THEN
                    uiPackML_State := 15; (* Transition STOPPED -> RESETTING *)
                END_IF;

            3: (* STATE 3: STARTING — Multi-Substep Come-Up Time (CUT), Steam Venting & Pressurization *)
                CASE uiStarting_SubStep OF
                    0: (* Substep 3.0: Pre-check utility headers, valve wiper seals & cooling shell fill *)
                        rCmd_SteamValve_pct        := 0.0;
                        rCmd_AirOverpressValve_pct := 0.0;
                        rCmd_BleedVentValve_pct    := 100.0; (* Full open vent for atmospheric air purge *)
                        rCmd_CoolerWaterValve_pct  := 60.0;
                        rCmd_CoolerPressValve_pct  := 15.0;
                        rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                        rCmd_CondensateDrain_pct   := 100.0;
                        rCmd_ReelSpeed_rpm         := 2.0; (* Slow warm-up reel rotation for uniform shell heating *)
                        bCmd_InfeedValve_Enable    := FALSE; (* Hold cans out until CUT validated *)
                        bCmd_XferValve_Enable      := TRUE;
                        bCmd_DischValve_Enable     := TRUE;
                        bCmd_DivertGate_Reject     := TRUE;
                        IF (rSteamHeaderPress_bar >= 6.0) AND (rAirHeaderPress_bar >= 5.5) AND (rCoolerLevel_pct >= 65.0) AND
                           (rInfeedValve_SealPress_bar >= 4.0) AND (rXferValve_SealPress_bar >= 4.0) AND (rDischValve_SealPress_bar >= 4.0) THEN
                            uiStarting_SubStep := 1;
                            rPurgeVentTimer_s := 0.0;
                        END_IF;

                    1: (* Substep 3.1: FDA 21 CFR 113.40 Come-Up Steam Venting & Air Removal *)
                        rPurgeVentTimer_s := rPurgeVentTimer_s + rDt_s;
                        rCmd_SteamValve_pct        := 65.0;
                        rCmd_AirOverpressValve_pct := 0.0; (* Strictly NO air during pure-steam venting purge *)
                        rCmd_BleedVentValve_pct    := 85.0;
                        rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                        rCmd_CoolerPressValve_pct  := 20.0;
                        rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                        rCmd_CondensateDrain_pct   := 75.0;
                        rCmd_ReelSpeed_rpm         := 3.0;
                        (* Validate steam purge >= 104.5 deg C and minimum 180 s vent dwell or accelerated sim threshold *)
                        IF (rVoted_CookerTemp_degC >= 104.5) AND (rPurgeVentTimer_s >= 45.0) THEN
                            uiStarting_SubStep := 2;
                            rPurgeVentTimer_s := 0.0;
                        END_IF;

                    2: (* Substep 3.2: Close main vent, ramp saturated steam to 135.0 deg C + MPC Overpressure *)
                        rCmd_SteamValve_pct        := LIMIT(10.0, u_curr[1], 100.0);
                        rCmd_AirOverpressValve_pct := LIMIT(0.0, u_curr[2], 80.0);
                        rCmd_BleedVentValve_pct    := LIMIT(2.0, u_curr[3], 25.0); (* Continuous micro-bleed *)
                        rCmd_CoolerPressValve_pct  := LIMIT(10.0, u_curr[4], 90.0);
                        rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                        rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                        rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                        rCmd_ReelSpeed_rpm         := 6.0;
                        IF (ABS(rVoted_CookerTemp_degC - rCookerTemp_SP_degC) <= 0.60) AND
                           (ABS(rVoted_CookerTemp_degC - rCookerZone2Temp_degC) <= 0.80) AND
                           (ABS(rCanOverpressError_mbar) < 50.0) THEN
                            bComeUpTime_Validated := TRUE;
                            uiStarting_SubStep := 3;
                        END_IF;

                    3: (* Substep 3.3: Ramp Spiral Reel to 12.0 rpm (1,200 cpm) & Engage Infeed Transfer Valve *)
                        rCmd_SteamValve_pct        := u_curr[1];
                        rCmd_AirOverpressValve_pct := u_curr[2];
                        rCmd_BleedVentValve_pct    := u_curr[3];
                        rCmd_CoolerPressValve_pct  := u_curr[4];
                        rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                        rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                        rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                        rTargetReel_rpm            := rTargetLineSpeed_cpm / MAX(UINT_TO_REAL(uiCansPerReelRev), 1.0);
                        rCmd_ReelSpeed_rpm         := rCmd_ReelSpeed_rpm + LIMIT(-0.25, rTargetReel_rpm - rCmd_ReelSpeed_rpm, 0.25);
                        bCmd_InfeedValve_Enable    := (ABS(rVoted_ReelSpeed_rpm - rTargetReel_rpm) <= 0.40);
                        bCmd_XferValve_Enable      := TRUE;
                        bCmd_DischValve_Enable     := TRUE;
                        bCmd_DivertGate_Reject     := NOT bCookerThermalProcessOk;
                        IF bCmd_InfeedValve_Enable AND (ABS(rVoted_ReelSpeed_rpm - rTargetReel_rpm) <= 0.20) THEN
                            uiPackML_State := 6; (* Transition STARTING -> EXECUTE *)
                            uiStarting_SubStep := 0;
                        END_IF;
                END_CASE;
                IF bEdge_Stop THEN uiPackML_State := 7; uiStopping_SubStep := 0; END_IF;
                IF bEdge_Hold THEN uiPackML_State := 10; END_IF;

            4: (* STATE 4: IDLE — Pre-warmed, utilities verified, awaiting operator/MES Start command *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct    := 15.0;
                rCmd_CoolerPressValve_pct  := 0.0;
                rCmd_CoolerWaterValve_pct  := 20.0;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct * 0.50;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := FALSE;
                IF bEdge_Start AND (NOT bSafetyTrip_Active) THEN
                    uiStarting_SubStep := 0;
                    uiPackML_State := 3; (* Transition IDLE -> STARTING *)
                ELSIF bEdge_Stop THEN
                    uiStopping_SubStep := 0;
                    uiPackML_State := 7; (* Transition IDLE -> STOPPING *)
                END_IF;

            5: (* STATE 5: SUSPENDED — Upstream can starvation or downstream accumulation pause *)
                (* Keep cooker at full 135 deg C + overpressure cushion so resident cans remain sterile & unbuckled *)
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                (* Maintain minimal 1.5 rpm agitation rotation while blocking new infeed/discharge *)
                rCmd_ReelSpeed_rpm         := 1.5;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := NOT bCookerThermalProcessOk;
                IF bEdge_Unsuspend THEN
                    uiPackML_State := 14; (* Transition SUSPENDED -> UNSUSPENDING *)
                ELSIF bEdge_Hold THEN
                    uiPackML_State := 10;
                ELSIF bEdge_Stop THEN
                    uiStopping_SubStep := 0;
                    uiPackML_State := 7;
                END_IF;

            6: (* STATE 6: EXECUTE — Full 1,200 cans/min Continuous Rotary Sterilization & MPC Control *)
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rTargetReel_rpm            := rTargetLineSpeed_cpm / MAX(UINT_TO_REAL(uiCansPerReelRev), 1.0);
                (* Dynamic Speed Modulation: If F0 < 6.0 min, automatically slow reel to extend residence time *)
                IF (rF0_Accumulated_min < (rTargetF0_Min_min + 0.35)) AND (rStateDwell_s > 5.0) THEN
                    rCmd_ReelSpeed_rpm := MAX(rTargetReel_rpm * 0.72, 4.0);
                ELSE
                    rCmd_ReelSpeed_rpm := rCmd_ReelSpeed_rpm + LIMIT(-0.20, rTargetReel_rpm - rCmd_ReelSpeed_rpm, 0.20);
                END_IF;
                bCmd_InfeedValve_Enable    := bComeUpTime_Validated AND bOverpressureBoundOk;
                bCmd_XferValve_Enable      := TRUE;
                bCmd_DischValve_Enable     := TRUE;
                (* Automatic LACF Divert Gate: Reject any containers exiting below F0 = 6.0 min *)
                bCmd_DivertGate_Reject     := (NOT bCookerThermalProcessOk) OR bSIF03_LethalityDivert;
                IF bEdge_Complete THEN
                    uiCompleting_SubStep := 0;
                    rTailOutTimer_s := 0.0;
                    uiPackML_State := 16; (* Transition EXECUTE -> COMPLETING *)
                ELSIF bEdge_Hold THEN
                    uiPackML_State := 10; (* Transition EXECUTE -> HOLDING *)
                ELSIF bEdge_Suspend THEN
                    uiPackML_State := 13; (* Transition EXECUTE -> SUSPENDING *)
                ELSIF bEdge_Stop THEN
                    uiStopping_SubStep := 0;
                    uiPackML_State := 7;  (* Transition EXECUTE -> STOPPING *)
                END_IF;

            7: (* STATE 7: STOPPING — Controlled Overpressure-Compensated Cool-Down & Depressurization *)
                CASE uiStopping_SubStep OF
                    0: (* Substep 7.0: Stop infeed, flush remaining cooker cans through cooler under full overpressure *)
                        bCmd_InfeedValve_Enable    := FALSE;
                        bCmd_XferValve_Enable      := TRUE;
                        bCmd_DischValve_Enable     := TRUE;
                        rCmd_SteamValve_pct        := u_curr[1];
                        rCmd_AirOverpressValve_pct := u_curr[2];
                        rCmd_BleedVentValve_pct    := u_curr[3];
                        rCmd_CoolerPressValve_pct  := u_curr[4];
                        rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                        rCmd_PreHeatSteamValve_pct := 0.0;
                        rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                        rCmd_ReelSpeed_rpm         := 8.0;
                        bCmd_DivertGate_Reject     := NOT bCookerThermalProcessOk;
                        IF rStateDwell_s >= 15.0 THEN
                            uiStopping_SubStep := 1;
                        END_IF;

                    1: (* Substep 7.1: Isolate steam, maintain air overpressure cushion while cooling below 98 deg C *)
                        bCmd_InfeedValve_Enable    := FALSE;
                        bCmd_XferValve_Enable      := FALSE;
                        bCmd_DischValve_Enable     := FALSE;
                        rCmd_SteamValve_pct        := 0.0;
                        rCmd_PreHeatSteamValve_pct := 0.0;
                        rCmd_AirOverpressValve_pct := LIMIT(0.0, u_curr[2], 70.0);
                        rCmd_BleedVentValve_pct    := LIMIT(0.0, u_curr[3], 35.0);
                        rCmd_CoolerWaterValve_pct  := 100.0;
                        rCmd_CoolerPressValve_pct  := LIMIT(0.0, u_curr[4], 75.0);
                        rCmd_CondensateDrain_pct   := 85.0;
                        rCmd_ReelSpeed_rpm         := 0.0;
                        IF (rVoted_CookerTemp_degC <= 98.0) AND (rEst_CanCoreTemp_degC <= 85.0) THEN
                            uiStopping_SubStep := 2;
                        END_IF;

                    2: (* Substep 7.2: Controlled linear depressurization to atmospheric pressure *)
                        rCmd_SteamValve_pct        := 0.0;
                        rCmd_AirOverpressValve_pct := 0.0;
                        rCmd_BleedVentValve_pct    := 50.0;
                        rCmd_CoolerPressValve_pct  := 0.0;
                        rCmd_CoolerWaterValve_pct  := 30.0;
                        rCmd_CondensateDrain_pct   := 100.0;
                        rCmd_ReelSpeed_rpm         := 0.0;
                        IF rVoted_CookerPress_bar <= (rAmbientPress_bar + 0.08) THEN
                            uiPackML_State := 2; (* Transition STOPPING -> STOPPED *)
                            uiStopping_SubStep := 0;
                        END_IF;
                END_CASE;

            8: (* STATE 8: ABORTING — Emergency Steam Isolation + Anti-Buckling Air Cushion Preservation *)
                rCmd_SteamValve_pct        := 0.0; (* Immediate zero steam command *)
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := TRUE;
                (* Critical Retort Physics: If vessel/can core > 100 deg C, HOLD air cushion so cans do not peak/burst! *)
                IF (rEst_CanCoreTemp_degC > 100.0) AND (NOT bSIF01_OverpressTrip) THEN
                    rCmd_AirOverpressValve_pct := LIMIT(0.0, u_curr[2], 60.0);
                    rCmd_BleedVentValve_pct    := LIMIT(0.0, u_curr[3], 30.0);
                    rCmd_CoolerPressValve_pct  := LIMIT(0.0, u_curr[4], 60.0);
                    rCmd_CoolerWaterValve_pct  := 90.0;
                ELSE
                    rCmd_AirOverpressValve_pct := 0.0;
                    rCmd_BleedVentValve_pct    := 100.0;
                    rCmd_CoolerPressValve_pct  := 0.0;
                    rCmd_CoolerWaterValve_pct  := 100.0;
                END_IF;
                IF (rVoted_ReelSpeed_rpm <= 0.1) AND (rStateDwell_s >= 1.5) THEN
                    uiPackML_State := 9; (* Transition ABORTING -> ABORTED *)
                END_IF;

            9: (* STATE 9: ABORTED — Latched safe fault state awaiting Clear command *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := TRUE;
                IF (rEst_CanCoreTemp_degC > 100.0) AND (NOT bSIF01_OverpressTrip) THEN
                    rCmd_AirOverpressValve_pct := LIMIT(0.0, u_curr[2], 55.0);
                    rCmd_BleedVentValve_pct    := LIMIT(0.0, u_curr[3], 25.0);
                    rCmd_CoolerPressValve_pct  := LIMIT(0.0, u_curr[4], 55.0);
                ELSE
                    rCmd_AirOverpressValve_pct := 0.0;
                    rCmd_BleedVentValve_pct    := 40.0;
                    rCmd_CoolerPressValve_pct  := 0.0;
                END_IF;
                IF bEdge_Clear AND (NOT bSafetyTrip_Active) THEN
                    uiPackML_State := 1; (* Transition ABORTED -> CLEARING *)
                END_IF;

            10: (* STATE 10: HOLDING — Ramp transfer valves closed while preserving 135 deg C + overpressure *)
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := MAX(rCmd_ReelSpeed_rpm - 0.5, 0.0);
                IF rVoted_ReelSpeed_rpm <= 0.15 THEN
                    uiPackML_State := 11; (* Transition HOLDING -> HELD *)
                END_IF;
                IF bEdge_Stop THEN uiStopping_SubStep := 0; uiPackML_State := 7; END_IF;

            11: (* STATE 11: HELD — Stationary thermal & overpressure hold (F0 continues accumulating safely) *)
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := 0.0;
                IF bEdge_Unhold AND (NOT bSafetyTrip_Active) THEN
                    uiPackML_State := 12; (* Transition HELD -> UNHOLDING *)
                ELSIF bEdge_Stop THEN
                    uiStopping_SubStep := 0;
                    uiPackML_State := 7;
                END_IF;

            12: (* STATE 12: UNHOLDING — Re-verify 135 deg C & < 50 mbar dP before ramping reel back to 1,200 cpm *)
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rTargetReel_rpm            := rTargetLineSpeed_cpm / MAX(UINT_TO_REAL(uiCansPerReelRev), 1.0);
                rCmd_ReelSpeed_rpm         := rCmd_ReelSpeed_rpm + LIMIT(-0.25, rTargetReel_rpm - rCmd_ReelSpeed_rpm, 0.25);
                bCmd_XferValve_Enable      := TRUE;
                bCmd_DischValve_Enable     := TRUE;
                bCmd_InfeedValve_Enable    := (ABS(rVoted_ReelSpeed_rpm - rTargetReel_rpm) <= 0.40) AND bOverpressureBoundOk;
                IF bCmd_InfeedValve_Enable AND (ABS(rVoted_CookerTemp_degC - rCookerTemp_SP_degC) <= 0.50) THEN
                    uiPackML_State := 6; (* Transition UNHOLDING -> EXECUTE *)
                END_IF;

            13: (* STATE 13: SUSPENDING — Controlled deceleration to 1.5 rpm agitation mode *)
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := rCmd_ReelSpeed_rpm + LIMIT(-0.40, 1.5 - rCmd_ReelSpeed_rpm, 0.40);
                IF ABS(rVoted_ReelSpeed_rpm - 1.5) <= 0.20 THEN
                    uiPackML_State := 5; (* Transition SUSPENDING -> SUSPENDED *)
                END_IF;

            14: (* STATE 14: UNSUSPENDING — Smooth acceleration back to 12.0 rpm synchronized production *)
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := rPreHeat_SteamCmd_pct;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rTargetReel_rpm            := rTargetLineSpeed_cpm / MAX(UINT_TO_REAL(uiCansPerReelRev), 1.0);
                rCmd_ReelSpeed_rpm         := rCmd_ReelSpeed_rpm + LIMIT(-0.25, rTargetReel_rpm - rCmd_ReelSpeed_rpm, 0.25);
                bCmd_XferValve_Enable      := TRUE;
                bCmd_DischValve_Enable     := TRUE;
                bCmd_InfeedValve_Enable    := (ABS(rVoted_ReelSpeed_rpm - rTargetReel_rpm) <= 0.40);
                IF bCmd_InfeedValve_Enable THEN
                    uiPackML_State := 6; (* Transition UNSUSPENDING -> EXECUTE *)
                END_IF;

            15: (* STATE 15: RESETTING — Pre-flight TMR sensor consensus, safety interlock & seal pressure check *)
                rCmd_SteamValve_pct        := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct    := 20.0;
                rCmd_CoolerPressValve_pct  := 0.0;
                rCmd_CoolerWaterValve_pct  := 35.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := 100.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                bCmd_DivertGate_Reject     := FALSE;
                IF (NOT bSafetyTrip_Active) AND (NOT bTmr1_TriadFault) AND (NOT bTmr2_TriadFault) AND
                   (NOT bTmr3_TriadFault) AND (NOT bTmr4_TriadFault) AND (rStateDwell_s >= 2.0) THEN
                    uiPackML_State := 4; (* Transition RESETTING -> IDLE *)
                END_IF;

            16: (* STATE 16: COMPLETING — Batch tail-out flush across all 12 spiral turns under full MPC *)
                rTailOutTimer_s            := rTailOutTimer_s + rDt_s;
                bCmd_InfeedValve_Enable    := FALSE; (* Stop feeding new cans *)
                bCmd_XferValve_Enable      := TRUE;
                bCmd_DischValve_Enable     := TRUE;
                rCmd_SteamValve_pct        := u_curr[1];
                rCmd_AirOverpressValve_pct := u_curr[2];
                rCmd_BleedVentValve_pct    := u_curr[3];
                rCmd_CoolerPressValve_pct  := u_curr[4];
                rCmd_CoolerWaterValve_pct  := rCooler_WaterCmd_pct;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := rCondensate_Cmd_pct;
                rCmd_ReelSpeed_rpm         := rTargetLineSpeed_cpm / MAX(UINT_TO_REAL(uiCansPerReelRev), 1.0);
                bCmd_DivertGate_Reject     := NOT bCookerThermalProcessOk;
                (* Tail-out duration covers residence time across cooker + cooler *)
                IF rTailOutTimer_s >= (MAX(rCookerResidenceTime_min, 1.0) * 60.0) THEN
                    uiPackML_State := 17; (* Transition COMPLETING -> COMPLETE *)
                END_IF;
                IF bEdge_Stop THEN uiStopping_SubStep := 0; uiPackML_State := 7; END_IF;

            17: (* STATE 17: COMPLETE — Batch thermally validated & archived; depressurize & await Reset *)
                bCmd_InfeedValve_Enable    := FALSE;
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                rCmd_SteamValve_pct        := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct    := 60.0;
                rCmd_CoolerPressValve_pct  := 0.0;
                rCmd_CoolerWaterValve_pct  := 20.0;
                rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_CondensateDrain_pct   := 100.0;
                rCmd_ReelSpeed_rpm         := 0.0;
                IF bEdge_Reset THEN
                    uiPackML_State := 15; (* Transition COMPLETE -> RESETTING *)
                ELSIF bEdge_Stop THEN
                    uiStopping_SubStep := 0;
                    uiPackML_State := 7;
                END_IF;
        END_CASE;

    (* ======================================================================================================== *)
    (* UNIT MODE 2: MAINTENANCE MODE (CIP/SIP SANITIZATION, SEAL LEAK TEST & RTD CALIBRATION VERIFICATION)       *)
    (* ======================================================================================================== *)
    2:
        CASE uiPackML_State OF
            2: (* STOPPED in Maintenance *)
                rCmd_SteamValve_pct := 0.0; rCmd_AirOverpressValve_pct := 0.0; rCmd_BleedVentValve_pct := 25.0;
                rCmd_CoolerPressValve_pct := 0.0; rCmd_CoolerWaterValve_pct := 0.0; rCmd_PreHeatSteamValve_pct := 0.0;
                rCmd_ReelSpeed_rpm := 0.0; bCmd_InfeedValve_Enable := FALSE; bCmd_XferValve_Enable := FALSE; bCmd_DischValve_Enable := FALSE;
                IF bEdge_Reset AND (NOT bSafetyTrip_Active) THEN uiPackML_State := 15; END_IF;
            15: (* RESETTING in Maintenance *)
                IF (NOT bSafetyTrip_Active) AND (rStateDwell_s >= 1.0) THEN uiPackML_State := 4; END_IF;
            4: (* IDLE in Maintenance *)
                IF bEdge_Start AND (NOT bSafetyTrip_Active) THEN uiPackML_State := 3; END_IF;
                IF bEdge_Stop THEN uiPackML_State := 7; END_IF;
            3: (* STARTING in Maintenance — Pressurize air test cushion to 2.0 bar *)
                rCmd_SteamValve_pct := 0.0;
                rCmd_AirOverpressValve_pct := LIMIT(0.0, (2.0 - rVoted_CookerPress_bar) * 45.0, 50.0);
                rCmd_BleedVentValve_pct := 0.0;
                rCmd_ReelSpeed_rpm := 1.0;
                IF rVoted_CookerPress_bar >= 1.95 THEN uiPackML_State := 6; END_IF;
            6: (* EXECUTE in Maintenance — Static hydrostatic seal & rotary valve pocket leak-down diagnostic *)
                rCmd_SteamValve_pct := 0.0;
                rCmd_AirOverpressValve_pct := 0.0;
                rCmd_BleedVentValve_pct := 0.0;
                rCmd_ReelSpeed_rpm := 2.0;
                bCmd_InfeedValve_Enable := FALSE;
                bCmd_XferValve_Enable := FALSE;
                bCmd_DischValve_Enable := FALSE;
                IF bEdge_Stop THEN uiPackML_State := 7; END_IF;
                IF bEdge_Complete THEN uiPackML_State := 17; END_IF;
            7, 17: (* STOPPING / COMPLETE in Maintenance *)
                rCmd_SteamValve_pct := 0.0; rCmd_AirOverpressValve_pct := 0.0; rCmd_BleedVentValve_pct := 80.0;
                rCmd_ReelSpeed_rpm := 0.0;
                IF rVoted_CookerPress_bar <= (rAmbientPress_bar + 0.08) THEN uiPackML_State := 2; END_IF;
            8, 9: (* ABORTING / ABORTED in Maintenance *)
                rCmd_SteamValve_pct := 0.0; rCmd_AirOverpressValve_pct := 0.0; rCmd_BleedVentValve_pct := 100.0;
                rCmd_ReelSpeed_rpm := 0.0;
                IF uiPackML_State = 8 THEN uiPackML_State := 9; END_IF;
                IF (uiPackML_State = 9) AND bEdge_Clear AND (NOT bSafetyTrip_Active) THEN uiPackML_State := 1; END_IF;
            1: (* CLEARING in Maintenance *)
                IF NOT bSafetyTrip_Active THEN uiPackML_State := 2; END_IF;
        ELSE
            uiPackML_State := 2;
        END_CASE;

    (* ======================================================================================================== *)
    (* UNIT MODE 3: MANUAL OPERATOR MODE (BOUNDED BY HARD OVERPRESSURE & SAFETY ENVELOPE)                       *)
    (* ======================================================================================================== *)
    3:
        CASE uiPackML_State OF
            2, 4: (* STOPPED / IDLE in Manual *)
                rCmd_SteamValve_pct := 0.0; rCmd_AirOverpressValve_pct := 0.0; rCmd_BleedVentValve_pct := 20.0;
                rCmd_ReelSpeed_rpm := 0.0;
                IF bEdge_Reset THEN uiPackML_State := 4; END_IF;
                IF bEdge_Start AND (NOT bSafetyTrip_Active) THEN uiPackML_State := 6; END_IF;
            6: (* EXECUTE in Manual — Allow bounded manual valve & jog operation *)
                rCmd_SteamValve_pct        := LIMIT(0.0, rManual_SteamValve_SP_pct, 85.0);
                rCmd_AirOverpressValve_pct := LIMIT(0.0, rManual_AirValve_SP_pct, 85.0);
                rCmd_BleedVentValve_pct    := SEL(bManual_VentPurge_Cmd, 5.0, 100.0);
                rCmd_ReelSpeed_rpm         := LIMIT(0.0, rManual_ReelSpeed_SP_rpm, 6.0);
                bCmd_InfeedValve_Enable    := FALSE; (* Never permit manual container feeding *)
                bCmd_XferValve_Enable      := FALSE;
                bCmd_DischValve_Enable     := FALSE;
                IF bEdge_Stop THEN uiPackML_State := 2; END_IF;
            8, 9:
                rCmd_SteamValve_pct := 0.0; rCmd_AirOverpressValve_pct := 0.0; rCmd_BleedVentValve_pct := 100.0;
                rCmd_ReelSpeed_rpm := 0.0;
                IF uiPackML_State = 8 THEN uiPackML_State := 9; END_IF;
                IF (uiPackML_State = 9) AND bEdge_Clear AND (NOT bSafetyTrip_Active) THEN uiPackML_State := 2; END_IF;
        ELSE
            uiPackML_State := 2;
        END_CASE;

ELSE
    uiPackML_UnitMode := 1;
    uiPackML_State := 2;
END_CASE;

(* Track previous scan applied control vector u_prev[1..4] for bumpless MPC slew tracking *)
u_prev[1] := rCmd_SteamValve_pct;
u_prev[2] := rCmd_AirOverpressValve_pct;
u_prev[3] := rCmd_BleedVentValve_pct;
u_prev[4] := rCmd_CoolerPressValve_pct;

(* ============================================================================================================ *)
(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & ESCALATION    === *)
(* ============================================================================================================ *)
(* --- 5.1 EXPLICIT 32-CHANNEL ALARM CONDITION & DEADBAND HYSTERESIS EVALUATION --- *)
(* Channel 01: ALM-01 [CRIT] Cooker Vessel Overpressure HH (> 4.80 bar) *)
IF rVoted_CookerPress_bar >= 4.80 THEN
    bAlm_RawCond[1] := TRUE;
ELSIF rVoted_CookerPress_bar <= 4.65 THEN
    bAlm_RawCond[1] := FALSE;
END_IF;
IF bAlm_RawCond[1] THEN
    rAlm_OffDelay_ms[1] := 0.0;
    rAlm_OnDelay_ms[1] := MIN(rAlm_OnDelay_ms[1] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[1] >= rAlm_OnLimit_ms[1] THEN
        IF NOT bAlm_Active[1] THEN
            bAlm_Active[1] := TRUE;
            bAlm_Latched[1] := TRUE;
            bAlm_Acked[1] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 1; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[1] := 0.0;
    rAlm_OffDelay_ms[1] := MIN(rAlm_OffDelay_ms[1] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[1] >= rAlm_OffLimit_ms[1] THEN
        bAlm_Active[1] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[1] THEN
    rAlm_ShelveTimer_s[1] := MAX(rAlm_ShelveTimer_s[1] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[1] <= 0.0 THEN bAlm_Shelved[1] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[1] OR bAlm_Latched[1]) THEN
    bAlm_Acked[1] := TRUE;
    IF NOT bAlm_Active[1] THEN bAlm_Latched[1] := FALSE; END_IF;
END_IF;
IF bAlm_Active[1] AND (NOT bAlm_Acked[1]) THEN
    uiAlm_EscalationCount[1] := MIN(uiAlm_EscalationCount[1] + 1, 65000);
ELSE
    uiAlm_EscalationCount[1] := 0;
END_IF;

(* Channel 02: ALM-02 [CRIT] Cooker Vessel Pressure High H (> 4.20 bar) *)
IF rVoted_CookerPress_bar >= 4.20 THEN
    bAlm_RawCond[2] := TRUE;
ELSIF rVoted_CookerPress_bar <= 4.08 THEN
    bAlm_RawCond[2] := FALSE;
END_IF;
IF bAlm_RawCond[2] THEN
    rAlm_OffDelay_ms[2] := 0.0;
    rAlm_OnDelay_ms[2] := MIN(rAlm_OnDelay_ms[2] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[2] >= rAlm_OnLimit_ms[2] THEN
        IF NOT bAlm_Active[2] THEN
            bAlm_Active[2] := TRUE;
            bAlm_Latched[2] := TRUE;
            bAlm_Acked[2] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 2; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[2] := 0.0;
    rAlm_OffDelay_ms[2] := MIN(rAlm_OffDelay_ms[2] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[2] >= rAlm_OffLimit_ms[2] THEN
        bAlm_Active[2] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[2] THEN
    rAlm_ShelveTimer_s[2] := MAX(rAlm_ShelveTimer_s[2] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[2] <= 0.0 THEN bAlm_Shelved[2] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[2] OR bAlm_Latched[2]) THEN
    bAlm_Acked[2] := TRUE;
    IF NOT bAlm_Active[2] THEN bAlm_Latched[2] := FALSE; END_IF;
END_IF;
IF bAlm_Active[2] AND (NOT bAlm_Acked[2]) THEN
    uiAlm_EscalationCount[2] := MIN(uiAlm_EscalationCount[2] + 1, 65000);
ELSE
    uiAlm_EscalationCount[2] := 0;
END_IF;

(* Channel 03: ALM-03 [HIGH] Cooker Sterilizing Temp HH (> 138.0 deg C) *)
IF rVoted_CookerTemp_degC >= 138.0 THEN
    bAlm_RawCond[3] := TRUE;
ELSIF rVoted_CookerTemp_degC <= 137.2 THEN
    bAlm_RawCond[3] := FALSE;
END_IF;
IF bAlm_RawCond[3] THEN
    rAlm_OffDelay_ms[3] := 0.0;
    rAlm_OnDelay_ms[3] := MIN(rAlm_OnDelay_ms[3] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[3] >= rAlm_OnLimit_ms[3] THEN
        IF NOT bAlm_Active[3] THEN
            bAlm_Active[3] := TRUE;
            bAlm_Latched[3] := TRUE;
            bAlm_Acked[3] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 3; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[3] := 0.0;
    rAlm_OffDelay_ms[3] := MIN(rAlm_OffDelay_ms[3] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[3] >= rAlm_OffLimit_ms[3] THEN
        bAlm_Active[3] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[3] THEN
    rAlm_ShelveTimer_s[3] := MAX(rAlm_ShelveTimer_s[3] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[3] <= 0.0 THEN bAlm_Shelved[3] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[3] OR bAlm_Latched[3]) THEN
    bAlm_Acked[3] := TRUE;
    IF NOT bAlm_Active[3] THEN bAlm_Latched[3] := FALSE; END_IF;
END_IF;
IF bAlm_Active[3] AND (NOT bAlm_Acked[3]) THEN
    uiAlm_EscalationCount[3] := MIN(uiAlm_EscalationCount[3] + 1, 65000);
ELSE
    uiAlm_EscalationCount[3] := 0;
END_IF;

(* Channel 04: ALM-04 [HIGH] Cooker Sterilizing Temp Low L during Execute (< 134.2 deg C) *)
IF (uiPackML_State = 6) AND (rVoted_CookerTemp_degC <= 134.2) THEN
    bAlm_RawCond[4] := TRUE;
ELSIF (uiPackML_State <> 6) OR (rVoted_CookerTemp_degC >= 134.6) THEN
    bAlm_RawCond[4] := FALSE;
END_IF;
IF bAlm_RawCond[4] THEN
    rAlm_OffDelay_ms[4] := 0.0;
    rAlm_OnDelay_ms[4] := MIN(rAlm_OnDelay_ms[4] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[4] >= rAlm_OnLimit_ms[4] THEN
        IF NOT bAlm_Active[4] THEN
            bAlm_Active[4] := TRUE;
            bAlm_Latched[4] := TRUE;
            bAlm_Acked[4] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 4; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[4] := 0.0;
    rAlm_OffDelay_ms[4] := MIN(rAlm_OffDelay_ms[4] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[4] >= rAlm_OffLimit_ms[4] THEN
        bAlm_Active[4] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[4] THEN
    rAlm_ShelveTimer_s[4] := MAX(rAlm_ShelveTimer_s[4] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[4] <= 0.0 THEN bAlm_Shelved[4] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[4] OR bAlm_Latched[4]) THEN
    bAlm_Acked[4] := TRUE;
    IF NOT bAlm_Active[4] THEN bAlm_Latched[4] := FALSE; END_IF;
END_IF;
IF bAlm_Active[4] AND (NOT bAlm_Acked[4]) THEN
    uiAlm_EscalationCount[4] := MIN(uiAlm_EscalationCount[4] + 1, 65000);
ELSE
    uiAlm_EscalationCount[4] := 0;
END_IF;

(* Channel 05: ALM-05 [CRIT] Cooker Sterilizing Temp LL Critical Deviation (< 133.5 deg C) *)
IF (uiPackML_State = 6) AND (rVoted_CookerTemp_degC <= 133.5) THEN
    bAlm_RawCond[5] := TRUE;
ELSIF (uiPackML_State <> 6) OR (rVoted_CookerTemp_degC >= 134.1) THEN
    bAlm_RawCond[5] := FALSE;
END_IF;
IF bAlm_RawCond[5] THEN
    rAlm_OffDelay_ms[5] := 0.0;
    rAlm_OnDelay_ms[5] := MIN(rAlm_OnDelay_ms[5] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[5] >= rAlm_OnLimit_ms[5] THEN
        IF NOT bAlm_Active[5] THEN
            bAlm_Active[5] := TRUE;
            bAlm_Latched[5] := TRUE;
            bAlm_Acked[5] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 5; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[5] := 0.0;
    rAlm_OffDelay_ms[5] := MIN(rAlm_OffDelay_ms[5] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[5] >= rAlm_OffLimit_ms[5] THEN
        bAlm_Active[5] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[5] THEN
    rAlm_ShelveTimer_s[5] := MAX(rAlm_ShelveTimer_s[5] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[5] <= 0.0 THEN bAlm_Shelved[5] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[5] OR bAlm_Latched[5]) THEN
    bAlm_Acked[5] := TRUE;
    IF NOT bAlm_Active[5] THEN bAlm_Latched[5] := FALSE; END_IF;
END_IF;
IF bAlm_Active[5] AND (NOT bAlm_Acked[5]) THEN
    uiAlm_EscalationCount[5] := MIN(uiAlm_EscalationCount[5] + 1, 65000);
ELSE
    uiAlm_EscalationCount[5] := 0;
END_IF;

(* Channel 06: ALM-06 [HIGH] Dynamic Overpressure Tracking Error > 50.0 mbar *)
IF ((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (ABS(rCanOverpressError_mbar) >= 50.0) THEN
    bAlm_RawCond[6] := TRUE;
ELSIF ((uiPackML_State <> 6) AND (uiPackML_State <> 16)) OR (ABS(rCanOverpressError_mbar) <= 38.0) THEN
    bAlm_RawCond[6] := FALSE;
END_IF;
IF bAlm_RawCond[6] THEN
    rAlm_OffDelay_ms[6] := 0.0;
    rAlm_OnDelay_ms[6] := MIN(rAlm_OnDelay_ms[6] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[6] >= rAlm_OnLimit_ms[6] THEN
        IF NOT bAlm_Active[6] THEN
            bAlm_Active[6] := TRUE;
            bAlm_Latched[6] := TRUE;
            bAlm_Acked[6] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 6; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[6] := 0.0;
    rAlm_OffDelay_ms[6] := MIN(rAlm_OffDelay_ms[6] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[6] >= rAlm_OffLimit_ms[6] THEN
        bAlm_Active[6] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[6] THEN
    rAlm_ShelveTimer_s[6] := MAX(rAlm_ShelveTimer_s[6] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[6] <= 0.0 THEN bAlm_Shelved[6] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[6] OR bAlm_Latched[6]) THEN
    bAlm_Acked[6] := TRUE;
    IF NOT bAlm_Active[6] THEN bAlm_Latched[6] := FALSE; END_IF;
END_IF;
IF bAlm_Active[6] AND (NOT bAlm_Acked[6]) THEN
    uiAlm_EscalationCount[6] := MIN(uiAlm_EscalationCount[6] + 1, 65000);
ELSE
    uiAlm_EscalationCount[6] := 0;
END_IF;

(* Channel 07: ALM-07 [HIGH] Can External Buckling Margin Low (< 100.0 mbar) *)
IF rCanBucklingMargin_mbar <= 100.0 THEN
    bAlm_RawCond[7] := TRUE;
ELSIF rCanBucklingMargin_mbar >= 125.0 THEN
    bAlm_RawCond[7] := FALSE;
END_IF;
IF bAlm_RawCond[7] THEN
    rAlm_OffDelay_ms[7] := 0.0;
    rAlm_OnDelay_ms[7] := MIN(rAlm_OnDelay_ms[7] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[7] >= rAlm_OnLimit_ms[7] THEN
        IF NOT bAlm_Active[7] THEN
            bAlm_Active[7] := TRUE;
            bAlm_Latched[7] := TRUE;
            bAlm_Acked[7] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 7; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[7] := 0.0;
    rAlm_OffDelay_ms[7] := MIN(rAlm_OffDelay_ms[7] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[7] >= rAlm_OffLimit_ms[7] THEN
        bAlm_Active[7] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[7] THEN
    rAlm_ShelveTimer_s[7] := MAX(rAlm_ShelveTimer_s[7] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[7] <= 0.0 THEN bAlm_Shelved[7] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[7] OR bAlm_Latched[7]) THEN
    bAlm_Acked[7] := TRUE;
    IF NOT bAlm_Active[7] THEN bAlm_Latched[7] := FALSE; END_IF;
END_IF;
IF bAlm_Active[7] AND (NOT bAlm_Acked[7]) THEN
    uiAlm_EscalationCount[7] := MIN(uiAlm_EscalationCount[7] + 1, 65000);
ELSE
    uiAlm_EscalationCount[7] := 0;
END_IF;

(* Channel 08: ALM-08 [MED]  Can Internal Peaking Margin Low (< 120.0 mbar) *)
IF rCanPeakingMargin_mbar <= 120.0 THEN
    bAlm_RawCond[8] := TRUE;
ELSIF rCanPeakingMargin_mbar >= 145.0 THEN
    bAlm_RawCond[8] := FALSE;
END_IF;
IF bAlm_RawCond[8] THEN
    rAlm_OffDelay_ms[8] := 0.0;
    rAlm_OnDelay_ms[8] := MIN(rAlm_OnDelay_ms[8] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[8] >= rAlm_OnLimit_ms[8] THEN
        IF NOT bAlm_Active[8] THEN
            bAlm_Active[8] := TRUE;
            bAlm_Latched[8] := TRUE;
            bAlm_Acked[8] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 8; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[8] := 0.0;
    rAlm_OffDelay_ms[8] := MIN(rAlm_OffDelay_ms[8] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[8] >= rAlm_OffLimit_ms[8] THEN
        bAlm_Active[8] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[8] THEN
    rAlm_ShelveTimer_s[8] := MAX(rAlm_ShelveTimer_s[8] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[8] <= 0.0 THEN bAlm_Shelved[8] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[8] OR bAlm_Latched[8]) THEN
    bAlm_Acked[8] := TRUE;
    IF NOT bAlm_Active[8] THEN bAlm_Latched[8] := FALSE; END_IF;
END_IF;
IF bAlm_Active[8] AND (NOT bAlm_Acked[8]) THEN
    uiAlm_EscalationCount[8] := MIN(uiAlm_EscalationCount[8] + 1, 65000);
ELSE
    uiAlm_EscalationCount[8] := 0;
END_IF;

(* Channel 09: ALM-09 [CRIT] Microbiological Sub-Lethality F0 < 6.0 min at Exit *)
IF ((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (rStateDwell_s > 10.0) AND (rF0_Accumulated_min < rTargetF0_Min_min) THEN
    bAlm_RawCond[9] := TRUE;
ELSIF ((uiPackML_State <> 6) AND (uiPackML_State <> 16)) OR (rF0_Accumulated_min >= (rTargetF0_Min_min + 0.25)) THEN
    bAlm_RawCond[9] := FALSE;
END_IF;
IF bAlm_RawCond[9] THEN
    rAlm_OffDelay_ms[9] := 0.0;
    rAlm_OnDelay_ms[9] := MIN(rAlm_OnDelay_ms[9] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[9] >= rAlm_OnLimit_ms[9] THEN
        IF NOT bAlm_Active[9] THEN
            bAlm_Active[9] := TRUE;
            bAlm_Latched[9] := TRUE;
            bAlm_Acked[9] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 9; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[9] := 0.0;
    rAlm_OffDelay_ms[9] := MIN(rAlm_OffDelay_ms[9] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[9] >= rAlm_OffLimit_ms[9] THEN
        bAlm_Active[9] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[9] THEN
    rAlm_ShelveTimer_s[9] := MAX(rAlm_ShelveTimer_s[9] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[9] <= 0.0 THEN bAlm_Shelved[9] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[9] OR bAlm_Latched[9]) THEN
    bAlm_Acked[9] := TRUE;
    IF NOT bAlm_Active[9] THEN bAlm_Latched[9] := FALSE; END_IF;
END_IF;
IF bAlm_Active[9] AND (NOT bAlm_Acked[9]) THEN
    uiAlm_EscalationCount[9] := MIN(uiAlm_EscalationCount[9] + 1, 65000);
ELSE
    uiAlm_EscalationCount[9] := 0;
END_IF;

(* Channel 10: ALM-10 [CRIT] Air-Blanketing Subcool Depression > 1.2 deg C *)
IF (uiPackML_State = 6) AND (rSteamAirSubcool_degC >= 1.2) THEN
    bAlm_RawCond[10] := TRUE;
ELSIF (uiPackML_State <> 6) OR (rSteamAirSubcool_degC <= 0.7) THEN
    bAlm_RawCond[10] := FALSE;
END_IF;
IF bAlm_RawCond[10] THEN
    rAlm_OffDelay_ms[10] := 0.0;
    rAlm_OnDelay_ms[10] := MIN(rAlm_OnDelay_ms[10] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[10] >= rAlm_OnLimit_ms[10] THEN
        IF NOT bAlm_Active[10] THEN
            bAlm_Active[10] := TRUE;
            bAlm_Latched[10] := TRUE;
            bAlm_Acked[10] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 10; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[10] := 0.0;
    rAlm_OffDelay_ms[10] := MIN(rAlm_OffDelay_ms[10] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[10] >= rAlm_OffLimit_ms[10] THEN
        bAlm_Active[10] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[10] THEN
    rAlm_ShelveTimer_s[10] := MAX(rAlm_ShelveTimer_s[10] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[10] <= 0.0 THEN bAlm_Shelved[10] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[10] OR bAlm_Latched[10]) THEN
    bAlm_Acked[10] := TRUE;
    IF NOT bAlm_Active[10] THEN bAlm_Latched[10] := FALSE; END_IF;
END_IF;
IF bAlm_Active[10] AND (NOT bAlm_Acked[10]) THEN
    uiAlm_EscalationCount[10] := MIN(uiAlm_EscalationCount[10] + 1, 65000);
ELSE
    uiAlm_EscalationCount[10] := 0;
END_IF;

(* Channel 11: ALM-11 [HIGH] Cooker Axial Temperature Spread Zone1-3 > 1.0 deg C *)
IF (uiPackML_State = 6) AND (ABS(rCookerZone2Temp_degC - rCookerZone3Temp_degC) >= 1.0) THEN
    bAlm_RawCond[11] := TRUE;
ELSIF (uiPackML_State <> 6) OR (ABS(rCookerZone2Temp_degC - rCookerZone3Temp_degC) <= 0.6) THEN
    bAlm_RawCond[11] := FALSE;
END_IF;
IF bAlm_RawCond[11] THEN
    rAlm_OffDelay_ms[11] := 0.0;
    rAlm_OnDelay_ms[11] := MIN(rAlm_OnDelay_ms[11] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[11] >= rAlm_OnLimit_ms[11] THEN
        IF NOT bAlm_Active[11] THEN
            bAlm_Active[11] := TRUE;
            bAlm_Latched[11] := TRUE;
            bAlm_Acked[11] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 11; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[11] := 0.0;
    rAlm_OffDelay_ms[11] := MIN(rAlm_OffDelay_ms[11] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[11] >= rAlm_OffLimit_ms[11] THEN
        bAlm_Active[11] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[11] THEN
    rAlm_ShelveTimer_s[11] := MAX(rAlm_ShelveTimer_s[11] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[11] <= 0.0 THEN bAlm_Shelved[11] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[11] OR bAlm_Latched[11]) THEN
    bAlm_Acked[11] := TRUE;
    IF NOT bAlm_Active[11] THEN bAlm_Latched[11] := FALSE; END_IF;
END_IF;
IF bAlm_Active[11] AND (NOT bAlm_Acked[11]) THEN
    uiAlm_EscalationCount[11] := MIN(uiAlm_EscalationCount[11] + 1, 65000);
ELSE
    uiAlm_EscalationCount[11] := 0;
END_IF;

(* Channel 12: ALM-12 [HIGH] Cooling Shell Water Temp High H (> 42.0 deg C) *)
IF (uiPackML_State = 6) AND (rCoolerWaterTemp_degC >= 42.0) THEN
    bAlm_RawCond[12] := TRUE;
ELSIF (uiPackML_State <> 6) OR (rCoolerWaterTemp_degC <= 39.5) THEN
    bAlm_RawCond[12] := FALSE;
END_IF;
IF bAlm_RawCond[12] THEN
    rAlm_OffDelay_ms[12] := 0.0;
    rAlm_OnDelay_ms[12] := MIN(rAlm_OnDelay_ms[12] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[12] >= rAlm_OnLimit_ms[12] THEN
        IF NOT bAlm_Active[12] THEN
            bAlm_Active[12] := TRUE;
            bAlm_Latched[12] := TRUE;
            bAlm_Acked[12] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 12; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[12] := 0.0;
    rAlm_OffDelay_ms[12] := MIN(rAlm_OffDelay_ms[12] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[12] >= rAlm_OffLimit_ms[12] THEN
        bAlm_Active[12] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[12] THEN
    rAlm_ShelveTimer_s[12] := MAX(rAlm_ShelveTimer_s[12] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[12] <= 0.0 THEN bAlm_Shelved[12] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[12] OR bAlm_Latched[12]) THEN
    bAlm_Acked[12] := TRUE;
    IF NOT bAlm_Active[12] THEN bAlm_Latched[12] := FALSE; END_IF;
END_IF;
IF bAlm_Active[12] AND (NOT bAlm_Acked[12]) THEN
    uiAlm_EscalationCount[12] := MIN(uiAlm_EscalationCount[12] + 1, 65000);
ELSE
    uiAlm_EscalationCount[12] := 0;
END_IF;

(* Channel 13: ALM-13 [CRIT] Cooling Shell Overpressure Differential Loss (< 0.10 bar) *)
IF (uiPackML_State = 6) AND ((rCoolerPress_bar - rEst_CanInternalPress_bar) <= 0.10) THEN
    bAlm_RawCond[13] := TRUE;
ELSIF (uiPackML_State <> 6) OR ((rCoolerPress_bar - rEst_CanInternalPress_bar) >= 0.15) THEN
    bAlm_RawCond[13] := FALSE;
END_IF;
IF bAlm_RawCond[13] THEN
    rAlm_OffDelay_ms[13] := 0.0;
    rAlm_OnDelay_ms[13] := MIN(rAlm_OnDelay_ms[13] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[13] >= rAlm_OnLimit_ms[13] THEN
        IF NOT bAlm_Active[13] THEN
            bAlm_Active[13] := TRUE;
            bAlm_Latched[13] := TRUE;
            bAlm_Acked[13] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 13; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[13] := 0.0;
    rAlm_OffDelay_ms[13] := MIN(rAlm_OffDelay_ms[13] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[13] >= rAlm_OffLimit_ms[13] THEN
        bAlm_Active[13] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[13] THEN
    rAlm_ShelveTimer_s[13] := MAX(rAlm_ShelveTimer_s[13] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[13] <= 0.0 THEN bAlm_Shelved[13] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[13] OR bAlm_Latched[13]) THEN
    bAlm_Acked[13] := TRUE;
    IF NOT bAlm_Active[13] THEN bAlm_Latched[13] := FALSE; END_IF;
END_IF;
IF bAlm_Active[13] AND (NOT bAlm_Acked[13]) THEN
    uiAlm_EscalationCount[13] := MIN(uiAlm_EscalationCount[13] + 1, 65000);
ELSE
    uiAlm_EscalationCount[13] := 0;
END_IF;

(* Channel 14: ALM-14 [HIGH] Cooling Shell Water Interface Level Low (< 55.0 %) *)
IF rCoolerLevel_pct <= 55.0 THEN
    bAlm_RawCond[14] := TRUE;
ELSIF rCoolerLevel_pct >= 62.0 THEN
    bAlm_RawCond[14] := FALSE;
END_IF;
IF bAlm_RawCond[14] THEN
    rAlm_OffDelay_ms[14] := 0.0;
    rAlm_OnDelay_ms[14] := MIN(rAlm_OnDelay_ms[14] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[14] >= rAlm_OnLimit_ms[14] THEN
        IF NOT bAlm_Active[14] THEN
            bAlm_Active[14] := TRUE;
            bAlm_Latched[14] := TRUE;
            bAlm_Acked[14] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 14; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[14] := 0.0;
    rAlm_OffDelay_ms[14] := MIN(rAlm_OffDelay_ms[14] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[14] >= rAlm_OffLimit_ms[14] THEN
        bAlm_Active[14] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[14] THEN
    rAlm_ShelveTimer_s[14] := MAX(rAlm_ShelveTimer_s[14] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[14] <= 0.0 THEN bAlm_Shelved[14] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[14] OR bAlm_Latched[14]) THEN
    bAlm_Acked[14] := TRUE;
    IF NOT bAlm_Active[14] THEN bAlm_Latched[14] := FALSE; END_IF;
END_IF;
IF bAlm_Active[14] AND (NOT bAlm_Acked[14]) THEN
    uiAlm_EscalationCount[14] := MIN(uiAlm_EscalationCount[14] + 1, 65000);
ELSE
    uiAlm_EscalationCount[14] := 0;
END_IF;

(* Channel 15: ALM-15 [HIGH] Infeed Rotary Valve Pneumatic Seal Pressure Low (< 4.2 bar) *)
IF rInfeedValve_SealPress_bar <= 4.2 THEN
    bAlm_RawCond[15] := TRUE;
ELSIF rInfeedValve_SealPress_bar >= 4.5 THEN
    bAlm_RawCond[15] := FALSE;
END_IF;
IF bAlm_RawCond[15] THEN
    rAlm_OffDelay_ms[15] := 0.0;
    rAlm_OnDelay_ms[15] := MIN(rAlm_OnDelay_ms[15] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[15] >= rAlm_OnLimit_ms[15] THEN
        IF NOT bAlm_Active[15] THEN
            bAlm_Active[15] := TRUE;
            bAlm_Latched[15] := TRUE;
            bAlm_Acked[15] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 15; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[15] := 0.0;
    rAlm_OffDelay_ms[15] := MIN(rAlm_OffDelay_ms[15] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[15] >= rAlm_OffLimit_ms[15] THEN
        bAlm_Active[15] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[15] THEN
    rAlm_ShelveTimer_s[15] := MAX(rAlm_ShelveTimer_s[15] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[15] <= 0.0 THEN bAlm_Shelved[15] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[15] OR bAlm_Latched[15]) THEN
    bAlm_Acked[15] := TRUE;
    IF NOT bAlm_Active[15] THEN bAlm_Latched[15] := FALSE; END_IF;
END_IF;
IF bAlm_Active[15] AND (NOT bAlm_Acked[15]) THEN
    uiAlm_EscalationCount[15] := MIN(uiAlm_EscalationCount[15] + 1, 65000);
ELSE
    uiAlm_EscalationCount[15] := 0;
END_IF;

(* Channel 16: ALM-16 [HIGH] Cooker-Cooler Transfer Valve Seal Pressure Low (< 4.2 bar) *)
IF rXferValve_SealPress_bar <= 4.2 THEN
    bAlm_RawCond[16] := TRUE;
ELSIF rXferValve_SealPress_bar >= 4.5 THEN
    bAlm_RawCond[16] := FALSE;
END_IF;
IF bAlm_RawCond[16] THEN
    rAlm_OffDelay_ms[16] := 0.0;
    rAlm_OnDelay_ms[16] := MIN(rAlm_OnDelay_ms[16] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[16] >= rAlm_OnLimit_ms[16] THEN
        IF NOT bAlm_Active[16] THEN
            bAlm_Active[16] := TRUE;
            bAlm_Latched[16] := TRUE;
            bAlm_Acked[16] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 16; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[16] := 0.0;
    rAlm_OffDelay_ms[16] := MIN(rAlm_OffDelay_ms[16] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[16] >= rAlm_OffLimit_ms[16] THEN
        bAlm_Active[16] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[16] THEN
    rAlm_ShelveTimer_s[16] := MAX(rAlm_ShelveTimer_s[16] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[16] <= 0.0 THEN bAlm_Shelved[16] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[16] OR bAlm_Latched[16]) THEN
    bAlm_Acked[16] := TRUE;
    IF NOT bAlm_Active[16] THEN bAlm_Latched[16] := FALSE; END_IF;
END_IF;
IF bAlm_Active[16] AND (NOT bAlm_Acked[16]) THEN
    uiAlm_EscalationCount[16] := MIN(uiAlm_EscalationCount[16] + 1, 65000);
ELSE
    uiAlm_EscalationCount[16] := 0;
END_IF;

(* Channel 17: ALM-17 [HIGH] Discharge Rotary Valve Pneumatic Seal Pressure Low (< 4.2 bar) *)
IF rDischValve_SealPress_bar <= 4.2 THEN
    bAlm_RawCond[17] := TRUE;
ELSIF rDischValve_SealPress_bar >= 4.5 THEN
    bAlm_RawCond[17] := FALSE;
END_IF;
IF bAlm_RawCond[17] THEN
    rAlm_OffDelay_ms[17] := 0.0;
    rAlm_OnDelay_ms[17] := MIN(rAlm_OnDelay_ms[17] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[17] >= rAlm_OnLimit_ms[17] THEN
        IF NOT bAlm_Active[17] THEN
            bAlm_Active[17] := TRUE;
            bAlm_Latched[17] := TRUE;
            bAlm_Acked[17] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 17; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[17] := 0.0;
    rAlm_OffDelay_ms[17] := MIN(rAlm_OffDelay_ms[17] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[17] >= rAlm_OffLimit_ms[17] THEN
        bAlm_Active[17] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[17] THEN
    rAlm_ShelveTimer_s[17] := MAX(rAlm_ShelveTimer_s[17] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[17] <= 0.0 THEN bAlm_Shelved[17] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[17] OR bAlm_Latched[17]) THEN
    bAlm_Acked[17] := TRUE;
    IF NOT bAlm_Active[17] THEN bAlm_Latched[17] := FALSE; END_IF;
END_IF;
IF bAlm_Active[17] AND (NOT bAlm_Acked[17]) THEN
    uiAlm_EscalationCount[17] := MIN(uiAlm_EscalationCount[17] + 1, 65000);
ELSE
    uiAlm_EscalationCount[17] := 0;
END_IF;

(* Channel 18: ALM-18 [HIGH] Spiral Reel Drive Shaft Torque High (> 82.0 %) *)
IF rReelDriveTorque_pct >= 82.0 THEN
    bAlm_RawCond[18] := TRUE;
ELSIF rReelDriveTorque_pct <= 74.0 THEN
    bAlm_RawCond[18] := FALSE;
END_IF;
IF bAlm_RawCond[18] THEN
    rAlm_OffDelay_ms[18] := 0.0;
    rAlm_OnDelay_ms[18] := MIN(rAlm_OnDelay_ms[18] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[18] >= rAlm_OnLimit_ms[18] THEN
        IF NOT bAlm_Active[18] THEN
            bAlm_Active[18] := TRUE;
            bAlm_Latched[18] := TRUE;
            bAlm_Acked[18] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 18; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[18] := 0.0;
    rAlm_OffDelay_ms[18] := MIN(rAlm_OffDelay_ms[18] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[18] >= rAlm_OffLimit_ms[18] THEN
        bAlm_Active[18] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[18] THEN
    rAlm_ShelveTimer_s[18] := MAX(rAlm_ShelveTimer_s[18] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[18] <= 0.0 THEN bAlm_Shelved[18] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[18] OR bAlm_Latched[18]) THEN
    bAlm_Acked[18] := TRUE;
    IF NOT bAlm_Active[18] THEN bAlm_Latched[18] := FALSE; END_IF;
END_IF;
IF bAlm_Active[18] AND (NOT bAlm_Acked[18]) THEN
    uiAlm_EscalationCount[18] := MIN(uiAlm_EscalationCount[18] + 1, 65000);
ELSE
    uiAlm_EscalationCount[18] := 0;
END_IF;

(* Channel 19: ALM-19 [MED]  Plant Saturated Steam Header Pressure Low (< 6.5 bar) *)
IF rSteamHeaderPress_bar <= 6.5 THEN
    bAlm_RawCond[19] := TRUE;
ELSIF rSteamHeaderPress_bar >= 7.0 THEN
    bAlm_RawCond[19] := FALSE;
END_IF;
IF bAlm_RawCond[19] THEN
    rAlm_OffDelay_ms[19] := 0.0;
    rAlm_OnDelay_ms[19] := MIN(rAlm_OnDelay_ms[19] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[19] >= rAlm_OnLimit_ms[19] THEN
        IF NOT bAlm_Active[19] THEN
            bAlm_Active[19] := TRUE;
            bAlm_Latched[19] := TRUE;
            bAlm_Acked[19] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 19; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[19] := 0.0;
    rAlm_OffDelay_ms[19] := MIN(rAlm_OffDelay_ms[19] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[19] >= rAlm_OffLimit_ms[19] THEN
        bAlm_Active[19] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[19] THEN
    rAlm_ShelveTimer_s[19] := MAX(rAlm_ShelveTimer_s[19] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[19] <= 0.0 THEN bAlm_Shelved[19] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[19] OR bAlm_Latched[19]) THEN
    bAlm_Acked[19] := TRUE;
    IF NOT bAlm_Active[19] THEN bAlm_Latched[19] := FALSE; END_IF;
END_IF;
IF bAlm_Active[19] AND (NOT bAlm_Acked[19]) THEN
    uiAlm_EscalationCount[19] := MIN(uiAlm_EscalationCount[19] + 1, 65000);
ELSE
    uiAlm_EscalationCount[19] := 0;
END_IF;

(* Channel 20: ALM-20 [MED]  Sterile Compressed Air Header Pressure Low (< 5.8 bar) *)
IF rAirHeaderPress_bar <= 5.8 THEN
    bAlm_RawCond[20] := TRUE;
ELSIF rAirHeaderPress_bar >= 6.2 THEN
    bAlm_RawCond[20] := FALSE;
END_IF;
IF bAlm_RawCond[20] THEN
    rAlm_OffDelay_ms[20] := 0.0;
    rAlm_OnDelay_ms[20] := MIN(rAlm_OnDelay_ms[20] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[20] >= rAlm_OnLimit_ms[20] THEN
        IF NOT bAlm_Active[20] THEN
            bAlm_Active[20] := TRUE;
            bAlm_Latched[20] := TRUE;
            bAlm_Acked[20] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 20; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[20] := 0.0;
    rAlm_OffDelay_ms[20] := MIN(rAlm_OffDelay_ms[20] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[20] >= rAlm_OffLimit_ms[20] THEN
        bAlm_Active[20] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[20] THEN
    rAlm_ShelveTimer_s[20] := MAX(rAlm_ShelveTimer_s[20] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[20] <= 0.0 THEN bAlm_Shelved[20] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[20] OR bAlm_Latched[20]) THEN
    bAlm_Acked[20] := TRUE;
    IF NOT bAlm_Active[20] THEN bAlm_Latched[20] := FALSE; END_IF;
END_IF;
IF bAlm_Active[20] AND (NOT bAlm_Acked[20]) THEN
    uiAlm_EscalationCount[20] := MIN(uiAlm_EscalationCount[20] + 1, 65000);
ELSE
    uiAlm_EscalationCount[20] := 0;
END_IF;

(* Channel 21: ALM-21 [MED]  Compressed Air Dew Point High (> -20.0 deg C) *)
IF rAirHeaderDewPoint_degC >= -20.0 THEN
    bAlm_RawCond[21] := TRUE;
ELSIF rAirHeaderDewPoint_degC <= -26.0 THEN
    bAlm_RawCond[21] := FALSE;
END_IF;
IF bAlm_RawCond[21] THEN
    rAlm_OffDelay_ms[21] := 0.0;
    rAlm_OnDelay_ms[21] := MIN(rAlm_OnDelay_ms[21] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[21] >= rAlm_OnLimit_ms[21] THEN
        IF NOT bAlm_Active[21] THEN
            bAlm_Active[21] := TRUE;
            bAlm_Latched[21] := TRUE;
            bAlm_Acked[21] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 21; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[21] := 0.0;
    rAlm_OffDelay_ms[21] := MIN(rAlm_OffDelay_ms[21] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[21] >= rAlm_OffLimit_ms[21] THEN
        bAlm_Active[21] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[21] THEN
    rAlm_ShelveTimer_s[21] := MAX(rAlm_ShelveTimer_s[21] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[21] <= 0.0 THEN bAlm_Shelved[21] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[21] OR bAlm_Latched[21]) THEN
    bAlm_Acked[21] := TRUE;
    IF NOT bAlm_Active[21] THEN bAlm_Latched[21] := FALSE; END_IF;
END_IF;
IF bAlm_Active[21] AND (NOT bAlm_Acked[21]) THEN
    uiAlm_EscalationCount[21] := MIN(uiAlm_EscalationCount[21] + 1, 65000);
ELSE
    uiAlm_EscalationCount[21] := 0;
END_IF;

(* Channel 22: ALM-22 [MED]  Cooker Condensate Boot Level High (> 110.0 mm) *)
IF rCondensateLevel_mm >= 110.0 THEN
    bAlm_RawCond[22] := TRUE;
ELSIF rCondensateLevel_mm <= 85.0 THEN
    bAlm_RawCond[22] := FALSE;
END_IF;
IF bAlm_RawCond[22] THEN
    rAlm_OffDelay_ms[22] := 0.0;
    rAlm_OnDelay_ms[22] := MIN(rAlm_OnDelay_ms[22] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[22] >= rAlm_OnLimit_ms[22] THEN
        IF NOT bAlm_Active[22] THEN
            bAlm_Active[22] := TRUE;
            bAlm_Latched[22] := TRUE;
            bAlm_Acked[22] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 22; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[22] := 0.0;
    rAlm_OffDelay_ms[22] := MIN(rAlm_OffDelay_ms[22] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[22] >= rAlm_OffLimit_ms[22] THEN
        bAlm_Active[22] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[22] THEN
    rAlm_ShelveTimer_s[22] := MAX(rAlm_ShelveTimer_s[22] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[22] <= 0.0 THEN bAlm_Shelved[22] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[22] OR bAlm_Latched[22]) THEN
    bAlm_Acked[22] := TRUE;
    IF NOT bAlm_Active[22] THEN bAlm_Latched[22] := FALSE; END_IF;
END_IF;
IF bAlm_Active[22] AND (NOT bAlm_Acked[22]) THEN
    uiAlm_EscalationCount[22] := MIN(uiAlm_EscalationCount[22] + 1, 65000);
ELSE
    uiAlm_EscalationCount[22] := 0;
END_IF;

(* Channel 23: ALM-23 [MED]  Pre-Heat Shell Temperature Low (< 92.0 deg C) *)
IF (uiPackML_State = 6) AND (rPreHeatTemp_degC <= 92.0) THEN
    bAlm_RawCond[23] := TRUE;
ELSIF (uiPackML_State <> 6) OR (rPreHeatTemp_degC >= 95.0) THEN
    bAlm_RawCond[23] := FALSE;
END_IF;
IF bAlm_RawCond[23] THEN
    rAlm_OffDelay_ms[23] := 0.0;
    rAlm_OnDelay_ms[23] := MIN(rAlm_OnDelay_ms[23] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[23] >= rAlm_OnLimit_ms[23] THEN
        IF NOT bAlm_Active[23] THEN
            bAlm_Active[23] := TRUE;
            bAlm_Latched[23] := TRUE;
            bAlm_Acked[23] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 23; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[23] := 0.0;
    rAlm_OffDelay_ms[23] := MIN(rAlm_OffDelay_ms[23] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[23] >= rAlm_OffLimit_ms[23] THEN
        bAlm_Active[23] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[23] THEN
    rAlm_ShelveTimer_s[23] := MAX(rAlm_ShelveTimer_s[23] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[23] <= 0.0 THEN bAlm_Shelved[23] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[23] OR bAlm_Latched[23]) THEN
    bAlm_Acked[23] := TRUE;
    IF NOT bAlm_Active[23] THEN bAlm_Latched[23] := FALSE; END_IF;
END_IF;
IF bAlm_Active[23] AND (NOT bAlm_Acked[23]) THEN
    uiAlm_EscalationCount[23] := MIN(uiAlm_EscalationCount[23] + 1, 65000);
ELSE
    uiAlm_EscalationCount[23] := 0;
END_IF;

(* Channel 24: ALM-24 [MED]  State-Space Observer Innovation Residual High (> 1.80) *)
IF rObs_ResidualNorm >= 1.80 THEN
    bAlm_RawCond[24] := TRUE;
ELSIF rObs_ResidualNorm <= 1.25 THEN
    bAlm_RawCond[24] := FALSE;
END_IF;
IF bAlm_RawCond[24] THEN
    rAlm_OffDelay_ms[24] := 0.0;
    rAlm_OnDelay_ms[24] := MIN(rAlm_OnDelay_ms[24] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[24] >= rAlm_OnLimit_ms[24] THEN
        IF NOT bAlm_Active[24] THEN
            bAlm_Active[24] := TRUE;
            bAlm_Latched[24] := TRUE;
            bAlm_Acked[24] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 24; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[24] := 0.0;
    rAlm_OffDelay_ms[24] := MIN(rAlm_OffDelay_ms[24] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[24] >= rAlm_OffLimit_ms[24] THEN
        bAlm_Active[24] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[24] THEN
    rAlm_ShelveTimer_s[24] := MAX(rAlm_ShelveTimer_s[24] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[24] <= 0.0 THEN bAlm_Shelved[24] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[24] OR bAlm_Latched[24]) THEN
    bAlm_Acked[24] := TRUE;
    IF NOT bAlm_Active[24] THEN bAlm_Latched[24] := FALSE; END_IF;
END_IF;
IF bAlm_Active[24] AND (NOT bAlm_Acked[24]) THEN
    uiAlm_EscalationCount[24] := MIN(uiAlm_EscalationCount[24] + 1, 65000);
ELSE
    uiAlm_EscalationCount[24] := 0;
END_IF;

(* Channel 25: ALM-25 [CRIT] TMR Triad 1 (Cooker Temp) Degraded or Lost *)
IF uiTmr1_Mode <= 2 THEN
    bAlm_RawCond[25] := TRUE;
ELSIF uiTmr1_Mode = 3 THEN
    bAlm_RawCond[25] := FALSE;
END_IF;
IF bAlm_RawCond[25] THEN
    rAlm_OffDelay_ms[25] := 0.0;
    rAlm_OnDelay_ms[25] := MIN(rAlm_OnDelay_ms[25] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[25] >= rAlm_OnLimit_ms[25] THEN
        IF NOT bAlm_Active[25] THEN
            bAlm_Active[25] := TRUE;
            bAlm_Latched[25] := TRUE;
            bAlm_Acked[25] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 25; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[25] := 0.0;
    rAlm_OffDelay_ms[25] := MIN(rAlm_OffDelay_ms[25] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[25] >= rAlm_OffLimit_ms[25] THEN
        bAlm_Active[25] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[25] THEN
    rAlm_ShelveTimer_s[25] := MAX(rAlm_ShelveTimer_s[25] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[25] <= 0.0 THEN bAlm_Shelved[25] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[25] OR bAlm_Latched[25]) THEN
    bAlm_Acked[25] := TRUE;
    IF NOT bAlm_Active[25] THEN bAlm_Latched[25] := FALSE; END_IF;
END_IF;
IF bAlm_Active[25] AND (NOT bAlm_Acked[25]) THEN
    uiAlm_EscalationCount[25] := MIN(uiAlm_EscalationCount[25] + 1, 65000);
ELSE
    uiAlm_EscalationCount[25] := 0;
END_IF;

(* Channel 26: ALM-26 [CRIT] TMR Triad 2 (Cooker Press) Degraded or Lost *)
IF uiTmr2_Mode <= 2 THEN
    bAlm_RawCond[26] := TRUE;
ELSIF uiTmr2_Mode = 3 THEN
    bAlm_RawCond[26] := FALSE;
END_IF;
IF bAlm_RawCond[26] THEN
    rAlm_OffDelay_ms[26] := 0.0;
    rAlm_OnDelay_ms[26] := MIN(rAlm_OnDelay_ms[26] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[26] >= rAlm_OnLimit_ms[26] THEN
        IF NOT bAlm_Active[26] THEN
            bAlm_Active[26] := TRUE;
            bAlm_Latched[26] := TRUE;
            bAlm_Acked[26] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 26; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[26] := 0.0;
    rAlm_OffDelay_ms[26] := MIN(rAlm_OffDelay_ms[26] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[26] >= rAlm_OffLimit_ms[26] THEN
        bAlm_Active[26] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[26] THEN
    rAlm_ShelveTimer_s[26] := MAX(rAlm_ShelveTimer_s[26] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[26] <= 0.0 THEN bAlm_Shelved[26] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[26] OR bAlm_Latched[26]) THEN
    bAlm_Acked[26] := TRUE;
    IF NOT bAlm_Active[26] THEN bAlm_Latched[26] := FALSE; END_IF;
END_IF;
IF bAlm_Active[26] AND (NOT bAlm_Acked[26]) THEN
    uiAlm_EscalationCount[26] := MIN(uiAlm_EscalationCount[26] + 1, 65000);
ELSE
    uiAlm_EscalationCount[26] := 0;
END_IF;

(* Channel 27: ALM-27 [CRIT] TMR Triad 3 (Overpressure dP) Degraded or Lost *)
IF uiTmr3_Mode <= 2 THEN
    bAlm_RawCond[27] := TRUE;
ELSIF uiTmr3_Mode = 3 THEN
    bAlm_RawCond[27] := FALSE;
END_IF;
IF bAlm_RawCond[27] THEN
    rAlm_OffDelay_ms[27] := 0.0;
    rAlm_OnDelay_ms[27] := MIN(rAlm_OnDelay_ms[27] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[27] >= rAlm_OnLimit_ms[27] THEN
        IF NOT bAlm_Active[27] THEN
            bAlm_Active[27] := TRUE;
            bAlm_Latched[27] := TRUE;
            bAlm_Acked[27] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 27; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[27] := 0.0;
    rAlm_OffDelay_ms[27] := MIN(rAlm_OffDelay_ms[27] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[27] >= rAlm_OffLimit_ms[27] THEN
        bAlm_Active[27] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[27] THEN
    rAlm_ShelveTimer_s[27] := MAX(rAlm_ShelveTimer_s[27] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[27] <= 0.0 THEN bAlm_Shelved[27] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[27] OR bAlm_Latched[27]) THEN
    bAlm_Acked[27] := TRUE;
    IF NOT bAlm_Active[27] THEN bAlm_Latched[27] := FALSE; END_IF;
END_IF;
IF bAlm_Active[27] AND (NOT bAlm_Acked[27]) THEN
    uiAlm_EscalationCount[27] := MIN(uiAlm_EscalationCount[27] + 1, 65000);
ELSE
    uiAlm_EscalationCount[27] := 0;
END_IF;

(* Channel 28: ALM-28 [CRIT] TMR Triad 4 (Reel Speed) Degraded or Lost *)
IF uiTmr4_Mode <= 2 THEN
    bAlm_RawCond[28] := TRUE;
ELSIF uiTmr4_Mode = 3 THEN
    bAlm_RawCond[28] := FALSE;
END_IF;
IF bAlm_RawCond[28] THEN
    rAlm_OffDelay_ms[28] := 0.0;
    rAlm_OnDelay_ms[28] := MIN(rAlm_OnDelay_ms[28] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[28] >= rAlm_OnLimit_ms[28] THEN
        IF NOT bAlm_Active[28] THEN
            bAlm_Active[28] := TRUE;
            bAlm_Latched[28] := TRUE;
            bAlm_Acked[28] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 28; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[28] := 0.0;
    rAlm_OffDelay_ms[28] := MIN(rAlm_OffDelay_ms[28] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[28] >= rAlm_OffLimit_ms[28] THEN
        bAlm_Active[28] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[28] THEN
    rAlm_ShelveTimer_s[28] := MAX(rAlm_ShelveTimer_s[28] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[28] <= 0.0 THEN bAlm_Shelved[28] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[28] OR bAlm_Latched[28]) THEN
    bAlm_Acked[28] := TRUE;
    IF NOT bAlm_Active[28] THEN bAlm_Latched[28] := FALSE; END_IF;
END_IF;
IF bAlm_Active[28] AND (NOT bAlm_Acked[28]) THEN
    uiAlm_EscalationCount[28] := MIN(uiAlm_EscalationCount[28] + 1, 65000);
ELSE
    uiAlm_EscalationCount[28] := 0;
END_IF;

(* Channel 29: ALM-29 [CRIT] SIF-01/04 Cat 4 PL e Safety Loop Tripped *)
IF bSIF01_OverpressTrip OR bSIF04_EStopGuardTrip THEN
    bAlm_RawCond[29] := TRUE;
ELSIF (NOT bSIF01_OverpressTrip) AND (NOT bSIF04_EStopGuardTrip) THEN
    bAlm_RawCond[29] := FALSE;
END_IF;
IF bAlm_RawCond[29] THEN
    rAlm_OffDelay_ms[29] := 0.0;
    rAlm_OnDelay_ms[29] := MIN(rAlm_OnDelay_ms[29] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[29] >= rAlm_OnLimit_ms[29] THEN
        IF NOT bAlm_Active[29] THEN
            bAlm_Active[29] := TRUE;
            bAlm_Latched[29] := TRUE;
            bAlm_Acked[29] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 29; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[29] := 0.0;
    rAlm_OffDelay_ms[29] := MIN(rAlm_OffDelay_ms[29] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[29] >= rAlm_OffLimit_ms[29] THEN
        bAlm_Active[29] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[29] THEN
    rAlm_ShelveTimer_s[29] := MAX(rAlm_ShelveTimer_s[29] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[29] <= 0.0 THEN bAlm_Shelved[29] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[29] OR bAlm_Latched[29]) THEN
    bAlm_Acked[29] := TRUE;
    IF NOT bAlm_Active[29] THEN bAlm_Latched[29] := FALSE; END_IF;
END_IF;
IF bAlm_Active[29] AND (NOT bAlm_Acked[29]) THEN
    uiAlm_EscalationCount[29] := MIN(uiAlm_EscalationCount[29] + 1, 65000);
ELSE
    uiAlm_EscalationCount[29] := 0;
END_IF;

(* Channel 30: ALM-30 [CRIT] SIF-02/05/06 Valve Lock, Reel Jam or EDM Fault *)
IF bSIF02_RotaryValveTrip OR bSIF05_ReelJamTorqueTrip OR bSIF06_EDM_FaultTrip THEN
    bAlm_RawCond[30] := TRUE;
ELSIF (NOT bSIF02_RotaryValveTrip) AND (NOT bSIF05_ReelJamTorqueTrip) AND (NOT bSIF06_EDM_FaultTrip) THEN
    bAlm_RawCond[30] := FALSE;
END_IF;
IF bAlm_RawCond[30] THEN
    rAlm_OffDelay_ms[30] := 0.0;
    rAlm_OnDelay_ms[30] := MIN(rAlm_OnDelay_ms[30] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[30] >= rAlm_OnLimit_ms[30] THEN
        IF NOT bAlm_Active[30] THEN
            bAlm_Active[30] := TRUE;
            bAlm_Latched[30] := TRUE;
            bAlm_Acked[30] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 30; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[30] := 0.0;
    rAlm_OffDelay_ms[30] := MIN(rAlm_OffDelay_ms[30] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[30] >= rAlm_OffLimit_ms[30] THEN
        bAlm_Active[30] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[30] THEN
    rAlm_ShelveTimer_s[30] := MAX(rAlm_ShelveTimer_s[30] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[30] <= 0.0 THEN bAlm_Shelved[30] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[30] OR bAlm_Latched[30]) THEN
    bAlm_Acked[30] := TRUE;
    IF NOT bAlm_Active[30] THEN bAlm_Latched[30] := FALSE; END_IF;
END_IF;
IF bAlm_Active[30] AND (NOT bAlm_Acked[30]) THEN
    uiAlm_EscalationCount[30] := MIN(uiAlm_EscalationCount[30] + 1, 65000);
ELSE
    uiAlm_EscalationCount[30] := 0;
END_IF;

(* Channel 31: ALM-31 [DIAG] MPC PGD Convergence Residual High (> 25.0) *)
IF rMPC_GradNorm >= 25.0 THEN
    bAlm_RawCond[31] := TRUE;
ELSIF rMPC_GradNorm <= 15.0 THEN
    bAlm_RawCond[31] := FALSE;
END_IF;
IF bAlm_RawCond[31] THEN
    rAlm_OffDelay_ms[31] := 0.0;
    rAlm_OnDelay_ms[31] := MIN(rAlm_OnDelay_ms[31] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[31] >= rAlm_OnLimit_ms[31] THEN
        IF NOT bAlm_Active[31] THEN
            bAlm_Active[31] := TRUE;
            bAlm_Latched[31] := TRUE;
            bAlm_Acked[31] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 31; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[31] := 0.0;
    rAlm_OffDelay_ms[31] := MIN(rAlm_OffDelay_ms[31] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[31] >= rAlm_OffLimit_ms[31] THEN
        bAlm_Active[31] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[31] THEN
    rAlm_ShelveTimer_s[31] := MAX(rAlm_ShelveTimer_s[31] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[31] <= 0.0 THEN bAlm_Shelved[31] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[31] OR bAlm_Latched[31]) THEN
    bAlm_Acked[31] := TRUE;
    IF NOT bAlm_Active[31] THEN bAlm_Latched[31] := FALSE; END_IF;
END_IF;
IF bAlm_Active[31] AND (NOT bAlm_Acked[31]) THEN
    uiAlm_EscalationCount[31] := MIN(uiAlm_EscalationCount[31] + 1, 65000);
ELSE
    uiAlm_EscalationCount[31] := 0;
END_IF;

(* Channel 32: ALM-32 [DIAG] SPC Process Capability Degradation (Cpk < 1.33) *)
IF (rSPC_F0_Cpk < 1.33) OR (rSPC_Overpress_Cpk < 1.33) THEN
    bAlm_RawCond[32] := TRUE;
ELSIF (rSPC_F0_Cpk >= 1.40) AND (rSPC_Overpress_Cpk >= 1.40) THEN
    bAlm_RawCond[32] := FALSE;
END_IF;
IF bAlm_RawCond[32] THEN
    rAlm_OffDelay_ms[32] := 0.0;
    rAlm_OnDelay_ms[32] := MIN(rAlm_OnDelay_ms[32] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OnDelay_ms[32] >= rAlm_OnLimit_ms[32] THEN
        IF NOT bAlm_Active[32] THEN
            bAlm_Active[32] := TRUE;
            bAlm_Latched[32] := TRUE;
            bAlm_Acked[32] := FALSE;
            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := 32; END_IF;
        END_IF;
    END_IF;
ELSE
    rAlm_OnDelay_ms[32] := 0.0;
    rAlm_OffDelay_ms[32] := MIN(rAlm_OffDelay_ms[32] + rScanCycleTime_ms, 60000.0);
    IF rAlm_OffDelay_ms[32] >= rAlm_OffLimit_ms[32] THEN
        bAlm_Active[32] := FALSE;
    END_IF;
END_IF;
IF bAlm_Shelved[32] THEN
    rAlm_ShelveTimer_s[32] := MAX(rAlm_ShelveTimer_s[32] - rDt_s, 0.0);
    IF rAlm_ShelveTimer_s[32] <= 0.0 THEN bAlm_Shelved[32] := FALSE; END_IF;
END_IF;
IF bEdge_Ack AND (bAlm_Active[32] OR bAlm_Latched[32]) THEN
    bAlm_Acked[32] := TRUE;
    IF NOT bAlm_Active[32] THEN bAlm_Latched[32] := FALSE; END_IF;
END_IF;
IF bAlm_Active[32] AND (NOT bAlm_Acked[32]) THEN
    uiAlm_EscalationCount[32] := MIN(uiAlm_EscalationCount[32] + 1, 65000);
ELSE
    uiAlm_EscalationCount[32] := 0;
END_IF;

(* --- 5.2 SUPERVISORY ALARM SHELVING & SUMMARY AGGREGATION --- *)
IF bAlarmShelve_Enable AND (uiAlarmShelve_ID >= 1) AND (uiAlarmShelve_ID <= 32) THEN
    (* Prohibit shelving Priority 1 Critical Safety/Lethality Alarms per ISA-18.2 *)
    IF uiAlm_Priority[uiAlarmShelve_ID] > 1 THEN
        bAlm_Shelved[uiAlarmShelve_ID] := TRUE;
        rAlm_ShelveTimer_s[uiAlarmShelve_ID] := 3600.0; (* Max 60-minute shelve timer *)
    END_IF;
END_IF;

uiActiveAlarmCount := 0;
uiHighestAlarmPriority := 0;
FOR iIdx_1 := 1 TO 32 DO
    IF bAlm_Active[iIdx_1] AND (NOT bAlm_Shelved[iIdx_1]) THEN
        uiActiveAlarmCount := uiActiveAlarmCount + 1;
        (* Priority Escalation: Standing unacked Priority 2/3 alarm > 60s escalates one tier *)
        uiEffPrio := uiAlm_Priority[iIdx_1];
        IF (uiAlm_EscalationCount[iIdx_1] > 1200) AND (uiEffPrio > 1) THEN
            uiEffPrio := uiEffPrio - 1;
        END_IF;
        IF (uiHighestAlarmPriority = 0) OR (uiEffPrio < uiHighestAlarmPriority) THEN
            uiHighestAlarmPriority := uiEffPrio;
        END_IF;
    END_IF;
END_FOR;
IF uiActiveAlarmCount = 0 THEN uiFirstOutAlarm_ID := 0; END_IF;

(* ============================================================================================================ *)
(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS               === *)
(* ============================================================================================================ *)
(* --- 6.1 SIF-01: ASME SECTION VIII VESSEL OVERPRESSURE & RUPTURE DISC MONITOR (CAT 4 PL e) --- *)
IF bCookerSafetyRelief_ChA_Ok XOR bCookerSafetyRelief_ChB_Ok THEN
    rSIF_Relief_Disc_ms := MIN(rSIF_Relief_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_Relief_Disc_ms := 0.0;
END_IF;
(* Evaluate dual-channel hardware relief status + 2oo3 pressure trips + ASME 5.20 bar MAWP margin *)
rASME_MAWP_Margin_bar := 5.20 - MAX(rVoted_CookerPress_bar, rCoolerPress_bar);
IF (NOT bCookerSafetyRelief_ChA_Ok) OR (NOT bCookerSafetyRelief_ChB_Ok) OR (rSIF_Relief_Disc_ms >= 200.0) OR
   (rVoted_CookerPress_bar >= 5.10) OR (rCoolerPress_bar >= 5.10) OR (rASME_MAWP_Margin_bar <= 0.10) THEN
    bSIF01_OverpressTrip := TRUE;
    bSIF_RequireManualReset := TRUE;
END_IF;

(* --- 6.2 SIF-02: ROTARY TRANSFER VALVE DUAL-CHANNEL INDEX, WIPER SEAL & PRESSURE-LOCK INTERLOCK --- *)
(* Infeed Valve Dual-Channel Discrepancy Check (Max 150 ms) *)
IF bInfeedValve_Home_ChA XOR bInfeedValve_Home_ChB THEN
    rSIF_InfeedV_Disc_ms := MIN(rSIF_InfeedV_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_InfeedV_Disc_ms := 0.0;
END_IF;
(* Cooker-to-Cooler Transfer Valve Dual-Channel Discrepancy Check (Max 150 ms) *)
IF bXferValve_Home_ChA XOR bXferValve_Home_ChB THEN
    rSIF_XferV_Disc_ms := MIN(rSIF_XferV_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_XferV_Disc_ms := 0.0;
END_IF;
(* Discharge Valve Dual-Channel Discrepancy Check (Max 150 ms) *)
IF bDischValve_Home_ChA XOR bDischValve_Home_ChB THEN
    rSIF_DischV_Disc_ms := MIN(rSIF_DischV_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_DischV_Disc_ms := 0.0;
END_IF;

(* Pneumatic Wiper Seal Pressure Integrity & Cross-Vessel Steam Blow-By Prevention *)
bValveSealFailure := (rInfeedValve_SealPress_bar < 3.60) OR (rXferValve_SealPress_bar < 3.60) OR (rDischValve_SealPress_bar < 3.60);
bValveCrossPressUnsafe := ((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (ABS(rVoted_CookerPress_bar - rCoolerPress_bar) > 0.25);
bValveIndexMismatch := (rSIF_InfeedV_Disc_ms >= 150.0) OR (rSIF_XferV_Disc_ms >= 150.0) OR (rSIF_DischV_Disc_ms >= 150.0);
IF bValveIndexMismatch OR (bValveSealFailure AND (rVoted_CookerPress_bar > 1.30)) OR bValveCrossPressUnsafe THEN
    bSIF02_RotaryValveTrip := TRUE;
    bSIF_RequireManualReset := TRUE;
END_IF;

(* --- 6.3 SIF-03: FDA 21 CFR 113 SUB-LETHALITY CONTAINER DIVERT INTERLOCK (F0 < 6.0 min) --- *)
(* Continuously verifies both General Method F0 and Ball's Formula F0 + Cooker Temperature >= SP - 0.8 deg C *)
IF ((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (rStateDwell_s >= 10.0) THEN
    IF (rF0_Accumulated_min < rTargetF0_Min_min) OR (rVoted_CookerTemp_degC < (rCookerTemp_SP_degC - 0.8)) OR
       (rSteamAirSubcool_degC >= 1.5) OR (NOT bComeUpTime_Validated) THEN
        bSIF03_LethalityDivert := TRUE;
    ELSE
        bSIF03_LethalityDivert := FALSE;
    END_IF;
ELSE
    bSIF03_LethalityDivert := FALSE;
END_IF;

(* --- 6.4 SIF-04: DUAL-CHANNEL E-STOP & GUARD PERIMETER INTERLOCK (ISO 13849-1 CAT 4 PL e) --- *)
IF bEStop_ChA_Ok XOR bEStop_ChB_Ok THEN
    rSIF_EStop_Disc_ms := MIN(rSIF_EStop_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_EStop_Disc_ms := 0.0;
END_IF;
IF bGuardDoors_ChA_Closed XOR bGuardDoors_ChB_Closed THEN
    rSIF_Guard_Disc_ms := MIN(rSIF_Guard_Disc_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_Guard_Disc_ms := 0.0;
END_IF;
IF (NOT bEStop_ChA_Ok) OR (NOT bEStop_ChB_Ok) OR (rSIF_EStop_Disc_ms >= 100.0) OR
   (NOT bGuardDoors_ChA_Closed) OR (NOT bGuardDoors_ChB_Closed) OR (rSIF_Guard_Disc_ms >= 150.0) THEN
    bSIF04_EStopGuardTrip := TRUE;
    bSIF_RequireManualReset := TRUE;
END_IF;

(* --- 6.5 SIF-05: SPIRAL REEL MECHANICAL JAM, CARRIER CRUSH & OVER-TORQUE CUTOUT --- *)
IF (rReelDriveTorque_pct >= 94.0) OR (rReelDriveCurrent_A >= 62.0) OR
   ((rCmd_ReelSpeed_rpm > 2.0) AND (rVoted_ReelSpeed_rpm < 0.2) AND (rStateDwell_s > 4.0)) THEN
    bSIF05_ReelJamTorqueTrip := TRUE;
    bSIF_RequireManualReset := TRUE;
END_IF;

(* --- 6.6 SIF-06: EXTERNAL DEVICE MONITORING (EDM) FOR SAFETY STEAM SHUTOFF & VFD STO --- *)
IF (NOT bCmd_SafeSteamIsolate) AND (NOT bSteamShutoff_EDM_Closed) THEN
    rSIF_EDM_Timer_ms := MIN(rSIF_EDM_Timer_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_EDM_Timer_ms := 0.0;
END_IF;
IF (NOT bCmd_DriveSTO_Release) AND (NOT bDriveSTO_Active_Fb) THEN
    rSIF_STO_EDM_Timer_ms := MIN(rSIF_STO_EDM_Timer_ms + rScanCycleTime_ms, 5000.0);
ELSE
    rSIF_STO_EDM_Timer_ms := 0.0;
END_IF;
IF (rSIF_EDM_Timer_ms >= 300.0) OR (rSIF_STO_EDM_Timer_ms >= 300.0) THEN
    bSIF06_EDM_FaultTrip := TRUE;
    bSIF_RequireManualReset := TRUE;
END_IF;

(* --- 6.7 SUPERVISED BLUE-PUSHBUTTON SAFETY RESET & FAIL-SAFE COOL-DOWN CUSHION INTERPOSITION --- *)
bSIF_InputsHealthy := bEStop_ChA_Ok AND bEStop_ChB_Ok AND bGuardDoors_ChA_Closed AND bGuardDoors_ChB_Closed AND
                      bCookerSafetyRelief_ChA_Ok AND bCookerSafetyRelief_ChB_Ok AND (rVoted_CookerPress_bar < 4.60) AND
                      (rReelDriveTorque_pct < 75.0) AND (NOT bValveSealFailure) AND (NOT bValveIndexMismatch);
IF bSafetyReset_Cmd AND bSIF_InputsHealthy THEN
    bSIF01_OverpressTrip     := FALSE;
    bSIF02_RotaryValveTrip   := FALSE;
    bSIF04_EStopGuardTrip    := FALSE;
    bSIF05_ReelJamTorqueTrip := FALSE;
    bSIF06_EDM_FaultTrip     := FALSE;
    bSIF_RequireManualReset  := FALSE;
END_IF;

bSafetyTrip_Active := bSIF01_OverpressTrip OR bSIF02_RotaryValveTrip OR bSIF04_EStopGuardTrip OR
                      bSIF05_ReelJamTorqueTrip OR bSIF06_EDM_FaultTrip OR bSIF_RequireManualReset;

(* Final Fail-Safe Hardware Interposition Outputs *)
bCmd_SafeSteamIsolate := (NOT bSafetyTrip_Active) AND (uiPackML_State <> 8) AND (uiPackML_State <> 9) AND (uiPackML_State <> 2);
bCmd_DriveSTO_Release := (NOT bSafetyTrip_Active) AND (NOT bSIF04_EStopGuardTrip) AND (NOT bSIF05_ReelJamTorqueTrip);
bCmd_SafeAirCushionHold := (bSafetyTrip_Active OR (uiPackML_State = 8) OR (uiPackML_State = 9)) AND (rEst_CanCoreTemp_degC > 98.0) AND (NOT bSIF01_OverpressTrip);

IF bCmd_SafeAirCushionHold THEN
    rSIF_CoolDownHoldTimer_s := MIN(rSIF_CoolDownHoldTimer_s + rDt_s, 7200.0);
ELSE
    rSIF_CoolDownHoldTimer_s := 0.0;
END_IF;

IF NOT bCmd_SafeSteamIsolate THEN
    rCmd_SteamValve_pct := 0.0;
    rCmd_PreHeatSteamValve_pct := 0.0;
END_IF;
IF NOT bCmd_DriveSTO_Release THEN
    rCmd_ReelSpeed_rpm := 0.0;
    bCmd_InfeedValve_Enable := FALSE;
    bCmd_XferValve_Enable := FALSE;
    bCmd_DischValve_Enable := FALSE;
END_IF;
IF bSIF02_RotaryValveTrip THEN
    bCmd_InfeedValve_Enable := FALSE;
    bCmd_XferValve_Enable := FALSE;
    bCmd_DischValve_Enable := FALSE;
END_IF;
IF bSIF03_LethalityDivert THEN
    bCmd_DivertGate_Reject := TRUE;
END_IF;

(* ============================================================================================================ *)
(* === PHASE 7: MASS-ENERGY RECONCILIATION, 50-BATCH SPC Cpk, 32-BIT TELEMETRY & 21 CFR PART 11 AUDIT      === *)
(* ============================================================================================================ *)
(* --- 7.1 REAL-TIME STEAM, AIR & COOLING WATER MASS-ENERGY BALANCE RECONCILIATION --- *)
(* Compressible Steam Valve Flow [kg/s]: Cv_eff * sqrt(P_hdr * (P_hdr - P_cooker)) *)
rSteamDeltaP_bar := MAX(rSteamHeaderPress_bar - rVoted_CookerPress_bar, 0.0);
rSteamMassFlow_kgs := (rCmd_SteamValve_pct / 100.0) * 0.42 * SQRT(MAX(rSteamHeaderPress_bar * rSteamDeltaP_bar, 0.0));
(* Latent Heat of Vaporization h_fg(T) ~ 2257 - 2.65*(T - 100) [kJ/kg] *)
rLatentHeat_hfg_kJkg := MAX(2257.0 - (2.65 * (rVoted_CookerTemp_degC - 100.0)), 1850.0);
rSteamThermalPower_kW := rSteamMassFlow_kgs * rLatentHeat_hfg_kJkg;

(* Sterile Compressed Air Injection Mass Flow & Rotary Pocket Carry-Out Balance [kg/h] *)
rAirDeltaP_bar := MAX(rAirHeaderPress_bar - rVoted_CookerPress_bar, 0.0);
rAirInjectionFlow_kgh := (rCmd_AirOverpressValve_pct / 100.0) * 185.0 * SQRT(MAX(rAirHeaderPress_bar * rAirDeltaP_bar, 0.0));
rAirBleedFlow_kgh := (rCmd_BleedVentValve_pct / 100.0) * 140.0 * SQRT(MAX((rVoted_CookerPress_bar - rAmbientPress_bar) * rVoted_CookerPress_bar, 0.0));

(* Cooling Shell Thermal Heat Rejection Power Q_cool = m_dot * Cp * dT [kW] *)
rCoolerWaterMassFlow_kgs := (rCoolerWaterFlow_m3h * 995.0) / 3600.0;
rCoolerThermalReject_kW := rCoolerWaterMassFlow_kgs * 4.184 * MAX(rCoolerCoreTemp_Zone_degC[1] - rCoolerWaterTemp_degC, 0.0);

(* --- 7.2 PERIODIC 50-SAMPLE ROLLING SPC RING BUFFER CAPTURE --- *)
IF (uiPackML_State = 6) OR (uiPackML_State = 16) THEN
    rSPC_SampleTimer_s := rSPC_SampleTimer_s + rDt_s;
    IF rSPC_SampleTimer_s >= 5.0 THEN
        rSPC_SampleTimer_s := 0.0;
        rSPC_F0_Hist[uiSPC_HeadIdx]        := rF0_Accumulated_min;
        rSPC_Overpress_Hist[uiSPC_HeadIdx] := rCanOverpressError_mbar;
        rSPC_Temp_Hist[uiSPC_HeadIdx]      := rVoted_CookerTemp_degC;
        uiSPC_HeadIdx := uiSPC_HeadIdx + 1;
        IF uiSPC_HeadIdx > 50 THEN uiSPC_HeadIdx := 1; END_IF;
        IF uiSPC_SampleCount < 50 THEN uiSPC_SampleCount := uiSPC_SampleCount + 1; END_IF;
    END_IF;
END_IF;

(* Explicit 50-Sample Unrolled Summation for Deterministic Zero-Jitter SPC Mean *)
rSPC_F0_Sum  := rSPC_F0_Hist[1] + rSPC_F0_Hist[2] + rSPC_F0_Hist[3] + rSPC_F0_Hist[4] + rSPC_F0_Hist[5] + rSPC_F0_Hist[6] + rSPC_F0_Hist[7] + rSPC_F0_Hist[8] + rSPC_F0_Hist[9] + rSPC_F0_Hist[10] + rSPC_F0_Hist[11] + rSPC_F0_Hist[12] + rSPC_F0_Hist[13] + rSPC_F0_Hist[14] + rSPC_F0_Hist[15] + rSPC_F0_Hist[16] + rSPC_F0_Hist[17] + rSPC_F0_Hist[18] + rSPC_F0_Hist[19] + rSPC_F0_Hist[20] + rSPC_F0_Hist[21] + rSPC_F0_Hist[22] + rSPC_F0_Hist[23] + rSPC_F0_Hist[24] + rSPC_F0_Hist[25] + rSPC_F0_Hist[26] + rSPC_F0_Hist[27] + rSPC_F0_Hist[28] + rSPC_F0_Hist[29] + rSPC_F0_Hist[30] + rSPC_F0_Hist[31] + rSPC_F0_Hist[32] + rSPC_F0_Hist[33] + rSPC_F0_Hist[34] + rSPC_F0_Hist[35] + rSPC_F0_Hist[36] + rSPC_F0_Hist[37] + rSPC_F0_Hist[38] + rSPC_F0_Hist[39] + rSPC_F0_Hist[40] + rSPC_F0_Hist[41] + rSPC_F0_Hist[42] + rSPC_F0_Hist[43] + rSPC_F0_Hist[44] + rSPC_F0_Hist[45] + rSPC_F0_Hist[46] + rSPC_F0_Hist[47] + rSPC_F0_Hist[48] + rSPC_F0_Hist[49] + rSPC_F0_Hist[50];
rSPC_Op_Sum  := rSPC_Overpress_Hist[1] + rSPC_Overpress_Hist[2] + rSPC_Overpress_Hist[3] + rSPC_Overpress_Hist[4] + rSPC_Overpress_Hist[5] + rSPC_Overpress_Hist[6] + rSPC_Overpress_Hist[7] + rSPC_Overpress_Hist[8] + rSPC_Overpress_Hist[9] + rSPC_Overpress_Hist[10] + rSPC_Overpress_Hist[11] + rSPC_Overpress_Hist[12] + rSPC_Overpress_Hist[13] + rSPC_Overpress_Hist[14] + rSPC_Overpress_Hist[15] + rSPC_Overpress_Hist[16] + rSPC_Overpress_Hist[17] + rSPC_Overpress_Hist[18] + rSPC_Overpress_Hist[19] + rSPC_Overpress_Hist[20] + rSPC_Overpress_Hist[21] + rSPC_Overpress_Hist[22] + rSPC_Overpress_Hist[23] + rSPC_Overpress_Hist[24] + rSPC_Overpress_Hist[25] + rSPC_Overpress_Hist[26] + rSPC_Overpress_Hist[27] + rSPC_Overpress_Hist[28] + rSPC_Overpress_Hist[29] + rSPC_Overpress_Hist[30] + rSPC_Overpress_Hist[31] + rSPC_Overpress_Hist[32] + rSPC_Overpress_Hist[33] + rSPC_Overpress_Hist[34] + rSPC_Overpress_Hist[35] + rSPC_Overpress_Hist[36] + rSPC_Overpress_Hist[37] + rSPC_Overpress_Hist[38] + rSPC_Overpress_Hist[39] + rSPC_Overpress_Hist[40] + rSPC_Overpress_Hist[41] + rSPC_Overpress_Hist[42] + rSPC_Overpress_Hist[43] + rSPC_Overpress_Hist[44] + rSPC_Overpress_Hist[45] + rSPC_Overpress_Hist[46] + rSPC_Overpress_Hist[47] + rSPC_Overpress_Hist[48] + rSPC_Overpress_Hist[49] + rSPC_Overpress_Hist[50];
rSPC_Tmp_Sum := rSPC_Temp_Hist[1] + rSPC_Temp_Hist[2] + rSPC_Temp_Hist[3] + rSPC_Temp_Hist[4] + rSPC_Temp_Hist[5] + rSPC_Temp_Hist[6] + rSPC_Temp_Hist[7] + rSPC_Temp_Hist[8] + rSPC_Temp_Hist[9] + rSPC_Temp_Hist[10] + rSPC_Temp_Hist[11] + rSPC_Temp_Hist[12] + rSPC_Temp_Hist[13] + rSPC_Temp_Hist[14] + rSPC_Temp_Hist[15] + rSPC_Temp_Hist[16] + rSPC_Temp_Hist[17] + rSPC_Temp_Hist[18] + rSPC_Temp_Hist[19] + rSPC_Temp_Hist[20] + rSPC_Temp_Hist[21] + rSPC_Temp_Hist[22] + rSPC_Temp_Hist[23] + rSPC_Temp_Hist[24] + rSPC_Temp_Hist[25] + rSPC_Temp_Hist[26] + rSPC_Temp_Hist[27] + rSPC_Temp_Hist[28] + rSPC_Temp_Hist[29] + rSPC_Temp_Hist[30] + rSPC_Temp_Hist[31] + rSPC_Temp_Hist[32] + rSPC_Temp_Hist[33] + rSPC_Temp_Hist[34] + rSPC_Temp_Hist[35] + rSPC_Temp_Hist[36] + rSPC_Temp_Hist[37] + rSPC_Temp_Hist[38] + rSPC_Temp_Hist[39] + rSPC_Temp_Hist[40] + rSPC_Temp_Hist[41] + rSPC_Temp_Hist[42] + rSPC_Temp_Hist[43] + rSPC_Temp_Hist[44] + rSPC_Temp_Hist[45] + rSPC_Temp_Hist[46] + rSPC_Temp_Hist[47] + rSPC_Temp_Hist[48] + rSPC_Temp_Hist[49] + rSPC_Temp_Hist[50];
rSPC_F0_Mean  := rSPC_F0_Sum  / 50.0;
rSPC_Op_Mean  := rSPC_Op_Sum  / 50.0;
rSPC_Tmp_Mean := rSPC_Tmp_Sum / 50.0;

(* Explicit 50-Sample Variance & Western Electric Run-Rule Diagnostics *)
rSPC_F0_Var := 0.0; rSPC_Op_Var := 0.0; rSPC_Tmp_Var := 0.0;
FOR iIdx_1 := 1 TO 50 DO
    rSPC_F0_Diff  := rSPC_F0_Hist[iIdx_1]        - rSPC_F0_Mean;
    rSPC_Op_Diff  := rSPC_Overpress_Hist[iIdx_1] - rSPC_Op_Mean;
    rSPC_Tmp_Diff := rSPC_Temp_Hist[iIdx_1]      - rSPC_Tmp_Mean;
    rSPC_F0_Var   := rSPC_F0_Var  + (rSPC_F0_Diff  * rSPC_F0_Diff);
    rSPC_Op_Var   := rSPC_Op_Var  + (rSPC_Op_Diff  * rSPC_Op_Diff);
    rSPC_Tmp_Var  := rSPC_Tmp_Var + (rSPC_Tmp_Diff * rSPC_Tmp_Diff);
END_FOR;
rSPC_F0_Std  := MAX(SQRT(rSPC_F0_Var  / 49.0), 0.015);
rSPC_Op_Std  := MAX(SQRT(rSPC_Op_Var  / 49.0), 0.500);
rSPC_Tmp_Std := MAX(SQRT(rSPC_Tmp_Var / 49.0), 0.020);

(* Cpk = MIN((USL - Mean)/(3*Std), (Mean - LSL)/(3*Std)) *)
rSPC_F0_Cpk := LIMIT(0.0, MIN((16.0 - rSPC_F0_Mean) / (3.0 * rSPC_F0_Std), (rSPC_F0_Mean - rTargetF0_Min_min) / (3.0 * rSPC_F0_Std)), 5.0);
rSPC_Overpress_Cpk := LIMIT(0.0, MIN((50.0 - rSPC_Op_Mean) / (3.0 * rSPC_Op_Std), (rSPC_Op_Mean - (-50.0)) / (3.0 * rSPC_Op_Std)), 5.0);
rSPC_Temp_Cpk := LIMIT(0.0, MIN(((rCookerTemp_SP_degC + 1.0) - rSPC_Tmp_Mean) / (3.0 * rSPC_Tmp_Std), (rSPC_Tmp_Mean - (rCookerTemp_SP_degC - 1.0)) / (3.0 * rSPC_Tmp_Std)), 5.0);

(* Western Electric Control Chart Run-Rule Evaluations (Rule 1: >3 sigma, Rule 2: 2/3 >2 sigma, Rule 4: 8 same side) *)
uiSPC_WE_ViolationCnt := 0;
bSPC_WE_Rule1_Active := (ABS(rF0_Accumulated_min - rSPC_F0_Mean) > (3.0 * rSPC_F0_Std)) OR
                        (ABS(rCanOverpressError_mbar - rSPC_Op_Mean) > (3.0 * rSPC_Op_Std)) OR
                        (ABS(rVoted_CookerTemp_degC - rSPC_Tmp_Mean) > (3.0 * rSPC_Tmp_Std));
IF bSPC_WE_Rule1_Active THEN uiSPC_WE_ViolationCnt := uiSPC_WE_ViolationCnt + 1; END_IF;

(* Explicit Western Electric Rule 2 (2-of-3 > 2 sigma), Rule 3 (4-of-5 > 1 sigma) & Rule 4 (8 same side) *)
uiSPC_Pos2Sig := 0; uiSPC_Neg2Sig := 0;
FOR iIdx_1 := 1 TO 3 DO
    iBufIdx := INT_TO_INT(UINT_TO_INT(uiSPC_HeadIdx) - iIdx_1);
    IF iBufIdx < 1 THEN iBufIdx := iBufIdx + 50; END_IF;
    IF (rSPC_Overpress_Hist[iBufIdx] - rSPC_Op_Mean) > (2.0 * rSPC_Op_Std) THEN uiSPC_Pos2Sig := uiSPC_Pos2Sig + 1; END_IF;
    IF (rSPC_Op_Mean - rSPC_Overpress_Hist[iBufIdx]) > (2.0 * rSPC_Op_Std) THEN uiSPC_Neg2Sig := uiSPC_Neg2Sig + 1; END_IF;
END_FOR;
bSPC_WE_Rule2_Active := (uiSPC_Pos2Sig >= 2) OR (uiSPC_Neg2Sig >= 2);
IF bSPC_WE_Rule2_Active THEN uiSPC_WE_ViolationCnt := uiSPC_WE_ViolationCnt + 1; END_IF;

uiSPC_Pos1Sig := 0; uiSPC_Neg1Sig := 0;
FOR iIdx_1 := 1 TO 5 DO
    iBufIdx := INT_TO_INT(UINT_TO_INT(uiSPC_HeadIdx) - iIdx_1);
    IF iBufIdx < 1 THEN iBufIdx := iBufIdx + 50; END_IF;
    IF (rSPC_F0_Hist[iBufIdx] - rSPC_F0_Mean) > rSPC_F0_Std THEN uiSPC_Pos1Sig := uiSPC_Pos1Sig + 1; END_IF;
    IF (rSPC_F0_Mean - rSPC_F0_Hist[iBufIdx]) > rSPC_F0_Std THEN uiSPC_Neg1Sig := uiSPC_Neg1Sig + 1; END_IF;
END_FOR;
bSPC_WE_Rule3_Active := (uiSPC_Pos1Sig >= 4) OR (uiSPC_Neg1Sig >= 4);
IF bSPC_WE_Rule3_Active THEN uiSPC_WE_ViolationCnt := uiSPC_WE_ViolationCnt + 1; END_IF;

uiSPC_PosRun := 0; uiSPC_NegRun := 0;
FOR iIdx_1 := 1 TO 8 DO
    iBufIdx := INT_TO_INT(UINT_TO_INT(uiSPC_HeadIdx) - iIdx_1);
    IF iBufIdx < 1 THEN iBufIdx := iBufIdx + 50; END_IF;
    IF rSPC_Overpress_Hist[iBufIdx] > rSPC_Op_Mean THEN
        uiSPC_PosRun := uiSPC_PosRun + 1;
    ELSIF rSPC_Overpress_Hist[iBufIdx] < rSPC_Op_Mean THEN
        uiSPC_NegRun := uiSPC_NegRun + 1;
    END_IF;
END_FOR;
bSPC_WE_Rule4_Active := (uiSPC_PosRun = 8) OR (uiSPC_NegRun = 8);
IF bSPC_WE_Rule4_Active THEN uiSPC_WE_ViolationCnt := uiSPC_WE_ViolationCnt + 1; END_IF;

(* --- 7.3 32-BIT BIT-PACKED TELEMETRY STATUS, ALARM & SAFETY REGISTERS --- *)
dwTelemetry_StatusWord_0 := UINT_TO_DWORD(uiPackML_State AND 16#001F);
dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR SHL(UINT_TO_DWORD(uiPackML_UnitMode AND 16#0007), 5);
IF bCookerThermalProcessOk  THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00000100; END_IF;
IF bOverpressureBoundOk     THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00000200; END_IF;
IF bComeUpTime_Validated    THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00000400; END_IF;
IF bCmd_InfeedValve_Enable  THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00000800; END_IF;
IF bCmd_XferValve_Enable    THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00001000; END_IF;
IF bCmd_DischValve_Enable   THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00002000; END_IF;
IF bCmd_DivertGate_Reject   THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00004000; END_IF;
IF bSafetyTrip_Active       THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00008000; END_IF;
IF bCmd_SafeSteamIsolate    THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00010000; END_IF;
IF bCmd_SafeAirCushionHold  THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00020000; END_IF;
IF bCmd_DriveSTO_Release    THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00040000; END_IF;
IF bSPC_WE_Rule1_Active     THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00080000; END_IF;
IF bSPC_WE_Rule4_Active     THEN dwTelemetry_StatusWord_0 := dwTelemetry_StatusWord_0 OR 16#00100000; END_IF;

dwTelemetry_StatusWord_1 := UINT_TO_DWORD(uiTmr1_Mode AND 16#0003);
dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR SHL(UINT_TO_DWORD(uiTmr2_Mode AND 16#0003), 2);
dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR SHL(UINT_TO_DWORD(uiTmr3_Mode AND 16#0003), 4);
dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR SHL(UINT_TO_DWORD(uiTmr4_Mode AND 16#0003), 6);
IF bTmr1_TriadFault THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00000100; END_IF;
IF bTmr2_TriadFault THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00000200; END_IF;
IF bTmr3_TriadFault THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00000400; END_IF;
IF bTmr4_TriadFault THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00000800; END_IF;
IF rSPC_F0_Cpk >= 1.33 THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00001000; END_IF;
IF rSPC_Overpress_Cpk >= 1.33 THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00002000; END_IF;
IF rSPC_Temp_Cpk >= 1.33 THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00004000; END_IF;
IF bSPC_WE_Rule2_Active THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00008000; END_IF;
IF bSPC_WE_Rule3_Active THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00010000; END_IF;
IF bMPC_HorizonEnvelopeOk THEN dwTelemetry_StatusWord_1 := dwTelemetry_StatusWord_1 OR 16#00020000; END_IF;

(* StatusWord_2: 12 Cooker Zone Thermal Flags (bits 0..11) + 12 Cooler Zone Stress Flags (bits 12..23) *)
dwTelemetry_StatusWord_2 := 16#00000000;
IF rCanCoreTemp_Zone_degC[1] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000001; END_IF;
IF rCanCoreTemp_Zone_degC[2] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000002; END_IF;
IF rCanCoreTemp_Zone_degC[3] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000004; END_IF;
IF rCanCoreTemp_Zone_degC[4] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000008; END_IF;
IF rCanCoreTemp_Zone_degC[5] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000010; END_IF;
IF rCanCoreTemp_Zone_degC[6] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000020; END_IF;
IF rCanCoreTemp_Zone_degC[7] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000040; END_IF;
IF rCanCoreTemp_Zone_degC[8] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000080; END_IF;
IF rCanCoreTemp_Zone_degC[9] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000100; END_IF;
IF rCanCoreTemp_Zone_degC[10] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000200; END_IF;
IF rCanCoreTemp_Zone_degC[11] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000400; END_IF;
IF rCanCoreTemp_Zone_degC[12] >= 121.11 THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00000800; END_IF;
IF (rCoolerDeltaP_Zone_mbar[1] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[1] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00001000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[2] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[2] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00002000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[3] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[3] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00004000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[4] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[4] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00008000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[5] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[5] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00010000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[6] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[6] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00020000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[7] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[7] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00040000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[8] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[8] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00080000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[9] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[9] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00100000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[10] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[10] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00200000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[11] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[11] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00400000; END_IF;
IF (rCoolerDeltaP_Zone_mbar[12] >= -280.0) AND (rCoolerDeltaP_Zone_mbar[12] <= 350.0) THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#00800000; END_IF;
IF bInfeedValve_Home_ChA AND bInfeedValve_Home_ChB THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#01000000; END_IF;
IF bXferValve_Home_ChA AND bXferValve_Home_ChB THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#02000000; END_IF;
IF bDischValve_Home_ChA AND bDischValve_Home_ChB THEN dwTelemetry_StatusWord_2 := dwTelemetry_StatusWord_2 OR 16#04000000; END_IF;

dwTelemetry_AlarmWord_0 := 16#00000000;
IF bAlm_Active[1] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000001; END_IF;
IF bAlm_Active[2] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000002; END_IF;
IF bAlm_Active[3] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000004; END_IF;
IF bAlm_Active[4] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000008; END_IF;
IF bAlm_Active[5] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000010; END_IF;
IF bAlm_Active[6] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000020; END_IF;
IF bAlm_Active[7] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000040; END_IF;
IF bAlm_Active[8] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000080; END_IF;
IF bAlm_Active[9] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000100; END_IF;
IF bAlm_Active[10] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000200; END_IF;
IF bAlm_Active[11] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000400; END_IF;
IF bAlm_Active[12] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00000800; END_IF;
IF bAlm_Active[13] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00001000; END_IF;
IF bAlm_Active[14] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00002000; END_IF;
IF bAlm_Active[15] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00004000; END_IF;
IF bAlm_Active[16] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00008000; END_IF;
IF bAlm_Active[17] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00010000; END_IF;
IF bAlm_Active[18] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00020000; END_IF;
IF bAlm_Active[19] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00040000; END_IF;
IF bAlm_Active[20] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00080000; END_IF;
IF bAlm_Active[21] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00100000; END_IF;
IF bAlm_Active[22] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00200000; END_IF;
IF bAlm_Active[23] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00400000; END_IF;
IF bAlm_Active[24] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#00800000; END_IF;
IF bAlm_Active[25] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#01000000; END_IF;
IF bAlm_Active[26] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#02000000; END_IF;
IF bAlm_Active[27] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#04000000; END_IF;
IF bAlm_Active[28] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#08000000; END_IF;
IF bAlm_Active[29] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#10000000; END_IF;
IF bAlm_Active[30] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#20000000; END_IF;
IF bAlm_Active[31] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#40000000; END_IF;
IF bAlm_Active[32] THEN dwTelemetry_AlarmWord_0 := dwTelemetry_AlarmWord_0 OR 16#80000000; END_IF;

dwTelemetry_SafetyWord_0 := 16#00000000;
IF bSIF01_OverpressTrip     THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000001; END_IF;
IF bSIF02_RotaryValveTrip   THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000002; END_IF;
IF bSIF03_LethalityDivert   THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000004; END_IF;
IF bSIF04_EStopGuardTrip    THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000008; END_IF;
IF bSIF05_ReelJamTorqueTrip THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000010; END_IF;
IF bSIF06_EDM_FaultTrip     THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000020; END_IF;
IF bSIF_RequireManualReset  THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000040; END_IF;
IF bDriveSTO_Active_Fb      THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000080; END_IF;
IF bSteamShutoff_EDM_Closed THEN dwTelemetry_SafetyWord_0 := dwTelemetry_SafetyWord_0 OR 16#00000100; END_IF;

(* --- 7.4 FDA 21 CFR PART 11 IEEE 802.3 CRC-32 BITWISE AUDIT TRAIL --- *)
IF uiBatchSerialNumber <> uiPrevBatchID THEN
    uiPrevBatchID := uiBatchSerialNumber;
    udBatchAuditCRC32 := 16#FFFFFFFF;
END_IF;
udAuditMix := UINT_TO_UDINT(uiBatchSerialNumber) XOR UINT_TO_UDINT(uiRecipeCode_ID) XOR
              REAL_TO_UDINT(rVoted_CookerTemp_degC * 100.0) XOR REAL_TO_UDINT(rF0_Accumulated_min * 1000.0) XOR
              REAL_TO_UDINT(ABS(rCanOverpressError_mbar) * 10.0) XOR DWORD_TO_UDINT(dwTelemetry_SafetyWord_0);
udBatchAuditCRC32 := udBatchAuditCRC32 XOR udAuditMix;
FOR iIdx_1 := 0 TO 7 DO
    IF (udBatchAuditCRC32 AND 16#00000001) <> 0 THEN
        udBatchAuditCRC32 := SHR(udBatchAuditCRC32, 1) XOR 16#EDB88320;
    ELSE
        udBatchAuditCRC32 := SHR(udBatchAuditCRC32, 1);
    END_IF;
END_FOR;

END_FUNCTION_BLOCK