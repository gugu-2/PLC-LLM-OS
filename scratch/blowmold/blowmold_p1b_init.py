#!/usr/bin/env python3
"""
blowmold_p1b_init.py
Generates the cold-start initialization phase for FB_Plastics_BlowMolding_128PointParisonWDS_FuelTank.
Initializes:
- 8x8 discrete state-space matrices A, B, C, D, and Kalman observer gain K
- MPC quadratic cost matrices Q, R, P
- Explicit 128-point parison wall thickness profile setpoints (WDS axial gap & PWDS radial deformation)
- Initial state trajectories and nominal reference vectors
- Rolling SPC FIFO history buffers
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* COLD-START FIRST-CYCLE INITIALIZATION: MATRICES, 128-PT PROFILES, MPC WEIGHTS & SPC       *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* --- 1. SYSTEM DISCRETE STATE-SPACE DYNAMICS MATRIX A (8x8) --- *)")
    lines.append("    (* Discrete sampling interval Ts = 20 ms (50 Hz control loop)                       *)")
    
    # Define realistic discrete state space matrices for viscoelastic blow molding
    # States:
    # x1: Parison axial melt velocity [mm/s]
    # x2: Parison outer diameter swell ratio [%]
    # x3: Die lip melt pressure [bar]
    # x4: Cavity internal needle inflation pressure [bar]
    # x5: Mold pinch-off weld seam temperature [deg C]
    # x6: In-mold internal cooling air / N2 heat extraction rate [kW]
    # x7: Dynamic parison wall thickness at pinch zone [um]
    # x8: Clamping toggle tie-bar strain load [kN]
    
    a_matrix = [
        [0.9120, -0.0150,  0.0340,  0.0000,  0.0025,  0.0000, -0.0180,  0.0000],
        [0.0240,  0.8850, -0.0120,  0.0000,  0.0040,  0.0000,  0.0350,  0.0000],
        [-0.0850, 0.0450,  0.9420,  0.0000, -0.0110,  0.0000,  0.0620,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.9650,  0.0000, -0.0450, -0.0150,  0.0000],
        [-0.0050, 0.0000,  0.0080,  0.0000,  0.9780, -0.0820,  0.0140,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0320,  0.0650,  0.8950,  0.0000,  0.0000],
        [0.0420,  0.0880,  0.0180, -0.0550,  0.0120,  0.0000,  0.9250,  0.0000],
        [0.0000,  0.0000,  0.0150,  0.0480,  0.0000,  0.0000,  0.0000,  0.9850]
    ]

    for i in range(1, 9):
        for j in range(1, 9):
            val = a_matrix[i-1][j-1]
            lines.append(f"    mA_Matrix[{i}, {j}] := {val:8.4f}; (* A[{i},{j}]: Coupling state {j} -> state {i} *)")
    lines.append("")

    lines.append("    (* --- 2. DISCRETE CONTROL INPUT COUPLING MATRIX B (8x4) --- *)")
    lines.append("    (* Inputs: u1: WDS Gap [mm], u2: PWDS [%], u3: Blow Press [bar], u4: Cryo N2 Flow [%] *)")
    b_matrix = [
        [ 0.1450, -0.0220,  0.0000,  0.0000],
        [ 0.0850,  0.1950,  0.0000,  0.0000],
        [-0.3200,  0.0650,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.4200, -0.0550],
        [ 0.0120,  0.0000,  0.0000, -0.1850],
        [ 0.0000,  0.0000,  0.0750,  0.5850],
        [ 0.2850,  0.1450, -0.1150,  0.0000],
        [ 0.0000,  0.0000,  0.0880,  0.0000]
    ]
    for i in range(1, 9):
        for m in range(1, 5):
            val = b_matrix[i-1][m-1]
            lines.append(f"    mB_Matrix[{i}, {m}] := {val:8.4f}; (* B[{i},{m}]: Actuator {m} -> state {i} *)")
    lines.append("")

    lines.append("    (* --- 3. DISCRETE OUTPUT MEASUREMENT MATRIX C (8x8) --- *)")
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.0 if i == j else 0.0
            lines.append(f"    mC_Matrix[{i}, {j}] := {val:8.4f}; (* C[{i},{j}]: State {j} direct measurement mapping *)")
    lines.append("")

    lines.append("    (* --- 4. DISCRETE DIRECT FEEDTHROUGH MATRIX D (8x4) --- *)")
    for i in range(1, 9):
        for m in range(1, 5):
            lines.append(f"    mD_Matrix[{i}, {m}] :=   0.0000; (* D[{i},{m}]: Strictly proper system direct transmission zero *)")
    lines.append("")

    lines.append("    (* --- 5. STEADY-STATE KALMAN INNOVATION GAIN MATRIX K (8x8) --- *)")
    k_gains = [0.185, 0.165, 0.210, 0.245, 0.145, 0.190, 0.220, 0.125]
    for i in range(1, 9):
        for j in range(1, 9):
            val = k_gains[i-1] if i == j else 0.005 * (1.0 / (abs(i - j) + 1.0))
            lines.append(f"    mK_KalmanGain[{i}, {j}] := {val:8.4f}; (* K[{i},{j}]: Kalman filter innovation filter gain *)")
    lines.append("")

    lines.append("    (* --- 6. MPC QUADRATIC STATE ERROR WEIGHTING MATRIX Q (8x8) --- *)")
    q_diag = [12.5, 8.5, 25.0, 45.0, 35.0, 18.0, 65.0, 15.0]
    for i in range(1, 9):
        for j in range(1, 9):
            val = q_diag[i-1] if i == j else 0.0
            lines.append(f"    mQ_StateWeight[{i}, {j}] := {val:8.2f}; (* Q[{i},{j}]: State {i} quadratic tracking error penalty *)")
    lines.append("")

    lines.append("    (* --- 7. MPC QUADRATIC ACTUATOR RATE PENALTY MATRIX R (4x4) --- *)")
    r_diag = [4.5, 3.8, 2.2, 1.8]
    for i in range(1, 5):
        for j in range(1, 5):
            val = r_diag[i-1] if i == j else 0.0
            lines.append(f"    mR_ActuatorWeight[{i}, {j}] := {val:8.2f}; (* R[{i},{j}]: Actuator {i} effort & slew penalty *)")
    lines.append("")

    lines.append("    (* --- 8. MPC RICCATI TERMINAL STATE COST MATRIX P (8x8) --- *)")
    p_diag = [28.5, 19.5, 55.0, 95.0, 78.0, 42.0, 145.0, 35.0]
    for i in range(1, 9):
        for j in range(1, 9):
            val = p_diag[i-1] if i == j else 0.0
            lines.append(f"    mP_TerminalWeight[{i}, {j}] := {val:8.2f}; (* P[{i},{j}]: Terminal stage {i} stability Lyapunov weight *)")
    lines.append("")

    lines.append("    (* --- 9. NOMINAL STATE REFERENCE VECTOR aX_Reference [1..8] --- *)")
    lines.append("    aX_Reference[1] :=  185.00; (* x1 ref: Nominal parison extrusion melt velocity [mm/s] *)")
    lines.append("    aX_Reference[2] :=  145.00; (* x2 ref: Target outer diameter die swell ratio [%] *)")
    lines.append("    aX_Reference[3] :=  210.00; (* x3 ref: Target parison die head melt pressure [bar] *)")
    lines.append("    aX_Reference[4] :=   12.00; (* x4 ref: Target high-pressure main expansion needle blow [bar] *)")
    lines.append("    aX_Reference[5] :=  198.50; (* x5 ref: Target bottom pinch-off weld seam interface temp [deg C] *)")
    lines.append("    aX_Reference[6] :=   45.00; (* x6 ref: Target cryogenic nitrogen heat extraction rate [kW] *)")
    lines.append("    aX_Reference[7] := 3200.00; (* x7 ref: Target pinch-off zone wall thickness [um] *)")
    lines.append("    aX_Reference[8] := 2000.00; (* x8 ref: Target clamping toggle lockup tonnage [kN] *)")
    lines.append("")

    lines.append("    (* --- 10. NOMINAL CONTROL INPUT REFERENCE VECTOR aU_Reference [1..4] --- *)")
    lines.append("    aU_Reference[1] :=    3.25; (* u1 ref: Nominal axial WDS die gap [mm] *)")
    lines.append("    aU_Reference[2] :=    0.00; (* u2 ref: Nominal dynamic PWDS radial ring deformation [%] *)")
    lines.append("    aU_Reference[3] :=   12.00; (* u3 ref: Nominal main blow pressure valve setpoint [bar] *)")
    lines.append("    aU_Reference[4] :=   65.00; (* u4 ref: Nominal cryogenic N2 circulation valve setpoint [%] *)")
    lines.append("")

    lines.append("    (* --- 11. 128-POINT DYNAMIC PARISON WALL THICKNESS CALIBRATED PROFILE PROGRAM --- *)")
    lines.append("    (* Master program for 50-Liter Automotive Multi-Layer Fuel Tank:                   *)")
    lines.append("    (* Points 001..018: Tank Neck & Filler Spud (Reinforced heavy wall, WDS = 4.8..5.8 mm) *)")
    lines.append("    (* Points 019..052: Upper Saddle Chamber (Asymmetric corner stretch, PWDS active)  *)")
    lines.append("    (* Points 053..092: Lower Main Fuel Reservoir & Pump Module Well (High blow-ratio) *)")
    lines.append("    (* Points 093..128: Bottom Pinch-off Weld Seam & Tail Flash (Impact reinforcement) *)")
    
    # Generate explicit 128 profile points with genuine calculated parameters
    import math
    for pt in range(1, 129):
        # Fuel tank profile calculation
        if pt <= 18:
            # Neck & Spud
            frac = (pt - 1) / 17.0
            wds = 5.60 - 0.90 * frac
            pwds = 5.0 * math.sin(frac * math.pi)
        elif pt <= 52:
            # Upper Saddle Chamber
            frac = (pt - 18) / 34.0
            wds = 4.70 - 1.80 * math.sin(frac * math.pi)
            pwds = 18.5 * math.sin(frac * 2.0 * math.pi)
        elif pt <= 92:
            # Main Fuel Reservoir
            frac = (pt - 52) / 40.0
            wds = 2.90 + 0.85 * math.sin(frac * math.pi)
            pwds = -12.0 * math.cos(frac * math.pi)
        else:
            # Bottom Pinch-Off Weld Line
            frac = (pt - 92) / 36.0
            wds = 3.75 + 1.85 * frac
            pwds = 8.0 * math.sin(frac * math.pi)
        
        lines.append(f"    aParisonWDS_SetProfile[{pt:3d}]     := {wds:6.3f}; (* Pt {pt:3d}: WDS axial slit gap setpoint [mm] *)")
        lines.append(f"    aParisonPWDS_RadialProfile[{pt:3d}] := {pwds:6.2f}; (* Pt {pt:3d}: PWDS radial deformation setpoint [%] *)")
        lines.append(f"    aParisonActualProfile[{pt:3d}]      :=   3.200; (* Pt {pt:3d}: Initial actual thickness baseline [mm] *)")
        lines.append(f"    aParisonThicknessVariance[{pt:3d}]  :=   0.005; (* Pt {pt:3d}: Baseline wall thickness variance [mm2] *)")
    lines.append("")

    lines.append("    (* --- 12. INITIALIZE MPC PREDICTION TRAJECTORIES (Horizon N=8) --- *)")
    for k in range(9):
        for i in range(1, 9):
            lines.append(f"    aX_Traj[{k}, {i}] := aX_Reference[{i}]; (* Horizon stage {k}, State {i} initial estimate *)")
    lines.append("")

    for k in range(8):
        for m in range(1, 5):
            lines.append(f"    aU_Traj[{k}, {m}] := aU_Reference[{m}]; (* Horizon stage {k}, Control {m} initial estimate *)")
    lines.append("")

    for k in range(9):
        for i in range(1, 9):
            lines.append(f"    aLambda_Costate[{k}, {i}] := 0.0000; (* Horizon stage {k}, Adjoint costate multiplier {i} *)")
    lines.append("")

    lines.append("    (* --- 13. INITIALIZE SPC ROLLING HISTORY BUFFERS (50 SAMPLES) --- *)")
    for b in range(1, 51):
        lines.append(f"    aPartWeightHistory[{b:2d}]    := 6250.000; (* History slot {b:2d}: Initial baseline part weight [g] *)")
        lines.append(f"    aWallThicknessHistory[{b:2d}] := 3.200;    (* History slot {b:2d}: Initial baseline wall thickness [mm] *)")
        lines.append(f"    aVolumeHistory[{b:2d}]        := 50.050;   (* History slot {b:2d}: Initial baseline volume [L] *)")
    lines.append("")

    lines.append("    (* --- 14. INITIALIZE OBSERVER STATES & SENSOR VOTED BASELINES --- *)")
    for i in range(1, 9):
        lines.append(f"    aX_State[{i}] := aX_Reference[{i}];")
        lines.append(f"    aX_Pred[{i}]  := aX_Reference[{i}];")
        lines.append(f"    aY_Output[{i}]:= aX_Reference[{i}];")
        lines.append(f"    aX_Error[{i}] := 0.0000;")
    lines.append("")
    lines.append("    rVoted_MandrelPos_mm       := 2.5000;")
    lines.append("    rVoted_DieMeltPress_bar    := aX_Reference[3];")
    lines.append("    rVoted_BlowNeedlePress_bar := 0.0000;")
    lines.append("    rVoted_ClampTonnage_kN     := 0.0000;")
    lines.append("    rVoted_MoldCoolDeltaT_degC := 2.5000;")
    lines.append("    rVoted_ParisonSagLen_mm    := 0.0000;")
    lines.append("")
    lines.append("    (* First-cycle cold-start latch completion *)")
    lines.append("    bInitialized := TRUE;")
    lines.append("END_IF;")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Cold Start Init generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
