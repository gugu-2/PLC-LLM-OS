# scratch/slab_caster_cooling/gen_p0_declarations.py
"""
Generates Phase 0: FUNCTION_BLOCK declaration, VAR_INPUT, VAR_OUTPUT, VAR declarations.
Massive, exhaustive, mathematically complete declarations with physical engineering units in brackets.
Domain: Continuous Slab Caster Secondary Spray Cooling & Dynamic Solidification System.
Target size: ~175,000 characters.
"""

def generate_phase0() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_SecondaryCooling_DynamicSolidification")
    a("(* ==================================================================================================== *)")
    a("(* LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HEAVY METALLURGY CONTINUOUS CASTING SUITE             *)")
    a("(* ASSET        : HEAVY CONTINUOUS SLAB CASTER SECONDARY SPRAY COOLING & DYNAMIC SOLIDIFICATION          *)")
    a("(* CORE SYSTEMS : 1. 14-ZONE AIR-MIST SPRAY WATER & COMPRESSED AIR REGULATION SYSTEM                     *)")
    a("(*                2. 2D REAL-TIME FINITE-DIFFERENCE TRANSIENT ENTHALPY SOLIDIFICATION OBSERVER          *)")
    a("(*                3. DYNAMIC METALLURGICAL CRATER END & CENTERLINE SOLID FRACTION ESTIMATION            *)")
    a("(*                4. DYNAMIC SOFT REDUCTION (DSR) HYDRAULIC ROLL GAP & SERVO CYLINDER FORCE CONTROL    *)")
    a("(*                5. STRAND WITHDRAWAL SPEED ADAPTIVE AUTO-THROTTLING & RESIDENCE TIME MAPPING          *)")
    a("(*                6. SURFACE REHEAT RATE CRACK MITIGATION THERMAL CONSTRAINTS (<= 1.0 deg C/m)          *)")
    a("(*                7. UNBENDING DUCTILITY TROUGH AVOIDANCE SUPERVISORY CONTROL (> 900 deg C)             *)")
    a("(*                8. ROLLER SEGMENT BEARING RTD OVERHEAT & DIFFERENTIAL TEMPERATURE SURVEILLANCE        *)")
    a("(*                9. SPRAY NOZZLE CLOGGING & PIPE BREAK ACOUSTIC / DIFFERENTIAL PRESSURE DETECTION      *)")
    a("(*               10. TRIPLE MODULAR REDUNDANT (2oo3 TMR) SENSOR VOTING ACROSS 8 CRITICAL TRIADS         *)")
    a("(*               11. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT   *)")
    a("(*               12. 17-STATE ANSI/ISA-TR88.00.02 PACKML STATE MACHINE WITH 12 UNROLLED SUB-PHASES      *)")
    a("(*               13. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & FIRST-OUT ESCALATION ENGINE   *)")
    a("(*               14. ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF) INTERLOCKS      *)")
    a("(*               15. 32-BIT TELEMETRY REGISTERS & ROLLING 50-HEAT WELFORD SPC CPK QUALITY ANALYTICS     *)")
    a("(* COMPLIANCE   : IEC 61131-3 ED.3, ANSI/ISA-18.2, ANSI/ISA-TR88.00.02, ISO 13849-1 CAT 4 PL e / SIL 3  *)")
    a("(* ==================================================================================================== *)")
    a("")
    a("VAR_INPUT")
    a("    (* 1. MASTER OPERATOR & PACKML SUPERVISORY COMMANDS [-] *)")
    a("    bEnableMaster : BOOL; (* Master Supervisory Enable [-] *)")
    a("    bResetMaster : BOOL; (* Master Fault Reset [-] *)")
    a("    bEmergencyStopDualCh : BOOL; (* Dual-Channel E-Stop [0=Tripped] [-] *)")
    a("    bAutoModeSelected : BOOL; (* Auto Mode Select [-] *)")
    a("    bManualJogSelected : BOOL; (* Manual Jog Select [-] *)")
    a("    bStartCastingCmd : BOOL; (* Start Casting Spray Trigger [-] *)")
    a("    bStopCastingCmd : BOOL; (* Stop Casting Spray Trigger [-] *)")
    a("    bAbortCastingCmd : BOOL; (* Emergency Spray Abort Trigger [-] *)")
    a("    bHoldCastingCmd : BOOL; (* Cooling Flow Hold Command [-] *)")
    a("    bUnholdCastingCmd : BOOL; (* Cooling Flow Unhold Command [-] *)")
    a("    bAcknowledgeAlarmsCmd : BOOL; (* Alarm Acknowledge Pushbutton [-] *)")
    a("    bResetLatchedAlarmsCmd : BOOL; (* Latched Alarm Reset Pushbutton [-] *)")
    a("    bFlyingTundishChangeReq : BOOL; (* Flying Tundish Swap Request [-] *)")
    a("    bTailoutDrainingReq : BOOL; (* End-of-Heat Tailout Request [-] *)")
    a("    bDummyBarSeparationComplete : BOOL; (* Dummy Bar Disconnect Status [-] *)")
    a("    bEnableSecondarySprayAuto : BOOL; (* Dynamic Spray Auto Enable [-] *)")
    a("    bEnableDynamicSolidificationModel : BOOL; (* Solidification Model Enable [-] *)")
    a("    bEnableCrackMitigationConstraints : BOOL; (* Crack Mitigation Enable [-] *)")
    a("    bEnableDynamicSoftReduction : BOOL; (* Dynamic Soft Reduction Gap Enable [-] *)")
    a("    bEnableSpeedAutoThrottling : BOOL; (* Speed Auto-Throttling Enable [-] *)")
    a("    bEnableDiagnosticSurveillance : BOOL; (* Diagnostic Surveillance Enable [-] *)")
    a("    bTarePyrometersCmd : BOOL; (* Tare Pyrometers Command [-] *)")
    a("    bRunModelCalibrationCmd : BOOL; (* Model Calibration Command [-] *)")
    a("    rCycleTimeDeltaT : REAL; (* Deterministic Scan Delta Time [s] *)")
    a("")
    a("    (* 2. METALLURGICAL RECIPE & STRAND GEOMETRY INPUTS *)")
    a("    rStrandCastingSpeed_SP : REAL; (* Target Strand Speed Setpoint [m/min] *)")
    a("    rSlabWidth_Nominal : REAL; (* Slab Width Nominal [mm] *)")
    a("    rSlabThickness_Nominal : REAL; (* Slab Thickness Nominal [mm] *)")
    a("    rCasterRadius : REAL; (* Caster Machine Bow Radius [m] *)")
    a("    rMetallurgicalLength_Target : REAL; (* Target Metallurgical Length [m] *)")
    a("    rSteel_LiquidusTemp : REAL; (* Steel Liquidus Boundary [deg C] *)")
    a("    rSteel_SolidusTemp : REAL; (* Steel Solidus Point [deg C] *)")
    a("    rSteel_CarbonEquivalent : REAL; (* Carbon Equivalent Ceq [%] *)")
    a("    rSteel_DensityLiquid : REAL; (* Liquid Steel Density [kg/m3] *)")
    a("    rSteel_DensitySolid : REAL; (* Solid Steel Density [kg/m3] *)")
    a("    rSteel_SpecificHeatLiquid : REAL; (* Liquid Steel Cp [kJ/kg.K] *)")
    a("    rSteel_SpecificHeatSolid : REAL; (* Solid Steel Cp [kJ/kg.K] *)")
    a("    rSteel_LatentHeatFusion : REAL; (* Latent Heat of Fusion [kJ/kg] *)")
    a("    rSteel_ThermalConductivity : REAL; (* Steel Thermal Conductivity [W/m.K] *)")
    a("    rMaxPermissibleReheatRate : REAL; (* Max Surface Reheat Rate [deg C/m] *)")
    a("    rDuctilityTrough_TempMin : REAL; (* Ductility Trough Temp Min [deg C] *)")
    a("    rDuctilityTrough_TempMax : REAL; (* Ductility Trough Temp Max [deg C] *)")
    a("    rUnbendingTargetMinTemp : REAL; (* Unbending Safe Min Temp [deg C] *)")
    a("    rCornerMinPermissibleTemp : REAL; (* Corner Min Safe Temp [deg C] *)")
    a("    nDSR_TargetCraterSegment : DINT; (* Target Soft Reduction Segment [-] *)")
    a("    rDSR_TargetSolidFraction : REAL; (* Target Core Solid Fraction [-] *)")
    a("    rDSR_NominalReductionTaper : REAL; (* Soft Reduction Gap Taper [mm/m] *)")
    a("")
    a("    (* 3. SECONDARY COOLING SUPPLY HEADERS *)")
    a("    rSprayWaterSupplyHeader_Pressure : REAL; (* Main Water Header Pressure [bar] *)")
    a("    rSprayWaterSupplyHeader_Temp : REAL; (* Main Water Header Temp [deg C] *)")
    a("    rSprayAirSupplyHeader_Pressure : REAL; (* Main Air Header Pressure [bar] *)")
    a("    rSprayAirSupplyHeader_Temp : REAL; (* Main Air Header Temp [deg C] *)")
    a("")
    a("    (* 4. 14 SPRAY ZONE WATER & AIR FEEDBACK SENSORS *)")
    for z in range(1, 15):
        a(f"    rZone_{z:02d}_WaterFlow_FB : REAL; (* Zone {z:02d} Water Flow FB [L/min] *)")
        a(f"    rZone_{z:02d}_WaterPressure_FB : REAL; (* Zone {z:02d} Water Pres FB [bar] *)")
        a(f"    rZone_{z:02d}_AirFlow_FB : REAL; (* Zone {z:02d} Air Flow FB [Nm3/h] *)")
        a(f"    rZone_{z:02d}_AirPressure_FB : REAL; (* Zone {z:02d} Air Pres FB [bar] *)")
    a("")
    a("    (* 5. 2oo3 TMR SENSOR CHANNELS (8 TRIADS) *)")
    triad_info = [
        ("TundishSuperheat", "Tundish Superheat Triad", "[deg C]"),
        ("StrandSpeed", "Strand Speed Triad", "[m/min]"),
        ("MouldHeatFlux", "Mould Heat Flux Triad", "[kW/m2]"),
        ("SprayMainWaterPres", "Main Water Pres Triad", "[bar]"),
        ("Pyrometer_Unbend", "Unbending Pyrometer Triad", "[deg C]"),
        ("Pyrometer_Crater", "Crater Pyrometer Triad", "[deg C]"),
        ("SprayMainAirPres", "Main Air Pres Triad", "[bar]"),
        ("SegmentClampPres", "DSR Clamp Pres Triad", "[bar]")
    ]
    for tag, desc, unit in triad_info:
        for ch in [1, 2, 3]:
            a(f"    r{tag}_Ch{ch} : REAL; (* {desc} Ch{ch} {unit} *)")
    a("")
    a("    (* 6. 14 DSR SEGMENT ROLL GAP LVDTs, CYLINDER PRESSURES & LOAD CELLS *)")
    for s in range(1, 15):
        a(f"    rSegment_{s:02d}_Gap_LooseSide_FB : REAL; (* Segment {s:02d} Loose Gap LVDT [mm] *)")
        a(f"    rSegment_{s:02d}_Gap_FixedSide_FB : REAL; (* Segment {s:02d} Fixed Gap LVDT [mm] *)")
        a(f"    rSegment_{s:02d}_CylPres_C1_FB : REAL; (* Segment {s:02d} Cyl C1 Pres [bar] *)")
        a(f"    rSegment_{s:02d}_CylPres_C2_FB : REAL; (* Segment {s:02d} Cyl C2 Pres [bar] *)")
        a(f"    rSegment_{s:02d}_RollForce_LoadCell_FB : REAL; (* Segment {s:02d} Load Cell Force [kN] *)")
    a("")
    a("    (* 7. 14 SEGMENT BEARING RTDs & NOZZLE CLOGGING ACOUSTIC SENSORS *)")
    for s in range(1, 15):
        a(f"    rSegment_{s:02d}_BearingTemp_Loose_FB : REAL; (* Segment {s:02d} Loose Bearing RTD [deg C] *)")
        a(f"    rSegment_{s:02d}_BearingTemp_Fixed_FB : REAL; (* Segment {s:02d} Fixed Bearing RTD [deg C] *)")
    for z in range(1, 15):
        a(f"    rZone_{z:02d}_AcousticNoise_FB : REAL; (* Zone {z:02d} Acoustic Noise FB [dB] *)")
    a("")
    a("    (* 8. MANUAL OVERRIDE ACTUATOR COMMANDS *)")
    for z in range(1, 15):
        a(f"    rManual_Zone_{z:02d}_WaterValve_Cmd : REAL; (* Manual Zone {z:02d} Water Valve [%] *)")
        a(f"    rManual_Zone_{z:02d}_AirValve_Cmd : REAL; (* Manual Zone {z:02d} Air Valve [%] *)")
    for s in range(1, 15):
        a(f"    rManual_Segment_{s:02d}_Gap_Cmd : REAL; (* Manual Segment {s:02d} Gap [mm] *)")
    a("END_VAR")
    a("")
    a("VAR_OUTPUT")
    a("    (* 1. AUTOMATION SUPERVISORY & PACKML STATUS OUTPUTS *)")
    a("    bSystemReady : BOOL; (* System Ready [-] *)")
    a("    bSystemRunning : BOOL; (* System Running [-] *)")
    a("    bSystemWarning : BOOL; (* System Warning [-] *)")
    a("    bSystemFaultTrip : BOOL; (* System Fault Trip [-] *)")
    a("    bSystemEStopActive : BOOL; (* E-Stop Active [-] *)")
    a("    nPackML_State_Current : DINT; (* PackML Current State ID [-] *)")
    a("    sPackML_State_String : STRING(32); (* PackML Current State String [-] *)")
    a("    nExecution_SubPhase : DINT; (* Casting Sub-Phase ID [-] *)")
    a("")
    a("    (* 2. 14 SPRAY ZONE ACTUATOR VALVE COMMANDS & TARGET FLOWS *)")
    for z in range(1, 15):
        a(f"    rZone_{z:02d}_WaterValve_Cmd : REAL; (* Zone {z:02d} Water Valve Cmd [%] *)")
        a(f"    rZone_{z:02d}_AirValve_Cmd : REAL; (* Zone {z:02d} Air Valve Cmd [%] *)")
        a(f"    rZone_{z:02d}_WaterFlow_Target : REAL; (* Zone {z:02d} Target Water Flow [L/min] *)")
        a(f"    rZone_{z:02d}_AirWater_Ratio : REAL; (* Zone {z:02d} Air-Water Ratio [Nm3/L] *)")
    a("")
    a("    (* 3. REAL-TIME SOLIDIFICATION & THERMAL TRACKING OUTPUTS *)")
    for z in range(1, 15):
        a(f"    rShellThickness_Z{z:02d} : REAL; (* Shell Thickness Zone {z:02d} [mm] *)")
        a(f"    rSurfaceTemp_Model_Z{z:02d} : REAL; (* Surface Temp Model Zone {z:02d} [deg C] *)")
        a(f"    rCenterTemp_Model_Z{z:02d} : REAL; (* Centerline Temp Model Zone {z:02d} [deg C] *)")
    for z in range(1, 14):
        a(f"    rReheatRate_Z{z:02d}_{z+1:02d} : REAL; (* Reheat Rate Zones {z:02d}-{z+1:02d} [deg C/m] *)")
    a("    rCraterEnd_Distance_Calculated : REAL; (* Crater End Distance [m] *)")
    a("    nCraterEnd_Segment_Current : DINT; (* Current Crater Segment Index [-] *)")
    a("    rCraterEnd_SolidFraction : REAL; (* Centerline Solid Fraction [-] *)")
    a("    bCraterEnd_InTargetZone : BOOL; (* Crater End in Soft Reduction Window [-] *)")
    a("    bUnbendingDuctilityTroughViolation : BOOL; (* Ductility Trough Violation Flag [-] *)")
    a("    bSurfaceReheatExceededViolation : BOOL; (* Surface Reheat Violation Flag [-] *)")
    a("    bCornerOvercoolingViolation : BOOL; (* Corner Overcooling Violation Flag [-] *)")
    a("    bSegmentRollOverloadInterlock : BOOL; (* Roll Bulging Overload Interlock [-] *)")
    a("")
    a("    (* 4. 14 DSR SEGMENT ROLL GAP COMMANDS & SERVO VALVE OUTPUTS *)")
    for s in range(1, 15):
        a(f"    rSegment_{s:02d}_Gap_Target : REAL; (* Segment {s:02d} Target Gap [mm] *)")
        a(f"    rSegment_{s:02d}_ServoValve_Loose_Cmd : REAL; (* Segment {s:02d} Loose Servo Cmd [%] *)")
        a(f"    rSegment_{s:02d}_ServoValve_Fixed_Cmd : REAL; (* Segment {s:02d} Fixed Servo Cmd [%] *)")
        a(f"    bSegment_{s:02d}_GapInTolerance : BOOL; (* Segment {s:02d} Gap in Tolerance [-] *)")
    a("")
    a("    (* 5. STRAND SPEED AUTO-THROTTLING & METALLURGICAL STATUS *)")
    a("    rStrandSpeed_Throttled_Cmd : REAL; (* Throttled Speed Command [m/min] *)")
    a("    bStrandSpeedThrottlingActive : BOOL; (* Speed Throttling Active [-] *)")
    a("    rSolidificationMargin_Meters : REAL; (* Solidification Distance Margin [m] *)")
    a("")
    a("    (* 6. ROLLER BEARING & NOZZLE CLOGGING SURVEILLANCE STATUS *)")
    for s in range(1, 15):
        a(f"    bSegment_{s:02d}_BearingOverheatWarn : BOOL; (* Segment {s:02d} Bearing Overheat Warn [-] *)")
        a(f"    bSegment_{s:02d}_BearingDiffTempWarn : BOOL; (* Segment {s:02d} Bearing Diff Temp Warn [-] *)")
    for z in range(1, 15):
        a(f"    bZone_{z:02d}_NozzleCloggedWarn : BOOL; (* Zone {z:02d} Nozzle Clogged Warn [-] *)")
        a(f"    bZone_{z:02d}_PipeBreakWarn : BOOL; (* Zone {z:02d} Pipe Break Warn [-] *)")
    a("")
    a("    (* 7. 2oo3 TMR VOTED SENSOR SIGNALS & CHANNEL INTEGRITY STATUS *)")
    a("    rVoted_TundishSuperheat : REAL; (* 2oo3 Voted Tundish Superheat [deg C] *)")
    a("    rVoted_StrandSpeed : REAL; (* 2oo3 Voted Strand Speed [m/min] *)")
    a("    rVoted_MouldHeatFlux : REAL; (* 2oo3 Voted Mould Heat Flux [kW/m2] *)")
    a("    rVoted_SprayMainWaterPres : REAL; (* 2oo3 Voted Main Water Pres [bar] *)")
    a("    rVoted_Pyrometer_Unbend : REAL; (* 2oo3 Voted Unbending Pyrometer [deg C] *)")
    a("    rVoted_Pyrometer_Crater : REAL; (* 2oo3 Voted Crater Pyrometer [deg C] *)")
    a("    rVoted_SprayMainAirPres : REAL; (* 2oo3 Voted Main Air Pres [bar] *)")
    a("    rVoted_SegmentClampPres : REAL; (* 2oo3 Voted Segment Clamp Pres [bar] *)")
    a("    bTMR_AllChannelsHealthy : BOOL; (* All TMR Channels Healthy [-] *)")
    a("    bTMR_AnyChannelDegraded : BOOL; (* Any TMR Channel Degraded [-] *)")
    a("    dwTMR_DiscrepancyBitmask : DWORD; (* TMR Discrepancy Bitmask [-] *)")
    a("")
    a("    (* 8. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM STATUS WORDS *)")
    a("    dwAlarmWord_HH : DWORD; (* Critical High-High Trip Word [-] *)")
    a("    dwAlarmWord_H : DWORD; (* High Warning Alarm Word [-] *)")
    a("    dwAlarmWord_L : DWORD; (* Low Warning Alarm Word [-] *)")
    a("    dwAlarmWord_LL : DWORD; (* Critical Low-Low Trip Word [-] *)")
    a("    dwAlarmWord_FirstOut : DWORD; (* First-Out Latching Register [-] *)")
    a("    bAnyCriticalAlarmActive : BOOL; (* Master Critical Alarm Flag [-] *)")
    a("")
    a("    (* 9. ISO 13849-1 CATEGORY 4 PL e SIF STATUS & INTERLOCKS *)")
    a("    bSIF_Cat4_Healthy : BOOL; (* SIF Cat 4 Logic Healthy [-] *)")
    a("    bSIF_EmergencySprayDumpActive : BOOL; (* Fast Dump Active [-] *)")
    a("    bSIF_SegmentGapFreezeActive : BOOL; (* Segment Gap Frozen [-] *)")
    a("    bSIF_CasterEmergencySpeedCutActive : BOOL; (* Emergency Speed Cut Active [-] *)")
    a("")
    a("    (* 10. STATISTICAL PROCESS CONTROL (SPC) & TELEMETRY REGISTERS *)")
    a("    rSPC_UnbendTemp_Mean : REAL; (* Mean Unbending Temp [deg C] *)")
    a("    rSPC_UnbendTemp_StdDev : REAL; (* StdDev Unbending Temp [deg C] *)")
    a("    rSPC_UnbendTemp_Cpk : REAL; (* Cpk Unbending Temp [-] *)")
    a("    rSPC_CraterDistance_Mean : REAL; (* Mean Crater Distance [m] *)")
    a("    rSPC_CraterDistance_StdDev : REAL; (* StdDev Crater Distance [m] *)")
    a("    rSPC_CraterDistance_Cpk : REAL; (* Cpk Crater Distance [-] *)")
    a("    rSPC_DSR_Force_Mean : REAL; (* Mean DSR Clamp Force [kN] *)")
    a("    rSPC_DSR_Force_StdDev : REAL; (* StdDev DSR Clamp Force [kN] *)")
    a("    rSPC_DSR_Force_Cpk : REAL; (* Cpk DSR Clamp Force [-] *)")
    for r in range(1, 17):
        a(f"    dwTelemetryRegister{r:02d} : DWORD; (* Industrial Telemetry Word {r:02d} [-] *)")
    a("END_VAR")
    a("")
    a("VAR")
    a("    (* 1. INTERNAL STATE-SPACE CYBER-PHYSICAL MODEL MATRICES (8x8) *)")
    A_vals = [
        [0.8524, 0.0125, -0.0045, 0.0012, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0210, 0.8840,  0.0150, -0.0032, 0.0010, 0.0000, 0.0000, 0.0000],
        [-0.0150, 0.0320, 0.8920, 0.0180, -0.0040, 0.0015, 0.0000, 0.0000],
        [0.0050, -0.0120, 0.0280, 0.8750, 0.0210, -0.0050, 0.0020, 0.0000],
        [0.0000, 0.0060, -0.0140, 0.0350, 0.9120, 0.0250, -0.0060, 0.0018],
        [0.0000, 0.0000, 0.0080, -0.0180, 0.0420, 0.9250, 0.0150, -0.0045],
        [0.0000, 0.0000, 0.0000, 0.0110, -0.0220, 0.0550, 0.9410, 0.0320],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0150, -0.0310, 0.0480, 0.9520]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    rSS_A_{i}_{j} : REAL := {A_vals[i][j]:.4f}; (* Discrete Matrix A[{i},{j}] [-] *)")
            
    B_vals = [
        [-0.0450, 0.0120, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0180, -0.0520, 0.0140, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0220, -0.0610, 0.0180, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0260, -0.0580, 0.0160, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0290, -0.0640, 0.0190, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0310, -0.0720, 0.0220, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0350, -0.0810, 0.0250],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0380, -0.0890]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    rSS_B_{i}_{j} : REAL := {B_vals[i][j]:.4f}; (* Discrete Matrix B[{i},{j}] [-] *)")

    C_vals = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    rSS_C_{i}_{j} : REAL := {C_vals[i][j]:.4f}; (* Discrete Matrix C[{i},{j}] [-] *)")

    for i in range(8):
        for j in range(8):
            a(f"    rSS_D_{i}_{j} : REAL := 0.0000; (* Feedthrough Matrix D[{i},{j}] [-] *)")

    L_vals = [
        [0.3420, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0120, 0.3850, 0.0180, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0160, 0.4120, 0.0210, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0190, 0.3980, 0.0240, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0220, 0.4450, 0.0270, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.4680, 0.0310, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0290, 0.4920, 0.0350],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0320, 0.5180]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    rL_obs_{i}_{j} : REAL := {L_vals[i][j]:.4f}; (* Observer Matrix L[{i},{j}] [-] *)")

    for i in range(8):
        a(f"    rX_state_{i} : REAL := 0.0; (* State Variable x[{i}] [-] *)")
        a(f"    rX_pred_{i} : REAL := 0.0; (* Predicted State x_hat[{i}] [-] *)")
        a(f"    rY_meas_{i} : REAL := 0.0; (* Measured Output y[{i}] [-] *)")
        a(f"    rY_est_{i} : REAL := 0.0; (* Estimated Output y_hat[{i}] [-] *)")
        a(f"    rObs_Error_{i} : REAL := 0.0; (* Residual Error e[{i}] [-] *)")
        a(f"    rU_ctrl_{i} : REAL := 0.0; (* Controller Input u[{i}] [-] *)")

    a("")
    a("    (* 2. RECEDING-HORIZON MPC OPTIMIZATION BUFFERS (N=8) *)")
    q_weights = [12.5, 8.4, 15.0, 6.2, 25.0, 18.5, 30.0, 14.2]
    r_weights = [1.2, 1.5, 1.8, 1.4, 2.5, 2.0, 3.2, 2.8]
    p_weights = [25.0, 16.8, 30.0, 12.4, 50.0, 37.0, 60.0, 28.4]
    for i in range(8):
        a(f"    rMPC_Q_Weight_{i} : REAL := {q_weights[i]:.2f}; (* MPC Error Penalty Q[{i}] [-] *)")
        a(f"    rMPC_R_Weight_{i} : REAL := {r_weights[i]:.2f}; (* MPC Energy Penalty R[{i}] [-] *)")
        a(f"    rMPC_P_TerminalWeight_{i} : REAL := {p_weights[i]:.2f}; (* Terminal Penalty P[{i}] [-] *)")
        a(f"    rMPC_X_Setpoint_{i} : REAL := 0.0; (* Target Setpoint x_ref[{i}] [-] *)")

    for k in range(9):
        for i in range(8):
            a(f"    rMPC_Pred_X_h{k}_s{i} : REAL := 0.0; (* Horizon Step {k} State {i} [-] *)")
    for k in range(8):
        for i in range(8):
            a(f"    rMPC_Grad_U_h{k}_s{i} : REAL := 0.0; (* Horizon Step {k} Gradient {i} [-] *)")
            a(f"    rMPC_DeltaU_h{k}_s{i} : REAL := 0.0; (* Horizon Step {k} Delta U {i} [-] *)")
            a(f"    rMPC_Opt_U_h{k}_s{i} : REAL := 0.0; (* Horizon Step {k} Opt U {i} [-] *)")

    a("    rMPC_StepSize_Alpha : REAL := 0.0150; (* PGD Step Size Alpha [-] *)")
    a("    rMPC_Cost_Total : REAL := 0.0; (* Quadratic Cost Total [-] *)")
    a("    nMPC_Iterations_Count : DINT := 6; (* PGD Iteration Passes [-] *)")
    a("    rMPC_SlewRateLimit_Water : REAL := 5.0; (* Water Valve Slew Limit [%/s] *)")
    a("    rMPC_SlewRateLimit_Air : REAL := 8.0; (* Air Valve Slew Limit [%/s] *)")
    a("")

    a("    (* 3. 2oo3 TMR SENSOR VOTING STRUCTURES (8 TRIADS) *)")
    triad_names = [
        "TundishSuperheat", "StrandSpeed", "MouldHeatFlux", "SprayMainWaterPres",
        "Pyrometer_Unbend", "Pyrometer_Crater", "SprayMainAirPres", "SegmentClampPres"
    ]
    for idx, name in enumerate(triad_names):
        a(f"    (* Triad {idx+1:02d}: {name} *)")
        a(f"    rTMR_{name}_RawCh1 : REAL := 0.0; (* Raw Ch1 *)")
        a(f"    rTMR_{name}_RawCh2 : REAL := 0.0; (* Raw Ch2 *)")
        a(f"    rTMR_{name}_RawCh3 : REAL := 0.0; (* Raw Ch3 *)")
        a(f"    rTMR_{name}_FiltCh1 : REAL := 0.0; (* Filt Ch1 *)")
        a(f"    rTMR_{name}_FiltCh2 : REAL := 0.0; (* Filt Ch2 *)")
        a(f"    rTMR_{name}_FiltCh3 : REAL := 0.0; (* Filt Ch3 *)")
        a(f"    bTMR_{name}_Ch1_Valid : BOOL := TRUE; (* Range Valid Ch1 [-] *)")
        a(f"    bTMR_{name}_Ch2_Valid : BOOL := TRUE; (* Range Valid Ch2 [-] *)")
        a(f"    bTMR_{name}_Ch3_Valid : BOOL := TRUE; (* Range Valid Ch3 [-] *)")
        a(f"    bTMR_{name}_Disc_12 : BOOL := FALSE; (* Disc 1-2 [-] *)")
        a(f"    bTMR_{name}_Disc_23 : BOOL := FALSE; (* Disc 2-3 [-] *)")
        a(f"    bTMR_{name}_Disc_31 : BOOL := FALSE; (* Disc 3-1 [-] *)")
        a(f"    tTMR_{name}_Timer_12 : TIME := T#0s; (* Disc Timer 1-2 [ms] *)")
        a(f"    tTMR_{name}_Timer_23 : TIME := T#0s; (* Disc Timer 2-3 [ms] *)")
        a(f"    tTMR_{name}_Timer_31 : TIME := T#0s; (* Disc Timer 3-1 [ms] *)")
        a(f"    bTMR_{name}_Ch1_FaultLatched : BOOL := FALSE; (* Fault Latched Ch1 [-] *)")
        a(f"    bTMR_{name}_Ch2_FaultLatched : BOOL := FALSE; (* Fault Latched Ch2 [-] *)")
        a(f"    bTMR_{name}_Ch3_FaultLatched : BOOL := FALSE; (* Fault Latched Ch3 [-] *)")
        a(f"    nTMR_{name}_HealthyCount : DINT := 3; (* Healthy Channels Count [-] *)")
        a(f"    rTMR_{name}_VotedOutput : REAL := 0.0; (* Voted Process Value *)")
        a(f"    rTMR_{name}_LastGoodValue : REAL := 0.0; (* Last Good Value *)")
        a(f"    rTMR_{name}_Tolerance : REAL := 15.0; (* Tolerance Band *)")
        a(f"    tTMR_{name}_DiscrepancyLimit : TIME := T#500ms; (* Discrepancy Limit [ms] *)")

    a("")
    a("    (* 4. 2D TRANSIENT SOLIDIFICATION MODEL SLICES & NODES *)")
    a("    rSlice_Thickness_dx : REAL := 25.0; (* Node Delta dx [mm] *)")
    a("    rStefan_BoltzmannConst : REAL := 5.67E-8; (* Stefan-Boltzmann [W/m2.K4] *)")
    a("    rStrand_Emissivity : REAL := 0.85; (* Scale Emissivity [-] *)")
    a("    rWater_SpecificHeat : REAL := 4.184; (* Spray Water Cp [kJ/kg.K] *)")

    for sl in range(14):
        a(f"    rSlice_{sl:02d}_DistFromMould : REAL := {sl * 2.75:.2f}; (* Slice {sl:02d} Dist [m] *)")
        a(f"    rSlice_{sl:02d}_ResidenceTime : REAL := 0.0; (* Slice {sl:02d} Time [s] *)")
        a(f"    rSlice_{sl:02d}_ShellThickness : REAL := 0.0; (* Slice {sl:02d} Shell [mm] *)")
        a(f"    rSlice_{sl:02d}_CenterEnthalpy : REAL := 0.0; (* Slice {sl:02d} Enthalpy [kJ/kg] *)")
        a(f"    rSlice_{sl:02d}_CenterSolidFrac : REAL := 0.0; (* Slice {sl:02d} fs [-] *)")
        a(f"    nSlice_{sl:02d}_ZoneIndex : DINT := {sl + 1}; (* Slice {sl:02d} Zone Index [-] *)")
        for nd in range(5):
            a(f"    rSlice_{sl:02d}_Tnode_{nd:02d} : REAL := 1515.0; (* Slice {sl:02d} Node {nd:02d} Temp [deg C] *)")
            a(f"    rSlice_{sl:02d}_Hnode_{nd:02d} : REAL := 1250.0; (* Slice {sl:02d} Node {nd:02d} Enthalpy [kJ/kg] *)")

    a("")
    a("    (* 5. 14 SPRAY ZONE HEAT TRANSFER & HYDRAULIC INTERNAL VARIABLES *)")
    for z in range(1, 15):
        a(f"    rZone_{z:02d}_WaterFlux : REAL := 0.0; (* Zone {z:02d} Water Flux [L/m2.s] *)")
        a(f"    rZone_{z:02d}_DropletSauterD32 : REAL := 65.0; (* Zone {z:02d} Droplet D32 [um] *)")
        a(f"    rZone_{z:02d}_HTC_Spray : REAL := 0.0; (* Zone {z:02d} Spray HTC [W/m2.K] *)")
        a(f"    rZone_{z:02d}_HTC_Radiation : REAL := 0.0; (* Zone {z:02d} Rad HTC [W/m2.K] *)")
        a(f"    rZone_{z:02d}_HTC_RollContact : REAL := 45.0; (* Zone {z:02d} Roll HTC [W/m2.K] *)")
        a(f"    rZone_{z:02d}_HTC_Total : REAL := 0.0; (* Zone {z:02d} Total HTC [W/m2.K] *)")
        a(f"    rZone_{z:02d}_WaterValve_Internal : REAL := 0.0; (* Zone {z:02d} Water Valve Internal [%] *)")
        a(f"    rZone_{z:02d}_AirValve_Internal : REAL := 0.0; (* Zone {z:02d} Air Valve Internal [%] *)")
        a(f"    rZone_{z:02d}_PrevWaterCmd : REAL := 0.0; (* Zone {z:02d} Prev Water Cmd [%] *)")
        a(f"    rZone_{z:02d}_PrevAirCmd : REAL := 0.0; (* Zone {z:02d} Prev Air Cmd [%] *)")
        a(f"    rZone_{z:02d}_NozzlePressDrop_Calc : REAL := 0.0; (* Zone {z:02d} Press Drop [bar] *)")
        a(f"    rZone_{z:02d}_NozzleFlow_Deviation : REAL := 0.0; (* Zone {z:02d} Flow Dev [L/min] *)")
        a(f"    tZone_{z:02d}_ClogDebounceTimer : TIME := T#0s; (* Zone {z:02d} Clog Timer [ms] *)")
        a(f"    tZone_{z:02d}_PipeBreakTimer : TIME := T#0s; (* Zone {z:02d} Break Timer [ms] *)")

    a("")
    a("    (* 6. 14 DSR SEGMENT HYDRAULIC ROLL GAP SERVO CONTROL VARIABLES *)")
    for s in range(1, 15):
        a(f"    rSegment_{s:02d}_NominalRollGap : REAL := 220.0; (* Segment {s:02d} Nominal Gap [mm] *)")
        a(f"    rSegment_{s:02d}_DynamicGapOffset : REAL := 0.0; (* Segment {s:02d} Dynamic Offset [mm] *)")
        a(f"    rSegment_{s:02d}_GapError_Loose : REAL := 0.0; (* Segment {s:02d} Loose Gap Error [mm] *)")
        a(f"    rSegment_{s:02d}_GapError_Fixed : REAL := 0.0; (* Segment {s:02d} Fixed Gap Error [mm] *)")
        a(f"    rSegment_{s:02d}_IntError_Loose : REAL := 0.0; (* Segment {s:02d} Loose Integral Error [mm.s] *)")
        a(f"    rSegment_{s:02d}_IntError_Fixed : REAL := 0.0; (* Segment {s:02d} Fixed Integral Error [mm.s] *)")
        a(f"    rSegment_{s:02d}_DerivError_Loose : REAL := 0.0; (* Segment {s:02d} Loose Deriv Error [mm/s] *)")
        a(f"    rSegment_{s:02d}_DerivError_Fixed : REAL := 0.0; (* Segment {s:02d} Fixed Deriv Error [mm/s] *)")
        a(f"    rSegment_{s:02d}_PrevError_Loose : REAL := 0.0; (* Segment {s:02d} Loose Prev Error [mm] *)")
        a(f"    rSegment_{s:02d}_PrevError_Fixed : REAL := 0.0; (* Segment {s:02d} Fixed Prev Error [mm] *)")
        a(f"    rSegment_{s:02d}_Kp : REAL := 12.50; (* Segment {s:02d} Kp [%/mm] *)")
        a(f"    rSegment_{s:02d}_Ki : REAL := 1.80; (* Segment {s:02d} Ki [%/mm.s] *)")
        a(f"    rSegment_{s:02d}_Kd : REAL := 0.45; (* Segment {s:02d} Kd [%.s/mm] *)")
        a(f"    rSegment_{s:02d}_BearingTemp_Diff : REAL := 0.0; (* Segment {s:02d} Bearing Diff [deg C] *)")
        a(f"    tSegment_{s:02d}_BearingAlarmTimer : TIME := T#0s; (* Segment {s:02d} Bearing Timer [ms] *)")

    a("")
    a("    (* 7. STRAND SPEED AUTO-THROTTLING INTERNAL REGISTERS *)")
    a("    rStrandSpeed_Filtered : REAL := 1.20; (* Filtered Speed [m/min] *)")
    a("    rStrandSpeed_MaxPermissible : REAL := 1.80; (* Max Speed Bound [m/min] *)")
    a("    rStrandSpeed_MinPermissible : REAL := 0.40; (* Min Speed Bound [m/min] *)")
    a("    rStrandSpeed_MaxAccelRate : REAL := 0.15; (* Max Accel Rate [m/min2] *)")
    a("    rStrandSpeed_MaxDecelRate : REAL := 0.25; (* Max Decel Rate [m/min2] *)")
    a("    rStrandSpeed_ThrottlingGain : REAL := 0.35; (* Throttling Gain Rate *)")
    a("")

    a("    (* 8. ANSI/ISA-TR88.00.02 PACKML FINITE STATE MACHINE VARIABLES *)")
    a("    nPackML_State_Prev : DINT := 1; (* PackML Prev State [-] *)")
    a("    nPackML_State_Target : DINT := 1; (* PackML Target State [-] *)")
    a("    tPackML_StateDwellTimer : TIME := T#0s; (* PackML State Dwell Timer [ms] *)")
    a("    tPackML_SubPhaseTimer : TIME := T#0s; (* Casting Sub-Phase Timer [ms] *)")
    a("    bPackML_StateComplete : BOOL := FALSE; (* Sequence Complete Flag [-] *)")
    a("    bPackML_FirstScanInState : BOOL := TRUE; (* One-Shot State Pulse [-] *)")

    a("")
    a("    (* 9. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM CHANNELS & TRIP BUFFERS (16) *)")
    alarm_vars = [
        ("Unbend_Temp", "Unbending Zone Surface Temperature", "[deg C]", 1100.0, 1020.0, 910.0, 850.0),
        ("Crater_Dist", "Crater End Final Solidification Distance", "[m]", 35.8, 34.5, 24.0, 22.0),
        ("Reheat_Max", "Maximum Slab Surface Reheat Gradient", "[deg C/m]", 1.8, 1.0, -100.0, -100.0),
        ("Spray_WaterPres", "Secondary Spray Main Water Header Pressure", "[bar]", 16.0, 14.0, 6.0, 4.0),
        ("Spray_AirPres", "Secondary Spray Compressed Air Header Pressure", "[bar]", 8.5, 7.5, 3.0, 2.0),
        ("Strand_Speed", "Strand Withdrawal Casting Speed", "[m/min]", 2.2, 1.9, 0.45, 0.30),
        ("Tundish_Superheat", "Molten Steel Tundish Superheat Temperature", "[deg C]", 55.0, 42.0, 15.0, 8.0),
        ("Mould_HeatFlux", "Mould Copper Heat Flux Density", "[kW/m2]", 3100.0, 2700.0, 750.0, 500.0),
        ("DSR_RollForce", "Dynamic Soft Reduction Segment Roll Squeeze Force", "[kN]", 2200.0, 1850.0, 200.0, 100.0),
        ("Corner_Overcool", "Slab Transverse Corner Temperature", "[deg C]", 1300.0, 1200.0, 820.0, 760.0),
        ("WaterTemp_Inlet", "Secondary Spray Water Header Supply Temp", "[deg C]", 45.0, 38.0, 10.0, 5.0),
        ("Shell_BenderExit", "Bender Exit Solidified Shell Thickness", "[mm]", 90.0, 75.0, 22.0, 16.0),
        ("WaterFlow_Dev_Z01", "Zone 01 Spray Water Flow Tracking Deviation", "[L/min]", 35.0, 20.0, -20.0, -35.0),
        ("WaterFlow_Dev_Z07", "Zone 07 Spray Water Flow Tracking Deviation", "[L/min]", 45.0, 28.0, -28.0, -45.0),
        ("Segment_Gap_Dev_S07", "Segment 07 Roll Gap Deviation Error", "[mm]", 2.5, 1.5, -1.5, -2.5),
        ("Bearing_Temp_S05", "Segment 05 Roller Bearing RTD Temperature", "[deg C]", 140.0, 115.0, -10.0, -20.0)
    ]
    for idx, (tag, desc, unit, hh, h, l, ll) in enumerate(alarm_vars):
        a(f"    (* Alarm Channel {idx+1:02d}: {tag} — {desc} {unit} *)")
        a(f"    rAlarm_{tag}_PV : REAL := 0.0; (* PV *)")
        a(f"    rAlarm_{tag}_HH_Limit : REAL := {hh:.2f}; (* HH Limit *)")
        a(f"    rAlarm_{tag}_H_Limit : REAL := {h:.2f}; (* H Limit *)")
        a(f"    rAlarm_{tag}_L_Limit : REAL := {l:.2f}; (* L Limit *)")
        a(f"    rAlarm_{tag}_LL_Limit : REAL := {ll:.2f}; (* LL Limit *)")
        a(f"    rAlarm_{tag}_Hysteresis : REAL := 2.5; (* Hysteresis *)")
        a(f"    bAlarm_{tag}_HH_Active : BOOL := FALSE; (* HH Active [-] *)")
        a(f"    bAlarm_{tag}_H_Active : BOOL := FALSE; (* H Active [-] *)")
        a(f"    bAlarm_{tag}_L_Active : BOOL := FALSE; (* L Active [-] *)")
        a(f"    bAlarm_{tag}_LL_Active : BOOL := FALSE; (* LL Active [-] *)")
        a(f"    bAlarm_{tag}_Latched : BOOL := FALSE; (* Latched [-] *)")
        a(f"    tAlarm_{tag}_DebounceTimer : TIME := T#0s; (* Debounce Timer [ms] *)")

    a("")
    a("    (* 10. ISO 13849-1 CATEGORY 4 PL e SIF SAFETY INTERNAL VARIABLES *)")
    a("    bSIF_DualCh_A_Status : BOOL := FALSE; (* SIF Ch A Status [-] *)")
    a("    bSIF_DualCh_B_Status : BOOL := FALSE; (* SIF Ch B Status [-] *)")
    a("    tSIF_DiscrepancyTimer : TIME := T#0s; (* SIF Disc Timer [ms] *)")
    a("    bSIF_DiscrepancyFaultLatched : BOOL := FALSE; (* SIF Disc Fault [-] *)")
    a("    bSIF_SprayDumpValve_Coil1 : BOOL := FALSE; (* Dump Coil 1 [-] *)")
    a("    bSIF_SprayDumpValve_Coil2 : BOOL := FALSE; (* Dump Coil 2 [-] *)")
    a("    bSIF_SegmentGapLockValve_Coil : BOOL := FALSE; (* Lock Coil [-] *)")

    a("")
    a("    (* 11. STATISTICAL PROCESS CONTROL (SPC) 50-HEAT WELFORD ACCUMULATORS *)")
    a("    nSPC_HeatCounter : DINT := 0; (* Cast Heats Counter [-] *)")
    a("    nWelford_Unbend_Count : DINT := 0; (* Welford Unbend Count [-] *)")
    a("    rWelford_Unbend_Mean : REAL := 0.0; (* Welford Unbend Mean [deg C] *)")
    a("    rWelford_Unbend_M2 : REAL := 0.0; (* Welford Unbend M2 *)")
    a("    rWelford_Unbend_Variance : REAL := 0.0; (* Welford Unbend Variance *)")
    a("    nWelford_Crater_Count : DINT := 0; (* Welford Crater Count [-] *)")
    a("    rWelford_Crater_Mean : REAL := 0.0; (* Welford Crater Mean [m] *)")
    a("    rWelford_Crater_M2 : REAL := 0.0; (* Welford Crater M2 *)")
    a("    rWelford_Crater_Variance : REAL := 0.0; (* Welford Crater Variance *)")
    a("    nWelford_DSR_Force_Count : DINT := 0; (* Welford DSR Count [-] *)")
    a("    rWelford_DSR_Force_Mean : REAL := 0.0; (* Welford DSR Mean [kN] *)")
    a("    rWelford_DSR_Force_M2 : REAL := 0.0; (* Welford DSR M2 *)")
    a("    rWelford_DSR_Force_Variance : REAL := 0.0; (* Welford DSR Variance *)")

    a("")
    a("    (* 12. GENERAL TIMERS, PULSE FLAGS & MATHEMATICAL SCRATCHPAD REGISTERS *)")
    a("    tMasterScanTime : TIME := T#50ms; (* Scan Time Interval [ms] *)")
    a("    nLoopIndex_i : DINT := 0; (* Loop Index i [-] *)")
    a("    nLoopIndex_j : DINT := 0; (* Loop Index j [-] *)")
    a("    nLoopIndex_k : DINT := 0; (* Loop Index k [-] *)")
    a("    rMathTemp_A : REAL := 0.0; (* Scratch Register A [-] *)")
    a("    rMathTemp_B : REAL := 0.0; (* Scratch Register B [-] *)")
    a("    rMathTemp_C : REAL := 0.0; (* Scratch Register C [-] *)")
    a("    rMathTemp_D : REAL := 0.0; (* Scratch Register D [-] *)")
    a("    rMathTemp_E : REAL := 0.0; (* Scratch Register E [-] *)")
    a("    rMathTemp_F : REAL := 0.0; (* Scratch Register F [-] *)")
    a("    dwScratchDword : DWORD := 16#00000000; (* Scratch Dword [-] *)")
    a("END_VAR")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase0()
    print(f"Phase 0 generated: {len(code):,d} characters, {len(code.splitlines()):,d} lines")
