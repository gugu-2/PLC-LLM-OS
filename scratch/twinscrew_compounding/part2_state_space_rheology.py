"""Part 2: Phase 2 - Gravimetric dW/dt Mass Flow, Polymer Rheology, Cavitation & Explicit 8x8 State-Space Observer."""

from common_helpers import banner, section_comment


def build_phase2() -> str:
    lines = []
    lines.append(banner(
        "PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & RHEOLOGY OBSERVER",
        "Computes 4-Component LIW Mass Flow (-dW/dt), Cross-Carreau Shear-Thinning Viscosity, "
        "Arrhenius Shift, Viscous Dissipation, SME, Cavitation NPSH, and Unrolled 8x8 Luenberger Observer"
    ))

    # 2.1 Gravimetric Loss-in-Weight (LIW) Differentiators
    lines.append(section_comment("2.1 Gravimetric Loss-in-Weight (LIW) Mass Flow Differentiator & Filter [kg/h]"))
    feeders = [
        (1, "BaseResin", "rSP_FeederRatio_BaseResin_pct"),
        (2, "Masterbatch", "rSP_FeederRatio_Master_pct"),
        (3, "GlassFiller", "rSP_FeederRatio_Filler_pct"),
        (4, "LiquidAdd", "rSP_FeederRatio_Liquid_pct"),
    ]
    for f_idx, f_name, ratio_var in feeders:
        lines.append(f"(* Feeder {f_idx}: {f_name} Loss-in-Weight Differentiation [kg/h] *)\n")
        lines.append(f"rF{f_idx}_TargetFlow_kgh := (rSP_TotalThroughput_kgh * {ratio_var}) / 100.0;\n")
        lines.append(f"IF bDI_Feeder{f_idx}_{f_name}_RefillAct THEN\n")
        lines.append(f"    (* Volumetric freeze during hopper refill: hold last filtered gravimetric rate *)\n")
        lines.append(f"    rF{f_idx}_RefillTimer_s := rF{f_idx}_RefillTimer_s + rDt;\n")
        lines.append(f"    rF{f_idx}_FlowRaw_kgh := rF{f_idx}_FlowFilt_kgh;\n")
        lines.append("ELSE\n")
        lines.append(f"    rF{f_idx}_RefillTimer_s := 0.0;\n")
        lines.append(f"    rTempCalc1 := ((rF{f_idx}_WeightPrev_kg - rAI_Feeder{f_idx}_{f_name}_Weight_kg) / rDt) * 3600.0;\n")
        lines.append(f"    IF rTempCalc1 < 0.0 THEN\n")
        lines.append(f"        rTempCalc1 := 0.0;\n")
        lines.append(f"    ELSIF rTempCalc1 > 8000.0 THEN\n")
        lines.append(f"        rTempCalc1 := 8000.0;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"    rF{f_idx}_FlowRaw_kgh := rTempCalc1;\n")
        lines.append(f"    (* First-order IIR gravimetric smoothing filter (tau = 0.60 s) *)\n")
        lines.append(f"    rTempCalc2 := rDt / (0.60 + rDt);\n")
        lines.append(f"    rF{f_idx}_FlowFilt_kgh := rF{f_idx}_FlowFilt_kgh + rTempCalc2 * (rF{f_idx}_FlowRaw_kgh - rF{f_idx}_FlowFilt_kgh);\n")
        lines.append("END_IF;\n")
        lines.append(f"rF{f_idx}_WeightPrev_kg := rAI_Feeder{f_idx}_{f_name}_Weight_kg;\n\n")

    lines.append("(* Total Compounding Mass Throughput [kg/h] *)\n")
    lines.append("rEst_TotalThroughput_kgh := rF1_FlowFilt_kgh + rF2_FlowFilt_kgh + rF3_FlowFilt_kgh + rF4_FlowFilt_kgh;\n")
    lines.append("IF rEst_TotalThroughput_kgh < 1.0 THEN\n")
    lines.append("    rEst_TotalThroughput_kgh := 1.0;\n")
    lines.append("END_IF;\n\n")

    # 2.2 Polymer Rheology, Arrhenius Shift & Specific Mechanical Energy
    lines.append(section_comment("2.2 Non-Newtonian Polymer Rheology, Arrhenius Shift & SME [Pa*s, kWh/kg]"))
    lines.append("(* Apparent Screw-Channel Shear Rate: D_screw = 92 mm, h_channel = 6.5 mm -> K_gamma = 0.742 [1/(s*rpm)] *)\n")
    lines.append("rShearRate_Screw_s1 := 0.742 * ABS(rAI_ScrewSpeed_rpm);\n")
    lines.append("IF rShearRate_Screw_s1 < 1.0 THEN\n")
    lines.append("    rShearRate_Screw_s1 := 1.0;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Apparent Die-Hole Wall Shear Rate: 96 holes, d_hole = 3.2 mm, rho_melt = 980 kg/m3 *)\n")
    lines.append("(* gamma_dot_die = (4 * Q_vol_hole) / (pi * r^3) -> K_die = 1.624 [1/s per kg/h] *)\n")
    lines.append("rShearRate_Die_s1 := 1.624 * rEst_TotalThroughput_kgh;\n")
    lines.append("IF rShearRate_Die_s1 < 5.0 THEN\n")
    lines.append("    rShearRate_Die_s1 := 5.0;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Arrhenius Thermal Viscosity Shift Factor aT relative to T_ref = 240.0 deg C (513.15 K) *)\n")
    lines.append("(* aT = EXP( (Ea / R_gas) * (1/(T_melt + 273.15) - 1/513.15) ), R_gas = 0.008314 kJ/(mol*K) *)\n")
    lines.append("rTempCalc1 := rTMR3_Voted;\n")
    lines.append("IF rTempCalc1 < 120.0 THEN\n")
    lines.append("    rTempCalc1 := 120.0;\n")
    lines.append("ELSIF rTempCalc1 > 380.0 THEN\n")
    lines.append("    rTempCalc1 := 380.0;\n")
    lines.append("END_IF;\n")
    lines.append("rTempCalc2 := (rRecipe_ActivationEnergy_kJ / 0.008314) * ((1.0 / (rTempCalc1 + 273.15)) - (1.0 / 513.15));\n")
    lines.append("IF rTempCalc2 > 4.0 THEN\n")
    lines.append("    rTempCalc2 := 4.0;\n")
    lines.append("ELSIF rTempCalc2 < -4.0 THEN\n")
    lines.append("    rTempCalc2 := -4.0;\n")
    lines.append("END_IF;\n")
    lines.append("rArrheniusShift_aT := EXP(rTempCalc2);\n\n")

    lines.append("(* Cross-Carreau Apparent Melt Viscosity [Pa*s]: eta = eta0 * aT / (1 + (lambda * aT * gamma_dot)^(1 - n)) *)\n")
    lines.append("rTempCalc3 := 0.045 * rArrheniusShift_aT * rShearRate_Die_s1;\n")
    lines.append("IF rTempCalc3 < 0.001 THEN\n")
    lines.append("    rTempCalc3 := 0.001;\n")
    lines.append("END_IF;\n")
    lines.append("rTempCalc1 := EXPT(rTempCalc3, (1.0 - rRecipe_PowerLawIndex_n));\n")
    lines.append("rEst_MeltViscosity_Pas := (rRecipe_ZeroShearVisc_Pas * rArrheniusShift_aT) / (1.0 + rTempCalc1);\n")
    lines.append("IF rEst_MeltViscosity_Pas < 15.0 THEN\n")
    lines.append("    rEst_MeltViscosity_Pas := 15.0;\n")
    lines.append("ELSIF rEst_MeltViscosity_Pas > 15000.0 THEN\n")
    lines.append("    rEst_MeltViscosity_Pas := 15000.0;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Hagen-Poiseuille Die Plate Pressure Drop Estimate + Bagley Entrance Factor [bar] *)\n")
    lines.append("rDieHolePressureDrop_bar := 1.18 * (rEst_MeltViscosity_Pas * rShearRate_Die_s1 * 1.45E-4);\n\n")

    lines.append("(* Viscous Shear Dissipation & Specific Mechanical Energy (SME) [kW, kWh/kg] *)\n")
    lines.append("(* Shaft mechanical energy converted to viscous heat at 94% gearbox efficiency *)\n")
    lines.append("rViscousDissipation_kW := 0.94 * rAI_MotorPower_kW;\n")
    lines.append("IF rEst_TotalThroughput_kgh > 25.0 THEN\n")
    lines.append("    rEst_SpecificEnergy_kWhkg := rViscousDissipation_kW / rEst_TotalThroughput_kgh;\n")
    lines.append("ELSE\n")
    lines.append("    rEst_SpecificEnergy_kWhkg := 0.0;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Net 12-Zone Barrel Heat Flux Balance [kW] *)\n")
    lines.append("rBarrelNetHeatFlux_kW :=\n")
    for z in range(1, 13):
        op = " +" if z < 12 else ";"
        lines.append(f"    (0.32 * rAO_ZoneHeatDuty_{z:02d}_pct - 0.58 * rAO_ZoneCoolDuty_{z:02d}_pct){op}\n")
    lines.append("\n")

    # 2.2b 12-Zone Axial Screw Fill, Viscous Shear Heating & Melt Temperature Balance
    lines.append(section_comment("2.2b 12-Zone Axial Barrel Conduction, Convective Melt Transport & Shear Heating [kW, deg C]"))
    zone_weights = [
        (1,  0.02, 0.35), (2,  0.06, 0.55), (3,  0.18, 0.88), (4,  0.16, 0.92),
        (5,  0.09, 0.68), (6,  0.05, 0.45), (7,  0.11, 0.76), (8,  0.10, 0.72),
        (9,  0.04, 0.38), (10, 0.06, 0.78), (11, 0.07, 0.85), (12, 0.06, 0.94),
    ]
    for z, shear_frac, fill_scale in zone_weights:
        lines.append(f"(* Zone {z:02d} Local Channel Fill [%], Viscous Dissipation [kW] & Melt Convective Balance [deg C] *)\n")
        lines.append(f"arrZoneLocalFill_pct[{z}] := MIN(100.0, MAX(5.0, vecX_Hat[2] * {fill_scale:.2f}));\n")
        lines.append(f"arrZoneViscHeat_kW[{z}] := rViscousDissipation_kW * {shear_frac:.3f} * (arrZoneLocalFill_pct[{z}] / 100.0);\n")
        if z == 1:
            lines.append(f"rTempCalc1 := 25.0; (* Ambient polymer resin feed inlet temperature [deg C] *)\n")
        else:
            lines.append(f"rTempCalc1 := arrZoneMeltTempEst_degC[{z-1}];\n")
        lines.append(
            f"rTempCalc2 := ((rEst_TotalThroughput_kgh / 3600.0) * 2.15 * (rTempCalc1 - arrZoneMeltTempEst_degC[{z}])) + "
            f"arrZoneViscHeat_kW[{z}] + (0.45 * (rAI_ZoneTemp_{z:02d}_degC - arrZoneMeltTempEst_degC[{z}]));\n"
        )
        lines.append(f"arrZoneMeltTempEst_degC[{z}] := MIN(380.0, MAX(20.0, arrZoneMeltTempEst_degC[{z}] + (0.08 * rTempCalc2 * rDt)));\n\n")

    # 2.3 Underwater Pelletizer Cavitation & NPSH Observer
    lines.append(section_comment("2.3 Underwater Pelletizer Cavitation Index & Antoine NPSH Margin [m, -]"))
    lines.append("(* Antoine Vapor Pressure of Tempered Cutting Water [bar] at T_w [deg C] *)\n")
    lines.append("rTempCalc1 := rAI_PelletWaterTemp_degC;\n")
    lines.append("IF rTempCalc1 < 10.0 THEN\n")
    lines.append("    rTempCalc1 := 10.0;\n")
    lines.append("ELSIF rTempCalc1 > 120.0 THEN\n")
    lines.append("    rTempCalc1 := 120.0;\n")
    lines.append("END_IF;\n")
    lines.append("rWaterVaporPress_bar := (EXPT(10.0, 8.07131 - (1730.63 / (233.426 + rTempCalc1))) / 750.062);\n\n")

    lines.append("(* Cutter Blade Tip Speed [m/s]: D_cutter = 210 mm -> pi * 0.210 / 60 = 0.0109956 *)\n")
    lines.append("rKnifeTipSpeed_ms := 0.0109956 * ABS(rAI_KnifeSpeed_rpm);\n")
    lines.append("IF rKnifeTipSpeed_ms < 0.5 THEN\n")
    lines.append("    rKnifeTipSpeed_ms := 0.5;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Hydrodynamic Cavitation Number sigma = (P_chamber - P_vap) / (0.5 * rho * v_tip^2) *)\n")
    lines.append("(* Dynamic pressure in bar: 0.5 * 985 kg/m3 * v_tip^2 / 1e5 *)\n")
    lines.append("rTempCalc2 := (0.5 * 985.0 * rKnifeTipSpeed_ms * rKnifeTipSpeed_ms) / 100000.0;\n")
    lines.append("IF rTempCalc2 < 0.005 THEN\n")
    lines.append("    rTempCalc2 := 0.005;\n")
    lines.append("END_IF;\n")
    lines.append("rEst_CavitationIndex := (rAI_PelletChamber_bar - rWaterVaporPress_bar) / rTempCalc2;\n")
    lines.append("(* Pump Suction NPSH Margin [m H2O]: 1 bar = 10.197 m H2O *)\n")
    lines.append("rEst_NPSH_Margin_m := ((rAI_PelletWaterSupply_bar + 1.013 - rWaterVaporPress_bar) * 10.197) - 3.2;\n\n")

    lines.append("(* Online Melt Flow Index (MFI) Predictor & Single Pellet Dry Mass [g/10min, mg] *)\n")
    lines.append("(* Empirical inverse viscosity scaling calibrated for ASTM D1238 (2.16 kg @ 230 deg C) *)\n")
    lines.append("rEst_OnlineMFI_g10min := MIN(150.0, MAX(0.5, 5200.0 / (rEst_MeltViscosity_Pas + 25.0)));\n")
    lines.append("(* Single pellet dry mass = (MassFlow [mg/min]) / (96 die holes * 12 blades * KnifeSpeed [rpm]) *)\n")
    lines.append("IF rAI_KnifeSpeed_rpm > 100.0 THEN\n")
    lines.append("    rEst_PelletMass_mg := ((rEst_TotalThroughput_kgh * 1.0E6) / 60.0) / (96.0 * 12.0 * rAI_KnifeSpeed_rpm);\n")
    lines.append("ELSE\n")
    lines.append("    rEst_PelletMass_mg := 0.0;\n")
    lines.append("END_IF;\n\n")

    # 2.4 Populate Measured Output Vector vecY_Meas[1..8] and Input Vector vecU_Actual[1..8]
    lines.append(section_comment("2.4 Construct Measurement Vector y_meas[1..8] & Control Vector u_actual[1..8]"))
    lines.append("vecY_Meas[1] := rTMR3_Voted;                 (* Die adapter melt temperature [deg C] *)\n")
    lines.append("vecY_Meas[2] := (rEst_TotalThroughput_kgh / (0.095 * (ABS(rAI_ScrewSpeed_rpm) + 10.0))) * 10.0; (* Inferred fill [%] *)\n")
    lines.append("IF vecY_Meas[2] > 100.0 THEN vecY_Meas[2] := 100.0; END_IF;\n")
    lines.append("vecY_Meas[3] := rTMR1_Voted;                 (* 2oo3 voted die melt pressure [bar] *)\n")
    lines.append("vecY_Meas[4] := rEst_SpecificEnergy_kWhkg;   (* Specific Mechanical Energy [kWh/kg] *)\n")
    lines.append("vecY_Meas[5] := 0.45 * rTMR5_Voted;          (* Vacuum-correlated residual volatiles [ppm] *)\n")
    lines.append("vecY_Meas[6] := rEst_MeltViscosity_Pas;      (* Cross-Carreau melt viscosity [Pa*s] *)\n")
    lines.append("vecY_Meas[7] := rAI_PelletWaterTemp_degC;    (* Pelletizer chamber water temp [deg C] *)\n")
    lines.append("vecY_Meas[8] := (rEst_TotalThroughput_kgh / (rTMR4_Voted * 985.0 + 10.0)) * 100.0; (* Slurry solids [%] *)\n\n")

    lines.append("vecU_Actual[1] := rAI_ScrewSpeed_rpm;        (* Actual twin-screw speed [rpm] *)\n")
    lines.append("vecU_Actual[2] := rEst_TotalThroughput_kgh;  (* Actual gravimetric total feed [kg/h] *)\n")
    lines.append("vecU_Actual[3] := rBarrelNetHeatFlux_kW;     (* Actual 12-zone net barrel heat flux [kW] *)\n")
    lines.append("vecU_Actual[4] := (1013.0 - rTMR5_Voted) * 0.80; (* Effective devolatilization conductance [m3/h] *)\n")
    lines.append("vecU_Actual[5] := rAI_KnifeSpeed_rpm;        (* Actual pelletizer knife speed [rpm] *)\n")
    lines.append("vecU_Actual[6] := rTMR4_Voted;               (* 2oo3 voted pelletizer water flow [m3/h] *)\n")
    lines.append("vecU_Actual[7] := rAO_PelletHXCoolingValve_pct; (* Heat exchanger cooling valve [%] *)\n")
    lines.append("vecU_Actual[8] := rAI_KnifeHydPress_bar;     (* Knife hydraulic advance pressure [bar] *)\n\n")

    # 2.5 Explicit 8x8 y_hat = C * x_hat + D * u
    lines.append(section_comment("2.5 Explicit Unrolled 8x8 Output Prediction (y_hat = C * x_hat + D * u) & Innovation"))
    for i in range(1, 9):
        c_terms = [f"(matC[{i}, {j}] * vecX_Hat[{j}])" for j in range(1, 9)]
        d_terms = [f"(matD[{i}, {j}] * vecU_Actual[{j}])" for j in range(1, 9)]
        lines.append(f"vecY_Hat[{i}] :=\n")
        lines.append("    " + " +\n    ".join(c_terms) + " +\n")
        lines.append("    " + " +\n    ".join(d_terms) + ";\n")
        lines.append(f"vecErr_Obs[{i}] := vecY_Meas[{i}] - vecY_Hat[{i}];\n\n")

    # 2.6 Explicit 8x8 State Propagation x_next = A * x_hat + B * u + L * e_obs
    lines.append(section_comment("2.6 Explicit Unrolled 8x8 State-Space Update (x[k+1] = A*x[k] + B*u[k] + L*(y[k] - y_hat[k]))"))
    for i in range(1, 9):
        a_terms = [f"(matA[{i}, {j}] * vecX_Hat[{j}])" for j in range(1, 9)]
        b_terms = [f"(matB[{i}, {j}] * vecU_Actual[{j}])" for j in range(1, 9)]
        l_terms = [f"(matL[{i}, {j}] * vecErr_Obs[{j}])" for j in range(1, 9)]
        lines.append(f"(* State Row {i} Explicit 24-Term Cyber-Physical State Propagation *)\n")
        lines.append(f"vecX_Next[{i}] :=\n")
        lines.append("    " + " +\n    ".join(a_terms) + " +\n")
        lines.append("    " + " +\n    ".join(b_terms) + " +\n")
        lines.append("    " + " +\n    ".join(l_terms) + ";\n\n")

    # Commit observer bounds & update state
    lines.append("(* Commit Observer State Bounds & Update State Estimate vecX_Hat[1..8] *)\n")
    bounds = [
        (1, 20.0, 380.0),
        (2, 0.0, 100.0),
        (3, 0.0, 480.0),
        (4, 0.0, 1.5),
        (5, 0.0, 2000.0),
        (6, 10.0, 15000.0),
        (7, 15.0, 98.0),
        (8, 0.0, 35.0),
    ]
    for idx, lo, hi in bounds:
        lines.append(f"IF vecX_Next[{idx}] < {lo:.2f} THEN vecX_Hat[{idx}] := {lo:.2f}; ELSIF vecX_Next[{idx}] > {hi:.2f} THEN vecX_Hat[{idx}] := {hi:.2f}; ELSE vecX_Hat[{idx}] := vecX_Next[{idx}]; END_IF;\n")
    lines.append("\n")

    return "".join(lines)
