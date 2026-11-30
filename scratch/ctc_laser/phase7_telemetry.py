# -*- coding: utf-8 -*-
"""
phase7_telemetry.py
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Quality Statistics (Cpk),
Diagnostics & Status Registers, followed by the terminating END_FUNCTION_BLOCK.
"""

def generate_phase7():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Ingests continuous sensor measurements, FSM states, degradation flags and quality indices           *)")
    lines.append("(* into standard 32-bit registers for SCADA / MES line-level fieldbus transmission:                    *)")
    lines.append("(*   dwStatusWord1: Operational System Status, PackML State & Primary Actuator Interlocks               *)")
    lines.append("(*   dwStatusWord2: 2oo3 TMR Sensor Health, Transducer Validity & Degradation Operating Modes          *)")
    lines.append("(*   dwStatusWord3: Metrology, 3D Vision, IMC Layer & Inline Kelvin Micro-Ohmmeter Inspection Results   *)")
    lines.append("(*   dwStatusWord4: Safety Circuit Diagnostics, Optical Shutter & Hardware Beam Dump Status             *)")
    lines.append("(* Statistical Process Control (SPC): Seam-average keyhole depth, population standard deviation, Cpk    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # 1. Statistical Calculations
    lines.append("(* Sub-Step 7.1: Statistical Process Control (SPC) Capability Calculations *)")
    lines.append("IF udiSampleCounter > 0 THEN")
    lines.append("    rKeyholeDepth_Mean_um := rDepthSum_um / UDINT_TO_LREAL(udiSampleCounter);")
    lines.append("    rCalculatedVariance_um2 := MAX((rDepthSquaredSum_um2 / UDINT_TO_LREAL(udiSampleCounter)) - EXPT(rKeyholeDepth_Mean_um, 2.0), 0.0);")
    lines.append("    rKeyholeDepth_StdDev_um := SQRT(rCalculatedVariance_um2);")
    lines.append("    IF rKeyholeDepth_StdDev_um > 0.001 THEN")
    lines.append("        rCpkUpper := (rUpperSpecLimit_um - rKeyholeDepth_Mean_um) / (3.0 * rKeyholeDepth_StdDev_um);")
    lines.append("        rCpkLower := (rKeyholeDepth_Mean_um - rLowerSpecLimit_um) / (3.0 * rKeyholeDepth_StdDev_um);")
    lines.append("        rKeyholeCpk_Index := MIN(rCpkUpper, rCpkLower);")
    lines.append("    ELSE")
    lines.append("        rKeyholeCpk_Index := 2.50; (* Ideal deterministic nominal zero-variance *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rKeyholeDepth_Mean_um := rTargetPenetrationDepth_um;")
    lines.append("    rKeyholeDepth_StdDev_um := 0.0;")
    lines.append("    rKeyholeCpk_Index := 2.00;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Bit-Packing dwStatusWord1
    lines.append("(* Sub-Step 7.2: Bit-Packing Machine Operating Status Register dwStatusWord1 *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("(* PackML State in Bits 0..3 *)")
    lines.append("udiTempWord := DINT_TO_DWORD(iPackML_CurrentState) AND 16#0000000F;")
    lines.append("dwStatusWord1 := dwStatusWord1 OR udiTempWord;")
    lines.append("IF bLaserEmissionEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("IF bLaserSafetyShutterOpen THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("IF bLaserPilotBeamOn THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("IF bArgonShroudValveOn THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("IF bHydraulicFixtureClampCmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("IF bKelvinProbesEngageCmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("IF bWeldCycleDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("IF bWeldQualityAccept THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("IF bSafetyCircuitHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12 *)")
    lines.append("IF bEmergencyBeamDumpTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13 *)")
    lines.append("IF bEnableOCTClosedLoop THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF; (* Bit 14 *)")
    lines.append("IF bBypassSafetyForCommissioning THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF; (* Bit 15 *)")
    lines.append("")

    # 3. Bit-Packing dwStatusWord2
    lines.append("(* Sub-Step 7.3: Bit-Packing 2oo3 TMR Sensor Health Register dwStatusWord2 *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    lines.append("(* OCT Degradation Mode (Bits 0..1) *)")
    lines.append("udiTempWord := INT_TO_DWORD(iTMR_OCT_DegradationMode) AND 16#00000003;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR udiTempWord;")
    lines.append("(* Plume Degradation Mode (Bits 2..3) *)")
    lines.append("udiTempWord := INT_TO_DWORD(iTMR_Plume_DegradationMode) AND 16#00000003;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(udiTempWord, 2);")
    lines.append("(* Argon Degradation Mode (Bits 4..5) *)")
    lines.append("udiTempWord := INT_TO_DWORD(iTMR_Argon_DegradationMode) AND 16#00000003;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(udiTempWord, 4);")
    lines.append("(* Chiller Degradation Mode (Bits 6..7) *)")
    lines.append("udiTempWord := INT_TO_DWORD(iTMR_Chiller_DegradationMode) AND 16#00000003;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(udiTempWord, 6);")
    lines.append("(* Channel Health Flags *)")
    lines.append("IF bOCT_SignalValid_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("IF bOCT_SignalValid_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("IF bOCT_SignalValid_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("IF bPhotodiode_Valid_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("IF bPhotodiode_Valid_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF; (* Bit 12 *)")
    lines.append("IF bPhotodiode_Valid_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF; (* Bit 13 *)")
    lines.append("IF bArgonFlow_Valid_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF; (* Bit 14 *)")
    lines.append("IF bArgonFlow_Valid_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF; (* Bit 15 *)")
    lines.append("IF bArgonFlow_Valid_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF; (* Bit 16 *)")
    lines.append("IF bChiller_WaterTemp_Valid_ChA THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF; (* Bit 17 *)")
    lines.append("IF bChiller_WaterTemp_Valid_ChB THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF; (* Bit 18 *)")
    lines.append("IF bChiller_WaterTemp_Valid_ChC THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF; (* Bit 19 *)")
    lines.append("")

    # 4. Bit-Packing dwStatusWord3
    lines.append("(* Sub-Step 7.4: Bit-Packing Metrology, Quality & IMC Disposition Register dwStatusWord3 *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("IF rVision_TabGap_um <= rTabGapMaxThreshold_um THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0: Gap OK *)")
    lines.append("IF rVision_Coplanarity_um <= rTabCoplanarityMax_um THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1: Coplanarity OK *)")
    lines.append("IF rKelvin_MeasuredResistance_uOhm <= rKelvinResistanceMax_uOhm THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2: Resistance OK *)")
    lines.append("IF rAccumulatedImc_nm <= 3200.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3: IMC Under Limit *)")
    lines.append("IF rKeyholeCpk_Index >= 1.33 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4: Cpk >= 1.33 *)")
    lines.append("IF rKeyholeCpk_Index >= 1.67 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5: Cpk >= 1.67 Six Sigma *)")
    lines.append("IF (ABS(rCmdGalvoX_Position_mm - rGalvoEncoderActualX_mm) < 0.08) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF; (* Bit 6: Galvo Tracking OK *)")
    lines.append("")

    # 5. Bit-Packing dwStatusWord4
    lines.append("(* Sub-Step 7.5: Bit-Packing Safety Diagnostics Register dwStatusWord4 *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("IF bSafeDoorHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("IF bSafeShutterHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("IF bSafeEStopHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("IF bSafeOvertravelHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("IF bSafetyFaultLatched THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("IF bSafeResetRisingEdge THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("")

    # Terminating declaration
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase7()
    print("Phase 7 chars:", len(txt))
