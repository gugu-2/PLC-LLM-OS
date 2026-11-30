"""
mod_06_alarms.py
Generates PHASE 5: ANSI/ISA-18.2 Multi-Tier Process & Equipment Alarm
Management Engine across 24 critical wafer prober & thermo-chuck tags
(HH, H, L, LL, deadband hysteresis, debounce timers, priority escalation,
and 5-state ISA-18.2 alarm lifecycle).
"""

def generate_phase5_alarms() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS   *)")
    a("(*          AND DEBOUNCE ACROSS 24 CRITICAL WAFER PROBER & CHUCK TAGS           *)")
    a("(* ============================================================================ *)")
    a("")
    a("bAlarmActiveAny := FALSE;")
    a("bAlarmCriticalHH_LL := FALSE;")
    a("iHighestAlarmPriority := 0;")
    a("")

    tags = [
        ("ALM01_ChuckCoreTemp",   "rVotedChuckCore_degC",                     "bAlarmShelveThermal", "Chuck Zone-1 Core Temp [deg C]"),
        ("ALM02_ChuckMidTemp",    "rChuckTempMid_degC",                       "bAlarmShelveThermal", "Chuck Zone-2 Mid Temp [deg C]"),
        ("ALM03_ChuckEdgeTemp",   "rVotedChuckEdge_degC",                     "bAlarmShelveThermal", "Chuck Zone-3 Edge Temp [deg C]"),
        ("ALM04_ThermalGrad",     "(rVotedChuckCore_degC - rVotedChuckEdge_degC)", "bAlarmShelveThermal", "Chuck Radial Delta-T [deg C]"),
        ("ALM05_CoolantSupplyT",  "rCoolantSupplyTemp_degC",                  "FALSE",               "Chiller Coolant Supply Temp [deg C]"),
        ("ALM06_CoolantReturnT",  "rCoolantReturnTemp_degC",                  "FALSE",               "Chiller Coolant Return Temp [deg C]"),
        ("ALM07_CoolantFlow",     "rCoolantFlow_Lmin",                        "FALSE",               "Chiller Coolant Flow [L/min]"),
        ("ALM08_CoolantPress",    "rCoolantPress_bar",                        "FALSE",               "Chiller Manifold Pressure [bar]"),
        ("ALM09_PiezoForce",      "rVotedContactForce_N",                     "FALSE",               "Piezo Z-Overdrive Contact Force [N]"),
        ("ALM10_HexErrX",         "(rTargetX_um - rHexEncX_um)",              "FALSE",               "Hexapod X Tracking Error [um]"),
        ("ALM11_HexErrY",         "(rTargetY_um - rHexEncY_um)",              "FALSE",               "Hexapod Y Tracking Error [um]"),
        ("ALM12_HexErrZ",         "(rCmdHexPosZ_um - rVotedHexZ_um)",         "FALSE",               "Hexapod Z Tracking Error [um]"),
        ("ALM13_VacZone1",        "rVotedVacZ1_mbar",                         "FALSE",               "Vacuum Zone-1 100mm Pressure [mbar]"),
        ("ALM14_VacZone2",        "rVacZone2_mbar",                           "FALSE",               "Vacuum Zone-2 200mm Pressure [mbar]"),
        ("ALM15_VacZone3",        "rVacZone3_mbar",                           "FALSE",               "Vacuum Zone-3 300mm Pressure [mbar]"),
        ("ALM16_CDAPurgeFlow",    "rCDAPurgeFlow_SLM",                        "FALSE",               "CDA/N2 Shroud Purge Flow [SLM]"),
        ("ALM17_DewPoint",        "rEnclosureDewPoint_degC",                  "FALSE",               "Chamber Frost-Free Dew Point [deg C]"),
        ("ALM18_CleanroomVel",    "rCleanroomFlowVel_ms",                     "FALSE",               "ISO Class 1 FFU Airflow Vel [m/s]"),
        ("ALM19_CleanroomDP",     "rVotedCleanroomDP_Pa",                     "FALSE",               "Cleanroom Enclosure Diff Press [Pa]"),
        ("ALM20_ParticleCnt",     "rParticleCount_01um_m3",                   "FALSE",               "ISO Class 1 Particle Count [/m3]"),
        ("ALM21_ESDIonizer",      "rESDIonizerBal_V",                         "FALSE",               "Bipolar ESD Ionizer Balance [V]"),
        ("ALM22_PeltierZ1Curr",   "rPeltierZone1Curr_A",                      "FALSE",               "Peltier TEC Zone-1 Current [A]"),
        ("ALM23_ScrubLength",     "rVisScrubLength_um",                       "FALSE",               "Needle Scrub Mark Length [um]"),
        ("ALM24_WaferBow",        "rEstWaferBow_um",                          "bAlarmShelveThermal", "Estimated Wafer Thermal Bow [um]"),
    ]

    for tag, pv_expr, shelve_expr, desc in tags:
        a(f"(* --- ISA-18.2 ALARM BLOCK {tag}: {desc} --- *)")
        a(f"rTmp1 := {pv_expr};")
        a(f"b{tag}_Shelved := {shelve_expr};")
        a("")
        a(f"(* Tier 1: High-High (HH) Critical Alarm with Deadband & Debounce *)")
        a(f"IF rTmp1 >= r{tag}_HH_SP THEN")
        a(f"    r{tag}_TimerHH_ms := r{tag}_TimerHH_ms + (rDt * 1000.0);")
        a(f"    IF r{tag}_TimerHH_ms >= r{tag}_Debounce_ms THEN")
        a(f"        b{tag}_ActHH := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF rTmp1 <= (r{tag}_HH_SP - r{tag}_Deadband) THEN")
        a(f"    r{tag}_TimerHH_ms := 0.0;")
        a(f"    b{tag}_ActHH := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Tier 2: High (H) Warning Alarm with Deadband & Debounce *)")
        a(f"IF rTmp1 >= r{tag}_H_SP THEN")
        a(f"    r{tag}_TimerH_ms := r{tag}_TimerH_ms + (rDt * 1000.0);")
        a(f"    IF r{tag}_TimerH_ms >= r{tag}_Debounce_ms THEN")
        a(f"        b{tag}_ActH := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF rTmp1 <= (r{tag}_H_SP - r{tag}_Deadband) THEN")
        a(f"    r{tag}_TimerH_ms := 0.0;")
        a(f"    b{tag}_ActH := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Tier 3: Low (L) Warning Alarm with Deadband & Debounce *)")
        a(f"IF rTmp1 <= r{tag}_L_SP THEN")
        a(f"    r{tag}_TimerL_ms := r{tag}_TimerL_ms + (rDt * 1000.0);")
        a(f"    IF r{tag}_TimerL_ms >= r{tag}_Debounce_ms THEN")
        a(f"        b{tag}_ActL := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF rTmp1 >= (r{tag}_L_SP + r{tag}_Deadband) THEN")
        a(f"    r{tag}_TimerL_ms := 0.0;")
        a(f"    b{tag}_ActL := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Tier 4: Low-Low (LL) Critical Alarm with Deadband & Debounce *)")
        a(f"IF rTmp1 <= r{tag}_LL_SP THEN")
        a(f"    r{tag}_TimerLL_ms := r{tag}_TimerLL_ms + (rDt * 1000.0);")
        a(f"    IF r{tag}_TimerLL_ms >= r{tag}_Debounce_ms THEN")
        a(f"        b{tag}_ActLL := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF rTmp1 >= (r{tag}_LL_SP + r{tag}_Deadband) THEN")
        a(f"    r{tag}_TimerLL_ms := 0.0;")
        a(f"    b{tag}_ActLL := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* ISA-18.2 5-State Alarm Lifecycle & Priority Escalation *)")
        a(f"IF b{tag}_Shelved THEN")
        a(f"    i{tag}_ISAState := 4; (* Shelved *)")
        a(f"ELSE")
        a(f"    IF b{tag}_ActHH OR b{tag}_ActLL THEN")
        a(f"        bAlarmActiveAny := TRUE;")
        a(f"        bAlarmCriticalHH_LL := TRUE;")
        a(f"        iHighestAlarmPriority := 1; (* Priority 1: Emergency *)")
        a(f"        IF bAlarmAckAll THEN b{tag}_Acked := TRUE; ELSE b{tag}_Acked := FALSE; END_IF;")
        a(f"        IF b{tag}_Acked THEN i{tag}_ISAState := 2; ELSE i{tag}_ISAState := 1; END_IF;")
        a(f"    ELSIF b{tag}_ActH OR b{tag}_ActL THEN")
        a(f"        bAlarmActiveAny := TRUE;")
        a(f"        IF (iHighestAlarmPriority = 0) OR (iHighestAlarmPriority > 2) THEN")
        a(f"            iHighestAlarmPriority := 2; (* Priority 2: High *)")
        a(f"        END_IF;")
        a(f"        IF bAlarmAckAll THEN b{tag}_Acked := TRUE; END_IF;")
        a(f"        IF b{tag}_Acked THEN i{tag}_ISAState := 2; ELSE i{tag}_ISAState := 1; END_IF;")
        a(f"    ELSE")
        a(f"        IF bAlarmAckAll THEN b{tag}_Acked := TRUE; END_IF;")
        a(f"        IF b{tag}_Acked THEN")
        a(f"            i{tag}_ISAState := 0; (* Normal *)")
        a(f"        ELSE")
        a(f"            i{tag}_ISAState := 3; (* Return-to-Normal Unacknowledged *)")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase5_alarms()
    print(f"mod_06_alarms.py length: {len(s):,} chars")
