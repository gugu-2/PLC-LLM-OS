#!/usr/bin/env python3
"""
gen_phase4_afc_shapemeter.py
Generates Phase 4: Dynamic Automatic Flatness Control (AFC) & 32-Zone Shapemeter Roll Processing:
- 32-zone raw radial stress acquisition & active width mask determination.
- Conversion of differential tension stress to elongation strain in I-units.
- Orthogonal Legendre polynomial decomposition:
  * Lambda_1: Linear tilt / mill wedge
  * Lambda_2: Parabolic crown / edge wave
  * Lambda_4: Quartic / quarter-buckle
  * Residual higher-order error & RMS calculation
- Multivariable actuator distribution:
  * Differential roll gap tilt trim (DS vs OS)
  * Work Roll Bending (WRB) pressure trim
  * Intermediate Roll Bending (IRB) pressure trim
  * Intermediate Roll Shifting (IRS / CVC) position trim
  * 32-Zone selective roll cooling spray duty cycle modulation
"""

def generate_phase4_afc() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 4: DYNAMIC AUTOMATIC FLATNESS CONTROL (AFC) & 32-ZONE SHAPEMETER DECOMPOSITION          *)\n")
    parts.append("(* Computes differential stress profile, I-unit strain conversion, Legendre polynomial           *)\n")
    parts.append("(* decomposition (tilt, crown, quarter-buckle, residual RMS), and distributes correction commands *)\n")
    parts.append("(* to WRB, IRB, CVC intermediate roll shifting, differential gap tilt, and 32 cooling sprays.   *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 4.1 Ingestion of 32-zone Shapemeter stresses
    parts.append("(* --- 4.1 Shapemeter Stress Acquisition Across 32 Measuring Zones --- *)\n")
    for z in range(1, 33):
        parts.append(f"r_Shapemeter_ZoneStress[{z}] := i_rShapemeterStress_Zone{z:02d};\n")
    parts.append("\n")

    # 4.2 Compute Mean Tensile Stress across active strip width
    parts.append("(* --- 4.2 Active Zone Identification & Mean Strip Tensile Stress Calculation --- *)\n")
    parts.append("r_UtilityTempReal1 := 0.0; (* Sum of stresses [N/mm2] *)\n")
    parts.append("di_LoopIndex_i := 0;     (* Active zones count [-] *)\n")
    parts.append("FOR di_LoopIndex_j := 1 TO 32 DO\n")
    parts.append("    (* Zone center position in mm from mill centerline: y_mm = ZoneCoordinate_Y * 1000.0 *)\n")
    parts.append("    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;\n")
    parts.append("    (* Active if within half strip width (+/- 15 mm margin) *)\n")
    parts.append("    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND\n")
    parts.append("       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) AND\n")
    parts.append("       (r_Shapemeter_ZoneStress[di_LoopIndex_j] > 5.0) THEN\n")
    parts.append("        r_UtilityTempReal1 := r_UtilityTempReal1 + r_Shapemeter_ZoneStress[di_LoopIndex_j];\n")
    parts.append("        di_LoopIndex_i := di_LoopIndex_i + 1;\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    parts.append("IF di_LoopIndex_i >= 8 THEN\n")
    parts.append("    r_UtilityTempReal3 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i); (* Mean tension stress [N/mm2] *)\n")
    parts.append("ELSE\n")
    parts.append("    r_UtilityTempReal3 := 120.0; (* Default baseline tension stress [N/mm2] *)\n")
    parts.append("END_IF;\n\n")

    # 4.3 Differential stress to I-unit strain conversion
    parts.append("(* --- 4.3 Conversion of Differential Stress to Elongation Strain in I-Units --- *)\n")
    parts.append("(* delta_I = - (sigma - sigma_mean) / E_Young * 1.0E5, E = 210,000 N/mm2 *)\n")
    parts.append("FOR di_LoopIndex_j := 1 TO 32 DO\n")
    parts.append("    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;\n")
    parts.append("    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND\n")
    parts.append("       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) THEN\n")
    parts.append("        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := r_Shapemeter_ZoneStress[di_LoopIndex_j] - r_UtilityTempReal3;\n")
    parts.append("        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := - (r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] / 210000.0) * 100000.0;\n")
    parts.append("        (* Target parabolic crown: target = 3.0 * (y^2 - 0.333) [I-units] to give slight edge tension *)\n")
    parts.append("        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 3.0 * ((r_ZoneCoordinate_Y[di_LoopIndex_j] * r_ZoneCoordinate_Y[di_LoopIndex_j]) - 0.33333);\n")
    parts.append("        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] - r_Shapemeter_TargetFlatness_I[di_LoopIndex_j];\n")
    parts.append("    ELSE\n")
    parts.append("        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := 0.0;\n")
    parts.append("        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := 0.0;\n")
    parts.append("        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 0.0;\n")
    parts.append("        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := 0.0;\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    # 4.4 Orthogonal Legendre Decomposition (Unrolled Products)
    parts.append("(* --- 4.4 Orthogonal Legendre Polynomial Flatness Parameter Extraction --- *)\n")
    parts.append("(* Computes inner products: Lambda_1 (Tilt), Lambda_2 (Parabolic Crown), Lambda_4 (Quarter-Buckle) *)\n")
    parts.append("r_UtilityTempReal1 := 0.0; (* Sum P1*e *)\n")
    parts.append("r_UtilityTempReal2 := 0.0; (* Sum P1*P1 *)\n")
    parts.append("r_UtilityTempReal3 := 0.0; (* Sum P2*e *)\n")
    parts.append("r_UtilityTempReal4 := 0.0; (* Sum P2*P2 *)\n")
    parts.append("FOR di_LoopIndex_j := 1 TO 32 DO\n")
    parts.append("    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN\n")
    parts.append("        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);\n")
    parts.append("        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P1_Tilt[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);\n")
    parts.append("        r_UtilityTempReal3 := r_UtilityTempReal3 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);\n")
    parts.append("        r_UtilityTempReal4 := r_UtilityTempReal4 + (r_LegendreBasis_P2_Parabolic[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    parts.append("IF r_UtilityTempReal2 > 0.001 THEN\n")
    parts.append("    r_FlatnessParam_Lambda1_Tilt := r_UtilityTempReal1 / r_UtilityTempReal2;\n")
    parts.append("ELSE\n")
    parts.append("    r_FlatnessParam_Lambda1_Tilt := 0.0;\n")
    parts.append("END_IF;\n\n")

    parts.append("IF r_UtilityTempReal4 > 0.001 THEN\n")
    parts.append("    r_FlatnessParam_Lambda2_Crown := r_UtilityTempReal3 / r_UtilityTempReal4;\n")
    parts.append("ELSE\n")
    parts.append("    r_FlatnessParam_Lambda2_Crown := 0.0;\n")
    parts.append("END_IF;\n\n")

    parts.append("r_UtilityTempReal1 := 0.0; (* Sum P4*e *)\n")
    parts.append("r_UtilityTempReal2 := 0.0; (* Sum P4*P4 *)\n")
    parts.append("FOR di_LoopIndex_j := 1 TO 32 DO\n")
    parts.append("    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN\n")
    parts.append("        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);\n")
    parts.append("        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P4_Quartic[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    parts.append("IF r_UtilityTempReal2 > 0.001 THEN\n")
    parts.append("    r_FlatnessParam_Lambda4_Quarter := r_UtilityTempReal1 / r_UtilityTempReal2;\n")
    parts.append("ELSE\n")
    parts.append("    r_FlatnessParam_Lambda4_Quarter := 0.0;\n")
    parts.append("END_IF;\n\n")

    # 4.5 Residual Flatness Profile & RMS
    parts.append("(* --- 4.5 Residual Flatness Profile & Root-Mean-Square (RMS) Calculation --- *)\n")
    parts.append("r_UtilityTempReal1 := 0.0; (* Sum of squared residuals *)\n")
    parts.append("di_LoopIndex_i := 0;\n")
    parts.append("FOR di_LoopIndex_j := 1 TO 32 DO\n")
    parts.append("    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN\n")
    parts.append("        r_FlatnessResidualProfile[di_LoopIndex_j] := r_Shapemeter_FlatnessError_I[di_LoopIndex_j] - \n")
    parts.append("            ((r_FlatnessParam_Lambda1_Tilt * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]) + \n")
    parts.append("             (r_FlatnessParam_Lambda2_Crown * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]) + \n")
    parts.append("             (r_FlatnessParam_Lambda4_Quarter * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]));\n")
    parts.append("        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_FlatnessResidualProfile[di_LoopIndex_j] * r_FlatnessResidualProfile[di_LoopIndex_j]);\n")
    parts.append("        di_LoopIndex_i := di_LoopIndex_i + 1;\n")
    parts.append("    ELSE\n")
    parts.append("        r_FlatnessResidualProfile[di_LoopIndex_j] := 0.0;\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    parts.append("IF di_LoopIndex_i > 0 THEN\n")
    parts.append("    (* Integer / Newton-Raphson square root for RMS in IEC ST *)\n")
    parts.append("    r_UtilityTempReal2 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i);\n")
    parts.append("    r_UtilityTempReal3 := 2.5; (* Initial guess *)\n")
    parts.append("    IF r_UtilityTempReal2 > 0.0001 THEN\n")
    parts.append("        FOR di_LoopIndex_k := 1 TO 6 DO\n")
    parts.append("            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_UtilityTempReal2 / r_UtilityTempReal3));\n")
    parts.append("        END_FOR;\n")
    parts.append("        r_FlatnessResidual_RMS := r_UtilityTempReal3;\n")
    parts.append("    ELSE\n")
    parts.append("        r_FlatnessResidual_RMS := 0.0;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_FlatnessResidual_RMS := 0.0;\n")
    parts.append("END_IF;\n\n")

    # Outputs
    parts.append("o_rFlatness_Residual_RMS := r_FlatnessResidual_RMS;\n")
    parts.append("o_rFlatness_Poly_Lambda1_Tilt := r_FlatnessParam_Lambda1_Tilt;\n")
    parts.append("o_rFlatness_Poly_Lambda2_Parabolic := r_FlatnessParam_Lambda2_Crown;\n")
    parts.append("o_rFlatness_Poly_Lambda4_Quartic := r_FlatnessParam_Lambda4_Quarter;\n\n")

    # 4.6 Flatness Actuator Distribution
    parts.append("(* --- 4.6 Multivariable Flatness Actuator Command Distribution --- *)\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy AND (NOT o_bFastEmergencyGapDumpActive) THEN\n")
    parts.append("    (* 1. Asymmetrical Tilt -> Stand 5 Differential Roll Gap Offset [um] *)\n")
    parts.append("    o_rStand5_GapTiltOffset_DSOS := r_FlatnessParam_Lambda1_Tilt * r_Sensitivity_Tilt_to_Lambda1;\n")
    parts.append("    IF o_rStand5_GapTiltOffset_DSOS > 150.0 THEN\n")
    parts.append("        o_rStand5_GapTiltOffset_DSOS := 150.0;\n")
    parts.append("    ELSIF o_rStand5_GapTiltOffset_DSOS < -150.0 THEN\n")
    parts.append("        o_rStand5_GapTiltOffset_DSOS := -150.0;\n")
    parts.append("    END_IF;\n\n")

    parts.append("    (* 2. Symmetrical Crown -> Stand 5 Work Roll Bending (WRB) Trim [bar] *)\n")
    parts.append("    r_UtilityTempReal1 := r_FlatnessParam_Lambda2_Crown * r_Sensitivity_WRB_to_Lambda2;\n")
    parts.append("    o_rStand5_WR_BendingCmd_DS := 120.0 + r_UtilityTempReal1; (* 120 bar nominal WRB *)\n")
    parts.append("    o_rStand5_WR_BendingCmd_OS := 120.0 + r_UtilityTempReal1;\n")
    parts.append("    o_rStand5_IMR_BendingCmd_DS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);\n")
    parts.append("    o_rStand5_IMR_BendingCmd_OS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);\n\n")

    parts.append("    (* 3. Quartic Quarter-Buckle -> Intermediate Roll Shifting (IRS / CVC) [mm] *)\n")
    parts.append("    r_UtilityTempReal2 := r_FlatnessParam_Lambda4_Quarter * r_Sensitivity_IRS_to_Lambda4;\n")
    parts.append("    o_rStand5_IMR_ShiftCmd := r_UtilityTempReal2;\n")
    parts.append("    IF o_rStand5_IMR_ShiftCmd > 120.0 THEN\n")
    parts.append("        o_rStand5_IMR_ShiftCmd := 120.0;\n")
    parts.append("    ELSIF o_rStand5_IMR_ShiftCmd < -120.0 THEN\n")
    parts.append("        o_rStand5_IMR_ShiftCmd := -120.0;\n")
    parts.append("    END_IF;\n\n")

    parts.append("    (* 4. High-Order Residual Ripples -> 32-Zone Segmented Roll Cooling Sprays [%] *)\n")
    for z in range(1, 33):
        parts.append(f"    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[{z}] * 2.85);\n")
        parts.append(f"    IF r_UtilityTempReal3 < 0.0 THEN\n")
        parts.append(f"        r_UtilityTempReal3 := 0.0;\n")
        parts.append(f"    ELSIF r_UtilityTempReal3 > 100.0 THEN\n")
        parts.append(f"        r_UtilityTempReal3 := 100.0;\n")
        parts.append(f"    END_IF;\n")
        parts.append(f"    r_CoolingZoneDutyCycle_PWM[{z}] := r_UtilityTempReal3;\n")
        parts.append(f"    o_rCoolingSprayZonePWM_{z:02d} := r_CoolingZoneDutyCycle_PWM[{z}];\n")
    parts.append("ELSE\n")
    parts.append("    o_rStand5_GapTiltOffset_DSOS := 0.0;\n")
    parts.append("    o_rStand5_WR_BendingCmd_DS := 100.0;\n")
    parts.append("    o_rStand5_WR_BendingCmd_OS := 100.0;\n")
    parts.append("    o_rStand5_IMR_BendingCmd_DS := 80.0;\n")
    parts.append("    o_rStand5_IMR_BendingCmd_OS := 80.0;\n")
    parts.append("    o_rStand5_IMR_ShiftCmd := 0.0;\n")
    for z in range(1, 33):
        parts.append(f"    r_CoolingZoneDutyCycle_PWM[{z}] := 20.0;\n")
        parts.append(f"    o_rCoolingSprayZonePWM_{z:02d} := 20.0;\n")
    parts.append("END_IF;\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase4_afc()
    with open("scratch/cold_rolling_5stand/part5_afc_shapemeter.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part5_afc_shapemeter.st ({len(content)} chars)")
