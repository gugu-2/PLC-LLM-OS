"""
Module: p6_alarms.py
Generates Phase 5 of execution: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix
16 critical process tags, each evaluated for HH, H, L, LL trips with deadband hysteresis,
debounce dwell timers, operator acknowledgement, and bitfield packing into dwAlarmWord1..8.
"""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX                                   *)")
    lines.append("(* HIGH-HIGH (HH), HIGH (H), LOW (L), LOW-LOW (LL) WITH DEADBAND HYSTERESIS & DEBOUNCE     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("bGroupFaultActive := FALSE;")
    lines.append("bHighPriorityAlarmActive := FALSE;")
    lines.append("")

    alarm_configs = [
        {"tag": "DiePress", "val": "rTMR_MeltPressDie_VotedVal", "desc": "DIE HEAD MELT PRESSURE", "unit": "bar", "t_trip": 200, "t_warn": 500},
        {"tag": "SuctPress", "val": "rTMR_MeltPressSuct_VotedVal", "desc": "GEAR PUMP SUCTION MELT PRESSURE", "unit": "bar", "t_trip": 200, "t_warn": 500},
        {"tag": "MeltTempZ8", "val": "rTMR_MeltTempZ8_VotedVal", "desc": "BARREL ZONE 8 MELT TEMPERATURE", "unit": "deg C", "t_trip": 500, "t_warn": 1000},
        {"tag": "DieAdapterTemp", "val": "rBarrelZ12_ActTemp", "desc": "DIE ADAPTER HEATER TEMPERATURE", "unit": "deg C", "t_trip": 500, "t_warn": 1000},
        {"tag": "MotorTorque", "val": "rTMR_MotorTorque_VotedVal", "desc": "MAIN MOTOR TORQUE ESTIMATION", "unit": "Nm", "t_trip": 150, "t_warn": 400},
        {"tag": "ScrewSpeedDev", "val": "ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd)", "desc": "SCREW SPEED DEVIATION", "unit": "rpm", "t_trip": 300, "t_warn": 800},
        {"tag": "VacuumPress", "val": "rTMR_VacuumPress_VotedVal", "desc": "VACUUM VENT HEADER PRESSURE", "unit": "mbar", "t_trip": 500, "t_warn": 1000},
        {"tag": "Feed1RateDev", "val": "ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd)", "desc": "FEEDER 1 RESIN DOSING ERROR", "unit": "kg/h", "t_trip": 400, "t_warn": 800},
        {"tag": "Feed2RateDev", "val": "ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd)", "desc": "FEEDER 2 GLASS FIBER ERROR", "unit": "kg/h", "t_trip": 400, "t_warn": 800},
        {"tag": "Feed3RateDev", "val": "ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd)", "desc": "FEEDER 3 LIQUID ADDITIVE ERROR", "unit": "kg/h", "t_trip": 400, "t_warn": 800},
        {"tag": "ThroatWaterTemp", "val": "rFeedThroat_WaterTemp", "desc": "FEED THROAT WATER TEMPERATURE", "unit": "deg C", "t_trip": 300, "t_warn": 600},
        {"tag": "ThroatWaterFlow", "val": "rFeedThroat_WaterFlow", "desc": "FEED THROAT COOLING FLOW", "unit": "l/min", "t_trip": 250, "t_warn": 500},
        {"tag": "PelletWaterTemp", "val": "rPelletWater_ActTemp", "desc": "PELLET WATER TEMPERATURE", "unit": "deg C", "t_trip": 500, "t_warn": 1000},
        {"tag": "PelletWaterFlow", "val": "rPelletWater_ActFlow", "desc": "PELLET WATER CIRCULATION FLOW", "unit": "m3/h", "t_trip": 300, "t_warn": 600},
        {"tag": "SEI_SpecificEnergy", "val": "rEst_SpecificEnergySEI", "desc": "SPECIFIC ENERGY INPUT SEI", "unit": "kWh/kg", "t_trip": 500, "t_warn": 1000},
        {"tag": "GearPumpTorque", "val": "rGearPump_ActTorque", "desc": "GEAR PUMP SHAFT TORQUE", "unit": "Nm", "t_trip": 200, "t_warn": 500}
    ]

    for item in alarm_configs:
        tag = item["tag"]
        val = item["val"]
        desc = item["desc"]
        unit = item["unit"]
        t_trip = item["t_trip"]
        t_warn = item["t_warn"]

        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ISA-18.2 ALARM DETECTOR: {desc} [{unit}] *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        
        # High-High (HH) Evaluation
        lines.append(f"(* Tier 1: High-High (HH) Critical Limit Trip *)")
        lines.append(f"IF ({val} >= rALM_{tag}_HH_Limit) THEN")
        lines.append(f"    tALM_{tag}_DebounceHH := tALM_{tag}_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tALM_{tag}_DebounceHH >= T#{t_trip}ms) THEN")
        lines.append(f"        bALM_{tag}_ActiveHH := TRUE;")
        lines.append(f"        bALM_{tag}_AckHH := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({val} <= (rALM_{tag}_HH_Limit - rALM_{tag}_Deadband)) THEN")
        lines.append(f"    tALM_{tag}_DebounceHH := T#0ms;")
        lines.append(f"    bALM_{tag}_ActiveHH := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # High (H) Evaluation
        lines.append(f"(* Tier 2: High (H) Advisory Warning Alert *)")
        lines.append(f"IF ({val} >= rALM_{tag}_H_Limit) AND ({val} < rALM_{tag}_HH_Limit) THEN")
        lines.append(f"    tALM_{tag}_DebounceH := tALM_{tag}_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tALM_{tag}_DebounceH >= T#{t_warn}ms) THEN")
        lines.append(f"        bALM_{tag}_ActiveH := TRUE;")
        lines.append(f"        bALM_{tag}_AckH := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({val} <= (rALM_{tag}_H_Limit - rALM_{tag}_Deadband)) THEN")
        lines.append(f"    tALM_{tag}_DebounceH := T#0ms;")
        lines.append(f"    bALM_{tag}_ActiveH := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Low (L) Evaluation
        lines.append(f"(* Tier 3: Low (L) Advisory Warning Alert *)")
        lines.append(f"IF ({val} <= rALM_{tag}_L_Limit) AND ({val} > rALM_{tag}_LL_Limit) THEN")
        lines.append(f"    tALM_{tag}_DebounceL := tALM_{tag}_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tALM_{tag}_DebounceL >= T#{t_warn}ms) THEN")
        lines.append(f"        bALM_{tag}_ActiveL := TRUE;")
        lines.append(f"        bALM_{tag}_AckL := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({val} >= (rALM_{tag}_L_Limit + rALM_{tag}_Deadband)) THEN")
        lines.append(f"    tALM_{tag}_DebounceL := T#0ms;")
        lines.append(f"    bALM_{tag}_ActiveL := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Low-Low (LL) Evaluation
        lines.append(f"(* Tier 4: Low-Low (LL) Critical Limit Trip *)")
        lines.append(f"IF ({val} <= rALM_{tag}_LL_Limit) THEN")
        lines.append(f"    tALM_{tag}_DebounceLL := tALM_{tag}_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tALM_{tag}_DebounceLL >= T#{t_trip}ms) THEN")
        lines.append(f"        bALM_{tag}_ActiveLL := TRUE;")
        lines.append(f"        bALM_{tag}_AckLL := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({val} >= (rALM_{tag}_LL_Limit + rALM_{tag}_Deadband)) THEN")
        lines.append(f"    tALM_{tag}_DebounceLL := T#0ms;")
        lines.append(f"    bALM_{tag}_ActiveLL := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Collective Trip Accumulation
        lines.append(f"IF bALM_{tag}_ActiveHH OR bALM_{tag}_ActiveLL THEN")
        lines.append(f"    bHighPriorityAlarmActive := TRUE;")
        lines.append(f"    bGroupFaultActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveH OR bALM_{tag}_ActiveL THEN")
        lines.append(f"    bGroupFaultActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    # Bit-packing into dwAlarmWord1..8
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* BIT-PACKING 16 ALARM TAGS INTO 32-BIT REGISTERS dwAlarmWord1..8                          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    # Tags 0..7 -> dwAlarmWord1 (HH/H/L/LL active)
    # Tags 8..15 -> dwAlarmWord2
    # Tags 0..7 Unack -> dwAlarmWord3
    # Tags 8..15 Unack -> dwAlarmWord4
    lines.append("dwAlarmWord1 := 16#00000000;")
    for idx in range(8):
        tag = alarm_configs[idx]["tag"]
        shift = idx * 4
        lines.append(f"IF bALM_{tag}_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, {shift}); END_IF;")
    lines.append("")

    lines.append("dwAlarmWord2 := 16#00000000;")
    for idx in range(8, 16):
        tag = alarm_configs[idx]["tag"]
        shift = (idx - 8) * 4
        lines.append(f"IF bALM_{tag}_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, {shift}); END_IF;")
        lines.append(f"IF bALM_{tag}_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, {shift}); END_IF;")
    lines.append("")

    lines.append("dwAlarmWord3 := 16#00000000;")
    for idx in range(8):
        tag = alarm_configs[idx]["tag"]
        shift = idx * 4
        lines.append(f"IF NOT bALM_{tag}_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, {shift}); END_IF;")
    lines.append("")

    lines.append("dwAlarmWord4 := 16#00000000;")
    for idx in range(8, 16):
        tag = alarm_configs[idx]["tag"]
        shift = (idx - 8) * 4
        lines.append(f"IF NOT bALM_{tag}_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, {shift}); END_IF;")
        lines.append(f"IF NOT bALM_{tag}_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, {shift}); END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    st_text = generate_p6_alarms()
    print(f"P6 generated. Length: {len(st_text)} characters, Lines: {st_text.count(chr(10)) + 1}")
