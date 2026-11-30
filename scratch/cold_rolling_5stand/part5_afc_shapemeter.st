(* ============================================================================================== *)
(* PHASE 4: DYNAMIC AUTOMATIC FLATNESS CONTROL (AFC) & 32-ZONE SHAPEMETER DECOMPOSITION          *)
(* Computes differential stress profile, I-unit strain conversion, Legendre polynomial           *)
(* decomposition (tilt, crown, quarter-buckle, residual RMS), and distributes correction commands *)
(* to WRB, IRB, CVC intermediate roll shifting, differential gap tilt, and 32 cooling sprays.   *)
(* ============================================================================================== *)

(* --- 4.1 Shapemeter Stress Acquisition Across 32 Measuring Zones --- *)
r_Shapemeter_ZoneStress[1] := i_rShapemeterStress_Zone01;
r_Shapemeter_ZoneStress[2] := i_rShapemeterStress_Zone02;
r_Shapemeter_ZoneStress[3] := i_rShapemeterStress_Zone03;
r_Shapemeter_ZoneStress[4] := i_rShapemeterStress_Zone04;
r_Shapemeter_ZoneStress[5] := i_rShapemeterStress_Zone05;
r_Shapemeter_ZoneStress[6] := i_rShapemeterStress_Zone06;
r_Shapemeter_ZoneStress[7] := i_rShapemeterStress_Zone07;
r_Shapemeter_ZoneStress[8] := i_rShapemeterStress_Zone08;
r_Shapemeter_ZoneStress[9] := i_rShapemeterStress_Zone09;
r_Shapemeter_ZoneStress[10] := i_rShapemeterStress_Zone10;
r_Shapemeter_ZoneStress[11] := i_rShapemeterStress_Zone11;
r_Shapemeter_ZoneStress[12] := i_rShapemeterStress_Zone12;
r_Shapemeter_ZoneStress[13] := i_rShapemeterStress_Zone13;
r_Shapemeter_ZoneStress[14] := i_rShapemeterStress_Zone14;
r_Shapemeter_ZoneStress[15] := i_rShapemeterStress_Zone15;
r_Shapemeter_ZoneStress[16] := i_rShapemeterStress_Zone16;
r_Shapemeter_ZoneStress[17] := i_rShapemeterStress_Zone17;
r_Shapemeter_ZoneStress[18] := i_rShapemeterStress_Zone18;
r_Shapemeter_ZoneStress[19] := i_rShapemeterStress_Zone19;
r_Shapemeter_ZoneStress[20] := i_rShapemeterStress_Zone20;
r_Shapemeter_ZoneStress[21] := i_rShapemeterStress_Zone21;
r_Shapemeter_ZoneStress[22] := i_rShapemeterStress_Zone22;
r_Shapemeter_ZoneStress[23] := i_rShapemeterStress_Zone23;
r_Shapemeter_ZoneStress[24] := i_rShapemeterStress_Zone24;
r_Shapemeter_ZoneStress[25] := i_rShapemeterStress_Zone25;
r_Shapemeter_ZoneStress[26] := i_rShapemeterStress_Zone26;
r_Shapemeter_ZoneStress[27] := i_rShapemeterStress_Zone27;
r_Shapemeter_ZoneStress[28] := i_rShapemeterStress_Zone28;
r_Shapemeter_ZoneStress[29] := i_rShapemeterStress_Zone29;
r_Shapemeter_ZoneStress[30] := i_rShapemeterStress_Zone30;
r_Shapemeter_ZoneStress[31] := i_rShapemeterStress_Zone31;
r_Shapemeter_ZoneStress[32] := i_rShapemeterStress_Zone32;

(* --- 4.2 Active Zone Identification & Mean Strip Tensile Stress Calculation --- *)
r_UtilityTempReal1 := 0.0; (* Sum of stresses [N/mm2] *)
di_LoopIndex_i := 0;     (* Active zones count [-] *)
FOR di_LoopIndex_j := 1 TO 32 DO
    (* Zone center position in mm from mill centerline: y_mm = ZoneCoordinate_Y * 1000.0 *)
    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;
    (* Active if within half strip width (+/- 15 mm margin) *)
    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND
       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) AND
       (r_Shapemeter_ZoneStress[di_LoopIndex_j] > 5.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + r_Shapemeter_ZoneStress[di_LoopIndex_j];
        di_LoopIndex_i := di_LoopIndex_i + 1;
    END_IF;
END_FOR;

IF di_LoopIndex_i >= 8 THEN
    r_UtilityTempReal3 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i); (* Mean tension stress [N/mm2] *)
