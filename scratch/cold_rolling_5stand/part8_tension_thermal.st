(* ============================================================================================== *)
(* PHASE 7: INTER-STAND HYDRAULIC TENSION LEVELLING & ROLL THERMAL CROWN OBSERVER                 *)
(* Multivariable decoupled tension regulation across Stands 1..4 relative to Stand 5 master pivot *)
(* and 2D finite-difference work roll thermal expansion crown simulation.                         *)
(* ============================================================================================== *)

(* --- 7.1 Inter-Stand Strip Specific Tension PI Control --- *)
(* Stand 1-2 Inter-Stand Tension Regulation *)
r_TensionError_S1S2 := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S1S2 := r_TensionIntegral_S1S2 + (r_TensionError_S1S2 * i_rCycleTimeDelta_Sec);
    (* Anti-windup clamping *)
    IF r_TensionIntegral_S1S2 > 150.0 THEN
        r_TensionIntegral_S1S2 := 150.0;
    ELSIF r_TensionIntegral_S1S2 < -150.0 THEN
        r_TensionIntegral_S1S2 := -150.0;
    END_IF;
    o_rStand1_SpeedTrim_RPM := o_rStand1_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S1S2) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S1S2)) * r_TensionDecouplingRatio_S1;
ELSE
    r_TensionIntegral_S1S2 := 0.0;
END_IF;

(* Stand 2-3 Inter-Stand Tension Regulation *)
r_TensionError_S2S3 := i_rInterStandTension_S2S3_Meas - i_rTargetStripTension_S2S3;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S2S3 := r_TensionIntegral_S2S3 + (r_TensionError_S2S3 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S2S3 > 150.0 THEN
        r_TensionIntegral_S2S3 := 150.0;
    ELSIF r_TensionIntegral_S2S3 < -150.0 THEN
        r_TensionIntegral_S2S3 := -150.0;
    END_IF;
    o_rStand2_SpeedTrim_RPM := o_rStand2_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S2S3) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S2S3)) * r_TensionDecouplingRatio_S2;
ELSE
    r_TensionIntegral_S2S3 := 0.0;
END_IF;

(* Stand 3-4 Inter-Stand Tension Regulation *)
r_TensionError_S3S4 := i_rInterStandTension_S3S4_Meas - i_rTargetStripTension_S3S4;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S3S4 := r_TensionIntegral_S3S4 + (r_TensionError_S3S4 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S3S4 > 150.0 THEN
        r_TensionIntegral_S3S4 := 150.0;
    ELSIF r_TensionIntegral_S3S4 < -150.0 THEN
        r_TensionIntegral_S3S4 := -150.0;
    END_IF;
    o_rStand3_SpeedTrim_RPM := o_rStand3_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S3S4) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S3S4)) * r_TensionDecouplingRatio_S3;
ELSE
    r_TensionIntegral_S3S4 := 0.0;
END_IF;

(* Stand 4-5 Inter-Stand Tension Regulation *)
r_TensionError_S4S5 := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;
IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy THEN
    r_TensionIntegral_S4S5 := r_TensionIntegral_S4S5 + (r_TensionError_S4S5 * i_rCycleTimeDelta_Sec);
    IF r_TensionIntegral_S4S5 > 150.0 THEN
        r_TensionIntegral_S4S5 := 150.0;
    ELSIF r_TensionIntegral_S4S5 < -150.0 THEN
        r_TensionIntegral_S4S5 := -150.0;
    END_IF;
    o_rStand4_SpeedTrim_RPM := o_rStand4_SpeedTrim_RPM - 
        ((r_TensionGain_Kp * r_TensionError_S4S5) + ((r_TensionGain_Kp / r_TensionGain_Ti) * r_TensionIntegral_S4S5)) * r_TensionDecouplingRatio_S4;
ELSE
    r_TensionIntegral_S4S5 := 0.0;
END_IF;

(* --- 7.2 2D Finite-Difference Work Roll Thermal Diffusion Model (Stand 5) --- *)
(* 8 Axial Barrel Zones x 4 Radial Depth Nodes *)
FOR di_LoopIndex_i := 1 TO 8 DO
    (* Store previous temperature matrix *)
    FOR di_LoopIndex_j := 1 TO 4 DO
        r_RollThermalNodes_T_Prev[di_LoopIndex_i, di_LoopIndex_j] := r_RollThermalNodes_T[di_LoopIndex_i, di_LoopIndex_j];
    END_FOR;

    (* Heat flux into surface node 4: Q_bite = mu * F * v_rel + Q_def *)
    r_BiteHeatGeneration_Q[di_LoopIndex_i] := 0.035 * (0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS)) * 
        (i_rStand5_DriveSpeed_RPM * 0.0445) * 0.12;
    (* Cooling heat removal: Q_cool = h_conv * (T_surf - T_emuls) * (duty / 100) *)
    r_CoolingHeatRemoval_Q[di_LoopIndex_i] := 1850.0 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - i_rEmulsionTemperature) * 
        (r_CoolingZoneDutyCycle_PWM[di_LoopIndex_i * 4] / 100.0) * 0.001;

    (* Finite difference update on core, intermediate, and surface nodes *)
    (* Core Node 1: zero flux boundary *)
    r_RollThermalNodes_T[di_LoopIndex_i, 1] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1] + 
        (0.00045 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));
    (* Intermediate Nodes 2 & 3 *)
    r_RollThermalNodes_T[di_LoopIndex_i, 2] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2] + 
        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 1]) * (i_rCycleTimeDelta_Sec / 0.002));
    r_RollThermalNodes_T[di_LoopIndex_i, 3] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] + 
        (0.00042 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] - (2.0 * r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3]) + r_RollThermalNodes_T_Prev[di_LoopIndex_i, 2]) * (i_rCycleTimeDelta_Sec / 0.002));
    (* Surface Node 4 with boundary fluxes *)
    r_RollThermalNodes_T[di_LoopIndex_i, 4] := r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4] + 
        (((0.00038 * (r_RollThermalNodes_T_Prev[di_LoopIndex_i, 3] - r_RollThermalNodes_T_Prev[di_LoopIndex_i, 4])) + 
          (0.00015 * (r_BiteHeatGeneration_Q[di_LoopIndex_i] - r_CoolingHeatRemoval_Q[di_LoopIndex_i]))) * (i_rCycleTimeDelta_Sec / 0.002));

    (* Integrate thermal expansion across radial nodes: delta_D = 2 * alpha * D * (T_mean - T_ref) *)
    r_UtilityTempReal1 := 0.25 * (r_RollThermalNodes_T[di_LoopIndex_i, 1] + r_RollThermalNodes_T[di_LoopIndex_i, 2] + 
                                  r_RollThermalNodes_T[di_LoopIndex_i, 3] + r_RollThermalNodes_T[di_LoopIndex_i, 4]);
    r_RollThermalCrownProfile[di_LoopIndex_i] := 2.0 * r_RollThermalExpansionCoeff * r_WorkRollDiameter_Nominal * 
        (r_UtilityTempReal1 - 40.0) * 1000.0; (* Thermal crown in [um] *)
END_FOR;

(* Center barrel thermal crown assignment *)
r_RollThermalExpansion_DeltaTh[5] := r_RollThermalCrownProfile[4];
o_rRollThermalCrown_Stand5_Est := r_RollThermalCrownProfile[4];

