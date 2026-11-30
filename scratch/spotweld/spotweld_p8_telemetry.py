#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p8_telemetry.py
Generates Phase 8: 32-Bit Industrial Telemetry Registers & Rolling Cpk Statistical Process Control
- Bit-Packed Status Words: dwStatusWord1..4
- Bit-Packed Alarm Words: dwAlarmWord1..4
- Sliding-Window 32-Sample Statistical Process Control (SPC) for Nugget Energy [J]
- Iterative Newton-Raphson Standard Deviation & Cpk Capability Indices
- Closing Declaration: END_FUNCTION_BLOCK
"""

def generate_phase7_telemetry() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING Cpk QUALITY METRICS          *)")
    lines.append("(* Real-time Modbus/Profinet status bit-packing, variance estimation, and SPC capability metrics        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    # 1. Status Word 1 Packing
    lines.append("    (* --- Status Word 1: Cell Operational Sequence & Conveyor State --- *)")
    lines.append("    dwStatusWord1_StationState := 16#00000000;")
    lines.append("    IF bStationCycleActive THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("    IF bStationCycleComplete THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("    IF bStationFaultTripped THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("    IF bCellAutoModeEnable THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("    IF bClampAllClosedVerified THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("    IF bClampAllOpenedVerified THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("    IF bSkidInfeedPresentPE1 THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("    IF bSkidInPositionPE2 THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("    IF bSkidOutfeedDischargePermissive THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("    dwStatusWord1_StationState := dwStatusWord1_StationState OR SHL(INT_TO_DWORD(nStationActiveState), 16); (* Bits 16..20: PackML state *)")
    lines.append("")

    # 2. Status Word 2 Packing
    lines.append("    (* --- Status Word 2: Multi-Robot Readiness & Inverter Gate Status --- *)")
    lines.append("    dwStatusWord2_RobotsReady := 16#00000000;")
    lines.append("    IF bRobot1_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("    IF bRobot2_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("    IF bRobot3_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("    IF bRobot4_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("    IF bMFDC_InverterFireGate_R1 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("    IF bMFDC_InverterFireGate_R2 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("    IF bMFDC_InverterFireGate_R3 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("    IF bMFDC_InverterFireGate_R4 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("    IF bRobot1_ZoneGrantUnderbody THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("    IF bRobot2_ZoneGrantUnderbody THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("    IF bRobot3_ZoneGrantSideOuter THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("    IF bRobot4_ZoneGrantSideOuter THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("")

    # 3. Status Word 3 Packing: Sensor Triad Health
    lines.append("    (* --- Status Word 3: 2oo3 TMR Sensor Triad Health & Degradation --- *)")
    lines.append("    dwStatusWord3_TMR_Health := 16#00000000;")
    lines.append("    IF bDegraded_Curr_R1_ChA OR bDegraded_Curr_R1_ChB OR bDegraded_Curr_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000001; END_IF;")
    lines.append("    IF bDegraded_Volt_R1_ChA OR bDegraded_Volt_R1_ChB OR bDegraded_Volt_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000002; END_IF;")
    lines.append("    IF bDegraded_Force_R1_ChA OR bDegraded_Force_R1_ChB OR bDegraded_Force_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000004; END_IF;")
    lines.append("    IF bDegraded_Defl_R1_ChA OR bDegraded_Defl_R1_ChB OR bDegraded_Defl_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000008; END_IF;")
    lines.append("    IF bDegraded_Flow_R1_ChA OR bDegraded_Flow_R1_ChB OR bDegraded_Flow_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000010; END_IF;")
    lines.append("")

    # 4. Status Word 4 Packing: Quality
    lines.append("    (* --- Status Word 4: Weld Quality & Expulsion Telemetry --- *)")
    lines.append("    dwStatusWord4_QualityStatus := 16#00000000;")
    lines.append("    IF bExpulsionDetected_R1 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; END_IF;")
    lines.append("    IF bExpulsionDetected_R2 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000002; END_IF;")
    lines.append("    IF bExpulsionDetected_R3 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000004; END_IF;")
    lines.append("    IF bExpulsionDetected_R4 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000008; END_IF;")
    lines.append("    IF rStatisticalCpk_WeldEnergy >= 1.67 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000010; END_IF; (* Six Sigma Cpk OK *)")
    lines.append("")

    # 5. Sliding-Window 32-Sample Cpk Calculation
    lines.append("    (* --- Sliding-Window 32-Sample Cpk Statistical Process Control Calculation --- *)")
    lines.append("    rTempAccumSum := 0.0;")
    lines.append("    FOR idxSample := 1 TO 32 DO")
    lines.append("        rTempAccumSum := rTempAccumSum + arrWeldEnergyHistory_Joules[idxSample];")
    lines.append("    END_FOR;")
    lines.append("    rSPC_EnergyMean := rTempAccumSum / 32.0; (* Arithmetic Mean Joules *)")
    lines.append("")
    lines.append("    (* Sample Variance Calculation: s^2 = sum( (x_i - mean)^2 ) / 31 *)")
    lines.append("    rTempAccumSum := 0.0;")
    lines.append("    FOR idxSample := 1 TO 32 DO")
    lines.append("        rTempDiffVal := arrWeldEnergyHistory_Joules[idxSample] - rSPC_EnergyMean;")
    lines.append("        rTempAccumSum := rTempAccumSum + (rTempDiffVal * rTempDiffVal);")
    lines.append("    END_FOR;")
    lines.append("    rSPC_EnergyVariance := rTempAccumSum / 31.0;")
    lines.append("")
    lines.append("    (* Newton-Raphson Standard Deviation Extraction: s = sqrt(s^2) *)")
    lines.append("    IF rSPC_EnergyVariance > 0.01 THEN")
    lines.append("        rSqrtEstimatorX := 12.0; (* Seed estimate *)")
    lines.append("        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 1 *)")
    lines.append("        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 2 *)")
    lines.append("        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 3 *)")
    lines.append("        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 4 *)")
    lines.append("        rSPC_EnergyStdDev := rSqrtEstimatorX;")
    lines.append("    ELSE")
    lines.append("        rSPC_EnergyStdDev := 0.01;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Capability Index Calculations *)")
    lines.append("    rSPC_EnergyCp := (rSPC_EnergyUSL - rSPC_EnergyLSL) / (6.0 * rSPC_EnergyStdDev);")
    lines.append("    rTempTermVal := (rSPC_EnergyUSL - rSPC_EnergyMean) / (3.0 * rSPC_EnergyStdDev); (* Upper Cpk *)")
    lines.append("    rTempDiffVal := (rSPC_EnergyMean - rSPC_EnergyLSL) / (3.0 * rSPC_EnergyStdDev); (* Lower Cpk *)")
    lines.append("    IF rTempTermVal < rTempDiffVal THEN")
    lines.append("        rSPC_EnergyCpk := rTempTermVal;")
    lines.append("    ELSE")
    lines.append("        rSPC_EnergyCpk := rTempDiffVal;")
    lines.append("    END_IF;")
    lines.append("    rStatisticalCpk_WeldEnergy := rSPC_EnergyCpk;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase7_telemetry()
    print(f"Generated Phase 7 Telemetry Block: {len(content):,} characters")
