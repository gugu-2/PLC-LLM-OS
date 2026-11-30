# scratch/forge_p1b_init.py
# -*- coding: utf-8 -*-
"""
Module 1b: First-Scan Cold Start Initialization & Matrix Population
System: FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance
Initializes:
- Discrete State-Space Matrices A(8x8), B(8x4), C(4x8), D(4x4)
- Receding Horizon MPC Objective Matrices Q(8x8), R(4x4), P(8x8)
- Steel Alloy Grade Constitutive Constants (Hensel-Spittel Hot Metal Flow Stress)
- Hydraulic Cylinders, Fast Decompression Envelope, and 4-Corner Ram Geometry
"""

def generate_cold_start_init():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* COLD-START FIRST-SCAN RE-INITIALIZATION & CYBER-PHYSICAL MATRIX PARAMETER ALLOCATION                                 *)")
    a("(* ==================================================================================================================== *)")
    a("IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN")
    a("    (* --- RESET INTERNAL MASTER SYSTEM FLAGS & WATCHDOGS --- *)")
    a("    bCold_Start_Done := TRUE;")
    a("    nFSM_State := 10; (* State 10: CLEARED_HOMED *)")
    a("    nFSM_PreviousState := 0;")
    a("    nFSM_DwellTimer_ms := 0;")
    a("    bFSM_TransitionPermitted := FALSE;")
    a("    nDecompression_Timer_ms := 0;")
    a("    bDecompression_Complete := FALSE;")
    a("    bIngot_Contact_Detected := FALSE;")
    a("    rIngot_Contact_Position_mm := 0.0;")
    a("    nForging_Cycle_Stroke_Counter := 0;")
    a("    bSIF_WedgeLocks_Emergency_Engaged := FALSE;")
    a("    bSIF_Safety_Dump_Valves_Failsafe_Open := FALSE;")
    a("    bSIF_Safety_Trip_Latched := FALSE;")
    a("")
    a("    (* --- 100MS CLOCK DIVIDER INITIALIZATION --- *)")
    a("    nCycle_Clock_Divider_100ms := 0;")
    a("    bClock_Pulse_100ms := FALSE;")
    a("")
    a("    (* --- MPC LEARNING RATE & HIGH-SPEED SLEW RATE LIMITS --- *)")
    a("    rMPC_AlphaLearningRate := 0.0075;")
    a("    rMaxDeltaU_TiltBal_Pct := 4.50;")
    a("    rMaxDeltaU_MainLogic_Pct := 6.00;")
    a("    rMaxDeltaU_Decompress_Pct := 15.00;")
    a("    rMaxDeltaU_PullBack_Pct := 5.00;")
    a("")
    a("    (* --- PRESS GEOMETRIC DIMENSIONS & CYLINDER CROSS-SECTIONS --- *)")
    a("    rPress_Column_Pitch_X_mm := 3500.0; (* Transverse Pitch between Columns [mm] *)")
    a("    rPress_Column_Pitch_Y_mm := 2500.0; (* Longitudinal Pitch between Columns [mm] *)")
    a("    rRam_Total_Mass_ton := 450.0;       (* Moving Ram + Die Assembly [ton] *)")
    a("    rMain_Cylinder_Piston_Area_m2 := 2.851; (* 3x Plungers combined area [m2] *)")
    a("    rTiltBal_Cylinder_Area_m2 := 0.1134;    (* 4x Corner Balancing Plungers [m2] *)")
    a("    rPullBack_Cylinder_Area_m2 := 0.2268;   (* 2x Pull-Back Return Rams [m2] *)")
    a("    rHydraulic_Oil_Bulk_Modulus_bar := 16000.0; (* ISO VG 46 Oil Bulk Modulus [bar] *)")
    a("    rTotal_Trapped_Oil_Volume_m3 := 4.850;      (* Nominal Oil Volume under Pressure [m3] *)")
    a("")
    a("    (* --- STEEL ALLOY GRADE CONSTITUTIVE FLOW STRESS PARAMETER SELECTION --- *)")
    a("    CASE nSteel_Grade_Selection OF")
    a("        1: (* Heavy Nuclear Rotor Shaft: 26NiCrMoV14-5 / ASTM A470 Class 7 *)")
    a("            rMat_Const_A0_MPa := 345.0;")
    a("            rMat_Const_m1_Temp_Sensitivity := 0.00315;")
    a("            rMat_Const_m2_Strain_Hardening := 0.178;")
    a("            rMat_Const_m3_Strain_Rate_Sensitivity := 0.145;")
    a("            rMat_Const_m4_Strain_Softening := 0.0042;")
    a("            rFriction_Hill_Factor := 1.28;")
    a("        2: (* High-Strength Turbine Rotor: 30CrNiMo8 / DIN 1.6580 *)")
    a("            rMat_Const_A0_MPa := 380.0;")
    a("            rMat_Const_m1_Temp_Sensitivity := 0.00330;")
    a("            rMat_Const_m2_Strain_Hardening := 0.192;")
    a("            rMat_Const_m3_Strain_Rate_Sensitivity := 0.152;")
    a("            rMat_Const_m4_Strain_Softening := 0.0048;")
    a("            rFriction_Hill_Factor := 1.32;")
    a("        3: (* Aerospace Superalloy Turbine Disk: Inconel 718 (UNS N07718) *)")
    a("            rMat_Const_A0_MPa := 520.0;")
    a("            rMat_Const_m1_Temp_Sensitivity := 0.00285;")
    a("            rMat_Const_m2_Strain_Hardening := 0.225;")
    a("            rMat_Const_m3_Strain_Rate_Sensitivity := 0.168;")
    a("            rMat_Const_m4_Strain_Softening := 0.0035;")
    a("            rFriction_Hill_Factor := 1.45;")
    a("    ELSE")
    a("        (* Standard Nuclear Pressure Vessel Steel: 20MnMoNi5-5 / ASTM A508 Class 3 *)")
    a("        rMat_Const_A0_MPa := 310.0;")
    a("        rMat_Const_m1_Temp_Sensitivity := 0.00310;")
    a("        rMat_Const_m2_Strain_Hardening := 0.170;")
    a("        rMat_Const_m3_Strain_Rate_Sensitivity := 0.138;")
    a("        rMat_Const_m4_Strain_Softening := 0.0040;")
    a("        rFriction_Hill_Factor := 1.24;")
    a("    END_CASE;")
    a("")

    # State space A matrix (8x8)
    a("    (* --- DISCRETE STATE-SPACE MATRIX mA_Matrix (8x8) POPULATION (Ts = 5.0 ms) --- *)")
    a("    (* State Vector: [1]=Z_ram [mm], [2]=V_ram [mm/s], [3]=Tilt_X [mm], [4]=Tilt_Y [mm], *)")
    a("    (*               [5]=P_main [bar], [6]=DeltaP_bal [bar], [7]=FlowStress [MPa], [8]=P_accum [bar] *)")
    
    A_vals = [
        [1.0000, 0.0050, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.9820, -0.0150, -0.0120, 0.0450, 0.0120, -0.0380, 0.0080],
        [0.0000, 0.0008, 0.9650, 0.0025, 0.0085, -0.0350, 0.0120, 0.0000],
        [0.0000, 0.0006, 0.0025, 0.9680, 0.0065, -0.0280, 0.0095, 0.0000],
        [0.0000, -0.0850, 0.0040, 0.0030, 0.9420, 0.0000, 0.0250, 0.0480],
        [0.0000, 0.0000, 0.1250, 0.0950, 0.0000, 0.9250, 0.0000, 0.0150],
        [0.0000, 0.0420, 0.0000, 0.0000, 0.0000, 0.0000, 0.9880, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, -0.0320, -0.0120, 0.0000, 0.9950]
    ]

    for i in range(1, 9):
        for j in range(1, 9):
            val = A_vals[i-1][j-1]
            a(f"    mA_Matrix[{i}, {j}] := {val:.4f};")
    a("")

    # State space B matrix (8x4)
    a("    (* --- DISCRETE INPUT COUPLING MATRIX mB_Matrix (8x4) POPULATION --- *)")
    a("    (* Control Vector: [1]=MainValve [%], [2]=TiltBalValve [%], [3]=DecompValve [%], [4]=PullBackValve [%] *)")
    B_vals = [
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0520, 0.0140, -0.0850, -0.0620],
        [0.0015, -0.0480, 0.0000, 0.0000],
        [0.0012, -0.0390, 0.0000, 0.0000],
        [0.1850, 0.0000, -0.2450, 0.0000],
        [0.0000, 0.2250, 0.0000, 0.0000],
        [0.0180, 0.0000, 0.0000, 0.0000],
        [-0.0950, -0.0450, 0.0000, 0.0000]
    ]

    for i in range(1, 9):
        for m in range(1, 5):
            val = B_vals[i-1][m-1]
            a(f"    mB_Matrix[{i}, {m}] := {val:.4f};")
    a("")

    # State space C matrix (4x8)
    a("    (* --- DISCRETE OUTPUT MEASUREMENT MATRIX mC_Matrix (4x8) POPULATION --- *)")
    a("    (* Measured Outputs: [1]=Z_ram [mm], [2]=Tilt_Magnitude [mm], [3]=P_main [bar], [4]=Press_Force [MN] *)")
    C_vals = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.7071, 0.7071, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.2851, 0.0113, 0.0000, 0.0000]
    ]

    for i in range(1, 5):
        for j in range(1, 9):
            val = C_vals[i-1][j-1]
            a(f"    mC_Matrix[{i}, {j}] := {val:.4f};")
    a("")

    # State space D matrix (4x4)
    a("    (* --- DISCRETE DIRECT FEEDTHROUGH MATRIX mD_Matrix (4x4) POPULATION --- *)")
    for i in range(1, 5):
        for m in range(1, 5):
            a(f"    mD_Matrix[{i}, {m}] := 0.0000;")
    a("")

    # MPC Weight Matrix Q (8x8)
    a("    (* --- MPC QUADRATIC STATE PENALTY MATRIX mQ_StateWeight (8x8) POPULATION --- *)")
    Q_diag = [120.0, 45.0, 850.0, 850.0, 95.0, 65.0, 15.0, 110.0]
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                a(f"    mQ_StateWeight[{i}, {j}] := {Q_diag[i-1]:.2f}; (* Diagonal penalty state x[{i}] *)")
            else:
                a(f"    mQ_StateWeight[{i}, {j}] := 0.00;")
    a("")

    # MPC Weight Matrix R (4x4)
    a("    (* --- MPC QUADRATIC ACTUATOR EFFORT MATRIX mR_ActuatorWeight (4x4) POPULATION --- *)")
    R_diag = [2.50, 4.20, 1.80, 2.20]
    for m in range(1, 5):
        for l in range(1, 5):
            if m == l:
                a(f"    mR_ActuatorWeight[{m}, {l}] := {R_diag[m-1]:.2f}; (* Actuator effort penalty u[{m}] *)")
            else:
                a(f"    mR_ActuatorWeight[{m}, {l}] := 0.00;")
    a("")

    # MPC Weight Matrix P (8x8)
    a("    (* --- MPC TERMINAL COSTATE WEIGHT MATRIX mP_TerminalWeight (8x8) POPULATION --- *)")
    P_diag = [240.0, 90.0, 1850.0, 1850.0, 195.0, 130.0, 30.0, 220.0]
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                a(f"    mP_TerminalWeight[{i}, {j}] := {P_diag[i-1]:.2f}; (* Terminal cost weight x[{i}] *)")
            else:
                a(f"    mP_TerminalWeight[{i}, {j}] := 0.00;")
    a("")

    # State Vector and Reference Vector Initialization
    a("    (* --- STATE VECTOR AND REFERENCE SETPOINTS INITIALIZATION --- *)")
    init_x = [1200.0, 0.0, 0.0, 0.0, 180.0, 0.0, 150.0, 315.0]
    ref_x = [650.0, 0.0, 0.0, 0.0, 180.0, 0.0, 150.0, 315.0]
    for i in range(1, 9):
        a(f"    aX_Current[{i}] := {init_x[i-1]:.2f};")
        a(f"    aX_Predicted[{i}] := {init_x[i-1]:.2f};")
        a(f"    aX_Reference[{i}] := {ref_x[i-1]:.2f};")
    a("")

    for m in range(1, 5):
        a(f"    aU_Current[{m}] := 0.0;")
        a(f"    aU_Reference[{m}] := 0.0;")
        a(f"    aY_Estimated[{m}] := 0.0;")
    a("")

    # Initialize SPC Sample Buffers
    a("    (* --- SPC SAMPLE BUFFER ZERO-TARE INITIALIZATION --- *)")
    a("    FOR nLoopIdx1 := 1 TO 32 DO")
    a("        aThickness_Sample_Buffer[nLoopIdx1] := 650.0;")
    a("        aTilt_Sample_Buffer[nLoopIdx1] := 0.05;")
    a("    END_FOR;")
    a("    nSPC_Sample_Pointer := 1;")
    a("    nSPC_Total_Sample_Count := 32;")
    a("    rSPC_Thickness_Sum := 650.0 * 32.0;")
    a("    rSPC_Thickness_SumSq := (650.0 * 650.0) * 32.0;")
    a("    rSPC_Tilt_Sum := 0.05 * 32.0;")
    a("    rSPC_Tilt_SumSq := (0.05 * 0.05) * 32.0;")
    a("    rSPC_Forged_Thickness_Mean_mm := 650.0;")
    a("    rSPC_Forged_Thickness_StdDev_mm := 0.25;")
    a("    rSPC_Forged_Thickness_Cpk := 1.67;")
    a("    rSPC_Ram_Parallelism_Cpk := 1.72;")
    a("")
    a("END_IF; (* END COLD START FIRST-SCAN INITIALIZATION *)")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_cold_start_init()
    print(f"Cold Start Init generated: {len(s):,} chars, {len(s.splitlines())} lines")
