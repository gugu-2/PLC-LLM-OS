# -*- coding: utf-8 -*-
"""
p6_alarms.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms
Implements deadband hysteresis, on/off debounce timers, operator acknowledgement, shelving,
and priority escalation (Priority 1: Critical, Priority 2: High, Priority 3: Medium).
"""

def generate_p6_alarms() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)")
    a("(* ============================================================================================================ *)")
    a("(* Update X-Ray/Beta Gauge Scan Frame Watchdog [s] *)")
    a("IF bScannerScanComplete AND (NOT bPrevScanDone) THEN")
    a("    rScannerWatchdog_s := 0.0;")
    a("ELSIF ePackML_State = 6 THEN")
    a("    rScannerWatchdog_s := rScannerWatchdog_s + rDt_s;")
    a("ELSE")
    a("    rScannerWatchdog_s := 0.0;")
    a("END_IF;")
    a("bPrevScanDone := bScannerScanComplete;")
    a("")

    alarm_defs = [
        ("Alm01_FbOverPress", "rVotedFbMeltPress_bar > 345.0", "rVotedFbMeltPress_bar < 335.0", "250.0", "1500.0", "Feedblock Melt Pressure HH > 345.0 [bar]"),
        ("Alm02_FbLowPress", "(ePackML_State = 6) AND (rVotedFbMeltPress_bar < 65.0)", "rVotedFbMeltPress_bar > 75.0", "1000.0", "2000.0", "Feedblock Melt Pressure LL < 65.0 [bar]"),
        ("Alm03_EvohOverTemp", "rVotedEvohMeltTemp_C > 242.0", "rVotedEvohMeltTemp_C < 236.0", "500.0", "2000.0", "Extruder D EVOH Melt Temp HH > 242.0 [deg C]"),
        ("Alm04_EvohUnderTemp", "(ePackML_State = 6) AND (rVotedEvohMeltTemp_C < 198.0)", "rVotedEvohMeltTemp_C > 204.0", "1500.0", "2000.0", "Extruder D EVOH Melt Temp LL < 198.0 [deg C]"),
        ("Alm05_VacBoxLoss", "(ePackML_State = 6) AND (rVotedVacBoxCh1_mbar > -4.5)", "rVotedVacBoxCh1_mbar < -6.0", "1200.0", "2000.0", "Vacuum Box Ch-1 Loss of Vacuum > -4.5 [mbar]"),
        ("Alm06_VacBoxOverVac", "rVotedVacBoxCh1_mbar < -22.0", "rVotedVacBoxCh1_mbar > -19.5", "800.0", "1500.0", "Vacuum Box Ch-1 Over-Vacuum < -22.0 [mbar]"),
        ("Alm07_GaugeThickHH", "(ePackML_State = 6) AND (rVotedGaugeThick_um > rSpecUpperLimit_um)", "rVotedGaugeThick_um < (rSpecUpperLimit_um - 1.5)", "2000.0", "3000.0", "Film Total Thickness HH > USL [um]"),
        ("Alm08_GaugeThickLL", "(ePackML_State = 6) AND (rVotedGaugeThick_um < rSpecLowerLimit_um)", "rVotedGaugeThick_um > (rSpecLowerLimit_um + 1.5)", "2000.0", "3000.0", "Film Total Thickness LL < LSL [um]"),
        ("Alm09_Cd2SigmaHigh", "(ePackML_State = 6) AND (rCdProfile2Sigma_pct > 3.5)", "rCdProfile2Sigma_pct < 2.8", "5000.0", "5000.0", "CD 2-Sigma Profile Uniformity > 3.5 [%]"),
        ("Alm10_EvohShareDev", "(ePackML_State = 6) AND (ABS(rIrEvohLayerMeas_pct - rTargetEvohShare_pct) > 1.8)", "ABS(rIrEvohLayerMeas_pct - rTargetEvohShare_pct) < 1.2", "4000.0", "4000.0", "EVOH Core Barrier Layer Deviation > 1.8 [%]"),
        ("Alm11_ChillWaterHH", "rVotedChillWaterTemp_C > 42.0", "rVotedChillWaterTemp_C < 39.0", "1500.0", "3000.0", "Primary Chill Roll Water Supply Temp > 42.0 [deg C]"),
        ("Alm12_ChillDeltaTHigh", "(rChillRollReturnTemp_C - rVotedChillWaterTemp_C) > 6.5", "(rChillRollReturnTemp_C - rVotedChillWaterTemp_C) < 5.0", "2500.0", "3000.0", "Primary Chill Roll Water Delta-T > 6.5 [deg C]"),
        ("Alm13_PinLeftArc", "rElectroPinCurrLeft_uA > 1850.0", "rElectroPinCurrLeft_uA < 1400.0", "120.0", "2000.0", "Left Electrostatic Pinning Corona Arc > 1850 [uA]"),
        ("Alm14_PinRightArc", "rElectroPinCurrRight_uA > 1850.0", "rElectroPinCurrRight_uA < 1400.0", "120.0", "2000.0", "Right Electrostatic Pinning Corona Arc > 1850 [uA]"),
        ("Alm15_ExtTorqueHigh", "(rExtA_Torque_pct > 92.0) OR (rExtB_Torque_pct > 92.0) OR (rExtC_Torque_pct > 92.0) OR (rExtD_Torque_pct > 92.0) OR (rExtE_Torque_pct > 92.0) OR (rExtF_Torque_pct > 92.0) OR (rExtG_Torque_pct > 92.0)",
         "(rExtA_Torque_pct < 86.0) AND (rExtB_Torque_pct < 86.0) AND (rExtC_Torque_pct < 86.0) AND (rExtD_Torque_pct < 86.0) AND (rExtE_Torque_pct < 86.0) AND (rExtF_Torque_pct < 86.0) AND (rExtG_Torque_pct < 86.0)",
         "600.0", "2000.0", "Co-Extruder Drive Torque Overlimit > 92.0 [%]"),
        ("Alm16_HopperStarve", "(rExtA_HopperLevel_pct < 18.0) OR (rExtB_HopperLevel_pct < 18.0) OR (rExtC_HopperLevel_pct < 18.0) OR (rExtD_HopperLevel_pct < 18.0) OR (rExtE_HopperLevel_pct < 18.0) OR (rExtF_HopperLevel_pct < 18.0) OR (rExtG_HopperLevel_pct < 18.0)",
         "(rExtA_HopperLevel_pct > 25.0) AND (rExtB_HopperLevel_pct > 25.0) AND (rExtC_HopperLevel_pct > 25.0) AND (rExtD_HopperLevel_pct > 25.0) AND (rExtE_HopperLevel_pct > 25.0) AND (rExtF_HopperLevel_pct > 25.0) AND (rExtG_HopperLevel_pct > 25.0)",
         "3000.0", "3000.0", "Gravimetric Feeder Hopper Low Level < 18.0 [%]"),
        ("Alm17_DieBoltFault", "nBoltFaultCount >= 2", "nBoltFaultCount = 0", "1000.0", "3000.0", "Automatic Die Lip Bolt Heater Fault >= 2 Zones"),
        ("Alm18_WebTensionHigh", "(ePackML_State = 6) AND (rWebTensionNip_N > 680.0)", "rWebTensionNip_N < 630.0", "500.0", "2000.0", "Chill-to-Pull Web Tension HH > 680.0 [N]"),
        ("Alm19_TmrDegraded", "bTmrAnyDegraded OR bTmrAnyFault", "(NOT bTmrAnyDegraded) AND (NOT bTmrAnyFault)", "1000.0", "3000.0", "2oo3 TMR Sensor Triad Degraded / Fault"),
        ("Alm20_ScannerStale", "(ePackML_State = 6) AND (rScannerWatchdog_s > 18.0)", "rScannerWatchdog_s < 2.0", "500.0", "1000.0", "X-Ray/Beta Gauge Scan Timeout > 18.0 [s]"),
    ]

    a("bAlarmCritical := FALSE;")
    a("bAlarmHigh := FALSE;")
    a("bAlarmMedium := FALSE;")
    a("nActiveAlarmCount := 0;")
    a("")

    for aname, trig_cond, clear_cond, on_ms, off_ms, desc in alarm_defs:
        a(f"(* ISA-18.2 {aname}: {desc} *)")
        a(f"IF {trig_cond} THEN")
        a(f"    {aname}_Raw := TRUE;")
        a(f"ELSIF {clear_cond} THEN")
        a(f"    {aname}_Raw := FALSE;")
        a(f"END_IF;")
        a(f"IF {aname}_Raw AND (NOT {aname}_Shelved) THEN")
        a(f"    {aname}_OffTmr_ms := 0.0;")
        a(f"    {aname}_OnTmr_ms := {aname}_OnTmr_ms + rScanTime_ms;")
        a(f"    IF {aname}_OnTmr_ms >= {on_ms} THEN")
        a(f"        IF NOT {aname}_Active THEN {aname}_Acked := FALSE; END_IF;")
        a(f"        {aname}_Active := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    {aname}_OnTmr_ms := 0.0;")
        a(f"    {aname}_OffTmr_ms := {aname}_OffTmr_ms + rScanTime_ms;")
        a(f"    IF {aname}_OffTmr_ms >= {off_ms} THEN")
        a(f"        {aname}_Active := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF bCmd_AckAllAlarms THEN {aname}_Acked := TRUE; END_IF;")
        a(f"IF {aname}_Active THEN")
        a(f"    nActiveAlarmCount := nActiveAlarmCount + 1;")
        a(f"    IF {aname}_Prio = 1 THEN")
        a(f"        bAlarmCritical := TRUE;")
        a(f"    ELSIF {aname}_Prio = 2 THEN")
        a(f"        bAlarmHigh := TRUE;")
        a(f"    ELSE")
        a(f"        bAlarmMedium := TRUE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p6_alarms()
    print(f"p6_alarms length: {len(txt):,} chars")
