"""
p1_vars.py
Generates FUNCTION_BLOCK header, VAR_INPUT, VAR_OUTPUT, and comprehensive VAR declarations.
"""
from p0_config import (
    FB_NAME, VAR_INPUTS, VAR_OUTPUTS, TMR_TRIADS,
    A_MAT, B_MAT, C_MAT, D_MAT, L_MAT,
    Q_DIAG, P_DIAG, R_DIAG, S_DIAG, U_MIN, U_MAX, DU_MAX,
    ISA_ALARMS
)

def generate_vars() -> str:
    lines = []
    lines.append(f"FUNCTION_BLOCK {FB_NAME}")
    lines.append("(* ============================================================================================================ *)")
    lines.append("(* LUMINA V7 CYBER-PHYSICAL AUTOMATION ARCHITECTURE — IEC 61131-3 STRUCTURED TEXT                              *)")
    lines.append("(* DOMAIN        : Automotive & Commercial Vehicles — Heavy Body-In-White (BIW) Stamping Automation            *)")
    lines.append("(* TARGET ASSET  : 2,500-Ton (25,000 kN) 5-Station Multi-Axis Mechanical Servo Transfer Stamping Press         *)")
    lines.append("(* ARCHITECTURE  : 10x 2oo3 TMR Triads + 8x8 Discrete State-Space Observer + N=8 Unrolled PGD-MPC              *)")
    lines.append("(*               : + 17-State OMAC PackML FSM + 32-Tag ANSI/ISA-18.2 Alarms + ISO 13849-1 Cat 4 / PL e SIS   *)")
    lines.append("(*               : + Rolling 50-Stroke SPC (Cp/Cpk/Nelson Rules) & 32-Bit Industrial Telemetry Registers       *)")
    lines.append("(* ============================================================================================================ *)")
    lines.append("")

    # VAR_INPUT
    lines.append("VAR_INPUT")
    for name, dtype, init_val, desc in VAR_INPUTS:
        lines.append(f"    {name} : {dtype} := {init_val}; (* {desc} *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    for name, dtype, init_val, desc in VAR_OUTPUTS:
        lines.append(f"    {name} : {dtype} := {init_val}; (* {desc} *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR
    lines.append("VAR")
    lines.append("    (* === SYSTEM TIMING & GENERAL HOUSEKEEPING === *)")
    lines.append("    rTs_sec : REAL := 0.002; (* Discrete sampling interval [s] *)")
    lines.append("    bInitialized : BOOL := FALSE; (* First-scan cold-start initialization flag *)")
    lines.append("    udiScanCounter : UDINT := 0; (* Monotonic PLC scan execution counter [-] *)")
    lines.append("    rPressUpTime_hr : REAL := 0.0; (* Cumulative servo press operating hours [hr] *)")
    lines.append("    rPrevCrankAngle_deg : REAL := 0.0; (* Previous scan crank angle for stroke wrap detection [deg] *)")
    lines.append("    bStrokeWrapPulse : BOOL := FALSE; (* One-scan pulse on TDC 360->0 deg transition *)")
    lines.append("    bBDCDetectedPulse : BOOL := FALSE; (* One-scan pulse when slide crosses BDC 180.0 deg *)")
    lines.append("    rStrokePeakTonnage_kN : REAL := 0.0; (* Peak forming load latched within current stroke [kN] *)")
    lines.append("    rStrokePeakCushForce_kN : REAL := 0.0; (* Peak die cushion force latched within current stroke [kN] *)")
    lines.append("    rStrokePeakXErr_mm : REAL := 0.0; (* Peak transfer X-axis sync error within current stroke [mm] *)")
    lines.append("    rStrokeBDCActual_mm : REAL := 800.0; (* Measured slide position at exact BDC [mm] *)")
    lines.append("    rStrokePeriod_ms : REAL := 2142.8; (* Measured time between consecutive TDC crossings [ms] *)")
    lines.append("    rStrokeTimer_ms : REAL := 0.0; (* Intra-stroke elapsed timer [ms] *)")
    lines.append("    rAbsEccMomentX_kNm : REAL := 0.0; (* Absolute X eccentric moment for alarm comparison [kNm] *)")
    lines.append("    rAbsEccMomentY_kNm : REAL := 0.0; (* Absolute Y eccentric moment for alarm comparison [kNm] *)")
    lines.append("    rAbsTransXErr_mm : REAL := 0.0; (* Absolute transfer X-axis sync error [mm] *)")
    lines.append("    rAbsTransZErr_mm : REAL := 0.0; (* Absolute transfer Z-axis sync error [mm] *)")
    lines.append("    rAbsServoTorque_Pct : REAL := 0.0; (* Absolute main servo motor torque [%] *)")
    lines.append("    rCornerSpread_kN : REAL := 0.0; (* Max-Min corner load spread across 4 uprights [kN] *)")
    lines.append("    rPressBedSpanX_m : REAL := 4.80; (* Effective center-to-center upright span X-axis [m] *)")
    lines.append("    rPressBedSpanY_m : REAL := 2.40; (* Effective center-to-center upright span Y-axis [m] *)")
    lines.append("    rCushionPistonArea_m2 : REAL := 0.014; (* Effective 4-cylinder die cushion hydraulic area [m2] *)")
    lines.append("")

    # Phase 1 TMR Variables
    lines.append("    (* === PHASE 1: 10-TRIAD 2oo3 TMR VOTING, DISCREPANCY TIMERS & HEALTH FLAGS === *)")
    for idx, t in enumerate(TMR_TRIADS, 1):
        nm = t["name"]
        u = t["unit"]
        lines.append(f"    (* Triad {idx}: {t['desc']} [{u}] *)")
        lines.append(f"    bTMR_{nm}_ValidA : BOOL := TRUE; (* Channel A range/wire-break health *)")
        lines.append(f"    bTMR_{nm}_ValidB : BOOL := TRUE; (* Channel B range/wire-break health *)")
        lines.append(f"    bTMR_{nm}_ValidC : BOOL := TRUE; (* Channel C range/wire-break health *)")
        lines.append(f"    rTMR_{nm}_DiffAB : REAL := 0.0; (* Absolute deviation |A - B| [{u}] *)")
        lines.append(f"    rTMR_{nm}_DiffBC : REAL := 0.0; (* Absolute deviation |B - C| [{u}] *)")
        lines.append(f"    rTMR_{nm}_DiffAC : REAL := 0.0; (* Absolute deviation |A - C| [{u}] *)")
        lines.append(f"    rTMR_{nm}_TmrAB_ms : REAL := 0.0; (* Discrepancy persistence timer A-B [ms] *)")
        lines.append(f"    rTMR_{nm}_TmrBC_ms : REAL := 0.0; (* Discrepancy persistence timer B-C [ms] *)")
        lines.append(f"    rTMR_{nm}_TmrAC_ms : REAL := 0.0; (* Discrepancy persistence timer A-C [ms] *)")
        lines.append(f"    bTMR_{nm}_FaultA : BOOL := FALSE; (* Latched fault isolation on Channel A *)")
        lines.append(f"    bTMR_{nm}_FaultB : BOOL := FALSE; (* Latched fault isolation on Channel B *)")
        lines.append(f"    bTMR_{nm}_FaultC : BOOL := FALSE; (* Latched fault isolation on Channel C *)")
        lines.append(f"    iTMR_{nm}_Mode : INT := 3; (* Active voting mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=FAIL *)")
        lines.append(f"    rTMR_{nm}_Voted : REAL := {t['fallback']}; (* Bumpless voted output [{u}] *)")
        lines.append(f"    rTMR_{nm}_PrevVoted : REAL := {t['fallback']}; (* Previous scan voted output for bumpless slew [{u}] *)")
        lines.append(f"    rTMR_{nm}_BumplessBias : REAL := 0.0; (* Smooth transfer bias during channel degradation [{u}] *)")
    lines.append("    iTMR_DegradedTriadCount : INT := 0; (* Total count of TMR triads below full 2oo3 redundancy *)")
    lines.append("    bTMR_CriticalLoss : BOOL := FALSE; (* At least one triad reached mode 0 total failure *)")
    lines.append("")

    # Phase 2 State-Space Matrices & Cam Variables
    lines.append("    (* === PHASE 2: 8x8 STATE-SPACE OBSERVER MATRICES & ELECTRONIC CAMMING VARIABLES === *)")
    for r in range(8):
        for c in range(8):
            lines.append(f"    cA_{r+1}_{c+1} : REAL := {A_MAT[r][c]:.6f}; (* State matrix A({r+1},{c+1}) [-] *)")
    for r in range(8):
        for c in range(8):
            lines.append(f"    cB_{r+1}_{c+1} : REAL := {B_MAT[r][c]:.6f}; (* Input matrix B({r+1},{c+1}) [-] *)")
    for r in range(8):
        for c in range(8):
            lines.append(f"    cC_{r+1}_{c+1} : REAL := {C_MAT[r][c]:.6f}; (* Output matrix C({r+1},{c+1}) [-] *)")
    for r in range(8):
        for c in range(8):
            lines.append(f"    cD_{r+1}_{c+1} : REAL := {D_MAT[r][c]:.6f}; (* Feedthrough matrix D({r+1},{c+1}) [-] *)")
    for r in range(8):
        for c in range(8):
            lines.append(f"    cL_{r+1}_{c+1} : REAL := {L_MAT[r][c]:.6f}; (* Luenberger observer gain L({r+1},{c+1}) [-] *)")

    for i in range(1, 9):
        lines.append(f"    rObs_x{i} : REAL := 0.0; (* Posterior estimated state x[{i}] *)")
        lines.append(f"    rObs_xPred{i} : REAL := 0.0; (* Prior predicted state x_pred[{i}] *)")
        lines.append(f"    rObs_yMeas{i} : REAL := 0.0; (* Scaled measurement vector y_meas[{i}] *)")
        lines.append(f"    rObs_yHat{i} : REAL := 0.0; (* Predicted output vector y_hat[{i}] *)")
        lines.append(f"    rObs_innov{i} : REAL := 0.0; (* Observer innovation e[{i}] = yMeas[{i}] - yHat[{i}] *)")
        lines.append(f"    rObs_uPrev{i} : REAL := 0.0; (* Applied control input u[{i}] from previous scan *)")

    lines.append("    rCamRefSlidePos_mm : REAL := 0.0; (* Electronic cam target slide vertical position [mm] *)")
    lines.append("    rCamRefSlideVel_mm_s : REAL := 0.0; (* Electronic cam target slide vertical velocity [mm/s] *)")
    lines.append("    rCamRefCushPos_mm : REAL := 0.0; (* Electronic cam target die cushion position [mm] *)")
    lines.append("    rCamRefCushPress_bar : REAL := 120.0; (* Electronic cam target cushion pressure [bar] *)")
    lines.append("    rCamRefTransX_mm : REAL := 0.0; (* Electronic cam target transfer bar X position [mm] *)")
    lines.append("    rCamRefTransY_mm : REAL := 0.0; (* Electronic cam target transfer bar Y clamp position [mm] *)")
    lines.append("    rCamRefTransZ_mm : REAL := 0.0; (* Electronic cam target transfer bar Z lift position [mm] *)")
    lines.append("    rCamPhaseNorm : REAL := 0.0; (* Normalized cam spline parameter s in [0.0..1.0] [-] *)")
    lines.append("    rCamPolyS2 : REAL := 0.0; (* Polynomial s^2 term [-] *)")
    lines.append("    rCamPolyS3 : REAL := 0.0; (* Polynomial s^3 term [-] *)")
    lines.append("    rCamPolyS4 : REAL := 0.0; (* Polynomial s^4 term [-] *)")
    lines.append("    rCamPolyS5 : REAL := 0.0; (* Polynomial s^5 term [-] *)")
    lines.append("    rCamEccOmega_rad_s : REAL := 0.0; (* Target eccentric angular velocity [rad/s] *)")
    lines.append("    rCamLinkKinRatio : REAL := 1.0; (* Eccentric link-drive mechanical advantage ratio [-] *)")
    lines.append("    rCamCushionPreAccel_bar : REAL := 0.0; (* Cushion pre-acceleration pressure feedforward [bar] *)")
    lines.append("    bTransferCollisionWindowSafe : BOOL := TRUE; (* True when crank angle allows transfer bar entry *)")
    lines.append("")

    # Phase 3 MPC Variables (Unrolled N=8, 8 states, 8 inputs)
    lines.append("    (* === PHASE 3: RECEDING-HORIZON MPC (N=8) UNROLLED PGD SOLVER VARIABLES === *)")
    for i in range(1, 9):
        lines.append(f"    cMPC_Q{i} : REAL := {Q_DIAG[i-1]:.4f}; (* State tracking weight Q({i},{i}) [-] *)")
        lines.append(f"    cMPC_P{i} : REAL := {P_DIAG[i-1]:.4f}; (* Terminal Riccati weight P({i},{i}) [-] *)")
        lines.append(f"    cMPC_R{i} : REAL := {R_DIAG[i-1]:.4f}; (* Control effort weight R({i},{i}) [-] *)")
        lines.append(f"    cMPC_S{i} : REAL := {S_DIAG[i-1]:.4f}; (* Slew-rate penalty weight S({i},{i}) [-] *)")
        lines.append(f"    cMPC_Umin{i} : REAL := {U_MIN[i-1]:.4f}; (* Lower box limit u_min[{i}] *)")
        lines.append(f"    cMPC_Umax{i} : REAL := {U_MAX[i-1]:.4f}; (* Upper box limit u_max[{i}] *)")
        lines.append(f"    cMPC_DUmax{i} : REAL := {DU_MAX[i-1]:.4f}; (* Max per-step slew rate du_max[{i}] *)")
        lines.append(f"    rMPC_URef{i} : REAL := 0.0; (* Steady-state feedforward control reference u_ref[{i}] *)")

    lines.append("    rMPC_AlphaStep : REAL := 0.00045; (* PGD fixed step size alpha [-] *)")
    lines.append("    rMPC_Disturb1 : REAL := 0.0; (* Estimated forming disturbance on slide pos [mm] *)")
    lines.append("    rMPC_Disturb2 : REAL := 0.0; (* Estimated forming disturbance on slide vel [mm/s] *)")
    lines.append("    rMPC_Disturb5 : REAL := 0.0; (* Estimated cushion oil compressibility disturbance [bar] *)")
    lines.append("    rMPC_GradNorm : REAL := 0.0; (* KKT projected gradient L2 residual [-] *)")
    lines.append("    rMPC_CostStage : REAL := 0.0; (* Stage quadratic cost accumulator [-] *)")
    lines.append("    rMPC_CostTerm : REAL := 0.0; (* Terminal quadratic cost accumulator [-] *)")
    lines.append("    rMPC_CostSlew : REAL := 0.0; (* Control slew quadratic cost accumulator [-] *)")

    for k in range(0, 9):
        for i in range(1, 9):
            lines.append(f"    rMPC_X_k{k}_{i} : REAL := 0.0; (* Predicted state x_{i} at horizon step k={k} *)")
            lines.append(f"    rMPC_Xref_k{k}_{i} : REAL := 0.0; (* Reference state x_ref_{i} at horizon step k={k} *)")
            lines.append(f"    rMPC_Lam_k{k}_{i} : REAL := 0.0; (* Adjoint costate lambda_{i} at horizon step k={k} *)")
    for k in range(0, 8):
        for m in range(1, 9):
            lines.append(f"    rMPC_U_k{k}_{m} : REAL := 0.0; (* Decision control u_{m} at horizon step k={k} *)")
            lines.append(f"    rMPC_G_k{k}_{m} : REAL := 0.0; (* Objective gradient dJ/du_{m} at horizon step k={k} *)")
    lines.append("")

    # Phase 4 PackML & 5-Station Die Sequencer Variables
    lines.append("    (* === PHASE 4: 17-STATE OMAC PACKML FSM & 5-STATION TRANSFER SEQUENCER === *)")
    lines.append("    iPackMLPrevState : INT := 0; (* Previous scan PackML state for transition edge detection *)")
    lines.append("    rPackMLStateDwell_ms : REAL := 0.0; (* Time elapsed in current PackML state [ms] *)")
    lines.append("    rPreChargeDwell_ms : REAL := 0.0; (* Hydraulic & servo DC-bus precharge timer [ms] *)")
    lines.append("    rStoppingCoastTime_ms : REAL := 0.0; (* Controlled deceleration to TDC timer [ms] *)")
    lines.append("    rAbortBrakeTime_ms : REAL := 0.0; (* Emergency Category 1/0 stopping timer [ms] *)")
    lines.append("    rDieChangeTimer_ms : REAL := 0.0; (* Automated bolster/die change step timer [ms] *)")
    lines.append("    bStopAtTDCRequested : BOOL := FALSE; (* Latched request to stop cleanly at 0.0 deg TDC *)")
    lines.append("    bSingleStrokeActive : BOOL := FALSE; (* Single-stroke cycle armed flag *)")
    lines.append("    bSingleStrokeDone : BOOL := FALSE; (* Single-stroke cycle completed TDC arrival flag *)")
    lines.append("    bPendulumReversing : BOOL := FALSE; (* Pendulum tryout forward/reverse toggle flag *)")
    for stn in range(1, 6):
        lines.append(f"    bStn{stn}_PartTracked : BOOL := FALSE; (* Station {stn} shift-register virtual part occupied *)")
        lines.append(f"    rStn{stn}_PeakLoad_kN : REAL := 0.0; (* Station {stn} estimated forming contribution [kN] *)")
        lines.append(f"    bStn{stn}_MissingPartFault : BOOL := FALSE; (* Station {stn} unexpected part loss *)")
        lines.append(f"    bStn{stn}_OverfeedFault : BOOL := FALSE; (* Station {stn} unexpected part still present *)")
    lines.append("    iTransferCyclePhase : INT := 0; (* 0=HomeWait, 1=UnclampReturn, 2=PickClamp, 3=LiftAdvance, 4=PlaceRelease *)")
    lines.append("    bTransferPartConfirmed : BOOL := FALSE; (* All occupied stations verified prior to downstroke *)")
    lines.append("    rTransferWindowStart_deg : REAL := 235.0; (* Crank angle opening transfer window [deg] *)")
    lines.append("    rTransferWindowEnd_deg : REAL := 115.0; (* Crank angle closing transfer window [deg] *)")
    lines.append("")

    # Phase 5 ISA-18.2 Alarms
    lines.append("    (* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE (32 TAGS) === *)")
    for al in ISA_ALARMS:
        t = al["tag"]
        lines.append(f"    b{t}_Raw : BOOL := FALSE; (* Raw comparator state for {t} *)")
        lines.append(f"    b{t}_Active : BOOL := FALSE; (* Debounced ISA-18.2 active alarm for {t} *)")
        lines.append(f"    b{t}_Unack : BOOL := FALSE; (* Unacknowledged latch for {t} *)")
        lines.append(f"    b{t}_Suppressed : BOOL := FALSE; (* Mode-based suppression/shelving for {t} *)")
        lines.append(f"    r{t}_OnTimer_ms : REAL := 0.0; (* On-delay debounce timer for {t} [ms] *)")
        lines.append(f"    r{t}_OffTimer_ms : REAL := 0.0; (* Off-delay hysteresis timer for {t} [ms] *)")
    lines.append("    iActiveAlarmCount : INT := 0; (* Count of currently active ISA-18.2 alarms *)")
    lines.append("    iHighestActivePrio : INT := 99; (* Highest active alarm severity 1=Crit..4=Adv, 99=None *)")
    lines.append("    rFirstOutTimestamp_ms : REAL := 0.0; (* Scan uptime when first-out fault latched [ms] *)")
    lines.append("")

    # Phase 6 Safety SIF (Cat 4 / PL e)
    lines.append("    (* === PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS) === *)")
    safety_loops = [
        ("EStop", "Master Dual-Channel E-Stop Loop"),
        ("AOPDFront", "Front Type 4 Light Curtain"),
        ("AOPDRear", "Rear Type 4 Light Curtain"),
        ("GuardDoors", "Die Area Interlocked Guard Doors"),
        ("DualValve", "Dual Clutch/Brake Safety Valve Feedback"),
        ("WedgeLocks", "Mechanical Ram Locking Wedge Blocks"),
        ("BolsterClamp", "Moving Bolster Hydraulic Clamps"),
    ]
    for sl_name, sl_desc in safety_loops:
        lines.append(f"    rSIF_{sl_name}_DiscTmr_ms : REAL := 0.0; (* Cross-channel discrepancy timer: {sl_desc} [ms] *)")
        lines.append(f"    bSIF_{sl_name}_DiscFault : BOOL := FALSE; (* Latched Cat 4 discrepancy fault: {sl_desc} *)")
        lines.append(f"    bSIF_{sl_name}_Healthy : BOOL := FALSE; (* Dual-channel verified healthy: {sl_desc} *)")
    lines.append("    rSIF_BrakeStopTmr_ms : REAL := 0.0; (* Dynamic stopping time monitor [ms] (limit <= 120 ms) *)")
    lines.append("    rSIF_StopStartAngle_deg : REAL := 0.0; (* Crank angle captured when Stop Cat 0/1 issued [deg] *)")
    lines.append("    rSIF_BrakeOverrun_deg : REAL := 0.0; (* Measured overrun angle during brake test [deg] *)")
    lines.append("    bSIF_BrakeTestFault : BOOL := FALSE; (* Latched stopping time/angle violation *)")
    lines.append("    bSIF_DualValveCycleCheckOK : BOOL := TRUE; (* Per-stroke dynamic dual-valve spool check *)")
    lines.append("    bSIF_OverTonnageHardwareTrip : BOOL := FALSE; (* Instantaneous > 26250 kN or > 3500 kNm safety trip *)")
    lines.append("    bSIF_SLS_SpeedViolation : BOOL := FALSE; (* Safe Limited Speed > 10 spm during setup/inching *)")
    lines.append("    bPrevSafetyResetPulse : BOOL := FALSE; (* Edge detector for safety reset button *)")
    lines.append("    rSIF_DiagnosticCoverage_Pct : REAL := 99.4; (* Online estimated PL e Diagnostic Coverage DCavg [%] *)")
    lines.append("")

    # Phase 7 Rolling 50-Stroke SPC & Telemetry
    lines.append("    (* === PHASE 7: ROLLING 50-STROKE SPC (Cp/Cpk/NELSON) & 32-BIT TELEMETRY === *)")
    lines.append("    iSPC_HeadIdx : INT := 0; (* Circular buffer head index 0..49 *)")
    lines.append("    iSPC_SampleCount : INT := 0; (* Valid samples accumulated 0..50 *)")
    lines.append("    arrSPC_Tonnage_kN : ARRAY[0..49] OF REAL; (* 50-stroke rolling total tonnage buffer [kN] *)")
    lines.append("    arrSPC_BDCPos_mm : ARRAY[0..49] OF REAL; (* 50-stroke rolling BDC position buffer [mm] *)")
    lines.append("    arrSPC_CushForce_kN : ARRAY[0..49] OF REAL; (* 50-stroke rolling cushion force buffer [kN] *)")
    lines.append("    arrSPC_TransXErr_mm : ARRAY[0..49] OF REAL; (* 50-stroke rolling transfer sync error buffer [mm] *)")
    lines.append("    arrSPC_StrokeRate_spm : ARRAY[0..49] OF REAL; (* 50-stroke rolling stroke rate buffer [spm] *)")
    lines.append("    arrSPC_EccMomX_kNm : ARRAY[0..49] OF REAL; (* 50-stroke rolling eccentric moment buffer [kNm] *)")
    lines.append("    rSPC_TonMean_kN : REAL := 18500.0; (* Mean tonnage over 50 strokes [kN] *)")
    lines.append("    rSPC_TonStd_kN : REAL := 120.0; (* Std deviation tonnage over 50 strokes [kN] *)")
    lines.append("    rSPC_TonCp : REAL := 2.00; (* Process capability Cp for tonnage [-] *)")
    lines.append("    rSPC_BDCMean_mm : REAL := 800.0; (* Mean BDC position over 50 strokes [mm] *)")
    lines.append("    rSPC_BDCStd_mm : REAL := 0.015; (* Std deviation BDC position over 50 strokes [mm] *)")
    lines.append("    rSPC_BDCCp : REAL := 2.00; (* Process capability Cp for BDC position [-] *)")
    lines.append("    rSPC_CushMean_kN : REAL := 400.0; (* Mean die cushion force over 50 strokes [kN] *)")
    lines.append("    rSPC_CushStd_kN : REAL := 4.5; (* Std deviation cushion force [kN] *)")
    lines.append("    rSPC_CushCpk : REAL := 1.85; (* Cushion blank-holder Cpk [-] *)")
    lines.append("    rSPC_TransXMean_mm : REAL := 0.020; (* Mean peak transfer X sync error [mm] *)")
    lines.append("    bSPC_NelsonRule1 : BOOL := FALSE; (* Nelson Rule 1: Point outside 3-sigma control limit *)")
    lines.append("    bSPC_NelsonRule2 : BOOL := FALSE; (* Nelson Rule 2: 9 consecutive points same side of mean *)")
    lines.append("    bSPC_NelsonRule3 : BOOL := FALSE; (* Nelson Rule 3: 6 consecutive points monotonically trending *)")
    lines.append("    udiTotalStrokeCount : UDINT := 0; (* Lifetime/batch good production stroke counter [-] *)")
    lines.append("    udiScrapRejectCount : UDINT := 0; (* Rejected strokes due to double-blank/tonnage/sync fault [-] *)")
    lines.append("    rTotalRegenEnergy_kJ : REAL := 0.0; (* Cumulative DC-bus regenerated braking energy [kJ] *)")
    lines.append("    rInstantPower_kW : REAL := 0.0; (* Instantaneous main servo electrical power [kW] *)")
    lines.append("    rOEE_Availability_Pct : REAL := 100.0; (* Real-time OEE Availability factor [%] *)")
    lines.append("    rOEE_Performance_Pct : REAL := 100.0; (* Real-time OEE Performance factor [%] *)")
    lines.append("    rOEE_Quality_Pct : REAL := 100.0; (* Real-time OEE Quality factor [%] *)")
    lines.append("    iLoopIdx : INT := 0; (* General bounded loop index *)")
    lines.append("    rTempSumA : REAL := 0.0; (* General numerical accumulator A *)")
    lines.append("    rTempSumB : REAL := 0.0; (* General numerical accumulator B *)")
    lines.append("    rTempVarA : REAL := 0.0; (* General numerical scratch variable A *)")
    lines.append("    rTempVarB : REAL := 0.0; (* General numerical scratch variable B *)")
    lines.append("    rTempVarC : REAL := 0.0; (* General numerical scratch variable C *)")
    lines.append("    rTempMin : REAL := 0.0; (* General scalar minimum helper *)")
    lines.append("    rTempMax : REAL := 0.0; (* General scalar maximum helper *)")
    lines.append("END_VAR")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_vars()
    print(f"p1_vars length: {len(s):,} chars")
