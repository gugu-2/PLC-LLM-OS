# part1_header_vars.py
"""
Generates Part 1 of FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam:
- Header comment block
- VAR_INPUT (42 strongly typed physical inputs with bracketed units)
- VAR_OUTPUT (34 strongly typed outputs with bracketed units)
- VAR (8x8 state-space matrices, N=8 MPC arrays, 6-triad 2oo3 TMR variables,
  4-zone container induction thermal loops, N2 cooling, 17-state PackML FSM,
  24-tag ISA-18.2 alarm matrix, Cat 4 PL e SIF variables, 50-billet SPC buffers,
  and 32-bit telemetry working words).
"""

def build_part1() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam")
    a("(* ============================================================================ *)")
    a("(* ASSET        : 3,500-Ton (35,000 kN) Direct Aluminum Extrusion Press         *)")
    a("(* CONTROL ARCH : Dynamic Isothermal Ram Speed MPC + 8x8 State-Space Observer   *)")
    a("(* SUBSYSTEMS   : 315-bar Main Hydraulic Ram, 4-Zone 450 deg C Container,       *)")
    a("(*                Multi-Wavelength Exit Pyrometer, LN2 Die Cooling Injection,   *)")
    a("(*                Cat 4 PL e Safety Enclosure & Pre-Fill Decompression SIF      *)")
    a("(* STANDARDS    : IEC 61131-3, ISA-TR88.00.02 (PackML), ANSI/ISA-18.2,          *)")
    a("(*                ISO 13849-1 Cat 4 PL e, IEC 61508 2oo3 TMR Architecture       *)")
    a("(* ============================================================================ *)")
    a("")

    # -------------------------------------------------------------------------
    # VAR_INPUT
    # -------------------------------------------------------------------------
    a("VAR_INPUT")
    a("    (* --- Operator & Supervisory PackML Commands --- *)")
    a("    bCmd_Start                  : BOOL := FALSE;      (* PackML Start Cycle Request [bool] *)")
    a("    bCmd_Stop                   : BOOL := FALSE;      (* PackML Controlled Stop Request [bool] *)")
    a("    bCmd_Hold                   : BOOL := FALSE;      (* PackML Hold Cycle Request [bool] *)")
    a("    bCmd_Unhold                 : BOOL := FALSE;      (* PackML Unhold Resume Request [bool] *)")
    a("    bCmd_Suspend                : BOOL := FALSE;      (* PackML Upstream/Downstream Suspend [bool] *)")
    a("    bCmd_Unsuspend              : BOOL := FALSE;      (* PackML Unsuspend Request [bool] *)")
    a("    bCmd_Reset                  : BOOL := FALSE;      (* PackML Fault & State Reset [bool] *)")
    a("    bCmd_Abort                  : BOOL := FALSE;      (* PackML Immediate Abort Command [bool] *)")
    a("    bCmd_Clear                  : BOOL := FALSE;      (* PackML Clear Aborted State [bool] *)")
    a("    bMode_IsothermalMPC         : BOOL := TRUE;       (* Enable Receding-Horizon Isothermal MPC [bool] *)")
    a("    bMode_DryCycleTest          : BOOL := FALSE;      (* Dry Cycle Without Billet Load [bool] *)")
    a("    bCmd_AlarmAckAll            : BOOL := FALSE;      (* ISA-18.2 Operator Acknowledge All [bool] *)")
    a("    bCmd_BilletLoaded           : BOOL := FALSE;      (* Billet Loader Handshake In-Position [bool] *)")
    a("    bCmd_PullerReady            : BOOL := TRUE;       (* Runout Table Double-Puller Ready [bool] *)")
    a("")
    a("    (* --- Billet & Die Recipe Metallurgy Parameters --- *)")
    a("    iAlloyCode                  : INT := 6061;        (* Aluminum Alloy Grade Code 6061/6082/7075 [id] *)")
    a("    rSP_ExitTemp_degC           : REAL := 515.0;      (* Target Isothermal Profile Exit Temperature [deg C] *)")
    a("    rSP_RamSpeedBase_mm_s       : REAL := 12.5;       (* Nominal Extrusion Ram Speed Setpoint [mm/s] *)")
    a("    rSP_MaxRamPressure_bar      : REAL := 315.0;      (* Main Cylinder Maximum Allowed Pressure [bar] *)")
    a("    rSP_ContainerZone1_degC     : REAL := 445.0;      (* Container Zone 1 Rear Setpoint [deg C] *)")
    a("    rSP_ContainerZone2_degC     : REAL := 450.0;      (* Container Zone 2 Mid-Rear Setpoint [deg C] *)")
    a("    rSP_ContainerZone3_degC     : REAL := 452.0;      (* Container Zone 3 Mid-Front Setpoint [deg C] *)")
    a("    rSP_ContainerZone4_degC     : REAL := 455.0;      (* Container Zone 4 Die-End Setpoint [deg C] *)")
    a("    rSP_N2FlowNominal_kg_min    : REAL := 4.5;        (* Liquid Nitrogen Die Cooling Base Flow [kg/min] *)")
    a("    rParam_BilletLength_mm      : REAL := 1050.0;     (* Initial Heated Billet Length [mm] *)")
    a("    rParam_BilletDiam_mm        : REAL := 254.0;      (* Nominal Billet Diameter 10-inch [mm] *)")
    a("    rParam_BilletFrontTemp_degC : REAL := 482.0;      (* Induction Furnace Billet Nose Temp [deg C] *)")
    a("    rParam_BilletRearTemp_degC  : REAL := 438.0;      (* Induction Furnace Billet Tail Taper Temp [deg C] *)")
    a("    rParam_ExtrusionRatio       : REAL := 38.5;       (* Die Reduction Ratio A_container / A_profile [-] *)")
    a("    rParam_ButtTarget_mm        : REAL := 28.0;       (* Target Discard Butt Thickness [mm] *)")
    a("    rParam_FlowStressK0_MPa     : REAL := 48.0;       (* Constitutive Flow Stress Pre-Factor [MPa] *)")
    a("    rParam_SampleTime_ms        : REAL := 20.0;       (* Deterministic PLC Scan Period [ms] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 1: Main Ram Linear Position Transducers [mm] --- *)")
    a("    rRamPos_ChA_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch A [mm] *)")
    a("    rRamPos_ChB_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch B [mm] *)")
    a("    rRamPos_ChC_mm              : REAL := 0.0;        (* Ram Magnetostrictive Sensor Ch C [mm] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 2: Main Hydraulic Cylinder Pressure Transducers [bar] --- *)")
    a("    rMainPress_ChA_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch A [bar] *)")
    a("    rMainPress_ChB_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch B [bar] *)")
    a("    rMainPress_ChC_bar          : REAL := 0.0;        (* Main Ram Hydraulic Pressure Ch C [bar] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 3: Non-Contact Multi-Wavelength Optical Exit Pyrometers [deg C] --- *)")
    a("    rExitPyro_ChA_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch A [deg C] *)")
    a("    rExitPyro_ChB_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch B [deg C] *)")
    a("    rExitPyro_ChC_degC          : REAL := 515.0;      (* Ratio Optical Pyrometer Ch C [deg C] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 4: Container Zone 4 Die-End Thermal Sensors [deg C] --- *)")
    a("    rContZ4Temp_ChA_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch A [deg C] *)")
    a("    rContZ4Temp_ChB_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch B [deg C] *)")
    a("    rContZ4Temp_ChC_degC        : REAL := 455.0;      (* Container Zone 4 Thermocouple Ch C [deg C] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 5: Cryogenic LN2 Die Cooling Mass Flow Sensors [kg/min] --- *)")
    a("    rN2Flow_ChA_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch A [kg/min] *)")
    a("    rN2Flow_ChB_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch B [kg/min] *)")
    a("    rN2Flow_ChC_kg_min          : REAL := 0.0;        (* LN2 Coriolis Flow Meter Ch C [kg/min] *)")
    a("")
    a("    (* --- 2oo3 TMR Triad 6: Hydraulic Reservoir Bulk Oil Temperature [deg C] --- *)")
    a("    rOilTemp_ChA_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch A [deg C] *)")
    a("    rOilTemp_ChB_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch B [deg C] *)")
    a("    rOilTemp_ChC_degC           : REAL := 42.0;       (* Hydraulic Tank RTD Ch C [deg C] *)")
    a("")
    a("    (* --- Additional Process Feedback Sensors --- *)")
    a("    rContZ1Temp_degC            : REAL := 445.0;      (* Container Zone 1 Rear Liner Temp [deg C] *)")
    a("    rContZ2Temp_degC            : REAL := 450.0;      (* Container Zone 2 Mid-Rear Liner Temp [deg C] *)")
    a("    rContZ3Temp_degC            : REAL := 452.0;      (* Container Zone 3 Mid-Front Liner Temp [deg C] *)")
    a("    rSideCylPress_bar           : REAL := 25.0;       (* Side Advance/Return Cylinders Pressure [bar] *)")
    a("    rContSealPress_bar          : REAL := 210.0;      (* Container Sealing Cylinder Pressure [bar] *)")
    a("    rPreFillPilotPress_bar      : REAL := 12.0;       (* Pre-Fill Valve Pilot Line Pressure [bar] *)")
    a("    rDieBolsterTemp_degC        : REAL := 440.0;      (* Die Stack / Bolster Core Temperature [deg C] *)")
    a("    rPullerForce_kN             : REAL := 4.2;        (* Runout Table Puller Actual Tension [kN] *)")
    a("    rPullerSpeed_m_min          : REAL := 28.8;       (* Runout Table Puller Linear Speed [m/min] *)")
    a("    rPyroEmissivityQual_pct     : REAL := 96.5;       (* Multi-Wavelength Pyrometer Signal Quality [%] *)")
    a("    rN2SupplyPress_bar          : REAL := 8.5;        (* Cryogenic LN2 Header Pressure [bar] *)")
    a("    rAmbientO2_pct              : REAL := 20.9;       (* Press Pit Oxygen Concentration [%] *)")
    a("")
    a("    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Inputs --- *)")
    a("    bSIF_EStop_Ch1              : BOOL := TRUE;       (* Dual-Channel E-Stop Loop Ch1 NC [bool] *)")
    a("    bSIF_EStop_Ch2              : BOOL := TRUE;       (* Dual-Channel E-Stop Loop Ch2 NC [bool] *)")
    a("    bSIF_LightCurtain_Ch1       : BOOL := TRUE;       (* Front Loader Safety Light Curtain Ch1 [bool] *)")
    a("    bSIF_LightCurtain_Ch2       : BOOL := TRUE;       (* Front Loader Safety Light Curtain Ch2 [bool] *)")
    a("    bSIF_EnclosureGate_Ch1      : BOOL := TRUE;       (* Press Perimeter Safety Gate Ch1 [bool] *)")
    a("    bSIF_EnclosureGate_Ch2      : BOOL := TRUE;       (* Press Perimeter Safety Gate Ch2 [bool] *)")
    a("    bSIF_DieSlideLock_Ch1       : BOOL := TRUE;       (* Die Slide Mechanical Lock Sensor Ch1 [bool] *)")
    a("    bSIF_DieSlideLock_Ch2       : BOOL := TRUE;       (* Die Slide Mechanical Lock Sensor Ch2 [bool] *)")
    a("    bSIF_PreFillClosed_Ch1      : BOOL := TRUE;       (* Pre-Fill Valve Proven Closed Ch1 [bool] *)")
    a("    bSIF_PreFillClosed_Ch2      : BOOL := TRUE;       (* Pre-Fill Valve Proven Closed Ch2 [bool] *)")
    a("    bSIF_PumpContactorEDM_Ch1   : BOOL := FALSE;      (* Main Pump Safety Contactor EDM Ch1 [bool] *)")
    a("    bSIF_PumpContactorEDM_Ch2   : BOOL := FALSE;      (* Main Pump Safety Contactor EDM Ch2 [bool] *)")
    a("    bSIF_ResetSafety            : BOOL := FALSE;      (* Momentary Safety Relay Reset Pushbutton [bool] *)")
    a("END_VAR")
    a("")

    # -------------------------------------------------------------------------
    # VAR_OUTPUT
    # -------------------------------------------------------------------------
    a("VAR_OUTPUT")
    a("    (* --- Primary Hydraulic & Thermal Actuator Commands --- *)")
    a("    rOut_MainRamValve_pct       : REAL := 0.0;        (* Main Ram Servo-Proportional Valve Command [%] *)")
    a("    rOut_MainPumpSwash_pct      : REAL := 0.0;        (* Axial-Piston Pump Array Swashplate Angle [%] *)")
    a("    rOut_PropReliefSet_bar      : REAL := 315.0;      (* Proportional Main Relief Pressure Limit [bar] *)")
    a("    rOut_PreFillDecomp_pct      : REAL := 0.0;        (* Pre-Fill Decompression Proportional Valve [%] *)")
    a("    bOut_PreFillMainOpen        : BOOL := FALSE;      (* Main Pre-Fill Cartridge Solenoid Open [bool] *)")
    a("    bOut_ContainerSealCmd       : BOOL := FALSE;      (* Container Hydraulic Lock & Seal Command [bool] *)")
    a("    bOut_ButtShearCmd           : BOOL := FALSE;      (* Hydraulic Butt Shear Blade Down Command [bool] *)")
    a("    rOut_ContZ1HeatPower_pct    : REAL := 0.0;        (* Container Zone 1 Induction SSR Power [%] *)")
    a("    rOut_ContZ2HeatPower_pct    : REAL := 0.0;        (* Container Zone 2 Induction SSR Power [%] *)")
    a("    rOut_ContZ3HeatPower_pct    : REAL := 0.0;        (* Container Zone 3 Induction SSR Power [%] *)")
    a("    rOut_ContZ4HeatPower_pct    : REAL := 0.0;        (* Container Zone 4 Induction SSR Power [%] *)")
    a("    rOut_N2DieCoolingValve_pct  : REAL := 0.0;        (* Cryogenic LN2 Proportional Injection Valve [%] *)")
    a("    rOut_PullerSpeedRef_m_min   : REAL := 0.0;        (* Synchronized Profile Exit Puller Speed Ref [m/min] *)")
    a("    rOut_PullerTensionRef_kN    : REAL := 0.0;        (* Puller Constant Tension Feedforward Ref [kN] *)")
    a("    bOut_SafeTorqueOff_En       : BOOL := FALSE;      (* Cat 4 PL e Hydraulic Pump STO Enable [bool] *)")
    a("    bOut_SafetyDumpValve_En     : BOOL := FALSE;      (* Cat 4 PL e Dual-Redundant Dump Valve Enable [bool] *)")
    a("")
    a("    (* --- Process Observers & Voted Measurements --- *)")
    a("    rVal_RamPosVoted_mm         : REAL := 0.0;        (* 2oo3 Voted Main Ram Position [mm] *)")
    a("    rVal_RamSpeedEst_mm_s       : REAL := 0.0;        (* State-Space Observed Ram Speed [mm/s] *)")
    a("    rVal_MainPressVoted_bar     : REAL := 0.0;        (* 2oo3 Voted Main Cylinder Pressure [bar] *)")
    a("    rVal_MainThrust_kN          : REAL := 0.0;        (* Computed Hydraulic Extrusion Force [kN] *)")
    a("    rVal_ExitTempVoted_degC     : REAL := 515.0;      (* 2oo3 Voted Profile Exit Pyrometer Temp [deg C] *)")
    a("    rVal_DeformZoneTemp_degC    : REAL := 490.0;      (* Observer Estimated Die Deformation Temp [deg C] *)")
    a("    rVal_AdiabaticHeat_kW       : REAL := 0.0;        (* Estimated Plastic Work & Shear Heat Rate [kW] *)")
    a("    rVal_ProfileSpeed_m_min     : REAL := 0.0;        (* Predicted Profile Exit Velocity [m/min] *)")
    a("    rVal_MPC_CostJ              : REAL := 0.0;        (* Receding-Horizon MPC Optimal Objective J [-] *)")
    a("    rVal_ThermalEnergy_kJ       : REAL := 0.0;        (* Cumulative Billet Extrusion Work [kJ] *)")
    a("")
    a("    (* --- PackML, Safety, Alarm & SPC Status Outputs --- *)")
    a("    iSts_PackMLState            : INT := 2;           (* Current ISA-TR88 PackML State Code [id] *)")
    a("    iSts_ExecutePhase           : INT := 0;           (* Current 10-Stage Extrusion Sub-Phase [id] *)")
    a("    bSts_SafetyHealthy          : BOOL := FALSE;      (* ISO 13849-1 Cat 4 PL e Safety Chain Healthy [bool] *)")
    a("    bSts_AnyCriticalAlarm       : BOOL := FALSE;      (* ISA-18.2 Priority 1 Critical Alarm Active [bool] *)")
    a("    iSts_ActiveAlarmCount       : INT := 0;           (* Total Active ISA-18.2 Process Alarms [cnt] *)")
    a("    rSts_SPC_ExitTemp_Cpk       : REAL := 1.67;       (* Rolling 50-Billet Exit Temp Cpk Index [-] *)")
    a("    rSts_SPC_BreakPress_Cpk     : REAL := 1.50;       (* Rolling 50-Billet Breakthrough Pressure Cpk [-] *)")
    a("    dwTelemetry_StatusWord      : DWORD := 16#0;      (* 32-bit Packed Press Operational Status [hex] *)")
    a("    dwTelemetry_AlarmWord       : DWORD := 16#0;      (* 32-bit Packed ISA-18.2 Alarm Matrix [hex] *)")
    a("    dwTelemetry_SafetyWord      : DWORD := 16#0;      (* 32-bit Packed Cat 4 PL e SIF Diagnostics [hex] *)")
    a("    dwTelemetry_TMRDiagWord     : DWORD := 16#0;      (* 32-bit Packed 2oo3 TMR Channel Health [hex] *)")
    a("    dwTelemetry_ThermalWord     : DWORD := 16#0;      (* 32-bit Packed Container & LN2 Thermal Status [hex] *)")
    a("    dwTelemetry_HydraulicWord   : DWORD := 16#0;      (* 32-bit Packed Hydraulic & MPC Solver Status [hex] *)")
    a("END_VAR")
    a("")

    # -------------------------------------------------------------------------
    # VAR (Internal Cyber-Physical Variables)
    # -------------------------------------------------------------------------
    a("VAR")
    a("    (* --- Initialization & Scan Timing --- *)")
    a("    bInitialized                : BOOL := FALSE;      (* One-Shot Matrix & Buffer Init Flag [bool] *)")
    a("    rTs_sec                     : REAL := 0.020;      (* Discrete Control Scan Period [s] *)")
    a("    diScanCounter               : DINT := 0;          (* Monotonic PLC Execution Counter [cnt] *)")
    a("    iIdx                        : INT := 0;           (* Generic Loop Index i [-] *)")
    a("    jIdx                        : INT := 0;           (* Generic Loop Index j [-] *)")
    a("    kIdx                        : INT := 0;           (* Generic Loop Index k [-] *)")
    a("    rTempCalc                   : REAL := 0.0;        (* Scratchpad Floating-Point Register [-] *)")
    a("    rRamPosPrev_mm              : REAL := 0.0;        (* Previous Scan Ram Position [mm] *)")
    a("    rRamSpeedRaw_mm_s           : REAL := 0.0;        (* Finite-Difference Ram Velocity [mm/s] *)")
    a("    rRamArea_m2                 : REAL := 1.1111;     (* Main Cylinder Bore Area (3500T @ 315 bar) [m2] *)")
    a("    rContArea_m2                : REAL := 0.053913;   (* Container Bore Cross-Section (262 mm) [m2] *)")
    a("")

    # 6 TMR Triads
    triads = [
        ("T1_RamPos", "mm", "2.5"),
        ("T2_MainPress", "bar", "4.0"),
        ("T3_ExitPyro", "deg C", "4.5"),
        ("T4_ContZ4", "deg C", "3.5"),
        ("T5_N2Flow", "kg/min", "0.35"),
        ("T6_OilTemp", "deg C", "2.0"),
    ]
    a("    (* --- 2oo3 Triple Modular Redundancy (TMR) Voting Structures (6 Triads) --- *)")
    for tname, unit, tol in triads:
        a(f"    r{tname}_ChA_Val            : REAL := 0.0;        (* {tname} Channel A Latched [{unit}] *)")
        a(f"    r{tname}_ChB_Val            : REAL := 0.0;        (* {tname} Channel B Latched [{unit}] *)")
        a(f"    r{tname}_ChC_Val            : REAL := 0.0;        (* {tname} Channel C Latched [{unit}] *)")
        a(f"    r{tname}_Voted              : REAL := 0.0;        (* {tname} Final Voted Output [{unit}] *)")
        a(f"    r{tname}_PrevVoted          : REAL := 0.0;        (* {tname} Previous Cycle Output [{unit}] *)")
        a(f"    r{tname}_Tol                : REAL := {tol};      (* {tname} Discrepancy Tolerance [{unit}] *)")
        a(f"    b{tname}_ChA_OOR            : BOOL := FALSE;      (* {tname} Channel A Out-of-Range [bool] *)")
        a(f"    b{tname}_ChB_OOR            : BOOL := FALSE;      (* {tname} Channel B Out-of-Range [bool] *)")
        a(f"    b{tname}_ChC_OOR            : BOOL := FALSE;      (* {tname} Channel C Out-of-Range [bool] *)")
        a(f"    b{tname}_Disc_AB            : BOOL := FALSE;      (* {tname} Discrepancy A-B Active [bool] *)")
        a(f"    b{tname}_Disc_BC            : BOOL := FALSE;      (* {tname} Discrepancy B-C Active [bool] *)")
        a(f"    b{tname}_Disc_AC            : BOOL := FALSE;      (* {tname} Discrepancy A-C Active [bool] *)")
        a(f"    b{tname}_ChA_Fault          : BOOL := FALSE;      (* {tname} Channel A Latched Fault [bool] *)")
        a(f"    b{tname}_ChB_Fault          : BOOL := FALSE;      (* {tname} Channel B Latched Fault [bool] *)")
        a(f"    b{tname}_ChC_Fault          : BOOL := FALSE;      (* {tname} Channel C Latched Fault [bool] *)")
        a(f"    b{tname}_Degraded_1oo2      : BOOL := FALSE;      (* {tname} Bumpless 1oo2 Degraded Mode [bool] *)")
        a(f"    b{tname}_TotalLoss_0oo3     : BOOL := FALSE;      (* {tname} Complete Triad Loss [bool] *)")
        a(f"    r{tname}_BumpOffset         : REAL := 0.0;        (* {tname} Bumpless Transfer Decay Offset [{unit}] *)")
        a(f"    i{tname}_DiscAB_Tmr_ms      : REAL := 0.0;        (* {tname} A-B Discrepancy Timer [ms] *)")
        a(f"    i{tname}_DiscBC_Tmr_ms      : REAL := 0.0;        (* {tname} B-C Discrepancy Timer [ms] *)")
        a(f"    i{tname}_DiscAC_Tmr_ms      : REAL := 0.0;        (* {tname} A-C Discrepancy Timer [ms] *)")
        a(f"    i{tname}_QualityCode        : INT := 3;           (* {tname} Redundancy Grade 3/2/1/0 [-] *)")
    a("")

    # 8x8 Discrete State-Space Matrices & Observer Vectors
    a("    (* --- 8x8 Discrete State-Space Matrices (A, B, C, D, L) & Physics Observer --- *)")
    a("    (* States x[1..8]: 1=RamPos[mm], 2=RamVel[mm/s], 3=MainPress[bar], 4=DeformTemp[deg C], *)")
    a("    (*                 5=ExitTemp[deg C], 6=ContZ12Temp[deg C], 7=ContZ34Temp[deg C], 8=AdiabaticLoad[kW] *)")
    a("    (* Inputs u[1..6]: 1=RamValve[%], 2=ReliefTrim[bar], 3=HeatZ12[%], 4=HeatZ34[%], 5=N2Valve[%], 6=PullerTrim[kN] *)")
    a("    A_mat                       : ARRAY[1..8, 1..8] OF REAL;")
    a("    B_mat                       : ARRAY[1..8, 1..6] OF REAL;")
    a("    C_mat                       : ARRAY[1..8, 1..8] OF REAL;")
    a("    D_mat                       : ARRAY[1..8, 1..6] OF REAL;")
    a("    L_obs                       : ARRAY[1..8, 1..8] OF REAL;")
    a("    x_hat                       : ARRAY[1..8] OF REAL; (* Current Estimated State Vector [-] *)")
    a("    x_next                      : ARRAY[1..8] OF REAL; (* Propagated Next-Step State Vector [-] *)")
    a("    x_ref                       : ARRAY[1..8] OF REAL; (* Dynamic Reference Target Vector [-] *)")
    a("    u_curr                      : ARRAY[1..6] OF REAL; (* Applied Control Action Vector [-] *)")
    a("    u_prev                      : ARRAY[1..6] OF REAL; (* Previous Scan Control Vector [-] *)")
    a("    y_meas                      : ARRAY[1..8] OF REAL; (* Measured Plant Output Vector [-] *)")
    a("    y_hat                       : ARRAY[1..8] OF REAL; (* Predicted Output Vector C*x + D*u [-] *)")
    a("    y_innov                     : ARRAY[1..8] OF REAL; (* Observer Innovation Residual y - y_hat [-] *)")
    a("")
    a("    (* --- First-Principles Billet Deformation & Adiabatic Heating Observer Variables --- *)")
    a("    rObs_RemBilletLen_mm        : REAL := 1050.0;     (* Instantaneous Remaining Billet Length [mm] *)")
    a("    rObs_StrainRate_1_s         : REAL := 0.0;        (* Effective Mean Deformation Strain Rate [1/s] *)")
    a("    rObs_FlowStress_MPa         : REAL := 48.0;       (* Zener-Hollomon Flow Stress Estimate [MPa] *)")
    a("    rObs_PlasticWork_kW         : REAL := 0.0;        (* Plastic Deformation Power Wp [kW] *)")
    a("    rObs_FrictionShear_kW       : REAL := 0.0;        (* Container Wall Friction Dissipation [kW] *)")
    a("    rObs_TaylorQuinneyBeta      : REAL := 0.90;       (* Fraction of Plastic Work to Heat [-] *)")
    a("    rObs_AdiabaticDeltaT_degC   : REAL := 0.0;        (* Predicted Adiabatic Temp Rise [deg C] *)")
    a("    rObs_N2CoolingPower_kW      : REAL := 0.0;        (* Cryogenic LN2 Latent+Sensible Heat Removal [kW] *)")
    a("    rObs_ContHeatFlux_kW        : REAL := 0.0;        (* Billet-to-Container Conductive Exchange [kW] *)")
    a("    rObs_BilletInitialTemp_degC : REAL := 480.0;      (* Axial Taper Interpolated Billet Temp [deg C] *)")
    a("    rObs_CumulWork_kJ           : REAL := 0.0;        (* Integrated Deformation Work Over Billet [kJ] *)")
    a("    rObs_HydraulicFlow_L_min    : REAL := 0.0;        (* Main Cylinder Instantaneous Oil Flow [L/min] *)")
    a("    rObs_BulkModulus_bar        : REAL := 14500.0;    (* Effective Hydraulic Fluid Bulk Modulus [bar] *)")
    a("")

    # MPC N=8 Unrolled Matrices & Trajectory Vectors
    a("    (* --- Receding-Horizon MPC (Horizon N=8, nx=8, nu=6) Matrices & PGD Buffers --- *)")
    a("    Q_mpc                       : ARRAY[1..8] OF REAL;       (* Diagonal State Error Penalty Weights [-] *)")
    a("    P_mpc                       : ARRAY[1..8] OF REAL;       (* Diagonal Terminal State Penalty Weights [-] *)")
    a("    R_mpc                       : ARRAY[1..6] OF REAL;       (* Diagonal Control Effort Penalty Weights [-] *)")
    a("    S_mpc                       : ARRAY[1..6] OF REAL;       (* Diagonal Slew-Rate Delta-U Penalty Weights [-] *)")
    a("    u_min                       : ARRAY[1..6] OF REAL;       (* Lower Box Actuator Constraints [-] *)")
    a("    u_max                       : ARRAY[1..6] OF REAL;       (* Upper Box Actuator Constraints [-] *)")
    a("    du_max                      : ARRAY[1..6] OF REAL;       (* Max Slew Rate Per Scan Interval [-] *)")
    a("    rMPC_PGD_Alpha              : REAL := 0.0018;            (* Projected Gradient Descent Step Size [-] *)")
    a("    rMPC_CostTotal              : REAL := 0.0;               (* Evaluated Quadratic Horizon Cost J [-] *)")
    a("    rMPC_GradNorm               : REAL := 0.0;               (* Euclidean Norm of Cost Gradient [-] *)")
    a("    bMPC_Feasible               : BOOL := TRUE;              (* Constraint Feasibility Flag [bool] *)")
    a("")
    # Unrolled scalar arrays AND individual explicit stage variables for maximum mathematical clarity
    for k in range(0, 8):
        for j in range(1, 7):
            a(f"    u_mpc_k{k}_u{j}               : REAL := 0.0;        (* MPC Horizon Step {k} Control Channel {j} [-] *)")
            a(f"    g_mpc_k{k}_u{j}               : REAL := 0.0;        (* MPC Cost Gradient Step {k} Channel {j} [-] *)")
    for k in range(1, 9):
        for i in range(1, 9):
            a(f"    x_mpc_k{k}_x{i}               : REAL := 0.0;        (* MPC Predicted State Step {k} State {i} [-] *)")
            a(f"    lam_k{k}_x{i}                 : REAL := 0.0;        (* MPC Costate Adjoint Step {k} State {i} [-] *)")
    a("")

    # Container 4-Zone Thermal PID & LN2 Cooling
    a("    (* --- 4-Zone Container Induction Heating & Cryogenic LN2 Thermal Control --- *)")
    for z in range(1, 5):
        a(f"    rPID_ContZ{z}_Err             : REAL := 0.0;        (* Container Zone {z} Thermal Error [deg C] *)")
        a(f"    rPID_ContZ{z}_Int             : REAL := 0.0;        (* Container Zone {z} Integral Accumulator [deg C*s] *)")
        a(f"    rPID_ContZ{z}_PrevErr         : REAL := 0.0;        (* Container Zone {z} Previous Error [deg C] *)")
        a(f"    rPID_ContZ{z}_Deriv           : REAL := 0.0;        (* Container Zone {z} Filtered Derivative [deg C/s] *)")
        a(f"    rPID_ContZ{z}_Out_pct         : REAL := 0.0;        (* Container Zone {z} Power Output [%] *)")
    a("    rPID_Cont_Kp                : REAL := 4.2;        (* Container Induction Proportional Gain [%/deg C] *)")
    a("    rPID_Cont_Ki                : REAL := 0.085;      (* Container Induction Integral Gain [%/deg C*s] *)")
    a("    rPID_Cont_Kd                : REAL := 12.5;       (* Container Induction Derivative Gain [%*s/deg C] *)")
    a("    rPID_N2_Err                 : REAL := 0.0;        (* LN2 Exit Temp Feedforward/Feedback Error [deg C] *)")
    a("    rPID_N2_Int                 : REAL := 0.0;        (* LN2 Integral Accumulator [deg C*s] *)")
    a("    rPID_N2_Out_pct             : REAL := 0.0;        (* LN2 Cryogenic Valve Command [%] *)")
    a("    rPuller_SyncRatio           : REAL := 38.5;       (* Active Profile/Ram Speed Synchronization Ratio [-] *)")
    a("")

    # 17-State PackML FSM + 10-Stage Execute Cycle
    a("    (* --- 17-State ISA-TR88 PackML FSM & 10-Stage Extrusion Execute Sequence --- *)")
    a("    iPackML_State               : INT := 2;           (* PackML State (0..17) [id] *)")
    a("    iPackML_PrevState           : INT := 2;           (* Previous PackML State [id] *)")
    a("    iExec_SubState              : INT := 0;           (* 10-Stage Execute Sub-Phase (0..100) [id] *)")
    a("    rPackML_DwellTimer_ms       : REAL := 0.0;        (* PackML Transitional Dwell Timer [ms] *)")
    a("    rExec_PhaseTimer_ms         : REAL := 0.0;        (* Extrusion Sub-Phase Elapsed Timer [ms] *)")
    a("    rCycle_TotalTime_s          : REAL := 0.0;        (* Total Billet-to-Billet Cycle Time [s] *)")
    a("    rCycle_DeadCycleTime_s      : REAL := 0.0;        (* Non-Extruding Dead Cycle Time [s] *)")
    a("    rCycle_PeakBreakPress_bar   : REAL := 0.0;        (* Captured Billet Breakthrough Peak Pressure [bar] *)")
    a("    rCycle_MeanExitTemp_degC    : REAL := 515.0;      (* Cycle-Averaged Exit Profile Temperature [deg C] *)")
    a("    rCycle_MeanRamSpeed_mm_s    : REAL := 12.5;       (* Cycle-Averaged Isothermal Ram Speed [mm/s] *)")
    a("    rCycle_FinalButtLen_mm      : REAL := 28.0;       (* Captured Final Butt Thickness [mm] *)")
    a("    iCycle_SampleCount          : DINT := 0;          (* Active Extrusion Window Sample Count [cnt] *)")
    a("    rCycle_ExitTempAccum        : REAL := 0.0;        (* Running Sum for Mean Exit Temp [deg C] *)")
    a("    rCycle_RamSpeedAccum        : REAL := 0.0;        (* Running Sum for Mean Ram Speed [mm/s] *)")
    a("    diTotalBilletsExtruded      : DINT := 0;          (* Lifetime Extruded Billet Counter [cnt] *)")
    a("    bCycle_DataCaptured         : BOOL := FALSE;      (* One-Shot SPC Capture Latch per Billet [bool] *)")
    a("")

    # 24-Tag ANSI/ISA-18.2 Alarm Matrix
    alarm_tags = [
        ("ALM01_MainPress_HH", "bar", "322.0", "5.0", "100.0", "1"),
        ("ALM02_MainPress_H", "bar", "305.0", "4.0", "250.0", "2"),
        ("ALM03_ExitTemp_HH", "deg C", "538.0", "3.0", "200.0", "1"),
        ("ALM04_ExitTemp_H", "deg C", "525.0", "2.5", "500.0", "2"),
        ("ALM05_ExitTemp_L", "deg C", "502.0", "2.5", "500.0", "2"),
        ("ALM06_ExitTemp_LL", "deg C", "488.0", "3.0", "200.0", "1"),
        ("ALM07_ContZ1Temp_H", "deg C", "475.0", "4.0", "1000.0", "2"),
        ("ALM08_ContZ1Temp_L", "deg C", "415.0", "4.0", "1000.0", "3"),
        ("ALM09_ContZ2Temp_H", "deg C", "480.0", "4.0", "1000.0", "2"),
        ("ALM10_ContZ3Temp_H", "deg C", "482.0", "4.0", "1000.0", "2"),
        ("ALM11_ContZ4Temp_HH", "deg C", "495.0", "4.0", "400.0", "1"),
        ("ALM12_ContZ4Temp_LL", "deg C", "405.0", "4.0", "1000.0", "2"),
        ("ALM13_OilTemp_HH", "deg C", "62.0", "2.0", "500.0", "1"),
        ("ALM14_OilTemp_H", "deg C", "54.0", "2.0", "1500.0", "2"),
        ("ALM15_N2HeaderPress_L", "bar", "4.5", "0.4", "500.0", "2"),
        ("ALM16_AmbientO2_LL", "%", "19.2", "0.3", "150.0", "1"),
        ("ALM17_ContSealPress_L", "bar", "175.0", "6.0", "250.0", "1"),
        ("ALM18_PyroEmissQual_L", "%", "65.0", "5.0", "500.0", "3"),
        ("ALM19_RamSpeedDev_H", "mm/s", "3.5", "0.5", "400.0", "2"),
        ("ALM20_PullerSyncErr_H", "m/min", "2.5", "0.3", "400.0", "2"),
        ("ALM21_DieBolsterTemp_HH", "deg C", "510.0", "5.0", "500.0", "1"),
        ("ALM22_TMR_Discrepancy", "cnt", "1.0", "0.0", "200.0", "2"),
        ("ALM23_MPC_SolverBound", "cnt", "1.0", "0.0", "200.0", "3"),
        ("ALM24_DecompTimeout", "ms", "1500.0", "50.0", "100.0", "1"),
    ]
    a("    (* --- 24-Tag ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix --- *)")
    for tag, unit, sp, db, deb, prio in alarm_tags:
        a(f"    r{tag}_Trip      : REAL := {sp};     (* {tag} Trip Setpoint [{unit}] *)")
        a(f"    r{tag}_Deadband  : REAL := {db};     (* {tag} Hysteresis Deadband [{unit}] *)")
        a(f"    r{tag}_Debounce  : REAL := {deb};    (* {tag} On-Delay Debounce [ms] *)")
        a(f"    r{tag}_Timer_ms  : REAL := 0.0;      (* {tag} Active Timer [ms] *)")
        a(f"    i{tag}_Priority  : INT := {prio};    (* {tag} ISA-18.2 Priority (1=Crit..4=Low) [-] *)")
        a(f"    b{tag}_Raw       : BOOL := FALSE;    (* {tag} Unlatched Condition [bool] *)")
        a(f"    b{tag}_Active    : BOOL := FALSE;    (* {tag} Debounced Active Alarm [bool] *)")
        a(f"    b{tag}_Latched   : BOOL := FALSE;    (* {tag} Operator Ack-Latched State [bool] *)")
        a(f"    b{tag}_Acked     : BOOL := TRUE;     (* {tag} Acknowledged Flag [bool] *)")
    a("")

    # Cat 4 PL e SIF Variables
    a("    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Interlock Variables --- *)")
    sif_chans = [
        "SIF1_EStop", "SIF2_LightCurtain", "SIF3_EnclosureGate",
        "SIF4_DieSlideLock", "SIF5_PreFillDecomp", "SIF6_PumpEDM"
    ]
    for s in sif_chans:
        a(f"    b{s}_OK            : BOOL := FALSE;    (* {s} Dual-Channel Validated OK [bool] *)")
        a(f"    b{s}_DiscFault     : BOOL := FALSE;    (* {s} Cross-Channel Discrepancy Fault [bool] *)")
        a(f"    r{s}_DiscTmr_ms    : REAL := 0.0;      (* {s} Discrepancy Timer (Max 50 ms) [ms] *)")
    a("    bSIF_GlobalSafePermissive   : BOOL := FALSE;      (* Master Cat 4 PL e Safe Motion Permissive [bool] *)")
    a("    bSIF_DecompProvenSafe       : BOOL := FALSE;      (* Pre-Fill Pressure < 8 bar Proven Safe [bool] *)")
    a("    bSIF_SafetyLatchTrip        : BOOL := FALSE;      (* Latched Safety Trip Requiring Manual Reset [bool] *)")
    a("    rSIF_DecompElapsed_ms       : REAL := 0.0;        (* Pre-Fill Decompression Decay Timer [ms] *)")
    a("")

    # Rolling 50-Billet SPC Buffers
    a("    (* --- Rolling 50-Billet Statistical Process Control (SPC) Cpk Buffers --- *)")
    a("    arrSPC_ExitTemp_degC        : ARRAY[1..50] OF REAL;")
    a("    arrSPC_BreakPress_bar       : ARRAY[1..50] OF REAL;")
    a("    arrSPC_RamSpeed_mm_s        : ARRAY[1..50] OF REAL;")
    a("    arrSPC_ButtLen_mm           : ARRAY[1..50] OF REAL;")
    a("    iSPC_WritePtr               : INT := 1;           (* Circular Buffer Write Index (1..50) [-] *)")
    a("    iSPC_SampleCount            : INT := 0;           (* Valid Samples in Buffer (0..50) [cnt] *)")
    a("    rSPC_ExitTemp_Mean          : REAL := 515.0;      (* Rolling Mean Exit Temperature [deg C] *)")
    a("    rSPC_ExitTemp_Sigma         : REAL := 1.0;        (* Rolling Std Dev Exit Temperature [deg C] *)")
    a("    rSPC_ExitTemp_USL           : REAL := 525.0;      (* Exit Temp Upper Spec Limit [deg C] *)")
    a("    rSPC_ExitTemp_LSL           : REAL := 505.0;      (* Exit Temp Lower Spec Limit [deg C] *)")
    a("    rSPC_BreakPress_Mean        : REAL := 260.0;      (* Rolling Mean Breakthrough Pressure [bar] *)")
    a("    rSPC_BreakPress_Sigma       : REAL := 5.0;        (* Rolling Std Dev Breakthrough Pressure [bar] *)")
    a("    rSPC_BreakPress_USL         : REAL := 305.0;      (* Breakthrough Pressure Upper Spec Limit [bar] *)")
    a("    rSPC_BreakPress_LSL         : REAL := 180.0;      (* Breakthrough Pressure Lower Spec Limit [bar] *)")
    a("    rSPC_RamSpeed_Mean          : REAL := 12.5;       (* Rolling Mean Isothermal Ram Speed [mm/s] *)")
    a("    rSPC_RamSpeed_Sigma         : REAL := 0.5;        (* Rolling Std Dev Ram Speed [mm/s] *)")
    a("    rSPC_ButtLen_Mean           : REAL := 28.0;       (* Rolling Mean Butt Thickness [mm] *)")
    a("    rSPC_ButtLen_Sigma          : REAL := 0.8;        (* Rolling Std Dev Butt Thickness [mm] *)")
    a("END_VAR")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part1()
    print(f"Part 1 generated: {len(txt):,} chars, {len(txt.splitlines())} lines")
