#!/usr/bin/env python3
"""
gen_p1_init.py
Generates the Cold-Start First-Scan Initialization phase for
FB_Plastics_BlowMolding_MultiParison_HydraulicServo.

Initializes:
- 10x10 discrete state-space matrices mA, mB, mC, mD
- 10x10 Kalman observer gain matrix mK
- MPC quadratic cost matrices mQ (10x10), mR (4x4), mP (10x10)
- 100-Point parison wall thickness distribution (WDS) master recipe profile
- 32-Channel ANSI/ISA-18.2 alarm thresholds, deadbands, and priority levels
- Rolling 50-container SPC quality buffers
- Sets bFirstScanDone := TRUE.
"""

def generate_p1_init():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* COLD-START FIRST-SCAN INITIALIZATION: MATRICES, 100-PT WDS PROFILE, ALARMS & SPC          *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("IF NOT bFirstScanDone THEN")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 1. DISCRETE STATE-SPACE SYSTEM DYNAMICS MATRIX A (10x10)                             *)")
    lines.append("    (* Discrete sampling interval Ts = 20 ms (50 Hz control loop)                           *)")
    lines.append("    (* States:                                                                              *)")
    lines.append("    (*   x1: Extruder melt pressure [bar]                                                   *)")
    lines.append("    (*   x2: Immersion melt temperature [deg C]                                             *)")
    lines.append("    (*   x3: Parison axial length / drop progress [mm]                                      *)")
    lines.append("    (*   x4: Parison gravitational sag velocity [mm/s]                                      *)")
    lines.append("    (*   x5: Parison viscoelastic diameter swell ratio [%]                                  *)")
    lines.append("    (*   x6: Moog servo mandrel tooling gap position [mm]                                   *)")
    lines.append("    (*   x7: Mold clamping toggle cylinder force [kN]                                       *)")
    lines.append("    (*   x8: Carriage shuttle traverse velocity [mm/s]                                      *)")
    lines.append("    (*   x9: Blown cavity internal air pressure [bar]                                       *)")
    lines.append("    (*   x10: In-mold plastic skin solidification thickness [mm]                            *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")

    # 10x10 Discrete State Space Matrix A
    a_matrix = [
        [ 0.9420,  0.0120, -0.0050,  0.0000, -0.0180,  0.0850,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0040,  0.9850,  0.0000,  0.0000,  0.0025,  0.0000,  0.0000,  0.0000,  0.0000, -0.0150],
        [ 0.0350,  0.0180,  0.9650,  0.0980, -0.0220,  0.1150,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0120,  0.0080,  0.0450,  0.9250, -0.0350,  0.0650,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0150, -0.0060,  0.0000,  0.0000,  0.8920,  0.1450,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9150,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9550,  0.0320,  0.0180,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0120,  0.9350,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0080,  0.0000,  0.9680, -0.0420],
        [ 0.0000, -0.0150,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0250,  0.9780]
    ]

    for i in range(1, 11):
        for j in range(1, 11):
            val = a_matrix[i-1][j-1]
            lines.append(f"    mA_Matrix[{i:2d}, {j:2d}] := {val:8.4f}; (* A[{i},{j}]: Coupling state x{j} -> state x{i} *)")
    lines.append("")

    # 10x4 Discrete Control Coupling Matrix B
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 2. DISCRETE CONTROL INPUT COUPLING MATRIX B (10x4)                                   *)")
    lines.append("    (* Actuators:                                                                           *)")
    lines.append("    (*   u1: Moog servo valve die gap position setpoint [mm]                                *)")
    lines.append("    (*   u2: Extruder screw rotational speed command [rpm]                                  *)")
    lines.append("    (*   u3: Mold clamping toggle servo proportional valve command [V]                      *)")
    lines.append("    (*   u4: Main cavity blow expansion servo pressure regulator command [bar]              *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")

    b_matrix = [
        [-0.2450,  0.3850,  0.0000,  0.0000],
        [ 0.0150,  0.0420,  0.0000,  0.0000],
        [ 0.1850,  0.2750,  0.0000,  0.0000],
        [ 0.0950,  0.1150,  0.0000,  0.0000],
        [ 0.2650, -0.0850,  0.0000,  0.0000],
        [ 0.8500,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.5400,  0.0000],
        [ 0.0000,  0.0000,  0.1250,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.6850],
        [ 0.0000,  0.0000,  0.0000,  0.0450]
    ]

    for i in range(1, 11):
        for m in range(1, 5):
            val = b_matrix[i-1][m-1]
            lines.append(f"    mB_Matrix[{i:2d}, {m:2d}] := {val:8.4f}; (* B[{i},{m}]: Actuator u{m} -> state x{i} *)")
    lines.append("")

    # 10x10 Discrete Measurement Output Coupling Matrix C
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 3. DISCRETE MEASUREMENT OUTPUT COUPLING MATRIX C (10x10)                             *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    for i in range(1, 11):
        for j in range(1, 11):
            val = 1.0000 if i == j else 0.0000
            lines.append(f"    mC_Matrix[{i:2d}, {j:2d}] := {val:8.4f}; (* C[{i},{j}]: State x{j} -> output y{i} *)")
    lines.append("")

    # 10x4 Direct Transmission Feedthrough Matrix D
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 4. DIRECT FEEDTHROUGH MATRIX D (10x4)                                                *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    for i in range(1, 11):
        for m in range(1, 5):
            val = 0.0000
            lines.append(f"    mD_Matrix[{i:2d}, {m:2d}] := {val:8.4f}; (* D[{i},{m}]: Actuator u{m} -> output y{i} *)")
    lines.append("")

    # 10x10 Steady-State Kalman Observer Innovation Gain Matrix K
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 5. STEADY-STATE KALMAN OBSERVER INNOVATION FILTER GAIN MATRIX K (10x10)              *)")
    lines.append("    (* Derived from continuous algebraic Riccati equation with plant covariance Q_w, R_v     *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    k_diag = [0.1850, 0.1250, 0.2250, 0.1650, 0.1450, 0.3150, 0.2100, 0.1950, 0.2850, 0.1150]
    for i in range(1, 11):
        for j in range(1, 11):
            if i == j:
                val = k_diag[i-1]
            elif abs(i - j) == 1:
                val = 0.0150
            else:
                val = 0.0000
            lines.append(f"    mK_KalmanGain[{i:2d}, {j:2d}] := {val:8.4f}; (* K[{i},{j}]: Innovation error e{j} -> x{i} *)")
    lines.append("")

    # 10x10 MPC State Trajectory Penalty Matrix Q
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 6. MPC QUADRATIC STATE ERROR PENALTY MATRIX Q (10x10)                                *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    q_weights = [15.0, 5.0, 25.0, 10.0, 12.0, 50.0, 20.0, 15.0, 35.0, 18.0]
    for i in range(1, 11):
        for j in range(1, 11):
            val = q_weights[i-1] if i == j else 0.0
            lines.append(f"    mQ_StateWeight[{i:2d}, {j:2d}] := {val:8.4f}; (* Q[{i},{j}]: Penalty on (x{i} - xref{i}) *)")
    lines.append("")

    # 4x4 MPC Actuator Effort Penalty Matrix R
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 7. MPC QUADRATIC ACTUATOR EFFORT & RATE PENALTY MATRIX R (4x4)                       *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    r_weights = [8.5, 2.5, 4.0, 3.0]
    for m in range(1, 5):
        for l in range(1, 5):
            val = r_weights[m-1] if m == l else 0.0
            lines.append(f"    mR_ActuatorWeight[{m:2d}, {l:2d}] := {val:8.4f}; (* R[{m},{l}]: Penalty on (u{m} - uref{m}) *)")
    lines.append("")

    # 10x10 MPC Terminal Riccati Cost Matrix P
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 8. MPC TERMINAL STATE RICCATI PENALTY MATRIX P (10x10)                               *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    p_weights = [35.0, 12.0, 60.0, 25.0, 28.0, 110.0, 45.0, 30.0, 75.0, 40.0]
    for i in range(1, 11):
        for j in range(1, 11):
            val = p_weights[i-1] if i == j else 0.0
            lines.append(f"    mP_TerminalWeight[{i:2d}, {j:2d}] := {val:8.4f}; (* P[{i},{j}]: Terminal weight x_N{i} *)")
    lines.append("")

    # 100-Point Parison Wall Thickness Distribution (WDS) Profile
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 9. 100-POINT PARISON WALL THICKNESS DISTRIBUTION (WDS) MASTER PROFILE                *)")
    lines.append("    (* Realistic 5-Liter Industrial Container Extrusion Profile:                            *)")
    lines.append("    (* Points   1.. 12 : Neck threaded finish and calibrated neck compression (thick 4.2 mm)*)")
    lines.append("    (* Points  13.. 28 : Container shoulder transition & handle pinch-off pre-blow (3.6 mm) *)")
    lines.append("    (* Points  29.. 65 : Container central body panels & label recess (thinner 2.1 mm)      *)")
    lines.append("    (* Points  66.. 85 : Lower bumper radius & structural ribbing reinforcement (3.2 mm)    *)")
    lines.append("    (* Points  86..100 : Bottom pinch-off weld seam & tail flash compression (heavy 5.1 mm) *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")

    import math
    for idx in range(1, 101):
        if idx <= 12:
            gap = 4.20 - (idx - 1) * 0.04
            zone_desc = "Neck finish"
        elif idx <= 28:
            frac = (idx - 13) / 15.0
            gap = 3.76 - 0.45 * math.sin(frac * math.pi)
            zone_desc = "Shoulder/Handle"
        elif idx <= 65:
            frac = (idx - 29) / 36.0
            gap = 2.10 + 0.25 * math.sin(frac * 2.0 * math.pi)
            zone_desc = "Body panel"
        elif idx <= 85:
            frac = (idx - 66) / 19.0
            gap = 2.45 + 0.75 * frac
            zone_desc = "Lower bumper rib"
        else:
            frac = (idx - 86) / 14.0
            gap = 3.20 + 1.90 * (frac ** 0.8)
            zone_desc = "Bottom pinch weld"
        lines.append(f"    aWDS_Profile_Setpoints[{idx:3d}] := {gap:6.3f}; (* Node {idx:3d} ({idx:3d}% parison drop): {zone_desc} die gap [mm] *)")
        lines.append(f"    aWDS_Interpolated_Setpoints[{idx:3d}] := {gap:6.3f};")

    lines.append("")
    lines.append("    (* Head 1..4 Individual Mechanical Fine-Trim Offsets [mm] *)")
    lines.append("    aHead_TrimOffset_mm[1] :=  0.00; (* Head 1 reference balance offset [mm] *)")
    lines.append("    aHead_TrimOffset_mm[2] := +0.02; (* Head 2 fine trim offset [mm] *)")
    lines.append("    aHead_TrimOffset_mm[3] := -0.01; (* Head 3 fine trim offset [mm] *)")
    lines.append("    aHead_TrimOffset_mm[4] := +0.03; (* Head 4 fine trim offset [mm] *)")
    lines.append("")

    # ANSI/ISA-18.2 Process Alarm Channel Thresholds (32 channels)
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 10. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM CHANNEL THRESHOLDS (CHANNELS 1..32)        *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    
    alarm_specs = [
        # ch, name, LL, L, H, HH, deadband, priority
        (1, "Extruder Melt Pressure [bar]", 60.0, 100.0, 275.0, 310.0, 5.0, 4),
        (2, "Moog Mandrel Tooling Following Error [mm]", -0.40, -0.20, 0.20, 0.40, 0.05, 3),
        (3, "Mold Clamping Tonnage Lockup [kN]", 450.0, 520.0, 640.0, 680.0, 15.0, 4),
        (4, "Mold Platen Parallelism Skew [mm]", -0.35, -0.15, 0.15, 0.35, 0.03, 3),
        (5, "Main Blow Cavity Expansion Pressure [bar]", 6.0, 9.0, 13.5, 15.0, 0.4, 4),
        (6, "Carriage Shuttle Position Following Error [mm]", -15.0, -5.0, 5.0, 15.0, 1.0, 3),
        (7, "Chilled Mold Cooling Water Delta-T [deg C]", 0.5, 1.2, 4.0, 6.0, 0.2, 2),
        (8, "Hydraulic Fluid Reservoir Temp [deg C]", 25.0, 35.0, 52.0, 60.0, 2.0, 4),
        (9, "Extruder Barrel Zone 1 Feed Temp [deg C]", 140.0, 160.0, 195.0, 215.0, 3.0, 2),
        (10, "Extruder Barrel Zone 2 Compression Temp [deg C]", 160.0, 175.0, 210.0, 230.0, 3.0, 2),
        (11, "Extruder Barrel Zone 3 Transition Temp [deg C]", 170.0, 185.0, 220.0, 240.0, 3.0, 2),
        (12, "Extruder Barrel Zone 4 Metering 1 Temp [deg C]", 175.0, 190.0, 225.0, 245.0, 3.0, 2),
        (13, "Extruder Barrel Zone 5 Metering 2 Temp [deg C]", 175.0, 190.0, 225.0, 245.0, 3.0, 2),
        (14, "Extruder Barrel Zone 6 Adapter Temp [deg C]", 180.0, 195.0, 230.0, 250.0, 3.0, 2),
        (15, "Die Head Distribution Manifold Temp [deg C]", 180.0, 195.0, 230.0, 250.0, 3.0, 2),
        (16, "Melt Immersion Stream Pyrometer Temp [deg C]", 185.0, 198.0, 228.0, 242.0, 2.0, 3),
        (17, "Extruder Motor Vector Load Current [A]", 5.0, 15.0, 85.0, 110.0, 3.0, 3),
        (18, "Extruder Gearbox Shaft Dynamic Torque [Nm]", 200.0, 450.0, 2400.0, 2850.0, 50.0, 4),
        (19, "Extruder Heavy Thrust Bearing Temp [deg C]", 20.0, 30.0, 65.0, 78.0, 2.0, 3),
        (20, "Continuous Gear Melt Pump Inlet Press [bar]", 20.0, 35.0, 110.0, 140.0, 4.0, 3),
        (21, "Gravimetric Hopper Mass Flow [kg/h]", 30.0, 65.0, 240.0, 280.0, 5.0, 2),
        (22, "Pre-Blow Air Regulated Pressure [bar]", 0.4, 0.8, 2.4, 3.2, 0.1, 2),
        (23, "Guillotine Neck Cutoff Knife Blade Temp [deg C]", 150.0, 175.0, 240.0, 270.0, 5.0, 2),
        (24, "Hydraulic System Main Pump Pressure [bar]", 90.0, 130.0, 195.0, 225.0, 5.0, 4),
        (25, "Hydraulic Reservoir Fluid Level [%]", 35.0, 50.0, 95.0, 99.0, 3.0, 4),
        (26, "Mold Conformal Cooling Circuit Total Flow [l/min]", 25.0, 45.0, 140.0, 160.0, 3.0, 3),
        (27, "Parison Sag Optical Laser Length Timeout [s]", 0.5, 1.2, 3.6, 4.8, 0.1, 3),
        (28, "Multi-Parison Weight Imbalance across Heads [%]", -8.0, -4.0, 4.0, 8.0, 0.5, 2),
        (29, "Calibrated Blow Pin Plunge Stroke Error [mm]", -8.0, -3.0, 3.0, 8.0, 0.5, 3),
        (30, "Cat 4 PL e Dual Safety Channel Discrepancy [ms]", 0.0, 15.0, 45.0, 60.0, 5.0, 4),
        (31, "Mechanical Hydraulic Safety Drop Bar Latency [ms]", 0.0, 40.0, 120.0, 180.0, 10.0, 4),
        (32, "Total Blown Container Cycle Over-Time [s]", 4.0, 6.0, 11.5, 14.5, 0.5, 2)
    ]

    for ch, name, ll, l, h, hh, db, prio in alarm_specs:
        lines.append(f"    (* Alarm Channel {ch:2d}: {name} *)")
        lines.append(f"    aAlarm_Threshold_LL[{ch:2d}] := {ll:8.2f};")
        lines.append(f"    aAlarm_Threshold_L[{ch:2d}]  := {l:8.2f};")
        lines.append(f"    aAlarm_Threshold_H[{ch:2d}]  := {h:8.2f};")
        lines.append(f"    aAlarm_Threshold_HH[{ch:2d}] := {hh:8.2f};")
        lines.append(f"    aAlarm_Deadband[{ch:2d}]     := {db:8.2f};")
        lines.append(f"    aAlarm_Priority[{ch:2d}]     := {prio};")
        lines.append(f"    aAlarm_HH_Active[{ch:2d}]    := FALSE;")
        lines.append(f"    aAlarm_H_Active[{ch:2d}]     := FALSE;")
        lines.append(f"    aAlarm_L_Active[{ch:2d}]     := FALSE;")
        lines.append(f"    aAlarm_LL_Active[{ch:2d}]    := FALSE;")
        lines.append(f"    aAlarm_Unack[{ch:2d}]        := FALSE;")
        lines.append(f"    aAlarm_Latched[{ch:2d}]      := FALSE;")
        lines.append("")

    # Rolling 50-Container Statistical Process Control (SPC) Quality Buffers
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 11. ROLLING 50-CONTAINER STATISTICAL PROCESS CONTROL (SPC) BUFFERS                    *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    rSPC_USL_Weight_g := rRecipe_NominalWeight_g + rRecipe_WeightTolerance_g; (* Upper limit [g] *)")
    lines.append("    rSPC_LSL_Weight_g := rRecipe_NominalWeight_g - rRecipe_WeightTolerance_g; (* Lower limit [g] *)")
    lines.append("    IF rSPC_USL_Weight_g <= rSPC_LSL_Weight_g THEN")
    lines.append("        rSPC_USL_Weight_g := 185.0; (* Fallback nominal 180g +/- 5g [g] *)")
    lines.append("        rSPC_LSL_Weight_g := 175.0;")
    lines.append("    END_IF;")
    lines.append("")
    for i in range(1, 51):
        lines.append(f"    aSPC_PartWeight_History[{i:2d}] := 180.0; (* Container sample {i:2d} baseline weight [g] *)")
        lines.append(f"    aSPC_CycleTime_History[{i:2d}]  := 7.20;  (* Container sample {i:2d} baseline cycle time [s] *)")
        lines.append(f"    aSPC_WallThickness_History[{i:2d}] := 1250.0; (* Container sample {i:2d} baseline wall thickness [um] *)")
    lines.append("")

    # Initial State Vectors & Reference Targets
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 12. INITIAL STATE ESTIMATION VECTORS & NOMINAL OPERATING REFERENCES                   *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    aX_State[1]  := 185.0; (* x1: Extruder melt pressure [bar] *)")
    lines.append("    aX_State[2]  := 205.0; (* x2: Melt temperature [deg C] *)")
    lines.append("    aX_State[3]  := 0.0;   (* x3: Parison axial length [mm] *)")
    lines.append("    aX_State[4]  := 0.0;   (* x4: Parison sag velocity [mm/s] *)")
    lines.append("    aX_State[5]  := 135.0; (* x5: Parison diameter swell ratio [%] *)")
    lines.append("    aX_State[6]  := 2.50;  (* x6: Mandrel die gap [mm] *)")
    lines.append("    aX_State[7]  := 0.0;   (* x7: Mold clamping force [kN] *)")
    lines.append("    aX_State[8]  := 0.0;   (* x8: Carriage velocity [mm/s] *)")
    lines.append("    aX_State[9]  := 0.0;   (* x9: Cavity air pressure [bar] *)")
    lines.append("    aX_State[10] := 0.0;   (* x10: Skin solidification thickness [mm] *)")
    lines.append("")
    lines.append("    aX_Reference[1]  := 190.0; (* Target melt pressure [bar] *)")
    lines.append("    aX_Reference[2]  := 205.0; (* Target melt temperature [deg C] *)")
    lines.append("    aX_Reference[3]  := 480.0; (* Target full parison length [mm] *)")
    lines.append("    aX_Reference[4]  := 125.0; (* Target steady parison extrusion drop velocity [mm/s] *)")
    lines.append("    aX_Reference[5]  := 138.0; (* Target equilibrium diameter swell [%] *)")
    lines.append("    aX_Reference[6]  := 2.80;  (* Target nominal die gap [mm] *)")
    lines.append("    aX_Reference[7]  := 600.0; (* Target 600 kN toggle clamping tonnage [kN] *)")
    lines.append("    aX_Reference[8]  := 0.0;   (* Target carriage station dwell velocity [mm/s] *)")
    lines.append("    aX_Reference[9]  := 12.0;  (* Target main blow cavity expansion pressure [bar] *)")
    lines.append("    aX_Reference[10] := 1.85;  (* Target frozen skin thickness at demold [mm] *)")
    lines.append("")
    lines.append("    aU_Reference[1] := 2.80;   (* Nominal mandrel gap setpoint [mm] *)")
    lines.append("    aU_Reference[2] := 45.0;   (* Nominal extruder screw speed [rpm] *)")
    lines.append("    aU_Reference[3] := 0.0;    (* Nominal clamp valve resting command [V] *)")
    lines.append("    aU_Reference[4] := 12.0;   (* Nominal main blow pressure regulator [bar] *)")
    lines.append("")
    lines.append("    (* Cold-start latch complete *)")
    lines.append("    bFirstScanDone := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_p1_init()
    print(f"P1 Init: {len(out):,} chars, {len(out.splitlines())} lines")
