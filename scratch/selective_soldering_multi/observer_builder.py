# scratch/selective_soldering_multi/observer_builder.py
# -*- coding: utf-8 -*-
"""
Phase 3: First-Principles Cyber-Physical Observer & Discrete State-Space Propagation.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER                              *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time first-principles cyber-physical observer executing at deterministic 2.500 [ms] PLC cycle period.            *)")
    a("(* Process State Vector x (8 dimensions):                                                                              *)")
    a("(*   x[1] = rStateX_1: Pot 1 Solder Wave Dynamic Crest Height deviation [mm]                                           *)")
    a("(*   x[2] = rStateX_2: Pot 2 Solder Wave Dynamic Crest Height deviation [mm]                                           *)")
    a("(*   x[3] = rStateX_3: Solder Pot 1 SAC305 Molten Bulk Bath Temperature [deg C]                                        *)")
    a("(*   x[4] = rStateX_4: Solder Pot 2 SN100C Molten Bulk Bath Temperature [deg C]                                        *)")
    a("(*   x[5] = rStateX_5: Plated Through-Hole Joint Interfacial Temperature [deg C]                                       *)")
    a("(*   x[6] = rStateX_6: Capillary Meniscus Barrel Fill Height [mm]                                                         *)")
    a("(*   x[7] = rStateX_7: Nitrogen Shroud Local Residual Oxygen Concentration [ppm]                                        *)")
    a("(*   x[8] = rStateX_8: Micro-Fluxing Drop-Jet Droplet Velocity [m/s]                                                   *)")
    a("(*                                                                                                                      *)")
    a("(* Control Vector u (4 dimensions):                                                                                     *)")
    a("(*   u[1] = rControlU_1: Pot 1 Electromagnetic Wave Pump Frequency/Speed [rpm]                                         *)")
    a("(*   u[2] = rControlU_2: Pot 2 Electromagnetic Wave Pump Frequency/Speed [rpm]                                         *)")
    a("(*   u[3] = rControlU_3: Pot 1 & Pot 2 Immersion Heater Power Duty Cycle [%]                                            *)")
    a("(*   u[4] = rControlU_4: Nitrogen Inerting Shroud Mass Flow Delivery Rate [l/min]                                      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. State Matrix Definitions
    a("(* Step 1: Discrete State-Space Model Matrix Definitions (Discrete Ts = 0.0025 s) *)")
    a("(* System Matrix A (8x8): Cyber-Physical Dynamic Coupling & Decay Modes *)")
    
    A = [
        [0.98250, 0.00000, 0.00015, 0.00000, 0.00000, 0.00720, -0.00004, 0.00000],
        [0.00000, 0.98400, 0.00000, 0.00012, 0.00000, 0.00680, -0.00004, 0.00000],
        [0.00000, 0.00000, 0.99720, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.99680, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00350, 0.00320, 0.01180, 0.00950, 0.97650, 0.00000, 0.00000, 0.00000],
        [0.04800, 0.04500, 0.00160, 0.00150, 0.01350, 0.95800, -0.00110, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.96200, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.88500]
    ]

    for r in range(8):
        for c in range(8):
            a(f"rMatrixA_{r+1}_{c+1} := {A[r][c]:.5f};")
    a("")

    a("(* Input Coupling Matrix B (8x4): Actuator Gain Influence *)")
    B = [
        [0.00310, 0.00000, 0.00000, 0.00012],
        [0.00000, 0.00280, 0.00000, 0.00010],
        [0.00000, 0.00000, 0.04250, 0.00000],
        [0.00000, 0.00000, 0.03950, 0.00000],
        [0.00000, 0.00000, 0.03450, 0.00000],
        [0.00120, 0.00110, 0.00080, 0.00045],
        [0.00000, 0.00000, 0.00000, -0.05200],
        [0.00000, 0.00000, 0.00000, 0.00000]
    ]

    for r in range(8):
        for c in range(4):
            a(f"rMatrixB_{r+1}_{c+1} := {B[r][c]:.5f};")
    a("")

    a("(* Output Matrix C (8x8): Direct State Observation Mapping *)")
    for r in range(8):
        for c in range(8):
            val = 1.00000 if r == c else 0.00000
            a(f"rMatrixC_{r+1}_{c+1} := {val:.5f};")
    a("")

    a("(* Direct Feedthrough Matrix D (8x4): Zero Direct Feedthrough *)")
    for r in range(8):
        for c in range(4):
            a(f"rMatrixD_{r+1}_{c+1} := 0.00000;")
    a("")

    a("(* Luenberger Observer Gain Matrix L (8x8): Innovation Error Feedback *)")
    L_diag = [0.2850, 0.2800, 0.1450, 0.1400, 0.2200, 0.1850, 0.1650, 0.3100]
    for r in range(8):
        for c in range(8):
            val = L_diag[r] if r == c else 0.00000
            a(f"rMatrixL_{r+1}_{c+1} := {val:.5f};")
    a("")

    # Step 2: Output Estimation
    a("(* Step 2: Compute Estimated Measurement Output y_hat = C * x + D * u *)")
    for s in range(1, 9):
        a(f"rOutputY_Est_{s} := (rMatrixC_{s}_1 * rStateX_1)")
        for c in range(2, 9):
            a(f"    + (rMatrixC_{s}_{c} * rStateX_{c})")
        for m in range(1, 5):
            a(f"    + (rMatrixD_{s}_{m} * rControlU_{m})")
        a(f";")
    a("")

    # Step 3: Measured Vector Assignment
    a("(* Step 3: Measured Process Innovation Vector from 2oo3 Arbitrated Sensors *)")
    a("rMeasResidual_y_1 := rVoted_Wave1_Height_mm - rOutputY_Est_1;")
    a("rMeasResidual_y_2 := rVoted_Wave2_Height_mm - rOutputY_Est_2;")
    a("rMeasResidual_y_3 := rVoted_Pot1_Temperature_degC - rOutputY_Est_3;")
    a("rMeasResidual_y_4 := rVoted_Pot2_Temperature_degC - rOutputY_Est_4;")
    a("rMeasResidual_y_5 := rVoted_Preheat_Temp_degC - rOutputY_Est_5;")
    a("(* Capillary Meniscus Barrel Fill Height Approximation *)")
    a("rMeasResidual_y_6 := (rStateX_6 * 0.92 + rVoted_Wave1_Height_mm * 0.08) - rOutputY_Est_6;")
    a("rMeasResidual_y_7 := rVoted_N2_Oxygen_ppm - rOutputY_Est_7;")
    a("rMeasResidual_y_8 := (rSet_FluxDropletFrequency_Hz * 0.034) - rOutputY_Est_8;")
    a("")

    # Step 4: Young-Laplace Wetting Physics
    a("(* Step 4: First-Principles Young-Laplace Capillary Wetting Dynamics *)")
    a("(* Equilibrium Capillary Rise: h_eq = (2 * gamma * cos(theta)) / (rho * g * r) *)")
    a("IF (rVoted_N2_Oxygen_ppm < 20.0) THEN")
    a("    (* High-purity nitrogen reduces surface tension and oxidation skin *)")
    a("    rPhysicalSurfaceTension_Gamma_Npm := 0.465; (* Wetting surface tension [N/m] *)")
    a("    rDynamicContactAngle_Theta_deg := 26.5; (* Improved contact angle under N2 [deg] *)")
    a("ELSE")
    a("    (* Oxygen presence forms stannous oxide skin, degrading wetting *)")
    a("    rPhysicalSurfaceTension_Gamma_Npm := 0.540;")
    a("    rDynamicContactAngle_Theta_deg := 48.0;")
    a("END_IF;")
    a("rTheoreticalCapillaryHeight_mm := (2.0 * rPhysicalSurfaceTension_Gamma_Npm * COS(rDynamicContactAngle_Theta_deg * 3.14159265 / 180.0))")
    a("    / (rMoltenSolderDensity_Rho_kgm3 * rGravity_g_ms2 * rCapillaryBarrelRadius_r_m) * 1000.0;")
    a("")

    # Step 5: Full Discrete State Update
    a("(* Step 5: Discrete State Propagation x[k+1] = A * x[k] + B * u[k] + L * e[k] *)")
    for s in range(1, 9):
        a(f"rStateX_Next_{s} := (rMatrixA_{s}_1 * rStateX_1)")
        for c in range(2, 9):
            a(f"    + (rMatrixA_{s}_{c} * rStateX_{c})")
        for m in range(1, 5):
            a(f"    + (rMatrixB_{s}_{m} * rControlU_{m})")
        for k in range(1, 9):
            a(f"    + (rMatrixL_{s}_{k} * rMeasResidual_y_{k})")
        a(f";")
    a("")

    # Clamping and State Assignment
    a("(* State Estimate Physical Bounds Clamping *)")
    clamps = [
        ("rStateX_1", "0.0", "12.0", "Pot 1 wave height [mm]"),
        ("rStateX_2", "0.0", "12.0", "Pot 2 wave height [mm]"),
        ("rStateX_3", "180.0", "340.0", "Pot 1 SAC305 bath temp [deg C]"),
        ("rStateX_4", "180.0", "330.0", "Pot 2 SN100C bath temp [deg C]"),
        ("rStateX_5", "20.0", "260.0", "Plated through-hole joint temp [deg C]"),
        ("rStateX_6", "0.0", "6.0", "Capillary barrel fill height [mm]"),
        ("rStateX_7", "0.0", "200.0", "Nitrogen shroud residual O2 [ppm]"),
        ("rStateX_8", "0.0", "25.0", "Drop-jet droplet velocity [m/s]")
    ]

    for idx, (var, low, high, desc) in enumerate(clamps):
        s = idx + 1
        a(f"(* {desc} *)")
        a(f"IF (rStateX_Next_{s} < {low}) THEN")
        a(f"    {var} := {low};")
        a(f"ELSIF (rStateX_Next_{s} > {high}) THEN")
        a(f"    {var} := {high};")
        a(f"ELSE")
        a(f"    {var} := rStateX_Next_{s};")
        a(f"END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_observer()
    print(f"Generated Phase 2 Observer: {len(content):,} characters, {len(content.splitlines()):,} lines")
