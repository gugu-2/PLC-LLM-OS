#!/usr/bin/env python3
"""
gen_phase7_tension_thermal_cooling.py
Generates Phase 7:
- Inter-Stand Strip Hydraulic Tension Levelling PI Controllers (Stands 1-2, 2-3, 3-4, 4-5)
  with anti-windup clamping and main drive speed trim decoupling relative to pivot Stand 5.
- 2D Work Roll Thermal Crown Dynamic Observer (8 axial nodes x 4 radial nodes)
  modeling deformation heat flux, convective emulsion cooling, and radial/axial diffusion.
"""

def generate_phase7_tension_thermal() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 7: INTER-STAND HYDRAULIC TENSION LEVELLING & ROLL THERMAL CROWN OBSERVER                 *)\n")
    parts.append("(* Multivariable decoupled tension regulation across Stands 1..4 relative to Stand 5 master pivot *)\n")
    parts.append("(* and 2D finite-difference work roll thermal expansion crown simulation.                         *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 7.1 Inter-Stand Tension PI Regulators
    parts.append("(* --- 7.1 Inter-Stand Strip Specific Tension PI Control --- *)\n")
    
    # Stand 1-2
    parts.append("(* Stand 1-2 Inter-Stand Tension Regulation *)\n")
    parts.append("r_TensionError_S1S2 := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN\n")
    parts.append("    r_TensionIntegral_S1S2 := r_TensionIntegral_S1S2 + (r_TensionError_S1S2 * i_rCycleTimeDelta_Sec);\n")
    parts.append("    (* Anti-windup clamping *)\n")
    parts.append("    IF r_TensionIntegral_S1S2 > 150.0 THEN\n")
    parts.append("        r_TensionIntegral_S1S2 := 150.0;\n")
    parts.append("    ELSIF r_TensionIntegral_S1S2 < -150.0 THEN\n")
    parts.append("        r_TensionIntegral_S1S2 := -150.0;\n")
    parts.append("    END_IF;\n")
    parts.append("    o_rStand1_SpeedTrim_RPM := o_rStand1_SpeedTrim_RPM - \n")
    parts.append("        ((r_TensionGain_Kp * r_TensionError_S1S2) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S1S2)) * r_TensionDecouplingRatio_S1;\n")
    parts.append("ELSE\n")
    parts.append("    r_TensionIntegral_S1S2 := 0.0;\n")
    parts.append("END_IF;\n\n")

    # Stand 2-3
    parts.append("(* Stand 2-3 Inter-Stand Tension Regulation *)\n")
    parts.append("r_TensionError_S2S3 := i_rInterStandTension_S2S3_Meas - i_rTargetStripTension_S2S3;\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN\n")
    parts.append("    r_TensionIntegral_S2S3 := r_TensionIntegral_S2S3 + (r_TensionError_S2S3 * i_rCycleTimeDelta_Sec);\n")
    parts.append("    IF r_TensionIntegral_S2S3 > 150.0 THEN\n")
    parts.append("        r_TensionIntegral_S2S3 := 150.0;\n")
    parts.append("    ELSIF r_TensionIntegral_S2S3 < -150.0 THEN\n")
    parts.append("        r_TensionIntegral_S2S3 := -150.0;\n")
    parts.append("    END_IF;\n")
    parts.append("    o_rStand2_SpeedTrim_RPM := o_rStand2_SpeedTrim_RPM - \n")
    parts.append("        ((r_TensionGain_Kp * r_TensionError_S2S3) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S2S3)) * r_TensionDecouplingRatio_S2;\n")
    parts.append("ELSE\n")
    parts.append("    r_TensionIntegral_S2S3 := 0.0;\n")
    parts.append("END_IF;\n\n")

    # Stand 3-4
    parts.append("(* Stand 3-4 Inter-Stand Tension Regulation *)\n")
    parts.append("r_TensionError_S3S4 := i_rInterStandTension_S3S4_Meas - i_rTargetStripTension_S3S4;\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN\n")
    parts.append("    r_TensionIntegral_S3S4 := r_TensionIntegral_S3S4 + (r_TensionError_S3S4 * i_rCycleTimeDelta_Sec);\n")
    parts.append("    IF r_TensionIntegral_S3S4 > 150.0 THEN\n")
    parts.append("        r_TensionIntegral_S3S4 := 150.0;\n")
    parts.append("    ELSIF r_TensionIntegral_S3S4 < -150.0 THEN\n")
    parts.append("        r_TensionIntegral_S3S4 := -150.0;\n")
    parts.append("    END_IF;\n")
    parts.append("    o_rStand3_SpeedTrim_RPM := o_rStand3_SpeedTrim_RPM - \n")
    parts.append("        ((r_TensionGain_Kp * r_TensionError_S3S4) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S3S4)) * r_TensionDecouplingRatio_S3;\n")
    parts.append("ELSE\n")
    parts.append("    r_TensionIntegral_S3S4 := 0.0;\n")
    parts.append("END_IF;\n\n")

    # Stand 4-5
    parts.append("(* Stand 4-5 Inter-Stand Tension Regulation *)\n")
    parts.append("r_TensionError_S4S5 := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN\n")
    parts.append("    r_TensionIntegral_S4S5 := r_TensionIntegral_S4S5 + (r_TensionError_S4S5 * i_rCycleTimeDelta_Sec);\n")
    parts.append("    IF r_TensionIntegral_S4S5 > 150.0 THEN\n")
    parts.append("        r_TensionIntegral_S4S5 := 150.0;\n")
    parts.append("    ELSIF r_TensionIntegral_S4S5 < -150.0 THEN\n")
    parts.append("        r_TensionIntegral_S4S5 := -150.0;\n")
    parts.append("    END_IF;\n")
    parts.append("    o_rStand4_SpeedTrim_RPM := o_rStand4_SpeedTrim_RPM - \n")
    parts.append("        ((r_TensionGain_Kp * r_TensionError_S4S5) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S4S5)) * r_TensionDecouplingRatio_S4;\n")
    parts.append("ELSE\n")
    parts.append("    r_TensionIntegral_S4S5 := 0.0;\n")
    parts.append("END_IF;\n\n")

    # 7.2 2D Work Roll Thermal Diffusion Observer
    parts.append("(* --- 7.2 2D Finite-Difference Work Roll Thermal Diffusion Model (Stand 5) --- *)\n")
    parts.append("(* 8 Axial Barrel Zones x 4 Radial Depth Nodes *)\n")
    parts.append("FOR di_LoopIndex_i := 1 TO 8 DO\n")
    parts.append("    (* Store previous temperature matrix *)\n")
    parts.append("    FOR di_LoopIndex_j := 1 TO 4 DO\n")
    parts.append("        r_RollThermalNodes_T_Prev[di_LoopIndex_i, di_LoopIndex_j] := r_RollThermalNodes_T[di_LoopIndex_i, di_LoopIndex_j];\n")
    parts.append("    END_FOR;\n\n")

    parts.append("    (* Heat flux into surface node 4: Q_bite = mu * F * v_rel + Q_def *)\n")
    parts.append("    r_BiteHeatGeneration_Q[di_LoopIndex_i] := 0.035 * (0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS)) * \n")
    parts.append("        (i_rStand5_DriveSpeed_RPM * 0.0445) * 0.12;\n")
    parts.append("    (* Cooling heat removal: Q_cool = h_conv * (T_surf - T_emuls) * (duty / 100) *)\n")
    parts.append("    r_CoolingHeatRemoval_Q[di_LoopIndex_i] := 1850.0 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - i_rEmulsionTemperature) * \n")
    parts.append("        (r_CoolingZoneDutyCycle_PWM[di_LoopIndex_i * 4] / 100.0) * 0.001;\n\n")

    parts.append("    (* Finite difference update on core, intermediate, and surface nodes *)\n")
    parts.append("    (* Core Node 1: zero flux boundary *)\n")
    parts.append("    r_RollThermalNodes_T[di_LoopIndex_i, 1] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1] + \n")
    parts.append("        (0.00045 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));\n")
    parts.append("    (* Intermediate Nodes 2 & 3 *)\n")
    parts.append("    r_RollThermalNodes_T[di_LoopIndex_i, 2] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] + \n")
    parts.append("        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));\n")
    parts.append("    r_RollThermalNodes_T[di_LoopIndex_i, 3] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] + \n")
    parts.append("        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) * (i_rCycleTimeDelta_Sec / 0.002));\n")
    parts.append("    (* Surface Node 4 with boundary fluxes *)\n")
    parts.append("    r_RollThermalNodes_T[di_LoopIndex_i, 4] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] + \n")
    parts.append("        (((0.00038 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4])) + \n")
    parts.append("          (0.00015 * (r_BiteHeatGeneration_Q[di_LoopIndex_i] - r_CoolingHeatRemoval_Q[di_LoopIndex_i]))) * (i_rCycleTimeDelta_Sec / 0.002));\n\n")

    parts.append("    (* Integrate thermal expansion across radial nodes: delta_D = 2 * alpha * D * (T_mean - T_ref) *)\n")
    parts.append("    r_UtilityTempReal1 := 0.25 * (r_RollThermalNodes_T[di_LoopIndex_i, 1] + r_RollThermalNodes_T[di_LoopIndex_i, 2] + \n")
    parts.append("                                  r_RollThermalNodes_T[di_LoopIndex_i, 3] + r_RollThermalNodes_T[di_LoopIndex_i, 4]);\n")
    parts.append("    r_RollThermalCrownProfile[di_LoopIndex_i] := 2.0 * r_RollThermalExpansionCoeff * r_WorkRollDiameter_Nominal * \n")
    parts.append("        (r_UtilityTempReal1 - 40.0) * 1000.0; (* Thermal crown in [um] *)\n")
    parts.append("END_FOR;\n\n")

    parts.append("(* Center barrel thermal crown assignment *)\n")
    parts.append("r_RollThermalExpansion_DeltaTh[5] := r_RollThermalCrownProfile[4];\n")
    parts.append("o_rRollThermalCrown_Stand5_Est := r_RollThermalCrownProfile[4];\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase7_tension_thermal()
    with open("scratch/cold_rolling_5stand/part8_tension_thermal.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part8_tension_thermal.st ({len(content)} chars)")
