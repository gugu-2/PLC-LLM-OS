"""
Part 6: Phase 5 - ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix (32 Alarms)
with HH/H/L/LL Deadband Hysteresis, On-Delay/Off-Delay Debounce Timers,
Priority Escalation, Latching, and First-Out Root Cause Capture.
"""


def _alarm_rule(idx: int, tag: str, unit: str, trip_cond: str, reset_cond: str,
                on_ms: float, off_ms: float, sla_s: float) -> list:
    lines = []
    a = lines.append
    a(f"(* Alarm {idx:02d}: {tag} [{unit}] *)")
    a(f"IF {trip_cond} THEN")
    a(f"    bAlarm_Raw[{idx}] := TRUE;")
    a(f"ELSIF {reset_cond} THEN")
    a(f"    bAlarm_Raw[{idx}] := FALSE;")
    a(f"END_IF;")
    a(f"IF bAlarm_Raw[{idx}] THEN")
    a(f"    rAlarm_OffTimer_ms[{idx}] := 0.0;")
    a(f"    rAlarm_OnTimer_ms[{idx}] := MIN(rAlarm_OnTimer_ms[{idx}] + rScanTime_ms, 60000.0);")
    a(f"    IF rAlarm_OnTimer_ms[{idx}] >= {on_ms:.1f} THEN")
    a(f"        bAlarm_Active[{idx}] := TRUE;")
    a(f"        IF NOT bAlarm_Shelved[{idx}] THEN")
    a(f"            bAlarm_Latched[{idx}] := TRUE;")
    a(f"            IF iFirstOut_AlarmID = 0 THEN")
    a(f"                iFirstOut_AlarmID := {idx};")
    a(f"            END_IF;")
    a(f"        END_IF;")
    a(f"    END_IF;")
    a(f"ELSE")
    a(f"    rAlarm_OnTimer_ms[{idx}] := 0.0;")
    a(f"    rAlarm_OffTimer_ms[{idx}] := MIN(rAlarm_OffTimer_ms[{idx}] + rScanTime_ms, 60000.0);")
    a(f"    IF rAlarm_OffTimer_ms[{idx}] >= {off_ms:.1f} THEN")
    a(f"        bAlarm_Active[{idx}] := FALSE;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a(f"IF bAlarm_Latched[{idx}] AND NOT bAlarm_Active[{idx}] AND bCmd_AlarmAck THEN")
    a(f"    bAlarm_Latched[{idx}] := FALSE;")
    a(f"    rAlarm_UnackTimer_s[{idx}] := 0.0;")
    a(f"ELSIF bAlarm_Latched[{idx}] THEN")
    a(f"    rAlarm_UnackTimer_s[{idx}] := rAlarm_UnackTimer_s[{idx}] + rDt_s;")
    a(f"    IF (rAlarm_UnackTimer_s[{idx}] >= {sla_s:.1f}) AND (iAlarm_Priority[{idx}] > 1) THEN")
    a(f"        iAlarm_Priority[{idx}] := iAlarm_Priority[{idx}] - 1; (* Escalate unacknowledged alarm *)")
    a(f"        rAlarm_UnackTimer_s[{idx}] := 0.0;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a("")
    return lines


def generate_part6_body() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS    *)")
    a("(*          32-ALARM MATRIX, DEBOUNCE TIMERS & SLA PRIORITY ESCALATION          *)")
    a("(* ============================================================================ *)")
    a("")
    alarms = [
        # Priority 1 Critical (1..8)
        (1, "HH Clamp Over-Tonnage > 12,800 kN", "kN", "rVoted_ClampForce_kN >= 12800.0", "rVoted_ClampForce_kN <= 12200.0", 50.0, 500.0, 30.0),
        (2, "HH Hyd Dome Press > 345 bar", "bar", "rVoted_HydDomePress_bar >= 345.0", "rVoted_HydDomePress_bar <= 325.0", 50.0, 500.0, 30.0),
        (3, "HH Bladder A Over-Pressure > 26.5 bar", "bar", "rVoted_BladderPressA_bar >= 26.5", "rVoted_BladderPressA_bar <= 25.2", 80.0, 500.0, 30.0),
        (4, "HH Bladder B Over-Pressure > 26.5 bar", "bar", "rVoted_BladderPressB_bar >= 26.5", "rVoted_BladderPressB_bar <= 25.2", 80.0, 500.0, 30.0),
        (5, "LL Clamp Force Loss During Cure < 10,800 kN", "kN", "(iPackML_State = 6) AND (iCure_SubStep >= 6) AND (iCure_SubStep <= 11) AND (rVoted_ClampForce_kN <= 10800.0)", "rVoted_ClampForce_kN >= 11300.0", 150.0, 500.0, 30.0),
        (6, "HH Tie-Bar Eccentricity Imbalance > 950 kN", "kN", "bMoldClosed_Verified AND (rTieBarImbalance_kN >= 950.0)", "rTieBarImbalance_kN <= 700.0", 200.0, 1000.0, 30.0),
        (7, "HH Dome Parallelism Skew > 4.5 mm", "mm", "rDomeSkew_mm >= 4.5", "rDomeSkew_mm <= 2.5", 100.0, 500.0, 30.0),
        (8, "Cat 4 PL e Safety SIF Trip Active", "bool", "NOT bSIF_SafetyHealthy", "bSIF_SafetyHealthy", 10.0, 200.0, 15.0),

        # Priority 2 High Process/Quality (9..18)
        (9, "H Bladder A Pressure High > 25.2 bar", "bar", "rVoted_BladderPressA_bar >= 25.2", "rVoted_BladderPressA_bar <= 24.5", 250.0, 1000.0, 120.0),
        (10, "H Bladder B Pressure High > 25.2 bar", "bar", "rVoted_BladderPressB_bar >= 25.2", "rVoted_BladderPressB_bar <= 24.5", 250.0, 1000.0, 120.0),
        (11, "L Bladder A Cure Pressure Low During N2 < 22.8 bar", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 10) AND (rSubStepTimer_s > 15.0) AND (rVoted_BladderPressA_bar <= 22.8)", "rVoted_BladderPressA_bar >= 23.4", 500.0, 1000.0, 120.0),
        (12, "L Bladder B Cure Pressure Low During N2 < 22.8 bar", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 10) AND (rSubStepTimer_s > 15.0) AND (rVoted_BladderPressB_bar <= 22.8)", "rVoted_BladderPressB_bar >= 23.4", 500.0, 1000.0, 120.0),
        (13, "HH Bladder A Temp Over-Temp > 218 deg C", "deg C", "rVoted_BladderTempA_degC >= 218.0", "rVoted_BladderTempA_degC <= 212.0", 500.0, 1000.0, 120.0),
        (14, "HH Bladder B Temp Over-Temp > 218 deg C", "deg C", "rVoted_BladderTempB_degC >= 218.0", "rVoted_BladderTempB_degC <= 212.0", 500.0, 1000.0, 120.0),
        (15, "LL Cavity A Bead-Pinch Shaping Leak Detected", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 6) AND (rLeakDecayA_bar > 0.18)", "iCure_SubStep <> 6", 300.0, 500.0, 120.0),
        (16, "LL Cavity B Bead-Pinch Shaping Leak Detected", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 6) AND (rLeakDecayB_bar > 0.18)", "iCure_SubStep <> 6", 300.0, 500.0, 120.0),
        (17, "L Cavity A Under-Cure Arrhenius ECU Out-of-Spec", "ECU", "bCycleCompleteLatched AND NOT bTireQualityPass_A", "NOT bCycleCompleteLatched", 100.0, 500.0, 180.0),
        (18, "L Cavity B Under-Cure Arrhenius ECU Out-of-Spec", "ECU", "bCycleCompleteLatched AND NOT bTireQualityPass_B", "NOT bCycleCompleteLatched", 100.0, 500.0, 180.0),

        # Priority 3 Medium Utility/Condensate (19..26)
        (19, "H Cavity A Condensate Pot Flooding > 45 mm", "mm", "rCondensateLevelA_mm >= 45.0", "rCondensateLevelA_mm <= 32.0", 1000.0, 2000.0, 300.0),
        (20, "H Cavity B Condensate Pot Flooding > 45 mm", "mm", "rCondensateLevelB_mm >= 45.0", "rCondensateLevelB_mm <= 32.0", 1000.0, 2000.0, 300.0),
        (21, "L Cavity A Steam Trap Blow-Through DeltaP < 0.05 bar", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 8) AND (rCondensateDiffPressA_bar <= 0.05)", "rCondensateDiffPressA_bar >= 0.12", 2000.0, 2000.0, 300.0),
        (22, "L Cavity B Steam Trap Blow-Through DeltaP < 0.05 bar", "bar", "(iPackML_State = 6) AND (iCure_SubStep = 8) AND (rCondensateDiffPressB_bar <= 0.05)", "rCondensateDiffPressB_bar >= 0.12", 2000.0, 2000.0, 300.0),
        (23, "L Plant Steam Header Pressure Low < 16.5 bar", "bar", "rSteamHeader_Press_bar <= 16.5", "rSteamHeader_Press_bar >= 17.2", 1500.0, 2000.0, 300.0),
        (24, "L High-Pressure Nitrogen Header Low < 24.8 bar", "bar", "rNitrogenHeader_Press_bar <= 24.8", "rNitrogenHeader_Press_bar >= 25.4", 1500.0, 2000.0, 300.0),
        (25, "H Hydraulic Reservoir Oil Over-Temp > 62 deg C", "deg C", "rHydOilTemp_degC >= 62.0", "rHydOilTemp_degC <= 56.0", 2000.0, 3000.0, 300.0),
        (26, "L Hydraulic Reservoir Oil Level Low < 35 pct", "%", "rHydOilLevel_pct <= 35.0", "rHydOilLevel_pct >= 42.0", 1000.0, 2000.0, 300.0),

        # Priority 4 Diagnostic/TMR/SPC (27..32)
        (27, "TMR Triad 1 Clamp Force Degraded (< 2oo3)", "mode", "iTMR_Mode_Clamp < 3", "iTMR_Mode_Clamp = 3", 500.0, 1000.0, 600.0),
        (28, "TMR Triad 2 Hyd Pressure Degraded (< 2oo3)", "mode", "iTMR_Mode_HydPress < 3", "iTMR_Mode_HydPress = 3", 500.0, 1000.0, 600.0),
        (29, "TMR Triad 3/4 Cavity A Bladder Sensor Degraded", "mode", "(iTMR_Mode_BladPressA < 3) OR (iTMR_Mode_BladTempA < 3)", "(iTMR_Mode_BladPressA = 3) AND (iTMR_Mode_BladTempA = 3)", 500.0, 1000.0, 600.0),
        (30, "TMR Triad 5/6 Cavity B Bladder Sensor Degraded", "mode", "(iTMR_Mode_BladPressB < 3) OR (iTMR_Mode_BladTempB < 3)", "(iTMR_Mode_BladPressB = 3) AND (iTMR_Mode_BladTempB = 3)", 500.0, 1000.0, 600.0),
        (31, "SPC Capability Drift Cpk ECU < 1.33", "Cpk", "(rSPC_Cpk_ECU_A < 1.33) OR (rSPC_Cpk_ECU_B < 1.33)", "(rSPC_Cpk_ECU_A >= 1.40) AND (rSPC_Cpk_ECU_B >= 1.40)", 1000.0, 2000.0, 600.0),
        (32, "MPC Horizon Slew-Rate Saturation Warning", "flag", "rMPC_SlewLimitedFlag AND (iPackML_State = 6)", "NOT rMPC_SlewLimitedFlag", 2000.0, 1000.0, 600.0),
    ]

    for alm in alarms:
        lines.extend(_alarm_rule(*alm))

    a("(* Clear First-Out ID when all alarms are cleared & acknowledged *)")
    a("iActiveCriticalAlarms := BOOL_TO_INT(bAlarm_Active[1]) + BOOL_TO_INT(bAlarm_Active[2])")
    a("    + BOOL_TO_INT(bAlarm_Active[3]) + BOOL_TO_INT(bAlarm_Active[4])")
    a("    + BOOL_TO_INT(bAlarm_Active[5]) + BOOL_TO_INT(bAlarm_Active[6])")
    a("    + BOOL_TO_INT(bAlarm_Active[7]) + BOOL_TO_INT(bAlarm_Active[8]);")
    a("")
    a("IF bCmd_AlarmAck AND (iActiveCriticalAlarms = 0) AND NOT bAlarm_Latched[1]")
    a("   AND NOT bAlarm_Latched[2] AND NOT bAlarm_Latched[8] THEN")
    a("    iFirstOut_AlarmID := 0;")
    a("END_IF;")
    a("")
    return "\n".join(lines)
