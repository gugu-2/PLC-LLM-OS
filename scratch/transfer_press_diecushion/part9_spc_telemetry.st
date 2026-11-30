(* ============================================================================================== *)
(* PHASE 8: ROLLING 50-STROKE STATISTICAL PROCESS CONTROL (SPC Cp/Cpk) & 32-BIT TELEMETRY        *)
(* Explicit Circular Buffer Indexing, Sample Variance, Newton-Raphson Sqrt, and Modbus/OPC-UA   *)
(* Bit-Packed Diagnostics Registers.                                                             *)
(* ============================================================================================== *)

(* --- 8.1 Rolling Circular Buffer Logging on Stroke Completion --- *)
IF (r_PressCrankVirtualAngle >= 358.0) AND (r_CycleTimerCurrentStroke > 0.80) THEN
    di_SPC_BufferHeadIndex := di_SPC_BufferHeadIndex + 1;
    IF di_SPC_BufferHeadIndex > 50 THEN di_SPC_BufferHeadIndex := 1; END_IF;
    di_SPC_TotalStrokesLogged := di_SPC_TotalStrokesLogged + 1;

    r_SPC_Buffer_PeakTonnage[di_SPC_BufferHeadIndex] := r_EstimatedPressTotalTonnage;
    r_SPC_Buffer_CushionForce[di_SPC_BufferHeadIndex] := r_EstimatedCushionTotalForce;
    r_SPC_Buffer_SlideTilt[di_SPC_BufferHeadIndex] := r_SlideTiltAngle_Magnitude;
    r_SPC_Buffer_TransferClearance[di_SPC_BufferHeadIndex] := r_EstimatedTransferClearanceMargin;
END_IF;

(* --- 8.2 Peak Stamping Tonnage Statistical Capability Calculation --- *)
r_SPC_Accumulator_Sum := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_PeakTonnage[di_LoopIndex_i];
END_FOR;
r_SPC_PeakTonnage_Mean := r_SPC_Accumulator_Sum * 0.020; (* Mean = Sum / 50 *)

r_SPC_Accumulator_SumSquares := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_TempScalar_A := r_SPC_Buffer_PeakTonnage[di_LoopIndex_i] - r_SPC_PeakTonnage_Mean;
    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);
END_FOR;
r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0; (* Bessel unbiased sample variance *)

(* Newton-Raphson 5-Step Sqrt for Peak Tonnage Standard Deviation *)
IF r_SPC_VarianceCalculated > 0.001 THEN
    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_PeakTonnage_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;
ELSE
    r_SPC_PeakTonnage_StdDev := 0.001;
END_IF;

(* Peak Tonnage Cpk Computation *)
r_TempScalar_B := (r_SPC_PeakTonnage_USL - r_SPC_PeakTonnage_Mean) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpu *)
r_TempScalar_C := (r_SPC_PeakTonnage_Mean - r_SPC_PeakTonnage_LSL) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpl *)
IF r_TempScalar_B < r_TempScalar_C THEN
    r_SPC_PeakTonnage_Cpk := r_TempScalar_B;
ELSE
    r_SPC_PeakTonnage_Cpk := r_TempScalar_C;
END_IF;

(* --- 8.3 Active Cushion Blankholder Force Statistical Capability Calculation --- *)
r_SPC_Accumulator_Sum := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_CushionForce[di_LoopIndex_i];
END_FOR;
r_SPC_CushionForce_Mean := r_SPC_Accumulator_Sum * 0.020;

r_SPC_Accumulator_SumSquares := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    r_TempScalar_A := r_SPC_Buffer_CushionForce[di_LoopIndex_i] - r_SPC_CushionForce_Mean;
    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);
END_FOR;
r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0;

(* Newton-Raphson 5-Step Sqrt for Cushion Force Standard Deviation *)
IF r_SPC_VarianceCalculated > 0.001 THEN
    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));
    r_SPC_CushionForce_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;
ELSE
    r_SPC_CushionForce_StdDev := 0.001;
END_IF;

