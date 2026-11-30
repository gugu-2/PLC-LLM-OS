FUNCTION_BLOCK FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam
(* ============================================================================ *)
(* ASSET        : 3,500-Ton (35,000 kN) Direct Aluminum Extrusion Press         *)
(* CONTROL ARCH : Dynamic Isothermal Ram Speed MPC + 8x8 State-Space Observer   *)
(* SUBSYSTEMS   : 315-bar Main Hydraulic Ram, 4-Zone 450 deg C Container,       *)
(*                Multi-Wavelength Exit Pyrometer, LN2 Die Cooling Injection,   *)
(*                Cat 4 PL e Safety Enclosure & Pre-Fill Decompression SIF      *)
(* STANDARDS    : IEC 61131-3, ISA-TR88.00.02 (PackML), ANSI/ISA-18.2,          *)
(*                ISO 13849-1 Cat 4 PL e, IEC 61508 2oo3 TMR Architecture       *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Operator & Supervisory PackML Commands --- *)
    bCmd_Start                  : BOOL := FALSE;      (* PackML Start Cycle Request [bool] *)
    bCmd_Stop                   : BOOL := FALSE;      (* PackML Controlled Stop Request [bool] *)
    bCmd_Hold                   : BOOL := FALSE;      (* PackML Hold Cycle Request [bool] *)
    bCmd_Unhold                 : BOOL := FALSE;      (* PackML Unhold Resume Request [bool] *)
    bCmd_Suspend                : BOOL := FALSE;      (* PackML Upstream/Downstream Suspend [bool] *)
    bCmd_Unsuspend              : BOOL := FALSE;      (* PackML Unsuspend Request [bool] *)
    bCmd_Reset                  : BOOL := FALSE;      (* PackML Fault & State Reset [bool] *)
    bCmd_Abort                  : BOOL := FALSE;      (* PackML Immediate Abort Command [bool] *)
    bCmd_Clear                  : BOOL := FALSE;      (* PackML Clear Aborted State [bool] *)
    bMode_IsothermalMPC         : BOOL := TRUE;       (* Enable Receding-Horizon Isothermal MPC [bool] *)
    bMode_DryCycleTest          : BOOL := FALSE;      (* Dry Cycle Without Billet Load [bool] *)
    bCmd_AlarmAckAll            : BOOL := FALSE;      (* ISA-18.2 Operator Acknowledge All [bool] *)
    bCmd_BilletLoaded           : BOOL := FALSE;      (* Billet Loader Handshake In-Position [bool] *)
    bCmd_PullerReady            : BOOL := TRUE;       (* Runout Table Double-Puller Ready [bool] *)

    (* --- Billet & Die Recipe Metallurgy Parameters --- *)
    iAlloyCode                  : INT := 6061;        (* Aluminum Alloy Grade Code 6061/6082/7075 [id] *)
    rSP_ExitTemp_degC           : REAL := 515.0;      (* Target Isothermal Profile Exit Temperature [deg C] *)
    rSP_RamSpeedBase_mm_s       : REAL := 12.5;       (* Nominal Extrusion Ram Speed Setpoint [mm/s] *)
    rSP_MaxRamPressure_bar      : REAL := 315.0;      (* Main Cylinder Maximum Allowed Pressure [bar] *)
    rSP_ContainerZone1_degC     : REAL := 445.0;      (* Container Zone 1 Rear Setpoint [deg C] *)
    rSP_ContainerZone2_degC     : REAL := 450.0;      (* Container Zone 2 Mid-Rear Setpoint [deg C] *)
    rSP_ContainerZone3_degC     : REAL := 452.0;      (* Container Zone 3 Mid-Front Setpoint [deg C] *)
    rSP_ContainerZone4_degC     : REAL := 455.0;      (* Container Zone 4 Die-End Setpoint [deg C] *)
    rSP_N2FlowNominal_kg_min    : REAL := 4.5;        (* Liquid Nitrogen Die Cooling Base Flow [kg/min] *)
    rParam_BilletLength_mm      : REAL := 1050.0;     (* Initial Heated Billet Length [mm] *)
    rParam_BilletDiam_mm        : REAL := 254.0;      (* Nominal Billet Diameter 10-inch [mm] *)
    rParam_BilletFrontTemp_degC : REAL := 482.0;      (* Induction Furnace Billet Nose Temp [deg C] *)
    rParam_BilletRearTemp_degC  : REAL := 438.0;      (* Induction Furnace Billet Tail Taper Temp [deg C] *)
    rParam_ExtrusionRatio       : REAL := 38.5;       (* Die Reduction Ratio A_container / A_profile [-] *)
    rParam_ButtTarget_mm        : REAL := 28.0;       (* Target Discard Butt Thickness [mm] *)
    rParam_FlowStressK0_MPa     : REAL := 48.0;       (* Constitutive Flow Stress Pre-Factor [MPa] *)
    rParam_SampleTime_ms        : REAL := 20.0;       (* Deterministic PLC Scan Period [ms] *)

    (* --- 2oo3 TMR Triad 1: Main Ram Linear Position Transducers [mm] --- *)
    rRamPos_ChA_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch A [mm] *)
    rRamPos_ChB_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch B [mm] *)
    rRamPos_ChC_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch C [mm] *)

    (* --- 2oo3 TMR Triad 2: Main Hydraulic Cylinder Pressure Transducers [bar] --- *)
    rMainPress_ChA_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch A [bar] *)
    rMainPress_ChB_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch B [bar] *)
    rMainPress_ChC_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch C [bar] *)

    (* --- 2oo3 TMR Triad 3: Non-Contact Multi-Wavelength Optical Exit Pyrometers [deg C] --- *)
    rExitPyro_ChA_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch A [deg C] *)
    rExitPyro_ChB_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch B [deg C] *)
    rExitPyro_ChC_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch C [deg C] *)

    (* --- 2oo3 TMR Triad 4: Container Zone 4 Die-End Thermal Sensors [deg C] --- *)
    rContZ4Temp_ChA_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch A [deg C] *)
    rContZ4Temp_ChB_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch B [deg C] *)
    rContZ4Temp_ChC_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch C [deg C] *)

    (* --- 2oo3 TMR Triad 5: Cryogenic LN2 Die Cooling Mass Flow Sensors [kg/min] --- *)
    rN2Flow_ChA_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch A [kg/min] *)
    rN2Flow_ChB_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch B [kg/min] *)
    rN2Flow_ChC_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch C [kg/min] *)

    (* --- 2oo3 TMR Triad 6: Hydraulic Reservoir Bulk Oil Temperature [deg C] --- *)
    rOilTemp_ChA_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch A [deg C] *)
    rOilTemp_ChB_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch B [deg C] *)
    rOilTemp_ChC_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch C [deg C] *)

    (* --- Additional Process Feedback Sensors --- *)
    rContZ1Temp_degC            : REAL := 445.0;      (* Container Zone 1 Rear Liner Temp [deg C] *)
    rContZ2Temp_degC            : REAL := 450.0;      (* Container Zone 2 Mid-Rear Liner Temp [deg C] *)
    rContZ3Temp_degC            : REAL := 452.0;      (* Container Zone 3 Mid-Front Liner Temp [deg C] *)
    rSideCylPress_bar           : REAL := 25.0;       (* Side Advance/Return Cylinders Pressure [bar] *)
    rContSealPress_bar          : REAL := 210.0;      (* Container Sealing Cylinder Pressure [bar] *)
    rPreFillPilotPress_bar      : REAL := 12.0;       (* Pre-Fill Valve Pilot Line Pressure [bar] *)
    rDieBolsterTemp_degC        : REAL := 440.0;      (* Die Stack / Bolster Core Temperature [deg C] *)
    rPullerForce_kN             : REAL := 4.2;        (* Runout Table Puller Actual Tension [kN] *)
    rPullerSpeed_m_min          : REAL := 28.8;       (* Runout Table Puller Linear Speed [m/min] *)
    rPyroEmissivityQual_pct     : REAL := 96.5;       (* Multi-Wavelength Pyrometer Signal Quality [%] *)
    rN2SupplyPress_bar          : REAL := 8.5;        (* Cryogenic LN2 Header Pressure [bar] *)
    rAmbientO2_pct              : REAL := 20.9;       (* Press Pit Oxygen Concentration [%] *)

    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Inputs --- *)
    bSIF_EStop_Ch1              : BOOL := TRUE;       (* Dual-Channel E-Stop Loop Ch1 NC [bool] *)
    bSIF_EStop_Ch2              : BOOL := TRUE;       (* Dual-Channel E-Stop Loop Ch2 NC [bool] *)
    bSIF_LightCurtain_Ch1       : BOOL := TRUE;       (* Front Loader Safety Light Curtain Ch1 [bool] *)
    bSIF_LightCurtain_Ch2       : BOOL := TRUE;       (* Front Loader Safety Light Curtain Ch2 [bool] *)
    bSIF_EnclosureGate_Ch1      : BOOL := TRUE;       (* Press Perimeter Safety Gate Ch1 [bool] *)
    bSIF_EnclosureGate_Ch2      : BOOL := TRUE;       (* Press Perimeter Safety Gate Ch2 [bool] *)
    bSIF_DieSlideLock_Ch1       : BOOL := TRUE;       (* Die Slide Mechanical Lock Sensor Ch1 [bool] *)
    bSIF_DieSlideLock_Ch2       : BOOL := TRUE;       (* Die Slide Mechanical Lock Sensor Ch2 [bool] *)
    bSIF_PreFillClosed_Ch1      : BOOL := TRUE;       (* Pre-Fill Valve Proven Closed Ch1 [bool] *)
    bSIF_PreFillClosed_Ch2      : BOOL := TRUE;       (* Pre-Fill Valve Proven Closed Ch2 [bool] *)
    bSIF_PumpContactorEDM_Ch1   : BOOL := FALSE;      (* Main Pump Safety Contactor EDM Ch1 [bool] *)
    bSIF_PumpContactorEDM_Ch2   : BOOL := FALSE;      (* Main Pump Safety Contactor EDM Ch2 [bool] *)
    bSIF_ResetSafety            : BOOL := FALSE;      (* Momentary Safety Relay Reset Pushbutton [bool] *)
END_VAR

VAR_OUTPUT
    (* --- Primary Hydraulic & Thermal Actuator Commands --- *)
    rOut_MainRamValve_pct       : REAL := 0.0;        (* Main Ram Servo-Proportional Valve Command [%] *)
    rOut_MainPumpSwash_pct      : REAL := 0.0;        (* Axial-Piston Pump Array Swashplate Angle [%] *)
    rOut_PropReliefSet_bar      : REAL := 315.0;      (* Proportional Main Relief Pressure Limit [bar] *)
    rOut_PreFillDecomp_pct      : REAL := 0.0;        (* Pre-Fill Decompression Proportional Valve [%] *)
    bOut_PreFillMainOpen        : BOOL := FALSE;      (* Main Pre-Fill Cartridge Solenoid Open [bool] *)
    bOut_ContainerSealCmd       : BOOL := FALSE;      (* Container Hydraulic Lock & Seal Command [bool] *)
    bOut_ButtShearCmd           : BOOL := FALSE;      (* Hydraulic Butt Shear Blade Down Command [bool] *)
    rOut_ContZ1HeatPower_pct    : REAL := 0.0;        (* Container Zone 1 Induction SSR Power [%] *)
    rOut_ContZ2HeatPower_pct    : REAL := 0.0;        (* Container Zone 2 Induction SSR Power [%] *)
    rOut_ContZ3HeatPower_pct    : REAL := 0.0;        (* Container Zone 3 Induction SSR Power [%] *)
    rOut_ContZ4HeatPower_pct    : REAL := 0.0;        (* Container Zone 4 Induction SSR Power [%] *)
    rOut_N2DieCoolingValve_pct  : REAL := 0.0;        (* Cryogenic LN2 Proportional Injection Valve [%] *)
    rOut_PullerSpeedRef_m_min   : REAL := 0.0;        (* Synchronized Profile Exit Puller Speed Ref [m/min] *)
    rOut_PullerTensionRef_kN    : REAL := 0.0;        (* Puller Constant Tension Feedforward Ref [kN] *)
    bOut_SafeTorqueOff_En       : BOOL := FALSE;      (* Cat 4 PL e Hydraulic Pump STO Enable [bool] *)
    bOut_SafetyDumpValve_En     : BOOL := FALSE;      (* Cat 4 PL e Dual-Redundant Dump Valve Enable [bool] *)

    (* --- Process Observers & Voted Measurements --- *)
    rVal_RamPosVoted_mm         : REAL := 0.0;        (* 2oo3 Voted Main Ram Position [mm] *)
    rVal_RamSpeedEst_mm_s       : REAL := 0.0;        (* State-Space Observed Ram Speed [mm/s] *)
    rVal_MainPressVoted_bar     : REAL := 0.0;        (* 2oo3 Voted Main Cylinder Pressure [bar] *)
    rVal_MainThrust_kN          : REAL := 0.0;        (* Computed Hydraulic Extrusion Force [kN] *)
    rVal_ExitTempVoted_degC     : REAL := 515.0;      (* 2oo3 Voted Profile Exit Pyrometer Temp [deg C] *)
    rVal_DeformZoneTemp_degC    : REAL := 490.0;      (* Observer Estimated Die Deformation Temp [deg C] *)
    rVal_AdiabaticHeat_kW       : REAL := 0.0;        (* Estimated Plastic Work & Shear Heat Rate [kW] *)
    rVal_ProfileSpeed_m_min     : REAL := 0.0;        (* Predicted Profile Exit Velocity [m/min] *)
    rVal_MPC_CostJ              : REAL := 0.0;        (* Receding-Horizon MPC Optimal Objective J [-] *)
    rVal_ThermalEnergy_kJ       : REAL := 0.0;        (* Cumulative Billet Extrusion Work [kJ] *)

    (* --- PackML, Safety, Alarm & SPC Status Outputs --- *)
    iSts_PackMLState            : INT := 2;           (* Current ISA-TR88 PackML State Code [id] *)
    iSts_ExecutePhase           : INT := 0;           (* Current 10-Stage Extrusion Sub-Phase [id] *)
    bSts_SafetyHealthy          : BOOL := FALSE;      (* ISO 13849-1 Cat 4 PL e Safety Chain Healthy [bool] *)
    bSts_AnyCriticalAlarm       : BOOL := FALSE;      (* ISA-18.2 Priority 1 Critical Alarm Active [bool] *)
    iSts_ActiveAlarmCount       : INT := 0;           (* Total Active ISA-18.2 Process Alarms [cnt] *)
    rSts_SPC_ExitTemp_Cpk       : REAL := 1.67;       (* Rolling 50-Billet Exit Temp Cpk Index [-] *)
    rSts_SPC_BreakPress_Cpk     : REAL := 1.50;       (* Rolling 50-Billet Breakthrough Pressure Cpk [-] *)
    dwTelemetry_StatusWord      : DWORD := 16#0;      (* 32-bit Packed Press Operational Status [hex] *)
    dwTelemetry_AlarmWord       : DWORD := 16#0;      (* 32-bit Packed ISA-18.2 Alarm Matrix [hex] *)
    dwTelemetry_SafetyWord      : DWORD := 16#0;      (* 32-bit Packed Cat 4 PL e SIF Diagnostics [hex] *)
    dwTelemetry_TMRDiagWord     : DWORD := 16#0;      (* 32-bit Packed 2oo3 TMR Channel Health [hex] *)
    dwTelemetry_ThermalWord     : DWORD := 16#0;      (* 32-bit Packed Container & LN2 Thermal Status [hex] *)
    dwTelemetry_HydraulicWord   : DWORD := 16#0;      (* 32-bit Packed Hydraulic & MPC Solver Status [hex] *)
END_VAR

VAR
    (* --- Initialization & Scan Timing --- *)
    bInitialized                : BOOL := FALSE;      (* One-Shot Matrix & Buffer Init Flag [bool] *)
    rTs_sec                     : REAL := 0.020;      (* Discrete Control Scan Period [s] *)
    diScanCounter               : DINT := 0;          (* Monotonic PLC Execution Counter [cnt] *)
    iIdx                        : INT := 0;           (* Generic Loop Index i [-] *)
    jIdx                        : INT := 0;           (* Generic Loop Index j [-] *)
    kIdx                        : INT := 0;           (* Generic Loop Index k [-] *)
    rTempCalc                   : REAL := 0.0;        (* Scratchpad Floating-Point Register [-] *)
    rRamPosPrev_mm              : REAL := 0.0;        (* Previous Scan Ram Position [mm] *)
    rRamSpeedRaw_mm_s           : REAL := 0.0;        (* Finite-Difference Ram Velocity [mm/s] *)
    rRamArea_m2                 : REAL := 1.1111;     (* Main Cylinder Bore Area (3500T @ 315 bar) [m2] *)
    rContArea_m2                : REAL := 0.053913;   (* Container Bore Cross-Section (262 mm) [m2] *)

    (* --- 2oo3 Triple Modular Redundancy (TMR) Voting Structures (6 Triads) --- *)
    rT1_RamPos_ChA_Val            : REAL := 0.0;        (* T1_RamPos Channel A Latched [mm] *)
    rT1_RamPos_ChB_Val            : REAL := 0.0;        (* T1_RamPos Channel B Latched [mm] *)
    rT1_RamPos_ChC_Val            : REAL := 0.0;        (* T1_RamPos Channel C Latched [mm] *)
    rT1_RamPos_Voted              : REAL := 0.0;        (* T1_RamPos Final Voted Output [mm] *)
    rT1_RamPos_PrevVoted          : REAL := 0.0;        (* T1_RamPos Previous Cycle Output [mm] *)
    rT1_RamPos_Tol                : REAL := 2.5;      (* T1_RamPos Discrepancy Tolerance [mm] *)
    bT1_RamPos_ChA_OOR            : BOOL := FALSE;      (* T1_RamPos Channel A Out-of-Range [bool] *)
    bT1_RamPos_ChB_OOR            : BOOL := FALSE;      (* T1_RamPos Channel B Out-of-Range [bool] *)
    bT1_RamPos_ChC_OOR            : BOOL := FALSE;      (* T1_RamPos Channel C Out-of-Range [bool] *)
    bT1_RamPos_Disc_AB            : BOOL := FALSE;      (* T1_RamPos Discrepancy A-B Active [bool] *)
    bT1_RamPos_Disc_BC            : BOOL := FALSE;      (* T1_RamPos Discrepancy B-C Active [bool] *)
    bT1_RamPos_Disc_AC            : BOOL := FALSE;      (* T1_RamPos Discrepancy A-C Active [bool] *)
    bT1_RamPos_ChA_Fault          : BOOL := FALSE;      (* T1_RamPos Channel A Latched Fault [bool] *)
    bT1_RamPos_ChB_Fault          : BOOL := FALSE;      (* T1_RamPos Channel B Latched Fault [bool] *)
    bT1_RamPos_ChC_Fault          : BOOL := FALSE;      (* T1_RamPos Channel C Latched Fault [bool] *)
    bT1_RamPos_Degraded_1oo2      : BOOL := FALSE;      (* T1_RamPos Bumpless 1oo2 Degraded Mode [bool] *)
    bT1_RamPos_TotalLoss_0oo3     : BOOL := FALSE;      (* T1_RamPos Complete Triad Loss [bool] *)
    rT1_RamPos_BumpOffset         : REAL := 0.0;        (* T1_RamPos Bumpless Transfer Decay Offset [mm] *)
    iT1_RamPos_DiscAB_Tmr_ms      : REAL := 0.0;        (* T1_RamPos A-B Discrepancy Timer [ms] *)
    iT1_RamPos_DiscBC_Tmr_ms      : REAL := 0.0;        (* T1_RamPos B-C Discrepancy Timer [ms] *)
    iT1_RamPos_DiscAC_Tmr_ms      : REAL := 0.0;        (* T1_RamPos A-C Discrepancy Timer [ms] *)
    iT1_RamPos_QualityCode        : INT := 3;           (* T1_RamPos Redundancy Grade 3/2/1/0 [-] *)
    rT2_MainPress_ChA_Val            : REAL := 0.0;        (* T2_MainPress Channel A Latched [bar] *)
    rT2_MainPress_ChB_Val            : REAL := 0.0;        (* T2_MainPress Channel B Latched [bar] *)
    rT2_MainPress_ChC_Val            : REAL := 0.0;        (* T2_MainPress Channel C Latched [bar] *)
    rT2_MainPress_Voted              : REAL := 0.0;        (* T2_MainPress Final Voted Output [bar] *)
    rT2_MainPress_PrevVoted          : REAL := 0.0;        (* T2_MainPress Previous Cycle Output [bar] *)
    rT2_MainPress_Tol                : REAL := 4.0;      (* T2_MainPress Discrepancy Tolerance [bar] *)
    bT2_MainPress_ChA_OOR            : BOOL := FALSE;      (* T2_MainPress Channel A Out-of-Range [bool] *)
    bT2_MainPress_ChB_OOR            : BOOL := FALSE;      (* T2_MainPress Channel B Out-of-Range [bool] *)
    bT2_MainPress_ChC_OOR            : BOOL := FALSE;      (* T2_MainPress Channel C Out-of-Range [bool] *)
    bT2_MainPress_Disc_AB            : BOOL := FALSE;      (* T2_MainPress Discrepancy A-B Active [bool] *)
    bT2_MainPress_Disc_BC            : BOOL := FALSE;      (* T2_MainPress Discrepancy B-C Active [bool] *)
    bT2_MainPress_Disc_AC            : BOOL := FALSE;      (* T2_MainPress Discrepancy A-C Active [bool] *)
    bT2_MainPress_ChA_Fault          : BOOL := FALSE;      (* T2_MainPress Channel A Latched Fault [bool] *)
    bT2_MainPress_ChB_Fault          : BOOL := FALSE;      (* T2_MainPress Channel B Latched Fault [bool] *)
    bT2_MainPress_ChC_Fault          : BOOL := FALSE;      (* T2_MainPress Channel C Latched Fault [bool] *)
    bT2_MainPress_Degraded_1oo2      : BOOL := FALSE;      (* T2_MainPress Bumpless 1oo2 Degraded Mode [bool] *)
    bT2_MainPress_TotalLoss_0oo3     : BOOL := FALSE;      (* T2_MainPress Complete Triad Loss [bool] *)
    rT2_MainPress_BumpOffset         : REAL := 0.0;        (* T2_MainPress Bumpless Transfer Decay Offset [bar] *)
    iT2_MainPress_DiscAB_Tmr_ms      : REAL := 0.0;        (* T2_MainPress A-B Discrepancy Timer [ms] *)
    iT2_MainPress_DiscBC_Tmr_ms      : REAL := 0.0;        (* T2_MainPress B-C Discrepancy Timer [ms] *)
    iT2_MainPress_DiscAC_Tmr_ms      : REAL := 0.0;        (* T2_MainPress A-C Discrepancy Timer [ms] *)
    iT2_MainPress_QualityCode        : INT := 3;           (* T2_MainPress Redundancy Grade 3/2/1/0 [-] *)
    rT3_ExitPyro_ChA_Val            : REAL := 0.0;        (* T3_ExitPyro Channel A Latched [deg C] *)
    rT3_ExitPyro_ChB_Val            : REAL := 0.0;        (* T3_ExitPyro Channel B Latched [deg C] *)
    rT3_ExitPyro_ChC_Val            : REAL := 0.0;        (* T3_ExitPyro Channel C Latched [deg C] *)
    rT3_ExitPyro_Voted              : REAL := 0.0;        (* T3_ExitPyro Final Voted Output [deg C] *)
    rT3_ExitPyro_PrevVoted          : REAL := 0.0;        (* T3_ExitPyro Previous Cycle Output [deg C] *)
    rT3_ExitPyro_Tol                : REAL := 4.5;      (* T3_ExitPyro Discrepancy Tolerance [deg C] *)
    bT3_ExitPyro_ChA_OOR            : BOOL := FALSE;      (* T3_ExitPyro Channel A Out-of-Range [bool] *)
    bT3_ExitPyro_ChB_OOR            : BOOL := FALSE;      (* T3_ExitPyro Channel B Out-of-Range [bool] *)
    bT3_ExitPyro_ChC_OOR            : BOOL := FALSE;      (* T3_ExitPyro Channel C Out-of-Range [bool] *)
    bT3_ExitPyro_Disc_AB            : BOOL := FALSE;      (* T3_ExitPyro Discrepancy A-B Active [bool] *)
    bT3_ExitPyro_Disc_BC            : BOOL := FALSE;      (* T3_ExitPyro Discrepancy B-C Active [bool] *)
    bT3_ExitPyro_Disc_AC            : BOOL := FALSE;      (* T3_ExitPyro Discrepancy A-C Active [bool] *)
    bT3_ExitPyro_ChA_Fault          : BOOL := FALSE;      (* T3_ExitPyro Channel A Latched Fault [bool] *)
    bT3_ExitPyro_ChB_Fault          : BOOL := FALSE;      (* T3_ExitPyro Channel B Latched Fault [bool] *)
    bT3_ExitPyro_ChC_Fault          : BOOL := FALSE;      (* T3_ExitPyro Channel C Latched Fault [bool] *)
    bT3_ExitPyro_Degraded_1oo2      : BOOL := FALSE;      (* T3_ExitPyro Bumpless 1oo2 Degraded Mode [bool] *)
    bT3_ExitPyro_TotalLoss_0oo3     : BOOL := FALSE;      (* T3_ExitPyro Complete Triad Loss [bool] *)
    rT3_ExitPyro_BumpOffset         : REAL := 0.0;        (* T3_ExitPyro Bumpless Transfer Decay Offset [deg C] *)
    iT3_ExitPyro_DiscAB_Tmr_ms      : REAL := 0.0;        (* T3_ExitPyro A-B Discrepancy Timer [ms] *)
    iT3_ExitPyro_DiscBC_Tmr_ms      : REAL := 0.0;        (* T3_ExitPyro B-C Discrepancy Timer [ms] *)
    iT3_ExitPyro_DiscAC_Tmr_ms      : REAL := 0.0;        (* T3_ExitPyro A-C Discrepancy Timer [ms] *)
    iT3_ExitPyro_QualityCode        : INT := 3;           (* T3_ExitPyro Redundancy Grade 3/2/1/0 [-] *)
    rT4_ContZ4_ChA_Val            : REAL := 0.0;        (* T4_ContZ4 Channel A Latched [deg C] *)
    rT4_ContZ4_ChB_Val            : REAL := 0.0;        (* T4_ContZ4 Channel B Latched [deg C] *)
    rT4_ContZ4_ChC_Val            : REAL := 0.0;        (* T4_ContZ4 Channel C Latched [deg C] *)
    rT4_ContZ4_Voted              : REAL := 0.0;        (* T4_ContZ4 Final Voted Output [deg C] *)
    rT4_ContZ4_PrevVoted          : REAL := 0.0;        (* T4_ContZ4 Previous Cycle Output [deg C] *)
    rT4_ContZ4_Tol                : REAL := 3.5;      (* T4_ContZ4 Discrepancy Tolerance [deg C] *)
    bT4_ContZ4_ChA_OOR            : BOOL := FALSE;      (* T4_ContZ4 Channel A Out-of-Range [bool] *)
    bT4_ContZ4_ChB_OOR            : BOOL := FALSE;      (* T4_ContZ4 Channel B Out-of-Range [bool] *)
    bT4_ContZ4_ChC_OOR            : BOOL := FALSE;      (* T4_ContZ4 Channel C Out-of-Range [bool] *)
    bT4_ContZ4_Disc_AB            : BOOL := FALSE;      (* T4_ContZ4 Discrepancy A-B Active [bool] *)
    bT4_ContZ4_Disc_BC            : BOOL := FALSE;      (* T4_ContZ4 Discrepancy B-C Active [bool] *)
    bT4_ContZ4_Disc_AC            : BOOL := FALSE;      (* T4_ContZ4 Discrepancy A-C Active [bool] *)
    bT4_ContZ4_ChA_Fault          : BOOL := FALSE;      (* T4_ContZ4 Channel A Latched Fault [bool] *)
    bT4_ContZ4_ChB_Fault          : BOOL := FALSE;      (* T4_ContZ4 Channel B Latched Fault [bool] *)
    bT4_ContZ4_ChC_Fault          : BOOL := FALSE;      (* T4_ContZ4 Channel C Latched Fault [bool] *)
    bT4_ContZ4_Degraded_1oo2      : BOOL := FALSE;      (* T4_ContZ4 Bumpless 1oo2 Degraded Mode [bool] *)
    bT4_ContZ4_TotalLoss_0oo3     : BOOL := FALSE;      (* T4_ContZ4 Complete Triad Loss [bool] *)
    rT4_ContZ4_BumpOffset         : REAL := 0.0;        (* T4_ContZ4 Bumpless Transfer Decay Offset [deg C] *)
    iT4_ContZ4_DiscAB_Tmr_ms      : REAL := 0.0;        (* T4_ContZ4 A-B Discrepancy Timer [ms] *)
    iT4_ContZ4_DiscBC_Tmr_ms      : REAL := 0.0;        (* T4_ContZ4 B-C Discrepancy Timer [ms] *)
    iT4_ContZ4_DiscAC_Tmr_ms      : REAL := 0.0;        (* T4_ContZ4 A-C Discrepancy Timer [ms] *)
    iT4_ContZ4_QualityCode        : INT := 3;           (* T4_ContZ4 Redundancy Grade 3/2/1/0 [-] *)
    rT5_N2Flow_ChA_Val            : REAL := 0.0;        (* T5_N2Flow Channel A Latched [kg/min] *)
    rT5_N2Flow_ChB_Val            : REAL := 0.0;        (* T5_N2Flow Channel B Latched [kg/min] *)
    rT5_N2Flow_ChC_Val            : REAL := 0.0;        (* T5_N2Flow Channel C Latched [kg/min] *)
    rT5_N2Flow_Voted              : REAL := 0.0;        (* T5_N2Flow Final Voted Output [kg/min] *)
    rT5_N2Flow_PrevVoted          : REAL := 0.0;        (* T5_N2Flow Previous Cycle Output [kg/min] *)
    rT5_N2Flow_Tol                : REAL := 0.35;      (* T5_N2Flow Discrepancy Tolerance [kg/min] *)
    bT5_N2Flow_ChA_OOR            : BOOL := FALSE;      (* T5_N2Flow Channel A Out-of-Range [bool] *)
    bT5_N2Flow_ChB_OOR            : BOOL := FALSE;      (* T5_N2Flow Channel B Out-of-Range [bool] *)
    bT5_N2Flow_ChC_OOR            : BOOL := FALSE;      (* T5_N2Flow Channel C Out-of-Range [bool] *)
    bT5_N2Flow_Disc_AB            : BOOL := FALSE;      (* T5_N2Flow Discrepancy A-B Active [bool] *)
    bT5_N2Flow_Disc_BC            : BOOL := FALSE;      (* T5_N2Flow Discrepancy B-C Active [bool] *)
    bT5_N2Flow_Disc_AC            : BOOL := FALSE;      (* T5_N2Flow Discrepancy A-C Active [bool] *)
    bT5_N2Flow_ChA_Fault          : BOOL := FALSE;      (* T5_N2Flow Channel A Latched Fault [bool] *)
    bT5_N2Flow_ChB_Fault          : BOOL := FALSE;      (* T5_N2Flow Channel B Latched Fault [bool] *)
    bT5_N2Flow_ChC_Fault          : BOOL := FALSE;      (* T5_N2Flow Channel C Latched Fault [bool] *)
    bT5_N2Flow_Degraded_1oo2      : BOOL := FALSE;      (* T5_N2Flow Bumpless 1oo2 Degraded Mode [bool] *)
    bT5_N2Flow_TotalLoss_0oo3     : BOOL := FALSE;      (* T5_N2Flow Complete Triad Loss [bool] *)
    rT5_N2Flow_BumpOffset         : REAL := 0.0;        (* T5_N2Flow Bumpless Transfer Decay Offset [kg/min] *)
    iT5_N2Flow_DiscAB_Tmr_ms      : REAL := 0.0;        (* T5_N2Flow A-B Discrepancy Timer [ms] *)
    iT5_N2Flow_DiscBC_Tmr_ms      : REAL := 0.0;        (* T5_N2Flow B-C Discrepancy Timer [ms] *)
    iT5_N2Flow_DiscAC_Tmr_ms      : REAL := 0.0;        (* T5_N2Flow A-C Discrepancy Timer [ms] *)
    iT5_N2Flow_QualityCode        : INT := 3;           (* T5_N2Flow Redundancy Grade 3/2/1/0 [-] *)
    rT6_OilTemp_ChA_Val            : REAL := 0.0;        (* T6_OilTemp Channel A Latched [deg C] *)
    rT6_OilTemp_ChB_Val            : REAL := 0.0;        (* T6_OilTemp Channel B Latched [deg C] *)
    rT6_OilTemp_ChC_Val            : REAL := 0.0;        (* T6_OilTemp Channel C Latched [deg C] *)
    rT6_OilTemp_Voted              : REAL := 0.0;        (* T6_OilTemp Final Voted Output [deg C] *)
    rT6_OilTemp_PrevVoted          : REAL := 0.0;        (* T6_OilTemp Previous Cycle Output [deg C] *)
    rT6_OilTemp_Tol                : REAL := 2.0;      (* T6_OilTemp Discrepancy Tolerance [deg C] *)
    bT6_OilTemp_ChA_OOR            : BOOL := FALSE;      (* T6_OilTemp Channel A Out-of-Range [bool] *)
    bT6_OilTemp_ChB_OOR            : BOOL := FALSE;      (* T6_OilTemp Channel B Out-of-Range [bool] *)
    bT6_OilTemp_ChC_OOR            : BOOL := FALSE;      (* T6_OilTemp Channel C Out-of-Range [bool] *)
    bT6_OilTemp_Disc_AB            : BOOL := FALSE;      (* T6_OilTemp Discrepancy A-B Active [bool] *)
    bT6_OilTemp_Disc_BC            : BOOL := FALSE;      (* T6_OilTemp Discrepancy B-C Active [bool] *)
    bT6_OilTemp_Disc_AC            : BOOL := FALSE;      (* T6_OilTemp Discrepancy A-C Active [bool] *)
    bT6_OilTemp_ChA_Fault          : BOOL := FALSE;      (* T6_OilTemp Channel A Latched Fault [bool] *)
    bT6_OilTemp_ChB_Fault          : BOOL := FALSE;      (* T6_OilTemp Channel B Latched Fault [bool] *)
    bT6_OilTemp_ChC_Fault          : BOOL := FALSE;      (* T6_OilTemp Channel C Latched Fault [bool] *)
    bT6_OilTemp_Degraded_1oo2      : BOOL := FALSE;      (* T6_OilTemp Bumpless 1oo2 Degraded Mode [bool] *)
    bT6_OilTemp_TotalLoss_0oo3     : BOOL := FALSE;      (* T6_OilTemp Complete Triad Loss [bool] *)
    rT6_OilTemp_BumpOffset         : REAL := 0.0;        (* T6_OilTemp Bumpless Transfer Decay Offset [deg C] *)
    iT6_OilTemp_DiscAB_Tmr_ms      : REAL := 0.0;        (* T6_OilTemp A-B Discrepancy Timer [ms] *)
    iT6_OilTemp_DiscBC_Tmr_ms      : REAL := 0.0;        (* T6_OilTemp B-C Discrepancy Timer [ms] *)
    iT6_OilTemp_DiscAC_Tmr_ms      : REAL := 0.0;        (* T6_OilTemp A-C Discrepancy Timer [ms] *)
    iT6_OilTemp_QualityCode        : INT := 3;           (* T6_OilTemp Redundancy Grade 3/2/1/0 [-] *)

    (* --- 8x8 Discrete State-Space Matrices (A, B, C, D, L) & Physics Observer --- *)
    (* States x[1..8]: 1=RamPos[mm], 2=RamVel[mm/s], 3=MainPress[bar], 4=DeformTemp[deg C], *)
    (*                 5=ExitTemp[deg C], 6=ContZ12Temp[deg C], 7=ContZ34Temp[deg C], 8=AdiabaticLoad[kW] *)
    (* Inputs u[1..6]: 1=RamValve[%], 2=ReliefTrim[bar], 3=HeatZ12[%], 4=HeatZ34[%], 5=N2Valve[%], 6=PullerTrim[kN] *)
    A_mat                       : ARRAY[1..8, 1..8] OF REAL;
    B_mat                       : ARRAY[1..8, 1..6] OF REAL;
    C_mat                       : ARRAY[1..8, 1..8] OF REAL;
    D_mat                       : ARRAY[1..8, 1..6] OF REAL;
    L_obs                       : ARRAY[1..8, 1..8] OF REAL;
    x_hat                       : ARRAY[1..8] OF REAL; (* Current Estimated State Vector [-] *)
    x_next                      : ARRAY[1..8] OF REAL; (* Propagated Next-Step State Vector [-] *)
    x_ref                       : ARRAY[1..8] OF REAL; (* Dynamic Reference Target Vector [-] *)
    u_curr                      : ARRAY[1..6] OF REAL; (* Applied Control Action Vector [-] *)
    u_prev                      : ARRAY[1..6] OF REAL; (* Previous Scan Control Vector [-] *)
    y_meas                      : ARRAY[1..8] OF REAL; (* Measured Plant Output Vector [-] *)
    y_hat                       : ARRAY[1..8] OF REAL; (* Predicted Output Vector C*x + D*u [-] *)
    y_innov                     : ARRAY[1..8] OF REAL; (* Observer Innovation Residual y - y_hat [-] *)

    (* --- First-Principles Billet Deformation & Adiabatic Heating Observer Variables --- *)
    rObs_RemBilletLen_mm        : REAL := 1050.0;     (* Instantaneous Remaining Billet Length [mm] *)
    rObs_StrainRate_1_s         : REAL := 0.0;        (* Effective Mean Deformation Strain Rate [1/s] *)
    rObs_FlowStress_MPa         : REAL := 48.0;       (* Zener-Hollomon Flow Stress Estimate [MPa] *)
    rObs_PlasticWork_kW         : REAL := 0.0;        (* Plastic Deformation Power Wp [kW] *)
    rObs_FrictionShear_kW       : REAL := 0.0;        (* Container Wall Friction Dissipation [kW] *)
    rObs_TaylorQuinneyBeta      : REAL := 0.90;       (* Fraction of Plastic Work to Heat [-] *)
    rObs_AdiabaticDeltaT_degC   : REAL := 0.0;        (* Predicted Adiabatic Temp Rise [deg C] *)
    rObs_N2CoolingPower_kW      : REAL := 0.0;        (* Cryogenic LN2 Latent+Sensible Heat Removal [kW] *)
    rObs_ContHeatFlux_kW        : REAL := 0.0;        (* Billet-to-Container Conductive Exchange [kW] *)
    rObs_BilletInitialTemp_degC : REAL := 480.0;      (* Axial Taper Interpolated Billet Temp [deg C] *)
    rObs_CumulWork_kJ           : REAL := 0.0;        (* Integrated Deformation Work Over Billet [kJ] *)
    rObs_HydraulicFlow_L_min    : REAL := 0.0;        (* Main Cylinder Instantaneous Oil Flow [L/min] *)
    rObs_BulkModulus_bar        : REAL := 14500.0;    (* Effective Hydraulic Fluid Bulk Modulus [bar] *)

    (* --- Receding-Horizon MPC (Horizon N=8, nx=8, nu=6) Matrices & PGD Buffers --- *)
    Q_mpc                       : ARRAY[1..8] OF REAL;       (* Diagonal State Error Penalty Weights [-] *)
    P_mpc                       : ARRAY[1..8] OF REAL;       (* Diagonal Terminal State Penalty Weights [-] *)
    R_mpc                       : ARRAY[1..6] OF REAL;       (* Diagonal Control Effort Penalty Weights [-] *)
    S_mpc                       : ARRAY[1..6] OF REAL;       (* Diagonal Slew-Rate Delta-U Penalty Weights [-] *)
    u_min                       : ARRAY[1..6] OF REAL;       (* Lower Box Actuator Constraints [-] *)
    u_max                       : ARRAY[1..6] OF REAL;       (* Upper Box Actuator Constraints [-] *)
    du_max                      : ARRAY[1..6] OF REAL;       (* Max Slew Rate Per Scan Interval [-] *)
    rMPC_PGD_Alpha              : REAL := 0.0018;            (* Projected Gradient Descent Step Size [-] *)
    rMPC_CostTotal              : REAL := 0.0;               (* Evaluated Quadratic Horizon Cost J [-] *)
    rMPC_GradNorm               : REAL := 0.0;               (* Euclidean Norm of Cost Gradient [-] *)
    bMPC_Feasible               : BOOL := TRUE;              (* Constraint Feasibility Flag [bool] *)

    u_mpc_k0_u1               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 1 [-] *)
    g_mpc_k0_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 1 [-] *)
    u_mpc_k0_u2               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 2 [-] *)
    g_mpc_k0_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 2 [-] *)
    u_mpc_k0_u3               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 3 [-] *)
    g_mpc_k0_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 3 [-] *)
    u_mpc_k0_u4               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 4 [-] *)
    g_mpc_k0_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 4 [-] *)
    u_mpc_k0_u5               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 5 [-] *)
    g_mpc_k0_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 5 [-] *)
    u_mpc_k0_u6               : REAL := 0.0;        (* MPC Horizon Step 0 Control Channel 6 [-] *)
    g_mpc_k0_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 0 Channel 6 [-] *)
    u_mpc_k1_u1               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 1 [-] *)
    g_mpc_k1_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 1 [-] *)
    u_mpc_k1_u2               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 2 [-] *)
    g_mpc_k1_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 2 [-] *)
    u_mpc_k1_u3               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 3 [-] *)
    g_mpc_k1_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 3 [-] *)
    u_mpc_k1_u4               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 4 [-] *)
    g_mpc_k1_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 4 [-] *)
    u_mpc_k1_u5               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 5 [-] *)
    g_mpc_k1_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 5 [-] *)
    u_mpc_k1_u6               : REAL := 0.0;        (* MPC Horizon Step 1 Control Channel 6 [-] *)
    g_mpc_k1_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 1 Channel 6 [-] *)
    u_mpc_k2_u1               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 1 [-] *)
    g_mpc_k2_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 1 [-] *)
    u_mpc_k2_u2               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 2 [-] *)
    g_mpc_k2_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 2 [-] *)
    u_mpc_k2_u3               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 3 [-] *)
    g_mpc_k2_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 3 [-] *)
    u_mpc_k2_u4               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 4 [-] *)
    g_mpc_k2_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 4 [-] *)
    u_mpc_k2_u5               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 5 [-] *)
    g_mpc_k2_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 5 [-] *)
    u_mpc_k2_u6               : REAL := 0.0;        (* MPC Horizon Step 2 Control Channel 6 [-] *)
    g_mpc_k2_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 2 Channel 6 [-] *)
    u_mpc_k3_u1               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 1 [-] *)
    g_mpc_k3_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 1 [-] *)
    u_mpc_k3_u2               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 2 [-] *)
    g_mpc_k3_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 2 [-] *)
    u_mpc_k3_u3               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 3 [-] *)
    g_mpc_k3_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 3 [-] *)
    u_mpc_k3_u4               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 4 [-] *)
    g_mpc_k3_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 4 [-] *)
    u_mpc_k3_u5               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 5 [-] *)
    g_mpc_k3_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 5 [-] *)
    u_mpc_k3_u6               : REAL := 0.0;        (* MPC Horizon Step 3 Control Channel 6 [-] *)
    g_mpc_k3_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 3 Channel 6 [-] *)
    u_mpc_k4_u1               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 1 [-] *)
    g_mpc_k4_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 1 [-] *)
    u_mpc_k4_u2               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 2 [-] *)
    g_mpc_k4_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 2 [-] *)
    u_mpc_k4_u3               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 3 [-] *)
    g_mpc_k4_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 3 [-] *)
    u_mpc_k4_u4               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 4 [-] *)
    g_mpc_k4_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 4 [-] *)
    u_mpc_k4_u5               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 5 [-] *)
    g_mpc_k4_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 5 [-] *)
    u_mpc_k4_u6               : REAL := 0.0;        (* MPC Horizon Step 4 Control Channel 6 [-] *)
    g_mpc_k4_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 4 Channel 6 [-] *)
    u_mpc_k5_u1               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 1 [-] *)
    g_mpc_k5_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 1 [-] *)
    u_mpc_k5_u2               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 2 [-] *)
    g_mpc_k5_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 2 [-] *)
    u_mpc_k5_u3               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 3 [-] *)
    g_mpc_k5_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 3 [-] *)
    u_mpc_k5_u4               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 4 [-] *)
    g_mpc_k5_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 4 [-] *)
    u_mpc_k5_u5               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 5 [-] *)
    g_mpc_k5_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 5 [-] *)
    u_mpc_k5_u6               : REAL := 0.0;        (* MPC Horizon Step 5 Control Channel 6 [-] *)
    g_mpc_k5_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 5 Channel 6 [-] *)
    u_mpc_k6_u1               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 1 [-] *)
    g_mpc_k6_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 1 [-] *)
    u_mpc_k6_u2               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 2 [-] *)
    g_mpc_k6_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 2 [-] *)
    u_mpc_k6_u3               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 3 [-] *)
    g_mpc_k6_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 3 [-] *)
    u_mpc_k6_u4               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 4 [-] *)
    g_mpc_k6_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 4 [-] *)
    u_mpc_k6_u5               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 5 [-] *)
    g_mpc_k6_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 5 [-] *)
    u_mpc_k6_u6               : REAL := 0.0;        (* MPC Horizon Step 6 Control Channel 6 [-] *)
    g_mpc_k6_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 6 Channel 6 [-] *)
    u_mpc_k7_u1               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 1 [-] *)
    g_mpc_k7_u1               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 1 [-] *)
    u_mpc_k7_u2               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 2 [-] *)
    g_mpc_k7_u2               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 2 [-] *)
    u_mpc_k7_u3               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 3 [-] *)
    g_mpc_k7_u3               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 3 [-] *)
    u_mpc_k7_u4               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 4 [-] *)
    g_mpc_k7_u4               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 4 [-] *)
    u_mpc_k7_u5               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 5 [-] *)
    g_mpc_k7_u5               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 5 [-] *)
    u_mpc_k7_u6               : REAL := 0.0;        (* MPC Horizon Step 7 Control Channel 6 [-] *)
    g_mpc_k7_u6               : REAL := 0.0;        (* MPC Cost Gradient Step 7 Channel 6 [-] *)
    x_mpc_k1_x1               : REAL := 0.0;        (* MPC Predicted State Step 1 State 1 [-] *)
    lam_k1_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 1 [-] *)
    x_mpc_k1_x2               : REAL := 0.0;        (* MPC Predicted State Step 1 State 2 [-] *)
    lam_k1_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 2 [-] *)
    x_mpc_k1_x3               : REAL := 0.0;        (* MPC Predicted State Step 1 State 3 [-] *)
    lam_k1_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 3 [-] *)
    x_mpc_k1_x4               : REAL := 0.0;        (* MPC Predicted State Step 1 State 4 [-] *)
    lam_k1_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 4 [-] *)
    x_mpc_k1_x5               : REAL := 0.0;        (* MPC Predicted State Step 1 State 5 [-] *)
    lam_k1_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 5 [-] *)
    x_mpc_k1_x6               : REAL := 0.0;        (* MPC Predicted State Step 1 State 6 [-] *)
    lam_k1_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 6 [-] *)
    x_mpc_k1_x7               : REAL := 0.0;        (* MPC Predicted State Step 1 State 7 [-] *)
    lam_k1_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 7 [-] *)
    x_mpc_k1_x8               : REAL := 0.0;        (* MPC Predicted State Step 1 State 8 [-] *)
    lam_k1_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 1 State 8 [-] *)
    x_mpc_k2_x1               : REAL := 0.0;        (* MPC Predicted State Step 2 State 1 [-] *)
    lam_k2_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 1 [-] *)
    x_mpc_k2_x2               : REAL := 0.0;        (* MPC Predicted State Step 2 State 2 [-] *)
    lam_k2_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 2 [-] *)
    x_mpc_k2_x3               : REAL := 0.0;        (* MPC Predicted State Step 2 State 3 [-] *)
    lam_k2_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 3 [-] *)
    x_mpc_k2_x4               : REAL := 0.0;        (* MPC Predicted State Step 2 State 4 [-] *)
    lam_k2_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 4 [-] *)
    x_mpc_k2_x5               : REAL := 0.0;        (* MPC Predicted State Step 2 State 5 [-] *)
    lam_k2_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 5 [-] *)
    x_mpc_k2_x6               : REAL := 0.0;        (* MPC Predicted State Step 2 State 6 [-] *)
    lam_k2_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 6 [-] *)
    x_mpc_k2_x7               : REAL := 0.0;        (* MPC Predicted State Step 2 State 7 [-] *)
    lam_k2_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 7 [-] *)
    x_mpc_k2_x8               : REAL := 0.0;        (* MPC Predicted State Step 2 State 8 [-] *)
    lam_k2_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 2 State 8 [-] *)
    x_mpc_k3_x1               : REAL := 0.0;        (* MPC Predicted State Step 3 State 1 [-] *)
    lam_k3_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 1 [-] *)
    x_mpc_k3_x2               : REAL := 0.0;        (* MPC Predicted State Step 3 State 2 [-] *)
    lam_k3_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 2 [-] *)
    x_mpc_k3_x3               : REAL := 0.0;        (* MPC Predicted State Step 3 State 3 [-] *)
    lam_k3_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 3 [-] *)
    x_mpc_k3_x4               : REAL := 0.0;        (* MPC Predicted State Step 3 State 4 [-] *)
    lam_k3_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 4 [-] *)
    x_mpc_k3_x5               : REAL := 0.0;        (* MPC Predicted State Step 3 State 5 [-] *)
    lam_k3_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 5 [-] *)
    x_mpc_k3_x6               : REAL := 0.0;        (* MPC Predicted State Step 3 State 6 [-] *)
    lam_k3_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 6 [-] *)
    x_mpc_k3_x7               : REAL := 0.0;        (* MPC Predicted State Step 3 State 7 [-] *)
    lam_k3_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 7 [-] *)
    x_mpc_k3_x8               : REAL := 0.0;        (* MPC Predicted State Step 3 State 8 [-] *)
    lam_k3_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 3 State 8 [-] *)
    x_mpc_k4_x1               : REAL := 0.0;        (* MPC Predicted State Step 4 State 1 [-] *)
    lam_k4_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 1 [-] *)
    x_mpc_k4_x2               : REAL := 0.0;        (* MPC Predicted State Step 4 State 2 [-] *)
    lam_k4_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 2 [-] *)
    x_mpc_k4_x3               : REAL := 0.0;        (* MPC Predicted State Step 4 State 3 [-] *)
    lam_k4_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 3 [-] *)
    x_mpc_k4_x4               : REAL := 0.0;        (* MPC Predicted State Step 4 State 4 [-] *)
    lam_k4_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 4 [-] *)
    x_mpc_k4_x5               : REAL := 0.0;        (* MPC Predicted State Step 4 State 5 [-] *)
    lam_k4_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 5 [-] *)
    x_mpc_k4_x6               : REAL := 0.0;        (* MPC Predicted State Step 4 State 6 [-] *)
    lam_k4_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 6 [-] *)
    x_mpc_k4_x7               : REAL := 0.0;        (* MPC Predicted State Step 4 State 7 [-] *)
    lam_k4_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 7 [-] *)
    x_mpc_k4_x8               : REAL := 0.0;        (* MPC Predicted State Step 4 State 8 [-] *)
    lam_k4_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 4 State 8 [-] *)
    x_mpc_k5_x1               : REAL := 0.0;        (* MPC Predicted State Step 5 State 1 [-] *)
    lam_k5_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 1 [-] *)
    x_mpc_k5_x2               : REAL := 0.0;        (* MPC Predicted State Step 5 State 2 [-] *)
    lam_k5_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 2 [-] *)
    x_mpc_k5_x3               : REAL := 0.0;        (* MPC Predicted State Step 5 State 3 [-] *)
    lam_k5_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 3 [-] *)
    x_mpc_k5_x4               : REAL := 0.0;        (* MPC Predicted State Step 5 State 4 [-] *)
    lam_k5_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 4 [-] *)
    x_mpc_k5_x5               : REAL := 0.0;        (* MPC Predicted State Step 5 State 5 [-] *)
    lam_k5_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 5 [-] *)
    x_mpc_k5_x6               : REAL := 0.0;        (* MPC Predicted State Step 5 State 6 [-] *)
    lam_k5_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 6 [-] *)
    x_mpc_k5_x7               : REAL := 0.0;        (* MPC Predicted State Step 5 State 7 [-] *)
    lam_k5_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 7 [-] *)
    x_mpc_k5_x8               : REAL := 0.0;        (* MPC Predicted State Step 5 State 8 [-] *)
    lam_k5_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 5 State 8 [-] *)
    x_mpc_k6_x1               : REAL := 0.0;        (* MPC Predicted State Step 6 State 1 [-] *)
    lam_k6_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 1 [-] *)
    x_mpc_k6_x2               : REAL := 0.0;        (* MPC Predicted State Step 6 State 2 [-] *)
    lam_k6_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 2 [-] *)
    x_mpc_k6_x3               : REAL := 0.0;        (* MPC Predicted State Step 6 State 3 [-] *)
    lam_k6_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 3 [-] *)
    x_mpc_k6_x4               : REAL := 0.0;        (* MPC Predicted State Step 6 State 4 [-] *)
    lam_k6_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 4 [-] *)
    x_mpc_k6_x5               : REAL := 0.0;        (* MPC Predicted State Step 6 State 5 [-] *)
    lam_k6_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 5 [-] *)
    x_mpc_k6_x6               : REAL := 0.0;        (* MPC Predicted State Step 6 State 6 [-] *)
    lam_k6_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 6 [-] *)
    x_mpc_k6_x7               : REAL := 0.0;        (* MPC Predicted State Step 6 State 7 [-] *)
    lam_k6_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 7 [-] *)
    x_mpc_k6_x8               : REAL := 0.0;        (* MPC Predicted State Step 6 State 8 [-] *)
    lam_k6_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 6 State 8 [-] *)
    x_mpc_k7_x1               : REAL := 0.0;        (* MPC Predicted State Step 7 State 1 [-] *)
    lam_k7_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 1 [-] *)
    x_mpc_k7_x2               : REAL := 0.0;        (* MPC Predicted State Step 7 State 2 [-] *)
    lam_k7_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 2 [-] *)
    x_mpc_k7_x3               : REAL := 0.0;        (* MPC Predicted State Step 7 State 3 [-] *)
    lam_k7_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 3 [-] *)
    x_mpc_k7_x4               : REAL := 0.0;        (* MPC Predicted State Step 7 State 4 [-] *)
    lam_k7_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 4 [-] *)
    x_mpc_k7_x5               : REAL := 0.0;        (* MPC Predicted State Step 7 State 5 [-] *)
    lam_k7_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 5 [-] *)
    x_mpc_k7_x6               : REAL := 0.0;        (* MPC Predicted State Step 7 State 6 [-] *)
    lam_k7_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 6 [-] *)
    x_mpc_k7_x7               : REAL := 0.0;        (* MPC Predicted State Step 7 State 7 [-] *)
    lam_k7_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 7 [-] *)
    x_mpc_k7_x8               : REAL := 0.0;        (* MPC Predicted State Step 7 State 8 [-] *)
    lam_k7_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 7 State 8 [-] *)
    x_mpc_k8_x1               : REAL := 0.0;        (* MPC Predicted State Step 8 State 1 [-] *)
    lam_k8_x1                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 1 [-] *)
    x_mpc_k8_x2               : REAL := 0.0;        (* MPC Predicted State Step 8 State 2 [-] *)
    lam_k8_x2                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 2 [-] *)
    x_mpc_k8_x3               : REAL := 0.0;        (* MPC Predicted State Step 8 State 3 [-] *)
    lam_k8_x3                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 3 [-] *)
    x_mpc_k8_x4               : REAL := 0.0;        (* MPC Predicted State Step 8 State 4 [-] *)
    lam_k8_x4                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 4 [-] *)
    x_mpc_k8_x5               : REAL := 0.0;        (* MPC Predicted State Step 8 State 5 [-] *)
    lam_k8_x5                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 5 [-] *)
    x_mpc_k8_x6               : REAL := 0.0;        (* MPC Predicted State Step 8 State 6 [-] *)
    lam_k8_x6                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 6 [-] *)
    x_mpc_k8_x7               : REAL := 0.0;        (* MPC Predicted State Step 8 State 7 [-] *)
    lam_k8_x7                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 7 [-] *)
    x_mpc_k8_x8               : REAL := 0.0;        (* MPC Predicted State Step 8 State 8 [-] *)
    lam_k8_x8                 : REAL := 0.0;        (* MPC Costate Adjoint Step 8 State 8 [-] *)

    (* --- 4-Zone Container Induction Heating & Cryogenic LN2 Thermal Control --- *)
    rPID_ContZ1_Err             : REAL := 0.0;        (* Container Zone 1 Thermal Error [deg C] *)
    rPID_ContZ1_Int             : REAL := 0.0;        (* Container Zone 1 Integral Accumulator [deg C*s] *)
    rPID_ContZ1_PrevErr         : REAL := 0.0;        (* Container Zone 1 Previous Error [deg C] *)
    rPID_ContZ1_Deriv           : REAL := 0.0;        (* Container Zone 1 Filtered Derivative [deg C/s] *)
    rPID_ContZ1_Out_pct         : REAL := 0.0;        (* Container Zone 1 Power Output [%] *)
    rPID_ContZ2_Err             : REAL := 0.0;        (* Container Zone 2 Thermal Error [deg C] *)
    rPID_ContZ2_Int             : REAL := 0.0;        (* Container Zone 2 Integral Accumulator [deg C*s] *)
    rPID_ContZ2_PrevErr         : REAL := 0.0;        (* Container Zone 2 Previous Error [deg C] *)
    rPID_ContZ2_Deriv           : REAL := 0.0;        (* Container Zone 2 Filtered Derivative [deg C/s] *)
    rPID_ContZ2_Out_pct         : REAL := 0.0;        (* Container Zone 2 Power Output [%] *)
    rPID_ContZ3_Err             : REAL := 0.0;        (* Container Zone 3 Thermal Error [deg C] *)
    rPID_ContZ3_Int             : REAL := 0.0;        (* Container Zone 3 Integral Accumulator [deg C*s] *)
    rPID_ContZ3_PrevErr         : REAL := 0.0;        (* Container Zone 3 Previous Error [deg C] *)
    rPID_ContZ3_Deriv           : REAL := 0.0;        (* Container Zone 3 Filtered Derivative [deg C/s] *)
    rPID_ContZ3_Out_pct         : REAL := 0.0;        (* Container Zone 3 Power Output [%] *)
    rPID_ContZ4_Err             : REAL := 0.0;        (* Container Zone 4 Thermal Error [deg C] *)
    rPID_ContZ4_Int             : REAL := 0.0;        (* Container Zone 4 Integral Accumulator [deg C*s] *)
    rPID_ContZ4_PrevErr         : REAL := 0.0;        (* Container Zone 4 Previous Error [deg C] *)
    rPID_ContZ4_Deriv           : REAL := 0.0;        (* Container Zone 4 Filtered Derivative [deg C/s] *)
    rPID_ContZ4_Out_pct         : REAL := 0.0;        (* Container Zone 4 Power Output [%] *)
    rPID_Cont_Kp                : REAL := 4.2;        (* Container Induction Proportional Gain [%/deg C] *)
    rPID_Cont_Ki                : REAL := 0.085;      (* Container Induction Integral Gain [%/deg C*s] *)
    rPID_Cont_Kd                : REAL := 12.5;       (* Container Induction Derivative Gain [%*s/deg C] *)
    rPID_N2_Err                 : REAL := 0.0;        (* LN2 Exit Temp Feedforward/Feedback Error [deg C] *)
    rPID_N2_Int                 : REAL := 0.0;        (* LN2 Integral Accumulator [deg C*s] *)
    rPID_N2_Out_pct             : REAL := 0.0;        (* LN2 Cryogenic Valve Command [%] *)
    rPuller_SyncRatio           : REAL := 38.5;       (* Active Profile/Ram Speed Synchronization Ratio [-] *)

    (* --- 17-State ISA-TR88 PackML FSM & 10-Stage Extrusion Execute Sequence --- *)
    iPackML_State               : INT := 2;           (* PackML State (0..17) [id] *)
    iPackML_PrevState           : INT := 2;           (* Previous PackML State [id] *)
    iExec_SubState              : INT := 0;           (* 10-Stage Execute Sub-Phase (0..100) [id] *)
    rPackML_DwellTimer_ms       : REAL := 0.0;        (* PackML Transitional Dwell Timer [ms] *)
    rExec_PhaseTimer_ms         : REAL := 0.0;        (* Extrusion Sub-Phase Elapsed Timer [ms] *)
    rCycle_TotalTime_s          : REAL := 0.0;        (* Total Billet-to-Billet Cycle Time [s] *)
    rCycle_DeadCycleTime_s      : REAL := 0.0;        (* Non-Extruding Dead Cycle Time [s] *)
    rCycle_PeakBreakPress_bar   : REAL := 0.0;        (* Captured Billet Breakthrough Peak Pressure [bar] *)
    rCycle_MeanExitTemp_degC    : REAL := 515.0;      (* Cycle-Averaged Exit Profile Temperature [deg C] *)
    rCycle_MeanRamSpeed_mm_s    : REAL := 12.5;       (* Cycle-Averaged Isothermal Ram Speed [mm/s] *)
    rCycle_FinalButtLen_mm      : REAL := 28.0;       (* Captured Final Butt Thickness [mm] *)
    iCycle_SampleCount          : DINT := 0;          (* Active Extrusion Window Sample Count [cnt] *)
    rCycle_ExitTempAccum        : REAL := 0.0;        (* Running Sum for Mean Exit Temp [deg C] *)
    rCycle_RamSpeedAccum        : REAL := 0.0;        (* Running Sum for Mean Ram Speed [mm/s] *)
    diTotalBilletsExtruded      : DINT := 0;          (* Lifetime Extruded Billet Counter [cnt] *)
    bCycle_DataCaptured         : BOOL := FALSE;      (* One-Shot SPC Capture Latch per Billet [bool] *)

    (* --- 24-Tag ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix --- *)
    rALM01_MainPress_HH_Trip      : REAL := 322.0;     (* ALM01_MainPress_HH Trip Setpoint [bar] *)
    rALM01_MainPress_HH_Deadband  : REAL := 5.0;     (* ALM01_MainPress_HH Hysteresis Deadband [bar] *)
    rALM01_MainPress_HH_Debounce  : REAL := 100.0;    (* ALM01_MainPress_HH On-Delay Debounce [ms] *)
    rALM01_MainPress_HH_Timer_ms  : REAL := 0.0;      (* ALM01_MainPress_HH Active Timer [ms] *)
    iALM01_MainPress_HH_Priority  : INT := 1;    (* ALM01_MainPress_HH ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM01_MainPress_HH_Raw       : BOOL := FALSE;    (* ALM01_MainPress_HH Unlatched Condition [bool] *)
    bALM01_MainPress_HH_Active    : BOOL := FALSE;    (* ALM01_MainPress_HH Debounced Active Alarm [bool] *)
    bALM01_MainPress_HH_Latched   : BOOL := FALSE;    (* ALM01_MainPress_HH Operator Ack-Latched State [bool] *)
    bALM01_MainPress_HH_Acked     : BOOL := TRUE;     (* ALM01_MainPress_HH Acknowledged Flag [bool] *)
    rALM02_MainPress_H_Trip      : REAL := 305.0;     (* ALM02_MainPress_H Trip Setpoint [bar] *)
    rALM02_MainPress_H_Deadband  : REAL := 4.0;     (* ALM02_MainPress_H Hysteresis Deadband [bar] *)
    rALM02_MainPress_H_Debounce  : REAL := 250.0;    (* ALM02_MainPress_H On-Delay Debounce [ms] *)
    rALM02_MainPress_H_Timer_ms  : REAL := 0.0;      (* ALM02_MainPress_H Active Timer [ms] *)
    iALM02_MainPress_H_Priority  : INT := 2;    (* ALM02_MainPress_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM02_MainPress_H_Raw       : BOOL := FALSE;    (* ALM02_MainPress_H Unlatched Condition [bool] *)
    bALM02_MainPress_H_Active    : BOOL := FALSE;    (* ALM02_MainPress_H Debounced Active Alarm [bool] *)
    bALM02_MainPress_H_Latched   : BOOL := FALSE;    (* ALM02_MainPress_H Operator Ack-Latched State [bool] *)
    bALM02_MainPress_H_Acked     : BOOL := TRUE;     (* ALM02_MainPress_H Acknowledged Flag [bool] *)
    rALM03_ExitTemp_HH_Trip      : REAL := 538.0;     (* ALM03_ExitTemp_HH Trip Setpoint [deg C] *)
    rALM03_ExitTemp_HH_Deadband  : REAL := 3.0;     (* ALM03_ExitTemp_HH Hysteresis Deadband [deg C] *)
    rALM03_ExitTemp_HH_Debounce  : REAL := 200.0;    (* ALM03_ExitTemp_HH On-Delay Debounce [ms] *)
    rALM03_ExitTemp_HH_Timer_ms  : REAL := 0.0;      (* ALM03_ExitTemp_HH Active Timer [ms] *)
    iALM03_ExitTemp_HH_Priority  : INT := 1;    (* ALM03_ExitTemp_HH ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM03_ExitTemp_HH_Raw       : BOOL := FALSE;    (* ALM03_ExitTemp_HH Unlatched Condition [bool] *)
    bALM03_ExitTemp_HH_Active    : BOOL := FALSE;    (* ALM03_ExitTemp_HH Debounced Active Alarm [bool] *)
    bALM03_ExitTemp_HH_Latched   : BOOL := FALSE;    (* ALM03_ExitTemp_HH Operator Ack-Latched State [bool] *)
    bALM03_ExitTemp_HH_Acked     : BOOL := TRUE;     (* ALM03_ExitTemp_HH Acknowledged Flag [bool] *)
    rALM04_ExitTemp_H_Trip      : REAL := 525.0;     (* ALM04_ExitTemp_H Trip Setpoint [deg C] *)
    rALM04_ExitTemp_H_Deadband  : REAL := 2.5;     (* ALM04_ExitTemp_H Hysteresis Deadband [deg C] *)
    rALM04_ExitTemp_H_Debounce  : REAL := 500.0;    (* ALM04_ExitTemp_H On-Delay Debounce [ms] *)
    rALM04_ExitTemp_H_Timer_ms  : REAL := 0.0;      (* ALM04_ExitTemp_H Active Timer [ms] *)
    iALM04_ExitTemp_H_Priority  : INT := 2;    (* ALM04_ExitTemp_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM04_ExitTemp_H_Raw       : BOOL := FALSE;    (* ALM04_ExitTemp_H Unlatched Condition [bool] *)
    bALM04_ExitTemp_H_Active    : BOOL := FALSE;    (* ALM04_ExitTemp_H Debounced Active Alarm [bool] *)
    bALM04_ExitTemp_H_Latched   : BOOL := FALSE;    (* ALM04_ExitTemp_H Operator Ack-Latched State [bool] *)
    bALM04_ExitTemp_H_Acked     : BOOL := TRUE;     (* ALM04_ExitTemp_H Acknowledged Flag [bool] *)
    rALM05_ExitTemp_L_Trip      : REAL := 502.0;     (* ALM05_ExitTemp_L Trip Setpoint [deg C] *)
    rALM05_ExitTemp_L_Deadband  : REAL := 2.5;     (* ALM05_ExitTemp_L Hysteresis Deadband [deg C] *)
    rALM05_ExitTemp_L_Debounce  : REAL := 500.0;    (* ALM05_ExitTemp_L On-Delay Debounce [ms] *)
    rALM05_ExitTemp_L_Timer_ms  : REAL := 0.0;      (* ALM05_ExitTemp_L Active Timer [ms] *)
    iALM05_ExitTemp_L_Priority  : INT := 2;    (* ALM05_ExitTemp_L ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM05_ExitTemp_L_Raw       : BOOL := FALSE;    (* ALM05_ExitTemp_L Unlatched Condition [bool] *)
    bALM05_ExitTemp_L_Active    : BOOL := FALSE;    (* ALM05_ExitTemp_L Debounced Active Alarm [bool] *)
    bALM05_ExitTemp_L_Latched   : BOOL := FALSE;    (* ALM05_ExitTemp_L Operator Ack-Latched State [bool] *)
    bALM05_ExitTemp_L_Acked     : BOOL := TRUE;     (* ALM05_ExitTemp_L Acknowledged Flag [bool] *)
    rALM06_ExitTemp_LL_Trip      : REAL := 488.0;     (* ALM06_ExitTemp_LL Trip Setpoint [deg C] *)
    rALM06_ExitTemp_LL_Deadband  : REAL := 3.0;     (* ALM06_ExitTemp_LL Hysteresis Deadband [deg C] *)
    rALM06_ExitTemp_LL_Debounce  : REAL := 200.0;    (* ALM06_ExitTemp_LL On-Delay Debounce [ms] *)
    rALM06_ExitTemp_LL_Timer_ms  : REAL := 0.0;      (* ALM06_ExitTemp_LL Active Timer [ms] *)
    iALM06_ExitTemp_LL_Priority  : INT := 1;    (* ALM06_ExitTemp_LL ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM06_ExitTemp_LL_Raw       : BOOL := FALSE;    (* ALM06_ExitTemp_LL Unlatched Condition [bool] *)
    bALM06_ExitTemp_LL_Active    : BOOL := FALSE;    (* ALM06_ExitTemp_LL Debounced Active Alarm [bool] *)
    bALM06_ExitTemp_LL_Latched   : BOOL := FALSE;    (* ALM06_ExitTemp_LL Operator Ack-Latched State [bool] *)
    bALM06_ExitTemp_LL_Acked     : BOOL := TRUE;     (* ALM06_ExitTemp_LL Acknowledged Flag [bool] *)
    rALM07_ContZ1Temp_H_Trip      : REAL := 475.0;     (* ALM07_ContZ1Temp_H Trip Setpoint [deg C] *)
    rALM07_ContZ1Temp_H_Deadband  : REAL := 4.0;     (* ALM07_ContZ1Temp_H Hysteresis Deadband [deg C] *)
    rALM07_ContZ1Temp_H_Debounce  : REAL := 1000.0;    (* ALM07_ContZ1Temp_H On-Delay Debounce [ms] *)
    rALM07_ContZ1Temp_H_Timer_ms  : REAL := 0.0;      (* ALM07_ContZ1Temp_H Active Timer [ms] *)
    iALM07_ContZ1Temp_H_Priority  : INT := 2;    (* ALM07_ContZ1Temp_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM07_ContZ1Temp_H_Raw       : BOOL := FALSE;    (* ALM07_ContZ1Temp_H Unlatched Condition [bool] *)
    bALM07_ContZ1Temp_H_Active    : BOOL := FALSE;    (* ALM07_ContZ1Temp_H Debounced Active Alarm [bool] *)
    bALM07_ContZ1Temp_H_Latched   : BOOL := FALSE;    (* ALM07_ContZ1Temp_H Operator Ack-Latched State [bool] *)
    bALM07_ContZ1Temp_H_Acked     : BOOL := TRUE;     (* ALM07_ContZ1Temp_H Acknowledged Flag [bool] *)
    rALM08_ContZ1Temp_L_Trip      : REAL := 415.0;     (* ALM08_ContZ1Temp_L Trip Setpoint [deg C] *)
    rALM08_ContZ1Temp_L_Deadband  : REAL := 4.0;     (* ALM08_ContZ1Temp_L Hysteresis Deadband [deg C] *)
    rALM08_ContZ1Temp_L_Debounce  : REAL := 1000.0;    (* ALM08_ContZ1Temp_L On-Delay Debounce [ms] *)
    rALM08_ContZ1Temp_L_Timer_ms  : REAL := 0.0;      (* ALM08_ContZ1Temp_L Active Timer [ms] *)
    iALM08_ContZ1Temp_L_Priority  : INT := 3;    (* ALM08_ContZ1Temp_L ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM08_ContZ1Temp_L_Raw       : BOOL := FALSE;    (* ALM08_ContZ1Temp_L Unlatched Condition [bool] *)
    bALM08_ContZ1Temp_L_Active    : BOOL := FALSE;    (* ALM08_ContZ1Temp_L Debounced Active Alarm [bool] *)
    bALM08_ContZ1Temp_L_Latched   : BOOL := FALSE;    (* ALM08_ContZ1Temp_L Operator Ack-Latched State [bool] *)
    bALM08_ContZ1Temp_L_Acked     : BOOL := TRUE;     (* ALM08_ContZ1Temp_L Acknowledged Flag [bool] *)
    rALM09_ContZ2Temp_H_Trip      : REAL := 480.0;     (* ALM09_ContZ2Temp_H Trip Setpoint [deg C] *)
    rALM09_ContZ2Temp_H_Deadband  : REAL := 4.0;     (* ALM09_ContZ2Temp_H Hysteresis Deadband [deg C] *)
    rALM09_ContZ2Temp_H_Debounce  : REAL := 1000.0;    (* ALM09_ContZ2Temp_H On-Delay Debounce [ms] *)
    rALM09_ContZ2Temp_H_Timer_ms  : REAL := 0.0;      (* ALM09_ContZ2Temp_H Active Timer [ms] *)
    iALM09_ContZ2Temp_H_Priority  : INT := 2;    (* ALM09_ContZ2Temp_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM09_ContZ2Temp_H_Raw       : BOOL := FALSE;    (* ALM09_ContZ2Temp_H Unlatched Condition [bool] *)
    bALM09_ContZ2Temp_H_Active    : BOOL := FALSE;    (* ALM09_ContZ2Temp_H Debounced Active Alarm [bool] *)
    bALM09_ContZ2Temp_H_Latched   : BOOL := FALSE;    (* ALM09_ContZ2Temp_H Operator Ack-Latched State [bool] *)
    bALM09_ContZ2Temp_H_Acked     : BOOL := TRUE;     (* ALM09_ContZ2Temp_H Acknowledged Flag [bool] *)
    rALM10_ContZ3Temp_H_Trip      : REAL := 482.0;     (* ALM10_ContZ3Temp_H Trip Setpoint [deg C] *)
    rALM10_ContZ3Temp_H_Deadband  : REAL := 4.0;     (* ALM10_ContZ3Temp_H Hysteresis Deadband [deg C] *)
    rALM10_ContZ3Temp_H_Debounce  : REAL := 1000.0;    (* ALM10_ContZ3Temp_H On-Delay Debounce [ms] *)
    rALM10_ContZ3Temp_H_Timer_ms  : REAL := 0.0;      (* ALM10_ContZ3Temp_H Active Timer [ms] *)
    iALM10_ContZ3Temp_H_Priority  : INT := 2;    (* ALM10_ContZ3Temp_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM10_ContZ3Temp_H_Raw       : BOOL := FALSE;    (* ALM10_ContZ3Temp_H Unlatched Condition [bool] *)
    bALM10_ContZ3Temp_H_Active    : BOOL := FALSE;    (* ALM10_ContZ3Temp_H Debounced Active Alarm [bool] *)
    bALM10_ContZ3Temp_H_Latched   : BOOL := FALSE;    (* ALM10_ContZ3Temp_H Operator Ack-Latched State [bool] *)
    bALM10_ContZ3Temp_H_Acked     : BOOL := TRUE;     (* ALM10_ContZ3Temp_H Acknowledged Flag [bool] *)
    rALM11_ContZ4Temp_HH_Trip      : REAL := 495.0;     (* ALM11_ContZ4Temp_HH Trip Setpoint [deg C] *)
    rALM11_ContZ4Temp_HH_Deadband  : REAL := 4.0;     (* ALM11_ContZ4Temp_HH Hysteresis Deadband [deg C] *)
    rALM11_ContZ4Temp_HH_Debounce  : REAL := 400.0;    (* ALM11_ContZ4Temp_HH On-Delay Debounce [ms] *)
    rALM11_ContZ4Temp_HH_Timer_ms  : REAL := 0.0;      (* ALM11_ContZ4Temp_HH Active Timer [ms] *)
    iALM11_ContZ4Temp_HH_Priority  : INT := 1;    (* ALM11_ContZ4Temp_HH ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM11_ContZ4Temp_HH_Raw       : BOOL := FALSE;    (* ALM11_ContZ4Temp_HH Unlatched Condition [bool] *)
    bALM11_ContZ4Temp_HH_Active    : BOOL := FALSE;    (* ALM11_ContZ4Temp_HH Debounced Active Alarm [bool] *)
    bALM11_ContZ4Temp_HH_Latched   : BOOL := FALSE;    (* ALM11_ContZ4Temp_HH Operator Ack-Latched State [bool] *)
    bALM11_ContZ4Temp_HH_Acked     : BOOL := TRUE;     (* ALM11_ContZ4Temp_HH Acknowledged Flag [bool] *)
    rALM12_ContZ4Temp_LL_Trip      : REAL := 405.0;     (* ALM12_ContZ4Temp_LL Trip Setpoint [deg C] *)
    rALM12_ContZ4Temp_LL_Deadband  : REAL := 4.0;     (* ALM12_ContZ4Temp_LL Hysteresis Deadband [deg C] *)
    rALM12_ContZ4Temp_LL_Debounce  : REAL := 1000.0;    (* ALM12_ContZ4Temp_LL On-Delay Debounce [ms] *)
    rALM12_ContZ4Temp_LL_Timer_ms  : REAL := 0.0;      (* ALM12_ContZ4Temp_LL Active Timer [ms] *)
    iALM12_ContZ4Temp_LL_Priority  : INT := 2;    (* ALM12_ContZ4Temp_LL ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM12_ContZ4Temp_LL_Raw       : BOOL := FALSE;    (* ALM12_ContZ4Temp_LL Unlatched Condition [bool] *)
    bALM12_ContZ4Temp_LL_Active    : BOOL := FALSE;    (* ALM12_ContZ4Temp_LL Debounced Active Alarm [bool] *)
    bALM12_ContZ4Temp_LL_Latched   : BOOL := FALSE;    (* ALM12_ContZ4Temp_LL Operator Ack-Latched State [bool] *)
    bALM12_ContZ4Temp_LL_Acked     : BOOL := TRUE;     (* ALM12_ContZ4Temp_LL Acknowledged Flag [bool] *)
    rALM13_OilTemp_HH_Trip      : REAL := 62.0;     (* ALM13_OilTemp_HH Trip Setpoint [deg C] *)
    rALM13_OilTemp_HH_Deadband  : REAL := 2.0;     (* ALM13_OilTemp_HH Hysteresis Deadband [deg C] *)
    rALM13_OilTemp_HH_Debounce  : REAL := 500.0;    (* ALM13_OilTemp_HH On-Delay Debounce [ms] *)
    rALM13_OilTemp_HH_Timer_ms  : REAL := 0.0;      (* ALM13_OilTemp_HH Active Timer [ms] *)
    iALM13_OilTemp_HH_Priority  : INT := 1;    (* ALM13_OilTemp_HH ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM13_OilTemp_HH_Raw       : BOOL := FALSE;    (* ALM13_OilTemp_HH Unlatched Condition [bool] *)
    bALM13_OilTemp_HH_Active    : BOOL := FALSE;    (* ALM13_OilTemp_HH Debounced Active Alarm [bool] *)
    bALM13_OilTemp_HH_Latched   : BOOL := FALSE;    (* ALM13_OilTemp_HH Operator Ack-Latched State [bool] *)
    bALM13_OilTemp_HH_Acked     : BOOL := TRUE;     (* ALM13_OilTemp_HH Acknowledged Flag [bool] *)
    rALM14_OilTemp_H_Trip      : REAL := 54.0;     (* ALM14_OilTemp_H Trip Setpoint [deg C] *)
    rALM14_OilTemp_H_Deadband  : REAL := 2.0;     (* ALM14_OilTemp_H Hysteresis Deadband [deg C] *)
    rALM14_OilTemp_H_Debounce  : REAL := 1500.0;    (* ALM14_OilTemp_H On-Delay Debounce [ms] *)
    rALM14_OilTemp_H_Timer_ms  : REAL := 0.0;      (* ALM14_OilTemp_H Active Timer [ms] *)
    iALM14_OilTemp_H_Priority  : INT := 2;    (* ALM14_OilTemp_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM14_OilTemp_H_Raw       : BOOL := FALSE;    (* ALM14_OilTemp_H Unlatched Condition [bool] *)
    bALM14_OilTemp_H_Active    : BOOL := FALSE;    (* ALM14_OilTemp_H Debounced Active Alarm [bool] *)
    bALM14_OilTemp_H_Latched   : BOOL := FALSE;    (* ALM14_OilTemp_H Operator Ack-Latched State [bool] *)
    bALM14_OilTemp_H_Acked     : BOOL := TRUE;     (* ALM14_OilTemp_H Acknowledged Flag [bool] *)
    rALM15_N2HeaderPress_L_Trip      : REAL := 4.5;     (* ALM15_N2HeaderPress_L Trip Setpoint [bar] *)
    rALM15_N2HeaderPress_L_Deadband  : REAL := 0.4;     (* ALM15_N2HeaderPress_L Hysteresis Deadband [bar] *)
    rALM15_N2HeaderPress_L_Debounce  : REAL := 500.0;    (* ALM15_N2HeaderPress_L On-Delay Debounce [ms] *)
    rALM15_N2HeaderPress_L_Timer_ms  : REAL := 0.0;      (* ALM15_N2HeaderPress_L Active Timer [ms] *)
    iALM15_N2HeaderPress_L_Priority  : INT := 2;    (* ALM15_N2HeaderPress_L ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM15_N2HeaderPress_L_Raw       : BOOL := FALSE;    (* ALM15_N2HeaderPress_L Unlatched Condition [bool] *)
    bALM15_N2HeaderPress_L_Active    : BOOL := FALSE;    (* ALM15_N2HeaderPress_L Debounced Active Alarm [bool] *)
    bALM15_N2HeaderPress_L_Latched   : BOOL := FALSE;    (* ALM15_N2HeaderPress_L Operator Ack-Latched State [bool] *)
    bALM15_N2HeaderPress_L_Acked     : BOOL := TRUE;     (* ALM15_N2HeaderPress_L Acknowledged Flag [bool] *)
    rALM16_AmbientO2_LL_Trip      : REAL := 19.2;     (* ALM16_AmbientO2_LL Trip Setpoint [%] *)
    rALM16_AmbientO2_LL_Deadband  : REAL := 0.3;     (* ALM16_AmbientO2_LL Hysteresis Deadband [%] *)
    rALM16_AmbientO2_LL_Debounce  : REAL := 150.0;    (* ALM16_AmbientO2_LL On-Delay Debounce [ms] *)
    rALM16_AmbientO2_LL_Timer_ms  : REAL := 0.0;      (* ALM16_AmbientO2_LL Active Timer [ms] *)
    iALM16_AmbientO2_LL_Priority  : INT := 1;    (* ALM16_AmbientO2_LL ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM16_AmbientO2_LL_Raw       : BOOL := FALSE;    (* ALM16_AmbientO2_LL Unlatched Condition [bool] *)
    bALM16_AmbientO2_LL_Active    : BOOL := FALSE;    (* ALM16_AmbientO2_LL Debounced Active Alarm [bool] *)
    bALM16_AmbientO2_LL_Latched   : BOOL := FALSE;    (* ALM16_AmbientO2_LL Operator Ack-Latched State [bool] *)
    bALM16_AmbientO2_LL_Acked     : BOOL := TRUE;     (* ALM16_AmbientO2_LL Acknowledged Flag [bool] *)
    rALM17_ContSealPress_L_Trip      : REAL := 175.0;     (* ALM17_ContSealPress_L Trip Setpoint [bar] *)
    rALM17_ContSealPress_L_Deadband  : REAL := 6.0;     (* ALM17_ContSealPress_L Hysteresis Deadband [bar] *)
    rALM17_ContSealPress_L_Debounce  : REAL := 250.0;    (* ALM17_ContSealPress_L On-Delay Debounce [ms] *)
    rALM17_ContSealPress_L_Timer_ms  : REAL := 0.0;      (* ALM17_ContSealPress_L Active Timer [ms] *)
    iALM17_ContSealPress_L_Priority  : INT := 1;    (* ALM17_ContSealPress_L ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM17_ContSealPress_L_Raw       : BOOL := FALSE;    (* ALM17_ContSealPress_L Unlatched Condition [bool] *)
    bALM17_ContSealPress_L_Active    : BOOL := FALSE;    (* ALM17_ContSealPress_L Debounced Active Alarm [bool] *)
    bALM17_ContSealPress_L_Latched   : BOOL := FALSE;    (* ALM17_ContSealPress_L Operator Ack-Latched State [bool] *)
    bALM17_ContSealPress_L_Acked     : BOOL := TRUE;     (* ALM17_ContSealPress_L Acknowledged Flag [bool] *)
    rALM18_PyroEmissQual_L_Trip      : REAL := 65.0;     (* ALM18_PyroEmissQual_L Trip Setpoint [%] *)
    rALM18_PyroEmissQual_L_Deadband  : REAL := 5.0;     (* ALM18_PyroEmissQual_L Hysteresis Deadband [%] *)
    rALM18_PyroEmissQual_L_Debounce  : REAL := 500.0;    (* ALM18_PyroEmissQual_L On-Delay Debounce [ms] *)
    rALM18_PyroEmissQual_L_Timer_ms  : REAL := 0.0;      (* ALM18_PyroEmissQual_L Active Timer [ms] *)
    iALM18_PyroEmissQual_L_Priority  : INT := 3;    (* ALM18_PyroEmissQual_L ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM18_PyroEmissQual_L_Raw       : BOOL := FALSE;    (* ALM18_PyroEmissQual_L Unlatched Condition [bool] *)
    bALM18_PyroEmissQual_L_Active    : BOOL := FALSE;    (* ALM18_PyroEmissQual_L Debounced Active Alarm [bool] *)
    bALM18_PyroEmissQual_L_Latched   : BOOL := FALSE;    (* ALM18_PyroEmissQual_L Operator Ack-Latched State [bool] *)
    bALM18_PyroEmissQual_L_Acked     : BOOL := TRUE;     (* ALM18_PyroEmissQual_L Acknowledged Flag [bool] *)
    rALM19_RamSpeedDev_H_Trip      : REAL := 3.5;     (* ALM19_RamSpeedDev_H Trip Setpoint [mm/s] *)
    rALM19_RamSpeedDev_H_Deadband  : REAL := 0.5;     (* ALM19_RamSpeedDev_H Hysteresis Deadband [mm/s] *)
    rALM19_RamSpeedDev_H_Debounce  : REAL := 400.0;    (* ALM19_RamSpeedDev_H On-Delay Debounce [ms] *)
    rALM19_RamSpeedDev_H_Timer_ms  : REAL := 0.0;      (* ALM19_RamSpeedDev_H Active Timer [ms] *)
    iALM19_RamSpeedDev_H_Priority  : INT := 2;    (* ALM19_RamSpeedDev_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM19_RamSpeedDev_H_Raw       : BOOL := FALSE;    (* ALM19_RamSpeedDev_H Unlatched Condition [bool] *)
    bALM19_RamSpeedDev_H_Active    : BOOL := FALSE;    (* ALM19_RamSpeedDev_H Debounced Active Alarm [bool] *)
    bALM19_RamSpeedDev_H_Latched   : BOOL := FALSE;    (* ALM19_RamSpeedDev_H Operator Ack-Latched State [bool] *)
    bALM19_RamSpeedDev_H_Acked     : BOOL := TRUE;     (* ALM19_RamSpeedDev_H Acknowledged Flag [bool] *)
    rALM20_PullerSyncErr_H_Trip      : REAL := 2.5;     (* ALM20_PullerSyncErr_H Trip Setpoint [m/min] *)
    rALM20_PullerSyncErr_H_Deadband  : REAL := 0.3;     (* ALM20_PullerSyncErr_H Hysteresis Deadband [m/min] *)
    rALM20_PullerSyncErr_H_Debounce  : REAL := 400.0;    (* ALM20_PullerSyncErr_H On-Delay Debounce [ms] *)
    rALM20_PullerSyncErr_H_Timer_ms  : REAL := 0.0;      (* ALM20_PullerSyncErr_H Active Timer [ms] *)
    iALM20_PullerSyncErr_H_Priority  : INT := 2;    (* ALM20_PullerSyncErr_H ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM20_PullerSyncErr_H_Raw       : BOOL := FALSE;    (* ALM20_PullerSyncErr_H Unlatched Condition [bool] *)
    bALM20_PullerSyncErr_H_Active    : BOOL := FALSE;    (* ALM20_PullerSyncErr_H Debounced Active Alarm [bool] *)
    bALM20_PullerSyncErr_H_Latched   : BOOL := FALSE;    (* ALM20_PullerSyncErr_H Operator Ack-Latched State [bool] *)
    bALM20_PullerSyncErr_H_Acked     : BOOL := TRUE;     (* ALM20_PullerSyncErr_H Acknowledged Flag [bool] *)
    rALM21_DieBolsterTemp_HH_Trip      : REAL := 510.0;     (* ALM21_DieBolsterTemp_HH Trip Setpoint [deg C] *)
    rALM21_DieBolsterTemp_HH_Deadband  : REAL := 5.0;     (* ALM21_DieBolsterTemp_HH Hysteresis Deadband [deg C] *)
    rALM21_DieBolsterTemp_HH_Debounce  : REAL := 500.0;    (* ALM21_DieBolsterTemp_HH On-Delay Debounce [ms] *)
    rALM21_DieBolsterTemp_HH_Timer_ms  : REAL := 0.0;      (* ALM21_DieBolsterTemp_HH Active Timer [ms] *)
    iALM21_DieBolsterTemp_HH_Priority  : INT := 1;    (* ALM21_DieBolsterTemp_HH ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM21_DieBolsterTemp_HH_Raw       : BOOL := FALSE;    (* ALM21_DieBolsterTemp_HH Unlatched Condition [bool] *)
    bALM21_DieBolsterTemp_HH_Active    : BOOL := FALSE;    (* ALM21_DieBolsterTemp_HH Debounced Active Alarm [bool] *)
    bALM21_DieBolsterTemp_HH_Latched   : BOOL := FALSE;    (* ALM21_DieBolsterTemp_HH Operator Ack-Latched State [bool] *)
    bALM21_DieBolsterTemp_HH_Acked     : BOOL := TRUE;     (* ALM21_DieBolsterTemp_HH Acknowledged Flag [bool] *)
    rALM22_TMR_Discrepancy_Trip      : REAL := 1.0;     (* ALM22_TMR_Discrepancy Trip Setpoint [cnt] *)
    rALM22_TMR_Discrepancy_Deadband  : REAL := 0.0;     (* ALM22_TMR_Discrepancy Hysteresis Deadband [cnt] *)
    rALM22_TMR_Discrepancy_Debounce  : REAL := 200.0;    (* ALM22_TMR_Discrepancy On-Delay Debounce [ms] *)
    rALM22_TMR_Discrepancy_Timer_ms  : REAL := 0.0;      (* ALM22_TMR_Discrepancy Active Timer [ms] *)
    iALM22_TMR_Discrepancy_Priority  : INT := 2;    (* ALM22_TMR_Discrepancy ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM22_TMR_Discrepancy_Raw       : BOOL := FALSE;    (* ALM22_TMR_Discrepancy Unlatched Condition [bool] *)
    bALM22_TMR_Discrepancy_Active    : BOOL := FALSE;    (* ALM22_TMR_Discrepancy Debounced Active Alarm [bool] *)
    bALM22_TMR_Discrepancy_Latched   : BOOL := FALSE;    (* ALM22_TMR_Discrepancy Operator Ack-Latched State [bool] *)
    bALM22_TMR_Discrepancy_Acked     : BOOL := TRUE;     (* ALM22_TMR_Discrepancy Acknowledged Flag [bool] *)
    rALM23_MPC_SolverBound_Trip      : REAL := 1.0;     (* ALM23_MPC_SolverBound Trip Setpoint [cnt] *)
    rALM23_MPC_SolverBound_Deadband  : REAL := 0.0;     (* ALM23_MPC_SolverBound Hysteresis Deadband [cnt] *)
    rALM23_MPC_SolverBound_Debounce  : REAL := 200.0;    (* ALM23_MPC_SolverBound On-Delay Debounce [ms] *)
    rALM23_MPC_SolverBound_Timer_ms  : REAL := 0.0;      (* ALM23_MPC_SolverBound Active Timer [ms] *)
    iALM23_MPC_SolverBound_Priority  : INT := 3;    (* ALM23_MPC_SolverBound ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM23_MPC_SolverBound_Raw       : BOOL := FALSE;    (* ALM23_MPC_SolverBound Unlatched Condition [bool] *)
    bALM23_MPC_SolverBound_Active    : BOOL := FALSE;    (* ALM23_MPC_SolverBound Debounced Active Alarm [bool] *)
    bALM23_MPC_SolverBound_Latched   : BOOL := FALSE;    (* ALM23_MPC_SolverBound Operator Ack-Latched State [bool] *)
    bALM23_MPC_SolverBound_Acked     : BOOL := TRUE;     (* ALM23_MPC_SolverBound Acknowledged Flag [bool] *)
    rALM24_DecompTimeout_Trip      : REAL := 1500.0;     (* ALM24_DecompTimeout Trip Setpoint [ms] *)
    rALM24_DecompTimeout_Deadband  : REAL := 50.0;     (* ALM24_DecompTimeout Hysteresis Deadband [ms] *)
    rALM24_DecompTimeout_Debounce  : REAL := 100.0;    (* ALM24_DecompTimeout On-Delay Debounce [ms] *)
    rALM24_DecompTimeout_Timer_ms  : REAL := 0.0;      (* ALM24_DecompTimeout Active Timer [ms] *)
    iALM24_DecompTimeout_Priority  : INT := 1;    (* ALM24_DecompTimeout ISA-18.2 Priority (1=Crit..4=Low) [-] *)
    bALM24_DecompTimeout_Raw       : BOOL := FALSE;    (* ALM24_DecompTimeout Unlatched Condition [bool] *)
    bALM24_DecompTimeout_Active    : BOOL := FALSE;    (* ALM24_DecompTimeout Debounced Active Alarm [bool] *)
    bALM24_DecompTimeout_Latched   : BOOL := FALSE;    (* ALM24_DecompTimeout Operator Ack-Latched State [bool] *)
    bALM24_DecompTimeout_Acked     : BOOL := TRUE;     (* ALM24_DecompTimeout Acknowledged Flag [bool] *)

    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Interlock Variables --- *)
    bSIF1_EStop_OK            : BOOL := FALSE;    (* SIF1_EStop Dual-Channel Validated OK [bool] *)
    bSIF1_EStop_DiscFault     : BOOL := FALSE;    (* SIF1_EStop Cross-Channel Discrepancy Fault [bool] *)
    rSIF1_EStop_DiscTmr_ms    : REAL := 0.0;      (* SIF1_EStop Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF2_LightCurtain_OK            : BOOL := FALSE;    (* SIF2_LightCurtain Dual-Channel Validated OK [bool] *)
    bSIF2_LightCurtain_DiscFault     : BOOL := FALSE;    (* SIF2_LightCurtain Cross-Channel Discrepancy Fault [bool] *)
    rSIF2_LightCurtain_DiscTmr_ms    : REAL := 0.0;      (* SIF2_LightCurtain Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF3_EnclosureGate_OK            : BOOL := FALSE;    (* SIF3_EnclosureGate Dual-Channel Validated OK [bool] *)
    bSIF3_EnclosureGate_DiscFault     : BOOL := FALSE;    (* SIF3_EnclosureGate Cross-Channel Discrepancy Fault [bool] *)
    rSIF3_EnclosureGate_DiscTmr_ms    : REAL := 0.0;      (* SIF3_EnclosureGate Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF4_DieSlideLock_OK            : BOOL := FALSE;    (* SIF4_DieSlideLock Dual-Channel Validated OK [bool] *)
    bSIF4_DieSlideLock_DiscFault     : BOOL := FALSE;    (* SIF4_DieSlideLock Cross-Channel Discrepancy Fault [bool] *)
    rSIF4_DieSlideLock_DiscTmr_ms    : REAL := 0.0;      (* SIF4_DieSlideLock Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF5_PreFillDecomp_OK            : BOOL := FALSE;    (* SIF5_PreFillDecomp Dual-Channel Validated OK [bool] *)
    bSIF5_PreFillDecomp_DiscFault     : BOOL := FALSE;    (* SIF5_PreFillDecomp Cross-Channel Discrepancy Fault [bool] *)
    rSIF5_PreFillDecomp_DiscTmr_ms    : REAL := 0.0;      (* SIF5_PreFillDecomp Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF6_PumpEDM_OK            : BOOL := FALSE;    (* SIF6_PumpEDM Dual-Channel Validated OK [bool] *)
    bSIF6_PumpEDM_DiscFault     : BOOL := FALSE;    (* SIF6_PumpEDM Cross-Channel Discrepancy Fault [bool] *)
    rSIF6_PumpEDM_DiscTmr_ms    : REAL := 0.0;      (* SIF6_PumpEDM Discrepancy Timer (Max 50 ms) [ms] *)
    bSIF_GlobalSafePermissive   : BOOL := FALSE;      (* Master Cat 4 PL e Safe Motion Permissive [bool] *)
    bSIF_DecompProvenSafe       : BOOL := FALSE;      (* Pre-Fill Pressure < 8 bar Proven Safe [bool] *)
    bSIF_SafetyLatchTrip        : BOOL := FALSE;      (* Latched Safety Trip Requiring Manual Reset [bool] *)
    rSIF_DecompElapsed_ms       : REAL := 0.0;        (* Pre-Fill Decompression Decay Timer [ms] *)

    (* --- Rolling 50-Billet Statistical Process Control (SPC) Cpk Buffers --- *)
    arrSPC_ExitTemp_degC        : ARRAY[1..50] OF REAL;
    arrSPC_BreakPress_bar       : ARRAY[1..50] OF REAL;
    arrSPC_RamSpeed_mm_s        : ARRAY[1..50] OF REAL;
    arrSPC_ButtLen_mm           : ARRAY[1..50] OF REAL;
    iSPC_WritePtr               : INT := 1;           (* Circular Buffer Write Index (1..50) [-] *)
    iSPC_SampleCount            : INT := 0;           (* Valid Samples in Buffer (0..50) [cnt] *)
    rSPC_ExitTemp_Mean          : REAL := 515.0;      (* Rolling Mean Exit Temperature [deg C] *)
    rSPC_ExitTemp_Sigma         : REAL := 1.0;        (* Rolling Std Dev Exit Temperature [deg C] *)
    rSPC_ExitTemp_USL           : REAL := 525.0;      (* Exit Temp Upper Spec Limit [deg C] *)
    rSPC_ExitTemp_LSL           : REAL := 505.0;      (* Exit Temp Lower Spec Limit [deg C] *)
    rSPC_BreakPress_Mean        : REAL := 260.0;      (* Rolling Mean Breakthrough Pressure [bar] *)
    rSPC_BreakPress_Sigma       : REAL := 5.0;        (* Rolling Std Dev Breakthrough Pressure [bar] *)
    rSPC_BreakPress_USL         : REAL := 305.0;      (* Breakthrough Pressure Upper Spec Limit [bar] *)
    rSPC_BreakPress_LSL         : REAL := 180.0;      (* Breakthrough Pressure Lower Spec Limit [bar] *)
    rSPC_RamSpeed_Mean          : REAL := 12.5;       (* Rolling Mean Isothermal Ram Speed [mm/s] *)
    rSPC_RamSpeed_Sigma         : REAL := 0.5;        (* Rolling Std Dev Ram Speed [mm/s] *)
    rSPC_ButtLen_Mean           : REAL := 28.0;       (* Rolling Mean Butt Thickness [mm] *)
    rSPC_ButtLen_Sigma          : REAL := 0.8;        (* Rolling Std Dev Butt Thickness [mm] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: DETERMINISTIC ONE-SHOT MATRIX, OBSERVER & SPC INITIALIZATION        *)
(* ============================================================================ *)
diScanCounter := diScanCounter + 1;
IF rParam_SampleTime_ms >= 5.0 AND rParam_SampleTime_ms <= 200.0 THEN
    rTs_sec := rParam_SampleTime_ms * 0.001;
ELSE
    rTs_sec := 0.020;
END_IF;

IF NOT bInitialized THEN
    (* --- 8x8 Discrete State Transition Matrix A_mat (Ts = 20 ms) --- *)
    (* State order: 1:RamPos[mm], 2:RamVel[mm/s], 3:MainPress[bar], 4:DeformTemp[deg C], *)
    (*              5:ExitTemp[deg C], 6:ContZ12[deg C], 7:ContZ34[deg C], 8:AdiabHeat[kW] *)
    A_mat[1, 1] := 1.0000;
    A_mat[1, 2] := -0.0200;
    A_mat[1, 3] := 0.0000;
    A_mat[1, 4] := 0.0000;
    A_mat[1, 5] := 0.0000;
    A_mat[1, 6] := 0.0000;
    A_mat[1, 7] := 0.0000;
    A_mat[1, 8] := 0.0000;
    A_mat[2, 1] := 0.0000;
    A_mat[2, 2] := 0.8850;
    A_mat[2, 3] := 0.0145;
    A_mat[2, 4] := 0.0022;
    A_mat[2, 5] := 0.0000;
    A_mat[2, 6] := 0.0000;
    A_mat[2, 7] := 0.0000;
    A_mat[2, 8] := -0.0004;
    A_mat[3, 1] := 0.0000;
    A_mat[3, 2] := -0.4200;
    A_mat[3, 3] := 0.9420;
    A_mat[3, 4] := -0.0180;
    A_mat[3, 5] := 0.0000;
    A_mat[3, 6] := 0.0015;
    A_mat[3, 7] := 0.0020;
    A_mat[3, 8] := 0.0035;
    A_mat[4, 1] := 0.0000;
    A_mat[4, 2] := 0.0320;
    A_mat[4, 3] := 0.0048;
    A_mat[4, 4] := 0.9860;
    A_mat[4, 5] := 0.0012;
    A_mat[4, 6] := 0.0042;
    A_mat[4, 7] := 0.0068;
    A_mat[4, 8] := 0.0115;
    A_mat[5, 1] := 0.0000;
    A_mat[5, 2] := 0.0185;
    A_mat[5, 3] := 0.0021;
    A_mat[5, 4] := 0.0450;
    A_mat[5, 5] := 0.9480;
    A_mat[5, 6] := 0.0008;
    A_mat[5, 7] := 0.0045;
    A_mat[5, 8] := 0.0062;
    A_mat[6, 1] := 0.0000;
    A_mat[6, 2] := -0.0005;
    A_mat[6, 3] := 0.0000;
    A_mat[6, 4] := 0.0018;
    A_mat[6, 5] := 0.0000;
    A_mat[6, 6] := 0.9965;
    A_mat[6, 7] := 0.0018;
    A_mat[6, 8] := 0.0006;
    A_mat[7, 1] := 0.0000;
    A_mat[7, 2] := 0.0004;
    A_mat[7, 3] := 0.0000;
    A_mat[7, 4] := 0.0032;
    A_mat[7, 5] := 0.0010;
    A_mat[7, 6] := 0.0018;
    A_mat[7, 7] := 0.9958;
    A_mat[7, 8] := 0.0012;
    A_mat[8, 1] := 0.0000;
    A_mat[8, 2] := 0.1450;
    A_mat[8, 3] := 0.0280;
    A_mat[8, 4] := -0.0120;
    A_mat[8, 5] := 0.0000;
    A_mat[8, 6] := 0.0000;
    A_mat[8, 7] := 0.0000;
    A_mat[8, 8] := 0.9250;

    (* --- 8x6 Discrete Control Input Matrix B_mat --- *)
    (* Inputs: 1:RamValve[%], 2:ReliefTrim[bar], 3:HeatZ12[%], 4:HeatZ34[%], 5:N2Valve[%], 6:PullerTrim[kN] *)
    B_mat[1, 1] := 0.0000;
    B_mat[1, 2] := 0.0000;
    B_mat[1, 3] := 0.0000;
    B_mat[1, 4] := 0.0000;
    B_mat[1, 5] := 0.0000;
    B_mat[1, 6] := 0.0000;
    B_mat[2, 1] := 0.1250;
    B_mat[2, 2] := 0.0085;
    B_mat[2, 3] := 0.0000;
    B_mat[2, 4] := 0.0000;
    B_mat[2, 5] := 0.0000;
    B_mat[2, 6] := 0.0120;
    B_mat[3, 1] := 0.4800;
    B_mat[3, 2] := 0.0520;
    B_mat[3, 3] := 0.0000;
    B_mat[3, 4] := 0.0000;
    B_mat[3, 5] := 0.0000;
    B_mat[3, 6] := -0.0450;
    B_mat[4, 1] := 0.0045;
    B_mat[4, 2] := 0.0004;
    B_mat[4, 3] := 0.0008;
    B_mat[4, 4] := 0.0014;
    B_mat[4, 5] := -0.0195;
    B_mat[4, 6] := 0.0000;
    B_mat[5, 1] := 0.0022;
    B_mat[5, 2] := 0.0002;
    B_mat[5, 3] := 0.0002;
    B_mat[5, 4] := 0.0009;
    B_mat[5, 5] := -0.0285;
    B_mat[5, 6] := 0.0005;
    B_mat[6, 1] := 0.0000;
    B_mat[6, 2] := 0.0000;
    B_mat[6, 3] := 0.0140;
    B_mat[6, 4] := 0.0012;
    B_mat[6, 5] := 0.0000;
    B_mat[6, 6] := 0.0000;
    B_mat[7, 1] := 0.0000;
    B_mat[7, 2] := 0.0000;
    B_mat[7, 3] := 0.0012;
    B_mat[7, 4] := 0.0155;
    B_mat[7, 5] := -0.0032;
    B_mat[7, 6] := 0.0000;
    B_mat[8, 1] := 0.0620;
    B_mat[8, 2] := 0.0040;
    B_mat[8, 3] := 0.0000;
    B_mat[8, 4] := 0.0000;
    B_mat[8, 5] := -0.0110;
    B_mat[8, 6] := 0.0015;

    (* --- 8x8 Output Observation Matrix C_mat (Diagonal + Thermal Coupling) --- *)
    C_mat[1, 1] := 1.0000;
    C_mat[1, 2] := 0.0000;
    C_mat[1, 3] := 0.0000;
    C_mat[1, 4] := 0.0000;
    C_mat[1, 5] := 0.0000;
    C_mat[1, 6] := 0.0000;
    C_mat[1, 7] := 0.0000;
    C_mat[1, 8] := 0.0000;
    C_mat[2, 1] := 0.0000;
    C_mat[2, 2] := 1.0000;
    C_mat[2, 3] := 0.0000;
    C_mat[2, 4] := 0.0000;
    C_mat[2, 5] := 0.0000;
    C_mat[2, 6] := 0.0000;
    C_mat[2, 7] := 0.0000;
    C_mat[2, 8] := 0.0000;
    C_mat[3, 1] := 0.0000;
    C_mat[3, 2] := 0.0000;
    C_mat[3, 3] := 1.0000;
    C_mat[3, 4] := 0.0000;
    C_mat[3, 5] := 0.0000;
    C_mat[3, 6] := 0.0000;
    C_mat[3, 7] := 0.0000;
    C_mat[3, 8] := 0.0000;
    C_mat[4, 1] := 0.0000;
    C_mat[4, 2] := 0.0000;
    C_mat[4, 3] := 0.0000;
    C_mat[4, 4] := 1.0000;
    C_mat[4, 5] := 0.0000;
    C_mat[4, 6] := 0.0000;
    C_mat[4, 7] := 0.0000;
    C_mat[4, 8] := 0.0000;
    C_mat[5, 1] := 0.0000;
    C_mat[5, 2] := 0.0000;
    C_mat[5, 3] := 0.0000;
    C_mat[5, 4] := 0.0150;
    C_mat[5, 5] := 1.0000;
    C_mat[5, 6] := 0.0000;
    C_mat[5, 7] := 0.0000;
    C_mat[5, 8] := 0.0000;
    C_mat[6, 1] := 0.0000;
    C_mat[6, 2] := 0.0000;
    C_mat[6, 3] := 0.0000;
    C_mat[6, 4] := 0.0000;
    C_mat[6, 5] := 0.0000;
    C_mat[6, 6] := 1.0000;
    C_mat[6, 7] := 0.0000;
    C_mat[6, 8] := 0.0000;
    C_mat[7, 1] := 0.0000;
    C_mat[7, 2] := 0.0000;
    C_mat[7, 3] := 0.0000;
    C_mat[7, 4] := 0.0000;
    C_mat[7, 5] := 0.0000;
    C_mat[7, 6] := 0.0000;
    C_mat[7, 7] := 1.0000;
    C_mat[7, 8] := 0.0000;
    C_mat[8, 1] := 0.0000;
    C_mat[8, 2] := 0.0000;
    C_mat[8, 3] := 0.0000;
    C_mat[8, 4] := 0.0000;
    C_mat[8, 5] := 0.0000;
    C_mat[8, 6] := 0.0000;
    C_mat[8, 7] := 0.0000;
    C_mat[8, 8] := 1.0000;

    (* --- 8x6 Direct Feedthrough Matrix D_mat --- *)
    D_mat[1, 1] := 0.0000;
    D_mat[1, 2] := 0.0000;
    D_mat[1, 3] := 0.0000;
    D_mat[1, 4] := 0.0000;
    D_mat[1, 5] := 0.0000;
    D_mat[1, 6] := 0.0000;
    D_mat[2, 1] := 0.0000;
    D_mat[2, 2] := 0.0000;
    D_mat[2, 3] := 0.0000;
    D_mat[2, 4] := 0.0000;
    D_mat[2, 5] := 0.0000;
    D_mat[2, 6] := 0.0000;
    D_mat[3, 1] := 0.0000;
    D_mat[3, 2] := 0.0120;
    D_mat[3, 3] := 0.0000;
    D_mat[3, 4] := 0.0000;
    D_mat[3, 5] := 0.0000;
    D_mat[3, 6] := 0.0000;
    D_mat[4, 1] := 0.0000;
    D_mat[4, 2] := 0.0000;
    D_mat[4, 3] := 0.0000;
    D_mat[4, 4] := 0.0000;
    D_mat[4, 5] := 0.0000;
    D_mat[4, 6] := 0.0000;
    D_mat[5, 1] := 0.0000;
    D_mat[5, 2] := 0.0000;
    D_mat[5, 3] := 0.0000;
    D_mat[5, 4] := 0.0000;
    D_mat[5, 5] := 0.0000;
    D_mat[5, 6] := 0.0000;
    D_mat[6, 1] := 0.0000;
    D_mat[6, 2] := 0.0000;
    D_mat[6, 3] := 0.0000;
    D_mat[6, 4] := 0.0000;
    D_mat[6, 5] := 0.0000;
    D_mat[6, 6] := 0.0000;
    D_mat[7, 1] := 0.0000;
    D_mat[7, 2] := 0.0000;
    D_mat[7, 3] := 0.0000;
    D_mat[7, 4] := 0.0000;
    D_mat[7, 5] := 0.0000;
    D_mat[7, 6] := 0.0000;
    D_mat[8, 1] := 0.0000;
    D_mat[8, 2] := 0.0000;
    D_mat[8, 3] := 0.0000;
    D_mat[8, 4] := 0.0000;
    D_mat[8, 5] := 0.0000;
    D_mat[8, 6] := 0.0000;

    (* --- 8x8 Luenberger Observer Gain Matrix L_obs --- *)
    L_obs[1, 1] := 0.6500;
    L_obs[1, 2] := 0.0000;
    L_obs[1, 3] := 0.0000;
    L_obs[1, 4] := 0.0000;
    L_obs[1, 5] := 0.0000;
    L_obs[1, 6] := 0.0000;
    L_obs[1, 7] := 0.0000;
    L_obs[1, 8] := 0.0000;
    L_obs[2, 1] := 0.0000;
    L_obs[2, 2] := 0.4800;
    L_obs[2, 3] := 0.0000;
    L_obs[2, 4] := 0.0000;
    L_obs[2, 5] := 0.0000;
    L_obs[2, 6] := 0.0000;
    L_obs[2, 7] := 0.0000;
    L_obs[2, 8] := 0.0000;
    L_obs[3, 1] := 0.0000;
    L_obs[3, 2] := 0.0000;
    L_obs[3, 3] := 0.5200;
    L_obs[3, 4] := 0.0000;
    L_obs[3, 5] := 0.0000;
    L_obs[3, 6] := 0.0000;
    L_obs[3, 7] := 0.0000;
    L_obs[3, 8] := 0.0000;
    L_obs[4, 1] := 0.0000;
    L_obs[4, 2] := 0.0000;
    L_obs[4, 3] := 0.0000;
    L_obs[4, 4] := 0.3500;
    L_obs[4, 5] := 0.1400;
    L_obs[4, 6] := 0.0000;
    L_obs[4, 7] := 0.0000;
    L_obs[4, 8] := 0.0000;
    L_obs[5, 1] := 0.0000;
    L_obs[5, 2] := 0.0000;
    L_obs[5, 3] := 0.0000;
    L_obs[5, 4] := 0.0000;
    L_obs[5, 5] := 0.5800;
    L_obs[5, 6] := 0.0000;
    L_obs[5, 7] := 0.0000;
    L_obs[5, 8] := 0.0000;
    L_obs[6, 1] := 0.0000;
    L_obs[6, 2] := 0.0000;
    L_obs[6, 3] := 0.0000;
    L_obs[6, 4] := 0.0000;
    L_obs[6, 5] := 0.0000;
    L_obs[6, 6] := 0.4000;
    L_obs[6, 7] := 0.0000;
    L_obs[6, 8] := 0.0000;
    L_obs[7, 1] := 0.0000;
    L_obs[7, 2] := 0.0000;
    L_obs[7, 3] := 0.0000;
    L_obs[7, 4] := 0.0000;
    L_obs[7, 5] := 0.0000;
    L_obs[7, 6] := 0.0000;
    L_obs[7, 7] := 0.4200;
    L_obs[7, 8] := 0.0000;
    L_obs[8, 1] := 0.0000;
    L_obs[8, 2] := 0.0000;
    L_obs[8, 3] := 0.0900;
    L_obs[8, 4] := 0.0000;
    L_obs[8, 5] := 0.0000;
    L_obs[8, 6] := 0.0000;
    L_obs[8, 7] := 0.0000;
    L_obs[8, 8] := 0.3000;

    (* --- Receding-Horizon MPC Quadratic Weights (Q, P, R, S) & Constraints --- *)
    Q_mpc[1] := 0.0500;
    P_mpc[1] := 0.1000;
    Q_mpc[2] := 8.5000;
    P_mpc[2] := 16.0000;
    Q_mpc[3] := 0.3500;
    P_mpc[3] := 0.7000;
    Q_mpc[4] := 14.0000;
    P_mpc[4] := 28.0000;
    Q_mpc[5] := 32.0000;
    P_mpc[5] := 64.0000;
    Q_mpc[6] := 2.5000;
    P_mpc[6] := 5.0000;
    Q_mpc[7] := 3.0000;
    P_mpc[7] := 6.0000;
    Q_mpc[8] := 0.1000;
    P_mpc[8] := 0.2000;
    R_mpc[1] := 0.2500;
    S_mpc[1] := 1.8000;
    u_min[1] := 0.0000;
    u_max[1] := 100.0000;
    du_max[1] := 6.5000;
    R_mpc[2] := 0.1800;
    S_mpc[2] := 0.9000;
    u_min[2] := -40.0000;
    u_max[2] := 40.0000;
    du_max[2] := 4.0000;
    R_mpc[3] := 0.0800;
    S_mpc[3] := 0.4000;
    u_min[3] := 0.0000;
    u_max[3] := 100.0000;
    du_max[3] := 5.0000;
    R_mpc[4] := 0.0800;
    S_mpc[4] := 0.4000;
    u_min[4] := 0.0000;
    u_max[4] := 100.0000;
    du_max[4] := 5.0000;
    R_mpc[5] := 0.3500;
    S_mpc[5] := 2.2000;
    u_min[5] := 0.0000;
    u_max[5] := 100.0000;
    du_max[5] := 8.0000;
    R_mpc[6] := 0.1500;
    S_mpc[6] := 0.6500;
    u_min[6] := -10.0000;
    u_max[6] := 15.0000;
    du_max[6] := 1.5000;

    (* --- Initialize State Estimates & Target Vector --- *)
    x_hat[1] := rParam_BilletLength_mm;
    x_hat[2] := 0.0;
    x_hat[3] := 0.0;
    x_hat[4] := rParam_BilletFrontTemp_degC;
    x_hat[5] := rSP_ExitTemp_degC;
    x_hat[6] := rSP_ContainerZone1_degC;
    x_hat[7] := rSP_ContainerZone4_degC;
    x_hat[8] := 0.0;

    (* --- Initialize Rolling 50-Billet SPC Ring Buffers --- *)
    FOR iIdx := 1 TO 50 DO
        arrSPC_ExitTemp_degC[iIdx] := rSP_ExitTemp_degC;
        arrSPC_BreakPress_bar[iIdx] := 260.0;
        arrSPC_RamSpeed_mm_s[iIdx] := rSP_RamSpeedBase_mm_s;
        arrSPC_ButtLen_mm[iIdx] := rParam_ButtTarget_mm;
    END_FOR;
    bInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: 6-TRIAD 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING          *)
(* Discrepancy timers (200 ms), OOR checks, median vote, bumpless 1oo2 fallback *)
(* ============================================================================ *)
(* --- 2oo3 TMR Triad: T1_RamPos [mm] (Range: -5.0 .. 1650.0 mm) --- *)
rT1_RamPos_PrevVoted := rT1_RamPos_Voted;
rT1_RamPos_ChA_Val := rRamPos_ChA_mm;
rT1_RamPos_ChB_Val := rRamPos_ChB_mm;
rT1_RamPos_ChC_Val := rRamPos_ChC_mm;

bT1_RamPos_ChA_OOR := (rT1_RamPos_ChA_Val < -5.0) OR (rT1_RamPos_ChA_Val > 1650.0);
bT1_RamPos_ChB_OOR := (rT1_RamPos_ChB_Val < -5.0) OR (rT1_RamPos_ChB_Val > 1650.0);
bT1_RamPos_ChC_OOR := (rT1_RamPos_ChC_Val < -5.0) OR (rT1_RamPos_ChC_Val > 1650.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT1_RamPos_ChA_Val - rT1_RamPos_ChB_Val) > rT1_RamPos_Tol THEN
    iT1_RamPos_DiscAB_Tmr_ms := iT1_RamPos_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT1_RamPos_DiscAB_Tmr_ms := 0.0;
END_IF;
bT1_RamPos_Disc_AB := (iT1_RamPos_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT1_RamPos_ChB_Val - rT1_RamPos_ChC_Val) > rT1_RamPos_Tol THEN
    iT1_RamPos_DiscBC_Tmr_ms := iT1_RamPos_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT1_RamPos_DiscBC_Tmr_ms := 0.0;
END_IF;
bT1_RamPos_Disc_BC := (iT1_RamPos_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT1_RamPos_ChA_Val - rT1_RamPos_ChC_Val) > rT1_RamPos_Tol THEN
    iT1_RamPos_DiscAC_Tmr_ms := iT1_RamPos_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT1_RamPos_DiscAC_Tmr_ms := 0.0;
END_IF;
bT1_RamPos_Disc_AC := (iT1_RamPos_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT1_RamPos_ChA_Fault := bT1_RamPos_ChA_OOR OR (bT1_RamPos_Disc_AB AND bT1_RamPos_Disc_AC AND (NOT bT1_RamPos_Disc_BC));
bT1_RamPos_ChB_Fault := bT1_RamPos_ChB_OOR OR (bT1_RamPos_Disc_AB AND bT1_RamPos_Disc_BC AND (NOT bT1_RamPos_Disc_AC));
bT1_RamPos_ChC_Fault := bT1_RamPos_ChC_OOR OR (bT1_RamPos_Disc_BC AND bT1_RamPos_Disc_AC AND (NOT bT1_RamPos_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT1_RamPos_ChA_Fault) AND (NOT bT1_RamPos_ChB_Fault) AND (NOT bT1_RamPos_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT1_RamPos_ChA_Val >= rT1_RamPos_ChB_Val) AND (rT1_RamPos_ChA_Val <= rT1_RamPos_ChC_Val)) OR ((rT1_RamPos_ChA_Val <= rT1_RamPos_ChB_Val) AND (rT1_RamPos_ChA_Val >= rT1_RamPos_ChC_Val)) THEN
        rTempCalc := rT1_RamPos_ChA_Val;
    ELSIF ((rT1_RamPos_ChB_Val >= rT1_RamPos_ChA_Val) AND (rT1_RamPos_ChB_Val <= rT1_RamPos_ChC_Val)) OR ((rT1_RamPos_ChB_Val <= rT1_RamPos_ChA_Val) AND (rT1_RamPos_ChB_Val >= rT1_RamPos_ChC_Val)) THEN
        rTempCalc := rT1_RamPos_ChB_Val;
    ELSE
        rTempCalc := rT1_RamPos_ChC_Val;
    END_IF;
    bT1_RamPos_Degraded_1oo2 := FALSE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 3;
ELSIF bT1_RamPos_ChA_Fault AND (NOT bT1_RamPos_ChB_Fault) AND (NOT bT1_RamPos_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT1_RamPos_ChB_Val + rT1_RamPos_ChC_Val);
    IF NOT bT1_RamPos_Degraded_1oo2 THEN
        rT1_RamPos_BumpOffset := rT1_RamPos_PrevVoted - rTempCalc;
    END_IF;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 2;
ELSIF bT1_RamPos_ChB_Fault AND (NOT bT1_RamPos_ChA_Fault) AND (NOT bT1_RamPos_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT1_RamPos_ChA_Val + rT1_RamPos_ChC_Val);
    IF NOT bT1_RamPos_Degraded_1oo2 THEN
        rT1_RamPos_BumpOffset := rT1_RamPos_PrevVoted - rTempCalc;
    END_IF;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 2;
ELSIF bT1_RamPos_ChC_Fault AND (NOT bT1_RamPos_ChA_Fault) AND (NOT bT1_RamPos_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT1_RamPos_ChA_Val + rT1_RamPos_ChB_Val);
    IF NOT bT1_RamPos_Degraded_1oo2 THEN
        rT1_RamPos_BumpOffset := rT1_RamPos_PrevVoted - rTempCalc;
    END_IF;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 2;
ELSIF (NOT bT1_RamPos_ChA_Fault) AND bT1_RamPos_ChB_Fault AND bT1_RamPos_ChC_Fault THEN
    rTempCalc := rT1_RamPos_ChA_Val;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 1;
ELSIF (NOT bT1_RamPos_ChB_Fault) AND bT1_RamPos_ChA_Fault AND bT1_RamPos_ChC_Fault THEN
    rTempCalc := rT1_RamPos_ChB_Val;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 1;
ELSIF (NOT bT1_RamPos_ChC_Fault) AND bT1_RamPos_ChA_Fault AND bT1_RamPos_ChB_Fault THEN
    rTempCalc := rT1_RamPos_ChC_Val;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := FALSE;
    iT1_RamPos_QualityCode := 1;
ELSE
    rTempCalc := rT1_RamPos_PrevVoted;
    bT1_RamPos_Degraded_1oo2 := TRUE;
    bT1_RamPos_TotalLoss_0oo3 := TRUE;
    iT1_RamPos_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT1_RamPos_BumpOffset := rT1_RamPos_BumpOffset * 0.85;
IF ABS(rT1_RamPos_BumpOffset) < 0.01 THEN
    rT1_RamPos_BumpOffset := 0.0;
END_IF;
rT1_RamPos_Voted := rTempCalc + rT1_RamPos_BumpOffset;

(* --- 2oo3 TMR Triad: T2_MainPress [bar] (Range: -2.0 .. 380.0 bar) --- *)
rT2_MainPress_PrevVoted := rT2_MainPress_Voted;
rT2_MainPress_ChA_Val := rMainPress_ChA_bar;
rT2_MainPress_ChB_Val := rMainPress_ChB_bar;
rT2_MainPress_ChC_Val := rMainPress_ChC_bar;

bT2_MainPress_ChA_OOR := (rT2_MainPress_ChA_Val < -2.0) OR (rT2_MainPress_ChA_Val > 380.0);
bT2_MainPress_ChB_OOR := (rT2_MainPress_ChB_Val < -2.0) OR (rT2_MainPress_ChB_Val > 380.0);
bT2_MainPress_ChC_OOR := (rT2_MainPress_ChC_Val < -2.0) OR (rT2_MainPress_ChC_Val > 380.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT2_MainPress_ChA_Val - rT2_MainPress_ChB_Val) > rT2_MainPress_Tol THEN
    iT2_MainPress_DiscAB_Tmr_ms := iT2_MainPress_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT2_MainPress_DiscAB_Tmr_ms := 0.0;
END_IF;
bT2_MainPress_Disc_AB := (iT2_MainPress_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT2_MainPress_ChB_Val - rT2_MainPress_ChC_Val) > rT2_MainPress_Tol THEN
    iT2_MainPress_DiscBC_Tmr_ms := iT2_MainPress_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT2_MainPress_DiscBC_Tmr_ms := 0.0;
END_IF;
bT2_MainPress_Disc_BC := (iT2_MainPress_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT2_MainPress_ChA_Val - rT2_MainPress_ChC_Val) > rT2_MainPress_Tol THEN
    iT2_MainPress_DiscAC_Tmr_ms := iT2_MainPress_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT2_MainPress_DiscAC_Tmr_ms := 0.0;
END_IF;
bT2_MainPress_Disc_AC := (iT2_MainPress_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT2_MainPress_ChA_Fault := bT2_MainPress_ChA_OOR OR (bT2_MainPress_Disc_AB AND bT2_MainPress_Disc_AC AND (NOT bT2_MainPress_Disc_BC));
bT2_MainPress_ChB_Fault := bT2_MainPress_ChB_OOR OR (bT2_MainPress_Disc_AB AND bT2_MainPress_Disc_BC AND (NOT bT2_MainPress_Disc_AC));
bT2_MainPress_ChC_Fault := bT2_MainPress_ChC_OOR OR (bT2_MainPress_Disc_BC AND bT2_MainPress_Disc_AC AND (NOT bT2_MainPress_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT2_MainPress_ChA_Fault) AND (NOT bT2_MainPress_ChB_Fault) AND (NOT bT2_MainPress_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT2_MainPress_ChA_Val >= rT2_MainPress_ChB_Val) AND (rT2_MainPress_ChA_Val <= rT2_MainPress_ChC_Val)) OR ((rT2_MainPress_ChA_Val <= rT2_MainPress_ChB_Val) AND (rT2_MainPress_ChA_Val >= rT2_MainPress_ChC_Val)) THEN
        rTempCalc := rT2_MainPress_ChA_Val;
    ELSIF ((rT2_MainPress_ChB_Val >= rT2_MainPress_ChA_Val) AND (rT2_MainPress_ChB_Val <= rT2_MainPress_ChC_Val)) OR ((rT2_MainPress_ChB_Val <= rT2_MainPress_ChA_Val) AND (rT2_MainPress_ChB_Val >= rT2_MainPress_ChC_Val)) THEN
        rTempCalc := rT2_MainPress_ChB_Val;
    ELSE
        rTempCalc := rT2_MainPress_ChC_Val;
    END_IF;
    bT2_MainPress_Degraded_1oo2 := FALSE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 3;
ELSIF bT2_MainPress_ChA_Fault AND (NOT bT2_MainPress_ChB_Fault) AND (NOT bT2_MainPress_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT2_MainPress_ChB_Val + rT2_MainPress_ChC_Val);
    IF NOT bT2_MainPress_Degraded_1oo2 THEN
        rT2_MainPress_BumpOffset := rT2_MainPress_PrevVoted - rTempCalc;
    END_IF;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 2;
ELSIF bT2_MainPress_ChB_Fault AND (NOT bT2_MainPress_ChA_Fault) AND (NOT bT2_MainPress_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT2_MainPress_ChA_Val + rT2_MainPress_ChC_Val);
    IF NOT bT2_MainPress_Degraded_1oo2 THEN
        rT2_MainPress_BumpOffset := rT2_MainPress_PrevVoted - rTempCalc;
    END_IF;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 2;
ELSIF bT2_MainPress_ChC_Fault AND (NOT bT2_MainPress_ChA_Fault) AND (NOT bT2_MainPress_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT2_MainPress_ChA_Val + rT2_MainPress_ChB_Val);
    IF NOT bT2_MainPress_Degraded_1oo2 THEN
        rT2_MainPress_BumpOffset := rT2_MainPress_PrevVoted - rTempCalc;
    END_IF;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 2;
ELSIF (NOT bT2_MainPress_ChA_Fault) AND bT2_MainPress_ChB_Fault AND bT2_MainPress_ChC_Fault THEN
    rTempCalc := rT2_MainPress_ChA_Val;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 1;
ELSIF (NOT bT2_MainPress_ChB_Fault) AND bT2_MainPress_ChA_Fault AND bT2_MainPress_ChC_Fault THEN
    rTempCalc := rT2_MainPress_ChB_Val;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 1;
ELSIF (NOT bT2_MainPress_ChC_Fault) AND bT2_MainPress_ChA_Fault AND bT2_MainPress_ChB_Fault THEN
    rTempCalc := rT2_MainPress_ChC_Val;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := FALSE;
    iT2_MainPress_QualityCode := 1;
ELSE
    rTempCalc := rT2_MainPress_PrevVoted;
    bT2_MainPress_Degraded_1oo2 := TRUE;
    bT2_MainPress_TotalLoss_0oo3 := TRUE;
    iT2_MainPress_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT2_MainPress_BumpOffset := rT2_MainPress_BumpOffset * 0.85;
IF ABS(rT2_MainPress_BumpOffset) < 0.01 THEN
    rT2_MainPress_BumpOffset := 0.0;
END_IF;
rT2_MainPress_Voted := rTempCalc + rT2_MainPress_BumpOffset;

(* --- 2oo3 TMR Triad: T3_ExitPyro [deg C] (Range: 150.0 .. 680.0 deg C) --- *)
rT3_ExitPyro_PrevVoted := rT3_ExitPyro_Voted;
rT3_ExitPyro_ChA_Val := rExitPyro_ChA_degC;
rT3_ExitPyro_ChB_Val := rExitPyro_ChB_degC;
rT3_ExitPyro_ChC_Val := rExitPyro_ChC_degC;

bT3_ExitPyro_ChA_OOR := (rT3_ExitPyro_ChA_Val < 150.0) OR (rT3_ExitPyro_ChA_Val > 680.0);
bT3_ExitPyro_ChB_OOR := (rT3_ExitPyro_ChB_Val < 150.0) OR (rT3_ExitPyro_ChB_Val > 680.0);
bT3_ExitPyro_ChC_OOR := (rT3_ExitPyro_ChC_Val < 150.0) OR (rT3_ExitPyro_ChC_Val > 680.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT3_ExitPyro_ChA_Val - rT3_ExitPyro_ChB_Val) > rT3_ExitPyro_Tol THEN
    iT3_ExitPyro_DiscAB_Tmr_ms := iT3_ExitPyro_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT3_ExitPyro_DiscAB_Tmr_ms := 0.0;
END_IF;
bT3_ExitPyro_Disc_AB := (iT3_ExitPyro_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT3_ExitPyro_ChB_Val - rT3_ExitPyro_ChC_Val) > rT3_ExitPyro_Tol THEN
    iT3_ExitPyro_DiscBC_Tmr_ms := iT3_ExitPyro_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT3_ExitPyro_DiscBC_Tmr_ms := 0.0;
END_IF;
bT3_ExitPyro_Disc_BC := (iT3_ExitPyro_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT3_ExitPyro_ChA_Val - rT3_ExitPyro_ChC_Val) > rT3_ExitPyro_Tol THEN
    iT3_ExitPyro_DiscAC_Tmr_ms := iT3_ExitPyro_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT3_ExitPyro_DiscAC_Tmr_ms := 0.0;
END_IF;
bT3_ExitPyro_Disc_AC := (iT3_ExitPyro_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT3_ExitPyro_ChA_Fault := bT3_ExitPyro_ChA_OOR OR (bT3_ExitPyro_Disc_AB AND bT3_ExitPyro_Disc_AC AND (NOT bT3_ExitPyro_Disc_BC));
bT3_ExitPyro_ChB_Fault := bT3_ExitPyro_ChB_OOR OR (bT3_ExitPyro_Disc_AB AND bT3_ExitPyro_Disc_BC AND (NOT bT3_ExitPyro_Disc_AC));
bT3_ExitPyro_ChC_Fault := bT3_ExitPyro_ChC_OOR OR (bT3_ExitPyro_Disc_BC AND bT3_ExitPyro_Disc_AC AND (NOT bT3_ExitPyro_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT3_ExitPyro_ChA_Fault) AND (NOT bT3_ExitPyro_ChB_Fault) AND (NOT bT3_ExitPyro_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT3_ExitPyro_ChA_Val >= rT3_ExitPyro_ChB_Val) AND (rT3_ExitPyro_ChA_Val <= rT3_ExitPyro_ChC_Val)) OR ((rT3_ExitPyro_ChA_Val <= rT3_ExitPyro_ChB_Val) AND (rT3_ExitPyro_ChA_Val >= rT3_ExitPyro_ChC_Val)) THEN
        rTempCalc := rT3_ExitPyro_ChA_Val;
    ELSIF ((rT3_ExitPyro_ChB_Val >= rT3_ExitPyro_ChA_Val) AND (rT3_ExitPyro_ChB_Val <= rT3_ExitPyro_ChC_Val)) OR ((rT3_ExitPyro_ChB_Val <= rT3_ExitPyro_ChA_Val) AND (rT3_ExitPyro_ChB_Val >= rT3_ExitPyro_ChC_Val)) THEN
        rTempCalc := rT3_ExitPyro_ChB_Val;
    ELSE
        rTempCalc := rT3_ExitPyro_ChC_Val;
    END_IF;
    bT3_ExitPyro_Degraded_1oo2 := FALSE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 3;
ELSIF bT3_ExitPyro_ChA_Fault AND (NOT bT3_ExitPyro_ChB_Fault) AND (NOT bT3_ExitPyro_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT3_ExitPyro_ChB_Val + rT3_ExitPyro_ChC_Val);
    IF NOT bT3_ExitPyro_Degraded_1oo2 THEN
        rT3_ExitPyro_BumpOffset := rT3_ExitPyro_PrevVoted - rTempCalc;
    END_IF;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 2;
ELSIF bT3_ExitPyro_ChB_Fault AND (NOT bT3_ExitPyro_ChA_Fault) AND (NOT bT3_ExitPyro_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT3_ExitPyro_ChA_Val + rT3_ExitPyro_ChC_Val);
    IF NOT bT3_ExitPyro_Degraded_1oo2 THEN
        rT3_ExitPyro_BumpOffset := rT3_ExitPyro_PrevVoted - rTempCalc;
    END_IF;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 2;
ELSIF bT3_ExitPyro_ChC_Fault AND (NOT bT3_ExitPyro_ChA_Fault) AND (NOT bT3_ExitPyro_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT3_ExitPyro_ChA_Val + rT3_ExitPyro_ChB_Val);
    IF NOT bT3_ExitPyro_Degraded_1oo2 THEN
        rT3_ExitPyro_BumpOffset := rT3_ExitPyro_PrevVoted - rTempCalc;
    END_IF;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 2;
ELSIF (NOT bT3_ExitPyro_ChA_Fault) AND bT3_ExitPyro_ChB_Fault AND bT3_ExitPyro_ChC_Fault THEN
    rTempCalc := rT3_ExitPyro_ChA_Val;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 1;
ELSIF (NOT bT3_ExitPyro_ChB_Fault) AND bT3_ExitPyro_ChA_Fault AND bT3_ExitPyro_ChC_Fault THEN
    rTempCalc := rT3_ExitPyro_ChB_Val;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 1;
ELSIF (NOT bT3_ExitPyro_ChC_Fault) AND bT3_ExitPyro_ChA_Fault AND bT3_ExitPyro_ChB_Fault THEN
    rTempCalc := rT3_ExitPyro_ChC_Val;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := FALSE;
    iT3_ExitPyro_QualityCode := 1;
ELSE
    rTempCalc := rT3_ExitPyro_PrevVoted;
    bT3_ExitPyro_Degraded_1oo2 := TRUE;
    bT3_ExitPyro_TotalLoss_0oo3 := TRUE;
    iT3_ExitPyro_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT3_ExitPyro_BumpOffset := rT3_ExitPyro_BumpOffset * 0.85;
IF ABS(rT3_ExitPyro_BumpOffset) < 0.01 THEN
    rT3_ExitPyro_BumpOffset := 0.0;
END_IF;
rT3_ExitPyro_Voted := rTempCalc + rT3_ExitPyro_BumpOffset;

(* --- 2oo3 TMR Triad: T4_ContZ4 [deg C] (Range: 10.0 .. 620.0 deg C) --- *)
rT4_ContZ4_PrevVoted := rT4_ContZ4_Voted;
rT4_ContZ4_ChA_Val := rContZ4Temp_ChA_degC;
rT4_ContZ4_ChB_Val := rContZ4Temp_ChB_degC;
rT4_ContZ4_ChC_Val := rContZ4Temp_ChC_degC;

bT4_ContZ4_ChA_OOR := (rT4_ContZ4_ChA_Val < 10.0) OR (rT4_ContZ4_ChA_Val > 620.0);
bT4_ContZ4_ChB_OOR := (rT4_ContZ4_ChB_Val < 10.0) OR (rT4_ContZ4_ChB_Val > 620.0);
bT4_ContZ4_ChC_OOR := (rT4_ContZ4_ChC_Val < 10.0) OR (rT4_ContZ4_ChC_Val > 620.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT4_ContZ4_ChA_Val - rT4_ContZ4_ChB_Val) > rT4_ContZ4_Tol THEN
    iT4_ContZ4_DiscAB_Tmr_ms := iT4_ContZ4_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT4_ContZ4_DiscAB_Tmr_ms := 0.0;
END_IF;
bT4_ContZ4_Disc_AB := (iT4_ContZ4_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT4_ContZ4_ChB_Val - rT4_ContZ4_ChC_Val) > rT4_ContZ4_Tol THEN
    iT4_ContZ4_DiscBC_Tmr_ms := iT4_ContZ4_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT4_ContZ4_DiscBC_Tmr_ms := 0.0;
END_IF;
bT4_ContZ4_Disc_BC := (iT4_ContZ4_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT4_ContZ4_ChA_Val - rT4_ContZ4_ChC_Val) > rT4_ContZ4_Tol THEN
    iT4_ContZ4_DiscAC_Tmr_ms := iT4_ContZ4_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT4_ContZ4_DiscAC_Tmr_ms := 0.0;
END_IF;
bT4_ContZ4_Disc_AC := (iT4_ContZ4_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT4_ContZ4_ChA_Fault := bT4_ContZ4_ChA_OOR OR (bT4_ContZ4_Disc_AB AND bT4_ContZ4_Disc_AC AND (NOT bT4_ContZ4_Disc_BC));
bT4_ContZ4_ChB_Fault := bT4_ContZ4_ChB_OOR OR (bT4_ContZ4_Disc_AB AND bT4_ContZ4_Disc_BC AND (NOT bT4_ContZ4_Disc_AC));
bT4_ContZ4_ChC_Fault := bT4_ContZ4_ChC_OOR OR (bT4_ContZ4_Disc_BC AND bT4_ContZ4_Disc_AC AND (NOT bT4_ContZ4_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT4_ContZ4_ChA_Fault) AND (NOT bT4_ContZ4_ChB_Fault) AND (NOT bT4_ContZ4_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT4_ContZ4_ChA_Val >= rT4_ContZ4_ChB_Val) AND (rT4_ContZ4_ChA_Val <= rT4_ContZ4_ChC_Val)) OR ((rT4_ContZ4_ChA_Val <= rT4_ContZ4_ChB_Val) AND (rT4_ContZ4_ChA_Val >= rT4_ContZ4_ChC_Val)) THEN
        rTempCalc := rT4_ContZ4_ChA_Val;
    ELSIF ((rT4_ContZ4_ChB_Val >= rT4_ContZ4_ChA_Val) AND (rT4_ContZ4_ChB_Val <= rT4_ContZ4_ChC_Val)) OR ((rT4_ContZ4_ChB_Val <= rT4_ContZ4_ChA_Val) AND (rT4_ContZ4_ChB_Val >= rT4_ContZ4_ChC_Val)) THEN
        rTempCalc := rT4_ContZ4_ChB_Val;
    ELSE
        rTempCalc := rT4_ContZ4_ChC_Val;
    END_IF;
    bT4_ContZ4_Degraded_1oo2 := FALSE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 3;
ELSIF bT4_ContZ4_ChA_Fault AND (NOT bT4_ContZ4_ChB_Fault) AND (NOT bT4_ContZ4_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT4_ContZ4_ChB_Val + rT4_ContZ4_ChC_Val);
    IF NOT bT4_ContZ4_Degraded_1oo2 THEN
        rT4_ContZ4_BumpOffset := rT4_ContZ4_PrevVoted - rTempCalc;
    END_IF;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 2;
ELSIF bT4_ContZ4_ChB_Fault AND (NOT bT4_ContZ4_ChA_Fault) AND (NOT bT4_ContZ4_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT4_ContZ4_ChA_Val + rT4_ContZ4_ChC_Val);
    IF NOT bT4_ContZ4_Degraded_1oo2 THEN
        rT4_ContZ4_BumpOffset := rT4_ContZ4_PrevVoted - rTempCalc;
    END_IF;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 2;
ELSIF bT4_ContZ4_ChC_Fault AND (NOT bT4_ContZ4_ChA_Fault) AND (NOT bT4_ContZ4_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT4_ContZ4_ChA_Val + rT4_ContZ4_ChB_Val);
    IF NOT bT4_ContZ4_Degraded_1oo2 THEN
        rT4_ContZ4_BumpOffset := rT4_ContZ4_PrevVoted - rTempCalc;
    END_IF;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 2;
ELSIF (NOT bT4_ContZ4_ChA_Fault) AND bT4_ContZ4_ChB_Fault AND bT4_ContZ4_ChC_Fault THEN
    rTempCalc := rT4_ContZ4_ChA_Val;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 1;
ELSIF (NOT bT4_ContZ4_ChB_Fault) AND bT4_ContZ4_ChA_Fault AND bT4_ContZ4_ChC_Fault THEN
    rTempCalc := rT4_ContZ4_ChB_Val;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 1;
ELSIF (NOT bT4_ContZ4_ChC_Fault) AND bT4_ContZ4_ChA_Fault AND bT4_ContZ4_ChB_Fault THEN
    rTempCalc := rT4_ContZ4_ChC_Val;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := FALSE;
    iT4_ContZ4_QualityCode := 1;
ELSE
    rTempCalc := rT4_ContZ4_PrevVoted;
    bT4_ContZ4_Degraded_1oo2 := TRUE;
    bT4_ContZ4_TotalLoss_0oo3 := TRUE;
    iT4_ContZ4_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT4_ContZ4_BumpOffset := rT4_ContZ4_BumpOffset * 0.85;
IF ABS(rT4_ContZ4_BumpOffset) < 0.01 THEN
    rT4_ContZ4_BumpOffset := 0.0;
END_IF;
rT4_ContZ4_Voted := rTempCalc + rT4_ContZ4_BumpOffset;

(* --- 2oo3 TMR Triad: T5_N2Flow [kg/min] (Range: -0.2 .. 30.0 kg/min) --- *)
rT5_N2Flow_PrevVoted := rT5_N2Flow_Voted;
rT5_N2Flow_ChA_Val := rN2Flow_ChA_kg_min;
rT5_N2Flow_ChB_Val := rN2Flow_ChB_kg_min;
rT5_N2Flow_ChC_Val := rN2Flow_ChC_kg_min;

bT5_N2Flow_ChA_OOR := (rT5_N2Flow_ChA_Val < -0.2) OR (rT5_N2Flow_ChA_Val > 30.0);
bT5_N2Flow_ChB_OOR := (rT5_N2Flow_ChB_Val < -0.2) OR (rT5_N2Flow_ChB_Val > 30.0);
bT5_N2Flow_ChC_OOR := (rT5_N2Flow_ChC_Val < -0.2) OR (rT5_N2Flow_ChC_Val > 30.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT5_N2Flow_ChA_Val - rT5_N2Flow_ChB_Val) > rT5_N2Flow_Tol THEN
    iT5_N2Flow_DiscAB_Tmr_ms := iT5_N2Flow_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT5_N2Flow_DiscAB_Tmr_ms := 0.0;
END_IF;
bT5_N2Flow_Disc_AB := (iT5_N2Flow_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT5_N2Flow_ChB_Val - rT5_N2Flow_ChC_Val) > rT5_N2Flow_Tol THEN
    iT5_N2Flow_DiscBC_Tmr_ms := iT5_N2Flow_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT5_N2Flow_DiscBC_Tmr_ms := 0.0;
END_IF;
bT5_N2Flow_Disc_BC := (iT5_N2Flow_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT5_N2Flow_ChA_Val - rT5_N2Flow_ChC_Val) > rT5_N2Flow_Tol THEN
    iT5_N2Flow_DiscAC_Tmr_ms := iT5_N2Flow_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT5_N2Flow_DiscAC_Tmr_ms := 0.0;
END_IF;
bT5_N2Flow_Disc_AC := (iT5_N2Flow_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT5_N2Flow_ChA_Fault := bT5_N2Flow_ChA_OOR OR (bT5_N2Flow_Disc_AB AND bT5_N2Flow_Disc_AC AND (NOT bT5_N2Flow_Disc_BC));
bT5_N2Flow_ChB_Fault := bT5_N2Flow_ChB_OOR OR (bT5_N2Flow_Disc_AB AND bT5_N2Flow_Disc_BC AND (NOT bT5_N2Flow_Disc_AC));
bT5_N2Flow_ChC_Fault := bT5_N2Flow_ChC_OOR OR (bT5_N2Flow_Disc_BC AND bT5_N2Flow_Disc_AC AND (NOT bT5_N2Flow_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT5_N2Flow_ChA_Fault) AND (NOT bT5_N2Flow_ChB_Fault) AND (NOT bT5_N2Flow_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT5_N2Flow_ChA_Val >= rT5_N2Flow_ChB_Val) AND (rT5_N2Flow_ChA_Val <= rT5_N2Flow_ChC_Val)) OR ((rT5_N2Flow_ChA_Val <= rT5_N2Flow_ChB_Val) AND (rT5_N2Flow_ChA_Val >= rT5_N2Flow_ChC_Val)) THEN
        rTempCalc := rT5_N2Flow_ChA_Val;
    ELSIF ((rT5_N2Flow_ChB_Val >= rT5_N2Flow_ChA_Val) AND (rT5_N2Flow_ChB_Val <= rT5_N2Flow_ChC_Val)) OR ((rT5_N2Flow_ChB_Val <= rT5_N2Flow_ChA_Val) AND (rT5_N2Flow_ChB_Val >= rT5_N2Flow_ChC_Val)) THEN
        rTempCalc := rT5_N2Flow_ChB_Val;
    ELSE
        rTempCalc := rT5_N2Flow_ChC_Val;
    END_IF;
    bT5_N2Flow_Degraded_1oo2 := FALSE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 3;
ELSIF bT5_N2Flow_ChA_Fault AND (NOT bT5_N2Flow_ChB_Fault) AND (NOT bT5_N2Flow_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT5_N2Flow_ChB_Val + rT5_N2Flow_ChC_Val);
    IF NOT bT5_N2Flow_Degraded_1oo2 THEN
        rT5_N2Flow_BumpOffset := rT5_N2Flow_PrevVoted - rTempCalc;
    END_IF;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 2;
ELSIF bT5_N2Flow_ChB_Fault AND (NOT bT5_N2Flow_ChA_Fault) AND (NOT bT5_N2Flow_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT5_N2Flow_ChA_Val + rT5_N2Flow_ChC_Val);
    IF NOT bT5_N2Flow_Degraded_1oo2 THEN
        rT5_N2Flow_BumpOffset := rT5_N2Flow_PrevVoted - rTempCalc;
    END_IF;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 2;
ELSIF bT5_N2Flow_ChC_Fault AND (NOT bT5_N2Flow_ChA_Fault) AND (NOT bT5_N2Flow_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT5_N2Flow_ChA_Val + rT5_N2Flow_ChB_Val);
    IF NOT bT5_N2Flow_Degraded_1oo2 THEN
        rT5_N2Flow_BumpOffset := rT5_N2Flow_PrevVoted - rTempCalc;
    END_IF;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 2;
ELSIF (NOT bT5_N2Flow_ChA_Fault) AND bT5_N2Flow_ChB_Fault AND bT5_N2Flow_ChC_Fault THEN
    rTempCalc := rT5_N2Flow_ChA_Val;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 1;
ELSIF (NOT bT5_N2Flow_ChB_Fault) AND bT5_N2Flow_ChA_Fault AND bT5_N2Flow_ChC_Fault THEN
    rTempCalc := rT5_N2Flow_ChB_Val;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 1;
ELSIF (NOT bT5_N2Flow_ChC_Fault) AND bT5_N2Flow_ChA_Fault AND bT5_N2Flow_ChB_Fault THEN
    rTempCalc := rT5_N2Flow_ChC_Val;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := FALSE;
    iT5_N2Flow_QualityCode := 1;
ELSE
    rTempCalc := rT5_N2Flow_PrevVoted;
    bT5_N2Flow_Degraded_1oo2 := TRUE;
    bT5_N2Flow_TotalLoss_0oo3 := TRUE;
    iT5_N2Flow_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT5_N2Flow_BumpOffset := rT5_N2Flow_BumpOffset * 0.85;
IF ABS(rT5_N2Flow_BumpOffset) < 0.01 THEN
    rT5_N2Flow_BumpOffset := 0.0;
END_IF;
rT5_N2Flow_Voted := rTempCalc + rT5_N2Flow_BumpOffset;

(* --- 2oo3 TMR Triad: T6_OilTemp [deg C] (Range: -5.0 .. 110.0 deg C) --- *)
rT6_OilTemp_PrevVoted := rT6_OilTemp_Voted;
rT6_OilTemp_ChA_Val := rOilTemp_ChA_degC;
rT6_OilTemp_ChB_Val := rOilTemp_ChB_degC;
rT6_OilTemp_ChC_Val := rOilTemp_ChC_degC;

bT6_OilTemp_ChA_OOR := (rT6_OilTemp_ChA_Val < -5.0) OR (rT6_OilTemp_ChA_Val > 110.0);
bT6_OilTemp_ChB_OOR := (rT6_OilTemp_ChB_Val < -5.0) OR (rT6_OilTemp_ChB_Val > 110.0);
bT6_OilTemp_ChC_OOR := (rT6_OilTemp_ChC_Val < -5.0) OR (rT6_OilTemp_ChC_Val > 110.0);

(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)
IF ABS(rT6_OilTemp_ChA_Val - rT6_OilTemp_ChB_Val) > rT6_OilTemp_Tol THEN
    iT6_OilTemp_DiscAB_Tmr_ms := iT6_OilTemp_DiscAB_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT6_OilTemp_DiscAB_Tmr_ms := 0.0;
END_IF;
bT6_OilTemp_Disc_AB := (iT6_OilTemp_DiscAB_Tmr_ms >= 200.0);

IF ABS(rT6_OilTemp_ChB_Val - rT6_OilTemp_ChC_Val) > rT6_OilTemp_Tol THEN
    iT6_OilTemp_DiscBC_Tmr_ms := iT6_OilTemp_DiscBC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT6_OilTemp_DiscBC_Tmr_ms := 0.0;
END_IF;
bT6_OilTemp_Disc_BC := (iT6_OilTemp_DiscBC_Tmr_ms >= 200.0);

IF ABS(rT6_OilTemp_ChA_Val - rT6_OilTemp_ChC_Val) > rT6_OilTemp_Tol THEN
    iT6_OilTemp_DiscAC_Tmr_ms := iT6_OilTemp_DiscAC_Tmr_ms + rParam_SampleTime_ms;
ELSE
    iT6_OilTemp_DiscAC_Tmr_ms := 0.0;
END_IF;
bT6_OilTemp_Disc_AC := (iT6_OilTemp_DiscAC_Tmr_ms >= 200.0);

(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)
bT6_OilTemp_ChA_Fault := bT6_OilTemp_ChA_OOR OR (bT6_OilTemp_Disc_AB AND bT6_OilTemp_Disc_AC AND (NOT bT6_OilTemp_Disc_BC));
bT6_OilTemp_ChB_Fault := bT6_OilTemp_ChB_OOR OR (bT6_OilTemp_Disc_AB AND bT6_OilTemp_Disc_BC AND (NOT bT6_OilTemp_Disc_AC));
bT6_OilTemp_ChC_Fault := bT6_OilTemp_ChC_OOR OR (bT6_OilTemp_Disc_BC AND bT6_OilTemp_Disc_AC AND (NOT bT6_OilTemp_Disc_AB));

(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)
IF (NOT bT6_OilTemp_ChA_Fault) AND (NOT bT6_OilTemp_ChB_Fault) AND (NOT bT6_OilTemp_ChC_Fault) THEN
    (* Exact 3-Channel Median Selection *)
    IF ((rT6_OilTemp_ChA_Val >= rT6_OilTemp_ChB_Val) AND (rT6_OilTemp_ChA_Val <= rT6_OilTemp_ChC_Val)) OR ((rT6_OilTemp_ChA_Val <= rT6_OilTemp_ChB_Val) AND (rT6_OilTemp_ChA_Val >= rT6_OilTemp_ChC_Val)) THEN
        rTempCalc := rT6_OilTemp_ChA_Val;
    ELSIF ((rT6_OilTemp_ChB_Val >= rT6_OilTemp_ChA_Val) AND (rT6_OilTemp_ChB_Val <= rT6_OilTemp_ChC_Val)) OR ((rT6_OilTemp_ChB_Val <= rT6_OilTemp_ChA_Val) AND (rT6_OilTemp_ChB_Val >= rT6_OilTemp_ChC_Val)) THEN
        rTempCalc := rT6_OilTemp_ChB_Val;
    ELSE
        rTempCalc := rT6_OilTemp_ChC_Val;
    END_IF;
    bT6_OilTemp_Degraded_1oo2 := FALSE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 3;
ELSIF bT6_OilTemp_ChA_Fault AND (NOT bT6_OilTemp_ChB_Fault) AND (NOT bT6_OilTemp_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT6_OilTemp_ChB_Val + rT6_OilTemp_ChC_Val);
    IF NOT bT6_OilTemp_Degraded_1oo2 THEN
        rT6_OilTemp_BumpOffset := rT6_OilTemp_PrevVoted - rTempCalc;
    END_IF;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 2;
ELSIF bT6_OilTemp_ChB_Fault AND (NOT bT6_OilTemp_ChA_Fault) AND (NOT bT6_OilTemp_ChC_Fault) THEN
    rTempCalc := 0.5 * (rT6_OilTemp_ChA_Val + rT6_OilTemp_ChC_Val);
    IF NOT bT6_OilTemp_Degraded_1oo2 THEN
        rT6_OilTemp_BumpOffset := rT6_OilTemp_PrevVoted - rTempCalc;
    END_IF;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 2;
ELSIF bT6_OilTemp_ChC_Fault AND (NOT bT6_OilTemp_ChA_Fault) AND (NOT bT6_OilTemp_ChB_Fault) THEN
    rTempCalc := 0.5 * (rT6_OilTemp_ChA_Val + rT6_OilTemp_ChB_Val);
    IF NOT bT6_OilTemp_Degraded_1oo2 THEN
        rT6_OilTemp_BumpOffset := rT6_OilTemp_PrevVoted - rTempCalc;
    END_IF;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 2;
ELSIF (NOT bT6_OilTemp_ChA_Fault) AND bT6_OilTemp_ChB_Fault AND bT6_OilTemp_ChC_Fault THEN
    rTempCalc := rT6_OilTemp_ChA_Val;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 1;
ELSIF (NOT bT6_OilTemp_ChB_Fault) AND bT6_OilTemp_ChA_Fault AND bT6_OilTemp_ChC_Fault THEN
    rTempCalc := rT6_OilTemp_ChB_Val;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 1;
ELSIF (NOT bT6_OilTemp_ChC_Fault) AND bT6_OilTemp_ChA_Fault AND bT6_OilTemp_ChB_Fault THEN
    rTempCalc := rT6_OilTemp_ChC_Val;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := FALSE;
    iT6_OilTemp_QualityCode := 1;
ELSE
    rTempCalc := rT6_OilTemp_PrevVoted;
    bT6_OilTemp_Degraded_1oo2 := TRUE;
    bT6_OilTemp_TotalLoss_0oo3 := TRUE;
    iT6_OilTemp_QualityCode := 0;
END_IF;

(* Bumpless Exponential Offset Decay Over 20 Scans *)
rT6_OilTemp_BumpOffset := rT6_OilTemp_BumpOffset * 0.85;
IF ABS(rT6_OilTemp_BumpOffset) < 0.01 THEN
    rT6_OilTemp_BumpOffset := 0.0;
END_IF;
rT6_OilTemp_Voted := rTempCalc + rT6_OilTemp_BumpOffset;

(* Map Voted Triad Signals to Physical Telemetry Outputs *)
rVal_RamPosVoted_mm := rT1_RamPos_Voted;
rVal_MainPressVoted_bar := rT2_MainPress_Voted;
rVal_ExitTempVoted_degC := rT3_ExitPyro_Voted;
rVal_MainThrust_kN := rVal_MainPressVoted_bar * 100.0 * rRamArea_m2;
IF diScanCounter > 1 THEN
    rRamSpeedRaw_mm_s := (rVal_RamPosVoted_mm - rRamPosPrev_mm) / rTs_sec;
ELSE
    rRamSpeedRaw_mm_s := 0.0;
END_IF;
rRamPosPrev_mm := rVal_RamPosVoted_mm;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES BILLET DEFORMATION & 8x8 STATE-SPACE OBSERVER      *)
(* ============================================================================ *)

(* --- 2.1 Dynamic Billet Geometry & Axial Taper Thermal Interpolation --- *)
rObs_RemBilletLen_mm := rParam_BilletLength_mm - rVal_RamPosVoted_mm;
IF rObs_RemBilletLen_mm < 15.0 THEN
    rObs_RemBilletLen_mm := 15.0;
ELSIF rObs_RemBilletLen_mm > rParam_BilletLength_mm THEN
    rObs_RemBilletLen_mm := rParam_BilletLength_mm;
END_IF;

IF rParam_BilletLength_mm > 50.0 THEN
    rTempCalc := (rParam_BilletLength_mm - rObs_RemBilletLen_mm) / rParam_BilletLength_mm;
    IF rTempCalc < 0.0 THEN rTempCalc := 0.0; END_IF;
    IF rTempCalc > 1.0 THEN rTempCalc := 1.0; END_IF;
    rObs_BilletInitialTemp_degC := rParam_BilletFrontTemp_degC - rTempCalc * (rParam_BilletFrontTemp_degC - rParam_BilletRearTemp_degC);
ELSE
    rObs_BilletInitialTemp_degC := rParam_BilletFrontTemp_degC;
END_IF;

(* --- 2.2 Alloy-Specific Zener-Hollomon Constitutive Flow Stress & Adiabatic Heat --- *)
IF rVal_RamSpeedEst_mm_s > 0.05 THEN
    rObs_StrainRate_1_s := (6.0 * rVal_RamSpeedEst_mm_s * LN(MAX(rParam_ExtrusionRatio, 2.0))) / MAX(rParam_BilletDiam_mm, 50.0);
ELSE
    rObs_StrainRate_1_s := 0.001;
END_IF;

IF iAlloyCode = 7075 THEN
    rObs_FlowStress_MPa := rParam_FlowStressK0_MPa * 1.48 * EXP(1450.0 / MAX(x_hat[4] + 273.15, 400.0) - 2.05) * EXPT(MAX(rObs_StrainRate_1_s, 0.01), 0.145);
ELSIF iAlloyCode = 6082 THEN
    rObs_FlowStress_MPa := rParam_FlowStressK0_MPa * 1.12 * EXP(1280.0 / MAX(x_hat[4] + 273.15, 400.0) - 1.85) * EXPT(MAX(rObs_StrainRate_1_s, 0.01), 0.125);
ELSE
    rObs_FlowStress_MPa := rParam_FlowStressK0_MPa * 1.00 * EXP(1210.0 / MAX(x_hat[4] + 273.15, 400.0) - 1.78) * EXPT(MAX(rObs_StrainRate_1_s, 0.01), 0.118);
END_IF;

(* Plastic Deformation Power Wp [kW] = Force [kN] * Velocity [m/s] *)
IF rVal_RamSpeedEst_mm_s > 0.0 THEN
    rObs_PlasticWork_kW := rVal_MainThrust_kN * (rVal_RamSpeedEst_mm_s * 0.001);
    rObs_FrictionShear_kW := (0.577 * rObs_FlowStress_MPa * 1000.0) * (3.14159265 * (rParam_BilletDiam_mm * 0.001) * (rObs_RemBilletLen_mm * 0.001)) * (rVal_RamSpeedEst_mm_s * 0.001) * 0.32;
ELSE
    rObs_PlasticWork_kW := 0.0;
    rObs_FrictionShear_kW := 0.0;
END_IF;

rVal_AdiabaticHeat_kW := (rObs_TaylorQuinneyBeta * rObs_PlasticWork_kW) + rObs_FrictionShear_kW;
rObs_CumulWork_kJ := rObs_CumulWork_kJ + (rObs_PlasticWork_kW * rTs_sec);
rVal_ThermalEnergy_kJ := rObs_CumulWork_kJ;

(* Cryogenic LN2 Heat Removal Power [kW]: Latent 199 kJ/kg + Sensible 1.04 kJ/(kg*K) *)
rObs_N2CoolingPower_kW := (rT5_N2Flow_Voted / 60.0) * (199.0 + 1.04 * (rDieBolsterTemp_degC + 195.8)) * 0.68;
rObs_ContHeatFlux_kW := 0.042 * (rT4_ContZ4_Voted - rObs_BilletInitialTemp_degC);
rObs_AdiabaticDeltaT_degC := (rVal_AdiabaticHeat_kW - rObs_N2CoolingPower_kW) * 0.065;
rObs_HydraulicFlow_L_min := rRamArea_m2 * (rVal_RamSpeedEst_mm_s * 0.001) * 60000.0;

(* --- 2.3 Measurement & Applied Control Vector Assembly --- *)
y_meas[1] := rVal_RamPosVoted_mm;
y_meas[2] := rRamSpeedRaw_mm_s;
y_meas[3] := rVal_MainPressVoted_bar;
y_meas[4] := rObs_BilletInitialTemp_degC + rObs_AdiabaticDeltaT_degC;
y_meas[5] := rVal_ExitTempVoted_degC;
y_meas[6] := 0.5 * (rContZ1Temp_degC + rContZ2Temp_degC);
y_meas[7] := 0.5 * (rContZ3Temp_degC + rT4_ContZ4_Voted);
y_meas[8] := rVal_AdiabaticHeat_kW;

u_curr[1] := rOut_MainRamValve_pct;
u_curr[2] := rOut_PropReliefSet_bar - 315.0;
u_curr[3] := 0.5 * (rOut_ContZ1HeatPower_pct + rOut_ContZ2HeatPower_pct);
u_curr[4] := 0.5 * (rOut_ContZ3HeatPower_pct + rOut_ContZ4HeatPower_pct);
u_curr[5] := rOut_N2DieCoolingValve_pct;
u_curr[6] := rOut_PullerTensionRef_kN;

(* --- 2.4 Explicitly Unrolled Output Equation: y_hat = C_mat * x_hat + D_mat * u_curr --- *)
y_hat[1] := (C_mat[1, 1] * x_hat[1]) + (C_mat[1, 2] * x_hat[2]) + (C_mat[1, 3] * x_hat[3]) + (C_mat[1, 4] * x_hat[4]) + (C_mat[1, 5] * x_hat[5]) + (C_mat[1, 6] * x_hat[6]) + (C_mat[1, 7] * x_hat[7]) + (C_mat[1, 8] * x_hat[8]) + (D_mat[1, 1] * u_curr[1]) + (D_mat[1, 2] * u_curr[2]) + (D_mat[1, 3] * u_curr[3]) + (D_mat[1, 4] * u_curr[4]) + (D_mat[1, 5] * u_curr[5]) + (D_mat[1, 6] * u_curr[6]);
y_innov[1] := y_meas[1] - y_hat[1];
y_hat[2] := (C_mat[2, 1] * x_hat[1]) + (C_mat[2, 2] * x_hat[2]) + (C_mat[2, 3] * x_hat[3]) + (C_mat[2, 4] * x_hat[4]) + (C_mat[2, 5] * x_hat[5]) + (C_mat[2, 6] * x_hat[6]) + (C_mat[2, 7] * x_hat[7]) + (C_mat[2, 8] * x_hat[8]) + (D_mat[2, 1] * u_curr[1]) + (D_mat[2, 2] * u_curr[2]) + (D_mat[2, 3] * u_curr[3]) + (D_mat[2, 4] * u_curr[4]) + (D_mat[2, 5] * u_curr[5]) + (D_mat[2, 6] * u_curr[6]);
y_innov[2] := y_meas[2] - y_hat[2];
y_hat[3] := (C_mat[3, 1] * x_hat[1]) + (C_mat[3, 2] * x_hat[2]) + (C_mat[3, 3] * x_hat[3]) + (C_mat[3, 4] * x_hat[4]) + (C_mat[3, 5] * x_hat[5]) + (C_mat[3, 6] * x_hat[6]) + (C_mat[3, 7] * x_hat[7]) + (C_mat[3, 8] * x_hat[8]) + (D_mat[3, 1] * u_curr[1]) + (D_mat[3, 2] * u_curr[2]) + (D_mat[3, 3] * u_curr[3]) + (D_mat[3, 4] * u_curr[4]) + (D_mat[3, 5] * u_curr[5]) + (D_mat[3, 6] * u_curr[6]);
y_innov[3] := y_meas[3] - y_hat[3];
y_hat[4] := (C_mat[4, 1] * x_hat[1]) + (C_mat[4, 2] * x_hat[2]) + (C_mat[4, 3] * x_hat[3]) + (C_mat[4, 4] * x_hat[4]) + (C_mat[4, 5] * x_hat[5]) + (C_mat[4, 6] * x_hat[6]) + (C_mat[4, 7] * x_hat[7]) + (C_mat[4, 8] * x_hat[8]) + (D_mat[4, 1] * u_curr[1]) + (D_mat[4, 2] * u_curr[2]) + (D_mat[4, 3] * u_curr[3]) + (D_mat[4, 4] * u_curr[4]) + (D_mat[4, 5] * u_curr[5]) + (D_mat[4, 6] * u_curr[6]);
y_innov[4] := y_meas[4] - y_hat[4];
y_hat[5] := (C_mat[5, 1] * x_hat[1]) + (C_mat[5, 2] * x_hat[2]) + (C_mat[5, 3] * x_hat[3]) + (C_mat[5, 4] * x_hat[4]) + (C_mat[5, 5] * x_hat[5]) + (C_mat[5, 6] * x_hat[6]) + (C_mat[5, 7] * x_hat[7]) + (C_mat[5, 8] * x_hat[8]) + (D_mat[5, 1] * u_curr[1]) + (D_mat[5, 2] * u_curr[2]) + (D_mat[5, 3] * u_curr[3]) + (D_mat[5, 4] * u_curr[4]) + (D_mat[5, 5] * u_curr[5]) + (D_mat[5, 6] * u_curr[6]);
y_innov[5] := y_meas[5] - y_hat[5];
y_hat[6] := (C_mat[6, 1] * x_hat[1]) + (C_mat[6, 2] * x_hat[2]) + (C_mat[6, 3] * x_hat[3]) + (C_mat[6, 4] * x_hat[4]) + (C_mat[6, 5] * x_hat[5]) + (C_mat[6, 6] * x_hat[6]) + (C_mat[6, 7] * x_hat[7]) + (C_mat[6, 8] * x_hat[8]) + (D_mat[6, 1] * u_curr[1]) + (D_mat[6, 2] * u_curr[2]) + (D_mat[6, 3] * u_curr[3]) + (D_mat[6, 4] * u_curr[4]) + (D_mat[6, 5] * u_curr[5]) + (D_mat[6, 6] * u_curr[6]);
y_innov[6] := y_meas[6] - y_hat[6];
y_hat[7] := (C_mat[7, 1] * x_hat[1]) + (C_mat[7, 2] * x_hat[2]) + (C_mat[7, 3] * x_hat[3]) + (C_mat[7, 4] * x_hat[4]) + (C_mat[7, 5] * x_hat[5]) + (C_mat[7, 6] * x_hat[6]) + (C_mat[7, 7] * x_hat[7]) + (C_mat[7, 8] * x_hat[8]) + (D_mat[7, 1] * u_curr[1]) + (D_mat[7, 2] * u_curr[2]) + (D_mat[7, 3] * u_curr[3]) + (D_mat[7, 4] * u_curr[4]) + (D_mat[7, 5] * u_curr[5]) + (D_mat[7, 6] * u_curr[6]);
y_innov[7] := y_meas[7] - y_hat[7];
y_hat[8] := (C_mat[8, 1] * x_hat[1]) + (C_mat[8, 2] * x_hat[2]) + (C_mat[8, 3] * x_hat[3]) + (C_mat[8, 4] * x_hat[4]) + (C_mat[8, 5] * x_hat[5]) + (C_mat[8, 6] * x_hat[6]) + (C_mat[8, 7] * x_hat[7]) + (C_mat[8, 8] * x_hat[8]) + (D_mat[8, 1] * u_curr[1]) + (D_mat[8, 2] * u_curr[2]) + (D_mat[8, 3] * u_curr[3]) + (D_mat[8, 4] * u_curr[4]) + (D_mat[8, 5] * u_curr[5]) + (D_mat[8, 6] * u_curr[6]);
y_innov[8] := y_meas[8] - y_hat[8];

(* --- 2.5 Explicitly Unrolled State Propagation + Luenberger Correction --- *)
(* x_next = A_mat * x_hat + B_mat * u_curr + L_obs * y_innov *)
x_next[1] := (A_mat[1, 1] * x_hat[1]) + (A_mat[1, 2] * x_hat[2]) + (A_mat[1, 3] * x_hat[3]) + (A_mat[1, 4] * x_hat[4]) + (A_mat[1, 5] * x_hat[5]) + (A_mat[1, 6] * x_hat[6]) + (A_mat[1, 7] * x_hat[7]) + (A_mat[1, 8] * x_hat[8])
            + (B_mat[1, 1] * u_curr[1]) + (B_mat[1, 2] * u_curr[2]) + (B_mat[1, 3] * u_curr[3]) + (B_mat[1, 4] * u_curr[4]) + (B_mat[1, 5] * u_curr[5]) + (B_mat[1, 6] * u_curr[6])
            + (L_obs[1, 1] * y_innov[1]) + (L_obs[1, 2] * y_innov[2]) + (L_obs[1, 3] * y_innov[3]) + (L_obs[1, 4] * y_innov[4]) + (L_obs[1, 5] * y_innov[5]) + (L_obs[1, 6] * y_innov[6]) + (L_obs[1, 7] * y_innov[7]) + (L_obs[1, 8] * y_innov[8]);
x_next[2] := (A_mat[2, 1] * x_hat[1]) + (A_mat[2, 2] * x_hat[2]) + (A_mat[2, 3] * x_hat[3]) + (A_mat[2, 4] * x_hat[4]) + (A_mat[2, 5] * x_hat[5]) + (A_mat[2, 6] * x_hat[6]) + (A_mat[2, 7] * x_hat[7]) + (A_mat[2, 8] * x_hat[8])
            + (B_mat[2, 1] * u_curr[1]) + (B_mat[2, 2] * u_curr[2]) + (B_mat[2, 3] * u_curr[3]) + (B_mat[2, 4] * u_curr[4]) + (B_mat[2, 5] * u_curr[5]) + (B_mat[2, 6] * u_curr[6])
            + (L_obs[2, 1] * y_innov[1]) + (L_obs[2, 2] * y_innov[2]) + (L_obs[2, 3] * y_innov[3]) + (L_obs[2, 4] * y_innov[4]) + (L_obs[2, 5] * y_innov[5]) + (L_obs[2, 6] * y_innov[6]) + (L_obs[2, 7] * y_innov[7]) + (L_obs[2, 8] * y_innov[8]);
x_next[3] := (A_mat[3, 1] * x_hat[1]) + (A_mat[3, 2] * x_hat[2]) + (A_mat[3, 3] * x_hat[3]) + (A_mat[3, 4] * x_hat[4]) + (A_mat[3, 5] * x_hat[5]) + (A_mat[3, 6] * x_hat[6]) + (A_mat[3, 7] * x_hat[7]) + (A_mat[3, 8] * x_hat[8])
            + (B_mat[3, 1] * u_curr[1]) + (B_mat[3, 2] * u_curr[2]) + (B_mat[3, 3] * u_curr[3]) + (B_mat[3, 4] * u_curr[4]) + (B_mat[3, 5] * u_curr[5]) + (B_mat[3, 6] * u_curr[6])
            + (L_obs[3, 1] * y_innov[1]) + (L_obs[3, 2] * y_innov[2]) + (L_obs[3, 3] * y_innov[3]) + (L_obs[3, 4] * y_innov[4]) + (L_obs[3, 5] * y_innov[5]) + (L_obs[3, 6] * y_innov[6]) + (L_obs[3, 7] * y_innov[7]) + (L_obs[3, 8] * y_innov[8]);
x_next[4] := (A_mat[4, 1] * x_hat[1]) + (A_mat[4, 2] * x_hat[2]) + (A_mat[4, 3] * x_hat[3]) + (A_mat[4, 4] * x_hat[4]) + (A_mat[4, 5] * x_hat[5]) + (A_mat[4, 6] * x_hat[6]) + (A_mat[4, 7] * x_hat[7]) + (A_mat[4, 8] * x_hat[8])
            + (B_mat[4, 1] * u_curr[1]) + (B_mat[4, 2] * u_curr[2]) + (B_mat[4, 3] * u_curr[3]) + (B_mat[4, 4] * u_curr[4]) + (B_mat[4, 5] * u_curr[5]) + (B_mat[4, 6] * u_curr[6])
            + (L_obs[4, 1] * y_innov[1]) + (L_obs[4, 2] * y_innov[2]) + (L_obs[4, 3] * y_innov[3]) + (L_obs[4, 4] * y_innov[4]) + (L_obs[4, 5] * y_innov[5]) + (L_obs[4, 6] * y_innov[6]) + (L_obs[4, 7] * y_innov[7]) + (L_obs[4, 8] * y_innov[8]);
x_next[5] := (A_mat[5, 1] * x_hat[1]) + (A_mat[5, 2] * x_hat[2]) + (A_mat[5, 3] * x_hat[3]) + (A_mat[5, 4] * x_hat[4]) + (A_mat[5, 5] * x_hat[5]) + (A_mat[5, 6] * x_hat[6]) + (A_mat[5, 7] * x_hat[7]) + (A_mat[5, 8] * x_hat[8])
            + (B_mat[5, 1] * u_curr[1]) + (B_mat[5, 2] * u_curr[2]) + (B_mat[5, 3] * u_curr[3]) + (B_mat[5, 4] * u_curr[4]) + (B_mat[5, 5] * u_curr[5]) + (B_mat[5, 6] * u_curr[6])
            + (L_obs[5, 1] * y_innov[1]) + (L_obs[5, 2] * y_innov[2]) + (L_obs[5, 3] * y_innov[3]) + (L_obs[5, 4] * y_innov[4]) + (L_obs[5, 5] * y_innov[5]) + (L_obs[5, 6] * y_innov[6]) + (L_obs[5, 7] * y_innov[7]) + (L_obs[5, 8] * y_innov[8]);
x_next[6] := (A_mat[6, 1] * x_hat[1]) + (A_mat[6, 2] * x_hat[2]) + (A_mat[6, 3] * x_hat[3]) + (A_mat[6, 4] * x_hat[4]) + (A_mat[6, 5] * x_hat[5]) + (A_mat[6, 6] * x_hat[6]) + (A_mat[6, 7] * x_hat[7]) + (A_mat[6, 8] * x_hat[8])
            + (B_mat[6, 1] * u_curr[1]) + (B_mat[6, 2] * u_curr[2]) + (B_mat[6, 3] * u_curr[3]) + (B_mat[6, 4] * u_curr[4]) + (B_mat[6, 5] * u_curr[5]) + (B_mat[6, 6] * u_curr[6])
            + (L_obs[6, 1] * y_innov[1]) + (L_obs[6, 2] * y_innov[2]) + (L_obs[6, 3] * y_innov[3]) + (L_obs[6, 4] * y_innov[4]) + (L_obs[6, 5] * y_innov[5]) + (L_obs[6, 6] * y_innov[6]) + (L_obs[6, 7] * y_innov[7]) + (L_obs[6, 8] * y_innov[8]);
x_next[7] := (A_mat[7, 1] * x_hat[1]) + (A_mat[7, 2] * x_hat[2]) + (A_mat[7, 3] * x_hat[3]) + (A_mat[7, 4] * x_hat[4]) + (A_mat[7, 5] * x_hat[5]) + (A_mat[7, 6] * x_hat[6]) + (A_mat[7, 7] * x_hat[7]) + (A_mat[7, 8] * x_hat[8])
            + (B_mat[7, 1] * u_curr[1]) + (B_mat[7, 2] * u_curr[2]) + (B_mat[7, 3] * u_curr[3]) + (B_mat[7, 4] * u_curr[4]) + (B_mat[7, 5] * u_curr[5]) + (B_mat[7, 6] * u_curr[6])
            + (L_obs[7, 1] * y_innov[1]) + (L_obs[7, 2] * y_innov[2]) + (L_obs[7, 3] * y_innov[3]) + (L_obs[7, 4] * y_innov[4]) + (L_obs[7, 5] * y_innov[5]) + (L_obs[7, 6] * y_innov[6]) + (L_obs[7, 7] * y_innov[7]) + (L_obs[7, 8] * y_innov[8]);
x_next[8] := (A_mat[8, 1] * x_hat[1]) + (A_mat[8, 2] * x_hat[2]) + (A_mat[8, 3] * x_hat[3]) + (A_mat[8, 4] * x_hat[4]) + (A_mat[8, 5] * x_hat[5]) + (A_mat[8, 6] * x_hat[6]) + (A_mat[8, 7] * x_hat[7]) + (A_mat[8, 8] * x_hat[8])
            + (B_mat[8, 1] * u_curr[1]) + (B_mat[8, 2] * u_curr[2]) + (B_mat[8, 3] * u_curr[3]) + (B_mat[8, 4] * u_curr[4]) + (B_mat[8, 5] * u_curr[5]) + (B_mat[8, 6] * u_curr[6])
            + (L_obs[8, 1] * y_innov[1]) + (L_obs[8, 2] * y_innov[2]) + (L_obs[8, 3] * y_innov[3]) + (L_obs[8, 4] * y_innov[4]) + (L_obs[8, 5] * y_innov[5]) + (L_obs[8, 6] * y_innov[6]) + (L_obs[8, 7] * y_innov[7]) + (L_obs[8, 8] * y_innov[8]);

(* Commit Propagated States with Physical Bounds Clamping *)
x_hat[1] := x_next[1];
x_hat[2] := x_next[2];
x_hat[3] := x_next[3];
x_hat[4] := x_next[4];
x_hat[5] := x_next[5];
x_hat[6] := x_next[6];
x_hat[7] := x_next[7];
x_hat[8] := x_next[8];
IF x_hat[1] < 0.0 THEN x_hat[1] := 0.0; END_IF;
IF x_hat[2] < -150.0 THEN x_hat[2] := -150.0; ELSIF x_hat[2] > 250.0 THEN x_hat[2] := 250.0; END_IF;
IF x_hat[3] < 0.0 THEN x_hat[3] := 0.0; ELSIF x_hat[3] > 360.0 THEN x_hat[3] := 360.0; END_IF;
IF x_hat[4] < 20.0 THEN x_hat[4] := 20.0; ELSIF x_hat[4] > 650.0 THEN x_hat[4] := 650.0; END_IF;
IF x_hat[5] < 20.0 THEN x_hat[5] := 20.0; ELSIF x_hat[5] > 650.0 THEN x_hat[5] := 650.0; END_IF;

rVal_RamSpeedEst_mm_s := x_hat[2];
rVal_DeformZoneTemp_degC := x_hat[4];
rVal_ProfileSpeed_m_min := (rVal_RamSpeedEst_mm_s * rParam_ExtrusionRatio) * 0.060;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8, nx=8, nu=6) ISOTHERMAL RAM OPTIMIZER   *)
(* ============================================================================ *)

(* --- 3.1 Dynamic State Reference Vector x_ref[1..8] --- *)
x_ref[1] := rParam_ButtTarget_mm;
x_ref[2] := rSP_RamSpeedBase_mm_s;
x_ref[3] := rSP_MaxRamPressure_bar * 0.82;
x_ref[4] := rSP_ExitTemp_degC - 18.0;
x_ref[5] := rSP_ExitTemp_degC;
x_ref[6] := 0.5 * (rSP_ContainerZone1_degC + rSP_ContainerZone2_degC);
x_ref[7] := 0.5 * (rSP_ContainerZone3_degC + rSP_ContainerZone4_degC);
x_ref[8] := rVal_AdiabaticHeat_kW;

(* --- 3.2 Warm-Start Control Horizon Shift (k <- k+1) --- *)
IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    u_mpc_k0_u1 := u_mpc_k1_u1;
    u_mpc_k0_u2 := u_mpc_k1_u2;
    u_mpc_k0_u3 := u_mpc_k1_u3;
    u_mpc_k0_u4 := u_mpc_k1_u4;
    u_mpc_k0_u5 := u_mpc_k1_u5;
    u_mpc_k0_u6 := u_mpc_k1_u6;
    u_mpc_k1_u1 := u_mpc_k2_u1;
    u_mpc_k1_u2 := u_mpc_k2_u2;
    u_mpc_k1_u3 := u_mpc_k2_u3;
    u_mpc_k1_u4 := u_mpc_k2_u4;
    u_mpc_k1_u5 := u_mpc_k2_u5;
    u_mpc_k1_u6 := u_mpc_k2_u6;
    u_mpc_k2_u1 := u_mpc_k3_u1;
    u_mpc_k2_u2 := u_mpc_k3_u2;
    u_mpc_k2_u3 := u_mpc_k3_u3;
    u_mpc_k2_u4 := u_mpc_k3_u4;
    u_mpc_k2_u5 := u_mpc_k3_u5;
    u_mpc_k2_u6 := u_mpc_k3_u6;
    u_mpc_k3_u1 := u_mpc_k4_u1;
    u_mpc_k3_u2 := u_mpc_k4_u2;
    u_mpc_k3_u3 := u_mpc_k4_u3;
    u_mpc_k3_u4 := u_mpc_k4_u4;
    u_mpc_k3_u5 := u_mpc_k4_u5;
    u_mpc_k3_u6 := u_mpc_k4_u6;
    u_mpc_k4_u1 := u_mpc_k5_u1;
    u_mpc_k4_u2 := u_mpc_k5_u2;
    u_mpc_k4_u3 := u_mpc_k5_u3;
    u_mpc_k4_u4 := u_mpc_k5_u4;
    u_mpc_k4_u5 := u_mpc_k5_u5;
    u_mpc_k4_u6 := u_mpc_k5_u6;
    u_mpc_k5_u1 := u_mpc_k6_u1;
    u_mpc_k5_u2 := u_mpc_k6_u2;
    u_mpc_k5_u3 := u_mpc_k6_u3;
    u_mpc_k5_u4 := u_mpc_k6_u4;
    u_mpc_k5_u5 := u_mpc_k6_u5;
    u_mpc_k5_u6 := u_mpc_k6_u6;
    u_mpc_k6_u1 := u_mpc_k7_u1;
    u_mpc_k6_u2 := u_mpc_k7_u2;
    u_mpc_k6_u3 := u_mpc_k7_u3;
    u_mpc_k6_u4 := u_mpc_k7_u4;
    u_mpc_k6_u5 := u_mpc_k7_u5;
    u_mpc_k6_u6 := u_mpc_k7_u6;
    u_mpc_k7_u1 := u_mpc_k6_u1;
    u_mpc_k7_u2 := u_mpc_k6_u2;
    u_mpc_k7_u3 := u_mpc_k6_u3;
    u_mpc_k7_u4 := u_mpc_k6_u4;
    u_mpc_k7_u5 := u_mpc_k6_u5;
    u_mpc_k7_u6 := u_mpc_k6_u6;
ELSE
    (* Seed Horizon with Current Applied Steady-State Control Vector *)
    u_mpc_k0_u1 := u_curr[1];
    u_mpc_k0_u2 := u_curr[2];
    u_mpc_k0_u3 := u_curr[3];
    u_mpc_k0_u4 := u_curr[4];
    u_mpc_k0_u5 := u_curr[5];
    u_mpc_k0_u6 := u_curr[6];
    u_mpc_k1_u1 := u_curr[1];
    u_mpc_k1_u2 := u_curr[2];
    u_mpc_k1_u3 := u_curr[3];
    u_mpc_k1_u4 := u_curr[4];
    u_mpc_k1_u5 := u_curr[5];
    u_mpc_k1_u6 := u_curr[6];
    u_mpc_k2_u1 := u_curr[1];
    u_mpc_k2_u2 := u_curr[2];
    u_mpc_k2_u3 := u_curr[3];
    u_mpc_k2_u4 := u_curr[4];
    u_mpc_k2_u5 := u_curr[5];
    u_mpc_k2_u6 := u_curr[6];
    u_mpc_k3_u1 := u_curr[1];
    u_mpc_k3_u2 := u_curr[2];
    u_mpc_k3_u3 := u_curr[3];
    u_mpc_k3_u4 := u_curr[4];
    u_mpc_k3_u5 := u_curr[5];
    u_mpc_k3_u6 := u_curr[6];
    u_mpc_k4_u1 := u_curr[1];
    u_mpc_k4_u2 := u_curr[2];
    u_mpc_k4_u3 := u_curr[3];
    u_mpc_k4_u4 := u_curr[4];
    u_mpc_k4_u5 := u_curr[5];
    u_mpc_k4_u6 := u_curr[6];
    u_mpc_k5_u1 := u_curr[1];
    u_mpc_k5_u2 := u_curr[2];
    u_mpc_k5_u3 := u_curr[3];
    u_mpc_k5_u4 := u_curr[4];
    u_mpc_k5_u5 := u_curr[5];
    u_mpc_k5_u6 := u_curr[6];
    u_mpc_k6_u1 := u_curr[1];
    u_mpc_k6_u2 := u_curr[2];
    u_mpc_k6_u3 := u_curr[3];
    u_mpc_k6_u4 := u_curr[4];
    u_mpc_k6_u5 := u_curr[5];
    u_mpc_k6_u6 := u_curr[6];
    u_mpc_k7_u1 := u_curr[1];
    u_mpc_k7_u2 := u_curr[2];
    u_mpc_k7_u3 := u_curr[3];
    u_mpc_k7_u4 := u_curr[4];
    u_mpc_k7_u5 := u_curr[5];
    u_mpc_k7_u6 := u_curr[6];
END_IF;

IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    (* ------------------------------------------------------------------------ *)
    (* MPC PGD ITERATION 1 OF 3: FORWARD ROLLOUT, COST, ADJOINT & PROJECTION    *)
    (* ------------------------------------------------------------------------ *)
    (* Step 1.1: Unrolled Forward Prediction Rollout k = 1 .. 8 *)
    x_mpc_k1_x1 := (A_mat[1, 1] * x_hat[1]) + (A_mat[1, 2] * x_hat[2]) + (A_mat[1, 3] * x_hat[3]) + (A_mat[1, 4] * x_hat[4]) + (A_mat[1, 5] * x_hat[5]) + (A_mat[1, 6] * x_hat[6]) + (A_mat[1, 7] * x_hat[7]) + (A_mat[1, 8] * x_hat[8]) + (B_mat[1, 1] * u_mpc_k0_u1) + (B_mat[1, 2] * u_mpc_k0_u2) + (B_mat[1, 3] * u_mpc_k0_u3) + (B_mat[1, 4] * u_mpc_k0_u4) + (B_mat[1, 5] * u_mpc_k0_u5) + (B_mat[1, 6] * u_mpc_k0_u6);
    x_mpc_k1_x2 := (A_mat[2, 1] * x_hat[1]) + (A_mat[2, 2] * x_hat[2]) + (A_mat[2, 3] * x_hat[3]) + (A_mat[2, 4] * x_hat[4]) + (A_mat[2, 5] * x_hat[5]) + (A_mat[2, 6] * x_hat[6]) + (A_mat[2, 7] * x_hat[7]) + (A_mat[2, 8] * x_hat[8]) + (B_mat[2, 1] * u_mpc_k0_u1) + (B_mat[2, 2] * u_mpc_k0_u2) + (B_mat[2, 3] * u_mpc_k0_u3) + (B_mat[2, 4] * u_mpc_k0_u4) + (B_mat[2, 5] * u_mpc_k0_u5) + (B_mat[2, 6] * u_mpc_k0_u6);
    x_mpc_k1_x3 := (A_mat[3, 1] * x_hat[1]) + (A_mat[3, 2] * x_hat[2]) + (A_mat[3, 3] * x_hat[3]) + (A_mat[3, 4] * x_hat[4]) + (A_mat[3, 5] * x_hat[5]) + (A_mat[3, 6] * x_hat[6]) + (A_mat[3, 7] * x_hat[7]) + (A_mat[3, 8] * x_hat[8]) + (B_mat[3, 1] * u_mpc_k0_u1) + (B_mat[3, 2] * u_mpc_k0_u2) + (B_mat[3, 3] * u_mpc_k0_u3) + (B_mat[3, 4] * u_mpc_k0_u4) + (B_mat[3, 5] * u_mpc_k0_u5) + (B_mat[3, 6] * u_mpc_k0_u6);
    x_mpc_k1_x4 := (A_mat[4, 1] * x_hat[1]) + (A_mat[4, 2] * x_hat[2]) + (A_mat[4, 3] * x_hat[3]) + (A_mat[4, 4] * x_hat[4]) + (A_mat[4, 5] * x_hat[5]) + (A_mat[4, 6] * x_hat[6]) + (A_mat[4, 7] * x_hat[7]) + (A_mat[4, 8] * x_hat[8]) + (B_mat[4, 1] * u_mpc_k0_u1) + (B_mat[4, 2] * u_mpc_k0_u2) + (B_mat[4, 3] * u_mpc_k0_u3) + (B_mat[4, 4] * u_mpc_k0_u4) + (B_mat[4, 5] * u_mpc_k0_u5) + (B_mat[4, 6] * u_mpc_k0_u6);
    x_mpc_k1_x5 := (A_mat[5, 1] * x_hat[1]) + (A_mat[5, 2] * x_hat[2]) + (A_mat[5, 3] * x_hat[3]) + (A_mat[5, 4] * x_hat[4]) + (A_mat[5, 5] * x_hat[5]) + (A_mat[5, 6] * x_hat[6]) + (A_mat[5, 7] * x_hat[7]) + (A_mat[5, 8] * x_hat[8]) + (B_mat[5, 1] * u_mpc_k0_u1) + (B_mat[5, 2] * u_mpc_k0_u2) + (B_mat[5, 3] * u_mpc_k0_u3) + (B_mat[5, 4] * u_mpc_k0_u4) + (B_mat[5, 5] * u_mpc_k0_u5) + (B_mat[5, 6] * u_mpc_k0_u6);
    x_mpc_k1_x6 := (A_mat[6, 1] * x_hat[1]) + (A_mat[6, 2] * x_hat[2]) + (A_mat[6, 3] * x_hat[3]) + (A_mat[6, 4] * x_hat[4]) + (A_mat[6, 5] * x_hat[5]) + (A_mat[6, 6] * x_hat[6]) + (A_mat[6, 7] * x_hat[7]) + (A_mat[6, 8] * x_hat[8]) + (B_mat[6, 1] * u_mpc_k0_u1) + (B_mat[6, 2] * u_mpc_k0_u2) + (B_mat[6, 3] * u_mpc_k0_u3) + (B_mat[6, 4] * u_mpc_k0_u4) + (B_mat[6, 5] * u_mpc_k0_u5) + (B_mat[6, 6] * u_mpc_k0_u6);
    x_mpc_k1_x7 := (A_mat[7, 1] * x_hat[1]) + (A_mat[7, 2] * x_hat[2]) + (A_mat[7, 3] * x_hat[3]) + (A_mat[7, 4] * x_hat[4]) + (A_mat[7, 5] * x_hat[5]) + (A_mat[7, 6] * x_hat[6]) + (A_mat[7, 7] * x_hat[7]) + (A_mat[7, 8] * x_hat[8]) + (B_mat[7, 1] * u_mpc_k0_u1) + (B_mat[7, 2] * u_mpc_k0_u2) + (B_mat[7, 3] * u_mpc_k0_u3) + (B_mat[7, 4] * u_mpc_k0_u4) + (B_mat[7, 5] * u_mpc_k0_u5) + (B_mat[7, 6] * u_mpc_k0_u6);
    x_mpc_k1_x8 := (A_mat[8, 1] * x_hat[1]) + (A_mat[8, 2] * x_hat[2]) + (A_mat[8, 3] * x_hat[3]) + (A_mat[8, 4] * x_hat[4]) + (A_mat[8, 5] * x_hat[5]) + (A_mat[8, 6] * x_hat[6]) + (A_mat[8, 7] * x_hat[7]) + (A_mat[8, 8] * x_hat[8]) + (B_mat[8, 1] * u_mpc_k0_u1) + (B_mat[8, 2] * u_mpc_k0_u2) + (B_mat[8, 3] * u_mpc_k0_u3) + (B_mat[8, 4] * u_mpc_k0_u4) + (B_mat[8, 5] * u_mpc_k0_u5) + (B_mat[8, 6] * u_mpc_k0_u6);
    x_mpc_k2_x1 := (A_mat[1, 1] * x_mpc_k1_x1) + (A_mat[1, 2] * x_mpc_k1_x2) + (A_mat[1, 3] * x_mpc_k1_x3) + (A_mat[1, 4] * x_mpc_k1_x4) + (A_mat[1, 5] * x_mpc_k1_x5) + (A_mat[1, 6] * x_mpc_k1_x6) + (A_mat[1, 7] * x_mpc_k1_x7) + (A_mat[1, 8] * x_mpc_k1_x8) + (B_mat[1, 1] * u_mpc_k1_u1) + (B_mat[1, 2] * u_mpc_k1_u2) + (B_mat[1, 3] * u_mpc_k1_u3) + (B_mat[1, 4] * u_mpc_k1_u4) + (B_mat[1, 5] * u_mpc_k1_u5) + (B_mat[1, 6] * u_mpc_k1_u6);
    x_mpc_k2_x2 := (A_mat[2, 1] * x_mpc_k1_x1) + (A_mat[2, 2] * x_mpc_k1_x2) + (A_mat[2, 3] * x_mpc_k1_x3) + (A_mat[2, 4] * x_mpc_k1_x4) + (A_mat[2, 5] * x_mpc_k1_x5) + (A_mat[2, 6] * x_mpc_k1_x6) + (A_mat[2, 7] * x_mpc_k1_x7) + (A_mat[2, 8] * x_mpc_k1_x8) + (B_mat[2, 1] * u_mpc_k1_u1) + (B_mat[2, 2] * u_mpc_k1_u2) + (B_mat[2, 3] * u_mpc_k1_u3) + (B_mat[2, 4] * u_mpc_k1_u4) + (B_mat[2, 5] * u_mpc_k1_u5) + (B_mat[2, 6] * u_mpc_k1_u6);
    x_mpc_k2_x3 := (A_mat[3, 1] * x_mpc_k1_x1) + (A_mat[3, 2] * x_mpc_k1_x2) + (A_mat[3, 3] * x_mpc_k1_x3) + (A_mat[3, 4] * x_mpc_k1_x4) + (A_mat[3, 5] * x_mpc_k1_x5) + (A_mat[3, 6] * x_mpc_k1_x6) + (A_mat[3, 7] * x_mpc_k1_x7) + (A_mat[3, 8] * x_mpc_k1_x8) + (B_mat[3, 1] * u_mpc_k1_u1) + (B_mat[3, 2] * u_mpc_k1_u2) + (B_mat[3, 3] * u_mpc_k1_u3) + (B_mat[3, 4] * u_mpc_k1_u4) + (B_mat[3, 5] * u_mpc_k1_u5) + (B_mat[3, 6] * u_mpc_k1_u6);
    x_mpc_k2_x4 := (A_mat[4, 1] * x_mpc_k1_x1) + (A_mat[4, 2] * x_mpc_k1_x2) + (A_mat[4, 3] * x_mpc_k1_x3) + (A_mat[4, 4] * x_mpc_k1_x4) + (A_mat[4, 5] * x_mpc_k1_x5) + (A_mat[4, 6] * x_mpc_k1_x6) + (A_mat[4, 7] * x_mpc_k1_x7) + (A_mat[4, 8] * x_mpc_k1_x8) + (B_mat[4, 1] * u_mpc_k1_u1) + (B_mat[4, 2] * u_mpc_k1_u2) + (B_mat[4, 3] * u_mpc_k1_u3) + (B_mat[4, 4] * u_mpc_k1_u4) + (B_mat[4, 5] * u_mpc_k1_u5) + (B_mat[4, 6] * u_mpc_k1_u6);
    x_mpc_k2_x5 := (A_mat[5, 1] * x_mpc_k1_x1) + (A_mat[5, 2] * x_mpc_k1_x2) + (A_mat[5, 3] * x_mpc_k1_x3) + (A_mat[5, 4] * x_mpc_k1_x4) + (A_mat[5, 5] * x_mpc_k1_x5) + (A_mat[5, 6] * x_mpc_k1_x6) + (A_mat[5, 7] * x_mpc_k1_x7) + (A_mat[5, 8] * x_mpc_k1_x8) + (B_mat[5, 1] * u_mpc_k1_u1) + (B_mat[5, 2] * u_mpc_k1_u2) + (B_mat[5, 3] * u_mpc_k1_u3) + (B_mat[5, 4] * u_mpc_k1_u4) + (B_mat[5, 5] * u_mpc_k1_u5) + (B_mat[5, 6] * u_mpc_k1_u6);
    x_mpc_k2_x6 := (A_mat[6, 1] * x_mpc_k1_x1) + (A_mat[6, 2] * x_mpc_k1_x2) + (A_mat[6, 3] * x_mpc_k1_x3) + (A_mat[6, 4] * x_mpc_k1_x4) + (A_mat[6, 5] * x_mpc_k1_x5) + (A_mat[6, 6] * x_mpc_k1_x6) + (A_mat[6, 7] * x_mpc_k1_x7) + (A_mat[6, 8] * x_mpc_k1_x8) + (B_mat[6, 1] * u_mpc_k1_u1) + (B_mat[6, 2] * u_mpc_k1_u2) + (B_mat[6, 3] * u_mpc_k1_u3) + (B_mat[6, 4] * u_mpc_k1_u4) + (B_mat[6, 5] * u_mpc_k1_u5) + (B_mat[6, 6] * u_mpc_k1_u6);
    x_mpc_k2_x7 := (A_mat[7, 1] * x_mpc_k1_x1) + (A_mat[7, 2] * x_mpc_k1_x2) + (A_mat[7, 3] * x_mpc_k1_x3) + (A_mat[7, 4] * x_mpc_k1_x4) + (A_mat[7, 5] * x_mpc_k1_x5) + (A_mat[7, 6] * x_mpc_k1_x6) + (A_mat[7, 7] * x_mpc_k1_x7) + (A_mat[7, 8] * x_mpc_k1_x8) + (B_mat[7, 1] * u_mpc_k1_u1) + (B_mat[7, 2] * u_mpc_k1_u2) + (B_mat[7, 3] * u_mpc_k1_u3) + (B_mat[7, 4] * u_mpc_k1_u4) + (B_mat[7, 5] * u_mpc_k1_u5) + (B_mat[7, 6] * u_mpc_k1_u6);
    x_mpc_k2_x8 := (A_mat[8, 1] * x_mpc_k1_x1) + (A_mat[8, 2] * x_mpc_k1_x2) + (A_mat[8, 3] * x_mpc_k1_x3) + (A_mat[8, 4] * x_mpc_k1_x4) + (A_mat[8, 5] * x_mpc_k1_x5) + (A_mat[8, 6] * x_mpc_k1_x6) + (A_mat[8, 7] * x_mpc_k1_x7) + (A_mat[8, 8] * x_mpc_k1_x8) + (B_mat[8, 1] * u_mpc_k1_u1) + (B_mat[8, 2] * u_mpc_k1_u2) + (B_mat[8, 3] * u_mpc_k1_u3) + (B_mat[8, 4] * u_mpc_k1_u4) + (B_mat[8, 5] * u_mpc_k1_u5) + (B_mat[8, 6] * u_mpc_k1_u6);
    x_mpc_k3_x1 := (A_mat[1, 1] * x_mpc_k2_x1) + (A_mat[1, 2] * x_mpc_k2_x2) + (A_mat[1, 3] * x_mpc_k2_x3) + (A_mat[1, 4] * x_mpc_k2_x4) + (A_mat[1, 5] * x_mpc_k2_x5) + (A_mat[1, 6] * x_mpc_k2_x6) + (A_mat[1, 7] * x_mpc_k2_x7) + (A_mat[1, 8] * x_mpc_k2_x8) + (B_mat[1, 1] * u_mpc_k2_u1) + (B_mat[1, 2] * u_mpc_k2_u2) + (B_mat[1, 3] * u_mpc_k2_u3) + (B_mat[1, 4] * u_mpc_k2_u4) + (B_mat[1, 5] * u_mpc_k2_u5) + (B_mat[1, 6] * u_mpc_k2_u6);
    x_mpc_k3_x2 := (A_mat[2, 1] * x_mpc_k2_x1) + (A_mat[2, 2] * x_mpc_k2_x2) + (A_mat[2, 3] * x_mpc_k2_x3) + (A_mat[2, 4] * x_mpc_k2_x4) + (A_mat[2, 5] * x_mpc_k2_x5) + (A_mat[2, 6] * x_mpc_k2_x6) + (A_mat[2, 7] * x_mpc_k2_x7) + (A_mat[2, 8] * x_mpc_k2_x8) + (B_mat[2, 1] * u_mpc_k2_u1) + (B_mat[2, 2] * u_mpc_k2_u2) + (B_mat[2, 3] * u_mpc_k2_u3) + (B_mat[2, 4] * u_mpc_k2_u4) + (B_mat[2, 5] * u_mpc_k2_u5) + (B_mat[2, 6] * u_mpc_k2_u6);
    x_mpc_k3_x3 := (A_mat[3, 1] * x_mpc_k2_x1) + (A_mat[3, 2] * x_mpc_k2_x2) + (A_mat[3, 3] * x_mpc_k2_x3) + (A_mat[3, 4] * x_mpc_k2_x4) + (A_mat[3, 5] * x_mpc_k2_x5) + (A_mat[3, 6] * x_mpc_k2_x6) + (A_mat[3, 7] * x_mpc_k2_x7) + (A_mat[3, 8] * x_mpc_k2_x8) + (B_mat[3, 1] * u_mpc_k2_u1) + (B_mat[3, 2] * u_mpc_k2_u2) + (B_mat[3, 3] * u_mpc_k2_u3) + (B_mat[3, 4] * u_mpc_k2_u4) + (B_mat[3, 5] * u_mpc_k2_u5) + (B_mat[3, 6] * u_mpc_k2_u6);
    x_mpc_k3_x4 := (A_mat[4, 1] * x_mpc_k2_x1) + (A_mat[4, 2] * x_mpc_k2_x2) + (A_mat[4, 3] * x_mpc_k2_x3) + (A_mat[4, 4] * x_mpc_k2_x4) + (A_mat[4, 5] * x_mpc_k2_x5) + (A_mat[4, 6] * x_mpc_k2_x6) + (A_mat[4, 7] * x_mpc_k2_x7) + (A_mat[4, 8] * x_mpc_k2_x8) + (B_mat[4, 1] * u_mpc_k2_u1) + (B_mat[4, 2] * u_mpc_k2_u2) + (B_mat[4, 3] * u_mpc_k2_u3) + (B_mat[4, 4] * u_mpc_k2_u4) + (B_mat[4, 5] * u_mpc_k2_u5) + (B_mat[4, 6] * u_mpc_k2_u6);
    x_mpc_k3_x5 := (A_mat[5, 1] * x_mpc_k2_x1) + (A_mat[5, 2] * x_mpc_k2_x2) + (A_mat[5, 3] * x_mpc_k2_x3) + (A_mat[5, 4] * x_mpc_k2_x4) + (A_mat[5, 5] * x_mpc_k2_x5) + (A_mat[5, 6] * x_mpc_k2_x6) + (A_mat[5, 7] * x_mpc_k2_x7) + (A_mat[5, 8] * x_mpc_k2_x8) + (B_mat[5, 1] * u_mpc_k2_u1) + (B_mat[5, 2] * u_mpc_k2_u2) + (B_mat[5, 3] * u_mpc_k2_u3) + (B_mat[5, 4] * u_mpc_k2_u4) + (B_mat[5, 5] * u_mpc_k2_u5) + (B_mat[5, 6] * u_mpc_k2_u6);
    x_mpc_k3_x6 := (A_mat[6, 1] * x_mpc_k2_x1) + (A_mat[6, 2] * x_mpc_k2_x2) + (A_mat[6, 3] * x_mpc_k2_x3) + (A_mat[6, 4] * x_mpc_k2_x4) + (A_mat[6, 5] * x_mpc_k2_x5) + (A_mat[6, 6] * x_mpc_k2_x6) + (A_mat[6, 7] * x_mpc_k2_x7) + (A_mat[6, 8] * x_mpc_k2_x8) + (B_mat[6, 1] * u_mpc_k2_u1) + (B_mat[6, 2] * u_mpc_k2_u2) + (B_mat[6, 3] * u_mpc_k2_u3) + (B_mat[6, 4] * u_mpc_k2_u4) + (B_mat[6, 5] * u_mpc_k2_u5) + (B_mat[6, 6] * u_mpc_k2_u6);
    x_mpc_k3_x7 := (A_mat[7, 1] * x_mpc_k2_x1) + (A_mat[7, 2] * x_mpc_k2_x2) + (A_mat[7, 3] * x_mpc_k2_x3) + (A_mat[7, 4] * x_mpc_k2_x4) + (A_mat[7, 5] * x_mpc_k2_x5) + (A_mat[7, 6] * x_mpc_k2_x6) + (A_mat[7, 7] * x_mpc_k2_x7) + (A_mat[7, 8] * x_mpc_k2_x8) + (B_mat[7, 1] * u_mpc_k2_u1) + (B_mat[7, 2] * u_mpc_k2_u2) + (B_mat[7, 3] * u_mpc_k2_u3) + (B_mat[7, 4] * u_mpc_k2_u4) + (B_mat[7, 5] * u_mpc_k2_u5) + (B_mat[7, 6] * u_mpc_k2_u6);
    x_mpc_k3_x8 := (A_mat[8, 1] * x_mpc_k2_x1) + (A_mat[8, 2] * x_mpc_k2_x2) + (A_mat[8, 3] * x_mpc_k2_x3) + (A_mat[8, 4] * x_mpc_k2_x4) + (A_mat[8, 5] * x_mpc_k2_x5) + (A_mat[8, 6] * x_mpc_k2_x6) + (A_mat[8, 7] * x_mpc_k2_x7) + (A_mat[8, 8] * x_mpc_k2_x8) + (B_mat[8, 1] * u_mpc_k2_u1) + (B_mat[8, 2] * u_mpc_k2_u2) + (B_mat[8, 3] * u_mpc_k2_u3) + (B_mat[8, 4] * u_mpc_k2_u4) + (B_mat[8, 5] * u_mpc_k2_u5) + (B_mat[8, 6] * u_mpc_k2_u6);
    x_mpc_k4_x1 := (A_mat[1, 1] * x_mpc_k3_x1) + (A_mat[1, 2] * x_mpc_k3_x2) + (A_mat[1, 3] * x_mpc_k3_x3) + (A_mat[1, 4] * x_mpc_k3_x4) + (A_mat[1, 5] * x_mpc_k3_x5) + (A_mat[1, 6] * x_mpc_k3_x6) + (A_mat[1, 7] * x_mpc_k3_x7) + (A_mat[1, 8] * x_mpc_k3_x8) + (B_mat[1, 1] * u_mpc_k3_u1) + (B_mat[1, 2] * u_mpc_k3_u2) + (B_mat[1, 3] * u_mpc_k3_u3) + (B_mat[1, 4] * u_mpc_k3_u4) + (B_mat[1, 5] * u_mpc_k3_u5) + (B_mat[1, 6] * u_mpc_k3_u6);
    x_mpc_k4_x2 := (A_mat[2, 1] * x_mpc_k3_x1) + (A_mat[2, 2] * x_mpc_k3_x2) + (A_mat[2, 3] * x_mpc_k3_x3) + (A_mat[2, 4] * x_mpc_k3_x4) + (A_mat[2, 5] * x_mpc_k3_x5) + (A_mat[2, 6] * x_mpc_k3_x6) + (A_mat[2, 7] * x_mpc_k3_x7) + (A_mat[2, 8] * x_mpc_k3_x8) + (B_mat[2, 1] * u_mpc_k3_u1) + (B_mat[2, 2] * u_mpc_k3_u2) + (B_mat[2, 3] * u_mpc_k3_u3) + (B_mat[2, 4] * u_mpc_k3_u4) + (B_mat[2, 5] * u_mpc_k3_u5) + (B_mat[2, 6] * u_mpc_k3_u6);
    x_mpc_k4_x3 := (A_mat[3, 1] * x_mpc_k3_x1) + (A_mat[3, 2] * x_mpc_k3_x2) + (A_mat[3, 3] * x_mpc_k3_x3) + (A_mat[3, 4] * x_mpc_k3_x4) + (A_mat[3, 5] * x_mpc_k3_x5) + (A_mat[3, 6] * x_mpc_k3_x6) + (A_mat[3, 7] * x_mpc_k3_x7) + (A_mat[3, 8] * x_mpc_k3_x8) + (B_mat[3, 1] * u_mpc_k3_u1) + (B_mat[3, 2] * u_mpc_k3_u2) + (B_mat[3, 3] * u_mpc_k3_u3) + (B_mat[3, 4] * u_mpc_k3_u4) + (B_mat[3, 5] * u_mpc_k3_u5) + (B_mat[3, 6] * u_mpc_k3_u6);
    x_mpc_k4_x4 := (A_mat[4, 1] * x_mpc_k3_x1) + (A_mat[4, 2] * x_mpc_k3_x2) + (A_mat[4, 3] * x_mpc_k3_x3) + (A_mat[4, 4] * x_mpc_k3_x4) + (A_mat[4, 5] * x_mpc_k3_x5) + (A_mat[4, 6] * x_mpc_k3_x6) + (A_mat[4, 7] * x_mpc_k3_x7) + (A_mat[4, 8] * x_mpc_k3_x8) + (B_mat[4, 1] * u_mpc_k3_u1) + (B_mat[4, 2] * u_mpc_k3_u2) + (B_mat[4, 3] * u_mpc_k3_u3) + (B_mat[4, 4] * u_mpc_k3_u4) + (B_mat[4, 5] * u_mpc_k3_u5) + (B_mat[4, 6] * u_mpc_k3_u6);
    x_mpc_k4_x5 := (A_mat[5, 1] * x_mpc_k3_x1) + (A_mat[5, 2] * x_mpc_k3_x2) + (A_mat[5, 3] * x_mpc_k3_x3) + (A_mat[5, 4] * x_mpc_k3_x4) + (A_mat[5, 5] * x_mpc_k3_x5) + (A_mat[5, 6] * x_mpc_k3_x6) + (A_mat[5, 7] * x_mpc_k3_x7) + (A_mat[5, 8] * x_mpc_k3_x8) + (B_mat[5, 1] * u_mpc_k3_u1) + (B_mat[5, 2] * u_mpc_k3_u2) + (B_mat[5, 3] * u_mpc_k3_u3) + (B_mat[5, 4] * u_mpc_k3_u4) + (B_mat[5, 5] * u_mpc_k3_u5) + (B_mat[5, 6] * u_mpc_k3_u6);
    x_mpc_k4_x6 := (A_mat[6, 1] * x_mpc_k3_x1) + (A_mat[6, 2] * x_mpc_k3_x2) + (A_mat[6, 3] * x_mpc_k3_x3) + (A_mat[6, 4] * x_mpc_k3_x4) + (A_mat[6, 5] * x_mpc_k3_x5) + (A_mat[6, 6] * x_mpc_k3_x6) + (A_mat[6, 7] * x_mpc_k3_x7) + (A_mat[6, 8] * x_mpc_k3_x8) + (B_mat[6, 1] * u_mpc_k3_u1) + (B_mat[6, 2] * u_mpc_k3_u2) + (B_mat[6, 3] * u_mpc_k3_u3) + (B_mat[6, 4] * u_mpc_k3_u4) + (B_mat[6, 5] * u_mpc_k3_u5) + (B_mat[6, 6] * u_mpc_k3_u6);
    x_mpc_k4_x7 := (A_mat[7, 1] * x_mpc_k3_x1) + (A_mat[7, 2] * x_mpc_k3_x2) + (A_mat[7, 3] * x_mpc_k3_x3) + (A_mat[7, 4] * x_mpc_k3_x4) + (A_mat[7, 5] * x_mpc_k3_x5) + (A_mat[7, 6] * x_mpc_k3_x6) + (A_mat[7, 7] * x_mpc_k3_x7) + (A_mat[7, 8] * x_mpc_k3_x8) + (B_mat[7, 1] * u_mpc_k3_u1) + (B_mat[7, 2] * u_mpc_k3_u2) + (B_mat[7, 3] * u_mpc_k3_u3) + (B_mat[7, 4] * u_mpc_k3_u4) + (B_mat[7, 5] * u_mpc_k3_u5) + (B_mat[7, 6] * u_mpc_k3_u6);
    x_mpc_k4_x8 := (A_mat[8, 1] * x_mpc_k3_x1) + (A_mat[8, 2] * x_mpc_k3_x2) + (A_mat[8, 3] * x_mpc_k3_x3) + (A_mat[8, 4] * x_mpc_k3_x4) + (A_mat[8, 5] * x_mpc_k3_x5) + (A_mat[8, 6] * x_mpc_k3_x6) + (A_mat[8, 7] * x_mpc_k3_x7) + (A_mat[8, 8] * x_mpc_k3_x8) + (B_mat[8, 1] * u_mpc_k3_u1) + (B_mat[8, 2] * u_mpc_k3_u2) + (B_mat[8, 3] * u_mpc_k3_u3) + (B_mat[8, 4] * u_mpc_k3_u4) + (B_mat[8, 5] * u_mpc_k3_u5) + (B_mat[8, 6] * u_mpc_k3_u6);
    x_mpc_k5_x1 := (A_mat[1, 1] * x_mpc_k4_x1) + (A_mat[1, 2] * x_mpc_k4_x2) + (A_mat[1, 3] * x_mpc_k4_x3) + (A_mat[1, 4] * x_mpc_k4_x4) + (A_mat[1, 5] * x_mpc_k4_x5) + (A_mat[1, 6] * x_mpc_k4_x6) + (A_mat[1, 7] * x_mpc_k4_x7) + (A_mat[1, 8] * x_mpc_k4_x8) + (B_mat[1, 1] * u_mpc_k4_u1) + (B_mat[1, 2] * u_mpc_k4_u2) + (B_mat[1, 3] * u_mpc_k4_u3) + (B_mat[1, 4] * u_mpc_k4_u4) + (B_mat[1, 5] * u_mpc_k4_u5) + (B_mat[1, 6] * u_mpc_k4_u6);
    x_mpc_k5_x2 := (A_mat[2, 1] * x_mpc_k4_x1) + (A_mat[2, 2] * x_mpc_k4_x2) + (A_mat[2, 3] * x_mpc_k4_x3) + (A_mat[2, 4] * x_mpc_k4_x4) + (A_mat[2, 5] * x_mpc_k4_x5) + (A_mat[2, 6] * x_mpc_k4_x6) + (A_mat[2, 7] * x_mpc_k4_x7) + (A_mat[2, 8] * x_mpc_k4_x8) + (B_mat[2, 1] * u_mpc_k4_u1) + (B_mat[2, 2] * u_mpc_k4_u2) + (B_mat[2, 3] * u_mpc_k4_u3) + (B_mat[2, 4] * u_mpc_k4_u4) + (B_mat[2, 5] * u_mpc_k4_u5) + (B_mat[2, 6] * u_mpc_k4_u6);
    x_mpc_k5_x3 := (A_mat[3, 1] * x_mpc_k4_x1) + (A_mat[3, 2] * x_mpc_k4_x2) + (A_mat[3, 3] * x_mpc_k4_x3) + (A_mat[3, 4] * x_mpc_k4_x4) + (A_mat[3, 5] * x_mpc_k4_x5) + (A_mat[3, 6] * x_mpc_k4_x6) + (A_mat[3, 7] * x_mpc_k4_x7) + (A_mat[3, 8] * x_mpc_k4_x8) + (B_mat[3, 1] * u_mpc_k4_u1) + (B_mat[3, 2] * u_mpc_k4_u2) + (B_mat[3, 3] * u_mpc_k4_u3) + (B_mat[3, 4] * u_mpc_k4_u4) + (B_mat[3, 5] * u_mpc_k4_u5) + (B_mat[3, 6] * u_mpc_k4_u6);
    x_mpc_k5_x4 := (A_mat[4, 1] * x_mpc_k4_x1) + (A_mat[4, 2] * x_mpc_k4_x2) + (A_mat[4, 3] * x_mpc_k4_x3) + (A_mat[4, 4] * x_mpc_k4_x4) + (A_mat[4, 5] * x_mpc_k4_x5) + (A_mat[4, 6] * x_mpc_k4_x6) + (A_mat[4, 7] * x_mpc_k4_x7) + (A_mat[4, 8] * x_mpc_k4_x8) + (B_mat[4, 1] * u_mpc_k4_u1) + (B_mat[4, 2] * u_mpc_k4_u2) + (B_mat[4, 3] * u_mpc_k4_u3) + (B_mat[4, 4] * u_mpc_k4_u4) + (B_mat[4, 5] * u_mpc_k4_u5) + (B_mat[4, 6] * u_mpc_k4_u6);
    x_mpc_k5_x5 := (A_mat[5, 1] * x_mpc_k4_x1) + (A_mat[5, 2] * x_mpc_k4_x2) + (A_mat[5, 3] * x_mpc_k4_x3) + (A_mat[5, 4] * x_mpc_k4_x4) + (A_mat[5, 5] * x_mpc_k4_x5) + (A_mat[5, 6] * x_mpc_k4_x6) + (A_mat[5, 7] * x_mpc_k4_x7) + (A_mat[5, 8] * x_mpc_k4_x8) + (B_mat[5, 1] * u_mpc_k4_u1) + (B_mat[5, 2] * u_mpc_k4_u2) + (B_mat[5, 3] * u_mpc_k4_u3) + (B_mat[5, 4] * u_mpc_k4_u4) + (B_mat[5, 5] * u_mpc_k4_u5) + (B_mat[5, 6] * u_mpc_k4_u6);
    x_mpc_k5_x6 := (A_mat[6, 1] * x_mpc_k4_x1) + (A_mat[6, 2] * x_mpc_k4_x2) + (A_mat[6, 3] * x_mpc_k4_x3) + (A_mat[6, 4] * x_mpc_k4_x4) + (A_mat[6, 5] * x_mpc_k4_x5) + (A_mat[6, 6] * x_mpc_k4_x6) + (A_mat[6, 7] * x_mpc_k4_x7) + (A_mat[6, 8] * x_mpc_k4_x8) + (B_mat[6, 1] * u_mpc_k4_u1) + (B_mat[6, 2] * u_mpc_k4_u2) + (B_mat[6, 3] * u_mpc_k4_u3) + (B_mat[6, 4] * u_mpc_k4_u4) + (B_mat[6, 5] * u_mpc_k4_u5) + (B_mat[6, 6] * u_mpc_k4_u6);
    x_mpc_k5_x7 := (A_mat[7, 1] * x_mpc_k4_x1) + (A_mat[7, 2] * x_mpc_k4_x2) + (A_mat[7, 3] * x_mpc_k4_x3) + (A_mat[7, 4] * x_mpc_k4_x4) + (A_mat[7, 5] * x_mpc_k4_x5) + (A_mat[7, 6] * x_mpc_k4_x6) + (A_mat[7, 7] * x_mpc_k4_x7) + (A_mat[7, 8] * x_mpc_k4_x8) + (B_mat[7, 1] * u_mpc_k4_u1) + (B_mat[7, 2] * u_mpc_k4_u2) + (B_mat[7, 3] * u_mpc_k4_u3) + (B_mat[7, 4] * u_mpc_k4_u4) + (B_mat[7, 5] * u_mpc_k4_u5) + (B_mat[7, 6] * u_mpc_k4_u6);
    x_mpc_k5_x8 := (A_mat[8, 1] * x_mpc_k4_x1) + (A_mat[8, 2] * x_mpc_k4_x2) + (A_mat[8, 3] * x_mpc_k4_x3) + (A_mat[8, 4] * x_mpc_k4_x4) + (A_mat[8, 5] * x_mpc_k4_x5) + (A_mat[8, 6] * x_mpc_k4_x6) + (A_mat[8, 7] * x_mpc_k4_x7) + (A_mat[8, 8] * x_mpc_k4_x8) + (B_mat[8, 1] * u_mpc_k4_u1) + (B_mat[8, 2] * u_mpc_k4_u2) + (B_mat[8, 3] * u_mpc_k4_u3) + (B_mat[8, 4] * u_mpc_k4_u4) + (B_mat[8, 5] * u_mpc_k4_u5) + (B_mat[8, 6] * u_mpc_k4_u6);
    x_mpc_k6_x1 := (A_mat[1, 1] * x_mpc_k5_x1) + (A_mat[1, 2] * x_mpc_k5_x2) + (A_mat[1, 3] * x_mpc_k5_x3) + (A_mat[1, 4] * x_mpc_k5_x4) + (A_mat[1, 5] * x_mpc_k5_x5) + (A_mat[1, 6] * x_mpc_k5_x6) + (A_mat[1, 7] * x_mpc_k5_x7) + (A_mat[1, 8] * x_mpc_k5_x8) + (B_mat[1, 1] * u_mpc_k5_u1) + (B_mat[1, 2] * u_mpc_k5_u2) + (B_mat[1, 3] * u_mpc_k5_u3) + (B_mat[1, 4] * u_mpc_k5_u4) + (B_mat[1, 5] * u_mpc_k5_u5) + (B_mat[1, 6] * u_mpc_k5_u6);
    x_mpc_k6_x2 := (A_mat[2, 1] * x_mpc_k5_x1) + (A_mat[2, 2] * x_mpc_k5_x2) + (A_mat[2, 3] * x_mpc_k5_x3) + (A_mat[2, 4] * x_mpc_k5_x4) + (A_mat[2, 5] * x_mpc_k5_x5) + (A_mat[2, 6] * x_mpc_k5_x6) + (A_mat[2, 7] * x_mpc_k5_x7) + (A_mat[2, 8] * x_mpc_k5_x8) + (B_mat[2, 1] * u_mpc_k5_u1) + (B_mat[2, 2] * u_mpc_k5_u2) + (B_mat[2, 3] * u_mpc_k5_u3) + (B_mat[2, 4] * u_mpc_k5_u4) + (B_mat[2, 5] * u_mpc_k5_u5) + (B_mat[2, 6] * u_mpc_k5_u6);
    x_mpc_k6_x3 := (A_mat[3, 1] * x_mpc_k5_x1) + (A_mat[3, 2] * x_mpc_k5_x2) + (A_mat[3, 3] * x_mpc_k5_x3) + (A_mat[3, 4] * x_mpc_k5_x4) + (A_mat[3, 5] * x_mpc_k5_x5) + (A_mat[3, 6] * x_mpc_k5_x6) + (A_mat[3, 7] * x_mpc_k5_x7) + (A_mat[3, 8] * x_mpc_k5_x8) + (B_mat[3, 1] * u_mpc_k5_u1) + (B_mat[3, 2] * u_mpc_k5_u2) + (B_mat[3, 3] * u_mpc_k5_u3) + (B_mat[3, 4] * u_mpc_k5_u4) + (B_mat[3, 5] * u_mpc_k5_u5) + (B_mat[3, 6] * u_mpc_k5_u6);
    x_mpc_k6_x4 := (A_mat[4, 1] * x_mpc_k5_x1) + (A_mat[4, 2] * x_mpc_k5_x2) + (A_mat[4, 3] * x_mpc_k5_x3) + (A_mat[4, 4] * x_mpc_k5_x4) + (A_mat[4, 5] * x_mpc_k5_x5) + (A_mat[4, 6] * x_mpc_k5_x6) + (A_mat[4, 7] * x_mpc_k5_x7) + (A_mat[4, 8] * x_mpc_k5_x8) + (B_mat[4, 1] * u_mpc_k5_u1) + (B_mat[4, 2] * u_mpc_k5_u2) + (B_mat[4, 3] * u_mpc_k5_u3) + (B_mat[4, 4] * u_mpc_k5_u4) + (B_mat[4, 5] * u_mpc_k5_u5) + (B_mat[4, 6] * u_mpc_k5_u6);
    x_mpc_k6_x5 := (A_mat[5, 1] * x_mpc_k5_x1) + (A_mat[5, 2] * x_mpc_k5_x2) + (A_mat[5, 3] * x_mpc_k5_x3) + (A_mat[5, 4] * x_mpc_k5_x4) + (A_mat[5, 5] * x_mpc_k5_x5) + (A_mat[5, 6] * x_mpc_k5_x6) + (A_mat[5, 7] * x_mpc_k5_x7) + (A_mat[5, 8] * x_mpc_k5_x8) + (B_mat[5, 1] * u_mpc_k5_u1) + (B_mat[5, 2] * u_mpc_k5_u2) + (B_mat[5, 3] * u_mpc_k5_u3) + (B_mat[5, 4] * u_mpc_k5_u4) + (B_mat[5, 5] * u_mpc_k5_u5) + (B_mat[5, 6] * u_mpc_k5_u6);
    x_mpc_k6_x6 := (A_mat[6, 1] * x_mpc_k5_x1) + (A_mat[6, 2] * x_mpc_k5_x2) + (A_mat[6, 3] * x_mpc_k5_x3) + (A_mat[6, 4] * x_mpc_k5_x4) + (A_mat[6, 5] * x_mpc_k5_x5) + (A_mat[6, 6] * x_mpc_k5_x6) + (A_mat[6, 7] * x_mpc_k5_x7) + (A_mat[6, 8] * x_mpc_k5_x8) + (B_mat[6, 1] * u_mpc_k5_u1) + (B_mat[6, 2] * u_mpc_k5_u2) + (B_mat[6, 3] * u_mpc_k5_u3) + (B_mat[6, 4] * u_mpc_k5_u4) + (B_mat[6, 5] * u_mpc_k5_u5) + (B_mat[6, 6] * u_mpc_k5_u6);
    x_mpc_k6_x7 := (A_mat[7, 1] * x_mpc_k5_x1) + (A_mat[7, 2] * x_mpc_k5_x2) + (A_mat[7, 3] * x_mpc_k5_x3) + (A_mat[7, 4] * x_mpc_k5_x4) + (A_mat[7, 5] * x_mpc_k5_x5) + (A_mat[7, 6] * x_mpc_k5_x6) + (A_mat[7, 7] * x_mpc_k5_x7) + (A_mat[7, 8] * x_mpc_k5_x8) + (B_mat[7, 1] * u_mpc_k5_u1) + (B_mat[7, 2] * u_mpc_k5_u2) + (B_mat[7, 3] * u_mpc_k5_u3) + (B_mat[7, 4] * u_mpc_k5_u4) + (B_mat[7, 5] * u_mpc_k5_u5) + (B_mat[7, 6] * u_mpc_k5_u6);
    x_mpc_k6_x8 := (A_mat[8, 1] * x_mpc_k5_x1) + (A_mat[8, 2] * x_mpc_k5_x2) + (A_mat[8, 3] * x_mpc_k5_x3) + (A_mat[8, 4] * x_mpc_k5_x4) + (A_mat[8, 5] * x_mpc_k5_x5) + (A_mat[8, 6] * x_mpc_k5_x6) + (A_mat[8, 7] * x_mpc_k5_x7) + (A_mat[8, 8] * x_mpc_k5_x8) + (B_mat[8, 1] * u_mpc_k5_u1) + (B_mat[8, 2] * u_mpc_k5_u2) + (B_mat[8, 3] * u_mpc_k5_u3) + (B_mat[8, 4] * u_mpc_k5_u4) + (B_mat[8, 5] * u_mpc_k5_u5) + (B_mat[8, 6] * u_mpc_k5_u6);
    x_mpc_k7_x1 := (A_mat[1, 1] * x_mpc_k6_x1) + (A_mat[1, 2] * x_mpc_k6_x2) + (A_mat[1, 3] * x_mpc_k6_x3) + (A_mat[1, 4] * x_mpc_k6_x4) + (A_mat[1, 5] * x_mpc_k6_x5) + (A_mat[1, 6] * x_mpc_k6_x6) + (A_mat[1, 7] * x_mpc_k6_x7) + (A_mat[1, 8] * x_mpc_k6_x8) + (B_mat[1, 1] * u_mpc_k6_u1) + (B_mat[1, 2] * u_mpc_k6_u2) + (B_mat[1, 3] * u_mpc_k6_u3) + (B_mat[1, 4] * u_mpc_k6_u4) + (B_mat[1, 5] * u_mpc_k6_u5) + (B_mat[1, 6] * u_mpc_k6_u6);
    x_mpc_k7_x2 := (A_mat[2, 1] * x_mpc_k6_x1) + (A_mat[2, 2] * x_mpc_k6_x2) + (A_mat[2, 3] * x_mpc_k6_x3) + (A_mat[2, 4] * x_mpc_k6_x4) + (A_mat[2, 5] * x_mpc_k6_x5) + (A_mat[2, 6] * x_mpc_k6_x6) + (A_mat[2, 7] * x_mpc_k6_x7) + (A_mat[2, 8] * x_mpc_k6_x8) + (B_mat[2, 1] * u_mpc_k6_u1) + (B_mat[2, 2] * u_mpc_k6_u2) + (B_mat[2, 3] * u_mpc_k6_u3) + (B_mat[2, 4] * u_mpc_k6_u4) + (B_mat[2, 5] * u_mpc_k6_u5) + (B_mat[2, 6] * u_mpc_k6_u6);
    x_mpc_k7_x3 := (A_mat[3, 1] * x_mpc_k6_x1) + (A_mat[3, 2] * x_mpc_k6_x2) + (A_mat[3, 3] * x_mpc_k6_x3) + (A_mat[3, 4] * x_mpc_k6_x4) + (A_mat[3, 5] * x_mpc_k6_x5) + (A_mat[3, 6] * x_mpc_k6_x6) + (A_mat[3, 7] * x_mpc_k6_x7) + (A_mat[3, 8] * x_mpc_k6_x8) + (B_mat[3, 1] * u_mpc_k6_u1) + (B_mat[3, 2] * u_mpc_k6_u2) + (B_mat[3, 3] * u_mpc_k6_u3) + (B_mat[3, 4] * u_mpc_k6_u4) + (B_mat[3, 5] * u_mpc_k6_u5) + (B_mat[3, 6] * u_mpc_k6_u6);
    x_mpc_k7_x4 := (A_mat[4, 1] * x_mpc_k6_x1) + (A_mat[4, 2] * x_mpc_k6_x2) + (A_mat[4, 3] * x_mpc_k6_x3) + (A_mat[4, 4] * x_mpc_k6_x4) + (A_mat[4, 5] * x_mpc_k6_x5) + (A_mat[4, 6] * x_mpc_k6_x6) + (A_mat[4, 7] * x_mpc_k6_x7) + (A_mat[4, 8] * x_mpc_k6_x8) + (B_mat[4, 1] * u_mpc_k6_u1) + (B_mat[4, 2] * u_mpc_k6_u2) + (B_mat[4, 3] * u_mpc_k6_u3) + (B_mat[4, 4] * u_mpc_k6_u4) + (B_mat[4, 5] * u_mpc_k6_u5) + (B_mat[4, 6] * u_mpc_k6_u6);
    x_mpc_k7_x5 := (A_mat[5, 1] * x_mpc_k6_x1) + (A_mat[5, 2] * x_mpc_k6_x2) + (A_mat[5, 3] * x_mpc_k6_x3) + (A_mat[5, 4] * x_mpc_k6_x4) + (A_mat[5, 5] * x_mpc_k6_x5) + (A_mat[5, 6] * x_mpc_k6_x6) + (A_mat[5, 7] * x_mpc_k6_x7) + (A_mat[5, 8] * x_mpc_k6_x8) + (B_mat[5, 1] * u_mpc_k6_u1) + (B_mat[5, 2] * u_mpc_k6_u2) + (B_mat[5, 3] * u_mpc_k6_u3) + (B_mat[5, 4] * u_mpc_k6_u4) + (B_mat[5, 5] * u_mpc_k6_u5) + (B_mat[5, 6] * u_mpc_k6_u6);
    x_mpc_k7_x6 := (A_mat[6, 1] * x_mpc_k6_x1) + (A_mat[6, 2] * x_mpc_k6_x2) + (A_mat[6, 3] * x_mpc_k6_x3) + (A_mat[6, 4] * x_mpc_k6_x4) + (A_mat[6, 5] * x_mpc_k6_x5) + (A_mat[6, 6] * x_mpc_k6_x6) + (A_mat[6, 7] * x_mpc_k6_x7) + (A_mat[6, 8] * x_mpc_k6_x8) + (B_mat[6, 1] * u_mpc_k6_u1) + (B_mat[6, 2] * u_mpc_k6_u2) + (B_mat[6, 3] * u_mpc_k6_u3) + (B_mat[6, 4] * u_mpc_k6_u4) + (B_mat[6, 5] * u_mpc_k6_u5) + (B_mat[6, 6] * u_mpc_k6_u6);
    x_mpc_k7_x7 := (A_mat[7, 1] * x_mpc_k6_x1) + (A_mat[7, 2] * x_mpc_k6_x2) + (A_mat[7, 3] * x_mpc_k6_x3) + (A_mat[7, 4] * x_mpc_k6_x4) + (A_mat[7, 5] * x_mpc_k6_x5) + (A_mat[7, 6] * x_mpc_k6_x6) + (A_mat[7, 7] * x_mpc_k6_x7) + (A_mat[7, 8] * x_mpc_k6_x8) + (B_mat[7, 1] * u_mpc_k6_u1) + (B_mat[7, 2] * u_mpc_k6_u2) + (B_mat[7, 3] * u_mpc_k6_u3) + (B_mat[7, 4] * u_mpc_k6_u4) + (B_mat[7, 5] * u_mpc_k6_u5) + (B_mat[7, 6] * u_mpc_k6_u6);
    x_mpc_k7_x8 := (A_mat[8, 1] * x_mpc_k6_x1) + (A_mat[8, 2] * x_mpc_k6_x2) + (A_mat[8, 3] * x_mpc_k6_x3) + (A_mat[8, 4] * x_mpc_k6_x4) + (A_mat[8, 5] * x_mpc_k6_x5) + (A_mat[8, 6] * x_mpc_k6_x6) + (A_mat[8, 7] * x_mpc_k6_x7) + (A_mat[8, 8] * x_mpc_k6_x8) + (B_mat[8, 1] * u_mpc_k6_u1) + (B_mat[8, 2] * u_mpc_k6_u2) + (B_mat[8, 3] * u_mpc_k6_u3) + (B_mat[8, 4] * u_mpc_k6_u4) + (B_mat[8, 5] * u_mpc_k6_u5) + (B_mat[8, 6] * u_mpc_k6_u6);
    x_mpc_k8_x1 := (A_mat[1, 1] * x_mpc_k7_x1) + (A_mat[1, 2] * x_mpc_k7_x2) + (A_mat[1, 3] * x_mpc_k7_x3) + (A_mat[1, 4] * x_mpc_k7_x4) + (A_mat[1, 5] * x_mpc_k7_x5) + (A_mat[1, 6] * x_mpc_k7_x6) + (A_mat[1, 7] * x_mpc_k7_x7) + (A_mat[1, 8] * x_mpc_k7_x8) + (B_mat[1, 1] * u_mpc_k7_u1) + (B_mat[1, 2] * u_mpc_k7_u2) + (B_mat[1, 3] * u_mpc_k7_u3) + (B_mat[1, 4] * u_mpc_k7_u4) + (B_mat[1, 5] * u_mpc_k7_u5) + (B_mat[1, 6] * u_mpc_k7_u6);
    x_mpc_k8_x2 := (A_mat[2, 1] * x_mpc_k7_x1) + (A_mat[2, 2] * x_mpc_k7_x2) + (A_mat[2, 3] * x_mpc_k7_x3) + (A_mat[2, 4] * x_mpc_k7_x4) + (A_mat[2, 5] * x_mpc_k7_x5) + (A_mat[2, 6] * x_mpc_k7_x6) + (A_mat[2, 7] * x_mpc_k7_x7) + (A_mat[2, 8] * x_mpc_k7_x8) + (B_mat[2, 1] * u_mpc_k7_u1) + (B_mat[2, 2] * u_mpc_k7_u2) + (B_mat[2, 3] * u_mpc_k7_u3) + (B_mat[2, 4] * u_mpc_k7_u4) + (B_mat[2, 5] * u_mpc_k7_u5) + (B_mat[2, 6] * u_mpc_k7_u6);
    x_mpc_k8_x3 := (A_mat[3, 1] * x_mpc_k7_x1) + (A_mat[3, 2] * x_mpc_k7_x2) + (A_mat[3, 3] * x_mpc_k7_x3) + (A_mat[3, 4] * x_mpc_k7_x4) + (A_mat[3, 5] * x_mpc_k7_x5) + (A_mat[3, 6] * x_mpc_k7_x6) + (A_mat[3, 7] * x_mpc_k7_x7) + (A_mat[3, 8] * x_mpc_k7_x8) + (B_mat[3, 1] * u_mpc_k7_u1) + (B_mat[3, 2] * u_mpc_k7_u2) + (B_mat[3, 3] * u_mpc_k7_u3) + (B_mat[3, 4] * u_mpc_k7_u4) + (B_mat[3, 5] * u_mpc_k7_u5) + (B_mat[3, 6] * u_mpc_k7_u6);
    x_mpc_k8_x4 := (A_mat[4, 1] * x_mpc_k7_x1) + (A_mat[4, 2] * x_mpc_k7_x2) + (A_mat[4, 3] * x_mpc_k7_x3) + (A_mat[4, 4] * x_mpc_k7_x4) + (A_mat[4, 5] * x_mpc_k7_x5) + (A_mat[4, 6] * x_mpc_k7_x6) + (A_mat[4, 7] * x_mpc_k7_x7) + (A_mat[4, 8] * x_mpc_k7_x8) + (B_mat[4, 1] * u_mpc_k7_u1) + (B_mat[4, 2] * u_mpc_k7_u2) + (B_mat[4, 3] * u_mpc_k7_u3) + (B_mat[4, 4] * u_mpc_k7_u4) + (B_mat[4, 5] * u_mpc_k7_u5) + (B_mat[4, 6] * u_mpc_k7_u6);
    x_mpc_k8_x5 := (A_mat[5, 1] * x_mpc_k7_x1) + (A_mat[5, 2] * x_mpc_k7_x2) + (A_mat[5, 3] * x_mpc_k7_x3) + (A_mat[5, 4] * x_mpc_k7_x4) + (A_mat[5, 5] * x_mpc_k7_x5) + (A_mat[5, 6] * x_mpc_k7_x6) + (A_mat[5, 7] * x_mpc_k7_x7) + (A_mat[5, 8] * x_mpc_k7_x8) + (B_mat[5, 1] * u_mpc_k7_u1) + (B_mat[5, 2] * u_mpc_k7_u2) + (B_mat[5, 3] * u_mpc_k7_u3) + (B_mat[5, 4] * u_mpc_k7_u4) + (B_mat[5, 5] * u_mpc_k7_u5) + (B_mat[5, 6] * u_mpc_k7_u6);
    x_mpc_k8_x6 := (A_mat[6, 1] * x_mpc_k7_x1) + (A_mat[6, 2] * x_mpc_k7_x2) + (A_mat[6, 3] * x_mpc_k7_x3) + (A_mat[6, 4] * x_mpc_k7_x4) + (A_mat[6, 5] * x_mpc_k7_x5) + (A_mat[6, 6] * x_mpc_k7_x6) + (A_mat[6, 7] * x_mpc_k7_x7) + (A_mat[6, 8] * x_mpc_k7_x8) + (B_mat[6, 1] * u_mpc_k7_u1) + (B_mat[6, 2] * u_mpc_k7_u2) + (B_mat[6, 3] * u_mpc_k7_u3) + (B_mat[6, 4] * u_mpc_k7_u4) + (B_mat[6, 5] * u_mpc_k7_u5) + (B_mat[6, 6] * u_mpc_k7_u6);
    x_mpc_k8_x7 := (A_mat[7, 1] * x_mpc_k7_x1) + (A_mat[7, 2] * x_mpc_k7_x2) + (A_mat[7, 3] * x_mpc_k7_x3) + (A_mat[7, 4] * x_mpc_k7_x4) + (A_mat[7, 5] * x_mpc_k7_x5) + (A_mat[7, 6] * x_mpc_k7_x6) + (A_mat[7, 7] * x_mpc_k7_x7) + (A_mat[7, 8] * x_mpc_k7_x8) + (B_mat[7, 1] * u_mpc_k7_u1) + (B_mat[7, 2] * u_mpc_k7_u2) + (B_mat[7, 3] * u_mpc_k7_u3) + (B_mat[7, 4] * u_mpc_k7_u4) + (B_mat[7, 5] * u_mpc_k7_u5) + (B_mat[7, 6] * u_mpc_k7_u6);
    x_mpc_k8_x8 := (A_mat[8, 1] * x_mpc_k7_x1) + (A_mat[8, 2] * x_mpc_k7_x2) + (A_mat[8, 3] * x_mpc_k7_x3) + (A_mat[8, 4] * x_mpc_k7_x4) + (A_mat[8, 5] * x_mpc_k7_x5) + (A_mat[8, 6] * x_mpc_k7_x6) + (A_mat[8, 7] * x_mpc_k7_x7) + (A_mat[8, 8] * x_mpc_k7_x8) + (B_mat[8, 1] * u_mpc_k7_u1) + (B_mat[8, 2] * u_mpc_k7_u2) + (B_mat[8, 3] * u_mpc_k7_u3) + (B_mat[8, 4] * u_mpc_k7_u4) + (B_mat[8, 5] * u_mpc_k7_u5) + (B_mat[8, 6] * u_mpc_k7_u6);

    (* Step 1.2: Reverse-Time Adjoint (Costate) Backpropagation k = 8 down to 1 *)
    lam_k8_x1 := 2.0 * P_mpc[1] * (x_mpc_k8_x1 - x_ref[1]);
    lam_k8_x2 := 2.0 * P_mpc[2] * (x_mpc_k8_x2 - x_ref[2]);
    lam_k8_x3 := 2.0 * P_mpc[3] * (x_mpc_k8_x3 - x_ref[3]);
    lam_k8_x4 := 2.0 * P_mpc[4] * (x_mpc_k8_x4 - x_ref[4]);
    lam_k8_x5 := 2.0 * P_mpc[5] * (x_mpc_k8_x5 - x_ref[5]);
    lam_k8_x6 := 2.0 * P_mpc[6] * (x_mpc_k8_x6 - x_ref[6]);
    lam_k8_x7 := 2.0 * P_mpc[7] * (x_mpc_k8_x7 - x_ref[7]);
    lam_k8_x8 := 2.0 * P_mpc[8] * (x_mpc_k8_x8 - x_ref[8]);
    lam_k7_x1 := 2.0 * Q_mpc[1] * (x_mpc_k7_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k8_x1) + (A_mat[2, 1] * lam_k8_x2) + (A_mat[3, 1] * lam_k8_x3) + (A_mat[4, 1] * lam_k8_x4) + (A_mat[5, 1] * lam_k8_x5) + (A_mat[6, 1] * lam_k8_x6) + (A_mat[7, 1] * lam_k8_x7) + (A_mat[8, 1] * lam_k8_x8);
    lam_k7_x2 := 2.0 * Q_mpc[2] * (x_mpc_k7_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k8_x1) + (A_mat[2, 2] * lam_k8_x2) + (A_mat[3, 2] * lam_k8_x3) + (A_mat[4, 2] * lam_k8_x4) + (A_mat[5, 2] * lam_k8_x5) + (A_mat[6, 2] * lam_k8_x6) + (A_mat[7, 2] * lam_k8_x7) + (A_mat[8, 2] * lam_k8_x8);
    lam_k7_x3 := 2.0 * Q_mpc[3] * (x_mpc_k7_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k8_x1) + (A_mat[2, 3] * lam_k8_x2) + (A_mat[3, 3] * lam_k8_x3) + (A_mat[4, 3] * lam_k8_x4) + (A_mat[5, 3] * lam_k8_x5) + (A_mat[6, 3] * lam_k8_x6) + (A_mat[7, 3] * lam_k8_x7) + (A_mat[8, 3] * lam_k8_x8);
    lam_k7_x4 := 2.0 * Q_mpc[4] * (x_mpc_k7_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k8_x1) + (A_mat[2, 4] * lam_k8_x2) + (A_mat[3, 4] * lam_k8_x3) + (A_mat[4, 4] * lam_k8_x4) + (A_mat[5, 4] * lam_k8_x5) + (A_mat[6, 4] * lam_k8_x6) + (A_mat[7, 4] * lam_k8_x7) + (A_mat[8, 4] * lam_k8_x8);
    lam_k7_x5 := 2.0 * Q_mpc[5] * (x_mpc_k7_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k8_x1) + (A_mat[2, 5] * lam_k8_x2) + (A_mat[3, 5] * lam_k8_x3) + (A_mat[4, 5] * lam_k8_x4) + (A_mat[5, 5] * lam_k8_x5) + (A_mat[6, 5] * lam_k8_x6) + (A_mat[7, 5] * lam_k8_x7) + (A_mat[8, 5] * lam_k8_x8);
    lam_k7_x6 := 2.0 * Q_mpc[6] * (x_mpc_k7_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k8_x1) + (A_mat[2, 6] * lam_k8_x2) + (A_mat[3, 6] * lam_k8_x3) + (A_mat[4, 6] * lam_k8_x4) + (A_mat[5, 6] * lam_k8_x5) + (A_mat[6, 6] * lam_k8_x6) + (A_mat[7, 6] * lam_k8_x7) + (A_mat[8, 6] * lam_k8_x8);
    lam_k7_x7 := 2.0 * Q_mpc[7] * (x_mpc_k7_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k8_x1) + (A_mat[2, 7] * lam_k8_x2) + (A_mat[3, 7] * lam_k8_x3) + (A_mat[4, 7] * lam_k8_x4) + (A_mat[5, 7] * lam_k8_x5) + (A_mat[6, 7] * lam_k8_x6) + (A_mat[7, 7] * lam_k8_x7) + (A_mat[8, 7] * lam_k8_x8);
    lam_k7_x8 := 2.0 * Q_mpc[8] * (x_mpc_k7_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k8_x1) + (A_mat[2, 8] * lam_k8_x2) + (A_mat[3, 8] * lam_k8_x3) + (A_mat[4, 8] * lam_k8_x4) + (A_mat[5, 8] * lam_k8_x5) + (A_mat[6, 8] * lam_k8_x6) + (A_mat[7, 8] * lam_k8_x7) + (A_mat[8, 8] * lam_k8_x8);
    lam_k6_x1 := 2.0 * Q_mpc[1] * (x_mpc_k6_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k7_x1) + (A_mat[2, 1] * lam_k7_x2) + (A_mat[3, 1] * lam_k7_x3) + (A_mat[4, 1] * lam_k7_x4) + (A_mat[5, 1] * lam_k7_x5) + (A_mat[6, 1] * lam_k7_x6) + (A_mat[7, 1] * lam_k7_x7) + (A_mat[8, 1] * lam_k7_x8);
    lam_k6_x2 := 2.0 * Q_mpc[2] * (x_mpc_k6_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k7_x1) + (A_mat[2, 2] * lam_k7_x2) + (A_mat[3, 2] * lam_k7_x3) + (A_mat[4, 2] * lam_k7_x4) + (A_mat[5, 2] * lam_k7_x5) + (A_mat[6, 2] * lam_k7_x6) + (A_mat[7, 2] * lam_k7_x7) + (A_mat[8, 2] * lam_k7_x8);
    lam_k6_x3 := 2.0 * Q_mpc[3] * (x_mpc_k6_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k7_x1) + (A_mat[2, 3] * lam_k7_x2) + (A_mat[3, 3] * lam_k7_x3) + (A_mat[4, 3] * lam_k7_x4) + (A_mat[5, 3] * lam_k7_x5) + (A_mat[6, 3] * lam_k7_x6) + (A_mat[7, 3] * lam_k7_x7) + (A_mat[8, 3] * lam_k7_x8);
    lam_k6_x4 := 2.0 * Q_mpc[4] * (x_mpc_k6_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k7_x1) + (A_mat[2, 4] * lam_k7_x2) + (A_mat[3, 4] * lam_k7_x3) + (A_mat[4, 4] * lam_k7_x4) + (A_mat[5, 4] * lam_k7_x5) + (A_mat[6, 4] * lam_k7_x6) + (A_mat[7, 4] * lam_k7_x7) + (A_mat[8, 4] * lam_k7_x8);
    lam_k6_x5 := 2.0 * Q_mpc[5] * (x_mpc_k6_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k7_x1) + (A_mat[2, 5] * lam_k7_x2) + (A_mat[3, 5] * lam_k7_x3) + (A_mat[4, 5] * lam_k7_x4) + (A_mat[5, 5] * lam_k7_x5) + (A_mat[6, 5] * lam_k7_x6) + (A_mat[7, 5] * lam_k7_x7) + (A_mat[8, 5] * lam_k7_x8);
    lam_k6_x6 := 2.0 * Q_mpc[6] * (x_mpc_k6_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k7_x1) + (A_mat[2, 6] * lam_k7_x2) + (A_mat[3, 6] * lam_k7_x3) + (A_mat[4, 6] * lam_k7_x4) + (A_mat[5, 6] * lam_k7_x5) + (A_mat[6, 6] * lam_k7_x6) + (A_mat[7, 6] * lam_k7_x7) + (A_mat[8, 6] * lam_k7_x8);
    lam_k6_x7 := 2.0 * Q_mpc[7] * (x_mpc_k6_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k7_x1) + (A_mat[2, 7] * lam_k7_x2) + (A_mat[3, 7] * lam_k7_x3) + (A_mat[4, 7] * lam_k7_x4) + (A_mat[5, 7] * lam_k7_x5) + (A_mat[6, 7] * lam_k7_x6) + (A_mat[7, 7] * lam_k7_x7) + (A_mat[8, 7] * lam_k7_x8);
    lam_k6_x8 := 2.0 * Q_mpc[8] * (x_mpc_k6_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k7_x1) + (A_mat[2, 8] * lam_k7_x2) + (A_mat[3, 8] * lam_k7_x3) + (A_mat[4, 8] * lam_k7_x4) + (A_mat[5, 8] * lam_k7_x5) + (A_mat[6, 8] * lam_k7_x6) + (A_mat[7, 8] * lam_k7_x7) + (A_mat[8, 8] * lam_k7_x8);
    lam_k5_x1 := 2.0 * Q_mpc[1] * (x_mpc_k5_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k6_x1) + (A_mat[2, 1] * lam_k6_x2) + (A_mat[3, 1] * lam_k6_x3) + (A_mat[4, 1] * lam_k6_x4) + (A_mat[5, 1] * lam_k6_x5) + (A_mat[6, 1] * lam_k6_x6) + (A_mat[7, 1] * lam_k6_x7) + (A_mat[8, 1] * lam_k6_x8);
    lam_k5_x2 := 2.0 * Q_mpc[2] * (x_mpc_k5_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k6_x1) + (A_mat[2, 2] * lam_k6_x2) + (A_mat[3, 2] * lam_k6_x3) + (A_mat[4, 2] * lam_k6_x4) + (A_mat[5, 2] * lam_k6_x5) + (A_mat[6, 2] * lam_k6_x6) + (A_mat[7, 2] * lam_k6_x7) + (A_mat[8, 2] * lam_k6_x8);
    lam_k5_x3 := 2.0 * Q_mpc[3] * (x_mpc_k5_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k6_x1) + (A_mat[2, 3] * lam_k6_x2) + (A_mat[3, 3] * lam_k6_x3) + (A_mat[4, 3] * lam_k6_x4) + (A_mat[5, 3] * lam_k6_x5) + (A_mat[6, 3] * lam_k6_x6) + (A_mat[7, 3] * lam_k6_x7) + (A_mat[8, 3] * lam_k6_x8);
    lam_k5_x4 := 2.0 * Q_mpc[4] * (x_mpc_k5_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k6_x1) + (A_mat[2, 4] * lam_k6_x2) + (A_mat[3, 4] * lam_k6_x3) + (A_mat[4, 4] * lam_k6_x4) + (A_mat[5, 4] * lam_k6_x5) + (A_mat[6, 4] * lam_k6_x6) + (A_mat[7, 4] * lam_k6_x7) + (A_mat[8, 4] * lam_k6_x8);
    lam_k5_x5 := 2.0 * Q_mpc[5] * (x_mpc_k5_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k6_x1) + (A_mat[2, 5] * lam_k6_x2) + (A_mat[3, 5] * lam_k6_x3) + (A_mat[4, 5] * lam_k6_x4) + (A_mat[5, 5] * lam_k6_x5) + (A_mat[6, 5] * lam_k6_x6) + (A_mat[7, 5] * lam_k6_x7) + (A_mat[8, 5] * lam_k6_x8);
    lam_k5_x6 := 2.0 * Q_mpc[6] * (x_mpc_k5_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k6_x1) + (A_mat[2, 6] * lam_k6_x2) + (A_mat[3, 6] * lam_k6_x3) + (A_mat[4, 6] * lam_k6_x4) + (A_mat[5, 6] * lam_k6_x5) + (A_mat[6, 6] * lam_k6_x6) + (A_mat[7, 6] * lam_k6_x7) + (A_mat[8, 6] * lam_k6_x8);
    lam_k5_x7 := 2.0 * Q_mpc[7] * (x_mpc_k5_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k6_x1) + (A_mat[2, 7] * lam_k6_x2) + (A_mat[3, 7] * lam_k6_x3) + (A_mat[4, 7] * lam_k6_x4) + (A_mat[5, 7] * lam_k6_x5) + (A_mat[6, 7] * lam_k6_x6) + (A_mat[7, 7] * lam_k6_x7) + (A_mat[8, 7] * lam_k6_x8);
    lam_k5_x8 := 2.0 * Q_mpc[8] * (x_mpc_k5_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k6_x1) + (A_mat[2, 8] * lam_k6_x2) + (A_mat[3, 8] * lam_k6_x3) + (A_mat[4, 8] * lam_k6_x4) + (A_mat[5, 8] * lam_k6_x5) + (A_mat[6, 8] * lam_k6_x6) + (A_mat[7, 8] * lam_k6_x7) + (A_mat[8, 8] * lam_k6_x8);
    lam_k4_x1 := 2.0 * Q_mpc[1] * (x_mpc_k4_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k5_x1) + (A_mat[2, 1] * lam_k5_x2) + (A_mat[3, 1] * lam_k5_x3) + (A_mat[4, 1] * lam_k5_x4) + (A_mat[5, 1] * lam_k5_x5) + (A_mat[6, 1] * lam_k5_x6) + (A_mat[7, 1] * lam_k5_x7) + (A_mat[8, 1] * lam_k5_x8);
    lam_k4_x2 := 2.0 * Q_mpc[2] * (x_mpc_k4_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k5_x1) + (A_mat[2, 2] * lam_k5_x2) + (A_mat[3, 2] * lam_k5_x3) + (A_mat[4, 2] * lam_k5_x4) + (A_mat[5, 2] * lam_k5_x5) + (A_mat[6, 2] * lam_k5_x6) + (A_mat[7, 2] * lam_k5_x7) + (A_mat[8, 2] * lam_k5_x8);
    lam_k4_x3 := 2.0 * Q_mpc[3] * (x_mpc_k4_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k5_x1) + (A_mat[2, 3] * lam_k5_x2) + (A_mat[3, 3] * lam_k5_x3) + (A_mat[4, 3] * lam_k5_x4) + (A_mat[5, 3] * lam_k5_x5) + (A_mat[6, 3] * lam_k5_x6) + (A_mat[7, 3] * lam_k5_x7) + (A_mat[8, 3] * lam_k5_x8);
    lam_k4_x4 := 2.0 * Q_mpc[4] * (x_mpc_k4_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k5_x1) + (A_mat[2, 4] * lam_k5_x2) + (A_mat[3, 4] * lam_k5_x3) + (A_mat[4, 4] * lam_k5_x4) + (A_mat[5, 4] * lam_k5_x5) + (A_mat[6, 4] * lam_k5_x6) + (A_mat[7, 4] * lam_k5_x7) + (A_mat[8, 4] * lam_k5_x8);
    lam_k4_x5 := 2.0 * Q_mpc[5] * (x_mpc_k4_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k5_x1) + (A_mat[2, 5] * lam_k5_x2) + (A_mat[3, 5] * lam_k5_x3) + (A_mat[4, 5] * lam_k5_x4) + (A_mat[5, 5] * lam_k5_x5) + (A_mat[6, 5] * lam_k5_x6) + (A_mat[7, 5] * lam_k5_x7) + (A_mat[8, 5] * lam_k5_x8);
    lam_k4_x6 := 2.0 * Q_mpc[6] * (x_mpc_k4_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k5_x1) + (A_mat[2, 6] * lam_k5_x2) + (A_mat[3, 6] * lam_k5_x3) + (A_mat[4, 6] * lam_k5_x4) + (A_mat[5, 6] * lam_k5_x5) + (A_mat[6, 6] * lam_k5_x6) + (A_mat[7, 6] * lam_k5_x7) + (A_mat[8, 6] * lam_k5_x8);
    lam_k4_x7 := 2.0 * Q_mpc[7] * (x_mpc_k4_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k5_x1) + (A_mat[2, 7] * lam_k5_x2) + (A_mat[3, 7] * lam_k5_x3) + (A_mat[4, 7] * lam_k5_x4) + (A_mat[5, 7] * lam_k5_x5) + (A_mat[6, 7] * lam_k5_x6) + (A_mat[7, 7] * lam_k5_x7) + (A_mat[8, 7] * lam_k5_x8);
    lam_k4_x8 := 2.0 * Q_mpc[8] * (x_mpc_k4_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k5_x1) + (A_mat[2, 8] * lam_k5_x2) + (A_mat[3, 8] * lam_k5_x3) + (A_mat[4, 8] * lam_k5_x4) + (A_mat[5, 8] * lam_k5_x5) + (A_mat[6, 8] * lam_k5_x6) + (A_mat[7, 8] * lam_k5_x7) + (A_mat[8, 8] * lam_k5_x8);
    lam_k3_x1 := 2.0 * Q_mpc[1] * (x_mpc_k3_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k4_x1) + (A_mat[2, 1] * lam_k4_x2) + (A_mat[3, 1] * lam_k4_x3) + (A_mat[4, 1] * lam_k4_x4) + (A_mat[5, 1] * lam_k4_x5) + (A_mat[6, 1] * lam_k4_x6) + (A_mat[7, 1] * lam_k4_x7) + (A_mat[8, 1] * lam_k4_x8);
    lam_k3_x2 := 2.0 * Q_mpc[2] * (x_mpc_k3_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k4_x1) + (A_mat[2, 2] * lam_k4_x2) + (A_mat[3, 2] * lam_k4_x3) + (A_mat[4, 2] * lam_k4_x4) + (A_mat[5, 2] * lam_k4_x5) + (A_mat[6, 2] * lam_k4_x6) + (A_mat[7, 2] * lam_k4_x7) + (A_mat[8, 2] * lam_k4_x8);
    lam_k3_x3 := 2.0 * Q_mpc[3] * (x_mpc_k3_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k4_x1) + (A_mat[2, 3] * lam_k4_x2) + (A_mat[3, 3] * lam_k4_x3) + (A_mat[4, 3] * lam_k4_x4) + (A_mat[5, 3] * lam_k4_x5) + (A_mat[6, 3] * lam_k4_x6) + (A_mat[7, 3] * lam_k4_x7) + (A_mat[8, 3] * lam_k4_x8);
    lam_k3_x4 := 2.0 * Q_mpc[4] * (x_mpc_k3_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k4_x1) + (A_mat[2, 4] * lam_k4_x2) + (A_mat[3, 4] * lam_k4_x3) + (A_mat[4, 4] * lam_k4_x4) + (A_mat[5, 4] * lam_k4_x5) + (A_mat[6, 4] * lam_k4_x6) + (A_mat[7, 4] * lam_k4_x7) + (A_mat[8, 4] * lam_k4_x8);
    lam_k3_x5 := 2.0 * Q_mpc[5] * (x_mpc_k3_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k4_x1) + (A_mat[2, 5] * lam_k4_x2) + (A_mat[3, 5] * lam_k4_x3) + (A_mat[4, 5] * lam_k4_x4) + (A_mat[5, 5] * lam_k4_x5) + (A_mat[6, 5] * lam_k4_x6) + (A_mat[7, 5] * lam_k4_x7) + (A_mat[8, 5] * lam_k4_x8);
    lam_k3_x6 := 2.0 * Q_mpc[6] * (x_mpc_k3_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k4_x1) + (A_mat[2, 6] * lam_k4_x2) + (A_mat[3, 6] * lam_k4_x3) + (A_mat[4, 6] * lam_k4_x4) + (A_mat[5, 6] * lam_k4_x5) + (A_mat[6, 6] * lam_k4_x6) + (A_mat[7, 6] * lam_k4_x7) + (A_mat[8, 6] * lam_k4_x8);
    lam_k3_x7 := 2.0 * Q_mpc[7] * (x_mpc_k3_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k4_x1) + (A_mat[2, 7] * lam_k4_x2) + (A_mat[3, 7] * lam_k4_x3) + (A_mat[4, 7] * lam_k4_x4) + (A_mat[5, 7] * lam_k4_x5) + (A_mat[6, 7] * lam_k4_x6) + (A_mat[7, 7] * lam_k4_x7) + (A_mat[8, 7] * lam_k4_x8);
    lam_k3_x8 := 2.0 * Q_mpc[8] * (x_mpc_k3_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k4_x1) + (A_mat[2, 8] * lam_k4_x2) + (A_mat[3, 8] * lam_k4_x3) + (A_mat[4, 8] * lam_k4_x4) + (A_mat[5, 8] * lam_k4_x5) + (A_mat[6, 8] * lam_k4_x6) + (A_mat[7, 8] * lam_k4_x7) + (A_mat[8, 8] * lam_k4_x8);
    lam_k2_x1 := 2.0 * Q_mpc[1] * (x_mpc_k2_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k3_x1) + (A_mat[2, 1] * lam_k3_x2) + (A_mat[3, 1] * lam_k3_x3) + (A_mat[4, 1] * lam_k3_x4) + (A_mat[5, 1] * lam_k3_x5) + (A_mat[6, 1] * lam_k3_x6) + (A_mat[7, 1] * lam_k3_x7) + (A_mat[8, 1] * lam_k3_x8);
    lam_k2_x2 := 2.0 * Q_mpc[2] * (x_mpc_k2_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k3_x1) + (A_mat[2, 2] * lam_k3_x2) + (A_mat[3, 2] * lam_k3_x3) + (A_mat[4, 2] * lam_k3_x4) + (A_mat[5, 2] * lam_k3_x5) + (A_mat[6, 2] * lam_k3_x6) + (A_mat[7, 2] * lam_k3_x7) + (A_mat[8, 2] * lam_k3_x8);
    lam_k2_x3 := 2.0 * Q_mpc[3] * (x_mpc_k2_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k3_x1) + (A_mat[2, 3] * lam_k3_x2) + (A_mat[3, 3] * lam_k3_x3) + (A_mat[4, 3] * lam_k3_x4) + (A_mat[5, 3] * lam_k3_x5) + (A_mat[6, 3] * lam_k3_x6) + (A_mat[7, 3] * lam_k3_x7) + (A_mat[8, 3] * lam_k3_x8);
    lam_k2_x4 := 2.0 * Q_mpc[4] * (x_mpc_k2_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k3_x1) + (A_mat[2, 4] * lam_k3_x2) + (A_mat[3, 4] * lam_k3_x3) + (A_mat[4, 4] * lam_k3_x4) + (A_mat[5, 4] * lam_k3_x5) + (A_mat[6, 4] * lam_k3_x6) + (A_mat[7, 4] * lam_k3_x7) + (A_mat[8, 4] * lam_k3_x8);
    lam_k2_x5 := 2.0 * Q_mpc[5] * (x_mpc_k2_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k3_x1) + (A_mat[2, 5] * lam_k3_x2) + (A_mat[3, 5] * lam_k3_x3) + (A_mat[4, 5] * lam_k3_x4) + (A_mat[5, 5] * lam_k3_x5) + (A_mat[6, 5] * lam_k3_x6) + (A_mat[7, 5] * lam_k3_x7) + (A_mat[8, 5] * lam_k3_x8);
    lam_k2_x6 := 2.0 * Q_mpc[6] * (x_mpc_k2_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k3_x1) + (A_mat[2, 6] * lam_k3_x2) + (A_mat[3, 6] * lam_k3_x3) + (A_mat[4, 6] * lam_k3_x4) + (A_mat[5, 6] * lam_k3_x5) + (A_mat[6, 6] * lam_k3_x6) + (A_mat[7, 6] * lam_k3_x7) + (A_mat[8, 6] * lam_k3_x8);
    lam_k2_x7 := 2.0 * Q_mpc[7] * (x_mpc_k2_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k3_x1) + (A_mat[2, 7] * lam_k3_x2) + (A_mat[3, 7] * lam_k3_x3) + (A_mat[4, 7] * lam_k3_x4) + (A_mat[5, 7] * lam_k3_x5) + (A_mat[6, 7] * lam_k3_x6) + (A_mat[7, 7] * lam_k3_x7) + (A_mat[8, 7] * lam_k3_x8);
    lam_k2_x8 := 2.0 * Q_mpc[8] * (x_mpc_k2_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k3_x1) + (A_mat[2, 8] * lam_k3_x2) + (A_mat[3, 8] * lam_k3_x3) + (A_mat[4, 8] * lam_k3_x4) + (A_mat[5, 8] * lam_k3_x5) + (A_mat[6, 8] * lam_k3_x6) + (A_mat[7, 8] * lam_k3_x7) + (A_mat[8, 8] * lam_k3_x8);
    lam_k1_x1 := 2.0 * Q_mpc[1] * (x_mpc_k1_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k2_x1) + (A_mat[2, 1] * lam_k2_x2) + (A_mat[3, 1] * lam_k2_x3) + (A_mat[4, 1] * lam_k2_x4) + (A_mat[5, 1] * lam_k2_x5) + (A_mat[6, 1] * lam_k2_x6) + (A_mat[7, 1] * lam_k2_x7) + (A_mat[8, 1] * lam_k2_x8);
    lam_k1_x2 := 2.0 * Q_mpc[2] * (x_mpc_k1_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k2_x1) + (A_mat[2, 2] * lam_k2_x2) + (A_mat[3, 2] * lam_k2_x3) + (A_mat[4, 2] * lam_k2_x4) + (A_mat[5, 2] * lam_k2_x5) + (A_mat[6, 2] * lam_k2_x6) + (A_mat[7, 2] * lam_k2_x7) + (A_mat[8, 2] * lam_k2_x8);
    lam_k1_x3 := 2.0 * Q_mpc[3] * (x_mpc_k1_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k2_x1) + (A_mat[2, 3] * lam_k2_x2) + (A_mat[3, 3] * lam_k2_x3) + (A_mat[4, 3] * lam_k2_x4) + (A_mat[5, 3] * lam_k2_x5) + (A_mat[6, 3] * lam_k2_x6) + (A_mat[7, 3] * lam_k2_x7) + (A_mat[8, 3] * lam_k2_x8);
    lam_k1_x4 := 2.0 * Q_mpc[4] * (x_mpc_k1_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k2_x1) + (A_mat[2, 4] * lam_k2_x2) + (A_mat[3, 4] * lam_k2_x3) + (A_mat[4, 4] * lam_k2_x4) + (A_mat[5, 4] * lam_k2_x5) + (A_mat[6, 4] * lam_k2_x6) + (A_mat[7, 4] * lam_k2_x7) + (A_mat[8, 4] * lam_k2_x8);
    lam_k1_x5 := 2.0 * Q_mpc[5] * (x_mpc_k1_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k2_x1) + (A_mat[2, 5] * lam_k2_x2) + (A_mat[3, 5] * lam_k2_x3) + (A_mat[4, 5] * lam_k2_x4) + (A_mat[5, 5] * lam_k2_x5) + (A_mat[6, 5] * lam_k2_x6) + (A_mat[7, 5] * lam_k2_x7) + (A_mat[8, 5] * lam_k2_x8);
    lam_k1_x6 := 2.0 * Q_mpc[6] * (x_mpc_k1_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k2_x1) + (A_mat[2, 6] * lam_k2_x2) + (A_mat[3, 6] * lam_k2_x3) + (A_mat[4, 6] * lam_k2_x4) + (A_mat[5, 6] * lam_k2_x5) + (A_mat[6, 6] * lam_k2_x6) + (A_mat[7, 6] * lam_k2_x7) + (A_mat[8, 6] * lam_k2_x8);
    lam_k1_x7 := 2.0 * Q_mpc[7] * (x_mpc_k1_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k2_x1) + (A_mat[2, 7] * lam_k2_x2) + (A_mat[3, 7] * lam_k2_x3) + (A_mat[4, 7] * lam_k2_x4) + (A_mat[5, 7] * lam_k2_x5) + (A_mat[6, 7] * lam_k2_x6) + (A_mat[7, 7] * lam_k2_x7) + (A_mat[8, 7] * lam_k2_x8);
    lam_k1_x8 := 2.0 * Q_mpc[8] * (x_mpc_k1_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k2_x1) + (A_mat[2, 8] * lam_k2_x2) + (A_mat[3, 8] * lam_k2_x3) + (A_mat[4, 8] * lam_k2_x4) + (A_mat[5, 8] * lam_k2_x5) + (A_mat[6, 8] * lam_k2_x6) + (A_mat[7, 8] * lam_k2_x7) + (A_mat[8, 8] * lam_k2_x8);

    (* Step 1.3: Control Gradient Assembly, PGD Update, Box & Slew Projection *)
    rMPC_GradNorm := 0.0;
    g_mpc_k0_u1 := (2.0 * R_mpc[1] * u_mpc_k0_u1) + (2.0 * S_mpc[1] * (u_mpc_k0_u1 - u_curr[1])) - 2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1) + (B_mat[1, 1] * lam_k1_x1) + (B_mat[2, 1] * lam_k1_x2) + (B_mat[3, 1] * lam_k1_x3) + (B_mat[4, 1] * lam_k1_x4) + (B_mat[5, 1] * lam_k1_x5) + (B_mat[6, 1] * lam_k1_x6) + (B_mat[7, 1] * lam_k1_x7) + (B_mat[8, 1] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u1 * g_mpc_k0_u1);
    u_mpc_k0_u1 := u_mpc_k0_u1 - (rMPC_PGD_Alpha * g_mpc_k0_u1);
    IF u_mpc_k0_u1 < u_min[1] THEN u_mpc_k0_u1 := u_min[1]; ELSIF u_mpc_k0_u1 > u_max[1] THEN u_mpc_k0_u1 := u_max[1]; END_IF;
    IF (u_mpc_k0_u1 - u_curr[1]) > du_max[1] THEN u_mpc_k0_u1 := u_curr[1] + du_max[1]; ELSIF (u_mpc_k0_u1 - u_curr[1]) < (-du_max[1]) THEN u_mpc_k0_u1 := u_curr[1] - du_max[1]; END_IF;
    g_mpc_k0_u2 := (2.0 * R_mpc[2] * u_mpc_k0_u2) + (2.0 * S_mpc[2] * (u_mpc_k0_u2 - u_curr[2])) - 2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2) + (B_mat[1, 2] * lam_k1_x1) + (B_mat[2, 2] * lam_k1_x2) + (B_mat[3, 2] * lam_k1_x3) + (B_mat[4, 2] * lam_k1_x4) + (B_mat[5, 2] * lam_k1_x5) + (B_mat[6, 2] * lam_k1_x6) + (B_mat[7, 2] * lam_k1_x7) + (B_mat[8, 2] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u2 * g_mpc_k0_u2);
    u_mpc_k0_u2 := u_mpc_k0_u2 - (rMPC_PGD_Alpha * g_mpc_k0_u2);
    IF u_mpc_k0_u2 < u_min[2] THEN u_mpc_k0_u2 := u_min[2]; ELSIF u_mpc_k0_u2 > u_max[2] THEN u_mpc_k0_u2 := u_max[2]; END_IF;
    IF (u_mpc_k0_u2 - u_curr[2]) > du_max[2] THEN u_mpc_k0_u2 := u_curr[2] + du_max[2]; ELSIF (u_mpc_k0_u2 - u_curr[2]) < (-du_max[2]) THEN u_mpc_k0_u2 := u_curr[2] - du_max[2]; END_IF;
    g_mpc_k0_u3 := (2.0 * R_mpc[3] * u_mpc_k0_u3) + (2.0 * S_mpc[3] * (u_mpc_k0_u3 - u_curr[3])) - 2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3) + (B_mat[1, 3] * lam_k1_x1) + (B_mat[2, 3] * lam_k1_x2) + (B_mat[3, 3] * lam_k1_x3) + (B_mat[4, 3] * lam_k1_x4) + (B_mat[5, 3] * lam_k1_x5) + (B_mat[6, 3] * lam_k1_x6) + (B_mat[7, 3] * lam_k1_x7) + (B_mat[8, 3] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u3 * g_mpc_k0_u3);
    u_mpc_k0_u3 := u_mpc_k0_u3 - (rMPC_PGD_Alpha * g_mpc_k0_u3);
    IF u_mpc_k0_u3 < u_min[3] THEN u_mpc_k0_u3 := u_min[3]; ELSIF u_mpc_k0_u3 > u_max[3] THEN u_mpc_k0_u3 := u_max[3]; END_IF;
    IF (u_mpc_k0_u3 - u_curr[3]) > du_max[3] THEN u_mpc_k0_u3 := u_curr[3] + du_max[3]; ELSIF (u_mpc_k0_u3 - u_curr[3]) < (-du_max[3]) THEN u_mpc_k0_u3 := u_curr[3] - du_max[3]; END_IF;
    g_mpc_k0_u4 := (2.0 * R_mpc[4] * u_mpc_k0_u4) + (2.0 * S_mpc[4] * (u_mpc_k0_u4 - u_curr[4])) - 2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4) + (B_mat[1, 4] * lam_k1_x1) + (B_mat[2, 4] * lam_k1_x2) + (B_mat[3, 4] * lam_k1_x3) + (B_mat[4, 4] * lam_k1_x4) + (B_mat[5, 4] * lam_k1_x5) + (B_mat[6, 4] * lam_k1_x6) + (B_mat[7, 4] * lam_k1_x7) + (B_mat[8, 4] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u4 * g_mpc_k0_u4);
    u_mpc_k0_u4 := u_mpc_k0_u4 - (rMPC_PGD_Alpha * g_mpc_k0_u4);
    IF u_mpc_k0_u4 < u_min[4] THEN u_mpc_k0_u4 := u_min[4]; ELSIF u_mpc_k0_u4 > u_max[4] THEN u_mpc_k0_u4 := u_max[4]; END_IF;
    IF (u_mpc_k0_u4 - u_curr[4]) > du_max[4] THEN u_mpc_k0_u4 := u_curr[4] + du_max[4]; ELSIF (u_mpc_k0_u4 - u_curr[4]) < (-du_max[4]) THEN u_mpc_k0_u4 := u_curr[4] - du_max[4]; END_IF;
    g_mpc_k0_u5 := (2.0 * R_mpc[5] * u_mpc_k0_u5) + (2.0 * S_mpc[5] * (u_mpc_k0_u5 - u_curr[5])) - 2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5) + (B_mat[1, 5] * lam_k1_x1) + (B_mat[2, 5] * lam_k1_x2) + (B_mat[3, 5] * lam_k1_x3) + (B_mat[4, 5] * lam_k1_x4) + (B_mat[5, 5] * lam_k1_x5) + (B_mat[6, 5] * lam_k1_x6) + (B_mat[7, 5] * lam_k1_x7) + (B_mat[8, 5] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u5 * g_mpc_k0_u5);
    u_mpc_k0_u5 := u_mpc_k0_u5 - (rMPC_PGD_Alpha * g_mpc_k0_u5);
    IF u_mpc_k0_u5 < u_min[5] THEN u_mpc_k0_u5 := u_min[5]; ELSIF u_mpc_k0_u5 > u_max[5] THEN u_mpc_k0_u5 := u_max[5]; END_IF;
    IF (u_mpc_k0_u5 - u_curr[5]) > du_max[5] THEN u_mpc_k0_u5 := u_curr[5] + du_max[5]; ELSIF (u_mpc_k0_u5 - u_curr[5]) < (-du_max[5]) THEN u_mpc_k0_u5 := u_curr[5] - du_max[5]; END_IF;
    g_mpc_k0_u6 := (2.0 * R_mpc[6] * u_mpc_k0_u6) + (2.0 * S_mpc[6] * (u_mpc_k0_u6 - u_curr[6])) - 2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6) + (B_mat[1, 6] * lam_k1_x1) + (B_mat[2, 6] * lam_k1_x2) + (B_mat[3, 6] * lam_k1_x3) + (B_mat[4, 6] * lam_k1_x4) + (B_mat[5, 6] * lam_k1_x5) + (B_mat[6, 6] * lam_k1_x6) + (B_mat[7, 6] * lam_k1_x7) + (B_mat[8, 6] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u6 * g_mpc_k0_u6);
    u_mpc_k0_u6 := u_mpc_k0_u6 - (rMPC_PGD_Alpha * g_mpc_k0_u6);
    IF u_mpc_k0_u6 < u_min[6] THEN u_mpc_k0_u6 := u_min[6]; ELSIF u_mpc_k0_u6 > u_max[6] THEN u_mpc_k0_u6 := u_max[6]; END_IF;
    IF (u_mpc_k0_u6 - u_curr[6]) > du_max[6] THEN u_mpc_k0_u6 := u_curr[6] + du_max[6]; ELSIF (u_mpc_k0_u6 - u_curr[6]) < (-du_max[6]) THEN u_mpc_k0_u6 := u_curr[6] - du_max[6]; END_IF;
    g_mpc_k1_u1 := (2.0 * R_mpc[1] * u_mpc_k1_u1) + (2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1)) - 2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1) + (B_mat[1, 1] * lam_k2_x1) + (B_mat[2, 1] * lam_k2_x2) + (B_mat[3, 1] * lam_k2_x3) + (B_mat[4, 1] * lam_k2_x4) + (B_mat[5, 1] * lam_k2_x5) + (B_mat[6, 1] * lam_k2_x6) + (B_mat[7, 1] * lam_k2_x7) + (B_mat[8, 1] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u1 * g_mpc_k1_u1);
    u_mpc_k1_u1 := u_mpc_k1_u1 - (rMPC_PGD_Alpha * g_mpc_k1_u1);
    IF u_mpc_k1_u1 < u_min[1] THEN u_mpc_k1_u1 := u_min[1]; ELSIF u_mpc_k1_u1 > u_max[1] THEN u_mpc_k1_u1 := u_max[1]; END_IF;
    IF (u_mpc_k1_u1 - u_mpc_k0_u1) > du_max[1] THEN u_mpc_k1_u1 := u_mpc_k0_u1 + du_max[1]; ELSIF (u_mpc_k1_u1 - u_mpc_k0_u1) < (-du_max[1]) THEN u_mpc_k1_u1 := u_mpc_k0_u1 - du_max[1]; END_IF;
    g_mpc_k1_u2 := (2.0 * R_mpc[2] * u_mpc_k1_u2) + (2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2)) - 2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2) + (B_mat[1, 2] * lam_k2_x1) + (B_mat[2, 2] * lam_k2_x2) + (B_mat[3, 2] * lam_k2_x3) + (B_mat[4, 2] * lam_k2_x4) + (B_mat[5, 2] * lam_k2_x5) + (B_mat[6, 2] * lam_k2_x6) + (B_mat[7, 2] * lam_k2_x7) + (B_mat[8, 2] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u2 * g_mpc_k1_u2);
    u_mpc_k1_u2 := u_mpc_k1_u2 - (rMPC_PGD_Alpha * g_mpc_k1_u2);
    IF u_mpc_k1_u2 < u_min[2] THEN u_mpc_k1_u2 := u_min[2]; ELSIF u_mpc_k1_u2 > u_max[2] THEN u_mpc_k1_u2 := u_max[2]; END_IF;
    IF (u_mpc_k1_u2 - u_mpc_k0_u2) > du_max[2] THEN u_mpc_k1_u2 := u_mpc_k0_u2 + du_max[2]; ELSIF (u_mpc_k1_u2 - u_mpc_k0_u2) < (-du_max[2]) THEN u_mpc_k1_u2 := u_mpc_k0_u2 - du_max[2]; END_IF;
    g_mpc_k1_u3 := (2.0 * R_mpc[3] * u_mpc_k1_u3) + (2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3)) - 2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3) + (B_mat[1, 3] * lam_k2_x1) + (B_mat[2, 3] * lam_k2_x2) + (B_mat[3, 3] * lam_k2_x3) + (B_mat[4, 3] * lam_k2_x4) + (B_mat[5, 3] * lam_k2_x5) + (B_mat[6, 3] * lam_k2_x6) + (B_mat[7, 3] * lam_k2_x7) + (B_mat[8, 3] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u3 * g_mpc_k1_u3);
    u_mpc_k1_u3 := u_mpc_k1_u3 - (rMPC_PGD_Alpha * g_mpc_k1_u3);
    IF u_mpc_k1_u3 < u_min[3] THEN u_mpc_k1_u3 := u_min[3]; ELSIF u_mpc_k1_u3 > u_max[3] THEN u_mpc_k1_u3 := u_max[3]; END_IF;
    IF (u_mpc_k1_u3 - u_mpc_k0_u3) > du_max[3] THEN u_mpc_k1_u3 := u_mpc_k0_u3 + du_max[3]; ELSIF (u_mpc_k1_u3 - u_mpc_k0_u3) < (-du_max[3]) THEN u_mpc_k1_u3 := u_mpc_k0_u3 - du_max[3]; END_IF;
    g_mpc_k1_u4 := (2.0 * R_mpc[4] * u_mpc_k1_u4) + (2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4)) - 2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4) + (B_mat[1, 4] * lam_k2_x1) + (B_mat[2, 4] * lam_k2_x2) + (B_mat[3, 4] * lam_k2_x3) + (B_mat[4, 4] * lam_k2_x4) + (B_mat[5, 4] * lam_k2_x5) + (B_mat[6, 4] * lam_k2_x6) + (B_mat[7, 4] * lam_k2_x7) + (B_mat[8, 4] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u4 * g_mpc_k1_u4);
    u_mpc_k1_u4 := u_mpc_k1_u4 - (rMPC_PGD_Alpha * g_mpc_k1_u4);
    IF u_mpc_k1_u4 < u_min[4] THEN u_mpc_k1_u4 := u_min[4]; ELSIF u_mpc_k1_u4 > u_max[4] THEN u_mpc_k1_u4 := u_max[4]; END_IF;
    IF (u_mpc_k1_u4 - u_mpc_k0_u4) > du_max[4] THEN u_mpc_k1_u4 := u_mpc_k0_u4 + du_max[4]; ELSIF (u_mpc_k1_u4 - u_mpc_k0_u4) < (-du_max[4]) THEN u_mpc_k1_u4 := u_mpc_k0_u4 - du_max[4]; END_IF;
    g_mpc_k1_u5 := (2.0 * R_mpc[5] * u_mpc_k1_u5) + (2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5)) - 2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5) + (B_mat[1, 5] * lam_k2_x1) + (B_mat[2, 5] * lam_k2_x2) + (B_mat[3, 5] * lam_k2_x3) + (B_mat[4, 5] * lam_k2_x4) + (B_mat[5, 5] * lam_k2_x5) + (B_mat[6, 5] * lam_k2_x6) + (B_mat[7, 5] * lam_k2_x7) + (B_mat[8, 5] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u5 * g_mpc_k1_u5);
    u_mpc_k1_u5 := u_mpc_k1_u5 - (rMPC_PGD_Alpha * g_mpc_k1_u5);
    IF u_mpc_k1_u5 < u_min[5] THEN u_mpc_k1_u5 := u_min[5]; ELSIF u_mpc_k1_u5 > u_max[5] THEN u_mpc_k1_u5 := u_max[5]; END_IF;
    IF (u_mpc_k1_u5 - u_mpc_k0_u5) > du_max[5] THEN u_mpc_k1_u5 := u_mpc_k0_u5 + du_max[5]; ELSIF (u_mpc_k1_u5 - u_mpc_k0_u5) < (-du_max[5]) THEN u_mpc_k1_u5 := u_mpc_k0_u5 - du_max[5]; END_IF;
    g_mpc_k1_u6 := (2.0 * R_mpc[6] * u_mpc_k1_u6) + (2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6)) - 2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6) + (B_mat[1, 6] * lam_k2_x1) + (B_mat[2, 6] * lam_k2_x2) + (B_mat[3, 6] * lam_k2_x3) + (B_mat[4, 6] * lam_k2_x4) + (B_mat[5, 6] * lam_k2_x5) + (B_mat[6, 6] * lam_k2_x6) + (B_mat[7, 6] * lam_k2_x7) + (B_mat[8, 6] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u6 * g_mpc_k1_u6);
    u_mpc_k1_u6 := u_mpc_k1_u6 - (rMPC_PGD_Alpha * g_mpc_k1_u6);
    IF u_mpc_k1_u6 < u_min[6] THEN u_mpc_k1_u6 := u_min[6]; ELSIF u_mpc_k1_u6 > u_max[6] THEN u_mpc_k1_u6 := u_max[6]; END_IF;
    IF (u_mpc_k1_u6 - u_mpc_k0_u6) > du_max[6] THEN u_mpc_k1_u6 := u_mpc_k0_u6 + du_max[6]; ELSIF (u_mpc_k1_u6 - u_mpc_k0_u6) < (-du_max[6]) THEN u_mpc_k1_u6 := u_mpc_k0_u6 - du_max[6]; END_IF;
    g_mpc_k2_u1 := (2.0 * R_mpc[1] * u_mpc_k2_u1) + (2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1)) - 2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1) + (B_mat[1, 1] * lam_k3_x1) + (B_mat[2, 1] * lam_k3_x2) + (B_mat[3, 1] * lam_k3_x3) + (B_mat[4, 1] * lam_k3_x4) + (B_mat[5, 1] * lam_k3_x5) + (B_mat[6, 1] * lam_k3_x6) + (B_mat[7, 1] * lam_k3_x7) + (B_mat[8, 1] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u1 * g_mpc_k2_u1);
    u_mpc_k2_u1 := u_mpc_k2_u1 - (rMPC_PGD_Alpha * g_mpc_k2_u1);
    IF u_mpc_k2_u1 < u_min[1] THEN u_mpc_k2_u1 := u_min[1]; ELSIF u_mpc_k2_u1 > u_max[1] THEN u_mpc_k2_u1 := u_max[1]; END_IF;
    IF (u_mpc_k2_u1 - u_mpc_k1_u1) > du_max[1] THEN u_mpc_k2_u1 := u_mpc_k1_u1 + du_max[1]; ELSIF (u_mpc_k2_u1 - u_mpc_k1_u1) < (-du_max[1]) THEN u_mpc_k2_u1 := u_mpc_k1_u1 - du_max[1]; END_IF;
    g_mpc_k2_u2 := (2.0 * R_mpc[2] * u_mpc_k2_u2) + (2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2)) - 2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2) + (B_mat[1, 2] * lam_k3_x1) + (B_mat[2, 2] * lam_k3_x2) + (B_mat[3, 2] * lam_k3_x3) + (B_mat[4, 2] * lam_k3_x4) + (B_mat[5, 2] * lam_k3_x5) + (B_mat[6, 2] * lam_k3_x6) + (B_mat[7, 2] * lam_k3_x7) + (B_mat[8, 2] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u2 * g_mpc_k2_u2);
    u_mpc_k2_u2 := u_mpc_k2_u2 - (rMPC_PGD_Alpha * g_mpc_k2_u2);
    IF u_mpc_k2_u2 < u_min[2] THEN u_mpc_k2_u2 := u_min[2]; ELSIF u_mpc_k2_u2 > u_max[2] THEN u_mpc_k2_u2 := u_max[2]; END_IF;
    IF (u_mpc_k2_u2 - u_mpc_k1_u2) > du_max[2] THEN u_mpc_k2_u2 := u_mpc_k1_u2 + du_max[2]; ELSIF (u_mpc_k2_u2 - u_mpc_k1_u2) < (-du_max[2]) THEN u_mpc_k2_u2 := u_mpc_k1_u2 - du_max[2]; END_IF;
    g_mpc_k2_u3 := (2.0 * R_mpc[3] * u_mpc_k2_u3) + (2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3)) - 2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3) + (B_mat[1, 3] * lam_k3_x1) + (B_mat[2, 3] * lam_k3_x2) + (B_mat[3, 3] * lam_k3_x3) + (B_mat[4, 3] * lam_k3_x4) + (B_mat[5, 3] * lam_k3_x5) + (B_mat[6, 3] * lam_k3_x6) + (B_mat[7, 3] * lam_k3_x7) + (B_mat[8, 3] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u3 * g_mpc_k2_u3);
    u_mpc_k2_u3 := u_mpc_k2_u3 - (rMPC_PGD_Alpha * g_mpc_k2_u3);
    IF u_mpc_k2_u3 < u_min[3] THEN u_mpc_k2_u3 := u_min[3]; ELSIF u_mpc_k2_u3 > u_max[3] THEN u_mpc_k2_u3 := u_max[3]; END_IF;
    IF (u_mpc_k2_u3 - u_mpc_k1_u3) > du_max[3] THEN u_mpc_k2_u3 := u_mpc_k1_u3 + du_max[3]; ELSIF (u_mpc_k2_u3 - u_mpc_k1_u3) < (-du_max[3]) THEN u_mpc_k2_u3 := u_mpc_k1_u3 - du_max[3]; END_IF;
    g_mpc_k2_u4 := (2.0 * R_mpc[4] * u_mpc_k2_u4) + (2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4)) - 2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4) + (B_mat[1, 4] * lam_k3_x1) + (B_mat[2, 4] * lam_k3_x2) + (B_mat[3, 4] * lam_k3_x3) + (B_mat[4, 4] * lam_k3_x4) + (B_mat[5, 4] * lam_k3_x5) + (B_mat[6, 4] * lam_k3_x6) + (B_mat[7, 4] * lam_k3_x7) + (B_mat[8, 4] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u4 * g_mpc_k2_u4);
    u_mpc_k2_u4 := u_mpc_k2_u4 - (rMPC_PGD_Alpha * g_mpc_k2_u4);
    IF u_mpc_k2_u4 < u_min[4] THEN u_mpc_k2_u4 := u_min[4]; ELSIF u_mpc_k2_u4 > u_max[4] THEN u_mpc_k2_u4 := u_max[4]; END_IF;
    IF (u_mpc_k2_u4 - u_mpc_k1_u4) > du_max[4] THEN u_mpc_k2_u4 := u_mpc_k1_u4 + du_max[4]; ELSIF (u_mpc_k2_u4 - u_mpc_k1_u4) < (-du_max[4]) THEN u_mpc_k2_u4 := u_mpc_k1_u4 - du_max[4]; END_IF;
    g_mpc_k2_u5 := (2.0 * R_mpc[5] * u_mpc_k2_u5) + (2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5)) - 2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5) + (B_mat[1, 5] * lam_k3_x1) + (B_mat[2, 5] * lam_k3_x2) + (B_mat[3, 5] * lam_k3_x3) + (B_mat[4, 5] * lam_k3_x4) + (B_mat[5, 5] * lam_k3_x5) + (B_mat[6, 5] * lam_k3_x6) + (B_mat[7, 5] * lam_k3_x7) + (B_mat[8, 5] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u5 * g_mpc_k2_u5);
    u_mpc_k2_u5 := u_mpc_k2_u5 - (rMPC_PGD_Alpha * g_mpc_k2_u5);
    IF u_mpc_k2_u5 < u_min[5] THEN u_mpc_k2_u5 := u_min[5]; ELSIF u_mpc_k2_u5 > u_max[5] THEN u_mpc_k2_u5 := u_max[5]; END_IF;
    IF (u_mpc_k2_u5 - u_mpc_k1_u5) > du_max[5] THEN u_mpc_k2_u5 := u_mpc_k1_u5 + du_max[5]; ELSIF (u_mpc_k2_u5 - u_mpc_k1_u5) < (-du_max[5]) THEN u_mpc_k2_u5 := u_mpc_k1_u5 - du_max[5]; END_IF;
    g_mpc_k2_u6 := (2.0 * R_mpc[6] * u_mpc_k2_u6) + (2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6)) - 2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6) + (B_mat[1, 6] * lam_k3_x1) + (B_mat[2, 6] * lam_k3_x2) + (B_mat[3, 6] * lam_k3_x3) + (B_mat[4, 6] * lam_k3_x4) + (B_mat[5, 6] * lam_k3_x5) + (B_mat[6, 6] * lam_k3_x6) + (B_mat[7, 6] * lam_k3_x7) + (B_mat[8, 6] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u6 * g_mpc_k2_u6);
    u_mpc_k2_u6 := u_mpc_k2_u6 - (rMPC_PGD_Alpha * g_mpc_k2_u6);
    IF u_mpc_k2_u6 < u_min[6] THEN u_mpc_k2_u6 := u_min[6]; ELSIF u_mpc_k2_u6 > u_max[6] THEN u_mpc_k2_u6 := u_max[6]; END_IF;
    IF (u_mpc_k2_u6 - u_mpc_k1_u6) > du_max[6] THEN u_mpc_k2_u6 := u_mpc_k1_u6 + du_max[6]; ELSIF (u_mpc_k2_u6 - u_mpc_k1_u6) < (-du_max[6]) THEN u_mpc_k2_u6 := u_mpc_k1_u6 - du_max[6]; END_IF;
    g_mpc_k3_u1 := (2.0 * R_mpc[1] * u_mpc_k3_u1) + (2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1)) - 2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1) + (B_mat[1, 1] * lam_k4_x1) + (B_mat[2, 1] * lam_k4_x2) + (B_mat[3, 1] * lam_k4_x3) + (B_mat[4, 1] * lam_k4_x4) + (B_mat[5, 1] * lam_k4_x5) + (B_mat[6, 1] * lam_k4_x6) + (B_mat[7, 1] * lam_k4_x7) + (B_mat[8, 1] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u1 * g_mpc_k3_u1);
    u_mpc_k3_u1 := u_mpc_k3_u1 - (rMPC_PGD_Alpha * g_mpc_k3_u1);
    IF u_mpc_k3_u1 < u_min[1] THEN u_mpc_k3_u1 := u_min[1]; ELSIF u_mpc_k3_u1 > u_max[1] THEN u_mpc_k3_u1 := u_max[1]; END_IF;
    IF (u_mpc_k3_u1 - u_mpc_k2_u1) > du_max[1] THEN u_mpc_k3_u1 := u_mpc_k2_u1 + du_max[1]; ELSIF (u_mpc_k3_u1 - u_mpc_k2_u1) < (-du_max[1]) THEN u_mpc_k3_u1 := u_mpc_k2_u1 - du_max[1]; END_IF;
    g_mpc_k3_u2 := (2.0 * R_mpc[2] * u_mpc_k3_u2) + (2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2)) - 2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2) + (B_mat[1, 2] * lam_k4_x1) + (B_mat[2, 2] * lam_k4_x2) + (B_mat[3, 2] * lam_k4_x3) + (B_mat[4, 2] * lam_k4_x4) + (B_mat[5, 2] * lam_k4_x5) + (B_mat[6, 2] * lam_k4_x6) + (B_mat[7, 2] * lam_k4_x7) + (B_mat[8, 2] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u2 * g_mpc_k3_u2);
    u_mpc_k3_u2 := u_mpc_k3_u2 - (rMPC_PGD_Alpha * g_mpc_k3_u2);
    IF u_mpc_k3_u2 < u_min[2] THEN u_mpc_k3_u2 := u_min[2]; ELSIF u_mpc_k3_u2 > u_max[2] THEN u_mpc_k3_u2 := u_max[2]; END_IF;
    IF (u_mpc_k3_u2 - u_mpc_k2_u2) > du_max[2] THEN u_mpc_k3_u2 := u_mpc_k2_u2 + du_max[2]; ELSIF (u_mpc_k3_u2 - u_mpc_k2_u2) < (-du_max[2]) THEN u_mpc_k3_u2 := u_mpc_k2_u2 - du_max[2]; END_IF;
    g_mpc_k3_u3 := (2.0 * R_mpc[3] * u_mpc_k3_u3) + (2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3)) - 2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3) + (B_mat[1, 3] * lam_k4_x1) + (B_mat[2, 3] * lam_k4_x2) + (B_mat[3, 3] * lam_k4_x3) + (B_mat[4, 3] * lam_k4_x4) + (B_mat[5, 3] * lam_k4_x5) + (B_mat[6, 3] * lam_k4_x6) + (B_mat[7, 3] * lam_k4_x7) + (B_mat[8, 3] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u3 * g_mpc_k3_u3);
    u_mpc_k3_u3 := u_mpc_k3_u3 - (rMPC_PGD_Alpha * g_mpc_k3_u3);
    IF u_mpc_k3_u3 < u_min[3] THEN u_mpc_k3_u3 := u_min[3]; ELSIF u_mpc_k3_u3 > u_max[3] THEN u_mpc_k3_u3 := u_max[3]; END_IF;
    IF (u_mpc_k3_u3 - u_mpc_k2_u3) > du_max[3] THEN u_mpc_k3_u3 := u_mpc_k2_u3 + du_max[3]; ELSIF (u_mpc_k3_u3 - u_mpc_k2_u3) < (-du_max[3]) THEN u_mpc_k3_u3 := u_mpc_k2_u3 - du_max[3]; END_IF;
    g_mpc_k3_u4 := (2.0 * R_mpc[4] * u_mpc_k3_u4) + (2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4)) - 2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4) + (B_mat[1, 4] * lam_k4_x1) + (B_mat[2, 4] * lam_k4_x2) + (B_mat[3, 4] * lam_k4_x3) + (B_mat[4, 4] * lam_k4_x4) + (B_mat[5, 4] * lam_k4_x5) + (B_mat[6, 4] * lam_k4_x6) + (B_mat[7, 4] * lam_k4_x7) + (B_mat[8, 4] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u4 * g_mpc_k3_u4);
    u_mpc_k3_u4 := u_mpc_k3_u4 - (rMPC_PGD_Alpha * g_mpc_k3_u4);
    IF u_mpc_k3_u4 < u_min[4] THEN u_mpc_k3_u4 := u_min[4]; ELSIF u_mpc_k3_u4 > u_max[4] THEN u_mpc_k3_u4 := u_max[4]; END_IF;
    IF (u_mpc_k3_u4 - u_mpc_k2_u4) > du_max[4] THEN u_mpc_k3_u4 := u_mpc_k2_u4 + du_max[4]; ELSIF (u_mpc_k3_u4 - u_mpc_k2_u4) < (-du_max[4]) THEN u_mpc_k3_u4 := u_mpc_k2_u4 - du_max[4]; END_IF;
    g_mpc_k3_u5 := (2.0 * R_mpc[5] * u_mpc_k3_u5) + (2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5)) - 2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5) + (B_mat[1, 5] * lam_k4_x1) + (B_mat[2, 5] * lam_k4_x2) + (B_mat[3, 5] * lam_k4_x3) + (B_mat[4, 5] * lam_k4_x4) + (B_mat[5, 5] * lam_k4_x5) + (B_mat[6, 5] * lam_k4_x6) + (B_mat[7, 5] * lam_k4_x7) + (B_mat[8, 5] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u5 * g_mpc_k3_u5);
    u_mpc_k3_u5 := u_mpc_k3_u5 - (rMPC_PGD_Alpha * g_mpc_k3_u5);
    IF u_mpc_k3_u5 < u_min[5] THEN u_mpc_k3_u5 := u_min[5]; ELSIF u_mpc_k3_u5 > u_max[5] THEN u_mpc_k3_u5 := u_max[5]; END_IF;
    IF (u_mpc_k3_u5 - u_mpc_k2_u5) > du_max[5] THEN u_mpc_k3_u5 := u_mpc_k2_u5 + du_max[5]; ELSIF (u_mpc_k3_u5 - u_mpc_k2_u5) < (-du_max[5]) THEN u_mpc_k3_u5 := u_mpc_k2_u5 - du_max[5]; END_IF;
    g_mpc_k3_u6 := (2.0 * R_mpc[6] * u_mpc_k3_u6) + (2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6)) - 2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6) + (B_mat[1, 6] * lam_k4_x1) + (B_mat[2, 6] * lam_k4_x2) + (B_mat[3, 6] * lam_k4_x3) + (B_mat[4, 6] * lam_k4_x4) + (B_mat[5, 6] * lam_k4_x5) + (B_mat[6, 6] * lam_k4_x6) + (B_mat[7, 6] * lam_k4_x7) + (B_mat[8, 6] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u6 * g_mpc_k3_u6);
    u_mpc_k3_u6 := u_mpc_k3_u6 - (rMPC_PGD_Alpha * g_mpc_k3_u6);
    IF u_mpc_k3_u6 < u_min[6] THEN u_mpc_k3_u6 := u_min[6]; ELSIF u_mpc_k3_u6 > u_max[6] THEN u_mpc_k3_u6 := u_max[6]; END_IF;
    IF (u_mpc_k3_u6 - u_mpc_k2_u6) > du_max[6] THEN u_mpc_k3_u6 := u_mpc_k2_u6 + du_max[6]; ELSIF (u_mpc_k3_u6 - u_mpc_k2_u6) < (-du_max[6]) THEN u_mpc_k3_u6 := u_mpc_k2_u6 - du_max[6]; END_IF;
    g_mpc_k4_u1 := (2.0 * R_mpc[1] * u_mpc_k4_u1) + (2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1)) - 2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1) + (B_mat[1, 1] * lam_k5_x1) + (B_mat[2, 1] * lam_k5_x2) + (B_mat[3, 1] * lam_k5_x3) + (B_mat[4, 1] * lam_k5_x4) + (B_mat[5, 1] * lam_k5_x5) + (B_mat[6, 1] * lam_k5_x6) + (B_mat[7, 1] * lam_k5_x7) + (B_mat[8, 1] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u1 * g_mpc_k4_u1);
    u_mpc_k4_u1 := u_mpc_k4_u1 - (rMPC_PGD_Alpha * g_mpc_k4_u1);
    IF u_mpc_k4_u1 < u_min[1] THEN u_mpc_k4_u1 := u_min[1]; ELSIF u_mpc_k4_u1 > u_max[1] THEN u_mpc_k4_u1 := u_max[1]; END_IF;
    IF (u_mpc_k4_u1 - u_mpc_k3_u1) > du_max[1] THEN u_mpc_k4_u1 := u_mpc_k3_u1 + du_max[1]; ELSIF (u_mpc_k4_u1 - u_mpc_k3_u1) < (-du_max[1]) THEN u_mpc_k4_u1 := u_mpc_k3_u1 - du_max[1]; END_IF;
    g_mpc_k4_u2 := (2.0 * R_mpc[2] * u_mpc_k4_u2) + (2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2)) - 2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2) + (B_mat[1, 2] * lam_k5_x1) + (B_mat[2, 2] * lam_k5_x2) + (B_mat[3, 2] * lam_k5_x3) + (B_mat[4, 2] * lam_k5_x4) + (B_mat[5, 2] * lam_k5_x5) + (B_mat[6, 2] * lam_k5_x6) + (B_mat[7, 2] * lam_k5_x7) + (B_mat[8, 2] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u2 * g_mpc_k4_u2);
    u_mpc_k4_u2 := u_mpc_k4_u2 - (rMPC_PGD_Alpha * g_mpc_k4_u2);
    IF u_mpc_k4_u2 < u_min[2] THEN u_mpc_k4_u2 := u_min[2]; ELSIF u_mpc_k4_u2 > u_max[2] THEN u_mpc_k4_u2 := u_max[2]; END_IF;
    IF (u_mpc_k4_u2 - u_mpc_k3_u2) > du_max[2] THEN u_mpc_k4_u2 := u_mpc_k3_u2 + du_max[2]; ELSIF (u_mpc_k4_u2 - u_mpc_k3_u2) < (-du_max[2]) THEN u_mpc_k4_u2 := u_mpc_k3_u2 - du_max[2]; END_IF;
    g_mpc_k4_u3 := (2.0 * R_mpc[3] * u_mpc_k4_u3) + (2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3)) - 2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3) + (B_mat[1, 3] * lam_k5_x1) + (B_mat[2, 3] * lam_k5_x2) + (B_mat[3, 3] * lam_k5_x3) + (B_mat[4, 3] * lam_k5_x4) + (B_mat[5, 3] * lam_k5_x5) + (B_mat[6, 3] * lam_k5_x6) + (B_mat[7, 3] * lam_k5_x7) + (B_mat[8, 3] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u3 * g_mpc_k4_u3);
    u_mpc_k4_u3 := u_mpc_k4_u3 - (rMPC_PGD_Alpha * g_mpc_k4_u3);
    IF u_mpc_k4_u3 < u_min[3] THEN u_mpc_k4_u3 := u_min[3]; ELSIF u_mpc_k4_u3 > u_max[3] THEN u_mpc_k4_u3 := u_max[3]; END_IF;
    IF (u_mpc_k4_u3 - u_mpc_k3_u3) > du_max[3] THEN u_mpc_k4_u3 := u_mpc_k3_u3 + du_max[3]; ELSIF (u_mpc_k4_u3 - u_mpc_k3_u3) < (-du_max[3]) THEN u_mpc_k4_u3 := u_mpc_k3_u3 - du_max[3]; END_IF;
    g_mpc_k4_u4 := (2.0 * R_mpc[4] * u_mpc_k4_u4) + (2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4)) - 2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4) + (B_mat[1, 4] * lam_k5_x1) + (B_mat[2, 4] * lam_k5_x2) + (B_mat[3, 4] * lam_k5_x3) + (B_mat[4, 4] * lam_k5_x4) + (B_mat[5, 4] * lam_k5_x5) + (B_mat[6, 4] * lam_k5_x6) + (B_mat[7, 4] * lam_k5_x7) + (B_mat[8, 4] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u4 * g_mpc_k4_u4);
    u_mpc_k4_u4 := u_mpc_k4_u4 - (rMPC_PGD_Alpha * g_mpc_k4_u4);
    IF u_mpc_k4_u4 < u_min[4] THEN u_mpc_k4_u4 := u_min[4]; ELSIF u_mpc_k4_u4 > u_max[4] THEN u_mpc_k4_u4 := u_max[4]; END_IF;
    IF (u_mpc_k4_u4 - u_mpc_k3_u4) > du_max[4] THEN u_mpc_k4_u4 := u_mpc_k3_u4 + du_max[4]; ELSIF (u_mpc_k4_u4 - u_mpc_k3_u4) < (-du_max[4]) THEN u_mpc_k4_u4 := u_mpc_k3_u4 - du_max[4]; END_IF;
    g_mpc_k4_u5 := (2.0 * R_mpc[5] * u_mpc_k4_u5) + (2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5)) - 2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5) + (B_mat[1, 5] * lam_k5_x1) + (B_mat[2, 5] * lam_k5_x2) + (B_mat[3, 5] * lam_k5_x3) + (B_mat[4, 5] * lam_k5_x4) + (B_mat[5, 5] * lam_k5_x5) + (B_mat[6, 5] * lam_k5_x6) + (B_mat[7, 5] * lam_k5_x7) + (B_mat[8, 5] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u5 * g_mpc_k4_u5);
    u_mpc_k4_u5 := u_mpc_k4_u5 - (rMPC_PGD_Alpha * g_mpc_k4_u5);
    IF u_mpc_k4_u5 < u_min[5] THEN u_mpc_k4_u5 := u_min[5]; ELSIF u_mpc_k4_u5 > u_max[5] THEN u_mpc_k4_u5 := u_max[5]; END_IF;
    IF (u_mpc_k4_u5 - u_mpc_k3_u5) > du_max[5] THEN u_mpc_k4_u5 := u_mpc_k3_u5 + du_max[5]; ELSIF (u_mpc_k4_u5 - u_mpc_k3_u5) < (-du_max[5]) THEN u_mpc_k4_u5 := u_mpc_k3_u5 - du_max[5]; END_IF;
    g_mpc_k4_u6 := (2.0 * R_mpc[6] * u_mpc_k4_u6) + (2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6)) - 2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6) + (B_mat[1, 6] * lam_k5_x1) + (B_mat[2, 6] * lam_k5_x2) + (B_mat[3, 6] * lam_k5_x3) + (B_mat[4, 6] * lam_k5_x4) + (B_mat[5, 6] * lam_k5_x5) + (B_mat[6, 6] * lam_k5_x6) + (B_mat[7, 6] * lam_k5_x7) + (B_mat[8, 6] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u6 * g_mpc_k4_u6);
    u_mpc_k4_u6 := u_mpc_k4_u6 - (rMPC_PGD_Alpha * g_mpc_k4_u6);
    IF u_mpc_k4_u6 < u_min[6] THEN u_mpc_k4_u6 := u_min[6]; ELSIF u_mpc_k4_u6 > u_max[6] THEN u_mpc_k4_u6 := u_max[6]; END_IF;
    IF (u_mpc_k4_u6 - u_mpc_k3_u6) > du_max[6] THEN u_mpc_k4_u6 := u_mpc_k3_u6 + du_max[6]; ELSIF (u_mpc_k4_u6 - u_mpc_k3_u6) < (-du_max[6]) THEN u_mpc_k4_u6 := u_mpc_k3_u6 - du_max[6]; END_IF;
    g_mpc_k5_u1 := (2.0 * R_mpc[1] * u_mpc_k5_u1) + (2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1)) - 2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1) + (B_mat[1, 1] * lam_k6_x1) + (B_mat[2, 1] * lam_k6_x2) + (B_mat[3, 1] * lam_k6_x3) + (B_mat[4, 1] * lam_k6_x4) + (B_mat[5, 1] * lam_k6_x5) + (B_mat[6, 1] * lam_k6_x6) + (B_mat[7, 1] * lam_k6_x7) + (B_mat[8, 1] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u1 * g_mpc_k5_u1);
    u_mpc_k5_u1 := u_mpc_k5_u1 - (rMPC_PGD_Alpha * g_mpc_k5_u1);
    IF u_mpc_k5_u1 < u_min[1] THEN u_mpc_k5_u1 := u_min[1]; ELSIF u_mpc_k5_u1 > u_max[1] THEN u_mpc_k5_u1 := u_max[1]; END_IF;
    IF (u_mpc_k5_u1 - u_mpc_k4_u1) > du_max[1] THEN u_mpc_k5_u1 := u_mpc_k4_u1 + du_max[1]; ELSIF (u_mpc_k5_u1 - u_mpc_k4_u1) < (-du_max[1]) THEN u_mpc_k5_u1 := u_mpc_k4_u1 - du_max[1]; END_IF;
    g_mpc_k5_u2 := (2.0 * R_mpc[2] * u_mpc_k5_u2) + (2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2)) - 2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2) + (B_mat[1, 2] * lam_k6_x1) + (B_mat[2, 2] * lam_k6_x2) + (B_mat[3, 2] * lam_k6_x3) + (B_mat[4, 2] * lam_k6_x4) + (B_mat[5, 2] * lam_k6_x5) + (B_mat[6, 2] * lam_k6_x6) + (B_mat[7, 2] * lam_k6_x7) + (B_mat[8, 2] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u2 * g_mpc_k5_u2);
    u_mpc_k5_u2 := u_mpc_k5_u2 - (rMPC_PGD_Alpha * g_mpc_k5_u2);
    IF u_mpc_k5_u2 < u_min[2] THEN u_mpc_k5_u2 := u_min[2]; ELSIF u_mpc_k5_u2 > u_max[2] THEN u_mpc_k5_u2 := u_max[2]; END_IF;
    IF (u_mpc_k5_u2 - u_mpc_k4_u2) > du_max[2] THEN u_mpc_k5_u2 := u_mpc_k4_u2 + du_max[2]; ELSIF (u_mpc_k5_u2 - u_mpc_k4_u2) < (-du_max[2]) THEN u_mpc_k5_u2 := u_mpc_k4_u2 - du_max[2]; END_IF;
    g_mpc_k5_u3 := (2.0 * R_mpc[3] * u_mpc_k5_u3) + (2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3)) - 2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3) + (B_mat[1, 3] * lam_k6_x1) + (B_mat[2, 3] * lam_k6_x2) + (B_mat[3, 3] * lam_k6_x3) + (B_mat[4, 3] * lam_k6_x4) + (B_mat[5, 3] * lam_k6_x5) + (B_mat[6, 3] * lam_k6_x6) + (B_mat[7, 3] * lam_k6_x7) + (B_mat[8, 3] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u3 * g_mpc_k5_u3);
    u_mpc_k5_u3 := u_mpc_k5_u3 - (rMPC_PGD_Alpha * g_mpc_k5_u3);
    IF u_mpc_k5_u3 < u_min[3] THEN u_mpc_k5_u3 := u_min[3]; ELSIF u_mpc_k5_u3 > u_max[3] THEN u_mpc_k5_u3 := u_max[3]; END_IF;
    IF (u_mpc_k5_u3 - u_mpc_k4_u3) > du_max[3] THEN u_mpc_k5_u3 := u_mpc_k4_u3 + du_max[3]; ELSIF (u_mpc_k5_u3 - u_mpc_k4_u3) < (-du_max[3]) THEN u_mpc_k5_u3 := u_mpc_k4_u3 - du_max[3]; END_IF;
    g_mpc_k5_u4 := (2.0 * R_mpc[4] * u_mpc_k5_u4) + (2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4)) - 2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4) + (B_mat[1, 4] * lam_k6_x1) + (B_mat[2, 4] * lam_k6_x2) + (B_mat[3, 4] * lam_k6_x3) + (B_mat[4, 4] * lam_k6_x4) + (B_mat[5, 4] * lam_k6_x5) + (B_mat[6, 4] * lam_k6_x6) + (B_mat[7, 4] * lam_k6_x7) + (B_mat[8, 4] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u4 * g_mpc_k5_u4);
    u_mpc_k5_u4 := u_mpc_k5_u4 - (rMPC_PGD_Alpha * g_mpc_k5_u4);
    IF u_mpc_k5_u4 < u_min[4] THEN u_mpc_k5_u4 := u_min[4]; ELSIF u_mpc_k5_u4 > u_max[4] THEN u_mpc_k5_u4 := u_max[4]; END_IF;
    IF (u_mpc_k5_u4 - u_mpc_k4_u4) > du_max[4] THEN u_mpc_k5_u4 := u_mpc_k4_u4 + du_max[4]; ELSIF (u_mpc_k5_u4 - u_mpc_k4_u4) < (-du_max[4]) THEN u_mpc_k5_u4 := u_mpc_k4_u4 - du_max[4]; END_IF;
    g_mpc_k5_u5 := (2.0 * R_mpc[5] * u_mpc_k5_u5) + (2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5)) - 2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5) + (B_mat[1, 5] * lam_k6_x1) + (B_mat[2, 5] * lam_k6_x2) + (B_mat[3, 5] * lam_k6_x3) + (B_mat[4, 5] * lam_k6_x4) + (B_mat[5, 5] * lam_k6_x5) + (B_mat[6, 5] * lam_k6_x6) + (B_mat[7, 5] * lam_k6_x7) + (B_mat[8, 5] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u5 * g_mpc_k5_u5);
    u_mpc_k5_u5 := u_mpc_k5_u5 - (rMPC_PGD_Alpha * g_mpc_k5_u5);
    IF u_mpc_k5_u5 < u_min[5] THEN u_mpc_k5_u5 := u_min[5]; ELSIF u_mpc_k5_u5 > u_max[5] THEN u_mpc_k5_u5 := u_max[5]; END_IF;
    IF (u_mpc_k5_u5 - u_mpc_k4_u5) > du_max[5] THEN u_mpc_k5_u5 := u_mpc_k4_u5 + du_max[5]; ELSIF (u_mpc_k5_u5 - u_mpc_k4_u5) < (-du_max[5]) THEN u_mpc_k5_u5 := u_mpc_k4_u5 - du_max[5]; END_IF;
    g_mpc_k5_u6 := (2.0 * R_mpc[6] * u_mpc_k5_u6) + (2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6)) - 2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6) + (B_mat[1, 6] * lam_k6_x1) + (B_mat[2, 6] * lam_k6_x2) + (B_mat[3, 6] * lam_k6_x3) + (B_mat[4, 6] * lam_k6_x4) + (B_mat[5, 6] * lam_k6_x5) + (B_mat[6, 6] * lam_k6_x6) + (B_mat[7, 6] * lam_k6_x7) + (B_mat[8, 6] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u6 * g_mpc_k5_u6);
    u_mpc_k5_u6 := u_mpc_k5_u6 - (rMPC_PGD_Alpha * g_mpc_k5_u6);
    IF u_mpc_k5_u6 < u_min[6] THEN u_mpc_k5_u6 := u_min[6]; ELSIF u_mpc_k5_u6 > u_max[6] THEN u_mpc_k5_u6 := u_max[6]; END_IF;
    IF (u_mpc_k5_u6 - u_mpc_k4_u6) > du_max[6] THEN u_mpc_k5_u6 := u_mpc_k4_u6 + du_max[6]; ELSIF (u_mpc_k5_u6 - u_mpc_k4_u6) < (-du_max[6]) THEN u_mpc_k5_u6 := u_mpc_k4_u6 - du_max[6]; END_IF;
    g_mpc_k6_u1 := (2.0 * R_mpc[1] * u_mpc_k6_u1) + (2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1)) - 2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1) + (B_mat[1, 1] * lam_k7_x1) + (B_mat[2, 1] * lam_k7_x2) + (B_mat[3, 1] * lam_k7_x3) + (B_mat[4, 1] * lam_k7_x4) + (B_mat[5, 1] * lam_k7_x5) + (B_mat[6, 1] * lam_k7_x6) + (B_mat[7, 1] * lam_k7_x7) + (B_mat[8, 1] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u1 * g_mpc_k6_u1);
    u_mpc_k6_u1 := u_mpc_k6_u1 - (rMPC_PGD_Alpha * g_mpc_k6_u1);
    IF u_mpc_k6_u1 < u_min[1] THEN u_mpc_k6_u1 := u_min[1]; ELSIF u_mpc_k6_u1 > u_max[1] THEN u_mpc_k6_u1 := u_max[1]; END_IF;
    IF (u_mpc_k6_u1 - u_mpc_k5_u1) > du_max[1] THEN u_mpc_k6_u1 := u_mpc_k5_u1 + du_max[1]; ELSIF (u_mpc_k6_u1 - u_mpc_k5_u1) < (-du_max[1]) THEN u_mpc_k6_u1 := u_mpc_k5_u1 - du_max[1]; END_IF;
    g_mpc_k6_u2 := (2.0 * R_mpc[2] * u_mpc_k6_u2) + (2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2)) - 2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2) + (B_mat[1, 2] * lam_k7_x1) + (B_mat[2, 2] * lam_k7_x2) + (B_mat[3, 2] * lam_k7_x3) + (B_mat[4, 2] * lam_k7_x4) + (B_mat[5, 2] * lam_k7_x5) + (B_mat[6, 2] * lam_k7_x6) + (B_mat[7, 2] * lam_k7_x7) + (B_mat[8, 2] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u2 * g_mpc_k6_u2);
    u_mpc_k6_u2 := u_mpc_k6_u2 - (rMPC_PGD_Alpha * g_mpc_k6_u2);
    IF u_mpc_k6_u2 < u_min[2] THEN u_mpc_k6_u2 := u_min[2]; ELSIF u_mpc_k6_u2 > u_max[2] THEN u_mpc_k6_u2 := u_max[2]; END_IF;
    IF (u_mpc_k6_u2 - u_mpc_k5_u2) > du_max[2] THEN u_mpc_k6_u2 := u_mpc_k5_u2 + du_max[2]; ELSIF (u_mpc_k6_u2 - u_mpc_k5_u2) < (-du_max[2]) THEN u_mpc_k6_u2 := u_mpc_k5_u2 - du_max[2]; END_IF;
    g_mpc_k6_u3 := (2.0 * R_mpc[3] * u_mpc_k6_u3) + (2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3)) - 2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3) + (B_mat[1, 3] * lam_k7_x1) + (B_mat[2, 3] * lam_k7_x2) + (B_mat[3, 3] * lam_k7_x3) + (B_mat[4, 3] * lam_k7_x4) + (B_mat[5, 3] * lam_k7_x5) + (B_mat[6, 3] * lam_k7_x6) + (B_mat[7, 3] * lam_k7_x7) + (B_mat[8, 3] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u3 * g_mpc_k6_u3);
    u_mpc_k6_u3 := u_mpc_k6_u3 - (rMPC_PGD_Alpha * g_mpc_k6_u3);
    IF u_mpc_k6_u3 < u_min[3] THEN u_mpc_k6_u3 := u_min[3]; ELSIF u_mpc_k6_u3 > u_max[3] THEN u_mpc_k6_u3 := u_max[3]; END_IF;
    IF (u_mpc_k6_u3 - u_mpc_k5_u3) > du_max[3] THEN u_mpc_k6_u3 := u_mpc_k5_u3 + du_max[3]; ELSIF (u_mpc_k6_u3 - u_mpc_k5_u3) < (-du_max[3]) THEN u_mpc_k6_u3 := u_mpc_k5_u3 - du_max[3]; END_IF;
    g_mpc_k6_u4 := (2.0 * R_mpc[4] * u_mpc_k6_u4) + (2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4)) - 2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4) + (B_mat[1, 4] * lam_k7_x1) + (B_mat[2, 4] * lam_k7_x2) + (B_mat[3, 4] * lam_k7_x3) + (B_mat[4, 4] * lam_k7_x4) + (B_mat[5, 4] * lam_k7_x5) + (B_mat[6, 4] * lam_k7_x6) + (B_mat[7, 4] * lam_k7_x7) + (B_mat[8, 4] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u4 * g_mpc_k6_u4);
    u_mpc_k6_u4 := u_mpc_k6_u4 - (rMPC_PGD_Alpha * g_mpc_k6_u4);
    IF u_mpc_k6_u4 < u_min[4] THEN u_mpc_k6_u4 := u_min[4]; ELSIF u_mpc_k6_u4 > u_max[4] THEN u_mpc_k6_u4 := u_max[4]; END_IF;
    IF (u_mpc_k6_u4 - u_mpc_k5_u4) > du_max[4] THEN u_mpc_k6_u4 := u_mpc_k5_u4 + du_max[4]; ELSIF (u_mpc_k6_u4 - u_mpc_k5_u4) < (-du_max[4]) THEN u_mpc_k6_u4 := u_mpc_k5_u4 - du_max[4]; END_IF;
    g_mpc_k6_u5 := (2.0 * R_mpc[5] * u_mpc_k6_u5) + (2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5)) - 2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5) + (B_mat[1, 5] * lam_k7_x1) + (B_mat[2, 5] * lam_k7_x2) + (B_mat[3, 5] * lam_k7_x3) + (B_mat[4, 5] * lam_k7_x4) + (B_mat[5, 5] * lam_k7_x5) + (B_mat[6, 5] * lam_k7_x6) + (B_mat[7, 5] * lam_k7_x7) + (B_mat[8, 5] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u5 * g_mpc_k6_u5);
    u_mpc_k6_u5 := u_mpc_k6_u5 - (rMPC_PGD_Alpha * g_mpc_k6_u5);
    IF u_mpc_k6_u5 < u_min[5] THEN u_mpc_k6_u5 := u_min[5]; ELSIF u_mpc_k6_u5 > u_max[5] THEN u_mpc_k6_u5 := u_max[5]; END_IF;
    IF (u_mpc_k6_u5 - u_mpc_k5_u5) > du_max[5] THEN u_mpc_k6_u5 := u_mpc_k5_u5 + du_max[5]; ELSIF (u_mpc_k6_u5 - u_mpc_k5_u5) < (-du_max[5]) THEN u_mpc_k6_u5 := u_mpc_k5_u5 - du_max[5]; END_IF;
    g_mpc_k6_u6 := (2.0 * R_mpc[6] * u_mpc_k6_u6) + (2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6)) - 2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6) + (B_mat[1, 6] * lam_k7_x1) + (B_mat[2, 6] * lam_k7_x2) + (B_mat[3, 6] * lam_k7_x3) + (B_mat[4, 6] * lam_k7_x4) + (B_mat[5, 6] * lam_k7_x5) + (B_mat[6, 6] * lam_k7_x6) + (B_mat[7, 6] * lam_k7_x7) + (B_mat[8, 6] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u6 * g_mpc_k6_u6);
    u_mpc_k6_u6 := u_mpc_k6_u6 - (rMPC_PGD_Alpha * g_mpc_k6_u6);
    IF u_mpc_k6_u6 < u_min[6] THEN u_mpc_k6_u6 := u_min[6]; ELSIF u_mpc_k6_u6 > u_max[6] THEN u_mpc_k6_u6 := u_max[6]; END_IF;
    IF (u_mpc_k6_u6 - u_mpc_k5_u6) > du_max[6] THEN u_mpc_k6_u6 := u_mpc_k5_u6 + du_max[6]; ELSIF (u_mpc_k6_u6 - u_mpc_k5_u6) < (-du_max[6]) THEN u_mpc_k6_u6 := u_mpc_k5_u6 - du_max[6]; END_IF;
    g_mpc_k7_u1 := (2.0 * R_mpc[1] * u_mpc_k7_u1) + (2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1)) + (B_mat[1, 1] * lam_k8_x1) + (B_mat[2, 1] * lam_k8_x2) + (B_mat[3, 1] * lam_k8_x3) + (B_mat[4, 1] * lam_k8_x4) + (B_mat[5, 1] * lam_k8_x5) + (B_mat[6, 1] * lam_k8_x6) + (B_mat[7, 1] * lam_k8_x7) + (B_mat[8, 1] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u1 * g_mpc_k7_u1);
    u_mpc_k7_u1 := u_mpc_k7_u1 - (rMPC_PGD_Alpha * g_mpc_k7_u1);
    IF u_mpc_k7_u1 < u_min[1] THEN u_mpc_k7_u1 := u_min[1]; ELSIF u_mpc_k7_u1 > u_max[1] THEN u_mpc_k7_u1 := u_max[1]; END_IF;
    IF (u_mpc_k7_u1 - u_mpc_k6_u1) > du_max[1] THEN u_mpc_k7_u1 := u_mpc_k6_u1 + du_max[1]; ELSIF (u_mpc_k7_u1 - u_mpc_k6_u1) < (-du_max[1]) THEN u_mpc_k7_u1 := u_mpc_k6_u1 - du_max[1]; END_IF;
    g_mpc_k7_u2 := (2.0 * R_mpc[2] * u_mpc_k7_u2) + (2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2)) + (B_mat[1, 2] * lam_k8_x1) + (B_mat[2, 2] * lam_k8_x2) + (B_mat[3, 2] * lam_k8_x3) + (B_mat[4, 2] * lam_k8_x4) + (B_mat[5, 2] * lam_k8_x5) + (B_mat[6, 2] * lam_k8_x6) + (B_mat[7, 2] * lam_k8_x7) + (B_mat[8, 2] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u2 * g_mpc_k7_u2);
    u_mpc_k7_u2 := u_mpc_k7_u2 - (rMPC_PGD_Alpha * g_mpc_k7_u2);
    IF u_mpc_k7_u2 < u_min[2] THEN u_mpc_k7_u2 := u_min[2]; ELSIF u_mpc_k7_u2 > u_max[2] THEN u_mpc_k7_u2 := u_max[2]; END_IF;
    IF (u_mpc_k7_u2 - u_mpc_k6_u2) > du_max[2] THEN u_mpc_k7_u2 := u_mpc_k6_u2 + du_max[2]; ELSIF (u_mpc_k7_u2 - u_mpc_k6_u2) < (-du_max[2]) THEN u_mpc_k7_u2 := u_mpc_k6_u2 - du_max[2]; END_IF;
    g_mpc_k7_u3 := (2.0 * R_mpc[3] * u_mpc_k7_u3) + (2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3)) + (B_mat[1, 3] * lam_k8_x1) + (B_mat[2, 3] * lam_k8_x2) + (B_mat[3, 3] * lam_k8_x3) + (B_mat[4, 3] * lam_k8_x4) + (B_mat[5, 3] * lam_k8_x5) + (B_mat[6, 3] * lam_k8_x6) + (B_mat[7, 3] * lam_k8_x7) + (B_mat[8, 3] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u3 * g_mpc_k7_u3);
    u_mpc_k7_u3 := u_mpc_k7_u3 - (rMPC_PGD_Alpha * g_mpc_k7_u3);
    IF u_mpc_k7_u3 < u_min[3] THEN u_mpc_k7_u3 := u_min[3]; ELSIF u_mpc_k7_u3 > u_max[3] THEN u_mpc_k7_u3 := u_max[3]; END_IF;
    IF (u_mpc_k7_u3 - u_mpc_k6_u3) > du_max[3] THEN u_mpc_k7_u3 := u_mpc_k6_u3 + du_max[3]; ELSIF (u_mpc_k7_u3 - u_mpc_k6_u3) < (-du_max[3]) THEN u_mpc_k7_u3 := u_mpc_k6_u3 - du_max[3]; END_IF;
    g_mpc_k7_u4 := (2.0 * R_mpc[4] * u_mpc_k7_u4) + (2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4)) + (B_mat[1, 4] * lam_k8_x1) + (B_mat[2, 4] * lam_k8_x2) + (B_mat[3, 4] * lam_k8_x3) + (B_mat[4, 4] * lam_k8_x4) + (B_mat[5, 4] * lam_k8_x5) + (B_mat[6, 4] * lam_k8_x6) + (B_mat[7, 4] * lam_k8_x7) + (B_mat[8, 4] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u4 * g_mpc_k7_u4);
    u_mpc_k7_u4 := u_mpc_k7_u4 - (rMPC_PGD_Alpha * g_mpc_k7_u4);
    IF u_mpc_k7_u4 < u_min[4] THEN u_mpc_k7_u4 := u_min[4]; ELSIF u_mpc_k7_u4 > u_max[4] THEN u_mpc_k7_u4 := u_max[4]; END_IF;
    IF (u_mpc_k7_u4 - u_mpc_k6_u4) > du_max[4] THEN u_mpc_k7_u4 := u_mpc_k6_u4 + du_max[4]; ELSIF (u_mpc_k7_u4 - u_mpc_k6_u4) < (-du_max[4]) THEN u_mpc_k7_u4 := u_mpc_k6_u4 - du_max[4]; END_IF;
    g_mpc_k7_u5 := (2.0 * R_mpc[5] * u_mpc_k7_u5) + (2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5)) + (B_mat[1, 5] * lam_k8_x1) + (B_mat[2, 5] * lam_k8_x2) + (B_mat[3, 5] * lam_k8_x3) + (B_mat[4, 5] * lam_k8_x4) + (B_mat[5, 5] * lam_k8_x5) + (B_mat[6, 5] * lam_k8_x6) + (B_mat[7, 5] * lam_k8_x7) + (B_mat[8, 5] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u5 * g_mpc_k7_u5);
    u_mpc_k7_u5 := u_mpc_k7_u5 - (rMPC_PGD_Alpha * g_mpc_k7_u5);
    IF u_mpc_k7_u5 < u_min[5] THEN u_mpc_k7_u5 := u_min[5]; ELSIF u_mpc_k7_u5 > u_max[5] THEN u_mpc_k7_u5 := u_max[5]; END_IF;
    IF (u_mpc_k7_u5 - u_mpc_k6_u5) > du_max[5] THEN u_mpc_k7_u5 := u_mpc_k6_u5 + du_max[5]; ELSIF (u_mpc_k7_u5 - u_mpc_k6_u5) < (-du_max[5]) THEN u_mpc_k7_u5 := u_mpc_k6_u5 - du_max[5]; END_IF;
    g_mpc_k7_u6 := (2.0 * R_mpc[6] * u_mpc_k7_u6) + (2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6)) + (B_mat[1, 6] * lam_k8_x1) + (B_mat[2, 6] * lam_k8_x2) + (B_mat[3, 6] * lam_k8_x3) + (B_mat[4, 6] * lam_k8_x4) + (B_mat[5, 6] * lam_k8_x5) + (B_mat[6, 6] * lam_k8_x6) + (B_mat[7, 6] * lam_k8_x7) + (B_mat[8, 6] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u6 * g_mpc_k7_u6);
    u_mpc_k7_u6 := u_mpc_k7_u6 - (rMPC_PGD_Alpha * g_mpc_k7_u6);
    IF u_mpc_k7_u6 < u_min[6] THEN u_mpc_k7_u6 := u_min[6]; ELSIF u_mpc_k7_u6 > u_max[6] THEN u_mpc_k7_u6 := u_max[6]; END_IF;
    IF (u_mpc_k7_u6 - u_mpc_k6_u6) > du_max[6] THEN u_mpc_k7_u6 := u_mpc_k6_u6 + du_max[6]; ELSIF (u_mpc_k7_u6 - u_mpc_k6_u6) < (-du_max[6]) THEN u_mpc_k7_u6 := u_mpc_k6_u6 - du_max[6]; END_IF;

    (* ------------------------------------------------------------------------ *)
    (* MPC PGD ITERATION 2 OF 3: FORWARD ROLLOUT, COST, ADJOINT & PROJECTION    *)
    (* ------------------------------------------------------------------------ *)
    (* Step 2.1: Unrolled Forward Prediction Rollout k = 1 .. 8 *)
    x_mpc_k1_x1 := (A_mat[1, 1] * x_hat[1]) + (A_mat[1, 2] * x_hat[2]) + (A_mat[1, 3] * x_hat[3]) + (A_mat[1, 4] * x_hat[4]) + (A_mat[1, 5] * x_hat[5]) + (A_mat[1, 6] * x_hat[6]) + (A_mat[1, 7] * x_hat[7]) + (A_mat[1, 8] * x_hat[8]) + (B_mat[1, 1] * u_mpc_k0_u1) + (B_mat[1, 2] * u_mpc_k0_u2) + (B_mat[1, 3] * u_mpc_k0_u3) + (B_mat[1, 4] * u_mpc_k0_u4) + (B_mat[1, 5] * u_mpc_k0_u5) + (B_mat[1, 6] * u_mpc_k0_u6);
    x_mpc_k1_x2 := (A_mat[2, 1] * x_hat[1]) + (A_mat[2, 2] * x_hat[2]) + (A_mat[2, 3] * x_hat[3]) + (A_mat[2, 4] * x_hat[4]) + (A_mat[2, 5] * x_hat[5]) + (A_mat[2, 6] * x_hat[6]) + (A_mat[2, 7] * x_hat[7]) + (A_mat[2, 8] * x_hat[8]) + (B_mat[2, 1] * u_mpc_k0_u1) + (B_mat[2, 2] * u_mpc_k0_u2) + (B_mat[2, 3] * u_mpc_k0_u3) + (B_mat[2, 4] * u_mpc_k0_u4) + (B_mat[2, 5] * u_mpc_k0_u5) + (B_mat[2, 6] * u_mpc_k0_u6);
    x_mpc_k1_x3 := (A_mat[3, 1] * x_hat[1]) + (A_mat[3, 2] * x_hat[2]) + (A_mat[3, 3] * x_hat[3]) + (A_mat[3, 4] * x_hat[4]) + (A_mat[3, 5] * x_hat[5]) + (A_mat[3, 6] * x_hat[6]) + (A_mat[3, 7] * x_hat[7]) + (A_mat[3, 8] * x_hat[8]) + (B_mat[3, 1] * u_mpc_k0_u1) + (B_mat[3, 2] * u_mpc_k0_u2) + (B_mat[3, 3] * u_mpc_k0_u3) + (B_mat[3, 4] * u_mpc_k0_u4) + (B_mat[3, 5] * u_mpc_k0_u5) + (B_mat[3, 6] * u_mpc_k0_u6);
    x_mpc_k1_x4 := (A_mat[4, 1] * x_hat[1]) + (A_mat[4, 2] * x_hat[2]) + (A_mat[4, 3] * x_hat[3]) + (A_mat[4, 4] * x_hat[4]) + (A_mat[4, 5] * x_hat[5]) + (A_mat[4, 6] * x_hat[6]) + (A_mat[4, 7] * x_hat[7]) + (A_mat[4, 8] * x_hat[8]) + (B_mat[4, 1] * u_mpc_k0_u1) + (B_mat[4, 2] * u_mpc_k0_u2) + (B_mat[4, 3] * u_mpc_k0_u3) + (B_mat[4, 4] * u_mpc_k0_u4) + (B_mat[4, 5] * u_mpc_k0_u5) + (B_mat[4, 6] * u_mpc_k0_u6);
    x_mpc_k1_x5 := (A_mat[5, 1] * x_hat[1]) + (A_mat[5, 2] * x_hat[2]) + (A_mat[5, 3] * x_hat[3]) + (A_mat[5, 4] * x_hat[4]) + (A_mat[5, 5] * x_hat[5]) + (A_mat[5, 6] * x_hat[6]) + (A_mat[5, 7] * x_hat[7]) + (A_mat[5, 8] * x_hat[8]) + (B_mat[5, 1] * u_mpc_k0_u1) + (B_mat[5, 2] * u_mpc_k0_u2) + (B_mat[5, 3] * u_mpc_k0_u3) + (B_mat[5, 4] * u_mpc_k0_u4) + (B_mat[5, 5] * u_mpc_k0_u5) + (B_mat[5, 6] * u_mpc_k0_u6);
    x_mpc_k1_x6 := (A_mat[6, 1] * x_hat[1]) + (A_mat[6, 2] * x_hat[2]) + (A_mat[6, 3] * x_hat[3]) + (A_mat[6, 4] * x_hat[4]) + (A_mat[6, 5] * x_hat[5]) + (A_mat[6, 6] * x_hat[6]) + (A_mat[6, 7] * x_hat[7]) + (A_mat[6, 8] * x_hat[8]) + (B_mat[6, 1] * u_mpc_k0_u1) + (B_mat[6, 2] * u_mpc_k0_u2) + (B_mat[6, 3] * u_mpc_k0_u3) + (B_mat[6, 4] * u_mpc_k0_u4) + (B_mat[6, 5] * u_mpc_k0_u5) + (B_mat[6, 6] * u_mpc_k0_u6);
    x_mpc_k1_x7 := (A_mat[7, 1] * x_hat[1]) + (A_mat[7, 2] * x_hat[2]) + (A_mat[7, 3] * x_hat[3]) + (A_mat[7, 4] * x_hat[4]) + (A_mat[7, 5] * x_hat[5]) + (A_mat[7, 6] * x_hat[6]) + (A_mat[7, 7] * x_hat[7]) + (A_mat[7, 8] * x_hat[8]) + (B_mat[7, 1] * u_mpc_k0_u1) + (B_mat[7, 2] * u_mpc_k0_u2) + (B_mat[7, 3] * u_mpc_k0_u3) + (B_mat[7, 4] * u_mpc_k0_u4) + (B_mat[7, 5] * u_mpc_k0_u5) + (B_mat[7, 6] * u_mpc_k0_u6);
    x_mpc_k1_x8 := (A_mat[8, 1] * x_hat[1]) + (A_mat[8, 2] * x_hat[2]) + (A_mat[8, 3] * x_hat[3]) + (A_mat[8, 4] * x_hat[4]) + (A_mat[8, 5] * x_hat[5]) + (A_mat[8, 6] * x_hat[6]) + (A_mat[8, 7] * x_hat[7]) + (A_mat[8, 8] * x_hat[8]) + (B_mat[8, 1] * u_mpc_k0_u1) + (B_mat[8, 2] * u_mpc_k0_u2) + (B_mat[8, 3] * u_mpc_k0_u3) + (B_mat[8, 4] * u_mpc_k0_u4) + (B_mat[8, 5] * u_mpc_k0_u5) + (B_mat[8, 6] * u_mpc_k0_u6);
    x_mpc_k2_x1 := (A_mat[1, 1] * x_mpc_k1_x1) + (A_mat[1, 2] * x_mpc_k1_x2) + (A_mat[1, 3] * x_mpc_k1_x3) + (A_mat[1, 4] * x_mpc_k1_x4) + (A_mat[1, 5] * x_mpc_k1_x5) + (A_mat[1, 6] * x_mpc_k1_x6) + (A_mat[1, 7] * x_mpc_k1_x7) + (A_mat[1, 8] * x_mpc_k1_x8) + (B_mat[1, 1] * u_mpc_k1_u1) + (B_mat[1, 2] * u_mpc_k1_u2) + (B_mat[1, 3] * u_mpc_k1_u3) + (B_mat[1, 4] * u_mpc_k1_u4) + (B_mat[1, 5] * u_mpc_k1_u5) + (B_mat[1, 6] * u_mpc_k1_u6);
    x_mpc_k2_x2 := (A_mat[2, 1] * x_mpc_k1_x1) + (A_mat[2, 2] * x_mpc_k1_x2) + (A_mat[2, 3] * x_mpc_k1_x3) + (A_mat[2, 4] * x_mpc_k1_x4) + (A_mat[2, 5] * x_mpc_k1_x5) + (A_mat[2, 6] * x_mpc_k1_x6) + (A_mat[2, 7] * x_mpc_k1_x7) + (A_mat[2, 8] * x_mpc_k1_x8) + (B_mat[2, 1] * u_mpc_k1_u1) + (B_mat[2, 2] * u_mpc_k1_u2) + (B_mat[2, 3] * u_mpc_k1_u3) + (B_mat[2, 4] * u_mpc_k1_u4) + (B_mat[2, 5] * u_mpc_k1_u5) + (B_mat[2, 6] * u_mpc_k1_u6);
    x_mpc_k2_x3 := (A_mat[3, 1] * x_mpc_k1_x1) + (A_mat[3, 2] * x_mpc_k1_x2) + (A_mat[3, 3] * x_mpc_k1_x3) + (A_mat[3, 4] * x_mpc_k1_x4) + (A_mat[3, 5] * x_mpc_k1_x5) + (A_mat[3, 6] * x_mpc_k1_x6) + (A_mat[3, 7] * x_mpc_k1_x7) + (A_mat[3, 8] * x_mpc_k1_x8) + (B_mat[3, 1] * u_mpc_k1_u1) + (B_mat[3, 2] * u_mpc_k1_u2) + (B_mat[3, 3] * u_mpc_k1_u3) + (B_mat[3, 4] * u_mpc_k1_u4) + (B_mat[3, 5] * u_mpc_k1_u5) + (B_mat[3, 6] * u_mpc_k1_u6);
    x_mpc_k2_x4 := (A_mat[4, 1] * x_mpc_k1_x1) + (A_mat[4, 2] * x_mpc_k1_x2) + (A_mat[4, 3] * x_mpc_k1_x3) + (A_mat[4, 4] * x_mpc_k1_x4) + (A_mat[4, 5] * x_mpc_k1_x5) + (A_mat[4, 6] * x_mpc_k1_x6) + (A_mat[4, 7] * x_mpc_k1_x7) + (A_mat[4, 8] * x_mpc_k1_x8) + (B_mat[4, 1] * u_mpc_k1_u1) + (B_mat[4, 2] * u_mpc_k1_u2) + (B_mat[4, 3] * u_mpc_k1_u3) + (B_mat[4, 4] * u_mpc_k1_u4) + (B_mat[4, 5] * u_mpc_k1_u5) + (B_mat[4, 6] * u_mpc_k1_u6);
    x_mpc_k2_x5 := (A_mat[5, 1] * x_mpc_k1_x1) + (A_mat[5, 2] * x_mpc_k1_x2) + (A_mat[5, 3] * x_mpc_k1_x3) + (A_mat[5, 4] * x_mpc_k1_x4) + (A_mat[5, 5] * x_mpc_k1_x5) + (A_mat[5, 6] * x_mpc_k1_x6) + (A_mat[5, 7] * x_mpc_k1_x7) + (A_mat[5, 8] * x_mpc_k1_x8) + (B_mat[5, 1] * u_mpc_k1_u1) + (B_mat[5, 2] * u_mpc_k1_u2) + (B_mat[5, 3] * u_mpc_k1_u3) + (B_mat[5, 4] * u_mpc_k1_u4) + (B_mat[5, 5] * u_mpc_k1_u5) + (B_mat[5, 6] * u_mpc_k1_u6);
    x_mpc_k2_x6 := (A_mat[6, 1] * x_mpc_k1_x1) + (A_mat[6, 2] * x_mpc_k1_x2) + (A_mat[6, 3] * x_mpc_k1_x3) + (A_mat[6, 4] * x_mpc_k1_x4) + (A_mat[6, 5] * x_mpc_k1_x5) + (A_mat[6, 6] * x_mpc_k1_x6) + (A_mat[6, 7] * x_mpc_k1_x7) + (A_mat[6, 8] * x_mpc_k1_x8) + (B_mat[6, 1] * u_mpc_k1_u1) + (B_mat[6, 2] * u_mpc_k1_u2) + (B_mat[6, 3] * u_mpc_k1_u3) + (B_mat[6, 4] * u_mpc_k1_u4) + (B_mat[6, 5] * u_mpc_k1_u5) + (B_mat[6, 6] * u_mpc_k1_u6);
    x_mpc_k2_x7 := (A_mat[7, 1] * x_mpc_k1_x1) + (A_mat[7, 2] * x_mpc_k1_x2) + (A_mat[7, 3] * x_mpc_k1_x3) + (A_mat[7, 4] * x_mpc_k1_x4) + (A_mat[7, 5] * x_mpc_k1_x5) + (A_mat[7, 6] * x_mpc_k1_x6) + (A_mat[7, 7] * x_mpc_k1_x7) + (A_mat[7, 8] * x_mpc_k1_x8) + (B_mat[7, 1] * u_mpc_k1_u1) + (B_mat[7, 2] * u_mpc_k1_u2) + (B_mat[7, 3] * u_mpc_k1_u3) + (B_mat[7, 4] * u_mpc_k1_u4) + (B_mat[7, 5] * u_mpc_k1_u5) + (B_mat[7, 6] * u_mpc_k1_u6);
    x_mpc_k2_x8 := (A_mat[8, 1] * x_mpc_k1_x1) + (A_mat[8, 2] * x_mpc_k1_x2) + (A_mat[8, 3] * x_mpc_k1_x3) + (A_mat[8, 4] * x_mpc_k1_x4) + (A_mat[8, 5] * x_mpc_k1_x5) + (A_mat[8, 6] * x_mpc_k1_x6) + (A_mat[8, 7] * x_mpc_k1_x7) + (A_mat[8, 8] * x_mpc_k1_x8) + (B_mat[8, 1] * u_mpc_k1_u1) + (B_mat[8, 2] * u_mpc_k1_u2) + (B_mat[8, 3] * u_mpc_k1_u3) + (B_mat[8, 4] * u_mpc_k1_u4) + (B_mat[8, 5] * u_mpc_k1_u5) + (B_mat[8, 6] * u_mpc_k1_u6);
    x_mpc_k3_x1 := (A_mat[1, 1] * x_mpc_k2_x1) + (A_mat[1, 2] * x_mpc_k2_x2) + (A_mat[1, 3] * x_mpc_k2_x3) + (A_mat[1, 4] * x_mpc_k2_x4) + (A_mat[1, 5] * x_mpc_k2_x5) + (A_mat[1, 6] * x_mpc_k2_x6) + (A_mat[1, 7] * x_mpc_k2_x7) + (A_mat[1, 8] * x_mpc_k2_x8) + (B_mat[1, 1] * u_mpc_k2_u1) + (B_mat[1, 2] * u_mpc_k2_u2) + (B_mat[1, 3] * u_mpc_k2_u3) + (B_mat[1, 4] * u_mpc_k2_u4) + (B_mat[1, 5] * u_mpc_k2_u5) + (B_mat[1, 6] * u_mpc_k2_u6);
    x_mpc_k3_x2 := (A_mat[2, 1] * x_mpc_k2_x1) + (A_mat[2, 2] * x_mpc_k2_x2) + (A_mat[2, 3] * x_mpc_k2_x3) + (A_mat[2, 4] * x_mpc_k2_x4) + (A_mat[2, 5] * x_mpc_k2_x5) + (A_mat[2, 6] * x_mpc_k2_x6) + (A_mat[2, 7] * x_mpc_k2_x7) + (A_mat[2, 8] * x_mpc_k2_x8) + (B_mat[2, 1] * u_mpc_k2_u1) + (B_mat[2, 2] * u_mpc_k2_u2) + (B_mat[2, 3] * u_mpc_k2_u3) + (B_mat[2, 4] * u_mpc_k2_u4) + (B_mat[2, 5] * u_mpc_k2_u5) + (B_mat[2, 6] * u_mpc_k2_u6);
    x_mpc_k3_x3 := (A_mat[3, 1] * x_mpc_k2_x1) + (A_mat[3, 2] * x_mpc_k2_x2) + (A_mat[3, 3] * x_mpc_k2_x3) + (A_mat[3, 4] * x_mpc_k2_x4) + (A_mat[3, 5] * x_mpc_k2_x5) + (A_mat[3, 6] * x_mpc_k2_x6) + (A_mat[3, 7] * x_mpc_k2_x7) + (A_mat[3, 8] * x_mpc_k2_x8) + (B_mat[3, 1] * u_mpc_k2_u1) + (B_mat[3, 2] * u_mpc_k2_u2) + (B_mat[3, 3] * u_mpc_k2_u3) + (B_mat[3, 4] * u_mpc_k2_u4) + (B_mat[3, 5] * u_mpc_k2_u5) + (B_mat[3, 6] * u_mpc_k2_u6);
    x_mpc_k3_x4 := (A_mat[4, 1] * x_mpc_k2_x1) + (A_mat[4, 2] * x_mpc_k2_x2) + (A_mat[4, 3] * x_mpc_k2_x3) + (A_mat[4, 4] * x_mpc_k2_x4) + (A_mat[4, 5] * x_mpc_k2_x5) + (A_mat[4, 6] * x_mpc_k2_x6) + (A_mat[4, 7] * x_mpc_k2_x7) + (A_mat[4, 8] * x_mpc_k2_x8) + (B_mat[4, 1] * u_mpc_k2_u1) + (B_mat[4, 2] * u_mpc_k2_u2) + (B_mat[4, 3] * u_mpc_k2_u3) + (B_mat[4, 4] * u_mpc_k2_u4) + (B_mat[4, 5] * u_mpc_k2_u5) + (B_mat[4, 6] * u_mpc_k2_u6);
    x_mpc_k3_x5 := (A_mat[5, 1] * x_mpc_k2_x1) + (A_mat[5, 2] * x_mpc_k2_x2) + (A_mat[5, 3] * x_mpc_k2_x3) + (A_mat[5, 4] * x_mpc_k2_x4) + (A_mat[5, 5] * x_mpc_k2_x5) + (A_mat[5, 6] * x_mpc_k2_x6) + (A_mat[5, 7] * x_mpc_k2_x7) + (A_mat[5, 8] * x_mpc_k2_x8) + (B_mat[5, 1] * u_mpc_k2_u1) + (B_mat[5, 2] * u_mpc_k2_u2) + (B_mat[5, 3] * u_mpc_k2_u3) + (B_mat[5, 4] * u_mpc_k2_u4) + (B_mat[5, 5] * u_mpc_k2_u5) + (B_mat[5, 6] * u_mpc_k2_u6);
    x_mpc_k3_x6 := (A_mat[6, 1] * x_mpc_k2_x1) + (A_mat[6, 2] * x_mpc_k2_x2) + (A_mat[6, 3] * x_mpc_k2_x3) + (A_mat[6, 4] * x_mpc_k2_x4) + (A_mat[6, 5] * x_mpc_k2_x5) + (A_mat[6, 6] * x_mpc_k2_x6) + (A_mat[6, 7] * x_mpc_k2_x7) + (A_mat[6, 8] * x_mpc_k2_x8) + (B_mat[6, 1] * u_mpc_k2_u1) + (B_mat[6, 2] * u_mpc_k2_u2) + (B_mat[6, 3] * u_mpc_k2_u3) + (B_mat[6, 4] * u_mpc_k2_u4) + (B_mat[6, 5] * u_mpc_k2_u5) + (B_mat[6, 6] * u_mpc_k2_u6);
    x_mpc_k3_x7 := (A_mat[7, 1] * x_mpc_k2_x1) + (A_mat[7, 2] * x_mpc_k2_x2) + (A_mat[7, 3] * x_mpc_k2_x3) + (A_mat[7, 4] * x_mpc_k2_x4) + (A_mat[7, 5] * x_mpc_k2_x5) + (A_mat[7, 6] * x_mpc_k2_x6) + (A_mat[7, 7] * x_mpc_k2_x7) + (A_mat[7, 8] * x_mpc_k2_x8) + (B_mat[7, 1] * u_mpc_k2_u1) + (B_mat[7, 2] * u_mpc_k2_u2) + (B_mat[7, 3] * u_mpc_k2_u3) + (B_mat[7, 4] * u_mpc_k2_u4) + (B_mat[7, 5] * u_mpc_k2_u5) + (B_mat[7, 6] * u_mpc_k2_u6);
    x_mpc_k3_x8 := (A_mat[8, 1] * x_mpc_k2_x1) + (A_mat[8, 2] * x_mpc_k2_x2) + (A_mat[8, 3] * x_mpc_k2_x3) + (A_mat[8, 4] * x_mpc_k2_x4) + (A_mat[8, 5] * x_mpc_k2_x5) + (A_mat[8, 6] * x_mpc_k2_x6) + (A_mat[8, 7] * x_mpc_k2_x7) + (A_mat[8, 8] * x_mpc_k2_x8) + (B_mat[8, 1] * u_mpc_k2_u1) + (B_mat[8, 2] * u_mpc_k2_u2) + (B_mat[8, 3] * u_mpc_k2_u3) + (B_mat[8, 4] * u_mpc_k2_u4) + (B_mat[8, 5] * u_mpc_k2_u5) + (B_mat[8, 6] * u_mpc_k2_u6);
    x_mpc_k4_x1 := (A_mat[1, 1] * x_mpc_k3_x1) + (A_mat[1, 2] * x_mpc_k3_x2) + (A_mat[1, 3] * x_mpc_k3_x3) + (A_mat[1, 4] * x_mpc_k3_x4) + (A_mat[1, 5] * x_mpc_k3_x5) + (A_mat[1, 6] * x_mpc_k3_x6) + (A_mat[1, 7] * x_mpc_k3_x7) + (A_mat[1, 8] * x_mpc_k3_x8) + (B_mat[1, 1] * u_mpc_k3_u1) + (B_mat[1, 2] * u_mpc_k3_u2) + (B_mat[1, 3] * u_mpc_k3_u3) + (B_mat[1, 4] * u_mpc_k3_u4) + (B_mat[1, 5] * u_mpc_k3_u5) + (B_mat[1, 6] * u_mpc_k3_u6);
    x_mpc_k4_x2 := (A_mat[2, 1] * x_mpc_k3_x1) + (A_mat[2, 2] * x_mpc_k3_x2) + (A_mat[2, 3] * x_mpc_k3_x3) + (A_mat[2, 4] * x_mpc_k3_x4) + (A_mat[2, 5] * x_mpc_k3_x5) + (A_mat[2, 6] * x_mpc_k3_x6) + (A_mat[2, 7] * x_mpc_k3_x7) + (A_mat[2, 8] * x_mpc_k3_x8) + (B_mat[2, 1] * u_mpc_k3_u1) + (B_mat[2, 2] * u_mpc_k3_u2) + (B_mat[2, 3] * u_mpc_k3_u3) + (B_mat[2, 4] * u_mpc_k3_u4) + (B_mat[2, 5] * u_mpc_k3_u5) + (B_mat[2, 6] * u_mpc_k3_u6);
    x_mpc_k4_x3 := (A_mat[3, 1] * x_mpc_k3_x1) + (A_mat[3, 2] * x_mpc_k3_x2) + (A_mat[3, 3] * x_mpc_k3_x3) + (A_mat[3, 4] * x_mpc_k3_x4) + (A_mat[3, 5] * x_mpc_k3_x5) + (A_mat[3, 6] * x_mpc_k3_x6) + (A_mat[3, 7] * x_mpc_k3_x7) + (A_mat[3, 8] * x_mpc_k3_x8) + (B_mat[3, 1] * u_mpc_k3_u1) + (B_mat[3, 2] * u_mpc_k3_u2) + (B_mat[3, 3] * u_mpc_k3_u3) + (B_mat[3, 4] * u_mpc_k3_u4) + (B_mat[3, 5] * u_mpc_k3_u5) + (B_mat[3, 6] * u_mpc_k3_u6);
    x_mpc_k4_x4 := (A_mat[4, 1] * x_mpc_k3_x1) + (A_mat[4, 2] * x_mpc_k3_x2) + (A_mat[4, 3] * x_mpc_k3_x3) + (A_mat[4, 4] * x_mpc_k3_x4) + (A_mat[4, 5] * x_mpc_k3_x5) + (A_mat[4, 6] * x_mpc_k3_x6) + (A_mat[4, 7] * x_mpc_k3_x7) + (A_mat[4, 8] * x_mpc_k3_x8) + (B_mat[4, 1] * u_mpc_k3_u1) + (B_mat[4, 2] * u_mpc_k3_u2) + (B_mat[4, 3] * u_mpc_k3_u3) + (B_mat[4, 4] * u_mpc_k3_u4) + (B_mat[4, 5] * u_mpc_k3_u5) + (B_mat[4, 6] * u_mpc_k3_u6);
    x_mpc_k4_x5 := (A_mat[5, 1] * x_mpc_k3_x1) + (A_mat[5, 2] * x_mpc_k3_x2) + (A_mat[5, 3] * x_mpc_k3_x3) + (A_mat[5, 4] * x_mpc_k3_x4) + (A_mat[5, 5] * x_mpc_k3_x5) + (A_mat[5, 6] * x_mpc_k3_x6) + (A_mat[5, 7] * x_mpc_k3_x7) + (A_mat[5, 8] * x_mpc_k3_x8) + (B_mat[5, 1] * u_mpc_k3_u1) + (B_mat[5, 2] * u_mpc_k3_u2) + (B_mat[5, 3] * u_mpc_k3_u3) + (B_mat[5, 4] * u_mpc_k3_u4) + (B_mat[5, 5] * u_mpc_k3_u5) + (B_mat[5, 6] * u_mpc_k3_u6);
    x_mpc_k4_x6 := (A_mat[6, 1] * x_mpc_k3_x1) + (A_mat[6, 2] * x_mpc_k3_x2) + (A_mat[6, 3] * x_mpc_k3_x3) + (A_mat[6, 4] * x_mpc_k3_x4) + (A_mat[6, 5] * x_mpc_k3_x5) + (A_mat[6, 6] * x_mpc_k3_x6) + (A_mat[6, 7] * x_mpc_k3_x7) + (A_mat[6, 8] * x_mpc_k3_x8) + (B_mat[6, 1] * u_mpc_k3_u1) + (B_mat[6, 2] * u_mpc_k3_u2) + (B_mat[6, 3] * u_mpc_k3_u3) + (B_mat[6, 4] * u_mpc_k3_u4) + (B_mat[6, 5] * u_mpc_k3_u5) + (B_mat[6, 6] * u_mpc_k3_u6);
    x_mpc_k4_x7 := (A_mat[7, 1] * x_mpc_k3_x1) + (A_mat[7, 2] * x_mpc_k3_x2) + (A_mat[7, 3] * x_mpc_k3_x3) + (A_mat[7, 4] * x_mpc_k3_x4) + (A_mat[7, 5] * x_mpc_k3_x5) + (A_mat[7, 6] * x_mpc_k3_x6) + (A_mat[7, 7] * x_mpc_k3_x7) + (A_mat[7, 8] * x_mpc_k3_x8) + (B_mat[7, 1] * u_mpc_k3_u1) + (B_mat[7, 2] * u_mpc_k3_u2) + (B_mat[7, 3] * u_mpc_k3_u3) + (B_mat[7, 4] * u_mpc_k3_u4) + (B_mat[7, 5] * u_mpc_k3_u5) + (B_mat[7, 6] * u_mpc_k3_u6);
    x_mpc_k4_x8 := (A_mat[8, 1] * x_mpc_k3_x1) + (A_mat[8, 2] * x_mpc_k3_x2) + (A_mat[8, 3] * x_mpc_k3_x3) + (A_mat[8, 4] * x_mpc_k3_x4) + (A_mat[8, 5] * x_mpc_k3_x5) + (A_mat[8, 6] * x_mpc_k3_x6) + (A_mat[8, 7] * x_mpc_k3_x7) + (A_mat[8, 8] * x_mpc_k3_x8) + (B_mat[8, 1] * u_mpc_k3_u1) + (B_mat[8, 2] * u_mpc_k3_u2) + (B_mat[8, 3] * u_mpc_k3_u3) + (B_mat[8, 4] * u_mpc_k3_u4) + (B_mat[8, 5] * u_mpc_k3_u5) + (B_mat[8, 6] * u_mpc_k3_u6);
    x_mpc_k5_x1 := (A_mat[1, 1] * x_mpc_k4_x1) + (A_mat[1, 2] * x_mpc_k4_x2) + (A_mat[1, 3] * x_mpc_k4_x3) + (A_mat[1, 4] * x_mpc_k4_x4) + (A_mat[1, 5] * x_mpc_k4_x5) + (A_mat[1, 6] * x_mpc_k4_x6) + (A_mat[1, 7] * x_mpc_k4_x7) + (A_mat[1, 8] * x_mpc_k4_x8) + (B_mat[1, 1] * u_mpc_k4_u1) + (B_mat[1, 2] * u_mpc_k4_u2) + (B_mat[1, 3] * u_mpc_k4_u3) + (B_mat[1, 4] * u_mpc_k4_u4) + (B_mat[1, 5] * u_mpc_k4_u5) + (B_mat[1, 6] * u_mpc_k4_u6);
    x_mpc_k5_x2 := (A_mat[2, 1] * x_mpc_k4_x1) + (A_mat[2, 2] * x_mpc_k4_x2) + (A_mat[2, 3] * x_mpc_k4_x3) + (A_mat[2, 4] * x_mpc_k4_x4) + (A_mat[2, 5] * x_mpc_k4_x5) + (A_mat[2, 6] * x_mpc_k4_x6) + (A_mat[2, 7] * x_mpc_k4_x7) + (A_mat[2, 8] * x_mpc_k4_x8) + (B_mat[2, 1] * u_mpc_k4_u1) + (B_mat[2, 2] * u_mpc_k4_u2) + (B_mat[2, 3] * u_mpc_k4_u3) + (B_mat[2, 4] * u_mpc_k4_u4) + (B_mat[2, 5] * u_mpc_k4_u5) + (B_mat[2, 6] * u_mpc_k4_u6);
    x_mpc_k5_x3 := (A_mat[3, 1] * x_mpc_k4_x1) + (A_mat[3, 2] * x_mpc_k4_x2) + (A_mat[3, 3] * x_mpc_k4_x3) + (A_mat[3, 4] * x_mpc_k4_x4) + (A_mat[3, 5] * x_mpc_k4_x5) + (A_mat[3, 6] * x_mpc_k4_x6) + (A_mat[3, 7] * x_mpc_k4_x7) + (A_mat[3, 8] * x_mpc_k4_x8) + (B_mat[3, 1] * u_mpc_k4_u1) + (B_mat[3, 2] * u_mpc_k4_u2) + (B_mat[3, 3] * u_mpc_k4_u3) + (B_mat[3, 4] * u_mpc_k4_u4) + (B_mat[3, 5] * u_mpc_k4_u5) + (B_mat[3, 6] * u_mpc_k4_u6);
    x_mpc_k5_x4 := (A_mat[4, 1] * x_mpc_k4_x1) + (A_mat[4, 2] * x_mpc_k4_x2) + (A_mat[4, 3] * x_mpc_k4_x3) + (A_mat[4, 4] * x_mpc_k4_x4) + (A_mat[4, 5] * x_mpc_k4_x5) + (A_mat[4, 6] * x_mpc_k4_x6) + (A_mat[4, 7] * x_mpc_k4_x7) + (A_mat[4, 8] * x_mpc_k4_x8) + (B_mat[4, 1] * u_mpc_k4_u1) + (B_mat[4, 2] * u_mpc_k4_u2) + (B_mat[4, 3] * u_mpc_k4_u3) + (B_mat[4, 4] * u_mpc_k4_u4) + (B_mat[4, 5] * u_mpc_k4_u5) + (B_mat[4, 6] * u_mpc_k4_u6);
    x_mpc_k5_x5 := (A_mat[5, 1] * x_mpc_k4_x1) + (A_mat[5, 2] * x_mpc_k4_x2) + (A_mat[5, 3] * x_mpc_k4_x3) + (A_mat[5, 4] * x_mpc_k4_x4) + (A_mat[5, 5] * x_mpc_k4_x5) + (A_mat[5, 6] * x_mpc_k4_x6) + (A_mat[5, 7] * x_mpc_k4_x7) + (A_mat[5, 8] * x_mpc_k4_x8) + (B_mat[5, 1] * u_mpc_k4_u1) + (B_mat[5, 2] * u_mpc_k4_u2) + (B_mat[5, 3] * u_mpc_k4_u3) + (B_mat[5, 4] * u_mpc_k4_u4) + (B_mat[5, 5] * u_mpc_k4_u5) + (B_mat[5, 6] * u_mpc_k4_u6);
    x_mpc_k5_x6 := (A_mat[6, 1] * x_mpc_k4_x1) + (A_mat[6, 2] * x_mpc_k4_x2) + (A_mat[6, 3] * x_mpc_k4_x3) + (A_mat[6, 4] * x_mpc_k4_x4) + (A_mat[6, 5] * x_mpc_k4_x5) + (A_mat[6, 6] * x_mpc_k4_x6) + (A_mat[6, 7] * x_mpc_k4_x7) + (A_mat[6, 8] * x_mpc_k4_x8) + (B_mat[6, 1] * u_mpc_k4_u1) + (B_mat[6, 2] * u_mpc_k4_u2) + (B_mat[6, 3] * u_mpc_k4_u3) + (B_mat[6, 4] * u_mpc_k4_u4) + (B_mat[6, 5] * u_mpc_k4_u5) + (B_mat[6, 6] * u_mpc_k4_u6);
    x_mpc_k5_x7 := (A_mat[7, 1] * x_mpc_k4_x1) + (A_mat[7, 2] * x_mpc_k4_x2) + (A_mat[7, 3] * x_mpc_k4_x3) + (A_mat[7, 4] * x_mpc_k4_x4) + (A_mat[7, 5] * x_mpc_k4_x5) + (A_mat[7, 6] * x_mpc_k4_x6) + (A_mat[7, 7] * x_mpc_k4_x7) + (A_mat[7, 8] * x_mpc_k4_x8) + (B_mat[7, 1] * u_mpc_k4_u1) + (B_mat[7, 2] * u_mpc_k4_u2) + (B_mat[7, 3] * u_mpc_k4_u3) + (B_mat[7, 4] * u_mpc_k4_u4) + (B_mat[7, 5] * u_mpc_k4_u5) + (B_mat[7, 6] * u_mpc_k4_u6);
    x_mpc_k5_x8 := (A_mat[8, 1] * x_mpc_k4_x1) + (A_mat[8, 2] * x_mpc_k4_x2) + (A_mat[8, 3] * x_mpc_k4_x3) + (A_mat[8, 4] * x_mpc_k4_x4) + (A_mat[8, 5] * x_mpc_k4_x5) + (A_mat[8, 6] * x_mpc_k4_x6) + (A_mat[8, 7] * x_mpc_k4_x7) + (A_mat[8, 8] * x_mpc_k4_x8) + (B_mat[8, 1] * u_mpc_k4_u1) + (B_mat[8, 2] * u_mpc_k4_u2) + (B_mat[8, 3] * u_mpc_k4_u3) + (B_mat[8, 4] * u_mpc_k4_u4) + (B_mat[8, 5] * u_mpc_k4_u5) + (B_mat[8, 6] * u_mpc_k4_u6);
    x_mpc_k6_x1 := (A_mat[1, 1] * x_mpc_k5_x1) + (A_mat[1, 2] * x_mpc_k5_x2) + (A_mat[1, 3] * x_mpc_k5_x3) + (A_mat[1, 4] * x_mpc_k5_x4) + (A_mat[1, 5] * x_mpc_k5_x5) + (A_mat[1, 6] * x_mpc_k5_x6) + (A_mat[1, 7] * x_mpc_k5_x7) + (A_mat[1, 8] * x_mpc_k5_x8) + (B_mat[1, 1] * u_mpc_k5_u1) + (B_mat[1, 2] * u_mpc_k5_u2) + (B_mat[1, 3] * u_mpc_k5_u3) + (B_mat[1, 4] * u_mpc_k5_u4) + (B_mat[1, 5] * u_mpc_k5_u5) + (B_mat[1, 6] * u_mpc_k5_u6);
    x_mpc_k6_x2 := (A_mat[2, 1] * x_mpc_k5_x1) + (A_mat[2, 2] * x_mpc_k5_x2) + (A_mat[2, 3] * x_mpc_k5_x3) + (A_mat[2, 4] * x_mpc_k5_x4) + (A_mat[2, 5] * x_mpc_k5_x5) + (A_mat[2, 6] * x_mpc_k5_x6) + (A_mat[2, 7] * x_mpc_k5_x7) + (A_mat[2, 8] * x_mpc_k5_x8) + (B_mat[2, 1] * u_mpc_k5_u1) + (B_mat[2, 2] * u_mpc_k5_u2) + (B_mat[2, 3] * u_mpc_k5_u3) + (B_mat[2, 4] * u_mpc_k5_u4) + (B_mat[2, 5] * u_mpc_k5_u5) + (B_mat[2, 6] * u_mpc_k5_u6);
    x_mpc_k6_x3 := (A_mat[3, 1] * x_mpc_k5_x1) + (A_mat[3, 2] * x_mpc_k5_x2) + (A_mat[3, 3] * x_mpc_k5_x3) + (A_mat[3, 4] * x_mpc_k5_x4) + (A_mat[3, 5] * x_mpc_k5_x5) + (A_mat[3, 6] * x_mpc_k5_x6) + (A_mat[3, 7] * x_mpc_k5_x7) + (A_mat[3, 8] * x_mpc_k5_x8) + (B_mat[3, 1] * u_mpc_k5_u1) + (B_mat[3, 2] * u_mpc_k5_u2) + (B_mat[3, 3] * u_mpc_k5_u3) + (B_mat[3, 4] * u_mpc_k5_u4) + (B_mat[3, 5] * u_mpc_k5_u5) + (B_mat[3, 6] * u_mpc_k5_u6);
    x_mpc_k6_x4 := (A_mat[4, 1] * x_mpc_k5_x1) + (A_mat[4, 2] * x_mpc_k5_x2) + (A_mat[4, 3] * x_mpc_k5_x3) + (A_mat[4, 4] * x_mpc_k5_x4) + (A_mat[4, 5] * x_mpc_k5_x5) + (A_mat[4, 6] * x_mpc_k5_x6) + (A_mat[4, 7] * x_mpc_k5_x7) + (A_mat[4, 8] * x_mpc_k5_x8) + (B_mat[4, 1] * u_mpc_k5_u1) + (B_mat[4, 2] * u_mpc_k5_u2) + (B_mat[4, 3] * u_mpc_k5_u3) + (B_mat[4, 4] * u_mpc_k5_u4) + (B_mat[4, 5] * u_mpc_k5_u5) + (B_mat[4, 6] * u_mpc_k5_u6);
    x_mpc_k6_x5 := (A_mat[5, 1] * x_mpc_k5_x1) + (A_mat[5, 2] * x_mpc_k5_x2) + (A_mat[5, 3] * x_mpc_k5_x3) + (A_mat[5, 4] * x_mpc_k5_x4) + (A_mat[5, 5] * x_mpc_k5_x5) + (A_mat[5, 6] * x_mpc_k5_x6) + (A_mat[5, 7] * x_mpc_k5_x7) + (A_mat[5, 8] * x_mpc_k5_x8) + (B_mat[5, 1] * u_mpc_k5_u1) + (B_mat[5, 2] * u_mpc_k5_u2) + (B_mat[5, 3] * u_mpc_k5_u3) + (B_mat[5, 4] * u_mpc_k5_u4) + (B_mat[5, 5] * u_mpc_k5_u5) + (B_mat[5, 6] * u_mpc_k5_u6);
    x_mpc_k6_x6 := (A_mat[6, 1] * x_mpc_k5_x1) + (A_mat[6, 2] * x_mpc_k5_x2) + (A_mat[6, 3] * x_mpc_k5_x3) + (A_mat[6, 4] * x_mpc_k5_x4) + (A_mat[6, 5] * x_mpc_k5_x5) + (A_mat[6, 6] * x_mpc_k5_x6) + (A_mat[6, 7] * x_mpc_k5_x7) + (A_mat[6, 8] * x_mpc_k5_x8) + (B_mat[6, 1] * u_mpc_k5_u1) + (B_mat[6, 2] * u_mpc_k5_u2) + (B_mat[6, 3] * u_mpc_k5_u3) + (B_mat[6, 4] * u_mpc_k5_u4) + (B_mat[6, 5] * u_mpc_k5_u5) + (B_mat[6, 6] * u_mpc_k5_u6);
    x_mpc_k6_x7 := (A_mat[7, 1] * x_mpc_k5_x1) + (A_mat[7, 2] * x_mpc_k5_x2) + (A_mat[7, 3] * x_mpc_k5_x3) + (A_mat[7, 4] * x_mpc_k5_x4) + (A_mat[7, 5] * x_mpc_k5_x5) + (A_mat[7, 6] * x_mpc_k5_x6) + (A_mat[7, 7] * x_mpc_k5_x7) + (A_mat[7, 8] * x_mpc_k5_x8) + (B_mat[7, 1] * u_mpc_k5_u1) + (B_mat[7, 2] * u_mpc_k5_u2) + (B_mat[7, 3] * u_mpc_k5_u3) + (B_mat[7, 4] * u_mpc_k5_u4) + (B_mat[7, 5] * u_mpc_k5_u5) + (B_mat[7, 6] * u_mpc_k5_u6);
    x_mpc_k6_x8 := (A_mat[8, 1] * x_mpc_k5_x1) + (A_mat[8, 2] * x_mpc_k5_x2) + (A_mat[8, 3] * x_mpc_k5_x3) + (A_mat[8, 4] * x_mpc_k5_x4) + (A_mat[8, 5] * x_mpc_k5_x5) + (A_mat[8, 6] * x_mpc_k5_x6) + (A_mat[8, 7] * x_mpc_k5_x7) + (A_mat[8, 8] * x_mpc_k5_x8) + (B_mat[8, 1] * u_mpc_k5_u1) + (B_mat[8, 2] * u_mpc_k5_u2) + (B_mat[8, 3] * u_mpc_k5_u3) + (B_mat[8, 4] * u_mpc_k5_u4) + (B_mat[8, 5] * u_mpc_k5_u5) + (B_mat[8, 6] * u_mpc_k5_u6);
    x_mpc_k7_x1 := (A_mat[1, 1] * x_mpc_k6_x1) + (A_mat[1, 2] * x_mpc_k6_x2) + (A_mat[1, 3] * x_mpc_k6_x3) + (A_mat[1, 4] * x_mpc_k6_x4) + (A_mat[1, 5] * x_mpc_k6_x5) + (A_mat[1, 6] * x_mpc_k6_x6) + (A_mat[1, 7] * x_mpc_k6_x7) + (A_mat[1, 8] * x_mpc_k6_x8) + (B_mat[1, 1] * u_mpc_k6_u1) + (B_mat[1, 2] * u_mpc_k6_u2) + (B_mat[1, 3] * u_mpc_k6_u3) + (B_mat[1, 4] * u_mpc_k6_u4) + (B_mat[1, 5] * u_mpc_k6_u5) + (B_mat[1, 6] * u_mpc_k6_u6);
    x_mpc_k7_x2 := (A_mat[2, 1] * x_mpc_k6_x1) + (A_mat[2, 2] * x_mpc_k6_x2) + (A_mat[2, 3] * x_mpc_k6_x3) + (A_mat[2, 4] * x_mpc_k6_x4) + (A_mat[2, 5] * x_mpc_k6_x5) + (A_mat[2, 6] * x_mpc_k6_x6) + (A_mat[2, 7] * x_mpc_k6_x7) + (A_mat[2, 8] * x_mpc_k6_x8) + (B_mat[2, 1] * u_mpc_k6_u1) + (B_mat[2, 2] * u_mpc_k6_u2) + (B_mat[2, 3] * u_mpc_k6_u3) + (B_mat[2, 4] * u_mpc_k6_u4) + (B_mat[2, 5] * u_mpc_k6_u5) + (B_mat[2, 6] * u_mpc_k6_u6);
    x_mpc_k7_x3 := (A_mat[3, 1] * x_mpc_k6_x1) + (A_mat[3, 2] * x_mpc_k6_x2) + (A_mat[3, 3] * x_mpc_k6_x3) + (A_mat[3, 4] * x_mpc_k6_x4) + (A_mat[3, 5] * x_mpc_k6_x5) + (A_mat[3, 6] * x_mpc_k6_x6) + (A_mat[3, 7] * x_mpc_k6_x7) + (A_mat[3, 8] * x_mpc_k6_x8) + (B_mat[3, 1] * u_mpc_k6_u1) + (B_mat[3, 2] * u_mpc_k6_u2) + (B_mat[3, 3] * u_mpc_k6_u3) + (B_mat[3, 4] * u_mpc_k6_u4) + (B_mat[3, 5] * u_mpc_k6_u5) + (B_mat[3, 6] * u_mpc_k6_u6);
    x_mpc_k7_x4 := (A_mat[4, 1] * x_mpc_k6_x1) + (A_mat[4, 2] * x_mpc_k6_x2) + (A_mat[4, 3] * x_mpc_k6_x3) + (A_mat[4, 4] * x_mpc_k6_x4) + (A_mat[4, 5] * x_mpc_k6_x5) + (A_mat[4, 6] * x_mpc_k6_x6) + (A_mat[4, 7] * x_mpc_k6_x7) + (A_mat[4, 8] * x_mpc_k6_x8) + (B_mat[4, 1] * u_mpc_k6_u1) + (B_mat[4, 2] * u_mpc_k6_u2) + (B_mat[4, 3] * u_mpc_k6_u3) + (B_mat[4, 4] * u_mpc_k6_u4) + (B_mat[4, 5] * u_mpc_k6_u5) + (B_mat[4, 6] * u_mpc_k6_u6);
    x_mpc_k7_x5 := (A_mat[5, 1] * x_mpc_k6_x1) + (A_mat[5, 2] * x_mpc_k6_x2) + (A_mat[5, 3] * x_mpc_k6_x3) + (A_mat[5, 4] * x_mpc_k6_x4) + (A_mat[5, 5] * x_mpc_k6_x5) + (A_mat[5, 6] * x_mpc_k6_x6) + (A_mat[5, 7] * x_mpc_k6_x7) + (A_mat[5, 8] * x_mpc_k6_x8) + (B_mat[5, 1] * u_mpc_k6_u1) + (B_mat[5, 2] * u_mpc_k6_u2) + (B_mat[5, 3] * u_mpc_k6_u3) + (B_mat[5, 4] * u_mpc_k6_u4) + (B_mat[5, 5] * u_mpc_k6_u5) + (B_mat[5, 6] * u_mpc_k6_u6);
    x_mpc_k7_x6 := (A_mat[6, 1] * x_mpc_k6_x1) + (A_mat[6, 2] * x_mpc_k6_x2) + (A_mat[6, 3] * x_mpc_k6_x3) + (A_mat[6, 4] * x_mpc_k6_x4) + (A_mat[6, 5] * x_mpc_k6_x5) + (A_mat[6, 6] * x_mpc_k6_x6) + (A_mat[6, 7] * x_mpc_k6_x7) + (A_mat[6, 8] * x_mpc_k6_x8) + (B_mat[6, 1] * u_mpc_k6_u1) + (B_mat[6, 2] * u_mpc_k6_u2) + (B_mat[6, 3] * u_mpc_k6_u3) + (B_mat[6, 4] * u_mpc_k6_u4) + (B_mat[6, 5] * u_mpc_k6_u5) + (B_mat[6, 6] * u_mpc_k6_u6);
    x_mpc_k7_x7 := (A_mat[7, 1] * x_mpc_k6_x1) + (A_mat[7, 2] * x_mpc_k6_x2) + (A_mat[7, 3] * x_mpc_k6_x3) + (A_mat[7, 4] * x_mpc_k6_x4) + (A_mat[7, 5] * x_mpc_k6_x5) + (A_mat[7, 6] * x_mpc_k6_x6) + (A_mat[7, 7] * x_mpc_k6_x7) + (A_mat[7, 8] * x_mpc_k6_x8) + (B_mat[7, 1] * u_mpc_k6_u1) + (B_mat[7, 2] * u_mpc_k6_u2) + (B_mat[7, 3] * u_mpc_k6_u3) + (B_mat[7, 4] * u_mpc_k6_u4) + (B_mat[7, 5] * u_mpc_k6_u5) + (B_mat[7, 6] * u_mpc_k6_u6);
    x_mpc_k7_x8 := (A_mat[8, 1] * x_mpc_k6_x1) + (A_mat[8, 2] * x_mpc_k6_x2) + (A_mat[8, 3] * x_mpc_k6_x3) + (A_mat[8, 4] * x_mpc_k6_x4) + (A_mat[8, 5] * x_mpc_k6_x5) + (A_mat[8, 6] * x_mpc_k6_x6) + (A_mat[8, 7] * x_mpc_k6_x7) + (A_mat[8, 8] * x_mpc_k6_x8) + (B_mat[8, 1] * u_mpc_k6_u1) + (B_mat[8, 2] * u_mpc_k6_u2) + (B_mat[8, 3] * u_mpc_k6_u3) + (B_mat[8, 4] * u_mpc_k6_u4) + (B_mat[8, 5] * u_mpc_k6_u5) + (B_mat[8, 6] * u_mpc_k6_u6);
    x_mpc_k8_x1 := (A_mat[1, 1] * x_mpc_k7_x1) + (A_mat[1, 2] * x_mpc_k7_x2) + (A_mat[1, 3] * x_mpc_k7_x3) + (A_mat[1, 4] * x_mpc_k7_x4) + (A_mat[1, 5] * x_mpc_k7_x5) + (A_mat[1, 6] * x_mpc_k7_x6) + (A_mat[1, 7] * x_mpc_k7_x7) + (A_mat[1, 8] * x_mpc_k7_x8) + (B_mat[1, 1] * u_mpc_k7_u1) + (B_mat[1, 2] * u_mpc_k7_u2) + (B_mat[1, 3] * u_mpc_k7_u3) + (B_mat[1, 4] * u_mpc_k7_u4) + (B_mat[1, 5] * u_mpc_k7_u5) + (B_mat[1, 6] * u_mpc_k7_u6);
    x_mpc_k8_x2 := (A_mat[2, 1] * x_mpc_k7_x1) + (A_mat[2, 2] * x_mpc_k7_x2) + (A_mat[2, 3] * x_mpc_k7_x3) + (A_mat[2, 4] * x_mpc_k7_x4) + (A_mat[2, 5] * x_mpc_k7_x5) + (A_mat[2, 6] * x_mpc_k7_x6) + (A_mat[2, 7] * x_mpc_k7_x7) + (A_mat[2, 8] * x_mpc_k7_x8) + (B_mat[2, 1] * u_mpc_k7_u1) + (B_mat[2, 2] * u_mpc_k7_u2) + (B_mat[2, 3] * u_mpc_k7_u3) + (B_mat[2, 4] * u_mpc_k7_u4) + (B_mat[2, 5] * u_mpc_k7_u5) + (B_mat[2, 6] * u_mpc_k7_u6);
    x_mpc_k8_x3 := (A_mat[3, 1] * x_mpc_k7_x1) + (A_mat[3, 2] * x_mpc_k7_x2) + (A_mat[3, 3] * x_mpc_k7_x3) + (A_mat[3, 4] * x_mpc_k7_x4) + (A_mat[3, 5] * x_mpc_k7_x5) + (A_mat[3, 6] * x_mpc_k7_x6) + (A_mat[3, 7] * x_mpc_k7_x7) + (A_mat[3, 8] * x_mpc_k7_x8) + (B_mat[3, 1] * u_mpc_k7_u1) + (B_mat[3, 2] * u_mpc_k7_u2) + (B_mat[3, 3] * u_mpc_k7_u3) + (B_mat[3, 4] * u_mpc_k7_u4) + (B_mat[3, 5] * u_mpc_k7_u5) + (B_mat[3, 6] * u_mpc_k7_u6);
    x_mpc_k8_x4 := (A_mat[4, 1] * x_mpc_k7_x1) + (A_mat[4, 2] * x_mpc_k7_x2) + (A_mat[4, 3] * x_mpc_k7_x3) + (A_mat[4, 4] * x_mpc_k7_x4) + (A_mat[4, 5] * x_mpc_k7_x5) + (A_mat[4, 6] * x_mpc_k7_x6) + (A_mat[4, 7] * x_mpc_k7_x7) + (A_mat[4, 8] * x_mpc_k7_x8) + (B_mat[4, 1] * u_mpc_k7_u1) + (B_mat[4, 2] * u_mpc_k7_u2) + (B_mat[4, 3] * u_mpc_k7_u3) + (B_mat[4, 4] * u_mpc_k7_u4) + (B_mat[4, 5] * u_mpc_k7_u5) + (B_mat[4, 6] * u_mpc_k7_u6);
    x_mpc_k8_x5 := (A_mat[5, 1] * x_mpc_k7_x1) + (A_mat[5, 2] * x_mpc_k7_x2) + (A_mat[5, 3] * x_mpc_k7_x3) + (A_mat[5, 4] * x_mpc_k7_x4) + (A_mat[5, 5] * x_mpc_k7_x5) + (A_mat[5, 6] * x_mpc_k7_x6) + (A_mat[5, 7] * x_mpc_k7_x7) + (A_mat[5, 8] * x_mpc_k7_x8) + (B_mat[5, 1] * u_mpc_k7_u1) + (B_mat[5, 2] * u_mpc_k7_u2) + (B_mat[5, 3] * u_mpc_k7_u3) + (B_mat[5, 4] * u_mpc_k7_u4) + (B_mat[5, 5] * u_mpc_k7_u5) + (B_mat[5, 6] * u_mpc_k7_u6);
    x_mpc_k8_x6 := (A_mat[6, 1] * x_mpc_k7_x1) + (A_mat[6, 2] * x_mpc_k7_x2) + (A_mat[6, 3] * x_mpc_k7_x3) + (A_mat[6, 4] * x_mpc_k7_x4) + (A_mat[6, 5] * x_mpc_k7_x5) + (A_mat[6, 6] * x_mpc_k7_x6) + (A_mat[6, 7] * x_mpc_k7_x7) + (A_mat[6, 8] * x_mpc_k7_x8) + (B_mat[6, 1] * u_mpc_k7_u1) + (B_mat[6, 2] * u_mpc_k7_u2) + (B_mat[6, 3] * u_mpc_k7_u3) + (B_mat[6, 4] * u_mpc_k7_u4) + (B_mat[6, 5] * u_mpc_k7_u5) + (B_mat[6, 6] * u_mpc_k7_u6);
    x_mpc_k8_x7 := (A_mat[7, 1] * x_mpc_k7_x1) + (A_mat[7, 2] * x_mpc_k7_x2) + (A_mat[7, 3] * x_mpc_k7_x3) + (A_mat[7, 4] * x_mpc_k7_x4) + (A_mat[7, 5] * x_mpc_k7_x5) + (A_mat[7, 6] * x_mpc_k7_x6) + (A_mat[7, 7] * x_mpc_k7_x7) + (A_mat[7, 8] * x_mpc_k7_x8) + (B_mat[7, 1] * u_mpc_k7_u1) + (B_mat[7, 2] * u_mpc_k7_u2) + (B_mat[7, 3] * u_mpc_k7_u3) + (B_mat[7, 4] * u_mpc_k7_u4) + (B_mat[7, 5] * u_mpc_k7_u5) + (B_mat[7, 6] * u_mpc_k7_u6);
    x_mpc_k8_x8 := (A_mat[8, 1] * x_mpc_k7_x1) + (A_mat[8, 2] * x_mpc_k7_x2) + (A_mat[8, 3] * x_mpc_k7_x3) + (A_mat[8, 4] * x_mpc_k7_x4) + (A_mat[8, 5] * x_mpc_k7_x5) + (A_mat[8, 6] * x_mpc_k7_x6) + (A_mat[8, 7] * x_mpc_k7_x7) + (A_mat[8, 8] * x_mpc_k7_x8) + (B_mat[8, 1] * u_mpc_k7_u1) + (B_mat[8, 2] * u_mpc_k7_u2) + (B_mat[8, 3] * u_mpc_k7_u3) + (B_mat[8, 4] * u_mpc_k7_u4) + (B_mat[8, 5] * u_mpc_k7_u5) + (B_mat[8, 6] * u_mpc_k7_u6);

    (* Step 2.2: Reverse-Time Adjoint (Costate) Backpropagation k = 8 down to 1 *)
    lam_k8_x1 := 2.0 * P_mpc[1] * (x_mpc_k8_x1 - x_ref[1]);
    lam_k8_x2 := 2.0 * P_mpc[2] * (x_mpc_k8_x2 - x_ref[2]);
    lam_k8_x3 := 2.0 * P_mpc[3] * (x_mpc_k8_x3 - x_ref[3]);
    lam_k8_x4 := 2.0 * P_mpc[4] * (x_mpc_k8_x4 - x_ref[4]);
    lam_k8_x5 := 2.0 * P_mpc[5] * (x_mpc_k8_x5 - x_ref[5]);
    lam_k8_x6 := 2.0 * P_mpc[6] * (x_mpc_k8_x6 - x_ref[6]);
    lam_k8_x7 := 2.0 * P_mpc[7] * (x_mpc_k8_x7 - x_ref[7]);
    lam_k8_x8 := 2.0 * P_mpc[8] * (x_mpc_k8_x8 - x_ref[8]);
    lam_k7_x1 := 2.0 * Q_mpc[1] * (x_mpc_k7_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k8_x1) + (A_mat[2, 1] * lam_k8_x2) + (A_mat[3, 1] * lam_k8_x3) + (A_mat[4, 1] * lam_k8_x4) + (A_mat[5, 1] * lam_k8_x5) + (A_mat[6, 1] * lam_k8_x6) + (A_mat[7, 1] * lam_k8_x7) + (A_mat[8, 1] * lam_k8_x8);
    lam_k7_x2 := 2.0 * Q_mpc[2] * (x_mpc_k7_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k8_x1) + (A_mat[2, 2] * lam_k8_x2) + (A_mat[3, 2] * lam_k8_x3) + (A_mat[4, 2] * lam_k8_x4) + (A_mat[5, 2] * lam_k8_x5) + (A_mat[6, 2] * lam_k8_x6) + (A_mat[7, 2] * lam_k8_x7) + (A_mat[8, 2] * lam_k8_x8);
    lam_k7_x3 := 2.0 * Q_mpc[3] * (x_mpc_k7_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k8_x1) + (A_mat[2, 3] * lam_k8_x2) + (A_mat[3, 3] * lam_k8_x3) + (A_mat[4, 3] * lam_k8_x4) + (A_mat[5, 3] * lam_k8_x5) + (A_mat[6, 3] * lam_k8_x6) + (A_mat[7, 3] * lam_k8_x7) + (A_mat[8, 3] * lam_k8_x8);
    lam_k7_x4 := 2.0 * Q_mpc[4] * (x_mpc_k7_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k8_x1) + (A_mat[2, 4] * lam_k8_x2) + (A_mat[3, 4] * lam_k8_x3) + (A_mat[4, 4] * lam_k8_x4) + (A_mat[5, 4] * lam_k8_x5) + (A_mat[6, 4] * lam_k8_x6) + (A_mat[7, 4] * lam_k8_x7) + (A_mat[8, 4] * lam_k8_x8);
    lam_k7_x5 := 2.0 * Q_mpc[5] * (x_mpc_k7_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k8_x1) + (A_mat[2, 5] * lam_k8_x2) + (A_mat[3, 5] * lam_k8_x3) + (A_mat[4, 5] * lam_k8_x4) + (A_mat[5, 5] * lam_k8_x5) + (A_mat[6, 5] * lam_k8_x6) + (A_mat[7, 5] * lam_k8_x7) + (A_mat[8, 5] * lam_k8_x8);
    lam_k7_x6 := 2.0 * Q_mpc[6] * (x_mpc_k7_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k8_x1) + (A_mat[2, 6] * lam_k8_x2) + (A_mat[3, 6] * lam_k8_x3) + (A_mat[4, 6] * lam_k8_x4) + (A_mat[5, 6] * lam_k8_x5) + (A_mat[6, 6] * lam_k8_x6) + (A_mat[7, 6] * lam_k8_x7) + (A_mat[8, 6] * lam_k8_x8);
    lam_k7_x7 := 2.0 * Q_mpc[7] * (x_mpc_k7_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k8_x1) + (A_mat[2, 7] * lam_k8_x2) + (A_mat[3, 7] * lam_k8_x3) + (A_mat[4, 7] * lam_k8_x4) + (A_mat[5, 7] * lam_k8_x5) + (A_mat[6, 7] * lam_k8_x6) + (A_mat[7, 7] * lam_k8_x7) + (A_mat[8, 7] * lam_k8_x8);
    lam_k7_x8 := 2.0 * Q_mpc[8] * (x_mpc_k7_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k8_x1) + (A_mat[2, 8] * lam_k8_x2) + (A_mat[3, 8] * lam_k8_x3) + (A_mat[4, 8] * lam_k8_x4) + (A_mat[5, 8] * lam_k8_x5) + (A_mat[6, 8] * lam_k8_x6) + (A_mat[7, 8] * lam_k8_x7) + (A_mat[8, 8] * lam_k8_x8);
    lam_k6_x1 := 2.0 * Q_mpc[1] * (x_mpc_k6_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k7_x1) + (A_mat[2, 1] * lam_k7_x2) + (A_mat[3, 1] * lam_k7_x3) + (A_mat[4, 1] * lam_k7_x4) + (A_mat[5, 1] * lam_k7_x5) + (A_mat[6, 1] * lam_k7_x6) + (A_mat[7, 1] * lam_k7_x7) + (A_mat[8, 1] * lam_k7_x8);
    lam_k6_x2 := 2.0 * Q_mpc[2] * (x_mpc_k6_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k7_x1) + (A_mat[2, 2] * lam_k7_x2) + (A_mat[3, 2] * lam_k7_x3) + (A_mat[4, 2] * lam_k7_x4) + (A_mat[5, 2] * lam_k7_x5) + (A_mat[6, 2] * lam_k7_x6) + (A_mat[7, 2] * lam_k7_x7) + (A_mat[8, 2] * lam_k7_x8);
    lam_k6_x3 := 2.0 * Q_mpc[3] * (x_mpc_k6_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k7_x1) + (A_mat[2, 3] * lam_k7_x2) + (A_mat[3, 3] * lam_k7_x3) + (A_mat[4, 3] * lam_k7_x4) + (A_mat[5, 3] * lam_k7_x5) + (A_mat[6, 3] * lam_k7_x6) + (A_mat[7, 3] * lam_k7_x7) + (A_mat[8, 3] * lam_k7_x8);
    lam_k6_x4 := 2.0 * Q_mpc[4] * (x_mpc_k6_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k7_x1) + (A_mat[2, 4] * lam_k7_x2) + (A_mat[3, 4] * lam_k7_x3) + (A_mat[4, 4] * lam_k7_x4) + (A_mat[5, 4] * lam_k7_x5) + (A_mat[6, 4] * lam_k7_x6) + (A_mat[7, 4] * lam_k7_x7) + (A_mat[8, 4] * lam_k7_x8);
    lam_k6_x5 := 2.0 * Q_mpc[5] * (x_mpc_k6_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k7_x1) + (A_mat[2, 5] * lam_k7_x2) + (A_mat[3, 5] * lam_k7_x3) + (A_mat[4, 5] * lam_k7_x4) + (A_mat[5, 5] * lam_k7_x5) + (A_mat[6, 5] * lam_k7_x6) + (A_mat[7, 5] * lam_k7_x7) + (A_mat[8, 5] * lam_k7_x8);
    lam_k6_x6 := 2.0 * Q_mpc[6] * (x_mpc_k6_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k7_x1) + (A_mat[2, 6] * lam_k7_x2) + (A_mat[3, 6] * lam_k7_x3) + (A_mat[4, 6] * lam_k7_x4) + (A_mat[5, 6] * lam_k7_x5) + (A_mat[6, 6] * lam_k7_x6) + (A_mat[7, 6] * lam_k7_x7) + (A_mat[8, 6] * lam_k7_x8);
    lam_k6_x7 := 2.0 * Q_mpc[7] * (x_mpc_k6_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k7_x1) + (A_mat[2, 7] * lam_k7_x2) + (A_mat[3, 7] * lam_k7_x3) + (A_mat[4, 7] * lam_k7_x4) + (A_mat[5, 7] * lam_k7_x5) + (A_mat[6, 7] * lam_k7_x6) + (A_mat[7, 7] * lam_k7_x7) + (A_mat[8, 7] * lam_k7_x8);
    lam_k6_x8 := 2.0 * Q_mpc[8] * (x_mpc_k6_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k7_x1) + (A_mat[2, 8] * lam_k7_x2) + (A_mat[3, 8] * lam_k7_x3) + (A_mat[4, 8] * lam_k7_x4) + (A_mat[5, 8] * lam_k7_x5) + (A_mat[6, 8] * lam_k7_x6) + (A_mat[7, 8] * lam_k7_x7) + (A_mat[8, 8] * lam_k7_x8);
    lam_k5_x1 := 2.0 * Q_mpc[1] * (x_mpc_k5_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k6_x1) + (A_mat[2, 1] * lam_k6_x2) + (A_mat[3, 1] * lam_k6_x3) + (A_mat[4, 1] * lam_k6_x4) + (A_mat[5, 1] * lam_k6_x5) + (A_mat[6, 1] * lam_k6_x6) + (A_mat[7, 1] * lam_k6_x7) + (A_mat[8, 1] * lam_k6_x8);
    lam_k5_x2 := 2.0 * Q_mpc[2] * (x_mpc_k5_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k6_x1) + (A_mat[2, 2] * lam_k6_x2) + (A_mat[3, 2] * lam_k6_x3) + (A_mat[4, 2] * lam_k6_x4) + (A_mat[5, 2] * lam_k6_x5) + (A_mat[6, 2] * lam_k6_x6) + (A_mat[7, 2] * lam_k6_x7) + (A_mat[8, 2] * lam_k6_x8);
    lam_k5_x3 := 2.0 * Q_mpc[3] * (x_mpc_k5_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k6_x1) + (A_mat[2, 3] * lam_k6_x2) + (A_mat[3, 3] * lam_k6_x3) + (A_mat[4, 3] * lam_k6_x4) + (A_mat[5, 3] * lam_k6_x5) + (A_mat[6, 3] * lam_k6_x6) + (A_mat[7, 3] * lam_k6_x7) + (A_mat[8, 3] * lam_k6_x8);
    lam_k5_x4 := 2.0 * Q_mpc[4] * (x_mpc_k5_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k6_x1) + (A_mat[2, 4] * lam_k6_x2) + (A_mat[3, 4] * lam_k6_x3) + (A_mat[4, 4] * lam_k6_x4) + (A_mat[5, 4] * lam_k6_x5) + (A_mat[6, 4] * lam_k6_x6) + (A_mat[7, 4] * lam_k6_x7) + (A_mat[8, 4] * lam_k6_x8);
    lam_k5_x5 := 2.0 * Q_mpc[5] * (x_mpc_k5_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k6_x1) + (A_mat[2, 5] * lam_k6_x2) + (A_mat[3, 5] * lam_k6_x3) + (A_mat[4, 5] * lam_k6_x4) + (A_mat[5, 5] * lam_k6_x5) + (A_mat[6, 5] * lam_k6_x6) + (A_mat[7, 5] * lam_k6_x7) + (A_mat[8, 5] * lam_k6_x8);
    lam_k5_x6 := 2.0 * Q_mpc[6] * (x_mpc_k5_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k6_x1) + (A_mat[2, 6] * lam_k6_x2) + (A_mat[3, 6] * lam_k6_x3) + (A_mat[4, 6] * lam_k6_x4) + (A_mat[5, 6] * lam_k6_x5) + (A_mat[6, 6] * lam_k6_x6) + (A_mat[7, 6] * lam_k6_x7) + (A_mat[8, 6] * lam_k6_x8);
    lam_k5_x7 := 2.0 * Q_mpc[7] * (x_mpc_k5_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k6_x1) + (A_mat[2, 7] * lam_k6_x2) + (A_mat[3, 7] * lam_k6_x3) + (A_mat[4, 7] * lam_k6_x4) + (A_mat[5, 7] * lam_k6_x5) + (A_mat[6, 7] * lam_k6_x6) + (A_mat[7, 7] * lam_k6_x7) + (A_mat[8, 7] * lam_k6_x8);
    lam_k5_x8 := 2.0 * Q_mpc[8] * (x_mpc_k5_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k6_x1) + (A_mat[2, 8] * lam_k6_x2) + (A_mat[3, 8] * lam_k6_x3) + (A_mat[4, 8] * lam_k6_x4) + (A_mat[5, 8] * lam_k6_x5) + (A_mat[6, 8] * lam_k6_x6) + (A_mat[7, 8] * lam_k6_x7) + (A_mat[8, 8] * lam_k6_x8);
    lam_k4_x1 := 2.0 * Q_mpc[1] * (x_mpc_k4_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k5_x1) + (A_mat[2, 1] * lam_k5_x2) + (A_mat[3, 1] * lam_k5_x3) + (A_mat[4, 1] * lam_k5_x4) + (A_mat[5, 1] * lam_k5_x5) + (A_mat[6, 1] * lam_k5_x6) + (A_mat[7, 1] * lam_k5_x7) + (A_mat[8, 1] * lam_k5_x8);
    lam_k4_x2 := 2.0 * Q_mpc[2] * (x_mpc_k4_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k5_x1) + (A_mat[2, 2] * lam_k5_x2) + (A_mat[3, 2] * lam_k5_x3) + (A_mat[4, 2] * lam_k5_x4) + (A_mat[5, 2] * lam_k5_x5) + (A_mat[6, 2] * lam_k5_x6) + (A_mat[7, 2] * lam_k5_x7) + (A_mat[8, 2] * lam_k5_x8);
    lam_k4_x3 := 2.0 * Q_mpc[3] * (x_mpc_k4_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k5_x1) + (A_mat[2, 3] * lam_k5_x2) + (A_mat[3, 3] * lam_k5_x3) + (A_mat[4, 3] * lam_k5_x4) + (A_mat[5, 3] * lam_k5_x5) + (A_mat[6, 3] * lam_k5_x6) + (A_mat[7, 3] * lam_k5_x7) + (A_mat[8, 3] * lam_k5_x8);
    lam_k4_x4 := 2.0 * Q_mpc[4] * (x_mpc_k4_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k5_x1) + (A_mat[2, 4] * lam_k5_x2) + (A_mat[3, 4] * lam_k5_x3) + (A_mat[4, 4] * lam_k5_x4) + (A_mat[5, 4] * lam_k5_x5) + (A_mat[6, 4] * lam_k5_x6) + (A_mat[7, 4] * lam_k5_x7) + (A_mat[8, 4] * lam_k5_x8);
    lam_k4_x5 := 2.0 * Q_mpc[5] * (x_mpc_k4_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k5_x1) + (A_mat[2, 5] * lam_k5_x2) + (A_mat[3, 5] * lam_k5_x3) + (A_mat[4, 5] * lam_k5_x4) + (A_mat[5, 5] * lam_k5_x5) + (A_mat[6, 5] * lam_k5_x6) + (A_mat[7, 5] * lam_k5_x7) + (A_mat[8, 5] * lam_k5_x8);
    lam_k4_x6 := 2.0 * Q_mpc[6] * (x_mpc_k4_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k5_x1) + (A_mat[2, 6] * lam_k5_x2) + (A_mat[3, 6] * lam_k5_x3) + (A_mat[4, 6] * lam_k5_x4) + (A_mat[5, 6] * lam_k5_x5) + (A_mat[6, 6] * lam_k5_x6) + (A_mat[7, 6] * lam_k5_x7) + (A_mat[8, 6] * lam_k5_x8);
    lam_k4_x7 := 2.0 * Q_mpc[7] * (x_mpc_k4_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k5_x1) + (A_mat[2, 7] * lam_k5_x2) + (A_mat[3, 7] * lam_k5_x3) + (A_mat[4, 7] * lam_k5_x4) + (A_mat[5, 7] * lam_k5_x5) + (A_mat[6, 7] * lam_k5_x6) + (A_mat[7, 7] * lam_k5_x7) + (A_mat[8, 7] * lam_k5_x8);
    lam_k4_x8 := 2.0 * Q_mpc[8] * (x_mpc_k4_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k5_x1) + (A_mat[2, 8] * lam_k5_x2) + (A_mat[3, 8] * lam_k5_x3) + (A_mat[4, 8] * lam_k5_x4) + (A_mat[5, 8] * lam_k5_x5) + (A_mat[6, 8] * lam_k5_x6) + (A_mat[7, 8] * lam_k5_x7) + (A_mat[8, 8] * lam_k5_x8);
    lam_k3_x1 := 2.0 * Q_mpc[1] * (x_mpc_k3_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k4_x1) + (A_mat[2, 1] * lam_k4_x2) + (A_mat[3, 1] * lam_k4_x3) + (A_mat[4, 1] * lam_k4_x4) + (A_mat[5, 1] * lam_k4_x5) + (A_mat[6, 1] * lam_k4_x6) + (A_mat[7, 1] * lam_k4_x7) + (A_mat[8, 1] * lam_k4_x8);
    lam_k3_x2 := 2.0 * Q_mpc[2] * (x_mpc_k3_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k4_x1) + (A_mat[2, 2] * lam_k4_x2) + (A_mat[3, 2] * lam_k4_x3) + (A_mat[4, 2] * lam_k4_x4) + (A_mat[5, 2] * lam_k4_x5) + (A_mat[6, 2] * lam_k4_x6) + (A_mat[7, 2] * lam_k4_x7) + (A_mat[8, 2] * lam_k4_x8);
    lam_k3_x3 := 2.0 * Q_mpc[3] * (x_mpc_k3_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k4_x1) + (A_mat[2, 3] * lam_k4_x2) + (A_mat[3, 3] * lam_k4_x3) + (A_mat[4, 3] * lam_k4_x4) + (A_mat[5, 3] * lam_k4_x5) + (A_mat[6, 3] * lam_k4_x6) + (A_mat[7, 3] * lam_k4_x7) + (A_mat[8, 3] * lam_k4_x8);
    lam_k3_x4 := 2.0 * Q_mpc[4] * (x_mpc_k3_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k4_x1) + (A_mat[2, 4] * lam_k4_x2) + (A_mat[3, 4] * lam_k4_x3) + (A_mat[4, 4] * lam_k4_x4) + (A_mat[5, 4] * lam_k4_x5) + (A_mat[6, 4] * lam_k4_x6) + (A_mat[7, 4] * lam_k4_x7) + (A_mat[8, 4] * lam_k4_x8);
    lam_k3_x5 := 2.0 * Q_mpc[5] * (x_mpc_k3_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k4_x1) + (A_mat[2, 5] * lam_k4_x2) + (A_mat[3, 5] * lam_k4_x3) + (A_mat[4, 5] * lam_k4_x4) + (A_mat[5, 5] * lam_k4_x5) + (A_mat[6, 5] * lam_k4_x6) + (A_mat[7, 5] * lam_k4_x7) + (A_mat[8, 5] * lam_k4_x8);
    lam_k3_x6 := 2.0 * Q_mpc[6] * (x_mpc_k3_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k4_x1) + (A_mat[2, 6] * lam_k4_x2) + (A_mat[3, 6] * lam_k4_x3) + (A_mat[4, 6] * lam_k4_x4) + (A_mat[5, 6] * lam_k4_x5) + (A_mat[6, 6] * lam_k4_x6) + (A_mat[7, 6] * lam_k4_x7) + (A_mat[8, 6] * lam_k4_x8);
    lam_k3_x7 := 2.0 * Q_mpc[7] * (x_mpc_k3_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k4_x1) + (A_mat[2, 7] * lam_k4_x2) + (A_mat[3, 7] * lam_k4_x3) + (A_mat[4, 7] * lam_k4_x4) + (A_mat[5, 7] * lam_k4_x5) + (A_mat[6, 7] * lam_k4_x6) + (A_mat[7, 7] * lam_k4_x7) + (A_mat[8, 7] * lam_k4_x8);
    lam_k3_x8 := 2.0 * Q_mpc[8] * (x_mpc_k3_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k4_x1) + (A_mat[2, 8] * lam_k4_x2) + (A_mat[3, 8] * lam_k4_x3) + (A_mat[4, 8] * lam_k4_x4) + (A_mat[5, 8] * lam_k4_x5) + (A_mat[6, 8] * lam_k4_x6) + (A_mat[7, 8] * lam_k4_x7) + (A_mat[8, 8] * lam_k4_x8);
    lam_k2_x1 := 2.0 * Q_mpc[1] * (x_mpc_k2_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k3_x1) + (A_mat[2, 1] * lam_k3_x2) + (A_mat[3, 1] * lam_k3_x3) + (A_mat[4, 1] * lam_k3_x4) + (A_mat[5, 1] * lam_k3_x5) + (A_mat[6, 1] * lam_k3_x6) + (A_mat[7, 1] * lam_k3_x7) + (A_mat[8, 1] * lam_k3_x8);
    lam_k2_x2 := 2.0 * Q_mpc[2] * (x_mpc_k2_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k3_x1) + (A_mat[2, 2] * lam_k3_x2) + (A_mat[3, 2] * lam_k3_x3) + (A_mat[4, 2] * lam_k3_x4) + (A_mat[5, 2] * lam_k3_x5) + (A_mat[6, 2] * lam_k3_x6) + (A_mat[7, 2] * lam_k3_x7) + (A_mat[8, 2] * lam_k3_x8);
    lam_k2_x3 := 2.0 * Q_mpc[3] * (x_mpc_k2_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k3_x1) + (A_mat[2, 3] * lam_k3_x2) + (A_mat[3, 3] * lam_k3_x3) + (A_mat[4, 3] * lam_k3_x4) + (A_mat[5, 3] * lam_k3_x5) + (A_mat[6, 3] * lam_k3_x6) + (A_mat[7, 3] * lam_k3_x7) + (A_mat[8, 3] * lam_k3_x8);
    lam_k2_x4 := 2.0 * Q_mpc[4] * (x_mpc_k2_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k3_x1) + (A_mat[2, 4] * lam_k3_x2) + (A_mat[3, 4] * lam_k3_x3) + (A_mat[4, 4] * lam_k3_x4) + (A_mat[5, 4] * lam_k3_x5) + (A_mat[6, 4] * lam_k3_x6) + (A_mat[7, 4] * lam_k3_x7) + (A_mat[8, 4] * lam_k3_x8);
    lam_k2_x5 := 2.0 * Q_mpc[5] * (x_mpc_k2_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k3_x1) + (A_mat[2, 5] * lam_k3_x2) + (A_mat[3, 5] * lam_k3_x3) + (A_mat[4, 5] * lam_k3_x4) + (A_mat[5, 5] * lam_k3_x5) + (A_mat[6, 5] * lam_k3_x6) + (A_mat[7, 5] * lam_k3_x7) + (A_mat[8, 5] * lam_k3_x8);
    lam_k2_x6 := 2.0 * Q_mpc[6] * (x_mpc_k2_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k3_x1) + (A_mat[2, 6] * lam_k3_x2) + (A_mat[3, 6] * lam_k3_x3) + (A_mat[4, 6] * lam_k3_x4) + (A_mat[5, 6] * lam_k3_x5) + (A_mat[6, 6] * lam_k3_x6) + (A_mat[7, 6] * lam_k3_x7) + (A_mat[8, 6] * lam_k3_x8);
    lam_k2_x7 := 2.0 * Q_mpc[7] * (x_mpc_k2_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k3_x1) + (A_mat[2, 7] * lam_k3_x2) + (A_mat[3, 7] * lam_k3_x3) + (A_mat[4, 7] * lam_k3_x4) + (A_mat[5, 7] * lam_k3_x5) + (A_mat[6, 7] * lam_k3_x6) + (A_mat[7, 7] * lam_k3_x7) + (A_mat[8, 7] * lam_k3_x8);
    lam_k2_x8 := 2.0 * Q_mpc[8] * (x_mpc_k2_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k3_x1) + (A_mat[2, 8] * lam_k3_x2) + (A_mat[3, 8] * lam_k3_x3) + (A_mat[4, 8] * lam_k3_x4) + (A_mat[5, 8] * lam_k3_x5) + (A_mat[6, 8] * lam_k3_x6) + (A_mat[7, 8] * lam_k3_x7) + (A_mat[8, 8] * lam_k3_x8);
    lam_k1_x1 := 2.0 * Q_mpc[1] * (x_mpc_k1_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k2_x1) + (A_mat[2, 1] * lam_k2_x2) + (A_mat[3, 1] * lam_k2_x3) + (A_mat[4, 1] * lam_k2_x4) + (A_mat[5, 1] * lam_k2_x5) + (A_mat[6, 1] * lam_k2_x6) + (A_mat[7, 1] * lam_k2_x7) + (A_mat[8, 1] * lam_k2_x8);
    lam_k1_x2 := 2.0 * Q_mpc[2] * (x_mpc_k1_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k2_x1) + (A_mat[2, 2] * lam_k2_x2) + (A_mat[3, 2] * lam_k2_x3) + (A_mat[4, 2] * lam_k2_x4) + (A_mat[5, 2] * lam_k2_x5) + (A_mat[6, 2] * lam_k2_x6) + (A_mat[7, 2] * lam_k2_x7) + (A_mat[8, 2] * lam_k2_x8);
    lam_k1_x3 := 2.0 * Q_mpc[3] * (x_mpc_k1_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k2_x1) + (A_mat[2, 3] * lam_k2_x2) + (A_mat[3, 3] * lam_k2_x3) + (A_mat[4, 3] * lam_k2_x4) + (A_mat[5, 3] * lam_k2_x5) + (A_mat[6, 3] * lam_k2_x6) + (A_mat[7, 3] * lam_k2_x7) + (A_mat[8, 3] * lam_k2_x8);
    lam_k1_x4 := 2.0 * Q_mpc[4] * (x_mpc_k1_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k2_x1) + (A_mat[2, 4] * lam_k2_x2) + (A_mat[3, 4] * lam_k2_x3) + (A_mat[4, 4] * lam_k2_x4) + (A_mat[5, 4] * lam_k2_x5) + (A_mat[6, 4] * lam_k2_x6) + (A_mat[7, 4] * lam_k2_x7) + (A_mat[8, 4] * lam_k2_x8);
    lam_k1_x5 := 2.0 * Q_mpc[5] * (x_mpc_k1_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k2_x1) + (A_mat[2, 5] * lam_k2_x2) + (A_mat[3, 5] * lam_k2_x3) + (A_mat[4, 5] * lam_k2_x4) + (A_mat[5, 5] * lam_k2_x5) + (A_mat[6, 5] * lam_k2_x6) + (A_mat[7, 5] * lam_k2_x7) + (A_mat[8, 5] * lam_k2_x8);
    lam_k1_x6 := 2.0 * Q_mpc[6] * (x_mpc_k1_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k2_x1) + (A_mat[2, 6] * lam_k2_x2) + (A_mat[3, 6] * lam_k2_x3) + (A_mat[4, 6] * lam_k2_x4) + (A_mat[5, 6] * lam_k2_x5) + (A_mat[6, 6] * lam_k2_x6) + (A_mat[7, 6] * lam_k2_x7) + (A_mat[8, 6] * lam_k2_x8);
    lam_k1_x7 := 2.0 * Q_mpc[7] * (x_mpc_k1_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k2_x1) + (A_mat[2, 7] * lam_k2_x2) + (A_mat[3, 7] * lam_k2_x3) + (A_mat[4, 7] * lam_k2_x4) + (A_mat[5, 7] * lam_k2_x5) + (A_mat[6, 7] * lam_k2_x6) + (A_mat[7, 7] * lam_k2_x7) + (A_mat[8, 7] * lam_k2_x8);
    lam_k1_x8 := 2.0 * Q_mpc[8] * (x_mpc_k1_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k2_x1) + (A_mat[2, 8] * lam_k2_x2) + (A_mat[3, 8] * lam_k2_x3) + (A_mat[4, 8] * lam_k2_x4) + (A_mat[5, 8] * lam_k2_x5) + (A_mat[6, 8] * lam_k2_x6) + (A_mat[7, 8] * lam_k2_x7) + (A_mat[8, 8] * lam_k2_x8);

    (* Step 2.3: Control Gradient Assembly, PGD Update, Box & Slew Projection *)
    rMPC_GradNorm := 0.0;
    g_mpc_k0_u1 := (2.0 * R_mpc[1] * u_mpc_k0_u1) + (2.0 * S_mpc[1] * (u_mpc_k0_u1 - u_curr[1])) - 2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1) + (B_mat[1, 1] * lam_k1_x1) + (B_mat[2, 1] * lam_k1_x2) + (B_mat[3, 1] * lam_k1_x3) + (B_mat[4, 1] * lam_k1_x4) + (B_mat[5, 1] * lam_k1_x5) + (B_mat[6, 1] * lam_k1_x6) + (B_mat[7, 1] * lam_k1_x7) + (B_mat[8, 1] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u1 * g_mpc_k0_u1);
    u_mpc_k0_u1 := u_mpc_k0_u1 - (rMPC_PGD_Alpha * g_mpc_k0_u1);
    IF u_mpc_k0_u1 < u_min[1] THEN u_mpc_k0_u1 := u_min[1]; ELSIF u_mpc_k0_u1 > u_max[1] THEN u_mpc_k0_u1 := u_max[1]; END_IF;
    IF (u_mpc_k0_u1 - u_curr[1]) > du_max[1] THEN u_mpc_k0_u1 := u_curr[1] + du_max[1]; ELSIF (u_mpc_k0_u1 - u_curr[1]) < (-du_max[1]) THEN u_mpc_k0_u1 := u_curr[1] - du_max[1]; END_IF;
    g_mpc_k0_u2 := (2.0 * R_mpc[2] * u_mpc_k0_u2) + (2.0 * S_mpc[2] * (u_mpc_k0_u2 - u_curr[2])) - 2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2) + (B_mat[1, 2] * lam_k1_x1) + (B_mat[2, 2] * lam_k1_x2) + (B_mat[3, 2] * lam_k1_x3) + (B_mat[4, 2] * lam_k1_x4) + (B_mat[5, 2] * lam_k1_x5) + (B_mat[6, 2] * lam_k1_x6) + (B_mat[7, 2] * lam_k1_x7) + (B_mat[8, 2] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u2 * g_mpc_k0_u2);
    u_mpc_k0_u2 := u_mpc_k0_u2 - (rMPC_PGD_Alpha * g_mpc_k0_u2);
    IF u_mpc_k0_u2 < u_min[2] THEN u_mpc_k0_u2 := u_min[2]; ELSIF u_mpc_k0_u2 > u_max[2] THEN u_mpc_k0_u2 := u_max[2]; END_IF;
    IF (u_mpc_k0_u2 - u_curr[2]) > du_max[2] THEN u_mpc_k0_u2 := u_curr[2] + du_max[2]; ELSIF (u_mpc_k0_u2 - u_curr[2]) < (-du_max[2]) THEN u_mpc_k0_u2 := u_curr[2] - du_max[2]; END_IF;
    g_mpc_k0_u3 := (2.0 * R_mpc[3] * u_mpc_k0_u3) + (2.0 * S_mpc[3] * (u_mpc_k0_u3 - u_curr[3])) - 2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3) + (B_mat[1, 3] * lam_k1_x1) + (B_mat[2, 3] * lam_k1_x2) + (B_mat[3, 3] * lam_k1_x3) + (B_mat[4, 3] * lam_k1_x4) + (B_mat[5, 3] * lam_k1_x5) + (B_mat[6, 3] * lam_k1_x6) + (B_mat[7, 3] * lam_k1_x7) + (B_mat[8, 3] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u3 * g_mpc_k0_u3);
    u_mpc_k0_u3 := u_mpc_k0_u3 - (rMPC_PGD_Alpha * g_mpc_k0_u3);
    IF u_mpc_k0_u3 < u_min[3] THEN u_mpc_k0_u3 := u_min[3]; ELSIF u_mpc_k0_u3 > u_max[3] THEN u_mpc_k0_u3 := u_max[3]; END_IF;
    IF (u_mpc_k0_u3 - u_curr[3]) > du_max[3] THEN u_mpc_k0_u3 := u_curr[3] + du_max[3]; ELSIF (u_mpc_k0_u3 - u_curr[3]) < (-du_max[3]) THEN u_mpc_k0_u3 := u_curr[3] - du_max[3]; END_IF;
    g_mpc_k0_u4 := (2.0 * R_mpc[4] * u_mpc_k0_u4) + (2.0 * S_mpc[4] * (u_mpc_k0_u4 - u_curr[4])) - 2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4) + (B_mat[1, 4] * lam_k1_x1) + (B_mat[2, 4] * lam_k1_x2) + (B_mat[3, 4] * lam_k1_x3) + (B_mat[4, 4] * lam_k1_x4) + (B_mat[5, 4] * lam_k1_x5) + (B_mat[6, 4] * lam_k1_x6) + (B_mat[7, 4] * lam_k1_x7) + (B_mat[8, 4] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u4 * g_mpc_k0_u4);
    u_mpc_k0_u4 := u_mpc_k0_u4 - (rMPC_PGD_Alpha * g_mpc_k0_u4);
    IF u_mpc_k0_u4 < u_min[4] THEN u_mpc_k0_u4 := u_min[4]; ELSIF u_mpc_k0_u4 > u_max[4] THEN u_mpc_k0_u4 := u_max[4]; END_IF;
    IF (u_mpc_k0_u4 - u_curr[4]) > du_max[4] THEN u_mpc_k0_u4 := u_curr[4] + du_max[4]; ELSIF (u_mpc_k0_u4 - u_curr[4]) < (-du_max[4]) THEN u_mpc_k0_u4 := u_curr[4] - du_max[4]; END_IF;
    g_mpc_k0_u5 := (2.0 * R_mpc[5] * u_mpc_k0_u5) + (2.0 * S_mpc[5] * (u_mpc_k0_u5 - u_curr[5])) - 2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5) + (B_mat[1, 5] * lam_k1_x1) + (B_mat[2, 5] * lam_k1_x2) + (B_mat[3, 5] * lam_k1_x3) + (B_mat[4, 5] * lam_k1_x4) + (B_mat[5, 5] * lam_k1_x5) + (B_mat[6, 5] * lam_k1_x6) + (B_mat[7, 5] * lam_k1_x7) + (B_mat[8, 5] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u5 * g_mpc_k0_u5);
    u_mpc_k0_u5 := u_mpc_k0_u5 - (rMPC_PGD_Alpha * g_mpc_k0_u5);
    IF u_mpc_k0_u5 < u_min[5] THEN u_mpc_k0_u5 := u_min[5]; ELSIF u_mpc_k0_u5 > u_max[5] THEN u_mpc_k0_u5 := u_max[5]; END_IF;
    IF (u_mpc_k0_u5 - u_curr[5]) > du_max[5] THEN u_mpc_k0_u5 := u_curr[5] + du_max[5]; ELSIF (u_mpc_k0_u5 - u_curr[5]) < (-du_max[5]) THEN u_mpc_k0_u5 := u_curr[5] - du_max[5]; END_IF;
    g_mpc_k0_u6 := (2.0 * R_mpc[6] * u_mpc_k0_u6) + (2.0 * S_mpc[6] * (u_mpc_k0_u6 - u_curr[6])) - 2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6) + (B_mat[1, 6] * lam_k1_x1) + (B_mat[2, 6] * lam_k1_x2) + (B_mat[3, 6] * lam_k1_x3) + (B_mat[4, 6] * lam_k1_x4) + (B_mat[5, 6] * lam_k1_x5) + (B_mat[6, 6] * lam_k1_x6) + (B_mat[7, 6] * lam_k1_x7) + (B_mat[8, 6] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u6 * g_mpc_k0_u6);
    u_mpc_k0_u6 := u_mpc_k0_u6 - (rMPC_PGD_Alpha * g_mpc_k0_u6);
    IF u_mpc_k0_u6 < u_min[6] THEN u_mpc_k0_u6 := u_min[6]; ELSIF u_mpc_k0_u6 > u_max[6] THEN u_mpc_k0_u6 := u_max[6]; END_IF;
    IF (u_mpc_k0_u6 - u_curr[6]) > du_max[6] THEN u_mpc_k0_u6 := u_curr[6] + du_max[6]; ELSIF (u_mpc_k0_u6 - u_curr[6]) < (-du_max[6]) THEN u_mpc_k0_u6 := u_curr[6] - du_max[6]; END_IF;
    g_mpc_k1_u1 := (2.0 * R_mpc[1] * u_mpc_k1_u1) + (2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1)) - 2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1) + (B_mat[1, 1] * lam_k2_x1) + (B_mat[2, 1] * lam_k2_x2) + (B_mat[3, 1] * lam_k2_x3) + (B_mat[4, 1] * lam_k2_x4) + (B_mat[5, 1] * lam_k2_x5) + (B_mat[6, 1] * lam_k2_x6) + (B_mat[7, 1] * lam_k2_x7) + (B_mat[8, 1] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u1 * g_mpc_k1_u1);
    u_mpc_k1_u1 := u_mpc_k1_u1 - (rMPC_PGD_Alpha * g_mpc_k1_u1);
    IF u_mpc_k1_u1 < u_min[1] THEN u_mpc_k1_u1 := u_min[1]; ELSIF u_mpc_k1_u1 > u_max[1] THEN u_mpc_k1_u1 := u_max[1]; END_IF;
    IF (u_mpc_k1_u1 - u_mpc_k0_u1) > du_max[1] THEN u_mpc_k1_u1 := u_mpc_k0_u1 + du_max[1]; ELSIF (u_mpc_k1_u1 - u_mpc_k0_u1) < (-du_max[1]) THEN u_mpc_k1_u1 := u_mpc_k0_u1 - du_max[1]; END_IF;
    g_mpc_k1_u2 := (2.0 * R_mpc[2] * u_mpc_k1_u2) + (2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2)) - 2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2) + (B_mat[1, 2] * lam_k2_x1) + (B_mat[2, 2] * lam_k2_x2) + (B_mat[3, 2] * lam_k2_x3) + (B_mat[4, 2] * lam_k2_x4) + (B_mat[5, 2] * lam_k2_x5) + (B_mat[6, 2] * lam_k2_x6) + (B_mat[7, 2] * lam_k2_x7) + (B_mat[8, 2] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u2 * g_mpc_k1_u2);
    u_mpc_k1_u2 := u_mpc_k1_u2 - (rMPC_PGD_Alpha * g_mpc_k1_u2);
    IF u_mpc_k1_u2 < u_min[2] THEN u_mpc_k1_u2 := u_min[2]; ELSIF u_mpc_k1_u2 > u_max[2] THEN u_mpc_k1_u2 := u_max[2]; END_IF;
    IF (u_mpc_k1_u2 - u_mpc_k0_u2) > du_max[2] THEN u_mpc_k1_u2 := u_mpc_k0_u2 + du_max[2]; ELSIF (u_mpc_k1_u2 - u_mpc_k0_u2) < (-du_max[2]) THEN u_mpc_k1_u2 := u_mpc_k0_u2 - du_max[2]; END_IF;
    g_mpc_k1_u3 := (2.0 * R_mpc[3] * u_mpc_k1_u3) + (2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3)) - 2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3) + (B_mat[1, 3] * lam_k2_x1) + (B_mat[2, 3] * lam_k2_x2) + (B_mat[3, 3] * lam_k2_x3) + (B_mat[4, 3] * lam_k2_x4) + (B_mat[5, 3] * lam_k2_x5) + (B_mat[6, 3] * lam_k2_x6) + (B_mat[7, 3] * lam_k2_x7) + (B_mat[8, 3] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u3 * g_mpc_k1_u3);
    u_mpc_k1_u3 := u_mpc_k1_u3 - (rMPC_PGD_Alpha * g_mpc_k1_u3);
    IF u_mpc_k1_u3 < u_min[3] THEN u_mpc_k1_u3 := u_min[3]; ELSIF u_mpc_k1_u3 > u_max[3] THEN u_mpc_k1_u3 := u_max[3]; END_IF;
    IF (u_mpc_k1_u3 - u_mpc_k0_u3) > du_max[3] THEN u_mpc_k1_u3 := u_mpc_k0_u3 + du_max[3]; ELSIF (u_mpc_k1_u3 - u_mpc_k0_u3) < (-du_max[3]) THEN u_mpc_k1_u3 := u_mpc_k0_u3 - du_max[3]; END_IF;
    g_mpc_k1_u4 := (2.0 * R_mpc[4] * u_mpc_k1_u4) + (2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4)) - 2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4) + (B_mat[1, 4] * lam_k2_x1) + (B_mat[2, 4] * lam_k2_x2) + (B_mat[3, 4] * lam_k2_x3) + (B_mat[4, 4] * lam_k2_x4) + (B_mat[5, 4] * lam_k2_x5) + (B_mat[6, 4] * lam_k2_x6) + (B_mat[7, 4] * lam_k2_x7) + (B_mat[8, 4] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u4 * g_mpc_k1_u4);
    u_mpc_k1_u4 := u_mpc_k1_u4 - (rMPC_PGD_Alpha * g_mpc_k1_u4);
    IF u_mpc_k1_u4 < u_min[4] THEN u_mpc_k1_u4 := u_min[4]; ELSIF u_mpc_k1_u4 > u_max[4] THEN u_mpc_k1_u4 := u_max[4]; END_IF;
    IF (u_mpc_k1_u4 - u_mpc_k0_u4) > du_max[4] THEN u_mpc_k1_u4 := u_mpc_k0_u4 + du_max[4]; ELSIF (u_mpc_k1_u4 - u_mpc_k0_u4) < (-du_max[4]) THEN u_mpc_k1_u4 := u_mpc_k0_u4 - du_max[4]; END_IF;
    g_mpc_k1_u5 := (2.0 * R_mpc[5] * u_mpc_k1_u5) + (2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5)) - 2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5) + (B_mat[1, 5] * lam_k2_x1) + (B_mat[2, 5] * lam_k2_x2) + (B_mat[3, 5] * lam_k2_x3) + (B_mat[4, 5] * lam_k2_x4) + (B_mat[5, 5] * lam_k2_x5) + (B_mat[6, 5] * lam_k2_x6) + (B_mat[7, 5] * lam_k2_x7) + (B_mat[8, 5] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u5 * g_mpc_k1_u5);
    u_mpc_k1_u5 := u_mpc_k1_u5 - (rMPC_PGD_Alpha * g_mpc_k1_u5);
    IF u_mpc_k1_u5 < u_min[5] THEN u_mpc_k1_u5 := u_min[5]; ELSIF u_mpc_k1_u5 > u_max[5] THEN u_mpc_k1_u5 := u_max[5]; END_IF;
    IF (u_mpc_k1_u5 - u_mpc_k0_u5) > du_max[5] THEN u_mpc_k1_u5 := u_mpc_k0_u5 + du_max[5]; ELSIF (u_mpc_k1_u5 - u_mpc_k0_u5) < (-du_max[5]) THEN u_mpc_k1_u5 := u_mpc_k0_u5 - du_max[5]; END_IF;
    g_mpc_k1_u6 := (2.0 * R_mpc[6] * u_mpc_k1_u6) + (2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6)) - 2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6) + (B_mat[1, 6] * lam_k2_x1) + (B_mat[2, 6] * lam_k2_x2) + (B_mat[3, 6] * lam_k2_x3) + (B_mat[4, 6] * lam_k2_x4) + (B_mat[5, 6] * lam_k2_x5) + (B_mat[6, 6] * lam_k2_x6) + (B_mat[7, 6] * lam_k2_x7) + (B_mat[8, 6] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u6 * g_mpc_k1_u6);
    u_mpc_k1_u6 := u_mpc_k1_u6 - (rMPC_PGD_Alpha * g_mpc_k1_u6);
    IF u_mpc_k1_u6 < u_min[6] THEN u_mpc_k1_u6 := u_min[6]; ELSIF u_mpc_k1_u6 > u_max[6] THEN u_mpc_k1_u6 := u_max[6]; END_IF;
    IF (u_mpc_k1_u6 - u_mpc_k0_u6) > du_max[6] THEN u_mpc_k1_u6 := u_mpc_k0_u6 + du_max[6]; ELSIF (u_mpc_k1_u6 - u_mpc_k0_u6) < (-du_max[6]) THEN u_mpc_k1_u6 := u_mpc_k0_u6 - du_max[6]; END_IF;
    g_mpc_k2_u1 := (2.0 * R_mpc[1] * u_mpc_k2_u1) + (2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1)) - 2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1) + (B_mat[1, 1] * lam_k3_x1) + (B_mat[2, 1] * lam_k3_x2) + (B_mat[3, 1] * lam_k3_x3) + (B_mat[4, 1] * lam_k3_x4) + (B_mat[5, 1] * lam_k3_x5) + (B_mat[6, 1] * lam_k3_x6) + (B_mat[7, 1] * lam_k3_x7) + (B_mat[8, 1] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u1 * g_mpc_k2_u1);
    u_mpc_k2_u1 := u_mpc_k2_u1 - (rMPC_PGD_Alpha * g_mpc_k2_u1);
    IF u_mpc_k2_u1 < u_min[1] THEN u_mpc_k2_u1 := u_min[1]; ELSIF u_mpc_k2_u1 > u_max[1] THEN u_mpc_k2_u1 := u_max[1]; END_IF;
    IF (u_mpc_k2_u1 - u_mpc_k1_u1) > du_max[1] THEN u_mpc_k2_u1 := u_mpc_k1_u1 + du_max[1]; ELSIF (u_mpc_k2_u1 - u_mpc_k1_u1) < (-du_max[1]) THEN u_mpc_k2_u1 := u_mpc_k1_u1 - du_max[1]; END_IF;
    g_mpc_k2_u2 := (2.0 * R_mpc[2] * u_mpc_k2_u2) + (2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2)) - 2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2) + (B_mat[1, 2] * lam_k3_x1) + (B_mat[2, 2] * lam_k3_x2) + (B_mat[3, 2] * lam_k3_x3) + (B_mat[4, 2] * lam_k3_x4) + (B_mat[5, 2] * lam_k3_x5) + (B_mat[6, 2] * lam_k3_x6) + (B_mat[7, 2] * lam_k3_x7) + (B_mat[8, 2] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u2 * g_mpc_k2_u2);
    u_mpc_k2_u2 := u_mpc_k2_u2 - (rMPC_PGD_Alpha * g_mpc_k2_u2);
    IF u_mpc_k2_u2 < u_min[2] THEN u_mpc_k2_u2 := u_min[2]; ELSIF u_mpc_k2_u2 > u_max[2] THEN u_mpc_k2_u2 := u_max[2]; END_IF;
    IF (u_mpc_k2_u2 - u_mpc_k1_u2) > du_max[2] THEN u_mpc_k2_u2 := u_mpc_k1_u2 + du_max[2]; ELSIF (u_mpc_k2_u2 - u_mpc_k1_u2) < (-du_max[2]) THEN u_mpc_k2_u2 := u_mpc_k1_u2 - du_max[2]; END_IF;
    g_mpc_k2_u3 := (2.0 * R_mpc[3] * u_mpc_k2_u3) + (2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3)) - 2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3) + (B_mat[1, 3] * lam_k3_x1) + (B_mat[2, 3] * lam_k3_x2) + (B_mat[3, 3] * lam_k3_x3) + (B_mat[4, 3] * lam_k3_x4) + (B_mat[5, 3] * lam_k3_x5) + (B_mat[6, 3] * lam_k3_x6) + (B_mat[7, 3] * lam_k3_x7) + (B_mat[8, 3] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u3 * g_mpc_k2_u3);
    u_mpc_k2_u3 := u_mpc_k2_u3 - (rMPC_PGD_Alpha * g_mpc_k2_u3);
    IF u_mpc_k2_u3 < u_min[3] THEN u_mpc_k2_u3 := u_min[3]; ELSIF u_mpc_k2_u3 > u_max[3] THEN u_mpc_k2_u3 := u_max[3]; END_IF;
    IF (u_mpc_k2_u3 - u_mpc_k1_u3) > du_max[3] THEN u_mpc_k2_u3 := u_mpc_k1_u3 + du_max[3]; ELSIF (u_mpc_k2_u3 - u_mpc_k1_u3) < (-du_max[3]) THEN u_mpc_k2_u3 := u_mpc_k1_u3 - du_max[3]; END_IF;
    g_mpc_k2_u4 := (2.0 * R_mpc[4] * u_mpc_k2_u4) + (2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4)) - 2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4) + (B_mat[1, 4] * lam_k3_x1) + (B_mat[2, 4] * lam_k3_x2) + (B_mat[3, 4] * lam_k3_x3) + (B_mat[4, 4] * lam_k3_x4) + (B_mat[5, 4] * lam_k3_x5) + (B_mat[6, 4] * lam_k3_x6) + (B_mat[7, 4] * lam_k3_x7) + (B_mat[8, 4] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u4 * g_mpc_k2_u4);
    u_mpc_k2_u4 := u_mpc_k2_u4 - (rMPC_PGD_Alpha * g_mpc_k2_u4);
    IF u_mpc_k2_u4 < u_min[4] THEN u_mpc_k2_u4 := u_min[4]; ELSIF u_mpc_k2_u4 > u_max[4] THEN u_mpc_k2_u4 := u_max[4]; END_IF;
    IF (u_mpc_k2_u4 - u_mpc_k1_u4) > du_max[4] THEN u_mpc_k2_u4 := u_mpc_k1_u4 + du_max[4]; ELSIF (u_mpc_k2_u4 - u_mpc_k1_u4) < (-du_max[4]) THEN u_mpc_k2_u4 := u_mpc_k1_u4 - du_max[4]; END_IF;
    g_mpc_k2_u5 := (2.0 * R_mpc[5] * u_mpc_k2_u5) + (2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5)) - 2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5) + (B_mat[1, 5] * lam_k3_x1) + (B_mat[2, 5] * lam_k3_x2) + (B_mat[3, 5] * lam_k3_x3) + (B_mat[4, 5] * lam_k3_x4) + (B_mat[5, 5] * lam_k3_x5) + (B_mat[6, 5] * lam_k3_x6) + (B_mat[7, 5] * lam_k3_x7) + (B_mat[8, 5] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u5 * g_mpc_k2_u5);
    u_mpc_k2_u5 := u_mpc_k2_u5 - (rMPC_PGD_Alpha * g_mpc_k2_u5);
    IF u_mpc_k2_u5 < u_min[5] THEN u_mpc_k2_u5 := u_min[5]; ELSIF u_mpc_k2_u5 > u_max[5] THEN u_mpc_k2_u5 := u_max[5]; END_IF;
    IF (u_mpc_k2_u5 - u_mpc_k1_u5) > du_max[5] THEN u_mpc_k2_u5 := u_mpc_k1_u5 + du_max[5]; ELSIF (u_mpc_k2_u5 - u_mpc_k1_u5) < (-du_max[5]) THEN u_mpc_k2_u5 := u_mpc_k1_u5 - du_max[5]; END_IF;
    g_mpc_k2_u6 := (2.0 * R_mpc[6] * u_mpc_k2_u6) + (2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6)) - 2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6) + (B_mat[1, 6] * lam_k3_x1) + (B_mat[2, 6] * lam_k3_x2) + (B_mat[3, 6] * lam_k3_x3) + (B_mat[4, 6] * lam_k3_x4) + (B_mat[5, 6] * lam_k3_x5) + (B_mat[6, 6] * lam_k3_x6) + (B_mat[7, 6] * lam_k3_x7) + (B_mat[8, 6] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u6 * g_mpc_k2_u6);
    u_mpc_k2_u6 := u_mpc_k2_u6 - (rMPC_PGD_Alpha * g_mpc_k2_u6);
    IF u_mpc_k2_u6 < u_min[6] THEN u_mpc_k2_u6 := u_min[6]; ELSIF u_mpc_k2_u6 > u_max[6] THEN u_mpc_k2_u6 := u_max[6]; END_IF;
    IF (u_mpc_k2_u6 - u_mpc_k1_u6) > du_max[6] THEN u_mpc_k2_u6 := u_mpc_k1_u6 + du_max[6]; ELSIF (u_mpc_k2_u6 - u_mpc_k1_u6) < (-du_max[6]) THEN u_mpc_k2_u6 := u_mpc_k1_u6 - du_max[6]; END_IF;
    g_mpc_k3_u1 := (2.0 * R_mpc[1] * u_mpc_k3_u1) + (2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1)) - 2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1) + (B_mat[1, 1] * lam_k4_x1) + (B_mat[2, 1] * lam_k4_x2) + (B_mat[3, 1] * lam_k4_x3) + (B_mat[4, 1] * lam_k4_x4) + (B_mat[5, 1] * lam_k4_x5) + (B_mat[6, 1] * lam_k4_x6) + (B_mat[7, 1] * lam_k4_x7) + (B_mat[8, 1] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u1 * g_mpc_k3_u1);
    u_mpc_k3_u1 := u_mpc_k3_u1 - (rMPC_PGD_Alpha * g_mpc_k3_u1);
    IF u_mpc_k3_u1 < u_min[1] THEN u_mpc_k3_u1 := u_min[1]; ELSIF u_mpc_k3_u1 > u_max[1] THEN u_mpc_k3_u1 := u_max[1]; END_IF;
    IF (u_mpc_k3_u1 - u_mpc_k2_u1) > du_max[1] THEN u_mpc_k3_u1 := u_mpc_k2_u1 + du_max[1]; ELSIF (u_mpc_k3_u1 - u_mpc_k2_u1) < (-du_max[1]) THEN u_mpc_k3_u1 := u_mpc_k2_u1 - du_max[1]; END_IF;
    g_mpc_k3_u2 := (2.0 * R_mpc[2] * u_mpc_k3_u2) + (2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2)) - 2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2) + (B_mat[1, 2] * lam_k4_x1) + (B_mat[2, 2] * lam_k4_x2) + (B_mat[3, 2] * lam_k4_x3) + (B_mat[4, 2] * lam_k4_x4) + (B_mat[5, 2] * lam_k4_x5) + (B_mat[6, 2] * lam_k4_x6) + (B_mat[7, 2] * lam_k4_x7) + (B_mat[8, 2] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u2 * g_mpc_k3_u2);
    u_mpc_k3_u2 := u_mpc_k3_u2 - (rMPC_PGD_Alpha * g_mpc_k3_u2);
    IF u_mpc_k3_u2 < u_min[2] THEN u_mpc_k3_u2 := u_min[2]; ELSIF u_mpc_k3_u2 > u_max[2] THEN u_mpc_k3_u2 := u_max[2]; END_IF;
    IF (u_mpc_k3_u2 - u_mpc_k2_u2) > du_max[2] THEN u_mpc_k3_u2 := u_mpc_k2_u2 + du_max[2]; ELSIF (u_mpc_k3_u2 - u_mpc_k2_u2) < (-du_max[2]) THEN u_mpc_k3_u2 := u_mpc_k2_u2 - du_max[2]; END_IF;
    g_mpc_k3_u3 := (2.0 * R_mpc[3] * u_mpc_k3_u3) + (2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3)) - 2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3) + (B_mat[1, 3] * lam_k4_x1) + (B_mat[2, 3] * lam_k4_x2) + (B_mat[3, 3] * lam_k4_x3) + (B_mat[4, 3] * lam_k4_x4) + (B_mat[5, 3] * lam_k4_x5) + (B_mat[6, 3] * lam_k4_x6) + (B_mat[7, 3] * lam_k4_x7) + (B_mat[8, 3] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u3 * g_mpc_k3_u3);
    u_mpc_k3_u3 := u_mpc_k3_u3 - (rMPC_PGD_Alpha * g_mpc_k3_u3);
    IF u_mpc_k3_u3 < u_min[3] THEN u_mpc_k3_u3 := u_min[3]; ELSIF u_mpc_k3_u3 > u_max[3] THEN u_mpc_k3_u3 := u_max[3]; END_IF;
    IF (u_mpc_k3_u3 - u_mpc_k2_u3) > du_max[3] THEN u_mpc_k3_u3 := u_mpc_k2_u3 + du_max[3]; ELSIF (u_mpc_k3_u3 - u_mpc_k2_u3) < (-du_max[3]) THEN u_mpc_k3_u3 := u_mpc_k2_u3 - du_max[3]; END_IF;
    g_mpc_k3_u4 := (2.0 * R_mpc[4] * u_mpc_k3_u4) + (2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4)) - 2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4) + (B_mat[1, 4] * lam_k4_x1) + (B_mat[2, 4] * lam_k4_x2) + (B_mat[3, 4] * lam_k4_x3) + (B_mat[4, 4] * lam_k4_x4) + (B_mat[5, 4] * lam_k4_x5) + (B_mat[6, 4] * lam_k4_x6) + (B_mat[7, 4] * lam_k4_x7) + (B_mat[8, 4] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u4 * g_mpc_k3_u4);
    u_mpc_k3_u4 := u_mpc_k3_u4 - (rMPC_PGD_Alpha * g_mpc_k3_u4);
    IF u_mpc_k3_u4 < u_min[4] THEN u_mpc_k3_u4 := u_min[4]; ELSIF u_mpc_k3_u4 > u_max[4] THEN u_mpc_k3_u4 := u_max[4]; END_IF;
    IF (u_mpc_k3_u4 - u_mpc_k2_u4) > du_max[4] THEN u_mpc_k3_u4 := u_mpc_k2_u4 + du_max[4]; ELSIF (u_mpc_k3_u4 - u_mpc_k2_u4) < (-du_max[4]) THEN u_mpc_k3_u4 := u_mpc_k2_u4 - du_max[4]; END_IF;
    g_mpc_k3_u5 := (2.0 * R_mpc[5] * u_mpc_k3_u5) + (2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5)) - 2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5) + (B_mat[1, 5] * lam_k4_x1) + (B_mat[2, 5] * lam_k4_x2) + (B_mat[3, 5] * lam_k4_x3) + (B_mat[4, 5] * lam_k4_x4) + (B_mat[5, 5] * lam_k4_x5) + (B_mat[6, 5] * lam_k4_x6) + (B_mat[7, 5] * lam_k4_x7) + (B_mat[8, 5] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u5 * g_mpc_k3_u5);
    u_mpc_k3_u5 := u_mpc_k3_u5 - (rMPC_PGD_Alpha * g_mpc_k3_u5);
    IF u_mpc_k3_u5 < u_min[5] THEN u_mpc_k3_u5 := u_min[5]; ELSIF u_mpc_k3_u5 > u_max[5] THEN u_mpc_k3_u5 := u_max[5]; END_IF;
    IF (u_mpc_k3_u5 - u_mpc_k2_u5) > du_max[5] THEN u_mpc_k3_u5 := u_mpc_k2_u5 + du_max[5]; ELSIF (u_mpc_k3_u5 - u_mpc_k2_u5) < (-du_max[5]) THEN u_mpc_k3_u5 := u_mpc_k2_u5 - du_max[5]; END_IF;
    g_mpc_k3_u6 := (2.0 * R_mpc[6] * u_mpc_k3_u6) + (2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6)) - 2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6) + (B_mat[1, 6] * lam_k4_x1) + (B_mat[2, 6] * lam_k4_x2) + (B_mat[3, 6] * lam_k4_x3) + (B_mat[4, 6] * lam_k4_x4) + (B_mat[5, 6] * lam_k4_x5) + (B_mat[6, 6] * lam_k4_x6) + (B_mat[7, 6] * lam_k4_x7) + (B_mat[8, 6] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u6 * g_mpc_k3_u6);
    u_mpc_k3_u6 := u_mpc_k3_u6 - (rMPC_PGD_Alpha * g_mpc_k3_u6);
    IF u_mpc_k3_u6 < u_min[6] THEN u_mpc_k3_u6 := u_min[6]; ELSIF u_mpc_k3_u6 > u_max[6] THEN u_mpc_k3_u6 := u_max[6]; END_IF;
    IF (u_mpc_k3_u6 - u_mpc_k2_u6) > du_max[6] THEN u_mpc_k3_u6 := u_mpc_k2_u6 + du_max[6]; ELSIF (u_mpc_k3_u6 - u_mpc_k2_u6) < (-du_max[6]) THEN u_mpc_k3_u6 := u_mpc_k2_u6 - du_max[6]; END_IF;
    g_mpc_k4_u1 := (2.0 * R_mpc[1] * u_mpc_k4_u1) + (2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1)) - 2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1) + (B_mat[1, 1] * lam_k5_x1) + (B_mat[2, 1] * lam_k5_x2) + (B_mat[3, 1] * lam_k5_x3) + (B_mat[4, 1] * lam_k5_x4) + (B_mat[5, 1] * lam_k5_x5) + (B_mat[6, 1] * lam_k5_x6) + (B_mat[7, 1] * lam_k5_x7) + (B_mat[8, 1] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u1 * g_mpc_k4_u1);
    u_mpc_k4_u1 := u_mpc_k4_u1 - (rMPC_PGD_Alpha * g_mpc_k4_u1);
    IF u_mpc_k4_u1 < u_min[1] THEN u_mpc_k4_u1 := u_min[1]; ELSIF u_mpc_k4_u1 > u_max[1] THEN u_mpc_k4_u1 := u_max[1]; END_IF;
    IF (u_mpc_k4_u1 - u_mpc_k3_u1) > du_max[1] THEN u_mpc_k4_u1 := u_mpc_k3_u1 + du_max[1]; ELSIF (u_mpc_k4_u1 - u_mpc_k3_u1) < (-du_max[1]) THEN u_mpc_k4_u1 := u_mpc_k3_u1 - du_max[1]; END_IF;
    g_mpc_k4_u2 := (2.0 * R_mpc[2] * u_mpc_k4_u2) + (2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2)) - 2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2) + (B_mat[1, 2] * lam_k5_x1) + (B_mat[2, 2] * lam_k5_x2) + (B_mat[3, 2] * lam_k5_x3) + (B_mat[4, 2] * lam_k5_x4) + (B_mat[5, 2] * lam_k5_x5) + (B_mat[6, 2] * lam_k5_x6) + (B_mat[7, 2] * lam_k5_x7) + (B_mat[8, 2] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u2 * g_mpc_k4_u2);
    u_mpc_k4_u2 := u_mpc_k4_u2 - (rMPC_PGD_Alpha * g_mpc_k4_u2);
    IF u_mpc_k4_u2 < u_min[2] THEN u_mpc_k4_u2 := u_min[2]; ELSIF u_mpc_k4_u2 > u_max[2] THEN u_mpc_k4_u2 := u_max[2]; END_IF;
    IF (u_mpc_k4_u2 - u_mpc_k3_u2) > du_max[2] THEN u_mpc_k4_u2 := u_mpc_k3_u2 + du_max[2]; ELSIF (u_mpc_k4_u2 - u_mpc_k3_u2) < (-du_max[2]) THEN u_mpc_k4_u2 := u_mpc_k3_u2 - du_max[2]; END_IF;
    g_mpc_k4_u3 := (2.0 * R_mpc[3] * u_mpc_k4_u3) + (2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3)) - 2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3) + (B_mat[1, 3] * lam_k5_x1) + (B_mat[2, 3] * lam_k5_x2) + (B_mat[3, 3] * lam_k5_x3) + (B_mat[4, 3] * lam_k5_x4) + (B_mat[5, 3] * lam_k5_x5) + (B_mat[6, 3] * lam_k5_x6) + (B_mat[7, 3] * lam_k5_x7) + (B_mat[8, 3] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u3 * g_mpc_k4_u3);
    u_mpc_k4_u3 := u_mpc_k4_u3 - (rMPC_PGD_Alpha * g_mpc_k4_u3);
    IF u_mpc_k4_u3 < u_min[3] THEN u_mpc_k4_u3 := u_min[3]; ELSIF u_mpc_k4_u3 > u_max[3] THEN u_mpc_k4_u3 := u_max[3]; END_IF;
    IF (u_mpc_k4_u3 - u_mpc_k3_u3) > du_max[3] THEN u_mpc_k4_u3 := u_mpc_k3_u3 + du_max[3]; ELSIF (u_mpc_k4_u3 - u_mpc_k3_u3) < (-du_max[3]) THEN u_mpc_k4_u3 := u_mpc_k3_u3 - du_max[3]; END_IF;
    g_mpc_k4_u4 := (2.0 * R_mpc[4] * u_mpc_k4_u4) + (2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4)) - 2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4) + (B_mat[1, 4] * lam_k5_x1) + (B_mat[2, 4] * lam_k5_x2) + (B_mat[3, 4] * lam_k5_x3) + (B_mat[4, 4] * lam_k5_x4) + (B_mat[5, 4] * lam_k5_x5) + (B_mat[6, 4] * lam_k5_x6) + (B_mat[7, 4] * lam_k5_x7) + (B_mat[8, 4] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u4 * g_mpc_k4_u4);
    u_mpc_k4_u4 := u_mpc_k4_u4 - (rMPC_PGD_Alpha * g_mpc_k4_u4);
    IF u_mpc_k4_u4 < u_min[4] THEN u_mpc_k4_u4 := u_min[4]; ELSIF u_mpc_k4_u4 > u_max[4] THEN u_mpc_k4_u4 := u_max[4]; END_IF;
    IF (u_mpc_k4_u4 - u_mpc_k3_u4) > du_max[4] THEN u_mpc_k4_u4 := u_mpc_k3_u4 + du_max[4]; ELSIF (u_mpc_k4_u4 - u_mpc_k3_u4) < (-du_max[4]) THEN u_mpc_k4_u4 := u_mpc_k3_u4 - du_max[4]; END_IF;
    g_mpc_k4_u5 := (2.0 * R_mpc[5] * u_mpc_k4_u5) + (2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5)) - 2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5) + (B_mat[1, 5] * lam_k5_x1) + (B_mat[2, 5] * lam_k5_x2) + (B_mat[3, 5] * lam_k5_x3) + (B_mat[4, 5] * lam_k5_x4) + (B_mat[5, 5] * lam_k5_x5) + (B_mat[6, 5] * lam_k5_x6) + (B_mat[7, 5] * lam_k5_x7) + (B_mat[8, 5] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u5 * g_mpc_k4_u5);
    u_mpc_k4_u5 := u_mpc_k4_u5 - (rMPC_PGD_Alpha * g_mpc_k4_u5);
    IF u_mpc_k4_u5 < u_min[5] THEN u_mpc_k4_u5 := u_min[5]; ELSIF u_mpc_k4_u5 > u_max[5] THEN u_mpc_k4_u5 := u_max[5]; END_IF;
    IF (u_mpc_k4_u5 - u_mpc_k3_u5) > du_max[5] THEN u_mpc_k4_u5 := u_mpc_k3_u5 + du_max[5]; ELSIF (u_mpc_k4_u5 - u_mpc_k3_u5) < (-du_max[5]) THEN u_mpc_k4_u5 := u_mpc_k3_u5 - du_max[5]; END_IF;
    g_mpc_k4_u6 := (2.0 * R_mpc[6] * u_mpc_k4_u6) + (2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6)) - 2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6) + (B_mat[1, 6] * lam_k5_x1) + (B_mat[2, 6] * lam_k5_x2) + (B_mat[3, 6] * lam_k5_x3) + (B_mat[4, 6] * lam_k5_x4) + (B_mat[5, 6] * lam_k5_x5) + (B_mat[6, 6] * lam_k5_x6) + (B_mat[7, 6] * lam_k5_x7) + (B_mat[8, 6] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u6 * g_mpc_k4_u6);
    u_mpc_k4_u6 := u_mpc_k4_u6 - (rMPC_PGD_Alpha * g_mpc_k4_u6);
    IF u_mpc_k4_u6 < u_min[6] THEN u_mpc_k4_u6 := u_min[6]; ELSIF u_mpc_k4_u6 > u_max[6] THEN u_mpc_k4_u6 := u_max[6]; END_IF;
    IF (u_mpc_k4_u6 - u_mpc_k3_u6) > du_max[6] THEN u_mpc_k4_u6 := u_mpc_k3_u6 + du_max[6]; ELSIF (u_mpc_k4_u6 - u_mpc_k3_u6) < (-du_max[6]) THEN u_mpc_k4_u6 := u_mpc_k3_u6 - du_max[6]; END_IF;
    g_mpc_k5_u1 := (2.0 * R_mpc[1] * u_mpc_k5_u1) + (2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1)) - 2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1) + (B_mat[1, 1] * lam_k6_x1) + (B_mat[2, 1] * lam_k6_x2) + (B_mat[3, 1] * lam_k6_x3) + (B_mat[4, 1] * lam_k6_x4) + (B_mat[5, 1] * lam_k6_x5) + (B_mat[6, 1] * lam_k6_x6) + (B_mat[7, 1] * lam_k6_x7) + (B_mat[8, 1] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u1 * g_mpc_k5_u1);
    u_mpc_k5_u1 := u_mpc_k5_u1 - (rMPC_PGD_Alpha * g_mpc_k5_u1);
    IF u_mpc_k5_u1 < u_min[1] THEN u_mpc_k5_u1 := u_min[1]; ELSIF u_mpc_k5_u1 > u_max[1] THEN u_mpc_k5_u1 := u_max[1]; END_IF;
    IF (u_mpc_k5_u1 - u_mpc_k4_u1) > du_max[1] THEN u_mpc_k5_u1 := u_mpc_k4_u1 + du_max[1]; ELSIF (u_mpc_k5_u1 - u_mpc_k4_u1) < (-du_max[1]) THEN u_mpc_k5_u1 := u_mpc_k4_u1 - du_max[1]; END_IF;
    g_mpc_k5_u2 := (2.0 * R_mpc[2] * u_mpc_k5_u2) + (2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2)) - 2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2) + (B_mat[1, 2] * lam_k6_x1) + (B_mat[2, 2] * lam_k6_x2) + (B_mat[3, 2] * lam_k6_x3) + (B_mat[4, 2] * lam_k6_x4) + (B_mat[5, 2] * lam_k6_x5) + (B_mat[6, 2] * lam_k6_x6) + (B_mat[7, 2] * lam_k6_x7) + (B_mat[8, 2] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u2 * g_mpc_k5_u2);
    u_mpc_k5_u2 := u_mpc_k5_u2 - (rMPC_PGD_Alpha * g_mpc_k5_u2);
    IF u_mpc_k5_u2 < u_min[2] THEN u_mpc_k5_u2 := u_min[2]; ELSIF u_mpc_k5_u2 > u_max[2] THEN u_mpc_k5_u2 := u_max[2]; END_IF;
    IF (u_mpc_k5_u2 - u_mpc_k4_u2) > du_max[2] THEN u_mpc_k5_u2 := u_mpc_k4_u2 + du_max[2]; ELSIF (u_mpc_k5_u2 - u_mpc_k4_u2) < (-du_max[2]) THEN u_mpc_k5_u2 := u_mpc_k4_u2 - du_max[2]; END_IF;
    g_mpc_k5_u3 := (2.0 * R_mpc[3] * u_mpc_k5_u3) + (2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3)) - 2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3) + (B_mat[1, 3] * lam_k6_x1) + (B_mat[2, 3] * lam_k6_x2) + (B_mat[3, 3] * lam_k6_x3) + (B_mat[4, 3] * lam_k6_x4) + (B_mat[5, 3] * lam_k6_x5) + (B_mat[6, 3] * lam_k6_x6) + (B_mat[7, 3] * lam_k6_x7) + (B_mat[8, 3] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u3 * g_mpc_k5_u3);
    u_mpc_k5_u3 := u_mpc_k5_u3 - (rMPC_PGD_Alpha * g_mpc_k5_u3);
    IF u_mpc_k5_u3 < u_min[3] THEN u_mpc_k5_u3 := u_min[3]; ELSIF u_mpc_k5_u3 > u_max[3] THEN u_mpc_k5_u3 := u_max[3]; END_IF;
    IF (u_mpc_k5_u3 - u_mpc_k4_u3) > du_max[3] THEN u_mpc_k5_u3 := u_mpc_k4_u3 + du_max[3]; ELSIF (u_mpc_k5_u3 - u_mpc_k4_u3) < (-du_max[3]) THEN u_mpc_k5_u3 := u_mpc_k4_u3 - du_max[3]; END_IF;
    g_mpc_k5_u4 := (2.0 * R_mpc[4] * u_mpc_k5_u4) + (2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4)) - 2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4) + (B_mat[1, 4] * lam_k6_x1) + (B_mat[2, 4] * lam_k6_x2) + (B_mat[3, 4] * lam_k6_x3) + (B_mat[4, 4] * lam_k6_x4) + (B_mat[5, 4] * lam_k6_x5) + (B_mat[6, 4] * lam_k6_x6) + (B_mat[7, 4] * lam_k6_x7) + (B_mat[8, 4] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u4 * g_mpc_k5_u4);
    u_mpc_k5_u4 := u_mpc_k5_u4 - (rMPC_PGD_Alpha * g_mpc_k5_u4);
    IF u_mpc_k5_u4 < u_min[4] THEN u_mpc_k5_u4 := u_min[4]; ELSIF u_mpc_k5_u4 > u_max[4] THEN u_mpc_k5_u4 := u_max[4]; END_IF;
    IF (u_mpc_k5_u4 - u_mpc_k4_u4) > du_max[4] THEN u_mpc_k5_u4 := u_mpc_k4_u4 + du_max[4]; ELSIF (u_mpc_k5_u4 - u_mpc_k4_u4) < (-du_max[4]) THEN u_mpc_k5_u4 := u_mpc_k4_u4 - du_max[4]; END_IF;
    g_mpc_k5_u5 := (2.0 * R_mpc[5] * u_mpc_k5_u5) + (2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5)) - 2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5) + (B_mat[1, 5] * lam_k6_x1) + (B_mat[2, 5] * lam_k6_x2) + (B_mat[3, 5] * lam_k6_x3) + (B_mat[4, 5] * lam_k6_x4) + (B_mat[5, 5] * lam_k6_x5) + (B_mat[6, 5] * lam_k6_x6) + (B_mat[7, 5] * lam_k6_x7) + (B_mat[8, 5] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u5 * g_mpc_k5_u5);
    u_mpc_k5_u5 := u_mpc_k5_u5 - (rMPC_PGD_Alpha * g_mpc_k5_u5);
    IF u_mpc_k5_u5 < u_min[5] THEN u_mpc_k5_u5 := u_min[5]; ELSIF u_mpc_k5_u5 > u_max[5] THEN u_mpc_k5_u5 := u_max[5]; END_IF;
    IF (u_mpc_k5_u5 - u_mpc_k4_u5) > du_max[5] THEN u_mpc_k5_u5 := u_mpc_k4_u5 + du_max[5]; ELSIF (u_mpc_k5_u5 - u_mpc_k4_u5) < (-du_max[5]) THEN u_mpc_k5_u5 := u_mpc_k4_u5 - du_max[5]; END_IF;
    g_mpc_k5_u6 := (2.0 * R_mpc[6] * u_mpc_k5_u6) + (2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6)) - 2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6) + (B_mat[1, 6] * lam_k6_x1) + (B_mat[2, 6] * lam_k6_x2) + (B_mat[3, 6] * lam_k6_x3) + (B_mat[4, 6] * lam_k6_x4) + (B_mat[5, 6] * lam_k6_x5) + (B_mat[6, 6] * lam_k6_x6) + (B_mat[7, 6] * lam_k6_x7) + (B_mat[8, 6] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u6 * g_mpc_k5_u6);
    u_mpc_k5_u6 := u_mpc_k5_u6 - (rMPC_PGD_Alpha * g_mpc_k5_u6);
    IF u_mpc_k5_u6 < u_min[6] THEN u_mpc_k5_u6 := u_min[6]; ELSIF u_mpc_k5_u6 > u_max[6] THEN u_mpc_k5_u6 := u_max[6]; END_IF;
    IF (u_mpc_k5_u6 - u_mpc_k4_u6) > du_max[6] THEN u_mpc_k5_u6 := u_mpc_k4_u6 + du_max[6]; ELSIF (u_mpc_k5_u6 - u_mpc_k4_u6) < (-du_max[6]) THEN u_mpc_k5_u6 := u_mpc_k4_u6 - du_max[6]; END_IF;
    g_mpc_k6_u1 := (2.0 * R_mpc[1] * u_mpc_k6_u1) + (2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1)) - 2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1) + (B_mat[1, 1] * lam_k7_x1) + (B_mat[2, 1] * lam_k7_x2) + (B_mat[3, 1] * lam_k7_x3) + (B_mat[4, 1] * lam_k7_x4) + (B_mat[5, 1] * lam_k7_x5) + (B_mat[6, 1] * lam_k7_x6) + (B_mat[7, 1] * lam_k7_x7) + (B_mat[8, 1] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u1 * g_mpc_k6_u1);
    u_mpc_k6_u1 := u_mpc_k6_u1 - (rMPC_PGD_Alpha * g_mpc_k6_u1);
    IF u_mpc_k6_u1 < u_min[1] THEN u_mpc_k6_u1 := u_min[1]; ELSIF u_mpc_k6_u1 > u_max[1] THEN u_mpc_k6_u1 := u_max[1]; END_IF;
    IF (u_mpc_k6_u1 - u_mpc_k5_u1) > du_max[1] THEN u_mpc_k6_u1 := u_mpc_k5_u1 + du_max[1]; ELSIF (u_mpc_k6_u1 - u_mpc_k5_u1) < (-du_max[1]) THEN u_mpc_k6_u1 := u_mpc_k5_u1 - du_max[1]; END_IF;
    g_mpc_k6_u2 := (2.0 * R_mpc[2] * u_mpc_k6_u2) + (2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2)) - 2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2) + (B_mat[1, 2] * lam_k7_x1) + (B_mat[2, 2] * lam_k7_x2) + (B_mat[3, 2] * lam_k7_x3) + (B_mat[4, 2] * lam_k7_x4) + (B_mat[5, 2] * lam_k7_x5) + (B_mat[6, 2] * lam_k7_x6) + (B_mat[7, 2] * lam_k7_x7) + (B_mat[8, 2] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u2 * g_mpc_k6_u2);
    u_mpc_k6_u2 := u_mpc_k6_u2 - (rMPC_PGD_Alpha * g_mpc_k6_u2);
    IF u_mpc_k6_u2 < u_min[2] THEN u_mpc_k6_u2 := u_min[2]; ELSIF u_mpc_k6_u2 > u_max[2] THEN u_mpc_k6_u2 := u_max[2]; END_IF;
    IF (u_mpc_k6_u2 - u_mpc_k5_u2) > du_max[2] THEN u_mpc_k6_u2 := u_mpc_k5_u2 + du_max[2]; ELSIF (u_mpc_k6_u2 - u_mpc_k5_u2) < (-du_max[2]) THEN u_mpc_k6_u2 := u_mpc_k5_u2 - du_max[2]; END_IF;
    g_mpc_k6_u3 := (2.0 * R_mpc[3] * u_mpc_k6_u3) + (2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3)) - 2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3) + (B_mat[1, 3] * lam_k7_x1) + (B_mat[2, 3] * lam_k7_x2) + (B_mat[3, 3] * lam_k7_x3) + (B_mat[4, 3] * lam_k7_x4) + (B_mat[5, 3] * lam_k7_x5) + (B_mat[6, 3] * lam_k7_x6) + (B_mat[7, 3] * lam_k7_x7) + (B_mat[8, 3] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u3 * g_mpc_k6_u3);
    u_mpc_k6_u3 := u_mpc_k6_u3 - (rMPC_PGD_Alpha * g_mpc_k6_u3);
    IF u_mpc_k6_u3 < u_min[3] THEN u_mpc_k6_u3 := u_min[3]; ELSIF u_mpc_k6_u3 > u_max[3] THEN u_mpc_k6_u3 := u_max[3]; END_IF;
    IF (u_mpc_k6_u3 - u_mpc_k5_u3) > du_max[3] THEN u_mpc_k6_u3 := u_mpc_k5_u3 + du_max[3]; ELSIF (u_mpc_k6_u3 - u_mpc_k5_u3) < (-du_max[3]) THEN u_mpc_k6_u3 := u_mpc_k5_u3 - du_max[3]; END_IF;
    g_mpc_k6_u4 := (2.0 * R_mpc[4] * u_mpc_k6_u4) + (2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4)) - 2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4) + (B_mat[1, 4] * lam_k7_x1) + (B_mat[2, 4] * lam_k7_x2) + (B_mat[3, 4] * lam_k7_x3) + (B_mat[4, 4] * lam_k7_x4) + (B_mat[5, 4] * lam_k7_x5) + (B_mat[6, 4] * lam_k7_x6) + (B_mat[7, 4] * lam_k7_x7) + (B_mat[8, 4] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u4 * g_mpc_k6_u4);
    u_mpc_k6_u4 := u_mpc_k6_u4 - (rMPC_PGD_Alpha * g_mpc_k6_u4);
    IF u_mpc_k6_u4 < u_min[4] THEN u_mpc_k6_u4 := u_min[4]; ELSIF u_mpc_k6_u4 > u_max[4] THEN u_mpc_k6_u4 := u_max[4]; END_IF;
    IF (u_mpc_k6_u4 - u_mpc_k5_u4) > du_max[4] THEN u_mpc_k6_u4 := u_mpc_k5_u4 + du_max[4]; ELSIF (u_mpc_k6_u4 - u_mpc_k5_u4) < (-du_max[4]) THEN u_mpc_k6_u4 := u_mpc_k5_u4 - du_max[4]; END_IF;
    g_mpc_k6_u5 := (2.0 * R_mpc[5] * u_mpc_k6_u5) + (2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5)) - 2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5) + (B_mat[1, 5] * lam_k7_x1) + (B_mat[2, 5] * lam_k7_x2) + (B_mat[3, 5] * lam_k7_x3) + (B_mat[4, 5] * lam_k7_x4) + (B_mat[5, 5] * lam_k7_x5) + (B_mat[6, 5] * lam_k7_x6) + (B_mat[7, 5] * lam_k7_x7) + (B_mat[8, 5] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u5 * g_mpc_k6_u5);
    u_mpc_k6_u5 := u_mpc_k6_u5 - (rMPC_PGD_Alpha * g_mpc_k6_u5);
    IF u_mpc_k6_u5 < u_min[5] THEN u_mpc_k6_u5 := u_min[5]; ELSIF u_mpc_k6_u5 > u_max[5] THEN u_mpc_k6_u5 := u_max[5]; END_IF;
    IF (u_mpc_k6_u5 - u_mpc_k5_u5) > du_max[5] THEN u_mpc_k6_u5 := u_mpc_k5_u5 + du_max[5]; ELSIF (u_mpc_k6_u5 - u_mpc_k5_u5) < (-du_max[5]) THEN u_mpc_k6_u5 := u_mpc_k5_u5 - du_max[5]; END_IF;
    g_mpc_k6_u6 := (2.0 * R_mpc[6] * u_mpc_k6_u6) + (2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6)) - 2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6) + (B_mat[1, 6] * lam_k7_x1) + (B_mat[2, 6] * lam_k7_x2) + (B_mat[3, 6] * lam_k7_x3) + (B_mat[4, 6] * lam_k7_x4) + (B_mat[5, 6] * lam_k7_x5) + (B_mat[6, 6] * lam_k7_x6) + (B_mat[7, 6] * lam_k7_x7) + (B_mat[8, 6] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u6 * g_mpc_k6_u6);
    u_mpc_k6_u6 := u_mpc_k6_u6 - (rMPC_PGD_Alpha * g_mpc_k6_u6);
    IF u_mpc_k6_u6 < u_min[6] THEN u_mpc_k6_u6 := u_min[6]; ELSIF u_mpc_k6_u6 > u_max[6] THEN u_mpc_k6_u6 := u_max[6]; END_IF;
    IF (u_mpc_k6_u6 - u_mpc_k5_u6) > du_max[6] THEN u_mpc_k6_u6 := u_mpc_k5_u6 + du_max[6]; ELSIF (u_mpc_k6_u6 - u_mpc_k5_u6) < (-du_max[6]) THEN u_mpc_k6_u6 := u_mpc_k5_u6 - du_max[6]; END_IF;
    g_mpc_k7_u1 := (2.0 * R_mpc[1] * u_mpc_k7_u1) + (2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1)) + (B_mat[1, 1] * lam_k8_x1) + (B_mat[2, 1] * lam_k8_x2) + (B_mat[3, 1] * lam_k8_x3) + (B_mat[4, 1] * lam_k8_x4) + (B_mat[5, 1] * lam_k8_x5) + (B_mat[6, 1] * lam_k8_x6) + (B_mat[7, 1] * lam_k8_x7) + (B_mat[8, 1] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u1 * g_mpc_k7_u1);
    u_mpc_k7_u1 := u_mpc_k7_u1 - (rMPC_PGD_Alpha * g_mpc_k7_u1);
    IF u_mpc_k7_u1 < u_min[1] THEN u_mpc_k7_u1 := u_min[1]; ELSIF u_mpc_k7_u1 > u_max[1] THEN u_mpc_k7_u1 := u_max[1]; END_IF;
    IF (u_mpc_k7_u1 - u_mpc_k6_u1) > du_max[1] THEN u_mpc_k7_u1 := u_mpc_k6_u1 + du_max[1]; ELSIF (u_mpc_k7_u1 - u_mpc_k6_u1) < (-du_max[1]) THEN u_mpc_k7_u1 := u_mpc_k6_u1 - du_max[1]; END_IF;
    g_mpc_k7_u2 := (2.0 * R_mpc[2] * u_mpc_k7_u2) + (2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2)) + (B_mat[1, 2] * lam_k8_x1) + (B_mat[2, 2] * lam_k8_x2) + (B_mat[3, 2] * lam_k8_x3) + (B_mat[4, 2] * lam_k8_x4) + (B_mat[5, 2] * lam_k8_x5) + (B_mat[6, 2] * lam_k8_x6) + (B_mat[7, 2] * lam_k8_x7) + (B_mat[8, 2] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u2 * g_mpc_k7_u2);
    u_mpc_k7_u2 := u_mpc_k7_u2 - (rMPC_PGD_Alpha * g_mpc_k7_u2);
    IF u_mpc_k7_u2 < u_min[2] THEN u_mpc_k7_u2 := u_min[2]; ELSIF u_mpc_k7_u2 > u_max[2] THEN u_mpc_k7_u2 := u_max[2]; END_IF;
    IF (u_mpc_k7_u2 - u_mpc_k6_u2) > du_max[2] THEN u_mpc_k7_u2 := u_mpc_k6_u2 + du_max[2]; ELSIF (u_mpc_k7_u2 - u_mpc_k6_u2) < (-du_max[2]) THEN u_mpc_k7_u2 := u_mpc_k6_u2 - du_max[2]; END_IF;
    g_mpc_k7_u3 := (2.0 * R_mpc[3] * u_mpc_k7_u3) + (2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3)) + (B_mat[1, 3] * lam_k8_x1) + (B_mat[2, 3] * lam_k8_x2) + (B_mat[3, 3] * lam_k8_x3) + (B_mat[4, 3] * lam_k8_x4) + (B_mat[5, 3] * lam_k8_x5) + (B_mat[6, 3] * lam_k8_x6) + (B_mat[7, 3] * lam_k8_x7) + (B_mat[8, 3] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u3 * g_mpc_k7_u3);
    u_mpc_k7_u3 := u_mpc_k7_u3 - (rMPC_PGD_Alpha * g_mpc_k7_u3);
    IF u_mpc_k7_u3 < u_min[3] THEN u_mpc_k7_u3 := u_min[3]; ELSIF u_mpc_k7_u3 > u_max[3] THEN u_mpc_k7_u3 := u_max[3]; END_IF;
    IF (u_mpc_k7_u3 - u_mpc_k6_u3) > du_max[3] THEN u_mpc_k7_u3 := u_mpc_k6_u3 + du_max[3]; ELSIF (u_mpc_k7_u3 - u_mpc_k6_u3) < (-du_max[3]) THEN u_mpc_k7_u3 := u_mpc_k6_u3 - du_max[3]; END_IF;
    g_mpc_k7_u4 := (2.0 * R_mpc[4] * u_mpc_k7_u4) + (2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4)) + (B_mat[1, 4] * lam_k8_x1) + (B_mat[2, 4] * lam_k8_x2) + (B_mat[3, 4] * lam_k8_x3) + (B_mat[4, 4] * lam_k8_x4) + (B_mat[5, 4] * lam_k8_x5) + (B_mat[6, 4] * lam_k8_x6) + (B_mat[7, 4] * lam_k8_x7) + (B_mat[8, 4] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u4 * g_mpc_k7_u4);
    u_mpc_k7_u4 := u_mpc_k7_u4 - (rMPC_PGD_Alpha * g_mpc_k7_u4);
    IF u_mpc_k7_u4 < u_min[4] THEN u_mpc_k7_u4 := u_min[4]; ELSIF u_mpc_k7_u4 > u_max[4] THEN u_mpc_k7_u4 := u_max[4]; END_IF;
    IF (u_mpc_k7_u4 - u_mpc_k6_u4) > du_max[4] THEN u_mpc_k7_u4 := u_mpc_k6_u4 + du_max[4]; ELSIF (u_mpc_k7_u4 - u_mpc_k6_u4) < (-du_max[4]) THEN u_mpc_k7_u4 := u_mpc_k6_u4 - du_max[4]; END_IF;
    g_mpc_k7_u5 := (2.0 * R_mpc[5] * u_mpc_k7_u5) + (2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5)) + (B_mat[1, 5] * lam_k8_x1) + (B_mat[2, 5] * lam_k8_x2) + (B_mat[3, 5] * lam_k8_x3) + (B_mat[4, 5] * lam_k8_x4) + (B_mat[5, 5] * lam_k8_x5) + (B_mat[6, 5] * lam_k8_x6) + (B_mat[7, 5] * lam_k8_x7) + (B_mat[8, 5] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u5 * g_mpc_k7_u5);
    u_mpc_k7_u5 := u_mpc_k7_u5 - (rMPC_PGD_Alpha * g_mpc_k7_u5);
    IF u_mpc_k7_u5 < u_min[5] THEN u_mpc_k7_u5 := u_min[5]; ELSIF u_mpc_k7_u5 > u_max[5] THEN u_mpc_k7_u5 := u_max[5]; END_IF;
    IF (u_mpc_k7_u5 - u_mpc_k6_u5) > du_max[5] THEN u_mpc_k7_u5 := u_mpc_k6_u5 + du_max[5]; ELSIF (u_mpc_k7_u5 - u_mpc_k6_u5) < (-du_max[5]) THEN u_mpc_k7_u5 := u_mpc_k6_u5 - du_max[5]; END_IF;
    g_mpc_k7_u6 := (2.0 * R_mpc[6] * u_mpc_k7_u6) + (2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6)) + (B_mat[1, 6] * lam_k8_x1) + (B_mat[2, 6] * lam_k8_x2) + (B_mat[3, 6] * lam_k8_x3) + (B_mat[4, 6] * lam_k8_x4) + (B_mat[5, 6] * lam_k8_x5) + (B_mat[6, 6] * lam_k8_x6) + (B_mat[7, 6] * lam_k8_x7) + (B_mat[8, 6] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u6 * g_mpc_k7_u6);
    u_mpc_k7_u6 := u_mpc_k7_u6 - (rMPC_PGD_Alpha * g_mpc_k7_u6);
    IF u_mpc_k7_u6 < u_min[6] THEN u_mpc_k7_u6 := u_min[6]; ELSIF u_mpc_k7_u6 > u_max[6] THEN u_mpc_k7_u6 := u_max[6]; END_IF;
    IF (u_mpc_k7_u6 - u_mpc_k6_u6) > du_max[6] THEN u_mpc_k7_u6 := u_mpc_k6_u6 + du_max[6]; ELSIF (u_mpc_k7_u6 - u_mpc_k6_u6) < (-du_max[6]) THEN u_mpc_k7_u6 := u_mpc_k6_u6 - du_max[6]; END_IF;

    (* ------------------------------------------------------------------------ *)
    (* MPC PGD ITERATION 3 OF 3: FORWARD ROLLOUT, COST, ADJOINT & PROJECTION    *)
    (* ------------------------------------------------------------------------ *)
    (* Step 3.1: Unrolled Forward Prediction Rollout k = 1 .. 8 *)
    x_mpc_k1_x1 := (A_mat[1, 1] * x_hat[1]) + (A_mat[1, 2] * x_hat[2]) + (A_mat[1, 3] * x_hat[3]) + (A_mat[1, 4] * x_hat[4]) + (A_mat[1, 5] * x_hat[5]) + (A_mat[1, 6] * x_hat[6]) + (A_mat[1, 7] * x_hat[7]) + (A_mat[1, 8] * x_hat[8]) + (B_mat[1, 1] * u_mpc_k0_u1) + (B_mat[1, 2] * u_mpc_k0_u2) + (B_mat[1, 3] * u_mpc_k0_u3) + (B_mat[1, 4] * u_mpc_k0_u4) + (B_mat[1, 5] * u_mpc_k0_u5) + (B_mat[1, 6] * u_mpc_k0_u6);
    x_mpc_k1_x2 := (A_mat[2, 1] * x_hat[1]) + (A_mat[2, 2] * x_hat[2]) + (A_mat[2, 3] * x_hat[3]) + (A_mat[2, 4] * x_hat[4]) + (A_mat[2, 5] * x_hat[5]) + (A_mat[2, 6] * x_hat[6]) + (A_mat[2, 7] * x_hat[7]) + (A_mat[2, 8] * x_hat[8]) + (B_mat[2, 1] * u_mpc_k0_u1) + (B_mat[2, 2] * u_mpc_k0_u2) + (B_mat[2, 3] * u_mpc_k0_u3) + (B_mat[2, 4] * u_mpc_k0_u4) + (B_mat[2, 5] * u_mpc_k0_u5) + (B_mat[2, 6] * u_mpc_k0_u6);
    x_mpc_k1_x3 := (A_mat[3, 1] * x_hat[1]) + (A_mat[3, 2] * x_hat[2]) + (A_mat[3, 3] * x_hat[3]) + (A_mat[3, 4] * x_hat[4]) + (A_mat[3, 5] * x_hat[5]) + (A_mat[3, 6] * x_hat[6]) + (A_mat[3, 7] * x_hat[7]) + (A_mat[3, 8] * x_hat[8]) + (B_mat[3, 1] * u_mpc_k0_u1) + (B_mat[3, 2] * u_mpc_k0_u2) + (B_mat[3, 3] * u_mpc_k0_u3) + (B_mat[3, 4] * u_mpc_k0_u4) + (B_mat[3, 5] * u_mpc_k0_u5) + (B_mat[3, 6] * u_mpc_k0_u6);
    x_mpc_k1_x4 := (A_mat[4, 1] * x_hat[1]) + (A_mat[4, 2] * x_hat[2]) + (A_mat[4, 3] * x_hat[3]) + (A_mat[4, 4] * x_hat[4]) + (A_mat[4, 5] * x_hat[5]) + (A_mat[4, 6] * x_hat[6]) + (A_mat[4, 7] * x_hat[7]) + (A_mat[4, 8] * x_hat[8]) + (B_mat[4, 1] * u_mpc_k0_u1) + (B_mat[4, 2] * u_mpc_k0_u2) + (B_mat[4, 3] * u_mpc_k0_u3) + (B_mat[4, 4] * u_mpc_k0_u4) + (B_mat[4, 5] * u_mpc_k0_u5) + (B_mat[4, 6] * u_mpc_k0_u6);
    x_mpc_k1_x5 := (A_mat[5, 1] * x_hat[1]) + (A_mat[5, 2] * x_hat[2]) + (A_mat[5, 3] * x_hat[3]) + (A_mat[5, 4] * x_hat[4]) + (A_mat[5, 5] * x_hat[5]) + (A_mat[5, 6] * x_hat[6]) + (A_mat[5, 7] * x_hat[7]) + (A_mat[5, 8] * x_hat[8]) + (B_mat[5, 1] * u_mpc_k0_u1) + (B_mat[5, 2] * u_mpc_k0_u2) + (B_mat[5, 3] * u_mpc_k0_u3) + (B_mat[5, 4] * u_mpc_k0_u4) + (B_mat[5, 5] * u_mpc_k0_u5) + (B_mat[5, 6] * u_mpc_k0_u6);
    x_mpc_k1_x6 := (A_mat[6, 1] * x_hat[1]) + (A_mat[6, 2] * x_hat[2]) + (A_mat[6, 3] * x_hat[3]) + (A_mat[6, 4] * x_hat[4]) + (A_mat[6, 5] * x_hat[5]) + (A_mat[6, 6] * x_hat[6]) + (A_mat[6, 7] * x_hat[7]) + (A_mat[6, 8] * x_hat[8]) + (B_mat[6, 1] * u_mpc_k0_u1) + (B_mat[6, 2] * u_mpc_k0_u2) + (B_mat[6, 3] * u_mpc_k0_u3) + (B_mat[6, 4] * u_mpc_k0_u4) + (B_mat[6, 5] * u_mpc_k0_u5) + (B_mat[6, 6] * u_mpc_k0_u6);
    x_mpc_k1_x7 := (A_mat[7, 1] * x_hat[1]) + (A_mat[7, 2] * x_hat[2]) + (A_mat[7, 3] * x_hat[3]) + (A_mat[7, 4] * x_hat[4]) + (A_mat[7, 5] * x_hat[5]) + (A_mat[7, 6] * x_hat[6]) + (A_mat[7, 7] * x_hat[7]) + (A_mat[7, 8] * x_hat[8]) + (B_mat[7, 1] * u_mpc_k0_u1) + (B_mat[7, 2] * u_mpc_k0_u2) + (B_mat[7, 3] * u_mpc_k0_u3) + (B_mat[7, 4] * u_mpc_k0_u4) + (B_mat[7, 5] * u_mpc_k0_u5) + (B_mat[7, 6] * u_mpc_k0_u6);
    x_mpc_k1_x8 := (A_mat[8, 1] * x_hat[1]) + (A_mat[8, 2] * x_hat[2]) + (A_mat[8, 3] * x_hat[3]) + (A_mat[8, 4] * x_hat[4]) + (A_mat[8, 5] * x_hat[5]) + (A_mat[8, 6] * x_hat[6]) + (A_mat[8, 7] * x_hat[7]) + (A_mat[8, 8] * x_hat[8]) + (B_mat[8, 1] * u_mpc_k0_u1) + (B_mat[8, 2] * u_mpc_k0_u2) + (B_mat[8, 3] * u_mpc_k0_u3) + (B_mat[8, 4] * u_mpc_k0_u4) + (B_mat[8, 5] * u_mpc_k0_u5) + (B_mat[8, 6] * u_mpc_k0_u6);
    x_mpc_k2_x1 := (A_mat[1, 1] * x_mpc_k1_x1) + (A_mat[1, 2] * x_mpc_k1_x2) + (A_mat[1, 3] * x_mpc_k1_x3) + (A_mat[1, 4] * x_mpc_k1_x4) + (A_mat[1, 5] * x_mpc_k1_x5) + (A_mat[1, 6] * x_mpc_k1_x6) + (A_mat[1, 7] * x_mpc_k1_x7) + (A_mat[1, 8] * x_mpc_k1_x8) + (B_mat[1, 1] * u_mpc_k1_u1) + (B_mat[1, 2] * u_mpc_k1_u2) + (B_mat[1, 3] * u_mpc_k1_u3) + (B_mat[1, 4] * u_mpc_k1_u4) + (B_mat[1, 5] * u_mpc_k1_u5) + (B_mat[1, 6] * u_mpc_k1_u6);
    x_mpc_k2_x2 := (A_mat[2, 1] * x_mpc_k1_x1) + (A_mat[2, 2] * x_mpc_k1_x2) + (A_mat[2, 3] * x_mpc_k1_x3) + (A_mat[2, 4] * x_mpc_k1_x4) + (A_mat[2, 5] * x_mpc_k1_x5) + (A_mat[2, 6] * x_mpc_k1_x6) + (A_mat[2, 7] * x_mpc_k1_x7) + (A_mat[2, 8] * x_mpc_k1_x8) + (B_mat[2, 1] * u_mpc_k1_u1) + (B_mat[2, 2] * u_mpc_k1_u2) + (B_mat[2, 3] * u_mpc_k1_u3) + (B_mat[2, 4] * u_mpc_k1_u4) + (B_mat[2, 5] * u_mpc_k1_u5) + (B_mat[2, 6] * u_mpc_k1_u6);
    x_mpc_k2_x3 := (A_mat[3, 1] * x_mpc_k1_x1) + (A_mat[3, 2] * x_mpc_k1_x2) + (A_mat[3, 3] * x_mpc_k1_x3) + (A_mat[3, 4] * x_mpc_k1_x4) + (A_mat[3, 5] * x_mpc_k1_x5) + (A_mat[3, 6] * x_mpc_k1_x6) + (A_mat[3, 7] * x_mpc_k1_x7) + (A_mat[3, 8] * x_mpc_k1_x8) + (B_mat[3, 1] * u_mpc_k1_u1) + (B_mat[3, 2] * u_mpc_k1_u2) + (B_mat[3, 3] * u_mpc_k1_u3) + (B_mat[3, 4] * u_mpc_k1_u4) + (B_mat[3, 5] * u_mpc_k1_u5) + (B_mat[3, 6] * u_mpc_k1_u6);
    x_mpc_k2_x4 := (A_mat[4, 1] * x_mpc_k1_x1) + (A_mat[4, 2] * x_mpc_k1_x2) + (A_mat[4, 3] * x_mpc_k1_x3) + (A_mat[4, 4] * x_mpc_k1_x4) + (A_mat[4, 5] * x_mpc_k1_x5) + (A_mat[4, 6] * x_mpc_k1_x6) + (A_mat[4, 7] * x_mpc_k1_x7) + (A_mat[4, 8] * x_mpc_k1_x8) + (B_mat[4, 1] * u_mpc_k1_u1) + (B_mat[4, 2] * u_mpc_k1_u2) + (B_mat[4, 3] * u_mpc_k1_u3) + (B_mat[4, 4] * u_mpc_k1_u4) + (B_mat[4, 5] * u_mpc_k1_u5) + (B_mat[4, 6] * u_mpc_k1_u6);
    x_mpc_k2_x5 := (A_mat[5, 1] * x_mpc_k1_x1) + (A_mat[5, 2] * x_mpc_k1_x2) + (A_mat[5, 3] * x_mpc_k1_x3) + (A_mat[5, 4] * x_mpc_k1_x4) + (A_mat[5, 5] * x_mpc_k1_x5) + (A_mat[5, 6] * x_mpc_k1_x6) + (A_mat[5, 7] * x_mpc_k1_x7) + (A_mat[5, 8] * x_mpc_k1_x8) + (B_mat[5, 1] * u_mpc_k1_u1) + (B_mat[5, 2] * u_mpc_k1_u2) + (B_mat[5, 3] * u_mpc_k1_u3) + (B_mat[5, 4] * u_mpc_k1_u4) + (B_mat[5, 5] * u_mpc_k1_u5) + (B_mat[5, 6] * u_mpc_k1_u6);
    x_mpc_k2_x6 := (A_mat[6, 1] * x_mpc_k1_x1) + (A_mat[6, 2] * x_mpc_k1_x2) + (A_mat[6, 3] * x_mpc_k1_x3) + (A_mat[6, 4] * x_mpc_k1_x4) + (A_mat[6, 5] * x_mpc_k1_x5) + (A_mat[6, 6] * x_mpc_k1_x6) + (A_mat[6, 7] * x_mpc_k1_x7) + (A_mat[6, 8] * x_mpc_k1_x8) + (B_mat[6, 1] * u_mpc_k1_u1) + (B_mat[6, 2] * u_mpc_k1_u2) + (B_mat[6, 3] * u_mpc_k1_u3) + (B_mat[6, 4] * u_mpc_k1_u4) + (B_mat[6, 5] * u_mpc_k1_u5) + (B_mat[6, 6] * u_mpc_k1_u6);
    x_mpc_k2_x7 := (A_mat[7, 1] * x_mpc_k1_x1) + (A_mat[7, 2] * x_mpc_k1_x2) + (A_mat[7, 3] * x_mpc_k1_x3) + (A_mat[7, 4] * x_mpc_k1_x4) + (A_mat[7, 5] * x_mpc_k1_x5) + (A_mat[7, 6] * x_mpc_k1_x6) + (A_mat[7, 7] * x_mpc_k1_x7) + (A_mat[7, 8] * x_mpc_k1_x8) + (B_mat[7, 1] * u_mpc_k1_u1) + (B_mat[7, 2] * u_mpc_k1_u2) + (B_mat[7, 3] * u_mpc_k1_u3) + (B_mat[7, 4] * u_mpc_k1_u4) + (B_mat[7, 5] * u_mpc_k1_u5) + (B_mat[7, 6] * u_mpc_k1_u6);
    x_mpc_k2_x8 := (A_mat[8, 1] * x_mpc_k1_x1) + (A_mat[8, 2] * x_mpc_k1_x2) + (A_mat[8, 3] * x_mpc_k1_x3) + (A_mat[8, 4] * x_mpc_k1_x4) + (A_mat[8, 5] * x_mpc_k1_x5) + (A_mat[8, 6] * x_mpc_k1_x6) + (A_mat[8, 7] * x_mpc_k1_x7) + (A_mat[8, 8] * x_mpc_k1_x8) + (B_mat[8, 1] * u_mpc_k1_u1) + (B_mat[8, 2] * u_mpc_k1_u2) + (B_mat[8, 3] * u_mpc_k1_u3) + (B_mat[8, 4] * u_mpc_k1_u4) + (B_mat[8, 5] * u_mpc_k1_u5) + (B_mat[8, 6] * u_mpc_k1_u6);
    x_mpc_k3_x1 := (A_mat[1, 1] * x_mpc_k2_x1) + (A_mat[1, 2] * x_mpc_k2_x2) + (A_mat[1, 3] * x_mpc_k2_x3) + (A_mat[1, 4] * x_mpc_k2_x4) + (A_mat[1, 5] * x_mpc_k2_x5) + (A_mat[1, 6] * x_mpc_k2_x6) + (A_mat[1, 7] * x_mpc_k2_x7) + (A_mat[1, 8] * x_mpc_k2_x8) + (B_mat[1, 1] * u_mpc_k2_u1) + (B_mat[1, 2] * u_mpc_k2_u2) + (B_mat[1, 3] * u_mpc_k2_u3) + (B_mat[1, 4] * u_mpc_k2_u4) + (B_mat[1, 5] * u_mpc_k2_u5) + (B_mat[1, 6] * u_mpc_k2_u6);
    x_mpc_k3_x2 := (A_mat[2, 1] * x_mpc_k2_x1) + (A_mat[2, 2] * x_mpc_k2_x2) + (A_mat[2, 3] * x_mpc_k2_x3) + (A_mat[2, 4] * x_mpc_k2_x4) + (A_mat[2, 5] * x_mpc_k2_x5) + (A_mat[2, 6] * x_mpc_k2_x6) + (A_mat[2, 7] * x_mpc_k2_x7) + (A_mat[2, 8] * x_mpc_k2_x8) + (B_mat[2, 1] * u_mpc_k2_u1) + (B_mat[2, 2] * u_mpc_k2_u2) + (B_mat[2, 3] * u_mpc_k2_u3) + (B_mat[2, 4] * u_mpc_k2_u4) + (B_mat[2, 5] * u_mpc_k2_u5) + (B_mat[2, 6] * u_mpc_k2_u6);
    x_mpc_k3_x3 := (A_mat[3, 1] * x_mpc_k2_x1) + (A_mat[3, 2] * x_mpc_k2_x2) + (A_mat[3, 3] * x_mpc_k2_x3) + (A_mat[3, 4] * x_mpc_k2_x4) + (A_mat[3, 5] * x_mpc_k2_x5) + (A_mat[3, 6] * x_mpc_k2_x6) + (A_mat[3, 7] * x_mpc_k2_x7) + (A_mat[3, 8] * x_mpc_k2_x8) + (B_mat[3, 1] * u_mpc_k2_u1) + (B_mat[3, 2] * u_mpc_k2_u2) + (B_mat[3, 3] * u_mpc_k2_u3) + (B_mat[3, 4] * u_mpc_k2_u4) + (B_mat[3, 5] * u_mpc_k2_u5) + (B_mat[3, 6] * u_mpc_k2_u6);
    x_mpc_k3_x4 := (A_mat[4, 1] * x_mpc_k2_x1) + (A_mat[4, 2] * x_mpc_k2_x2) + (A_mat[4, 3] * x_mpc_k2_x3) + (A_mat[4, 4] * x_mpc_k2_x4) + (A_mat[4, 5] * x_mpc_k2_x5) + (A_mat[4, 6] * x_mpc_k2_x6) + (A_mat[4, 7] * x_mpc_k2_x7) + (A_mat[4, 8] * x_mpc_k2_x8) + (B_mat[4, 1] * u_mpc_k2_u1) + (B_mat[4, 2] * u_mpc_k2_u2) + (B_mat[4, 3] * u_mpc_k2_u3) + (B_mat[4, 4] * u_mpc_k2_u4) + (B_mat[4, 5] * u_mpc_k2_u5) + (B_mat[4, 6] * u_mpc_k2_u6);
    x_mpc_k3_x5 := (A_mat[5, 1] * x_mpc_k2_x1) + (A_mat[5, 2] * x_mpc_k2_x2) + (A_mat[5, 3] * x_mpc_k2_x3) + (A_mat[5, 4] * x_mpc_k2_x4) + (A_mat[5, 5] * x_mpc_k2_x5) + (A_mat[5, 6] * x_mpc_k2_x6) + (A_mat[5, 7] * x_mpc_k2_x7) + (A_mat[5, 8] * x_mpc_k2_x8) + (B_mat[5, 1] * u_mpc_k2_u1) + (B_mat[5, 2] * u_mpc_k2_u2) + (B_mat[5, 3] * u_mpc_k2_u3) + (B_mat[5, 4] * u_mpc_k2_u4) + (B_mat[5, 5] * u_mpc_k2_u5) + (B_mat[5, 6] * u_mpc_k2_u6);
    x_mpc_k3_x6 := (A_mat[6, 1] * x_mpc_k2_x1) + (A_mat[6, 2] * x_mpc_k2_x2) + (A_mat[6, 3] * x_mpc_k2_x3) + (A_mat[6, 4] * x_mpc_k2_x4) + (A_mat[6, 5] * x_mpc_k2_x5) + (A_mat[6, 6] * x_mpc_k2_x6) + (A_mat[6, 7] * x_mpc_k2_x7) + (A_mat[6, 8] * x_mpc_k2_x8) + (B_mat[6, 1] * u_mpc_k2_u1) + (B_mat[6, 2] * u_mpc_k2_u2) + (B_mat[6, 3] * u_mpc_k2_u3) + (B_mat[6, 4] * u_mpc_k2_u4) + (B_mat[6, 5] * u_mpc_k2_u5) + (B_mat[6, 6] * u_mpc_k2_u6);
    x_mpc_k3_x7 := (A_mat[7, 1] * x_mpc_k2_x1) + (A_mat[7, 2] * x_mpc_k2_x2) + (A_mat[7, 3] * x_mpc_k2_x3) + (A_mat[7, 4] * x_mpc_k2_x4) + (A_mat[7, 5] * x_mpc_k2_x5) + (A_mat[7, 6] * x_mpc_k2_x6) + (A_mat[7, 7] * x_mpc_k2_x7) + (A_mat[7, 8] * x_mpc_k2_x8) + (B_mat[7, 1] * u_mpc_k2_u1) + (B_mat[7, 2] * u_mpc_k2_u2) + (B_mat[7, 3] * u_mpc_k2_u3) + (B_mat[7, 4] * u_mpc_k2_u4) + (B_mat[7, 5] * u_mpc_k2_u5) + (B_mat[7, 6] * u_mpc_k2_u6);
    x_mpc_k3_x8 := (A_mat[8, 1] * x_mpc_k2_x1) + (A_mat[8, 2] * x_mpc_k2_x2) + (A_mat[8, 3] * x_mpc_k2_x3) + (A_mat[8, 4] * x_mpc_k2_x4) + (A_mat[8, 5] * x_mpc_k2_x5) + (A_mat[8, 6] * x_mpc_k2_x6) + (A_mat[8, 7] * x_mpc_k2_x7) + (A_mat[8, 8] * x_mpc_k2_x8) + (B_mat[8, 1] * u_mpc_k2_u1) + (B_mat[8, 2] * u_mpc_k2_u2) + (B_mat[8, 3] * u_mpc_k2_u3) + (B_mat[8, 4] * u_mpc_k2_u4) + (B_mat[8, 5] * u_mpc_k2_u5) + (B_mat[8, 6] * u_mpc_k2_u6);
    x_mpc_k4_x1 := (A_mat[1, 1] * x_mpc_k3_x1) + (A_mat[1, 2] * x_mpc_k3_x2) + (A_mat[1, 3] * x_mpc_k3_x3) + (A_mat[1, 4] * x_mpc_k3_x4) + (A_mat[1, 5] * x_mpc_k3_x5) + (A_mat[1, 6] * x_mpc_k3_x6) + (A_mat[1, 7] * x_mpc_k3_x7) + (A_mat[1, 8] * x_mpc_k3_x8) + (B_mat[1, 1] * u_mpc_k3_u1) + (B_mat[1, 2] * u_mpc_k3_u2) + (B_mat[1, 3] * u_mpc_k3_u3) + (B_mat[1, 4] * u_mpc_k3_u4) + (B_mat[1, 5] * u_mpc_k3_u5) + (B_mat[1, 6] * u_mpc_k3_u6);
    x_mpc_k4_x2 := (A_mat[2, 1] * x_mpc_k3_x1) + (A_mat[2, 2] * x_mpc_k3_x2) + (A_mat[2, 3] * x_mpc_k3_x3) + (A_mat[2, 4] * x_mpc_k3_x4) + (A_mat[2, 5] * x_mpc_k3_x5) + (A_mat[2, 6] * x_mpc_k3_x6) + (A_mat[2, 7] * x_mpc_k3_x7) + (A_mat[2, 8] * x_mpc_k3_x8) + (B_mat[2, 1] * u_mpc_k3_u1) + (B_mat[2, 2] * u_mpc_k3_u2) + (B_mat[2, 3] * u_mpc_k3_u3) + (B_mat[2, 4] * u_mpc_k3_u4) + (B_mat[2, 5] * u_mpc_k3_u5) + (B_mat[2, 6] * u_mpc_k3_u6);
    x_mpc_k4_x3 := (A_mat[3, 1] * x_mpc_k3_x1) + (A_mat[3, 2] * x_mpc_k3_x2) + (A_mat[3, 3] * x_mpc_k3_x3) + (A_mat[3, 4] * x_mpc_k3_x4) + (A_mat[3, 5] * x_mpc_k3_x5) + (A_mat[3, 6] * x_mpc_k3_x6) + (A_mat[3, 7] * x_mpc_k3_x7) + (A_mat[3, 8] * x_mpc_k3_x8) + (B_mat[3, 1] * u_mpc_k3_u1) + (B_mat[3, 2] * u_mpc_k3_u2) + (B_mat[3, 3] * u_mpc_k3_u3) + (B_mat[3, 4] * u_mpc_k3_u4) + (B_mat[3, 5] * u_mpc_k3_u5) + (B_mat[3, 6] * u_mpc_k3_u6);
    x_mpc_k4_x4 := (A_mat[4, 1] * x_mpc_k3_x1) + (A_mat[4, 2] * x_mpc_k3_x2) + (A_mat[4, 3] * x_mpc_k3_x3) + (A_mat[4, 4] * x_mpc_k3_x4) + (A_mat[4, 5] * x_mpc_k3_x5) + (A_mat[4, 6] * x_mpc_k3_x6) + (A_mat[4, 7] * x_mpc_k3_x7) + (A_mat[4, 8] * x_mpc_k3_x8) + (B_mat[4, 1] * u_mpc_k3_u1) + (B_mat[4, 2] * u_mpc_k3_u2) + (B_mat[4, 3] * u_mpc_k3_u3) + (B_mat[4, 4] * u_mpc_k3_u4) + (B_mat[4, 5] * u_mpc_k3_u5) + (B_mat[4, 6] * u_mpc_k3_u6);
    x_mpc_k4_x5 := (A_mat[5, 1] * x_mpc_k3_x1) + (A_mat[5, 2] * x_mpc_k3_x2) + (A_mat[5, 3] * x_mpc_k3_x3) + (A_mat[5, 4] * x_mpc_k3_x4) + (A_mat[5, 5] * x_mpc_k3_x5) + (A_mat[5, 6] * x_mpc_k3_x6) + (A_mat[5, 7] * x_mpc_k3_x7) + (A_mat[5, 8] * x_mpc_k3_x8) + (B_mat[5, 1] * u_mpc_k3_u1) + (B_mat[5, 2] * u_mpc_k3_u2) + (B_mat[5, 3] * u_mpc_k3_u3) + (B_mat[5, 4] * u_mpc_k3_u4) + (B_mat[5, 5] * u_mpc_k3_u5) + (B_mat[5, 6] * u_mpc_k3_u6);
    x_mpc_k4_x6 := (A_mat[6, 1] * x_mpc_k3_x1) + (A_mat[6, 2] * x_mpc_k3_x2) + (A_mat[6, 3] * x_mpc_k3_x3) + (A_mat[6, 4] * x_mpc_k3_x4) + (A_mat[6, 5] * x_mpc_k3_x5) + (A_mat[6, 6] * x_mpc_k3_x6) + (A_mat[6, 7] * x_mpc_k3_x7) + (A_mat[6, 8] * x_mpc_k3_x8) + (B_mat[6, 1] * u_mpc_k3_u1) + (B_mat[6, 2] * u_mpc_k3_u2) + (B_mat[6, 3] * u_mpc_k3_u3) + (B_mat[6, 4] * u_mpc_k3_u4) + (B_mat[6, 5] * u_mpc_k3_u5) + (B_mat[6, 6] * u_mpc_k3_u6);
    x_mpc_k4_x7 := (A_mat[7, 1] * x_mpc_k3_x1) + (A_mat[7, 2] * x_mpc_k3_x2) + (A_mat[7, 3] * x_mpc_k3_x3) + (A_mat[7, 4] * x_mpc_k3_x4) + (A_mat[7, 5] * x_mpc_k3_x5) + (A_mat[7, 6] * x_mpc_k3_x6) + (A_mat[7, 7] * x_mpc_k3_x7) + (A_mat[7, 8] * x_mpc_k3_x8) + (B_mat[7, 1] * u_mpc_k3_u1) + (B_mat[7, 2] * u_mpc_k3_u2) + (B_mat[7, 3] * u_mpc_k3_u3) + (B_mat[7, 4] * u_mpc_k3_u4) + (B_mat[7, 5] * u_mpc_k3_u5) + (B_mat[7, 6] * u_mpc_k3_u6);
    x_mpc_k4_x8 := (A_mat[8, 1] * x_mpc_k3_x1) + (A_mat[8, 2] * x_mpc_k3_x2) + (A_mat[8, 3] * x_mpc_k3_x3) + (A_mat[8, 4] * x_mpc_k3_x4) + (A_mat[8, 5] * x_mpc_k3_x5) + (A_mat[8, 6] * x_mpc_k3_x6) + (A_mat[8, 7] * x_mpc_k3_x7) + (A_mat[8, 8] * x_mpc_k3_x8) + (B_mat[8, 1] * u_mpc_k3_u1) + (B_mat[8, 2] * u_mpc_k3_u2) + (B_mat[8, 3] * u_mpc_k3_u3) + (B_mat[8, 4] * u_mpc_k3_u4) + (B_mat[8, 5] * u_mpc_k3_u5) + (B_mat[8, 6] * u_mpc_k3_u6);
    x_mpc_k5_x1 := (A_mat[1, 1] * x_mpc_k4_x1) + (A_mat[1, 2] * x_mpc_k4_x2) + (A_mat[1, 3] * x_mpc_k4_x3) + (A_mat[1, 4] * x_mpc_k4_x4) + (A_mat[1, 5] * x_mpc_k4_x5) + (A_mat[1, 6] * x_mpc_k4_x6) + (A_mat[1, 7] * x_mpc_k4_x7) + (A_mat[1, 8] * x_mpc_k4_x8) + (B_mat[1, 1] * u_mpc_k4_u1) + (B_mat[1, 2] * u_mpc_k4_u2) + (B_mat[1, 3] * u_mpc_k4_u3) + (B_mat[1, 4] * u_mpc_k4_u4) + (B_mat[1, 5] * u_mpc_k4_u5) + (B_mat[1, 6] * u_mpc_k4_u6);
    x_mpc_k5_x2 := (A_mat[2, 1] * x_mpc_k4_x1) + (A_mat[2, 2] * x_mpc_k4_x2) + (A_mat[2, 3] * x_mpc_k4_x3) + (A_mat[2, 4] * x_mpc_k4_x4) + (A_mat[2, 5] * x_mpc_k4_x5) + (A_mat[2, 6] * x_mpc_k4_x6) + (A_mat[2, 7] * x_mpc_k4_x7) + (A_mat[2, 8] * x_mpc_k4_x8) + (B_mat[2, 1] * u_mpc_k4_u1) + (B_mat[2, 2] * u_mpc_k4_u2) + (B_mat[2, 3] * u_mpc_k4_u3) + (B_mat[2, 4] * u_mpc_k4_u4) + (B_mat[2, 5] * u_mpc_k4_u5) + (B_mat[2, 6] * u_mpc_k4_u6);
    x_mpc_k5_x3 := (A_mat[3, 1] * x_mpc_k4_x1) + (A_mat[3, 2] * x_mpc_k4_x2) + (A_mat[3, 3] * x_mpc_k4_x3) + (A_mat[3, 4] * x_mpc_k4_x4) + (A_mat[3, 5] * x_mpc_k4_x5) + (A_mat[3, 6] * x_mpc_k4_x6) + (A_mat[3, 7] * x_mpc_k4_x7) + (A_mat[3, 8] * x_mpc_k4_x8) + (B_mat[3, 1] * u_mpc_k4_u1) + (B_mat[3, 2] * u_mpc_k4_u2) + (B_mat[3, 3] * u_mpc_k4_u3) + (B_mat[3, 4] * u_mpc_k4_u4) + (B_mat[3, 5] * u_mpc_k4_u5) + (B_mat[3, 6] * u_mpc_k4_u6);
    x_mpc_k5_x4 := (A_mat[4, 1] * x_mpc_k4_x1) + (A_mat[4, 2] * x_mpc_k4_x2) + (A_mat[4, 3] * x_mpc_k4_x3) + (A_mat[4, 4] * x_mpc_k4_x4) + (A_mat[4, 5] * x_mpc_k4_x5) + (A_mat[4, 6] * x_mpc_k4_x6) + (A_mat[4, 7] * x_mpc_k4_x7) + (A_mat[4, 8] * x_mpc_k4_x8) + (B_mat[4, 1] * u_mpc_k4_u1) + (B_mat[4, 2] * u_mpc_k4_u2) + (B_mat[4, 3] * u_mpc_k4_u3) + (B_mat[4, 4] * u_mpc_k4_u4) + (B_mat[4, 5] * u_mpc_k4_u5) + (B_mat[4, 6] * u_mpc_k4_u6);
    x_mpc_k5_x5 := (A_mat[5, 1] * x_mpc_k4_x1) + (A_mat[5, 2] * x_mpc_k4_x2) + (A_mat[5, 3] * x_mpc_k4_x3) + (A_mat[5, 4] * x_mpc_k4_x4) + (A_mat[5, 5] * x_mpc_k4_x5) + (A_mat[5, 6] * x_mpc_k4_x6) + (A_mat[5, 7] * x_mpc_k4_x7) + (A_mat[5, 8] * x_mpc_k4_x8) + (B_mat[5, 1] * u_mpc_k4_u1) + (B_mat[5, 2] * u_mpc_k4_u2) + (B_mat[5, 3] * u_mpc_k4_u3) + (B_mat[5, 4] * u_mpc_k4_u4) + (B_mat[5, 5] * u_mpc_k4_u5) + (B_mat[5, 6] * u_mpc_k4_u6);
    x_mpc_k5_x6 := (A_mat[6, 1] * x_mpc_k4_x1) + (A_mat[6, 2] * x_mpc_k4_x2) + (A_mat[6, 3] * x_mpc_k4_x3) + (A_mat[6, 4] * x_mpc_k4_x4) + (A_mat[6, 5] * x_mpc_k4_x5) + (A_mat[6, 6] * x_mpc_k4_x6) + (A_mat[6, 7] * x_mpc_k4_x7) + (A_mat[6, 8] * x_mpc_k4_x8) + (B_mat[6, 1] * u_mpc_k4_u1) + (B_mat[6, 2] * u_mpc_k4_u2) + (B_mat[6, 3] * u_mpc_k4_u3) + (B_mat[6, 4] * u_mpc_k4_u4) + (B_mat[6, 5] * u_mpc_k4_u5) + (B_mat[6, 6] * u_mpc_k4_u6);
    x_mpc_k5_x7 := (A_mat[7, 1] * x_mpc_k4_x1) + (A_mat[7, 2] * x_mpc_k4_x2) + (A_mat[7, 3] * x_mpc_k4_x3) + (A_mat[7, 4] * x_mpc_k4_x4) + (A_mat[7, 5] * x_mpc_k4_x5) + (A_mat[7, 6] * x_mpc_k4_x6) + (A_mat[7, 7] * x_mpc_k4_x7) + (A_mat[7, 8] * x_mpc_k4_x8) + (B_mat[7, 1] * u_mpc_k4_u1) + (B_mat[7, 2] * u_mpc_k4_u2) + (B_mat[7, 3] * u_mpc_k4_u3) + (B_mat[7, 4] * u_mpc_k4_u4) + (B_mat[7, 5] * u_mpc_k4_u5) + (B_mat[7, 6] * u_mpc_k4_u6);
    x_mpc_k5_x8 := (A_mat[8, 1] * x_mpc_k4_x1) + (A_mat[8, 2] * x_mpc_k4_x2) + (A_mat[8, 3] * x_mpc_k4_x3) + (A_mat[8, 4] * x_mpc_k4_x4) + (A_mat[8, 5] * x_mpc_k4_x5) + (A_mat[8, 6] * x_mpc_k4_x6) + (A_mat[8, 7] * x_mpc_k4_x7) + (A_mat[8, 8] * x_mpc_k4_x8) + (B_mat[8, 1] * u_mpc_k4_u1) + (B_mat[8, 2] * u_mpc_k4_u2) + (B_mat[8, 3] * u_mpc_k4_u3) + (B_mat[8, 4] * u_mpc_k4_u4) + (B_mat[8, 5] * u_mpc_k4_u5) + (B_mat[8, 6] * u_mpc_k4_u6);
    x_mpc_k6_x1 := (A_mat[1, 1] * x_mpc_k5_x1) + (A_mat[1, 2] * x_mpc_k5_x2) + (A_mat[1, 3] * x_mpc_k5_x3) + (A_mat[1, 4] * x_mpc_k5_x4) + (A_mat[1, 5] * x_mpc_k5_x5) + (A_mat[1, 6] * x_mpc_k5_x6) + (A_mat[1, 7] * x_mpc_k5_x7) + (A_mat[1, 8] * x_mpc_k5_x8) + (B_mat[1, 1] * u_mpc_k5_u1) + (B_mat[1, 2] * u_mpc_k5_u2) + (B_mat[1, 3] * u_mpc_k5_u3) + (B_mat[1, 4] * u_mpc_k5_u4) + (B_mat[1, 5] * u_mpc_k5_u5) + (B_mat[1, 6] * u_mpc_k5_u6);
    x_mpc_k6_x2 := (A_mat[2, 1] * x_mpc_k5_x1) + (A_mat[2, 2] * x_mpc_k5_x2) + (A_mat[2, 3] * x_mpc_k5_x3) + (A_mat[2, 4] * x_mpc_k5_x4) + (A_mat[2, 5] * x_mpc_k5_x5) + (A_mat[2, 6] * x_mpc_k5_x6) + (A_mat[2, 7] * x_mpc_k5_x7) + (A_mat[2, 8] * x_mpc_k5_x8) + (B_mat[2, 1] * u_mpc_k5_u1) + (B_mat[2, 2] * u_mpc_k5_u2) + (B_mat[2, 3] * u_mpc_k5_u3) + (B_mat[2, 4] * u_mpc_k5_u4) + (B_mat[2, 5] * u_mpc_k5_u5) + (B_mat[2, 6] * u_mpc_k5_u6);
    x_mpc_k6_x3 := (A_mat[3, 1] * x_mpc_k5_x1) + (A_mat[3, 2] * x_mpc_k5_x2) + (A_mat[3, 3] * x_mpc_k5_x3) + (A_mat[3, 4] * x_mpc_k5_x4) + (A_mat[3, 5] * x_mpc_k5_x5) + (A_mat[3, 6] * x_mpc_k5_x6) + (A_mat[3, 7] * x_mpc_k5_x7) + (A_mat[3, 8] * x_mpc_k5_x8) + (B_mat[3, 1] * u_mpc_k5_u1) + (B_mat[3, 2] * u_mpc_k5_u2) + (B_mat[3, 3] * u_mpc_k5_u3) + (B_mat[3, 4] * u_mpc_k5_u4) + (B_mat[3, 5] * u_mpc_k5_u5) + (B_mat[3, 6] * u_mpc_k5_u6);
    x_mpc_k6_x4 := (A_mat[4, 1] * x_mpc_k5_x1) + (A_mat[4, 2] * x_mpc_k5_x2) + (A_mat[4, 3] * x_mpc_k5_x3) + (A_mat[4, 4] * x_mpc_k5_x4) + (A_mat[4, 5] * x_mpc_k5_x5) + (A_mat[4, 6] * x_mpc_k5_x6) + (A_mat[4, 7] * x_mpc_k5_x7) + (A_mat[4, 8] * x_mpc_k5_x8) + (B_mat[4, 1] * u_mpc_k5_u1) + (B_mat[4, 2] * u_mpc_k5_u2) + (B_mat[4, 3] * u_mpc_k5_u3) + (B_mat[4, 4] * u_mpc_k5_u4) + (B_mat[4, 5] * u_mpc_k5_u5) + (B_mat[4, 6] * u_mpc_k5_u6);
    x_mpc_k6_x5 := (A_mat[5, 1] * x_mpc_k5_x1) + (A_mat[5, 2] * x_mpc_k5_x2) + (A_mat[5, 3] * x_mpc_k5_x3) + (A_mat[5, 4] * x_mpc_k5_x4) + (A_mat[5, 5] * x_mpc_k5_x5) + (A_mat[5, 6] * x_mpc_k5_x6) + (A_mat[5, 7] * x_mpc_k5_x7) + (A_mat[5, 8] * x_mpc_k5_x8) + (B_mat[5, 1] * u_mpc_k5_u1) + (B_mat[5, 2] * u_mpc_k5_u2) + (B_mat[5, 3] * u_mpc_k5_u3) + (B_mat[5, 4] * u_mpc_k5_u4) + (B_mat[5, 5] * u_mpc_k5_u5) + (B_mat[5, 6] * u_mpc_k5_u6);
    x_mpc_k6_x6 := (A_mat[6, 1] * x_mpc_k5_x1) + (A_mat[6, 2] * x_mpc_k5_x2) + (A_mat[6, 3] * x_mpc_k5_x3) + (A_mat[6, 4] * x_mpc_k5_x4) + (A_mat[6, 5] * x_mpc_k5_x5) + (A_mat[6, 6] * x_mpc_k5_x6) + (A_mat[6, 7] * x_mpc_k5_x7) + (A_mat[6, 8] * x_mpc_k5_x8) + (B_mat[6, 1] * u_mpc_k5_u1) + (B_mat[6, 2] * u_mpc_k5_u2) + (B_mat[6, 3] * u_mpc_k5_u3) + (B_mat[6, 4] * u_mpc_k5_u4) + (B_mat[6, 5] * u_mpc_k5_u5) + (B_mat[6, 6] * u_mpc_k5_u6);
    x_mpc_k6_x7 := (A_mat[7, 1] * x_mpc_k5_x1) + (A_mat[7, 2] * x_mpc_k5_x2) + (A_mat[7, 3] * x_mpc_k5_x3) + (A_mat[7, 4] * x_mpc_k5_x4) + (A_mat[7, 5] * x_mpc_k5_x5) + (A_mat[7, 6] * x_mpc_k5_x6) + (A_mat[7, 7] * x_mpc_k5_x7) + (A_mat[7, 8] * x_mpc_k5_x8) + (B_mat[7, 1] * u_mpc_k5_u1) + (B_mat[7, 2] * u_mpc_k5_u2) + (B_mat[7, 3] * u_mpc_k5_u3) + (B_mat[7, 4] * u_mpc_k5_u4) + (B_mat[7, 5] * u_mpc_k5_u5) + (B_mat[7, 6] * u_mpc_k5_u6);
    x_mpc_k6_x8 := (A_mat[8, 1] * x_mpc_k5_x1) + (A_mat[8, 2] * x_mpc_k5_x2) + (A_mat[8, 3] * x_mpc_k5_x3) + (A_mat[8, 4] * x_mpc_k5_x4) + (A_mat[8, 5] * x_mpc_k5_x5) + (A_mat[8, 6] * x_mpc_k5_x6) + (A_mat[8, 7] * x_mpc_k5_x7) + (A_mat[8, 8] * x_mpc_k5_x8) + (B_mat[8, 1] * u_mpc_k5_u1) + (B_mat[8, 2] * u_mpc_k5_u2) + (B_mat[8, 3] * u_mpc_k5_u3) + (B_mat[8, 4] * u_mpc_k5_u4) + (B_mat[8, 5] * u_mpc_k5_u5) + (B_mat[8, 6] * u_mpc_k5_u6);
    x_mpc_k7_x1 := (A_mat[1, 1] * x_mpc_k6_x1) + (A_mat[1, 2] * x_mpc_k6_x2) + (A_mat[1, 3] * x_mpc_k6_x3) + (A_mat[1, 4] * x_mpc_k6_x4) + (A_mat[1, 5] * x_mpc_k6_x5) + (A_mat[1, 6] * x_mpc_k6_x6) + (A_mat[1, 7] * x_mpc_k6_x7) + (A_mat[1, 8] * x_mpc_k6_x8) + (B_mat[1, 1] * u_mpc_k6_u1) + (B_mat[1, 2] * u_mpc_k6_u2) + (B_mat[1, 3] * u_mpc_k6_u3) + (B_mat[1, 4] * u_mpc_k6_u4) + (B_mat[1, 5] * u_mpc_k6_u5) + (B_mat[1, 6] * u_mpc_k6_u6);
    x_mpc_k7_x2 := (A_mat[2, 1] * x_mpc_k6_x1) + (A_mat[2, 2] * x_mpc_k6_x2) + (A_mat[2, 3] * x_mpc_k6_x3) + (A_mat[2, 4] * x_mpc_k6_x4) + (A_mat[2, 5] * x_mpc_k6_x5) + (A_mat[2, 6] * x_mpc_k6_x6) + (A_mat[2, 7] * x_mpc_k6_x7) + (A_mat[2, 8] * x_mpc_k6_x8) + (B_mat[2, 1] * u_mpc_k6_u1) + (B_mat[2, 2] * u_mpc_k6_u2) + (B_mat[2, 3] * u_mpc_k6_u3) + (B_mat[2, 4] * u_mpc_k6_u4) + (B_mat[2, 5] * u_mpc_k6_u5) + (B_mat[2, 6] * u_mpc_k6_u6);
    x_mpc_k7_x3 := (A_mat[3, 1] * x_mpc_k6_x1) + (A_mat[3, 2] * x_mpc_k6_x2) + (A_mat[3, 3] * x_mpc_k6_x3) + (A_mat[3, 4] * x_mpc_k6_x4) + (A_mat[3, 5] * x_mpc_k6_x5) + (A_mat[3, 6] * x_mpc_k6_x6) + (A_mat[3, 7] * x_mpc_k6_x7) + (A_mat[3, 8] * x_mpc_k6_x8) + (B_mat[3, 1] * u_mpc_k6_u1) + (B_mat[3, 2] * u_mpc_k6_u2) + (B_mat[3, 3] * u_mpc_k6_u3) + (B_mat[3, 4] * u_mpc_k6_u4) + (B_mat[3, 5] * u_mpc_k6_u5) + (B_mat[3, 6] * u_mpc_k6_u6);
    x_mpc_k7_x4 := (A_mat[4, 1] * x_mpc_k6_x1) + (A_mat[4, 2] * x_mpc_k6_x2) + (A_mat[4, 3] * x_mpc_k6_x3) + (A_mat[4, 4] * x_mpc_k6_x4) + (A_mat[4, 5] * x_mpc_k6_x5) + (A_mat[4, 6] * x_mpc_k6_x6) + (A_mat[4, 7] * x_mpc_k6_x7) + (A_mat[4, 8] * x_mpc_k6_x8) + (B_mat[4, 1] * u_mpc_k6_u1) + (B_mat[4, 2] * u_mpc_k6_u2) + (B_mat[4, 3] * u_mpc_k6_u3) + (B_mat[4, 4] * u_mpc_k6_u4) + (B_mat[4, 5] * u_mpc_k6_u5) + (B_mat[4, 6] * u_mpc_k6_u6);
    x_mpc_k7_x5 := (A_mat[5, 1] * x_mpc_k6_x1) + (A_mat[5, 2] * x_mpc_k6_x2) + (A_mat[5, 3] * x_mpc_k6_x3) + (A_mat[5, 4] * x_mpc_k6_x4) + (A_mat[5, 5] * x_mpc_k6_x5) + (A_mat[5, 6] * x_mpc_k6_x6) + (A_mat[5, 7] * x_mpc_k6_x7) + (A_mat[5, 8] * x_mpc_k6_x8) + (B_mat[5, 1] * u_mpc_k6_u1) + (B_mat[5, 2] * u_mpc_k6_u2) + (B_mat[5, 3] * u_mpc_k6_u3) + (B_mat[5, 4] * u_mpc_k6_u4) + (B_mat[5, 5] * u_mpc_k6_u5) + (B_mat[5, 6] * u_mpc_k6_u6);
    x_mpc_k7_x6 := (A_mat[6, 1] * x_mpc_k6_x1) + (A_mat[6, 2] * x_mpc_k6_x2) + (A_mat[6, 3] * x_mpc_k6_x3) + (A_mat[6, 4] * x_mpc_k6_x4) + (A_mat[6, 5] * x_mpc_k6_x5) + (A_mat[6, 6] * x_mpc_k6_x6) + (A_mat[6, 7] * x_mpc_k6_x7) + (A_mat[6, 8] * x_mpc_k6_x8) + (B_mat[6, 1] * u_mpc_k6_u1) + (B_mat[6, 2] * u_mpc_k6_u2) + (B_mat[6, 3] * u_mpc_k6_u3) + (B_mat[6, 4] * u_mpc_k6_u4) + (B_mat[6, 5] * u_mpc_k6_u5) + (B_mat[6, 6] * u_mpc_k6_u6);
    x_mpc_k7_x7 := (A_mat[7, 1] * x_mpc_k6_x1) + (A_mat[7, 2] * x_mpc_k6_x2) + (A_mat[7, 3] * x_mpc_k6_x3) + (A_mat[7, 4] * x_mpc_k6_x4) + (A_mat[7, 5] * x_mpc_k6_x5) + (A_mat[7, 6] * x_mpc_k6_x6) + (A_mat[7, 7] * x_mpc_k6_x7) + (A_mat[7, 8] * x_mpc_k6_x8) + (B_mat[7, 1] * u_mpc_k6_u1) + (B_mat[7, 2] * u_mpc_k6_u2) + (B_mat[7, 3] * u_mpc_k6_u3) + (B_mat[7, 4] * u_mpc_k6_u4) + (B_mat[7, 5] * u_mpc_k6_u5) + (B_mat[7, 6] * u_mpc_k6_u6);
    x_mpc_k7_x8 := (A_mat[8, 1] * x_mpc_k6_x1) + (A_mat[8, 2] * x_mpc_k6_x2) + (A_mat[8, 3] * x_mpc_k6_x3) + (A_mat[8, 4] * x_mpc_k6_x4) + (A_mat[8, 5] * x_mpc_k6_x5) + (A_mat[8, 6] * x_mpc_k6_x6) + (A_mat[8, 7] * x_mpc_k6_x7) + (A_mat[8, 8] * x_mpc_k6_x8) + (B_mat[8, 1] * u_mpc_k6_u1) + (B_mat[8, 2] * u_mpc_k6_u2) + (B_mat[8, 3] * u_mpc_k6_u3) + (B_mat[8, 4] * u_mpc_k6_u4) + (B_mat[8, 5] * u_mpc_k6_u5) + (B_mat[8, 6] * u_mpc_k6_u6);
    x_mpc_k8_x1 := (A_mat[1, 1] * x_mpc_k7_x1) + (A_mat[1, 2] * x_mpc_k7_x2) + (A_mat[1, 3] * x_mpc_k7_x3) + (A_mat[1, 4] * x_mpc_k7_x4) + (A_mat[1, 5] * x_mpc_k7_x5) + (A_mat[1, 6] * x_mpc_k7_x6) + (A_mat[1, 7] * x_mpc_k7_x7) + (A_mat[1, 8] * x_mpc_k7_x8) + (B_mat[1, 1] * u_mpc_k7_u1) + (B_mat[1, 2] * u_mpc_k7_u2) + (B_mat[1, 3] * u_mpc_k7_u3) + (B_mat[1, 4] * u_mpc_k7_u4) + (B_mat[1, 5] * u_mpc_k7_u5) + (B_mat[1, 6] * u_mpc_k7_u6);
    x_mpc_k8_x2 := (A_mat[2, 1] * x_mpc_k7_x1) + (A_mat[2, 2] * x_mpc_k7_x2) + (A_mat[2, 3] * x_mpc_k7_x3) + (A_mat[2, 4] * x_mpc_k7_x4) + (A_mat[2, 5] * x_mpc_k7_x5) + (A_mat[2, 6] * x_mpc_k7_x6) + (A_mat[2, 7] * x_mpc_k7_x7) + (A_mat[2, 8] * x_mpc_k7_x8) + (B_mat[2, 1] * u_mpc_k7_u1) + (B_mat[2, 2] * u_mpc_k7_u2) + (B_mat[2, 3] * u_mpc_k7_u3) + (B_mat[2, 4] * u_mpc_k7_u4) + (B_mat[2, 5] * u_mpc_k7_u5) + (B_mat[2, 6] * u_mpc_k7_u6);
    x_mpc_k8_x3 := (A_mat[3, 1] * x_mpc_k7_x1) + (A_mat[3, 2] * x_mpc_k7_x2) + (A_mat[3, 3] * x_mpc_k7_x3) + (A_mat[3, 4] * x_mpc_k7_x4) + (A_mat[3, 5] * x_mpc_k7_x5) + (A_mat[3, 6] * x_mpc_k7_x6) + (A_mat[3, 7] * x_mpc_k7_x7) + (A_mat[3, 8] * x_mpc_k7_x8) + (B_mat[3, 1] * u_mpc_k7_u1) + (B_mat[3, 2] * u_mpc_k7_u2) + (B_mat[3, 3] * u_mpc_k7_u3) + (B_mat[3, 4] * u_mpc_k7_u4) + (B_mat[3, 5] * u_mpc_k7_u5) + (B_mat[3, 6] * u_mpc_k7_u6);
    x_mpc_k8_x4 := (A_mat[4, 1] * x_mpc_k7_x1) + (A_mat[4, 2] * x_mpc_k7_x2) + (A_mat[4, 3] * x_mpc_k7_x3) + (A_mat[4, 4] * x_mpc_k7_x4) + (A_mat[4, 5] * x_mpc_k7_x5) + (A_mat[4, 6] * x_mpc_k7_x6) + (A_mat[4, 7] * x_mpc_k7_x7) + (A_mat[4, 8] * x_mpc_k7_x8) + (B_mat[4, 1] * u_mpc_k7_u1) + (B_mat[4, 2] * u_mpc_k7_u2) + (B_mat[4, 3] * u_mpc_k7_u3) + (B_mat[4, 4] * u_mpc_k7_u4) + (B_mat[4, 5] * u_mpc_k7_u5) + (B_mat[4, 6] * u_mpc_k7_u6);
    x_mpc_k8_x5 := (A_mat[5, 1] * x_mpc_k7_x1) + (A_mat[5, 2] * x_mpc_k7_x2) + (A_mat[5, 3] * x_mpc_k7_x3) + (A_mat[5, 4] * x_mpc_k7_x4) + (A_mat[5, 5] * x_mpc_k7_x5) + (A_mat[5, 6] * x_mpc_k7_x6) + (A_mat[5, 7] * x_mpc_k7_x7) + (A_mat[5, 8] * x_mpc_k7_x8) + (B_mat[5, 1] * u_mpc_k7_u1) + (B_mat[5, 2] * u_mpc_k7_u2) + (B_mat[5, 3] * u_mpc_k7_u3) + (B_mat[5, 4] * u_mpc_k7_u4) + (B_mat[5, 5] * u_mpc_k7_u5) + (B_mat[5, 6] * u_mpc_k7_u6);
    x_mpc_k8_x6 := (A_mat[6, 1] * x_mpc_k7_x1) + (A_mat[6, 2] * x_mpc_k7_x2) + (A_mat[6, 3] * x_mpc_k7_x3) + (A_mat[6, 4] * x_mpc_k7_x4) + (A_mat[6, 5] * x_mpc_k7_x5) + (A_mat[6, 6] * x_mpc_k7_x6) + (A_mat[6, 7] * x_mpc_k7_x7) + (A_mat[6, 8] * x_mpc_k7_x8) + (B_mat[6, 1] * u_mpc_k7_u1) + (B_mat[6, 2] * u_mpc_k7_u2) + (B_mat[6, 3] * u_mpc_k7_u3) + (B_mat[6, 4] * u_mpc_k7_u4) + (B_mat[6, 5] * u_mpc_k7_u5) + (B_mat[6, 6] * u_mpc_k7_u6);
    x_mpc_k8_x7 := (A_mat[7, 1] * x_mpc_k7_x1) + (A_mat[7, 2] * x_mpc_k7_x2) + (A_mat[7, 3] * x_mpc_k7_x3) + (A_mat[7, 4] * x_mpc_k7_x4) + (A_mat[7, 5] * x_mpc_k7_x5) + (A_mat[7, 6] * x_mpc_k7_x6) + (A_mat[7, 7] * x_mpc_k7_x7) + (A_mat[7, 8] * x_mpc_k7_x8) + (B_mat[7, 1] * u_mpc_k7_u1) + (B_mat[7, 2] * u_mpc_k7_u2) + (B_mat[7, 3] * u_mpc_k7_u3) + (B_mat[7, 4] * u_mpc_k7_u4) + (B_mat[7, 5] * u_mpc_k7_u5) + (B_mat[7, 6] * u_mpc_k7_u6);
    x_mpc_k8_x8 := (A_mat[8, 1] * x_mpc_k7_x1) + (A_mat[8, 2] * x_mpc_k7_x2) + (A_mat[8, 3] * x_mpc_k7_x3) + (A_mat[8, 4] * x_mpc_k7_x4) + (A_mat[8, 5] * x_mpc_k7_x5) + (A_mat[8, 6] * x_mpc_k7_x6) + (A_mat[8, 7] * x_mpc_k7_x7) + (A_mat[8, 8] * x_mpc_k7_x8) + (B_mat[8, 1] * u_mpc_k7_u1) + (B_mat[8, 2] * u_mpc_k7_u2) + (B_mat[8, 3] * u_mpc_k7_u3) + (B_mat[8, 4] * u_mpc_k7_u4) + (B_mat[8, 5] * u_mpc_k7_u5) + (B_mat[8, 6] * u_mpc_k7_u6);

    (* Step 3.2: Reverse-Time Adjoint (Costate) Backpropagation k = 8 down to 1 *)
    lam_k8_x1 := 2.0 * P_mpc[1] * (x_mpc_k8_x1 - x_ref[1]);
    lam_k8_x2 := 2.0 * P_mpc[2] * (x_mpc_k8_x2 - x_ref[2]);
    lam_k8_x3 := 2.0 * P_mpc[3] * (x_mpc_k8_x3 - x_ref[3]);
    lam_k8_x4 := 2.0 * P_mpc[4] * (x_mpc_k8_x4 - x_ref[4]);
    lam_k8_x5 := 2.0 * P_mpc[5] * (x_mpc_k8_x5 - x_ref[5]);
    lam_k8_x6 := 2.0 * P_mpc[6] * (x_mpc_k8_x6 - x_ref[6]);
    lam_k8_x7 := 2.0 * P_mpc[7] * (x_mpc_k8_x7 - x_ref[7]);
    lam_k8_x8 := 2.0 * P_mpc[8] * (x_mpc_k8_x8 - x_ref[8]);
    lam_k7_x1 := 2.0 * Q_mpc[1] * (x_mpc_k7_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k8_x1) + (A_mat[2, 1] * lam_k8_x2) + (A_mat[3, 1] * lam_k8_x3) + (A_mat[4, 1] * lam_k8_x4) + (A_mat[5, 1] * lam_k8_x5) + (A_mat[6, 1] * lam_k8_x6) + (A_mat[7, 1] * lam_k8_x7) + (A_mat[8, 1] * lam_k8_x8);
    lam_k7_x2 := 2.0 * Q_mpc[2] * (x_mpc_k7_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k8_x1) + (A_mat[2, 2] * lam_k8_x2) + (A_mat[3, 2] * lam_k8_x3) + (A_mat[4, 2] * lam_k8_x4) + (A_mat[5, 2] * lam_k8_x5) + (A_mat[6, 2] * lam_k8_x6) + (A_mat[7, 2] * lam_k8_x7) + (A_mat[8, 2] * lam_k8_x8);
    lam_k7_x3 := 2.0 * Q_mpc[3] * (x_mpc_k7_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k8_x1) + (A_mat[2, 3] * lam_k8_x2) + (A_mat[3, 3] * lam_k8_x3) + (A_mat[4, 3] * lam_k8_x4) + (A_mat[5, 3] * lam_k8_x5) + (A_mat[6, 3] * lam_k8_x6) + (A_mat[7, 3] * lam_k8_x7) + (A_mat[8, 3] * lam_k8_x8);
    lam_k7_x4 := 2.0 * Q_mpc[4] * (x_mpc_k7_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k8_x1) + (A_mat[2, 4] * lam_k8_x2) + (A_mat[3, 4] * lam_k8_x3) + (A_mat[4, 4] * lam_k8_x4) + (A_mat[5, 4] * lam_k8_x5) + (A_mat[6, 4] * lam_k8_x6) + (A_mat[7, 4] * lam_k8_x7) + (A_mat[8, 4] * lam_k8_x8);
    lam_k7_x5 := 2.0 * Q_mpc[5] * (x_mpc_k7_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k8_x1) + (A_mat[2, 5] * lam_k8_x2) + (A_mat[3, 5] * lam_k8_x3) + (A_mat[4, 5] * lam_k8_x4) + (A_mat[5, 5] * lam_k8_x5) + (A_mat[6, 5] * lam_k8_x6) + (A_mat[7, 5] * lam_k8_x7) + (A_mat[8, 5] * lam_k8_x8);
    lam_k7_x6 := 2.0 * Q_mpc[6] * (x_mpc_k7_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k8_x1) + (A_mat[2, 6] * lam_k8_x2) + (A_mat[3, 6] * lam_k8_x3) + (A_mat[4, 6] * lam_k8_x4) + (A_mat[5, 6] * lam_k8_x5) + (A_mat[6, 6] * lam_k8_x6) + (A_mat[7, 6] * lam_k8_x7) + (A_mat[8, 6] * lam_k8_x8);
    lam_k7_x7 := 2.0 * Q_mpc[7] * (x_mpc_k7_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k8_x1) + (A_mat[2, 7] * lam_k8_x2) + (A_mat[3, 7] * lam_k8_x3) + (A_mat[4, 7] * lam_k8_x4) + (A_mat[5, 7] * lam_k8_x5) + (A_mat[6, 7] * lam_k8_x6) + (A_mat[7, 7] * lam_k8_x7) + (A_mat[8, 7] * lam_k8_x8);
    lam_k7_x8 := 2.0 * Q_mpc[8] * (x_mpc_k7_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k8_x1) + (A_mat[2, 8] * lam_k8_x2) + (A_mat[3, 8] * lam_k8_x3) + (A_mat[4, 8] * lam_k8_x4) + (A_mat[5, 8] * lam_k8_x5) + (A_mat[6, 8] * lam_k8_x6) + (A_mat[7, 8] * lam_k8_x7) + (A_mat[8, 8] * lam_k8_x8);
    lam_k6_x1 := 2.0 * Q_mpc[1] * (x_mpc_k6_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k7_x1) + (A_mat[2, 1] * lam_k7_x2) + (A_mat[3, 1] * lam_k7_x3) + (A_mat[4, 1] * lam_k7_x4) + (A_mat[5, 1] * lam_k7_x5) + (A_mat[6, 1] * lam_k7_x6) + (A_mat[7, 1] * lam_k7_x7) + (A_mat[8, 1] * lam_k7_x8);
    lam_k6_x2 := 2.0 * Q_mpc[2] * (x_mpc_k6_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k7_x1) + (A_mat[2, 2] * lam_k7_x2) + (A_mat[3, 2] * lam_k7_x3) + (A_mat[4, 2] * lam_k7_x4) + (A_mat[5, 2] * lam_k7_x5) + (A_mat[6, 2] * lam_k7_x6) + (A_mat[7, 2] * lam_k7_x7) + (A_mat[8, 2] * lam_k7_x8);
    lam_k6_x3 := 2.0 * Q_mpc[3] * (x_mpc_k6_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k7_x1) + (A_mat[2, 3] * lam_k7_x2) + (A_mat[3, 3] * lam_k7_x3) + (A_mat[4, 3] * lam_k7_x4) + (A_mat[5, 3] * lam_k7_x5) + (A_mat[6, 3] * lam_k7_x6) + (A_mat[7, 3] * lam_k7_x7) + (A_mat[8, 3] * lam_k7_x8);
    lam_k6_x4 := 2.0 * Q_mpc[4] * (x_mpc_k6_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k7_x1) + (A_mat[2, 4] * lam_k7_x2) + (A_mat[3, 4] * lam_k7_x3) + (A_mat[4, 4] * lam_k7_x4) + (A_mat[5, 4] * lam_k7_x5) + (A_mat[6, 4] * lam_k7_x6) + (A_mat[7, 4] * lam_k7_x7) + (A_mat[8, 4] * lam_k7_x8);
    lam_k6_x5 := 2.0 * Q_mpc[5] * (x_mpc_k6_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k7_x1) + (A_mat[2, 5] * lam_k7_x2) + (A_mat[3, 5] * lam_k7_x3) + (A_mat[4, 5] * lam_k7_x4) + (A_mat[5, 5] * lam_k7_x5) + (A_mat[6, 5] * lam_k7_x6) + (A_mat[7, 5] * lam_k7_x7) + (A_mat[8, 5] * lam_k7_x8);
    lam_k6_x6 := 2.0 * Q_mpc[6] * (x_mpc_k6_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k7_x1) + (A_mat[2, 6] * lam_k7_x2) + (A_mat[3, 6] * lam_k7_x3) + (A_mat[4, 6] * lam_k7_x4) + (A_mat[5, 6] * lam_k7_x5) + (A_mat[6, 6] * lam_k7_x6) + (A_mat[7, 6] * lam_k7_x7) + (A_mat[8, 6] * lam_k7_x8);
    lam_k6_x7 := 2.0 * Q_mpc[7] * (x_mpc_k6_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k7_x1) + (A_mat[2, 7] * lam_k7_x2) + (A_mat[3, 7] * lam_k7_x3) + (A_mat[4, 7] * lam_k7_x4) + (A_mat[5, 7] * lam_k7_x5) + (A_mat[6, 7] * lam_k7_x6) + (A_mat[7, 7] * lam_k7_x7) + (A_mat[8, 7] * lam_k7_x8);
    lam_k6_x8 := 2.0 * Q_mpc[8] * (x_mpc_k6_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k7_x1) + (A_mat[2, 8] * lam_k7_x2) + (A_mat[3, 8] * lam_k7_x3) + (A_mat[4, 8] * lam_k7_x4) + (A_mat[5, 8] * lam_k7_x5) + (A_mat[6, 8] * lam_k7_x6) + (A_mat[7, 8] * lam_k7_x7) + (A_mat[8, 8] * lam_k7_x8);
    lam_k5_x1 := 2.0 * Q_mpc[1] * (x_mpc_k5_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k6_x1) + (A_mat[2, 1] * lam_k6_x2) + (A_mat[3, 1] * lam_k6_x3) + (A_mat[4, 1] * lam_k6_x4) + (A_mat[5, 1] * lam_k6_x5) + (A_mat[6, 1] * lam_k6_x6) + (A_mat[7, 1] * lam_k6_x7) + (A_mat[8, 1] * lam_k6_x8);
    lam_k5_x2 := 2.0 * Q_mpc[2] * (x_mpc_k5_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k6_x1) + (A_mat[2, 2] * lam_k6_x2) + (A_mat[3, 2] * lam_k6_x3) + (A_mat[4, 2] * lam_k6_x4) + (A_mat[5, 2] * lam_k6_x5) + (A_mat[6, 2] * lam_k6_x6) + (A_mat[7, 2] * lam_k6_x7) + (A_mat[8, 2] * lam_k6_x8);
    lam_k5_x3 := 2.0 * Q_mpc[3] * (x_mpc_k5_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k6_x1) + (A_mat[2, 3] * lam_k6_x2) + (A_mat[3, 3] * lam_k6_x3) + (A_mat[4, 3] * lam_k6_x4) + (A_mat[5, 3] * lam_k6_x5) + (A_mat[6, 3] * lam_k6_x6) + (A_mat[7, 3] * lam_k6_x7) + (A_mat[8, 3] * lam_k6_x8);
    lam_k5_x4 := 2.0 * Q_mpc[4] * (x_mpc_k5_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k6_x1) + (A_mat[2, 4] * lam_k6_x2) + (A_mat[3, 4] * lam_k6_x3) + (A_mat[4, 4] * lam_k6_x4) + (A_mat[5, 4] * lam_k6_x5) + (A_mat[6, 4] * lam_k6_x6) + (A_mat[7, 4] * lam_k6_x7) + (A_mat[8, 4] * lam_k6_x8);
    lam_k5_x5 := 2.0 * Q_mpc[5] * (x_mpc_k5_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k6_x1) + (A_mat[2, 5] * lam_k6_x2) + (A_mat[3, 5] * lam_k6_x3) + (A_mat[4, 5] * lam_k6_x4) + (A_mat[5, 5] * lam_k6_x5) + (A_mat[6, 5] * lam_k6_x6) + (A_mat[7, 5] * lam_k6_x7) + (A_mat[8, 5] * lam_k6_x8);
    lam_k5_x6 := 2.0 * Q_mpc[6] * (x_mpc_k5_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k6_x1) + (A_mat[2, 6] * lam_k6_x2) + (A_mat[3, 6] * lam_k6_x3) + (A_mat[4, 6] * lam_k6_x4) + (A_mat[5, 6] * lam_k6_x5) + (A_mat[6, 6] * lam_k6_x6) + (A_mat[7, 6] * lam_k6_x7) + (A_mat[8, 6] * lam_k6_x8);
    lam_k5_x7 := 2.0 * Q_mpc[7] * (x_mpc_k5_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k6_x1) + (A_mat[2, 7] * lam_k6_x2) + (A_mat[3, 7] * lam_k6_x3) + (A_mat[4, 7] * lam_k6_x4) + (A_mat[5, 7] * lam_k6_x5) + (A_mat[6, 7] * lam_k6_x6) + (A_mat[7, 7] * lam_k6_x7) + (A_mat[8, 7] * lam_k6_x8);
    lam_k5_x8 := 2.0 * Q_mpc[8] * (x_mpc_k5_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k6_x1) + (A_mat[2, 8] * lam_k6_x2) + (A_mat[3, 8] * lam_k6_x3) + (A_mat[4, 8] * lam_k6_x4) + (A_mat[5, 8] * lam_k6_x5) + (A_mat[6, 8] * lam_k6_x6) + (A_mat[7, 8] * lam_k6_x7) + (A_mat[8, 8] * lam_k6_x8);
    lam_k4_x1 := 2.0 * Q_mpc[1] * (x_mpc_k4_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k5_x1) + (A_mat[2, 1] * lam_k5_x2) + (A_mat[3, 1] * lam_k5_x3) + (A_mat[4, 1] * lam_k5_x4) + (A_mat[5, 1] * lam_k5_x5) + (A_mat[6, 1] * lam_k5_x6) + (A_mat[7, 1] * lam_k5_x7) + (A_mat[8, 1] * lam_k5_x8);
    lam_k4_x2 := 2.0 * Q_mpc[2] * (x_mpc_k4_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k5_x1) + (A_mat[2, 2] * lam_k5_x2) + (A_mat[3, 2] * lam_k5_x3) + (A_mat[4, 2] * lam_k5_x4) + (A_mat[5, 2] * lam_k5_x5) + (A_mat[6, 2] * lam_k5_x6) + (A_mat[7, 2] * lam_k5_x7) + (A_mat[8, 2] * lam_k5_x8);
    lam_k4_x3 := 2.0 * Q_mpc[3] * (x_mpc_k4_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k5_x1) + (A_mat[2, 3] * lam_k5_x2) + (A_mat[3, 3] * lam_k5_x3) + (A_mat[4, 3] * lam_k5_x4) + (A_mat[5, 3] * lam_k5_x5) + (A_mat[6, 3] * lam_k5_x6) + (A_mat[7, 3] * lam_k5_x7) + (A_mat[8, 3] * lam_k5_x8);
    lam_k4_x4 := 2.0 * Q_mpc[4] * (x_mpc_k4_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k5_x1) + (A_mat[2, 4] * lam_k5_x2) + (A_mat[3, 4] * lam_k5_x3) + (A_mat[4, 4] * lam_k5_x4) + (A_mat[5, 4] * lam_k5_x5) + (A_mat[6, 4] * lam_k5_x6) + (A_mat[7, 4] * lam_k5_x7) + (A_mat[8, 4] * lam_k5_x8);
    lam_k4_x5 := 2.0 * Q_mpc[5] * (x_mpc_k4_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k5_x1) + (A_mat[2, 5] * lam_k5_x2) + (A_mat[3, 5] * lam_k5_x3) + (A_mat[4, 5] * lam_k5_x4) + (A_mat[5, 5] * lam_k5_x5) + (A_mat[6, 5] * lam_k5_x6) + (A_mat[7, 5] * lam_k5_x7) + (A_mat[8, 5] * lam_k5_x8);
    lam_k4_x6 := 2.0 * Q_mpc[6] * (x_mpc_k4_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k5_x1) + (A_mat[2, 6] * lam_k5_x2) + (A_mat[3, 6] * lam_k5_x3) + (A_mat[4, 6] * lam_k5_x4) + (A_mat[5, 6] * lam_k5_x5) + (A_mat[6, 6] * lam_k5_x6) + (A_mat[7, 6] * lam_k5_x7) + (A_mat[8, 6] * lam_k5_x8);
    lam_k4_x7 := 2.0 * Q_mpc[7] * (x_mpc_k4_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k5_x1) + (A_mat[2, 7] * lam_k5_x2) + (A_mat[3, 7] * lam_k5_x3) + (A_mat[4, 7] * lam_k5_x4) + (A_mat[5, 7] * lam_k5_x5) + (A_mat[6, 7] * lam_k5_x6) + (A_mat[7, 7] * lam_k5_x7) + (A_mat[8, 7] * lam_k5_x8);
    lam_k4_x8 := 2.0 * Q_mpc[8] * (x_mpc_k4_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k5_x1) + (A_mat[2, 8] * lam_k5_x2) + (A_mat[3, 8] * lam_k5_x3) + (A_mat[4, 8] * lam_k5_x4) + (A_mat[5, 8] * lam_k5_x5) + (A_mat[6, 8] * lam_k5_x6) + (A_mat[7, 8] * lam_k5_x7) + (A_mat[8, 8] * lam_k5_x8);
    lam_k3_x1 := 2.0 * Q_mpc[1] * (x_mpc_k3_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k4_x1) + (A_mat[2, 1] * lam_k4_x2) + (A_mat[3, 1] * lam_k4_x3) + (A_mat[4, 1] * lam_k4_x4) + (A_mat[5, 1] * lam_k4_x5) + (A_mat[6, 1] * lam_k4_x6) + (A_mat[7, 1] * lam_k4_x7) + (A_mat[8, 1] * lam_k4_x8);
    lam_k3_x2 := 2.0 * Q_mpc[2] * (x_mpc_k3_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k4_x1) + (A_mat[2, 2] * lam_k4_x2) + (A_mat[3, 2] * lam_k4_x3) + (A_mat[4, 2] * lam_k4_x4) + (A_mat[5, 2] * lam_k4_x5) + (A_mat[6, 2] * lam_k4_x6) + (A_mat[7, 2] * lam_k4_x7) + (A_mat[8, 2] * lam_k4_x8);
    lam_k3_x3 := 2.0 * Q_mpc[3] * (x_mpc_k3_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k4_x1) + (A_mat[2, 3] * lam_k4_x2) + (A_mat[3, 3] * lam_k4_x3) + (A_mat[4, 3] * lam_k4_x4) + (A_mat[5, 3] * lam_k4_x5) + (A_mat[6, 3] * lam_k4_x6) + (A_mat[7, 3] * lam_k4_x7) + (A_mat[8, 3] * lam_k4_x8);
    lam_k3_x4 := 2.0 * Q_mpc[4] * (x_mpc_k3_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k4_x1) + (A_mat[2, 4] * lam_k4_x2) + (A_mat[3, 4] * lam_k4_x3) + (A_mat[4, 4] * lam_k4_x4) + (A_mat[5, 4] * lam_k4_x5) + (A_mat[6, 4] * lam_k4_x6) + (A_mat[7, 4] * lam_k4_x7) + (A_mat[8, 4] * lam_k4_x8);
    lam_k3_x5 := 2.0 * Q_mpc[5] * (x_mpc_k3_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k4_x1) + (A_mat[2, 5] * lam_k4_x2) + (A_mat[3, 5] * lam_k4_x3) + (A_mat[4, 5] * lam_k4_x4) + (A_mat[5, 5] * lam_k4_x5) + (A_mat[6, 5] * lam_k4_x6) + (A_mat[7, 5] * lam_k4_x7) + (A_mat[8, 5] * lam_k4_x8);
    lam_k3_x6 := 2.0 * Q_mpc[6] * (x_mpc_k3_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k4_x1) + (A_mat[2, 6] * lam_k4_x2) + (A_mat[3, 6] * lam_k4_x3) + (A_mat[4, 6] * lam_k4_x4) + (A_mat[5, 6] * lam_k4_x5) + (A_mat[6, 6] * lam_k4_x6) + (A_mat[7, 6] * lam_k4_x7) + (A_mat[8, 6] * lam_k4_x8);
    lam_k3_x7 := 2.0 * Q_mpc[7] * (x_mpc_k3_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k4_x1) + (A_mat[2, 7] * lam_k4_x2) + (A_mat[3, 7] * lam_k4_x3) + (A_mat[4, 7] * lam_k4_x4) + (A_mat[5, 7] * lam_k4_x5) + (A_mat[6, 7] * lam_k4_x6) + (A_mat[7, 7] * lam_k4_x7) + (A_mat[8, 7] * lam_k4_x8);
    lam_k3_x8 := 2.0 * Q_mpc[8] * (x_mpc_k3_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k4_x1) + (A_mat[2, 8] * lam_k4_x2) + (A_mat[3, 8] * lam_k4_x3) + (A_mat[4, 8] * lam_k4_x4) + (A_mat[5, 8] * lam_k4_x5) + (A_mat[6, 8] * lam_k4_x6) + (A_mat[7, 8] * lam_k4_x7) + (A_mat[8, 8] * lam_k4_x8);
    lam_k2_x1 := 2.0 * Q_mpc[1] * (x_mpc_k2_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k3_x1) + (A_mat[2, 1] * lam_k3_x2) + (A_mat[3, 1] * lam_k3_x3) + (A_mat[4, 1] * lam_k3_x4) + (A_mat[5, 1] * lam_k3_x5) + (A_mat[6, 1] * lam_k3_x6) + (A_mat[7, 1] * lam_k3_x7) + (A_mat[8, 1] * lam_k3_x8);
    lam_k2_x2 := 2.0 * Q_mpc[2] * (x_mpc_k2_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k3_x1) + (A_mat[2, 2] * lam_k3_x2) + (A_mat[3, 2] * lam_k3_x3) + (A_mat[4, 2] * lam_k3_x4) + (A_mat[5, 2] * lam_k3_x5) + (A_mat[6, 2] * lam_k3_x6) + (A_mat[7, 2] * lam_k3_x7) + (A_mat[8, 2] * lam_k3_x8);
    lam_k2_x3 := 2.0 * Q_mpc[3] * (x_mpc_k2_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k3_x1) + (A_mat[2, 3] * lam_k3_x2) + (A_mat[3, 3] * lam_k3_x3) + (A_mat[4, 3] * lam_k3_x4) + (A_mat[5, 3] * lam_k3_x5) + (A_mat[6, 3] * lam_k3_x6) + (A_mat[7, 3] * lam_k3_x7) + (A_mat[8, 3] * lam_k3_x8);
    lam_k2_x4 := 2.0 * Q_mpc[4] * (x_mpc_k2_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k3_x1) + (A_mat[2, 4] * lam_k3_x2) + (A_mat[3, 4] * lam_k3_x3) + (A_mat[4, 4] * lam_k3_x4) + (A_mat[5, 4] * lam_k3_x5) + (A_mat[6, 4] * lam_k3_x6) + (A_mat[7, 4] * lam_k3_x7) + (A_mat[8, 4] * lam_k3_x8);
    lam_k2_x5 := 2.0 * Q_mpc[5] * (x_mpc_k2_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k3_x1) + (A_mat[2, 5] * lam_k3_x2) + (A_mat[3, 5] * lam_k3_x3) + (A_mat[4, 5] * lam_k3_x4) + (A_mat[5, 5] * lam_k3_x5) + (A_mat[6, 5] * lam_k3_x6) + (A_mat[7, 5] * lam_k3_x7) + (A_mat[8, 5] * lam_k3_x8);
    lam_k2_x6 := 2.0 * Q_mpc[6] * (x_mpc_k2_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k3_x1) + (A_mat[2, 6] * lam_k3_x2) + (A_mat[3, 6] * lam_k3_x3) + (A_mat[4, 6] * lam_k3_x4) + (A_mat[5, 6] * lam_k3_x5) + (A_mat[6, 6] * lam_k3_x6) + (A_mat[7, 6] * lam_k3_x7) + (A_mat[8, 6] * lam_k3_x8);
    lam_k2_x7 := 2.0 * Q_mpc[7] * (x_mpc_k2_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k3_x1) + (A_mat[2, 7] * lam_k3_x2) + (A_mat[3, 7] * lam_k3_x3) + (A_mat[4, 7] * lam_k3_x4) + (A_mat[5, 7] * lam_k3_x5) + (A_mat[6, 7] * lam_k3_x6) + (A_mat[7, 7] * lam_k3_x7) + (A_mat[8, 7] * lam_k3_x8);
    lam_k2_x8 := 2.0 * Q_mpc[8] * (x_mpc_k2_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k3_x1) + (A_mat[2, 8] * lam_k3_x2) + (A_mat[3, 8] * lam_k3_x3) + (A_mat[4, 8] * lam_k3_x4) + (A_mat[5, 8] * lam_k3_x5) + (A_mat[6, 8] * lam_k3_x6) + (A_mat[7, 8] * lam_k3_x7) + (A_mat[8, 8] * lam_k3_x8);
    lam_k1_x1 := 2.0 * Q_mpc[1] * (x_mpc_k1_x1 - x_ref[1]) + (A_mat[1, 1] * lam_k2_x1) + (A_mat[2, 1] * lam_k2_x2) + (A_mat[3, 1] * lam_k2_x3) + (A_mat[4, 1] * lam_k2_x4) + (A_mat[5, 1] * lam_k2_x5) + (A_mat[6, 1] * lam_k2_x6) + (A_mat[7, 1] * lam_k2_x7) + (A_mat[8, 1] * lam_k2_x8);
    lam_k1_x2 := 2.0 * Q_mpc[2] * (x_mpc_k1_x2 - x_ref[2]) + (A_mat[1, 2] * lam_k2_x1) + (A_mat[2, 2] * lam_k2_x2) + (A_mat[3, 2] * lam_k2_x3) + (A_mat[4, 2] * lam_k2_x4) + (A_mat[5, 2] * lam_k2_x5) + (A_mat[6, 2] * lam_k2_x6) + (A_mat[7, 2] * lam_k2_x7) + (A_mat[8, 2] * lam_k2_x8);
    lam_k1_x3 := 2.0 * Q_mpc[3] * (x_mpc_k1_x3 - x_ref[3]) + (A_mat[1, 3] * lam_k2_x1) + (A_mat[2, 3] * lam_k2_x2) + (A_mat[3, 3] * lam_k2_x3) + (A_mat[4, 3] * lam_k2_x4) + (A_mat[5, 3] * lam_k2_x5) + (A_mat[6, 3] * lam_k2_x6) + (A_mat[7, 3] * lam_k2_x7) + (A_mat[8, 3] * lam_k2_x8);
    lam_k1_x4 := 2.0 * Q_mpc[4] * (x_mpc_k1_x4 - x_ref[4]) + (A_mat[1, 4] * lam_k2_x1) + (A_mat[2, 4] * lam_k2_x2) + (A_mat[3, 4] * lam_k2_x3) + (A_mat[4, 4] * lam_k2_x4) + (A_mat[5, 4] * lam_k2_x5) + (A_mat[6, 4] * lam_k2_x6) + (A_mat[7, 4] * lam_k2_x7) + (A_mat[8, 4] * lam_k2_x8);
    lam_k1_x5 := 2.0 * Q_mpc[5] * (x_mpc_k1_x5 - x_ref[5]) + (A_mat[1, 5] * lam_k2_x1) + (A_mat[2, 5] * lam_k2_x2) + (A_mat[3, 5] * lam_k2_x3) + (A_mat[4, 5] * lam_k2_x4) + (A_mat[5, 5] * lam_k2_x5) + (A_mat[6, 5] * lam_k2_x6) + (A_mat[7, 5] * lam_k2_x7) + (A_mat[8, 5] * lam_k2_x8);
    lam_k1_x6 := 2.0 * Q_mpc[6] * (x_mpc_k1_x6 - x_ref[6]) + (A_mat[1, 6] * lam_k2_x1) + (A_mat[2, 6] * lam_k2_x2) + (A_mat[3, 6] * lam_k2_x3) + (A_mat[4, 6] * lam_k2_x4) + (A_mat[5, 6] * lam_k2_x5) + (A_mat[6, 6] * lam_k2_x6) + (A_mat[7, 6] * lam_k2_x7) + (A_mat[8, 6] * lam_k2_x8);
    lam_k1_x7 := 2.0 * Q_mpc[7] * (x_mpc_k1_x7 - x_ref[7]) + (A_mat[1, 7] * lam_k2_x1) + (A_mat[2, 7] * lam_k2_x2) + (A_mat[3, 7] * lam_k2_x3) + (A_mat[4, 7] * lam_k2_x4) + (A_mat[5, 7] * lam_k2_x5) + (A_mat[6, 7] * lam_k2_x6) + (A_mat[7, 7] * lam_k2_x7) + (A_mat[8, 7] * lam_k2_x8);
    lam_k1_x8 := 2.0 * Q_mpc[8] * (x_mpc_k1_x8 - x_ref[8]) + (A_mat[1, 8] * lam_k2_x1) + (A_mat[2, 8] * lam_k2_x2) + (A_mat[3, 8] * lam_k2_x3) + (A_mat[4, 8] * lam_k2_x4) + (A_mat[5, 8] * lam_k2_x5) + (A_mat[6, 8] * lam_k2_x6) + (A_mat[7, 8] * lam_k2_x7) + (A_mat[8, 8] * lam_k2_x8);

    (* Step 3.3: Control Gradient Assembly, PGD Update, Box & Slew Projection *)
    rMPC_GradNorm := 0.0;
    g_mpc_k0_u1 := (2.0 * R_mpc[1] * u_mpc_k0_u1) + (2.0 * S_mpc[1] * (u_mpc_k0_u1 - u_curr[1])) - 2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1) + (B_mat[1, 1] * lam_k1_x1) + (B_mat[2, 1] * lam_k1_x2) + (B_mat[3, 1] * lam_k1_x3) + (B_mat[4, 1] * lam_k1_x4) + (B_mat[5, 1] * lam_k1_x5) + (B_mat[6, 1] * lam_k1_x6) + (B_mat[7, 1] * lam_k1_x7) + (B_mat[8, 1] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u1 * g_mpc_k0_u1);
    u_mpc_k0_u1 := u_mpc_k0_u1 - (rMPC_PGD_Alpha * g_mpc_k0_u1);
    IF u_mpc_k0_u1 < u_min[1] THEN u_mpc_k0_u1 := u_min[1]; ELSIF u_mpc_k0_u1 > u_max[1] THEN u_mpc_k0_u1 := u_max[1]; END_IF;
    IF (u_mpc_k0_u1 - u_curr[1]) > du_max[1] THEN u_mpc_k0_u1 := u_curr[1] + du_max[1]; ELSIF (u_mpc_k0_u1 - u_curr[1]) < (-du_max[1]) THEN u_mpc_k0_u1 := u_curr[1] - du_max[1]; END_IF;
    g_mpc_k0_u2 := (2.0 * R_mpc[2] * u_mpc_k0_u2) + (2.0 * S_mpc[2] * (u_mpc_k0_u2 - u_curr[2])) - 2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2) + (B_mat[1, 2] * lam_k1_x1) + (B_mat[2, 2] * lam_k1_x2) + (B_mat[3, 2] * lam_k1_x3) + (B_mat[4, 2] * lam_k1_x4) + (B_mat[5, 2] * lam_k1_x5) + (B_mat[6, 2] * lam_k1_x6) + (B_mat[7, 2] * lam_k1_x7) + (B_mat[8, 2] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u2 * g_mpc_k0_u2);
    u_mpc_k0_u2 := u_mpc_k0_u2 - (rMPC_PGD_Alpha * g_mpc_k0_u2);
    IF u_mpc_k0_u2 < u_min[2] THEN u_mpc_k0_u2 := u_min[2]; ELSIF u_mpc_k0_u2 > u_max[2] THEN u_mpc_k0_u2 := u_max[2]; END_IF;
    IF (u_mpc_k0_u2 - u_curr[2]) > du_max[2] THEN u_mpc_k0_u2 := u_curr[2] + du_max[2]; ELSIF (u_mpc_k0_u2 - u_curr[2]) < (-du_max[2]) THEN u_mpc_k0_u2 := u_curr[2] - du_max[2]; END_IF;
    g_mpc_k0_u3 := (2.0 * R_mpc[3] * u_mpc_k0_u3) + (2.0 * S_mpc[3] * (u_mpc_k0_u3 - u_curr[3])) - 2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3) + (B_mat[1, 3] * lam_k1_x1) + (B_mat[2, 3] * lam_k1_x2) + (B_mat[3, 3] * lam_k1_x3) + (B_mat[4, 3] * lam_k1_x4) + (B_mat[5, 3] * lam_k1_x5) + (B_mat[6, 3] * lam_k1_x6) + (B_mat[7, 3] * lam_k1_x7) + (B_mat[8, 3] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u3 * g_mpc_k0_u3);
    u_mpc_k0_u3 := u_mpc_k0_u3 - (rMPC_PGD_Alpha * g_mpc_k0_u3);
    IF u_mpc_k0_u3 < u_min[3] THEN u_mpc_k0_u3 := u_min[3]; ELSIF u_mpc_k0_u3 > u_max[3] THEN u_mpc_k0_u3 := u_max[3]; END_IF;
    IF (u_mpc_k0_u3 - u_curr[3]) > du_max[3] THEN u_mpc_k0_u3 := u_curr[3] + du_max[3]; ELSIF (u_mpc_k0_u3 - u_curr[3]) < (-du_max[3]) THEN u_mpc_k0_u3 := u_curr[3] - du_max[3]; END_IF;
    g_mpc_k0_u4 := (2.0 * R_mpc[4] * u_mpc_k0_u4) + (2.0 * S_mpc[4] * (u_mpc_k0_u4 - u_curr[4])) - 2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4) + (B_mat[1, 4] * lam_k1_x1) + (B_mat[2, 4] * lam_k1_x2) + (B_mat[3, 4] * lam_k1_x3) + (B_mat[4, 4] * lam_k1_x4) + (B_mat[5, 4] * lam_k1_x5) + (B_mat[6, 4] * lam_k1_x6) + (B_mat[7, 4] * lam_k1_x7) + (B_mat[8, 4] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u4 * g_mpc_k0_u4);
    u_mpc_k0_u4 := u_mpc_k0_u4 - (rMPC_PGD_Alpha * g_mpc_k0_u4);
    IF u_mpc_k0_u4 < u_min[4] THEN u_mpc_k0_u4 := u_min[4]; ELSIF u_mpc_k0_u4 > u_max[4] THEN u_mpc_k0_u4 := u_max[4]; END_IF;
    IF (u_mpc_k0_u4 - u_curr[4]) > du_max[4] THEN u_mpc_k0_u4 := u_curr[4] + du_max[4]; ELSIF (u_mpc_k0_u4 - u_curr[4]) < (-du_max[4]) THEN u_mpc_k0_u4 := u_curr[4] - du_max[4]; END_IF;
    g_mpc_k0_u5 := (2.0 * R_mpc[5] * u_mpc_k0_u5) + (2.0 * S_mpc[5] * (u_mpc_k0_u5 - u_curr[5])) - 2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5) + (B_mat[1, 5] * lam_k1_x1) + (B_mat[2, 5] * lam_k1_x2) + (B_mat[3, 5] * lam_k1_x3) + (B_mat[4, 5] * lam_k1_x4) + (B_mat[5, 5] * lam_k1_x5) + (B_mat[6, 5] * lam_k1_x6) + (B_mat[7, 5] * lam_k1_x7) + (B_mat[8, 5] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u5 * g_mpc_k0_u5);
    u_mpc_k0_u5 := u_mpc_k0_u5 - (rMPC_PGD_Alpha * g_mpc_k0_u5);
    IF u_mpc_k0_u5 < u_min[5] THEN u_mpc_k0_u5 := u_min[5]; ELSIF u_mpc_k0_u5 > u_max[5] THEN u_mpc_k0_u5 := u_max[5]; END_IF;
    IF (u_mpc_k0_u5 - u_curr[5]) > du_max[5] THEN u_mpc_k0_u5 := u_curr[5] + du_max[5]; ELSIF (u_mpc_k0_u5 - u_curr[5]) < (-du_max[5]) THEN u_mpc_k0_u5 := u_curr[5] - du_max[5]; END_IF;
    g_mpc_k0_u6 := (2.0 * R_mpc[6] * u_mpc_k0_u6) + (2.0 * S_mpc[6] * (u_mpc_k0_u6 - u_curr[6])) - 2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6) + (B_mat[1, 6] * lam_k1_x1) + (B_mat[2, 6] * lam_k1_x2) + (B_mat[3, 6] * lam_k1_x3) + (B_mat[4, 6] * lam_k1_x4) + (B_mat[5, 6] * lam_k1_x5) + (B_mat[6, 6] * lam_k1_x6) + (B_mat[7, 6] * lam_k1_x7) + (B_mat[8, 6] * lam_k1_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k0_u6 * g_mpc_k0_u6);
    u_mpc_k0_u6 := u_mpc_k0_u6 - (rMPC_PGD_Alpha * g_mpc_k0_u6);
    IF u_mpc_k0_u6 < u_min[6] THEN u_mpc_k0_u6 := u_min[6]; ELSIF u_mpc_k0_u6 > u_max[6] THEN u_mpc_k0_u6 := u_max[6]; END_IF;
    IF (u_mpc_k0_u6 - u_curr[6]) > du_max[6] THEN u_mpc_k0_u6 := u_curr[6] + du_max[6]; ELSIF (u_mpc_k0_u6 - u_curr[6]) < (-du_max[6]) THEN u_mpc_k0_u6 := u_curr[6] - du_max[6]; END_IF;
    g_mpc_k1_u1 := (2.0 * R_mpc[1] * u_mpc_k1_u1) + (2.0 * S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1)) - 2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1) + (B_mat[1, 1] * lam_k2_x1) + (B_mat[2, 1] * lam_k2_x2) + (B_mat[3, 1] * lam_k2_x3) + (B_mat[4, 1] * lam_k2_x4) + (B_mat[5, 1] * lam_k2_x5) + (B_mat[6, 1] * lam_k2_x6) + (B_mat[7, 1] * lam_k2_x7) + (B_mat[8, 1] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u1 * g_mpc_k1_u1);
    u_mpc_k1_u1 := u_mpc_k1_u1 - (rMPC_PGD_Alpha * g_mpc_k1_u1);
    IF u_mpc_k1_u1 < u_min[1] THEN u_mpc_k1_u1 := u_min[1]; ELSIF u_mpc_k1_u1 > u_max[1] THEN u_mpc_k1_u1 := u_max[1]; END_IF;
    IF (u_mpc_k1_u1 - u_mpc_k0_u1) > du_max[1] THEN u_mpc_k1_u1 := u_mpc_k0_u1 + du_max[1]; ELSIF (u_mpc_k1_u1 - u_mpc_k0_u1) < (-du_max[1]) THEN u_mpc_k1_u1 := u_mpc_k0_u1 - du_max[1]; END_IF;
    g_mpc_k1_u2 := (2.0 * R_mpc[2] * u_mpc_k1_u2) + (2.0 * S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2)) - 2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2) + (B_mat[1, 2] * lam_k2_x1) + (B_mat[2, 2] * lam_k2_x2) + (B_mat[3, 2] * lam_k2_x3) + (B_mat[4, 2] * lam_k2_x4) + (B_mat[5, 2] * lam_k2_x5) + (B_mat[6, 2] * lam_k2_x6) + (B_mat[7, 2] * lam_k2_x7) + (B_mat[8, 2] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u2 * g_mpc_k1_u2);
    u_mpc_k1_u2 := u_mpc_k1_u2 - (rMPC_PGD_Alpha * g_mpc_k1_u2);
    IF u_mpc_k1_u2 < u_min[2] THEN u_mpc_k1_u2 := u_min[2]; ELSIF u_mpc_k1_u2 > u_max[2] THEN u_mpc_k1_u2 := u_max[2]; END_IF;
    IF (u_mpc_k1_u2 - u_mpc_k0_u2) > du_max[2] THEN u_mpc_k1_u2 := u_mpc_k0_u2 + du_max[2]; ELSIF (u_mpc_k1_u2 - u_mpc_k0_u2) < (-du_max[2]) THEN u_mpc_k1_u2 := u_mpc_k0_u2 - du_max[2]; END_IF;
    g_mpc_k1_u3 := (2.0 * R_mpc[3] * u_mpc_k1_u3) + (2.0 * S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3)) - 2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3) + (B_mat[1, 3] * lam_k2_x1) + (B_mat[2, 3] * lam_k2_x2) + (B_mat[3, 3] * lam_k2_x3) + (B_mat[4, 3] * lam_k2_x4) + (B_mat[5, 3] * lam_k2_x5) + (B_mat[6, 3] * lam_k2_x6) + (B_mat[7, 3] * lam_k2_x7) + (B_mat[8, 3] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u3 * g_mpc_k1_u3);
    u_mpc_k1_u3 := u_mpc_k1_u3 - (rMPC_PGD_Alpha * g_mpc_k1_u3);
    IF u_mpc_k1_u3 < u_min[3] THEN u_mpc_k1_u3 := u_min[3]; ELSIF u_mpc_k1_u3 > u_max[3] THEN u_mpc_k1_u3 := u_max[3]; END_IF;
    IF (u_mpc_k1_u3 - u_mpc_k0_u3) > du_max[3] THEN u_mpc_k1_u3 := u_mpc_k0_u3 + du_max[3]; ELSIF (u_mpc_k1_u3 - u_mpc_k0_u3) < (-du_max[3]) THEN u_mpc_k1_u3 := u_mpc_k0_u3 - du_max[3]; END_IF;
    g_mpc_k1_u4 := (2.0 * R_mpc[4] * u_mpc_k1_u4) + (2.0 * S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4)) - 2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4) + (B_mat[1, 4] * lam_k2_x1) + (B_mat[2, 4] * lam_k2_x2) + (B_mat[3, 4] * lam_k2_x3) + (B_mat[4, 4] * lam_k2_x4) + (B_mat[5, 4] * lam_k2_x5) + (B_mat[6, 4] * lam_k2_x6) + (B_mat[7, 4] * lam_k2_x7) + (B_mat[8, 4] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u4 * g_mpc_k1_u4);
    u_mpc_k1_u4 := u_mpc_k1_u4 - (rMPC_PGD_Alpha * g_mpc_k1_u4);
    IF u_mpc_k1_u4 < u_min[4] THEN u_mpc_k1_u4 := u_min[4]; ELSIF u_mpc_k1_u4 > u_max[4] THEN u_mpc_k1_u4 := u_max[4]; END_IF;
    IF (u_mpc_k1_u4 - u_mpc_k0_u4) > du_max[4] THEN u_mpc_k1_u4 := u_mpc_k0_u4 + du_max[4]; ELSIF (u_mpc_k1_u4 - u_mpc_k0_u4) < (-du_max[4]) THEN u_mpc_k1_u4 := u_mpc_k0_u4 - du_max[4]; END_IF;
    g_mpc_k1_u5 := (2.0 * R_mpc[5] * u_mpc_k1_u5) + (2.0 * S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5)) - 2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5) + (B_mat[1, 5] * lam_k2_x1) + (B_mat[2, 5] * lam_k2_x2) + (B_mat[3, 5] * lam_k2_x3) + (B_mat[4, 5] * lam_k2_x4) + (B_mat[5, 5] * lam_k2_x5) + (B_mat[6, 5] * lam_k2_x6) + (B_mat[7, 5] * lam_k2_x7) + (B_mat[8, 5] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u5 * g_mpc_k1_u5);
    u_mpc_k1_u5 := u_mpc_k1_u5 - (rMPC_PGD_Alpha * g_mpc_k1_u5);
    IF u_mpc_k1_u5 < u_min[5] THEN u_mpc_k1_u5 := u_min[5]; ELSIF u_mpc_k1_u5 > u_max[5] THEN u_mpc_k1_u5 := u_max[5]; END_IF;
    IF (u_mpc_k1_u5 - u_mpc_k0_u5) > du_max[5] THEN u_mpc_k1_u5 := u_mpc_k0_u5 + du_max[5]; ELSIF (u_mpc_k1_u5 - u_mpc_k0_u5) < (-du_max[5]) THEN u_mpc_k1_u5 := u_mpc_k0_u5 - du_max[5]; END_IF;
    g_mpc_k1_u6 := (2.0 * R_mpc[6] * u_mpc_k1_u6) + (2.0 * S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6)) - 2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6) + (B_mat[1, 6] * lam_k2_x1) + (B_mat[2, 6] * lam_k2_x2) + (B_mat[3, 6] * lam_k2_x3) + (B_mat[4, 6] * lam_k2_x4) + (B_mat[5, 6] * lam_k2_x5) + (B_mat[6, 6] * lam_k2_x6) + (B_mat[7, 6] * lam_k2_x7) + (B_mat[8, 6] * lam_k2_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k1_u6 * g_mpc_k1_u6);
    u_mpc_k1_u6 := u_mpc_k1_u6 - (rMPC_PGD_Alpha * g_mpc_k1_u6);
    IF u_mpc_k1_u6 < u_min[6] THEN u_mpc_k1_u6 := u_min[6]; ELSIF u_mpc_k1_u6 > u_max[6] THEN u_mpc_k1_u6 := u_max[6]; END_IF;
    IF (u_mpc_k1_u6 - u_mpc_k0_u6) > du_max[6] THEN u_mpc_k1_u6 := u_mpc_k0_u6 + du_max[6]; ELSIF (u_mpc_k1_u6 - u_mpc_k0_u6) < (-du_max[6]) THEN u_mpc_k1_u6 := u_mpc_k0_u6 - du_max[6]; END_IF;
    g_mpc_k2_u1 := (2.0 * R_mpc[1] * u_mpc_k2_u1) + (2.0 * S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1)) - 2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1) + (B_mat[1, 1] * lam_k3_x1) + (B_mat[2, 1] * lam_k3_x2) + (B_mat[3, 1] * lam_k3_x3) + (B_mat[4, 1] * lam_k3_x4) + (B_mat[5, 1] * lam_k3_x5) + (B_mat[6, 1] * lam_k3_x6) + (B_mat[7, 1] * lam_k3_x7) + (B_mat[8, 1] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u1 * g_mpc_k2_u1);
    u_mpc_k2_u1 := u_mpc_k2_u1 - (rMPC_PGD_Alpha * g_mpc_k2_u1);
    IF u_mpc_k2_u1 < u_min[1] THEN u_mpc_k2_u1 := u_min[1]; ELSIF u_mpc_k2_u1 > u_max[1] THEN u_mpc_k2_u1 := u_max[1]; END_IF;
    IF (u_mpc_k2_u1 - u_mpc_k1_u1) > du_max[1] THEN u_mpc_k2_u1 := u_mpc_k1_u1 + du_max[1]; ELSIF (u_mpc_k2_u1 - u_mpc_k1_u1) < (-du_max[1]) THEN u_mpc_k2_u1 := u_mpc_k1_u1 - du_max[1]; END_IF;
    g_mpc_k2_u2 := (2.0 * R_mpc[2] * u_mpc_k2_u2) + (2.0 * S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2)) - 2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2) + (B_mat[1, 2] * lam_k3_x1) + (B_mat[2, 2] * lam_k3_x2) + (B_mat[3, 2] * lam_k3_x3) + (B_mat[4, 2] * lam_k3_x4) + (B_mat[5, 2] * lam_k3_x5) + (B_mat[6, 2] * lam_k3_x6) + (B_mat[7, 2] * lam_k3_x7) + (B_mat[8, 2] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u2 * g_mpc_k2_u2);
    u_mpc_k2_u2 := u_mpc_k2_u2 - (rMPC_PGD_Alpha * g_mpc_k2_u2);
    IF u_mpc_k2_u2 < u_min[2] THEN u_mpc_k2_u2 := u_min[2]; ELSIF u_mpc_k2_u2 > u_max[2] THEN u_mpc_k2_u2 := u_max[2]; END_IF;
    IF (u_mpc_k2_u2 - u_mpc_k1_u2) > du_max[2] THEN u_mpc_k2_u2 := u_mpc_k1_u2 + du_max[2]; ELSIF (u_mpc_k2_u2 - u_mpc_k1_u2) < (-du_max[2]) THEN u_mpc_k2_u2 := u_mpc_k1_u2 - du_max[2]; END_IF;
    g_mpc_k2_u3 := (2.0 * R_mpc[3] * u_mpc_k2_u3) + (2.0 * S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3)) - 2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3) + (B_mat[1, 3] * lam_k3_x1) + (B_mat[2, 3] * lam_k3_x2) + (B_mat[3, 3] * lam_k3_x3) + (B_mat[4, 3] * lam_k3_x4) + (B_mat[5, 3] * lam_k3_x5) + (B_mat[6, 3] * lam_k3_x6) + (B_mat[7, 3] * lam_k3_x7) + (B_mat[8, 3] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u3 * g_mpc_k2_u3);
    u_mpc_k2_u3 := u_mpc_k2_u3 - (rMPC_PGD_Alpha * g_mpc_k2_u3);
    IF u_mpc_k2_u3 < u_min[3] THEN u_mpc_k2_u3 := u_min[3]; ELSIF u_mpc_k2_u3 > u_max[3] THEN u_mpc_k2_u3 := u_max[3]; END_IF;
    IF (u_mpc_k2_u3 - u_mpc_k1_u3) > du_max[3] THEN u_mpc_k2_u3 := u_mpc_k1_u3 + du_max[3]; ELSIF (u_mpc_k2_u3 - u_mpc_k1_u3) < (-du_max[3]) THEN u_mpc_k2_u3 := u_mpc_k1_u3 - du_max[3]; END_IF;
    g_mpc_k2_u4 := (2.0 * R_mpc[4] * u_mpc_k2_u4) + (2.0 * S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4)) - 2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4) + (B_mat[1, 4] * lam_k3_x1) + (B_mat[2, 4] * lam_k3_x2) + (B_mat[3, 4] * lam_k3_x3) + (B_mat[4, 4] * lam_k3_x4) + (B_mat[5, 4] * lam_k3_x5) + (B_mat[6, 4] * lam_k3_x6) + (B_mat[7, 4] * lam_k3_x7) + (B_mat[8, 4] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u4 * g_mpc_k2_u4);
    u_mpc_k2_u4 := u_mpc_k2_u4 - (rMPC_PGD_Alpha * g_mpc_k2_u4);
    IF u_mpc_k2_u4 < u_min[4] THEN u_mpc_k2_u4 := u_min[4]; ELSIF u_mpc_k2_u4 > u_max[4] THEN u_mpc_k2_u4 := u_max[4]; END_IF;
    IF (u_mpc_k2_u4 - u_mpc_k1_u4) > du_max[4] THEN u_mpc_k2_u4 := u_mpc_k1_u4 + du_max[4]; ELSIF (u_mpc_k2_u4 - u_mpc_k1_u4) < (-du_max[4]) THEN u_mpc_k2_u4 := u_mpc_k1_u4 - du_max[4]; END_IF;
    g_mpc_k2_u5 := (2.0 * R_mpc[5] * u_mpc_k2_u5) + (2.0 * S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5)) - 2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5) + (B_mat[1, 5] * lam_k3_x1) + (B_mat[2, 5] * lam_k3_x2) + (B_mat[3, 5] * lam_k3_x3) + (B_mat[4, 5] * lam_k3_x4) + (B_mat[5, 5] * lam_k3_x5) + (B_mat[6, 5] * lam_k3_x6) + (B_mat[7, 5] * lam_k3_x7) + (B_mat[8, 5] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u5 * g_mpc_k2_u5);
    u_mpc_k2_u5 := u_mpc_k2_u5 - (rMPC_PGD_Alpha * g_mpc_k2_u5);
    IF u_mpc_k2_u5 < u_min[5] THEN u_mpc_k2_u5 := u_min[5]; ELSIF u_mpc_k2_u5 > u_max[5] THEN u_mpc_k2_u5 := u_max[5]; END_IF;
    IF (u_mpc_k2_u5 - u_mpc_k1_u5) > du_max[5] THEN u_mpc_k2_u5 := u_mpc_k1_u5 + du_max[5]; ELSIF (u_mpc_k2_u5 - u_mpc_k1_u5) < (-du_max[5]) THEN u_mpc_k2_u5 := u_mpc_k1_u5 - du_max[5]; END_IF;
    g_mpc_k2_u6 := (2.0 * R_mpc[6] * u_mpc_k2_u6) + (2.0 * S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6)) - 2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6) + (B_mat[1, 6] * lam_k3_x1) + (B_mat[2, 6] * lam_k3_x2) + (B_mat[3, 6] * lam_k3_x3) + (B_mat[4, 6] * lam_k3_x4) + (B_mat[5, 6] * lam_k3_x5) + (B_mat[6, 6] * lam_k3_x6) + (B_mat[7, 6] * lam_k3_x7) + (B_mat[8, 6] * lam_k3_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k2_u6 * g_mpc_k2_u6);
    u_mpc_k2_u6 := u_mpc_k2_u6 - (rMPC_PGD_Alpha * g_mpc_k2_u6);
    IF u_mpc_k2_u6 < u_min[6] THEN u_mpc_k2_u6 := u_min[6]; ELSIF u_mpc_k2_u6 > u_max[6] THEN u_mpc_k2_u6 := u_max[6]; END_IF;
    IF (u_mpc_k2_u6 - u_mpc_k1_u6) > du_max[6] THEN u_mpc_k2_u6 := u_mpc_k1_u6 + du_max[6]; ELSIF (u_mpc_k2_u6 - u_mpc_k1_u6) < (-du_max[6]) THEN u_mpc_k2_u6 := u_mpc_k1_u6 - du_max[6]; END_IF;
    g_mpc_k3_u1 := (2.0 * R_mpc[1] * u_mpc_k3_u1) + (2.0 * S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1)) - 2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1) + (B_mat[1, 1] * lam_k4_x1) + (B_mat[2, 1] * lam_k4_x2) + (B_mat[3, 1] * lam_k4_x3) + (B_mat[4, 1] * lam_k4_x4) + (B_mat[5, 1] * lam_k4_x5) + (B_mat[6, 1] * lam_k4_x6) + (B_mat[7, 1] * lam_k4_x7) + (B_mat[8, 1] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u1 * g_mpc_k3_u1);
    u_mpc_k3_u1 := u_mpc_k3_u1 - (rMPC_PGD_Alpha * g_mpc_k3_u1);
    IF u_mpc_k3_u1 < u_min[1] THEN u_mpc_k3_u1 := u_min[1]; ELSIF u_mpc_k3_u1 > u_max[1] THEN u_mpc_k3_u1 := u_max[1]; END_IF;
    IF (u_mpc_k3_u1 - u_mpc_k2_u1) > du_max[1] THEN u_mpc_k3_u1 := u_mpc_k2_u1 + du_max[1]; ELSIF (u_mpc_k3_u1 - u_mpc_k2_u1) < (-du_max[1]) THEN u_mpc_k3_u1 := u_mpc_k2_u1 - du_max[1]; END_IF;
    g_mpc_k3_u2 := (2.0 * R_mpc[2] * u_mpc_k3_u2) + (2.0 * S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2)) - 2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2) + (B_mat[1, 2] * lam_k4_x1) + (B_mat[2, 2] * lam_k4_x2) + (B_mat[3, 2] * lam_k4_x3) + (B_mat[4, 2] * lam_k4_x4) + (B_mat[5, 2] * lam_k4_x5) + (B_mat[6, 2] * lam_k4_x6) + (B_mat[7, 2] * lam_k4_x7) + (B_mat[8, 2] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u2 * g_mpc_k3_u2);
    u_mpc_k3_u2 := u_mpc_k3_u2 - (rMPC_PGD_Alpha * g_mpc_k3_u2);
    IF u_mpc_k3_u2 < u_min[2] THEN u_mpc_k3_u2 := u_min[2]; ELSIF u_mpc_k3_u2 > u_max[2] THEN u_mpc_k3_u2 := u_max[2]; END_IF;
    IF (u_mpc_k3_u2 - u_mpc_k2_u2) > du_max[2] THEN u_mpc_k3_u2 := u_mpc_k2_u2 + du_max[2]; ELSIF (u_mpc_k3_u2 - u_mpc_k2_u2) < (-du_max[2]) THEN u_mpc_k3_u2 := u_mpc_k2_u2 - du_max[2]; END_IF;
    g_mpc_k3_u3 := (2.0 * R_mpc[3] * u_mpc_k3_u3) + (2.0 * S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3)) - 2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3) + (B_mat[1, 3] * lam_k4_x1) + (B_mat[2, 3] * lam_k4_x2) + (B_mat[3, 3] * lam_k4_x3) + (B_mat[4, 3] * lam_k4_x4) + (B_mat[5, 3] * lam_k4_x5) + (B_mat[6, 3] * lam_k4_x6) + (B_mat[7, 3] * lam_k4_x7) + (B_mat[8, 3] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u3 * g_mpc_k3_u3);
    u_mpc_k3_u3 := u_mpc_k3_u3 - (rMPC_PGD_Alpha * g_mpc_k3_u3);
    IF u_mpc_k3_u3 < u_min[3] THEN u_mpc_k3_u3 := u_min[3]; ELSIF u_mpc_k3_u3 > u_max[3] THEN u_mpc_k3_u3 := u_max[3]; END_IF;
    IF (u_mpc_k3_u3 - u_mpc_k2_u3) > du_max[3] THEN u_mpc_k3_u3 := u_mpc_k2_u3 + du_max[3]; ELSIF (u_mpc_k3_u3 - u_mpc_k2_u3) < (-du_max[3]) THEN u_mpc_k3_u3 := u_mpc_k2_u3 - du_max[3]; END_IF;
    g_mpc_k3_u4 := (2.0 * R_mpc[4] * u_mpc_k3_u4) + (2.0 * S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4)) - 2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4) + (B_mat[1, 4] * lam_k4_x1) + (B_mat[2, 4] * lam_k4_x2) + (B_mat[3, 4] * lam_k4_x3) + (B_mat[4, 4] * lam_k4_x4) + (B_mat[5, 4] * lam_k4_x5) + (B_mat[6, 4] * lam_k4_x6) + (B_mat[7, 4] * lam_k4_x7) + (B_mat[8, 4] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u4 * g_mpc_k3_u4);
    u_mpc_k3_u4 := u_mpc_k3_u4 - (rMPC_PGD_Alpha * g_mpc_k3_u4);
    IF u_mpc_k3_u4 < u_min[4] THEN u_mpc_k3_u4 := u_min[4]; ELSIF u_mpc_k3_u4 > u_max[4] THEN u_mpc_k3_u4 := u_max[4]; END_IF;
    IF (u_mpc_k3_u4 - u_mpc_k2_u4) > du_max[4] THEN u_mpc_k3_u4 := u_mpc_k2_u4 + du_max[4]; ELSIF (u_mpc_k3_u4 - u_mpc_k2_u4) < (-du_max[4]) THEN u_mpc_k3_u4 := u_mpc_k2_u4 - du_max[4]; END_IF;
    g_mpc_k3_u5 := (2.0 * R_mpc[5] * u_mpc_k3_u5) + (2.0 * S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5)) - 2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5) + (B_mat[1, 5] * lam_k4_x1) + (B_mat[2, 5] * lam_k4_x2) + (B_mat[3, 5] * lam_k4_x3) + (B_mat[4, 5] * lam_k4_x4) + (B_mat[5, 5] * lam_k4_x5) + (B_mat[6, 5] * lam_k4_x6) + (B_mat[7, 5] * lam_k4_x7) + (B_mat[8, 5] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u5 * g_mpc_k3_u5);
    u_mpc_k3_u5 := u_mpc_k3_u5 - (rMPC_PGD_Alpha * g_mpc_k3_u5);
    IF u_mpc_k3_u5 < u_min[5] THEN u_mpc_k3_u5 := u_min[5]; ELSIF u_mpc_k3_u5 > u_max[5] THEN u_mpc_k3_u5 := u_max[5]; END_IF;
    IF (u_mpc_k3_u5 - u_mpc_k2_u5) > du_max[5] THEN u_mpc_k3_u5 := u_mpc_k2_u5 + du_max[5]; ELSIF (u_mpc_k3_u5 - u_mpc_k2_u5) < (-du_max[5]) THEN u_mpc_k3_u5 := u_mpc_k2_u5 - du_max[5]; END_IF;
    g_mpc_k3_u6 := (2.0 * R_mpc[6] * u_mpc_k3_u6) + (2.0 * S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6)) - 2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6) + (B_mat[1, 6] * lam_k4_x1) + (B_mat[2, 6] * lam_k4_x2) + (B_mat[3, 6] * lam_k4_x3) + (B_mat[4, 6] * lam_k4_x4) + (B_mat[5, 6] * lam_k4_x5) + (B_mat[6, 6] * lam_k4_x6) + (B_mat[7, 6] * lam_k4_x7) + (B_mat[8, 6] * lam_k4_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k3_u6 * g_mpc_k3_u6);
    u_mpc_k3_u6 := u_mpc_k3_u6 - (rMPC_PGD_Alpha * g_mpc_k3_u6);
    IF u_mpc_k3_u6 < u_min[6] THEN u_mpc_k3_u6 := u_min[6]; ELSIF u_mpc_k3_u6 > u_max[6] THEN u_mpc_k3_u6 := u_max[6]; END_IF;
    IF (u_mpc_k3_u6 - u_mpc_k2_u6) > du_max[6] THEN u_mpc_k3_u6 := u_mpc_k2_u6 + du_max[6]; ELSIF (u_mpc_k3_u6 - u_mpc_k2_u6) < (-du_max[6]) THEN u_mpc_k3_u6 := u_mpc_k2_u6 - du_max[6]; END_IF;
    g_mpc_k4_u1 := (2.0 * R_mpc[1] * u_mpc_k4_u1) + (2.0 * S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1)) - 2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1) + (B_mat[1, 1] * lam_k5_x1) + (B_mat[2, 1] * lam_k5_x2) + (B_mat[3, 1] * lam_k5_x3) + (B_mat[4, 1] * lam_k5_x4) + (B_mat[5, 1] * lam_k5_x5) + (B_mat[6, 1] * lam_k5_x6) + (B_mat[7, 1] * lam_k5_x7) + (B_mat[8, 1] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u1 * g_mpc_k4_u1);
    u_mpc_k4_u1 := u_mpc_k4_u1 - (rMPC_PGD_Alpha * g_mpc_k4_u1);
    IF u_mpc_k4_u1 < u_min[1] THEN u_mpc_k4_u1 := u_min[1]; ELSIF u_mpc_k4_u1 > u_max[1] THEN u_mpc_k4_u1 := u_max[1]; END_IF;
    IF (u_mpc_k4_u1 - u_mpc_k3_u1) > du_max[1] THEN u_mpc_k4_u1 := u_mpc_k3_u1 + du_max[1]; ELSIF (u_mpc_k4_u1 - u_mpc_k3_u1) < (-du_max[1]) THEN u_mpc_k4_u1 := u_mpc_k3_u1 - du_max[1]; END_IF;
    g_mpc_k4_u2 := (2.0 * R_mpc[2] * u_mpc_k4_u2) + (2.0 * S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2)) - 2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2) + (B_mat[1, 2] * lam_k5_x1) + (B_mat[2, 2] * lam_k5_x2) + (B_mat[3, 2] * lam_k5_x3) + (B_mat[4, 2] * lam_k5_x4) + (B_mat[5, 2] * lam_k5_x5) + (B_mat[6, 2] * lam_k5_x6) + (B_mat[7, 2] * lam_k5_x7) + (B_mat[8, 2] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u2 * g_mpc_k4_u2);
    u_mpc_k4_u2 := u_mpc_k4_u2 - (rMPC_PGD_Alpha * g_mpc_k4_u2);
    IF u_mpc_k4_u2 < u_min[2] THEN u_mpc_k4_u2 := u_min[2]; ELSIF u_mpc_k4_u2 > u_max[2] THEN u_mpc_k4_u2 := u_max[2]; END_IF;
    IF (u_mpc_k4_u2 - u_mpc_k3_u2) > du_max[2] THEN u_mpc_k4_u2 := u_mpc_k3_u2 + du_max[2]; ELSIF (u_mpc_k4_u2 - u_mpc_k3_u2) < (-du_max[2]) THEN u_mpc_k4_u2 := u_mpc_k3_u2 - du_max[2]; END_IF;
    g_mpc_k4_u3 := (2.0 * R_mpc[3] * u_mpc_k4_u3) + (2.0 * S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3)) - 2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3) + (B_mat[1, 3] * lam_k5_x1) + (B_mat[2, 3] * lam_k5_x2) + (B_mat[3, 3] * lam_k5_x3) + (B_mat[4, 3] * lam_k5_x4) + (B_mat[5, 3] * lam_k5_x5) + (B_mat[6, 3] * lam_k5_x6) + (B_mat[7, 3] * lam_k5_x7) + (B_mat[8, 3] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u3 * g_mpc_k4_u3);
    u_mpc_k4_u3 := u_mpc_k4_u3 - (rMPC_PGD_Alpha * g_mpc_k4_u3);
    IF u_mpc_k4_u3 < u_min[3] THEN u_mpc_k4_u3 := u_min[3]; ELSIF u_mpc_k4_u3 > u_max[3] THEN u_mpc_k4_u3 := u_max[3]; END_IF;
    IF (u_mpc_k4_u3 - u_mpc_k3_u3) > du_max[3] THEN u_mpc_k4_u3 := u_mpc_k3_u3 + du_max[3]; ELSIF (u_mpc_k4_u3 - u_mpc_k3_u3) < (-du_max[3]) THEN u_mpc_k4_u3 := u_mpc_k3_u3 - du_max[3]; END_IF;
    g_mpc_k4_u4 := (2.0 * R_mpc[4] * u_mpc_k4_u4) + (2.0 * S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4)) - 2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4) + (B_mat[1, 4] * lam_k5_x1) + (B_mat[2, 4] * lam_k5_x2) + (B_mat[3, 4] * lam_k5_x3) + (B_mat[4, 4] * lam_k5_x4) + (B_mat[5, 4] * lam_k5_x5) + (B_mat[6, 4] * lam_k5_x6) + (B_mat[7, 4] * lam_k5_x7) + (B_mat[8, 4] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u4 * g_mpc_k4_u4);
    u_mpc_k4_u4 := u_mpc_k4_u4 - (rMPC_PGD_Alpha * g_mpc_k4_u4);
    IF u_mpc_k4_u4 < u_min[4] THEN u_mpc_k4_u4 := u_min[4]; ELSIF u_mpc_k4_u4 > u_max[4] THEN u_mpc_k4_u4 := u_max[4]; END_IF;
    IF (u_mpc_k4_u4 - u_mpc_k3_u4) > du_max[4] THEN u_mpc_k4_u4 := u_mpc_k3_u4 + du_max[4]; ELSIF (u_mpc_k4_u4 - u_mpc_k3_u4) < (-du_max[4]) THEN u_mpc_k4_u4 := u_mpc_k3_u4 - du_max[4]; END_IF;
    g_mpc_k4_u5 := (2.0 * R_mpc[5] * u_mpc_k4_u5) + (2.0 * S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5)) - 2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5) + (B_mat[1, 5] * lam_k5_x1) + (B_mat[2, 5] * lam_k5_x2) + (B_mat[3, 5] * lam_k5_x3) + (B_mat[4, 5] * lam_k5_x4) + (B_mat[5, 5] * lam_k5_x5) + (B_mat[6, 5] * lam_k5_x6) + (B_mat[7, 5] * lam_k5_x7) + (B_mat[8, 5] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u5 * g_mpc_k4_u5);
    u_mpc_k4_u5 := u_mpc_k4_u5 - (rMPC_PGD_Alpha * g_mpc_k4_u5);
    IF u_mpc_k4_u5 < u_min[5] THEN u_mpc_k4_u5 := u_min[5]; ELSIF u_mpc_k4_u5 > u_max[5] THEN u_mpc_k4_u5 := u_max[5]; END_IF;
    IF (u_mpc_k4_u5 - u_mpc_k3_u5) > du_max[5] THEN u_mpc_k4_u5 := u_mpc_k3_u5 + du_max[5]; ELSIF (u_mpc_k4_u5 - u_mpc_k3_u5) < (-du_max[5]) THEN u_mpc_k4_u5 := u_mpc_k3_u5 - du_max[5]; END_IF;
    g_mpc_k4_u6 := (2.0 * R_mpc[6] * u_mpc_k4_u6) + (2.0 * S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6)) - 2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6) + (B_mat[1, 6] * lam_k5_x1) + (B_mat[2, 6] * lam_k5_x2) + (B_mat[3, 6] * lam_k5_x3) + (B_mat[4, 6] * lam_k5_x4) + (B_mat[5, 6] * lam_k5_x5) + (B_mat[6, 6] * lam_k5_x6) + (B_mat[7, 6] * lam_k5_x7) + (B_mat[8, 6] * lam_k5_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k4_u6 * g_mpc_k4_u6);
    u_mpc_k4_u6 := u_mpc_k4_u6 - (rMPC_PGD_Alpha * g_mpc_k4_u6);
    IF u_mpc_k4_u6 < u_min[6] THEN u_mpc_k4_u6 := u_min[6]; ELSIF u_mpc_k4_u6 > u_max[6] THEN u_mpc_k4_u6 := u_max[6]; END_IF;
    IF (u_mpc_k4_u6 - u_mpc_k3_u6) > du_max[6] THEN u_mpc_k4_u6 := u_mpc_k3_u6 + du_max[6]; ELSIF (u_mpc_k4_u6 - u_mpc_k3_u6) < (-du_max[6]) THEN u_mpc_k4_u6 := u_mpc_k3_u6 - du_max[6]; END_IF;
    g_mpc_k5_u1 := (2.0 * R_mpc[1] * u_mpc_k5_u1) + (2.0 * S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1)) - 2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1) + (B_mat[1, 1] * lam_k6_x1) + (B_mat[2, 1] * lam_k6_x2) + (B_mat[3, 1] * lam_k6_x3) + (B_mat[4, 1] * lam_k6_x4) + (B_mat[5, 1] * lam_k6_x5) + (B_mat[6, 1] * lam_k6_x6) + (B_mat[7, 1] * lam_k6_x7) + (B_mat[8, 1] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u1 * g_mpc_k5_u1);
    u_mpc_k5_u1 := u_mpc_k5_u1 - (rMPC_PGD_Alpha * g_mpc_k5_u1);
    IF u_mpc_k5_u1 < u_min[1] THEN u_mpc_k5_u1 := u_min[1]; ELSIF u_mpc_k5_u1 > u_max[1] THEN u_mpc_k5_u1 := u_max[1]; END_IF;
    IF (u_mpc_k5_u1 - u_mpc_k4_u1) > du_max[1] THEN u_mpc_k5_u1 := u_mpc_k4_u1 + du_max[1]; ELSIF (u_mpc_k5_u1 - u_mpc_k4_u1) < (-du_max[1]) THEN u_mpc_k5_u1 := u_mpc_k4_u1 - du_max[1]; END_IF;
    g_mpc_k5_u2 := (2.0 * R_mpc[2] * u_mpc_k5_u2) + (2.0 * S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2)) - 2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2) + (B_mat[1, 2] * lam_k6_x1) + (B_mat[2, 2] * lam_k6_x2) + (B_mat[3, 2] * lam_k6_x3) + (B_mat[4, 2] * lam_k6_x4) + (B_mat[5, 2] * lam_k6_x5) + (B_mat[6, 2] * lam_k6_x6) + (B_mat[7, 2] * lam_k6_x7) + (B_mat[8, 2] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u2 * g_mpc_k5_u2);
    u_mpc_k5_u2 := u_mpc_k5_u2 - (rMPC_PGD_Alpha * g_mpc_k5_u2);
    IF u_mpc_k5_u2 < u_min[2] THEN u_mpc_k5_u2 := u_min[2]; ELSIF u_mpc_k5_u2 > u_max[2] THEN u_mpc_k5_u2 := u_max[2]; END_IF;
    IF (u_mpc_k5_u2 - u_mpc_k4_u2) > du_max[2] THEN u_mpc_k5_u2 := u_mpc_k4_u2 + du_max[2]; ELSIF (u_mpc_k5_u2 - u_mpc_k4_u2) < (-du_max[2]) THEN u_mpc_k5_u2 := u_mpc_k4_u2 - du_max[2]; END_IF;
    g_mpc_k5_u3 := (2.0 * R_mpc[3] * u_mpc_k5_u3) + (2.0 * S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3)) - 2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3) + (B_mat[1, 3] * lam_k6_x1) + (B_mat[2, 3] * lam_k6_x2) + (B_mat[3, 3] * lam_k6_x3) + (B_mat[4, 3] * lam_k6_x4) + (B_mat[5, 3] * lam_k6_x5) + (B_mat[6, 3] * lam_k6_x6) + (B_mat[7, 3] * lam_k6_x7) + (B_mat[8, 3] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u3 * g_mpc_k5_u3);
    u_mpc_k5_u3 := u_mpc_k5_u3 - (rMPC_PGD_Alpha * g_mpc_k5_u3);
    IF u_mpc_k5_u3 < u_min[3] THEN u_mpc_k5_u3 := u_min[3]; ELSIF u_mpc_k5_u3 > u_max[3] THEN u_mpc_k5_u3 := u_max[3]; END_IF;
    IF (u_mpc_k5_u3 - u_mpc_k4_u3) > du_max[3] THEN u_mpc_k5_u3 := u_mpc_k4_u3 + du_max[3]; ELSIF (u_mpc_k5_u3 - u_mpc_k4_u3) < (-du_max[3]) THEN u_mpc_k5_u3 := u_mpc_k4_u3 - du_max[3]; END_IF;
    g_mpc_k5_u4 := (2.0 * R_mpc[4] * u_mpc_k5_u4) + (2.0 * S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4)) - 2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4) + (B_mat[1, 4] * lam_k6_x1) + (B_mat[2, 4] * lam_k6_x2) + (B_mat[3, 4] * lam_k6_x3) + (B_mat[4, 4] * lam_k6_x4) + (B_mat[5, 4] * lam_k6_x5) + (B_mat[6, 4] * lam_k6_x6) + (B_mat[7, 4] * lam_k6_x7) + (B_mat[8, 4] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u4 * g_mpc_k5_u4);
    u_mpc_k5_u4 := u_mpc_k5_u4 - (rMPC_PGD_Alpha * g_mpc_k5_u4);
    IF u_mpc_k5_u4 < u_min[4] THEN u_mpc_k5_u4 := u_min[4]; ELSIF u_mpc_k5_u4 > u_max[4] THEN u_mpc_k5_u4 := u_max[4]; END_IF;
    IF (u_mpc_k5_u4 - u_mpc_k4_u4) > du_max[4] THEN u_mpc_k5_u4 := u_mpc_k4_u4 + du_max[4]; ELSIF (u_mpc_k5_u4 - u_mpc_k4_u4) < (-du_max[4]) THEN u_mpc_k5_u4 := u_mpc_k4_u4 - du_max[4]; END_IF;
    g_mpc_k5_u5 := (2.0 * R_mpc[5] * u_mpc_k5_u5) + (2.0 * S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5)) - 2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5) + (B_mat[1, 5] * lam_k6_x1) + (B_mat[2, 5] * lam_k6_x2) + (B_mat[3, 5] * lam_k6_x3) + (B_mat[4, 5] * lam_k6_x4) + (B_mat[5, 5] * lam_k6_x5) + (B_mat[6, 5] * lam_k6_x6) + (B_mat[7, 5] * lam_k6_x7) + (B_mat[8, 5] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u5 * g_mpc_k5_u5);
    u_mpc_k5_u5 := u_mpc_k5_u5 - (rMPC_PGD_Alpha * g_mpc_k5_u5);
    IF u_mpc_k5_u5 < u_min[5] THEN u_mpc_k5_u5 := u_min[5]; ELSIF u_mpc_k5_u5 > u_max[5] THEN u_mpc_k5_u5 := u_max[5]; END_IF;
    IF (u_mpc_k5_u5 - u_mpc_k4_u5) > du_max[5] THEN u_mpc_k5_u5 := u_mpc_k4_u5 + du_max[5]; ELSIF (u_mpc_k5_u5 - u_mpc_k4_u5) < (-du_max[5]) THEN u_mpc_k5_u5 := u_mpc_k4_u5 - du_max[5]; END_IF;
    g_mpc_k5_u6 := (2.0 * R_mpc[6] * u_mpc_k5_u6) + (2.0 * S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6)) - 2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6) + (B_mat[1, 6] * lam_k6_x1) + (B_mat[2, 6] * lam_k6_x2) + (B_mat[3, 6] * lam_k6_x3) + (B_mat[4, 6] * lam_k6_x4) + (B_mat[5, 6] * lam_k6_x5) + (B_mat[6, 6] * lam_k6_x6) + (B_mat[7, 6] * lam_k6_x7) + (B_mat[8, 6] * lam_k6_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k5_u6 * g_mpc_k5_u6);
    u_mpc_k5_u6 := u_mpc_k5_u6 - (rMPC_PGD_Alpha * g_mpc_k5_u6);
    IF u_mpc_k5_u6 < u_min[6] THEN u_mpc_k5_u6 := u_min[6]; ELSIF u_mpc_k5_u6 > u_max[6] THEN u_mpc_k5_u6 := u_max[6]; END_IF;
    IF (u_mpc_k5_u6 - u_mpc_k4_u6) > du_max[6] THEN u_mpc_k5_u6 := u_mpc_k4_u6 + du_max[6]; ELSIF (u_mpc_k5_u6 - u_mpc_k4_u6) < (-du_max[6]) THEN u_mpc_k5_u6 := u_mpc_k4_u6 - du_max[6]; END_IF;
    g_mpc_k6_u1 := (2.0 * R_mpc[1] * u_mpc_k6_u1) + (2.0 * S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1)) - 2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1) + (B_mat[1, 1] * lam_k7_x1) + (B_mat[2, 1] * lam_k7_x2) + (B_mat[3, 1] * lam_k7_x3) + (B_mat[4, 1] * lam_k7_x4) + (B_mat[5, 1] * lam_k7_x5) + (B_mat[6, 1] * lam_k7_x6) + (B_mat[7, 1] * lam_k7_x7) + (B_mat[8, 1] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u1 * g_mpc_k6_u1);
    u_mpc_k6_u1 := u_mpc_k6_u1 - (rMPC_PGD_Alpha * g_mpc_k6_u1);
    IF u_mpc_k6_u1 < u_min[1] THEN u_mpc_k6_u1 := u_min[1]; ELSIF u_mpc_k6_u1 > u_max[1] THEN u_mpc_k6_u1 := u_max[1]; END_IF;
    IF (u_mpc_k6_u1 - u_mpc_k5_u1) > du_max[1] THEN u_mpc_k6_u1 := u_mpc_k5_u1 + du_max[1]; ELSIF (u_mpc_k6_u1 - u_mpc_k5_u1) < (-du_max[1]) THEN u_mpc_k6_u1 := u_mpc_k5_u1 - du_max[1]; END_IF;
    g_mpc_k6_u2 := (2.0 * R_mpc[2] * u_mpc_k6_u2) + (2.0 * S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2)) - 2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2) + (B_mat[1, 2] * lam_k7_x1) + (B_mat[2, 2] * lam_k7_x2) + (B_mat[3, 2] * lam_k7_x3) + (B_mat[4, 2] * lam_k7_x4) + (B_mat[5, 2] * lam_k7_x5) + (B_mat[6, 2] * lam_k7_x6) + (B_mat[7, 2] * lam_k7_x7) + (B_mat[8, 2] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u2 * g_mpc_k6_u2);
    u_mpc_k6_u2 := u_mpc_k6_u2 - (rMPC_PGD_Alpha * g_mpc_k6_u2);
    IF u_mpc_k6_u2 < u_min[2] THEN u_mpc_k6_u2 := u_min[2]; ELSIF u_mpc_k6_u2 > u_max[2] THEN u_mpc_k6_u2 := u_max[2]; END_IF;
    IF (u_mpc_k6_u2 - u_mpc_k5_u2) > du_max[2] THEN u_mpc_k6_u2 := u_mpc_k5_u2 + du_max[2]; ELSIF (u_mpc_k6_u2 - u_mpc_k5_u2) < (-du_max[2]) THEN u_mpc_k6_u2 := u_mpc_k5_u2 - du_max[2]; END_IF;
    g_mpc_k6_u3 := (2.0 * R_mpc[3] * u_mpc_k6_u3) + (2.0 * S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3)) - 2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3) + (B_mat[1, 3] * lam_k7_x1) + (B_mat[2, 3] * lam_k7_x2) + (B_mat[3, 3] * lam_k7_x3) + (B_mat[4, 3] * lam_k7_x4) + (B_mat[5, 3] * lam_k7_x5) + (B_mat[6, 3] * lam_k7_x6) + (B_mat[7, 3] * lam_k7_x7) + (B_mat[8, 3] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u3 * g_mpc_k6_u3);
    u_mpc_k6_u3 := u_mpc_k6_u3 - (rMPC_PGD_Alpha * g_mpc_k6_u3);
    IF u_mpc_k6_u3 < u_min[3] THEN u_mpc_k6_u3 := u_min[3]; ELSIF u_mpc_k6_u3 > u_max[3] THEN u_mpc_k6_u3 := u_max[3]; END_IF;
    IF (u_mpc_k6_u3 - u_mpc_k5_u3) > du_max[3] THEN u_mpc_k6_u3 := u_mpc_k5_u3 + du_max[3]; ELSIF (u_mpc_k6_u3 - u_mpc_k5_u3) < (-du_max[3]) THEN u_mpc_k6_u3 := u_mpc_k5_u3 - du_max[3]; END_IF;
    g_mpc_k6_u4 := (2.0 * R_mpc[4] * u_mpc_k6_u4) + (2.0 * S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4)) - 2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4) + (B_mat[1, 4] * lam_k7_x1) + (B_mat[2, 4] * lam_k7_x2) + (B_mat[3, 4] * lam_k7_x3) + (B_mat[4, 4] * lam_k7_x4) + (B_mat[5, 4] * lam_k7_x5) + (B_mat[6, 4] * lam_k7_x6) + (B_mat[7, 4] * lam_k7_x7) + (B_mat[8, 4] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u4 * g_mpc_k6_u4);
    u_mpc_k6_u4 := u_mpc_k6_u4 - (rMPC_PGD_Alpha * g_mpc_k6_u4);
    IF u_mpc_k6_u4 < u_min[4] THEN u_mpc_k6_u4 := u_min[4]; ELSIF u_mpc_k6_u4 > u_max[4] THEN u_mpc_k6_u4 := u_max[4]; END_IF;
    IF (u_mpc_k6_u4 - u_mpc_k5_u4) > du_max[4] THEN u_mpc_k6_u4 := u_mpc_k5_u4 + du_max[4]; ELSIF (u_mpc_k6_u4 - u_mpc_k5_u4) < (-du_max[4]) THEN u_mpc_k6_u4 := u_mpc_k5_u4 - du_max[4]; END_IF;
    g_mpc_k6_u5 := (2.0 * R_mpc[5] * u_mpc_k6_u5) + (2.0 * S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5)) - 2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5) + (B_mat[1, 5] * lam_k7_x1) + (B_mat[2, 5] * lam_k7_x2) + (B_mat[3, 5] * lam_k7_x3) + (B_mat[4, 5] * lam_k7_x4) + (B_mat[5, 5] * lam_k7_x5) + (B_mat[6, 5] * lam_k7_x6) + (B_mat[7, 5] * lam_k7_x7) + (B_mat[8, 5] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u5 * g_mpc_k6_u5);
    u_mpc_k6_u5 := u_mpc_k6_u5 - (rMPC_PGD_Alpha * g_mpc_k6_u5);
    IF u_mpc_k6_u5 < u_min[5] THEN u_mpc_k6_u5 := u_min[5]; ELSIF u_mpc_k6_u5 > u_max[5] THEN u_mpc_k6_u5 := u_max[5]; END_IF;
    IF (u_mpc_k6_u5 - u_mpc_k5_u5) > du_max[5] THEN u_mpc_k6_u5 := u_mpc_k5_u5 + du_max[5]; ELSIF (u_mpc_k6_u5 - u_mpc_k5_u5) < (-du_max[5]) THEN u_mpc_k6_u5 := u_mpc_k5_u5 - du_max[5]; END_IF;
    g_mpc_k6_u6 := (2.0 * R_mpc[6] * u_mpc_k6_u6) + (2.0 * S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6)) - 2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6) + (B_mat[1, 6] * lam_k7_x1) + (B_mat[2, 6] * lam_k7_x2) + (B_mat[3, 6] * lam_k7_x3) + (B_mat[4, 6] * lam_k7_x4) + (B_mat[5, 6] * lam_k7_x5) + (B_mat[6, 6] * lam_k7_x6) + (B_mat[7, 6] * lam_k7_x7) + (B_mat[8, 6] * lam_k7_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k6_u6 * g_mpc_k6_u6);
    u_mpc_k6_u6 := u_mpc_k6_u6 - (rMPC_PGD_Alpha * g_mpc_k6_u6);
    IF u_mpc_k6_u6 < u_min[6] THEN u_mpc_k6_u6 := u_min[6]; ELSIF u_mpc_k6_u6 > u_max[6] THEN u_mpc_k6_u6 := u_max[6]; END_IF;
    IF (u_mpc_k6_u6 - u_mpc_k5_u6) > du_max[6] THEN u_mpc_k6_u6 := u_mpc_k5_u6 + du_max[6]; ELSIF (u_mpc_k6_u6 - u_mpc_k5_u6) < (-du_max[6]) THEN u_mpc_k6_u6 := u_mpc_k5_u6 - du_max[6]; END_IF;
    g_mpc_k7_u1 := (2.0 * R_mpc[1] * u_mpc_k7_u1) + (2.0 * S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1)) + (B_mat[1, 1] * lam_k8_x1) + (B_mat[2, 1] * lam_k8_x2) + (B_mat[3, 1] * lam_k8_x3) + (B_mat[4, 1] * lam_k8_x4) + (B_mat[5, 1] * lam_k8_x5) + (B_mat[6, 1] * lam_k8_x6) + (B_mat[7, 1] * lam_k8_x7) + (B_mat[8, 1] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u1 * g_mpc_k7_u1);
    u_mpc_k7_u1 := u_mpc_k7_u1 - (rMPC_PGD_Alpha * g_mpc_k7_u1);
    IF u_mpc_k7_u1 < u_min[1] THEN u_mpc_k7_u1 := u_min[1]; ELSIF u_mpc_k7_u1 > u_max[1] THEN u_mpc_k7_u1 := u_max[1]; END_IF;
    IF (u_mpc_k7_u1 - u_mpc_k6_u1) > du_max[1] THEN u_mpc_k7_u1 := u_mpc_k6_u1 + du_max[1]; ELSIF (u_mpc_k7_u1 - u_mpc_k6_u1) < (-du_max[1]) THEN u_mpc_k7_u1 := u_mpc_k6_u1 - du_max[1]; END_IF;
    g_mpc_k7_u2 := (2.0 * R_mpc[2] * u_mpc_k7_u2) + (2.0 * S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2)) + (B_mat[1, 2] * lam_k8_x1) + (B_mat[2, 2] * lam_k8_x2) + (B_mat[3, 2] * lam_k8_x3) + (B_mat[4, 2] * lam_k8_x4) + (B_mat[5, 2] * lam_k8_x5) + (B_mat[6, 2] * lam_k8_x6) + (B_mat[7, 2] * lam_k8_x7) + (B_mat[8, 2] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u2 * g_mpc_k7_u2);
    u_mpc_k7_u2 := u_mpc_k7_u2 - (rMPC_PGD_Alpha * g_mpc_k7_u2);
    IF u_mpc_k7_u2 < u_min[2] THEN u_mpc_k7_u2 := u_min[2]; ELSIF u_mpc_k7_u2 > u_max[2] THEN u_mpc_k7_u2 := u_max[2]; END_IF;
    IF (u_mpc_k7_u2 - u_mpc_k6_u2) > du_max[2] THEN u_mpc_k7_u2 := u_mpc_k6_u2 + du_max[2]; ELSIF (u_mpc_k7_u2 - u_mpc_k6_u2) < (-du_max[2]) THEN u_mpc_k7_u2 := u_mpc_k6_u2 - du_max[2]; END_IF;
    g_mpc_k7_u3 := (2.0 * R_mpc[3] * u_mpc_k7_u3) + (2.0 * S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3)) + (B_mat[1, 3] * lam_k8_x1) + (B_mat[2, 3] * lam_k8_x2) + (B_mat[3, 3] * lam_k8_x3) + (B_mat[4, 3] * lam_k8_x4) + (B_mat[5, 3] * lam_k8_x5) + (B_mat[6, 3] * lam_k8_x6) + (B_mat[7, 3] * lam_k8_x7) + (B_mat[8, 3] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u3 * g_mpc_k7_u3);
    u_mpc_k7_u3 := u_mpc_k7_u3 - (rMPC_PGD_Alpha * g_mpc_k7_u3);
    IF u_mpc_k7_u3 < u_min[3] THEN u_mpc_k7_u3 := u_min[3]; ELSIF u_mpc_k7_u3 > u_max[3] THEN u_mpc_k7_u3 := u_max[3]; END_IF;
    IF (u_mpc_k7_u3 - u_mpc_k6_u3) > du_max[3] THEN u_mpc_k7_u3 := u_mpc_k6_u3 + du_max[3]; ELSIF (u_mpc_k7_u3 - u_mpc_k6_u3) < (-du_max[3]) THEN u_mpc_k7_u3 := u_mpc_k6_u3 - du_max[3]; END_IF;
    g_mpc_k7_u4 := (2.0 * R_mpc[4] * u_mpc_k7_u4) + (2.0 * S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4)) + (B_mat[1, 4] * lam_k8_x1) + (B_mat[2, 4] * lam_k8_x2) + (B_mat[3, 4] * lam_k8_x3) + (B_mat[4, 4] * lam_k8_x4) + (B_mat[5, 4] * lam_k8_x5) + (B_mat[6, 4] * lam_k8_x6) + (B_mat[7, 4] * lam_k8_x7) + (B_mat[8, 4] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u4 * g_mpc_k7_u4);
    u_mpc_k7_u4 := u_mpc_k7_u4 - (rMPC_PGD_Alpha * g_mpc_k7_u4);
    IF u_mpc_k7_u4 < u_min[4] THEN u_mpc_k7_u4 := u_min[4]; ELSIF u_mpc_k7_u4 > u_max[4] THEN u_mpc_k7_u4 := u_max[4]; END_IF;
    IF (u_mpc_k7_u4 - u_mpc_k6_u4) > du_max[4] THEN u_mpc_k7_u4 := u_mpc_k6_u4 + du_max[4]; ELSIF (u_mpc_k7_u4 - u_mpc_k6_u4) < (-du_max[4]) THEN u_mpc_k7_u4 := u_mpc_k6_u4 - du_max[4]; END_IF;
    g_mpc_k7_u5 := (2.0 * R_mpc[5] * u_mpc_k7_u5) + (2.0 * S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5)) + (B_mat[1, 5] * lam_k8_x1) + (B_mat[2, 5] * lam_k8_x2) + (B_mat[3, 5] * lam_k8_x3) + (B_mat[4, 5] * lam_k8_x4) + (B_mat[5, 5] * lam_k8_x5) + (B_mat[6, 5] * lam_k8_x6) + (B_mat[7, 5] * lam_k8_x7) + (B_mat[8, 5] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u5 * g_mpc_k7_u5);
    u_mpc_k7_u5 := u_mpc_k7_u5 - (rMPC_PGD_Alpha * g_mpc_k7_u5);
    IF u_mpc_k7_u5 < u_min[5] THEN u_mpc_k7_u5 := u_min[5]; ELSIF u_mpc_k7_u5 > u_max[5] THEN u_mpc_k7_u5 := u_max[5]; END_IF;
    IF (u_mpc_k7_u5 - u_mpc_k6_u5) > du_max[5] THEN u_mpc_k7_u5 := u_mpc_k6_u5 + du_max[5]; ELSIF (u_mpc_k7_u5 - u_mpc_k6_u5) < (-du_max[5]) THEN u_mpc_k7_u5 := u_mpc_k6_u5 - du_max[5]; END_IF;
    g_mpc_k7_u6 := (2.0 * R_mpc[6] * u_mpc_k7_u6) + (2.0 * S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6)) + (B_mat[1, 6] * lam_k8_x1) + (B_mat[2, 6] * lam_k8_x2) + (B_mat[3, 6] * lam_k8_x3) + (B_mat[4, 6] * lam_k8_x4) + (B_mat[5, 6] * lam_k8_x5) + (B_mat[6, 6] * lam_k8_x6) + (B_mat[7, 6] * lam_k8_x7) + (B_mat[8, 6] * lam_k8_x8);
    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k7_u6 * g_mpc_k7_u6);
    u_mpc_k7_u6 := u_mpc_k7_u6 - (rMPC_PGD_Alpha * g_mpc_k7_u6);
    IF u_mpc_k7_u6 < u_min[6] THEN u_mpc_k7_u6 := u_min[6]; ELSIF u_mpc_k7_u6 > u_max[6] THEN u_mpc_k7_u6 := u_max[6]; END_IF;
    IF (u_mpc_k7_u6 - u_mpc_k6_u6) > du_max[6] THEN u_mpc_k7_u6 := u_mpc_k6_u6 + du_max[6]; ELSIF (u_mpc_k7_u6 - u_mpc_k6_u6) < (-du_max[6]) THEN u_mpc_k7_u6 := u_mpc_k6_u6 - du_max[6]; END_IF;

    (* --- 3.3 Final Unrolled Quadratic Cost Evaluation J --- *)
    rMPC_CostTotal := 0.0;
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k1_x1 - x_ref[1]) * (x_mpc_k1_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k1_x2 - x_ref[2]) * (x_mpc_k1_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k1_x3 - x_ref[3]) * (x_mpc_k1_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k1_x4 - x_ref[4]) * (x_mpc_k1_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k1_x5 - x_ref[5]) * (x_mpc_k1_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k1_x6 - x_ref[6]) * (x_mpc_k1_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k1_x7 - x_ref[7]) * (x_mpc_k1_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k1_x8 - x_ref[8]) * (x_mpc_k1_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k2_x1 - x_ref[1]) * (x_mpc_k2_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k2_x2 - x_ref[2]) * (x_mpc_k2_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k2_x3 - x_ref[3]) * (x_mpc_k2_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k2_x4 - x_ref[4]) * (x_mpc_k2_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k2_x5 - x_ref[5]) * (x_mpc_k2_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k2_x6 - x_ref[6]) * (x_mpc_k2_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k2_x7 - x_ref[7]) * (x_mpc_k2_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k2_x8 - x_ref[8]) * (x_mpc_k2_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k3_x1 - x_ref[1]) * (x_mpc_k3_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k3_x2 - x_ref[2]) * (x_mpc_k3_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k3_x3 - x_ref[3]) * (x_mpc_k3_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k3_x4 - x_ref[4]) * (x_mpc_k3_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k3_x5 - x_ref[5]) * (x_mpc_k3_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k3_x6 - x_ref[6]) * (x_mpc_k3_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k3_x7 - x_ref[7]) * (x_mpc_k3_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k3_x8 - x_ref[8]) * (x_mpc_k3_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k4_x1 - x_ref[1]) * (x_mpc_k4_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k4_x2 - x_ref[2]) * (x_mpc_k4_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k4_x3 - x_ref[3]) * (x_mpc_k4_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k4_x4 - x_ref[4]) * (x_mpc_k4_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k4_x5 - x_ref[5]) * (x_mpc_k4_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k4_x6 - x_ref[6]) * (x_mpc_k4_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k4_x7 - x_ref[7]) * (x_mpc_k4_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k4_x8 - x_ref[8]) * (x_mpc_k4_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k5_x1 - x_ref[1]) * (x_mpc_k5_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k5_x2 - x_ref[2]) * (x_mpc_k5_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k5_x3 - x_ref[3]) * (x_mpc_k5_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k5_x4 - x_ref[4]) * (x_mpc_k5_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k5_x5 - x_ref[5]) * (x_mpc_k5_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k5_x6 - x_ref[6]) * (x_mpc_k5_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k5_x7 - x_ref[7]) * (x_mpc_k5_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k5_x8 - x_ref[8]) * (x_mpc_k5_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k6_x1 - x_ref[1]) * (x_mpc_k6_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k6_x2 - x_ref[2]) * (x_mpc_k6_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k6_x3 - x_ref[3]) * (x_mpc_k6_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k6_x4 - x_ref[4]) * (x_mpc_k6_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k6_x5 - x_ref[5]) * (x_mpc_k6_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k6_x6 - x_ref[6]) * (x_mpc_k6_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k6_x7 - x_ref[7]) * (x_mpc_k6_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k6_x8 - x_ref[8]) * (x_mpc_k6_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[1] * (x_mpc_k7_x1 - x_ref[1]) * (x_mpc_k7_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[2] * (x_mpc_k7_x2 - x_ref[2]) * (x_mpc_k7_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[3] * (x_mpc_k7_x3 - x_ref[3]) * (x_mpc_k7_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[4] * (x_mpc_k7_x4 - x_ref[4]) * (x_mpc_k7_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[5] * (x_mpc_k7_x5 - x_ref[5]) * (x_mpc_k7_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[6] * (x_mpc_k7_x6 - x_ref[6]) * (x_mpc_k7_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[7] * (x_mpc_k7_x7 - x_ref[7]) * (x_mpc_k7_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[8] * (x_mpc_k7_x8 - x_ref[8]) * (x_mpc_k7_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[1] * (x_mpc_k8_x1 - x_ref[1]) * (x_mpc_k8_x1 - x_ref[1]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[2] * (x_mpc_k8_x2 - x_ref[2]) * (x_mpc_k8_x2 - x_ref[2]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[3] * (x_mpc_k8_x3 - x_ref[3]) * (x_mpc_k8_x3 - x_ref[3]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[4] * (x_mpc_k8_x4 - x_ref[4]) * (x_mpc_k8_x4 - x_ref[4]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[5] * (x_mpc_k8_x5 - x_ref[5]) * (x_mpc_k8_x5 - x_ref[5]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[6] * (x_mpc_k8_x6 - x_ref[6]) * (x_mpc_k8_x6 - x_ref[6]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[7] * (x_mpc_k8_x7 - x_ref[7]) * (x_mpc_k8_x7 - x_ref[7]);
    rMPC_CostTotal := rMPC_CostTotal + P_mpc[8] * (x_mpc_k8_x8 - x_ref[8]) * (x_mpc_k8_x8 - x_ref[8]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k0_u1 * u_mpc_k0_u1 + S_mpc[1] * (u_mpc_k0_u1 - u_curr[1]) * (u_mpc_k0_u1 - u_curr[1]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k0_u2 * u_mpc_k0_u2 + S_mpc[2] * (u_mpc_k0_u2 - u_curr[2]) * (u_mpc_k0_u2 - u_curr[2]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k0_u3 * u_mpc_k0_u3 + S_mpc[3] * (u_mpc_k0_u3 - u_curr[3]) * (u_mpc_k0_u3 - u_curr[3]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k0_u4 * u_mpc_k0_u4 + S_mpc[4] * (u_mpc_k0_u4 - u_curr[4]) * (u_mpc_k0_u4 - u_curr[4]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k0_u5 * u_mpc_k0_u5 + S_mpc[5] * (u_mpc_k0_u5 - u_curr[5]) * (u_mpc_k0_u5 - u_curr[5]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k0_u6 * u_mpc_k0_u6 + S_mpc[6] * (u_mpc_k0_u6 - u_curr[6]) * (u_mpc_k0_u6 - u_curr[6]);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k1_u1 * u_mpc_k1_u1 + S_mpc[1] * (u_mpc_k1_u1 - u_mpc_k0_u1) * (u_mpc_k1_u1 - u_mpc_k0_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k1_u2 * u_mpc_k1_u2 + S_mpc[2] * (u_mpc_k1_u2 - u_mpc_k0_u2) * (u_mpc_k1_u2 - u_mpc_k0_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k1_u3 * u_mpc_k1_u3 + S_mpc[3] * (u_mpc_k1_u3 - u_mpc_k0_u3) * (u_mpc_k1_u3 - u_mpc_k0_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k1_u4 * u_mpc_k1_u4 + S_mpc[4] * (u_mpc_k1_u4 - u_mpc_k0_u4) * (u_mpc_k1_u4 - u_mpc_k0_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k1_u5 * u_mpc_k1_u5 + S_mpc[5] * (u_mpc_k1_u5 - u_mpc_k0_u5) * (u_mpc_k1_u5 - u_mpc_k0_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k1_u6 * u_mpc_k1_u6 + S_mpc[6] * (u_mpc_k1_u6 - u_mpc_k0_u6) * (u_mpc_k1_u6 - u_mpc_k0_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k2_u1 * u_mpc_k2_u1 + S_mpc[1] * (u_mpc_k2_u1 - u_mpc_k1_u1) * (u_mpc_k2_u1 - u_mpc_k1_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k2_u2 * u_mpc_k2_u2 + S_mpc[2] * (u_mpc_k2_u2 - u_mpc_k1_u2) * (u_mpc_k2_u2 - u_mpc_k1_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k2_u3 * u_mpc_k2_u3 + S_mpc[3] * (u_mpc_k2_u3 - u_mpc_k1_u3) * (u_mpc_k2_u3 - u_mpc_k1_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k2_u4 * u_mpc_k2_u4 + S_mpc[4] * (u_mpc_k2_u4 - u_mpc_k1_u4) * (u_mpc_k2_u4 - u_mpc_k1_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k2_u5 * u_mpc_k2_u5 + S_mpc[5] * (u_mpc_k2_u5 - u_mpc_k1_u5) * (u_mpc_k2_u5 - u_mpc_k1_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k2_u6 * u_mpc_k2_u6 + S_mpc[6] * (u_mpc_k2_u6 - u_mpc_k1_u6) * (u_mpc_k2_u6 - u_mpc_k1_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k3_u1 * u_mpc_k3_u1 + S_mpc[1] * (u_mpc_k3_u1 - u_mpc_k2_u1) * (u_mpc_k3_u1 - u_mpc_k2_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k3_u2 * u_mpc_k3_u2 + S_mpc[2] * (u_mpc_k3_u2 - u_mpc_k2_u2) * (u_mpc_k3_u2 - u_mpc_k2_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k3_u3 * u_mpc_k3_u3 + S_mpc[3] * (u_mpc_k3_u3 - u_mpc_k2_u3) * (u_mpc_k3_u3 - u_mpc_k2_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k3_u4 * u_mpc_k3_u4 + S_mpc[4] * (u_mpc_k3_u4 - u_mpc_k2_u4) * (u_mpc_k3_u4 - u_mpc_k2_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k3_u5 * u_mpc_k3_u5 + S_mpc[5] * (u_mpc_k3_u5 - u_mpc_k2_u5) * (u_mpc_k3_u5 - u_mpc_k2_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k3_u6 * u_mpc_k3_u6 + S_mpc[6] * (u_mpc_k3_u6 - u_mpc_k2_u6) * (u_mpc_k3_u6 - u_mpc_k2_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k4_u1 * u_mpc_k4_u1 + S_mpc[1] * (u_mpc_k4_u1 - u_mpc_k3_u1) * (u_mpc_k4_u1 - u_mpc_k3_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k4_u2 * u_mpc_k4_u2 + S_mpc[2] * (u_mpc_k4_u2 - u_mpc_k3_u2) * (u_mpc_k4_u2 - u_mpc_k3_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k4_u3 * u_mpc_k4_u3 + S_mpc[3] * (u_mpc_k4_u3 - u_mpc_k3_u3) * (u_mpc_k4_u3 - u_mpc_k3_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k4_u4 * u_mpc_k4_u4 + S_mpc[4] * (u_mpc_k4_u4 - u_mpc_k3_u4) * (u_mpc_k4_u4 - u_mpc_k3_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k4_u5 * u_mpc_k4_u5 + S_mpc[5] * (u_mpc_k4_u5 - u_mpc_k3_u5) * (u_mpc_k4_u5 - u_mpc_k3_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k4_u6 * u_mpc_k4_u6 + S_mpc[6] * (u_mpc_k4_u6 - u_mpc_k3_u6) * (u_mpc_k4_u6 - u_mpc_k3_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k5_u1 * u_mpc_k5_u1 + S_mpc[1] * (u_mpc_k5_u1 - u_mpc_k4_u1) * (u_mpc_k5_u1 - u_mpc_k4_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k5_u2 * u_mpc_k5_u2 + S_mpc[2] * (u_mpc_k5_u2 - u_mpc_k4_u2) * (u_mpc_k5_u2 - u_mpc_k4_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k5_u3 * u_mpc_k5_u3 + S_mpc[3] * (u_mpc_k5_u3 - u_mpc_k4_u3) * (u_mpc_k5_u3 - u_mpc_k4_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k5_u4 * u_mpc_k5_u4 + S_mpc[4] * (u_mpc_k5_u4 - u_mpc_k4_u4) * (u_mpc_k5_u4 - u_mpc_k4_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k5_u5 * u_mpc_k5_u5 + S_mpc[5] * (u_mpc_k5_u5 - u_mpc_k4_u5) * (u_mpc_k5_u5 - u_mpc_k4_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k5_u6 * u_mpc_k5_u6 + S_mpc[6] * (u_mpc_k5_u6 - u_mpc_k4_u6) * (u_mpc_k5_u6 - u_mpc_k4_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k6_u1 * u_mpc_k6_u1 + S_mpc[1] * (u_mpc_k6_u1 - u_mpc_k5_u1) * (u_mpc_k6_u1 - u_mpc_k5_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k6_u2 * u_mpc_k6_u2 + S_mpc[2] * (u_mpc_k6_u2 - u_mpc_k5_u2) * (u_mpc_k6_u2 - u_mpc_k5_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k6_u3 * u_mpc_k6_u3 + S_mpc[3] * (u_mpc_k6_u3 - u_mpc_k5_u3) * (u_mpc_k6_u3 - u_mpc_k5_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k6_u4 * u_mpc_k6_u4 + S_mpc[4] * (u_mpc_k6_u4 - u_mpc_k5_u4) * (u_mpc_k6_u4 - u_mpc_k5_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k6_u5 * u_mpc_k6_u5 + S_mpc[5] * (u_mpc_k6_u5 - u_mpc_k5_u5) * (u_mpc_k6_u5 - u_mpc_k5_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k6_u6 * u_mpc_k6_u6 + S_mpc[6] * (u_mpc_k6_u6 - u_mpc_k5_u6) * (u_mpc_k6_u6 - u_mpc_k5_u6);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[1] * u_mpc_k7_u1 * u_mpc_k7_u1 + S_mpc[1] * (u_mpc_k7_u1 - u_mpc_k6_u1) * (u_mpc_k7_u1 - u_mpc_k6_u1);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[2] * u_mpc_k7_u2 * u_mpc_k7_u2 + S_mpc[2] * (u_mpc_k7_u2 - u_mpc_k6_u2) * (u_mpc_k7_u2 - u_mpc_k6_u2);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[3] * u_mpc_k7_u3 * u_mpc_k7_u3 + S_mpc[3] * (u_mpc_k7_u3 - u_mpc_k6_u3) * (u_mpc_k7_u3 - u_mpc_k6_u3);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[4] * u_mpc_k7_u4 * u_mpc_k7_u4 + S_mpc[4] * (u_mpc_k7_u4 - u_mpc_k6_u4) * (u_mpc_k7_u4 - u_mpc_k6_u4);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[5] * u_mpc_k7_u5 * u_mpc_k7_u5 + S_mpc[5] * (u_mpc_k7_u5 - u_mpc_k6_u5) * (u_mpc_k7_u5 - u_mpc_k6_u5);
    rMPC_CostTotal := rMPC_CostTotal + R_mpc[6] * u_mpc_k7_u6 * u_mpc_k7_u6 + S_mpc[6] * (u_mpc_k7_u6 - u_mpc_k6_u6) * (u_mpc_k7_u6 - u_mpc_k6_u6);
    rVal_MPC_CostJ := rMPC_CostTotal;
    bMPC_Feasible := (rMPC_CostTotal < 1.0E8) AND (rVal_MainPressVoted_bar <= rSP_MaxRamPressure_bar);
ELSE
    rVal_MPC_CostJ := 0.0;
    rMPC_GradNorm := 0.0;
    bMPC_Feasible := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STATE PACKML FSM & 10-STAGE ISOTHERMAL EXTRUSION EXECUTE CYCLE  *)
(* ============================================================================ *)

(* --- 4.1 Global PackML Safety & Abort Pre-Emption --- *)
iPackML_PrevState := iPackML_State;
IF (NOT bSIF_GlobalSafePermissive) OR bCmd_Abort THEN
    IF (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
        iPackML_State := 8; (* Transition immediately to ABORTING *)
        rPackML_DwellTimer_ms := 0.0;
    END_IF;
ELSIF bCmd_Stop AND (iPackML_State <> 2) AND (iPackML_State <> 7) AND (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
    iPackML_State := 7; (* Controlled STOPPING *)
    rPackML_DwellTimer_ms := 0.0;
END_IF;

(* --- 4.2 17-State ISA-TR88.00.02 PackML State Machine --- *)
CASE iPackML_State OF
    0: (* UNDEFINED *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 0.0;
        rOut_PreFillDecomp_pct := 100.0;
        bOut_PreFillMainOpen := FALSE;
        bOut_ContainerSealCmd := FALSE;
        bOut_ButtShearCmd := FALSE;
        rOut_N2DieCoolingValve_pct := 0.0;
        iExec_SubState := 0;
        iPackML_State := 2;

    1: (* CLEARING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 0.0;
        rOut_PreFillDecomp_pct := 100.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF bSIF_GlobalSafePermissive AND bSIF_DecompProvenSafe AND (rPackML_DwellTimer_ms >= 500.0) THEN
            iPackML_State := 2; (* STOPPED *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    2: (* STOPPED *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 10.0; (* Low-flow circulation [%] *)
        rOut_PropReliefSet_bar := 120.0;
        rOut_PreFillDecomp_pct := 100.0;
        bOut_PreFillMainOpen := FALSE;
        bOut_ContainerSealCmd := FALSE;
        bOut_ButtShearCmd := FALSE;
        rOut_N2DieCoolingValve_pct := 0.0;
        rOut_PullerSpeedRef_m_min := 0.0;
        iExec_SubState := 0;
        IF bCmd_Reset AND bSIF_GlobalSafePermissive AND (NOT bSts_AnyCriticalAlarm) THEN
            iPackML_State := 15; (* RESETTING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    15: (* RESETTING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 25.0;
        rOut_PropReliefSet_bar := 200.0;
        rOut_PreFillDecomp_pct := 50.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF (rPackML_DwellTimer_ms >= 600.0) AND bSIF_GlobalSafePermissive THEN
            iPackML_State := 4; (* IDLE *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    4: (* IDLE *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 30.0;
        rOut_PropReliefSet_bar := 250.0;
        rOut_PreFillDecomp_pct := 0.0;
        bOut_ContainerSealCmd := FALSE;
        rOut_N2DieCoolingValve_pct := 0.0;
        rOut_PullerSpeedRef_m_min := 0.0;
        bCycle_DataCaptured := FALSE;
        IF bCmd_Start AND bSIF_GlobalSafePermissive AND (NOT bSts_AnyCriticalAlarm) THEN
            iPackML_State := 3; (* STARTING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    3: (* STARTING *)
        rOut_MainPumpSwash_pct := 65.0;
        rOut_PropReliefSet_bar := rSP_MaxRamPressure_bar;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF (rPackML_DwellTimer_ms >= 400.0) AND (rContZ4Temp_ChA_degC > 380.0 OR bMode_DryCycleTest) THEN
            iPackML_State := 6; (* EXECUTE *)
            iExec_SubState := 10;
            rExec_PhaseTimer_ms := 0.0;
            rCycle_TotalTime_s := 0.0;
            rCycle_DeadCycleTime_s := 0.0;
            rCycle_PeakBreakPress_bar := 0.0;
            rCycle_ExitTempAccum := 0.0;
            rCycle_RamSpeedAccum := 0.0;
            iCycle_SampleCount := 0;
            rObs_CumulWork_kJ := 0.0;
        END_IF;

    6: (* EXECUTE: 10-STAGE DIRECT EXTRUSION CYCLE *)
        rCycle_TotalTime_s := rCycle_TotalTime_s + rTs_sec;
        rExec_PhaseTimer_ms := rExec_PhaseTimer_ms + rParam_SampleTime_ms;
        IF bCmd_Hold THEN
            iPackML_State := 10; (* HOLDING *)
            rPackML_DwellTimer_ms := 0.0;
        ELSIF bCmd_Suspend OR (NOT bCmd_PullerReady) THEN
            iPackML_State := 13; (* SUSPENDING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

        CASE iExec_SubState OF
            10: (* Phase 10: Billet Loader Index & Dummy Block Alignment *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                rOut_MainRamValve_pct := 0.0;
                rOut_MainPumpSwash_pct := 45.0;
                bOut_ContainerSealCmd := FALSE;
                bOut_PreFillMainOpen := TRUE;
                rOut_N2DieCoolingValve_pct := 0.0;
                IF (bCmd_BilletLoaded OR bMode_DryCycleTest) AND (rExec_PhaseTimer_ms >= 800.0) THEN
                    iExec_SubState := 20;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            20: (* Phase 20: Container Sealing Cylinder Lock @ 210 bar *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                bOut_ContainerSealCmd := TRUE;
                bOut_PreFillMainOpen := TRUE;
                rOut_MainRamValve_pct := 0.0;
                IF (rContSealPress_bar >= 195.0) OR (bMode_DryCycleTest AND rExec_PhaseTimer_ms >= 500.0) THEN
                    iExec_SubState := 30;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            30: (* Phase 30: High-Speed Side-Cylinder Fast Approach (Pre-Fill Open) *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                bOut_ContainerSealCmd := TRUE;
                bOut_PreFillMainOpen := TRUE;
                rOut_PreFillDecomp_pct := 0.0;
                rOut_MainRamValve_pct := 85.0;
                rOut_MainPumpSwash_pct := 90.0;
                IF (rVal_RamPosVoted_mm >= (rParam_BilletLength_mm * 0.08)) OR (rVal_MainPressVoted_bar >= 45.0) THEN
                    bOut_PreFillMainOpen := FALSE;
                    iExec_SubState := 40;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            40: (* Phase 40: Billet Upset & Controlled Burp Deaeration *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                bOut_PreFillMainOpen := FALSE;
                rOut_MainRamValve_pct := 32.0;
                rOut_MainPumpSwash_pct := 55.0;
                rOut_PropReliefSet_bar := 190.0;
                IF (rVal_MainPressVoted_bar >= 145.0) OR (rExec_PhaseTimer_ms >= 1400.0) THEN
                    iExec_SubState := 50;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            50: (* Phase 50: Breakthrough Peak Pressure Ramp (Up to 315 bar / 35,000 kN) *)
                rOut_PropReliefSet_bar := rSP_MaxRamPressure_bar;
                rOut_MainRamValve_pct := 48.0;
                rOut_MainPumpSwash_pct := 85.0;
                IF rVal_MainPressVoted_bar > rCycle_PeakBreakPress_bar THEN
                    rCycle_PeakBreakPress_bar := rVal_MainPressVoted_bar;
                END_IF;
                rOut_N2DieCoolingValve_pct := 25.0;
                IF (rVal_RamSpeedEst_mm_s >= (rSP_RamSpeedBase_mm_s * 0.65)) AND (rExec_PhaseTimer_ms >= 400.0) THEN
                    iExec_SubState := 60;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            60: (* Phase 60: Dynamic Isothermal Extrusion via Receding-Horizon MPC *)
                IF bMode_IsothermalMPC THEN
                    rOut_MainRamValve_pct := u_mpc_k0_u1;
                    rOut_PropReliefSet_bar := LIMIT(200.0, 315.0 + u_mpc_k0_u2, rSP_MaxRamPressure_bar);
                    rOut_N2DieCoolingValve_pct := u_mpc_k0_u5;
                    rOut_PullerTensionRef_kN := LIMIT(0.5, u_mpc_k0_u6, 15.0);
                ELSE
                    (* Fallback PI Speed + LN2 Feedforward Control *)
                    rTempCalc := rSP_RamSpeedBase_mm_s - rVal_RamSpeedEst_mm_s;
                    rOut_MainRamValve_pct := LIMIT(10.0, 42.0 + (2.4 * rTempCalc), 95.0);
                    rOut_N2DieCoolingValve_pct := LIMIT(0.0, 35.0 + 4.5 * (rVal_ExitTempVoted_degC - rSP_ExitTemp_degC), 100.0);
                END_IF;
                rOut_MainPumpSwash_pct := LIMIT(30.0, rOut_MainRamValve_pct * 1.05, 100.0);
                rPuller_SyncRatio := MAX(rParam_ExtrusionRatio, 1.0);
                rOut_PullerSpeedRef_m_min := (rVal_RamSpeedEst_mm_s * rPuller_SyncRatio) * 0.060;
                iCycle_SampleCount := iCycle_SampleCount + 1;
                rCycle_ExitTempAccum := rCycle_ExitTempAccum + rVal_ExitTempVoted_degC;
                rCycle_RamSpeedAccum := rCycle_RamSpeedAccum + rVal_RamSpeedEst_mm_s;
                IF rObs_RemBilletLen_mm <= (rParam_ButtTarget_mm + 22.0) THEN
                    iExec_SubState := 70;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            70: (* Phase 70: Butt Discard Approach & Controlled Ram Deceleration *)
                rOut_MainRamValve_pct := 14.0;
                rOut_MainPumpSwash_pct := 30.0;
                rOut_N2DieCoolingValve_pct := 10.0;
                IF (rObs_RemBilletLen_mm <= rParam_ButtTarget_mm) OR (rExec_PhaseTimer_ms >= 2500.0) THEN
                    rCycle_FinalButtLen_mm := rObs_RemBilletLen_mm;
                    IF iCycle_SampleCount > 0 THEN
                        rCycle_MeanExitTemp_degC := rCycle_ExitTempAccum / DINT_TO_REAL(iCycle_SampleCount);
                        rCycle_MeanRamSpeed_mm_s := rCycle_RamSpeedAccum / DINT_TO_REAL(iCycle_SampleCount);
                    END_IF;
                    iExec_SubState := 80;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            80: (* Phase 80: Pre-Fill Controlled Decompression (315 bar -> < 8 bar) *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                rOut_MainRamValve_pct := 0.0;
                rOut_MainPumpSwash_pct := 15.0;
                rOut_N2DieCoolingValve_pct := 0.0;
                rOut_PreFillDecomp_pct := LIMIT(15.0, 20.0 + (rExec_PhaseTimer_ms * 0.08), 100.0);
                IF (rVal_MainPressVoted_bar <= 8.0) AND (rExec_PhaseTimer_ms >= 250.0) THEN
                    bOut_PreFillMainOpen := TRUE;
                    iExec_SubState := 90;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            90: (* Phase 90: Container Strip & Hydraulic Butt Shear *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                bOut_ContainerSealCmd := FALSE;
                bOut_ButtShearCmd := (rExec_PhaseTimer_ms >= 300.0) AND (rExec_PhaseTimer_ms <= 1200.0);
                IF rExec_PhaseTimer_ms >= 1500.0 THEN
                    bOut_ButtShearCmd := FALSE;
                    iExec_SubState := 100;
                    rExec_PhaseTimer_ms := 0.0;
                END_IF;

            100: (* Phase 100: Main Ram Fast Return & Die Face Lubrication *)
                rCycle_DeadCycleTime_s := rCycle_DeadCycleTime_s + rTs_sec;
                rOut_MainRamValve_pct := -80.0;
                rOut_MainPumpSwash_pct := 75.0;
                bOut_PreFillMainOpen := TRUE;
                IF (rVal_RamPosVoted_mm <= 8.0) OR (rExec_PhaseTimer_ms >= 2500.0) THEN
                    rOut_MainRamValve_pct := 0.0;
                    iPackML_State := 16; (* COMPLETING *)
                    rPackML_DwellTimer_ms := 0.0;
                END_IF;
        ELSE
            iExec_SubState := 10;
        END_CASE;

    10: (* HOLDING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 20.0;
        rOut_PreFillDecomp_pct := 40.0;
        rOut_N2DieCoolingValve_pct := 0.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 200.0 THEN
            iPackML_State := 11; (* HELD *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    11: (* HELD *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 15.0;
        IF bCmd_Unhold AND bSIF_GlobalSafePermissive AND (NOT bSts_AnyCriticalAlarm) THEN
            iPackML_State := 12; (* UNHOLDING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    12: (* UNHOLDING *)
        rOut_MainPumpSwash_pct := 55.0;
        rOut_PreFillDecomp_pct := 0.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 300.0 THEN
            iPackML_State := 6; (* Resume EXECUTE *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    13: (* SUSPENDING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 20.0;
        rOut_N2DieCoolingValve_pct := 0.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 200.0 THEN
            iPackML_State := 5; (* SUSPENDED *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    5: (* SUSPENDED *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 18.0;
        IF bCmd_Unsuspend AND bCmd_PullerReady AND bSIF_GlobalSafePermissive THEN
            iPackML_State := 14; (* UNSUSPENDING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    14: (* UNSUSPENDING *)
        rOut_MainPumpSwash_pct := 60.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 250.0 THEN
            iPackML_State := 6; (* Resume EXECUTE *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    16: (* COMPLETING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 25.0;
        rOut_PullerSpeedRef_m_min := 0.0;
        IF NOT bCycle_DataCaptured THEN
            diTotalBilletsExtruded := diTotalBilletsExtruded + 1;
            bCycle_DataCaptured := TRUE;
        END_IF;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 300.0 THEN
            iPackML_State := 17; (* COMPLETE *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    17: (* COMPLETE *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 20.0;
        IF bCmd_Reset THEN
            iPackML_State := 15; (* RESETTING *)
            rPackML_DwellTimer_ms := 0.0;
        ELSIF bCmd_Start THEN
            iPackML_State := 3; (* Direct Re-Start Next Billet *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    7: (* STOPPING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 10.0;
        rOut_PreFillDecomp_pct := 100.0;
        rOut_N2DieCoolingValve_pct := 0.0;
        rOut_PullerSpeedRef_m_min := 0.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF (rVal_MainPressVoted_bar <= 8.0) AND (rPackML_DwellTimer_ms >= 400.0) THEN
            iPackML_State := 2; (* STOPPED *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    8: (* ABORTING *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 0.0;
        rOut_PropReliefSet_bar := 50.0;
        rOut_PreFillDecomp_pct := 100.0;
        bOut_PreFillMainOpen := FALSE;
        bOut_ContainerSealCmd := FALSE;
        bOut_ButtShearCmd := FALSE;
        rOut_N2DieCoolingValve_pct := 0.0;
        rOut_PullerSpeedRef_m_min := 0.0;
        rPackML_DwellTimer_ms := rPackML_DwellTimer_ms + rParam_SampleTime_ms;
        IF rPackML_DwellTimer_ms >= 300.0 THEN
            iPackML_State := 9; (* ABORTED *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;

    9: (* ABORTED *)
        rOut_MainRamValve_pct := 0.0;
        rOut_MainPumpSwash_pct := 0.0;
        rOut_PreFillDecomp_pct := 100.0;
        iExec_SubState := 0;
        IF bCmd_Clear AND bSIF_GlobalSafePermissive THEN
            iPackML_State := 1; (* CLEARING *)
            rPackML_DwellTimer_ms := 0.0;
        END_IF;
ELSE
    iPackML_State := 8;
END_CASE;
iSts_PackMLState := iPackML_State;
iSts_ExecutePhase := iExec_SubState;

(* ============================================================================ *)
(* PHASE 4B: 4-ZONE 450 deg C CONTAINER INDUCTION HEATING PID CONTROLLERS       *)
(* ============================================================================ *)
(* --- Container Induction Heating Zone 1 --- *)
rPID_ContZ1_PrevErr := rPID_ContZ1_Err;
rPID_ContZ1_Err := rSP_ContainerZone1_degC - rContZ1Temp_degC;
rPID_ContZ1_Int := LIMIT(-40.0, rPID_ContZ1_Int + (rPID_Cont_Ki * rPID_ContZ1_Err * rTs_sec), 60.0);
rPID_ContZ1_Deriv := 0.85 * rPID_ContZ1_Deriv + 0.15 * ((rPID_ContZ1_Err - rPID_ContZ1_PrevErr) / rTs_sec);
rPID_ContZ1_Out_pct := (rPID_Cont_Kp * rPID_ContZ1_Err) + rPID_ContZ1_Int + (rPID_Cont_Kd * rPID_ContZ1_Deriv);
IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    rPID_ContZ1_Out_pct := (0.65 * rPID_ContZ1_Out_pct) + (0.35 * u_mpc_k0_u3);
END_IF;
IF (NOT bSIF_GlobalSafePermissive) OR (iPackML_State = 8) OR (iPackML_State = 9) THEN
    rOut_ContZ1HeatPower_pct := 0.0;
ELSE
    rOut_ContZ1HeatPower_pct := LIMIT(0.0, rPID_ContZ1_Out_pct, 100.0);
END_IF;

(* --- Container Induction Heating Zone 2 --- *)
rPID_ContZ2_PrevErr := rPID_ContZ2_Err;
rPID_ContZ2_Err := rSP_ContainerZone2_degC - rContZ2Temp_degC;
rPID_ContZ2_Int := LIMIT(-40.0, rPID_ContZ2_Int + (rPID_Cont_Ki * rPID_ContZ2_Err * rTs_sec), 60.0);
rPID_ContZ2_Deriv := 0.85 * rPID_ContZ2_Deriv + 0.15 * ((rPID_ContZ2_Err - rPID_ContZ2_PrevErr) / rTs_sec);
rPID_ContZ2_Out_pct := (rPID_Cont_Kp * rPID_ContZ2_Err) + rPID_ContZ2_Int + (rPID_Cont_Kd * rPID_ContZ2_Deriv);
IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    rPID_ContZ2_Out_pct := (0.65 * rPID_ContZ2_Out_pct) + (0.35 * u_mpc_k0_u3);
END_IF;
IF (NOT bSIF_GlobalSafePermissive) OR (iPackML_State = 8) OR (iPackML_State = 9) THEN
    rOut_ContZ2HeatPower_pct := 0.0;
ELSE
    rOut_ContZ2HeatPower_pct := LIMIT(0.0, rPID_ContZ2_Out_pct, 100.0);
END_IF;

(* --- Container Induction Heating Zone 3 --- *)
rPID_ContZ3_PrevErr := rPID_ContZ3_Err;
rPID_ContZ3_Err := rSP_ContainerZone3_degC - rContZ3Temp_degC;
rPID_ContZ3_Int := LIMIT(-40.0, rPID_ContZ3_Int + (rPID_Cont_Ki * rPID_ContZ3_Err * rTs_sec), 60.0);
rPID_ContZ3_Deriv := 0.85 * rPID_ContZ3_Deriv + 0.15 * ((rPID_ContZ3_Err - rPID_ContZ3_PrevErr) / rTs_sec);
rPID_ContZ3_Out_pct := (rPID_Cont_Kp * rPID_ContZ3_Err) + rPID_ContZ3_Int + (rPID_Cont_Kd * rPID_ContZ3_Deriv);
IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    rPID_ContZ3_Out_pct := (0.65 * rPID_ContZ3_Out_pct) + (0.35 * u_mpc_k0_u4);
END_IF;
IF (NOT bSIF_GlobalSafePermissive) OR (iPackML_State = 8) OR (iPackML_State = 9) THEN
    rOut_ContZ3HeatPower_pct := 0.0;
ELSE
    rOut_ContZ3HeatPower_pct := LIMIT(0.0, rPID_ContZ3_Out_pct, 100.0);
END_IF;

(* --- Container Induction Heating Zone 4 --- *)
rPID_ContZ4_PrevErr := rPID_ContZ4_Err;
rPID_ContZ4_Err := rSP_ContainerZone4_degC - rT4_ContZ4_Voted;
rPID_ContZ4_Int := LIMIT(-40.0, rPID_ContZ4_Int + (rPID_Cont_Ki * rPID_ContZ4_Err * rTs_sec), 60.0);
rPID_ContZ4_Deriv := 0.85 * rPID_ContZ4_Deriv + 0.15 * ((rPID_ContZ4_Err - rPID_ContZ4_PrevErr) / rTs_sec);
rPID_ContZ4_Out_pct := (rPID_Cont_Kp * rPID_ContZ4_Err) + rPID_ContZ4_Int + (rPID_Cont_Kd * rPID_ContZ4_Deriv);
IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN
    rPID_ContZ4_Out_pct := (0.65 * rPID_ContZ4_Out_pct) + (0.35 * u_mpc_k0_u4);
END_IF;
IF (NOT bSIF_GlobalSafePermissive) OR (iPackML_State = 8) OR (iPackML_State = 9) THEN
    rOut_ContZ4HeatPower_pct := 0.0;
ELSE
    rOut_ContZ4HeatPower_pct := LIMIT(0.0, rPID_ContZ4_Out_pct, 100.0);
END_IF;

(* ============================================================================ *)
(* PHASE 5: 24-TAG ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX               *)
(* ============================================================================ *)
iSts_ActiveAlarmCount := 0;
bSts_AnyCriticalAlarm := FALSE;

(* --- ISA-18.2 Tag: ALM01_MainPress_HH --- *)
IF NOT bALM01_MainPress_HH_Active THEN
    bALM01_MainPress_HH_Raw := (rVal_MainPressVoted_bar) >= rALM01_MainPress_HH_Trip;
ELSE
    bALM01_MainPress_HH_Raw := (rVal_MainPressVoted_bar) > (rALM01_MainPress_HH_Trip - rALM01_MainPress_HH_Deadband);
END_IF;
IF bALM01_MainPress_HH_Raw THEN
    rALM01_MainPress_HH_Timer_ms := rALM01_MainPress_HH_Timer_ms + rParam_SampleTime_ms;
    IF rALM01_MainPress_HH_Timer_ms >= rALM01_MainPress_HH_Debounce THEN
        IF NOT bALM01_MainPress_HH_Active THEN
            bALM01_MainPress_HH_Acked := FALSE;
        END_IF;
        bALM01_MainPress_HH_Active := TRUE;
        bALM01_MainPress_HH_Latched := TRUE;
    END_IF;
ELSE
    rALM01_MainPress_HH_Timer_ms := 0.0;
    bALM01_MainPress_HH_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM01_MainPress_HH_Acked := TRUE;
    IF NOT bALM01_MainPress_HH_Active THEN
        bALM01_MainPress_HH_Latched := FALSE;
    END_IF;
END_IF;
IF bALM01_MainPress_HH_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM01_MainPress_HH_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM02_MainPress_H --- *)
IF NOT bALM02_MainPress_H_Active THEN
    bALM02_MainPress_H_Raw := (rVal_MainPressVoted_bar) >= rALM02_MainPress_H_Trip;
ELSE
    bALM02_MainPress_H_Raw := (rVal_MainPressVoted_bar) > (rALM02_MainPress_H_Trip - rALM02_MainPress_H_Deadband);
END_IF;
IF bALM02_MainPress_H_Raw THEN
    rALM02_MainPress_H_Timer_ms := rALM02_MainPress_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM02_MainPress_H_Timer_ms >= rALM02_MainPress_H_Debounce THEN
        IF NOT bALM02_MainPress_H_Active THEN
            bALM02_MainPress_H_Acked := FALSE;
        END_IF;
        bALM02_MainPress_H_Active := TRUE;
        bALM02_MainPress_H_Latched := TRUE;
    END_IF;
ELSE
    rALM02_MainPress_H_Timer_ms := 0.0;
    bALM02_MainPress_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM02_MainPress_H_Acked := TRUE;
    IF NOT bALM02_MainPress_H_Active THEN
        bALM02_MainPress_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM02_MainPress_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM02_MainPress_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM03_ExitTemp_HH --- *)
IF NOT bALM03_ExitTemp_HH_Active THEN
    bALM03_ExitTemp_HH_Raw := (rVal_ExitTempVoted_degC) >= rALM03_ExitTemp_HH_Trip;
ELSE
    bALM03_ExitTemp_HH_Raw := (rVal_ExitTempVoted_degC) > (rALM03_ExitTemp_HH_Trip - rALM03_ExitTemp_HH_Deadband);
END_IF;
IF bALM03_ExitTemp_HH_Raw THEN
    rALM03_ExitTemp_HH_Timer_ms := rALM03_ExitTemp_HH_Timer_ms + rParam_SampleTime_ms;
    IF rALM03_ExitTemp_HH_Timer_ms >= rALM03_ExitTemp_HH_Debounce THEN
        IF NOT bALM03_ExitTemp_HH_Active THEN
            bALM03_ExitTemp_HH_Acked := FALSE;
        END_IF;
        bALM03_ExitTemp_HH_Active := TRUE;
        bALM03_ExitTemp_HH_Latched := TRUE;
    END_IF;
ELSE
    rALM03_ExitTemp_HH_Timer_ms := 0.0;
    bALM03_ExitTemp_HH_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM03_ExitTemp_HH_Acked := TRUE;
    IF NOT bALM03_ExitTemp_HH_Active THEN
        bALM03_ExitTemp_HH_Latched := FALSE;
    END_IF;
END_IF;
IF bALM03_ExitTemp_HH_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM03_ExitTemp_HH_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM04_ExitTemp_H --- *)
IF NOT bALM04_ExitTemp_H_Active THEN
    bALM04_ExitTemp_H_Raw := (rVal_ExitTempVoted_degC) >= rALM04_ExitTemp_H_Trip;
ELSE
    bALM04_ExitTemp_H_Raw := (rVal_ExitTempVoted_degC) > (rALM04_ExitTemp_H_Trip - rALM04_ExitTemp_H_Deadband);
END_IF;
IF bALM04_ExitTemp_H_Raw THEN
    rALM04_ExitTemp_H_Timer_ms := rALM04_ExitTemp_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM04_ExitTemp_H_Timer_ms >= rALM04_ExitTemp_H_Debounce THEN
        IF NOT bALM04_ExitTemp_H_Active THEN
            bALM04_ExitTemp_H_Acked := FALSE;
        END_IF;
        bALM04_ExitTemp_H_Active := TRUE;
        bALM04_ExitTemp_H_Latched := TRUE;
    END_IF;
ELSE
    rALM04_ExitTemp_H_Timer_ms := 0.0;
    bALM04_ExitTemp_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM04_ExitTemp_H_Acked := TRUE;
    IF NOT bALM04_ExitTemp_H_Active THEN
        bALM04_ExitTemp_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM04_ExitTemp_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM04_ExitTemp_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM05_ExitTemp_L --- *)
IF NOT bALM05_ExitTemp_L_Active THEN
    bALM05_ExitTemp_L_Raw := (rVal_ExitTempVoted_degC) <= rALM05_ExitTemp_L_Trip;
ELSE
    bALM05_ExitTemp_L_Raw := (rVal_ExitTempVoted_degC) < (rALM05_ExitTemp_L_Trip + rALM05_ExitTemp_L_Deadband);
END_IF;
IF bALM05_ExitTemp_L_Raw THEN
    rALM05_ExitTemp_L_Timer_ms := rALM05_ExitTemp_L_Timer_ms + rParam_SampleTime_ms;
    IF rALM05_ExitTemp_L_Timer_ms >= rALM05_ExitTemp_L_Debounce THEN
        IF NOT bALM05_ExitTemp_L_Active THEN
            bALM05_ExitTemp_L_Acked := FALSE;
        END_IF;
        bALM05_ExitTemp_L_Active := TRUE;
        bALM05_ExitTemp_L_Latched := TRUE;
    END_IF;
ELSE
    rALM05_ExitTemp_L_Timer_ms := 0.0;
    bALM05_ExitTemp_L_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM05_ExitTemp_L_Acked := TRUE;
    IF NOT bALM05_ExitTemp_L_Active THEN
        bALM05_ExitTemp_L_Latched := FALSE;
    END_IF;
END_IF;
IF bALM05_ExitTemp_L_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM05_ExitTemp_L_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM06_ExitTemp_LL --- *)
IF NOT bALM06_ExitTemp_LL_Active THEN
    bALM06_ExitTemp_LL_Raw := (rVal_ExitTempVoted_degC) <= rALM06_ExitTemp_LL_Trip;
ELSE
    bALM06_ExitTemp_LL_Raw := (rVal_ExitTempVoted_degC) < (rALM06_ExitTemp_LL_Trip + rALM06_ExitTemp_LL_Deadband);
END_IF;
IF bALM06_ExitTemp_LL_Raw THEN
    rALM06_ExitTemp_LL_Timer_ms := rALM06_ExitTemp_LL_Timer_ms + rParam_SampleTime_ms;
    IF rALM06_ExitTemp_LL_Timer_ms >= rALM06_ExitTemp_LL_Debounce THEN
        IF NOT bALM06_ExitTemp_LL_Active THEN
            bALM06_ExitTemp_LL_Acked := FALSE;
        END_IF;
        bALM06_ExitTemp_LL_Active := TRUE;
        bALM06_ExitTemp_LL_Latched := TRUE;
    END_IF;
ELSE
    rALM06_ExitTemp_LL_Timer_ms := 0.0;
    bALM06_ExitTemp_LL_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM06_ExitTemp_LL_Acked := TRUE;
    IF NOT bALM06_ExitTemp_LL_Active THEN
        bALM06_ExitTemp_LL_Latched := FALSE;
    END_IF;
END_IF;
IF bALM06_ExitTemp_LL_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM06_ExitTemp_LL_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM07_ContZ1Temp_H --- *)
IF NOT bALM07_ContZ1Temp_H_Active THEN
    bALM07_ContZ1Temp_H_Raw := (rContZ1Temp_degC) >= rALM07_ContZ1Temp_H_Trip;
ELSE
    bALM07_ContZ1Temp_H_Raw := (rContZ1Temp_degC) > (rALM07_ContZ1Temp_H_Trip - rALM07_ContZ1Temp_H_Deadband);
END_IF;
IF bALM07_ContZ1Temp_H_Raw THEN
    rALM07_ContZ1Temp_H_Timer_ms := rALM07_ContZ1Temp_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM07_ContZ1Temp_H_Timer_ms >= rALM07_ContZ1Temp_H_Debounce THEN
        IF NOT bALM07_ContZ1Temp_H_Active THEN
            bALM07_ContZ1Temp_H_Acked := FALSE;
        END_IF;
        bALM07_ContZ1Temp_H_Active := TRUE;
        bALM07_ContZ1Temp_H_Latched := TRUE;
    END_IF;
ELSE
    rALM07_ContZ1Temp_H_Timer_ms := 0.0;
    bALM07_ContZ1Temp_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM07_ContZ1Temp_H_Acked := TRUE;
    IF NOT bALM07_ContZ1Temp_H_Active THEN
        bALM07_ContZ1Temp_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM07_ContZ1Temp_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM07_ContZ1Temp_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM08_ContZ1Temp_L --- *)
IF NOT bALM08_ContZ1Temp_L_Active THEN
    bALM08_ContZ1Temp_L_Raw := (rContZ1Temp_degC) <= rALM08_ContZ1Temp_L_Trip;
ELSE
    bALM08_ContZ1Temp_L_Raw := (rContZ1Temp_degC) < (rALM08_ContZ1Temp_L_Trip + rALM08_ContZ1Temp_L_Deadband);
END_IF;
IF bALM08_ContZ1Temp_L_Raw THEN
    rALM08_ContZ1Temp_L_Timer_ms := rALM08_ContZ1Temp_L_Timer_ms + rParam_SampleTime_ms;
    IF rALM08_ContZ1Temp_L_Timer_ms >= rALM08_ContZ1Temp_L_Debounce THEN
        IF NOT bALM08_ContZ1Temp_L_Active THEN
            bALM08_ContZ1Temp_L_Acked := FALSE;
        END_IF;
        bALM08_ContZ1Temp_L_Active := TRUE;
        bALM08_ContZ1Temp_L_Latched := TRUE;
    END_IF;
ELSE
    rALM08_ContZ1Temp_L_Timer_ms := 0.0;
    bALM08_ContZ1Temp_L_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM08_ContZ1Temp_L_Acked := TRUE;
    IF NOT bALM08_ContZ1Temp_L_Active THEN
        bALM08_ContZ1Temp_L_Latched := FALSE;
    END_IF;
END_IF;
IF bALM08_ContZ1Temp_L_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM08_ContZ1Temp_L_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM09_ContZ2Temp_H --- *)
IF NOT bALM09_ContZ2Temp_H_Active THEN
    bALM09_ContZ2Temp_H_Raw := (rContZ2Temp_degC) >= rALM09_ContZ2Temp_H_Trip;
ELSE
    bALM09_ContZ2Temp_H_Raw := (rContZ2Temp_degC) > (rALM09_ContZ2Temp_H_Trip - rALM09_ContZ2Temp_H_Deadband);
END_IF;
IF bALM09_ContZ2Temp_H_Raw THEN
    rALM09_ContZ2Temp_H_Timer_ms := rALM09_ContZ2Temp_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM09_ContZ2Temp_H_Timer_ms >= rALM09_ContZ2Temp_H_Debounce THEN
        IF NOT bALM09_ContZ2Temp_H_Active THEN
            bALM09_ContZ2Temp_H_Acked := FALSE;
        END_IF;
        bALM09_ContZ2Temp_H_Active := TRUE;
        bALM09_ContZ2Temp_H_Latched := TRUE;
    END_IF;
ELSE
    rALM09_ContZ2Temp_H_Timer_ms := 0.0;
    bALM09_ContZ2Temp_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM09_ContZ2Temp_H_Acked := TRUE;
    IF NOT bALM09_ContZ2Temp_H_Active THEN
        bALM09_ContZ2Temp_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM09_ContZ2Temp_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM09_ContZ2Temp_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM10_ContZ3Temp_H --- *)
IF NOT bALM10_ContZ3Temp_H_Active THEN
    bALM10_ContZ3Temp_H_Raw := (rContZ3Temp_degC) >= rALM10_ContZ3Temp_H_Trip;
ELSE
    bALM10_ContZ3Temp_H_Raw := (rContZ3Temp_degC) > (rALM10_ContZ3Temp_H_Trip - rALM10_ContZ3Temp_H_Deadband);
END_IF;
IF bALM10_ContZ3Temp_H_Raw THEN
    rALM10_ContZ3Temp_H_Timer_ms := rALM10_ContZ3Temp_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM10_ContZ3Temp_H_Timer_ms >= rALM10_ContZ3Temp_H_Debounce THEN
        IF NOT bALM10_ContZ3Temp_H_Active THEN
            bALM10_ContZ3Temp_H_Acked := FALSE;
        END_IF;
        bALM10_ContZ3Temp_H_Active := TRUE;
        bALM10_ContZ3Temp_H_Latched := TRUE;
    END_IF;
ELSE
    rALM10_ContZ3Temp_H_Timer_ms := 0.0;
    bALM10_ContZ3Temp_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM10_ContZ3Temp_H_Acked := TRUE;
    IF NOT bALM10_ContZ3Temp_H_Active THEN
        bALM10_ContZ3Temp_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM10_ContZ3Temp_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM10_ContZ3Temp_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM11_ContZ4Temp_HH --- *)
IF NOT bALM11_ContZ4Temp_HH_Active THEN
    bALM11_ContZ4Temp_HH_Raw := (rT4_ContZ4_Voted) >= rALM11_ContZ4Temp_HH_Trip;
ELSE
    bALM11_ContZ4Temp_HH_Raw := (rT4_ContZ4_Voted) > (rALM11_ContZ4Temp_HH_Trip - rALM11_ContZ4Temp_HH_Deadband);
END_IF;
IF bALM11_ContZ4Temp_HH_Raw THEN
    rALM11_ContZ4Temp_HH_Timer_ms := rALM11_ContZ4Temp_HH_Timer_ms + rParam_SampleTime_ms;
    IF rALM11_ContZ4Temp_HH_Timer_ms >= rALM11_ContZ4Temp_HH_Debounce THEN
        IF NOT bALM11_ContZ4Temp_HH_Active THEN
            bALM11_ContZ4Temp_HH_Acked := FALSE;
        END_IF;
        bALM11_ContZ4Temp_HH_Active := TRUE;
        bALM11_ContZ4Temp_HH_Latched := TRUE;
    END_IF;
ELSE
    rALM11_ContZ4Temp_HH_Timer_ms := 0.0;
    bALM11_ContZ4Temp_HH_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM11_ContZ4Temp_HH_Acked := TRUE;
    IF NOT bALM11_ContZ4Temp_HH_Active THEN
        bALM11_ContZ4Temp_HH_Latched := FALSE;
    END_IF;
END_IF;
IF bALM11_ContZ4Temp_HH_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM11_ContZ4Temp_HH_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM12_ContZ4Temp_LL --- *)
IF NOT bALM12_ContZ4Temp_LL_Active THEN
    bALM12_ContZ4Temp_LL_Raw := (rT4_ContZ4_Voted) <= rALM12_ContZ4Temp_LL_Trip;
ELSE
    bALM12_ContZ4Temp_LL_Raw := (rT4_ContZ4_Voted) < (rALM12_ContZ4Temp_LL_Trip + rALM12_ContZ4Temp_LL_Deadband);
END_IF;
IF bALM12_ContZ4Temp_LL_Raw THEN
    rALM12_ContZ4Temp_LL_Timer_ms := rALM12_ContZ4Temp_LL_Timer_ms + rParam_SampleTime_ms;
    IF rALM12_ContZ4Temp_LL_Timer_ms >= rALM12_ContZ4Temp_LL_Debounce THEN
        IF NOT bALM12_ContZ4Temp_LL_Active THEN
            bALM12_ContZ4Temp_LL_Acked := FALSE;
        END_IF;
        bALM12_ContZ4Temp_LL_Active := TRUE;
        bALM12_ContZ4Temp_LL_Latched := TRUE;
    END_IF;
ELSE
    rALM12_ContZ4Temp_LL_Timer_ms := 0.0;
    bALM12_ContZ4Temp_LL_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM12_ContZ4Temp_LL_Acked := TRUE;
    IF NOT bALM12_ContZ4Temp_LL_Active THEN
        bALM12_ContZ4Temp_LL_Latched := FALSE;
    END_IF;
END_IF;
IF bALM12_ContZ4Temp_LL_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM12_ContZ4Temp_LL_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM13_OilTemp_HH --- *)
IF NOT bALM13_OilTemp_HH_Active THEN
    bALM13_OilTemp_HH_Raw := (rT6_OilTemp_Voted) >= rALM13_OilTemp_HH_Trip;
ELSE
    bALM13_OilTemp_HH_Raw := (rT6_OilTemp_Voted) > (rALM13_OilTemp_HH_Trip - rALM13_OilTemp_HH_Deadband);
END_IF;
IF bALM13_OilTemp_HH_Raw THEN
    rALM13_OilTemp_HH_Timer_ms := rALM13_OilTemp_HH_Timer_ms + rParam_SampleTime_ms;
    IF rALM13_OilTemp_HH_Timer_ms >= rALM13_OilTemp_HH_Debounce THEN
        IF NOT bALM13_OilTemp_HH_Active THEN
            bALM13_OilTemp_HH_Acked := FALSE;
        END_IF;
        bALM13_OilTemp_HH_Active := TRUE;
        bALM13_OilTemp_HH_Latched := TRUE;
    END_IF;
ELSE
    rALM13_OilTemp_HH_Timer_ms := 0.0;
    bALM13_OilTemp_HH_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM13_OilTemp_HH_Acked := TRUE;
    IF NOT bALM13_OilTemp_HH_Active THEN
        bALM13_OilTemp_HH_Latched := FALSE;
    END_IF;
END_IF;
IF bALM13_OilTemp_HH_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM13_OilTemp_HH_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM14_OilTemp_H --- *)
IF NOT bALM14_OilTemp_H_Active THEN
    bALM14_OilTemp_H_Raw := (rT6_OilTemp_Voted) >= rALM14_OilTemp_H_Trip;
ELSE
    bALM14_OilTemp_H_Raw := (rT6_OilTemp_Voted) > (rALM14_OilTemp_H_Trip - rALM14_OilTemp_H_Deadband);
END_IF;
IF bALM14_OilTemp_H_Raw THEN
    rALM14_OilTemp_H_Timer_ms := rALM14_OilTemp_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM14_OilTemp_H_Timer_ms >= rALM14_OilTemp_H_Debounce THEN
        IF NOT bALM14_OilTemp_H_Active THEN
            bALM14_OilTemp_H_Acked := FALSE;
        END_IF;
        bALM14_OilTemp_H_Active := TRUE;
        bALM14_OilTemp_H_Latched := TRUE;
    END_IF;
ELSE
    rALM14_OilTemp_H_Timer_ms := 0.0;
    bALM14_OilTemp_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM14_OilTemp_H_Acked := TRUE;
    IF NOT bALM14_OilTemp_H_Active THEN
        bALM14_OilTemp_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM14_OilTemp_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM14_OilTemp_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM15_N2HeaderPress_L --- *)
IF NOT bALM15_N2HeaderPress_L_Active THEN
    bALM15_N2HeaderPress_L_Raw := (rN2SupplyPress_bar) <= rALM15_N2HeaderPress_L_Trip;
ELSE
    bALM15_N2HeaderPress_L_Raw := (rN2SupplyPress_bar) < (rALM15_N2HeaderPress_L_Trip + rALM15_N2HeaderPress_L_Deadband);
END_IF;
IF bALM15_N2HeaderPress_L_Raw THEN
    rALM15_N2HeaderPress_L_Timer_ms := rALM15_N2HeaderPress_L_Timer_ms + rParam_SampleTime_ms;
    IF rALM15_N2HeaderPress_L_Timer_ms >= rALM15_N2HeaderPress_L_Debounce THEN
        IF NOT bALM15_N2HeaderPress_L_Active THEN
            bALM15_N2HeaderPress_L_Acked := FALSE;
        END_IF;
        bALM15_N2HeaderPress_L_Active := TRUE;
        bALM15_N2HeaderPress_L_Latched := TRUE;
    END_IF;
ELSE
    rALM15_N2HeaderPress_L_Timer_ms := 0.0;
    bALM15_N2HeaderPress_L_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM15_N2HeaderPress_L_Acked := TRUE;
    IF NOT bALM15_N2HeaderPress_L_Active THEN
        bALM15_N2HeaderPress_L_Latched := FALSE;
    END_IF;
END_IF;
IF bALM15_N2HeaderPress_L_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM15_N2HeaderPress_L_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM16_AmbientO2_LL --- *)
IF NOT bALM16_AmbientO2_LL_Active THEN
    bALM16_AmbientO2_LL_Raw := (rAmbientO2_pct) <= rALM16_AmbientO2_LL_Trip;
ELSE
    bALM16_AmbientO2_LL_Raw := (rAmbientO2_pct) < (rALM16_AmbientO2_LL_Trip + rALM16_AmbientO2_LL_Deadband);
END_IF;
IF bALM16_AmbientO2_LL_Raw THEN
    rALM16_AmbientO2_LL_Timer_ms := rALM16_AmbientO2_LL_Timer_ms + rParam_SampleTime_ms;
    IF rALM16_AmbientO2_LL_Timer_ms >= rALM16_AmbientO2_LL_Debounce THEN
        IF NOT bALM16_AmbientO2_LL_Active THEN
            bALM16_AmbientO2_LL_Acked := FALSE;
        END_IF;
        bALM16_AmbientO2_LL_Active := TRUE;
        bALM16_AmbientO2_LL_Latched := TRUE;
    END_IF;
ELSE
    rALM16_AmbientO2_LL_Timer_ms := 0.0;
    bALM16_AmbientO2_LL_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM16_AmbientO2_LL_Acked := TRUE;
    IF NOT bALM16_AmbientO2_LL_Active THEN
        bALM16_AmbientO2_LL_Latched := FALSE;
    END_IF;
END_IF;
IF bALM16_AmbientO2_LL_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM16_AmbientO2_LL_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM17_ContSealPress_L --- *)
IF NOT bALM17_ContSealPress_L_Active THEN
    bALM17_ContSealPress_L_Raw := (rContSealPress_bar) <= rALM17_ContSealPress_L_Trip;
ELSE
    bALM17_ContSealPress_L_Raw := (rContSealPress_bar) < (rALM17_ContSealPress_L_Trip + rALM17_ContSealPress_L_Deadband);
END_IF;
IF bALM17_ContSealPress_L_Raw THEN
    rALM17_ContSealPress_L_Timer_ms := rALM17_ContSealPress_L_Timer_ms + rParam_SampleTime_ms;
    IF rALM17_ContSealPress_L_Timer_ms >= rALM17_ContSealPress_L_Debounce THEN
        IF NOT bALM17_ContSealPress_L_Active THEN
            bALM17_ContSealPress_L_Acked := FALSE;
        END_IF;
        bALM17_ContSealPress_L_Active := TRUE;
        bALM17_ContSealPress_L_Latched := TRUE;
    END_IF;
ELSE
    rALM17_ContSealPress_L_Timer_ms := 0.0;
    bALM17_ContSealPress_L_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM17_ContSealPress_L_Acked := TRUE;
    IF NOT bALM17_ContSealPress_L_Active THEN
        bALM17_ContSealPress_L_Latched := FALSE;
    END_IF;
END_IF;
IF bALM17_ContSealPress_L_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM17_ContSealPress_L_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM18_PyroEmissQual_L --- *)
IF NOT bALM18_PyroEmissQual_L_Active THEN
    bALM18_PyroEmissQual_L_Raw := (rPyroEmissivityQual_pct) <= rALM18_PyroEmissQual_L_Trip;
ELSE
    bALM18_PyroEmissQual_L_Raw := (rPyroEmissivityQual_pct) < (rALM18_PyroEmissQual_L_Trip + rALM18_PyroEmissQual_L_Deadband);
END_IF;
IF bALM18_PyroEmissQual_L_Raw THEN
    rALM18_PyroEmissQual_L_Timer_ms := rALM18_PyroEmissQual_L_Timer_ms + rParam_SampleTime_ms;
    IF rALM18_PyroEmissQual_L_Timer_ms >= rALM18_PyroEmissQual_L_Debounce THEN
        IF NOT bALM18_PyroEmissQual_L_Active THEN
            bALM18_PyroEmissQual_L_Acked := FALSE;
        END_IF;
        bALM18_PyroEmissQual_L_Active := TRUE;
        bALM18_PyroEmissQual_L_Latched := TRUE;
    END_IF;
ELSE
    rALM18_PyroEmissQual_L_Timer_ms := 0.0;
    bALM18_PyroEmissQual_L_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM18_PyroEmissQual_L_Acked := TRUE;
    IF NOT bALM18_PyroEmissQual_L_Active THEN
        bALM18_PyroEmissQual_L_Latched := FALSE;
    END_IF;
END_IF;
IF bALM18_PyroEmissQual_L_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM18_PyroEmissQual_L_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM19_RamSpeedDev_H --- *)
IF NOT bALM19_RamSpeedDev_H_Active THEN
    bALM19_RamSpeedDev_H_Raw := (ABS(rSP_RamSpeedBase_mm_s - rVal_RamSpeedEst_mm_s)) >= rALM19_RamSpeedDev_H_Trip;
ELSE
    bALM19_RamSpeedDev_H_Raw := (ABS(rSP_RamSpeedBase_mm_s - rVal_RamSpeedEst_mm_s)) > (rALM19_RamSpeedDev_H_Trip - rALM19_RamSpeedDev_H_Deadband);
END_IF;
IF bALM19_RamSpeedDev_H_Raw THEN
    rALM19_RamSpeedDev_H_Timer_ms := rALM19_RamSpeedDev_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM19_RamSpeedDev_H_Timer_ms >= rALM19_RamSpeedDev_H_Debounce THEN
        IF NOT bALM19_RamSpeedDev_H_Active THEN
            bALM19_RamSpeedDev_H_Acked := FALSE;
        END_IF;
        bALM19_RamSpeedDev_H_Active := TRUE;
        bALM19_RamSpeedDev_H_Latched := TRUE;
    END_IF;
ELSE
    rALM19_RamSpeedDev_H_Timer_ms := 0.0;
    bALM19_RamSpeedDev_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM19_RamSpeedDev_H_Acked := TRUE;
    IF NOT bALM19_RamSpeedDev_H_Active THEN
        bALM19_RamSpeedDev_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM19_RamSpeedDev_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM19_RamSpeedDev_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM20_PullerSyncErr_H --- *)
IF NOT bALM20_PullerSyncErr_H_Active THEN
    bALM20_PullerSyncErr_H_Raw := (ABS(rOut_PullerSpeedRef_m_min - rPullerSpeed_m_min)) >= rALM20_PullerSyncErr_H_Trip;
ELSE
    bALM20_PullerSyncErr_H_Raw := (ABS(rOut_PullerSpeedRef_m_min - rPullerSpeed_m_min)) > (rALM20_PullerSyncErr_H_Trip - rALM20_PullerSyncErr_H_Deadband);
END_IF;
IF bALM20_PullerSyncErr_H_Raw THEN
    rALM20_PullerSyncErr_H_Timer_ms := rALM20_PullerSyncErr_H_Timer_ms + rParam_SampleTime_ms;
    IF rALM20_PullerSyncErr_H_Timer_ms >= rALM20_PullerSyncErr_H_Debounce THEN
        IF NOT bALM20_PullerSyncErr_H_Active THEN
            bALM20_PullerSyncErr_H_Acked := FALSE;
        END_IF;
        bALM20_PullerSyncErr_H_Active := TRUE;
        bALM20_PullerSyncErr_H_Latched := TRUE;
    END_IF;
ELSE
    rALM20_PullerSyncErr_H_Timer_ms := 0.0;
    bALM20_PullerSyncErr_H_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM20_PullerSyncErr_H_Acked := TRUE;
    IF NOT bALM20_PullerSyncErr_H_Active THEN
        bALM20_PullerSyncErr_H_Latched := FALSE;
    END_IF;
END_IF;
IF bALM20_PullerSyncErr_H_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM20_PullerSyncErr_H_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM21_DieBolsterTemp_HH --- *)
IF NOT bALM21_DieBolsterTemp_HH_Active THEN
    bALM21_DieBolsterTemp_HH_Raw := (rDieBolsterTemp_degC) >= rALM21_DieBolsterTemp_HH_Trip;
ELSE
    bALM21_DieBolsterTemp_HH_Raw := (rDieBolsterTemp_degC) > (rALM21_DieBolsterTemp_HH_Trip - rALM21_DieBolsterTemp_HH_Deadband);
END_IF;
IF bALM21_DieBolsterTemp_HH_Raw THEN
    rALM21_DieBolsterTemp_HH_Timer_ms := rALM21_DieBolsterTemp_HH_Timer_ms + rParam_SampleTime_ms;
    IF rALM21_DieBolsterTemp_HH_Timer_ms >= rALM21_DieBolsterTemp_HH_Debounce THEN
        IF NOT bALM21_DieBolsterTemp_HH_Active THEN
            bALM21_DieBolsterTemp_HH_Acked := FALSE;
        END_IF;
        bALM21_DieBolsterTemp_HH_Active := TRUE;
        bALM21_DieBolsterTemp_HH_Latched := TRUE;
    END_IF;
ELSE
    rALM21_DieBolsterTemp_HH_Timer_ms := 0.0;
    bALM21_DieBolsterTemp_HH_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM21_DieBolsterTemp_HH_Acked := TRUE;
    IF NOT bALM21_DieBolsterTemp_HH_Active THEN
        bALM21_DieBolsterTemp_HH_Latched := FALSE;
    END_IF;
END_IF;
IF bALM21_DieBolsterTemp_HH_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM21_DieBolsterTemp_HH_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM22_TMR_Discrepancy --- *)
bALM22_TMR_Discrepancy_Raw := bT1_RamPos_Degraded_1oo2 OR bT2_MainPress_Degraded_1oo2 OR bT3_ExitPyro_Degraded_1oo2 OR bT4_ContZ4_Degraded_1oo2 OR bT5_N2Flow_Degraded_1oo2 OR bT6_OilTemp_Degraded_1oo2;
IF bALM22_TMR_Discrepancy_Raw THEN
    rALM22_TMR_Discrepancy_Timer_ms := rALM22_TMR_Discrepancy_Timer_ms + rParam_SampleTime_ms;
    IF rALM22_TMR_Discrepancy_Timer_ms >= rALM22_TMR_Discrepancy_Debounce THEN
        IF NOT bALM22_TMR_Discrepancy_Active THEN
            bALM22_TMR_Discrepancy_Acked := FALSE;
        END_IF;
        bALM22_TMR_Discrepancy_Active := TRUE;
        bALM22_TMR_Discrepancy_Latched := TRUE;
    END_IF;
ELSE
    rALM22_TMR_Discrepancy_Timer_ms := 0.0;
    bALM22_TMR_Discrepancy_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM22_TMR_Discrepancy_Acked := TRUE;
    IF NOT bALM22_TMR_Discrepancy_Active THEN
        bALM22_TMR_Discrepancy_Latched := FALSE;
    END_IF;
END_IF;
IF bALM22_TMR_Discrepancy_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM22_TMR_Discrepancy_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM23_MPC_SolverBound --- *)
bALM23_MPC_SolverBound_Raw := NOT bMPC_Feasible;
IF bALM23_MPC_SolverBound_Raw THEN
    rALM23_MPC_SolverBound_Timer_ms := rALM23_MPC_SolverBound_Timer_ms + rParam_SampleTime_ms;
    IF rALM23_MPC_SolverBound_Timer_ms >= rALM23_MPC_SolverBound_Debounce THEN
        IF NOT bALM23_MPC_SolverBound_Active THEN
            bALM23_MPC_SolverBound_Acked := FALSE;
        END_IF;
        bALM23_MPC_SolverBound_Active := TRUE;
        bALM23_MPC_SolverBound_Latched := TRUE;
    END_IF;
ELSE
    rALM23_MPC_SolverBound_Timer_ms := 0.0;
    bALM23_MPC_SolverBound_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM23_MPC_SolverBound_Acked := TRUE;
    IF NOT bALM23_MPC_SolverBound_Active THEN
        bALM23_MPC_SolverBound_Latched := FALSE;
    END_IF;
END_IF;
IF bALM23_MPC_SolverBound_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM23_MPC_SolverBound_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 Tag: ALM24_DecompTimeout --- *)
IF NOT bALM24_DecompTimeout_Active THEN
    bALM24_DecompTimeout_Raw := (rSIF_DecompElapsed_ms) >= rALM24_DecompTimeout_Trip;
ELSE
    bALM24_DecompTimeout_Raw := (rSIF_DecompElapsed_ms) > (rALM24_DecompTimeout_Trip - rALM24_DecompTimeout_Deadband);
END_IF;
IF bALM24_DecompTimeout_Raw THEN
    rALM24_DecompTimeout_Timer_ms := rALM24_DecompTimeout_Timer_ms + rParam_SampleTime_ms;
    IF rALM24_DecompTimeout_Timer_ms >= rALM24_DecompTimeout_Debounce THEN
        IF NOT bALM24_DecompTimeout_Active THEN
            bALM24_DecompTimeout_Acked := FALSE;
        END_IF;
        bALM24_DecompTimeout_Active := TRUE;
        bALM24_DecompTimeout_Latched := TRUE;
    END_IF;
ELSE
    rALM24_DecompTimeout_Timer_ms := 0.0;
    bALM24_DecompTimeout_Active := FALSE;
END_IF;
IF bCmd_AlarmAckAll THEN
    bALM24_DecompTimeout_Acked := TRUE;
    IF NOT bALM24_DecompTimeout_Active THEN
        bALM24_DecompTimeout_Latched := FALSE;
    END_IF;
END_IF;
IF bALM24_DecompTimeout_Active THEN
    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;
    IF iALM24_DecompTimeout_Priority = 1 THEN
        bSts_AnyCriticalAlarm := TRUE;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 / PL e DUAL-CHANNEL SAFETY INTERLOCKS (SIF)  *)
(* ============================================================================ *)
(* --- Cat 4 PL e Dual-Channel Check: SIF1_EStop --- *)
IF bSIF_EStop_Ch1 <> bSIF_EStop_Ch2 THEN
    rSIF1_EStop_DiscTmr_ms := rSIF1_EStop_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF1_EStop_DiscTmr_ms >= 50.0 THEN
        bSIF1_EStop_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF1_EStop_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF1_EStop_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF1_EStop_OK := bSIF_EStop_Ch1 AND bSIF_EStop_Ch2 AND (NOT bSIF1_EStop_DiscFault);

(* --- Cat 4 PL e Dual-Channel Check: SIF2_LightCurtain --- *)
IF bSIF_LightCurtain_Ch1 <> bSIF_LightCurtain_Ch2 THEN
    rSIF2_LightCurtain_DiscTmr_ms := rSIF2_LightCurtain_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF2_LightCurtain_DiscTmr_ms >= 50.0 THEN
        bSIF2_LightCurtain_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF2_LightCurtain_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF2_LightCurtain_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF2_LightCurtain_OK := bSIF_LightCurtain_Ch1 AND bSIF_LightCurtain_Ch2 AND (NOT bSIF2_LightCurtain_DiscFault);

(* --- Cat 4 PL e Dual-Channel Check: SIF3_EnclosureGate --- *)
IF bSIF_EnclosureGate_Ch1 <> bSIF_EnclosureGate_Ch2 THEN
    rSIF3_EnclosureGate_DiscTmr_ms := rSIF3_EnclosureGate_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF3_EnclosureGate_DiscTmr_ms >= 50.0 THEN
        bSIF3_EnclosureGate_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF3_EnclosureGate_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF3_EnclosureGate_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF3_EnclosureGate_OK := bSIF_EnclosureGate_Ch1 AND bSIF_EnclosureGate_Ch2 AND (NOT bSIF3_EnclosureGate_DiscFault);

(* --- Cat 4 PL e Dual-Channel Check: SIF4_DieSlideLock --- *)
IF bSIF_DieSlideLock_Ch1 <> bSIF_DieSlideLock_Ch2 THEN
    rSIF4_DieSlideLock_DiscTmr_ms := rSIF4_DieSlideLock_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF4_DieSlideLock_DiscTmr_ms >= 50.0 THEN
        bSIF4_DieSlideLock_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF4_DieSlideLock_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF4_DieSlideLock_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF4_DieSlideLock_OK := bSIF_DieSlideLock_Ch1 AND bSIF_DieSlideLock_Ch2 AND (NOT bSIF4_DieSlideLock_DiscFault);

(* --- Cat 4 PL e Dual-Channel Check: SIF5_PreFillDecomp --- *)
IF bSIF_PreFillClosed_Ch1 <> bSIF_PreFillClosed_Ch2 THEN
    rSIF5_PreFillDecomp_DiscTmr_ms := rSIF5_PreFillDecomp_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF5_PreFillDecomp_DiscTmr_ms >= 50.0 THEN
        bSIF5_PreFillDecomp_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF5_PreFillDecomp_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF5_PreFillDecomp_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF5_PreFillDecomp_OK := bSIF_PreFillClosed_Ch1 AND bSIF_PreFillClosed_Ch2 AND (NOT bSIF5_PreFillDecomp_DiscFault);

(* --- SIF6: Main Hydraulic Pump Contactor External Device Monitoring (EDM) --- *)
IF bSIF_PumpContactorEDM_Ch1 <> bSIF_PumpContactorEDM_Ch2 THEN
    rSIF6_PumpEDM_DiscTmr_ms := rSIF6_PumpEDM_DiscTmr_ms + rParam_SampleTime_ms;
    IF rSIF6_PumpEDM_DiscTmr_ms >= 50.0 THEN
        bSIF6_PumpEDM_DiscFault := TRUE;
    END_IF;
ELSE
    rSIF6_PumpEDM_DiscTmr_ms := 0.0;
    IF bSIF_ResetSafety THEN
        bSIF6_PumpEDM_DiscFault := FALSE;
    END_IF;
END_IF;
bSIF6_PumpEDM_OK := NOT bSIF6_PumpEDM_DiscFault;

(* --- Pre-Fill Decompression Pressure Decay Proof (< 8.0 bar) --- *)
IF (iPackML_State = 8) OR (iPackML_State = 1) OR (iExec_SubState = 80) THEN
    IF rVal_MainPressVoted_bar > 8.0 THEN
        rSIF_DecompElapsed_ms := rSIF_DecompElapsed_ms + rParam_SampleTime_ms;
    ELSE
        rSIF_DecompElapsed_ms := 0.0;
    END_IF;
ELSE
    rSIF_DecompElapsed_ms := 0.0;
END_IF;
bSIF_DecompProvenSafe := (rVal_MainPressVoted_bar <= 8.0) AND (rPreFillPilotPress_bar <= 2.5);

(* --- Master Cat 4 PL e Safety Latch & STO / Dump Valve Actuation --- *)
IF (NOT bSIF1_EStop_OK) OR (NOT bSIF2_LightCurtain_OK) OR (NOT bSIF3_EnclosureGate_OK) OR (NOT bSIF4_DieSlideLock_OK) OR (NOT bSIF6_PumpEDM_OK) OR bALM16_AmbientO2_LL_Active THEN
    bSIF_SafetyLatchTrip := TRUE;
ELSIF bSIF_ResetSafety AND bSIF1_EStop_OK AND bSIF2_LightCurtain_OK AND bSIF3_EnclosureGate_OK AND bSIF4_DieSlideLock_OK AND bSIF6_PumpEDM_OK AND (NOT bALM16_AmbientO2_LL_Active) THEN
    bSIF_SafetyLatchTrip := FALSE;
END_IF;

bSIF_GlobalSafePermissive := NOT bSIF_SafetyLatchTrip;
bSts_SafetyHealthy := bSIF_GlobalSafePermissive;
bOut_SafeTorqueOff_En := bSIF_GlobalSafePermissive;
bOut_SafetyDumpValve_En := bSIF_GlobalSafePermissive;

(* ============================================================================ *)
(* PHASE 7: ROLLING 50-BILLET SPC Cpk & 32-BIT BIT-PACKED TELEMETRY REGISTERS   *)
(* ============================================================================ *)
(* --- 7.1 Rolling 50-Billet Circular Buffer Capture & Cpk Computation --- *)
IF (iPackML_State = 16) AND (iPackML_PrevState <> 16) THEN
    arrSPC_ExitTemp_degC[iSPC_WritePtr] := rCycle_MeanExitTemp_degC;
    arrSPC_BreakPress_bar[iSPC_WritePtr] := rCycle_PeakBreakPress_bar;
    arrSPC_RamSpeed_mm_s[iSPC_WritePtr] := rCycle_MeanRamSpeed_mm_s;
    arrSPC_ButtLen_mm[iSPC_WritePtr] := rCycle_FinalButtLen_mm;
    iSPC_WritePtr := iSPC_WritePtr + 1;
    IF iSPC_WritePtr > 50 THEN iSPC_WritePtr := 1; END_IF;
    IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;

    (* Compute Rolling Means Across 50-Billet Window *)
    rSPC_ExitTemp_Mean := 0.0;
    rSPC_BreakPress_Mean := 0.0;
    rSPC_RamSpeed_Mean := 0.0;
    rSPC_ButtLen_Mean := 0.0;
    FOR iIdx := 1 TO 50 DO
        rSPC_ExitTemp_Mean := rSPC_ExitTemp_Mean + arrSPC_ExitTemp_degC[iIdx];
        rSPC_BreakPress_Mean := rSPC_BreakPress_Mean + arrSPC_BreakPress_bar[iIdx];
        rSPC_RamSpeed_Mean := rSPC_RamSpeed_Mean + arrSPC_RamSpeed_mm_s[iIdx];
        rSPC_ButtLen_Mean := rSPC_ButtLen_Mean + arrSPC_ButtLen_mm[iIdx];
    END_FOR;
    rSPC_ExitTemp_Mean := rSPC_ExitTemp_Mean / 50.0;
    rSPC_BreakPress_Mean := rSPC_BreakPress_Mean / 50.0;
    rSPC_RamSpeed_Mean := rSPC_RamSpeed_Mean / 50.0;
    rSPC_ButtLen_Mean := rSPC_ButtLen_Mean / 50.0;

    (* Compute Sample Standard Deviations & Process Capability Indices Cpk *)
    rSPC_ExitTemp_Sigma := 0.0;
    rSPC_BreakPress_Sigma := 0.0;
    rSPC_RamSpeed_Sigma := 0.0;
    rSPC_ButtLen_Sigma := 0.0;
    FOR iIdx := 1 TO 50 DO
        rSPC_ExitTemp_Sigma := rSPC_ExitTemp_Sigma + (arrSPC_ExitTemp_degC[iIdx] - rSPC_ExitTemp_Mean) * (arrSPC_ExitTemp_degC[iIdx] - rSPC_ExitTemp_Mean);
        rSPC_BreakPress_Sigma := rSPC_BreakPress_Sigma + (arrSPC_BreakPress_bar[iIdx] - rSPC_BreakPress_Mean) * (arrSPC_BreakPress_bar[iIdx] - rSPC_BreakPress_Mean);
        rSPC_RamSpeed_Sigma := rSPC_RamSpeed_Sigma + (arrSPC_RamSpeed_mm_s[iIdx] - rSPC_RamSpeed_Mean) * (arrSPC_RamSpeed_mm_s[iIdx] - rSPC_RamSpeed_Mean);
        rSPC_ButtLen_Sigma := rSPC_ButtLen_Sigma + (arrSPC_ButtLen_mm[iIdx] - rSPC_ButtLen_Mean) * (arrSPC_ButtLen_mm[iIdx] - rSPC_ButtLen_Mean);
    END_FOR;
    rSPC_ExitTemp_Sigma := SQRT(MAX(rSPC_ExitTemp_Sigma / 49.0, 0.0001));
    rSPC_BreakPress_Sigma := SQRT(MAX(rSPC_BreakPress_Sigma / 49.0, 0.0001));
    rSPC_RamSpeed_Sigma := SQRT(MAX(rSPC_RamSpeed_Sigma / 49.0, 0.0001));
    rSPC_ButtLen_Sigma := SQRT(MAX(rSPC_ButtLen_Sigma / 49.0, 0.0001));

    rSts_SPC_ExitTemp_Cpk := MIN((rSPC_ExitTemp_USL - rSPC_ExitTemp_Mean) / (3.0 * rSPC_ExitTemp_Sigma), (rSPC_ExitTemp_Mean - rSPC_ExitTemp_LSL) / (3.0 * rSPC_ExitTemp_Sigma));
    rSts_SPC_BreakPress_Cpk := MIN((rSPC_BreakPress_USL - rSPC_BreakPress_Mean) / (3.0 * rSPC_BreakPress_Sigma), (rSPC_BreakPress_Mean - rSPC_BreakPress_LSL) / (3.0 * rSPC_BreakPress_Sigma));
END_IF;

(* --- 7.2 32-Bit Packed Industrial Telemetry Registers --- *)
dwTelemetry_StatusWord := 16#00000000;
IF bInitialized THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000001; END_IF;
IF bSts_SafetyHealthy THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000002; END_IF;
IF iPackML_State = 6 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000004; END_IF;
IF iPackML_State = 4 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000008; END_IF;
IF iPackML_State = 2 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000010; END_IF;
IF iPackML_State = 9 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000020; END_IF;
IF bMode_IsothermalMPC THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000040; END_IF;
IF bMode_DryCycleTest THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000080; END_IF;
IF bOut_ContainerSealCmd THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000100; END_IF;
IF bOut_PreFillMainOpen THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000200; END_IF;
IF bOut_ButtShearCmd THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000400; END_IF;
IF bSIF_DecompProvenSafe THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000800; END_IF;
IF bSts_AnyCriticalAlarm THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00001000; END_IF;
IF bMPC_Feasible THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00002000; END_IF;

dwTelemetry_AlarmWord := 16#00000000;
IF bALM01_MainPress_HH_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000001; END_IF;
IF bALM02_MainPress_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000002; END_IF;
IF bALM03_ExitTemp_HH_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000004; END_IF;
IF bALM04_ExitTemp_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000008; END_IF;
IF bALM05_ExitTemp_L_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000010; END_IF;
IF bALM06_ExitTemp_LL_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000020; END_IF;
IF bALM07_ContZ1Temp_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000040; END_IF;
IF bALM08_ContZ1Temp_L_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000080; END_IF;
IF bALM09_ContZ2Temp_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000100; END_IF;
IF bALM10_ContZ3Temp_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000200; END_IF;
IF bALM11_ContZ4Temp_HH_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000400; END_IF;
IF bALM12_ContZ4Temp_LL_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00000800; END_IF;
IF bALM13_OilTemp_HH_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00001000; END_IF;
IF bALM14_OilTemp_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00002000; END_IF;
IF bALM15_N2HeaderPress_L_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00004000; END_IF;
IF bALM16_AmbientO2_LL_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00008000; END_IF;
IF bALM17_ContSealPress_L_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00010000; END_IF;
IF bALM18_PyroEmissQual_L_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00020000; END_IF;
IF bALM19_RamSpeedDev_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00040000; END_IF;
IF bALM20_PullerSyncErr_H_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00080000; END_IF;
IF bALM21_DieBolsterTemp_HH_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00100000; END_IF;
IF bALM22_TMR_Discrepancy_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00200000; END_IF;
IF bALM23_MPC_SolverBound_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00400000; END_IF;
IF bALM24_DecompTimeout_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR 16#00800000; END_IF;

dwTelemetry_SafetyWord := 16#00000000;
IF bSIF1_EStop_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000001; END_IF;
IF bSIF2_LightCurtain_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000002; END_IF;
IF bSIF3_EnclosureGate_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000004; END_IF;
IF bSIF4_DieSlideLock_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000008; END_IF;
IF bSIF5_PreFillDecomp_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000010; END_IF;
IF bSIF6_PumpEDM_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000020; END_IF;
IF bSIF1_EStop_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000100; END_IF;
IF bSIF2_LightCurtain_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000200; END_IF;
IF bSIF3_EnclosureGate_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000400; END_IF;
IF bSIF4_DieSlideLock_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000800; END_IF;
IF bSIF5_PreFillDecomp_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00001000; END_IF;
IF bSIF6_PumpEDM_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00002000; END_IF;
IF bSIF_SafetyLatchTrip THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00010000; END_IF;
IF bOut_SafeTorqueOff_En THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00020000; END_IF;
IF bOut_SafetyDumpValve_En THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00040000; END_IF;

dwTelemetry_TMRDiagWord := 16#00000000;
IF bT1_RamPos_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000001; END_IF;
IF bT1_RamPos_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000002; END_IF;
IF bT1_RamPos_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000004; END_IF;
IF bT1_RamPos_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000008; END_IF;
IF bT2_MainPress_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000010; END_IF;
IF bT2_MainPress_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000020; END_IF;
IF bT2_MainPress_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000040; END_IF;
IF bT2_MainPress_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000080; END_IF;
IF bT3_ExitPyro_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000100; END_IF;
IF bT3_ExitPyro_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000200; END_IF;
IF bT3_ExitPyro_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000400; END_IF;
IF bT3_ExitPyro_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00000800; END_IF;
IF bT4_ContZ4_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00001000; END_IF;
IF bT4_ContZ4_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00002000; END_IF;
IF bT4_ContZ4_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00004000; END_IF;
IF bT4_ContZ4_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00008000; END_IF;
IF bT5_N2Flow_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00010000; END_IF;
IF bT5_N2Flow_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00020000; END_IF;
IF bT5_N2Flow_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00040000; END_IF;
IF bT5_N2Flow_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00080000; END_IF;
IF bT6_OilTemp_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00100000; END_IF;
IF bT6_OilTemp_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00200000; END_IF;
IF bT6_OilTemp_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00400000; END_IF;
IF bT6_OilTemp_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#00800000; END_IF;

dwTelemetry_ThermalWord := 16#00000000;
IF rOut_ContZ1HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000001; END_IF;
IF rOut_ContZ2HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000002; END_IF;
IF rOut_ContZ3HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000004; END_IF;
IF rOut_ContZ4HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000008; END_IF;
IF rOut_N2DieCoolingValve_pct > 2.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000010; END_IF;
IF rVal_ExitTempVoted_degC > (rSP_ExitTemp_degC + 3.0) THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000020; END_IF;
IF rVal_ExitTempVoted_degC < (rSP_ExitTemp_degC - 3.0) THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000040; END_IF;

dwTelemetry_HydraulicWord := 16#00000000;
IF rOut_MainRamValve_pct > 1.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000001; END_IF;
IF rOut_MainRamValve_pct < -1.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000002; END_IF;
IF rVal_MainPressVoted_bar >= 280.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000004; END_IF;
IF rOut_PreFillDecomp_pct > 10.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000008; END_IF;
IF iExec_SubState = 60 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000010; END_IF;

END_FUNCTION_BLOCK