ELSE
    r_UtilityTempReal3 := 120.0; (* Default baseline tension stress [N/mm2] *)
END_IF;

(* --- 4.3 Conversion of Differential Stress to Elongation Strain in I-Units --- *)
(* delta_I = - (sigma - sigma_mean) / E_Young * 1.0E5, E = 210,000 N/mm2 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    r_UtilityTempReal2 := r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0;
    IF (r_UtilityTempReal2 >= (-0.5 * i_rTargetStripWidth - 15.0)) AND
       (r_UtilityTempReal2 <= ( 0.5 * i_rTargetStripWidth + 15.0)) THEN
        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := r_Shapemeter_ZoneStress[di_LoopIndex_j] - r_UtilityTempReal3;
        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := - (r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] / 210000.0) * 100000.0;
        (* Target parabolic crown: target = 3.0 * (y^2 - 0.333) [I-units] to give slight edge tension *)
        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 3.0 * ((r_ZoneCoordinate_Y[di_LoopIndex_j] * r_ZoneCoordinate_Y[di_LoopIndex_j]) - 0.33333);
        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] - r_Shapemeter_TargetFlatness_I[di_LoopIndex_j];
    ELSE
        r_Shapemeter_ZoneTensionDiff[di_LoopIndex_j] := 0.0;
        r_Shapemeter_ZoneFlatness_I[di_LoopIndex_j] := 0.0;
        r_Shapemeter_TargetFlatness_I[di_LoopIndex_j] := 0.0;
        r_Shapemeter_FlatnessError_I[di_LoopIndex_j] := 0.0;
    END_IF;
END_FOR;

(* --- 4.4 Orthogonal Legendre Polynomial Flatness Parameter Extraction --- *)
(* Computes inner products: Lambda_1 (Tilt), Lambda_2 (Parabolic Crown), Lambda_4 (Quarter-Buckle) *)
r_UtilityTempReal1 := 0.0; (* Sum P1*e *)
r_UtilityTempReal2 := 0.0; (* Sum P1*P1 *)
r_UtilityTempReal3 := 0.0; (* Sum P2*e *)
r_UtilityTempReal4 := 0.0; (* Sum P2*P2 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);
        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P1_Tilt[di_LoopIndex_j] * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]);
        r_UtilityTempReal3 := r_UtilityTempReal3 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);
        r_UtilityTempReal4 := r_UtilityTempReal4 + (r_LegendreBasis_P2_Parabolic[di_LoopIndex_j] * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]);
    END_IF;
END_FOR;

IF r_UtilityTempReal2 > 0.001 THEN
    r_FlatnessParam_Lambda1_Tilt := r_UtilityTempReal1 / r_UtilityTempReal2;
ELSE
    r_FlatnessParam_Lambda1_Tilt := 0.0;
END_IF;

IF r_UtilityTempReal4 > 0.001 THEN
    r_FlatnessParam_Lambda2_Crown := r_UtilityTempReal3 / r_UtilityTempReal4;
ELSE
    r_FlatnessParam_Lambda2_Crown := 0.0;
END_IF;

r_UtilityTempReal1 := 0.0; (* Sum P4*e *)
r_UtilityTempReal2 := 0.0; (* Sum P4*P4 *)
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_Shapemeter_FlatnessError_I[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);
        r_UtilityTempReal2 := r_UtilityTempReal2 + (r_LegendreBasis_P4_Quartic[di_LoopIndex_j] * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]);
    END_IF;
END_FOR;

IF r_UtilityTempReal2 > 0.001 THEN
    r_FlatnessParam_Lambda4_Quarter := r_UtilityTempReal1 / r_UtilityTempReal2;
ELSE
    r_FlatnessParam_Lambda4_Quarter := 0.0;
END_IF;

