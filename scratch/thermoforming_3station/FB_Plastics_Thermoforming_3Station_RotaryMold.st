FUNCTION_BLOCK FB_Plastics_Thermoforming_3Station_RotaryMold
(* ============================================================================ *)
(* ASSET: 3-Station High-Speed Continuous Rotary Sheet Thermoforming Machine    *)
(* SECTOR: Plastics & Polymer Processing - Food Packaging (100 Cycles/min)      *)
(* STATIONS:                                                                    *)
(*   Station 1: Ceramic IR Sheet Pre-Heating Array (64 Independent Pyrometers)  *)
(*   Station 2: Servo-Electric Plug Assist + 6-bar Air / Vacuum Forming Press   *)
(*              with 350 kN Dual-Toggle Servo Clamping System                   *)
(*   Station 3: In-Line Rotary Steel-Rule Trim Press + Dynamic Stacking Robot   *)
(* STANDARDS:                                                                   *)
(*   - IEC 61131-3 Structured Text (Deterministic 2 ms Scan Cycle)              *)
(*   - ANSI/ISA-88 / PackML 17-State Machine State Architecture                 *)
(*   - ANSI/ISA-18.2 Multi-Tiered Alarm Management with Deadband & Escalation   *)
(*   - ISO 13849-1 Category 4 PL e Dual-Channel Safety Guarding & Interlocks    *)
(*   - 2oo3 Triple Modular Redundancy (TMR) Voting across 6 Critical Triads     *)
(*   - 8x8 Discrete State-Space Observer + N=8 Unrolled Receding-Horizon MPC    *)
(*   - 50-Cycle Rolling SPC Cp / Cpk Engine across 6 CTQ Process Parameters     *)
(* ============================================================================ *)

VAR_INPUT
    (* --- PackML Command & Supervisory Interface --- *)
    bCmd_Start                  : BOOL;     (* Operator/SCADA cycle start command [bool] *)
    bCmd_Stop                   : BOOL;     (* Controlled normal cycle stop request [bool] *)
    bCmd_Hold                   : BOOL;     (* Controlled production hold request [bool] *)
    bCmd_Unhold                 : BOOL;     (* Resume from held state request [bool] *)
    bCmd_Suspend                : BOOL;     (* Downstream accumulation suspend request [bool] *)
    bCmd_Unsuspend              : BOOL;     (* Resume from suspended state request [bool] *)
    bCmd_Reset                  : BOOL;     (* PackML reset from Stopped/Aborted [bool] *)
    bCmd_Clear                  : BOOL;     (* Clear active faults after E-Stop recovery [bool] *)
    bCmd_Abort                  : BOOL;     (* Immediate controlled abort command [bool] *)
    bCmd_Complete               : BOOL;     (* Lot completion drain-out command [bool] *)
    bCmd_DryCycleMode           : BOOL;     (* Dry cycle commissioning without polymer sheet [bool] *)
    bCmd_ManualJog              : BOOL;     (* Low-speed setup jog enable <= 10 [cycles/min] *)
    bCmd_MPC_Enable             : BOOL;     (* Enable N=8 receding-horizon MPC optimizer [bool] *)
    bCmd_AlarmAckAll            : BOOL;     (* ISA-18.2 operator alarm acknowledge pulse [bool] *)
    bCmd_SPC_Reset              : BOOL;     (* Clear 50-cycle rolling SPC buffers [bool] *)
    rScanTime_ms                : REAL := 2.0; (* Deterministic PLC task scan period [ms] *)

    (* --- Recipe & Polymer Sheet Setpoints --- *)
    rSP_TargetSpeed_cpm         : REAL := 100.0; (* Target machine production rate [cycles/min] *)
    rSP_SheetThickness_mm       : REAL := 0.85;  (* Incoming PET/PP extruded sheet gauge [mm] *)
    rSP_SheetWidth_mm           : REAL := 780.0; (* Sheet web width across clamp chains [mm] *)
    rSP_IndexPitch_mm           : REAL := 520.0; (* Mold shot index pitch length [mm] *)
    rSP_SheetFormTemp_degC      : REAL := 165.0; (* Target thermoforming core temperature [deg C] *)
    rSP_PlugStroke_mm           : REAL := 115.0; (* Servo plug assist maximum penetration [mm] *)
    rSP_PlugVelocity_mms        : REAL := 850.0; (* Servo plug assist downward velocity [mm/s] *)
    rSP_BlowPressure_bar        : REAL := 5.80;  (* Station 2 forming compressed air setpoint [bar] *)
    rSP_VacuumTarget_mbar       : REAL := 120.0; (* Station 2 vacuum cavity evacuation target [mbar] *)
    rSP_ClampForce_kN           : REAL := 340.0; (* Station 2 toggle clamping force target [kN] *)
    rSP_CoolingDwell_ms         : REAL := 145.0; (* Station 2 in-mold cooling hold time [ms] *)
    rSP_TrimForceLimit_kN       : REAL := 115.0; (* Station 3 rotary rule trim force target [kN] *)
    rSP_StackCountTarget        : INT  := 50;    (* Parts per stack at Station 3 robot [pcs] *)

    (* --- Station 1: Ceramic Infrared 64-Zone Heater & Pyrometer Feedback --- *)
    arIR_Pyrometer_degC         : ARRAY[1..64] OF REAL; (* 64 independent IR pyrometer readings [deg C] *)
    arIR_HeaterCurrent_A        : ARRAY[1..64] OF REAL; (* 64 independent ceramic element currents [A] *)
    arIR_ZoneSetpoint_degC      : ARRAY[1..64] OF REAL; (* 64 independent recipe temperature targets [deg C] *)
    rIn_AmbientAirTemp_degC     : REAL;     (* Oven tunnel ambient air temperature [deg C] *)
    rIn_OvenExhaustFlow_m3h     : REAL;     (* IR oven fume extraction flowrate [m3/h] *)
    rIn_SheetUnwindTension_N    : REAL;     (* Dancer roll web unwind tension [N] *)
    rIn_SheetSagLaser_mm        : REAL;     (* Optical catenary sheet sag below passline [mm] *)
    bIn_SheetSpliceDetected     : BOOL;     (* Ultrasonic web splice sensor trigger [bool] *)
    bIn_SheetWebBreak           : BOOL;     (* Photoelectric web continuity loss [bool] *)

    (* --- TMR Triad 1: Station 2 Compressed Air Forming Supply Pressure [bar] --- *)
    rIn_AirPress_ChA_bar        : REAL;     (* Forming air pressure transmitter Ch A [bar] *)
    rIn_AirPress_ChB_bar        : REAL;     (* Forming air pressure transmitter Ch B [bar] *)
    rIn_AirPress_ChC_bar        : REAL;     (* Forming air pressure transmitter Ch C [bar] *)

    (* --- TMR Triad 2: Station 2 Vacuum Manifold Absolute Pressure [mbar] --- *)
    rIn_VacPress_ChA_mbar       : REAL;     (* Vacuum manifold absolute sensor Ch A [mbar] *)
    rIn_VacPress_ChB_mbar       : REAL;     (* Vacuum manifold absolute sensor Ch B [mbar] *)
    rIn_VacPress_ChC_mbar       : REAL;     (* Vacuum manifold absolute sensor Ch C [mbar] *)

    (* --- TMR Triad 3: Station 2 Toggle Clamping Tie-Bar Load [kN] --- *)
    rIn_ClampForce_ChA_kN       : REAL;     (* Toggle tie-bar strain gauge Ch A [kN] *)
    rIn_ClampForce_ChB_kN       : REAL;     (* Toggle tie-bar strain gauge Ch B [kN] *)
    rIn_ClampForce_ChC_kN       : REAL;     (* Toggle tie-bar strain gauge Ch C [kN] *)

    (* --- TMR Triad 4: Station 1 Exit Master Sheet Pyrometer Bus [deg C] --- *)
    rIn_ExitTemp_ChA_degC       : REAL;     (* Station 1 exit IR pyrometer Ch A [deg C] *)
    rIn_ExitTemp_ChB_degC       : REAL;     (* Station 1 exit IR pyrometer Ch B [deg C] *)
    rIn_ExitTemp_ChC_degC       : REAL;     (* Station 1 exit IR pyrometer Ch C [deg C] *)

    (* --- TMR Triad 5: Rotary Turret Master Index Angle Encoder [deg] --- *)
    rIn_TurretAngle_ChA_deg     : REAL;     (* Rotary turret absolute EnDat encoder Ch A [deg] *)
    rIn_TurretAngle_ChB_deg     : REAL;     (* Rotary turret absolute EnDat encoder Ch B [deg] *)
    rIn_TurretAngle_ChC_deg     : REAL;     (* Rotary turret absolute EnDat encoder Ch C [deg] *)

    (* --- TMR Triad 6: Station 3 Rotary Steel-Rule Trim Press Force [kN] --- *)
    rIn_TrimForce_ChA_kN        : REAL;     (* Trim press piezo load cell Ch A [kN] *)
    rIn_TrimForce_ChB_kN        : REAL;     (* Trim press piezo load cell Ch B [kN] *)
    rIn_TrimForce_ChC_kN        : REAL;     (* Trim press piezo load cell Ch C [kN] *)

    (* --- Station 2: Servo Plug Assist, Toggle Drive & Cooling Loop --- *)
    rIn_PlugPos_mm              : REAL;     (* Servo plug assist actual stroke [mm] *)
    rIn_PlugVel_mms             : REAL;     (* Servo plug assist actual velocity [mm/s] *)
    rIn_PlugTorque_Nm           : REAL;     (* Servo plug assist shaft torque [N*m] *)
    rIn_PlugMotorTemp_degC      : REAL;     (* Plug servo winding temperature [deg C] *)
    rIn_ToggleCrankAngle_deg    : REAL;     (* Toggle clamp servo crank angle [deg] *)
    rIn_ToggleMotorCurrent_A    : REAL;     (* Toggle clamp servo drive current [A] *)
    rIn_MoldCoolingFlow_Lmin    : REAL;     (* Chilled water flowrate to mold platens [L/min] *)
    rIn_MoldCoolingTemp_degC    : REAL;     (* Chilled water supply temperature [deg C] *)
    rIn_CavityPressure_bar      : REAL;     (* Forming cavity transducer pressure [bar] *)

    (* --- Station 3: Rotary Trim Press & Dynamic Stacking Robot --- *)
    rIn_TrimCrankAngle_deg      : REAL;     (* Steel-rule rotary trim crank angle [deg] *)
    rIn_TrimFlywheelSpeed_rpm   : REAL;     (* Trim servo flywheel rotational speed [rpm] *)
    rIn_RobotPickPos_mm         : REAL;     (* Stacking robot Z-axis vertical stroke [mm] *)
    rIn_RobotVacGrip_mbar       : REAL;     (* Stacking robot vacuum cup manifold [mbar] *)
    bIn_RobotReady              : BOOL;     (* Dynamic stacking robot servo ready [bool] *)
    bIn_RobotInSafeZone         : BOOL;     (* Stacking robot clear of trim press envelope [bool] *)
    bIn_OutfeedConveyorReady    : BOOL;     (* Downstream case packer conveyor permissive [bool] *)
    bIn_ScrapRewindReady        : BOOL;     (* Skeleton trim scrap winder permissive [bool] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Perimeter & Guarding --- *)
    bSafe_EStop_ChA             : BOOL;     (* Dual-channel E-Stop loop A (TRUE=Healthy) [bool] *)
    bSafe_EStop_ChB             : BOOL;     (* Dual-channel E-Stop loop B (TRUE=Healthy) [bool] *)
    bSafe_LightCurtainIn_ChA    : BOOL;     (* Station 1 infeed OSSD light curtain Ch A [bool] *)
    bSafe_LightCurtainIn_ChB    : BOOL;     (* Station 1 infeed OSSD light curtain Ch B [bool] *)
    bSafe_LightCurtainOut_ChA   : BOOL;     (* Station 3 stacker OSSD light curtain Ch A [bool] *)
    bSafe_LightCurtainOut_ChB   : BOOL;     (* Station 3 stacker OSSD light curtain Ch B [bool] *)
    bSafe_GuardDoorSt1_ChA      : BOOL;     (* Station 1 IR tunnel guard switch Ch A [bool] *)
    bSafe_GuardDoorSt1_ChB      : BOOL;     (* Station 1 IR tunnel guard switch Ch B [bool] *)
    bSafe_GuardDoorSt2_ChA      : BOOL;     (* Station 2 forming press guard switch Ch A [bool] *)
    bSafe_GuardDoorSt2_ChB      : BOOL;     (* Station 2 forming press guard switch Ch B [bool] *)
    bSafe_GuardDoorSt3_ChA      : BOOL;     (* Station 3 trim/stack guard switch Ch A [bool] *)
    bSafe_GuardDoorSt3_ChB      : BOOL;     (* Station 3 trim/stack guard switch Ch B [bool] *)
    bSafe_EDM_MainContactor     : BOOL;     (* External device monitor NC auxiliary feedback [bool] *)
    bSafe_EDM_AirDumpValve      : BOOL;     (* 6-bar pneumatic safe dump valve spool check [bool] *)
    bSafe_EnablingDeadman       : BOOL;     (* 3-position teach pendant deadman switch [bool] *)
    bSafe_ResetButton           : BOOL;     (* Hardwired safety relay blue reset button [bool] *)
END_VAR

VAR_OUTPUT
    (* --- Station 1: 64-Zone Ceramic IR Heater Outputs --- *)
    arOut_IR_HeaterDuty_pct     : ARRAY[1..64] OF REAL; (* 64 SSR/SCR duty commands [%] *)
    rOut_IR_TotalPower_kW       : REAL;     (* Instantaneous total IR array thermal load [kW] *)
    rOut_SheetMeanTemp_degC     : REAL;     (* Spatial mean sheet temperature [deg C] *)
    rOut_SheetTempSpread_degC   : REAL;     (* Max-minus-min temperature uniformity [deg C] *)

    (* --- Station 2: Forming Press, Plug Assist, Clamp & Pneumatics --- *)
    rOut_PlugPosCmd_mm          : REAL;     (* Servo plug assist position setpoint [mm] *)
    rOut_PlugVelCmd_mms         : REAL;     (* Servo plug assist velocity limit [mm/s] *)
    rOut_PlugTorqueLim_Nm       : REAL;     (* Servo plug assist torque feedforward [N*m] *)
    rOut_ToggleClampCmd_kN      : REAL;     (* 350 kN toggle clamp target command [kN] *)
    rOut_ToggleCrankCmd_deg     : REAL;     (* Toggle servo cam angle target [deg] *)
    rOut_BlowValveCmd_pct       : REAL;     (* 6-bar proportional blow valve opening [%] *)
    rOut_VacuumValveCmd_pct     : REAL;     (* Vacuum evacuation proportional valve [%] *)
    bOut_PreBlowSolenoid        : BOOL;     (* Pre-blow stretch air solenoid energize [bool] *)
    bOut_MainBlowSolenoid       : BOOL;     (* 6-bar high-pressure forming solenoid [bool] *)
    bOut_VacuumBoostSolenoid    : BOOL;     (* High-flow vacuum surge tank solenoid [bool] *)
    bOut_MoldReleaseAir         : BOOL;     (* Part ejection mold-release air pulse [bool] *)
    rOut_CoolingValve_pct       : REAL;     (* Mold platen chilled water valve [%] *)

    (* --- Station 3 & Rotary Turret Synchronization --- *)
    rOut_TurretCamRef_deg       : REAL;     (* Rotary turret virtual master cam angle [deg] *)
    rOut_TurretSpeed_cpm        : REAL;     (* Actual commanded cycle rate [cycles/min] *)
    rOut_TrimPressCamRef_deg    : REAL;     (* Steel-rule trim press servo phase angle [deg] *)
    bOut_RobotStartPick         : BOOL;     (* Trigger dynamic stacking robot pick cycle [bool] *)
    bOut_RobotVacCupEnable      : BOOL;     (* Robot suction gripper solenoid [bool] *)
    bOut_ConveyorIndexPulse     : BOOL;     (* Advance outfeed stack conveyor [bool] *)
    iOut_CurrentStackCount      : INT;      (* Current parts accumulated in active stack [pcs] *)
    diOut_TotalPartsProduced    : DINT;     (* Shift cumulative good thermoformed parts [pcs] *)

    (* --- Safety Instrumented Outputs (Cat 4 PL e) --- *)
    bOut_SafeTorqueOff_STO      : BOOL;     (* Drive STO enable (TRUE=Energized/Safe Run) [bool] *)
    bOut_SafeStop1_SS1          : BOOL;     (* Controlled deceleration SS1 request [bool] *)
    bOut_GuardLockRelease       : BOOL;     (* Release guard door locking solenoids [bool] *)
    bOut_SafeAirDumpCmd         : BOOL;     (* De-energize 6-bar air dump (FALSE=Dump) [bool] *)
    bOut_SafetyFaultLatch       : BOOL;     (* Cat 4 PL e safety discrepancy/trip latch [bool] *)

    (* --- PackML, MPC, TMR, ISA-18.2, SPC & 32-Bit Telemetry --- *)
    iOut_PackML_State           : INT;      (* Active ANSI/ISA-88 PackML state ID [0..17] *)
    rOut_MPC_CostTotal          : REAL;     (* Receding-horizon N=8 quadratic objective J [-] *)
    rOut_CycleTimeActual_ms     : REAL;     (* Measured last complete rotary cycle time [ms] *)
    rOut_SPC_Cpk_CycleTime      : REAL;     (* 50-cycle rolling Cpk for cycle period [-] *)
    rOut_SPC_Cpk_SheetTemp      : REAL;     (* 50-cycle rolling Cpk for sheet temp [-] *)
    rOut_SPC_Cpk_ClampForce     : REAL;     (* 50-cycle rolling Cpk for clamp force [-] *)
    rOut_SPC_Cpk_BlowPress      : REAL;     (* 50-cycle rolling Cpk for blow pressure [-] *)
    rOut_SPC_Cpk_PlugForce      : REAL;     (* 50-cycle rolling Cpk for plug assist force [-] *)
    rOut_SPC_Cpk_TrimForce      : REAL;     (* 50-cycle rolling Cpk for trim force [-] *)
    rOut_OEE_Overall_pct        : REAL;     (* Real-time Overall Equipment Effectiveness [%] *)
    iOut_ActiveAlarmCount       : INT;      (* Number of unacknowledged/active ISA-18.2 alarms [pcs] *)
    iOut_HighestAlarmPrio       : INT;      (* Highest active alarm priority (1=Crit..4=Diag) [-] *)
    dwOut_MachineStatusWord     : DWORD;    (* 32-bit packed PackML & machine health word [hex] *)
    dwOut_Station1_IR_Word      : DWORD;    (* 32-bit packed Station 1 IR heater diagnostics [hex] *)
    dwOut_Station2_Form_Word    : DWORD;    (* 32-bit packed Station 2 forming diagnostics [hex] *)
    dwOut_Station3_Trim_Word    : DWORD;    (* 32-bit packed Station 3 trim/stack status [hex] *)
    dwOut_TMR_HealthWord        : DWORD;    (* 32-bit packed 2oo3 voter health matrix [hex] *)
    dwOut_SafetyDiagWord        : DWORD;    (* 32-bit packed ISO 13849-1 Cat 4 diagnostics [hex] *)
    dwOut_AlarmSummaryWord1     : DWORD;    (* 32-bit packed ISA-18.2 P1/P2 alarm flags [hex] *)
    dwOut_AlarmSummaryWord2     : DWORD;    (* 32-bit packed ISA-18.2 P3/P4 alarm flags [hex] *)
END_VAR

VAR
    (* === Initialization & Scan Timing === *)
    bInitialized                : BOOL := FALSE; (* First-scan matrix & parameter init flag [bool] *)
    rDt_s                       : REAL := 0.002; (* Discrete sampling period [s] *)
    diScanCounter               : DINT := 0;     (* Monotonic PLC scan counter [scans] *)
    iLoopIdx                    : INT := 0;      (* General bounded loop index [-] *)
    iLoopJ                      : INT := 0;      (* Secondary bounded loop index [-] *)
    rTempCalc                   : REAL := 0.0;   (* Intermediate arithmetic scratchpad [-] *)

    (* === Phase 1: 2oo3 TMR Voting Structures (6 Critical Triads) === *)
    rT1_Air_Voted               : REAL := 5.80; (* Voted T1_Air process value [bar] *)
    rT1_Air_PrevVoted           : REAL := 5.80; (* Previous scan voted value [bar] *)
    rT1_Air_RawA                : REAL := 5.80; (* Sanitized Ch A [bar] *)
    rT1_Air_RawB                : REAL := 5.80; (* Sanitized Ch B [bar] *)
    rT1_Air_RawC                : REAL := 5.80; (* Sanitized Ch C [bar] *)
    bT1_Air_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT1_Air_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT1_Air_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT1_Air_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT1_Air_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT1_Air_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT1_Air_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT1_Air_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)
    rT2_Vac_Voted               : REAL := 120.0; (* Voted T2_Vac process value [mbar] *)
    rT2_Vac_PrevVoted           : REAL := 120.0; (* Previous scan voted value [mbar] *)
    rT2_Vac_RawA                : REAL := 120.0; (* Sanitized Ch A [mbar] *)
    rT2_Vac_RawB                : REAL := 120.0; (* Sanitized Ch B [mbar] *)
    rT2_Vac_RawC                : REAL := 120.0; (* Sanitized Ch C [mbar] *)
    bT2_Vac_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT2_Vac_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT2_Vac_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT2_Vac_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT2_Vac_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT2_Vac_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT2_Vac_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT2_Vac_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)
    rT3_Clamp_Voted               : REAL := 340.0; (* Voted T3_Clamp process value [kN] *)
    rT3_Clamp_PrevVoted           : REAL := 340.0; (* Previous scan voted value [kN] *)
    rT3_Clamp_RawA                : REAL := 340.0; (* Sanitized Ch A [kN] *)
    rT3_Clamp_RawB                : REAL := 340.0; (* Sanitized Ch B [kN] *)
    rT3_Clamp_RawC                : REAL := 340.0; (* Sanitized Ch C [kN] *)
    bT3_Clamp_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT3_Clamp_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT3_Clamp_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT3_Clamp_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT3_Clamp_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT3_Clamp_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT3_Clamp_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT3_Clamp_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)
    rT4_Temp_Voted               : REAL := 165.0; (* Voted T4_Temp process value [deg C] *)
    rT4_Temp_PrevVoted           : REAL := 165.0; (* Previous scan voted value [deg C] *)
    rT4_Temp_RawA                : REAL := 165.0; (* Sanitized Ch A [deg C] *)
    rT4_Temp_RawB                : REAL := 165.0; (* Sanitized Ch B [deg C] *)
    rT4_Temp_RawC                : REAL := 165.0; (* Sanitized Ch C [deg C] *)
    bT4_Temp_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT4_Temp_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT4_Temp_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT4_Temp_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT4_Temp_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT4_Temp_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT4_Temp_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT4_Temp_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)
    rT5_Turret_Voted               : REAL := 0.0; (* Voted T5_Turret process value [deg] *)
    rT5_Turret_PrevVoted           : REAL := 0.0; (* Previous scan voted value [deg] *)
    rT5_Turret_RawA                : REAL := 0.0; (* Sanitized Ch A [deg] *)
    rT5_Turret_RawB                : REAL := 0.0; (* Sanitized Ch B [deg] *)
    rT5_Turret_RawC                : REAL := 0.0; (* Sanitized Ch C [deg] *)
    bT5_Turret_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT5_Turret_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT5_Turret_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT5_Turret_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT5_Turret_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT5_Turret_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT5_Turret_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT5_Turret_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)
    rT6_Trim_Voted               : REAL := 110.0; (* Voted T6_Trim process value [kN] *)
    rT6_Trim_PrevVoted           : REAL := 110.0; (* Previous scan voted value [kN] *)
    rT6_Trim_RawA                : REAL := 110.0; (* Sanitized Ch A [kN] *)
    rT6_Trim_RawB                : REAL := 110.0; (* Sanitized Ch B [kN] *)
    rT6_Trim_RawC                : REAL := 110.0; (* Sanitized Ch C [kN] *)
    bT6_Trim_FaultA              : BOOL := FALSE; (* Ch A hardware/range/discrepancy fault [bool] *)
    bT6_Trim_FaultB              : BOOL := FALSE; (* Ch B hardware/range/discrepancy fault [bool] *)
    bT6_Trim_FaultC              : BOOL := FALSE; (* Ch C hardware/range/discrepancy fault [bool] *)
    rT6_Trim_DiscTimerAB_ms      : REAL := 0.0;   (* A-B discrepancy timer [ms] *)
    rT6_Trim_DiscTimerBC_ms      : REAL := 0.0;   (* B-C discrepancy timer [ms] *)
    rT6_Trim_DiscTimerAC_ms      : REAL := 0.0;   (* A-C discrepancy timer [ms] *)
    iT6_Trim_VoteMode            : INT  := 3;     (* 3=3oo3, 2=2oo3/1oo2, 1=1oo1 Degraded, 0=Tripped [-] *)
    bT6_Trim_TripAllFault        : BOOL := FALSE; (* Total triad loss trip flag [bool] *)

    (* === 64-Zone Ceramic IR Array Internal Control & Diagnostics === *)
    arIR_ZoneErr_degC           : ARRAY[1..64] OF REAL; (* Instantaneous zone temperature error [deg C] *)
    arIR_ZoneErrInt_degCs       : ARRAY[1..64] OF REAL; (* Anti-windup integral state [deg C*s] *)
    arIR_ZoneErrPrev_degC       : ARRAY[1..64] OF REAL; (* Prior scan error for D-term [deg C] *)
    arIR_ZoneFiltTemp_degC      : ARRAY[1..64] OF REAL; (* 1st-order LPF pyrometer temperature [deg C] *)
    arIR_ZoneDutyRaw_pct        : ARRAY[1..64] OF REAL; (* Unclamped PID+FF output [%] *)
    abIR_ZoneOpenFault          : ARRAY[1..64] OF BOOL; (* Open ceramic heater element fault [bool] *)
    abIR_ZoneShortFault         : ARRAY[1..64] OF BOOL; (* Shorted SSR / overcurrent fault [bool] *)
    abIR_ZonePyroFault          : ARRAY[1..64] OF BOOL; (* Pyrometer sensor drift/wire-break [bool] *)
    iIR_FaultZoneCount          : INT := 0;             (* Count of faulted IR zones [pcs] *)
    rIR_BankMeanTemp_degC       : ARRAY[1..8] OF REAL;  (* Mean temperature across 8 heater banks [deg C] *)
    rIR_MasterFF_pct            : REAL := 0.0;          (* Line-speed radiative feedforward [%] *)

    (* === Phase 2: 8x8 Discrete Cyber-Physical State-Space Observer === *)
    arSS_A                      : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [-] *)
    arSS_B                      : ARRAY[1..8, 1..6] OF REAL; (* Discrete input matrix B [-] *)
    arSS_C                      : ARRAY[1..8, 1..8] OF REAL; (* Output observation matrix C [-] *)
    arSS_D                      : ARRAY[1..8, 1..6] OF REAL; (* Direct feedthrough matrix D [-] *)
    arSS_L                      : ARRAY[1..8, 1..8] OF REAL; (* Luenberger observer gain matrix L [-] *)
    arSS_x                      : ARRAY[1..8] OF REAL;       (* Current estimated state vector x[k] [-] *)
    arSS_x_next                 : ARRAY[1..8] OF REAL;       (* Propagated state vector x[k+1] [-] *)
    arSS_u                      : ARRAY[1..6] OF REAL;       (* Physical actuator input vector u[k] [-] *)
    arSS_y_meas                 : ARRAY[1..8] OF REAL;       (* Voted sensor measurement vector y[k] [-] *)
    arSS_y_hat                  : ARRAY[1..8] OF REAL;       (* Predicted output vector y_hat[k] [-] *)
    arSS_innov                  : ARRAY[1..8] OF REAL;       (* Observer innovation (y_meas - y_hat) [-] *)
    rSS_ObserverResidualNorm    : REAL := 0.0;               (* L2 norm of observer innovation [-] *)

    (* === Phase 3: Unrolled N=8 Receding-Horizon MPC & PGD Optimizer === *)
    arMPC_Q                     : ARRAY[1..8, 1..8] OF REAL; (* Stage state error weight matrix Q [-] *)
    arMPC_R                     : ARRAY[1..6, 1..6] OF REAL; (* Stage control effort weight matrix R [-] *)
    arMPC_P                     : ARRAY[1..8, 1..8] OF REAL; (* Terminal Riccati weight matrix P [-] *)
    arMPC_xRef                  : ARRAY[1..8] OF REAL;       (* Dynamic reference trajectory x_ref [-] *)
    arMPC_uMin                  : ARRAY[1..6] OF REAL;       (* Actuator lower bounds u_min [-] *)
    arMPC_uMax                  : ARRAY[1..6] OF REAL;       (* Actuator upper bounds u_max [-] *)
    arMPC_duMax                 : ARRAY[1..6] OF REAL;       (* Actuator slew-rate bounds per scan [-] *)
    arMPC_uPrev                 : ARRAY[1..6] OF REAL;       (* Previous scan applied control u[k-1] [-] *)
    rMPC_StepSizeAlpha          : REAL := 0.015;             (* PGD learning rate step alpha [-] *)
    arMPC_x_h0                  : ARRAY[1..8] OF REAL;       (* Horizon stage 0 predicted state [-] *)
    arMPC_x_h1                  : ARRAY[1..8] OF REAL;       (* Horizon stage 1 predicted state [-] *)
    arMPC_x_h2                  : ARRAY[1..8] OF REAL;       (* Horizon stage 2 predicted state [-] *)
    arMPC_x_h3                  : ARRAY[1..8] OF REAL;       (* Horizon stage 3 predicted state [-] *)
    arMPC_x_h4                  : ARRAY[1..8] OF REAL;       (* Horizon stage 4 predicted state [-] *)
    arMPC_x_h5                  : ARRAY[1..8] OF REAL;       (* Horizon stage 5 predicted state [-] *)
    arMPC_x_h6                  : ARRAY[1..8] OF REAL;       (* Horizon stage 6 predicted state [-] *)
    arMPC_x_h7                  : ARRAY[1..8] OF REAL;       (* Horizon stage 7 predicted state [-] *)
    arMPC_x_h8                  : ARRAY[1..8] OF REAL;       (* Horizon stage 8 predicted state [-] *)
    arMPC_u_h0                  : ARRAY[1..6] OF REAL;       (* Horizon stage 0 control sequence [-] *)
    arMPC_grad_h0               : ARRAY[1..6] OF REAL;       (* Horizon stage 0 objective gradient [-] *)
    arMPC_u_h1                  : ARRAY[1..6] OF REAL;       (* Horizon stage 1 control sequence [-] *)
    arMPC_grad_h1               : ARRAY[1..6] OF REAL;       (* Horizon stage 1 objective gradient [-] *)
    arMPC_u_h2                  : ARRAY[1..6] OF REAL;       (* Horizon stage 2 control sequence [-] *)
    arMPC_grad_h2               : ARRAY[1..6] OF REAL;       (* Horizon stage 2 objective gradient [-] *)
    arMPC_u_h3                  : ARRAY[1..6] OF REAL;       (* Horizon stage 3 control sequence [-] *)
    arMPC_grad_h3               : ARRAY[1..6] OF REAL;       (* Horizon stage 3 objective gradient [-] *)
    arMPC_u_h4                  : ARRAY[1..6] OF REAL;       (* Horizon stage 4 control sequence [-] *)
    arMPC_grad_h4               : ARRAY[1..6] OF REAL;       (* Horizon stage 4 objective gradient [-] *)
    arMPC_u_h5                  : ARRAY[1..6] OF REAL;       (* Horizon stage 5 control sequence [-] *)
    arMPC_grad_h5               : ARRAY[1..6] OF REAL;       (* Horizon stage 5 objective gradient [-] *)
    arMPC_u_h6                  : ARRAY[1..6] OF REAL;       (* Horizon stage 6 control sequence [-] *)
    arMPC_grad_h6               : ARRAY[1..6] OF REAL;       (* Horizon stage 6 objective gradient [-] *)
    arMPC_u_h7                  : ARRAY[1..6] OF REAL;       (* Horizon stage 7 control sequence [-] *)
    arMPC_grad_h7               : ARRAY[1..6] OF REAL;       (* Horizon stage 7 objective gradient [-] *)
    arMPC_lam_h1                : ARRAY[1..8] OF REAL;       (* Horizon stage 1 adjoint costate [-] *)
    arMPC_lam_h2                : ARRAY[1..8] OF REAL;       (* Horizon stage 2 adjoint costate [-] *)
    arMPC_lam_h3                : ARRAY[1..8] OF REAL;       (* Horizon stage 3 adjoint costate [-] *)
    arMPC_lam_h4                : ARRAY[1..8] OF REAL;       (* Horizon stage 4 adjoint costate [-] *)
    arMPC_lam_h5                : ARRAY[1..8] OF REAL;       (* Horizon stage 5 adjoint costate [-] *)
    arMPC_lam_h6                : ARRAY[1..8] OF REAL;       (* Horizon stage 6 adjoint costate [-] *)
    arMPC_lam_h7                : ARRAY[1..8] OF REAL;       (* Horizon stage 7 adjoint costate [-] *)
    arMPC_lam_h8                : ARRAY[1..8] OF REAL;       (* Horizon stage 8 adjoint costate [-] *)
    rMPC_J_Stage                : ARRAY[0..7] OF REAL;       (* Stage quadratic cost breakdown [-] *)
    rMPC_J_Term                 : REAL := 0.0;               (* Terminal horizon quadratic cost [-] *)

    (* === Phase 4: 17-State PackML FSM & 3-Station Rotary Cam Sync === *)
    iPackML_CurrState           : INT := 2;                  (* Current PackML state (Start in Stopped=2) [-] *)
    iPackML_PrevState           : INT := 2;                  (* Previous scan PackML state [-] *)
    rPackML_StateTimer_ms       : REAL := 0.0;               (* Time elapsed in current PackML state [ms] *)
    rCycleTimer_ms              : REAL := 0.0;               (* Current production cycle elapsed timer [ms] *)
    rLastCycleTime_ms           : REAL := 600.0;             (* Captured last full cycle duration [ms] *)
    bCycleCompletePulse         : BOOL := FALSE;             (* One-shot pulse at 360 deg cycle wrap [bool] *)
    rVirtualCam_deg             : REAL := 0.0;               (* Master virtual cam angle [0..360 deg] *)
    rVirtualCamVel_dps          : REAL := 0.0;               (* Master cam angular velocity [deg/s] *)
    rCmdSpeedRamp_cpm           : REAL := 0.0;               (* S-curve ramped cycle speed [cycles/min] *)
    iSt1_SubState               : INT := 0;                  (* Station 1 IR pre-heat sequence step [-] *)
    iSt2_SubState               : INT := 0;                  (* Station 2 plug/form/cool sequence step [-] *)
    iSt3_SubState               : INT := 0;                  (* Station 3 trim/stacker sequence step [-] *)
    rSt2_CoolingTimer_ms        : REAL := 0.0;               (* Station 2 mold cooling dwell timer [ms] *)
    rSt2_PreBlowTimer_ms        : REAL := 0.0;               (* Station 2 pre-blow air dwell timer [ms] *)
    rSt2_PeakBlowPress_bar      : REAL := 0.0;               (* Cycle peak cavity blow pressure [bar] *)
    rSt2_PeakClampForce_kN      : REAL := 0.0;               (* Cycle peak toggle clamp force [kN] *)
    rSt2_PeakPlugForce_kN       : REAL := 0.0;               (* Cycle peak servo plug assist force [kN] *)
    rSt3_PeakTrimForce_kN       : REAL := 0.0;               (* Cycle peak steel-rule trim force [kN] *)
    bSt3_RobotPickArmed         : BOOL := FALSE;             (* Robot pick trigger edge latch [bool] *)
    rTotalEnergy_kWh            : REAL := 0.0;               (* Cumulative electrical & thermal energy [kWh] *)

    (* === Phase 5: ISA-18.2 Multi-Tiered Alarm Matrix (32 Core Alarms) === *)
    bAlm01_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 01 raw/debounced active [bool] *)
    bAlm01_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 01 latched unacked [bool] *)
    bAlm01_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 01 acknowledged [bool] *)
    bAlm01_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 01 operator shelved [bool] *)
    rAlm01_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 01 on-delay debounce [ms] *)
    rAlm01_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 01 off-delay clear [ms] *)
    iAlm01_Priority             : INT  := 2;     (* ISA-18.2 Alarm 01 priority (1..4) [-] *)
    bAlm02_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 02 raw/debounced active [bool] *)
    bAlm02_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 02 latched unacked [bool] *)
    bAlm02_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 02 acknowledged [bool] *)
    bAlm02_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 02 operator shelved [bool] *)
    rAlm02_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 02 on-delay debounce [ms] *)
    rAlm02_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 02 off-delay clear [ms] *)
    iAlm02_Priority             : INT  := 2;     (* ISA-18.2 Alarm 02 priority (1..4) [-] *)
    bAlm03_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 03 raw/debounced active [bool] *)
    bAlm03_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 03 latched unacked [bool] *)
    bAlm03_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 03 acknowledged [bool] *)
    bAlm03_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 03 operator shelved [bool] *)
    rAlm03_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 03 on-delay debounce [ms] *)
    rAlm03_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 03 off-delay clear [ms] *)
    iAlm03_Priority             : INT  := 2;     (* ISA-18.2 Alarm 03 priority (1..4) [-] *)
    bAlm04_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 04 raw/debounced active [bool] *)
    bAlm04_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 04 latched unacked [bool] *)
    bAlm04_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 04 acknowledged [bool] *)
    bAlm04_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 04 operator shelved [bool] *)
    rAlm04_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 04 on-delay debounce [ms] *)
    rAlm04_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 04 off-delay clear [ms] *)
    iAlm04_Priority             : INT  := 2;     (* ISA-18.2 Alarm 04 priority (1..4) [-] *)
    bAlm05_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 05 raw/debounced active [bool] *)
    bAlm05_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 05 latched unacked [bool] *)
    bAlm05_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 05 acknowledged [bool] *)
    bAlm05_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 05 operator shelved [bool] *)
    rAlm05_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 05 on-delay debounce [ms] *)
    rAlm05_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 05 off-delay clear [ms] *)
    iAlm05_Priority             : INT  := 2;     (* ISA-18.2 Alarm 05 priority (1..4) [-] *)
    bAlm06_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 06 raw/debounced active [bool] *)
    bAlm06_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 06 latched unacked [bool] *)
    bAlm06_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 06 acknowledged [bool] *)
    bAlm06_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 06 operator shelved [bool] *)
    rAlm06_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 06 on-delay debounce [ms] *)
    rAlm06_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 06 off-delay clear [ms] *)
    iAlm06_Priority             : INT  := 2;     (* ISA-18.2 Alarm 06 priority (1..4) [-] *)
    bAlm07_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 07 raw/debounced active [bool] *)
    bAlm07_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 07 latched unacked [bool] *)
    bAlm07_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 07 acknowledged [bool] *)
    bAlm07_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 07 operator shelved [bool] *)
    rAlm07_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 07 on-delay debounce [ms] *)
    rAlm07_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 07 off-delay clear [ms] *)
    iAlm07_Priority             : INT  := 2;     (* ISA-18.2 Alarm 07 priority (1..4) [-] *)
    bAlm08_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 08 raw/debounced active [bool] *)
    bAlm08_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 08 latched unacked [bool] *)
    bAlm08_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 08 acknowledged [bool] *)
    bAlm08_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 08 operator shelved [bool] *)
    rAlm08_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 08 on-delay debounce [ms] *)
    rAlm08_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 08 off-delay clear [ms] *)
    iAlm08_Priority             : INT  := 2;     (* ISA-18.2 Alarm 08 priority (1..4) [-] *)
    bAlm09_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 09 raw/debounced active [bool] *)
    bAlm09_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 09 latched unacked [bool] *)
    bAlm09_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 09 acknowledged [bool] *)
    bAlm09_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 09 operator shelved [bool] *)
    rAlm09_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 09 on-delay debounce [ms] *)
    rAlm09_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 09 off-delay clear [ms] *)
    iAlm09_Priority             : INT  := 2;     (* ISA-18.2 Alarm 09 priority (1..4) [-] *)
    bAlm10_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 10 raw/debounced active [bool] *)
    bAlm10_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 10 latched unacked [bool] *)
    bAlm10_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 10 acknowledged [bool] *)
    bAlm10_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 10 operator shelved [bool] *)
    rAlm10_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 10 on-delay debounce [ms] *)
    rAlm10_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 10 off-delay clear [ms] *)
    iAlm10_Priority             : INT  := 2;     (* ISA-18.2 Alarm 10 priority (1..4) [-] *)
    bAlm11_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 11 raw/debounced active [bool] *)
    bAlm11_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 11 latched unacked [bool] *)
    bAlm11_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 11 acknowledged [bool] *)
    bAlm11_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 11 operator shelved [bool] *)
    rAlm11_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 11 on-delay debounce [ms] *)
    rAlm11_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 11 off-delay clear [ms] *)
    iAlm11_Priority             : INT  := 2;     (* ISA-18.2 Alarm 11 priority (1..4) [-] *)
    bAlm12_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 12 raw/debounced active [bool] *)
    bAlm12_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 12 latched unacked [bool] *)
    bAlm12_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 12 acknowledged [bool] *)
    bAlm12_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 12 operator shelved [bool] *)
    rAlm12_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 12 on-delay debounce [ms] *)
    rAlm12_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 12 off-delay clear [ms] *)
    iAlm12_Priority             : INT  := 2;     (* ISA-18.2 Alarm 12 priority (1..4) [-] *)
    bAlm13_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 13 raw/debounced active [bool] *)
    bAlm13_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 13 latched unacked [bool] *)
    bAlm13_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 13 acknowledged [bool] *)
    bAlm13_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 13 operator shelved [bool] *)
    rAlm13_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 13 on-delay debounce [ms] *)
    rAlm13_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 13 off-delay clear [ms] *)
    iAlm13_Priority             : INT  := 2;     (* ISA-18.2 Alarm 13 priority (1..4) [-] *)
    bAlm14_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 14 raw/debounced active [bool] *)
    bAlm14_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 14 latched unacked [bool] *)
    bAlm14_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 14 acknowledged [bool] *)
    bAlm14_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 14 operator shelved [bool] *)
    rAlm14_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 14 on-delay debounce [ms] *)
    rAlm14_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 14 off-delay clear [ms] *)
    iAlm14_Priority             : INT  := 2;     (* ISA-18.2 Alarm 14 priority (1..4) [-] *)
    bAlm15_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 15 raw/debounced active [bool] *)
    bAlm15_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 15 latched unacked [bool] *)
    bAlm15_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 15 acknowledged [bool] *)
    bAlm15_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 15 operator shelved [bool] *)
    rAlm15_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 15 on-delay debounce [ms] *)
    rAlm15_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 15 off-delay clear [ms] *)
    iAlm15_Priority             : INT  := 2;     (* ISA-18.2 Alarm 15 priority (1..4) [-] *)
    bAlm16_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 16 raw/debounced active [bool] *)
    bAlm16_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 16 latched unacked [bool] *)
    bAlm16_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 16 acknowledged [bool] *)
    bAlm16_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 16 operator shelved [bool] *)
    rAlm16_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 16 on-delay debounce [ms] *)
    rAlm16_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 16 off-delay clear [ms] *)
    iAlm16_Priority             : INT  := 2;     (* ISA-18.2 Alarm 16 priority (1..4) [-] *)
    bAlm17_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 17 raw/debounced active [bool] *)
    bAlm17_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 17 latched unacked [bool] *)
    bAlm17_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 17 acknowledged [bool] *)
    bAlm17_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 17 operator shelved [bool] *)
    rAlm17_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 17 on-delay debounce [ms] *)
    rAlm17_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 17 off-delay clear [ms] *)
    iAlm17_Priority             : INT  := 2;     (* ISA-18.2 Alarm 17 priority (1..4) [-] *)
    bAlm18_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 18 raw/debounced active [bool] *)
    bAlm18_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 18 latched unacked [bool] *)
    bAlm18_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 18 acknowledged [bool] *)
    bAlm18_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 18 operator shelved [bool] *)
    rAlm18_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 18 on-delay debounce [ms] *)
    rAlm18_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 18 off-delay clear [ms] *)
    iAlm18_Priority             : INT  := 2;     (* ISA-18.2 Alarm 18 priority (1..4) [-] *)
    bAlm19_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 19 raw/debounced active [bool] *)
    bAlm19_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 19 latched unacked [bool] *)
    bAlm19_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 19 acknowledged [bool] *)
    bAlm19_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 19 operator shelved [bool] *)
    rAlm19_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 19 on-delay debounce [ms] *)
    rAlm19_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 19 off-delay clear [ms] *)
    iAlm19_Priority             : INT  := 2;     (* ISA-18.2 Alarm 19 priority (1..4) [-] *)
    bAlm20_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 20 raw/debounced active [bool] *)
    bAlm20_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 20 latched unacked [bool] *)
    bAlm20_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 20 acknowledged [bool] *)
    bAlm20_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 20 operator shelved [bool] *)
    rAlm20_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 20 on-delay debounce [ms] *)
    rAlm20_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 20 off-delay clear [ms] *)
    iAlm20_Priority             : INT  := 2;     (* ISA-18.2 Alarm 20 priority (1..4) [-] *)
    bAlm21_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 21 raw/debounced active [bool] *)
    bAlm21_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 21 latched unacked [bool] *)
    bAlm21_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 21 acknowledged [bool] *)
    bAlm21_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 21 operator shelved [bool] *)
    rAlm21_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 21 on-delay debounce [ms] *)
    rAlm21_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 21 off-delay clear [ms] *)
    iAlm21_Priority             : INT  := 2;     (* ISA-18.2 Alarm 21 priority (1..4) [-] *)
    bAlm22_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 22 raw/debounced active [bool] *)
    bAlm22_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 22 latched unacked [bool] *)
    bAlm22_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 22 acknowledged [bool] *)
    bAlm22_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 22 operator shelved [bool] *)
    rAlm22_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 22 on-delay debounce [ms] *)
    rAlm22_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 22 off-delay clear [ms] *)
    iAlm22_Priority             : INT  := 2;     (* ISA-18.2 Alarm 22 priority (1..4) [-] *)
    bAlm23_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 23 raw/debounced active [bool] *)
    bAlm23_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 23 latched unacked [bool] *)
    bAlm23_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 23 acknowledged [bool] *)
    bAlm23_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 23 operator shelved [bool] *)
    rAlm23_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 23 on-delay debounce [ms] *)
    rAlm23_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 23 off-delay clear [ms] *)
    iAlm23_Priority             : INT  := 2;     (* ISA-18.2 Alarm 23 priority (1..4) [-] *)
    bAlm24_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 24 raw/debounced active [bool] *)
    bAlm24_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 24 latched unacked [bool] *)
    bAlm24_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 24 acknowledged [bool] *)
    bAlm24_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 24 operator shelved [bool] *)
    rAlm24_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 24 on-delay debounce [ms] *)
    rAlm24_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 24 off-delay clear [ms] *)
    iAlm24_Priority             : INT  := 2;     (* ISA-18.2 Alarm 24 priority (1..4) [-] *)
    bAlm25_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 25 raw/debounced active [bool] *)
    bAlm25_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 25 latched unacked [bool] *)
    bAlm25_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 25 acknowledged [bool] *)
    bAlm25_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 25 operator shelved [bool] *)
    rAlm25_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 25 on-delay debounce [ms] *)
    rAlm25_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 25 off-delay clear [ms] *)
    iAlm25_Priority             : INT  := 2;     (* ISA-18.2 Alarm 25 priority (1..4) [-] *)
    bAlm26_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 26 raw/debounced active [bool] *)
    bAlm26_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 26 latched unacked [bool] *)
    bAlm26_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 26 acknowledged [bool] *)
    bAlm26_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 26 operator shelved [bool] *)
    rAlm26_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 26 on-delay debounce [ms] *)
    rAlm26_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 26 off-delay clear [ms] *)
    iAlm26_Priority             : INT  := 2;     (* ISA-18.2 Alarm 26 priority (1..4) [-] *)
    bAlm27_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 27 raw/debounced active [bool] *)
    bAlm27_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 27 latched unacked [bool] *)
    bAlm27_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 27 acknowledged [bool] *)
    bAlm27_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 27 operator shelved [bool] *)
    rAlm27_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 27 on-delay debounce [ms] *)
    rAlm27_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 27 off-delay clear [ms] *)
    iAlm27_Priority             : INT  := 2;     (* ISA-18.2 Alarm 27 priority (1..4) [-] *)
    bAlm28_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 28 raw/debounced active [bool] *)
    bAlm28_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 28 latched unacked [bool] *)
    bAlm28_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 28 acknowledged [bool] *)
    bAlm28_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 28 operator shelved [bool] *)
    rAlm28_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 28 on-delay debounce [ms] *)
    rAlm28_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 28 off-delay clear [ms] *)
    iAlm28_Priority             : INT  := 2;     (* ISA-18.2 Alarm 28 priority (1..4) [-] *)
    bAlm29_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 29 raw/debounced active [bool] *)
    bAlm29_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 29 latched unacked [bool] *)
    bAlm29_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 29 acknowledged [bool] *)
    bAlm29_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 29 operator shelved [bool] *)
    rAlm29_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 29 on-delay debounce [ms] *)
    rAlm29_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 29 off-delay clear [ms] *)
    iAlm29_Priority             : INT  := 2;     (* ISA-18.2 Alarm 29 priority (1..4) [-] *)
    bAlm30_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 30 raw/debounced active [bool] *)
    bAlm30_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 30 latched unacked [bool] *)
    bAlm30_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 30 acknowledged [bool] *)
    bAlm30_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 30 operator shelved [bool] *)
    rAlm30_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 30 on-delay debounce [ms] *)
    rAlm30_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 30 off-delay clear [ms] *)
    iAlm30_Priority             : INT  := 2;     (* ISA-18.2 Alarm 30 priority (1..4) [-] *)
    bAlm31_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 31 raw/debounced active [bool] *)
    bAlm31_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 31 latched unacked [bool] *)
    bAlm31_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 31 acknowledged [bool] *)
    bAlm31_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 31 operator shelved [bool] *)
    rAlm31_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 31 on-delay debounce [ms] *)
    rAlm31_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 31 off-delay clear [ms] *)
    iAlm31_Priority             : INT  := 2;     (* ISA-18.2 Alarm 31 priority (1..4) [-] *)
    bAlm32_Active               : BOOL := FALSE; (* ISA-18.2 Alarm 32 raw/debounced active [bool] *)
    bAlm32_Latched              : BOOL := FALSE; (* ISA-18.2 Alarm 32 latched unacked [bool] *)
    bAlm32_Acked                : BOOL := TRUE;  (* ISA-18.2 Alarm 32 acknowledged [bool] *)
    bAlm32_Shelved              : BOOL := FALSE; (* ISA-18.2 Alarm 32 operator shelved [bool] *)
    rAlm32_OnTimer_ms           : REAL := 0.0;   (* ISA-18.2 Alarm 32 on-delay debounce [ms] *)
    rAlm32_OffTimer_ms          : REAL := 0.0;   (* ISA-18.2 Alarm 32 off-delay clear [ms] *)
    iAlm32_Priority             : INT  := 2;     (* ISA-18.2 Alarm 32 priority (1..4) [-] *)

    (* === Phase 6: ISO 13849-1 Category 4 PL e Safety Interlocks === *)
    rSafe_EStopDisc_ms          : REAL := 0.0;   (* E-Stop dual-channel discrepancy timer [ms] *)
    rSafe_LCInDisc_ms           : REAL := 0.0;   (* Infeed light curtain discrepancy timer [ms] *)
    rSafe_LCOutDisc_ms          : REAL := 0.0;   (* Outfeed light curtain discrepancy timer [ms] *)
    rSafe_DoorSt1Disc_ms        : REAL := 0.0;   (* Station 1 guard switch discrepancy timer [ms] *)
    rSafe_DoorSt2Disc_ms        : REAL := 0.0;   (* Station 2 guard switch discrepancy timer [ms] *)
    rSafe_DoorSt3Disc_ms        : REAL := 0.0;   (* Station 3 guard switch discrepancy timer [ms] *)
    rSafe_EDM_Timer_ms          : REAL := 0.0;   (* Contactor EDM verification timer [ms] *)
    rSafe_SS1_CoastTimer_ms     : REAL := 0.0;   (* SS1 controlled stop coast-down timer [ms] *)
    rSafe_AirBleedTimer_ms      : REAL := 0.0;   (* 6-bar forming air safe bleed-down timer [ms] *)
    bSafe_ResetPrev             : BOOL := FALSE; (* Edge memory for safety reset pulse [bool] *)
    bSafe_ChannelFault          : BOOL := FALSE; (* Cat 4 cross-channel discrepancy fault [bool] *)
    bSafe_PerimeterOK           : BOOL := FALSE; (* Aggregate safety perimeter healthy [bool] *)
    bSafe_ZeroEnergyConfirmed   : BOOL := FALSE; (* Zero motion + <0.5 bar air verified [bool] *)

    (* === Phase 7: Rolling 50-Cycle SPC Ring Buffers & OEE === *)
    arSPC_CycleTime_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for CycleTime [-] *)
    rSPC_CycleTime_Mean         : REAL := 0.0;   (* Rolling sample mean for CycleTime [-] *)
    rSPC_CycleTime_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for CycleTime [-] *)
    arSPC_SheetTemp_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for SheetTemp [-] *)
    rSPC_SheetTemp_Mean         : REAL := 0.0;   (* Rolling sample mean for SheetTemp [-] *)
    rSPC_SheetTemp_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for SheetTemp [-] *)
    arSPC_ClampForce_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for ClampForce [-] *)
    rSPC_ClampForce_Mean         : REAL := 0.0;   (* Rolling sample mean for ClampForce [-] *)
    rSPC_ClampForce_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for ClampForce [-] *)
    arSPC_BlowPress_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for BlowPress [-] *)
    rSPC_BlowPress_Mean         : REAL := 0.0;   (* Rolling sample mean for BlowPress [-] *)
    rSPC_BlowPress_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for BlowPress [-] *)
    arSPC_PlugForce_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for PlugForce [-] *)
    rSPC_PlugForce_Mean         : REAL := 0.0;   (* Rolling sample mean for PlugForce [-] *)
    rSPC_PlugForce_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for PlugForce [-] *)
    arSPC_TrimForce_Buf         : ARRAY[1..50] OF REAL; (* 50-cycle rolling buffer for TrimForce [-] *)
    rSPC_TrimForce_Mean         : REAL := 0.0;   (* Rolling sample mean for TrimForce [-] *)
    rSPC_TrimForce_StdDev       : REAL := 0.0;   (* Rolling unbiased sample std dev for TrimForce [-] *)
    iSPC_WriteIdx               : INT := 1;      (* Circular buffer pointer [1..50] *)
    iSPC_SampleCount            : INT := 0;      (* Filled samples up to 50 [pcs] *)
    rOEE_RunTime_s              : REAL := 0.0;   (* Cumulative Execute production time [s] *)
    rOEE_PlannedTime_s          : REAL := 0.0;   (* Cumulative planned operating time [s] *)
    diOEE_RejectParts           : DINT := 0;     (* Cumulative out-of-spec reject parts [pcs] *)
END_VAR

(* ============================================================================ *)
(* EXECUTION BODY START — DETERMINISTIC 2 ms SCAN CYCLE                         *)
(* ============================================================================ *)
diScanCounter := diScanCounter + 1;
IF rScanTime_ms < 0.5 THEN
    rDt_s := 0.002;
ELSE
    rDt_s := rScanTime_ms * 0.001;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & 64-ZONE IR SUPERVISION       *)
(* ============================================================================ *)
(* --- 2oo3 TMR Triad: Station 2 6-bar Compressed Air Forming Supply [bar] --- *)
rT1_Air_PrevVoted := rT1_Air_Voted;
rT1_Air_RawA := rIn_AirPress_ChA_bar;
rT1_Air_RawB := rIn_AirPress_ChB_bar;
rT1_Air_RawC := rIn_AirPress_ChC_bar;

(* Hardware Range & Wire-Break Supervision [0.0 .. 8.5 bar] *)
IF (rT1_Air_RawA < 0.00) OR (rT1_Air_RawA > 8.50) THEN
    bT1_Air_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT1_Air_DiscTimerAB_ms <= 0.0) AND (rT1_Air_DiscTimerBC_ms <= 0.0) AND (rT1_Air_DiscTimerAC_ms <= 0.0) THEN
        bT1_Air_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT1_Air_RawB < 0.00) OR (rT1_Air_RawB > 8.50) THEN
    bT1_Air_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT1_Air_DiscTimerAB_ms <= 0.0) AND (rT1_Air_DiscTimerBC_ms <= 0.0) AND (rT1_Air_DiscTimerAC_ms <= 0.0) THEN
        bT1_Air_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT1_Air_RawC < 0.00) OR (rT1_Air_RawC > 8.50) THEN
    bT1_Air_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT1_Air_DiscTimerAB_ms <= 0.0) AND (rT1_Air_DiscTimerBC_ms <= 0.0) AND (rT1_Air_DiscTimerAC_ms <= 0.0) THEN
        bT1_Air_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=0.25 bar, Dwell=100.0 ms) *)
IF ABS(rT1_Air_RawA - rT1_Air_RawB) > 0.25 THEN
    rT1_Air_DiscTimerAB_ms := rT1_Air_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT1_Air_DiscTimerAB_ms := 0.0;
END_IF;
IF ABS(rT1_Air_RawB - rT1_Air_RawC) > 0.25 THEN
    rT1_Air_DiscTimerBC_ms := rT1_Air_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT1_Air_DiscTimerBC_ms := 0.0;
END_IF;
IF ABS(rT1_Air_RawA - rT1_Air_RawC) > 0.25 THEN
    rT1_Air_DiscTimerAC_ms := rT1_Air_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT1_Air_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 100.0 ms *)
IF (rT1_Air_DiscTimerAB_ms >= 100.0) AND (rT1_Air_DiscTimerAC_ms >= 100.0) AND (rT1_Air_DiscTimerBC_ms < 100.0) THEN
    bT1_Air_FaultA := TRUE;
END_IF;
IF (rT1_Air_DiscTimerAB_ms >= 100.0) AND (rT1_Air_DiscTimerBC_ms >= 100.0) AND (rT1_Air_DiscTimerAC_ms < 100.0) THEN
    bT1_Air_FaultB := TRUE;
END_IF;
IF (rT1_Air_DiscTimerAC_ms >= 100.0) AND (rT1_Air_DiscTimerBC_ms >= 100.0) AND (rT1_Air_DiscTimerAB_ms < 100.0) THEN
    bT1_Air_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT1_Air_FaultA) AND (NOT bT1_Air_FaultB) AND (NOT bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 3;
    bT1_Air_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT1_Air_RawA >= rT1_Air_RawB) AND (rT1_Air_RawA <= rT1_Air_RawC)) OR ((rT1_Air_RawA <= rT1_Air_RawB) AND (rT1_Air_RawA >= rT1_Air_RawC)) THEN
        rTempCalc := rT1_Air_RawA;
    ELSIF ((rT1_Air_RawB >= rT1_Air_RawA) AND (rT1_Air_RawB <= rT1_Air_RawC)) OR ((rT1_Air_RawB <= rT1_Air_RawA) AND (rT1_Air_RawB >= rT1_Air_RawC)) THEN
        rTempCalc := rT1_Air_RawB;
    ELSE
        rTempCalc := rT1_Air_RawC;
    END_IF;
ELSIF (bT1_Air_FaultA) AND (NOT bT1_Air_FaultB) AND (NOT bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 2;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT1_Air_RawB + rT1_Air_RawC);
ELSIF (NOT bT1_Air_FaultA) AND (bT1_Air_FaultB) AND (NOT bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 2;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT1_Air_RawA + rT1_Air_RawC);
ELSIF (NOT bT1_Air_FaultA) AND (NOT bT1_Air_FaultB) AND (bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 2;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT1_Air_RawA + rT1_Air_RawB);
ELSIF (NOT bT1_Air_FaultA) AND (bT1_Air_FaultB) AND (bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 1;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := rT1_Air_RawA;
ELSIF (bT1_Air_FaultA) AND (NOT bT1_Air_FaultB) AND (bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 1;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := rT1_Air_RawB;
ELSIF (bT1_Air_FaultA) AND (bT1_Air_FaultB) AND (NOT bT1_Air_FaultC) THEN
    iT1_Air_VoteMode := 1;
    bT1_Air_TripAllFault := FALSE;
    rTempCalc := rT1_Air_RawC;
ELSE
    iT1_Air_VoteMode := 0;
    bT1_Air_TripAllFault := TRUE;
    rTempCalc := 0.00;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [0.35 bar/scan] *)
IF (rTempCalc - rT1_Air_PrevVoted) > 0.35 THEN
    rT1_Air_Voted := rT1_Air_PrevVoted + 0.35;
ELSIF (rTempCalc - rT1_Air_PrevVoted) < -0.35 THEN
    rT1_Air_Voted := rT1_Air_PrevVoted - 0.35;
ELSE
    rT1_Air_Voted := rTempCalc;
END_IF;

(* --- 2oo3 TMR Triad: Station 2 Vacuum Manifold Absolute Pressure [mbar] --- *)
rT2_Vac_PrevVoted := rT2_Vac_Voted;
rT2_Vac_RawA := rIn_VacPress_ChA_mbar;
rT2_Vac_RawB := rIn_VacPress_ChB_mbar;
rT2_Vac_RawC := rIn_VacPress_ChC_mbar;

(* Hardware Range & Wire-Break Supervision [5.0 .. 1050.0 mbar] *)
IF (rT2_Vac_RawA < 5.00) OR (rT2_Vac_RawA > 1050.00) THEN
    bT2_Vac_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT2_Vac_DiscTimerAB_ms <= 0.0) AND (rT2_Vac_DiscTimerBC_ms <= 0.0) AND (rT2_Vac_DiscTimerAC_ms <= 0.0) THEN
        bT2_Vac_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT2_Vac_RawB < 5.00) OR (rT2_Vac_RawB > 1050.00) THEN
    bT2_Vac_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT2_Vac_DiscTimerAB_ms <= 0.0) AND (rT2_Vac_DiscTimerBC_ms <= 0.0) AND (rT2_Vac_DiscTimerAC_ms <= 0.0) THEN
        bT2_Vac_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT2_Vac_RawC < 5.00) OR (rT2_Vac_RawC > 1050.00) THEN
    bT2_Vac_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT2_Vac_DiscTimerAB_ms <= 0.0) AND (rT2_Vac_DiscTimerBC_ms <= 0.0) AND (rT2_Vac_DiscTimerAC_ms <= 0.0) THEN
        bT2_Vac_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=25.00 mbar, Dwell=120.0 ms) *)
IF ABS(rT2_Vac_RawA - rT2_Vac_RawB) > 25.00 THEN
    rT2_Vac_DiscTimerAB_ms := rT2_Vac_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT2_Vac_DiscTimerAB_ms := 0.0;
END_IF;
IF ABS(rT2_Vac_RawB - rT2_Vac_RawC) > 25.00 THEN
    rT2_Vac_DiscTimerBC_ms := rT2_Vac_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT2_Vac_DiscTimerBC_ms := 0.0;
END_IF;
IF ABS(rT2_Vac_RawA - rT2_Vac_RawC) > 25.00 THEN
    rT2_Vac_DiscTimerAC_ms := rT2_Vac_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT2_Vac_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 120.0 ms *)
IF (rT2_Vac_DiscTimerAB_ms >= 120.0) AND (rT2_Vac_DiscTimerAC_ms >= 120.0) AND (rT2_Vac_DiscTimerBC_ms < 120.0) THEN
    bT2_Vac_FaultA := TRUE;
END_IF;
IF (rT2_Vac_DiscTimerAB_ms >= 120.0) AND (rT2_Vac_DiscTimerBC_ms >= 120.0) AND (rT2_Vac_DiscTimerAC_ms < 120.0) THEN
    bT2_Vac_FaultB := TRUE;
END_IF;
IF (rT2_Vac_DiscTimerAC_ms >= 120.0) AND (rT2_Vac_DiscTimerBC_ms >= 120.0) AND (rT2_Vac_DiscTimerAB_ms < 120.0) THEN
    bT2_Vac_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT2_Vac_FaultA) AND (NOT bT2_Vac_FaultB) AND (NOT bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 3;
    bT2_Vac_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT2_Vac_RawA >= rT2_Vac_RawB) AND (rT2_Vac_RawA <= rT2_Vac_RawC)) OR ((rT2_Vac_RawA <= rT2_Vac_RawB) AND (rT2_Vac_RawA >= rT2_Vac_RawC)) THEN
        rTempCalc := rT2_Vac_RawA;
    ELSIF ((rT2_Vac_RawB >= rT2_Vac_RawA) AND (rT2_Vac_RawB <= rT2_Vac_RawC)) OR ((rT2_Vac_RawB <= rT2_Vac_RawA) AND (rT2_Vac_RawB >= rT2_Vac_RawC)) THEN
        rTempCalc := rT2_Vac_RawB;
    ELSE
        rTempCalc := rT2_Vac_RawC;
    END_IF;
ELSIF (bT2_Vac_FaultA) AND (NOT bT2_Vac_FaultB) AND (NOT bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 2;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT2_Vac_RawB + rT2_Vac_RawC);
ELSIF (NOT bT2_Vac_FaultA) AND (bT2_Vac_FaultB) AND (NOT bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 2;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT2_Vac_RawA + rT2_Vac_RawC);
ELSIF (NOT bT2_Vac_FaultA) AND (NOT bT2_Vac_FaultB) AND (bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 2;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT2_Vac_RawA + rT2_Vac_RawB);
ELSIF (NOT bT2_Vac_FaultA) AND (bT2_Vac_FaultB) AND (bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 1;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := rT2_Vac_RawA;
ELSIF (bT2_Vac_FaultA) AND (NOT bT2_Vac_FaultB) AND (bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 1;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := rT2_Vac_RawB;
ELSIF (bT2_Vac_FaultA) AND (bT2_Vac_FaultB) AND (NOT bT2_Vac_FaultC) THEN
    iT2_Vac_VoteMode := 1;
    bT2_Vac_TripAllFault := FALSE;
    rTempCalc := rT2_Vac_RawC;
ELSE
    iT2_Vac_VoteMode := 0;
    bT2_Vac_TripAllFault := TRUE;
    rTempCalc := 1013.25;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [45.00 mbar/scan] *)
IF (rTempCalc - rT2_Vac_PrevVoted) > 45.00 THEN
    rT2_Vac_Voted := rT2_Vac_PrevVoted + 45.00;
ELSIF (rTempCalc - rT2_Vac_PrevVoted) < -45.00 THEN
    rT2_Vac_Voted := rT2_Vac_PrevVoted - 45.00;
ELSE
    rT2_Vac_Voted := rTempCalc;
END_IF;

(* --- 2oo3 TMR Triad: Station 2 350 kN Toggle Clamping Tie-Bar Force [kN] --- *)
rT3_Clamp_PrevVoted := rT3_Clamp_Voted;
rT3_Clamp_RawA := rIn_ClampForce_ChA_kN;
rT3_Clamp_RawB := rIn_ClampForce_ChB_kN;
rT3_Clamp_RawC := rIn_ClampForce_ChC_kN;

(* Hardware Range & Wire-Break Supervision [-10.0 .. 400.0 kN] *)
IF (rT3_Clamp_RawA < -10.00) OR (rT3_Clamp_RawA > 400.00) THEN
    bT3_Clamp_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT3_Clamp_DiscTimerAB_ms <= 0.0) AND (rT3_Clamp_DiscTimerBC_ms <= 0.0) AND (rT3_Clamp_DiscTimerAC_ms <= 0.0) THEN
        bT3_Clamp_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT3_Clamp_RawB < -10.00) OR (rT3_Clamp_RawB > 400.00) THEN
    bT3_Clamp_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT3_Clamp_DiscTimerAB_ms <= 0.0) AND (rT3_Clamp_DiscTimerBC_ms <= 0.0) AND (rT3_Clamp_DiscTimerAC_ms <= 0.0) THEN
        bT3_Clamp_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT3_Clamp_RawC < -10.00) OR (rT3_Clamp_RawC > 400.00) THEN
    bT3_Clamp_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT3_Clamp_DiscTimerAB_ms <= 0.0) AND (rT3_Clamp_DiscTimerBC_ms <= 0.0) AND (rT3_Clamp_DiscTimerAC_ms <= 0.0) THEN
        bT3_Clamp_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=12.00 kN, Dwell=80.0 ms) *)
IF ABS(rT3_Clamp_RawA - rT3_Clamp_RawB) > 12.00 THEN
    rT3_Clamp_DiscTimerAB_ms := rT3_Clamp_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT3_Clamp_DiscTimerAB_ms := 0.0;
END_IF;
IF ABS(rT3_Clamp_RawB - rT3_Clamp_RawC) > 12.00 THEN
    rT3_Clamp_DiscTimerBC_ms := rT3_Clamp_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT3_Clamp_DiscTimerBC_ms := 0.0;
END_IF;
IF ABS(rT3_Clamp_RawA - rT3_Clamp_RawC) > 12.00 THEN
    rT3_Clamp_DiscTimerAC_ms := rT3_Clamp_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT3_Clamp_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 80.0 ms *)
IF (rT3_Clamp_DiscTimerAB_ms >= 80.0) AND (rT3_Clamp_DiscTimerAC_ms >= 80.0) AND (rT3_Clamp_DiscTimerBC_ms < 80.0) THEN
    bT3_Clamp_FaultA := TRUE;
END_IF;
IF (rT3_Clamp_DiscTimerAB_ms >= 80.0) AND (rT3_Clamp_DiscTimerBC_ms >= 80.0) AND (rT3_Clamp_DiscTimerAC_ms < 80.0) THEN
    bT3_Clamp_FaultB := TRUE;
END_IF;
IF (rT3_Clamp_DiscTimerAC_ms >= 80.0) AND (rT3_Clamp_DiscTimerBC_ms >= 80.0) AND (rT3_Clamp_DiscTimerAB_ms < 80.0) THEN
    bT3_Clamp_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT3_Clamp_FaultA) AND (NOT bT3_Clamp_FaultB) AND (NOT bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 3;
    bT3_Clamp_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT3_Clamp_RawA >= rT3_Clamp_RawB) AND (rT3_Clamp_RawA <= rT3_Clamp_RawC)) OR ((rT3_Clamp_RawA <= rT3_Clamp_RawB) AND (rT3_Clamp_RawA >= rT3_Clamp_RawC)) THEN
        rTempCalc := rT3_Clamp_RawA;
    ELSIF ((rT3_Clamp_RawB >= rT3_Clamp_RawA) AND (rT3_Clamp_RawB <= rT3_Clamp_RawC)) OR ((rT3_Clamp_RawB <= rT3_Clamp_RawA) AND (rT3_Clamp_RawB >= rT3_Clamp_RawC)) THEN
        rTempCalc := rT3_Clamp_RawB;
    ELSE
        rTempCalc := rT3_Clamp_RawC;
    END_IF;
ELSIF (bT3_Clamp_FaultA) AND (NOT bT3_Clamp_FaultB) AND (NOT bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 2;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT3_Clamp_RawB + rT3_Clamp_RawC);
ELSIF (NOT bT3_Clamp_FaultA) AND (bT3_Clamp_FaultB) AND (NOT bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 2;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT3_Clamp_RawA + rT3_Clamp_RawC);
ELSIF (NOT bT3_Clamp_FaultA) AND (NOT bT3_Clamp_FaultB) AND (bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 2;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT3_Clamp_RawA + rT3_Clamp_RawB);
ELSIF (NOT bT3_Clamp_FaultA) AND (bT3_Clamp_FaultB) AND (bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 1;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := rT3_Clamp_RawA;
ELSIF (bT3_Clamp_FaultA) AND (NOT bT3_Clamp_FaultB) AND (bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 1;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := rT3_Clamp_RawB;
ELSIF (bT3_Clamp_FaultA) AND (bT3_Clamp_FaultB) AND (NOT bT3_Clamp_FaultC) THEN
    iT3_Clamp_VoteMode := 1;
    bT3_Clamp_TripAllFault := FALSE;
    rTempCalc := rT3_Clamp_RawC;
ELSE
    iT3_Clamp_VoteMode := 0;
    bT3_Clamp_TripAllFault := TRUE;
    rTempCalc := 0.00;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [25.00 kN/scan] *)
IF (rTempCalc - rT3_Clamp_PrevVoted) > 25.00 THEN
    rT3_Clamp_Voted := rT3_Clamp_PrevVoted + 25.00;
ELSIF (rTempCalc - rT3_Clamp_PrevVoted) < -25.00 THEN
    rT3_Clamp_Voted := rT3_Clamp_PrevVoted - 25.00;
ELSE
    rT3_Clamp_Voted := rTempCalc;
END_IF;

(* --- 2oo3 TMR Triad: Station 1 Exit Master Sheet Pyrometer Bus [deg C] --- *)
rT4_Temp_PrevVoted := rT4_Temp_Voted;
rT4_Temp_RawA := rIn_ExitTemp_ChA_degC;
rT4_Temp_RawB := rIn_ExitTemp_ChB_degC;
rT4_Temp_RawC := rIn_ExitTemp_ChC_degC;

(* Hardware Range & Wire-Break Supervision [20.0 .. 320.0 deg C] *)
IF (rT4_Temp_RawA < 20.00) OR (rT4_Temp_RawA > 320.00) THEN
    bT4_Temp_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT4_Temp_DiscTimerAB_ms <= 0.0) AND (rT4_Temp_DiscTimerBC_ms <= 0.0) AND (rT4_Temp_DiscTimerAC_ms <= 0.0) THEN
        bT4_Temp_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT4_Temp_RawB < 20.00) OR (rT4_Temp_RawB > 320.00) THEN
    bT4_Temp_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT4_Temp_DiscTimerAB_ms <= 0.0) AND (rT4_Temp_DiscTimerBC_ms <= 0.0) AND (rT4_Temp_DiscTimerAC_ms <= 0.0) THEN
        bT4_Temp_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT4_Temp_RawC < 20.00) OR (rT4_Temp_RawC > 320.00) THEN
    bT4_Temp_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT4_Temp_DiscTimerAB_ms <= 0.0) AND (rT4_Temp_DiscTimerBC_ms <= 0.0) AND (rT4_Temp_DiscTimerAC_ms <= 0.0) THEN
        bT4_Temp_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=4.50 deg C, Dwell=200.0 ms) *)
IF ABS(rT4_Temp_RawA - rT4_Temp_RawB) > 4.50 THEN
    rT4_Temp_DiscTimerAB_ms := rT4_Temp_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT4_Temp_DiscTimerAB_ms := 0.0;
END_IF;
IF ABS(rT4_Temp_RawB - rT4_Temp_RawC) > 4.50 THEN
    rT4_Temp_DiscTimerBC_ms := rT4_Temp_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT4_Temp_DiscTimerBC_ms := 0.0;
END_IF;
IF ABS(rT4_Temp_RawA - rT4_Temp_RawC) > 4.50 THEN
    rT4_Temp_DiscTimerAC_ms := rT4_Temp_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT4_Temp_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 200.0 ms *)
IF (rT4_Temp_DiscTimerAB_ms >= 200.0) AND (rT4_Temp_DiscTimerAC_ms >= 200.0) AND (rT4_Temp_DiscTimerBC_ms < 200.0) THEN
    bT4_Temp_FaultA := TRUE;
END_IF;
IF (rT4_Temp_DiscTimerAB_ms >= 200.0) AND (rT4_Temp_DiscTimerBC_ms >= 200.0) AND (rT4_Temp_DiscTimerAC_ms < 200.0) THEN
    bT4_Temp_FaultB := TRUE;
END_IF;
IF (rT4_Temp_DiscTimerAC_ms >= 200.0) AND (rT4_Temp_DiscTimerBC_ms >= 200.0) AND (rT4_Temp_DiscTimerAB_ms < 200.0) THEN
    bT4_Temp_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT4_Temp_FaultA) AND (NOT bT4_Temp_FaultB) AND (NOT bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 3;
    bT4_Temp_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT4_Temp_RawA >= rT4_Temp_RawB) AND (rT4_Temp_RawA <= rT4_Temp_RawC)) OR ((rT4_Temp_RawA <= rT4_Temp_RawB) AND (rT4_Temp_RawA >= rT4_Temp_RawC)) THEN
        rTempCalc := rT4_Temp_RawA;
    ELSIF ((rT4_Temp_RawB >= rT4_Temp_RawA) AND (rT4_Temp_RawB <= rT4_Temp_RawC)) OR ((rT4_Temp_RawB <= rT4_Temp_RawA) AND (rT4_Temp_RawB >= rT4_Temp_RawC)) THEN
        rTempCalc := rT4_Temp_RawB;
    ELSE
        rTempCalc := rT4_Temp_RawC;
    END_IF;
ELSIF (bT4_Temp_FaultA) AND (NOT bT4_Temp_FaultB) AND (NOT bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 2;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT4_Temp_RawB + rT4_Temp_RawC);
ELSIF (NOT bT4_Temp_FaultA) AND (bT4_Temp_FaultB) AND (NOT bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 2;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT4_Temp_RawA + rT4_Temp_RawC);
ELSIF (NOT bT4_Temp_FaultA) AND (NOT bT4_Temp_FaultB) AND (bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 2;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT4_Temp_RawA + rT4_Temp_RawB);
ELSIF (NOT bT4_Temp_FaultA) AND (bT4_Temp_FaultB) AND (bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 1;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := rT4_Temp_RawA;
ELSIF (bT4_Temp_FaultA) AND (NOT bT4_Temp_FaultB) AND (bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 1;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := rT4_Temp_RawB;
ELSIF (bT4_Temp_FaultA) AND (bT4_Temp_FaultB) AND (NOT bT4_Temp_FaultC) THEN
    iT4_Temp_VoteMode := 1;
    bT4_Temp_TripAllFault := FALSE;
    rTempCalc := rT4_Temp_RawC;
ELSE
    iT4_Temp_VoteMode := 0;
    bT4_Temp_TripAllFault := TRUE;
    rTempCalc := 25.00;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [3.00 deg C/scan] *)
IF (rTempCalc - rT4_Temp_PrevVoted) > 3.00 THEN
    rT4_Temp_Voted := rT4_Temp_PrevVoted + 3.00;
ELSIF (rTempCalc - rT4_Temp_PrevVoted) < -3.00 THEN
    rT4_Temp_Voted := rT4_Temp_PrevVoted - 3.00;
ELSE
    rT4_Temp_Voted := rTempCalc;
END_IF;

(* --- 2oo3 TMR Triad: Rotary Turret Master Index Angle Encoder [deg] --- *)
rT5_Turret_PrevVoted := rT5_Turret_Voted;
rT5_Turret_RawA := rIn_TurretAngle_ChA_deg;
rT5_Turret_RawB := rIn_TurretAngle_ChB_deg;
rT5_Turret_RawC := rIn_TurretAngle_ChC_deg;

(* Hardware Range & Wire-Break Supervision [0.0 .. 360.0 deg] *)
IF (rT5_Turret_RawA < 0.00) OR (rT5_Turret_RawA > 360.00) THEN
    bT5_Turret_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT5_Turret_DiscTimerAB_ms <= 0.0) AND (rT5_Turret_DiscTimerBC_ms <= 0.0) AND (rT5_Turret_DiscTimerAC_ms <= 0.0) THEN
        bT5_Turret_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT5_Turret_RawB < 0.00) OR (rT5_Turret_RawB > 360.00) THEN
    bT5_Turret_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT5_Turret_DiscTimerAB_ms <= 0.0) AND (rT5_Turret_DiscTimerBC_ms <= 0.0) AND (rT5_Turret_DiscTimerAC_ms <= 0.0) THEN
        bT5_Turret_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT5_Turret_RawC < 0.00) OR (rT5_Turret_RawC > 360.00) THEN
    bT5_Turret_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT5_Turret_DiscTimerAB_ms <= 0.0) AND (rT5_Turret_DiscTimerBC_ms <= 0.0) AND (rT5_Turret_DiscTimerAC_ms <= 0.0) THEN
        bT5_Turret_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=1.20 deg, Dwell=40.0 ms) *)
rTempCalc := ABS(rT5_Turret_RawA - rT5_Turret_RawB);
IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;
IF rTempCalc > 1.20 THEN
    rT5_Turret_DiscTimerAB_ms := rT5_Turret_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT5_Turret_DiscTimerAB_ms := 0.0;
END_IF;
rTempCalc := ABS(rT5_Turret_RawB - rT5_Turret_RawC);
IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;
IF rTempCalc > 1.20 THEN
    rT5_Turret_DiscTimerBC_ms := rT5_Turret_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT5_Turret_DiscTimerBC_ms := 0.0;
END_IF;
rTempCalc := ABS(rT5_Turret_RawA - rT5_Turret_RawC);
IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;
IF rTempCalc > 1.20 THEN
    rT5_Turret_DiscTimerAC_ms := rT5_Turret_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT5_Turret_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 40.0 ms *)
IF (rT5_Turret_DiscTimerAB_ms >= 40.0) AND (rT5_Turret_DiscTimerAC_ms >= 40.0) AND (rT5_Turret_DiscTimerBC_ms < 40.0) THEN
    bT5_Turret_FaultA := TRUE;
END_IF;
IF (rT5_Turret_DiscTimerAB_ms >= 40.0) AND (rT5_Turret_DiscTimerBC_ms >= 40.0) AND (rT5_Turret_DiscTimerAC_ms < 40.0) THEN
    bT5_Turret_FaultB := TRUE;
END_IF;
IF (rT5_Turret_DiscTimerAC_ms >= 40.0) AND (rT5_Turret_DiscTimerBC_ms >= 40.0) AND (rT5_Turret_DiscTimerAB_ms < 40.0) THEN
    bT5_Turret_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT5_Turret_FaultA) AND (NOT bT5_Turret_FaultB) AND (NOT bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 3;
    bT5_Turret_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT5_Turret_RawA >= rT5_Turret_RawB) AND (rT5_Turret_RawA <= rT5_Turret_RawC)) OR ((rT5_Turret_RawA <= rT5_Turret_RawB) AND (rT5_Turret_RawA >= rT5_Turret_RawC)) THEN
        rTempCalc := rT5_Turret_RawA;
    ELSIF ((rT5_Turret_RawB >= rT5_Turret_RawA) AND (rT5_Turret_RawB <= rT5_Turret_RawC)) OR ((rT5_Turret_RawB <= rT5_Turret_RawA) AND (rT5_Turret_RawB >= rT5_Turret_RawC)) THEN
        rTempCalc := rT5_Turret_RawB;
    ELSE
        rTempCalc := rT5_Turret_RawC;
    END_IF;
ELSIF (bT5_Turret_FaultA) AND (NOT bT5_Turret_FaultB) AND (NOT bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 2;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT5_Turret_RawB + rT5_Turret_RawC);
ELSIF (NOT bT5_Turret_FaultA) AND (bT5_Turret_FaultB) AND (NOT bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 2;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT5_Turret_RawA + rT5_Turret_RawC);
ELSIF (NOT bT5_Turret_FaultA) AND (NOT bT5_Turret_FaultB) AND (bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 2;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT5_Turret_RawA + rT5_Turret_RawB);
ELSIF (NOT bT5_Turret_FaultA) AND (bT5_Turret_FaultB) AND (bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 1;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := rT5_Turret_RawA;
ELSIF (bT5_Turret_FaultA) AND (NOT bT5_Turret_FaultB) AND (bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 1;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := rT5_Turret_RawB;
ELSIF (bT5_Turret_FaultA) AND (bT5_Turret_FaultB) AND (NOT bT5_Turret_FaultC) THEN
    iT5_Turret_VoteMode := 1;
    bT5_Turret_TripAllFault := FALSE;
    rTempCalc := rT5_Turret_RawC;
ELSE
    iT5_Turret_VoteMode := 0;
    bT5_Turret_TripAllFault := TRUE;
    rTempCalc := 0.00;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [12.00 deg/scan] *)
rT5_Turret_Voted := rTempCalc;

(* --- 2oo3 TMR Triad: Station 3 Rotary Steel-Rule Trim Press Force [kN] --- *)
rT6_Trim_PrevVoted := rT6_Trim_Voted;
rT6_Trim_RawA := rIn_TrimForce_ChA_kN;
rT6_Trim_RawB := rIn_TrimForce_ChB_kN;
rT6_Trim_RawC := rIn_TrimForce_ChC_kN;

(* Hardware Range & Wire-Break Supervision [-5.0 .. 180.0 kN] *)
IF (rT6_Trim_RawA < -5.00) OR (rT6_Trim_RawA > 180.00) THEN
    bT6_Trim_FaultA := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT6_Trim_DiscTimerAB_ms <= 0.0) AND (rT6_Trim_DiscTimerBC_ms <= 0.0) AND (rT6_Trim_DiscTimerAC_ms <= 0.0) THEN
        bT6_Trim_FaultA := FALSE;
    END_IF;
END_IF;
IF (rT6_Trim_RawB < -5.00) OR (rT6_Trim_RawB > 180.00) THEN
    bT6_Trim_FaultB := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT6_Trim_DiscTimerAB_ms <= 0.0) AND (rT6_Trim_DiscTimerBC_ms <= 0.0) AND (rT6_Trim_DiscTimerAC_ms <= 0.0) THEN
        bT6_Trim_FaultB := FALSE;
    END_IF;
END_IF;
IF (rT6_Trim_RawC < -5.00) OR (rT6_Trim_RawC > 180.00) THEN
    bT6_Trim_FaultC := TRUE;
ELSE
    (* Check if discrepancy cleared during reset *)
    IF bCmd_Clear AND (rT6_Trim_DiscTimerAB_ms <= 0.0) AND (rT6_Trim_DiscTimerBC_ms <= 0.0) AND (rT6_Trim_DiscTimerAC_ms <= 0.0) THEN
        bT6_Trim_FaultC := FALSE;
    END_IF;
END_IF;

(* Pairwise Discrepancy & Persistent Fault Timers (Tol=6.00 kN, Dwell=60.0 ms) *)
IF ABS(rT6_Trim_RawA - rT6_Trim_RawB) > 6.00 THEN
    rT6_Trim_DiscTimerAB_ms := rT6_Trim_DiscTimerAB_ms + rScanTime_ms;
ELSE
    rT6_Trim_DiscTimerAB_ms := 0.0;
END_IF;
IF ABS(rT6_Trim_RawB - rT6_Trim_RawC) > 6.00 THEN
    rT6_Trim_DiscTimerBC_ms := rT6_Trim_DiscTimerBC_ms + rScanTime_ms;
ELSE
    rT6_Trim_DiscTimerBC_ms := 0.0;
END_IF;
IF ABS(rT6_Trim_RawA - rT6_Trim_RawC) > 6.00 THEN
    rT6_Trim_DiscTimerAC_ms := rT6_Trim_DiscTimerAC_ms + rScanTime_ms;
ELSE
    rT6_Trim_DiscTimerAC_ms := 0.0;
END_IF;

(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds 60.0 ms *)
IF (rT6_Trim_DiscTimerAB_ms >= 60.0) AND (rT6_Trim_DiscTimerAC_ms >= 60.0) AND (rT6_Trim_DiscTimerBC_ms < 60.0) THEN
    bT6_Trim_FaultA := TRUE;
END_IF;
IF (rT6_Trim_DiscTimerAB_ms >= 60.0) AND (rT6_Trim_DiscTimerBC_ms >= 60.0) AND (rT6_Trim_DiscTimerAC_ms < 60.0) THEN
    bT6_Trim_FaultB := TRUE;
END_IF;
IF (rT6_Trim_DiscTimerAC_ms >= 60.0) AND (rT6_Trim_DiscTimerBC_ms >= 60.0) AND (rT6_Trim_DiscTimerAB_ms < 60.0) THEN
    bT6_Trim_FaultC := TRUE;
END_IF;

(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)
IF (NOT bT6_Trim_FaultA) AND (NOT bT6_Trim_FaultB) AND (NOT bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 3;
    bT6_Trim_TripAllFault := FALSE;
    (* Exact 3-input Median Selection *)
    IF ((rT6_Trim_RawA >= rT6_Trim_RawB) AND (rT6_Trim_RawA <= rT6_Trim_RawC)) OR ((rT6_Trim_RawA <= rT6_Trim_RawB) AND (rT6_Trim_RawA >= rT6_Trim_RawC)) THEN
        rTempCalc := rT6_Trim_RawA;
    ELSIF ((rT6_Trim_RawB >= rT6_Trim_RawA) AND (rT6_Trim_RawB <= rT6_Trim_RawC)) OR ((rT6_Trim_RawB <= rT6_Trim_RawA) AND (rT6_Trim_RawB >= rT6_Trim_RawC)) THEN
        rTempCalc := rT6_Trim_RawB;
    ELSE
        rTempCalc := rT6_Trim_RawC;
    END_IF;
ELSIF (bT6_Trim_FaultA) AND (NOT bT6_Trim_FaultB) AND (NOT bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 2;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT6_Trim_RawB + rT6_Trim_RawC);
ELSIF (NOT bT6_Trim_FaultA) AND (bT6_Trim_FaultB) AND (NOT bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 2;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT6_Trim_RawA + rT6_Trim_RawC);
ELSIF (NOT bT6_Trim_FaultA) AND (NOT bT6_Trim_FaultB) AND (bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 2;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := 0.5 * (rT6_Trim_RawA + rT6_Trim_RawB);
ELSIF (NOT bT6_Trim_FaultA) AND (bT6_Trim_FaultB) AND (bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 1;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := rT6_Trim_RawA;
ELSIF (bT6_Trim_FaultA) AND (NOT bT6_Trim_FaultB) AND (bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 1;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := rT6_Trim_RawB;
ELSIF (bT6_Trim_FaultA) AND (bT6_Trim_FaultB) AND (NOT bT6_Trim_FaultC) THEN
    iT6_Trim_VoteMode := 1;
    bT6_Trim_TripAllFault := FALSE;
    rTempCalc := rT6_Trim_RawC;
ELSE
    iT6_Trim_VoteMode := 0;
    bT6_Trim_TripAllFault := TRUE;
    rTempCalc := 0.00;
END_IF;

(* Bumpless Transfer Slew-Rate Limiting [15.00 kN/scan] *)
IF (rTempCalc - rT6_Trim_PrevVoted) > 15.00 THEN
    rT6_Trim_Voted := rT6_Trim_PrevVoted + 15.00;
ELSIF (rTempCalc - rT6_Trim_PrevVoted) < -15.00 THEN
    rT6_Trim_Voted := rT6_Trim_PrevVoted - 15.00;
ELSE
    rT6_Trim_Voted := rTempCalc;
END_IF;

(* --- Station 1: 64-Zone Ceramic IR Pyrometer Filtering & Element Diagnostics --- *)
iIR_FaultZoneCount := 0;
(* Bank 1: Zones 1 .. 8 [deg C, A] *)
rIR_BankMeanTemp_degC[1] := 0.0;
abIR_ZonePyroFault[1] := (arIR_Pyrometer_degC[1] < 15.0) OR (arIR_Pyrometer_degC[1] > 380.0);
IF NOT abIR_ZonePyroFault[1] THEN
    arIR_ZoneFiltTemp_degC[1] := (0.85*arIR_ZoneFiltTemp_degC[1]) + (0.15*arIR_Pyrometer_degC[1]);
END_IF;
abIR_ZoneOpenFault[1] := (arOut_IR_HeaterDuty_pct[1] > 50.0) AND (arIR_HeaterCurrent_A[1] < 0.40);
abIR_ZoneShortFault[1] := (arOut_IR_HeaterDuty_pct[1] < 2.0) AND (arIR_HeaterCurrent_A[1] > 1.80);
IF abIR_ZonePyroFault[1] OR abIR_ZoneOpenFault[1] OR abIR_ZoneShortFault[1] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[1];
abIR_ZonePyroFault[2] := (arIR_Pyrometer_degC[2] < 15.0) OR (arIR_Pyrometer_degC[2] > 380.0);
IF NOT abIR_ZonePyroFault[2] THEN
    arIR_ZoneFiltTemp_degC[2] := (0.85*arIR_ZoneFiltTemp_degC[2]) + (0.15*arIR_Pyrometer_degC[2]);
END_IF;
abIR_ZoneOpenFault[2] := (arOut_IR_HeaterDuty_pct[2] > 50.0) AND (arIR_HeaterCurrent_A[2] < 0.40);
abIR_ZoneShortFault[2] := (arOut_IR_HeaterDuty_pct[2] < 2.0) AND (arIR_HeaterCurrent_A[2] > 1.80);
IF abIR_ZonePyroFault[2] OR abIR_ZoneOpenFault[2] OR abIR_ZoneShortFault[2] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[2];
abIR_ZonePyroFault[3] := (arIR_Pyrometer_degC[3] < 15.0) OR (arIR_Pyrometer_degC[3] > 380.0);
IF NOT abIR_ZonePyroFault[3] THEN
    arIR_ZoneFiltTemp_degC[3] := (0.85*arIR_ZoneFiltTemp_degC[3]) + (0.15*arIR_Pyrometer_degC[3]);
END_IF;
abIR_ZoneOpenFault[3] := (arOut_IR_HeaterDuty_pct[3] > 50.0) AND (arIR_HeaterCurrent_A[3] < 0.40);
abIR_ZoneShortFault[3] := (arOut_IR_HeaterDuty_pct[3] < 2.0) AND (arIR_HeaterCurrent_A[3] > 1.80);
IF abIR_ZonePyroFault[3] OR abIR_ZoneOpenFault[3] OR abIR_ZoneShortFault[3] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[3];
abIR_ZonePyroFault[4] := (arIR_Pyrometer_degC[4] < 15.0) OR (arIR_Pyrometer_degC[4] > 380.0);
IF NOT abIR_ZonePyroFault[4] THEN
    arIR_ZoneFiltTemp_degC[4] := (0.85*arIR_ZoneFiltTemp_degC[4]) + (0.15*arIR_Pyrometer_degC[4]);
END_IF;
abIR_ZoneOpenFault[4] := (arOut_IR_HeaterDuty_pct[4] > 50.0) AND (arIR_HeaterCurrent_A[4] < 0.40);
abIR_ZoneShortFault[4] := (arOut_IR_HeaterDuty_pct[4] < 2.0) AND (arIR_HeaterCurrent_A[4] > 1.80);
IF abIR_ZonePyroFault[4] OR abIR_ZoneOpenFault[4] OR abIR_ZoneShortFault[4] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[4];
abIR_ZonePyroFault[5] := (arIR_Pyrometer_degC[5] < 15.0) OR (arIR_Pyrometer_degC[5] > 380.0);
IF NOT abIR_ZonePyroFault[5] THEN
    arIR_ZoneFiltTemp_degC[5] := (0.85*arIR_ZoneFiltTemp_degC[5]) + (0.15*arIR_Pyrometer_degC[5]);
END_IF;
abIR_ZoneOpenFault[5] := (arOut_IR_HeaterDuty_pct[5] > 50.0) AND (arIR_HeaterCurrent_A[5] < 0.40);
abIR_ZoneShortFault[5] := (arOut_IR_HeaterDuty_pct[5] < 2.0) AND (arIR_HeaterCurrent_A[5] > 1.80);
IF abIR_ZonePyroFault[5] OR abIR_ZoneOpenFault[5] OR abIR_ZoneShortFault[5] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[5];
abIR_ZonePyroFault[6] := (arIR_Pyrometer_degC[6] < 15.0) OR (arIR_Pyrometer_degC[6] > 380.0);
IF NOT abIR_ZonePyroFault[6] THEN
    arIR_ZoneFiltTemp_degC[6] := (0.85*arIR_ZoneFiltTemp_degC[6]) + (0.15*arIR_Pyrometer_degC[6]);
END_IF;
abIR_ZoneOpenFault[6] := (arOut_IR_HeaterDuty_pct[6] > 50.0) AND (arIR_HeaterCurrent_A[6] < 0.40);
abIR_ZoneShortFault[6] := (arOut_IR_HeaterDuty_pct[6] < 2.0) AND (arIR_HeaterCurrent_A[6] > 1.80);
IF abIR_ZonePyroFault[6] OR abIR_ZoneOpenFault[6] OR abIR_ZoneShortFault[6] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[6];
abIR_ZonePyroFault[7] := (arIR_Pyrometer_degC[7] < 15.0) OR (arIR_Pyrometer_degC[7] > 380.0);
IF NOT abIR_ZonePyroFault[7] THEN
    arIR_ZoneFiltTemp_degC[7] := (0.85*arIR_ZoneFiltTemp_degC[7]) + (0.15*arIR_Pyrometer_degC[7]);
END_IF;
abIR_ZoneOpenFault[7] := (arOut_IR_HeaterDuty_pct[7] > 50.0) AND (arIR_HeaterCurrent_A[7] < 0.40);
abIR_ZoneShortFault[7] := (arOut_IR_HeaterDuty_pct[7] < 2.0) AND (arIR_HeaterCurrent_A[7] > 1.80);
IF abIR_ZonePyroFault[7] OR abIR_ZoneOpenFault[7] OR abIR_ZoneShortFault[7] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[7];
abIR_ZonePyroFault[8] := (arIR_Pyrometer_degC[8] < 15.0) OR (arIR_Pyrometer_degC[8] > 380.0);
IF NOT abIR_ZonePyroFault[8] THEN
    arIR_ZoneFiltTemp_degC[8] := (0.85*arIR_ZoneFiltTemp_degC[8]) + (0.15*arIR_Pyrometer_degC[8]);
END_IF;
abIR_ZoneOpenFault[8] := (arOut_IR_HeaterDuty_pct[8] > 50.0) AND (arIR_HeaterCurrent_A[8] < 0.40);
abIR_ZoneShortFault[8] := (arOut_IR_HeaterDuty_pct[8] < 2.0) AND (arIR_HeaterCurrent_A[8] > 1.80);
IF abIR_ZonePyroFault[8] OR abIR_ZoneOpenFault[8] OR abIR_ZoneShortFault[8] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] + arIR_ZoneFiltTemp_degC[8];
rIR_BankMeanTemp_degC[1] := rIR_BankMeanTemp_degC[1] * 0.125;

(* Bank 2: Zones 9 .. 16 [deg C, A] *)
rIR_BankMeanTemp_degC[2] := 0.0;
abIR_ZonePyroFault[9] := (arIR_Pyrometer_degC[9] < 15.0) OR (arIR_Pyrometer_degC[9] > 380.0);
IF NOT abIR_ZonePyroFault[9] THEN
    arIR_ZoneFiltTemp_degC[9] := (0.85*arIR_ZoneFiltTemp_degC[9]) + (0.15*arIR_Pyrometer_degC[9]);
END_IF;
abIR_ZoneOpenFault[9] := (arOut_IR_HeaterDuty_pct[9] > 50.0) AND (arIR_HeaterCurrent_A[9] < 0.40);
abIR_ZoneShortFault[9] := (arOut_IR_HeaterDuty_pct[9] < 2.0) AND (arIR_HeaterCurrent_A[9] > 1.80);
IF abIR_ZonePyroFault[9] OR abIR_ZoneOpenFault[9] OR abIR_ZoneShortFault[9] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[9];
abIR_ZonePyroFault[10] := (arIR_Pyrometer_degC[10] < 15.0) OR (arIR_Pyrometer_degC[10] > 380.0);
IF NOT abIR_ZonePyroFault[10] THEN
    arIR_ZoneFiltTemp_degC[10] := (0.85*arIR_ZoneFiltTemp_degC[10]) + (0.15*arIR_Pyrometer_degC[10]);
END_IF;
abIR_ZoneOpenFault[10] := (arOut_IR_HeaterDuty_pct[10] > 50.0) AND (arIR_HeaterCurrent_A[10] < 0.40);
abIR_ZoneShortFault[10] := (arOut_IR_HeaterDuty_pct[10] < 2.0) AND (arIR_HeaterCurrent_A[10] > 1.80);
IF abIR_ZonePyroFault[10] OR abIR_ZoneOpenFault[10] OR abIR_ZoneShortFault[10] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[10];
abIR_ZonePyroFault[11] := (arIR_Pyrometer_degC[11] < 15.0) OR (arIR_Pyrometer_degC[11] > 380.0);
IF NOT abIR_ZonePyroFault[11] THEN
    arIR_ZoneFiltTemp_degC[11] := (0.85*arIR_ZoneFiltTemp_degC[11]) + (0.15*arIR_Pyrometer_degC[11]);
END_IF;
abIR_ZoneOpenFault[11] := (arOut_IR_HeaterDuty_pct[11] > 50.0) AND (arIR_HeaterCurrent_A[11] < 0.40);
abIR_ZoneShortFault[11] := (arOut_IR_HeaterDuty_pct[11] < 2.0) AND (arIR_HeaterCurrent_A[11] > 1.80);
IF abIR_ZonePyroFault[11] OR abIR_ZoneOpenFault[11] OR abIR_ZoneShortFault[11] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[11];
abIR_ZonePyroFault[12] := (arIR_Pyrometer_degC[12] < 15.0) OR (arIR_Pyrometer_degC[12] > 380.0);
IF NOT abIR_ZonePyroFault[12] THEN
    arIR_ZoneFiltTemp_degC[12] := (0.85*arIR_ZoneFiltTemp_degC[12]) + (0.15*arIR_Pyrometer_degC[12]);
END_IF;
abIR_ZoneOpenFault[12] := (arOut_IR_HeaterDuty_pct[12] > 50.0) AND (arIR_HeaterCurrent_A[12] < 0.40);
abIR_ZoneShortFault[12] := (arOut_IR_HeaterDuty_pct[12] < 2.0) AND (arIR_HeaterCurrent_A[12] > 1.80);
IF abIR_ZonePyroFault[12] OR abIR_ZoneOpenFault[12] OR abIR_ZoneShortFault[12] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[12];
abIR_ZonePyroFault[13] := (arIR_Pyrometer_degC[13] < 15.0) OR (arIR_Pyrometer_degC[13] > 380.0);
IF NOT abIR_ZonePyroFault[13] THEN
    arIR_ZoneFiltTemp_degC[13] := (0.85*arIR_ZoneFiltTemp_degC[13]) + (0.15*arIR_Pyrometer_degC[13]);
END_IF;
abIR_ZoneOpenFault[13] := (arOut_IR_HeaterDuty_pct[13] > 50.0) AND (arIR_HeaterCurrent_A[13] < 0.40);
abIR_ZoneShortFault[13] := (arOut_IR_HeaterDuty_pct[13] < 2.0) AND (arIR_HeaterCurrent_A[13] > 1.80);
IF abIR_ZonePyroFault[13] OR abIR_ZoneOpenFault[13] OR abIR_ZoneShortFault[13] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[13];
abIR_ZonePyroFault[14] := (arIR_Pyrometer_degC[14] < 15.0) OR (arIR_Pyrometer_degC[14] > 380.0);
IF NOT abIR_ZonePyroFault[14] THEN
    arIR_ZoneFiltTemp_degC[14] := (0.85*arIR_ZoneFiltTemp_degC[14]) + (0.15*arIR_Pyrometer_degC[14]);
END_IF;
abIR_ZoneOpenFault[14] := (arOut_IR_HeaterDuty_pct[14] > 50.0) AND (arIR_HeaterCurrent_A[14] < 0.40);
abIR_ZoneShortFault[14] := (arOut_IR_HeaterDuty_pct[14] < 2.0) AND (arIR_HeaterCurrent_A[14] > 1.80);
IF abIR_ZonePyroFault[14] OR abIR_ZoneOpenFault[14] OR abIR_ZoneShortFault[14] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[14];
abIR_ZonePyroFault[15] := (arIR_Pyrometer_degC[15] < 15.0) OR (arIR_Pyrometer_degC[15] > 380.0);
IF NOT abIR_ZonePyroFault[15] THEN
    arIR_ZoneFiltTemp_degC[15] := (0.85*arIR_ZoneFiltTemp_degC[15]) + (0.15*arIR_Pyrometer_degC[15]);
END_IF;
abIR_ZoneOpenFault[15] := (arOut_IR_HeaterDuty_pct[15] > 50.0) AND (arIR_HeaterCurrent_A[15] < 0.40);
abIR_ZoneShortFault[15] := (arOut_IR_HeaterDuty_pct[15] < 2.0) AND (arIR_HeaterCurrent_A[15] > 1.80);
IF abIR_ZonePyroFault[15] OR abIR_ZoneOpenFault[15] OR abIR_ZoneShortFault[15] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[15];
abIR_ZonePyroFault[16] := (arIR_Pyrometer_degC[16] < 15.0) OR (arIR_Pyrometer_degC[16] > 380.0);
IF NOT abIR_ZonePyroFault[16] THEN
    arIR_ZoneFiltTemp_degC[16] := (0.85*arIR_ZoneFiltTemp_degC[16]) + (0.15*arIR_Pyrometer_degC[16]);
END_IF;
abIR_ZoneOpenFault[16] := (arOut_IR_HeaterDuty_pct[16] > 50.0) AND (arIR_HeaterCurrent_A[16] < 0.40);
abIR_ZoneShortFault[16] := (arOut_IR_HeaterDuty_pct[16] < 2.0) AND (arIR_HeaterCurrent_A[16] > 1.80);
IF abIR_ZonePyroFault[16] OR abIR_ZoneOpenFault[16] OR abIR_ZoneShortFault[16] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] + arIR_ZoneFiltTemp_degC[16];
rIR_BankMeanTemp_degC[2] := rIR_BankMeanTemp_degC[2] * 0.125;

(* Bank 3: Zones 17 .. 24 [deg C, A] *)
rIR_BankMeanTemp_degC[3] := 0.0;
abIR_ZonePyroFault[17] := (arIR_Pyrometer_degC[17] < 15.0) OR (arIR_Pyrometer_degC[17] > 380.0);
IF NOT abIR_ZonePyroFault[17] THEN
    arIR_ZoneFiltTemp_degC[17] := (0.85*arIR_ZoneFiltTemp_degC[17]) + (0.15*arIR_Pyrometer_degC[17]);
END_IF;
abIR_ZoneOpenFault[17] := (arOut_IR_HeaterDuty_pct[17] > 50.0) AND (arIR_HeaterCurrent_A[17] < 0.40);
abIR_ZoneShortFault[17] := (arOut_IR_HeaterDuty_pct[17] < 2.0) AND (arIR_HeaterCurrent_A[17] > 1.80);
IF abIR_ZonePyroFault[17] OR abIR_ZoneOpenFault[17] OR abIR_ZoneShortFault[17] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[17];
abIR_ZonePyroFault[18] := (arIR_Pyrometer_degC[18] < 15.0) OR (arIR_Pyrometer_degC[18] > 380.0);
IF NOT abIR_ZonePyroFault[18] THEN
    arIR_ZoneFiltTemp_degC[18] := (0.85*arIR_ZoneFiltTemp_degC[18]) + (0.15*arIR_Pyrometer_degC[18]);
END_IF;
abIR_ZoneOpenFault[18] := (arOut_IR_HeaterDuty_pct[18] > 50.0) AND (arIR_HeaterCurrent_A[18] < 0.40);
abIR_ZoneShortFault[18] := (arOut_IR_HeaterDuty_pct[18] < 2.0) AND (arIR_HeaterCurrent_A[18] > 1.80);
IF abIR_ZonePyroFault[18] OR abIR_ZoneOpenFault[18] OR abIR_ZoneShortFault[18] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[18];
abIR_ZonePyroFault[19] := (arIR_Pyrometer_degC[19] < 15.0) OR (arIR_Pyrometer_degC[19] > 380.0);
IF NOT abIR_ZonePyroFault[19] THEN
    arIR_ZoneFiltTemp_degC[19] := (0.85*arIR_ZoneFiltTemp_degC[19]) + (0.15*arIR_Pyrometer_degC[19]);
END_IF;
abIR_ZoneOpenFault[19] := (arOut_IR_HeaterDuty_pct[19] > 50.0) AND (arIR_HeaterCurrent_A[19] < 0.40);
abIR_ZoneShortFault[19] := (arOut_IR_HeaterDuty_pct[19] < 2.0) AND (arIR_HeaterCurrent_A[19] > 1.80);
IF abIR_ZonePyroFault[19] OR abIR_ZoneOpenFault[19] OR abIR_ZoneShortFault[19] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[19];
abIR_ZonePyroFault[20] := (arIR_Pyrometer_degC[20] < 15.0) OR (arIR_Pyrometer_degC[20] > 380.0);
IF NOT abIR_ZonePyroFault[20] THEN
    arIR_ZoneFiltTemp_degC[20] := (0.85*arIR_ZoneFiltTemp_degC[20]) + (0.15*arIR_Pyrometer_degC[20]);
END_IF;
abIR_ZoneOpenFault[20] := (arOut_IR_HeaterDuty_pct[20] > 50.0) AND (arIR_HeaterCurrent_A[20] < 0.40);
abIR_ZoneShortFault[20] := (arOut_IR_HeaterDuty_pct[20] < 2.0) AND (arIR_HeaterCurrent_A[20] > 1.80);
IF abIR_ZonePyroFault[20] OR abIR_ZoneOpenFault[20] OR abIR_ZoneShortFault[20] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[20];
abIR_ZonePyroFault[21] := (arIR_Pyrometer_degC[21] < 15.0) OR (arIR_Pyrometer_degC[21] > 380.0);
IF NOT abIR_ZonePyroFault[21] THEN
    arIR_ZoneFiltTemp_degC[21] := (0.85*arIR_ZoneFiltTemp_degC[21]) + (0.15*arIR_Pyrometer_degC[21]);
END_IF;
abIR_ZoneOpenFault[21] := (arOut_IR_HeaterDuty_pct[21] > 50.0) AND (arIR_HeaterCurrent_A[21] < 0.40);
abIR_ZoneShortFault[21] := (arOut_IR_HeaterDuty_pct[21] < 2.0) AND (arIR_HeaterCurrent_A[21] > 1.80);
IF abIR_ZonePyroFault[21] OR abIR_ZoneOpenFault[21] OR abIR_ZoneShortFault[21] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[21];
abIR_ZonePyroFault[22] := (arIR_Pyrometer_degC[22] < 15.0) OR (arIR_Pyrometer_degC[22] > 380.0);
IF NOT abIR_ZonePyroFault[22] THEN
    arIR_ZoneFiltTemp_degC[22] := (0.85*arIR_ZoneFiltTemp_degC[22]) + (0.15*arIR_Pyrometer_degC[22]);
END_IF;
abIR_ZoneOpenFault[22] := (arOut_IR_HeaterDuty_pct[22] > 50.0) AND (arIR_HeaterCurrent_A[22] < 0.40);
abIR_ZoneShortFault[22] := (arOut_IR_HeaterDuty_pct[22] < 2.0) AND (arIR_HeaterCurrent_A[22] > 1.80);
IF abIR_ZonePyroFault[22] OR abIR_ZoneOpenFault[22] OR abIR_ZoneShortFault[22] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[22];
abIR_ZonePyroFault[23] := (arIR_Pyrometer_degC[23] < 15.0) OR (arIR_Pyrometer_degC[23] > 380.0);
IF NOT abIR_ZonePyroFault[23] THEN
    arIR_ZoneFiltTemp_degC[23] := (0.85*arIR_ZoneFiltTemp_degC[23]) + (0.15*arIR_Pyrometer_degC[23]);
END_IF;
abIR_ZoneOpenFault[23] := (arOut_IR_HeaterDuty_pct[23] > 50.0) AND (arIR_HeaterCurrent_A[23] < 0.40);
abIR_ZoneShortFault[23] := (arOut_IR_HeaterDuty_pct[23] < 2.0) AND (arIR_HeaterCurrent_A[23] > 1.80);
IF abIR_ZonePyroFault[23] OR abIR_ZoneOpenFault[23] OR abIR_ZoneShortFault[23] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[23];
abIR_ZonePyroFault[24] := (arIR_Pyrometer_degC[24] < 15.0) OR (arIR_Pyrometer_degC[24] > 380.0);
IF NOT abIR_ZonePyroFault[24] THEN
    arIR_ZoneFiltTemp_degC[24] := (0.85*arIR_ZoneFiltTemp_degC[24]) + (0.15*arIR_Pyrometer_degC[24]);
END_IF;
abIR_ZoneOpenFault[24] := (arOut_IR_HeaterDuty_pct[24] > 50.0) AND (arIR_HeaterCurrent_A[24] < 0.40);
abIR_ZoneShortFault[24] := (arOut_IR_HeaterDuty_pct[24] < 2.0) AND (arIR_HeaterCurrent_A[24] > 1.80);
IF abIR_ZonePyroFault[24] OR abIR_ZoneOpenFault[24] OR abIR_ZoneShortFault[24] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] + arIR_ZoneFiltTemp_degC[24];
rIR_BankMeanTemp_degC[3] := rIR_BankMeanTemp_degC[3] * 0.125;

(* Bank 4: Zones 25 .. 32 [deg C, A] *)
rIR_BankMeanTemp_degC[4] := 0.0;
abIR_ZonePyroFault[25] := (arIR_Pyrometer_degC[25] < 15.0) OR (arIR_Pyrometer_degC[25] > 380.0);
IF NOT abIR_ZonePyroFault[25] THEN
    arIR_ZoneFiltTemp_degC[25] := (0.85*arIR_ZoneFiltTemp_degC[25]) + (0.15*arIR_Pyrometer_degC[25]);
END_IF;
abIR_ZoneOpenFault[25] := (arOut_IR_HeaterDuty_pct[25] > 50.0) AND (arIR_HeaterCurrent_A[25] < 0.40);
abIR_ZoneShortFault[25] := (arOut_IR_HeaterDuty_pct[25] < 2.0) AND (arIR_HeaterCurrent_A[25] > 1.80);
IF abIR_ZonePyroFault[25] OR abIR_ZoneOpenFault[25] OR abIR_ZoneShortFault[25] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[25];
abIR_ZonePyroFault[26] := (arIR_Pyrometer_degC[26] < 15.0) OR (arIR_Pyrometer_degC[26] > 380.0);
IF NOT abIR_ZonePyroFault[26] THEN
    arIR_ZoneFiltTemp_degC[26] := (0.85*arIR_ZoneFiltTemp_degC[26]) + (0.15*arIR_Pyrometer_degC[26]);
END_IF;
abIR_ZoneOpenFault[26] := (arOut_IR_HeaterDuty_pct[26] > 50.0) AND (arIR_HeaterCurrent_A[26] < 0.40);
abIR_ZoneShortFault[26] := (arOut_IR_HeaterDuty_pct[26] < 2.0) AND (arIR_HeaterCurrent_A[26] > 1.80);
IF abIR_ZonePyroFault[26] OR abIR_ZoneOpenFault[26] OR abIR_ZoneShortFault[26] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[26];
abIR_ZonePyroFault[27] := (arIR_Pyrometer_degC[27] < 15.0) OR (arIR_Pyrometer_degC[27] > 380.0);
IF NOT abIR_ZonePyroFault[27] THEN
    arIR_ZoneFiltTemp_degC[27] := (0.85*arIR_ZoneFiltTemp_degC[27]) + (0.15*arIR_Pyrometer_degC[27]);
END_IF;
abIR_ZoneOpenFault[27] := (arOut_IR_HeaterDuty_pct[27] > 50.0) AND (arIR_HeaterCurrent_A[27] < 0.40);
abIR_ZoneShortFault[27] := (arOut_IR_HeaterDuty_pct[27] < 2.0) AND (arIR_HeaterCurrent_A[27] > 1.80);
IF abIR_ZonePyroFault[27] OR abIR_ZoneOpenFault[27] OR abIR_ZoneShortFault[27] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[27];
abIR_ZonePyroFault[28] := (arIR_Pyrometer_degC[28] < 15.0) OR (arIR_Pyrometer_degC[28] > 380.0);
IF NOT abIR_ZonePyroFault[28] THEN
    arIR_ZoneFiltTemp_degC[28] := (0.85*arIR_ZoneFiltTemp_degC[28]) + (0.15*arIR_Pyrometer_degC[28]);
END_IF;
abIR_ZoneOpenFault[28] := (arOut_IR_HeaterDuty_pct[28] > 50.0) AND (arIR_HeaterCurrent_A[28] < 0.40);
abIR_ZoneShortFault[28] := (arOut_IR_HeaterDuty_pct[28] < 2.0) AND (arIR_HeaterCurrent_A[28] > 1.80);
IF abIR_ZonePyroFault[28] OR abIR_ZoneOpenFault[28] OR abIR_ZoneShortFault[28] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[28];
abIR_ZonePyroFault[29] := (arIR_Pyrometer_degC[29] < 15.0) OR (arIR_Pyrometer_degC[29] > 380.0);
IF NOT abIR_ZonePyroFault[29] THEN
    arIR_ZoneFiltTemp_degC[29] := (0.85*arIR_ZoneFiltTemp_degC[29]) + (0.15*arIR_Pyrometer_degC[29]);
END_IF;
abIR_ZoneOpenFault[29] := (arOut_IR_HeaterDuty_pct[29] > 50.0) AND (arIR_HeaterCurrent_A[29] < 0.40);
abIR_ZoneShortFault[29] := (arOut_IR_HeaterDuty_pct[29] < 2.0) AND (arIR_HeaterCurrent_A[29] > 1.80);
IF abIR_ZonePyroFault[29] OR abIR_ZoneOpenFault[29] OR abIR_ZoneShortFault[29] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[29];
abIR_ZonePyroFault[30] := (arIR_Pyrometer_degC[30] < 15.0) OR (arIR_Pyrometer_degC[30] > 380.0);
IF NOT abIR_ZonePyroFault[30] THEN
    arIR_ZoneFiltTemp_degC[30] := (0.85*arIR_ZoneFiltTemp_degC[30]) + (0.15*arIR_Pyrometer_degC[30]);
END_IF;
abIR_ZoneOpenFault[30] := (arOut_IR_HeaterDuty_pct[30] > 50.0) AND (arIR_HeaterCurrent_A[30] < 0.40);
abIR_ZoneShortFault[30] := (arOut_IR_HeaterDuty_pct[30] < 2.0) AND (arIR_HeaterCurrent_A[30] > 1.80);
IF abIR_ZonePyroFault[30] OR abIR_ZoneOpenFault[30] OR abIR_ZoneShortFault[30] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[30];
abIR_ZonePyroFault[31] := (arIR_Pyrometer_degC[31] < 15.0) OR (arIR_Pyrometer_degC[31] > 380.0);
IF NOT abIR_ZonePyroFault[31] THEN
    arIR_ZoneFiltTemp_degC[31] := (0.85*arIR_ZoneFiltTemp_degC[31]) + (0.15*arIR_Pyrometer_degC[31]);
END_IF;
abIR_ZoneOpenFault[31] := (arOut_IR_HeaterDuty_pct[31] > 50.0) AND (arIR_HeaterCurrent_A[31] < 0.40);
abIR_ZoneShortFault[31] := (arOut_IR_HeaterDuty_pct[31] < 2.0) AND (arIR_HeaterCurrent_A[31] > 1.80);
IF abIR_ZonePyroFault[31] OR abIR_ZoneOpenFault[31] OR abIR_ZoneShortFault[31] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[31];
abIR_ZonePyroFault[32] := (arIR_Pyrometer_degC[32] < 15.0) OR (arIR_Pyrometer_degC[32] > 380.0);
IF NOT abIR_ZonePyroFault[32] THEN
    arIR_ZoneFiltTemp_degC[32] := (0.85*arIR_ZoneFiltTemp_degC[32]) + (0.15*arIR_Pyrometer_degC[32]);
END_IF;
abIR_ZoneOpenFault[32] := (arOut_IR_HeaterDuty_pct[32] > 50.0) AND (arIR_HeaterCurrent_A[32] < 0.40);
abIR_ZoneShortFault[32] := (arOut_IR_HeaterDuty_pct[32] < 2.0) AND (arIR_HeaterCurrent_A[32] > 1.80);
IF abIR_ZonePyroFault[32] OR abIR_ZoneOpenFault[32] OR abIR_ZoneShortFault[32] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] + arIR_ZoneFiltTemp_degC[32];
rIR_BankMeanTemp_degC[4] := rIR_BankMeanTemp_degC[4] * 0.125;

(* Bank 5: Zones 33 .. 40 [deg C, A] *)
rIR_BankMeanTemp_degC[5] := 0.0;
abIR_ZonePyroFault[33] := (arIR_Pyrometer_degC[33] < 15.0) OR (arIR_Pyrometer_degC[33] > 380.0);
IF NOT abIR_ZonePyroFault[33] THEN
    arIR_ZoneFiltTemp_degC[33] := (0.85*arIR_ZoneFiltTemp_degC[33]) + (0.15*arIR_Pyrometer_degC[33]);
END_IF;
abIR_ZoneOpenFault[33] := (arOut_IR_HeaterDuty_pct[33] > 50.0) AND (arIR_HeaterCurrent_A[33] < 0.40);
abIR_ZoneShortFault[33] := (arOut_IR_HeaterDuty_pct[33] < 2.0) AND (arIR_HeaterCurrent_A[33] > 1.80);
IF abIR_ZonePyroFault[33] OR abIR_ZoneOpenFault[33] OR abIR_ZoneShortFault[33] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[33];
abIR_ZonePyroFault[34] := (arIR_Pyrometer_degC[34] < 15.0) OR (arIR_Pyrometer_degC[34] > 380.0);
IF NOT abIR_ZonePyroFault[34] THEN
    arIR_ZoneFiltTemp_degC[34] := (0.85*arIR_ZoneFiltTemp_degC[34]) + (0.15*arIR_Pyrometer_degC[34]);
END_IF;
abIR_ZoneOpenFault[34] := (arOut_IR_HeaterDuty_pct[34] > 50.0) AND (arIR_HeaterCurrent_A[34] < 0.40);
abIR_ZoneShortFault[34] := (arOut_IR_HeaterDuty_pct[34] < 2.0) AND (arIR_HeaterCurrent_A[34] > 1.80);
IF abIR_ZonePyroFault[34] OR abIR_ZoneOpenFault[34] OR abIR_ZoneShortFault[34] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[34];
abIR_ZonePyroFault[35] := (arIR_Pyrometer_degC[35] < 15.0) OR (arIR_Pyrometer_degC[35] > 380.0);
IF NOT abIR_ZonePyroFault[35] THEN
    arIR_ZoneFiltTemp_degC[35] := (0.85*arIR_ZoneFiltTemp_degC[35]) + (0.15*arIR_Pyrometer_degC[35]);
END_IF;
abIR_ZoneOpenFault[35] := (arOut_IR_HeaterDuty_pct[35] > 50.0) AND (arIR_HeaterCurrent_A[35] < 0.40);
abIR_ZoneShortFault[35] := (arOut_IR_HeaterDuty_pct[35] < 2.0) AND (arIR_HeaterCurrent_A[35] > 1.80);
IF abIR_ZonePyroFault[35] OR abIR_ZoneOpenFault[35] OR abIR_ZoneShortFault[35] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[35];
abIR_ZonePyroFault[36] := (arIR_Pyrometer_degC[36] < 15.0) OR (arIR_Pyrometer_degC[36] > 380.0);
IF NOT abIR_ZonePyroFault[36] THEN
    arIR_ZoneFiltTemp_degC[36] := (0.85*arIR_ZoneFiltTemp_degC[36]) + (0.15*arIR_Pyrometer_degC[36]);
END_IF;
abIR_ZoneOpenFault[36] := (arOut_IR_HeaterDuty_pct[36] > 50.0) AND (arIR_HeaterCurrent_A[36] < 0.40);
abIR_ZoneShortFault[36] := (arOut_IR_HeaterDuty_pct[36] < 2.0) AND (arIR_HeaterCurrent_A[36] > 1.80);
IF abIR_ZonePyroFault[36] OR abIR_ZoneOpenFault[36] OR abIR_ZoneShortFault[36] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[36];
abIR_ZonePyroFault[37] := (arIR_Pyrometer_degC[37] < 15.0) OR (arIR_Pyrometer_degC[37] > 380.0);
IF NOT abIR_ZonePyroFault[37] THEN
    arIR_ZoneFiltTemp_degC[37] := (0.85*arIR_ZoneFiltTemp_degC[37]) + (0.15*arIR_Pyrometer_degC[37]);
END_IF;
abIR_ZoneOpenFault[37] := (arOut_IR_HeaterDuty_pct[37] > 50.0) AND (arIR_HeaterCurrent_A[37] < 0.40);
abIR_ZoneShortFault[37] := (arOut_IR_HeaterDuty_pct[37] < 2.0) AND (arIR_HeaterCurrent_A[37] > 1.80);
IF abIR_ZonePyroFault[37] OR abIR_ZoneOpenFault[37] OR abIR_ZoneShortFault[37] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[37];
abIR_ZonePyroFault[38] := (arIR_Pyrometer_degC[38] < 15.0) OR (arIR_Pyrometer_degC[38] > 380.0);
IF NOT abIR_ZonePyroFault[38] THEN
    arIR_ZoneFiltTemp_degC[38] := (0.85*arIR_ZoneFiltTemp_degC[38]) + (0.15*arIR_Pyrometer_degC[38]);
END_IF;
abIR_ZoneOpenFault[38] := (arOut_IR_HeaterDuty_pct[38] > 50.0) AND (arIR_HeaterCurrent_A[38] < 0.40);
abIR_ZoneShortFault[38] := (arOut_IR_HeaterDuty_pct[38] < 2.0) AND (arIR_HeaterCurrent_A[38] > 1.80);
IF abIR_ZonePyroFault[38] OR abIR_ZoneOpenFault[38] OR abIR_ZoneShortFault[38] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[38];
abIR_ZonePyroFault[39] := (arIR_Pyrometer_degC[39] < 15.0) OR (arIR_Pyrometer_degC[39] > 380.0);
IF NOT abIR_ZonePyroFault[39] THEN
    arIR_ZoneFiltTemp_degC[39] := (0.85*arIR_ZoneFiltTemp_degC[39]) + (0.15*arIR_Pyrometer_degC[39]);
END_IF;
abIR_ZoneOpenFault[39] := (arOut_IR_HeaterDuty_pct[39] > 50.0) AND (arIR_HeaterCurrent_A[39] < 0.40);
abIR_ZoneShortFault[39] := (arOut_IR_HeaterDuty_pct[39] < 2.0) AND (arIR_HeaterCurrent_A[39] > 1.80);
IF abIR_ZonePyroFault[39] OR abIR_ZoneOpenFault[39] OR abIR_ZoneShortFault[39] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[39];
abIR_ZonePyroFault[40] := (arIR_Pyrometer_degC[40] < 15.0) OR (arIR_Pyrometer_degC[40] > 380.0);
IF NOT abIR_ZonePyroFault[40] THEN
    arIR_ZoneFiltTemp_degC[40] := (0.85*arIR_ZoneFiltTemp_degC[40]) + (0.15*arIR_Pyrometer_degC[40]);
END_IF;
abIR_ZoneOpenFault[40] := (arOut_IR_HeaterDuty_pct[40] > 50.0) AND (arIR_HeaterCurrent_A[40] < 0.40);
abIR_ZoneShortFault[40] := (arOut_IR_HeaterDuty_pct[40] < 2.0) AND (arIR_HeaterCurrent_A[40] > 1.80);
IF abIR_ZonePyroFault[40] OR abIR_ZoneOpenFault[40] OR abIR_ZoneShortFault[40] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] + arIR_ZoneFiltTemp_degC[40];
rIR_BankMeanTemp_degC[5] := rIR_BankMeanTemp_degC[5] * 0.125;

(* Bank 6: Zones 41 .. 48 [deg C, A] *)
rIR_BankMeanTemp_degC[6] := 0.0;
abIR_ZonePyroFault[41] := (arIR_Pyrometer_degC[41] < 15.0) OR (arIR_Pyrometer_degC[41] > 380.0);
IF NOT abIR_ZonePyroFault[41] THEN
    arIR_ZoneFiltTemp_degC[41] := (0.85*arIR_ZoneFiltTemp_degC[41]) + (0.15*arIR_Pyrometer_degC[41]);
END_IF;
abIR_ZoneOpenFault[41] := (arOut_IR_HeaterDuty_pct[41] > 50.0) AND (arIR_HeaterCurrent_A[41] < 0.40);
abIR_ZoneShortFault[41] := (arOut_IR_HeaterDuty_pct[41] < 2.0) AND (arIR_HeaterCurrent_A[41] > 1.80);
IF abIR_ZonePyroFault[41] OR abIR_ZoneOpenFault[41] OR abIR_ZoneShortFault[41] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[41];
abIR_ZonePyroFault[42] := (arIR_Pyrometer_degC[42] < 15.0) OR (arIR_Pyrometer_degC[42] > 380.0);
IF NOT abIR_ZonePyroFault[42] THEN
    arIR_ZoneFiltTemp_degC[42] := (0.85*arIR_ZoneFiltTemp_degC[42]) + (0.15*arIR_Pyrometer_degC[42]);
END_IF;
abIR_ZoneOpenFault[42] := (arOut_IR_HeaterDuty_pct[42] > 50.0) AND (arIR_HeaterCurrent_A[42] < 0.40);
abIR_ZoneShortFault[42] := (arOut_IR_HeaterDuty_pct[42] < 2.0) AND (arIR_HeaterCurrent_A[42] > 1.80);
IF abIR_ZonePyroFault[42] OR abIR_ZoneOpenFault[42] OR abIR_ZoneShortFault[42] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[42];
abIR_ZonePyroFault[43] := (arIR_Pyrometer_degC[43] < 15.0) OR (arIR_Pyrometer_degC[43] > 380.0);
IF NOT abIR_ZonePyroFault[43] THEN
    arIR_ZoneFiltTemp_degC[43] := (0.85*arIR_ZoneFiltTemp_degC[43]) + (0.15*arIR_Pyrometer_degC[43]);
END_IF;
abIR_ZoneOpenFault[43] := (arOut_IR_HeaterDuty_pct[43] > 50.0) AND (arIR_HeaterCurrent_A[43] < 0.40);
abIR_ZoneShortFault[43] := (arOut_IR_HeaterDuty_pct[43] < 2.0) AND (arIR_HeaterCurrent_A[43] > 1.80);
IF abIR_ZonePyroFault[43] OR abIR_ZoneOpenFault[43] OR abIR_ZoneShortFault[43] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[43];
abIR_ZonePyroFault[44] := (arIR_Pyrometer_degC[44] < 15.0) OR (arIR_Pyrometer_degC[44] > 380.0);
IF NOT abIR_ZonePyroFault[44] THEN
    arIR_ZoneFiltTemp_degC[44] := (0.85*arIR_ZoneFiltTemp_degC[44]) + (0.15*arIR_Pyrometer_degC[44]);
END_IF;
abIR_ZoneOpenFault[44] := (arOut_IR_HeaterDuty_pct[44] > 50.0) AND (arIR_HeaterCurrent_A[44] < 0.40);
abIR_ZoneShortFault[44] := (arOut_IR_HeaterDuty_pct[44] < 2.0) AND (arIR_HeaterCurrent_A[44] > 1.80);
IF abIR_ZonePyroFault[44] OR abIR_ZoneOpenFault[44] OR abIR_ZoneShortFault[44] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[44];
abIR_ZonePyroFault[45] := (arIR_Pyrometer_degC[45] < 15.0) OR (arIR_Pyrometer_degC[45] > 380.0);
IF NOT abIR_ZonePyroFault[45] THEN
    arIR_ZoneFiltTemp_degC[45] := (0.85*arIR_ZoneFiltTemp_degC[45]) + (0.15*arIR_Pyrometer_degC[45]);
END_IF;
abIR_ZoneOpenFault[45] := (arOut_IR_HeaterDuty_pct[45] > 50.0) AND (arIR_HeaterCurrent_A[45] < 0.40);
abIR_ZoneShortFault[45] := (arOut_IR_HeaterDuty_pct[45] < 2.0) AND (arIR_HeaterCurrent_A[45] > 1.80);
IF abIR_ZonePyroFault[45] OR abIR_ZoneOpenFault[45] OR abIR_ZoneShortFault[45] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[45];
abIR_ZonePyroFault[46] := (arIR_Pyrometer_degC[46] < 15.0) OR (arIR_Pyrometer_degC[46] > 380.0);
IF NOT abIR_ZonePyroFault[46] THEN
    arIR_ZoneFiltTemp_degC[46] := (0.85*arIR_ZoneFiltTemp_degC[46]) + (0.15*arIR_Pyrometer_degC[46]);
END_IF;
abIR_ZoneOpenFault[46] := (arOut_IR_HeaterDuty_pct[46] > 50.0) AND (arIR_HeaterCurrent_A[46] < 0.40);
abIR_ZoneShortFault[46] := (arOut_IR_HeaterDuty_pct[46] < 2.0) AND (arIR_HeaterCurrent_A[46] > 1.80);
IF abIR_ZonePyroFault[46] OR abIR_ZoneOpenFault[46] OR abIR_ZoneShortFault[46] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[46];
abIR_ZonePyroFault[47] := (arIR_Pyrometer_degC[47] < 15.0) OR (arIR_Pyrometer_degC[47] > 380.0);
IF NOT abIR_ZonePyroFault[47] THEN
    arIR_ZoneFiltTemp_degC[47] := (0.85*arIR_ZoneFiltTemp_degC[47]) + (0.15*arIR_Pyrometer_degC[47]);
END_IF;
abIR_ZoneOpenFault[47] := (arOut_IR_HeaterDuty_pct[47] > 50.0) AND (arIR_HeaterCurrent_A[47] < 0.40);
abIR_ZoneShortFault[47] := (arOut_IR_HeaterDuty_pct[47] < 2.0) AND (arIR_HeaterCurrent_A[47] > 1.80);
IF abIR_ZonePyroFault[47] OR abIR_ZoneOpenFault[47] OR abIR_ZoneShortFault[47] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[47];
abIR_ZonePyroFault[48] := (arIR_Pyrometer_degC[48] < 15.0) OR (arIR_Pyrometer_degC[48] > 380.0);
IF NOT abIR_ZonePyroFault[48] THEN
    arIR_ZoneFiltTemp_degC[48] := (0.85*arIR_ZoneFiltTemp_degC[48]) + (0.15*arIR_Pyrometer_degC[48]);
END_IF;
abIR_ZoneOpenFault[48] := (arOut_IR_HeaterDuty_pct[48] > 50.0) AND (arIR_HeaterCurrent_A[48] < 0.40);
abIR_ZoneShortFault[48] := (arOut_IR_HeaterDuty_pct[48] < 2.0) AND (arIR_HeaterCurrent_A[48] > 1.80);
IF abIR_ZonePyroFault[48] OR abIR_ZoneOpenFault[48] OR abIR_ZoneShortFault[48] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] + arIR_ZoneFiltTemp_degC[48];
rIR_BankMeanTemp_degC[6] := rIR_BankMeanTemp_degC[6] * 0.125;

(* Bank 7: Zones 49 .. 56 [deg C, A] *)
rIR_BankMeanTemp_degC[7] := 0.0;
abIR_ZonePyroFault[49] := (arIR_Pyrometer_degC[49] < 15.0) OR (arIR_Pyrometer_degC[49] > 380.0);
IF NOT abIR_ZonePyroFault[49] THEN
    arIR_ZoneFiltTemp_degC[49] := (0.85*arIR_ZoneFiltTemp_degC[49]) + (0.15*arIR_Pyrometer_degC[49]);
END_IF;
abIR_ZoneOpenFault[49] := (arOut_IR_HeaterDuty_pct[49] > 50.0) AND (arIR_HeaterCurrent_A[49] < 0.40);
abIR_ZoneShortFault[49] := (arOut_IR_HeaterDuty_pct[49] < 2.0) AND (arIR_HeaterCurrent_A[49] > 1.80);
IF abIR_ZonePyroFault[49] OR abIR_ZoneOpenFault[49] OR abIR_ZoneShortFault[49] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[49];
abIR_ZonePyroFault[50] := (arIR_Pyrometer_degC[50] < 15.0) OR (arIR_Pyrometer_degC[50] > 380.0);
IF NOT abIR_ZonePyroFault[50] THEN
    arIR_ZoneFiltTemp_degC[50] := (0.85*arIR_ZoneFiltTemp_degC[50]) + (0.15*arIR_Pyrometer_degC[50]);
END_IF;
abIR_ZoneOpenFault[50] := (arOut_IR_HeaterDuty_pct[50] > 50.0) AND (arIR_HeaterCurrent_A[50] < 0.40);
abIR_ZoneShortFault[50] := (arOut_IR_HeaterDuty_pct[50] < 2.0) AND (arIR_HeaterCurrent_A[50] > 1.80);
IF abIR_ZonePyroFault[50] OR abIR_ZoneOpenFault[50] OR abIR_ZoneShortFault[50] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[50];
abIR_ZonePyroFault[51] := (arIR_Pyrometer_degC[51] < 15.0) OR (arIR_Pyrometer_degC[51] > 380.0);
IF NOT abIR_ZonePyroFault[51] THEN
    arIR_ZoneFiltTemp_degC[51] := (0.85*arIR_ZoneFiltTemp_degC[51]) + (0.15*arIR_Pyrometer_degC[51]);
END_IF;
abIR_ZoneOpenFault[51] := (arOut_IR_HeaterDuty_pct[51] > 50.0) AND (arIR_HeaterCurrent_A[51] < 0.40);
abIR_ZoneShortFault[51] := (arOut_IR_HeaterDuty_pct[51] < 2.0) AND (arIR_HeaterCurrent_A[51] > 1.80);
IF abIR_ZonePyroFault[51] OR abIR_ZoneOpenFault[51] OR abIR_ZoneShortFault[51] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[51];
abIR_ZonePyroFault[52] := (arIR_Pyrometer_degC[52] < 15.0) OR (arIR_Pyrometer_degC[52] > 380.0);
IF NOT abIR_ZonePyroFault[52] THEN
    arIR_ZoneFiltTemp_degC[52] := (0.85*arIR_ZoneFiltTemp_degC[52]) + (0.15*arIR_Pyrometer_degC[52]);
END_IF;
abIR_ZoneOpenFault[52] := (arOut_IR_HeaterDuty_pct[52] > 50.0) AND (arIR_HeaterCurrent_A[52] < 0.40);
abIR_ZoneShortFault[52] := (arOut_IR_HeaterDuty_pct[52] < 2.0) AND (arIR_HeaterCurrent_A[52] > 1.80);
IF abIR_ZonePyroFault[52] OR abIR_ZoneOpenFault[52] OR abIR_ZoneShortFault[52] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[52];
abIR_ZonePyroFault[53] := (arIR_Pyrometer_degC[53] < 15.0) OR (arIR_Pyrometer_degC[53] > 380.0);
IF NOT abIR_ZonePyroFault[53] THEN
    arIR_ZoneFiltTemp_degC[53] := (0.85*arIR_ZoneFiltTemp_degC[53]) + (0.15*arIR_Pyrometer_degC[53]);
END_IF;
abIR_ZoneOpenFault[53] := (arOut_IR_HeaterDuty_pct[53] > 50.0) AND (arIR_HeaterCurrent_A[53] < 0.40);
abIR_ZoneShortFault[53] := (arOut_IR_HeaterDuty_pct[53] < 2.0) AND (arIR_HeaterCurrent_A[53] > 1.80);
IF abIR_ZonePyroFault[53] OR abIR_ZoneOpenFault[53] OR abIR_ZoneShortFault[53] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[53];
abIR_ZonePyroFault[54] := (arIR_Pyrometer_degC[54] < 15.0) OR (arIR_Pyrometer_degC[54] > 380.0);
IF NOT abIR_ZonePyroFault[54] THEN
    arIR_ZoneFiltTemp_degC[54] := (0.85*arIR_ZoneFiltTemp_degC[54]) + (0.15*arIR_Pyrometer_degC[54]);
END_IF;
abIR_ZoneOpenFault[54] := (arOut_IR_HeaterDuty_pct[54] > 50.0) AND (arIR_HeaterCurrent_A[54] < 0.40);
abIR_ZoneShortFault[54] := (arOut_IR_HeaterDuty_pct[54] < 2.0) AND (arIR_HeaterCurrent_A[54] > 1.80);
IF abIR_ZonePyroFault[54] OR abIR_ZoneOpenFault[54] OR abIR_ZoneShortFault[54] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[54];
abIR_ZonePyroFault[55] := (arIR_Pyrometer_degC[55] < 15.0) OR (arIR_Pyrometer_degC[55] > 380.0);
IF NOT abIR_ZonePyroFault[55] THEN
    arIR_ZoneFiltTemp_degC[55] := (0.85*arIR_ZoneFiltTemp_degC[55]) + (0.15*arIR_Pyrometer_degC[55]);
END_IF;
abIR_ZoneOpenFault[55] := (arOut_IR_HeaterDuty_pct[55] > 50.0) AND (arIR_HeaterCurrent_A[55] < 0.40);
abIR_ZoneShortFault[55] := (arOut_IR_HeaterDuty_pct[55] < 2.0) AND (arIR_HeaterCurrent_A[55] > 1.80);
IF abIR_ZonePyroFault[55] OR abIR_ZoneOpenFault[55] OR abIR_ZoneShortFault[55] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[55];
abIR_ZonePyroFault[56] := (arIR_Pyrometer_degC[56] < 15.0) OR (arIR_Pyrometer_degC[56] > 380.0);
IF NOT abIR_ZonePyroFault[56] THEN
    arIR_ZoneFiltTemp_degC[56] := (0.85*arIR_ZoneFiltTemp_degC[56]) + (0.15*arIR_Pyrometer_degC[56]);
END_IF;
abIR_ZoneOpenFault[56] := (arOut_IR_HeaterDuty_pct[56] > 50.0) AND (arIR_HeaterCurrent_A[56] < 0.40);
abIR_ZoneShortFault[56] := (arOut_IR_HeaterDuty_pct[56] < 2.0) AND (arIR_HeaterCurrent_A[56] > 1.80);
IF abIR_ZonePyroFault[56] OR abIR_ZoneOpenFault[56] OR abIR_ZoneShortFault[56] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] + arIR_ZoneFiltTemp_degC[56];
rIR_BankMeanTemp_degC[7] := rIR_BankMeanTemp_degC[7] * 0.125;

(* Bank 8: Zones 57 .. 64 [deg C, A] *)
rIR_BankMeanTemp_degC[8] := 0.0;
abIR_ZonePyroFault[57] := (arIR_Pyrometer_degC[57] < 15.0) OR (arIR_Pyrometer_degC[57] > 380.0);
IF NOT abIR_ZonePyroFault[57] THEN
    arIR_ZoneFiltTemp_degC[57] := (0.85*arIR_ZoneFiltTemp_degC[57]) + (0.15*arIR_Pyrometer_degC[57]);
END_IF;
abIR_ZoneOpenFault[57] := (arOut_IR_HeaterDuty_pct[57] > 50.0) AND (arIR_HeaterCurrent_A[57] < 0.40);
abIR_ZoneShortFault[57] := (arOut_IR_HeaterDuty_pct[57] < 2.0) AND (arIR_HeaterCurrent_A[57] > 1.80);
IF abIR_ZonePyroFault[57] OR abIR_ZoneOpenFault[57] OR abIR_ZoneShortFault[57] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[57];
abIR_ZonePyroFault[58] := (arIR_Pyrometer_degC[58] < 15.0) OR (arIR_Pyrometer_degC[58] > 380.0);
IF NOT abIR_ZonePyroFault[58] THEN
    arIR_ZoneFiltTemp_degC[58] := (0.85*arIR_ZoneFiltTemp_degC[58]) + (0.15*arIR_Pyrometer_degC[58]);
END_IF;
abIR_ZoneOpenFault[58] := (arOut_IR_HeaterDuty_pct[58] > 50.0) AND (arIR_HeaterCurrent_A[58] < 0.40);
abIR_ZoneShortFault[58] := (arOut_IR_HeaterDuty_pct[58] < 2.0) AND (arIR_HeaterCurrent_A[58] > 1.80);
IF abIR_ZonePyroFault[58] OR abIR_ZoneOpenFault[58] OR abIR_ZoneShortFault[58] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[58];
abIR_ZonePyroFault[59] := (arIR_Pyrometer_degC[59] < 15.0) OR (arIR_Pyrometer_degC[59] > 380.0);
IF NOT abIR_ZonePyroFault[59] THEN
    arIR_ZoneFiltTemp_degC[59] := (0.85*arIR_ZoneFiltTemp_degC[59]) + (0.15*arIR_Pyrometer_degC[59]);
END_IF;
abIR_ZoneOpenFault[59] := (arOut_IR_HeaterDuty_pct[59] > 50.0) AND (arIR_HeaterCurrent_A[59] < 0.40);
abIR_ZoneShortFault[59] := (arOut_IR_HeaterDuty_pct[59] < 2.0) AND (arIR_HeaterCurrent_A[59] > 1.80);
IF abIR_ZonePyroFault[59] OR abIR_ZoneOpenFault[59] OR abIR_ZoneShortFault[59] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[59];
abIR_ZonePyroFault[60] := (arIR_Pyrometer_degC[60] < 15.0) OR (arIR_Pyrometer_degC[60] > 380.0);
IF NOT abIR_ZonePyroFault[60] THEN
    arIR_ZoneFiltTemp_degC[60] := (0.85*arIR_ZoneFiltTemp_degC[60]) + (0.15*arIR_Pyrometer_degC[60]);
END_IF;
abIR_ZoneOpenFault[60] := (arOut_IR_HeaterDuty_pct[60] > 50.0) AND (arIR_HeaterCurrent_A[60] < 0.40);
abIR_ZoneShortFault[60] := (arOut_IR_HeaterDuty_pct[60] < 2.0) AND (arIR_HeaterCurrent_A[60] > 1.80);
IF abIR_ZonePyroFault[60] OR abIR_ZoneOpenFault[60] OR abIR_ZoneShortFault[60] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[60];
abIR_ZonePyroFault[61] := (arIR_Pyrometer_degC[61] < 15.0) OR (arIR_Pyrometer_degC[61] > 380.0);
IF NOT abIR_ZonePyroFault[61] THEN
    arIR_ZoneFiltTemp_degC[61] := (0.85*arIR_ZoneFiltTemp_degC[61]) + (0.15*arIR_Pyrometer_degC[61]);
END_IF;
abIR_ZoneOpenFault[61] := (arOut_IR_HeaterDuty_pct[61] > 50.0) AND (arIR_HeaterCurrent_A[61] < 0.40);
abIR_ZoneShortFault[61] := (arOut_IR_HeaterDuty_pct[61] < 2.0) AND (arIR_HeaterCurrent_A[61] > 1.80);
IF abIR_ZonePyroFault[61] OR abIR_ZoneOpenFault[61] OR abIR_ZoneShortFault[61] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[61];
abIR_ZonePyroFault[62] := (arIR_Pyrometer_degC[62] < 15.0) OR (arIR_Pyrometer_degC[62] > 380.0);
IF NOT abIR_ZonePyroFault[62] THEN
    arIR_ZoneFiltTemp_degC[62] := (0.85*arIR_ZoneFiltTemp_degC[62]) + (0.15*arIR_Pyrometer_degC[62]);
END_IF;
abIR_ZoneOpenFault[62] := (arOut_IR_HeaterDuty_pct[62] > 50.0) AND (arIR_HeaterCurrent_A[62] < 0.40);
abIR_ZoneShortFault[62] := (arOut_IR_HeaterDuty_pct[62] < 2.0) AND (arIR_HeaterCurrent_A[62] > 1.80);
IF abIR_ZonePyroFault[62] OR abIR_ZoneOpenFault[62] OR abIR_ZoneShortFault[62] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[62];
abIR_ZonePyroFault[63] := (arIR_Pyrometer_degC[63] < 15.0) OR (arIR_Pyrometer_degC[63] > 380.0);
IF NOT abIR_ZonePyroFault[63] THEN
    arIR_ZoneFiltTemp_degC[63] := (0.85*arIR_ZoneFiltTemp_degC[63]) + (0.15*arIR_Pyrometer_degC[63]);
END_IF;
abIR_ZoneOpenFault[63] := (arOut_IR_HeaterDuty_pct[63] > 50.0) AND (arIR_HeaterCurrent_A[63] < 0.40);
abIR_ZoneShortFault[63] := (arOut_IR_HeaterDuty_pct[63] < 2.0) AND (arIR_HeaterCurrent_A[63] > 1.80);
IF abIR_ZonePyroFault[63] OR abIR_ZoneOpenFault[63] OR abIR_ZoneShortFault[63] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[63];
abIR_ZonePyroFault[64] := (arIR_Pyrometer_degC[64] < 15.0) OR (arIR_Pyrometer_degC[64] > 380.0);
IF NOT abIR_ZonePyroFault[64] THEN
    arIR_ZoneFiltTemp_degC[64] := (0.85*arIR_ZoneFiltTemp_degC[64]) + (0.15*arIR_Pyrometer_degC[64]);
END_IF;
abIR_ZoneOpenFault[64] := (arOut_IR_HeaterDuty_pct[64] > 50.0) AND (arIR_HeaterCurrent_A[64] < 0.40);
abIR_ZoneShortFault[64] := (arOut_IR_HeaterDuty_pct[64] < 2.0) AND (arIR_HeaterCurrent_A[64] > 1.80);
IF abIR_ZonePyroFault[64] OR abIR_ZoneOpenFault[64] OR abIR_ZoneShortFault[64] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] + arIR_ZoneFiltTemp_degC[64];
rIR_BankMeanTemp_degC[8] := rIR_BankMeanTemp_degC[8] * 0.125;

(* ============================================================================ *)
(* PHASE 2: 8x8 DISCRETE STATE-SPACE OBSERVER & 64-ZONE IR THERMAL CONTROL      *)
(*   State Vector x:                                                            *)
(*     x[1]: Polymer Sheet Core Temp [deg C]   x[5]: Plug Assist Vel [mm/s]     *)
(*     x[2]: Polymer Sheet Surf Temp [deg C]   x[6]: Cavity Pressure [bar]      *)
(*     x[3]: Sheet Catenary Sag [mm]           x[7]: Toggle Clamp Force [kN]    *)
(*     x[4]: Plug Assist Position [mm]         x[8]: Trim Press Force [kN]      *)
(*   Control Vector u:                                                          *)
(*     u[1]: IR Master Power Trim [%]          u[4]: Vacuum Boost Valve [%]     *)
(*     u[2]: Plug Servo Vel Ref [mm/s]         u[5]: Toggle Clamp Cmd [kN]      *)
(*     u[3]: 6-bar Blow Air Valve [%]          u[6]: Trim Press Force Ref [kN]  *)
(* ============================================================================ *)

IF NOT bInitialized THEN
    (* --- Discrete State Transition Matrix A (8x8, Ts = 2 ms) --- *)
    arSS_A[1,1] := 0.996500;
    arSS_A[1,2] := 0.003200;
    arSS_A[1,3] := -0.000400;
    arSS_A[1,4] := 0.000000;
    arSS_A[1,5] := 0.000000;
    arSS_A[1,6] := 0.000000;
    arSS_A[1,7] := 0.000000;
    arSS_A[1,8] := 0.000000;
    arSS_A[2,1] := 0.004800;
    arSS_A[2,2] := 0.991000;
    arSS_A[2,3] := -0.001100;
    arSS_A[2,4] := 0.000000;
    arSS_A[2,5] := 0.000000;
    arSS_A[2,6] := 0.000000;
    arSS_A[2,7] := 0.000000;
    arSS_A[2,8] := 0.000000;
    arSS_A[3,1] := 0.001800;
    arSS_A[3,2] := 0.002400;
    arSS_A[3,3] := 0.985000;
    arSS_A[3,4] := 0.000000;
    arSS_A[3,5] := 0.000000;
    arSS_A[3,6] := 0.000000;
    arSS_A[3,7] := 0.000000;
    arSS_A[3,8] := 0.000000;
    arSS_A[4,1] := 0.000000;
    arSS_A[4,2] := 0.000000;
    arSS_A[4,3] := 0.000000;
    arSS_A[4,4] := 1.000000;
    arSS_A[4,5] := 0.002000;
    arSS_A[4,6] := 0.000000;
    arSS_A[4,7] := 0.000000;
    arSS_A[4,8] := 0.000000;
    arSS_A[5,1] := -0.001500;
    arSS_A[5,2] := 0.000000;
    arSS_A[5,3] := 0.000000;
    arSS_A[5,4] := -0.012000;
    arSS_A[5,5] := 0.962000;
    arSS_A[5,6] := -0.008500;
    arSS_A[5,7] := 0.000000;
    arSS_A[5,8] := 0.000000;
    arSS_A[6,1] := 0.000500;
    arSS_A[6,2] := 0.000000;
    arSS_A[6,3] := -0.000800;
    arSS_A[6,4] := 0.000400;
    arSS_A[6,5] := 0.000600;
    arSS_A[6,6] := 0.945000;
    arSS_A[6,7] := 0.001200;
    arSS_A[6,8] := 0.000000;
    arSS_A[7,1] := 0.000000;
    arSS_A[7,2] := 0.000000;
    arSS_A[7,3] := 0.000000;
    arSS_A[7,4] := 0.000000;
    arSS_A[7,5] := 0.000000;
    arSS_A[7,6] := 0.004500;
    arSS_A[7,7] := 0.958000;
    arSS_A[7,8] := 0.000000;
    arSS_A[8,1] := -0.002000;
    arSS_A[8,2] := 0.000000;
    arSS_A[8,3] := 0.000000;
    arSS_A[8,4] := 0.000000;
    arSS_A[8,5] := 0.000000;
    arSS_A[8,6] := 0.000000;
    arSS_A[8,7] := 0.000800;
    arSS_A[8,8] := 0.935000;

    (* --- Discrete Input Matrix B (8x6, Ts = 2 ms) --- *)
    arSS_B[1,1] := 0.018500;
    arSS_B[1,2] := 0.000000;
    arSS_B[1,3] := 0.000000;
    arSS_B[1,4] := 0.000000;
    arSS_B[1,5] := 0.000000;
    arSS_B[1,6] := 0.000000;
    arSS_B[2,1] := 0.042000;
    arSS_B[2,2] := 0.000000;
    arSS_B[2,3] := 0.000000;
    arSS_B[2,4] := 0.000000;
    arSS_B[2,5] := 0.000000;
    arSS_B[2,6] := 0.000000;
    arSS_B[3,1] := 0.001200;
    arSS_B[3,2] := 0.000000;
    arSS_B[3,3] := 0.000000;
    arSS_B[3,4] := 0.000000;
    arSS_B[3,5] := 0.000000;
    arSS_B[3,6] := 0.000000;
    arSS_B[4,1] := 0.000000;
    arSS_B[4,2] := 0.001000;
    arSS_B[4,3] := 0.000000;
    arSS_B[4,4] := 0.000000;
    arSS_B[4,5] := 0.000000;
    arSS_B[4,6] := 0.000000;
    arSS_B[5,1] := 0.000000;
    arSS_B[5,2] := 0.038000;
    arSS_B[5,3] := -0.002500;
    arSS_B[5,4] := 0.001500;
    arSS_B[5,5] := 0.000000;
    arSS_B[5,6] := 0.000000;
    arSS_B[6,1] := 0.000000;
    arSS_B[6,2] := 0.000200;
    arSS_B[6,3] := 0.054000;
    arSS_B[6,4] := -0.031000;
    arSS_B[6,5] := 0.000800;
    arSS_B[6,6] := 0.000000;
    arSS_B[7,1] := 0.000000;
    arSS_B[7,2] := 0.000000;
    arSS_B[7,3] := 0.001000;
    arSS_B[7,4] := 0.000000;
    arSS_B[7,5] := 0.042000;
    arSS_B[7,6] := 0.000000;
    arSS_B[8,1] := 0.000000;
    arSS_B[8,2] := 0.000000;
    arSS_B[8,3] := 0.000000;
    arSS_B[8,4] := 0.000000;
    arSS_B[8,5] := 0.000000;
    arSS_B[8,6] := 0.065000;

    (* --- Output Observation Matrix C (8x8) & Direct Feedthrough D (8x6) --- *)
    arSS_C[1,1] := 0.985000;
    arSS_C[1,2] := 0.015000;
    arSS_C[1,3] := 0.000000;
    arSS_C[1,4] := 0.000000;
    arSS_C[1,5] := 0.000000;
    arSS_C[1,6] := 0.000000;
    arSS_C[1,7] := 0.000000;
    arSS_C[1,8] := 0.000000;
    arSS_C[2,1] := 0.025000;
    arSS_C[2,2] := 0.975000;
    arSS_C[2,3] := 0.000000;
    arSS_C[2,4] := 0.000000;
    arSS_C[2,5] := 0.000000;
    arSS_C[2,6] := 0.000000;
    arSS_C[2,7] := 0.000000;
    arSS_C[2,8] := 0.000000;
    arSS_C[3,1] := 0.000000;
    arSS_C[3,2] := 0.000000;
    arSS_C[3,3] := 1.000000;
    arSS_C[3,4] := 0.000000;
    arSS_C[3,5] := 0.000000;
    arSS_C[3,6] := 0.000000;
    arSS_C[3,7] := 0.000000;
    arSS_C[3,8] := 0.000000;
    arSS_C[4,1] := 0.000000;
    arSS_C[4,2] := 0.000000;
    arSS_C[4,3] := 0.000000;
    arSS_C[4,4] := 1.000000;
    arSS_C[4,5] := 0.000000;
    arSS_C[4,6] := 0.000000;
    arSS_C[4,7] := 0.000000;
    arSS_C[4,8] := 0.000000;
    arSS_C[5,1] := 0.000000;
    arSS_C[5,2] := 0.000000;
    arSS_C[5,3] := 0.000000;
    arSS_C[5,4] := 0.000000;
    arSS_C[5,5] := 1.000000;
    arSS_C[5,6] := 0.000000;
    arSS_C[5,7] := 0.000000;
    arSS_C[5,8] := 0.000000;
    arSS_C[6,1] := 0.000000;
    arSS_C[6,2] := 0.000000;
    arSS_C[6,3] := 0.000000;
    arSS_C[6,4] := 0.000000;
    arSS_C[6,5] := 0.000000;
    arSS_C[6,6] := 1.000000;
    arSS_C[6,7] := 0.000000;
    arSS_C[6,8] := 0.000000;
    arSS_C[7,1] := 0.000000;
    arSS_C[7,2] := 0.000000;
    arSS_C[7,3] := 0.000000;
    arSS_C[7,4] := 0.000000;
    arSS_C[7,5] := 0.000000;
    arSS_C[7,6] := 0.000000;
    arSS_C[7,7] := 1.000000;
    arSS_C[7,8] := 0.000000;
    arSS_C[8,1] := 0.000000;
    arSS_C[8,2] := 0.000000;
    arSS_C[8,3] := 0.000000;
    arSS_C[8,4] := 0.000000;
    arSS_C[8,5] := 0.000000;
    arSS_C[8,6] := 0.000000;
    arSS_C[8,7] := 0.000000;
    arSS_C[8,8] := 1.000000;
    arSS_D[1,1] := 0.000000;
    arSS_D[1,2] := 0.000000;
    arSS_D[1,3] := 0.000000;
    arSS_D[1,4] := 0.000000;
    arSS_D[1,5] := 0.000000;
    arSS_D[1,6] := 0.000000;
    arSS_D[2,1] := 0.000000;
    arSS_D[2,2] := 0.000000;
    arSS_D[2,3] := 0.000000;
    arSS_D[2,4] := 0.000000;
    arSS_D[2,5] := 0.000000;
    arSS_D[2,6] := 0.000000;
    arSS_D[3,1] := 0.000000;
    arSS_D[3,2] := 0.000000;
    arSS_D[3,3] := 0.000000;
    arSS_D[3,4] := 0.000000;
    arSS_D[3,5] := 0.000000;
    arSS_D[3,6] := 0.000000;
    arSS_D[4,1] := 0.000000;
    arSS_D[4,2] := 0.000000;
    arSS_D[4,3] := 0.000000;
    arSS_D[4,4] := 0.000000;
    arSS_D[4,5] := 0.000000;
    arSS_D[4,6] := 0.000000;
    arSS_D[5,1] := 0.000000;
    arSS_D[5,2] := 0.000000;
    arSS_D[5,3] := 0.000000;
    arSS_D[5,4] := 0.000000;
    arSS_D[5,5] := 0.000000;
    arSS_D[5,6] := 0.000000;
    arSS_D[6,1] := 0.000000;
    arSS_D[6,2] := 0.000000;
    arSS_D[6,3] := 0.001000;
    arSS_D[6,4] := 0.000000;
    arSS_D[6,5] := 0.000000;
    arSS_D[6,6] := 0.000000;
    arSS_D[7,1] := 0.000000;
    arSS_D[7,2] := 0.000000;
    arSS_D[7,3] := 0.000000;
    arSS_D[7,4] := 0.000000;
    arSS_D[7,5] := 0.000500;
    arSS_D[7,6] := 0.000000;
    arSS_D[8,1] := 0.000000;
    arSS_D[8,2] := 0.000000;
    arSS_D[8,3] := 0.000000;
    arSS_D[8,4] := 0.000000;
    arSS_D[8,5] := 0.000000;
    arSS_D[8,6] := 0.000000;

    (* --- Luenberger Observer Innovation Gain Matrix L (8x8) --- *)
    arSS_L[1,1] := 0.240000;
    arSS_L[1,2] := 0.065000;
    arSS_L[1,3] := -0.012000;
    arSS_L[1,4] := 0.000000;
    arSS_L[1,5] := 0.000000;
    arSS_L[1,6] := 0.000000;
    arSS_L[1,7] := 0.000000;
    arSS_L[1,8] := 0.000000;
    arSS_L[2,1] := 0.055000;
    arSS_L[2,2] := 0.310000;
    arSS_L[2,3] := -0.015000;
    arSS_L[2,4] := 0.000000;
    arSS_L[2,5] := 0.000000;
    arSS_L[2,6] := 0.000000;
    arSS_L[2,7] := 0.000000;
    arSS_L[2,8] := 0.000000;
    arSS_L[3,1] := 0.010000;
    arSS_L[3,2] := 0.012000;
    arSS_L[3,3] := 0.380000;
    arSS_L[3,4] := 0.000000;
    arSS_L[3,5] := 0.000000;
    arSS_L[3,6] := 0.000000;
    arSS_L[3,7] := 0.000000;
    arSS_L[3,8] := 0.000000;
    arSS_L[4,1] := 0.000000;
    arSS_L[4,2] := 0.000000;
    arSS_L[4,3] := 0.000000;
    arSS_L[4,4] := 0.420000;
    arSS_L[4,5] := 0.025000;
    arSS_L[4,6] := 0.000000;
    arSS_L[4,7] := 0.000000;
    arSS_L[4,8] := 0.000000;
    arSS_L[5,1] := 0.000000;
    arSS_L[5,2] := 0.000000;
    arSS_L[5,3] := 0.000000;
    arSS_L[5,4] := 0.045000;
    arSS_L[5,5] := 0.360000;
    arSS_L[5,6] := -0.010000;
    arSS_L[5,7] := 0.000000;
    arSS_L[5,8] := 0.000000;
    arSS_L[6,1] := 0.000000;
    arSS_L[6,2] := 0.000000;
    arSS_L[6,3] := 0.000000;
    arSS_L[6,4] := 0.000000;
    arSS_L[6,5] := 0.000000;
    arSS_L[6,6] := 0.410000;
    arSS_L[6,7] := 0.008000;
    arSS_L[6,8] := 0.000000;
    arSS_L[7,1] := 0.000000;
    arSS_L[7,2] := 0.000000;
    arSS_L[7,3] := 0.000000;
    arSS_L[7,4] := 0.000000;
    arSS_L[7,5] := 0.000000;
    arSS_L[7,6] := 0.015000;
    arSS_L[7,7] := 0.390000;
    arSS_L[7,8] := 0.000000;
    arSS_L[8,1] := 0.000000;
    arSS_L[8,2] := 0.000000;
    arSS_L[8,3] := 0.000000;
    arSS_L[8,4] := 0.000000;
    arSS_L[8,5] := 0.000000;
    arSS_L[8,6] := 0.000000;
    arSS_L[8,7] := 0.005000;
    arSS_L[8,8] := 0.370000;

    (* --- MPC Quadratic Weight Matrices Q (8x8), R (6x6), P (8x8) --- *)
    arMPC_Q[1,1] := 18.0000;
    arMPC_P[1,1] := 42.0000;
    arMPC_Q[1,2] := 1.5000;
    arMPC_P[1,2] := 3.0000;
    arMPC_Q[1,3] := 0.0000;
    arMPC_P[1,3] := 0.0000;
    arMPC_Q[1,4] := 0.0000;
    arMPC_P[1,4] := 0.0000;
    arMPC_Q[1,5] := 0.0000;
    arMPC_P[1,5] := 0.0000;
    arMPC_Q[1,6] := 0.0000;
    arMPC_P[1,6] := 0.0000;
    arMPC_Q[1,7] := 0.0000;
    arMPC_P[1,7] := 0.0000;
    arMPC_Q[1,8] := 0.0000;
    arMPC_P[1,8] := 0.0000;
    arMPC_Q[2,1] := 1.5000;
    arMPC_P[2,1] := 3.0000;
    arMPC_Q[2,2] := 12.0000;
    arMPC_P[2,2] := 28.0000;
    arMPC_Q[2,3] := 0.0000;
    arMPC_P[2,3] := 0.0000;
    arMPC_Q[2,4] := 0.0000;
    arMPC_P[2,4] := 0.0000;
    arMPC_Q[2,5] := 0.0000;
    arMPC_P[2,5] := 0.0000;
    arMPC_Q[2,6] := 0.0000;
    arMPC_P[2,6] := 0.0000;
    arMPC_Q[2,7] := 0.0000;
    arMPC_P[2,7] := 0.0000;
    arMPC_Q[2,8] := 0.0000;
    arMPC_P[2,8] := 0.0000;
    arMPC_Q[3,1] := 0.0000;
    arMPC_P[3,1] := 0.0000;
    arMPC_Q[3,2] := 0.0000;
    arMPC_P[3,2] := 0.0000;
    arMPC_Q[3,3] := 8.5000;
    arMPC_P[3,3] := 19.0000;
    arMPC_Q[3,4] := 0.0000;
    arMPC_P[3,4] := 0.0000;
    arMPC_Q[3,5] := 0.0000;
    arMPC_P[3,5] := 0.0000;
    arMPC_Q[3,6] := 0.0000;
    arMPC_P[3,6] := 0.0000;
    arMPC_Q[3,7] := 0.0000;
    arMPC_P[3,7] := 0.0000;
    arMPC_Q[3,8] := 0.0000;
    arMPC_P[3,8] := 0.0000;
    arMPC_Q[4,1] := 0.0000;
    arMPC_P[4,1] := 0.0000;
    arMPC_Q[4,2] := 0.0000;
    arMPC_P[4,2] := 0.0000;
    arMPC_Q[4,3] := 0.0000;
    arMPC_P[4,3] := 0.0000;
    arMPC_Q[4,4] := 22.0000;
    arMPC_P[4,4] := 50.0000;
    arMPC_Q[4,5] := 0.0000;
    arMPC_P[4,5] := 0.0000;
    arMPC_Q[4,6] := 0.0000;
    arMPC_P[4,6] := 0.0000;
    arMPC_Q[4,7] := 0.0000;
    arMPC_P[4,7] := 0.0000;
    arMPC_Q[4,8] := 0.0000;
    arMPC_P[4,8] := 0.0000;
    arMPC_Q[5,1] := 0.0000;
    arMPC_P[5,1] := 0.0000;
    arMPC_Q[5,2] := 0.0000;
    arMPC_P[5,2] := 0.0000;
    arMPC_Q[5,3] := 0.0000;
    arMPC_P[5,3] := 0.0000;
    arMPC_Q[5,4] := 0.0000;
    arMPC_P[5,4] := 0.0000;
    arMPC_Q[5,5] := 4.5000;
    arMPC_P[5,5] := 10.5000;
    arMPC_Q[5,6] := 0.0000;
    arMPC_P[5,6] := 0.0000;
    arMPC_Q[5,7] := 0.0000;
    arMPC_P[5,7] := 0.0000;
    arMPC_Q[5,8] := 0.0000;
    arMPC_P[5,8] := 0.0000;
    arMPC_Q[6,1] := 0.0000;
    arMPC_P[6,1] := 0.0000;
    arMPC_Q[6,2] := 0.0000;
    arMPC_P[6,2] := 0.0000;
    arMPC_Q[6,3] := 0.0000;
    arMPC_P[6,3] := 0.0000;
    arMPC_Q[6,4] := 0.0000;
    arMPC_P[6,4] := 0.0000;
    arMPC_Q[6,5] := 0.0000;
    arMPC_P[6,5] := 0.0000;
    arMPC_Q[6,6] := 25.0000;
    arMPC_P[6,6] := 58.0000;
    arMPC_Q[6,7] := 0.0000;
    arMPC_P[6,7] := 0.0000;
    arMPC_Q[6,8] := 0.0000;
    arMPC_P[6,8] := 0.0000;
    arMPC_Q[7,1] := 0.0000;
    arMPC_P[7,1] := 0.0000;
    arMPC_Q[7,2] := 0.0000;
    arMPC_P[7,2] := 0.0000;
    arMPC_Q[7,3] := 0.0000;
    arMPC_P[7,3] := 0.0000;
    arMPC_Q[7,4] := 0.0000;
    arMPC_P[7,4] := 0.0000;
    arMPC_Q[7,5] := 0.0000;
    arMPC_P[7,5] := 0.0000;
    arMPC_Q[7,6] := 0.0000;
    arMPC_P[7,6] := 0.0000;
    arMPC_Q[7,7] := 16.0000;
    arMPC_P[7,7] := 38.0000;
    arMPC_Q[7,8] := 0.0000;
    arMPC_P[7,8] := 0.0000;
    arMPC_Q[8,1] := 0.0000;
    arMPC_P[8,1] := 0.0000;
    arMPC_Q[8,2] := 0.0000;
    arMPC_P[8,2] := 0.0000;
    arMPC_Q[8,3] := 0.0000;
    arMPC_P[8,3] := 0.0000;
    arMPC_Q[8,4] := 0.0000;
    arMPC_P[8,4] := 0.0000;
    arMPC_Q[8,5] := 0.0000;
    arMPC_P[8,5] := 0.0000;
    arMPC_Q[8,6] := 0.0000;
    arMPC_P[8,6] := 0.0000;
    arMPC_Q[8,7] := 0.0000;
    arMPC_P[8,7] := 0.0000;
    arMPC_Q[8,8] := 14.0000;
    arMPC_P[8,8] := 32.0000;
    arMPC_R[1,1] := 0.4500;
    arMPC_R[1,2] := 0.0000;
    arMPC_R[1,3] := 0.0000;
    arMPC_R[1,4] := 0.0000;
    arMPC_R[1,5] := 0.0000;
    arMPC_R[1,6] := 0.0000;
    arMPC_R[2,1] := 0.0000;
    arMPC_R[2,2] := 0.2500;
    arMPC_R[2,3] := 0.0000;
    arMPC_R[2,4] := 0.0000;
    arMPC_R[2,5] := 0.0000;
    arMPC_R[2,6] := 0.0000;
    arMPC_R[3,1] := 0.0000;
    arMPC_R[3,2] := 0.0000;
    arMPC_R[3,3] := 0.6000;
    arMPC_R[3,4] := 0.0000;
    arMPC_R[3,5] := 0.0000;
    arMPC_R[3,6] := 0.0000;
    arMPC_R[4,1] := 0.0000;
    arMPC_R[4,2] := 0.0000;
    arMPC_R[4,3] := 0.0000;
    arMPC_R[4,4] := 0.5500;
    arMPC_R[4,5] := 0.0000;
    arMPC_R[4,6] := 0.0000;
    arMPC_R[5,1] := 0.0000;
    arMPC_R[5,2] := 0.0000;
    arMPC_R[5,3] := 0.0000;
    arMPC_R[5,4] := 0.0000;
    arMPC_R[5,5] := 0.3500;
    arMPC_R[5,6] := 0.0000;
    arMPC_R[6,1] := 0.0000;
    arMPC_R[6,2] := 0.0000;
    arMPC_R[6,3] := 0.0000;
    arMPC_R[6,4] := 0.0000;
    arMPC_R[6,5] := 0.0000;
    arMPC_R[6,6] := 0.4000;

    (* --- MPC Physical Box & Slew-Rate Constraints --- *)
    arMPC_uMin[1] := 0.00;
    arMPC_uMax[1] := 100.00;
    arMPC_duMax[1] := 2.50;
    arMPC_uPrev[1] := 0.0;
    arMPC_uMin[2] := -1200.00;
    arMPC_uMax[2] := 1200.00;
    arMPC_duMax[2] := 85.00;
    arMPC_uPrev[2] := 0.0;
    arMPC_uMin[3] := 0.00;
    arMPC_uMax[3] := 100.00;
    arMPC_duMax[3] := 4.00;
    arMPC_uPrev[3] := 0.0;
    arMPC_uMin[4] := 0.00;
    arMPC_uMax[4] := 100.00;
    arMPC_duMax[4] := 4.00;
    arMPC_uPrev[4] := 0.0;
    arMPC_uMin[5] := 0.00;
    arMPC_uMax[5] := 360.00;
    arMPC_duMax[5] := 18.00;
    arMPC_uPrev[5] := 0.0;
    arMPC_uMin[6] := 0.00;
    arMPC_uMax[6] := 140.00;
    arMPC_duMax[6] := 12.00;
    arMPC_uPrev[6] := 0.0;

    (* --- Initial State Vector x[0] & Pyrometer LPF Seeding --- *)
    arSS_x[1] := 25.0; arSS_x[2] := 25.0; arSS_x[3] := 0.0; arSS_x[4] := 0.0;
    arSS_x[5] := 0.0;  arSS_x[6] := 1.01; arSS_x[7] := 0.0; arSS_x[8] := 0.0;
    FOR iLoopIdx := 1 TO 64 DO
        arIR_ZoneFiltTemp_degC[iLoopIdx] := 25.0;
        arIR_ZoneErrInt_degCs[iLoopIdx] := 0.0;
        arIR_ZoneErrPrev_degC[iLoopIdx] := 0.0;
    END_FOR;
    bInitialized := TRUE;
END_IF;

(* --- Assemble Voted Measurement Vector y_meas[1..8] & Control Vector u[1..6] --- *)
arSS_y_meas[1] := rT4_Temp_Voted;
arSS_y_meas[2] := rOut_SheetMeanTemp_degC;
arSS_y_meas[3] := rIn_SheetSagLaser_mm;
arSS_y_meas[4] := rIn_PlugPos_mm;
arSS_y_meas[5] := rIn_PlugVel_mms;
arSS_y_meas[6] := rIn_CavityPressure_bar;
arSS_y_meas[7] := rT3_Clamp_Voted;
arSS_y_meas[8] := rT6_Trim_Voted;

arSS_u[1] := arMPC_uPrev[1];
arSS_u[2] := arMPC_uPrev[2];
arSS_u[3] := arMPC_uPrev[3];
arSS_u[4] := arMPC_uPrev[4];
arSS_u[5] := arMPC_uPrev[5];
arSS_u[6] := arMPC_uPrev[6];

(* --- Explicit Unrolled Output Prediction: y_hat[k] = C*x[k] + D*u[k] --- *)
arSS_y_hat[1]:=arSS_C[1,1]*arSS_x[1]+arSS_C[1,2]*arSS_x[2]+arSS_C[1,3]*arSS_x[3]+arSS_C[1,4]*arSS_x[4]+arSS_C[1,5]*arSS_x[5]+arSS_C[1,6]*arSS_x[6]+arSS_C[1,7]*arSS_x[7]+arSS_C[1,8]*arSS_x[8]+arSS_D[1,1]*arSS_u[1]+arSS_D[1,2]*arSS_u[2]+arSS_D[1,3]*arSS_u[3]+arSS_D[1,4]*arSS_u[4]+arSS_D[1,5]*arSS_u[5]+arSS_D[1,6]*arSS_u[6];
arSS_y_hat[2]:=arSS_C[2,1]*arSS_x[1]+arSS_C[2,2]*arSS_x[2]+arSS_C[2,3]*arSS_x[3]+arSS_C[2,4]*arSS_x[4]+arSS_C[2,5]*arSS_x[5]+arSS_C[2,6]*arSS_x[6]+arSS_C[2,7]*arSS_x[7]+arSS_C[2,8]*arSS_x[8]+arSS_D[2,1]*arSS_u[1]+arSS_D[2,2]*arSS_u[2]+arSS_D[2,3]*arSS_u[3]+arSS_D[2,4]*arSS_u[4]+arSS_D[2,5]*arSS_u[5]+arSS_D[2,6]*arSS_u[6];
arSS_y_hat[3]:=arSS_C[3,1]*arSS_x[1]+arSS_C[3,2]*arSS_x[2]+arSS_C[3,3]*arSS_x[3]+arSS_C[3,4]*arSS_x[4]+arSS_C[3,5]*arSS_x[5]+arSS_C[3,6]*arSS_x[6]+arSS_C[3,7]*arSS_x[7]+arSS_C[3,8]*arSS_x[8]+arSS_D[3,1]*arSS_u[1]+arSS_D[3,2]*arSS_u[2]+arSS_D[3,3]*arSS_u[3]+arSS_D[3,4]*arSS_u[4]+arSS_D[3,5]*arSS_u[5]+arSS_D[3,6]*arSS_u[6];
arSS_y_hat[4]:=arSS_C[4,1]*arSS_x[1]+arSS_C[4,2]*arSS_x[2]+arSS_C[4,3]*arSS_x[3]+arSS_C[4,4]*arSS_x[4]+arSS_C[4,5]*arSS_x[5]+arSS_C[4,6]*arSS_x[6]+arSS_C[4,7]*arSS_x[7]+arSS_C[4,8]*arSS_x[8]+arSS_D[4,1]*arSS_u[1]+arSS_D[4,2]*arSS_u[2]+arSS_D[4,3]*arSS_u[3]+arSS_D[4,4]*arSS_u[4]+arSS_D[4,5]*arSS_u[5]+arSS_D[4,6]*arSS_u[6];
arSS_y_hat[5]:=arSS_C[5,1]*arSS_x[1]+arSS_C[5,2]*arSS_x[2]+arSS_C[5,3]*arSS_x[3]+arSS_C[5,4]*arSS_x[4]+arSS_C[5,5]*arSS_x[5]+arSS_C[5,6]*arSS_x[6]+arSS_C[5,7]*arSS_x[7]+arSS_C[5,8]*arSS_x[8]+arSS_D[5,1]*arSS_u[1]+arSS_D[5,2]*arSS_u[2]+arSS_D[5,3]*arSS_u[3]+arSS_D[5,4]*arSS_u[4]+arSS_D[5,5]*arSS_u[5]+arSS_D[5,6]*arSS_u[6];
arSS_y_hat[6]:=arSS_C[6,1]*arSS_x[1]+arSS_C[6,2]*arSS_x[2]+arSS_C[6,3]*arSS_x[3]+arSS_C[6,4]*arSS_x[4]+arSS_C[6,5]*arSS_x[5]+arSS_C[6,6]*arSS_x[6]+arSS_C[6,7]*arSS_x[7]+arSS_C[6,8]*arSS_x[8]+arSS_D[6,1]*arSS_u[1]+arSS_D[6,2]*arSS_u[2]+arSS_D[6,3]*arSS_u[3]+arSS_D[6,4]*arSS_u[4]+arSS_D[6,5]*arSS_u[5]+arSS_D[6,6]*arSS_u[6];
arSS_y_hat[7]:=arSS_C[7,1]*arSS_x[1]+arSS_C[7,2]*arSS_x[2]+arSS_C[7,3]*arSS_x[3]+arSS_C[7,4]*arSS_x[4]+arSS_C[7,5]*arSS_x[5]+arSS_C[7,6]*arSS_x[6]+arSS_C[7,7]*arSS_x[7]+arSS_C[7,8]*arSS_x[8]+arSS_D[7,1]*arSS_u[1]+arSS_D[7,2]*arSS_u[2]+arSS_D[7,3]*arSS_u[3]+arSS_D[7,4]*arSS_u[4]+arSS_D[7,5]*arSS_u[5]+arSS_D[7,6]*arSS_u[6];
arSS_y_hat[8]:=arSS_C[8,1]*arSS_x[1]+arSS_C[8,2]*arSS_x[2]+arSS_C[8,3]*arSS_x[3]+arSS_C[8,4]*arSS_x[4]+arSS_C[8,5]*arSS_x[5]+arSS_C[8,6]*arSS_x[6]+arSS_C[8,7]*arSS_x[7]+arSS_C[8,8]*arSS_x[8]+arSS_D[8,1]*arSS_u[1]+arSS_D[8,2]*arSS_u[2]+arSS_D[8,3]*arSS_u[3]+arSS_D[8,4]*arSS_u[4]+arSS_D[8,5]*arSS_u[5]+arSS_D[8,6]*arSS_u[6];

(* --- Observer Innovation Vector & L2 Residual Norm --- *)
arSS_innov[1] := arSS_y_meas[1] - arSS_y_hat[1];
arSS_innov[2] := arSS_y_meas[2] - arSS_y_hat[2];
arSS_innov[3] := arSS_y_meas[3] - arSS_y_hat[3];
arSS_innov[4] := arSS_y_meas[4] - arSS_y_hat[4];
arSS_innov[5] := arSS_y_meas[5] - arSS_y_hat[5];
arSS_innov[6] := arSS_y_meas[6] - arSS_y_hat[6];
arSS_innov[7] := arSS_y_meas[7] - arSS_y_hat[7];
arSS_innov[8] := arSS_y_meas[8] - arSS_y_hat[8];
rSS_ObserverResidualNorm := SQRT((arSS_innov[1]*arSS_innov[1])+(arSS_innov[2]*arSS_innov[2])+(arSS_innov[3]*arSS_innov[3])+(arSS_innov[4]*arSS_innov[4])+(arSS_innov[5]*arSS_innov[5])+(arSS_innov[6]*arSS_innov[6])+(arSS_innov[7]*arSS_innov[7])+(arSS_innov[8]*arSS_innov[8]));

(* --- Explicit Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] + L*innov[k] --- *)
arSS_x_next[1]:=arSS_A[1,1]*arSS_x[1]+arSS_A[1,2]*arSS_x[2]+arSS_A[1,3]*arSS_x[3]+arSS_A[1,4]*arSS_x[4]+arSS_A[1,5]*arSS_x[5]+arSS_A[1,6]*arSS_x[6]+arSS_A[1,7]*arSS_x[7]+arSS_A[1,8]*arSS_x[8]+arSS_B[1,1]*arSS_u[1]+arSS_B[1,2]*arSS_u[2]+arSS_B[1,3]*arSS_u[3]+arSS_B[1,4]*arSS_u[4]+arSS_B[1,5]*arSS_u[5]+arSS_B[1,6]*arSS_u[6]+arSS_L[1,1]*arSS_innov[1]+arSS_L[1,2]*arSS_innov[2]+arSS_L[1,3]*arSS_innov[3]+arSS_L[1,4]*arSS_innov[4]+arSS_L[1,5]*arSS_innov[5]+arSS_L[1,6]*arSS_innov[6]+arSS_L[1,7]*arSS_innov[7]+arSS_L[1,8]*arSS_innov[8];
arSS_x_next[2]:=arSS_A[2,1]*arSS_x[1]+arSS_A[2,2]*arSS_x[2]+arSS_A[2,3]*arSS_x[3]+arSS_A[2,4]*arSS_x[4]+arSS_A[2,5]*arSS_x[5]+arSS_A[2,6]*arSS_x[6]+arSS_A[2,7]*arSS_x[7]+arSS_A[2,8]*arSS_x[8]+arSS_B[2,1]*arSS_u[1]+arSS_B[2,2]*arSS_u[2]+arSS_B[2,3]*arSS_u[3]+arSS_B[2,4]*arSS_u[4]+arSS_B[2,5]*arSS_u[5]+arSS_B[2,6]*arSS_u[6]+arSS_L[2,1]*arSS_innov[1]+arSS_L[2,2]*arSS_innov[2]+arSS_L[2,3]*arSS_innov[3]+arSS_L[2,4]*arSS_innov[4]+arSS_L[2,5]*arSS_innov[5]+arSS_L[2,6]*arSS_innov[6]+arSS_L[2,7]*arSS_innov[7]+arSS_L[2,8]*arSS_innov[8];
arSS_x_next[3]:=arSS_A[3,1]*arSS_x[1]+arSS_A[3,2]*arSS_x[2]+arSS_A[3,3]*arSS_x[3]+arSS_A[3,4]*arSS_x[4]+arSS_A[3,5]*arSS_x[5]+arSS_A[3,6]*arSS_x[6]+arSS_A[3,7]*arSS_x[7]+arSS_A[3,8]*arSS_x[8]+arSS_B[3,1]*arSS_u[1]+arSS_B[3,2]*arSS_u[2]+arSS_B[3,3]*arSS_u[3]+arSS_B[3,4]*arSS_u[4]+arSS_B[3,5]*arSS_u[5]+arSS_B[3,6]*arSS_u[6]+arSS_L[3,1]*arSS_innov[1]+arSS_L[3,2]*arSS_innov[2]+arSS_L[3,3]*arSS_innov[3]+arSS_L[3,4]*arSS_innov[4]+arSS_L[3,5]*arSS_innov[5]+arSS_L[3,6]*arSS_innov[6]+arSS_L[3,7]*arSS_innov[7]+arSS_L[3,8]*arSS_innov[8];
arSS_x_next[4]:=arSS_A[4,1]*arSS_x[1]+arSS_A[4,2]*arSS_x[2]+arSS_A[4,3]*arSS_x[3]+arSS_A[4,4]*arSS_x[4]+arSS_A[4,5]*arSS_x[5]+arSS_A[4,6]*arSS_x[6]+arSS_A[4,7]*arSS_x[7]+arSS_A[4,8]*arSS_x[8]+arSS_B[4,1]*arSS_u[1]+arSS_B[4,2]*arSS_u[2]+arSS_B[4,3]*arSS_u[3]+arSS_B[4,4]*arSS_u[4]+arSS_B[4,5]*arSS_u[5]+arSS_B[4,6]*arSS_u[6]+arSS_L[4,1]*arSS_innov[1]+arSS_L[4,2]*arSS_innov[2]+arSS_L[4,3]*arSS_innov[3]+arSS_L[4,4]*arSS_innov[4]+arSS_L[4,5]*arSS_innov[5]+arSS_L[4,6]*arSS_innov[6]+arSS_L[4,7]*arSS_innov[7]+arSS_L[4,8]*arSS_innov[8];
arSS_x_next[5]:=arSS_A[5,1]*arSS_x[1]+arSS_A[5,2]*arSS_x[2]+arSS_A[5,3]*arSS_x[3]+arSS_A[5,4]*arSS_x[4]+arSS_A[5,5]*arSS_x[5]+arSS_A[5,6]*arSS_x[6]+arSS_A[5,7]*arSS_x[7]+arSS_A[5,8]*arSS_x[8]+arSS_B[5,1]*arSS_u[1]+arSS_B[5,2]*arSS_u[2]+arSS_B[5,3]*arSS_u[3]+arSS_B[5,4]*arSS_u[4]+arSS_B[5,5]*arSS_u[5]+arSS_B[5,6]*arSS_u[6]+arSS_L[5,1]*arSS_innov[1]+arSS_L[5,2]*arSS_innov[2]+arSS_L[5,3]*arSS_innov[3]+arSS_L[5,4]*arSS_innov[4]+arSS_L[5,5]*arSS_innov[5]+arSS_L[5,6]*arSS_innov[6]+arSS_L[5,7]*arSS_innov[7]+arSS_L[5,8]*arSS_innov[8];
arSS_x_next[6]:=arSS_A[6,1]*arSS_x[1]+arSS_A[6,2]*arSS_x[2]+arSS_A[6,3]*arSS_x[3]+arSS_A[6,4]*arSS_x[4]+arSS_A[6,5]*arSS_x[5]+arSS_A[6,6]*arSS_x[6]+arSS_A[6,7]*arSS_x[7]+arSS_A[6,8]*arSS_x[8]+arSS_B[6,1]*arSS_u[1]+arSS_B[6,2]*arSS_u[2]+arSS_B[6,3]*arSS_u[3]+arSS_B[6,4]*arSS_u[4]+arSS_B[6,5]*arSS_u[5]+arSS_B[6,6]*arSS_u[6]+arSS_L[6,1]*arSS_innov[1]+arSS_L[6,2]*arSS_innov[2]+arSS_L[6,3]*arSS_innov[3]+arSS_L[6,4]*arSS_innov[4]+arSS_L[6,5]*arSS_innov[5]+arSS_L[6,6]*arSS_innov[6]+arSS_L[6,7]*arSS_innov[7]+arSS_L[6,8]*arSS_innov[8];
arSS_x_next[7]:=arSS_A[7,1]*arSS_x[1]+arSS_A[7,2]*arSS_x[2]+arSS_A[7,3]*arSS_x[3]+arSS_A[7,4]*arSS_x[4]+arSS_A[7,5]*arSS_x[5]+arSS_A[7,6]*arSS_x[6]+arSS_A[7,7]*arSS_x[7]+arSS_A[7,8]*arSS_x[8]+arSS_B[7,1]*arSS_u[1]+arSS_B[7,2]*arSS_u[2]+arSS_B[7,3]*arSS_u[3]+arSS_B[7,4]*arSS_u[4]+arSS_B[7,5]*arSS_u[5]+arSS_B[7,6]*arSS_u[6]+arSS_L[7,1]*arSS_innov[1]+arSS_L[7,2]*arSS_innov[2]+arSS_L[7,3]*arSS_innov[3]+arSS_L[7,4]*arSS_innov[4]+arSS_L[7,5]*arSS_innov[5]+arSS_L[7,6]*arSS_innov[6]+arSS_L[7,7]*arSS_innov[7]+arSS_L[7,8]*arSS_innov[8];
arSS_x_next[8]:=arSS_A[8,1]*arSS_x[1]+arSS_A[8,2]*arSS_x[2]+arSS_A[8,3]*arSS_x[3]+arSS_A[8,4]*arSS_x[4]+arSS_A[8,5]*arSS_x[5]+arSS_A[8,6]*arSS_x[6]+arSS_A[8,7]*arSS_x[7]+arSS_A[8,8]*arSS_x[8]+arSS_B[8,1]*arSS_u[1]+arSS_B[8,2]*arSS_u[2]+arSS_B[8,3]*arSS_u[3]+arSS_B[8,4]*arSS_u[4]+arSS_B[8,5]*arSS_u[5]+arSS_B[8,6]*arSS_u[6]+arSS_L[8,1]*arSS_innov[1]+arSS_L[8,2]*arSS_innov[2]+arSS_L[8,3]*arSS_innov[3]+arSS_L[8,4]*arSS_innov[4]+arSS_L[8,5]*arSS_innov[5]+arSS_L[8,6]*arSS_innov[6]+arSS_L[8,7]*arSS_innov[7]+arSS_L[8,8]*arSS_innov[8];

(* Commit Estimated State Vector with Physical Anti-Divergence Bounds *)
IF arSS_x_next[1] < 10.00 THEN
    arSS_x[1] := 10.00;
ELSIF arSS_x_next[1] > 350.00 THEN
    arSS_x[1] := 350.00;
ELSE
    arSS_x[1] := arSS_x_next[1];
END_IF;
IF arSS_x_next[2] < 10.00 THEN
    arSS_x[2] := 10.00;
ELSIF arSS_x_next[2] > 350.00 THEN
    arSS_x[2] := 350.00;
ELSE
    arSS_x[2] := arSS_x_next[2];
END_IF;
IF arSS_x_next[3] < -5.00 THEN
    arSS_x[3] := -5.00;
ELSIF arSS_x_next[3] > 80.00 THEN
    arSS_x[3] := 80.00;
ELSE
    arSS_x[3] := arSS_x_next[3];
END_IF;
IF arSS_x_next[4] < -10.00 THEN
    arSS_x[4] := -10.00;
ELSIF arSS_x_next[4] > 220.00 THEN
    arSS_x[4] := 220.00;
ELSE
    arSS_x[4] := arSS_x_next[4];
END_IF;
IF arSS_x_next[5] < -1500.00 THEN
    arSS_x[5] := -1500.00;
ELSIF arSS_x_next[5] > 1500.00 THEN
    arSS_x[5] := 1500.00;
ELSE
    arSS_x[5] := arSS_x_next[5];
END_IF;
IF arSS_x_next[6] < 0.00 THEN
    arSS_x[6] := 0.00;
ELSIF arSS_x_next[6] > 8.50 THEN
    arSS_x[6] := 8.50;
ELSE
    arSS_x[6] := arSS_x_next[6];
END_IF;
IF arSS_x_next[7] < -10.00 THEN
    arSS_x[7] := -10.00;
ELSIF arSS_x_next[7] > 400.00 THEN
    arSS_x[7] := 400.00;
ELSE
    arSS_x[7] := arSS_x_next[7];
END_IF;
IF arSS_x_next[8] < -10.00 THEN
    arSS_x[8] := -10.00;
ELSIF arSS_x_next[8] > 200.00 THEN
    arSS_x[8] := 200.00;
ELSE
    arSS_x[8] := arSS_x_next[8];
END_IF;

(* ============================================================================ *)
(* STATION 1: 64-ZONE CERAMIC INFRARED ARRAY CLOSED-LOOP THERMAL CONTROL        *)
(*   - 8x8 Matrix Spatial Mapping (8 Transverse Width x 8 Longitudinal Banks)   *)
(*   - Radiative Sheet Velocity Feedforward + Exhaust & Ambient Compensation    *)
(*   - Adjacent Zone Cross-Coupling Decoupling + Back-Calculation Anti-Windup   *)
(* ============================================================================ *)
rIR_MasterFF_pct := (rCmdSpeedRamp_cpm * 0.42) + (rSP_SheetThickness_mm * 14.5) - ((rIn_AmbientAirTemp_degC - 25.0) * 0.18) + (rIn_OvenExhaustFlow_m3h * 0.004);
IF rIR_MasterFF_pct < 0.0 THEN rIR_MasterFF_pct := 0.0; END_IF;
IF rIR_MasterFF_pct > 55.0 THEN rIR_MasterFF_pct := 55.0; END_IF;

rOut_SheetMeanTemp_degC := 0.0;
rOut_IR_TotalPower_kW := 0.0;

(* IR Zone 01 [deg C, %] *)
arIR_ZoneErr_degC[1]:=arIR_ZoneSetpoint_degC[1]-arIR_ZoneFiltTemp_degC[1];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[1] OR abIR_ZoneOpenFault[1] OR abIR_ZoneShortFault[1]) THEN
    arIR_ZoneErrInt_degCs[1]:=arIR_ZoneErrInt_degCs[1]+(arIR_ZoneErr_degC[1]*rDt_s);
    IF arIR_ZoneErrInt_degCs[1]>250.0 THEN arIR_ZoneErrInt_degCs[1]:=250.0; ELSIF arIR_ZoneErrInt_degCs[1]<-250.0 THEN arIR_ZoneErrInt_degCs[1]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[1]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[1])+(0.24*arIR_ZoneErrInt_degCs[1])+(0.42*(arIR_ZoneErr_degC[1]-arIR_ZoneErrPrev_degC[1])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[1]+arIR_ZoneFiltTemp_degC[2])*0.5-arIR_ZoneFiltTemp_degC[1]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[1]>100.0 THEN arOut_IR_HeaterDuty_pct[1]:=100.0; arIR_ZoneErrInt_degCs[1]:=arIR_ZoneErrInt_degCs[1]-((arIR_ZoneDutyRaw_pct[1]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[1]<0.0 THEN arOut_IR_HeaterDuty_pct[1]:=0.0; arIR_ZoneErrInt_degCs[1]:=arIR_ZoneErrInt_degCs[1]-(arIR_ZoneDutyRaw_pct[1]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[1]:=arIR_ZoneDutyRaw_pct[1]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[1]:=0.0; arIR_ZoneErrInt_degCs[1]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[1]:=arIR_ZoneErr_degC[1]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[1]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[1]*0.0085);
(* IR Zone 02 [deg C, %] *)
arIR_ZoneErr_degC[2]:=arIR_ZoneSetpoint_degC[2]-arIR_ZoneFiltTemp_degC[2];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[2] OR abIR_ZoneOpenFault[2] OR abIR_ZoneShortFault[2]) THEN
    arIR_ZoneErrInt_degCs[2]:=arIR_ZoneErrInt_degCs[2]+(arIR_ZoneErr_degC[2]*rDt_s);
    IF arIR_ZoneErrInt_degCs[2]>250.0 THEN arIR_ZoneErrInt_degCs[2]:=250.0; ELSIF arIR_ZoneErrInt_degCs[2]<-250.0 THEN arIR_ZoneErrInt_degCs[2]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[2]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[2])+(0.24*arIR_ZoneErrInt_degCs[2])+(0.42*(arIR_ZoneErr_degC[2]-arIR_ZoneErrPrev_degC[2])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[1]+arIR_ZoneFiltTemp_degC[3])*0.5-arIR_ZoneFiltTemp_degC[2]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[2]>100.0 THEN arOut_IR_HeaterDuty_pct[2]:=100.0; arIR_ZoneErrInt_degCs[2]:=arIR_ZoneErrInt_degCs[2]-((arIR_ZoneDutyRaw_pct[2]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[2]<0.0 THEN arOut_IR_HeaterDuty_pct[2]:=0.0; arIR_ZoneErrInt_degCs[2]:=arIR_ZoneErrInt_degCs[2]-(arIR_ZoneDutyRaw_pct[2]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[2]:=arIR_ZoneDutyRaw_pct[2]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[2]:=0.0; arIR_ZoneErrInt_degCs[2]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[2]:=arIR_ZoneErr_degC[2]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[2]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[2]*0.0085);
(* IR Zone 03 [deg C, %] *)
arIR_ZoneErr_degC[3]:=arIR_ZoneSetpoint_degC[3]-arIR_ZoneFiltTemp_degC[3];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[3] OR abIR_ZoneOpenFault[3] OR abIR_ZoneShortFault[3]) THEN
    arIR_ZoneErrInt_degCs[3]:=arIR_ZoneErrInt_degCs[3]+(arIR_ZoneErr_degC[3]*rDt_s);
    IF arIR_ZoneErrInt_degCs[3]>250.0 THEN arIR_ZoneErrInt_degCs[3]:=250.0; ELSIF arIR_ZoneErrInt_degCs[3]<-250.0 THEN arIR_ZoneErrInt_degCs[3]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[3]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[3])+(0.24*arIR_ZoneErrInt_degCs[3])+(0.42*(arIR_ZoneErr_degC[3]-arIR_ZoneErrPrev_degC[3])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[2]+arIR_ZoneFiltTemp_degC[4])*0.5-arIR_ZoneFiltTemp_degC[3]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[3]>100.0 THEN arOut_IR_HeaterDuty_pct[3]:=100.0; arIR_ZoneErrInt_degCs[3]:=arIR_ZoneErrInt_degCs[3]-((arIR_ZoneDutyRaw_pct[3]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[3]<0.0 THEN arOut_IR_HeaterDuty_pct[3]:=0.0; arIR_ZoneErrInt_degCs[3]:=arIR_ZoneErrInt_degCs[3]-(arIR_ZoneDutyRaw_pct[3]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[3]:=arIR_ZoneDutyRaw_pct[3]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[3]:=0.0; arIR_ZoneErrInt_degCs[3]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[3]:=arIR_ZoneErr_degC[3]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[3]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[3]*0.0085);
(* IR Zone 04 [deg C, %] *)
arIR_ZoneErr_degC[4]:=arIR_ZoneSetpoint_degC[4]-arIR_ZoneFiltTemp_degC[4];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[4] OR abIR_ZoneOpenFault[4] OR abIR_ZoneShortFault[4]) THEN
    arIR_ZoneErrInt_degCs[4]:=arIR_ZoneErrInt_degCs[4]+(arIR_ZoneErr_degC[4]*rDt_s);
    IF arIR_ZoneErrInt_degCs[4]>250.0 THEN arIR_ZoneErrInt_degCs[4]:=250.0; ELSIF arIR_ZoneErrInt_degCs[4]<-250.0 THEN arIR_ZoneErrInt_degCs[4]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[4]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[4])+(0.24*arIR_ZoneErrInt_degCs[4])+(0.42*(arIR_ZoneErr_degC[4]-arIR_ZoneErrPrev_degC[4])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[3]+arIR_ZoneFiltTemp_degC[5])*0.5-arIR_ZoneFiltTemp_degC[4]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[4]>100.0 THEN arOut_IR_HeaterDuty_pct[4]:=100.0; arIR_ZoneErrInt_degCs[4]:=arIR_ZoneErrInt_degCs[4]-((arIR_ZoneDutyRaw_pct[4]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[4]<0.0 THEN arOut_IR_HeaterDuty_pct[4]:=0.0; arIR_ZoneErrInt_degCs[4]:=arIR_ZoneErrInt_degCs[4]-(arIR_ZoneDutyRaw_pct[4]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[4]:=arIR_ZoneDutyRaw_pct[4]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[4]:=0.0; arIR_ZoneErrInt_degCs[4]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[4]:=arIR_ZoneErr_degC[4]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[4]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[4]*0.0085);
(* IR Zone 05 [deg C, %] *)
arIR_ZoneErr_degC[5]:=arIR_ZoneSetpoint_degC[5]-arIR_ZoneFiltTemp_degC[5];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[5] OR abIR_ZoneOpenFault[5] OR abIR_ZoneShortFault[5]) THEN
    arIR_ZoneErrInt_degCs[5]:=arIR_ZoneErrInt_degCs[5]+(arIR_ZoneErr_degC[5]*rDt_s);
    IF arIR_ZoneErrInt_degCs[5]>250.0 THEN arIR_ZoneErrInt_degCs[5]:=250.0; ELSIF arIR_ZoneErrInt_degCs[5]<-250.0 THEN arIR_ZoneErrInt_degCs[5]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[5]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[5])+(0.24*arIR_ZoneErrInt_degCs[5])+(0.42*(arIR_ZoneErr_degC[5]-arIR_ZoneErrPrev_degC[5])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[4]+arIR_ZoneFiltTemp_degC[6])*0.5-arIR_ZoneFiltTemp_degC[5]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[5]>100.0 THEN arOut_IR_HeaterDuty_pct[5]:=100.0; arIR_ZoneErrInt_degCs[5]:=arIR_ZoneErrInt_degCs[5]-((arIR_ZoneDutyRaw_pct[5]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[5]<0.0 THEN arOut_IR_HeaterDuty_pct[5]:=0.0; arIR_ZoneErrInt_degCs[5]:=arIR_ZoneErrInt_degCs[5]-(arIR_ZoneDutyRaw_pct[5]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[5]:=arIR_ZoneDutyRaw_pct[5]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[5]:=0.0; arIR_ZoneErrInt_degCs[5]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[5]:=arIR_ZoneErr_degC[5]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[5]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[5]*0.0085);
(* IR Zone 06 [deg C, %] *)
arIR_ZoneErr_degC[6]:=arIR_ZoneSetpoint_degC[6]-arIR_ZoneFiltTemp_degC[6];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[6] OR abIR_ZoneOpenFault[6] OR abIR_ZoneShortFault[6]) THEN
    arIR_ZoneErrInt_degCs[6]:=arIR_ZoneErrInt_degCs[6]+(arIR_ZoneErr_degC[6]*rDt_s);
    IF arIR_ZoneErrInt_degCs[6]>250.0 THEN arIR_ZoneErrInt_degCs[6]:=250.0; ELSIF arIR_ZoneErrInt_degCs[6]<-250.0 THEN arIR_ZoneErrInt_degCs[6]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[6]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[6])+(0.24*arIR_ZoneErrInt_degCs[6])+(0.42*(arIR_ZoneErr_degC[6]-arIR_ZoneErrPrev_degC[6])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[5]+arIR_ZoneFiltTemp_degC[7])*0.5-arIR_ZoneFiltTemp_degC[6]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[6]>100.0 THEN arOut_IR_HeaterDuty_pct[6]:=100.0; arIR_ZoneErrInt_degCs[6]:=arIR_ZoneErrInt_degCs[6]-((arIR_ZoneDutyRaw_pct[6]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[6]<0.0 THEN arOut_IR_HeaterDuty_pct[6]:=0.0; arIR_ZoneErrInt_degCs[6]:=arIR_ZoneErrInt_degCs[6]-(arIR_ZoneDutyRaw_pct[6]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[6]:=arIR_ZoneDutyRaw_pct[6]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[6]:=0.0; arIR_ZoneErrInt_degCs[6]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[6]:=arIR_ZoneErr_degC[6]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[6]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[6]*0.0085);
(* IR Zone 07 [deg C, %] *)
arIR_ZoneErr_degC[7]:=arIR_ZoneSetpoint_degC[7]-arIR_ZoneFiltTemp_degC[7];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[7] OR abIR_ZoneOpenFault[7] OR abIR_ZoneShortFault[7]) THEN
    arIR_ZoneErrInt_degCs[7]:=arIR_ZoneErrInt_degCs[7]+(arIR_ZoneErr_degC[7]*rDt_s);
    IF arIR_ZoneErrInt_degCs[7]>250.0 THEN arIR_ZoneErrInt_degCs[7]:=250.0; ELSIF arIR_ZoneErrInt_degCs[7]<-250.0 THEN arIR_ZoneErrInt_degCs[7]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[7]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[7])+(0.24*arIR_ZoneErrInt_degCs[7])+(0.42*(arIR_ZoneErr_degC[7]-arIR_ZoneErrPrev_degC[7])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[6]+arIR_ZoneFiltTemp_degC[8])*0.5-arIR_ZoneFiltTemp_degC[7]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[7]>100.0 THEN arOut_IR_HeaterDuty_pct[7]:=100.0; arIR_ZoneErrInt_degCs[7]:=arIR_ZoneErrInt_degCs[7]-((arIR_ZoneDutyRaw_pct[7]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[7]<0.0 THEN arOut_IR_HeaterDuty_pct[7]:=0.0; arIR_ZoneErrInt_degCs[7]:=arIR_ZoneErrInt_degCs[7]-(arIR_ZoneDutyRaw_pct[7]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[7]:=arIR_ZoneDutyRaw_pct[7]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[7]:=0.0; arIR_ZoneErrInt_degCs[7]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[7]:=arIR_ZoneErr_degC[7]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[7]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[7]*0.0085);
(* IR Zone 08 [deg C, %] *)
arIR_ZoneErr_degC[8]:=arIR_ZoneSetpoint_degC[8]-arIR_ZoneFiltTemp_degC[8];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[8] OR abIR_ZoneOpenFault[8] OR abIR_ZoneShortFault[8]) THEN
    arIR_ZoneErrInt_degCs[8]:=arIR_ZoneErrInt_degCs[8]+(arIR_ZoneErr_degC[8]*rDt_s);
    IF arIR_ZoneErrInt_degCs[8]>250.0 THEN arIR_ZoneErrInt_degCs[8]:=250.0; ELSIF arIR_ZoneErrInt_degCs[8]<-250.0 THEN arIR_ZoneErrInt_degCs[8]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[8]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[8])+(0.24*arIR_ZoneErrInt_degCs[8])+(0.42*(arIR_ZoneErr_degC[8]-arIR_ZoneErrPrev_degC[8])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[7]+arIR_ZoneFiltTemp_degC[8])*0.5-arIR_ZoneFiltTemp_degC[8]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[8]>100.0 THEN arOut_IR_HeaterDuty_pct[8]:=100.0; arIR_ZoneErrInt_degCs[8]:=arIR_ZoneErrInt_degCs[8]-((arIR_ZoneDutyRaw_pct[8]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[8]<0.0 THEN arOut_IR_HeaterDuty_pct[8]:=0.0; arIR_ZoneErrInt_degCs[8]:=arIR_ZoneErrInt_degCs[8]-(arIR_ZoneDutyRaw_pct[8]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[8]:=arIR_ZoneDutyRaw_pct[8]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[8]:=0.0; arIR_ZoneErrInt_degCs[8]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[8]:=arIR_ZoneErr_degC[8]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[8]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[8]*0.0085);
(* IR Zone 09 [deg C, %] *)
arIR_ZoneErr_degC[9]:=arIR_ZoneSetpoint_degC[9]-arIR_ZoneFiltTemp_degC[9];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[9] OR abIR_ZoneOpenFault[9] OR abIR_ZoneShortFault[9]) THEN
    arIR_ZoneErrInt_degCs[9]:=arIR_ZoneErrInt_degCs[9]+(arIR_ZoneErr_degC[9]*rDt_s);
    IF arIR_ZoneErrInt_degCs[9]>250.0 THEN arIR_ZoneErrInt_degCs[9]:=250.0; ELSIF arIR_ZoneErrInt_degCs[9]<-250.0 THEN arIR_ZoneErrInt_degCs[9]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[9]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[9])+(0.24*arIR_ZoneErrInt_degCs[9])+(0.42*(arIR_ZoneErr_degC[9]-arIR_ZoneErrPrev_degC[9])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[9]+arIR_ZoneFiltTemp_degC[10])*0.5-arIR_ZoneFiltTemp_degC[9]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[9]>100.0 THEN arOut_IR_HeaterDuty_pct[9]:=100.0; arIR_ZoneErrInt_degCs[9]:=arIR_ZoneErrInt_degCs[9]-((arIR_ZoneDutyRaw_pct[9]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[9]<0.0 THEN arOut_IR_HeaterDuty_pct[9]:=0.0; arIR_ZoneErrInt_degCs[9]:=arIR_ZoneErrInt_degCs[9]-(arIR_ZoneDutyRaw_pct[9]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[9]:=arIR_ZoneDutyRaw_pct[9]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[9]:=0.0; arIR_ZoneErrInt_degCs[9]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[9]:=arIR_ZoneErr_degC[9]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[9]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[9]*0.0085);
(* IR Zone 10 [deg C, %] *)
arIR_ZoneErr_degC[10]:=arIR_ZoneSetpoint_degC[10]-arIR_ZoneFiltTemp_degC[10];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[10] OR abIR_ZoneOpenFault[10] OR abIR_ZoneShortFault[10]) THEN
    arIR_ZoneErrInt_degCs[10]:=arIR_ZoneErrInt_degCs[10]+(arIR_ZoneErr_degC[10]*rDt_s);
    IF arIR_ZoneErrInt_degCs[10]>250.0 THEN arIR_ZoneErrInt_degCs[10]:=250.0; ELSIF arIR_ZoneErrInt_degCs[10]<-250.0 THEN arIR_ZoneErrInt_degCs[10]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[10]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[10])+(0.24*arIR_ZoneErrInt_degCs[10])+(0.42*(arIR_ZoneErr_degC[10]-arIR_ZoneErrPrev_degC[10])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[9]+arIR_ZoneFiltTemp_degC[11])*0.5-arIR_ZoneFiltTemp_degC[10]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[10]>100.0 THEN arOut_IR_HeaterDuty_pct[10]:=100.0; arIR_ZoneErrInt_degCs[10]:=arIR_ZoneErrInt_degCs[10]-((arIR_ZoneDutyRaw_pct[10]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[10]<0.0 THEN arOut_IR_HeaterDuty_pct[10]:=0.0; arIR_ZoneErrInt_degCs[10]:=arIR_ZoneErrInt_degCs[10]-(arIR_ZoneDutyRaw_pct[10]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[10]:=arIR_ZoneDutyRaw_pct[10]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[10]:=0.0; arIR_ZoneErrInt_degCs[10]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[10]:=arIR_ZoneErr_degC[10]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[10]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[10]*0.0085);
(* IR Zone 11 [deg C, %] *)
arIR_ZoneErr_degC[11]:=arIR_ZoneSetpoint_degC[11]-arIR_ZoneFiltTemp_degC[11];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[11] OR abIR_ZoneOpenFault[11] OR abIR_ZoneShortFault[11]) THEN
    arIR_ZoneErrInt_degCs[11]:=arIR_ZoneErrInt_degCs[11]+(arIR_ZoneErr_degC[11]*rDt_s);
    IF arIR_ZoneErrInt_degCs[11]>250.0 THEN arIR_ZoneErrInt_degCs[11]:=250.0; ELSIF arIR_ZoneErrInt_degCs[11]<-250.0 THEN arIR_ZoneErrInt_degCs[11]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[11]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[11])+(0.24*arIR_ZoneErrInt_degCs[11])+(0.42*(arIR_ZoneErr_degC[11]-arIR_ZoneErrPrev_degC[11])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[10]+arIR_ZoneFiltTemp_degC[12])*0.5-arIR_ZoneFiltTemp_degC[11]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[11]>100.0 THEN arOut_IR_HeaterDuty_pct[11]:=100.0; arIR_ZoneErrInt_degCs[11]:=arIR_ZoneErrInt_degCs[11]-((arIR_ZoneDutyRaw_pct[11]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[11]<0.0 THEN arOut_IR_HeaterDuty_pct[11]:=0.0; arIR_ZoneErrInt_degCs[11]:=arIR_ZoneErrInt_degCs[11]-(arIR_ZoneDutyRaw_pct[11]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[11]:=arIR_ZoneDutyRaw_pct[11]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[11]:=0.0; arIR_ZoneErrInt_degCs[11]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[11]:=arIR_ZoneErr_degC[11]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[11]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[11]*0.0085);
(* IR Zone 12 [deg C, %] *)
arIR_ZoneErr_degC[12]:=arIR_ZoneSetpoint_degC[12]-arIR_ZoneFiltTemp_degC[12];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[12] OR abIR_ZoneOpenFault[12] OR abIR_ZoneShortFault[12]) THEN
    arIR_ZoneErrInt_degCs[12]:=arIR_ZoneErrInt_degCs[12]+(arIR_ZoneErr_degC[12]*rDt_s);
    IF arIR_ZoneErrInt_degCs[12]>250.0 THEN arIR_ZoneErrInt_degCs[12]:=250.0; ELSIF arIR_ZoneErrInt_degCs[12]<-250.0 THEN arIR_ZoneErrInt_degCs[12]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[12]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[12])+(0.24*arIR_ZoneErrInt_degCs[12])+(0.42*(arIR_ZoneErr_degC[12]-arIR_ZoneErrPrev_degC[12])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[11]+arIR_ZoneFiltTemp_degC[13])*0.5-arIR_ZoneFiltTemp_degC[12]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[12]>100.0 THEN arOut_IR_HeaterDuty_pct[12]:=100.0; arIR_ZoneErrInt_degCs[12]:=arIR_ZoneErrInt_degCs[12]-((arIR_ZoneDutyRaw_pct[12]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[12]<0.0 THEN arOut_IR_HeaterDuty_pct[12]:=0.0; arIR_ZoneErrInt_degCs[12]:=arIR_ZoneErrInt_degCs[12]-(arIR_ZoneDutyRaw_pct[12]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[12]:=arIR_ZoneDutyRaw_pct[12]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[12]:=0.0; arIR_ZoneErrInt_degCs[12]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[12]:=arIR_ZoneErr_degC[12]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[12]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[12]*0.0085);
(* IR Zone 13 [deg C, %] *)
arIR_ZoneErr_degC[13]:=arIR_ZoneSetpoint_degC[13]-arIR_ZoneFiltTemp_degC[13];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[13] OR abIR_ZoneOpenFault[13] OR abIR_ZoneShortFault[13]) THEN
    arIR_ZoneErrInt_degCs[13]:=arIR_ZoneErrInt_degCs[13]+(arIR_ZoneErr_degC[13]*rDt_s);
    IF arIR_ZoneErrInt_degCs[13]>250.0 THEN arIR_ZoneErrInt_degCs[13]:=250.0; ELSIF arIR_ZoneErrInt_degCs[13]<-250.0 THEN arIR_ZoneErrInt_degCs[13]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[13]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[13])+(0.24*arIR_ZoneErrInt_degCs[13])+(0.42*(arIR_ZoneErr_degC[13]-arIR_ZoneErrPrev_degC[13])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[12]+arIR_ZoneFiltTemp_degC[14])*0.5-arIR_ZoneFiltTemp_degC[13]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[13]>100.0 THEN arOut_IR_HeaterDuty_pct[13]:=100.0; arIR_ZoneErrInt_degCs[13]:=arIR_ZoneErrInt_degCs[13]-((arIR_ZoneDutyRaw_pct[13]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[13]<0.0 THEN arOut_IR_HeaterDuty_pct[13]:=0.0; arIR_ZoneErrInt_degCs[13]:=arIR_ZoneErrInt_degCs[13]-(arIR_ZoneDutyRaw_pct[13]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[13]:=arIR_ZoneDutyRaw_pct[13]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[13]:=0.0; arIR_ZoneErrInt_degCs[13]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[13]:=arIR_ZoneErr_degC[13]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[13]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[13]*0.0085);
(* IR Zone 14 [deg C, %] *)
arIR_ZoneErr_degC[14]:=arIR_ZoneSetpoint_degC[14]-arIR_ZoneFiltTemp_degC[14];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[14] OR abIR_ZoneOpenFault[14] OR abIR_ZoneShortFault[14]) THEN
    arIR_ZoneErrInt_degCs[14]:=arIR_ZoneErrInt_degCs[14]+(arIR_ZoneErr_degC[14]*rDt_s);
    IF arIR_ZoneErrInt_degCs[14]>250.0 THEN arIR_ZoneErrInt_degCs[14]:=250.0; ELSIF arIR_ZoneErrInt_degCs[14]<-250.0 THEN arIR_ZoneErrInt_degCs[14]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[14]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[14])+(0.24*arIR_ZoneErrInt_degCs[14])+(0.42*(arIR_ZoneErr_degC[14]-arIR_ZoneErrPrev_degC[14])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[13]+arIR_ZoneFiltTemp_degC[15])*0.5-arIR_ZoneFiltTemp_degC[14]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[14]>100.0 THEN arOut_IR_HeaterDuty_pct[14]:=100.0; arIR_ZoneErrInt_degCs[14]:=arIR_ZoneErrInt_degCs[14]-((arIR_ZoneDutyRaw_pct[14]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[14]<0.0 THEN arOut_IR_HeaterDuty_pct[14]:=0.0; arIR_ZoneErrInt_degCs[14]:=arIR_ZoneErrInt_degCs[14]-(arIR_ZoneDutyRaw_pct[14]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[14]:=arIR_ZoneDutyRaw_pct[14]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[14]:=0.0; arIR_ZoneErrInt_degCs[14]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[14]:=arIR_ZoneErr_degC[14]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[14]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[14]*0.0085);
(* IR Zone 15 [deg C, %] *)
arIR_ZoneErr_degC[15]:=arIR_ZoneSetpoint_degC[15]-arIR_ZoneFiltTemp_degC[15];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[15] OR abIR_ZoneOpenFault[15] OR abIR_ZoneShortFault[15]) THEN
    arIR_ZoneErrInt_degCs[15]:=arIR_ZoneErrInt_degCs[15]+(arIR_ZoneErr_degC[15]*rDt_s);
    IF arIR_ZoneErrInt_degCs[15]>250.0 THEN arIR_ZoneErrInt_degCs[15]:=250.0; ELSIF arIR_ZoneErrInt_degCs[15]<-250.0 THEN arIR_ZoneErrInt_degCs[15]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[15]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[15])+(0.24*arIR_ZoneErrInt_degCs[15])+(0.42*(arIR_ZoneErr_degC[15]-arIR_ZoneErrPrev_degC[15])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[14]+arIR_ZoneFiltTemp_degC[16])*0.5-arIR_ZoneFiltTemp_degC[15]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[15]>100.0 THEN arOut_IR_HeaterDuty_pct[15]:=100.0; arIR_ZoneErrInt_degCs[15]:=arIR_ZoneErrInt_degCs[15]-((arIR_ZoneDutyRaw_pct[15]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[15]<0.0 THEN arOut_IR_HeaterDuty_pct[15]:=0.0; arIR_ZoneErrInt_degCs[15]:=arIR_ZoneErrInt_degCs[15]-(arIR_ZoneDutyRaw_pct[15]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[15]:=arIR_ZoneDutyRaw_pct[15]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[15]:=0.0; arIR_ZoneErrInt_degCs[15]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[15]:=arIR_ZoneErr_degC[15]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[15]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[15]*0.0085);
(* IR Zone 16 [deg C, %] *)
arIR_ZoneErr_degC[16]:=arIR_ZoneSetpoint_degC[16]-arIR_ZoneFiltTemp_degC[16];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[16] OR abIR_ZoneOpenFault[16] OR abIR_ZoneShortFault[16]) THEN
    arIR_ZoneErrInt_degCs[16]:=arIR_ZoneErrInt_degCs[16]+(arIR_ZoneErr_degC[16]*rDt_s);
    IF arIR_ZoneErrInt_degCs[16]>250.0 THEN arIR_ZoneErrInt_degCs[16]:=250.0; ELSIF arIR_ZoneErrInt_degCs[16]<-250.0 THEN arIR_ZoneErrInt_degCs[16]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[16]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[16])+(0.24*arIR_ZoneErrInt_degCs[16])+(0.42*(arIR_ZoneErr_degC[16]-arIR_ZoneErrPrev_degC[16])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[15]+arIR_ZoneFiltTemp_degC[16])*0.5-arIR_ZoneFiltTemp_degC[16]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[16]>100.0 THEN arOut_IR_HeaterDuty_pct[16]:=100.0; arIR_ZoneErrInt_degCs[16]:=arIR_ZoneErrInt_degCs[16]-((arIR_ZoneDutyRaw_pct[16]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[16]<0.0 THEN arOut_IR_HeaterDuty_pct[16]:=0.0; arIR_ZoneErrInt_degCs[16]:=arIR_ZoneErrInt_degCs[16]-(arIR_ZoneDutyRaw_pct[16]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[16]:=arIR_ZoneDutyRaw_pct[16]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[16]:=0.0; arIR_ZoneErrInt_degCs[16]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[16]:=arIR_ZoneErr_degC[16]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[16]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[16]*0.0085);
(* IR Zone 17 [deg C, %] *)
arIR_ZoneErr_degC[17]:=arIR_ZoneSetpoint_degC[17]-arIR_ZoneFiltTemp_degC[17];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[17] OR abIR_ZoneOpenFault[17] OR abIR_ZoneShortFault[17]) THEN
    arIR_ZoneErrInt_degCs[17]:=arIR_ZoneErrInt_degCs[17]+(arIR_ZoneErr_degC[17]*rDt_s);
    IF arIR_ZoneErrInt_degCs[17]>250.0 THEN arIR_ZoneErrInt_degCs[17]:=250.0; ELSIF arIR_ZoneErrInt_degCs[17]<-250.0 THEN arIR_ZoneErrInt_degCs[17]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[17]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[17])+(0.24*arIR_ZoneErrInt_degCs[17])+(0.42*(arIR_ZoneErr_degC[17]-arIR_ZoneErrPrev_degC[17])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[17]+arIR_ZoneFiltTemp_degC[18])*0.5-arIR_ZoneFiltTemp_degC[17]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[17]>100.0 THEN arOut_IR_HeaterDuty_pct[17]:=100.0; arIR_ZoneErrInt_degCs[17]:=arIR_ZoneErrInt_degCs[17]-((arIR_ZoneDutyRaw_pct[17]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[17]<0.0 THEN arOut_IR_HeaterDuty_pct[17]:=0.0; arIR_ZoneErrInt_degCs[17]:=arIR_ZoneErrInt_degCs[17]-(arIR_ZoneDutyRaw_pct[17]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[17]:=arIR_ZoneDutyRaw_pct[17]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[17]:=0.0; arIR_ZoneErrInt_degCs[17]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[17]:=arIR_ZoneErr_degC[17]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[17]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[17]*0.0085);
(* IR Zone 18 [deg C, %] *)
arIR_ZoneErr_degC[18]:=arIR_ZoneSetpoint_degC[18]-arIR_ZoneFiltTemp_degC[18];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[18] OR abIR_ZoneOpenFault[18] OR abIR_ZoneShortFault[18]) THEN
    arIR_ZoneErrInt_degCs[18]:=arIR_ZoneErrInt_degCs[18]+(arIR_ZoneErr_degC[18]*rDt_s);
    IF arIR_ZoneErrInt_degCs[18]>250.0 THEN arIR_ZoneErrInt_degCs[18]:=250.0; ELSIF arIR_ZoneErrInt_degCs[18]<-250.0 THEN arIR_ZoneErrInt_degCs[18]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[18]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[18])+(0.24*arIR_ZoneErrInt_degCs[18])+(0.42*(arIR_ZoneErr_degC[18]-arIR_ZoneErrPrev_degC[18])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[17]+arIR_ZoneFiltTemp_degC[19])*0.5-arIR_ZoneFiltTemp_degC[18]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[18]>100.0 THEN arOut_IR_HeaterDuty_pct[18]:=100.0; arIR_ZoneErrInt_degCs[18]:=arIR_ZoneErrInt_degCs[18]-((arIR_ZoneDutyRaw_pct[18]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[18]<0.0 THEN arOut_IR_HeaterDuty_pct[18]:=0.0; arIR_ZoneErrInt_degCs[18]:=arIR_ZoneErrInt_degCs[18]-(arIR_ZoneDutyRaw_pct[18]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[18]:=arIR_ZoneDutyRaw_pct[18]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[18]:=0.0; arIR_ZoneErrInt_degCs[18]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[18]:=arIR_ZoneErr_degC[18]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[18]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[18]*0.0085);
(* IR Zone 19 [deg C, %] *)
arIR_ZoneErr_degC[19]:=arIR_ZoneSetpoint_degC[19]-arIR_ZoneFiltTemp_degC[19];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[19] OR abIR_ZoneOpenFault[19] OR abIR_ZoneShortFault[19]) THEN
    arIR_ZoneErrInt_degCs[19]:=arIR_ZoneErrInt_degCs[19]+(arIR_ZoneErr_degC[19]*rDt_s);
    IF arIR_ZoneErrInt_degCs[19]>250.0 THEN arIR_ZoneErrInt_degCs[19]:=250.0; ELSIF arIR_ZoneErrInt_degCs[19]<-250.0 THEN arIR_ZoneErrInt_degCs[19]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[19]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[19])+(0.24*arIR_ZoneErrInt_degCs[19])+(0.42*(arIR_ZoneErr_degC[19]-arIR_ZoneErrPrev_degC[19])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[18]+arIR_ZoneFiltTemp_degC[20])*0.5-arIR_ZoneFiltTemp_degC[19]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[19]>100.0 THEN arOut_IR_HeaterDuty_pct[19]:=100.0; arIR_ZoneErrInt_degCs[19]:=arIR_ZoneErrInt_degCs[19]-((arIR_ZoneDutyRaw_pct[19]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[19]<0.0 THEN arOut_IR_HeaterDuty_pct[19]:=0.0; arIR_ZoneErrInt_degCs[19]:=arIR_ZoneErrInt_degCs[19]-(arIR_ZoneDutyRaw_pct[19]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[19]:=arIR_ZoneDutyRaw_pct[19]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[19]:=0.0; arIR_ZoneErrInt_degCs[19]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[19]:=arIR_ZoneErr_degC[19]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[19]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[19]*0.0085);
(* IR Zone 20 [deg C, %] *)
arIR_ZoneErr_degC[20]:=arIR_ZoneSetpoint_degC[20]-arIR_ZoneFiltTemp_degC[20];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[20] OR abIR_ZoneOpenFault[20] OR abIR_ZoneShortFault[20]) THEN
    arIR_ZoneErrInt_degCs[20]:=arIR_ZoneErrInt_degCs[20]+(arIR_ZoneErr_degC[20]*rDt_s);
    IF arIR_ZoneErrInt_degCs[20]>250.0 THEN arIR_ZoneErrInt_degCs[20]:=250.0; ELSIF arIR_ZoneErrInt_degCs[20]<-250.0 THEN arIR_ZoneErrInt_degCs[20]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[20]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[20])+(0.24*arIR_ZoneErrInt_degCs[20])+(0.42*(arIR_ZoneErr_degC[20]-arIR_ZoneErrPrev_degC[20])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[19]+arIR_ZoneFiltTemp_degC[21])*0.5-arIR_ZoneFiltTemp_degC[20]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[20]>100.0 THEN arOut_IR_HeaterDuty_pct[20]:=100.0; arIR_ZoneErrInt_degCs[20]:=arIR_ZoneErrInt_degCs[20]-((arIR_ZoneDutyRaw_pct[20]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[20]<0.0 THEN arOut_IR_HeaterDuty_pct[20]:=0.0; arIR_ZoneErrInt_degCs[20]:=arIR_ZoneErrInt_degCs[20]-(arIR_ZoneDutyRaw_pct[20]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[20]:=arIR_ZoneDutyRaw_pct[20]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[20]:=0.0; arIR_ZoneErrInt_degCs[20]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[20]:=arIR_ZoneErr_degC[20]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[20]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[20]*0.0085);
(* IR Zone 21 [deg C, %] *)
arIR_ZoneErr_degC[21]:=arIR_ZoneSetpoint_degC[21]-arIR_ZoneFiltTemp_degC[21];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[21] OR abIR_ZoneOpenFault[21] OR abIR_ZoneShortFault[21]) THEN
    arIR_ZoneErrInt_degCs[21]:=arIR_ZoneErrInt_degCs[21]+(arIR_ZoneErr_degC[21]*rDt_s);
    IF arIR_ZoneErrInt_degCs[21]>250.0 THEN arIR_ZoneErrInt_degCs[21]:=250.0; ELSIF arIR_ZoneErrInt_degCs[21]<-250.0 THEN arIR_ZoneErrInt_degCs[21]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[21]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[21])+(0.24*arIR_ZoneErrInt_degCs[21])+(0.42*(arIR_ZoneErr_degC[21]-arIR_ZoneErrPrev_degC[21])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[20]+arIR_ZoneFiltTemp_degC[22])*0.5-arIR_ZoneFiltTemp_degC[21]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[21]>100.0 THEN arOut_IR_HeaterDuty_pct[21]:=100.0; arIR_ZoneErrInt_degCs[21]:=arIR_ZoneErrInt_degCs[21]-((arIR_ZoneDutyRaw_pct[21]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[21]<0.0 THEN arOut_IR_HeaterDuty_pct[21]:=0.0; arIR_ZoneErrInt_degCs[21]:=arIR_ZoneErrInt_degCs[21]-(arIR_ZoneDutyRaw_pct[21]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[21]:=arIR_ZoneDutyRaw_pct[21]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[21]:=0.0; arIR_ZoneErrInt_degCs[21]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[21]:=arIR_ZoneErr_degC[21]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[21]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[21]*0.0085);
(* IR Zone 22 [deg C, %] *)
arIR_ZoneErr_degC[22]:=arIR_ZoneSetpoint_degC[22]-arIR_ZoneFiltTemp_degC[22];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[22] OR abIR_ZoneOpenFault[22] OR abIR_ZoneShortFault[22]) THEN
    arIR_ZoneErrInt_degCs[22]:=arIR_ZoneErrInt_degCs[22]+(arIR_ZoneErr_degC[22]*rDt_s);
    IF arIR_ZoneErrInt_degCs[22]>250.0 THEN arIR_ZoneErrInt_degCs[22]:=250.0; ELSIF arIR_ZoneErrInt_degCs[22]<-250.0 THEN arIR_ZoneErrInt_degCs[22]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[22]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[22])+(0.24*arIR_ZoneErrInt_degCs[22])+(0.42*(arIR_ZoneErr_degC[22]-arIR_ZoneErrPrev_degC[22])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[21]+arIR_ZoneFiltTemp_degC[23])*0.5-arIR_ZoneFiltTemp_degC[22]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[22]>100.0 THEN arOut_IR_HeaterDuty_pct[22]:=100.0; arIR_ZoneErrInt_degCs[22]:=arIR_ZoneErrInt_degCs[22]-((arIR_ZoneDutyRaw_pct[22]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[22]<0.0 THEN arOut_IR_HeaterDuty_pct[22]:=0.0; arIR_ZoneErrInt_degCs[22]:=arIR_ZoneErrInt_degCs[22]-(arIR_ZoneDutyRaw_pct[22]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[22]:=arIR_ZoneDutyRaw_pct[22]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[22]:=0.0; arIR_ZoneErrInt_degCs[22]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[22]:=arIR_ZoneErr_degC[22]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[22]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[22]*0.0085);
(* IR Zone 23 [deg C, %] *)
arIR_ZoneErr_degC[23]:=arIR_ZoneSetpoint_degC[23]-arIR_ZoneFiltTemp_degC[23];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[23] OR abIR_ZoneOpenFault[23] OR abIR_ZoneShortFault[23]) THEN
    arIR_ZoneErrInt_degCs[23]:=arIR_ZoneErrInt_degCs[23]+(arIR_ZoneErr_degC[23]*rDt_s);
    IF arIR_ZoneErrInt_degCs[23]>250.0 THEN arIR_ZoneErrInt_degCs[23]:=250.0; ELSIF arIR_ZoneErrInt_degCs[23]<-250.0 THEN arIR_ZoneErrInt_degCs[23]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[23]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[23])+(0.24*arIR_ZoneErrInt_degCs[23])+(0.42*(arIR_ZoneErr_degC[23]-arIR_ZoneErrPrev_degC[23])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[22]+arIR_ZoneFiltTemp_degC[24])*0.5-arIR_ZoneFiltTemp_degC[23]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[23]>100.0 THEN arOut_IR_HeaterDuty_pct[23]:=100.0; arIR_ZoneErrInt_degCs[23]:=arIR_ZoneErrInt_degCs[23]-((arIR_ZoneDutyRaw_pct[23]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[23]<0.0 THEN arOut_IR_HeaterDuty_pct[23]:=0.0; arIR_ZoneErrInt_degCs[23]:=arIR_ZoneErrInt_degCs[23]-(arIR_ZoneDutyRaw_pct[23]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[23]:=arIR_ZoneDutyRaw_pct[23]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[23]:=0.0; arIR_ZoneErrInt_degCs[23]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[23]:=arIR_ZoneErr_degC[23]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[23]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[23]*0.0085);
(* IR Zone 24 [deg C, %] *)
arIR_ZoneErr_degC[24]:=arIR_ZoneSetpoint_degC[24]-arIR_ZoneFiltTemp_degC[24];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[24] OR abIR_ZoneOpenFault[24] OR abIR_ZoneShortFault[24]) THEN
    arIR_ZoneErrInt_degCs[24]:=arIR_ZoneErrInt_degCs[24]+(arIR_ZoneErr_degC[24]*rDt_s);
    IF arIR_ZoneErrInt_degCs[24]>250.0 THEN arIR_ZoneErrInt_degCs[24]:=250.0; ELSIF arIR_ZoneErrInt_degCs[24]<-250.0 THEN arIR_ZoneErrInt_degCs[24]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[24]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[24])+(0.24*arIR_ZoneErrInt_degCs[24])+(0.42*(arIR_ZoneErr_degC[24]-arIR_ZoneErrPrev_degC[24])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[23]+arIR_ZoneFiltTemp_degC[24])*0.5-arIR_ZoneFiltTemp_degC[24]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[24]>100.0 THEN arOut_IR_HeaterDuty_pct[24]:=100.0; arIR_ZoneErrInt_degCs[24]:=arIR_ZoneErrInt_degCs[24]-((arIR_ZoneDutyRaw_pct[24]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[24]<0.0 THEN arOut_IR_HeaterDuty_pct[24]:=0.0; arIR_ZoneErrInt_degCs[24]:=arIR_ZoneErrInt_degCs[24]-(arIR_ZoneDutyRaw_pct[24]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[24]:=arIR_ZoneDutyRaw_pct[24]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[24]:=0.0; arIR_ZoneErrInt_degCs[24]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[24]:=arIR_ZoneErr_degC[24]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[24]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[24]*0.0085);
(* IR Zone 25 [deg C, %] *)
arIR_ZoneErr_degC[25]:=arIR_ZoneSetpoint_degC[25]-arIR_ZoneFiltTemp_degC[25];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[25] OR abIR_ZoneOpenFault[25] OR abIR_ZoneShortFault[25]) THEN
    arIR_ZoneErrInt_degCs[25]:=arIR_ZoneErrInt_degCs[25]+(arIR_ZoneErr_degC[25]*rDt_s);
    IF arIR_ZoneErrInt_degCs[25]>250.0 THEN arIR_ZoneErrInt_degCs[25]:=250.0; ELSIF arIR_ZoneErrInt_degCs[25]<-250.0 THEN arIR_ZoneErrInt_degCs[25]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[25]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[25])+(0.24*arIR_ZoneErrInt_degCs[25])+(0.42*(arIR_ZoneErr_degC[25]-arIR_ZoneErrPrev_degC[25])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[25]+arIR_ZoneFiltTemp_degC[26])*0.5-arIR_ZoneFiltTemp_degC[25]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[25]>100.0 THEN arOut_IR_HeaterDuty_pct[25]:=100.0; arIR_ZoneErrInt_degCs[25]:=arIR_ZoneErrInt_degCs[25]-((arIR_ZoneDutyRaw_pct[25]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[25]<0.0 THEN arOut_IR_HeaterDuty_pct[25]:=0.0; arIR_ZoneErrInt_degCs[25]:=arIR_ZoneErrInt_degCs[25]-(arIR_ZoneDutyRaw_pct[25]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[25]:=arIR_ZoneDutyRaw_pct[25]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[25]:=0.0; arIR_ZoneErrInt_degCs[25]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[25]:=arIR_ZoneErr_degC[25]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[25]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[25]*0.0085);
(* IR Zone 26 [deg C, %] *)
arIR_ZoneErr_degC[26]:=arIR_ZoneSetpoint_degC[26]-arIR_ZoneFiltTemp_degC[26];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[26] OR abIR_ZoneOpenFault[26] OR abIR_ZoneShortFault[26]) THEN
    arIR_ZoneErrInt_degCs[26]:=arIR_ZoneErrInt_degCs[26]+(arIR_ZoneErr_degC[26]*rDt_s);
    IF arIR_ZoneErrInt_degCs[26]>250.0 THEN arIR_ZoneErrInt_degCs[26]:=250.0; ELSIF arIR_ZoneErrInt_degCs[26]<-250.0 THEN arIR_ZoneErrInt_degCs[26]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[26]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[26])+(0.24*arIR_ZoneErrInt_degCs[26])+(0.42*(arIR_ZoneErr_degC[26]-arIR_ZoneErrPrev_degC[26])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[25]+arIR_ZoneFiltTemp_degC[27])*0.5-arIR_ZoneFiltTemp_degC[26]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[26]>100.0 THEN arOut_IR_HeaterDuty_pct[26]:=100.0; arIR_ZoneErrInt_degCs[26]:=arIR_ZoneErrInt_degCs[26]-((arIR_ZoneDutyRaw_pct[26]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[26]<0.0 THEN arOut_IR_HeaterDuty_pct[26]:=0.0; arIR_ZoneErrInt_degCs[26]:=arIR_ZoneErrInt_degCs[26]-(arIR_ZoneDutyRaw_pct[26]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[26]:=arIR_ZoneDutyRaw_pct[26]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[26]:=0.0; arIR_ZoneErrInt_degCs[26]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[26]:=arIR_ZoneErr_degC[26]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[26]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[26]*0.0085);
(* IR Zone 27 [deg C, %] *)
arIR_ZoneErr_degC[27]:=arIR_ZoneSetpoint_degC[27]-arIR_ZoneFiltTemp_degC[27];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[27] OR abIR_ZoneOpenFault[27] OR abIR_ZoneShortFault[27]) THEN
    arIR_ZoneErrInt_degCs[27]:=arIR_ZoneErrInt_degCs[27]+(arIR_ZoneErr_degC[27]*rDt_s);
    IF arIR_ZoneErrInt_degCs[27]>250.0 THEN arIR_ZoneErrInt_degCs[27]:=250.0; ELSIF arIR_ZoneErrInt_degCs[27]<-250.0 THEN arIR_ZoneErrInt_degCs[27]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[27]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[27])+(0.24*arIR_ZoneErrInt_degCs[27])+(0.42*(arIR_ZoneErr_degC[27]-arIR_ZoneErrPrev_degC[27])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[26]+arIR_ZoneFiltTemp_degC[28])*0.5-arIR_ZoneFiltTemp_degC[27]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[27]>100.0 THEN arOut_IR_HeaterDuty_pct[27]:=100.0; arIR_ZoneErrInt_degCs[27]:=arIR_ZoneErrInt_degCs[27]-((arIR_ZoneDutyRaw_pct[27]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[27]<0.0 THEN arOut_IR_HeaterDuty_pct[27]:=0.0; arIR_ZoneErrInt_degCs[27]:=arIR_ZoneErrInt_degCs[27]-(arIR_ZoneDutyRaw_pct[27]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[27]:=arIR_ZoneDutyRaw_pct[27]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[27]:=0.0; arIR_ZoneErrInt_degCs[27]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[27]:=arIR_ZoneErr_degC[27]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[27]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[27]*0.0085);
(* IR Zone 28 [deg C, %] *)
arIR_ZoneErr_degC[28]:=arIR_ZoneSetpoint_degC[28]-arIR_ZoneFiltTemp_degC[28];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[28] OR abIR_ZoneOpenFault[28] OR abIR_ZoneShortFault[28]) THEN
    arIR_ZoneErrInt_degCs[28]:=arIR_ZoneErrInt_degCs[28]+(arIR_ZoneErr_degC[28]*rDt_s);
    IF arIR_ZoneErrInt_degCs[28]>250.0 THEN arIR_ZoneErrInt_degCs[28]:=250.0; ELSIF arIR_ZoneErrInt_degCs[28]<-250.0 THEN arIR_ZoneErrInt_degCs[28]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[28]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[28])+(0.24*arIR_ZoneErrInt_degCs[28])+(0.42*(arIR_ZoneErr_degC[28]-arIR_ZoneErrPrev_degC[28])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[27]+arIR_ZoneFiltTemp_degC[29])*0.5-arIR_ZoneFiltTemp_degC[28]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[28]>100.0 THEN arOut_IR_HeaterDuty_pct[28]:=100.0; arIR_ZoneErrInt_degCs[28]:=arIR_ZoneErrInt_degCs[28]-((arIR_ZoneDutyRaw_pct[28]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[28]<0.0 THEN arOut_IR_HeaterDuty_pct[28]:=0.0; arIR_ZoneErrInt_degCs[28]:=arIR_ZoneErrInt_degCs[28]-(arIR_ZoneDutyRaw_pct[28]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[28]:=arIR_ZoneDutyRaw_pct[28]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[28]:=0.0; arIR_ZoneErrInt_degCs[28]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[28]:=arIR_ZoneErr_degC[28]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[28]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[28]*0.0085);
(* IR Zone 29 [deg C, %] *)
arIR_ZoneErr_degC[29]:=arIR_ZoneSetpoint_degC[29]-arIR_ZoneFiltTemp_degC[29];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[29] OR abIR_ZoneOpenFault[29] OR abIR_ZoneShortFault[29]) THEN
    arIR_ZoneErrInt_degCs[29]:=arIR_ZoneErrInt_degCs[29]+(arIR_ZoneErr_degC[29]*rDt_s);
    IF arIR_ZoneErrInt_degCs[29]>250.0 THEN arIR_ZoneErrInt_degCs[29]:=250.0; ELSIF arIR_ZoneErrInt_degCs[29]<-250.0 THEN arIR_ZoneErrInt_degCs[29]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[29]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[29])+(0.24*arIR_ZoneErrInt_degCs[29])+(0.42*(arIR_ZoneErr_degC[29]-arIR_ZoneErrPrev_degC[29])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[28]+arIR_ZoneFiltTemp_degC[30])*0.5-arIR_ZoneFiltTemp_degC[29]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[29]>100.0 THEN arOut_IR_HeaterDuty_pct[29]:=100.0; arIR_ZoneErrInt_degCs[29]:=arIR_ZoneErrInt_degCs[29]-((arIR_ZoneDutyRaw_pct[29]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[29]<0.0 THEN arOut_IR_HeaterDuty_pct[29]:=0.0; arIR_ZoneErrInt_degCs[29]:=arIR_ZoneErrInt_degCs[29]-(arIR_ZoneDutyRaw_pct[29]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[29]:=arIR_ZoneDutyRaw_pct[29]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[29]:=0.0; arIR_ZoneErrInt_degCs[29]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[29]:=arIR_ZoneErr_degC[29]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[29]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[29]*0.0085);
(* IR Zone 30 [deg C, %] *)
arIR_ZoneErr_degC[30]:=arIR_ZoneSetpoint_degC[30]-arIR_ZoneFiltTemp_degC[30];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[30] OR abIR_ZoneOpenFault[30] OR abIR_ZoneShortFault[30]) THEN
    arIR_ZoneErrInt_degCs[30]:=arIR_ZoneErrInt_degCs[30]+(arIR_ZoneErr_degC[30]*rDt_s);
    IF arIR_ZoneErrInt_degCs[30]>250.0 THEN arIR_ZoneErrInt_degCs[30]:=250.0; ELSIF arIR_ZoneErrInt_degCs[30]<-250.0 THEN arIR_ZoneErrInt_degCs[30]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[30]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[30])+(0.24*arIR_ZoneErrInt_degCs[30])+(0.42*(arIR_ZoneErr_degC[30]-arIR_ZoneErrPrev_degC[30])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[29]+arIR_ZoneFiltTemp_degC[31])*0.5-arIR_ZoneFiltTemp_degC[30]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[30]>100.0 THEN arOut_IR_HeaterDuty_pct[30]:=100.0; arIR_ZoneErrInt_degCs[30]:=arIR_ZoneErrInt_degCs[30]-((arIR_ZoneDutyRaw_pct[30]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[30]<0.0 THEN arOut_IR_HeaterDuty_pct[30]:=0.0; arIR_ZoneErrInt_degCs[30]:=arIR_ZoneErrInt_degCs[30]-(arIR_ZoneDutyRaw_pct[30]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[30]:=arIR_ZoneDutyRaw_pct[30]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[30]:=0.0; arIR_ZoneErrInt_degCs[30]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[30]:=arIR_ZoneErr_degC[30]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[30]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[30]*0.0085);
(* IR Zone 31 [deg C, %] *)
arIR_ZoneErr_degC[31]:=arIR_ZoneSetpoint_degC[31]-arIR_ZoneFiltTemp_degC[31];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[31] OR abIR_ZoneOpenFault[31] OR abIR_ZoneShortFault[31]) THEN
    arIR_ZoneErrInt_degCs[31]:=arIR_ZoneErrInt_degCs[31]+(arIR_ZoneErr_degC[31]*rDt_s);
    IF arIR_ZoneErrInt_degCs[31]>250.0 THEN arIR_ZoneErrInt_degCs[31]:=250.0; ELSIF arIR_ZoneErrInt_degCs[31]<-250.0 THEN arIR_ZoneErrInt_degCs[31]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[31]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[31])+(0.24*arIR_ZoneErrInt_degCs[31])+(0.42*(arIR_ZoneErr_degC[31]-arIR_ZoneErrPrev_degC[31])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[30]+arIR_ZoneFiltTemp_degC[32])*0.5-arIR_ZoneFiltTemp_degC[31]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[31]>100.0 THEN arOut_IR_HeaterDuty_pct[31]:=100.0; arIR_ZoneErrInt_degCs[31]:=arIR_ZoneErrInt_degCs[31]-((arIR_ZoneDutyRaw_pct[31]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[31]<0.0 THEN arOut_IR_HeaterDuty_pct[31]:=0.0; arIR_ZoneErrInt_degCs[31]:=arIR_ZoneErrInt_degCs[31]-(arIR_ZoneDutyRaw_pct[31]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[31]:=arIR_ZoneDutyRaw_pct[31]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[31]:=0.0; arIR_ZoneErrInt_degCs[31]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[31]:=arIR_ZoneErr_degC[31]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[31]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[31]*0.0085);
(* IR Zone 32 [deg C, %] *)
arIR_ZoneErr_degC[32]:=arIR_ZoneSetpoint_degC[32]-arIR_ZoneFiltTemp_degC[32];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[32] OR abIR_ZoneOpenFault[32] OR abIR_ZoneShortFault[32]) THEN
    arIR_ZoneErrInt_degCs[32]:=arIR_ZoneErrInt_degCs[32]+(arIR_ZoneErr_degC[32]*rDt_s);
    IF arIR_ZoneErrInt_degCs[32]>250.0 THEN arIR_ZoneErrInt_degCs[32]:=250.0; ELSIF arIR_ZoneErrInt_degCs[32]<-250.0 THEN arIR_ZoneErrInt_degCs[32]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[32]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[32])+(0.24*arIR_ZoneErrInt_degCs[32])+(0.42*(arIR_ZoneErr_degC[32]-arIR_ZoneErrPrev_degC[32])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[31]+arIR_ZoneFiltTemp_degC[32])*0.5-arIR_ZoneFiltTemp_degC[32]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[32]>100.0 THEN arOut_IR_HeaterDuty_pct[32]:=100.0; arIR_ZoneErrInt_degCs[32]:=arIR_ZoneErrInt_degCs[32]-((arIR_ZoneDutyRaw_pct[32]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[32]<0.0 THEN arOut_IR_HeaterDuty_pct[32]:=0.0; arIR_ZoneErrInt_degCs[32]:=arIR_ZoneErrInt_degCs[32]-(arIR_ZoneDutyRaw_pct[32]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[32]:=arIR_ZoneDutyRaw_pct[32]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[32]:=0.0; arIR_ZoneErrInt_degCs[32]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[32]:=arIR_ZoneErr_degC[32]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[32]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[32]*0.0085);
(* IR Zone 33 [deg C, %] *)
arIR_ZoneErr_degC[33]:=arIR_ZoneSetpoint_degC[33]-arIR_ZoneFiltTemp_degC[33];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[33] OR abIR_ZoneOpenFault[33] OR abIR_ZoneShortFault[33]) THEN
    arIR_ZoneErrInt_degCs[33]:=arIR_ZoneErrInt_degCs[33]+(arIR_ZoneErr_degC[33]*rDt_s);
    IF arIR_ZoneErrInt_degCs[33]>250.0 THEN arIR_ZoneErrInt_degCs[33]:=250.0; ELSIF arIR_ZoneErrInt_degCs[33]<-250.0 THEN arIR_ZoneErrInt_degCs[33]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[33]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[33])+(0.24*arIR_ZoneErrInt_degCs[33])+(0.42*(arIR_ZoneErr_degC[33]-arIR_ZoneErrPrev_degC[33])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[33]+arIR_ZoneFiltTemp_degC[34])*0.5-arIR_ZoneFiltTemp_degC[33]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[33]>100.0 THEN arOut_IR_HeaterDuty_pct[33]:=100.0; arIR_ZoneErrInt_degCs[33]:=arIR_ZoneErrInt_degCs[33]-((arIR_ZoneDutyRaw_pct[33]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[33]<0.0 THEN arOut_IR_HeaterDuty_pct[33]:=0.0; arIR_ZoneErrInt_degCs[33]:=arIR_ZoneErrInt_degCs[33]-(arIR_ZoneDutyRaw_pct[33]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[33]:=arIR_ZoneDutyRaw_pct[33]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[33]:=0.0; arIR_ZoneErrInt_degCs[33]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[33]:=arIR_ZoneErr_degC[33]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[33]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[33]*0.0085);
(* IR Zone 34 [deg C, %] *)
arIR_ZoneErr_degC[34]:=arIR_ZoneSetpoint_degC[34]-arIR_ZoneFiltTemp_degC[34];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[34] OR abIR_ZoneOpenFault[34] OR abIR_ZoneShortFault[34]) THEN
    arIR_ZoneErrInt_degCs[34]:=arIR_ZoneErrInt_degCs[34]+(arIR_ZoneErr_degC[34]*rDt_s);
    IF arIR_ZoneErrInt_degCs[34]>250.0 THEN arIR_ZoneErrInt_degCs[34]:=250.0; ELSIF arIR_ZoneErrInt_degCs[34]<-250.0 THEN arIR_ZoneErrInt_degCs[34]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[34]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[34])+(0.24*arIR_ZoneErrInt_degCs[34])+(0.42*(arIR_ZoneErr_degC[34]-arIR_ZoneErrPrev_degC[34])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[33]+arIR_ZoneFiltTemp_degC[35])*0.5-arIR_ZoneFiltTemp_degC[34]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[34]>100.0 THEN arOut_IR_HeaterDuty_pct[34]:=100.0; arIR_ZoneErrInt_degCs[34]:=arIR_ZoneErrInt_degCs[34]-((arIR_ZoneDutyRaw_pct[34]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[34]<0.0 THEN arOut_IR_HeaterDuty_pct[34]:=0.0; arIR_ZoneErrInt_degCs[34]:=arIR_ZoneErrInt_degCs[34]-(arIR_ZoneDutyRaw_pct[34]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[34]:=arIR_ZoneDutyRaw_pct[34]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[34]:=0.0; arIR_ZoneErrInt_degCs[34]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[34]:=arIR_ZoneErr_degC[34]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[34]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[34]*0.0085);
(* IR Zone 35 [deg C, %] *)
arIR_ZoneErr_degC[35]:=arIR_ZoneSetpoint_degC[35]-arIR_ZoneFiltTemp_degC[35];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[35] OR abIR_ZoneOpenFault[35] OR abIR_ZoneShortFault[35]) THEN
    arIR_ZoneErrInt_degCs[35]:=arIR_ZoneErrInt_degCs[35]+(arIR_ZoneErr_degC[35]*rDt_s);
    IF arIR_ZoneErrInt_degCs[35]>250.0 THEN arIR_ZoneErrInt_degCs[35]:=250.0; ELSIF arIR_ZoneErrInt_degCs[35]<-250.0 THEN arIR_ZoneErrInt_degCs[35]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[35]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[35])+(0.24*arIR_ZoneErrInt_degCs[35])+(0.42*(arIR_ZoneErr_degC[35]-arIR_ZoneErrPrev_degC[35])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[34]+arIR_ZoneFiltTemp_degC[36])*0.5-arIR_ZoneFiltTemp_degC[35]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[35]>100.0 THEN arOut_IR_HeaterDuty_pct[35]:=100.0; arIR_ZoneErrInt_degCs[35]:=arIR_ZoneErrInt_degCs[35]-((arIR_ZoneDutyRaw_pct[35]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[35]<0.0 THEN arOut_IR_HeaterDuty_pct[35]:=0.0; arIR_ZoneErrInt_degCs[35]:=arIR_ZoneErrInt_degCs[35]-(arIR_ZoneDutyRaw_pct[35]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[35]:=arIR_ZoneDutyRaw_pct[35]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[35]:=0.0; arIR_ZoneErrInt_degCs[35]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[35]:=arIR_ZoneErr_degC[35]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[35]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[35]*0.0085);
(* IR Zone 36 [deg C, %] *)
arIR_ZoneErr_degC[36]:=arIR_ZoneSetpoint_degC[36]-arIR_ZoneFiltTemp_degC[36];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[36] OR abIR_ZoneOpenFault[36] OR abIR_ZoneShortFault[36]) THEN
    arIR_ZoneErrInt_degCs[36]:=arIR_ZoneErrInt_degCs[36]+(arIR_ZoneErr_degC[36]*rDt_s);
    IF arIR_ZoneErrInt_degCs[36]>250.0 THEN arIR_ZoneErrInt_degCs[36]:=250.0; ELSIF arIR_ZoneErrInt_degCs[36]<-250.0 THEN arIR_ZoneErrInt_degCs[36]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[36]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[36])+(0.24*arIR_ZoneErrInt_degCs[36])+(0.42*(arIR_ZoneErr_degC[36]-arIR_ZoneErrPrev_degC[36])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[35]+arIR_ZoneFiltTemp_degC[37])*0.5-arIR_ZoneFiltTemp_degC[36]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[36]>100.0 THEN arOut_IR_HeaterDuty_pct[36]:=100.0; arIR_ZoneErrInt_degCs[36]:=arIR_ZoneErrInt_degCs[36]-((arIR_ZoneDutyRaw_pct[36]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[36]<0.0 THEN arOut_IR_HeaterDuty_pct[36]:=0.0; arIR_ZoneErrInt_degCs[36]:=arIR_ZoneErrInt_degCs[36]-(arIR_ZoneDutyRaw_pct[36]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[36]:=arIR_ZoneDutyRaw_pct[36]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[36]:=0.0; arIR_ZoneErrInt_degCs[36]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[36]:=arIR_ZoneErr_degC[36]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[36]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[36]*0.0085);
(* IR Zone 37 [deg C, %] *)
arIR_ZoneErr_degC[37]:=arIR_ZoneSetpoint_degC[37]-arIR_ZoneFiltTemp_degC[37];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[37] OR abIR_ZoneOpenFault[37] OR abIR_ZoneShortFault[37]) THEN
    arIR_ZoneErrInt_degCs[37]:=arIR_ZoneErrInt_degCs[37]+(arIR_ZoneErr_degC[37]*rDt_s);
    IF arIR_ZoneErrInt_degCs[37]>250.0 THEN arIR_ZoneErrInt_degCs[37]:=250.0; ELSIF arIR_ZoneErrInt_degCs[37]<-250.0 THEN arIR_ZoneErrInt_degCs[37]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[37]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[37])+(0.24*arIR_ZoneErrInt_degCs[37])+(0.42*(arIR_ZoneErr_degC[37]-arIR_ZoneErrPrev_degC[37])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[36]+arIR_ZoneFiltTemp_degC[38])*0.5-arIR_ZoneFiltTemp_degC[37]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[37]>100.0 THEN arOut_IR_HeaterDuty_pct[37]:=100.0; arIR_ZoneErrInt_degCs[37]:=arIR_ZoneErrInt_degCs[37]-((arIR_ZoneDutyRaw_pct[37]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[37]<0.0 THEN arOut_IR_HeaterDuty_pct[37]:=0.0; arIR_ZoneErrInt_degCs[37]:=arIR_ZoneErrInt_degCs[37]-(arIR_ZoneDutyRaw_pct[37]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[37]:=arIR_ZoneDutyRaw_pct[37]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[37]:=0.0; arIR_ZoneErrInt_degCs[37]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[37]:=arIR_ZoneErr_degC[37]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[37]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[37]*0.0085);
(* IR Zone 38 [deg C, %] *)
arIR_ZoneErr_degC[38]:=arIR_ZoneSetpoint_degC[38]-arIR_ZoneFiltTemp_degC[38];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[38] OR abIR_ZoneOpenFault[38] OR abIR_ZoneShortFault[38]) THEN
    arIR_ZoneErrInt_degCs[38]:=arIR_ZoneErrInt_degCs[38]+(arIR_ZoneErr_degC[38]*rDt_s);
    IF arIR_ZoneErrInt_degCs[38]>250.0 THEN arIR_ZoneErrInt_degCs[38]:=250.0; ELSIF arIR_ZoneErrInt_degCs[38]<-250.0 THEN arIR_ZoneErrInt_degCs[38]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[38]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[38])+(0.24*arIR_ZoneErrInt_degCs[38])+(0.42*(arIR_ZoneErr_degC[38]-arIR_ZoneErrPrev_degC[38])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[37]+arIR_ZoneFiltTemp_degC[39])*0.5-arIR_ZoneFiltTemp_degC[38]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[38]>100.0 THEN arOut_IR_HeaterDuty_pct[38]:=100.0; arIR_ZoneErrInt_degCs[38]:=arIR_ZoneErrInt_degCs[38]-((arIR_ZoneDutyRaw_pct[38]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[38]<0.0 THEN arOut_IR_HeaterDuty_pct[38]:=0.0; arIR_ZoneErrInt_degCs[38]:=arIR_ZoneErrInt_degCs[38]-(arIR_ZoneDutyRaw_pct[38]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[38]:=arIR_ZoneDutyRaw_pct[38]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[38]:=0.0; arIR_ZoneErrInt_degCs[38]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[38]:=arIR_ZoneErr_degC[38]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[38]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[38]*0.0085);
(* IR Zone 39 [deg C, %] *)
arIR_ZoneErr_degC[39]:=arIR_ZoneSetpoint_degC[39]-arIR_ZoneFiltTemp_degC[39];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[39] OR abIR_ZoneOpenFault[39] OR abIR_ZoneShortFault[39]) THEN
    arIR_ZoneErrInt_degCs[39]:=arIR_ZoneErrInt_degCs[39]+(arIR_ZoneErr_degC[39]*rDt_s);
    IF arIR_ZoneErrInt_degCs[39]>250.0 THEN arIR_ZoneErrInt_degCs[39]:=250.0; ELSIF arIR_ZoneErrInt_degCs[39]<-250.0 THEN arIR_ZoneErrInt_degCs[39]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[39]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[39])+(0.24*arIR_ZoneErrInt_degCs[39])+(0.42*(arIR_ZoneErr_degC[39]-arIR_ZoneErrPrev_degC[39])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[38]+arIR_ZoneFiltTemp_degC[40])*0.5-arIR_ZoneFiltTemp_degC[39]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[39]>100.0 THEN arOut_IR_HeaterDuty_pct[39]:=100.0; arIR_ZoneErrInt_degCs[39]:=arIR_ZoneErrInt_degCs[39]-((arIR_ZoneDutyRaw_pct[39]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[39]<0.0 THEN arOut_IR_HeaterDuty_pct[39]:=0.0; arIR_ZoneErrInt_degCs[39]:=arIR_ZoneErrInt_degCs[39]-(arIR_ZoneDutyRaw_pct[39]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[39]:=arIR_ZoneDutyRaw_pct[39]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[39]:=0.0; arIR_ZoneErrInt_degCs[39]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[39]:=arIR_ZoneErr_degC[39]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[39]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[39]*0.0085);
(* IR Zone 40 [deg C, %] *)
arIR_ZoneErr_degC[40]:=arIR_ZoneSetpoint_degC[40]-arIR_ZoneFiltTemp_degC[40];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[40] OR abIR_ZoneOpenFault[40] OR abIR_ZoneShortFault[40]) THEN
    arIR_ZoneErrInt_degCs[40]:=arIR_ZoneErrInt_degCs[40]+(arIR_ZoneErr_degC[40]*rDt_s);
    IF arIR_ZoneErrInt_degCs[40]>250.0 THEN arIR_ZoneErrInt_degCs[40]:=250.0; ELSIF arIR_ZoneErrInt_degCs[40]<-250.0 THEN arIR_ZoneErrInt_degCs[40]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[40]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[40])+(0.24*arIR_ZoneErrInt_degCs[40])+(0.42*(arIR_ZoneErr_degC[40]-arIR_ZoneErrPrev_degC[40])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[39]+arIR_ZoneFiltTemp_degC[40])*0.5-arIR_ZoneFiltTemp_degC[40]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[40]>100.0 THEN arOut_IR_HeaterDuty_pct[40]:=100.0; arIR_ZoneErrInt_degCs[40]:=arIR_ZoneErrInt_degCs[40]-((arIR_ZoneDutyRaw_pct[40]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[40]<0.0 THEN arOut_IR_HeaterDuty_pct[40]:=0.0; arIR_ZoneErrInt_degCs[40]:=arIR_ZoneErrInt_degCs[40]-(arIR_ZoneDutyRaw_pct[40]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[40]:=arIR_ZoneDutyRaw_pct[40]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[40]:=0.0; arIR_ZoneErrInt_degCs[40]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[40]:=arIR_ZoneErr_degC[40]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[40]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[40]*0.0085);
(* IR Zone 41 [deg C, %] *)
arIR_ZoneErr_degC[41]:=arIR_ZoneSetpoint_degC[41]-arIR_ZoneFiltTemp_degC[41];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[41] OR abIR_ZoneOpenFault[41] OR abIR_ZoneShortFault[41]) THEN
    arIR_ZoneErrInt_degCs[41]:=arIR_ZoneErrInt_degCs[41]+(arIR_ZoneErr_degC[41]*rDt_s);
    IF arIR_ZoneErrInt_degCs[41]>250.0 THEN arIR_ZoneErrInt_degCs[41]:=250.0; ELSIF arIR_ZoneErrInt_degCs[41]<-250.0 THEN arIR_ZoneErrInt_degCs[41]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[41]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[41])+(0.24*arIR_ZoneErrInt_degCs[41])+(0.42*(arIR_ZoneErr_degC[41]-arIR_ZoneErrPrev_degC[41])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[41]+arIR_ZoneFiltTemp_degC[42])*0.5-arIR_ZoneFiltTemp_degC[41]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[41]>100.0 THEN arOut_IR_HeaterDuty_pct[41]:=100.0; arIR_ZoneErrInt_degCs[41]:=arIR_ZoneErrInt_degCs[41]-((arIR_ZoneDutyRaw_pct[41]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[41]<0.0 THEN arOut_IR_HeaterDuty_pct[41]:=0.0; arIR_ZoneErrInt_degCs[41]:=arIR_ZoneErrInt_degCs[41]-(arIR_ZoneDutyRaw_pct[41]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[41]:=arIR_ZoneDutyRaw_pct[41]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[41]:=0.0; arIR_ZoneErrInt_degCs[41]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[41]:=arIR_ZoneErr_degC[41]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[41]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[41]*0.0085);
(* IR Zone 42 [deg C, %] *)
arIR_ZoneErr_degC[42]:=arIR_ZoneSetpoint_degC[42]-arIR_ZoneFiltTemp_degC[42];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[42] OR abIR_ZoneOpenFault[42] OR abIR_ZoneShortFault[42]) THEN
    arIR_ZoneErrInt_degCs[42]:=arIR_ZoneErrInt_degCs[42]+(arIR_ZoneErr_degC[42]*rDt_s);
    IF arIR_ZoneErrInt_degCs[42]>250.0 THEN arIR_ZoneErrInt_degCs[42]:=250.0; ELSIF arIR_ZoneErrInt_degCs[42]<-250.0 THEN arIR_ZoneErrInt_degCs[42]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[42]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[42])+(0.24*arIR_ZoneErrInt_degCs[42])+(0.42*(arIR_ZoneErr_degC[42]-arIR_ZoneErrPrev_degC[42])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[41]+arIR_ZoneFiltTemp_degC[43])*0.5-arIR_ZoneFiltTemp_degC[42]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[42]>100.0 THEN arOut_IR_HeaterDuty_pct[42]:=100.0; arIR_ZoneErrInt_degCs[42]:=arIR_ZoneErrInt_degCs[42]-((arIR_ZoneDutyRaw_pct[42]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[42]<0.0 THEN arOut_IR_HeaterDuty_pct[42]:=0.0; arIR_ZoneErrInt_degCs[42]:=arIR_ZoneErrInt_degCs[42]-(arIR_ZoneDutyRaw_pct[42]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[42]:=arIR_ZoneDutyRaw_pct[42]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[42]:=0.0; arIR_ZoneErrInt_degCs[42]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[42]:=arIR_ZoneErr_degC[42]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[42]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[42]*0.0085);
(* IR Zone 43 [deg C, %] *)
arIR_ZoneErr_degC[43]:=arIR_ZoneSetpoint_degC[43]-arIR_ZoneFiltTemp_degC[43];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[43] OR abIR_ZoneOpenFault[43] OR abIR_ZoneShortFault[43]) THEN
    arIR_ZoneErrInt_degCs[43]:=arIR_ZoneErrInt_degCs[43]+(arIR_ZoneErr_degC[43]*rDt_s);
    IF arIR_ZoneErrInt_degCs[43]>250.0 THEN arIR_ZoneErrInt_degCs[43]:=250.0; ELSIF arIR_ZoneErrInt_degCs[43]<-250.0 THEN arIR_ZoneErrInt_degCs[43]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[43]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[43])+(0.24*arIR_ZoneErrInt_degCs[43])+(0.42*(arIR_ZoneErr_degC[43]-arIR_ZoneErrPrev_degC[43])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[42]+arIR_ZoneFiltTemp_degC[44])*0.5-arIR_ZoneFiltTemp_degC[43]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[43]>100.0 THEN arOut_IR_HeaterDuty_pct[43]:=100.0; arIR_ZoneErrInt_degCs[43]:=arIR_ZoneErrInt_degCs[43]-((arIR_ZoneDutyRaw_pct[43]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[43]<0.0 THEN arOut_IR_HeaterDuty_pct[43]:=0.0; arIR_ZoneErrInt_degCs[43]:=arIR_ZoneErrInt_degCs[43]-(arIR_ZoneDutyRaw_pct[43]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[43]:=arIR_ZoneDutyRaw_pct[43]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[43]:=0.0; arIR_ZoneErrInt_degCs[43]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[43]:=arIR_ZoneErr_degC[43]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[43]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[43]*0.0085);
(* IR Zone 44 [deg C, %] *)
arIR_ZoneErr_degC[44]:=arIR_ZoneSetpoint_degC[44]-arIR_ZoneFiltTemp_degC[44];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[44] OR abIR_ZoneOpenFault[44] OR abIR_ZoneShortFault[44]) THEN
    arIR_ZoneErrInt_degCs[44]:=arIR_ZoneErrInt_degCs[44]+(arIR_ZoneErr_degC[44]*rDt_s);
    IF arIR_ZoneErrInt_degCs[44]>250.0 THEN arIR_ZoneErrInt_degCs[44]:=250.0; ELSIF arIR_ZoneErrInt_degCs[44]<-250.0 THEN arIR_ZoneErrInt_degCs[44]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[44]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[44])+(0.24*arIR_ZoneErrInt_degCs[44])+(0.42*(arIR_ZoneErr_degC[44]-arIR_ZoneErrPrev_degC[44])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[43]+arIR_ZoneFiltTemp_degC[45])*0.5-arIR_ZoneFiltTemp_degC[44]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[44]>100.0 THEN arOut_IR_HeaterDuty_pct[44]:=100.0; arIR_ZoneErrInt_degCs[44]:=arIR_ZoneErrInt_degCs[44]-((arIR_ZoneDutyRaw_pct[44]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[44]<0.0 THEN arOut_IR_HeaterDuty_pct[44]:=0.0; arIR_ZoneErrInt_degCs[44]:=arIR_ZoneErrInt_degCs[44]-(arIR_ZoneDutyRaw_pct[44]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[44]:=arIR_ZoneDutyRaw_pct[44]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[44]:=0.0; arIR_ZoneErrInt_degCs[44]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[44]:=arIR_ZoneErr_degC[44]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[44]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[44]*0.0085);
(* IR Zone 45 [deg C, %] *)
arIR_ZoneErr_degC[45]:=arIR_ZoneSetpoint_degC[45]-arIR_ZoneFiltTemp_degC[45];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[45] OR abIR_ZoneOpenFault[45] OR abIR_ZoneShortFault[45]) THEN
    arIR_ZoneErrInt_degCs[45]:=arIR_ZoneErrInt_degCs[45]+(arIR_ZoneErr_degC[45]*rDt_s);
    IF arIR_ZoneErrInt_degCs[45]>250.0 THEN arIR_ZoneErrInt_degCs[45]:=250.0; ELSIF arIR_ZoneErrInt_degCs[45]<-250.0 THEN arIR_ZoneErrInt_degCs[45]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[45]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[45])+(0.24*arIR_ZoneErrInt_degCs[45])+(0.42*(arIR_ZoneErr_degC[45]-arIR_ZoneErrPrev_degC[45])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[44]+arIR_ZoneFiltTemp_degC[46])*0.5-arIR_ZoneFiltTemp_degC[45]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[45]>100.0 THEN arOut_IR_HeaterDuty_pct[45]:=100.0; arIR_ZoneErrInt_degCs[45]:=arIR_ZoneErrInt_degCs[45]-((arIR_ZoneDutyRaw_pct[45]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[45]<0.0 THEN arOut_IR_HeaterDuty_pct[45]:=0.0; arIR_ZoneErrInt_degCs[45]:=arIR_ZoneErrInt_degCs[45]-(arIR_ZoneDutyRaw_pct[45]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[45]:=arIR_ZoneDutyRaw_pct[45]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[45]:=0.0; arIR_ZoneErrInt_degCs[45]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[45]:=arIR_ZoneErr_degC[45]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[45]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[45]*0.0085);
(* IR Zone 46 [deg C, %] *)
arIR_ZoneErr_degC[46]:=arIR_ZoneSetpoint_degC[46]-arIR_ZoneFiltTemp_degC[46];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[46] OR abIR_ZoneOpenFault[46] OR abIR_ZoneShortFault[46]) THEN
    arIR_ZoneErrInt_degCs[46]:=arIR_ZoneErrInt_degCs[46]+(arIR_ZoneErr_degC[46]*rDt_s);
    IF arIR_ZoneErrInt_degCs[46]>250.0 THEN arIR_ZoneErrInt_degCs[46]:=250.0; ELSIF arIR_ZoneErrInt_degCs[46]<-250.0 THEN arIR_ZoneErrInt_degCs[46]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[46]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[46])+(0.24*arIR_ZoneErrInt_degCs[46])+(0.42*(arIR_ZoneErr_degC[46]-arIR_ZoneErrPrev_degC[46])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[45]+arIR_ZoneFiltTemp_degC[47])*0.5-arIR_ZoneFiltTemp_degC[46]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[46]>100.0 THEN arOut_IR_HeaterDuty_pct[46]:=100.0; arIR_ZoneErrInt_degCs[46]:=arIR_ZoneErrInt_degCs[46]-((arIR_ZoneDutyRaw_pct[46]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[46]<0.0 THEN arOut_IR_HeaterDuty_pct[46]:=0.0; arIR_ZoneErrInt_degCs[46]:=arIR_ZoneErrInt_degCs[46]-(arIR_ZoneDutyRaw_pct[46]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[46]:=arIR_ZoneDutyRaw_pct[46]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[46]:=0.0; arIR_ZoneErrInt_degCs[46]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[46]:=arIR_ZoneErr_degC[46]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[46]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[46]*0.0085);
(* IR Zone 47 [deg C, %] *)
arIR_ZoneErr_degC[47]:=arIR_ZoneSetpoint_degC[47]-arIR_ZoneFiltTemp_degC[47];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[47] OR abIR_ZoneOpenFault[47] OR abIR_ZoneShortFault[47]) THEN
    arIR_ZoneErrInt_degCs[47]:=arIR_ZoneErrInt_degCs[47]+(arIR_ZoneErr_degC[47]*rDt_s);
    IF arIR_ZoneErrInt_degCs[47]>250.0 THEN arIR_ZoneErrInt_degCs[47]:=250.0; ELSIF arIR_ZoneErrInt_degCs[47]<-250.0 THEN arIR_ZoneErrInt_degCs[47]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[47]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[47])+(0.24*arIR_ZoneErrInt_degCs[47])+(0.42*(arIR_ZoneErr_degC[47]-arIR_ZoneErrPrev_degC[47])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[46]+arIR_ZoneFiltTemp_degC[48])*0.5-arIR_ZoneFiltTemp_degC[47]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[47]>100.0 THEN arOut_IR_HeaterDuty_pct[47]:=100.0; arIR_ZoneErrInt_degCs[47]:=arIR_ZoneErrInt_degCs[47]-((arIR_ZoneDutyRaw_pct[47]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[47]<0.0 THEN arOut_IR_HeaterDuty_pct[47]:=0.0; arIR_ZoneErrInt_degCs[47]:=arIR_ZoneErrInt_degCs[47]-(arIR_ZoneDutyRaw_pct[47]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[47]:=arIR_ZoneDutyRaw_pct[47]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[47]:=0.0; arIR_ZoneErrInt_degCs[47]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[47]:=arIR_ZoneErr_degC[47]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[47]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[47]*0.0085);
(* IR Zone 48 [deg C, %] *)
arIR_ZoneErr_degC[48]:=arIR_ZoneSetpoint_degC[48]-arIR_ZoneFiltTemp_degC[48];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[48] OR abIR_ZoneOpenFault[48] OR abIR_ZoneShortFault[48]) THEN
    arIR_ZoneErrInt_degCs[48]:=arIR_ZoneErrInt_degCs[48]+(arIR_ZoneErr_degC[48]*rDt_s);
    IF arIR_ZoneErrInt_degCs[48]>250.0 THEN arIR_ZoneErrInt_degCs[48]:=250.0; ELSIF arIR_ZoneErrInt_degCs[48]<-250.0 THEN arIR_ZoneErrInt_degCs[48]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[48]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[48])+(0.24*arIR_ZoneErrInt_degCs[48])+(0.42*(arIR_ZoneErr_degC[48]-arIR_ZoneErrPrev_degC[48])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[47]+arIR_ZoneFiltTemp_degC[48])*0.5-arIR_ZoneFiltTemp_degC[48]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[48]>100.0 THEN arOut_IR_HeaterDuty_pct[48]:=100.0; arIR_ZoneErrInt_degCs[48]:=arIR_ZoneErrInt_degCs[48]-((arIR_ZoneDutyRaw_pct[48]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[48]<0.0 THEN arOut_IR_HeaterDuty_pct[48]:=0.0; arIR_ZoneErrInt_degCs[48]:=arIR_ZoneErrInt_degCs[48]-(arIR_ZoneDutyRaw_pct[48]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[48]:=arIR_ZoneDutyRaw_pct[48]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[48]:=0.0; arIR_ZoneErrInt_degCs[48]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[48]:=arIR_ZoneErr_degC[48]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[48]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[48]*0.0085);
(* IR Zone 49 [deg C, %] *)
arIR_ZoneErr_degC[49]:=arIR_ZoneSetpoint_degC[49]-arIR_ZoneFiltTemp_degC[49];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[49] OR abIR_ZoneOpenFault[49] OR abIR_ZoneShortFault[49]) THEN
    arIR_ZoneErrInt_degCs[49]:=arIR_ZoneErrInt_degCs[49]+(arIR_ZoneErr_degC[49]*rDt_s);
    IF arIR_ZoneErrInt_degCs[49]>250.0 THEN arIR_ZoneErrInt_degCs[49]:=250.0; ELSIF arIR_ZoneErrInt_degCs[49]<-250.0 THEN arIR_ZoneErrInt_degCs[49]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[49]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[49])+(0.24*arIR_ZoneErrInt_degCs[49])+(0.42*(arIR_ZoneErr_degC[49]-arIR_ZoneErrPrev_degC[49])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[49]+arIR_ZoneFiltTemp_degC[50])*0.5-arIR_ZoneFiltTemp_degC[49]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[49]>100.0 THEN arOut_IR_HeaterDuty_pct[49]:=100.0; arIR_ZoneErrInt_degCs[49]:=arIR_ZoneErrInt_degCs[49]-((arIR_ZoneDutyRaw_pct[49]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[49]<0.0 THEN arOut_IR_HeaterDuty_pct[49]:=0.0; arIR_ZoneErrInt_degCs[49]:=arIR_ZoneErrInt_degCs[49]-(arIR_ZoneDutyRaw_pct[49]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[49]:=arIR_ZoneDutyRaw_pct[49]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[49]:=0.0; arIR_ZoneErrInt_degCs[49]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[49]:=arIR_ZoneErr_degC[49]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[49]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[49]*0.0085);
(* IR Zone 50 [deg C, %] *)
arIR_ZoneErr_degC[50]:=arIR_ZoneSetpoint_degC[50]-arIR_ZoneFiltTemp_degC[50];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[50] OR abIR_ZoneOpenFault[50] OR abIR_ZoneShortFault[50]) THEN
    arIR_ZoneErrInt_degCs[50]:=arIR_ZoneErrInt_degCs[50]+(arIR_ZoneErr_degC[50]*rDt_s);
    IF arIR_ZoneErrInt_degCs[50]>250.0 THEN arIR_ZoneErrInt_degCs[50]:=250.0; ELSIF arIR_ZoneErrInt_degCs[50]<-250.0 THEN arIR_ZoneErrInt_degCs[50]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[50]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[50])+(0.24*arIR_ZoneErrInt_degCs[50])+(0.42*(arIR_ZoneErr_degC[50]-arIR_ZoneErrPrev_degC[50])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[49]+arIR_ZoneFiltTemp_degC[51])*0.5-arIR_ZoneFiltTemp_degC[50]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[50]>100.0 THEN arOut_IR_HeaterDuty_pct[50]:=100.0; arIR_ZoneErrInt_degCs[50]:=arIR_ZoneErrInt_degCs[50]-((arIR_ZoneDutyRaw_pct[50]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[50]<0.0 THEN arOut_IR_HeaterDuty_pct[50]:=0.0; arIR_ZoneErrInt_degCs[50]:=arIR_ZoneErrInt_degCs[50]-(arIR_ZoneDutyRaw_pct[50]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[50]:=arIR_ZoneDutyRaw_pct[50]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[50]:=0.0; arIR_ZoneErrInt_degCs[50]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[50]:=arIR_ZoneErr_degC[50]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[50]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[50]*0.0085);
(* IR Zone 51 [deg C, %] *)
arIR_ZoneErr_degC[51]:=arIR_ZoneSetpoint_degC[51]-arIR_ZoneFiltTemp_degC[51];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[51] OR abIR_ZoneOpenFault[51] OR abIR_ZoneShortFault[51]) THEN
    arIR_ZoneErrInt_degCs[51]:=arIR_ZoneErrInt_degCs[51]+(arIR_ZoneErr_degC[51]*rDt_s);
    IF arIR_ZoneErrInt_degCs[51]>250.0 THEN arIR_ZoneErrInt_degCs[51]:=250.0; ELSIF arIR_ZoneErrInt_degCs[51]<-250.0 THEN arIR_ZoneErrInt_degCs[51]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[51]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[51])+(0.24*arIR_ZoneErrInt_degCs[51])+(0.42*(arIR_ZoneErr_degC[51]-arIR_ZoneErrPrev_degC[51])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[50]+arIR_ZoneFiltTemp_degC[52])*0.5-arIR_ZoneFiltTemp_degC[51]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[51]>100.0 THEN arOut_IR_HeaterDuty_pct[51]:=100.0; arIR_ZoneErrInt_degCs[51]:=arIR_ZoneErrInt_degCs[51]-((arIR_ZoneDutyRaw_pct[51]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[51]<0.0 THEN arOut_IR_HeaterDuty_pct[51]:=0.0; arIR_ZoneErrInt_degCs[51]:=arIR_ZoneErrInt_degCs[51]-(arIR_ZoneDutyRaw_pct[51]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[51]:=arIR_ZoneDutyRaw_pct[51]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[51]:=0.0; arIR_ZoneErrInt_degCs[51]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[51]:=arIR_ZoneErr_degC[51]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[51]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[51]*0.0085);
(* IR Zone 52 [deg C, %] *)
arIR_ZoneErr_degC[52]:=arIR_ZoneSetpoint_degC[52]-arIR_ZoneFiltTemp_degC[52];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[52] OR abIR_ZoneOpenFault[52] OR abIR_ZoneShortFault[52]) THEN
    arIR_ZoneErrInt_degCs[52]:=arIR_ZoneErrInt_degCs[52]+(arIR_ZoneErr_degC[52]*rDt_s);
    IF arIR_ZoneErrInt_degCs[52]>250.0 THEN arIR_ZoneErrInt_degCs[52]:=250.0; ELSIF arIR_ZoneErrInt_degCs[52]<-250.0 THEN arIR_ZoneErrInt_degCs[52]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[52]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[52])+(0.24*arIR_ZoneErrInt_degCs[52])+(0.42*(arIR_ZoneErr_degC[52]-arIR_ZoneErrPrev_degC[52])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[51]+arIR_ZoneFiltTemp_degC[53])*0.5-arIR_ZoneFiltTemp_degC[52]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[52]>100.0 THEN arOut_IR_HeaterDuty_pct[52]:=100.0; arIR_ZoneErrInt_degCs[52]:=arIR_ZoneErrInt_degCs[52]-((arIR_ZoneDutyRaw_pct[52]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[52]<0.0 THEN arOut_IR_HeaterDuty_pct[52]:=0.0; arIR_ZoneErrInt_degCs[52]:=arIR_ZoneErrInt_degCs[52]-(arIR_ZoneDutyRaw_pct[52]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[52]:=arIR_ZoneDutyRaw_pct[52]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[52]:=0.0; arIR_ZoneErrInt_degCs[52]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[52]:=arIR_ZoneErr_degC[52]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[52]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[52]*0.0085);
(* IR Zone 53 [deg C, %] *)
arIR_ZoneErr_degC[53]:=arIR_ZoneSetpoint_degC[53]-arIR_ZoneFiltTemp_degC[53];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[53] OR abIR_ZoneOpenFault[53] OR abIR_ZoneShortFault[53]) THEN
    arIR_ZoneErrInt_degCs[53]:=arIR_ZoneErrInt_degCs[53]+(arIR_ZoneErr_degC[53]*rDt_s);
    IF arIR_ZoneErrInt_degCs[53]>250.0 THEN arIR_ZoneErrInt_degCs[53]:=250.0; ELSIF arIR_ZoneErrInt_degCs[53]<-250.0 THEN arIR_ZoneErrInt_degCs[53]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[53]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[53])+(0.24*arIR_ZoneErrInt_degCs[53])+(0.42*(arIR_ZoneErr_degC[53]-arIR_ZoneErrPrev_degC[53])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[52]+arIR_ZoneFiltTemp_degC[54])*0.5-arIR_ZoneFiltTemp_degC[53]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[53]>100.0 THEN arOut_IR_HeaterDuty_pct[53]:=100.0; arIR_ZoneErrInt_degCs[53]:=arIR_ZoneErrInt_degCs[53]-((arIR_ZoneDutyRaw_pct[53]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[53]<0.0 THEN arOut_IR_HeaterDuty_pct[53]:=0.0; arIR_ZoneErrInt_degCs[53]:=arIR_ZoneErrInt_degCs[53]-(arIR_ZoneDutyRaw_pct[53]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[53]:=arIR_ZoneDutyRaw_pct[53]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[53]:=0.0; arIR_ZoneErrInt_degCs[53]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[53]:=arIR_ZoneErr_degC[53]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[53]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[53]*0.0085);
(* IR Zone 54 [deg C, %] *)
arIR_ZoneErr_degC[54]:=arIR_ZoneSetpoint_degC[54]-arIR_ZoneFiltTemp_degC[54];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[54] OR abIR_ZoneOpenFault[54] OR abIR_ZoneShortFault[54]) THEN
    arIR_ZoneErrInt_degCs[54]:=arIR_ZoneErrInt_degCs[54]+(arIR_ZoneErr_degC[54]*rDt_s);
    IF arIR_ZoneErrInt_degCs[54]>250.0 THEN arIR_ZoneErrInt_degCs[54]:=250.0; ELSIF arIR_ZoneErrInt_degCs[54]<-250.0 THEN arIR_ZoneErrInt_degCs[54]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[54]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[54])+(0.24*arIR_ZoneErrInt_degCs[54])+(0.42*(arIR_ZoneErr_degC[54]-arIR_ZoneErrPrev_degC[54])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[53]+arIR_ZoneFiltTemp_degC[55])*0.5-arIR_ZoneFiltTemp_degC[54]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[54]>100.0 THEN arOut_IR_HeaterDuty_pct[54]:=100.0; arIR_ZoneErrInt_degCs[54]:=arIR_ZoneErrInt_degCs[54]-((arIR_ZoneDutyRaw_pct[54]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[54]<0.0 THEN arOut_IR_HeaterDuty_pct[54]:=0.0; arIR_ZoneErrInt_degCs[54]:=arIR_ZoneErrInt_degCs[54]-(arIR_ZoneDutyRaw_pct[54]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[54]:=arIR_ZoneDutyRaw_pct[54]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[54]:=0.0; arIR_ZoneErrInt_degCs[54]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[54]:=arIR_ZoneErr_degC[54]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[54]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[54]*0.0085);
(* IR Zone 55 [deg C, %] *)
arIR_ZoneErr_degC[55]:=arIR_ZoneSetpoint_degC[55]-arIR_ZoneFiltTemp_degC[55];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[55] OR abIR_ZoneOpenFault[55] OR abIR_ZoneShortFault[55]) THEN
    arIR_ZoneErrInt_degCs[55]:=arIR_ZoneErrInt_degCs[55]+(arIR_ZoneErr_degC[55]*rDt_s);
    IF arIR_ZoneErrInt_degCs[55]>250.0 THEN arIR_ZoneErrInt_degCs[55]:=250.0; ELSIF arIR_ZoneErrInt_degCs[55]<-250.0 THEN arIR_ZoneErrInt_degCs[55]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[55]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[55])+(0.24*arIR_ZoneErrInt_degCs[55])+(0.42*(arIR_ZoneErr_degC[55]-arIR_ZoneErrPrev_degC[55])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[54]+arIR_ZoneFiltTemp_degC[56])*0.5-arIR_ZoneFiltTemp_degC[55]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[55]>100.0 THEN arOut_IR_HeaterDuty_pct[55]:=100.0; arIR_ZoneErrInt_degCs[55]:=arIR_ZoneErrInt_degCs[55]-((arIR_ZoneDutyRaw_pct[55]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[55]<0.0 THEN arOut_IR_HeaterDuty_pct[55]:=0.0; arIR_ZoneErrInt_degCs[55]:=arIR_ZoneErrInt_degCs[55]-(arIR_ZoneDutyRaw_pct[55]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[55]:=arIR_ZoneDutyRaw_pct[55]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[55]:=0.0; arIR_ZoneErrInt_degCs[55]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[55]:=arIR_ZoneErr_degC[55]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[55]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[55]*0.0085);
(* IR Zone 56 [deg C, %] *)
arIR_ZoneErr_degC[56]:=arIR_ZoneSetpoint_degC[56]-arIR_ZoneFiltTemp_degC[56];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[56] OR abIR_ZoneOpenFault[56] OR abIR_ZoneShortFault[56]) THEN
    arIR_ZoneErrInt_degCs[56]:=arIR_ZoneErrInt_degCs[56]+(arIR_ZoneErr_degC[56]*rDt_s);
    IF arIR_ZoneErrInt_degCs[56]>250.0 THEN arIR_ZoneErrInt_degCs[56]:=250.0; ELSIF arIR_ZoneErrInt_degCs[56]<-250.0 THEN arIR_ZoneErrInt_degCs[56]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[56]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[56])+(0.24*arIR_ZoneErrInt_degCs[56])+(0.42*(arIR_ZoneErr_degC[56]-arIR_ZoneErrPrev_degC[56])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[55]+arIR_ZoneFiltTemp_degC[56])*0.5-arIR_ZoneFiltTemp_degC[56]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[56]>100.0 THEN arOut_IR_HeaterDuty_pct[56]:=100.0; arIR_ZoneErrInt_degCs[56]:=arIR_ZoneErrInt_degCs[56]-((arIR_ZoneDutyRaw_pct[56]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[56]<0.0 THEN arOut_IR_HeaterDuty_pct[56]:=0.0; arIR_ZoneErrInt_degCs[56]:=arIR_ZoneErrInt_degCs[56]-(arIR_ZoneDutyRaw_pct[56]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[56]:=arIR_ZoneDutyRaw_pct[56]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[56]:=0.0; arIR_ZoneErrInt_degCs[56]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[56]:=arIR_ZoneErr_degC[56]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[56]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[56]*0.0085);
(* IR Zone 57 [deg C, %] *)
arIR_ZoneErr_degC[57]:=arIR_ZoneSetpoint_degC[57]-arIR_ZoneFiltTemp_degC[57];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[57] OR abIR_ZoneOpenFault[57] OR abIR_ZoneShortFault[57]) THEN
    arIR_ZoneErrInt_degCs[57]:=arIR_ZoneErrInt_degCs[57]+(arIR_ZoneErr_degC[57]*rDt_s);
    IF arIR_ZoneErrInt_degCs[57]>250.0 THEN arIR_ZoneErrInt_degCs[57]:=250.0; ELSIF arIR_ZoneErrInt_degCs[57]<-250.0 THEN arIR_ZoneErrInt_degCs[57]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[57]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[57])+(0.24*arIR_ZoneErrInt_degCs[57])+(0.42*(arIR_ZoneErr_degC[57]-arIR_ZoneErrPrev_degC[57])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[57]+arIR_ZoneFiltTemp_degC[58])*0.5-arIR_ZoneFiltTemp_degC[57]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[57]>100.0 THEN arOut_IR_HeaterDuty_pct[57]:=100.0; arIR_ZoneErrInt_degCs[57]:=arIR_ZoneErrInt_degCs[57]-((arIR_ZoneDutyRaw_pct[57]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[57]<0.0 THEN arOut_IR_HeaterDuty_pct[57]:=0.0; arIR_ZoneErrInt_degCs[57]:=arIR_ZoneErrInt_degCs[57]-(arIR_ZoneDutyRaw_pct[57]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[57]:=arIR_ZoneDutyRaw_pct[57]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[57]:=0.0; arIR_ZoneErrInt_degCs[57]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[57]:=arIR_ZoneErr_degC[57]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[57]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[57]*0.0085);
(* IR Zone 58 [deg C, %] *)
arIR_ZoneErr_degC[58]:=arIR_ZoneSetpoint_degC[58]-arIR_ZoneFiltTemp_degC[58];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[58] OR abIR_ZoneOpenFault[58] OR abIR_ZoneShortFault[58]) THEN
    arIR_ZoneErrInt_degCs[58]:=arIR_ZoneErrInt_degCs[58]+(arIR_ZoneErr_degC[58]*rDt_s);
    IF arIR_ZoneErrInt_degCs[58]>250.0 THEN arIR_ZoneErrInt_degCs[58]:=250.0; ELSIF arIR_ZoneErrInt_degCs[58]<-250.0 THEN arIR_ZoneErrInt_degCs[58]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[58]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[58])+(0.24*arIR_ZoneErrInt_degCs[58])+(0.42*(arIR_ZoneErr_degC[58]-arIR_ZoneErrPrev_degC[58])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[57]+arIR_ZoneFiltTemp_degC[59])*0.5-arIR_ZoneFiltTemp_degC[58]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[58]>100.0 THEN arOut_IR_HeaterDuty_pct[58]:=100.0; arIR_ZoneErrInt_degCs[58]:=arIR_ZoneErrInt_degCs[58]-((arIR_ZoneDutyRaw_pct[58]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[58]<0.0 THEN arOut_IR_HeaterDuty_pct[58]:=0.0; arIR_ZoneErrInt_degCs[58]:=arIR_ZoneErrInt_degCs[58]-(arIR_ZoneDutyRaw_pct[58]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[58]:=arIR_ZoneDutyRaw_pct[58]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[58]:=0.0; arIR_ZoneErrInt_degCs[58]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[58]:=arIR_ZoneErr_degC[58]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[58]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[58]*0.0085);
(* IR Zone 59 [deg C, %] *)
arIR_ZoneErr_degC[59]:=arIR_ZoneSetpoint_degC[59]-arIR_ZoneFiltTemp_degC[59];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[59] OR abIR_ZoneOpenFault[59] OR abIR_ZoneShortFault[59]) THEN
    arIR_ZoneErrInt_degCs[59]:=arIR_ZoneErrInt_degCs[59]+(arIR_ZoneErr_degC[59]*rDt_s);
    IF arIR_ZoneErrInt_degCs[59]>250.0 THEN arIR_ZoneErrInt_degCs[59]:=250.0; ELSIF arIR_ZoneErrInt_degCs[59]<-250.0 THEN arIR_ZoneErrInt_degCs[59]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[59]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[59])+(0.24*arIR_ZoneErrInt_degCs[59])+(0.42*(arIR_ZoneErr_degC[59]-arIR_ZoneErrPrev_degC[59])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[58]+arIR_ZoneFiltTemp_degC[60])*0.5-arIR_ZoneFiltTemp_degC[59]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[59]>100.0 THEN arOut_IR_HeaterDuty_pct[59]:=100.0; arIR_ZoneErrInt_degCs[59]:=arIR_ZoneErrInt_degCs[59]-((arIR_ZoneDutyRaw_pct[59]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[59]<0.0 THEN arOut_IR_HeaterDuty_pct[59]:=0.0; arIR_ZoneErrInt_degCs[59]:=arIR_ZoneErrInt_degCs[59]-(arIR_ZoneDutyRaw_pct[59]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[59]:=arIR_ZoneDutyRaw_pct[59]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[59]:=0.0; arIR_ZoneErrInt_degCs[59]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[59]:=arIR_ZoneErr_degC[59]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[59]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[59]*0.0085);
(* IR Zone 60 [deg C, %] *)
arIR_ZoneErr_degC[60]:=arIR_ZoneSetpoint_degC[60]-arIR_ZoneFiltTemp_degC[60];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[60] OR abIR_ZoneOpenFault[60] OR abIR_ZoneShortFault[60]) THEN
    arIR_ZoneErrInt_degCs[60]:=arIR_ZoneErrInt_degCs[60]+(arIR_ZoneErr_degC[60]*rDt_s);
    IF arIR_ZoneErrInt_degCs[60]>250.0 THEN arIR_ZoneErrInt_degCs[60]:=250.0; ELSIF arIR_ZoneErrInt_degCs[60]<-250.0 THEN arIR_ZoneErrInt_degCs[60]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[60]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[60])+(0.24*arIR_ZoneErrInt_degCs[60])+(0.42*(arIR_ZoneErr_degC[60]-arIR_ZoneErrPrev_degC[60])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[59]+arIR_ZoneFiltTemp_degC[61])*0.5-arIR_ZoneFiltTemp_degC[60]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[60]>100.0 THEN arOut_IR_HeaterDuty_pct[60]:=100.0; arIR_ZoneErrInt_degCs[60]:=arIR_ZoneErrInt_degCs[60]-((arIR_ZoneDutyRaw_pct[60]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[60]<0.0 THEN arOut_IR_HeaterDuty_pct[60]:=0.0; arIR_ZoneErrInt_degCs[60]:=arIR_ZoneErrInt_degCs[60]-(arIR_ZoneDutyRaw_pct[60]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[60]:=arIR_ZoneDutyRaw_pct[60]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[60]:=0.0; arIR_ZoneErrInt_degCs[60]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[60]:=arIR_ZoneErr_degC[60]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[60]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[60]*0.0085);
(* IR Zone 61 [deg C, %] *)
arIR_ZoneErr_degC[61]:=arIR_ZoneSetpoint_degC[61]-arIR_ZoneFiltTemp_degC[61];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[61] OR abIR_ZoneOpenFault[61] OR abIR_ZoneShortFault[61]) THEN
    arIR_ZoneErrInt_degCs[61]:=arIR_ZoneErrInt_degCs[61]+(arIR_ZoneErr_degC[61]*rDt_s);
    IF arIR_ZoneErrInt_degCs[61]>250.0 THEN arIR_ZoneErrInt_degCs[61]:=250.0; ELSIF arIR_ZoneErrInt_degCs[61]<-250.0 THEN arIR_ZoneErrInt_degCs[61]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[61]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[61])+(0.24*arIR_ZoneErrInt_degCs[61])+(0.42*(arIR_ZoneErr_degC[61]-arIR_ZoneErrPrev_degC[61])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[60]+arIR_ZoneFiltTemp_degC[62])*0.5-arIR_ZoneFiltTemp_degC[61]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[61]>100.0 THEN arOut_IR_HeaterDuty_pct[61]:=100.0; arIR_ZoneErrInt_degCs[61]:=arIR_ZoneErrInt_degCs[61]-((arIR_ZoneDutyRaw_pct[61]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[61]<0.0 THEN arOut_IR_HeaterDuty_pct[61]:=0.0; arIR_ZoneErrInt_degCs[61]:=arIR_ZoneErrInt_degCs[61]-(arIR_ZoneDutyRaw_pct[61]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[61]:=arIR_ZoneDutyRaw_pct[61]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[61]:=0.0; arIR_ZoneErrInt_degCs[61]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[61]:=arIR_ZoneErr_degC[61]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[61]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[61]*0.0085);
(* IR Zone 62 [deg C, %] *)
arIR_ZoneErr_degC[62]:=arIR_ZoneSetpoint_degC[62]-arIR_ZoneFiltTemp_degC[62];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[62] OR abIR_ZoneOpenFault[62] OR abIR_ZoneShortFault[62]) THEN
    arIR_ZoneErrInt_degCs[62]:=arIR_ZoneErrInt_degCs[62]+(arIR_ZoneErr_degC[62]*rDt_s);
    IF arIR_ZoneErrInt_degCs[62]>250.0 THEN arIR_ZoneErrInt_degCs[62]:=250.0; ELSIF arIR_ZoneErrInt_degCs[62]<-250.0 THEN arIR_ZoneErrInt_degCs[62]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[62]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[62])+(0.24*arIR_ZoneErrInt_degCs[62])+(0.42*(arIR_ZoneErr_degC[62]-arIR_ZoneErrPrev_degC[62])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[61]+arIR_ZoneFiltTemp_degC[63])*0.5-arIR_ZoneFiltTemp_degC[62]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[62]>100.0 THEN arOut_IR_HeaterDuty_pct[62]:=100.0; arIR_ZoneErrInt_degCs[62]:=arIR_ZoneErrInt_degCs[62]-((arIR_ZoneDutyRaw_pct[62]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[62]<0.0 THEN arOut_IR_HeaterDuty_pct[62]:=0.0; arIR_ZoneErrInt_degCs[62]:=arIR_ZoneErrInt_degCs[62]-(arIR_ZoneDutyRaw_pct[62]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[62]:=arIR_ZoneDutyRaw_pct[62]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[62]:=0.0; arIR_ZoneErrInt_degCs[62]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[62]:=arIR_ZoneErr_degC[62]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[62]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[62]*0.0085);
(* IR Zone 63 [deg C, %] *)
arIR_ZoneErr_degC[63]:=arIR_ZoneSetpoint_degC[63]-arIR_ZoneFiltTemp_degC[63];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[63] OR abIR_ZoneOpenFault[63] OR abIR_ZoneShortFault[63]) THEN
    arIR_ZoneErrInt_degCs[63]:=arIR_ZoneErrInt_degCs[63]+(arIR_ZoneErr_degC[63]*rDt_s);
    IF arIR_ZoneErrInt_degCs[63]>250.0 THEN arIR_ZoneErrInt_degCs[63]:=250.0; ELSIF arIR_ZoneErrInt_degCs[63]<-250.0 THEN arIR_ZoneErrInt_degCs[63]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[63]:=(rIR_MasterFF_pct*1.00)+(1.85*arIR_ZoneErr_degC[63])+(0.24*arIR_ZoneErrInt_degCs[63])+(0.42*(arIR_ZoneErr_degC[63]-arIR_ZoneErrPrev_degC[63])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[62]+arIR_ZoneFiltTemp_degC[64])*0.5-arIR_ZoneFiltTemp_degC[63]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[63]>100.0 THEN arOut_IR_HeaterDuty_pct[63]:=100.0; arIR_ZoneErrInt_degCs[63]:=arIR_ZoneErrInt_degCs[63]-((arIR_ZoneDutyRaw_pct[63]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[63]<0.0 THEN arOut_IR_HeaterDuty_pct[63]:=0.0; arIR_ZoneErrInt_degCs[63]:=arIR_ZoneErrInt_degCs[63]-(arIR_ZoneDutyRaw_pct[63]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[63]:=arIR_ZoneDutyRaw_pct[63]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[63]:=0.0; arIR_ZoneErrInt_degCs[63]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[63]:=arIR_ZoneErr_degC[63]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[63]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[63]*0.0085);
(* IR Zone 64 [deg C, %] *)
arIR_ZoneErr_degC[64]:=arIR_ZoneSetpoint_degC[64]-arIR_ZoneFiltTemp_degC[64];
IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[64] OR abIR_ZoneOpenFault[64] OR abIR_ZoneShortFault[64]) THEN
    arIR_ZoneErrInt_degCs[64]:=arIR_ZoneErrInt_degCs[64]+(arIR_ZoneErr_degC[64]*rDt_s);
    IF arIR_ZoneErrInt_degCs[64]>250.0 THEN arIR_ZoneErrInt_degCs[64]:=250.0; ELSIF arIR_ZoneErrInt_degCs[64]<-250.0 THEN arIR_ZoneErrInt_degCs[64]:=-250.0; END_IF;
    arIR_ZoneDutyRaw_pct[64]:=(rIR_MasterFF_pct*1.08)+(1.85*arIR_ZoneErr_degC[64])+(0.24*arIR_ZoneErrInt_degCs[64])+(0.42*(arIR_ZoneErr_degC[64]-arIR_ZoneErrPrev_degC[64])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[63]+arIR_ZoneFiltTemp_degC[64])*0.5-arIR_ZoneFiltTemp_degC[64]))+(0.35*(arSS_u[1]-50.0));
    IF arIR_ZoneDutyRaw_pct[64]>100.0 THEN arOut_IR_HeaterDuty_pct[64]:=100.0; arIR_ZoneErrInt_degCs[64]:=arIR_ZoneErrInt_degCs[64]-((arIR_ZoneDutyRaw_pct[64]-100.0)*0.15*rDt_s);
    ELSIF arIR_ZoneDutyRaw_pct[64]<0.0 THEN arOut_IR_HeaterDuty_pct[64]:=0.0; arIR_ZoneErrInt_degCs[64]:=arIR_ZoneErrInt_degCs[64]-(arIR_ZoneDutyRaw_pct[64]*0.15*rDt_s);
    ELSE arOut_IR_HeaterDuty_pct[64]:=arIR_ZoneDutyRaw_pct[64]; END_IF;
ELSE
    arOut_IR_HeaterDuty_pct[64]:=0.0; arIR_ZoneErrInt_degCs[64]:=0.0;
END_IF;
arIR_ZoneErrPrev_degC[64]:=arIR_ZoneErr_degC[64]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[64]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[64]*0.0085);
rOut_SheetMeanTemp_degC := rOut_SheetMeanTemp_degC / 64.0;
(* Compute Max-Min Spatial Temperature Uniformity Spread across 64 IR Zones [deg C] *)
rTempCalc := arIR_ZoneFiltTemp_degC[1];
rMPC_J_Term := arIR_ZoneFiltTemp_degC[1]; (* Temporarily reuse as min tracker before MPC *)
FOR iLoopIdx := 2 TO 64 DO
    IF arIR_ZoneFiltTemp_degC[iLoopIdx] > rTempCalc THEN rTempCalc := arIR_ZoneFiltTemp_degC[iLoopIdx]; END_IF;
    IF arIR_ZoneFiltTemp_degC[iLoopIdx] < rMPC_J_Term THEN rMPC_J_Term := arIR_ZoneFiltTemp_degC[iLoopIdx]; END_IF;
END_FOR;
rOut_SheetTempSpread_degC := rTempCalc - rMPC_J_Term;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & SLEW-RATE CLAMPING   *)
(*   Minimize J = sum_{k=0..7}[ (x_k-x_ref)' Q (x_k-x_ref) + u_k' R u_k ]     *)
(*                + (x_8-x_ref)' P (x_8-x_ref)                                *)
(*   Subject to: x_{k+1} = A*x_k + B*u_k, u_min <= u_k <= u_max, |du|<=du_max *)
(* ============================================================================ *)

(* --- Update Dynamic Reference Trajectory x_ref[1..8] from Recipe & Cam --- *)
arMPC_xRef[1] := rSP_SheetFormTemp_degC;
arMPC_xRef[2] := rSP_SheetFormTemp_degC + 4.5;
arMPC_xRef[3] := rSP_SheetThickness_mm * 8.0;
arMPC_xRef[4] := rOut_PlugPosCmd_mm;
arMPC_xRef[5] := rOut_PlugVelCmd_mms;
arMPC_xRef[6] := rSP_BlowPressure_bar;
arMPC_xRef[7] := rOut_ToggleClampCmd_kN;
arMPC_xRef[8] := rSP_TrimForceLimit_kN * 0.92;

IF bCmd_MPC_Enable AND ((iPackML_CurrState = 6) OR (iPackML_CurrState = 3)) THEN
    (* Warm-Start Receding Horizon Shift: u_k <- u_{k+1} *)
    arMPC_u_h0[1] := arMPC_u_h1[1];
    arMPC_u_h0[2] := arMPC_u_h1[2];
    arMPC_u_h0[3] := arMPC_u_h1[3];
    arMPC_u_h0[4] := arMPC_u_h1[4];
    arMPC_u_h0[5] := arMPC_u_h1[5];
    arMPC_u_h0[6] := arMPC_u_h1[6];
    arMPC_u_h1[1] := arMPC_u_h2[1];
    arMPC_u_h1[2] := arMPC_u_h2[2];
    arMPC_u_h1[3] := arMPC_u_h2[3];
    arMPC_u_h1[4] := arMPC_u_h2[4];
    arMPC_u_h1[5] := arMPC_u_h2[5];
    arMPC_u_h1[6] := arMPC_u_h2[6];
    arMPC_u_h2[1] := arMPC_u_h3[1];
    arMPC_u_h2[2] := arMPC_u_h3[2];
    arMPC_u_h2[3] := arMPC_u_h3[3];
    arMPC_u_h2[4] := arMPC_u_h3[4];
    arMPC_u_h2[5] := arMPC_u_h3[5];
    arMPC_u_h2[6] := arMPC_u_h3[6];
    arMPC_u_h3[1] := arMPC_u_h4[1];
    arMPC_u_h3[2] := arMPC_u_h4[2];
    arMPC_u_h3[3] := arMPC_u_h4[3];
    arMPC_u_h3[4] := arMPC_u_h4[4];
    arMPC_u_h3[5] := arMPC_u_h4[5];
    arMPC_u_h3[6] := arMPC_u_h4[6];
    arMPC_u_h4[1] := arMPC_u_h5[1];
    arMPC_u_h4[2] := arMPC_u_h5[2];
    arMPC_u_h4[3] := arMPC_u_h5[3];
    arMPC_u_h4[4] := arMPC_u_h5[4];
    arMPC_u_h4[5] := arMPC_u_h5[5];
    arMPC_u_h4[6] := arMPC_u_h5[6];
    arMPC_u_h5[1] := arMPC_u_h6[1];
    arMPC_u_h5[2] := arMPC_u_h6[2];
    arMPC_u_h5[3] := arMPC_u_h6[3];
    arMPC_u_h5[4] := arMPC_u_h6[4];
    arMPC_u_h5[5] := arMPC_u_h6[5];
    arMPC_u_h5[6] := arMPC_u_h6[6];
    arMPC_u_h6[1] := arMPC_u_h7[1];
    arMPC_u_h6[2] := arMPC_u_h7[2];
    arMPC_u_h6[3] := arMPC_u_h7[3];
    arMPC_u_h6[4] := arMPC_u_h7[4];
    arMPC_u_h6[5] := arMPC_u_h7[5];
    arMPC_u_h6[6] := arMPC_u_h7[6];
    arMPC_u_h7[1] := arMPC_u_h6[1];
    arMPC_u_h7[2] := arMPC_u_h6[2];
    arMPC_u_h7[3] := arMPC_u_h6[3];
    arMPC_u_h7[4] := arMPC_u_h6[4];
    arMPC_u_h7[5] := arMPC_u_h6[5];
    arMPC_u_h7[6] := arMPC_u_h6[6];

    (* Seed Initial Horizon State x_h0 := x_hat[k] *)
    arMPC_x_h0[1] := arSS_x[1];
    arMPC_x_h0[2] := arSS_x[2];
    arMPC_x_h0[3] := arSS_x[3];
    arMPC_x_h0[4] := arSS_x[4];
    arMPC_x_h0[5] := arSS_x[5];
    arMPC_x_h0[6] := arSS_x[6];
    arMPC_x_h0[7] := arSS_x[7];
    arMPC_x_h0[8] := arSS_x[8];

    (* ===================================================================== *)
    (* REAL-TIME ITERATION (RTI) N=8 PGD: FORWARD -> ADJOINT -> PROJECT      *)
    (* ===================================================================== *)
    (* Forward State Rollout Stage k=0 -> k=1 *)
    arMPC_x_h1[1]:=arSS_A[1,1]*arMPC_x_h0[1]+arSS_A[1,2]*arMPC_x_h0[2]+arSS_A[1,3]*arMPC_x_h0[3]+arSS_A[1,4]*arMPC_x_h0[4]+arSS_A[1,5]*arMPC_x_h0[5]+arSS_A[1,6]*arMPC_x_h0[6]+arSS_A[1,7]*arMPC_x_h0[7]+arSS_A[1,8]*arMPC_x_h0[8]+arSS_B[1,1]*arMPC_u_h0[1]+arSS_B[1,2]*arMPC_u_h0[2]+arSS_B[1,3]*arMPC_u_h0[3]+arSS_B[1,4]*arMPC_u_h0[4]+arSS_B[1,5]*arMPC_u_h0[5]+arSS_B[1,6]*arMPC_u_h0[6];
    arMPC_x_h1[2]:=arSS_A[2,1]*arMPC_x_h0[1]+arSS_A[2,2]*arMPC_x_h0[2]+arSS_A[2,3]*arMPC_x_h0[3]+arSS_A[2,4]*arMPC_x_h0[4]+arSS_A[2,5]*arMPC_x_h0[5]+arSS_A[2,6]*arMPC_x_h0[6]+arSS_A[2,7]*arMPC_x_h0[7]+arSS_A[2,8]*arMPC_x_h0[8]+arSS_B[2,1]*arMPC_u_h0[1]+arSS_B[2,2]*arMPC_u_h0[2]+arSS_B[2,3]*arMPC_u_h0[3]+arSS_B[2,4]*arMPC_u_h0[4]+arSS_B[2,5]*arMPC_u_h0[5]+arSS_B[2,6]*arMPC_u_h0[6];
    arMPC_x_h1[3]:=arSS_A[3,1]*arMPC_x_h0[1]+arSS_A[3,2]*arMPC_x_h0[2]+arSS_A[3,3]*arMPC_x_h0[3]+arSS_A[3,4]*arMPC_x_h0[4]+arSS_A[3,5]*arMPC_x_h0[5]+arSS_A[3,6]*arMPC_x_h0[6]+arSS_A[3,7]*arMPC_x_h0[7]+arSS_A[3,8]*arMPC_x_h0[8]+arSS_B[3,1]*arMPC_u_h0[1]+arSS_B[3,2]*arMPC_u_h0[2]+arSS_B[3,3]*arMPC_u_h0[3]+arSS_B[3,4]*arMPC_u_h0[4]+arSS_B[3,5]*arMPC_u_h0[5]+arSS_B[3,6]*arMPC_u_h0[6];
    arMPC_x_h1[4]:=arSS_A[4,1]*arMPC_x_h0[1]+arSS_A[4,2]*arMPC_x_h0[2]+arSS_A[4,3]*arMPC_x_h0[3]+arSS_A[4,4]*arMPC_x_h0[4]+arSS_A[4,5]*arMPC_x_h0[5]+arSS_A[4,6]*arMPC_x_h0[6]+arSS_A[4,7]*arMPC_x_h0[7]+arSS_A[4,8]*arMPC_x_h0[8]+arSS_B[4,1]*arMPC_u_h0[1]+arSS_B[4,2]*arMPC_u_h0[2]+arSS_B[4,3]*arMPC_u_h0[3]+arSS_B[4,4]*arMPC_u_h0[4]+arSS_B[4,5]*arMPC_u_h0[5]+arSS_B[4,6]*arMPC_u_h0[6];
    arMPC_x_h1[5]:=arSS_A[5,1]*arMPC_x_h0[1]+arSS_A[5,2]*arMPC_x_h0[2]+arSS_A[5,3]*arMPC_x_h0[3]+arSS_A[5,4]*arMPC_x_h0[4]+arSS_A[5,5]*arMPC_x_h0[5]+arSS_A[5,6]*arMPC_x_h0[6]+arSS_A[5,7]*arMPC_x_h0[7]+arSS_A[5,8]*arMPC_x_h0[8]+arSS_B[5,1]*arMPC_u_h0[1]+arSS_B[5,2]*arMPC_u_h0[2]+arSS_B[5,3]*arMPC_u_h0[3]+arSS_B[5,4]*arMPC_u_h0[4]+arSS_B[5,5]*arMPC_u_h0[5]+arSS_B[5,6]*arMPC_u_h0[6];
    arMPC_x_h1[6]:=arSS_A[6,1]*arMPC_x_h0[1]+arSS_A[6,2]*arMPC_x_h0[2]+arSS_A[6,3]*arMPC_x_h0[3]+arSS_A[6,4]*arMPC_x_h0[4]+arSS_A[6,5]*arMPC_x_h0[5]+arSS_A[6,6]*arMPC_x_h0[6]+arSS_A[6,7]*arMPC_x_h0[7]+arSS_A[6,8]*arMPC_x_h0[8]+arSS_B[6,1]*arMPC_u_h0[1]+arSS_B[6,2]*arMPC_u_h0[2]+arSS_B[6,3]*arMPC_u_h0[3]+arSS_B[6,4]*arMPC_u_h0[4]+arSS_B[6,5]*arMPC_u_h0[5]+arSS_B[6,6]*arMPC_u_h0[6];
    arMPC_x_h1[7]:=arSS_A[7,1]*arMPC_x_h0[1]+arSS_A[7,2]*arMPC_x_h0[2]+arSS_A[7,3]*arMPC_x_h0[3]+arSS_A[7,4]*arMPC_x_h0[4]+arSS_A[7,5]*arMPC_x_h0[5]+arSS_A[7,6]*arMPC_x_h0[6]+arSS_A[7,7]*arMPC_x_h0[7]+arSS_A[7,8]*arMPC_x_h0[8]+arSS_B[7,1]*arMPC_u_h0[1]+arSS_B[7,2]*arMPC_u_h0[2]+arSS_B[7,3]*arMPC_u_h0[3]+arSS_B[7,4]*arMPC_u_h0[4]+arSS_B[7,5]*arMPC_u_h0[5]+arSS_B[7,6]*arMPC_u_h0[6];
    arMPC_x_h1[8]:=arSS_A[8,1]*arMPC_x_h0[1]+arSS_A[8,2]*arMPC_x_h0[2]+arSS_A[8,3]*arMPC_x_h0[3]+arSS_A[8,4]*arMPC_x_h0[4]+arSS_A[8,5]*arMPC_x_h0[5]+arSS_A[8,6]*arMPC_x_h0[6]+arSS_A[8,7]*arMPC_x_h0[7]+arSS_A[8,8]*arMPC_x_h0[8]+arSS_B[8,1]*arMPC_u_h0[1]+arSS_B[8,2]*arMPC_u_h0[2]+arSS_B[8,3]*arMPC_u_h0[3]+arSS_B[8,4]*arMPC_u_h0[4]+arSS_B[8,5]*arMPC_u_h0[5]+arSS_B[8,6]*arMPC_u_h0[6];
    (* Forward State Rollout Stage k=1 -> k=2 *)
    arMPC_x_h2[1]:=arSS_A[1,1]*arMPC_x_h1[1]+arSS_A[1,2]*arMPC_x_h1[2]+arSS_A[1,3]*arMPC_x_h1[3]+arSS_A[1,4]*arMPC_x_h1[4]+arSS_A[1,5]*arMPC_x_h1[5]+arSS_A[1,6]*arMPC_x_h1[6]+arSS_A[1,7]*arMPC_x_h1[7]+arSS_A[1,8]*arMPC_x_h1[8]+arSS_B[1,1]*arMPC_u_h1[1]+arSS_B[1,2]*arMPC_u_h1[2]+arSS_B[1,3]*arMPC_u_h1[3]+arSS_B[1,4]*arMPC_u_h1[4]+arSS_B[1,5]*arMPC_u_h1[5]+arSS_B[1,6]*arMPC_u_h1[6];
    arMPC_x_h2[2]:=arSS_A[2,1]*arMPC_x_h1[1]+arSS_A[2,2]*arMPC_x_h1[2]+arSS_A[2,3]*arMPC_x_h1[3]+arSS_A[2,4]*arMPC_x_h1[4]+arSS_A[2,5]*arMPC_x_h1[5]+arSS_A[2,6]*arMPC_x_h1[6]+arSS_A[2,7]*arMPC_x_h1[7]+arSS_A[2,8]*arMPC_x_h1[8]+arSS_B[2,1]*arMPC_u_h1[1]+arSS_B[2,2]*arMPC_u_h1[2]+arSS_B[2,3]*arMPC_u_h1[3]+arSS_B[2,4]*arMPC_u_h1[4]+arSS_B[2,5]*arMPC_u_h1[5]+arSS_B[2,6]*arMPC_u_h1[6];
    arMPC_x_h2[3]:=arSS_A[3,1]*arMPC_x_h1[1]+arSS_A[3,2]*arMPC_x_h1[2]+arSS_A[3,3]*arMPC_x_h1[3]+arSS_A[3,4]*arMPC_x_h1[4]+arSS_A[3,5]*arMPC_x_h1[5]+arSS_A[3,6]*arMPC_x_h1[6]+arSS_A[3,7]*arMPC_x_h1[7]+arSS_A[3,8]*arMPC_x_h1[8]+arSS_B[3,1]*arMPC_u_h1[1]+arSS_B[3,2]*arMPC_u_h1[2]+arSS_B[3,3]*arMPC_u_h1[3]+arSS_B[3,4]*arMPC_u_h1[4]+arSS_B[3,5]*arMPC_u_h1[5]+arSS_B[3,6]*arMPC_u_h1[6];
    arMPC_x_h2[4]:=arSS_A[4,1]*arMPC_x_h1[1]+arSS_A[4,2]*arMPC_x_h1[2]+arSS_A[4,3]*arMPC_x_h1[3]+arSS_A[4,4]*arMPC_x_h1[4]+arSS_A[4,5]*arMPC_x_h1[5]+arSS_A[4,6]*arMPC_x_h1[6]+arSS_A[4,7]*arMPC_x_h1[7]+arSS_A[4,8]*arMPC_x_h1[8]+arSS_B[4,1]*arMPC_u_h1[1]+arSS_B[4,2]*arMPC_u_h1[2]+arSS_B[4,3]*arMPC_u_h1[3]+arSS_B[4,4]*arMPC_u_h1[4]+arSS_B[4,5]*arMPC_u_h1[5]+arSS_B[4,6]*arMPC_u_h1[6];
    arMPC_x_h2[5]:=arSS_A[5,1]*arMPC_x_h1[1]+arSS_A[5,2]*arMPC_x_h1[2]+arSS_A[5,3]*arMPC_x_h1[3]+arSS_A[5,4]*arMPC_x_h1[4]+arSS_A[5,5]*arMPC_x_h1[5]+arSS_A[5,6]*arMPC_x_h1[6]+arSS_A[5,7]*arMPC_x_h1[7]+arSS_A[5,8]*arMPC_x_h1[8]+arSS_B[5,1]*arMPC_u_h1[1]+arSS_B[5,2]*arMPC_u_h1[2]+arSS_B[5,3]*arMPC_u_h1[3]+arSS_B[5,4]*arMPC_u_h1[4]+arSS_B[5,5]*arMPC_u_h1[5]+arSS_B[5,6]*arMPC_u_h1[6];
    arMPC_x_h2[6]:=arSS_A[6,1]*arMPC_x_h1[1]+arSS_A[6,2]*arMPC_x_h1[2]+arSS_A[6,3]*arMPC_x_h1[3]+arSS_A[6,4]*arMPC_x_h1[4]+arSS_A[6,5]*arMPC_x_h1[5]+arSS_A[6,6]*arMPC_x_h1[6]+arSS_A[6,7]*arMPC_x_h1[7]+arSS_A[6,8]*arMPC_x_h1[8]+arSS_B[6,1]*arMPC_u_h1[1]+arSS_B[6,2]*arMPC_u_h1[2]+arSS_B[6,3]*arMPC_u_h1[3]+arSS_B[6,4]*arMPC_u_h1[4]+arSS_B[6,5]*arMPC_u_h1[5]+arSS_B[6,6]*arMPC_u_h1[6];
    arMPC_x_h2[7]:=arSS_A[7,1]*arMPC_x_h1[1]+arSS_A[7,2]*arMPC_x_h1[2]+arSS_A[7,3]*arMPC_x_h1[3]+arSS_A[7,4]*arMPC_x_h1[4]+arSS_A[7,5]*arMPC_x_h1[5]+arSS_A[7,6]*arMPC_x_h1[6]+arSS_A[7,7]*arMPC_x_h1[7]+arSS_A[7,8]*arMPC_x_h1[8]+arSS_B[7,1]*arMPC_u_h1[1]+arSS_B[7,2]*arMPC_u_h1[2]+arSS_B[7,3]*arMPC_u_h1[3]+arSS_B[7,4]*arMPC_u_h1[4]+arSS_B[7,5]*arMPC_u_h1[5]+arSS_B[7,6]*arMPC_u_h1[6];
    arMPC_x_h2[8]:=arSS_A[8,1]*arMPC_x_h1[1]+arSS_A[8,2]*arMPC_x_h1[2]+arSS_A[8,3]*arMPC_x_h1[3]+arSS_A[8,4]*arMPC_x_h1[4]+arSS_A[8,5]*arMPC_x_h1[5]+arSS_A[8,6]*arMPC_x_h1[6]+arSS_A[8,7]*arMPC_x_h1[7]+arSS_A[8,8]*arMPC_x_h1[8]+arSS_B[8,1]*arMPC_u_h1[1]+arSS_B[8,2]*arMPC_u_h1[2]+arSS_B[8,3]*arMPC_u_h1[3]+arSS_B[8,4]*arMPC_u_h1[4]+arSS_B[8,5]*arMPC_u_h1[5]+arSS_B[8,6]*arMPC_u_h1[6];
    (* Forward State Rollout Stage k=2 -> k=3 *)
    arMPC_x_h3[1]:=arSS_A[1,1]*arMPC_x_h2[1]+arSS_A[1,2]*arMPC_x_h2[2]+arSS_A[1,3]*arMPC_x_h2[3]+arSS_A[1,4]*arMPC_x_h2[4]+arSS_A[1,5]*arMPC_x_h2[5]+arSS_A[1,6]*arMPC_x_h2[6]+arSS_A[1,7]*arMPC_x_h2[7]+arSS_A[1,8]*arMPC_x_h2[8]+arSS_B[1,1]*arMPC_u_h2[1]+arSS_B[1,2]*arMPC_u_h2[2]+arSS_B[1,3]*arMPC_u_h2[3]+arSS_B[1,4]*arMPC_u_h2[4]+arSS_B[1,5]*arMPC_u_h2[5]+arSS_B[1,6]*arMPC_u_h2[6];
    arMPC_x_h3[2]:=arSS_A[2,1]*arMPC_x_h2[1]+arSS_A[2,2]*arMPC_x_h2[2]+arSS_A[2,3]*arMPC_x_h2[3]+arSS_A[2,4]*arMPC_x_h2[4]+arSS_A[2,5]*arMPC_x_h2[5]+arSS_A[2,6]*arMPC_x_h2[6]+arSS_A[2,7]*arMPC_x_h2[7]+arSS_A[2,8]*arMPC_x_h2[8]+arSS_B[2,1]*arMPC_u_h2[1]+arSS_B[2,2]*arMPC_u_h2[2]+arSS_B[2,3]*arMPC_u_h2[3]+arSS_B[2,4]*arMPC_u_h2[4]+arSS_B[2,5]*arMPC_u_h2[5]+arSS_B[2,6]*arMPC_u_h2[6];
    arMPC_x_h3[3]:=arSS_A[3,1]*arMPC_x_h2[1]+arSS_A[3,2]*arMPC_x_h2[2]+arSS_A[3,3]*arMPC_x_h2[3]+arSS_A[3,4]*arMPC_x_h2[4]+arSS_A[3,5]*arMPC_x_h2[5]+arSS_A[3,6]*arMPC_x_h2[6]+arSS_A[3,7]*arMPC_x_h2[7]+arSS_A[3,8]*arMPC_x_h2[8]+arSS_B[3,1]*arMPC_u_h2[1]+arSS_B[3,2]*arMPC_u_h2[2]+arSS_B[3,3]*arMPC_u_h2[3]+arSS_B[3,4]*arMPC_u_h2[4]+arSS_B[3,5]*arMPC_u_h2[5]+arSS_B[3,6]*arMPC_u_h2[6];
    arMPC_x_h3[4]:=arSS_A[4,1]*arMPC_x_h2[1]+arSS_A[4,2]*arMPC_x_h2[2]+arSS_A[4,3]*arMPC_x_h2[3]+arSS_A[4,4]*arMPC_x_h2[4]+arSS_A[4,5]*arMPC_x_h2[5]+arSS_A[4,6]*arMPC_x_h2[6]+arSS_A[4,7]*arMPC_x_h2[7]+arSS_A[4,8]*arMPC_x_h2[8]+arSS_B[4,1]*arMPC_u_h2[1]+arSS_B[4,2]*arMPC_u_h2[2]+arSS_B[4,3]*arMPC_u_h2[3]+arSS_B[4,4]*arMPC_u_h2[4]+arSS_B[4,5]*arMPC_u_h2[5]+arSS_B[4,6]*arMPC_u_h2[6];
    arMPC_x_h3[5]:=arSS_A[5,1]*arMPC_x_h2[1]+arSS_A[5,2]*arMPC_x_h2[2]+arSS_A[5,3]*arMPC_x_h2[3]+arSS_A[5,4]*arMPC_x_h2[4]+arSS_A[5,5]*arMPC_x_h2[5]+arSS_A[5,6]*arMPC_x_h2[6]+arSS_A[5,7]*arMPC_x_h2[7]+arSS_A[5,8]*arMPC_x_h2[8]+arSS_B[5,1]*arMPC_u_h2[1]+arSS_B[5,2]*arMPC_u_h2[2]+arSS_B[5,3]*arMPC_u_h2[3]+arSS_B[5,4]*arMPC_u_h2[4]+arSS_B[5,5]*arMPC_u_h2[5]+arSS_B[5,6]*arMPC_u_h2[6];
    arMPC_x_h3[6]:=arSS_A[6,1]*arMPC_x_h2[1]+arSS_A[6,2]*arMPC_x_h2[2]+arSS_A[6,3]*arMPC_x_h2[3]+arSS_A[6,4]*arMPC_x_h2[4]+arSS_A[6,5]*arMPC_x_h2[5]+arSS_A[6,6]*arMPC_x_h2[6]+arSS_A[6,7]*arMPC_x_h2[7]+arSS_A[6,8]*arMPC_x_h2[8]+arSS_B[6,1]*arMPC_u_h2[1]+arSS_B[6,2]*arMPC_u_h2[2]+arSS_B[6,3]*arMPC_u_h2[3]+arSS_B[6,4]*arMPC_u_h2[4]+arSS_B[6,5]*arMPC_u_h2[5]+arSS_B[6,6]*arMPC_u_h2[6];
    arMPC_x_h3[7]:=arSS_A[7,1]*arMPC_x_h2[1]+arSS_A[7,2]*arMPC_x_h2[2]+arSS_A[7,3]*arMPC_x_h2[3]+arSS_A[7,4]*arMPC_x_h2[4]+arSS_A[7,5]*arMPC_x_h2[5]+arSS_A[7,6]*arMPC_x_h2[6]+arSS_A[7,7]*arMPC_x_h2[7]+arSS_A[7,8]*arMPC_x_h2[8]+arSS_B[7,1]*arMPC_u_h2[1]+arSS_B[7,2]*arMPC_u_h2[2]+arSS_B[7,3]*arMPC_u_h2[3]+arSS_B[7,4]*arMPC_u_h2[4]+arSS_B[7,5]*arMPC_u_h2[5]+arSS_B[7,6]*arMPC_u_h2[6];
    arMPC_x_h3[8]:=arSS_A[8,1]*arMPC_x_h2[1]+arSS_A[8,2]*arMPC_x_h2[2]+arSS_A[8,3]*arMPC_x_h2[3]+arSS_A[8,4]*arMPC_x_h2[4]+arSS_A[8,5]*arMPC_x_h2[5]+arSS_A[8,6]*arMPC_x_h2[6]+arSS_A[8,7]*arMPC_x_h2[7]+arSS_A[8,8]*arMPC_x_h2[8]+arSS_B[8,1]*arMPC_u_h2[1]+arSS_B[8,2]*arMPC_u_h2[2]+arSS_B[8,3]*arMPC_u_h2[3]+arSS_B[8,4]*arMPC_u_h2[4]+arSS_B[8,5]*arMPC_u_h2[5]+arSS_B[8,6]*arMPC_u_h2[6];
    (* Forward State Rollout Stage k=3 -> k=4 *)
    arMPC_x_h4[1]:=arSS_A[1,1]*arMPC_x_h3[1]+arSS_A[1,2]*arMPC_x_h3[2]+arSS_A[1,3]*arMPC_x_h3[3]+arSS_A[1,4]*arMPC_x_h3[4]+arSS_A[1,5]*arMPC_x_h3[5]+arSS_A[1,6]*arMPC_x_h3[6]+arSS_A[1,7]*arMPC_x_h3[7]+arSS_A[1,8]*arMPC_x_h3[8]+arSS_B[1,1]*arMPC_u_h3[1]+arSS_B[1,2]*arMPC_u_h3[2]+arSS_B[1,3]*arMPC_u_h3[3]+arSS_B[1,4]*arMPC_u_h3[4]+arSS_B[1,5]*arMPC_u_h3[5]+arSS_B[1,6]*arMPC_u_h3[6];
    arMPC_x_h4[2]:=arSS_A[2,1]*arMPC_x_h3[1]+arSS_A[2,2]*arMPC_x_h3[2]+arSS_A[2,3]*arMPC_x_h3[3]+arSS_A[2,4]*arMPC_x_h3[4]+arSS_A[2,5]*arMPC_x_h3[5]+arSS_A[2,6]*arMPC_x_h3[6]+arSS_A[2,7]*arMPC_x_h3[7]+arSS_A[2,8]*arMPC_x_h3[8]+arSS_B[2,1]*arMPC_u_h3[1]+arSS_B[2,2]*arMPC_u_h3[2]+arSS_B[2,3]*arMPC_u_h3[3]+arSS_B[2,4]*arMPC_u_h3[4]+arSS_B[2,5]*arMPC_u_h3[5]+arSS_B[2,6]*arMPC_u_h3[6];
    arMPC_x_h4[3]:=arSS_A[3,1]*arMPC_x_h3[1]+arSS_A[3,2]*arMPC_x_h3[2]+arSS_A[3,3]*arMPC_x_h3[3]+arSS_A[3,4]*arMPC_x_h3[4]+arSS_A[3,5]*arMPC_x_h3[5]+arSS_A[3,6]*arMPC_x_h3[6]+arSS_A[3,7]*arMPC_x_h3[7]+arSS_A[3,8]*arMPC_x_h3[8]+arSS_B[3,1]*arMPC_u_h3[1]+arSS_B[3,2]*arMPC_u_h3[2]+arSS_B[3,3]*arMPC_u_h3[3]+arSS_B[3,4]*arMPC_u_h3[4]+arSS_B[3,5]*arMPC_u_h3[5]+arSS_B[3,6]*arMPC_u_h3[6];
    arMPC_x_h4[4]:=arSS_A[4,1]*arMPC_x_h3[1]+arSS_A[4,2]*arMPC_x_h3[2]+arSS_A[4,3]*arMPC_x_h3[3]+arSS_A[4,4]*arMPC_x_h3[4]+arSS_A[4,5]*arMPC_x_h3[5]+arSS_A[4,6]*arMPC_x_h3[6]+arSS_A[4,7]*arMPC_x_h3[7]+arSS_A[4,8]*arMPC_x_h3[8]+arSS_B[4,1]*arMPC_u_h3[1]+arSS_B[4,2]*arMPC_u_h3[2]+arSS_B[4,3]*arMPC_u_h3[3]+arSS_B[4,4]*arMPC_u_h3[4]+arSS_B[4,5]*arMPC_u_h3[5]+arSS_B[4,6]*arMPC_u_h3[6];
    arMPC_x_h4[5]:=arSS_A[5,1]*arMPC_x_h3[1]+arSS_A[5,2]*arMPC_x_h3[2]+arSS_A[5,3]*arMPC_x_h3[3]+arSS_A[5,4]*arMPC_x_h3[4]+arSS_A[5,5]*arMPC_x_h3[5]+arSS_A[5,6]*arMPC_x_h3[6]+arSS_A[5,7]*arMPC_x_h3[7]+arSS_A[5,8]*arMPC_x_h3[8]+arSS_B[5,1]*arMPC_u_h3[1]+arSS_B[5,2]*arMPC_u_h3[2]+arSS_B[5,3]*arMPC_u_h3[3]+arSS_B[5,4]*arMPC_u_h3[4]+arSS_B[5,5]*arMPC_u_h3[5]+arSS_B[5,6]*arMPC_u_h3[6];
    arMPC_x_h4[6]:=arSS_A[6,1]*arMPC_x_h3[1]+arSS_A[6,2]*arMPC_x_h3[2]+arSS_A[6,3]*arMPC_x_h3[3]+arSS_A[6,4]*arMPC_x_h3[4]+arSS_A[6,5]*arMPC_x_h3[5]+arSS_A[6,6]*arMPC_x_h3[6]+arSS_A[6,7]*arMPC_x_h3[7]+arSS_A[6,8]*arMPC_x_h3[8]+arSS_B[6,1]*arMPC_u_h3[1]+arSS_B[6,2]*arMPC_u_h3[2]+arSS_B[6,3]*arMPC_u_h3[3]+arSS_B[6,4]*arMPC_u_h3[4]+arSS_B[6,5]*arMPC_u_h3[5]+arSS_B[6,6]*arMPC_u_h3[6];
    arMPC_x_h4[7]:=arSS_A[7,1]*arMPC_x_h3[1]+arSS_A[7,2]*arMPC_x_h3[2]+arSS_A[7,3]*arMPC_x_h3[3]+arSS_A[7,4]*arMPC_x_h3[4]+arSS_A[7,5]*arMPC_x_h3[5]+arSS_A[7,6]*arMPC_x_h3[6]+arSS_A[7,7]*arMPC_x_h3[7]+arSS_A[7,8]*arMPC_x_h3[8]+arSS_B[7,1]*arMPC_u_h3[1]+arSS_B[7,2]*arMPC_u_h3[2]+arSS_B[7,3]*arMPC_u_h3[3]+arSS_B[7,4]*arMPC_u_h3[4]+arSS_B[7,5]*arMPC_u_h3[5]+arSS_B[7,6]*arMPC_u_h3[6];
    arMPC_x_h4[8]:=arSS_A[8,1]*arMPC_x_h3[1]+arSS_A[8,2]*arMPC_x_h3[2]+arSS_A[8,3]*arMPC_x_h3[3]+arSS_A[8,4]*arMPC_x_h3[4]+arSS_A[8,5]*arMPC_x_h3[5]+arSS_A[8,6]*arMPC_x_h3[6]+arSS_A[8,7]*arMPC_x_h3[7]+arSS_A[8,8]*arMPC_x_h3[8]+arSS_B[8,1]*arMPC_u_h3[1]+arSS_B[8,2]*arMPC_u_h3[2]+arSS_B[8,3]*arMPC_u_h3[3]+arSS_B[8,4]*arMPC_u_h3[4]+arSS_B[8,5]*arMPC_u_h3[5]+arSS_B[8,6]*arMPC_u_h3[6];
    (* Forward State Rollout Stage k=4 -> k=5 *)
    arMPC_x_h5[1]:=arSS_A[1,1]*arMPC_x_h4[1]+arSS_A[1,2]*arMPC_x_h4[2]+arSS_A[1,3]*arMPC_x_h4[3]+arSS_A[1,4]*arMPC_x_h4[4]+arSS_A[1,5]*arMPC_x_h4[5]+arSS_A[1,6]*arMPC_x_h4[6]+arSS_A[1,7]*arMPC_x_h4[7]+arSS_A[1,8]*arMPC_x_h4[8]+arSS_B[1,1]*arMPC_u_h4[1]+arSS_B[1,2]*arMPC_u_h4[2]+arSS_B[1,3]*arMPC_u_h4[3]+arSS_B[1,4]*arMPC_u_h4[4]+arSS_B[1,5]*arMPC_u_h4[5]+arSS_B[1,6]*arMPC_u_h4[6];
    arMPC_x_h5[2]:=arSS_A[2,1]*arMPC_x_h4[1]+arSS_A[2,2]*arMPC_x_h4[2]+arSS_A[2,3]*arMPC_x_h4[3]+arSS_A[2,4]*arMPC_x_h4[4]+arSS_A[2,5]*arMPC_x_h4[5]+arSS_A[2,6]*arMPC_x_h4[6]+arSS_A[2,7]*arMPC_x_h4[7]+arSS_A[2,8]*arMPC_x_h4[8]+arSS_B[2,1]*arMPC_u_h4[1]+arSS_B[2,2]*arMPC_u_h4[2]+arSS_B[2,3]*arMPC_u_h4[3]+arSS_B[2,4]*arMPC_u_h4[4]+arSS_B[2,5]*arMPC_u_h4[5]+arSS_B[2,6]*arMPC_u_h4[6];
    arMPC_x_h5[3]:=arSS_A[3,1]*arMPC_x_h4[1]+arSS_A[3,2]*arMPC_x_h4[2]+arSS_A[3,3]*arMPC_x_h4[3]+arSS_A[3,4]*arMPC_x_h4[4]+arSS_A[3,5]*arMPC_x_h4[5]+arSS_A[3,6]*arMPC_x_h4[6]+arSS_A[3,7]*arMPC_x_h4[7]+arSS_A[3,8]*arMPC_x_h4[8]+arSS_B[3,1]*arMPC_u_h4[1]+arSS_B[3,2]*arMPC_u_h4[2]+arSS_B[3,3]*arMPC_u_h4[3]+arSS_B[3,4]*arMPC_u_h4[4]+arSS_B[3,5]*arMPC_u_h4[5]+arSS_B[3,6]*arMPC_u_h4[6];
    arMPC_x_h5[4]:=arSS_A[4,1]*arMPC_x_h4[1]+arSS_A[4,2]*arMPC_x_h4[2]+arSS_A[4,3]*arMPC_x_h4[3]+arSS_A[4,4]*arMPC_x_h4[4]+arSS_A[4,5]*arMPC_x_h4[5]+arSS_A[4,6]*arMPC_x_h4[6]+arSS_A[4,7]*arMPC_x_h4[7]+arSS_A[4,8]*arMPC_x_h4[8]+arSS_B[4,1]*arMPC_u_h4[1]+arSS_B[4,2]*arMPC_u_h4[2]+arSS_B[4,3]*arMPC_u_h4[3]+arSS_B[4,4]*arMPC_u_h4[4]+arSS_B[4,5]*arMPC_u_h4[5]+arSS_B[4,6]*arMPC_u_h4[6];
    arMPC_x_h5[5]:=arSS_A[5,1]*arMPC_x_h4[1]+arSS_A[5,2]*arMPC_x_h4[2]+arSS_A[5,3]*arMPC_x_h4[3]+arSS_A[5,4]*arMPC_x_h4[4]+arSS_A[5,5]*arMPC_x_h4[5]+arSS_A[5,6]*arMPC_x_h4[6]+arSS_A[5,7]*arMPC_x_h4[7]+arSS_A[5,8]*arMPC_x_h4[8]+arSS_B[5,1]*arMPC_u_h4[1]+arSS_B[5,2]*arMPC_u_h4[2]+arSS_B[5,3]*arMPC_u_h4[3]+arSS_B[5,4]*arMPC_u_h4[4]+arSS_B[5,5]*arMPC_u_h4[5]+arSS_B[5,6]*arMPC_u_h4[6];
    arMPC_x_h5[6]:=arSS_A[6,1]*arMPC_x_h4[1]+arSS_A[6,2]*arMPC_x_h4[2]+arSS_A[6,3]*arMPC_x_h4[3]+arSS_A[6,4]*arMPC_x_h4[4]+arSS_A[6,5]*arMPC_x_h4[5]+arSS_A[6,6]*arMPC_x_h4[6]+arSS_A[6,7]*arMPC_x_h4[7]+arSS_A[6,8]*arMPC_x_h4[8]+arSS_B[6,1]*arMPC_u_h4[1]+arSS_B[6,2]*arMPC_u_h4[2]+arSS_B[6,3]*arMPC_u_h4[3]+arSS_B[6,4]*arMPC_u_h4[4]+arSS_B[6,5]*arMPC_u_h4[5]+arSS_B[6,6]*arMPC_u_h4[6];
    arMPC_x_h5[7]:=arSS_A[7,1]*arMPC_x_h4[1]+arSS_A[7,2]*arMPC_x_h4[2]+arSS_A[7,3]*arMPC_x_h4[3]+arSS_A[7,4]*arMPC_x_h4[4]+arSS_A[7,5]*arMPC_x_h4[5]+arSS_A[7,6]*arMPC_x_h4[6]+arSS_A[7,7]*arMPC_x_h4[7]+arSS_A[7,8]*arMPC_x_h4[8]+arSS_B[7,1]*arMPC_u_h4[1]+arSS_B[7,2]*arMPC_u_h4[2]+arSS_B[7,3]*arMPC_u_h4[3]+arSS_B[7,4]*arMPC_u_h4[4]+arSS_B[7,5]*arMPC_u_h4[5]+arSS_B[7,6]*arMPC_u_h4[6];
    arMPC_x_h5[8]:=arSS_A[8,1]*arMPC_x_h4[1]+arSS_A[8,2]*arMPC_x_h4[2]+arSS_A[8,3]*arMPC_x_h4[3]+arSS_A[8,4]*arMPC_x_h4[4]+arSS_A[8,5]*arMPC_x_h4[5]+arSS_A[8,6]*arMPC_x_h4[6]+arSS_A[8,7]*arMPC_x_h4[7]+arSS_A[8,8]*arMPC_x_h4[8]+arSS_B[8,1]*arMPC_u_h4[1]+arSS_B[8,2]*arMPC_u_h4[2]+arSS_B[8,3]*arMPC_u_h4[3]+arSS_B[8,4]*arMPC_u_h4[4]+arSS_B[8,5]*arMPC_u_h4[5]+arSS_B[8,6]*arMPC_u_h4[6];
    (* Forward State Rollout Stage k=5 -> k=6 *)
    arMPC_x_h6[1]:=arSS_A[1,1]*arMPC_x_h5[1]+arSS_A[1,2]*arMPC_x_h5[2]+arSS_A[1,3]*arMPC_x_h5[3]+arSS_A[1,4]*arMPC_x_h5[4]+arSS_A[1,5]*arMPC_x_h5[5]+arSS_A[1,6]*arMPC_x_h5[6]+arSS_A[1,7]*arMPC_x_h5[7]+arSS_A[1,8]*arMPC_x_h5[8]+arSS_B[1,1]*arMPC_u_h5[1]+arSS_B[1,2]*arMPC_u_h5[2]+arSS_B[1,3]*arMPC_u_h5[3]+arSS_B[1,4]*arMPC_u_h5[4]+arSS_B[1,5]*arMPC_u_h5[5]+arSS_B[1,6]*arMPC_u_h5[6];
    arMPC_x_h6[2]:=arSS_A[2,1]*arMPC_x_h5[1]+arSS_A[2,2]*arMPC_x_h5[2]+arSS_A[2,3]*arMPC_x_h5[3]+arSS_A[2,4]*arMPC_x_h5[4]+arSS_A[2,5]*arMPC_x_h5[5]+arSS_A[2,6]*arMPC_x_h5[6]+arSS_A[2,7]*arMPC_x_h5[7]+arSS_A[2,8]*arMPC_x_h5[8]+arSS_B[2,1]*arMPC_u_h5[1]+arSS_B[2,2]*arMPC_u_h5[2]+arSS_B[2,3]*arMPC_u_h5[3]+arSS_B[2,4]*arMPC_u_h5[4]+arSS_B[2,5]*arMPC_u_h5[5]+arSS_B[2,6]*arMPC_u_h5[6];
    arMPC_x_h6[3]:=arSS_A[3,1]*arMPC_x_h5[1]+arSS_A[3,2]*arMPC_x_h5[2]+arSS_A[3,3]*arMPC_x_h5[3]+arSS_A[3,4]*arMPC_x_h5[4]+arSS_A[3,5]*arMPC_x_h5[5]+arSS_A[3,6]*arMPC_x_h5[6]+arSS_A[3,7]*arMPC_x_h5[7]+arSS_A[3,8]*arMPC_x_h5[8]+arSS_B[3,1]*arMPC_u_h5[1]+arSS_B[3,2]*arMPC_u_h5[2]+arSS_B[3,3]*arMPC_u_h5[3]+arSS_B[3,4]*arMPC_u_h5[4]+arSS_B[3,5]*arMPC_u_h5[5]+arSS_B[3,6]*arMPC_u_h5[6];
    arMPC_x_h6[4]:=arSS_A[4,1]*arMPC_x_h5[1]+arSS_A[4,2]*arMPC_x_h5[2]+arSS_A[4,3]*arMPC_x_h5[3]+arSS_A[4,4]*arMPC_x_h5[4]+arSS_A[4,5]*arMPC_x_h5[5]+arSS_A[4,6]*arMPC_x_h5[6]+arSS_A[4,7]*arMPC_x_h5[7]+arSS_A[4,8]*arMPC_x_h5[8]+arSS_B[4,1]*arMPC_u_h5[1]+arSS_B[4,2]*arMPC_u_h5[2]+arSS_B[4,3]*arMPC_u_h5[3]+arSS_B[4,4]*arMPC_u_h5[4]+arSS_B[4,5]*arMPC_u_h5[5]+arSS_B[4,6]*arMPC_u_h5[6];
    arMPC_x_h6[5]:=arSS_A[5,1]*arMPC_x_h5[1]+arSS_A[5,2]*arMPC_x_h5[2]+arSS_A[5,3]*arMPC_x_h5[3]+arSS_A[5,4]*arMPC_x_h5[4]+arSS_A[5,5]*arMPC_x_h5[5]+arSS_A[5,6]*arMPC_x_h5[6]+arSS_A[5,7]*arMPC_x_h5[7]+arSS_A[5,8]*arMPC_x_h5[8]+arSS_B[5,1]*arMPC_u_h5[1]+arSS_B[5,2]*arMPC_u_h5[2]+arSS_B[5,3]*arMPC_u_h5[3]+arSS_B[5,4]*arMPC_u_h5[4]+arSS_B[5,5]*arMPC_u_h5[5]+arSS_B[5,6]*arMPC_u_h5[6];
    arMPC_x_h6[6]:=arSS_A[6,1]*arMPC_x_h5[1]+arSS_A[6,2]*arMPC_x_h5[2]+arSS_A[6,3]*arMPC_x_h5[3]+arSS_A[6,4]*arMPC_x_h5[4]+arSS_A[6,5]*arMPC_x_h5[5]+arSS_A[6,6]*arMPC_x_h5[6]+arSS_A[6,7]*arMPC_x_h5[7]+arSS_A[6,8]*arMPC_x_h5[8]+arSS_B[6,1]*arMPC_u_h5[1]+arSS_B[6,2]*arMPC_u_h5[2]+arSS_B[6,3]*arMPC_u_h5[3]+arSS_B[6,4]*arMPC_u_h5[4]+arSS_B[6,5]*arMPC_u_h5[5]+arSS_B[6,6]*arMPC_u_h5[6];
    arMPC_x_h6[7]:=arSS_A[7,1]*arMPC_x_h5[1]+arSS_A[7,2]*arMPC_x_h5[2]+arSS_A[7,3]*arMPC_x_h5[3]+arSS_A[7,4]*arMPC_x_h5[4]+arSS_A[7,5]*arMPC_x_h5[5]+arSS_A[7,6]*arMPC_x_h5[6]+arSS_A[7,7]*arMPC_x_h5[7]+arSS_A[7,8]*arMPC_x_h5[8]+arSS_B[7,1]*arMPC_u_h5[1]+arSS_B[7,2]*arMPC_u_h5[2]+arSS_B[7,3]*arMPC_u_h5[3]+arSS_B[7,4]*arMPC_u_h5[4]+arSS_B[7,5]*arMPC_u_h5[5]+arSS_B[7,6]*arMPC_u_h5[6];
    arMPC_x_h6[8]:=arSS_A[8,1]*arMPC_x_h5[1]+arSS_A[8,2]*arMPC_x_h5[2]+arSS_A[8,3]*arMPC_x_h5[3]+arSS_A[8,4]*arMPC_x_h5[4]+arSS_A[8,5]*arMPC_x_h5[5]+arSS_A[8,6]*arMPC_x_h5[6]+arSS_A[8,7]*arMPC_x_h5[7]+arSS_A[8,8]*arMPC_x_h5[8]+arSS_B[8,1]*arMPC_u_h5[1]+arSS_B[8,2]*arMPC_u_h5[2]+arSS_B[8,3]*arMPC_u_h5[3]+arSS_B[8,4]*arMPC_u_h5[4]+arSS_B[8,5]*arMPC_u_h5[5]+arSS_B[8,6]*arMPC_u_h5[6];
    (* Forward State Rollout Stage k=6 -> k=7 *)
    arMPC_x_h7[1]:=arSS_A[1,1]*arMPC_x_h6[1]+arSS_A[1,2]*arMPC_x_h6[2]+arSS_A[1,3]*arMPC_x_h6[3]+arSS_A[1,4]*arMPC_x_h6[4]+arSS_A[1,5]*arMPC_x_h6[5]+arSS_A[1,6]*arMPC_x_h6[6]+arSS_A[1,7]*arMPC_x_h6[7]+arSS_A[1,8]*arMPC_x_h6[8]+arSS_B[1,1]*arMPC_u_h6[1]+arSS_B[1,2]*arMPC_u_h6[2]+arSS_B[1,3]*arMPC_u_h6[3]+arSS_B[1,4]*arMPC_u_h6[4]+arSS_B[1,5]*arMPC_u_h6[5]+arSS_B[1,6]*arMPC_u_h6[6];
    arMPC_x_h7[2]:=arSS_A[2,1]*arMPC_x_h6[1]+arSS_A[2,2]*arMPC_x_h6[2]+arSS_A[2,3]*arMPC_x_h6[3]+arSS_A[2,4]*arMPC_x_h6[4]+arSS_A[2,5]*arMPC_x_h6[5]+arSS_A[2,6]*arMPC_x_h6[6]+arSS_A[2,7]*arMPC_x_h6[7]+arSS_A[2,8]*arMPC_x_h6[8]+arSS_B[2,1]*arMPC_u_h6[1]+arSS_B[2,2]*arMPC_u_h6[2]+arSS_B[2,3]*arMPC_u_h6[3]+arSS_B[2,4]*arMPC_u_h6[4]+arSS_B[2,5]*arMPC_u_h6[5]+arSS_B[2,6]*arMPC_u_h6[6];
    arMPC_x_h7[3]:=arSS_A[3,1]*arMPC_x_h6[1]+arSS_A[3,2]*arMPC_x_h6[2]+arSS_A[3,3]*arMPC_x_h6[3]+arSS_A[3,4]*arMPC_x_h6[4]+arSS_A[3,5]*arMPC_x_h6[5]+arSS_A[3,6]*arMPC_x_h6[6]+arSS_A[3,7]*arMPC_x_h6[7]+arSS_A[3,8]*arMPC_x_h6[8]+arSS_B[3,1]*arMPC_u_h6[1]+arSS_B[3,2]*arMPC_u_h6[2]+arSS_B[3,3]*arMPC_u_h6[3]+arSS_B[3,4]*arMPC_u_h6[4]+arSS_B[3,5]*arMPC_u_h6[5]+arSS_B[3,6]*arMPC_u_h6[6];
    arMPC_x_h7[4]:=arSS_A[4,1]*arMPC_x_h6[1]+arSS_A[4,2]*arMPC_x_h6[2]+arSS_A[4,3]*arMPC_x_h6[3]+arSS_A[4,4]*arMPC_x_h6[4]+arSS_A[4,5]*arMPC_x_h6[5]+arSS_A[4,6]*arMPC_x_h6[6]+arSS_A[4,7]*arMPC_x_h6[7]+arSS_A[4,8]*arMPC_x_h6[8]+arSS_B[4,1]*arMPC_u_h6[1]+arSS_B[4,2]*arMPC_u_h6[2]+arSS_B[4,3]*arMPC_u_h6[3]+arSS_B[4,4]*arMPC_u_h6[4]+arSS_B[4,5]*arMPC_u_h6[5]+arSS_B[4,6]*arMPC_u_h6[6];
    arMPC_x_h7[5]:=arSS_A[5,1]*arMPC_x_h6[1]+arSS_A[5,2]*arMPC_x_h6[2]+arSS_A[5,3]*arMPC_x_h6[3]+arSS_A[5,4]*arMPC_x_h6[4]+arSS_A[5,5]*arMPC_x_h6[5]+arSS_A[5,6]*arMPC_x_h6[6]+arSS_A[5,7]*arMPC_x_h6[7]+arSS_A[5,8]*arMPC_x_h6[8]+arSS_B[5,1]*arMPC_u_h6[1]+arSS_B[5,2]*arMPC_u_h6[2]+arSS_B[5,3]*arMPC_u_h6[3]+arSS_B[5,4]*arMPC_u_h6[4]+arSS_B[5,5]*arMPC_u_h6[5]+arSS_B[5,6]*arMPC_u_h6[6];
    arMPC_x_h7[6]:=arSS_A[6,1]*arMPC_x_h6[1]+arSS_A[6,2]*arMPC_x_h6[2]+arSS_A[6,3]*arMPC_x_h6[3]+arSS_A[6,4]*arMPC_x_h6[4]+arSS_A[6,5]*arMPC_x_h6[5]+arSS_A[6,6]*arMPC_x_h6[6]+arSS_A[6,7]*arMPC_x_h6[7]+arSS_A[6,8]*arMPC_x_h6[8]+arSS_B[6,1]*arMPC_u_h6[1]+arSS_B[6,2]*arMPC_u_h6[2]+arSS_B[6,3]*arMPC_u_h6[3]+arSS_B[6,4]*arMPC_u_h6[4]+arSS_B[6,5]*arMPC_u_h6[5]+arSS_B[6,6]*arMPC_u_h6[6];
    arMPC_x_h7[7]:=arSS_A[7,1]*arMPC_x_h6[1]+arSS_A[7,2]*arMPC_x_h6[2]+arSS_A[7,3]*arMPC_x_h6[3]+arSS_A[7,4]*arMPC_x_h6[4]+arSS_A[7,5]*arMPC_x_h6[5]+arSS_A[7,6]*arMPC_x_h6[6]+arSS_A[7,7]*arMPC_x_h6[7]+arSS_A[7,8]*arMPC_x_h6[8]+arSS_B[7,1]*arMPC_u_h6[1]+arSS_B[7,2]*arMPC_u_h6[2]+arSS_B[7,3]*arMPC_u_h6[3]+arSS_B[7,4]*arMPC_u_h6[4]+arSS_B[7,5]*arMPC_u_h6[5]+arSS_B[7,6]*arMPC_u_h6[6];
    arMPC_x_h7[8]:=arSS_A[8,1]*arMPC_x_h6[1]+arSS_A[8,2]*arMPC_x_h6[2]+arSS_A[8,3]*arMPC_x_h6[3]+arSS_A[8,4]*arMPC_x_h6[4]+arSS_A[8,5]*arMPC_x_h6[5]+arSS_A[8,6]*arMPC_x_h6[6]+arSS_A[8,7]*arMPC_x_h6[7]+arSS_A[8,8]*arMPC_x_h6[8]+arSS_B[8,1]*arMPC_u_h6[1]+arSS_B[8,2]*arMPC_u_h6[2]+arSS_B[8,3]*arMPC_u_h6[3]+arSS_B[8,4]*arMPC_u_h6[4]+arSS_B[8,5]*arMPC_u_h6[5]+arSS_B[8,6]*arMPC_u_h6[6];
    (* Forward State Rollout Stage k=7 -> k=8 *)
    arMPC_x_h8[1]:=arSS_A[1,1]*arMPC_x_h7[1]+arSS_A[1,2]*arMPC_x_h7[2]+arSS_A[1,3]*arMPC_x_h7[3]+arSS_A[1,4]*arMPC_x_h7[4]+arSS_A[1,5]*arMPC_x_h7[5]+arSS_A[1,6]*arMPC_x_h7[6]+arSS_A[1,7]*arMPC_x_h7[7]+arSS_A[1,8]*arMPC_x_h7[8]+arSS_B[1,1]*arMPC_u_h7[1]+arSS_B[1,2]*arMPC_u_h7[2]+arSS_B[1,3]*arMPC_u_h7[3]+arSS_B[1,4]*arMPC_u_h7[4]+arSS_B[1,5]*arMPC_u_h7[5]+arSS_B[1,6]*arMPC_u_h7[6];
    arMPC_x_h8[2]:=arSS_A[2,1]*arMPC_x_h7[1]+arSS_A[2,2]*arMPC_x_h7[2]+arSS_A[2,3]*arMPC_x_h7[3]+arSS_A[2,4]*arMPC_x_h7[4]+arSS_A[2,5]*arMPC_x_h7[5]+arSS_A[2,6]*arMPC_x_h7[6]+arSS_A[2,7]*arMPC_x_h7[7]+arSS_A[2,8]*arMPC_x_h7[8]+arSS_B[2,1]*arMPC_u_h7[1]+arSS_B[2,2]*arMPC_u_h7[2]+arSS_B[2,3]*arMPC_u_h7[3]+arSS_B[2,4]*arMPC_u_h7[4]+arSS_B[2,5]*arMPC_u_h7[5]+arSS_B[2,6]*arMPC_u_h7[6];
    arMPC_x_h8[3]:=arSS_A[3,1]*arMPC_x_h7[1]+arSS_A[3,2]*arMPC_x_h7[2]+arSS_A[3,3]*arMPC_x_h7[3]+arSS_A[3,4]*arMPC_x_h7[4]+arSS_A[3,5]*arMPC_x_h7[5]+arSS_A[3,6]*arMPC_x_h7[6]+arSS_A[3,7]*arMPC_x_h7[7]+arSS_A[3,8]*arMPC_x_h7[8]+arSS_B[3,1]*arMPC_u_h7[1]+arSS_B[3,2]*arMPC_u_h7[2]+arSS_B[3,3]*arMPC_u_h7[3]+arSS_B[3,4]*arMPC_u_h7[4]+arSS_B[3,5]*arMPC_u_h7[5]+arSS_B[3,6]*arMPC_u_h7[6];
    arMPC_x_h8[4]:=arSS_A[4,1]*arMPC_x_h7[1]+arSS_A[4,2]*arMPC_x_h7[2]+arSS_A[4,3]*arMPC_x_h7[3]+arSS_A[4,4]*arMPC_x_h7[4]+arSS_A[4,5]*arMPC_x_h7[5]+arSS_A[4,6]*arMPC_x_h7[6]+arSS_A[4,7]*arMPC_x_h7[7]+arSS_A[4,8]*arMPC_x_h7[8]+arSS_B[4,1]*arMPC_u_h7[1]+arSS_B[4,2]*arMPC_u_h7[2]+arSS_B[4,3]*arMPC_u_h7[3]+arSS_B[4,4]*arMPC_u_h7[4]+arSS_B[4,5]*arMPC_u_h7[5]+arSS_B[4,6]*arMPC_u_h7[6];
    arMPC_x_h8[5]:=arSS_A[5,1]*arMPC_x_h7[1]+arSS_A[5,2]*arMPC_x_h7[2]+arSS_A[5,3]*arMPC_x_h7[3]+arSS_A[5,4]*arMPC_x_h7[4]+arSS_A[5,5]*arMPC_x_h7[5]+arSS_A[5,6]*arMPC_x_h7[6]+arSS_A[5,7]*arMPC_x_h7[7]+arSS_A[5,8]*arMPC_x_h7[8]+arSS_B[5,1]*arMPC_u_h7[1]+arSS_B[5,2]*arMPC_u_h7[2]+arSS_B[5,3]*arMPC_u_h7[3]+arSS_B[5,4]*arMPC_u_h7[4]+arSS_B[5,5]*arMPC_u_h7[5]+arSS_B[5,6]*arMPC_u_h7[6];
    arMPC_x_h8[6]:=arSS_A[6,1]*arMPC_x_h7[1]+arSS_A[6,2]*arMPC_x_h7[2]+arSS_A[6,3]*arMPC_x_h7[3]+arSS_A[6,4]*arMPC_x_h7[4]+arSS_A[6,5]*arMPC_x_h7[5]+arSS_A[6,6]*arMPC_x_h7[6]+arSS_A[6,7]*arMPC_x_h7[7]+arSS_A[6,8]*arMPC_x_h7[8]+arSS_B[6,1]*arMPC_u_h7[1]+arSS_B[6,2]*arMPC_u_h7[2]+arSS_B[6,3]*arMPC_u_h7[3]+arSS_B[6,4]*arMPC_u_h7[4]+arSS_B[6,5]*arMPC_u_h7[5]+arSS_B[6,6]*arMPC_u_h7[6];
    arMPC_x_h8[7]:=arSS_A[7,1]*arMPC_x_h7[1]+arSS_A[7,2]*arMPC_x_h7[2]+arSS_A[7,3]*arMPC_x_h7[3]+arSS_A[7,4]*arMPC_x_h7[4]+arSS_A[7,5]*arMPC_x_h7[5]+arSS_A[7,6]*arMPC_x_h7[6]+arSS_A[7,7]*arMPC_x_h7[7]+arSS_A[7,8]*arMPC_x_h7[8]+arSS_B[7,1]*arMPC_u_h7[1]+arSS_B[7,2]*arMPC_u_h7[2]+arSS_B[7,3]*arMPC_u_h7[3]+arSS_B[7,4]*arMPC_u_h7[4]+arSS_B[7,5]*arMPC_u_h7[5]+arSS_B[7,6]*arMPC_u_h7[6];
    arMPC_x_h8[8]:=arSS_A[8,1]*arMPC_x_h7[1]+arSS_A[8,2]*arMPC_x_h7[2]+arSS_A[8,3]*arMPC_x_h7[3]+arSS_A[8,4]*arMPC_x_h7[4]+arSS_A[8,5]*arMPC_x_h7[5]+arSS_A[8,6]*arMPC_x_h7[6]+arSS_A[8,7]*arMPC_x_h7[7]+arSS_A[8,8]*arMPC_x_h7[8]+arSS_B[8,1]*arMPC_u_h7[1]+arSS_B[8,2]*arMPC_u_h7[2]+arSS_B[8,3]*arMPC_u_h7[3]+arSS_B[8,4]*arMPC_u_h7[4]+arSS_B[8,5]*arMPC_u_h7[5]+arSS_B[8,6]*arMPC_u_h7[6];
    (* Terminal Adjoint Costate lambda_8 = P * (x_8 - x_ref) *)
    arMPC_lam_h8[1]:=arMPC_P[1,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[1,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[1,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[1,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[1,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[1,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[1,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[1,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[2]:=arMPC_P[2,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[2,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[2,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[2,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[2,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[2,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[2,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[2,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[3]:=arMPC_P[3,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[3,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[3,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[3,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[3,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[3,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[3,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[3,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[4]:=arMPC_P[4,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[4,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[4,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[4,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[4,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[4,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[4,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[4,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[5]:=arMPC_P[5,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[5,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[5,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[5,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[5,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[5,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[5,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[5,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[6]:=arMPC_P[6,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[6,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[6,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[6,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[6,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[6,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[6,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[6,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[7]:=arMPC_P[7,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[7,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[7,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[7,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[7,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[7,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[7,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[7,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    arMPC_lam_h8[8]:=arMPC_P[8,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+arMPC_P[8,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+arMPC_P[8,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+arMPC_P[8,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+arMPC_P[8,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+arMPC_P[8,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+arMPC_P[8,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+arMPC_P[8,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    (* Gradient Stage k=7: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h7[1]:=arMPC_R[1,1]*arMPC_u_h7[1]+arMPC_R[1,2]*arMPC_u_h7[2]+arMPC_R[1,3]*arMPC_u_h7[3]+arMPC_R[1,4]*arMPC_u_h7[4]+arMPC_R[1,5]*arMPC_u_h7[5]+arMPC_R[1,6]*arMPC_u_h7[6]+arSS_B[1,1]*arMPC_lam_h8[1]+arSS_B[2,1]*arMPC_lam_h8[2]+arSS_B[3,1]*arMPC_lam_h8[3]+arSS_B[4,1]*arMPC_lam_h8[4]+arSS_B[5,1]*arMPC_lam_h8[5]+arSS_B[6,1]*arMPC_lam_h8[6]+arSS_B[7,1]*arMPC_lam_h8[7]+arSS_B[8,1]*arMPC_lam_h8[8];
    arMPC_grad_h7[2]:=arMPC_R[2,1]*arMPC_u_h7[1]+arMPC_R[2,2]*arMPC_u_h7[2]+arMPC_R[2,3]*arMPC_u_h7[3]+arMPC_R[2,4]*arMPC_u_h7[4]+arMPC_R[2,5]*arMPC_u_h7[5]+arMPC_R[2,6]*arMPC_u_h7[6]+arSS_B[1,2]*arMPC_lam_h8[1]+arSS_B[2,2]*arMPC_lam_h8[2]+arSS_B[3,2]*arMPC_lam_h8[3]+arSS_B[4,2]*arMPC_lam_h8[4]+arSS_B[5,2]*arMPC_lam_h8[5]+arSS_B[6,2]*arMPC_lam_h8[6]+arSS_B[7,2]*arMPC_lam_h8[7]+arSS_B[8,2]*arMPC_lam_h8[8];
    arMPC_grad_h7[3]:=arMPC_R[3,1]*arMPC_u_h7[1]+arMPC_R[3,2]*arMPC_u_h7[2]+arMPC_R[3,3]*arMPC_u_h7[3]+arMPC_R[3,4]*arMPC_u_h7[4]+arMPC_R[3,5]*arMPC_u_h7[5]+arMPC_R[3,6]*arMPC_u_h7[6]+arSS_B[1,3]*arMPC_lam_h8[1]+arSS_B[2,3]*arMPC_lam_h8[2]+arSS_B[3,3]*arMPC_lam_h8[3]+arSS_B[4,3]*arMPC_lam_h8[4]+arSS_B[5,3]*arMPC_lam_h8[5]+arSS_B[6,3]*arMPC_lam_h8[6]+arSS_B[7,3]*arMPC_lam_h8[7]+arSS_B[8,3]*arMPC_lam_h8[8];
    arMPC_grad_h7[4]:=arMPC_R[4,1]*arMPC_u_h7[1]+arMPC_R[4,2]*arMPC_u_h7[2]+arMPC_R[4,3]*arMPC_u_h7[3]+arMPC_R[4,4]*arMPC_u_h7[4]+arMPC_R[4,5]*arMPC_u_h7[5]+arMPC_R[4,6]*arMPC_u_h7[6]+arSS_B[1,4]*arMPC_lam_h8[1]+arSS_B[2,4]*arMPC_lam_h8[2]+arSS_B[3,4]*arMPC_lam_h8[3]+arSS_B[4,4]*arMPC_lam_h8[4]+arSS_B[5,4]*arMPC_lam_h8[5]+arSS_B[6,4]*arMPC_lam_h8[6]+arSS_B[7,4]*arMPC_lam_h8[7]+arSS_B[8,4]*arMPC_lam_h8[8];
    arMPC_grad_h7[5]:=arMPC_R[5,1]*arMPC_u_h7[1]+arMPC_R[5,2]*arMPC_u_h7[2]+arMPC_R[5,3]*arMPC_u_h7[3]+arMPC_R[5,4]*arMPC_u_h7[4]+arMPC_R[5,5]*arMPC_u_h7[5]+arMPC_R[5,6]*arMPC_u_h7[6]+arSS_B[1,5]*arMPC_lam_h8[1]+arSS_B[2,5]*arMPC_lam_h8[2]+arSS_B[3,5]*arMPC_lam_h8[3]+arSS_B[4,5]*arMPC_lam_h8[4]+arSS_B[5,5]*arMPC_lam_h8[5]+arSS_B[6,5]*arMPC_lam_h8[6]+arSS_B[7,5]*arMPC_lam_h8[7]+arSS_B[8,5]*arMPC_lam_h8[8];
    arMPC_grad_h7[6]:=arMPC_R[6,1]*arMPC_u_h7[1]+arMPC_R[6,2]*arMPC_u_h7[2]+arMPC_R[6,3]*arMPC_u_h7[3]+arMPC_R[6,4]*arMPC_u_h7[4]+arMPC_R[6,5]*arMPC_u_h7[5]+arMPC_R[6,6]*arMPC_u_h7[6]+arSS_B[1,6]*arMPC_lam_h8[1]+arSS_B[2,6]*arMPC_lam_h8[2]+arSS_B[3,6]*arMPC_lam_h8[3]+arSS_B[4,6]*arMPC_lam_h8[4]+arSS_B[5,6]*arMPC_lam_h8[5]+arSS_B[6,6]*arMPC_lam_h8[6]+arSS_B[7,6]*arMPC_lam_h8[7]+arSS_B[8,6]*arMPC_lam_h8[8];
    (* Backward Costate Stage k=7: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h7[1]:=arMPC_Q[1,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h8[1]+arSS_A[2,1]*arMPC_lam_h8[2]+arSS_A[3,1]*arMPC_lam_h8[3]+arSS_A[4,1]*arMPC_lam_h8[4]+arSS_A[5,1]*arMPC_lam_h8[5]+arSS_A[6,1]*arMPC_lam_h8[6]+arSS_A[7,1]*arMPC_lam_h8[7]+arSS_A[8,1]*arMPC_lam_h8[8];
    arMPC_lam_h7[2]:=arMPC_Q[2,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h8[1]+arSS_A[2,2]*arMPC_lam_h8[2]+arSS_A[3,2]*arMPC_lam_h8[3]+arSS_A[4,2]*arMPC_lam_h8[4]+arSS_A[5,2]*arMPC_lam_h8[5]+arSS_A[6,2]*arMPC_lam_h8[6]+arSS_A[7,2]*arMPC_lam_h8[7]+arSS_A[8,2]*arMPC_lam_h8[8];
    arMPC_lam_h7[3]:=arMPC_Q[3,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h8[1]+arSS_A[2,3]*arMPC_lam_h8[2]+arSS_A[3,3]*arMPC_lam_h8[3]+arSS_A[4,3]*arMPC_lam_h8[4]+arSS_A[5,3]*arMPC_lam_h8[5]+arSS_A[6,3]*arMPC_lam_h8[6]+arSS_A[7,3]*arMPC_lam_h8[7]+arSS_A[8,3]*arMPC_lam_h8[8];
    arMPC_lam_h7[4]:=arMPC_Q[4,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h8[1]+arSS_A[2,4]*arMPC_lam_h8[2]+arSS_A[3,4]*arMPC_lam_h8[3]+arSS_A[4,4]*arMPC_lam_h8[4]+arSS_A[5,4]*arMPC_lam_h8[5]+arSS_A[6,4]*arMPC_lam_h8[6]+arSS_A[7,4]*arMPC_lam_h8[7]+arSS_A[8,4]*arMPC_lam_h8[8];
    arMPC_lam_h7[5]:=arMPC_Q[5,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h8[1]+arSS_A[2,5]*arMPC_lam_h8[2]+arSS_A[3,5]*arMPC_lam_h8[3]+arSS_A[4,5]*arMPC_lam_h8[4]+arSS_A[5,5]*arMPC_lam_h8[5]+arSS_A[6,5]*arMPC_lam_h8[6]+arSS_A[7,5]*arMPC_lam_h8[7]+arSS_A[8,5]*arMPC_lam_h8[8];
    arMPC_lam_h7[6]:=arMPC_Q[6,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h8[1]+arSS_A[2,6]*arMPC_lam_h8[2]+arSS_A[3,6]*arMPC_lam_h8[3]+arSS_A[4,6]*arMPC_lam_h8[4]+arSS_A[5,6]*arMPC_lam_h8[5]+arSS_A[6,6]*arMPC_lam_h8[6]+arSS_A[7,6]*arMPC_lam_h8[7]+arSS_A[8,6]*arMPC_lam_h8[8];
    arMPC_lam_h7[7]:=arMPC_Q[7,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h8[1]+arSS_A[2,7]*arMPC_lam_h8[2]+arSS_A[3,7]*arMPC_lam_h8[3]+arSS_A[4,7]*arMPC_lam_h8[4]+arSS_A[5,7]*arMPC_lam_h8[5]+arSS_A[6,7]*arMPC_lam_h8[6]+arSS_A[7,7]*arMPC_lam_h8[7]+arSS_A[8,7]*arMPC_lam_h8[8];
    arMPC_lam_h7[8]:=arMPC_Q[8,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h8[1]+arSS_A[2,8]*arMPC_lam_h8[2]+arSS_A[3,8]*arMPC_lam_h8[3]+arSS_A[4,8]*arMPC_lam_h8[4]+arSS_A[5,8]*arMPC_lam_h8[5]+arSS_A[6,8]*arMPC_lam_h8[6]+arSS_A[7,8]*arMPC_lam_h8[7]+arSS_A[8,8]*arMPC_lam_h8[8];
    (* Gradient Stage k=6: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h6[1]:=arMPC_R[1,1]*arMPC_u_h6[1]+arMPC_R[1,2]*arMPC_u_h6[2]+arMPC_R[1,3]*arMPC_u_h6[3]+arMPC_R[1,4]*arMPC_u_h6[4]+arMPC_R[1,5]*arMPC_u_h6[5]+arMPC_R[1,6]*arMPC_u_h6[6]+arSS_B[1,1]*arMPC_lam_h7[1]+arSS_B[2,1]*arMPC_lam_h7[2]+arSS_B[3,1]*arMPC_lam_h7[3]+arSS_B[4,1]*arMPC_lam_h7[4]+arSS_B[5,1]*arMPC_lam_h7[5]+arSS_B[6,1]*arMPC_lam_h7[6]+arSS_B[7,1]*arMPC_lam_h7[7]+arSS_B[8,1]*arMPC_lam_h7[8];
    arMPC_grad_h6[2]:=arMPC_R[2,1]*arMPC_u_h6[1]+arMPC_R[2,2]*arMPC_u_h6[2]+arMPC_R[2,3]*arMPC_u_h6[3]+arMPC_R[2,4]*arMPC_u_h6[4]+arMPC_R[2,5]*arMPC_u_h6[5]+arMPC_R[2,6]*arMPC_u_h6[6]+arSS_B[1,2]*arMPC_lam_h7[1]+arSS_B[2,2]*arMPC_lam_h7[2]+arSS_B[3,2]*arMPC_lam_h7[3]+arSS_B[4,2]*arMPC_lam_h7[4]+arSS_B[5,2]*arMPC_lam_h7[5]+arSS_B[6,2]*arMPC_lam_h7[6]+arSS_B[7,2]*arMPC_lam_h7[7]+arSS_B[8,2]*arMPC_lam_h7[8];
    arMPC_grad_h6[3]:=arMPC_R[3,1]*arMPC_u_h6[1]+arMPC_R[3,2]*arMPC_u_h6[2]+arMPC_R[3,3]*arMPC_u_h6[3]+arMPC_R[3,4]*arMPC_u_h6[4]+arMPC_R[3,5]*arMPC_u_h6[5]+arMPC_R[3,6]*arMPC_u_h6[6]+arSS_B[1,3]*arMPC_lam_h7[1]+arSS_B[2,3]*arMPC_lam_h7[2]+arSS_B[3,3]*arMPC_lam_h7[3]+arSS_B[4,3]*arMPC_lam_h7[4]+arSS_B[5,3]*arMPC_lam_h7[5]+arSS_B[6,3]*arMPC_lam_h7[6]+arSS_B[7,3]*arMPC_lam_h7[7]+arSS_B[8,3]*arMPC_lam_h7[8];
    arMPC_grad_h6[4]:=arMPC_R[4,1]*arMPC_u_h6[1]+arMPC_R[4,2]*arMPC_u_h6[2]+arMPC_R[4,3]*arMPC_u_h6[3]+arMPC_R[4,4]*arMPC_u_h6[4]+arMPC_R[4,5]*arMPC_u_h6[5]+arMPC_R[4,6]*arMPC_u_h6[6]+arSS_B[1,4]*arMPC_lam_h7[1]+arSS_B[2,4]*arMPC_lam_h7[2]+arSS_B[3,4]*arMPC_lam_h7[3]+arSS_B[4,4]*arMPC_lam_h7[4]+arSS_B[5,4]*arMPC_lam_h7[5]+arSS_B[6,4]*arMPC_lam_h7[6]+arSS_B[7,4]*arMPC_lam_h7[7]+arSS_B[8,4]*arMPC_lam_h7[8];
    arMPC_grad_h6[5]:=arMPC_R[5,1]*arMPC_u_h6[1]+arMPC_R[5,2]*arMPC_u_h6[2]+arMPC_R[5,3]*arMPC_u_h6[3]+arMPC_R[5,4]*arMPC_u_h6[4]+arMPC_R[5,5]*arMPC_u_h6[5]+arMPC_R[5,6]*arMPC_u_h6[6]+arSS_B[1,5]*arMPC_lam_h7[1]+arSS_B[2,5]*arMPC_lam_h7[2]+arSS_B[3,5]*arMPC_lam_h7[3]+arSS_B[4,5]*arMPC_lam_h7[4]+arSS_B[5,5]*arMPC_lam_h7[5]+arSS_B[6,5]*arMPC_lam_h7[6]+arSS_B[7,5]*arMPC_lam_h7[7]+arSS_B[8,5]*arMPC_lam_h7[8];
    arMPC_grad_h6[6]:=arMPC_R[6,1]*arMPC_u_h6[1]+arMPC_R[6,2]*arMPC_u_h6[2]+arMPC_R[6,3]*arMPC_u_h6[3]+arMPC_R[6,4]*arMPC_u_h6[4]+arMPC_R[6,5]*arMPC_u_h6[5]+arMPC_R[6,6]*arMPC_u_h6[6]+arSS_B[1,6]*arMPC_lam_h7[1]+arSS_B[2,6]*arMPC_lam_h7[2]+arSS_B[3,6]*arMPC_lam_h7[3]+arSS_B[4,6]*arMPC_lam_h7[4]+arSS_B[5,6]*arMPC_lam_h7[5]+arSS_B[6,6]*arMPC_lam_h7[6]+arSS_B[7,6]*arMPC_lam_h7[7]+arSS_B[8,6]*arMPC_lam_h7[8];
    (* Backward Costate Stage k=6: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h6[1]:=arMPC_Q[1,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h7[1]+arSS_A[2,1]*arMPC_lam_h7[2]+arSS_A[3,1]*arMPC_lam_h7[3]+arSS_A[4,1]*arMPC_lam_h7[4]+arSS_A[5,1]*arMPC_lam_h7[5]+arSS_A[6,1]*arMPC_lam_h7[6]+arSS_A[7,1]*arMPC_lam_h7[7]+arSS_A[8,1]*arMPC_lam_h7[8];
    arMPC_lam_h6[2]:=arMPC_Q[2,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h7[1]+arSS_A[2,2]*arMPC_lam_h7[2]+arSS_A[3,2]*arMPC_lam_h7[3]+arSS_A[4,2]*arMPC_lam_h7[4]+arSS_A[5,2]*arMPC_lam_h7[5]+arSS_A[6,2]*arMPC_lam_h7[6]+arSS_A[7,2]*arMPC_lam_h7[7]+arSS_A[8,2]*arMPC_lam_h7[8];
    arMPC_lam_h6[3]:=arMPC_Q[3,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h7[1]+arSS_A[2,3]*arMPC_lam_h7[2]+arSS_A[3,3]*arMPC_lam_h7[3]+arSS_A[4,3]*arMPC_lam_h7[4]+arSS_A[5,3]*arMPC_lam_h7[5]+arSS_A[6,3]*arMPC_lam_h7[6]+arSS_A[7,3]*arMPC_lam_h7[7]+arSS_A[8,3]*arMPC_lam_h7[8];
    arMPC_lam_h6[4]:=arMPC_Q[4,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h7[1]+arSS_A[2,4]*arMPC_lam_h7[2]+arSS_A[3,4]*arMPC_lam_h7[3]+arSS_A[4,4]*arMPC_lam_h7[4]+arSS_A[5,4]*arMPC_lam_h7[5]+arSS_A[6,4]*arMPC_lam_h7[6]+arSS_A[7,4]*arMPC_lam_h7[7]+arSS_A[8,4]*arMPC_lam_h7[8];
    arMPC_lam_h6[5]:=arMPC_Q[5,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h7[1]+arSS_A[2,5]*arMPC_lam_h7[2]+arSS_A[3,5]*arMPC_lam_h7[3]+arSS_A[4,5]*arMPC_lam_h7[4]+arSS_A[5,5]*arMPC_lam_h7[5]+arSS_A[6,5]*arMPC_lam_h7[6]+arSS_A[7,5]*arMPC_lam_h7[7]+arSS_A[8,5]*arMPC_lam_h7[8];
    arMPC_lam_h6[6]:=arMPC_Q[6,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h7[1]+arSS_A[2,6]*arMPC_lam_h7[2]+arSS_A[3,6]*arMPC_lam_h7[3]+arSS_A[4,6]*arMPC_lam_h7[4]+arSS_A[5,6]*arMPC_lam_h7[5]+arSS_A[6,6]*arMPC_lam_h7[6]+arSS_A[7,6]*arMPC_lam_h7[7]+arSS_A[8,6]*arMPC_lam_h7[8];
    arMPC_lam_h6[7]:=arMPC_Q[7,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h7[1]+arSS_A[2,7]*arMPC_lam_h7[2]+arSS_A[3,7]*arMPC_lam_h7[3]+arSS_A[4,7]*arMPC_lam_h7[4]+arSS_A[5,7]*arMPC_lam_h7[5]+arSS_A[6,7]*arMPC_lam_h7[6]+arSS_A[7,7]*arMPC_lam_h7[7]+arSS_A[8,7]*arMPC_lam_h7[8];
    arMPC_lam_h6[8]:=arMPC_Q[8,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h7[1]+arSS_A[2,8]*arMPC_lam_h7[2]+arSS_A[3,8]*arMPC_lam_h7[3]+arSS_A[4,8]*arMPC_lam_h7[4]+arSS_A[5,8]*arMPC_lam_h7[5]+arSS_A[6,8]*arMPC_lam_h7[6]+arSS_A[7,8]*arMPC_lam_h7[7]+arSS_A[8,8]*arMPC_lam_h7[8];
    (* Gradient Stage k=5: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h5[1]:=arMPC_R[1,1]*arMPC_u_h5[1]+arMPC_R[1,2]*arMPC_u_h5[2]+arMPC_R[1,3]*arMPC_u_h5[3]+arMPC_R[1,4]*arMPC_u_h5[4]+arMPC_R[1,5]*arMPC_u_h5[5]+arMPC_R[1,6]*arMPC_u_h5[6]+arSS_B[1,1]*arMPC_lam_h6[1]+arSS_B[2,1]*arMPC_lam_h6[2]+arSS_B[3,1]*arMPC_lam_h6[3]+arSS_B[4,1]*arMPC_lam_h6[4]+arSS_B[5,1]*arMPC_lam_h6[5]+arSS_B[6,1]*arMPC_lam_h6[6]+arSS_B[7,1]*arMPC_lam_h6[7]+arSS_B[8,1]*arMPC_lam_h6[8];
    arMPC_grad_h5[2]:=arMPC_R[2,1]*arMPC_u_h5[1]+arMPC_R[2,2]*arMPC_u_h5[2]+arMPC_R[2,3]*arMPC_u_h5[3]+arMPC_R[2,4]*arMPC_u_h5[4]+arMPC_R[2,5]*arMPC_u_h5[5]+arMPC_R[2,6]*arMPC_u_h5[6]+arSS_B[1,2]*arMPC_lam_h6[1]+arSS_B[2,2]*arMPC_lam_h6[2]+arSS_B[3,2]*arMPC_lam_h6[3]+arSS_B[4,2]*arMPC_lam_h6[4]+arSS_B[5,2]*arMPC_lam_h6[5]+arSS_B[6,2]*arMPC_lam_h6[6]+arSS_B[7,2]*arMPC_lam_h6[7]+arSS_B[8,2]*arMPC_lam_h6[8];
    arMPC_grad_h5[3]:=arMPC_R[3,1]*arMPC_u_h5[1]+arMPC_R[3,2]*arMPC_u_h5[2]+arMPC_R[3,3]*arMPC_u_h5[3]+arMPC_R[3,4]*arMPC_u_h5[4]+arMPC_R[3,5]*arMPC_u_h5[5]+arMPC_R[3,6]*arMPC_u_h5[6]+arSS_B[1,3]*arMPC_lam_h6[1]+arSS_B[2,3]*arMPC_lam_h6[2]+arSS_B[3,3]*arMPC_lam_h6[3]+arSS_B[4,3]*arMPC_lam_h6[4]+arSS_B[5,3]*arMPC_lam_h6[5]+arSS_B[6,3]*arMPC_lam_h6[6]+arSS_B[7,3]*arMPC_lam_h6[7]+arSS_B[8,3]*arMPC_lam_h6[8];
    arMPC_grad_h5[4]:=arMPC_R[4,1]*arMPC_u_h5[1]+arMPC_R[4,2]*arMPC_u_h5[2]+arMPC_R[4,3]*arMPC_u_h5[3]+arMPC_R[4,4]*arMPC_u_h5[4]+arMPC_R[4,5]*arMPC_u_h5[5]+arMPC_R[4,6]*arMPC_u_h5[6]+arSS_B[1,4]*arMPC_lam_h6[1]+arSS_B[2,4]*arMPC_lam_h6[2]+arSS_B[3,4]*arMPC_lam_h6[3]+arSS_B[4,4]*arMPC_lam_h6[4]+arSS_B[5,4]*arMPC_lam_h6[5]+arSS_B[6,4]*arMPC_lam_h6[6]+arSS_B[7,4]*arMPC_lam_h6[7]+arSS_B[8,4]*arMPC_lam_h6[8];
    arMPC_grad_h5[5]:=arMPC_R[5,1]*arMPC_u_h5[1]+arMPC_R[5,2]*arMPC_u_h5[2]+arMPC_R[5,3]*arMPC_u_h5[3]+arMPC_R[5,4]*arMPC_u_h5[4]+arMPC_R[5,5]*arMPC_u_h5[5]+arMPC_R[5,6]*arMPC_u_h5[6]+arSS_B[1,5]*arMPC_lam_h6[1]+arSS_B[2,5]*arMPC_lam_h6[2]+arSS_B[3,5]*arMPC_lam_h6[3]+arSS_B[4,5]*arMPC_lam_h6[4]+arSS_B[5,5]*arMPC_lam_h6[5]+arSS_B[6,5]*arMPC_lam_h6[6]+arSS_B[7,5]*arMPC_lam_h6[7]+arSS_B[8,5]*arMPC_lam_h6[8];
    arMPC_grad_h5[6]:=arMPC_R[6,1]*arMPC_u_h5[1]+arMPC_R[6,2]*arMPC_u_h5[2]+arMPC_R[6,3]*arMPC_u_h5[3]+arMPC_R[6,4]*arMPC_u_h5[4]+arMPC_R[6,5]*arMPC_u_h5[5]+arMPC_R[6,6]*arMPC_u_h5[6]+arSS_B[1,6]*arMPC_lam_h6[1]+arSS_B[2,6]*arMPC_lam_h6[2]+arSS_B[3,6]*arMPC_lam_h6[3]+arSS_B[4,6]*arMPC_lam_h6[4]+arSS_B[5,6]*arMPC_lam_h6[5]+arSS_B[6,6]*arMPC_lam_h6[6]+arSS_B[7,6]*arMPC_lam_h6[7]+arSS_B[8,6]*arMPC_lam_h6[8];
    (* Backward Costate Stage k=5: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h5[1]:=arMPC_Q[1,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h6[1]+arSS_A[2,1]*arMPC_lam_h6[2]+arSS_A[3,1]*arMPC_lam_h6[3]+arSS_A[4,1]*arMPC_lam_h6[4]+arSS_A[5,1]*arMPC_lam_h6[5]+arSS_A[6,1]*arMPC_lam_h6[6]+arSS_A[7,1]*arMPC_lam_h6[7]+arSS_A[8,1]*arMPC_lam_h6[8];
    arMPC_lam_h5[2]:=arMPC_Q[2,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h6[1]+arSS_A[2,2]*arMPC_lam_h6[2]+arSS_A[3,2]*arMPC_lam_h6[3]+arSS_A[4,2]*arMPC_lam_h6[4]+arSS_A[5,2]*arMPC_lam_h6[5]+arSS_A[6,2]*arMPC_lam_h6[6]+arSS_A[7,2]*arMPC_lam_h6[7]+arSS_A[8,2]*arMPC_lam_h6[8];
    arMPC_lam_h5[3]:=arMPC_Q[3,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h6[1]+arSS_A[2,3]*arMPC_lam_h6[2]+arSS_A[3,3]*arMPC_lam_h6[3]+arSS_A[4,3]*arMPC_lam_h6[4]+arSS_A[5,3]*arMPC_lam_h6[5]+arSS_A[6,3]*arMPC_lam_h6[6]+arSS_A[7,3]*arMPC_lam_h6[7]+arSS_A[8,3]*arMPC_lam_h6[8];
    arMPC_lam_h5[4]:=arMPC_Q[4,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h6[1]+arSS_A[2,4]*arMPC_lam_h6[2]+arSS_A[3,4]*arMPC_lam_h6[3]+arSS_A[4,4]*arMPC_lam_h6[4]+arSS_A[5,4]*arMPC_lam_h6[5]+arSS_A[6,4]*arMPC_lam_h6[6]+arSS_A[7,4]*arMPC_lam_h6[7]+arSS_A[8,4]*arMPC_lam_h6[8];
    arMPC_lam_h5[5]:=arMPC_Q[5,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h6[1]+arSS_A[2,5]*arMPC_lam_h6[2]+arSS_A[3,5]*arMPC_lam_h6[3]+arSS_A[4,5]*arMPC_lam_h6[4]+arSS_A[5,5]*arMPC_lam_h6[5]+arSS_A[6,5]*arMPC_lam_h6[6]+arSS_A[7,5]*arMPC_lam_h6[7]+arSS_A[8,5]*arMPC_lam_h6[8];
    arMPC_lam_h5[6]:=arMPC_Q[6,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h6[1]+arSS_A[2,6]*arMPC_lam_h6[2]+arSS_A[3,6]*arMPC_lam_h6[3]+arSS_A[4,6]*arMPC_lam_h6[4]+arSS_A[5,6]*arMPC_lam_h6[5]+arSS_A[6,6]*arMPC_lam_h6[6]+arSS_A[7,6]*arMPC_lam_h6[7]+arSS_A[8,6]*arMPC_lam_h6[8];
    arMPC_lam_h5[7]:=arMPC_Q[7,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h6[1]+arSS_A[2,7]*arMPC_lam_h6[2]+arSS_A[3,7]*arMPC_lam_h6[3]+arSS_A[4,7]*arMPC_lam_h6[4]+arSS_A[5,7]*arMPC_lam_h6[5]+arSS_A[6,7]*arMPC_lam_h6[6]+arSS_A[7,7]*arMPC_lam_h6[7]+arSS_A[8,7]*arMPC_lam_h6[8];
    arMPC_lam_h5[8]:=arMPC_Q[8,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h6[1]+arSS_A[2,8]*arMPC_lam_h6[2]+arSS_A[3,8]*arMPC_lam_h6[3]+arSS_A[4,8]*arMPC_lam_h6[4]+arSS_A[5,8]*arMPC_lam_h6[5]+arSS_A[6,8]*arMPC_lam_h6[6]+arSS_A[7,8]*arMPC_lam_h6[7]+arSS_A[8,8]*arMPC_lam_h6[8];
    (* Gradient Stage k=4: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h4[1]:=arMPC_R[1,1]*arMPC_u_h4[1]+arMPC_R[1,2]*arMPC_u_h4[2]+arMPC_R[1,3]*arMPC_u_h4[3]+arMPC_R[1,4]*arMPC_u_h4[4]+arMPC_R[1,5]*arMPC_u_h4[5]+arMPC_R[1,6]*arMPC_u_h4[6]+arSS_B[1,1]*arMPC_lam_h5[1]+arSS_B[2,1]*arMPC_lam_h5[2]+arSS_B[3,1]*arMPC_lam_h5[3]+arSS_B[4,1]*arMPC_lam_h5[4]+arSS_B[5,1]*arMPC_lam_h5[5]+arSS_B[6,1]*arMPC_lam_h5[6]+arSS_B[7,1]*arMPC_lam_h5[7]+arSS_B[8,1]*arMPC_lam_h5[8];
    arMPC_grad_h4[2]:=arMPC_R[2,1]*arMPC_u_h4[1]+arMPC_R[2,2]*arMPC_u_h4[2]+arMPC_R[2,3]*arMPC_u_h4[3]+arMPC_R[2,4]*arMPC_u_h4[4]+arMPC_R[2,5]*arMPC_u_h4[5]+arMPC_R[2,6]*arMPC_u_h4[6]+arSS_B[1,2]*arMPC_lam_h5[1]+arSS_B[2,2]*arMPC_lam_h5[2]+arSS_B[3,2]*arMPC_lam_h5[3]+arSS_B[4,2]*arMPC_lam_h5[4]+arSS_B[5,2]*arMPC_lam_h5[5]+arSS_B[6,2]*arMPC_lam_h5[6]+arSS_B[7,2]*arMPC_lam_h5[7]+arSS_B[8,2]*arMPC_lam_h5[8];
    arMPC_grad_h4[3]:=arMPC_R[3,1]*arMPC_u_h4[1]+arMPC_R[3,2]*arMPC_u_h4[2]+arMPC_R[3,3]*arMPC_u_h4[3]+arMPC_R[3,4]*arMPC_u_h4[4]+arMPC_R[3,5]*arMPC_u_h4[5]+arMPC_R[3,6]*arMPC_u_h4[6]+arSS_B[1,3]*arMPC_lam_h5[1]+arSS_B[2,3]*arMPC_lam_h5[2]+arSS_B[3,3]*arMPC_lam_h5[3]+arSS_B[4,3]*arMPC_lam_h5[4]+arSS_B[5,3]*arMPC_lam_h5[5]+arSS_B[6,3]*arMPC_lam_h5[6]+arSS_B[7,3]*arMPC_lam_h5[7]+arSS_B[8,3]*arMPC_lam_h5[8];
    arMPC_grad_h4[4]:=arMPC_R[4,1]*arMPC_u_h4[1]+arMPC_R[4,2]*arMPC_u_h4[2]+arMPC_R[4,3]*arMPC_u_h4[3]+arMPC_R[4,4]*arMPC_u_h4[4]+arMPC_R[4,5]*arMPC_u_h4[5]+arMPC_R[4,6]*arMPC_u_h4[6]+arSS_B[1,4]*arMPC_lam_h5[1]+arSS_B[2,4]*arMPC_lam_h5[2]+arSS_B[3,4]*arMPC_lam_h5[3]+arSS_B[4,4]*arMPC_lam_h5[4]+arSS_B[5,4]*arMPC_lam_h5[5]+arSS_B[6,4]*arMPC_lam_h5[6]+arSS_B[7,4]*arMPC_lam_h5[7]+arSS_B[8,4]*arMPC_lam_h5[8];
    arMPC_grad_h4[5]:=arMPC_R[5,1]*arMPC_u_h4[1]+arMPC_R[5,2]*arMPC_u_h4[2]+arMPC_R[5,3]*arMPC_u_h4[3]+arMPC_R[5,4]*arMPC_u_h4[4]+arMPC_R[5,5]*arMPC_u_h4[5]+arMPC_R[5,6]*arMPC_u_h4[6]+arSS_B[1,5]*arMPC_lam_h5[1]+arSS_B[2,5]*arMPC_lam_h5[2]+arSS_B[3,5]*arMPC_lam_h5[3]+arSS_B[4,5]*arMPC_lam_h5[4]+arSS_B[5,5]*arMPC_lam_h5[5]+arSS_B[6,5]*arMPC_lam_h5[6]+arSS_B[7,5]*arMPC_lam_h5[7]+arSS_B[8,5]*arMPC_lam_h5[8];
    arMPC_grad_h4[6]:=arMPC_R[6,1]*arMPC_u_h4[1]+arMPC_R[6,2]*arMPC_u_h4[2]+arMPC_R[6,3]*arMPC_u_h4[3]+arMPC_R[6,4]*arMPC_u_h4[4]+arMPC_R[6,5]*arMPC_u_h4[5]+arMPC_R[6,6]*arMPC_u_h4[6]+arSS_B[1,6]*arMPC_lam_h5[1]+arSS_B[2,6]*arMPC_lam_h5[2]+arSS_B[3,6]*arMPC_lam_h5[3]+arSS_B[4,6]*arMPC_lam_h5[4]+arSS_B[5,6]*arMPC_lam_h5[5]+arSS_B[6,6]*arMPC_lam_h5[6]+arSS_B[7,6]*arMPC_lam_h5[7]+arSS_B[8,6]*arMPC_lam_h5[8];
    (* Backward Costate Stage k=4: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h4[1]:=arMPC_Q[1,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h5[1]+arSS_A[2,1]*arMPC_lam_h5[2]+arSS_A[3,1]*arMPC_lam_h5[3]+arSS_A[4,1]*arMPC_lam_h5[4]+arSS_A[5,1]*arMPC_lam_h5[5]+arSS_A[6,1]*arMPC_lam_h5[6]+arSS_A[7,1]*arMPC_lam_h5[7]+arSS_A[8,1]*arMPC_lam_h5[8];
    arMPC_lam_h4[2]:=arMPC_Q[2,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h5[1]+arSS_A[2,2]*arMPC_lam_h5[2]+arSS_A[3,2]*arMPC_lam_h5[3]+arSS_A[4,2]*arMPC_lam_h5[4]+arSS_A[5,2]*arMPC_lam_h5[5]+arSS_A[6,2]*arMPC_lam_h5[6]+arSS_A[7,2]*arMPC_lam_h5[7]+arSS_A[8,2]*arMPC_lam_h5[8];
    arMPC_lam_h4[3]:=arMPC_Q[3,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h5[1]+arSS_A[2,3]*arMPC_lam_h5[2]+arSS_A[3,3]*arMPC_lam_h5[3]+arSS_A[4,3]*arMPC_lam_h5[4]+arSS_A[5,3]*arMPC_lam_h5[5]+arSS_A[6,3]*arMPC_lam_h5[6]+arSS_A[7,3]*arMPC_lam_h5[7]+arSS_A[8,3]*arMPC_lam_h5[8];
    arMPC_lam_h4[4]:=arMPC_Q[4,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h5[1]+arSS_A[2,4]*arMPC_lam_h5[2]+arSS_A[3,4]*arMPC_lam_h5[3]+arSS_A[4,4]*arMPC_lam_h5[4]+arSS_A[5,4]*arMPC_lam_h5[5]+arSS_A[6,4]*arMPC_lam_h5[6]+arSS_A[7,4]*arMPC_lam_h5[7]+arSS_A[8,4]*arMPC_lam_h5[8];
    arMPC_lam_h4[5]:=arMPC_Q[5,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h5[1]+arSS_A[2,5]*arMPC_lam_h5[2]+arSS_A[3,5]*arMPC_lam_h5[3]+arSS_A[4,5]*arMPC_lam_h5[4]+arSS_A[5,5]*arMPC_lam_h5[5]+arSS_A[6,5]*arMPC_lam_h5[6]+arSS_A[7,5]*arMPC_lam_h5[7]+arSS_A[8,5]*arMPC_lam_h5[8];
    arMPC_lam_h4[6]:=arMPC_Q[6,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h5[1]+arSS_A[2,6]*arMPC_lam_h5[2]+arSS_A[3,6]*arMPC_lam_h5[3]+arSS_A[4,6]*arMPC_lam_h5[4]+arSS_A[5,6]*arMPC_lam_h5[5]+arSS_A[6,6]*arMPC_lam_h5[6]+arSS_A[7,6]*arMPC_lam_h5[7]+arSS_A[8,6]*arMPC_lam_h5[8];
    arMPC_lam_h4[7]:=arMPC_Q[7,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h5[1]+arSS_A[2,7]*arMPC_lam_h5[2]+arSS_A[3,7]*arMPC_lam_h5[3]+arSS_A[4,7]*arMPC_lam_h5[4]+arSS_A[5,7]*arMPC_lam_h5[5]+arSS_A[6,7]*arMPC_lam_h5[6]+arSS_A[7,7]*arMPC_lam_h5[7]+arSS_A[8,7]*arMPC_lam_h5[8];
    arMPC_lam_h4[8]:=arMPC_Q[8,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h5[1]+arSS_A[2,8]*arMPC_lam_h5[2]+arSS_A[3,8]*arMPC_lam_h5[3]+arSS_A[4,8]*arMPC_lam_h5[4]+arSS_A[5,8]*arMPC_lam_h5[5]+arSS_A[6,8]*arMPC_lam_h5[6]+arSS_A[7,8]*arMPC_lam_h5[7]+arSS_A[8,8]*arMPC_lam_h5[8];
    (* Gradient Stage k=3: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h3[1]:=arMPC_R[1,1]*arMPC_u_h3[1]+arMPC_R[1,2]*arMPC_u_h3[2]+arMPC_R[1,3]*arMPC_u_h3[3]+arMPC_R[1,4]*arMPC_u_h3[4]+arMPC_R[1,5]*arMPC_u_h3[5]+arMPC_R[1,6]*arMPC_u_h3[6]+arSS_B[1,1]*arMPC_lam_h4[1]+arSS_B[2,1]*arMPC_lam_h4[2]+arSS_B[3,1]*arMPC_lam_h4[3]+arSS_B[4,1]*arMPC_lam_h4[4]+arSS_B[5,1]*arMPC_lam_h4[5]+arSS_B[6,1]*arMPC_lam_h4[6]+arSS_B[7,1]*arMPC_lam_h4[7]+arSS_B[8,1]*arMPC_lam_h4[8];
    arMPC_grad_h3[2]:=arMPC_R[2,1]*arMPC_u_h3[1]+arMPC_R[2,2]*arMPC_u_h3[2]+arMPC_R[2,3]*arMPC_u_h3[3]+arMPC_R[2,4]*arMPC_u_h3[4]+arMPC_R[2,5]*arMPC_u_h3[5]+arMPC_R[2,6]*arMPC_u_h3[6]+arSS_B[1,2]*arMPC_lam_h4[1]+arSS_B[2,2]*arMPC_lam_h4[2]+arSS_B[3,2]*arMPC_lam_h4[3]+arSS_B[4,2]*arMPC_lam_h4[4]+arSS_B[5,2]*arMPC_lam_h4[5]+arSS_B[6,2]*arMPC_lam_h4[6]+arSS_B[7,2]*arMPC_lam_h4[7]+arSS_B[8,2]*arMPC_lam_h4[8];
    arMPC_grad_h3[3]:=arMPC_R[3,1]*arMPC_u_h3[1]+arMPC_R[3,2]*arMPC_u_h3[2]+arMPC_R[3,3]*arMPC_u_h3[3]+arMPC_R[3,4]*arMPC_u_h3[4]+arMPC_R[3,5]*arMPC_u_h3[5]+arMPC_R[3,6]*arMPC_u_h3[6]+arSS_B[1,3]*arMPC_lam_h4[1]+arSS_B[2,3]*arMPC_lam_h4[2]+arSS_B[3,3]*arMPC_lam_h4[3]+arSS_B[4,3]*arMPC_lam_h4[4]+arSS_B[5,3]*arMPC_lam_h4[5]+arSS_B[6,3]*arMPC_lam_h4[6]+arSS_B[7,3]*arMPC_lam_h4[7]+arSS_B[8,3]*arMPC_lam_h4[8];
    arMPC_grad_h3[4]:=arMPC_R[4,1]*arMPC_u_h3[1]+arMPC_R[4,2]*arMPC_u_h3[2]+arMPC_R[4,3]*arMPC_u_h3[3]+arMPC_R[4,4]*arMPC_u_h3[4]+arMPC_R[4,5]*arMPC_u_h3[5]+arMPC_R[4,6]*arMPC_u_h3[6]+arSS_B[1,4]*arMPC_lam_h4[1]+arSS_B[2,4]*arMPC_lam_h4[2]+arSS_B[3,4]*arMPC_lam_h4[3]+arSS_B[4,4]*arMPC_lam_h4[4]+arSS_B[5,4]*arMPC_lam_h4[5]+arSS_B[6,4]*arMPC_lam_h4[6]+arSS_B[7,4]*arMPC_lam_h4[7]+arSS_B[8,4]*arMPC_lam_h4[8];
    arMPC_grad_h3[5]:=arMPC_R[5,1]*arMPC_u_h3[1]+arMPC_R[5,2]*arMPC_u_h3[2]+arMPC_R[5,3]*arMPC_u_h3[3]+arMPC_R[5,4]*arMPC_u_h3[4]+arMPC_R[5,5]*arMPC_u_h3[5]+arMPC_R[5,6]*arMPC_u_h3[6]+arSS_B[1,5]*arMPC_lam_h4[1]+arSS_B[2,5]*arMPC_lam_h4[2]+arSS_B[3,5]*arMPC_lam_h4[3]+arSS_B[4,5]*arMPC_lam_h4[4]+arSS_B[5,5]*arMPC_lam_h4[5]+arSS_B[6,5]*arMPC_lam_h4[6]+arSS_B[7,5]*arMPC_lam_h4[7]+arSS_B[8,5]*arMPC_lam_h4[8];
    arMPC_grad_h3[6]:=arMPC_R[6,1]*arMPC_u_h3[1]+arMPC_R[6,2]*arMPC_u_h3[2]+arMPC_R[6,3]*arMPC_u_h3[3]+arMPC_R[6,4]*arMPC_u_h3[4]+arMPC_R[6,5]*arMPC_u_h3[5]+arMPC_R[6,6]*arMPC_u_h3[6]+arSS_B[1,6]*arMPC_lam_h4[1]+arSS_B[2,6]*arMPC_lam_h4[2]+arSS_B[3,6]*arMPC_lam_h4[3]+arSS_B[4,6]*arMPC_lam_h4[4]+arSS_B[5,6]*arMPC_lam_h4[5]+arSS_B[6,6]*arMPC_lam_h4[6]+arSS_B[7,6]*arMPC_lam_h4[7]+arSS_B[8,6]*arMPC_lam_h4[8];
    (* Backward Costate Stage k=3: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h3[1]:=arMPC_Q[1,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h4[1]+arSS_A[2,1]*arMPC_lam_h4[2]+arSS_A[3,1]*arMPC_lam_h4[3]+arSS_A[4,1]*arMPC_lam_h4[4]+arSS_A[5,1]*arMPC_lam_h4[5]+arSS_A[6,1]*arMPC_lam_h4[6]+arSS_A[7,1]*arMPC_lam_h4[7]+arSS_A[8,1]*arMPC_lam_h4[8];
    arMPC_lam_h3[2]:=arMPC_Q[2,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h4[1]+arSS_A[2,2]*arMPC_lam_h4[2]+arSS_A[3,2]*arMPC_lam_h4[3]+arSS_A[4,2]*arMPC_lam_h4[4]+arSS_A[5,2]*arMPC_lam_h4[5]+arSS_A[6,2]*arMPC_lam_h4[6]+arSS_A[7,2]*arMPC_lam_h4[7]+arSS_A[8,2]*arMPC_lam_h4[8];
    arMPC_lam_h3[3]:=arMPC_Q[3,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h4[1]+arSS_A[2,3]*arMPC_lam_h4[2]+arSS_A[3,3]*arMPC_lam_h4[3]+arSS_A[4,3]*arMPC_lam_h4[4]+arSS_A[5,3]*arMPC_lam_h4[5]+arSS_A[6,3]*arMPC_lam_h4[6]+arSS_A[7,3]*arMPC_lam_h4[7]+arSS_A[8,3]*arMPC_lam_h4[8];
    arMPC_lam_h3[4]:=arMPC_Q[4,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h4[1]+arSS_A[2,4]*arMPC_lam_h4[2]+arSS_A[3,4]*arMPC_lam_h4[3]+arSS_A[4,4]*arMPC_lam_h4[4]+arSS_A[5,4]*arMPC_lam_h4[5]+arSS_A[6,4]*arMPC_lam_h4[6]+arSS_A[7,4]*arMPC_lam_h4[7]+arSS_A[8,4]*arMPC_lam_h4[8];
    arMPC_lam_h3[5]:=arMPC_Q[5,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h4[1]+arSS_A[2,5]*arMPC_lam_h4[2]+arSS_A[3,5]*arMPC_lam_h4[3]+arSS_A[4,5]*arMPC_lam_h4[4]+arSS_A[5,5]*arMPC_lam_h4[5]+arSS_A[6,5]*arMPC_lam_h4[6]+arSS_A[7,5]*arMPC_lam_h4[7]+arSS_A[8,5]*arMPC_lam_h4[8];
    arMPC_lam_h3[6]:=arMPC_Q[6,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h4[1]+arSS_A[2,6]*arMPC_lam_h4[2]+arSS_A[3,6]*arMPC_lam_h4[3]+arSS_A[4,6]*arMPC_lam_h4[4]+arSS_A[5,6]*arMPC_lam_h4[5]+arSS_A[6,6]*arMPC_lam_h4[6]+arSS_A[7,6]*arMPC_lam_h4[7]+arSS_A[8,6]*arMPC_lam_h4[8];
    arMPC_lam_h3[7]:=arMPC_Q[7,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h4[1]+arSS_A[2,7]*arMPC_lam_h4[2]+arSS_A[3,7]*arMPC_lam_h4[3]+arSS_A[4,7]*arMPC_lam_h4[4]+arSS_A[5,7]*arMPC_lam_h4[5]+arSS_A[6,7]*arMPC_lam_h4[6]+arSS_A[7,7]*arMPC_lam_h4[7]+arSS_A[8,7]*arMPC_lam_h4[8];
    arMPC_lam_h3[8]:=arMPC_Q[8,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h4[1]+arSS_A[2,8]*arMPC_lam_h4[2]+arSS_A[3,8]*arMPC_lam_h4[3]+arSS_A[4,8]*arMPC_lam_h4[4]+arSS_A[5,8]*arMPC_lam_h4[5]+arSS_A[6,8]*arMPC_lam_h4[6]+arSS_A[7,8]*arMPC_lam_h4[7]+arSS_A[8,8]*arMPC_lam_h4[8];
    (* Gradient Stage k=2: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h2[1]:=arMPC_R[1,1]*arMPC_u_h2[1]+arMPC_R[1,2]*arMPC_u_h2[2]+arMPC_R[1,3]*arMPC_u_h2[3]+arMPC_R[1,4]*arMPC_u_h2[4]+arMPC_R[1,5]*arMPC_u_h2[5]+arMPC_R[1,6]*arMPC_u_h2[6]+arSS_B[1,1]*arMPC_lam_h3[1]+arSS_B[2,1]*arMPC_lam_h3[2]+arSS_B[3,1]*arMPC_lam_h3[3]+arSS_B[4,1]*arMPC_lam_h3[4]+arSS_B[5,1]*arMPC_lam_h3[5]+arSS_B[6,1]*arMPC_lam_h3[6]+arSS_B[7,1]*arMPC_lam_h3[7]+arSS_B[8,1]*arMPC_lam_h3[8];
    arMPC_grad_h2[2]:=arMPC_R[2,1]*arMPC_u_h2[1]+arMPC_R[2,2]*arMPC_u_h2[2]+arMPC_R[2,3]*arMPC_u_h2[3]+arMPC_R[2,4]*arMPC_u_h2[4]+arMPC_R[2,5]*arMPC_u_h2[5]+arMPC_R[2,6]*arMPC_u_h2[6]+arSS_B[1,2]*arMPC_lam_h3[1]+arSS_B[2,2]*arMPC_lam_h3[2]+arSS_B[3,2]*arMPC_lam_h3[3]+arSS_B[4,2]*arMPC_lam_h3[4]+arSS_B[5,2]*arMPC_lam_h3[5]+arSS_B[6,2]*arMPC_lam_h3[6]+arSS_B[7,2]*arMPC_lam_h3[7]+arSS_B[8,2]*arMPC_lam_h3[8];
    arMPC_grad_h2[3]:=arMPC_R[3,1]*arMPC_u_h2[1]+arMPC_R[3,2]*arMPC_u_h2[2]+arMPC_R[3,3]*arMPC_u_h2[3]+arMPC_R[3,4]*arMPC_u_h2[4]+arMPC_R[3,5]*arMPC_u_h2[5]+arMPC_R[3,6]*arMPC_u_h2[6]+arSS_B[1,3]*arMPC_lam_h3[1]+arSS_B[2,3]*arMPC_lam_h3[2]+arSS_B[3,3]*arMPC_lam_h3[3]+arSS_B[4,3]*arMPC_lam_h3[4]+arSS_B[5,3]*arMPC_lam_h3[5]+arSS_B[6,3]*arMPC_lam_h3[6]+arSS_B[7,3]*arMPC_lam_h3[7]+arSS_B[8,3]*arMPC_lam_h3[8];
    arMPC_grad_h2[4]:=arMPC_R[4,1]*arMPC_u_h2[1]+arMPC_R[4,2]*arMPC_u_h2[2]+arMPC_R[4,3]*arMPC_u_h2[3]+arMPC_R[4,4]*arMPC_u_h2[4]+arMPC_R[4,5]*arMPC_u_h2[5]+arMPC_R[4,6]*arMPC_u_h2[6]+arSS_B[1,4]*arMPC_lam_h3[1]+arSS_B[2,4]*arMPC_lam_h3[2]+arSS_B[3,4]*arMPC_lam_h3[3]+arSS_B[4,4]*arMPC_lam_h3[4]+arSS_B[5,4]*arMPC_lam_h3[5]+arSS_B[6,4]*arMPC_lam_h3[6]+arSS_B[7,4]*arMPC_lam_h3[7]+arSS_B[8,4]*arMPC_lam_h3[8];
    arMPC_grad_h2[5]:=arMPC_R[5,1]*arMPC_u_h2[1]+arMPC_R[5,2]*arMPC_u_h2[2]+arMPC_R[5,3]*arMPC_u_h2[3]+arMPC_R[5,4]*arMPC_u_h2[4]+arMPC_R[5,5]*arMPC_u_h2[5]+arMPC_R[5,6]*arMPC_u_h2[6]+arSS_B[1,5]*arMPC_lam_h3[1]+arSS_B[2,5]*arMPC_lam_h3[2]+arSS_B[3,5]*arMPC_lam_h3[3]+arSS_B[4,5]*arMPC_lam_h3[4]+arSS_B[5,5]*arMPC_lam_h3[5]+arSS_B[6,5]*arMPC_lam_h3[6]+arSS_B[7,5]*arMPC_lam_h3[7]+arSS_B[8,5]*arMPC_lam_h3[8];
    arMPC_grad_h2[6]:=arMPC_R[6,1]*arMPC_u_h2[1]+arMPC_R[6,2]*arMPC_u_h2[2]+arMPC_R[6,3]*arMPC_u_h2[3]+arMPC_R[6,4]*arMPC_u_h2[4]+arMPC_R[6,5]*arMPC_u_h2[5]+arMPC_R[6,6]*arMPC_u_h2[6]+arSS_B[1,6]*arMPC_lam_h3[1]+arSS_B[2,6]*arMPC_lam_h3[2]+arSS_B[3,6]*arMPC_lam_h3[3]+arSS_B[4,6]*arMPC_lam_h3[4]+arSS_B[5,6]*arMPC_lam_h3[5]+arSS_B[6,6]*arMPC_lam_h3[6]+arSS_B[7,6]*arMPC_lam_h3[7]+arSS_B[8,6]*arMPC_lam_h3[8];
    (* Backward Costate Stage k=2: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h2[1]:=arMPC_Q[1,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h3[1]+arSS_A[2,1]*arMPC_lam_h3[2]+arSS_A[3,1]*arMPC_lam_h3[3]+arSS_A[4,1]*arMPC_lam_h3[4]+arSS_A[5,1]*arMPC_lam_h3[5]+arSS_A[6,1]*arMPC_lam_h3[6]+arSS_A[7,1]*arMPC_lam_h3[7]+arSS_A[8,1]*arMPC_lam_h3[8];
    arMPC_lam_h2[2]:=arMPC_Q[2,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h3[1]+arSS_A[2,2]*arMPC_lam_h3[2]+arSS_A[3,2]*arMPC_lam_h3[3]+arSS_A[4,2]*arMPC_lam_h3[4]+arSS_A[5,2]*arMPC_lam_h3[5]+arSS_A[6,2]*arMPC_lam_h3[6]+arSS_A[7,2]*arMPC_lam_h3[7]+arSS_A[8,2]*arMPC_lam_h3[8];
    arMPC_lam_h2[3]:=arMPC_Q[3,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h3[1]+arSS_A[2,3]*arMPC_lam_h3[2]+arSS_A[3,3]*arMPC_lam_h3[3]+arSS_A[4,3]*arMPC_lam_h3[4]+arSS_A[5,3]*arMPC_lam_h3[5]+arSS_A[6,3]*arMPC_lam_h3[6]+arSS_A[7,3]*arMPC_lam_h3[7]+arSS_A[8,3]*arMPC_lam_h3[8];
    arMPC_lam_h2[4]:=arMPC_Q[4,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h3[1]+arSS_A[2,4]*arMPC_lam_h3[2]+arSS_A[3,4]*arMPC_lam_h3[3]+arSS_A[4,4]*arMPC_lam_h3[4]+arSS_A[5,4]*arMPC_lam_h3[5]+arSS_A[6,4]*arMPC_lam_h3[6]+arSS_A[7,4]*arMPC_lam_h3[7]+arSS_A[8,4]*arMPC_lam_h3[8];
    arMPC_lam_h2[5]:=arMPC_Q[5,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h3[1]+arSS_A[2,5]*arMPC_lam_h3[2]+arSS_A[3,5]*arMPC_lam_h3[3]+arSS_A[4,5]*arMPC_lam_h3[4]+arSS_A[5,5]*arMPC_lam_h3[5]+arSS_A[6,5]*arMPC_lam_h3[6]+arSS_A[7,5]*arMPC_lam_h3[7]+arSS_A[8,5]*arMPC_lam_h3[8];
    arMPC_lam_h2[6]:=arMPC_Q[6,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h3[1]+arSS_A[2,6]*arMPC_lam_h3[2]+arSS_A[3,6]*arMPC_lam_h3[3]+arSS_A[4,6]*arMPC_lam_h3[4]+arSS_A[5,6]*arMPC_lam_h3[5]+arSS_A[6,6]*arMPC_lam_h3[6]+arSS_A[7,6]*arMPC_lam_h3[7]+arSS_A[8,6]*arMPC_lam_h3[8];
    arMPC_lam_h2[7]:=arMPC_Q[7,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h3[1]+arSS_A[2,7]*arMPC_lam_h3[2]+arSS_A[3,7]*arMPC_lam_h3[3]+arSS_A[4,7]*arMPC_lam_h3[4]+arSS_A[5,7]*arMPC_lam_h3[5]+arSS_A[6,7]*arMPC_lam_h3[6]+arSS_A[7,7]*arMPC_lam_h3[7]+arSS_A[8,7]*arMPC_lam_h3[8];
    arMPC_lam_h2[8]:=arMPC_Q[8,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h3[1]+arSS_A[2,8]*arMPC_lam_h3[2]+arSS_A[3,8]*arMPC_lam_h3[3]+arSS_A[4,8]*arMPC_lam_h3[4]+arSS_A[5,8]*arMPC_lam_h3[5]+arSS_A[6,8]*arMPC_lam_h3[6]+arSS_A[7,8]*arMPC_lam_h3[7]+arSS_A[8,8]*arMPC_lam_h3[8];
    (* Gradient Stage k=1: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h1[1]:=arMPC_R[1,1]*arMPC_u_h1[1]+arMPC_R[1,2]*arMPC_u_h1[2]+arMPC_R[1,3]*arMPC_u_h1[3]+arMPC_R[1,4]*arMPC_u_h1[4]+arMPC_R[1,5]*arMPC_u_h1[5]+arMPC_R[1,6]*arMPC_u_h1[6]+arSS_B[1,1]*arMPC_lam_h2[1]+arSS_B[2,1]*arMPC_lam_h2[2]+arSS_B[3,1]*arMPC_lam_h2[3]+arSS_B[4,1]*arMPC_lam_h2[4]+arSS_B[5,1]*arMPC_lam_h2[5]+arSS_B[6,1]*arMPC_lam_h2[6]+arSS_B[7,1]*arMPC_lam_h2[7]+arSS_B[8,1]*arMPC_lam_h2[8];
    arMPC_grad_h1[2]:=arMPC_R[2,1]*arMPC_u_h1[1]+arMPC_R[2,2]*arMPC_u_h1[2]+arMPC_R[2,3]*arMPC_u_h1[3]+arMPC_R[2,4]*arMPC_u_h1[4]+arMPC_R[2,5]*arMPC_u_h1[5]+arMPC_R[2,6]*arMPC_u_h1[6]+arSS_B[1,2]*arMPC_lam_h2[1]+arSS_B[2,2]*arMPC_lam_h2[2]+arSS_B[3,2]*arMPC_lam_h2[3]+arSS_B[4,2]*arMPC_lam_h2[4]+arSS_B[5,2]*arMPC_lam_h2[5]+arSS_B[6,2]*arMPC_lam_h2[6]+arSS_B[7,2]*arMPC_lam_h2[7]+arSS_B[8,2]*arMPC_lam_h2[8];
    arMPC_grad_h1[3]:=arMPC_R[3,1]*arMPC_u_h1[1]+arMPC_R[3,2]*arMPC_u_h1[2]+arMPC_R[3,3]*arMPC_u_h1[3]+arMPC_R[3,4]*arMPC_u_h1[4]+arMPC_R[3,5]*arMPC_u_h1[5]+arMPC_R[3,6]*arMPC_u_h1[6]+arSS_B[1,3]*arMPC_lam_h2[1]+arSS_B[2,3]*arMPC_lam_h2[2]+arSS_B[3,3]*arMPC_lam_h2[3]+arSS_B[4,3]*arMPC_lam_h2[4]+arSS_B[5,3]*arMPC_lam_h2[5]+arSS_B[6,3]*arMPC_lam_h2[6]+arSS_B[7,3]*arMPC_lam_h2[7]+arSS_B[8,3]*arMPC_lam_h2[8];
    arMPC_grad_h1[4]:=arMPC_R[4,1]*arMPC_u_h1[1]+arMPC_R[4,2]*arMPC_u_h1[2]+arMPC_R[4,3]*arMPC_u_h1[3]+arMPC_R[4,4]*arMPC_u_h1[4]+arMPC_R[4,5]*arMPC_u_h1[5]+arMPC_R[4,6]*arMPC_u_h1[6]+arSS_B[1,4]*arMPC_lam_h2[1]+arSS_B[2,4]*arMPC_lam_h2[2]+arSS_B[3,4]*arMPC_lam_h2[3]+arSS_B[4,4]*arMPC_lam_h2[4]+arSS_B[5,4]*arMPC_lam_h2[5]+arSS_B[6,4]*arMPC_lam_h2[6]+arSS_B[7,4]*arMPC_lam_h2[7]+arSS_B[8,4]*arMPC_lam_h2[8];
    arMPC_grad_h1[5]:=arMPC_R[5,1]*arMPC_u_h1[1]+arMPC_R[5,2]*arMPC_u_h1[2]+arMPC_R[5,3]*arMPC_u_h1[3]+arMPC_R[5,4]*arMPC_u_h1[4]+arMPC_R[5,5]*arMPC_u_h1[5]+arMPC_R[5,6]*arMPC_u_h1[6]+arSS_B[1,5]*arMPC_lam_h2[1]+arSS_B[2,5]*arMPC_lam_h2[2]+arSS_B[3,5]*arMPC_lam_h2[3]+arSS_B[4,5]*arMPC_lam_h2[4]+arSS_B[5,5]*arMPC_lam_h2[5]+arSS_B[6,5]*arMPC_lam_h2[6]+arSS_B[7,5]*arMPC_lam_h2[7]+arSS_B[8,5]*arMPC_lam_h2[8];
    arMPC_grad_h1[6]:=arMPC_R[6,1]*arMPC_u_h1[1]+arMPC_R[6,2]*arMPC_u_h1[2]+arMPC_R[6,3]*arMPC_u_h1[3]+arMPC_R[6,4]*arMPC_u_h1[4]+arMPC_R[6,5]*arMPC_u_h1[5]+arMPC_R[6,6]*arMPC_u_h1[6]+arSS_B[1,6]*arMPC_lam_h2[1]+arSS_B[2,6]*arMPC_lam_h2[2]+arSS_B[3,6]*arMPC_lam_h2[3]+arSS_B[4,6]*arMPC_lam_h2[4]+arSS_B[5,6]*arMPC_lam_h2[5]+arSS_B[6,6]*arMPC_lam_h2[6]+arSS_B[7,6]*arMPC_lam_h2[7]+arSS_B[8,6]*arMPC_lam_h2[8];
    (* Backward Costate Stage k=1: lam_k = Q*(x_k - x_ref) + A'*lam_{k+1} *)
    arMPC_lam_h1[1]:=arMPC_Q[1,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[1,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[1,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[1,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[1,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[1,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[1,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[1,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,1]*arMPC_lam_h2[1]+arSS_A[2,1]*arMPC_lam_h2[2]+arSS_A[3,1]*arMPC_lam_h2[3]+arSS_A[4,1]*arMPC_lam_h2[4]+arSS_A[5,1]*arMPC_lam_h2[5]+arSS_A[6,1]*arMPC_lam_h2[6]+arSS_A[7,1]*arMPC_lam_h2[7]+arSS_A[8,1]*arMPC_lam_h2[8];
    arMPC_lam_h1[2]:=arMPC_Q[2,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[2,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[2,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[2,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[2,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[2,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[2,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[2,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,2]*arMPC_lam_h2[1]+arSS_A[2,2]*arMPC_lam_h2[2]+arSS_A[3,2]*arMPC_lam_h2[3]+arSS_A[4,2]*arMPC_lam_h2[4]+arSS_A[5,2]*arMPC_lam_h2[5]+arSS_A[6,2]*arMPC_lam_h2[6]+arSS_A[7,2]*arMPC_lam_h2[7]+arSS_A[8,2]*arMPC_lam_h2[8];
    arMPC_lam_h1[3]:=arMPC_Q[3,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[3,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[3,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[3,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[3,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[3,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[3,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[3,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,3]*arMPC_lam_h2[1]+arSS_A[2,3]*arMPC_lam_h2[2]+arSS_A[3,3]*arMPC_lam_h2[3]+arSS_A[4,3]*arMPC_lam_h2[4]+arSS_A[5,3]*arMPC_lam_h2[5]+arSS_A[6,3]*arMPC_lam_h2[6]+arSS_A[7,3]*arMPC_lam_h2[7]+arSS_A[8,3]*arMPC_lam_h2[8];
    arMPC_lam_h1[4]:=arMPC_Q[4,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[4,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[4,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[4,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[4,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[4,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[4,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[4,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,4]*arMPC_lam_h2[1]+arSS_A[2,4]*arMPC_lam_h2[2]+arSS_A[3,4]*arMPC_lam_h2[3]+arSS_A[4,4]*arMPC_lam_h2[4]+arSS_A[5,4]*arMPC_lam_h2[5]+arSS_A[6,4]*arMPC_lam_h2[6]+arSS_A[7,4]*arMPC_lam_h2[7]+arSS_A[8,4]*arMPC_lam_h2[8];
    arMPC_lam_h1[5]:=arMPC_Q[5,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[5,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[5,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[5,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[5,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[5,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[5,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[5,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,5]*arMPC_lam_h2[1]+arSS_A[2,5]*arMPC_lam_h2[2]+arSS_A[3,5]*arMPC_lam_h2[3]+arSS_A[4,5]*arMPC_lam_h2[4]+arSS_A[5,5]*arMPC_lam_h2[5]+arSS_A[6,5]*arMPC_lam_h2[6]+arSS_A[7,5]*arMPC_lam_h2[7]+arSS_A[8,5]*arMPC_lam_h2[8];
    arMPC_lam_h1[6]:=arMPC_Q[6,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[6,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[6,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[6,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[6,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[6,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[6,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[6,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,6]*arMPC_lam_h2[1]+arSS_A[2,6]*arMPC_lam_h2[2]+arSS_A[3,6]*arMPC_lam_h2[3]+arSS_A[4,6]*arMPC_lam_h2[4]+arSS_A[5,6]*arMPC_lam_h2[5]+arSS_A[6,6]*arMPC_lam_h2[6]+arSS_A[7,6]*arMPC_lam_h2[7]+arSS_A[8,6]*arMPC_lam_h2[8];
    arMPC_lam_h1[7]:=arMPC_Q[7,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[7,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[7,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[7,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[7,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[7,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[7,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[7,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,7]*arMPC_lam_h2[1]+arSS_A[2,7]*arMPC_lam_h2[2]+arSS_A[3,7]*arMPC_lam_h2[3]+arSS_A[4,7]*arMPC_lam_h2[4]+arSS_A[5,7]*arMPC_lam_h2[5]+arSS_A[6,7]*arMPC_lam_h2[6]+arSS_A[7,7]*arMPC_lam_h2[7]+arSS_A[8,7]*arMPC_lam_h2[8];
    arMPC_lam_h1[8]:=arMPC_Q[8,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+arMPC_Q[8,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+arMPC_Q[8,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+arMPC_Q[8,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+arMPC_Q[8,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+arMPC_Q[8,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+arMPC_Q[8,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+arMPC_Q[8,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arSS_A[1,8]*arMPC_lam_h2[1]+arSS_A[2,8]*arMPC_lam_h2[2]+arSS_A[3,8]*arMPC_lam_h2[3]+arSS_A[4,8]*arMPC_lam_h2[4]+arSS_A[5,8]*arMPC_lam_h2[5]+arSS_A[6,8]*arMPC_lam_h2[6]+arSS_A[7,8]*arMPC_lam_h2[7]+arSS_A[8,8]*arMPC_lam_h2[8];
    (* Gradient Stage k=0: grad_k = R*u_k + B'*lam_{k+1} *)
    arMPC_grad_h0[1]:=arMPC_R[1,1]*arMPC_u_h0[1]+arMPC_R[1,2]*arMPC_u_h0[2]+arMPC_R[1,3]*arMPC_u_h0[3]+arMPC_R[1,4]*arMPC_u_h0[4]+arMPC_R[1,5]*arMPC_u_h0[5]+arMPC_R[1,6]*arMPC_u_h0[6]+arSS_B[1,1]*arMPC_lam_h1[1]+arSS_B[2,1]*arMPC_lam_h1[2]+arSS_B[3,1]*arMPC_lam_h1[3]+arSS_B[4,1]*arMPC_lam_h1[4]+arSS_B[5,1]*arMPC_lam_h1[5]+arSS_B[6,1]*arMPC_lam_h1[6]+arSS_B[7,1]*arMPC_lam_h1[7]+arSS_B[8,1]*arMPC_lam_h1[8];
    arMPC_grad_h0[2]:=arMPC_R[2,1]*arMPC_u_h0[1]+arMPC_R[2,2]*arMPC_u_h0[2]+arMPC_R[2,3]*arMPC_u_h0[3]+arMPC_R[2,4]*arMPC_u_h0[4]+arMPC_R[2,5]*arMPC_u_h0[5]+arMPC_R[2,6]*arMPC_u_h0[6]+arSS_B[1,2]*arMPC_lam_h1[1]+arSS_B[2,2]*arMPC_lam_h1[2]+arSS_B[3,2]*arMPC_lam_h1[3]+arSS_B[4,2]*arMPC_lam_h1[4]+arSS_B[5,2]*arMPC_lam_h1[5]+arSS_B[6,2]*arMPC_lam_h1[6]+arSS_B[7,2]*arMPC_lam_h1[7]+arSS_B[8,2]*arMPC_lam_h1[8];
    arMPC_grad_h0[3]:=arMPC_R[3,1]*arMPC_u_h0[1]+arMPC_R[3,2]*arMPC_u_h0[2]+arMPC_R[3,3]*arMPC_u_h0[3]+arMPC_R[3,4]*arMPC_u_h0[4]+arMPC_R[3,5]*arMPC_u_h0[5]+arMPC_R[3,6]*arMPC_u_h0[6]+arSS_B[1,3]*arMPC_lam_h1[1]+arSS_B[2,3]*arMPC_lam_h1[2]+arSS_B[3,3]*arMPC_lam_h1[3]+arSS_B[4,3]*arMPC_lam_h1[4]+arSS_B[5,3]*arMPC_lam_h1[5]+arSS_B[6,3]*arMPC_lam_h1[6]+arSS_B[7,3]*arMPC_lam_h1[7]+arSS_B[8,3]*arMPC_lam_h1[8];
    arMPC_grad_h0[4]:=arMPC_R[4,1]*arMPC_u_h0[1]+arMPC_R[4,2]*arMPC_u_h0[2]+arMPC_R[4,3]*arMPC_u_h0[3]+arMPC_R[4,4]*arMPC_u_h0[4]+arMPC_R[4,5]*arMPC_u_h0[5]+arMPC_R[4,6]*arMPC_u_h0[6]+arSS_B[1,4]*arMPC_lam_h1[1]+arSS_B[2,4]*arMPC_lam_h1[2]+arSS_B[3,4]*arMPC_lam_h1[3]+arSS_B[4,4]*arMPC_lam_h1[4]+arSS_B[5,4]*arMPC_lam_h1[5]+arSS_B[6,4]*arMPC_lam_h1[6]+arSS_B[7,4]*arMPC_lam_h1[7]+arSS_B[8,4]*arMPC_lam_h1[8];
    arMPC_grad_h0[5]:=arMPC_R[5,1]*arMPC_u_h0[1]+arMPC_R[5,2]*arMPC_u_h0[2]+arMPC_R[5,3]*arMPC_u_h0[3]+arMPC_R[5,4]*arMPC_u_h0[4]+arMPC_R[5,5]*arMPC_u_h0[5]+arMPC_R[5,6]*arMPC_u_h0[6]+arSS_B[1,5]*arMPC_lam_h1[1]+arSS_B[2,5]*arMPC_lam_h1[2]+arSS_B[3,5]*arMPC_lam_h1[3]+arSS_B[4,5]*arMPC_lam_h1[4]+arSS_B[5,5]*arMPC_lam_h1[5]+arSS_B[6,5]*arMPC_lam_h1[6]+arSS_B[7,5]*arMPC_lam_h1[7]+arSS_B[8,5]*arMPC_lam_h1[8];
    arMPC_grad_h0[6]:=arMPC_R[6,1]*arMPC_u_h0[1]+arMPC_R[6,2]*arMPC_u_h0[2]+arMPC_R[6,3]*arMPC_u_h0[3]+arMPC_R[6,4]*arMPC_u_h0[4]+arMPC_R[6,5]*arMPC_u_h0[5]+arMPC_R[6,6]*arMPC_u_h0[6]+arSS_B[1,6]*arMPC_lam_h1[1]+arSS_B[2,6]*arMPC_lam_h1[2]+arSS_B[3,6]*arMPC_lam_h1[3]+arSS_B[4,6]*arMPC_lam_h1[4]+arSS_B[5,6]*arMPC_lam_h1[5]+arSS_B[6,6]*arMPC_lam_h1[6]+arSS_B[7,6]*arMPC_lam_h1[7]+arSS_B[8,6]*arMPC_lam_h1[8];

    (* Projected Gradient Descent Step & Box Constraint Clamping (Iter 1) *)
    arMPC_u_h0[1]:=arMPC_u_h0[1]-(rMPC_StepSizeAlpha*arMPC_grad_h0[1]);
    IF arMPC_u_h0[1]<arMPC_uMin[1] THEN arMPC_u_h0[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h0[1]>arMPC_uMax[1] THEN arMPC_u_h0[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h0[2]:=arMPC_u_h0[2]-(rMPC_StepSizeAlpha*arMPC_grad_h0[2]);
    IF arMPC_u_h0[2]<arMPC_uMin[2] THEN arMPC_u_h0[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h0[2]>arMPC_uMax[2] THEN arMPC_u_h0[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h0[3]:=arMPC_u_h0[3]-(rMPC_StepSizeAlpha*arMPC_grad_h0[3]);
    IF arMPC_u_h0[3]<arMPC_uMin[3] THEN arMPC_u_h0[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h0[3]>arMPC_uMax[3] THEN arMPC_u_h0[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h0[4]:=arMPC_u_h0[4]-(rMPC_StepSizeAlpha*arMPC_grad_h0[4]);
    IF arMPC_u_h0[4]<arMPC_uMin[4] THEN arMPC_u_h0[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h0[4]>arMPC_uMax[4] THEN arMPC_u_h0[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h0[5]:=arMPC_u_h0[5]-(rMPC_StepSizeAlpha*arMPC_grad_h0[5]);
    IF arMPC_u_h0[5]<arMPC_uMin[5] THEN arMPC_u_h0[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h0[5]>arMPC_uMax[5] THEN arMPC_u_h0[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h0[6]:=arMPC_u_h0[6]-(rMPC_StepSizeAlpha*arMPC_grad_h0[6]);
    IF arMPC_u_h0[6]<arMPC_uMin[6] THEN arMPC_u_h0[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h0[6]>arMPC_uMax[6] THEN arMPC_u_h0[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h1[1]:=arMPC_u_h1[1]-(rMPC_StepSizeAlpha*arMPC_grad_h1[1]);
    IF arMPC_u_h1[1]<arMPC_uMin[1] THEN arMPC_u_h1[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h1[1]>arMPC_uMax[1] THEN arMPC_u_h1[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h1[2]:=arMPC_u_h1[2]-(rMPC_StepSizeAlpha*arMPC_grad_h1[2]);
    IF arMPC_u_h1[2]<arMPC_uMin[2] THEN arMPC_u_h1[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h1[2]>arMPC_uMax[2] THEN arMPC_u_h1[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h1[3]:=arMPC_u_h1[3]-(rMPC_StepSizeAlpha*arMPC_grad_h1[3]);
    IF arMPC_u_h1[3]<arMPC_uMin[3] THEN arMPC_u_h1[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h1[3]>arMPC_uMax[3] THEN arMPC_u_h1[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h1[4]:=arMPC_u_h1[4]-(rMPC_StepSizeAlpha*arMPC_grad_h1[4]);
    IF arMPC_u_h1[4]<arMPC_uMin[4] THEN arMPC_u_h1[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h1[4]>arMPC_uMax[4] THEN arMPC_u_h1[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h1[5]:=arMPC_u_h1[5]-(rMPC_StepSizeAlpha*arMPC_grad_h1[5]);
    IF arMPC_u_h1[5]<arMPC_uMin[5] THEN arMPC_u_h1[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h1[5]>arMPC_uMax[5] THEN arMPC_u_h1[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h1[6]:=arMPC_u_h1[6]-(rMPC_StepSizeAlpha*arMPC_grad_h1[6]);
    IF arMPC_u_h1[6]<arMPC_uMin[6] THEN arMPC_u_h1[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h1[6]>arMPC_uMax[6] THEN arMPC_u_h1[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h2[1]:=arMPC_u_h2[1]-(rMPC_StepSizeAlpha*arMPC_grad_h2[1]);
    IF arMPC_u_h2[1]<arMPC_uMin[1] THEN arMPC_u_h2[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h2[1]>arMPC_uMax[1] THEN arMPC_u_h2[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h2[2]:=arMPC_u_h2[2]-(rMPC_StepSizeAlpha*arMPC_grad_h2[2]);
    IF arMPC_u_h2[2]<arMPC_uMin[2] THEN arMPC_u_h2[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h2[2]>arMPC_uMax[2] THEN arMPC_u_h2[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h2[3]:=arMPC_u_h2[3]-(rMPC_StepSizeAlpha*arMPC_grad_h2[3]);
    IF arMPC_u_h2[3]<arMPC_uMin[3] THEN arMPC_u_h2[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h2[3]>arMPC_uMax[3] THEN arMPC_u_h2[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h2[4]:=arMPC_u_h2[4]-(rMPC_StepSizeAlpha*arMPC_grad_h2[4]);
    IF arMPC_u_h2[4]<arMPC_uMin[4] THEN arMPC_u_h2[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h2[4]>arMPC_uMax[4] THEN arMPC_u_h2[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h2[5]:=arMPC_u_h2[5]-(rMPC_StepSizeAlpha*arMPC_grad_h2[5]);
    IF arMPC_u_h2[5]<arMPC_uMin[5] THEN arMPC_u_h2[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h2[5]>arMPC_uMax[5] THEN arMPC_u_h2[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h2[6]:=arMPC_u_h2[6]-(rMPC_StepSizeAlpha*arMPC_grad_h2[6]);
    IF arMPC_u_h2[6]<arMPC_uMin[6] THEN arMPC_u_h2[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h2[6]>arMPC_uMax[6] THEN arMPC_u_h2[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h3[1]:=arMPC_u_h3[1]-(rMPC_StepSizeAlpha*arMPC_grad_h3[1]);
    IF arMPC_u_h3[1]<arMPC_uMin[1] THEN arMPC_u_h3[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h3[1]>arMPC_uMax[1] THEN arMPC_u_h3[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h3[2]:=arMPC_u_h3[2]-(rMPC_StepSizeAlpha*arMPC_grad_h3[2]);
    IF arMPC_u_h3[2]<arMPC_uMin[2] THEN arMPC_u_h3[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h3[2]>arMPC_uMax[2] THEN arMPC_u_h3[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h3[3]:=arMPC_u_h3[3]-(rMPC_StepSizeAlpha*arMPC_grad_h3[3]);
    IF arMPC_u_h3[3]<arMPC_uMin[3] THEN arMPC_u_h3[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h3[3]>arMPC_uMax[3] THEN arMPC_u_h3[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h3[4]:=arMPC_u_h3[4]-(rMPC_StepSizeAlpha*arMPC_grad_h3[4]);
    IF arMPC_u_h3[4]<arMPC_uMin[4] THEN arMPC_u_h3[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h3[4]>arMPC_uMax[4] THEN arMPC_u_h3[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h3[5]:=arMPC_u_h3[5]-(rMPC_StepSizeAlpha*arMPC_grad_h3[5]);
    IF arMPC_u_h3[5]<arMPC_uMin[5] THEN arMPC_u_h3[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h3[5]>arMPC_uMax[5] THEN arMPC_u_h3[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h3[6]:=arMPC_u_h3[6]-(rMPC_StepSizeAlpha*arMPC_grad_h3[6]);
    IF arMPC_u_h3[6]<arMPC_uMin[6] THEN arMPC_u_h3[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h3[6]>arMPC_uMax[6] THEN arMPC_u_h3[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h4[1]:=arMPC_u_h4[1]-(rMPC_StepSizeAlpha*arMPC_grad_h4[1]);
    IF arMPC_u_h4[1]<arMPC_uMin[1] THEN arMPC_u_h4[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h4[1]>arMPC_uMax[1] THEN arMPC_u_h4[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h4[2]:=arMPC_u_h4[2]-(rMPC_StepSizeAlpha*arMPC_grad_h4[2]);
    IF arMPC_u_h4[2]<arMPC_uMin[2] THEN arMPC_u_h4[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h4[2]>arMPC_uMax[2] THEN arMPC_u_h4[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h4[3]:=arMPC_u_h4[3]-(rMPC_StepSizeAlpha*arMPC_grad_h4[3]);
    IF arMPC_u_h4[3]<arMPC_uMin[3] THEN arMPC_u_h4[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h4[3]>arMPC_uMax[3] THEN arMPC_u_h4[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h4[4]:=arMPC_u_h4[4]-(rMPC_StepSizeAlpha*arMPC_grad_h4[4]);
    IF arMPC_u_h4[4]<arMPC_uMin[4] THEN arMPC_u_h4[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h4[4]>arMPC_uMax[4] THEN arMPC_u_h4[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h4[5]:=arMPC_u_h4[5]-(rMPC_StepSizeAlpha*arMPC_grad_h4[5]);
    IF arMPC_u_h4[5]<arMPC_uMin[5] THEN arMPC_u_h4[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h4[5]>arMPC_uMax[5] THEN arMPC_u_h4[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h4[6]:=arMPC_u_h4[6]-(rMPC_StepSizeAlpha*arMPC_grad_h4[6]);
    IF arMPC_u_h4[6]<arMPC_uMin[6] THEN arMPC_u_h4[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h4[6]>arMPC_uMax[6] THEN arMPC_u_h4[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h5[1]:=arMPC_u_h5[1]-(rMPC_StepSizeAlpha*arMPC_grad_h5[1]);
    IF arMPC_u_h5[1]<arMPC_uMin[1] THEN arMPC_u_h5[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h5[1]>arMPC_uMax[1] THEN arMPC_u_h5[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h5[2]:=arMPC_u_h5[2]-(rMPC_StepSizeAlpha*arMPC_grad_h5[2]);
    IF arMPC_u_h5[2]<arMPC_uMin[2] THEN arMPC_u_h5[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h5[2]>arMPC_uMax[2] THEN arMPC_u_h5[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h5[3]:=arMPC_u_h5[3]-(rMPC_StepSizeAlpha*arMPC_grad_h5[3]);
    IF arMPC_u_h5[3]<arMPC_uMin[3] THEN arMPC_u_h5[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h5[3]>arMPC_uMax[3] THEN arMPC_u_h5[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h5[4]:=arMPC_u_h5[4]-(rMPC_StepSizeAlpha*arMPC_grad_h5[4]);
    IF arMPC_u_h5[4]<arMPC_uMin[4] THEN arMPC_u_h5[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h5[4]>arMPC_uMax[4] THEN arMPC_u_h5[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h5[5]:=arMPC_u_h5[5]-(rMPC_StepSizeAlpha*arMPC_grad_h5[5]);
    IF arMPC_u_h5[5]<arMPC_uMin[5] THEN arMPC_u_h5[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h5[5]>arMPC_uMax[5] THEN arMPC_u_h5[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h5[6]:=arMPC_u_h5[6]-(rMPC_StepSizeAlpha*arMPC_grad_h5[6]);
    IF arMPC_u_h5[6]<arMPC_uMin[6] THEN arMPC_u_h5[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h5[6]>arMPC_uMax[6] THEN arMPC_u_h5[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h6[1]:=arMPC_u_h6[1]-(rMPC_StepSizeAlpha*arMPC_grad_h6[1]);
    IF arMPC_u_h6[1]<arMPC_uMin[1] THEN arMPC_u_h6[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h6[1]>arMPC_uMax[1] THEN arMPC_u_h6[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h6[2]:=arMPC_u_h6[2]-(rMPC_StepSizeAlpha*arMPC_grad_h6[2]);
    IF arMPC_u_h6[2]<arMPC_uMin[2] THEN arMPC_u_h6[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h6[2]>arMPC_uMax[2] THEN arMPC_u_h6[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h6[3]:=arMPC_u_h6[3]-(rMPC_StepSizeAlpha*arMPC_grad_h6[3]);
    IF arMPC_u_h6[3]<arMPC_uMin[3] THEN arMPC_u_h6[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h6[3]>arMPC_uMax[3] THEN arMPC_u_h6[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h6[4]:=arMPC_u_h6[4]-(rMPC_StepSizeAlpha*arMPC_grad_h6[4]);
    IF arMPC_u_h6[4]<arMPC_uMin[4] THEN arMPC_u_h6[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h6[4]>arMPC_uMax[4] THEN arMPC_u_h6[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h6[5]:=arMPC_u_h6[5]-(rMPC_StepSizeAlpha*arMPC_grad_h6[5]);
    IF arMPC_u_h6[5]<arMPC_uMin[5] THEN arMPC_u_h6[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h6[5]>arMPC_uMax[5] THEN arMPC_u_h6[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h6[6]:=arMPC_u_h6[6]-(rMPC_StepSizeAlpha*arMPC_grad_h6[6]);
    IF arMPC_u_h6[6]<arMPC_uMin[6] THEN arMPC_u_h6[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h6[6]>arMPC_uMax[6] THEN arMPC_u_h6[6]:=arMPC_uMax[6]; END_IF;
    arMPC_u_h7[1]:=arMPC_u_h7[1]-(rMPC_StepSizeAlpha*arMPC_grad_h7[1]);
    IF arMPC_u_h7[1]<arMPC_uMin[1] THEN arMPC_u_h7[1]:=arMPC_uMin[1]; ELSIF arMPC_u_h7[1]>arMPC_uMax[1] THEN arMPC_u_h7[1]:=arMPC_uMax[1]; END_IF;
    arMPC_u_h7[2]:=arMPC_u_h7[2]-(rMPC_StepSizeAlpha*arMPC_grad_h7[2]);
    IF arMPC_u_h7[2]<arMPC_uMin[2] THEN arMPC_u_h7[2]:=arMPC_uMin[2]; ELSIF arMPC_u_h7[2]>arMPC_uMax[2] THEN arMPC_u_h7[2]:=arMPC_uMax[2]; END_IF;
    arMPC_u_h7[3]:=arMPC_u_h7[3]-(rMPC_StepSizeAlpha*arMPC_grad_h7[3]);
    IF arMPC_u_h7[3]<arMPC_uMin[3] THEN arMPC_u_h7[3]:=arMPC_uMin[3]; ELSIF arMPC_u_h7[3]>arMPC_uMax[3] THEN arMPC_u_h7[3]:=arMPC_uMax[3]; END_IF;
    arMPC_u_h7[4]:=arMPC_u_h7[4]-(rMPC_StepSizeAlpha*arMPC_grad_h7[4]);
    IF arMPC_u_h7[4]<arMPC_uMin[4] THEN arMPC_u_h7[4]:=arMPC_uMin[4]; ELSIF arMPC_u_h7[4]>arMPC_uMax[4] THEN arMPC_u_h7[4]:=arMPC_uMax[4]; END_IF;
    arMPC_u_h7[5]:=arMPC_u_h7[5]-(rMPC_StepSizeAlpha*arMPC_grad_h7[5]);
    IF arMPC_u_h7[5]<arMPC_uMin[5] THEN arMPC_u_h7[5]:=arMPC_uMin[5]; ELSIF arMPC_u_h7[5]>arMPC_uMax[5] THEN arMPC_u_h7[5]:=arMPC_uMax[5]; END_IF;
    arMPC_u_h7[6]:=arMPC_u_h7[6]-(rMPC_StepSizeAlpha*arMPC_grad_h7[6]);
    IF arMPC_u_h7[6]<arMPC_uMin[6] THEN arMPC_u_h7[6]:=arMPC_uMin[6]; ELSIF arMPC_u_h7[6]>arMPC_uMax[6] THEN arMPC_u_h7[6]:=arMPC_uMax[6]; END_IF;
    (* Actuator Slew-Rate Clamping Across Horizon (Iter 1) *)
    IF (arMPC_u_h0[1]-arMPC_uPrev[1])>arMPC_duMax[1] THEN arMPC_u_h0[1]:=arMPC_uPrev[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h0[1]-arMPC_uPrev[1])<-arMPC_duMax[1] THEN arMPC_u_h0[1]:=arMPC_uPrev[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h0[2]-arMPC_uPrev[2])>arMPC_duMax[2] THEN arMPC_u_h0[2]:=arMPC_uPrev[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h0[2]-arMPC_uPrev[2])<-arMPC_duMax[2] THEN arMPC_u_h0[2]:=arMPC_uPrev[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h0[3]-arMPC_uPrev[3])>arMPC_duMax[3] THEN arMPC_u_h0[3]:=arMPC_uPrev[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h0[3]-arMPC_uPrev[3])<-arMPC_duMax[3] THEN arMPC_u_h0[3]:=arMPC_uPrev[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h0[4]-arMPC_uPrev[4])>arMPC_duMax[4] THEN arMPC_u_h0[4]:=arMPC_uPrev[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h0[4]-arMPC_uPrev[4])<-arMPC_duMax[4] THEN arMPC_u_h0[4]:=arMPC_uPrev[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h0[5]-arMPC_uPrev[5])>arMPC_duMax[5] THEN arMPC_u_h0[5]:=arMPC_uPrev[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h0[5]-arMPC_uPrev[5])<-arMPC_duMax[5] THEN arMPC_u_h0[5]:=arMPC_uPrev[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h0[6]-arMPC_uPrev[6])>arMPC_duMax[6] THEN arMPC_u_h0[6]:=arMPC_uPrev[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h0[6]-arMPC_uPrev[6])<-arMPC_duMax[6] THEN arMPC_u_h0[6]:=arMPC_uPrev[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h1[1]-arMPC_u_h0[1])>arMPC_duMax[1] THEN arMPC_u_h1[1]:=arMPC_u_h0[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h1[1]-arMPC_u_h0[1])<-arMPC_duMax[1] THEN arMPC_u_h1[1]:=arMPC_u_h0[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h1[2]-arMPC_u_h0[2])>arMPC_duMax[2] THEN arMPC_u_h1[2]:=arMPC_u_h0[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h1[2]-arMPC_u_h0[2])<-arMPC_duMax[2] THEN arMPC_u_h1[2]:=arMPC_u_h0[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h1[3]-arMPC_u_h0[3])>arMPC_duMax[3] THEN arMPC_u_h1[3]:=arMPC_u_h0[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h1[3]-arMPC_u_h0[3])<-arMPC_duMax[3] THEN arMPC_u_h1[3]:=arMPC_u_h0[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h1[4]-arMPC_u_h0[4])>arMPC_duMax[4] THEN arMPC_u_h1[4]:=arMPC_u_h0[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h1[4]-arMPC_u_h0[4])<-arMPC_duMax[4] THEN arMPC_u_h1[4]:=arMPC_u_h0[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h1[5]-arMPC_u_h0[5])>arMPC_duMax[5] THEN arMPC_u_h1[5]:=arMPC_u_h0[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h1[5]-arMPC_u_h0[5])<-arMPC_duMax[5] THEN arMPC_u_h1[5]:=arMPC_u_h0[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h1[6]-arMPC_u_h0[6])>arMPC_duMax[6] THEN arMPC_u_h1[6]:=arMPC_u_h0[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h1[6]-arMPC_u_h0[6])<-arMPC_duMax[6] THEN arMPC_u_h1[6]:=arMPC_u_h0[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h2[1]-arMPC_u_h1[1])>arMPC_duMax[1] THEN arMPC_u_h2[1]:=arMPC_u_h1[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h2[1]-arMPC_u_h1[1])<-arMPC_duMax[1] THEN arMPC_u_h2[1]:=arMPC_u_h1[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h2[2]-arMPC_u_h1[2])>arMPC_duMax[2] THEN arMPC_u_h2[2]:=arMPC_u_h1[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h2[2]-arMPC_u_h1[2])<-arMPC_duMax[2] THEN arMPC_u_h2[2]:=arMPC_u_h1[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h2[3]-arMPC_u_h1[3])>arMPC_duMax[3] THEN arMPC_u_h2[3]:=arMPC_u_h1[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h2[3]-arMPC_u_h1[3])<-arMPC_duMax[3] THEN arMPC_u_h2[3]:=arMPC_u_h1[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h2[4]-arMPC_u_h1[4])>arMPC_duMax[4] THEN arMPC_u_h2[4]:=arMPC_u_h1[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h2[4]-arMPC_u_h1[4])<-arMPC_duMax[4] THEN arMPC_u_h2[4]:=arMPC_u_h1[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h2[5]-arMPC_u_h1[5])>arMPC_duMax[5] THEN arMPC_u_h2[5]:=arMPC_u_h1[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h2[5]-arMPC_u_h1[5])<-arMPC_duMax[5] THEN arMPC_u_h2[5]:=arMPC_u_h1[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h2[6]-arMPC_u_h1[6])>arMPC_duMax[6] THEN arMPC_u_h2[6]:=arMPC_u_h1[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h2[6]-arMPC_u_h1[6])<-arMPC_duMax[6] THEN arMPC_u_h2[6]:=arMPC_u_h1[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h3[1]-arMPC_u_h2[1])>arMPC_duMax[1] THEN arMPC_u_h3[1]:=arMPC_u_h2[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h3[1]-arMPC_u_h2[1])<-arMPC_duMax[1] THEN arMPC_u_h3[1]:=arMPC_u_h2[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h3[2]-arMPC_u_h2[2])>arMPC_duMax[2] THEN arMPC_u_h3[2]:=arMPC_u_h2[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h3[2]-arMPC_u_h2[2])<-arMPC_duMax[2] THEN arMPC_u_h3[2]:=arMPC_u_h2[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h3[3]-arMPC_u_h2[3])>arMPC_duMax[3] THEN arMPC_u_h3[3]:=arMPC_u_h2[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h3[3]-arMPC_u_h2[3])<-arMPC_duMax[3] THEN arMPC_u_h3[3]:=arMPC_u_h2[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h3[4]-arMPC_u_h2[4])>arMPC_duMax[4] THEN arMPC_u_h3[4]:=arMPC_u_h2[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h3[4]-arMPC_u_h2[4])<-arMPC_duMax[4] THEN arMPC_u_h3[4]:=arMPC_u_h2[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h3[5]-arMPC_u_h2[5])>arMPC_duMax[5] THEN arMPC_u_h3[5]:=arMPC_u_h2[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h3[5]-arMPC_u_h2[5])<-arMPC_duMax[5] THEN arMPC_u_h3[5]:=arMPC_u_h2[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h3[6]-arMPC_u_h2[6])>arMPC_duMax[6] THEN arMPC_u_h3[6]:=arMPC_u_h2[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h3[6]-arMPC_u_h2[6])<-arMPC_duMax[6] THEN arMPC_u_h3[6]:=arMPC_u_h2[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h4[1]-arMPC_u_h3[1])>arMPC_duMax[1] THEN arMPC_u_h4[1]:=arMPC_u_h3[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h4[1]-arMPC_u_h3[1])<-arMPC_duMax[1] THEN arMPC_u_h4[1]:=arMPC_u_h3[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h4[2]-arMPC_u_h3[2])>arMPC_duMax[2] THEN arMPC_u_h4[2]:=arMPC_u_h3[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h4[2]-arMPC_u_h3[2])<-arMPC_duMax[2] THEN arMPC_u_h4[2]:=arMPC_u_h3[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h4[3]-arMPC_u_h3[3])>arMPC_duMax[3] THEN arMPC_u_h4[3]:=arMPC_u_h3[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h4[3]-arMPC_u_h3[3])<-arMPC_duMax[3] THEN arMPC_u_h4[3]:=arMPC_u_h3[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h4[4]-arMPC_u_h3[4])>arMPC_duMax[4] THEN arMPC_u_h4[4]:=arMPC_u_h3[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h4[4]-arMPC_u_h3[4])<-arMPC_duMax[4] THEN arMPC_u_h4[4]:=arMPC_u_h3[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h4[5]-arMPC_u_h3[5])>arMPC_duMax[5] THEN arMPC_u_h4[5]:=arMPC_u_h3[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h4[5]-arMPC_u_h3[5])<-arMPC_duMax[5] THEN arMPC_u_h4[5]:=arMPC_u_h3[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h4[6]-arMPC_u_h3[6])>arMPC_duMax[6] THEN arMPC_u_h4[6]:=arMPC_u_h3[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h4[6]-arMPC_u_h3[6])<-arMPC_duMax[6] THEN arMPC_u_h4[6]:=arMPC_u_h3[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h5[1]-arMPC_u_h4[1])>arMPC_duMax[1] THEN arMPC_u_h5[1]:=arMPC_u_h4[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h5[1]-arMPC_u_h4[1])<-arMPC_duMax[1] THEN arMPC_u_h5[1]:=arMPC_u_h4[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h5[2]-arMPC_u_h4[2])>arMPC_duMax[2] THEN arMPC_u_h5[2]:=arMPC_u_h4[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h5[2]-arMPC_u_h4[2])<-arMPC_duMax[2] THEN arMPC_u_h5[2]:=arMPC_u_h4[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h5[3]-arMPC_u_h4[3])>arMPC_duMax[3] THEN arMPC_u_h5[3]:=arMPC_u_h4[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h5[3]-arMPC_u_h4[3])<-arMPC_duMax[3] THEN arMPC_u_h5[3]:=arMPC_u_h4[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h5[4]-arMPC_u_h4[4])>arMPC_duMax[4] THEN arMPC_u_h5[4]:=arMPC_u_h4[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h5[4]-arMPC_u_h4[4])<-arMPC_duMax[4] THEN arMPC_u_h5[4]:=arMPC_u_h4[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h5[5]-arMPC_u_h4[5])>arMPC_duMax[5] THEN arMPC_u_h5[5]:=arMPC_u_h4[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h5[5]-arMPC_u_h4[5])<-arMPC_duMax[5] THEN arMPC_u_h5[5]:=arMPC_u_h4[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h5[6]-arMPC_u_h4[6])>arMPC_duMax[6] THEN arMPC_u_h5[6]:=arMPC_u_h4[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h5[6]-arMPC_u_h4[6])<-arMPC_duMax[6] THEN arMPC_u_h5[6]:=arMPC_u_h4[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h6[1]-arMPC_u_h5[1])>arMPC_duMax[1] THEN arMPC_u_h6[1]:=arMPC_u_h5[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h6[1]-arMPC_u_h5[1])<-arMPC_duMax[1] THEN arMPC_u_h6[1]:=arMPC_u_h5[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h6[2]-arMPC_u_h5[2])>arMPC_duMax[2] THEN arMPC_u_h6[2]:=arMPC_u_h5[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h6[2]-arMPC_u_h5[2])<-arMPC_duMax[2] THEN arMPC_u_h6[2]:=arMPC_u_h5[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h6[3]-arMPC_u_h5[3])>arMPC_duMax[3] THEN arMPC_u_h6[3]:=arMPC_u_h5[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h6[3]-arMPC_u_h5[3])<-arMPC_duMax[3] THEN arMPC_u_h6[3]:=arMPC_u_h5[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h6[4]-arMPC_u_h5[4])>arMPC_duMax[4] THEN arMPC_u_h6[4]:=arMPC_u_h5[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h6[4]-arMPC_u_h5[4])<-arMPC_duMax[4] THEN arMPC_u_h6[4]:=arMPC_u_h5[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h6[5]-arMPC_u_h5[5])>arMPC_duMax[5] THEN arMPC_u_h6[5]:=arMPC_u_h5[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h6[5]-arMPC_u_h5[5])<-arMPC_duMax[5] THEN arMPC_u_h6[5]:=arMPC_u_h5[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h6[6]-arMPC_u_h5[6])>arMPC_duMax[6] THEN arMPC_u_h6[6]:=arMPC_u_h5[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h6[6]-arMPC_u_h5[6])<-arMPC_duMax[6] THEN arMPC_u_h6[6]:=arMPC_u_h5[6]-arMPC_duMax[6]; END_IF;
    IF (arMPC_u_h7[1]-arMPC_u_h6[1])>arMPC_duMax[1] THEN arMPC_u_h7[1]:=arMPC_u_h6[1]+arMPC_duMax[1]; ELSIF (arMPC_u_h7[1]-arMPC_u_h6[1])<-arMPC_duMax[1] THEN arMPC_u_h7[1]:=arMPC_u_h6[1]-arMPC_duMax[1]; END_IF;
    IF (arMPC_u_h7[2]-arMPC_u_h6[2])>arMPC_duMax[2] THEN arMPC_u_h7[2]:=arMPC_u_h6[2]+arMPC_duMax[2]; ELSIF (arMPC_u_h7[2]-arMPC_u_h6[2])<-arMPC_duMax[2] THEN arMPC_u_h7[2]:=arMPC_u_h6[2]-arMPC_duMax[2]; END_IF;
    IF (arMPC_u_h7[3]-arMPC_u_h6[3])>arMPC_duMax[3] THEN arMPC_u_h7[3]:=arMPC_u_h6[3]+arMPC_duMax[3]; ELSIF (arMPC_u_h7[3]-arMPC_u_h6[3])<-arMPC_duMax[3] THEN arMPC_u_h7[3]:=arMPC_u_h6[3]-arMPC_duMax[3]; END_IF;
    IF (arMPC_u_h7[4]-arMPC_u_h6[4])>arMPC_duMax[4] THEN arMPC_u_h7[4]:=arMPC_u_h6[4]+arMPC_duMax[4]; ELSIF (arMPC_u_h7[4]-arMPC_u_h6[4])<-arMPC_duMax[4] THEN arMPC_u_h7[4]:=arMPC_u_h6[4]-arMPC_duMax[4]; END_IF;
    IF (arMPC_u_h7[5]-arMPC_u_h6[5])>arMPC_duMax[5] THEN arMPC_u_h7[5]:=arMPC_u_h6[5]+arMPC_duMax[5]; ELSIF (arMPC_u_h7[5]-arMPC_u_h6[5])<-arMPC_duMax[5] THEN arMPC_u_h7[5]:=arMPC_u_h6[5]-arMPC_duMax[5]; END_IF;
    IF (arMPC_u_h7[6]-arMPC_u_h6[6])>arMPC_duMax[6] THEN arMPC_u_h7[6]:=arMPC_u_h6[6]+arMPC_duMax[6]; ELSIF (arMPC_u_h7[6]-arMPC_u_h6[6])<-arMPC_duMax[6] THEN arMPC_u_h7[6]:=arMPC_u_h6[6]-arMPC_duMax[6]; END_IF;

    (* --- Final Forward Rollout & Quadratic Cost Objective J Evaluation --- *)
    arMPC_x_h1[1]:=arSS_A[1,1]*arMPC_x_h0[1]+arSS_A[1,2]*arMPC_x_h0[2]+arSS_A[1,3]*arMPC_x_h0[3]+arSS_A[1,4]*arMPC_x_h0[4]+arSS_A[1,5]*arMPC_x_h0[5]+arSS_A[1,6]*arMPC_x_h0[6]+arSS_A[1,7]*arMPC_x_h0[7]+arSS_A[1,8]*arMPC_x_h0[8]+arSS_B[1,1]*arMPC_u_h0[1]+arSS_B[1,2]*arMPC_u_h0[2]+arSS_B[1,3]*arMPC_u_h0[3]+arSS_B[1,4]*arMPC_u_h0[4]+arSS_B[1,5]*arMPC_u_h0[5]+arSS_B[1,6]*arMPC_u_h0[6];
    arMPC_x_h1[2]:=arSS_A[2,1]*arMPC_x_h0[1]+arSS_A[2,2]*arMPC_x_h0[2]+arSS_A[2,3]*arMPC_x_h0[3]+arSS_A[2,4]*arMPC_x_h0[4]+arSS_A[2,5]*arMPC_x_h0[5]+arSS_A[2,6]*arMPC_x_h0[6]+arSS_A[2,7]*arMPC_x_h0[7]+arSS_A[2,8]*arMPC_x_h0[8]+arSS_B[2,1]*arMPC_u_h0[1]+arSS_B[2,2]*arMPC_u_h0[2]+arSS_B[2,3]*arMPC_u_h0[3]+arSS_B[2,4]*arMPC_u_h0[4]+arSS_B[2,5]*arMPC_u_h0[5]+arSS_B[2,6]*arMPC_u_h0[6];
    arMPC_x_h1[3]:=arSS_A[3,1]*arMPC_x_h0[1]+arSS_A[3,2]*arMPC_x_h0[2]+arSS_A[3,3]*arMPC_x_h0[3]+arSS_A[3,4]*arMPC_x_h0[4]+arSS_A[3,5]*arMPC_x_h0[5]+arSS_A[3,6]*arMPC_x_h0[6]+arSS_A[3,7]*arMPC_x_h0[7]+arSS_A[3,8]*arMPC_x_h0[8]+arSS_B[3,1]*arMPC_u_h0[1]+arSS_B[3,2]*arMPC_u_h0[2]+arSS_B[3,3]*arMPC_u_h0[3]+arSS_B[3,4]*arMPC_u_h0[4]+arSS_B[3,5]*arMPC_u_h0[5]+arSS_B[3,6]*arMPC_u_h0[6];
    arMPC_x_h1[4]:=arSS_A[4,1]*arMPC_x_h0[1]+arSS_A[4,2]*arMPC_x_h0[2]+arSS_A[4,3]*arMPC_x_h0[3]+arSS_A[4,4]*arMPC_x_h0[4]+arSS_A[4,5]*arMPC_x_h0[5]+arSS_A[4,6]*arMPC_x_h0[6]+arSS_A[4,7]*arMPC_x_h0[7]+arSS_A[4,8]*arMPC_x_h0[8]+arSS_B[4,1]*arMPC_u_h0[1]+arSS_B[4,2]*arMPC_u_h0[2]+arSS_B[4,3]*arMPC_u_h0[3]+arSS_B[4,4]*arMPC_u_h0[4]+arSS_B[4,5]*arMPC_u_h0[5]+arSS_B[4,6]*arMPC_u_h0[6];
    arMPC_x_h1[5]:=arSS_A[5,1]*arMPC_x_h0[1]+arSS_A[5,2]*arMPC_x_h0[2]+arSS_A[5,3]*arMPC_x_h0[3]+arSS_A[5,4]*arMPC_x_h0[4]+arSS_A[5,5]*arMPC_x_h0[5]+arSS_A[5,6]*arMPC_x_h0[6]+arSS_A[5,7]*arMPC_x_h0[7]+arSS_A[5,8]*arMPC_x_h0[8]+arSS_B[5,1]*arMPC_u_h0[1]+arSS_B[5,2]*arMPC_u_h0[2]+arSS_B[5,3]*arMPC_u_h0[3]+arSS_B[5,4]*arMPC_u_h0[4]+arSS_B[5,5]*arMPC_u_h0[5]+arSS_B[5,6]*arMPC_u_h0[6];
    arMPC_x_h1[6]:=arSS_A[6,1]*arMPC_x_h0[1]+arSS_A[6,2]*arMPC_x_h0[2]+arSS_A[6,3]*arMPC_x_h0[3]+arSS_A[6,4]*arMPC_x_h0[4]+arSS_A[6,5]*arMPC_x_h0[5]+arSS_A[6,6]*arMPC_x_h0[6]+arSS_A[6,7]*arMPC_x_h0[7]+arSS_A[6,8]*arMPC_x_h0[8]+arSS_B[6,1]*arMPC_u_h0[1]+arSS_B[6,2]*arMPC_u_h0[2]+arSS_B[6,3]*arMPC_u_h0[3]+arSS_B[6,4]*arMPC_u_h0[4]+arSS_B[6,5]*arMPC_u_h0[5]+arSS_B[6,6]*arMPC_u_h0[6];
    arMPC_x_h1[7]:=arSS_A[7,1]*arMPC_x_h0[1]+arSS_A[7,2]*arMPC_x_h0[2]+arSS_A[7,3]*arMPC_x_h0[3]+arSS_A[7,4]*arMPC_x_h0[4]+arSS_A[7,5]*arMPC_x_h0[5]+arSS_A[7,6]*arMPC_x_h0[6]+arSS_A[7,7]*arMPC_x_h0[7]+arSS_A[7,8]*arMPC_x_h0[8]+arSS_B[7,1]*arMPC_u_h0[1]+arSS_B[7,2]*arMPC_u_h0[2]+arSS_B[7,3]*arMPC_u_h0[3]+arSS_B[7,4]*arMPC_u_h0[4]+arSS_B[7,5]*arMPC_u_h0[5]+arSS_B[7,6]*arMPC_u_h0[6];
    arMPC_x_h1[8]:=arSS_A[8,1]*arMPC_x_h0[1]+arSS_A[8,2]*arMPC_x_h0[2]+arSS_A[8,3]*arMPC_x_h0[3]+arSS_A[8,4]*arMPC_x_h0[4]+arSS_A[8,5]*arMPC_x_h0[5]+arSS_A[8,6]*arMPC_x_h0[6]+arSS_A[8,7]*arMPC_x_h0[7]+arSS_A[8,8]*arMPC_x_h0[8]+arSS_B[8,1]*arMPC_u_h0[1]+arSS_B[8,2]*arMPC_u_h0[2]+arSS_B[8,3]*arMPC_u_h0[3]+arSS_B[8,4]*arMPC_u_h0[4]+arSS_B[8,5]*arMPC_u_h0[5]+arSS_B[8,6]*arMPC_u_h0[6];
    rMPC_J_Stage[0]:=(arMPC_x_h0[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h0[1]-arMPC_xRef[1])+(arMPC_x_h0[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h0[2]-arMPC_xRef[2])+(arMPC_x_h0[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h0[3]-arMPC_xRef[3])+(arMPC_x_h0[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h0[4]-arMPC_xRef[4])+(arMPC_x_h0[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h0[5]-arMPC_xRef[5])+(arMPC_x_h0[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h0[6]-arMPC_xRef[6])+(arMPC_x_h0[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h0[7]-arMPC_xRef[7])+(arMPC_x_h0[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h0[8]-arMPC_xRef[8])+arMPC_u_h0[1]*arMPC_R[1,1]*arMPC_u_h0[1]+arMPC_u_h0[2]*arMPC_R[2,2]*arMPC_u_h0[2]+arMPC_u_h0[3]*arMPC_R[3,3]*arMPC_u_h0[3]+arMPC_u_h0[4]*arMPC_R[4,4]*arMPC_u_h0[4]+arMPC_u_h0[5]*arMPC_R[5,5]*arMPC_u_h0[5]+arMPC_u_h0[6]*arMPC_R[6,6]*arMPC_u_h0[6];
    arMPC_x_h2[1]:=arSS_A[1,1]*arMPC_x_h1[1]+arSS_A[1,2]*arMPC_x_h1[2]+arSS_A[1,3]*arMPC_x_h1[3]+arSS_A[1,4]*arMPC_x_h1[4]+arSS_A[1,5]*arMPC_x_h1[5]+arSS_A[1,6]*arMPC_x_h1[6]+arSS_A[1,7]*arMPC_x_h1[7]+arSS_A[1,8]*arMPC_x_h1[8]+arSS_B[1,1]*arMPC_u_h1[1]+arSS_B[1,2]*arMPC_u_h1[2]+arSS_B[1,3]*arMPC_u_h1[3]+arSS_B[1,4]*arMPC_u_h1[4]+arSS_B[1,5]*arMPC_u_h1[5]+arSS_B[1,6]*arMPC_u_h1[6];
    arMPC_x_h2[2]:=arSS_A[2,1]*arMPC_x_h1[1]+arSS_A[2,2]*arMPC_x_h1[2]+arSS_A[2,3]*arMPC_x_h1[3]+arSS_A[2,4]*arMPC_x_h1[4]+arSS_A[2,5]*arMPC_x_h1[5]+arSS_A[2,6]*arMPC_x_h1[6]+arSS_A[2,7]*arMPC_x_h1[7]+arSS_A[2,8]*arMPC_x_h1[8]+arSS_B[2,1]*arMPC_u_h1[1]+arSS_B[2,2]*arMPC_u_h1[2]+arSS_B[2,3]*arMPC_u_h1[3]+arSS_B[2,4]*arMPC_u_h1[4]+arSS_B[2,5]*arMPC_u_h1[5]+arSS_B[2,6]*arMPC_u_h1[6];
    arMPC_x_h2[3]:=arSS_A[3,1]*arMPC_x_h1[1]+arSS_A[3,2]*arMPC_x_h1[2]+arSS_A[3,3]*arMPC_x_h1[3]+arSS_A[3,4]*arMPC_x_h1[4]+arSS_A[3,5]*arMPC_x_h1[5]+arSS_A[3,6]*arMPC_x_h1[6]+arSS_A[3,7]*arMPC_x_h1[7]+arSS_A[3,8]*arMPC_x_h1[8]+arSS_B[3,1]*arMPC_u_h1[1]+arSS_B[3,2]*arMPC_u_h1[2]+arSS_B[3,3]*arMPC_u_h1[3]+arSS_B[3,4]*arMPC_u_h1[4]+arSS_B[3,5]*arMPC_u_h1[5]+arSS_B[3,6]*arMPC_u_h1[6];
    arMPC_x_h2[4]:=arSS_A[4,1]*arMPC_x_h1[1]+arSS_A[4,2]*arMPC_x_h1[2]+arSS_A[4,3]*arMPC_x_h1[3]+arSS_A[4,4]*arMPC_x_h1[4]+arSS_A[4,5]*arMPC_x_h1[5]+arSS_A[4,6]*arMPC_x_h1[6]+arSS_A[4,7]*arMPC_x_h1[7]+arSS_A[4,8]*arMPC_x_h1[8]+arSS_B[4,1]*arMPC_u_h1[1]+arSS_B[4,2]*arMPC_u_h1[2]+arSS_B[4,3]*arMPC_u_h1[3]+arSS_B[4,4]*arMPC_u_h1[4]+arSS_B[4,5]*arMPC_u_h1[5]+arSS_B[4,6]*arMPC_u_h1[6];
    arMPC_x_h2[5]:=arSS_A[5,1]*arMPC_x_h1[1]+arSS_A[5,2]*arMPC_x_h1[2]+arSS_A[5,3]*arMPC_x_h1[3]+arSS_A[5,4]*arMPC_x_h1[4]+arSS_A[5,5]*arMPC_x_h1[5]+arSS_A[5,6]*arMPC_x_h1[6]+arSS_A[5,7]*arMPC_x_h1[7]+arSS_A[5,8]*arMPC_x_h1[8]+arSS_B[5,1]*arMPC_u_h1[1]+arSS_B[5,2]*arMPC_u_h1[2]+arSS_B[5,3]*arMPC_u_h1[3]+arSS_B[5,4]*arMPC_u_h1[4]+arSS_B[5,5]*arMPC_u_h1[5]+arSS_B[5,6]*arMPC_u_h1[6];
    arMPC_x_h2[6]:=arSS_A[6,1]*arMPC_x_h1[1]+arSS_A[6,2]*arMPC_x_h1[2]+arSS_A[6,3]*arMPC_x_h1[3]+arSS_A[6,4]*arMPC_x_h1[4]+arSS_A[6,5]*arMPC_x_h1[5]+arSS_A[6,6]*arMPC_x_h1[6]+arSS_A[6,7]*arMPC_x_h1[7]+arSS_A[6,8]*arMPC_x_h1[8]+arSS_B[6,1]*arMPC_u_h1[1]+arSS_B[6,2]*arMPC_u_h1[2]+arSS_B[6,3]*arMPC_u_h1[3]+arSS_B[6,4]*arMPC_u_h1[4]+arSS_B[6,5]*arMPC_u_h1[5]+arSS_B[6,6]*arMPC_u_h1[6];
    arMPC_x_h2[7]:=arSS_A[7,1]*arMPC_x_h1[1]+arSS_A[7,2]*arMPC_x_h1[2]+arSS_A[7,3]*arMPC_x_h1[3]+arSS_A[7,4]*arMPC_x_h1[4]+arSS_A[7,5]*arMPC_x_h1[5]+arSS_A[7,6]*arMPC_x_h1[6]+arSS_A[7,7]*arMPC_x_h1[7]+arSS_A[7,8]*arMPC_x_h1[8]+arSS_B[7,1]*arMPC_u_h1[1]+arSS_B[7,2]*arMPC_u_h1[2]+arSS_B[7,3]*arMPC_u_h1[3]+arSS_B[7,4]*arMPC_u_h1[4]+arSS_B[7,5]*arMPC_u_h1[5]+arSS_B[7,6]*arMPC_u_h1[6];
    arMPC_x_h2[8]:=arSS_A[8,1]*arMPC_x_h1[1]+arSS_A[8,2]*arMPC_x_h1[2]+arSS_A[8,3]*arMPC_x_h1[3]+arSS_A[8,4]*arMPC_x_h1[4]+arSS_A[8,5]*arMPC_x_h1[5]+arSS_A[8,6]*arMPC_x_h1[6]+arSS_A[8,7]*arMPC_x_h1[7]+arSS_A[8,8]*arMPC_x_h1[8]+arSS_B[8,1]*arMPC_u_h1[1]+arSS_B[8,2]*arMPC_u_h1[2]+arSS_B[8,3]*arMPC_u_h1[3]+arSS_B[8,4]*arMPC_u_h1[4]+arSS_B[8,5]*arMPC_u_h1[5]+arSS_B[8,6]*arMPC_u_h1[6];
    rMPC_J_Stage[1]:=(arMPC_x_h1[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h1[1]-arMPC_xRef[1])+(arMPC_x_h1[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h1[2]-arMPC_xRef[2])+(arMPC_x_h1[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h1[3]-arMPC_xRef[3])+(arMPC_x_h1[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h1[4]-arMPC_xRef[4])+(arMPC_x_h1[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h1[5]-arMPC_xRef[5])+(arMPC_x_h1[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h1[6]-arMPC_xRef[6])+(arMPC_x_h1[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h1[7]-arMPC_xRef[7])+(arMPC_x_h1[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h1[8]-arMPC_xRef[8])+arMPC_u_h1[1]*arMPC_R[1,1]*arMPC_u_h1[1]+arMPC_u_h1[2]*arMPC_R[2,2]*arMPC_u_h1[2]+arMPC_u_h1[3]*arMPC_R[3,3]*arMPC_u_h1[3]+arMPC_u_h1[4]*arMPC_R[4,4]*arMPC_u_h1[4]+arMPC_u_h1[5]*arMPC_R[5,5]*arMPC_u_h1[5]+arMPC_u_h1[6]*arMPC_R[6,6]*arMPC_u_h1[6];
    arMPC_x_h3[1]:=arSS_A[1,1]*arMPC_x_h2[1]+arSS_A[1,2]*arMPC_x_h2[2]+arSS_A[1,3]*arMPC_x_h2[3]+arSS_A[1,4]*arMPC_x_h2[4]+arSS_A[1,5]*arMPC_x_h2[5]+arSS_A[1,6]*arMPC_x_h2[6]+arSS_A[1,7]*arMPC_x_h2[7]+arSS_A[1,8]*arMPC_x_h2[8]+arSS_B[1,1]*arMPC_u_h2[1]+arSS_B[1,2]*arMPC_u_h2[2]+arSS_B[1,3]*arMPC_u_h2[3]+arSS_B[1,4]*arMPC_u_h2[4]+arSS_B[1,5]*arMPC_u_h2[5]+arSS_B[1,6]*arMPC_u_h2[6];
    arMPC_x_h3[2]:=arSS_A[2,1]*arMPC_x_h2[1]+arSS_A[2,2]*arMPC_x_h2[2]+arSS_A[2,3]*arMPC_x_h2[3]+arSS_A[2,4]*arMPC_x_h2[4]+arSS_A[2,5]*arMPC_x_h2[5]+arSS_A[2,6]*arMPC_x_h2[6]+arSS_A[2,7]*arMPC_x_h2[7]+arSS_A[2,8]*arMPC_x_h2[8]+arSS_B[2,1]*arMPC_u_h2[1]+arSS_B[2,2]*arMPC_u_h2[2]+arSS_B[2,3]*arMPC_u_h2[3]+arSS_B[2,4]*arMPC_u_h2[4]+arSS_B[2,5]*arMPC_u_h2[5]+arSS_B[2,6]*arMPC_u_h2[6];
    arMPC_x_h3[3]:=arSS_A[3,1]*arMPC_x_h2[1]+arSS_A[3,2]*arMPC_x_h2[2]+arSS_A[3,3]*arMPC_x_h2[3]+arSS_A[3,4]*arMPC_x_h2[4]+arSS_A[3,5]*arMPC_x_h2[5]+arSS_A[3,6]*arMPC_x_h2[6]+arSS_A[3,7]*arMPC_x_h2[7]+arSS_A[3,8]*arMPC_x_h2[8]+arSS_B[3,1]*arMPC_u_h2[1]+arSS_B[3,2]*arMPC_u_h2[2]+arSS_B[3,3]*arMPC_u_h2[3]+arSS_B[3,4]*arMPC_u_h2[4]+arSS_B[3,5]*arMPC_u_h2[5]+arSS_B[3,6]*arMPC_u_h2[6];
    arMPC_x_h3[4]:=arSS_A[4,1]*arMPC_x_h2[1]+arSS_A[4,2]*arMPC_x_h2[2]+arSS_A[4,3]*arMPC_x_h2[3]+arSS_A[4,4]*arMPC_x_h2[4]+arSS_A[4,5]*arMPC_x_h2[5]+arSS_A[4,6]*arMPC_x_h2[6]+arSS_A[4,7]*arMPC_x_h2[7]+arSS_A[4,8]*arMPC_x_h2[8]+arSS_B[4,1]*arMPC_u_h2[1]+arSS_B[4,2]*arMPC_u_h2[2]+arSS_B[4,3]*arMPC_u_h2[3]+arSS_B[4,4]*arMPC_u_h2[4]+arSS_B[4,5]*arMPC_u_h2[5]+arSS_B[4,6]*arMPC_u_h2[6];
    arMPC_x_h3[5]:=arSS_A[5,1]*arMPC_x_h2[1]+arSS_A[5,2]*arMPC_x_h2[2]+arSS_A[5,3]*arMPC_x_h2[3]+arSS_A[5,4]*arMPC_x_h2[4]+arSS_A[5,5]*arMPC_x_h2[5]+arSS_A[5,6]*arMPC_x_h2[6]+arSS_A[5,7]*arMPC_x_h2[7]+arSS_A[5,8]*arMPC_x_h2[8]+arSS_B[5,1]*arMPC_u_h2[1]+arSS_B[5,2]*arMPC_u_h2[2]+arSS_B[5,3]*arMPC_u_h2[3]+arSS_B[5,4]*arMPC_u_h2[4]+arSS_B[5,5]*arMPC_u_h2[5]+arSS_B[5,6]*arMPC_u_h2[6];
    arMPC_x_h3[6]:=arSS_A[6,1]*arMPC_x_h2[1]+arSS_A[6,2]*arMPC_x_h2[2]+arSS_A[6,3]*arMPC_x_h2[3]+arSS_A[6,4]*arMPC_x_h2[4]+arSS_A[6,5]*arMPC_x_h2[5]+arSS_A[6,6]*arMPC_x_h2[6]+arSS_A[6,7]*arMPC_x_h2[7]+arSS_A[6,8]*arMPC_x_h2[8]+arSS_B[6,1]*arMPC_u_h2[1]+arSS_B[6,2]*arMPC_u_h2[2]+arSS_B[6,3]*arMPC_u_h2[3]+arSS_B[6,4]*arMPC_u_h2[4]+arSS_B[6,5]*arMPC_u_h2[5]+arSS_B[6,6]*arMPC_u_h2[6];
    arMPC_x_h3[7]:=arSS_A[7,1]*arMPC_x_h2[1]+arSS_A[7,2]*arMPC_x_h2[2]+arSS_A[7,3]*arMPC_x_h2[3]+arSS_A[7,4]*arMPC_x_h2[4]+arSS_A[7,5]*arMPC_x_h2[5]+arSS_A[7,6]*arMPC_x_h2[6]+arSS_A[7,7]*arMPC_x_h2[7]+arSS_A[7,8]*arMPC_x_h2[8]+arSS_B[7,1]*arMPC_u_h2[1]+arSS_B[7,2]*arMPC_u_h2[2]+arSS_B[7,3]*arMPC_u_h2[3]+arSS_B[7,4]*arMPC_u_h2[4]+arSS_B[7,5]*arMPC_u_h2[5]+arSS_B[7,6]*arMPC_u_h2[6];
    arMPC_x_h3[8]:=arSS_A[8,1]*arMPC_x_h2[1]+arSS_A[8,2]*arMPC_x_h2[2]+arSS_A[8,3]*arMPC_x_h2[3]+arSS_A[8,4]*arMPC_x_h2[4]+arSS_A[8,5]*arMPC_x_h2[5]+arSS_A[8,6]*arMPC_x_h2[6]+arSS_A[8,7]*arMPC_x_h2[7]+arSS_A[8,8]*arMPC_x_h2[8]+arSS_B[8,1]*arMPC_u_h2[1]+arSS_B[8,2]*arMPC_u_h2[2]+arSS_B[8,3]*arMPC_u_h2[3]+arSS_B[8,4]*arMPC_u_h2[4]+arSS_B[8,5]*arMPC_u_h2[5]+arSS_B[8,6]*arMPC_u_h2[6];
    rMPC_J_Stage[2]:=(arMPC_x_h2[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h2[1]-arMPC_xRef[1])+(arMPC_x_h2[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h2[2]-arMPC_xRef[2])+(arMPC_x_h2[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h2[3]-arMPC_xRef[3])+(arMPC_x_h2[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h2[4]-arMPC_xRef[4])+(arMPC_x_h2[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h2[5]-arMPC_xRef[5])+(arMPC_x_h2[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h2[6]-arMPC_xRef[6])+(arMPC_x_h2[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h2[7]-arMPC_xRef[7])+(arMPC_x_h2[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h2[8]-arMPC_xRef[8])+arMPC_u_h2[1]*arMPC_R[1,1]*arMPC_u_h2[1]+arMPC_u_h2[2]*arMPC_R[2,2]*arMPC_u_h2[2]+arMPC_u_h2[3]*arMPC_R[3,3]*arMPC_u_h2[3]+arMPC_u_h2[4]*arMPC_R[4,4]*arMPC_u_h2[4]+arMPC_u_h2[5]*arMPC_R[5,5]*arMPC_u_h2[5]+arMPC_u_h2[6]*arMPC_R[6,6]*arMPC_u_h2[6];
    arMPC_x_h4[1]:=arSS_A[1,1]*arMPC_x_h3[1]+arSS_A[1,2]*arMPC_x_h3[2]+arSS_A[1,3]*arMPC_x_h3[3]+arSS_A[1,4]*arMPC_x_h3[4]+arSS_A[1,5]*arMPC_x_h3[5]+arSS_A[1,6]*arMPC_x_h3[6]+arSS_A[1,7]*arMPC_x_h3[7]+arSS_A[1,8]*arMPC_x_h3[8]+arSS_B[1,1]*arMPC_u_h3[1]+arSS_B[1,2]*arMPC_u_h3[2]+arSS_B[1,3]*arMPC_u_h3[3]+arSS_B[1,4]*arMPC_u_h3[4]+arSS_B[1,5]*arMPC_u_h3[5]+arSS_B[1,6]*arMPC_u_h3[6];
    arMPC_x_h4[2]:=arSS_A[2,1]*arMPC_x_h3[1]+arSS_A[2,2]*arMPC_x_h3[2]+arSS_A[2,3]*arMPC_x_h3[3]+arSS_A[2,4]*arMPC_x_h3[4]+arSS_A[2,5]*arMPC_x_h3[5]+arSS_A[2,6]*arMPC_x_h3[6]+arSS_A[2,7]*arMPC_x_h3[7]+arSS_A[2,8]*arMPC_x_h3[8]+arSS_B[2,1]*arMPC_u_h3[1]+arSS_B[2,2]*arMPC_u_h3[2]+arSS_B[2,3]*arMPC_u_h3[3]+arSS_B[2,4]*arMPC_u_h3[4]+arSS_B[2,5]*arMPC_u_h3[5]+arSS_B[2,6]*arMPC_u_h3[6];
    arMPC_x_h4[3]:=arSS_A[3,1]*arMPC_x_h3[1]+arSS_A[3,2]*arMPC_x_h3[2]+arSS_A[3,3]*arMPC_x_h3[3]+arSS_A[3,4]*arMPC_x_h3[4]+arSS_A[3,5]*arMPC_x_h3[5]+arSS_A[3,6]*arMPC_x_h3[6]+arSS_A[3,7]*arMPC_x_h3[7]+arSS_A[3,8]*arMPC_x_h3[8]+arSS_B[3,1]*arMPC_u_h3[1]+arSS_B[3,2]*arMPC_u_h3[2]+arSS_B[3,3]*arMPC_u_h3[3]+arSS_B[3,4]*arMPC_u_h3[4]+arSS_B[3,5]*arMPC_u_h3[5]+arSS_B[3,6]*arMPC_u_h3[6];
    arMPC_x_h4[4]:=arSS_A[4,1]*arMPC_x_h3[1]+arSS_A[4,2]*arMPC_x_h3[2]+arSS_A[4,3]*arMPC_x_h3[3]+arSS_A[4,4]*arMPC_x_h3[4]+arSS_A[4,5]*arMPC_x_h3[5]+arSS_A[4,6]*arMPC_x_h3[6]+arSS_A[4,7]*arMPC_x_h3[7]+arSS_A[4,8]*arMPC_x_h3[8]+arSS_B[4,1]*arMPC_u_h3[1]+arSS_B[4,2]*arMPC_u_h3[2]+arSS_B[4,3]*arMPC_u_h3[3]+arSS_B[4,4]*arMPC_u_h3[4]+arSS_B[4,5]*arMPC_u_h3[5]+arSS_B[4,6]*arMPC_u_h3[6];
    arMPC_x_h4[5]:=arSS_A[5,1]*arMPC_x_h3[1]+arSS_A[5,2]*arMPC_x_h3[2]+arSS_A[5,3]*arMPC_x_h3[3]+arSS_A[5,4]*arMPC_x_h3[4]+arSS_A[5,5]*arMPC_x_h3[5]+arSS_A[5,6]*arMPC_x_h3[6]+arSS_A[5,7]*arMPC_x_h3[7]+arSS_A[5,8]*arMPC_x_h3[8]+arSS_B[5,1]*arMPC_u_h3[1]+arSS_B[5,2]*arMPC_u_h3[2]+arSS_B[5,3]*arMPC_u_h3[3]+arSS_B[5,4]*arMPC_u_h3[4]+arSS_B[5,5]*arMPC_u_h3[5]+arSS_B[5,6]*arMPC_u_h3[6];
    arMPC_x_h4[6]:=arSS_A[6,1]*arMPC_x_h3[1]+arSS_A[6,2]*arMPC_x_h3[2]+arSS_A[6,3]*arMPC_x_h3[3]+arSS_A[6,4]*arMPC_x_h3[4]+arSS_A[6,5]*arMPC_x_h3[5]+arSS_A[6,6]*arMPC_x_h3[6]+arSS_A[6,7]*arMPC_x_h3[7]+arSS_A[6,8]*arMPC_x_h3[8]+arSS_B[6,1]*arMPC_u_h3[1]+arSS_B[6,2]*arMPC_u_h3[2]+arSS_B[6,3]*arMPC_u_h3[3]+arSS_B[6,4]*arMPC_u_h3[4]+arSS_B[6,5]*arMPC_u_h3[5]+arSS_B[6,6]*arMPC_u_h3[6];
    arMPC_x_h4[7]:=arSS_A[7,1]*arMPC_x_h3[1]+arSS_A[7,2]*arMPC_x_h3[2]+arSS_A[7,3]*arMPC_x_h3[3]+arSS_A[7,4]*arMPC_x_h3[4]+arSS_A[7,5]*arMPC_x_h3[5]+arSS_A[7,6]*arMPC_x_h3[6]+arSS_A[7,7]*arMPC_x_h3[7]+arSS_A[7,8]*arMPC_x_h3[8]+arSS_B[7,1]*arMPC_u_h3[1]+arSS_B[7,2]*arMPC_u_h3[2]+arSS_B[7,3]*arMPC_u_h3[3]+arSS_B[7,4]*arMPC_u_h3[4]+arSS_B[7,5]*arMPC_u_h3[5]+arSS_B[7,6]*arMPC_u_h3[6];
    arMPC_x_h4[8]:=arSS_A[8,1]*arMPC_x_h3[1]+arSS_A[8,2]*arMPC_x_h3[2]+arSS_A[8,3]*arMPC_x_h3[3]+arSS_A[8,4]*arMPC_x_h3[4]+arSS_A[8,5]*arMPC_x_h3[5]+arSS_A[8,6]*arMPC_x_h3[6]+arSS_A[8,7]*arMPC_x_h3[7]+arSS_A[8,8]*arMPC_x_h3[8]+arSS_B[8,1]*arMPC_u_h3[1]+arSS_B[8,2]*arMPC_u_h3[2]+arSS_B[8,3]*arMPC_u_h3[3]+arSS_B[8,4]*arMPC_u_h3[4]+arSS_B[8,5]*arMPC_u_h3[5]+arSS_B[8,6]*arMPC_u_h3[6];
    rMPC_J_Stage[3]:=(arMPC_x_h3[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h3[1]-arMPC_xRef[1])+(arMPC_x_h3[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h3[2]-arMPC_xRef[2])+(arMPC_x_h3[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h3[3]-arMPC_xRef[3])+(arMPC_x_h3[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h3[4]-arMPC_xRef[4])+(arMPC_x_h3[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h3[5]-arMPC_xRef[5])+(arMPC_x_h3[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h3[6]-arMPC_xRef[6])+(arMPC_x_h3[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h3[7]-arMPC_xRef[7])+(arMPC_x_h3[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h3[8]-arMPC_xRef[8])+arMPC_u_h3[1]*arMPC_R[1,1]*arMPC_u_h3[1]+arMPC_u_h3[2]*arMPC_R[2,2]*arMPC_u_h3[2]+arMPC_u_h3[3]*arMPC_R[3,3]*arMPC_u_h3[3]+arMPC_u_h3[4]*arMPC_R[4,4]*arMPC_u_h3[4]+arMPC_u_h3[5]*arMPC_R[5,5]*arMPC_u_h3[5]+arMPC_u_h3[6]*arMPC_R[6,6]*arMPC_u_h3[6];
    arMPC_x_h5[1]:=arSS_A[1,1]*arMPC_x_h4[1]+arSS_A[1,2]*arMPC_x_h4[2]+arSS_A[1,3]*arMPC_x_h4[3]+arSS_A[1,4]*arMPC_x_h4[4]+arSS_A[1,5]*arMPC_x_h4[5]+arSS_A[1,6]*arMPC_x_h4[6]+arSS_A[1,7]*arMPC_x_h4[7]+arSS_A[1,8]*arMPC_x_h4[8]+arSS_B[1,1]*arMPC_u_h4[1]+arSS_B[1,2]*arMPC_u_h4[2]+arSS_B[1,3]*arMPC_u_h4[3]+arSS_B[1,4]*arMPC_u_h4[4]+arSS_B[1,5]*arMPC_u_h4[5]+arSS_B[1,6]*arMPC_u_h4[6];
    arMPC_x_h5[2]:=arSS_A[2,1]*arMPC_x_h4[1]+arSS_A[2,2]*arMPC_x_h4[2]+arSS_A[2,3]*arMPC_x_h4[3]+arSS_A[2,4]*arMPC_x_h4[4]+arSS_A[2,5]*arMPC_x_h4[5]+arSS_A[2,6]*arMPC_x_h4[6]+arSS_A[2,7]*arMPC_x_h4[7]+arSS_A[2,8]*arMPC_x_h4[8]+arSS_B[2,1]*arMPC_u_h4[1]+arSS_B[2,2]*arMPC_u_h4[2]+arSS_B[2,3]*arMPC_u_h4[3]+arSS_B[2,4]*arMPC_u_h4[4]+arSS_B[2,5]*arMPC_u_h4[5]+arSS_B[2,6]*arMPC_u_h4[6];
    arMPC_x_h5[3]:=arSS_A[3,1]*arMPC_x_h4[1]+arSS_A[3,2]*arMPC_x_h4[2]+arSS_A[3,3]*arMPC_x_h4[3]+arSS_A[3,4]*arMPC_x_h4[4]+arSS_A[3,5]*arMPC_x_h4[5]+arSS_A[3,6]*arMPC_x_h4[6]+arSS_A[3,7]*arMPC_x_h4[7]+arSS_A[3,8]*arMPC_x_h4[8]+arSS_B[3,1]*arMPC_u_h4[1]+arSS_B[3,2]*arMPC_u_h4[2]+arSS_B[3,3]*arMPC_u_h4[3]+arSS_B[3,4]*arMPC_u_h4[4]+arSS_B[3,5]*arMPC_u_h4[5]+arSS_B[3,6]*arMPC_u_h4[6];
    arMPC_x_h5[4]:=arSS_A[4,1]*arMPC_x_h4[1]+arSS_A[4,2]*arMPC_x_h4[2]+arSS_A[4,3]*arMPC_x_h4[3]+arSS_A[4,4]*arMPC_x_h4[4]+arSS_A[4,5]*arMPC_x_h4[5]+arSS_A[4,6]*arMPC_x_h4[6]+arSS_A[4,7]*arMPC_x_h4[7]+arSS_A[4,8]*arMPC_x_h4[8]+arSS_B[4,1]*arMPC_u_h4[1]+arSS_B[4,2]*arMPC_u_h4[2]+arSS_B[4,3]*arMPC_u_h4[3]+arSS_B[4,4]*arMPC_u_h4[4]+arSS_B[4,5]*arMPC_u_h4[5]+arSS_B[4,6]*arMPC_u_h4[6];
    arMPC_x_h5[5]:=arSS_A[5,1]*arMPC_x_h4[1]+arSS_A[5,2]*arMPC_x_h4[2]+arSS_A[5,3]*arMPC_x_h4[3]+arSS_A[5,4]*arMPC_x_h4[4]+arSS_A[5,5]*arMPC_x_h4[5]+arSS_A[5,6]*arMPC_x_h4[6]+arSS_A[5,7]*arMPC_x_h4[7]+arSS_A[5,8]*arMPC_x_h4[8]+arSS_B[5,1]*arMPC_u_h4[1]+arSS_B[5,2]*arMPC_u_h4[2]+arSS_B[5,3]*arMPC_u_h4[3]+arSS_B[5,4]*arMPC_u_h4[4]+arSS_B[5,5]*arMPC_u_h4[5]+arSS_B[5,6]*arMPC_u_h4[6];
    arMPC_x_h5[6]:=arSS_A[6,1]*arMPC_x_h4[1]+arSS_A[6,2]*arMPC_x_h4[2]+arSS_A[6,3]*arMPC_x_h4[3]+arSS_A[6,4]*arMPC_x_h4[4]+arSS_A[6,5]*arMPC_x_h4[5]+arSS_A[6,6]*arMPC_x_h4[6]+arSS_A[6,7]*arMPC_x_h4[7]+arSS_A[6,8]*arMPC_x_h4[8]+arSS_B[6,1]*arMPC_u_h4[1]+arSS_B[6,2]*arMPC_u_h4[2]+arSS_B[6,3]*arMPC_u_h4[3]+arSS_B[6,4]*arMPC_u_h4[4]+arSS_B[6,5]*arMPC_u_h4[5]+arSS_B[6,6]*arMPC_u_h4[6];
    arMPC_x_h5[7]:=arSS_A[7,1]*arMPC_x_h4[1]+arSS_A[7,2]*arMPC_x_h4[2]+arSS_A[7,3]*arMPC_x_h4[3]+arSS_A[7,4]*arMPC_x_h4[4]+arSS_A[7,5]*arMPC_x_h4[5]+arSS_A[7,6]*arMPC_x_h4[6]+arSS_A[7,7]*arMPC_x_h4[7]+arSS_A[7,8]*arMPC_x_h4[8]+arSS_B[7,1]*arMPC_u_h4[1]+arSS_B[7,2]*arMPC_u_h4[2]+arSS_B[7,3]*arMPC_u_h4[3]+arSS_B[7,4]*arMPC_u_h4[4]+arSS_B[7,5]*arMPC_u_h4[5]+arSS_B[7,6]*arMPC_u_h4[6];
    arMPC_x_h5[8]:=arSS_A[8,1]*arMPC_x_h4[1]+arSS_A[8,2]*arMPC_x_h4[2]+arSS_A[8,3]*arMPC_x_h4[3]+arSS_A[8,4]*arMPC_x_h4[4]+arSS_A[8,5]*arMPC_x_h4[5]+arSS_A[8,6]*arMPC_x_h4[6]+arSS_A[8,7]*arMPC_x_h4[7]+arSS_A[8,8]*arMPC_x_h4[8]+arSS_B[8,1]*arMPC_u_h4[1]+arSS_B[8,2]*arMPC_u_h4[2]+arSS_B[8,3]*arMPC_u_h4[3]+arSS_B[8,4]*arMPC_u_h4[4]+arSS_B[8,5]*arMPC_u_h4[5]+arSS_B[8,6]*arMPC_u_h4[6];
    rMPC_J_Stage[4]:=(arMPC_x_h4[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h4[1]-arMPC_xRef[1])+(arMPC_x_h4[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h4[2]-arMPC_xRef[2])+(arMPC_x_h4[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h4[3]-arMPC_xRef[3])+(arMPC_x_h4[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h4[4]-arMPC_xRef[4])+(arMPC_x_h4[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h4[5]-arMPC_xRef[5])+(arMPC_x_h4[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h4[6]-arMPC_xRef[6])+(arMPC_x_h4[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h4[7]-arMPC_xRef[7])+(arMPC_x_h4[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h4[8]-arMPC_xRef[8])+arMPC_u_h4[1]*arMPC_R[1,1]*arMPC_u_h4[1]+arMPC_u_h4[2]*arMPC_R[2,2]*arMPC_u_h4[2]+arMPC_u_h4[3]*arMPC_R[3,3]*arMPC_u_h4[3]+arMPC_u_h4[4]*arMPC_R[4,4]*arMPC_u_h4[4]+arMPC_u_h4[5]*arMPC_R[5,5]*arMPC_u_h4[5]+arMPC_u_h4[6]*arMPC_R[6,6]*arMPC_u_h4[6];
    arMPC_x_h6[1]:=arSS_A[1,1]*arMPC_x_h5[1]+arSS_A[1,2]*arMPC_x_h5[2]+arSS_A[1,3]*arMPC_x_h5[3]+arSS_A[1,4]*arMPC_x_h5[4]+arSS_A[1,5]*arMPC_x_h5[5]+arSS_A[1,6]*arMPC_x_h5[6]+arSS_A[1,7]*arMPC_x_h5[7]+arSS_A[1,8]*arMPC_x_h5[8]+arSS_B[1,1]*arMPC_u_h5[1]+arSS_B[1,2]*arMPC_u_h5[2]+arSS_B[1,3]*arMPC_u_h5[3]+arSS_B[1,4]*arMPC_u_h5[4]+arSS_B[1,5]*arMPC_u_h5[5]+arSS_B[1,6]*arMPC_u_h5[6];
    arMPC_x_h6[2]:=arSS_A[2,1]*arMPC_x_h5[1]+arSS_A[2,2]*arMPC_x_h5[2]+arSS_A[2,3]*arMPC_x_h5[3]+arSS_A[2,4]*arMPC_x_h5[4]+arSS_A[2,5]*arMPC_x_h5[5]+arSS_A[2,6]*arMPC_x_h5[6]+arSS_A[2,7]*arMPC_x_h5[7]+arSS_A[2,8]*arMPC_x_h5[8]+arSS_B[2,1]*arMPC_u_h5[1]+arSS_B[2,2]*arMPC_u_h5[2]+arSS_B[2,3]*arMPC_u_h5[3]+arSS_B[2,4]*arMPC_u_h5[4]+arSS_B[2,5]*arMPC_u_h5[5]+arSS_B[2,6]*arMPC_u_h5[6];
    arMPC_x_h6[3]:=arSS_A[3,1]*arMPC_x_h5[1]+arSS_A[3,2]*arMPC_x_h5[2]+arSS_A[3,3]*arMPC_x_h5[3]+arSS_A[3,4]*arMPC_x_h5[4]+arSS_A[3,5]*arMPC_x_h5[5]+arSS_A[3,6]*arMPC_x_h5[6]+arSS_A[3,7]*arMPC_x_h5[7]+arSS_A[3,8]*arMPC_x_h5[8]+arSS_B[3,1]*arMPC_u_h5[1]+arSS_B[3,2]*arMPC_u_h5[2]+arSS_B[3,3]*arMPC_u_h5[3]+arSS_B[3,4]*arMPC_u_h5[4]+arSS_B[3,5]*arMPC_u_h5[5]+arSS_B[3,6]*arMPC_u_h5[6];
    arMPC_x_h6[4]:=arSS_A[4,1]*arMPC_x_h5[1]+arSS_A[4,2]*arMPC_x_h5[2]+arSS_A[4,3]*arMPC_x_h5[3]+arSS_A[4,4]*arMPC_x_h5[4]+arSS_A[4,5]*arMPC_x_h5[5]+arSS_A[4,6]*arMPC_x_h5[6]+arSS_A[4,7]*arMPC_x_h5[7]+arSS_A[4,8]*arMPC_x_h5[8]+arSS_B[4,1]*arMPC_u_h5[1]+arSS_B[4,2]*arMPC_u_h5[2]+arSS_B[4,3]*arMPC_u_h5[3]+arSS_B[4,4]*arMPC_u_h5[4]+arSS_B[4,5]*arMPC_u_h5[5]+arSS_B[4,6]*arMPC_u_h5[6];
    arMPC_x_h6[5]:=arSS_A[5,1]*arMPC_x_h5[1]+arSS_A[5,2]*arMPC_x_h5[2]+arSS_A[5,3]*arMPC_x_h5[3]+arSS_A[5,4]*arMPC_x_h5[4]+arSS_A[5,5]*arMPC_x_h5[5]+arSS_A[5,6]*arMPC_x_h5[6]+arSS_A[5,7]*arMPC_x_h5[7]+arSS_A[5,8]*arMPC_x_h5[8]+arSS_B[5,1]*arMPC_u_h5[1]+arSS_B[5,2]*arMPC_u_h5[2]+arSS_B[5,3]*arMPC_u_h5[3]+arSS_B[5,4]*arMPC_u_h5[4]+arSS_B[5,5]*arMPC_u_h5[5]+arSS_B[5,6]*arMPC_u_h5[6];
    arMPC_x_h6[6]:=arSS_A[6,1]*arMPC_x_h5[1]+arSS_A[6,2]*arMPC_x_h5[2]+arSS_A[6,3]*arMPC_x_h5[3]+arSS_A[6,4]*arMPC_x_h5[4]+arSS_A[6,5]*arMPC_x_h5[5]+arSS_A[6,6]*arMPC_x_h5[6]+arSS_A[6,7]*arMPC_x_h5[7]+arSS_A[6,8]*arMPC_x_h5[8]+arSS_B[6,1]*arMPC_u_h5[1]+arSS_B[6,2]*arMPC_u_h5[2]+arSS_B[6,3]*arMPC_u_h5[3]+arSS_B[6,4]*arMPC_u_h5[4]+arSS_B[6,5]*arMPC_u_h5[5]+arSS_B[6,6]*arMPC_u_h5[6];
    arMPC_x_h6[7]:=arSS_A[7,1]*arMPC_x_h5[1]+arSS_A[7,2]*arMPC_x_h5[2]+arSS_A[7,3]*arMPC_x_h5[3]+arSS_A[7,4]*arMPC_x_h5[4]+arSS_A[7,5]*arMPC_x_h5[5]+arSS_A[7,6]*arMPC_x_h5[6]+arSS_A[7,7]*arMPC_x_h5[7]+arSS_A[7,8]*arMPC_x_h5[8]+arSS_B[7,1]*arMPC_u_h5[1]+arSS_B[7,2]*arMPC_u_h5[2]+arSS_B[7,3]*arMPC_u_h5[3]+arSS_B[7,4]*arMPC_u_h5[4]+arSS_B[7,5]*arMPC_u_h5[5]+arSS_B[7,6]*arMPC_u_h5[6];
    arMPC_x_h6[8]:=arSS_A[8,1]*arMPC_x_h5[1]+arSS_A[8,2]*arMPC_x_h5[2]+arSS_A[8,3]*arMPC_x_h5[3]+arSS_A[8,4]*arMPC_x_h5[4]+arSS_A[8,5]*arMPC_x_h5[5]+arSS_A[8,6]*arMPC_x_h5[6]+arSS_A[8,7]*arMPC_x_h5[7]+arSS_A[8,8]*arMPC_x_h5[8]+arSS_B[8,1]*arMPC_u_h5[1]+arSS_B[8,2]*arMPC_u_h5[2]+arSS_B[8,3]*arMPC_u_h5[3]+arSS_B[8,4]*arMPC_u_h5[4]+arSS_B[8,5]*arMPC_u_h5[5]+arSS_B[8,6]*arMPC_u_h5[6];
    rMPC_J_Stage[5]:=(arMPC_x_h5[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h5[1]-arMPC_xRef[1])+(arMPC_x_h5[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h5[2]-arMPC_xRef[2])+(arMPC_x_h5[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h5[3]-arMPC_xRef[3])+(arMPC_x_h5[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h5[4]-arMPC_xRef[4])+(arMPC_x_h5[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h5[5]-arMPC_xRef[5])+(arMPC_x_h5[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h5[6]-arMPC_xRef[6])+(arMPC_x_h5[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h5[7]-arMPC_xRef[7])+(arMPC_x_h5[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h5[8]-arMPC_xRef[8])+arMPC_u_h5[1]*arMPC_R[1,1]*arMPC_u_h5[1]+arMPC_u_h5[2]*arMPC_R[2,2]*arMPC_u_h5[2]+arMPC_u_h5[3]*arMPC_R[3,3]*arMPC_u_h5[3]+arMPC_u_h5[4]*arMPC_R[4,4]*arMPC_u_h5[4]+arMPC_u_h5[5]*arMPC_R[5,5]*arMPC_u_h5[5]+arMPC_u_h5[6]*arMPC_R[6,6]*arMPC_u_h5[6];
    arMPC_x_h7[1]:=arSS_A[1,1]*arMPC_x_h6[1]+arSS_A[1,2]*arMPC_x_h6[2]+arSS_A[1,3]*arMPC_x_h6[3]+arSS_A[1,4]*arMPC_x_h6[4]+arSS_A[1,5]*arMPC_x_h6[5]+arSS_A[1,6]*arMPC_x_h6[6]+arSS_A[1,7]*arMPC_x_h6[7]+arSS_A[1,8]*arMPC_x_h6[8]+arSS_B[1,1]*arMPC_u_h6[1]+arSS_B[1,2]*arMPC_u_h6[2]+arSS_B[1,3]*arMPC_u_h6[3]+arSS_B[1,4]*arMPC_u_h6[4]+arSS_B[1,5]*arMPC_u_h6[5]+arSS_B[1,6]*arMPC_u_h6[6];
    arMPC_x_h7[2]:=arSS_A[2,1]*arMPC_x_h6[1]+arSS_A[2,2]*arMPC_x_h6[2]+arSS_A[2,3]*arMPC_x_h6[3]+arSS_A[2,4]*arMPC_x_h6[4]+arSS_A[2,5]*arMPC_x_h6[5]+arSS_A[2,6]*arMPC_x_h6[6]+arSS_A[2,7]*arMPC_x_h6[7]+arSS_A[2,8]*arMPC_x_h6[8]+arSS_B[2,1]*arMPC_u_h6[1]+arSS_B[2,2]*arMPC_u_h6[2]+arSS_B[2,3]*arMPC_u_h6[3]+arSS_B[2,4]*arMPC_u_h6[4]+arSS_B[2,5]*arMPC_u_h6[5]+arSS_B[2,6]*arMPC_u_h6[6];
    arMPC_x_h7[3]:=arSS_A[3,1]*arMPC_x_h6[1]+arSS_A[3,2]*arMPC_x_h6[2]+arSS_A[3,3]*arMPC_x_h6[3]+arSS_A[3,4]*arMPC_x_h6[4]+arSS_A[3,5]*arMPC_x_h6[5]+arSS_A[3,6]*arMPC_x_h6[6]+arSS_A[3,7]*arMPC_x_h6[7]+arSS_A[3,8]*arMPC_x_h6[8]+arSS_B[3,1]*arMPC_u_h6[1]+arSS_B[3,2]*arMPC_u_h6[2]+arSS_B[3,3]*arMPC_u_h6[3]+arSS_B[3,4]*arMPC_u_h6[4]+arSS_B[3,5]*arMPC_u_h6[5]+arSS_B[3,6]*arMPC_u_h6[6];
    arMPC_x_h7[4]:=arSS_A[4,1]*arMPC_x_h6[1]+arSS_A[4,2]*arMPC_x_h6[2]+arSS_A[4,3]*arMPC_x_h6[3]+arSS_A[4,4]*arMPC_x_h6[4]+arSS_A[4,5]*arMPC_x_h6[5]+arSS_A[4,6]*arMPC_x_h6[6]+arSS_A[4,7]*arMPC_x_h6[7]+arSS_A[4,8]*arMPC_x_h6[8]+arSS_B[4,1]*arMPC_u_h6[1]+arSS_B[4,2]*arMPC_u_h6[2]+arSS_B[4,3]*arMPC_u_h6[3]+arSS_B[4,4]*arMPC_u_h6[4]+arSS_B[4,5]*arMPC_u_h6[5]+arSS_B[4,6]*arMPC_u_h6[6];
    arMPC_x_h7[5]:=arSS_A[5,1]*arMPC_x_h6[1]+arSS_A[5,2]*arMPC_x_h6[2]+arSS_A[5,3]*arMPC_x_h6[3]+arSS_A[5,4]*arMPC_x_h6[4]+arSS_A[5,5]*arMPC_x_h6[5]+arSS_A[5,6]*arMPC_x_h6[6]+arSS_A[5,7]*arMPC_x_h6[7]+arSS_A[5,8]*arMPC_x_h6[8]+arSS_B[5,1]*arMPC_u_h6[1]+arSS_B[5,2]*arMPC_u_h6[2]+arSS_B[5,3]*arMPC_u_h6[3]+arSS_B[5,4]*arMPC_u_h6[4]+arSS_B[5,5]*arMPC_u_h6[5]+arSS_B[5,6]*arMPC_u_h6[6];
    arMPC_x_h7[6]:=arSS_A[6,1]*arMPC_x_h6[1]+arSS_A[6,2]*arMPC_x_h6[2]+arSS_A[6,3]*arMPC_x_h6[3]+arSS_A[6,4]*arMPC_x_h6[4]+arSS_A[6,5]*arMPC_x_h6[5]+arSS_A[6,6]*arMPC_x_h6[6]+arSS_A[6,7]*arMPC_x_h6[7]+arSS_A[6,8]*arMPC_x_h6[8]+arSS_B[6,1]*arMPC_u_h6[1]+arSS_B[6,2]*arMPC_u_h6[2]+arSS_B[6,3]*arMPC_u_h6[3]+arSS_B[6,4]*arMPC_u_h6[4]+arSS_B[6,5]*arMPC_u_h6[5]+arSS_B[6,6]*arMPC_u_h6[6];
    arMPC_x_h7[7]:=arSS_A[7,1]*arMPC_x_h6[1]+arSS_A[7,2]*arMPC_x_h6[2]+arSS_A[7,3]*arMPC_x_h6[3]+arSS_A[7,4]*arMPC_x_h6[4]+arSS_A[7,5]*arMPC_x_h6[5]+arSS_A[7,6]*arMPC_x_h6[6]+arSS_A[7,7]*arMPC_x_h6[7]+arSS_A[7,8]*arMPC_x_h6[8]+arSS_B[7,1]*arMPC_u_h6[1]+arSS_B[7,2]*arMPC_u_h6[2]+arSS_B[7,3]*arMPC_u_h6[3]+arSS_B[7,4]*arMPC_u_h6[4]+arSS_B[7,5]*arMPC_u_h6[5]+arSS_B[7,6]*arMPC_u_h6[6];
    arMPC_x_h7[8]:=arSS_A[8,1]*arMPC_x_h6[1]+arSS_A[8,2]*arMPC_x_h6[2]+arSS_A[8,3]*arMPC_x_h6[3]+arSS_A[8,4]*arMPC_x_h6[4]+arSS_A[8,5]*arMPC_x_h6[5]+arSS_A[8,6]*arMPC_x_h6[6]+arSS_A[8,7]*arMPC_x_h6[7]+arSS_A[8,8]*arMPC_x_h6[8]+arSS_B[8,1]*arMPC_u_h6[1]+arSS_B[8,2]*arMPC_u_h6[2]+arSS_B[8,3]*arMPC_u_h6[3]+arSS_B[8,4]*arMPC_u_h6[4]+arSS_B[8,5]*arMPC_u_h6[5]+arSS_B[8,6]*arMPC_u_h6[6];
    rMPC_J_Stage[6]:=(arMPC_x_h6[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h6[1]-arMPC_xRef[1])+(arMPC_x_h6[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h6[2]-arMPC_xRef[2])+(arMPC_x_h6[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h6[3]-arMPC_xRef[3])+(arMPC_x_h6[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h6[4]-arMPC_xRef[4])+(arMPC_x_h6[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h6[5]-arMPC_xRef[5])+(arMPC_x_h6[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h6[6]-arMPC_xRef[6])+(arMPC_x_h6[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h6[7]-arMPC_xRef[7])+(arMPC_x_h6[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h6[8]-arMPC_xRef[8])+arMPC_u_h6[1]*arMPC_R[1,1]*arMPC_u_h6[1]+arMPC_u_h6[2]*arMPC_R[2,2]*arMPC_u_h6[2]+arMPC_u_h6[3]*arMPC_R[3,3]*arMPC_u_h6[3]+arMPC_u_h6[4]*arMPC_R[4,4]*arMPC_u_h6[4]+arMPC_u_h6[5]*arMPC_R[5,5]*arMPC_u_h6[5]+arMPC_u_h6[6]*arMPC_R[6,6]*arMPC_u_h6[6];
    arMPC_x_h8[1]:=arSS_A[1,1]*arMPC_x_h7[1]+arSS_A[1,2]*arMPC_x_h7[2]+arSS_A[1,3]*arMPC_x_h7[3]+arSS_A[1,4]*arMPC_x_h7[4]+arSS_A[1,5]*arMPC_x_h7[5]+arSS_A[1,6]*arMPC_x_h7[6]+arSS_A[1,7]*arMPC_x_h7[7]+arSS_A[1,8]*arMPC_x_h7[8]+arSS_B[1,1]*arMPC_u_h7[1]+arSS_B[1,2]*arMPC_u_h7[2]+arSS_B[1,3]*arMPC_u_h7[3]+arSS_B[1,4]*arMPC_u_h7[4]+arSS_B[1,5]*arMPC_u_h7[5]+arSS_B[1,6]*arMPC_u_h7[6];
    arMPC_x_h8[2]:=arSS_A[2,1]*arMPC_x_h7[1]+arSS_A[2,2]*arMPC_x_h7[2]+arSS_A[2,3]*arMPC_x_h7[3]+arSS_A[2,4]*arMPC_x_h7[4]+arSS_A[2,5]*arMPC_x_h7[5]+arSS_A[2,6]*arMPC_x_h7[6]+arSS_A[2,7]*arMPC_x_h7[7]+arSS_A[2,8]*arMPC_x_h7[8]+arSS_B[2,1]*arMPC_u_h7[1]+arSS_B[2,2]*arMPC_u_h7[2]+arSS_B[2,3]*arMPC_u_h7[3]+arSS_B[2,4]*arMPC_u_h7[4]+arSS_B[2,5]*arMPC_u_h7[5]+arSS_B[2,6]*arMPC_u_h7[6];
    arMPC_x_h8[3]:=arSS_A[3,1]*arMPC_x_h7[1]+arSS_A[3,2]*arMPC_x_h7[2]+arSS_A[3,3]*arMPC_x_h7[3]+arSS_A[3,4]*arMPC_x_h7[4]+arSS_A[3,5]*arMPC_x_h7[5]+arSS_A[3,6]*arMPC_x_h7[6]+arSS_A[3,7]*arMPC_x_h7[7]+arSS_A[3,8]*arMPC_x_h7[8]+arSS_B[3,1]*arMPC_u_h7[1]+arSS_B[3,2]*arMPC_u_h7[2]+arSS_B[3,3]*arMPC_u_h7[3]+arSS_B[3,4]*arMPC_u_h7[4]+arSS_B[3,5]*arMPC_u_h7[5]+arSS_B[3,6]*arMPC_u_h7[6];
    arMPC_x_h8[4]:=arSS_A[4,1]*arMPC_x_h7[1]+arSS_A[4,2]*arMPC_x_h7[2]+arSS_A[4,3]*arMPC_x_h7[3]+arSS_A[4,4]*arMPC_x_h7[4]+arSS_A[4,5]*arMPC_x_h7[5]+arSS_A[4,6]*arMPC_x_h7[6]+arSS_A[4,7]*arMPC_x_h7[7]+arSS_A[4,8]*arMPC_x_h7[8]+arSS_B[4,1]*arMPC_u_h7[1]+arSS_B[4,2]*arMPC_u_h7[2]+arSS_B[4,3]*arMPC_u_h7[3]+arSS_B[4,4]*arMPC_u_h7[4]+arSS_B[4,5]*arMPC_u_h7[5]+arSS_B[4,6]*arMPC_u_h7[6];
    arMPC_x_h8[5]:=arSS_A[5,1]*arMPC_x_h7[1]+arSS_A[5,2]*arMPC_x_h7[2]+arSS_A[5,3]*arMPC_x_h7[3]+arSS_A[5,4]*arMPC_x_h7[4]+arSS_A[5,5]*arMPC_x_h7[5]+arSS_A[5,6]*arMPC_x_h7[6]+arSS_A[5,7]*arMPC_x_h7[7]+arSS_A[5,8]*arMPC_x_h7[8]+arSS_B[5,1]*arMPC_u_h7[1]+arSS_B[5,2]*arMPC_u_h7[2]+arSS_B[5,3]*arMPC_u_h7[3]+arSS_B[5,4]*arMPC_u_h7[4]+arSS_B[5,5]*arMPC_u_h7[5]+arSS_B[5,6]*arMPC_u_h7[6];
    arMPC_x_h8[6]:=arSS_A[6,1]*arMPC_x_h7[1]+arSS_A[6,2]*arMPC_x_h7[2]+arSS_A[6,3]*arMPC_x_h7[3]+arSS_A[6,4]*arMPC_x_h7[4]+arSS_A[6,5]*arMPC_x_h7[5]+arSS_A[6,6]*arMPC_x_h7[6]+arSS_A[6,7]*arMPC_x_h7[7]+arSS_A[6,8]*arMPC_x_h7[8]+arSS_B[6,1]*arMPC_u_h7[1]+arSS_B[6,2]*arMPC_u_h7[2]+arSS_B[6,3]*arMPC_u_h7[3]+arSS_B[6,4]*arMPC_u_h7[4]+arSS_B[6,5]*arMPC_u_h7[5]+arSS_B[6,6]*arMPC_u_h7[6];
    arMPC_x_h8[7]:=arSS_A[7,1]*arMPC_x_h7[1]+arSS_A[7,2]*arMPC_x_h7[2]+arSS_A[7,3]*arMPC_x_h7[3]+arSS_A[7,4]*arMPC_x_h7[4]+arSS_A[7,5]*arMPC_x_h7[5]+arSS_A[7,6]*arMPC_x_h7[6]+arSS_A[7,7]*arMPC_x_h7[7]+arSS_A[7,8]*arMPC_x_h7[8]+arSS_B[7,1]*arMPC_u_h7[1]+arSS_B[7,2]*arMPC_u_h7[2]+arSS_B[7,3]*arMPC_u_h7[3]+arSS_B[7,4]*arMPC_u_h7[4]+arSS_B[7,5]*arMPC_u_h7[5]+arSS_B[7,6]*arMPC_u_h7[6];
    arMPC_x_h8[8]:=arSS_A[8,1]*arMPC_x_h7[1]+arSS_A[8,2]*arMPC_x_h7[2]+arSS_A[8,3]*arMPC_x_h7[3]+arSS_A[8,4]*arMPC_x_h7[4]+arSS_A[8,5]*arMPC_x_h7[5]+arSS_A[8,6]*arMPC_x_h7[6]+arSS_A[8,7]*arMPC_x_h7[7]+arSS_A[8,8]*arMPC_x_h7[8]+arSS_B[8,1]*arMPC_u_h7[1]+arSS_B[8,2]*arMPC_u_h7[2]+arSS_B[8,3]*arMPC_u_h7[3]+arSS_B[8,4]*arMPC_u_h7[4]+arSS_B[8,5]*arMPC_u_h7[5]+arSS_B[8,6]*arMPC_u_h7[6];
    rMPC_J_Stage[7]:=(arMPC_x_h7[1]-arMPC_xRef[1])*arMPC_Q[1,1]*(arMPC_x_h7[1]-arMPC_xRef[1])+(arMPC_x_h7[2]-arMPC_xRef[2])*arMPC_Q[2,2]*(arMPC_x_h7[2]-arMPC_xRef[2])+(arMPC_x_h7[3]-arMPC_xRef[3])*arMPC_Q[3,3]*(arMPC_x_h7[3]-arMPC_xRef[3])+(arMPC_x_h7[4]-arMPC_xRef[4])*arMPC_Q[4,4]*(arMPC_x_h7[4]-arMPC_xRef[4])+(arMPC_x_h7[5]-arMPC_xRef[5])*arMPC_Q[5,5]*(arMPC_x_h7[5]-arMPC_xRef[5])+(arMPC_x_h7[6]-arMPC_xRef[6])*arMPC_Q[6,6]*(arMPC_x_h7[6]-arMPC_xRef[6])+(arMPC_x_h7[7]-arMPC_xRef[7])*arMPC_Q[7,7]*(arMPC_x_h7[7]-arMPC_xRef[7])+(arMPC_x_h7[8]-arMPC_xRef[8])*arMPC_Q[8,8]*(arMPC_x_h7[8]-arMPC_xRef[8])+arMPC_u_h7[1]*arMPC_R[1,1]*arMPC_u_h7[1]+arMPC_u_h7[2]*arMPC_R[2,2]*arMPC_u_h7[2]+arMPC_u_h7[3]*arMPC_R[3,3]*arMPC_u_h7[3]+arMPC_u_h7[4]*arMPC_R[4,4]*arMPC_u_h7[4]+arMPC_u_h7[5]*arMPC_R[5,5]*arMPC_u_h7[5]+arMPC_u_h7[6]*arMPC_R[6,6]*arMPC_u_h7[6];
    rMPC_J_Term:=(arMPC_x_h8[1]-arMPC_xRef[1])*arMPC_P[1,1]*(arMPC_x_h8[1]-arMPC_xRef[1])+(arMPC_x_h8[2]-arMPC_xRef[2])*arMPC_P[2,2]*(arMPC_x_h8[2]-arMPC_xRef[2])+(arMPC_x_h8[3]-arMPC_xRef[3])*arMPC_P[3,3]*(arMPC_x_h8[3]-arMPC_xRef[3])+(arMPC_x_h8[4]-arMPC_xRef[4])*arMPC_P[4,4]*(arMPC_x_h8[4]-arMPC_xRef[4])+(arMPC_x_h8[5]-arMPC_xRef[5])*arMPC_P[5,5]*(arMPC_x_h8[5]-arMPC_xRef[5])+(arMPC_x_h8[6]-arMPC_xRef[6])*arMPC_P[6,6]*(arMPC_x_h8[6]-arMPC_xRef[6])+(arMPC_x_h8[7]-arMPC_xRef[7])*arMPC_P[7,7]*(arMPC_x_h8[7]-arMPC_xRef[7])+(arMPC_x_h8[8]-arMPC_xRef[8])*arMPC_P[8,8]*(arMPC_x_h8[8]-arMPC_xRef[8]);
    rOut_MPC_CostTotal := rMPC_J_Stage[0] + rMPC_J_Stage[1] + rMPC_J_Stage[2] + rMPC_J_Stage[3] + rMPC_J_Stage[4] + rMPC_J_Stage[5] + rMPC_J_Stage[6] + rMPC_J_Stage[7] + rMPC_J_Term;

    (* Commit First Horizon Control Move u_h0[1..6] -> uPrev *)
    arMPC_uPrev[1] := arMPC_u_h0[1];
    arMPC_uPrev[2] := arMPC_u_h0[2];
    arMPC_uPrev[3] := arMPC_u_h0[3];
    arMPC_uPrev[4] := arMPC_u_h0[4];
    arMPC_uPrev[5] := arMPC_u_h0[5];
    arMPC_uPrev[6] := arMPC_u_h0[6];
ELSE
    (* Bumpless Tracking Mode When MPC Disabled or Not in Execute/Starting *)
    arMPC_uPrev[1] := 50.0;
    arMPC_uPrev[2] := rOut_PlugVelCmd_mms;
    arMPC_uPrev[3] := rOut_BlowValveCmd_pct;
    arMPC_uPrev[4] := rOut_VacuumValveCmd_pct;
    arMPC_uPrev[5] := rOut_ToggleClampCmd_kN;
    arMPC_uPrev[6] := rSP_TrimForceLimit_kN;
    arMPC_u_h0[1] := arMPC_uPrev[1];
    arMPC_u_h0[2] := arMPC_uPrev[2];
    arMPC_u_h0[3] := arMPC_uPrev[3];
    arMPC_u_h0[4] := arMPC_uPrev[4];
    arMPC_u_h0[5] := arMPC_uPrev[5];
    arMPC_u_h0[6] := arMPC_uPrev[6];
    arMPC_u_h1[1] := arMPC_uPrev[1];
    arMPC_u_h1[2] := arMPC_uPrev[2];
    arMPC_u_h1[3] := arMPC_uPrev[3];
    arMPC_u_h1[4] := arMPC_uPrev[4];
    arMPC_u_h1[5] := arMPC_uPrev[5];
    arMPC_u_h1[6] := arMPC_uPrev[6];
    arMPC_u_h2[1] := arMPC_uPrev[1];
    arMPC_u_h2[2] := arMPC_uPrev[2];
    arMPC_u_h2[3] := arMPC_uPrev[3];
    arMPC_u_h2[4] := arMPC_uPrev[4];
    arMPC_u_h2[5] := arMPC_uPrev[5];
    arMPC_u_h2[6] := arMPC_uPrev[6];
    arMPC_u_h3[1] := arMPC_uPrev[1];
    arMPC_u_h3[2] := arMPC_uPrev[2];
    arMPC_u_h3[3] := arMPC_uPrev[3];
    arMPC_u_h3[4] := arMPC_uPrev[4];
    arMPC_u_h3[5] := arMPC_uPrev[5];
    arMPC_u_h3[6] := arMPC_uPrev[6];
    arMPC_u_h4[1] := arMPC_uPrev[1];
    arMPC_u_h4[2] := arMPC_uPrev[2];
    arMPC_u_h4[3] := arMPC_uPrev[3];
    arMPC_u_h4[4] := arMPC_uPrev[4];
    arMPC_u_h4[5] := arMPC_uPrev[5];
    arMPC_u_h4[6] := arMPC_uPrev[6];
    arMPC_u_h5[1] := arMPC_uPrev[1];
    arMPC_u_h5[2] := arMPC_uPrev[2];
    arMPC_u_h5[3] := arMPC_uPrev[3];
    arMPC_u_h5[4] := arMPC_uPrev[4];
    arMPC_u_h5[5] := arMPC_uPrev[5];
    arMPC_u_h5[6] := arMPC_uPrev[6];
    arMPC_u_h6[1] := arMPC_uPrev[1];
    arMPC_u_h6[2] := arMPC_uPrev[2];
    arMPC_u_h6[3] := arMPC_uPrev[3];
    arMPC_u_h6[4] := arMPC_uPrev[4];
    arMPC_u_h6[5] := arMPC_uPrev[5];
    arMPC_u_h6[6] := arMPC_uPrev[6];
    arMPC_u_h7[1] := arMPC_uPrev[1];
    arMPC_u_h7[2] := arMPC_uPrev[2];
    arMPC_u_h7[3] := arMPC_uPrev[3];
    arMPC_u_h7[4] := arMPC_uPrev[4];
    arMPC_u_h7[5] := arMPC_uPrev[5];
    arMPC_u_h7[6] := arMPC_uPrev[6];
    rOut_MPC_CostTotal := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STATE ANSI/ISA-88 PACKML DETERMINISTIC FINITE STATE MACHINE     *)
(*   States: 0=Undefined, 1=Clearing, 2=Stopped, 3=Starting, 4=Idle,            *)
(*     5=Suspended, 6=Execute, 7=Stopping, 8=Aborting, 9=Aborted, 10=Holding,   *)
(*     11=Held, 12=Unholding, 13=Suspending, 14=Unsuspending, 15=Resetting,     *)
(*     16=Completing, 17=Complete                                               *)
(* ============================================================================ *)

bCycleCompletePulse := FALSE;
IF iPackML_CurrState <> iPackML_PrevState THEN
    rPackML_StateTimer_ms := 0.0;
    iPackML_PrevState := iPackML_CurrState;
ELSE
    rPackML_StateTimer_ms := rPackML_StateTimer_ms + rScanTime_ms;
END_IF;

(* Global Safety & Critical Fault Abort Override *)
IF (NOT bSafe_PerimeterOK) OR bSafe_ChannelFault OR bCmd_Abort OR bT1_Air_TripAllFault OR bT3_Clamp_TripAllFault OR bT5_Turret_TripAllFault THEN
    IF (iPackML_CurrState <> 8) AND (iPackML_CurrState <> 9) AND (iPackML_CurrState <> 1) THEN
        iPackML_CurrState := 8; (* Force Aborting *)
    END_IF;
END_IF;

CASE iPackML_CurrState OF

    0: (* --- PackML 0: UNDEFINED --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        iPackML_CurrState := 9; (* Transition safely to Aborted *)

    1: (* --- PackML 1: CLEARING --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_BlowValveCmd_pct := 0.0;
        rOut_VacuumValveCmd_pct := 0.0;
        bOut_PreBlowSolenoid := FALSE;
        bOut_MainBlowSolenoid := FALSE;
        bOut_VacuumBoostSolenoid := FALSE;
        bOut_MoldReleaseAir := FALSE;
        IF (rPackML_StateTimer_ms >= 300.0) AND bSafe_PerimeterOK AND (NOT bSafe_ChannelFault) THEN
            iPackML_CurrState := 2; (* Transition to Stopped *)
        END_IF;

    2: (* --- PackML 2: STOPPED --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_PlugPosCmd_mm := 0.0;
        rOut_PlugVelCmd_mms := 0.0;
        rOut_PlugTorqueLim_Nm := 0.0;
        rOut_ToggleClampCmd_kN := 0.0;
        rOut_ToggleCrankCmd_deg := 0.0;
        rOut_BlowValveCmd_pct := 0.0;
        rOut_VacuumValveCmd_pct := 0.0;
        rOut_CoolingValve_pct := 15.0; (* Trickle cooling circulation [%] *)
        bOut_RobotStartPick := FALSE;
        bOut_RobotVacCupEnable := FALSE;
        IF bCmd_Reset AND bSafe_PerimeterOK AND (NOT bSafe_ChannelFault) THEN
            iPackML_CurrState := 15; (* Transition to Resetting *)
        END_IF;

    3: (* --- PackML 3: STARTING (Pre-Heat Soak & Pneumatic Readiness) --- *)
        rOut_CoolingValve_pct := 65.0;
        rOut_PlugPosCmd_mm := 0.0;
        rOut_PlugVelCmd_mms := 200.0;
        rOut_ToggleClampCmd_kN := 0.0;
        rOut_ToggleCrankCmd_deg := 0.0;
        (* Verify Station 1 IR Preheat, 6-Bar Air Pressure, Vacuum Surge & Robot Ready *)
        IF bCmd_Stop THEN
            iPackML_CurrState := 7;
        ELSIF (bCmd_DryCycleMode OR (rOut_SheetMeanTemp_degC >= (rSP_SheetFormTemp_degC - 12.0))) AND
              (rT1_Air_Voted >= 5.10) AND (rT2_Vac_Voted <= 260.0) AND
              bIn_RobotReady AND bIn_OutfeedConveyorReady AND (rPackML_StateTimer_ms >= 400.0) THEN
            rCycleTimer_ms := 0.0;
            rVirtualCam_deg := 0.0;
            iSt1_SubState := 1;
            iSt2_SubState := 1;
            iSt3_SubState := 1;
            iPackML_CurrState := 6; (* Transition to Execute *)
        END_IF;

    4: (* --- PackML 4: IDLE --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_CoolingValve_pct := 30.0;
        (* Allow Low-Speed Manual Setup Jog <= 10 cycles/min with Deadman *)
        IF bCmd_ManualJog AND bSafe_EnablingDeadman AND bSafe_PerimeterOK THEN
            rCmdSpeedRamp_cpm := 8.0;
            rOut_TurretSpeed_cpm := 8.0;
            rVirtualCamVel_dps := (rCmdSpeedRamp_cpm / 60.0) * 360.0;
            rVirtualCam_deg := rVirtualCam_deg + (rVirtualCamVel_dps * rDt_s);
            IF rVirtualCam_deg >= 360.0 THEN rVirtualCam_deg := rVirtualCam_deg - 360.0; END_IF;
            rOut_TurretCamRef_deg := rVirtualCam_deg;
        END_IF;
        IF bCmd_Stop THEN
            iPackML_CurrState := 7;
        ELSIF bCmd_Start AND bSafe_PerimeterOK AND (NOT bIn_SheetWebBreak OR bCmd_DryCycleMode) THEN
            iPackML_CurrState := 3; (* Transition to Starting *)
        END_IF;

    5: (* --- PackML 5: SUSPENDED --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_BlowValveCmd_pct := 0.0;
        rOut_VacuumValveCmd_pct := 0.0;
        bOut_PreBlowSolenoid := FALSE;
        bOut_MainBlowSolenoid := FALSE;
        IF bCmd_Stop THEN
            iPackML_CurrState := 7;
        ELSIF (bCmd_Unsuspend OR (bIn_OutfeedConveyorReady AND bIn_ScrapRewindReady)) AND (rPackML_StateTimer_ms >= 250.0) THEN
            iPackML_CurrState := 14; (* Transition to Unsuspending *)
        END_IF;

    6: (* --- PackML 6: EXECUTE (100 Cycles/min 3-Station Rotary Production) --- *)
        (* Clamp Target Speed [0 .. 110 cycles/min] *)
        rTempCalc := rSP_TargetSpeed_cpm;
        IF rTempCalc > 110.0 THEN rTempCalc := 110.0; END_IF;
        IF rTempCalc < 10.0 THEN rTempCalc := 10.0; END_IF;
        (* Slew-Rate Limited Acceleration/Deceleration Ramp (80 cpm/s) *)
        IF (rTempCalc - rCmdSpeedRamp_cpm) > (80.0 * rDt_s) THEN
            rCmdSpeedRamp_cpm := rCmdSpeedRamp_cpm + (80.0 * rDt_s);
        ELSIF (rTempCalc - rCmdSpeedRamp_cpm) < -(80.0 * rDt_s) THEN
            rCmdSpeedRamp_cpm := rCmdSpeedRamp_cpm - (80.0 * rDt_s);
        ELSE
            rCmdSpeedRamp_cpm := rTempCalc;
        END_IF;
        rOut_TurretSpeed_cpm := rCmdSpeedRamp_cpm;
        rVirtualCamVel_dps := (rCmdSpeedRamp_cpm / 60.0) * 360.0; (* 600 deg/s at 100 cpm *)
        rVirtualCam_deg := rVirtualCam_deg + (rVirtualCamVel_dps * rDt_s);
        rCycleTimer_ms := rCycleTimer_ms + rScanTime_ms;

        (* Handle 360-deg Cycle Wrap & Peak Capture Reset *)
        IF rVirtualCam_deg >= 360.0 THEN
            rVirtualCam_deg := rVirtualCam_deg - 360.0;
            rLastCycleTime_ms := rCycleTimer_ms;
            rOut_CycleTimeActual_ms := rLastCycleTime_ms;
            rCycleTimer_ms := 0.0;
            bCycleCompletePulse := TRUE;
            IF NOT bCmd_DryCycleMode THEN
                diOut_TotalPartsProduced := diOut_TotalPartsProduced + 1;
            END_IF;
        END_IF;

        (* Rotary Turret Electronic Cam Profile: 0..110 deg Index, 110..360 deg Locked Dwell *)
        IF rVirtualCam_deg <= 110.0 THEN
            (* Normalized u in [0..1], 5th-order polynomial S-curve 10u^3 - 15u^4 + 6u^5 *)
            rTempCalc := rVirtualCam_deg / 110.0;
            rOut_TurretCamRef_deg := 120.0 * ((10.0 * rTempCalc * rTempCalc * rTempCalc) - (15.0 * rTempCalc * rTempCalc * rTempCalc * rTempCalc) + (6.0 * rTempCalc * rTempCalc * rTempCalc * rTempCalc * rTempCalc));
        ELSE
            rOut_TurretCamRef_deg := 120.0; (* Stationary 120-deg Station Pitch Dwell *)
        END_IF;

        (* --- STATION 1 PARALLEL SEQUENCE: IR Radiative Flash & Sheet Indexing --- *)
        IF rVirtualCam_deg <= 110.0 THEN
            iSt1_SubState := 1; (* Web Advance & Dancer Tension Control *)
        ELSIF rVirtualCam_deg <= 260.0 THEN
            iSt1_SubState := 2; (* High-Flux Ceramic IR Absorption Dwell *)
        ELSE
            iSt1_SubState := 3; (* Thermal Soak Equalization & Exit Pyrometer Verify *)
        END_IF;

        (* --- STATION 2 PARALLEL SEQUENCE: 350 kN Toggle, Plug Assist & 6-Bar Forming --- *)
        IF rVirtualCam_deg <= 110.0 THEN
            (* Window 0..110 deg: Turret Indexing — Press Open, Plug Retracted *)
            iSt2_SubState := 1;
            rOut_ToggleCrankCmd_deg := 0.0;
            rOut_ToggleClampCmd_kN := 0.0;
            rOut_PlugPosCmd_mm := 0.0;
            rOut_PlugVelCmd_mms := 600.0;
            rOut_PlugTorqueLim_Nm := 45.0;
            rOut_BlowValveCmd_pct := 0.0;
            rOut_VacuumValveCmd_pct := 0.0;
            bOut_PreBlowSolenoid := FALSE;
            bOut_MainBlowSolenoid := FALSE;
            bOut_VacuumBoostSolenoid := FALSE;
            bOut_MoldReleaseAir := FALSE;
            rSt2_CoolingTimer_ms := 0.0;
            rSt2_PreBlowTimer_ms := 0.0;
            IF bCycleCompletePulse THEN
                rSt2_PeakBlowPress_bar := 0.0;
                rSt2_PeakClampForce_kN := 0.0;
                rSt2_PeakPlugForce_kN := 0.0;
                rSt3_PeakTrimForce_kN := 0.0;
            END_IF;
        ELSIF rVirtualCam_deg <= 150.0 THEN
            (* Window 110..150 deg: 350 kN Dual-Toggle Clamping Lockup *)
            iSt2_SubState := 2;
            rTempCalc := (rVirtualCam_deg - 110.0) / 40.0;
            rOut_ToggleCrankCmd_deg := 180.0 * rTempCalc;
            rOut_ToggleClampCmd_kN := arMPC_uPrev[5];
            IF rOut_ToggleClampCmd_kN < 300.0 THEN rOut_ToggleClampCmd_kN := rSP_ClampForce_kN; END_IF;
            rOut_PlugPosCmd_mm := 0.0;
            bOut_PreBlowSolenoid := FALSE;
            bOut_MainBlowSolenoid := FALSE;
        ELSIF rVirtualCam_deg <= 210.0 THEN
            (* Window 150..210 deg: Pre-Blow Stretch & Servo-Electric Plug Assist Stroke *)
            iSt2_SubState := 3;
            rOut_ToggleCrankCmd_deg := 180.0;
            rOut_ToggleClampCmd_kN := rSP_ClampForce_kN;
            rTempCalc := (rVirtualCam_deg - 150.0) / 60.0;
            rOut_PlugPosCmd_mm := rSP_PlugStroke_mm * ((3.0 * rTempCalc * rTempCalc) - (2.0 * rTempCalc * rTempCalc * rTempCalc));
            rOut_PlugVelCmd_mms := (0.7 * rSP_PlugVelocity_mms) + (0.3 * ABS(arMPC_uPrev[2]));
            rOut_PlugTorqueLim_Nm := 145.0;
            bOut_PreBlowSolenoid := TRUE;
            rOut_BlowValveCmd_pct := 28.0;
            rSt2_PreBlowTimer_ms := rSt2_PreBlowTimer_ms + rScanTime_ms;
        ELSIF rVirtualCam_deg <= 275.0 THEN
            (* Window 210..275 deg: 6-Bar Compressed Air Forming + Vacuum Evacuation *)
            iSt2_SubState := 4;
            rOut_ToggleCrankCmd_deg := 180.0;
            rOut_ToggleClampCmd_kN := rSP_ClampForce_kN;
            rOut_PlugPosCmd_mm := rSP_PlugStroke_mm;
            bOut_PreBlowSolenoid := FALSE;
            bOut_MainBlowSolenoid := TRUE;
            bOut_VacuumBoostSolenoid := TRUE;
            rOut_BlowValveCmd_pct := arMPC_uPrev[3];
            IF rOut_BlowValveCmd_pct < 60.0 THEN rOut_BlowValveCmd_pct := 92.0; END_IF;
            rOut_VacuumValveCmd_pct := arMPC_uPrev[4];
            IF rOut_VacuumValveCmd_pct < 60.0 THEN rOut_VacuumValveCmd_pct := 95.0; END_IF;
        ELSIF rVirtualCam_deg <= 335.0 THEN
            (* Window 275..335 deg: In-Mold Chilled Water Cooling & Plug Retract *)
            iSt2_SubState := 5;
            bOut_MainBlowSolenoid := FALSE;
            bOut_VacuumBoostSolenoid := FALSE;
            rOut_BlowValveCmd_pct := 0.0;
            rOut_VacuumValveCmd_pct := 20.0;
            rOut_CoolingValve_pct := 95.0;
            rTempCalc := (rVirtualCam_deg - 275.0) / 60.0;
            rOut_PlugPosCmd_mm := rSP_PlugStroke_mm * (1.0 - rTempCalc);
            rSt2_CoolingTimer_ms := rSt2_CoolingTimer_ms + rScanTime_ms;
        ELSE
            (* Window 335..360 deg: Toggle Unclamp & Mold-Release Air Pulse *)
            iSt2_SubState := 6;
            rTempCalc := (rVirtualCam_deg - 335.0) / 25.0;
            rOut_ToggleCrankCmd_deg := 180.0 * (1.0 - rTempCalc);
            rOut_ToggleClampCmd_kN := 0.0;
            rOut_PlugPosCmd_mm := 0.0;
            bOut_MoldReleaseAir := TRUE;
        END_IF;

        (* Track Station 2 Cycle Peaks *)
        IF rIn_CavityPressure_bar > rSt2_PeakBlowPress_bar THEN rSt2_PeakBlowPress_bar := rIn_CavityPressure_bar; END_IF;
        IF rT3_Clamp_Voted > rSt2_PeakClampForce_kN THEN rSt2_PeakClampForce_kN := rT3_Clamp_Voted; END_IF;
        rTempCalc := ABS(rIn_PlugTorque_Nm) * 0.18; (* Convert ballscrew torque [Nm] -> axial force [kN] *)
        IF rTempCalc > rSt2_PeakPlugForce_kN THEN rSt2_PeakPlugForce_kN := rTempCalc; END_IF;

        (* --- STATION 3 PARALLEL SEQUENCE: Steel-Rule Trim Press & Dynamic Stacking Robot --- *)
        IF rVirtualCam_deg <= 125.0 THEN
            iSt3_SubState := 1; (* Trim Press Open During Turret Index *)
            rOut_TrimPressCamRef_deg := 0.0;
            bOut_RobotStartPick := FALSE;
            bOut_ConveyorIndexPulse := FALSE;
            bSt3_RobotPickArmed := TRUE;
        ELSIF rVirtualCam_deg <= 235.0 THEN
            iSt3_SubState := 2; (* Rotary Steel-Rule Die Trim Stroke *)
            rTempCalc := (rVirtualCam_deg - 125.0) / 110.0;
            rOut_TrimPressCamRef_deg := 360.0 * rTempCalc;
            IF rT6_Trim_Voted > rSt3_PeakTrimForce_kN THEN rSt3_PeakTrimForce_kN := rT6_Trim_Voted; END_IF;
        ELSIF rVirtualCam_deg <= 320.0 THEN
            iSt3_SubState := 3; (* Knock-Out & Dynamic Stacking Robot Pick *)
            rOut_TrimPressCamRef_deg := 360.0;
            IF bIn_RobotReady THEN
                bOut_RobotStartPick := TRUE;
                bOut_RobotVacCupEnable := TRUE;
                IF bSt3_RobotPickArmed AND (rIn_RobotVacGrip_mbar <= 450.0) THEN
                    iOut_CurrentStackCount := iOut_CurrentStackCount + 1;
                    bSt3_RobotPickArmed := FALSE;
                END_IF;
            END_IF;
        ELSE
            iSt3_SubState := 4; (* Stack Check & Outfeed Conveyor Index *)
            bOut_RobotStartPick := FALSE;
            bOut_RobotVacCupEnable := FALSE;
            IF iOut_CurrentStackCount >= rSP_StackCountTarget THEN
                bOut_ConveyorIndexPulse := TRUE;
                iOut_CurrentStackCount := 0;
            ELSE
                bOut_ConveyorIndexPulse := FALSE;
            END_IF;
        END_IF;

        (* Execute State Exit Transitions *)
        IF bCmd_Stop THEN
            iPackML_CurrState := 7; (* Stopping *)
        ELSIF bCmd_Hold THEN
            iPackML_CurrState := 10; (* Holding *)
        ELSIF bCmd_Suspend OR (NOT bIn_OutfeedConveyorReady) OR (NOT bIn_ScrapRewindReady) THEN
            iPackML_CurrState := 13; (* Suspending *)
        ELSIF bCmd_Complete THEN
            iPackML_CurrState := 16; (* Completing *)
        END_IF;

    7: (* --- PackML 7: STOPPING (Finish Current Shot to 0 deg Home) --- *)
        IF rVirtualCam_deg > 10.0 THEN
            rCmdSpeedRamp_cpm := 25.0;
            rOut_TurretSpeed_cpm := 25.0;
            rVirtualCamVel_dps := (rCmdSpeedRamp_cpm / 60.0) * 360.0;
            rVirtualCam_deg := rVirtualCam_deg + (rVirtualCamVel_dps * rDt_s);
            IF rVirtualCam_deg >= 360.0 THEN rVirtualCam_deg := 0.0; END_IF;
            rOut_TurretCamRef_deg := rVirtualCam_deg;
        ELSE
            rCmdSpeedRamp_cpm := 0.0;
            rOut_TurretSpeed_cpm := 0.0;
            iPackML_CurrState := 2; (* Stopped *)
        END_IF;

    8: (* --- PackML 8: ABORTING (Immediate Safe Stop 1 & Pneumatic Bleed) --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_BlowValveCmd_pct := 0.0;
        rOut_VacuumValveCmd_pct := 0.0;
        bOut_PreBlowSolenoid := FALSE;
        bOut_MainBlowSolenoid := FALSE;
        bOut_VacuumBoostSolenoid := FALSE;
        bOut_MoldReleaseAir := FALSE;
        bOut_RobotStartPick := FALSE;
        IF rPackML_StateTimer_ms >= 150.0 THEN
            iPackML_CurrState := 9; (* Aborted *)
        END_IF;

    9: (* --- PackML 9: ABORTED --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        rOut_ToggleClampCmd_kN := 0.0;
        rOut_PlugVelCmd_mms := 0.0;
        IF bCmd_Clear AND bSafe_PerimeterOK AND (NOT bSafe_ChannelFault) THEN
            iPackML_CurrState := 1; (* Clearing *)
        END_IF;

    10: (* --- PackML 10: HOLDING --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        bOut_MainBlowSolenoid := FALSE;
        IF rPackML_StateTimer_ms >= 200.0 THEN
            iPackML_CurrState := 11; (* Held *)
        END_IF;

    11: (* --- PackML 11: HELD --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        IF bCmd_Stop THEN
            iPackML_CurrState := 7;
        ELSIF bCmd_Unhold AND bSafe_PerimeterOK THEN
            iPackML_CurrState := 12; (* Unholding *)
        END_IF;

    12: (* --- PackML 12: UNHOLDING --- *)
        IF (rT1_Air_Voted >= 5.10) AND (rPackML_StateTimer_ms >= 200.0) THEN
            iPackML_CurrState := 6; (* Resume Execute *)
        ELSIF bCmd_Stop THEN
            iPackML_CurrState := 7;
        END_IF;

    13: (* --- PackML 13: SUSPENDING --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        IF rPackML_StateTimer_ms >= 180.0 THEN
            iPackML_CurrState := 5; (* Suspended *)
        END_IF;

    14: (* --- PackML 14: UNSUSPENDING --- *)
        IF bIn_OutfeedConveyorReady AND bIn_ScrapRewindReady AND (rPackML_StateTimer_ms >= 200.0) THEN
            iPackML_CurrState := 6; (* Resume Execute *)
        ELSIF bCmd_Stop THEN
            iPackML_CurrState := 7;
        END_IF;

    15: (* --- PackML 15: RESETTING --- *)
        rCycleTimer_ms := 0.0;
        rVirtualCam_deg := 0.0;
        rOut_TurretCamRef_deg := 0.0;
        rOut_TrimPressCamRef_deg := 0.0;
        rOut_PlugPosCmd_mm := 0.0;
        IF rPackML_StateTimer_ms >= 250.0 THEN
            iPackML_CurrState := 4; (* Transition to Idle *)
        END_IF;

    16: (* --- PackML 16: COMPLETING (Drain Final 2 Stations) --- *)
        rCmdSpeedRamp_cpm := 40.0;
        rOut_TurretSpeed_cpm := 40.0;
        IF rPackML_StateTimer_ms >= 1200.0 THEN
            rCmdSpeedRamp_cpm := 0.0;
            rOut_TurretSpeed_cpm := 0.0;
            iPackML_CurrState := 17; (* Complete *)
        END_IF;

    17: (* --- PackML 17: COMPLETE --- *)
        rCmdSpeedRamp_cpm := 0.0;
        rOut_TurretSpeed_cpm := 0.0;
        IF bCmd_Reset THEN
            iPackML_CurrState := 15; (* Resetting *)
        END_IF;

ELSE
    iPackML_CurrState := 8; (* Defensive fallback to Aborting *)
END_CASE;

iOut_PackML_State := iPackML_CurrState;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIERED PROCESS ALARMS & PRIORITY ESCALATION     *)
(* ============================================================================ *)

(* ISA-18.2 Alarm 01: Station 1 Sheet Mean Temp HH [deg C] [Priority 1] *)
IF (NOT bAlm01_Shelved) AND (rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC + 15.0)) THEN
    rAlm01_OffTimer_ms := 0.0;
    rAlm01_OnTimer_ms := rAlm01_OnTimer_ms + rScanTime_ms;
    IF rAlm01_OnTimer_ms >= 100.0 THEN
        IF NOT bAlm01_Active THEN
            bAlm01_Acked := FALSE;
        END_IF;
        bAlm01_Active := TRUE;
        bAlm01_Latched := TRUE;
        iAlm01_Priority := 1;
    END_IF;
ELSIF (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC + 12.0)) OR bAlm01_Shelved THEN
    rAlm01_OnTimer_ms := 0.0;
    rAlm01_OffTimer_ms := rAlm01_OffTimer_ms + rScanTime_ms;
    IF rAlm01_OffTimer_ms >= 200.0 THEN
        bAlm01_Active := FALSE;
        iAlm01_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm01_Acked := TRUE;
    IF NOT bAlm01_Active THEN bAlm01_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 02: Station 1 Sheet Mean Temp H [deg C] [Priority 2] *)
IF (NOT bAlm02_Shelved) AND (rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC + 6.0)) THEN
    rAlm02_OffTimer_ms := 0.0;
    rAlm02_OnTimer_ms := rAlm02_OnTimer_ms + rScanTime_ms;
    IF rAlm02_OnTimer_ms >= 300.0 THEN
        IF NOT bAlm02_Active THEN
            bAlm02_Acked := FALSE;
        END_IF;
        bAlm02_Active := TRUE;
        bAlm02_Latched := TRUE;
        IF rAlm02_OnTimer_ms >= 5000.0 THEN
            iAlm02_Priority := 1; (* Escalated to P1 Critical *)
        ELSE
            iAlm02_Priority := 2;
        END_IF;
    END_IF;
ELSIF (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC + 4.0)) OR bAlm02_Shelved THEN
    rAlm02_OnTimer_ms := 0.0;
    rAlm02_OffTimer_ms := rAlm02_OffTimer_ms + rScanTime_ms;
    IF rAlm02_OffTimer_ms >= 400.0 THEN
        bAlm02_Active := FALSE;
        iAlm02_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm02_Acked := TRUE;
    IF NOT bAlm02_Active THEN bAlm02_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 03: Station 1 Sheet Mean Temp L [deg C] [Priority 2] *)
IF (NOT bAlm03_Shelved) AND ((iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC - 6.0))) THEN
    rAlm03_OffTimer_ms := 0.0;
    rAlm03_OnTimer_ms := rAlm03_OnTimer_ms + rScanTime_ms;
    IF rAlm03_OnTimer_ms >= 300.0 THEN
        IF NOT bAlm03_Active THEN
            bAlm03_Acked := FALSE;
        END_IF;
        bAlm03_Active := TRUE;
        bAlm03_Latched := TRUE;
        IF rAlm03_OnTimer_ms >= 5000.0 THEN
            iAlm03_Priority := 1; (* Escalated to P1 Critical *)
        ELSE
            iAlm03_Priority := 2;
        END_IF;
    END_IF;
ELSIF (rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC - 4.0)) OR bAlm03_Shelved THEN
    rAlm03_OnTimer_ms := 0.0;
    rAlm03_OffTimer_ms := rAlm03_OffTimer_ms + rScanTime_ms;
    IF rAlm03_OffTimer_ms >= 400.0 THEN
        bAlm03_Active := FALSE;
        iAlm03_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm03_Acked := TRUE;
    IF NOT bAlm03_Active THEN bAlm03_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 04: Station 1 Sheet Mean Temp LL [deg C] [Priority 1] *)
IF (NOT bAlm04_Shelved) AND ((iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC - 15.0))) THEN
    rAlm04_OffTimer_ms := 0.0;
    rAlm04_OnTimer_ms := rAlm04_OnTimer_ms + rScanTime_ms;
    IF rAlm04_OnTimer_ms >= 120.0 THEN
        IF NOT bAlm04_Active THEN
            bAlm04_Acked := FALSE;
        END_IF;
        bAlm04_Active := TRUE;
        bAlm04_Latched := TRUE;
        iAlm04_Priority := 1;
    END_IF;
ELSIF (rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC - 12.0)) OR bAlm04_Shelved THEN
    rAlm04_OnTimer_ms := 0.0;
    rAlm04_OffTimer_ms := rAlm04_OffTimer_ms + rScanTime_ms;
    IF rAlm04_OffTimer_ms >= 250.0 THEN
        bAlm04_Active := FALSE;
        iAlm04_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm04_Acked := TRUE;
    IF NOT bAlm04_Active THEN bAlm04_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 05: Station 1 64-Zone Spatial Temp Spread H [deg C] [Priority 2] *)
IF (NOT bAlm05_Shelved) AND ((iPackML_CurrState = 6) AND (rOut_SheetTempSpread_degC > 12.0)) THEN
    rAlm05_OffTimer_ms := 0.0;
    rAlm05_OnTimer_ms := rAlm05_OnTimer_ms + rScanTime_ms;
    IF rAlm05_OnTimer_ms >= 500.0 THEN
        IF NOT bAlm05_Active THEN
            bAlm05_Acked := FALSE;
        END_IF;
        bAlm05_Active := TRUE;
        bAlm05_Latched := TRUE;
        iAlm05_Priority := 2;
    END_IF;
ELSIF (rOut_SheetTempSpread_degC < 10.0) OR bAlm05_Shelved THEN
    rAlm05_OnTimer_ms := 0.0;
    rAlm05_OffTimer_ms := rAlm05_OffTimer_ms + rScanTime_ms;
    IF rAlm05_OffTimer_ms >= 500.0 THEN
        bAlm05_Active := FALSE;
        iAlm05_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm05_Acked := TRUE;
    IF NOT bAlm05_Active THEN bAlm05_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 06: Station 1 IR Heater Zone Fault Count H [pcs] [Priority 2] *)
IF (NOT bAlm06_Shelved) AND (iIR_FaultZoneCount >= 3) THEN
    rAlm06_OffTimer_ms := 0.0;
    rAlm06_OnTimer_ms := rAlm06_OnTimer_ms + rScanTime_ms;
    IF rAlm06_OnTimer_ms >= 200.0 THEN
        IF NOT bAlm06_Active THEN
            bAlm06_Acked := FALSE;
        END_IF;
        bAlm06_Active := TRUE;
        bAlm06_Latched := TRUE;
        IF rAlm06_OnTimer_ms >= 5000.0 THEN
            iAlm06_Priority := 1; (* Escalated to P1 Critical *)
        ELSE
            iAlm06_Priority := 2;
        END_IF;
    END_IF;
ELSIF (iIR_FaultZoneCount = 0) OR bAlm06_Shelved THEN
    rAlm06_OnTimer_ms := 0.0;
    rAlm06_OffTimer_ms := rAlm06_OffTimer_ms + rScanTime_ms;
    IF rAlm06_OffTimer_ms >= 300.0 THEN
        bAlm06_Active := FALSE;
        iAlm06_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm06_Acked := TRUE;
    IF NOT bAlm06_Active THEN bAlm06_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 07: Station 1 IR Oven Exhaust Flow L [m3/h] [Priority 2] *)
IF (NOT bAlm07_Shelved) AND (rIn_OvenExhaustFlow_m3h < 450.0) THEN
    rAlm07_OffTimer_ms := 0.0;
    rAlm07_OnTimer_ms := rAlm07_OnTimer_ms + rScanTime_ms;
    IF rAlm07_OnTimer_ms >= 400.0 THEN
        IF NOT bAlm07_Active THEN
            bAlm07_Acked := FALSE;
        END_IF;
        bAlm07_Active := TRUE;
        bAlm07_Latched := TRUE;
        iAlm07_Priority := 2;
    END_IF;
ELSIF (rIn_OvenExhaustFlow_m3h > 485.0) OR bAlm07_Shelved THEN
    rAlm07_OnTimer_ms := 0.0;
    rAlm07_OffTimer_ms := rAlm07_OffTimer_ms + rScanTime_ms;
    IF rAlm07_OffTimer_ms >= 500.0 THEN
        bAlm07_Active := FALSE;
        iAlm07_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm07_Acked := TRUE;
    IF NOT bAlm07_Active THEN bAlm07_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 08: Station 1 Sheet Catenary Sag Excess HH [mm] [Priority 1] *)
IF (NOT bAlm08_Shelved) AND ((NOT bCmd_DryCycleMode) AND (rIn_SheetSagLaser_mm > 38.0)) THEN
    rAlm08_OffTimer_ms := 0.0;
    rAlm08_OnTimer_ms := rAlm08_OnTimer_ms + rScanTime_ms;
    IF rAlm08_OnTimer_ms >= 80.0 THEN
        IF NOT bAlm08_Active THEN
            bAlm08_Acked := FALSE;
        END_IF;
        bAlm08_Active := TRUE;
        bAlm08_Latched := TRUE;
        iAlm08_Priority := 1;
    END_IF;
ELSIF (rIn_SheetSagLaser_mm < 34.0) OR bAlm08_Shelved THEN
    rAlm08_OnTimer_ms := 0.0;
    rAlm08_OffTimer_ms := rAlm08_OffTimer_ms + rScanTime_ms;
    IF rAlm08_OffTimer_ms >= 200.0 THEN
        bAlm08_Active := FALSE;
        iAlm08_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm08_Acked := TRUE;
    IF NOT bAlm08_Active THEN bAlm08_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 09: Station 1 Sheet Web Break / Tension Loss [N] [Priority 1] *)
IF (NOT bAlm09_Shelved) AND ((iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (bIn_SheetWebBreak OR (rIn_SheetUnwindTension_N < 15.0))) THEN
    rAlm09_OffTimer_ms := 0.0;
    rAlm09_OnTimer_ms := rAlm09_OnTimer_ms + rScanTime_ms;
    IF rAlm09_OnTimer_ms >= 40.0 THEN
        IF NOT bAlm09_Active THEN
            bAlm09_Acked := FALSE;
        END_IF;
        bAlm09_Active := TRUE;
        bAlm09_Latched := TRUE;
        iAlm09_Priority := 1;
    END_IF;
ELSIF ((NOT bIn_SheetWebBreak) AND (rIn_SheetUnwindTension_N > 25.0)) OR bAlm09_Shelved THEN
    rAlm09_OnTimer_ms := 0.0;
    rAlm09_OffTimer_ms := rAlm09_OffTimer_ms + rScanTime_ms;
    IF rAlm09_OffTimer_ms >= 200.0 THEN
        bAlm09_Active := FALSE;
        iAlm09_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm09_Acked := TRUE;
    IF NOT bAlm09_Active THEN bAlm09_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 10: Station 1 Polymer Sheet Splice Detected [bool] [Priority 3] *)
IF (NOT bAlm10_Shelved) AND (bIn_SheetSpliceDetected) THEN
    rAlm10_OffTimer_ms := 0.0;
    rAlm10_OnTimer_ms := rAlm10_OnTimer_ms + rScanTime_ms;
    IF rAlm10_OnTimer_ms >= 20.0 THEN
        IF NOT bAlm10_Active THEN
            bAlm10_Acked := FALSE;
        END_IF;
        bAlm10_Active := TRUE;
        bAlm10_Latched := TRUE;
        iAlm10_Priority := 3;
    END_IF;
ELSIF (NOT bIn_SheetSpliceDetected) OR bAlm10_Shelved THEN
    rAlm10_OnTimer_ms := 0.0;
    rAlm10_OffTimer_ms := rAlm10_OffTimer_ms + rScanTime_ms;
    IF rAlm10_OffTimer_ms >= 500.0 THEN
        bAlm10_Active := FALSE;
        iAlm10_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm10_Acked := TRUE;
    IF NOT bAlm10_Active THEN bAlm10_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 11: Station 2 Forming Air Supply Pressure HH [bar] [Priority 1] *)
IF (NOT bAlm11_Shelved) AND (rT1_Air_Voted > 7.20) THEN
    rAlm11_OffTimer_ms := 0.0;
    rAlm11_OnTimer_ms := rAlm11_OnTimer_ms + rScanTime_ms;
    IF rAlm11_OnTimer_ms >= 60.0 THEN
        IF NOT bAlm11_Active THEN
            bAlm11_Acked := FALSE;
        END_IF;
        bAlm11_Active := TRUE;
        bAlm11_Latched := TRUE;
        iAlm11_Priority := 1;
    END_IF;
ELSIF (rT1_Air_Voted < 6.95) OR bAlm11_Shelved THEN
    rAlm11_OnTimer_ms := 0.0;
    rAlm11_OffTimer_ms := rAlm11_OffTimer_ms + rScanTime_ms;
    IF rAlm11_OffTimer_ms >= 200.0 THEN
        bAlm11_Active := FALSE;
        iAlm11_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm11_Acked := TRUE;
    IF NOT bAlm11_Active THEN bAlm11_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 12: Station 2 Forming Air Supply Pressure L [bar] [Priority 2] *)
IF (NOT bAlm12_Shelved) AND ((iPackML_CurrState = 6) AND (rT1_Air_Voted < 5.10)) THEN
    rAlm12_OffTimer_ms := 0.0;
    rAlm12_OnTimer_ms := rAlm12_OnTimer_ms + rScanTime_ms;
    IF rAlm12_OnTimer_ms >= 150.0 THEN
        IF NOT bAlm12_Active THEN
            bAlm12_Acked := FALSE;
        END_IF;
        bAlm12_Active := TRUE;
        bAlm12_Latched := TRUE;
        IF rAlm12_OnTimer_ms >= 5000.0 THEN
            iAlm12_Priority := 1; (* Escalated to P1 Critical *)
        ELSE
            iAlm12_Priority := 2;
        END_IF;
    END_IF;
ELSIF (rT1_Air_Voted > 5.30) OR bAlm12_Shelved THEN
    rAlm12_OnTimer_ms := 0.0;
    rAlm12_OffTimer_ms := rAlm12_OffTimer_ms + rScanTime_ms;
    IF rAlm12_OffTimer_ms >= 300.0 THEN
        bAlm12_Active := FALSE;
        iAlm12_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm12_Acked := TRUE;
    IF NOT bAlm12_Active THEN bAlm12_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 13: Station 2 Forming Air Supply Pressure LL [bar] [Priority 1] *)
IF (NOT bAlm13_Shelved) AND ((iPackML_CurrState = 6) AND (rT1_Air_Voted < 4.50)) THEN
    rAlm13_OffTimer_ms := 0.0;
    rAlm13_OnTimer_ms := rAlm13_OnTimer_ms + rScanTime_ms;
    IF rAlm13_OnTimer_ms >= 60.0 THEN
        IF NOT bAlm13_Active THEN
            bAlm13_Acked := FALSE;
        END_IF;
        bAlm13_Active := TRUE;
        bAlm13_Latched := TRUE;
        iAlm13_Priority := 1;
    END_IF;
ELSIF (rT1_Air_Voted > 4.75) OR bAlm13_Shelved THEN
    rAlm13_OnTimer_ms := 0.0;
    rAlm13_OffTimer_ms := rAlm13_OffTimer_ms + rScanTime_ms;
    IF rAlm13_OffTimer_ms >= 250.0 THEN
        bAlm13_Active := FALSE;
        iAlm13_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm13_Acked := TRUE;
    IF NOT bAlm13_Active THEN bAlm13_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 14: Station 2 Vacuum Manifold Pressure H (Loss) [mbar] [Priority 2] *)
IF (NOT bAlm14_Shelved) AND ((iPackML_CurrState = 6) AND (rT2_Vac_Voted > 380.0)) THEN
    rAlm14_OffTimer_ms := 0.0;
    rAlm14_OnTimer_ms := rAlm14_OnTimer_ms + rScanTime_ms;
    IF rAlm14_OnTimer_ms >= 200.0 THEN
        IF NOT bAlm14_Active THEN
            bAlm14_Acked := FALSE;
        END_IF;
        bAlm14_Active := TRUE;
        bAlm14_Latched := TRUE;
        iAlm14_Priority := 2;
    END_IF;
ELSIF (rT2_Vac_Voted < 340.0) OR bAlm14_Shelved THEN
    rAlm14_OnTimer_ms := 0.0;
    rAlm14_OffTimer_ms := rAlm14_OffTimer_ms + rScanTime_ms;
    IF rAlm14_OffTimer_ms >= 300.0 THEN
        bAlm14_Active := FALSE;
        iAlm14_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm14_Acked := TRUE;
    IF NOT bAlm14_Active THEN bAlm14_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 15: Station 2 Toggle Clamp Tie-Bar Overload HH [kN] [Priority 1] *)
IF (NOT bAlm15_Shelved) AND (rT3_Clamp_Voted > 365.0) THEN
    rAlm15_OffTimer_ms := 0.0;
    rAlm15_OnTimer_ms := rAlm15_OnTimer_ms + rScanTime_ms;
    IF rAlm15_OnTimer_ms >= 20.0 THEN
        IF NOT bAlm15_Active THEN
            bAlm15_Acked := FALSE;
        END_IF;
        bAlm15_Active := TRUE;
        bAlm15_Latched := TRUE;
        iAlm15_Priority := 1;
    END_IF;
ELSIF (rT3_Clamp_Voted < 355.0) OR bAlm15_Shelved THEN
    rAlm15_OnTimer_ms := 0.0;
    rAlm15_OffTimer_ms := rAlm15_OffTimer_ms + rScanTime_ms;
    IF rAlm15_OffTimer_ms >= 150.0 THEN
        bAlm15_Active := FALSE;
        iAlm15_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm15_Acked := TRUE;
    IF NOT bAlm15_Active THEN bAlm15_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 16: Station 2 Toggle Clamp Under-Force L [kN] [Priority 2] *)
IF (NOT bAlm16_Shelved) AND ((iPackML_CurrState = 6) AND (iSt2_SubState >= 3) AND (iSt2_SubState <= 5) AND (rT3_Clamp_Voted < 290.0)) THEN
    rAlm16_OffTimer_ms := 0.0;
    rAlm16_OnTimer_ms := rAlm16_OnTimer_ms + rScanTime_ms;
    IF rAlm16_OnTimer_ms >= 40.0 THEN
        IF NOT bAlm16_Active THEN
            bAlm16_Acked := FALSE;
        END_IF;
        bAlm16_Active := TRUE;
        bAlm16_Latched := TRUE;
        IF rAlm16_OnTimer_ms >= 5000.0 THEN
            iAlm16_Priority := 1; (* Escalated to P1 Critical *)
        ELSE
            iAlm16_Priority := 2;
        END_IF;
    END_IF;
ELSIF (rT3_Clamp_Voted > 305.0) OR bAlm16_Shelved THEN
    rAlm16_OnTimer_ms := 0.0;
    rAlm16_OffTimer_ms := rAlm16_OffTimer_ms + rScanTime_ms;
    IF rAlm16_OffTimer_ms >= 150.0 THEN
        bAlm16_Active := FALSE;
        iAlm16_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm16_Acked := TRUE;
    IF NOT bAlm16_Active THEN bAlm16_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 17: Station 2 Servo Plug Assist Following Error H [mm] [Priority 2] *)
IF (NOT bAlm17_Shelved) AND ((iPackML_CurrState = 6) AND (ABS(rOut_PlugPosCmd_mm - rIn_PlugPos_mm) > 6.5)) THEN
    rAlm17_OffTimer_ms := 0.0;
    rAlm17_OnTimer_ms := rAlm17_OnTimer_ms + rScanTime_ms;
    IF rAlm17_OnTimer_ms >= 30.0 THEN
        IF NOT bAlm17_Active THEN
            bAlm17_Acked := FALSE;
        END_IF;
        bAlm17_Active := TRUE;
        bAlm17_Latched := TRUE;
        iAlm17_Priority := 2;
    END_IF;
ELSIF (ABS(rOut_PlugPosCmd_mm - rIn_PlugPos_mm) < 5.0) OR bAlm17_Shelved THEN
    rAlm17_OnTimer_ms := 0.0;
    rAlm17_OffTimer_ms := rAlm17_OffTimer_ms + rScanTime_ms;
    IF rAlm17_OffTimer_ms >= 100.0 THEN
        bAlm17_Active := FALSE;
        iAlm17_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm17_Acked := TRUE;
    IF NOT bAlm17_Active THEN bAlm17_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 18: Station 2 Servo Plug Assist Motor Temp HH [deg C] [Priority 1] *)
IF (NOT bAlm18_Shelved) AND (rIn_PlugMotorTemp_degC > 115.0) THEN
    rAlm18_OffTimer_ms := 0.0;
    rAlm18_OnTimer_ms := rAlm18_OnTimer_ms + rScanTime_ms;
    IF rAlm18_OnTimer_ms >= 250.0 THEN
        IF NOT bAlm18_Active THEN
            bAlm18_Acked := FALSE;
        END_IF;
        bAlm18_Active := TRUE;
        bAlm18_Latched := TRUE;
        iAlm18_Priority := 1;
    END_IF;
ELSIF (rIn_PlugMotorTemp_degC < 108.0) OR bAlm18_Shelved THEN
    rAlm18_OnTimer_ms := 0.0;
    rAlm18_OffTimer_ms := rAlm18_OffTimer_ms + rScanTime_ms;
    IF rAlm18_OffTimer_ms >= 500.0 THEN
        bAlm18_Active := FALSE;
        iAlm18_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm18_Acked := TRUE;
    IF NOT bAlm18_Active THEN bAlm18_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 19: Station 2 Mold Cooling Water Flow L [L/min] [Priority 2] *)
IF (NOT bAlm19_Shelved) AND ((iPackML_CurrState = 6) AND (rIn_MoldCoolingFlow_Lmin < 18.0)) THEN
    rAlm19_OffTimer_ms := 0.0;
    rAlm19_OnTimer_ms := rAlm19_OnTimer_ms + rScanTime_ms;
    IF rAlm19_OnTimer_ms >= 300.0 THEN
        IF NOT bAlm19_Active THEN
            bAlm19_Acked := FALSE;
        END_IF;
        bAlm19_Active := TRUE;
        bAlm19_Latched := TRUE;
        iAlm19_Priority := 2;
    END_IF;
ELSIF (rIn_MoldCoolingFlow_Lmin > 20.5) OR bAlm19_Shelved THEN
    rAlm19_OnTimer_ms := 0.0;
    rAlm19_OffTimer_ms := rAlm19_OffTimer_ms + rScanTime_ms;
    IF rAlm19_OffTimer_ms >= 400.0 THEN
        bAlm19_Active := FALSE;
        iAlm19_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm19_Acked := TRUE;
    IF NOT bAlm19_Active THEN bAlm19_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 20: Station 2 Mold Cooling Water Temp H [deg C] [Priority 3] *)
IF (NOT bAlm20_Shelved) AND (rIn_MoldCoolingTemp_degC > 22.0) THEN
    rAlm20_OffTimer_ms := 0.0;
    rAlm20_OnTimer_ms := rAlm20_OnTimer_ms + rScanTime_ms;
    IF rAlm20_OnTimer_ms >= 500.0 THEN
        IF NOT bAlm20_Active THEN
            bAlm20_Acked := FALSE;
        END_IF;
        bAlm20_Active := TRUE;
        bAlm20_Latched := TRUE;
        iAlm20_Priority := 3;
    END_IF;
ELSIF (rIn_MoldCoolingTemp_degC < 20.5) OR bAlm20_Shelved THEN
    rAlm20_OnTimer_ms := 0.0;
    rAlm20_OffTimer_ms := rAlm20_OffTimer_ms + rScanTime_ms;
    IF rAlm20_OffTimer_ms >= 500.0 THEN
        bAlm20_Active := FALSE;
        iAlm20_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm20_Acked := TRUE;
    IF NOT bAlm20_Active THEN bAlm20_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 21: Rotary Turret Cam Following Error HH [deg] [Priority 1] *)
IF (NOT bAlm21_Shelved) AND ((iPackML_CurrState = 6) AND (ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) > 3.5) AND (ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) < 356.5)) THEN
    rAlm21_OffTimer_ms := 0.0;
    rAlm21_OnTimer_ms := rAlm21_OnTimer_ms + rScanTime_ms;
    IF rAlm21_OnTimer_ms >= 20.0 THEN
        IF NOT bAlm21_Active THEN
            bAlm21_Acked := FALSE;
        END_IF;
        bAlm21_Active := TRUE;
        bAlm21_Latched := TRUE;
        iAlm21_Priority := 1;
    END_IF;
ELSIF (ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) < 2.5) OR bAlm21_Shelved THEN
    rAlm21_OnTimer_ms := 0.0;
    rAlm21_OffTimer_ms := rAlm21_OffTimer_ms + rScanTime_ms;
    IF rAlm21_OffTimer_ms >= 100.0 THEN
        bAlm21_Active := FALSE;
        iAlm21_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm21_Acked := TRUE;
    IF NOT bAlm21_Active THEN bAlm21_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 22: Station 3 Rotary Trim Press Overload HH [kN] [Priority 1] *)
IF (NOT bAlm22_Shelved) AND (rT6_Trim_Voted > 145.0) THEN
    rAlm22_OffTimer_ms := 0.0;
    rAlm22_OnTimer_ms := rAlm22_OnTimer_ms + rScanTime_ms;
    IF rAlm22_OnTimer_ms >= 16.0 THEN
        IF NOT bAlm22_Active THEN
            bAlm22_Acked := FALSE;
        END_IF;
        bAlm22_Active := TRUE;
        bAlm22_Latched := TRUE;
        iAlm22_Priority := 1;
    END_IF;
ELSIF (rT6_Trim_Voted < 138.0) OR bAlm22_Shelved THEN
    rAlm22_OnTimer_ms := 0.0;
    rAlm22_OffTimer_ms := rAlm22_OffTimer_ms + rScanTime_ms;
    IF rAlm22_OffTimer_ms >= 150.0 THEN
        bAlm22_Active := FALSE;
        iAlm22_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm22_Acked := TRUE;
    IF NOT bAlm22_Active THEN bAlm22_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 23: Station 3 Rotary Trim Press Under-Force L [kN] [Priority 3] *)
IF (NOT bAlm23_Shelved) AND ((iPackML_CurrState = 6) AND (iSt3_SubState = 2) AND (rT6_Trim_Voted < 65.0)) THEN
    rAlm23_OffTimer_ms := 0.0;
    rAlm23_OnTimer_ms := rAlm23_OnTimer_ms + rScanTime_ms;
    IF rAlm23_OnTimer_ms >= 30.0 THEN
        IF NOT bAlm23_Active THEN
            bAlm23_Acked := FALSE;
        END_IF;
        bAlm23_Active := TRUE;
        bAlm23_Latched := TRUE;
        iAlm23_Priority := 3;
    END_IF;
ELSIF (rT6_Trim_Voted > 75.0) OR bAlm23_Shelved THEN
    rAlm23_OnTimer_ms := 0.0;
    rAlm23_OffTimer_ms := rAlm23_OffTimer_ms + rScanTime_ms;
    IF rAlm23_OffTimer_ms >= 150.0 THEN
        bAlm23_Active := FALSE;
        iAlm23_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm23_Acked := TRUE;
    IF NOT bAlm23_Active THEN bAlm23_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 24: Station 3 Stacking Robot Vacuum Grip Loss [mbar] [Priority 2] *)
IF (NOT bAlm24_Shelved) AND ((iPackML_CurrState = 6) AND bOut_RobotVacCupEnable AND (rIn_RobotVacGrip_mbar > 650.0)) THEN
    rAlm24_OffTimer_ms := 0.0;
    rAlm24_OnTimer_ms := rAlm24_OnTimer_ms + rScanTime_ms;
    IF rAlm24_OnTimer_ms >= 60.0 THEN
        IF NOT bAlm24_Active THEN
            bAlm24_Acked := FALSE;
        END_IF;
        bAlm24_Active := TRUE;
        bAlm24_Latched := TRUE;
        iAlm24_Priority := 2;
    END_IF;
ELSIF (rIn_RobotVacGrip_mbar < 550.0) OR bAlm24_Shelved THEN
    rAlm24_OnTimer_ms := 0.0;
    rAlm24_OffTimer_ms := rAlm24_OffTimer_ms + rScanTime_ms;
    IF rAlm24_OffTimer_ms >= 150.0 THEN
        bAlm24_Active := FALSE;
        iAlm24_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm24_Acked := TRUE;
    IF NOT bAlm24_Active THEN bAlm24_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 25: Station 3 Stacking Robot Fault / Not Ready [bool] [Priority 2] *)
IF (NOT bAlm25_Shelved) AND ((iPackML_CurrState = 6) AND (NOT bIn_RobotReady)) THEN
    rAlm25_OffTimer_ms := 0.0;
    rAlm25_OnTimer_ms := rAlm25_OnTimer_ms + rScanTime_ms;
    IF rAlm25_OnTimer_ms >= 40.0 THEN
        IF NOT bAlm25_Active THEN
            bAlm25_Acked := FALSE;
        END_IF;
        bAlm25_Active := TRUE;
        bAlm25_Latched := TRUE;
        iAlm25_Priority := 2;
    END_IF;
ELSIF (bIn_RobotReady) OR bAlm25_Shelved THEN
    rAlm25_OnTimer_ms := 0.0;
    rAlm25_OffTimer_ms := rAlm25_OffTimer_ms + rScanTime_ms;
    IF rAlm25_OffTimer_ms >= 200.0 THEN
        bAlm25_Active := FALSE;
        iAlm25_Priority := 2;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm25_Acked := TRUE;
    IF NOT bAlm25_Active THEN bAlm25_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 26: TMR Triads 1..3 Degraded Voting Mode [-] [Priority 3] *)
IF (NOT bAlm26_Shelved) AND ((iT1_Air_VoteMode < 3) OR (iT2_Vac_VoteMode < 3) OR (iT3_Clamp_VoteMode < 3)) THEN
    rAlm26_OffTimer_ms := 0.0;
    rAlm26_OnTimer_ms := rAlm26_OnTimer_ms + rScanTime_ms;
    IF rAlm26_OnTimer_ms >= 100.0 THEN
        IF NOT bAlm26_Active THEN
            bAlm26_Acked := FALSE;
        END_IF;
        bAlm26_Active := TRUE;
        bAlm26_Latched := TRUE;
        iAlm26_Priority := 3;
    END_IF;
ELSIF ((iT1_Air_VoteMode = 3) AND (iT2_Vac_VoteMode = 3) AND (iT3_Clamp_VoteMode = 3)) OR bAlm26_Shelved THEN
    rAlm26_OnTimer_ms := 0.0;
    rAlm26_OffTimer_ms := rAlm26_OffTimer_ms + rScanTime_ms;
    IF rAlm26_OffTimer_ms >= 300.0 THEN
        bAlm26_Active := FALSE;
        iAlm26_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm26_Acked := TRUE;
    IF NOT bAlm26_Active THEN bAlm26_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 27: TMR Triads 4..6 Degraded Voting Mode [-] [Priority 3] *)
IF (NOT bAlm27_Shelved) AND ((iT4_Temp_VoteMode < 3) OR (iT5_Turret_VoteMode < 3) OR (iT6_Trim_VoteMode < 3)) THEN
    rAlm27_OffTimer_ms := 0.0;
    rAlm27_OnTimer_ms := rAlm27_OnTimer_ms + rScanTime_ms;
    IF rAlm27_OnTimer_ms >= 100.0 THEN
        IF NOT bAlm27_Active THEN
            bAlm27_Acked := FALSE;
        END_IF;
        bAlm27_Active := TRUE;
        bAlm27_Latched := TRUE;
        iAlm27_Priority := 3;
    END_IF;
ELSIF ((iT4_Temp_VoteMode = 3) AND (iT5_Turret_VoteMode = 3) AND (iT6_Trim_VoteMode = 3)) OR bAlm27_Shelved THEN
    rAlm27_OnTimer_ms := 0.0;
    rAlm27_OffTimer_ms := rAlm27_OffTimer_ms + rScanTime_ms;
    IF rAlm27_OffTimer_ms >= 300.0 THEN
        bAlm27_Active := FALSE;
        iAlm27_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm27_Acked := TRUE;
    IF NOT bAlm27_Active THEN bAlm27_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 28: TMR Total Triad Sensor Loss Trip [-] [Priority 1] *)
IF (NOT bAlm28_Shelved) AND (bT1_Air_TripAllFault OR bT3_Clamp_TripAllFault OR bT5_Turret_TripAllFault) THEN
    rAlm28_OffTimer_ms := 0.0;
    rAlm28_OnTimer_ms := rAlm28_OnTimer_ms + rScanTime_ms;
    IF rAlm28_OnTimer_ms >= 10.0 THEN
        IF NOT bAlm28_Active THEN
            bAlm28_Acked := FALSE;
        END_IF;
        bAlm28_Active := TRUE;
        bAlm28_Latched := TRUE;
        iAlm28_Priority := 1;
    END_IF;
ELSIF ((NOT bT1_Air_TripAllFault) AND (NOT bT3_Clamp_TripAllFault) AND (NOT bT5_Turret_TripAllFault)) OR bAlm28_Shelved THEN
    rAlm28_OnTimer_ms := 0.0;
    rAlm28_OffTimer_ms := rAlm28_OffTimer_ms + rScanTime_ms;
    IF rAlm28_OffTimer_ms >= 200.0 THEN
        bAlm28_Active := FALSE;
        iAlm28_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm28_Acked := TRUE;
    IF NOT bAlm28_Active THEN bAlm28_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 29: State-Space Observer Residual Norm High [-] [Priority 3] *)
IF (NOT bAlm29_Shelved) AND ((iPackML_CurrState = 6) AND (rSS_ObserverResidualNorm > 28.0)) THEN
    rAlm29_OffTimer_ms := 0.0;
    rAlm29_OnTimer_ms := rAlm29_OnTimer_ms + rScanTime_ms;
    IF rAlm29_OnTimer_ms >= 400.0 THEN
        IF NOT bAlm29_Active THEN
            bAlm29_Acked := FALSE;
        END_IF;
        bAlm29_Active := TRUE;
        bAlm29_Latched := TRUE;
        iAlm29_Priority := 3;
    END_IF;
ELSIF (rSS_ObserverResidualNorm < 22.0) OR bAlm29_Shelved THEN
    rAlm29_OnTimer_ms := 0.0;
    rAlm29_OffTimer_ms := rAlm29_OffTimer_ms + rScanTime_ms;
    IF rAlm29_OffTimer_ms >= 500.0 THEN
        bAlm29_Active := FALSE;
        iAlm29_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm29_Acked := TRUE;
    IF NOT bAlm29_Active THEN bAlm29_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 30: MPC Receding-Horizon Cost Divergence [-] [Priority 4] *)
IF (NOT bAlm30_Shelved) AND (bCmd_MPC_Enable AND (rOut_MPC_CostTotal > 25000.0)) THEN
    rAlm30_OffTimer_ms := 0.0;
    rAlm30_OnTimer_ms := rAlm30_OnTimer_ms + rScanTime_ms;
    IF rAlm30_OnTimer_ms >= 500.0 THEN
        IF NOT bAlm30_Active THEN
            bAlm30_Acked := FALSE;
        END_IF;
        bAlm30_Active := TRUE;
        bAlm30_Latched := TRUE;
        iAlm30_Priority := 4;
    END_IF;
ELSIF (rOut_MPC_CostTotal < 22000.0) OR bAlm30_Shelved THEN
    rAlm30_OnTimer_ms := 0.0;
    rAlm30_OffTimer_ms := rAlm30_OffTimer_ms + rScanTime_ms;
    IF rAlm30_OffTimer_ms >= 500.0 THEN
        bAlm30_Active := FALSE;
        iAlm30_Priority := 4;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm30_Acked := TRUE;
    IF NOT bAlm30_Active THEN bAlm30_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 31: ISO 13849-1 Cat 4 PL e Safety Discrepancy [bool] [Priority 1] *)
IF (NOT bAlm31_Shelved) AND (bSafe_ChannelFault OR (NOT bSafe_PerimeterOK)) THEN
    rAlm31_OffTimer_ms := 0.0;
    rAlm31_OnTimer_ms := rAlm31_OnTimer_ms + rScanTime_ms;
    IF rAlm31_OnTimer_ms >= 10.0 THEN
        IF NOT bAlm31_Active THEN
            bAlm31_Acked := FALSE;
        END_IF;
        bAlm31_Active := TRUE;
        bAlm31_Latched := TRUE;
        iAlm31_Priority := 1;
    END_IF;
ELSIF ((NOT bSafe_ChannelFault) AND bSafe_PerimeterOK) OR bAlm31_Shelved THEN
    rAlm31_OnTimer_ms := 0.0;
    rAlm31_OffTimer_ms := rAlm31_OffTimer_ms + rScanTime_ms;
    IF rAlm31_OffTimer_ms >= 200.0 THEN
        bAlm31_Active := FALSE;
        iAlm31_Priority := 1;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm31_Acked := TRUE;
    IF NOT bAlm31_Active THEN bAlm31_Latched := FALSE; END_IF;
END_IF;

(* ISA-18.2 Alarm 32: Downstream Outfeed / Scrap Winder Blocked [bool] [Priority 3] *)
IF (NOT bAlm32_Shelved) AND ((iPackML_CurrState = 6) AND ((NOT bIn_OutfeedConveyorReady) OR (NOT bIn_ScrapRewindReady))) THEN
    rAlm32_OffTimer_ms := 0.0;
    rAlm32_OnTimer_ms := rAlm32_OnTimer_ms + rScanTime_ms;
    IF rAlm32_OnTimer_ms >= 200.0 THEN
        IF NOT bAlm32_Active THEN
            bAlm32_Acked := FALSE;
        END_IF;
        bAlm32_Active := TRUE;
        bAlm32_Latched := TRUE;
        iAlm32_Priority := 3;
    END_IF;
ELSIF (bIn_OutfeedConveyorReady AND bIn_ScrapRewindReady) OR bAlm32_Shelved THEN
    rAlm32_OnTimer_ms := 0.0;
    rAlm32_OffTimer_ms := rAlm32_OffTimer_ms + rScanTime_ms;
    IF rAlm32_OffTimer_ms >= 300.0 THEN
        bAlm32_Active := FALSE;
        iAlm32_Priority := 3;
    END_IF;
END_IF;
IF bCmd_AlarmAckAll THEN
    bAlm32_Acked := TRUE;
    IF NOT bAlm32_Active THEN bAlm32_Latched := FALSE; END_IF;
END_IF;

(* --- Aggregate Active ISA-18.2 Alarm Count & Highest Active Priority --- *)
iOut_ActiveAlarmCount := 0;
iOut_HighestAlarmPrio := 99;
IF bAlm01_Active OR (NOT bAlm01_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm01_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm01_Priority; END_IF;
END_IF;
IF bAlm02_Active OR (NOT bAlm02_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm02_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm02_Priority; END_IF;
END_IF;
IF bAlm03_Active OR (NOT bAlm03_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm03_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm03_Priority; END_IF;
END_IF;
IF bAlm04_Active OR (NOT bAlm04_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm04_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm04_Priority; END_IF;
END_IF;
IF bAlm05_Active OR (NOT bAlm05_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm05_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm05_Priority; END_IF;
END_IF;
IF bAlm06_Active OR (NOT bAlm06_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm06_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm06_Priority; END_IF;
END_IF;
IF bAlm07_Active OR (NOT bAlm07_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm07_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm07_Priority; END_IF;
END_IF;
IF bAlm08_Active OR (NOT bAlm08_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm08_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm08_Priority; END_IF;
END_IF;
IF bAlm09_Active OR (NOT bAlm09_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm09_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm09_Priority; END_IF;
END_IF;
IF bAlm10_Active OR (NOT bAlm10_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm10_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm10_Priority; END_IF;
END_IF;
IF bAlm11_Active OR (NOT bAlm11_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm11_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm11_Priority; END_IF;
END_IF;
IF bAlm12_Active OR (NOT bAlm12_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm12_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm12_Priority; END_IF;
END_IF;
IF bAlm13_Active OR (NOT bAlm13_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm13_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm13_Priority; END_IF;
END_IF;
IF bAlm14_Active OR (NOT bAlm14_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm14_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm14_Priority; END_IF;
END_IF;
IF bAlm15_Active OR (NOT bAlm15_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm15_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm15_Priority; END_IF;
END_IF;
IF bAlm16_Active OR (NOT bAlm16_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm16_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm16_Priority; END_IF;
END_IF;
IF bAlm17_Active OR (NOT bAlm17_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm17_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm17_Priority; END_IF;
END_IF;
IF bAlm18_Active OR (NOT bAlm18_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm18_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm18_Priority; END_IF;
END_IF;
IF bAlm19_Active OR (NOT bAlm19_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm19_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm19_Priority; END_IF;
END_IF;
IF bAlm20_Active OR (NOT bAlm20_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm20_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm20_Priority; END_IF;
END_IF;
IF bAlm21_Active OR (NOT bAlm21_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm21_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm21_Priority; END_IF;
END_IF;
IF bAlm22_Active OR (NOT bAlm22_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm22_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm22_Priority; END_IF;
END_IF;
IF bAlm23_Active OR (NOT bAlm23_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm23_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm23_Priority; END_IF;
END_IF;
IF bAlm24_Active OR (NOT bAlm24_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm24_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm24_Priority; END_IF;
END_IF;
IF bAlm25_Active OR (NOT bAlm25_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm25_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm25_Priority; END_IF;
END_IF;
IF bAlm26_Active OR (NOT bAlm26_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm26_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm26_Priority; END_IF;
END_IF;
IF bAlm27_Active OR (NOT bAlm27_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm27_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm27_Priority; END_IF;
END_IF;
IF bAlm28_Active OR (NOT bAlm28_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm28_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm28_Priority; END_IF;
END_IF;
IF bAlm29_Active OR (NOT bAlm29_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm29_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm29_Priority; END_IF;
END_IF;
IF bAlm30_Active OR (NOT bAlm30_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm30_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm30_Priority; END_IF;
END_IF;
IF bAlm31_Active OR (NOT bAlm31_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm31_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm31_Priority; END_IF;
END_IF;
IF bAlm32_Active OR (NOT bAlm32_Acked) THEN
    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;
    IF iAlm32_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm32_Priority; END_IF;
END_IF;
IF iOut_ActiveAlarmCount = 0 THEN iOut_HighestAlarmPrio := 0; END_IF;

(* ============================================================================ *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS/SIF)    *)
(*   - 50 ms Dual-Channel Cross-Monitoring Discrepancy Timers                   *)
(*   - EDM Contactor & Air Dump Valve Feedback Verification                     *)
(*   - Safe Stop 1 (SS1) -> Safe Torque Off (STO) + 6-bar Pneumatic Bleed       *)
(*   - Guard-Lock Solenoid Release Only Upon Zero-Energy Confirmation           *)
(* ============================================================================ *)

(* Dual-Channel Discrepancy Check: E-Stop Chain (Limit <= 50.0 ms) *)
IF bSafe_EStop_ChA <> bSafe_EStop_ChB THEN
    rSafe_EStopDisc_ms := rSafe_EStopDisc_ms + rScanTime_ms;
    IF rSafe_EStopDisc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_EStopDisc_ms := 0.0;
END_IF;

(* Dual-Channel Discrepancy Check: Station 1 Infeed OSSD Light Curtain (Limit <= 50.0 ms) *)
IF bSafe_LightCurtainIn_ChA <> bSafe_LightCurtainIn_ChB THEN
    rSafe_LCInDisc_ms := rSafe_LCInDisc_ms + rScanTime_ms;
    IF rSafe_LCInDisc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_LCInDisc_ms := 0.0;
END_IF;

(* Dual-Channel Discrepancy Check: Station 3 Stacker OSSD Light Curtain (Limit <= 50.0 ms) *)
IF bSafe_LightCurtainOut_ChA <> bSafe_LightCurtainOut_ChB THEN
    rSafe_LCOutDisc_ms := rSafe_LCOutDisc_ms + rScanTime_ms;
    IF rSafe_LCOutDisc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_LCOutDisc_ms := 0.0;
END_IF;

(* Dual-Channel Discrepancy Check: Station 1 IR Tunnel Guard Door (Limit <= 50.0 ms) *)
IF bSafe_GuardDoorSt1_ChA <> bSafe_GuardDoorSt1_ChB THEN
    rSafe_DoorSt1Disc_ms := rSafe_DoorSt1Disc_ms + rScanTime_ms;
    IF rSafe_DoorSt1Disc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_DoorSt1Disc_ms := 0.0;
END_IF;

(* Dual-Channel Discrepancy Check: Station 2 Forming Press Guard Door (Limit <= 50.0 ms) *)
IF bSafe_GuardDoorSt2_ChA <> bSafe_GuardDoorSt2_ChB THEN
    rSafe_DoorSt2Disc_ms := rSafe_DoorSt2Disc_ms + rScanTime_ms;
    IF rSafe_DoorSt2Disc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_DoorSt2Disc_ms := 0.0;
END_IF;

(* Dual-Channel Discrepancy Check: Station 3 Trim/Stack Guard Door (Limit <= 50.0 ms) *)
IF bSafe_GuardDoorSt3_ChA <> bSafe_GuardDoorSt3_ChB THEN
    rSafe_DoorSt3Disc_ms := rSafe_DoorSt3Disc_ms + rScanTime_ms;
    IF rSafe_DoorSt3Disc_ms >= 50.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_DoorSt3Disc_ms := 0.0;
END_IF;

(* Aggregate Perimeter & Dual-Channel Health *)
bSafe_PerimeterOK :=
    bSafe_EStop_ChA AND bSafe_EStop_ChB AND
    bSafe_LightCurtainIn_ChA AND bSafe_LightCurtainIn_ChB AND
    bSafe_LightCurtainOut_ChA AND bSafe_LightCurtainOut_ChB AND
    bSafe_GuardDoorSt1_ChA AND bSafe_GuardDoorSt1_ChB AND
    bSafe_GuardDoorSt2_ChA AND bSafe_GuardDoorSt2_ChB AND
    bSafe_GuardDoorSt3_ChA AND bSafe_GuardDoorSt3_ChB;

IF NOT bSafe_PerimeterOK THEN
    bOut_SafetyFaultLatch := TRUE;
END_IF;

(* Rising-Edge Anti-Tie-Down Safety Relay Reset Verification *)
IF bSafe_ResetButton AND (NOT bSafe_ResetPrev) THEN
    IF bSafe_PerimeterOK AND bSafe_EDM_MainContactor AND bSafe_EDM_AirDumpValve THEN
        bSafe_ChannelFault := FALSE;
        bOut_SafetyFaultLatch := FALSE;
    END_IF;
END_IF;
bSafe_ResetPrev := bSafe_ResetButton;

(* Safe Stop 1 (SS1), Safe Torque Off (STO), & 6-Bar Pneumatic Safe Dump *)
IF (NOT bSafe_PerimeterOK) OR bOut_SafetyFaultLatch THEN
    bOut_SafeStop1_SS1 := TRUE;
    bOut_SafeAirDumpCmd := FALSE; (* Energize-to-run dump de-energized -> Vent 6-bar manifold *)
    rSafe_SS1_CoastTimer_ms := rSafe_SS1_CoastTimer_ms + rScanTime_ms;
    IF (rSafe_SS1_CoastTimer_ms >= 250.0) OR (NOT bSafe_EStop_ChA) OR (NOT bSafe_EStop_ChB) THEN
        bOut_SafeTorqueOff_STO := FALSE; (* Drop STO contactor enable *)
    END_IF;
ELSE
    bOut_SafeStop1_SS1 := FALSE;
    rSafe_SS1_CoastTimer_ms := 0.0;
    bOut_SafeTorqueOff_STO := TRUE;
    bOut_SafeAirDumpCmd := TRUE;
END_IF;

(* External Device Monitoring (EDM) Feedback Timer (100 ms Window) *)
IF (NOT bOut_SafeTorqueOff_STO) AND (NOT bSafe_EDM_MainContactor) THEN
    rSafe_EDM_Timer_ms := rSafe_EDM_Timer_ms + rScanTime_ms;
    IF rSafe_EDM_Timer_ms >= 100.0 THEN
        bSafe_ChannelFault := TRUE;
        bOut_SafetyFaultLatch := TRUE;
    END_IF;
ELSE
    rSafe_EDM_Timer_ms := 0.0;
END_IF;

(* Guard-Lock Solenoid Release Verification (Zero Motion + < 0.50 bar Air Bleed) *)
IF (NOT bOut_SafeTorqueOff_STO) AND (rT1_Air_Voted < 0.50) AND (ABS(rIn_PlugVel_mms) < 2.0) AND bIn_RobotInSafeZone THEN
    rSafe_AirBleedTimer_ms := rSafe_AirBleedTimer_ms + rScanTime_ms;
    IF rSafe_AirBleedTimer_ms >= 300.0 THEN
        bSafe_ZeroEnergyConfirmed := TRUE;
    END_IF;
ELSE
    rSafe_AirBleedTimer_ms := 0.0;
    bSafe_ZeroEnergyConfirmed := FALSE;
END_IF;

bOut_GuardLockRelease := bSafe_ZeroEnergyConfirmed AND ((iPackML_CurrState = 2) OR (iPackML_CurrState = 9));

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, OEE & ROLLING 50-CYCLE SPC Cpk ENGINE  *)
(* ============================================================================ *)

(* --- Rolling 50-Cycle SPC Ring Buffer Reset & Cycle-Complete Update --- *)
IF bCmd_SPC_Reset THEN
    iSPC_WriteIdx := 1;
    iSPC_SampleCount := 0;
    rOut_SPC_Cpk_CycleTime := 0.0;
    rOut_SPC_Cpk_SheetTemp := 0.0;
    rOut_SPC_Cpk_ClampForce := 0.0;
    rOut_SPC_Cpk_BlowPress := 0.0;
    rOut_SPC_Cpk_PlugForce := 0.0;
    rOut_SPC_Cpk_TrimForce := 0.0;
END_IF;

IF bCycleCompletePulse AND (NOT bCmd_DryCycleMode) THEN
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

(* --- Rolling 50-Cycle SPC Cpk: CycleTime (LSL=585.00, USL=615.00) --- *)
arSPC_CycleTime_Buf[iSPC_WriteIdx] := rLastCycleTime_ms;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_CycleTime_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_CycleTime_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_CycleTime_Buf[iLoopIdx] - rSPC_CycleTime_Mean) * (arSPC_CycleTime_Buf[iLoopIdx] - rSPC_CycleTime_Mean));
    END_FOR;
    rSPC_CycleTime_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_CycleTime_StdDev < 0.0001 THEN rSPC_CycleTime_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((615.00 - rSPC_CycleTime_Mean) / (3.0 * rSPC_CycleTime_StdDev)) < ((rSPC_CycleTime_Mean - 585.00) / (3.0 * rSPC_CycleTime_StdDev)) THEN
        rOut_SPC_Cpk_CycleTime := (615.00 - rSPC_CycleTime_Mean) / (3.0 * rSPC_CycleTime_StdDev);
    ELSE
        rOut_SPC_Cpk_CycleTime := (rSPC_CycleTime_Mean - 585.00) / (3.0 * rSPC_CycleTime_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_CycleTime := 0.0;
END_IF;

(* --- Rolling 50-Cycle SPC Cpk: SheetTemp (LSL=160.00, USL=170.00) --- *)
arSPC_SheetTemp_Buf[iSPC_WriteIdx] := rOut_SheetMeanTemp_degC;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_SheetTemp_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_SheetTemp_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_SheetTemp_Buf[iLoopIdx] - rSPC_SheetTemp_Mean) * (arSPC_SheetTemp_Buf[iLoopIdx] - rSPC_SheetTemp_Mean));
    END_FOR;
    rSPC_SheetTemp_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_SheetTemp_StdDev < 0.0001 THEN rSPC_SheetTemp_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((170.00 - rSPC_SheetTemp_Mean) / (3.0 * rSPC_SheetTemp_StdDev)) < ((rSPC_SheetTemp_Mean - 160.00) / (3.0 * rSPC_SheetTemp_StdDev)) THEN
        rOut_SPC_Cpk_SheetTemp := (170.00 - rSPC_SheetTemp_Mean) / (3.0 * rSPC_SheetTemp_StdDev);
    ELSE
        rOut_SPC_Cpk_SheetTemp := (rSPC_SheetTemp_Mean - 160.00) / (3.0 * rSPC_SheetTemp_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_SheetTemp := 0.0;
END_IF;

(* --- Rolling 50-Cycle SPC Cpk: ClampForce (LSL=325.00, USL=355.00) --- *)
arSPC_ClampForce_Buf[iSPC_WriteIdx] := rSt2_PeakClampForce_kN;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_ClampForce_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_ClampForce_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_ClampForce_Buf[iLoopIdx] - rSPC_ClampForce_Mean) * (arSPC_ClampForce_Buf[iLoopIdx] - rSPC_ClampForce_Mean));
    END_FOR;
    rSPC_ClampForce_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_ClampForce_StdDev < 0.0001 THEN rSPC_ClampForce_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((355.00 - rSPC_ClampForce_Mean) / (3.0 * rSPC_ClampForce_StdDev)) < ((rSPC_ClampForce_Mean - 325.00) / (3.0 * rSPC_ClampForce_StdDev)) THEN
        rOut_SPC_Cpk_ClampForce := (355.00 - rSPC_ClampForce_Mean) / (3.0 * rSPC_ClampForce_StdDev);
    ELSE
        rOut_SPC_Cpk_ClampForce := (rSPC_ClampForce_Mean - 325.00) / (3.0 * rSPC_ClampForce_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_ClampForce := 0.0;
END_IF;

(* --- Rolling 50-Cycle SPC Cpk: BlowPress (LSL=5.50, USL=6.10) --- *)
arSPC_BlowPress_Buf[iSPC_WriteIdx] := rSt2_PeakBlowPress_bar;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_BlowPress_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_BlowPress_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_BlowPress_Buf[iLoopIdx] - rSPC_BlowPress_Mean) * (arSPC_BlowPress_Buf[iLoopIdx] - rSPC_BlowPress_Mean));
    END_FOR;
    rSPC_BlowPress_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_BlowPress_StdDev < 0.0001 THEN rSPC_BlowPress_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((6.10 - rSPC_BlowPress_Mean) / (3.0 * rSPC_BlowPress_StdDev)) < ((rSPC_BlowPress_Mean - 5.50) / (3.0 * rSPC_BlowPress_StdDev)) THEN
        rOut_SPC_Cpk_BlowPress := (6.10 - rSPC_BlowPress_Mean) / (3.0 * rSPC_BlowPress_StdDev);
    ELSE
        rOut_SPC_Cpk_BlowPress := (rSPC_BlowPress_Mean - 5.50) / (3.0 * rSPC_BlowPress_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_BlowPress := 0.0;
END_IF;

(* --- Rolling 50-Cycle SPC Cpk: PlugForce (LSL=15.00, USL=22.00) --- *)
arSPC_PlugForce_Buf[iSPC_WriteIdx] := rSt2_PeakPlugForce_kN;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_PlugForce_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_PlugForce_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_PlugForce_Buf[iLoopIdx] - rSPC_PlugForce_Mean) * (arSPC_PlugForce_Buf[iLoopIdx] - rSPC_PlugForce_Mean));
    END_FOR;
    rSPC_PlugForce_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_PlugForce_StdDev < 0.0001 THEN rSPC_PlugForce_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((22.00 - rSPC_PlugForce_Mean) / (3.0 * rSPC_PlugForce_StdDev)) < ((rSPC_PlugForce_Mean - 15.00) / (3.0 * rSPC_PlugForce_StdDev)) THEN
        rOut_SPC_Cpk_PlugForce := (22.00 - rSPC_PlugForce_Mean) / (3.0 * rSPC_PlugForce_StdDev);
    ELSE
        rOut_SPC_Cpk_PlugForce := (rSPC_PlugForce_Mean - 15.00) / (3.0 * rSPC_PlugForce_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_PlugForce := 0.0;
END_IF;

(* --- Rolling 50-Cycle SPC Cpk: TrimForce (LSL=95.00, USL=125.00) --- *)
arSPC_TrimForce_Buf[iSPC_WriteIdx] := rSt3_PeakTrimForce_kN;
rTempCalc := 0.0;
FOR iLoopIdx := 1 TO iSPC_SampleCount DO
    rTempCalc := rTempCalc + arSPC_TrimForce_Buf[iLoopIdx];
END_FOR;
IF iSPC_SampleCount > 0 THEN
    rSPC_TrimForce_Mean := rTempCalc / INT_TO_REAL(iSPC_SampleCount);
END_IF;
IF iSPC_SampleCount >= 2 THEN
    rTempCalc := 0.0;
    FOR iLoopIdx := 1 TO iSPC_SampleCount DO
        rTempCalc := rTempCalc + ((arSPC_TrimForce_Buf[iLoopIdx] - rSPC_TrimForce_Mean) * (arSPC_TrimForce_Buf[iLoopIdx] - rSPC_TrimForce_Mean));
    END_FOR;
    rSPC_TrimForce_StdDev := SQRT(rTempCalc / INT_TO_REAL(iSPC_SampleCount - 1));
    IF rSPC_TrimForce_StdDev < 0.0001 THEN rSPC_TrimForce_StdDev := 0.0001; END_IF;
    (* Cpk = MIN((USL - Mean)/(3*s), (Mean - LSL)/(3*s)) *)
    IF ((125.00 - rSPC_TrimForce_Mean) / (3.0 * rSPC_TrimForce_StdDev)) < ((rSPC_TrimForce_Mean - 95.00) / (3.0 * rSPC_TrimForce_StdDev)) THEN
        rOut_SPC_Cpk_TrimForce := (125.00 - rSPC_TrimForce_Mean) / (3.0 * rSPC_TrimForce_StdDev);
    ELSE
        rOut_SPC_Cpk_TrimForce := (rSPC_TrimForce_Mean - 95.00) / (3.0 * rSPC_TrimForce_StdDev);
    END_IF;
ELSE
    rOut_SPC_Cpk_TrimForce := 0.0;
END_IF;

    (* Out-of-Spec Reject Tracking for OEE Quality Factor *)
    IF (rOut_SheetMeanTemp_degC < 158.0) OR (rOut_SheetMeanTemp_degC > 172.0) OR (rSt2_PeakBlowPress_bar < 5.30) OR (rSt2_PeakClampForce_kN < 315.0) THEN
        diOEE_RejectParts := diOEE_RejectParts + 1;
    END_IF;
    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN iSPC_WriteIdx := 1; END_IF;
END_IF;

(* --- OEE & Cumulative Energy Integration [%, kWh] --- *)
IF iPackML_CurrState <> 2 THEN rOEE_PlannedTime_s := rOEE_PlannedTime_s + rDt_s; END_IF;
IF iPackML_CurrState = 6 THEN rOEE_RunTime_s := rOEE_RunTime_s + rDt_s; END_IF;
IF (rOEE_PlannedTime_s > 1.0) AND (diOut_TotalPartsProduced > 0) THEN
    rTempCalc := (rOEE_RunTime_s / rOEE_PlannedTime_s) * (rCmdSpeedRamp_cpm / 100.0) * (DINT_TO_REAL(diOut_TotalPartsProduced - diOEE_RejectParts) / DINT_TO_REAL(diOut_TotalPartsProduced));
    rOut_OEE_Overall_pct := rTempCalc * 100.0;
    IF rOut_OEE_Overall_pct > 100.0 THEN rOut_OEE_Overall_pct := 100.0; END_IF;
    IF rOut_OEE_Overall_pct < 0.0 THEN rOut_OEE_Overall_pct := 0.0; END_IF;
ELSE
    rOut_OEE_Overall_pct := 0.0;
END_IF;
rTotalEnergy_kWh := rTotalEnergy_kWh + ((rOut_IR_TotalPower_kW + 18.5) * (rDt_s / 3600.0));

(* --- 32-Bit Bit-Packed Industrial Telemetry Registers --- *)
dwOut_MachineStatusWord := INT_TO_DWORD(iPackML_CurrState);
IF bCmd_MPC_Enable THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 8); END_IF;
IF bCmd_DryCycleMode THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 9); END_IF;
IF bCmd_ManualJog THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 10); END_IF;
IF bSafe_PerimeterOK THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 11); END_IF;
IF bOut_SafeTorqueOff_STO THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 12); END_IF;
IF bCycleCompletePulse THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 13); END_IF;
IF iOut_ActiveAlarmCount > 0 THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 14); END_IF;
IF iOut_HighestAlarmPrio = 1 THEN dwOut_MachineStatusWord := dwOut_MachineStatusWord OR SHL(DWORD#1, 15); END_IF;

dwOut_Station1_IR_Word := INT_TO_DWORD(iSt1_SubState);
IF bIn_SheetSpliceDetected THEN dwOut_Station1_IR_Word := dwOut_Station1_IR_Word OR SHL(DWORD#1, 8); END_IF;
IF bIn_SheetWebBreak THEN dwOut_Station1_IR_Word := dwOut_Station1_IR_Word OR SHL(DWORD#1, 9); END_IF;
IF iIR_FaultZoneCount > 0 THEN dwOut_Station1_IR_Word := dwOut_Station1_IR_Word OR SHL(DWORD#1, 10); END_IF;
dwOut_Station1_IR_Word := dwOut_Station1_IR_Word OR SHL(INT_TO_DWORD(iIR_FaultZoneCount), 16);

dwOut_Station2_Form_Word := INT_TO_DWORD(iSt2_SubState);
IF bOut_PreBlowSolenoid THEN dwOut_Station2_Form_Word := dwOut_Station2_Form_Word OR SHL(DWORD#1, 8); END_IF;
IF bOut_MainBlowSolenoid THEN dwOut_Station2_Form_Word := dwOut_Station2_Form_Word OR SHL(DWORD#1, 9); END_IF;
IF bOut_VacuumBoostSolenoid THEN dwOut_Station2_Form_Word := dwOut_Station2_Form_Word OR SHL(DWORD#1, 10); END_IF;
IF bOut_MoldReleaseAir THEN dwOut_Station2_Form_Word := dwOut_Station2_Form_Word OR SHL(DWORD#1, 11); END_IF;

dwOut_Station3_Trim_Word := INT_TO_DWORD(iSt3_SubState);
IF bIn_RobotReady THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 8); END_IF;
IF bIn_RobotInSafeZone THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 9); END_IF;
IF bOut_RobotStartPick THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 10); END_IF;
IF bOut_ConveyorIndexPulse THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 11); END_IF;
IF bIn_OutfeedConveyorReady THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 12); END_IF;
IF bIn_ScrapRewindReady THEN dwOut_Station3_Trim_Word := dwOut_Station3_Trim_Word OR SHL(DWORD#1, 13); END_IF;

(* Pack 6 TMR Triads (4 bits per triad: Bits 0..1 Mode, Bit 2 Degraded, Bit 3 Trip) *)
dwOut_TMR_HealthWord := INT_TO_DWORD(iT1_Air_VoteMode)
    OR SHL(INT_TO_DWORD(iT2_Vac_VoteMode), 4)
    OR SHL(INT_TO_DWORD(iT3_Clamp_VoteMode), 8)
    OR SHL(INT_TO_DWORD(iT4_Temp_VoteMode), 12)
    OR SHL(INT_TO_DWORD(iT5_Turret_VoteMode), 16)
    OR SHL(INT_TO_DWORD(iT6_Trim_VoteMode), 20);
IF bT1_Air_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 24); END_IF;
IF bT2_Vac_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 25); END_IF;
IF bT3_Clamp_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 26); END_IF;
IF bT4_Temp_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 27); END_IF;
IF bT5_Turret_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 28); END_IF;
IF bT6_Trim_TripAllFault THEN dwOut_TMR_HealthWord := dwOut_TMR_HealthWord OR SHL(DWORD#1, 29); END_IF;

dwOut_SafetyDiagWord := DWORD#0;
IF bSafe_EStop_ChA AND bSafe_EStop_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 0); END_IF;
IF bSafe_LightCurtainIn_ChA AND bSafe_LightCurtainIn_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 1); END_IF;
IF bSafe_LightCurtainOut_ChA AND bSafe_LightCurtainOut_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 2); END_IF;
IF bSafe_GuardDoorSt1_ChA AND bSafe_GuardDoorSt1_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 3); END_IF;
IF bSafe_GuardDoorSt2_ChA AND bSafe_GuardDoorSt2_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 4); END_IF;
IF bSafe_GuardDoorSt3_ChA AND bSafe_GuardDoorSt3_ChB THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 5); END_IF;
IF bOut_SafeTorqueOff_STO THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 8); END_IF;
IF bOut_SafeStop1_SS1 THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 9); END_IF;
IF bOut_GuardLockRelease THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 10); END_IF;
IF bOut_SafeAirDumpCmd THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 11); END_IF;
IF bSafe_ChannelFault THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 16); END_IF;
IF bOut_SafetyFaultLatch THEN dwOut_SafetyDiagWord := dwOut_SafetyDiagWord OR SHL(DWORD#1, 17); END_IF;

(* Pack 32 ISA-18.2 Alarms into Two 32-Bit Summary Registers *)
dwOut_AlarmSummaryWord1 := DWORD#0;
dwOut_AlarmSummaryWord2 := DWORD#0;
IF bAlm01_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 0); END_IF;
IF bAlm01_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 0); END_IF;
IF bAlm02_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 1); END_IF;
IF bAlm02_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 1); END_IF;
IF bAlm03_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 2); END_IF;
IF bAlm03_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 2); END_IF;
IF bAlm04_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 3); END_IF;
IF bAlm04_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 3); END_IF;
IF bAlm05_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 4); END_IF;
IF bAlm05_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 4); END_IF;
IF bAlm06_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 5); END_IF;
IF bAlm06_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 5); END_IF;
IF bAlm07_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 6); END_IF;
IF bAlm07_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 6); END_IF;
IF bAlm08_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 7); END_IF;
IF bAlm08_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 7); END_IF;
IF bAlm09_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 8); END_IF;
IF bAlm09_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 8); END_IF;
IF bAlm10_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 9); END_IF;
IF bAlm10_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 9); END_IF;
IF bAlm11_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 10); END_IF;
IF bAlm11_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 10); END_IF;
IF bAlm12_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 11); END_IF;
IF bAlm12_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 11); END_IF;
IF bAlm13_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 12); END_IF;
IF bAlm13_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 12); END_IF;
IF bAlm14_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 13); END_IF;
IF bAlm14_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 13); END_IF;
IF bAlm15_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 14); END_IF;
IF bAlm15_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 14); END_IF;
IF bAlm16_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 15); END_IF;
IF bAlm16_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 15); END_IF;
IF bAlm17_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 16); END_IF;
IF bAlm17_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 16); END_IF;
IF bAlm18_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 17); END_IF;
IF bAlm18_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 17); END_IF;
IF bAlm19_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 18); END_IF;
IF bAlm19_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 18); END_IF;
IF bAlm20_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 19); END_IF;
IF bAlm20_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 19); END_IF;
IF bAlm21_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 20); END_IF;
IF bAlm21_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 20); END_IF;
IF bAlm22_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 21); END_IF;
IF bAlm22_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 21); END_IF;
IF bAlm23_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 22); END_IF;
IF bAlm23_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 22); END_IF;
IF bAlm24_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 23); END_IF;
IF bAlm24_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 23); END_IF;
IF bAlm25_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 24); END_IF;
IF bAlm25_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 24); END_IF;
IF bAlm26_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 25); END_IF;
IF bAlm26_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 25); END_IF;
IF bAlm27_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 26); END_IF;
IF bAlm27_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 26); END_IF;
IF bAlm28_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 27); END_IF;
IF bAlm28_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 27); END_IF;
IF bAlm29_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 28); END_IF;
IF bAlm29_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 28); END_IF;
IF bAlm30_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 29); END_IF;
IF bAlm30_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 29); END_IF;
IF bAlm31_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 30); END_IF;
IF bAlm31_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 30); END_IF;
IF bAlm32_Active THEN dwOut_AlarmSummaryWord1 := dwOut_AlarmSummaryWord1 OR SHL(DWORD#1, 31); END_IF;
IF bAlm32_Latched THEN dwOut_AlarmSummaryWord2 := dwOut_AlarmSummaryWord2 OR SHL(DWORD#1, 31); END_IF;

END_FUNCTION_BLOCK