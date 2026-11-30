# scratch/brewery_lauter_tun_rake/gen_p2_statespace.py
"""
Phase 2: First-Principles Cyber-Physical State-Space Estimation & Darcy-Kozeny-Carman Observer
System: Heavy Industrial Commercial Brewhouse 12-Meter Diameter Lauter Tun
Architecture: 8x8 Discrete State-Space (A, B, C, D) + 8x8 Luenberger Observer Matrix L
"""

def generate_statespace():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POROUS BED OBSERVER                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* State Vector x[1..8]:                                                                                                *)")
    a("(*   x1 = Bed Differential Pressure dP_bed [mbar]                                                                       *)")
    a("(*   x2 = Porous Bed Permeability K_perm [10^-11 m2]                                                                    *)")
    a("(*   x3 = Rake Blade Elevation h_rake [mm] above false bottom                                                           *)")
    a("(*   x4 = Wort Run-Off Volumetric Flow Q_runoff [hL/h]                                                                  *)")
    a("(*   x5 = Inline Optical Turbidity Turb [EBC]                                                                           *)")
    a("(*   x6 = Sparging Water Header Temperature T_sparge [deg C]                                                            *)")
    a("(*   x7 = Grain Bed Core Temperature T_bed [deg C]                                                                      *)")
    a("(*   x8 = Wort Extract Concentration Plato [deg Plato]                                                                  *)")
    a("(* Control Vector u[1..8]:                                                                                              *)")
    a("(*   u1 = Wort Run-Off VFD Pump Speed Command [%]                                                                       *)")
    a("(*   u2 = Master Run-Off Throttling Valve Command [%]                                                                   *)")
    a("(*   u3 = Hydraulic Rake Lifting Servo Velocity Command [mm/s]                                                          *)")
    a("(*   u4 = Rake Rotary Planetary Speed Setpoint [rpm]                                                                    *)")
    a("(*   u5 = Vorlauf Recirculation / Kettle Transfer Diversion Split [0..1]                                                 *)")
    a("(*   u6 = Sparging Water Flow Modulating Valve Setpoint [%]                                                             *)")
    a("(*   u7 = Sparging Water Steam Heating Valve [%]                                                                        *)")
    a("(*   u8 = Sparging Cold Water Trim Balancing Valve [%]                                                                  *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Step 2.1: First-Principles Fluid & Porous Bed Thermodynamics Model *)")
    a("(* Dynamic wort viscosity mu(T, Plato) in [Pa.s] using expanded Arrhenius model *)")
    a("rWortViscosity_Pas := 0.001002 * EXP((1740.0 / (rVotedSpargeTemp_DegC + 273.15)) - 5.82) * (1.0 + (0.028 * rVotedWortExtract_Plato) + (0.00042 * rVotedWortExtract_Plato * rVotedWortExtract_Plato));")
    a("IF (rWortViscosity_Pas < 0.0006) THEN rWortViscosity_Pas := 0.0006; END_IF;")
    a("IF (rWortViscosity_Pas > 0.0080) THEN rWortViscosity_Pas := 0.0080; END_IF;")
    a("")

    a("(* Superficial filtration velocity v_sup = Q_runoff / TunArea in [m/s] (Tun Area = 113.097 m2) *)")
    a("rSuperficialVelocity_MS := (rVotedRunoffFlow_HLH * 0.1) / (3600.0 * 113.097);")
    a("")

    a("(* Grain Bed Dynamic Porosity epsilon tracking compaction and rake knife loosening *)")
    a("IF (rVotedDiffPress_Mbar > 5.0) THEN")
    a("    rGrainBedPorosity_Eps := 0.44 - (0.00075 * rVotedDiffPress_Mbar) + (0.00012 * rVotedRakeHeight_Mm) + (0.015 * rVotedRakeSpeed_Rpm);")
    a("ELSE")
    a("    rGrainBedPorosity_Eps := 0.44;")
    a("END_IF;")
    a("IF (rGrainBedPorosity_Eps < 0.22) THEN rGrainBedPorosity_Eps := 0.22; END_IF;")
    a("IF (rGrainBedPorosity_Eps > 0.55) THEN rGrainBedPorosity_Eps := 0.55; END_IF;")
    a("")

    a("(* Kozeny-Carman Bed Permeability K_perm in [10^-11 m2] *)")
    a("rBedFiltrationPermeability_K := ((rGrainBedPorosity_Eps * rGrainBedPorosity_Eps * rGrainBedPorosity_Eps) * (rMeanParticleDiameter_M * rMeanParticleDiameter_M)) / (180.0 * (1.0 - rGrainBedPorosity_Eps) * (1.0 - rGrainBedPorosity_Eps)) * 1.0E11;")
    a("IF (rBedFiltrationPermeability_K < 5.0) THEN rBedFiltrationPermeability_K := 5.0; END_IF;")
    a("IF (rBedFiltrationPermeability_K > 450.0) THEN rBedFiltrationPermeability_K := 450.0; END_IF;")
    a("")

    a("(* Specific cake resistance alpha = 1 / (rho_bed * (1-eps) * K_perm) *)")
    a("rSpecificFiltrationResistance_Alpha := 1.0E11 / (1060.0 * (1.0 - rGrainBedPorosity_Eps) * rBedFiltrationPermeability_K);")
    a("")

    a("(* Dynamic Gravity Siphon Decoupling Head & Suction Buffer *)")
    a("rGravityDecouplingHead_Mbar := (1040.0 * 9.81 * (rTunLevel_Mm - rGrantSiphonLevel_Mm) * 0.001) * 0.01;")
    a("rSuctionVacuumBuffer_Mbar := rGrantSuctionPressure_Bar * 1000.0 + rGravityDecouplingHead_Mbar - rVotedDiffPress_Mbar;")
    a("")

    a("(* Step 2.2: Continuous-to-Discrete State-Space Model Matrix Definitions (Ts = 0.020 s) *)")
    # Matrix A
    matA = [
        [0.9820, -0.0185, -0.0042,  0.0380,  0.0000, -0.0012, -0.0025,  0.0140],
        [0.0000,  0.9750,  0.0320, -0.0210,  0.0000,  0.0008,  0.0015, -0.0050],
        [0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0120,  0.0450,  0.0080,  0.9650,  0.0000,  0.0000,  0.0000, -0.0080],
        [0.0250, -0.0150,  0.0420,  0.0180,  0.9400,  0.0000,  0.0000,  0.0050],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9250,  0.0120,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0350,  0.9620,  0.0000],
        [-0.001,  0.0000,  0.0000, -0.0045,  0.0000,  0.0000,  0.0000,  0.9985]
    ]
    for i in range(8):
        for j in range(8):
            a(f"rMatA_{i+1}_{j+1} := {matA[i][j]:.6f};")
    a("")

    # Matrix B
    matB = [
        [ 0.0850, -0.0420, -0.0025, -0.0350,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0320,  0.0180,  0.0085,  0.0480,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.1250,  0.0850,  0.0000,  0.0120,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0150, -0.0080,  0.0250,  0.0380, -0.0120,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0150,  0.0950, -0.0820],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0180,  0.0050, -0.0040],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0240,  0.0000,  0.0000]
    ]
    for i in range(8):
        for j in range(8):
            a(f"rMatB_{i+1}_{j+1} := {matB[i][j]:.6f};")
    a("")

    # Matrix C (Identity)
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            a(f"rMatC_{i+1}_{j+1} := {val:.4f};")
    a("")

    # Matrix D (Zeros)
    for i in range(8):
        for j in range(8):
            a(f"rMatD_{i+1}_{j+1} := 0.0000;")
    a("")

    # Matrix L (Luenberger Observer Gain Matrix 8x8)
    matL = [
        [0.2450, 0.0120, 0.0000, 0.0350, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0180, 0.1950, 0.0050, 0.0220, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.3500, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0420, 0.0280, 0.0000, 0.2800, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0150, 0.0000, 0.3100, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2900, 0.0150, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0180, 0.2650, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0050, 0.0000, 0.0000, 0.0000, 0.2200]
    ]
    for i in range(8):
        for j in range(8):
            a(f"rMatL_{i+1}_{j+1} := {matL[i][j]:.6f};")
    a("")

    a("(* Step 2.3: Measured Observation Vector Assembly y_meas[1..8] *)")
    a("rStateY_Meas_1 := rVotedDiffPress_Mbar;")
    a("rStateY_Meas_2 := rBedFiltrationPermeability_K;")
    a("rStateY_Meas_3 := rVotedRakeHeight_Mm;")
    a("rStateY_Meas_4 := rVotedRunoffFlow_HLH;")
    a("rStateY_Meas_5 := rVotedTurbidity_EBC;")
    a("rStateY_Meas_6 := rVotedSpargeTemp_DegC;")
    a("rStateY_Meas_7 := rTunBedTemp_DegC;")
    a("rStateY_Meas_8 := rVotedWortExtract_Plato;")
    a("")

    a("(* Step 2.4: Observation Estimation y_est = C*x + D*u *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"(rMatC_{i}_{j} * rStateX_{j})" for j in range(1, 9)])
        d_terms = " + ".join([f"(rMatD_{i}_{j} * rInputU_{j})" for j in range(1, 9)])
        a(f"rStateY_Est_{i} := ({c_terms}) + ({d_terms});")
        a(f"rStateY_Innov_{i} := rStateY_Meas_{i} - rStateY_Est_{i};")
    a("")

    a("(* Step 2.5: Prior State Prediction x_pred = A*x + B*u *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(rMatA_{i}_{j} * rStateX_{j})" for j in range(1, 9)])
        b_terms = " + ".join([f"(rMatB_{i}_{j} * rInputU_{j})" for j in range(1, 9)])
        a(f"rStateX_Pred_{i} := ({a_terms}) + ({b_terms});")
    a("")

    a("(* Step 2.6: State Correction via Luenberger Innovation Gain: x[k+1] = x_pred + L*innov *)")
    for i in range(1, 9):
        l_terms = " + ".join([f"(rMatL_{i}_{j} * rStateY_Innov_{j})" for j in range(1, 9)])
        a(f"rStateX_{i} := rStateX_Pred_{i} + ({l_terms});")
    a("")

    a("(* Step 2.7: Cyber-Physical State Bounding & Non-Physical Value Clamping *)")
    a("IF (rStateX_1 < 0.0) THEN rStateX_1 := 0.0; END_IF; (* dP cannot be negative *)")
    a("IF (rStateX_2 < 1.0) THEN rStateX_2 := 1.0; END_IF; (* Kperm minimum floor *)")
    a("IF (rStateX_3 < rMinRakeSafetyFloorMm) THEN rStateX_3 := rMinRakeSafetyFloorMm; END_IF;")
    a("IF (rStateX_3 > rMaxRakeHeightMm) THEN rStateX_3 := rMaxRakeHeightMm; END_IF;")
    a("IF (rStateX_4 < 0.0) THEN rStateX_4 := 0.0; END_IF; (* Runoff flow floor *)")
    a("IF (rStateX_5 < 0.0) THEN rStateX_5 := 0.0; END_IF; (* Turbidity floor *)")
    a("IF (rStateX_6 < 10.0) THEN rStateX_6 := 10.0; END_IF;")
    a("IF (rStateX_6 > 98.0) THEN rStateX_6 := 98.0; END_IF;")
    a("IF (rStateX_7 < 10.0) THEN rStateX_7 := 10.0; END_IF;")
    a("IF (rStateX_7 > 98.0) THEN rStateX_7 := 98.0; END_IF;")
    a("IF (rStateX_8 < 0.0) THEN rStateX_8 := 0.0; END_IF; (* Plato floor *)")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_statespace()
    print(f"gen_p2_statespace generated: {len(txt):,} characters, {len(txt.splitlines()):,} lines")