(* --- 4.5 Residual Flatness Profile & Root-Mean-Square (RMS) Calculation --- *)
r_UtilityTempReal1 := 0.0; (* Sum of squared residuals *)
di_LoopIndex_i := 0;
FOR di_LoopIndex_j := 1 TO 32 DO
    IF ABS(r_ZoneCoordinate_Y[di_LoopIndex_j] * 1000.0) <= (0.5 * i_rTargetStripWidth + 15.0) THEN
        r_FlatnessResidualProfile[di_LoopIndex_j] := r_Shapemeter_FlatnessError_I[di_LoopIndex_j] - 
            ((r_FlatnessParam_Lambda1_Tilt * r_LegendreBasis_P1_Tilt[di_LoopIndex_j]) + 
             (r_FlatnessParam_Lambda2_Crown * r_LegendreBasis_P2_Parabolic[di_LoopIndex_j]) + 
             (r_FlatnessParam_Lambda4_Quarter * r_LegendreBasis_P4_Quartic[di_LoopIndex_j]));
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_FlatnessResidualProfile[di_LoopIndex_j] * r_FlatnessResidualProfile[di_LoopIndex_j]);
        di_LoopIndex_i := di_LoopIndex_i + 1;
    ELSE
        r_FlatnessResidualProfile[di_LoopIndex_j] := 0.0;
    END_IF;
END_FOR;

IF di_LoopIndex_i > 0 THEN
    (* Integer / Newton-Raphson square root for RMS in IEC ST *)
    r_UtilityTempReal2 := r_UtilityTempReal1 / DINT_TO_REAL(di_LoopIndex_i);
    r_UtilityTempReal3 := 2.5; (* Initial guess *)
    IF r_UtilityTempReal2 > 0.0001 THEN
        FOR di_LoopIndex_k := 1 TO 6 DO
            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_UtilityTempReal2 / r_UtilityTempReal3));
        END_FOR;
        r_FlatnessResidual_RMS := r_UtilityTempReal3;
    ELSE
        r_FlatnessResidual_RMS := 0.0;
    END_IF;
ELSE
    r_FlatnessResidual_RMS := 0.0;
END_IF;

o_rFlatness_Residual_RMS := r_FlatnessResidual_RMS;
o_rFlatness_Poly_Lambda1_Tilt := r_FlatnessParam_Lambda1_Tilt;
o_rFlatness_Poly_Lambda2_Parabolic := r_FlatnessParam_Lambda2_Crown;
o_rFlatness_Poly_Lambda4_Quartic := r_FlatnessParam_Lambda4_Quarter;

