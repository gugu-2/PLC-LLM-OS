#!/usr/bin/env python3
"""
gen_part9_isa182_alarms.py
Generates part9_isa182_alarms.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Contains:
- Phase 8: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix across 16 Channels
- 4 Tiers per Channel: High-High (HH), High (H), Low (L), Low-Low (LL)
- Deadband Hysteresis to Prevent Nuisance Alarm Chattering
- Configurable Assertion/De-assertion Debounce Timers
- Alarm Aggregation into 4 32-bit Summary Registers (Word 1 to 4)
"""

def generate_part9():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 8: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                *)")
    lines.append("(* 16 Process Channels: Stand Forces, Thickness, Temperature, Looper Tensions, Descaler Pressure       *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    channels = [
        (1, "fF1_TotalRollForce_kN", "Stand F1 Total Roll Force [kN]", 38000.0, 32000.0, 4000.0, 2000.0, 500.0, 4),
        (2, "fF2_TotalRollForce_kN", "Stand F2 Total Roll Force [kN]", 38000.0, 32000.0, 4000.0, 2000.0, 500.0, 4),
        (3, "fF3_TotalRollForce_kN", "Stand F3 Total Roll Force [kN]", 38000.0, 32000.0, 4000.0, 2000.0, 500.0, 4),
        (4, "fF4_TotalRollForce_kN", "Stand F4 Total Roll Force [kN]", 38000.0, 32000.0, 4000.0, 2000.0, 500.0, 4),
        (5, "fF5_TotalRollForce_kN", "Stand F5 Total Roll Force [kN]", 35000.0, 30000.0, 3500.0, 1800.0, 500.0, 4),
        (6, "fF6_TotalRollForce_kN", "Stand F6 Total Roll Force [kN]", 32000.0, 27000.0, 3000.0, 1500.0, 500.0, 4),
        (7, "fF7_TotalRollForce_kN", "Stand F7 Total Roll Force [kN]", 28000.0, 24000.0, 2500.0, 1200.0, 500.0, 4),
        (8, "fExitStripThicknessError_um", "Exit Strip Thickness Deviation [um]", 120.0, 60.0, -60.0, -120.0, 10.0, 3),
        (9, "fExitFinishingTempVoted_degC", "F7 Exit Finishing Delivery Temp [deg C]", 950.0, 925.0, 845.0, 815.0, 15.0, 3),
        (10, "fL1_EstimatedSpecificTension", "Looper L1 Specific Strip Tension [MPa]", 32.0, 26.0, 6.0, 2.5, 1.5, 3),
        (11, "fL2_EstimatedSpecificTension", "Looper L2 Specific Strip Tension [MPa]", 32.0, 26.0, 6.0, 2.5, 1.5, 3),
        (12, "fL3_EstimatedSpecificTension", "Looper L3 Specific Strip Tension [MPa]", 34.0, 28.0, 6.5, 2.5, 1.5, 3),
        (13, "fL4_EstimatedSpecificTension", "Looper L4 Specific Strip Tension [MPa]", 34.0, 28.0, 7.0, 3.0, 1.5, 3),
        (14, "fL5_EstimatedSpecificTension", "Looper L5 Specific Strip Tension [MPa]", 36.0, 30.0, 7.5, 3.5, 1.5, 3),
        (15, "fL6_EstimatedSpecificTension", "Looper L6 Specific Strip Tension [MPa]", 38.0, 32.0, 8.0, 4.0, 1.5, 3),
        (16, "fDescalingHeaderPressure", "Primary High-Pressure Descaler [bar]", 225.0, 210.0, 145.0, 120.0, 8.0, 2),
    ]

    lines.append("nTotalActiveAlarmsCount := 0;")
    lines.append("bAnyCriticalAlarmActive := FALSE;")
    lines.append("")

    for a, sig, desc, hh, h, l, ll, hyst, prio in channels:
        p = f"{a:02d}"
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* CHANNEL #{p}: {desc} *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"fAlarm{p}_MonitoredValue := {sig};")
        lines.append(f"fAlarm{p}_TripLimit_HH   := {hh:.1f};")
        lines.append(f"fAlarm{p}_TripLimit_H    := {h:.1f};")
        lines.append(f"fAlarm{p}_TripLimit_L    := {l:.1f};")
        lines.append(f"fAlarm{p}_TripLimit_LL   := {ll:.1f};")
        lines.append(f"fAlarm{p}_HysteresisBand := {hyst:.1f};")
        lines.append(f"nAlarm{p}_PriorityLevel  := {prio};")
        lines.append("")

        # High-High Alarm
        lines.append(f"(* High-High Critical Trip Evaluation *)")
        lines.append(f"IF fAlarm{p}_MonitoredValue >= fAlarm{p}_TripLimit_HH THEN")
        lines.append(f"    fAlarm{p}_Timer_HH := fAlarm{p}_Timer_HH + fCycleTime_dt;")
        lines.append(f"    IF fAlarm{p}_Timer_HH >= fAlarm{p}_DebounceOnTime THEN")
        lines.append(f"        bAlarm{p}_Active_HH  := TRUE;")
        lines.append(f"        bAlarm{p}_Latched_HH := TRUE;")
        lines.append(f"        bAnyCriticalAlarmActive := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF fAlarm{p}_MonitoredValue < (fAlarm{p}_TripLimit_HH - fAlarm{p}_HysteresisBand) THEN")
        lines.append(f"    fAlarm{p}_Timer_HH := 0.0;")
        lines.append(f"    bAlarm{p}_Active_HH := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # High Warning Alarm
        lines.append(f"(* High Warning Evaluation *)")
        lines.append(f"IF fAlarm{p}_MonitoredValue >= fAlarm{p}_TripLimit_H THEN")
        lines.append(f"    fAlarm{p}_Timer_H := fAlarm{p}_Timer_H + fCycleTime_dt;")
        lines.append(f"    IF fAlarm{p}_Timer_H >= fAlarm{p}_DebounceOnTime THEN")
        lines.append(f"        bAlarm{p}_Active_H := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF fAlarm{p}_MonitoredValue < (fAlarm{p}_TripLimit_H - fAlarm{p}_HysteresisBand) THEN")
        lines.append(f"    fAlarm{p}_Timer_H := 0.0;")
        lines.append(f"    bAlarm{p}_Active_H := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Low Warning Alarm
        lines.append(f"(* Low Warning Evaluation *)")
        lines.append(f"IF fAlarm{p}_MonitoredValue <= fAlarm{p}_TripLimit_L THEN")
        lines.append(f"    fAlarm{p}_Timer_L := fAlarm{p}_Timer_L + fCycleTime_dt;")
        lines.append(f"    IF fAlarm{p}_Timer_L >= fAlarm{p}_DebounceOnTime THEN")
        lines.append(f"        bAlarm{p}_Active_L := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF fAlarm{p}_MonitoredValue > (fAlarm{p}_TripLimit_L + fAlarm{p}_HysteresisBand) THEN")
        lines.append(f"    fAlarm{p}_Timer_L := 0.0;")
        lines.append(f"    bAlarm{p}_Active_L := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Low-Low Critical Alarm
        lines.append(f"(* Low-Low Critical Trip Evaluation *)")
        lines.append(f"IF fAlarm{p}_MonitoredValue <= fAlarm{p}_TripLimit_LL THEN")
        lines.append(f"    fAlarm{p}_Timer_LL := fAlarm{p}_Timer_LL + fCycleTime_dt;")
        lines.append(f"    IF fAlarm{p}_Timer_LL >= fAlarm{p}_DebounceOnTime THEN")
        lines.append(f"        bAlarm{p}_Active_LL := TRUE;")
        lines.append(f"        bAnyCriticalAlarmActive := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF fAlarm{p}_MonitoredValue > (fAlarm{p}_TripLimit_LL + fAlarm{p}_HysteresisBand) THEN")
        lines.append(f"    fAlarm{p}_Timer_LL := 0.0;")
        lines.append(f"    bAlarm{p}_Active_LL := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Latch reset
        lines.append(f"IF bReset THEN")
        lines.append(f"    bAlarm{p}_Latched_HH := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bAlarm{p}_Active_HH OR bAlarm{p}_Active_H OR bAlarm{p}_Active_L OR bAlarm{p}_Active_LL THEN")
        lines.append(f"    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;")
        lines.append(f"END_IF;")
        lines.append("")

    # Summary Registers Bit-packing
    lines.append("(* Assemble ISA-18.2 32-Bit Alarm Summary Words *)")
    lines.append("dwISA182_AlarmSummary_Word1 := 16#00000000; (* Stands F1 to F4 Forces *)")
    lines.append("IF bAlarm01_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000001; END_IF;")
    lines.append("IF bAlarm01_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000002; END_IF;")
    lines.append("IF bAlarm02_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000010; END_IF;")
    lines.append("IF bAlarm02_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000020; END_IF;")
    lines.append("IF bAlarm03_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000100; END_IF;")
    lines.append("IF bAlarm03_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000200; END_IF;")
    lines.append("IF bAlarm04_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00001000; END_IF;")
    lines.append("IF bAlarm04_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00002000; END_IF;")
    lines.append("")

    lines.append("dwISA182_AlarmSummary_Word2 := 16#00000000; (* Stands F5 to F7 & Thickness *)")
    lines.append("IF bAlarm05_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000001; END_IF;")
    lines.append("IF bAlarm06_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000010; END_IF;")
    lines.append("IF bAlarm07_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000100; END_IF;")
    lines.append("IF bAlarm08_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00001000; END_IF;")
    lines.append("IF bAlarm08_Active_LL THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00002000; END_IF;")
    lines.append("")

    lines.append("dwISA182_AlarmSummary_Word3 := 16#00000000; (* Temp, Loopers 1 to 3 *)")
    lines.append("IF bAlarm09_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000001; END_IF;")
    lines.append("IF bAlarm10_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000010; END_IF;")
    lines.append("IF bAlarm11_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000100; END_IF;")
    lines.append("IF bAlarm12_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00001000; END_IF;")
    lines.append("")

    lines.append("dwISA182_AlarmSummary_Word4 := 16#00000000; (* Loopers 4 to 6 & Descaler *)")
    lines.append("IF bAlarm13_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000001; END_IF;")
    lines.append("IF bAlarm14_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000010; END_IF;")
    lines.append("IF bAlarm15_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000100; END_IF;")
    lines.append("IF bAlarm16_Active_LL THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00001000; END_IF;")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part9_isa182_alarms.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part9()
