"""
p6_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management (32 Tags)
with HH/H/L/LL Trip Points, Deadband Hysteresis, On/Off Debounce, Suppression & First-Out Capture.
"""
from p0_config import ISA_ALARMS

def generate_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & FIRST-OUT CAPTURE      *)")
    lines.append("(* ============================================================================================================ *)")
    lines.append("iActiveAlarmCount := 0;")
    lines.append("iHighestActivePrio := 99;")
    lines.append("bCriticalTripAlarm := FALSE;")
    lines.append("")
    lines.append("IF bCmdReset OR bAckAllAlarms THEN")
    lines.append("    IF iActiveAlarmCount = 0 THEN")
    lines.append("        iFirstOutAlarmID := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    for idx, al in enumerate(ISA_ALARMS, 1):
        tag = al["tag"]
        al_id = al["id"]
        var = al["var"]
        direction = al["dir"]
        sp = al["sp"]
        hyst = al["hyst"]
        dly = al["delay_ms"]
        prio = al["prio"]
        unit = al["unit"]
        desc = al["desc"]

        lines.append(f"(* --- ISA-18.2 ALARM {idx:02d} [ID={al_id}, Prio={prio}]: {desc} [{unit}] --- *)")
        # Suppression rules for setup / die change / idle
        if al_id in (110, 113, 114, 115, 116, 128, 129, 131, 132):
            lines.append(f"b{tag}_Suppressed := (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);")
        else:
            lines.append(f"b{tag}_Suppressed := FALSE;")

        if direction == "HIGH":
            clear_sp = sp - hyst
            lines.append(f"IF {var} >= {sp:.4f} THEN")
            lines.append(f"    b{tag}_Raw := TRUE;")
            lines.append(f"ELSIF {var} <= {clear_sp:.4f} THEN")
            lines.append(f"    b{tag}_Raw := FALSE;")
            lines.append("END_IF;")
        else:
            clear_sp = sp + hyst
            lines.append(f"IF {var} <= {sp:.4f} THEN")
            lines.append(f"    b{tag}_Raw := TRUE;")
            lines.append(f"ELSIF {var} >= {clear_sp:.4f} THEN")
            lines.append(f"    b{tag}_Raw := FALSE;")
            lines.append("END_IF;")

        lines.append(f"IF b{tag}_Raw AND (NOT b{tag}_Suppressed) THEN")
        lines.append(f"    r{tag}_OffTimer_ms := 0.0;")
        lines.append(f"    IF r{tag}_OnTimer_ms < {dly:.2f} THEN")
        lines.append(f"        r{tag}_OnTimer_ms := r{tag}_OnTimer_ms + rCycleTime_ms;")
        lines.append("    ELSE")
        lines.append(f"        IF NOT b{tag}_Active THEN")
        lines.append(f"            b{tag}_Active := TRUE;")
        lines.append(f"            b{tag}_Unack := TRUE;")
        lines.append("            IF iFirstOutAlarmID = 0 THEN")
        lines.append(f"                iFirstOutAlarmID := {al_id};")
        lines.append("                rFirstOutTimestamp_ms := rPressUpTime_hr * 3600000.0;")
        lines.append("            END_IF;")
        lines.append("        END_IF;")
        lines.append("    END_IF;")
        lines.append("ELSE")
        lines.append(f"    r{tag}_OnTimer_ms := 0.0;")
        lines.append(f"    IF b{tag}_Active THEN")
        lines.append(f"        IF r{tag}_OffTimer_ms < 100.0 THEN")
        lines.append(f"            r{tag}_OffTimer_ms := r{tag}_OffTimer_ms + rCycleTime_ms;")
        lines.append("        ELSE")
        lines.append(f"            b{tag}_Active := FALSE;")
        lines.append("        END_IF;")
        lines.append("    END_IF;")
        lines.append("END_IF;")
        lines.append(f"IF bAckAllAlarms AND (NOT b{tag}_Active) THEN")
        lines.append(f"    b{tag}_Unack := FALSE;")
        lines.append("END_IF;")
        lines.append(f"IF b{tag}_Active THEN")
        lines.append("    iActiveAlarmCount := iActiveAlarmCount + 1;")
        lines.append(f"    IF {prio} < iHighestActivePrio THEN")
        lines.append(f"        iHighestActivePrio := {prio};")
        lines.append("    END_IF;")
        if prio == 1:
            lines.append("    bCriticalTripAlarm := TRUE;")
        lines.append("END_IF;")
        lines.append("")

    lines.append("bAlarmActive := (iActiveAlarmCount > 0);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_alarms()
    print(f"p6_alarms length: {len(s):,} chars")
