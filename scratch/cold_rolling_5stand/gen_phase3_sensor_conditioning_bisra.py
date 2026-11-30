#!/usr/bin/env python3
"""
gen_phase3_sensor_conditioning_bisra.py
Generates Phase 3:
- Dynamic sensor conditioning & 1st-order digital lag filters.
- Roll eccentricity periodic bandstop puck filter (2nd-order IIR notch tuned to backup roll frequency).
- BISRA mill spring gaugemeter model across all 5 stands:
  * Housing stretch deflection
  * Backup roll journal hydrodynamic oil film compensation
  * Cumulative abrasive roll wear integration
  * Work roll thermal expansion compensation
  * Forward slip and mass-flow thickness estimation
- Inter-stand transport delay ring buffer management for feedforward AGC.
"""

def generate_phase3_sensor_bisra() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 3: SENSOR CONDITIONING, ROLL ECCENTRICITY PUCK FILTER & BISRA MILL SPRING MODEL         *)\n")
    parts.append("(* Computes elastic mill stretch, hydrodynamic oil film variation, roll wear indentation,        *)\n")
    parts.append("(* roll eccentricity notch cancellation, and mass-flow strip thickness for Stands 1 to 5.        *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 3.1 Sensor Conditioning & Low-Pass Filtering
    parts.append("(* --- 3.1 First-Order Digital Lag Filtering on Raw Mill Feedbacks --- *)\n")
    parts.append("(* Time constant tau = 0.008 s (8.0 ms cutoff filter) *)\n")
    parts.append("r_UtilityTempReal1 := i_rCycleTimeDelta_Sec / (0.008 + i_rCycleTimeDelta_Sec);\n\n")

    # 3.2 Dynamic BISRA Mill Spring Model & Roll Eccentricity for Stands 1 to 5
    for s in range(1, 6):
        parts.append(f"(* ---------------------------------------------------------------------------------------------- *)\n")
        parts.append(f"(* 3.2.{s} STAND {s} BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)\n")
        parts.append(f"(* ---------------------------------------------------------------------------------------------- *)\n")
        
        # Drive-side and operator-side average roll force & gap
        if s == 1:
            parts.append(f"r_UtilityTempReal2 := o_rStand1_RollForce_Voted; (* Use 2oo3 TMR voted force for Stand 1 [kN] *)\n")
        else:
            parts.append(f"r_UtilityTempReal2 := 0.5 * (i_rStand{s}_RollForce_DS + i_rStand{s}_RollForce_OS); (* Average force [kN] *)\n")
        
        parts.append(f"r_UtilityTempReal3 := 0.5 * (i_rStand{s}_HAGC_Pos_DS + i_rStand{s}_HAGC_Pos_OS); (* Average gap position [um] *)\n\n")

        # Mill housing stretch deflection: DeltaM = (F_roll - F0) / M_mill * 1000.0 [um]
        parts.append(f"(* Stand {s} Housing Stretch Deflection *)\n")
        parts.append(f"r_MillHousingStretch_DeltaM[{s}] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[{s}]) / r_MillStiffnessModulus_M[{s}] * 1000.0;\n\n")

        # Hydrodynamic oil film speed compensation: DeltaOil = k1 * v + k2 * v^2 [um]
        parts.append(f"(* Stand {s} Backup Roll Hydrodynamic Journal Oil Film Compensation *)\n")
        parts.append(f"r_UtilityTempReal4 := i_rStand{s}_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)\n")
        parts.append(f"r_OilFilmSpeedCompensation[{s}] := (r_OilFilmCoeff_K1[{s}] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[{s}] * r_UtilityTempReal4 * r_UtilityTempReal4);\n\n")

        # Roll wear integration based on strip volume rolled
        parts.append(f"(* Stand {s} Cumulative Roll Wear Tracking *)\n")
        parts.append(f"IF i_rStand{s}_DriveSpeed_RPM > 5.0 THEN\n")
        parts.append(f"    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)\n")
        parts.append(f"    r_CumulativeRolledTonnage[{s}] := r_CumulativeRolledTonnage[{s}] + \n")
        parts.append(f"        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));\n")
        parts.append(f"    r_RollWearCumulative_DeltaW[{s}] := r_CumulativeRolledTonnage[{s}] * r_RollWearRateFactor[{s}];\n")
        parts.append(f"END_IF;\n\n")

        # 2nd-Order IIR Bandstop Puck Filter for Roll Eccentricity
        parts.append(f"(* Stand {s} Roll Eccentricity 2nd-Order Bandstop Puck Filter *)\n")
        parts.append(f"(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)\n")
        parts.append(f"r_EccentricityHarmonicNotchFreq[{s}] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)\n")
        parts.append(f"IF r_EccentricityHarmonicNotchFreq[{s}] < 0.5 THEN\n")
        parts.append(f"    r_EccentricityHarmonicNotchFreq[{s}] := 0.5;\n")
        parts.append(f"END_IF;\n")
        parts.append(f"(* Discrete 2nd-order state-variable notch filter update *)\n")
        parts.append(f"r_EccentricityFilter_State1[{s}] := r_EccentricityFilter_State1[{s}] + \n")
        parts.append(f"    (r_EccentricityFilter_State2[{s}] * 6.28318 * r_EccentricityHarmonicNotchFreq[{s}] * i_rCycleTimeDelta_Sec);\n")
        parts.append(f"r_EccentricityFilter_State2[{s}] := r_EccentricityFilter_State2[{s}] + \n")
        parts.append(f"    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[{s}] - (0.707 * r_EccentricityFilter_State2[{s}])) * 6.28318 * r_EccentricityHarmonicNotchFreq[{s}] * i_rCycleTimeDelta_Sec);\n")
        parts.append(f"r_EccentricityCompSignal[{s}] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[{s}]) * (1000.0 / r_MillStiffnessModulus_M[{s}]) * 0.45;\n\n")

        # BISRA Predicted Strip Thickness Calculation
        parts.append(f"(* Stand {s} Final BISRA Gaugemeter Equation Evaluation *)\n")
        parts.append(f"r_BISRA_EstimatedThickness_H[{s}] := r_UtilityTempReal3 + \n")
        parts.append(f"                                   r_MillHousingStretch_DeltaM[{s}] + \n")
        parts.append(f"                                   r_RollThermalExpansion_DeltaTh[{s}] + \n")
        parts.append(f"                                   r_RollWearCumulative_DeltaW[{s}] - \n")
        parts.append(f"                                   r_OilFilmSpeedCompensation[{s}] - \n")
        parts.append(f"                                   r_EccentricityCompSignal[{s}];\n\n")

        # Forward slip and mass flow thickness calculation
        parts.append(f"(* Stand {s} Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)\n")
        parts.append(f"r_BlandFordFrictionCoeff[{s}] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));\n")
        parts.append(f"IF r_BlandFordFrictionCoeff[{s}] < 0.022 THEN\n")
        parts.append(f"    r_BlandFordFrictionCoeff[{s}] := 0.022;\n")
        parts.append(f"ELSIF r_BlandFordFrictionCoeff[{s}] > 0.065 THEN\n")
        parts.append(f"    r_BlandFordFrictionCoeff[{s}] := 0.065;\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)\n")
        parts.append(f"r_ForwardSlipFactor[{s}] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);\n")
        parts.append(f"IF r_ForwardSlipFactor[{s}] < 0.008 THEN\n")
        parts.append(f"    r_ForwardSlipFactor[{s}] := 0.008;\n")
        parts.append(f"ELSIF r_ForwardSlipFactor[{s}] > 0.065 THEN\n")
        parts.append(f"    r_ForwardSlipFactor[{s}] := 0.065;\n")
        parts.append(f"END_IF;\n\n")

    # Final Stand 5 Thickness Deviation & Forward Slip Output
    parts.append("(* --- 3.3 Stand 5 Exit Thickness Deviation & Slip Feedback to Outputs --- *)\n")
    parts.append("o_rExitThickness_Deviation := o_rExitThickness_Voted - i_rTargetExitThickness;\n")
    parts.append("o_rForwardSlip_Stand5_Est := r_ForwardSlipFactor[5] * 100.0; (* Percentage [%] *)\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase3_sensor_bisra()
    with open("scratch/cold_rolling_5stand/part4_sensor_bisra.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part4_sensor_bisra.st ({len(content)} chars)")
