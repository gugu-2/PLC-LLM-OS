"""gen_p5_alarms.py: Phase 5 - ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Hysteresis & Debounce
for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.
"""

from common_helpers import banner, section_comment


def build_phase5() -> str:
    lines = []
    lines.append(banner(
        "PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE",
        "Evaluates 32 Process Variables Across HH/H/L/LL Thresholds with Hysteresis Deadbands,\n"
        "   On-Delay Debounce Timers, Operator Acknowledgment Latching & Timed High-Priority Shelving"
    ))

    lines.append("(* Global ISA-18.2 Shelve Timer & Master Priority Reset *)\n")
    lines.append("IF bCmdAlarmShelveHigh AND (rAlarmShelveTimer_s <= 0.0) THEN\n")
    lines.append("    rAlarmShelveTimer_s := 900.0; (* 15-minute ANSI/ISA-18.2 max high-priority shelve *)\n")
    lines.append("ELSIF rAlarmShelveTimer_s > 0.0 THEN\n")
    lines.append("    rAlarmShelveTimer_s := MAX(0.0, rAlarmShelveTimer_s - rDt);\n")
    lines.append("END_IF;\n")
    lines.append("bAlarmActive_Critical := FALSE;\n")
    lines.append("bAlarmActive_High := FALSE;\n\n")

    # Build 32 alarm definitions: (tag, pv_expr, hh, h, l, ll, db, debounce_s, unit)
    alarm_defs = []
    for z in range(1, 13):
        sp_var = f"rSP_ZoneTemp_{z:02d}_degC"
        pv_var = f"rAI_ZoneTemp_{z:02d}_degC"
        alarm_defs.append((
            f"Zone{z:02d}Temp", pv_var,
            f"({sp_var} + 35.0)", f"({sp_var} + 18.0)",
            f"({sp_var} - 18.0)", f"({sp_var} - 35.0)",
            3.0, 1.5, "deg C"
        ))

    for f_idx in range(1, 7):
        pv_var = f"rF{f_idx}_FlowFilt_kgh"
        sp_var = f"rF{f_idx}_TargetFlow_kgh"
        alarm_defs.append((
            f"Feeder{f_idx}Flow", pv_var,
            f"({sp_var} * 1.25 + 15.0)", f"({sp_var} * 1.12 + 8.0)",
            f"({sp_var} * 0.88 - 8.0)", f"({sp_var} * 0.75 - 15.0)",
            2.5, 2.0, "kg/h"
        ))

    alarm_defs.extend([
        ("SuctionPress", "rTMR1_Voted",                "95.0",  "70.0",  "15.0",  "5.0",   3.0,  0.4, "bar"),
        ("DiePress",     "rTMR2_Voted",                "350.0", "290.0", "20.0",  "5.0",   6.0,  0.3, "bar"),
        ("MeltTemp",     "rTMR4_Voted",                "320.0", "285.0", "175.0", "145.0", 3.5,  1.0, "deg C"),
        ("SpecTorque",   "rTMR3_Voted",                "15.5",  "14.2",  "1.5",   "0.2",   0.35, 0.25, "Nm/cm3"),
        ("GearboxTemp",  "rAI_GearboxOilTemp_degC",    "82.0",  "72.0",  "25.0",  "15.0",  2.0,  2.0, "deg C"),
        ("GearboxOilP",  "rAI_GearboxOilPress_bar",    "8.5",   "6.8",   "2.2",   "1.5",   0.25, 0.8, "bar"),
        ("VacStage1",    "rAI_VacStage1_Press_mbar",   "950.0", "650.0", "30.0",  "5.0",   15.0, 2.5, "mbar"),
        ("VacStage2",    "rTMR6_Voted",                "400.0", "120.0", "2.0",   "0.2",   8.0,  2.0, "mbar"),
        ("PelletFlow",   "rTMR5_Voted",                "135.0", "115.0", "55.0",  "38.0",  3.0,  0.5, "m3/h"),
        ("PelletTemp",   "rAI_PelletWaterTemp_degC",   "85.0",  "72.0",  "35.0",  "22.0",  2.0,  1.5, "deg C"),
        ("Cavitation",   "rEst_CavitationIndex",       "40.0",  "30.0",  "2.2",   "1.4",   0.25, 0.5, "-"),
        ("KnifeCurr",    "rAI_KnifeCurrent_A",         "48.0",  "38.0",  "2.0",   "0.5",   1.5,  0.6, "A"),
        ("DryerVib",     "rAI_CentrifugeDryerVib_mms", "11.0",  "7.2",   "0.0",   "-1.0",  0.5,  1.2, "mm/s"),
        ("ScreenDiff",   "rAI_ScreenChangerDiff_bar",  "55.0",  "45.0",  "2.0",   "0.5",   2.0,  1.0, "bar"),
    ])

    for tag, pv, hh, h, l, ll, db, deb, unit in alarm_defs:
        lines.append(section_comment(f"ISA-18.2 Alarm Channel: {tag} [{unit}]"))
        lines.append(f"rTempCalc1 := {pv};\n")
        lines.append(f"(* Detect out-of-envelope excursion for {tag} *)\n")
        lines.append(f"IF (rTempCalc1 >= {hh}) OR (rTempCalc1 <= {ll}) OR (rTempCalc1 >= {h}) OR (rTempCalc1 <= {l}) THEN\n")
        lines.append(f"    rAlm_{tag}_OnTimer_s := MIN(10.0, rAlm_{tag}_OnTimer_s + rDt);\n")
        lines.append("ELSE\n")
        lines.append(f"    rAlm_{tag}_OnTimer_s := 0.0;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Hysteresis Latching for {tag} (Deadband = {db:.2f} {unit}, Debounce = {deb:.2f} s) *)\n")
        lines.append(f"IF (rTempCalc1 >= {hh}) AND (rAlm_{tag}_OnTimer_s >= {deb:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_HH := TRUE;\n")
        lines.append(f"ELSIF rTempCalc1 < ({hh} - {db:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_HH := FALSE;\n")
        lines.append("END_IF;\n")

        lines.append(f"IF (rTempCalc1 >= {h}) AND (rAlm_{tag}_OnTimer_s >= {deb:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_H := TRUE;\n")
        lines.append(f"ELSIF rTempCalc1 < ({h} - {db:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_H := FALSE;\n")
        lines.append("END_IF;\n")

        lines.append(f"IF (rTempCalc1 <= {l}) AND (rAlm_{tag}_OnTimer_s >= {deb:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_L := TRUE;\n")
        lines.append(f"ELSIF rTempCalc1 > ({l} + {db:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_L := FALSE;\n")
        lines.append("END_IF;\n")

        lines.append(f"IF (rTempCalc1 <= {ll}) AND (rAlm_{tag}_OnTimer_s >= {deb:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_LL := TRUE;\n")
        lines.append(f"ELSIF rTempCalc1 > ({ll} + {db:.2f}) THEN\n")
        lines.append(f"    bAlm_{tag}_LL := FALSE;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* ISA-18.2 Acknowledgment & Priority Aggregation for {tag} *)\n")
        lines.append(f"IF bCmdAlarmAckAll THEN\n")
        lines.append(f"    rAlm_{tag}_AckLatched := FALSE;\n")
        lines.append(f"ELSIF bAlm_{tag}_HH OR bAlm_{tag}_LL THEN\n")
        lines.append(f"    rAlm_{tag}_AckLatched := TRUE;\n")
        lines.append("END_IF;\n")
        lines.append(f"IF bAlm_{tag}_HH OR bAlm_{tag}_LL THEN\n")
        lines.append("    bAlarmActive_Critical := TRUE;\n")
        lines.append("END_IF;\n")
        lines.append(f"IF (bAlm_{tag}_H OR bAlm_{tag}_L) AND (rAlarmShelveTimer_s <= 0.0) THEN\n")
        lines.append("    bAlarmActive_High := TRUE;\n")
        lines.append("END_IF;\n\n")

    return "".join(lines)
