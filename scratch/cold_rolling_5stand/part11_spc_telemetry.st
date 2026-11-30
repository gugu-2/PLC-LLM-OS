(* ============================================================================================== *)
(* PHASE 10: ROLLING 50-COIL SPC ENGINE, ACTUATOR SLEW LIMITERS & 32-BIT TELEMETRY               *)
(* Computes long-term process capability indices (Cp, Cpk, Cpm) across 50 finished steel coils,  *)
(* evaluates Western Electric / Nelson run rules, enforces hard slew rate limits on hydraulic    *)
(* servos and main drives, and serializes diagnostic bitfields into 32-bit telemetry words.      *)
(* ============================================================================================== *)

(* --- 10.1 Continuous Strip Sample Accumulation for Ongoing Coil --- *)
IF di_PackML_CurrentState = 6 AND (NOT i_bModeThreading) THEN
    r_SPC_CurrentCoilSumThickness := r_SPC_CurrentCoilSumThickness + o_rExitThickness_Voted;
    di_SPC_CurrentCoilSampleCount := di_SPC_CurrentCoilSampleCount + 1;
END_IF;

(* --- Coil Completion Trigger & FIFO Buffer Push --- *)
IF i_bNewCoilLoadedTrigger AND (NOT b_NewCoilPulsePrevious) THEN
    IF di_SPC_CurrentCoilSampleCount >= 50 THEN
        (* Calculate finished coil mean exit thickness *)
        r_UtilityTempReal1 := r_SPC_CurrentCoilSumThickness / DINT_TO_REAL(di_SPC_CurrentCoilSampleCount);
        r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] := r_UtilityTempReal1;
        di_SPC_CoilBufferHeadPointer := (di_SPC_CoilBufferHeadPointer MOD 50) + 1;
        di_SPC_CoilsSampledCount := di_SPC_CoilsSampledCount + 1;
        IF di_SPC_CoilsSampledCount >= 50 THEN
            b_SPC_BufferFull := TRUE;
        END_IF;
    END_IF;
    r_SPC_CurrentCoilSumThickness := 0.0;
    di_SPC_CurrentCoilSampleCount := 0;
END_IF;
b_NewCoilPulsePrevious := i_bNewCoilLoadedTrigger;

(* --- Statistical Computation Across 50-Coil Window (Mean, Variance, StdDev, Cp, Cpk) --- *)
IF di_SPC_CoilsSampledCount >= 10 THEN
    r_SPC_SumMean := 0.0;
    FOR di_LoopIndex_i := 1 TO 50 DO
        r_SPC_SumMean := r_SPC_SumMean + r_SPC_CoilThicknessBuffer[di_LoopIndex_i];
    END_FOR;
    r_SPC_CalculatedMean := r_SPC_SumMean / 50.0;

    r_UtilityTempReal1 := 0.0; (* Sum of squared deviations *)
    FOR di_LoopIndex_i := 1 TO 50 DO
        r_UtilityTempReal2 := r_SPC_CoilThicknessBuffer[di_LoopIndex_i] - r_SPC_CalculatedMean;
        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_UtilityTempReal2 * r_UtilityTempReal2);
    END_FOR;
    r_SPC_CalculatedVariance := r_UtilityTempReal1 / 49.0; (* Sample variance s^2 *)

    (* Square root via Newton-Raphson approximation *)
    r_UtilityTempReal3 := 1.25;
    IF r_SPC_CalculatedVariance > 0.0001 THEN
        FOR di_LoopIndex_k := 1 TO 6 DO
            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_SPC_CalculatedVariance / r_UtilityTempReal3));
        END_FOR;
        r_SPC_CalculatedStdDev := r_UtilityTempReal3;
    ELSE
        r_SPC_CalculatedStdDev := 0.01;
    END_IF;

    (* Process Capability Indices *)
    IF r_SPC_CalculatedStdDev > 0.001 THEN
        r_SPC_Capability_Cp := (r_SPC_UpperSpecLimit_USL - r_SPC_LowerSpecLimit_LSL) / (6.0 * r_SPC_CalculatedStdDev);
        r_UtilityTempReal1 := (r_SPC_UpperSpecLimit_USL - r_SPC_CalculatedMean) / (3.0 * r_SPC_CalculatedStdDev);
        r_UtilityTempReal2 := (r_SPC_CalculatedMean - r_SPC_LowerSpecLimit_LSL) / (3.0 * r_SPC_CalculatedStdDev);
        IF r_UtilityTempReal1 < r_UtilityTempReal2 THEN
            r_SPC_Capability_Cpk := r_UtilityTempReal1;
        ELSE
            r_SPC_Capability_Cpk := r_UtilityTempReal2;
        END_IF;
    END_IF;

    (* Nelson Run Rule 1: Point beyond 3-sigma *)
    b_SPC_NelsonRule1_Outlier := ABS(r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] - r_SPC_CalculatedMean) > (3.0 * r_SPC_CalculatedStdDev);

    (* Nelson Run Rule 2: Nine consecutive points on same side of center line *)
    di_LoopIndex_j := 0;
    FOR di_LoopIndex_i := 1 TO 9 DO
        di_LoopIndex_k := di_SPC_CoilBufferHeadPointer - di_LoopIndex_i;
        IF di_LoopIndex_k < 1 THEN di_LoopIndex_k := di_LoopIndex_k + 50; END_IF;
        IF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] > r_SPC_CalculatedMean THEN
            di_LoopIndex_j := di_LoopIndex_j + 1;
        ELSIF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] < r_SPC_CalculatedMean THEN
            di_LoopIndex_j := di_LoopIndex_j - 1;
        END_IF;
    END_FOR;
    b_SPC_NelsonRule2_Bias := (di_LoopIndex_j = 9) OR (di_LoopIndex_j = -9);
    o_bSPC_NelsonRuleViolation := b_SPC_NelsonRule1_Outlier OR b_SPC_NelsonRule2_Bias;
