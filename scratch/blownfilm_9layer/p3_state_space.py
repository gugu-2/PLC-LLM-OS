#!/usr/bin/env python3
"""
Module 3: Phase 2 — First-Principles Cyber-Physical State-Space Estimation,
9-Layer Spiral Mandrel Radial Melt Temperature Observer, and Gravimetric Mass Balance.
"""

def generate_p3_state_space() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 9-LAYER RADIAL MELT OBSERVER      *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    lines.append("(* --- 2.1 Nine-Extruder Gravimetric Loss-in-Weight (LIW) Mass-Balance & Screw Gain Observer --- *)")
    lines.append("Obs_TotalThroughput_kgh := 0.0;")
    for idx in range(1, 10):
        lines.append(f"(* Extruder {idx} Gravimetric & Volumetric Reconciliation [kg/h] *)")
        lines.append(f"IF (NOT Grav_RefillActive_{idx}) AND (Ext_ScrewSpeed_FB_{idx} > 5.0) AND (Grav_MassFlow_FB_{idx} > 0.5) THEN")
        lines.append(f"    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)")
        lines.append(f"    Ext_ScrewGain_kg_rev[{idx}] := (0.985 * Ext_ScrewGain_kg_rev[{idx}]) + (0.015 * (Grav_MassFlow_FB_{idx} / (Ext_ScrewSpeed_FB_{idx} * 60.0)));")
        lines.append(f"    IF Ext_ScrewGain_kg_rev[{idx}] < 0.05 THEN")
        lines.append(f"        Ext_ScrewGain_kg_rev[{idx}] := 0.05;")
        lines.append(f"    ELSIF Ext_ScrewGain_kg_rev[{idx}] > 12.0 THEN")
        lines.append(f"        Ext_ScrewGain_kg_rev[{idx}] := 12.0;")
        lines.append(f"    END_IF;")
        lines.append(f"    Spiral_LayerMassEst_kgh[{idx}] := (0.75 * Grav_MassFlow_FB_{idx}) + (0.25 * Ext_ScrewGain_kg_rev[{idx}] * Ext_ScrewSpeed_FB_{idx} * 60.0);")
        lines.append(f"ELSE")
        lines.append(f"    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)")
        lines.append(f"    Spiral_LayerMassEst_kgh[{idx}] := Ext_ScrewGain_kg_rev[{idx}] * Ext_ScrewSpeed_FB_{idx} * 60.0;")
        lines.append(f"END_IF;")
        lines.append(f"Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[{idx}];")
        lines.append("")

    lines.append("(* Compute Actual Layer Mass Fractions [%] and Individual Layer Micrometer Thicknesses [um] *)")
    lines.append("IF Obs_TotalThroughput_kgh > 1.0 THEN")
    for idx in range(1, 10):
        lines.append(f"    Spiral_LayerFracAct_pct[{idx}] := 100.0 * (Spiral_LayerMassEst_kgh[{idx}] / Obs_TotalThroughput_kgh);")
    lines.append("ELSE")
    for idx in range(1, 10):
        lines.append(f"    Spiral_LayerFracAct_pct[{idx}] := LayerRatio_SP_{idx};")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- 2.2 Bubble Geometry, Blow-Up Ratio (BUR), Draw-Down Ratio (DDR) & Ultrasonic Fusion --- *)")
    lines.append("Obs_LayflatWidth_mm := 0.5 * PI_CONST * Voted_BubbleDia_mm;")
    lines.append("IF Target_DieDiameter_mm > 10.0 THEN")
    lines.append("    Obs_BlowUpRatio := Voted_BubbleDia_mm / Target_DieDiameter_mm;")
    lines.append("ELSE")
    lines.append("    Obs_BlowUpRatio := 1.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Mass-Conservation Continuity Mean Film Gauge Estimate [um] *)")
    lines.append("IF (Voted_LineSpeed_mpm > 0.5) AND (Obs_LayflatWidth_mm > 50.0) AND (Target_MeltDensity_kgm3 > 100.0) THEN")
    lines.append("    (* Q [kg/h] = rho [kg/m3] * (2 * Layflat [m]) * (Gauge [m]) * (V_line [m/min] * 60) *)")
    lines.append("    Obs_MeanGauge_um := (Obs_TotalThroughput_kgh * 1.0E9) / (Target_MeltDensity_kgm3 * (2.0 * Obs_LayflatWidth_mm) * (Voted_LineSpeed_mpm * 60.0));")
    lines.append("ELSE")
    lines.append("    Obs_MeanGauge_um := GaugeScan_MeanRaw_um;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Blend Continuity Gauge with Capacitive Scanner Mean Gauge *)")
    lines.append("IF GaugeScan_MeanRaw_um > 5.0 THEN")
    lines.append("    Obs_MeanGauge_um := (0.35 * Obs_MeanGauge_um) + (0.65 * GaugeScan_MeanRaw_um);")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF (Obs_MeanGauge_um > 1.0) AND (Obs_BlowUpRatio > 0.2) THEN")
    lines.append("    (* Die gap assumed 2.2 mm = 2200 um nominal *)")
    lines.append("    Obs_DrawDownRatio := 2200.0 / (Obs_MeanGauge_um * Obs_BlowUpRatio);")
    lines.append("ELSE")
    lines.append("    Obs_DrawDownRatio := 1.0;")
    lines.append("END_IF;")
    lines.append("")
    for idx in range(1, 10):
        lines.append(f"IF Target_MeltDensity_kgm3 > 100.0 THEN")
        lines.append(f"    Spiral_LayerThickEst_um[{idx}] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[{idx}] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_{idx}));")
        lines.append(f"ELSE")
        lines.append(f"    Spiral_LayerThickEst_um[{idx}] := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"Layer_EstThickness_um_{idx} := Spiral_LayerThickEst_um[{idx}];")
    lines.append("")

    lines.append("(* --- 2.3 Nine-Layer Spiral Mandrel Radial Melt Temperature & Viscous Shear Observer [deg C] --- *)")
    # Realistic polymer rheology parameters per layer (K_0 [Pa*s^n], power-law n [-], E_a/R [K], T_ref [K], channel radius [m])
    rheo = [
        (1, 18500.0, 0.42, 4200.0, 488.15, 0.018, "Inner Sealant mLLDPE"),
        (2, 21000.0, 0.40, 4400.0, 488.15, 0.022, "Sub-Skin LLDPE"),
        (3, 16500.0, 0.45, 4600.0, 488.15, 0.025, "Outer Tie MAH-PE"),
        (4, 29500.0, 0.58, 6100.0, 513.15, 0.028, "Structural PA6"),
        (5, 34000.0, 0.62, 6800.0, 498.15, 0.031, "Core EVOH-32 Barrier"),
        (6, 29500.0, 0.58, 6100.0, 513.15, 0.034, "Inner PA6"),
        (7, 16500.0, 0.45, 4600.0, 488.15, 0.037, "Inner Tie MAH-PE"),
        (8, 22500.0, 0.39, 4300.0, 483.15, 0.041, "Bulk Core LDPE/LLDPE"),
        (9, 24000.0, 0.38, 4500.0, 493.15, 0.045, "Outer Gloss HDPE/LDPE"),
    ]
    for idx, K0, n_pow, EaR, Tref, R_ch, desc in rheo:
        z_die = idx * 6
        lines.append(f"(* Layer {idx} ({desc}): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)")
        lines.append(f"Spiral_LayerShearRate_s1[{idx}] := (4.0 * (Spiral_LayerMassEst_kgh[{idx}] / (3600.0 * MAX(500.0, LayerPolymerDensity_{idx})))) / (PI_CONST * {R_ch**3:.8e});")
        lines.append(f"IF Spiral_LayerShearRate_s1[{idx}] < 0.5 THEN")
        lines.append(f"    Spiral_LayerShearRate_s1[{idx}] := 0.5;")
        lines.append(f"END_IF;")
        lines.append(f"Spiral_LayerViscosity_Pas[{idx}] := {K0:.1f} * EXP({EaR:.1f} * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[{idx}]) + 273.15)) - (1.0 / {Tref:.2f}))) * EXPT(Spiral_LayerShearRate_s1[{idx}], {n_pow - 1.0:.4f});")
        lines.append(f"Spiral_LayerShearHeat_W[{idx}] := Spiral_LayerViscosity_Pas[{idx}] * Spiral_LayerShearRate_s1[{idx}] * Spiral_LayerShearRate_s1[{idx}] * 0.00042;")
        lines.append(f"(* Radial thermal energy balance with adjacent spiral channels and die steel zone {z_die:02d} *)")
        if idx == 1:
            lines.append(f"Spiral_LayerTempEst_C[1] := Spiral_LayerTempEst_C[1] + dt_s * (")
            lines.append(f"    0.18 * (Ext_MeltTemp_FB_1 - Spiral_LayerTempEst_C[1]) +")
            lines.append(f"    0.09 * (Zone_Temp_FB_{z_die:02d} - Spiral_LayerTempEst_C[1]) +")
            lines.append(f"    0.045 * (Spiral_LayerTempEst_C[2] - Spiral_LayerTempEst_C[1]) +")
            lines.append(f"    0.0012 * Spiral_LayerShearHeat_W[1]);")
        elif idx == 9:
            lines.append(f"Spiral_LayerTempEst_C[9] := Spiral_LayerTempEst_C[9] + dt_s * (")
            lines.append(f"    0.18 * (Ext_MeltTemp_FB_9 - Spiral_LayerTempEst_C[9]) +")
            lines.append(f"    0.09 * (Zone_Temp_FB_{z_die:02d} - Spiral_LayerTempEst_C[9]) +")
            lines.append(f"    0.045 * (Spiral_LayerTempEst_C[8] - Spiral_LayerTempEst_C[9]) +")
            lines.append(f"    0.0012 * Spiral_LayerShearHeat_W[9]);")
        else:
            lines.append(f"Spiral_LayerTempEst_C[{idx}] := Spiral_LayerTempEst_C[{idx}] + dt_s * (")
            lines.append(f"    0.18 * (Ext_MeltTemp_FB_{idx} - Spiral_LayerTempEst_C[{idx}]) +")
            lines.append(f"    0.08 * (Zone_Temp_FB_{z_die:02d} - Spiral_LayerTempEst_C[{idx}]) +")
            lines.append(f"    0.042 * (Spiral_LayerTempEst_C[{idx-1}] - Spiral_LayerTempEst_C[{idx}]) +")
            lines.append(f"    0.042 * (Spiral_LayerTempEst_C[{idx+1}] - Spiral_LayerTempEst_C[{idx}]) +")
            lines.append(f"    0.0012 * Spiral_LayerShearHeat_W[{idx}]);")
        lines.append("")

    lines.append("Obs_EVOH_MeltTemp_C := Spiral_LayerTempEst_C[5];")
    lines.append("")

    lines.append("(* --- 2.4 Full 8x8 Discrete Cyber-Physical State-Space Luenberger Observer --- *)")
    lines.append("(* Construct Physical Measurement Deviation Vector y_meas[1..8] relative to Operating Setpoint *)")
    lines.append("SS_y_meas[1] := Obs_TotalThroughput_kgh - Target_TotalThroughput_kgh;  (* Mass Flow Deviation [kg/h] *)")
    lines.append("SS_y_meas[2] := Voted_DiePress_bar - 265.0;                              (* Nominal Die Pressure 265 [bar] *)")
    lines.append("SS_y_meas[3] := Voted_IBCPress_Pa - Target_IBC_Pressure_Pa;              (* IBC Pressure Deviation [Pa] *)")
    lines.append("SS_y_meas[4] := Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST); (* Bubble Dia Deviation [mm] *)")
    lines.append("SS_y_meas[5] := AirRing_FrostLine_FB_mm - Target_FrostLine_mm;           (* Frost-Line Height Deviation [mm] *)")
    lines.append("SS_y_meas[6] := Obs_MeanGauge_um - Target_TotalGauge_um;                 (* Film Thickness Deviation [um] *)")
    lines.append("SS_y_meas[7] := Obs_EVOH_MeltTemp_C - LayerMeltTemp_SP_5;                (* EVOH Core Temp Deviation [deg C] *)")
    lines.append("SS_y_meas[8] := HaulOff_WebTension_FB_N - Target_WebTension_N;           (* Haul-Off Web Tension Deviation [N] *)")
    lines.append("")

    lines.append("(* Explicit Unrolled Output Prediction: y_hat[k] = C * x[k] + D * u[k] *)")
    for p in range(1, 9):
        c_terms = " + ".join([f"(SS_C[{p},{j}] * SS_x[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(SS_D[{p},{m}] * SS_u[{m}])" for m in range(1, 7)])
        lines.append(f"SS_y_hat[{p}] :=")
        lines.append(f"    {c_terms} +")
        lines.append(f"    {d_terms};")
    lines.append("")

    lines.append("(* Explicit Observer Innovation Vector: e[k] = y_meas[k] - y_hat[k] *)")
    for p in range(1, 9):
        lines.append(f"SS_e_innov[{p}] := SS_y_meas[{p}] - SS_y_hat[{p}];")
    lines.append("")

    lines.append("(* Explicit Unrolled State Propagation: x[k+1] = A * x[k] + B * u[k] + L * e[k] *)")
    for r in range(1, 9):
        a_terms = " +\n    ".join([f"(SS_A[{r},{j}] * SS_x[{j}])" for j in range(1, 9)])
        b_terms = " +\n    ".join([f"(SS_B[{r},{m}] * SS_u[{m}])" for m in range(1, 7)])
        l_terms = " +\n    ".join([f"(SS_L[{r},{n}] * SS_e_innov[{n}])" for n in range(1, 9)])
        lines.append(f"(* State x[{r}] Next-Step Propagation *)")
        lines.append(f"SS_x_next[{r}] :=")
        lines.append(f"    {a_terms} +")
        lines.append(f"    {b_terms} +")
        lines.append(f"    {l_terms};")
        lines.append("")

    lines.append("(* Latch Updated State Vector with Physical Anti-Divergence Bounds *)")
    state_bounds = [
        (1, -250.0, 250.0, "[kg/h]"),
        (2, -120.0, 120.0, "[bar]"),
        (3, -350.0, 350.0, "[Pa]"),
        (4, -200.0, 200.0, "[mm]"),
        (5, -250.0, 250.0, "[mm]"),
        (6,  -50.0,  50.0, "[um]"),
        (7,  -35.0,  35.0, "[deg C]"),
        (8, -250.0, 250.0, "[N]"),
    ]
    for r, lo, hi, unit in state_bounds:
        lines.append(f"IF SS_x_next[{r}] < {lo:.1f} THEN")
        lines.append(f"    SS_x[{r}] := {lo:.1f}; (* Lower clamp {unit} *)")
        lines.append(f"ELSIF SS_x_next[{r}] > {hi:.1f} THEN")
        lines.append(f"    SS_x[{r}] := {hi:.1f}; (* Upper clamp {unit} *)")
        lines.append(f"ELSE")
        lines.append(f"    SS_x[{r}] := SS_x_next[{r}];")
        lines.append(f"END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_p3_state_space()
    print(f"p3_state_space length: {len(text):,} chars")
