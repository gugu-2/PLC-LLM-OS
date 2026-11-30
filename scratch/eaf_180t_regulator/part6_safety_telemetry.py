"""Part 6: Phase 6 Category 4 PL e Safety Interlocks + Phase 7 32-Bit Telemetry & Rolling 50-Heat SPC Cpk Engine."""

def generate_part6() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("")
    a("(* --- 6.1: Dual-Channel Cross-Monitored E-Stop (ChA & ChB, 50 [ms] Discrepancy Window) --- *)")
    a("IF NOT bEStop_ChA_NC OR NOT bEStop_ChB_NC THEN")
    a("    bEStop_FaultLatch := TRUE;")
    a("END_IF;")
    a("IF bEStop_ChA_NC <> bEStop_ChB_NC THEN")
    a("    rEStop_DiscrepTimer_ms := rEStop_DiscrepTimer_ms + rScanTime_ms;")
    a("    IF rEStop_DiscrepTimer_ms >= 50.0 THEN")
    a("        rEStop_DiscrepTimer_ms := 50.0;")
    a("        bEStop_FaultLatch := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rEStop_DiscrepTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- 6.2: 140 MVA Transformer Buchholz Gas & 87T Differential Dual-Channel Cat 4 Protection --- *)")
    a("IF NOT bBuchholzGasTrip_ChA_NC OR NOT bBuchholzGasTrip_ChB_NC OR NOT bPressReliefTrip_NC THEN")
    a("    bBuchholz_TripLatch := TRUE;")
    a("END_IF;")
    a("IF bBuchholzGasTrip_ChA_NC <> bBuchholzGasTrip_ChB_NC THEN")
    a("    rBuchholz_DiscrepTimer_ms := rBuchholz_DiscrepTimer_ms + rScanTime_ms;")
    a("    IF rBuchholz_DiscrepTimer_ms >= 50.0 THEN")
    a("        bBuchholz_TripLatch := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rBuchholz_DiscrepTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("IF NOT bDiffProt87T_Trip_ChA_NC OR NOT bDiffProt87T_Trip_ChB_NC THEN")
    a("    bDiff87T_TripLatch := TRUE;")
    a("END_IF;")
    a("IF bDiffProt87T_Trip_ChA_NC <> bDiffProt87T_Trip_ChB_NC THEN")
    a("    rDiff87T_DiscrepTimer_ms := rDiff87T_DiscrepTimer_ms + rScanTime_ms;")
    a("    IF rDiff87T_DiscrepTimer_ms >= 50.0 THEN")
    a("        bDiff87T_TripLatch := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rDiff87T_DiscrepTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- 6.3: Catastrophic Water-Cooled Panel Leak Trip (Steam Explosion Prevention) --- *)")
    a("IF (rPanelLeakDiff_L_min >= 45.0) OR (rPanelCoolingFlow_L_min <= 9500.0) THEN")
    a("    bLeakCatastrophicLatch := TRUE;")
    a("END_IF;")
    a("")
    a("(* --- 6.4: External Device Monitoring (EDM) for 33 kV Breaker & Hydraulic Dump Valves --- *)")
    a("IF bPrimaryBreakerClosed_FB = bPrimaryBreakerEDM_NC THEN")
    a("    (* Mirror contact mismatch detected between main auxiliary and NC mirror *)")
    a("    rEDM_BreakerTimer_ms := rEDM_BreakerTimer_ms + rScanTime_ms;")
    a("    IF rEDM_BreakerTimer_ms >= 100.0 THEN")
    a("        bEDM_BreakerFaultLatch := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rEDM_BreakerTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("IF (bHydDumpValve_Cmd = bHydDumpValve_EDM_ChA) OR (bHydDumpValve_Cmd = bHydDumpValve_EDM_ChB) THEN")
    a("    (* NC feedback must oppose energized dump coil; persistent mismatch indicates welded/stuck spool *)")
    a("    rEDM_HydDumpTimer_ms := rEDM_HydDumpTimer_ms + rScanTime_ms;")
    a("    IF rEDM_HydDumpTimer_ms >= 150.0 THEN")
    a("        bEDM_HydDumpFaultLatch := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rEDM_HydDumpTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- 6.5: Safety Reset Handshake (Requires All Dual-Channel Inputs Restored Healthy) --- *)")
    a("IF bResetFaultsEdge THEN")
    a("    IF bEStop_ChA_NC AND bEStop_ChB_NC AND (rEStop_DiscrepTimer_ms = 0.0) THEN")
    a("        bEStop_FaultLatch := FALSE;")
    a("    END_IF;")
    a("    IF bBuchholzGasTrip_ChA_NC AND bBuchholzGasTrip_ChB_NC AND bPressReliefTrip_NC THEN")
    a("        bBuchholz_TripLatch := FALSE;")
    a("    END_IF;")
    a("    IF bDiffProt87T_Trip_ChA_NC AND bDiffProt87T_Trip_ChB_NC THEN")
    a("        bDiff87T_TripLatch := FALSE;")
    a("    END_IF;")
    a("    IF (rPanelLeakDiff_L_min < 15.0) AND (rPanelCoolingFlow_L_min > 12500.0) THEN")
    a("        bLeakCatastrophicLatch := FALSE;")
    a("    END_IF;")
    a("    IF bPrimaryBreakerClosed_FB <> bPrimaryBreakerEDM_NC THEN")
    a("        bEDM_BreakerFaultLatch := FALSE;")
    a("    END_IF;")
    a("    IF (bHydDumpValve_Cmd <> bHydDumpValve_EDM_ChA) AND (bHydDumpValve_Cmd <> bHydDumpValve_EDM_ChB) THEN")
    a("        bEDM_HydDumpFaultLatch := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("(* --- 6.6: Composite Category 4 PL e Safety Output Matrix --- *)")
    a("bSafetyInterlockHealthy := NOT bEStop_FaultLatch AND NOT bBuchholz_TripLatch AND NOT bDiff87T_TripLatch")
    a("                           AND NOT bLeakCatastrophicLatch AND NOT bEDM_BreakerFaultLatch AND NOT bEDM_HydDumpFaultLatch")
    a("                           AND bFurnaceRoofClosed_Safe AND bMastGantryClear_Safe")
    a("                           AND (abAlm_Active[4] = FALSE) AND (abAlm_Active[6] = FALSE) AND (abAlm_Active[7] = FALSE);")
    a("")
    a("bXfrmEmergencyTrip_Out := bEStop_FaultLatch OR bBuchholz_TripLatch OR bDiff87T_TripLatch OR bLeakCatastrophicLatch OR bEDM_BreakerFaultLatch;")
    a("bSafeTorqueOff_STO     := NOT bSafetyInterlockHealthy;")
    a("bHydDumpValve_Cmd      := bSafetyInterlockHealthy AND bHydProportionalEnable;")
    a("")
    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & ROLLING 50-HEAT SPC Cpk CAPABILITY ENGINE                          *)")
    a("(* ==================================================================================================================== *)")
    a("")
    a("(* --- 7.1: Accumulate Within-Heat Performance Metrics & Commit 50-Heat Ring Buffer on Tap-End Pulse --- *)")
    a("rHeatTotalTime_s := rHeatTotalTime_s + rDt_s;")
    a("IF (iPackML_State = 6) AND bPrimaryBreakerClosed_FB THEN")
    a("    rHeatPowerOnTime_s := rHeatPowerOnTime_s + rDt_s;")
    a("    rHeatImpSqSum_mOhm2 := rHeatImpSqSum_mOhm2 + ((rImpErrA_mOhm * rImpErrA_mOhm) + (rImpErrB_mOhm * rImpErrB_mOhm) + (rImpErrC_mOhm * rImpErrC_mOhm)) / 3.0;")
    a("    liHeatSampleCount := liHeatSampleCount + 1;")
    a("END_IF;")
    a("")
    a("IF bHeatCompletedEdge THEN")
    a("    arSPC_Energy_kWh_t[iSPC_WriteIdx] := rActualHeatEnergy_kWh / MAX(80.0, rScrapChargeWeight_t); (* [kWh/t] *)")
    a("    IF liHeatSampleCount > 0 THEN")
    a("        arSPC_ImpRMSE_mOhm[iSPC_WriteIdx] := SQRT(rHeatImpSqSum_mOhm2 / DINT_TO_REAL(liHeatSampleCount)); (* [mOhm] *)")
    a("    ELSE")
    a("        arSPC_ImpRMSE_mOhm[iSPC_WriteIdx] := 0.25;")
    a("    END_IF;")
    a("    IF rHeatTotalTime_s > 10.0 THEN")
    a("        arSPC_PowerOnPct[iSPC_WriteIdx] := 100.0 * (rHeatPowerOnTime_s / rHeatTotalTime_s); (* [%] *)")
    a("    ELSE")
    a("        arSPC_PowerOnPct[iSPC_WriteIdx] := 0.0;")
    a("    END_IF;")
    a("    arSPC_THD_Pct[iSPC_WriteIdx] := (rVoltTHD_A_pct + rVoltTHD_B_pct + rVoltTHD_C_pct) / 3.0; (* [%] *)")
    a("")
    a("    iSPC_WriteIdx := iSPC_WriteIdx + 1;")
    a("    IF iSPC_WriteIdx > 50 THEN")
    a("        iSPC_WriteIdx := 1;")
    a("    END_IF;")
    a("    IF iSPC_ValidCount < 50 THEN")
    a("        iSPC_ValidCount := iSPC_ValidCount + 1;")
    a("    END_IF;")
    a("    (* Reset Heat Accumulators for Next 180-Ton Heat *)")
    a("    rHeatImpSqSum_mOhm2 := 0.0;")
    a("    liHeatSampleCount := 0;")
    a("    rHeatPowerOnTime_s := 0.0;")
    a("    rHeatTotalTime_s := 0.0;")
    a("END_IF;")
    a("")
    a("(* Compute Rolling 50-Heat Mean, Standard Deviation & Cpk (USL_Energy = 410 [kWh/t], LSL_Energy = 320 [kWh/t], USL_Imp = 0.65 [mOhm]) *)")
    a("rSPC_MeanEnergy := 0.0;")
    a("rSPC_MeanImp    := 0.0;")
    a("FOR iIdx := 1 TO 50 DO")
    a("    rSPC_MeanEnergy := rSPC_MeanEnergy + arSPC_Energy_kWh_t[iIdx];")
    a("    rSPC_MeanImp    := rSPC_MeanImp    + arSPC_ImpRMSE_mOhm[iIdx];")
    a("END_FOR;")
    a("rSPC_MeanEnergy := rSPC_MeanEnergy / 50.0;")
    a("rSPC_MeanImp    := rSPC_MeanImp / 50.0;")
    a("rSPC_SpecificEnergy_kWh_t := rSPC_MeanEnergy;")
    a("")
    a("rSPC_StdEnergy := 0.0;")
    a("rSPC_StdImp    := 0.0;")
    a("FOR iIdx := 1 TO 50 DO")
    a("    rSPC_StdEnergy := rSPC_StdEnergy + ((arSPC_Energy_kWh_t[iIdx] - rSPC_MeanEnergy) * (arSPC_Energy_kWh_t[iIdx] - rSPC_MeanEnergy));")
    a("    rSPC_StdImp    := rSPC_StdImp    + ((arSPC_ImpRMSE_mOhm[iIdx] - rSPC_MeanImp) * (arSPC_ImpRMSE_mOhm[iIdx] - rSPC_MeanImp));")
    a("END_FOR;")
    a("rSPC_StdEnergy := SQRT(rSPC_StdEnergy / 49.0);")
    a("rSPC_StdImp    := SQRT(rSPC_StdImp / 49.0);")
    a("rSPC_Cpk_Energy := MIN((410.0 - rSPC_MeanEnergy) / MAX(0.5, 3.0 * rSPC_StdEnergy), (rSPC_MeanEnergy - 320.0) / MAX(0.5, 3.0 * rSPC_StdEnergy));")
    a("rSPC_Cpk_Impedance := (0.65 - rSPC_MeanImp) / MAX(0.02, 3.0 * rSPC_StdImp);")
    a("")
    a("(* --- 7.2: 6 x 32-Bit DWORD Bit-Packed Industrial Telemetry Registers --- *)")
    a("dwStatusWord_Main        := 16#00000000;")
    a("dwStatusWord_Safety      := 16#00000000;")
    a("dwStatusWord_TMR_Faults  := 16#00000000;")
    a("dwStatusWord_Alarms_Low  := 16#00000000;")
    a("dwStatusWord_Alarms_High := 16#00000000;")
    a("dwStatusWord_Diagnostics := 16#00000000;")
    a("")
    a("(* Register 1: dwStatusWord_Main (PackML, Modes, Actuators, OLTC) *)")
    main_bits = [
        ("bSysEnable", 0),
        ("bAutoModeReq", 1),
        ("bManualModeReq", 2),
        ("bPowerOnPermit", 3),
        ("bPrimaryBreakerClosed_FB", 4),
        ("bHydProportionalEnable", 5),
        ("bOLTC_AutoEnable", 6),
        ("bOLTC_InTransition", 7),
        ("bOLTC_StepRaiseCmd", 8),
        ("bOLTC_StepLowerCmd", 9),
        ("bOLTC_StepBlocked", 10),
        ("bScrapCaveInA_Detected", 11),
        ("bScrapCaveInB_Detected", 12),
        ("bScrapCaveInC_Detected", 13),
        ("bArcExtinctionA", 14),
        ("bArcExtinctionB", 15),
        ("bArcExtinctionC", 16),
        ("(iPackML_State = 2)", 17),
        ("(iPackML_State = 4)", 18),
        ("(iPackML_State = 6)", 19),
        ("(iPackML_State = 9)", 20),
        ("(iPackML_State = 11)", 21),
        ("(iPackML_State = 13)", 22),
        ("(iPackML_State = 17)", 23),
        ("(iMeltSubState = 1)", 24),
        ("(iMeltSubState = 2)", 25),
        ("(iMeltSubState = 3)", 26),
        ("(iMeltSubState = 4)", 27),
        ("bCriticalAlarmActive", 28),
        ("(rFoamySlagIndex_pct >= 50.0)", 29),
        ("(rTotalActivePower_MW >= 80.0)", 30),
        ("bSafetyInterlockHealthy", 31),
    ]
    for cond, bit in main_bits:
        mask = f"16#{1 << bit:08X}"
        a(f"IF {cond} THEN dwStatusWord_Main := dwStatusWord_Main OR {mask}; END_IF;")
    a("")
    a("(* Register 2: dwStatusWord_Safety (ISO 13849-1 Cat 4 PL e Hardware & Latches) *)")
    safety_bits = [
        ("bSafetyInterlockHealthy", 0),
        ("bSafeTorqueOff_STO", 1),
        ("bXfrmEmergencyTrip_Out", 2),
        ("bHydDumpValve_Cmd", 3),
        ("bEStop_ChA_NC", 4),
        ("bEStop_ChB_NC", 5),
        ("bEStop_FaultLatch", 6),
        ("bBuchholzGasTrip_ChA_NC", 7),
        ("bBuchholzGasTrip_ChB_NC", 8),
        ("bBuchholz_TripLatch", 9),
        ("bDiffProt87T_Trip_ChA_NC", 10),
        ("bDiffProt87T_Trip_ChB_NC", 11),
        ("bDiff87T_TripLatch", 12),
        ("bPressReliefTrip_NC", 13),
        ("bFurnaceRoofClosed_Safe", 14),
        ("bMastGantryClear_Safe", 15),
        ("bLeakCatastrophicLatch", 16),
        ("bEDM_BreakerFaultLatch", 17),
        ("bEDM_HydDumpFaultLatch", 18),
        ("bHydDumpValve_EDM_ChA", 19),
        ("bHydDumpValve_EDM_ChB", 20),
        ("bPrimaryBreakerEDM_NC", 21),
    ]
    for cond, bit in safety_bits:
        mask = f"16#{1 << bit:08X}"
        a(f"IF {cond} THEN dwStatusWord_Safety := dwStatusWord_Safety OR {mask}; END_IF;")
    a("")
    a("(* Register 3: dwStatusWord_TMR_Faults (Triads 1..12 Degradation & Pairwise Discrepancy) *)")
    for t in range(1, 13):
        b_deg = t - 1
        b_loss = 12 + (t - 1)
        a(f"IF aiTMR_HealthMode[{t}] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#{1 << b_deg:08X}; END_IF;")
        a(f"IF aiTMR_HealthMode[{t}] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#{1 << b_loss:08X}; END_IF;")
    a("")
    a("(* Register 4: dwStatusWord_Alarms_Low (ISA-18.2 Channels 01..32 Active Bitmask) *)")
    for ch in range(1, 33):
        mask = f"16#{1 << (ch - 1):08X}"
        a(f"IF abAlm_Active[{ch}] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR {mask}; END_IF;")
    a("")
    a("(* Register 5: dwStatusWord_Alarms_High (ISA-18.2 Channels 33..40 + Latched/Escalated Summary) *)")
    for ch in range(33, 41):
        mask = f"16#{1 << (ch - 33):08X}"
        a(f"IF abAlm_Active[{ch}] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR {mask}; END_IF;")
    a("IF bCriticalAlarmActive THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00010000; END_IF;")
    a("IF iHighestAlarmPriority = 2 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00020000; END_IF;")
    a("IF iHighestAlarmPriority = 3 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00040000; END_IF;")
    a("IF iHighestAlarmPriority = 4 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00080000; END_IF;")
    a("")
    a("(* Register 6: dwStatusWord_Diagnostics (MPC, FFT, Foamy Slag & SPC Capability Flags) *)")
    diag_bits = [
        ("(rMPC_CostValue < 50.0)", 0),
        ("(rMPC_CostValue >= 250.0)", 1),
        ("(rArcStabilityIdx_A >= 75.0)", 2),
        ("(rArcStabilityIdx_B >= 75.0)", 3),
        ("(rArcStabilityIdx_C >= 75.0)", 4),
        ("(rFoamySlagHeight_mm >= 250.0)", 5),
        ("(rSPC_Cpk_Energy >= 1.33)", 6),
        ("(rSPC_Cpk_Impedance >= 1.33)", 7),
        ("(iSPC_ValidCount >= 50)", 8),
        ("(rPowerFactor_Avg >= 0.80)", 9),
        ("(rPanelHeatLoad_MW <= 26.0)", 10),
        ("(rXfrmWindingHotSpot_degC <= 95.0)", 11),
    ]
    for cond, bit in diag_bits:
        mask = f"16#{1 << bit:08X}"
        a(f"IF {cond} THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR {mask}; END_IF;")
    a("")
    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)