(* --- 4.6 Multivariable Flatness Actuator Command Distribution --- *)
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy AND (NOT o_bFastEmergencyGapDumpActive) THEN
    (* 1. Asymmetrical Tilt -> Stand 5 Differential Roll Gap Offset [um] *)
    o_rStand5_GapTiltOffset_DSOS := r_FlatnessParam_Lambda1_Tilt * r_Sensitivity_Tilt_to_Lambda1;
    IF o_rStand5_GapTiltOffset_DSOS > 150.0 THEN
        o_rStand5_GapTiltOffset_DSOS := 150.0;
    ELSIF o_rStand5_GapTiltOffset_DSOS < -150.0 THEN
        o_rStand5_GapTiltOffset_DSOS := -150.0;
    END_IF;

    (* 2. Symmetrical Crown -> Stand 5 Work Roll Bending (WRB) Trim [bar] *)
    r_UtilityTempReal1 := r_FlatnessParam_Lambda2_Crown * r_Sensitivity_WRB_to_Lambda2;
    o_rStand5_WR_BendingCmd_DS := 120.0 + r_UtilityTempReal1; (* 120 bar nominal WRB *)
    o_rStand5_WR_BendingCmd_OS := 120.0 + r_UtilityTempReal1;
    o_rStand5_IMR_BendingCmd_DS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);
    o_rStand5_IMR_BendingCmd_OS := 90.0 + (r_FlatnessParam_Lambda2_Crown * r_Sensitivity_IRB_to_Lambda2);

    (* 3. Quartic Quarter-Buckle -> Intermediate Roll Shifting (IRS / CVC) [mm] *)
    r_UtilityTempReal2 := r_FlatnessParam_Lambda4_Quarter * r_Sensitivity_IRS_to_Lambda4;
    o_rStand5_IMR_ShiftCmd := r_UtilityTempReal2;
    IF o_rStand5_IMR_ShiftCmd > 120.0 THEN
        o_rStand5_IMR_ShiftCmd := 120.0;
    ELSIF o_rStand5_IMR_ShiftCmd < -120.0 THEN
        o_rStand5_IMR_ShiftCmd := -120.0;
    END_IF;

    (* 4. High-Order Residual Ripples -> 32-Zone Segmented Roll Cooling Sprays [%] *)
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[1] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[1] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_01 := r_CoolingZoneDutyCycle_PWM[1];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[2] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[2] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_02 := r_CoolingZoneDutyCycle_PWM[2];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[3] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[3] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_03 := r_CoolingZoneDutyCycle_PWM[3];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[4] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[4] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_04 := r_CoolingZoneDutyCycle_PWM[4];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[5] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[5] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_05 := r_CoolingZoneDutyCycle_PWM[5];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[6] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[6] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_06 := r_CoolingZoneDutyCycle_PWM[6];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[7] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[7] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_07 := r_CoolingZoneDutyCycle_PWM[7];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[8] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[8] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_08 := r_CoolingZoneDutyCycle_PWM[8];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[9] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[9] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_09 := r_CoolingZoneDutyCycle_PWM[9];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[10] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[10] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_10 := r_CoolingZoneDutyCycle_PWM[10];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[11] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[11] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_11 := r_CoolingZoneDutyCycle_PWM[11];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[12] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[12] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_12 := r_CoolingZoneDutyCycle_PWM[12];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[13] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[13] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_13 := r_CoolingZoneDutyCycle_PWM[13];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[14] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[14] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_14 := r_CoolingZoneDutyCycle_PWM[14];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[15] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[15] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_15 := r_CoolingZoneDutyCycle_PWM[15];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[16] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[16] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_16 := r_CoolingZoneDutyCycle_PWM[16];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[17] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[17] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_17 := r_CoolingZoneDutyCycle_PWM[17];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[18] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[18] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_18 := r_CoolingZoneDutyCycle_PWM[18];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[19] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[19] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_19 := r_CoolingZoneDutyCycle_PWM[19];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[20] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[20] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_20 := r_CoolingZoneDutyCycle_PWM[20];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[21] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[21] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_21 := r_CoolingZoneDutyCycle_PWM[21];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[22] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[22] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_22 := r_CoolingZoneDutyCycle_PWM[22];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[23] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[23] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_23 := r_CoolingZoneDutyCycle_PWM[23];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[24] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[24] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_24 := r_CoolingZoneDutyCycle_PWM[24];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[25] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[25] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_25 := r_CoolingZoneDutyCycle_PWM[25];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[26] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[26] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_26 := r_CoolingZoneDutyCycle_PWM[26];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[27] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[27] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_27 := r_CoolingZoneDutyCycle_PWM[27];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[28] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[28] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_28 := r_CoolingZoneDutyCycle_PWM[28];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[29] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[29] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_29 := r_CoolingZoneDutyCycle_PWM[29];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[30] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[30] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_30 := r_CoolingZoneDutyCycle_PWM[30];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[31] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[31] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_31 := r_CoolingZoneDutyCycle_PWM[31];
    r_UtilityTempReal3 := 25.0 + (r_FlatnessResidualProfile[32] * 2.85);
    IF r_UtilityTempReal3 < 0.0 THEN
        r_UtilityTempReal3 := 0.0;
    ELSIF r_UtilityTempReal3 > 100.0 THEN
        r_UtilityTempReal3 := 100.0;
    END_IF;
    r_CoolingZoneDutyCycle_PWM[32] := r_UtilityTempReal3;
    o_rCoolingSprayZonePWM_32 := r_CoolingZoneDutyCycle_PWM[32];
