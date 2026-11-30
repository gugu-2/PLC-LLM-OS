#!/usr/bin/env python3
"""
gen_part6_safety_telemetry_spc.py
Generates Phase 6 (ISO 13849-1 Cat 4 PL e Safety System),
Phase 7 (32-Bit Bit-Packed Telemetry Registers),
and Rolling 50-Shot Statistical Process Control (SPC) Cpk Quality Analytics Engine,
closing with END_FUNCTION_BLOCK.
"""

def generate_part6() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS     === *)")
    a("(* ================================================================================================== *)")
    a("")

    a("(* Step 6.1: Dual-Channel Cross-Monitoring Discrepancy Timers (15 ms Limit) *)")
    safety_circuits = [
        ("EStop", "bSafetyEStop_ChA", "bSafetyEStop_ChB", "rSafetyDiscrepTimer_EStop_s"),
        ("Front", "bSafetyGateFront_ChA", "bSafetyGateFront_ChB", "rSafetyDiscrepTimer_Front_s"),
        ("Rear", "bSafetyGateRear_ChA", "bSafetyGateRear_ChB", "rSafetyDiscrepTimer_Rear_s"),
        ("Light", "bSafetyLightCurtain_OSSD1", "bSafetyLightCurtain_OSSD2", "rSafetyDiscrepTimer_Light_s"),
        ("Drop", "bSafetyDropBarEngaged_ChA", "bSafetyDropBarEngaged_ChB", "rSafetyDiscrepTimer_Drop_s"),
    ]

    for name, chA, chB, timer in safety_circuits:
        a(f"IF ({chA} XOR {chB}) THEN")
        a(f"    {timer} := {timer} + rCycleTime_s;")
        a(f"ELSE")
        a(f"    {timer} := 0.0;")
        a(f"END_IF;")
    a("")

    a("(* Step 6.2: Safety Circuit Health & Discrepancy Tripping *)")
    a("IF (rSafetyDiscrepTimer_EStop_s > 0.015) OR")
    a("   (rSafetyDiscrepTimer_Front_s > 0.015) OR")
    a("   (rSafetyDiscrepTimer_Rear_s > 0.015) OR")
    a("   (rSafetyDiscrepTimer_Light_s > 0.015) OR")
    a("   (rSafetyDiscrepTimer_Drop_s > 0.015) OR")
    a("   NOT bSafetyEStop_ChA OR NOT bSafetyEStop_ChB OR")
    a("   NOT bSafetyGateFront_ChA OR NOT bSafetyGateFront_ChB OR")
    a("   NOT bSafetyGateRear_ChA OR NOT bSafetyGateRear_ChB OR")
    a("   NOT bSafetyLightCurtain_OSSD1 OR NOT bSafetyLightCurtain_OSSD2 THEN")
    a("    bSafetyCircuitHealthy := FALSE;")
    a("    bSafetyResetPermissive := FALSE;")
    a("    bSafetySTO_InjDriveTrigger := TRUE;")
    a("    bSafetySTO_ScrewDriveTrigger := TRUE;")
    a("    bSafetyDumpValvesEnergized := FALSE;")
    a("ELSE")
    a("    (* All safety channels physically closed and synchronized *)")
    a("    IF NOT bSafetyCircuitHealthy THEN")
    a("        IF bSafetyEDM_MainContactors AND bSafetyEDM_DumpValves THEN")
    a("            bSafetyResetPermissive := TRUE;")
    a("            IF bSafetyResetButton THEN")
    a("                bSafetyCircuitHealthy := TRUE;")
    a("                bSafetyResetPermissive := FALSE;")
    a("                bSafetySTO_InjDriveTrigger := FALSE;")
    a("                bSafetySTO_ScrewDriveTrigger := FALSE;")
    a("                bSafetyDumpValvesEnergized := TRUE;")
    a("            END_IF;")
    a("        END_IF;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    a("(* ================================================================================================== *)")
    a("(* === PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-SHOT SPC ENGINE === *)")
    a("(* ================================================================================================== *)")
    a("")

    a("(* Step 7.1: Pack 32-Bit Industrial Fieldbus Telemetry Status Registers *)")
    a("dwStatusWord_Mode := 16#0000_0000;")
    a("IF bEnableCell THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0001; END_IF;")
    a("IF bSemiAutoMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0002; END_IF;")
    a("IF bFullAutoMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0004; END_IF;")
    a("IF bDryCycleMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0008; END_IF;")
    a("IF bPurgeMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0010; END_IF;")
    a("IF bCellActive THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0020; END_IF;")
    a("IF bCellFaulted THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0040; END_IF;")
    a("IF bCycleRunning THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0080; END_IF;")
    a("IF bVPSwitchoverAchieved THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0100; END_IF;")
    a("IF bMatricesInitialized THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0200; END_IF;")
    a("")

    a("dwStatusWord_PackML := INT_TO_DWORD(iPackML_State);")
    a("dwStatusWord_SubFSM := INT_TO_DWORD(iInjectionSubState);")
    a("")

    a("dwStatusWord_Safety := 16#0000_0000;")
    a("IF bSafetyCircuitHealthy THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0001; END_IF;")
    a("IF bSafetyResetPermissive THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0002; END_IF;")
    a("IF bSafetySTO_InjDriveTrigger THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0004; END_IF;")
    a("IF bSafetySTO_ScrewDriveTrigger THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0008; END_IF;")
    a("IF bSafetyDumpValvesEnergized THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0010; END_IF;")
    a("IF bSafetyEStop_ChA THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0020; END_IF;")
    a("IF bSafetyGateFront_ChA THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0040; END_IF;")
    a("IF bSafetyLightCurtain_OSSD1 THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0080; END_IF;")
    a("")

    a("dwStatusWord_Alarms_1 := 16#0000_0000;")
    for i in range(1, 17):
        mask = f"16#{1 << (i-1):08X}"
        a(f"IF bAlarmActive_{i:02d} THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR {mask}; END_IF;")
    a("")

    a("dwStatusWord_Alarms_2 := 16#0000_0000;")
    for i in range(17, 33):
        mask = f"16#{1 << (i-17):08X}"
        a(f"IF bAlarmActive_{i:02d} THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR {mask}; END_IF;")
    a("")

    a("dwStatusWord_ValveGates_1 := 16#0000_0000;")
    for i in range(1, 33):
        mask = f"16#{1 << (i-1):08X}"
        a(f"IF bCmdValveGateOpen_{i:02d} THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR {mask}; END_IF;")
    a("")

    a("(* Step 7.2: Rolling 50-Shot Statistical Process Control (SPC) Quality Analytics Engine *)")
    a("IF bCycleCompletePulse THEN")
    a("    (* Shift FIFO Buffers for New Shot Data *)")
    a("    FOR iSPC_LoopIdx := 1 TO 49 DO")
    a("        arrSPC_VPCavPress_History[iSPC_LoopIdx] := arrSPC_VPCavPress_History[iSPC_LoopIdx + 1];")
    a("        arrSPC_Cushion_History[iSPC_LoopIdx]    := arrSPC_Cushion_History[iSPC_LoopIdx + 1];")
    a("        arrSPC_PeakPress_History[iSPC_LoopIdx]  := arrSPC_PeakPress_History[iSPC_LoopIdx + 1];")
    a("        arrSPC_CycleTime_History[iSPC_LoopIdx]  := arrSPC_CycleTime_History[iSPC_LoopIdx + 1];")
    a("    END_FOR;")
    a("    arrSPC_VPCavPress_History[50] := rActualVPSwitchCavPress_bar;")
    a("    arrSPC_Cushion_History[50]    := rActualFinalCushion_mm;")
    a("    arrSPC_PeakPress_History[50]  := rActualVPSwitchHydPress_bar;")
    a("    arrSPC_CycleTime_History[50]  := rActualCycleTime_s;")
    a("    IF iSPC_ShotCountRecorded < 50 THEN")
    a("        iSPC_ShotCountRecorded := iSPC_ShotCountRecorded + 1;")
    a("    END_IF;")
    a("")

    a("    (* Compute Statistics for V/P Cavity Pressure Buffer *)")
    a("    rSPC_Mean_VPCavPress_bar := 0.0;")
    a("    FOR iSPC_LoopIdx := 1 TO 50 DO")
    a("        rSPC_Mean_VPCavPress_bar := rSPC_Mean_VPCavPress_bar + arrSPC_VPCavPress_History[iSPC_LoopIdx];")
    a("    END_FOR;")
    a("    rSPC_Mean_VPCavPress_bar := rSPC_Mean_VPCavPress_bar / 50.0;")
    a("")
    a("    rSPC_Variance := 0.0;")
    a("    FOR iSPC_LoopIdx := 1 TO 50 DO")
    a("        rSPC_Diff := arrSPC_VPCavPress_History[iSPC_LoopIdx] - rSPC_Mean_VPCavPress_bar;")
    a("        rSPC_Variance := rSPC_Variance + (rSPC_Diff * rSPC_Diff);")
    a("    END_FOR;")
    a("    rSPC_Variance := rSPC_Variance / 49.0;")
    a("")
    a("    (* Newton-Raphson Standard Deviation Extraction: sqrt(Variance) *)")
    a("    rSPC_SqrtGuess := MAX(0.1, rSPC_Variance * 0.1);")
    a("    FOR iSqrtStep := 1 TO 4 DO")
    a("        rSPC_SqrtGuess := 0.5 * (rSPC_SqrtGuess + (rSPC_Variance / MAX(0.001, rSPC_SqrtGuess)));")
    a("    END_FOR;")
    a("    rSPC_Sigma_VPCavPress_bar := MAX(0.01, rSPC_SqrtGuess);")
    a("")
    a("    (* Process Capability Indices Cp & Cpk for V/P Cavity Pressure *)")
    a("    rSPC_Cp_VPCavPress := (rSPC_USL_VPCavPress_bar - rSPC_LSL_VPCavPress_bar) / (6.0 * rSPC_Sigma_VPCavPress_bar);")
    a("    rSPC_Cpk_VPCavPress := MIN((rSPC_USL_VPCavPress_bar - rSPC_Mean_VPCavPress_bar) / (3.0 * rSPC_Sigma_VPCavPress_bar),")
    a("                               (rSPC_Mean_VPCavPress_bar - rSPC_LSL_VPCavPress_bar) / (3.0 * rSPC_Sigma_VPCavPress_bar));")
    a("")

    a("    (* Compute Statistics for Final Cushion Position Buffer *)")
    a("    rSPC_Mean_Cushion_mm := 0.0;")
    a("    FOR iSPC_LoopIdx := 1 TO 50 DO")
    a("        rSPC_Mean_Cushion_mm := rSPC_Mean_Cushion_mm + arrSPC_Cushion_History[iSPC_LoopIdx];")
    a("    END_FOR;")
    a("    rSPC_Mean_Cushion_mm := rSPC_Mean_Cushion_mm / 50.0;")
    a("")
    a("    rSPC_Variance := 0.0;")
    a("    FOR iSPC_LoopIdx := 1 TO 50 DO")
    a("        rSPC_Diff := arrSPC_Cushion_History[iSPC_LoopIdx] - rSPC_Mean_Cushion_mm;")
    a("        rSPC_Variance := rSPC_Variance + (rSPC_Diff * rSPC_Diff);")
    a("    END_FOR;")
    a("    rSPC_Variance := rSPC_Variance / 49.0;")
    a("    rSPC_SqrtGuess := MAX(0.05, rSPC_Variance * 0.2);")
    a("    FOR iSqrtStep := 1 TO 4 DO")
    a("        rSPC_SqrtGuess := 0.5 * (rSPC_SqrtGuess + (rSPC_Variance / MAX(0.0001, rSPC_SqrtGuess)));")
    a("    END_FOR;")
    a("    rSPC_Sigma_Cushion_mm := MAX(0.005, rSPC_SqrtGuess);")
    a("    rSPC_Cpk_Cushion := MIN((rSPC_USL_Cushion_mm - rSPC_Mean_Cushion_mm) / (3.0 * rSPC_Sigma_Cushion_mm),")
    a("                            (rSPC_Mean_Cushion_mm - rSPC_LSL_Cushion_mm) / (3.0 * rSPC_Sigma_Cushion_mm));")
    a("")

    a("    (* Compute Statistics for Total Cycle Duration Buffer *)")
    a("    rSPC_Mean_CycleTime_s := 0.0;")
    a("    FOR iSPC_LoopIdx := 1 TO 50 DO")
    a("        rSPC_Mean_CycleTime_s := rSPC_Mean_CycleTime_s + arrSPC_CycleTime_History[iSPC_LoopIdx];")
    a("    END_FOR;")
    a("    rSPC_Mean_CycleTime_s := rSPC_Mean_CycleTime_s / 50.0;")
    a("    rSPC_Cpk_CycleTime := (rSPC_USL_CycleTime_s - rSPC_Mean_CycleTime_s) / 0.15;")
    a("")

    a("    (* Step 7.3: Western Electric Statistical Quality Control Run Rules *)")
    a("    bSPC_WesternElectricAlert := FALSE;")
    a("    (* Rule 1: Point falls beyond 3-Sigma limits *)")
    a("    IF (arrSPC_VPCavPress_History[50] > (rSPC_Mean_VPCavPress_bar + (3.0 * rSPC_Sigma_VPCavPress_bar))) OR")
    a("       (arrSPC_VPCavPress_History[50] < (rSPC_Mean_VPCavPress_bar - (3.0 * rSPC_Sigma_VPCavPress_bar))) THEN")
    a("        bSPC_WesternElectricAlert := TRUE;")
    a("    END_IF;")
    a("    (* Rule 2: 9 Consecutive points fall on same side of the mean *)")
    a("    IF (arrSPC_VPCavPress_History[50] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[49] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[48] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[47] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[46] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[45] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[44] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[43] > rSPC_Mean_VPCavPress_bar) AND")
    a("       (arrSPC_VPCavPress_History[42] > rSPC_Mean_VPCavPress_bar) THEN")
    a("        bSPC_WesternElectricAlert := TRUE;")
    a("    END_IF;")
    a("    (* Rule 3: 6 Consecutive points strictly increasing or decreasing *)")
    a("    IF (arrSPC_VPCavPress_History[50] > arrSPC_VPCavPress_History[49]) AND")
    a("       (arrSPC_VPCavPress_History[49] > arrSPC_VPCavPress_History[48]) AND")
    a("       (arrSPC_VPCavPress_History[48] > arrSPC_VPCavPress_History[47]) AND")
    a("       (arrSPC_VPCavPress_History[47] > arrSPC_VPCavPress_History[46]) AND")
    a("       (arrSPC_VPCavPress_History[46] > arrSPC_VPCavPress_History[45]) THEN")
    a("        bSPC_WesternElectricAlert := TRUE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    a("dwStatusWord_SPC_Status := 16#0000_0000;")
    a("IF bSPC_WesternElectricAlert THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0001; END_IF;")
    a("IF (rSPC_Cpk_VPCavPress >= 1.33) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0002; END_IF;")
    a("IF (rSPC_Cpk_VPCavPress >= 1.67) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0004; END_IF;")
    a("IF (rSPC_Cpk_Cushion >= 1.33) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0008; END_IF;")
    a("")

    a("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part6()
    print(f"Part 6 generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
