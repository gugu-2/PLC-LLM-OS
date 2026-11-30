# scratch/st_phase2_observer.py
"""
Phase 2: First-Principles Cyber-Physical Observer & State-Space Propagation
"""

def generate_phase2():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & SHEET METAL TRIBOLOGY        === *)")
    add("(* ==================================================================================================== *)")
    add("(* Discrete State-Space Model (Ts = 0.001 [s]): x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k] *)")
    add("(* Observer Innovation Correction: x_hat[k] = x_pred[k] + L * (y_meas[k] - y_est[k])                 *)")
    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 1. STATE PREDICTION STEP: x_pred = A * x_hat + B * u_prev                                          *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")

    for i in range(1, 9):
        a_terms = " + ".join([f"(r_A{i}{k} * r_x{k}_hat)" for k in range(1, 9)])
        b_terms = " + ".join([f"(r_B{i}{m} * r_u{m}_prev)" for m in range(1, 7)])
        add(f"r_x{i}_pred := {a_terms} + {b_terms};")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 2. OUTPUT ESTIMATION STEP: y_est = C * x_hat + D * u_prev                                          *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")

    for i in range(1, 7):
        c_terms = " + ".join([f"(r_C{i}{k} * r_x{k}_hat)" for k in range(1, 9)])
        d_terms = " + ".join([f"(r_D{i}{m} * r_u{m}_prev)" for m in range(1, 7)])
        add(f"r_y{i}_est := {c_terms} + {d_terms};")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 3. MEASUREMENT RESIDUALS: e_y = y_meas - y_est                                                     *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("r_ey1 := rRamActualPosition_mm - r_y1_est; (* Slide displacement residual [mm] *)")
    add("r_ey2 := rRamActualVelocity_mm_s - r_y2_est; (* Slide velocity residual [mm/s] *)")
    add("r_ey3 := rVoted_RamTonnage_kN - r_y3_est; (* Total forming tonnage residual [kN] *)")
    add("r_ey4 := ((rFrameStrain_LeftUpright_um_m + rFrameStrain_RightUpright_um_m) * 0.5) - r_y4_est; (* Frame strain residual [um/m] *)")
    add("r_ey5 := rVoted_CushionPressure_bar - r_y5_est; (* Cushion pressure residual [bar] *)")
    add("r_ey6 := rVoted_TransferAdvancePos_mm - r_y6_est; (* Transfer rail position residual [mm] *)")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 4. OBSERVER STATE CORRECTION: x_hat = x_pred + L * e_y                                             *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")

    for i in range(1, 9):
        l_terms = " + ".join([f"(r_L{i}{m} * r_ey{m})" for m in range(1, 7)])
        add(f"r_x{i}_hat := r_x{i}_pred + {l_terms};")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 5. SHEET METAL PLASTIC DRAW-IN COULOMB FRICTION OBSERVER ACROSS DIE BEADS                         *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* Speed and temperature dependent friction coefficient *)")
    add("rFrictionCoeff_Effective := 0.120 * (1.0 - 0.0018 * (rDieToolingTemp_Station2_C - 25.0)) * (0.920 + 0.080 * (ABS(rRamActualVelocity_mm_s) / 100.0));")
    add("IF rFrictionCoeff_Effective < 0.050 THEN")
    add("    rFrictionCoeff_Effective := 0.050;")
    add("ELSIF rFrictionCoeff_Effective > 0.250 THEN")
    add("    rFrictionCoeff_Effective := 0.250;")
    add("END_IF;")
    add("")
    add("(* Real-time sum of 4-corner blank holder forces [kN] *)")
    add("rCushionTotalForce_kN := (rCushion_FL_Pressure + rCushion_FR_Pressure + rCushion_RL_Pressure + rCushion_RR_Pressure) * 0.159043 * 100.0;")
    add("rCushion_TotalHoldForce_kN := rCushionTotalForce_kN;")
    add("")
    add("(* First-principles Euler-Eytelwein capstan drawbead restraining force [kN] *)")
    add("rCalculatedDrawbeadFriction_kN := 2.0 * rFrictionCoeff_Effective * rCushionTotalForce_kN * 2.1932;")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 6. PRESS FRAME ELASTIC DEFLECTION COMPLIANCE & THERMAL EXPANSION OBSERVER                          *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* Press frame elastic deflection model: delta = C_frame * F_tonnage (C_frame = 8.0e-5 [mm/kN]) *)")
    add("rFrameDeflection_Actual_mm := 0.000080 * rVoted_RamTonnage_kN;")
    add("")
    add("(* Drive-train columns thermal expansion: Delta_L = alpha * L * Delta_T *)")
    add("rColumnThermalExpansion_mm := 0.0000118 * 6500.0 * (((rEccentricBearingTemp_FL_C + rEccentricBearingTemp_FR_C + rEccentricBearingTemp_RL_C + rEccentricBearingTemp_RR_C) * 0.25) - 20.0);")
    add("")
    add("(* Dynamic BDC micro-position correction offset [mm] *)")
    add("rFrameDeflectionComp_mm := rFrameDeflection_Actual_mm + rColumnThermalExpansion_mm;")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 7. DIRECT-DRIVE SERVO MOTOR TORQUE-ANGLE KINEMATICS & LOAD INERTIA OBSERVER                        *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* Virtual press crank angular rotational velocity [rad/s] *)")
    add("rKinematicOmega_rad_s := (2.0 * 3.14159265 * (rVirtualCrankSpeed_deg_s / 6.0)) / 60.0;")
    add("")
    add("(* Analytical slider-crank velocity: v = -omega * R * (sin(theta) + (R / 2L) * sin(2*theta)) [mm/s] *)")
    add("rRamKinematicSpeed_mm_s := -rKinematicOmega_rad_s * 500.0 * (SIN(rVirtualCrankAngle_deg * 0.01745329) + (500.0 / 3600.0) * SIN(2.0 * rVirtualCrankAngle_deg * 0.01745329));")
    add("")
    add("(* Coordinated motor torque estimation across 4 motors sharing total tonnage [N*m] *)")
    add("rCalculatedMotorTorque_Nm := (rVoted_RamTonnage_kN * ABS(rRamKinematicSpeed_mm_s)) / (4.0 * MAX(rKinematicOmega_rad_s, 0.050) * 0.940);")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* 8. 4-CORNER HYDRAULIC DIE CUSHION DYNAMIC ANTI-TILT PARALLELISM OBSERVER                           *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* Corner pitch tilt moment [kN*m] *)")
    add("rCushionTiltMoment_X_kNm := ((rCushion_FL_Pressure + rCushion_FR_Pressure) - (rCushion_RL_Pressure + rCushion_RR_Pressure)) * 0.159043 * 100.0 * 1.50;")
    add("")
    add("(* Corner roll tilt moment [kN*m] *)")
    add("rCushionTiltMoment_Y_kNm := ((rCushion_FL_Pressure + rCushion_RL_Pressure) - (rCushion_FR_Pressure + rCushion_RR_Pressure)) * 0.159043 * 100.0 * 2.20;")
    add("")
    add("(* Corner parallelism bed tilt error [mm] *)")
    add("rCushion_BedTiltError_mm := ABS(rCushion_FL_Displacement - rCushion_FR_Displacement) + ABS(rCushion_RL_Displacement - rCushion_RR_Displacement);")
    add("")

    return "\n".join(lines)

if __name__ == "__main__":
    p2 = generate_phase2()
    print("Phase 2 length:", len(p2))
