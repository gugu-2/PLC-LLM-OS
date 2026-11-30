# scratch/castfilm_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer & State-Space Engine
Includes:
1. Discrete State-Space Matrix Multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])
2. Cyber-Physical Innovation & Kalman State Observer Correction
3. 64-Zone Cross-Direction (CD) Thermal Bolt Expansion & Flexible Die Lip Orifice Model
4. Polymer Melt Hydrodynamics: Draw Resonance Stability & Neck-In Contraction
5. Cast Roll Convective Heat Transfer & Avrami Crystallization Kinetics
6. Web Tension Elastic Modulus & Poisson Ratio Contraction Model
"""

def generate_phase3_observer() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER   *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("(* System Model Matrix Initialization on Cold Start *)")
    lines.append("IF NOT bSystemInitialized THEN")
    lines.append("    (* 8x8 Discrete Dynamics Matrix A (Sample time Ts = 20 ms) *)")
    A_vals = [
        [0.9850, -0.0120, -0.0450,  0.0200, -0.0050,  0.0000, -0.0080,  0.0010],
        [0.0000,  0.9420,  0.0000,  0.0000,  0.0000, -0.0850,  0.0000, -0.0020],
        [0.0000,  0.0000,  0.9650,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0050,  0.0020,  0.0850,  0.9120,  0.0000,  0.0000,  0.0000, -0.0150],
        [-0.010,  0.0080,  0.1250,  0.0450,  0.9350,  0.0000,  0.0120, -0.0350],
        [0.0000,  0.0540,  0.0000,  0.0000,  0.0000,  0.8950,  0.0000,  0.0000],
        [0.0250, -0.0150,  0.0820,  0.0000, -0.0350,  0.0000,  0.9580,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9200]
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    rMatrix_A[{r+1}, {c+1}] := {A_vals[r][c]:.4f};")
    lines.append("")

    lines.append("    (* 8x4 Input Coupling Matrix B *)")
    B_vals = [
        [-0.0820,  0.0010,  0.0950,  0.0000],
        [-0.0250, -0.0050,  0.0120, -0.0750],
        [ 0.1450,  0.0000, -0.0650,  0.0000],
        [ 0.0550, -0.0320,  0.0100,  0.0000],
        [ 0.0920, -0.0650, -0.0450,  0.0000],
        [ 0.0350,  0.0000,  0.0000,  0.1120],
        [ 0.1250,  0.0000, -0.0220,  0.0000],
        [ 0.0000, -0.1650,  0.0000,  0.0000]
    ]
    for r in range(8):
        for c in range(4):
            lines.append(f"    rMatrix_B[{r+1}, {c+1}] := {B_vals[r][c]:.4f};")
    lines.append("")

    lines.append("    (* 4x8 Observation Matrix C *)")
    C_vals = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000]
    ]
    for r in range(4):
        for c in range(8):
            lines.append(f"    rMatrix_C[{r+1}, {c+1}] := {C_vals[r][c]:.4f};")
    lines.append("")

    lines.append("    (* 4x4 Direct Feedthrough Matrix D *)")
    for r in range(4):
        for c in range(4):
            lines.append(f"    rMatrix_D[{r+1}, {c+1}] := 0.0000;")
    lines.append("")

    lines.append("    (* 8x4 Kalman Observer Filter Gain Matrix L *)")
    L_vals = [
        [0.2850, 0.0020, 0.0120, 0.0000],
        [0.0010, 0.3150, 0.0000, 0.0010],
        [0.0450, 0.0000, 0.0250, 0.0000],
        [0.0180, 0.0050, 0.0080, 0.0150],
        [0.0220, 0.0040, 0.0140, 0.0320],
        [0.0000, 0.0850, 0.0000, 0.0000],
        [0.0150, 0.0000, 0.2950, 0.0000],
        [0.0000, 0.0010, 0.0000, 0.3450]
    ]
    for r in range(8):
        for c in range(4):
            lines.append(f"    rMatrix_KalmanGain[{r+1}, {c+1}] := {L_vals[r][c]:.4f};")
    lines.append("")

    lines.append("    (* Spatial Conduction Kernel Weights for 64-Zone Thermal Coupling *)")
    lines.append("    rDieLip_ThermalCouplingMatrix[1] := 0.520; (* Self Node Weight w0 *)")
    lines.append("    rDieLip_ThermalCouplingMatrix[2] := 0.180; (* 1st Neighbor Weight w1 *)")
    lines.append("    rDieLip_ThermalCouplingMatrix[3] := 0.180; (* 1st Neighbor Weight w1 *)")
    lines.append("    rDieLip_ThermalCouplingMatrix[4] := 0.060; (* 2nd Neighbor Weight w2 *)")
    lines.append("    rDieLip_ThermalCouplingMatrix[5] := 0.060; (* 2nd Neighbor Weight w2 *)")
    lines.append("")

    lines.append("    (* Initial Cold State Vector Setup *)")
    lines.append("    rState_x[1] := rTargetFilmThickness_um;       (* x1: Film Thickness [um] *)")
    lines.append("    rState_x[2] := rTargetCastRollTemp_degC;       (* x2: Cast Roll Temp [deg C] *)")
    lines.append("    rState_x[3] := 25.0;                          (* x3: Draw Ratio [-] *)")
    lines.append("    rState_x[4] := 0.01;                          (* x4: Draw Resonance Amp [-] *)")
    lines.append("    rState_x[5] := 18.5;                          (* x5: Web Neck-In Width Loss [mm] *)")
    lines.append("    rState_x[6] := 125.0;                         (* x6: Heat Flux [kW/m2] *)")
    lines.append("    rState_x[7] := 18.2;                          (* x7: Primary Tensile Stress [MPa] *)")
    lines.append("    rState_x[8] := rTargetVacuumDepression_mbar;   (* x8: Vacuum Depression [mbar] *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Input Vector u[k] Mapping from Physical Plant Variables *)")
    lines.append("rInput_u[1] := rCastRoll_ActualSpeed_mpm;       (* u1: Cast Roll Speed [m/min] *)")
    lines.append("rInput_u[2] := rVacuumBox_BlowerSpeed_Hz;       (* u2: Vacuum Blower Freq [Hz] *)")
    lines.append("rInput_u[3] := rFilm_TotalMeltFlowRate_kgh;     (* u3: Aggregated Melt Flow [kg/h] *)")
    lines.append("rInput_u[4] := rChillWater_FlowRate_m3h;        (* u4: Chill Water Flow [m3/h] *)")
    lines.append("")

    lines.append("(* Plant Measurement Output Vector y_meas Mapping *)")
    lines.append("rState_y[1] := rVoted_Thickness_um;             (* y1: Thickness [um] *)")
    lines.append("rState_y[2] := rVoted_CastRollTemp_degC;         (* y2: Cast Roll Temp [deg C] *)")
    lines.append("rState_y[3] := rVoted_WebTension_N * 0.0404;     (* y3: Web Tension Converted to Stress [MPa] *)")
    lines.append("rState_y[4] := rVoted_VacuumPressure_mbar;       (* y4: Vacuum Manometer [mbar] *)")
    lines.append("")

    lines.append("(* --- SECTION 2.1: FORWARD DISCRETE STATE PROPAGATION (x_pred = A*x + B*u) --- *)")
    for i in range(8):
        terms_A = " + ".join([f"(rMatrix_A[{i+1}, {j+1}] * rState_x[{j+1}])" for j in range(8)])
        terms_B = " + ".join([f"(rMatrix_B[{i+1}, {m+1}] * rInput_u[{m+1}])" for m in range(4)])
        lines.append(f"rState_x_pred[{i+1}] := {terms_A} + {terms_B};")
    lines.append("")

    lines.append("(* --- SECTION 2.2: PREDICTED OUTPUT VECTOR COMPUTATION (y_pred = C*x_pred + D*u) --- *)")
    for i in range(4):
        terms_C = " + ".join([f"(rMatrix_C[{i+1}, {j+1}] * rState_x_pred[{j+1}])" for j in range(8)])
        lines.append(f"rState_y_pred[{i+1}] := {terms_C};")
    lines.append("")

    lines.append("(* --- SECTION 2.3: CYBER-PHYSICAL INNOVATION ERROR COMPUTATION (e_y = y_meas - y_pred) --- *)")
    for i in range(4):
        lines.append(f"rInnovation_y[{i+1}] := rState_y[{i+1}] - rState_y_pred[{i+1}];")
    lines.append("")

    lines.append("(* --- SECTION 2.4: KALMAN FILTER STATE CORRECTION (x_corrected = x_pred + L * e_y) --- *)")
    for i in range(8):
        terms_L = " + ".join([f"(rMatrix_KalmanGain[{i+1}, {m+1}] * rInnovation_y[{m+1}])" for m in range(4)])
        lines.append(f"rState_x_corrected[{i+1}] := rState_x_pred[{i+1}] + {terms_L};")
        lines.append(f"rState_x[{i+1}] := rState_x_corrected[{i+1}];")
    lines.append("")

    lines.append("(* --- SECTION 2.5: 64-ZONE CROSS-DIRECTION THERMAL EXPANSION BOLT DIE LIP GAP MODEL --- *)")
    lines.append("rBolt_Alpha_Expansion        := 0.0000132;   (* Coefficient of Thermal Expansion [1/deg C] *)")
    lines.append("rBolt_Length_mm              := 120.0;       (* Effective Expanding Bolt Length [mm] *)")
    lines.append("rDieSteel_ElasticModulus_GPa := 210.0;       (* Tool Steel Elasticity [GPa] *)")
    lines.append("rMelt_PressureExpansionCoeff := 0.245;       (* Die Lip Hydrodynamic Deflection Factor [um/bar] *)")
    lines.append("rDieLip_NominalGap_um        := 800.0;       (* Zero-Power Reference Orifice Clearance [um] *)")
    lines.append("rZoneWidth_mm                := 39.0625;     (* 2,500 mm Web Divided by 64 Bolt Zones [mm] *)")
    lines.append("")

    lines.append("(* 64-Zone Cross-Direction Thermal Expansion, Orifice Gap & Profile Prediction *)")
    for i in range(1, 65):
        im2 = max(1, i - 2)
        im1 = max(1, i - 1)
        ip1 = min(64, i + 1)
        ip2 = min(64, i + 2)
        lines.append(f"(* Zone {i:02d} Thermal Conduction, Mechanical Expansion & Gap *)")
        lines.append(f"rBolt_Temp_Filtered[{i}] := (rThermalBolt_TempZone_{i:02d} * 0.52) + ((rThermalBolt_TempZone_{im1:02d} + rThermalBolt_TempZone_{ip1:02d}) * 0.18) + ((rThermalBolt_TempZone_{im2:02d} + rThermalBolt_TempZone_{ip2:02d}) * 0.06);")
        lines.append(f"rThermalBolt_Expansion_um[{i}] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[{i}] - 20.0) * 1000.0;")
        lines.append(f"rDieLip_EffectiveGap_um[{i}] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[{i}] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));")
        lines.append(f"IF (rDieLip_EffectiveGap_um[{i}] < 150.0) THEN rDieLip_EffectiveGap_um[{i}] := 150.0; ELSIF (rDieLip_EffectiveGap_um[{i}] > 1500.0) THEN rDieLip_EffectiveGap_um[{i}] := 1500.0; END_IF;")
        lines.append(f"rPolymer_FlowFraction[{i}] := (rDieLip_EffectiveGap_um[{i}] / 800.0) * (rDieLip_EffectiveGap_um[{i}] / 800.0) * (rDieLip_EffectiveGap_um[{i}] / 800.0);")
        lines.append(f"IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[{i}] := (rTargetFilmThickness_um * rPolymer_FlowFraction[{i}]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[{i}] := rTargetFilmThickness_um; END_IF;")
        lines.append(f"rCD_Thickness_Error_um[{i}] := rBetaGauge_ProfileZone_{i:02d} - rTargetFilmThickness_um;")
        lines.append("")

    lines.append("(* --- SECTION 2.6: POLYMER MELT HYDRODYNAMICS, DRAW RESONANCE & NECK-IN PHENOMENA --- *)")
    lines.append("IF (rFilm_TotalMeltFlowRate_kgh > 10.0) THEN")
    lines.append("    rDieLip_ExitVelocity_mpm := (rFilm_TotalMeltFlowRate_kgh / (760.0 * 2.500 * (rDieLip_NominalGap_um * 0.000001))) * (1.0 / 60.0);")
    lines.append("ELSE")
    lines.append("    rDieLip_ExitVelocity_mpm := 1.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF (rDieLip_ExitVelocity_mpm > 0.01) THEN")
    lines.append("    rDrawRatio_Actual := rCastRoll_ActualSpeed_mpm / rDieLip_ExitVelocity_mpm;")
    lines.append("ELSE")
    lines.append("    rDrawRatio_Actual := 1.0;")
    lines.append("END_IF;")
    lines.append("rState_x[3] := rDrawRatio_Actual;")
    lines.append("")
    lines.append("rCriticalDrawRatio := 20.25;")
    lines.append("IF (rDrawRatio_Actual > rCriticalDrawRatio) THEN")
    lines.append("    rDrawResonance_GrowthRate := 0.045 * SQRT(rDrawRatio_Actual - rCriticalDrawRatio);")
    lines.append("    rState_x[4] := rState_x[4] + (rDrawResonance_GrowthRate * rDeltaTime_Scan_s);")
    lines.append("    IF (rState_x[4] > 0.35) THEN")
    lines.append("        rState_x[4] := 0.35;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rState_x[4] := rState_x[4] * 0.985;")
    lines.append("    IF (rState_x[4] < 0.001) THEN")
    lines.append("        rState_x[4] := 0.001;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rMelt_WeissenbergNumber := 0.42 * (rDrawRatio_Actual / 25.0);")
    lines.append("rMelt_ReynoldsNumber    := 0.0012 * rDieLip_ExitVelocity_mpm;")
    lines.append("rNeckIn_Angle_rad       := 0.165 * (rMelt_WeissenbergNumber / (1.0 + (0.04 * rMelt_ReynoldsNumber)));")
    lines.append("rNeckIn_TotalWidthLoss_mm := 2.0 * 25.0 * rNeckIn_Angle_rad * 1.85;")
    lines.append("rState_x[5] := rNeckIn_TotalWidthLoss_mm;")
    lines.append("")
    lines.append("(* --- SECTION 2.7: CAST ROLL CONVECTIVE COOLING & AVRAMI CRYSTALLIZATION KINETICS --- *)")
    lines.append("rCooling_ReynoldsNumber    := 45000.0 * (rChillWater_FlowRate_m3h / 48.0);")
    lines.append("rCooling_PrandtlNumber     := 6.85;")
    lines.append("rCooling_NusseltNumber     := 0.023 * (rCooling_ReynoldsNumber ** 0.8) * (rCooling_PrandtlNumber ** 0.4);")
    lines.append("rCooling_HeatTransferCoeff := (rCooling_NusseltNumber * 0.60) / 0.025;")
    lines.append("rCooling_HeatFlux_kWm2     := (rCooling_HeatTransferCoeff * (rVoted_CastRollTemp_degC - rChillWater_InletTemp_degC)) * 0.001;")
    lines.append("rState_x[6] := rCooling_HeatFlux_kWm2;")
    lines.append("")
    lines.append("IF (rCastRoll_ActualSpeed_mpm > 10.0) THEN")
    lines.append("    rCrystallization_AvramiFraction := 1.0 - EXP(-0.85 * (1.83 / (rCastRoll_ActualSpeed_mpm / 60.0)) ** 2.15);")
    lines.append("ELSE")
    lines.append("    rCrystallization_AvramiFraction := 0.99;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- SECTION 2.8: WEB TENSION ELASTIC MODULUS & POISSON CONTRACTION MODEL --- *)")
    lines.append("rWeb_TensileStress_MPa := (rVoted_WebTension_N / ((rWeb_ActualWidth_mm * 0.001) * (rVoted_Thickness_um * 0.000001))) * 0.000001;")
    lines.append("rState_x[7] := rWeb_TensileStress_MPa;")
    lines.append("rWeb_PoissonStrain_Y := -0.42 * (rWeb_TensileStress_MPa / 850.0);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_observer()
    print(f"Generated Phase 3: {len(content):,} characters, {content.count(chr(10))+1} lines")
