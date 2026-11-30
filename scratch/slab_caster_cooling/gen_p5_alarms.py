# scratch/slab_caster_cooling/gen_p5_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management & First-Out Sequence of Events Engine.
High-High (Priority 4), High (Priority 3), Low (Priority 2), Low-Low (Priority 4),
Deadband hysteresis, debounce dwell timers, first-out latching, and alarm word bitwise packing.
"""

def generate_phase5() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & FIRST-OUT ESCALATION ENGINE            *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* 1. Map Dynamic Process Variables to Monitored Alarm Inputs *)")
    pv_maps = [
        ("Unbend_Temp", "rVoted_Pyrometer_Unbend"),
        ("Crater_Dist", "rCraterEnd_Distance_Calculated"),
        ("Reheat_Max", "rReheatRate_Z07_08"),
        ("Spray_WaterPres", "rVoted_SprayMainWaterPres"),
        ("Spray_AirPres", "rVoted_SprayMainAirPres"),
        ("Strand_Speed", "rVoted_StrandSpeed"),
        ("Tundish_Superheat", "rVoted_TundishSuperheat"),
        ("Mould_HeatFlux", "rVoted_MouldHeatFlux"),
        ("DSR_RollForce", "rSegment_10_RollForce_LoadCell_FB"),
        ("Corner_Overcool", "(rSurfaceTemp_Model_Z01 * 0.82)"),
        ("WaterTemp_Inlet", "rSprayWaterSupplyHeader_Temp"),
        ("Shell_BenderExit", "rShellThickness_Z02"),
        ("WaterFlow_Dev_Z01", "(rZone_01_WaterFlow_FB - rZone_01_WaterFlow_Target)"),
        ("WaterFlow_Dev_Z07", "(rZone_07_WaterFlow_FB - rZone_07_WaterFlow_Target)"),
        ("Segment_Gap_Dev_S07", "rSegment_07_GapError_Loose"),
        ("Bearing_Temp_S05", "rSegment_05_BearingTemp_Loose_FB")
    ]
    for tag, pv_expr in pv_maps:
        a(f"rAlarm_{tag}_PV := {pv_expr};")
    a("")

    a("(* 2. Reset Alarm Words Prior to Bitwise Assembly *)")
    a("dwAlarmWord_HH := 16#00000000;")
    a("dwAlarmWord_H := 16#00000000;")
    a("dwAlarmWord_L := 16#00000000;")
    a("dwAlarmWord_LL := 16#00000000;")
    a("bAnyCriticalAlarmActive := FALSE;")
    a("")

    a("(* 3. Evaluate 16 Alarm Channels with Deadband Hysteresis & Debounce *)")
    for idx, (tag, _) in enumerate(pv_maps):
        a(f"(* --- Alarm Channel {idx+1:02d}: {tag} --- *)")
        a(f"(* High-High Trip Check *)")
        a(f"IF rAlarm_{tag}_PV >= rAlarm_{tag}_HH_Limit THEN")
        a(f"    bAlarm_{tag}_HH_Active := TRUE;")
        a(f"ELSIF rAlarm_{tag}_PV < (rAlarm_{tag}_HH_Limit - rAlarm_{tag}_Hysteresis) THEN")
        a(f"    bAlarm_{tag}_HH_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* High Warning Check *)")
        a(f"IF rAlarm_{tag}_PV >= rAlarm_{tag}_H_Limit THEN")
        a(f"    bAlarm_{tag}_H_Active := TRUE;")
        a(f"ELSIF rAlarm_{tag}_PV < (rAlarm_{tag}_H_Limit - rAlarm_{tag}_Hysteresis) THEN")
        a(f"    bAlarm_{tag}_H_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Low Warning Check *)")
        a(f"IF rAlarm_{tag}_PV <= rAlarm_{tag}_L_Limit THEN")
        a(f"    bAlarm_{tag}_L_Active := TRUE;")
        a(f"ELSIF rAlarm_{tag}_PV > (rAlarm_{tag}_L_Limit + rAlarm_{tag}_Hysteresis) THEN")
        a(f"    bAlarm_{tag}_L_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Low-Low Trip Check *)")
        a(f"IF rAlarm_{tag}_PV <= rAlarm_{tag}_LL_Limit THEN")
        a(f"    bAlarm_{tag}_LL_Active := TRUE;")
        a(f"ELSIF rAlarm_{tag}_PV > (rAlarm_{tag}_LL_Limit + rAlarm_{tag}_Hysteresis) THEN")
        a(f"    bAlarm_{tag}_LL_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Latching & Debounce Logic *)")
        a(f"IF bAlarm_{tag}_HH_Active OR bAlarm_{tag}_LL_Active THEN")
        a(f"    tAlarm_{tag}_DebounceTimer := tAlarm_{tag}_DebounceTimer + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF tAlarm_{tag}_DebounceTimer >= T#500ms THEN")
        a(f"        bAlarm_{tag}_Latched := TRUE;")
        a(f"        IF dwAlarmWord_FirstOut = 16#00000000 THEN")
        a(f"            dwAlarmWord_FirstOut := SHL(DWORD#1, {idx}); (* Latch First-Out Cause *)")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    tAlarm_{tag}_DebounceTimer := T#0s;")
        a(f"END_IF;")
        a("")
        a(f"(* Bitwise Packing into ISA-18.2 Status Words *)")
        a(f"IF bAlarm_{tag}_HH_Active THEN")
        a(f"    dwAlarmWord_HH := dwAlarmWord_HH OR SHL(DWORD#1, {idx});")
        a(f"    bAnyCriticalAlarmActive := TRUE;")
        a(f"END_IF;")
        a(f"IF bAlarm_{tag}_H_Active THEN")
        a(f"    dwAlarmWord_H := dwAlarmWord_H OR SHL(DWORD#1, {idx});")
        a(f"END_IF;")
        a(f"IF bAlarm_{tag}_L_Active THEN")
        a(f"    dwAlarmWord_L := dwAlarmWord_L OR SHL(DWORD#1, {idx});")
        a(f"END_IF;")
        a(f"IF bAlarm_{tag}_LL_Active THEN")
        a(f"    dwAlarmWord_LL := dwAlarmWord_LL OR SHL(DWORD#1, {idx});")
        a(f"    bAnyCriticalAlarmActive := TRUE;")
        a(f"END_IF;")
        a("")

    a("(* 4. Operator Reset Logic for Latched Process Alarms *)")
    a("IF bResetLatchedAlarmsCmd THEN")
    for idx, (tag, _) in enumerate(pv_maps):
        a(f"    bAlarm_{tag}_Latched := FALSE;")
    a("    dwAlarmWord_FirstOut := 16#00000000;")
    a("END_IF;")
    a("")

    a("(* 5. Master Alarm Flag Consolidation *)")
    a("IF dwAlarmWord_H <> 16#00000000 OR dwAlarmWord_L <> 16#00000000 THEN")
    a("    bSystemWarning := TRUE;")
    a("ELSE")
    a("    bSystemWarning := FALSE;")
    a("END_IF;")
    a("IF bAnyCriticalAlarmActive THEN")
    a("    bSystemFaultTrip := TRUE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Phase 5 generated: {len(code):,d} characters, {len(code.splitlines()):,d} lines")
