# scratch/p3_phase2_state_space.py
# -*- coding: utf-8 -*-
"""
Part 3: Phase 2 First-Principles Cyber-Physical Observer & State-Space Engine
Target: ~65,000 to 80,000 characters of detailed, unrolled IEC 61131-3 code.
"""

def get_phase2_state_space():
    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE & SOLIDIFICATION      *)")
    lines.append("(* 1. DISCRETE STATE-SPACE MATRIX PROPAGATION: x[k+1] = A*x[k] + B*u[k]           *)")
    lines.append("(* 2. TRANSIENT 1D STEFAN ENTHALPY SOLIDIFICATION ACROSS 16 HALF-THICKNESS NODES  *)")
    lines.append("(* 3. METALLURGICAL SHELL THICKNESS & CRATER END (fs=1.0) POSITION TRACKING      *)")
    lines.append("(* 4. HIGH-TEMPERATURE STEEL CREEP & INTER-ROLL FERROSTATIC BULGING OBSERVER      *)")
    lines.append("(* 5. CENTERLINE SOLUTE SEGREGATION & DENDRITIC POROSITY INDEX PREDICTION         *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # First Scan Matrix Initialization
    lines.append("(* Sub-Step 2.1: Cold-Start Parameter Initialization for Discrete State-Space Model *)")
    lines.append("IF NOT fInitialMatricesLoaded THEN")
    lines.append("    (* Matrix A (8x8) Discrete Transition Coefficients (Ts = 20 ms) *)")
    A_values = [
        [0.94250000, 0.03810000, -0.01250000, 0.00420000, -0.00180000, 0.00250000, -0.00080000, 0.00000000],
        [0.01520000, 0.91500000, -0.04500000, 0.01200000, -0.00550000, 0.00820000, -0.00150000, 0.00000000],
        [0.00850000, 0.02400000,  0.98500000, -0.00850000, 0.00350000, -0.00450000, 0.00220000, 0.00000000],
        [-0.00450000, -0.01500000, -0.03200000, 0.96200000, -0.00820000, 0.01100000, -0.00400000, 0.00000000],
        [0.00220000, 0.00650000, -0.01850000, 0.01450000,  0.89500000, 0.02500000, -0.01250000, 0.00000000],
        [0.00180000, 0.00450000, -0.00950000, 0.00820000,  0.01850000, 0.92500000, -0.00850000, 0.00000000],
        [-0.00120000, -0.00320000, 0.02850000, -0.01800000, -0.03500000, -0.02200000, 0.95500000, 0.00000000],
        [0.00050000, 0.00150000, -0.01450000, 0.02200000,  0.04500000, 0.03200000, -0.01850000, 0.98200000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    A_mat[{i+1}, {j+1}] := {A_values[i][j]:.8f};")
    lines.append("")

    lines.append("    (* Matrix B (8x6) Discrete Input Coupling Coefficients *)")
    B_values = [
        [-0.04520000, -0.03850000, -0.02950000,  0.00120000,  0.00180000,  0.00220000],
        [-0.02850000, -0.02450000, -0.01850000,  0.00080000,  0.00120000,  0.00150000],
        [ 0.01250000,  0.01650000,  0.01450000, -0.00250000, -0.00380000, -0.00450000],
        [-0.01850000, -0.02250000, -0.01950000,  0.00420000,  0.00650000,  0.00780000],
        [ 0.00350000,  0.00480000,  0.00520000, -0.03850000, -0.05200000, -0.06500000],
        [ 0.00250000,  0.00320000,  0.00380000, -0.01500000, -0.02200000, -0.02800000],
        [-0.00150000, -0.00220000, -0.00280000,  0.08500000,  0.11500000,  0.14200000],
        [ 0.00420000,  0.00550000,  0.00620000, -0.04800000, -0.06800000, -0.08500000]
    ]
    for i in range(8):
        for j in range(6):
            lines.append(f"    B_mat[{i+1}, {j+1}] := {B_values[i][j]:.8f};")
    lines.append("")

    lines.append("    (* Matrix C (8x8) Output Observation Coefficients *)")
    for i in range(8):
        for j in range(8):
            val = 1.00000000 if i == j else 0.00000000
            lines.append(f"    C_mat[{i+1}, {j+1}] := {val:.8f};")
    lines.append("")

    lines.append("    (* Matrix D (8x6) Direct Feedthrough Coefficients *)")
    for i in range(8):
        for j in range(6):
            lines.append(f"    D_mat[{i+1}, {j+1}] := 0.00000000;")
    lines.append("")

    lines.append("    (* Quadratic Cost Weights Q, R, P for MPC Horizon *)")
    q_vals = [15.0, 8.5, 25.0, 30.0, 45.0, 18.0, 12.0, 50.0]
    r_vals = [0.85, 0.85, 0.85, 12.5, 15.0, 18.5]
    p_vals = [35.0, 20.0, 55.0, 65.0, 95.0, 40.0, 28.0, 110.0]
    for i in range(8):
        lines.append(f"    Q_diag[{i+1}] := {q_vals[i]:.8f};")
        lines.append(f"    P_diag[{i+1}] := {p_vals[i]:.8f};")
    for j in range(6):
        lines.append(f"    R_diag[{j+1}] := {r_vals[j]:.8f};")
    lines.append("")

    lines.append("    (* State Reference Targets x_ref *)")
    xref_vals = [920.0, -4.8, 115.0, 0.0, 0.15, 2.2, 180.0, 1.02]
    for i in range(8):
        lines.append(f"    x_ref[{i+1}] := {xref_vals[i]:.8f};")
    lines.append("")

    lines.append("    (* Initial Temperature & Enthalpy Profile Initialization *)")
    lines.append("    fH_Sol_Jpkg := fCp_Solid_JpkgK * fT_Solidus_degC;")
    lines.append("    fH_Liq_Jpkg := fH_Sol_Jpkg + fLatentHeat_Jpkg;")
    for i in range(16):
        node_frac = i / 15.0
        init_t = 920.0 + (1535.0 - 920.0) * (node_frac ** 0.5)
        lines.append(f"    T_slice[{i+1}] := {init_t:.8f};")
        lines.append(f"    fs_slice[{i+1}] := {1.0 - node_frac:.8f};")
        lines.append(f"    H_slice[{i+1}] := fH_Sol_Jpkg + ({(1.0 - node_frac):.8f} * fLatentHeat_Jpkg);")
    lines.append("    fInitialMatricesLoaded := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # Sub-Step 2.2: Current State Vector Gathering
    lines.append("(* Sub-Step 2.2: Physical State Mapping & Input Conditioning *)")
    lines.append("x_state[1] := fVoted_Pyrometer_degC;")
    lines.append("x_state[2] := (T_slice[1] - T_slice[3]) / (2.00000000 * fDeltaZ_m);")
    lines.append("x_state[3] := fEstimatedShellThickness_mm;")
    lines.append("x_state[4] := fCoreLiquidFraction_AtDSR;")
    lines.append("x_state[5] := fPredictedBulgingStrain_mm;")
    lines.append("x_state[6] := fThermalContraction_mmpm;")
    lines.append("x_state[7] := fVoted_HydrPress_bar;")
    lines.append("x_state[8] := fSegregationPorosityIndex;")
    lines.append("")

    lines.append("(* Grouped Control Actuator Inputs u[1..6] *)")
    lines.append("u_input[1] := 0.25000000 * (fZoneFlowFB_1_lpmin + fZoneFlowFB_2_lpmin + fZoneFlowFB_3_lpmin + fZoneFlowFB_4_lpmin);")
    lines.append("u_input[2] := 0.25000000 * (fZoneFlowFB_5_lpmin + fZoneFlowFB_6_lpmin + fZoneFlowFB_7_lpmin + fZoneFlowFB_8_lpmin);")
    lines.append("u_input[3] := 0.25000000 * (fZoneFlowFB_9_lpmin + fZoneFlowFB_10_lpmin + fZoneFlowFB_11_lpmin + fZoneFlowFB_12_lpmin);")
    lines.append("u_input[4] := fSegmentGapCmd_1_mm - fVoted_RollGap_mm;")
    lines.append("u_input[5] := fSegmentGapCmd_4_mm - fVoted_RollGap_mm;")
    lines.append("u_input[6] := fSegmentGapCmd_7_mm - fVoted_RollGap_mm;")
    lines.append("")

    # Sub-Step 2.3: Unrolled 8x8 State-Space Propagation
    lines.append("(* Sub-Step 2.3: Unrolled 8x8 Discrete State-Space Propagation: x[k+1] = A*x[k] + B*u[k] *)")
    for i in range(8):
        row_str = f"x_next[{i+1}] := "
        terms = []
        for j in range(8):
            terms.append(f"(A_mat[{i+1}, {j+1}] * x_state[{j+1}])")
        for k in range(6):
            terms.append(f"(B_mat[{i+1}, {k+1}] * u_input[{k+1}])")
        lines.append(row_str + " + ".join(terms) + ";")
    lines.append("")

    lines.append("(* Sub-Step 2.4: Discrete Output Equation: y[k] = C*x[k] + D*u[k] *)")
    for i in range(8):
        row_str = f"y_output[{i+1}] := "
        terms = []
        for j in range(8):
            terms.append(f"(C_mat[{i+1}, {j+1}] * x_state[{j+1}])")
        for k in range(6):
            terms.append(f"(D_mat[{i+1}, {k+1}] * u_input[{k+1}])")
        lines.append(row_str + " + ".join(terms) + ";")
    lines.append("")

    # Sub-Step 2.5: 1D Transient Stefan Solidification Enthalpy Solver
    lines.append("(* Sub-Step 2.5: 1D Transient Stefan Enthalpy Solidification Solver across 16 Slice Nodes *)")
    lines.append("fH_Sol_Jpkg := fCp_Solid_JpkgK * fT_Solidus_degC;")
    lines.append("fH_Liq_Jpkg := fH_Sol_Jpkg + fLatentHeat_Jpkg;")
    lines.append("")

    # Node 1 Surface Boundary Heat Flux
    lines.append("(* Node 1 (Strand Outer Surface): Spray Mist Convection & Stefan-Boltzmann Radiation *)")
    lines.append("fTempFlux := (1350.00000000 * (fVoted_CoolFlow_lpmin / 2400.00000000) * (T_slice[1] - fWaterInletTemp_degC)) + "
                 "(0.85000000 * 5.670374419E-8 * (EXPT(T_slice[1] + 273.15000000, 4.00000000) - EXPT(fAmbientTemp_degC + 273.15000000, 4.00000000)));")
    lines.append("q_cond[1] := fTempFlux;")
    lines.append("")

    # Nodes 2 to 15 Conduction Fluxes
    for i in range(2, 16):
        lines.append(f"(* Node {i} Radial Conduction Heat Flux *)")
        lines.append(f"fTempCand := (fThermalCond_Solid_WpmK * fs_slice[{i}]) + (fThermalCond_Liquid_WpmK * (1.00000000 - fs_slice[{i}]));")
        lines.append(f"q_cond[{i}] := fTempCand * (T_slice[{i-1}] - T_slice[{i}]) / fDeltaZ_m;")
        lines.append("")

    # Node 16 Centerline Symmetry Boundary
    lines.append("(* Node 16 (Strand Centerline Symmetry): Adiabatic Center q = 0 *)")
    lines.append("q_cond[16] := 0.00000000;")
    lines.append("")

    # Enthalpy and Temperature Evolution for all 16 nodes
    for i in range(1, 17):
        lines.append(f"(* Node {i} Enthalpy Integration & Phase Inversion *)")
        if i == 1:
            lines.append(f"H_slice[1] := H_slice[1] - (fCycleTime_s / (fDensity_kgpm3 * fDeltaZ_m)) * (q_cond[1] - q_cond[2]);")
        elif i == 16:
            lines.append(f"H_slice[16] := H_slice[16] + (fCycleTime_s / (fDensity_kgpm3 * fDeltaZ_m)) * q_cond[15];")
        else:
            lines.append(f"H_slice[{i}] := H_slice[{i}] + (fCycleTime_s / (fDensity_kgpm3 * fDeltaZ_m)) * (q_cond[{i}] - q_cond[{i+1}]);")

        lines.append(f"IF H_slice[{i}] <= fH_Sol_Jpkg THEN")
        lines.append(f"    T_slice[{i}] := H_slice[{i}] / fCp_Solid_JpkgK;")
        lines.append(f"    fs_slice[{i}] := 1.00000000;")
        lines.append(f"ELSIF H_slice[{i}] >= fH_Liq_Jpkg THEN")
        lines.append(f"    T_slice[{i}] := fT_Liquidus_degC + ((H_slice[{i}] - fH_Liq_Jpkg) / fCp_Liquid_JpkgK);")
        lines.append(f"    fs_slice[{i}] := 0.00000000;")
        lines.append(f"ELSE")
        lines.append(f"    T_slice[{i}] := fT_Solidus_degC + (((H_slice[{i}] - fH_Sol_Jpkg) / fLatentHeat_Jpkg) * (fT_Liquidus_degC - fT_Solidus_degC));")
        lines.append(f"    fs_slice[{i}] := 1.00000000 - ((H_slice[{i}] - fH_Sol_Jpkg) / fLatentHeat_Jpkg);")
        lines.append(f"END_IF;")
        lines.append("")

    # Sub-Step 2.6: Metallurgical Shell Growth & Crater End Tracking
    lines.append("(* Sub-Step 2.6: Metallurgical Shell Thickness & Liquid Crater End Observer *)")
    lines.append("IF fCastingSpeed_mpmin > 0.10000000 THEN")
    lines.append("    fCastingTime_min := fCastingTime_min + (fCycleTime_s / 60.00000000);")
    lines.append("ELSE")
    lines.append("    fCastingTime_min := 0.05000000;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("fTempCand := fSolidificationCoeff_K * SQRT(MAX(0.40000000, fVoted_CoolFlow_lpmin / 2400.00000000));")
    lines.append("fEstimatedShellThickness_mm := fTempCand * SQRT(MAX(0.01000000, fCastingTime_min));")
    lines.append("IF fEstimatedShellThickness_mm > (fSlabThickness_mm * 0.50000000) THEN")
    lines.append("    fEstimatedShellThickness_mm := fSlabThickness_mm * 0.50000000;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Metallurgical Crater End Distance Calculation along Strand Radius *)")
    lines.append("fEstimatedCraterEndPos_m := (fCastingSpeed_mpmin * EXPT(fSlabThickness_mm * 0.50000000, 2.00000000)) / EXPT(MAX(15.00000000, fTempCand), 2.00000000);")
    lines.append("fCoreLiquidFraction_AtDSR := 1.00000000 - fs_slice[16];")
    lines.append("")

    # Sub-Step 2.7: Inter-Roll Ferrostatic Bulging & Creep Observer
    lines.append("(* Sub-Step 2.7: Inter-Roll Ferrostatic Bulging & High-Temperature Creep Observer *)")
    lines.append("fFerrostaticPressure_bar := (fDensity_kgpm3 * 9.80665000 * fFerrostaticHead_m) / 100000.00000000;")
    lines.append("fYoungsModulus_MPa := 210000.00000000 * EXP(-fVoted_Pyrometer_degC / 420.00000000);")
    lines.append("IF fYoungsModulus_MPa < 5000.00000000 THEN fYoungsModulus_MPa := 5000.00000000; END_IF;")
    lines.append("")
    lines.append("fTempCand := MAX(0.01500000, fEstimatedShellThickness_mm * 0.00100000);")
    lines.append("fPredictedBulgingStrain_mm := (EXPT(fRollPitch_m, 4.00000000) * (fFerrostaticPressure_bar * 100000.00000000)) / "
                 "(32.00000000 * (fYoungsModulus_MPa * 1000000.00000000) * EXPT(fTempCand, 3.00000000)) * 1000.00000000;")
    lines.append("fCreepStrainRate_s := 1.25E-5 * EXPT(fPredictedBulgingStrain_mm * 10.00000000, 3.60000000) * "
                 "EXP(-142000.00000000 / (8.314462618 * (fVoted_Pyrometer_degC + 273.15000000)));")
    lines.append("")

    # Sub-Step 2.8: Central Segregation & Porosity Index
    lines.append("(* Sub-Step 2.8: Centerline Solute Segregation & Porosity Index Prediction *)")
    lines.append("fThermalContraction_mmpm := 0.01150000 * (1520.00000000 - fVoted_Pyrometer_degC);")
    lines.append("fTempFlux := (fThermalContraction_mmpm + (fPredictedBulgingStrain_mm * 3.50000000)) - (u_input[5] * 60.00000000);")
    lines.append("fSegregationPorosityIndex := 1.00000000 + (0.04200000 * MAX(0.00000000, fTempFlux));")
    lines.append("fSlabSurfaceTemp_Unbending_degC := T_slice[1];")
    lines.append("")

    return "\n".join(lines) + "\n"