ELSE
    o_rStand5_GapTiltOffset_DSOS := 0.0;
    o_rStand5_WR_BendingCmd_DS := 100.0;
    o_rStand5_WR_BendingCmd_OS := 100.0;
    o_rStand5_IMR_BendingCmd_DS := 80.0;
    o_rStand5_IMR_BendingCmd_OS := 80.0;
    o_rStand5_IMR_ShiftCmd := 0.0;
    r_CoolingZoneDutyCycle_PWM[1] := 20.0;
    o_rCoolingSprayZonePWM_01 := 20.0;
    r_CoolingZoneDutyCycle_PWM[2] := 20.0;
    o_rCoolingSprayZonePWM_02 := 20.0;
    r_CoolingZoneDutyCycle_PWM[3] := 20.0;
    o_rCoolingSprayZonePWM_03 := 20.0;
    r_CoolingZoneDutyCycle_PWM[4] := 20.0;
    o_rCoolingSprayZonePWM_04 := 20.0;
    r_CoolingZoneDutyCycle_PWM[5] := 20.0;
    o_rCoolingSprayZonePWM_05 := 20.0;
    r_CoolingZoneDutyCycle_PWM[6] := 20.0;
    o_rCoolingSprayZonePWM_06 := 20.0;
    r_CoolingZoneDutyCycle_PWM[7] := 20.0;
    o_rCoolingSprayZonePWM_07 := 20.0;
    r_CoolingZoneDutyCycle_PWM[8] := 20.0;
    o_rCoolingSprayZonePWM_08 := 20.0;
    r_CoolingZoneDutyCycle_PWM[9] := 20.0;
    o_rCoolingSprayZonePWM_09 := 20.0;
    r_CoolingZoneDutyCycle_PWM[10] := 20.0;
    o_rCoolingSprayZonePWM_10 := 20.0;
    r_CoolingZoneDutyCycle_PWM[11] := 20.0;
    o_rCoolingSprayZonePWM_11 := 20.0;
    r_CoolingZoneDutyCycle_PWM[12] := 20.0;
    o_rCoolingSprayZonePWM_12 := 20.0;
    r_CoolingZoneDutyCycle_PWM[13] := 20.0;
    o_rCoolingSprayZonePWM_13 := 20.0;
    r_CoolingZoneDutyCycle_PWM[14] := 20.0;
    o_rCoolingSprayZonePWM_14 := 20.0;
    r_CoolingZoneDutyCycle_PWM[15] := 20.0;
    o_rCoolingSprayZonePWM_15 := 20.0;
    r_CoolingZoneDutyCycle_PWM[16] := 20.0;
    o_rCoolingSprayZonePWM_16 := 20.0;
    r_CoolingZoneDutyCycle_PWM[17] := 20.0;
    o_rCoolingSprayZonePWM_17 := 20.0;
    r_CoolingZoneDutyCycle_PWM[18] := 20.0;
    o_rCoolingSprayZonePWM_18 := 20.0;
    r_CoolingZoneDutyCycle_PWM[19] := 20.0;
    o_rCoolingSprayZonePWM_19 := 20.0;
    r_CoolingZoneDutyCycle_PWM[20] := 20.0;
    o_rCoolingSprayZonePWM_20 := 20.0;
    r_CoolingZoneDutyCycle_PWM[21] := 20.0;
    o_rCoolingSprayZonePWM_21 := 20.0;
    r_CoolingZoneDutyCycle_PWM[22] := 20.0;
    o_rCoolingSprayZonePWM_22 := 20.0;
    r_CoolingZoneDutyCycle_PWM[23] := 20.0;
    o_rCoolingSprayZonePWM_23 := 20.0;
    r_CoolingZoneDutyCycle_PWM[24] := 20.0;
    o_rCoolingSprayZonePWM_24 := 20.0;
    r_CoolingZoneDutyCycle_PWM[25] := 20.0;
    o_rCoolingSprayZonePWM_25 := 20.0;
    r_CoolingZoneDutyCycle_PWM[26] := 20.0;
    o_rCoolingSprayZonePWM_26 := 20.0;
    r_CoolingZoneDutyCycle_PWM[27] := 20.0;
    o_rCoolingSprayZonePWM_27 := 20.0;
    r_CoolingZoneDutyCycle_PWM[28] := 20.0;
    o_rCoolingSprayZonePWM_28 := 20.0;
    r_CoolingZoneDutyCycle_PWM[29] := 20.0;
    o_rCoolingSprayZonePWM_29 := 20.0;
    r_CoolingZoneDutyCycle_PWM[30] := 20.0;
    o_rCoolingSprayZonePWM_30 := 20.0;
    r_CoolingZoneDutyCycle_PWM[31] := 20.0;
    o_rCoolingSprayZonePWM_31 := 20.0;
    r_CoolingZoneDutyCycle_PWM[32] := 20.0;
    o_rCoolingSprayZonePWM_32 := 20.0;
END_IF;

