# scratch/thermoforming_multistation/gen_p6_alarms.py
"""
Part 6: Phase 6 — ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
Asset: High-Speed Multi-Station Continuous Inline Thermoforming Packaging Machine
Block: FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug
"""

def generate_part6():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE")
    a(" * ====================================================================================================================")
    a(" * Alarm Architecture Overview:")
    a(" *   16 Critical Process Parameters monitored with 4-tier trip points (HH, H, L, LL):")
    a(" *     HH (High-High): Critical Emergency Trip -> Immediate machine safe abort")
    a(" *     H  (High): Advisory Process Warning -> Non-aborting operator alert")
    a(" *     L  (Low):  Advisory Process Warning -> Non-aborting operator alert")
    a(" *     LL (Low-Low):  Critical Emergency Trip -> Immediate machine safe abort")
    a(" *   Every alarm trip incorporates:")
    a(" *     - Explicit deadband hysteresis to prevent chatter at trip thresholds")
    a(" *     - Continuous debounce persistence timers (TON)")
    a(" *     - Latching trip registers requiring operator manual reset / acknowledgment")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    alarms = [
        {"id": 1, "name": "Sheet Core Polymer Temperature", "pv": "rEstimated_SheetCoreTemp_degC", "unit": "deg C", "hh": "168.0", "h": "156.0", "l": "130.0", "ll": "118.0", "db": "1.50", "ton": "0.100"},
        {"id": 2, "name": "Sheet Thermal Sag Deflection", "pv": "rVoted_SheetSag_mm", "unit": "mm", "hh": "42.0", "h": "32.0", "l": "4.0", "ll": "0.0", "db": "1.00", "ton": "0.080"},
        {"id": 3, "name": "Mold Clamping Tonnage Lockup Force", "pv": "rVoted_ClampTonnage_kN", "unit": "kN", "hh": "840.0", "h": "810.0", "l": "660.0", "ll": "580.0", "db": "8.00", "ton": "0.040"},
        {"id": 4, "name": "Cavity Dynamic Forming Air Pressure", "pv": "rVoted_CavityPressure_bar", "unit": "bar", "hh": "8.20", "h": "7.20", "l": "5.20", "ll": "4.20", "db": "0.15", "ton": "0.020"},
        {"id": 5, "name": "Forming Vacuum Evacuation Level", "pv": "rPneumatics_VacuumTankPressure_bar", "unit": "bar", "hh": "-0.55", "h": "-0.72", "l": "-0.95", "ll": "-0.99", "db": "0.03", "ton": "0.050"},
        {"id": 6, "name": "Plug Assist Plunge Reaction Force", "pv": "rPlugAssist_MotorForce_N", "unit": "N", "hh": "2400.0", "h": "1950.0", "l": "100.0", "ll": "0.0", "db": "50.00", "ton": "0.030"},
        {"id": 7, "name": "Pin Chain Index Pitch Feed Error", "pv": "rTMR_Triad6_DiffAB", "unit": "mm", "hh": "2.20", "h": "1.10", "l": "-1.10", "ll": "-2.20", "db": "0.20", "ton": "0.025"},
        {"id": 8, "name": "Trim Press Cutting Shear Force", "pv": "rTrimPress_ActualCuttingForce_kN", "unit": "kN", "hh": "430.0", "h": "385.0", "l": "80.0", "ll": "30.0", "db": "12.00", "ton": "0.030"},
        {"id": 9, "name": "Roll Unwind Web Tension", "pv": "rUnwind_WebTension_N", "unit": "N", "hh": "520.0", "h": "420.0", "l": "80.0", "ll": "35.0", "db": "15.00", "ton": "0.100"},
        {"id": 10, "name": "Granulator Scrap Chopper Motor Current", "pv": "rGranulator_MotorCurrent_A", "unit": "A", "hh": "38.0", "h": "32.0", "l": "1.5", "ll": "0.0", "db": "1.00", "ton": "0.250"},
        {"id": 11, "name": "Main Factory Air Supply Header Pressure", "pv": "rPneumatics_MainHeaderPressure_bar", "unit": "bar", "hh": "10.2", "h": "9.2", "l": "6.2", "ll": "5.2", "db": "0.20", "ton": "0.150"},
        {"id": 12, "name": "Upper Tool Cooling Chilled Water Temp", "pv": "rTCU_UpperTool_WaterInletTemp_degC", "unit": "deg C", "hh": "32.0", "h": "26.0", "l": "12.0", "ll": "8.0", "db": "1.00", "ton": "0.300"},
        {"id": 13, "name": "Lower Tool Cooling Chilled Water Temp", "pv": "rTCU_LowerTool_WaterInletTemp_degC", "unit": "deg C", "hh": "32.0", "h": "26.0", "l": "12.0", "ll": "8.0", "db": "1.00", "ton": "0.300"},
        {"id": 14, "name": "Upper Tool Cooling Water Flow Rate", "pv": "rTCU_UpperTool_WaterFlowRate_Lmin", "unit": "L/min", "hh": "110.0", "h": "90.0", "l": "35.0", "ll": "18.0", "db": "3.00", "ton": "0.200"},
        {"id": 15, "name": "Lower Tool Cooling Water Flow Rate", "pv": "rTCU_LowerTool_WaterFlowRate_Lmin", "unit": "L/min", "hh": "110.0", "h": "90.0", "l": "35.0", "ll": "18.0", "db": "3.00", "ton": "0.200"},
        {"id": 16, "name": "Mold Platen Parallelism Skew Error", "pv": "rUpperPlaten_ActualPosition_mm", "unit": "mm", "hh": "0.45", "h": "0.25", "l": "-0.25", "ll": "-0.45", "db": "0.05", "ton": "0.040"}
    ]

    for al in alarms:
        aid = al["id"]
        aname = al["name"]
        pv = al["pv"]
        unit = al["unit"]
        hh = al["hh"]
        h = al["h"]
        l = al["l"]
        ll = al["ll"]
        db = al["db"]
        ton = al["ton"]

        a(f"(* ----------------------------------------------------------------------------------------------------------------")
        a(f" * ALARM {aid:02d}: {aname.upper()} [{unit}]")
        a(f" * ---------------------------------------------------------------------------------------------------------------- *)")
        
        # High-High Trip
        a(f"(* High-High Trip Debounce & Deadband Logic *)")
        a(f"IF ({pv} >= {hh}) THEN")
        a(f"    rAlarm{aid:02d}_TimerHH_s := rAlarm{aid:02d}_TimerHH_s + rCycleClockDeltaT_s;")
        a(f"ELSIF ({pv} < ({hh} - {db})) THEN")
        a(f"    rAlarm{aid:02d}_TimerHH_s := 0.0;")
        a(f"END_IF;")
        a(f"IF rAlarm{aid:02d}_TimerHH_s >= {ton} THEN")
        a(f"    bAlarm{aid:02d}_TripHH := TRUE;")
        a(f"    bSystemFaultActive := TRUE; (* Critical trip abort *)")
        a(f"END_IF;")
        a("")

        # High Warning
        a(f"(* High Advisory Warning Debounce & Deadband Logic *)")
        a(f"IF ({pv} >= {h}) AND ({pv} < {hh}) THEN")
        a(f"    rAlarm{aid:02d}_TimerH_s := rAlarm{aid:02d}_TimerH_s + rCycleClockDeltaT_s;")
        a(f"ELSIF ({pv} < ({h} - {db})) THEN")
        a(f"    rAlarm{aid:02d}_TimerH_s := 0.0;")
        a(f"END_IF;")
        a(f"IF rAlarm{aid:02d}_TimerH_s >= {ton} THEN")
        a(f"    bAlarm{aid:02d}_TripH := TRUE;")
        a(f"    bSystemWarningActive := TRUE;")
        a(f"END_IF;")
        a("")

        # Low Warning
        a(f"(* Low Advisory Warning Debounce & Deadband Logic *)")
        a(f"IF ({pv} <= {l}) AND ({pv} > {ll}) THEN")
        a(f"    rAlarm{aid:02d}_TimerL_s := rAlarm{aid:02d}_TimerL_s + rCycleClockDeltaT_s;")
        a(f"ELSIF ({pv} > ({l} + {db})) THEN")
        a(f"    rAlarm{aid:02d}_TimerL_s := 0.0;")
        a(f"END_IF;")
        a(f"IF rAlarm{aid:02d}_TimerL_s >= {ton} THEN")
        a(f"    bAlarm{aid:02d}_TripL := TRUE;")
        a(f"    bSystemWarningActive := TRUE;")
        a(f"END_IF;")
        a("")

        # Low-Low Trip
        a(f"(* Low-Low Trip Debounce & Deadband Logic *)")
        a(f"IF ({pv} <= {ll}) THEN")
        a(f"    rAlarm{aid:02d}_TimerLL_s := rAlarm{aid:02d}_TimerLL_s + rCycleClockDeltaT_s;")
        a(f"ELSIF ({pv} > ({ll} + {db})) THEN")
        a(f"    rAlarm{aid:02d}_TimerLL_s := 0.0;")
        a(f"END_IF;")
        a(f"IF rAlarm{aid:02d}_TimerLL_s >= {ton} THEN")
        a(f"    bAlarm{aid:02d}_TripLL := TRUE;")
        a(f"    bSystemFaultActive := TRUE; (* Critical trip abort *)")
        a(f"END_IF;")
        a("")

        # Operator Fault Reset Handshake
        a(f"(* Operator Alarm Reset & Acknowledgment Handshake *)")
        a(f"IF bResetSystemFaults THEN")
        a(f"    bAlarm{aid:02d}_TripHH := FALSE;")
        a(f"    bAlarm{aid:02d}_TripH  := FALSE;")
        a(f"    bAlarm{aid:02d}_TripL  := FALSE;")
        a(f"    bAlarm{aid:02d}_TripLL := FALSE;")
        a(f"    bAlarm{aid:02d}_Ack    := TRUE;")
        a(f"    rAlarm{aid:02d}_TimerHH_s := 0.0;")
        a(f"    rAlarm{aid:02d}_TimerH_s  := 0.0;")
        a(f"    rAlarm{aid:02d}_TimerL_s  := 0.0;")
        a(f"    rAlarm{aid:02d}_TimerLL_s := 0.0;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part6()
    print(f"Generated Part 6: {len(s):,} characters, {s.count(chr(10))+1:,} lines")
