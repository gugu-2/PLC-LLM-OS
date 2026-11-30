"""
Part 3: Phase 2 - First-Principles 8x8 Discrete State-Space Observer +
Saturated Steam Thermodynamics + 16-Node Non-Isothermal Arrhenius-Isayev
Rubber Vulcanization Cure & Equivalent Cure Units (ECU / t90) Observer.
"""


def generate_part3_vars() -> str:
    lines = [
        "    (* --- Phase 2 Observer & Vulcanization Kinetics Scratch Variables --- *)",
        "    rPlatenAvg_degC                  : REAL := 178.0;       (* Mean 6-zone platen/tread ring temp [deg C] *)",
        "    rCondThermalPenaltyA             : REAL := 1.0;         (* Bladder A condensate heat-transfer derating [-] *)",
        "    rCondThermalPenaltyB             : REAL := 1.0;         (* Bladder B condensate heat-transfer derating [-] *)",
        "    rTempK_Node                      : REAL := 423.15;      (* Absolute nodal temperature [K] *)",
        "    rArrhExp_Cure                    : REAL := 0.0;         (* Arrhenius exponent -Ea/(R*T_K) [-] *)",
        "    rArrhExp_Ind                     : REAL := 0.0;         (* Induction Arrhenius exponent [-] *)",
        "    rRateK_1s                        : REAL := 0.0;         (* Instantaneous cure rate constant [1/s] *)",
        "    rIndTime_s                       : REAL := 100.0;       (* Instantaneous Isayev induction time [s] *)",
        "    rDAlpha_dt                       : REAL := 0.0;         (* Autocatalytic cure rate [1/s] *)",
        "    rQ10_Factor                      : REAL := 1.0;         (* Equivalent Cure Unit Q10 rate multiplier [-] *)",
        "    rHeatFlux_Node_W                 : REAL := 0.0;         (* Nodal conductive/convective flux [W] *)",
        "    rMaxNodeTempA_degC               : REAL := 28.0;        (* Hottest rubber node in Cavity A [deg C] *)",
        "    rMinNodeTempA_degC               : REAL := 28.0;        (* Coldest rubber node in Cavity A [deg C] *)",
        "    rMaxNodeTempB_degC               : REAL := 28.0;        (* Hottest rubber node in Cavity B [deg C] *)",
        "    rMinNodeTempB_degC               : REAL := 28.0;        (* Coldest rubber node in Cavity B [deg C] *)",
        "    rMinECUA_CurePoint               : REAL := 0.0;         (* Governing minimum ECU across Cavity A [ECU] *)",
        "    rMinECUB_CurePoint               : REAL := 0.0;         (* Governing minimum ECU across Cavity B [ECU] *)",
        "    rMinAlphaA_CurePoint             : REAL := 0.0;         (* Governing minimum degree of cure A [-] *)",
        "    rMinAlphaB_CurePoint             : REAL := 0.0;         (* Governing minimum degree of cure B [-] *)",
        "    rSteamEnthalpy_fg_kJkg           : REAL := 1938.0;      (* Latent heat of vaporization h_fg [kJ/kg] *)",
        "    rSteamEnthalpy_g_kJkg            : REAL := 2794.0;      (* Saturated vapor enthalpy h_g [kJ/kg] *)",
        "    rBladderA_HeatLoss_kW            : REAL := 0.0;         (* Cavity A bladder heat transfer rate [kW] *)",
        "    rBladderB_HeatLoss_kW            : REAL := 0.0;         (* Cavity B bladder heat transfer rate [kW] *)",
        "    rBladderA_N2Density_kgm3         : REAL := 0.0;         (* Cavity A N2 ideal-gas density [kg/m3] *)",
        "    rBladderB_N2Density_kgm3         : REAL := 0.0;         (* Cavity B N2 ideal-gas density [kg/m3] *)",
        "    rBladderA_FatigueDamage          : REAL := 0.0;         (* Miner cumulative bladder fatigue [-] *)",
        "    rBladderB_FatigueDamage          : REAL := 0.0;         (* Miner cumulative bladder fatigue [-] *)",
        "    rBladderA_LifeRemain_pct         : REAL := 100.0;       (* Estimated remaining bladder life [%] *)",
        "    rBladderB_LifeRemain_pct         : REAL := 100.0;       (* Estimated remaining bladder life [%] *)",
        "    rCondensateFilmThickA_mm         : REAL := 0.20;        (* Nusselt film thickness inside A [mm] *)",
        "    rCondensateFilmThickB_mm         : REAL := 0.20;        (* Nusselt film thickness inside B [mm] *)",
    ]
    return "\n".join(lines)


