#!/usr/bin/env python3
"""
canseamer_p8_telemetry.py
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, OEE Totalizers & Real-Time Cpk SPC Metrics.

Features:
1. 32-bit Status Words 1..4 bit-packing (IEC 61131-3 bit access syntax).
2. 32-bit Alarm Words 1..8 bit-packing.
3. 50-can rolling circular Statistical Process Control (SPC) engine:
   - Unrolled sum & arithmetic mean for Seam Thickness, Overlap, and EMAT resonance.
   - Unrolled sum-of-squares & sample standard deviation (Bessel's correction N-1=49).
   - Process capability indices: Cp, Cpu, Cpl, and Cpk.
   - Six-Sigma Cpk >= 1.67 certification output flag.
4. Real-time Overall Equipment Effectiveness (OEE) totalizer engine (Availability * Performance * Quality).
5. 12-Spindle individual defect tracking registers and tool wear compensation algorithms.
"""

def generate_phase7_telemetry():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, OEE TOTALIZERS & CPK SPC METRICS                                  *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # 7.1 Status Words Bit-Packing
    lines.append("(* --- 7.1 TELEMETRY STATUS WORDS 1..4 BIT-PACKING (OPC UA / INDUSTRIAL ETHERNET) --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("dwStatusWord1.%X0 := bSystemReady;")
    lines.append("dwStatusWord1.%X1 := bSystemRunning;")
    lines.append("dwStatusWord1.%X2 := bSystemFaulted;")
    lines.append("dwStatusWord1.%X3 := bSafetyTripped;")
    lines.append("dwStatusWord1.%X4 := bHighSpeedCamSynchronized;")
    lines.append("dwStatusWord1.%X5 := bFastPneumaticBrakeEngage;")
    lines.append("dwStatusWord1.%X6 := bSPC_QualityCertified_Cpk167;")
    lines.append("dwStatusWord1.%X7 := (iHealthyChCount_Tr1 = 3);")
    for s in range(1, 13):
        lines.append(f"dwStatusWord1.%X{7+s} := aStation_CanPresent[{s}];")
    for s in range(1, 13):
        lines.append(f"dwStatusWord1.%X{19+s} := aStation_CoverPresent[{s}];")
    lines.append("")

    lines.append("dwStatusWord2 := 16#00000000;")
    for s in range(1, 13):
        lines.append(f"dwStatusWord2.%X{s-1} := aStation_SeamingInProgress[{s}];")
    for s in range(1, 13):
        lines.append(f"dwStatusWord2.%X{11+s} := aStation_SeamingCompleted[{s}];")
    lines.append("dwStatusWord2.%X24 := (iHealthyChCount_Tr2 = 3);")
    lines.append("dwStatusWord2.%X25 := (iHealthyChCount_Tr3 = 3);")
    lines.append("dwStatusWord2.%X26 := (iHealthyChCount_Tr4 = 3);")
    lines.append("dwStatusWord2.%X27 := (iHealthyChCount_Tr5 = 3);")
    lines.append("dwStatusWord2.%X28 := bCIP_ModeActive;")
    lines.append("dwStatusWord2.%X29 := bInfeedScrollSynchronized;")
    lines.append("dwStatusWord2.%X30 := bCanBodyDetectedAtInfeed;")
    lines.append("dwStatusWord2.%X31 := bLidDetectedAtFeedChute;")
    lines.append("")

    lines.append("dwStatusWord3 := 16#00000000;")
    for s in range(1, 13):
        lines.append(f"dwStatusWord3.%X{s-1} := aStation_DefectRejectFlag[{s}];")
    for s in range(1, 13):
        lines.append(f"dwStatusWord3.%X{11+s} := aStation_RejectPneumaticValve[{s}];")
    lines.append("dwStatusWord3.%X24 := bSafeTorqueOff_Fired;")
    lines.append("dwStatusWord3.%X25 := bSafetyLoopHealthy;")
    lines.append("dwStatusWord3.%X26 := (rTurretMainMotorSpeedCmd_RPM >= 120.0);")
    lines.append("dwStatusWord3.%X27 := bSub50msBrakeExecuted;")
    lines.append("dwStatusWord3.%X28 := bRejectAirBlastValvePulse;")
    lines.append("dwStatusWord3.%X29 := bLubricationDosingPumpPulse;")
    lines.append("dwStatusWord3.%X30 := (iCanFormatProfileSelector = 202);")
    lines.append("dwStatusWord3.%X31 := (iCanFormatProfileSelector = 204);")
    lines.append("")

    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("dwStatusWord4.%X0 := bTMR_TurretResolverDegraded;")
    lines.append("dwStatusWord4.%X1 := bTMR_LifterLoadCellDegraded;")
    lines.append("dwStatusWord4.%X2 := bTMR_UCG_TransmitterDegraded;")
    lines.append("dwStatusWord4.%X3 := bTMR_EMAT_TransducerDegraded;")
    lines.append("dwStatusWord4.%X4 := bTMR_OilPressureDegraded;")
    lines.append("dwStatusWord4.%X5 := (rVoted_UCG_CO2_Press_bar >= 3.50);")
    lines.append("dwStatusWord4.%X6 := (rVoted_OilHeaderPressure_bar >= 3.50);")
    lines.append("dwStatusWord4.%X7 := (rVoted_LifterAxialForce_kN >= 1.50);")
    lines.append("")

    # 7.2 Alarm Word Bit-Packing for Spindle Defects
    lines.append("(* --- 7.2 SPINDLE DEFECT BIT-PACKING (WORDS 5 & 6) --- *)")
    lines.append("dwAlarmWord5 := 16#00000000; (* Spindle 1..12 Thickness Defect Bits *)")
    for s in range(1, 13):
        lines.append(f"dwAlarmWord5.%X{s-1} := (aStation_MeasuredThickness_mm[{s}] > rThresh_SeamThickness_HH_mm) OR (aStation_MeasuredThickness_mm[{s}] < rThresh_SeamThickness_LL_mm);")
    lines.append("")

    lines.append("dwAlarmWord6 := 16#00000000; (* Spindle 1..12 EMAT Tightness Defect Bits *)")
    for s in range(1, 13):
        lines.append(f"dwAlarmWord6.%X{s-1} := (aStation_WrinkleTightness_Pct[{s}] < rThresh_EMAT_Tightness_LL_Pct);")
    lines.append("")

    lines.append("dwSpindleDefectWord1 := 16#00000000;")
    for s in range(1, 7):
        lines.append(f"dwSpindleDefectWord1.%X{s-1} := aStation_DefectRejectFlag[{s}];")
    lines.append("dwSpindleDefectWord2 := 16#00000000;")
    for s in range(7, 13):
        lines.append(f"dwSpindleDefectWord2.%X{s-7} := aStation_DefectRejectFlag[{s}];")
    lines.append("")

    # 7.3 Rolling 50-Can Circular Statistical Process Control (SPC) Engine
    lines.append("(* --- 7.3 50-SAMPLE ROLLING STATISTICAL PROCESS CONTROL (SPC) ENGINE --- *)")
    lines.append("(* Update circular ring buffers on completed can event *)")
    lines.append("IF aStation_SeamingCompleted[1] THEN")
    lines.append("    aSPC_ThicknessBuffer[iSPC_BufferIndex] := aStation_MeasuredThickness_mm[1];")
    lines.append("    aSPC_OverlapBuffer[iSPC_BufferIndex]   := aStation_MeasuredOverlap_mm[1];")
    lines.append("    aSPC_SeamHeightBuffer[iSPC_BufferIndex]:= aStation_MeasuredHeight_mm[1];")
    lines.append("    aSPC_EMAT_ResonanceBuffer[iSPC_BufferIndex] := aStation_EMAT_ResonanceFreq_kHz[1];")
    lines.append("    iSPC_BufferIndex := (iSPC_BufferIndex MOD 50) + 1;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Unrolled 50-Sample Arithmetic Mean for Double Seam Thickness [mm] *)")
    terms_mean_th = " + ".join([f"aSPC_ThicknessBuffer[{b}]" for b in range(1, 51)])
    lines.append(f"rTemp1 := ({terms_mean_th});")
    lines.append("rSPC_MeanThickness_mm := rTemp1 / 50.0;")
    lines.append("")

    lines.append("(* Unrolled 50-Sample Sum of Squared Deviations for Thickness *)")
    lines.append("rTemp2 := 0.0;")
    for b in range(1, 51):
        lines.append(f"rTemp3 := aSPC_ThicknessBuffer[{b}] - rSPC_MeanThickness_mm;")
        lines.append(f"rTemp2 := rTemp2 + (rTemp3 * rTemp3);")
    lines.append("(* Sample Standard Deviation s = SQRT(Sum_Sq / 49.0) with Bessel correction *)")
    lines.append("rSPC_StdDevThickness_mm := SQRT(rTemp2 / 49.0);")
    lines.append("IF rSPC_StdDevThickness_mm < 0.0010 THEN")
    lines.append("    rSPC_StdDevThickness_mm := 0.0010; (* Numerical guard *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Process Capability Metrics for Seam Thickness (USL = 1.250 mm, LSL = 0.980 mm) *)")
    lines.append("rSPC_Cp_Thickness := (rThresh_SeamThickness_HH_mm - rThresh_SeamThickness_LL_mm) / (6.0 * rSPC_StdDevThickness_mm);")
    lines.append("rTemp4 := (rThresh_SeamThickness_HH_mm - rSPC_MeanThickness_mm) / (3.0 * rSPC_StdDevThickness_mm); (* Cpu *)")
    lines.append("rTemp5 := (rSPC_MeanThickness_mm - rThresh_SeamThickness_LL_mm) / (3.0 * rSPC_StdDevThickness_mm); (* Cpl *)")
    lines.append("IF rTemp4 < rTemp5 THEN")
    lines.append("    rSPC_Cpk_Thickness := rTemp4;")
    lines.append("ELSE")
    lines.append("    rSPC_Cpk_Thickness := rTemp5;")
    lines.append("END_IF;")
    lines.append("bSPC_QualityCertified_Cpk167 := (rSPC_Cpk_Thickness >= 1.67); (* World-class 5-sigma quality cert *)")
    lines.append("")

    lines.append("(* Unrolled 50-Sample Arithmetic Mean for Seam Metal Overlap [mm] *)")
    terms_mean_ol = " + ".join([f"aSPC_OverlapBuffer[{b}]" for b in range(1, 51)])
    lines.append(f"rTemp6 := ({terms_mean_ol});")
    lines.append("rSPC_MeanOverlap_mm := rTemp6 / 50.0;")
    lines.append("")
    lines.append("(* Unrolled 50-Sample Sum of Squared Deviations for Overlap *)")
    lines.append("rTemp7 := 0.0;")
    for b in range(1, 51):
        lines.append(f"rTemp8 := aSPC_OverlapBuffer[{b}] - rSPC_MeanOverlap_mm;")
        lines.append(f"rTemp7 := rTemp7 + (rTemp8 * rTemp8);")
    lines.append("rTemp9 := SQRT(rTemp7 / 49.0); (* Overlap standard deviation *)")
    lines.append("IF rTemp9 < 0.0010 THEN rTemp9 := 0.0010; END_IF;")
    lines.append("rTemp10 := (1.350 - rSPC_MeanOverlap_mm) / (3.0 * rTemp9);")
    lines.append("rTemp11 := (rSPC_MeanOverlap_mm - 0.950) / (3.0 * rTemp9);")
    lines.append("IF rTemp10 < rTemp11 THEN")
    lines.append("    rSPC_Cpk_Overlap := rTemp10;")
    lines.append("ELSE")
    lines.append("    rSPC_Cpk_Overlap := rTemp11;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Unrolled 50-Sample Mean for EMAT Resonance Tightness Rating [%] *)")
    terms_mean_emat = " + ".join([f"aSPC_EMAT_ResonanceBuffer[{b}]" for b in range(1, 51)])
    lines.append(f"rTemp12 := ({terms_mean_emat});")
    lines.append("rSPC_MeanEMAT_Tightness_Pct := 100.0 - (ABS((rTemp12 / 50.0) - 45.0) * 2.80);")
    lines.append("")

    # 7.4 Overall Equipment Effectiveness (OEE) Engine
    lines.append("(* --- 7.4 OVERALL EQUIPMENT EFFECTIVENESS (OEE) METRICS ENGINE --- *)")
    lines.append("rOperatingTime_Total_s := rOperatingTime_Total_s + rDeltaTime_s;")
    lines.append("IF bSystemRunning THEN")
    lines.append("    rPlannedProductionTime_s := rPlannedProductionTime_s + rDeltaTime_s;")
    lines.append("ELSIF bSystemFaulted OR bSafetyTripped THEN")
    lines.append("    rDowntime_Total_s := rDowntime_Total_s + rDeltaTime_s;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF rOperatingTime_Total_s > 10.0 THEN")
    lines.append("    (* Availability = (Operating Time - Downtime) / Operating Time [%] *)")
    lines.append("    rOEE_Availability_Pct := ((rOperatingTime_Total_s - rDowntime_Total_s) / rOperatingTime_Total_s) * 100.0;")
    lines.append("    IF rOEE_Availability_Pct < 0.0 THEN rOEE_Availability_Pct := 0.0; END_IF;")
    lines.append("    (* Performance = Actual Production Velocity / Rated 90,000 CPH Setpoint [%] *)")
    lines.append("    rOEE_Performance_Pct := (rTurretMainMotorSpeedCmd_RPM / 125.0) * 100.0;")
    lines.append("    IF rOEE_Performance_Pct > 105.0 THEN rOEE_Performance_Pct := 105.0; END_IF;")
    lines.append("    (* Quality = (Total Processed Cans - Defective Cans) / Total Processed Cans [%] *)")
    lines.append("    IF diTotalCansProcessed_Count > 0 THEN")
    lines.append("        rOEE_Quality_Pct := (DINT_TO_REAL(diTotalCansProcessed_Count - diTotalDefectiveCans_Count) / DINT_TO_REAL(diTotalCansProcessed_Count)) * 100.0;")
    lines.append("    ELSE")
    lines.append("        rOEE_Quality_Pct := 100.0;")
    lines.append("    END_IF;")
    lines.append("    (* Overall OEE = Availability * Performance * Quality / 10000.0 [%] *)")
    lines.append("    rOEE_OverallEquipmentEfficiency_Pct := (rOEE_Availability_Pct * rOEE_Performance_Pct * rOEE_Quality_Pct) * 0.0001;")
    lines.append("END_IF;")
    lines.append("")

    # 7.5 Spindle Wear Tracking & Adaptive Tool Offsets
    lines.append("(* --- 7.5 SPINDLE WEAR TRACKING & ADAPTIVE TOOL COMPENSATION --- *)")
    for s in range(1, 13):
        lines.append(f"(* Spindle #{s:02d} Wear Offset Calculation *)")
        lines.append(f"IF aStation_RollWearCycleCount[{s}] >= 50000 THEN")
        lines.append(f"    aStation_Roll1ServoOffset_mm[{s}] := 0.015;")
        lines.append(f"    aStation_Roll2ServoOffset_mm[{s}] := 0.025;")
        lines.append(f"    dwSpindleDefectWord3.%X{s-1} := TRUE; (* Roll wear maintenance prompt bit *)")
        lines.append(f"ELSIF aStation_RollWearCycleCount[{s}] >= 25000 THEN")
        lines.append(f"    aStation_Roll1ServoOffset_mm[{s}] := 0.008;")
        lines.append(f"    aStation_Roll2ServoOffset_mm[{s}] := 0.012;")
        lines.append(f"END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase7_telemetry()
    print(f"Phase 7 Telemetry character count: {len(text):,} chars | {len(text.splitlines()):,} lines")
