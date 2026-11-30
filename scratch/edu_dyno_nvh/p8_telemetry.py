#!/usr/bin/env python3
"""Part 8: 32-Bit Bit-Packed Telemetry, Rolling 50-Unit SPC Cpk Engine & END_FUNCTION_BLOCK.
FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting
"""

def generate_p8_telemetry() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & ROLLING 50-UNIT SPC Cpk ENGINE        *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* --- Step 7.1: Bit-Pack PackML Machine State Register (udiStatusWord_PackML) --- *)")
    lines.append("udiStatusWord_PackML := 16#00000000;")
    lines.append("IF iPackMLState = 1 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000001; END_IF;")
    lines.append("IF iPackMLState = 2 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000002; END_IF;")
    lines.append("IF iPackMLState = 3 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000004; END_IF;")
    lines.append("IF iPackMLState = 4 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000008; END_IF;")
    lines.append("IF iPackMLState = 5 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000010; END_IF;")
    lines.append("IF iPackMLState = 6 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000020; END_IF;")
    lines.append("IF iPackMLState = 7 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000040; END_IF;")
    lines.append("IF iPackMLState = 8 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000080; END_IF;")
    lines.append("IF iPackMLState = 9 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000100; END_IF;")
    lines.append("IF iPackMLState = 10 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000200; END_IF;")
    lines.append("IF iPackMLState = 11 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000400; END_IF;")
    lines.append("IF iPackMLState = 12 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00000800; END_IF;")
    lines.append("IF iPackMLState = 13 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00001000; END_IF;")
    lines.append("IF iPackMLState = 14 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00002000; END_IF;")
    lines.append("IF iPackMLState = 15 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00004000; END_IF;")
    lines.append("IF iPackMLState = 16 THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#00008000; END_IF;")
    lines.append("udiStatusWord_PackML := udiStatusWord_PackML OR SHL(INT_TO_DWORD(iExecuteSubStep), 16);")
    lines.append("IF bTestCycleRunning THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#01000000; END_IF;")
    lines.append("IF bTestCyclePassed THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#02000000; END_IF;")
    lines.append("IF bTestCycleFailed THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#04000000; END_IF;")
    lines.append("IF bSafetyTripActive THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#08000000; END_IF;")
    lines.append("IF bGlobalAlarmActive THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#10000000; END_IF;")
    lines.append("IF bGlobalAlarmTrip THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#20000000; END_IF;")
    lines.append("IF bDynoInputDriveReady THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#40000000; END_IF;")
    lines.append("IF bDynoAxleDrivesReady THEN udiStatusWord_PackML := udiStatusWord_PackML OR 16#80000000; END_IF;")
    lines.append("")

    lines.append("(* --- Step 7.2: Bit-Pack ISA-18.2 Process Alarms (udiStatusWord_Alarms1) --- *)")
    lines.append("udiStatusWord_Alarms1 := 16#00000000;")
    for aid in range(1, 33):
        shift = aid - 1
        lines.append(f"IF arrAlmActive[{aid}] THEN udiStatusWord_Alarms1 := udiStatusWord_Alarms1 OR SHL(DWORD#1, {shift}); END_IF;")
    lines.append("")

    lines.append("(* --- Step 7.3: Bit-Pack Alarms 33..36 & Diagnostics (udiStatusWord_Alarms2) --- *)")
    lines.append("udiStatusWord_Alarms2 := 16#00000000;")
    for aid in range(33, 37):
        shift = aid - 33
        lines.append(f"IF arrAlmActive[{aid}] THEN udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(DWORD#1, {shift}); END_IF;")
    lines.append("udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(iActiveAlarmCount), 8);")
    lines.append("udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[1]), 16);")
    lines.append("udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[2]), 20);")
    lines.append("udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[3]), 24);")
    lines.append("udiStatusWord_Alarms2 := udiStatusWord_Alarms2 OR SHL(INT_TO_DWORD(arrTmrMode[4]), 28);")
    lines.append("")

    lines.append("(* --- Step 7.4: Bit-Pack ISO 13849-1 Safety Channel Status (udiStatusWord_Safety) --- *)")
    lines.append("udiStatusWord_Safety := 16#00000000;")
    lines.append("IF bSafeFaultEStop THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000001; END_IF;")
    lines.append("IF bSafeFaultDoor THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000002; END_IF;")
    lines.append("IF bSafeFaultCurtain THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000004; END_IF;")
    lines.append("IF bSafeFaultSTO THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000008; END_IF;")
    lines.append("IF bSafeFaultBurstShield THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000010; END_IF;")
    lines.append("IF bSafeFaultDockLatch THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000020; END_IF;")
    lines.append("IF bSafeFaultOverSpeedWatchdog THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000040; END_IF;")
    lines.append("IF bSafetyTripActive THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000080; END_IF;")
    lines.append("IF bEStop_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000100; END_IF;")
    lines.append("IF bEStop_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000200; END_IF;")
    lines.append("IF bEnclosureDoorLocked_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000400; END_IF;")
    lines.append("IF bEnclosureDoorLocked_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00000800; END_IF;")
    lines.append("IF bLightCurtainClear_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00001000; END_IF;")
    lines.append("IF bLightCurtainClear_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00002000; END_IF;")
    lines.append("IF bDynoSTO_Active_ChA THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00004000; END_IF;")
    lines.append("IF bDynoSTO_Active_ChB THEN udiStatusWord_Safety := udiStatusWord_Safety OR 16#00008000; END_IF;")
    lines.append("")

    lines.append("(* --- Step 7.5: Bit-Pack NVH Order Pass/Fail Results (udiStatusWord_NVH_PassFail) --- *)")
    lines.append("udiStatusWord_NVH_PassFail := 16#00000000;")
    for oid in range(1, 19):
        shift = oid - 1
        lines.append(f"IF arrOrderPassed[{oid}] THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR SHL(DWORD#1, {shift}); END_IF;")
    lines.append("IF rCalculatedLeakRate_mbar_s <= 0.035 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00040000; END_IF;")
    lines.append("IF rCalculatedDragTorque_Nm <= 7.50 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00080000; END_IF;")
    lines.append("IF rLDV1_PeakCasingDeflection_um <= 12.0 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00100000; END_IF;")
    lines.append("IF rOverallAcousticSPL_dB <= 88.0 THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#00200000; END_IF;")
    lines.append("IF bTestCyclePassed THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#40000000; END_IF;")
    lines.append("IF bTestCycleFailed THEN udiStatusWord_NVH_PassFail := udiStatusWord_NVH_PassFail OR 16#80000000; END_IF;")
    lines.append("")

    lines.append("(* --- Step 7.6: Rolling 50-Unit Statistical Process Control (SPC) Cpk Engine --- *)")
    lines.append("IF (iPackMLState = 16) AND NOT bPrevTestCompleteEdge THEN")
    lines.append("    (* Test Cycle Completed: Push Key Quality Metrics into 50-Sample FIFO Buffers *)")
    lines.append("    arrSpcGMF1[iSpcWriteIdx]       := arrOrderAmp_PeakHold[8];  (* Planetary GMF1 Vibration [m/s2] *)")
    lines.append("    arrSpcPWM[iSpcWriteIdx]        := arrOrderAmp_PeakHold[18]; (* Inverter PWM Noise Peak [dB] *)")
    lines.append("    arrSpcGhost[iSpcWriteIdx]      := arrOrderAmp_PeakHold[12]; (* Planetary Ghost Order 1 [m/s2] *)")
    lines.append("    arrSpcDragTorque[iSpcWriteIdx] := rCalculatedDragTorque_Nm; (* Mechanical Parasitic Drag [Nm] *)")
    lines.append("    arrSpcLeakDecay[iSpcWriteIdx]  := rCalculatedLeakRate_mbar_s; (* Dry Air Leak Decay Rate [mbar/s] *)")
    lines.append("")
    lines.append("    iSpcWriteIdx := iSpcWriteIdx + 1;")
    lines.append("    IF iSpcWriteIdx > 50 THEN")
    lines.append("        iSpcWriteIdx := 1; (* Wrap FIFO ring buffer pointer *)")
    lines.append("    END_IF;")
    lines.append("")

    spc_params = [
        ("GMF1", "arrSpcGMF1", "rSpcMeanGMF1", "rSpcStdGMF1", "rCpk_PlanetaryGMF1", "0.0", "5.80", "m/s2"),
        ("PWM", "arrSpcPWM", "rSpcMeanPWM", "rSpcStdPWM", "rCpk_InverterPWM", "0.0", "86.5", "dB"),
        ("Ghost", "arrSpcGhost", "rSpcMeanGhost", "rSpcStdGhost", "rCpk_GhostOrder", "0.0", "2.10", "m/s2"),
        ("Drag", "arrSpcDragTorque", "rSpcMeanDrag", "rSpcStdDrag", "rCpk_DragFriction", "1.50", "7.50", "Nm"),
        ("Leak", "arrSpcLeakDecay", "rSpcMeanLeak", "rSpcStdLeak", "rCpk_LeakDecayRate", "0.0", "0.035", "mbar/s")
    ]

    for tag, arr, meanVar, stdVar, cpkVar, lsl, usl, unit in spc_params:
        lines.append(f"    (* ------------------------------------------------------------------------ *)")
        lines.append(f"    (* SPC Cpk Calculation for {tag} [{unit}] (LSL = {lsl}, USL = {usl}) *)")
        lines.append(f"    (* ------------------------------------------------------------------------ *)")
        lines.append(f"    rTmp1 := 0.0;")
        lines.append(f"    FOR idxA := 1 TO 50 DO")
        lines.append(f"        rTmp1 := rTmp1 + {arr}[idxA];")
        lines.append(f"    END_FOR;")
        lines.append(f"    {meanVar} := rTmp1 / 50.0; (* 50-sample arithmetic mean *)")
        lines.append(f"    rTmp2 := 0.0;")
        lines.append(f"    FOR idxA := 1 TO 50 DO")
        lines.append(f"        rTmp3 := {arr}[idxA] - {meanVar};")
        lines.append(f"        rTmp2 := rTmp2 + (rTmp3 * rTmp3);")
        lines.append(f"    END_FOR;")
        lines.append(f"    rTmpSqrtIn := rTmp2 / 49.0; (* Sample variance s^2 *)")
        lines.append(f"    IF rTmpSqrtIn > 0.000001 THEN")
        lines.append(f"        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);")
        lines.append(f"        FOR idxA := 1 TO 6 DO")
        lines.append(f"            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
        lines.append(f"        END_FOR;")
        lines.append(f"        {stdVar} := rTmpSqrtOut; (* Standard deviation *)")
        lines.append(f"    ELSE")
        lines.append(f"        {stdVar} := 0.001;")
        lines.append(f"    END_IF;")
        lines.append(f"    rTmp4 := ({usl} - {meanVar}) / (3.0 * {stdVar}); (* Cpu *)")
        lines.append(f"    rTmp5 := ({meanVar} - {lsl}) / (3.0 * {stdVar}); (* Cpl *)")
        lines.append(f"    IF rTmp4 < rTmp5 THEN")
        lines.append(f"        {cpkVar} := rTmp4;")
        lines.append(f"    ELSE")
        lines.append(f"        {cpkVar} := rTmp5;")
        lines.append(f"    END_IF;")
        lines.append("")

    lines.append("END_IF;")
    lines.append("bPrevTestCompleteEdge := (iPackMLState = 16);")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_p8_telemetry()
    print(f"Generated p8_telemetry: {len(content):,} characters")
