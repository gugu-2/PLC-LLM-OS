#!/usr/bin/env python3
"""
p6_alarms.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process & Asset Alarm Management Matrix (32 Channels)
               with HH/H/L/LL Deadband Hysteresis, On/Off-Delay Debounce, Escalation & First-Out Capture
Target: FB_FoodBev_ContinuousRotaryRetort_OverpressureComp
"""

def generate_p6_alarms() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & ESCALATION    === *)")
    a("(* ============================================================================================================ *)")
    a("(* --- 5.1 EXPLICIT 32-CHANNEL ALARM CONDITION & DEADBAND HYSTERESIS EVALUATION --- *)")

    # Define all 32 industrial retort alarms with exact physical thresholds & hysteresis
    alarms = [
        (1,  "ALM-01 [CRIT] Cooker Vessel Overpressure HH (> 4.80 bar)",
             "rVoted_CookerPress_bar >= 4.80", "rVoted_CookerPress_bar <= 4.65"),
        (2,  "ALM-02 [CRIT] Cooker Vessel Pressure High H (> 4.20 bar)",
             "rVoted_CookerPress_bar >= 4.20", "rVoted_CookerPress_bar <= 4.08"),
        (3,  "ALM-03 [HIGH] Cooker Sterilizing Temp HH (> 138.0 deg C)",
             "rVoted_CookerTemp_degC >= 138.0", "rVoted_CookerTemp_degC <= 137.2"),
        (4,  "ALM-04 [HIGH] Cooker Sterilizing Temp Low L during Execute (< 134.2 deg C)",
             "(uiPackML_State = 6) AND (rVoted_CookerTemp_degC <= 134.2)", "(uiPackML_State <> 6) OR (rVoted_CookerTemp_degC >= 134.6)"),
        (5,  "ALM-05 [CRIT] Cooker Sterilizing Temp LL Critical Deviation (< 133.5 deg C)",
             "(uiPackML_State = 6) AND (rVoted_CookerTemp_degC <= 133.5)", "(uiPackML_State <> 6) OR (rVoted_CookerTemp_degC >= 134.1)"),
        (6,  "ALM-06 [HIGH] Dynamic Overpressure Tracking Error > 50.0 mbar",
             "((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (ABS(rCanOverpressError_mbar) >= 50.0)",
             "((uiPackML_State <> 6) AND (uiPackML_State <> 16)) OR (ABS(rCanOverpressError_mbar) <= 38.0)"),
        (7,  "ALM-07 [HIGH] Can External Buckling Margin Low (< 100.0 mbar)",
             "rCanBucklingMargin_mbar <= 100.0", "rCanBucklingMargin_mbar >= 125.0"),
        (8,  "ALM-08 [MED]  Can Internal Peaking Margin Low (< 120.0 mbar)",
             "rCanPeakingMargin_mbar <= 120.0", "rCanPeakingMargin_mbar >= 145.0"),
        (9,  "ALM-09 [CRIT] Microbiological Sub-Lethality F0 < 6.0 min at Exit",
             "((uiPackML_State = 6) OR (uiPackML_State = 16)) AND (rStateDwell_s > 10.0) AND (rF0_Accumulated_min < rTargetF0_Min_min)",
             "((uiPackML_State <> 6) AND (uiPackML_State <> 16)) OR (rF0_Accumulated_min >= (rTargetF0_Min_min + 0.25))"),
        (10, "ALM-10 [CRIT] Air-Blanketing Subcool Depression > 1.2 deg C",
             "(uiPackML_State = 6) AND (rSteamAirSubcool_degC >= 1.2)", "(uiPackML_State <> 6) OR (rSteamAirSubcool_degC <= 0.7)"),
        (11, "ALM-11 [HIGH] Cooker Axial Temperature Spread Zone1-3 > 1.0 deg C",
             "(uiPackML_State = 6) AND (ABS(rCookerZone2Temp_degC - rCookerZone3Temp_degC) >= 1.0)",
             "(uiPackML_State <> 6) OR (ABS(rCookerZone2Temp_degC - rCookerZone3Temp_degC) <= 0.6)"),
        (12, "ALM-12 [HIGH] Cooling Shell Water Temp High H (> 42.0 deg C)",
             "(uiPackML_State = 6) AND (rCoolerWaterTemp_degC >= 42.0)", "(uiPackML_State <> 6) OR (rCoolerWaterTemp_degC <= 39.5)"),
        (13, "ALM-13 [CRIT] Cooling Shell Overpressure Differential Loss (< 0.10 bar)",
             "(uiPackML_State = 6) AND ((rCoolerPress_bar - rEst_CanInternalPress_bar) <= 0.10)",
             "(uiPackML_State <> 6) OR ((rCoolerPress_bar - rEst_CanInternalPress_bar) >= 0.15)"),
        (14, "ALM-14 [HIGH] Cooling Shell Water Interface Level Low (< 55.0 %)",
             "rCoolerLevel_pct <= 55.0", "rCoolerLevel_pct >= 62.0"),
        (15, "ALM-15 [HIGH] Infeed Rotary Valve Pneumatic Seal Pressure Low (< 4.2 bar)",
             "rInfeedValve_SealPress_bar <= 4.2", "rInfeedValve_SealPress_bar >= 4.5"),
        (16, "ALM-16 [HIGH] Cooker-Cooler Transfer Valve Seal Pressure Low (< 4.2 bar)",
             "rXferValve_SealPress_bar <= 4.2", "rXferValve_SealPress_bar >= 4.5"),
        (17, "ALM-17 [HIGH] Discharge Rotary Valve Pneumatic Seal Pressure Low (< 4.2 bar)",
             "rDischValve_SealPress_bar <= 4.2", "rDischValve_SealPress_bar >= 4.5"),
        (18, "ALM-18 [HIGH] Spiral Reel Drive Shaft Torque High (> 82.0 %)",
             "rReelDriveTorque_pct >= 82.0", "rReelDriveTorque_pct <= 74.0"),
        (19, "ALM-19 [MED]  Plant Saturated Steam Header Pressure Low (< 6.5 bar)",
             "rSteamHeaderPress_bar <= 6.5", "rSteamHeaderPress_bar >= 7.0"),
        (20, "ALM-20 [MED]  Sterile Compressed Air Header Pressure Low (< 5.8 bar)",
             "rAirHeaderPress_bar <= 5.8", "rAirHeaderPress_bar >= 6.2"),
        (21, "ALM-21 [MED]  Compressed Air Dew Point High (> -20.0 deg C)",
             "rAirHeaderDewPoint_degC >= -20.0", "rAirHeaderDewPoint_degC <= -26.0"),
        (22, "ALM-22 [MED]  Cooker Condensate Boot Level High (> 110.0 mm)",
             "rCondensateLevel_mm >= 110.0", "rCondensateLevel_mm <= 85.0"),
        (23, "ALM-23 [MED]  Pre-Heat Shell Temperature Low (< 92.0 deg C)",
             "(uiPackML_State = 6) AND (rPreHeatTemp_degC <= 92.0)", "(uiPackML_State <> 6) OR (rPreHeatTemp_degC >= 95.0)"),
        (24, "ALM-24 [MED]  State-Space Observer Innovation Residual High (> 1.80)",
             "rObs_ResidualNorm >= 1.80", "rObs_ResidualNorm <= 1.25"),
        (25, "ALM-25 [CRIT] TMR Triad 1 (Cooker Temp) Degraded or Lost",
             "uiTmr1_Mode <= 2", "uiTmr1_Mode = 3"),
        (26, "ALM-26 [CRIT] TMR Triad 2 (Cooker Press) Degraded or Lost",
             "uiTmr2_Mode <= 2", "uiTmr2_Mode = 3"),
        (27, "ALM-27 [CRIT] TMR Triad 3 (Overpressure dP) Degraded or Lost",
             "uiTmr3_Mode <= 2", "uiTmr3_Mode = 3"),
        (28, "ALM-28 [CRIT] TMR Triad 4 (Reel Speed) Degraded or Lost",
             "uiTmr4_Mode <= 2", "uiTmr4_Mode = 3"),
        (29, "ALM-29 [CRIT] SIF-01/04 Cat 4 PL e Safety Loop Tripped",
             "bSIF01_OverpressTrip OR bSIF04_EStopGuardTrip", "(NOT bSIF01_OverpressTrip) AND (NOT bSIF04_EStopGuardTrip)"),
        (30, "ALM-30 [CRIT] SIF-02/05/06 Valve Lock, Reel Jam or EDM Fault",
             "bSIF02_RotaryValveTrip OR bSIF05_ReelJamTorqueTrip OR bSIF06_EDM_FaultTrip",
             "(NOT bSIF02_RotaryValveTrip) AND (NOT bSIF05_ReelJamTorqueTrip) AND (NOT bSIF06_EDM_FaultTrip)"),
        (31, "ALM-31 [DIAG] MPC PGD Convergence Residual High (> 25.0)",
             "rMPC_GradNorm >= 25.0", "rMPC_GradNorm <= 15.0"),
        (32, "ALM-32 [DIAG] SPC Process Capability Degradation (Cpk < 1.33)",
             "(rSPC_F0_Cpk < 1.33) OR (rSPC_Overpress_Cpk < 1.33)", "(rSPC_F0_Cpk >= 1.40) AND (rSPC_Overpress_Cpk >= 1.40)")
    ]

    for idx, desc, set_cond, clr_cond in alarms:
        a(f"(* Channel {idx:02d}: {desc} *)")
        a(f"IF {set_cond} THEN")
        a(f"    bAlm_RawCond[{idx}] := TRUE;")
        a(f"ELSIF {clr_cond} THEN")
        a(f"    bAlm_RawCond[{idx}] := FALSE;")
        a("END_IF;")
        a(f"IF bAlm_RawCond[{idx}] THEN")
        a(f"    rAlm_OffDelay_ms[{idx}] := 0.0;")
        a(f"    rAlm_OnDelay_ms[{idx}] := MIN(rAlm_OnDelay_ms[{idx}] + rScanCycleTime_ms, 60000.0);")
        a(f"    IF rAlm_OnDelay_ms[{idx}] >= rAlm_OnLimit_ms[{idx}] THEN")
        a(f"        IF NOT bAlm_Active[{idx}] THEN")
        a(f"            bAlm_Active[{idx}] := TRUE;")
        a(f"            bAlm_Latched[{idx}] := TRUE;")
        a(f"            bAlm_Acked[{idx}] := FALSE;")
        a(f"            IF uiFirstOutAlarm_ID = 0 THEN uiFirstOutAlarm_ID := {idx}; END_IF;")
        a("        END_IF;")
        a("    END_IF;")
        a("ELSE")
        a(f"    rAlm_OnDelay_ms[{idx}] := 0.0;")
        a(f"    rAlm_OffDelay_ms[{idx}] := MIN(rAlm_OffDelay_ms[{idx}] + rScanCycleTime_ms, 60000.0);")
        a(f"    IF rAlm_OffDelay_ms[{idx}] >= rAlm_OffLimit_ms[{idx}] THEN")
        a(f"        bAlm_Active[{idx}] := FALSE;")
        a("    END_IF;")
        a("END_IF;")
        a(f"IF bAlm_Shelved[{idx}] THEN")
        a(f"    rAlm_ShelveTimer_s[{idx}] := MAX(rAlm_ShelveTimer_s[{idx}] - rDt_s, 0.0);")
        a(f"    IF rAlm_ShelveTimer_s[{idx}] <= 0.0 THEN bAlm_Shelved[{idx}] := FALSE; END_IF;")
        a("END_IF;")
        a(f"IF bEdge_Ack AND (bAlm_Active[{idx}] OR bAlm_Latched[{idx}]) THEN")
        a(f"    bAlm_Acked[{idx}] := TRUE;")
        a(f"    IF NOT bAlm_Active[{idx}] THEN bAlm_Latched[{idx}] := FALSE; END_IF;")
        a("END_IF;")
        a(f"IF bAlm_Active[{idx}] AND (NOT bAlm_Acked[{idx}]) THEN")
        a(f"    uiAlm_EscalationCount[{idx}] := MIN(uiAlm_EscalationCount[{idx}] + 1, 65000);")
        a("ELSE")
        a(f"    uiAlm_EscalationCount[{idx}] := 0;")
        a("END_IF;")
        a("")

    a("(* --- 5.2 SUPERVISORY ALARM SHELVING & SUMMARY AGGREGATION --- *)")
    a("IF bAlarmShelve_Enable AND (uiAlarmShelve_ID >= 1) AND (uiAlarmShelve_ID <= 32) THEN")
    a("    (* Prohibit shelving Priority 1 Critical Safety/Lethality Alarms per ISA-18.2 *)")
    a("    IF uiAlm_Priority[uiAlarmShelve_ID] > 1 THEN")
    a("        bAlm_Shelved[uiAlarmShelve_ID] := TRUE;")
    a("        rAlm_ShelveTimer_s[uiAlarmShelve_ID] := 3600.0; (* Max 60-minute shelve timer *)")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("uiActiveAlarmCount := 0;")
    a("uiHighestAlarmPriority := 0;")
    a("FOR iIdx_1 := 1 TO 32 DO")
    a("    IF bAlm_Active[iIdx_1] AND (NOT bAlm_Shelved[iIdx_1]) THEN")
    a("        uiActiveAlarmCount := uiActiveAlarmCount + 1;")
    a("        (* Priority Escalation: Standing unacked Priority 2/3 alarm > 60s escalates one tier *)")
    a("        uiEffPrio := uiAlm_Priority[iIdx_1];")
    a("        IF (uiAlm_EscalationCount[iIdx_1] > 1200) AND (uiEffPrio > 1) THEN")
    a("            uiEffPrio := uiEffPrio - 1;")
    a("        END_IF;")
    a("        IF (uiHighestAlarmPriority = 0) OR (uiEffPrio < uiHighestAlarmPriority) THEN")
    a("            uiHighestAlarmPriority := uiEffPrio;")
    a("        END_IF;")
    a("    END_IF;")
    a("END_FOR;")
    a("IF uiActiveAlarmCount = 0 THEN uiFirstOutAlarm_ID := 0; END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_p6_alarms()
    print(f"p6_alarms length: {len(txt):,} chars")
