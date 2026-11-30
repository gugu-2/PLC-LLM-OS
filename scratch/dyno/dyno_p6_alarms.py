#!/usr/bin/env python3
"""
scratch/dyno/dyno_p6_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tiered Process Alarms with Deadband Hysteresis & Debounce.
12 Process Alarms:
1. Breakaway Torque Overload (High)
2. Cylinder 1 Compression Low (Critical)
3. Cylinder 2 Compression Low (Critical)
4. Cylinder 3 Compression Low (Critical)
5. Cylinder 4 Compression Low (Critical)
6. Cylinder Compression Imbalance Max (High)
7. Main Lubrication Oil Gallery Pressure Low (Critical)
8. Acoustic Rod Knock Vibration Spike (Critical)
9. Acoustic Piston Slap Vibration Spike (High)
10. VVT Cam Timing Lag Error (High)
11. Dyno Inverter IGBT Junction Overheat (Critical)
12. Driveshaft Torsional Vibration Amplitude (High)
"""

def generate_phase5_alarms():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIERED PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE *)")
    lines.append("(* DYNAMIC HIGH/LOW TRIP GATES, DEBOUNCE TIMERS, LATCHING & PRIORITY ESCALATION            *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    lines.append("iActiveAlarmCount := 0;")
    lines.append("")

    alarms = [
        (1,  "Breakaway Torque Overload", "HIGH", "rMeasured_BreakawayTorque_Nm", "Nm"),
        (2,  "Cylinder 1 Compression Low", "LOW", "rCylinderPress_Cyl1", "bar"),
        (3,  "Cylinder 2 Compression Low", "LOW", "rCylinderPress_Cyl2", "bar"),
        (4,  "Cylinder 3 Compression Low", "LOW", "rCylinderPress_Cyl3", "bar"),
        (5,  "Cylinder 4 Compression Low", "LOW", "rCylinderPress_Cyl4", "bar"),
        (6,  "Cylinder Compression Imbalance Max", "HIGH", "rMeasured_Compression_Imbal_bar", "bar"),
        (7,  "Main Lubrication Oil Gallery Pressure Low", "LOW", "rVoted_OilGalleryPress_bar", "bar"),
        (8,  "Acoustic Rod Knock Vibration Spike", "HIGH", "aAcoustic_Band_Energy[3]", "g"),
        (9,  "Acoustic Piston Slap Vibration Spike", "HIGH", "aAcoustic_Band_Energy[4]", "g"),
        (10, "VVT Cam Timing Lag Error", "HIGH", "rMeasured_VVT_PhaseError_deg", "deg"),
        (11, "Dyno Inverter IGBT Junction Overheat", "HIGH", "rDynoInverter_IGBT_Temp", "deg C"),
        (12, "Driveshaft Torsional Vibration Amplitude", "HIGH", "ABS(rVoted_TorqueFlange_Nm)", "Nm")
    ]

    for a_id, desc, mode, pv, unit in alarms:
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM {a_id}: {desc.upper()} [{unit}] — TRIP TYPE: {mode} *)")
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        
        if mode == "HIGH":
            lines.append(f"IF ({pv} > aAlarm_TripVal[{a_id}]) THEN")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := aAlarm_ElapsedOn[{a_id}] + T#1MS;")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := T#0MS;")
            lines.append(f"    IF aAlarm_ElapsedOn[{a_id}] >= aAlarm_TimerOn[{a_id}] THEN")
            lines.append(f"        aAlarm_Active[{a_id}] := TRUE;")
            lines.append(f"        aAlarm_Latched[{a_id}] := TRUE;")
            lines.append(f"        IF aAlarm_Priority[{a_id}] >= 4 THEN")
            lines.append(f"            bCriticalSafetyTrip := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({pv} < (aAlarm_TripVal[{a_id}] - aAlarm_Hysteresis[{a_id}])) THEN")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := aAlarm_ElapsedOff[{a_id}] + T#1MS;")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := T#0MS;")
            lines.append(f"    IF aAlarm_ElapsedOff[{a_id}] >= aAlarm_TimerOff[{a_id}] THEN")
            lines.append(f"        aAlarm_Active[{a_id}] := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := T#0MS;")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := T#0MS;")
            lines.append(f"END_IF;")
        else: # LOW
            lines.append(f"(* Only evaluate low threshold if dyno is actually running *)")
            lines.append(f"IF (iPackML_State >= 5) AND ({pv} < aAlarm_TripVal[{a_id}]) THEN")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := aAlarm_ElapsedOn[{a_id}] + T#1MS;")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := T#0MS;")
            lines.append(f"    IF aAlarm_ElapsedOn[{a_id}] >= aAlarm_TimerOn[{a_id}] THEN")
            lines.append(f"        aAlarm_Active[{a_id}] := TRUE;")
            lines.append(f"        aAlarm_Latched[{a_id}] := TRUE;")
            lines.append(f"        IF aAlarm_Priority[{a_id}] >= 4 THEN")
            lines.append(f"            bCriticalSafetyTrip := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({pv} > (aAlarm_TripVal[{a_id}] + aAlarm_Hysteresis[{a_id}])) OR (iPackML_State < 5) THEN")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := aAlarm_ElapsedOff[{a_id}] + T#1MS;")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := T#0MS;")
            lines.append(f"    IF aAlarm_ElapsedOff[{a_id}] >= aAlarm_TimerOff[{a_id}] THEN")
            lines.append(f"        aAlarm_Active[{a_id}] := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    aAlarm_ElapsedOn[{a_id}] := T#0MS;")
            lines.append(f"    aAlarm_ElapsedOff[{a_id}] := T#0MS;")
            lines.append(f"END_IF;")

        lines.append("")
        lines.append(f"(* Operator Alarm Acknowledgment & Unlatch *)")
        lines.append(f"IF bAckAlarms THEN")
        lines.append(f"    aAlarm_Acked[{a_id}] := TRUE;")
        lines.append(f"    IF NOT aAlarm_Active[{a_id}] THEN")
        lines.append(f"        aAlarm_Latched[{a_id}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF aAlarm_Latched[{a_id}] THEN")
        lines.append(f"    iActiveAlarmCount := iActiveAlarmCount + 1;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase5_alarms()
    print(f"Phase 5 Alarms generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
