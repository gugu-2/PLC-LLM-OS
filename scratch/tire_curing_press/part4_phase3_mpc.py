"""
Part 4: Phase 3 - Unrolled Receding-Horizon Model Predictive Control (N=8)
with Projected Gradient Descent (PGD), Adjoint Backpropagation, Terminal Cost
P Matrix, Actuator Slew-Rate Clamping, and Anti-Windup PID Fallback.
"""


def generate_part4_vars() -> str:
    lines = [
        "    (* --- Phase 3 MPC & Backup PID Scratch Variables --- *)",
        "    rMPC_StageCost_J                 : REAL := 0.0;         (* Horizon steps 1..7 stage cost [-] *)",
        "    rMPC_TermCost_J                  : REAL := 0.0;         (* Horizon step 8 terminal cost e8'Pe8 [-] *)",
        "    rMPC_DeltaU                      : REAL := 0.0;         (* Candidate actuator move delta [%] *)",
        "    rMPC_CandU                       : REAL := 0.0;         (* Candidate actuator command [%] *)",
        "    rMPC_ClampRaw                    : REAL := 0.0;         (* Slew-clamped MPC output [%] *)",
        "    rPID_Err                         : REAL := 0.0;         (* Backup PID instantaneous error [-] *)",
        "    rPID_Deriv                       : REAL := 0.0;         (* Backup PID filtered derivative [-] *)",
        "    rPID_Out                         : REAL := 0.0;         (* Backup PID unsaturated output [%] *)",
        "    rMPC_Out_Clamp_pct               : REAL := 0.0;         (* MPC optimal hydraulic clamp command [%] *)",
        "    rMPC_Out_PressA_pct              : REAL := 0.0;         (* MPC optimal Cavity A pressurize cmd [%] *)",
        "    rMPC_Out_ExhaustA_pct            : REAL := 0.0;         (* MPC optimal Cavity A exhaust/drain [%] *)",
        "    rMPC_Out_PressB_pct              : REAL := 0.0;         (* MPC optimal Cavity B pressurize cmd [%] *)",
        "    rMPC_Out_ExhaustB_pct            : REAL := 0.0;         (* MPC optimal Cavity B exhaust/drain [%] *)",
        "    rMPC_Out_PlatenHeat_pct          : REAL := 0.0;         (* MPC optimal platen heating duty [%] *)",
    ]
    return "\n".join(lines)


def _unroll_forward_step(k: int, prev_x: str, curr_x: str, curr_u: str, curr_e: str) -> list:
    lines = []
    a = lines.append
    a(f"    (* Horizon Step k = {k}: State Forward Propagation {curr_x} = A*{prev_x} + B*{curr_u} *)")
    for row in range(1, 9):
        a_terms = " + ".join([f"A_mat[{row},{c}] * {prev_x}[{c}]" for c in range(1, 9)])
        b_terms = " + ".join([f"B_mat[{row},{m}] * {curr_u}[{m}]" for m in range(1, 7)])
        a(f"    {curr_x}[{row}] := ({a_terms}) + ({b_terms});")
        a(f"    {curr_e}[{row}] := {curr_x}[{row}] - x_ref[{row}];")
    a("")
    return lines


def _unroll_adjoint_step(k: int, err_vec: str, lam_next: str, lam_curr: str, grad_u: str, u_curr: str, u_prev_hor: str) -> list:
    lines = []
    a = lines.append
    a(f"    (* Adjoint Co-State Sweep Step k = {k}: {lam_curr} = Q*{err_vec} + A^T * {lam_next} *)")
    for col in range(1, 9):
        at_terms = " + ".join([f"A_mat[{row},{col}] * {lam_next}[{row}]" for row in range(1, 9)])
        a(f"    {lam_curr}[{col}] := Q_diag[{col}] * {err_vec}[{col}] + ({at_terms});")
    a(f"    (* Control Gradient & Projected Gradient Descent (PGD) Update Step k = {k} *)")
    for m in range(1, 7):
        bt_terms = " + ".join([f"B_mat[{row},{m}] * {lam_next}[{row}]" for row in range(1, 9)])
        a(f"    {grad_u}[{m}] := R_diag[{m}] * ({u_curr}[{m}] - {u_prev_hor}[{m}]) + ({bt_terms});")
        a(f"    rMPC_CandU := {u_curr}[{m}] - rMPC_StepAlpha * {grad_u}[{m}];")
        a(f"    rMPC_CandU := LIMIT(u_min[{m}], rMPC_CandU, u_max[{m}]);")
        a(f"    rMPC_DeltaU := LIMIT(-du_max[{m}], rMPC_CandU - {u_prev_hor}[{m}], du_max[{m}]);")
        a(f"    {u_curr}[{m}] := LIMIT(u_min[{m}], {u_prev_hor}[{m}] + rMPC_DeltaU, u_max[{m}]);")
    a("")
    return lines


