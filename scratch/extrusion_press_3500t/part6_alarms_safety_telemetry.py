# part6_alarms_safety_telemetry.py
"""
Generates Part 6 of FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam:
- Phase 5: 24-Tag ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix
- Phase 6: ISO 13849-1 Category 4 / PL e Dual-Channel Safety Interlocks
- Phase 7: Rolling 50-Billet SPC Cpk Statistical Calculations & 6x 32-Bit Telemetry Words
- Closing END_FUNCTION_BLOCK
"""

def build_part6() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 5: 24-TAG ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX               *)")
    a("(* ============================================================================ *)")
    a("iSts_ActiveAlarmCount := 0;")
    a("bSts_AnyCriticalAlarm := FALSE;")
    a("")

    alarm_defs = [
        ("ALM01_MainPress_HH", "HI", "rVal_MainPressVoted_bar"),
        ("ALM02_MainPress_H", "HI", "rVal_MainPressVoted_bar"),
        ("ALM03_ExitTemp_HH", "HI", "rVal_ExitTempVoted_degC"),
        ("ALM04_ExitTemp_H", "HI", "rVal_ExitTempVoted_degC"),
        ("ALM05_ExitTemp_L", "LO", "rVal_ExitTempVoted_degC"),
        ("ALM06_ExitTemp_LL", "LO", "rVal_ExitTempVoted_degC"),
        ("ALM07_ContZ1Temp_H", "HI", "rContZ1Temp_degC"),
        ("ALM08_ContZ1Temp_L", "LO", "rContZ1Temp_degC"),
        ("ALM09_ContZ2Temp_H", "HI", "rContZ2Temp_degC"),
        ("ALM10_ContZ3Temp_H", "HI", "rContZ3Temp_degC"),
        ("ALM11_ContZ4Temp_HH", "HI", "rT4_ContZ4_Voted"),
        ("ALM12_ContZ4Temp_LL", "LO", "rT4_ContZ4_Voted"),
        ("ALM13_OilTemp_HH", "HI", "rT6_OilTemp_Voted"),
        ("ALM14_OilTemp_H", "HI", "rT6_OilTemp_Voted"),
        ("ALM15_N2HeaderPress_L", "LO", "rN2SupplyPress_bar"),
        ("ALM16_AmbientO2_LL", "LO", "rAmbientO2_pct"),
        ("ALM17_ContSealPress_L", "LO", "rContSealPress_bar"),
        ("ALM18_PyroEmissQual_L", "LO", "rPyroEmissivityQual_pct"),
        ("ALM19_RamSpeedDev_H", "HI", "ABS(rSP_RamSpeedBase_mm_s - rVal_RamSpeedEst_mm_s)"),
        ("ALM20_PullerSyncErr_H", "HI", "ABS(rOut_PullerSpeedRef_m_min - rPullerSpeed_m_min)"),
        ("ALM21_DieBolsterTemp_HH", "HI", "rDieBolsterTemp_degC"),
        ("ALM22_TMR_Discrepancy", "BOOL_TMR", ""),
        ("ALM23_MPC_SolverBound", "BOOL_MPC", ""),
        ("ALM24_DecompTimeout", "HI", "rSIF_DecompElapsed_ms"),
    ]

    for tag, mode, pv_expr in alarm_defs:
        a(f"(* --- ISA-18.2 Tag: {tag} --- *)")
        if mode == "HI":
            a(f"IF NOT b{tag}_Active THEN")
            a(f"    b{tag}_Raw := ({pv_expr}) >= r{tag}_Trip;")
            a(f"ELSE")
            a(f"    b{tag}_Raw := ({pv_expr}) > (r{tag}_Trip - r{tag}_Deadband);")
            a(f"END_IF;")
        elif mode == "LO":
            a(f"IF NOT b{tag}_Active THEN")
            a(f"    b{tag}_Raw := ({pv_expr}) <= r{tag}_Trip;")
            a(f"ELSE")
            a(f"    b{tag}_Raw := ({pv_expr}) < (r{tag}_Trip + r{tag}_Deadband);")
            a(f"END_IF;")
        elif mode == "BOOL_TMR":
            a(f"b{tag}_Raw := bT1_RamPos_Degraded_1oo2 OR bT2_MainPress_Degraded_1oo2 OR bT3_ExitPyro_Degraded_1oo2 OR bT4_ContZ4_Degraded_1oo2 OR bT5_N2Flow_Degraded_1oo2 OR bT6_OilTemp_Degraded_1oo2;")
        elif mode == "BOOL_MPC":
            a(f"b{tag}_Raw := NOT bMPC_Feasible;")

        a(f"IF b{tag}_Raw THEN")
        a(f"    r{tag}_Timer_ms := r{tag}_Timer_ms + rParam_SampleTime_ms;")
        a(f"    IF r{tag}_Timer_ms >= r{tag}_Debounce THEN")
        a(f"        IF NOT b{tag}_Active THEN")
        a(f"            b{tag}_Acked := FALSE;")
        a(f"        END_IF;")
        a(f"        b{tag}_Active := TRUE;")
        a(f"        b{tag}_Latched := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tag}_Timer_ms := 0.0;")
        a(f"    b{tag}_Active := FALSE;")
        a(f"END_IF;")
        a(f"IF bCmd_AlarmAckAll THEN")
        a(f"    b{tag}_Acked := TRUE;")
        a(f"    IF NOT b{tag}_Active THEN")
        a(f"        b{tag}_Latched := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF b{tag}_Active THEN")
        a(f"    iSts_ActiveAlarmCount := iSts_ActiveAlarmCount + 1;")
        a(f"    IF i{tag}_Priority = 1 THEN")
        a(f"        bSts_AnyCriticalAlarm := TRUE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* ============================================================================ *)")
    a("(* PHASE 6: ISO 13849-1 CATEGORY 4 / PL e DUAL-CHANNEL SAFETY INTERLOCKS (SIF)  *)")
    a("(* ============================================================================ *)")
    sif_pairs = [
        ("SIF1_EStop", "bSIF_EStop_Ch1", "bSIF_EStop_Ch2"),
        ("SIF2_LightCurtain", "bSIF_LightCurtain_Ch1", "bSIF_LightCurtain_Ch2"),
        ("SIF3_EnclosureGate", "bSIF_EnclosureGate_Ch1", "bSIF_EnclosureGate_Ch2"),
        ("SIF4_DieSlideLock", "bSIF_DieSlideLock_Ch1", "bSIF_DieSlideLock_Ch2"),
        ("SIF5_PreFillDecomp", "bSIF_PreFillClosed_Ch1", "bSIF_PreFillClosed_Ch2"),
    ]
    for sname, c1, c2 in sif_pairs:
        a(f"(* --- Cat 4 PL e Dual-Channel Check: {sname} --- *)")
        a(f"IF {c1} <> {c2} THEN")
        a(f"    r{sname}_DiscTmr_ms := r{sname}_DiscTmr_ms + rParam_SampleTime_ms;")
        a(f"    IF r{sname}_DiscTmr_ms >= 50.0 THEN")
        a(f"        b{sname}_DiscFault := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{sname}_DiscTmr_ms := 0.0;")
        a(f"    IF bSIF_ResetSafety THEN")
        a(f"        b{sname}_DiscFault := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"b{sname}_OK := {c1} AND {c2} AND (NOT b{sname}_DiscFault);")
        a("")

    a("(* --- SIF6: Main Hydraulic Pump Contactor External Device Monitoring (EDM) --- *)")
    a("IF bSIF_PumpContactorEDM_Ch1 <> bSIF_PumpContactorEDM_Ch2 THEN")
    a("    rSIF6_PumpEDM_DiscTmr_ms := rSIF6_PumpEDM_DiscTmr_ms + rParam_SampleTime_ms;")
    a("    IF rSIF6_PumpEDM_DiscTmr_ms >= 50.0 THEN")
    a("        bSIF6_PumpEDM_DiscFault := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rSIF6_PumpEDM_DiscTmr_ms := 0.0;")
    a("    IF bSIF_ResetSafety THEN")
    a("        bSIF6_PumpEDM_DiscFault := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("bSIF6_PumpEDM_OK := NOT bSIF6_PumpEDM_DiscFault;")
    a("")

    a("(* --- Pre-Fill Decompression Pressure Decay Proof (< 8.0 bar) --- *)")
    a("IF (iPackML_State = 8) OR (iPackML_State = 1) OR (iExec_SubState = 80) THEN")
    a("    IF rVal_MainPressVoted_bar > 8.0 THEN")
    a("        rSIF_DecompElapsed_ms := rSIF_DecompElapsed_ms + rParam_SampleTime_ms;")
    a("    ELSE")
    a("        rSIF_DecompElapsed_ms := 0.0;")
    a("    END_IF;")
    a("ELSE")
    a("    rSIF_DecompElapsed_ms := 0.0;")
    a("END_IF;")
    a("bSIF_DecompProvenSafe := (rVal_MainPressVoted_bar <= 8.0) AND (rPreFillPilotPress_bar <= 2.5);")
    a("")

    a("(* --- Master Cat 4 PL e Safety Latch & STO / Dump Valve Actuation --- *)")
    a("IF (NOT bSIF1_EStop_OK) OR (NOT bSIF2_LightCurtain_OK) OR (NOT bSIF3_EnclosureGate_OK) OR (NOT bSIF4_DieSlideLock_OK) OR (NOT bSIF6_PumpEDM_OK) OR bALM16_AmbientO2_LL_Active THEN")
    a("    bSIF_SafetyLatchTrip := TRUE;")
    a("ELSIF bSIF_ResetSafety AND bSIF1_EStop_OK AND bSIF2_LightCurtain_OK AND bSIF3_EnclosureGate_OK AND bSIF4_DieSlideLock_OK AND bSIF6_PumpEDM_OK AND (NOT bALM16_AmbientO2_LL_Active) THEN")
    a("    bSIF_SafetyLatchTrip := FALSE;")
    a("END_IF;")
    a("")
    a("bSIF_GlobalSafePermissive := NOT bSIF_SafetyLatchTrip;")
    a("bSts_SafetyHealthy := bSIF_GlobalSafePermissive;")
    a("bOut_SafeTorqueOff_En := bSIF_GlobalSafePermissive;")
    a("bOut_SafetyDumpValve_En := bSIF_GlobalSafePermissive;")
    a("")

    a("(* ============================================================================ *)")
    a("(* PHASE 7: ROLLING 50-BILLET SPC Cpk & 32-BIT BIT-PACKED TELEMETRY REGISTERS   *)")
    a("(* ============================================================================ *)")
    a("(* --- 7.1 Rolling 50-Billet Circular Buffer Capture & Cpk Computation --- *)")
    a("IF (iPackML_State = 16) AND (iPackML_PrevState <> 16) THEN")
    a("    arrSPC_ExitTemp_degC[iSPC_WritePtr] := rCycle_MeanExitTemp_degC;")
    a("    arrSPC_BreakPress_bar[iSPC_WritePtr] := rCycle_PeakBreakPress_bar;")
    a("    arrSPC_RamSpeed_mm_s[iSPC_WritePtr] := rCycle_MeanRamSpeed_mm_s;")
    a("    arrSPC_ButtLen_mm[iSPC_WritePtr] := rCycle_FinalButtLen_mm;")
    a("    iSPC_WritePtr := iSPC_WritePtr + 1;")
    a("    IF iSPC_WritePtr > 50 THEN iSPC_WritePtr := 1; END_IF;")
    a("    IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;")
    a("")
    a("    (* Compute Rolling Means Across 50-Billet Window *)")
    a("    rSPC_ExitTemp_Mean := 0.0;")
    a("    rSPC_BreakPress_Mean := 0.0;")
    a("    rSPC_RamSpeed_Mean := 0.0;")
    a("    rSPC_ButtLen_Mean := 0.0;")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        rSPC_ExitTemp_Mean := rSPC_ExitTemp_Mean + arrSPC_ExitTemp_degC[iIdx];")
    a("        rSPC_BreakPress_Mean := rSPC_BreakPress_Mean + arrSPC_BreakPress_bar[iIdx];")
    a("        rSPC_RamSpeed_Mean := rSPC_RamSpeed_Mean + arrSPC_RamSpeed_mm_s[iIdx];")
    a("        rSPC_ButtLen_Mean := rSPC_ButtLen_Mean + arrSPC_ButtLen_mm[iIdx];")
    a("    END_FOR;")
    a("    rSPC_ExitTemp_Mean := rSPC_ExitTemp_Mean / 50.0;")
    a("    rSPC_BreakPress_Mean := rSPC_BreakPress_Mean / 50.0;")
    a("    rSPC_RamSpeed_Mean := rSPC_RamSpeed_Mean / 50.0;")
    a("    rSPC_ButtLen_Mean := rSPC_ButtLen_Mean / 50.0;")
    a("")
    a("    (* Compute Sample Standard Deviations & Process Capability Indices Cpk *)")
    a("    rSPC_ExitTemp_Sigma := 0.0;")
    a("    rSPC_BreakPress_Sigma := 0.0;")
    a("    rSPC_RamSpeed_Sigma := 0.0;")
    a("    rSPC_ButtLen_Sigma := 0.0;")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        rSPC_ExitTemp_Sigma := rSPC_ExitTemp_Sigma + (arrSPC_ExitTemp_degC[iIdx] - rSPC_ExitTemp_Mean) * (arrSPC_ExitTemp_degC[iIdx] - rSPC_ExitTemp_Mean);")
    a("        rSPC_BreakPress_Sigma := rSPC_BreakPress_Sigma + (arrSPC_BreakPress_bar[iIdx] - rSPC_BreakPress_Mean) * (arrSPC_BreakPress_bar[iIdx] - rSPC_BreakPress_Mean);")
    a("        rSPC_RamSpeed_Sigma := rSPC_RamSpeed_Sigma + (arrSPC_RamSpeed_mm_s[iIdx] - rSPC_RamSpeed_Mean) * (arrSPC_RamSpeed_mm_s[iIdx] - rSPC_RamSpeed_Mean);")
    a("        rSPC_ButtLen_Sigma := rSPC_ButtLen_Sigma + (arrSPC_ButtLen_mm[iIdx] - rSPC_ButtLen_Mean) * (arrSPC_ButtLen_mm[iIdx] - rSPC_ButtLen_Mean);")
    a("    END_FOR;")
    a("    rSPC_ExitTemp_Sigma := SQRT(MAX(rSPC_ExitTemp_Sigma / 49.0, 0.0001));")
    a("    rSPC_BreakPress_Sigma := SQRT(MAX(rSPC_BreakPress_Sigma / 49.0, 0.0001));")
    a("    rSPC_RamSpeed_Sigma := SQRT(MAX(rSPC_RamSpeed_Sigma / 49.0, 0.0001));")
    a("    rSPC_ButtLen_Sigma := SQRT(MAX(rSPC_ButtLen_Sigma / 49.0, 0.0001));")
    a("")
    a("    rSts_SPC_ExitTemp_Cpk := MIN((rSPC_ExitTemp_USL - rSPC_ExitTemp_Mean) / (3.0 * rSPC_ExitTemp_Sigma), (rSPC_ExitTemp_Mean - rSPC_ExitTemp_LSL) / (3.0 * rSPC_ExitTemp_Sigma));")
    a("    rSts_SPC_BreakPress_Cpk := MIN((rSPC_BreakPress_USL - rSPC_BreakPress_Mean) / (3.0 * rSPC_BreakPress_Sigma), (rSPC_BreakPress_Mean - rSPC_BreakPress_LSL) / (3.0 * rSPC_BreakPress_Sigma));")
    a("END_IF;")
    a("")

    a("(* --- 7.2 32-Bit Packed Industrial Telemetry Registers --- *)")
    a("dwTelemetry_StatusWord := 16#00000000;")
    a("IF bInitialized THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000001; END_IF;")
    a("IF bSts_SafetyHealthy THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000002; END_IF;")
    a("IF iPackML_State = 6 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000004; END_IF;")
    a("IF iPackML_State = 4 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000008; END_IF;")
    a("IF iPackML_State = 2 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000010; END_IF;")
    a("IF iPackML_State = 9 THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000020; END_IF;")
    a("IF bMode_IsothermalMPC THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000040; END_IF;")
    a("IF bMode_DryCycleTest THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000080; END_IF;")
    a("IF bOut_ContainerSealCmd THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000100; END_IF;")
    a("IF bOut_PreFillMainOpen THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000200; END_IF;")
    a("IF bOut_ButtShearCmd THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000400; END_IF;")
    a("IF bSIF_DecompProvenSafe THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00000800; END_IF;")
    a("IF bSts_AnyCriticalAlarm THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00001000; END_IF;")
    a("IF bMPC_Feasible THEN dwTelemetry_StatusWord := dwTelemetry_StatusWord OR 16#00002000; END_IF;")
    a("")

    a("dwTelemetry_AlarmWord := 16#00000000;")
    for bit_idx, (tag, _, _) in enumerate(alarm_defs):
        mask = f"16#{(1 << bit_idx):08X}"
        a(f"IF b{tag}_Active THEN dwTelemetry_AlarmWord := dwTelemetry_AlarmWord OR {mask}; END_IF;")
    a("")

    a("dwTelemetry_SafetyWord := 16#00000000;")
    a("IF bSIF1_EStop_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000001; END_IF;")
    a("IF bSIF2_LightCurtain_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000002; END_IF;")
    a("IF bSIF3_EnclosureGate_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000004; END_IF;")
    a("IF bSIF4_DieSlideLock_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000008; END_IF;")
    a("IF bSIF5_PreFillDecomp_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000010; END_IF;")
    a("IF bSIF6_PumpEDM_OK THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000020; END_IF;")
    a("IF bSIF1_EStop_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000100; END_IF;")
    a("IF bSIF2_LightCurtain_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000200; END_IF;")
    a("IF bSIF3_EnclosureGate_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000400; END_IF;")
    a("IF bSIF4_DieSlideLock_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00000800; END_IF;")
    a("IF bSIF5_PreFillDecomp_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00001000; END_IF;")
    a("IF bSIF6_PumpEDM_DiscFault THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00002000; END_IF;")
    a("IF bSIF_SafetyLatchTrip THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00010000; END_IF;")
    a("IF bOut_SafeTorqueOff_En THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00020000; END_IF;")
    a("IF bOut_SafetyDumpValve_En THEN dwTelemetry_SafetyWord := dwTelemetry_SafetyWord OR 16#00040000; END_IF;")
    a("")

    a("dwTelemetry_TMRDiagWord := 16#00000000;")
    tmr_names = ["T1_RamPos", "T2_MainPress", "T3_ExitPyro", "T4_ContZ4", "T5_N2Flow", "T6_OilTemp"]
    for idx, tname in enumerate(tmr_names):
        base = idx * 4
        a(f"IF b{tname}_ChA_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#{(1 << base):08X}; END_IF;")
        a(f"IF b{tname}_ChB_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#{(1 << (base+1)):08X}; END_IF;")
        a(f"IF b{tname}_ChC_Fault THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#{(1 << (base+2)):08X}; END_IF;")
        a(f"IF b{tname}_TotalLoss_0oo3 THEN dwTelemetry_TMRDiagWord := dwTelemetry_TMRDiagWord OR 16#{(1 << (base+3)):08X}; END_IF;")
    a("")

    a("dwTelemetry_ThermalWord := 16#00000000;")
    a("IF rOut_ContZ1HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000001; END_IF;")
    a("IF rOut_ContZ2HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000002; END_IF;")
    a("IF rOut_ContZ3HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000004; END_IF;")
    a("IF rOut_ContZ4HeatPower_pct > 5.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000008; END_IF;")
    a("IF rOut_N2DieCoolingValve_pct > 2.0 THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000010; END_IF;")
    a("IF rVal_ExitTempVoted_degC > (rSP_ExitTemp_degC + 3.0) THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000020; END_IF;")
    a("IF rVal_ExitTempVoted_degC < (rSP_ExitTemp_degC - 3.0) THEN dwTelemetry_ThermalWord := dwTelemetry_ThermalWord OR 16#00000040; END_IF;")
    a("")

    a("dwTelemetry_HydraulicWord := 16#00000000;")
    a("IF rOut_MainRamValve_pct > 1.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000001; END_IF;")
    a("IF rOut_MainRamValve_pct < -1.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000002; END_IF;")
    a("IF rVal_MainPressVoted_bar >= 280.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000004; END_IF;")
    a("IF rOut_PreFillDecomp_pct > 10.0 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000008; END_IF;")
    a("IF iExec_SubState = 60 THEN dwTelemetry_HydraulicWord := dwTelemetry_HydraulicWord OR 16#00000010; END_IF;")
    a("")
    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part6()
    print(f"Part 6 generated: {len(txt):,} chars, {len(txt.splitlines())} lines")