(* Cushion Force Cpk Computation *)
r_TempScalar_B := (r_SPC_CushionForce_USL - r_SPC_CushionForce_Mean) / (3.0 * r_SPC_CushionForce_StdDev);
r_TempScalar_C := (r_SPC_CushionForce_Mean - r_SPC_CushionForce_LSL) / (3.0 * r_SPC_CushionForce_StdDev);
IF r_TempScalar_B < r_TempScalar_C THEN
    r_SPC_CushionForce_Cpk := r_TempScalar_B;
ELSE
    r_SPC_CushionForce_Cpk := r_TempScalar_C;
END_IF;

(* --- 8.4 Worst-Case Slide Tilt Peak Observed over Rolling 50 Strokes --- *)
r_SPC_SlideTilt_MaxObserved := 0.0;
FOR di_LoopIndex_i := 1 TO 50 DO
    IF r_SPC_Buffer_SlideTilt[di_LoopIndex_i] > r_SPC_SlideTilt_MaxObserved THEN
        r_SPC_SlideTilt_MaxObserved := r_SPC_Buffer_SlideTilt[di_LoopIndex_i];
    END_IF;
END_FOR;

(* --- 8.5 32-Bit Bit-Packed Industrial Telemetry & Status Words --- *)
dw_PressTelemetryStatusWord1 := 16#00000000;
IF b_SystemEnable THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000001; END_IF;
IF b_PressInProductionCycle THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000002; END_IF;
IF b_PressAtTopDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000004; END_IF;
IF b_PressAtBottomDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000008; END_IF;
IF b_TransferFeederInSynchrony THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000010; END_IF;
IF b_DieCushionPreAccelerationActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000020; END_IF;
IF b_TonnageEnvelopeExceeded THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000040; END_IF;
IF b_FastReliefLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000080; END_IF;
IF b_FastDecompressionReliefOpen THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000100; END_IF;
IF b_SafetyRamLockReleaseCommand THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000200; END_IF;
IF b_SafetyHydraulicDumpActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000400; END_IF;
IF b_DualChannelEStopHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000800; END_IF;
IF b_DualChannelCurtainHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00001000; END_IF;
IF b_DualChannelGateHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00002000; END_IF;
IF b_SafetyMutingActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00004000; END_IF;
IF b_RamDropDetectionFault THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00008000; END_IF;
IF b_TransferInterferenceViolationRisk THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00010000; END_IF;
IF b_TransferEmergencyAbortLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00020000; END_IF;
IF b_EmergencyAbortActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00040000; END_IF;
IF b_ColdStartInitialized THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00080000; END_IF;
(* PackML State Packed into Bits 20..27 *)
dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#FF), 20);

dw_PressTelemetryStatusWord2 := 16#00000000;
IF b_TransferPartPresent_Station1 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000001; END_IF;
IF b_TransferPartPresent_Station2 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000002; END_IF;
IF b_TransferPartPresent_Station3 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000004; END_IF;
IF b_TransferPartPresent_Station4 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000008; END_IF;
IF b_TransferPartPresent_Station5 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000010; END_IF;
IF b_TransferInterferenceZoneClear THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000020; END_IF;
IF b_FilterDifferentialPressureHigh THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000040; END_IF;
IF b_CoolingWaterFlowOk THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000080; END_IF;

dw_SafetyInterlockDiagnosticWord := 16#00000000;
IF (NOT b_DualChannelEStopHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000001; END_IF;
IF (NOT b_DualChannelCurtainHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000002; END_IF;
IF (NOT b_DualChannelGateHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000004; END_IF;
IF b_RamDropDetectionFault THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000008; END_IF;
IF b_RamMechanicalLatchLocked THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000010; END_IF;

dw_SensorTMR_DiscrepancyWord := 16#00000000;
IF b_TMR_Triad1_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 0); END_IF;
IF b_TMR_Triad1_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 1); END_IF;
IF b_TMR_Triad1_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 2); END_IF;
IF (di_TMR_Triad1_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 3); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 4); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 5); END_IF;
IF b_TMR_Triad2_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 6); END_IF;
IF (di_TMR_Triad2_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 7); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 8); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 9); END_IF;
IF b_TMR_Triad3_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 10); END_IF;
IF (di_TMR_Triad3_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 11); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 12); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 13); END_IF;
IF b_TMR_Triad4_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 14); END_IF;
IF (di_TMR_Triad4_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, 15); END_IF;

END_FUNCTION_BLOCK
