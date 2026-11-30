#!/usr/bin/env python3
"""
gen_part10_telemetry_spc.py
Generates part10_telemetry_spc.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Target size: ~8,000 - 10,000 characters
Contains:
- Phase 9: Rolling 50-Coil Statistical Process Control (SPC) Cp & Cpk
- Moving Mean Thickness, Sample Standard Deviation, Process Capability Indices
- 32-Bit Bit-Packed Industrial Telemetry Status Registers (Words 1 to 4)
- Closing line: END_FUNCTION_BLOCK
"""

def generate_part10():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 9: 50-COIL STATISTICAL PROCESS CONTROL (SPC) & 32-BIT BIT-PACKED TELEMETRY REGISTERS          *)")
    lines.append("(* Moving Mean, Variance, Cp/Cpk Capability Indices & Industrial SCADA Status Registers                 *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # SPC Ring Buffer & Statistics
    lines.append("(* 1. Rolling 50-Coil Finished Gauge Statistical Process Control *)")
    lines.append("IF bCoilCompletionDetected THEN")
    lines.append("    arrSPC_CoilHistoryBuffer[nSPC_BufferWriteIndex] := fExitStripThicknessVoted;")
    lines.append("    nSPC_BufferWriteIndex := (nSPC_BufferWriteIndex MOD 50) + 1;")
    lines.append("    IF nSPC_CoilsLoggedCount < 50 THEN")
    lines.append("        nSPC_CoilsLoggedCount := nSPC_CoilsLoggedCount + 1;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Compute 50-Coil Moving Average Thickness *)")
    lines.append("    fSPC_SumThickness := 0.0;")
    lines.append("    FOR iLoopVar1 := 1 TO 50 DO")
    lines.append("        fSPC_SumThickness := fSPC_SumThickness + arrSPC_CoilHistoryBuffer[iLoopVar1];")
    lines.append("    END_FOR;")
    lines.append("    fSPC_RunningMeanThickness_mm := fSPC_SumThickness / 50.0;")
    lines.append("")
    lines.append("    (* Compute Sample Standard Deviation in um *)")
    lines.append("    fSPC_SumSquaredThickness := 0.0;")
    lines.append("    FOR iLoopVar1 := 1 TO 50 DO")
    lines.append("        fTempRealCalc1 := arrSPC_CoilHistoryBuffer[iLoopVar1] - fSPC_RunningMeanThickness_mm;")
    lines.append("        fSPC_SumSquaredThickness := fSPC_SumSquaredThickness + (fTempRealCalc1 * fTempRealCalc1);")
    lines.append("    END_FOR;")
    lines.append("    fSPC_RunningStdDev_um := SQRT(MAX(1.0E-6, fSPC_SumSquaredThickness / 49.0)) * 1000.0;")
    lines.append("")
    lines.append("    (* Process Potential Capability Cp *)")
    lines.append("    fTempRealCalc2 := MAX(0.0005, fSPC_RunningStdDev_um * 0.001);")
    lines.append("    fSPC_ProcessCapability_Cp := (fSPC_UpperSpecLimit_USL - fSPC_LowerSpecLimit_LSL) / (6.0 * fTempRealCalc2);")
    lines.append("")
    lines.append("    (* Realized Performance Capability Cpk *)")
    lines.append("    fTempRealCalc3 := (fSPC_UpperSpecLimit_USL - fSPC_RunningMeanThickness_mm) / (3.0 * fTempRealCalc2);")
    lines.append("    fTempRealCalc4 := (fSPC_RunningMeanThickness_mm - fSPC_LowerSpecLimit_LSL) / (3.0 * fTempRealCalc2);")
    lines.append("    fSPC_ProcessCapability_Cpk := MIN(fTempRealCalc3, fTempRealCalc4);")
    lines.append("END_IF;")
    lines.append("")

    # Bit-packed Telemetry Words
    lines.append("(* 2. Assemble 32-Bit Telemetry Status Words *)")
    lines.append("(* Word 1: PackML State & Safety Interlocks *)")
    lines.append("dwMillTelemetryStatus_Word1 := 16#00000000;")
    lines.append("dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR (DINT_TO_DWORD(nPackML_CurrentState) AND 16#0000001F);")
    lines.append("IF bSIF_SafetySystemHealthy      THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000020; END_IF;")
    lines.append("IF bSIF_EmergencyGapTripActive   THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000040; END_IF;")
    lines.append("IF bPackML_InExecute             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000080; END_IF;")
    lines.append("IF bPackML_InHolding             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000100; END_IF;")
    lines.append("IF bPackML_InSuspended           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000200; END_IF;")
    lines.append("IF bPackML_InAborted             THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000400; END_IF;")
    lines.append("IF bStripThreadingActive         THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00000800; END_IF;")
    lines.append("IF bStripTailoutActive           THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00001000; END_IF;")
    lines.append("IF bAnyCriticalAlarmActive       THEN dwMillTelemetryStatus_Word1 := dwMillTelemetryStatus_Word1 OR 16#00002000; END_IF;")
    lines.append("")

    lines.append("(* Word 2: Stands F1 to F7 Bite Occupancy *)")
    lines.append("dwMillTelemetryStatus_Word2 := 16#00000000;")
    for i in range(1, 8):
        lines.append(f"IF arrStandBiteOccupied[{i}] THEN dwMillTelemetryStatus_Word2 := dwMillTelemetryStatus_Word2 OR 16#{1 << (i-1):08X}; END_IF;")
    lines.append("")

    lines.append("(* Word 3: TMR Redundancy Degrade Modes *)")
    lines.append("dwMillTelemetryStatus_Word3 := 16#00000000;")
    lines.append("dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR (INT_TO_DWORD(nTMR1_Thickness_OperatingDegradeMode) AND 16#00000007);")
    lines.append("dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR2_F4Force_OperatingDegradeMode) AND 16#00000007), 4);")
    lines.append("dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR3_L3Tension_OperatingDegradeMode) AND 16#00000007), 8);")
    lines.append("dwMillTelemetryStatus_Word3 := dwMillTelemetryStatus_Word3 OR SHL((INT_TO_DWORD(nTMR4_ExitPyrometer_OperatingDegradeMode) AND 16#00000007), 12);")
    lines.append("")

    lines.append("(* Word 4: Quality & Cpk Capability Gate *)")
    lines.append("dwMillTelemetryStatus_Word4 := 16#00000000;")
    lines.append("IF fSPC_ProcessCapability_Cpk >= 1.33 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000001; END_IF;")
    lines.append("IF fSPC_ProcessCapability_Cp  >= 1.67 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000002; END_IF;")
    lines.append("IF ABS(fExitStripThicknessError_um) <= 25.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000004; END_IF;")
    lines.append("IF ABS(fExitStripResidualFlatness_I) <= 10.0 THEN dwMillTelemetryStatus_Word4 := dwMillTelemetryStatus_Word4 OR 16#00000008; END_IF;")
    lines.append("")

    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part10_telemetry_spc.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part10()
