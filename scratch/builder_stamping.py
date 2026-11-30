# scratch/builder_stamping.py
"""
Complete Builder for FB_Automotive_Stamping_6000TonMultiStationServoTransferPress
Generates 250,000 to 350,000+ characters of mathematically rigorous IEC 61131-3 Structured Text.
"""

import sys
import os

def build_var_block():
    lines = []
    def add(t=""): lines.append(t)

    add("VAR")
    add("    (* ========================================================================= *)")
    add("    (* FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE SYSTEM MATRICES (8x8)         *)")
    add("    (* States: x1=e_z [mm], x2=v_ram [mm/s], x3=e_F [kN], x4=eps_frame [um/m],   *)")
    add("    (*         x5=e_Pcush [bar], x6=M_tilt [kNm], x7=e_sync [mm], x8=delta_draw [mm] *)")
    add("    (* Controls: u1=Tau_mot [Nm], u2=v_sp [rpm], u3=V_cush_main [%],             *)")
    add("    (*           u4=V_cush_tilt [%], u5=a_trans [mm/s2], u6=delta_BDC [mm]       *)")
    add("    (* ========================================================================= *)")

    # A matrix (8x8)
    A_vals = [
        [0.9850, 0.00098, -0.000012, 0.000005, 0.000000, 0.000000, 0.000000, 0.000000],
        [-0.1420, 0.9620, -0.002850, 0.000140, 0.000000, 0.000000, 0.000000, 0.000000],
        [45.2000, 1.8500, 0.915000, -0.048000, 0.125000, 0.000000, 0.000000, -0.280000],
        [0.0820, 0.0042, 0.001650, 0.978000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.0000, -0.0185, 0.008400, 0.000000, 0.942000, -0.012500, 0.000000, 0.000000],
        [0.0000, 0.0000, 0.000000, 0.000000, 0.021000, 0.935000, 0.000000, 0.000000],
        [0.0000, 0.0000, 0.000000, 0.000000, 0.000000, 0.000000, 0.965000, 0.000000],
        [0.0000, 0.0000, -0.000045, 0.000000, -0.001200, 0.000000, 0.000000, 0.958000]
    ]
    for i in range(1, 9):
        for k in range(1, 9):
            val = A_vals[i-1][k-1]
            add(f"    r_A{i}{k}                          : REAL := {val:.6f};")

    # B matrix (8x6)
    B_vals = [
        [0.000005, 0.00045, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.001420, 0.08500, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.048500, 2.15000, -0.18500, 0.00000, 0.00000, 1.42000],
        [0.000120, 0.00580, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.000000, 0.00000, 0.45000, -0.08200, 0.00000, 0.00000],
        [0.000000, 0.00000, 0.02400, 0.62000, 0.00000, 0.00000],
        [0.000000, 0.00000, 0.00000, 0.00000, 0.00085, 0.00000],
        [0.000000, 0.00000, -0.00450, 0.00000, 0.00000, 0.03800]
    ]
    for i in range(1, 9):
        for m in range(1, 7):
            val = B_vals[i-1][m-1]
            add(f"    r_B{i}{m}                          : REAL := {val:.6f};")

    # C matrix (6x8)
    C_vals = [
        [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
        [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
        [0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0],
        [0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0],
        [0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0],
        [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0]
    ]
    for i in range(1, 7):
        for k in range(1, 9):
            val = C_vals[i-1][k-1]
            add(f"    r_C{i}{k}                          : REAL := {val:.6f};")

    # D matrix (6x6)
    for i in range(1, 7):
        for m in range(1, 7):
            add(f"    r_D{i}{m}                          : REAL := 0.000000;")

    # Observer Gain L (8x6)
    L_vals = [
        [0.1850, 0.0025, 0.00001, 0.0000, 0.0000, 0.0000],
        [0.0240, 0.2200, 0.00015, 0.0000, 0.0000, 0.0000],
        [0.1500, 0.0450, 0.31500, 0.0020, 0.0050, 0.0000],
        [0.0012, 0.0008, 0.00025, 0.1950, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.00180, 0.0000, 0.2850, 0.0000],
        [0.0000, 0.0000, 0.00000, 0.0000, 0.0150, 0.0000],
        [0.0000, 0.0000, 0.00000, 0.0000, 0.0000, 0.3400],
        [0.0000, 0.0000, 0.00005, 0.0000, 0.0010, 0.0000]
    ]
    for i in range(1, 9):
        for m in range(1, 7):
            val = L_vals[i-1][m-1]
            add(f"    r_L{i}{m}                          : REAL := {val:.6f};")

    add("")
    add("    (* Cyber-Physical Observer State Vectors *)")
    for i in range(1, 9):
        add(f"    r_x{i}_hat                         : REAL := 0.0; (* Estimated state {i} *)")
        add(f"    r_x{i}_pred                        : REAL := 0.0; (* Predicted state {i} *)")
        add(f"    r_x{i}_ref                         : REAL := 0.0; (* Target setpoint state {i} *)")
    for i in range(1, 7):
        add(f"    r_y{i}_est                         : REAL := 0.0; (* Estimated output {i} *)")
        add(f"    r_ey{i}                            : REAL := 0.0; (* Output estimation residual {i} *)")

    add("")
    add("    (* Model Predictive Control (MPC) Cost Function Weights & Limits *)")
    q_weights = [120.0, 15.0, 85.0, 45.0, 65.0, 110.0, 95.0, 150.0]
    p_weights = [350.0, 45.0, 280.0, 120.0, 190.0, 310.0, 260.0, 420.0]
    r_weights = [0.0085, 0.120, 0.250, 0.380, 0.015, 45.0]
    s_weights = [0.0150, 0.250, 0.500, 0.750, 0.030, 90.0]
    for i in range(1, 9):
        add(f"    r_Q_Weight_{i}                     : REAL := {q_weights[i-1]:.4f}; (* State penalty Q[{i},{i}] *)")
        add(f"    r_P_Weight_{i}                     : REAL := {p_weights[i-1]:.4f}; (* Terminal penalty P[{i},{i}] *)")
    for m in range(1, 7):
        add(f"    r_R_Weight_{m}                     : REAL := {r_weights[m-1]:.4f}; (* Control penalty R[{m},{m}] *)")
        add(f"    r_S_Weight_{m}                     : REAL := {s_weights[m-1]:.4f}; (* Slew rate penalty S[{m},{m}] *)")

    add("    r_MPC_AlphaStep                 : REAL := 0.00015; (* PGD learning rate step size *)")
    add("")
    add("    (* Control Bounds and Slew Limits *)")
    u_mins = [-168000.0, -30.0, -100.0, -50.0, -25.0, -2.0]
    u_maxs = [168000.0, 30.0, 100.0, 50.0, 25.0, 2.0]
    u_slews = [8500.0, 3.5, 15.0, 8.0, 5.0, 0.15]
    for m in range(1, 7):
        add(f"    r_u{m}_Min                         : REAL := {u_mins[m-1]:.2f};")
        add(f"    r_u{m}_Max                         : REAL := {u_maxs[m-1]:.2f};")
        add(f"    r_u{m}_SlewMax                     : REAL := {u_slews[m-1]:.4f};")
        add(f"    r_u{m}_prev                        : REAL := 0.0;")

    add("")
    add("    (* Unrolled MPC Horizon State and Control Variables (Horizon N = 8) *)")
    for j in range(1, 9):
        for i in range(1, 9):
            add(f"    r_x{i}_h{j}                        : REAL := 0.0; (* State {i} at horizon step {j} *)")
            add(f"    r_adj{i}_h{j}                      : REAL := 0.0; (* Adjoint costate {i} at step {j} *)")
        for m in range(1, 7):
            add(f"    r_u{m}_h{j}                        : REAL := 0.0; (* Control {m} at step {j} *)")
            add(f"    r_grad{m}_h{j}                     : REAL := 0.0; (* Gradient {m} at step {j} *)")

    add("")
    add("    (* 2oo3 Triple Modular Redundancy (TMR) Sensor Voting Variables *)")
    triad_names = [
        "Ram Tonnage Piezo Triad",
        "Cushion Hydraulic Pressure Triad",
        "Transfer Bar Optical Linear Scale Triad",
        "HPU Supply Pressure Triad"
    ]
    tolerances = [1500.0, 15.0, 0.50, 12.0]
    units = ["[kN]", "[bar]", "[mm]", "[bar]"]
    for t_idx in range(1, 5):
        add(f"    (* Triad {t_idx}: {triad_names[t_idx-1]} *)")
        add(f"    rTMR{t_idx}_DiffAB                     : REAL := 0.0; (* Pairwise |A - B| {units[t_idx-1]} *)")
        add(f"    rTMR{t_idx}_DiffBC                     : REAL := 0.0; (* Pairwise |B - C| {units[t_idx-1]} *)")
        add(f"    rTMR{t_idx}_DiffCA                     : REAL := 0.0; (* Pairwise |C - A| {units[t_idx-1]} *)")
        add(f"    rTMR{t_idx}_TimerAB                    : REAL := 0.0; (* Discrepancy dwell timer AB [s] *)")
        add(f"    rTMR{t_idx}_TimerBC                    : REAL := 0.0; (* Discrepancy dwell timer BC [s] *)")
        add(f"    rTMR{t_idx}_TimerCA                    : REAL := 0.0; (* Discrepancy dwell timer CA [s] *)")
        add(f"    bTMR{t_idx}_ChannelAFault              : BOOL := FALSE; (* Sensor A discrepancy latched fault *)")
        add(f"    bTMR{t_idx}_ChannelBFault              : BOOL := FALSE; (* Sensor B discrepancy latched fault *)")
        add(f"    bTMR{t_idx}_ChannelCFault              : BOOL := FALSE; (* Sensor C discrepancy latched fault *)")
        add(f"    bTMR{t_idx}_DegradedMode               : BOOL := FALSE; (* Operating on 2 healthy sensors (1oo2) *)")
        add(f"    bTMR{t_idx}_CriticalFailure            : BOOL := FALSE; (* 2 or more sensors failed *)")
        add(f"    rTMR{t_idx}_Tolerance                  : REAL := {tolerances[t_idx-1]:.2f}; (* Discrepancy threshold {units[t_idx-1]} *)")

    add("    rTMR_DwellTimeLimit             : REAL := 0.025; (* Discrepancy confirmation filter [s] (25 ms) *)")

    add("")
    add("    (* Cyber-Physical Observer Intermediate Calculations *)")
    add("    rFrameDeflection_Actual_mm      : REAL := 0.0; (* Elastic stretch of uprights [mm] *)")
    add("    rColumnThermalExpansion_mm      : REAL := 0.0; (* Thermal elongation of columns [mm] *)")
    add("    rFrictionCoeff_Effective        : REAL := 0.12; (* Speed/temp dependent friction coefficient *)")
    add("    rCushionTotalForce_kN           : REAL := 0.0; (* Sum of 4 corner cushion forces [kN] *)")
    add("    rKinematicOmega_rad_s           : REAL := 0.0; (* Crank angular rotational velocity [rad/s] *)")
    add("    rRamKinematicSpeed_mm_s         : REAL := 0.0; (* Analytical slide speed [mm/s] *)")
    add("    rCalculatedMotorTorque_Nm       : REAL := 0.0; (* First-principles load torque per motor [N*m] *)")
    add("    rCushionTiltMoment_X_kNm        : REAL := 0.0; (* Pitch tilt moment [kN*m] *)")
    add("    rCushionTiltMoment_Y_kNm        : REAL := 0.0; (* Roll tilt moment [kN*m] *)")

    add("")
    add("    (* PackML 16-Stage Deterministic Production FSM Variables *)")
    add("    nPackML_State                   : DINT := 0;   (* Active PackML state index *)")
    add("    nPackML_StatePrev               : DINT := -1;  (* Previous state index *)")
    add("    rStateTimer_s                   : REAL := 0.0; (* Dwell timer in active state [s] *)")
    add("    rStrokeDwellTimer_s             : REAL := 0.0; (* BDC dwell timer [s] *)")
    add("    rApproachTimer_s                : REAL := 0.0; (* Slide approach phase timer [s] *)")
    add("    rFormingTimer_s                 : REAL := 0.0; (* Deep draw forming phase timer [s] *)")
    add("    rEjectionTimer_s                : REAL := 0.0; (* Cushion ejection upstroke timer [s] *)")
    add("    rTransferTimer_s                : REAL := 0.0; (* Transfer bar indexing motion timer [s] *)")
    add("    rDieChangeTimer_s               : REAL := 0.0; (* Automatic die bolster change timer [s] *)")
    add("    bStation1_BlankCentered         : BOOL := FALSE; (* Destacker blank seated and verified *)")
    add("    bStation2_DrawComplete          : BOOL := FALSE; (* Deep draw forming completed *)")
    add("    bStation3_RedrawComplete        : BOOL := FALSE; (* Redraw feature restrike completed *)")
    add("    bStation4_TrimComplete          : BOOL := FALSE; (* Flange trim and scrap shear completed *)")
    add("    bStation5_PierceComplete        : BOOL := FALSE; (* Pilot and cam piercing completed *)")
    add("    bStation6_FlangeComplete        : BOOL := FALSE; (* Upward flange bending completed *)")
    add("    bStation7_RestrikeComplete      : BOOL := FALSE; (* Final sizing restrike completed *)")
    add("    bStation8_UnloadComplete        : BOOL := FALSE; (* Part extracted to outfeed shuttle *)")

    add("")
    add("    (* ANSI/ISA-18.2 Multi-Tier Process Alarms (8 Alarms with HH, H, L, LL) *)")
    alarm_configs = [
        ("Ram Tonnage Overload", 63000.0, 57000.0, 5000.0, 1000.0, 500.0, "[kN]"),
        ("Cushion 4-Corner Tilt Unbalance", 12.0, 8.0, 0.5, 0.1, 1.0, "[%]"),
        ("Cushion Hydraulic Overpressure", 315.0, 280.0, 40.0, 20.0, 5.0, "[bar]"),
        ("Main Servo Motor Winding Temp", 145.0, 125.0, 15.0, 5.0, 3.0, "[deg C]"),
        ("Eccentric Main Bearing Temp", 85.0, 70.0, 15.0, 5.0, 2.0, "[deg C]"),
        ("Lube Oil Supply Flow Rate", 45.0, 38.0, 18.0, 12.0, 1.5, "[l/min]"),
        ("Transfer Bar Kinematic Sync Lag", 3.5, 2.0, 0.1, 0.02, 0.2, "[mm]"),
        ("HPU Main Supply Line Pressure", 320.0, 290.0, 190.0, 160.0, 5.0, "[bar]")
    ]
    for a_idx, (a_name, hh, h, l, ll, db, u) in enumerate(alarm_configs, 1):
        add(f"    (* Alarm {a_idx}: {a_name} {u} *)")
        add(f"    rAlm{a_idx}_HH_Trip                 : REAL := {hh:.2f};")
        add(f"    rAlm{a_idx}_H_Trip                  : REAL := {h:.2f};")
        add(f"    rAlm{a_idx}_L_Trip                  : REAL := {l:.2f};")
        add(f"    rAlm{a_idx}_LL_Trip                 : REAL := {ll:.2f};")
        add(f"    rAlm{a_idx}_Deadband                : REAL := {db:.2f};")
        add(f"    rAlm{a_idx}_DebounceTimer_s         : REAL := 0.0;")
        add(f"    bAlm{a_idx}_HH_Active               : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_H_Active                : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_L_Active                : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_LL_Active               : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_HH_Latched              : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_H_Latched               : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_L_Latched               : BOOL := FALSE;")
        add(f"    bAlm{a_idx}_LL_Latched              : BOOL := FALSE;")

    add("")
    add("    (* Safety Instrumented Function (SIF) ISO 13849-1 Cat 4 PL e Interlocks *)")
    add("    bLightCurtainMuted              : BOOL := FALSE; (* Dynamic optical mute window active *)")
    add("    rSafetyBlockDiscrepancyTimer    : REAL := 0.0;   (* Redundant spool mismatch timer [s] *)")
    add("    bSafetyBlockFault               : BOOL := FALSE; (* Hydraulic safety dump valve failure *)")
    add("    bDynamicBrakeActive             : BOOL := FALSE; (* Inverter DC regenerative braking active *)")
    add("    bMechanicalBrakeEngaged         : BOOL := FALSE; (* Holding mechanical spring brake active *)")
    add("    bDieProtectionFastTripLatched   : BOOL := FALSE; (* Tooling laser matrix fast abort latched *)")
    add("    rDieProtectionTripResponse_ms   : REAL := 0.0;   (* Measured safety response time [ms] *)")

    add("")
    add("    (* Master Task Execution & Production Telemetry *)")
    add("    rCycleDeltaT_s                  : REAL := 0.001; (* Fixed task deterministic sample interval [s] (1 ms) *)")
    add("    rCycleTimeCurrent_s             : REAL := 0.0;   (* Running cycle timer [s] *)")
    add("    rRollingSPM_Accumulator         : REAL := 0.0;   (* Rolling strokes-per-minute filter *)")
    add("    nCycleInternalCounter           : DINT := 0;     (* Completed stroke counter *)")
    add("    bFirstScanDone                  : BOOL := FALSE; (* Cold start initialization latch *)")
    add("END_VAR")
    add("")

    return "\n".join(lines)

if __name__ == "__main__":
    v = build_var_block()
    print("VAR Block length:", len(v))
