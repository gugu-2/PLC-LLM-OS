# scratch/selective_soldering_multi/alarms_builder.py
# -*- coding: utf-8 -*-
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine (24 Channels).
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS                          *)")
    a("(* ==================================================================================================================== *)")
    a("(* Comprehensive 24-channel process alarm monitoring engine with:                                                      *)")
    a("(*   - Multi-tier thresholds: Emergency High-High (HH), Low-Low (LL), High (H), and Low (L)                             *)")
    a("(*   - Non-linear deadband hysteresis to prevent relay chattering near trip boundaries                                  *)")
    a("(*   - Individual asymmetric pickup (ON) and dropout (OFF) debounce timers                                              *)")
    a("(*   - Unacknowledged alarm latching with operator reset command arbitration                                            *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Reset master flags each cycle
    a("(* Master Alarm Accumulator Initializations *)")
    a("bCriticalAlarmLatched := FALSE;")
    a("bWarningAlarmActive := FALSE;")
    a("")

    alarms_cfg = [
        # Channels 1-4: Pot 1 Wave Height
        {"ch": 1, "name": "Pot 1 Wave Height Critical Positive High-High Trip",
         "val": "rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm", "typ": "HI",
         "lim": "rAlarm_Wave1_Height_HH_mm", "db": "rAlarm_Wave1_Height_Deadband_mm",
         "on_t": "0.100", "off_t": "0.200", "crit": True},
        {"ch": 2, "name": "Pot 1 Wave Height Critical Negative Low-Low Trip",
         "val": "rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm", "typ": "LO",
         "lim": "rAlarm_Wave1_Height_LL_mm", "db": "rAlarm_Wave1_Height_Deadband_mm",
         "on_t": "0.100", "off_t": "0.200", "crit": True},
        {"ch": 3, "name": "Pot 1 Wave Height High Warning Deviation",
         "val": "rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm", "typ": "HI",
         "lim": "rAlarm_Wave1_Height_H_mm", "db": "rAlarm_Wave1_Height_Deadband_mm",
         "on_t": "0.250", "off_t": "0.350", "crit": False},
        {"ch": 4, "name": "Pot 1 Wave Height Low Warning Deviation",
         "val": "rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm", "typ": "LO",
         "lim": "rAlarm_Wave1_Height_L_mm", "db": "rAlarm_Wave1_Height_Deadband_mm",
         "on_t": "0.250", "off_t": "0.350", "crit": False},

        # Channels 5-8: Pot 2 Wave Height
        {"ch": 5, "name": "Pot 2 Wave Height Critical Positive High-High Trip",
         "val": "rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm", "typ": "HI",
         "lim": "rAlarm_Wave2_Height_HH_mm", "db": "rAlarm_Wave2_Height_Deadband_mm",
         "on_t": "0.100", "off_t": "0.200", "crit": True},
        {"ch": 6, "name": "Pot 2 Wave Height Critical Negative Low-Low Trip",
         "val": "rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm", "typ": "LO",
         "lim": "rAlarm_Wave2_Height_LL_mm", "db": "rAlarm_Wave2_Height_Deadband_mm",
         "on_t": "0.100", "off_t": "0.200", "crit": True},
        {"ch": 7, "name": "Pot 2 Wave Height High Warning Deviation",
         "val": "rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm", "typ": "HI",
         "lim": "rAlarm_Wave2_Height_H_mm", "db": "rAlarm_Wave2_Height_Deadband_mm",
         "on_t": "0.250", "off_t": "0.350", "crit": False},
        {"ch": 8, "name": "Pot 2 Wave Height Low Warning Deviation",
         "val": "rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm", "typ": "LO",
         "lim": "rAlarm_Wave2_Height_L_mm", "db": "rAlarm_Wave2_Height_Deadband_mm",
         "on_t": "0.250", "off_t": "0.350", "crit": False},

        # Channels 9-12: Pot 1 Temperature
        {"ch": 9, "name": "Pot 1 SAC305 Temperature Critical High-High Trip",
         "val": "rVoted_Pot1_Temperature_degC", "typ": "HI",
         "lim": "rAlarm_Pot1_Temp_HH_degC", "db": "rAlarm_Pot1_Temp_Deadband_degC",
         "on_t": "0.400", "off_t": "0.800", "crit": True},
        {"ch": 10, "name": "Pot 1 SAC305 Temperature Critical Low-Low Trip",
         "val": "rVoted_Pot1_Temperature_degC", "typ": "LO",
         "lim": "rAlarm_Pot1_Temp_LL_degC", "db": "rAlarm_Pot1_Temp_Deadband_degC",
         "on_t": "0.400", "off_t": "0.800", "crit": True},
        {"ch": 11, "name": "Pot 1 SAC305 Temperature High Warning",
         "val": "rVoted_Pot1_Temperature_degC", "typ": "HI",
         "lim": "rAlarm_Pot1_Temp_H_degC", "db": "rAlarm_Pot1_Temp_Deadband_degC",
         "on_t": "0.800", "off_t": "1.200", "crit": False},
        {"ch": 12, "name": "Pot 1 SAC305 Temperature Low Warning",
         "val": "rVoted_Pot1_Temperature_degC", "typ": "LO",
         "lim": "rAlarm_Pot1_Temp_L_degC", "db": "rAlarm_Pot1_Temp_Deadband_degC",
         "on_t": "0.800", "off_t": "1.200", "crit": False},

        # Channels 13-16: Pot 2 Temperature
        {"ch": 13, "name": "Pot 2 SN100C Temperature Critical High-High Trip",
         "val": "rVoted_Pot2_Temperature_degC", "typ": "HI",
         "lim": "rAlarm_Pot2_Temp_HH_degC", "db": "rAlarm_Pot2_Temp_Deadband_degC",
         "on_t": "0.400", "off_t": "0.800", "crit": True},
        {"ch": 14, "name": "Pot 2 SN100C Temperature Critical Low-Low Trip",
         "val": "rVoted_Pot2_Temperature_degC", "typ": "LO",
         "lim": "rAlarm_Pot2_Temp_LL_degC", "db": "rAlarm_Pot2_Temp_Deadband_degC",
         "on_t": "0.400", "off_t": "0.800", "crit": True},
        {"ch": 15, "name": "Pot 2 SN100C Temperature High Warning",
         "val": "rVoted_Pot2_Temperature_degC", "typ": "HI",
         "lim": "rAlarm_Pot2_Temp_H_degC", "db": "rAlarm_Pot2_Temp_Deadband_degC",
         "on_t": "0.800", "off_t": "1.200", "crit": False},
        {"ch": 16, "name": "Pot 2 SN100C Temperature Low Warning",
         "val": "rVoted_Pot2_Temperature_degC", "typ": "LO",
         "lim": "rAlarm_Pot2_Temp_L_degC", "db": "rAlarm_Pot2_Temp_Deadband_degC",
         "on_t": "0.800", "off_t": "1.200", "crit": False},

        # Channels 17-18: Nitrogen Oxygen
        {"ch": 17, "name": "Nitrogen Tunnel Residual Oxygen High-High Critical Trip",
         "val": "rVoted_N2_Oxygen_ppm", "typ": "HI",
         "lim": "rAlarm_N2_Oxygen_HH_ppm", "db": "rAlarm_N2_Oxygen_Deadband_ppm",
         "on_t": "0.500", "off_t": "1.000", "crit": True},
        {"ch": 18, "name": "Nitrogen Tunnel Residual Oxygen High Warning",
         "val": "rVoted_N2_Oxygen_ppm", "typ": "HI",
         "lim": "rAlarm_N2_Oxygen_H_ppm", "db": "rAlarm_N2_Oxygen_Deadband_ppm",
         "on_t": "1.000", "off_t": "1.500", "crit": False},

        # Channels 19-22: PCB Preheat Temperature
        {"ch": 19, "name": "PCB Preheat Joint Temperature Critical Over-Temp High-High",
         "val": "rVoted_Preheat_Temp_degC", "typ": "HI",
         "lim": "rAlarm_Preheat_Temp_HH_degC", "db": "rAlarm_Preheat_Temp_Deadband_degC",
         "on_t": "0.300", "off_t": "0.600", "crit": True},
        {"ch": 20, "name": "PCB Preheat Joint Temperature High Warning",
         "val": "rVoted_Preheat_Temp_degC", "typ": "HI",
         "lim": "rAlarm_Preheat_Temp_H_degC", "db": "rAlarm_Preheat_Temp_Deadband_degC",
         "on_t": "0.600", "off_t": "1.000", "crit": False},
        {"ch": 21, "name": "PCB Preheat Joint Temperature Low Warning",
         "val": "rVoted_Preheat_Temp_degC", "typ": "LO",
         "lim": "rAlarm_Preheat_Temp_L_degC", "db": "rAlarm_Preheat_Temp_Deadband_degC",
         "on_t": "0.800", "off_t": "1.200", "crit": False},
        {"ch": 22, "name": "PCB Preheat Joint Temperature Critical Low Soak Trip",
         "val": "rVoted_Preheat_Temp_degC", "typ": "LO",
         "lim": "rAlarm_Preheat_Temp_LL_degC", "db": "rAlarm_Preheat_Temp_Deadband_degC",
         "on_t": "0.400", "off_t": "0.800", "crit": True},

        # Channels 23-24: Micro-Fluxer Pressure
        {"ch": 23, "name": "Drop-Jet Fluid Manifold High-High Pressure Trip",
         "val": "rVoted_Flux_Pressure_bar", "typ": "HI",
         "lim": "rAlarm_Flux_Pressure_HH_bar", "db": "rAlarm_Flux_Pressure_Deadband_bar",
         "on_t": "0.200", "off_t": "0.400", "crit": True},
        {"ch": 24, "name": "Drop-Jet Fluid Manifold Low-Low Starvation Trip",
         "val": "rVoted_Flux_Pressure_bar", "typ": "LO",
         "lim": "rAlarm_Flux_Pressure_LL_bar", "db": "rAlarm_Flux_Pressure_Deadband_bar",
         "on_t": "0.200", "off_t": "0.400", "crit": True}
    ]

    for item in alarms_cfg:
        ch = item["ch"]
        name = item["name"]
        val = item["val"]
        typ = item["typ"]
        lim = item["lim"]
        db = item["db"]
        on_t = item["on_t"]
        off_t = item["off_t"]
        crit = item["crit"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM CHANNEL {ch}: {name.upper()} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        
        # Deadband Hysteresis Evaluation
        if typ == "HI":
            a(f"IF (bAlarm_RawCondition_Ch{ch}) THEN")
            a(f"    (* Currently Active: Check if value drops below trip limit minus hysteresis deadband *)")
            a(f"    IF (({val}) <= ({lim} - {db})) THEN")
            a(f"        bAlarm_RawCondition_Ch{ch} := FALSE;")
            a(f"    END_IF;")
            a(f"ELSE")
            a(f"    (* Currently Inactive: Check if value exceeds high trip limit *)")
            a(f"    IF (({val}) >= {lim}) THEN")
            a(f"        bAlarm_RawCondition_Ch{ch} := TRUE;")
            a(f"    END_IF;")
            a(f"END_IF;")
        else: # LO
            a(f"IF (bAlarm_RawCondition_Ch{ch}) THEN")
            a(f"    (* Currently Active: Check if value rises above low trip limit plus hysteresis deadband *)")
            a(f"    IF (({val}) >= ({lim} + {db})) THEN")
            a(f"        bAlarm_RawCondition_Ch{ch} := FALSE;")
            a(f"    END_IF;")
            a(f"ELSE")
            a(f"    (* Currently Inactive: Check if value falls below low trip limit *)")
            a(f"    IF (({val}) <= {lim}) THEN")
            a(f"        bAlarm_RawCondition_Ch{ch} := TRUE;")
            a(f"    END_IF;")
            a(f"END_IF;")

        # Asymmetric Debounce Filtering
        a(f"IF (bAlarm_RawCondition_Ch{ch}) THEN")
        a(f"    rAlarm_OffDebounceTimer_Ch{ch} := 0.0;")
        a(f"    rAlarm_OnDebounceTimer_Ch{ch} := rAlarm_OnDebounceTimer_Ch{ch} + (rControllerScanPeriodMs / 1000.0);")
        a(f"    IF (rAlarm_OnDebounceTimer_Ch{ch} >= {on_t}) THEN")
        a(f"        bAlarm_DebouncedActive_Ch{ch} := TRUE;")
        a(f"        bAlarm_Latched_Ch{ch} := TRUE; (* Latch alarm *)")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rAlarm_OnDebounceTimer_Ch{ch} := 0.0;")
        a(f"    rAlarm_OffDebounceTimer_Ch{ch} := rAlarm_OffDebounceTimer_Ch{ch} + (rControllerScanPeriodMs / 1000.0);")
        a(f"    IF (rAlarm_OffDebounceTimer_Ch{ch} >= {off_t}) THEN")
        a(f"        bAlarm_DebouncedActive_Ch{ch} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")

        # Operator Acknowledge & Unlatch Arbitration
        a(f"IF ((bResetAllFaultsCmd OR bAlarm_AcknowledgeCmd_Ch{ch}) AND (NOT bAlarm_DebouncedActive_Ch{ch})) THEN")
        a(f"    bAlarm_Latched_Ch{ch} := FALSE;")
        a(f"END_IF;")

        # Master Severity Aggregation
        if crit:
            a(f"IF (bAlarm_Latched_Ch{ch}) THEN")
            a(f"    bCriticalAlarmLatched := TRUE;")
            a(f"END_IF;")
        else:
            a(f"IF (bAlarm_Latched_Ch{ch}) THEN")
            a(f"    bWarningAlarmActive := TRUE;")
            a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Generated Phase 5 Alarms: {len(content):,} characters, {len(content.splitlines()):,} lines")