def generate_part4_body() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD         *)")
    a("(*          AND ACTUATOR SLEW-RATE / BOX CONSTRAINTS                            *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 3.1 Build Dynamic Target Reference Vector x_ref[1..8] from Cure Step --- *)")
    a("IF (iPackML_State = 6) THEN")
    a("    CASE iCure_SubStep OF")
    a("        1, 2: (* Green Tire Load & Low-Pressure Shaping Steam *)")
    a("            x_ref[1] := 0.25;")
    a("            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 128.0; x_ref[4] := 45.0;")
    a("            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 128.0; x_ref[7] := 45.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("        3, 4: (* Segmented Mold Squeeze & Dome Bayonet Lock *)")
    a("            x_ref[1] := 4.50;")
    a("            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 135.0; x_ref[4] := 65.0;")
    a("            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 135.0; x_ref[7] := 65.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("        5, 6: (* 12,000 kN Clamp Force Build & Bead-Pinch Leak Test *)")
    a("            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;")
    a("            x_ref[2] := rRecipe_ShapePress_bar;  x_ref[3] := 142.0; x_ref[4] := 85.0;")
    a("            x_ref[5] := rRecipe_ShapePress_bar;  x_ref[6] := 142.0; x_ref[7] := 85.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("        7, 8: (* Saturated Steam Purge & HP Steam Cure Ramp *)")
    a("            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;")
    a("            x_ref[2] := rRecipe_SteamCurePress_bar; x_ref[3] := rRecipe_SteamCureTemp_degC; x_ref[4] := 168.0;")
    a("            x_ref[5] := rRecipe_SteamCurePress_bar; x_ref[6] := rRecipe_SteamCureTemp_degC; x_ref[7] := 168.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("        9, 10, 11: (* 24-bar High-Pressure Nitrogen Isobaric Vulcanization *)")
    a("            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;")
    a("            x_ref[2] := rRecipe_N2CurePress_bar; x_ref[3] := rRecipe_N2CureTemp_degC; x_ref[4] := 178.0;")
    a("            x_ref[5] := rRecipe_N2CurePress_bar; x_ref[6] := rRecipe_N2CureTemp_degC; x_ref[7] := 178.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("        12, 13: (* Nitrogen Recovery Blowdown & Vacuum Stripping *)")
    a("            x_ref[1] := rRecipe_TargetClampForce_kN * 0.001;")
    a("            x_ref[2] := -0.60; x_ref[3] := 110.0; x_ref[4] := 172.0;")
    a("            x_ref[5] := -0.60; x_ref[6] := 110.0; x_ref[7] := 172.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("    ELSE (* Decompression, Dome Open & Unload *)")
    a("            x_ref[1] := 0.0;")
    a("            x_ref[2] := 0.0; x_ref[3] := 105.0; x_ref[4] := 155.0;")
    a("            x_ref[5] := 0.0; x_ref[6] := 105.0; x_ref[7] := 155.0;")
    a("            x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("    END_CASE;")
    a("ELSE")
    a("    x_ref[1] := 0.0;")
    a("    x_ref[2] := 0.0; x_ref[3] := 120.0; x_ref[4] := 40.0;")
    a("    x_ref[5] := 0.0; x_ref[6] := 120.0; x_ref[7] := 40.0;")
    a("    x_ref[8] := rRecipe_PlatenTempSP_degC;")
    a("END_IF;")
    a("")
    a("(* --- 3.2 Warm-Start Horizon Control Trajectory U_hor1..8 via Shift --- *)")
    for m in range(1, 7):
        a(f"U_hor1[{m}] := U_hor2[{m}]; U_hor2[{m}] := U_hor3[{m}]; U_hor3[{m}] := U_hor4[{m}];")
        a(f"U_hor4[{m}] := U_hor5[{m}]; U_hor5[{m}] := U_hor6[{m}]; U_hor6[{m}] := U_hor7[{m}];")
        a(f"U_hor7[{m}] := U_hor8[{m}];")
    a("")
    a("(* --- 3.3 PGD Optimization Pass 1: Unrolled N=8 Forward & Adjoint Backward Sweep --- *)")
    lines.extend(_unroll_forward_step(1, "x_hat", "X_hor1", "U_hor1", "E_hor1"))
    lines.extend(_unroll_forward_step(2, "X_hor1", "X_hor2", "U_hor2", "E_hor2"))
    lines.extend(_unroll_forward_step(3, "X_hor2", "X_hor3", "U_hor3", "E_hor3"))
    lines.extend(_unroll_forward_step(4, "X_hor3", "X_hor4", "U_hor4", "E_hor4"))
    lines.extend(_unroll_forward_step(5, "X_hor4", "X_hor5", "U_hor5", "E_hor5"))
    lines.extend(_unroll_forward_step(6, "X_hor5", "X_hor6", "U_hor6", "E_hor6"))
    lines.extend(_unroll_forward_step(7, "X_hor6", "X_hor7", "U_hor7", "E_hor7"))
    lines.extend(_unroll_forward_step(8, "X_hor7", "X_hor8", "U_hor8", "E_hor8"))

    a("(* Terminal Adjoint Co-State Lam8 = P_term * E_hor8 (Explicit 8x8 Product) *)")
    for row in range(1, 9):
        p_terms = " + ".join([f"P_term[{row},{col}] * E_hor8[{col}]" for col in range(1, 9)])
        a(f"Lam8[{row}] := {p_terms};")
    a("")

    lines.extend(_unroll_adjoint_step(8, "E_hor8", "Lam8", "Lam8", "GradU8", "U_hor8", "U_hor7"))
    lines.extend(_unroll_adjoint_step(7, "E_hor7", "Lam8", "Lam7", "GradU7", "U_hor7", "U_hor6"))
    lines.extend(_unroll_adjoint_step(6, "E_hor6", "Lam7", "Lam6", "GradU6", "U_hor6", "U_hor5"))
    lines.extend(_unroll_adjoint_step(5, "E_hor5", "Lam6", "Lam5", "GradU5", "U_hor5", "U_hor4"))
    lines.extend(_unroll_adjoint_step(4, "E_hor4", "Lam5", "Lam4", "GradU4", "U_hor4", "U_hor3"))
    lines.extend(_unroll_adjoint_step(3, "E_hor3", "Lam4", "Lam3", "GradU3", "U_hor3", "U_hor2"))
    lines.extend(_unroll_adjoint_step(2, "E_hor2", "Lam3", "Lam2", "GradU2", "U_hor2", "U_hor1"))
    lines.extend(_unroll_adjoint_step(1, "E_hor1", "Lam2", "Lam1", "GradU1", "U_hor1", "u_prev"))

    a("(* --- 3.4 PGD Optimization Pass 2: Second Refinement Sweep Across N=8 Horizon --- *)")
    lines.extend(_unroll_forward_step(1, "x_hat", "X_hor1", "U_hor1", "E_hor1"))
    lines.extend(_unroll_forward_step(2, "X_hor1", "X_hor2", "U_hor2", "E_hor2"))
    lines.extend(_unroll_forward_step(3, "X_hor2", "X_hor3", "U_hor3", "E_hor3"))
    lines.extend(_unroll_forward_step(4, "X_hor3", "X_hor4", "U_hor4", "E_hor4"))
    lines.extend(_unroll_forward_step(5, "X_hor4", "X_hor5", "U_hor5", "E_hor5"))
    lines.extend(_unroll_forward_step(6, "X_hor5", "X_hor6", "U_hor6", "E_hor6"))
    lines.extend(_unroll_forward_step(7, "X_hor6", "X_hor7", "U_hor7", "E_hor7"))
    lines.extend(_unroll_forward_step(8, "X_hor7", "X_hor8", "U_hor8", "E_hor8"))

    a("(* Terminal Adjoint Co-State Pass 2 *)")
    for row in range(1, 9):
        p_terms = " + ".join([f"P_term[{row},{col}] * E_hor8[{col}]" for col in range(1, 9)])
        a(f"Lam8[{row}] := {p_terms};")
    a("")

    lines.extend(_unroll_adjoint_step(8, "E_hor8", "Lam8", "Lam8", "GradU8", "U_hor8", "U_hor7"))
    lines.extend(_unroll_adjoint_step(7, "E_hor7", "Lam8", "Lam7", "GradU7", "U_hor7", "U_hor6"))
    lines.extend(_unroll_adjoint_step(6, "E_hor6", "Lam7", "Lam6", "GradU6", "U_hor6", "U_hor5"))
    lines.extend(_unroll_adjoint_step(5, "E_hor5", "Lam6", "Lam5", "GradU5", "U_hor5", "U_hor4"))
    lines.extend(_unroll_adjoint_step(4, "E_hor4", "Lam5", "Lam4", "GradU4", "U_hor4", "U_hor3"))
    lines.extend(_unroll_adjoint_step(3, "E_hor3", "Lam4", "Lam3", "GradU3", "U_hor3", "U_hor2"))
    lines.extend(_unroll_adjoint_step(2, "E_hor2", "Lam3", "Lam2", "GradU2", "U_hor2", "U_hor1"))
    lines.extend(_unroll_adjoint_step(1, "E_hor1", "Lam2", "Lam1", "GradU1", "U_hor1", "u_prev"))

    a("(* --- 3.4B PGD Optimization Pass 3: Final Convergence Sweep Across N=8 Horizon --- *)")
    lines.extend(_unroll_forward_step(1, "x_hat", "X_hor1", "U_hor1", "E_hor1"))
    lines.extend(_unroll_forward_step(2, "X_hor1", "X_hor2", "U_hor2", "E_hor2"))
    lines.extend(_unroll_forward_step(3, "X_hor2", "X_hor3", "U_hor3", "E_hor3"))
    lines.extend(_unroll_forward_step(4, "X_hor3", "X_hor4", "U_hor4", "E_hor4"))
    lines.extend(_unroll_forward_step(5, "X_hor4", "X_hor5", "U_hor5", "E_hor5"))
    lines.extend(_unroll_forward_step(6, "X_hor5", "X_hor6", "U_hor6", "E_hor6"))
    lines.extend(_unroll_forward_step(7, "X_hor6", "X_hor7", "U_hor7", "E_hor7"))
    lines.extend(_unroll_forward_step(8, "X_hor7", "X_hor8", "U_hor8", "E_hor8"))

    a("(* Terminal Adjoint Co-State Pass 3 *)")
    for row in range(1, 9):
        p_terms = " + ".join([f"P_term[{row},{col}] * E_hor8[{col}]" for col in range(1, 9)])
        a(f"Lam8[{row}] := {p_terms};")
    a("")

    lines.extend(_unroll_adjoint_step(8, "E_hor8", "Lam8", "Lam8", "GradU8", "U_hor8", "U_hor7"))
    lines.extend(_unroll_adjoint_step(7, "E_hor7", "Lam8", "Lam7", "GradU7", "U_hor7", "U_hor6"))
    lines.extend(_unroll_adjoint_step(6, "E_hor6", "Lam7", "Lam6", "GradU6", "U_hor6", "U_hor5"))
    lines.extend(_unroll_adjoint_step(5, "E_hor5", "Lam6", "Lam5", "GradU5", "U_hor5", "U_hor4"))
    lines.extend(_unroll_adjoint_step(4, "E_hor4", "Lam5", "Lam4", "GradU4", "U_hor4", "U_hor3"))
    lines.extend(_unroll_adjoint_step(3, "E_hor3", "Lam4", "Lam3", "GradU3", "U_hor3", "U_hor2"))
    lines.extend(_unroll_adjoint_step(2, "E_hor2", "Lam3", "Lam2", "GradU2", "U_hor2", "U_hor1"))
    lines.extend(_unroll_adjoint_step(1, "E_hor1", "Lam2", "Lam1", "GradU1", "U_hor1", "u_prev"))

    a("(* --- 3.5 Explicit Quadratic Horizon Cost Evaluation J = J_stage + e8'*P*e8 --- *)")
    a("rMPC_StageCost_J := 0.0;")
    for step in range(1, 8):
        q_sum = " + ".join([f"Q_diag[{s}] * E_hor{step}[{s}] * E_hor{step}[{s}]" for s in range(1, 9)])
        if step == 1:
            r_sum = " + ".join([f"R_diag[{m}] * (U_hor1[{m}] - u_prev[{m}]) * (U_hor1[{m}] - u_prev[{m}])" for m in range(1, 7)])
        else:
            r_sum = " + ".join([f"R_diag[{m}] * (U_hor{step}[{m}] - U_hor{step-1}[{m}]) * (U_hor{step}[{m}] - U_hor{step-1}[{m}])" for m in range(1, 7)])
        a(f"rMPC_StageCost_J := rMPC_StageCost_J + ({q_sum}) + ({r_sum});")
    a("")
    a("(* Explicit Terminal Cost J_term = E_hor8^T * P_term * E_hor8 *)")
    a("rMPC_TermCost_J := 0.0;")
    for r in range(1, 9):
        row_sum = " + ".join([f"P_term[{r},{c}] * E_hor8[{c}]" for c in range(1, 9)])
        a(f"rMPC_TermCost_J := rMPC_TermCost_J + E_hor8[{r}] * ({row_sum});")
    a("")
    a("rMPC_ClampSlack_MN := MAX(x_hat[1] - 12.60, 0.0);")
    a("rMPC_TotalCost_J := rMPC_StageCost_J + rMPC_TermCost_J + 1500.0 * rMPC_ClampSlack_MN * rMPC_ClampSlack_MN;")
    a("")
    a("(* --- 3.6 Enforce Final Slew-Rate Clamping & Soft Constraint Clamp Protection --- *)")
    a("rMPC_SlewLimitedFlag := FALSE;")
    a("IF ABS(U_hor1[1] - u_prev[1]) >= (du_max[1] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;")
    a("IF ABS(U_hor1[2] - u_prev[2]) >= (du_max[2] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;")
    a("IF ABS(U_hor1[4] - u_prev[4]) >= (du_max[4] * 0.99) THEN rMPC_SlewLimitedFlag := TRUE; END_IF;")
    a("")
    a("rMPC_Out_Clamp_pct      := LIMIT(0.0, U_hor1[1] - 25.0 * rMPC_ClampSlack_MN, 100.0);")
    a("rMPC_Out_PressA_pct     := LIMIT(0.0, U_hor1[2], 100.0);")
    a("rMPC_Out_ExhaustA_pct   := LIMIT(0.0, U_hor1[3], 100.0);")
    a("rMPC_Out_PressB_pct     := LIMIT(0.0, U_hor1[4], 100.0);")
    a("rMPC_Out_ExhaustB_pct   := LIMIT(0.0, U_hor1[5], 100.0);")
    a("rMPC_Out_PlatenHeat_pct := LIMIT(0.0, U_hor1[6], 100.0);")
    a("")
    a("(* --- 3.7 Anti-Windup Decoupled PID Backup Regulators (Bumpless Tracking) --- *)")
    a("(* Clamp Force PID [kN] *)")
    a("rPID_Err := (x_ref[1] * 1000.0) - rVoted_ClampForce_kN;")
    a("rPID_Deriv := (rPID_Err - rPID_Clamp_PrevErr) / rDt_s;")
    a("rPID_Clamp_PrevErr := rPID_Err;")
    a("IF bCmd_AutoMPC_Enable THEN")
    a("    rPID_Clamp_Int := LIMIT(-20.0, rMPC_Out_Clamp_pct - 0.015 * rPID_Err, 100.0);")
    a("ELSE")
    a("    rPID_Out := 0.015 * rPID_Err + rPID_Clamp_Int + 0.0008 * rPID_Deriv;")
    a("    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN")
    a("        rPID_Clamp_Int := LIMIT(-20.0, rPID_Clamp_Int + 0.004 * rPID_Err * rDt_s, 100.0);")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("(* Cavity A Bladder Pressure PID [bar] *)")
    a("rPID_Err := x_ref[2] - rVoted_BladderPressA_bar;")
    a("rPID_Deriv := (rPID_Err - rPID_PressA_PrevErr) / rDt_s;")
    a("rPID_PressA_PrevErr := rPID_Err;")
    a("IF bCmd_AutoMPC_Enable THEN")
    a("    rPID_PressA_Int := LIMIT(-20.0, rMPC_Out_PressA_pct - 6.5 * rPID_Err, 100.0);")
    a("ELSE")
    a("    rPID_Out := 6.5 * rPID_Err + rPID_PressA_Int + 0.25 * rPID_Deriv;")
    a("    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN")
    a("        rPID_PressA_Int := LIMIT(-20.0, rPID_PressA_Int + 1.8 * rPID_Err * rDt_s, 100.0);")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("(* Cavity B Bladder Pressure PID [bar] *)")
    a("rPID_Err := x_ref[5] - rVoted_BladderPressB_bar;")
    a("rPID_Deriv := (rPID_Err - rPID_PressB_PrevErr) / rDt_s;")
    a("rPID_PressB_PrevErr := rPID_Err;")
    a("IF bCmd_AutoMPC_Enable THEN")
    a("    rPID_PressB_Int := LIMIT(-20.0, rMPC_Out_PressB_pct - 6.5 * rPID_Err, 100.0);")
    a("ELSE")
    a("    rPID_Out := 6.5 * rPID_Err + rPID_PressB_Int + 0.25 * rPID_Deriv;")
    a("    IF (rPID_Out >= 0.0) AND (rPID_Out <= 100.0) THEN")
    a("        rPID_PressB_Int := LIMIT(-20.0, rPID_PressB_Int + 1.8 * rPID_Err * rDt_s, 100.0);")
    a("    END_IF;")
    a("END_IF;")
    a("")
    return "\n".join(lines)
