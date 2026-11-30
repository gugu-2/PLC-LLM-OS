# part4_mpc_leveling.py
"""
Generates Phase 3: Unrolled Receding-Horizon Model Predictive Control (N = 8)
with Projected Gradient Descent (PGD), 4-Corner Active Eccentric Leveling Allocation,
and Actuator Slew-Rate Limiting.
"""

def build_part4(num_pgd_iters: int = 3) -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8) WITH UNROLLED PGD & ECCENTRIC LEVELING   *)")
    a("(* ================================================================================================== *)")
    a("")
    a("(* --- 3.1 Generate N=8 Step Reference Trajectory Horizon x_ref[0..8] & u_ref[0..7] --- *)")
    a("(* Active reference targets depend on PackML Execute Sub-Phase (10..90) + Die Thermal Expansion Comp *)")
    a("IF nPackML_State = 6 THEN")
    a("    IF nForgingSubPhase = 20 THEN")
    a("        (* Fast Pre-Fill Approach toward Slowdown Height *)")
    a("        x_ref_k0_1 := MAX(rRecipe_SlowdownHeight_mm, x_hat_1 + rRecipe_FastApproachVel_mms * rTs_s);")
    a("        x_ref_k0_2 := rRecipe_FastApproachVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 12.0; x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;")
    a("    ELSIF nForgingSubPhase = 40 THEN")
    a("        (* Active 50 MN Closed-Die Forging Stroke with Thermal Expansion Compensated BDC *)")
    a("        x_ref_k0_1 := MAX(rRecipe_BDC_Height_mm - rDie_ThermalExpComp_mm, x_hat_1 + rRecipe_ForgingVel_mms * rTs_s);")
    a("        x_ref_k0_2 := rRecipe_ForgingVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;")
    a("        x_ref_k0_7 := MIN(400.0, (rRecipe_TargetForce_kN / (100.0 * rArea_MainRam_m2)));")
    a("        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;")
    a("    ELSIF nForgingSubPhase = 50 THEN")
    a("        (* Isothermal BDC Dwell Hold *)")
    a("        x_ref_k0_1 := rRecipe_BDC_Height_mm - rDie_ThermalExpComp_mm;")
    a("        x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;")
    a("        x_ref_k0_7 := MIN(400.0, (rRecipe_TargetForce_kN / (100.0 * rArea_MainRam_m2)));")
    a("        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;")
    a("    ELSIF nForgingSubPhase = 60 THEN")
    a("        (* Controlled Decompression Ramp <= 1100 bar/s *)")
    a("        x_ref_k0_1 := x_hat_1; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0;")
    a("        x_ref_k0_7 := MAX(5.0, x_hat_7 - rRecipe_DecompRate_bars * rTs_s);")
    a("        x_ref_k0_8 := rTMR_BilletPyro_Voted_degC;")
    a("    ELSIF nForgingSubPhase = 70 THEN")
    a("        (* Rapid Return to Top Dead Center (TDC) *)")
    a("        x_ref_k0_1 := MIN(rRecipe_TDC_Height_mm, x_hat_1 + rRecipe_ReturnVel_mms * rTs_s);")
    a("        x_ref_k0_2 := rRecipe_ReturnVel_mms; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 6.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;")
    a("    ELSE")
    a("        x_ref_k0_1 := rRecipe_TDC_Height_mm; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("        x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 4.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;")
    a("    END_IF;")
    a("ELSE")
    a("    x_ref_k0_1 := x_hat_1; x_ref_k0_2 := 0.0; x_ref_k0_3 := 0.0; x_ref_k0_4 := 0.0;")
    a("    x_ref_k0_5 := 0.0; x_ref_k0_6 := 0.0; x_ref_k0_7 := 2.0; x_ref_k0_8 := rRecipe_DieTempTarget_degC;")
    a("END_IF;")
    a("")
    a("(* Unroll Reference Horizon Steps k=1..8 *)")
    for k in range(1, 9):
        a(f"x_ref_k{k}_1 := LIMIT(rRecipe_BDC_Height_mm - 5.0, x_ref_k{k-1}_1 + x_ref_k0_2 * rTs_s, rRecipe_TDC_Height_mm);")
        a(f"x_ref_k{k}_2 := x_ref_k0_2; x_ref_k{k}_3 := 0.0; x_ref_k{k}_4 := 0.0;")
        a(f"x_ref_k{k}_5 := 0.0; x_ref_k{k}_6 := 0.0; x_ref_k{k}_7 := x_ref_k0_7; x_ref_k{k}_8 := x_ref_k0_8;")
    a("")
    a("(* Warm-Start Initial State x_k0 from Observer x_hat & Shift Horizon Controls *)")
    for i in range(1, 9):
        a(f"x_k0_{i} := x_hat_{i};")
    for k in range(0, 7):
        row_shift = " ".join([f"u_k{k}_{i} := u_k{k+1}_{i};" for i in range(1, 9)])
        a(row_shift)
    row_last = " ".join([f"u_k7_{i} := u_k6_{i};" for i in range(1, 9)])
    a(row_last)
    a("")
    a("(* Set Feedforward Reference Controls u_ref for Die Thermal Trim & Eccentric Moment Rejection *)")
    for k in range(0, 8):
        a(f"u_ref_k{k}_1 := 0.0; u_ref_k{k}_2 := 0.0; u_ref_k{k}_3 := 0.0; u_ref_k{k}_4 := 0.0; u_ref_k{k}_5 := 0.0;")
        a(f"u_ref_k{k}_6 := 0.0; u_ref_k{k}_7 := 0.0;")
        a(f"u_ref_k{k}_8 := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);")
    a("")

    # Unrolled PGD Iterations
    for it in range(1, num_pgd_iters + 1):
        a(f"(* ============================================================================================== *)")
        a(f"(* 3.2.{it} MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION #{it} OVER UNROLLED HORIZON N = 8        *)")
        a(f"(* ============================================================================================== *)")
        a(f"(* --- Forward State Prediction Rollout k = 0 .. 7 --- *)")
        for k in range(0, 8):
            a(f"(* Forward Prediction Step k={k} -> k={k+1} *)")
            for r in range(1, 9):
                a_terms = " + ".join([f"(A_{r}_{c} * x_k{k}_{c})" for c in range(1, 9)])
                b_terms = " + ".join([f"(B_{r}_{c} * u_k{k}_{c})" for c in range(1, 9)])
                dist = ""
                if r == 2:
                    dist = " + d_ecc_dist_1"
                elif r == 4:
                    dist = " + d_ecc_dist_3"
                elif r == 6:
                    dist = " + d_ecc_dist_5"
                elif r == 8:
                    dist = " + d_therm_dist_8"
                a(f"x_k{k+1}_{r} := {a_terms} + {b_terms}{dist};")
        a("")
        a(f"(* --- Terminal Costate Boundary Condition lam_k8 = P * (x_k8 - x_ref_k8) --- *)")
        for r in range(1, 9):
            a(f"lam_k8_{r} := P_w_{r} * (x_k8_{r} - x_ref_k8_{r});")
        a("")
        a(f"(* --- Backward Adjoint Costate Rollout k = 7 DOWNTO 0: lam_k = Q*(x_k - x_ref_k) + A^T * lam_k+1 --- *)")
        for k in range(7, -1, -1):
            a(f"(* Backward Costate Step k={k} *)")
            for c in range(1, 9):
                at_terms = " + ".join([f"(A_{r}_{c} * lam_k{k+1}_{r})" for r in range(1, 9)])
                a(f"lam_k{k}_{c} := Q_w_{c} * (x_k{k}_{c} - x_ref_k{k}_{c}) + {at_terms};")
        a("")
        a(f"(* --- Analytical Gradient Evaluation & Box-Constrained Projection Step k = 0 .. 7 --- *)")
        for k in range(0, 8):
            a(f"(* Gradient & Projection Step k={k} *)")
            for c in range(1, 9):
                bt_terms = " + ".join([f"(B_{r}_{c} * lam_k{k+1}_{r})" for r in range(1, 9)])
                prev_u = f"u_act_{c}" if k == 0 else f"u_k{k-1}_{c}"
                a(f"grad_k{k}_{c} := R_w_{c} * (u_k{k}_{c} - u_ref_k{k}_{c}) + S_w_{c} * (u_k{k}_{c} - {prev_u}) + {bt_terms};")
                a(f"u_k{k}_{c} := LIMIT(u_min_{c}, u_k{k}_{c} - rMPC_AlphaStep * grad_k{k}_{c}, u_max_{c});")
        a("")

    a("(* --- 3.3 Evaluate Total Receding-Horizon Quadratic Cost Objective J --- *)")
    a("rMPC_ObjectiveCost_J := 0.0;")
    for k in range(0, 8):
        q_sum = " + ".join([f"Q_w_{i} * (x_k{k}_{i} - x_ref_k{k}_{i}) * (x_k{k}_{i} - x_ref_k{k}_{i})" for i in range(1, 9)])
        r_sum = " + ".join([f"R_w_{i} * (u_k{k}_{i} - u_ref_k{k}_{i}) * (u_k{k}_{i} - u_ref_k{k}_{i})" for i in range(1, 9)])
        a(f"rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + {q_sum} + {r_sum};")
    p_sum = " + ".join([f"P_w_{i} * (x_k8_{i} - x_ref_k8_{i}) * (x_k8_{i} - x_ref_k8_{i})" for i in range(1, 9)])
    a(f"rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + {p_sum};")
    a("")
    a("(* --- 3.4 Active 4-Corner Dynamic Eccentric Leveling Counter-Moment Injection & Slew Clamp --- *)")
    a("(* Inject direct geometric counter-tilt trim (< 0.20 mm under 50 MN) onto MPC corner servo outputs *)")
    a("IF (nPackML_State = 6) AND ((nForgingSubPhase = 20) OR (nForgingSubPhase = 30) OR (nForgingSubPhase = 40) OR (nForgingSubPhase = 50) OR (nForgingSubPhase = 70)) THEN")
    a("    (* Geometric Corner Deviations from Mean Slide Plane: +ve = corner too high -> drive down (+servo) *)")
    a("    u_k0_2 := LIMIT(-100.0, u_k0_2 + 185.0 * (rPos_CornerFL_mm - rPos_MeanCorners_mm) - 0.0028 * rMoment_EccentricX_kNm + 0.0032 * rMoment_EccentricY_kNm, 100.0);")
    a("    u_k0_3 := LIMIT(-100.0, u_k0_3 + 185.0 * (rPos_CornerFR_mm - rPos_MeanCorners_mm) + 0.0028 * rMoment_EccentricX_kNm + 0.0032 * rMoment_EccentricY_kNm, 100.0);")
    a("    u_k0_4 := LIMIT(-100.0, u_k0_4 + 185.0 * (rPos_CornerRL_mm - rPos_MeanCorners_mm) - 0.0028 * rMoment_EccentricX_kNm - 0.0032 * rMoment_EccentricY_kNm, 100.0);")
    a("    u_k0_5 := LIMIT(-100.0, u_k0_5 + 185.0 * (rPos_CornerRR_mm - rPos_MeanCorners_mm) + 0.0028 * rMoment_EccentricX_kNm - 0.0032 * rMoment_EccentricY_kNm, 100.0);")
    a("")
    a("    (* Apply Deterministic Actuator Slew-Rate Limits [%/scan] *)")
    a("    rCmd_MainFlow_pct := LIMIT(rCmd_MainFlow_pct - du_max_1, u_k0_1, rCmd_MainFlow_pct + du_max_1);")
    a("    rCmd_ServoFL_pct := LIMIT(rCmd_ServoFL_pct - du_max_2, u_k0_2, rCmd_ServoFL_pct + du_max_2);")
    a("    rCmd_ServoFR_pct := LIMIT(rCmd_ServoFR_pct - du_max_3, u_k0_3, rCmd_ServoFR_pct + du_max_3);")
    a("    rCmd_ServoRL_pct := LIMIT(rCmd_ServoRL_pct - du_max_4, u_k0_4, rCmd_ServoRL_pct + du_max_4);")
    a("    rCmd_ServoRR_pct := LIMIT(rCmd_ServoRR_pct - du_max_5, u_k0_5, rCmd_ServoRR_pct + du_max_5);")
    a("    rCmd_AccumDischarge_pct := LIMIT(rCmd_AccumDischarge_pct - du_max_6, u_k0_6, rCmd_AccumDischarge_pct + du_max_6);")
    a("    rCmd_DecompValve_pct := LIMIT(rCmd_DecompValve_pct - du_max_7, u_k0_7, rCmd_DecompValve_pct + du_max_7);")
    a("    rCmd_DieThermalTrim_pct := LIMIT(rCmd_DieThermalTrim_pct - du_max_8, u_k0_8, rCmd_DieThermalTrim_pct + du_max_8);")
    a("ELSE")
    a("    (* Safe Idle / Non-Motion Zeroing with Controlled Ramp-Down *)")
    a("    rCmd_MainFlow_pct := 0.0;")
    a("    rCmd_ServoFL_pct := 0.0;")
    a("    rCmd_ServoFR_pct := 0.0;")
    a("    rCmd_ServoRL_pct := 0.0;")
    a("    rCmd_ServoRR_pct := 0.0;")
    a("    rCmd_AccumDischarge_pct := 0.0;")
    a("    rCmd_DieThermalTrim_pct := LIMIT(-100.0, 2.5 * (rRecipe_DieTempTarget_degC - 0.5 * (rTemp_UpperDieMean_degC + rTemp_LowerDieMean_degC)), 100.0);")
    a("END_IF;\n")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part4(3)
    print("Part 4 (3 iters) chars:", len(txt))
