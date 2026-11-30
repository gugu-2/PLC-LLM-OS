"""Part 5: Phase 5 ANSI/ISA-18.2 40-Channel Multi-Tier Process Alarm Matrix with Hysteresis, Debounce & Escalation."""

def generate_part5() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & PRIORITY ESCALATION            *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 40 explicit industrial EAF alarms: (idx, tag, prio, cond_trip, cond_clear, on_ms, off_ms, desc)
    alarms = [
        (1,  "ALM01_CurrA_HH",       1, "rVotedCurrA_kA >= 102.0", "rVotedCurrA_kA <= 92.0", 80.0, 400.0, "Phase A Arc Overcurrent HH >= 102.0 [kA]"),
        (2,  "ALM02_CurrB_HH",       1, "rVotedCurrB_kA >= 102.0", "rVotedCurrB_kA <= 92.0", 80.0, 400.0, "Phase B Arc Overcurrent HH >= 102.0 [kA]"),
        (3,  "ALM03_CurrC_HH",       1, "rVotedCurrC_kA >= 102.0", "rVotedCurrC_kA <= 92.0", 80.0, 400.0, "Phase C Arc Overcurrent HH >= 102.0 [kA]"),
        (4,  "ALM04_XfrmWinding_HH", 1, "rXfrmWindingHotSpot_degC >= 115.0", "rXfrmWindingHotSpot_degC <= 105.0", 500.0, 1500.0, "140 MVA Transformer Winding Hot-Spot HH >= 115.0 [deg C]"),
        (5,  "ALM05_XfrmTopOil_HH",  1, "rXfrmTopOilTemp_degC >= 95.0", "rXfrmTopOilTemp_degC <= 88.0", 500.0, 1500.0, "140 MVA Transformer Top Oil Temp HH >= 95.0 [deg C]"),
        (6,  "ALM06_PanelLeak_HH",   1, "rPanelLeakDiff_L_min >= 25.0", "rPanelLeakDiff_L_min <= 10.0", 200.0, 1000.0, "Water-Cooled Panel Leak Differential HH >= 25.0 [L/min]"),
        (7,  "ALM07_PanelFlow_LL",   1, "rPanelCoolingFlow_L_min <= 11500.0", "rPanelCoolingFlow_L_min >= 12800.0", 250.0, 800.0, "Cooling Water Header Flow LL <= 11500.0 [L/min]"),
        (8,  "ALM08_HPUPress_LL",    1, "rHPU_HeaderPress_bar <= 135.0", "rHPU_HeaderPress_bar >= 155.0", 200.0, 800.0, "HPU Manifold Pressure LL <= 135.0 [bar]"),
        (9,  "ALM09_HPUTankLvl_LL",  1, "rHPU_TankLevel_pct <= 30.0", "rHPU_TankLevel_pct >= 40.0", 500.0, 1000.0, "HPU Reservoir Oil Level LL <= 30.0 [%]"),
        (10, "ALM10_XfrmMVA_HH",     1, "rTotalApparentPower_MVA >= 152.0", "rTotalApparentPower_MVA <= 142.0", 250.0, 800.0, "Transformer Apparent Power Overload HH >= 152.0 [MVA]"),

        (11, "ALM11_CurrA_H",        2, "rVotedCurrA_kA >= 86.0", "rVotedCurrA_kA <= 80.0", 150.0, 500.0, "Phase A Electrode Current H >= 86.0 [kA]"),
        (12, "ALM12_CurrB_H",        2, "rVotedCurrB_kA >= 86.0", "rVotedCurrB_kA <= 80.0", 150.0, 500.0, "Phase B Electrode Current H >= 86.0 [kA]"),
        (13, "ALM13_CurrC_H",        2, "rVotedCurrC_kA >= 86.0", "rVotedCurrC_kA <= 80.0", 150.0, 500.0, "Phase C Electrode Current H >= 86.0 [kA]"),
        (14, "ALM14_ImpDevA_H",      2, "ABS(rImpErrA_mOhm) >= 1.85", "ABS(rImpErrA_mOhm) <= 1.20", 400.0, 600.0, "Phase A Impedance Deviation H >= 1.85 [mOhm]"),
        (15, "ALM15_ImpDevB_H",      2, "ABS(rImpErrB_mOhm) >= 1.85", "ABS(rImpErrB_mOhm) <= 1.20", 400.0, 600.0, "Phase B Impedance Deviation H >= 1.85 [mOhm]"),
        (16, "ALM16_ImpDevC_H",      2, "ABS(rImpErrC_mOhm) >= 1.85", "ABS(rImpErrC_mOhm) <= 1.20", 400.0, 600.0, "Phase C Impedance Deviation H >= 1.85 [mOhm]"),
        (17, "ALM17_PanelDeltaT_H",  2, "MAX(rPanelZone1_DeltaT_degC, MAX(rPanelZone2_DeltaT_degC, rPanelZone3_DeltaT_degC)) >= 22.0", "MAX(rPanelZone1_DeltaT_degC, MAX(rPanelZone2_DeltaT_degC, rPanelZone3_DeltaT_degC)) <= 18.5", 500.0, 1000.0, "Sidewall Panel Differential Temp H >= 22.0 [deg C]"),
        (18, "ALM18_PanelOutT_H",    2, "rPanelMaxOutletTemp_degC >= 58.0", "rPanelMaxOutletTemp_degC <= 53.0", 500.0, 1000.0, "Panel Max Outlet Temp H >= 58.0 [deg C]"),
        (19, "ALM19_OLTC_OilT_H",    2, "rOLTC_DiverterTemp_degC >= 85.0", "rOLTC_DiverterTemp_degC <= 78.0", 1000.0, 2000.0, "OLTC Diverter Oil Temp H >= 85.0 [deg C]"),
        (20, "ALM20_HPU_OilTemp_H",  2, "rHPU_OilTemp_degC >= 65.0", "rHPU_OilTemp_degC <= 58.0", 1000.0, 2000.0, "Hydraulic Oil Temperature H >= 65.0 [deg C]"),
        (21, "ALM21_HydPress_L",     2, "MIN(rVotedPressA_bar, MIN(rVotedPressB_bar, rVotedPressC_bar)) <= 40.0", "MIN(rVotedPressA_bar, MIN(rVotedPressB_bar, rVotedPressC_bar)) >= 55.0", 200.0, 500.0, "Mast Cylinder Load Pressure L <= 40.0 [bar]"),
        (22, "ALM22_XfrmWinding_H",  2, "rXfrmWindingHotSpot_degC >= 100.0", "rXfrmWindingHotSpot_degC <= 93.0", 500.0, 1000.0, "Transformer Winding Hot-Spot H >= 100.0 [deg C]"),

        (23, "ALM23_CaveIn_A",       3, "bScrapCaveInA_Detected", "NOT bScrapCaveInA_Detected", 50.0, 600.0, "Phase A Scrap Cave-In Short-Circuit Detected [-]"),
        (24, "ALM24_CaveIn_B",       3, "bScrapCaveInB_Detected", "NOT bScrapCaveInB_Detected", 50.0, 600.0, "Phase B Scrap Cave-In Short-Circuit Detected [-]"),
        (25, "ALM25_CaveIn_C",       3, "bScrapCaveInC_Detected", "NOT bScrapCaveInC_Detected", 50.0, 600.0, "Phase C Scrap Cave-In Short-Circuit Detected [-]"),
        (26, "ALM26_ArcExtinct_A",   3, "bArcExtinctionA", "NOT bArcExtinctionA", 120.0, 400.0, "Phase A Open-Circuit Arc Extinction [-]"),
        (27, "ALM27_ArcExtinct_B",   3, "bArcExtinctionB", "NOT bArcExtinctionB", 120.0, 400.0, "Phase B Open-Circuit Arc Extinction [-]"),
        (28, "ALM28_ArcExtinct_C",   3, "bArcExtinctionC", "NOT bArcExtinctionC", 120.0, 400.0, "Phase C Open-Circuit Arc Extinction [-]"),
        (29, "ALM29_FoamySlag_L",    3, "(iMeltSubState = 3) AND (rFoamySlagIndex_pct <= 32.0)", "rFoamySlagIndex_pct >= 45.0", 1500.0, 2000.0, "Flat-Bath Foamy Slag Coverage Low <= 32.0 [%]"),
        (30, "ALM30_HarmTHD_H",      3, "MAX(rVoltTHD_A_pct, MAX(rVoltTHD_B_pct, rVoltTHD_C_pct)) >= 16.5", "MAX(rVoltTHD_A_pct, MAX(rVoltTHD_B_pct, rVoltTHD_C_pct)) <= 12.5", 400.0, 800.0, "Arc Voltage Harmonic THD High >= 16.5 [%]"),
        (31, "ALM31_DC_Offset_H",    3, "MAX(ABS(rArcDC_OffsetA_V), MAX(ABS(rArcDC_OffsetB_V), ABS(rArcDC_OffsetC_V))) >= 32.0", "MAX(ABS(rArcDC_OffsetA_V), MAX(ABS(rArcDC_OffsetB_V), ABS(rArcDC_OffsetC_V))) <= 22.0", 300.0, 600.0, "Asymmetric DC Arc Rectification Offset H >= 32.0 [V]"),
        (32, "ALM32_FilterDP_H",     3, "rHPU_FilterDeltaP_bar >= 3.2", "rHPU_FilterDeltaP_bar <= 2.4", 1000.0, 2000.0, "HPU Return Filter Delta-P Clogged >= 3.2 [bar]"),

        (33, "ALM33_TMR_Volt_Deg",   4, "(aiTMR_HealthMode[1] < 3) OR (aiTMR_HealthMode[2] < 3) OR (aiTMR_HealthMode[3] < 3)", "(aiTMR_HealthMode[1] = 3) AND (aiTMR_HealthMode[2] = 3) AND (aiTMR_HealthMode[3] = 3)", 150.0, 500.0, "Arc Voltage TMR Triad Degraded (<3oo3) [-]"),
        (34, "ALM34_TMR_Curr_Deg",   4, "(aiTMR_HealthMode[4] < 3) OR (aiTMR_HealthMode[5] < 3) OR (aiTMR_HealthMode[6] < 3)", "(aiTMR_HealthMode[4] = 3) AND (aiTMR_HealthMode[5] = 3) AND (aiTMR_HealthMode[6] = 3)", 150.0, 500.0, "Electrode Current TMR Triad Degraded (<3oo3) [-]"),
        (35, "ALM35_TMR_Pos_Deg",    4, "(aiTMR_HealthMode[7] < 3) OR (aiTMR_HealthMode[8] < 3) OR (aiTMR_HealthMode[9] < 3)", "(aiTMR_HealthMode[7] = 3) AND (aiTMR_HealthMode[8] = 3) AND (aiTMR_HealthMode[9] = 3)", 150.0, 500.0, "Mast LVDT TMR Triad Degraded (<3oo3) [-]"),
        (36, "ALM36_TMR_Press_Deg",  4, "(aiTMR_HealthMode[10] < 3) OR (aiTMR_HealthMode[11] < 3) OR (aiTMR_HealthMode[12] < 3)", "(aiTMR_HealthMode[10] = 3) AND (aiTMR_HealthMode[11] = 3) AND (aiTMR_HealthMode[12] = 3)", 150.0, 500.0, "Hydraulic Pressure TMR Triad Degraded (<3oo3) [-]"),
        (37, "ALM37_MastHighLim",    4, "(rVotedMastPosA_mm >= 5180.0) OR (rVotedMastPosB_mm >= 5180.0) OR (rVotedMastPosC_mm >= 5180.0)", "(rVotedMastPosA_mm <= 5100.0) AND (rVotedMastPosB_mm <= 5100.0) AND (rVotedMastPosC_mm <= 5100.0)", 100.0, 400.0, "Mast Upper Stroke Limit Approached >= 5180 [mm]"),
        (38, "ALM38_MastLowLim",     4, "(rVotedMastPosA_mm <= 85.0) OR (rVotedMastPosB_mm <= 85.0) OR (rVotedMastPosC_mm <= 85.0)", "(rVotedMastPosA_mm >= 140.0) AND (rVotedMastPosB_mm >= 140.0) AND (rVotedMastPosC_mm >= 140.0)", 100.0, 400.0, "Mast Lower Stroke Limit Approached <= 85 [mm]"),
        (39, "ALM39_GridBusVolt_OOR",4, "(rPrimaryBusVolt_kV < 30.5) OR (rPrimaryBusVolt_kV > 35.5)", "(rPrimaryBusVolt_kV >= 31.2) AND (rPrimaryBusVolt_kV <= 34.8)", 500.0, 1000.0, "33 kV Primary Bus Voltage Out-of-Range [kV]"),
        (40, "ALM40_ShellVib_H",     4, "rShellVibRMS_mm_s >= 14.5", "rShellVibRMS_mm_s <= 11.0", 400.0, 1000.0, "Furnace Upper Shell Vibration High >= 14.5 [mm/s]"),
    ]

    for idx, tag, prio, trip_c, clr_c, on_ms, off_ms, desc in alarms:
        a(f"(* --- ISA-18.2 CHANNEL {idx:02d} [{tag} | P{prio}]: {desc} --- *)")
        a(f"IF NOT abAlm_Shelved[{idx}] THEN")
        a(f"    IF {trip_c} THEN")
        a(f"        arAlm_OffTimer_ms[{idx}] := 0.0;")
        a(f"        arAlm_OnTimer_ms[{idx}] := arAlm_OnTimer_ms[{idx}] + rScanTime_ms;")
        a(f"        IF arAlm_OnTimer_ms[{idx}] >= {on_ms:.1f} THEN")
        a(f"            arAlm_OnTimer_ms[{idx}] := {on_ms:.1f};")
        a(f"            IF NOT abAlm_Active[{idx}] THEN")
        a(f"                abAlm_Active[{idx}] := TRUE;")
        a(f"                abAlm_Latched[{idx}] := TRUE;")
        a(f"                abAlm_Acked[{idx}] := FALSE;")
        a(f"                arAlm_EscTimer_s[{idx}] := 0.0;")
        a(f"                abAlm_Escalated[{idx}] := FALSE;")
        a(f"            END_IF;")
        a(f"        END_IF;")
        a(f"    ELSIF {clr_c} THEN")
        a(f"        arAlm_OnTimer_ms[{idx}] := 0.0;")
        a(f"        arAlm_OffTimer_ms[{idx}] := arAlm_OffTimer_ms[{idx}] + rScanTime_ms;")
        a(f"        IF arAlm_OffTimer_ms[{idx}] >= {off_ms:.1f} THEN")
        a(f"            arAlm_OffTimer_ms[{idx}] := {off_ms:.1f};")
        a(f"            abAlm_Active[{idx}] := FALSE;")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        arAlm_OnTimer_ms[{idx}] := MAX(0.0, arAlm_OnTimer_ms[{idx}] - rScanTime_ms);")
        a(f"        arAlm_OffTimer_ms[{idx}] := MAX(0.0, arAlm_OffTimer_ms[{idx}] - rScanTime_ms);")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    abAlm_Active[{idx}] := FALSE;")
        a(f"    arAlm_OnTimer_ms[{idx}] := 0.0;")
        a(f"END_IF;")
        a(f"(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel {idx:02d} *)")
        a(f"IF bResetFaultsEdge THEN")
        a(f"    abAlm_Acked[{idx}] := TRUE;")
        a(f"    abAlm_Escalated[{idx}] := FALSE;")
        a(f"    arAlm_EscTimer_s[{idx}] := 0.0;")
        a(f"    IF NOT abAlm_Active[{idx}] THEN")
        a(f"        abAlm_Latched[{idx}] := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF abAlm_Active[{idx}] AND NOT abAlm_Acked[{idx}] THEN")
        a(f"    arAlm_EscTimer_s[{idx}] := arAlm_EscTimer_s[{idx}] + rDt_s;")
        a(f"    IF arAlm_EscTimer_s[{idx}] >= rAlm_EscTimeout_s THEN")
        a(f"        abAlm_Escalated[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* Aggregate ISA-18.2 Active Alarm Count & Highest Active Severity *)")
    a("iActiveAlarmCount := 0;")
    a("iHighestAlarmPriority := 0;")
    a("bCriticalAlarmActive := FALSE;")
    a("FOR iIdx := 1 TO 40 DO")
    a("    IF abAlm_Active[iIdx] OR abAlm_Latched[iIdx] THEN")
    a("        iActiveAlarmCount := iActiveAlarmCount + 1;")
    a("        IF (iHighestAlarmPriority = 0) OR (aiAlm_Priority[iIdx] < iHighestAlarmPriority) THEN")
    a("            iHighestAlarmPriority := aiAlm_Priority[iIdx];")
    a("        END_IF;")
    a("        IF aiAlm_Priority[iIdx] = 1 THEN")
    a("            bCriticalAlarmActive := TRUE;")
    a("        END_IF;")
    a("    END_IF;")
    a("END_FOR;")
    a("")
    return "\n".join(lines)