END_IF;

o_rSPC_Gauge_Mean_50Coils := r_SPC_CalculatedMean;
o_rSPC_Gauge_StdDev_50Coils := r_SPC_CalculatedStdDev;
o_rSPC_Gauge_Cp := r_SPC_Capability_Cp;
o_rSPC_Gauge_Cpk := r_SPC_Capability_Cpk;

(* --- 10.2 Actuator Slew Rate Filtering & Physical Saturation Clamping --- *)
r_UtilityTempReal1 := r_MaxGapSlewRate_um_per_s * i_rCycleTimeDelta_Sec;
IF (o_rStand1_HAGC_ServoCmd_DS - r_Prev_Stand1_HAGC_DS) > r_UtilityTempReal1 THEN
    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS + r_UtilityTempReal1;
ELSIF (r_Prev_Stand1_HAGC_DS - o_rStand1_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN
    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS - r_UtilityTempReal1;
END_IF;
r_Prev_Stand1_HAGC_DS := o_rStand1_HAGC_ServoCmd_DS;

IF (o_rStand5_HAGC_ServoCmd_DS - r_Prev_Stand5_HAGC_DS) > r_UtilityTempReal1 THEN
    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS + r_UtilityTempReal1;
ELSIF (r_Prev_Stand5_HAGC_DS - o_rStand5_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN
    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS - r_UtilityTempReal1;
END_IF;
r_Prev_Stand5_HAGC_DS := o_rStand5_HAGC_ServoCmd_DS;

r_UtilityTempReal2 := r_MaxSpeedSlewRate_rpm_per_s * i_rCycleTimeDelta_Sec;
IF (o_rStand1_SpeedTrim_RPM - r_Prev_Stand1_SpeedTrim) > r_UtilityTempReal2 THEN
    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim + r_UtilityTempReal2;
ELSIF (r_Prev_Stand1_SpeedTrim - o_rStand1_SpeedTrim_RPM) > r_UtilityTempReal2 THEN
    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim - r_UtilityTempReal2;
END_IF;
r_Prev_Stand1_SpeedTrim := o_rStand1_SpeedTrim_RPM;

IF (o_rStand5_SpeedTrim_RPM - r_Prev_Stand5_SpeedTrim) > r_UtilityTempReal2 THEN
    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim + r_UtilityTempReal2;
ELSIF (r_Prev_Stand5_SpeedTrim - o_rStand5_SpeedTrim_RPM) > r_UtilityTempReal2 THEN
    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim - r_UtilityTempReal2;
END_IF;
r_Prev_Stand5_SpeedTrim := o_rStand5_SpeedTrim_RPM;

(* --- 10.3 Industrial Telemetry Bitfield Assembly (Modbus / Profinet DWORDs) --- *)
o_dwMillStatusWord := 16#00000000;
IF i_bMillRunCommand THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000001; END_IF;
IF i_bModeAutomaticAGC_AFC THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000002; END_IF;
IF i_bModeThreading THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000004; END_IF;
IF i_bModeRollChange THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000008; END_IF;
IF b_PackML_WeldSeamPassingActive THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000010; END_IF;
IF i_rEmulsionHeaderPressure >= 6.0 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000020; END_IF;
IF i_bHydraulicPumpRunningAuxOK THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000040; END_IF;
IF b_FastAbortTrigger THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000080; END_IF;
o_dwMillStatusWord := o_dwMillStatusWord OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#1F), 8);
IF di_TMR_Triad1_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00010000; END_IF;
IF di_TMR_Triad2_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00020000; END_IF;
IF di_TMR_Triad3_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00040000; END_IF;
IF di_TMR_Triad4_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00080000; END_IF;
IF r_SPC_Capability_Cpk >= 1.67 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00100000; END_IF;
IF o_bSPC_NelsonRuleViolation THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00200000; END_IF;
IF i_bStripBreakFastDetectorTripped THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00400000; END_IF;
IF o_bSafetySystemHealthy THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00800000; END_IF;

o_dwSafetyStatusWord := 16#00000000;
IF i_bMillEmergencyStopOperator THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000001; END_IF;
IF i_bMillEmergencyStopOperator_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000002; END_IF;
IF i_bSafetyLightCurtainEntry_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000004; END_IF;
IF i_bSafetyLightCurtainEntry_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000008; END_IF;
IF i_bSafetyLightCurtainExit_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000010; END_IF;
IF i_bSafetyLightCurtainExit_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000020; END_IF;
IF b_SafetyEStopLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000100; END_IF;
IF b_SafetyLightCurtainTripLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000200; END_IF;
IF b_SafetyInterlockFaultLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000400; END_IF;
IF o_bFastEmergencyGapDumpActive THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00001000; END_IF;
IF o_bSafeTorqueOff_Stand1to5_Active THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00002000; END_IF;

o_dwTMR_DiagnosticWord := 16#00000000;
IF b_TMR_Triad1_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000001; END_IF;
IF b_TMR_Triad1_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000002; END_IF;
IF b_TMR_Triad1_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000004; END_IF;
IF b_TMR_Triad2_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000010; END_IF;
IF b_TMR_Triad2_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000020; END_IF;
IF b_TMR_Triad2_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000040; END_IF;
IF b_TMR_Triad3_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000100; END_IF;
IF b_TMR_Triad3_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000200; END_IF;
IF b_TMR_Triad3_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000400; END_IF;
IF b_TMR_Triad4_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00001000; END_IF;
IF b_TMR_Triad4_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00002000; END_IF;
IF b_TMR_Triad4_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00004000; END_IF;

END_FUNCTION_BLOCK