def _node_thermal_and_cure_block(cav: str, idx: int, name: str,
                                 mold_src: str, mold_wt: float,
                                 blad_src: str, blad_wt: float,
                                 nbr1: int, nbr2: int, nbr_wt: float,
                                 cap_inv: float) -> list:
    lines = []
    a = lines.append
    temp_arr = f"rNodeTemp{cav}_degC"
    ind_arr = f"rNodeInduct{cav}_frac"
    alpha_arr = f"rNodeAlpha{cav}"
    ecu_arr = f"rNodeECU{cav}"
    cond_pen = f"rCondThermalPenalty{cav}"

    a(f"    (* Cavity {cav} Node {idx}: {name} *)")
    a(f"    rHeatFlux_Node_W := {mold_wt:.4f} * ({mold_src} - {temp_arr}[{idx}])")
    a(f"        + ({blad_wt:.4f} * {cond_pen}) * ({blad_src} - {temp_arr}[{idx}])")
    a(f"        + {nbr_wt:.4f} * (({temp_arr}[{nbr1}] - {temp_arr}[{idx}]) + ({temp_arr}[{nbr2}] - {temp_arr}[{idx}]));")
    a(f"    {temp_arr}[{idx}] := LIMIT(15.0, {temp_arr}[{idx}] + rHeatFlux_Node_W * {cap_inv:.6f} * rDt_s, 245.0);")
    a(f"    rTempK_Node := {temp_arr}[{idx}] + 273.15;")
    a(f"    rArrhExp_Ind := LIMIT(-60.0, -rNodeEaInd_Jmol[{idx}] / (rR_GasConst_JmolK * rTempK_Node), -5.0);")
    a(f"    rIndTime_s := MAX(rNodeTi0_s[{idx}] * EXP(-rArrhExp_Ind), 1.0);")
    a(f"    IF {ind_arr}[{idx}] < 1.0 THEN")
    a(f"        {ind_arr}[{idx}] := MIN({ind_arr}[{idx}] + (rDt_s / rIndTime_s), 1.0);")
    a(f"    END_IF;")
    a(f"    IF {ind_arr}[{idx}] >= 1.0 THEN")
    a(f"        rArrhExp_Cure := LIMIT(-60.0, -rNodeEa_Jmol[{idx}] / (rR_GasConst_JmolK * rTempK_Node), -5.0);")
    a(f"        rRateK_1s := rNodeK0_1s[{idx}] * EXP(rArrhExp_Cure);")
    a(f"        rDAlpha_dt := rRateK_1s * (0.15 + EXPT(MAX({alpha_arr}[{idx}], 0.001), 0.35))")
    a(f"            * EXPT(MAX(1.0 - {alpha_arr}[{idx}], 0.0), 1.45);")
    a(f"        {alpha_arr}[{idx}] := LIMIT(0.0, {alpha_arr}[{idx}] + rDAlpha_dt * rDt_s, 0.9995);")
    a(f"    END_IF;")
    a(f"    IF {temp_arr}[{idx}] >= 100.0 THEN")
    a(f"        rQ10_Factor := EXPT(2.0, ({temp_arr}[{idx}] - 150.0) / 10.0);")
    a(f"        {ecu_arr}[{idx}] := {ecu_arr}[{idx}] + rQ10_Factor * rDt_min;")
    a(f"    END_IF;")
    a("")
    return lines


