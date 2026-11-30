#!/usr/bin/env python3
"""
p4_mpc.py - Phase 3 Generator for FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff
Generates:
- Receding-Horizon Model Predictive Control (N=8 Unrolled PGD, 4 iterations per scan)
- Actuator Slew Limits and Box Constraints
- 128-Zone Segmented Air-Ring 2-Sigma Gauge Profile Control with Rotary Phase Decoupling
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC (N=8 UNROLLED PGD) & 128-ZONE 2-SIGMA AIR-RING PROFILE CONTROL        *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    lines.append("(* --- 3.1 Receding-Horizon MPC Supervisory Optimization (Horizon N = 8) --- *)")
    lines.append("IF (PackML_State = 6) AND Cmd_MPC_Enable AND (NOT SIS_SafeStop_Active) THEN")
    lines.append("    (* Warm-start horizon u_hor[0..7] by receding time-shift of previous optimal trajectory *)")
    for h in range(7):
        for c in range(1, 7):
            lines.append(f"    MPC_u_hor[{h},{c}] := MPC_u_hor[{h+1},{c}];")
    for c in range(1, 7):
        lines.append(f"    MPC_u_hor[7,{c}] := MPC_u_hor[6,{c}];")
    lines.append("")
    lines.append("    (* Anchor initial horizon state x_hor[0, 1..8] to Luenberger observer estimate SS_x[1..8] *)")
    for i in range(1, 9):
        lines.append(f"    MPC_x_hor[0,{i}] := SS_x[{i}];")
    lines.append("")
    lines.append("    (* Execute 4 Deterministic Projected Gradient Descent (PGD) Iterations per 20 ms Scan *)")
    lines.append("    FOR m := 1 TO 4 DO")
    lines.append("        MPC_Cost_J := 0.0;")
    lines.append("")
    lines.append("        (* A. Explicitly Unrolled Forward Trajectory Propagation Across Horizon h = 0..7 *)")
    for h in range(8):
        lines.append(f"        (* Horizon Step h = {h} -> {h+1} *)")
        for r in range(1, 9):
            a_terms = " + ".join([f"(SS_A[{r},{j}] * MPC_x_hor[{h},{j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(SS_B[{r},{c}] * MPC_u_hor[{h},{c}])" for c in range(1, 7)])
            lines.append(f"        MPC_x_hor[{h+1},{r}] := {a_terms} + {b_terms};")
        # Stage cost accumulation
        q_terms = " + ".join([f"(MPC_Q[{i}] * (MPC_x_hor[{h},{i}] - MPC_x_ref[{i}]) * (MPC_x_hor[{h},{i}] - MPC_x_ref[{i}]))" for i in range(1, 9)])
        r_terms = " + ".join([f"(MPC_R[{c}] * MPC_u_hor[{h},{c}] * MPC_u_hor[{h},{c}])" for c in range(1, 7)])
        if h == 0:
            s_terms = " + ".join([f"(MPC_S[{c}] * (MPC_u_hor[0,{c}] - MPC_u_prev[{c}]) * (MPC_u_hor[0,{c}] - MPC_u_prev[{c}]))" for c in range(1, 7)])
        else:
            s_terms = " + ".join([f"(MPC_S[{c}] * (MPC_u_hor[{h},{c}] - MPC_u_hor[{h-1},{c}]) * (MPC_u_hor[{h},{c}] - MPC_u_hor[{h-1},{c}]))" for c in range(1, 7)])
        lines.append(f"        MPC_Cost_J := MPC_Cost_J + {q_terms} + {r_terms} + {s_terms};")
        lines.append("")

    lines.append("        (* B. Terminal Horizon Cost (h = 8) & Terminal Adjoint Co-State Initialization *)")
    p_terms = " + ".join([f"(MPC_P[{i}] * (MPC_x_hor[8,{i}] - MPC_x_ref[{i}]) * (MPC_x_hor[8,{i}] - MPC_x_ref[{i}]))" for i in range(1, 9)])
    lines.append(f"        MPC_Cost_J := MPC_Cost_J + {p_terms};")
    for i in range(1, 9):
        lines.append(f"        MPC_lam_hor[8,{i}] := 2.0 * MPC_P[{i}] * (MPC_x_hor[8,{i}] - MPC_x_ref[{i}]);")
    lines.append("")

    lines.append("        (* C. Explicitly Unrolled Backward Adjoint Co-State Sweep (h = 7 down to 0) *)")
    for h in range(7, -1, -1):
        lines.append(f"        (* Backward Adjoint Step h = {h} *)")
        for c in range(1, 7):
            bt_lam = " + ".join([f"(SS_B[{r},{c}] * MPC_lam_hor[{h+1},{r}])" for r in range(1, 9)])
            if h == 0:
                slew_grad = f"2.0 * MPC_S[{c}] * (MPC_u_hor[0,{c}] - MPC_u_prev[{c}]) - 2.0 * MPC_S[{c}] * (MPC_u_hor[1,{c}] - MPC_u_hor[0,{c}])"
            elif h == 7:
                slew_grad = f"2.0 * MPC_S[{c}] * (MPC_u_hor[7,{c}] - MPC_u_hor[6,{c}])"
            else:
                slew_grad = f"2.0 * MPC_S[{c}] * (MPC_u_hor[{h},{c}] - MPC_u_hor[{h-1},{c}]) - 2.0 * MPC_S[{c}] * (MPC_u_hor[{h+1},{c}] - MPC_u_hor[{h},{c}])"
            lines.append(f"        MPC_grad_u[{h},{c}] := (2.0 * MPC_R[{c}] * MPC_u_hor[{h},{c}]) + {slew_grad} + {bt_lam};")
        if h > 0:
            for j in range(1, 9):
                at_lam = " + ".join([f"(SS_A[{r},{j}] * MPC_lam_hor[{h+1},{r}])" for r in range(1, 9)])
                lines.append(f"        MPC_lam_hor[{h},{j}] := (2.0 * MPC_Q[{j}] * (MPC_x_hor[{h},{j}] - MPC_x_ref[{j}])) + {at_lam};")
        lines.append("")

    lines.append("        (* D. Projected Gradient Descent Update with Box & Slew-Rate Constraints *)")
    for h in range(8):
        for c in range(1, 7):
            lines.append(f"        MPC_u_hor[{h},{c}] := MPC_u_hor[{h},{c}] - (MPC_StepAlpha * MPC_grad_u[{h},{c}]);")
            lines.append(f"        IF MPC_u_hor[{h},{c}] < MPC_u_min[{c}] THEN")
            lines.append(f"            MPC_u_hor[{h},{c}] := MPC_u_min[{c}];")
            lines.append(f"        ELSIF MPC_u_hor[{h},{c}] > MPC_u_max[{c}] THEN")
            lines.append(f"            MPC_u_hor[{h},{c}] := MPC_u_max[{c}];")
            lines.append(f"        END_IF;")
            if h == 0:
                lines.append(f"        IF (MPC_u_hor[0,{c}] - MPC_u_prev[{c}]) > MPC_du_max[{c}] THEN")
                lines.append(f"            MPC_u_hor[0,{c}] := MPC_u_prev[{c}] + MPC_du_max[{c}];")
                lines.append(f"        ELSIF (MPC_u_hor[0,{c}] - MPC_u_prev[{c}]) < (-MPC_du_max[{c}]) THEN")
                lines.append(f"            MPC_u_hor[0,{c}] := MPC_u_prev[{c}] - MPC_du_max[{c}];")
                lines.append(f"        END_IF;")
            else:
                lines.append(f"        IF (MPC_u_hor[{h},{c}] - MPC_u_hor[{h-1},{c}]) > MPC_du_max[{c}] THEN")
                lines.append(f"            MPC_u_hor[{h},{c}] := MPC_u_hor[{h-1},{c}] + MPC_du_max[{c}];")
                lines.append(f"        ELSIF (MPC_u_hor[{h},{c}] - MPC_u_hor[{h-1},{c}]) < (-MPC_du_max[{c}]) THEN")
                lines.append(f"            MPC_u_hor[{h},{c}] := MPC_u_hor[{h-1},{c}] - MPC_du_max[{c}];")
                lines.append(f"        END_IF;")
    lines.append("        MPC_ActiveIter := m;")
    lines.append("    END_FOR;")
    lines.append("")
    lines.append("    (* Apply First Control Move u_hor[0, 1..6] with Bumpless Latch *)")
    for c in range(1, 7):
        lines.append(f"    SS_u[{c}] := MPC_u_hor[0,{c}];")
        lines.append(f"    MPC_u_prev[{c}] := SS_u[{c}];")
    lines.append("ELSE")
    lines.append("    (* MPC Disabled or Not in EXECUTE: Smooth Bumpless Zero Decay *)")
    lines.append("    MPC_ActiveIter := 0;")
    for c in range(1, 7):
        lines.append(f"    SS_u[{c}] := SS_u[{c}] * EXP(-dt_s / 1.5);")
        lines.append(f"    MPC_u_prev[{c}] := SS_u[{c}];")
    for h in range(8):
        for c in range(1, 7):
            lines.append(f"    MPC_u_hor[{h},{c}] := SS_u[{c}];")
    lines.append("END_IF;")
    lines.append("")

    # ==================== 128-ZONE 2-SIGMA GAUGE PROFILE CONTROLLER ====================
    lines.append("(* --- 3.2 Dual-Lip Air Ring 128-Zone Segmented Thermal Profile Controller (2-Sigma Gauge Control) --- *)")
    lines.append("(* Compute integer phase offset between reversing oscillating haul-off and stationary 128-sector air ring *)")
    lines.append("Prof_PhaseOffset_idx := REAL_TO_INT((HaulOff_OscAngle_FB_deg / 360.0) * 128.0) MOD 128;")
    lines.append("IF Prof_PhaseOffset_idx < 0 THEN")
    lines.append("    Prof_PhaseOffset_idx := Prof_PhaseOffset_idx + 128;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* De-rotate capacitive scanner measurements back to stationary 128 die-lip heater coordinates *)")
    lines.append("FOR k := 1 TO 128 DO")
    lines.append("    j := ((k - 1 + Prof_PhaseOffset_idx) MOD 128) + 1;")
    lines.append("    IF GaugeScan_SectorThick_um[j] > 1.0 THEN")
    lines.append("        Prof_AlignedThick_um[k] := (0.85 * Prof_AlignedThick_um[k]) + (0.15 * GaugeScan_SectorThick_um[j]);")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")
    lines.append("(* Circular 5-Tap Spatial FIR Filter & Circumferential Mean / 2-Sigma Statistical Evaluation *)")
    lines.append("Prof_MeanThickness_um := 0.0;")
    lines.append("FOR k := 1 TO 128 DO")
    lines.append("    (* Circular indices for k-2, k-1, k, k+1, k+2 *)")
    lines.append("    i := ((k - 3 + 128) MOD 128) + 1;")
    lines.append("    j := ((k - 2 + 128) MOD 128) + 1;")
    lines.append("    m := (k MOD 128) + 1;")
    lines.append("    Prof_SmoothedThick_um[k] :=")
    lines.append("        (0.10 * Prof_AlignedThick_um[i]) +")
    lines.append("        (0.20 * Prof_AlignedThick_um[j]) +")
    lines.append("        (0.40 * Prof_AlignedThick_um[k]) +")
    lines.append("        (0.20 * Prof_AlignedThick_um[m]) +")
    lines.append("        (0.10 * Prof_AlignedThick_um[((k + 1) MOD 128) + 1]);")
    lines.append("    Prof_MeanThickness_um := Prof_MeanThickness_um + Prof_SmoothedThick_um[k];")
    lines.append("END_FOR;")
    lines.append("Prof_MeanThickness_um := Prof_MeanThickness_um / 128.0;")
    lines.append("")
    lines.append("Prof_Variance_um2 := 0.0;")
    lines.append("FOR k := 1 TO 128 DO")
    lines.append("    Prof_Error_um[k] := Prof_SmoothedThick_um[k] - Prof_MeanThickness_um;")
    lines.append("    Prof_Variance_um2 := Prof_Variance_um2 + (Prof_Error_um[k] * Prof_Error_um[k]);")
    lines.append("END_FOR;")
    lines.append("Prof_Variance_um2 := Prof_Variance_um2 / 128.0;")
    lines.append("Prof_StdDev_um := SQRT(MAX(0.0, Prof_Variance_um2));")
    lines.append("Obs_TwoSigmaGauge_um := 2.0 * Prof_StdDev_um;")
    lines.append("IF Prof_MeanThickness_um > 1.0 THEN")
    lines.append("    Obs_TwoSigmaGauge_pct := 100.0 * (Obs_TwoSigmaGauge_um / Prof_MeanThickness_um);")
    lines.append("ELSE")
    lines.append("    Obs_TwoSigmaGauge_pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Closed-Loop 128-Zone Thermal Air-Lip / Die-Lip Actuation (Thick Spot -> Raise Local Temp -> Lower Viscosity -> Thin Film) *)")
    lines.append("IF (PackML_State = 6) AND Cmd_GaugeProfile_Enable AND (NOT SIS_SafeStop_Active) THEN")
    lines.append("    Prof_MeanRawCmd_pct := 0.0;")
    lines.append("    FOR k := 1 TO 128 DO")
    lines.append("        (* Positive Prof_Error_um means sector is thicker than mean -> increase heater duty [%] *)")
    lines.append("        IF ABS(Prof_Error_um[k]) > 0.25 THEN")
    lines.append("            Prof_Integ_pct[k] := Prof_Integ_pct[k] + (0.45 * Prof_Error_um[k] * dt_s);")
    lines.append("        END_IF;")
    lines.append("        IF Prof_Integ_pct[k] < 10.0 THEN")
    lines.append("            Prof_Integ_pct[k] := 10.0;")
    lines.append("        ELSIF Prof_Integ_pct[k] > 90.0 THEN")
    lines.append("            Prof_Integ_pct[k] := 90.0;")
    lines.append("        END_IF;")
    lines.append("        Prof_RawCmd_pct[k] := Prof_Integ_pct[k] + (4.20 * Prof_Error_um[k]);")
    lines.append("        Prof_MeanRawCmd_pct := Prof_MeanRawCmd_pct + Prof_RawCmd_pct[k];")
    lines.append("    END_FOR;")
    lines.append("    Prof_MeanRawCmd_pct := Prof_MeanRawCmd_pct / 128.0;")
    lines.append("")
    lines.append("    (* Zero-Mean Decoupling Projection: Re-center mean heater duty at 50.0 [%] to preserve bulk melt temperature *)")
    lines.append("    FOR k := 1 TO 128 DO")
    lines.append("        AirRing_SegHeater_Cmd[k] := 50.0 + (Prof_RawCmd_pct[k] - Prof_MeanRawCmd_pct);")
    lines.append("        IF AirRing_SegHeater_Cmd[k] < 0.0 THEN")
    lines.append("            AirRing_SegHeater_Cmd[k] := 0.0;")
    lines.append("        ELSIF AirRing_SegHeater_Cmd[k] > 100.0 THEN")
    lines.append("            AirRing_SegHeater_Cmd[k] := 100.0;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("ELSE")
    lines.append("    FOR k := 1 TO 128 DO")
    lines.append("        IF SIS_SafeStop_Active THEN")
    lines.append("            AirRing_SegHeater_Cmd[k] := 0.0;")
    lines.append("            Prof_Integ_pct[k] := 50.0;")
    lines.append("        ELSE")
    lines.append("            AirRing_SegHeater_Cmd[k] := 50.0;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p4_mpc()
    print(f"Generated p4_mpc length: {len(content):,} characters")
