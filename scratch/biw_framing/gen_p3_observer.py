# scratch/biw_framing/gen_p3_observer.py
"""
Generates Phase 3: First-Principles Cyber-Physical State-Space Estimation,
3D Rigid-Body Spatial Kinematic Transformation (Rodrigues formula & Homogeneous coordinates),
Hertzian Contact Friction for 4 Master Locating Pins, and 4-Bank Compliant Sheet Distortion Model.
"""

def generate_p3():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 3D SPATIAL KINEMATICS              *)")
    lines.append("(* Mathematical Formulation:                                                                            *)")
    lines.append("(* Plant State Dynamics: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]                       *)")
    lines.append("(* States x in R^8:                                                                                     *)")
    lines.append("(*   x[1] = Delta_x_gate   : Gate lateral docking alignment error [mm]                                  *)")
    lines.append("(*   x[2] = Delta_y_gate   : Gate vertical docking alignment error [mm]                                 *)")
    lines.append("(*   x[3] = Defl_x_body    : Body side elastic compliant deflection X [mm]                              *)")
    lines.append("(*   x[4] = Defl_y_body    : Body side elastic compliant deflection Y [mm]                              *)")
    lines.append("(*   x[5] = F_pin          : Master locating pin insertion reaction force [kN]                          *)")
    lines.append("(*   x[6] = P_clamp        : Clamping bank pneumatic header pressure [bar]                              *)")
    lines.append("(*   x[7] = M_torsion      : Unibody assembly spatial geometric torsion moment [N*m]                    *)")
    lines.append("(*   x[8] = a_vib          : Framing tooling gate structural vibration amplitude [mm/s^2]               *)")
    lines.append("(* Rigid-Body 3D Kinematics: Rodrigues spatial rotation R = I + (sin theta) K + (1 - cos theta) K^2     *)")
    lines.append("(* Hertzian Contact Mechanics: p_0 = [ (6 * F_pin * E*^2) / (pi^3 * R_pin^2) ]^(1/3)                   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # 1. Cold Initialization
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. COLD INITIALIZATION OF MATRICES (A, B, C, D, K_stiffness)                                         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bInitExecuted THEN")
    lines.append("    (* State propagation matrix A (8x8) *)")
    matA_vals = [
        [0.9150, 0.0120, -0.0450, 0.0000, 0.0180, 0.0000, 0.0050, 0.0100],
        [0.0080, 0.9220, 0.0000, -0.0380, 0.0120, 0.0000, 0.0040, 0.0080],
        [-0.0250, 0.0000, 0.8850, 0.0150, -0.0650, 0.0420, 0.0180, 0.0000],
        [0.0000, -0.0220, 0.0120, 0.8900, -0.0520, 0.0380, 0.0150, 0.0000],
        [0.0350, 0.0280, -0.0820, -0.0650, 0.8400, 0.0000, 0.0450, 0.0220],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.8950, 0.0000, 0.0000],
        [0.0150, 0.0120, 0.0550, 0.0480, 0.0380, -0.0250, 0.9300, 0.0180],
        [0.0420, 0.0350, 0.0180, 0.0150, 0.0280, 0.0000, 0.0200, 0.7800]
    ]
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    matA[{r}, {c}] := {matA_vals[r-1][c-1]:.4f};")

    lines.append("")
    lines.append("    (* Input distribution matrix B (8x8) *)")
    matB_vals = [
        [0.0450, 0.0020, -0.0120, 0.0000, -0.0150, 0.0000, -0.0080, 0.0020],
        [0.0010, 0.0480, -0.0080, 0.0000, -0.0120, 0.0000, -0.0060, 0.0010],
        [-0.0150, 0.0000, 0.0650, 0.0220, 0.0350, -0.0420, 0.0000, 0.0180],
        [0.0000, -0.0120, 0.0580, 0.0180, 0.0280, -0.0380, 0.0000, 0.0150],
        [0.0180, 0.0140, 0.1250, 0.0000, -0.0450, 0.0000, 0.0000, 0.0080],
        [0.0000, 0.0000, 0.0000, 0.0850, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0080, 0.0060, 0.0420, -0.0150, 0.0180, 0.0550, -0.0120, 0.0250],
        [0.0320, 0.0280, 0.0150, 0.0000, -0.0220, 0.0000, -0.0950, 0.0120]
    ]
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    matB[{r}, {c}] := {matB_vals[r-1][c-1]:.4f};")

    lines.append("")
    lines.append("    (* Measurement output matrix C (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = 1.0 if r == c else (0.025 if abs(r - c) == 1 else 0.0)
            lines.append(f"    matC[{r}, {c}] := {val:.4f};")

    lines.append("")
    lines.append("    (* Direct feedthrough matrix D (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    matD[{r}, {c}] := 0.0000;")

    lines.append("")
    lines.append("    (* Compliant sheet metal stiffness matrix K_stiffness [N/mm] *)")
    matK_vals = [
        [450.0, -120.0, -85.0, -45.0],
        [-120.0, 520.0, -110.0, -65.0],
        [-85.0, -110.0, 480.0, -95.0],
        [-45.0, -65.0, -95.0, 410.0]
    ]
    for r in range(1, 5):
        for c in range(1, 5):
            lines.append(f"    matStiffness_K[{r}, {c}] := {matK_vals[r-1][c-1]:.1f};")

    lines.append("")
    lines.append("    bInitExecuted := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Map plant signals
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. MAP MEASURED PLANT SIGNALS TO CURRENT STATE VECTOR x[k]                                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("x_state[1] := rTMR_Gate1_X_Voted - 1250.0;                       (* Gate lateral docking position error [mm] *)")
    lines.append("x_state[2] := rTMR_Gate1_Y_Voted - 850.0;                        (* Gate vertical docking position error [mm] *)")
    lines.append("x_state[3] := 0.5 * (rLaserDatum1_MeasX - rLaserDatum2_MeasX);   (* Body side X-axis elastic deflection [mm] *)")
    lines.append("x_state[4] := 0.5 * (rLaserDatum1_MeasY - rLaserDatum2_MeasY);   (* Body side Y-axis elastic deflection [mm] *)")
    lines.append("x_state[5] := rTMR_Pin1_Force_Voted;                              (* Master locating pin insertion reaction force [kN] *)")
    lines.append("x_state[6] := rTMR_ManifoldPress_Voted;                            (* Clamping manifold pneumatic pressure [bar] *)")
    lines.append("x_state[7] := (rLaserDatum3_MeasZ - rLaserDatum4_MeasZ) * 45.0;  (* Unibody assembly geometric torsion moment [N*m] *)")
    lines.append("x_state[8] := rGate1_LH_VibrationAcc;                             (* Framing gate structural vibration amplitude [mm/s^2] *)")
    lines.append("")

    # 3. Map control inputs
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. MAP ACTUATOR FEEDFORWARD & COMMANDS TO CONTROL VECTOR u[k]                                      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("u_control[1] := rGate1_LH_TorqueLimitCmd;                        (* Gate lateral brushless servo torque [N*m] *)")
    lines.append("u_control[2] := rGate2_RH_TorqueLimitCmd;                        (* Gate vertical brushless servo torque [N*m] *)")
    lines.append("u_control[3] := rPin1_UnderbodyFrontLH_MaxForceLimitSetpt;        (* Dynamic locating pin insertion force limit [kN] *)")
    lines.append("u_control[4] := rManifoldPressure_Cmd;                            (* Proportional pressure regulator command [bar] *)")
    lines.append("u_control[5] := 2.50;                                             (* Active fixture hydraulic damping force [kN] *)")
    lines.append("u_control[6] := 4.20;                                             (* Body side tensioning clamp force [kN] *)")
    lines.append("u_control[7] := -0.85 * x_state[8];                               (* Active mass damper vibration suppression [N] *)")
    lines.append("u_control[8] := 0.125 * rRobot_GunReactionForce_01;               (* Robot weld spatter & reaction force feedforward [mm] *)")
    lines.append("")

    # 4. State propagation: x[k+1] = A * x[k] + B * u[k]
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. EXPLICIT UNROLLED STATE PROPAGATION: x[k+1] = A * x[k] + B * u[k]                                 *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        lines.append(f"(* Row {i}: x_state_next[{i}] *)")
        a_terms = [f"(matA[{i}, {j}] * x_state[{j}])" for j in range(1, 9)]
        b_terms = [f"(matB[{i}, {j}] * u_control[{j}])" for j in range(1, 9)]
        lines.append(f"x_state_next[{i}] := {a_terms[0]}")
        for term in a_terms[1:]:
            lines.append(f"    + {term}")
        for term in b_terms:
            lines.append(f"    + {term}")
        lines.append("    ;")
        lines.append("")

    # 5. Output observation: y[k] = C * x[k] + D * u[k]
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. EXPLICIT UNROLLED OUTPUT OBSERVATION: y[k] = C * x[k] + D * u[k]                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        lines.append(f"(* Output {i}: y_obs[{i}] *)")
        c_terms = [f"(matC[{i}, {j}] * x_state[{j}])" for j in range(1, 9)]
        lines.append(f"y_obs[{i}] := {c_terms[0]}")
        for term in c_terms[1:]:
            lines.append(f"    + {term}")
        lines.append("    ;")
        lines.append("")

    # 6. 3D Rigid-Body Spatial Kinematics (Rodrigues Rotation)
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6. 3D RIGID-BODY SPATIAL KINEMATICS & RODRIGUES ROTATION TRANSFORMATION                             *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("rTransX := 0.25 * (rLaserDatum1_MeasX + rLaserDatum2_MeasX + rLaserDatum3_MeasX + rLaserDatum4_MeasX); (* [mm] *)")
    lines.append("rTransY := 0.25 * (rLaserDatum1_MeasY + rLaserDatum2_MeasY + rLaserDatum3_MeasY + rLaserDatum4_MeasY); (* [mm] *)")
    lines.append("rTransZ := 0.25 * (rLaserDatum1_MeasZ + rLaserDatum2_MeasZ + rLaserDatum3_MeasZ + rLaserDatum4_MeasZ); (* [mm] *)")
    lines.append("")
    lines.append("rRodrigues_Kx := (rLaserDatum2_MeasZ - rLaserDatum1_MeasZ) / 1650.0; (* Transverse pitch rotation vector [-] *)")
    lines.append("rRodrigues_Ky := (rLaserDatum3_MeasZ - rLaserDatum1_MeasZ) / 2800.0; (* Longitudinal roll rotation vector [-] *)")
    lines.append("rRodrigues_Kz := (rLaserDatum2_MeasX - rLaserDatum1_MeasX) / 1650.0; (* Vertical yaw rotation vector [-] *)")
    lines.append("")
    lines.append("rRodrigues_Theta := SQRT(rRodrigues_Kx * rRodrigues_Kx + rRodrigues_Ky * rRodrigues_Ky + rRodrigues_Kz * rRodrigues_Kz);")
    lines.append("IF rRodrigues_Theta < 0.00001 THEN")
    lines.append("    rRodrigues_Theta := 0.00001; (* Prevent division by zero *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rRodrigues_Kx := rRodrigues_Kx / rRodrigues_Theta;")
    lines.append("rRodrigues_Ky := rRodrigues_Ky / rRodrigues_Theta;")
    lines.append("rRodrigues_Kz := rRodrigues_Kz / rRodrigues_Theta;")
    lines.append("")
    lines.append("rTempSum := rRodrigues_Theta; (* theta *)")
    lines.append("rTempDiff := rRodrigues_Theta * rRodrigues_Theta; (* theta^2 *)")
    lines.append("rTempProd := rTempSum - (rTempSum * rTempDiff / 6.0) + (rTempSum * rTempDiff * rTempDiff / 120.0); (* sin(theta) *)")
    lines.append("rTempSum := 1.0 - (rTempDiff / 2.0) + (rTempDiff * rTempDiff / 24.0); (* cos(theta) *)")
    lines.append("")
    lines.append("matRot_R[1, 1] := rTempSum + (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Kx;")
    lines.append("matRot_R[1, 2] := (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Ky - rTempProd * rRodrigues_Kz;")
    lines.append("matRot_R[1, 3] := (1.0 - rTempSum) * rRodrigues_Kx * rRodrigues_Kz + rTempProd * rRodrigues_Ky;")
    lines.append("matRot_R[2, 1] := (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Kx + rTempProd * rRodrigues_Kz;")
    lines.append("matRot_R[2, 2] := rTempSum + (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Ky;")
    lines.append("matRot_R[2, 3] := (1.0 - rTempSum) * rRodrigues_Ky * rRodrigues_Kz - rTempProd * rRodrigues_Kx;")
    lines.append("matRot_R[3, 1] := (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Kx - rTempProd * rRodrigues_Ky;")
    lines.append("matRot_R[3, 2] := (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Ky + rTempProd * rRodrigues_Kx;")
    lines.append("matRot_R[3, 3] := rTempSum + (1.0 - rTempSum) * rRodrigues_Kz * rRodrigues_Kz;")
    lines.append("")
    lines.append("matHomog_T[1, 1] := matRot_R[1, 1]; matHomog_T[1, 2] := matRot_R[1, 2]; matHomog_T[1, 3] := matRot_R[1, 3]; matHomog_T[1, 4] := rTransX;")
    lines.append("matHomog_T[2, 1] := matRot_R[2, 1]; matHomog_T[2, 2] := matRot_R[2, 2]; matHomog_T[2, 3] := matRot_R[2, 3]; matHomog_T[2, 4] := rTransY;")
    lines.append("matHomog_T[3, 1] := matRot_R[3, 1]; matHomog_T[3, 2] := matRot_R[3, 2]; matHomog_T[3, 3] := matRot_R[3, 3]; matHomog_T[3, 4] := rTransZ;")
    lines.append("matHomog_T[4, 1] := 0.0;            matHomog_T[4, 2] := 0.0;            matHomog_T[4, 3] := 0.0;            matHomog_T[4, 4] := 1.0;")
    lines.append("")

    # 4-Point Unrolled Laser Radar Coordinate Transformation
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4-POINT UNROLLED OPTICAL DATUM TRANSFORMATION THROUGH HOMOGENEOUS MATRIX T                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    datums = [
        ("Datum1_FrontLH", "rLaserDatum1_MeasX", "rLaserDatum1_MeasY", "rLaserDatum1_MeasZ", "Front LH Bumper Beam"),
        ("Datum2_FrontRH", "rLaserDatum2_MeasX", "rLaserDatum2_MeasY", "rLaserDatum2_MeasZ", "Front RH Bumper Beam"),
        ("Datum3_RearLH", "rLaserDatum3_MeasX", "rLaserDatum3_MeasY", "rLaserDatum3_MeasZ", "Rear LH Quarter Panel"),
        ("Datum4_RearRH", "rLaserDatum4_MeasX", "rLaserDatum4_MeasY", "rLaserDatum4_MeasZ", "Rear RH Quarter Panel")
    ]
    for d_tag, x_in, y_in, z_in, d_desc in datums:
        lines.append(f"(* Transformed {d_desc} Coordinates *)")
        lines.append(f"rTempSum := (matHomog_T[1, 1] * {x_in}) + (matHomog_T[1, 2] * {y_in}) + (matHomog_T[1, 3] * {z_in}) + matHomog_T[1, 4]; (* X' [mm] *)")
        lines.append(f"rTempDiff := (matHomog_T[2, 1] * {x_in}) + (matHomog_T[2, 2] * {y_in}) + (matHomog_T[2, 3] * {z_in}) + matHomog_T[2, 4]; (* Y' [mm] *)")
        lines.append(f"rTempProd := (matHomog_T[3, 1] * {x_in}) + (matHomog_T[3, 2] * {y_in}) + (matHomog_T[3, 3] * {z_in}) + matHomog_T[3, 4]; (* Z' [mm] *)")
        lines.append("")

    lines.append("rBodyCalculated_Flush_Front := (matHomog_T[1, 4] - rRecipeNominalFlush_Front); (* Windshield flush error [mm] *)")
    lines.append("rBodyCalculated_Gap_Rear := (matHomog_T[2, 4] - rRecipeNominalGap_Rear);        (* Rear body gap error [mm] *)")
    lines.append("rBodyCalculated_Torsion_Deg := rRodrigues_Theta * 57.2957795;                 (* Spatial torsion [deg] *)")
    lines.append("")

    # Hertzian contact mechanics for all 4 master locating pins
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 7. HERTZIAN CONTACT MECHANICS & TAPERED LOCATING PIN JAM PREDICTION (PINS 1..4)                      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    pin_checks = [
        ("Pin1_UnderbodyFrontLH", "rPin1_UnderbodyFrontLH_Force_ChA", "Underbody Front LH 4-Way Round Pin"),
        ("Pin2_UnderbodyFrontRH", "rPin2_UnderbodyFrontRH_Force_ChA", "Underbody Front RH 2-Way Diamond Pin"),
        ("Pin3_UnderbodyRearLH", "rPin3_UnderbodyRearLH_Force_ChA", "Underbody Rear LH 4-Way Round Pin"),
        ("Pin4_UnderbodyRearRH", "rPin4_UnderbodyRearRH_Force_ChA", "Underbody Rear RH 2-Way Diamond Pin")
    ]
    for p_tag, f_in, p_desc in pin_checks:
        lines.append(f"(* {p_desc} Contact Dynamics *)")
        lines.append(f"rHertzianContactStress := 824.5 * EXPT(MAX(0.01, ABS({f_in})), 0.333333); (* Peak contact pressure [N/mm^2] *)")
        lines.append(f"rPinFrictionForce := 0.185 * {f_in} * 1.085; (* Dynamic sliding friction [kN] *)")
        lines.append(f"rPinJamIndex := {f_in} / MAX(0.1, rRecipeNominalFlush_Front + 3.5); (* Jam wedging ratio [-] *)")
        lines.append(f"IF rPinJamIndex > 0.85 THEN")
        lines.append(f"    u_control[3] := u_control[3] * 0.65; (* Reduce pin insertion drive rate [kN] *)")
        lines.append(f"END_IF;")
        lines.append("")

    # 4 Clamping Banks Compliant Deflection
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 8. 4-BANK COMPLIANT SHEET METAL DISTORTION MODEL (BANKS 1..4)                                       *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    # Bank 1: Clamps 01..16
    lines.append("(* Bank 1: LH Gate Lower Flanges (Clamps 01..16) *)")
    b1_sum = " + ".join([f"rClampForce_{i:02d}" for i in range(1, 17)])
    lines.append(f"rTempSum := ({b1_sum}) * 1000.0; (* Total Bank 1 force [N] *)")
    lines.append("rBodyMaxComplianceDeflection := (rTempSum / matStiffness_K[1, 1]); (* A-Pillar flange deflection [mm] *)")
    lines.append("")
    # Bank 2: Clamps 17..32
    lines.append("(* Bank 2: RH Gate Lower Flanges (Clamps 17..32) *)")
    b2_sum = " + ".join([f"rClampForce_{i:02d}" for i in range(17, 33)])
    lines.append(f"rTempSum := ({b2_sum}) * 1000.0; (* Total Bank 2 force [N] *)")
    lines.append("rTempDiff := (rTempSum / matStiffness_K[2, 2]); (* B-Pillar flange deflection [mm] *)")
    lines.append("")
    # Bank 3: Clamps 33..48
    lines.append("(* Bank 3: Underbody Crossmembers (Clamps 33..48) *)")
    b3_sum = " + ".join([f"rClampForce_{i:02d}" for i in range(33, 49)])
    lines.append(f"rTempSum := ({b3_sum}) * 1000.0; (* Total Bank 3 force [N] *)")
    lines.append("rTempProd := (rTempSum / matStiffness_K[3, 3]); (* Floor pan deflection [mm] *)")
    lines.append("")
    # Bank 4: Clamps 49..64
    lines.append("(* Bank 4: Roof Bows & Windshield Header (Clamps 49..64) *)")
    b4_sum = " + ".join([f"rClampForce_{i:02d}" for i in range(49, 65)])
    lines.append(f"rTempSum := ({b4_sum}) * 1000.0; (* Total Bank 4 force [N] *)")
    lines.append("rTempSum := (rTempSum / matStiffness_K[4, 4]); (* Roof header deflection [mm] *)")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p3()
    print(f"Phase 3 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
