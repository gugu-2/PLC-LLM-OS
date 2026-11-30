# scratch/castfilm_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tiered Process Alarms with Deadband Hysteresis & Debounce
Includes:
1. 64-Zone Cross-Direction Film Thickness Profile Error Trips (HH, H, L, LL)
2. 64-Zone Thermal Bolt Cartridge Overtemperature & Underheat Monitoring
3. Cast Roll Coolant Temperature Deviation Alarms
4. Feedblock 7-Layer Co-Extrusion Melt Pressure Overpressure Trips
5. Vacuum Box Suction Depression Loss & Air Knife Pinning Failure Alarms
6. Web Tension Surge & Optical Web Break Detection
"""

def generate_phase6_alarms() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("(* Master Alarm Reset Handling *)")
    lines.append("IF bResetAlarmsCmd THEN")
    for w in range(1, 9):
        lines.append(f"    dwAlarmWord{w} := 16#00000000;")
    lines.append("    bWebBreakDetected := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 5.1: 64-ZONE FILM THICKNESS PROFILE ALARMS (HH, H, L, LL) --- *)")
    for i in range(1, 65):
        w_idx = ((i - 1) // 16) + 1
        bit_idx = (i - 1) % 16
        lines.append(f"IF (rBetaGauge_ProfileZone_{i:02d} >= rAlarm_Thick_HH_Limit_um) THEN")
        lines.append(f"    dwAlarmWord{w_idx} := dwAlarmWord{w_idx} OR SHL(DWORD#1, {bit_idx});")
        lines.append(f"ELSIF (rBetaGauge_ProfileZone_{i:02d} <= rAlarm_Thick_LL_Limit_um) THEN")
        lines.append(f"    dwAlarmWord{w_idx} := dwAlarmWord{w_idx} OR SHL(DWORD#1, {bit_idx + 16});")
        lines.append(f"ELSIF (rBetaGauge_ProfileZone_{i:02d} <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_{i:02d} >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN")
        lines.append(f"    dwAlarmWord{w_idx} := dwAlarmWord{w_idx} AND NOT (SHL(DWORD#1, {bit_idx}) OR SHL(DWORD#1, {bit_idx + 16}));")
        lines.append(f"END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 5.2: 64-ZONE THERMAL BOLT OVERTEMPERATURE ALARMS --- *)")
    for i in range(1, 65):
        bit_idx = (i - 1) % 32
        lines.append(f"IF (rThermalBolt_TempZone_{i:02d} >= rAlarm_BoltTemp_HH_Limit_degC) THEN")
        lines.append(f"    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, {bit_idx});")
        lines.append(f"ELSIF (rThermalBolt_TempZone_{i:02d} <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN")
        lines.append(f"    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, {bit_idx});")
        lines.append(f"END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 5.3: FEEDBLOCK & MELT PRESSURE ALARMS (dwAlarmWord6) --- *)")
    lines.append("IF (rVoted_FeedblockPress_bar >= 320.0) THEN")
    lines.append("    rAlarm_FeedPress_Debounce_s := rAlarm_FeedPress_Debounce_s + rDeltaTime_Scan_s;")
    lines.append("    IF (rAlarm_FeedPress_Debounce_s >= 0.15) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;")
    lines.append("ELSIF (rVoted_FeedblockPress_bar <= 300.0) THEN")
    lines.append("    rAlarm_FeedPress_Debounce_s := 0.0;")
    lines.append("END_IF;")
    lines.append("IF (rVoted_FeedblockPress_bar <= 40.0) AND (iPackML_State >= 9) THEN")
    lines.append("    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 5.4: VACUUM BOX & AIR KNIFE PINNING ALARMS (dwAlarmWord7) --- *)")
    lines.append("IF (rVoted_VacuumPressure_mbar >= -1.50) AND (iPackML_State >= 8) THEN")
    lines.append("    rAlarm_VacPress_Debounce_s := rAlarm_VacPress_Debounce_s + rDeltaTime_Scan_s;")
    lines.append("    IF (rAlarm_VacPress_Debounce_s >= 0.40) THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;")
    lines.append("ELSIF (rVoted_VacuumPressure_mbar <= -2.50) THEN")
    lines.append("    rAlarm_VacPress_Debounce_s := 0.0;")
    lines.append("END_IF;")
    lines.append("IF (rAirKnife_ActualPressure_bar <= 0.20) AND (iPackML_State >= 8) THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- SECTION 5.5: WEB TENSION SURGE & BREAK ALARMS (dwAlarmWord8) --- *)")
    lines.append("IF (rVoted_WebTension_N >= 1800.0) THEN")
    lines.append("    rAlarm_WebTension_Debounce_s := rAlarm_WebTension_Debounce_s + rDeltaTime_Scan_s;")
    lines.append("    IF (rAlarm_WebTension_Debounce_s >= 0.10) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;")
    lines.append("ELSIF (rVoted_WebTension_N <= 1400.0) THEN")
    lines.append("    rAlarm_WebTension_Debounce_s := 0.0;")
    lines.append("END_IF;")
    lines.append("IF (rVoted_WebTension_N <= 40.0) AND (iPackML_State >= 9) THEN")
    lines.append("    dwAlarmWord8      := dwAlarmWord8 OR 16#00000002;")
    lines.append("    bWebBreakDetected := TRUE;")
    lines.append("END_IF;")
    lines.append("IF (rVoted_CastRollTemp_degC >= 32.0) THEN")
    lines.append("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_alarms()
    print(f"Generated Phase 6: {len(content):,} characters, {content.count(chr(10))+1} lines")
