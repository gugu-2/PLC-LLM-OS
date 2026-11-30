# scratch/brewery_lauter_tun/p3_observer.py
"""
Phase 2: First-Principles Cyber-Physical State-Space Estimation
         & Darcy-Kozeny-Carman Grain Bed Permeability Observer
System: Commercial Brewery Automated 12-Meter Lauter Tun
States (8):
  x1 = Effective Grain Bed Differential Pressure dP_bed [mbar]
  x2 = Grain Bed Hydraulic Permeability Index K_perm [mD]
  x3 = Rake Blade Penetration Elevation h_rake [mm]
  x4 = Wort Run-Off Volumetric Flowrate Q_runoff [hL/h]
  x5 = Inline Optical Wort Turbidity tau_EBC [EBC]
  x6 = Sparging Water Header Temperature T_sparge [deg C]
  x7 = Lauter Grain Bed Core Temperature T_bed [deg C]
  x8 = Lautered Wort Specific Extract E_plato [deg Plato]
Inputs (8):
  u1 = Runoff Pump VFD Speed Command [%]
  u2 = Radial Drawdown Zone Valves Mean Aperture [%]
  u3 = Hydraulic Rake Lift Velocity Command [mm/s]
  u4 = Rotary Rake Angular Speed Command [rpm]
  u5 = Vorlauf-to-Kettle Divert Ratio [0..1]
  u6 = Sparge Water Flow Valve Command [%]
  u7 = Sparge Steam Heating Valve Command [%]
  u8 = Sparge Cold-Trim Mixing Valve Command [%]
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    # Define physically grounded 8x8 matrices for Ts = 0.020 s (20 ms)
    A = [
        [0.9820, -0.0145, -0.0032,  0.0420,  0.0000,  0.0000, -0.0040,  0.0085],
        [-0.0085, 0.9960, -0.0065, -0.0025,  0.0000,  0.0000,  0.0015, -0.0010],
        [0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0310, 0.0280,  0.0000,  0.9450,  0.0000,  0.0000,  0.0050, -0.0060],
        [0.0045, -0.0030, -0.0120,  0.0080,  0.9680,  0.0000,  0.0000,  0.0020],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9750,  0.0010,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0012,  0.0000,  0.0185,  0.9810,  0.0000],
        [0.0000,  0.0010,  0.0005, -0.0045,  0.0000,  0.0008,  0.0004,  0.9940],
    ]
    B = [
        [0.0850, -0.0620,  0.0120, -0.1800,  0.0000, -0.0150,  0.0000,  0.0000],
        [0.0000,  0.0000, -0.0450,  0.3200,  0.0000,  0.0040,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.3400,  0.2100,  0.0000,  0.0150, -0.0200,  0.0450,  0.0000,  0.0000],
        [0.0180,  0.0120, -0.0850,  0.4200, -0.1100,  0.0080,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0060,  0.1450, -0.1150],
        [0.0000,  0.0000,  0.0000,  0.0020,  0.0000,  0.0110,  0.0040, -0.0020],
        [-0.0080, -0.0040, 0.0020,  0.0350,  0.0000, -0.0180,  0.0010,  0.0000],
    ]
    C = [[1.0 if i == j else 0.0 for j in range(8)] for i in range(8)]
    # Minor cross-couplings in C and D for pressure-flow and turbidity-flow dynamics
    C[0][3] = 0.0120
    C[3][0] = -0.0080
    C[4][2] = -0.0025
    D = [[0.0 for _ in range(8)] for _ in range(8)]
    D[3][0] = 0.0500
    D[3][1] = 0.0350
    D[5][6] = 0.0120
    D[5][7] = -0.0100

    L = [[0.0 for _ in range(8)] for _ in range(8)]
    L_diag = [0.28, 0.12, 0.35, 0.32, 0.26, 0.30, 0.18, 0.22]
    for i in range(8):
        L[i][i] = L_diag[i]
    L[1][0] = -0.045  # dP innovation drives permeability observer K_perm!
    L[1][3] = 0.025   # Flow innovation drives permeability observer K_perm!
    L[6][5] = 0.035   # Sparge temp innovation informs bed thermal state

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (8x8 DISCRETE LUENBERGER & KOZENY-CARMAN OBSERVER) *)")
    a("(* ==================================================================================================================== *)")
    a("(* Cold-Start Initialization of 8x8 Discrete State-Space Matrices A, B, C, D, Luenberger Gain L, & MPC Weights Q, R, P *)")
    a("IF NOT bFirstScanInitDone THEN")
    a("    (* Discrete State Matrix A [8x8] *)")
    for i in range(8):
        for j in range(8):
            a(f"    rMatA_{i+1}_{j+1} := {A[i][j]:.6f};")
    a("    (* Discrete Input Matrix B [8x8] *)")
    for i in range(8):
        for j in range(8):
            a(f"    rMatB_{i+1}_{j+1} := {B[i][j]:.6f};")
    a("    (* Output Observation Matrix C [8x8] *)")
    for i in range(8):
        for j in range(8):
            a(f"    rMatC_{i+1}_{j+1} := {C[i][j]:.6f};")
    a("    (* Direct Feedthrough Matrix D [8x8] *)")
    for i in range(8):
        for j in range(8):
            a(f"    rMatD_{i+1}_{j+1} := {D[i][j]:.6f};")
    a("    (* Luenberger Observer Gain Matrix L [8x8] *)")
    for i in range(8):
        for j in range(8):
            a(f"    rMatL_{i+1}_{j+1} := {L[i][j]:.6f};")
    a("")
    a("    (* MPC Quadratic Cost Diagonal Weights Q, R, P *)")
    q_vals = [3.50, 1.80, 0.85, 2.40, 4.20, 8.50, 0.60, 1.20]
    r_vals = [0.15, 0.12, 0.45, 0.65, 0.30, 0.18, 0.25, 0.25]
    p_vals = [7.00, 3.60, 1.70, 4.80, 8.40, 17.0, 1.20, 2.40]
    for i in range(8):
        a(f"    rMPC_Q_{i+1} := {q_vals[i]:.4f};")
        a(f"    rMPC_R_{i+1} := {r_vals[i]:.4f};")
        a(f"    rMPC_P_{i+1} := {p_vals[i]:.4f};")
    a("")
    a("    (* Initial State Vector Seeding from Sensors *)")
    a("    rStateX_1 := rVotedDiffPress_Mbar;")
    a("    rStateX_2 := 185.0; (* Initial uncompacted malt bed permeability [mD] *)")
    a("    rStateX_3 := rVotedRakeHeight_Mm;")
    a("    rStateX_4 := rVotedRunoffFlow_HLH;")
    a("    rStateX_5 := rVotedTurbidity_EBC;")
    a("    rStateX_6 := rVotedSpargeTemp_DegC;")
    a("    rStateX_7 := rTempMashBed_DegC;")
    a("    rStateX_8 := rWortExtractOnlinePlato;")
    a("    rTheoreticalExtract_Kg := rRecipeGristMassKg * 0.785; (* Laboratory fine-grind extract ~78.5% *)")
    a("    iPackMLState := 1; (* Start cleanly in PackML STOPPED *)")
    a("    iLauterSubPhase := 0;")
    a("END_IF;")
    a("")

    a("(* Step 1: First-Principles Wort Rheology & Darcy-Kozeny-Carman Bed Resistance Calculation *)")
    a("(* Wort dynamic viscosity mu(T_bed, Plato) in [mPa*s] using exponential Arrhenius-Plato fit *)")
    a("rWortDynViscosity_mPas := 0.245 * EXP(185.0 / MAX(20.0, rStateX_7 + 65.0)) * (1.0 + 0.0285 * MAX(0.0, rStateX_8));")
    a("(* Kozeny-Carman grain bed permeability estimate based on instantaneous dP and runoff velocity *)")
    a("IF (rVotedRunoffFlow_HLH > 20.0) AND (rVotedDiffPress_Mbar > 3.0) THEN")
    a("    rBedHydraulicRes := rVotedDiffPress_Mbar / rVotedRunoffFlow_HLH;")
    a("    (* K_perm [mD] inversely proportional to apparent Darcy resistance scaled by viscosity and bed depth *)")
    a("    rEstBedPermeability_mD := (rWortDynViscosity_mPas * MAX(120.0, rRecipeNominalBedHeightMm) * 0.85) / MAX(0.015, rBedHydraulicRes);")
    a("ELSE")
    a("    rEstBedPermeability_mD := MAX(25.0, rStateX_2);")
    a("END_IF;")
    a("rEstBedPermeability_mD := MIN(450.0, MAX(15.0, rEstBedPermeability_mD));")
    a("(* Normalized compaction index [0..1]: 0=fluffy newly transferred bed, 1=severely compacted pancake *)")
    a("rEstBedCompactionIndex := 1.0 - ((rEstBedPermeability_mD - 15.0) / 435.0);")
    a("rEstBedCompactionIndex := MIN(1.0, MAX(0.0, rEstBedCompactionIndex));")
    a("")

    a("(* Step 2: Assemble Plant Measurement Vector y_meas[1..8] *)")
    a("rMeasY_1 := rVotedDiffPress_Mbar; (* False bottom differential pressure [mbar] *)")
    a("rMeasY_2 := rEstBedPermeability_mD; (* Darcy-derived permeability pseudo-measurement [mD] *)")
    a("rMeasY_3 := rVotedRakeHeight_Mm; (* Hydraulic rake lifting cylinder position [mm] *)")
    a("rMeasY_4 := rVotedRunoffFlow_HLH; (* Wort run-off volumetric flow [hL/h] *)")
    a("rMeasY_5 := rVotedTurbidity_EBC; (* Inline optical turbidity [EBC] *)")
    a("rMeasY_6 := rVotedSpargeTemp_DegC; (* Sparging water temperature [deg C] *)")
    a("rMeasY_7 := rTempMashBed_DegC; (* Grain bed core temperature [deg C] *)")
    a("rMeasY_8 := rWortExtractOnlinePlato; (* Inline Coriolis extract [deg Plato] *)")
    a("")

    a("(* Step 3: Explicit Unrolled 8x8 Output Observation y_hat = C * x_hat + D * u *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"(rMatC_{i}_{j} * rStateX_{j})" for j in range(1, 9)])
        d_terms = " + ".join([f"(rMatD_{i}_{j} * rInputU_{j})" for j in range(1, 9)])
        a(f"rPredY_{i} := {c_terms} + {d_terms};")
    a("")

    a("(* Step 4: Observer Innovation Vector e[1..8] = y_meas - y_hat *)")
    for i in range(1, 9):
        a(f"rInnovE_{i} := rMeasY_{i} - rPredY_{i};")
    a("")

    a("(* Step 5: Explicit Unrolled 8x8 Discrete State Propagation x_next = A * x + B * u + L * e *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(rMatA_{i}_{j} * rStateX_{j})" for j in range(1, 9)])
        b_terms = " + ".join([f"(rMatB_{i}_{j} * rInputU_{j})" for j in range(1, 9)])
        l_terms = " + ".join([f"(rMatL_{i}_{j} * rInnovE_{j})" for j in range(1, 9)])
        a(f"rStateX_Next_{i} := ({a_terms}) + ({b_terms}) + ({l_terms});")
    a("")

    a("(* Step 6: Nonlinear Physical State Bounds & Turbidity Slope Estimation *)")
    a("rStateX_1 := MIN(350.0, MAX(-10.0, rStateX_Next_1));")
    a("rStateX_2 := MIN(450.0, MAX(15.0, rStateX_Next_2));")
    a("rStateX_3 := MIN(620.0, MAX(0.0, rStateX_Next_3));")
    a("rStateX_4 := MIN(850.0, MAX(0.0, rStateX_Next_4));")
    a("rStateX_5 := MIN(250.0, MAX(0.0, rStateX_Next_5));")
    a("rStateX_6 := MIN(105.0, MAX(10.0, rStateX_Next_6));")
    a("rStateX_7 := MIN(100.0, MAX(10.0, rStateX_Next_7));")
    a("rStateX_8 := MIN(30.0, MAX(0.0, rStateX_Next_8));")
    a("")
    a("(* Low-pass filtered optical turbidity derivative d(EBC)/dt for Vorlauf trend prediction *)")
    a("rVorlaufClaritySlope := (0.85 * rVorlaufClaritySlope) + (0.15 * ((rVotedTurbidity_EBC - rPrevTurbidityFiltered) / rDtSec));")
    a("rPrevTurbidityFiltered := rVotedTurbidity_EBC;")
    a("")

    return "\n".join(lines)
