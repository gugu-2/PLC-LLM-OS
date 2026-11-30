#!/usr/bin/env python3
"""
gen_phase9_spc_telemetry.py
Generates Phase 8: Rolling 50-Stroke Statistical Process Control (SPC Cp/Cpk),
32-Bit Bit-Packed Industrial Telemetry Registers, and the closing END_FUNCTION_BLOCK.
"""

def generate_spc_telemetry() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 8: ROLLING 50-STROKE STATISTICAL PROCESS CONTROL (SPC Cp/Cpk) & 32-BIT TELEMETRY        *)\n")
    lines.append("(* Explicit Circular Buffer Indexing, Sample Variance, Newton-Raphson Sqrt, and Modbus/OPC-UA   *)\n")
    lines.append("(* Bit-Packed Diagnostics Registers.                                                             *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    # 8.1 Rolling Buffer Logging
    lines.append("(* --- 8.1 Rolling Circular Buffer Logging on Stroke Completion --- *)\n")
    lines.append("IF (r_PressCrankVirtualAngle >= 358.0) AND (r_CycleTimerCurrentStroke > 0.80) THEN\n")
    lines.append("    di_SPC_BufferHeadIndex := di_SPC_BufferHeadIndex + 1;\n")
    lines.append("    IF di_SPC_BufferHeadIndex > 50 THEN di_SPC_BufferHeadIndex := 1; END_IF;\n")
    lines.append("    di_SPC_TotalStrokesLogged := di_SPC_TotalStrokesLogged + 1;\n\n")
    lines.append("    r_SPC_Buffer_PeakTonnage[di_SPC_BufferHeadIndex] := r_EstimatedPressTotalTonnage;\n")
    lines.append("    r_SPC_Buffer_CushionForce[di_SPC_BufferHeadIndex] := r_EstimatedCushionTotalForce;\n")
    lines.append("    r_SPC_Buffer_SlideTilt[di_SPC_BufferHeadIndex] := r_SlideTiltAngle_Magnitude;\n")
    lines.append("    r_SPC_Buffer_TransferClearance[di_SPC_BufferHeadIndex] := r_EstimatedTransferClearanceMargin;\n")
    lines.append("END_IF;\n\n")

    # 8.2 Peak Tonnage SPC Capability (Mean, Variance, StdDev, Cpk)
    lines.append("(* --- 8.2 Peak Stamping Tonnage Statistical Capability Calculation --- *)\n")
    lines.append("r_SPC_Accumulator_Sum := 0.0;\n")
    lines.append("FOR di_LoopIndex_i := 1 TO 50 DO\n")
    lines.append("    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_PeakTonnage[di_LoopIndex_i];\n")
    lines.append("END_FOR;\n")
    lines.append("r_SPC_PeakTonnage_Mean := r_SPC_Accumulator_Sum * 0.020; (* Mean = Sum / 50 *)\n\n")

    lines.append("r_SPC_Accumulator_SumSquares := 0.0;\n")
    lines.append("FOR di_LoopIndex_i := 1 TO 50 DO\n")
    lines.append("    r_TempScalar_A := r_SPC_Buffer_PeakTonnage[di_LoopIndex_i] - r_SPC_PeakTonnage_Mean;\n")
    lines.append("    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);\n")
    lines.append("END_FOR;\n")
    lines.append("r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0; (* Bessel unbiased sample variance *)\n\n")

    lines.append("(* Newton-Raphson 5-Step Sqrt for Peak Tonnage Standard Deviation *)\n")
    lines.append("IF r_SPC_VarianceCalculated > 0.001 THEN\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_PeakTonnage_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;\n")
    lines.append("ELSE\n")
    lines.append("    r_SPC_PeakTonnage_StdDev := 0.001;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Peak Tonnage Cpk Computation *)\n")
    lines.append("r_TempScalar_B := (r_SPC_PeakTonnage_USL - r_SPC_PeakTonnage_Mean) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpu *)\n")
    lines.append("r_TempScalar_C := (r_SPC_PeakTonnage_Mean - r_SPC_PeakTonnage_LSL) / (3.0 * r_SPC_PeakTonnage_StdDev); (* Cpl *)\n")
    lines.append("IF r_TempScalar_B < r_TempScalar_C THEN\n")
    lines.append("    r_SPC_PeakTonnage_Cpk := r_TempScalar_B;\n")
    lines.append("ELSE\n")
    lines.append("    r_SPC_PeakTonnage_Cpk := r_TempScalar_C;\n")
    lines.append("END_IF;\n\n")

    # 8.3 Cushion Force SPC Capability
    lines.append("(* --- 8.3 Active Cushion Blankholder Force Statistical Capability Calculation --- *)\n")
    lines.append("r_SPC_Accumulator_Sum := 0.0;\n")
    lines.append("FOR di_LoopIndex_i := 1 TO 50 DO\n")
    lines.append("    r_SPC_Accumulator_Sum := r_SPC_Accumulator_Sum + r_SPC_Buffer_CushionForce[di_LoopIndex_i];\n")
    lines.append("END_FOR;\n")
    lines.append("r_SPC_CushionForce_Mean := r_SPC_Accumulator_Sum * 0.020;\n\n")

    lines.append("r_SPC_Accumulator_SumSquares := 0.0;\n")
    lines.append("FOR di_LoopIndex_i := 1 TO 50 DO\n")
    lines.append("    r_TempScalar_A := r_SPC_Buffer_CushionForce[di_LoopIndex_i] - r_SPC_CushionForce_Mean;\n")
    lines.append("    r_SPC_Accumulator_SumSquares := r_SPC_Accumulator_SumSquares + (r_TempScalar_A * r_TempScalar_A);\n")
    lines.append("END_FOR;\n")
    lines.append("r_SPC_VarianceCalculated := r_SPC_Accumulator_SumSquares / 49.0;\n\n")

    lines.append("(* Newton-Raphson 5-Step Sqrt for Cushion Force Standard Deviation *)\n")
    lines.append("IF r_SPC_VarianceCalculated > 0.001 THEN\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := r_SPC_VarianceCalculated * 0.50;\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_NewtonRaphson_SqrtEstimate := 0.50 * (r_SPC_NewtonRaphson_SqrtEstimate + (r_SPC_VarianceCalculated / r_SPC_NewtonRaphson_SqrtEstimate));\n")
    lines.append("    r_SPC_CushionForce_StdDev := r_SPC_NewtonRaphson_SqrtEstimate;\n")
    lines.append("ELSE\n")
    lines.append("    r_SPC_CushionForce_StdDev := 0.001;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Cushion Force Cpk Computation *)\n")
    lines.append("r_TempScalar_B := (r_SPC_CushionForce_USL - r_SPC_CushionForce_Mean) / (3.0 * r_SPC_CushionForce_StdDev);\n")
    lines.append("r_TempScalar_C := (r_SPC_CushionForce_Mean - r_SPC_CushionForce_LSL) / (3.0 * r_SPC_CushionForce_StdDev);\n")
    lines.append("IF r_TempScalar_B < r_TempScalar_C THEN\n")
    lines.append("    r_SPC_CushionForce_Cpk := r_TempScalar_B;\n")
    lines.append("ELSE\n")
    lines.append("    r_SPC_CushionForce_Cpk := r_TempScalar_C;\n")
    lines.append("END_IF;\n\n")

    # 8.4 Slide Tilt Maximum Observed Value
    lines.append("(* --- 8.4 Worst-Case Slide Tilt Peak Observed over Rolling 50 Strokes --- *)\n")
    lines.append("r_SPC_SlideTilt_MaxObserved := 0.0;\n")
    lines.append("FOR di_LoopIndex_i := 1 TO 50 DO\n")
    lines.append("    IF r_SPC_Buffer_SlideTilt[di_LoopIndex_i] > r_SPC_SlideTilt_MaxObserved THEN\n")
    lines.append("        r_SPC_SlideTilt_MaxObserved := r_SPC_Buffer_SlideTilt[di_LoopIndex_i];\n")
    lines.append("    END_IF;\n")
    lines.append("END_FOR;\n\n")

    # 8.5 32-Bit Bit-Packed Status & Telemetry Registers
    lines.append("(* --- 8.5 32-Bit Bit-Packed Industrial Telemetry & Status Words --- *)\n")
    lines.append("dw_PressTelemetryStatusWord1 := 16#00000000;\n")
    lines.append("IF b_SystemEnable THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000001; END_IF;\n")
    lines.append("IF b_PressInProductionCycle THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000002; END_IF;\n")
    lines.append("IF b_PressAtTopDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000004; END_IF;\n")
    lines.append("IF b_PressAtBottomDeadCenter THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000008; END_IF;\n")
    lines.append("IF b_TransferFeederInSynchrony THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000010; END_IF;\n")
    lines.append("IF b_DieCushionPreAccelerationActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000020; END_IF;\n")
    lines.append("IF b_TonnageEnvelopeExceeded THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000040; END_IF;\n")
    lines.append("IF b_FastReliefLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000080; END_IF;\n")
    lines.append("IF b_FastDecompressionReliefOpen THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000100; END_IF;\n")
    lines.append("IF b_SafetyRamLockReleaseCommand THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000200; END_IF;\n")
    lines.append("IF b_SafetyHydraulicDumpActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000400; END_IF;\n")
    lines.append("IF b_DualChannelEStopHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00000800; END_IF;\n")
    lines.append("IF b_DualChannelCurtainHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00001000; END_IF;\n")
    lines.append("IF b_DualChannelGateHealthy THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00002000; END_IF;\n")
    lines.append("IF b_SafetyMutingActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00004000; END_IF;\n")
    lines.append("IF b_RamDropDetectionFault THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00008000; END_IF;\n")
    lines.append("IF b_TransferInterferenceViolationRisk THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00010000; END_IF;\n")
    lines.append("IF b_TransferEmergencyAbortLatched THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00020000; END_IF;\n")
    lines.append("IF b_EmergencyAbortActive THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00040000; END_IF;\n")
    lines.append("IF b_ColdStartInitialized THEN dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR 16#00080000; END_IF;\n")
    lines.append("(* PackML State Packed into Bits 20..27 *)\n")
    lines.append("dw_PressTelemetryStatusWord1 := dw_PressTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#FF), 20);\n\n")

    # Telemetry Status Word 2 (Station parts present)
    lines.append("dw_PressTelemetryStatusWord2 := 16#00000000;\n")
    lines.append("IF b_TransferPartPresent_Station1 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000001; END_IF;\n")
    lines.append("IF b_TransferPartPresent_Station2 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000002; END_IF;\n")
    lines.append("IF b_TransferPartPresent_Station3 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000004; END_IF;\n")
    lines.append("IF b_TransferPartPresent_Station4 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000008; END_IF;\n")
    lines.append("IF b_TransferPartPresent_Station5 THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000010; END_IF;\n")
    lines.append("IF b_TransferInterferenceZoneClear THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000020; END_IF;\n")
    lines.append("IF b_FilterDifferentialPressureHigh THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000040; END_IF;\n")
    lines.append("IF b_CoolingWaterFlowOk THEN dw_PressTelemetryStatusWord2 := dw_PressTelemetryStatusWord2 OR 16#00000080; END_IF;\n\n")

    # Safety diagnostic word
    lines.append("dw_SafetyInterlockDiagnosticWord := 16#00000000;\n")
    lines.append("IF (NOT b_DualChannelEStopHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000001; END_IF;\n")
    lines.append("IF (NOT b_DualChannelCurtainHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000002; END_IF;\n")
    lines.append("IF (NOT b_DualChannelGateHealthy) THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000004; END_IF;\n")
    lines.append("IF b_RamDropDetectionFault THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000008; END_IF;\n")
    lines.append("IF b_RamMechanicalLatchLocked THEN dw_SafetyInterlockDiagnosticWord := dw_SafetyInterlockDiagnosticWord OR 16#00000010; END_IF;\n\n")

    # Sensor TMR discrepancy word
    lines.append("dw_SensorTMR_DiscrepancyWord := 16#00000000;\n")
    for tr_id in range(1, 5):
        base_bit = (tr_id - 1) * 4
        lines.append(f"IF b_TMR_Triad{tr_id}_DiscrepancyActive_AB THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, {base_bit}); END_IF;\n")
        lines.append(f"IF b_TMR_Triad{tr_id}_DiscrepancyActive_BC THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, {base_bit+1}); END_IF;\n")
        lines.append(f"IF b_TMR_Triad{tr_id}_DiscrepancyActive_CA THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, {base_bit+2}); END_IF;\n")
        lines.append(f"IF (di_TMR_Triad{tr_id}_DegradedMode > 0) THEN dw_SensorTMR_DiscrepancyWord := dw_SensorTMR_DiscrepancyWord OR SHL(DWORD#1, {base_bit+3}); END_IF;\n")
    lines.append("\n")

    # MANDATORY LAST LINE
    lines.append("END_FUNCTION_BLOCK\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_spc_telemetry()
    with open("scratch/transfer_press_diecushion/part9_spc_telemetry.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part9_spc_telemetry.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
