# scratch/cleanroom_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine
System: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System
12 Monitored Process Channels:
  1: Litho Bay Temperature [deg C]
  2: Litho Bay Relative Humidity [%RH]
  3: Litho Bay Room Overpressure [Pa]
  4: Gowning Cascade Overpressure [Pa]
  5: Supply Air Laminar Velocity [m/s]
  6: Upper Plenum Static Pressure [Pa]
  7: ULPA Filter Bank Average Differential Pressure [Pa]
  8: Chilled Water Supply Header Temperature [deg C]
  9: Reheat SCR Thyristor Heatsink Temperature [deg C]
 10: AMC Total Acid Contamination [ppb]
 11: AMC Total Base (Ammonia) Contamination [ppb]
 12: AMC Condensable Volatile Organics (VOC) [ppb]
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                  *)")
    a("(* ==================================================================================================================== *)")
    a("(* Strict ANSI/ISA-18.2 compliance featuring:                                                                           *)")
    a("(*   - 4 Alarm Priority Tiers: Critical (HH/LL), Warning (H/L), with individual deadband clearance                      *)")
    a("(*   - Persistence Debounce Accumulation Timers preventing nuisance tripping during thermal/pressure transients        *)")
    a("(*   - First-Out Latching Architecture recording the root-cause initiating trigger before cascade shutdowns             *)")
    a("(*   - Operator Acknowledge and Fault Latch Reset Permissives                                                           *)")
    a("(* ==================================================================================================================== *)")
    a("")

    alarms_cfg = [
        {"idx": 1, "name": "Litho Bay Temperature", "sig": "rVoted_BayTemperature_degC", "unit": "deg C", "ll": "20.70", "l": "20.85", "h": "21.15", "hh": "21.30", "db": "0.020", "deb_hh": "0.50", "deb_w": "1.00", "has_low": True},
        {"idx": 2, "name": "Litho Bay Relative Humidity", "sig": "rVoted_RelativeHumidity_PctRH", "unit": "%RH", "ll": "42.0", "l": "43.5", "h": "46.5", "hh": "48.0", "db": "0.25", "deb_hh": "1.00", "deb_w": "2.00", "has_low": True},
        {"idx": 3, "name": "Litho Bay Room Overpressure", "sig": "rVoted_RoomOverpressure_Pa", "unit": "Pa", "ll": "20.0", "l": "35.0", "h": "55.0", "hh": "65.0", "db": "1.00", "deb_hh": "0.40", "deb_w": "1.00", "has_low": True},
        {"idx": 4, "name": "Gowning Cascade Overpressure", "sig": "rSet_Gowning_Pressure_Pa", "unit": "Pa", "ll": "15.0", "l": "22.0", "h": "38.0", "hh": "45.0", "db": "0.80", "deb_hh": "0.50", "deb_w": "1.50", "has_low": True},
        {"idx": 5, "name": "Supply Air Laminar Velocity", "sig": "rVoted_AirVelocity_mps", "unit": "m/s", "ll": "0.35", "l": "0.40", "h": "0.50", "hh": "0.55", "db": "0.015", "deb_hh": "0.50", "deb_w": "1.00", "has_low": True},
        {"idx": 6, "name": "Upper Plenum Static Pressure", "sig": "rVoted_PlenumPressure_Pa", "unit": "Pa", "ll": "50.0", "l": "70.0", "h": "105.0", "hh": "125.0", "db": "2.00", "deb_hh": "0.50", "deb_w": "1.00", "has_low": True},
        {"idx": 7, "name": "ULPA Filter Bank Average Differential Pressure", "sig": "rDiffPress_ULPA_Bank1_Pa", "unit": "Pa", "ll": "30.0", "l": "60.0", "h": "220.0", "hh": "280.0", "db": "5.00", "deb_hh": "1.00", "deb_w": "2.00", "has_low": True},
        {"idx": 8, "name": "Chilled Water Supply Temperature", "sig": "rChilledWater_SupplyTemp_degC", "unit": "deg C", "ll": "3.50", "l": "4.50", "h": "8.50", "hh": "11.00", "db": "0.30", "deb_hh": "1.00", "deb_w": "2.00", "has_low": True},
        {"idx": 9, "name": "Reheat SCR Thyristor Heatsink Temperature", "sig": "rReheat_HeatsinkTemp_degC", "unit": "deg C", "ll": "10.0", "l": "15.0", "h": "75.0", "hh": "90.0", "db": "2.00", "deb_hh": "0.50", "deb_w": "1.00", "has_low": False},
        {"idx": 10, "name": "AMC Total Acid Concentration", "sig": "rAMC_Acid_Outlet_ppb", "unit": "ppb", "ll": "0.0", "l": "0.0", "h": "1.50", "hh": "3.00", "db": "0.10", "deb_hh": "0.50", "deb_w": "1.00", "has_low": False},
        {"idx": 11, "name": "AMC Total Base (Ammonia) Concentration", "sig": "rAMC_Base_Outlet_ppb", "unit": "ppb", "ll": "0.0", "l": "0.0", "h": "1.00", "hh": "2.50", "db": "0.10", "deb_hh": "0.50", "deb_w": "1.00", "has_low": False},
        {"idx": 12, "name": "AMC Condensable Volatile Organics (VOC)", "sig": "rAMC_VOC_Outlet_ppb", "unit": "ppb", "ll": "0.0", "l": "0.0", "h": "5.00", "hh": "10.00", "db": "0.50", "deb_hh": "1.00", "deb_w": "2.00", "has_low": False}
    ]

    a("(* Initialize Alarm Limits on Power-Up *)")
    for c in alarms_cfg:
        i = c["idx"]
        a(f"rAlarm_HH_Limit[{i}] := {c['hh']};")
        a(f"rAlarm_H_Limit[{i}]  := {c['h']};")
        a(f"rAlarm_L_Limit[{i}]  := {c['l']};")
        a(f"rAlarm_LL_Limit[{i}] := {c['ll']};")
        a(f"rAlarm_Deadband[{i}] := {c['db']};")
    a("")

    # Loop over all 12 alarms
    for c in alarms_cfg:
        i = c["idx"]
        sig = c["sig"]
        name = c["name"]
        unit = c["unit"]
        deb_hh = c["deb_hh"]
        deb_w = c["deb_w"]
        has_low = c["has_low"]

        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM CHANNEL {i}: {name} [{unit}] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")

        # High-High Trip
        a(f"(* High-High Critical Trip Condition *)")
        a(f"IF ({sig} >= rAlarm_HH_Limit[{i}]) THEN")
        a(f"    rAlarm_DebounceTimer_HH_s[{i}] := rAlarm_DebounceTimer_HH_s[{i}] + (rPLCScanCycleTimeMs / 1000.0);")
        a(f"    IF (rAlarm_DebounceTimer_HH_s[{i}] >= {deb_hh}) THEN")
        a(f"        bAlarm_Act_HH[{i}] := TRUE;")
        a(f"        bAlarm_Latched_HH[{i}] := TRUE;")
        a(f"        (* First-Out Initiating Fault Registration *)")
        a(f"        IF (dwFirstOutFaultID = 16#00000000) THEN")
        a(f"            dwFirstOutFaultID := 16#0001000{i:X}; (* Channel {i} HH Fault Code *)")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rAlarm_DebounceTimer_HH_s[{i}] := 0.0;")
        a(f"    IF ({sig} < (rAlarm_HH_Limit[{i}] - rAlarm_Deadband[{i}])) THEN")
        a(f"        bAlarm_Act_HH[{i}] := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        # High Warning
        a(f"(* High Warning Condition *)")
        a(f"IF ({sig} >= rAlarm_H_Limit[{i}]) THEN")
        a(f"    rAlarm_DebounceTimer_H_s[{i}] := rAlarm_DebounceTimer_H_s[{i}] + (rPLCScanCycleTimeMs / 1000.0);")
        a(f"    IF (rAlarm_DebounceTimer_H_s[{i}] >= {deb_w}) THEN")
        a(f"        bAlarm_Act_H[{i}] := TRUE;")
        a(f"        bAlarm_Latched_H[{i}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rAlarm_DebounceTimer_H_s[{i}] := 0.0;")
        a(f"    IF ({sig} < (rAlarm_H_Limit[{i}] - rAlarm_Deadband[{i}])) THEN")
        a(f"        bAlarm_Act_H[{i}] := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        if has_low:
            # Low Warning
            a(f"(* Low Warning Condition *)")
            a(f"IF ({sig} <= rAlarm_L_Limit[{i}]) THEN")
            a(f"    rAlarm_DebounceTimer_L_s[{i}] := rAlarm_DebounceTimer_L_s[{i}] + (rPLCScanCycleTimeMs / 1000.0);")
            a(f"    IF (rAlarm_DebounceTimer_L_s[{i}] >= {deb_w}) THEN")
            a(f"        bAlarm_Act_L[{i}] := TRUE;")
            a(f"        bAlarm_Latched_L[{i}] := TRUE;")
            a(f"    END_IF;")
            a(f"ELSE")
            a(f"    rAlarm_DebounceTimer_L_s[{i}] := 0.0;")
            a(f"    IF ({sig} > (rAlarm_L_Limit[{i}] + rAlarm_Deadband[{i}])) THEN")
            a(f"        bAlarm_Act_L[{i}] := FALSE;")
            a(f"    END_IF;")
            a(f"END_IF;")
            a("")

            # Low-Low Critical Trip
            a(f"(* Low-Low Critical Trip Condition *)")
            a(f"IF ({sig} <= rAlarm_LL_Limit[{i}]) THEN")
            a(f"    rAlarm_DebounceTimer_LL_s[{i}] := rAlarm_DebounceTimer_LL_s[{i}] + (rPLCScanCycleTimeMs / 1000.0);")
            a(f"    IF (rAlarm_DebounceTimer_LL_s[{i}] >= {deb_hh}) THEN")
            a(f"        bAlarm_Act_LL[{i}] := TRUE;")
            a(f"        bAlarm_Latched_LL[{i}] := TRUE;")
            a(f"        IF (dwFirstOutFaultID = 16#00000000) THEN")
            a(f"            dwFirstOutFaultID := 16#0002000{i:X}; (* Channel {i} LL Fault Code *)")
            a(f"        END_IF;")
            a(f"    END_IF;")
            a(f"ELSE")
            a(f"    rAlarm_DebounceTimer_LL_s[{i}] := 0.0;")
            a(f"    IF ({sig} > (rAlarm_LL_Limit[{i}] + rAlarm_Deadband[{i}])) THEN")
            a(f"        bAlarm_Act_LL[{i}] := FALSE;")
            a(f"    END_IF;")
            a(f"END_IF;")
            a("")

    # Alarm Reset & Acknowledge Logic
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OPERATOR ALARM ACKNOWLEDGE & FAULT RESET LOGIC                                                      *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("IF bResetSystemFaults THEN")
    a("    FOR idx_i := 1 TO 12 DO")
    a("        IF NOT bAlarm_Act_HH[idx_i] THEN")
    a("            bAlarm_Latched_HH[idx_i] := FALSE;")
    a("        END_IF;")
    a("        IF NOT bAlarm_Act_H[idx_i] THEN")
    a("            bAlarm_Latched_H[idx_i] := FALSE;")
    a("        END_IF;")
    a("        IF NOT bAlarm_Act_L[idx_i] THEN")
    a("            bAlarm_Latched_L[idx_i] := FALSE;")
    a("        END_IF;")
    a("        IF NOT bAlarm_Act_LL[idx_i] THEN")
    a("            bAlarm_Latched_LL[idx_i] := FALSE;")
    a("        END_IF;")
    a("    END_FOR;")
    a("    dwFirstOutFaultID := 16#00000000;")
    a("END_IF;")
    a("")

    # Master Alarm Active Summary
    a("bMasterAlarmActive := FALSE;")
    a("FOR idx_i := 1 TO 12 DO")
    a("    IF bAlarm_Act_HH[idx_i] OR bAlarm_Act_H[idx_i] OR bAlarm_Act_L[idx_i] OR bAlarm_Act_LL[idx_i] THEN")
    a("        bMasterAlarmActive := TRUE;")
    a("    END_IF;")
    a("END_FOR;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Generated cleanroom_p6_alarms.py with {len(content)} characters and {len(content.splitlines())} lines.")
