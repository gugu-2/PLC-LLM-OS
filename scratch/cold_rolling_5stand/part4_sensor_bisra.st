(* ============================================================================================== *)
(* PHASE 3: SENSOR CONDITIONING, ROLL ECCENTRICITY PUCK FILTER & BISRA MILL SPRING MODEL         *)
(* Computes elastic mill stretch, hydrodynamic oil film variation, roll wear indentation,        *)
(* roll eccentricity notch cancellation, and mass-flow strip thickness for Stands 1 to 5.        *)
(* ============================================================================================== *)

(* --- 3.1 First-Order Digital Lag Filtering on Raw Mill Feedbacks --- *)
(* Time constant tau = 0.008 s (8.0 ms cutoff filter) *)
r_UtilityTempReal1 := i_rCycleTimeDelta_Sec / (0.008 + i_rCycleTimeDelta_Sec);

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.1 STAND 1 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := o_rStand1_RollForce_Voted; (* Use 2oo3 TMR voted force for Stand 1 [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand1_HAGC_Pos_DS + i_rStand1_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 1 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[1] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[1]) / r_MillStiffnessModulus_M[1] * 1000.0;

(* Stand 1 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand1_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[1] := (r_OilFilmCoeff_K1[1] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[1] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 1 Cumulative Roll Wear Tracking *)
IF i_rStand1_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[1] := r_CumulativeRolledTonnage[1] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[1] := r_CumulativeRolledTonnage[1] * r_RollWearRateFactor[1];
END_IF;

(* Stand 1 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[1] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[1] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[1] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[1] := r_EccentricityFilter_State1[1] + 
    (r_EccentricityFilter_State2[1] * 6.28318 * r_EccentricityHarmonicNotchFreq[1] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[1] := r_EccentricityFilter_State2[1] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[1] - (0.707 * r_EccentricityFilter_State2[1])) * 6.28318 * r_EccentricityHarmonicNotchFreq[1] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[1] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[1]) * (1000.0 / r_MillStiffnessModulus_M[1]) * 0.45;

(* Stand 1 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[1] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[1] + 
                                   r_RollThermalExpansion_DeltaTh[1] + 
                                   r_RollWearCumulative_DeltaW[1] - 
                                   r_OilFilmSpeedCompensation[1] - 
                                   r_EccentricityCompSignal[1];

(* Stand 1 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[1] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[1] < 0.022 THEN
    r_BlandFordFrictionCoeff[1] := 0.022;
ELSIF r_BlandFordFrictionCoeff[1] > 0.065 THEN
    r_BlandFordFrictionCoeff[1] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[1] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[1] < 0.008 THEN
    r_ForwardSlipFactor[1] := 0.008;
ELSIF r_ForwardSlipFactor[1] > 0.065 THEN
    r_ForwardSlipFactor[1] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.2 STAND 2 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand2_RollForce_DS + i_rStand2_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand2_HAGC_Pos_DS + i_rStand2_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 2 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[2] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[2]) / r_MillStiffnessModulus_M[2] * 1000.0;

(* Stand 2 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand2_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[2] := (r_OilFilmCoeff_K1[2] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[2] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 2 Cumulative Roll Wear Tracking *)
IF i_rStand2_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[2] := r_CumulativeRolledTonnage[2] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[2] := r_CumulativeRolledTonnage[2] * r_RollWearRateFactor[2];
END_IF;

(* Stand 2 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[2] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[2] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[2] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[2] := r_EccentricityFilter_State1[2] + 
    (r_EccentricityFilter_State2[2] * 6.28318 * r_EccentricityHarmonicNotchFreq[2] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[2] := r_EccentricityFilter_State2[2] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[2] - (0.707 * r_EccentricityFilter_State2[2])) * 6.28318 * r_EccentricityHarmonicNotchFreq[2] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[2] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[2]) * (1000.0 / r_MillStiffnessModulus_M[2]) * 0.45;

(* Stand 2 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[2] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[2] + 
                                   r_RollThermalExpansion_DeltaTh[2] + 
                                   r_RollWearCumulative_DeltaW[2] - 
                                   r_OilFilmSpeedCompensation[2] - 
                                   r_EccentricityCompSignal[2];

(* Stand 2 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[2] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[2] < 0.022 THEN
    r_BlandFordFrictionCoeff[2] := 0.022;
ELSIF r_BlandFordFrictionCoeff[2] > 0.065 THEN
    r_BlandFordFrictionCoeff[2] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[2] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[2] < 0.008 THEN
    r_ForwardSlipFactor[2] := 0.008;
ELSIF r_ForwardSlipFactor[2] > 0.065 THEN
    r_ForwardSlipFactor[2] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.3 STAND 3 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand3_RollForce_DS + i_rStand3_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand3_HAGC_Pos_DS + i_rStand3_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 3 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[3] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[3]) / r_MillStiffnessModulus_M[3] * 1000.0;

(* Stand 3 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand3_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[3] := (r_OilFilmCoeff_K1[3] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[3] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 3 Cumulative Roll Wear Tracking *)
IF i_rStand3_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[3] := r_CumulativeRolledTonnage[3] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[3] := r_CumulativeRolledTonnage[3] * r_RollWearRateFactor[3];
END_IF;

(* Stand 3 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[3] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[3] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[3] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[3] := r_EccentricityFilter_State1[3] + 
    (r_EccentricityFilter_State2[3] * 6.28318 * r_EccentricityHarmonicNotchFreq[3] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[3] := r_EccentricityFilter_State2[3] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[3] - (0.707 * r_EccentricityFilter_State2[3])) * 6.28318 * r_EccentricityHarmonicNotchFreq[3] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[3] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[3]) * (1000.0 / r_MillStiffnessModulus_M[3]) * 0.45;

(* Stand 3 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[3] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[3] + 
                                   r_RollThermalExpansion_DeltaTh[3] + 
                                   r_RollWearCumulative_DeltaW[3] - 
                                   r_OilFilmSpeedCompensation[3] - 
                                   r_EccentricityCompSignal[3];

(* Stand 3 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[3] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[3] < 0.022 THEN
    r_BlandFordFrictionCoeff[3] := 0.022;
ELSIF r_BlandFordFrictionCoeff[3] > 0.065 THEN
    r_BlandFordFrictionCoeff[3] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[3] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[3] < 0.008 THEN
    r_ForwardSlipFactor[3] := 0.008;
ELSIF r_ForwardSlipFactor[3] > 0.065 THEN
    r_ForwardSlipFactor[3] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.4 STAND 4 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand4_RollForce_DS + i_rStand4_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand4_HAGC_Pos_DS + i_rStand4_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 4 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[4] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[4]) / r_MillStiffnessModulus_M[4] * 1000.0;

(* Stand 4 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand4_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[4] := (r_OilFilmCoeff_K1[4] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[4] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 4 Cumulative Roll Wear Tracking *)
IF i_rStand4_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[4] := r_CumulativeRolledTonnage[4] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[4] := r_CumulativeRolledTonnage[4] * r_RollWearRateFactor[4];
END_IF;

(* Stand 4 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[4] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[4] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[4] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[4] := r_EccentricityFilter_State1[4] + 
    (r_EccentricityFilter_State2[4] * 6.28318 * r_EccentricityHarmonicNotchFreq[4] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[4] := r_EccentricityFilter_State2[4] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[4] - (0.707 * r_EccentricityFilter_State2[4])) * 6.28318 * r_EccentricityHarmonicNotchFreq[4] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[4] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[4]) * (1000.0 / r_MillStiffnessModulus_M[4]) * 0.45;

(* Stand 4 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[4] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[4] + 
                                   r_RollThermalExpansion_DeltaTh[4] + 
                                   r_RollWearCumulative_DeltaW[4] - 
                                   r_OilFilmSpeedCompensation[4] - 
                                   r_EccentricityCompSignal[4];

(* Stand 4 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[4] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[4] < 0.022 THEN
    r_BlandFordFrictionCoeff[4] := 0.022;
ELSIF r_BlandFordFrictionCoeff[4] > 0.065 THEN
    r_BlandFordFrictionCoeff[4] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[4] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[4] < 0.008 THEN
    r_ForwardSlipFactor[4] := 0.008;
ELSIF r_ForwardSlipFactor[4] > 0.065 THEN
    r_ForwardSlipFactor[4] := 0.065;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3.2.5 STAND 5 BISRA GAUGEMETER, OIL FILM & ROLL ECCENTRICITY COMPENSATION                 *)
(* ---------------------------------------------------------------------------------------------- *)
r_UtilityTempReal2 := 0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS); (* Average force [kN] *)
r_UtilityTempReal3 := 0.5 * (i_rStand5_HAGC_Pos_DS + i_rStand5_HAGC_Pos_OS); (* Average gap position [um] *)

(* Stand 5 Housing Stretch Deflection *)
r_MillHousingStretch_DeltaM[5] := (r_UtilityTempReal2 - r_RollForceZeroReference_F0[5]) / r_MillStiffnessModulus_M[5] * 1000.0;

(* Stand 5 Backup Roll Hydrodynamic Journal Oil Film Compensation *)
r_UtilityTempReal4 := i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425; (* Linear surface speed [m/min] *)
r_OilFilmSpeedCompensation[5] := (r_OilFilmCoeff_K1[5] * r_UtilityTempReal4) + (r_OilFilmCoeff_K2[5] * r_UtilityTempReal4 * r_UtilityTempReal4);

(* Stand 5 Cumulative Roll Wear Tracking *)
IF i_rStand5_DriveSpeed_RPM > 5.0 THEN
    (* Instantaneous tonnage rate: rho(7.85 t/m3) * width [m] * thickness [m] * speed [m/min] * dt [min] *)
    r_CumulativeRolledTonnage[5] := r_CumulativeRolledTonnage[5] + 
        (0.00785 * (i_rTargetStripWidth * 0.001) * (i_rTargetExitThickness * 0.000001) * r_UtilityTempReal4 * (i_rCycleTimeDelta_Sec / 60.0));
    r_RollWearCumulative_DeltaW[5] := r_CumulativeRolledTonnage[5] * r_RollWearRateFactor[5];
END_IF;

(* Stand 5 Roll Eccentricity 2nd-Order Bandstop Puck Filter *)
(* Eliminates backup roll rotational fundamental runout from imprinted gauge error *)
r_EccentricityHarmonicNotchFreq[5] := r_UtilityTempReal4 / (3.14159 * 1.420 * 60.0); (* BUR freq ~3-6 Hz [Hz] *)
IF r_EccentricityHarmonicNotchFreq[5] < 0.5 THEN
    r_EccentricityHarmonicNotchFreq[5] := 0.5;
END_IF;
(* Discrete 2nd-order state-variable notch filter update *)
r_EccentricityFilter_State1[5] := r_EccentricityFilter_State1[5] + 
    (r_EccentricityFilter_State2[5] * 6.28318 * r_EccentricityHarmonicNotchFreq[5] * i_rCycleTimeDelta_Sec);
r_EccentricityFilter_State2[5] := r_EccentricityFilter_State2[5] + 
    ((r_UtilityTempReal2 - r_EccentricityFilter_State1[5] - (0.707 * r_EccentricityFilter_State2[5])) * 6.28318 * r_EccentricityHarmonicNotchFreq[5] * i_rCycleTimeDelta_Sec);
r_EccentricityCompSignal[5] := (r_UtilityTempReal2 - r_EccentricityFilter_State1[5]) * (1000.0 / r_MillStiffnessModulus_M[5]) * 0.45;

(* Stand 5 Final BISRA Gaugemeter Equation Evaluation *)
r_BISRA_EstimatedThickness_H[5] := r_UtilityTempReal3 + 
                                   r_MillHousingStretch_DeltaM[5] + 
                                   r_RollThermalExpansion_DeltaTh[5] + 
                                   r_RollWearCumulative_DeltaW[5] - 
                                   r_OilFilmSpeedCompensation[5] - 
                                   r_EccentricityCompSignal[5];

(* Stand 5 Bland & Ford Forward Slip & Mass-Flow Conservation Estimation *)
r_BlandFordFrictionCoeff[5] := 0.038 - (0.000008 * r_UtilityTempReal4) + (0.00025 * (60.0 - i_rEmulsionTemperature));
IF r_BlandFordFrictionCoeff[5] < 0.022 THEN
    r_BlandFordFrictionCoeff[5] := 0.022;
ELSIF r_BlandFordFrictionCoeff[5] > 0.065 THEN
    r_BlandFordFrictionCoeff[5] := 0.065;
END_IF;

(* Simplified Bland-Ford forward slip: f = (R'/h) * (alpha/2 - alpha^2/(4*mu))^2 *)
r_ForwardSlipFactor[5] := 0.028 + (0.00015 * r_UtilityTempReal2 / 1000.0) - (0.00008 * r_UtilityTempReal4 / 100.0);
IF r_ForwardSlipFactor[5] < 0.008 THEN
    r_ForwardSlipFactor[5] := 0.008;
ELSIF r_ForwardSlipFactor[5] > 0.065 THEN
    r_ForwardSlipFactor[5] := 0.065;
END_IF;

(* --- 3.3 Stand 5 Exit Thickness Deviation & Slip Feedback to Outputs --- *)
o_rExitThickness_Deviation := o_rExitThickness_Voted - i_rTargetExitThickness;
o_rForwardSlip_Stand5_Est := r_ForwardSlipFactor[5] * 100.0; (* Percentage [%] *)

