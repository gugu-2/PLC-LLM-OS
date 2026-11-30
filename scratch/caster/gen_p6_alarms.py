# scratch/caster/gen_p6_alarms.py
"""
Generates Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce.
Covers 28 exhaustive alarm loops with individual TON debounce timers, deadband hysteresis,
unacknowledged tracking, first-out latching, and priority escalation.
"""

def generate_phase6() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)")
    lines.append("(* Multi-Tier Priority Classification:                                                                  *)")
    lines.append("(* Priority 1 (Critical Emergency Trip): Instant/50ms Debounce -> Automatic Strand Divert & Gate Shutoff *)")
    lines.append("(* Priority 2 (High Process Trip): 100-250ms Debounce -> Controlled Strand Ramp-Down & Advisory          *)")
    lines.append("(* Priority 3 (Medium Process Advisory): 500-1000ms Debounce -> Operator Warning & Quality Hold         *)")
    lines.append("(* Priority 4 (Low Informational): Logging & Diagnostic Telemetry Flag                                  *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    alarms = [
        # (id, name, value_expr, op, trip_lim, hyst_val, debounce_time, word, bit, prio, desc)
        (1, "Sticker Breakout Detected", "bBDDS_StickerDetected_Latch", "==", "TRUE", "0.0", "T#20MS", "dwAlarmWord1", 0, 1, "BDDS Cross-Wave Thermal Inversion Detected"),
        (2, "Mold Friction Force High-High", "rActual_FrictionForce", ">", "25.0", "rAlarmHysteresis_Friction", "T#40MS", "dwAlarmWord1", 1, 1, "Excessive Mold Friction > 25.0 kN"),
        (3, "Mold Friction Force High", "rActual_FrictionForce", ">", "18.0", "rAlarmHysteresis_Friction", "T#100MS", "dwAlarmWord2", 1, 2, "High Mold Friction Warning > 18.0 kN"),
        (4, "Mold Friction Force Low-Low", "rActual_FrictionForce", "<", "-15.0", "rAlarmHysteresis_Friction", "T#50MS", "dwAlarmWord4", 1, 1, "Negative Mold Friction Force < -15.0 kN"),
        (5, "Meniscus Level Deviation High-High", "rActual_MeniscusLevel - rMeniscusLevel_Setpoint", ">", "20.0", "rAlarmHysteresis_Level", "T#50MS", "dwAlarmWord1", 2, 1, "Mold Meniscus Level Overflow > +20 mm"),
        (6, "Meniscus Level Deviation High", "rActual_MeniscusLevel - rMeniscusLevel_Setpoint", ">", "10.0", "rAlarmHysteresis_Level", "T#150MS", "dwAlarmWord2", 2, 2, "Mold Meniscus Level High > +10 mm"),
        (7, "Meniscus Level Deviation Low", "rActual_MeniscusLevel - rMeniscusLevel_Setpoint", "<", "-10.0", "rAlarmHysteresis_Level", "T#150MS", "dwAlarmWord3", 2, 3, "Mold Meniscus Level Low < -10 mm"),
        (8, "Meniscus Level Deviation Low-Low", "rActual_MeniscusLevel - rMeniscusLevel_Setpoint", "<", "-25.0", "rAlarmHysteresis_Level", "T#50MS", "dwAlarmWord4", 2, 1, "Mold Meniscus Level Underflow < -25 mm"),
        (9, "Synchronous Dynamic Tilt High-High", "ABS(rActual_SynchronousTilt)", ">", "0.12", "rAlarmHysteresis_Pos", "T#30MS", "dwAlarmWord1", 3, 1, "Dual-Cylinder Mold Table Tilt > 0.12 mm"),
        (10, "Synchronous Dynamic Tilt High", "ABS(rActual_SynchronousTilt)", ">", "0.05", "rAlarmHysteresis_Pos", "T#80MS", "dwAlarmWord2", 3, 2, "Dual-Cylinder Mold Table Tilt Warning > 0.05 mm"),
        (11, "Left Moog Servo Valve Spool Error", "ABS(rLeftCylinder_MoogValve_mA - u_Pred[0, 1])", ">", "5.0", "1.0", "T#50MS", "dwAlarmWord1", 4, 1, "Left Moog Valve Spool Tracking Deviation > 5.0 mA"),
        (12, "Right Moog Servo Valve Spool Error", "ABS(rRightCylinder_MoogValve_mA - u_Pred[0, 2])", ">", "5.0", "1.0", "T#50MS", "dwAlarmWord1", 5, 1, "Right Moog Valve Spool Tracking Deviation > 5.0 mA"),
        (13, "Primary Mold Cooling Flow Low-Low", "rPrimaryCooling_WaterFlow_SP", "<", "1200.0", "rAlarmHysteresis_WaterFlow", "T#60MS", "dwAlarmWord4", 3, 1, "Primary Water Flow Collapse < 1200 l/min"),
        (14, "Primary Mold Cooling Flow Low", "rPrimaryCooling_WaterFlow_SP", "<", "1800.0", "rAlarmHysteresis_WaterFlow", "T#200MS", "dwAlarmWord3", 3, 3, "Primary Water Flow Low Warning < 1800 l/min"),
        (15, "Mold Cooling Water Delta-T High-High", "rVoted_MoldWater_DeltaT", ">", "12.0", "rAlarmHysteresis_Temp", "T#100MS", "dwAlarmWord1", 6, 1, "Primary Water Delta-T Rise > 12.0 deg C"),
        (16, "Mold Cooling Water Delta-T High", "rVoted_MoldWater_DeltaT", ">", "9.0", "rAlarmHysteresis_Temp", "T#250MS", "dwAlarmWord2", 4, 2, "Primary Water Delta-T Warning > 9.0 deg C"),
        (17, "Primary Water Supply Pressure Low", "rPrimaryCooling_WaterPress_Inlet", "<", "8.0", "rAlarmHysteresis_Press", "T#120MS", "dwAlarmWord3", 4, 3, "Primary Water Supply Pressure < 8.0 bar"),
        (18, "Secondary Spray Zone 1 Pressure Low", "rSecondarySpray_WaterSupplyPress", "<", "3.0", "0.5", "T#300MS", "dwAlarmWord3", 5, 3, "Secondary Spray Z1 Water Pressure < 3.0 bar"),
        (19, "Secondary Spray Zone 2 Pressure Low", "rSecondarySpray_WaterSupplyPress", "<", "3.0", "0.5", "T#300MS", "dwAlarmWord3", 6, 3, "Secondary Spray Z2 Water Pressure < 3.0 bar"),
        (20, "Secondary Spray Zone 3 Pressure Low", "rSecondarySpray_WaterSupplyPress", "<", "3.0", "0.5", "T#300MS", "dwAlarmWord3", 7, 3, "Secondary Spray Z3 Water Pressure < 3.0 bar"),
        (21, "Secondary Spray Zone 4 Pressure Low", "rSecondarySpray_WaterSupplyPress", "<", "3.0", "0.5", "T#300MS", "dwAlarmWord3", 8, 3, "Secondary Spray Z4 Water Pressure < 3.0 bar"),
        (22, "Co-60 Gamma Scintillation Rate Loss", "rVoted_Co60_GammaCount", "<", "100.0", "25.0", "T#80MS", "dwAlarmWord4", 4, 1, "Co-60 Detector Loss < 100 counts/s"),
        (23, "Co-60 Gamma Scintillation High Saturation", "rVoted_Co60_GammaCount", ">", "50000.0", "1000.0", "T#80MS", "dwAlarmWord1", 7, 1, "Co-60 Gamma Saturation > 50000 counts/s"),
        (24, "Stopper Rod Argon Pressure High", "rStopperRod_ArgonBackPressure", ">", "4.5", "rAlarmHysteresis_Press", "T#500MS", "dwAlarmWord2", 5, 2, "Stopper Porous Plug Clogging > 4.5 bar"),
        (25, "Hydraulic Power Unit Pressure Low", "rHydraulicSupply_Pressure", "<", "220.0", "rAlarmHysteresis_Press", "T#80MS", "dwAlarmWord4", 5, 1, "Servo Hydraulic Supply Pressure < 220.0 bar"),
        (26, "Hydraulic Fluid Temperature High", "rHydraulicFluid_Temp", ">", "60.0", "rAlarmHysteresis_Temp", "T#500MS", "dwAlarmWord2", 6, 2, "HFC Water-Glycol Fluid Temperature > 60.0 deg C"),
        (27, "Negative Strip Time Out-of-Spec", "rActual_NegativeStripTime", "<", "0.06", "0.01", "T#150MS", "dwAlarmWord2", 7, 2, "NST Below Safe Solidification Limit < 0.06 s"),
        (28, "Shell Solidification Thickness Thin", "rCalculated_ShellThickness", "<", "rCritical_ShellThickness_Min", "0.5", "T#100MS", "dwAlarmWord1", 8, 1, "Strand Solidified Shell Dangerously Thin < 6.5 mm")
    ]

    for a in alarms:
        aid, aname, val_expr, op, trip_lim, hyst, dtime, word, bit, prio, desc = a
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM #{aid:02d}: {aname.upper()} (Priority {prio}) *)")
        lines.append(f"(* {desc} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        if op == "==":
            lines.append(f"bTemp_Bool1 := ({val_expr} == {trip_lim});")
        elif op == ">":
            lines.append(f"bTemp_Bool1 := ({val_expr} > {trip_lim});")
        elif op == "<":
            lines.append(f"bTemp_Bool1 := ({val_expr} < {trip_lim});")

        lines.append(f"tonAlarm_{aid:02d}(IN := bTemp_Bool1, PT := {dtime});")
        lines.append(f"IF tonAlarm_{aid:02d}.Q THEN")
        lines.append(f"    (* Set Alarm Bit in {word} *)")
        lines.append(f"    {word} := {word} OR (SHL(DWORD#1, {bit}));")
        lines.append(f"    (* First-Out Latching *)")
        lines.append(f"    IF NOT bFirstOutLatched THEN")
        lines.append(f"        dwFirstOutAlarms := SHL(DWORD#1, {aid - 1});")
        lines.append(f"        bFirstOutLatched := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Unacknowledged priority alarm latching *)")
        if prio == 1:
            lines.append(f"    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, {bit}));")
        elif prio == 2:
            lines.append(f"    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, {bit}));")
        else:
            lines.append(f"    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, {bit}));")
        lines.append(f"ELSE")
        if op == "==":
            lines.append(f"    IF NOT ({val_expr}) THEN")
        elif op == ">":
            lines.append(f"    IF ({val_expr}) < ({trip_lim} - {hyst}) THEN")
        elif op == "<":
            lines.append(f"    IF ({val_expr}) > ({trip_lim} + {hyst}) THEN")
        lines.append(f"        (* Clear alarm bit when outside hysteresis band *)")
        lines.append(f"        {word} := {word} AND NOT (SHL(DWORD#1, {bit}));")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Operator Acknowledge and Clear Logic *)")
    lines.append("IF bAcknowledgeAlarms THEN")
    lines.append("    dwUnacknowledgedAlarms1 := 16#00000000;")
    lines.append("    dwUnacknowledgedAlarms2 := 16#00000000;")
    lines.append("    dwUnacknowledgedAlarms3 := 16#00000000;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF bResetLatchedAlarms THEN")
    lines.append("    dwFirstOutAlarms := 16#00000000;")
    lines.append("    bFirstOutLatched := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6()
    print(f"Generated Phase 6. Length: {len(content)} characters. Lines: {len(content.splitlines())}")
