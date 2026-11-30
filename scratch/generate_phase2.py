# scratch/generate_phase2.py
# First-Principles Cyber-Physical Observer & State-Space Estimation
import sys
import os

def get_phase2_observer():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & SHEET METAL PLASTICITY MECHANICS    *)")
    lines.append("(* Observer Architecture: 8 States, 4 Inputs, 4 Observed Outputs with Luenberger Innovation Gains        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    lines.append("(* --- First-Principles Elastic-Plastic Sheet Metal Mechanics --- *)")
    lines.append("rEffectiveThickness_t := rSheetThickness_Nominal + (rSheetCoatingWeight_gsm / 7140.0) * 1.0E-3;")
    lines.append("IF rEffectiveThickness_t < 0.400 THEN")
    lines.append("    rEffectiveThickness_t := 0.850; (* Default gauge safety baseline *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Tangent strain hardening modulus from Hollomon law: sigma = K * eps^n *)")
    lines.append("rHardeningModulus_H := rSheetYieldStrength_Mpa * rSheetHardeningExponent_n;")
    lines.append("")
    lines.append("(* Plastic hinge bending moment per unit bend width [N*mm/mm] *)")
    lines.append("rPlasticMoment_Mp := (rSheetYieldStrength_Mpa * (rEffectiveThickness_t * rEffectiveThickness_t) / 4.0) *")
    lines.append("                     (1.0 + (rSheetHardeningExponent_n / (1.0 + rSheetHardeningExponent_n)) *")
    lines.append("                      EXPT((rEffectiveThickness_t / (2.0 * rRollerRadius_mm)), rSheetHardeningExponent_n));")
    lines.append("")
    lines.append("(* Flange curvature at roll contact zone [1/mm] *)")
    lines.append("rEffectiveCurvature_K := 1.0 / (rRollerRadius_mm + rEffectiveThickness_t / 2.0);")
    lines.append("")
    lines.append("(* Non-linear elastic springback factor Ks = theta_unloaded / theta_loaded *)")
    lines.append("rSpringbackFactor_Ks := 1.0 - (3.0 * ((rSheetYieldStrength_Mpa * rRollerRadius_mm) / (rSheetElasticModulus_GPa * 1000.0 * rEffectiveThickness_t))) +")
    lines.append("                        (4.0 * EXPT(((rSheetYieldStrength_Mpa * rRollerRadius_mm) / (rSheetElasticModulus_GPa * 1000.0 * rEffectiveThickness_t)), 3.0));")
    lines.append("IF rSpringbackFactor_Ks < 0.800 THEN")
    lines.append("    rSpringbackFactor_Ks := 0.800;")
    lines.append("ELSIF rSpringbackFactor_Ks > 0.995 THEN")
    lines.append("    rSpringbackFactor_Ks := 0.995;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Flange edge roll-in pull-in kinematic displacement [mm] *)")
    lines.append("rRollInKinematic_Delta := 0.385 * (1.0 - COS(rVisionFlangeAngle_deg * 0.01745329)) * rEffectiveThickness_t +")
    lines.append("                          0.045 * SQRT(MAX(0.0, rVoted_RollerForce_kN) / 6.5);")
    lines.append("")
    lines.append("(* Hertzian cylindrical contact semi-width and peak compressive stress *)")
    lines.append("rHertzianContactWidth_b := SQRT((4.0 * (rVoted_RollerForce_kN * 1000.0) * rRollerRadius_mm) /")
    lines.append("                                (3.14159265 * 15.0 * (rSheetElasticModulus_GPa * 1000.0 / (1.0 - 0.09))));")
    lines.append("rEstimated_ContactStress_Mpa := SQRT((rVoted_RollerForce_kN * 1000.0 * rSheetElasticModulus_GPa * 1000.0) /")
    lines.append("                                     (3.14159265 * rRollerRadius_mm * 15.0));")
    lines.append("")
    lines.append("(* Robot articulated wrist compliant deflection model: z = F/k + c/k * dF/dt *)")
    lines.append("rForce_Derivative := (rVoted_RollerForce_kN - rPrev_Voted_Force) / rScanCycleSeconds;")
    lines.append("rPrev_Voted_Force := rVoted_RollerForce_kN;")
    lines.append("rEstimated_WristDeflection_mm := (rVoted_RollerForce_kN * 1000.0 / rRobotWristStiffness_k) +")
    lines.append("                                 (rRobotWristDamping_c / rRobotWristStiffness_k) * (rForce_Derivative * 1000.0);")
    lines.append("")
    lines.append("(* One-shot Initialization of Discrete State-Space Matrices *)")
    lines.append("IF NOT bStateSpaceInitialized THEN")
    
    # 8x8 matrix A
    a_matrix = [
        [0.8845, 0.0120, -0.0050, 0.0010, -0.0250, 0.0005, 0.0000, 0.0150],
        [-0.0035, 0.9250, -0.0180, 0.0450, 0.0020, -0.0010, 0.0000, 0.0000],
        [0.0012, 0.0085, 0.9420, -0.0060, 0.0005, 0.0000, -0.0120, 0.0000],
        [-0.0008, 0.0350, -0.0025, 0.8950, 0.0010, 0.0000, 0.0000, 0.0000],
        [0.0045, -0.0010, 0.0000, 0.0000, 0.8650, -0.0150, 0.0000, 0.0000],
        [0.0120, -0.0050, 0.0000, 0.0000, 0.0250, 0.7850, 0.0000, 0.0000],
        [-0.0015, -0.0120, 0.0350, 0.0050, 0.0000, 0.0000, 0.9150, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9550]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    aA[{i+1}, {j+1}] := {a_matrix[i][j]:.4f};")

    # 8x4 matrix B
    b_matrix = [
        [0.1155, 0.0025, -0.0150, 0.0000],
        [-0.0045, -0.0250, 0.0120, 0.0010],
        [0.0018, 0.0080, -0.0050, 0.0000],
        [-0.0010, -0.0040, 0.0020, 0.0000],
        [0.0035, 0.0000, 0.0850, 0.0000],
        [0.0080, 0.0150, 0.0120, 0.0000],
        [-0.0020, -0.0100, 0.0050, 0.0045],
        [0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for i in range(8):
        for m in range(4):
            lines.append(f"    aB[{i+1}, {m+1}] := {b_matrix[i][m]:.4f};")

    # 4x8 matrix C
    c_matrix = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000]
    ]
    for p in range(4):
        for j in range(8):
            lines.append(f"    aC[{p+1}, {j+1}] := {c_matrix[p][j]:.4f};")

    # 4x4 matrix D
    d_matrix = [
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for p in range(4):
        for m in range(4):
            lines.append(f"    aD[{p+1}, {m+1}] := {d_matrix[p][m]:.4f};")

    # 8x4 observer gain matrix L
    l_matrix = [
        [0.1850, -0.0020, 0.0005, 0.0120],
        [-0.0015, 0.2250, -0.0080, -0.0040],
        [0.0008, 0.0120, 0.1950, 0.0000],
        [-0.0005, 0.0450, 0.0050, 0.0000],
        [0.0025, 0.0010, 0.0000, -0.0150],
        [0.0085, -0.0050, 0.0000, 0.2850],
        [-0.0012, -0.0150, 0.2450, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for i in range(8):
        for p in range(4):
            lines.append(f"    aL_Observer[{i+1}, {p+1}] := {l_matrix[i][p]:.4f};")

    lines.append("    bStateSpaceInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Assemble Plant Vector Measurements & Current Control Commands *)")
    lines.append("ayMeas[1] := rVoted_RollerForce_kN * 1000.0; (* Transducer force [N] *)")
    lines.append("ayMeas[2] := rVisionFlangeAngle_deg;         (* 3D vision measured flange angle [deg] *)")
    lines.append("ayMeas[3] := rVoted_LaserGap_mm;             (* Voted laser seam clearance gap [mm] *)")
    lines.append("ayMeas[4] := rRollerSpindleVibration_RMS;     (* Spindle accelerometer RMS [mm/s] *)")
    lines.append("")
    lines.append("au[1] := rRollerNormalForce_Cmd * 1000.0;     (* Piezo normal force actuator [N] *)")
    lines.append("au[2] := rRobotFeedrateOverride_Pct;         (* Adaptive path feedrate override [%] *)")
    lines.append("au[3] := rLaserSeamTracker_Z_Offset;         (* Robot tool path standoff offset [mm] *)")
    lines.append("au[4] := rLaserPower_kW_Cmd;                 (* Laser optical heat input [kW] *)")
    lines.append("")
    lines.append("(* Output Estimation: y_est = C * x + D * u (Unrolled Term by Term) *)")
    for p in range(4):
        c_terms = " + ".join([f"aC[{p+1}, {j+1}] * axState[{j+1}]" for j in range(8)])
        d_terms = " + ".join([f"aD[{p+1}, {m+1}] * au[{m+1}]" for m in range(4)])
        lines.append(f"ayEst[{p+1}] := {c_terms} + {d_terms};")
    lines.append("")
    lines.append("(* Compute Measurement Innovations (y_meas - y_est) *)")
    for p in range(4):
        lines.append(f"ayInnov[{p+1}] := ayMeas[{p+1}] - ayEst[{p+1}];")
    lines.append("")
    lines.append("(* State Propagation: x[k+1] = A * x[k] + B * u[k] + L * y_innov (Unrolled Term by Term) *)")
    for i in range(8):
        a_terms = " + ".join([f"aA[{i+1}, {j+1}] * axState[{j+1}]" for j in range(8)])
        b_terms = " + ".join([f"aB[{i+1}, {m+1}] * au[{m+1}]" for m in range(4)])
        l_terms = " + ".join([f"aL_Observer[{i+1}, {p+1}] * ayInnov[{p+1}]" for p in range(4)])
        lines.append(f"axState_Next[{i+1}] := {a_terms} +")
        lines.append(f"                      {b_terms} +")
        lines.append(f"                      {l_terms};")
    lines.append("")
    lines.append("(* State Update with Physical Saturation & Boundary Clamping *)")
    for i in range(8):
        lines.append(f"axState[{i+1}] := axState_Next[{i+1}];")
    lines.append("")
    lines.append("IF axState[1] < 0.0 THEN axState[1] := 0.0; END_IF; (* Normal force >= 0 N *)")
    lines.append("IF axState[2] < 0.0 THEN axState[2] := 0.0; ELSIF axState[2] > 95.0 THEN axState[2] := 95.0; END_IF; (* Flange angle 0-95 deg *)")
    lines.append("IF axState[3] < 0.0 THEN axState[3] := 0.0; ELSIF axState[3] > 3.00 THEN axState[3] := 3.00; END_IF; (* Roll-in 0-3 mm *)")
    lines.append("IF axState[7] < 0.0 THEN axState[7] := 0.0; ELSIF axState[7] > 5.00 THEN axState[7] := 5.00; END_IF; (* Seam gap 0-5 mm *)")
    lines.append("")
    lines.append("(* Assign Estimated Physical State Variables to Outputs *)")
    lines.append("rEstimated_FlangeAngle_deg := axState[2];")
    lines.append("rEstimated_RollIn_mm := axState[3];")
    lines.append("rEstimated_Springback_deg := axState[4];")
    lines.append("rEstimated_HingeMoment_Nm := rPlasticMoment_Mp / 1000.0;")
    lines.append("")
    return "\n".join(lines)

print("Phase 2 generator ready.")
