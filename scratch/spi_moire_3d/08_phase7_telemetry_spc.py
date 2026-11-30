"""Generates Phase 7: Rolling 50-Panel SPC (Cp, Cpk, Western Electric Rules) & 32-Bit Telemetry Registers."""

from spec import ISA_ALARMS

def generate() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 7: ROLLING 50-PANEL STATISTICAL PROCESS CONTROL (Cp, Cpk, WESTERN ELECTRIC RULES) & 32-BIT BIT-PACKED TELEMETRY *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Update circular 50-panel SPC buffers on rising edge of board inspection completion *)")
    lines.append("IF (bL1_InspectionDone OR bL2_InspectionDone) AND NOT bSPC_TriggerPrev THEN")
    lines.append("    arSPC_VolBuf_50[iSPC_WriteIdx] := rEst_PasteMeanVol_pct;")
    lines.append("    arSPC_HgtBuf_50[iSPC_WriteIdx] := rEst_PasteMeanHgt_um;")
    lines.append("    arSPC_OffXBuf_50[iSPC_WriteIdx] := rEst_PasteMeanOffX_um;")
    lines.append("    arSPC_OffYBuf_50[iSPC_WriteIdx] := rEst_PasteMeanOffY_um;")
    lines.append("    iSPC_WriteIdx := (iSPC_WriteIdx + 1) MOD 50;")
    lines.append("    IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;")
    lines.append("END_IF;")
    lines.append("bSPC_TriggerPrev := bL1_InspectionDone OR bL2_InspectionDone;")
    lines.append("")
    lines.append("(* Compute 50-Panel Mean & Sample Standard Deviation for Volume [%] and Height [um] *)")
    lines.append("rTmpSum := 0.0; rTmpVal := 0.0;")
    lines.append("FOR iLoopIdx := 0 TO 49 DO")
    lines.append("    rTmpSum := rTmpSum + arSPC_VolBuf_50[iLoopIdx];")
    lines.append("    rTmpVal := rTmpVal + arSPC_HgtBuf_50[iLoopIdx];")
    lines.append("END_FOR;")
    lines.append("rSPC_MeanVol_50_pct := rTmpSum / 50.0;")
    lines.append("rSPC_MeanHgt_50_um := rTmpVal / 50.0;")
    lines.append("")
    lines.append("rTmpSum := 0.0; rTmpVal := 0.0;")
    lines.append("FOR iLoopIdx := 0 TO 49 DO")
    lines.append("    rTmpSum := rTmpSum + ((arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct) * (arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct));")
    lines.append("    rTmpVal := rTmpVal + ((arSPC_HgtBuf_50[iLoopIdx] - rSPC_MeanHgt_50_um) * (arSPC_HgtBuf_50[iLoopIdx] - rSPC_MeanHgt_50_um));")
    lines.append("END_FOR;")
    lines.append("rSPC_StdVol_50_pct := SQRT(rTmpSum / 49.0);")
    lines.append("rSPC_StdHgt_50_um := SQRT(rTmpVal / 49.0);")
    lines.append("IF rSPC_StdVol_50_pct < 0.25 THEN rSPC_StdVol_50_pct := 0.25; END_IF;")
    lines.append("IF rSPC_StdHgt_50_um < 0.50 THEN rSPC_StdHgt_50_um := 0.50; END_IF;")
    lines.append("")
    lines.append("(* Compute Cp and Cpk Capability Indices *)")
    lines.append("rSPC_Cp_Volume := (rSPC_Vol_USL_pct - rSPC_Vol_LSL_pct) / (6.0 * rSPC_StdVol_50_pct);")
    lines.append("rTmpSum := (rSPC_Vol_USL_pct - rSPC_MeanVol_50_pct) / (3.0 * rSPC_StdVol_50_pct);")
    lines.append("rTmpVal := (rSPC_MeanVol_50_pct - rSPC_Vol_LSL_pct) / (3.0 * rSPC_StdVol_50_pct);")
    lines.append("IF rTmpSum < rTmpVal THEN rSPC_Cpk_Volume := rTmpSum; ELSE rSPC_Cpk_Volume := rTmpVal; END_IF;")
    lines.append("")
    lines.append("rTmpSum := (rSPC_Hgt_USL_um - rSPC_MeanHgt_50_um) / (3.0 * rSPC_StdHgt_50_um);")
    lines.append("rTmpVal := (rSPC_MeanHgt_50_um - rSPC_Hgt_LSL_um) / (3.0 * rSPC_StdHgt_50_um);")
    lines.append("IF rTmpSum < rTmpVal THEN rSPC_Cpk_Height := rTmpSum; ELSE rSPC_Cpk_Height := rTmpVal; END_IF;")
    lines.append("")
    lines.append("(* Western Electric Rules 1, 2, 4 Evaluation over Rolling Window *)")
    lines.append("iSPC_Beyond3Sigma := 0; iSPC_ZoneA2of3 := 0; iSPC_RunSameSide8 := 0;")
    lines.append("FOR iLoopIdx := 0 TO 49 DO")
    lines.append("    IF ABS(arSPC_VolBuf_50[iLoopIdx] - rSPC_MeanVol_50_pct) > (3.0 * rSPC_StdVol_50_pct) THEN")
    lines.append("        iSPC_Beyond3Sigma := iSPC_Beyond3Sigma + 1;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("FOR iLoopIdx := 0 TO 2 DO")
    lines.append("    IF ABS(arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] - rSPC_MeanVol_50_pct) > (2.0 * rSPC_StdVol_50_pct) THEN")
    lines.append("        iSPC_ZoneA2of3 := iSPC_ZoneA2of3 + 1;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("FOR iLoopIdx := 0 TO 7 DO")
    lines.append("    IF arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] > rSPC_MeanVol_50_pct THEN")
    lines.append("        iSPC_RunSameSide8 := iSPC_RunSameSide8 + 1;")
    lines.append("    ELSIF arSPC_VolBuf_50[(iSPC_WriteIdx + 49 - iLoopIdx) MOD 50] < rSPC_MeanVol_50_pct THEN")
    lines.append("        iSPC_RunSameSide8 := iSPC_RunSameSide8 - 1;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("bSPC_OutOfControl := (iSPC_Beyond3Sigma > 0) OR (iSPC_ZoneA2of3 >= 2) OR (ABS(iSPC_RunSameSide8) >= 8);")
    lines.append("")

    # 32-bit Bit-Packed Telemetry Registers
    lines.append("(* --- 32-Bit Bit-Packed Industrial Telemetry Registers (dwStatusWord_0, dwStatusWord_1, dwAlarmWord_0/1, dwSafetyDiagWord) --- *)")
    lines.append("dwTmpWord := DWORD#0;")
    sw0_bits = [
        ("bEnable", "Bit 0: Master PLC enable"),
        ("bSystemReady", "Bit 1: Machine homed and ready"),
        ("bInspectionActive", "Bit 2: Active 3D Moire inspection"),
        ("bSafety_SafeStateActive", "Bit 3: Cat 4 PL e STO safe state active"),
        ("bSafety_STO_EnableCmd", "Bit 4: Servo drive STO enabled"),
        ("bSafety_GuardLockCmd", "Bit 5: Guard door solenoids locked"),
        ("bDryRunMode", "Bit 6: Dry-run kinematics mode"),
        ("bCalibMoireMode", "Bit 7: Golden artifact calibration mode"),
        ("(iActiveLane = 1)", "Bit 8: Lane 1 active under optical head"),
        ("(iActiveLane = 2)", "Bit 9: Lane 2 active under optical head"),
        ("bL1_BoardStopSensor", "Bit 10: Lane 1 board at datum stop"),
        ("bL2_BoardStopSensor", "Bit 11: Lane 2 board at datum stop"),
        ("bL1_ClampLockedFb", "Bit 12: Lane 1 clamp locked"),
        ("bL2_ClampLockedFb", "Bit 13: Lane 2 clamp locked"),
        ("bL1_BoardPass", "Bit 14: Lane 1 last board PASS"),
        ("bL2_BoardPass", "Bit 15: Lane 2 last board PASS"),
        ("bL1_UpstreamReq", "Bit 16: Lane 1 SMEMA upstream request"),
        ("bL2_UpstreamReq", "Bit 17: Lane 2 SMEMA upstream request"),
        ("bL1_BoardAvailableOut", "Bit 18: Lane 1 SMEMA downstream available"),
        ("bL2_BoardAvailableOut", "Bit 19: Lane 2 SMEMA downstream available"),
        ("(iFsm_State = 4)", "Bit 20: PackML EXECUTE active"),
        ("(iFsm_State = 2)", "Bit 21: PackML IDLE active"),
        ("(iFsm_State = 8)", "Bit 22: PackML HELD active"),
        ("(iFsm_State = 11)", "Bit 23: PackML SUSPENDED active"),
        ("(iFsm_State = 15)", "Bit 24: PackML ABORTED latched"),
        ("bTMR_ZRef_Degraded1oo2", "Bit 25: TMR Z-Ref 1oo2 degraded"),
        ("bTMR_Vac_Degraded1oo2", "Bit 26: TMR Vacuum 1oo2 degraded"),
        ("bTMR_DlpFlux_Degraded1oo2", "Bit 27: TMR DLP Flux 1oo2 degraded"),
        ("bTMR_ChamberTemp_Degraded1oo2", "Bit 28: TMR Chamber Temp 1oo2 degraded"),
        ("bTMR_ZRef_AllFailed", "Bit 29: TMR Z-Ref total triad loss"),
        ("bTMR_Vac_AllFailed", "Bit 30: TMR Vacuum total triad loss"),
        ("bSPC_OutOfControl", "Bit 31: Western Electric SPC violation"),
    ]
    for idx, (cond, bdesc) in enumerate(sw0_bits):
        lines.append(f"IF {cond} THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, {idx}); END_IF; (* {bdesc} *)")
    lines.append("dwStatusWord_0 := dwTmpWord;")
    lines.append("")

    lines.append("dwTmpWord := DWORD#0;")
    sw1_bits = [
        ("bPrinter_Online", "Bit 0: Upstream SMT screen printer online"),
        ("bPrinter_CorrValid", "Bit 1: Closed-loop printer correction valid"),
        ("bCmd_PrinterTriggerWipe", "Bit 2: Printer automatic stencil wipe requested"),
        ("bCmd_PrinterLineHold", "Bit 3: Printer consecutive defect line-hold"),
        ("bCmd_DlpTriggerSeq", "Bit 4: 4-way DLP strobe trigger active"),
        ("bCamera_FrameReady", "Bit 5: 25MP CoaXPress frame ready"),
        ("(iCamera_DroppedFrames > 0)", "Bit 6: CXP-12 dropped frame detected"),
        ("(rMoire_FringeContrast_pct >= 40.0)", "Bit 7: Moire fringe contrast healthy"),
        ("(rEst_PcbWarpMax_um <= 550.0)", "Bit 8: PCB warpage within dynamic Z-range"),
        ("(iDefect_BridgingCnt > 0)", "Bit 9: Solder bridging defect detected"),
        ("(iDefect_InsufficientCnt > 0)", "Bit 10: Insufficient paste defect detected"),
        ("(iDefect_ExcessCnt > 0)", "Bit 11: Excess paste defect detected"),
        ("(iDefect_MissingCnt > 0)", "Bit 12: Missing paste deposit detected"),
        ("(iDefect_ShiftCnt > 0)", "Bit 13: Print registration XY shift detected"),
        ("(rSPC_Cpk_Volume >= 1.33)", "Bit 14: Paste volume Cpk >= 1.33 capable"),
        ("(rSPC_Cpk_Height >= 1.33)", "Bit 15: Paste height Cpk >= 1.33 capable"),
    ]
    for idx, (cond, bdesc) in enumerate(sw1_bits):
        lines.append(f"IF {cond} THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, {idx}); END_IF; (* {bdesc} *)")
    lines.append("dwStatusWord_1 := dwTmpWord;")
    lines.append("")

    lines.append("(* Pack 24 ISA-18.2 Active Alarms into dwAlarmWord_0 [0..23] and Critical Flags into dwAlarmWord_1 *)")
    lines.append("dwTmpWord := DWORD#0;")
    for idx, (alm, desc, unit, prio, hh, h, l, ll, db, deb) in enumerate(ISA_ALARMS):
        lines.append(f"IF b{alm}_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, {idx}); END_IF;")
    lines.append("dwAlarmWord_0 := dwTmpWord;")
    lines.append("")
    lines.append("dwTmpWord := DWORD#0;")
    for idx, (alm, desc, unit, prio, hh, h, l, ll, db, deb) in enumerate(ISA_ALARMS):
        lines.append(f"IF (i{alm}_EffPrio = 1) AND b{alm}_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, {idx}); END_IF;")
    lines.append("dwAlarmWord_1 := dwTmpWord;")
    lines.append("")

    lines.append("(* Pack ISO 13849-1 Cat 4 PL e Safety Diagnostics into dwSafetyDiagWord *)")
    lines.append("dwTmpWord := DWORD#0;")
    saf_bits = [
        "bSif_EStop_Ok", "bSif_FrontGate_Ok", "bSif_RearGate_Ok", "bSif_LaserCover_Ok",
        "bSif_L1Curtain_Ok", "bSif_L2Curtain_Ok", "bSif_AllHealthy", "bSafety_STO_EnableCmd",
        "bSif_EStop_DiscFault", "bSif_FrontGate_DiscFault", "bSif_RearGate_DiscFault", "bSif_LaserCover_DiscFault",
        "bSif_L1Curtain_DiscFault", "bSif_L2Curtain_DiscFault", "bSif_EDM_Fault", "bSafety_InterlockTrip"
    ]
    for idx, var in enumerate(saf_bits):
        lines.append(f"IF {var} THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, {idx}); END_IF;")
    lines.append("dwSafetyDiagWord := dwTmpWord;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    out = generate()
    print(f"08_phase7 length: {len(out):,} chars")
