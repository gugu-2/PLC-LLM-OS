# scratch/electrolyte_p8_telemetry.py
"""
Lumina IEC 61131-3 Synthetic Data Generator - Phase 8: Telemetry, SPC Cpk & END_FUNCTION_BLOCK
Target: FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection
"""

def get_part8_lines():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & SPC CPK CALCULATIONS               *)")
    lines.append("(* dwStatusWord1..4, dwAlarmWord1..4, 32-Sample Gravimetric Dosing Rolling Mean, Variance, StdDev, Cpk *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # 32-Bit Telemetry Status Word 1 Packing
    lines.append("(* --- Telemetry dwStatusWord1: General Operational & Actuator State --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    status1_bits = [
        (0, "bSystemReady"),
        (1, "bSystemBusy"),
        (2, "bCycleCompleted"),
        (3, "bMasterAlarmTripped"),
        (4, "bSafetySystemTripped"),
        (5, "bEmergencyStopActive"),
        (6, "bChamberClampEngaged"),
        (7, "bChamberSealInflated"),
        (8, "bVacRoughingScrewPumpCmd"),
        (9, "bVacRootsBoosterPumpCmd"),
        (10, "bVacTurboMolecularPumpCmd"),
        (11, "bVacRoughingIsoValveCmd"),
        (12, "bVacRootsIsoValveCmd"),
        (13, "bVacDeepGateValveCmd"),
        (14, "bPiezoFastCutoffValveCmd"),
        (15, "bUltrasonicGeneratorEnable"),
        (16, "bCapPreWeldPlacerCmd"),
        (17, "bCarouselIndexPulseCmd"),
        (18, "bCellDischargeGripperCmd"),
        (19, "bCellPassQualityGrade")
    ]
    for bit, var in status1_bits:
        lines.append(f"IF {var} THEN dwStatusWord1 := dwStatusWord1 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackML_State), 20);")
    lines.append("")

    # 32-Bit Telemetry Status Word 2 Packing
    lines.append("(* --- Telemetry dwStatusWord2: Sensor Health & Carousel Index Position --- *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    status2_bits = [
        (0, "NOT bTMR_VacManometer_FaultChA"),
        (1, "NOT bTMR_VacManometer_FaultChB"),
        (2, "NOT bTMR_VacManometer_FaultChC"),
        (3, "NOT bTMR_MassFlow_FaultChA"),
        (4, "NOT bTMR_MassFlow_FaultChB"),
        (5, "NOT bTMR_MassFlow_FaultChC"),
        (6, "NOT bTMR_CellImpedance_FaultChA"),
        (7, "NOT bTMR_CellImpedance_FaultChB"),
        (8, "NOT bTMR_CellImpedance_FaultChC"),
        (9, "NOT bTMR_GloveboxO2_FaultChA"),
        (10, "NOT bTMR_GloveboxO2_FaultChB"),
        (11, "NOT bTMR_GloveboxO2_FaultChC"),
        (12, "NOT bTMR_GloveboxH2O_FaultChA"),
        (13, "NOT bTMR_GloveboxH2O_FaultChB"),
        (14, "NOT bTMR_GloveboxH2O_FaultChC"),
        (15, "bScrubberExhaustFlowOk")
    ]
    for bit, cond in status2_bits:
        lines.append(f"IF {cond} THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(nActiveCarouselIndex), 16);")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(nTMR_VacManometer_DegradedMode), 24);")
    lines.append("")

    # 32-Bit Telemetry Status Word 3 & 4 (Carousel Pocket Occupancy and Quality Flags)
    lines.append("(* --- Telemetry dwStatusWord3: Carousel Stations 1..16 Cell Occupancy Bitmask --- *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    for i in range(1, 17):
        lines.append(f"IF aCarouselStationOccupied[{i}] THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("")

    lines.append("(* --- Telemetry dwStatusWord4: Carousel Stations 1..16 Quality Pass Bitmask --- *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    for i in range(1, 17):
        lines.append(f"IF aCarouselStationQualityPass[{i}] THEN dwStatusWord4 := dwStatusWord4 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("")

    # 32-Bit Alarm Word 1 (Critical Process Trips)
    lines.append("(* --- Telemetry dwAlarmWord1: ISA-18.2 Critical Trips --- *)")
    lines.append("dwAlarmWord1 := 16#00000000;")
    alarm1_bits = [
        (0, "bAlarm_DoseMass_HH_Active"),
        (1, "bAlarm_DoseMass_LL_Active"),
        (2, "bAlarm_VacLeakRate_HH_Active"),
        (3, "bAlarm_GloveboxO2_HH_Active"),
        (4, "bAlarm_GloveboxH2O_HH_Active"),
        (5, "bAlarm_TankPressure_HH_Active"),
        (6, "bAlarm_TankPressure_LL_Active"),
        (7, "bAlarm_ImpedanceRct_HH_Active"),
        (8, "bAlarm_HornTemp_HH_Active")
    ]
    for bit, var in alarm1_bits:
        lines.append(f"IF {var} THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("")

    # 32-Bit Alarm Word 2 (Process Warnings)
    lines.append("(* --- Telemetry dwAlarmWord2: ISA-18.2 Process Warnings --- *)")
    lines.append("dwAlarmWord2 := 16#00000000;")
    alarm2_bits = [
        (0, "bAlarm_DoseMass_H_Active"),
        (1, "bAlarm_DoseMass_L_Active"),
        (2, "bAlarm_VacLeakRate_H_Active"),
        (3, "bAlarm_GloveboxO2_H_Active"),
        (4, "bAlarm_GloveboxH2O_H_Active"),
        (5, "bAlarm_TankPressure_H_Active"),
        (6, "bAlarm_TankPressure_L_Active"),
        (7, "bAlarm_ImpedanceRct_H_Active"),
        (8, "bAlarm_HornTemp_H_Active")
    ]
    for bit, var in alarm2_bits:
        lines.append(f"IF {var} THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("")

    # 32-Bit Alarm Word 3 (Sensor Triad Degradation / Faults)
    lines.append("(* --- Telemetry dwAlarmWord3: Sensor Triad Diagnostics --- *)")
    lines.append("dwAlarmWord3 := 16#00000000;")
    alarm3_bits = [
        (0, "bTMR_VacManometer_FaultChA"),
        (1, "bTMR_VacManometer_FaultChB"),
        (2, "bTMR_VacManometer_FaultChC"),
        (3, "bTMR_MassFlow_FaultChA"),
        (4, "bTMR_MassFlow_FaultChB"),
        (5, "bTMR_MassFlow_FaultChC"),
        (6, "bTMR_CellImpedance_FaultChA"),
        (7, "bTMR_CellImpedance_FaultChB"),
        (8, "bTMR_CellImpedance_FaultChC"),
        (9, "bTMR_GloveboxO2_FaultChA"),
        (10, "bTMR_GloveboxO2_FaultChB"),
        (11, "bTMR_GloveboxO2_FaultChC"),
        (12, "bTMR_GloveboxH2O_FaultChA"),
        (13, "bTMR_GloveboxH2O_FaultChB"),
        (14, "bTMR_GloveboxH2O_FaultChC")
    ]
    for bit, var in alarm3_bits:
        lines.append(f"IF {var} THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("")

    # 32-Bit Alarm Word 4 (Safety SIF Trips)
    lines.append("(* --- Telemetry dwAlarmWord4: Safety SIF ISO 13849-1 Trips --- *)")
    lines.append("dwAlarmWord4 := 16#00000000;")
    alarm4_bits = [
        (0, "bEmergencyStopActive"),
        (1, "bSafetyEStopMismatchFault"),
        (2, "bSafetyGateMismatchFault"),
        (3, "bSafetyOptoCurtainMismatchFault"),
        (4, "bSafetyEDM_ContactorFault"),
        (5, "bSafetyScrubberBypassTripped"),
        (6, "bSafetyFireSuppressionTripped"),
        (7, "NOT bAreaArgonO2SafeSwitch")
    ]
    for bit, var in alarm4_bits:
        lines.append(f"IF {var} THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, {bit}); END_IF;")
    lines.append("")

    # Real-Time Statistical Process Control (SPC) & Capability (Cpk)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & PROCESS CAPABILITY CPK                  *)")
    lines.append("(* 32-Sample FIFO Ring Buffer on Precision Dosing Gravimetric Mass                       *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("IF (nPackML_State = 150) AND (nPackML_SubStep = 0) AND (rAccumulatedDoseMass_g > 10.0) THEN")
    lines.append("    aSpcDoseHistory[nSpcBufferIndex] := rAccumulatedDoseMass_g;")
    lines.append("    nSpcBufferIndex := (nSpcBufferIndex MOD 32) + 1;")
    lines.append("    IF nSpcSampleCount < 32 THEN")
    lines.append("        nSpcSampleCount := nSpcSampleCount + 1;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF nSpcSampleCount >= 2 THEN")
    lines.append("    (* Calculate Running Mean Mass *)")
    lines.append("    rSpcSumMass := 0.0;")
    lines.append("    FOR nStationIdx := 1 TO nSpcSampleCount DO")
    lines.append("        rSpcSumMass := rSpcSumMass + aSpcDoseHistory[nStationIdx];")
    lines.append("    END_FOR;")
    lines.append("    rStatisticalMeanMass_g := rSpcSumMass / INT_TO_REAL(nSpcSampleCount);")
    lines.append("    rStatisticalMeanMass := rStatisticalMeanMass_g;")
    lines.append("")
    lines.append("    (* Calculate Running Sample Variance *)")
    lines.append("    rSpcSumSquareDiff := 0.0;")
    lines.append("    FOR nStationIdx := 1 TO nSpcSampleCount DO")
    lines.append("        rTempFloat1 := aSpcDoseHistory[nStationIdx] - rStatisticalMeanMass_g;")
    lines.append("        rSpcSumSquareDiff := rSpcSumSquareDiff + (rTempFloat1 * rTempFloat1);")
    lines.append("    END_FOR;")
    lines.append("    rSpcVariance := rSpcSumSquareDiff / INT_TO_REAL(nSpcSampleCount - 1);")
    lines.append("")
    lines.append("    (* Newton-Raphson 6-Iteration Standard Deviation Square Root Approximation *)")
    lines.append("    IF rSpcVariance > 0.000001 THEN")
    lines.append("        rSqrtGuess := 0.045; (* Initial seed near expected standard deviation *)")
    lines.append("        FOR nSqrtIter := 1 TO 6 DO")
    lines.append("            rSqrtGuess := 0.5 * (rSqrtGuess + (rSpcVariance / rSqrtGuess));")
    lines.append("        END_FOR;")
    lines.append("        rStatisticalStdDevMass_g := rSqrtGuess;")
    lines.append("    ELSE")
    lines.append("        rStatisticalStdDevMass_g := 0.001;")
    lines.append("    END_IF;")
    lines.append("    rStatisticalStdDevMass := rStatisticalStdDevMass_g;")
    lines.append("")
    lines.append("    (* Process Potential Cp and Process Capability Cpk *)")
    lines.append("    rSpcToleranceBandUSL := rRecipeTargetDoseMass_g + rRecipeMassToleranceBand_g;")
    lines.append("    rSpcToleranceBandLSL := rRecipeTargetDoseMass_g - rRecipeMassToleranceBand_g;")
    lines.append("    IF rStatisticalStdDevMass_g > 0.0001 THEN")
    lines.append("        rStatisticalCp := (rSpcToleranceBandUSL - rSpcToleranceBandLSL) / (6.0 * rStatisticalStdDevMass_g);")
    lines.append("        rSpcCpu := (rSpcToleranceBandUSL - rStatisticalMeanMass_g) / (3.0 * rStatisticalStdDevMass_g);")
    lines.append("        rSpcCpl := (rStatisticalMeanMass_g - rSpcToleranceBandLSL) / (3.0 * rStatisticalStdDevMass_g);")
    lines.append("        IF rSpcCpu < rSpcCpl THEN")
    lines.append("            rStatisticalCpk := rSpcCpu;")
    lines.append("        ELSE")
    lines.append("            rStatisticalCpk := rSpcCpl;")
    lines.append("        END_IF;")
    lines.append("    ELSE")
    lines.append("        rStatisticalCp := 2.50;")
    lines.append("        rStatisticalCpk := 2.50;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rStatisticalMeanMass_g := rRecipeTargetDoseMass_g;")
    lines.append("    rStatisticalMeanMass := rRecipeTargetDoseMass_g;")
    lines.append("    rStatisticalStdDevMass_g := 0.015;")
    lines.append("    rStatisticalStdDevMass := 0.015;")
    lines.append("    rStatisticalCp := 1.67;")
    lines.append("    rStatisticalCpk := 1.67;")
    lines.append("END_IF;")
    lines.append("")

    # Mark First Scan Complete
    lines.append("(* Latch First Scan Complete *)")
    lines.append("bFirstScanInitDone := TRUE;")
    lines.append("")

    # Closing Function Block Statement
    lines.append("END_FUNCTION_BLOCK")
    return lines

if __name__ == "__main__":
    code = "\n".join(get_part8_lines())
    print(f"Phase 8 Line Count: {len(get_part8_lines()):,}")
    print(f"Phase 8 Character Count: {len(code):,}")
