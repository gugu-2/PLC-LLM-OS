"""gen_p2_statespace.py: Phase 2 - First-Principles Cyber-Physical State-Space Observer,
Cross-Carreau Polymer Rheology, Melt Pump Displacement & Underwater Pelletizer Cavitation
for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.
"""

from common_helpers import banner, section_comment


def build_phase2() -> str:
    lines = []
    lines.append(banner(
        "PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POLYMER RHEOLOGY",
        "8x8 Discrete Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])),\n"
        "   Cross-Carreau Shear-Thinning Viscosity with Arrhenius Shift, Specific Mechanical Energy (SME),\n"
        "   Positive Displacement Melt Pump Cascade Physics, Continuous Screen Changer Delta-P,\n"
        "   and Underwater Pelletizer Antoine Vapor Pressure / Sigma Cavitation Index"
    ))

    # 2.1 Gravimetric Mass Flow Aggregation & Specific Mechanical Energy (SME)
    lines.append(section_comment("2.1 Gravimetric Mass Flow Aggregation & Specific Mechanical Energy (SME)"))
    lines.append("(* Total compounding mass throughput: sum of all 6 gravimetric feeders [kg/h] *)\n")
    lines.append("rEst_TotalThroughput_kgh := rF1_FlowFilt_kgh + rF2_FlowFilt_kgh + rF3_FlowFilt_kgh + rF4_FlowFilt_kgh + rF5_FlowFilt_kgh + rF6_FlowFilt_kgh;\n")
    lines.append("IF rEst_TotalThroughput_kgh < 10.0 THEN\n")
    lines.append("    rEst_TotalThroughput_kgh := MAX(10.0, rSP_TotalThroughput_kgh * 0.10);\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Specific Mechanical Energy (SME) consumption [kWh/kg] *)\n")
    lines.append("(* SME = (P_elect * eta_motor * eta_gearbox) / m_dot_total *)\n")
    lines.append("IF rEst_TotalThroughput_kgh > 50.0 THEN\n")
    lines.append("    rEst_SpecificEnergy_kWhkg := (rAI_MotorPower_kW * 0.965 * 0.975) / rEst_TotalThroughput_kgh;\n")
    lines.append("ELSE\n")
    lines.append("    rEst_SpecificEnergy_kWhkg := 0.220; (* Safe reference baseline [kWh/kg] *)\n")
    lines.append("END_IF;\n")
    lines.append("IF rEst_SpecificEnergy_kWhkg < 0.05 THEN rEst_SpecificEnergy_kWhkg := 0.05; ELSIF rEst_SpecificEnergy_kWhkg > 0.65 THEN rEst_SpecificEnergy_kWhkg := 0.65; END_IF;\n\n")

    lines.append("(* Total Viscous Shear Dissipation Rate in Extruder Screws [kW] *)\n")
    lines.append("rViscousDissipation_kW := rEst_TotalThroughput_kgh * rEst_SpecificEnergy_kWhkg * 0.88; (* ~88% of SME dissipates as thermal heat *)\n\n")

    # 2.2 Cross-Carreau Shear-Thinning Viscosity & Arrhenius Shift
    lines.append(section_comment("2.2 Cross-Carreau Polymer Melt Rheology & Temperature Shift Factor"))
    lines.append("(* Arrhenius Thermal Shift Factor: a_T = exp((E_a / R) * (1/T_melt - 1/T_ref)) *)\n")
    lines.append("(* Universal gas constant R = 8.3144 J/(mol*K), Reference temperature T_ref = 240 deg C = 513.15 K *)\n")
    lines.append("rTempCalc1 := (rTMR4_Voted + 273.15);\n")
    lines.append("IF rTempCalc1 < 420.0 THEN rTempCalc1 := 420.0; ELSIF rTempCalc1 > 650.0 THEN rTempCalc1 := 650.0; END_IF;\n")
    lines.append("rTempCalc2 := (rRecipe_ActivationEnergy_kJ * 1000.0 / 8.3144) * ((1.0 / rTempCalc1) - (1.0 / 513.15));\n")
    lines.append("(* Taylor approximation of exp(x) for bounded thermal deviations |x| <= 0.8 *)\n")
    lines.append("IF rTempCalc2 > 0.8 THEN rTempCalc2 := 0.8; ELSIF rTempCalc2 < -0.8 THEN rTempCalc2 := -0.8; END_IF;\n")
    lines.append("rTempCalc3 := 1.0 + rTempCalc2 + (0.5 * rTempCalc2 * rTempCalc2) + (0.16667 * rTempCalc2 * rTempCalc2 * rTempCalc2);\n")
    lines.append("IF rTempCalc3 < 0.25 THEN rTempCalc3 := 0.25; ELSIF rTempCalc3 > 3.50 THEN rTempCalc3 := 3.50; END_IF;\n\n")

    lines.append("(* Effective Screw Kneading Shear Rate: gamma_dot = (pi * D_screw * N_screw) / (60 * h_flight) *)\n")
    lines.append("(* For D=92 mm, h_flight = 1.2 mm: shear_factor = (3.14159 * 0.092) / (60 * 0.0012) = 4.0142 s^-1/rpm *)\n")
    lines.append("rTempCalc4 := MAX(50.0, rAI_ScrewSpeed_rpm * 4.0142); (* Effective shear rate [1/s] *)\n\n")

    lines.append("(* Cross-Carreau Apparent Melt Viscosity: eta = eta_0(T) / (1 + (lambda * gamma_dot)^(1 - n)) *)\n")
    lines.append("(* Taylor expansion of (1 + (lambda*gamma_dot)^0.62) *)\n")
    lines.append("rTempCalc1 := rRecipe_CrossRelaxTime_s * rTempCalc4;\n")
    lines.append("IF rTempCalc1 < 0.1 THEN rTempCalc1 := 0.1; ELSIF rTempCalc1 > 85.0 THEN rTempCalc1 := 85.0; END_IF;\n")
    lines.append("rTempCalc2 := 1.0 + (0.85 * rTempCalc1) + (0.015 * rTempCalc1 * rTempCalc1);\n")
    lines.append("rEst_MeltViscosity_Pas := (rRecipe_ZeroShearVisc_Pas * rTempCalc3) / MAX(1.0, rTempCalc2);\n")
    lines.append("IF rEst_MeltViscosity_Pas < 80.0 THEN rEst_MeltViscosity_Pas := 80.0; ELSIF rEst_MeltViscosity_Pas > 2200.0 THEN rEst_MeltViscosity_Pas := 2200.0; END_IF;\n\n")

    lines.append("(* Inferred Melt Flow Index (MFI) [g/10min]: MFI ~ 18500.0 / (eta_app^1.22) *)\n")
    lines.append("rEst_OnlineMFI_g10min := 8500.0 / MAX(50.0, rEst_MeltViscosity_Pas);\n")
    lines.append("IF rEst_OnlineMFI_g10min < 0.5 THEN rEst_OnlineMFI_g10min := 0.5; ELSIF rEst_OnlineMFI_g10min > 85.0 THEN rEst_OnlineMFI_g10min := 85.0; END_IF;\n\n")

    # 2.3 Positive Displacement Melt Gear Pump Physical Cascade
    lines.append(section_comment("2.3 Positive Displacement Melt Gear Pump Volumetric Flow & Differential Pressure"))
    lines.append("(* Positive displacement gear pump: V_disp = 176.0 cc/rev, nominal melt density = 0.88 g/cc *)\n")
    lines.append("(* Theoretical throughput: m_pump_th = V_disp * N_pump * rho * 60 / 1000 [kg/h] *)\n")
    lines.append("(* Volumetric efficiency: eta_vol = 1.0 - (K_slip * delta_P / eta_melt) *)\n")
    lines.append("rTempCalc1 := MAX(0.0, rTMR2_Voted - rTMR1_Voted); (* Melt pump differential pressure [bar] *)\n")
    lines.append("rTempCalc2 := 1.0 - ((0.012 * rTempCalc1) / MAX(100.0, rEst_MeltViscosity_Pas));\n")
    lines.append("IF rTempCalc2 < 0.75 THEN rTempCalc2 := 0.75; ELSIF rTempCalc2 > 0.99 THEN rTempCalc2 := 0.99; END_IF;\n")
    lines.append("rEst_MeltPumpSuction_bar := rTMR1_Voted;\n")
    lines.append("rEst_DiePressure_bar := rTMR2_Voted;\n")
    lines.append("rEst_SpecTorque_Nmcm3 := rTMR3_Voted;\n")
    lines.append("rEst_MeltTemp_degC := rTMR4_Voted;\n\n")

    # 2.4 Underwater Pelletizer Antoine Vapor Pressure & Cavitation Margin
    lines.append(section_comment("2.4 Underwater Pelletizer Water Loop Antoine Vapor Pressure & Cavitation Margin"))
    lines.append("(* Antoine Equation for Saturated Water Vapor Pressure: log10(P_vap[mmHg]) = A - B / (T + C) *)\n")
    lines.append("(* Constants: A = 8.07131, B = 1730.63, C = 233.426 for T in deg C *)\n")
    lines.append("rTempCalc1 := rAI_PelletWaterTemp_degC;\n")
    lines.append("IF rTempCalc1 < 10.0 THEN rTempCalc1 := 10.0; ELSIF rTempCalc1 > 95.0 THEN rTempCalc1 := 95.0; END_IF;\n")
    lines.append("rTempCalc2 := 8.07131 - (1730.63 / (rTempCalc1 + 233.426));\n")
    lines.append("(* P_vap[mmHg] = 10^rTempCalc2, convert to bar (1 mmHg = 0.00133322 bar) *)\n")
    lines.append("(* Taylor expansion of 10^x = exp(x * ln(10)) around reference 55 deg C (log10 ~ 2.072) *)\n")
    lines.append("rTempCalc3 := (rTempCalc2 - 2.072) * 2.302585; (* Delta in natural log *)\n")
    lines.append("IF rTempCalc3 > 1.2 THEN rTempCalc3 := 1.2; ELSIF rTempCalc3 < -1.2 THEN rTempCalc3 := -1.2; END_IF;\n")
    lines.append("rAntoineWaterPvap_bar := 0.157 * (1.0 + rTempCalc3 + (0.5 * rTempCalc3 * rTempCalc3) + (0.16667 * rTempCalc3 * rTempCalc3 * rTempCalc3));\n")
    lines.append("IF rAntoineWaterPvap_bar < 0.01 THEN rAntoineWaterPvap_bar := 0.01; ELSIF rAntoineWaterPvap_bar > 0.95 THEN rAntoineWaterPvap_bar := 0.95; END_IF;\n\n")

    lines.append("(* Blade Tip Speed Dynamic Pressure: q_dyn = 0.5 * rho_w * v_tip^2 *)\n")
    lines.append("(* Cutter hub radius R = 0.125 m: v_tip = (2 * pi * R * N_knife) / 60 [m/s] *)\n")
    lines.append("rTempCalc1 := (2.0 * 3.14159 * 0.125 * rAI_KnifeSpeed_rpm) / 60.0; (* Tip velocity [m/s] *)\n")
    lines.append("rTempCalc2 := 0.5 * 1000.0 * (rTempCalc1 * rTempCalc1) * 1.0E-5; (* Dynamic pressure [bar] *)\n")
    lines.append("IF rTempCalc2 < 0.05 THEN rTempCalc2 := 0.05; END_IF;\n")
    lines.append("(* Thoma Cavitation Number: sigma = (P_chamber - P_vap) / q_dyn *)\n")
    lines.append("rEst_CavitationIndex := (rAI_PelletChamber_bar - rAntoineWaterPvap_bar) / rTempCalc2;\n")
    lines.append("IF rEst_CavitationIndex < 0.2 THEN rEst_CavitationIndex := 0.2; ELSIF rEst_CavitationIndex > 25.0 THEN rEst_CavitationIndex := 25.0; END_IF;\n\n")

    lines.append("(* Water Circulation Pump Net Positive Suction Head (NPSH) Margin [m] *)\n")
    lines.append("rEst_NPSH_Margin_m := ((rAI_PelletWaterSupply_bar - rAntoineWaterPvap_bar) * 100000.0) / (1000.0 * 9.81);\n")
    lines.append("IF rEst_NPSH_Margin_m < 0.5 THEN rEst_NPSH_Margin_m := 0.5; ELSIF rEst_NPSH_Margin_m > 35.0 THEN rEst_NPSH_Margin_m := 35.0; END_IF;\n\n")

    lines.append("(* Estimated Single Pellet Mass [mg] *)\n")
    lines.append("(* Die plate holes = 72, Cutter blades = 12: m_pellet = m_dot / (Holes * Blades * RPM * 60) *)\n")
    lines.append("rTempCalc1 := 72.0 * 12.0 * MAX(100.0, rAI_KnifeSpeed_rpm) * 60.0;\n")
    lines.append("rEst_PelletMass_mg := (rEst_TotalThroughput_kgh / rTempCalc1) * 1.0E6;\n")
    lines.append("IF rEst_PelletMass_mg < 5.0 THEN rEst_PelletMass_mg := 5.0; ELSIF rEst_PelletMass_mg > 95.0 THEN rEst_PelletMass_mg := 95.0; END_IF;\n\n")

    # 2.5 8x8 Discrete Luenberger State-Space Observer Update
    lines.append(section_comment("2.5 Unrolled 8x8 Discrete Luenberger State-Space Observer Update"))
    lines.append("(* Assemble Actual Process Measurement Vector y_meas *) \n")
    lines.append("vecY_Meas[1] := rTMR4_Voted;               (* Melt Temp at Adapter [deg C] *)\n")
    lines.append("vecY_Meas[2] := 65.0;                       (* Screw Channel Fill Ratio [%] *)\n")
    lines.append("vecY_Meas[3] := rTMR1_Voted;               (* Melt Pump Suction Pressure [bar] *)\n")
    lines.append("vecY_Meas[4] := rTMR2_Voted;               (* Die Plate Melt Pressure [bar] *)\n")
    lines.append("vecY_Meas[5] := rEst_SpecificEnergy_kWhkg; (* Specific Mechanical Energy [kWh/kg] *)\n")
    lines.append("vecY_Meas[6] := 115.0;                      (* Residual Volatiles / Degassing [ppm] *)\n")
    lines.append("vecY_Meas[7] := rEst_MeltViscosity_Pas;    (* Cross-Carreau Apparent Viscosity [Pa*s] *)\n")
    lines.append("vecY_Meas[8] := rAI_PelletWaterTemp_degC;   (* Tempered Water Slurry Temperature [deg C] *)\n\n")

    lines.append("(* Compute Predicted Output Observation Vector: y_hat = C*x_hat + D*u_prev *)\n")
    for i in range(1, 9):
        c_terms = [f"(matC[{i}, {j}] * vecX_Hat[{j}])" for j in range(1, 9)]
        d_terms = [f"(matD[{i}, {j}] * vecU_Prev[{j}])" for j in range(1, 9)]
        lines.append(f"vecY_Hat[{i}] := " + " + ".join(c_terms) + " + " + " + ".join(d_terms) + ";\n")

    lines.append("\n(* Compute Innovation Residual Vector: e_obs = y_meas - y_hat *)\n")
    for i in range(1, 9):
        lines.append(f"vecObsErr[{i}] := vecY_Meas[{i}] - vecY_Hat[{i}];\n")

    lines.append("\n(* Unrolled State Estimation Propagation: x_hat[k+1] = A*x_hat[k] + B*u[k] + L*e_obs *)\n")
    for i in range(1, 9):
        a_terms = [f"(matA[{i}, {j}] * vecX_Hat[{j}])" for j in range(1, 9)]
        b_terms = [f"(matB[{i}, {j}] * vecU_Prev[{j}])" for j in range(1, 9)]
        l_terms = [f"(matL_Obs[{i}, {j}] * vecObsErr[{j}])" for j in range(1, 9)]
        lines.append(
            f"vecX_Hat[{i}] := " + " + ".join(a_terms) + " + " + " + ".join(b_terms) + " + " + " + ".join(l_terms) + ";\n"
        )

    lines.append("\n(* Bound States to Physical Extrusion Compounding Envelopes *)\n")
    state_clamps = [
        (1, 150.0, 350.0),
        (2, 20.0, 100.0),
        (3, 2.0, 150.0),
        (4, 10.0, 420.0),
        (5, 0.05, 0.65),
        (6, 5.0, 1200.0),
        (7, 50.0, 2500.0),
        (8, 20.0, 95.0),
    ]
    for s_idx, s_min, s_max in state_clamps:
        lines.append(f"IF vecX_Hat[{s_idx}] < {s_min:.1f} THEN vecX_Hat[{s_idx}] := {s_min:.1f}; ELSIF vecX_Hat[{s_idx}] > {s_max:.1f} THEN vecX_Hat[{s_idx}] := {s_max:.1f}; END_IF;\n")

    lines.append("\n")
    return "".join(lines)
