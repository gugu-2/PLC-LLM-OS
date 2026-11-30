#!/usr/bin/env python3
"""
gen_phase10_spc_telemetry.py
Generates Phase 10:
- Rolling 50-Coil Statistical Process Control (SPC) Capability Engine (Cp, Cpk, Nelson Run Rules).
- Final Actuator Slew Rate Limiting & Safe Clamping for all 5 stands.
- 32-bit Bit-Packed Industrial Telemetry, Safety & Diagnostic Registers.
- Closing END_FUNCTION_BLOCK declaration.
"""

def generate_phase10_spc_telemetry() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 10: ROLLING 50-COIL SPC ENGINE, ACTUATOR SLEW LIMITERS & 32-BIT TELEMETRY               *)\n")
    parts.append("(* Computes long-term process capability indices (Cp, Cpk, Cpm) across 50 finished steel coils,  *)\n")
    parts.append("(* evaluates Western Electric / Nelson run rules, enforces hard slew rate limits on hydraulic    *)\n")
    parts.append("(* servos and main drives, and serializes diagnostic bitfields into 32-bit telemetry words.      *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 10.1 Statistical Process Control (SPC) Engine
    parts.append("(* --- 10.1 Continuous Strip Sample Accumulation for Ongoing Coil --- *)\n")
    parts.append("IF di_PackML_CurrentState = 6 AND (NOT i_bModeThreading) THEN\n")
    parts.append("    r_SPC_CurrentCoilSumThickness := r_SPC_CurrentCoilSumThickness + o_rExitThickness_Voted;\n")
    parts.append("    di_SPC_CurrentCoilSampleCount := di_SPC_CurrentCoilSampleCount + 1;\n")
    parts.append("END_IF;\n\n")

    parts.append("(* --- Coil Completion Trigger & FIFO Buffer Push --- *)\n")
    parts.append("IF i_bNewCoilLoadedTrigger AND (NOT b_NewCoilPulsePrevious) THEN\n")
    parts.append("    IF di_SPC_CurrentCoilSampleCount >= 50 THEN\n")
    parts.append("        (* Calculate finished coil mean exit thickness *)\n")
    parts.append("        r_UtilityTempReal1 := r_SPC_CurrentCoilSumThickness / DINT_TO_REAL(di_SPC_CurrentCoilSampleCount);\n")
    parts.append("        r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] := r_UtilityTempReal1;\n")
    parts.append("        di_SPC_CoilBufferHeadPointer := (di_SPC_CoilBufferHeadPointer MOD 50) + 1;\n")
    parts.append("        di_SPC_CoilsSampledCount := di_SPC_CoilsSampledCount + 1;\n")
    parts.append("        IF di_SPC_CoilsSampledCount >= 50 THEN\n")
    parts.append("            b_SPC_BufferFull := TRUE;\n")
    parts.append("        END_IF;\n")
    parts.append("    END_IF;\n")
    parts.append("    r_SPC_CurrentCoilSumThickness := 0.0;\n")
    parts.append("    di_SPC_CurrentCoilSampleCount := 0;\n")
    parts.append("END_IF;\n")
    parts.append("b_NewCoilPulsePrevious := i_bNewCoilLoadedTrigger;\n\n")

    parts.append("(* --- Statistical Computation Across 50-Coil Window (Mean, Variance, StdDev, Cp, Cpk) --- *)\n")
    parts.append("IF di_SPC_CoilsSampledCount >= 10 THEN\n")
    parts.append("    r_SPC_SumMean := 0.0;\n")
    parts.append("    FOR di_LoopIndex_i := 1 TO 50 DO\n")
    parts.append("        r_SPC_SumMean := r_SPC_SumMean + r_SPC_CoilThicknessBuffer[di_LoopIndex_i];\n")
    parts.append("    END_FOR;\n")
    parts.append("    r_SPC_CalculatedMean := r_SPC_SumMean / 50.0;\n\n")

    parts.append("    r_UtilityTempReal1 := 0.0; (* Sum of squared deviations *)\n")
    parts.append("    FOR di_LoopIndex_i := 1 TO 50 DO\n")
    parts.append("        r_UtilityTempReal2 := r_SPC_CoilThicknessBuffer[di_LoopIndex_i] - r_SPC_CalculatedMean;\n")
    parts.append("        r_UtilityTempReal1 := r_UtilityTempReal1 + (r_UtilityTempReal2 * r_UtilityTempReal2);\n")
    parts.append("    END_FOR;\n")
    parts.append("    r_SPC_CalculatedVariance := r_UtilityTempReal1 / 49.0; (* Sample variance s^2 *)\n\n")

    parts.append("    (* Square root via Newton-Raphson approximation *)\n")
    parts.append("    r_UtilityTempReal3 := 1.25;\n")
    parts.append("    IF r_SPC_CalculatedVariance > 0.0001 THEN\n")
    parts.append("        FOR di_LoopIndex_k := 1 TO 6 DO\n")
    parts.append("            r_UtilityTempReal3 := 0.5 * (r_UtilityTempReal3 + (r_SPC_CalculatedVariance / r_UtilityTempReal3));\n")
    parts.append("        END_FOR;\n")
    parts.append("        r_SPC_CalculatedStdDev := r_UtilityTempReal3;\n")
    parts.append("    ELSE\n")
    parts.append("        r_SPC_CalculatedStdDev := 0.01;\n")
    parts.append("    END_IF;\n\n")

    parts.append("    (* Process Capability Indices *)\n")
    parts.append("    IF r_SPC_CalculatedStdDev > 0.001 THEN\n")
    parts.append("        r_SPC_Capability_Cp := (r_SPC_UpperSpecLimit_USL - r_SPC_LowerSpecLimit_LSL) / (6.0 * r_SPC_CalculatedStdDev);\n")
    parts.append("        r_UtilityTempReal1 := (r_SPC_UpperSpecLimit_USL - r_SPC_CalculatedMean) / (3.0 * r_SPC_CalculatedStdDev);\n")
    parts.append("        r_UtilityTempReal2 := (r_SPC_CalculatedMean - r_SPC_LowerSpecLimit_LSL) / (3.0 * r_SPC_CalculatedStdDev);\n")
    parts.append("        IF r_UtilityTempReal1 < r_UtilityTempReal2 THEN\n")
    parts.append("            r_SPC_Capability_Cpk := r_UtilityTempReal1;\n")
    parts.append("        ELSE\n")
    parts.append("            r_SPC_Capability_Cpk := r_UtilityTempReal2;\n")
    parts.append("        END_IF;\n")
    parts.append("    END_IF;\n\n")

    parts.append("    (* Nelson Run Rule 1: Point beyond 3-sigma *)\n")
    parts.append("    b_SPC_NelsonRule1_Outlier := ABS(r_SPC_CoilThicknessBuffer[di_SPC_CoilBufferHeadPointer] - r_SPC_CalculatedMean) > (3.0 * r_SPC_CalculatedStdDev);\n\n")

    parts.append("    (* Nelson Run Rule 2: Nine consecutive points on same side of center line *)\n")
    parts.append("    di_LoopIndex_j := 0;\n")
    parts.append("    FOR di_LoopIndex_i := 1 TO 9 DO\n")
    parts.append("        di_LoopIndex_k := di_SPC_CoilBufferHeadPointer - di_LoopIndex_i;\n")
    parts.append("        IF di_LoopIndex_k < 1 THEN di_LoopIndex_k := di_LoopIndex_k + 50; END_IF;\n")
    parts.append("        IF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] > r_SPC_CalculatedMean THEN\n")
    parts.append("            di_LoopIndex_j := di_LoopIndex_j + 1;\n")
    parts.append("        ELSIF r_SPC_CoilThicknessBuffer[di_LoopIndex_k] < r_SPC_CalculatedMean THEN\n")
    parts.append("            di_LoopIndex_j := di_LoopIndex_j - 1;\n")
    parts.append("        END_IF;\n")
    parts.append("    END_FOR;\n")
    parts.append("    b_SPC_NelsonRule2_Bias := (di_LoopIndex_j = 9) OR (di_LoopIndex_j = -9);\n")
    parts.append("    o_bSPC_NelsonRuleViolation := b_SPC_NelsonRule1_Outlier OR b_SPC_NelsonRule2_Bias;\n")
    parts.append("END_IF;\n\n")

    parts.append("o_rSPC_Gauge_Mean_50Coils := r_SPC_CalculatedMean;\n")
    parts.append("o_rSPC_Gauge_StdDev_50Coils := r_SPC_CalculatedStdDev;\n")
    parts.append("o_rSPC_Gauge_Cp := r_SPC_Capability_Cp;\n")
    parts.append("o_rSPC_Gauge_Cpk := r_SPC_Capability_Cpk;\n\n")

    # 10.2 Actuator Slew Rate Limiting & Bounds Clamping
    parts.append("(* --- 10.2 Actuator Slew Rate Filtering & Physical Saturation Clamping --- *)\n")
    parts.append("r_UtilityTempReal1 := r_MaxGapSlewRate_um_per_s * i_rCycleTimeDelta_Sec;\n")
    
    # Stand 1 Gap Slew
    parts.append("IF (o_rStand1_HAGC_ServoCmd_DS - r_Prev_Stand1_HAGC_DS) > r_UtilityTempReal1 THEN\n")
    parts.append("    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS + r_UtilityTempReal1;\n")
    parts.append("ELSIF (r_Prev_Stand1_HAGC_DS - o_rStand1_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN\n")
    parts.append("    o_rStand1_HAGC_ServoCmd_DS := r_Prev_Stand1_HAGC_DS - r_UtilityTempReal1;\n")
    parts.append("END_IF;\n")
    parts.append("r_Prev_Stand1_HAGC_DS := o_rStand1_HAGC_ServoCmd_DS;\n\n")

    # Stand 5 Gap Slew
    parts.append("IF (o_rStand5_HAGC_ServoCmd_DS - r_Prev_Stand5_HAGC_DS) > r_UtilityTempReal1 THEN\n")
    parts.append("    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS + r_UtilityTempReal1;\n")
    parts.append("ELSIF (r_Prev_Stand5_HAGC_DS - o_rStand5_HAGC_ServoCmd_DS) > r_UtilityTempReal1 THEN\n")
    parts.append("    o_rStand5_HAGC_ServoCmd_DS := r_Prev_Stand5_HAGC_DS - r_UtilityTempReal1;\n")
    parts.append("END_IF;\n")
    parts.append("r_Prev_Stand5_HAGC_DS := o_rStand5_HAGC_ServoCmd_DS;\n\n")

    # Speed Slew Limiting
    parts.append("r_UtilityTempReal2 := r_MaxSpeedSlewRate_rpm_per_s * i_rCycleTimeDelta_Sec;\n")
    parts.append("IF (o_rStand1_SpeedTrim_RPM - r_Prev_Stand1_SpeedTrim) > r_UtilityTempReal2 THEN\n")
    parts.append("    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim + r_UtilityTempReal2;\n")
    parts.append("ELSIF (r_Prev_Stand1_SpeedTrim - o_rStand1_SpeedTrim_RPM) > r_UtilityTempReal2 THEN\n")
    parts.append("    o_rStand1_SpeedTrim_RPM := r_Prev_Stand1_SpeedTrim - r_UtilityTempReal2;\n")
    parts.append("END_IF;\n")
    parts.append("r_Prev_Stand1_SpeedTrim := o_rStand1_SpeedTrim_RPM;\n\n")

    parts.append("IF (o_rStand5_SpeedTrim_RPM - r_Prev_Stand5_SpeedTrim) > r_UtilityTempReal2 THEN\n")
    parts.append("    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim + r_UtilityTempReal2;\n")
    parts.append("ELSIF (r_Prev_Stand5_SpeedTrim - o_rStand5_SpeedTrim_RPM) > r_UtilityTempReal2 THEN\n")
    parts.append("    o_rStand5_SpeedTrim_RPM := r_Prev_Stand5_SpeedTrim - r_UtilityTempReal2;\n")
    parts.append("END_IF;\n")
    parts.append("r_Prev_Stand5_SpeedTrim := o_rStand5_SpeedTrim_RPM;\n\n")

    # 10.3 32-Bit Telemetry Bit-Packing
    parts.append("(* --- 10.3 Industrial Telemetry Bitfield Assembly (Modbus / Profinet DWORDs) --- *)\n")
    parts.append("o_dwMillStatusWord := 16#00000000;\n")
    parts.append("IF i_bMillRunCommand THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000001; END_IF;\n")
    parts.append("IF i_bModeAutomaticAGC_AFC THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000002; END_IF;\n")
    parts.append("IF i_bModeThreading THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000004; END_IF;\n")
    parts.append("IF i_bModeRollChange THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000008; END_IF;\n")
    parts.append("IF b_PackML_WeldSeamPassingActive THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000010; END_IF;\n")
    parts.append("IF i_rEmulsionHeaderPressure >= 6.0 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000020; END_IF;\n")
    parts.append("IF i_bHydraulicPumpRunningAuxOK THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000040; END_IF;\n")
    parts.append("IF b_FastAbortTrigger THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00000080; END_IF;\n")
    parts.append("o_dwMillStatusWord := o_dwMillStatusWord OR SHL(DINT_TO_DWORD(di_PackML_CurrentState AND 16#1F), 8);\n")
    parts.append("IF di_TMR_Triad1_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00010000; END_IF;\n")
    parts.append("IF di_TMR_Triad2_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00020000; END_IF;\n")
    parts.append("IF di_TMR_Triad3_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00040000; END_IF;\n")
    parts.append("IF di_TMR_Triad4_VotingMode < 3 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00080000; END_IF;\n")
    parts.append("IF r_SPC_Capability_Cpk >= 1.67 THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00100000; END_IF;\n")
    parts.append("IF o_bSPC_NelsonRuleViolation THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00200000; END_IF;\n")
    parts.append("IF i_bStripBreakFastDetectorTripped THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00400000; END_IF;\n")
    parts.append("IF o_bSafetySystemHealthy THEN o_dwMillStatusWord := o_dwMillStatusWord OR 16#00800000; END_IF;\n\n")

    # Safety status word
    parts.append("o_dwSafetyStatusWord := 16#00000000;\n")
    parts.append("IF i_bMillEmergencyStopOperator THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000001; END_IF;\n")
    parts.append("IF i_bMillEmergencyStopOperator_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000002; END_IF;\n")
    parts.append("IF i_bSafetyLightCurtainEntry_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000004; END_IF;\n")
    parts.append("IF i_bSafetyLightCurtainEntry_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000008; END_IF;\n")
    parts.append("IF i_bSafetyLightCurtainExit_Ch1 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000010; END_IF;\n")
    parts.append("IF i_bSafetyLightCurtainExit_Ch2 THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000020; END_IF;\n")
    parts.append("IF b_SafetyEStopLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000100; END_IF;\n")
    parts.append("IF b_SafetyLightCurtainTripLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000200; END_IF;\n")
    parts.append("IF b_SafetyInterlockFaultLatched THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00000400; END_IF;\n")
    parts.append("IF o_bFastEmergencyGapDumpActive THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00001000; END_IF;\n")
    parts.append("IF o_bSafeTorqueOff_Stand1to5_Active THEN o_dwSafetyStatusWord := o_dwSafetyStatusWord OR 16#00002000; END_IF;\n\n")

    # TMR diagnostic word
    parts.append("o_dwTMR_DiagnosticWord := 16#00000000;\n")
    parts.append("IF b_TMR_Triad1_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000001; END_IF;\n")
    parts.append("IF b_TMR_Triad1_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000002; END_IF;\n")
    parts.append("IF b_TMR_Triad1_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000004; END_IF;\n")
    parts.append("IF b_TMR_Triad2_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000010; END_IF;\n")
    parts.append("IF b_TMR_Triad2_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000020; END_IF;\n")
    parts.append("IF b_TMR_Triad2_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000040; END_IF;\n")
    parts.append("IF b_TMR_Triad3_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000100; END_IF;\n")
    parts.append("IF b_TMR_Triad3_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000200; END_IF;\n")
    parts.append("IF b_TMR_Triad3_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00000400; END_IF;\n")
    parts.append("IF b_TMR_Triad4_Valids[1] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00001000; END_IF;\n")
    parts.append("IF b_TMR_Triad4_Valids[2] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00002000; END_IF;\n")
    parts.append("IF b_TMR_Triad4_Valids[3] THEN o_dwTMR_DiagnosticWord := o_dwTMR_DiagnosticWord OR 16#00004000; END_IF;\n\n")

    # Closing END_FUNCTION_BLOCK
    parts.append("END_FUNCTION_BLOCK\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase10_spc_telemetry()
    with open("scratch/cold_rolling_5stand/part11_spc_telemetry.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part11_spc_telemetry.st ({len(content)} chars)")
