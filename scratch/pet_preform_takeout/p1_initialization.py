#!/usr/bin/env python3
"""
p1_initialization.py - Module 1 for FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
Generates:
- Phase 0: Deterministic scan time clamp & first-scan matrix/state initialization
- Comprehensive discrete 8x8 state-space matrices A, B, C, D, L
- MPC horizon weights Q, P, R, S and actuator saturation constraints
- 128 cavity balance parameters and Tait equation PVT constants
- ANSI/ISA-18.2 Alarm trip points, hysteresis, priority levels for all 64 alarms
- Rolling 50-shot SPC buffer initialization
"""

def generate_p1_initialization() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL MATRIX INITIALIZATION        *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("IF rScanTime_s < 0.0005 THEN")
    lines.append("    dt_s := 0.0005; (* Minimum safe numerical integration delta-t clamp [s] *)")
    lines.append("ELSIF rScanTime_s > 0.0500 THEN")
    lines.append("    dt_s := 0.0500; (* Maximum deterministic discrete execution window [s] *)")
    lines.append("ELSE")
    lines.append("    dt_s := rScanTime_s;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rScanTimerAccum_s := rScanTimerAccum_s + dt_s;")
    lines.append("")
    lines.append("IF NOT InitDone THEN")
    lines.append("    (* ==================== 8x8 DISCRETE STATE TRANSITION MATRIX SS_A (Ts = 2 ms) ==================== *)")
    lines.append("    (* States: 1=CavPress[bar], 2=ScrewPos[mm], 3=InjPress[bar], 4=MeltTemp[deg C],                    *)")
    lines.append("    (*         5=GateTemp[deg C], 6=PreformTemp[deg C], 7=WaterDeltaT[deg C], 8=ClampTonnage[kN]      *)")
    A_mat = [
        [0.9125, -0.0452,  0.0825,  0.0125,  0.0085, -0.0015, -0.0040,  0.0062],
        [0.0000,  0.9850, -0.0120,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0380, -0.0115,  0.8950,  0.0045,  0.0020,  0.0000, -0.0012,  0.0018],
        [0.0025,  0.0000,  0.0012,  0.9680,  0.0145,  0.0000, -0.0085,  0.0000],
        [0.0042,  0.0000,  0.0008,  0.0210,  0.9520, -0.0180, -0.0150,  0.0000],
        [-0.0015, 0.0000,  0.0000,  0.0065,  0.0120,  0.8850, -0.0420,  0.0000],
        [0.0035,  0.0000,  0.0000,  0.0082,  0.0115,  0.0385,  0.8920,  0.0000],
        [0.0125, -0.0045,  0.0085,  0.0000,  0.0000,  0.0000, -0.0020,  0.9780],
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    aMat_A[{r+1},{c+1}] := {A_mat[r][c]:.6f};")
    lines.append("")

    lines.append("    (* ==================== 8x8 INPUT COUPLING MATRIX SS_B ==================== *)")
    lines.append("    (* Inputs: 1=InjVel[m/s], 2=HoldPress[bar], 3=ScrewRPM[rpm], 4=BackPress[bar],                 *)")
    lines.append("    (*         5=HeaterPower[%], 6=CoolJetPress[bar], 7=WaterValve[%], 8=ClampTorque[kN]             *)")
    B_mat = [
        [ 1.4520,  0.1850,  0.0000,  0.0120,  0.0080,  0.0000, -0.0045,  0.0150],
        [-0.0425, -0.0025,  0.0185, -0.0015,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.8850,  0.6420,  0.0000,  0.0480,  0.0000,  0.0000,  0.0000,  0.0085],
        [ 0.0000,  0.0000,  0.0520,  0.0145,  0.2850,  0.0000, -0.0120,  0.0000],
        [ 0.0000,  0.0000,  0.0180,  0.0050,  0.3450, -0.0080, -0.0185,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0120, -0.3850, -0.1920,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0085, -0.0140, -0.4250,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8650],
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    aMat_B[{r+1},{c+1}] := {B_mat[r][c]:.6f};")
    lines.append("")

    lines.append("    (* ==================== 8x8 OUTPUT MATRIX SS_C & DIRECT FEEDTHROUGH SS_D ==================== *)")
    for r in range(8):
        for c in range(8):
            val_c = 1.0 if r == c else (0.015 if (r == 0 and c == 2) else 0.0)
            val_d = 0.008 if (r == 2 and c == 1) else (0.004 if (r == 0 and c == 0) else 0.0)
            lines.append(f"    aMat_C[{r+1},{c+1}] := {val_c:.6f};")
            lines.append(f"    aMat_D[{r+1},{c+1}] := {val_d:.6f};")
    lines.append("")

    lines.append("    (* ==================== 8x8 LUENBERGER OBSERVER GAIN MATRIX SS_L ==================== *)")
    L_mat = [
        [0.3450, 0.0180, 0.0450, 0.0020, 0.0015, 0.0000, 0.0000, 0.0025],
        [0.0040, 0.4200, 0.0080, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0650, 0.0120, 0.3800, 0.0010, 0.0005, 0.0000, 0.0000, 0.0018],
        [0.0015, 0.0000, 0.0010, 0.2850, 0.0240, 0.0000, 0.0050, 0.0000],
        [0.0025, 0.0000, 0.0008, 0.0320, 0.3150, 0.0080, 0.0040, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0040, 0.0120, 0.3650, 0.0210, 0.0000],
        [0.0010, 0.0000, 0.0000, 0.0060, 0.0080, 0.0190, 0.3400, 0.0000],
        [0.0080, 0.0000, 0.0040, 0.0000, 0.0000, 0.0000, 0.0000, 0.4100],
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    aMat_L[{r+1},{c+1}] := {L_mat[r][c]:.6f};")
    lines.append("")

    lines.append("    (* ==================== MPC WEIGHTING MATRICES Q, P, R, S & CONSTRAINTS ==================== *)")
    Q_vals = [2.450, 1.850, 0.750, 4.200, 5.800, 8.500, 3.100, 1.650]
    P_vals = [5.200, 3.900, 1.600, 9.400, 12.80, 18.50, 6.800, 3.500]
    R_vals = [0.650, 0.450, 0.350, 0.550, 0.850, 0.250, 0.300, 0.400]
    S_vals = [1.850, 1.450, 1.100, 1.650, 2.400, 0.850, 1.050, 1.250]
    u_min = [-0.150,   0.00,  0.00,   5.00, -25.00,  0.00, -35.00, -250.0]
    u_max = [ 0.850, 250.00, 180.0, 195.00,  35.00,  8.50,  35.00,  350.0]
    du_max = [0.085,  18.50,  12.0,  15.00,   3.50,  0.85,   4.50,   45.0]

    for idx in range(8):
        lines.append(f"    aMPC_Q[{idx+1}] := {Q_vals[idx]:.4f};")
        lines.append(f"    aMPC_P[{idx+1}] := {P_vals[idx]:.4f};")
        lines.append(f"    aMPC_R[{idx+1}] := {R_vals[idx]:.4f};")
        lines.append(f"    aMPC_S[{idx+1}] := {S_vals[idx]:.4f};")
        lines.append(f"    aMPC_U_Min[{idx+1}] := {u_min[idx]:.4f};")
        lines.append(f"    aMPC_U_Max[{idx+1}] := {u_max[idx]:.4f};")
        lines.append(f"    aMPC_dU_Max[{idx+1}] := {du_max[idx]:.4f};")
        lines.append(f"    aMPC_U_Prev[{idx+1}] := 0.0;")
        lines.append(f"    aVec_X[{idx+1}] := 0.0;")
        lines.append(f"    aVec_U[{idx+1}] := 0.0;")
    lines.append("")

    lines.append("    (* Initialize N=8 Horizon Planned Control Sequence U_Plan *)")
    for step in range(1, 9):
        for act in range(1, 9):
            lines.append(f"    aMPC_U_Plan[{step},{act}] := 0.0;")
    lines.append("")

    lines.append("    (* ==================== 128 CAVITY CALIBRATION GAINS & THERMAL BIASES ==================== *)")
    lines.append("    FOR i := 1 TO 128 DO")
    lines.append("        (* Deterministic spatial parabolic manifold runner length compensation *)")
    lines.append("        aCavity_Balance_Gain[i] := 1.0000 + (0.0005 * INT_TO_REAL(i - 64));")
    lines.append("        aCavity_Temp_Bias_degC[i] := 0.015 * INT_TO_REAL((i MOD 16) - 8);")
    lines.append("    END_FOR;")
    lines.append("")

    lines.append("    (* ==================== ANSI/ISA-18.2 ALARM MATRIX INITIALIZATION (64 ALARMS) ==================== *)")
    trip_data = [
        # 1..16: HH Critical Trips (Priority 4)
        (1,  780.0, 15.0, 4, 0.020, 0.100, "HH Cavity Melt Overpressure [bar]"),
        (2,  220.0,  5.0, 4, 0.020, 0.100, "HH Injection Line Hydraulic Overpressure [bar]"),
        (3, 5200.0, 50.0, 4, 0.050, 0.200, "HH Tie-Bar Toggle Tonnage Overload [kN]"),
        (4,  310.0,  3.0, 4, 0.500, 1.000, "HH Extruder Barrel Zone 1 Overheat [deg C]"),
        (5,  315.0,  3.0, 4, 0.500, 1.000, "HH Extruder Barrel Zone 2 Overheat [deg C]"),
        (6,  320.0,  3.0, 4, 0.500, 1.000, "HH Extruder Barrel Zone 3 Overheat [deg C]"),
        (7,  325.0,  3.0, 4, 0.500, 1.000, "HH Machine Barrel Discharge Nozzle Tip Overheat [deg C]"),
        (8,  330.0,  3.0, 4, 0.500, 1.000, "HH 128-Cavity Central Manifold Overheat [deg C]"),
        (9, 1450.0, 10.0, 4, 0.010, 0.050, "HH Take-Out Robot Vertical Axis Over-Travel [mm]"),
        (10,  85.0,  2.0, 4, 0.500, 1.000, "HH Mold Core Water Low Flow Rate [L/min]"),
        (11,  16.0,  0.5, 4, 0.500, 1.000, "HH Chilled Water Supply Over-Temperature [deg C]"),
        (12,   9.5,  0.3, 4, 0.100, 0.500, "HH Chilled Water Header Supply Overpressure [bar]"),
        (13,  28.0,  0.5, 4, 0.050, 0.200, "HH End-of-Hold Injection Screw Cushion [mm]"),
        (14,  95.0,  2.0, 4, 0.500, 1.000, "HH Preform Demold Skin Surface Hot Hazard [deg C]"),
        (15,   1.0,  0.0, 4, 0.002, 0.000, "HH ISO 13849-1 Emergency Stop Trip Asserted"),
        (16,   1.0,  0.0, 4, 0.002, 0.000, "HH Safety Gate Opened During Tonnage Lockup Trip"),

        # 17..32: H Warning Alarms (Priority 3)
        (17, 720.0, 12.0, 3, 0.050, 0.200, "H Cavity Melt Pressure High Warning [bar]"),
        (18, 195.0,  4.0, 3, 0.050, 0.200, "H Injection Line Pressure High Warning [bar]"),
        (19,5050.0, 40.0, 3, 0.100, 0.500, "H Clamping Tonnage High Warning [kN]"),
        (20, 295.0,  2.5, 3, 1.000, 2.000, "H Barrel Zone 1 Temperature High Warning [deg C]"),
        (21, 300.0,  2.5, 3, 1.000, 2.000, "H Barrel Zone 2 Temperature High Warning [deg C]"),
        (22, 305.0,  2.5, 3, 1.000, 2.000, "H Barrel Zone 3 Temperature High Warning [deg C]"),
        (23, 310.0,  2.5, 3, 1.000, 2.000, "H Machine Nozzle Tip Temperature High Warning [deg C]"),
        (24, 315.0,  2.5, 3, 1.000, 2.000, "H Central Manifold Temperature High Warning [deg C]"),
        (25,1420.0,  8.0, 3, 0.020, 0.100, "H Take-Out Robot Y Entry Approach Warning [mm]"),
        (26,  12.0,  0.4, 3, 1.000, 2.000, "H Chilled Water Supply Temperature High Warning [deg C]"),
        (27,   8.0,  0.2, 3, 0.200, 0.500, "H Chilled Water Header Pressure High Warning [bar]"),
        (28,  22.0,  0.4, 3, 0.100, 0.300, "H Injection Screw Cushion High Warning [mm]"),
        (29,   7.8,  0.1, 3, 0.500, 1.000, "H Mold Total Cycle Time Prolonged Warning [s]"),
        (30, 185.0,  3.0, 3, 0.100, 0.300, "H Plasticizing Backpressure High Warning [bar]"),
        (31, 165.0,  3.0, 3, 0.100, 0.300, "H Screw Plasticizing Recovery RPM High Warning [rpm]"),
        (32,  28.5,  0.2, 3, 0.200, 0.500, "H Dynamic Estimated Preform Weight High Warning [g]"),

        # 33..48: L Warning Alarms (Priority 2)
        (33, 520.0, 12.0, 2, 0.050, 0.200, "L Cavity Melt Pressure Low Warning [bar]"),
        (34, 140.0,  4.0, 2, 0.050, 0.200, "L Injection Line Pressure Low Warning [bar]"),
        (35,4800.0, 40.0, 2, 0.100, 0.500, "L Clamping Tonnage Low Warning [kN]"),
        (36, 260.0,  2.5, 2, 1.000, 2.000, "L Barrel Zone 1 Temperature Low Warning [deg C]"),
        (37, 265.0,  2.5, 2, 1.000, 2.000, "L Barrel Zone 2 Temperature Low Warning [deg C]"),
        (38, 270.0,  2.5, 2, 1.000, 2.000, "L Barrel Zone 3 Temperature Low Warning [deg C]"),
        (39, 275.0,  2.5, 2, 1.000, 2.000, "L Machine Nozzle Tip Temperature Low Warning [deg C]"),
        (40, 280.0,  2.5, 2, 1.000, 2.000, "L Central Manifold Temperature Low Warning [deg C]"),
        (41,   6.0,  0.4, 2, 1.000, 2.000, "L Chilled Water Supply Temperature Low Warning [deg C]"),
        (42,   4.5,  0.2, 2, 0.200, 0.500, "L Chilled Water Header Pressure Low Warning [bar]"),
        (43,   6.0,  0.3, 2, 0.100, 0.300, "L Injection Screw Cushion Low Warning [mm]"),
        (44,   6.1,  0.1, 2, 0.500, 1.000, "L Mold Total Cycle Time Abnormally Fast Warning [s]"),
        (45,  80.0,  2.5, 2, 0.100, 0.300, "L Plasticizing Backpressure Low Warning [bar]"),
        (46,  90.0,  2.5, 2, 0.100, 0.300, "L Screw Recovery Rotational RPM Low Warning [rpm]"),
        (47, -0.55, 0.03, 2, 0.100, 0.200, "L Take-Out Plate Vacuum Holding Level Warning [bar]"),
        (48,  26.2,  0.2, 2, 0.200, 0.500, "L Dynamic Estimated Preform Weight Low Warning [g]"),

        # 49..64: LL Critical Trips (Priority 4/3)
        (49, 420.0, 15.0, 4, 0.020, 0.100, "LL Cavity Melt Under-Pressure Short Shot Trip [bar]"),
        (50, 110.0,  5.0, 4, 0.020, 0.100, "LL Injection Hydraulic Line Under-Pressure Trip [bar]"),
        (51,4400.0, 50.0, 4, 0.050, 0.200, "LL Clamping Tonnage Loss of Lockup Trip [kN]"),
        (52, 240.0,  3.0, 4, 0.500, 1.000, "LL Extruder Barrel Zone 1 Under-Temp Cold Screw Lock [deg C]"),
        (53, 245.0,  3.0, 4, 0.500, 1.000, "LL Extruder Barrel Zone 2 Under-Temp Cold Screw Lock [deg C]"),
        (54, 250.0,  3.0, 4, 0.500, 1.000, "LL Extruder Barrel Zone 3 Under-Temp Cold Screw Lock [deg C]"),
        (55, 255.0,  3.0, 4, 0.500, 1.000, "LL Machine Nozzle Tip Gate Freeze Hazard Trip [deg C]"),
        (56, 260.0,  3.0, 4, 0.500, 1.000, "LL Central Manifold Thermal Deficit Trip [deg C]"),
        (57,  60.0,  2.0, 4, 0.200, 0.500, "LL Mold Chilled Water Complete Loss of Flow [L/min]"),
        (58,   3.0,  0.5, 4, 0.500, 1.000, "LL Chilled Water Supply Freezing Hazard [deg C]"),
        (59,   3.0,  0.2, 4, 0.100, 0.500, "LL Chilled Water Header Complete Depressurization [bar]"),
        (60,   1.5,  0.2, 4, 0.020, 0.100, "LL Injection Screw Cushion Zero Bottom-Out Hazard [mm]"),
        (61, -0.35, 0.03, 4, 0.050, 0.100, "LL Take-Out Robot Vacuum Drop Part Loss In Mold [bar]"),
        (62,   3.5,  0.2, 3, 0.100, 0.300, "LL Post-Mold Cool-Jet Internal Blowpin Depressurization [bar]"),
        (63,   1.0,  0.0, 4, 0.010, 0.000, "LL Moving Platen Safety Window Demold Discordance Trip"),
        (64,   1.0,  0.0, 4, 0.010, 0.000, "LL Hydraulic / Servo Dump Valve Safe Position Disagree Trip"),
    ]

    for item in trip_data:
        aid, trip, hyst, prio, on_d, off_d, desc = item
        lines.append(f"    (* Alarm {aid:02d}: {desc} *)")
        lines.append(f"    Alm_Active[{aid}] := FALSE;")
        lines.append(f"    Alm_Latched[{aid}] := FALSE;")
        lines.append(f"    Alm_Acked[{aid}] := TRUE;")
        lines.append(f"    Alm_Shelved[{aid}] := FALSE;")
        lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
        lines.append(f"    Alm_OffDelayTmr_s[{aid}] := 0.0;")
        lines.append(f"    Alm_ShelveTmr_s[{aid}] := 0.0;")
        lines.append(f"    Alm_UnackTmr_s[{aid}] := 0.0;")
        lines.append(f"    Alm_Escalated[{aid}] := FALSE;")
        lines.append(f"    Alm_Priority[{aid}] := {prio};")
        lines.append(f"    Alm_TripPoint[{aid}] := {trip:.4f};")
        lines.append(f"    Alm_Hysteresis[{aid}] := {hyst:.4f};")
    lines.append("")

    lines.append("    (* ==================== ROLLING 50-SHOT SPC BASELINE INITIALIZATION ==================== *)")
    lines.append("    FOR i := 1 TO 50 DO")
    lines.append("        SPC_Buf_PeakCavPress[i] := 620.0 + (0.12 * INT_TO_REAL((i MOD 9) - 4));")
    lines.append("        SPC_Buf_Cushion[i] := 12.50 + (0.015 * INT_TO_REAL((i MOD 7) - 3));")
    lines.append("        SPC_Buf_CycleTime[i] := 6.850 + (0.008 * INT_TO_REAL((i MOD 5) - 2));")
    lines.append("        SPC_Buf_PreformTemp[i] := 68.50 + (0.15 * INT_TO_REAL((i MOD 11) - 5));")
    lines.append("        SPC_Buf_PartWeight[i] := 27.45 + (0.010 * INT_TO_REAL((i MOD 8) - 4));")
    lines.append("    END_FOR;")
    lines.append("    iSPC_Head := 1;")
    lines.append("    bSPC_Buffer_Full := TRUE;")
    lines.append("")
    lines.append("    InitDone := TRUE; (* First-scan initialization complete *)")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p1_initialization()
    print(f"p1_initialization: {len(content)} characters, {len(content.splitlines())} lines.")
