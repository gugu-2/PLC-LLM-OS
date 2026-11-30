#!/usr/bin/env python3
"""
gen_p3_statespace.py
Generates Phase 2: First-Principles Cyber-Physical Observer & Polymer Physics Dynamics
for FB_Plastics_BlowMolding_MultiParison_HydraulicServo.

Includes:
- Sensor measurement vector construct y_meas[1..10]
- Unrolled 10x10 a-priori state projection x_pred = A*x + B*u
- Unrolled 10x10 modeled measurement output y_out = C*x + D*u
- Innovation residual error vector e = y_meas - y_out
- Unrolled 10x10 Kalman observer correction update x_state = x_pred + K*e
- Non-Newtonian Cross-Carreau polymer shear-thinning viscosity model
- Tanner recoverable shear strain viscoelastic die swell relation
- Gravitational parison hanging drawdown sag mechanics
- 4-Parison manifold flow balancing & individual head trimming
- Moving boundary Stefan phase-change heat transfer & plastic skin freeze
- De Gennes macromolecular reptation weld seam healing model
- Laplace thin-membrane expansion stress tensor
- 100-Point Hermite cubic spline parison profile interpolator.
"""

def generate_p3_statespace():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & NON-LINEAR POLYMER PHYSICS DYNAMICS  *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # 1. Sensor Measurement Vector Construct
    lines.append("(* --- 1. PLANT SENSOR MEASUREMENT VECTOR ASSEMBLY (y_meas) --- *)")
    lines.append("aY_Measured[1]  := rVoted_ExtruderMeltPress_bar; (* y1: Voted extruder melt pressure [bar] *)")
    lines.append("aY_Measured[2]  := rExtruderMeltTemp_Immersion_degC; (* y2: Die inlet immersion melt temperature [deg C] *)")
    lines.append("aY_Measured[3]  := (rParisonSagLen_Head1_mm + rParisonSagLen_Head2_mm +")
    lines.append("                    rParisonSagLen_Head3_mm + rParisonSagLen_Head4_mm) * 0.25; (* y3: Mean 4-parison drop length [mm] *)")
    lines.append("aY_Measured[4]  := (aY_Measured[3] - aX_State[3]) / rCycleDeltaTime_s; (* y4: Parison axial drop velocity [mm/s] *)")
    lines.append("aY_Measured[5]  := ((rParisonOuterDiameter_Head1_mm + rParisonOuterDiameter_Head2_mm +")
    lines.append("                     rParisonOuterDiameter_Head3_mm + rParisonOuterDiameter_Head4_mm) * 0.25 / 38.0) * 100.0; (* y5: Swell [%] *)")
    lines.append("aY_Measured[6]  := rVoted_MandrelPos_mm; (* y6: Voted Moog servo mandrel actual die gap [mm] *)")
    lines.append("aY_Measured[7]  := rVoted_ClampTonnage_kN; (* y7: Voted 5-point toggle mold clamping tonnage [kN] *)")
    lines.append("aY_Measured[8]  := rCarriageVelocity_mm_s; (* y8: Carriage shuttle traverse linear velocity [mm/s] *)")
    lines.append("aY_Measured[9]  := rVoted_CavityBlowPress_bar; (* y9: Voted blown container cavity internal pressure [bar] *)")
    lines.append("aY_Measured[10] := rSolidifiedSkinThickness_mm; (* y10: Current estimated frozen plastic skin shell [mm] *)")
    lines.append("")

    # 2. Unrolled 10x10 State-Space A-Priori State Projection
    lines.append("(* --- 2. EXPLICIT UNROLLED STATE-SPACE A-PRIORI PREDICTION (x_pred = A*x + B*u) --- *)")
    u_vars = [
        "rMoogServo_VoltageCmd_V",
        "rExtruderSpeed_Cmd_rpm",
        "rClampToggleServo_Cmd_V",
        "rMainBlowValve_Duty_pct"
    ]

    for i in range(1, 11):
        lines.append(f"(* State Prediction Component x_pred[{i}] *)")
        a_terms = [f"(mA_Matrix[{i:2d}, {j:2d}] * aX_State[{j:2d}])" for j in range(1, 11)]
        b_terms = [f"(mB_Matrix[{i:2d}, {m:2d}] * {u_vars[m-1]})" for m in range(1, 5)]

        lines.append(f"aX_Pred[{i:2d}] := " + " +\n               ".join(a_terms) + " +\n               " + " +\n               ".join(b_terms) + ";")
        lines.append("")

    # 3. Unrolled Modeled Measurement Output Vector y_out = C*x + D*u
    lines.append("(* --- 3. MODELED MEASUREMENT OUTPUT VECTOR (y_out = C*x + D*u) --- *)")
    for i in range(1, 11):
        c_terms = [f"(mC_Matrix[{i:2d}, {j:2d}] * aX_State[{j:2d}])" for j in range(1, 11)]
        d_terms = [f"(mD_Matrix[{i:2d}, {m:2d}] * {u_vars[m-1]})" for m in range(1, 5)]
        lines.append(f"aY_Output[{i:2d}] := " + " +\n                 ".join(c_terms) + " +\n                 " + " +\n                 ".join(d_terms) + ";")
        lines.append("")

    # 4. Measurement Innovation Residual Error Vector e = y_meas - y_out
    lines.append("(* --- 4. MEASUREMENT INNOVATION RESIDUAL ERROR (e = y_meas - y_out) --- *)")
    for i in range(1, 11):
        lines.append(f"aX_Error[{i:2d}] := aY_Measured[{i:2d}] - aY_Output[{i:2d}]; (* Error state x{i} residual *)")
    lines.append("")

    # 5. Kalman Innovation Filter Correction x_state = x_pred + K*e
    lines.append("(* --- 5. A-POSTERIORI STATE ESTIMATION CORRECTION (x = x_pred + K*e) --- *)")
    for i in range(1, 11):
        k_terms = [f"(mK_KalmanGain[{i:2d}, {j:2d}] * aX_Error[{j:2d}])" for j in range(1, 11)]
        lines.append(f"aX_State[{i:2d}] := aX_Pred[{i:2d}] +\n               " + " +\n               ".join(k_terms) + ";")
        lines.append("")

    # 6. Non-Newtonian Cross-Carreau Polymer Rheology & Viscoelastic Die Swell
    lines.append("(* --- 6. NON-NEWTONIAN CROSS-CARREAU POLYMER RHEOLOGY & DIE SWELL DYNAMICS --- *)")
    lines.append("(* Die annular orifice geometry: Mean diameter D_m = 38.0 mm, slit gap h = rVoted_MandrelPos_mm *)")
    lines.append("IF rVoted_MandrelPos_mm >= 0.20 THEN")
    lines.append("    (* Volumetric throughput rate Q [m3/s] from extruder mass flow: Q = (Throughput_kg_h / 3600) / rho_melt *)")
    lines.append("    (* Apparent annular wall shear rate: gamma_dot = (6 * Q) / (pi * D_m * h^2) [1/s] *)")
    lines.append("    rPolymerShearRate_Apparent_1_s := (6.0 * (rThroughputMassFlow_kg_h / (3600.0 * 760.0))) /")
    lines.append("                                      (3.14159 * 0.038 * (rVoted_MandrelPos_mm * 0.001) * (rVoted_MandrelPos_mm * 0.001));")
    lines.append("    IF rPolymerShearRate_Apparent_1_s < 1.0 THEN")
    lines.append("        rPolymerShearRate_Apparent_1_s := 1.0; (* Prevent division singularity *)")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Cross-Carreau non-Newtonian shear-thinning viscosity: eta(gamma) = eta_0 / (1 + (lambda * gamma)^2)^((1-n)/2) [Pa*s] *)")
    lines.append("    (* For Blow Molding HDPE: eta_0 = 8500 Pa*s, lambda = 1.25 s, power-law index n = 0.38 *)")
    lines.append("    rPolymerViscosity_Pa_s := 8500.0 / EXPT(1.0 + EXPT(1.25 * rPolymerShearRate_Apparent_1_s, 2.0), 0.31);")
    lines.append("")
    lines.append("    (* Tanner recoverable elastic shear strain die swell model: B = (1 + 0.5 * S_R^2)^(1/6) *)")
    lines.append("    (* Recoverable shear strain S_R = N_1 / (2 * tau_w) ~ (lambda * gamma_dot) / 2 *)")
    lines.append("    rTannerDieSwellRatio := EXPT(1.0 + 0.5 * EXPT(0.625 * rPolymerShearRate_Apparent_1_s / (1.0 + 0.05 * rPolymerShearRate_Apparent_1_s), 2.0), 0.1667);")
    lines.append("    IF rTannerDieSwellRatio < 1.10 THEN")
    lines.append("        rTannerDieSwellRatio := 1.10;")
    lines.append("    ELSIF rTannerDieSwellRatio > 1.85 THEN")
    lines.append("        rTannerDieSwellRatio := 1.85;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rPolymerShearRate_Apparent_1_s := 1.0;")
    lines.append("    rPolymerViscosity_Pa_s         := 8500.0;")
    lines.append("    rTannerDieSwellRatio           := 1.15;")
    lines.append("END_IF;")
    lines.append("")

    # 7. Gravitational Parison Hanging Sag Drawdown Mechanics
    lines.append("(* --- 7. GRAVITATIONAL PARISON HANGING SAG DRAWDOWN MECHANICS --- *)")
    lines.append("(* Hanging parison weight induces axial tensile stress leading to progressive necking drawdown sag *)")
    lines.append("(* Parison total length L_p = aX_State[3] [mm], polymer melt density rho = 760 kg/m3 *)")
    lines.append("rGravitationalSagForce_N := (760.0 * 9.81 * (3.14159 * 0.038 * (rVoted_MandrelPos_mm * 0.001)) * (aX_State[3] * 0.001));")
    lines.append("IF aX_State[3] > 50.0 AND rPolymerViscosity_Pa_s > 100.0 THEN")
    lines.append("    (* Dynamic downward sag acceleration velocity: v_sag = (rho * g * L_p^2) / (3 * eta_extensional) [mm/s] *)")
    lines.append("    (* Trouton ratio for extensional viscosity: eta_e ~ 3 * eta_shear *)")
    lines.append("    rParisonSagVelocity_mm_s := (760.0 * 9.81 * EXPT(aX_State[3] * 0.001, 2.0) * 1000.0) /")
    lines.append("                                (3.0 * (3.0 * rPolymerViscosity_Pa_s) * 0.001);")
    lines.append("    IF rParisonSagVelocity_mm_s > 450.0 THEN")
    lines.append("        rParisonSagVelocity_mm_s := 450.0; (* Physical velocity ceiling *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rParisonSagVelocity_mm_s := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # 8. 4-Parison Manifold Flow Balancing & Individual Head Trimming
    lines.append("(* --- 8. 4-PARISON MANIFOLD FLOW BALANCING & INDIVIDUAL HEAD TRIMMING --- *)")
    lines.append("(* Hagen-Poiseuille flow balance across heads 1 to 4 with individual servo trim adjustments *)")
    lines.append("rHead1_TrimCmd_mA := 12.0 + (aHead_TrimOffset_mm[1] * 80.0); (* 4..20 mA proportional servo trim Head 1 *)")
    lines.append("rHead2_TrimCmd_mA := 12.0 + (aHead_TrimOffset_mm[2] * 80.0); (* 4..20 mA proportional servo trim Head 2 *)")
    lines.append("rHead3_TrimCmd_mA := 12.0 + (aHead_TrimOffset_mm[3] * 80.0); (* 4..20 mA proportional servo trim Head 3 *)")
    lines.append("rHead4_TrimCmd_mA := 12.0 + (aHead_TrimOffset_mm[4] * 80.0); (* 4..20 mA proportional servo trim Head 4 *)")
    lines.append("")

    # 9. Moving Boundary Stefan Phase-Change Heat Conduction & Shell Freezing
    lines.append("(* --- 9. MOVING BOUNDARY STEFAN PHASE-CHANGE HEAT TRANSFER & SKIN FREEZING --- *)")
    lines.append("(* One-dimensional unsteady Stefan solidification problem in chilled mold cavity *)")
    lines.append("(* Frozen skin shell thickness s(t) = 2 * lambda_stefan * SQRT(alpha * t_cool) [mm] *)")
    lines.append("(* Polymer thermal diffusivity alpha_HDPE = 1.2e-7 m2/s, mold contact interface *)")
    lines.append("IF rCurrentCycleDuration_s > 2.0 THEN")
    lines.append("    rSolidifiedSkinThickness_mm := 2.0 * 0.72 * SQRT(0.12 * (rCurrentCycleDuration_s - 2.0)) * 1.55;")
    lines.append("    IF rSolidifiedSkinThickness_mm > 3.20 THEN")
    lines.append("        rSolidifiedSkinThickness_mm := 3.20; (* Solidification limit at wall *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rSolidifiedSkinThickness_mm := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Rate of thermal enthalpy extraction Q_dot = m_dot * (c_p * DeltaT + DeltaH_f) [kW] *)")
    lines.append("rCalculatedThermalExtraction_kW := (rMoldCoolSupplyFlow_l_min / 60.0) * 4.184 * rMoldCool_DeltaT_Cavity_degC;")
    lines.append("")

    # 10. De Gennes Macromolecular Reptation Weld Line Healing at Bottom Pinch-Off
    lines.append("(* --- 10. DE GENNES MACROMOLECULAR REPTATION WELD LINE HEALING DYNAMICS --- *)")
    lines.append("(* Weld seam polymer chains interdiffusion across mold pinch-off steel land *)")
    lines.append("(* Degree of weld healing: D_h = (t_contact / tau_reptation)^0.25 *)")
    lines.append("(* Reptation relaxation time tau_rep(T) = tau_0 * exp(E_a / (R * T)) *)")
    lines.append("IF (rVoted_ClampTonnage_kN > 400.0) AND (rCurrentCycleDuration_s > 1.5) THEN")
    lines.append("    rDeGennesReptationWeldHealing := EXPT((rCurrentCycleDuration_s - 1.5) / 1.85, 0.25);")
    lines.append("    IF rDeGennesReptationWeldHealing > 1.0 THEN")
    lines.append("        rDeGennesReptationWeldHealing := 1.0; (* 100% full molecular entanglement *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rDeGennesReptationWeldHealing := 0.05;")
    lines.append("END_IF;")
    lines.append("")

    # 11. Laplace Thin-Membrane Expansion Hoop Stress Tensor
    lines.append("(* --- 11. LAPLACE THIN-MEMBRANE EXPANSION HOOP STRESS TENSOR --- *)")
    lines.append("(* Membrane stress during 12 bar internal air expansion: sigma_theta = (P * R) / t_wall [MPa] *)")
    lines.append("IF (rSolidifiedSkinThickness_mm > 0.15) AND (rVoted_CavityBlowPress_bar > 0.5) THEN")
    lines.append("    rLaplaceMembraneHoopStress_MPa := ((rVoted_CavityBlowPress_bar * 0.1) * 0.075) /")
    lines.append("                                      (rSolidifiedSkinThickness_mm * 0.001);")
    lines.append("ELSE")
    lines.append("    rLaplaceMembraneHoopStress_MPa := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # 12. 100-Point Parison Profile Hermite Cubic Spline Interpolation Engine
    lines.append("(* --- 12. 100-POINT PARISON PROFILE CUBIC HERMITE SPLINE INTERPOLATION ENGINE --- *)")
    lines.append("(* Interpolates recipe wall thickness die gap setpoint synchronized to master cycle progress *)")
    lines.append("IF rMasterCycleProgress_pct < 0.0 THEN")
    lines.append("    rMasterCycleProgress_pct := 0.0;")
    lines.append("ELSIF rMasterCycleProgress_pct > 100.0 THEN")
    lines.append("    rMasterCycleProgress_pct := 100.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Calculate profile index (1..99) and fractional remainder [0.0..1.0] *)")
    lines.append("nWDS_ProfileIndex := REAL_TO_INT(TRUNC(rMasterCycleProgress_pct * 0.98)) + 1;")
    lines.append("IF nWDS_ProfileIndex < 1 THEN")
    lines.append("    nWDS_ProfileIndex := 1;")
    lines.append("ELSIF nWDS_ProfileIndex > 99 THEN")
    lines.append("    nWDS_ProfileIndex := 99;")
    lines.append("END_IF;")
    lines.append("rWDS_ProfileFraction := (rMasterCycleProgress_pct * 0.98) - DINT_TO_REAL(nWDS_ProfileIndex - 1);")
    lines.append("IF rWDS_ProfileFraction < 0.0 THEN")
    lines.append("    rWDS_ProfileFraction := 0.0;")
    lines.append("ELSIF rWDS_ProfileFraction > 1.0 THEN")
    lines.append("    rWDS_ProfileFraction := 1.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Cubic Hermite Spline Basis Polynomials: *)")
    lines.append("(* h00(t) = 2*t^3 - 3*t^2 + 1 *)")
    lines.append("(* h10(t) = t^3 - 2*t^2 + t   *)")
    lines.append("(* h01(t) = -2*t^3 + 3*t^2  *)")
    lines.append("(* h11(t) = t^3 - t^2        *)")
    lines.append("rWDS_HermiteTangent_p := (aWDS_Profile_Setpoints[nWDS_ProfileIndex + 1] - aWDS_Profile_Setpoints[nWDS_ProfileIndex]);")
    lines.append("IF nWDS_ProfileIndex > 1 THEN")
    lines.append("    rWDS_HermiteTangent_m := (aWDS_Profile_Setpoints[nWDS_ProfileIndex] - aWDS_Profile_Setpoints[nWDS_ProfileIndex - 1]);")
    lines.append("ELSE")
    lines.append("    rWDS_HermiteTangent_m := rWDS_HermiteTangent_p;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rWDS_InterpolatedTarget_mm :=")
    lines.append("    (2.0 * EXPT(rWDS_ProfileFraction, 3.0) - 3.0 * EXPT(rWDS_ProfileFraction, 2.0) + 1.0) * aWDS_Profile_Setpoints[nWDS_ProfileIndex] +")
    lines.append("    (EXPT(rWDS_ProfileFraction, 3.0) - 2.0 * EXPT(rWDS_ProfileFraction, 2.0) + rWDS_ProfileFraction) * rWDS_HermiteTangent_m +")
    lines.append("    (-2.0 * EXPT(rWDS_ProfileFraction, 3.0) + 3.0 * EXPT(rWDS_ProfileFraction, 2.0)) * aWDS_Profile_Setpoints[nWDS_ProfileIndex + 1] +")
    lines.append("    (EXPT(rWDS_ProfileFraction, 3.0) - EXPT(rWDS_ProfileFraction, 2.0)) * rWDS_HermiteTangent_p;")
    lines.append("")
    lines.append("(* Apply Global Recipe Weight Bias Offset [mm] *)")
    lines.append("rWDS_TargetDieGap_mm := rWDS_InterpolatedTarget_mm + rRecipe_WDS_GlobalWeightBias_mm;")
    lines.append("IF rWDS_TargetDieGap_mm < rWDS_MinGap_mm THEN")
    lines.append("    rWDS_TargetDieGap_mm := rWDS_MinGap_mm;")
    lines.append("ELSIF rWDS_TargetDieGap_mm > rWDS_MaxGap_mm THEN")
    lines.append("    rWDS_TargetDieGap_mm := rWDS_MaxGap_mm;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Actual Die Gap & Moog Servo Following Error *)")
    lines.append("rWDS_ActualDieGap_mm   := rVoted_MandrelPos_mm;")
    lines.append("rWDS_FollowingError_mm := rWDS_TargetDieGap_mm - rWDS_ActualDieGap_mm;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_p3_statespace()
    print(f"P3 StateSpace: {len(out):,} chars, {len(out.splitlines())} lines")