def generate_part3_body() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION          *)")
    a("(*          AND NON-ISOTHERMAL ARRHENIUS-ISAYEV VULCANIZATION OBSERVER          *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 2.1 Assemble Measurement Vector y_meas[1..6] & Normalized Inputs u[1..6] --- *)")
    a("rPlatenAvg_degC := (rTemp_TopPlatenA_degC + rTemp_BotPlatenA_degC + rTemp_TreadRingA_degC")
    a("    + rTemp_TopPlatenB_degC + rTemp_BotPlatenB_degC + rTemp_TreadRingB_degC) / 6.0;")
    a("")
    a("y_meas[1] := rVoted_ClampForce_kN * 0.001;     (* Scaled MN for numerical conditioning [MN] *)")
    a("y_meas[2] := rVoted_BladderPressA_bar;         (* Cavity A internal pressure [bar] *)")
    a("y_meas[3] := rVoted_BladderTempA_degC;         (* Cavity A internal temperature [deg C] *)")
    a("y_meas[4] := rVoted_BladderPressB_bar;         (* Cavity B internal pressure [bar] *)")
    a("y_meas[5] := rVoted_BladderTempB_degC;         (* Cavity B internal temperature [deg C] *)")
    a("y_meas[6] := rPlatenAvg_degC;                  (* Mean 6-zone platen/tread temperature [deg C] *)")
    a("")
    a("u_vec[1] := rCmd_MainClampValve_pct;")
    a("u_vec[2] := MAX(rCmd_ShapeSteamValveA_pct, MAX(rCmd_CureSteamValveA_pct, rCmd_N2CureValveA_pct));")
    a("u_vec[3] := MAX(rCmd_ExhaustValveA_pct, rCmd_CondensateDrainA_pct);")
    a("u_vec[4] := MAX(rCmd_ShapeSteamValveB_pct, MAX(rCmd_CureSteamValveB_pct, rCmd_N2CureValveB_pct));")
    a("u_vec[5] := MAX(rCmd_ExhaustValveB_pct, rCmd_CondensateDrainB_pct);")
    a("u_vec[6] := (rCmd_TopPlatenA_Heat_pct + rCmd_BotPlatenA_Heat_pct + rCmd_TreadRingA_Heat_pct")
    a("    + rCmd_TopPlatenB_Heat_pct + rCmd_BotPlatenB_Heat_pct + rCmd_TreadRingB_Heat_pct) / 6.0;")
    a("")
    a("(* --- 2.2 Explicit Unrolled 8x8 State Prediction: x_pred = A*x_hat + B*u_vec --- *)")
    for row in range(1, 9):
        a(f"x_pred[{row}] :=")
        a_terms = " + ".join([f"A_mat[{row},{col}] * x_hat[{col}]" for col in range(1, 9)])
        b_terms = " + ".join([f"B_mat[{row},{m}] * u_vec[{m}]" for m in range(1, 7)])
        a(f"      ({a_terms})")
        a(f"    + ({b_terms});")
    a("")
    a("(* --- 2.3 Explicit Unrolled 6x8 Output Prediction: y_hat = C*x_hat + D*u_vec --- *)")
    for k in range(1, 7):
        a(f"y_hat[{k}] :=")
        c_terms = " + ".join([f"C_mat[{k},{col}] * x_hat[{col}]" for col in range(1, 9)])
        d_terms = " + ".join([f"D_mat[{k},{m}] * u_vec[{m}]" for m in range(1, 7)])
        a(f"      ({c_terms})")
        a(f"    + ({d_terms});")
    a("")
    a("(* --- 2.4 Innovation Vector: y_innov[k] = y_meas[k] - y_hat[k] --- *)")
    for k in range(1, 7):
        a(f"y_innov[{k}] := y_meas[{k}] - y_hat[{k}];")
    a("")
    a("(* --- 2.5 Explicit Unrolled Luenberger/Kalman State Update: x_hat = x_pred + L*y_innov --- *)")
    for row in range(1, 9):
        l_terms = " + ".join([f"L_obs[{row},{k}] * y_innov[{k}]" for k in range(1, 7)])
        a(f"x_hat[{row}] := x_pred[{row}] + ({l_terms});")
    a("")
    a("(* Enforce physical state bounds on estimated state vector x_hat[1..8] *)")
    a("x_hat[1] := LIMIT(0.0, x_hat[1], 15.0);")
    a("x_hat[2] := LIMIT(-1.0, x_hat[2], 35.0);")
    a("x_hat[3] := LIMIT(15.0, x_hat[3], 250.0);")
    a("x_hat[4] := LIMIT(15.0, x_hat[4], 240.0);")
    a("x_hat[5] := LIMIT(-1.0, x_hat[5], 35.0);")
    a("x_hat[6] := LIMIT(15.0, x_hat[6], 250.0);")
    a("x_hat[7] := LIMIT(15.0, x_hat[7], 240.0);")
    a("x_hat[8] := LIMIT(15.0, x_hat[8], 240.0);")
    a("")
    a("rObs_TireCrownCoreTempA_degC := x_hat[4];")
    a("rObs_TireCrownCoreTempB_degC := x_hat[7];")
    a("")
    a("(* --- 2.6 Saturated Steam Antoine Correlation & Condensate Heat-Transfer Derating --- *)")
    a("(* T_sat(P_abs) = B / (A - ln(P_mmHg)) - C; approximated around 1..25 [bar] *)")
    a("IF rVoted_BladderPressA_bar > -0.80 THEN")
    a("    rCavityA_SatSteamTemp_degC := (1730.63 / (8.07131 - (LN(MAX(rVoted_BladderPressA_bar + 1.01325, 0.15) * 750.062) / 2.302585))) - 233.426;")
    a("ELSE")
    a("    rCavityA_SatSteamTemp_degC := 60.0;")
    a("END_IF;")
    a("IF rVoted_BladderPressB_bar > -0.80 THEN")
    a("    rCavityB_SatSteamTemp_degC := (1730.63 / (8.07131 - (LN(MAX(rVoted_BladderPressB_bar + 1.01325, 0.15) * 750.062) / 2.302585))) - 233.426;")
    a("ELSE")
    a("    rCavityB_SatSteamTemp_degC := 60.0;")
    a("END_IF;")
    a("rCavityA_Superheat_degC := rVoted_BladderTempA_degC - rCavityA_SatSteamTemp_degC;")
    a("rCavityB_Superheat_degC := rVoted_BladderTempB_degC - rCavityB_SatSteamTemp_degC;")
    a("")
    a("(* Condensate accumulation in bottom of bladder reduces internal heat-transfer coefficient *)")
    a("rCondThermalPenaltyA := LIMIT(0.45, 1.0 - MAX(rCondensateLevelA_mm - 20.0, 0.0) * 0.008, 1.0);")
    a("rCondThermalPenaltyB := LIMIT(0.45, 1.0 - MAX(rCondensateLevelB_mm - 20.0, 0.0) * 0.008, 1.0);")
    a("")
    a("(* --- 2.7 16-Node Non-Isothermal Arrhenius-Isayev-Kamal Cure Kinetics --- *)")
    a("(* Active integration when tire is clamped inside heated mold (SubSteps 3..14) *)")
    a("IF (iPackML_State = 6) AND (iCure_SubStep >= 3) AND (iCure_SubStep <= 14) THEN")
    a("    (* === CAVITY A: 8 TIRE CROSS-SECTION NODES === *)")
    nodes_a = [
        (1, "Tread Crown Center", "rTemp_TreadRingA_degC", 0.48, "rNodeTempA_degC[4]", 0.18, 2, 3, 0.34, 0.085),
        (2, "Tread Shoulder", "rTemp_TreadRingA_degC", 0.52, "rNodeTempA_degC[3]", 0.20, 1, 5, 0.28, 0.092),
        (3, "Steel Belt Edge (Critical Slow-Cure Node)", "rTemp_TreadRingA_degC", 0.32, "rNodeTempA_degC[4]", 0.24, 1, 2, 0.30, 0.072),
        (4, "Halobutyl Inner Liner", "rTemp_BotPlatenA_degC", 0.12, "rNodeTempA_degC[8]", 0.65, 3, 6, 0.23, 0.115),
        (5, "Upper Sidewall", "rTemp_TopPlatenA_degC", 0.58, "rNodeTempA_degC[8]", 0.24, 2, 6, 0.18, 0.128),
        (6, "Lower Sidewall", "rTemp_BotPlatenA_degC", 0.58, "rNodeTempA_degC[8]", 0.24, 4, 7, 0.18, 0.128),
        (7, "Hard Bead Apex (Thick Mass)", "rTemp_BotPlatenA_degC", 0.42, "rNodeTempA_degC[8]", 0.28, 6, 4, 0.22, 0.068),
        (8, "Butyl Bladder Inner Wall", "rTemp_BotPlatenA_degC", 0.08, "rVoted_BladderTempA_degC", 0.85, 4, 6, 0.12, 0.210),
    ]
    for n in nodes_a:
        lines.extend(_node_thermal_and_cure_block("A", *n))

    a("    (* === CAVITY B: 8 TIRE CROSS-SECTION NODES === *)")
    nodes_b = [
        (1, "Tread Crown Center", "rTemp_TreadRingB_degC", 0.48, "rNodeTempB_degC[4]", 0.18, 2, 3, 0.34, 0.085),
        (2, "Tread Shoulder", "rTemp_TreadRingB_degC", 0.52, "rNodeTempB_degC[3]", 0.20, 1, 5, 0.28, 0.092),
        (3, "Steel Belt Edge (Critical Slow-Cure Node)", "rTemp_TreadRingB_degC", 0.32, "rNodeTempB_degC[4]", 0.24, 1, 2, 0.30, 0.072),
        (4, "Halobutyl Inner Liner", "rTemp_BotPlatenB_degC", 0.12, "rNodeTempB_degC[8]", 0.65, 3, 6, 0.23, 0.115),
        (5, "Upper Sidewall", "rTemp_TopPlatenB_degC", 0.58, "rNodeTempB_degC[8]", 0.24, 2, 6, 0.18, 0.128),
        (6, "Lower Sidewall", "rTemp_BotPlatenB_degC", 0.58, "rNodeTempB_degC[8]", 0.24, 4, 7, 0.18, 0.128),
        (7, "Hard Bead Apex (Thick Mass)", "rTemp_BotPlatenB_degC", 0.42, "rNodeTempB_degC[8]", 0.28, 6, 4, 0.22, 0.068),
        (8, "Butyl Bladder Inner Wall", "rTemp_BotPlatenB_degC", 0.08, "rVoted_BladderTempB_degC", 0.85, 4, 6, 0.12, 0.210),
    ]
    for n in nodes_b:
        lines.extend(_node_thermal_and_cure_block("B", *n))

    a("    (* Governing cold-spot cure metrics across Nodes 1..7 (excluding bladder) *)")
    a("    rMinECUA_CurePoint := MIN(rNodeECUA[1], MIN(rNodeECUA[2], MIN(rNodeECUA[3],")
    a("        MIN(rNodeECUA[4], MIN(rNodeECUA[5], MIN(rNodeECUA[6], rNodeECUA[7]))))));")
    a("    rMinECUB_CurePoint := MIN(rNodeECUB[1], MIN(rNodeECUB[2], MIN(rNodeECUB[3],")
    a("        MIN(rNodeECUB[4], MIN(rNodeECUB[5], MIN(rNodeECUB[6], rNodeECUB[7]))))));")
    a("    rMinAlphaA_CurePoint := MIN(rNodeAlphaA[1], MIN(rNodeAlphaA[2], MIN(rNodeAlphaA[3],")
    a("        MIN(rNodeAlphaA[4], MIN(rNodeAlphaA[5], MIN(rNodeAlphaA[6], rNodeAlphaA[7]))))));")
    a("    rMinAlphaB_CurePoint := MIN(rNodeAlphaB[1], MIN(rNodeAlphaB[2], MIN(rNodeAlphaB[3],")
    a("        MIN(rNodeAlphaB[4], MIN(rNodeAlphaB[5], MIN(rNodeAlphaB[6], rNodeAlphaB[7]))))));")
    a("")
    a("    rMaxNodeTempA_degC := MAX(rNodeTempA_degC[1], MAX(rNodeTempA_degC[2], MAX(rNodeTempA_degC[3],")
    a("        MAX(rNodeTempA_degC[4], MAX(rNodeTempA_degC[5], MAX(rNodeTempA_degC[6], rNodeTempA_degC[7]))))));")
    a("    rMinNodeTempA_degC := MIN(rNodeTempA_degC[1], MIN(rNodeTempA_degC[2], MIN(rNodeTempA_degC[3],")
    a("        MIN(rNodeTempA_degC[4], MIN(rNodeTempA_degC[5], MIN(rNodeTempA_degC[6], rNodeTempA_degC[7]))))));")
    a("    rMaxNodeTempB_degC := MAX(rNodeTempB_degC[1], MAX(rNodeTempB_degC[2], MAX(rNodeTempB_degC[3],")
    a("        MAX(rNodeTempB_degC[4], MAX(rNodeTempB_degC[5], MAX(rNodeTempB_degC[6], rNodeTempB_degC[7]))))));")
    a("    rMinNodeTempB_degC := MIN(rNodeTempB_degC[1], MIN(rNodeTempB_degC[2], MIN(rNodeTempB_degC[3],")
    a("        MIN(rNodeTempB_degC[4], MIN(rNodeTempB_degC[5], MIN(rNodeTempB_degC[6], rNodeTempB_degC[7]))))));")
    a("")
    a("    IF bCmd_SingleCavityMode_A THEN")
    a("        rObs_CureECU_A := rMinECUA_CurePoint;")
    a("        rObs_DegreeOfCure_A := rMinAlphaA_CurePoint;")
    a("        rObs_CureECU_B := rRecipe_TargetECU;")
    a("        rObs_DegreeOfCure_B := rRecipe_TargetT90_Frac;")
    a("    ELSIF bCmd_SingleCavityMode_B THEN")
    a("        rObs_CureECU_A := rRecipe_TargetECU;")
    a("        rObs_DegreeOfCure_A := rRecipe_TargetT90_Frac;")
    a("        rObs_CureECU_B := rMinECUB_CurePoint;")
    a("        rObs_DegreeOfCure_B := rMinAlphaB_CurePoint;")
    a("    ELSE")
    a("        rObs_CureECU_A := rMinECUA_CurePoint;")
    a("        rObs_DegreeOfCure_A := rMinAlphaA_CurePoint;")
    a("        rObs_CureECU_B := rMinECUB_CurePoint;")
    a("        rObs_DegreeOfCure_B := rMinAlphaB_CurePoint;")
    a("    END_IF;")
    a("")
    a("    (* Estimate remaining cure time [s] based on slowest node Q10 rate *)")
    a("    rQ10_Factor := EXPT(2.0, (MIN(rMinNodeTempA_degC, rMinNodeTempB_degC) - 150.0) / 10.0);")
    a("    IF rQ10_Factor > 0.05 THEN")
    a("        rObs_CureT90_Remain_s := MAX((rRecipe_TargetECU - MIN(rObs_CureECU_A, rObs_CureECU_B)) / rQ10_Factor * 60.0, 0.0);")
    a("    ELSE")
    a("        rObs_CureT90_Remain_s := 999.0;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("(* --- 2.8 Steam Latent Enthalpy & Nitrogen Compressible Gas Density Balance --- *)")
    a("(* Linearized IAPWS-IF97 saturation enthalpy fit across 14..22 [bar] *)")
    a("rSteamEnthalpy_fg_kJkg := LIMIT(1750.0, 2257.0 - 15.8 * MAX(rVoted_BladderTempA_degC - 100.0, 0.0) * 0.25, 2260.0);")
    a("rSteamEnthalpy_g_kJkg  := LIMIT(2650.0, 2675.0 + 1.15 * MAX(rVoted_BladderTempA_degC - 100.0, 0.0), 2810.0);")
    a("rCondensateFilmThickA_mm := LIMIT(0.05, 0.12 + 0.015 * MAX(rCondensateLevelA_mm - 12.0, 0.0), 2.50);")
    a("rCondensateFilmThickB_mm := LIMIT(0.05, 0.12 + 0.015 * MAX(rCondensateLevelB_mm - 12.0, 0.0), 2.50);")
    a("rBladderA_HeatLoss_kW := (1.45 / rCondensateFilmThickA_mm) * MAX(rVoted_BladderTempA_degC - rNodeTempA_degC[4], 0.0) * 0.085;")
    a("rBladderB_HeatLoss_kW := (1.45 / rCondensateFilmThickB_mm) * MAX(rVoted_BladderTempB_degC - rNodeTempB_degC[4], 0.0) * 0.085;")
    a("")
    a("(* Nitrogen gas density rho = P_abs * M_N2 / (Z * R * T_K), M_N2 = 0.0280134 [kg/mol] *)")
    a("rBladderA_N2Density_kgm3 := (MAX(rVoted_BladderPressA_bar + 1.01325, 0.1) * 100000.0 * 0.0280134)")
    a("    / (1.008 * rR_GasConst_JmolK * (rVoted_BladderTempA_degC + 273.15));")
    a("rBladderB_N2Density_kgm3 := (MAX(rVoted_BladderPressB_bar + 1.01325, 0.1) * 100000.0 * 0.0280134)")
    a("    / (1.008 * rR_GasConst_JmolK * (rVoted_BladderTempB_degC + 273.15));")
    a("")
    a("(* --- 2.9 Butyl Bladder Elastomer Thermal-Mechanical Fatigue Life Observer --- *)")
    a("(* Miner cumulative damage across stretch cycles and high-temperature N2 dwell *)")
    a("IF (iPackML_State = 6) AND (iCure_SubStep >= 8) AND (iCure_SubStep <= 11) THEN")
    a("    rBladderA_FatigueDamage := rBladderA_FatigueDamage")
    a("        + (1.2E-7 * EXPT(2.0, MAX(rNodeTempA_degC[8] - 190.0, 0.0) / 12.0)")
    a("        * (1.0 + 0.02 * MAX(rVoted_BladderPressA_bar - 18.0, 0.0))) * rDt_s;")
    a("    rBladderB_FatigueDamage := rBladderB_FatigueDamage")
    a("        + (1.2E-7 * EXPT(2.0, MAX(rNodeTempB_degC[8] - 190.0, 0.0) / 12.0)")
    a("        * (1.0 + 0.02 * MAX(rVoted_BladderPressB_bar - 18.0, 0.0))) * rDt_s;")
    a("END_IF;")
    a("rBladderA_LifeRemain_pct := LIMIT(0.0, (1.0 - rBladderA_FatigueDamage) * 100.0, 100.0);")
    a("rBladderB_LifeRemain_pct := LIMIT(0.0, (1.0 - rBladderB_FatigueDamage) * 100.0, 100.0);")
    a("")
    return "\n".join(lines)
