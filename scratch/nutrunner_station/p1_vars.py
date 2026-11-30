"""
p1_vars.py — Module 1: Header, VAR_INPUT, VAR_OUTPUT, and VAR Declarations
Target Function Block: FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner
"""

def generate_p1_vars() -> str:
    lines = []
    lines.append("FUNCTION_BLOCK FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner")
    lines.append("(* ============================================================================ *)")
    lines.append("(* FUNCTION BLOCK : FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner     *)")
    lines.append("(* DOMAIN         : Automotive & Commercial Vehicles — Subframe Chassis Assembly*)")
    lines.append("(* ASSET          : 8-Spindle Synchronous 400 Nm DC Electric Servo Nutrunners   *)")
    lines.append("(* STANDARDS      : IEC 61131-3, ISA-TR88.00.02 (PackML), ANSI/ISA-18.2,        *)")
    lines.append("(*                  ISO 13849-1 Cat 4 PL e, VDI/VDE 2862 Class A Fastening      *)")
    lines.append("(* DESCRIPTION    : Cyber-physical multi-spindle fastening controller with      *)")
    lines.append("(*                  2oo3 TMR sensor voting, 8x8 discrete state-space & bolt     *)")
    lines.append("(*                  clamp-load/stick-slip observer, N=8 unrolled receding-      *)")
    lines.append("(*                  horizon MPC torque-balance optimizer, 17-state PackML FSM,  *)")
    lines.append("(*                  automated vision socket engagement & cross-thread guard,    *)")
    lines.append("(*                  ISA-18.2 alarm matrix, Cat 4 PL e SIF, and 50-chassis SPC   *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    # VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* --- Scan & Execution Timing --- *)")
    lines.append("    rScanTime_ms                  : REAL := 2.0;        (* Deterministic PLC task cycle time [ms] *)")
    lines.append("    bEnableStation                : BOOL := FALSE;      (* Master station software enable command [bool] *)")
    lines.append("    bSimulationMode               : BOOL := FALSE;      (* Virtual commissioning plant-model bypass flag [bool] *)")
    lines.append("")
    lines.append("    (* --- PackML Operator & MES Supervisory Commands --- *)")
    lines.append("    bCmdStart                     : BOOL := FALSE;      (* PackML Start cycle command [bool] *)")
    lines.append("    bCmdStop                      : BOOL := FALSE;      (* PackML Controlled Stop command [bool] *)")
    lines.append("    bCmdHold                      : BOOL := FALSE;      (* PackML Hold production command [bool] *)")
    lines.append("    bCmdUnhold                    : BOOL := FALSE;      (* PackML Unhold resume command [bool] *)")
    lines.append("    bCmdSuspend                   : BOOL := FALSE;      (* PackML External starve/block Suspend command [bool] *)")
    lines.append("    bCmdUnsuspend                 : BOOL := FALSE;      (* PackML Unsuspend resume command [bool] *)")
    lines.append("    bCmdReset                     : BOOL := FALSE;      (* PackML Reset from Stopped/Complete/Aborted [bool] *)")
    lines.append("    bCmdAbort                     : BOOL := FALSE;      (* PackML Immediate Abort command [bool] *)")
    lines.append("    bCmdClear                     : BOOL := FALSE;      (* PackML Clear Aborted state command [bool] *)")
    lines.append("    bAckAllAlarms                 : BOOL := FALSE;      (* ISA-18.2 global operator alarm acknowledge [bool] *)")
    lines.append("    bManualResetSafety            : BOOL := FALSE;      (* Cat 4 PL e rising-edge safety relay reset [bool] *)")
    lines.append("")
    lines.append("    (* --- Subframe Chassis Identification & Fixture Interlocks --- *)")
    lines.append("    bChassisInPosition            : BOOL := FALSE;      (* Subframe AGV/skid datum pin lock confirmed [bool] *)")
    lines.append("    bPartPresentLeftRail          : BOOL := FALSE;      (* Inductive proximity left subframe rail [bool] *)")
    lines.append("    bPartPresentRightRail         : BOOL := FALSE;      (* Inductive proximity right subframe rail [bool] *)")
    lines.append("    bFixtureClampedFeedback       : BOOL := FALSE;      (* Hydraulic swing-clamp closed limit switch [bool] *)")
    lines.append("    bFixtureUnclampedFeedback     : BOOL := FALSE;      (* Hydraulic swing-clamp open limit switch [bool] *)")
    lines.append("    bSpindleHeadLowered           : BOOL := FALSE;      (* Linear servo Z-slide at fastening datum [bool] *)")
    lines.append("    bSpindleHeadRetracted         : BOOL := FALSE;      (* Linear servo Z-slide at upper park [bool] *)")
    lines.append("    rZSlidePosition_mm            : REAL := 0.0;        (* Multi-spindle head Z-axis linear encoder [mm] *)")
    lines.append("    rZSlideForce_kN               : REAL := 0.0;        (* Axial spindle head engagement thrust [kN] *)")
    lines.append("    udiChassisVINHash             : UDINT := 0;         (* 32-bit MES chassis VIN traceability hash [id] *)")
    lines.append("    iRecipeVariantID              : INT := 1;           (* Chassis powertrain variant recipe selector [id] *)")
    lines.append("")
    lines.append("    (* --- Tightening Recipe Targets & Multi-Stage Process Parameters --- *)")
    lines.append("    rTargetTorque_Nm              : REAL := 320.0;      (* Nominal final joint tightening torque [Nm] *)")
    lines.append("    rTorqueTolPlus_Nm             : REAL := 16.0;       (* Upper final torque tolerance (+5%) [Nm] *)")
    lines.append("    rTorqueTolMinus_Nm            : REAL := 16.0;       (* Lower final torque tolerance (-5%) [Nm] *)")
    lines.append("    rSnugTorque_Nm                : REAL := 95.0;       (* Snug-threshold alignment torque [Nm] *)")
    lines.append("    rTargetAngleAfterSnug_deg     : REAL := 135.0;      (* Plastic/yield target turn angle post-snug [deg] *)")
    lines.append("    rAngleTolPlus_deg             : REAL := 18.0;       (* Upper turn angle tolerance window [deg] *)")
    lines.append("    rAngleTolMinus_deg            : REAL := 15.0;       (* Lower turn angle tolerance window [deg] *)")
    lines.append("    rRundownSpeed_rpm             : REAL := 380.0;      (* High-speed free-rundown spindle speed [rpm] *)")
    lines.append("    rFinalTightenSpeed_rpm        : REAL := 35.0;       (* Final torque/angle precision ramp speed [rpm] *)")
    lines.append("    rTargetClampLoad_kN           : REAL := 112.0;      (* Target axial bolt preload clamp force [kN] *)")
    lines.append("    rMaxCycleTime_ms              : REAL := 14500.0;    (* Station takt time watchdog ceiling [ms] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Triad 1: Hydraulic Fixture Clamping Pressure [bar] --- *)")
    lines.append("    rClampPress_ChA_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor A [bar] *)")
    lines.append("    rClampPress_ChB_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor B [bar] *)")
    lines.append("    rClampPress_ChC_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor C [bar] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Triad 2: Spindle Gearbox & Drive Cooling Temperature [deg C] --- *)")
    lines.append("    rSpindleTemp_ChA_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter A [deg C] *)")
    lines.append("    rSpindleTemp_ChB_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter B [deg C] *)")
    lines.append("    rSpindleTemp_ChC_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter C [deg C] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Triad 3: Common DC Servo Bus Load Utilization [%] --- *)")
    lines.append("    rDCBusLoad_ChA_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor A [%] *)")
    lines.append("    rDCBusLoad_ChB_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor B [%] *)")
    lines.append("    rDCBusLoad_ChC_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor C [%] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Triad 4: Subframe Fixture Datum Seating Load Cell [kN] --- *)")
    lines.append("    rDatumForce_ChA_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge A [kN] *)")
    lines.append("    rDatumForce_ChB_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge B [kN] *)")
    lines.append("    rDatumForce_ChC_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge C [kN] *)")
    lines.append("")
    lines.append("    (* --- Per-Spindle (1..8) Redundant Torque, Angle, Current, Vibration & Vision Inputs --- *)")
    for s in range(1, 9):
        lines.append(f"    (* Spindle {s} Sensors & Vision Engagement *)")
        lines.append(f"    rSp{s}_TorquePri_Nm          : REAL := 0.0;        (* Sp{s} primary strain-gauge reaction torque [Nm] *)")
        lines.append(f"    rSp{s}_TorqueSec_Nm          : REAL := 0.0;        (* Sp{s} redundant check transducer torque [Nm] *)")
        lines.append(f"    rSp{s}_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp{s} servo Iq current-derived torque [Nm] *)")
        lines.append(f"    rSp{s}_AnglePri_deg          : REAL := 0.0;        (* Sp{s} primary dual-speed resolver angle [deg] *)")
        lines.append(f"    rSp{s}_AngleSec_deg          : REAL := 0.0;        (* Sp{s} redundant optical encoder angle [deg] *)")
        lines.append(f"    rSp{s}_AngleMotor_deg        : REAL := 0.0;        (* Sp{s} gearbox-scaled motor resolver angle [deg] *)")
        lines.append(f"    rSp{s}_Speed_rpm             : REAL := 0.0;        (* Sp{s} instantaneous spindle speed [rpm] *)")
        lines.append(f"    rSp{s}_MotorTemp_degC        : REAL := 40.0;       (* Sp{s} stator winding Pt1000 temperature [deg C] *)")
        lines.append(f"    rSp{s}_SocketDepth_mm        : REAL := 0.0;        (* Sp{s} spring-loaded socket telescopic stroke [mm] *)")
        lines.append(f"    rSp{s}_VisionConf_pct        : REAL := 99.0;       (* Sp{s} 3D structured-light socket align score [%] *)")
        lines.append(f"    rSp{s}_VisionOffset_mm       : REAL := 0.1;        (* Sp{s} radial bolt-head coaxial eccentricity [mm] *)")
        lines.append(f"    bSp{s}_DriveReady            : BOOL := TRUE;       (* Sp{s} servo drive power stage healthy [bool] *)")
        lines.append(f"    bSp{s}_DriveFault            : BOOL := FALSE;      (* Sp{s} servo drive hardware fault active [bool] *)")
    lines.append("")
    lines.append("    (* --- ISO 13849-1 Category 4 PL e Dual-Channel Safety Inputs --- *)")
    lines.append("    bSIF_EStop_ChA                : BOOL := TRUE;       (* Dual-channel E-Stop loop A (TRUE=Healthy) [bool] *)")
    lines.append("    bSIF_EStop_ChB                : BOOL := TRUE;       (* Dual-channel E-Stop loop B (TRUE=Healthy) [bool] *)")
    lines.append("    bSIF_LightCurtain_OSSD1       : BOOL := TRUE;       (* Front operator load light curtain OSSD1 [bool] *)")
    lines.append("    bSIF_LightCurtain_OSSD2       : BOOL := TRUE;       (* Front operator load light curtain OSSD2 [bool] *)")
    lines.append("    bSIF_GateLock_ChA             : BOOL := TRUE;       (* Maintenance perimeter door interlock Ch A [bool] *)")
    lines.append("    bSIF_GateLock_ChB             : BOOL := TRUE;       (* Maintenance perimeter door interlock Ch B [bool] *)")
    lines.append("    bSIF_TwoHandRun_ChA           : BOOL := TRUE;       (* Operator cycle-initiation / safe-enable Ch A [bool] *)")
    lines.append("    bSIF_TwoHandRun_ChB           : BOOL := TRUE;       (* Operator cycle-initiation / safe-enable Ch B [bool] *)")
    lines.append("    bSIF_EDM_ContactorFbk         : BOOL := TRUE;       (* External Device Monitoring NC mirror contact [bool] *)")
    lines.append("    bSIF_STO_Confirmed_ChA        : BOOL := FALSE;      (* Safe Torque Off drive status feedback Ch A [bool] *)")
    lines.append("    bSIF_STO_Confirmed_ChB        : BOOL := FALSE;      (* Safe Torque Off drive status feedback Ch B [bool] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* --- PackML State & Execution Outputs --- *)")
    lines.append("    iPackML_State                 : INT := 2;           (* Current ISA-TR88 PackML state ID [enum] *)")
    lines.append("    iStationSubStep               : INT := 0;           (* Deterministic fastening sequence step [enum] *)")
    lines.append("    bStationReady                 : BOOL := FALSE;      (* Station Idle & primed for chassis cycle [bool] *)")
    lines.append("    bCycleActive                  : BOOL := FALSE;      (* Fastening sequence currently executing [bool] *)")
    lines.append("    bCyclePassOK                  : BOOL := FALSE;      (* All 8 spindles passed VDI/VDE 2862 Class A [bool] *)")
    lines.append("    bCycleFailNOK                 : BOOL := FALSE;      (* One or more joints failed fastening audit [bool] *)")
    lines.append("    rActualCycleTime_ms           : REAL := 0.0;        (* Measured chassis fastening cycle time [ms] *)")
    lines.append("    udiCompletedChassisCount      : UDINT := 0;         (* Cumulative subframe assemblies processed [cnt] *)")
    lines.append("")
    lines.append("    (* --- Physical Station & Fixture Actuator Commands --- *)")
    lines.append("    bCmdFixtureClamp              : BOOL := FALSE;      (* Command hydraulic subframe clamp valve [bool] *)")
    lines.append("    bCmdFixtureUnclamp            : BOOL := FALSE;      (* Command hydraulic subframe unclamp valve [bool] *)")
    lines.append("    rCmdZSlidePos_mm              : REAL := 0.0;        (* Multi-spindle Z-head position setpoint [mm] *)")
    lines.append("    rCmdZSlideSpeed_mm_s          : REAL := 0.0;        (* Multi-spindle Z-head velocity setpoint [mm/s] *)")
    lines.append("    rCmdClampPress_bar            : REAL := 165.0;      (* Proportional hydraulic clamp pressure command [bar] *)")
    lines.append("")
    lines.append("    (* --- Per-Spindle (1..8) Servo Commands & Final Joint Metrics --- *)")
    for s in range(1, 9):
        lines.append(f"    rCmdSp{s}_TorqueLimit_Nm       : REAL := 0.0;        (* Sp{s} MPC-computed torque limit command [Nm] *)")
        lines.append(f"    rCmdSp{s}_Speed_rpm            : REAL := 0.0;        (* Sp{s} velocity reference command [rpm] *)")
        lines.append(f"    bCmdSp{s}_DriveEnable          : BOOL := FALSE;      (* Sp{s} servo drive run enable [bool] *)")
        lines.append(f"    rOutSp{s}_FinalTorque_Nm       : REAL := 0.0;        (* Sp{s} latched final peak torque [Nm] *)")
        lines.append(f"    rOutSp{s}_FinalAngle_deg       : REAL := 0.0;        (* Sp{s} latched post-snug turn angle [deg] *)")
        lines.append(f"    rOutSp{s}_EstClampLoad_kN      : REAL := 0.0;        (* Sp{s} observer-estimated bolt preload [kN] *)")
        lines.append(f"    rOutSp{s}_SPC_Cpk              : REAL := 0.0;        (* Sp{s} rolling 50-chassis Cpk capability [idx] *)")
        lines.append(f"    bOutSp{s}_JointOK              : BOOL := FALSE;      (* Sp{s} individual joint OK verdict [bool] *)")
        lines.append(f"    bOutSp{s}_JointNOK             : BOOL := FALSE;      (* Sp{s} individual joint NOK verdict [bool] *)")
    lines.append("")
    lines.append("    (* --- Safety, Alarm & 32-Bit Telemetry Registers --- *)")
    lines.append("    bSafeStop_STO_Cmd             : BOOL := FALSE;      (* Cat 4 PL e dual-channel STO output (FALSE=Trip) [bool] *)")
    lines.append("    bSafeStop_SS1_Cmd             : BOOL := FALSE;      (* Cat 4 PL e controlled ramp-stop SS1 request [bool] *)")
    lines.append("    bSafetyHealthy                : BOOL := FALSE;      (* Overall SIS Cat 4 PL e interlock healthy [bool] *)")
    lines.append("    bAlarmActiveAny               : BOOL := FALSE;      (* Any ISA-18.2 alarm active [bool] *)")
    lines.append("    bAlarmCriticalTrip            : BOOL := FALSE;      (* Priority 1/2 critical trip active [bool] *)")
    lines.append("    dwStationStatus               : DWORD := 16#0;      (* 32-bit packed PackML & station status word [bits] *)")
    lines.append("    dwSafetyDiag                  : DWORD := 16#0;      (* 32-bit packed Cat 4 PL e SIF diagnostic word [bits] *)")
    lines.append("    dwTMRHealth                   : DWORD := 16#0;      (* 32-bit packed 2oo3 TMR triad health word [bits] *)")
    lines.append("    dwSpindleStatus1_4            : DWORD := 16#0;      (* 32-bit packed spindles 1..4 pass/fail/fault [bits] *)")
    lines.append("    dwSpindleStatus5_8            : DWORD := 16#0;      (* 32-bit packed spindles 5..8 pass/fail/fault [bits] *)")
    lines.append("    dwAlarmSummary1               : DWORD := 16#0;      (* 32-bit packed ISA-18.2 alarm register 1 [bits] *)")
    lines.append("    dwAlarmSummary2               : DWORD := 16#0;      (* 32-bit packed ISA-18.2 alarm register 2 [bits] *)")
    lines.append("    dwSPCStatus                   : DWORD := 16#0;      (* 32-bit packed rolling SPC capability status [bits] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR (Internal state, matrices, MPC, TMR, Observer, Alarms, Safety, SPC)
    lines.append("VAR")
    lines.append("    (* === 1. Initialization & Scan Time Conversion === *)")
    lines.append("    bInitialized                  : BOOL := FALSE;      (* Cold-start matrix & parameter init flag [bool] *)")
    lines.append("    rDt_s                         : REAL := 0.002;      (* Discrete sample step Ts [s] *)")
    lines.append("    iIdx                          : INT := 0;           (* Generic loop index [cnt] *)")
    lines.append("    jIdx                          : INT := 0;           (* Generic inner loop index [cnt] *)")
    lines.append("    kIdx                          : INT := 0;           (* Generic third loop index [cnt] *)")
    lines.append("")
    lines.append("    (* === 2. 2oo3 TMR Voting Structures (4 Station Triads + 8 Spindle Triads) === *)")
    for t_name, t_unit in [
        ("ClampPress", "bar"),
        ("SpindleTemp", "deg C"),
        ("DCBusLoad", "pct"),
        ("DatumForce", "kN"),
    ]:
        lines.append(f"    (* Triad: {t_name} [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_Voted          : REAL := 0.0;        (* 2oo3 median/mean voted value [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_Tol            : REAL := 5.0;        (* Discrepancy threshold [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_DiscrepTmr_ms  : REAL := 0.0;        (* Discrepancy persistence timer [ms] *)")
        lines.append(f"    iTMR_{t_name}_Mode           : INT := 3;           (* 3=3oo3, 2=2oo2_Degraded, 1=1oo1_Crit, 0=Fault [enum] *)")
        lines.append(f"    bTMR_{t_name}_FaultA         : BOOL := FALSE;      (* Channel A isolated fault [bool] *)")
        lines.append(f"    bTMR_{t_name}_FaultB         : BOOL := FALSE;      (* Channel B isolated fault [bool] *)")
        lines.append(f"    bTMR_{t_name}_FaultC         : BOOL := FALSE;      (* Channel C isolated fault [bool] *)")
        lines.append(f"    bTMR_{t_name}_Trip           : BOOL := FALSE;      (* Triad total loss of redundancy trip [bool] *)")
        lines.append(f"    rTMR_{t_name}_DiffAB         : REAL := 0.0;        (* |ChA - ChB| discrepancy [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_DiffBC         : REAL := 0.0;        (* |ChB - ChC| discrepancy [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_DiffAC         : REAL := 0.0;        (* |ChA - ChC| discrepancy [{t_unit}] *)")
        lines.append(f"    rTMR_{t_name}_PrevVoted      : REAL := 0.0;        (* Previous scan voted value for bumpless slew [{t_unit}] *)")
    lines.append("")
    lines.append("    (* Per-Spindle Torque & Angle 2oo3 Voting & Vision Engagement Buffers *)")
    for s in range(1, 9):
        lines.append(f"    rSp{s}_Torq_Voted_Nm         : REAL := 0.0;        (* Sp{s} 2oo3 voted tightening torque [Nm] *)")
        lines.append(f"    rSp{s}_Ang_Voted_deg         : REAL := 0.0;        (* Sp{s} 2oo3 voted rotation angle [deg] *)")
        lines.append(f"    rSp{s}_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp{s} torque discrepancy timer [ms] *)")
        lines.append(f"    rSp{s}_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp{s} angle discrepancy timer [ms] *)")
        lines.append(f"    iSp{s}_Torq_TMR_Mode         : INT := 3;           (* Sp{s} torque redundancy mode (3/2/1/0) [enum] *)")
        lines.append(f"    iSp{s}_Ang_TMR_Mode          : INT := 3;           (* Sp{s} angle redundancy mode (3/2/1/0) [enum] *)")
        lines.append(f"    bSp{s}_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp{s} torque sensor loss trip [bool] *)")
        lines.append(f"    bSp{s}_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp{s} angle sensor loss trip [bool] *)")
        lines.append(f"    bSp{s}_SocketEngaged         : BOOL := FALSE;      (* Sp{s} mechanical+vision socket seat OK [bool] *)")
        lines.append(f"    bSp{s}_CrossThreadFault      : BOOL := FALSE;      (* Sp{s} cross-thread / galling fault latched [bool] *)")
        lines.append(f"    rSp{s}_VisionDebTmr_ms       : REAL := 0.0;        (* Sp{s} vision alignment stability timer [ms] *)")
    lines.append("")

    lines.append("    (* === 3. 8x8 Discrete Cyber-Physical State-Space Matrices (A, B, C, D, L_obs) === *)")
    lines.append("    (* State vector x[1..8]: Spindles 1..8 coupled elastic preload & torsional torque states [Nm] *)")
    lines.append("    (* Input vector u[1..8]: Spindles 1..8 servo electromagnetic torque commands [Nm] *)")
    lines.append("    (* Output vector y[1..8]: Spindles 1..8 predicted joint reaction torques [Nm] *)")
    lines.append("    aMat_A                        : ARRAY[1..8, 1..8] OF REAL;")
    lines.append("    aMat_B                        : ARRAY[1..8, 1..8] OF REAL;")
    lines.append("    aMat_C                        : ARRAY[1..8, 1..8] OF REAL;")
    lines.append("    aMat_D                        : ARRAY[1..8, 1..8] OF REAL;")
    lines.append("    aMat_L_Obs                    : ARRAY[1..8, 1..8] OF REAL;  (* Luenberger observer correction gain *)")
    lines.append("    aVec_X                        : ARRAY[1..8] OF REAL;        (* Current state estimate x[k] [Nm] *)")
    lines.append("    aVec_X_Next                   : ARRAY[1..8] OF REAL;        (* Propagated state x[k+1] [Nm] *)")
    lines.append("    aVec_U                        : ARRAY[1..8] OF REAL;        (* Applied control torque u[k] [Nm] *)")
    lines.append("    aVec_Y_Hat                    : ARRAY[1..8] OF REAL;        (* Observer output prediction y_hat[k] [Nm] *)")
    lines.append("    aVec_Y_Meas                   : ARRAY[1..8] OF REAL;        (* 2oo3 voted measured torque y[k] [Nm] *)")
    lines.append("    aVec_Innov                    : ARRAY[1..8] OF REAL;        (* Observer innovation y - y_hat [Nm] *)")
    lines.append("    rObserverResidualNorm_Nm      : REAL := 0.0;                (* L2 norm of state-space innovation [Nm] *)")
    lines.append("")

    lines.append("    (* === 4. Dynamic Stick-Slip Friction & Bolt Clamp Load Observer (Spindles 1..8) === *)")
    for s in range(1, 9):
        lines.append(f"    rSp{s}_MuThread              : REAL := 0.125;      (* Sp{s} estimated thread friction coeff [ratio] *)")
        lines.append(f"    rSp{s}_MuUnderhead           : REAL := 0.130;      (* Sp{s} estimated bearing-face friction [ratio] *)")
        lines.append(f"    rSp{s}_StribeckFactor        : REAL := 1.0;        (* Sp{s} Stribeck stick-slip velocity multiplier [ratio] *)")
        lines.append(f"    rSp{s}_EstClampLoad_kN       : REAL := 0.0;        (* Sp{s} real-time bolt axial tension [kN] *)")
        lines.append(f"    rSp{s}_PrevTorque_Nm         : REAL := 0.0;        (* Sp{s} previous scan torque for dT/dTheta [Nm] *)")
        lines.append(f"    rSp{s}_PrevAngle_deg         : REAL := 0.0;        (* Sp{s} previous scan angle for dT/dTheta [deg] *)")
        lines.append(f"    rSp{s}_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp{s} instantaneous gradient dT/dTheta [Nm/deg] *)")
        lines.append(f"    rSp{s}_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp{s} prior gradient for yield detection [Nm/deg] *)")
        lines.append(f"    rSp{s}_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp{s} second derivative d2T/dTheta2 [Nm/deg2] *)")
        lines.append(f"    rSp{s}_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp{s} rundown prevailing torque baseline [Nm] *)")
        lines.append(f"    rSp{s}_StickSlipIndex        : REAL := 0.0;        (* Sp{s} high-freq torque chatter index [Nm] *)")
        lines.append(f"    rSp{s}_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp{s} absolute angle captured at snug [deg] *)")
        lines.append(f"    rSp{s}_AnglePostSnug_deg     : REAL := 0.0;        (* Sp{s} net angle turned after snug threshold [deg] *)")
        lines.append(f"    bSp{s}_SnugReached           : BOOL := FALSE;      (* Sp{s} snug torque threshold reached [bool] *)")
        lines.append(f"    bSp{s}_YieldDetected         : BOOL := FALSE;      (* Sp{s} bolt elastic-plastic yield detected [bool] *)")
        lines.append(f"    bSp{s}_StageComplete         : BOOL := FALSE;      (* Sp{s} individual tightening complete [bool] *)")
        lines.append(f"    iSp{s}_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)")
    lines.append("")

    lines.append("    (* === 5. Receding-Horizon MPC (N=8) Cost Matrices & Unrolled Trajectory Arrays === *)")
    lines.append("    aMat_MPC_Q                    : ARRAY[1..8, 1..8] OF REAL;  (* Stage tracking error penalty Q *)")
    lines.append("    aMat_MPC_R                    : ARRAY[1..8, 1..8] OF REAL;  (* Control effort penalty R *)")
    lines.append("    aMat_MPC_P                    : ARRAY[1..8, 1..8] OF REAL;  (* Terminal state penalty P *)")
    lines.append("    aMPC_Y_Ref                    : ARRAY[1..8, 1..8] OF REAL;  (* Reference trajectory [horizon 1..8, ch 1..8] [Nm] *)")
    lines.append("    aMPC_X_Pred                   : ARRAY[0..8, 1..8] OF REAL;  (* Predicted state trajectory [0..8, 1..8] [Nm] *)")
    lines.append("    aMPC_Y_Pred                   : ARRAY[1..8, 1..8] OF REAL;  (* Predicted output trajectory [1..8, 1..8] [Nm] *)")
    lines.append("    aMPC_U_Plan                   : ARRAY[1..8, 1..8] OF REAL;  (* Planned control sequence [1..8, 1..8] [Nm] *)")
    lines.append("    aMPC_U_Prev                   : ARRAY[1..8] OF REAL;        (* Prior scan applied control u[k-1] [Nm] *)")
    lines.append("    aMPC_Grad_U                   : ARRAY[1..8, 1..8] OF REAL;  (* PGD objective gradient dJ/dU [Nm] *)")
    lines.append("    aMPC_Lambda                   : ARRAY[1..8, 1..8] OF REAL;  (* Adjoint co-state sensitivity vector *)")
    lines.append("    rMPC_TotalCost_J              : REAL := 0.0;                (* Evaluated quadratic MPC cost J *)")
    lines.append("    rMPC_StepSize_Alpha           : REAL := 0.045;              (* PGD gradient descent step alpha *)")
    lines.append("    rMPC_U_Min_Nm                 : REAL := 0.0;                (* Minimum spindle torque constraint [Nm] *)")
    lines.append("    rMPC_U_Max_Nm                 : REAL := 400.0;              (* Maximum spindle torque rating [Nm] *)")
    lines.append("    rMPC_DeltaU_Max_Nm            : REAL := 18.0;               (* Per-scan actuator torque slew limit [Nm] *)")
    lines.append("    rMPC_SubframeTwistErr_Nm      : REAL := 0.0;                (* Cross-diagonal subframe torque imbalance [Nm] *)")
    lines.append("")

    lines.append("    (* === 6. 17-State PackML FSM & Production Sequence Timers === *)")
    lines.append("    iPrevPackML_State             : INT := 2;           (* Previous scan PackML state [enum] *)")
    lines.append("    rPackML_StateDwell_ms         : REAL := 0.0;        (* Time spent in current PackML state [ms] *)")
    lines.append("    rSubStepDwell_ms              : REAL := 0.0;        (* Time spent in current Execute sub-step [ms] *)")
    lines.append("    rCycleTimer_ms                : REAL := 0.0;        (* Active chassis fastening cycle stopwatch [ms] *)")
    lines.append("    rPostHoldDwell_ms             : REAL := 0.0;        (* Relaxation torque hold verification timer [ms] *)")
    lines.append("    bAllSpindlesSnug              : BOOL := FALSE;      (* Synchronous barrier: all 8 at snug torque [bool] *)")
    lines.append("    bAllSpindlesDone              : BOOL := FALSE;      (* Synchronous barrier: all 8 finished [bool] *)")
    lines.append("    bAnySpindleNOK                : BOOL := FALSE;      (* Synchronous fault: any spindle failed [bool] *)")
    lines.append("    bCmdStartPrev                 : BOOL := FALSE;      (* Edge detect previous Start cmd [bool] *)")
    lines.append("    bCmdResetPrev                 : BOOL := FALSE;      (* Edge detect previous Reset cmd [bool] *)")
    lines.append("")

    lines.append("    (* === 7. ANSI/ISA-18.2 Alarm Matrix Variables === *)")
    # 16 station alarms + 32 spindle alarms (4 per spindle) = 48 structured ISA-18.2 alarms
    station_alarms = [
        ("ALM_ClampPress", "Hydraulic Clamp Pressure", "bar"),
        ("ALM_SpindleTemp", "Spindle Manifold Temperature", "deg C"),
        ("ALM_DCBusLoad", "Common DC Servo Bus Load", "pct"),
        ("ALM_DatumForce", "Subframe Datum Seating Force", "kN"),
        ("ALM_CycleTime", "Station Takt Cycle Overrun", "ms"),
        ("ALM_ObsResidual", "State-Space Observer Residual", "Nm"),
        ("ALM_TwistImbal", "Subframe Diagonal Torque Twist", "Nm"),
        ("ALM_TMR_Loss", "2oo3 Redundant Sensor Triad Loss", "cnt"),
    ]
    for aname, adesc, aunit in station_alarms:
        lines.append(f"    (* ISA-18.2 Station Alarm Group: {adesc} [{aunit}] *)")
        lines.append(f"    r{aname}_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [{aunit}] *)")
        lines.append(f"    r{aname}_H_Lim               : REAL := 0.0;        (* High advisory setpoint [{aunit}] *)")
        lines.append(f"    r{aname}_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [{aunit}] *)")
        lines.append(f"    r{aname}_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [{aunit}] *)")
        lines.append(f"    r{aname}_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [{aunit}] *)")
        lines.append(f"    r{aname}_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)")
        lines.append(f"    b{aname}_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)")
        lines.append(f"    b{aname}_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)")
        lines.append(f"    b{aname}_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)")
        lines.append(f"    b{aname}_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)")
        lines.append(f"    b{aname}_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)")
        lines.append(f"    i{aname}_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)")
    lines.append("")
    for s in range(1, 9):
        lines.append(f"    (* ISA-18.2 Spindle {s} Alarm Group *)")
        lines.append(f"    rALM_Sp{s}_TorqDeb_ms         : REAL := 0.0;        (* Sp{s} torque window alarm debounce [ms] *)")
        lines.append(f"    rALM_Sp{s}_TempDeb_ms         : REAL := 0.0;        (* Sp{s} stator overtemp debounce [ms] *)")
        lines.append(f"    bALM_Sp{s}_OverTorque_HH      : BOOL := FALSE;      (* Sp{s} Hi-Hi torque trip [bool] *)")
        lines.append(f"    bALM_Sp{s}_UnderTorque_LL     : BOOL := FALSE;      (* Sp{s} Lo-Lo torque trip [bool] *)")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_H    : BOOL := FALSE;      (* Sp{s} stator temp High alarm [bool] *)")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp{s} stator temp Hi-Hi trip [bool] *)")
        lines.append(f"    bALM_Sp{s}_StickSlip_H        : BOOL := FALSE;      (* Sp{s} stick-slip chatter alarm [bool] *)")
        lines.append(f"    bALM_Sp{s}_VisionAlign_H      : BOOL := FALSE;      (* Sp{s} socket vision offset alarm [bool] *)")
        lines.append(f"    bALM_Sp{s}_Acked              : BOOL := TRUE;       (* Sp{s} alarm acknowledge state [bool] *)")
    lines.append("")

    lines.append("    (* === 8. ISO 13849-1 Category 4 PL e SIF Internal Monitors === *)")
    lines.append("    rSIF_EStop_Discrep_ms         : REAL := 0.0;        (* E-Stop Ch A/B discrepancy timer [ms] *)")
    lines.append("    rSIF_LightCurt_Discrep_ms     : REAL := 0.0;        (* OSSD 1/2 discrepancy timer [ms] *)")
    lines.append("    rSIF_Gate_Discrep_ms          : REAL := 0.0;        (* Guard lock Ch A/B discrepancy timer [ms] *)")
    lines.append("    rSIF_TwoHand_Discrep_ms       : REAL := 0.0;        (* Two-hand Ch A/B discrepancy timer [ms] *)")
    lines.append("    rSIF_SS1_RampTimer_ms         : REAL := 0.0;        (* Safe Stop 1 controlled ramp window [ms] *)")
    lines.append("    rSIF_EDM_FeedbackTmr_ms       : REAL := 0.0;        (* Contactor EDM verification timer [ms] *)")
    lines.append("    bSIF_EStop_DiscrepFault       : BOOL := FALSE;      (* Latched E-Stop cross-channel fault [bool] *)")
    lines.append("    bSIF_LightCurt_DiscrepFault   : BOOL := FALSE;      (* Latched OSSD cross-channel fault [bool] *)")
    lines.append("    bSIF_Gate_DiscrepFault        : BOOL := FALSE;      (* Latched Guard Lock discrepancy fault [bool] *)")
    lines.append("    bSIF_TwoHand_DiscrepFault     : BOOL := FALSE;      (* Latched Two-hand discrepancy fault [bool] *)")
    lines.append("    bSIF_EDM_Fault                : BOOL := FALSE;      (* Latched Contactor EDM weld fault [bool] *)")
    lines.append("    bSIF_LatchedTrip              : BOOL := FALSE;      (* Latched Cat 4 PL e safety trip [bool] *)")
    lines.append("    bSIF_ResetPrev                : BOOL := FALSE;      (* Previous scan manual safety reset [bool] *)")
    lines.append("    bSIF_ResetRisingEdge          : BOOL := FALSE;      (* Qualified rising-edge reset pulse [bool] *)")
    lines.append("")

    lines.append("    (* === 9. Rolling 50-Chassis SPC Capability Buffers (Spindles 1..8) === *)")
    lines.append("    aSPC_Torque_Hist              : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis final torque ring buffer [Nm] *)")
    lines.append("    aSPC_Angle_Hist               : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis final angle ring buffer [deg] *)")
    lines.append("    aSPC_Clamp_Hist               : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis clamp load ring buffer [kN] *)")
    lines.append("    iSPC_WritePtr                 : INT := 1;           (* Circular buffer write index (1..50) [idx] *)")
    lines.append("    iSPC_SampleCount              : INT := 0;           (* Valid samples in buffer (0..50) [cnt] *)")
    lines.append("    bSPC_TriggerLogPrev           : BOOL := FALSE;      (* Edge detect for cycle completion logging [bool] *)")
    for s in range(1, 9):
        lines.append(f"    rSPC_Sp{s}_MeanTorq_Nm        : REAL := 0.0;        (* Sp{s} rolling mean torque Xbar [Nm] *)")
        lines.append(f"    rSPC_Sp{s}_StdDevTorq_Nm      : REAL := 0.0;        (* Sp{s} rolling sample sigma [Nm] *)")
        lines.append(f"    rSPC_Sp{s}_Cp                 : REAL := 0.0;        (* Sp{s} process potential Cp [idx] *)")
        lines.append(f"    rSPC_Sp{s}_Cpk                : REAL := 0.0;        (* Sp{s} process capability Cpk [idx] *)")
        lines.append(f"    rSPC_Sp{s}_MeanAngle_deg      : REAL := 0.0;        (* Sp{s} rolling mean angle [deg] *)")
        lines.append(f"    rSPC_Sp{s}_MeanClamp_kN       : REAL := 0.0;        (* Sp{s} rolling mean clamp load [kN] *)")
    lines.append("END_VAR")
    lines.append("")

    # Cold-start initialization block for matrices, MPC weights, and ISA-18.2 alarm thresholds
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 0: COLD-START MATRIX, MPC WEIGHT & ALARM THRESHOLD INITIALIZATION      *)")
    lines.append("(* ============================================================================ *)")
    lines.append("IF rScanTime_ms > 0.1 THEN")
    lines.append("    rDt_s := rScanTime_ms * 0.001;")
    lines.append("ELSE")
    lines.append("    rDt_s := 0.002;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* Populate 8x8 Coupled Subframe Torsional State-Space Matrices A, B, C, D, L_Obs *)")
    lines.append("    (* Diagonal represents per-spindle joint stiffness retention; off-diagonal represents subframe cross-coupling *)")
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                a_val = "0.9450"
                b_val = "0.0550"
                c_val = "1.0000"
                d_val = "0.0120"
                l_val = "0.3800"
            elif abs(i - j) == 1 or abs(i - j) == 4:
                # Adjacent or cross-rail coupled spindles
                a_val = "0.0085"
                b_val = "0.0025"
                c_val = "0.0000"
                d_val = "0.0000"
                l_val = "0.0250"
            else:
                a_val = "0.0015"
                b_val = "0.0005"
                c_val = "0.0000"
                d_val = "0.0000"
                l_val = "0.0050"
            lines.append(f"    aMat_A[{i},{j}] := {a_val}; aMat_B[{i},{j}] := {b_val}; aMat_C[{i},{j}] := {c_val}; aMat_D[{i},{j}] := {d_val}; aMat_L_Obs[{i},{j}] := {l_val};")
    lines.append("")
    lines.append("    (* Populate 8x8 MPC Quadratic Cost Matrices Q, R, P *)")
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                q_val = "12.500"
                r_val = "0.3500"
                p_val = "28.000"
            elif (i + j) % 2 == 0:
                q_val = "1.2500"
                r_val = "0.0000"
                p_val = "2.5000"
            else:
                q_val = "0.4500"
                r_val = "0.0000"
                p_val = "0.9000"
            lines.append(f"    aMat_MPC_Q[{i},{j}] := {q_val}; aMat_MPC_R[{i},{j}] := {r_val}; aMat_MPC_P[{i},{j}] := {p_val};")
    lines.append("")
    lines.append("    (* Initialize Station ISA-18.2 Alarm Trip Points & Deadbands *)")
    alarm_inits = [
        ("ALM_ClampPress", "210.0", "190.0", "145.0", "130.0", "3.0"),
        ("ALM_SpindleTemp", "85.0", "72.0", "10.0", "5.0", "2.0"),
        ("ALM_DCBusLoad", "95.0", "85.0", "5.0", "0.0", "2.5"),
        ("ALM_DatumForce", "45.0", "38.0", "18.0", "12.0", "1.5"),
        ("ALM_CycleTime", "15500.0", "14000.0", "0.0", "0.0", "200.0"),
        ("ALM_ObsResidual", "45.0", "28.0", "0.0", "0.0", "2.0"),
        ("ALM_TwistImbal", "35.0", "22.0", "0.0", "0.0", "1.5"),
        ("ALM_TMR_Loss", "2.0", "1.0", "0.0", "0.0", "0.1"),
    ]
    for aname, hh, h, l, ll, db in alarm_inits:
        lines.append(f"    r{aname}_HH_Lim := {hh}; r{aname}_H_Lim := {h}; r{aname}_L_Lim := {l}; r{aname}_LL_Lim := {ll}; r{aname}_Deadband := {db};")
    lines.append("")
    lines.append("    (* Initialize 2oo3 Triad Discrepancy Tolerances *)")
    lines.append("    rTMR_ClampPress_Tol  := 6.5;    (* Tolerance [bar] *)")
    lines.append("    rTMR_SpindleTemp_Tol := 3.5;    (* Tolerance [deg C] *)")
    lines.append("    rTMR_DCBusLoad_Tol   := 5.0;    (* Tolerance [%] *)")
    lines.append("    rTMR_DatumForce_Tol  := 2.5;    (* Tolerance [kN] *)")
    lines.append("")
    lines.append("    (* Zero-initialize State-Space, MPC & Rolling 50-Chassis SPC Buffers *)")
    for i in range(1, 9):
        lines.append(f"    aVec_X[{i}] := 0.0; aVec_X_Next[{i}] := 0.0; aVec_U[{i}] := 0.0; aVec_Y_Hat[{i}] := 0.0; aMPC_U_Prev[{i}] := 0.0;")
    lines.append("    FOR iIdx := 1 TO 8 DO")
    lines.append("        FOR jIdx := 1 TO 50 DO")
    lines.append("            aSPC_Torque_Hist[iIdx, jIdx] := 0.0;")
    lines.append("            aSPC_Angle_Hist[iIdx, jIdx]  := 0.0;")
    lines.append("            aSPC_Clamp_Hist[iIdx, jIdx]  := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    END_FOR;")
    lines.append("    bInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)
