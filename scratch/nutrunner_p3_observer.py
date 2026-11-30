# scratch/nutrunner_p3_observer.py
"""
Part 3: First-Principles Cyber-Physical Observer & Bolt Fastener Mechanics
1. Discrete 8x8 State-Space Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y - C*x))
2. Dynamic Kellermann & Klein (Motosh / ISO 16047) Preload Tension & Friction Windows for 16 Spindles
3. Dynamic Running Yield-Point Gradient Observer (dT/dtheta, d2T/dtheta2) for 16 Spindles
4. 16x16 Multi-Spindle Cross-Talk Elastic Relaxation Interaction Matrix
5. Reaction Bar Aggregate Moment & Active Pneumatic Neutralization
"""

def generate_observer() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & FASTENER DYNAMICS                                *)")
    lines.append("(* Discrete 8x8 Observer, Kellermann & Klein Preload, Yield-Point Gradient (dT/dtheta), 16x16 Elastic Relaxation Matrix *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Section 1: 8x8 Discrete State-Space Observer
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. DISCRETE 8x8 STATE-SPACE LUENBERGER OBSERVER PROPAGATION                                                          *)")
    lines.append("(* x[k+1] = A_d * x[k] + B_d * u[k] + L_obs * (y_meas - C_d * x[k])                                                    *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    
    # 4 Output predictions y_hat_0..3
    for r in range(4):
        terms = [f"(rC_mat_{r}_{c} * x_hat_{c})" for c in range(8)]
        terms_str = " + ".join(terms)
        lines.append(f"(* Predicted Output Measurement y_hat_{r} *)")
        lines.append(f"rPred_y_{r} := {terms_str};")
    lines.append("")

    # Innovations e_0..3
    lines.append("(* Observer Innovation Residuals: e = y_meas - y_hat *)")
    lines.append("rInnov_0 := rTMR_Torque_Voted_Nm - rPred_y_0;")
    lines.append("rInnov_1 := (rSpindle01_Velocity_Act_rpm * 0.1047197) - rPred_y_1; (* rpm to rad/s *)")
    lines.append("rInnov_2 := rTMR_Preload_Voted_kN - rPred_y_2;")
    lines.append("rInnov_3 := rTMR_ReactionStrain_Voted_ue - rPred_y_3;")
    lines.append("")

    # State update x_next_0..7
    lines.append("(* Next-Scan Discrete State Propagation x_hat_next[0..7] *)")
    for r in range(8):
        a_terms = [f"(rA_mat_{r}_{c} * x_hat_{c})" for c in range(8)]
        b_terms = [f"(rB_mat_{r}_{c} * u_ctrl_{c})" for c in range(4)]
        l_terms = [f"(rL_obs_{r}_{c} * rInnov_{c})" for c in range(4)]
        
        all_terms = " + ".join(a_terms) + " + " + " + ".join(b_terms) + " + " + " + ".join(l_terms)
        lines.append(f"x_hat_next_{r} := {all_terms};")
    lines.append("")

    # Commit state
    lines.append("(* Commit Propagated Observer States *)")
    for r in range(8):
        lines.append(f"x_hat_{r} := x_hat_next_{r};")
    lines.append("")

    # Section 2: Dynamic Kellermann & Klein Preload and Friction Estimation across 16 Spindles
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. DYNAMIC KELLERMANN & KLEIN (MOTOSH) FASTENER MECHANICS ACROSS 16 SPINDLES                                       *)")
    lines.append("(* F_M = T_total / [ 0.159 * P + 0.578 * d2 * mu_th + 0.5 * Db * mu_b ]                                                *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"(* Spindle {sp} Fastener Mechanics Evaluation *)")
        lines.append(f"rSpindle{sp}_DeltaTorque_Nm := rSpindle{sp}_Torque_Act_Nm - rSpindle{sp}_PrevTorque_Nm;")
        lines.append(f"rSpindle{sp}_DeltaAngle_deg  := rSpindle{sp}_Angle_Act_deg - rSpindle{sp}_PrevAngle_deg;")
        lines.append(f"rSpindle{sp}_PrevTorque_Nm  := rSpindle{sp}_Torque_Act_Nm;")
        lines.append(f"rSpindle{sp}_PrevAngle_deg   := rSpindle{sp}_Angle_Act_deg;")
        lines.append("")
        lines.append(f"(* Kellermann-Klein Denominator Geometric & Friction Factor for Spindle {sp} *)")
        lines.append(f"rDenomKK_{sp} := (rKellermannPitchFactor * rBoltNominalPitch_P_mm) + "
                     f"(0.578 * rBoltPitchDiameter_d2_mm * rSpindle{sp}_FrictionCoeff_Thread) + "
                     f"(0.50 * rBoltUnderheadDiameter_Db_mm * rSpindle{sp}_FrictionCoeff_Bearing);")
        lines.append(f"IF rDenomKK_{sp} > 0.050 THEN")
        lines.append(f"    (* Dynamic Bolt Clamping Preload Tension [kN] (converting Nm/mm to kN) *)")
        lines.append(f"    rSpindle{sp}_DynamicClampForce_kN := rSpindle{sp}_Torque_Act_Nm / rDenomKK_{sp};")
        lines.append("ELSE")
        lines.append(f"    rSpindle{sp}_DynamicClampForce_kN := 0.0;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Fast Online Friction Identification for Spindle {sp} during Elastic Zone *)")
        lines.append(f"IF (rSpindle{sp}_Torque_Act_Nm > rRecipe_SnugTorque_Nm) AND (rSpindle{sp}_Preload_Act_kN > 10.0) THEN")
        lines.append(f"    rPitchTorque_{sp} := rKellermannPitchFactor * rBoltNominalPitch_P_mm * rSpindle{sp}_Preload_Act_kN;")
        lines.append(f"    rFrictionTorque_{sp} := rSpindle{sp}_Torque_Act_Nm - rPitchTorque_{sp};")
        lines.append(f"    IF rFrictionTorque_{sp} > 0.0 THEN")
        lines.append(f"        (* Decomposed Dynamic Thread and Bearing Friction Coefficients *)")
        lines.append(f"        rSpindle{sp}_FrictionCoeff_Thread := (0.55 * rFrictionTorque_{sp}) / (0.578 * rBoltPitchDiameter_d2_mm * rSpindle{sp}_Preload_Act_kN);")
        lines.append(f"        rSpindle{sp}_FrictionCoeff_Bearing := (0.45 * rFrictionTorque_{sp}) / (0.50 * rBoltUnderheadDiameter_Db_mm * rSpindle{sp}_Preload_Act_kN);")
        lines.append("    END_IF;")
        lines.append("END_IF;")
        lines.append(f"rSpindle{sp}_CalcMuThread := rSpindle{sp}_FrictionCoeff_Thread;")
        lines.append(f"rSpindle{sp}_CalcMuBearing := rSpindle{sp}_FrictionCoeff_Bearing;")
        lines.append("")

    # Section 3: Dynamic Yield-Point Gradient Observer (dT/dtheta, d2T/dtheta2)
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. DYNAMIC YIELD-POINT GRADIENT OBSERVER (dT/dtheta & d2T/dtheta2) FOR 16 SPINDLES                                  *)")
    lines.append("(* Adaptive Hookean Peak Tracking & Proof Yield (Rp0.2) Plastic Flow Cutoff Trigger                                   *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"(* Spindle {sp} Yield Gradient Detection *)")
        lines.append(f"IF ABS(rSpindle{sp}_DeltaAngle_deg) > 0.040 THEN")
        lines.append(f"    rSpindle{sp}_Gradient_dTdTheta := rSpindle{sp}_DeltaTorque_Nm / rSpindle{sp}_DeltaAngle_deg;")
        lines.append(f"    rSpindle{sp}_SecondDeriv_d2T := (rSpindle{sp}_Gradient_dTdTheta - rSpindle{sp}_PrevGradient_dTdTheta) / rSpindle{sp}_DeltaAngle_deg;")
        lines.append(f"    rSpindle{sp}_PrevGradient_dTdTheta := rSpindle{sp}_Gradient_dTdTheta;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Track Peak Elastic Hookean Gradient Post-Snug for Spindle {sp} *)")
        lines.append(f"IF bSpindle{sp}_SnugLatched AND NOT bSpindle{sp}_YieldLatched THEN")
        lines.append(f"    IF rSpindle{sp}_Gradient_dTdTheta > rSpindle{sp}_PeakElasticGradient THEN")
        lines.append(f"        rSpindle{sp}_PeakElasticGradient := rSpindle{sp}_Gradient_dTdTheta;")
        lines.append("    END_IF;")
        lines.append("")
        lines.append(f"    (* Yield Criterion: Gradient drops below recipe cutoff ratio of peak Hookean slope *)")
        lines.append(f"    IF (rSpindle{sp}_PeakElasticGradient > 0.80) AND ")
        lines.append(f"       (rSpindle{sp}_Gradient_dTdTheta <= (rRecipe_YieldGradientCutoff_Pct * 0.010 * rSpindle{sp}_PeakElasticGradient)) AND ")
        lines.append(f"       (rSpindle{sp}_SecondDeriv_d2T <= 0.0) THEN")
        lines.append(f"        bSpindle{sp}_YieldLatched := TRUE;")
        lines.append(f"        bSpindle{sp}_PlasticFlowConfirmed := TRUE;")
        lines.append("    END_IF;")
        lines.append("END_IF;")
        lines.append("")

    # Section 4: 16x16 Multi-Spindle Cross-Talk Elastic Relaxation Matrix
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. 16x16 MULTI-SPINDLE CROSS-TALK ELASTIC RELAXATION INTERACTION COUPLING                                            *)")
    lines.append("(* Delta_T_relax[i] = Sum_{j != i} ( C_relax[i,j] * Delta_Torque[j] )                                                  *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for r in range(1, 17):
        sp_r = f"{r:02d}"
        terms = []
        for c in range(1, 17):
            if r != c:
                sp_c = f"{c:02d}"
                terms.append(f"(rC_relax_{sp_r}_{sp_c} * rSpindle{sp_c}_DeltaTorque_Nm)")
        terms_str = " + ".join(terms)
        lines.append(f"(* Spindle {sp_r} Cross-Talk Relaxation Torque Loss from Other 15 Fasteners *)")
        lines.append(f"rSpindle{sp_r}_CrossTalkTorqueDrop_Nm := {terms_str};")
        lines.append("")

    # Section 5: Reaction Bar Deflection & Aggregate Neutralization
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. AGGREGATE REACTION TORQUE ARM DEFLECTION & ACTIVE PNEUMATIC BRAKE COMMAND                                        *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    agg_terms = [f"rSpindle{i:02d}_Torque_Act_Nm" for i in range(1, 17)]
    agg_str = " + ".join(agg_terms)
    lines.append("(* Total Aggregate Tooling Fastening Torque [Nm] *)")
    lines.append(f"rTotalChassisReactionTorque_Nm := {agg_str};")
    lines.append("")
    lines.append("(* Active Pneumatic Reaction Bar Damping Force Command [kN] *)")
    lines.append("IF rTotalChassisReactionTorque_Nm > 500.0 THEN")
    lines.append("    u_ctrl_3 := 0.0025 * rTotalChassisReactionTorque_Nm + (0.010 * rTMR_ReactionStrain_Voted_ue);")
    lines.append("ELSE")
    lines.append("    u_ctrl_3 := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    obs = generate_observer()
    print(f"Generated Observer section: {len(obs):,} characters, {len(obs.splitlines()):,} lines")
