#!/usr/bin/env python3
"""
p3_state_space.py - Phase 2 Generator for FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff
Generates:
- 12-Extruder Loss-in-Weight continuous gravimetric mass-balance & screw gain observer
- Bubble geometry BUR, DDR, and online continuity mean gauge observer
- 12-Layer spiral mandrel radial melt temperature & non-Newtonian Arrhenius-power-law rheology observer
- Discrete cyber-physical 8x8 Luenberger state-space estimation (x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat))
"""

def generate_p3_state_space() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & 12-LAYER RADIAL MELT OBSERVER     *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    lines.append("(* --- 2.1 Twelve-Extruder Gravimetric Loss-in-Weight (LIW) Mass-Balance & Screw Gain Observer --- *)")
    lines.append("Obs_TotalThroughput_kgh := 0.0;")
    for idx in range(1, 13):
        lines.append(f"(* Extruder {idx:02d} Gravimetric & Volumetric Reconciliation [kg/h] *)")
        lines.append(f"IF (NOT Grav_RefillActive_{idx:02d}) AND (Ext_ScrewSpeed_FB_{idx:02d} > 5.0) AND (Grav_MassFlow_FB_{idx:02d} > 0.5) THEN")
        lines.append(f"    (* Recursive adaptation of specific volumetric pumping factor [kg/rev] *)")
        lines.append(f"    Ext_ScrewGain_kg_rev[{idx}] := (0.985 * Ext_ScrewGain_kg_rev[{idx}]) + (0.015 * (Grav_MassFlow_FB_{idx:02d} / (Ext_ScrewSpeed_FB_{idx:02d} * 60.0)));")
        lines.append(f"    IF Ext_ScrewGain_kg_rev[{idx}] < 0.05 THEN")
        lines.append(f"        Ext_ScrewGain_kg_rev[{idx}] := 0.05;")
        lines.append(f"    ELSIF Ext_ScrewGain_kg_rev[{idx}] > 12.0 THEN")
        lines.append(f"        Ext_ScrewGain_kg_rev[{idx}] := 12.0;")
        lines.append(f"    END_IF;")
        lines.append(f"    Spiral_LayerMassEst_kgh[{idx}] := (0.75 * Grav_MassFlow_FB_{idx:02d}) + (0.25 * Ext_ScrewGain_kg_rev[{idx}] * Ext_ScrewSpeed_FB_{idx:02d} * 60.0);")
        lines.append(f"ELSE")
        lines.append(f"    (* Hopper in pneumatic refill or low-speed mode: bumpless screw-model dead-reckoning *)")
        lines.append(f"    Spiral_LayerMassEst_kgh[{idx}] := Ext_ScrewGain_kg_rev[{idx}] * Ext_ScrewSpeed_FB_{idx:02d} * 60.0;")
        lines.append(f"END_IF;")
        lines.append(f"Obs_TotalThroughput_kgh := Obs_TotalThroughput_kgh + Spiral_LayerMassEst_kgh[{idx}];")
        lines.append("")

    lines.append("(* Compute Actual Layer Mass Fractions [%] and Individual Layer Micrometer Thicknesses [um] *)")
    lines.append("IF Obs_TotalThroughput_kgh > 1.0 THEN")
    for idx in range(1, 13):
        lines.append(f"    Spiral_LayerFracAct_pct[{idx}] := 100.0 * (Spiral_LayerMassEst_kgh[{idx}] / Obs_TotalThroughput_kgh);")
    lines.append("ELSE")
    for idx in range(1, 13):
        lines.append(f"    Spiral_LayerFracAct_pct[{idx}] := LayerRatio_SP_{idx:02d};")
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
    for idx in range(1, 13):
        lines.append(f"IF Target_MeltDensity_kgm3 > 100.0 THEN")
        lines.append(f"    Spiral_LayerThickEst_um[{idx}] := Obs_MeanGauge_um * (Spiral_LayerFracAct_pct[{idx}] / 100.0) * (Target_MeltDensity_kgm3 / MAX(500.0, LayerPolymerDensity_{idx:02d}));")
        lines.append(f"ELSE")
        lines.append(f"    Spiral_LayerThickEst_um[{idx}] := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"Layer_EstThickness_um_{idx:02d} := Spiral_LayerThickEst_um[{idx}];")
    lines.append("")

    lines.append("(* --- 2.3 Twelve-Layer Spiral Mandrel Radial Melt Temperature & Viscous Shear Observer [deg C] --- *)")
    rheo = [
        (1, 24000.0, 0.38, 4500.0, 493.15, 0.048, "Layer 01 Outer Skin Gloss HDPE/mLLDPE"),
        (2, 22000.0, 0.40, 4400.0, 488.15, 0.045, "Layer 02 Sub-Skin PE/PCR Blend"),
        (3, 16500.0, 0.45, 4600.0, 488.15, 0.042, "Layer 03 Outer Tie MAH-g-LLDPE"),
        (4, 29500.0, 0.58, 6100.0, 513.15, 0.039, "Layer 04 Secondary Gas Barrier PA6/PA66"),
        (5, 16500.0, 0.45, 4600.0, 488.15, 0.036, "Layer 05 Intermediate Tie MAH-g-PE"),
        (6, 34500.0, 0.62, 6800.0, 498.15, 0.033, "Layer 06 Primary Oxygen Barrier EVOH-32"),
        (7, 31000.0, 0.60, 6500.0, 503.15, 0.030, "Layer 07 Functional Core Ionomer/EVOH-38"),
        (8, 16500.0, 0.45, 4600.0, 488.15, 0.027, "Layer 08 Intermediate Tie MAH-g-PE"),
        (9, 30000.0, 0.57, 6100.0, 513.15, 0.024, "Layer 09 Structural Core Barrier PA6"),
        (10, 16500.0, 0.45, 4600.0, 488.15, 0.021, "Layer 10 Inner Tie MAH-g-PE"),
        (11, 21000.0, 0.40, 4400.0, 488.15, 0.018, "Layer 11 Sub-Skin Polyolefin Core"),
        (12, 18500.0, 0.42, 4200.0, 488.15, 0.015, "Layer 12 Inner Sealant Metallocene"),
    ]
    for idx, K0, n_pow, EaR, Tref, R_ch, desc in rheo:
        z_die = idx * 6
        lines.append(f"(* Layer {idx:02d} ({desc}): Arrhenius-Power-Law Viscosity & Viscous Dissipation *)")
        lines.append(f"Spiral_LayerShearRate_s1[{idx}] := (4.0 * (Spiral_LayerMassEst_kgh[{idx}] / (3600.0 * MAX(500.0, LayerPolymerDensity_{idx:02d})))) / (PI_CONST * {R_ch**3:.8e});")
        lines.append(f"IF Spiral_LayerShearRate_s1[{idx}] < 0.5 THEN")
        lines.append(f"    Spiral_LayerShearRate_s1[{idx}] := 0.5;")
        lines.append(f"END_IF;")
        lines.append(f"Spiral_LayerViscosity_Pas[{idx}] := {K0:.1f} * EXP({EaR:.1f} * ((1.0 / (MAX(120.0, Spiral_LayerTempEst_C[{idx}]) + 273.15)) - (1.0 / {Tref:.2f}))) * EXPT(Spiral_LayerShearRate_s1[{idx}], {n_pow - 1.0:.4f});")
        lines.append(f"Spiral_LayerShearHeat_W[{idx}] := Spiral_LayerViscosity_Pas[{idx}] * Spiral_LayerShearRate_s1[{idx}] * Spiral_LayerShearRate_s1[{idx}] * 0.00042;")
        lines.append(f"(* Conduction heat transfer from die channel zone {z_die:02d} + shear heat generation *)")
        lines.append(f"Spiral_LayerTempEst_C[{idx}] := (0.970 * Spiral_LayerTempEst_C[{idx}]) + (0.025 * Zone_Temp_FB_{z_die:02d}) + (0.005 * Ext_MeltTemp_FB_{idx:02d}) + (Spiral_LayerShearHeat_W[{idx}] * 0.0000085 * dt_s);")
        lines.append("")

    lines.append("(* Publish Reconciled Barrier Layer Melt Temperatures *)")
    lines.append("Obs_EVOH_MeltTemp_C := Spiral_LayerTempEst_C[6];")
    lines.append("Obs_PA_MeltTemp_C := Spiral_LayerTempEst_C[9];")
    lines.append("")

    lines.append("(* --- 2.4 Cyber-Physical 8x8 Luenberger State-Space Observer Estimation --- *)")
    lines.append("(* Reconcile Measured Output Vector y_meas[1..8] Deviations from Operational Centerline *)")
    lines.append("SS_y_meas[1] := Obs_TotalThroughput_kgh - Target_TotalThroughput_kgh; (* Output 1: Mass Flow Dev [kg/h] *)")
    lines.append("SS_y_meas[2] := Voted_DiePress_bar - 320.0;                       (* Output 2: Die Pressure Dev [bar] *)")
    lines.append("SS_y_meas[3] := Voted_IBCPress_Pa - Target_IBC_Pressure_Pa;         (* Output 3: IBC Pressure Dev [Pa] *)")
    lines.append("SS_y_meas[4] := Voted_BubbleDia_mm - ((2.0 * Target_Layflat_mm) / PI_CONST); (* Output 4: Bubble Diameter Dev [mm] *)")
    lines.append("SS_y_meas[5] := AirRing_FrostLine_FB_mm - Target_FrostLine_mm;     (* Output 5: Frost-Line Height Dev [mm] *)")
    lines.append("SS_y_meas[6] := Obs_MeanGauge_um - Target_TotalGauge_um;            (* Output 6: Film Gauge Dev [um] *)")
    lines.append("SS_y_meas[7] := Obs_EVOH_MeltTemp_C - LayerMeltTemp_SP_06;          (* Output 7: EVOH Core Melt Temp Dev [deg C] *)")
    lines.append("SS_y_meas[8] := HaulOff_WebTension_FB_N - Target_WebTension_N;      (* Output 8: Haul-Off Web Tension Dev [N] *)")
    lines.append("")

    lines.append("(* Calculate Output Prediction y_est = C * x + D * u and Innovation Residual (y_meas - y_est) *)")
    for r in range(1, 9):
        c_terms = " + ".join([f"(SS_C[{r},{j}] * SS_x[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(SS_D[{r},{c}] * SS_u[{c}])" for c in range(1, 7)])
        lines.append(f"SS_y_est[{r}] := {c_terms} + {d_terms};")
        lines.append(f"SS_y_err[{r}] := SS_y_meas[{r}] - SS_y_est[{r}];")
    lines.append("")

    lines.append("(* Propagate Discrete Cyber-Physical State Estimate: x[k+1] = A * x[k] + B * u[k] + L * y_err[k] *)")
    for r in range(1, 9):
        a_terms = " + ".join([f"(SS_A[{r},{j}] * SS_x[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(SS_B[{r},{c}] * SS_u[{c}])" for c in range(1, 7)])
        l_terms = " + ".join([f"(SS_L[{r},{j}] * SS_y_err[{j}])" for j in range(1, 9)])
        lines.append(f"SS_x_pred[{r}] := {a_terms} + {b_terms} + {l_terms};")
    for r in range(1, 9):
        lines.append(f"SS_x[{r}] := SS_x_pred[{r}];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p3_state_space()
    print(f"Generated p3_state_space length: {len(content):,} characters")
